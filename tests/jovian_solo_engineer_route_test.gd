## test-matrix-network: required
## test-matrix-display: input-only
extends SceneTree

## Ordinary engineer admission, repair and lifetime regression in actual Main.
## Each independent route stages only at the exterior cargo ramp; subsequent
## cabin entry, chair/helm handoffs and walking use ordinary Player input.
## Opt-in --jovian-ordinary-engineer instead walks from normal HUD Begin Shift
## through the freight connector, cargo ramp, engineer repair and physical return.
## Requires --jovian-ordinary-private-root=<absolute root>, private XDG roots,
## actual X11/Dummy and JOVIAN_ORDINARY_PRIVATE_X11=1 on the owner's isolated Xvfb.
## Synthetic raw keys / Player mouse consumer only; OS devices, rendered pixels,
## flight, combat and multiplayer are NOT_RUN. One disclosed component hit is
## the only gameplay fixture. Outer owner keeps the existing 300-second cap.

const MAIN_SCENE := preload("res://scenes/main.tscn")

var _failures: Array[String] = []
var _assertions := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	if "--jovian-ordinary-engineer" in OS.get_cmdline_user_args():
		await _ordinary_route(OS.get_cmdline_user_args())
		if _ordinary_exit_requested:
			return
		_ordinary_release()
		paused = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if is_instance_valid(_ordinary_game):
			_ordinary_game.queue_free()
			await process_frame
		_finish()
		return
	if "--halyard-engineer" in OS.get_cmdline_user_args():
		await _halyard_route()
		_finish()
		return
	var game := MAIN_SCENE.instantiate() as GameFlow
	_check(game != null, "production Main scene instantiates")
	if game == null:
		_finish()
		return
	var path := "user://jovian-engineer-route-%d.json" % OS.get_process_id()
	var store := UserDataStore.new(path)
	store.load()
	_check(bool(store.commit({"cargo": {"sealed_manifest": ["retained freight"]}}, 0, &"fixture_cargo").accepted), "real shared file retains unrelated cargo namespace")
	_check(game.configure_runtime_settings_persistence(store), "Main uses real private shared store")
	root.add_child(game)
	await process_frame
	await physics_frame
	await physics_frame

	var player := game.get_node_or_null(^"Player") as PlayerController
	var world := game.get_node_or_null(^"ShipyardWorld") as ShipyardWorld
	var jovian := game.get_node_or_null(^"JovianLightFreighter") as JovianLightFreighter
	_check(player != null and world != null and jovian != null,
		"production player, world and Jovian are live")
	if player == null or world == null or jovian == null:
		game.queue_free()
		await process_frame
		_finish()
		return

	var berth := world.get_berth_node(jovian.get_home_berth_id())
	_check(
		berth != null
		and berth.get_occupant() == jovian
		and jovian.global_transform.is_equal_approx(
			world.get_berth_transform(jovian.get_home_berth_id())
		),
		"the walk uses the Jovian at its occupied production freight berth"
	)
	var access := jovian.get_interior_access_marker()
	var boarding_area := jovian.get_node_or_null(^"ShipBoardingArea") as ShipBoardingArea
	_check(
		access != null
		and boarding_area != null
		and boarding_area.get_ship() == jovian
		and access.global_position.distance_to(jovian.get_boarding_position()) > 10.0,
		"cargo-ramp access remains distinct from the exterior pilot-hatch authority"
	)

	game.start_shift()
	await process_frame
	player.teleport_to(Transform3D(
		jovian.global_basis.orthonormalized(),
		access.global_position + jovian.global_basis.y.normalized() * 0.01
	))
	for _index in 10:
		await physics_frame
	var start_local := jovian.to_local(player.global_position)
	_check(
		start_local.distance_to(access.position) < 0.03 and player.is_on_floor(),
		"the real player begins grounded at the exterior ramp marker"
	)

	var grounded_frames := 0
	var walked_frames := 0
	var checkpoints: Array[Vector3] = [start_local]
	# Ramp, aperture/cargo deck, aisle centring, passenger cabin, cockpit approach,
	# then one deliberate push against the visible pilot chair.
	var route := [
		[&"move_right", 50],
		[&"move_right", 72],
		[&"move_left", 22],
		[&"move_forward", 90],
		[&"move_left", 24],
	]
	for leg in route:
		Input.action_press(leg[0])
		for _index in int(leg[1]):
			await physics_frame
			walked_frames += 1
			if player.is_on_floor():
				grounded_frames += 1
		Input.action_release(leg[0])
		for _index in 3:
			await physics_frame
		checkpoints.append(jovian.to_local(player.global_position))

	var anchor := jovian.get_engineer_seat_anchor()
	_check(anchor != null and player.is_on_floor(), "ordinary full-capsule walk reaches engineer aisle")
	print("JOVIAN_ENGINEER_ROUTE: checkpoints=", checkpoints, " anchor=", jovian.to_local(anchor.global_position))
	await _look_toward(player, anchor.global_position + Vector3.UP * 1.2)
	await _press_interact()
	for tick in 70:
		await physics_frame
		await process_frame
	var status := game.get_solo_crew_seat_status()
	_check(bool(status.get("seated", false)) and player.is_seated_at(anchor)
		and (status.get("assignment", {}) as Dictionary).get("role") == &"engineer",
		"ordinary Interact claims actual Jovian engineer chair and existing role")
	print("JOVIAN_ENGINEER_DISCOVERY: candidate=", game.station_interaction_candidate, " pose=", jovian.to_local(player.global_position), " status=", status)
	if bool(status.get("seated", false)):
		var source := jovian.get_local_input_source()
		var profile := game.runtime_settings.get_input_binding_profile()
		_check(profile.set_bindings(&"fire", [{"device": &"keyboard", "type": &"key", "physical_keycode": KEY_F13}])
			and profile.set_bindings(&"camera_distance_out", [{"device": &"keyboard", "type": &"key", "physical_keycode": KEY_F14}])
			and game.runtime_settings.set_input_binding_profile(profile), "ordinary settings remap repair and component-selection controls")
		_check(bool((game.call("_persist_runtime_settings") as Dictionary).accepted), "existing Main settings owner persists remap without replacing cargo")
		source.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
		await _settle(3)
		var model := jovian.get_component_damage()
		var component: Dictionary = model.get_component_states()[1]
		var target_id := StringName(component.id)
		jovian.apply_damage(jovian.maximum_hull * 0.15, jovian.to_global(component.local_position))
		jovian.apply_damage(jovian.maximum_hull * 0.15, jovian.to_global((model.get_component_states()[4] as Dictionary).local_position))
		await _settle(2)
		var state := jovian.get_engineer_gameplay_state()
		var selected := StringName((state.selection as Dictionary).get("component_id", &""))
		_check(not selected.is_empty() and model.get_component_integrity(selected) < 1.0, "actual damaged ship component becomes engineer target under normal berth ticks")
		await _key(KEY_F14, true)
		var held_target: Variant = (jovian.get_engineer_gameplay_state().selection as Dictionary).get("component_id")
		await _settle(4)
		_check((jovian.get_engineer_gameplay_state().selection as Dictionary).get("component_id") == held_target, "held selector emits one edge without per-tick cycling")
		await _key(KEY_F14, false)
		var cycled := StringName((jovian.get_engineer_gameplay_state().selection as Dictionary).get("component_id", &""))
		_check(cycled != selected, "remapped ordinary selection advances exactly one damaged component")
		var wheel := InputEventMouseButton.new()
		wheel.button_index = MOUSE_BUTTON_WHEEL_UP
		wheel.pressed = true
		Input.parse_input_event(wheel)
		await _settle(2)
		wheel.pressed = false
		Input.parse_input_event(wheel)
		await _settle(2)
		_check((jovian.get_engineer_gameplay_state().selection as Dictionary).get("component_id") == selected, "one ordinary wheel click returns one component without duplicate step replay")
		source.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
		await _key(KEY_F13, true)
		_check(not bool(jovian.get_engineer_repair_state().active) and int(jovian.get_engineer_repair_state().resource_units) == 6, "unfocused remapped FIRE cannot repair or spend kits")
		await _key(KEY_F13, false)
		source.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
		await _settle(3)
		# Selection/focus exercise permits ordinary passive healing. A fresh
		# real localized hull hit creates the positive timed-work boundary now.
		for target: Dictionary in model.get_component_states():
			if target.id == selected:
				jovian.apply_damage(jovian.maximum_hull * 0.35, jovian.to_global(target.local_position))
				break
		var before := model.get_component_integrity(selected)
		await _key(KEY_F13, true)
		await _settle(2)
		var repair := jovian.get_engineer_repair_state()
		_check(bool(repair.active) and int(repair.resource_units) == 6 and float(repair.progress) < 1.0,
			"transformed ordinary FIRE starts timed repair without early kit spending")
		await _key(KEY_F13, false)
		await _settle(30)
		repair = jovian.get_engineer_repair_state()
		_check(repair.get("reason") == &"repair_committed" and int(repair.resource_units) == 5
			and model.get_component_integrity(selected) > before,
			"normal Main ticks commit real component improvement and exactly one finite kit")
		print("JOVIAN_ENGINEER_REPAIR: target=", selected, " target_fixture=", target_id, " before=", before, " after=", model.get_component_integrity(selected), " repair=", repair, " HUD=", game.hud.get("_objective_source_text"))
		_check(String(game.hud.get("_objective_source_text")).contains("Select component")
			and String(game.hud.get("_objective_source_text")).contains("KITS 5/6"), "live HUD names component selection, kit budget and repair controls")
		await _wait_until(func() -> bool: return bool(jovian.get_engineer_repair_state().cooldown_ready), 2.0)
		await _wait_until(func() -> bool: return model.get_component_integrity(&"core_systems") >= 1.0 and model.get_component_integrity(&"engine_bay") >= 1.0, 2.0)
		jovian.apply_damage(jovian.maximum_hull * 0.02, jovian.to_global((model.get_component_states()[3] as Dictionary).local_position))
		jovian.apply_damage(jovian.maximum_hull * 0.15, jovian.to_global((model.get_component_states()[4] as Dictionary).local_position))
		_send_key(KEY_F14, true)
		_send_key(KEY_F13, true)
		await physics_frame
		await physics_frame
		_send_key(KEY_F14, false)
		_send_key(KEY_F13, false)
		var active_component: Variant = (jovian.get_engineer_gameplay_state().selection as Dictionary).get("component_id")
		await _settle(32)
		_check(active_component == &"core_systems" and jovian.get_engineer_repair_state().reason == &"berth_repair_completed"
			and int(jovian.get_engineer_repair_state().resource_units) == 5,
			"real passive berth ticks may finish light current target without auto-selection interrupt or kit spending")
		print("JOVIAN_PASSIVE_REPAIR: component=", active_component, " repair=", jovian.get_engineer_repair_state(), " selection=", jovian.get_engineer_gameplay_state().selection)
		var old_owner := jovian.get_crew_role_authority()
		await _press_interact()
		await _settle(55)
		_check(not player.is_seated() and player.is_on_floor() and player.is_control_enabled()
			and old_owner.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID).is_empty()
			and not player.has_meta(HeroShip.SOLO_CREW_ROLE_OCCUPANT_META), "ordinary stand leaves supported awake player and retires only engineer claim")
		await _walk_toward(player, jovian, Vector3(0.0, 0.60, -5.25))
		await _walk_toward(player, jovian, Vector3(0.0, 0.60, -6.70))
		await _look_toward(player, jovian.get_pilot_seat_anchor().global_position + Vector3.UP * 1.2)
		await _press_interact()
		await _settle(70)
		_check(player.is_seated_at(jovian.get_pilot_seat_anchor()) and jovian.is_piloted()
			and not bool(game.get_solo_crew_seat_status().get("seated", false)), "normal cabin walk and Interact return to legitimate pilot helm")
		# A normal pilot input takes the same craft away from its berth; its
		# real floor, not a staged interior pose, supports the second admission.
		source.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
		await _settle(3)
		var origin := jovian.global_position
		Input.action_press(&"move_forward")
		await _wait_until(func() -> bool: return jovian.global_position.distance_to(origin) > 110.0, 6.0)
		Input.action_release(&"move_forward")
		Input.action_press(&"brake")
		await _wait_until(func() -> bool: return jovian.velocity.length() < 20.0, 4.0)
		Input.action_release(&"brake")
		var idle_ready := await _wait_until(func() -> bool: return jovian.get_telemetry().engine_state == HeroShip.ENGINE_OFFLINE, 3.0)
		print("JOVIAN_LEAVE_BEFORE: idle_ready=", idle_ready, " engine=", jovian.get_telemetry().engine_state,
			" phase=", game.phase, " piloted=", jovian.is_piloted(), " seated=", player.is_seated(), " control=", player.is_control_enabled())
		await _press_interact()
		var cabin_ready := func() -> bool:
			return game.phase == GameFlow.Phase.IN_FLIGHT_CABIN and not jovian.is_piloted() \
				and not player.is_seated() and player.is_control_enabled() and player.is_on_floor()
		var leave_ready := await _wait_until(cabin_ready, 3.0)
		print("JOVIAN_LEAVE_AFTER: leave_ready=", leave_ready, " local=", jovian.to_local(player.global_position),
			" phase=", game.phase, " piloted=", jovian.is_piloted(), " seated=", player.is_seated(),
			" control=", player.is_control_enabled(), " floor=", player.is_on_floor())
		_check(idle_ready and leave_ready and game.phase == GameFlow.Phase.IN_FLIGHT_CABIN
			and not jovian.is_piloted() and not player.is_seated() and player.is_control_enabled()
			and not bool(jovian.get_telemetry().landed) and player.is_on_floor()
			and jovian.get_moving_interior_component().is_occupant_registered(player), "normal flight and pilot leave preserve full standing body on actual moving cabin floor")
		await _walk_toward(player, jovian, Vector3(-1.35, 0.60, -5.25))
		await _look_toward(player, func() -> Vector3: return anchor.global_position + jovian.global_basis.y * 1.2)
		var moving_chair := game.station_interaction_candidate as ShipCrewSeat
		_check(moving_chair != null and moving_chair.get_ship() == jovian
			and moving_chair.get_seat_anchor() == anchor
			and player.get_nearby_interactables().has(moving_chair)
			and player.is_on_floor() and player.is_control_enabled(),
			"ordinary moving-cabin walk and live chair look discover the actual nearby engineer chair before Interact")
		await _press_interact()
		await _wait_until(func() -> bool: return bool(game.get_solo_crew_seat_status().seated), 3.0)
		print("JOVIAN_MOVING_ADMISSION: local=", jovian.to_local(player.global_position), " velocity=", jovian.velocity, " floor=", player.is_on_floor(), " phase=", game.phase, " control=", player.is_control_enabled(), " candidate=", game.station_interaction_candidate)
		_check(player.is_seated_at(anchor) and not jovian.is_piloted(), "ordinary moving-cabin walk and Interact reacquire actual engineer role")
		await _key(KEY_F13, true)
		await _key(KEY_F13, false)
		_check(not bool(jovian.get_engineer_repair_state().active) and int(jovian.get_engineer_repair_state().resource_units) == 5, "airborne engineer FIRE preserves berth-only policy and finite kit budget")
		var context: Dictionary = store.get_snapshot().get(GameFlow.SOLO_SAFE_RECOVERY_SLOT, {})
		_check(context.get("mode") == "crew" and context.get("craft_id") == String(jovian.get_ship_id()) and context.size() == 4, "actual engineer saves only existing safe crew/craft/home preference")
		var settings_before: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)).get("payload", {}).get("runtime_settings", {})
		_check(not settings_before.is_empty(), "settings preservation baseline is actual nonempty disk namespace")
		game.queue_free()
		await _settle(3)
		var fresh := MAIN_SCENE.instantiate() as GameFlow
		var fresh_store := UserDataStore.new(path)
		_check(fresh.configure_runtime_settings_persistence(fresh_store), "fresh Main reloads same real private file")
		root.add_child(fresh)
		await _settle(3)
		var pending := fresh.get_recovery_available_snapshot()
		_check(not pending.is_empty() and fresh.get_session_recovery_save_summary().contains("awake"), "fresh Main offers awake engineer cabin recovery")
		if not pending.is_empty():
			var resume := (fresh.hud.get("_session_recovery_action_buttons") as Dictionary).get(&"continue") as Button
			_check(resume != null, "ordinary HUD Resume is available")
			if resume != null:
				resume.pressed.emit()
				await _settle(3)
				fresh.start_shift()
				await _settle(12)
			var craft := fresh.get_node("JovianLightFreighter") as JovianLightFreighter
			_check(fresh.active_ship == craft and fresh.player.is_on_floor() and fresh.player.is_control_enabled()
				and not fresh.player.is_seated() and not craft.is_piloted() and craft.get_crew_role_authority() == null
				and not fresh.player.has_meta(HeroShip.SOLO_CREW_ROLE_OCCUPANT_META), "ordinary real-file Resume returns awake home cabin without engineer or helm replay")
			_check(JSON.parse_string(FileAccess.get_file_as_string(path)).get("payload", {}).get("runtime_settings", {}) == settings_before
				and fresh_store.get_snapshot().get("cargo", {}) == {"sealed_manifest": ["retained freight"]}, "engineer recovery preserves unrelated settings and cargo namespaces")
			await _walk_toward(fresh.player, craft, Vector3(-1.35, 0.60, -5.25))
			await _look_toward(fresh.player, func() -> Vector3: return craft.get_engineer_seat_anchor().global_position + Vector3.UP * 1.2)
			await _press_interact()
			await _wait_until(func() -> bool: return bool(fresh.get_solo_crew_seat_status().seated), 3.0)
			var owner := craft.get_crew_role_authority()
			_check(owner != null and fresh.player.is_seated_at(craft.get_engineer_seat_anchor()), "recovered awake player can ordinarily claim fresh engineer chair")
			if owner != null:
				craft.get_local_input_source().notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
				await _settle(3)
				var fresh_model := craft.get_component_damage()
				craft.apply_damage(craft.maximum_hull * 0.65, craft.to_global((fresh_model.get_component_states()[1] as Dictionary).local_position))
				await _key(KEY_F13, true)
				_check(bool(craft.get_engineer_repair_state().active), "fresh ordinary FIRE begins actual repair before stand interruption")
				await _key(KEY_F13, false)
				await _press_interact()
				await _settle(55)
				_check(not fresh.player.is_seated() and fresh.player.is_on_floor() and fresh.player.is_control_enabled()
					and int(craft.get_engineer_repair_state().resource_units) == 6 and owner.get_snapshot().assignments.is_empty(),
					"ordinary midrepair stand cancels owned work before .4s commit without consuming a kit")
				await _look_toward(fresh.player, func() -> Vector3: return craft.get_engineer_seat_anchor().global_position + Vector3.UP * 1.2)
				await _press_interact()
				await _wait_until(func() -> bool: return bool(fresh.get_solo_crew_seat_status().seated), 3.0)
				owner = craft.get_crew_role_authority()
				if owner != null:
					var assignment := owner.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID)
					var cursor := maxi(int(assignment.claim_sequence), int(owner.get_last_intent(1, GameFlow.SOLO_CREW_AVATAR_ID).get("request_sequence", 0))) + 1
					_check(bool(owner.release(1, 1, GameFlow.SOLO_CREW_AVATAR_ID, craft.ENGINEER_SEAT_ID, cursor, int(assignment.seat_generation)).accepted)
						and craft.detach_crew_role_authority(owner), "exact empty old ledger detaches without replenishing kits")
					var replacement := CrewSeatRoleAuthority.new(1)
					replacement.register_jovian_roster()
					craft.attach_crew_role_authority(replacement)
					var foreign := replacement.claim(1, 2, &"foreign_engineer", craft.ENGINEER_SEAT_ID, &"engineer", 1)
					_check(bool(foreign.accepted), "replacement owner's negative competing engineer claim is genuine")
					await _settle(12)
					await _key(KEY_F13, true)
					await _key(KEY_F13, false)
					_check(not fresh.player.is_seated() and fresh.player.is_on_floor() and fresh.player.is_control_enabled()
						and replacement.get_assignment(2, &"foreign_engineer") == foreign.assignment
						and replacement.get_last_intent(2, &"foreign_engineer").is_empty()
						and not bool(craft.get_engineer_repair_state().active), "retiring local Player cleanup and held FIRE cannot claim or repair through replacement owner")
					replacement.release(1, 2, &"foreign_engineer", craft.ENGINEER_SEAT_ID, 2, 1)
					craft.detach_crew_role_authority(replacement)
					await _look_toward(fresh.player, func() -> Vector3: return craft.get_engineer_seat_anchor().global_position + Vector3.UP * 1.2)
					await _press_interact()
					await _wait_until(func() -> bool: return bool(fresh.get_solo_crew_seat_status().seated), 3.0)
					owner = craft.get_crew_role_authority()
					_check(owner != null and fresh.player.is_seated_at(craft.get_engineer_seat_anchor()), "replacement handback permits fresh ordinary engineer admission")
					if owner != null:
						var probe := UDPServer.new()
						var listened := probe.listen(0, "127.0.0.1")
						var port := probe.get_local_port() if listened == OK else 0
						probe.stop()
						_check(port > 0, "real session handback uses available loopback port")
						if port > 0:
							var hosted := fresh.host_network_session(port)
							await _settle(12)
							_check(bool(hosted.accepted) and not fresh.player.is_seated() and fresh.player.is_on_floor()
								and fresh.player.is_control_enabled() and owner.get_snapshot().assignments.is_empty(), "real host handback releases exact engineer claim to usable awake cabin")
							await _look_toward(fresh.player, func() -> Vector3: return craft.get_engineer_seat_anchor().global_position + Vector3.UP * 1.2)
							await _press_interact()
							var host_chair_ready := await _wait_until(func() -> bool: return fresh.player.is_seated_at(craft.get_engineer_seat_anchor()) and not bool(fresh.get("_transition_busy")), 4.0)
							var network_owner := craft.get_crew_role_authority()
							var network_binding: Object = fresh.get("_network_engineer_binding")
							var host_assignment := network_owner.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID) if network_owner != null else {}
							_check(host_chair_ready and network_owner != null and network_owner != owner
								and network_binding != null and network_binding.get("authority") == network_owner
								and host_assignment.get("role") == &"engineer" and host_assignment.get("seat_id") == craft.ENGINEER_SEAT_ID
								and fresh.player.has_meta(HeroShip.SOLO_CREW_ROLE_OCCUPANT_META) and not craft.is_piloted(), "network-live ordinary Interact claims exact shared host engineer owner without helm ownership")
							await _press_interact()
							_check(await _wait_until(func() -> bool: return not fresh.player.is_seated() and fresh.player.is_control_enabled() and fresh.player.is_on_floor(), 4.0)
								and network_owner != null and network_owner.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID).is_empty()
								and not craft.is_piloted(), "ordinary network engineer stand releases exact claim to supported usable host Player")
							var unsupported_seat: ShipCrewSeat
							for candidate in fresh.find_children("*", "Area3D", true, false):
								if candidate is ShipCrewSeat and candidate.get_ship() is HalyardCrewTransport and candidate.get_role() != &"engineer":
									unsupported_seat = candidate
									break
							# Exercise the guard with real installed furniture; no role
							# assignment is injected into this negative request.
							if unsupported_seat != null:
								fresh.call("_sit_in_solo_crew_seat", unsupported_seat)
							await _settle(8)
							_check(unsupported_seat != null and not fresh.player.is_seated() and fresh.player.is_on_floor()
								and fresh.player.is_control_enabled() and not bool(fresh.get("_transition_busy"))
								and network_owner != null and network_owner.get_snapshot().assignments.is_empty()
								and not fresh.player.has_meta(HeroShip.SOLO_CREW_ROLE_OCCUPANT_META), "network-live unsupported crew role remains refused without a chair or helm claim")
							fresh.shutdown_network_session()
							await _settle(8)
							# Shutdown retains the supported cabin; approach its authored
							# engineer entry from that pose without exterior restaging.
							var shutdown_entry: Transform3D = craft.get_engineer_station_role_contract().entry_transform
							await _walk_toward(fresh.player, craft, craft.to_local(shutdown_entry.origin))
							await _look_toward(fresh.player, func() -> Vector3: return craft.get_engineer_seat_anchor().global_position + Vector3.UP * 1.2)
							var shutdown_chair := fresh.station_interaction_candidate as ShipCrewSeat
							_check(shutdown_chair != null and shutdown_chair.get_ship() == craft
								and shutdown_chair.get_seat_anchor() == craft.get_engineer_seat_anchor()
								and fresh.player.get_nearby_interactables().has(shutdown_chair)
								and fresh.player.is_on_floor() and fresh.player.is_control_enabled(),
								"ordinary cabin walk after session shutdown discovers the actual nearby engineer chair before Interact")
							print("JOVIAN_SESSION_HANDBACK: phase=", fresh.phase, " pose=", craft.to_local(fresh.player.global_position), " floor=", fresh.player.is_on_floor(), " control=", fresh.player.is_control_enabled(), " ledger=", craft.get_crew_role_authority(), " candidate=", fresh.station_interaction_candidate)
							await _press_interact()
							await _wait_until(func() -> bool: return bool(fresh.get_solo_crew_seat_status().seated), 3.0)
							owner = craft.get_crew_role_authority()
							_check(owner != null and fresh.player.is_seated_at(craft.get_engineer_seat_anchor()), "real session shutdown permits ordinary solo engineer re-entry")
					if owner != null:
						craft.queue_free()
						await _settle(15)
						_check(typeof(fresh.active_ship) == TYPE_NIL and not fresh.player.is_seated() and fresh.player.is_control_enabled()
							and fresh.player.is_on_floor() and owner.get_snapshot().assignments.is_empty(), "actual seated craft free restores supported awake Player and exact empty old ledger")
		game = fresh
	game.queue_free()
	await process_frame
	await _settle(3)
	var destroy_game := MAIN_SCENE.instantiate() as GameFlow
	destroy_game.configure_runtime_settings_persistence(UserDataStore.new("user://jovian-engineer-destroy-%d.json" % OS.get_process_id()))
	root.add_child(destroy_game)
	await _settle(3)
	destroy_game.start_shift()
	var destroyed_craft := destroy_game.get_node("JovianLightFreighter") as JovianLightFreighter
	await _walk_from_ramp(destroy_game.player, destroyed_craft)
	await _look_toward(destroy_game.player, destroyed_craft.get_engineer_seat_anchor().global_position + Vector3.UP * 1.2)
	await _press_interact()
	await _wait_until(func() -> bool: return bool(destroy_game.get_solo_crew_seat_status().seated), 3.0)
	var destroyed_owner := destroyed_craft.get_crew_role_authority()
	_check(destroyed_owner != null and destroy_game.player.is_seated_at(destroyed_craft.get_engineer_seat_anchor()), "actual hull-loss case starts from ordinary engineer admission")
	if destroyed_owner != null:
		destroyed_craft.apply_damage(destroyed_craft.maximum_hull + 1.0, destroyed_craft.global_position, Vector3.UP)
		# Retain the lethal boundary before wall-clock berth regeneration can finish.
		var destroyed_after_lethal := destroyed_craft.is_destroyed()
		await _settle(15)
		_check(destroyed_after_lethal and not destroy_game.player.is_seated()
			and destroy_game.player.is_on_floor() and destroy_game.player.is_control_enabled()
			and not destroy_game.player.has_meta(HeroShip.SOLO_CREW_ROLE_OCCUPANT_META)
			and destroyed_owner.get_snapshot().assignments.is_empty(), "actual hull destruction retires engineer claim and leaves supported usable awake Player")
	destroy_game.queue_free()
	await _settle(3)
	_finish()


