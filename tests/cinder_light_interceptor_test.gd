extends SceneTree

const Interceptor := preload("res://scripts/ships/cinder_light_interceptor.gd")

class IsolatedFilesystem extends UserDataFilesystem:
	var files: Dictionary = {}

	func file_exists(path: String) -> bool:
		return files.has(path)

	func directory_exists(_path: String) -> bool:
		return false

	func ensure_parent_directory(_path: String) -> Error:
		return OK

	func read_bytes(path: String, maximum_bytes: int) -> Dictionary:
		if not files.has(path):
			return {"error": ERR_FILE_NOT_FOUND, "bytes": PackedByteArray()}
		var bytes := (files[path] as PackedByteArray).duplicate()
		return {
			"error": OK if bytes.size() <= maximum_bytes else ERR_FILE_CORRUPT,
			"bytes": bytes,
		}

	func write_bytes_and_flush(path: String, bytes: PackedByteArray) -> Error:
		files[path] = bytes.duplicate()
		return OK

	func remove_path(path: String) -> Error:
		if not files.has(path):
			return ERR_FILE_NOT_FOUND
		files.erase(path)
		return OK

	func rename_path(from_path: String, to_path: String) -> Error:
		if not files.has(from_path):
			return ERR_FILE_NOT_FOUND
		if files.has(to_path):
			return ERR_ALREADY_EXISTS
		files[to_path] = (files[from_path] as PackedByteArray).duplicate()
		files.erase(from_path)
		return OK


var _assertions := 0
var _failures: Array[String] = []


func _initialize() -> void:
	if "--whole-craft-lod-only" in OS.get_cmdline_user_args():
		await _test_whole_craft_lod()
		_finish()
		return
	var craft := Interceptor.new()
	root.add_child(craft)
	await process_frame
	_test_induction_cassettes(craft)
	_test_recessed_exhaust(craft)
	_test_fitted_canopy(craft)
	_test_formed_cockpit_walls(craft)
	await _test_armor_instance_finish(craft)
	var audit := craft.get_audit_report()
	_check(bool(audit.get("valid", false)), "the interceptor builds a valid collision and lifecycle contract")
	_check(audit.get("evidence_status", &"") == &"NEW" and not bool(audit.get("historically_supported", true)), "the interceptor makes no historical claim")
	_check(craft.get_cockpit_seat_anchor() != null and craft.get_boarding_marker() != null, "the interceptor exposes physical cockpit and boarding anchors")
	_check(bool(craft is HeroShip) and bool(audit.get("flight_authority", false)) and not bool(audit.get("combat_authority", true)) and not bool(audit.get("weapon_authority", true)), "HeroShip owns flight while the component adds no duplicate combat or weapon authority")
	_test_closed_cockpit_fairing(craft)
	_test_console_toggle_batch(craft)
	_test_console_key_batch(craft)
	_test_console_center_key_batch(craft)
	await _test_shared_damage_presentation(craft)
	craft.queue_free()
	await process_frame
	await _test_whole_craft_lod()
	_finish()


func _finish() -> void:
	if _failures.is_empty():
		print("PASS cinder_light_interceptor_test (%d assertions)" % _assertions)
		quit(0)
	else:
		for failure in _failures:
			push_error(failure)
		quit(1)


func _check(condition: bool, message: String) -> void:
	_assertions += 1
	if not condition:
		_failures.append(message)


func _test_closed_cockpit_fairing(craft: CinderLightInterceptor) -> void:
	var visual := craft.get_variant_visual_root()
	var hull := visual.get_node_or_null(^"HighVisibilityHull") as MeshInstance3D
	var fairing := visual.get_node_or_null(^"ClosedCockpitFairing") as MeshInstance3D
	var cockpit_floor := visual.get_node_or_null(
		^"CockpitInterior/CockpitFloor"
	) as MeshInstance3D
	var canopy := visual.get_node_or_null(^"Canopy") as MeshInstance3D
	var hull_bounds := (hull.transform * hull.mesh.get_aabb()).abs() if hull != null else AABB()
	var fairing_bounds := (fairing.transform * fairing.mesh.get_aabb()).abs() \
		if fairing != null else AABB()
	var floor_bounds := (cockpit_floor.transform * cockpit_floor.mesh.get_aabb()).abs() \
		if cockpit_floor != null else AABB()
	var canopy_bounds := (canopy.transform * canopy.mesh.get_aabb()).abs() \
		if canopy != null else AABB()
	_check(
		hull != null
		and fairing != null
		and cockpit_floor != null
		and canopy != null
		and fairing.mesh is ArrayMesh
		and fairing_bounds.size.x <= 3.55
		and is_equal_approx(fairing_bounds.position.z, -4.35)
		and is_equal_approx(fairing_bounds.end.z, 3.1)
		and fairing_bounds.position.y < hull_bounds.end.y
		and is_equal_approx(fairing_bounds.end.y, floor_bounds.position.y + 0.02)
		and fairing_bounds.intersects(canopy_bounds)
		and fairing.material_override == hull.material_override
		and fairing.layers == 1
		and fairing.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and fairing.get_child_count() == 0
		and bool(fairing.get_meta(&"visual_detail_only", false))
		and not bool(fairing.get_meta(&"gameplay_authority", true))
		and fairing.find_children("*", "CollisionObject3D", true, false).is_empty(),
		"one closed visual-only fairing joins the hull crown, canopy and cockpit floor without collision authority"
	)

	var cap_seated := true
	var fairing_points: PackedVector3Array = fairing.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for point in fairing_points:
		var at := fairing.transform * point
		if is_equal_approx(at.z, fairing_bounds.position.z):
			cap_seated = cap_seated and at.y < _skin_height(hull, at)
	_check(cap_seated, "the elongated fairing's forward cap remains buried inside the primary nose skin")
	var plate_seated := true
	var plate_exposed := true
	var plate_points: PackedVector3Array = canopy.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for point in plate_points:
		var at := canopy.transform * point
		var gap := at.y - _skin_height(fairing, at)
		if point.z > 0.0:
			plate_seated = plate_seated and gap >= -0.01 and gap <= 0.005
		else:
			plate_exposed = plate_exposed and gap > 0.025 and gap < 0.055
	_check(plate_seated and plate_exposed, "all four optical-plate underside corners seat in the formed ramp while its front face remains exposed")


func _skin_height(skin: MeshInstance3D, at: Vector3) -> float:
	var arrays := skin.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if indices.is_empty():
		for index in points.size():
			indices.append(index)
	var height := -INF
	for triangle in range(0, indices.size(), 3):
		var hit = Geometry3D.ray_intersects_triangle(
			Vector3(at.x, 8.0, at.z), Vector3.DOWN,
			skin.transform * points[indices[triangle]],
			skin.transform * points[indices[triangle + 1]],
			skin.transform * points[indices[triangle + 2]])
		if hit != null:
			height = maxf(height, hit.y)
	return height


