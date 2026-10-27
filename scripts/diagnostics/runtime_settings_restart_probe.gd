extends Node

## Opt-in embedded release caller for shared Reduced flash and caption settings.
## Settings and lifecycle authority remain with Boot's actual Main. Default
## flash cues are staged HUD components; captions use ordinary physical boarding.
var feature: String = "reduced-flash"
var stage: String = ""
var private_root: String = ""
var _started := false
var _failed := false
var _raw_events := 0
var _observations: Array[Dictionary] = []
var _game: GameFlow
var _hud: GameHUD
var _defaults: Dictionary
var _startup_payload: Dictionary
var _guard: Dictionary


func on_startup_completed(main: Node) -> void:
	if _started or not main is GameFlow or get_parent().call("get_main") != main:
		_fail("accept Boot's actual Main exactly once")
		return
	_started = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	_game = main as GameFlow
	_begin.call_deferred()


func _private_launch() -> bool:
	var owned := private_root.simplify_path()
	if not owned.is_absolute_path() or owned == "/" or owned != private_root \
			or OS.get_environment("MUDDS_PRIVATE_SETTINGS_RESTART_ROOT") != owned:
		return false
	for variable: String in ["XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME"]:
		if not OS.get_environment(variable).simplify_path().begins_with(owned + "/"):
			return false
	return OS.get_user_data_dir().simplify_path().begins_with(owned + "/") \
		and AudioServer.get_driver_name() == "Dummy" and DisplayServer.get_name() == "headless" \
		and stage in ["writer", "reader", "reset-reader"] and feature in ["reduced-flash", "captions"]