func _check(condition: bool, description: String) -> void:
	_assertions += 1
	if condition:
		print("PASS: ", description)
	else:
		_failures.append(description)
		push_error("FAIL: " + description)


func _finish() -> void:
	for action in [&"move_right", &"move_left", &"move_forward", &"fire", &"interact", &"brake", &"camera_distance_in", &"camera_distance_out"]:
		Input.action_release(action)
	for code in [KEY_F13, KEY_F14]:
		var released := InputEventKey.new()
		released.physical_keycode = code
		released.pressed = false
		Input.parse_input_event(released)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _failures.is_empty():
		print("JOVIAN_SOLO_ENGINEER_ROUTE_TEST_OK: %d assertions" % _assertions)
		quit(0)
	else:
		print("JOVIAN_SOLO_ENGINEER_ROUTE_TEST_FAILED: ", "; ".join(_failures))
		quit(1)


func _look_toward(actor: PlayerController, target: Variant) -> void:
	for tick in 4:
		# Moving furniture must supply its current world target for each look step.
		var live_target: Vector3 = target.call() if target is Callable else target
		_apply_mouse_look(actor, live_target)
		await physics_frame
		await process_frame


func _apply_mouse_look(actor: PlayerController, target: Vector3) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		actor._unhandled_input(click)
	var desired := actor.global_basis.inverse() * (target - actor.get_camera().global_position).normalized()
	var current := actor.global_basis.inverse() * actor.get_interaction_direction().normalized()
	var yaw_delta := wrapf(atan2(-desired.x, -desired.z) - atan2(-current.x, -current.z), -PI, PI)
	var pitch_delta := asin(clampf(desired.y, -1.0, 1.0)) - asin(clampf(current.y, -1.0, 1.0))
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(-yaw_delta, pitch_delta * (1.0 if actor.invert_mouse_y else -1.0)) / actor.mouse_sensitivity
	actor._unhandled_input(motion)


