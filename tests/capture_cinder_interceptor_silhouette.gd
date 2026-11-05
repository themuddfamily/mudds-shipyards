extends SceneTree

## Stable gameplay-distance presentation capture for the NEW Cinder light
## interceptor. It compares nominal and existing failed engine-bay state through
## the production damage entry; the harness owns only its evidence camera and
## lighting, not flight, collision, boarding, weapons, handling, or berth fit.

const Interceptor := preload("res://scripts/ships/cinder_light_interceptor.gd")
const ShipComponentDamageType := preload("res://scripts/combat/ship_component_damage.gd")
const RESOLUTION := Vector2i(1600, 900)


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var label := OS.get_environment("MUDDS_CINDER_INTERCEPTOR_CAPTURE_LABEL")
	if label.is_empty():
		label = "current"
	var output_dir := "res://artifacts/cinder_interceptor_silhouette/%s" % label
	var whole_lod: bool = "--whole-craft-lod" in OS.get_cmdline_user_args()
	if whole_lod:
		for argument: String in OS.get_cmdline_user_args():
			if argument.begins_with("--output="):
				output_dir = argument.trim_prefix("--output=")
		if not output_dir.is_absolute_path():
			push_error("whole-craft capture requires --output=<absolute-dir>")
			quit(1)
			return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))

	root.size = RESOLUTION
	var stage := Node3D.new()
	stage.name = "CinderInterceptorCaptureStage"
	root.add_child(stage)

	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("071018")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("718ba3")
	environment.ambient_light_energy = 0.48
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	stage.add_child(world_environment)

	var key := DirectionalLight3D.new()
	key.light_color = Color("fff0d5")
	key.light_energy = 2.4
	key.rotation_degrees = Vector3(-38.0, -32.0, 0.0)
	stage.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.light_color = Color("6fc8ff")
	rim.light_energy = 0.72
	rim.rotation_degrees = Vector3(-10.0, 150.0, 0.0)
	stage.add_child(rim)

	var nominal := Interceptor.new() as CinderLightInterceptor
	nominal.name = "NominalCinderLightInterceptor"
	nominal.position = Vector3(-4.4, 0.0, 0.0)
	stage.add_child(nominal)
	nominal.set_process(false)
	nominal.set_physics_process(false)
	var failed := Interceptor.new() as CinderLightInterceptor
	failed.name = "FailedEngineBayCinderLightInterceptor"
	failed.position = Vector3(4.4, 0.0, 0.0)
	stage.add_child(failed)
	failed.set_process(false)
	failed.set_physics_process(false)

	var camera := Camera3D.new()
	camera.name = "GameplayDistanceChaseCamera"
	camera.fov = 42.0
	camera.near = 0.1
	camera.far = 160.0
	camera.position = Vector3(14.5, 8.5, 27.0)
	camera.look_at_from_position(camera.position, Vector3(0.0, 0.35, 0.8), Vector3.UP)
	camera.current = true
	stage.add_child(camera)

	for _frame in 4:
		await process_frame
	var engine_position := _component_local_position(failed, ShipComponentDamageType.COMPONENT_ENGINE_BAY)
	var damage_per_hit := failed.maximum_hull * 0.1
	failed.apply_damage(damage_per_hit, failed.to_global(engine_position), failed.global_basis.z)
	failed.apply_damage(damage_per_hit, failed.to_global(engine_position), failed.global_basis.z)
	for _frame in 4:
		await process_frame
	if whole_lod:
		await _capture_whole_craft_lod(nominal, failed, camera, output_dir)
		return
	var image := root.get_texture().get_image()
	var path := "%s/gameplay_distance_nominal_vs_failed_engine_bay.png" % output_dir
	var save_error := image.save_png(ProjectSettings.globalize_path(path))
	if save_error != OK:
		push_error("Cinder interceptor silhouette capture failed to save: %s" % error_string(save_error))
		quit(1)
		return
	print("CINDER_INTERCEPTOR_SILHOUETTE_CAPTURE %s" % path)
	quit(0)


func _component_local_position(ship: HeroShip, component_id: StringName) -> Vector3:
	for component in ship.get_component_damage_report().get("components", []) as Array:
		if StringName((component as Dictionary).get("id", &"")) == component_id:
			return (component as Dictionary).get("local_position", Vector3.ZERO) as Vector3
	return Vector3.ZERO