func _begin() -> void:
	# No preference mutation or file write before checking the owned namespace.
	if not _check(_private_launch(), "private headless/Dummy production files"):
		return
	await get_tree().process_frame
	_hud = _game.get_node_or_null(^"HUD") as GameHUD
	var report := _game.get_runtime_settings_persistence_report()
	if not _check(_hud != null and is_instance_valid(_game.player)
			and not bool(report.injected_authority) and report.identity_scope == &"process_lifetime"
			and int(report.load_attempt_count) == 1 and bool(report.load_before_first_apply)
			and bool(report.load_status.accepted), "normal Boot Main loaded production authority before apply"):
		return
	_defaults = RuntimeSettings.new().to_dictionary()
	# Boot has already initialized the real store and authored settings. This
	# unrelated namespace exercises preservation without seeding preferences or
	# replacing the production persistence authority.
	var store := _game.get("_runtime_settings_user_data_store") as UserDataStore
	if not _check(store != null, "Boot's actual production store owns the unrelated guard"):
		return
	if stage == "writer":
		var payload := store.get_snapshot()
		if not _check(not payload.has("settings_restart_probe_guard"), "writer starts without an earlier guard"):
			return
		payload["settings_restart_probe_guard"] = {"writer_pid": OS.get_process_id(),
			"unrelated": {"progress": 42, "keep": "captions-restart" if feature == "captions" else "flash-restart"}}
		var committed := store.commit(payload, store.get_generation(), "settings-restart-unrelated-guard")
		if not _check(bool(committed.accepted), "real production store commits only the unrelated guard after Boot"):
			return
	_guard = _document().get("payload", {}).get("settings_restart_probe_guard", {})
	if not _check(_guard.get("unrelated", {}) == JSON.parse_string(JSON.stringify({"progress": 42, "keep": "captions-restart" if feature == "captions" else "flash-restart"}))
			and int(_guard.get("writer_pid", 0)) > 0
			and (int(_guard.writer_pid) == OS.get_process_id() if stage == "writer" else int(_guard.writer_pid) != OS.get_process_id()),
			"exact unrelated guard and distinct cold-reader writer PID"):
		return
	_startup_payload = _document().get("payload", {}).duplicate(true)
	if feature == "captions":
		await _begin_captions()
		return
	var cold_on := stage == "reader"
	if not _state(cold_on, "cold runtime"):
		return
	if not await _activate("IntroBeginShiftButton"):
		return
	var deadline := Time.get_ticks_msec() + 5000
	while (_game.phase != GameFlow.Phase.APPROACH_SHIP or not _game.player.is_on_floor()) \
			and Time.get_ticks_msec() < deadline:
		await get_tree().physics_frame
	if not _check(_game.phase == GameFlow.Phase.APPROACH_SHIP and _game.player.is_on_floor()
			and _game.player.is_control_enabled() and not _game.player.is_seated(), "normal Begin Shift enters supported gameplay"):
		return
	_key(KEY_ESCAPE)
	await get_tree().process_frame
	if not _check(get_tree().paused, "raw Escape pauses the actual SceneTree") \
			or not await _activate("SettingsOpenButton") or not await _focus("ReducedFlashControl"):
		return
	if not _state(cold_on, "cold visible checkbox") or not _new_cue(cold_on, "cold new staged HUD cue"):
		return
	if stage == "writer":
		# Navigation is complete before staging this transient. All three raw
		# control activations and synchronous observations share one engine frame;
		# neither this probe nor the settings transaction steps/pauses its tween.
		var cue := _hud.get("_damage_tween") as Tween
		var elapsed := cue.get_total_elapsed_time()
		for enabled: bool in [true, false, true]:
			_key(KEY_SPACE)
			if not _state(enabled, "raw ReducedFlashControl toggle") \
					or not _current_cue(cue, elapsed, "OFF ON OFF ON current cue"):
				return
		if not _new_cue(true, "new ON staged HUD cue"):
			return
		var saves := int(_game.get_runtime_settings_persistence_report().save_success_count)
		if not await _activate("SettingsSaveButton") or not _feedback("SETTINGS SAVED", saves + 1) \
				or not _state(true, "Apply + Save durable ON"):
			return
	elif stage == "reader":
		if not await _focus("SettingsResetButton"):
			return
		if not _new_cue(true, "pre-reset staged ON cue"):
			return
		var cue := _hud.get("_damage_tween") as Tween
		var elapsed := cue.get_total_elapsed_time()
		var saves := int(_game.get_runtime_settings_persistence_report().save_success_count)
		_key(KEY_SPACE)
		var confirm := _hud.find_child("ConfirmSettingsResetButton", true, false) as Button
		if confirm != null and confirm.is_visible_in_tree():
			if not _check(confirm.has_focus(), "ordinary dirty-reset prompt owns confirmation focus"):
				return
			_key(KEY_SPACE)
		if not _feedback("DEFAULTS RESTORED + SAVED", saves + 1) or not _state(false, "whole Reset Defaults durable OFF") \
				or not _current_cue(cue, elapsed, "Reset does not relight current ON cue") \
				or not _new_cue(false, "new reset OFF staged HUD cue"):
			return
	var final_on := stage == "writer"
	if not _state(final_on, "pre-quit complete settings"):
		return
	var before_quit := _document()
	if not await _activate("SettingsBackButton") or not await _focus("ExitButton"):
		return
	_release_keys()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	print("SETTINGS_RESTART_READY: ", JSON.stringify({
		"stage": stage, "pid": OS.get_process_id(), "main_id": _game.get_instance_id(),
		"boot_main": get_parent().call("get_main") == _game, "private_root": private_root,
		"user_data_dir": OS.get_user_data_dir(), "audio_driver": AudioServer.get_driver_name(),
		"display_driver": DisplayServer.get_name(), "raw_event_count": _raw_events,
		"engine_argv": OS.get_cmdline_args(), "startup_payload": _startup_payload,
		"before_quit_document": before_quit, "settings": _game.get_runtime_settings().to_user_data_payload(),
		"authored_defaults": _defaults, "observations": _observations,
		"cue_trigger": "staged_real_HUD_flash_damage_component", "physical_input": "NOT_RUN",
		"native_gpu": "NOT_RUN", "rendered_readability": "NOT_RUN", "ordinary_combat": "NOT_RUN",
		"quit_owner": "focused_normal_HUD_ExitButton_raw_Space"}))
	# Only the ordinary GUI handler invokes Main's orderly shutdown and quit.
	_key(KEY_SPACE)


