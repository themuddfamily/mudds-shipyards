extends SceneTree

## One initial exterior approach teleport is the only placement fixture. The
## hatch, supported cabin walk, chair, remapped FIRE, stand and reseat all use
## production Main/Player and synthetic raw input. No readiness API is staged.
## Headless/Dummy only; native hardware and remote-role qualification are separate.
const MAIN_SCENE := preload("res://scenes/main.tscn")
const Store := preload("res://scripts/persistence/user_data_store.gd")
const PersistenceFixture := preload("res://tests/game_flow_runtime_input_rebind_persistence_test.gd")
const WALK_ACTIONS := [&"move_forward", &"move_back", &"move_left", &"move_right"]

var _game: GameFlow
var _player: PlayerController
var _craft: HalyardCrewTransport
var _assertions := 0
var _failures: Array[String] = []
var _original_bindings: Dictionary = {}
var _filesystem: UserDataFilesystem


func _init() -> void:
	call_deferred(&"_run")


func _run() -> void:
	for action: StringName in InputMap.get_actions():
		_original_bindings[action] = InputMap.action_get_events(action)
	await _exercise()
	await _finish()


func _exercise() -> void:
	_filesystem = PersistenceFixture.FakeFilesystem.new()
	var store := Store.new("memory://halyard-local-input.json", _filesystem)
	_game = MAIN_SCENE.instantiate() as GameFlow
	if not _check(_game.configure_runtime_settings_persistence(store, "memory://halyard-local-input-legacy.cfg"),
			"Main accepts the private in-memory UserDataStore before startup"):
		return
	root.add_child(_game)
	await _ticks(3)
	_player = _game.get_node(^"Player") as PlayerController
	_craft = _game.get_node(^"HalyardCrewTransport") as HalyardCrewTransport
	if not _check(_player != null and _craft != null and _game.get("_runtime_settings_user_data_store") == store,
			"real Main, Player, Halyard and private store are composed"):
		return
	var body_id := _player.get_instance_id()
	var source := _craft.get_local_input_source()
	var provider := source.get_input_provider()
	var selected := _craft.get_command_source()
	var enabled := source.is_enabled_owner()
	var hud := _game.hud
	(hud.get("_intro_start_button") as Button).pressed.emit()
	if not _check(await _until(func(): return _game.phase == GameFlow.Phase.APPROACH_SHIP, 8.0), "ordinary Begin Shift starts the production session"):
		return

	# Use the visible production Settings capture transaction and raw F13.
	hud.set_paused(true)
	hud.call(&"_show_settings_page")
	await process_frame
	var fire_button := (hud.get("_binding_buttons") as Dictionary).get(&"fire") as Button
	if not _check(fire_button != null and fire_button.is_visible_in_tree(), "the Fire remapping row is visible in Settings"):
		return
	fire_button.grab_focus()
	await process_frame
	if not _check(hud.begin_input_binding_capture(&"fire"), "ordinary Fire capture starts"):
		return
	_key(KEY_F13, true)
	await process_frame
	_key(KEY_F13, false)
	await process_frame
	if not _check(fire_button.text.contains("F13") and str(hud.call(&"_action_bindings_text", &"fire")) == "F13"
			and source.get_input_binding_profile().get_bindings(&"fire") == _game.runtime_settings.get_input_binding_profile().get_bindings(&"fire"),
			"captured F13 reaches visible Settings, runtime settings and the retained local producer"):
		return
	hud.set_paused(false)
	root.gui_release_focus()
	await _ticks(4)

	# Disclosed sole placement fixture, outside the still-closed physical hatch.
	_player.teleport_to(Transform3D(_craft.global_basis.orthonormalized(),
		_craft.to_global(Vector3(-3.10, 0.0, HalyardCrewTransport.AIRSTAIR_Z))))
	await _ticks(15)
	var hatch := _craft.get_node(^"WalkableInterior/CabinHatchInteraction") as ShipCabinHatch
	await _look(hatch.global_position)
	if not _check(_player.is_on_floor() and not _craft.is_canopy_open()
			and _game.station_interaction_candidate == hatch, "grounded exterior Player discovers the closed physical hatch"):
		return
	await _press_key(KEY_E)
	if not _check(await _until(func(): return _craft.is_canopy_open(), 5.0), "ordinary E opens the physical hatch"):
		return
	for target: Vector3 in [Vector3(-1.35, 0.52, HalyardCrewTransport.AIRSTAIR_Z),
			Vector3(0.0, 0.52, HalyardCrewTransport.AIRSTAIR_Z),
			_craft.to_local((_craft.get_passenger_station_role_contract().entry_transform as Transform3D).origin)]:
		if not await _walk_to(target):
			return
	var anchor := _craft.get_loadmaster_station_anchor()
	await _look(anchor.global_position + Vector3.UP * 1.2)
	if not _check(_game.station_interaction_candidate is ShipCrewSeat
			and (_game.station_interaction_candidate as ShipCrewSeat).get_seat_anchor() == anchor,
			"normal cabin approach discovers the actual crew_port_00 chair"):
		return
	await _press_key(KEY_E)
	if not _check(await _until(func(): return _seated_at(anchor), 8.0), "ordinary E seats the same Player at the Loadmaster chair"):
		return
	var authority := _craft.get_crew_role_authority()
	var claim := authority.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID)
	if not _check(claim.get("seat_id") == &"crew_port_00" and claim.get("role") == &"passenger"
			and _craft.get_moving_interior_component().is_occupant_registered(_player)
			and _player.get_instance_id() == body_id, "physical passenger claim belongs to the same registered body"):
		return
	var cargo_before := _game.cargo_transfer_authority.to_dictionary()
	var rewards_before := _reward_record()
	var helm_before := _helm_snapshot()
	if not _check(not (cargo_before.get("manifests", []) as Array).is_empty(), "cargo preservation uses real registered stock manifests"):
		return

	# Former keyboard/mouse bindings must not act after the actual remap.
	await _press_key(KEY_F)
	_mouse_button(true)
	await _ticks(3)
	_mouse_button(false)
	await _ticks(3)
	if not _check(_receipt().is_empty(), "former F and left mouse cannot ready the remapped station"):
		return
	_key(KEY_F13, true)
	var ready_after_fire := await _until(func(): return bool(_receipt().get("ready", false)), 3.0)
	# First absent production behavior on the unmodified base. Stop here on RED;
	# no new helper or constant is referenced, so that source compiles unchanged.
	if not _check(ready_after_fire, "NORMAL_FIRE_STATION_READINESS: raw remapped FIRE readies the physically claimed Halyard station"):
		return
	var receipt := _receipt()
	if not _check(receipt.get("manifest_id") == &"halyard_new_design_crew_port_00"
			and receipt.get("route_id") == &"crew_cabin_port_row_00"
			and receipt.get("avatar_id") == GameFlow.SOLO_CREW_AVATAR_ID
			and receipt.get("occupant_peer_id") == 1 and receipt.get("seat_id") == &"crew_port_00"
			and receipt.get("seat_generation") == claim.get("seat_generation")
			and receipt.get("manifest_generation") == _craft.get_loadmaster_manifest_snapshot().get("manifest_generation")
			and int(receipt.get("request_sequence", 0)) > int(claim.get("claim_sequence", 0)),
			"normal FIRE publishes the bound IDs and exact current authority receipt"):
		return
	var objective := str((hud.get("_objective_label") as Label).text)
	if not _check(objective.contains("Loadmaster") and objective.contains("STATION READY") and objective.contains("F13")
			and _craft.get_loadmaster_station_display_readout().contains("[READY]")
			and _craft.get_loadmaster_station_display_readout().contains("crew_cabin_port_row_00"),
			"requester HUD and physical sign truthfully show station readiness and remapped FIRE"):
		return
	if not _check(_game.get("_solo_gunner_source") == source and _game.get("_solo_gunner_source_owner") == authority
			and _craft.get_command_source() == selected and source.get_input_provider() == provider
			and source.is_enabled_owner() == enabled, "readiness samples the retained local source without replacing its owner/provider or helm source"):
		return
	var last_intent := authority.get_last_intent(1, GameFlow.SOLO_CREW_AVATAR_ID)
	await _ticks(20)
	_key(KEY_F13, false)
	await _ticks(3)
	await _press_key(KEY_F13)
	if not _check(_receipt() == receipt and authority.get_last_intent(1, GameFlow.SOLO_CREW_AVATAR_ID) == last_intent,
			"held and repeated FIRE cannot republish the current ready receipt"):
		return
	if not _check(_invariants(cargo_before, rewards_before, helm_before), "readiness leaves actual cargo, reward records and helm ownership unchanged"):
		return

	# Stand while FIRE is held, release on the supported cabin floor, and reseat.
	_key(KEY_F13, true)
	await _ticks(2)
	await _press_key(KEY_E)
	if not _check(await _until(func(): return not _player.is_seated() and not bool(_game.get("_transition_busy")) and _player.is_on_floor(), 8.0),
			"ordinary E stands onto the supported cabin floor"):
		return
	if not _check(_receipt().is_empty() and authority.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID).is_empty()
			and _game.get("_solo_gunner_source") == null and _player.is_control_enabled()
			and _craft.get_command_source() == selected and source.get_input_provider() == provider
			and source.is_enabled_owner() == enabled, "standing retires readiness and source capture while restoring floor controls"):
		return
	await _ticks(8)
	if not _check(_receipt().is_empty(), "held FIRE cannot restore a retired chair receipt from the floor"):
		return
	_key(KEY_F13, false)
	await _ticks(3)
	await _look(anchor.global_position + Vector3.UP * 1.2)
	await _press_key(KEY_E)
	if not _check(await _until(func(): return _seated_at(anchor), 8.0), "ordinary E reseats the same Player at the same chair"):
		return
	var next_authority := _craft.get_crew_role_authority()
	var next_claim := next_authority.get_assignment(1, GameFlow.SOLO_CREW_AVATAR_ID)
	if not _check(_receipt().is_empty() and next_claim.get("seat_id") == &"crew_port_00"
			and (next_authority != authority or next_claim != claim), "a genuinely fresh authority claim begins without inherited readiness"):
		return
	await _press_key(KEY_F13)
	if not _check(bool(_receipt().get("ready", false))
			and _receipt().get("seat_generation") == next_claim.get("seat_generation")
			and _player.get_instance_id() == body_id, "fresh remapped FIRE readies the new physical claim"):
		return
	if not _check(_invariants(cargo_before, rewards_before, helm_before), "reseat/readiness preserves stock, rewards and helm ownership"):
		return
	await _press_key(KEY_E)
	if not _check(await _until(func(): return not _player.is_seated() and _player.is_on_floor() and not bool(_game.get("_transition_busy")), 8.0)
			and _receipt().is_empty(), "final ordinary stand clears the second receipt and returns to floor control"):
		return