func _test_console_toggle_batch(craft: CinderLightInterceptor) -> void:
	var cockpit := craft.get_variant_visual_root().get_node_or_null("CockpitInterior") as Node3D
	var batch := cockpit.get_node_or_null("CinderConsoleToggleBatch") as MultiMeshInstance3D if cockpit != null else null
	var authored_names := PackedStringArray()
	var authored_transforms: Array = []
	if batch != null:
		authored_names = batch.get_meta(&"authored_visual_names", PackedStringArray())
		authored_transforms = batch.get_meta(&"authored_instance_transforms", [])
	var expected_transforms: Array[Transform3D] = []
	for side in [-1.0, 1.0]:
		for toggle_index in 4:
			expected_transforms.append(Transform3D(
				Basis.from_euler(Vector3(0.0, 0.0, side * deg_to_rad(12.0))),
				Vector3(side * 0.82, 2.45, -0.72 + toggle_index * 0.2)
			))
	var transforms_match := authored_transforms.size() == expected_transforms.size()
	if transforms_match:
		for index in expected_transforms.size():
			if not (authored_transforms[index] as Transform3D).is_equal_approx(expected_transforms[index]):
				transforms_match = false
				break
	var material: StandardMaterial3D = null
	if batch != null and batch.multimesh != null and batch.multimesh.mesh != null:
		material = batch.multimesh.mesh.surface_get_material(0) as StandardMaterial3D
	var toggle_mesh_bounds := AABB(Vector3(-0.025, -0.045, -0.025), Vector3(0.05, 0.09, 0.05))
	var expected_bounds := AABB()
	for index in expected_transforms.size():
		var transformed := (expected_transforms[index] * toggle_mesh_bounds).abs()
		expected_bounds = transformed if index == 0 else expected_bounds.merge(transformed)
	_check(
		batch != null
		and batch.multimesh != null
		and batch.multimesh.instance_count == Interceptor.CONSOLE_TOGGLE_VISIBLE_COPIES
		and batch.multimesh.visible_instance_count == Interceptor.CONSOLE_TOGGLE_VISIBLE_COPIES
		and batch.multimesh.mesh.get_surface_count() == Interceptor.CONSOLE_TOGGLE_BATCH_SUBMISSIONS
		and Interceptor.CONSOLE_TOGGLE_LEGACY_SUBMISSIONS == 8,
		"eight cockpit-toggle copies reduce their exact 8 -> 1 structural submissions through one bounded batch"
	)
	_check(
		authored_names == PackedStringArray(Interceptor.CONSOLE_TOGGLE_NAMES)
		and transforms_match
		and bool(batch.get_meta(&"visual_detail_only", false))
		and cockpit.find_children("*ConsoleToggle*", "MeshInstance3D", false, false).is_empty(),
		"the visual-only batch retains all eight authored toggle identities and exact local transforms"
	)
	_check(
		material != null
		and material.albedo_color.is_equal_approx(Color("b9c4c1"))
		and is_equal_approx(material.metallic, 0.76)
		and is_equal_approx(material.roughness, 0.2)
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1
		and is_equal_approx(batch.extra_cull_margin, 0.0)
		and batch.multimesh.custom_aabb.is_equal_approx(expected_bounds),
		"toggle material, shadow, layers, and exact aggregate culling bounds are unchanged"
	)


func _test_console_key_batch(craft: CinderLightInterceptor) -> void:
	var cockpit := craft.get_variant_visual_root().get_node_or_null("CockpitInterior") as Node3D
	var batch := cockpit.get_node_or_null("CinderConsoleKeyBatch") as MultiMeshInstance3D if cockpit != null else null
	var authored_names := PackedStringArray()
	var authored_transforms: Array = []
	if batch != null:
		authored_names = batch.get_meta(&"authored_visual_names", PackedStringArray())
		authored_transforms = batch.get_meta(&"authored_instance_transforms", [])
	var expected_transforms: Array[Transform3D] = [
		Transform3D(Basis.IDENTITY, Vector3(-0.76, 2.41, -0.88)),
		Transform3D(Basis.IDENTITY, Vector3(-0.67, 2.41, -0.24)),
		Transform3D(Basis.IDENTITY, Vector3(0.76, 2.41, -0.88)),
		Transform3D(Basis.IDENTITY, Vector3(0.85, 2.41, -0.24)),
	]
	var transforms_match := authored_transforms.size() == expected_transforms.size()
	if transforms_match:
		for index in expected_transforms.size():
			if not (authored_transforms[index] as Transform3D).is_equal_approx(expected_transforms[index]):
				transforms_match = false
				break
	var material: StandardMaterial3D = null
	if batch != null and batch.multimesh != null and batch.multimesh.mesh != null:
		material = batch.multimesh.mesh.surface_get_material(0) as StandardMaterial3D
	var key_mesh_bounds := AABB(Vector3(-0.06, -0.0175, -0.06), Vector3(0.12, 0.035, 0.12))
	var expected_bounds := AABB()
	for index in expected_transforms.size():
		var transformed := (expected_transforms[index] * key_mesh_bounds).abs()
		expected_bounds = transformed if index == 0 else expected_bounds.merge(transformed)
	_check(
		batch != null
		and batch.multimesh != null
		and batch.multimesh.instance_count == Interceptor.CONSOLE_KEY_VISIBLE_COPIES
		and batch.multimesh.visible_instance_count == Interceptor.CONSOLE_KEY_VISIBLE_COPIES
		and batch.multimesh.mesh.get_surface_count() == Interceptor.CONSOLE_KEY_BATCH_SUBMISSIONS
		and Interceptor.CONSOLE_KEY_LEGACY_SUBMISSIONS == 4,
		"four cyan console-key copies reduce their exact 4 -> 1 structural submissions through one bounded batch"
	)
	_check(
		authored_names == PackedStringArray(Interceptor.CONSOLE_KEY_NAMES)
		and transforms_match
		and bool(batch.get_meta(&"visual_detail_only", false))
		and cockpit.get_node_or_null("PortConsoleKey00") == null
		and cockpit.get_node_or_null("PortConsoleKey02") == null
		and cockpit.get_node_or_null("StarboardConsoleKey00") == null
		and cockpit.get_node_or_null("StarboardConsoleKey02") == null
		and cockpit.get_node_or_null("PortConsoleKey01") == null
		and cockpit.get_node_or_null("StarboardConsoleKey01") == null,
		"the visual-only batch retains four authored key identities/transforms while the gold centre-key batch owns its separate family"
	)
	_check(
		material != null
		and material.albedo_color.is_equal_approx(Color("0a1820"))
		and is_equal_approx(material.metallic, 0.08)
		and is_equal_approx(material.roughness, 0.34)
		and material.emission.is_equal_approx(Color("48dbe2"))
		and is_equal_approx(material.emission_energy_multiplier, 0.85)
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1
		and batch.visible
		and not batch.ignore_occlusion_culling
		and is_equal_approx(batch.lod_bias, 1.0)
		and is_equal_approx(batch.extra_cull_margin, 0.0)
		and batch.multimesh.custom_aabb.is_equal_approx(expected_bounds),
		"cyan key material, shadow, layers, and exact aggregate culling bounds are unchanged"
	)