## Opt-in component views extend this existing capture owner. They retain its
## 1600x900 stage/settings/camera and disclose supplied distances; these are not
## ordinary cameras or a new High/full-HD qualification route.
func _capture_whole_craft_lod(nominal: CinderLightInterceptor, failed: CinderLightInterceptor,
		camera: Camera3D, output_dir: String) -> void:
	var crafts: Array[CinderLightInterceptor] = [nominal, failed]
	var pivot_ids: Array[int] = []
	var beacon_ids: Array[int] = []
	var closed_pivots: Array[Transform3D] = []
	var stable_resources: Array[Dictionary] = []
	for craft: CinderLightInterceptor in crafts:
		if not craft.has_method("get_whole_craft_lod_snapshot") or not craft.has_method("update_whole_craft_lod"):
			push_error("Light whole-craft capture requires actual production LOD API")
			quit(1)
			return
		var pivot := craft.get("_canopy_pivot") as Node3D
		var beacon := craft.get("_engine_damage_beacon_lens") as MeshInstance3D
		pivot_ids.append(pivot.get_instance_id())
		beacon_ids.append(beacon.get_instance_id())
		closed_pivots.append(pivot.transform)
		stable_resources.append(_whole_capture_resources(craft))
	for view: Array in [["close", 0.0, false], ["far", 121.0, false], ["return_close", 99.0, false],
			["open_canopy_far", 121.0, true], ["open_canopy_return_close", 99.0, true]]:
		for craft: CinderLightInterceptor in crafts:
			craft.set_canopy_open(bool(view[2]), 0.0)
			craft.update_whole_craft_lod(float(view[1]))
		for _frame in 3:
			await process_frame
		var states: Array[Dictionary] = []
		for index in crafts.size():
			var craft := crafts[index]
			var state := craft.get_whole_craft_lod_snapshot()
			var pivot := craft.get("_canopy_pivot") as Node3D
			var beacon := craft.get("_engine_damage_beacon_lens") as MeshInstance3D
			var wanted := "far" if float(view[1]) > 120.0 else "close"
			var actual_open: bool = not pivot.transform.is_equal_approx(closed_pivots[index])
			var valid: bool = state.selected == wanted and bool(state.renderer_complete) \
				and pivot.get_instance_id() == pivot_ids[index] and pivot.is_visible_in_tree() \
				and actual_open == bool(view[2]) \
				and beacon.get_instance_id() == beacon_ids[index] and beacon.visible == (index == 1) \
				and beacon.scale.is_equal_approx(craft.ENGINE_DAMAGE_BEACON_FAILED_SCALE if index == 1 else craft.ENGINE_DAMAGE_BEACON_NOMINAL_SCALE) \
				and _whole_capture_resources(craft) == stable_resources[index] \
				and int(state.far_static.triangles) * 4 <= int(state.close_static.triangles) \
				and int(state.far_static.submissions) <= int(state.close_static.submissions)
			if not valid:
				push_error("whole-craft capture view=%s craft=%s state=%s pivot=%s expected_open=%s beacon_visible=%s scale=%s" % [view[0], craft.name, state, pivot.transform, view[2], beacon.visible, beacon.scale])
				quit(1)
				return
			state["canopy_pivot_id"] = pivot.get_instance_id()
			state["canopy_transform"] = str(pivot.global_transform)
			state["beacon_id"] = beacon.get_instance_id()
			state["beacon_visible"] = beacon.visible
			state["beacon_scale"] = str(beacon.scale)
			states.append(state)
		var path := output_dir.path_join("whole_craft_%s_nominal_vs_failed.png" % view[0])
		var image := root.get_texture().get_image()
		var error := image.save_png(ProjectSettings.globalize_path(path))
		if error != OK:
			push_error("whole-craft capture save failed: %s" % error_string(error))
			quit(1)
			return
		print("CINDER_LIGHT_LOD_CAPTURE_FRAME " + JSON.stringify({"view": view[0], "path": path,
			"width": image.get_width(), "height": image.get_height(), "camera_id": camera.get_instance_id(),
			"camera_transform": str(camera.global_transform), "fov": camera.fov, "states": states}))
	print("CINDER_LIGHT_WHOLE_LOD_CAPTURE_OK")
	quit(0)


func _whole_capture_resources(craft: CinderLightInterceptor) -> Dictionary:
	var result: Dictionary = {}
	for node: Node in craft.find_children("*", "GeometryInstance3D", true, false):
		if node is MeshInstance3D:
			var renderer := node as MeshInstance3D
			result[str(craft.get_path_to(node))] = [node.get_instance_id(), renderer.mesh.get_instance_id(),
				renderer.material_override.get_instance_id() if renderer.material_override != null else 0,
				renderer.material_overlay.get_instance_id() if renderer.material_overlay != null else 0]
		elif node is MultiMeshInstance3D:
			var renderer := node as MultiMeshInstance3D
			result[str(craft.get_path_to(node))] = [node.get_instance_id(), renderer.multimesh.get_instance_id(), renderer.multimesh.mesh.get_instance_id()]
	return result
