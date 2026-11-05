extends SceneTree

## Planet visits are solo exploration. Aurora and Rime already refused to
## launch while a session was up ("SOLO EXPLORATION ONLY"), but the Ember
## cruise and the Ember surface journey did not: a host with clients connected
## could fly to Ember. That cruise commits the common-world origin rebase,
## which translates the host's whole world -- station, fleet, player -- by
## kilometres. No peer shares that frame, so every craft pose and body the
## host kept publishing arrived on its clients displaced by the rebase delta,
## and clients' own ships were carried off the station with it.
##
## The least surprising safe rule is the one Aurora and Rime already follow:
##   A. while a session is up, the Ember cruise and the Ember surface journey
##      are refused with the same public copy, SOLO EXPLORATION ONLY;
##   B. while a cruise is engaged, neither a host nor a join is started;
##   C. once the session closes, the cruise is available again.

const MAIN_SCENE := preload("res://scenes/main.tscn")
const Store := preload("res://scripts/persistence/user_data_store.gd")
const SessionAdapter := preload("res://scripts/network/network_enet_session_adapter.gd")
const STORE_PATH := "memory://network-planetary-visit-gate-settings.json"

var _assertions := 0
var _failures: Array[String] = []


class MemoryFilesystem extends UserDataFilesystem:
	var files: Dictionary = {}
	func file_exists(path: String) -> bool: return files.has(path)
	func directory_exists(_path: String) -> bool: return false
	func ensure_parent_directory(_path: String) -> Error: return OK
	func read_bytes(path: String, maximum_bytes: int) -> Dictionary:
		if not files.has(path): return {"error": ERR_FILE_NOT_FOUND, "bytes": PackedByteArray()}
		var bytes := (files[path] as PackedByteArray).duplicate()
		return {"error": OK if bytes.size() <= maximum_bytes else ERR_FILE_CORRUPT, "bytes": bytes}
	func write_bytes_and_flush(path: String, bytes: PackedByteArray) -> Error:
		files[path] = bytes.duplicate(); return OK
	func remove_path(path: String) -> Error:
		if not files.has(path): return ERR_FILE_NOT_FOUND
		files.erase(path); return OK
	func rename_path(from_path: String, to_path: String) -> Error:
		if not files.has(from_path): return ERR_FILE_NOT_FOUND
		if files.has(to_path): return ERR_ALREADY_EXISTS
		files[to_path] = (files[from_path] as PackedByteArray).duplicate(); files.erase(from_path); return OK


func _init() -> void:
	call_deferred(&"_run")