func _state(enabled: bool, label: String) -> bool:
	var expected := _defaults.duplicate(true)
	expected.reduced_flash = enabled
	var control := _hud.find_child("ReducedFlashControl", true, false) as CheckButton
	var document := _document()
	var disk: Dictionary = document.get("payload", {}).get("runtime_settings", {})
	return _check(_game.get_runtime_settings().to_dictionary() == expected
		and not _game.get_runtime_settings().reduced_motion
		and _game.get_runtime_settings().payload_visual_intensity == 2
		and control != null and control.button_pressed == enabled
		and document.get("payload", {}).get("settings_restart_probe_guard", {}) == _guard
		and disk == JSON.parse_string(JSON.stringify(_game.get_runtime_settings().to_user_data_payload())), label + ": full defaults except selected Reduced flash and real primary agree")


func _feedback(text: String, successes: int) -> bool:
	var label := _hud.get("_settings_status_label") as Label
	var report := _game.get_runtime_settings_persistence_report()
	return _check(label != null and label.is_visible_in_tree() and label.text == text
		and not _hud.has_unsaved_settings() and not bool(report.unsaved_changes)
		and int(report.save_success_count) == successes and bool(report.last_save_status.accepted),
		"actual successful " + text + " feedback and cleared dirty state")


func _new_cue(enabled: bool, label: String) -> bool:
	_hud.flash_damage(1.0, Vector2.RIGHT)
	var flash := _hud.get("_damage_flash") as ColorRect
	var direction := _hud.get("_damage_direction") as Control
	var cue := _hud.get("_damage_tween") as Tween
	var alpha := flash.color.a * flash.modulate.a
	_observations.append({"label": label, "reduced_flash": enabled, "alpha": alpha,
		"tween_id": cue.get_instance_id(), "elapsed": cue.get_total_elapsed_time(),
		"remaining_flash_seconds": GameHUD.DAMAGE_FLASH_FADE_SECONDS - cue.get_total_elapsed_time(),
		"direction_visible": direction.is_visible_in_tree(), "scene_tree_paused": get_tree().paused})
	return _check(flash.is_visible_in_tree() and direction.is_visible_in_tree() and cue.is_valid()
		and is_equal_approx(alpha, GameHUD.REDUCED_DAMAGE_FLASH_ALPHA if enabled else GameHUD.DAMAGE_FLASH_ALPHA)
		and cue.get_total_elapsed_time() < GameHUD.DAMAGE_FLASH_FADE_SECONDS, label)


func _current_cue(cue: Tween, elapsed: float, label: String) -> bool:
	var flash := _hud.get("_damage_flash") as ColorRect
	var direction := _hud.get("_damage_direction") as Control
	var alpha := flash.color.a * flash.modulate.a
	var retained: bool = _hud.get("_damage_tween") == cue and cue.is_valid()
	var now := cue.get_total_elapsed_time() if retained else -1.0
	_observations.append({"label": label, "reduced_flash": _game.get_runtime_settings().reduced_flash,
		"alpha": alpha, "retained_tween": retained, "elapsed": now,
		"remaining_flash_seconds": GameHUD.DAMAGE_FLASH_FADE_SECONDS - now,
		"baseline_elapsed": elapsed, "direction_visible": direction.is_visible_in_tree(),
		"cue_duration": _hud.get("_damage_cue_duration"),
		"expected_duration": GameHUD.DAMAGE_DIRECTION_FADE_SECONDS})
	return _check(retained and direction.is_visible_in_tree() and alpha > 0.0
		and alpha <= GameHUD.REDUCED_DAMAGE_FLASH_ALPHA + 0.000001 and now >= elapsed
		and now < GameHUD.DAMAGE_FLASH_FADE_SECONDS
		and is_equal_approx(float(_hud.get("_damage_cue_duration")), GameHUD.DAMAGE_DIRECTION_FADE_SECONDS), label)


func _focus(name: String) -> bool:
	var control := _hud.find_child(name, true, false) as BaseButton
	if not _check(control != null and control.is_visible_in_tree() and not control.disabled, "available control " + name):
		return false
	for step in 160:
		if control.has_focus():
			await get_tree().process_frame
			await get_tree().process_frame
			var visible := control.get_global_rect().intersection(get_viewport().get_visible_rect())
			var ancestor := control.get_parent()
			while ancestor is Control:
				if (ancestor as Control).clip_contents:
					visible = visible.intersection((ancestor as Control).get_global_rect())
				ancestor = ancestor.get_parent()
			return _check(visible.size.x > 1.0 and visible.size.y >= control.size.y - 1.0,
				"raw Tab navigation reaches fully visible " + name)
		_key(KEY_TAB)
		await get_tree().process_frame
	return _check(false, "bounded raw Tab navigation reaches " + name)


