## test-matrix-display: input-only
extends "res://tests/network/halyard_network_passenger_route_test.gd"

## Actual playing host and one remote. The inherited runner owns private Xvfb,
## profiles, abort/reaping and real process exit receipts. No staged actor poses.
const TITAN_ROUTE := [Vector3(8,0,11),Vector3(8,0,13.5),Vector3(35,0,13.5),Vector3(35,0,15.5),Vector3(43,0,15.5),Vector3(43,0,24.8),Vector3(48.1,0,24.8),Vector3(48.1,0,28),Vector3(68.5,0,28),Vector3(68.5,0,38),Vector3(83,0,38),Vector3(93.3,0,38),Vector3(116.5,0,38),Vector3(116.5,0,46),Vector3(124.5,0,46),Vector3(129.65,0,41.55),Vector3(130.5,0,38),Vector3(135,0,38),Vector3(139.5,0,38),Vector3(139.5,0,39.9),Vector3(144,0,39.9)]
const TITAN_CABIN := [Vector3(1.9,0,14.5),Vector3(0,0,14.5),Vector3(0,0,13),Vector3(0,0.4,10.5),Vector3(0,0.8,8),Vector3(0,0.8,6.5),Vector3(0,0.8,5.2),Vector3(0,0.8,1.8)]
var _reconnect := false
var _titan_complete := false
var _selected_seat: ShipCrewSeat
var _titan_player_id := 0
var _titan_peer := 0
var _titan_old_record: Dictionary = {}
var _titan_body_id := 0
var _titan_claim := 0
var _titan_moving_samples := 0
var _titan_min_speed := INF
var _titan_authority_walk_origin := Vector3.INF
var _titan_authority_walk_distance := 0.0

func _peer_profile() -> Dictionary:
	return {"script":"res://tests/network/titan_network_passenger_route_test.gd", "client_roles":["client"], "private_environment":true, "total_seconds":300.0, "abort_exit_grace_seconds":10.0}

func _peer_arguments(role: String, display: PackedStringArray) -> PackedStringArray:
	var args := super._peer_arguments(role, display)
	if _reconnect: args.append("--reconnect")
	return args

func _print_peer_success() -> void:
	print("TITAN_NETWORK_PASSENGER_RECONNECT_OK" if _reconnect else "TITAN_NETWORK_PASSENGER_ROUTE_OK")

func _check_peer_execution_receipts(peers: Dictionary) -> void:
	for role in peers:
		_check(_read(role + ".done").get("complete") == true, "explicit Titan terminal handshake: " + str(role))

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	_reconnect = "--reconnect" in args
	args.erase("--reconnect")
	var pack := args.find("--package-under-test")
	if pack >= 0:
		_package_under_test = args[pack + 1]
		args.remove_at(pack + 1)
		args.remove_at(pack)
	if args.size() < 3:
		await _orchestrate()
		return
	_role = args[0]
	_directory = args[1]
	_port = int(args[2])
	_profile_deadline = Time.get_ticks_msec() + 300000
	_write(_role + ".script_ready", {"pid":OS.get_process_id()})
	if not _package_under_test.is_empty():
		_check(FileAccess.file_exists("res://project.binary"), "actual selected packaged Main content")
	_game = Main.instantiate() as GameFlow
	_store_path = "user://titan-network-peer.json"
	var store := UserDataStore.new(_store_path)
	store.load()
	_game.configure_runtime_settings_persistence(store)
	root.add_child(_game)
	await _ticks(4)
	_craft = _game.get_node("TitanMediumTransport") as HeroShip
	_player = _game.player
	_titan_player_id = _player.get_instance_id()
	var seat_id := "passenger_starboard_01" if _reconnect else "passenger_port_01"
	_selected_seat = _craft.get_node("TitanOriginalShell/" + seat_id + "/SoloPassengerSeatInteraction") as ShipCrewSeat
	_write(_role + ".main_ready", {"pid":OS.get_process_id(), "player":str(_titan_player_id)})
	if _role == "host": await _titan_host()
	else: await _titan_client()
	_check(_titan_complete, "selected Titan ordinary journey reaches explicit terminal handshake")
	if _failures.is_empty():
		_write(_role + ".done", {"checks":_checks,"failures":_failures,"complete":true})
		await _titan_quit()
	else:
		_titan_release()
		_game.shutdown_network_session(&"titan_test_failed")
		_game.release_mouse_capture()
		_write(_role + ".done", {"checks":_checks,"failures":_failures,"complete":false})
		for failure in _failures: push_error(failure)
		quit(1)