func _receipt() -> Dictionary:
	return _craft.get_loadmaster_manifest_snapshot().get("receipt", {}) as Dictionary


func _reward_record() -> Dictionary:
	return (_game.get("_game_flow_reward_authority") as RefCounted).call(&"get_snapshot").get("record", {}) as Dictionary


func _helm_snapshot() -> Dictionary:
	return {"piloted": _craft.is_piloted(), "remote": _craft.is_remote_piloted(),
		"source": _craft.get_command_source(), "game_piloting": _game.get("_piloting")}


func _invariants(cargo: Dictionary, rewards: Dictionary, helm: Dictionary) -> bool:
	return _game.cargo_transfer_authority.to_dictionary() == cargo and _reward_record() == rewards and _helm_snapshot() == helm


func _seated_at(anchor: Marker3D) -> bool:
	return _player.is_seated_at(anchor) and not bool(_game.get("_transition_busy")) \
		and bool(_game.get_solo_crew_seat_status().get("seated", false)) and _player.is_control_enabled()


func _walk_to(target_local: Vector3) -> bool:
	var deadline := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < deadline:
		var target := _craft.to_global(target_local)
		var delta := (target - _player.global_position).slide(Vector3.UP)
		if delta.length() < 0.22:
			break
		var forward := (-_player.get_camera().global_basis.z).slide(Vector3.UP).normalized()
		var right := forward.cross(Vector3.UP).normalized()
		var axis := Vector2(delta.normalized().dot(right), -delta.normalized().dot(forward))
		axis *= clampf(delta.length() / 1.5, 0.35, 1.0)
		_release_walk()
		_action(&"move_left" if axis.x < 0.0 else &"move_right", true, absf(axis.x))
		_action(&"move_forward" if axis.y < 0.0 else &"move_back", true, absf(axis.y))
		await _ticks(1)
	_release_walk()
	await _ticks(15)
	return _check((_craft.to_local(_player.global_position) - target_local).slide(Vector3.UP).length() < 0.45
		and _player.is_on_floor(), "ordinary supported walk reaches cabin waypoint %s (actual %s)" % [target_local, _craft.to_local(_player.global_position)])


