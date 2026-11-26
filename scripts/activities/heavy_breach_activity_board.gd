class_name HeavyBreachActivityBoard
extends Area3D

## Physical station contract for the production heavy-breach encounter.
##
## The board owns admission, range/generation fencing and the reward handoff
## only. EncounterScenarioDirector remains the objective authority, the
## injected LiveCombatAuthority remains the combat authority, and the world
## owns the protected objective node.
##
## The board posts one contract at a time and rotates to the next after every
## sortie it launched concludes: Heavy Breach (break the charged picket), then
## Torpedo Run (kill its seeker boat), Paired Wing (solo combat), then
## Perimeter Hold (defend a real core for 90 seconds). Only the first two
## pay through the generation-fenced reward handoff, once per cleared
## earned completion; reward generations survive fresh load independently of
## director actor epochs. Each paid contract files its own reward id.

signal interaction_resolved(actor: Node, result: Dictionary)
signal snapshot_changed(snapshot: Dictionary)

const COMPONENT_ID: StringName = &"heavy-breach-activity-board"
const ACTIVITY_ID: StringName = &"shipyard_heavy_breach"
const REWARD_ID: StringName = &"return_heavy_breach_credit"
## The reward identity a cleared Torpedo Run files. The board's own snapshot and
## HUD identity stay ACTIVITY_ID; only the reward request names the contract.
const TORPEDO_RUN_ACTIVITY_ID: StringName = &"shipyard_torpedo_run"
const TORPEDO_RUN_REWARD_ID: StringName = &"return_torpedo_run_credit"
const SESSION_SLOT := "heavy_breach_session"
const SESSION_KIND := "nearby_sector_activity_session"
const MAX_REWARD_GENERATION := 9_007_199_254_740_991
const REWARD_ADAPTER := preload("res://scripts/world/nearby_activity_reward_adapter.gd")
const BOARD_AUDIO_BINDING := preload("res://scripts/audio/heavy_breach_activity_board_audio_binding.gd")
const INTERACTION_RADIUS := 2.8
const BOARD_SIZE := Vector3(0.75, 1.35, 1.8)
const PEDESTAL_SIZE := Vector3(1.4, 1.0, 2.2)
const CONSOLE_OFFSET := Vector3(0.0, 0.0, 0.0)
const HEADER_SIZE := Vector3(1.25, 1.25, 0.10)
const HEADER_POSITION := Vector3(0.0, 1.5, 0.97)
const HOUSING_CHAMFER := 0.08
## The board's own positional voice for its armed/cleared/failed tones.
const BOARD_VOICE_BUS: StringName = &"UI"
const BOARD_VOICE_MAX_DISTANCE := 60.0
const BOARD_VOICE_UNIT_SIZE := 6.0
const BOARD_VOICE_POSITION := Vector3(0.0, 1.5, 0.6)
const OFFERED_SCENARIOS: Array[StringName] = [
	EncounterScenarioDirector.SCENARIO_HEAVY_BREACH,
	EncounterScenarioDirector.SCENARIO_TORPEDO_RUN,
	EncounterScenarioDirector.SCENARIO_PAIRED_WING,
	EncounterScenarioDirector.SCENARIO_PERIMETER_HOLD,
]
const SCENARIO_TITLES := {
	EncounterScenarioDirector.SCENARIO_HEAVY_BREACH: "HEAVY BREACH",
	EncounterScenarioDirector.SCENARIO_TORPEDO_RUN: "TORPEDO RUN",
	EncounterScenarioDirector.SCENARIO_PAIRED_WING: "PAIRED WING",
	EncounterScenarioDirector.SCENARIO_PERIMETER_HOLD: "PERIMETER HOLD",
}
const LABEL_BASE_TEXT := "HEAVY BREACH\nACTIVITY BOARD"

var _director: EncounterScenarioDirector
var _combat_authority: LiveCombatAuthority
var _perimeter_asset: StationDefensePerimeterAsset
var _protected_objective: Node3D
var _reward_adapter: RefCounted
var _last_reward_result: Dictionary = {}
var _last_result: Dictionary = {}
var _generation := 1
var _active_director_generation := 0
var _highest_reward_generation := 0
## A cleared sortie whose reward the authority rejected (for example the save
## store could not commit). The credit stays owed and is retried on the next
## board interaction; the adapter's generation fence prevents a double grant.
var _pending_reward_request: Dictionary = {}
## A terminal posting save is independent of earned reward debt.
var _pending_posting_save: Dictionary = {}
var _last_posting_result: Dictionary = {}
var _session_store: RefCounted
var _session_refused := false
var _reward_generation_floor := 0
var _known_paid_generation_floor := 0
var _reward_request_active := false
var _sortie_armed := false
var _sortie_generation := 0
var _armed_actor_instance_id := 0
## The contract the next armed sortie will launch, and the one the running
## director generation was launched as. Rotates only on a concluded sortie.
var _offered_index := 0
var _active_scenario_id: StringName = &""
var _built := false
var _attached := false
var _audio_binding: RefCounted
var _board_voice: AudioStreamPlayer3D
var _board_streams: Dictionary = {}
var _board_voice_available := false
var _exiting := false
var _last_board_cue: StringName = &""
var _board_cue_count := 0


func _enter_tree() -> void:
	_attached = true
	_exiting = false
	if _generation < 1:
		_generation = 1
	# _ready runs once; a streamed re-entry re-attaches the binding it detached.
	if _audio_binding != null and not bool(_audio_binding.get_snapshot().get("attached", false)):
		_audio_binding.attach(int(_audio_binding.get_snapshot().get("generation", 0)))