func _check(condition: bool, description: String) -> void:
	super._check(condition, description)
	if not condition and not _role.is_empty() and not FileAccess.file_exists(_directory.path_join("abort")):
		var state := {"role":_role,"description":description,"player":str(_player.global_position) if is_instance_valid(_player) else "", "phase":_game.phase if is_instance_valid(_game) else -1, "seat":_game.network_session.get_passenger_replica_snapshot() if is_instance_valid(_game) else {}}
		_write(_role + ".first_failure", state)
		_write("abort",state)
		print("TITAN_FIRST_FAILURE: ",state)

func _titan_boundary(predicate: Callable, seconds: float, description: String) -> bool:
	return _ordinary_require(await _until(predicate,seconds),description)

func _until(predicate: Callable, seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000)
	while Time.get_ticks_msec() < deadline:
		if predicate.call(): return true
		if _ordinary_aborted(): return false
		await _ticks(1)
	return false

func _titan_begin() -> bool:
	if not await _ordinary_button("IntroBeginShiftButton"): return false
	return await _titan_boundary(func(): return _game.phase == GameFlow.Phase.APPROACH_SHIP and _player.is_on_floor() and _player.is_control_enabled(),5,"ordinary Begin keeps supported station Player")

func _titan_browser(join: bool) -> bool:
	if not await _ordinary_button("IntroServerBrowserButton" if _game.phase == GameFlow.Phase.INTRO else "ServerBrowserButton"): return false
	(_game.hud.get("_server_browser_port") as LineEdit).text = str(_port)
	(_game.hud.get("_server_browser_address") as LineEdit).text = "127.0.0.1"
	if not await _ordinary_button("ServerBrowserManualJoinButton" if join else "ServerBrowserHostButton"): return false
	if not await _titan_boundary(_ordinary_authenticated if join else func(): return _game.network_session.is_server() and _game.network_session.is_session_active(),20,"actual browser session admission"): return false
	return await _ordinary_button("ServerBrowserBackButton")

func _titan_station_walk() -> bool:
	for point in TITAN_ROUTE:
		if not await _titan_walk(point): return false
	return true

func _titan_cabin_walk() -> bool:
	for point in TITAN_CABIN:
		if not await _titan_walk(_craft.to_global(point)): return false
	return true

func _titan_hatch() -> ShipCabinHatch:
	return _craft.get_node("TitanOriginalShell/CabinHatchInteraction") as ShipCabinHatch

func _titan_sit() -> bool:
	if not await _titan_walk(_selected_seat.get_entry_transform().origin): return false
	await _titan_aim(_selected_seat.global_position)
	var already_admitted := _game._network_client_boarding_holds(_craft)
	await _titan_key(KEY_E)
	if not already_admitted:
		if not await _titan_boundary(func(): return _game._network_client_boarding_holds(_craft) and _game.get_network_remote_body_intent_source() != null and _game.get_network_remote_body_intent_source().is_bound(),8,"first physical chair E obtains fresh standing body admission"): return false
		if not await _titan_walk(_selected_seat.get_entry_transform().origin): return false
		await _titan_aim(_selected_seat.global_position)
		await _titan_key(KEY_E)
	return await _titan_boundary(_titan_seated,8,"ordinary E seats exact passenger anchor with consumed claim")

func _titan_seated() -> bool:
	var view := _game.network_session.get_passenger_replica_snapshot()
	var assignment := view.get("assignment",{}) as Dictionary
	return _player.get_instance_id() == _titan_player_id and _player.is_seated_at(_selected_seat.get_seat_anchor()) and not _game._transition_busy and not _game._piloting and view.get("seated") == true and assignment.get("seat_id") == _selected_seat.get_seat_id() and int(assignment.get("claim_sequence",0)) > 0

func _titan_host_seated() -> bool:
	var simulation := _game.get_network_remote_body_simulation()
	var avatar := GameFlow.network_client_boarding_avatar_id(_titan_peer)
	var body := simulation.get_body(avatar) as PlayerController
	var owner: CrewSeatRoleAuthority = _craft.get_crew_role_authority()
	return body != null and owner != null and body.is_seated_at(_selected_seat.get_seat_anchor()) and simulation.get_body_crew_seat(avatar) == _selected_seat and owner.get_assignment(_titan_peer,avatar).get("seat_id") == _selected_seat.get_seat_id()

