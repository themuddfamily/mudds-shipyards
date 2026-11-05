extends SceneTree

const Ship := preload("res://scripts/ships/bulwark_heavy_gunship.gd")

var _checks := 0
var _failures := 0
var _root: Node3D


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	_root = Node3D.new()
	_root.name = "BulwarkHeavyGunshipTestRoot"
	root.add_child(_root)
	var ship := Ship.new() as HeroShip
	_check(ship != null, "Bulwark component instantiates without a berth or world scene")
	if ship == null:
		_finish()
		return
	_root.add_child(ship)
	await process_frame
	await physics_frame
	await physics_frame

	_test_definition_and_evidence(ship)
	_test_physical_crew_contract(ship)
	_test_walkable_cabin_contract(ship)
	_test_fitted_canopy(ship)
	_test_collision_and_authority_audit(ship)
	_test_base_lifecycle(ship)
	_test_whole_craft_lod_switches(ship as BulwarkHeavyGunship)
	await _test_whole_craft_lod_cameras(ship as BulwarkHeavyGunship)
	_test_shared_lod_presentation(ship as BulwarkHeavyGunship)
	_root.remove_child(ship)
	ship.free()
	await _test_retained_main_lod()
	_finish()


func _test_definition_and_evidence(ship: HeroShip) -> void:
	var definition := ship.get_ship_definition()
	_check(definition != null and definition.is_definition_valid(), "Bulwark owns a valid ShipDefinition")
	if definition == null:
		return
	_check(definition.get_ship_id() == &"bulwark_heavy_gunship", "definition exposes a stable Bulwark ID")
	_check(definition.get_role() == "Heavy gunship", "definition declares the heavy gunship role")
	_check(definition.evidence_status == ShipDefinition.EvidenceStatus.NEW, "definition uses EvidenceStatus.NEW")
	_check(definition.get_evidence_status_id() == &"new", "definition publishes the new evidence status")
	_check(definition.evidence_references.is_empty(), "new design has no historical evidence references")
	_check(not definition.is_historical_claim(), "new design does not make a historical claim")
	_check("no historical" in definition.evidence_notes, "definition explicitly limits historical claims")
	var evidence: Dictionary = ship.call("get_bulwark_evidence_report")
	_check(str(evidence.get("evidence_scope", "")) == "original_modern_design", "evidence scope is original modern design")
	_check(not bool(evidence.get("authenticated_geometry", true)), "evidence report denies authenticated geometry")
	_check(not bool(evidence.get("historical_claim", true)), "evidence report denies historical claims")
	_check((evidence.get("creator_supported", PackedStringArray()) as PackedStringArray).is_empty(), "evidence report has no creator-supported facts")
	_check((evidence.get("modern_original", PackedStringArray()) as PackedStringArray).size() >= 3, "evidence report inventories original design choices")


func _test_physical_crew_contract(ship: HeroShip) -> void:
	var pilot := ship.get_pilot_seat_anchor()
	_check(pilot != null and pilot.get_meta("crew_role", &"") == &"pilot", "inherited physical cockpit seat remains the pilot role")
	_check(pilot != null and pilot.get_meta("seat_type", &"") == &"physical", "pilot seat is a physical ship-local anchor")
	var boarding := ship.get_node_or_null("BoardingPoint") as Marker3D
	_check(boarding != null and boarding.position.is_finite(), "boarding point is a finite ship-local marker")
	var boarding_area := ship.get_node_or_null("BulwarkBoardingArea") as Area3D
	_check(boarding_area != null and boarding_area.get_child_count() == 1 and boarding_area.get_child(0) is CollisionShape3D, "boarding interaction has a physical volume")
	var contract: Dictionary = ship.call("get_gunner_station_role_contract")
	_check(contract.get("role", &"") == &"gunner", "gunner station publishes the gunner role")
	_check(contract.get("seat_type", &"") == &"physical", "gunner role uses a physical seat anchor")
	_check(contract.get("seat") == ship.call("get_gunner_station_anchor"), "gunner contract returns its stable anchor")
	_check(contract.get("authority_owner", &"") == &"LiveCombatAuthority.resolve_hitscan", "gunner contract delegates weapon resolution to LiveCombatAuthority")
	_check(not bool(contract.get("visual_only_weapon_fit", true)), "gunner fit participates only through the shared combat authority")


func _test_walkable_cabin_contract(ship: HeroShip) -> void:
	var cabin := ship.get_in_flight_cabin_report()
	_check(bool(cabin.get("supported", false)), "Bulwark offers a genuinely supported sealed walkable cabin")
	if not bool(cabin.get("supported", false)):
		return
	var frame := cabin.get("frame") as MovingInteriorFrame
	var stand := cabin.get("stand_transform") as Transform3D
	var bounds := cabin.get("local_bounds") as AABB
	_check(is_instance_valid(frame) and frame.get_moving_frame() == ship
		and bounds.has_point(ship.to_local(stand.origin)),
		"Bulwark cabin exposes its exact live moving frame and bounded supported standing pose")
	var actor := preload("res://scenes/player/player.tscn").instantiate() as PlayerController
	var capsule := (actor.get_node("PlayerCollision") as CollisionShape3D).shape as CapsuleShape3D
	_check(is_equal_approx(capsule.height, 1.94) and is_equal_approx(capsule.radius, 0.38),
		"cabin clearance uses the ordinary authored Player capsule without shrinking it")
	var clear := true
	var space := ship.get_world_3d().direct_space_state
	for x in [-0.67, -0.62, -0.57, -0.55]:
		for z in [-0.90, -0.20, 0.50]:
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = capsule
			query.margin = actor.safe_margin
			query.collision_mask = PhysicsLayers.SHIP
			query.transform = Transform3D(ship.global_basis, ship.global_transform * Vector3(x, 1.33 + 0.97, z))
			var hits := space.intersect_shape(query)
			if not hits.is_empty():
				print("BULWARK_CLEARANCE_HIT: x=", x, " z=", z, " collider=", hits[0].collider)
				var capsule_bounds := AABB(Vector3(x - 0.38, 1.33, z - 0.38), Vector3(0.76, 1.94, 0.76))
				for descendant in ship.get_node("BulwarkHeavyGunshipVisual/CockpitInterior").find_children("*", "MeshInstance3D", true, false):
					var mesh_node := descendant as MeshInstance3D
					var local := ship.global_transform.affine_inverse() * mesh_node.global_transform
					var mesh_bounds := local * mesh_node.get_aabb()
					if mesh_bounds.intersects(capsule_bounds):
						print("BULWARK_CAPSULE_NEAR_MESH: ", mesh_node.name, " bounds=", mesh_bounds)

			clear = clear and hits.is_empty()
	var sweep := PhysicsShapeQueryParameters3D.new()
	sweep.shape = capsule
	sweep.margin = actor.safe_margin
	sweep.collision_mask = PhysicsLayers.SHIP
	sweep.transform = Transform3D(ship.global_basis, ship.global_transform * Vector3(-0.62, 2.30, 0.50))
	sweep.motion = ship.global_basis * Vector3(0.0, 0.0, -1.40)
	var travelled := space.cast_motion(sweep)
	_check(clear and travelled.size() == 2 and is_equal_approx(travelled[0], 1.0),
		"full capsule and safe margin clear sealed canopy and physical furniture across the whole bounded aisle")
	var floor_query := PhysicsRayQueryParameters3D.create(stand.origin + ship.global_basis.y * 0.2,
		stand.origin - ship.global_basis.y * 0.5, PhysicsLayers.SHIP)
	var hit := space.intersect_ray(floor_query)
	_check(hit.get("collider") == ship and is_equal_approx(ship.to_local(hit.position).y, Ship.CABIN_FLOOR_Y),
		"the authored recessed floor is supported by the existing hull body")
	var gunner_route := [Vector3(-0.62, 1.33, 0.40), Vector3(-0.62, 1.33, 1.80),
		Vector3(1.25, 1.33, 1.80), Vector3(1.25, 1.33, 0.65)]
	var route_clear := true
	for leg in range(gunner_route.size() - 1):
		var route_query := PhysicsShapeQueryParameters3D.new()
		route_query.shape = capsule
		route_query.margin = actor.safe_margin
		route_query.collision_mask = PhysicsLayers.SHIP
		route_query.transform = Transform3D(ship.global_basis,
			ship.global_transform * (gunner_route[leg] + Vector3.UP * 0.97))
		route_query.motion = ship.global_basis * (gunner_route[leg + 1] - gunner_route[leg])
		var route_travel := space.cast_motion(route_query)
		var leg_clear := route_travel.size() == 2 and is_equal_approx(route_travel[0], 1.0)
		if not leg_clear:
			print("BULWARK_GUNNER_ROUTE_BLOCKED: leg=", leg, " fraction=", route_travel)
		route_clear = route_clear and leg_clear
	var route_supported := true
	for point: Vector3 in gunner_route:
		var root_point := ship.global_transform * point
		var ray := PhysicsRayQueryParameters3D.create(root_point + ship.global_basis.y * 0.1,
			root_point - ship.global_basis.y * 0.5, PhysicsLayers.SHIP)
		var support := space.intersect_ray(ray)
		route_supported = route_supported and support.get("collider") == ship \
			and absf(ship.to_local(support.get("position", Vector3.INF)).y - Ship.CABIN_FLOOR_Y) < 0.001
	_check(route_clear and route_supported, "ordinary full-size standing capsule traverses a connected hull-supported aisle-to-gunner approach")
	var role := ship.call("get_gunner_station_role_contract") as Dictionary
	_check(role.get("vessel_id") == ship.get_ship_id() and role.get("seat_id") == Ship.GUNNER_SEAT_ID
		and role.get("frame") == frame and role.get("seat") == ship.call("get_gunner_station_anchor")
		and (role.entry_transform as Transform3D).origin.is_equal_approx(ship.global_transform * Ship.GUNNER_APPROACH_LOCAL_ORIGIN)
		and (role.exit_transform as Transform3D).is_equal_approx(role.entry_transform),
		"gunner role exposes the exact existing seat/frame and physically verified approach without creating a ledger")
	var envelope := AABB()
	var initialized := false
	for shape: CollisionShape3D in ship.find_children("*", "CollisionShape3D", false, false):
		if not shape.shape is BoxShape3D:
			continue
		var box := shape.shape as BoxShape3D
		var stock := shape.transform * AABB(-box.size * 0.5, box.size)
		envelope = envelope.merge(stock) if initialized else stock
		initialized = true
	_check(initialized and envelope.is_equal_approx(AABB(Vector3(-5.8, -0.53, -5.15), Vector3(11.6, 3.43, 10.8))),
		"the compound cabin passage preserves the exact original hull collision envelope")
	actor.free()
	var skin := ship.get("_cabin_pressure_body") as StaticBody3D
	var skin_parent := skin.get_parent()
	skin_parent.remove_child(skin)
	_check(not ship.get_in_flight_cabin_report().supported, "withdrawn physical pressure skin refuses cabin support")
	skin_parent.add_child(skin)
	_check(ship.get_in_flight_cabin_report().supported, "the exact restored skin re-enables its existing cabin report")
	var skin_shape := skin.get_child(0) as CollisionShape3D
	skin.remove_child(skin_shape)
	_check(not ship.get_in_flight_cabin_report().supported, "a missing actual skin shape safely withdraws support")
	skin.add_child(skin_shape)
	_check(ship.get_in_flight_cabin_report().supported, "restoring the exact physical shape restores cabin availability")