func _exit_tree() -> void:
	# Streaming the world out is an explicit activity boundary. Abort before
	# clearing our references so the director stands down the real picket/screen
	# roster and cannot leave a live combat source behind on re-entry.
	# The stand-down is a world boundary, not a failed contract: keep it silent.
	_exiting = true
	if is_instance_valid(_board_voice):
		_board_voice.stop()
	if _board_scenario_is_running():
		_director.abort(EncounterScenarioDirector.OUTCOME_WITHDRAWN)
	_active_director_generation = 0
	_active_scenario_id = &""
	_sortie_armed = false
	_sortie_generation += 1
	_armed_actor_instance_id = 0
	_attached = false
	_generation += 1
	if _audio_binding != null:
		_audio_binding.detach()


func _ready() -> void:
	set_process(false)
	set_physics_process(false)
	collision_layer = PhysicsLayers.INTERACTABLE_AREA_LAYER
	collision_mask = PhysicsLayers.INTERACTABLE_AREA_MASK
	monitoring = false
	monitorable = true
	if not _built:
		_built = true
		_build_physical_board()
	_audio_binding = BOARD_AUDIO_BINDING.new() as RefCounted
	_audio_binding.attach()
	interaction_resolved.connect(_on_audio_interaction_resolved)
	_build_board_voice()
	_audio_binding.semantic_board_cue_emitted.connect(_on_board_cue_emitted)


func get_audio_binding_snapshot() -> Dictionary:
	return _audio_binding.get_snapshot() if _audio_binding != null else {"attached": false}


## Voices one board cue through the board's positional voice. Under the Dummy
## driver the cue is counted but no stream is handed to the audio server.
func _on_board_cue_emitted(cue_id: StringName, _intensity: float) -> void:
	if _exiting or not _attached or not is_inside_tree() or is_queued_for_deletion() \
			or not is_instance_valid(_board_voice) or _audio_binding == null:
		return
	var entry: Array = _audio_binding.get_cue_stream(cue_id)
	if entry.size() != 2:
		return
	var path := str(entry[0])
	if not _board_streams.has(path):
		_board_streams[path] = load(path) as AudioStream
	var stream := _board_streams.get(path) as AudioStream
	if stream == null:
		return
	_last_board_cue = cue_id
	_board_cue_count += 1
	if not _board_voice_available:
		return
	_board_voice.stop()
	_board_voice.stream = stream
	_board_voice.pitch_scale = float(entry[1])
	_board_voice.play()


func get_board_voice_snapshot() -> Dictionary:
	return {
		"voice_present": is_instance_valid(_board_voice),
		"bus": _board_voice.bus if is_instance_valid(_board_voice) else &"",
		"audio_available": _board_voice_available,
		"last_cue_id": _last_board_cue,
		"voiced_cue_count": _board_cue_count,
	}.duplicate(true)


func _build_board_voice() -> void:
	if is_instance_valid(_board_voice):
		return
	_board_voice_available = AudioServer.get_driver_name() != "Dummy"
	_board_voice = AudioStreamPlayer3D.new()
	_board_voice.name = "BoardCueVoice"
	_board_voice.bus = BOARD_VOICE_BUS
	_board_voice.position = BOARD_VOICE_POSITION
	_board_voice.max_polyphony = 1
	_board_voice.unit_size = BOARD_VOICE_UNIT_SIZE
	_board_voice.max_distance = BOARD_VOICE_MAX_DISTANCE
	_board_voice.volume_db = -4.0
	_board_voice.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
	add_child(_board_voice)


func _on_audio_interaction_resolved(_actor: Node, result: Dictionary) -> void:
	if _audio_binding != null:
		_audio_binding.present_interaction(result)


func configure_external_owners(
		protected_objective: Node3D,
		director: EncounterScenarioDirector,
		combat_authority: LiveCombatAuthority,
		perimeter_asset: StationDefensePerimeterAsset = null
	) -> Dictionary:
	if not is_inside_tree() or is_queued_for_deletion():
		return _result(false, &"board_unavailable")
	if not is_instance_valid(protected_objective) \
			or not is_instance_valid(director) \
			or not is_instance_valid(combat_authority):
		return _result(false, &"external_owner_required")
	if is_instance_valid(_director):
		if _director == director and _combat_authority == combat_authority \
				and _protected_objective == protected_objective:
			return _result(true, &"already_configured")
		return _result(false, &"already_configured")
	if director == self or combat_authority == self:
		return _result(false, &"board_cannot_own_authority")
	_director = director
	_combat_authority = combat_authority
	_protected_objective = protected_objective
	_perimeter_asset = perimeter_asset
	if not _director.scenario_concluded.is_connected(_on_scenario_concluded):
		_director.scenario_concluded.connect(_on_scenario_concluded)
	return _result(true, &"configured")


## The callback is the caller's reward authority. This board only submits one
## generation-fenced request after the director reports a cleared breach.
func configure_reward_handoff(callback: Callable) -> Dictionary:
	if _reward_adapter != null:
		return _result(false, &"reward_handoff_already_configured")
	var adapter := REWARD_ADAPTER.new() as RefCounted
	var configured: Dictionary = adapter.call(
		"configure", callback, ACTIVITY_ID, REWARD_ID
	)
	if not bool(configured.get("accepted", false)):
		return configured
	var registered: Dictionary = adapter.call(
		"register_activity", TORPEDO_RUN_ACTIVITY_ID, TORPEDO_RUN_REWARD_ID
	)
	if not bool(registered.get("accepted", false)):
		return registered
	_reward_adapter = adapter
	return _result(true, &"reward_handoff_configured")


