## test-matrix-display: input-only
extends "res://tests/network/halyard_network_passenger_route_test.gd"

## NET-JOVIAN-BOARD: one non-playing Main server, two independent Main clients.
## Client actors, poses, candidates and seat claims remain production-owned.
## The inherited coordinator owns private Xvfb peers and actual OS exit receipts.
const WALK_ACTIONS := [&"move_forward", &"move_back", &"move_left", &"move_right"]
const STATION_APPROACH := [
	Vector3(0.0, 0.0, 13.5), Vector3(-35.0, 0.0, 13.5),
	Vector3(-35.0, 0.0, 22.0), Vector3(-48.0, 0.0, 22.0),
	Vector3(-48.0, 0.38, 24.0), Vector3(-49.0, 0.38, 26.0),
	Vector3(-51.5, 0.38, 26.0), Vector3(-53.0, 0.38, 27.5),
	Vector3(-53.0, 0.38, 33.5), Vector3(-53.0, 0.38, 40.0),
	Vector3(-42.0, 0.38, 40.0),
]
var _katana_ground := false
var _ground_initial: Dictionary = {}
var _walking_identity: Dictionary = {}
var _initial_player_id := 0
var _initial_peer_id := 0
var _initial_peer_generation := 0
var _first_failure_captured := false
var _dedicated_headless_authority := false
const FAILURE_CAPTURE_GRACE_MSEC := 2000


func _peer_profile() -> Dictionary:
	var profile := {"client_roles": ["client", "client_b"],
		"script": "res://tests/network/jovian_network_two_client_boarding_test.gd",
		"private_environment": true, "total_seconds": 300.0, "abort_exit_grace_seconds": 10.0}
	if _dedicated_headless_authority:
		profile["dedicated_headless_authority"] = true
	return profile


func _peer_arguments(role: String, display: PackedStringArray) -> PackedStringArray:
	var args := super._peer_arguments(role, display)
	if _katana_ground: args.append("--katana-ground-handoff")
	if _dedicated_headless_authority and role == "host":
		args.append("--dedicated-headless-authority")
	return args


func _print_peer_success() -> void:
	# Inherited caller invokes this only after every actual OS exit is zero and
	# every recorded actor PID is absent. No peer prints this suite marker.
	if _katana_ground:
		print("KATANA_NETWORK_GROUND_HANDOFF_OK checks=%d" % _checks)
		return
	print("JOVIAN_NETWORK_TWO_CLIENT_BOARDING_OK checks=%d" % _checks)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	_katana_ground = "--katana-ground-handoff" in args
	args.erase("--katana-ground-handoff")
	var package_index := args.find("--package-under-test")
	if package_index >= 0 and package_index+1 < args.size():
		_package_under_test = args[package_index+1]
		args.remove_at(package_index+1)
		args.remove_at(package_index)
	if not _package_under_test.is_empty():
		if not _require(FileAccess.file_exists("res://project.binary"),"Actor loads requested actual package"): return
		print("PASSENGER_PACKAGE_LOADED: pid=",OS.get_process_id()," package=",_package_under_test)
	_dedicated_headless_authority = "--dedicated-headless-authority" in args
	args.erase("--dedicated-headless-authority")
	if _dedicated_headless_authority:
		var selected_return := str(_peer_profile().get("script", "")) == "res://tests/network/jovian_network_two_client_return_test.gd"
		_check(selected_return and "--postdock-redepart" in args,
			"dedicated headless authority selects only the full existing Jovian postdock redepart route")
		if not _failures.is_empty():
			push_error(_failures[0])
			quit(1)
			return
	if args.size() < 3:
		await _orchestrate()
		return
	_role = args[0]
	_directory = args[1]
	_port = int(args[2])
	_profile_deadline = Time.get_ticks_msec() + 300000
	_write(_role + ".script_ready", {"pid": OS.get_process_id(), "display": OS.get_environment("DISPLAY"),
		"data": OS.get_environment("XDG_DATA_HOME"), "config": OS.get_environment("XDG_CONFIG_HOME"),
		"cache": OS.get_environment("XDG_CACHE_HOME"), "runtime": OS.get_environment("XDG_RUNTIME_DIR"),
		"state": OS.get_environment("XDG_STATE_HOME"), "tmp": OS.get_environment("TMPDIR"),
		"data_dirs": OS.get_environment("XDG_DATA_DIRS"), "config_dirs": OS.get_environment("XDG_CONFIG_DIRS"),
		"wayland_display": OS.get_environment("WAYLAND_DISPLAY"),
		"has_display": OS.has_environment("DISPLAY"), "has_wayland_display": OS.has_environment("WAYLAND_DISPLAY"),
		"display_driver": DisplayServer.get_name(), "audio_driver": AudioServer.get_driver_name()})
	_game = Main.instantiate() as GameFlow
	_store_path = "user://jovian-boarding-peer.json"
	var store := UserDataStore.new(_store_path)
	store.load()
	_game.configure_runtime_settings_persistence(store)
	root.add_child(_game)
	await _ticks(4)
	if _katana_ground:
		_craft = _game.get_node("KatanaFighter") as HeroShip
	else:
		_craft = _game.get_node("JovianLightFreighter") as JovianLightFreighter
	_player = _game.get_node("Player") as PlayerController
	_initial_player_id = _player.get_instance_id()
	_write(_role + ".main_ready", {"pid": OS.get_process_id(), "player_id": str(_initial_player_id)})
	if _require(_game.hud is GameHUD and _game.phase == GameFlow.Phase.INTRO,
		"actual fresh Main starts at ordinary intro with its real HUD and player"):
		if _katana_ground:
			_ground_initial = _ground_neighbors()
			if _role == "host": await _ground_host()
			else: await _ground_client()
		elif _role == "host":
			await _host()
		else:
			await _client()
	await _retain_failure_before_teardown()
	# This cleanup always runs, including the first failed gameplay boundary.
	for action in WALK_ACTIONS + [&"interact", &"sprint_boost", &"brake", &"ui_accept", &"fire"]:
		_action(action, false)
		Input.action_release(action)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	Input.parse_input_event(release)
	_game.shutdown_network_session(&"jovian_ordinary_boarding_done")
	_game.release_mouse_capture()
	_game.queue_free()
	await _ticks(3)
	DirAccess.remove_absolute(_store_path)
	_write(_role + ".done", {"checks": _checks, "failures": _failures, "pid": OS.get_process_id()})
	for failure in _failures:
		push_error(failure)
	quit(0 if _failures.is_empty() else 1)


func _check_peer_execution_receipts(peers: Dictionary) -> void:
	if not _dedicated_headless_authority:
		return
	_check(peers.size() == 3 and peers.has("host") and peers.has("client") and peers.has("client_b"),
		"headless authority route retains exactly its original three owned actors")
	var displays: Array[String] = []
	var actor_pids: Array[int] = []
	for role in ["host", "client", "client_b"]:
		var receipt := _read(role + ".script_ready")
		var launch := _read(role + ".launch_arguments")
		var engine_args: Array = launch.get("engine_arguments", [])
		_check(int(launch.get("wrapper_pid", 0)) > 0
			and int(launch.get("wrapper_pid", 0)) == int(peers.get(role, 0)),
			"%s exact launch arguments belong to its owned OS wrapper" % role)
		var pid := int(receipt.get("pid", 0))
		_check(pid > 0 and pid == int(_read(role + ".done").get("pid", 0))
			and pid == int(FileAccess.get_file_as_string(_directory.path_join(role + ".pid")))
			and not actor_pids.has(pid), "%s execution receipt belongs to its original distinct owned actor" % role)
		actor_pids.append(pid)
		_check(_receipt_argument(engine_args, "--audio-driver") == "Dummy"
			and str(receipt.get("audio_driver", "")) == "Dummy",
			"%s exact launch command and actual audio driver both disable audible audio" % role)
		_check(not bool(receipt.get("has_wayland_display", true))
			and str(receipt.get("wayland_display", "missing")).is_empty(),
			"%s actor inherits no Wayland desktop connection" % role)
		var profile := _directory.path_join(role + "-profile")
		for folder in ["data", "config", "cache", "state", "runtime", "tmp", "data-dirs", "config-dirs"]:
			_check(str(receipt.get(folder.replace("-", "_"), "")) == profile.path_join(folder),
				"%s actor uses its private %s environment" % [role, folder])
		var display := str(receipt.get("display", ""))
		if role == "host":
			_check(str(receipt.get("display_driver", "")) == "headless" and "--headless" in engine_args
				and _receipt_argument(engine_args, "--display-driver").is_empty()
				and not bool(receipt.get("has_display", true)) and display.is_empty(),
				"actual non-playing authority uses headless DisplayServer without an X11 or inherited desktop connection")
		else:
			_check(str(receipt.get("display_driver", "")) == "X11"
				and _receipt_argument(engine_args, "--display-driver") == "x11" and not "--headless" in engine_args
				and _receipt_argument(engine_args, "--rendering-driver") == "dummy" and "--disable-render-loop" in engine_args
				and bool(receipt.get("has_display", false)) and not display.is_empty()
				and not displays.has(display) and display != OS.get_environment("DISPLAY"),
				"%s original graphical actor uses explicit X11, dummy rendering and its own private display" % role)
			displays.append(display)