func _activate(name: String) -> bool:
	if not await _focus(name):
		return false
	_key(KEY_SPACE)
	await get_tree().process_frame
	return not _failed


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		_raw_events += 1
		Input.flush_buffered_events()


func _release_keys() -> void:
	if feature == "captions":
		_release_caption_joypad()
		_caption_key_e(false)
	for code: Key in [KEY_TAB, KEY_SPACE, KEY_ESCAPE]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		Input.parse_input_event(event)
	Input.flush_buffered_events()


func _document() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://mudds_user_data.json"))
	return parsed if parsed is Dictionary else {}


func _check(condition: bool, description: String) -> bool:
	if not condition:
		_fail(description)
	return condition


func _fail(description: String) -> void:
	_failed = true
	_release_keys()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	print("SETTINGS_RESTART_FAILED: ", description)
	print("SETTINGS_RESTART_FAILURE_OBSERVATIONS: ", JSON.stringify(_observations))
	get_tree().quit(1)


func _exit_tree() -> void:
	_release_keys()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# Caption caller owns only raw input and detached observations. It never submits
# a cue, advances the service clock, changes actors, or substitutes a provider.
var _caption_service: CaptionPresentationService
var _caption_events: Array[Dictionary] = []
var _caption_visible: Array[Dictionary] = []
var _caption_initial_press := false
var _caption_before_event: Dictionary
var _caption_service_id := 0
var _caption_presenter_id := 0


