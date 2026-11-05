extends SceneTree

## Focused production-camera review for the Bulwark. The three panels use the
## ship's own chase/cockpit cameras; no review-only camera substitutes for them.

const BULWARK_SCENE := preload("res://scenes/ships/bulwark_heavy_gunship.tscn")
const RESOLUTION := Vector2i(1920, 720)
const PANEL_SIZE := Vector2i(640, 720)
const PANEL_NAMES := ["bulwark_chase_near.png", "bulwark_chase_far.png", "bulwark_cockpit.png"]
var _output_dir := "/tmp"
var _lod_review := false
var _panels: Array[SubViewport] = []
var _ships: Array[BulwarkHeavyGunship] = []

var _failures := PackedStringArray()


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	print("BULWARK_CAPTURE_STAGE: configure window and render targets")
	create_timer(270.0).timeout.connect(_watchdog_timeout)
	var arguments := OS.get_cmdline_user_args()
	_lod_review = arguments.has("--lod-review")
	for index in arguments.size():
		if arguments[index].begins_with("--output-dir="):
			_output_dir = arguments[index].trim_prefix("--output-dir=")
		elif arguments[index] == "--output-dir" and index + 1 < arguments.size():
			_output_dir = arguments[index + 1]
	_check(DirAccess.make_dir_recursive_absolute(_output_dir) == OK,
		"the owned capture output directory is available")
	# Project defaults describe a 1600x900 logical viewport and a 1280x720
	# window. Disable that inherited scaling before configuring this recipe.
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	root.content_scale_factor = 1.0
	root.min_size = Vector2i.ZERO
	root.size = RESOLUTION
	root.msaa_3d = Viewport.MSAA_4X
	var row := HBoxContainer.new()
	root.add_child(row)
	row.position = Vector2.ZERO
	row.size = Vector2(RESOLUTION)
	row.add_theme_constant_override("separation", 0)
	await _add_panel(row, &"CHASE // 14 M", false, 14.0)
	await _add_panel(row, &"CHASE // 150 M // FAR" if _lod_review else &"CHASE // 32 M",
		false, 150.0 if _lod_review else 32.0)
	await _add_panel(row, &"COCKPIT // CLOSED", true, 14.0)
	print("BULWARK_CAPTURE_STAGE: settle production cameras")
	for _frame in 24:
		await process_frame
	await RenderingServer.frame_post_draw
	_check(root.size == RESOLUTION and root.get_visible_rect().size == Vector2(RESOLUTION)
		and row.size == Vector2(RESOLUTION), "root window, viewport and panel layout are exactly 1920x720")
	for index in _panels.size():
		var viewport := _panels[index]
		var container := viewport.get_parent() as SubViewportContainer
		_check(viewport.size == PANEL_SIZE and container.size == Vector2(PANEL_SIZE)
			and container.position == Vector2(index * PANEL_SIZE.x,0),
			"panel %d has an actual 640x720 render target at the exact layout origin" % index)
		var panel_image := viewport.get_texture().get_image()
		_check(panel_image != null and not panel_image.is_empty() and panel_image.get_size() == PANEL_SIZE,
			"panel %d image is exactly 640x720 before saving" % index)
		if panel_image != null and not panel_image.is_empty() and panel_image.get_size() == PANEL_SIZE:
			_check(panel_image.save_png(_output_dir.path_join(PANEL_NAMES[index])) == OK,
				"standalone production panel %d saves" % index)
		var report := _ships[index].get_whole_craft_lod_report()
		var selected := 1 if _lod_review and index == 1 else 0
		_check(report.valid and report.active_lod == selected and report.exactly_one_exterior,
			"panel %d observes its actual complete selected exterior" % index)
		if selected == 1:
			_check(float(report.distance) > 120.0, "the actual second production camera exceeds 120m and selects far")
		print("BULWARK_CAPTURE_LOD: panel=",index," distance=",report.distance," lod=",report.active_lod,
			" close=",report.close," far=",report.far)
	print("BULWARK_CAPTURE_STAGE: save exact production strip")
	var image := root.get_texture().get_image()
	_check(image != null and not image.is_empty() and image.get_size() == RESOLUTION,
		"production-camera strip is exactly 1920x720 before saving")
	if image != null and not image.is_empty() and image.get_size() == RESOLUTION:
		var output := _output_dir.path_join("bulwark_camera_views.png")
		_check(image.save_png(output) == OK, "production-camera strip saves")
		print("BULWARK_CAMERA_VIEWS_CAPTURE: ", output)
	_finish()