func _receipt_argument(arguments: Array, option: String) -> String:
	var index := arguments.find(option)
	return str(arguments[index + 1]) if index >= 0 and index + 1 < arguments.size() else ""


func _host() -> void:
	if not _require(_game.host_network_session(_port).accepted,
		"non-playing server starts existing production ENet session"):
		return
	if not _require(_game.phase == GameFlow.Phase.INTRO and not _player.is_seated()
		and not _player.is_control_enabled(), "server remains non-playing without a third crew claim"):
		return
	_write("host.ready", {"pid": OS.get_process_id(), "ship_id": str(_craft.get_ship_id())})
	for role in ["client", "client_b"]:
		if not await _wait_file(role + ".main_ready", 60.0) or not await _wait_file(role + ".admitted", 20.0):
			return
	var first := _read("client.admitted")
	var second := _read("client_b.admitted")
	var first_peer := int(first.peer_id)
	var second_peer := int(second.peer_id)
	if not _require(first_peer > 1 and second_peer > 1 and first_peer != second_peer
		and int(first.pid) != int(second.pid) and int(first.pid) != OS.get_process_id()
		and int(second.pid) != OS.get_process_id() and _peer_generation(first_peer) == int(first.peer_generation)
		and _peer_generation(second_peer) == int(second.peer_generation)
		and _game.network_session.get_admitted_peer_ids().size() == 2,
		"same server authenticates two independent remote peer/generation identities"):
		return
	if not await _wait_file("client.cabin", 60.0):
		return
	if not _observe_supported_cabin("client", first_peer):
		return
	_write("host.client_body", {})
	if not await _wait_file("client.seated", 20.0):
		return
	if not await _boundary(func(): return _pilot_is_current(first_peer), 8.0,
		"server confirms first peer's exact pilot lease and authored physical seat publication"):
		return
	_write("host.pilot_seated", {})
	if not await _wait_file("client_b.cabin", 60.0):
		return
	if not _observe_supported_cabin("client_b", second_peer):
		return
	_write("host.client_b_body", {})
	if not await _wait_file("client_b.seated", 20.0):
		return
	if not await _boundary(func(): return _passenger_is_current(second_peer) and _pilot_is_current(first_peer),
		8.0, "same Jovian retains distinct confirmed pilot and physical passenger seats"):
		return
	var pilot := _publication(GameFlow.network_client_boarding_avatar_id(first_peer))
	var passenger := _publication(GameFlow.network_client_boarding_avatar_id(second_peer))
	var pilot_wire := pilot.get("wire", {}) as Dictionary
	var passenger_wire := passenger.get("wire", {}) as Dictionary
	if not _require(pilot.get("occupant") == _craft.get_pilot_seat_anchor()
		and passenger.get("occupant") != pilot.get("occupant")
		and passenger.get("ship") == _craft and pilot.get("ship") == _craft
		and int(pilot_wire.get("entity_generation", 0)) > 0 and int(passenger_wire.get("entity_generation", 0)) > 0
		and int(pilot_wire.get("occupancy_state", -1)) == NetworkMovingInteriorRelationship.STATE_SEATED
		and int(passenger_wire.get("occupancy_state", -1)) == NetworkMovingInteriorRelationship.STATE_SEATED
		and _peer_generation(first_peer) == int(first.peer_generation)
		and _peer_generation(second_peer) == int(second.peer_generation)
		and _game.phase == GameFlow.Phase.INTRO and not _player.is_seated(),
		"authoritative generations, distinct seat entities and original remote identities remain current together"):
		return
	_write("host.seats_confirmed", {"pilot_peer": first_peer, "passenger_peer": second_peer,
		"pilot_entity_generation": int(pilot_wire.entity_generation),
		"passenger_entity_generation": int(passenger_wire.entity_generation), "ship_id": str(_craft.get_ship_id())})
	if not await _host_scenario():
		return
	for role in ["client", "client_b"]:
		if not await _wait_file(role + ".retained", 12.0):
			return
	if not _require(_pilot_is_current(first_peer) and _passenger_is_current(second_peer),
		"both normal-control client confirmations retain authoritative distinct seats"):
		return
	_write("host.release", {})
	for role in ["client", "client_b"]:
		if not await _wait_file(role + ".leaving", 12.0):
			return
	_write("host.leaving", {})


func _client() -> void:
	if not await _button("IntroServerBrowserButton"):
		return
	(_game.hud.get("_server_browser_address") as LineEdit).text = "127.0.0.1"
	(_game.hud.get("_server_browser_port") as LineEdit).text = str(_port)
	(_game.hud.get("_server_browser_player_name") as LineEdit).text = "Jovian " + _role
	if not await _button("ServerBrowserManualJoinButton") or not await _boundary(_authenticated,
		20.0, "ordinary real HUD Manual Join authenticates this independent client"):
		return
	_initial_peer_id = _game.network_session.multiplayer.get_unique_id()
	var admitted := (_game.network_session.get_server_offer().get("admission", {}) as Dictionary).get("peer", {}) as Dictionary
	_initial_peer_generation = int(admitted.get("peer_generation", 0))
	_write(_role + ".admitted", {"pid": OS.get_process_id(), "peer_id": _initial_peer_id,
		"peer_generation": _initial_peer_generation, "player_id": str(_initial_player_id)})
	if not await _button("ServerBrowserBackButton") or not await _button("IntroBeginShiftButton"):
		return
	if not await _boundary(func(): return (_game.phase == GameFlow.Phase.APPROACH_SHIP
		and _player.is_control_enabled() and _player.is_on_floor()), 5.0,
		"ordinary Begin Shift starts supported authored station spawn"):
		return
	var dismiss := _game.hud.find_child("RuntimeStatusDismissButton", true, false) as Button
	if dismiss != null and dismiss.is_visible_in_tree() and not dismiss.disabled:
		if not await _activate(dismiss):
			return
	var spawn: Transform3D = _game.world.get_player_spawn()
	if not _require(_player.global_position.distance_to(spawn.origin) < 0.8
		and _player.get_instance_id() == _initial_player_id, "same real Player begins at normal authored spawn"):
		return
	for target: Vector3 in STATION_APPROACH:
		if not await _walk_to(target, false):
			return
	var boarding := _craft.get_boarding_position()
	for target: Vector3 in [Vector3(-42.0, 0.38, boarding.z), boarding]:
		if not await _walk_to(target, false):
			return
	_write(_role + ".approached", {"position": str(_player.global_position)})
	if _role == "client_b" and not await _wait_file("host.pilot_seated", 60.0):
		return
	await _look(_craft.get_boarding_position() + Vector3.UP * 1.2)
	await _press(&"interact")
	if not await _boundary(_supported_cabin, 12.0,
		"ordinary hatch Interact admits supported production walking body and confirmed input stream"):
		return
	var source := _game.get_network_remote_body_intent_source()
	_walking_identity = {"peer_id": _initial_peer_id, "entity_id": str(source.get_entity_id()),
		"entity_generation": source.get_entity_generation(), "player_id": str(_initial_player_id)}
	_write(_role + ".cabin", _walking_identity)
	if not await _wait_file("host." + _role + "_body", 8.0):
		return
	if _role == "client":
		# This is the ship's authored standing approach, also used when a pilot
		# leaves the chair. It is a walking goal, never an assigned actor pose.
		if not await _walk_to((_craft as JovianLightFreighter).get_cabin_stand_transform().origin, true):
			return
		if not _require((_player.global_position - _craft.get_pilot_seat_anchor().global_position).slide(_craft.global_basis.y.normalized()).length()
			<= GameFlow.NETWORK_PILOT_SEAT_SWAP_REACH, "authored cabin standing approach reaches actual pilot chair before Interact"):
			return
		await _look(_craft.get_pilot_seat_anchor().global_position + _craft.global_basis.y.normalized() * 1.2)
		await _press(&"interact")
		if not await _boundary(_local_pilot_is_current, 12.0,
			"normal cockpit Interact confirms pilot seat through existing atomic authority swap"):
			return
	else:
		var contract := (_craft as JovianLightFreighter).get_passenger_station_role_contract()
		if not await _walk_to((contract.entry_transform as Transform3D).origin, true):
			return
		await _look((_craft as JovianLightFreighter).get_copilot_seat_anchor().global_position + _craft.global_basis.y.normalized() * 1.2)
		if not await _boundary(func(): return (_game.station_interaction_candidate is ShipCrewSeat
			and (_game.station_interaction_candidate as ShipCrewSeat).get_seat_anchor() == (_craft as JovianLightFreighter).get_copilot_seat_anchor()),
			5.0, "ordinary aim and cabin walk discover exact authored passenger chair"):
			return
		await _press(&"interact")
		if not await _boundary(_local_passenger_is_current, 8.0,
			"normal passenger chair Interact physically seats same Player after host confirmation"):
			return
	_write(_role + ".seated", _walking_identity)
	if not await _wait_file("host.seats_confirmed", 60.0):
		return
	var both := _read("host.seats_confirmed")
	if not _require(_same_identity() and _player.get_instance_id() == _initial_player_id
		and (_local_pilot_is_current() if _role == "client" else _local_passenger_is_current())
		and str(both.get("ship_id", "")) == str(_craft.get_ship_id())
		and int(both.get("pilot_peer", 0)) != int(both.get("passenger_peer", 0)),
		"same authenticated Player retains confirmed seat, honest ownership UI and normal controls beside other client"):
		return
	if not await _client_scenario():
		return
	_write(_role + ".retained", {})
	if not await _wait_file("host.release", 12.0):
		return
	_write(_role + ".leaving", {})
	await _wait_file("host.leaving", 12.0)