func _titan_manifest() -> Dictionary:
	var avatar := GameFlow.network_client_boarding_avatar_id(_titan_peer)
	var simulation := _game.get_network_remote_body_simulation()
	var body := simulation.get_body(avatar)
	return {"peer":_titan_peer,"player":str(_titan_player_id),"body":str(body.get_instance_id()) if body != null else "", "record":simulation.get_body_record(avatar),"assignment":_craft.get_crew_role_authority().get_assignment(_titan_peer,avatar),"helm":_game._piloting,"ship":str(_craft.global_position)}

func _titan_host() -> void:
	if not await _titan_browser(false): return
	_write("host.ready",{})
	if not await _titan_begin() or not await _titan_station_walk(): return
	await _titan_aim(_titan_hatch().global_position)
	await _titan_key(KEY_E)
	if not await _titan_boundary(func(): return _craft.is_canopy_open(),8,"host physically opens Titan stern hatch"): return
	# Stand clear of the actual shared route while guest walks in.
	if not await _titan_walk(_craft.to_global(Vector3(1.9,0,14.5))): return
	_write("host.hatch_open",{})
	if not await _wait_file("client.seated",60): return
	_titan_peer = int(_read("client.seated").peer)
	if not await _titan_boundary(_titan_host_seated,8,"host owns actual supported remote passenger body/chair"): return
	var simulation := _game.get_network_remote_body_simulation()
	var avatar := GameFlow.network_client_boarding_avatar_id(_titan_peer)
	_titan_old_record = simulation.get_body_record(avatar)
	_titan_body_id = simulation.get_body(avatar).get_instance_id()
	_titan_claim = int(_craft.get_crew_role_authority().get_assignment(_titan_peer,avatar).claim_sequence)
	if not await _titan_cabin_walk() or not await _titan_walk(_craft.to_global(Vector3(0,0.8,-4.2))): return
	await _titan_key(KEY_E)
	if not await _titan_boundary(func(): return _game._piloting and _player.is_seated_at(_craft.get_pilot_seat_anchor()) and not _game._transition_busy,8,"playing host physically claims sole helm"): return
	_write("host.helm",_titan_manifest())
	if not _reconnect:
		var berth := _game.world.get_berth_node(&"titan_home_berth") as ShipBerth
		var dock := berth.get_dock_transform()
		Input.action_press(&"move_forward")
		if not await _titan_boundary(func(): return not _craft._departure_lift_active and not _craft.get_telemetry().landed and _craft.global_position.distance_to(dock.origin) > 5,8,"real host throttle starts and departs more than five metres"): return
		_titan_release()
		_write("host.moving",_titan_manifest())
		if not await _titan_flight(dock): return
		if not await _wait_file("client.reseated",30): return
		if not _ordinary_require(_titan_host_seated() and simulation.get_body(avatar).get_instance_id() == _titan_body_id and int(_craft.get_crew_role_authority().get_assignment(_titan_peer,avatar).claim_sequence) > _titan_claim and _game._piloting and _game._network_remote_pilots.is_empty() and _titan_moving_samples > 1 and _titan_min_speed > 0.1 and _titan_authority_walk_distance > 0.6,"same actual remote body reseats with fresh claim while host keeps sole helm"): return
		_write("host.reseated",_titan_manifest())
		await _titan_key(KEY_L)
		if not await _titan_boundary(func(): return _game.phase == GameFlow.Phase.SHUT_DOWN and berth.get_occupant() == _craft and _craft.global_position.distance_to(dock.origin) < 0.05,8,"ordinary host L lands at exact own occupied berth"): return
		await _ticks(90)
		if not _ordinary_require(_craft.get_telemetry().engine_state == HeroShip.ENGINE_OFFLINE,"real neutral dock reaches OFFLINE"): return
		_write("host.docked",_titan_manifest())
	else:
		_write("host.docked",_titan_manifest())
		if not await _titan_host_reconnect(): return
	if not await _wait_file("client.exited",30): return
	if not await _titan_boundary(func(): return simulation.get_body(GameFlow.network_client_boarding_avatar_id(_titan_peer)) == null and _craft.get_crew_role_authority().get_assignment(_titan_peer,GameFlow.network_client_boarding_avatar_id(_titan_peer)).is_empty(),8,"physical exit retires host body and exact passenger chair"): return
	_write("host.exit_checked",{})
	if not await _wait_file("client.complete",8): return
	_titan_complete = true