func _add_panel(row: HBoxContainer, label_text: StringName, cockpit: bool, distance: float) -> void:
	print("BULWARK_CAPTURE_STAGE: build ",label_text)
	var container := SubViewportContainer.new()
	container.custom_minimum_size = Vector2(PANEL_SIZE)
	container.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	container.size_flags_vertical = Control.SIZE_FILL
	container.stretch = false
	row.add_child(container)
	var viewport := SubViewport.new()
	viewport.size = PANEL_SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	container.add_child(viewport)
	_panels.append(viewport)
	var stage := Node3D.new()
	viewport.add_child(stage)
	_install_environment(stage)
	var ship := BULWARK_SCENE.instantiate() as BulwarkHeavyGunship
	stage.add_child(ship)
	_ships.append(ship)
	await process_frame
	await physics_frame
	ship.set(&"_landed", false)
	ship.set_piloted(true)
	if _lod_review and distance > 120.0:
		# Capture fixture only: retain the production default 14/32m range.
		ship.maximum_chase_camera_distance = distance
	ship.set_chase_camera_distance(distance)
	ship.set_cockpit_view(cockpit)
	for _frame in 24:
		await physics_frame
	var camera := viewport.get_camera_3d()
	_check(camera != null and camera == ship.get_camera() and camera.current
		and ((camera.name == &"CockpitCamera") == cockpit),
		"%s uses the production %s camera" % [label_text, "cockpit" if cockpit else "chase"])
	ship.update_whole_craft_lod_from_current_camera()
	if cockpit:
		_check_cockpit_clearance(ship)
	var overlay := CanvasLayer.new()
	viewport.add_child(overlay)
	var label := Label.new()
	label.text = label_text
	label.position = Vector2(18.0, 18.0)
	label.add_theme_color_override("font_color", Color("e8f3f5"))
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_font_size_override("font_size", 20)
	overlay.add_child(label)


func _watchdog_timeout() -> void:
	_check(false,"capture exceeded the independent 270-second inner watchdog")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	quit(1)


func _check_cockpit_clearance(ship: BulwarkHeavyGunship) -> void:
	var visual := ship.get_node(^"BulwarkHeavyGunshipVisual") as Node3D
	var cockpit := visual.get_node(^"CockpitInterior") as Node3D
	var slab := visual.get_node(^"ArmoredCentralSlab") as MeshInstance3D
	var nose := visual.get_node(^"ArmoredNose") as MeshInstance3D
	var spine := visual.get_node(^"CenterlineArmorSpine") as MeshInstance3D
	var floor := cockpit.get_node(^"CockpitFloor") as MeshInstance3D
	var rear_wall := cockpit.get_node(^"RearPressureWall") as MeshInstance3D
	var slab_bounds := slab.transform * slab.get_aabb()
	var nose_bounds := nose.transform * nose.get_aabb()
	var spine_bounds := spine.transform * spine.get_aabb()
	var floor_bounds := cockpit.transform * (floor.transform * floor.get_aabb())
	var rear_wall_bounds := cockpit.transform * (rear_wall.transform * rear_wall.get_aabb())
	_check(
		slab_bounds.end.y <= floor_bounds.position.y - 0.04
			and nose_bounds.end.y <= floor_bounds.position.y - 0.04,
		"the production slab and nose terminate below the physical cockpit floor"
	)
	_check(
		spine_bounds.position.z >= rear_wall_bounds.end.z + 0.4,
		"the dorsal spine terminates behind the cockpit rear pressure wall"
	)


func _install_environment(stage: Node3D) -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("050912")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("91a6ba")
	environment.ambient_light_energy = 0.62
	environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	world_environment.environment = environment
	stage.add_child(world_environment)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-46.0, -34.0, 0.0)
	key.light_energy = 1.8
	stage.add_child(key)


func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
		return
	_failures.append(message)
	push_error("FAIL: %s" % message)


func _finish() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _failures.is_empty():
		print("BULWARK_CAMERA_VIEWS_CAPTURE_OK")
		quit(0)
		return
	quit(1)