func _test_collision_and_authority_audit(ship: HeroShip) -> void:
	var visual := ship.get_node_or_null("BulwarkHeavyGunshipVisual") as Node3D
	_check(visual != null and visual.get_node_or_null("ArmoredCentralSlab") is MeshInstance3D, "armored central slab is a real visual mesh")
	_test_armored_shoulder_batch(visual)
	_test_identity_band_batch(visual)
	_test_cockpit_console_key_mesh_sharing(visual)
	_test_navigation_lamp_mesh_sharing(visual)
	_test_engine_housing_batch(visual)
	_test_gun_pod_housing_batch(visual)
	_test_service_cassettes(visual)
	_test_cockpit_pressure_transition(visual)
	_test_cockpit_armor_tub(visual)
	_test_primary_armor_landings(visual)
	var audit: Dictionary = ship.call("get_bulwark_audit_report")
	_check(bool(audit.get("valid", false)), "fully constructed Bulwark passes its public audit")
	_check(int(audit.get("collision_shape_count", 0)) >= 3, "audit sees the armored collision envelope")
	_check(audit.get("silhouette_role", &"") == &"armored_broad_shoulders", "audit records the differentiated armored silhouette")
	_check(audit.get("color_role", &"") == &"gunmetal_amber", "audit records the differentiated color role")
	_check(audit.get("combat_authority", &"") == &"HeroShip", "audit preserves one combat authority")
	_check(audit.get("lifecycle_authority", &"") == &"HeroShip", "audit preserves one lifecycle authority")
	_check(not bool(audit.get("world_or_berth_registered", true)), "component remains unregistered with world and berth")
	_check(not bool(ship.get_meta("authenticated_historical_silhouette", true)), "root metadata denies historical silhouette authentication")


func _test_cockpit_pressure_transition(visual: Node3D) -> void:
	var fairing := visual.get_node("CockpitPressureTransition") as MeshInstance3D
	var floor := visual.get_node("CockpitInterior/CockpitFloor") as MeshInstance3D
	var fairing_bounds := fairing.transform * fairing.get_aabb()
	var floor_bounds := (floor.get_parent() as Node3D).transform * (floor.transform * floor.get_aabb())
	_check(fairing.mesh is ArrayMesh and fairing.mesh.get_surface_count() == 1,
		"formed cockpit fairing remains one static render surface")
	_check(is_equal_approx(_armor_surface_height(floor, Vector2(0.5, 0.0)), 1.99)
		and fairing_bounds.end.y >= 1.87 and fairing_bounds.end.y <= 1.89,
		"pressure crown meets the retained floor underside without entering the cabin")
	_check(fairing_bounds.position.z < floor_bounds.position.z
		and fairing_bounds.end.z > 1.075,
		"retained pressure fairing supports the original pilot deck before the hull-supported vestibule")
	_check(fairing_bounds.size.x < 3.7 and fairing_bounds.position.y <= 1.33,
		"rolled pressure shoulders narrow the former plinth and remain seated inside the deck")


func _test_cockpit_armor_tub(visual: Node3D) -> void:
	var fairing := visual.get_node("CockpitPressureTransition") as MeshInstance3D
	var seated := true
	var samples := 0
	var triangles := 0
	for wall_name in ["PortSidewall", "StarboardSidewall", "ForwardPressureWall", "RearPressureWall"]:
		var wall := visual.get_node("CockpitInterior/" + wall_name) as MeshInstance3D
		_check(wall.mesh is ArrayMesh and wall.mesh.get_surface_count() == 1,
			wall_name + " keeps one existing renderer and one formed armor surface")
		var vertices := wall.mesh.get_faces()
		triangles += vertices.size() / 3
		print("BULWARK_PORTAL_WALL: ", wall_name, " triangles=", vertices.size() / 3)
		for vertex in vertices:
			if not is_equal_approx(vertex.y, 1.40): continue
			var point := wall.transform * vertex
			var height := _armor_surface_height(fairing, Vector2(point.x, point.z))
			if not height > point.y + 0.01:
				print("BULWARK_PORTAL_FOOT: ", wall_name, " ", point, " support=", height)
			seated = seated and height > point.y + 0.01
			samples += 1
		var side_wall: bool = wall_name.ends_with("Sidewall")
		var supported := true
		for t in [0.05, 0.5, 0.95]:
			var point: Vector2
			var expected_height: float
			if side_wall:
				point = Vector2(-1.145 if wall_name == "PortSidewall" else 1.08, lerpf(-2.15, 1.05, t))
				expected_height = 2.41
			else:
				point = Vector2(lerpf(-1.0, 1.0, t), -2.05 if wall_name == "ForwardPressureWall" else 0.94)
				expected_height = 2.525 if wall_name == "ForwardPressureWall" else 2.605
			var portal: bool = (wall_name == "StarboardSidewall" and point.y >= -0.85) \
				or (wall_name == "RearPressureWall" and ((point.x > -1.10 and point.x < -0.12) or point.x > 0.70))
			var height := _armor_surface_height(wall, point)
			supported = supported and (not is_finite(height) if portal else is_equal_approx(height, expected_height))
		_check(supported, wall_name + " retains its support plane outside the actual full-height service portal")
		var bounds := wall.get_aabb()
		_check((is_equal_approx(bounds.position.x, -1.50) and is_equal_approx(bounds.end.x, -1.10)) if wall_name == "PortSidewall" else (bounds.size.x > (1.90 if wall_name == "RearPressureWall" else 2.4) if not side_wall else bounds.size.x > 0.50),
			wall_name + " has a substantial lower armor flare")
	_check(seated and samples > 20, "all emitted lower tub feet embed in actual pressure-fairing triangles")
	_check(triangles <= 208, "four formed tub walls stay within 208 triangles")
	for x in [-0.95, 0.0, 0.95]:
		for z in [-1.94, -0.55, 0.81]:
			var cabin_clear := true
			for wall_name in ["PortSidewall", "StarboardSidewall", "ForwardPressureWall", "RearPressureWall"]:
				var wall := visual.get_node("CockpitInterior/" + wall_name) as MeshInstance3D
				cabin_clear = cabin_clear and not is_finite(_armor_surface_height(wall, Vector2(x, z)))
			_check(cabin_clear, "formed walls leave the retained cabin floor open at " + str(Vector2(x, z)))