func _begin_captions() -> void:
	_caption_service = _game.get("_caption_presentation_service") as CaptionPresentationService
	var integration := _game.get_caption_integration_report()
	_caption_service_id = int(integration.service_instance_id)
	_caption_presenter_id = int(integration.presenter_instance_id)
	if not _check(_caption_service != null and _caption_service_id > 0 and _caption_presenter_id > 0,
			"actual Main owns caption service and HUD presenter"):
		return
	_caption_service.state_committed.connect(_observe_caption_commit)
	_game.audio.semantic_cue_emitted.connect(_observe_caption_source)
	var cold_on := stage == "reader"
	if not _caption_state(cold_on, cold_on, "cold actual caption runtime/HUD/primary"):
		return
	var saved_context: Dictionary = _startup_payload.get("solo_safe_recovery", {})
	if not _check(saved_context.get("mode", "unavailable") == "unavailable" if stage == "writer" else saved_context.get("mode") == "on_foot",
			"cold launch cannot inherit pilot auto-boarding") or not await _activate("IntroBeginShiftButton"):
		return
	if not await _caption_wait(func() -> bool: return _supported_foot(), 5.0):
		_fail("normal Begin Shift reaches supported awake on foot")
		return
	if not _check(_game.phase == GameFlow.Phase.APPROACH_SHIP and not bool(_game.get("_piloting"))
			and not bool(_game.get("_transition_busy")), "normal Begin Shift remains on foot without inherited boarding"):
		return
	_observations.append({"label": "supported Begin Shift", "document": _document()})
	if stage != "writer" and not await _caption_board_and_exit(cold_on):
		return
	_key(KEY_ESCAPE)
	await get_tree().process_frame
	if not _check(get_tree().paused, "raw Escape pauses normal caption route") \
			or not await _activate("SettingsOpenButton") or not await _focus("CaptionsEnabledControl") \
			or not _caption_state(cold_on, cold_on, "cold actual Audio cue captions checkbox"):
		return
	if stage == "writer":
		_observations.append({"label": "before caption toggle and Save", "document": _document()})
		_key(KEY_SPACE)
		if not _caption_state(true, false, "actual Audio cue captions ON before Save"):
			return
		var saves := int(_game.get_runtime_settings_persistence_report().save_success_count)
		if not await _activate("SettingsSaveButton") or not _feedback("SETTINGS SAVED", saves + 1) \
				or not _caption_state(true, true, "actual caption Save durable ON"):
			return
		_observations.append({"label": "after caption Save", "document": _document()})
	elif stage == "reader":
		if not await _focus("SettingsResetButton"):
			return
		_observations.append({"label": "before ordinary caption Reset", "document": _document(),
			"service": _caption_service.get_state_snapshot()})
		var saves := int(_game.get_runtime_settings_persistence_report().save_success_count)
		_key(KEY_SPACE)
		var confirm := _hud.find_child("ConfirmSettingsResetButton", true, false) as Button
		if confirm != null and confirm.is_visible_in_tree():
			if not _check(confirm.has_focus(), "ordinary caption Reset confirmation owns focus"):
				return
			_key(KEY_SPACE)
		if not _feedback("DEFAULTS RESTORED + SAVED", saves + 1) \
				or not _caption_state(false, false, "whole ordinary Reset restores authored defaults"):
			return
		_observations.append({"label": "after ordinary caption Reset and Save", "document": _document(),
			"service": _caption_service.get_state_snapshot()})
		# Reset itself saves. Also exercise the normal explicit Save control.
		saves = int(_game.get_runtime_settings_persistence_report().save_success_count)
		_observations.append({"label": "before explicit post-Reset Save", "document": _document()})
		if not await _activate("SettingsSaveButton") or not _feedback("SETTINGS SAVED", saves + 1):
			return
		_observations.append({"label": "after explicit post-Reset Save", "document": _document()})
	if not _caption_state(stage == "writer", stage == "writer", "pre-quit caption complete settings"):
		return
	var before_quit := _document()
	if not _check(before_quit.get("payload", {}).get("solo_safe_recovery", {}).get("mode") == "on_foot",
			"actual saved recovery before Quit is on_foot") \
			or not await _activate("SettingsBackButton") or not await _focus("ExitButton"):
		return
	_release_keys()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not _check(_caption_inputs_released(), "all owned raw keys, joypad axes/buttons and cursor released before Quit"):
		return
	print("SETTINGS_RESTART_READY: ", JSON.stringify({
		"feature": feature, "stage": stage, "pid": OS.get_process_id(), "main_id": _game.get_instance_id(),
		"boot_main": get_parent().call("get_main") == _game, "private_root": private_root,
		"user_data_dir": OS.get_user_data_dir(), "audio_driver": AudioServer.get_driver_name(),
		"display_driver": DisplayServer.get_name(), "raw_event_count": _raw_events,
		"engine_argv": OS.get_cmdline_args(), "startup_payload": _startup_payload,
		"before_quit_document": before_quit, "settings": _game.get_runtime_settings().to_user_data_payload(),
		"authored_defaults": _defaults, "observations": _observations,
		"caption_source_events": _caption_events, "caption_visible_observations": _caption_visible,
		"cue_trigger": "ordinary_Torrent_raw_E_AudioDirector_play_canopy_true",
		"physical_input": "raw_InputEventKey_and_InputEventJoypad_headless", "native_gpu": "NOT_RUN",
		"rendered_readability": "NOT_RUN", "ordinary_combat": "NOT_RUN", "inputs_released": true,
		"quit_owner": "focused_normal_HUD_ExitButton_raw_Space"}))
	_key(KEY_SPACE)


func _caption_state(enabled: bool, durable: bool, label: String) -> bool:
	var expected := _defaults.duplicate(true)
	expected.captions_enabled = enabled
	var disk_expected := RuntimeSettings.new().to_user_data_payload()
	disk_expected.values.captions_enabled = durable
	var actual := _game.get_runtime_settings()
	var control := _hud.find_child("CaptionsEnabledControl", true, false) as CheckButton
	var document := _document()
	var disk: Dictionary = document.get("payload", {}).get("runtime_settings", {})
	var report := _game.get_caption_integration_report()
	var presentation := _game.get_caption_presentation_snapshot()
	var disk_values: Dictionary = disk.get("values", {})
	return _check(actual.to_dictionary() == expected and disk_values == JSON.parse_string(JSON.stringify(disk_expected.values))
		and disk.get("schema_version") == actual.to_user_data_payload().get("schema_version")
		and control != null and control.button_pressed == enabled and _hud.are_captions_enabled() == enabled
		and bool(presentation.get("captions_enabled")) == enabled
		and (enabled or not bool(presentation.get("visible")))
		and int(report.service_count) == 1 and int(report.presenter_count) == 1
		and int(report.service_instance_id) == _caption_service_id
		and int(report.presenter_instance_id) == _caption_presenter_id and bool(report.hud_request_sink_bound)
		and document.get("payload", {}).get("settings_restart_probe_guard", {}) == _guard,
		label + ": whole authored settings, selected caption flag, single service/HUD and durable primary agree")