## Terminal debt only: no director, opponents, health or combat grants load.
func configure_session_persistence(store: RefCounted, known_paid_generation_floor: int = 0) -> bool:
	if _session_store != null or store == null or not store.has_method("load") \
			or not store.has_method("commit") or not store.has_method("get_snapshot") \
			or not store.has_method("get_generation") or not store.has_method("get_loaded_source"):
		return false
	_session_store = store
	_known_paid_generation_floor = maxi(0, known_paid_generation_floor)
	return true


static func validate_session_record(record: Variant) -> bool:
	if not record is Dictionary or record.size() != 4 \
			or record.get("schema_version") != NearbySectorActivityPersistenceBinding.SCHEMA_VERSION \
			or str(record.get("payload_kind", "")) != SESSION_KIND \
			or str(record.get("slot_id", "")) != SESSION_SLOT or not record.get("session") is Dictionary:
		return false
	var session: Dictionary = record.session
	if session.size() != 4 or str(session.get("component_id", "")) != str(COMPONENT_ID) \
			or not _valid_generation(session.get("generation_floor")) \
			or not _valid_generation(session.get("offered_index")) \
			or int(session.offered_index) not in [0, 1, 2, 3] or not session.get("completion") is Dictionary:
		return false
	var completion: Dictionary = session.completion
	if completion.is_empty():
		return true
	var scenario := StringName(completion.get("scenario", ""))
	var activity := ACTIVITY_ID if scenario == EncounterScenarioDirector.SCENARIO_HEAVY_BREACH else TORPEDO_RUN_ACTIVITY_ID
	return completion.size() == 7 and scenario in [EncounterScenarioDirector.SCENARIO_HEAVY_BREACH, EncounterScenarioDirector.SCENARIO_TORPEDO_RUN] \
		and str(completion.get("activity_id", "")) == str(activity) \
		and str(completion.get("state_id", "")) == "concluded" and str(completion.get("outcome", "")) == "cleared" \
		and _valid_generation(completion.get("generation")) and int(completion.generation) > 0 \
		and int(completion.generation) == int(session.generation_floor) \
		and completion.get("protected_objective") is String and not completion.protected_objective.is_empty() \
		and completion.get("reward_granted") is bool


static func _valid_generation(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) \
		and float(value) == floor(float(value)) and float(value) >= 0.0 and float(value) < MAX_REWARD_GENERATION


func load_session() -> Dictionary:
	if _session_store == null or _active_director_generation > 0 or not _pending_reward_request.is_empty() or not _pending_posting_save.is_empty():
		return _result(false, &"session_load_unavailable")
	var loaded: Dictionary = _session_store.call("load")
	if not loaded.get("accepted", false):
		_session_refused = true
		_refresh_board_label()
		return loaded
	if _session_store.call("get_loaded_source") == &"backup":
		_session_refused = true
		_refresh_board_label()
		return _result(false, &"session_store_recovery_required")
	var document: Dictionary = _session_store.call("get_snapshot")
	if not document.has(SESSION_SLOT):
		_reward_generation_floor = maxi(_reward_generation_floor, _known_paid_generation_floor)
		return _result(true, &"session_absent")
	if not validate_session_record(document[SESSION_SLOT]):
		_session_refused = true
		_refresh_board_label()
		return _result(false, &"unsupported_session_retained")
	_adopt_terminal_session(document[SESSION_SLOT].session)
	return _result(true, &"terminal_debt_loaded")


func _adopt_terminal_session(session: Dictionary) -> void:
	_reward_generation_floor = maxi(_reward_generation_floor, int(session.generation_floor))
	_offered_index = int(session.offered_index)
	var completion: Dictionary = session.completion
	if completion.is_empty():
		return
	if completion.reward_granted:
		_highest_reward_generation = maxi(_highest_reward_generation, int(completion.generation))
		_pending_reward_request.clear()
	else:
		_pending_reward_request = completion.duplicate(true)
		_pending_reward_request.erase("reward_granted")
	_refresh_board_label()


func _persist_earned_request(request: Dictionary) -> Dictionary:
	var loaded: Dictionary = _session_store.call("load")
	if not loaded.get("accepted", false):
		return loaded
	if _session_store.call("get_loaded_source") == &"backup":
		_session_refused = true
		_refresh_board_label()
		return _result(false, &"session_store_recovery_required")
	var document: Dictionary = _session_store.call("get_snapshot")
	if document.has(SESSION_SLOT):
		if not validate_session_record(document[SESSION_SLOT]):
			_session_refused = true
			return _result(false, &"unsupported_session_retained")
		var previous: Dictionary = document[SESSION_SLOT].session
		if int(previous.generation_floor) > int(request.generation):
			return _result(false, &"newer_terminal_retained")
		if int(previous.generation_floor) == int(request.generation):
			var previous_request: Dictionary = previous.completion.duplicate(true)
			previous_request.erase("reward_granted")
			if previous_request != JSON.parse_string(JSON.stringify(request)):
				return _result(false, &"terminal_identity_mismatch")
			_adopt_terminal_session(previous)
			if _pending_reward_request.is_empty():
				return _result(true, &"paid_terminal_retained")
	var completion := request.duplicate(true)
	# UserDataStore accepts JSON Strings, not the runtime StringName identities.
	# Convert only this board's owned terminal fields; unrelated payload stays exact.
	for key: String in ["activity_id", "state_id", "outcome", "scenario"]:
		completion[key] = String(completion[key])
	completion["reward_granted"] = false
	document[SESSION_SLOT] = {"schema_version": NearbySectorActivityPersistenceBinding.SCHEMA_VERSION,
		"payload_kind": SESSION_KIND, "slot_id": SESSION_SLOT,
		"session": {"component_id": String(COMPONENT_ID), "generation_floor": int(request.generation),
			"offered_index": _offered_index, "completion": completion}}
	return _session_store.call("commit", document, int(_session_store.call("get_generation")),
		"heavy-breach-terminal-%d" % (int(_session_store.call("get_generation")) + 1))