## Sample the actual triangle skin: an unchanged AABB would not detect a
## curved crown closing the service recess or lifting armor into the cabin.
func _test_primary_armor_landings(visual: Node3D) -> void:
	var nose := visual.get_node("ArmoredNose") as MeshInstance3D
	var pocket_clear := true
	var pocket_lips_seated := true
	for z in [-5.2, -4.325, -3.45]:
		var progress: float = (z + 5.4) / 2.15
		var deck := lerpf(0.95, 1.50, progress)
		var width := lerpf(0.78, 1.24, progress)
		pocket_clear = pocket_clear and is_equal_approx(_armor_surface_height(nose, Vector2(0, z)), deck - 0.16)
		for side in [-1.0, 1.0]:
			pocket_lips_seated = pocket_lips_seated and is_equal_approx(_armor_surface_height(nose, Vector2(side * (width + 0.025), z)), deck)
	_check(pocket_clear and pocket_lips_seated,
		"formed nose preserves the open recessed avionics floor and exact sloping equipment lips")
	var hull := visual.get_node("ArmoredCentralSlab") as MeshInstance3D
	var cabin_clear := true
	var floor := visual.get_node("CockpitInterior/CockpitFloor") as MeshInstance3D
	var floor_bounds := (floor.get_parent() as Node3D).transform * (floor.transform * floor.get_aabb())
	var floor_vertices := floor.mesh.get_faces()
	var top_samples := 0
	for offset in range(0, floor_vertices.size(), 3):
		var a := floor.transform * floor_vertices[offset]
		var b := floor.transform * floor_vertices[offset + 1]
		var c := floor.transform * floor_vertices[offset + 2]
		if (c - a).cross(b - a).normalized().y < 0.9:
			continue
		for weights in [Vector3(0.6, 0.2, 0.2), Vector3(0.2, 0.6, 0.2), Vector3(0.2, 0.2, 0.6)]:
			var point: Vector3 = a * weights.x + b * weights.y + c * weights.z
			var height := _armor_surface_height(hull, Vector2(point.x, point.z))
			var in_recess := false
			for opening in Ship.CABIN_VOIDS:
				in_recess = in_recess or (point.x >= opening.position.x and point.x <= opening.end.x and point.z >= opening.position.z and point.z <= opening.end.z)
			var below_floor := (not is_finite(height) or height < point.y - 0.05) if in_recess else (is_finite(height) and height < point.y - 0.05)
			cabin_clear = cabin_clear and below_floor
			top_samples += 1
	cabin_clear = cabin_clear and top_samples >= 42
	_check(cabin_clear, "the entire retained cabin footprint has hull below its floor and no crown intrusion")
	var fairing := visual.get_node("CockpitPressureTransition") as MeshInstance3D
	var fairing_vertices: PackedVector3Array = fairing.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var fairing_seated := true
	var foot_samples := 0
	for vertex in fairing_vertices:
		var point := fairing.transform * vertex
		if not is_equal_approx(point.y, 1.32): continue
		foot_samples += 1
		var cut_edge := point.x >= Ship.CABIN_VOID.position.x - 0.001 and point.x <= Ship.CABIN_VOID.end.x + 0.001 and point.z >= Ship.CABIN_VOID.position.z - 0.001 and point.z <= Ship.CABIN_VOID.end.z + 0.001
		var support := _armor_surface_height(floor if cut_edge else hull, Vector2(point.x, point.z))
		if not support > point.y + 0.02:
			print("BULWARK_FAIRING_FOOT: point=", point, " support=", support, " cut_edge=", cut_edge)
		fairing_seated = fairing_seated and support > point.y + 0.02
	_check(fairing_seated and foot_samples >= 38,
		"every sampled pressure-fairing foot retains actual hull or recessed-floor support")
	var shoulders := visual.get_node("ArmoredShoulderBatch") as MultiMeshInstance3D
	var triangles := 0
	for mesh in [nose.mesh, hull.mesh, shoulders.multimesh.mesh]:
		triangles += mesh.surface_get_array_len(0) / 3 * (2 if mesh == shoulders.multimesh.mesh else 1)
	_check(triangles <= 4800, "three primary armor shells retain a bounded combined visible triangle budget")


func _armor_surface_height(instance: MeshInstance3D, at: Vector2) -> float:
	var vertices := instance.mesh.get_faces()
	var height := -INF
	for index in range(0, vertices.size(), 3):
		var hit: Variant = Geometry3D.ray_intersects_triangle(Vector3(at.x, 10, at.y), Vector3.DOWN,
			instance.transform * vertices[index], instance.transform * vertices[index + 1], instance.transform * vertices[index + 2])
		if hit != null: height = maxf(height, (hit as Vector3).y)
	return height


func _test_armored_shoulder_batch(visual: Node3D) -> void:
	var batch := visual.get_node_or_null("ArmoredShoulderBatch") as MultiMeshInstance3D \
		if visual != null else null
	var multi := batch.multimesh if batch != null else null
	_check(
		multi != null
		and multi.transform_format == MultiMesh.TRANSFORM_3D
		and multi.instance_count == 2
		and multi.visible_instance_count == -1
		and multi.mesh != null
		and multi.mesh.get_surface_count() == 1,
		"two armored-shoulder copies retain one bounded renderer submission"
	)
	if multi == null:
		return
	var transforms: Array = batch.get_meta(&"authored_instance_transforms", []) as Array
	var names := batch.get_meta(&"authored_visual_names", PackedStringArray()) as PackedStringArray
	var expected_transforms := [
		Transform3D(Basis.IDENTITY, Vector3(-4.15, 1.05, 0.55)),
		Transform3D(Basis.IDENTITY, Vector3(4.15, 1.05, 0.55)),
	]
	var mesh_bounds := multi.mesh.get_aabb()
	var expected_bounds: AABB = (expected_transforms[0] * mesh_bounds).abs().merge(
		(expected_transforms[1] * mesh_bounds).abs()
	)
	var material := multi.mesh.surface_get_material(0) as StandardMaterial3D
	_check(
		transforms == expected_transforms
		and names == PackedStringArray(["PortArmoredShoulder", "StarboardArmoredShoulder"])
		and material != null
		and material.albedo_color.is_equal_approx(Color("172b3a"))
		and is_equal_approx(material.metallic, 0.12)
		and is_equal_approx(material.roughness, 0.72)
		and mesh_bounds.size.is_equal_approx(Vector3(3.4, 1.25, 5.3))
		and multi.custom_aabb.is_equal_approx(expected_bounds)
		and batch.material_override == null
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"shoulder transforms, inspection names, mesh, material, culling, and shadows remain exact"
	)
	_check(
		visual.get_node_or_null("PortArmoredShoulder") == null
		and visual.get_node_or_null("StarboardArmoredShoulder") == null,
		"legacy armored-shoulder renderer submissions are removed"
	)
	print("BULWARK_ARMORED_SHOULDER_BATCH: visible_copies 2->2 submissions 2->1")


func _test_identity_band_batch(visual: Node3D) -> void:
	var batch := visual.get_node_or_null("IdentityBandBatch") as MultiMeshInstance3D \
		if visual != null else null
	var multi := batch.multimesh if batch != null else null
	_check(
		multi != null
		and multi.transform_format == MultiMesh.TRANSFORM_3D
		and multi.instance_count == 2
		and multi.visible_instance_count == -1
		and multi.mesh != null
		and multi.mesh.get_surface_count() == 1,
		"two amber identity-band copies retain one bounded renderer submission"
	)
	if multi == null:
		return
	var transforms: Array = batch.get_meta(&"authored_instance_transforms", []) as Array
	var names := batch.get_meta(&"authored_visual_names", PackedStringArray()) as PackedStringArray
	_check(
		transforms == [
			Transform3D(Basis.IDENTITY, Vector3(-4.62, 1.685, 0.6)),
			Transform3D(Basis.IDENTITY, Vector3(4.62, 1.685, 0.6)),
		]
		and names == PackedStringArray(["PortIdentityBand", "StarboardIdentityBand"]),
		"identity-band authored transforms and inspection names remain exact"
	)
	var material := multi.mesh.surface_get_material(0) as StandardMaterial3D
	var mesh_bounds := multi.mesh.get_aabb()
	var first_transform: Transform3D = transforms[0] as Transform3D
	var second_transform: Transform3D = transforms[1] as Transform3D
	var expected_bounds: AABB = (first_transform * mesh_bounds).abs().merge(
		(second_transform * mesh_bounds).abs()
	)
	_check(
		material != null
		and material.albedo_color.is_equal_approx(Color("957c4f"))
		and is_equal_approx(material.metallic, 0.52)
		and is_equal_approx(material.roughness, 0.31)
		and material.emission_enabled
		and material.emission.is_equal_approx(Color("957c4f"))
		and is_equal_approx(material.emission_energy_multiplier, 0.15)
		and mesh_bounds.size.is_equal_approx(Vector3(0.22, 0.035, 1.8))
		and multi.custom_aabb.is_equal_approx(expected_bounds)
		and batch.material_override == null
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"identity-band mesh, emissive low-light finish, culling, and shadows remain exact"
	)
	_check(
		visual.get_node_or_null("PortIdentityBand") == null
		and visual.get_node_or_null("StarboardIdentityBand") == null,
		"legacy identity-band renderer submissions are removed"
	)
	print("BULWARK_IDENTITY_BAND_BATCH: visible_copies 2->2 submissions 2->1")


