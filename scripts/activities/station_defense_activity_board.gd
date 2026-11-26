class_name StationDefenseActivityBoard
extends Area3D

## Physical station-side request adapter for the production defense encounter.
## StationDefenseEncounterContent/Host remains the activity authority and the
## injected LiveCombatAuthority remains the only combat resolver.

signal interaction_resolved(actor: Node, result: Dictionary)

const COMPONENT_ID: StringName = &"station-defense-activity-board"
const ACTIVITY_ID: StringName = &"shipyard_perimeter_defense"
const REWARD_ADAPTER := preload("res://scripts/world/nearby_activity_reward_adapter.gd")
const SESSION_ADAPTER := preload("res://scripts/persistence/station_defense_session_adapter.gd")
const PERSISTENCE_BINDING := preload(
	"res://scripts/persistence/nearby_sector_activity_persistence_binding.gd"
)
const INTERACTION_RADIUS := 2.6
const BOARD_SIZE := Vector3(0.75, 1.35, 1.8)
const PEDESTAL_SIZE := Vector3(1.4, 1.0, 2.2)
const HOUSING_CHAMFER := 0.04
const CONSOLE_OFFSET := Vector3(1.25, 0.0, 0.0)
const STATUS_COLOR_READY := Color("8ef4f2")
const STATUS_COLOR_ACTIVE := Color("ffd27a")
const STATUS_COLOR_SECURE := Color("92efb1")
const STATUS_COLOR_RECOVERY := Color("ff9b86")
const READABILITY_ROOT_NAME := &"StationDefenseReadability"
const LOCATOR_BACKING_SIZE := Vector3(1.58, 0.70, 0.08)
const LOCATOR_BACKING_POSITION := Vector3(0.0, 1.48, 0.97)
const LOCATOR_BRACKET_SIZE := Vector3(0.12, 0.78, 0.09)
const LOCATOR_UNDERLINE_SIZE := Vector3(1.28, 0.025, 0.025)
const LOCATOR_CYAN := Color("8ef4f2")
const LOCATOR_AMBER := Color("ffd27a")

var _content: StationDefenseEncounterContent
var _combat_authority: LiveCombatAuthority
var _activity_director: ActivityDirector
var _built := false
var _last_result: Dictionary = {}
var _reward_adapter: RefCounted
var _last_reward_result: Dictionary = {}
var _highest_reward_generation := 0
var _reward_replay_generation_floor := 0
var _terminal_history: Dictionary = {}
var _session_adapter: RefCounted
var _persistence_binding: RefCounted
var _restored_session: Dictionary = {}
var _completion: Dictionary = {}
var _session_store: RefCounted
var _automatic_persistence := false
var _session_refused := false
var _reward_request_active := false
var _loading_session := false
var _launch_arm_serial := 0
var _armed_generation := -1
var _armed_actor: WeakRef
var _presentation_generation := -1
var _presentation_state_id: StringName = &"unavailable"
var _presentation_text := "AWAITING LINK"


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


func _exit_tree() -> void:
	_retire_launch_arm()


func configure_external_owners(
		content: StationDefenseEncounterContent,
		combat_authority: LiveCombatAuthority,
		activity_director: ActivityDirector
	) -> Dictionary:
	if not is_inside_tree() or is_queued_for_deletion():
		return _result(false, &"board_unavailable")
	if (
		not is_instance_valid(content)
		or not is_instance_valid(combat_authority)
		or not is_instance_valid(activity_director)
		or content.get_parent() != get_parent()
		or combat_authority.is_ancestor_of(content)
	):
		return _result(false, &"external_owner_required")
	if is_instance_valid(_content):
		if (
			_content == content
			and _combat_authority == combat_authority
			and _activity_director == activity_director
		):
			return _result(true, &"already_configured")
		return _result(false, &"already_configured")
	var configured := content.configure_external_combat_authority(combat_authority)
	if not bool(configured.get("accepted", false)):
		return _result(false, StringName(configured.get("reason", &"content_configuration_failed")))
	_content = content
	_content.tree_exiting.connect(_retire_launch_arm)
	_combat_authority = combat_authority
	_activity_director = activity_director
	if not _content.snapshot_changed.is_connected(_on_content_snapshot_changed):
		_content.snapshot_changed.connect(_on_content_snapshot_changed)
	var content_snapshot := _content.get_snapshot()
	_refresh_presentation(content_snapshot)
	_capture_safe_history(content_snapshot)
	return _result(true, &"configured")