## Optional scenarios finish before the original retained-seat handshake.
## Defaults preserve the boarding route, predicates, waits and exit owner.
func _host_scenario() -> bool:
	return true


func _client_scenario() -> bool:
	return true


func _observe_supported_cabin(role: String, peer: int) -> bool:
	var receipt := _read(role + ".cabin")
	var avatar := GameFlow.network_client_boarding_avatar_id(peer)
	var simulation := _game.get_network_remote_body_simulation()
	var body := simulation.get_body(avatar) as PlayerController
	var record := simulation.get_body_record(avatar)
	return _require(body != null and body.is_on_floor() and not body.is_seated()
		and int(record.get("owner_peer_id", 0)) == peer
		and int(record.get("entity_generation", 0)) == int(receipt.get("entity_generation", -1))
		and str(receipt.get("entity_id", "")) == str(avatar)
		and body.get_cabin_containment_report().get("frame") == _craft,
		"server observes supported real remote body with same admitted peer/entity generation: " + role)


func _publication(avatar: StringName) -> Dictionary:
	return (_game.get("_network_moving_interior_records") as Dictionary).get(avatar, {})


func _pilot_is_current(peer: int) -> bool:
	var avatar := GameFlow.network_client_boarding_avatar_id(peer)
	var publication := _publication(avatar)
	var wire := publication.get("wire", {}) as Dictionary
	var initial := _read("client.cabin")
	var remote := (_game.get("_network_remote_pilots") as Dictionary).get(_craft.get_ship_id(), {}) as Dictionary
	var occupancy := false
	for held: Dictionary in _game.network_session.get_boarding_snapshot().get("occupancies", []):
		if int(held.get("peer_id", 0)) == peer and held.get("avatar_id") == avatar \
			and held.get("ship_id") == _craft.get_ship_id() and held.get("role") == &"pilot" \
			and held.get("seat_id") == StringName("%s_pilot" % _craft.get_ship_id()):
			occupancy = true
	return occupancy and _craft.is_remote_piloted() and int(remote.get("peer_id", 0)) == peer \
		and publication.get("occupant") == _craft.get_pilot_seat_anchor() and bool(publication.get("seated", false)) \
		and int(publication.get("remote_pilot_peer_id", 0)) == peer and int(publication.get("owner_peer_id", 0)) == peer \
		and wire.get("entity_id") == avatar and int(wire.get("entity_generation", 0)) == int(initial.get("entity_generation", -1)) \
		and int(publication.get("published_state", -1)) == NetworkMovingInteriorRelationship.STATE_SEATED \
		and int(publication.get("published_tick", -1)) > 0


func _passenger_is_current(peer: int) -> bool:
	var avatar := GameFlow.network_client_boarding_avatar_id(peer)
	var simulation := _game.get_network_remote_body_simulation()
	var body := simulation.get_body(avatar) as PlayerController
	var owner: CrewSeatRoleAuthority = _craft.get_crew_role_authority()
	if body == null or owner == null:
		return false
	var assignment: Dictionary = owner.get_assignment(peer, avatar)
	var seat := simulation.get_body_crew_seat(avatar)
	var identity := _read("client_b.cabin")
	var publication := _publication(avatar)
	return body.is_seated_at((_craft as JovianLightFreighter).get_copilot_seat_anchor()) \
		and seat != null and seat.get_seat_anchor() == (_craft as JovianLightFreighter).get_copilot_seat_anchor() \
		and assignment.get("role") == &"passenger" and assignment.get("seat_id") == JovianLightFreighter.COPILOT_SEAT_ID \
		and int(assignment.get("seat_generation", 0)) > 0 and int(assignment.get("claim_sequence", 0)) > 0 \
		and int(simulation.get_body_record(avatar).get("entity_generation", 0)) == int(identity.get("entity_generation", -1)) \
		and publication.get("occupant") == body and int(publication.get("owner_peer_id", 0)) == peer \
		and int(publication.get("published_state", -1)) == NetworkMovingInteriorRelationship.STATE_SEATED \
		and int(publication.get("published_tick", -1)) > 0


func _local_pilot_is_current() -> bool:
	var claim: Dictionary = _game.get("_network_client_boarding_claim") as Dictionary
	var source: LocalShipInputSource = _craft.get_local_input_source()
	return _same_identity() and not _game.get("_transition_busy") and _player.is_seated_at(_craft.get_pilot_seat_anchor()) \
		and bool(_game.get("_piloting")) and claim.get("role") == &"pilot" and claim.get("ship_id") == _craft.get_ship_id() \
		and _walking_identity_is_preserved() \
		and _hud_role_is_current(&"pilot") and source != null \
		and source.is_enabled_owner() and source.get_authority_peer_id() == _initial_peer_id


func _walking_identity_is_preserved() -> bool:
	# The local claim owns only ship/seat/role. The host's body observation and
	# _pilot_is_current tie this saved entity generation to its real publication.
	return int(_walking_identity.get("peer_id", 0)) == _initial_peer_id \
		and StringName(_walking_identity.get("entity_id", "")) == GameFlow.network_client_boarding_avatar_id(_initial_peer_id) \
		and int(_walking_identity.get("entity_generation", 0)) > 0 \
		and str(_walking_identity.get("player_id", "")) == str(_initial_player_id) \
		and _player.get_instance_id() == _initial_player_id


func _local_passenger_is_current() -> bool:
	var view := _game.network_session.get_passenger_replica_snapshot()
	var assignment := view.get("assignment", {}) as Dictionary
	return _same_identity() and not _game.get("_transition_busy") \
		and _player.is_seated_at((_craft as JovianLightFreighter).get_copilot_seat_anchor()) \
		and _player.is_station_seated() and _player.is_control_enabled() and not bool(_game.get("_piloting")) \
		and bool(view.get("seated", false)) and view.get("ship_id") == _craft.get_ship_id() \
		and assignment.get("seat_id") == JovianLightFreighter.COPILOT_SEAT_ID \
		and int(assignment.get("seat_generation", 0)) > 0 and int(assignment.get("claim_sequence", 0)) > 0 \
		and _hud_role_is_current(&"passenger") and _objective_text().contains("PASSENGER ABOARD") \
		and _craft.get_crew_role_authority() == null and _game.get("_network_engineer_source") == null


func _hud_role_is_current(role: StringName) -> bool:
	# Read the actual HUD presenter's consumed snapshot, not a freshly computed
	# GameFlow role. Rendering/pixel visibility is outside this input-only suite.
	var presenter := _game.hud.get("_network_status_presenter") as NetworkSessionStatusPresenter
	var snapshot := presenter.get_snapshot()
	return snapshot.get("local_role") == role and str(snapshot.get("ownership_text", "")) == str(role).to_upper() \
		and str(snapshot.get("controlled_craft", "")) == _craft.get_display_name()