func _queue_posting_save(previous_index: int) -> void:
	if _session_store == null:
		return
	# Capture the last accepted owned slot before loading any external changes.
	var cached: Dictionary = _session_store.call("get_snapshot")
	var present := cached.has(SESSION_SLOT)
	var value: Variant = cached.get(SESSION_SLOT, {})
	_pending_posting_save = {"expected_present": present, "expected": value, "desired": {}}
	if present and not validate_session_record(value):
		_session_refused = true
		_last_posting_result = {"accepted": false, "reason": &"unsupported_session_retained"}
		return
	var previous: Dictionary = (value as Dictionary).duplicate(true)
	_pending_posting_save.expected = previous
	if (present and int(previous.session.offered_index) != previous_index) \
			or (not present and previous_index != 0):
		_last_posting_result = {"accepted": false, "reason": &"posting_identity_mismatch"}
		return
	var desired := previous.duplicate(true) if present else {
		"schema_version": NearbySectorActivityPersistenceBinding.SCHEMA_VERSION,
		"payload_kind": SESSION_KIND, "slot_id": SESSION_SLOT,
		"session": {"component_id": String(COMPONENT_ID), "generation_floor": _reward_generation_floor,
			"offered_index": previous_index, "completion": {}}}
	desired.session.offered_index = _offered_index
	_pending_posting_save.desired = JSON.parse_string(JSON.stringify(desired))
	_retry_posting_save()


func _retry_posting_save() -> void:
	if _pending_posting_save.is_empty() or _session_store == null or _session_refused:
		return
	if (_pending_posting_save.desired as Dictionary).is_empty():
		return
	var loaded: Dictionary = _session_store.call("load")
	if not loaded.get("accepted", false):
		_last_posting_result = loaded
		return
	if _session_store.call("get_loaded_source") == &"backup":
		_session_refused = true
		_last_posting_result = {"accepted": false, "reason": &"session_store_recovery_required"}
		return
	var document: Dictionary = _session_store.call("get_snapshot")
	var present := document.has(SESSION_SLOT)
	var actual: Variant = document.get(SESSION_SLOT, {})
	if present and not validate_session_record(actual):
		_session_refused = true
		_last_posting_result = {"accepted": false, "reason": &"unsupported_session_retained"}
		return
	if present and actual == _pending_posting_save.desired:
		# Publication can succeed even when its durability acknowledgement fails.
		_pending_posting_save.clear()
		_last_posting_result = {"accepted": true, "reason": &"published_posting_retained"}
		_refresh_board_label()
		return
	if present != bool(_pending_posting_save.expected_present) or actual != _pending_posting_save.expected:
		_last_posting_result = {"accepted": false, "reason": &"posting_identity_mismatch"}
		return
	document[SESSION_SLOT] = (_pending_posting_save.desired as Dictionary).duplicate(true)
	_last_posting_result = _session_store.call("commit", document, int(_session_store.call("get_generation")),
		"heavy-breach-posting-%d" % (int(_session_store.call("get_generation")) + 1))
	if bool(_last_posting_result.get("accepted", false)):
		_pending_posting_save.clear()
	_refresh_board_label()


func get_generation() -> int:
	return _generation


## Player-facing prompt consumed by GameFlow's generic station-interaction
## discovery. Production deliberately arms here and launches only after a real
## craft departs; isolated callers may still use [method interact] for the
## immediate board-owned contract exercised by the component tests.
func get_interaction_prompt() -> String:
	if _session_refused:
		return "SAVE RECOVERY REQUIRED"
	if not _pending_posting_save.is_empty():
		return "[ E ]  POSTING SAVE PENDING — INTERACT TO RETRY"
	if not _pending_reward_request.is_empty():
		return "[ E ]  REWARD SAVE PENDING — INTERACT TO RETRY"
	if _board_scenario_is_running():
		return "[ E ]  %s ACTIVE" % _scenario_title(_director.get_active_scenario())
	if _sortie_armed:
		return "[ E ]  CANCEL %s SORTIE" % _scenario_title(get_offered_scenario())
	if get_offered_scenario() == EncounterScenarioDirector.SCENARIO_PAIRED_WING:
		return "SOLO ONLY — PAIRED WING UNAVAILABLE" if not _director.is_paired_wing_solo_available() else "[ E ]  ARM PAIRED WING SORTIE — NO CREDIT REWARD"
	return "[ E ]  ARM %s SORTIE" % _scenario_title(get_offered_scenario())


## Whether this board currently has a sortie worth presenting: armed here, or a
## board-admitted scenario running on the director. It reports exactly what
## `get_snapshot()`'s `sortie_armed` and `director` fields do, for the
## coordinator's per-frame poll, without building that whole detached record.
func is_sortie_presentable() -> bool:
	if _sortie_armed:
		return true
	return is_instance_valid(_director) and _director.is_board_sortie_running()