## Configures the shared nearby-activity handoff. The callback remains the
## reward owner; this board only forwards a completed detached activity snapshot.
func configure_reward_handoff(callback: Callable) -> Dictionary:
	if _reward_adapter != null:
		return _result(false, &"reward_handoff_already_configured")
	var adapter := REWARD_ADAPTER.new() as RefCounted
	var configured: Dictionary = adapter.call(
		"configure", callback, ACTIVITY_ID, &"return_defense_report_to_shipyard"
	)
	if not bool(configured.get("accepted", false)):
		return configured
	_reward_adapter = adapter
	return _result(true, &"reward_handoff_configured")


func configure_session_persistence(store: RefCounted, slot_id: StringName, payload_namespace: String = "") -> bool:
	if _persistence_binding != null or store == null or slot_id.is_empty():
		return false
	_session_adapter = SESSION_ADAPTER.new() as RefCounted
	_persistence_binding = PERSISTENCE_BINDING.new() as RefCounted
	if not bool(_persistence_binding.call(
		"configure", store, _session_adapter, slot_id, payload_namespace, not payload_namespace.is_empty()
	)):
		_session_adapter = null
		_persistence_binding = null
		return false
	_session_store = store
	_automatic_persistence = not payload_namespace.is_empty()
	return true


func save_session(expected_store_generation: int, commit_id: String) -> Dictionary:
	if _persistence_binding == null:
		return _result(false, &"persistence_not_configured")
	return _persistence_binding.call(
		"save", get_session_persistence_snapshot(), expected_store_generation, commit_id
	)


func load_session() -> Dictionary:
	if _persistence_binding == null or not is_instance_valid(_content):
		return _result(false, &"persistence_not_configured")
	var loaded: Dictionary = _persistence_binding.call("load")
	if not bool(loaded.get("accepted", false)):
		_session_refused = loaded.get("reason") != &"session_absent"
		_refresh_presentation(_content.get_snapshot())
		return loaded
	var session := loaded.get("session", {}) as Dictionary
	var history := session.get("history", {}) as Dictionary
	_loading_session = true
	var restored := _content.restore_terminal_session_history(history)
	_loading_session = false
	if not bool(restored.get("accepted", false)):
		return restored
	_session_refused = false
	if _last_reward_result.get("reason") == &"session_store_recovery_required":
		_last_reward_result.clear()
	_terminal_history = history.duplicate(true)
	_completion = (session.get("completion", {}) as Dictionary).duplicate(true)
	_highest_reward_generation = maxi(
		_highest_reward_generation,
		int(history.get("reward_handoff_generation", 0))
	)
	_reward_replay_generation_floor = maxi(
		_reward_replay_generation_floor,
		int(history.get("generation", 0))
	)
	if not _completion.is_empty():
		_reward_replay_generation_floor = int(_completion.generation) - 1
		if _completion.reward_granted:
			_highest_reward_generation = int(_completion.generation)
	_refresh_presentation(_content.get_snapshot())
	_restored_session = {
		"history": history.duplicate(true),
		"runtime_state": &"idle",
		"reward_replayable": false,
	}.duplicate(true)
	return {
		"accepted": true,
		"reason": &"terminal_history_loaded_idle",
		"history": history.duplicate(true),
		"content": restored.duplicate(true),
	}.duplicate(true)


func get_session_persistence_snapshot() -> Dictionary:
	return {
		"component_id": COMPONENT_ID,
		"history": _terminal_history.duplicate(true),
		"completion": _completion.duplicate(true),
		"restored_session": _restored_session.duplicate(true),
		"store_authority": false,
		"active_runtime_state_persisted": false,
		"combat_sources_persisted": false,
		"asset_damage_persisted": false,
		"leases_persisted": false,
		"reward_replayable": false,
	}.duplicate(true)