func _caption_board_and_exit(enabled: bool) -> bool:
	var craft := _game.ship as HeroShip
	var berth := _game.world.get_berth_node(craft.get_home_berth_id()) as ShipBerth
	var parked := craft.global_transform
	var spawn := _game.player.global_position
	var race: Dictionary = _game.cinder_race_session.get_presentation_snapshot()
	if not _check(craft == _game.get_active_ship() and craft.get_ship_id() == GameFlow.TORRENT_SHIP_ID
			and berth != null and _caption_home(craft, berth, parked)
			and int(race.get("session_generation", -1)) == 0 and race.get("state_id") == &"idle"
			and _game.get("_selected_activity_kind") == GameFlow.ACTIVITY_KIND_TIMED_RACE
			and is_equal_approx(_game.canopy_motion_time, 0.65)
			and is_equal_approx(_game.boarding_motion_time, 1.1)
			and is_equal_approx(_game.disembarking_motion_time, 0.9), "ordinary Torrent home lease, unstarted activity and authored clocks"):
		return false
	var frames := 0
	var budget := int(ceil(5.0 * float(Engine.physics_ticks_per_second))) + 30
	_caption_joy_button(JOY_BUTTON_LEFT_STICK, true)
	while frames < budget:
		frames += 1
		var flat: Vector3 = (craft.get_boarding_position() - _game.player.get_interaction_origin()).slide(Vector3.UP)
		if flat.length() <= 3.1:
			break
		var desired: Vector3 = flat.normalized()
		var camera_yaw := _game.player.get_node_or_null("CameraYaw") as Node3D
		var reference := camera_yaw.global_basis if camera_yaw != null else _game.player.global_basis
		var forward := (-reference.z).slide(Vector3.UP).normalized()
		var right := forward.cross(Vector3.UP).normalized()
		_caption_joy_axis(JOY_AXIS_LEFT_X, clampf(desired.dot(right), -1.0, 1.0))
		_caption_joy_axis(JOY_AXIS_LEFT_Y, clampf(-desired.dot(forward), -1.0, 1.0))
		await get_tree().physics_frame
	_release_caption_joypad()
	for settle in 4:
		await get_tree().physics_frame
		await get_tree().process_frame
	var reach: float = (craft.get_boarding_position() - _game.player.get_interaction_origin()).slide(Vector3.UP).length()
	_observations.append({"label": "ordinary raw joypad walk", "physics_frames": frames, "frame_budget": budget,
		"reach_m": reach, "walked_m": _game.player.global_position.distance_to(spawn), "document": _document()})
	if not _check(_supported_foot() and _game.boarding_candidate == craft and reach <= 3.1
			and _game.player.global_position.distance_to(spawn) > 0.0, "raw camera-relative stick walks into actual Torrent proximity"):
		return false
	_caption_before_event = _caption_snapshot()
	_caption_initial_press = true
	await _caption_tap_e()
	_caption_initial_press = false
	if not _check(_caption_events.size() == 1, "initial raw E emits one actual BOARDING canopy semantic event"):
		return false
	var event := _caption_events[0]
	var before_report: Dictionary = _caption_before_event.integration
	var after_report: Dictionary = event.after.integration
	if not _check(event.phase == GameFlow.Phase.BOARDING and event.craft_id == craft.get_instance_id()
			and event.source == "audio_director" and event.cue == "boarding_confirmed" and event.intensity == 1.0,
			"actual AudioDirector opening event belongs to this raw E boarding transition"):
		return false
	if enabled:
		var records: Array = [event.after.service.active_caption]
		records.append_array(event.after.service.pending_captions)
		var selected: Dictionary = {}
		for record: Dictionary in records:
			if record.get("text") == "! Boarding confirmed" and record.get("speaker") == "audio_director":
				selected = record
		var semantic: Dictionary = event.semantic
		if not _check(not selected.is_empty() and selected.get("category_id") == "system"
				and int(selected.get("priority", 0)) == 90 and float(selected.get("duration_physics_seconds", 0)) == 3.4
				and _fresh_caption_identity(selected, _caption_before_event.service)
				and int(after_report.caption_accepted_count) == int(before_report.caption_accepted_count) + 1
				and int(after_report.caption_request_count) == int(before_report.caption_request_count) + 1
				and semantic.get("severity") == "high" and semantic.get("severity_marker") == "!",
				"actual semantic HIGH90 system caption admitted with fresh identity and authored duration"):
			return false
		var selected_id := str(selected.stable_id)
		if not await _caption_wait(func() -> bool: return _caption_was_visible(selected_id), 8.0):
			return _check(false, "normal physics presents the admitted boarding caption through actual HUD")
	else:
		if not _check(int(after_report.caption_request_count) == int(before_report.caption_request_count)
				and int(after_report.caption_accepted_count) == int(before_report.caption_accepted_count)
				and not bool(event.after.presentation.visible) and not bool(event.after.hud.visible),
				"OFF observes producer without fresh caption request/admission/view"):
			return false
	if not await _caption_wait(func() -> bool: return _game.phase == GameFlow.Phase.START_ENGINES and not bool(_game.get("_transition_busy")), 2.0 * _game.canopy_motion_time + _game.boarding_motion_time + 1.0):
		return _check(false, "ordinary canopy and physical boarding settle START_ENGINES")
	if not _check(craft.is_piloted() and _game.player.is_seated_at(craft.get_pilot_seat_anchor())
			and _caption_home(craft, berth, parked), "physical pilot seated in unchanged landed OFFLINE home craft"):
		return false
	_observations.append({"label": "actual seated START_ENGINES", "snapshot": _caption_snapshot(), "document": _document()})
	await _caption_tap_e()
	if not await _caption_wait(func() -> bool: return _supported_foot() and not bool(_game.get("_transition_busy")) and not craft.is_piloted(), 2.0 * _game.canopy_motion_time + _game.disembarking_motion_time + 1.0):
		return _check(false, "second raw E performs normal physical exterior exit")
	# The normal capture runs at transition completion; leave it and support one
	# ordinary physics pair before observing its durable on-foot recovery mode.
	await get_tree().physics_frame
	await get_tree().process_frame
	var crew := _game.get_solo_crew_seat_status()
	var area := craft.get_node_or_null("ShipBoardingArea") as ShipBoardingArea
	_observations.append({"label": "actual supported exterior exit", "snapshot": _caption_snapshot(),
		"document": _document(), "home_lease": _caption_home(craft, berth, parked)})
	return _check(_game.phase == GameFlow.Phase.APPROACH_SHIP and _caption_home(craft, berth, parked)
		and not bool(_game.get("_piloting")) and _game.get("_cabin_ship") == null
		and not bool(_game.player.get_cabin_containment_report().active)
		and not bool(crew.seated) and (crew.assignment as Dictionary).is_empty()
		and _game.get("_solo_crew_ship") == null and _game.get("_solo_crew_seat") == null
		and _game.get("_boarding_area") == null and area != null and not area.is_reserved()
		and _game.get("_boarding_confirmation_reservation_area") == null
		and _game.get("_boarding_confirmation_reservation_actor") == null
		and _game.get("_boarding_confirmation_reservation_token") == null
		and _document().get("payload", {}).get("solo_safe_recovery", {}).get("mode") == "on_foot"
		and (enabled or (_caption_visible.is_empty()
			and int(_game.get_caption_integration_report().caption_request_count) == int(_caption_before_event.integration.caption_request_count)
			and int(_game.get_caption_integration_report().caption_accepted_count) == int(_caption_before_event.integration.caption_accepted_count))),
		"supported awake on-foot exterior exit releases cabin/crew/hatch claims and preserves exact home berth")