func _test_console_center_key_batch(craft: CinderLightInterceptor) -> void:
	var cockpit := craft.get_variant_visual_root().get_node_or_null("CockpitInterior") as Node3D
	var batch := cockpit.get_node_or_null("CinderConsoleCenterKeyBatch") as MultiMeshInstance3D if cockpit != null else null
	var authored_names := PackedStringArray()
	var authored_transforms: Array = []
	if batch != null:
		authored_names = batch.get_meta(&"authored_visual_names", PackedStringArray())
		authored_transforms = batch.get_meta(&"authored_instance_transforms", [])
	var expected_transforms: Array[Transform3D] = [
		Transform3D(Basis.IDENTITY, Vector3(-0.715, 2.41, -0.56)),
		Transform3D(Basis.IDENTITY, Vector3(0.805, 2.41, -0.56)),
	]
	var transforms_match := authored_transforms.size() == expected_transforms.size()
	if transforms_match:
		for index in expected_transforms.size():
			if not (authored_transforms[index] as Transform3D).is_equal_approx(expected_transforms[index]):
				transforms_match = false
				break
	var material: StandardMaterial3D = null
	if batch != null and batch.multimesh != null and batch.multimesh.mesh != null:
		material = batch.multimesh.mesh.surface_get_material(0) as StandardMaterial3D
	var key_mesh_bounds := AABB(Vector3(-0.06, -0.0175, -0.06), Vector3(0.12, 0.035, 0.12))
	var expected_bounds := AABB()
	for index in expected_transforms.size():
		var transformed := (expected_transforms[index] * key_mesh_bounds).abs()
		expected_bounds = transformed if index == 0 else expected_bounds.merge(transformed)
	_check(
		batch != null
		and batch.multimesh != null
		and batch.multimesh.instance_count == Interceptor.CONSOLE_CENTER_KEY_VISIBLE_COPIES
		and batch.multimesh.visible_instance_count == Interceptor.CONSOLE_CENTER_KEY_VISIBLE_COPIES
		and batch.multimesh.mesh.get_surface_count() == Interceptor.CONSOLE_CENTER_KEY_BATCH_SUBMISSIONS
		and Interceptor.CONSOLE_CENTER_KEY_LEGACY_SUBMISSIONS == 2,
		"two gold centre-key copies reduce their exact 2 -> 1 structural submissions through one bounded batch"
	)
	_check(
		authored_names == PackedStringArray(Interceptor.CONSOLE_CENTER_KEY_NAMES)
		and transforms_match
		and bool(batch.get_meta(&"visual_detail_only", false))
		and cockpit.find_children("*ConsoleKey*", "MeshInstance3D", false, false).is_empty(),
		"the visual-only batch retains both gold key identities and exact local transforms without leaving duplicate renderers"
	)
	_check(
		material != null
		and material.albedo_color.is_equal_approx(Color("f0b94d").darkened(0.68))
		and is_equal_approx(material.metallic, 0.16)
		and is_equal_approx(material.roughness, 0.28)
		and material.emission_enabled
		and material.emission.is_equal_approx(Color("f0b94d"))
		and is_equal_approx(material.emission_energy_multiplier, 0.9)
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1
		and batch.visible
		and not batch.ignore_occlusion_culling
		and is_equal_approx(batch.lod_bias, 1.0)
		and is_equal_approx(batch.extra_cull_margin, 0.0)
		and batch.multimesh.custom_aabb.is_equal_approx(expected_bounds),
		"gold key material, renderer policy, and exact aggregate culling bounds are unchanged"
	)


func _test_recessed_exhaust(craft: HeroShip) -> void:
	var visual: Node3D = craft.call("get_variant_visual_root")
	var port := visual.get_node("PortGuideVanes") as MultiMeshInstance3D
	var starboard := visual.get_node("StarboardGuideVanes") as MultiMeshInstance3D
	var hub := visual.get_node("PortThrustPlug") as MeshInstance3D
	var lip := visual.get_node("PortNozzleLip") as MeshInstance3D
	var annulus := visual.get_node("PortCombustorAnnulus") as MeshInstance3D
	var bell := visual.get_node("PortExhaustBell") as MeshInstance3D
	var opposite_bell := visual.get_node("StarboardExhaustBell") as MeshInstance3D
	_check(port.multimesh.mesh is ArrayMesh and port.multimesh.instance_count == 12
		and port.multimesh.mesh == starboard.multimesh.mesh and bell.mesh == opposite_bell.mesh,
		"formed bells and twelve curved stator vanes retain immutable mesh sharing across paired engines")
	var vane_bounds := port.transform * port.multimesh.mesh.get_aabb()
	var hub_bounds := hub.transform * hub.mesh.get_aabb()
	_check(vane_bounds.end.z < lip.position.z and hub_bounds.end.z < lip.position.z
		and vane_bounds.size.z > port.scale.z * 0.2,
		"thick stator airfoils and the turned hub remain recessed inside the open bell")
	_check(not (annulus.material_override as StandardMaterial3D).emission_enabled
		and not (hub.material_override as StandardMaterial3D).emission_enabled
		and port.get_script() == null and hub.get_script() == null,
		"unpowered machinery has a passive metallic finish and adds no engine-state controller")
	for node in [hub, annulus, bell, visual.get_node("PortChamberBack")]:
		_test_exhaust_surface(node.mesh, node.name)
	_test_exhaust_surface(port.multimesh.mesh, port.name)