## The contract the next armed sortie launches.
func get_offered_scenario() -> StringName:
	return OFFERED_SCENARIOS[posmod(_offered_index, OFFERED_SCENARIOS.size())]


func is_sortie_armed() -> bool:
	return _sortie_armed


func get_interaction_snapshot(actor: Node, expected_generation: int = 0) -> Dictionary:
	var result := {
		"accepted": false,
		"available": false,
		"reason": &"unavailable",
		"activity_id": ACTIVITY_ID,
		"generation": _generation,
		"maximum_distance": INTERACTION_RADIUS,
		"distance": -1.0,
	}
	var requested_generation := _generation if expected_generation == 0 else expected_generation
	if requested_generation != _generation:
		result["reason"] = &"stale_generation"
		return result
	if not is_instance_valid(_director) or not is_instance_valid(_protected_objective) \
			or not _attached:
		result["reason"] = &"external_owners_unavailable"
		return result
	if not actor is Node3D or not is_instance_valid(actor) \
			or not actor.is_inside_tree() or actor.is_queued_for_deletion():
		result["reason"] = &"invalid_actor"
		return result
	var distance := (actor as Node3D).global_position.distance_to(global_position)
	result["accepted"] = true
	result["distance"] = distance
	if distance > INTERACTION_RADIUS:
		result["reason"] = &"out_of_range"
		return result
	result["available"] = true
	result["reason"] = &"ready"
	return result


## Records one physical on-foot admission without starting combat against the
## avatar. GameFlow owns the later embodied boarding/departure lifecycle and
## supplies the resulting live craft through [method launch_armed_sortie].
func arm_sortie(actor: Node, expected_generation: int = 0) -> Dictionary:
	var gate := get_interaction_snapshot(actor, expected_generation)
	if not bool(gate.get("available", false)):
		_last_result = gate.duplicate(true)
		interaction_resolved.emit(actor, _last_result.duplicate(true))
		return _last_result.duplicate(true)
	_retry_posting_save()
	if not _pending_posting_save.is_empty():
		_last_result = _result(false, &"posting_save_pending")
		interaction_resolved.emit(actor, _last_result.duplicate(true))
		return _last_result.duplicate(true)
	_retry_pending_reward()
	if _session_refused or (_session_store != null and not _pending_reward_request.is_empty()):
		_last_result = _result(false, &"earned_reward_pending")
		interaction_resolved.emit(actor, _last_result.duplicate(true))
		return _last_result.duplicate(true)
	if _director.is_running():
		_last_result = _result(false, &"activity_busy")
		interaction_resolved.emit(actor, _last_result.duplicate(true))
		return _last_result.duplicate(true)
	if _sortie_armed:
		_last_result = {
			"accepted": true,
			"reason": &"sortie_already_armed",
			"generation": _generation,
			"sortie_generation": _sortie_generation,
			"snapshot": get_snapshot(),
		}.duplicate(true)
		interaction_resolved.emit(actor, _last_result.duplicate(true))
		return _last_result.duplicate(true)
	if get_offered_scenario() == EncounterScenarioDirector.SCENARIO_PAIRED_WING and not _director.is_paired_wing_solo_available():
		_last_result = _result(false, &"paired_wing_solo_only")
		interaction_resolved.emit(actor, _last_result.duplicate(true))
		return _last_result.duplicate(true)
	_sortie_generation += 1
	_sortie_armed = true
	_armed_actor_instance_id = actor.get_instance_id()
	_last_result = {
		"accepted": true,
		"reason": &"sortie_armed",
		"generation": _generation,
		"sortie_generation": _sortie_generation,
		"snapshot": get_snapshot(),
	}.duplicate(true)
	interaction_resolved.emit(actor, _last_result.duplicate(true))
	snapshot_changed.emit(get_snapshot())
	return _last_result.duplicate(true)


## Converts the retained admission into the existing director-owned encounter.
## Range was already proven at arm time; this seam validates only the board
## generation and the caller-owned live flight target. A rejected launch keeps
## the arm so a transient departure-ordering issue can be retried safely.
func launch_armed_sortie(target: Node3D, expected_sortie_generation: int) -> Dictionary:
	if not _pending_posting_save.is_empty():
		return _result(false, &"posting_save_pending")
	if expected_sortie_generation != _sortie_generation:
		return _result(false, &"stale_sortie_generation")
	if not _sortie_armed:
		return _result(false, &"sortie_not_armed")
	if not _attached or not is_instance_valid(_director) \
			or not is_instance_valid(_protected_objective):
		return _result(false, &"external_owners_unavailable")
	if not is_instance_valid(target) or not target.is_inside_tree() \
			or target.is_queued_for_deletion() \
			or (target.has_method(&"is_destroyed") and bool(target.call(&"is_destroyed"))):
		return _result(false, &"invalid_sortie_target")
	if _director.is_running():
		return _result(false, &"activity_busy")
	var scenario_id := get_offered_scenario()
	var accepted := _begin_offered_scenario(target)
	if accepted:
		_sortie_armed = false
		_armed_actor_instance_id = 0
		_active_director_generation = _director.get_scenario_generation()
		_active_scenario_id = scenario_id
	_last_result = {
		"accepted": accepted,
		"reason": _started_reason(scenario_id) if accepted else &"director_rejected_start",
		"scenario": scenario_id,
		"generation": _generation,
		"sortie_generation": _sortie_generation,
		"director_generation": _director.get_scenario_generation(),
		"snapshot": get_snapshot(),
	}.duplicate(true)
	interaction_resolved.emit(target, _last_result.duplicate(true))
	snapshot_changed.emit(get_snapshot())
	return _last_result.duplicate(true)