func get_interaction_snapshot(actor: Node, expected_generation: int) -> Dictionary:
	var generation := _content.get_generation() if is_instance_valid(_content) else 0
	var result := {
		"accepted": false,
		"available": false,
		"reason": &"unavailable",
		"activity_id": ACTIVITY_ID,
		"generation": generation,
		"maximum_distance": INTERACTION_RADIUS,
		"distance": -1.0,
	}
	if expected_generation != generation:
		result["reason"] = &"stale_generation"
		return result
	if not is_instance_valid(actor) or not actor is Node3D or not actor.is_inside_tree() \
			or actor.is_queued_for_deletion() or not is_instance_valid(_content) or not _content.is_content_ready():
		result["reason"] = &"invalid_actor_or_content"
		return result
	var distance := (actor as Node3D).global_position.distance_to(global_position)
	result["distance"] = distance
	result["accepted"] = true
	if distance > INTERACTION_RADIUS:
		result["reason"] = &"out_of_range"
		return result
	if not is_instance_valid(_activity_director) or not _activity_director.is_inside_tree():
		result["reason"] = &"activity_director_unavailable"
		return result
	result["available"] = true
	result["reason"] = &"ready"
	return result


## Read-only selection for the ordinary station E handler. A debt retry is one
## action even when it settles synchronously; resetting needs a separate press.
## Direct interact(), Nearby UI and explicit reset/recover retain their APIs.
func get_physical_interaction_action() -> StringName:
	if _session_refused:
		return &"save_recovery"
	if _has_pending_reward():
		return &"retry_reward"
	if not is_instance_valid(_content) or not _content.is_content_ready():
		return &"unavailable"
	if bool(get_launch_arm_snapshot().armed):
		return &"cancel"
	match _presentation_state_id:
		&"idle":
			return &"deploy"
		&"active":
			return &"status"
		&"completed", &"failed", &"aborted", &"timed_out":
			return &"reset"
	return &"unavailable"


func get_interaction_prompt() -> String:
	match get_physical_interaction_action():
		&"deploy":
			return "[ E ]  DEPLOY STATION DEFENSE"
		&"retry_reward":
			return "[ E ]  REPORT PENDING — INTERACT TO RETRY"
		&"cancel":
			return "[ E ]  CANCEL ARMED DEFENSE — BOARD A CRAFT AND DEPART"
		&"reset":
			return "[ E ]  RESET STATION DEFENSE"
		&"status":
			return "STATION DEFENSE ACTIVE — " + _presentation_text.replace("\n", " / ")
		&"save_recovery":
			return "SAVE RECOVERY REQUIRED"
	return "STATION DEFENSE UNAVAILABLE"


func interact(actor: Node = null) -> bool:
	var generation := _content.get_generation() if is_instance_valid(_content) else 0
	var gate := get_interaction_snapshot(actor, generation)
	if not bool(gate.get("available", false)):
		_last_result = gate.duplicate(true)
		interaction_resolved.emit(actor, _last_result.duplicate(true))
		return false
	if not bool(get_launch_arm_snapshot().armed):
		_retire_launch_arm()
	if _session_refused:
		_last_result = _result(false, &"session_restore_refused")
	elif _has_pending_reward():
		_request_completed_reward({})
		_last_result = _result(not _has_pending_reward(), &"reward_pending" if _has_pending_reward() else &"reward_settled")
	elif bool(get_launch_arm_snapshot().armed):
		_retire_launch_arm()
		_refresh_presentation(_content.get_snapshot())
		_last_result = _result(true, &"launch_arm_cancelled")
	else:
		var activity := (_content.get_snapshot().get("host", {}) as Dictionary).get("activity", {}) as Dictionary
		if activity.get("state_id") != &"idle":
			_last_result = _result(false, &"idle_required")
		else:
			_launch_arm_serial += 1
			_armed_generation = generation
			_armed_actor = weakref(actor)
			actor.tree_exiting.connect(_retire_launch_arm, CONNECT_ONE_SHOT)
			_refresh_presentation(_content.get_snapshot())
			_last_result = _result(true, &"launch_armed")
	interaction_resolved.emit(actor, _last_result.duplicate(true))
	return bool(_last_result.get("accepted", false))