func _look(target: Vector3) -> void:
	for _index in 4:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			_mouse_button(true)
			await _ticks(1)
			_mouse_button(false)
		var desired := _player.global_basis.inverse() * (target - _player.get_interaction_origin()).normalized()
		var current := _player.global_basis.inverse() * _player.get_interaction_direction().normalized()
		var yaw := wrapf(atan2(-desired.x, -desired.z) - atan2(-current.x, -current.z), -PI, PI)
		var pitch := asin(clampf(desired.y, -1.0, 1.0)) - asin(clampf(current.y, -1.0, 1.0))
		var event := InputEventMouseMotion.new()
		event.relative = Vector2(-yaw, pitch * (1.0 if _player.invert_mouse_y else -1.0)) / _player.mouse_sensitivity
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _ticks(1)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _mouse_button(pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _action(action: StringName, pressed: bool, strength: float = 1.0) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	event.strength = strength if pressed else 0.0
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _press_key(code: Key) -> void:
	_key(code, true)
	await _ticks(2)
	_key(code, false)
	await _ticks(3)


func _release_walk() -> void:
	for action: StringName in WALK_ACTIONS:
		_action(action, false)


func _ticks(count: int) -> void:
	for _index in count:
		await physics_frame
		await process_frame


func _until(predicate: Callable, seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await _ticks(1)
	return false


func _check(condition: bool, description: String) -> bool:
	_assertions += 1
	print("PASS: " if condition else "FAIL: ", description)
	if not condition:
		_failures.append(description)
	return condition


func _finish() -> void:
	paused = false
	_release_walk()
	for code: Key in [KEY_E, KEY_F, KEY_F13]:
		_key(code, false)
	_mouse_button(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(_game):
		_game.queue_free()
		await process_frame
	for action: StringName in _original_bindings:
		InputMap.action_erase_events(action)
		for event: InputEvent in _original_bindings[action]:
			InputMap.action_add_event(action, event)
	# No disk paths were opened; drop the entire private memory filesystem.
	_filesystem = null
	if _failures.is_empty():
		print("HALYARD_LOADMASTER_LOCAL_INPUT_TEST_OK: %d checks" % _assertions)
		quit(0)
	else:
		print("HALYARD_LOADMASTER_LOCAL_INPUT_TEST_FAILED: ", "; ".join(_failures))
		quit(1)