func _press_interact() -> void:
	Input.action_press(&"interact")
	await _physics_ticks(2)
	Input.action_release(&"interact")
	await _physics_ticks(2)


func _settle(ticks: int) -> void:
	for tick in ticks:
		await physics_frame
		await process_frame


func _walk_toward(actor: PlayerController, craft: HeroShip, target_local: Vector3) -> void:
	var target := craft.to_global(target_local)
	await _look_toward(actor, Vector3(target.x, actor.get_camera().global_position.y, target.z))
	Input.action_press(&"move_forward")
	for tick in 160:
		var flat := craft.to_local(actor.global_position) - target_local
		flat.y = 0.0
		if flat.length() < 0.12:
			break
		target = craft.to_global(target_local)
		_apply_mouse_look(actor, Vector3(target.x, actor.get_camera().global_position.y, target.z))
		await physics_frame
	Input.action_release(&"move_forward")
	await _physics_ticks(4)


func _key(code: Key, pressed: bool) -> void:
	_send_key(code, pressed)
	await _physics_ticks(2)


func _wait_until(predicate: Callable, seconds: float) -> bool:
	for tick in int(ceil(seconds * Engine.physics_ticks_per_second)):
		if predicate.call():
			return true
		await physics_frame
		await process_frame
	return bool(predicate.call())