func _test_cockpit_console_key_mesh_sharing(visual: Node3D) -> void:
	var cockpit := visual.get_node_or_null("CockpitInterior") as Node3D if visual != null else null
	var key_names := PackedStringArray([
		"PortConsoleKey00",
		"PortConsoleKey01",
		"PortConsoleKey02",
		"StarboardConsoleKey00",
		"StarboardConsoleKey01",
		"StarboardConsoleKey02",
	])
	var expected_positions := [
		Vector3(0.0105, 2.41, -1.08),
		Vector3(0.02625, 2.41, -0.92),
		Vector3(0.042, 2.41, -0.76),
		Vector3(0.922, 2.41, -1.08),
		Vector3(0.949, 2.41, -0.92),
		Vector3(0.976, 2.41, -0.76),
	]
	var keys: Array[MeshInstance3D] = []
	for key_name in key_names:
		var key := cockpit.get_node_or_null(NodePath(key_name)) as MeshInstance3D if cockpit != null else null
		if key != null:
			keys.append(key)
	_check(keys.size() == 6, "six named cyan/amber console-key visual copies remain present")
	if keys.size() != 6:
		return
	var shared_mesh := keys[0].mesh
	var exact_transforms := true
	var shared_resources := true
	var exact_materials := true
	for index in keys.size():
		exact_transforms = exact_transforms and keys[index].position.is_equal_approx(expected_positions[index])
		shared_resources = shared_resources and keys[index].mesh == shared_mesh
		var material := keys[index].material_override as StandardMaterial3D
		var is_amber_key := index == 1 or index == 4
		var expected_color := Color("957c4f").darkened(0.68) if is_amber_key else Color("0a1820")
		var expected_emission := Color("957c4f") if is_amber_key else Color("48dbe2")
		exact_materials = exact_materials and material != null \
			and material.albedo_color.is_equal_approx(expected_color) \
			and is_equal_approx(material.metallic, 0.16 if is_amber_key else 0.08) \
			and is_equal_approx(material.roughness, 0.28 if is_amber_key else 0.34) \
			and material.emission_enabled \
			and material.emission.is_equal_approx(expected_emission) \
			and is_equal_approx(material.emission_energy_multiplier, 0.9 if is_amber_key else 0.85)
	_check(
		shared_resources
		and shared_mesh != null
		and shared_mesh.get_surface_count() == 1
		and shared_mesh.surface_get_material(0) == null
		and shared_mesh.get_aabb().size.is_equal_approx(Vector3(0.12, 0.035, 0.12))
		and exact_materials
		and exact_transforms,
		"console-key mesh sharing preserves names, transforms, two materials, and six visible submissions"
	)
	print(
		"BULWARK_COCKPIT_CONSOLE_KEYS: nodes 6->6 visible_copies 6->6 "
		+ "submissions 6->6 mesh_resources 3->1"
	)


func _test_navigation_lamp_mesh_sharing(visual: Node3D) -> void:
	var port := visual.get_node_or_null("PortNavigationLamp") as MeshInstance3D \
		if visual != null else null
	var starboard := visual.get_node_or_null("StarboardNavigationLamp") as MeshInstance3D \
		if visual != null else null
	var shared_mesh := port.mesh as SphereMesh if port != null else null
	var port_material := port.material_override as StandardMaterial3D if port != null else null
	var starboard_material := starboard.material_override as StandardMaterial3D \
		if starboard != null else null
	_check(
		port != null
		and starboard != null
		and shared_mesh != null
		and starboard.mesh == shared_mesh
		and shared_mesh.material == null
		and is_equal_approx(shared_mesh.radius, 0.11)
		and is_equal_approx(shared_mesh.height, 0.22)
		and shared_mesh.radial_segments == 24
		and shared_mesh.rings == 12
		and port.position.is_equal_approx(Vector3(-4.05, 2.11, -1.15))
		and starboard.position.is_equal_approx(Vector3(4.05, 2.11, -1.15)),
		"two named navigation lamps retain exact geometry and transforms through one mesh resource"
	)
	_check(
		port_material != null
		and port_material.albedo_color.is_equal_approx(Color("8ae8bd"))
		and is_equal_approx(port_material.metallic, 0.18)
		and is_equal_approx(port_material.roughness, 0.22)
		and port_material.emission_enabled
		and port_material.emission.is_equal_approx(Color("8ae8bd"))
		and is_equal_approx(port_material.emission_energy_multiplier, 1.2)
		and starboard_material != null
		and starboard_material.albedo_color.is_equal_approx(Color("957c4f"))
		and is_equal_approx(starboard_material.metallic, 0.52)
		and is_equal_approx(starboard_material.roughness, 0.31)
		and starboard_material.emission_enabled
		and starboard_material.emission.is_equal_approx(Color("957c4f"))
		and is_equal_approx(starboard_material.emission_energy_multiplier, 0.15)
		and port.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and starboard.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and port.layers == 1
		and starboard.layers == 1,
		"shared navigation-lamp geometry preserves both emissive finishes and renderer policy"
	)
	print(
		"BULWARK_NAVIGATION_LAMPS: nodes 2->2 visible_copies 2->2 "
		+ "submissions 2->2 mesh_resources 2->1"
	)


func _test_engine_housing_batch(visual: Node3D) -> void:
	var batch := visual.get_node_or_null("EngineHousingBatch") as MultiMeshInstance3D \
		if visual != null else null
	var multi := batch.multimesh if batch != null else null
	_check(
		multi != null
		and multi.transform_format == MultiMesh.TRANSFORM_3D
		and multi.instance_count == 2
		and multi.visible_instance_count == -1
		and multi.mesh != null
		and multi.mesh.get_surface_count() == 1,
		"two rear engine-housing copies retain one bounded renderer submission"
	)
	if multi == null:
		return
	var engine_basis := Basis.IDENTITY
	var expected_transforms := [
		Transform3D(engine_basis, Vector3(-2.65, 1.15, 4.05)),
		Transform3D(engine_basis, Vector3(2.65, 1.15, 4.05)),
	]
	var transforms: Array = batch.get_meta(&"authored_instance_transforms", []) as Array
	var names := batch.get_meta(&"authored_visual_names", PackedStringArray()) as PackedStringArray
	var mesh_bounds := multi.mesh.get_aabb()
	var expected_bounds: AABB = (expected_transforms[0] * mesh_bounds).abs().merge(
		(expected_transforms[1] * mesh_bounds).abs()
	)
	var material := multi.mesh.surface_get_material(0) as StandardMaterial3D
	_check(
		transforms == expected_transforms
		and names == PackedStringArray(["PortEngineHousing", "StarboardEngineHousing"])
		and material != null
		and material.albedo_color.is_equal_approx(Color("172b3a"))
		and is_equal_approx(material.metallic, 0.12)
		and is_equal_approx(material.roughness, 0.72)
		and is_equal_approx(mesh_bounds.size.x, 1.7)
		and is_equal_approx(mesh_bounds.size.y, 1.6)
		and is_equal_approx(mesh_bounds.size.z, 3.03)
		and multi.custom_aabb.is_equal_approx(expected_bounds)
		and batch.material_override == null
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"engine-housing silhouette, material, culling bounds, layer, and shadows remain exact"
	)
	_check(
		visual.get_node_or_null("PortEngineHousing") == null
		and visual.get_node_or_null("StarboardEngineHousing") == null,
		"legacy engine-housing renderer submissions are removed"
	)
	print(
		"BULWARK_ENGINE_HOUSING_BATCH: nodes 2->1 visible_copies 2->2 "
		+ "submissions 2->1"
	)