func _titan_client() -> void:
	if not await _titan_browser(true) or not await _titan_begin() or not await _titan_station_walk(): return
	if not await _wait_file("host.hatch_open",60) or not await _titan_cabin_walk() or not await _titan_sit(): return
	_titan_peer = _game.network_session.multiplayer.get_unique_id()
	_write("client.seated",{"peer":_titan_peer,"view":_game.network_session.get_passenger_replica_snapshot()})
	if not _reconnect:
		# Physical host cabin/helm setup precedes the unchanged action clock.
		if not await _wait_file("host.helm",60): return
		if not await _wait_file("host.moving",8): return
		await _titan_key(KEY_E)
		if not await _titan_boundary(func(): return not _player.is_seated() and not _game._transition_busy and _player.is_on_floor(),8,"remote stands on real moving cabin support"): return
		var start := _craft.to_local(_player.global_position)
		var moving_start := _craft.global_position
		_write("client.stood",{"ship":str(moving_start)})
		if not await _titan_walk(_craft.to_global(Vector3(0,0.8,3.0)),true): return
		if not _ordinary_require(_craft.to_local(_player.global_position).distance_to(start) > 0.6 and _craft.global_position.distance_to(moving_start) > 0.1 and _craft.velocity.length() > 0.1,"same remote walks over point six metres in moving cabin"): return
		if not await _titan_sit(): return
		_write("client.reseated",{"view":_game.network_session.get_passenger_replica_snapshot()})
		if not await _wait_file("host.docked",60): return
	else:
		if not await _wait_file("host.docked",60) or not await _titan_client_reconnect(): return
	if not await _titan_exit_walk(): return
	_write("client.exited",{})
	if not await _wait_file("host.exit_checked",8): return
	_write("client.complete",{})
	_titan_complete = true

func _titan_host_reconnect() -> bool:
	if not await _wait_file("client.disconnect_occupied",30) or not await _titan_boundary(_titan_host_seated,8,"original current chair occupied at actual disconnect boundary"): return false
	var simulation := _game.get_network_remote_body_simulation()
	var old_avatar := GameFlow.network_client_boarding_avatar_id(_titan_peer)
	_titan_old_record = simulation.get_body_record(old_avatar)
	_titan_body_id = simulation.get_body(old_avatar).get_instance_id()
	_write("host.disconnect_go",{})
	if not await _wait_file("client.disconnected",8): return false
	if not await _titan_boundary(func(): return simulation.get_body(old_avatar) == null and _craft.get_crew_role_authority().get_assignment(_titan_peer,old_avatar).is_empty(),8,"actual disconnect retires old body and chair"): return false
	var retired_attempt := _titan_old_record.duplicate()
	retired_attempt.body = _player
	retired_attempt.craft = _craft
	retired_attempt.frame = _craft.get_moving_interior_component()
	var refused := _game._network_engineer_binding.titan.claim(retired_attempt,_selected_seat)
	if not _ordinary_require(not refused.get("accepted",false) and _game._piloting and _game._network_remote_pilots.is_empty(),"retired entity generation cannot reclaim passenger or host helm"): return false
	_write("host.disconnected_checked",{})
	if not await _wait_file("client.rejoined_seated",60): return false
	_titan_peer = int(_read("client.rejoined_seated").peer)
	if not await _titan_boundary(_titan_host_seated,8,"actual rejoined peer physically earns fresh exact chair"): return false
	var fresh := simulation.get_body_record(GameFlow.network_client_boarding_avatar_id(_titan_peer))
	var stale: Dictionary = (simulation.get("_bodies") as Dictionary)[fresh.entity_id].duplicate()
	stale.entity_generation = int(fresh.entity_generation) - 1
	if not _ordinary_require(not _game._network_engineer_binding.titan.claim(stale,_selected_seat).get("accepted",false),"current real body refuses stale entity generation"): return false
	if not _ordinary_require((fresh.entity_id != _titan_old_record.entity_id or fresh.entity_generation != _titan_old_record.entity_generation) and simulation.get_body(fresh.entity_id).get_instance_id() != _titan_body_id and _game._piloting and _game._network_remote_pilots.is_empty(),"fresh reconnect lineage retains only host helm"): return false
	_write("host.rejoined_checked",_titan_manifest())
	return true