func _send_key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _walk_from_ramp(actor: PlayerController, craft: JovianLightFreighter) -> void:
	actor.teleport_to(Transform3D(craft.global_basis.orthonormalized(), craft.get_interior_access_marker().global_position + craft.global_basis.y * 0.01))
	await _settle(10)
	await _look_toward(actor, actor.global_position - craft.global_basis.z * 20.0 + craft.global_basis.y * 1.5)
	for leg in [[&"move_right", 50], [&"move_right", 72], [&"move_left", 22], [&"move_forward", 90], [&"move_left", 24]]:
		Input.action_press(leg[0])
		for tick in int(leg[1]):
			await physics_frame
		Input.action_release(leg[0])
		await _settle(3)


func _physics_ticks(ticks: int) -> void:
	for tick in ticks:
		await physics_frame


func _halyard_route() -> void:
	var game := MAIN_SCENE.instantiate() as GameFlow
	game.configure_runtime_settings_persistence(UserDataStore.new("user://halyard-engineer-%d.json" % OS.get_process_id()))
	root.add_child(game)
	await _settle(4)
	game.start_shift()
	await _settle(3)
	var actor := game.player
	var craft := game.get_node("HalyardCrewTransport") as HalyardCrewTransport
	actor.teleport_to(Transform3D(craft.global_basis, craft.get_boarding_position() + Vector3.UP * 0.01))
	await _settle(12)
	craft.set_canopy_open(true, 0.0)
	await _walk_toward(actor, craft, craft.get_interior_deck_marker().position)
	await _walk_toward(actor, craft, craft.to_local(craft.get_engineer_station_role_contract().entry_transform.origin))
	var anchor := craft.get_engineer_seat_anchor()
	await _look_toward(actor, anchor.global_position + Vector3.UP * 1.2)
	_check(actor.is_on_floor() and game.station_interaction_candidate is ShipCrewSeat
		and (game.station_interaction_candidate as ShipCrewSeat).get_seat_anchor() == anchor,
		"ordinary exterior-to-cabin walk discovers grounded Halyard engineer chair")
	await _press_interact()
	var seated := await _wait_until(func(): return actor.is_seated_at(anchor) and not game._transition_busy, 4.0)
	_check(seated and (game.get_solo_crew_seat_status().get("assignment", {}) as Dictionary).get("role") == &"engineer" and not craft.is_piloted(),
		"ordinary Interact takes Halyard engineer role without helm")
	if not seated:
		print("HALYARD_ENGINEER_LOCAL_DEBUG: ", game.get_solo_crew_seat_status(), " pose=", craft.to_local(actor.global_position), " candidate=", game.station_interaction_candidate)
		game.queue_free()
		await _settle(3)
		return
	var source := craft.get_local_input_source()
	var profile := game.runtime_settings.get_input_binding_profile()
	_check(profile.set_bindings(&"fire", [{"device": &"keyboard", "type": &"key", "physical_keycode": KEY_F13}])
		and profile.set_bindings(&"camera_distance_out", [{"device": &"keyboard", "type": &"key", "physical_keycode": KEY_F14}])
		and game.runtime_settings.set_input_binding_profile(profile), "existing settings remap Halyard repair and selector")
	source.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	await _settle(3)
	var model := craft.get_component_damage()
	for index in [1, 4]:
		craft.apply_damage(craft.maximum_hull * 0.15, craft.to_global((model.get_component_states()[index] as Dictionary).local_position))
	await _settle(2)
	var selected := StringName((craft.get_engineer_gameplay_state().selection as Dictionary).get("component_id", &""))
	_check(not selected.is_empty(), "normal Halyard input selects actual damaged component")
	await _key(KEY_F14, true)
	await _key(KEY_F14, false)
	var cycled := StringName((craft.get_engineer_gameplay_state().selection as Dictionary).get("component_id", &""))
	_check(cycled != selected, "remapped ordinary Halyard selector cycles damaged components")
	for target: Dictionary in model.get_component_states():
		if target.id == cycled:
			craft.apply_damage(craft.maximum_hull * 0.35, craft.to_global(target.local_position))
	var before := model.get_component_integrity(cycled)
	await _key(KEY_F13, true)
	_check(bool(craft.get_engineer_repair_state().active) and int(craft.get_engineer_repair_state().resource_units) == 6, "ordinary Halyard FIRE starts timed repair without early kit spending")
	await _key(KEY_F13, false)
	await _settle(35)
	_check(craft.get_engineer_repair_state().reason == &"repair_committed"
		and int(craft.get_engineer_repair_state().resource_units) == 5 and model.get_component_integrity(cycled) > before,
		"normal Halyard ticks repair actual component and spend exactly one finite kit")
	_check(String(game.hud.get("_objective_source_text")).contains("KITS 5/6") and not craft.is_piloted(), "Halyard engineer HUD shows stock without flight control")
	var owner := craft.get_crew_role_authority()
	await _press_interact()
	_check(await _wait_until(func(): return not actor.is_seated() and actor.is_on_floor() and actor.is_control_enabled(), 4.0)
		and owner.get_snapshot().assignments.is_empty() and not actor.has_meta(HalyardCrewTransport.HALYARD_CREW_ROLE_OCCUPANT_META),
		"ordinary Halyard stand releases exact engineer claim and restores supported walking")
	await _look_toward(actor, anchor.global_position + Vector3.UP * 1.2)
	await _press_interact()
	_check(await _wait_until(func(): return actor.is_seated_at(anchor) and not game._transition_busy, 4.0), "ordinary Halyard engineer reseat succeeds")
	owner = craft.get_crew_role_authority()
	var assignment := owner.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID)
	var cursor := maxi(int(assignment.claim_sequence), int(owner.get_last_intent(1, GameFlow.SOLO_CREW_AVATAR_ID).get("request_sequence", 0))) + 1
	_check(owner.release(1, 1, GameFlow.SOLO_CREW_AVATAR_ID, craft.ENGINEER_SEAT_ID, cursor, int(assignment.seat_generation)).accepted
		and craft.detach_crew_role_authority(owner), "existing owner APIs retire exact local engineer for ownership-loss boundary")
	var replacement := CrewSeatRoleAuthority.new(1)
	replacement.register_halyard_roster()
	craft.attach_crew_role_authority(replacement)
	var foreign := replacement.claim(1, 2, &"foreign_engineer", craft.ENGINEER_SEAT_ID, &"engineer", 1)
	_check(foreign.accepted, "replacement Halyard engineer claim is an explicit negative fixture")
	_check(await _wait_until(func(): return not actor.is_seated() and actor.is_on_floor() and actor.is_control_enabled(), 4.0), "old owner loss restores ordinary supported Halyard Player")
	await _key(KEY_F13, true)
	await _key(KEY_F13, false)
	_check(replacement.get_assignment(2, &"foreign_engineer") == foreign.assignment
		and replacement.get_last_intent(2, &"foreign_engineer").is_empty()
		and not bool(craft.get_engineer_repair_state().active), "old local input cannot repair or release replacement engineer")
	replacement.release(1, 2, &"foreign_engineer", craft.ENGINEER_SEAT_ID, 2, 1)
	craft.detach_crew_role_authority(replacement)
	# Return to the legitimate helm through the actual cabin, then leave it in
	# flight. All later chair approaches use ordinary movement on the carried deck.
	await _walk_toward(actor, craft, Vector3(0.0, 0.52, -10.8))
	await _look_toward(actor, craft.get_pilot_seat_anchor().global_position + Vector3.UP * 1.2)
	await _press_interact()
	_check(await _wait_until(func(): return actor.is_seated_at(craft.get_pilot_seat_anchor()) and craft.is_piloted(), 4.0), "ordinary Halyard cabin walk reaches legitimate pilot helm")
	var berth := craft.global_position
	source.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	Input.action_press(&"move_forward")
	_check(await _wait_until(func(): return craft.global_position.distance_to(berth) > 100.0, 10.0), "ordinary throttle moves Halyard off berth")
	Input.action_release(&"move_forward")
	Input.action_press(&"brake")
	await _wait_until(func(): return craft.velocity.length() < 30.0, 4.0)
	Input.action_release(&"brake")
	await _wait_until(func(): return craft.get_telemetry().engine_state == HeroShip.ENGINE_OFFLINE, HeroShip.AUTOMATIC_ENGINE_IDLE_SHUTDOWN_SECONDS + 1.0)
	var event := InputEventAction.new()
	event.action = &"interact"
	event.pressed = true
	game._unhandled_input(event)
	_check(await _wait_until(func(): return not actor.is_seated() and actor.is_on_floor() and actor.is_control_enabled(), 4.0), "ordinary leave-helm restores full capsule on moving Halyard deck")
	await _walk_toward(actor, craft, craft.to_local(craft.get_engineer_station_role_contract().entry_transform.origin))
	await _look_toward(actor, func(): return anchor.global_position + craft.global_basis.y * 1.2)
	await _press_interact()
	_check(await _wait_until(func(): return actor.is_seated_at(anchor) and not game._transition_busy, 4.0) and not craft.is_piloted(), "ordinary moving Halyard walk and Interact claim engineer without helm")
	source.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	await _key(KEY_F13, true)
	await _key(KEY_F13, false)
	_check(not bool(craft.get_engineer_repair_state().active) and int(craft.get_engineer_repair_state().resource_units) == 5
		and not bool(craft.get_engineer_gameplay_state().repair_ready), "airborne Halyard FIRE preserves berth-only policy and finite kit stock")
	game.release_mouse_capture()
	game.queue_free()
	await _settle(3)