## Session ownership transition invalidates a retained solo admission even
## when the avatar is away from the board. It grants no launch or reward.
func cancel_solo_wing_for_network() -> void:
	if get_offered_scenario() != EncounterScenarioDirector.SCENARIO_PAIRED_WING \
			or not _sortie_armed or not is_instance_valid(_director) \
			or _director.is_paired_wing_solo_available():
		return
	_sortie_armed = false
	_sortie_generation += 1
	_armed_actor_instance_id = 0
	snapshot_changed.emit(get_snapshot())


func interact(actor: Node = null, expected_generation: int = 0) -> bool:
	var gate := get_interaction_snapshot(actor, expected_generation)
	if not bool(gate.get("available", false)):
		_last_result = gate.duplicate(true)
		interaction_resolved.emit(actor, _last_result.duplicate(true))
		return false
	_retry_posting_save()
	if not _pending_posting_save.is_empty():
		_last_result = _result(false, &"posting_save_pending")
		interaction_resolved.emit(actor, _last_result.duplicate(true))
		return false
	_retry_pending_reward()
	if _session_refused or (_session_store != null and not _pending_reward_request.is_empty()):
		_last_result = _result(false, &"earned_reward_pending")
		interaction_resolved.emit(actor, _last_result.duplicate(true))
		return false
	if _director.is_running():
		_last_result = _result(false, &"activity_busy")
		interaction_resolved.emit(actor, _last_result.duplicate(true))
		return false
	var scenario_id := get_offered_scenario()
	var accepted := _begin_offered_scenario(actor as Node3D)
	if accepted:
		_active_scenario_id = scenario_id
	_last_result = {
		"accepted": accepted,
		"reason": _started_reason(scenario_id) if accepted else &"director_rejected_start",
		"scenario": scenario_id,
		"generation": _generation,
		"director_generation": _director.get_scenario_generation(),
		"snapshot": get_snapshot(),
	}.duplicate(true)
	if accepted:
		_sortie_armed = false
		_armed_actor_instance_id = 0
		_active_director_generation = _director.get_scenario_generation()
	interaction_resolved.emit(actor, _last_result.duplicate(true))
	snapshot_changed.emit(get_snapshot())
	return accepted


## Recovery is physical-board gated just like start. It aborts a live director
## first, then advances this board generation so stale callers cannot restart.
func abort_and_reset(actor: Node, expected_generation: int = 0) -> Dictionary:
	var gate := get_interaction_snapshot(actor, expected_generation)
	if not bool(gate.get("accepted", false)) or not bool(gate.get("available", false)):
		_last_result = gate.duplicate(true)
		return _last_result.duplicate(true)
	var aborted := false
	if _board_scenario_is_running():
		_director.abort(EncounterScenarioDirector.OUTCOME_WITHDRAWN)
		aborted = true
	_active_director_generation = 0
	_active_scenario_id = &""
	_sortie_armed = false
	_sortie_generation += 1
	_armed_actor_instance_id = 0
	_generation += 1
	_last_result = {
		"accepted": true,
		"reason": &"reset",
		"aborted": aborted,
		"generation": _generation,
		"snapshot": get_snapshot(),
	}.duplicate(true)
	snapshot_changed.emit(get_snapshot())
	return _last_result.duplicate(true)


func get_last_result() -> Dictionary:
	return _last_result.duplicate(true)


func get_reward_handoff_snapshot() -> Dictionary:
	return {
		"configured": _reward_adapter != null,
		"highest_reward_generation": _highest_reward_generation,
		"pending_reward_generation": int(_pending_reward_request.get("generation", 0)),
		"last_result": _last_reward_result.duplicate(true),
		"adapter": _reward_adapter.call("get_snapshot")
			if _reward_adapter != null else {},
		"reward_authority": false,
	}.duplicate(true)


func get_snapshot() -> Dictionary:
	var director_snapshot := (
		_director.get_audit_report() if is_instance_valid(_director) else {}
	)
	return {
		"component_id": COMPONENT_ID,
		"activity_id": ACTIVITY_ID,
		"generation": _generation,
		"active_director_generation": _active_director_generation,
		"sortie_armed": _sortie_armed,
		"sortie_generation": _sortie_generation,
		"offered_scenario": get_offered_scenario(),
		"active_scenario": _active_scenario_id,
		"armed_actor_instance_id": _armed_actor_instance_id,
		"attached": _attached,
		"configured": is_instance_valid(_director) and is_instance_valid(_protected_objective),
		"director_instance_id": _director.get_instance_id()
			if is_instance_valid(_director) else 0,
		"combat_authority_instance_id": _combat_authority.get_instance_id()
			if is_instance_valid(_combat_authority) else 0,
		"protected_objective": String(_protected_objective.name)
			if is_instance_valid(_protected_objective) else "",
		"director": director_snapshot.duplicate(true),
		"last_result": _last_result.duplicate(true),
		"reward_handoff": get_reward_handoff_snapshot(),
		"posting_save_pending": not _pending_posting_save.is_empty(),
		"posting_save_result": _last_posting_result.duplicate(true),
		"authority": {
			"board_admission": true,
			"combat": false,
			"damage": false,
			"objective": false,
			"reward": false,
		},
		"process_loops": int(is_processing()) + int(is_physics_processing()),
		"presentation": {
			"silhouette": &"diamond_activity_board",
			"signage": &"heavy_breach_activity_board",
			"geometry_nodes": 3,
			"label_nodes": 1,
			"custom_materials": 1,
			"lights": 0,
			"pulsing": false,
			"interaction_radius": INTERACTION_RADIUS,
		},
	}.duplicate(true)