## Runtime request only: GameFlow calls this after its authoritative physical
## departure has retired the exact occupied berth. The host remains the sole
## encounter/timer owner and direct content starts retain their existing API.
func launch_armed(actor: Node, current_content: StationDefenseEncounterContent, expected_arm_id: int) -> Dictionary:
	var arm := get_launch_arm_snapshot()
	if not bool(arm.armed) or actor != _armed_actor.get_ref() \
			or current_content != _content or expected_arm_id != _launch_arm_serial:
		return _result(false, &"current_launch_arm_required")
	if _session_refused or _has_pending_reward():
		return _result(false, &"reward_or_session_blocked")
	var generation := _armed_generation
	_retire_launch_arm()
	_last_result = _content.start(generation)
	_refresh_presentation(_content.get_snapshot())
	return _last_result.duplicate(true)


func get_launch_arm_snapshot() -> Dictionary:
	var actor := _armed_actor.get_ref() as Node if _armed_actor != null else null
	# The content's activity record is a read-only observation, so it is only
	# built once every cheaper condition already holds. A disarmed board, which
	# is polled for the music layer and the HUD, never builds it at all.
	var armed: bool = _armed_generation >= 0 and is_inside_tree() and not is_queued_for_deletion() \
		and is_instance_valid(actor) and actor.is_inside_tree() and not actor.is_queued_for_deletion() \
		and is_instance_valid(_content) and _content.is_inside_tree() and not _content.is_queued_for_deletion() \
		and _content.get_parent() == get_parent() and _content.is_content_ready() \
		and _content.get_generation() == _armed_generation \
		and _content.get_host_activity_snapshot().get("state_id") == &"idle"
	return {
		"armed": armed,
		"arm_id": _launch_arm_serial if armed else 0,
		"generation": _armed_generation if armed else -1,
		"actor_instance_id": actor.get_instance_id() if armed else 0,
		"content_instance_id": _content.get_instance_id() if armed else 0,
	}.duplicate(true)


func _retire_launch_arm() -> void:
	var was_armed := _armed_generation >= 0
	if _armed_actor != null:
		var actor := _armed_actor.get_ref() as Node
		if is_instance_valid(actor) and actor.tree_exiting.is_connected(_retire_launch_arm):
			actor.tree_exiting.disconnect(_retire_launch_arm)
	_armed_actor = null
	_armed_generation = -1
	if was_armed and is_instance_valid(_content) and is_inside_tree() and not is_queued_for_deletion():
		_refresh_presentation(_content.get_snapshot())


## Physical recovery seam. Active encounters abort before reset; terminal
## encounters reset directly. The content remains the sole lifecycle owner.
func abort_and_reset(actor: Node, expected_generation: int) -> Dictionary:
	var gate := get_interaction_snapshot(actor, expected_generation)
	if not bool(gate.get("available", false)):
		_last_result = gate.duplicate(true)
		return _last_result.duplicate(true)
	var activity := (_content.get_snapshot().get("host", {}) as Dictionary).get(
		"activity", {}
	) as Dictionary
	var state_id := StringName(activity.get("state_id", &""))
	if _session_refused:
		return _result(false, &"session_restore_refused")
	if _has_pending_reward():
		_request_completed_reward(activity)
		if _has_pending_reward():
			return _result(false, &"reward_pending")
		if state_id == &"idle":
			return _result(true, &"reward_settled")
	if bool(get_launch_arm_snapshot().armed):
		_retire_launch_arm()
		_refresh_presentation(_content.get_snapshot())
		_last_result = _result(true, &"launch_arm_cancelled")
		return _last_result.duplicate(true)
	# Resetting discards the completed run, so settle an owed reward first.
	if state_id == &"completed":
		_request_completed_reward(activity)
	var aborted: Dictionary = {}
	if state_id == &"active":
		aborted = _content.abort(expected_generation)
		if not bool(aborted.get("accepted", false)):
			_last_result = aborted.duplicate(true)
			return _last_result.duplicate(true)
	var reset_result := _content.reset(expected_generation)
	_last_result = {
		"accepted": bool(reset_result.get("accepted", false)),
		"reason": reset_result.get("reason", &"reset_rejected"),
		"aborted": aborted.duplicate(true),
		"reset": reset_result.duplicate(true),
	}.duplicate(true)
	return _last_result.duplicate(true)