# Frozen connector points are the accepted LifeTowPilot.GANTRY_GOALS prefix.
const ORDINARY_FREIGHT_GOALS: Array[Vector3] = [
	Vector3(0, 0, 13.5), Vector3(-35, 0, 13.5), Vector3(-35, 0, 22),
	Vector3(-48, 0, 22), Vector3(-48, 0.38, 24), Vector3(-49, 0.38, 26),
	Vector3(-51.5, 0.38, 26), Vector3(-53, 0.38, 27.5),
	Vector3(-53, 0.38, 33.5), Vector3(-53, 0.38, 40), Vector3(-42, 0.38, 40),
]
var _ordinary_game: GameFlow
var _ordinary_player: PlayerController
var _ordinary_ship: JovianLightFreighter
var _ordinary_berth: ShipBerth
var _ordinary_ids: Dictionary = {}
var _ordinary_parked: Transform3D
var _ordinary_home_token := ""
var _ordinary_exit_requested := false
var _ordinary_waypoints: Array[Dictionary] = []


func _ordinary_check(condition: bool, description: String) -> bool:
	_check(condition, description)
	return condition


func _ordinary_release() -> void:
	for code: Key in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT, KEY_E, KEY_F]:
		_send_key(code, false)
	Input.flush_buffered_events()