func _test_gun_pod_housing_batch(visual: Node3D) -> void:
	var batch := visual.get_node_or_null("GunPodHousingBatch") as MultiMeshInstance3D \
		if visual != null else null
	var multi := batch.multimesh if batch != null else null
	_check(
		multi != null
		and multi.transform_format == MultiMesh.TRANSFORM_3D
		and multi.instance_count == 2
		and multi.visible_instance_count == -1
		and multi.mesh != null
		and multi.mesh.get_surface_count() == 1,
		"two gun-pod housing copies retain one bounded renderer submission"
	)
	if multi == null:
		return
	var pod_basis := Basis.from_euler(Vector3(deg_to_rad(90.0), 0.0, 0.0))
	var expected_transforms := [
		Transform3D(pod_basis, Vector3(-3.25, 1.0, -3.1)),
		Transform3D(pod_basis, Vector3(3.25, 1.0, -3.1)),
	]
	var transforms: Array = batch.get_meta(&"authored_instance_transforms", []) as Array
	var names := batch.get_meta(&"authored_visual_names", PackedStringArray()) as PackedStringArray
	var mesh_bounds := multi.mesh.get_aabb()
	var expected_bounds: AABB = (expected_transforms[0] * mesh_bounds).abs().merge(
		(expected_transforms[1] * mesh_bounds).abs()
	)
	var material := multi.mesh.surface_get_material(0) as StandardMaterial3D
	_check(
		transforms == expected_transforms
		and names == PackedStringArray(["PortGunPodHousing", "StarboardGunPodHousing"])
		and material != null
		and material.albedo_color.is_equal_approx(Color("8b9aa5"))
		and is_equal_approx(material.metallic, 0.16)
		and is_equal_approx(material.roughness, 0.72)
		and is_equal_approx(mesh_bounds.size.x, 1.26)
		and is_equal_approx(mesh_bounds.size.y, 2.31)
		and is_equal_approx(mesh_bounds.size.z, 0.92)
		and multi.custom_aabb.is_equal_approx(expected_bounds)
		and batch.material_override == null
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"gun-pod housing mesh, material, culling bounds, layer, and shadows remain exact"
	)
	_check(
		visual.get_node_or_null("PortGunPodHousing") == null
		and visual.get_node_or_null("StarboardGunPodHousing") == null,
		"legacy gun-pod housing renderer submissions are removed"
	)
	for label in ["CannonRetentionSocketBatch", "CannonRecessedBarrelBatch", "CannonOpenMuzzleBatch"]:
		var fitting := visual.get_node_or_null(label) as MultiMeshInstance3D
		_check(fitting != null and fitting.multimesh.instance_count == 2,
			"%s pairs share one immutable mesh" % label)
		if fitting == null:
			continue
		var arrays := fitting.multimesh.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
		var complete_frames := tangents.size() == vertices.size() * 4
		var smooth_wall := false
		for index in vertices.size():
			if not complete_frames:
				break
			var tangent := Vector3(tangents[index * 4], tangents[index * 4 + 1], tangents[index * 4 + 2])
			complete_frames = tangent.is_finite() and absf(tangent.length() - 1.0) < 0.001 \
				and absf(tangent.dot(normals[index])) < 0.001 and absf(tangents[index * 4 + 3]) == 1.0
		for triangle in range(0, vertices.size(), 3):
			complete_frames = complete_frames and absf((uvs[triangle + 1] - uvs[triangle]).cross(uvs[triangle + 2] - uvs[triangle])) > 0.000001
			if absf(normals[triangle].z) < 0.99 and not normals[triangle].is_equal_approx(normals[triangle + 2]):
				smooth_wall = true
		_check(complete_frames and smooth_wall, "%s keeps smooth radial normals and complete nondegenerate UV/tangent frames" % label)
		var axis_blocked := false
		var wall_hit := false
		var radius := 0.26 if label == "CannonOpenMuzzleBatch" else (0.32 if label == "CannonRetentionSocketBatch" else 0.18)
		for triangle in range(0, vertices.size(), 3):
			axis_blocked = axis_blocked or Geometry3D.ray_intersects_triangle(Vector3(0, 0, -3), Vector3.BACK,
				vertices[triangle], vertices[triangle + 1], vertices[triangle + 2]) is Vector3
			wall_hit = wall_hit or Geometry3D.ray_intersects_triangle(Vector3(radius, 0.01, -3), Vector3.BACK,
				vertices[triangle], vertices[triangle + 1], vertices[triangle + 2]) is Vector3
		_check(not axis_blocked and wall_hit, "%s has a physical open bore with retained annular walls" % label)
	_check(visual.get_node_or_null("PortCannonBreech") == null
		and visual.get_node_or_null("StarboardCannonBreech") == null
		and visual.get_node_or_null("PortMuzzleBore") == null
		and visual.get_node_or_null("StarboardMuzzleBore") == null,
		"overlapping breech solids and muzzle closure disks are removed")

	print(
		"BULWARK_GUN_POD_HOUSING_BATCH: nodes 2->1 visible_copies 2->2 "
		+ "submissions 2->1"
	)


func _test_base_lifecycle(ship: HeroShip) -> void:
	var first_reset := ship.reset_for_reuse(Transform3D(Basis.IDENTITY, Vector3(4.0, 2.0, 6.0)))
	_check(bool(first_reset.get("accepted", false)), "Bulwark accepts the inherited exactly-once reuse transaction")
	_check(ship.global_position.is_equal_approx(Vector3(4.0, 2.0, 6.0)), "inherited reuse lifecycle applies the spawn transform")
	var second_reset := ship.reset_for_reuse(Transform3D(Basis.IDENTITY, Vector3(8.0, 2.0, 6.0)))
	_check(bool(second_reset.get("accepted", false)), "a later reuse transaction remains independently accepted")
	_check(ship.global_position.is_equal_approx(Vector3(8.0, 2.0, 6.0)), "later reuse does not retain stale placement state")