func _supported_cabin() -> bool:
	var source := _game.get_network_remote_body_intent_source()
	return _game.phase == GameFlow.Phase.IN_FLIGHT_CABIN and not _game.get("_transition_busy") \
		and _player.is_control_enabled() and _player.is_on_floor() and source != null and source.is_bound() \
		and bool(source.get_audit().get("opening_confirmed", false))


func _authenticated() -> bool:
	var session := _game.network_session
	if not is_instance_valid(session) or not session.is_session_active():
		return false
	var offer := session.get_server_offer()
	var admission := offer.get("admission", {}) as Dictionary
	var peer := admission.get("peer", {}) as Dictionary
	var transport := offer.get("transport", {}) as Dictionary
	var epoch := (offer.get("migration", {}) as Dictionary).get("epoch", {}) as Dictionary
	var current := session.get_migration_snapshot()
	var identity := session.multiplayer.get_unique_id()
	if not bool(admission.get("accepted", false)) or identity <= 1 or int(peer.get("peer_id", 0)) != identity \
		or int(peer.get("peer_generation", 0)) <= 0 or int(transport.get("peer_id", 0)) != identity \
		or int(transport.get("peer_generation", 0)) != int(peer.get("peer_generation", 0)) \
		or str(transport.get("auth_token", "")).is_empty():
		return false
	for key in ["package_generation", "session_generation", "migration_generation"]:
		if int(epoch.get(key, 0)) <= 0 or epoch.get(key) != current.get(key):
			return false
	return true


func _same_identity() -> bool:
	var peer := ((_game.network_session.get_server_offer().get("admission", {}) as Dictionary).get("peer", {}) as Dictionary)
	return _authenticated() and _game.network_session.multiplayer.get_unique_id() == _initial_peer_id \
		and int(peer.get("peer_generation", 0)) == _initial_peer_generation


func _peer_generation(peer_id: int) -> int:
	for peer: Dictionary in (_game.network_session.get_snapshot().get("lifecycle", {}) as Dictionary).get("peers", []):
		if int(peer.get("peer_id", 0)) == peer_id:
			return int(peer.get("peer_generation", 0))
	return 0


func _walk_to(target: Vector3, cabin: bool) -> bool:
	await _look(target + Vector3.UP * 1.4)
	var deadline := Time.get_ticks_msec() + 15000
	var settled := 0
	while Time.get_ticks_msec() < deadline and not _aborted():
		var delta := (target - _player.global_position).slide(Vector3.UP)
		var authoritative_delta := delta
		var current := true
		if cabin:
			var source := _game.get_network_remote_body_intent_source()
			current = source != null and source.is_bound() and source.get_entity_id() == StringName(_walking_identity.entity_id) \
				and source.get_entity_generation() == int(_walking_identity.entity_generation)
			if current:
				var latest := _game.network_session.get_moving_interior_latest_relationship(source.get_entity_id())
				current = int(latest.get("entity_generation", 0)) == source.get_entity_generation() \
					and latest.get("parent_frame_id") == StringName("frame_%s" % _craft.get_ship_id())
				var pose := latest.get("frame_local_transform", Transform3D.IDENTITY) as Transform3D
				authoritative_delta = (target - _craft.to_global(pose.origin)).slide(Vector3.UP)
		if delta.length() <= 0.30 and current and authoritative_delta.length() <= 0.30:
			_release_walk()
			await _ticks(1)
			settled = settled + 1 if _player.is_on_floor() and _player.velocity.slide(Vector3.UP).length() < 0.1 else 0
			if settled >= 15:
				print("JOVIAN_ORDINARY_WAYPOINT: role=", _role, " target=", target, " actual=", _player.global_position)
				return _require(absf(target.y - _player.global_position.y) < 0.8 and _same_identity()
					and _player.get_instance_id() == _initial_player_id, "ordinary supported continuous walk reaches goal: " + str(target))
			continue
		settled = 0
		if cabin and current:
			delta = (delta + authoritative_delta) * 0.5
		var forward := (-_player.get_camera().global_basis.z).slide(Vector3.UP).normalized()
		var right := forward.cross(Vector3.UP).normalized()
		var axis := Vector2(delta.normalized().dot(right), -delta.normalized().dot(forward))
		axis *= clampf(delta.length() / 1.5, 0.35, 1.0)
		for action in WALK_ACTIONS:
			_action(action, false)
		_action(&"move_left" if axis.x < 0.0 else &"move_right", true, absf(axis.x))
		_action(&"move_forward" if axis.y < 0.0 else &"move_back", true, absf(axis.y))
		await _ticks(1)
	_release_walk()
	print("JOVIAN_ORDINARY_WALK_STOP: role=", _role, " target=", target, " actual=", _player.global_position,
		" floor=", _player.is_on_floor(), " velocity=", _player.velocity, " phase=", _game.phase)
	return _require(false, "ordinary walk reaches supported goal within existing bounded route: " + str(target))


func _release_walk() -> void:
	for action in WALK_ACTIONS:
		_action(action, false)


func _look(target: Vector3) -> void:
	for _index in 4:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = true
			Input.parse_input_event(click)
			await _ticks(1)
			click = InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = false
			Input.parse_input_event(click)
		var desired := _player.global_basis.inverse() * (target - _player.get_interaction_origin()).normalized()
		var current := _player.global_basis.inverse() * _player.get_interaction_direction().normalized()
		var yaw := wrapf(atan2(-desired.x, -desired.z) - atan2(-current.x, -current.z), -PI, PI)
		var pitch := asin(clampf(desired.y, -1.0, 1.0)) - asin(clampf(current.y, -1.0, 1.0))
		var event := InputEventMouseMotion.new()
		event.relative = Vector2(-yaw, pitch * (1.0 if _player.invert_mouse_y else -1.0)) / _player.mouse_sensitivity
		Input.parse_input_event(event)
		await _ticks(1)


func _action(action: StringName, pressed: bool, strength: float = 1.0) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	event.strength = strength if pressed else 0.0
	Input.parse_input_event(event)


func _press(action: StringName) -> void:
	_action(action, true)
	await _ticks(2)
	_action(action, false)
	await _ticks(3)


## Reused real-HUD focus/ui_accept pattern from the live browser integration.
func _button(node_name: String) -> bool:
	if not await _boundary(func():
		var button := _game.hud.find_child(node_name, true, false) as Button
		return button != null and button.is_visible_in_tree() and not button.disabled,
		5.0, "visible enabled HUD action: " + node_name):
		return false
	return await _activate(_game.hud.find_child(node_name, true, false) as Button)


func _activate(button: Button) -> bool:
	root.grab_focus()
	button.grab_focus()
	await process_frame
	if not _require(root.gui_get_focus_owner() == button, "actual HUD button receives keyboard/controller focus"):
		return false
	var activated := [false]
	button.pressed.connect(func(): activated[0] = true, CONNECT_ONE_SHOT)
	_action(&"ui_accept", true)
	await process_frame
	_action(&"ui_accept", false)
	await process_frame
	return await _boundary(func(): return activated[0], 5.0, "focused ui_accept activates real HUD Button")


func _require(condition: bool, description: String) -> bool:
	_check(condition, description)
	if not condition and not _role.is_empty() and not _first_failure_captured:
		_first_failure_captured = true
		# mkdir is exclusive across the three processes; an exists-then-write
		# check would let a cascading peer replace the original shared abort.
		var first_abort: bool = DirAccess.make_dir_absolute(_directory.path_join("abort-owner")) == OK
		_write(_role + ".first_failure", _failure_snapshot(description))
		if first_abort:
			_write("abort", {"role": _role, "description": description,
				"snapshot": _role + ".first_failure"})
	return condition


func _retain_failure_before_teardown() -> void:
	if _failures.is_empty():
		return
	# Failure-only observation barrier: A keeps its connection alive until the
	# host has captured the lease/publication, before shutdown can retire them.
	# This is inside the profile's existing 10s actual-exit grace, and ignores
	# gameplay abort/deadline. It never changes a route or success-path wait.
	var deadline: int = Time.get_ticks_msec() + FAILURE_CAPTURE_GRACE_MSEC
	while Time.get_ticks_msec() < deadline:
		if FileAccess.file_exists(_directory.path_join("host.first_failure")) \
			and FileAccess.file_exists(_directory.path_join("client.first_failure")) \
			and FileAccess.file_exists(_directory.path_join("client_b.first_failure")):
			return
		await _ticks(1)
	_write(_role + ".failure_capture_grace_elapsed", {"host_captured": FileAccess.file_exists(_directory.path_join("host.first_failure")),
		"client_captured": FileAccess.file_exists(_directory.path_join("client.first_failure")),
		"client_b_captured": FileAccess.file_exists(_directory.path_join("client_b.first_failure"))})