func _ordinary_v(value: Vector3) -> Array[float]:
	return [value.x, value.y, value.z]


func _ordinary_support() -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(_ordinary_player.global_position + Vector3.UP * 0.20,
		_ordinary_player.global_position - Vector3.UP * 0.65)
	query.exclude = [_ordinary_player.get_rid()]
	query.collide_with_areas = false
	var hit := _ordinary_player.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return {}
	var collider := hit.get("collider") as Node
	return {"collider_id": collider.get_instance_id() if collider != null else 0,
		"collider_path": str(collider.get_path()) if collider != null else "",
		"position": _ordinary_v(hit.position), "normal": _ordinary_v(hit.normal)}


func _ordinary_identity() -> Dictionary:
	var capsule := _ordinary_player.get_node_or_null(^"PlayerCollision") as CollisionShape3D
	var source := _ordinary_ship.get("_default_local_command_source") as LocalShipInputSource
	return {"pid": OS.get_process_id(), "main_id": _ordinary_game.get_instance_id(),
		"world_id": _ordinary_game.world.get_instance_id(), "player_id": _ordinary_player.get_instance_id(),
		"ship_id": _ordinary_ship.get_instance_id(), "berth_id": _ordinary_berth.get_instance_id(),
		"capsule_id": capsule.get_instance_id(), "shape_id": capsule.shape.get_instance_id(),
		"source_id": source.get_instance_id(), "anchor_id": _ordinary_ship.get_engineer_seat_anchor().get_instance_id()}


func _ordinary_home() -> bool:
	var telemetry := _ordinary_ship.get_telemetry()
	var source := _ordinary_ship.get("_default_local_command_source") as LocalShipInputSource
	return _ordinary_check(_ordinary_game.player == _ordinary_player and _ordinary_identity() == _ordinary_ids
		and _ordinary_ship.global_transform.is_equal_approx(_ordinary_parked)
		and _ordinary_berth.get_occupant() == _ordinary_ship and _ordinary_berth.get_reservation_owner() == _ordinary_ship
		and str(_ordinary_berth.get("_reservation_token")) == _ordinary_home_token and not _ordinary_home_token.is_empty()
		and _ordinary_berth.get("_reserved_ship_id") == _ordinary_ship.get_ship_id()
		and _ordinary_ship.get("_command_source") == source and source.get_input_provider() == null
		and telemetry.engine_state == HeroShip.ENGINE_OFFLINE and bool(telemetry.landed)
		and not _ordinary_ship.is_destroyed() and not _ordinary_ship.is_piloted() and not _ordinary_ship.is_landing_active(),
		"ordinary route keeps exact actors/default sampler and occupied parked OFFLINE Jovian")


func _ordinary_walking() -> bool:
	var capsule := _ordinary_player.get_node(^"PlayerCollision") as CollisionShape3D
	return _ordinary_home() and _ordinary_check(not paused and not _ordinary_player.is_seated()
		and not _ordinary_player.is_sleeping() and _ordinary_player.is_control_enabled()
		and _ordinary_player.is_on_floor() and not capsule.disabled
		and not bool(_ordinary_game.get("_transition_busy")) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED,
		"ordinary walking retains actual floor support and unchanged controllable full capsule")


func _ordinary_goal(name: String, target: Vector3) -> bool:
	var deadline := Time.get_ticks_msec() + 15000
	_ordinary_release()
	while Time.get_ticks_msec() <= deadline:
		if not _ordinary_walking():
			_ordinary_release()
			return false
		var flat := target - _ordinary_player.global_position
		flat.y = 0.0
		var speed := _ordinary_player.velocity.slide(Vector3.UP).length()
		if flat.length() <= 0.30 and absf(target.y - _ordinary_player.global_position.y) < 0.8 and speed <= 0.35:
			_ordinary_release()
			var receipt := {"name": name, "target": _ordinary_v(target), "position": _ordinary_v(_ordinary_player.global_position),
				"ship_local": _ordinary_v(_ordinary_ship.to_local(_ordinary_player.global_position)),
				"frame": Engine.get_physics_frames(), "ticks_msec": Time.get_ticks_msec(),
				"grounded": _ordinary_player.is_on_floor(), "support": _ordinary_support(), "ids": _ordinary_identity()}
			_ordinary_waypoints.append(receipt)
			print("JOVIAN_ORDINARY_WAYPOINT ", JSON.stringify(receipt))
			return true
		_apply_mouse_look(_ordinary_player, Vector3(target.x, _ordinary_player.get_camera().global_position.y, target.z))
		var stopping := speed * speed / (2.0 * _ordinary_player.ground_deceleration) + maxf(speed, _ordinary_player.walk_speed) / 60.0 + 0.10
		_send_key(KEY_W, flat.length() > 0.30 and (speed <= 0.35 or flat.length() > stopping))
		Input.flush_buffered_events()
		await physics_frame
		await process_frame
	_ordinary_release()
	return _ordinary_check(false, "ordinary waypoint " + name + " reaches its authored location within original fifteen seconds")


func _ordinary_interact() -> void:
	_send_key(KEY_E, true)
	await _settle(2)
	_send_key(KEY_E, false)
	await _settle(2)