func _caption_home(craft: HeroShip, berth: ShipBerth, parked: Transform3D) -> bool:
	return craft.global_transform.is_equal_approx(parked) and berth.get_occupant() == craft \
		and berth.get_reservation_owner() == craft and berth.get_reserved_ship_id() == craft.get_ship_definition().ship_id \
		and bool(craft.get_telemetry().get("landed")) and craft.get_telemetry().get("engine_state") == &"OFFLINE"


func _supported_foot() -> bool:
	return _game.player.is_on_floor() and _game.player.is_control_enabled() \
		and not _game.player.is_seated() and not _game.player.is_sleeping()


func _caption_snapshot() -> Dictionary:
	return {"integration": _game.get_caption_integration_report(), "service": _caption_service.get_state_snapshot(),
		"presentation": _game.get_caption_presentation_snapshot(), "hud": _hud.get_caption_presentation_snapshot()}


func _observe_caption_source(source: StringName, cue: StringName, intensity: float, position: Vector3) -> void:
	if not _caption_initial_press or cue != &"boarding_confirmed":
		return
	var semantic := _hud.get("_semantic_audio_cue_presenter") as SemanticAudioCuePresenter
	_caption_events.append({"source": str(source), "cue": str(cue), "intensity": intensity,
		"world_position": position, "phase": _game.phase, "craft_id": _game.get_active_ship().get_instance_id(),
		"before": _caption_before_event.duplicate(true), "after": _caption_snapshot(),
		"semantic": semantic.get_snapshot()})