## Physical second-chance seam. A failed run the content still considers
## recoverable resumes at the wave it died on; everything else is refused and
## the player uses the ordinary reset. Losing never strands him either way.
func recover(actor: Node, expected_generation: int) -> Dictionary:
	var gate := get_interaction_snapshot(actor, expected_generation)
	if not bool(gate.get("available", false)):
		_last_result = gate.duplicate(true)
		return _last_result.duplicate(true)
	_last_result = _content.recover(expected_generation)
	return _last_result.duplicate(true)


func get_last_result() -> Dictionary:
	return _last_result.duplicate(true)


func get_reward_handoff_snapshot() -> Dictionary:
	return {
		"configured": _reward_adapter != null,
		"reward_pending": _has_pending_reward(),
		"pending_generation": int(_completion.get("generation", 0)) if _has_pending_reward() else 0,
		"highest_reward_generation": _highest_reward_generation,
		"replay_generation_floor": _reward_replay_generation_floor,
		"last_result": _last_reward_result.duplicate(true),
		"adapter": (
			_reward_adapter.call("get_snapshot")
			if _reward_adapter != null else {}
		),
		"reward_authority": false,
	}.duplicate(true)


func get_snapshot() -> Dictionary:
	return {
		"component_id": COMPONENT_ID,
		"activity_id": ACTIVITY_ID,
		"configured": is_instance_valid(_content),
		"content_instance_id": _content.get_instance_id() if is_instance_valid(_content) else 0,
		"combat_authority_instance_id": (
			_combat_authority.get_instance_id() if is_instance_valid(_combat_authority) else 0
		),
		"activity_director_instance_id": (
			_activity_director.get_instance_id() if is_instance_valid(_activity_director) else 0
		),
		"last_result": _last_result.duplicate(true),
		"launch_arm": get_launch_arm_snapshot(),
		"reward_handoff": get_reward_handoff_snapshot(),
		"session_persistence": get_session_persistence_snapshot(),
		"combat_authority": false,
		"activity_authority": false,
		"health_authority": false,
		"reward_authority": false,
		"ship_motion_authority": false,
		"process_loops": int(is_processing()) + int(is_physics_processing()),
		"presentation": get_presentation_snapshot(),
	}.duplicate(true)


func get_presentation_snapshot() -> Dictionary:
	return {
		"generation": _presentation_generation,
		"state_id": _presentation_state_id,
		"text": _presentation_text,
		"snapshot_driven": true,
		"steady": true,
		"readability_geometry_nodes": 4,
		"label_nodes": 2,
		"lights": 0,
		"pulsing": false,
	}.duplicate(true)


func _on_content_snapshot_changed(snapshot: Dictionary) -> void:
	if not bool(get_launch_arm_snapshot().armed):
		_retire_launch_arm()
	if _loading_session:
		_refresh_presentation(snapshot)
		return
	var host := snapshot.get("host", {}) as Dictionary
	var activity := (host.get("activity", {}) as Dictionary).duplicate(true)
	var generation := int(activity.get("generation", 0))
	if generation < _presentation_generation:
		return
	# Only the current production owner can establish an earned handoff. A stale
	# emitted presentation/history dictionary is never a completion authority.
	var live := (_content.get_snapshot().get("host", {}) as Dictionary).get("activity", {}) as Dictionary
	if live.get("state_id") == &"active" and not _has_pending_reward():
		_completion.clear()
	if live.get("state_id") == &"completed" and generation == int(live.get("generation", -1)) \
			and _reward_adapter != null and _completion.is_empty() and generation > _reward_replay_generation_floor:
		_completion = {"activity_id": ACTIVITY_ID, "generation": generation, "reward_requested": true, "reward_granted": false}
	if not _has_pending_reward():
		_capture_safe_history(snapshot)
	elif live.get("state_id") == &"completed":
		_capture_safe_history(_content.get_snapshot())
	_request_completed_reward(activity)
	_refresh_presentation(snapshot)
	if not _has_pending_reward() and StringName(activity.get("state_id", &"")) == &"idle":
		_completion.clear()
		if _automatic_persistence:
			_persist_session()