func _run() -> void:
	var game := MAIN_SCENE.instantiate() as GameFlow
	_check(game != null, "production Main instantiates")
	if game == null:
		_finish(); return
	var store := Store.new(STORE_PATH, MemoryFilesystem.new()) as UserDataStore
	_check(game.configure_runtime_settings_persistence(store, "memory://network-visit-gate-legacy.cfg"),
		"settings persistence is isolated")
	root.add_child(game)
	set_multiplayer(SceneMultiplayer.new(), game.get_path())
	await process_frame
	await physics_frame
	await process_frame
	_check(game.get_network_ember_survey_snapshot().is_empty(),
		"solo Main exposes no passive shared Ember survey (actual %s)" % game.get_network_ember_survey_snapshot())
	var binding := game.planetary_cruise_binding
	var ship := game.get_active_ship()
	_check(binding != null and ship != null, "Main resolves its cruise binding and active ship")
	if binding == null or ship == null:
		await _cleanup(game); _finish(); return
	# A pilot seated in free flight, clear of the yard: every solo cruise gate open.
	game.set_physics_process(false)
	for fleet_ship in game.get_flyable_ships():
		fleet_ship.set_physics_process(false)
	ship.global_position = Vector3(0.0, 5_000.0, 0.0)
	ship.velocity = Vector3.ZERO
	ship.set_piloted(true)
	game.set("_piloting", true)
	game.set("_sortie_departed_berth", true)
	game.phase = GameFlow.Phase.FREE_FLIGHT
	_check(game._planetary_cruise_gate_reason() == &"",
		"solo, the seated pilot may cruise to Ember")

	# --- A: a live session refuses the Ember cruise and surface journey ------
	var port := _reserve_loopback_port()
	_check(bool(game.host_network_session(port, 2).get("accepted", false)), "the pilot hosts a session")
	var engaged := game.engage_planetary_cruise()
	_check(not bool(engaged.get("accepted", false)) and engaged.get("reason") == &"network_session_active",
		"a host may not cruise to Ember while the session is up (got %s)" % engaged.get("reason"))
	_check(not bool(binding.get_snapshot().get("engagement_requested", false)),
		"the refused cruise leaves the binding disengaged")
	var journey := game._begin_player_ember_surface_journey(1)
	_check(not bool(journey.get("accepted", false)) and journey.get("reason") == &"network_session_active",
		"a host may not start the Ember surface journey while the session is up (got %s)" % journey.get("reason"))
	var presentation := game._planetary_cruise_presentation()
	_check(not bool(presentation.get("toggle_enabled", true))
			and str(presentation.get("status_text", "")).contains("SOLO EXPLORATION ONLY"),
		"the cruise HUD says why, in Aurora's and Rime's words (got '%s')" % presentation.get("status_text"))
	game.shutdown_network_session(&"test_leave")
	_check(game.get_network_ember_survey_snapshot().is_empty(),
		"closed network lifetime retains no passive Ember survey (actual %s)" % game.get_network_ember_survey_snapshot())

	# --- C: closing the session gives the cruise back -------------------------
	_check(game._planetary_cruise_gate_reason() == &"",
		"with the session closed the cruise is available again (got %s)" % game._planetary_cruise_gate_reason())
	engaged = game.engage_planetary_cruise()
	_check(bool(engaged.get("accepted", false)) and bool(binding.get_snapshot().get("engagement_requested", false)),
		"the solo pilot engages the Ember cruise")

	# --- B: an engaged cruise refuses a new host or join ----------------------
	var hosted := game.host_network_session(_reserve_loopback_port(), 2)
	_check(not bool(hosted.get("accepted", false)) and hosted.get("status") == &"planetary_visit_active",
		"hosting is refused while the Ember cruise is engaged (got %s)" % hosted.get("status"))
	_check(game._network_session_mode == &"" and not game._network_session_is_live(),
		"the refused host leaves no session and no role")
	var joined := game.join_network_session("127.0.0.1", _reserve_loopback_port())
	_check(not bool(joined.get("accepted", false)) and joined.get("status") == &"planetary_visit_active",
		"joining is refused while the Ember cruise is engaged (got %s)" % joined.get("status"))
	game._handle_server_browser_intent({"action": &"manual_join", "address": "127.0.0.1", "port": 7777})
	_check(game._network_session_mode == &"" and not game._network_session_is_live(),
		"a browser manual join is refused while the Ember cruise is engaged")
	game.disengage_planetary_cruise(false)
	_check_stopped_session_callback_ownership(game)
	await _cleanup(game)
	_finish()


func _stop_callback(game: GameFlow, adapter: Node) -> Callable:
	for binding: Array in game._network_session_signal_bindings(adapter):
		if binding[0] == &"session_stopped":
			return binding[1] as Callable
	return Callable()


func _stop_guard_operands(game: GameFlow) -> Dictionary:
	return {"adapter_id": game.network_session.get_instance_id(),
		"active": game.network_session.is_session_active(), "mode": game._network_session_mode,
		"epoch": game._network_hud_session_epoch, "retired": game._network_hud_session_retired,
		"hud_sequence": game._network_hud_snapshot_generation,
		"journey": game.get_network_planetary_journey_snapshot(),
		"boarding": game.network_session.get_boarding_snapshot(),
		"registered_craft": game._network_boarding_entities.duplicate(true),
		"ownership": game.network_session.get_owned_ship(game.get_active_ship().get_ship_id()),
		"player_id": game.player.get_instance_id(), "pose": game.player.global_transform,
		"phase": game.phase, "up": game.player.up_direction,
		"gravity": game.player.gravity_multiplier, "toast": game.hud.get("_toast_serial")}


func _check_stop_guard(game: GameFlow, retained: Dictionary, message: String,
		extra_ok: bool = true, extra: Dictionary = {}) -> void:
	var actual := _stop_guard_operands(game)
	var passed := actual == retained and extra_ok
	if not passed:
		print("STOP_CALLBACK_OWNERSHIP_OPERANDS: ", message, " expected=", retained,
			" actual=", actual, " extra=", extra)
	_check(passed, message)