func _on_scenario_concluded(scenario_id: StringName, outcome: StringName) -> void:
	if not OFFERED_SCENARIOS.has(scenario_id) or _active_director_generation < 1:
		return
	# Only the generation this board launched may conclude it; a guided-phase
	# torpedo run cycled by the director is not a board sortie and pays nothing.
	if not _active_scenario_id.is_empty() and scenario_id != _active_scenario_id:
		return
	if not is_instance_valid(_director) or not _director.is_concluded() \
			or _director.get_outcome() != outcome or _director.get_active_scenario() != scenario_id \
			or _director.get_scenario_generation() != _active_director_generation:
		return
	var generation := maxi(_active_director_generation, _reward_generation_floor + 1)
	if _audio_binding != null:
		_audio_binding.present_terminal(scenario_id, outcome, _active_director_generation)
	var previous_index := _offered_index
	_offered_index = posmod(_offered_index + 1, OFFERED_SCENARIOS.size())
	if outcome == EncounterScenarioDirector.OUTCOME_CLEARED \
			and scenario_id in [EncounterScenarioDirector.SCENARIO_HEAVY_BREACH, EncounterScenarioDirector.SCENARIO_TORPEDO_RUN] \
			and _reward_adapter != null and generation > _highest_reward_generation:
		var request := {
			"activity_id": _reward_activity_id(scenario_id),
			"state_id": &"concluded",
			"outcome": outcome,
			"generation": generation,
			"scenario": scenario_id,
			"protected_objective": (
				String(_protected_objective.name)
				if is_instance_valid(_protected_objective) else ""
			),
		}.duplicate(true)
		_reward_generation_floor = generation
		_submit_reward_request(request)
	if not (outcome == EncounterScenarioDirector.OUTCOME_CLEARED and scenario_id in [EncounterScenarioDirector.SCENARIO_HEAVY_BREACH, EncounterScenarioDirector.SCENARIO_TORPEDO_RUN]):
		_queue_posting_save(previous_index)
	_active_director_generation = 0
	_active_scenario_id = &""
	# Post the next contract. Any concluded sortie rotates, so a failed run
	# still offers the other fight next rather than repeating the same one.
	_refresh_board_label()
	snapshot_changed.emit(get_snapshot())


func _submit_reward_request(request: Dictionary) -> void:
	if _reward_request_active or _session_refused:
		return
	if not _valid_generation(request.get("generation")):
		_last_reward_result = _result(false, &"reward_generation_exhausted")
		return
	_reward_request_active = true
	_pending_reward_request = request.duplicate(true)
	if _session_store != null:
		var persisted := _persist_earned_request(request)
		if not persisted.get("accepted", false) or _pending_reward_request.is_empty():
			_last_reward_result = persisted
			_reward_request_active = false
			_refresh_board_label()
			return
	var generation := int(request.get("generation", 0))
	_last_reward_result = _reward_adapter.call("consume", request, generation)
	if bool(_last_reward_result.get("accepted", false)):
		_highest_reward_generation = maxi(_highest_reward_generation, generation)
		_pending_reward_request.clear()
		if _audio_binding != null:
			_audio_binding.present_reward(_last_reward_result, generation)
	elif _session_store != null:
		# A failed durability acknowledgement can follow successful publication.
		# Reload the atomic paid flag before any retry can downgrade it.
		var loaded: Dictionary = _session_store.call("load")
		if loaded.get("accepted", false) and _session_store.call("get_loaded_source") == &"backup":
			_session_refused = true
		elif loaded.get("accepted", false):
			var saved: Variant = (_session_store.call("get_snapshot") as Dictionary).get(SESSION_SLOT)
			if validate_session_record(saved) and int(saved.session.generation_floor) == generation \
					and not saved.session.completion.is_empty() and saved.session.completion.reward_granted:
				_adopt_terminal_session(saved.session)
				_last_reward_result = _result(true, &"published_payment_reconciled")
	elif StringName(_last_reward_result.get("reason", &"")) != &"reward_callback_rejected":
		_pending_reward_request.clear()
	_reward_request_active = false
	_refresh_board_label()


func _retry_pending_reward() -> void:
	if _pending_reward_request.is_empty() or _reward_adapter == null:
		return
	_submit_reward_request(_pending_reward_request.duplicate(true))


func _board_scenario_is_running() -> bool:
	return is_instance_valid(_director) and _director.is_running() \
		and OFFERED_SCENARIOS.has(_director.get_active_scenario())


func _begin_offered_scenario(target: Node3D) -> bool:
	match get_offered_scenario():
		EncounterScenarioDirector.SCENARIO_PAIRED_WING:
			return _director.begin_board_paired_wing(target)
		EncounterScenarioDirector.SCENARIO_PERIMETER_HOLD:
			if not is_instance_valid(_perimeter_asset):
				return false
			var renewed := _perimeter_asset.renew(_perimeter_asset.handle_generation)
			if not bool(renewed.get("accepted", false)):
				return false
			return _director.begin_perimeter_hold(target, _perimeter_asset)
		EncounterScenarioDirector.SCENARIO_TORPEDO_RUN:
			return _director.begin_torpedo_run(target)
		_:
			return _director.begin_heavy_breach(target, _protected_objective)