func _ordinary_route(args: PackedStringArray) -> void:
	var private_root := ""
	var root_count := 0
	var competing := args.has("--halyard-engineer")
	for arg: String in args:
		if arg.begins_with("--jovian-ordinary-private-root="):
			root_count += 1
			private_root = arg.trim_prefix("--jovian-ordinary-private-root=").simplify_path()
		elif arg.begins_with("--jovian-ordinary-") and arg != "--jovian-ordinary-engineer":
			competing = true
	var isolated := private_root.is_absolute_path() and private_root != "/"
	for variable: String in ["XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME"]:
		isolated = isolated and OS.get_environment(variable).simplify_path().begins_with(private_root + "/")
	isolated = isolated and OS.get_user_data_dir().simplify_path().begins_with(private_root + "/")
	print("JOVIAN_ORDINARY_LAUNCH ", JSON.stringify({"pid": OS.get_process_id(), "private_root": private_root,
		"isolated": isolated, "competing": competing, "audio_driver": AudioServer.get_driver_name(),
		"display_driver": DisplayServer.get_name(), "private_x11": OS.get_environment("JOVIAN_ORDINARY_PRIVATE_X11"),
		"user_data_dir": OS.get_user_data_dir(), "store_path": ProjectSettings.globalize_path(RuntimeSettingsStoreAdapter.DEFAULT_STORE_PATH),
		"xdg_data_home": OS.get_environment("XDG_DATA_HOME"), "xdg_config_home": OS.get_environment("XDG_CONFIG_HOME"),
		"xdg_cache_home": OS.get_environment("XDG_CACHE_HOME"), "engine_argv": OS.get_cmdline_args(), "user_argv": args}))
	if not _ordinary_check(args.count("--jovian-ordinary-engineer") == 1 and root_count == 1 and not competing
			and isolated and AudioServer.get_driver_name() == "Dummy" and DisplayServer.get_name() == "X11"
			and OS.get_environment("JOVIAN_ORDINARY_PRIVATE_X11") == "1", "ordinary route owns explicit private X11/Dummy and isolated actual user data"):
		return
	var disk := UserDataStore.new(RuntimeSettingsStoreAdapter.DEFAULT_STORE_PATH)
	if not _ordinary_check(bool(disk.load().accepted) and disk.get_generation() == 0 and disk.get_snapshot().is_empty()
			and not FileAccess.file_exists(RuntimeSettings.DEFAULT_CONFIG_PATH), "ordinary route requires fresh real production disk without seeded settings"):
		return
	root.content_scale_size = Vector2i(1280, 720)
	_ordinary_game = MAIN_SCENE.instantiate() as GameFlow
	root.add_child(_ordinary_game)
	await process_frame
	await physics_frame
	await process_frame
	_ordinary_player = _ordinary_game.player
	_ordinary_ship = _ordinary_game.get_node(^"JovianLightFreighter") as JovianLightFreighter
	_ordinary_berth = _ordinary_game.world.get_berth_node(_ordinary_ship.get_home_berth_id()) as ShipBerth
	_ordinary_parked = _ordinary_ship.global_transform
	_ordinary_home_token = str(_ordinary_berth.get("_reservation_token"))
	_ordinary_ids = _ordinary_identity()
	if not _ordinary_check(_ordinary_parked.is_equal_approx(_ordinary_berth.get_dock_transform()), "ordinary Jovian starts at exact authored berth transform"):
		return
	var persistence := _ordinary_game.get_runtime_settings_persistence_report()
	if not _ordinary_check(not bool(persistence.injected_authority) and int(persistence.load_attempt_count) == 1
			and bool(persistence.load_status.accepted) and bool(persistence.load_before_first_apply), "normal Main owns its original real production persistence authority"):
		return
	var hud := _ordinary_game.hud
	var begin := hud.find_child("IntroBeginShiftButton", true, false) as Button
	if not _ordinary_check(begin != null and begin.is_visible_in_tree() and not begin.disabled,
			"ordinary authored title exposes real enabled Begin Shift"):
		return
	begin.pressed.emit()
	if not _ordinary_check(await _wait_until(func() -> bool: return _ordinary_game.phase == GameFlow.Phase.APPROACH_SHIP and _ordinary_player.is_on_floor(), 5.0),
			"normal HUD Begin Shift reaches supported authored PlayerSpawn") or not _ordinary_walking():
		return
	if not _ordinary_check(_ordinary_player.global_position.distance_to(Vector3(-8.5, 0.18, 11)) < 1.0,
			"ordinary route begins at unchanged authored spawn"):
		return
	print("JOVIAN_ORDINARY_BEGIN ", JSON.stringify({"ids": _ordinary_ids,
		"position": _ordinary_v(_ordinary_player.global_position), "support": _ordinary_support(),
		"frame": Engine.get_physics_frames(), "ticks_msec": Time.get_ticks_msec()}))
	var access := _ordinary_ship.get_interior_access_marker()
	var deck := _ordinary_ship.get_interior_deck_marker()
	var entry: Transform3D = _ordinary_ship.get_engineer_station_role_contract().entry_transform
	if not _ordinary_check(access.position.is_equal_approx(Vector3(-10.05, -1.08, 3.2))
			and deck.position.is_equal_approx(Vector3(-5.05, 0.64, 3.2))
			and _ordinary_ship.to_local(entry.origin).is_equal_approx(Vector3(-1.35, 0.60, -5.25))
			and access.global_position.distance_to(_ordinary_ship.get_boarding_position()) > 10.0,
			"frozen cargo-ramp/deck/engineer geometry stays distinct from pilot hatch"):
		return
	for index in ORDINARY_FREIGHT_GOALS.size():
		if not await _ordinary_goal("outbound_freight_%02d" % index, ORDINARY_FREIGHT_GOALS[index]):
			return
	# The accepted connector ends outside the hull at world x=-42. Approach the
	# deployed PORT cargo toe at its actual authored z; never the pilot hatch.
	var exterior := Vector3(-42.0, 0.38, access.global_position.z)
	var cabin: Array[Vector3] = [access.global_position, deck.global_position,
		_ordinary_ship.to_global(Vector3(0, 0.60, 3.2)), _ordinary_ship.to_global(Vector3(0, 0.60, -5.25)), entry.origin]
	print("JOVIAN_ORDINARY_PLAN ", JSON.stringify({"ids": _ordinary_ids, "exterior": _ordinary_v(exterior),
		"access": _ordinary_v(access.global_position), "deck": _ordinary_v(deck.global_position), "entry": _ordinary_v(entry.origin),
		"damage_fixture": "one apply_damage(maximum_hull*0.65, component[1].local_position)",
		"goal_cap_seconds": 15, "horizontal_tolerance_m": 0.30, "vertical_tolerance_m": 0.8}))
	if not await _ordinary_goal("outbound_cargo_exterior", exterior):
		return
	for index in cabin.size():
		if not await _ordinary_goal("outbound_cabin_%02d" % index, cabin[index]):
			return
	var anchor := _ordinary_ship.get_engineer_seat_anchor()
	await _look_toward(_ordinary_player, anchor.global_position + Vector3.UP * 1.2)
	var chair := _ordinary_game.station_interaction_candidate as ShipCrewSeat
	if not _ordinary_check(chair != null and chair.get_ship() == _ordinary_ship and chair.get_seat_anchor() == anchor
			and chair.get_role() == &"engineer" and _ordinary_player.get_nearby_interactables().has(chair), "ordinary physical aisle and look discover exact engineer chair"):
		return
	await _ordinary_interact()
	if not _ordinary_check(await _wait_until(func() -> bool: return _ordinary_player.is_seated_at(anchor) and not bool(_ordinary_game.get("_transition_busy")), 4.0),
			"raw E claims authored engineer role without pilot handoff") or not _ordinary_home():
		return
	var owner := _ordinary_ship.get_crew_role_authority()
	var assignment := owner.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID)
	if not _ordinary_check(assignment.get("role") == &"engineer" and int(_ordinary_ship.get_engineer_repair_state().resource_units) == 6,
			"actual engineer role owns original six conserved repair kits"):
		return
	print("JOVIAN_ORDINARY_CLAIM ", JSON.stringify({"ids": _ordinary_identity(), "owner_id": owner.get_instance_id(),
		"assignment": assignment, "seated_at_anchor": _ordinary_player.is_seated_at(anchor),
		"status": _ordinary_game.get_solo_crew_seat_status(), "repair": _ordinary_ship.get_engineer_repair_state(),
		"frame": Engine.get_physics_frames(), "ticks_msec": Time.get_ticks_msec()}))
	var source := _ordinary_ship.get_local_input_source()
	source.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	await _settle(3)
	var model := _ordinary_ship.get_component_damage()
	var component: Dictionary = model.get_component_states()[1]
	var target := StringName(component.id)
	var damage_msec := Time.get_ticks_msec()
	var damage_frame := Engine.get_physics_frames()
	_ordinary_ship.apply_damage(_ordinary_ship.maximum_hull * 0.65, _ordinary_ship.to_global(component.local_position))
	if not _ordinary_check(target == &"port_wing" and model.get_component_state(target) == ShipComponentDamage.ComponentState.FAILED,
			"single disclosed existing localized 65-percent hull fixture produces failed authored port component"):
		return
	await _settle(2)
	for cycle in 5:
		if StringName((_ordinary_ship.get_engineer_gameplay_state().selection as Dictionary).get("component_id", &"")) == target:
			break
		var wheel := InputEventMouseButton.new()
		wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
		wheel.pressed = true
		Input.parse_input_event(wheel)
		await _settle(2)
		wheel.pressed = false
		Input.parse_input_event(wheel)
		await _settle(2)
	var before := model.get_component_integrity(target)
	if not _ordinary_check(StringName((_ordinary_ship.get_engineer_gameplay_state().selection as Dictionary).get("component_id", &"")) == target
			and before < 0.70, "ordinary wheel selects failed-fixture target before passive berth repair can finish it"):
		return
	var repair_begin_msec := Time.get_ticks_msec()
	var repair_begin_frame := Engine.get_physics_frames()
	_send_key(KEY_F, true)
	await _settle(2)
	var active := _ordinary_ship.get_engineer_repair_state()
	var active_frame := Engine.get_physics_frames()
	var active_msec := Time.get_ticks_msec()
	_send_key(KEY_F, false)
	if not _ordinary_check(bool(active.active) and int(active.resource_units) == 6 and float(active.progress) < 1.0,
			"raw F starts real timed repair without early resource spending"):
		return
	var repair_deadline := repair_begin_msec + 2000
	while _ordinary_ship.get_engineer_repair_state().reason != &"repair_committed" and Time.get_ticks_msec() <= repair_deadline:
		await physics_frame
		await process_frame
		if not _ordinary_home() or not _ordinary_check(_ordinary_player.is_seated_at(anchor)
				and owner.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID) == assignment, "same exact seated engineer claim owns elapsed repair"):
			return
	var commit_msec := Time.get_ticks_msec()
	var commit_frame := Engine.get_physics_frames()
	# Freeze the immediate core outcome before allowing the parent HUD another
	# scheduled update. A later presentation sample cannot repair a failed core.
	var repair := _ordinary_ship.get_engineer_repair_state().duplicate(true)
	var receipt: Dictionary = (repair.get("receipt", {}) as Dictionary).duplicate(true)
	repair.make_read_only()
	receipt.make_read_only()
	var after := model.get_component_integrity(target)
	var immediate_hud := String(hud.get("_objective_source_text"))
	var core_predicates := {"reason_committed": repair.get("reason") == &"repair_committed",
		"within_original_deadline": commit_msec <= repair_deadline,
		"resource_units_five": int(repair.get("resource_units", -1)) == 5,
		"receipt_units_five": int(receipt.get("resource_units", -1)) == 5,
		"receipt_accepted": bool(receipt.get("accepted", false)),
		"receipt_target": receipt.get("component_id") == target, "integrity_improved": after > before}
	core_predicates.make_read_only()
	print("JOVIAN_ORDINARY_REPAIR ", JSON.stringify({"pid": OS.get_process_id(), "fixture_fraction": 0.65,
		"component_id": str(target), "before": before, "after": after,
		"damage_frame": damage_frame, "damage_msec": damage_msec,
		"repair_begin_frame": repair_begin_frame, "repair_begin_msec": repair_begin_msec,
		"active_frame": active_frame, "active_msec": active_msec, "commit_frame": commit_frame, "commit_msec": commit_msec,
		"repair_elapsed_msec": commit_msec - repair_begin_msec, "repair_elapsed_frames": commit_frame - repair_begin_frame,
		"active": active, "committed": repair, "receipt": receipt, "core_predicates": core_predicates,
		"immediate_hud": immediate_hud, "immediate_hud_kits_five": immediate_hud.contains("KITS 5/6"),
		"owner_id": owner.get_instance_id(), "assignment": assignment}))
	var core_ok := true
	for predicate: bool in core_predicates.values():
		core_ok = core_ok and predicate
	if not _ordinary_check(core_ok, "immediate committed repair has correct reason, deadline, receipt, improved integrity and exactly one kit spent"):
		return
	# GameFlow updates its HUD before child Jovian physics commits. Allow exactly
	# one completed scheduled tick for presentation; never poll core truth again.
	await physics_frame
	await process_frame
	if not _ordinary_home() or not _ordinary_check(_ordinary_player.is_seated_at(anchor)
			and owner == _ordinary_ship.get_crew_role_authority()
			and owner.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID) == assignment
			and int(_ordinary_ship.get_engineer_repair_state().resource_units) == 5
			and not Input.is_action_pressed(&"fire") and not Input.is_action_pressed(&"interact"),
			"single HUD freshness barrier retains same physical claim, home and five kits without another action"):
		return
	var refreshed_hud := String(hud.get("_objective_source_text"))
	var hud_msec := Time.get_ticks_msec()
	print("JOVIAN_ORDINARY_REPAIR_HUD ", JSON.stringify({"pid": OS.get_process_id(),
		"frame": Engine.get_physics_frames(), "ticks_msec": hud_msec, "commit_frame": commit_frame,
		"hud": refreshed_hud, "kits_five": refreshed_hud.contains("KITS 5/6"),
		"within_original_deadline": hud_msec <= repair_deadline}))
	if not _ordinary_check(refreshed_hud.contains("KITS 5/6") and hud_msec <= repair_deadline,
			"actual HUD reflects five kits after one completed tick within original two-second repair deadline"):
		return
	await _ordinary_interact()
	if not _ordinary_check(await _wait_until(func() -> bool: return not _ordinary_player.is_seated() and _ordinary_player.is_on_floor() and _ordinary_player.is_control_enabled(), 4.0),
			"raw E stands on original supported cabin floor") or not _ordinary_walking():
		return
	if not _ordinary_check(owner == _ordinary_ship.get_crew_role_authority()
			and owner.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID).is_empty()
			and not _ordinary_player.has_meta(HeroShip.SOLO_CREW_ROLE_OCCUPANT_META)
			and int(_ordinary_ship.get_engineer_repair_state().resource_units) == 5,
			"ordinary stand retires exact engineer claim and retains five kits"):
		return
	for index in range(cabin.size() - 1, -1, -1):
		if not await _ordinary_goal("return_cabin_%02d" % index, cabin[index]):
			return
	if not await _ordinary_goal("return_cargo_exterior", exterior):
		return
	for index in range(ORDINARY_FREIGHT_GOALS.size() - 1, -1, -1):
		if not await _ordinary_goal("return_freight_%02d" % index, ORDINARY_FREIGHT_GOALS[index]):
			return
	if not _ordinary_walking() or not _ordinary_check(_ordinary_player.global_position.distance_to(Vector3(0, 0, 13.5)) < 0.8
			and owner.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID).is_empty()
			and int(_ordinary_ship.get_engineer_repair_state().resource_units) == 5, "complete reverse physical route returns same supported Player to hub with retired claim and five kits"):
		return
	print("JOVIAN_ORDINARY_RETURN ", JSON.stringify({"ids": _ordinary_identity(),
		"position": _ordinary_v(_ordinary_player.global_position), "support": _ordinary_support(),
		"frame": Engine.get_physics_frames(), "ticks_msec": Time.get_ticks_msec(),
		"retired_assignment": owner.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID),
		"resource_units": _ordinary_ship.get_engineer_repair_state().resource_units}))
	_ordinary_release()
	hud.set_paused(true)
	var exit_button := hud.find_child("ExitButton", true, false) as Button
	if not _ordinary_check(exit_button != null and exit_button.is_visible_in_tree() and not exit_button.disabled,
			"ordinary hub return exposes actual enabled HUD Exit"):
		return
	exit_button.grab_focus()
	if not _ordinary_check(exit_button.has_focus(), "actual HUD Exit owns focus before normal shutdown"):
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	print("JOVIAN_ORDINARY_ENGINEER_OK pid=%d assertions=%d waypoints=%d resource_units=5 physical_devices=NOT_RUN flight=NOT_RUN combat=NOT_RUN multiplayer=NOT_RUN" % [OS.get_process_id(), _assertions, _ordinary_waypoints.size()])
	_ordinary_exit_requested = true
	exit_button.pressed.emit()