func _failure_snapshot(description: String) -> Dictionary:
	var snapshot: Dictionary = {"role": _role, "description": description, "pid": OS.get_process_id(),
		"wall": Time.get_unix_time_from_system(), "ticks": Engine.get_physics_frames(),
		"profile_deadline_reached": _profile_deadline > 0 and Time.get_ticks_msec() >= _profile_deadline,
		"shared_abort_at_capture": _primitive_fields(_read("abort"), ["role", "description", "snapshot"])}
	if not is_instance_valid(_game) or not is_instance_valid(_craft) or not is_instance_valid(_player):
		snapshot["missing_fact"] = "Main, craft or Player is unavailable before failure capture"
		return snapshot
	# All observations below read retained fields or proven-pure getters.
	# In particular, get_local_input_source()/get_command_source() ensure a
	# producer, and get_pilot_seat_anchor() can build the ship: never call them.
	snapshot["local_pilot"] = _local_pilot_failure_state()
	if _katana_ground:
		snapshot["ground_exit_operands"] = _ground_exit_operands()
	if _role == "host":
		snapshot["host_pilot"] = _host_pilot_failure_state()
	return snapshot


func _primitive_fields(record: Dictionary, keys: Array) -> Dictionary:
	var result: Dictionary = {}
	for key: String in keys:
		if record.has(key) and typeof(record[key]) in [TYPE_NIL, TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_STRING_NAME]:
			result[key] = record[key]
	return result


func _node_identity(node: Node) -> Dictionary:
	if not is_instance_valid(node):
		return {"valid": false}
	# A retiring publication can retain a valid node after scene-tree removal.
	# Keep its identity without asking the detached node for a scene path.
	return {"valid": true, "instance_id": str(node.get_instance_id()),
		"path": str(node.get_path()) if node.is_inside_tree() else ""}


func _producer_state(source: ShipCommandSource) -> Dictionary:
	if not is_instance_valid(source):
		return {"present": false}
	# ShipCommandSource ownership getters only read enabled, the override, the
	# MultiplayerAPI identity and Node authority; none samples/resets input.
	var script: Script = source.get_script() as Script
	return {"present": true, "identity": _node_identity(source),
		"type": script.resource_path if script != null else source.get_class(),
		"is_local_input_source": source is LocalShipInputSource, "enabled": source.enabled,
		"local_peer_id": source.get_local_peer_id(), "authority_peer_id": source.get_authority_peer_id(),
		"enabled_owner": source.is_enabled_owner()}


func _local_pilot_failure_state() -> Dictionary:
	var claim: Dictionary = _game.get("_network_client_boarding_claim") as Dictionary
	var anchor: Node3D = _craft.get("_pilot_seat_anchor") as Node3D
	var seat: Node3D = _player.get("_seat_anchor") as Node3D
	var source: ShipCommandSource = _craft.get("_default_local_command_source") as ShipCommandSource
	var active_source: ShipCommandSource = _craft.get("_command_source") as ShipCommandSource
	var producer: Dictionary = _producer_state(source)
	var hud: Dictionary = {}
	if is_instance_valid(_game.hud):
		var presenter: NetworkSessionStatusPresenter = _game.hud.get("_network_status_presenter") as NetworkSessionStatusPresenter
		if presenter != null:
			# get_snapshot() only duplicates the presenter's already consumed map.
			hud = presenter.get_snapshot()
	var auth: Dictionary = _authentication_failure_state()
	var conditions: Dictionary = {"same_identity": bool(auth.get("same_identity", false)),
		"transition_idle": not bool(_game.get("_transition_busy")),
		"player_seated_at_pilot_anchor": _player.is_seated_at(anchor),
		"piloting": bool(_game.get("_piloting")), "claim_role_pilot": claim.get("role") == &"pilot",
		"claim_ship_matches": claim.get("ship_id") == _craft.ship_id,
		"walking_identity_preserved": _walking_identity_is_preserved(),
		"hud_role_pilot": hud.get("local_role") == &"pilot",
		"hud_ownership_pilot": str(hud.get("ownership_text", "")) == "PILOT",
		"hud_controlled_craft_matches": str(hud.get("controlled_craft", "")) == _craft.display_name,
		"source_present": source != null, "source_enabled_owner": bool(producer.get("enabled_owner", false)),
		"source_authority_matches": source != null and int(producer.get("authority_peer_id", 0)) == _initial_peer_id}
	return {"conditions": conditions, "predicate_current": _all_conditions(conditions), "authentication": auth,
		"phase": _game.phase, "transition_busy": bool(_game.get("_transition_busy")), "piloting": bool(_game.get("_piloting")),
		"player": _node_identity(_player), "initial_player_id": str(_initial_player_id),
		"same_player_instance": _player.get_instance_id() == _initial_player_id,
		"walking_identity": _primitive_fields(_walking_identity, ["peer_id", "entity_id", "entity_generation", "player_id"]),
		"embodiment_state": int(_player.get("_embodiment_state")), "seated": _player.is_seated(),
		"station_seated": _player.is_station_seated(), "control_enabled": _player.is_control_enabled(),
		"actual_seat_anchor": _node_identity(seat), "pilot_seat_anchor": _node_identity(anchor),
		"transition_elapsed": float(_player.get("_transition_elapsed")), "transition_duration": float(_player.get("_transition_duration")),
		"claim": _primitive_fields(claim, ["ship_id", "seat_id", "role", "avatar_id", "peer_id", "peer_generation", "seat_generation", "claim_sequence"]),
		"claim_avatar_present": claim.has("avatar_id"),
		"consumed_hud": _primitive_fields(hud, ["local_role", "ownership_text", "controlled_craft"]),
		"local_producer": producer, "active_producer": _producer_state(active_source),
		"local_producer_is_active": source != null and source == active_source}


func _authentication_failure_state() -> Dictionary:
	var session: NetworkEnetSessionAdapter = _game.network_session
	if not is_instance_valid(session):
		return {"same_identity": false, "missing_fact": "network_session is unavailable"}
	# The offer getter is a detached copy; migration's getter only builds and
	# duplicates a map. Select fields explicitly so auth tokens never serialize.
	var offer: Dictionary = session.get_server_offer()
	var admission: Dictionary = offer.get("admission", {}) as Dictionary
	var peer: Dictionary = admission.get("peer", {}) as Dictionary
	var transport: Dictionary = offer.get("transport", {}) as Dictionary
	var epoch: Dictionary = (offer.get("migration", {}) as Dictionary).get("epoch", {}) as Dictionary
	var current: Dictionary = session.get_migration_snapshot()
	var identity: int = session.multiplayer.get_unique_id()
	var conditions: Dictionary = {"session_active": session.is_session_active(),
		"admission_accepted": bool(admission.get("accepted", false)), "peer_id_remote": identity > 1,
		"admission_peer_matches": int(peer.get("peer_id", 0)) == identity,
		"admission_generation_positive": int(peer.get("peer_generation", 0)) > 0,
		"transport_peer_matches": int(transport.get("peer_id", 0)) == identity,
		"transport_generation_matches": int(transport.get("peer_generation", 0)) == int(peer.get("peer_generation", 0)),
		"transport_token_present": not str(transport.get("auth_token", "")).is_empty()}
	for key: String in ["package_generation", "session_generation", "migration_generation"]:
		conditions[key + "_positive_current"] = int(epoch.get(key, 0)) > 0 and epoch.get(key) == current.get(key)
	var authenticated: bool = _all_conditions(conditions)
	conditions["peer_id_initial_matches"] = identity == _initial_peer_id
	conditions["peer_generation_initial_matches"] = int(peer.get("peer_generation", 0)) == _initial_peer_generation
	return {"conditions": conditions, "authenticated": authenticated, "same_identity": _all_conditions(conditions),
		"local_peer_id": identity, "initial_peer_id": _initial_peer_id, "initial_peer_generation": _initial_peer_generation,
		"admitted_peer": _primitive_fields(peer, ["peer_id", "peer_generation"]),
		"transport": _primitive_fields(transport, ["peer_id", "peer_generation"]),
		"offered_epoch": _primitive_fields(epoch, ["package_generation", "session_generation", "migration_generation"]),
		"current_epoch": _primitive_fields(current, ["package_generation", "session_generation", "migration_generation"])}


func _all_conditions(conditions: Dictionary) -> bool:
	for value: bool in conditions.values():
		if not value:
			return false
	return true