func _reward_activity_id(scenario_id: StringName) -> StringName:
	if scenario_id == EncounterScenarioDirector.SCENARIO_TORPEDO_RUN:
		return TORPEDO_RUN_ACTIVITY_ID
	return ACTIVITY_ID if scenario_id == EncounterScenarioDirector.SCENARIO_HEAVY_BREACH else &""


func _started_reason(scenario_id: StringName) -> StringName:
	if scenario_id == EncounterScenarioDirector.SCENARIO_PAIRED_WING:
		return &"paired_wing_started"
	if scenario_id == EncounterScenarioDirector.SCENARIO_PERIMETER_HOLD:
		return &"perimeter_hold_started"
	if scenario_id == EncounterScenarioDirector.SCENARIO_TORPEDO_RUN:
		return &"torpedo_run_started"
	return &"heavy_breach_started"


func _scenario_title(scenario_id: StringName) -> String:
	return str(SCENARIO_TITLES.get(scenario_id, "HEAVY BREACH"))


## The header keeps its authored text while Heavy Breach is posted and adds one
## line naming any other posted contract, so the board reads from across the deck.
func _refresh_board_label() -> void:
	var label := get_node_or_null(^"ActivityLabel") as Label3D
	if label == null:
		return
	if _session_refused:
		label.text = "%s\nSAVE RECOVERY REQUIRED" % LABEL_BASE_TEXT
		return
	if not _pending_posting_save.is_empty():
		label.text = "%s\nPOSTING SAVE PENDING\nINTERACT TO RETRY" % LABEL_BASE_TEXT
		return
	if not _pending_reward_request.is_empty():
		label.text = "%s\nREWARD SAVE PENDING\nINTERACT TO RETRY" % LABEL_BASE_TEXT
		return
	var offered := get_offered_scenario()
	label.text = LABEL_BASE_TEXT if offered == EncounterScenarioDirector.SCENARIO_HEAVY_BREACH \
		else "%s\nPOSTED: %s" % [LABEL_BASE_TEXT, _scenario_title(offered)]

	if offered == EncounterScenarioDirector.SCENARIO_PAIRED_WING:
		label.text += "\nSOLO — NO CREDIT REWARD"


func _build_physical_board() -> void:
	var body := StaticBody3D.new()
	body.name = "CollisionBackedConsole"
	body.collision_layer = PhysicsLayers.WORLD_BODY_LAYER
	body.collision_mask = PhysicsLayers.WORLD_BODY_MASK
	add_child(body)
	var body_shape := CollisionShape3D.new()
	body_shape.name = "Collision"
	var pedestal_shape := BoxShape3D.new()
	pedestal_shape.size = PEDESTAL_SIZE
	body_shape.shape = pedestal_shape
	body_shape.position = CONSOLE_OFFSET + Vector3(0.0, -0.5, 0.0)
	body.add_child(body_shape)
	var pedestal_mesh := MeshInstance3D.new()
	pedestal_mesh.name = "Pedestal"
	# A fixed housing chamfer catches the station's edge light without changing
	# the pedestal's exact outer bounds or its separate collision box.
	pedestal_mesh.mesh = StationSurfaceKit.rounded_box_mesh_with_bevel(
		PEDESTAL_SIZE, HOUSING_CHAMFER
	)
	pedestal_mesh.position = body_shape.position
	body.add_child(pedestal_mesh)
	var console := MeshInstance3D.new()
	console.name = "ActivityBoardConsole"
	console.mesh = StationSurfaceKit.rounded_box_mesh_with_bevel(
		BOARD_SIZE, HOUSING_CHAMFER
	)
	console.position = CONSOLE_OFFSET + Vector3(0.0, 0.62, 0.0)
	body.add_child(console)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("4d2d17")
	material.metallic = 0.45
	material.roughness = 0.3
	material.emission_enabled = true
	material.emission = Color("ff9b39")
	material.emission_energy_multiplier = 0.35
	console.material_override = material
	var header := MeshInstance3D.new()
	header.name = "ActivityBoardSilhouette"
	var header_box := BoxMesh.new()
	header_box.size = HEADER_SIZE
	header.mesh = header_box
	header.position = HEADER_POSITION
	header.rotation.z = PI * 0.25
	# Reuse the console material so the shape adds no retained material or light.
	header.material_override = material
	body.add_child(header)
	var label := Label3D.new()
	label.name = "ActivityLabel"
	label.text = LABEL_BASE_TEXT
	label.font_size = 25
	label.modulate = Color("ffd08e")
	label.position = CONSOLE_OFFSET + Vector3(0.0, 1.5, 1.04)
	label.pixel_size = 0.0048
	label.outline_size = 5
	add_child(label)
	var interaction_shape := CollisionShape3D.new()
	interaction_shape.name = "InteractionCollision"
	var interaction_box := BoxShape3D.new()
	interaction_box.size = Vector3(2.4, 2.2, 1.8)
	interaction_shape.shape = interaction_box
	interaction_shape.position = CONSOLE_OFFSET + Vector3(0.0, 0.25, 0.45)
	add_child(interaction_shape)


func _result(accepted: bool, reason: StringName) -> Dictionary:
	return {"accepted": accepted, "reason": reason, "snapshot": get_snapshot()}