## Pays a completed run once. A rejected handoff (the store could not commit)
## stays owed: every later completed snapshot and the physical reset retry it,
## and the adapter's generation fence prevents a second grant.
func _has_pending_reward() -> bool:
	return not _completion.is_empty() and not bool(_completion.get("reward_granted", false))


func _persist_session() -> Dictionary:
	return save_session(int(_session_store.call("get_generation")), "station-defense-session-%d" % (int(_session_store.call("get_generation")) + 1))


func _request_completed_reward(_activity_snapshot: Dictionary) -> void:
	if _reward_request_active or _reward_adapter == null or not _has_pending_reward() or _session_refused:
		return
	_reward_request_active = true
	var generation := int(_completion.generation)
	if _automatic_persistence:
		# Refresh after a postpublication failure before attempting a checkpoint;
		# a durable paid acknowledgement must never be downgraded to unpaid.
		var loaded: Dictionary = _session_store.call("load")
		if not loaded.get("accepted", false):
			_last_reward_result = loaded
			_reward_request_active = false
			return
		if not _session_store.has_method("get_loaded_source") \
				or _session_store.call("get_loaded_source") not in [&"primary", &"empty"]:
			_last_reward_result = _result(false, &"session_store_recovery_required")
			_reward_request_active = false
			_refresh_presentation(_content.get_snapshot())
			return
		var document: Dictionary = _session_store.call("get_snapshot")
		var slot_value: Variant = document.get("station_defense_session", {})
		var saved: Dictionary = {}
		if not slot_value is Dictionary:
			_last_reward_result = {"accepted": false, "reason": &"malformed_session_retained"}
			_reward_request_active = false
			return
		var slot := slot_value as Dictionary
		if not slot.is_empty():
			var checked := StationDefenseSessionAdapter.new().restore(slot.get("session"))
			if not checked.get("accepted", false) or slot.get("schema_version") != 1 or str(slot.get("slot_id", "")) != "station_defense_session" or str(slot.get("payload_kind", "")) != "nearby_sector_activity_session":
				_last_reward_result = {"accepted": false, "reason": &"unsupported_session_retained"}
				_reward_request_active = false
				return
			saved = checked.completion
		if not saved.is_empty() and int(saved.get("generation", -1)) == generation and saved.get("reward_granted") == true:
			# Route the already-paid handoff through the existing callback so its
			# ledger report refreshes too. Its paid-generation fence grants nothing.
			_reward_adapter.call("consume", {"activity_id": ACTIVITY_ID, "generation": generation, "state_id": &"completed", "outcome": &"cleared"}, generation)
			_completion.reward_granted = true
			_highest_reward_generation = generation
			_terminal_history.reward_handoff_generation = generation
			_last_reward_result = {"accepted": true, "reason": &"published_payment_reconciled"}
			_reward_request_active = false
			_refresh_presentation(_content.get_snapshot())
			return
		var persisted := _persist_session()
		if not persisted.get("accepted", false):
			_last_reward_result = persisted
			_reward_request_active = false
			return
	var activity := {"activity_id": ACTIVITY_ID, "generation": generation, "state_id": &"completed", "outcome": &"cleared"}
	_last_reward_result = _reward_adapter.call("consume", activity, generation)
	if bool(_last_reward_result.get("accepted", false)):
		_completion.reward_granted = true
		_highest_reward_generation = generation
		_terminal_history.reward_handoff_generation = generation
	_reward_request_active = false
	_refresh_presentation(_content.get_snapshot())