func _test_exhaust_surface(mesh: ArrayMesh, label: String) -> void:
	var arrays := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT] if arrays[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var valid_frames := uv.size() == points.size() and normals.size() == points.size() and tangents.size() == points.size() * 4
	if valid_frames:
		for index in points.size():
			var tangent := Vector3(tangents[index * 4], tangents[index * 4 + 1], tangents[index * 4 + 2])
			valid_frames = valid_frames and uv[index].is_finite() and tangent.is_finite() \
				and is_equal_approx(tangent.length(), 1.0) and absf(tangent.dot(normals[index])) < 0.001 \
				and is_equal_approx(absf(tangents[index * 4 + 3]), 1.0)
	_check(valid_frames, label + " has complete finite orthonormal UV/tangent frames")
	var valid_triangles := not indices.is_empty() and indices.size() % 3 == 0
	var valid_uv := uv.size() == points.size()
	for offset in range(0, indices.size(), 3):
		var a := indices[offset]
		var b := indices[offset + 1]
		var c := indices[offset + 2]
		valid_triangles = valid_triangles and (points[b] - points[a]).cross(points[c] - points[a]).length_squared() > 0.000000000001
		if valid_uv:
			valid_uv = absf((uv[b] - uv[a]).cross(uv[c] - uv[a])) > 0.00000001
	_check(valid_triangles and valid_uv, label + " has no collapsed geometric or UV triangles, including cap poles")


func _test_induction_cassettes(craft: Node3D) -> void:
	var valid := true
	for tag in ["InductionDuct", "InductionMouth/Intake"]:
		var port: MeshInstance3D
		var starboard: MeshInstance3D
		if tag.contains("/"):
			port = craft.find_child("PortInductionMouth", true, false).get_node("IntakeFrame")
			starboard = craft.find_child("StarboardInductionMouth", true, false).get_node("IntakeFrame")
		else:
			port = craft.find_child("PortInductionDuctFrame", true, false)
			starboard = craft.find_child("StarboardInductionDuctFrame", true, false)
		valid = valid and port != null and starboard != null and port.mesh == starboard.mesh and port.mesh.surface_get_material(0) == null
		if port != null:
			var prefix := String(port.name).trim_suffix("Frame")
			var vanes := port.get_parent().get_node(prefix + "Vanes") as MeshInstance3D
			var back := port.get_parent().get_node(prefix + "Recess") as MeshInstance3D
			valid = valid and vanes != null and back != null and vanes.position == port.position and back.position.is_equal_approx(port.position + Vector3(0, 0.025, 0))
	_check(valid, "paired roof and forward induction cassettes share their fitted material-free stocks and recessed backing")
	_check(craft.find_children("*Louver*", "MeshInstance3D", true, false).is_empty(), "formed induction assemblies replace all twenty isolated louver bars")


func _test_fitted_canopy(craft: HeroShip) -> void:
	var hinge := craft.get_variant_visual_root().get_node("CanopyHinge") as Node3D
	var glass := hinge.get_node("CanopyGlass") as MeshInstance3D
	var vertices: PackedVector3Array = glass.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var upper_only := true
	for index in range(0, vertices.size(), 3):
		var normal := (vertices[index + 2] - vertices[index]).cross(vertices[index + 1] - vertices[index]).normalized()
		upper_only = upper_only and normal.y > -0.95
	var pillar := hinge.get_node("PortCanopyNoseFrame") as MeshInstance3D
	var broad_pillar := true
	var sampled := false
	for vertex: Vector3 in pillar.mesh.get_faces():
		var point := hinge.position + pillar.transform * vertex
		if point.y > 2.90 and point.y < 3.45:
			sampled = true
			broad_pillar = broad_pillar and absf(point.x) > 1.025
	_check(upper_only and sampled and broad_pillar and bool(glass.get_meta("upper_pressure_enclosure", false)),
		"the fitted windscreen keeps pillars outside the forward instrument view and has no glass floor")
	var attached_keepers := true
	for side in ["Port", "Starboard"]:
		var keeper := hinge.get_node(side + "CanopyLatchHook") as MeshInstance3D
		var bounds := keeper.transform * keeper.mesh.get_aabb()
		attached_keepers = attached_keepers and bounds.end.y > 0.10 and bounds.position.y <= -0.119 and bounds.size.x > 0.30
	_check(attached_keepers, "both moving latch keepers reach from the lower lid rails to the retained striker contacts")
	var glass_stock := glass.mesh
	craft.set_canopy_open(true, 0.0)
	_check(hinge.rotation.x > 1.0 and glass.mesh == glass_stock and glass.is_visible_in_tree(),
		"the common functional hinge opens the complete fitted upper lid")
	craft.set_canopy_open(false, 0.0)


func _test_formed_cockpit_walls(craft: HeroShip) -> void:
	var visual := craft.get_variant_visual_root()
	var cockpit := visual.get_node("CockpitInterior")
	var fairing := visual.get_node("ClosedCockpitFairing") as MeshInstance3D
	var names := ["PortSidewall", "StarboardSidewall", "ForwardPressureWall", "RearPressureWall"]
	var contact_points := [Vector3(-1.54, 0, -0.555), Vector3(1.54, 0, -0.555), Vector3(0, 0, -2.45), Vector3(0, 0, 1.32)]
	var triangles := 0
	for index in names.size():
		var wall := cockpit.get_node(names[index]) as MeshInstance3D
		_check(wall.mesh is ArrayMesh and wall.mesh.get_surface_count() == 1 and wall.mesh.surface_get_material(0) == null,
			"formed cockpit armor keeps one surface per existing owner and no material in shared geometry")
		_check(wall.material_override == fairing.material_override and wall.get_child_count() == 0,
			"formed cockpit armor uses the owning craft finish with no additional scene or collision nodes")
		var faces := wall.mesh.get_faces()
		triangles += faces.size() / 3
		var levels: Dictionary = {}
		var contact := Vector3.INF
		for vertex in faces:
			var at := wall.transform * vertex
			levels[snappedf(at.y, 0.001)] = true
			if absf(at.x - contact_points[index].x) < 0.001 and absf(at.z - contact_points[index].z) < 0.001:
				if at.y < contact.y: contact = at
		_check(levels.size() >= 9, "armor has a substantial rolled profile below the retained seal land")
		var height := -INF
		var skin_faces := fairing.mesh.get_faces()
		for triangle in range(0, skin_faces.size(), 3):
			var hit = Geometry3D.ray_intersects_triangle(Vector3(contact.x, 8, contact.z), Vector3.DOWN,
				fairing.transform * skin_faces[triangle], fairing.transform * skin_faces[triangle + 1], fairing.transform * skin_faces[triangle + 2])
			if hit != null: height = maxf(height, hit.y)
		_check(is_finite(height) and height - contact.y > 0.025 and height - contact.y < 0.045,
			"the emitted armor toe seats inside actual fairing triangles, including the widest cheek and fore/aft center")
	_check(triangles <= 600, "four formed wall owners stay within 600 triangles and four submissions")


func _test_armor_instance_finish(craft: HeroShip) -> void:
	var second := Interceptor.new()
	root.add_child(second)
	await process_frame
	var first_wall := craft.get_variant_visual_root().get_node("CockpitInterior/PortSidewall") as MeshInstance3D
	var second_cockpit := second.get_variant_visual_root().get_node("CockpitInterior") as Node3D
	var original_finish := first_wall.material_override
	var alternate_finish := StandardMaterial3D.new()
	alternate_finish.albedo_color = Color.RED
	# Exercise the populated geometry cache with a different owner's finish.
	preload("res://scripts/ships/cinder_cockpit_armor_shell.gd").install(second_cockpit, alternate_finish, &"light_interceptor", 1.54, [])
	var second_wall := second_cockpit.get_node("PortSidewall") as MeshInstance3D
	_check(first_wall.mesh == second_wall.mesh and first_wall.material_override == original_finish
		and second_wall.material_override == alternate_finish and second_wall.mesh.surface_get_material(0) == null,
		"two live craft share armor geometry while retaining independent finish ownership")
	second.queue_free()
	await process_frame


## Phase 6 fleet damage/repair/recovery coverage for the shared presentation.
##
## This craft is composed from script by its production binding rather than
## instanced from a `scenes/ships/*.tscn`, so it used to raise none of the shared
## channels a player sees on every authored craft. It now attaches the same
## `scenes/effects/hero_damage_presentation.tscn`, and this drives the whole
## lifecycle through it: staged hull sparks, engine smoke and engine-failure
## sparks on this hull's own anchors, the damage and engine-failure practicals,
## the localized rig the shared `component_damage_*` seam routes, the degraded
## engine exhaust grade, the reduced-flash impact clamp, a destruction burst
## detached out of the craft, and a regeneration that clears every one of them.
func _test_shared_damage_presentation(craft: CinderLightInterceptor) -> void:
	var presentation := craft.get_damage_presentation()
	_check(
		presentation != null,
		"the interceptor carries the fleet's shared damage presentation"
	)
	if presentation == null:
		return
	var sparks := presentation.get_node_or_null(^"DamageSparks") as CPUParticles3D
	var engine_sparks := presentation.get_node_or_null(^"EngineFailureSparks") as CPUParticles3D
	var smoke := presentation.get_node_or_null(^"EngineSmoke") as CPUParticles3D
	var warning := presentation.get_node_or_null(^"DamageWarningLight") as OmniLight3D
	var engine_light := presentation.get_node_or_null(^"EngineFailureLight") as OmniLight3D
	_check(
		presentation.get_script() == load("res://scripts/effects/hero_damage_presentation.gd")
		and presentation.spark_anchor.is_equal_approx(CinderLightInterceptor.DAMAGE_SPARK_ANCHOR)
		and presentation.smoke_anchor.is_equal_approx(CinderLightInterceptor.DAMAGE_SMOKE_ANCHOR)
		and presentation.warning_anchor.is_equal_approx(CinderLightInterceptor.DAMAGE_WARNING_ANCHOR)
		and presentation.destruction_debris_count == CinderLightInterceptor.DAMAGE_DEBRIS_COUNT
		and sparks != null and engine_sparks != null and smoke != null
		and warning != null and engine_light != null
		and sparks.position.is_equal_approx(CinderLightInterceptor.DAMAGE_SPARK_ANCHOR)
		and smoke.position.is_equal_approx(CinderLightInterceptor.DAMAGE_SMOKE_ANCHOR)
		and engine_sparks.position.is_equal_approx(CinderLightInterceptor.DAMAGE_SMOKE_ANCHOR)
		and warning.position.is_equal_approx(CinderLightInterceptor.DAMAGE_WARNING_ANCHOR)
		and engine_light.position.is_equal_approx(CinderLightInterceptor.DAMAGE_SMOKE_ANCHOR),
		"the shared rig anchors its spark, smoke, warning and engine channels on this hull's own geometry"
	)
	_check(
		not sparks.emitting and not smoke.emitting and not engine_sparks.emitting
		and is_zero_approx(warning.light_energy)
		and is_zero_approx(engine_light.light_energy)
		and not warning.shadow_enabled and not engine_light.shadow_enabled
		and presentation.get_live_world_effect_count() == 0
		and presentation.get_status() == &"healthy",
		"an undamaged craft draws none of those channels and casts no extra shadow"
	)

	craft.set_physics_process(false)
	craft.set("_landed", false)
	craft.set("_engine_state", HeroShip.ENGINE_ONLINE)
	craft.call("_sync_damage_presentation")

	# Damaged: hull sparks and the amber damage practical, plus one world impact.
	craft.apply_damage(
		craft.maximum_hull * 0.45,
		craft.to_global(CinderLightInterceptor.DAMAGE_SPARK_ANCHOR),
		Vector3.UP
	)
	await process_frame
	await process_frame
	_check(
		presentation.get_status() == &"damaged"
		and sparks.emitting and sparks.visible
		and presentation.is_alarm_active()
		and warning.light_energy > 0.0
		and presentation.get_live_world_effect_count() == 1
		and not smoke.emitting,
		"damage raises the hull sparks and the damage warning light with one impact burst"
	)

	# Critical: engine smoke, engine-failure sparks and the cyan failure practical.
	craft.apply_damage(
		craft.maximum_hull * 0.35,
		craft.to_global(CinderLightInterceptor.DAMAGE_SMOKE_ANCHOR),
		Vector3.UP
	)
	await process_frame
	await process_frame
	_check(
		presentation.get_status() == &"critical"
		and smoke.emitting and smoke.visible
		and engine_sparks.emitting and engine_sparks.visible
		and presentation.is_engine_failure_active()
		and engine_light.light_energy > 0.0
		and presentation.get_engine_power_multiplier() < 1.0,
		"critical damage raises engine smoke, engine-failure sparks and the degraded engine cue"
	)

	# The already-authoritative component roster drives the localized rig and the
	# static exhaust grade; neither is decided here.
	var model := craft.get_component_damage()
	var engine_anchor := _component_local_position(
		craft, ShipComponentDamage.COMPONENT_ENGINE_BAY
	)
	var guard := 0
	while model.get_component_state(ShipComponentDamage.COMPONENT_ENGINE_BAY) \
			< ShipComponentDamage.ComponentState.FAILED and guard < 4:
		model.record_damage(craft.maximum_hull * 2.0, engine_anchor)
		guard += 1
	craft.call("_sync_component_damage", 0.01)
	craft.call("_sync_engine_visuals_immediately")
	await process_frame
	var rig := presentation.get_node_or_null(
		"ComponentDamage_%s" % String(ShipComponentDamage.COMPONENT_ENGINE_BAY)
	) as Node3D
	var exhaust := craft.get_engine_exhaust_damage_presentation_profile()
	var visible_plumes := 0
	for plume_value in craft.get("_engine_glows") as Array:
		if is_instance_valid(plume_value) and (plume_value as MeshInstance3D).visible:
			visible_plumes += 1
	_check(
		rig != null
		and rig.position.is_equal_approx(engine_anchor)
		and presentation.get_failed_component_effect_ids().has(
			ShipComponentDamage.COMPONENT_ENGINE_BAY
		)
		and exhaust.get("stage") == &"failed"
		and visible_plumes == 0
		and not bool(exhaust.get("flashing", true))
		and not bool(exhaust.get("gameplay_authority", true)),
		"a failed engine bay shows the shared localized rig and puts out this craft's real plumes"
	)

	# Reduced flash: whatever intensity the caller resolved, the impact practical
	# is clamped to 1.6x peak and from there only decays, and the core only ever
	# expands and fades inside its authored band. There is no pulse in it.
	var world_effects_before: Dictionary = {}
	for existing in root.get_children():
		world_effects_before[existing.get_instance_id()] = true
	presentation.present_impact(craft.global_position, Vector3.UP, 4.0)
	var impact := _impact_effect_added_since(world_effects_before)
	var impact_flash := impact.get_node_or_null(^"ImpactFlash") as MeshInstance3D \
		if impact != null else null
	var impact_light := impact.get_node_or_null(^"ImpactLight") as OmniLight3D \
		if impact != null else null
	var peak_energy := impact_light.light_energy if impact_light != null else -1.0
	var previous_energy := peak_energy
	var previous_transparency := impact_flash.transparency if impact_flash != null else 0.0
	var decays_without_pulsing := impact_light != null and impact_flash != null
	for _flash_step in 8:
		await process_frame
		if not is_instance_valid(impact_light) or not is_instance_valid(impact_flash):
			break
		if impact_light.light_energy > previous_energy + 0.0001 \
				or impact_flash.transparency < previous_transparency - 0.0001 \
				or impact_flash.scale.x > HeroDamagePresentation.IMPACT_FLASH_MAXIMUM_SCALE * 1.22 + 0.0001 \
				or impact_light.omni_range > HeroDamagePresentation.IMPACT_LIGHT_MAXIMUM_RANGE + 0.0001:
			decays_without_pulsing = false
		previous_energy = impact_light.light_energy
		previous_transparency = impact_flash.transparency
	_check(
		impact_flash != null and impact_light != null
		and is_equal_approx(peak_energy, 5.2 * 1.6)
		and decays_without_pulsing
		and previous_energy < peak_energy
		and not impact_light.shadow_enabled
		and impact_flash.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"the shared impact practical stays inside the reduced-flash clamp and only decays at any intensity"
	)

	# Destruction: the burst and its debris detach out of the craft so a hidden or
	# recycled hull cannot drag them along.
	craft.apply_damage(craft.maximum_hull * 2.0, craft.global_position, Vector3.UP)
	await process_frame
	await process_frame
	var destruction := presentation.get_destruction_effect_root()
	var debris := 0
	if destruction != null:
		for child in destruction.get_children():
			if str(child.name).begins_with("HeroHullDebris"):
				debris += 1
	_check(
		craft.is_destroyed()
		and destruction != null
		and not craft.is_ancestor_of(destruction)
		and debris == CinderLightInterceptor.DAMAGE_DEBRIS_COUNT
		and presentation.get_status() == &"destroyed",
		"destruction detaches the shared burst out of the craft with its full debris count"
	)

	# Regeneration: the berth's reuse path clears every channel it raised.
	var reset := craft.reset_for_reuse(craft.global_transform)
	await process_frame
	await process_frame
	_check(
		bool(reset.get("accepted", false))
		and presentation.get_status() == &"healthy"
		and not sparks.emitting and not smoke.emitting and not engine_sparks.emitting
		and is_zero_approx(warning.light_energy)
		and is_zero_approx(engine_light.light_energy)
		and presentation.get_destruction_effect_root() == null
		and presentation.get_live_world_effect_count() == 0
		and presentation.get_active_component_effect_count() == 0
		and presentation.get_node_or_null(
			"ComponentDamage_%s" % String(ShipComponentDamage.COMPONENT_ENGINE_BAY)
		) == null,
		"regeneration clears every damage, component, and destruction channel it raised"
	)


func _component_local_position(ship: HeroShip, component_id: StringName) -> Vector3:
	for component in ship.get_component_damage_report().get("components", []) as Array:
		if StringName((component as Dictionary).get("id", &"")) == component_id:
			return (component as Dictionary).get("local_position", Vector3.ZERO) as Vector3
	return Vector3.ZERO


## The shared presentation detaches its impacts into the scene-tree root by
## design, and a colliding sibling there is renamed by the engine, so the burst
## one call raised is found as the root child that was not there before it.
func _impact_effect_added_since(before: Dictionary) -> Node3D:
	for candidate in root.get_children():
		if before.has(candidate.get_instance_id()):
			continue
		if candidate is Node3D and candidate.get_node_or_null(^"ImpactLight") != null:
			return candidate as Node3D
	return null


## Component distance/camera staging below is disclosed source coverage. It is
## neither ordinary movement, a restart nor native hardware qualification.
func _test_whole_craft_lod() -> void:
	var probe: Node = Interceptor.new()
	var has_api: bool = probe.has_method("get_whole_craft_lod_snapshot") and probe.has_method("update_whole_craft_lod")
	probe.free()
	_check(has_api, "whole-craft LOD API exists before the fixture makes its first call")
	if not has_api:
		return
	var store: UserDataStore = UserDataStore.new("memory://light-lod.json", IsolatedFilesystem.new())
	_check(bool(store.load().get("accepted", false)), "isolated Light LOD Main store opens")
	var game: GameFlow = (load("res://scenes/main.tscn") as PackedScene).instantiate() as GameFlow
	_check(game.configure_runtime_settings_persistence(store, "memory://light-lod.cfg"), "one production Main receives isolated persistence")
	root.add_child(game)
	for _frame in 3:
		await process_frame
	await physics_frame
	var craft: CinderLightInterceptor
	for candidate: HeroShip in game.get_flyable_ships():
		if candidate is CinderLightInterceptor:
			craft = candidate as CinderLightInterceptor
	_check(craft != null, "production fleet owns the actual Light interceptor")
	if craft == null:
		game.queue_free()
		await process_frame
		return
	craft.set_process(false)
	craft.set_physics_process(false)
	var berth: ShipBerth = game.world.get_berth_node(craft.get_home_berth_id()) as ShipBerth
	_check(berth != null and berth.get_occupant() == craft and berth.get_reservation_owner() == craft \
		and StringName(craft.get_telemetry().get("engine_state", &"")) == HeroShip.ENGINE_OFFLINE \
		and craft.get_component_damage().get_worst_integrity() == 1.0 \
		and not (game.get("_regeneration_pending") as Dictionary).has(craft.get_instance_id()),
		"quiet healthy OFFLINE production Light holds its settled home lease")
	var camera: Camera3D = Camera3D.new()
	camera.name = "ComponentDistanceCamera"
	game.add_child(camera)
	camera.global_position = craft.get_variant_visual_root().global_position + Vector3(10, 0, 0)
	camera.make_current()
	craft.call(&"update_whole_craft_lod", 0.0)
	var visual: Node3D = craft.get_variant_visual_root()
	var far: Node3D = visual.get_node("WholeCraftFar") as Node3D
	var close_census: Dictionary = _lod_independent_close_census(craft)
	var far_census: Dictionary = _lod_count_meshes(far.find_children("*", "GeometryInstance3D", true, false))
	var snapshot: Dictionary = (craft.call(&"get_whole_craft_lod_snapshot") as Dictionary)
	_check(snapshot.close_static == close_census and snapshot.far_static == far_census \
		and int(far_census.triangles) * 4 <= int(close_census.triangles) \
		and int(far_census.submissions) <= int(close_census.submissions),
		"actual complete exterior surface/instance budget close=%s far=%s cached=%s" % [close_census, far_census, snapshot])
	_check(not far.find_children("*", "MeshInstance3D", true, false).is_empty() \
		and far.find_children("*", "CollisionObject3D", true, false).is_empty() \
		and far.find_children("*", "CollisionShape3D", true, false).is_empty(),
		"far root contains actual static geometry and no collision/interaction authority")
	for required: String in ["HighVisibilityHull", "ClosedCockpitFairing", "RapidResponseWing", "AftRecognitionFin",
			"PortIntakeShoulder", "StarboardIntakeShoulder", "PortEngineBoom", "StarboardEngineBoom",
			"PortOpenExhaustBell", "StarboardOpenExhaustBell", "PortOpenCannonBore", "StarboardOpenCannonBore",
			"FarSpeedRails", "FarWingtipBlades"]:
		_check(far.has_node(NodePath(required)), "complete far representation retains " + required)
	for side: String in ["Port", "Starboard"]:
		_check(_lod_open_axis(far.get_node(side + "OpenExhaustBell") as MeshInstance3D) \
			and _lod_open_axis(far.get_node(side + "OpenCannonBore") as MeshInstance3D),
			"far %s bell/cannon mouths retain unobstructed axial openings" % side)
	for epoch in 2:
		var authority: Dictionary = _lod_authority_snapshot(game, craft, berth)
		for sample: Array in [[0.0, "close"], [100.0, "close"], [120.0, "close"], [120.001, "far"],
				[120.0, "far"], [110.0, "far"], [100.0, "far"], [99.999, "close"]]:
			craft.call(&"update_whole_craft_lod", float(sample[0]))
			var state: Dictionary = (craft.call(&"get_whole_craft_lod_snapshot") as Dictionary)
			_check(state.selected == sample[1] and bool(state.renderer_complete) \
				and _lod_selection_complete(craft, far, str(sample[1])),
				"epoch%d atomic selected roots at %s: %s" % [epoch, sample[0], state])
			var after_authority: Dictionary = _lod_authority_snapshot(game, craft, berth)
			_check(after_authority == authority,
				"epoch%d distance%s retains exact authority, paths, resources and child counts; changed=%s" % [epoch, sample[0], _lod_changed_fields(authority, after_authority)])
		for invalid: float in [-1.0, INF, -INF, NAN]:
			var before: Dictionary = (craft.call(&"get_whole_craft_lod_snapshot") as Dictionary)
			craft.call(&"update_whole_craft_lod", invalid)
			_check((craft.call(&"get_whole_craft_lod_snapshot") as Dictionary) == before, "invalid distance %s leaves the complete selection state unchanged" % invalid)
		if epoch == 0:
			var resources: Dictionary = _lod_resource_snapshot(craft)
			root.remove_child(game)
			await process_frame
			root.add_child(game)
			await process_frame
			await physics_frame
			camera.make_current()
			_check(_lod_resource_snapshot(craft) == resources, "retained Main re-entry preserves every mesh/material/node resource and local path")
			_check(game.get_flyable_ships().has(craft) and berth.get_occupant() == craft,
				"retained Main re-entry restores the same real craft registry and settled berth")
			print("CINDER_LIGHT_LOD_REENTRY_BASELINE source=%s stream=%s" % [game.combat_authority.get_source_id(craft), craft.get_local_input_source().get_stream_id()])
	# Actual viewport camera positions, rather than supplied distances.
	camera.global_position = visual.global_position + Vector3(121, 0, 0)
	craft.call(&"update_whole_craft_lod")
	_check((craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).selected == "far" \
		and is_equal_approx(float((craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).actual_distance), 121.0),
		"actual viewport camera separation selects far")
	camera.global_position = visual.global_position + Vector3(99, 0, 0)
	craft.call(&"update_whole_craft_lod")
	_check((craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).selected == "close", "actual viewport camera return selects close")
	var cockpit: Camera3D = craft.get("_cockpit_camera") as Camera3D
	cockpit.make_current()
	craft.call(&"update_whole_craft_lod", 500.0)
	_check((craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).override == "cockpit_camera" \
		and (craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).selected == "close", "actual own CockpitCamera forces close")
	camera.name = "CockpitCamera"
	camera.make_current()
	craft.call(&"update_whole_craft_lod", 500.0)
	_check((craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).selected == "far" \
		and (craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).override == "", "unrelated camera with cockpit name cannot force close")
	_test_lod_passive_observer(game, craft)
	await _test_lod_boarding_overrides(game, craft)
	_test_lod_shared_and_parent_visibility(craft)
	if _failures.is_empty():
		print("CINDER_LIGHT_WHOLE_CRAFT_LOD_OK close=%s far=%s" % [close_census, far_census])
	game.queue_free()
	await process_frame


func _lod_independent_close_census(craft: CinderLightInterceptor) -> Dictionary:
	var nodes: Array[Node] = []
	var roster: Array = craft.get("_whole_lod_renderers") as Array
	var actual_ids: Dictionary = {}
	for renderer: Node3D in roster:
		_check(not actual_ids.has(renderer.get_instance_id()), "static selection membership has no duplicate renderer")
		actual_ids[renderer.get_instance_id()] = true
	var cockpit: Node3D = craft.get("_cockpit_root") as Node3D
	var canopy: Node3D = craft.get("_canopy_pivot") as Node3D
	for node: Node in craft.get_variant_visual_root().find_children("*", "GeometryInstance3D", true, false):
		if cockpit.is_ancestor_of(node) or canopy.is_ancestor_of(node) \
				or str(node.name).contains("CanopyHinge") or str(node.name).ends_with("MuzzleLens") \
				or node.name in ["Canopy", "EngineDamageBeaconLens", "PortEnginePlume", "StarboardEnginePlume"] \
				or craft.get_variant_visual_root().get_node("WholeCraftFar").is_ancestor_of(node):
			continue
		_check(actual_ids.has(node.get_instance_id()), "complete static close membership includes %s" % node.get_path())
		nodes.append(node)
	return _lod_count_meshes(nodes)


func _lod_count_meshes(nodes: Array[Node]) -> Dictionary:
	var triangles: int = 0
	var submissions: int = 0
	var instances: int = 0
	for node: Node in nodes:
		var mesh: Mesh
		var copies: int = 1
		if node is MeshInstance3D:
			mesh = (node as MeshInstance3D).mesh
		elif node is MultiMeshInstance3D:
			var multi: MultiMesh = (node as MultiMeshInstance3D).multimesh
			mesh = multi.mesh
			copies = multi.instance_count if multi.visible_instance_count < 0 else multi.visible_instance_count
		if mesh == null or copies == 0 or not (node as Node3D).visible \
				or (node as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		instances += copies
		submissions += mesh.get_surface_count()
		for surface in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(surface)
			var indices: Variant = arrays[Mesh.ARRAY_INDEX]
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var count: int = (indices as PackedInt32Array).size() if indices != null and not (indices as PackedInt32Array).is_empty() else vertices.size()
			triangles += floori(float(count) / 3.0) * copies
	return {"triangles": triangles, "submissions": submissions, "instances": instances}


func _lod_selection_complete(craft: CinderLightInterceptor, far: Node3D, selected: String) -> bool:
	for node: Node in far.find_children("*", "GeometryInstance3D", true, false):
		if not (node as Node3D).visible or (node as Node3D).is_visible_in_tree() != (selected == "far"):
			return false
	var originals: Dictionary = craft.get("_whole_lod_original_visibility") as Dictionary
	for node: Node3D in craft.get("_whole_lod_renderers") as Array:
		var wanted: bool = bool(originals[node.get_instance_id()]) and selected == "close"
		if node.visible != wanted:
			return false
	return far.visible == (selected == "far")


func _lod_open_axis(renderer: MeshInstance3D) -> bool:
	for surface in renderer.mesh.get_surface_count():
		var arrays: Array = renderer.mesh.surface_get_arrays(surface)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		if indices.is_empty():
			for index in points.size():
				indices.append(index)
		for index in range(0, indices.size(), 3):
			var hit: Variant = Geometry3D.ray_intersects_triangle(Vector3(0, 0, 2), Vector3.FORWARD,
				points[indices[index]], points[indices[index + 1]], points[indices[index + 2]])
			if hit != null:
				return false
	return true


func _lod_resource_snapshot(craft: CinderLightInterceptor) -> Dictionary:
	var result: Dictionary = {}
	for node: Node in craft.find_children("*", "", true, false):
		var entry: Array = [node.get_instance_id(), node.get_child_count()]
		if node is MeshInstance3D:
			var renderer: MeshInstance3D = node as MeshInstance3D
			entry.append(renderer.mesh.get_instance_id() if renderer.mesh != null else 0)
			entry.append(renderer.material_override.get_instance_id() if renderer.material_override != null else 0)
			entry.append(renderer.material_overlay.get_instance_id() if renderer.material_overlay != null else 0)
			if renderer.mesh != null:
				for surface in renderer.mesh.get_surface_count():
					var finish: Material = renderer.mesh.surface_get_material(surface)
					var override: Material = renderer.get_surface_override_material(surface)
					entry.append([finish.get_instance_id() if finish != null else 0, override.get_instance_id() if override != null else 0])
		elif node is MultiMeshInstance3D:
			var renderer: MultiMeshInstance3D = node as MultiMeshInstance3D
			entry.append([renderer.multimesh.get_instance_id(), renderer.multimesh.mesh.get_instance_id(), renderer.multimesh.instance_count])
		result[str(craft.get_path_to(node))] = entry
	return result


func _lod_authority_snapshot(game: GameFlow, craft: CinderLightInterceptor, berth: ShipBerth) -> Dictionary:
	var collisions: Dictionary = {}
	for node: Node in craft.find_children("*", "", true, false):
		if node is CollisionShape3D:
			var shape: CollisionShape3D = node as CollisionShape3D
			collisions[str(craft.get_path_to(shape))] = [shape.get_instance_id(), shape.shape.get_instance_id(), shape.disabled, shape.transform]
		elif node is CollisionObject3D:
			var body: CollisionObject3D = node as CollisionObject3D
			collisions[str(craft.get_path_to(body))] = [body.get_instance_id(), body.get_rid().get_id(), body.collision_layer, body.collision_mask, body.transform]
	var area: ShipBoardingArea = craft.get_node_or_null("ShipBoardingArea") as ShipBoardingArea
	var source: ShipCommandSource = craft.get_local_input_source()
	return {"main": game.get_instance_id(), "world": game.world.get_instance_id(), "player": game.player.get_instance_id(),
		"craft": craft.get_instance_id(), "definition": craft.ship_definition.get_instance_id(),
		"rid": craft.get_rid().get_id(), "layers": craft.collision_layer, "mask": craft.collision_mask,
		"pose": craft.global_transform, "collisions": collisions, "children": craft.get_child_count(),
		"seat": [craft.get_pilot_seat_anchor().get_instance_id(), craft.get_pilot_seat_anchor().global_transform],
		"boarding": [craft.get_boarding_marker().get_instance_id(), craft.get_boarding_entry_transform()], "exit": craft.get_exit_transform(),
		"claim": area.get("_reservation_token") if area != null else null,
		"network_claim": (game.get("_network_client_boarding_claim") as Dictionary).duplicate(true),
		"registry": game.world.get_berth_ids(), "berth": berth.get_instance_id(), "occupant": berth.get_occupant(),
		"reservation": berth.get_reservation_owner(), "reserved_id": berth.get_reserved_ship_id(),
		"ledger": craft.get_component_damage().get_ledger_snapshot(),
		"weapon": (craft.get("_weapon_definition") as Resource).get_instance_id(), "source": game.combat_authority.get_source_id(craft),
		"combat_sequence": game.combat_authority.get_last_submitted_sequence(craft),
		"command_source": (craft.get("_command_source") as Node).get_instance_id(), "stream": source.get_stream_id(),
		"resources": _lod_resource_snapshot(craft)}


func _test_lod_passive_observer(game: GameFlow, craft: CinderLightInterceptor) -> void:
	var observer: Node = (load("res://scripts/diagnostics/native_sortie_observer.gd") as Script).new() as Node
	observer.set("_game", game)
	observer.set("_player", game.player)
	observer.set("_full_sandbox", true)
	observer.set("_crash_surface", {"fixture": true})
	var initial: Dictionary = {str(craft.get_ship_id()): {"pose": craft.global_transform, "tuning": observer.call("_craft_tuning", craft)}}
	observer.set("_fleet_initial", initial)
	var authority: Dictionary = _lod_authority_snapshot(game, craft, game.world.get_berth_node(craft.get_home_berth_id()))
	craft.call(&"update_whole_craft_lod", 0.0)
	var live: Dictionary = observer.call("_sandbox_observation") as Dictionary
	_check(live.fleet[str(craft.get_ship_id())].whole_craft_lod.selected == "close", "native full observer reads current Light LOD")
	craft.call(&"update_whole_craft_lod", 500.0)
	var cached: Dictionary = observer.call("_sandbox_observation") as Dictionary
	_check(not bool(cached.fleet[str(craft.get_ship_id())].details_current) \
		and cached.fleet[str(craft.get_ship_id())].whole_craft_lod.selected == "far", "inactive native fleet cache refreshes current Light selection")
	observer.set("_full_sandbox", false)
	craft.call(&"update_whole_craft_lod", 0.0)
	var compact: Dictionary = observer.call("_sandbox_observation") as Dictionary
	_check(compact.fleet[str(craft.get_ship_id())].whole_craft_lod.selected == "close" \
		and _lod_authority_snapshot(game, craft, game.world.get_berth_node(craft.get_home_berth_id())) == authority,
		"compact native observer remains fresh and all reads preserve authority/resources")
	observer.free()


func _test_lod_boarding_overrides(game: GameFlow, craft: CinderLightInterceptor) -> void:
	craft.set_physics_process(true)
	game.boarding_motion_time = 0.10
	game.disembarking_motion_time = 0.10
	game.canopy_motion_time = 0.10
	game.player.force_recovery_to_on_foot(craft.get_boarding_entry_transform())
	game.player.set_camera_active(true)
	game.call("_board_ship", craft)
	var boarding_seen: bool = false
	for _frame in 180:
		if not bool(game.get("_transition_busy")):
			break
		craft.call(&"update_whole_craft_lod", 500.0)
		var state: Dictionary = (craft.call(&"get_whole_craft_lod_snapshot") as Dictionary)
		boarding_seen = true
		_check(state.selected == "close" and not str(state.override).is_empty(), "production boarding full canopy/motion handoff forces close: %s" % state)
		await physics_frame
	_check(boarding_seen and game.player.is_seated_at(craft.get_pilot_seat_anchor()) \
		and game.get_active_ship() == craft, "real production boarding completes at this Light seat")
	craft.set_cockpit_view(false)
	craft.get_camera().make_current()
	game.call("_disembark_ship_to_exterior", craft)
	var chase_open_seen: bool = false
	var after_exit_seen: bool = false
	for _frame in 180:
		if not bool(game.get("_transition_busy")):
			break
		craft.call(&"update_whole_craft_lod", 500.0)
		var state: Dictionary = (craft.call(&"get_whole_craft_lod_snapshot") as Dictionary)
		chase_open_seen = chase_open_seen or get_root().get_camera_3d() == craft.get_camera()
		after_exit_seen = after_exit_seen or int(game.player.get("_embodiment_state")) == PlayerController.EmbodimentState.ON_FOOT
		_check(state.selected == "close" and state.override == "boarding_transition", "production disembark opening/arc/post-exit closing forces close: %s" % state)
		await physics_frame
	_check(chase_open_seen and after_exit_seen and not game.player.is_seated(), "real disembark covers own chase opening and physical exit before canopy close")
	craft.set_physics_process(false)
	game.player.get_camera().make_current()
	craft.call(&"update_whole_craft_lod", 500.0)
	_check((craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).selected == "far" \
		and (craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).override == "", "finished handoff returns to distance without stale boarding state")
	# Light currently has no ordinary walking-cabin journey. Stage the exact
	# current Main/craft/Player first-person identity to exercise this consumer.
	game.phase = GameFlow.Phase.IN_FLIGHT_CABIN
	game.set("_cabin_ship", craft)
	game.player.global_position = craft.get_variant_visual_root().to_global(Vector3(0, 2.0, -0.5))
	game.player.set_camera_view_mode(PlayerController.CameraViewMode.FIRST_PERSON)
	craft.call(&"update_whole_craft_lod", 500.0)
	_check((craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).selected == "close" \
		and (craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).override == "aboard_first_person", "staged actual aboard Player first-person camera forces close")
	game.player.global_position = craft.global_position + Vector3(50, 0, 0)
	craft.call(&"update_whole_craft_lod", 500.0)
	_check((craft.call(&"get_whole_craft_lod_snapshot") as Dictionary).selected == "far", "cached cabin identity cannot force close after Player leaves this craft")
	game.set("_cabin_ship", null)
	game.phase = GameFlow.Phase.APPROACH_SHIP


func _lod_changed_fields(before: Dictionary, after: Dictionary) -> Array[String]:
	var fields: Array[String] = []
	for key: Variant in before:
		if before[key] != after.get(key):
			if key in ["resources", "collisions"]:
				for path: Variant in before[key]:
					if before[key][path] != (after[key] as Dictionary).get(path):
						fields.append("%s/%s: %s -> %s" % [key, path, before[key][path], (after[key] as Dictionary).get(path)])
			else:
				fields.append("%s: %s -> %s" % [key, before[key], after.get(key)])
	return fields


func _test_lod_shared_and_parent_visibility(craft: CinderLightInterceptor) -> void:
	var visual: Node3D = craft.get_variant_visual_root()
	var far: Node3D = visual.get_node("WholeCraftFar") as Node3D
	craft.set_canopy_open(true, 0.0)
	var pivot: Node3D = craft.get("_canopy_pivot") as Node3D
	var open_pose: Transform3D = pivot.transform
	var engine_at: Vector3 = _component_local_position(craft, ShipComponentDamage.COMPONENT_ENGINE_BAY)
	craft.apply_damage(craft.maximum_hull * 0.1, craft.to_global(engine_at), craft.global_basis.z)
	craft.apply_damage(craft.maximum_hull * 0.1, craft.to_global(engine_at), craft.global_basis.z)
	var beacon: MeshInstance3D = craft.get("_engine_damage_beacon_lens") as MeshInstance3D
	var retained_shared: Array[Node3D] = [pivot, beacon]
	for plume: Node3D in craft.get("_engine_glows") as Array:
		retained_shared.append(plume)
	var shared_state: Array = []
	for node: Node3D in retained_shared:
		shared_state.append([node.get_instance_id(), node.visible, node.transform])
	for distance: float in [0.0, 121.0, 99.0]:
		craft.call(&"update_whole_craft_lod", distance)
		for index in retained_shared.size():
			var node: Node3D = retained_shared[index]
			_check([node.get_instance_id(), node.visible, node.transform] == shared_state[index],
				"LOD retains shared dynamic node %s at distance%s" % [node.name, distance])
	_check(beacon.visible and beacon.scale == craft.ENGINE_DAMAGE_BEACON_FAILED_SCALE and pivot.transform == open_pose,
		"failed beacon and actually open shared canopy survive both representations")
	craft.call(&"update_whole_craft_lod", 121.0)
	_check((far.get_node("HighVisibilityHull") as Node3D).is_visible_in_tree(), "far hull is actually active before parent-bank/suppression checks")
	var original_bank: Vector3 = visual.rotation
	visual.rotation.z += 0.2
	_check(far.global_basis.is_equal_approx(visual.global_basis) and far.global_position.is_equal_approx(visual.global_position),
		"far presentation inherits the same visual-bank transform as the actual close craft")
	visual.visible = false
	_check(not (far.get_node("HighVisibilityHull") as Node3D).is_visible_in_tree() \
		and not (visual.get_node("HighVisibilityHull") as Node3D).is_visible_in_tree() \
		and not pivot.is_visible_in_tree() and not beacon.is_visible_in_tree(),
		"existing destruction/reuse visual-root hiding covers both complete hulls and shared presentation")
	visual.visible = true
	visual.rotation = original_bank