func _host_pilot_failure_state() -> Dictionary:
	var admitted: Dictionary = _read("client.admitted")
	var peer: int = int(admitted.get("peer_id", 0))
	var avatar: StringName = GameFlow.network_client_boarding_avatar_id(peer)
	var initial: Dictionary = _read("client.cabin")
	var publication: Dictionary = _publication(avatar)
	var wire: Dictionary = publication.get("wire", {}) as Dictionary
	var anchor: Node3D = _craft.get("_pilot_seat_anchor") as Node3D
	var remote: Dictionary = (_game.get("_network_remote_pilots") as Dictionary).get(_craft.ship_id, {}) as Dictionary
	var occupancies: Array = []
	var occupancy: bool = false
	for held: Dictionary in _game.network_session.get_boarding_snapshot().get("occupancies", []):
		if int(held.get("peer_id", 0)) == peer:
			occupancies.append(_primitive_fields(held, ["peer_id", "avatar_id", "ship_id", "ship_generation", "frame_id", "frame_generation", "role", "seat_id", "seat_generation", "claim_sequence"]))
			if held.get("avatar_id") == avatar and held.get("ship_id") == _craft.ship_id \
				and held.get("role") == &"pilot" and held.get("seat_id") == StringName("%s_pilot" % _craft.ship_id):
				occupancy = true
	var conditions: Dictionary = {"exact_pilot_occupancy": occupancy, "craft_remote_piloted": _craft.is_remote_piloted(),
		"remote_peer_matches": int(remote.get("peer_id", 0)) == peer,
		"publication_occupant_is_pilot_anchor": publication.get("occupant") == anchor,
		"publication_seated": bool(publication.get("seated", false)),
		"publication_remote_peer_matches": int(publication.get("remote_pilot_peer_id", 0)) == peer,
		"publication_owner_matches": int(publication.get("owner_peer_id", 0)) == peer,
		"wire_entity_matches": wire.get("entity_id") == avatar,
		"wire_generation_matches": int(wire.get("entity_generation", 0)) == int(initial.get("entity_generation", -1)),
		"published_state_seated": int(publication.get("published_state", -1)) == NetworkMovingInteriorRelationship.STATE_SEATED,
		"published_tick_positive": int(publication.get("published_tick", -1)) > 0}
	return {"conditions": conditions, "predicate_current": _all_conditions(conditions),
		"admitted_peer": _primitive_fields(admitted, ["peer_id", "peer_generation"]),
		"current_peer_generation": int((_game.network_session.get("_peer_generations") as Dictionary).get(peer, 0)),
		"walking_identity": _primitive_fields(initial, ["peer_id", "entity_id", "entity_generation", "player_id"]),
		"pilot_occupancies": occupancies, "remote_binding_peer": int(remote.get("peer_id", 0)),
		"remote_binding_craft": _node_identity(remote.get("craft") as Node),
		"remote_producer": _producer_state(remote.get("source") as ShipCommandSource),
		"craft_piloted": bool(_craft.get("_piloted")), "craft_remote_piloted": bool(_craft.get("_remote_piloted")),
		"publication": _primitive_fields(publication, ["entity_id", "generation", "frame_id", "owner_peer_id", "seated", "remote_pilot_peer_id", "server_simulated", "registered", "published_state", "published_tick", "seen_tick"]),
		"publication_occupant": _node_identity(publication.get("occupant") as Node),
		"wire": _primitive_fields(wire, ["entity_id", "entity_generation", "parent_frame_id", "parent_frame_generation", "occupancy_state", "server_tick", "sequence"])}


func _boundary(predicate: Callable, seconds: float, description: String) -> bool:
	return _require(await _until(predicate, seconds), description)


func _aborted() -> bool:
	return FileAccess.file_exists(_directory.path_join("abort")) \
		or (_profile_deadline > 0 and Time.get_ticks_msec() >= _profile_deadline)