func _titan_client_reconnect() -> bool:
	# First use the physical docked hatch, then occupy the same chair again.
	# Its authoritative open ramp also supports the later interrupted return.
	if not await _titan_exit_walk() or not await _titan_cabin_walk() or not await _titan_sit(): return false
	_write("client.disconnect_occupied",{})
	if not await _wait_file("host.disconnect_go",8): return false
	await _titan_key(KEY_ESCAPE)
	if not await _ordinary_button("ServerBrowserButton") or not await _ordinary_button("ServerBrowserDisconnectButton"): return false
	if not await _titan_boundary(func(): return not _game.network_session.is_session_active() and not _player.is_seated(),8,"normal browser disconnect clears occupied local seat"): return false
	_write("client.disconnected",{})
	if not await _wait_file("host.disconnected_checked",8): return false
	if not await _ordinary_button("ServerBrowserBackButton") or not await _ordinary_button("ResumeButton"): return false
	if not await _titan_exit_walk(): return false
	await _titan_key(KEY_ESCAPE)
	if not await _ordinary_button("ServerBrowserButton"): return false
	(_game.hud.get("_server_browser_port") as LineEdit).text = str(_port)
	(_game.hud.get("_server_browser_address") as LineEdit).text = "127.0.0.1"
	if not await _ordinary_button("ServerBrowserManualJoinButton") or not await _titan_boundary(_ordinary_authenticated,20,"normal browser rejoin authenticates fresh peer"): return false
	if not await _ordinary_button("ServerBrowserBackButton") or not await _ordinary_button("ResumeButton"): return false
	await _titan_aim(_titan_hatch().global_position)
	if not _craft.is_canopy_open(): await _titan_key(KEY_E)
	if not await _titan_cabin_walk() or not await _titan_sit(): return false
	_titan_peer = _game.network_session.multiplayer.get_unique_id()
	_write("client.rejoined_seated",{"peer":_titan_peer,"view":_game.network_session.get_passenger_replica_snapshot()})
	return await _wait_file("host.rejoined_checked",8)

func _titan_flight(dock: Transform3D) -> bool:
	var target := dock * Vector3(0,10,-31.2)
	var deadline := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < deadline and not _ordinary_aborted():
		if FileAccess.file_exists(_directory.path_join("client.stood")) and not FileAccess.file_exists(_directory.path_join("client.reseated")):
			_titan_moving_samples += 1
			_titan_min_speed = minf(_titan_min_speed,_craft.velocity.length())
			var body := _game.get_network_remote_body_simulation().get_body(GameFlow.network_client_boarding_avatar_id(_titan_peer)) as PlayerController
			if body != null and not body.is_seated():
				var local := _craft.to_local(body.global_position)
				if _titan_authority_walk_origin == Vector3.INF: _titan_authority_walk_origin = local
				_titan_authority_walk_distance = maxf(_titan_authority_walk_distance,local.distance_to(_titan_authority_walk_origin))
		var offset := target - _craft.global_position
		var distance := offset.length()
		_titan_release()
		if distance < 0.6 and _craft.velocity.length() <= 0.35: return true
		var direction := _craft.global_basis.inverse() * offset.normalized()
		var error := atan2(direction.y,-direction.z)
		if absf(error) > 0.003: Input.action_press(&"pitch_up" if error > 0 else &"pitch_down",clampf(absf(error)*3,0.08,1))
		var speed := minf(6,distance*0.9)
		if _craft.velocity.length() > speed + 0.1: Input.action_press(&"brake")
		elif distance > 0.45: Input.action_press(&"move_forward",clampf((speed-_craft.velocity.length())*0.3+0.13,0.12,0.8))
		await _ticks(1)
	_titan_release()
	return _ordinary_require(false,"ordinary host flight reaches unchanged Titan capture goal")

func _titan_aim(target: Vector3) -> void:
	for frame in 180:
		var direction := (target-_player.get_interaction_origin()).slide(Vector3.UP).normalized()
		var forward := _player.get_interaction_direction().slide(Vector3.UP).normalized()
		var angle := forward.signed_angle_to(direction,Vector3.UP)
		if absf(angle)<0.03: break
		var motion := InputEventJoypadMotion.new()
		motion.axis = JOY_AXIS_RIGHT_X
		motion.axis_value = -signf(angle)*(0.4 if absf(angle)<0.25 else 1.0)
		Input.parse_input_event(motion)
		Input.flush_buffered_events()
		await _ticks(1)
	var release := InputEventJoypadMotion.new()
	release.axis = JOY_AXIS_RIGHT_X
	Input.parse_input_event(release)
	Input.flush_buffered_events()
	await _ticks(2)