func _finish() -> void:
	print("BULWARK_HEAVY_GUNSHIP: %d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if condition:
		print("PASS: %s" % message)
	else:
		_failures += 1
		push_error("FAIL: %s" % message)


func _test_service_cassettes(visual: Node3D) -> void:
	for kind in ["ReactorCooling", "BastionThermalFace", "NacelleDorsalVent", "CannonCooling"]:
		for part in ["Recess", "Frame", "Vanes"]:
			var port := visual.find_child("Port" + kind + part, true, false) as MeshInstance3D
			var starboard := visual.find_child("Starboard" + kind + part, true, false) as MeshInstance3D
			_check(port != null and starboard != null, kind + part + " exists on both sides")
			if port == null or starboard == null:
				continue
			_check(port.mesh == starboard.mesh, kind + part + " shares paired cassette geometry")
			_check(port.get_meta(&"presentation_only", false) and starboard.get_meta(&"presentation_only", false), kind + part + " remains passive presentation")
		_check(visual.find_child("Port" + kind + "Louver0", true, false) == null, kind + " replaces separate box louvers")
	var nacelle := visual.find_child("PortNacelleDorsalVentFrame", true, false) as MeshInstance3D
	if nacelle != null:
		var bounds := nacelle.transform * nacelle.mesh.get_aabb()
		_check(bounds.position.z >= 3.05 and bounds.end.z <= 3.95, "nacelle cassette stays on flat forward armor before the saddle step")
		_check(bounds.position.y <= 1.95 and bounds.position.y >= 1.92 and bounds.end.y > 1.95, "nacelle cassette foot seats into armor while its mouth stays exposed")
	var cannon := visual.find_child("PortCannonCoolingFrame", true, false) as MeshInstance3D
	if cannon != null:
		var pose: Transform3D = cannon.get_parent().transform * cannon.transform
		var bounds := pose * cannon.mesh.get_aabb()
		_check(bounds.position.z >= -3.47 and bounds.end.z < -2.37, "cannon cassette stays on receiver ahead of removable cover joint")
		var roof_y := 1.45 + (pose.origin.z + 3.47) * 0.01 / 0.91
		_check(absf(pose.origin.y - roof_y) < 0.001 and absf(pose.basis.z.y - 0.01 / 0.91) < 0.001, "cannon cassette follows the shallow receiver roof")


func _test_fitted_canopy(craft: HeroShip) -> void:
	var hinge := craft.get_node("BulwarkHeavyGunshipVisual/CanopyHinge") as Node3D
	var glass := hinge.get_node("CanopyGlass") as MeshInstance3D
	var arrays := glass.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var no_floor := true
	var outward_winding := true
	var edges: Dictionary = {}
	for index in range(0, vertices.size(), 3):
		var a := vertices[index]
		var b := vertices[index + 1]
		var c := vertices[index + 2]
		var clockwise := (c - a).cross(b - a).normalized()
		outward_winding = outward_winding and clockwise.dot(normals[index] + normals[index + 1] + normals[index + 2]) > 0.0
		no_floor = no_floor and clockwise.y > -0.95
		for pair in [[a, b], [b, c], [c, a]]:
			var start: Vector3 = pair[0]
			var end: Vector3 = pair[1]
			var key := [start.snapped(Vector3.ONE * 0.00001), end.snapped(Vector3.ONE * 0.00001)] if start < end else [end.snapped(Vector3.ONE * 0.00001), start.snapped(Vector3.ONE * 0.00001)]
			edges[key] = int(edges.get(key, 0)) + 1
	var rim_faces := PackedVector3Array()
	for stock_name in ["PortSill", "StarboardSill", "ForwardPressureWall", "RearPressureWall", "PortSidewall", "StarboardSidewall"]:
		var stock := craft.get_node("BulwarkHeavyGunshipVisual/CockpitInterior/" + stock_name) as MeshInstance3D
		for vertex: Vector3 in stock.mesh.get_faces():
			rim_faces.append(stock.transform * vertex - hinge.position)
	for stock: MeshInstance3D in craft.get_node("BulwarkHeavyGunshipVisual/CockpitInterior").find_children("*", "MeshInstance3D", true, false):
		if not bool(stock.get_meta("pressure_boundary", false)):
			continue
		var to_hinge := hinge.global_transform.affine_inverse() * stock.global_transform
		for vertex: Vector3 in stock.mesh.get_faces():
			rim_faces.append(to_hinge * vertex)
	var perimeter_only := true
	var seated := true
	var maximum_gap := 0.0
	for edge: Array in edges:
		if int(edges[edge]) == 1:
			for step in 5:
				var point: Vector3 = edge[0].lerp(edge[1], float(step) / 4.0)
				var distance := INF
				for index in range(0, rim_faces.size(), 3):
					distance = minf(distance, _canopy_triangle_distance(point, rim_faces[index], rim_faces[index + 1], rim_faces[index + 2]))
				var frame_radius := 0.045
				if is_equal_approx(point.z, 0.015):
					frame_radius = 0.032
				perimeter_only = perimeter_only and (point.y <= 0.106 or distance <= frame_radius + 0.001)
				maximum_gap = maxf(maximum_gap, distance - frame_radius)
				if distance > frame_radius + 0.001:
					print("BULWARK_PRESSURE_EDGE: ", point + hinge.position, " distance=", distance, " count=", edges[edge])
				seated = seated and distance <= frame_radius + 0.001
		else:
			perimeter_only = perimeter_only and int(edges[edge]) == 2
	_check(no_floor and perimeter_only and outward_winding,
		"Bulwark glazing has outward winding and only supported rim or service-joint boundaries, without a glass floor")
	_check(seated, "every emitted glass edge seats on actual rim or fixed service pressure-joint triangles within the frame radius (maximum uncovered gap %.5f m)" % maximum_gap)
	var front := hinge.get_node("PortCanopyNoseFrame") as MeshInstance3D
	var broad_pillar := true
	var sampled_pillar := false
	for vertex: Vector3 in front.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var point := hinge.position + vertex
		if point.y > 2.90 and point.y < 3.45:
			sampled_pillar = true
			broad_pillar = broad_pillar and absf(point.x) > 1.025
	_check(sampled_pillar and broad_pillar and glass.mesh.get_aabb().end.y > 1.39,
		"broad windscreen keeps its physical pillars outside the forward instrument view and its crown above the pilot")
	var windscreen_point := Vector3.ZERO
	var windscreen_normal := Vector3.ZERO
	for index in range(0, vertices.size(), 3):
		if normals[index].z < -0.9:
			windscreen_point = vertices[index]
			windscreen_normal = normals[index]
			break
	var controls_inside := not windscreen_normal.is_zero_approx()
	var minimum_clearance := INF
	var cockpit := craft.get_node("BulwarkHeavyGunshipVisual/CockpitInterior")
	for part: MeshInstance3D in cockpit.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree():
			continue
		var to_hinge := hinge.global_transform.affine_inverse() * part.global_transform
		for vertex: Vector3 in part.mesh.get_faces():
			var point := to_hinge * vertex
			if point.y < 0.12:
				continue
			var clearance := -(point - windscreen_point).dot(windscreen_normal)
			minimum_clearance = minf(minimum_clearance, clearance)
			controls_inside = controls_inside and clearance >= 0.0
	_check(controls_inside, "all emitted upper cockpit stock remains behind the actual raked windscreen plane (minimum %.5f m)" % minimum_clearance)
	# Every interior point above the rim must have actual glass on BOTH sides
	# of a transverse ray. Fixed pressure walls/sills form the enclosure's
	# boundary and are tested as rim support above; their joining bevels may
	# straddle the glass plane. Seats, controls and the complete fitted module
	# must stay within the curved sides, crown and fore/aft glazing.
	var enclosed := true
	var enclosure_faces := vertices.duplicate()
	for stock: MeshInstance3D in cockpit.find_children("*", "MeshInstance3D", true, false):
		if not bool(stock.get_meta("pressure_boundary", false)):
			continue
		var to_hinge := hinge.global_transform.affine_inverse() * stock.global_transform
		for vertex: Vector3 in stock.mesh.get_faces():
			enclosure_faces.append(to_hinge * vertex)
	var upper_points := {}
	for part: MeshInstance3D in cockpit.find_children("*", "MeshInstance3D", true, false):
		if part.name in [&"PortSill", &"StarboardSill", &"ForwardPressureWall", &"RearPressureWall", &"PortSidewall", &"StarboardSidewall"]:
			continue
		if not part.is_visible_in_tree() or bool(part.get_meta("pressure_boundary", false)):
			continue
		var to_hinge := hinge.global_transform.affine_inverse() * part.global_transform
		for vertex: Vector3 in part.mesh.get_faces():
			var point := to_hinge * vertex
			if point.y > 0.12:
				upper_points[point] = true
	for point: Vector3 in upper_points:
		var left_hit := false
		var right_hit := false
		for index in range(0, enclosure_faces.size(), 3):
			var hit: Variant = Geometry3D.segment_intersects_triangle(
				Vector3(-3.6, point.y, point.z), Vector3(3.6, point.y, point.z),
				enclosure_faces[index], enclosure_faces[index + 1], enclosure_faces[index + 2])
			if hit != null:
				left_hit = left_hit or hit.x < point.x
				right_hit = right_hit or hit.x > point.x
			if left_hit and right_hit:
				break
		enclosed = enclosed and left_hit and right_hit
	_check(enclosed and upper_points.size() > 100,
		"all %d distinct upper seat, control, console and instrument vertices sit inside the actual glazing and fixed service enclosure" % upper_points.size())
	print("BULWARK_CANOPY_FIT: maximum_uncovered_rim_gap=%.5f minimum_windscreen_clearance=%.5f" % [maximum_gap, minimum_clearance])
	var glass_stock := glass.mesh
	for side in [-1, 1]:
		var prefix := "Port" if side < 0 else "Starboard"
		var keeper := hinge.get_node(prefix + "CanopyLatchHook") as MeshInstance3D
		var bounds := keeper.transform * keeper.mesh.get_aabb()
		var striker := cockpit.get_node(prefix + "CanopyLatchStriker") as MeshInstance3D
		var striker_bounds := hinge.global_transform.affine_inverse() * striker.global_transform * striker.get_aabb()
		_check(bounds.intersects(striker_bounds) and bounds.end.y > 0.10 and bounds.size.y > 0.20,
			prefix + " moving keeper connects its actual striker contact to the lower lid rail")
	var keeper := hinge.get_node("PortCanopyLatchHook") as MeshInstance3D
	craft.set_canopy_open(true, 0.0)
	_check(hinge.rotation.x > 1.0 and glass.mesh == glass_stock and glass.is_visible_in_tree()
		and keeper.is_visible_in_tree(), "the common hinge opens the complete Bulwark lid and attached latch keepers")
	craft.set_canopy_open(false, 0.0)


func _canopy_triangle_distance(point: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var normal := (b - a).cross(c - a)
	var closest := INF
	for edge in [[a, b], [b, c], [c, a]]:
		closest = minf(closest, point.distance_to(Geometry3D.get_closest_point_to_segment(point, edge[0], edge[1])))
	if normal.length_squared() > 0.000000001:
		var projected := point - normal * (point - a).dot(normal) / normal.length_squared()
		if (b - a).cross(projected - a).dot(normal) >= -0.00000001 \
				and (c - b).cross(projected - b).dot(normal) >= -0.00000001 \
				and (a - c).cross(projected - c).dot(normal) >= -0.00000001:
			closest = minf(closest, point.distance_to(projected))
	return closest


func _test_whole_craft_lod_switches(ship: BulwarkHeavyGunship, game: GameFlow = null) -> void:
	ship.update_whole_craft_lod(14.0)
	var report := ship.get_whole_craft_lod_report()
	_check(report.valid and report.active_lod == 0 and report.exactly_one_exterior,
		"whole-craft LOD begins with one complete close exterior: " + str(report.errors))
	_check(int(report.far.triangles) * 4 <= int(report.close.triangles)
		and int(report.far.submissions) <= int(report.close.submissions),
		"actual complete Mesh/MultiMesh census satisfies the far triangle/submission budget")
	print("BULWARK_WHOLE_LOD_CENSUS: close=",report.close," far=",report.far)
	var portal_stock := ship.get_node("BulwarkHeavyGunshipVisual/StarboardCanopyHingeMount") as MeshInstance3D
	var portal_mesh := portal_stock.mesh
	_check(portal_mesh != null and portal_mesh.get_surface_count() == 0 and portal_mesh.get_faces().is_empty()
		and report.classification.get("BulwarkHeavyGunshipVisual/StarboardCanopyHingeMount") == &"retained_empty_portal_stock",
		"the exact retained portal-clipped hinge mount is explicitly classified as zero visible geometry")
	var baseline := _lod_quiet_snapshot(ship, game)
	# These are disclosed component distance injections; camera coverage below
	# separately resolves the actual viewport's current production camera.
	for example: Array in [[100.0,0],[120.0,0],[110.0,0],[-1.0,0],[NAN,0],[INF,0],
			[120.001,1],[120.0,1],[110.0,1],[100.0,1],[-INF,1],[-0.01,1],[99.999,0]]:
		ship.update_whole_craft_lod(float(example[0]))
		report = ship.get_whole_craft_lod_report()
		_check(report.valid and report.active_lod == int(example[1]) and report.exactly_one_exterior,
			"strict LOD boundary/dead-band/invalid input at %s expected=%s actual=%s atomic=%s errors=%s" % [example[0],example[1],report.active_lod,report.exactly_one_exterior,report.errors])
		_check(_lod_snapshots_match(baseline, _lod_quiet_snapshot(ship, game), "distance=" + str(example[0])),
			"LOD switch retains body/shapes/anchors/claims/berths/components/sources and all allocated resources")
	_check(portal_stock.mesh == portal_mesh and ship.get_node("BulwarkHeavyGunshipVisual/StarboardCanopyHingeMount") == portal_stock,
		"every switch retains the exact empty portal-stock renderer and original mesh identity")
	var unknown := Label3D.new()
	unknown.name = "UnclassifiedRendererProbe"
	ship.add_child(unknown)
	_check(not ship.get_whole_craft_lod_report().valid,
		"an unknown renderer fails the complete census instead of silently leaving the budget")
	ship.remove_child(unknown)
	unknown.free()
	_check(ship.get_whole_craft_lod_report().valid and _lod_snapshots_match(baseline, _lod_quiet_snapshot(ship,game), "unknown probe removed"),
		"removing the explicit unknown-renderer probe restores the original census and allocations")
	var far_root := report.far_root as Node3D
	_check(far_root.find_children("*", "CollisionObject3D", true, false).is_empty()
		and far_root.find_children("*", "CollisionShape3D", true, false).is_empty()
		and far_root.find_children("*", "Marker3D", true, false).is_empty(),
		"the far representation adds no collision, seat, weapon, interaction or registration authority")


func _lod_quiet_snapshot(ship: BulwarkHeavyGunship, game: GameFlow = null) -> Dictionary:
	# This normal getter can discover/allocate retained fallback emitters. Take
	# its detached values before enumerating the exact resulting allocations.
	var emitters := ship.get_weapon_component_emitter_snapshot()
	var owned_gunner_definition := ship.get("_gunner_weapon_definition") as WeaponDefinition
	var nodes: Array = []
	for node: Node in ship.find_children("*", "", true, false):
		var row: Array = [str(ship.get_path_to(node)),node.get_instance_id(),node.get_parent().get_instance_id(),node.get_child_count()]
		if node is Node3D:
			row.append((node as Node3D).transform)
		if node is CollisionObject3D:
			var body := node as CollisionObject3D
			row.append_array([body.get_rid(),body.collision_layer,body.collision_mask])
		if node is CollisionShape3D:
			var shape := node as CollisionShape3D
			row.append_array([shape.shape.get_instance_id() if shape.shape != null else 0,shape.disabled])
		if node is GeometryInstance3D:
			var geometry := node as GeometryInstance3D
			row.append_array([geometry.material_override,geometry.material_overlay,geometry.layers,geometry.cast_shadow])
			var mesh: Mesh
			if geometry is MeshInstance3D:
				mesh = (geometry as MeshInstance3D).mesh
			elif geometry is MultiMeshInstance3D:
				var multi := (geometry as MultiMeshInstance3D).multimesh
				row.append_array([multi.get_instance_id(),multi.buffer,multi.visible_instance_count])
				mesh = multi.mesh
			if mesh != null:
				row.append(mesh.get_instance_id())
				for surface in mesh.get_surface_count():
					row.append(mesh.surface_get_material(surface))
			if ship.call("_whole_lod_geometry_class",node) == &"shared_stateful":
				row.append(geometry.visible)
		nodes.append(row)
	var crew := ship.get_crew_role_authority()
	var snapshot := {"ship": ship.get_instance_id(),"body": ship.get_rid(),
		"definition": ship.get_ship_definition(),"nodes": nodes,
		"collision_layer": ship.collision_layer,"collision_mask": ship.collision_mask,
		"home": ship.get_home_berth_id(),"pilot": ship.get_pilot_seat_anchor(),
		"gunner": ship.get_gunner_station_anchor(),"crew":crew,
		"crew_claims":crew.get_snapshot() if crew != null else {},
		"components":ship.get_component_damage().get_ledger_snapshot(),
		# The public getter intentionally returns a fresh defensive copy. Observe
		# the actual owner resource and every stored property instead.
		"gunner_definition":{"instance_id":owned_gunner_definition.get_instance_id(),
			"properties":_lod_resource_properties(owned_gunner_definition)},
		"weapon_emitters":emitters,
		"damage_cue":ship.get_component_damage_cue_snapshot(),
		"engine_state":ship.get_telemetry().engine_state,
		"canopy_open":ship.is_canopy_open()}
	if game != null:
		var world := game.get_node("ShipyardWorld") as ShipyardWorld
		var berth := world.get_berth_node(ship.get_home_berth_id())
		var authority := game.get_combat_authority() as LiveCombatAuthority
		snapshot["world"] = world.get_instance_id()
		snapshot["player"] = game.get_node("Player").get_instance_id()
		snapshot["registry"] = world.get_berth_ids()
		snapshot["berth"] = [berth.get_instance_id(),berth.get_occupant(),berth.get_reservation_owner(),
			berth.get_reserved_ship_id(),berth.get_reservation_token(ship)]
		snapshot["sources"] = [authority.get_instance_id(),authority.get_source_id(ship),
			authority.get_last_submitted_sequence(ship),game.get_live_combat_source_roster_audit()]
	return snapshot


func _test_whole_craft_lod_cameras(ship: BulwarkHeavyGunship) -> void:
	var camera := Camera3D.new()
	_root.add_child(camera)
	camera.global_position = ship.global_position + Vector3(0,0,150)
	camera.make_current()
	ship.update_whole_craft_lod_from_current_camera()
	_check(ship.get_whole_craft_lod_report().active_lod == 1,
		"the actual viewport-current camera selects far beyond 120 metres")
	# A cached cockpit preference must not override the unrelated current view.
	ship.set_cockpit_view(true)
	camera.make_current()
	ship.update_whole_craft_lod_from_current_camera()
	_check(ship.get_whole_craft_lod_report().active_lod == 1,
		"cached cockpit preference cannot override a different current camera")
	var cockpit := ship.get_camera()
	var cockpit_pose := cockpit.transform
	cockpit.global_position = ship.global_position + Vector3(0,0,150)
	cockpit.make_current()
	ship.update_whole_craft_lod_from_current_camera()
	_check(ship.get_whole_craft_lod_report().active_lod == 0
		and ship.get_whole_craft_lod_report().force_reason == &"own_cockpit",
		"this exact production CockpitCamera forces close even at a staged far distance")
	cockpit.transform = cockpit_pose
	var actor := preload("res://scenes/player/player.tscn").instantiate() as PlayerController
	_root.add_child(actor)
	await process_frame
	actor.set_physics_process(false)
	actor.teleport_to(ship.get_cabin_stand_transform())
	actor.set_camera_view_mode(PlayerController.CameraViewMode.FIRST_PERSON)
	var player_camera := actor.get_camera()
	var player_camera_pose := player_camera.transform
	player_camera.global_position = ship.global_position + Vector3(0,0,150)
	actor.set_camera_active(true)
	ship.update_whole_craft_lod_from_current_camera()
	_check(ship.get_whole_craft_lod_report().active_lod == 1,
		"an unrelated first-person actor with no actual aboard registration cannot force close")
	var frame := ship.get_moving_interior_component()
	var registration := frame.register_occupant(actor)
	_check(bool(registration.get("registered",false)), "the same real Player registers in this exact cabin frame")
	ship.update_whole_craft_lod_from_current_camera()
	_check(ship.get_whole_craft_lod_report().active_lod == 0
		and ship.get_whole_craft_lod_report().force_reason == &"own_interior_first_person",
		"the actual aboard Player first-person camera forces close")
	camera.make_current()
	ship.update_whole_craft_lod_from_current_camera()
	_check(ship.get_whole_craft_lod_report().active_lod == 1,
		"an aboard actor cannot override an unrelated current camera")
	frame.unregister_occupant(actor, false)
	player_camera.make_current()
	_check(actor.begin_boarding(ship.get_boarding_entry_transform(),ship.get_pilot_seat_anchor(),10.0,ship),
		"the real Player begins this craft's existing boarding transition")
	player_camera.global_position = ship.global_position + Vector3(0,0,150)
	ship.update_whole_craft_lod_from_current_camera()
	_check(ship.get_whole_craft_lod_report().active_lod == 0
		and ship.get_whole_craft_lod_report().force_reason == &"own_transition",
		"this exact Player/craft boarding transition forces close")
	actor.force_recovery_to_on_foot(ship.get_cabin_stand_transform())
	actor.begin_boarding(ship.get_boarding_entry_transform(),ship.get_pilot_seat_anchor(),0.0,ship)
	_check(actor.begin_disembark(ship.get_exit_transform(),10.0,ship),
		"the same Player begins this craft's existing disembark transition")
	player_camera.global_position = ship.global_position + Vector3(0,0,150)
	ship.update_whole_craft_lod_from_current_camera()
	_check(ship.get_whole_craft_lod_report().active_lod == 0
		and ship.get_whole_craft_lod_report().force_reason == &"own_transition",
		"the actual disembark transition keeps close")
	actor.force_recovery_to_on_foot(ship.get_cabin_stand_transform())
	var other_frame := Node3D.new()
	_root.add_child(other_frame)
	actor.begin_boarding(ship.get_boarding_entry_transform(),ship.get_pilot_seat_anchor(),10.0,other_frame)
	player_camera.global_position = ship.global_position + Vector3(0,0,150)
	ship.update_whole_craft_lod_from_current_camera()
	_check(ship.get_whole_craft_lod_report().active_lod == 1,
		"a transition tied to another frame cannot force this craft close")
	player_camera.transform = player_camera_pose
	actor.force_recovery_to_on_foot(ship.get_cabin_stand_transform())
	actor.set_camera_active(false)
	actor.queue_free()
	other_frame.queue_free()
	camera.queue_free()
	ship.set_cockpit_view(false)
	ship.update_whole_craft_lod(14.0)
	await process_frame


func _test_shared_lod_presentation(ship: BulwarkHeavyGunship) -> void:
	ship.set_canopy_open(true,0.0)
	ship.call("_wake_engine_for_automatic_demand",false)
	var model := ship.get_component_damage()
	model.record_projectile_damage(1000.0,Ship.DAMAGE_CUE_POSITION)
	var damage := ship.get_component_damage_cue_snapshot()
	_check(bool(damage.visible), "actual component-ledger damage activates the retained shoulder cue")
	var before := _lod_quiet_snapshot(ship)
	ship.update_whole_craft_lod(150.0)
	_check(ship.get_whole_craft_lod_report().valid and _lod_snapshots_match(before, _lod_quiet_snapshot(ship), "shared far"),
		"far preserves the open canopy, failed damage-vane pose, powered engines and actual weapon cue resources")
	ship.update_whole_craft_lod(14.0)
	_check(_lod_snapshots_match(before, _lod_quiet_snapshot(ship), "shared close"), "returning close retains the same shared dynamic state")
	var visual := ship.get_variant_visual_root()
	visual.visible = false
	ship.update_whole_craft_lod(150.0)
	var far := ship.get_whole_craft_lod_report().far_root as Node3D
	_check(not far.is_visible_in_tree(), "far inherits the original visual root's hull hiding policy")
	visual.visible = true
	ship.update_whole_craft_lod(14.0)


func _test_retained_main_lod() -> void:
	var game := preload("res://scenes/main.tscn").instantiate() as GameFlow
	root.add_child(game)
	await process_frame
	await physics_frame
	var roster: Dictionary = {}
	for _attempt in 120:
		roster = game.get_live_combat_source_roster_audit()
		if bool(roster.get("valid",false)) and int(roster.get("actual_source_count",0)) == 13:
			break
		await process_frame
	var ship := game.get_node("BulwarkHeavyGunship") as BulwarkHeavyGunship
	_check(bool(roster.get("valid",false)) and int(roster.get("actual_source_count",0)) == 13,
		"LOD retention uses the settled production Main nine-craft/thirteen-source composition")
	var prior_pause := paused
	paused = true
	_check(ship.get_telemetry().engine_state == HeroShip.ENGINE_OFFLINE and not ship.is_destroyed(),
		"production LOD authority baseline is healthy and settled OFFLINE")
	_test_whole_craft_lod_switches(ship,game)
	var retained := _lod_retained_resources(ship)
	root.remove_child(game)
	await process_frame
	root.add_child(game)
	await process_frame
	await physics_frame
	await process_frame
	_check(_lod_snapshots_match(retained, _lod_retained_resources(ship), "retained Main resources"),
		"retained Main re-entry preserves all close/far mesh/material resources and node identities")
	# Detach/re-entry has its existing authority reset. Compare every subsequent
	# switch against its own settled epoch, never against the retired claims.
	_test_whole_craft_lod_switches(ship,game)
	paused = prior_pause
	game.queue_free()
	await process_frame


func _lod_retained_resources(ship: BulwarkHeavyGunship) -> Array:
	var resources: Array = []
	for node: Node in ship.get_variant_visual_root().find_children("*","",true,false):
		resources.append(node.get_instance_id())
		if node is MeshInstance3D:
			var mesh := (node as MeshInstance3D).mesh
			resources.append(mesh)
			resources.append((node as MeshInstance3D).material_override)
			if mesh != null:
				for surface in mesh.get_surface_count():
					resources.append(mesh.surface_get_material(surface))
		elif node is MultiMeshInstance3D:
			var multi := (node as MultiMeshInstance3D).multimesh
			resources.append_array([multi,multi.mesh])
	return resources


func _lod_resource_properties(resource: Resource) -> Dictionary:
	var properties: Dictionary = {}
	for property: Dictionary in resource.get_property_list():
		if (int(property.usage) & PROPERTY_USAGE_STORAGE) != 0:
			properties[String(property.name)] = resource.get(StringName(property.name))
	return properties.duplicate(true)


func _lod_snapshots_match(before: Variant, after: Variant, context: String) -> bool:
	if before == after:
		return true
	_lod_log_snapshot_differences(before, after, context)
	return false


## Print literal changed operands without dropping any retained-state fields.
## Node rows start with their original path, so even an allocation/index change
## can be traced back to the actual owner in the failed result.
func _lod_log_snapshot_differences(before: Variant, after: Variant, path: String) -> void:
	if before == after:
		return
	if typeof(before) != typeof(after):
		print("BULWARK_LOD_DIFF: ",path," before=",before," after=",after)
		return
	if before is Dictionary:
		var keys: Array = (before as Dictionary).keys()
		for key: Variant in (after as Dictionary).keys():
			if not keys.has(key):
				keys.append(key)
		for key: Variant in keys:
			if not (before as Dictionary).has(key) or not (after as Dictionary).has(key):
				print("BULWARK_LOD_DIFF: ",path,".",key," before=",(before as Dictionary).get(key,"<MISSING>"),
					" after=",(after as Dictionary).get(key,"<MISSING>"))
			else:
				_lod_log_snapshot_differences(before[key],after[key],path + "." + str(key))
	elif before is Array:
		var old_values := before as Array
		var new_values := after as Array
		if old_values.size() != new_values.size():
			print("BULWARK_LOD_DIFF: ",path,".size before=",old_values.size()," after=",new_values.size())
		for index in maxi(old_values.size(),new_values.size()):
			var item_path := path + "[%d]" % index
			if index >= old_values.size() or index >= new_values.size():
				print("BULWARK_LOD_DIFF: ",item_path," before=",old_values[index] if index < old_values.size() else "<MISSING>",
					" after=",new_values[index] if index < new_values.size() else "<MISSING>")
				continue
			if old_values[index] is Array and not (old_values[index] as Array).is_empty() \
					and (old_values[index] as Array)[0] is String:
				item_path += "(" + str((old_values[index] as Array)[0]) + ")"
			_lod_log_snapshot_differences(old_values[index],new_values[index],item_path)
	elif before is PackedFloat32Array or before is PackedStringArray or before is PackedInt64Array:
		_lod_log_snapshot_differences(Array(before),Array(after),path)
	else:
		print("BULWARK_LOD_DIFF: ",path," before=",before," after=",after)