func _refresh_presentation(snapshot: Dictionary) -> void:
	var host := snapshot.get("host", {}) as Dictionary
	var activity := host.get("activity", {}) as Dictionary
	if activity.is_empty():
		return
	var generation := int(activity.get("generation", -1))
	if generation < _presentation_generation:
		return
	var state_id := StringName(activity.get("state_id", &"idle"))
	var recovery_available := bool(activity.get("recovery_available", false))
	var failed_wave_number := maxi(1, int(activity.get("wave_number", 1)))
	# Every live board state carries an ASCII silhouette marker in its existing
	# status label.  The marker keeps the state readable when its colour is
	# unavailable (glare, accessibility filters, or reduced-flash settings),
	# without adding geometry, lights, or a local presentation clock.
	var status_text := "[ ] READY\nDEPLOY AVAILABLE"
	var status_color := STATUS_COLOR_READY
	match state_id:
		&"active":
			var wave_number := maxi(0, int(activity.get("wave_number", 0)))
			var wave_count := maxi(wave_number, int(activity.get("wave_count", 0)))
			var roster_total := maxi(0, int(activity.get("current_wave_hostile_count", 0)))
			var roster_cleared := clampi(
				int(activity.get("current_wave_destroyed_count", 0)), 0, roster_total
			)
			var wave_active := bool(activity.get("wave_active", false))
			var delay_seconds := maxf(
				0.0, float(activity.get("wave_delay_remaining_seconds", 0.0))
			)
			if not wave_active and delay_seconds > 0.0:
				if bool(activity.get("lull_is_berth_window", false)):
					# A lull long enough to break contact, dock and patch up.
					status_text = "[~] LULL %.1f S // BERTH RUN OPEN\nNEXT WAVE %d / %d" % [
						delay_seconds, wave_number, wave_count,
					]
				else:
					status_text = "[~] NEXT WAVE %d / %d\nDEPLOY IN %.1f S" % [
						wave_number, wave_count, delay_seconds,
					]
			else:
				status_text = ">> WAVE %d / %d\nROSTER %d / %d" % [
					wave_number, wave_count, roster_cleared, roster_total
				]
			status_color = STATUS_COLOR_ACTIVE
		&"completed":
			status_text = "[=] COMPLETE // RESET REQUIRED"
			status_color = STATUS_COLOR_SECURE
		&"failed":
			if recovery_available:
				status_text = "[!] FAILED // RESUME AT WAVE %d" % failed_wave_number
				status_color = STATUS_COLOR_ACTIVE
			else:
				status_text = "[X] FAILED // RESET REQUIRED"
				status_color = STATUS_COLOR_RECOVERY
		&"aborted":
			status_text = "[X] ABORTED // RESET REQUIRED"
			status_color = STATUS_COLOR_RECOVERY
		&"timed_out":
			if recovery_available:
				status_text = "[!] TIMED OUT // RESUME AT WAVE %d" % failed_wave_number
				status_color = STATUS_COLOR_ACTIVE
			else:
				status_text = "[X] TIMED OUT // RESET REQUIRED"
				status_color = STATUS_COLOR_RECOVERY
		&"idle":
			pass
		_:
			status_text = "[?] STATUS UNAVAILABLE"
			status_color = STATUS_COLOR_RECOVERY
	if state_id == &"idle" and bool(get_launch_arm_snapshot().armed):
		status_text = "[>] ARMED // BOARD A CRAFT\nDEPART TO START DEFENSE"
		status_color = STATUS_COLOR_ACTIVE
	if _has_pending_reward():
		status_text = "[!] REPORT PENDING // INTERACT TO RETRY"
		status_color = STATUS_COLOR_ACTIVE
	if _session_refused or _last_reward_result.get("reason") == &"session_store_recovery_required":
		status_text = "[X] SAVE RECOVERY REQUIRED"
		status_color = STATUS_COLOR_RECOVERY
	_presentation_generation = generation
	_presentation_state_id = state_id
	_presentation_text = status_text
	var status_label := get_node_or_null(^"StatusLabel") as Label3D
	if status_label != null:
		status_label.text = status_text
		status_label.modulate = status_color