func _observe_caption_commit(reason: StringName, state: Dictionary) -> void:
	var presentation := _game.get_caption_presentation_snapshot()
	var hud := _hud.get_caption_presentation_snapshot()
	if bool(presentation.visible) and presentation.caption.get("text") == "! Boarding confirmed" \
			and not _caption_was_visible(str(presentation.caption.stable_id)):
		_caption_visible.append({"reason": str(reason), "service": state, "presentation": presentation,
			"hud": hud, "integration": _game.get_caption_integration_report()})


func _fresh_caption_identity(record: Dictionary, before: Dictionary) -> bool:
	var stable_id := str(record.get("stable_id", ""))
	var sequence := int(record.get("sequence", 0))
	var serial := int(stable_id.trim_prefix("caption:"))
	if sequence <= 0 or serial <= 0 or stable_id != "caption:%08d" % serial:
		return false
	var earlier: Array = [before.get("active_caption", {})]
	earlier.append_array(before.get("pending_captions", []))
	for previous: Dictionary in earlier:
		if previous.get("stable_id") == stable_id:
			return false
	return int(before.get("accepted_event_count", -1)) + 1 == int(_caption_events[0].after.service.accepted_event_count)


func _caption_was_visible(stable_id: String) -> bool:
	for row: Dictionary in _caption_visible:
		if row.presentation.caption.get("stable_id") == stable_id and row.hud == row.presentation \
				and bool(row.hud.visible) and int(row.integration.service_instance_id) == _caption_service_id \
				and int(row.integration.presenter_instance_id) == _caption_presenter_id:
			return true
	return false


func _caption_wait(predicate: Callable, seconds: float) -> bool:
	for frame in int(ceil(seconds * float(Engine.physics_ticks_per_second))) + 30:
		if predicate.call():
			return true
		await get_tree().physics_frame
		await get_tree().process_frame
	return bool(predicate.call())


func _caption_tap_e() -> void:
	_caption_key_e(true)
	await get_tree().physics_frame
	await get_tree().process_frame
	_caption_key_e(false)
	await get_tree().physics_frame
	await get_tree().process_frame


func _caption_key_e(down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_E
	event.physical_keycode = KEY_E
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	_raw_events += 1


func _caption_joy_axis(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = 0
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	_raw_events += 1


func _caption_joy_button(button: JoyButton, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 0
	event.button_index = button
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	_raw_events += 1


func _release_caption_joypad() -> void:
	for axis: JoyAxis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y, JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y,
		JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
		_caption_joy_axis(axis, 0.0)
	for button: JoyButton in [JOY_BUTTON_A, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_BACK, JOY_BUTTON_START,
		JOY_BUTTON_LEFT_STICK, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_DPAD_LEFT]:
		_caption_joy_button(button, false)


func _caption_inputs_released() -> bool:
	for code: Key in [KEY_TAB, KEY_SPACE, KEY_ESCAPE, KEY_E]:
		if Input.is_physical_key_pressed(code):
			return false
	for axis: JoyAxis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y, JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y,
		JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
		if not is_zero_approx(Input.get_joy_axis(0, axis)):
			return false
	for button: JoyButton in [JOY_BUTTON_A, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_BACK, JOY_BUTTON_START,
		JOY_BUTTON_LEFT_STICK, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_DPAD_LEFT]:
		if Input.is_joy_button_pressed(0, button):
			return false
	return Input.mouse_mode == Input.MOUSE_MODE_VISIBLE