func _check_stopped_session_callback_ownership(game: GameFlow) -> void:
	# These negative callback checks are separate from the real exterior-loss
	# harness. They neither manufacture an exterior admission nor prove recovery.
	var started := game.host_network_session(_reserve_loopback_port(), 2)
	if not bool(started.get("accepted", false)):
		print("STOP_CALLBACK_START_OPERANDS: ", started)
	_check(bool(started.get("accepted", false)), "callback ownership fixture starts an actual session")
	if not bool(started.get("accepted", false)):
		return
	var adapter := game.network_session
	var old_stop := _stop_callback(game, adapter)
	var connected := old_stop.is_valid() and adapter.session_stopped.is_connected(old_stop)
	if not connected:
		print("STOP_CALLBACK_BINDING_OPERANDS: valid=", old_stop.is_valid(), " connected=", connected,
			" adapter_id=", adapter.get_instance_id())
	_check(connected,
		"actual stopped signal carries its adapter identity")
	if not old_stop.is_valid():
		return
	var foreign := SessionAdapter.new()
	var foreign_stop := _stop_callback(game, foreign)
	var retained := _stop_guard_operands(game)
	foreign_stop.call(&"foreign_callback")
	_check_stop_guard(game, retained,
		"foreign adapter stop callback cannot alter the current session, bridge, registrations or actor")
	game.shutdown_network_session(&"callback_fixture_first_stop")
	retained = _stop_guard_operands(game)
	old_stop.call(&"duplicate_callback")
	_check_stop_guard(game, retained,
		"duplicate retired stop callback cannot repeat teardown or HUD publication")
	var retired_epoch := game._network_hud_session_epoch
	started = game.host_network_session(_reserve_loopback_port(), 2)
	var restarted := bool(started.get("accepted", false)) and game.network_session == adapter \
		and game._network_hud_session_epoch > retired_epoch
	if not restarted:
		print("STOP_CALLBACK_RESTART_OPERANDS: started=", started,
			" expected_adapter_id=", adapter.get_instance_id(), " actual_adapter_id=", game.network_session.get_instance_id(),
			" retired_epoch=", retired_epoch, " actual_epoch=", game._network_hud_session_epoch)
	_check(restarted,
		"a fresh actual session reuses the same adapter with a fresh epoch")
	if not bool(started.get("accepted", false)):
		foreign.free()
		return
	retained = _stop_guard_operands(game)
	old_stop.call(&"prior_lifetime_callback")
	foreign_stop.call(&"foreign_prior_lifetime_callback")
	_check_stop_guard(game, retained,
		"old same-adapter and foreign callbacks fail closed before fresh-session teardown",
		game.network_session.is_server(), {"is_server": game.network_session.is_server()})
	game.shutdown_network_session(&"callback_fixture_final_stop")
	# Identity-only candidates exercise rejection, never a successful recovery
	# token or a fabricated body/seat grant. Change one owner at a time.
	var candidate := {"session_id": adapter.get_instance_id(),
		"session_epoch": game._network_hud_session_epoch, "body_id": game.player.get_instance_id(),
		"ship_id": game.get_active_ship().get_ship_id(),
		"craft_id": game.get_active_ship().get_instance_id(), "cabin_gravity": 1.0}
	retained = _stop_guard_operands(game)
	for field: String in ["session_id", "session_epoch", "body_id", "craft_id"]:
		var rejected := candidate.duplicate()
		rejected[field] = int(rejected[field]) + 1
		game._recover_stopped_network_exterior(rejected)
		_check_stop_guard(game, retained,
			"stopped exterior recovery rejects mismatched %s without moving or consuming another owner" % field,
			not rejected.is_empty(), {"field": field, "candidate": rejected})
	foreign.free()


func _reserve_loopback_port() -> int:
	var probe := UDPServer.new()
	if probe.listen(0, "127.0.0.1") != OK:
		_check(false, "reserve a loopback UDP port")
		return 0
	var port := probe.get_local_port()
	probe.stop()
	return port


func _cleanup(game: GameFlow) -> void:
	if is_instance_valid(game):
		if game._network_session_is_live():
			game.shutdown_network_session(&"test_complete")
		game.queue_free()
	await process_frame


func _check(condition: bool, message: String) -> void:
	_assertions += 1
	if condition:
		print("PASS: %s" % message)
	else:
		_failures.append(message)


func _finish() -> void:
	if _failures.is_empty():
		print("NETWORK_PLANETARY_VISIT_SESSION_GATE_TEST_OK: %d assertions" % _assertions)
		quit(0); return
	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)