func _capture_safe_history(snapshot: Dictionary) -> void:
	var activity := (
		(snapshot.get("host", {}) as Dictionary).get("activity", {}) as Dictionary
	)
	var state_id := StringName(activity.get("state_id", &""))
	if state_id not in [&"idle", &"completed", &"failed"]:
		return
	_terminal_history = {
		"activity_id": ACTIVITY_ID,
		"state_id": state_id,
		"generation": int(activity.get("generation", 0)),
		"failure_reason": (
			StringName(activity.get("failure_reason", &""))
			if state_id == &"failed" else &""
		),
		"reward_handoff_generation": _highest_reward_generation,
		"reward_replayable": false,
	}.duplicate(true)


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
	material.albedo_color = Color("17424d")
	material.metallic = 0.45
	material.roughness = 0.3
	material.emission_enabled = true
	material.emission = Color("39c7d5")
	material.emission_energy_multiplier = 0.35
	console.material_override = material
	var readability := Node3D.new()
	readability.name = READABILITY_ROOT_NAME
	readability.set_meta("presentation_only", true)
	body.add_child(readability)
	var backing := MeshInstance3D.new()
	backing.name = "DefenseActivityLocator"
	var backing_box := BoxMesh.new()
	backing_box.size = LOCATOR_BACKING_SIZE
	backing.mesh = backing_box
	backing.position = CONSOLE_OFFSET + LOCATOR_BACKING_POSITION
	backing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	backing.material_override = _readability_material(Color("102a34"), 0.22)
	readability.add_child(backing)
	for side in [-1.0, 1.0]:
		var bracket := MeshInstance3D.new()
		bracket.name = "LocatorBracketPort" if side < 0.0 else "LocatorBracketStarboard"
		var bracket_box := BoxMesh.new()
		bracket_box.size = LOCATOR_BRACKET_SIZE
		bracket.mesh = bracket_box
		bracket.position = CONSOLE_OFFSET + Vector3(side * 0.76, 1.48, 1.02)
		bracket.rotation.z = side * deg_to_rad(12.0)
		bracket.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bracket.material_override = _readability_material(LOCATOR_CYAN, 0.85)
		readability.add_child(bracket)
	var underline := MeshInstance3D.new()
	underline.name = "ActivityBoardLocatorUnderline"
	var underline_box := BoxMesh.new()
	underline_box.size = LOCATOR_UNDERLINE_SIZE
	underline.mesh = underline_box
	underline.position = CONSOLE_OFFSET + Vector3(0.0, 1.16, 1.025)
	underline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	underline.material_override = _readability_material(LOCATOR_AMBER, 1.0)
	readability.add_child(underline)
	var label := Label3D.new()
	label.name = "ActivityLabel"
	label.text = "STATION DEFENSE\nACTIVITY BOARD"
	label.font_size = 18
	label.modulate = LOCATOR_CYAN
	label.position = CONSOLE_OFFSET + Vector3(0.0, 1.50, 1.04)
	label.pixel_size = 0.0047
	label.outline_size = 7
	add_child(label)
	var status_label := Label3D.new()
	status_label.name = "StatusLabel"
	status_label.text = _presentation_text
	status_label.font_size = 17
	status_label.modulate = STATUS_COLOR_READY
	status_label.position = CONSOLE_OFFSET + Vector3(0.0, 0.47, 0.94)
	status_label.pixel_size = 0.0048
	status_label.outline_size = 5
	add_child(status_label)
	var interaction_shape := CollisionShape3D.new()
	interaction_shape.name = "InteractionCollision"
	var interaction_box := BoxShape3D.new()
	interaction_box.size = Vector3(2.4, 2.2, 1.8)
	interaction_shape.shape = interaction_box
	interaction_shape.position = CONSOLE_OFFSET + Vector3(0.0, 0.25, 0.45)
	add_child(interaction_shape)


func _readability_material(color: Color, emission_energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.08
	material.roughness = 0.38
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = emission_energy
	return material


func _result(accepted: bool, reason: StringName) -> Dictionary:
	return {"accepted": accepted, "reason": reason, "snapshot": get_snapshot()}