func _titan_walk(target: Vector3, moving: bool = false) -> bool:
	moving = moving or (_game.phase == GameFlow.Phase.IN_FLIGHT_CABIN and not _craft.get_telemetry().landed)
	var local_target := _craft.to_local(target)
	var deadline := Time.get_ticks_msec()+15000
	while Time.get_ticks_msec()<deadline and not _ordinary_aborted():
		if moving: target = _craft.to_global(local_target)
		var offset := (target-_player.global_position).slide(Vector3.UP)
		if absf(offset.x)<0.02: offset.x = 0
		if absf(offset.z)<0.02: offset.z = 0
		if offset.length()<0.035:
			_titan_release()
			await _ticks(12)
			print("TITAN_NETWORK_WALK: ",_role," target=",target," actual=",_player.global_position)
			return _ordinary_require(_player.is_on_floor() and _player.get_instance_id()==_titan_player_id,"same supported Player reaches ordinary walk goal")
		var direction := (_player.get_node("%CameraYaw") as Node3D).global_basis.inverse()*offset.normalized()
		_titan_release()
		var strength := 0.4 if offset.length()<0.8 else 1.0
		Input.action_press(&"move_right" if direction.x>0 else &"move_left",absf(direction.x)*strength)
		Input.action_press(&"move_back" if direction.z>0 else &"move_forward",absf(direction.z)*strength)
		await _ticks(1)
	_titan_release()
	print("TITAN_NETWORK_WALK_STOP: ",_role," target=",target," actual=",_player.global_position," floor=",_player.is_on_floor()," velocity=",_player.velocity)
	return _ordinary_require(false,"ordinary walk reaches goal within original fifteen seconds")

func _titan_release() -> void:
	for action in ORDINARY_WALK_ACTIONS+[&"pitch_up",&"pitch_down",&"brake",&"interact",&"landing_assist",&"fire"]: Input.action_release(action)

func _titan_key(key: Key) -> void:
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _ticks(1)

func _titan_quit() -> void:
	_titan_release()
	await _titan_key(KEY_ESCAPE)
	var exit_button := _game.hud.find_child("ExitButton",true,false) as Control
	for frame in 160:
		if root.gui_get_focus_owner()==exit_button: break
		await _titan_key(KEY_TAB)
	if not _ordinary_require(root.gui_get_focus_owner()==exit_button,"normal pause Tab focuses actual Exit to desktop"):
		quit(1)
		return
	await _titan_key(KEY_ENTER)
	for frame in 120: await process_frame
	_check(false,"normal UI Quit terminates actual process")
	quit(1)

func _titan_exit_walk() -> bool:
	if _player.is_seated(): await _titan_key(KEY_E)
	if not await _titan_boundary(func(): return not _player.is_seated() and not _game._transition_busy and _player.is_on_floor(),8,"remote stands at OFFLINE dock"): return false
	for point in [Vector3(0,0.8,5.2),Vector3(0,0.8,6.5),Vector3(1.4,0.8,7.1)]:
		if not await _titan_walk(_craft.to_global(point)): return false
	await _titan_aim(_titan_hatch().global_position)
	if _game._network_client_boarding_holds(_craft) or not _craft.is_canopy_open(): await _titan_key(KEY_E)
	if not await _titan_boundary(func(): return not _game._network_client_boarding_holds(_craft) and _craft.is_canopy_open(),8,"physical hatch E releases cabin and opens supported ramp"): return false
	for point in [Vector3(0,0.8,7.1),Vector3(0,0.8,8),Vector3(0,0.4,10.5),Vector3(0,0,13),Vector3(0,0,14.5)]:
		if not await _titan_walk(_craft.to_global(point)): return false
	if not _ordinary_require(_player.get_instance_id() == _titan_player_id and _player.is_on_floor() and not _player.is_seated() and _game.titan_cargo.snapshot().locker == 4 and _game.titan_cargo.snapshot().titan == 0,"same supported Player physically exits with conserved untouched cargo"): return false
	return true


func _wait_file(name: String, seconds: float) -> bool:
	# Preserve the runner's independent exit grace even after gameplay abort.
	if name.ends_with(".exit"):
		var deadline := Time.get_ticks_msec() + int(seconds * 1000)
		while Time.get_ticks_msec() < deadline and not FileAccess.file_exists(_directory.path_join(name)):
			await _ticks(1)
		return _ordinary_require(FileAccess.file_exists(_directory.path_join(name)),"actual owned OS exit receipt: " + name)
	return await super._wait_file(name,seconds)