func _until(predicate: Callable, seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if bool(predicate.call()):
			return true
		if (_profile_deadline > 0 or not _role.is_empty()) and _aborted():
			return false
		await _ticks(1)
	return false


func _wait_file(name: String, seconds: float) -> bool:
	# Exit receipts are independent of gameplay aborts and .done receipts.
	if name.ends_with(".exit"):
		var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
		while Time.get_ticks_msec() < deadline and not FileAccess.file_exists(_directory.path_join(name)):
			await _ticks(1)
		return _require(FileAccess.file_exists(_directory.path_join(name)), "actual owned OS exit receipt: " + name)
	return await _boundary(func(): return FileAccess.file_exists(_directory.path_join(name)), seconds,
		"peer boundary arrives: " + name)


const KATANA_STATION_ROUTE := [Vector3(8,0,11),Vector3(8,0,13.5),Vector3(35,0,13.5),
	Vector3(35,0,15.5),Vector3(39,0,15.5),Vector3(47,0,15.5),Vector3(39,0,15.5),
	Vector3(39,0,8.5),Vector3(47,0,8.5),Vector3(47,0,7),Vector3(47,0,-8),
	Vector3(64,0,-8),Vector3(64,0,-22),Vector3(64,0,-30),Vector3(65.4,0,-28.4)]


func _ground_host() -> void:
	if not await _button("IntroBeginShiftButton"): return
	if not await _boundary(func(): return _player.is_on_floor() and _player.is_control_enabled(),8.0,"playing host begins normal supported shift"): return
	if not _require(_game.host_network_session(_port).accepted,"playing host opens real production session"): return
	# This first new assertion uses only accepted-base APIs. Exact old source
	# must expose its real missing Katana ship/seat, never a missing new API.
	var snapshot := _game.network_session.get_boarding_snapshot()
	var registered := false
	var pilot_count := 0
	var other_seats := 0
	for ship in snapshot.get("ships",[]):
		if ship.get("ship_id") == &"katana_provisional": registered = true
	for seat in snapshot.get("seats",[]):
		if seat.get("ship_id") == &"katana_provisional":
			if seat.get("role") == &"pilot" and seat.get("seat_id") == &"katana_provisional_pilot": pilot_count += 1
			else: other_seats += 1
	print("KATANA_NETWORK_REGISTRATION_CONTROL: actual_snapshot=",snapshot," registered=",registered," pilot_count=",pilot_count," other_seats=",other_seats)
	if not _require(registered and pilot_count == 1 and other_seats == 0,"actual playing server registers exactly Katana and its sole pilot seat before any new API"): return
	_write("host.initial_home_landing",_ground_exit_operands())
	if not _ground_check_initial_home_dock(): return
	var start := _player.global_position
	if not await _ground_walk(start+Vector3(1,0,0),false): return
	if not _require(_player.global_position.distance_to(start)>0.8 and _player.is_on_floor() and not _player.is_seated(),"host really walks and remains a supported playing actor"): return
	_write("host.ready",{"pid":OS.get_process_id(),"playing":true})
	for role in ["client","client_b"]:
		if not await _wait_file(role+".main_ready",60.0): return
		if not await _wait_file(role+".admitted",30.0): return
	for role in ["client","client_b"]:
		if not await _wait_file(role+".opened",120.0): return
		if not await _boundary(func(): return _ground_canopy(true),8.0,"host sees actual opened Katana canopy and collision fraction"): return
		var peer := int(_read(role+".admitted").peer_id)
		var access: Dictionary = _game.get("_network_katana_ground_access")
		if not _require(int(access.get("peer_id",0)) == peer and _ground_pilot_count() == 0,"open access has one owner without granting any seat"): return
		if not await _wait_file(("client_b" if role == "client" else "client")+"."+role+".observed_open",8.0): return
		_write("host."+role+".open",{})
		if not await _wait_file(role+".seated",20.0): return
		if not await _boundary(func(): return _ground_canopy(false) and _ground_pilot_count() == 1,8.0,"host sees exact single pilot and sealed actual hull"): return
		if not _require(_ground_pilot_peer() == peer and not _player.is_seated() and not _game.get("_piloting") and _player.is_on_floor(),"current remote pilot owns ledger while host stays supported on foot"): return
		if not await _wait_file(("client_b" if role == "client" else "client")+"."+role+".observed_sealed",8.0): return
		_write("host."+role+".seated",{})
		if not await _wait_file(role+".inside_exit",20.0): return
		if not await _boundary(func(): return _ground_canopy(true) and _ground_pilot_count() == 0,8.0,"confirmed inside exit opens host ramp and clears exactly one seat"): return
		access = _game.get("_network_katana_ground_access")
		var before := _game.network_session.get_boarding_snapshot()
		var refused := _game._claim_network_host_pilot_seat(_craft)
		if not _require(int(access.get("peer_id",0)) == peer and access.get("phase") == &"exit"
			and not bool(refused.get("accepted",false)) and _game.network_session.get_boarding_snapshot() == before,
			"post-exit access owner prevents playing host from stealing the helm"): return
		if not await _wait_file(("client_b" if role == "client" else "client")+"."+role+".observed_exit",8.0): return
		_write("host."+role+".inside_exit",{})
		if not await _wait_file(role+".closed",30.0): return
		if not await _boundary(func(): return _ground_canopy(false),8.0,"outside close reaches actual host sealed state"): return
		if not _require((_game.get("_network_katana_ground_access") as Dictionary).is_empty() and _ground_pilot_count() == 0,"outside close retires only ground access ownership"): return
		if not await _wait_file(("client_b" if role == "client" else "client")+"."+role+".observed_closed",8.0): return
		_write("host."+role+".complete",{})
	if not _require(_ground_neighbors() == _ground_initial,"ground handoff preserves all fourteen other craft and exact homes"): return
	_write("host.ground_complete",{"pid":OS.get_process_id(),"playing":true})
	for role in ["client","client_b"]:
		if not await _wait_file(role+".ground_complete",12.0): return
	_write("host.release",{})


func _ground_client() -> void:
	if not await _wait_file("host.ready",30.0): return
	if not await _button("IntroServerBrowserButton"): return
	(_game.hud.get("_server_browser_address") as LineEdit).text = "127.0.0.1"
	(_game.hud.get("_server_browser_port") as LineEdit).text = str(_port)
	(_game.hud.get("_server_browser_player_name") as LineEdit).text = "Katana "+_role
	if not await _button("ServerBrowserManualJoinButton") or not await _boundary(_authenticated,20.0,"real remote Main authenticates through ordinary browser"): return
	_initial_peer_id = _game.network_session.multiplayer.get_unique_id()
	var admitted: Dictionary = (_game.network_session.get_server_offer().get("admission",{}) as Dictionary).get("peer",{})
	_initial_peer_generation = int(admitted.get("peer_generation",0))
	_write(_role+".admitted",{"pid":OS.get_process_id(),"peer_id":_initial_peer_id,"peer_generation":_initial_peer_generation})
	if not await _button("ServerBrowserBackButton") or not await _button("IntroBeginShiftButton"): return
	if not await _boundary(func(): return _player.is_on_floor() and _player.is_control_enabled(),8.0,"remote starts supported ordinary station walking"): return
	if _role == "client_b":
		if not await _ground_observe_stage("client","opened","open",true,120.0): return
		if not await _ground_observe_stage("client","seated","sealed",false,30.0): return
		if not await _ground_observe_stage("client","inside_exit","exit",true,30.0): return
		if not await _ground_foreign_access_refusal(): return
		_write("client_b.foreign_refused",{})
		if not await _ground_observe_stage("client","closed","closed",false,30.0): return
		if not await _wait_file("host.client.complete",8.0): return
	for point in KATANA_STATION_ROUTE:
		if not await _ground_walk(point,false): return
	var area := _craft.get_node("ShipBoardingArea") as ShipBoardingArea
	var old_generation: int = int(_game.get("_transition_generation"))
	_game._board_ship(_craft)
	if not _require(not area.is_reserved() and _game.get("_transition_generation") == old_generation and not _player.is_seated(),"outside sealed direct boarding refuses without reservation or transition"): return
	var hatch := _craft.get_node("CabinHatchInteraction") as ShipCabinHatch
	await _look(hatch.global_position)
	if not _require(_game.station_interaction_candidate == hatch,"normal remote look discovers actual reachable Katana hatch"): return
	await _press(&"interact")
	if not await _boundary(func(): return _ground_canopy(true) and (_game.get("_network_client_boarding_request") as Dictionary).is_empty(),8.0,"host-confirmed access opens logical and physical replica hull"): return
	if not await _ground_duplicate_open_refusal(): return
	_write(_role+".opened",{"peer":_initial_peer_id})
	if not await _wait_file("host."+_role+".open",8.0): return
	for point in [Vector3(-6.6,0,0),Vector3(-0.9,0.6,0)]:
		if not await _ground_walk(_craft.to_global(point),true): return
	await _look(_craft.get_pilot_seat_anchor().global_position)
	await _press(&"interact")
	if not await _boundary(func(): return (_player.is_seated_at(_craft.get_pilot_seat_anchor()) and _game.get("_piloting")
		and not _game.get("_transition_busy") and _ground_canopy(false)),8.0,"normal Interact seats same actual remote pilot and host seals canopy"): return
	var claim: Dictionary = _game.get("_network_client_boarding_claim")
	if not _require(claim.get("role") == &"pilot" and claim.get("seat_id") == &"katana_provisional_pilot"
		and area.get_reservation_token() == _player and _player.get_instance_id() == _initial_player_id,
		"actual remote Player holds only current single pilot claim"): return
	var duplicate_generation: int = int(_game.get("_transition_generation"))
	_game._board_ship(_craft)
	if not _require(_game.get("_transition_generation") == duplicate_generation and area.get_reservation_token() == _player,
		"duplicate actual seated boarding cannot change transition or physical reservation"): return
	_write(_role+".seated",{"peer":_initial_peer_id})
	if not await _wait_file("host."+_role+".seated",8.0): return
	_write(_role+".before_inside_exit",_ground_exit_operands())
	await _press(&"interact")
	_write(_role+".after_inside_exit_interact",_ground_exit_operands())
	if not await _boundary(func(): return (not _player.is_seated() and not _game.get("_transition_busy") and not _game.get("_piloting")
		and _player.is_on_floor() and _player.is_control_enabled() and not area.is_reserved() and _ground_canopy(true)),8.0,
		"host-confirmed grounded exit restores same supported inside Player and releases actual seat"): return
	if not _require(_craft.to_local(_player.global_position).distance_to(Vector3(-0.9,0.6,0))<0.05
		and (_player.get_node("%PlayerCamera") as Camera3D).current and not _craft.get_camera().current,
		"inside release retains exact stand and restores Player camera without exterior teleport"): return
	_write(_role+".inside_exit",{"peer":_initial_peer_id})
	if not await _wait_file("host."+_role+".inside_exit",8.0): return
	if _role == "client" and not await _wait_file("client_b.foreign_refused",15.0): return
	for point in [Vector3(-6.6,0,0),Vector3(-8,0,0),Vector3(-8,0,1.6),Vector3(-6.6,0,1.6)]:
		if not await _ground_walk(_craft.to_global(point),true): return
	await _look(hatch.global_position)
	if not _require(_game.station_interaction_candidate == hatch,"same outside Player reaches actual close control after full ramp walk"): return
	await _press(&"interact")
	if not await _boundary(func(): return _ground_canopy(false) and (_game.get("_network_client_boarding_request") as Dictionary).is_empty(),8.0,"outside close is host acknowledged and physically sealed"): return
	_write(_role+".closed",{})
	if not await _wait_file("host."+_role+".complete",8.0): return
	if _role == "client":
		if not await _ground_observe_stage("client_b","opened","open",true,120.0): return
		if not await _ground_observe_stage("client_b","seated","sealed",false,30.0): return
		if not await _ground_observe_stage("client_b","inside_exit","exit",true,30.0): return
		if not await _ground_observe_stage("client_b","closed","closed",false,30.0): return
	if not await _wait_file("host.ground_complete",120.0): return
	if not _require(_ground_neighbors() == _ground_initial and _player.is_on_floor() and not _player.is_seated(),"both full ground pilots finish supported with all fourteen other craft preserved"): return
	_write(_role+".ground_complete",{"pid":OS.get_process_id(),"player_id":str(_player.get_instance_id())})
	await _wait_file("host.release",12.0)


## Reads only retained publication, replica and HUD facts around ordinary exit.
## No publication is retried and no operation sample or authority is injected.
func _ground_exit_operands() -> Dictionary:
	var stream: NetworkRemoteCraftPoseStream = _game.get("_network_craft_pose_stream") as NetworkRemoteCraftPoseStream
	var sample: Dictionary = stream.latest_sample(_craft.get_ship_id()) if stream != null else {}
	var initial_publication: Dictionary = {"available":false,"reason":"startup publication result field absent on this source"}
	for property: Dictionary in _game.get_property_list():
		if property.get("name") == &"_network_katana_initial_landing_result":
			var retained: Variant = _game.get("_network_katana_initial_landing_result")
			if retained is Dictionary:
				initial_publication = (retained as Dictionary).duplicate(true)
			break
	var landings: Array = []
	var sections: Dictionary = _game.network_session.get_authoritative_snapshot().get("sections",{})
	for landing: Dictionary in sections.get("landing",[]):
		if StringName(landing.get("entity_id",&"")) == _craft.get_ship_id():
			landings.append(landing.duplicate(true))
	var title: Label = _game.hud.get("_toast_title") as Label
	var detail: Label = _game.hud.get("_toast_detail") as Label
	return {"wall":Time.get_unix_time_from_system(),"ticks":Engine.get_physics_frames(),
		"startup_publication_result":initial_publication,
		"operation_sample":sample,"committed_landing_records":landings,
		"landing_authority_entity":_game.network_session.get_landing_entity(_craft.get_ship_id()),
		"retained_local_operation":{"landed":bool(_craft.get("_landed")),"docked":bool(_craft.get("_docked_latch")),
			"engine":_craft.get("_engine_state"),"landing":bool(_craft.get("_landing_active"))},
		"boarding_audit":_game.get_network_client_boarding_audit(),
		"seated":_player.is_seated(),"piloting":bool(_game.get("_piloting")),
		"transition_busy":bool(_game.get("_transition_busy")),
		"toast_title":title.text if title != null else "",
		"toast_detail":detail.text if detail != null else ""}


func _ground_check_initial_home_dock() -> bool:
	var home := _game.world.get_berth_node(&"katana_home_berth") as ShipBerth
	var foreign_home := _game.world.get_berth_node(_game.ship.get_home_berth_id()) as ShipBerth
	var token := home.get_reservation_token(_craft)
	var initial: Dictionary = _game.get("_network_katana_initial_landing_result")
	var entity := _game.network_session.get_landing_entity(_craft.get_ship_id())
	if not _require(bool(initial.get("accepted",false)) and initial.get("status") == &"landing_snapshot_published"
		and entity.get("state") == &"landed" and bool(_craft.get("_docked_latch"))
		and bool(_game.call(&"_katana_ground_home_is_current",_craft)) and not token.is_empty(),
		"actual occupied supported Katana home initializes committed landing and operation dock latch"): return false
	var before := _ground_home_dock_state(home)
	var wrong_token: Dictionary = _craft.call(&"confirm_initial_home_dock",home,StringName(str(token)+":foreign"))
	if not _require(not bool(wrong_token.get("accepted",false)) and _ground_home_dock_state(home) == before,
		"wrong initial-home token refuses atomically without changing craft contract or occupied lease"): return false
	var wrong_home: Dictionary = _craft.call(&"confirm_initial_home_dock",foreign_home,token)
	return _require(is_instance_valid(foreign_home) and foreign_home != home
		and not bool(wrong_home.get("accepted",false)) and _ground_home_dock_state(home) == before,
		"actual foreign home refuses atomically without changing craft contract or occupied lease")


func _ground_home_dock_state(home: ShipBerth) -> Dictionary:
	return {"transform":_craft.global_transform,"velocity":_craft.velocity,
		"landed":_craft.get("_landed"),"docked":_craft.get("_docked_latch"),
		"engine":_craft.get("_engine_state"),"piloted":_craft.is_piloted(),
		"landing_contract":_craft.get_landing_contract_report(),
		"home_owner":home.get_reservation_owner().get_instance_id(),
		"home_occupant":home.get_occupant().get_instance_id(),"home_token":home.get_reservation_token(_craft),
		"boarding":_game.network_session.get_boarding_snapshot(),"neighbors":_ground_neighbors()}


func _ground_foreign_access_refusal() -> bool:
	var pose := _player.global_transform
	var before: Dictionary = _game.get("_network_client_boarding_claim")
	var seats: Array[StringName] = [&"katana_provisional_pilot"]
	var asked: Dictionary = _game.call("_begin_network_client_boarding_request",_craft,null,&"access_close",&"pilot",seats)
	if not _require(bool(asked.get("accepted",false)),"foreign negative request enters existing authenticated boarding transport"): return false
	if not await _boundary(func(): return (_game.get("_network_client_boarding_request") as Dictionary).is_empty(),8.0,"foreign access receives authoritative refusal"): return false
	var audit: Dictionary = _game.get("_network_client_boarding_audit")
	return _require(audit.get("last_status") == &"ground_access_owned" and _player.global_transform == pose
		and (_game.get("_network_client_boarding_claim") as Dictionary) == before and _ground_canopy(true),
		"other peer cannot close or steal retained post-exit access and remains unmoved on foot")


func _ground_canopy(open: bool) -> bool:
	return _craft.is_canopy_open() == open and absf(float(_craft.get("_access_fraction"))-(1.0 if open else 0.0))<0.001


func _ground_pilot_count() -> int:
	var count := 0
	for occupancy in _game.network_session.get_boarding_snapshot().get("occupancies",[]):
		if occupancy.get("ship_id") == &"katana_provisional": count += 1
	return count


func _ground_pilot_peer() -> int:
	for occupancy in _game.network_session.get_boarding_snapshot().get("occupancies",[]):
		if occupancy.get("ship_id") == &"katana_provisional": return int(occupancy.get("peer_id",0))
	return 0


func _ground_neighbors() -> Dictionary:
	var result := {}
	for craft: HeroShip in _game.get_flyable_ships():
		if craft == _craft: continue
		var berth := _game.world.get_berth_node(craft.get_home_berth_id()) as ShipBerth
		result[craft.get_ship_id()] = {"pose":craft.global_transform,"source":_game.get_combat_authority().get_source_id(craft),
			"settings":[craft.mouse_sensitivity,craft.invert_mouse_y,craft.get_camera().fov,craft.maximum_chase_camera_rotation_lag_degrees],
			"berth_pose":berth.get_dock_transform(),"owner":berth.get_reservation_owner(),"occupant":berth.get_occupant(),
			"token":berth.get_reservation_token(craft),"center":berth.landing_volume_center}
	return result


func _ground_walk(target: Vector3,ramp: bool) -> bool:
	var reached := false
	for frame in (400 if ramp else 900):
		if _aborted(): return false
		var offset := target-_player.global_position
		offset.y = 0
		if absf(offset.x)<(0.005 if ramp else 0.02): offset.x = 0
		if absf(offset.z)<(0.005 if ramp else 0.02): offset.z = 0
		if offset.length()<=(0.01 if ramp else 0.035):
			reached = true
			break
		var direction := (_player.get_node("%CameraYaw") as Node3D).global_basis.inverse()*offset.normalized()
		_release_walk()
		var strength := (0.23 if offset.length()<0.12 else 0.35 if offset.length()<0.7 else 1.0) if ramp else (0.4 if offset.length()<0.8 else 1.0)
		_action(&"move_right" if direction.x>0 else &"move_left",true,absf(direction.x)*strength)
		_action(&"move_back" if direction.z>0 else &"move_forward",true,absf(direction.z)*strength)
		await _ticks(1)
	_release_walk()
	await _ticks(12)
	print("KATANA_NETWORK_GROUND_WALK: role=",_role," target=",target," actual=",_player.global_position," reached=",reached)
	return _require(reached and _player.is_on_floor() and _player.get_instance_id() == _initial_player_id,
		"same actual Player continuously walks supported station or ramp endpoint")


func _ground_observe_stage(role: String,marker: String,label: String,open: bool,seconds: float) -> bool:
	if not await _wait_file(role+"."+marker,seconds): return false
	if not await _boundary(func(): return _ground_canopy(open),8.0,"third real peer observes exact host canopy state "+role+" "+label): return false
	_write(_role+"."+role+".observed_"+label,{"open":_craft.is_canopy_open(),"fraction":_craft.get("_access_fraction")})
	return true


func _ground_duplicate_open_refusal() -> bool:
	var pose := _player.global_transform
	var seats: Array[StringName] = [&"katana_provisional_pilot"]
	var asked: Dictionary = _game.call("_begin_network_client_boarding_request",_craft,null,&"access_open",&"pilot",seats)
	if not _require(bool(asked.get("accepted",false)),"duplicate open enters authenticated ordered access stream"): return false
	if not await _boundary(func(): return (_game.get("_network_client_boarding_request") as Dictionary).is_empty(),8.0,"duplicate access receives actual refusal"): return false
	return _require((_game.get("_network_client_boarding_audit") as Dictionary).get("last_status") == &"ground_access_already_open"
		and (_game.get("_network_client_boarding_claim") as Dictionary).is_empty() and _ground_canopy(true)
		and _player.global_transform == pose,"duplicate open cannot steal access, close canopy, create a claim or move actor")
