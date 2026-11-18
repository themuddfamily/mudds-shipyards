extends SceneTree

## Two bounded Forward+ review frames for the Arrow's modern provisional recon
## crown. These are stable gameplay-distance views, not an evidence harness:
## one rear chase composition and one starboard flank composition.

const ARROW_SCENE := preload("res://scenes/ships/arrow_recon_ship.tscn")
const OUTPUT_DIR := "res://artifacts/arrow_recon_crown"
const CAPTURE_RESOLUTION := Vector2i(1600, 900)
const SHIP_TARGET := Vector3(0.0, 1.25, 0.15)
var _output_dir := OUTPUT_DIR
var _lod_deadline_msec := 0



func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	if "--whole-craft-lod" in OS.get_cmdline_user_args():
		await _run_whole_craft_lod()
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	root.size = CAPTURE_RESOLUTION
	root.content_scale_size = Vector2i.ZERO
	root.use_taa = true
	root.msaa_3d = Viewport.MSAA_2X

	var world := Node3D.new()
	world.name = "ArrowReconCrownCaptureWorld"
	root.add_child(world)
	_install_environment(world)

	var arrow := ARROW_SCENE.instantiate() as ArrowReconShip
	world.add_child(arrow)
	await process_frame
	await physics_frame
	await physics_frame
	arrow.set_physics_process(false)
	arrow.set_process(false)

	var camera := Camera3D.new()
	camera.name = "ReviewCamera"
	camera.near = 0.05
	camera.far = 180.0
	camera.fov = 54.0
	camera.current = true
	world.add_child(camera)

	# Rear three-quarter chase framing: 25.6 m from the hull centre, within the
	# production Arrow's 11–28 m chase-camera range.
	camera.position = Vector3(9.0, 7.0, 23.0)
	camera.look_at(SHIP_TARGET, Vector3.UP)
	await _settle(10)
	if not _save_frame("01_chase_gameplay_distance.png"):
		quit(1)
		return

	# Starboard flank framing: 23.1 m from the hull centre. A slight aft bias
	# keeps both orthogonal apertures visible against the dark background.
	camera.position = Vector3(22.0, 5.8, 6.2)
	camera.look_at(Vector3(0.0, 1.65, 0.65), Vector3.UP)
	await _settle(8)
	if not _save_frame("02_flank_gameplay_distance.png"):
		quit(1)
		return

	print("ARROW_RECON_CROWN_CAPTURE_OK: %s" % OUTPUT_DIR)
	quit(0)


func _install_environment(world: Node3D) -> void:
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_COLOR
	settings.background_color = Color("06101b")
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("8fa9c0")
	settings.ambient_light_energy = 0.34
	settings.tonemap_mode = Environment.TONE_MAPPER_AGX
	settings.glow_enabled = true
	settings.glow_intensity = 0.55
	settings.glow_bloom = 0.08
	environment.environment = settings
	world.add_child(environment)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42.0, -32.0, 0.0)
	key.light_color = Color("d8eaff")
	key.light_energy = 1.25
	key.shadow_enabled = true
	world.add_child(key)

	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(28.0, 142.0, 0.0)
	rim.light_color = Color("75dce5")
	rim.light_energy = 0.58
	rim.shadow_enabled = false
	world.add_child(rim)


func _settle(frame_count: int) -> void:
	for _frame in frame_count:
		await process_frame
		await physics_frame


func _save_frame(file_name: String) -> bool:
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("Arrow crown capture returned an empty image: %s" % file_name)
		return false
	var output_path := "%s/%s" % [_output_dir, file_name]
	var result := image.save_png(ProjectSettings.globalize_path(output_path))
	if result != OK:
		push_error("Unable to save Arrow crown capture %s: %s" % [
			file_name, error_string(result),
		])
		return false
	print("CAPTURED: %s" % output_path)
	return true


func _process(_delta: float) -> bool:
	if _lod_deadline_msec > 0 and Time.get_ticks_msec() > _lod_deadline_msec:
		push_error("Arrow whole-craft LOD capture exceeded its90s internal bound")
		quit(1)
	return false


func _run_whole_craft_lod() -> void:
	_lod_deadline_msec = Time.get_ticks_msec() + 90_000
	_output_dir = "res://artifacts/arrow_recon_crown/whole_craft_lod"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			_output_dir = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_output_dir))
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = Vector2i.ZERO
	root.use_taa = true
	root.msaa_3d = Viewport.MSAA_2X
	var world := Node3D.new()
	world.name = "ArrowWholeCraftLODStagedCaptureWorld"
	root.add_child(world)
	_install_environment(world)
	var arrow := ARROW_SCENE.instantiate() as ArrowReconShip
	world.add_child(arrow)
	await process_frame
	await physics_frame
	arrow.set_physics_process(false)
	arrow.set_process(false)
	var camera := Camera3D.new()
	camera.name = "ReviewCamera"
	camera.near = 0.05
	camera.far = 180.0
	camera.fov = 54.0
	world.add_child(camera)
	camera.make_current()
	# Identical existing chase/flank compositions. Distance injection deliberately
	# stages close/far at one view; these frames do not claim ordinary traversal.
	var views := [Vector3(9.0, 7.0, 23.0), Vector3(22.0, 5.8, 6.2)]
	for view in views.size():
		camera.position = views[view]
		camera.look_at(SHIP_TARGET if view == 0 else Vector3(0.0, 1.65, 0.65), Vector3.UP)
		for stage in ["close", "far", "return_close", "open_close", "open_far"]:
			arrow.set_canopy_open(stage.begins_with("open"), 0.0)
			arrow.call("update_whole_craft_lod", 121.0 if stage in ["far", "open_far"] else 0.0)
			await _settle(2)
			var state: Dictionary = arrow.call("get_whole_craft_lod_snapshot")
			if int(state.complete_active_count) != 1:
				push_error("Arrow staged capture lost its complete static exterior")
				quit(1)
				return
			print("ARROW_WHOLE_CRAFT_LOD_CAPTURE_STATE: ", JSON.stringify({"view": view,
				"stage": stage, "state": state, "ordinary_traversal": "NOT_RUN"}))
			if not _save_frame("%02d_%s.png" % [view + 1, stage]):
				quit(1)
				return
	print("ARROW_WHOLE_CRAFT_LOD_CAPTURE_OK: ", _output_dir)
	quit(0)
