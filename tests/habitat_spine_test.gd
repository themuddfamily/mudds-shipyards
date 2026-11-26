extends SceneTree

const MODULE_SCENE := preload("res://scenes/world/modules/habitat_spine.tscn")
const WORLD_LAYER := PhysicsLayers.WORLD

## Extra simulated physics frames granted on top of the frames a wait's nominal
## duration implies. A frame count, never a wall-clock grace: the door advances in
## `_physics_process`, and only a frame budget measures the same amount of panel
## motion on a loaded box as on an idle one.
const FRAME_BUDGET_GRACE := 30

var _failures: Array[String] = []
var _test_root: Node3D


func _init() -> void:
	if OS.get_cmdline_user_args().has("--capture-approach"):
		call_deferred("_capture_forward_plus", false, false, true)
	elif OS.get_cmdline_user_args().has("--capture-galley-mugs"):
		call_deferred("_capture_forward_plus", false, true)
	elif OS.get_cmdline_user_args().has("--capture-service"):
		call_deferred("_capture_forward_plus", true)
	elif OS.get_cmdline_user_args().has("--capture"):
		call_deferred("_capture_forward_plus", false)
	else:
		call_deferred("_run")


func _run() -> void:
	_test_root = Node3D.new()
	_test_root.name = "HabitatSpineTestRoot"
	root.add_child(_test_root)

	var module := MODULE_SCENE.instantiate() as HabitatSpine
	_check(module != null, "habitat scene instantiates as HabitatSpine")
	if module == null:
		_finish()
		return
	module.position = Vector3(-17.0, 2.25, 31.0)
	module.rotation_degrees.y = -34.0
	_test_root.add_child(module)
	var synchronous_audit := module.get_audit_report()
	var synchronous_render := module.get_render_allocation_report()
	_check(
		bool(synchronous_audit.get("valid", false))
		and bool(synchronous_render.get("exact_counts", false))
		and int(synchronous_render.get("unique_material_resources", -1)) == 34,
		"Habitat is allocation-green synchronously before its ShipyardWorld parent can validate it"
	)
	await _test_staged_construction(module)
	await process_frame
	await physics_frame
	await physics_frame

	_test_identity_evidence_and_audit(module)
	_test_route_room_and_footprint_contract(module)
	_test_connector_route_cue_progression(module)
	await _test_physical_support_and_clearance(module)
	await _test_main_station_door(module)
	await _test_bunk_alcoves(module)
	_test_berth_boot_batch(module)
	await _test_common_room_glazing_and_furniture(module)
	_test_common_ceiling_light_lens_batch(module)
	_test_common_room_route_identity(module)
	_test_common_room_display(module)
	_test_arch_shadow_batches(module)
	await _test_garden_pressure_shell(module)
	_test_service_and_visual_detail(module)
	_test_manufactured_material_roles(module)
	await _test_garden_branch(module)
	await _test_negative_space(module)
	_test_collision_contract(module)
	await _test_lifecycle(module)
	await _test_cleanup(module)
	_finish()


func _test_staged_construction(reference: HabitatSpine) -> void:
	var module := MODULE_SCENE.instantiate() as HabitatSpine
	module.transform = reference.transform
	module.prepare_staged_construction()
	_test_root.add_child(module)
	_check(not module.is_construction_complete() and module.get_node_or_null(^"Structure") == null,
		"prepared Habitat leaves structure construction to its loading owner")
	var labels: Array[String] = []
	var frames: Array[int] = []
	var interrupted: Array[String] = []
	var sink := func(label: String) -> void:
		labels.append(label)
		frames.append(Engine.get_process_frames())
		_check(not module.is_construction_complete(), "Habitat phase progress does not admit unfinished metadata or collision state")
		if not interrupted.has(label) and label == "Dressing the Habitat bunks":
			interrupted.append(label)
			_detach_and_readd_staged_habitat(module)
		elif not interrupted.has(label) and label == "Finishing the Habitat common room":
			interrupted.append(label)
			call_deferred("_detach_and_readd_staged_habitat", module)
	HabitatSpine.run_staged_construction(weakref(module), sink)
	_check(not await HabitatSpine.run_staged_construction(weakref(module), sink),
		"concurrent Habitat construction cannot replace the active phase owner")
	var structure := module.get_node(^"Structure")
	_detach_and_readd_staged_habitat(module)
	await process_frame
	await process_frame
	_check(labels.size() == 1 and module.get_node(^"Structure") == structure
		and not module.is_construction_complete(), "detached first settle cannot advance or duplicate Habitat setup")
	_check(not await HabitatSpine.run_staged_construction(weakref(module), sink),
		"Habitat rejects a generation retired by its bunk-phase callback")
	var boots := module.get_node(^"Structure/PressurizedHabitatCorridor/BerthBoots")
	_check(labels.size() == 10 and module.get_bunk_markers().size() == 6
		and module.get_node(^"Structure") == structure,
		"bunk dressing and its boot batch finish once after the five garden phases")
	_check(not await HabitatSpine.run_staged_construction(weakref(module), sink)
		and labels.size() == HabitatSpine.get_staged_construction_stage_count()
		and not module.is_construction_complete(), "final Habitat phase still requires a live settle before completion")
	var source_snapshot := _snapshot_arch_sources(module)
	HabitatSpine.run_staged_construction(weakref(module), sink)
	while (module.get("_arch_shadow_batches") as Array).is_empty():
		await process_frame
	_test_arch_colour_migration(module, source_snapshot, 1)
	var first_batch := (module.get("_arch_shadow_batches") as Array)[0] as MeshInstance3D
	_check((module.get("_arch_shadow_batches") as Array).size() == 1 \
		and not module.is_construction_complete() \
		and not await HabitatSpine.run_staged_construction(weakref(module), sink),
		"staged Habitat yields after its first arch without admitting another construction owner")
	_detach_and_readd_staged_habitat(module)
	await process_frame
	await process_frame
	_check((module.get("_arch_shadow_batches") as Array).size() == 1 \
		and not module.is_construction_complete(),
		"a retired shadow-batching generation cannot advance or mark the module complete")
	var batch_counts: Array[int] = []
	var observe_batches := func() -> void:
		batch_counts.append((module.get("_arch_shadow_batches") as Array).size())
	process_frame.connect(observe_batches)
	_check(await HabitatSpine.run_staged_construction(weakref(module), sink),
		"retained Habitat resumes its pending arch settle and completes remaining batches")
	process_frame.disconnect(observe_batches)
	var bounded_frames := batch_counts.size() >= 26
	for index in range(1, batch_counts.size()):
		bounded_frames = bounded_frames and batch_counts[index] - batch_counts[index - 1] <= 1
	_check(bounded_frames and (module.get("_arch_shadow_batches") as Array)[0] == first_batch,
		"staged arch merges remain one per frame and retain completed meshes across reentry")
	var ordered_frames := frames.size() == HabitatSpine.get_staged_construction_stage_count()
	for index in range(1, frames.size()):
		ordered_frames = ordered_frames and frames[index] > frames[index - 1]
	var expected_labels: Array[String] = []
	for phase: Array in HabitatSpine.STAGED_BUILD_PHASES: expected_labels.append(phase[2] as String)
	_check(ordered_frames and labels == expected_labels and module.get_node(^"Structure") == structure
		and module.get_node(^"Structure/PressurizedHabitatCorridor/BerthBoots") == boots,
		"all Habitat phases retain their original order and owned rooms on separate loading frames")
	var staged_render := module.get_render_allocation_report()
	var direct_render := reference.get_render_allocation_report()
	# Both collar renderer paths are now authored and stable across instances.
	_test_arch_colour_migration(module, source_snapshot, 27)
	_test_arch_shadow_batches(module)
	_check(staged_render == direct_render, "staged Habitat matches the direct render allocation report")
	_check(bool(module.get_audit_report().valid), "staged Habitat passes the complete public audit: %s" % module.get_audit_report().errors)
	_check(_lifecycle_snapshot(module, true) == _lifecycle_snapshot(reference, true),
		"staged Habitat matches direct ordered body paths, layers, masks and collision shape state")
	_check(await HabitatSpine.run_staged_construction(weakref(module), sink)
		and labels == expected_labels, "completed Habitat cannot replay its setup or phase progress")
	module.queue_free()
	await process_frame
	var queued := MODULE_SCENE.instantiate() as HabitatSpine
	queued.prepare_staged_construction()
	_test_root.add_child(queued)
	var queued_ref: WeakRef = weakref(queued)
	var completion: Array[bool] = []
	var run_queued := func() -> void:
		completion.append(await HabitatSpine.run_staged_construction(queued_ref))
	run_queued.call()
	while (queued.get("_arch_shadow_batches") as Array).is_empty():
		await process_frame
	queued.queue_free()
	await process_frame
	await process_frame
	_check(queued_ref.get_ref() == null and completion == [false],
		"queued teardown during shadow batching returns failure without continuing or finishing")


func _detach_and_readd_staged_habitat(module: HabitatSpine) -> void:
	_test_root.remove_child(module)
	_test_root.add_child(module)


func _test_identity_evidence_and_audit(module: HabitatSpine) -> void:
	_check(module.get_module_id() == &"habitat-spine", "module exposes a stable identity")
	_check(bool(module.get_meta("station_module", false)), "root metadata identifies a station module")
	_check(module.is_in_group("station_modules"), "module participates in station-module discovery")
	_check(str(module.get_meta("evidence_status", "")) == "fixed_era_inspired_modern_interpretation", "root identifies a fixed-era-inspired modern interpretation")
	_check(not bool(module.get_meta("authenticated_original_geometry", true)), "root rejects an authenticated-original-geometry claim")
	_check(not bool(module.get_meta("fixed_era_provenance_verified", true)), "root preserves uncertainty about exact fixed-build provenance")

	var evidence := module.get_evidence_metadata()
	_check(int(evidence.schema_version) == HabitatSpine.SCHEMA_VERSION, "evidence report has a stable schema")
	_check(str(evidence.evidence_status) == "fixed_era_inspired_modern_interpretation", "evidence API uses the bounded status")
	_check(bool(evidence.source_bounded), "evidence API identifies source-bounded design")
	_check(not bool(evidence.authenticated_original_geometry), "evidence API never presents recovered original geometry")
	_check(not bool(evidence.fixed_era_provenance_verified), "evidence API does not authenticate the later recording's exact build")
	_check((evidence.references as PackedStringArray).size() >= 5, "evidence API exposes timestamped and documentary references")
	_check("later secondary" in str(evidence.content_note) and "No part" in str(evidence.content_note), "content note states both source tier and non-reconstruction boundary")
	_check("wholly modern" in str(evidence.content_note) and "no source describes" in str(evidence.content_note).to_lower(), "content note records the branch room as invented rather than reconstructed")
	var interpretations := evidence.modern_interpretations as PackedStringArray
	_check(interpretations.has("six-alcove arrangement and observation/common room function"), "exact room function and arrangement are disclosed as modern interpretation")
	var returned_references := evidence.references as PackedStringArray
	returned_references.append("mutation")
	_check(not (module.get_evidence_metadata().references as PackedStringArray).has("mutation"), "evidence arrays are detached from module state")

	var audit := module.get_audit_report()
	_check(bool(audit.valid), "fully constructed habitat passes its public audit")
	_check((audit.errors as PackedStringArray).is_empty(), "valid audit reports no hidden structural errors")
	_check(int(audit.bunk_count) == 6 and int(audit.chair_count) == 8, "audit exposes habitat furniture counts")
	_check(int(audit.window_pane_count) >= 9 and int(audit.service_detail_count) >= 8, "audit exposes glazing and service-detail density")
	_check(bool(audit.side_branch_open), "audit proves the side branch door is open onto its built room")
	(audit.evidence as Dictionary)["content_note"] = "mutation"
	_check(str(module.get_audit_report().evidence.content_note) != "mutation", "audit dictionaries are detached from module state")


func _test_route_room_and_footprint_contract(module: HabitatSpine) -> void:
	var expected_routes := PackedStringArray([
		"approach",
		"threshold",
		"habitat-corridor",
		"common-entry",
		"observation",
		"deferred-branch",
	])
	for route_name in expected_routes:
		var route_id := StringName(route_name)
		_check(module.has_route_marker(route_id), "route registry exposes %s" % route_name)
		_check(module.get_route_marker(route_id) != null, "route resolves to a physical Marker3D: %s" % route_name)
	_check(module.get_route_ids().size() == expected_routes.size(), "route registry has no implicit or missing entries")
	# Re-frozen local (6.1, 0.15, 20.0) -> (10.6, 0.15, 20.0), which maps
	# world (69.0, 0.15, 9.4) -> (69.0, 0.15, 4.9) in production. The old marker
	# was 4.25 m outside the garden volume while claiming that room ID.
	_check(
		module.get_route_marker(&"deferred-branch").position.is_equal_approx(Vector3(10.6, 0.15, 20.0)),
		"garden route marker holds its measured room-interior local transform"
	)
	_check(module.get_route_marker(&"unsupported-room") == null, "unknown route has no invented fallback")
	_check(module.get_route_transform(&"observation").origin.is_equal_approx(module.get_route_marker(&"observation").global_position), "route transform composes through arbitrary module transform")

	var clearance := module.get_clearance_profile()
	_check(float(clearance.connector_clear_width) >= 4.4, "connector publishes a generous player-clear width")
	_check(float(clearance.door_clear_width) >= 3.0, "doorway publishes substantially more than avatar diameter")
	_check(float(clearance.corridor_clear_width) >= 4.5, "central pressurized corridor publishes two-way clearance")
	_check(float(clearance.minimum_head_clearance) >= 4.0, "corridor head clearance exceeds avatar height by a large margin")
	_check(float(clearance.player_capsule_reference_diameter) == 0.76, "clearance contract is tied to the real player capsule diameter")

	var room_ids := module.get_room_ids()
	# 9 -> 10: the side branch garden bay is a real room now and is registered as
	# `garden-cupola`, so the registry publishes connector, corridor, common,
	# garden and six alcoves.
	_check(room_ids.size() == 10, "room registry exposes connector, corridor, common, garden, and six alcoves only")
	_check(module.get_bunk_room_ids().size() == 6, "six bunk room IDs are independently addressable")
	_check(not module.has_room(&"deferred-branch"), "route-marker ID is not misrepresented as a separate built room")
	_check(module.get_room_volume(&"unsupported-room").is_empty(), "unknown room volume has no fallback")
	for room_id in room_ids:
		var volume := module.get_room_volume(room_id)
		_check(not volume.is_empty(), "registered room has a typed occupancy volume: %s" % room_id)
		_check((volume.half_extents as Vector3).is_finite(), "room volume is finite: %s" % room_id)
		_check((volume.world_transform as Transform3D).origin.is_equal_approx(module.to_global(volume.local_center)), "room volume transforms correctly: %s" % room_id)
		_check(module.contains_room(room_id, module.to_global(volume.local_center)), "room contains its own centre: %s" % room_id)
	_check(not module.contains_room(&"habitat-corridor", module.to_global(Vector3(5.0, 1.0, 10.0))), "bunk side zone does not masquerade as central corridor occupancy")
	_check(not module.contains_room(&"observation-common", module.to_global(Vector3(0, 1.0, 10.0))), "corridor does not masquerade as common-room occupancy")

	var footprint := module.get_integration_footprint()
	_check((footprint.local_min as Vector3).x <= -9.0 and (footprint.local_max as Vector3).x >= 9.0, "footprint publishes complete observation-room width")
	_check((footprint.local_min as Vector3).z <= -4.2 and (footprint.local_max as Vector3).z >= 29.2, "footprint includes connector and rear pressure shell")
	_check((footprint.local_size as Vector3).is_equal_approx((footprint.local_max as Vector3) - (footprint.local_min as Vector3)), "footprint size is internally coherent")
	_check(module.get_module_anchor().global_transform.is_equal_approx(module.global_transform), "module anchor is the exact root connection transform")


func _test_connector_route_cue_progression(module: HabitatSpine) -> void:
	var connector := module.get_node_or_null(^"Structure/PlayerClearConnector") as Node3D
	var cues := (
		connector.find_children("ConnectorRouteLight*", "MeshInstance3D", false, false)
		if connector != null else []
	)
	_check(cues.size() == 3, "connector retains exactly three visual-only route breadcrumbs")
	if cues.size() != 3:
		return
	var expected_z := PackedFloat32Array([-3.15, -1.70, -0.25])
	var expected_width := PackedFloat32Array([0.52, 0.72, 0.92])
	var transforms_exact := true
	var widths_progress := true
	var cues_are_visual_only := true
	for index in cues.size():
		var cue := cues[index] as MeshInstance3D
		var mesh := cue.mesh
		transforms_exact = transforms_exact and cue.position.is_equal_approx(
			Vector3(0.0, 0.055, expected_z[index])
		)
		widths_progress = (
			widths_progress
			and mesh != null
			and mesh.get_aabb().size.is_equal_approx(Vector3(0.72, 0.04, 0.12))
			and is_equal_approx(mesh.get_aabb().size.x * cue.scale.x, expected_width[index])
			and is_equal_approx(cue.scale.y, 1.0)
			and is_equal_approx(cue.scale.z, 1.0)
		)
		cues_are_visual_only = cues_are_visual_only and cue.get_child_count() == 0
	var teal_material := (cues[0] as MeshInstance3D).material_override
	var amber_sign := module.get_node_or_null(
		^"Structure/PlayerClearConnector/Sign_CREW_HABITAT__COMMON_ROOM_AHEAD"
	) as MeshInstance3D
	_check(
		transforms_exact and widths_progress,
		"entry breadcrumbs widen toward the unchanged pressure-door threshold"
	)
	_check(
		(cues[1] as MeshInstance3D).material_override == teal_material
		and amber_sign != null
		and (cues[2] as MeshInstance3D).material_override == amber_sign.material_override,
		"teal travel cues resolve into the Habitat's established amber threshold colour"
	)
	_check(
		amber_sign != null
		and (amber_sign.mesh as TextMesh).text == "CREW HABITAT // COMMON ROOM AHEAD"
		and amber_sign.position.is_equal_approx(Vector3(0.0, 3.85, 0.10))
		and amber_sign.rotation_degrees.is_equal_approx(Vector3(0.0, 180.0, 0.0)),
		"approach legend identifies the crew habitat and truthfully marks the common room ahead"
	)
	_check(
		cues_are_visual_only
		and connector.find_children("ConnectorRouteLight*", "CollisionObject3D", false, false).is_empty(),
		"route-cue polish adds no collision or interaction authority"
	)


func _test_physical_support_and_clearance(module: HabitatSpine) -> void:
	var route_samples := PackedVector3Array([
		Vector3(0, 1.08, -3.2),
		Vector3(0, 1.08, -0.75),
		Vector3(0, 1.08, 1.55),
		Vector3(0, 1.08, 5.0),
		Vector3(0, 1.08, 10.0),
		Vector3(0, 1.08, 16.5),
		Vector3(0, 1.08, 19.0),
		Vector3(-2.0, 1.08, 21.3),
		Vector3(-2.0, 1.08, 23.2),
		Vector3(0, 1.08, 24.2),
	])
	var every_sample_supported := true
	for sample in route_samples:
		var support := await _ray_local(module, sample + Vector3.UP * 0.75, Vector3(sample.x, -0.75, sample.z))
		if support.is_empty():
			every_sample_supported = false
		elif absf(module.to_local(support.position).y) > 0.03:
			every_sample_supported = false
	_check(every_sample_supported, "connector-to-common route has continuous collision support at floor elevation")

	# Open the only supported path before testing a real player-size collision
	# envelope through its threshold.
	var main_access := module.get_main_access()
	_check(main_access.interact(module), "main habitat access accepts interaction before clearance test")
	var clearance_access_opened := await _wait_for_door_state(main_access, StationDoor.DoorState.OPEN, 1.5)
	_check(clearance_access_opened, "main access opens fully inside its physics-frame budget before the clearance sweep")
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.94
	var every_sample_clear := true
	for sample in route_samples:
		var hits := await _intersect_shape_local(module, capsule, Transform3D(Basis.IDENTITY, sample), 24)
		if not hits.is_empty():
			every_sample_clear = false
	_check(every_sample_clear, "real player capsule clears the supported connector, corridor, table detour, and common route")

	var connector_crossing := await _ray_local(module, Vector3(-2.2, 1.15, -1.4), Vector3(2.2, 1.15, -1.4))
	_check(connector_crossing.is_empty(), "published connector width is free of hidden collision")
	var corridor_crossing := await _ray_local(module, Vector3(-2.2, 1.15, 10.0), Vector3(2.2, 1.15, 10.0))
	_check(corridor_crossing.is_empty(), "published central corridor width is free of hidden collision")
	var head_clearance := await _ray_local(module, Vector3(0, 0.2, 10.0), Vector3(0, 4.0, 10.0))
	_check(head_clearance.is_empty(), "central corridor preserves its published four-metre head clearance")


func _test_main_station_door(module: HabitatSpine) -> void:
	var door := module.get_main_access()
	_check(door != null, "main access is exposed as reusable StationDoor")
	if door == null:
		return
	_check(door.collision_layer == PhysicsLayers.INTERACTABLE and door.collision_mask == 0, "main access follows canonical interaction collision contract")
	_check(not door.locked and not door.deferred_access, "supported habitat route is usable rather than decorative")
	_check(str(door.get_meta("evidence_status")) == "fixed_era_inspired_modern_interpretation", "door preserves habitat evidence status")
	_check("HABITAT ACCESS" in door.get_interaction_prompt(), "door prompt identifies habitat access")
	_check(door.is_open() and not door.is_portal_blocked(), "clearance setup left the main access fully open")
	var open_hit := await _ray_through_door(door)
	_check(open_hit.is_empty(), "open StationDoor exposes an unobstructed physical threshold")
	_check(door.interact(module), "main StationDoor accepts a close interaction")
	var main_access_closed := await _wait_for_door_state(door, StationDoor.DoorState.CLOSED, 1.5)
	_check(main_access_closed, "main StationDoor completes its closing motion inside its physics-frame budget")
	_check(door.is_portal_blocked(), "closed main access restores its physical pressure barrier")
	var closed_hit := await _ray_through_door(door)
	_check(not closed_hit.is_empty(), "closed StationDoor blocks a real physics ray")
	_check(door.interact(module), "main StationDoor reopens repeatably")
	var main_access_reopened := await _wait_for_door_state(door, StationDoor.DoorState.OPEN, 1.5)
	_check(main_access_reopened, "the second opening completes inside its physics-frame budget")
	_check(door.is_open(), "main StationDoor completes a second opening lifecycle")


func _test_bunk_alcoves(module: HabitatSpine) -> void:
	_check(module.get_bunk_count() == 6, "module constructs six physical bunk alcoves")
	_check(module.get_bunk_markers().size() == 6, "module exposes one marker per bunk alcove")
	var bunks: Array[Node3D] = []
	for index in 6:
		var bunk := module.get_node_or_null("Structure/PressurizedHabitatCorridor/BunkAlcove%02d" % (index + 1)) as Node3D
		if bunk != null:
			bunks.append(bunk)
	_check(bunks.size() == 6, "six independently addressable bunk roots exist in the scene tree")
	for index in 6:
		var bunk := bunks[index] as Node3D
		var room_id := StringName("bunk-alcove-%02d" % (index + 1))
		_check(bool(bunk.get_meta("station_bunk_alcove", false)), "bunk root is semantically tagged: %s" % room_id)
		_check(str(bunk.get_meta("evidence_status")) == "fixed_era_inspired_modern_interpretation", "bunk keeps bounded evidence status: %s" % room_id)
		var volume := module.get_room_volume(room_id)
		var center := volume.local_center as Vector3
		var floor_hit := await _ray_local(module, center + Vector3.UP * 0.6, Vector3(center.x, -0.7, center.z))
		_check(not floor_hit.is_empty(), "bunk alcove has collision-backed floor: %s" % room_id)
		if not floor_hit.is_empty():
			_check(absf(module.to_local(floor_hit.position).y) < 0.03, "bunk floor joins corridor elevation: %s" % room_id)
		_check(module.contains_room(room_id, module.to_global(center)), "bunk centre lies in published occupancy volume: %s" % room_id)
		_check(not module.contains_room(room_id, module.to_global(Vector3(0, 1.0, center.z))), "central corridor is outside bunk occupancy: %s" % room_id)
		_check(bunk.get_node_or_null("BunkPlinth") is StaticBody3D and bunk.get_node_or_null("Mattress") is StaticBody3D, "bunk sleeping surface is physically backed: %s" % room_id)
		var pillow := bunk.get_node_or_null("Pillow") as MeshInstance3D
		var curtain := bunk.get_node_or_null("BerthLife/BerthCurtain") as MeshInstance3D
		var linen := pillow.material_override as StandardMaterial3D if pillow != null else null
		_check(
			linen != null and curtain != null
			and linen == curtain.material_override
			and linen.albedo_color.is_equal_approx(Color("d8cfc0"))
			and not linen.clearcoat_enabled and not linen.emission_enabled
			and is_equal_approx(linen.roughness, 0.9),
			"bunk pillow reads as matte pale bedding using existing curtain linen: %s" % room_id
		)
		_check(
			pillow != null and pillow.get_child_count() == 0
			and pillow.position.is_equal_approx(Vector3((-1.0 if index < 3 else 1.0) * 0.94, 0.88, 0.88))
			and pillow.mesh.get_aabb().size.is_equal_approx(Vector3(1.0, 0.16, 0.52)),
			"pillow finish preserves its existing visual-only extent and placement: %s" % room_id
		)
		# Phase 10 coplanar-seam fix. The head laps over both jambs, so authored
		# at the jambs' own x it put `shell_light` and `shell_mid` on one plane
		# over the lap and the two finishes fought there from the lane. It now
		# carries a real reveal.
		var jamb := bunk.get_node_or_null("BerthLife/MouthJambForward") as Node3D
		# The head is foldable dressing; resolve it through the batch index so the
		# reveal is measured from its own authored placement either way.
		var head := StationDressingBatch.find_authored_piece(
			bunk.get_node_or_null("BerthLife"), "MouthHead"
		)
		var reveal := 0.0
		if jamb != null and not head.is_empty():
			reveal = absf((head["transform"] as Transform3D).origin.x) - absf(jamb.position.x)
		_check(
			jamb != null and not head.is_empty()
				and is_equal_approx(reveal, HabitatSpine.BUNK_MOUTH_HEAD_STANDOFF),
			"bunk mouth head stands off its jambs rather than sharing their plane: %s" % room_id
		)


func _test_berth_boot_batch(module: HabitatSpine) -> void:
	var corridor := module.get_node_or_null(^"Structure/PressurizedHabitatCorridor") as Node3D
	var batch := corridor.get_node_or_null(^"BerthBoots") as MultiMeshInstance3D if corridor != null else null
	_check(
		batch != null and batch.multimesh != null,
		"eight occupied-berth boots resolve through one visual-only MultiMesh"
	)
	if batch == null or batch.multimesh == null:
		return
	var expected: Array[Transform3D] = []
	for bunk_index in HabitatSpine.BUNK_BERTH_OCCUPANCY.size():
		if not bool(HabitatSpine.BUNK_BERTH_OCCUPANCY[bunk_index]):
			continue
		var bunk := module.get_node_or_null(
			"Structure/PressurizedHabitatCorridor/BunkAlcove%02d" % (bunk_index + 1)
		) as Node3D
		if bunk == null:
			continue
		var inboard := 1.0 if bunk_index < 3 else -1.0
		for boot_z in [-0.16, 0.16]:
			expected.append(
				bunk.transform * Transform3D(
					Basis.from_euler(Vector3(0, deg_to_rad(inboard * 7.0), 0)),
					Vector3(inboard * 0.42, 0.0775, float(boot_z))
				)
			)
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var transforms_exact := authored.size() == expected.size()
	for index in mini(authored.size(), expected.size()):
		transforms_exact = transforms_exact and (authored[index] as Transform3D).is_equal_approx(
			expected[index]
		)
	_check(
		batch.multimesh.instance_count == HabitatSpine.BERTH_BOOT_COPY_COUNT
		and transforms_exact
		and batch.multimesh.mesh.get_aabb().size.is_equal_approx(Vector3(0.14, 0.155, 0.32))
		and batch.material_override == (module.find_child("MessBoot", true, false) as MeshInstance3D).material_override
		and batch.get_child_count() == 0
		and batch.find_children("*", "CollisionObject3D", true, false).is_empty()
		and bool(batch.get_meta("visual_detail_only", false)),
		"berth-boot batch preserves all leather copies and transforms without collision or berth authority"
	)


func _test_common_room_glazing_and_furniture(module: HabitatSpine) -> void:
	_check(module.get_chair_count() == 8, "observation/common area contains eight physical chairs")
	var chairs := module.find_children("CommonChair*", "Node3D", true, false)
	_check(chairs.size() == 8, "eight independently addressable common-chair roots exist")
	var all_chairs_tagged := true
	for chair in chairs:
		all_chairs_tagged = all_chairs_tagged and bool(chair.get_meta("station_chair", false))
		all_chairs_tagged = all_chairs_tagged and chair.get_node_or_null("Seat") is StaticBody3D
	_check(all_chairs_tagged, "every common chair is tagged and collision-backed")
	var material_audit := module.get_observation_chair_material_audit()
	var render_before_material_probe := module.get_render_allocation_report()
	_check(
		bool(material_audit.valid)
		and StringName(material_audit.evidence_status) == &"modern_interpretation"
		and int(material_audit.backrest_count) == 8
		and int(material_audit.collision_count) == 8
		and (material_audit.albedo as Color).is_equal_approx(
			HabitatSpine.OBSERVATION_BACKREST_COLOR
		)
		and is_equal_approx(
			float(material_audit.roughness),
			HabitatSpine.OBSERVATION_BACKREST_ROUGHNESS
		)
		and int(material_audit.node_delta) == 0
		and int(material_audit.light_delta) == 0
		and int(material_audit.geometry_submission_delta) == 0
		and int(material_audit.material_resource_delta) == 1
		and int(render_before_material_probe.unique_material_resources) == 34
		and bool(render_before_material_probe.exact_counts),
		"eight chair-only modern backrests lift albedo/response with no geometry, collision, light, or submission growth"
	)
	var bearings_exact := true
	var bearing_triangles_after := 0
	for chair in chairs:
		var piece := StationDressingBatch.find_authored_piece(chair, "Bearing")
		var mesh := piece.get("mesh") as TorusMesh
		if mesh == null:
			bearings_exact = false
			continue
		bearing_triangles_after += TorusGeometryBudget.triangles_of(mesh)
		var placement: Transform3D = piece.transform
		bearings_exact = bearings_exact \
			and placement.origin.is_equal_approx(Vector3(0.0, 0.72, 0.0)) \
			and placement.basis == Basis.IDENTITY \
			and (piece.materials as Array)[0] == (module.get("_materials") as Dictionary)["copper"] \
			and StringName((piece.metadata as Dictionary).get(TorusGeometryBudget.PROFILE_META, &"")) 				== TorusGeometryBudget.PROFILE_OCCLUDED_CHAIR_BEARING \
			and is_equal_approx(mesh.inner_radius, 0.16) and is_equal_approx(mesh.outer_radius, 0.24) \
			and mesh.rings == 24 and mesh.ring_segments == 8 \
			and is_equal_approx(TorusGeometryBudget.nearest_view_for(mesh), 1.0) \
			and mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() == 384 * 3 \
			and mesh.get_surface_count() == 1
	_check(bearings_exact and bearing_triangles_after == 3072,
		"eight indexed chair bearings retain exact copper, poses and the finalized 24x8/384-triangle profile")
	await _test_common_chair_batches(module, chairs)

	_check(module.get_window_pane_count() >= 9, "common area exposes broad multi-pane glazing")
	var glazing := module.find_children("*", "StaticBody3D", true, false).filter(
		func(candidate: Node) -> bool: return bool(candidate.get_meta("station_glazing", false))
	)
	_check(glazing.size() >= 9, "broad glazing uses independent StaticBody pressure barriers")
	var all_glazing_tagged := true
	for pane in glazing:
		all_glazing_tagged = all_glazing_tagged \
			and bool(pane.get_meta("station_glazing", false)) \
			and bool(pane.get_meta("physical_pressure_barrier", false))
	_check(all_glazing_tagged, "every pane advertises physical pressure-barrier semantics")
	var rear_glass_hit := await _ray_local(module, Vector3(1.85, 2.5, 26.8), Vector3(1.85, 2.5, 30.0))
	_check(not rear_glass_hit.is_empty(), "rear observation glazing physically contains the room")
	if not rear_glass_hit.is_empty():
		_check(bool((rear_glass_hit.collider as Node).get_meta("station_glazing", false)), "rear sightline terminates on glazing rather than invisible wall")
	var outside_point := module.to_global(Vector3(0, 1.0, 30.0))
	_check(not module.contains_room(&"observation-common", outside_point), "space beyond broad window is outside common-room volume")


func _test_common_chair_batches(module: HabitatSpine, chairs: Array) -> void:
	var shared: Mesh
	var exact := chairs.size() == 8
	var bodies := 0
	var shapes := 0
	var backrests_exact := true
	var back_size := Vector3(0.92, 1.28, 0.2)
	var original_back_mesh := StationSurfaceKit.rounded_box_mesh_with_bevel_cached(
		back_size, StationSurfaceKit.proportional_bevel_for_size(back_size, 0.18), {},
		StationSurfaceKit.BevelUV.UNIT_PER_QUAD
	)
	var bounds := AABB()
	var source_box_union := AABB()
	var first_bound := true
	var first_vertex := true
	for chair in chairs:
		var visual := chair.get_node_or_null("ChairRenderBatch") as MeshInstance3D
		if visual == null or visual.mesh == null or visual.mesh.get_surface_count() != 5:
			exact = false
			continue
		if shared == null:
			shared = visual.mesh
		exact = exact and visual.mesh == shared and visual.transform == Transform3D.IDENTITY \
			and visual.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON \
			and visual.layers == 1 and visual.lod_bias == 1.0 \
			and visual.material_override == null and visual.material_overlay == null \
			and visual.get_groups().is_empty() and visual.get_child_count() == 0 \
			and chair.find_children("*", "MeshInstance3D", true, false).size() == 2 \
			and chair.find_children("*", "StationSeat", true, false).size() == 1
		var pieces := StationDressingBatch.authored_piece_index(visual)
		exact = exact and pieces.size() == 8
		var back := chair.get_node_or_null("Back") as StaticBody3D
		var back_mesh := chair.get_node_or_null("Back/Mesh") as MeshInstance3D
		var back_collision := chair.get_node_or_null("Back/Collision") as CollisionShape3D
		var back_exact := back != null and back_mesh != null and back_collision != null
		if back_exact:
			bodies += 1
			shapes += 1
			back_exact = back.position == Vector3(0, 1.43, -0.38) \
				and back.rotation_degrees.is_equal_approx(Vector3(-6, 0, 0)) \
				and back.scale == Vector3.ONE and back.collision_layer == WORLD_LAYER and back.collision_mask == 0 \
				and back_mesh.transform == Transform3D.IDENTITY and back_mesh.visible \
				and back_mesh.layers == 1 and back_mesh.lod_bias == 1.0 \
				and back_mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON \
				and back_mesh.gi_mode == GeometryInstance3D.GI_MODE_STATIC \
				and back_mesh.material_override == (module.get("_materials") as Dictionary)["observation_backrest"] \
				and back_mesh.material_overlay == null and back_mesh.get_groups().is_empty() \
				and back_mesh.mesh != null and back_mesh.mesh.get_surface_count() == 1 \
				and back_mesh.mesh.surface_get_arrays(0) == original_back_mesh.surface_get_arrays(0) \
				and back_collision.transform == Transform3D.IDENTITY and not back_collision.disabled \
				and back_collision.shape is BoxShape3D \
				and (back_collision.shape as BoxShape3D).size == back_size
		backrests_exact = backrests_exact and back_exact
		for piece: Dictionary in pieces:
			var source_mesh := piece.mesh as Mesh
			var placement: Transform3D = piece.transform
			var piece_bound := (placement * source_mesh.get_aabb()).abs()
			if first_bound:
				source_box_union = piece_bound
				first_bound = false
			else:
				source_box_union = source_box_union.merge(piece_bound)
			# A rotated chamfered box does not occupy its AABB's sharp corners.
			# Exact baked bounds follow the original vertices, while the transformed
			# source boxes remain an independent conservative enclosure below.
			var source_vertices: PackedVector3Array = source_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for vertex in source_vertices:
				var point := placement * vertex
				if first_vertex:
					bounds = AABB(point, Vector3.ZERO)
					first_vertex = false
				else:
					bounds = bounds.expand(point)
			exact = exact and String(piece.name) != "Back" and source_mesh != shared \
				and source_mesh.get_surface_count() == 1 \
				and source_mesh.get_aabb() == (piece.aabb as AABB) \
				and visual.get_active_material(int(piece.surface_index)) == (piece.materials as Array)[0]
			var body := chair.get_node_or_null(NodePath(String(piece.name))) as StaticBody3D
			if body != null:
				bodies += 1
				var collision := body.get_node_or_null("Collision") as CollisionShape3D
				exact = exact and body.transform == placement and body.collision_layer == WORLD_LAYER \
					and body.collision_mask == 0 and collision != null and not collision.disabled
				if collision != null:
					shapes += 1
					var expected_size: Vector3 = piece.aabb.size
					if collision.shape is BoxShape3D:
						exact = exact and (collision.shape as BoxShape3D).size.is_equal_approx(expected_size)
					elif collision.shape is CylinderShape3D:
						var cylinder := collision.shape as CylinderShape3D
						exact = exact and is_equal_approx(cylinder.height, expected_size.y) \
							and is_equal_approx(cylinder.radius * 2.0, expected_size.x)
					else:
						exact = false
		for surface_index in 5:
			exact = exact and _chair_surface_matches_sources(visual, pieces, surface_index)
	_check(exact and bodies == 32 and shapes == 32,
		"eight independently owned five-finish batches retain original geometry channels, materials, seats and all 32 collider poses")
	_check(backrests_exact,
		"eight backrests retain their original body-to-mesh hierarchy, GPU transforms, mesh channels, material and renderer state")
	_check(shared != null and shared.get_aabb().is_equal_approx(bounds),
		"the baked chair retains the exact bound of its transformed original vertices")
	_check(shared != null and source_box_union.grow(0.00001).encloses(shared.get_aabb()),
		"the transformed original source boxes conservatively enclose the baked chair")
	if chairs.size() < 2:
		return
	var first := chairs[0] as Node3D
	var other := chairs[1] as Node3D
	var first_visual := first.get_node("ChairRenderBatch") as MeshInstance3D
	var other_visual := other.get_node("ChairRenderBatch") as MeshInstance3D
	var first_back := first.get_node("Back/Mesh") as MeshInstance3D
	var other_back := other.get_node("Back/Mesh") as MeshInstance3D
	var other_pose := other_visual.global_transform
	var other_back_pose := other_back.global_transform
	var original_pose := first.transform
	first.hide()
	_check(not first_visual.is_visible_in_tree() and not first_back.is_visible_in_tree() \
		and other_visual.is_visible_in_tree() and other_back.is_visible_in_tree(),
		"hiding one chair hides both its renderers and leaves the other seven chairs independently visible")
	first.show()
	first.position += Vector3(0.17, 0.0, 0.0)
	_check(first_visual.global_transform == first.global_transform \
		and first_back.global_transform == first.global_transform * (first.get_node("Back") as Node3D).transform \
		and other_visual.global_transform == other_pose and other_back.global_transform == other_back_pose,
		"moving one chair carries both its renderers without moving another chair")
	first.transform = original_pose
	var backrest := first_back.material_override
	first_back.material_override = (module.get("_materials") as Dictionary)["fabric_dark"]
	_check(not bool(module.get_observation_chair_material_audit().valid) \
		and module.get_validation_errors().has("observation backrest material scope drift") \
		and other_back.material_override == backrest,
		"the material audit rejects a real wrong backrest binding without contaminating another chair")
	first_back.material_override = backrest
	_check(bool(module.get_observation_chair_material_audit().valid), "restoring the actual binding restores the chair material contract")
	var arm_material := first_visual.get_active_material(4)
	first_visual.set_surface_override_material(4, backrest)
	_check(not bool(module.get_observation_chair_material_audit().valid) \
		and module.get_validation_errors().has("observation arm material hierarchy drift") \
		and other_visual.get_active_material(4) == arm_material,
		"the material audit rejects a real wrong baked arm binding without contaminating another chair")
	first_visual.set_surface_override_material(4, arm_material)
	_check(bool(module.get_observation_chair_material_audit().valid), "restoring the baked binding restores the chair material contract")
	# Query the unchanged physical seat after the independent transform exercise.
	await physics_frame
	var seat := first.get_node("Seat") as StaticBody3D
	var hit := await _ray_local(module, module.to_local(first.to_global(Vector3(0, 1.5, 0))), module.to_local(first.to_global(Vector3(0, 0.1, 0))))
	_check(not hit.is_empty() and hit.collider == seat, "the drawn cushion still has its original physical seat below it")


func _chair_surface_matches_sources(visual: MeshInstance3D, pieces: Array, surface_index: int) -> bool:
	var actual := visual.mesh.surface_get_arrays(surface_index)
	var positions: PackedVector3Array = actual[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = actual[Mesh.ARRAY_NORMAL]
	var tangents: PackedFloat32Array = actual[Mesh.ARRAY_TANGENT]
	var uvs: PackedVector2Array = actual[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = actual[Mesh.ARRAY_INDEX]
	var vertex_offset := 0
	var index_offset := 0
	for piece: Dictionary in pieces:
		if int(piece.surface_index) != surface_index:
			continue
		var source := (piece.mesh as Mesh).surface_get_arrays(0)
		var source_positions: PackedVector3Array = source[Mesh.ARRAY_VERTEX]
		var source_normals: PackedVector3Array = source[Mesh.ARRAY_NORMAL]
		var source_tangents: PackedFloat32Array = source[Mesh.ARRAY_TANGENT]
		var source_uvs: PackedVector2Array = source[Mesh.ARRAY_TEX_UV]
		var placement: Transform3D = piece.transform
		var normal_basis := placement.basis.inverse().transposed()
		if positions.size() < vertex_offset + source_positions.size():
			return false
		for index in source_positions.size():
			var at := vertex_offset + index
			var expected_tangent := placement.basis * Vector3(source_tangents[index * 4], source_tangents[index * 4 + 1], source_tangents[index * 4 + 2])
			var actual_tangent := Vector3(tangents[at * 4], tangents[at * 4 + 1], tangents[at * 4 + 2])
			if positions[at].distance_to(placement * source_positions[index]) > 0.00001 \
				or normals[at].distance_to((normal_basis * source_normals[index]).normalized()) > 0.0002 \
				or not uvs[at].is_equal_approx(source_uvs[index]) \
				or actual_tangent.distance_to(expected_tangent) > 0.0002 \
				or tangents[at * 4 + 3] != source_tangents[index * 4 + 3]:
				return false
		for channel in [Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_COLOR]:
			var source_values = source[channel]
			var actual_values = actual[channel]
			for index in source_positions.size():
				var expected_value = Vector2.ZERO if channel == Mesh.ARRAY_TEX_UV2 else Color.WHITE
				if source_values != null and source_values.size() > 0:
					expected_value = source_values[index]
				if actual_values != null and actual_values.size() > 0:
					if actual_values[vertex_offset + index] != expected_value:
						return false
				elif source_values != null and source_values.size() > 0:
					return false
		var source_indices := PackedInt32Array()
		if source[Mesh.ARRAY_INDEX] is PackedInt32Array:
			source_indices = source[Mesh.ARRAY_INDEX]
		if source_indices.is_empty():
			for index in source_positions.size():
				source_indices.append(index)
		for index in source_indices:
			if index_offset >= indices.size() or indices[index_offset] != vertex_offset + index:
				return false
			index_offset += 1
		vertex_offset += source_positions.size()
	return positions.size() == vertex_offset and indices.size() == index_offset


func _test_common_room_display(module: HabitatSpine) -> void:
	var goods := module.get_node(^"Structure/ObservationCommon/CommonSoftGoods") as Node3D
	var display := goods.get_node_or_null(^"CommonRoomTableDisplay") as MeshInstance3D
	_check(display != null and display.mesh is ArrayMesh and display.mesh.get_surface_count() == 1,
		"common-room screen draws its purpose through one static quad surface")
	if display == null or not (display.mesh is ArrayMesh) or display.mesh.get_surface_count() != 1:
		return
	var arrays := display.mesh.surface_get_arrays(0)
	var vertices := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
	var uvs := arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array
	var normals := arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array
	var clear_and_facing := vertices.size() == 6 and uvs.size() == 6 and normals.size() == 6
	if clear_and_facing:
		for index in vertices.size():
			var vertex := vertices[index]
			# Packed ArrayMesh normals decode with a small angular quantization error.
			clear_and_facing = clear_and_facing and normals[index].distance_to(Vector3.UP) <= 0.00005 \
				and is_equal_approx(vertex.y, 1.383) and absf(vertex.x) <= 0.6101 \
				and absf(vertex.z - 21.45) <= 0.2951 and vertex.y > 1.381
		for triangle in 2:
			var start := triangle * 3
			clear_and_facing = clear_and_facing and (vertices[start + 1] - vertices[start]).cross(vertices[start + 2] - vertices[start]).dot(Vector3.UP) < 0.0
		clear_and_facing = clear_and_facing and uvs[0].is_equal_approx(Vector2.ZERO) \
			and uvs[1].is_equal_approx(Vector2.RIGHT) and uvs[2].is_equal_approx(Vector2.ONE)
	_check(clear_and_facing, "two clockwise tabletop triangles clear the old strips and map readable artwork toward the entry")
	var material := display.material_override as StandardMaterial3D
	_check(material != null and material.albedo_texture == HabitatSpine.COMMON_ROOM_DISPLAY_ATLAS \
		and material.albedo_texture.get_size() == Vector2(512.0, 256.0) \
		and material.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED and not material.emission_enabled,
		"loaded tabletop artwork uses one non-emissive atlas in source and exported packages")
	_check(display.get_meta("common_room_display_labels") == ["COMMON ROOM", "REST", "REFRESHMENTS"] \
		and display.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
		and display.get_child_count() == 0 and not display.is_processing(),
		"static room identity adds no interaction, light, collision or animation")
	var retained := true
	for path in [^"TableDisplayBezel", ^"TableDisplayPanel01", ^"TableDisplayPanel02", ^"TableDisplayCursor"]:
		retained = retained and goods.get_node_or_null(path) is MeshInstance3D
	_check(retained, "original tabletop dressing identities remain behind the display")


func _test_common_room_route_identity(module: HabitatSpine) -> void:
	var common := module.get_node_or_null(^"Structure/ObservationCommon") as Node3D
	var ceiling := common.get_node_or_null(^"CommonCeiling") as StaticBody3D if common != null else null
	var ceiling_shape_node := (
		ceiling.get_node_or_null(^"Collision") as CollisionShape3D if ceiling != null else null
	)
	var ceiling_shape := (
		ceiling_shape_node.shape as BoxShape3D if ceiling_shape_node != null else null
	)
	var ceiling_underside := (
		ceiling.position.y - ceiling_shape.size.y * 0.5 if ceiling_shape != null else -INF
	)
	var materials := module.get("_materials") as Dictionary
	var brass := materials.get("brass") as StandardMaterial3D
	var structural := materials.get("structural") as StandardMaterial3D
	var cadence_exact := common != null and brass != null and structural != null
	var visual_only := cadence_exact
	var wholly_inside_room_shell := cadence_exact and ceiling_shape != null
	var walking_camera_position := Vector3(0.0, 2.5, 18.7)
	var walking_camera_forward := (
		Vector3(0.0, 1.65, 27.5) - walking_camera_position
	).normalized()
	var forward_waypoints_in_view := 0
	for rib_index in HabitatSpine.COMMON_PRESSURE_RIB_Z_POSITIONS.size():
		var rib := common.get_node_or_null(
			NodePath("CommonPressureRib%02d" % rib_index)
		) as Node3D if common != null else null
		var expected_material: Material = (
			brass
			if HabitatSpine.COMMON_PRESSURE_RIB_WAYPOINT_INDICES.has(rib_index)
			else structural
		)
		var segments := _arch_colour_pieces(module, rib)
		cadence_exact = cadence_exact and rib != null and segments.size() == 14
		visual_only = (
			visual_only
			and rib != null
			and bool(rib.get_meta("visual_detail_only", false))
			and rib.find_children("*", "CollisionObject3D", true, false).is_empty()
		)
		for segment in segments:
			var mesh: Dictionary = segment
			var segment_bounds: AABB = mesh.transform * mesh.mesh.get_aabb()
			cadence_exact = (
				cadence_exact
				and mesh.material_override == expected_material
				and is_equal_approx(
					mesh.transform.origin.z,
					float(HabitatSpine.COMMON_PRESSURE_RIB_Z_POSITIONS[rib_index])
				)
			)
			wholly_inside_room_shell = (
				wholly_inside_room_shell
				and segment_bounds.position.y >= HabitatSpine.MINIMUM_HEAD_CLEARANCE
				and segment_bounds.end.y < ceiling_underside
				and segment_bounds.position.x > -7.29
				and segment_bounds.end.x < 7.29
				and (rib_index != 0 or segment_bounds.position.z > 18.11)
				and (
					rib_index != HabitatSpine.COMMON_PRESSURE_RIB_Z_POSITIONS.size() - 1
					or segment_bounds.end.z < 28.29
				)
			)
			visual_only = visual_only and (mesh.batch as MultiMeshInstance3D).get_child_count() == 0
		if (
			HabitatSpine.COMMON_PRESSURE_RIB_WAYPOINT_INDICES.has(rib_index)
			and float(HabitatSpine.COMMON_PRESSURE_RIB_Z_POSITIONS[rib_index])
				> walking_camera_position.z
		):
			var crown := Vector3(
				0.0,
				HabitatSpine.COMMON_PRESSURE_RIB_CROWN_HEIGHT,
				float(HabitatSpine.COMMON_PRESSURE_RIB_Z_POSITIONS[rib_index])
			)
			var camera_to_crown := (crown - walking_camera_position).normalized()
			if walking_camera_forward.angle_to(camera_to_crown) < deg_to_rad(27.0):
				forward_waypoints_in_view += 1
	_check(
		cadence_exact
		and not brass.emission_enabled
		and not structural.emission_enabled,
		"five retained common-room ribs alternate dark structure with three non-emissive brass route waypoints"
	)
	_check(
		wholly_inside_room_shell,
		"common-room route ribs sit below the opaque ceiling, above four-metre clearance, and clear every wall header"
	)
	_check(
		forward_waypoints_in_view == 2,
		"both forward brass waypoint crowns fall inside the live common-room walking camera's view cone"
	)
	_check(
		visual_only,
		"common-room waypoint cadence remains visual-only with no collision or interaction authority"
	)


## Triangle count of a single-surface mesh, used to hold the shadow-only copies
## to their published recipe and to their published cost.
func _mesh_triangles(mesh: Mesh) -> int:
	if mesh == null or mesh.get_surface_count() != 1:
		return -1
	var arrays := mesh.surface_get_arrays(0)
	var indices = arrays[Mesh.ARRAY_INDEX]
	if indices != null and (indices as PackedInt32Array).size() > 0:
		return (indices as PackedInt32Array).size() / 3
	return (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3



func _arch_colour_pieces(module: HabitatSpine, arch: Node3D) -> Array:
	var batches: Array = module.get("_arch_shadow_batches")
	var pieces: Array = module.get("_arch_visual_pieces")
	for index in batches.size():
		if batches[index].get_parent() == arch:
			return pieces[index]
	return []


func _snapshot_arch_sources(module: HabitatSpine) -> Array:
	var snapshots: Array = []
	for sources: Array in module.get("_arch_shadow_sources"):
		var pieces: Array = []
		for source: MeshInstance3D in sources:
			pieces.append({"node": weakref(source), "mesh": source.mesh,
				"material": source.material_override, "transform": source.transform,
				"room_transform": source.get_parent().transform * source.transform,
				"lod_bias": source.lod_bias})
		snapshots.append(pieces)
	return snapshots


func _test_arch_colour_migration(module: HabitatSpine, snapshots: Array, completed: int) -> void:
	var source_rosters: Array = module.get("_arch_shadow_sources")
	var pieces: Array = module.get("_arch_visual_pieces")
	var batches: Array = module.get("_arch_visual_batches")
	var exact := pieces.size() == completed
	for arch_index in snapshots.size():
		var migrated := arch_index < completed
		exact = exact and (source_rosters[arch_index].is_empty() if migrated else source_rosters[arch_index].size() == 14)
		for piece_index in snapshots[arch_index].size():
			var original: Dictionary = snapshots[arch_index][piece_index]
			if not migrated:
				exact = exact and original.node.get_ref() == source_rosters[arch_index][piece_index]
				continue
			var piece: Dictionary = pieces[arch_index][piece_index]
			var batch: MultiMeshInstance3D = piece.batch
			var transforms: Array = batch.get_meta("authored_instance_transforms", [])
			exact = exact and original.node.get_ref() == null and piece.mesh == original.mesh \
				and piece.material_override == original.material and piece.transform == original.transform \
				and batch.lod_bias == original.lod_bias \
				and (transforms[piece.instance_index] * piece.arc_piece_transform).is_equal_approx(original.room_transform)
	var drawn_copies := 0
	var colour_triangles := 0
	for batch: MultiMeshInstance3D in batches:
		var transforms: Array = batch.get_meta("authored_instance_transforms", [])
		var typed: Array[Transform3D] = []
		for value: Transform3D in transforms: typed.append(value)
		var expected_bounds := AABB()
		for index in transforms.size():
			var transformed: AABB = transforms[index] * batch.multimesh.mesh.get_aabb()
			expected_bounds = transformed if index == 0 else expected_bounds.merge(transformed)
		exact = exact and batch.multimesh.instance_count == transforms.size() \
			and batch.multimesh.visible_instance_count == -1 \
			and batch.multimesh.custom_aabb.is_equal_approx(expected_bounds) \
			and batch.get_child_count() == 0 and batch.get_script() == null
		# The encoded buffer is engine-owned in headless mode. Test the same
		# production encoder independently against each live authored transform.
		var expected: PackedFloat32Array = module.call("_encode_multimesh_transforms", typed)
		if DisplayServer.get_name() != "headless":
			expected = batch.multimesh.buffer
		for index in transforms.size():
			var value: Transform3D = transforms[index]
			var offset := index * 12
			exact = exact and Vector3(expected[offset+3], expected[offset+7], expected[offset+11]).is_equal_approx(value.origin) \
				and Basis(Vector3(expected[offset], expected[offset+4], expected[offset+8]), Vector3(expected[offset+1], expected[offset+5], expected[offset+9]), Vector3(expected[offset+2], expected[offset+6], expected[offset+10])).is_equal_approx(value.basis)
		drawn_copies += transforms.size()
		colour_triangles += _mesh_triangles(batch.multimesh.mesh) * transforms.size()
	_check(exact and drawn_copies == completed,
		"%d progressive arch migrations preserve current source mesh/material/poses/LOD/bounds and release every consumed node" % completed)
	if completed == 27:
		_check(batches.size() == 10 and colour_triangles == 41664,
			"27 complete arch colour instances retain all 378 segments and 41,664 triangles in 10 room-local renderers, saving 368 nodes and submissions")
		var visible := true
		for room_path in [^"Structure/PlayerClearConnector", ^"Structure/PressurizedHabitatCorridor/BunkAlcove01", ^"Structure/ObservationCommon"]:
			var room := module.get_node(room_path) as Node3D
			room.visible = false
			for batch: MultiMeshInstance3D in batches:
				visible = visible and (batch.is_visible_in_tree() == (batch.get_parent() != room))
			room.visible = true
		_check(visible, "connector, private bunk and common-room arch colour families follow their owning room visibility")
		var batch: MultiMeshInstance3D = batches[0]
		var original_mesh := batch.multimesh.mesh
		var altered := original_mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = altered[Mesh.ARRAY_VERTEX]
		vertices[0] += Vector3(0.01, 0.0, 0.0)
		altered[Mesh.ARRAY_VERTEX] = vertices
		var impostor := ArrayMesh.new()
		impostor.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, altered)
		batch.multimesh.mesh = impostor
		_check(not _arch_colour_geometry_matches(module),
			"arch geometry proof rejects one displaced source triangle")
		batch.multimesh.mesh = original_mesh
		batch.multimesh.visible_instance_count = batch.multimesh.instance_count - 1
		_check(not bool(module.get_render_allocation_report().exact_counts),
			"production allocation rejects one missing complete colour arc")
		batch.multimesh.visible_instance_count = -1
		_check(bool(module.get_render_allocation_report().exact_counts) and _arch_colour_geometry_matches(module),
			"restoring exact arc geometry and copy count restores the production contract")


func _arch_colour_geometry_matches(module: HabitatSpine) -> bool:
	var rosters: Array = module.get("_arch_visual_pieces")
	var exact := true
	for pieces: Array in rosters:
		var batch: MultiMeshInstance3D = pieces[0].batch
		var mesh := batch.multimesh.mesh
		if mesh.get_surface_count() != 1:
			return false
		var actual := mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = actual[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = actual[Mesh.ARRAY_NORMAL]
		var uvs: PackedVector2Array = actual[Mesh.ARRAY_TEX_UV]
		var tangents: PackedFloat32Array = actual[Mesh.ARRAY_TANGENT]
		var vertex_offset := 0
		for piece: Dictionary in pieces:
			var source := (piece.mesh as Mesh).surface_get_arrays(0)
			var source_vertices: PackedVector3Array = source[Mesh.ARRAY_VERTEX]
			var source_normals: PackedVector3Array = source[Mesh.ARRAY_NORMAL]
			var source_uvs: PackedVector2Array = source[Mesh.ARRAY_TEX_UV]
			var source_tangents: PackedFloat32Array = source[Mesh.ARRAY_TANGENT]
			var placement: Transform3D = piece.arc_piece_transform
			var normal_basis := placement.basis.inverse().transposed()
			if vertex_offset + source_vertices.size() > vertices.size() \
					or normals.size() != vertices.size() or uvs.size() != vertices.size() \
					or tangents.size() != vertices.size() * 4:
				return false
			for index in source_vertices.size():
				var tangent_offset := index * 4
				var actual_offset := (vertex_offset + index) * 4
				var expected_tangent := placement.basis * Vector3(
					source_tangents[tangent_offset], source_tangents[tangent_offset + 1],
					source_tangents[tangent_offset + 2]
				)
				var actual_tangent := Vector3(tangents[actual_offset],
					tangents[actual_offset + 1], tangents[actual_offset + 2])
				# Re-frozen 0.0002 -> 0.0004 for the two direction bounds. The arc is
				# now merged from the arrays the kit committed rather than from a
				# renderer read-back of each source, so the read-back sources this
				# proof compares against and the merged arc each carry their own
				# 16-bit octahedral packing step; measured 0.00018 normal, 0.00027
				# tangent. Positions, UVs, order and handedness stay exact.
				exact = exact and vertices[vertex_offset + index].distance_to(placement * source_vertices[index]) < 0.00001 \
					and normals[vertex_offset + index].distance_to((normal_basis * source_normals[index]).normalized()) < 0.0004 \
					and uvs[vertex_offset + index].is_equal_approx(source_uvs[index]) \
					and actual_tangent.distance_to(expected_tangent) < 0.0004 \
					and tangents[actual_offset + 3] == source_tangents[tangent_offset + 3]
			vertex_offset += source_vertices.size()
			exact = exact and source[Mesh.ARRAY_INDEX] == null
		exact = exact and vertices.size() == vertex_offset and actual[Mesh.ARRAY_INDEX] == null
	return exact

func _test_arch_shadow_batches(module: HabitatSpine) -> void:
	var rosters: Array = module.get("_arch_visual_pieces")
	var batches: Array[MeshInstance3D] = module.get("_arch_shadow_batches")
	_check(rosters.size() == 27 and batches.size() == 27,
		"27 authored Habitat arches retain their own bounded shadow batch")
	if rosters.size() != 27 or batches.size() != 27:
		return
	var proxy_rosters: Array = module.get("_arch_shadow_proxies")
	_check(proxy_rosters.size() == 27,
		"each arch roster carries its own shadow-only stand-in roster")
	if proxy_rosters.size() != 27:
		return
	var retained_sources := 0
	var retained_triangles := 0
	var retained_source_triangles := 0
	var max_vertex_error := 0.0
	var max_normal_error := 0.0
	var geometry_matches := true
	var proxy_recipe_matches := true
	var proxy_is_coarser := true
	var colour_matches := true
	var bounds_match := true
	# Rebuilt here from each source's own measured radius and length, so the
	# recipe is independently derived rather than read back off the module.
	var independent_proxy_cache := {}
	var family_counts := {"connector": 0, "corridor": 0, "bunk": 0, "common": 0}
	for batch_index in batches.size():
		var sources: Array = rosters[batch_index]
		var batch := batches[batch_index]
		var arch := batch.get_parent() as Node3D
		var room := arch.get_parent() as Node3D
		if room.name == &"PlayerClearConnector":
			family_counts.connector += 1
		elif room.name == &"PressurizedHabitatCorridor":
			family_counts.corridor += 1
		elif room.name == &"ObservationCommon":
			family_counts.common += 1
		elif String(room.name).begins_with("BunkAlcove"):
			family_counts.bunk += 1
		var arrays := batch.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var vertex_offset := 0
		var index_offset := 0
		var source_bounds := AABB()
		var proxies: Array = proxy_rosters[batch_index]
		geometry_matches = geometry_matches and proxies.size() == sources.size()
		for source_index in mini(sources.size(), proxies.size()):
			var source: Dictionary = sources[source_index]
			var proxy := proxies[source_index] as ArrayMesh
			# The stand-in must be the kit's published recipe for this exact piece
			# of stock. Radius and length are measured off the colour mesh's own
			# bounds -- the rule only returns multiples of four, so those bounds
			# are still the exact 2r x h x 2r the builder asked for.
			var colour_bounds: AABB = source.mesh.get_aabb()
			var expected_proxy := StationSurfaceKit.shadow_proxy_cylinder_mesh_cached(
				colour_bounds.size.x * 0.5, colour_bounds.size.y, independent_proxy_cache
			)
			proxy_recipe_matches = proxy_recipe_matches and proxy != null \
				and str(proxy.resource_name) == StationSurfaceKit.SHADOW_PROXY_CYLINDER_RESOURCE_NAME \
				and _mesh_triangles(proxy) == _mesh_triangles(expected_proxy) \
				and proxy.get_aabb().is_equal_approx(expected_proxy.get_aabb()) \
				and colour_bounds.grow(0.00001).encloses(proxy.get_aabb())
			proxy_is_coarser = proxy_is_coarser and proxy != null \
				and _mesh_triangles(proxy) < _mesh_triangles(source.mesh)
			var original := proxy.surface_get_arrays(0)
			var original_vertices: PackedVector3Array = original[Mesh.ARRAY_VERTEX]
			var original_normals: PackedVector3Array = original[Mesh.ARRAY_NORMAL]
			var original_indices := PackedInt32Array()
			if original[Mesh.ARRAY_INDEX] != null:
				original_indices = original[Mesh.ARRAY_INDEX]
			else:
				for index in original_vertices.size():
					original_indices.append(index)
			var normal_transform: Basis = source.transform.basis.inverse().transposed()
			for index in original_vertices.size():
				max_vertex_error = maxf(max_vertex_error,
					vertices[vertex_offset + index].distance_to(source.transform * original_vertices[index]))
				max_normal_error = maxf(max_normal_error,
					normals[vertex_offset + index].distance_to((normal_transform * original_normals[index]).normalized()))
			for index in original_indices:
				geometry_matches = geometry_matches and indices[index_offset] == vertex_offset + index
				index_offset += 1
			vertex_offset += original_vertices.size()
			retained_source_triangles += _mesh_triangles(source.mesh)
			var bounds: AABB = source.transform * source.mesh.get_aabb()
			source_bounds = bounds if source_index == 0 else source_bounds.merge(bounds)
			var visual: MultiMeshInstance3D = source.batch
			var transforms: Array = visual.get_meta("authored_instance_transforms", [])
			colour_matches = colour_matches and visual.get_parent() == room \
				and (transforms[source.instance_index] * source.arc_piece_transform).is_equal_approx(arch.transform * source.transform) \
				and visual.visible and visual.layers == 1 and visual.lod_bias == 1.0 \
				and visual.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
				and visual.material_override == source.material_override \
				and source.material_override == batch.material_override
		geometry_matches = geometry_matches and sources.size() == 14 \
			and vertices.size() == vertex_offset and indices.size() == index_offset
		# The merged true triangle bounds can be tighter than the union of
		# rotated source AABBs; they must remain inside that same arch volume.
		bounds_match = bounds_match and source_bounds.grow(0.00001).encloses(batch.mesh.get_aabb())
		colour_matches = colour_matches and batch.transform == Transform3D.IDENTITY \
			and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY \
			and batch.name == &"OpaqueEnvelopeShadowBatch"
		retained_sources += sources.size()
		retained_triangles += indices.size() / 3
	_check(family_counts == {"connector": 3, "corridor": 7, "bunk": 12, "common": 5},
		"only the connector, corridor, six bunk privacy pairs and common-room rib families participate")
	# ArrayMesh normal re-encoding incurs octahedral packing error. The Aft
	# helper test establishes this bound; positions and triangle order stay exact.
	_check(geometry_matches and retained_sources == 378 and is_zero_approx(max_vertex_error) \
		and max_normal_error < 0.0002,
		"all 378 arch stand-ins retain triangle winding, positions and normal directions within packing precision")
	_check(proxy_recipe_matches and proxy_is_coarser,
		"every stand-in is the kit's published shadow recipe for its own stock and stays inside the colour mesh's bounds")
	_check(retained_source_triangles == 41664 and retained_triangles == 15456,
		"the 378 colour arch segments cost 41,664 triangles and their shadow-only copies 15,456, not another 41,664")
	_check(_arch_colour_geometry_matches(module),
		"complete colour arcs retain all source triangle order, positions, normals, UVs and tangent handedness")
	_check(colour_matches and bounds_match,
		"exact room-local arch colour instances and materials retain 27 tightly bounded shadow-only meshes")
	module.set_module_enabled(false)
	var hidden_together := true
	for batch_index in batches.size():
		hidden_together = hidden_together and not batches[batch_index].is_visible_in_tree() \
			and not (rosters[batch_index][0].batch as MultiMeshInstance3D).is_visible_in_tree()
	module.set_module_enabled(true)
	var restored_together := true
	for batch_index in batches.size():
		restored_together = restored_together and batches[batch_index].is_visible_in_tree() \
			and (rosters[batch_index][0].batch as MultiMeshInstance3D).is_visible_in_tree()
	_check(hidden_together and restored_together,
		"module lifecycle withdraws and restores all arch colour and shadow geometry together")
	print("HABITAT_ARCH_SHADOWS batches=", batches.size(), " sources=", retained_sources,
		" triangles=", retained_triangles, " max_vertex_error=", max_vertex_error,
		" max_normal_error=", max_normal_error)


## The cupola is drawn partly from a MultiMesh, but it is still pressure-shell
## structure. Its one sibling body must remain an exact physical copy of all eight
## cap instances, and the registered glass oculus must itself be a real barrier.
func _test_garden_pressure_shell(module: HabitatSpine) -> void:
	var garden_volume := module.get_room_volume(&"garden-cupola")
	_check(
		(garden_volume.half_extents as Vector3).is_equal_approx(Vector3(5.265, 2.5, 7.41)),
		"garden room occupancy is 30 percent wider and longer without gaining height"
	)
	var garden_floor := module.get_node_or_null(
		^"Structure/SideBranchGarden/GardenShell/GardenFloor"
	) as StaticBody3D
	var floor_collision := garden_floor.get_node_or_null(^"Collision") as CollisionShape3D if garden_floor != null else null
	var floor_shape := floor_collision.shape as BoxShape3D if floor_collision != null else null
	_check(
		floor_shape != null and floor_shape.size.is_equal_approx(Vector3(11.18, 0.5, 15.60)),
		"garden floor dimensions are exactly 130 percent of the original shell"
	)
	var caps := module.get_node_or_null(
		^"Structure/SideBranchGarden/GardenShell/CupolaCaps"
	) as MultiMeshInstance3D
	var cap_collision := module.get_node_or_null(
		^"Structure/SideBranchGarden/GardenShell/CupolaCapCollision"
	) as StaticBody3D
	_check(caps != null and caps.multimesh != null, "cupola cap visual batch resolves")
	_check(cap_collision != null, "cupola caps own one sibling collision body")
	if caps == null or caps.multimesh == null or cap_collision == null:
		return
	var visual_path := cap_collision.get_meta("multimesh_visual_path", NodePath()) as NodePath
	_check(cap_collision.get_node_or_null(visual_path) == caps, "cap collision metadata resolves the live MultiMesh authority")
	_check(cap_collision.collision_layer == WORLD_LAYER and cap_collision.collision_mask == 0, "cap collision uses the canonical World layer/mask")
	var multi := caps.multimesh
	var authored_transforms := caps.get_meta("authored_instance_transforms", []) as Array
	var shapes := cap_collision.find_children("Collision*", "CollisionShape3D", false, false)
	_check(multi.instance_count == 8 and authored_transforms.size() == 8 and shapes.size() == 8, "eight drawn cupola caps have eight authored transforms and physical shapes")
	var every_cap_exact := shapes.size() == authored_transforms.size()
	var every_cap_tangent := true
	var visual_extent := multi.mesh.get_aabb().size
	for instance_index in mini(shapes.size(), authored_transforms.size()):
		var visual_transform := authored_transforms[instance_index] as Transform3D
		var collision := cap_collision.get_node_or_null(
			NodePath("Collision%02d" % instance_index)
		) as CollisionShape3D
		var box := collision.shape as BoxShape3D if collision != null else null
		every_cap_exact = every_cap_exact \
			and collision != null \
			and not collision.disabled \
			and collision.transform.is_equal_approx(visual_transform) \
			and box != null \
			and box.size.is_equal_approx(visual_extent)
		var radial := Vector3(
			visual_transform.origin.x - 14.4, 0.0, visual_transform.origin.z - 20.2
		).normalized()
		every_cap_tangent = every_cap_tangent and absf(visual_transform.basis.x.normalized().dot(radial)) <= 0.001
	_check(every_cap_exact, "every cap shape exactly matches its authored batch transform and live mesh extent")
	_check(every_cap_tangent, "all eight long-axis cupola caps are tangent rather than radial spokes")
	if not RenderingServer.get_video_adapter_name().is_empty():
		var live_buffer_exact := true
		for instance_index in multi.instance_count:
			live_buffer_exact = live_buffer_exact and multi.get_instance_transform(instance_index).is_equal_approx(
				authored_transforms[instance_index] as Transform3D
			)
		_check(live_buffer_exact, "rendering device holds the same eight cap transforms as the authored roster")

	var cap_hit := await _ray_local(module, Vector3(14.4, 6.4, 22.62), Vector3(14.4, 7.6, 22.62))
	_check(not cap_hit.is_empty() and cap_hit.collider == cap_collision, "a ray through a drawn cap meets its matching pressure-shell collision")
	var oculus := module.get_node_or_null(
		^"Structure/SideBranchGarden/GardenShell/CupolaOculus"
	) as StaticBody3D
	_check(oculus != null and bool(oculus.get_meta("physical_pressure_barrier", false)), "registered cupola oculus is a physical glazing body")
	var oculus_hit := await _ray_local(module, Vector3(14.4, 6.4, 20.2), Vector3(14.4, 7.6, 20.2))
	_check(not oculus_hit.is_empty() and oculus_hit.collider == oculus, "a ray through the oculus meets the registered glass barrier")

	var every_pane_tangent := true
	var every_kerb_tangent := true
	for facet_index in 8:
		var pane := module.get_node_or_null(
			NodePath("Structure/SideBranchGarden/GardenShell/CupolaPane%02d" % (facet_index + 1))
		) as StaticBody3D
		var kerb := module.get_node_or_null(
			NodePath("Structure/SideBranchGarden/GardenColumn/BedKerb%02d" % (facet_index + 1))
		) as StaticBody3D
		if pane == null:
			every_pane_tangent = false
		else:
			var pane_radial := Vector3(pane.position.x - 14.4, 0.0, pane.position.z - 20.2).normalized()
			every_pane_tangent = every_pane_tangent and absf(pane.basis.x.normalized().dot(pane_radial)) <= 0.001
		if kerb == null:
			every_kerb_tangent = false
		else:
			var kerb_radial := Vector3(kerb.position.x - 14.4, 0.0, kerb.position.z - 20.2).normalized()
			every_kerb_tangent = every_kerb_tangent and absf(kerb.basis.x.normalized().dot(kerb_radial)) <= 0.001
	_check(every_pane_tangent, "all eight long-axis cupola panes close a tangent octagonal pressure wall")
	_check(every_kerb_tangent, "all eight planting-bed kerbs form a tangent ring without diagonal gaps")

	var every_rack_faces_inward := true
	for rack_number in [1, 2, 3, 4, 6]:
		var rack := module.get_node_or_null(
			NodePath("Structure/SideBranchGarden/GardenGrowRacks/GrowRack%02d" % rack_number)
		) as Node3D
		if rack == null:
			every_rack_faces_inward = false
			continue
		var outward := Vector3(rack.position.x - 14.4, 0.0, rack.position.z - 20.2).normalized()
		every_rack_faces_inward = every_rack_faces_inward and rack.basis.x.normalized().dot(outward) >= 0.999
	_check(module.get_node_or_null(^"Structure/SideBranchGarden/GardenGrowRacks/GrowRack05") == null, "entry-side grow rack is absent so it cannot obstruct the garden threshold")
	_check(every_rack_faces_inward, "all five remaining rack label faces point inward toward the nutrient column")

	var soil := module.get_node_or_null(
		^"Structure/SideBranchGarden/GardenColumn/BedSoil"
	) as StaticBody3D
	_check(soil != null, "the raised visible soil bed is collision-backed")
	var soil_hit := await _ray_local(module, Vector3(15.4, 1.4, 20.2), Vector3(15.4, -0.2, 20.2))
	_check(not soil_hit.is_empty() and soil_hit.collider == soil, "a descending player-space ray lands on the visible soil surface")

	var garden_marker := module.get_route_marker(&"deferred-branch")
	_check(
		garden_marker != null and module.contains_room(&"garden-cupola", garden_marker.global_position),
		"garden route marker sits inside the room it publishes"
	)


func _test_manufactured_material_roles(module: HabitatSpine) -> void:
	var materials := module.get("_materials") as Dictionary
	# Albedo, metallic and roughness remain the authored Habitat palette; only the
	# shared kit's clearcoat response differs by physical role.
	var specs := {
		&"shell_light": [
			Color("cbd2d0"), 0.34, 0.32,
			StationSurfaceKit.PAINTED_CLEARCOAT, StationSurfaceKit.PAINTED_CLEARCOAT_ROUGHNESS,
		],
		&"shell_light_floor": [
			Color("cbd2d0"), 0.24, 0.50,
			StationSurfaceKit.WALKED_CLEARCOAT, StationSurfaceKit.WALKED_CLEARCOAT_ROUGHNESS,
		],
		&"shell_mid": [
			Color("8d9999"), 0.44, 0.38,
			StationSurfaceKit.PAINTED_CLEARCOAT, StationSurfaceKit.PAINTED_CLEARCOAT_ROUGHNESS,
		],
		&"floor": [
			Color("667579"), 0.35, 0.48,
			StationSurfaceKit.WALKED_CLEARCOAT, StationSurfaceKit.WALKED_CLEARCOAT_ROUGHNESS,
		],
		&"structural": [
			Color("35464a"), 0.52, 0.44,
			StationSurfaceKit.STRUCTURAL_CLEARCOAT, StationSurfaceKit.STRUCTURAL_CLEARCOAT_ROUGHNESS,
		],
		&"brass": [
			Color("e2b45f"), 0.40, 0.44,
			StationSurfaceKit.TRIM_CLEARCOAT, StationSurfaceKit.TRIM_CLEARCOAT_ROUGHNESS,
		],
		&"steel_bright": [
			Color("a8b3b5"), 0.70, 0.26,
			StationSurfaceKit.TRIM_CLEARCOAT, StationSurfaceKit.TRIM_CLEARCOAT_ROUGHNESS,
		],
	}
	var mapped_materials := {}
	var roles_exact := true
	for raw_material in materials.values():
		var mapped := raw_material as StandardMaterial3D
		if mapped != null and mapped.uv1_world_triplanar:
			mapped_materials[mapped.get_instance_id()] = mapped
	for material_id: StringName in specs:
		var material := materials.get(material_id) as StandardMaterial3D
		var spec := specs[material_id] as Array
		roles_exact = (
			roles_exact
			and material != null
			and mapped_materials.has(material.get_instance_id())
			and material.albedo_color.is_equal_approx(spec[0] as Color)
			and is_equal_approx(material.metallic, float(spec[1]))
			and is_equal_approx(material.roughness, float(spec[2]))
			and material.albedo_texture != null
			and material.normal_enabled
			and material.normal_texture != null
			and material.roughness_texture != null
			and material.uv1_triplanar
			and material.uv1_scale.is_equal_approx(Vector3.ONE * HabitatSpine.PANEL_SURFACE_SCALE)
			and material.clearcoat_enabled
			and is_equal_approx(material.clearcoat, float(spec[3]))
			and is_equal_approx(material.clearcoat_roughness, float(spec[4]))
		)
	_check(
		roles_exact and mapped_materials.size() == specs.size(),
		"walked decks, structural frames, painted walls and warm/cool service trim retain exact hues and StationSurfaceKit finish roles"
	)


func _test_service_and_visual_detail(module: HabitatSpine) -> void:
	_check(module.get_service_detail_count() >= 20, "habitat contains a layered maintenance/service system")
	var service_nodes := module.find_children("*", "Node3D", true, false).filter(
		func(candidate: Node) -> bool: return bool(candidate.get_meta("station_service_detail", false))
	)
	_check(service_nodes.size() == module.get_service_detail_count(), "every public service detail is discoverable through semantic metadata")
	var service_classes := {}
	for candidate in service_nodes:
		service_classes[candidate.get_meta("service_class")] = true
	_check(service_classes.has(&"environmental-main") and service_classes.has(&"isolation-valve"), "service layer includes environmental mains and isolation valves")
	_check(service_classes.has(&"service-cabinet") and service_classes.has(&"service-hatch"), "service layer includes cabinets and floor access hatches")
	_test_cabinet_louvre_batch(module)
	_test_hatch_fastener_batch(module)
	_test_nutrient_tank_band_batch(module)
	_test_nutrient_valve_batch(module)
	_test_garden_bench_leg_batching(module)
	_test_garden_column_collar_mesh_sharing(module)
	_test_pipe_collar_mesh_sharing(module)
	_test_cupola_downlight_batch(module)
	_test_corridor_deck_seam_batch(module)
	_test_common_ceiling_light_body_batch(module)
	_test_galley_door_pull_batch(module)
	_test_galley_mug_batch(module)
	_test_potting_pull_batch(module)
	_test_mess_bench_leg_batch(module)
	_test_mess_trestle_foot_batch(module)
	_test_mess_mug_batch(module)
	_test_garden_rack_crown_batch(module)
	var render := module.get_render_allocation_report()
	_check(
		int(render.descendant_nodes) == 1453
		and module.find_children("*", "MeshInstance3D", true, false).size() == 778
		and module.find_children("*", "MultiMeshInstance3D", true, false).size() == 44,
		"visual batching stays frozen at 1453 render nodes, 778 meshes and 44 MultiMeshes"
	)
	var performance := module.get_performance_contract()
	_check(
		int(performance.static_bodies) == 245
		and int(performance.collision_shapes) == 272
		and bool(performance.within_budget),
		"23 fixed seats and six usable bunks yield 272 collision shapes beside unchanged 245 solid bodies"
	)

	var pressure_ribs := module.find_children("*", "Node3D", true, false).filter(
		func(candidate: Node) -> bool: return "PressureRib" in candidate.name
	)
	_check(pressure_ribs.size() >= 12, "curved pressure-rib rhythm softens the habitat shell")
	var rounded_surfaces := module.find_children("*", "MeshInstance3D", true, false).filter(
		func(candidate: Node) -> bool: return (candidate as MeshInstance3D).mesh is ArrayMesh
	)
	_check(rounded_surfaces.size() >= 30, "custom bevelled surfaces replace raw block primitives throughout occupied spaces")
	# `CylinderMesh` used to be a sufficient test for "this is a turned round
	# form". It no longer is: this module's cylinders are now chamfered-rim
	# `ArrayMesh` builds from `StationSurfaceKit`, which is what gives the rail
	# ends and column caps a highlight instead of a zero-width 90° edge. The kit
	# publishes `is_cylindrical_mesh` so the check keeps asking the same question.
	# Threshold unchanged at >= 50; the live count went 475 -> 475 across the swap
	# (454 chamfered cylinders + 21 tori), so this is a spelling change, not a
	# loosened bound.
	var tubular_surfaces := module.find_children("*", "MeshInstance3D", true, false).filter(
		func(candidate: Node) -> bool:
			var mesh := (candidate as MeshInstance3D).mesh
			return StationSurfaceKit.is_cylindrical_mesh(mesh) or mesh is TorusMesh
	)
	_check(tubular_surfaces.size() >= 50, "tubular rails, ribs, utilities, furniture, and fittings provide modern silhouette detail")
	var material_sample := (module.find_child("ConnectorFloor", true, false) as StaticBody3D).get_node("Mesh") as MeshInstance3D
	var pbr := material_sample.material_override as StandardMaterial3D
	_check(pbr != null and pbr.clearcoat_enabled and pbr.roughness > 0.0 and pbr.metallic > 0.0, "primary shell uses layered PBR response rather than flat unlit colour")


func _test_corridor_deck_seam_batch(module: HabitatSpine) -> void:
	var corridor := module.get_node_or_null(
		^"Structure/PressurizedHabitatCorridor"
	) as Node3D
	var batch := corridor.get_node_or_null(^"BerthGateBands") as MultiMeshInstance3D if corridor != null else null
	_check(
		corridor != null and batch != null and batch.multimesh != null,
		"three corridor berth gates resolve their nine bands through one visual-only MultiMesh"
	)
	if corridor == null or batch == null or batch.multimesh == null:
		return
	var expected: Array[Transform3D] = []
	for gate_z in [5.1, 10.1, 15.1]:
		for endpoints in [
			[Vector3(-2.12, 4.04, float(gate_z)), Vector3(-0.64, 4.415, float(gate_z))],
			[Vector3(-0.65, 4.415, float(gate_z)), Vector3(0.65, 4.415, float(gate_z))],
			[Vector3(0.64, 4.415, float(gate_z)), Vector3(2.12, 4.04, float(gate_z))],
		]:
			var from := endpoints[0] as Vector3
			var to := endpoints[1] as Vector3
			var direction := to - from
			var basis := Basis(Quaternion(Vector3.RIGHT, direction.normalized()))
			basis.x *= direction.length() / 4.2
			expected.append(Transform3D(basis, (from + to) * 0.5))
	var anchors: Array[MeshInstance3D] = []
	for raw_node in corridor.get_children():
		var candidate := raw_node as MeshInstance3D
		if (
			candidate != null
			and candidate.name.begins_with("BerthGateBand")
			and candidate.mesh != null
			and candidate.mesh.get_aabb().size.is_equal_approx(Vector3(4.2, 0.02, 0.045))
			and not candidate.visible
		):
			anchors.append(candidate)
	var anchors_exact := anchors.size() == expected.size()
	for index in mini(anchors.size(), expected.size()):
		anchors_exact = (
			anchors_exact
			and anchors[index].transform.is_equal_approx(expected[index])
			and anchors[index].get_child_count() == 0
			and anchors[index].get_script() == null
			and anchors[index].material_override == anchors[0].material_override
		)
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var authored_exact := authored.size() == expected.size()
	for index in mini(authored.size(), expected.size()):
		authored_exact = authored_exact and (authored[index] as Transform3D).is_equal_approx(expected[index])
	_check(
		anchors_exact
		and authored_exact
		and batch.multimesh.instance_count == HabitatSpine.CORRIDOR_DECK_SEAM_COPY_COUNT
		and batch.multimesh.mesh.get_aabb().size.is_equal_approx(Vector3(4.2, 0.02, 0.045))
		and batch.material_override == anchors[0].material_override,
		"batch preserves nine exact raked transforms, cool lane material, mesh extent and inspection anchors"
	)
	var ceiling := corridor.get_node_or_null(^"HabitatCeiling") as StaticBody3D
	var ceiling_collision := (
		ceiling.get_node_or_null(^"Collision") as CollisionShape3D if ceiling != null else null
	)
	var ceiling_shape := (
		ceiling_collision.shape as BoxShape3D if ceiling_collision != null else null
	)
	var ceiling_underside := (
		ceiling.position.y - ceiling_shape.size.y * 0.5 if ceiling_shape != null else INF
	)
	var all_gates_supported_and_clear := ceiling_shape != null
	var gate_z_positions := PackedFloat32Array()
	for transform in authored:
		var authored_transform := transform as Transform3D
		var bounds := authored_transform * batch.multimesh.mesh.get_aabb()
		all_gates_supported_and_clear = (
			all_gates_supported_and_clear
			and bounds.position.y >= HabitatSpine.MINIMUM_HEAD_CLEARANCE
			and bounds.end.y <= ceiling_underside + 0.02
			and bounds.position.x > -2.2
			and bounds.end.x < 2.2
		)
		if not gate_z_positions.has(authored_transform.origin.z):
			gate_z_positions.append(authored_transform.origin.z)
	var lane_edge := corridor.get_node_or_null(^"LaneEdge") as MeshInstance3D
	var teal_material := lane_edge.material_override if lane_edge != null else null
	_check(
		all_gates_supported_and_clear
		and gate_z_positions.size() == 3
		and gate_z_positions.has(5.1)
		and gate_z_positions.has(10.1)
		and gate_z_positions.has(15.1),
		"three non-coplanar berth gates meet the real ceiling above four-metre route clearance"
	)
	_check(
		teal_material != null and batch.material_override == teal_material,
		"cool squared berth gates extend the corridor lane identity without repeating the common room's warm brass ribs"
	)
	_check(
		batch.get_child_count() == 0
		and batch.find_children("*", "CollisionObject3D", true, false).is_empty()
		and batch.find_children("*", "Area3D", true, false).is_empty()
		and batch.get_process_mode() == Node.PROCESS_MODE_INHERIT
		and bool(batch.get_meta("visual_detail_only", false)),
		"berth-gate batch remains childless, collision-free, timer-free and presentation-only"
	)
	var report := module.get_render_allocation_report()
	_check(
		int(report.corridor_deck_seam_legacy_submissions) == 9
		and int(report.corridor_deck_seam_submissions) == 1
		and int(report.geometry_submissions_before_deck_seam_batch) == 910
		and int(report.geometry_submissions) == 845
		and int(report.geometry_submissions_removed_by_deck_seam_batch) == 8
		and int(report.drawn_copies) == 1006
		and bool(report.corridor_deck_seam_authored),
		"corridor berth gates retain the frozen 9 -> 1 submission allocation"
	)
	var detached := report.authored_corridor_deck_seam_transforms as Array
	detached[0] = Transform3D.IDENTITY
	_check(
		not ((module.get_render_allocation_report().authored_corridor_deck_seam_transforms as Array)[0] as Transform3D).is_equal_approx(
			Transform3D.IDENTITY
		),
		"berth-gate allocation report returns a detached authored-transform roster"
	)


func _test_common_ceiling_light_body_batch(module: HabitatSpine) -> void:
	var common := module.get_node_or_null(^"Structure/ObservationCommon") as Node3D
	var batch := common.get_node_or_null(^"CeilingLightBodies") as MultiMeshInstance3D if common != null else null
	_check(
		common != null and batch != null and batch.multimesh != null,
		"six common-room ceiling-light housings resolve through one visual-only MultiMesh"
	)
	if common == null or batch == null or batch.multimesh == null:
		return
	var expected: Array[Transform3D] = []
	for light_z in [20.5, 24.3]:
		for light_x in [-4.7, 0.0, 4.7]:
			expected.append(Transform3D(
				Basis.IDENTITY,
				Vector3(float(light_x), 4.58, float(light_z) - 0.2)
			))
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var geometry_exact := authored.size() == expected.size()
	for index in mini(authored.size(), expected.size()):
		geometry_exact = geometry_exact and (authored[index] as Transform3D).is_equal_approx(expected[index])
	_check(
		geometry_exact
		and batch.multimesh.instance_count == HabitatSpine.COMMON_CEILING_LIGHT_BODY_COPY_COUNT
		and batch.multimesh.mesh.get_aabb().size.is_equal_approx(Vector3(1.95, 0.12, 0.46))
		and batch.multimesh.custom_aabb.is_equal_approx(AABB(
			Vector3(-5.675, 4.52, 20.07), Vector3(11.35, 0.12, 4.26)
		))
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"ceiling-light batch preserves all six transforms, exact housing extent, culling union, shadows and render layer"
	)
	_check(
		common.find_children("CeilingLightBody", "MeshInstance3D", false, false).is_empty()
		and batch.get_child_count() == 0
		and batch.find_children("*", "CollisionObject3D", true, false).is_empty()
		and batch.find_children("*", "Area3D", true, false).is_empty()
		and bool(batch.get_meta("visual_detail_only", false))
		and StringName(batch.get_meta("authored_source_name", &"")) == &"CeilingLightBody",
		"only authority-free housing visuals are batched while lenses retain their own visual batch and practicals remain ordinary nodes"
	)
	var lens_batch := common.get_node(^"CeilingLightLenses") as MultiMeshInstance3D
	var retained_lenses := lens_batch.multimesh.instance_count
	var retained_pool_lights := 0
	for child in common.get_children():
		var omni := child as OmniLight3D
		if (
			omni != null
			and omni.light_color.is_equal_approx(Color("ffe0b4"))
			and is_equal_approx(omni.light_energy, 0.66)
			and is_equal_approx(omni.omni_range, 9.0)
		):
			retained_pool_lights += 1
	_check(
		retained_lenses == 6 and retained_pool_lights == 6,
		"all six authored lenses and six actual common-room lights remain intact"
	)
	var report := module.get_render_allocation_report()
	_check(
		int(report.common_ceiling_light_body_legacy_renderer_nodes) == 6
		and int(report.common_ceiling_light_body_renderer_nodes) == 1
		and int(report.common_ceiling_light_body_legacy_submissions) == 6
		and int(report.common_ceiling_light_body_submissions) == 1
		and int(report.common_ceiling_light_body_copies) == 6
		and int(report.geometry_submissions_before_common_ceiling_light_body_batch) == 902
		and int(report.geometry_submissions) == 845
		and int(report.geometry_submissions_removed_by_common_ceiling_light_body_batch) == 5
		and int(report.drawn_copies) == 1006
		and bool(report.common_ceiling_light_body_authored),
		"common ceiling housings measure renderer nodes/submissions 6 -> 1 while all six visible copies remain"
	)


func _test_galley_door_pull_batch(module: HabitatSpine) -> void:
	var galley := module.get_node_or_null(
		^"Structure/ObservationCommon/CommonGalley"
	) as Node3D
	var batch := galley.get_node_or_null(^"GalleyDoorPulls") as MultiMeshInstance3D if galley != null else null
	_check(
		galley != null and batch != null and batch.multimesh != null,
		"four galley door pulls resolve through one visual-only MultiMesh"
	)
	if galley == null or batch == null or batch.multimesh == null:
		return
	var expected: Array[Transform3D] = []
	for door_index in HabitatSpine.GALLEY_DOOR_PULL_COPY_COUNT:
		expected.append(Transform3D(
			Basis.IDENTITY,
			Vector3(-6.556, 0.72, 18.62 + float(door_index) * 1.06)
		))
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var transforms_exact := authored.size() == expected.size()
	for index in mini(authored.size(), expected.size()):
		transforms_exact = transforms_exact and (authored[index] as Transform3D).is_equal_approx(
			expected[index]
		)
	var tap_lever := galley.get_node_or_null(^"GalleyTapLever") as MeshInstance3D
	_check(
		transforms_exact
		and batch.multimesh.instance_count == HabitatSpine.GALLEY_DOOR_PULL_COPY_COUNT
		and batch.multimesh.mesh.get_aabb().size.is_equal_approx(Vector3(0.045, 0.045, 0.34))
		and batch.multimesh.custom_aabb.is_equal_approx(AABB(
			Vector3(-6.5785, 0.6975, 18.45), Vector3(0.045, 0.045, 3.52)
		))
		and tap_lever != null
		and batch.material_override == tap_lever.material_override
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"galley pull batch preserves exact transforms, extent, culling, brass material, shadows and render layer"
	)
	_check(
		galley.find_children("GalleyDoorPull", "MeshInstance3D", false, false).is_empty()
		and galley.find_children("GalleyDoor*", "MeshInstance3D", false, false).size() == 4
		and batch.get_child_count() == 0
		and batch.find_children("*", "CollisionObject3D", true, false).is_empty()
		and bool(batch.get_meta("visual_detail_only", false))
		and StringName(batch.get_meta("authored_source_name", &"")) == &"GalleyDoorPull",
		"only authority-free pull visuals are batched while all four named cabinet doors remain intact"
	)
	var report := module.get_render_allocation_report()
	_check(
		int(report.galley_door_pull_legacy_renderer_nodes) == 4
		and int(report.galley_door_pull_renderer_nodes) == 1
		and int(report.galley_door_pull_legacy_submissions) == 4
		and int(report.galley_door_pull_submissions) == 1
		and int(report.galley_door_pull_copies) == 4
		and int(report.geometry_submissions_before_galley_door_pull_batch) == 899
		and int(report.geometry_submissions) == 845
		and int(report.geometry_submissions_removed_by_galley_door_pull_batch) == 3
		and bool(report.galley_door_pull_authored),
		"galley pulls measure renderer nodes/submissions 4 -> 1 while all four visible copies remain"
	)


func _test_galley_mug_batch(module: HabitatSpine) -> void:
	var galley := module.get_node_or_null(
		^"Structure/ObservationCommon/CommonGalley"
	) as Node3D
	var batch := galley.get_node_or_null(^"GalleyMugs") as MultiMeshInstance3D if galley != null else null
	_check(
		galley != null and batch != null and batch.multimesh != null,
		"six galley mugs resolve through one visual-only MultiMesh"
	)
	if galley == null or batch == null or batch.multimesh == null:
		return
	var expected: Array[Transform3D] = []
	for stack_index in 2:
		var stack_z := 21.16 + float(stack_index) * 0.19
		for mug_index in 3:
			expected.append(Transform3D(
				Basis.IDENTITY,
				Vector3(-6.76, 0.972 + float(mug_index) * 0.104, stack_z)
			))
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var transforms_exact := authored.size() == expected.size()
	var expected_bounds := AABB()
	for index in mini(authored.size(), expected.size()):
		transforms_exact = transforms_exact and (authored[index] as Transform3D).is_equal_approx(
			expected[index]
		)
		var transformed_bounds := (expected[index] * batch.multimesh.mesh.get_aabb()).abs()
		expected_bounds = transformed_bounds if index == 0 else expected_bounds.merge(
			transformed_bounds
		)
	var tray := galley.get_node_or_null(^"GalleyTray") as MeshInstance3D
	_check(
		transforms_exact
		and batch.multimesh.instance_count == HabitatSpine.GALLEY_MUG_COPY_COUNT
		and batch.multimesh.visible_instance_count == -1
		and batch.multimesh.mesh.get_aabb().size.is_equal_approx(Vector3(0.10, 0.104, 0.10))
		and batch.multimesh.custom_aabb.is_equal_approx(expected_bounds)
		and tray != null
		and batch.material_override == tray.material_override
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1
		and batch.visible,
		"galley mug batch preserves all six stack transforms, cylinder extent, culling, pale-plastic material, shadows and render layer"
	)
	_check(
		galley.find_children("GalleyMug", "MeshInstance3D", false, false).is_empty()
		and galley.get_node_or_null(^"GalleyTray") is MeshInstance3D
		and galley.get_node_or_null(^"GalleyUrnBody") is MeshInstance3D
		and galley.get_node_or_null(^"GalleyTaskLight") is OmniLight3D
		and batch.get_child_count() == 0
		and batch.get_script() == null
		and batch.get_groups().is_empty()
		and batch.find_children("*", "CollisionObject3D", true, false).is_empty()
		and batch.find_children("*", "Area3D", true, false).is_empty()
		and bool(batch.get_meta("visual_detail_only", false))
		and StringName(batch.get_meta("authored_source_name", &"")) == &"GalleyMug",
		"only childless galley mug visuals are batched while room dressing, collision and task lighting remain ordinary production nodes"
	)
	var report := module.get_render_allocation_report()
	_check(
		int(report.galley_mug_legacy_renderer_nodes) == 6
		and int(report.galley_mug_renderer_nodes) == 1
		and int(report.galley_mug_legacy_submissions) == 6
		and int(report.galley_mug_submissions) == 1
		and int(report.galley_mug_copies) == 6
		and int(report.geometry_submissions_before_galley_mug_batch) == 880
		and int(report.geometry_submissions) == 845
		and int(report.geometry_submissions_removed_by_galley_mug_batch) == 5
		and int(report.drawn_copies) == 1006
		and bool(report.galley_mug_authored),
		"galley mugs measure renderer nodes/submissions 6 -> 1 while all six visible copies remain"
	)


func _test_potting_pull_batch(module: HabitatSpine) -> void:
	var service := module.get_node_or_null(
		^"Structure/SideBranchGarden/GardenService"
	) as Node3D
	var batch := service.get_node_or_null(^"PottingPulls") as MultiMeshInstance3D if service != null else null
	_check(
		service != null and batch != null and batch.multimesh != null,
		"three potting-bench pulls resolve through one visual-only MultiMesh"
	)
	if service == null or batch == null or batch.multimesh == null:
		return
	var expected: Array[Transform3D] = []
	for door_index in HabitatSpine.POTTING_PULL_COPY_COUNT:
		expected.append(Transform3D(
			Basis.IDENTITY,
			Vector3(11.44 + float(door_index) * 0.86, 0.72, 15.296)
		))
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var transforms_exact := authored.size() == expected.size()
	for index in mini(authored.size(), expected.size()):
		transforms_exact = transforms_exact and (authored[index] as Transform3D).is_equal_approx(
			expected[index]
		)
	var brass_reference := service.get_node_or_null(^"PottingToolRail") as MeshInstance3D
	_check(
		transforms_exact
		and batch.multimesh.instance_count == HabitatSpine.POTTING_PULL_COPY_COUNT
		and batch.multimesh.visible_instance_count == -1
		and batch.multimesh.mesh.get_aabb().size.is_equal_approx(Vector3(0.30, 0.045, 0.045))
		and batch.multimesh.custom_aabb.is_equal_approx(AABB(
			Vector3(11.29, 0.6975, 15.2735), Vector3(2.02, 0.045, 0.045)
		))
		and brass_reference != null
		and batch.material_override == brass_reference.material_override
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"potting pull batch preserves exact transforms, extent, culling, shadows and render layer"
	)
	var potting_door_count := 0
	for child in service.get_children():
		var mesh_instance := child as MeshInstance3D
		if (
			mesh_instance != null
			and mesh_instance.mesh != null
			and mesh_instance.mesh.get_aabb().size.is_equal_approx(Vector3(0.80, 0.70, 0.045))
		):
			potting_door_count += 1
	_check(
		service.find_children("PottingPull", "MeshInstance3D", false, false).is_empty()
		and potting_door_count == 3
		and batch.get_child_count() == 0
		and batch.find_children("*", "CollisionObject3D", true, false).is_empty()
		and batch.get_groups().is_empty()
		and bool(batch.get_meta("visual_detail_only", false))
		and StringName(batch.get_meta("authored_source_name", &"")) == &"PottingPull",
		"only authority-free pull visuals are batched while all three named potting doors remain intact"
	)
	var report := module.get_render_allocation_report()
	_check(
		int(report.potting_pull_legacy_renderer_nodes) == 3
		and int(report.potting_pull_renderer_nodes) == 1
		and int(report.potting_pull_legacy_submissions) == 3
		and int(report.potting_pull_submissions) == 1
		and int(report.potting_pull_copies) == 3
		and bool(report.potting_pull_authored),
		"potting pulls measure renderer nodes/submissions 3 -> 1 while all three visible copies remain"
	)


func _test_mess_bench_leg_batch(module: HabitatSpine) -> void:
	var mess := module.get_node_or_null(
		^"Structure/ObservationCommon/CommonMess"
	) as Node3D
	var batch := mess.get_node_or_null(^"MessBenchLegs") as MultiMeshInstance3D if mess != null else null
	_check(
		mess != null and batch != null and batch.multimesh != null,
		"four mess-bench legs resolve through one visual-only MultiMesh"
	)
	if mess == null or batch == null or batch.multimesh == null:
		return
	var expected := [
		Transform3D(Basis.IDENTITY, Vector3(4.72, 0.195, 22.52)),
		Transform3D(Basis.IDENTITY, Vector3(4.72, 0.195, 24.08)),
		Transform3D(Basis.IDENTITY, Vector3(6.38, 0.195, 22.52)),
		Transform3D(Basis.IDENTITY, Vector3(6.38, 0.195, 24.08)),
	]
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var transforms_exact := authored.size() == expected.size()
	for index in mini(authored.size(), expected.size()):
		transforms_exact = transforms_exact and (authored[index] as Transform3D).is_equal_approx(
			expected[index]
		)
	_check(
		transforms_exact
		and batch.multimesh.instance_count == HabitatSpine.MESS_BENCH_LEG_COPY_COUNT
		and batch.multimesh.visible_instance_count == -1
		and batch.multimesh.mesh.get_aabb().size.is_equal_approx(Vector3(0.38, 0.39, 0.10))
		and batch.multimesh.custom_aabb.is_equal_approx(AABB(
			Vector3(4.53, 0.0, 22.47), Vector3(2.04, 0.39, 1.66)
		))
		and batch.material_override == (mess.get_node(^"MessTrestleTie") as MeshInstance3D).material_override
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"mess-bench leg batch preserves four exact transforms, extent, culling, structural material, shadows and render layer"
	)
	var physical_bench_count := 0
	for child in mess.get_children():
		var bench := child as StaticBody3D
		var mesh := bench.get_node_or_null(^"Mesh") as MeshInstance3D if bench != null else null
		if mesh != null and mesh.mesh.get_aabb().size.is_equal_approx(Vector3(0.44, 0.09, 2.12)):
			physical_bench_count += 1
	_check(
		mess.find_children("MessBenchLeg", "MeshInstance3D", false, false).is_empty()
		and physical_bench_count == 2
		and batch.get_child_count() == 0
		and batch.find_children("*", "CollisionObject3D", true, false).is_empty()
		and batch.get_groups().is_empty()
		and bool(batch.get_meta("visual_detail_only", false))
		and StringName(batch.get_meta("authored_source_name", &"")) == &"MessBenchLeg",
		"only authority-free bench-leg visuals are batched while both physical named benches remain intact"
	)
	var report := module.get_render_allocation_report()
	_check(
		int(report.mess_bench_leg_legacy_renderer_nodes) == 4
		and int(report.mess_bench_leg_renderer_nodes) == 1
		and int(report.mess_bench_leg_legacy_submissions) == 4
		and int(report.mess_bench_leg_submissions) == 1
		and int(report.mess_bench_leg_copies) == 4
		and int(report.geometry_submissions_before_mess_bench_leg_batch) == 896
		and int(report.geometry_submissions) == 845
		and int(report.geometry_submissions_removed_by_mess_bench_leg_batch) == 3
		and bool(report.mess_bench_leg_authored),
		"mess-bench legs measure renderer nodes/submissions 4 -> 1 while all four visible copies remain"
	)


func _test_mess_trestle_foot_batch(module: HabitatSpine) -> void:
	var mess := module.get_node_or_null(
		^"Structure/ObservationCommon/CommonMess"
	) as Node3D
	var batch := mess.get_node_or_null(^"MessTrestleFeet") as MultiMeshInstance3D \
		if mess != null else null
	var report := module.get_render_allocation_report()
	_check(
		batch != null and batch.multimesh != null
			and batch.multimesh.instance_count
				== HabitatSpine.MESS_TRESTLE_FOOT_COPY_COUNT
			and int(report.mess_trestle_foot_legacy_renderer_nodes) == 2
			and int(report.mess_trestle_foot_renderer_nodes) == 1
			and int(report.mess_trestle_foot_legacy_submissions) == 2
			and int(report.mess_trestle_foot_submissions) == 1
			and int(report.mess_trestle_foot_copies) == 2
			and bool(report.mess_trestle_foot_authored)
			and int(report.geometry_submissions) == 845
			and int(report.drawn_copies) == 1006,
		"mess-trestle feet measure renderer nodes/submissions 2 -> 1 while both visible copies remain"
	)


func _test_common_ceiling_light_lens_batch(module: HabitatSpine) -> void:
	var common := module.get_node(^"Structure/ObservationCommon")
	var batch := common.get_node_or_null(^"CeilingLightLenses") as MultiMeshInstance3D
	_check(batch != null and batch.multimesh != null, "six common-room ceiling lenses share one room-local renderer")
	if batch == null or batch.multimesh == null:
		return
	var expected: Array[Transform3D] = []
	for light_z in [20.5, 24.3]:
		for light_x in [-4.7, 0.0, 4.7]:
			expected.append(Transform3D(Basis.IDENTITY, Vector3(float(light_x), 4.5, float(light_z) - 0.2)))
	var bounds := AABB()
	for index in expected.size():
		var transformed := (expected[index] * batch.multimesh.mesh.get_aabb()).abs()
		bounds = transformed if index == 0 else bounds.merge(transformed)
	var buffer: PackedFloat32Array = module.call("_encode_multimesh_transforms", expected)
	var material := batch.material_override as StandardMaterial3D
	_check(batch.multimesh.buffer == buffer
		and batch.multimesh.custom_aabb.is_equal_approx(bounds)
		and batch.multimesh.instance_count == 6
		and batch.multimesh.visible_instance_count == -1
		and batch.multimesh.mesh == module.call("_rounded_box_mesh", Vector3(1.55, 0.035, 0.2))
		and material == (module.get("_materials") as Dictionary)["warm_light"]
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1 and batch.lod_bias == 1.0,
		"ceiling lenses retain the cached bevelled mesh, warm emission, six exact poses, culling union and renderer state")
	var pools := 0
	for raw in common.get_children():
		var light := raw as OmniLight3D
		if light != null and is_equal_approx(light.position.y, 4.1):
			pools += 1
	_check(common.find_children("CeilingLightLens*", "MeshInstance3D", false, false).is_empty()
		and pools == 6 and batch.get_child_count() == 0
		and batch.get_script() == null and batch.get_groups().is_empty()
		and bool(batch.get_meta("visual_detail_only", false))
		and StringName(batch.get_meta("authored_source_name", &"")) == &"CeilingLightLens",
		"six independent practicals remain while childless, collision-free lenses save five nodes and submissions")
	var original := batch.multimesh.buffer
	var changed := original.duplicate()
	changed[3] += 0.1
	batch.multimesh.buffer = changed
	_check(not bool(module.get_render_allocation_report().exact_counts), "ceiling-lens renderer drift fails the existing allocation audit")
	batch.multimesh.buffer = original
	_check(bool(module.get_render_allocation_report().common_ceiling_light_lens_authored), "restored ceiling-lens payload returns the local audit green")


func _test_garden_rack_crown_batch(module: HabitatSpine) -> void:
	var racks := module.get_node_or_null(
		^"Structure/SideBranchGarden/GardenGrowRacks"
	) as Node3D
	var batch := racks.get_node_or_null(^"RackCrowns") as MultiMeshInstance3D if racks != null else null
	_check(
		racks != null and batch != null and batch.multimesh != null,
		"five garden-rack crowns resolve through one visual-only MultiMesh"
	)
	if racks == null or batch == null or batch.multimesh == null:
		return
	var expected: Array[Transform3D] = []
	for rack_index in 6:
		if rack_index == 4:
			continue
		var rack_angle := float(rack_index) * 60.0 + 30.0
		var radians := deg_to_rad(rack_angle)
		var rack_transform := Transform3D(
			Basis.from_euler(Vector3(0.0, deg_to_rad(rack_angle - 90.0), 0.0)),
			Vector3(14.4 + sin(radians) * 3.05, 0.0, 20.2 + cos(radians) * 3.05)
		)
		expected.append(
			rack_transform * Transform3D(Basis.IDENTITY, Vector3(0.0, 2.30, 0.0))
		)
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var transforms_exact := authored.size() == expected.size()
	for index in mini(authored.size(), expected.size()):
		transforms_exact = transforms_exact and (authored[index] as Transform3D).is_equal_approx(
			expected[index]
		)
	var expected_bounds := AABB()
	for index in expected.size():
		var transformed_bounds := (expected[index] * batch.multimesh.mesh.get_aabb()).abs()
		expected_bounds = transformed_bounds if index == 0 else expected_bounds.merge(
			transformed_bounds
		)
	var upright := racks.get_node_or_null(^"GrowRack01/RackUpright/Mesh") as MeshInstance3D
	_check(
		transforms_exact
		and batch.multimesh.instance_count == HabitatSpine.GARDEN_RACK_CROWN_COPY_COUNT
		and batch.multimesh.visible_instance_count == -1
		and batch.multimesh.mesh.get_aabb().size.is_equal_approx(Vector3(0.13, 0.12, 1.86))
		and batch.multimesh.custom_aabb.is_equal_approx(expected_bounds)
		and upright != null
		and batch.material_override == upright.material_override
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"rack-crown batch preserves all five transforms, extent, culling, structural material, shadows and render layer"
	)
	_check(
		racks.find_children("RackCrown", "MeshInstance3D", true, false).is_empty()
		and racks.find_children("GrowRack*", "Node3D", false, false).size() == 5
		and batch.get_child_count() == 0
		and batch.get_script() == null
		and batch.get_groups().is_empty()
		and batch.find_children("*", "CollisionObject3D", true, false).is_empty()
		and batch.find_children("*", "Area3D", true, false).is_empty()
		and bool(batch.get_meta("visual_detail_only", false))
		and StringName(batch.get_meta("authored_source_name", &"")) == &"RackCrown",
		"only authority-free crown visuals are batched while physical rack trays and the rest of each rack remain intact"
	)
	var report := module.get_render_allocation_report()
	_check(
		int(report.garden_rack_crown_legacy_renderer_nodes) == 5
		and int(report.garden_rack_crown_renderer_nodes) == 1
		and int(report.garden_rack_crown_legacy_submissions) == 5
		and int(report.garden_rack_crown_submissions) == 1
		and int(report.garden_rack_crown_legacy_mesh_resources) == 5
		and int(report.garden_rack_crown_mesh_resources) == 1
		and int(report.garden_rack_crown_copies) == 5
		and int(report.geometry_submissions_before_garden_rack_crown_batch) == 893
		and int(report.geometry_submissions) == 845
		and int(report.geometry_submissions_removed_by_garden_rack_crown_batch) == 4
		and int(report.drawn_copies) == 1006
		and bool(report.garden_rack_crown_authored),
		"garden-rack crowns measure renderer nodes/submissions 5 -> 1 while all five visible copies remain"
	)


func _test_mess_mug_batch(module: HabitatSpine) -> void:
	var mess := module.get_node_or_null(
		^"Structure/ObservationCommon/CommonMess"
	) as Node3D
	var batch := mess.get_node_or_null(^"MessMugs") as MultiMeshInstance3D if mess != null else null
	_check(
		mess != null and batch != null and batch.multimesh != null,
		"three mess-table mugs resolve through one visual-only MultiMesh"
	)
	if mess == null or batch == null or batch.multimesh == null:
		return
	var expected: Array[Transform3D] = []
	for mug_offset in [Vector2(-0.19, 0.26), Vector2(0.08, 0.44), Vector2(0.24, 0.12)]:
		expected.append(Transform3D(
			Basis.IDENTITY,
			Vector3(5.55 + mug_offset.x, 0.8425, 23.30 + mug_offset.y)
		))
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var transforms_exact := authored.size() == expected.size()
	for index in mini(authored.size(), expected.size()):
		transforms_exact = transforms_exact and (authored[index] as Transform3D).is_equal_approx(
			expected[index]
		)
	var expected_bounds := AABB()
	for index in expected.size():
		var transformed_bounds := (expected[index] * batch.multimesh.mesh.get_aabb()).abs()
		expected_bounds = transformed_bounds if index == 0 else expected_bounds.merge(
			transformed_bounds
		)
	var bowl := mess.get_node_or_null(^"MessBowl") as MeshInstance3D
	_check(
		transforms_exact
		and batch.multimesh.instance_count == HabitatSpine.MESS_MUG_COPY_COUNT
		and batch.multimesh.visible_instance_count == -1
		and batch.multimesh.mesh.get_aabb().size.is_equal_approx(Vector3(0.096, 0.105, 0.096))
		and batch.multimesh.custom_aabb.is_equal_approx(expected_bounds)
		and bowl != null
		and batch.material_override == bowl.material_override
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"mess-mug batch preserves all three transforms, cylinder extent, culling, material, shadows and render layer"
	)
	_check(
		mess.find_children("MessMug", "MeshInstance3D", false, false).is_empty()
		and mess.get_node_or_null(^"MessBowl") is MeshInstance3D
		and mess.get_node_or_null(^"MessThermos") is MeshInstance3D
		and mess.get_node_or_null(^"MessPendantLight") is OmniLight3D
		and batch.get_child_count() == 0
		and batch.get_script() == null
		and batch.get_groups().is_empty()
		and batch.find_children("*", "CollisionObject3D", true, false).is_empty()
		and batch.find_children("*", "Area3D", true, false).is_empty()
		and bool(batch.get_meta("visual_detail_only", false))
		and StringName(batch.get_meta("authored_source_name", &"")) == &"MessMug",
		"only authority-free mug visuals are batched under CommonMess while table dressing and its warm pendant remain intact"
	)
	var report := module.get_render_allocation_report()
	_check(
		int(report.mess_mug_legacy_renderer_nodes) == 3
		and int(report.mess_mug_renderer_nodes) == 1
		and int(report.mess_mug_legacy_submissions) == 3
		and int(report.mess_mug_submissions) == 1
		and int(report.mess_mug_copies) == 3
		and int(report.geometry_submissions_before_mess_mug_batch) == 889
		and int(report.geometry_submissions) == 845
		and int(report.geometry_submissions_removed_by_mess_mug_batch) == 2
		and int(report.drawn_copies) == 1006
		and bool(report.mess_mug_authored),
		"mess mugs measure renderer nodes/submissions 3 -> 1 while all three visible copies remain"
	)


func _test_cupola_downlight_batch(module: HabitatSpine) -> void:
	var shell := module.get_node_or_null(^"Structure/SideBranchGarden/GardenShell") as Node3D
	var bodies := shell.get_node_or_null(^"CupolaDownlightBodies") as MultiMeshInstance3D if shell != null else null
	var lenses := shell.get_node_or_null(^"CupolaDownlightLenses") as MultiMeshInstance3D if shell != null else null
	var anchors_intact := shell != null
	if shell != null:
		for index in HabitatSpine.CUPOLA_DOWNLIGHT_COPY_COUNT:
			anchors_intact = anchors_intact and shell.get_node_or_null(NodePath("CupolaDownlightBody%02d" % (index + 1))) is Marker3D
			anchors_intact = anchors_intact and shell.get_node_or_null(NodePath("CupolaDownlightLens%02d" % (index + 1))) is Marker3D
	_check(
		anchors_intact
		and bodies != null and lenses != null
		and bodies.multimesh != null and lenses.multimesh != null
		and bodies.multimesh.instance_count == HabitatSpine.CUPOLA_DOWNLIGHT_COPY_COUNT
		and lenses.multimesh.instance_count == HabitatSpine.CUPOLA_DOWNLIGHT_COPY_COUNT
		and bodies.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		and lenses.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"three cupola downlight body/lens paths retain stable anchors under two inert visual batches"
	)


func _test_cabinet_louvre_batch(module: HabitatSpine) -> void:
	var louvres := module.get_node_or_null(
		^"Structure/MaintenanceServiceLayer/CabinetLouvres"
	) as MultiMeshInstance3D
	_check(louvres != null and louvres.multimesh != null, "nine cabinet louvres resolve through one visual-only MultiMesh")
	if louvres == null or louvres.multimesh == null:
		return
	var multi := louvres.multimesh
	var authored := louvres.get_meta("authored_instance_transforms", []) as Array
	var expected: Array[Transform3D] = []
	for cabinet_index in 3:
		var cabinet_z := 4.35 + float(cabinet_index) * 5.05
		for louvre_index in 3:
			expected.append(
				Transform3D(
					Basis.IDENTITY,
					Vector3(-5.5, 1.42 + float(louvre_index) * 0.16, cabinet_z)
				)
			)
	_check(
		multi.instance_count == 9 and authored.size() == 9 and expected.size() == 9,
		"cabinet batch preserves the exact nine-piece visible roster"
	)
	var authored_exact := authored.size() == expected.size()
	for instance_index in mini(authored.size(), expected.size()):
		authored_exact = authored_exact and (authored[instance_index] as Transform3D).is_equal_approx(
			expected[instance_index]
		)
	_check(authored_exact, "cabinet batch preserves every authored louvre transform and ordering")
	var door_seam := module.find_child("CabinetDoorSeam", true, false) as MeshInstance3D
	_check(
		multi.mesh.get_aabb().size.is_equal_approx(Vector3(0.03, 0.05, 0.62))
		and door_seam != null
		and louvres.material_override == door_seam.material_override,
		"cabinet batch preserves the louvre box extent and graphite material identity"
	)
	_check(
		module.find_children("CabinetLouvre", "MeshInstance3D", true, false).is_empty(),
		"cabinet louvres leave no duplicate individual renderer nodes"
	)
	if not RenderingServer.get_video_adapter_name().is_empty():
		var renderer_exact := true
		for instance_index in multi.instance_count:
			renderer_exact = renderer_exact and multi.get_instance_transform(instance_index).is_equal_approx(
				authored[instance_index] as Transform3D
			)
		_check(renderer_exact, "Forward+ renderer buffer exactly matches the nine authored louvre transforms")


func _test_hatch_fastener_batch(module: HabitatSpine) -> void:
	var service := module.get_node_or_null(
		^"Structure/MaintenanceServiceLayer"
	) as Node3D
	var batch := module.get_node_or_null(
		^"Structure/MaintenanceServiceLayer/HatchFasteners"
	) as MultiMeshInstance3D
	_check(
		service != null and batch != null and batch.multimesh != null,
		"twelve floor-hatch fasteners resolve through one visual-only MultiMesh"
	)
	if service == null or batch == null or batch.multimesh == null:
		return
	var multi := batch.multimesh
	var expected: Array[Transform3D] = []
	for hatch_z in [5.1, 10.15, 15.2]:
		for fastener_x in [-0.52, 0.52]:
			for fastener_z in [-0.31, 0.31]:
				expected.append(
					Transform3D(
						Basis.IDENTITY,
						Vector3(
							float(fastener_x),
							0.08,
							float(hatch_z) + float(fastener_z)
						)
					)
				)
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var authored_exact := authored.size() == expected.size()
	for index in mini(authored.size(), expected.size()):
		authored_exact = authored_exact and (authored[index] as Transform3D).is_equal_approx(
			expected[index]
		)
	_check(
		multi.instance_count == HabitatSpine.HATCH_FASTENER_COPY_COUNT
		and multi.visible_instance_count == -1
		and authored_exact
		and StringName(batch.get_meta("authored_source_name", &"")) == &"HatchFastener",
		"batch preserves all twelve authored fastener transforms, ordering and source identity"
	)
	var brass_reference := module.find_child("CabinetHandle", true, false) as MeshInstance3D
	_check(
		multi.mesh != null
		and multi.mesh.get_aabb().size.is_equal_approx(Vector3(0.06, 0.025, 0.06))
		and multi.mesh.get_surface_count() == 1
		and brass_reference != null
		and batch.material_override == brass_reference.material_override
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"batch preserves fastener extent, surface, brass material identity, shadows and render layer"
	)
	var old_fastener_nodes := 0
	for raw_node in service.get_children():
		var instance := raw_node as MeshInstance3D
		if (
			instance != null
			and instance.mesh == multi.mesh
			and instance.material_override == batch.material_override
			and is_equal_approx(instance.position.y, 0.08)
		):
			old_fastener_nodes += 1
	var registered_hatches := module.find_children("*", "Node3D", true, false).filter(
		func(candidate: Node) -> bool:
			return candidate.get_meta("service_class", &"") == &"service-hatch"
	)
	_check(
		old_fastener_nodes == 0
		and batch.get_child_count() == 0
		and batch.find_children("*", "CollisionObject3D", true, false).is_empty()
		and batch.find_children("*", "Area3D", true, false).is_empty()
		and bool(batch.get_meta("visual_detail_only", false))
		and registered_hatches.size() == 3,
		"only childless visual bolt stock is batched while all three registered service hatches remain"
	)

	var report := module.get_render_allocation_report()
	_check(
		int(report.descendant_nodes) == 1453
		and int(report.mesh_instances) == 778
		and int(report.multimesh_batches) == 44,
		"renderer census includes the exact corridor and common-room batches"
	)
	_check(
		int(report.drawn_copies) == 1006
		and int(report.geometry_submissions) == 845
		and int(report.hatch_fastener_copies) == 12,
		"complete arcs reduce drawn instances to 1006 and surface submissions to 845"
	)
	_check(
		int(report.unique_mesh_resources) == HabitatSpine.RENDER_UNIQUE_MESH_RESOURCE_COUNT
		and int(report.unique_material_resources) == 34
		and int(report.multimesh_resources) == 43
		and int(report.renderer_buffer_floats) == 144,
		"arch shadow meshes bring mesh/material allocations to 349/34 while the hatch batch retains its 144-float renderer buffer"
	)
	_check(
		bool(report.renderer_buffer_matches_authored)
		and bool(report.bounds_match_authored)
		and bool(report.mesh_resource_matches_authored)
		and bool(report.material_resource_matches_authored)
		and bool(report.exact_counts),
		"renderer payload, explicit culling union and shared resource identities match the authored roster"
	)

	var detached := report.authored_hatch_fastener_transforms as Array
	detached[0] = Transform3D.IDENTITY
	_check(
		not ((module.get_render_allocation_report().authored_hatch_fastener_transforms as Array)[0] as Transform3D).is_equal_approx(
			Transform3D.IDENTITY
		),
		"render report returns a detached hatch-fastener transform roster"
	)
	# Earlier lifecycle exercises intentionally leave a StationDoor in a live
	# test state. Mutation restoration must return the audit to that exact state,
	# not assume the wider suite has left every unrelated subsystem pristine.
	var baseline_errors := module.get_validation_errors()
	var original_buffer := multi.buffer.duplicate()
	var mutated_buffer := original_buffer.duplicate()
	mutated_buffer[3] += 0.25
	multi.buffer = mutated_buffer
	_check(
		module.get_validation_errors().has(
			"Habitat hatch-fastener renderer buffer drifted from its authored transforms"
		),
		"RED: mutating one live fastener transform is rejected by the Habitat audit"
	)
	multi.buffer = original_buffer
	var original_bounds := multi.custom_aabb
	multi.custom_aabb = original_bounds.grow(0.25)
	_check(
		module.get_validation_errors().has(
			"Habitat hatch-fastener culling bounds drifted from its authored copies"
		),
		"RED: mutating the explicit fastener culling union is rejected by the Habitat audit"
	)
	multi.custom_aabb = original_bounds
	_check(
		module.get_validation_errors() == baseline_errors,
		"restoring the exact fastener payload restores the pre-mutation Habitat audit"
	)


func _test_nutrient_tank_band_batch(module: HabitatSpine) -> void:
	var service := module.find_child("GardenService", true, false) as Node3D
	var batch := module.find_child("NutrientTankBands", true, false) as MultiMeshInstance3D
	_check(
		service != null and batch != null and batch.multimesh != null,
		"three garden nutrient-tank bands resolve through one visual-only MultiMesh"
	)
	if service == null or batch == null or batch.multimesh == null:
		return
	var multi := batch.multimesh
	var torus := multi.mesh as TorusMesh
	var expected: Array[Transform3D] = []
	for tank_index in 3:
		expected.append(
			Transform3D(
				Basis.IDENTITY,
				Vector3(12.30 + float(tank_index), 1.16, 25.34)
			)
		)
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var authored_exact := authored.size() == expected.size()
	for index in mini(authored.size(), expected.size()):
		authored_exact = authored_exact and (authored[index] as Transform3D).is_equal_approx(
			expected[index]
		)
	_check(
		multi.instance_count == HabitatSpine.NUTRIENT_TANK_BAND_COPY_COUNT
		and multi.visible_instance_count == -1
		and authored_exact
		and StringName(batch.get_meta("authored_source_name", &"")) == &"NutrientTankBand",
		"batch preserves all three authored band transforms, ordering and source identity"
	)
	var copper_reference := module.find_child("CupolaCapRing", true, false) as MeshInstance3D
	_check(
		torus != null
		and is_equal_approx(torus.inner_radius, HabitatSpine.NUTRIENT_TANK_BAND_INNER_RADIUS)
		and is_equal_approx(torus.outer_radius, HabitatSpine.NUTRIENT_TANK_BAND_OUTER_RADIUS)
		and torus.rings == HabitatSpine.NUTRIENT_TANK_BAND_BUDGETED_RINGS
		and torus.ring_segments \
			== HabitatSpine.NUTRIENT_TANK_BAND_BUDGETED_RING_SEGMENTS
		and torus.get_surface_count() == 1
		and torus.get_meta(TorusGeometryBudget.AUTHORED_META, Vector2i.ZERO) \
			== Vector2i(
				HabitatSpine.NUTRIENT_TANK_BAND_RINGS,
				HabitatSpine.NUTRIENT_TANK_BAND_RING_SEGMENTS
			)
		and copper_reference != null
		and batch.material_override == copper_reference.material_override
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"batch preserves the distance-budgeted 32x12 recipe, 48x16 authored metadata, copper identity, shadows and render layer"
	)
	var tanks := service.get_children().filter(
		func(candidate: Node) -> bool:
			return (
				candidate is StaticBody3D
				and is_equal_approx((candidate as Node3D).position.y, 0.82)
				and is_equal_approx((candidate as Node3D).position.z, 25.34)
			)
	)
	var caps := service.get_children().filter(
		func(candidate: Node) -> bool:
			return (
				candidate is MeshInstance3D
				and is_equal_approx((candidate as Node3D).position.y, 1.70)
				and is_equal_approx((candidate as Node3D).position.z, 25.34)
			)
	)
	var old_bands := service.get_children().filter(
		func(candidate: Node) -> bool:
			if not candidate is MeshInstance3D:
				return false
			var old_torus := (candidate as MeshInstance3D).mesh as TorusMesh
			return (
				old_torus != null
				and is_equal_approx(old_torus.inner_radius, 0.40)
				and is_equal_approx(old_torus.outer_radius, 0.47)
				and is_equal_approx((candidate as Node3D).position.y, 1.16)
				and is_equal_approx((candidate as Node3D).position.z, 25.34)
			)
	)
	_check(
		old_bands.is_empty()
		and tanks.size() == 3
		and caps.size() == 3
		and batch.get_child_count() == 0
		and batch.get_script() == null
		and batch.get_groups().is_empty()
		and bool(batch.get_meta("visual_detail_only", false)),
		"only childless visual band stock is batched while all tank collision and cap copies remain"
	)

	var report := module.get_render_allocation_report()
	_check(
		int(report.nutrient_tank_band_legacy_mesh_instances) == 3
		and int(report.nutrient_tank_band_mesh_instances) == 0
		and int(report.nutrient_tank_band_legacy_multimesh_batches) == 0
		and int(report.nutrient_tank_band_multimesh_batches) == 1,
		"nutrient bands freeze renderer nodes at 3 -> 0 MeshInstances and 0 -> 1 MultiMesh batch"
	)
	_check(
		int(report.nutrient_tank_band_legacy_drawn_copies) == 3
		and int(report.nutrient_tank_band_drawn_copies) == 3
		and int(report.nutrient_tank_band_legacy_submissions) == 3
		and int(report.nutrient_tank_band_submissions) == 1,
		"nutrient bands preserve three drawn copies while submissions fall 3 -> 1"
	)
	_check(
		int(report.nutrient_tank_band_legacy_mesh_resources) == 3
		and int(report.nutrient_tank_band_mesh_resources) == 1
		and int(report.nutrient_tank_band_renderer_buffer_floats) == 36,
		"nutrient bands replace three private mesh resources with one exact 36-float renderer payload"
	)
	_check(
		bool(report.nutrient_tank_band_renderer_buffer_matches_authored)
		and bool(report.nutrient_tank_band_bounds_match_authored)
		and bool(report.nutrient_tank_band_recipe_matches_authored)
		and bool(report.nutrient_tank_band_budget_metadata_matches_authored)
		and report.nutrient_tank_band_authored_tessellation == Vector2i(48, 16)
		and report.nutrient_tank_band_live_tessellation == Vector2i(32, 12)
		and is_equal_approx(TorusGeometryBudget.nearest_view_for(torus), 1.0)
		and torus.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() == 768 * 3
		and bool(report.nutrient_tank_band_material_matches_authored)
		and bool(report.nutrient_tank_band_renderer_state_matches_authored)
		and bool(report.nutrient_tank_band_authority_clean)
		and bool(report.exact_counts),
		"band buffer, culling union, visual recipe and zero-authority boundary match the authored roster"
	)
	var detached := report.authored_nutrient_tank_band_transforms as Array
	detached[0] = Transform3D.IDENTITY
	_check(
		not ((module.get_render_allocation_report().authored_nutrient_tank_band_transforms as Array)[0] as Transform3D).is_equal_approx(
			Transform3D.IDENTITY
		),
		"render report returns a detached nutrient-tank-band transform roster"
	)

	var baseline_errors := module.get_validation_errors()
	var original_buffer := multi.buffer.duplicate()
	var mutated_buffer := original_buffer.duplicate()
	mutated_buffer[3] += 0.25
	multi.buffer = mutated_buffer
	_check(
		module.get_validation_errors().has(
			"Habitat nutrient-tank-band renderer buffer drifted from its authored transforms"
		),
		"RED: mutating one live band transform is rejected by the Habitat audit"
	)
	multi.buffer = original_buffer
	var original_bounds := multi.custom_aabb
	multi.custom_aabb = original_bounds.grow(0.25)
	_check(
		module.get_validation_errors().has(
			"Habitat nutrient-tank-band culling bounds drifted from its authored copies"
		),
		"RED: mutating the explicit band culling union is rejected by the Habitat audit"
	)
	multi.custom_aabb = original_bounds
	var original_rings := torus.rings
	torus.rings = original_rings + 1
	_check(
		module.get_validation_errors().has(
			"Habitat nutrient-tank-band TorusMesh recipe drifted"
		),
		"RED: mutating the live TorusMesh recipe is rejected by the Habitat audit"
	)
	torus.rings = original_rings
	var original_authored_tessellation: Vector2i = torus.get_meta(
		TorusGeometryBudget.AUTHORED_META
	)
	torus.set_meta(TorusGeometryBudget.AUTHORED_META, Vector2i(47, 16))
	_check(
		module.get_validation_errors().has(
			"Habitat nutrient-tank-band torus-budget metadata drifted"
		),
		"RED: mutating band authored-budget metadata is rejected"
	)
	torus.set_meta(
		TorusGeometryBudget.AUTHORED_META, original_authored_tessellation
	)
	batch.set_meta("evidence_status", &"source_supported")
	_check(
		module.get_validation_errors().has(
			"Habitat nutrient-tank-band batch acquired semantic authority"
		),
		"RED: attaching evidence authority to visual-only band stock is rejected"
	)
	batch.remove_meta("evidence_status")
	_check(
		module.get_validation_errors() == baseline_errors,
		"restoring band payload, recipe and metadata restores the pre-mutation Habitat audit"
	)


func _test_nutrient_valve_batch(module: HabitatSpine) -> void:
	var service := module.find_child("GardenService", true, false) as Node3D
	var batch := module.find_child("NutrientValves", true, false) as MultiMeshInstance3D
	_check(
		service != null and batch != null and batch.multimesh != null,
		"three garden nutrient-valve wheels resolve through one visual-only MultiMesh"
	)
	if service == null or batch == null or batch.multimesh == null:
		return
	var multi := batch.multimesh
	var torus := multi.mesh as TorusMesh
	var expected: Array[Transform3D] = []
	var valve_basis := Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0))
	for valve_x in [12.30, 13.30, 14.30]:
		expected.append(
			Transform3D(valve_basis, Vector3(float(valve_x), 2.30, 25.34))
		)
	var authored := batch.get_meta("authored_instance_transforms", []) as Array
	var authored_exact := authored.size() == expected.size()
	for index in mini(authored.size(), expected.size()):
		authored_exact = authored_exact and (authored[index] as Transform3D).is_equal_approx(
			expected[index]
		)
	_check(
		multi.instance_count == HabitatSpine.NUTRIENT_VALVE_COPY_COUNT
		and multi.visible_instance_count == -1
		and authored_exact
		and StringName(batch.get_meta("authored_source_name", &"")) == &"NutrientValve",
		"batch preserves all three valve transforms, yaw, ordering and source identity"
	)
	var red_reference := module.find_child("IsolationValve", true, false) as MeshInstance3D
	_check(
		torus != null
		and is_equal_approx(torus.inner_radius, HabitatSpine.NUTRIENT_VALVE_INNER_RADIUS)
		and is_equal_approx(torus.outer_radius, HabitatSpine.NUTRIENT_VALVE_OUTER_RADIUS)
		and torus.rings == HabitatSpine.NUTRIENT_VALVE_BUDGETED_RINGS
		and torus.ring_segments \
			== HabitatSpine.NUTRIENT_VALVE_BUDGETED_RING_SEGMENTS
		and torus.get_surface_count() == 1
		and torus.get_meta(TorusGeometryBudget.AUTHORED_META, Vector2i.ZERO) \
			== Vector2i(
				HabitatSpine.NUTRIENT_VALVE_RINGS,
				HabitatSpine.NUTRIENT_VALVE_RING_SEGMENTS
			)
		and red_reference != null
		and batch.material_override == red_reference.material_override
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.layers == 1,
		"batch preserves the distance-budgeted 24x12 recipe, 48x16 authored metadata, red identity, shadows and render layer"
	)
	var old_valves := service.get_children().filter(
		func(candidate: Node) -> bool:
			if not candidate is MeshInstance3D:
				return false
			var old_torus := (candidate as MeshInstance3D).mesh as TorusMesh
			return (
				old_torus != null
				and is_equal_approx(old_torus.inner_radius, 0.13)
				and is_equal_approx(old_torus.outer_radius, 0.20)
				and is_equal_approx((candidate as Node3D).position.y, 2.30)
				and is_equal_approx((candidate as Node3D).position.z, 25.34)
			)
	)
	var manifold := service.find_child("NutrientManifold", false, false) as Node3D
	var main_pipe := service.find_child("NutrientMain", false, false) as Node3D
	var registered_isolation_valves := module.find_children("*", "Node3D", true, false).filter(
		func(candidate: Node) -> bool:
			return candidate.get_meta("service_class", &"") == &"isolation-valve"
	)
	_check(
		old_valves.is_empty()
		and manifold != null
		and main_pipe != null
		and registered_isolation_valves.size() == 6
		and batch.get_child_count() == 0
		and batch.get_script() == null
		and batch.get_groups().is_empty()
		and bool(batch.get_meta("visual_detail_only", false)),
		"only childless visual valve trim is batched while pipework and registered service valves remain"
	)

	var report := module.get_render_allocation_report()
	_check(
		int(report.nutrient_valve_legacy_mesh_instances) == 3
		and int(report.nutrient_valve_mesh_instances) == 0
		and int(report.nutrient_valve_legacy_multimesh_batches) == 0
		and int(report.nutrient_valve_multimesh_batches) == 1,
		"nutrient valves freeze renderer nodes at 3 -> 0 MeshInstances and 0 -> 1 MultiMesh batch"
	)
	_check(
		int(report.nutrient_valve_legacy_drawn_copies) == 3
		and int(report.nutrient_valve_drawn_copies) == 3
		and int(report.nutrient_valve_legacy_submissions) == 3
		and int(report.nutrient_valve_submissions) == 1,
		"nutrient valves preserve three drawn copies while submissions fall 3 -> 1"
	)
	_check(
		int(report.nutrient_valve_legacy_mesh_resources) == 3
		and int(report.nutrient_valve_mesh_resources) == 1
		and int(report.nutrient_valve_renderer_buffer_floats) == 36,
		"nutrient valves replace three private mesh resources with one exact 36-float renderer payload"
	)
	_check(
		bool(report.nutrient_valve_renderer_buffer_matches_authored)
		and bool(report.nutrient_valve_bounds_match_authored)
		and bool(report.nutrient_valve_recipe_matches_authored)
		and bool(report.nutrient_valve_budget_metadata_matches_authored)
		and report.nutrient_valve_authored_tessellation == Vector2i(48, 16)
		and report.nutrient_valve_live_tessellation == Vector2i(24, 12)
		and is_equal_approx(TorusGeometryBudget.nearest_view_for(torus), 0.8)
		and torus.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() == 576 * 3
		and bool(report.nutrient_valve_material_matches_authored)
		and bool(report.nutrient_valve_renderer_state_matches_authored)
		and bool(report.nutrient_valve_authority_clean)
		and bool(report.exact_counts),
		"valve buffer, culling union, visual recipe and zero-authority boundary match the authored roster"
	)
	var detached := report.authored_nutrient_valve_transforms as Array
	detached[0] = Transform3D.IDENTITY
	_check(
		not ((module.get_render_allocation_report().authored_nutrient_valve_transforms as Array)[0] as Transform3D).is_equal_approx(
			Transform3D.IDENTITY
		),
		"render report returns a detached nutrient-valve transform roster"
	)

	var baseline_errors := module.get_validation_errors()
	var original_buffer := multi.buffer.duplicate()
	var mutated_buffer := original_buffer.duplicate()
	mutated_buffer[3] += 0.25
	multi.buffer = mutated_buffer
	_check(
		module.get_validation_errors().has(
			"Habitat nutrient-valve renderer buffer drifted from its authored transforms"
		),
		"RED: mutating one live valve transform is rejected by the Habitat audit"
	)
	multi.buffer = original_buffer
	var original_bounds := multi.custom_aabb
	multi.custom_aabb = original_bounds.grow(0.25)
	_check(
		module.get_validation_errors().has(
			"Habitat nutrient-valve culling bounds drifted from its authored copies"
		),
		"RED: mutating the explicit valve culling union is rejected by the Habitat audit"
	)
	multi.custom_aabb = original_bounds
	var original_segments := torus.ring_segments
	torus.ring_segments = original_segments + 1
	_check(
		module.get_validation_errors().has(
			"Habitat nutrient-valve TorusMesh recipe drifted"
		),
		"RED: mutating the live valve TorusMesh recipe is rejected by the Habitat audit"
	)
	torus.ring_segments = original_segments
	var original_authored_tessellation: Vector2i = torus.get_meta(
		TorusGeometryBudget.AUTHORED_META
	)
	torus.set_meta(TorusGeometryBudget.AUTHORED_META, Vector2i(48, 15))
	_check(
		module.get_validation_errors().has(
			"Habitat nutrient-valve torus-budget metadata drifted"
		),
		"RED: mutating valve authored-budget metadata is rejected"
	)
	torus.set_meta(
		TorusGeometryBudget.AUTHORED_META, original_authored_tessellation
	)
	batch.set_meta("station_service_detail", true)
	_check(
		module.get_validation_errors().has(
			"Habitat nutrient-valve batch acquired semantic authority"
		),
		"RED: attaching service authority to visual-only valve trim is rejected"
	)
	batch.remove_meta("station_service_detail")
	_check(
		module.get_validation_errors() == baseline_errors,
		"restoring valve payload, recipe and metadata restores the pre-mutation Habitat audit"
	)


func _test_pipe_collar_mesh_sharing(module: HabitatSpine) -> void:
	var report := module.get_render_allocation_report()
	var sharing := report.pipe_collar_mesh_sharing as Dictionary
	_check(
		bool(sharing.valid)
			and sharing.legacy == {
				"geometry_nodes": 6,
				"geometry_submissions": 6,
				"visible_geometry_copies": 6,
				"primitive_mesh_allocations": 6,
			}
			and int(sharing.geometry_nodes) == 6
			and int(sharing.geometry_submissions) == 6
			and int(sharing.visible_geometry_copies) == 6
			and int(sharing.primitive_mesh_allocations) == 1
			and int(sharing.resource_allocation_reduction) == 5,
		"six service pipe collars retain their renderer copies while one exact TorusMesh replaces six private allocations"
	)
	var service := module.get_node(^"Structure/MaintenanceServiceLayer") as Node3D
	var collars: Array[MeshInstance3D] = []
	for child in service.get_children():
		var collar := child as MeshInstance3D
		if collar != null and StringName(collar.get_meta("service_class", &"")) == &"pipe-collar":
			collars.append(collar)
	if collars.size() != 6:
		return
	var shared_mesh := collars[0].mesh as TorusMesh
	var exact := shared_mesh != null
	for collar in collars:
		exact = exact \
			and collar.mesh == shared_mesh \
			and collar.material_override != null \
			and collar.rotation_degrees == Vector3(90, 0, 0) \
			and bool(collar.get_meta("station_service_detail", false)) \
			and StringName(collar.get_meta("service_class", &"")) == &"pipe-collar" \
			and collar.get_child_count() == 0
	_check(
		exact
			and is_equal_approx(shared_mesh.inner_radius, HabitatSpine.PIPE_COLLAR_INNER_RADIUS)
			and is_equal_approx(shared_mesh.outer_radius, HabitatSpine.PIPE_COLLAR_OUTER_RADIUS)
			and shared_mesh.rings == HabitatSpine.PIPE_COLLAR_BUDGETED_RINGS
			and shared_mesh.ring_segments == HabitatSpine.PIPE_COLLAR_BUDGETED_RING_SEGMENTS
			and shared_mesh.get_meta(
				TorusGeometryBudget.AUTHORED_META, Vector2i.ZERO
			) == Vector2i(
				HabitatSpine.PIPE_COLLAR_RINGS,
				HabitatSpine.PIPE_COLLAR_RING_SEGMENTS
			)
			and shared_mesh.get_meta_list().size() == 1
			and shared_mesh.get_meta_list().has(TorusGeometryBudget.AUTHORED_META)
			and shared_mesh.get_surface_count() == 1
			and shared_mesh.material == null
			and not shared_mesh.resource_local_to_scene
			and sharing.authored_tessellation == Vector2i(
				HabitatSpine.PIPE_COLLAR_RINGS,
				HabitatSpine.PIPE_COLLAR_RING_SEGMENTS
			)
			and sharing.live_tessellation == Vector2i(
				HabitatSpine.PIPE_COLLAR_BUDGETED_RINGS,
				HabitatSpine.PIPE_COLLAR_BUDGETED_RING_SEGMENTS
			),
		"shared collar resource preserves its authored 48x16 provenance and normalized 32x12 renderer recipe"
	)
	var final_collar := collars[-1]
	final_collar.mesh = shared_mesh.duplicate() as TorusMesh
	_check(
		not bool((module.get_render_allocation_report().pipe_collar_mesh_sharing as Dictionary).valid),
		"RED: a private service pipe-collar mesh fails the local allocation audit"
	)
	final_collar.mesh = shared_mesh
	_check(
		bool((module.get_render_allocation_report().pipe_collar_mesh_sharing as Dictionary).valid),
		"restoring the shared service pipe-collar mesh returns the allocation audit green"
	)
	var original_rings := shared_mesh.rings
	shared_mesh.rings = original_rings + 1
	_check(
		(module.get_render_allocation_report().pipe_collar_mesh_sharing as Dictionary).errors.has(
			"pipe collar primitive recipe drift"
		),
		"RED: mutating the normalized pipe-collar tessellation is rejected"
	)
	shared_mesh.rings = original_rings
	_check(
		bool((module.get_render_allocation_report().pipe_collar_mesh_sharing as Dictionary).valid),
		"restoring the normalized pipe-collar tessellation returns the allocation audit green"
	)
	var original_authored_tessellation: Vector2i = shared_mesh.get_meta(
		TorusGeometryBudget.AUTHORED_META, Vector2i.ZERO
	)
	shared_mesh.set_meta(
		TorusGeometryBudget.AUTHORED_META,
		original_authored_tessellation + Vector2i(1, 0)
	)
	_check(
		(module.get_render_allocation_report().pipe_collar_mesh_sharing as Dictionary).errors.has(
			"pipe collar torus-budget metadata drift"
		),
		"RED: mutating pipe-collar authored-budget metadata is rejected"
	)
	shared_mesh.set_meta(
		TorusGeometryBudget.AUTHORED_META, original_authored_tessellation
	)
	_check(
		bool((module.get_render_allocation_report().pipe_collar_mesh_sharing as Dictionary).valid),
		"restoring pipe-collar provenance metadata returns the allocation audit green"
	)


func _test_garden_bench_leg_batching(module: HabitatSpine) -> void:
	var report := module.get_render_allocation_report()
	var batching := report.garden_bench_leg_batching as Dictionary
	_check(
		bool(batching.valid)
		and batching.before == {
			"family_nodes": 6,
			"renderer_nodes": 6,
			"geometry_submissions": 6,
			"mesh_resources": 2,
			"material_resources": 1,
			"drawn_copies": 6,
		}
		and batching.current == {
			"family_nodes": 2,
			"renderer_nodes": 2,
			"geometry_submissions": 2,
			"mesh_resources": 2,
			"material_resources": 1,
			"drawn_copies": 6,
		},
		"garden bench legs freeze nodes/renderers/submissions 6->2, resources 2->2 and copies 6->6"
	)
	var shell := module.get_node_or_null(
		^"Structure/SideBranchGarden/GardenShell"
	) as Node3D
	var longitudinal := shell.get_node_or_null(
		^"GardenBenchLegsLongitudinal"
	) as MultiMeshInstance3D if shell != null else null
	var transverse := shell.get_node_or_null(
		^"GardenBenchLegsTransverse"
	) as MultiMeshInstance3D if shell != null else null
	var benches_exact := shell != null
	for bench_index in 3:
		benches_exact = benches_exact and shell.get_node_or_null(NodePath(
			"GardenBench%02d" % (bench_index + 1)
		)) is StaticBody3D
	_check(
		benches_exact
		and longitudinal != null and longitudinal.multimesh.instance_count == 4
		and transverse != null and transverse.multimesh.instance_count == 2
		and (batching.authored_transforms as Array).size() == 6
		and int(batching.collision_nodes) == 0
		and int(batching.interaction_nodes) == 0,
		"all three physical named benches remain while six exact leg poses move into authority-free batches"
	)
	if longitudinal != null:
		var transforms := longitudinal.get_meta("authored_instance_transforms", []) as Array
		var drifted := transforms.duplicate()
		drifted[0] = (drifted[0] as Transform3D).translated_local(Vector3(0.05, 0, 0))
		longitudinal.set_meta("authored_instance_transforms", drifted)
		var red := module.get_render_allocation_report()
		longitudinal.set_meta("authored_instance_transforms", transforms)
		_check(
			not bool((red.garden_bench_leg_batching as Dictionary).valid)
			and not bool(red.exact_counts)
			and bool(module.get_render_allocation_report().exact_counts),
			"moving one authored leg transform turns the allocation census red and restores cleanly"
		)


func _test_garden_column_collar_mesh_sharing(module: HabitatSpine) -> void:
	var report := module.get_render_allocation_report()
	var sharing := report.garden_column_collar_mesh_sharing as Dictionary
	_check(
		bool(sharing.valid)
		and (sharing.errors as PackedStringArray).is_empty()
		and sharing.before == {
			"geometry_nodes": 3,
			"geometry_submissions": 3,
			"visible_geometry_copies": 3,
			"primitive_mesh_allocations": 1,
			"multimesh_allocations": 0,
			"renderer_buffer_floats": 0,
		}
		and sharing.delta == {
			"geometry_nodes": -1,
			"geometry_submissions": -1,
			"visible_geometry_copies": 0,
			"primitive_mesh_allocations": 0,
			"multimesh_allocations": 1,
			"renderer_buffer_floats": 24,
		}
		and int(sharing.geometry_nodes) == 2
		and int(sharing.geometry_submissions) == 2
		and int(sharing.visible_geometry_copies) == 3
		and int(sharing.primitive_mesh_allocations) == 1
		and int(sharing.multimesh_allocations) == 1
		and int(sharing.renderer_buffer_floats) == 24
		and bool(sharing.renderer_buffer_matches_authored),
		"garden-column collars reduce renderer nodes/submissions 3 -> 2 while retaining three copies and one shared TorusMesh"
	)
	_check(
		str(sharing.landmark_path) == "ColumnCollar"
		and str(sharing.batch_path) == "ColumnCollarBatch"
		and module.has_node(
			^"Structure/SideBranchGarden/GardenColumn/ColumnCollar"
		)
		and module.has_node(
			^"Structure/SideBranchGarden/GardenColumn/ColumnCollarBatch"
		),
		"the stable capture landmark remains ordinary while two anonymous siblings use one named visual-only batch"
	)
	var column := module.get_node(
		^"Structure/SideBranchGarden/GardenColumn"
	) as Node3D
	var landmark := column.get_node(^"ColumnCollar") as MeshInstance3D
	var batch := column.get_node(^"ColumnCollarBatch") as MultiMeshInstance3D
	var expected_transforms := [
		Transform3D(Basis.IDENTITY, Vector3(14.4, 1.20, 20.2)),
		Transform3D(Basis.IDENTITY, Vector3(14.4, 2.90, 20.2)),
		Transform3D(Basis.IDENTITY, Vector3(14.4, 4.50, 20.2)),
	]
	var shared_mesh := landmark.mesh as TorusMesh
	var batched_transforms := (batch.get_meta("authored_instance_transforms", []) as Array)
	var copies_exact: bool = (
		shared_mesh != null
		and landmark.transform.is_equal_approx(expected_transforms[0])
		and batch.multimesh != null
		and batch.multimesh.mesh == shared_mesh
		and batch.multimesh.instance_count == 2
		and batched_transforms == expected_transforms.slice(1)
		and landmark.material_override == batch.material_override
		and landmark.material_overlay == null
		and landmark.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and landmark.layers == 1 and batch.layers == 1
		and landmark.visible and batch.visible
		and landmark.get_child_count() == 0 and batch.get_child_count() == 0
		and landmark.get_script() == null and batch.get_script() == null
		and landmark.get_groups().is_empty() and batch.get_groups().is_empty()
		and landmark.get_meta_list().is_empty()
		and bool(batch.get_meta("visual_detail_only", false))
		and StringName(batch.get_meta("authored_source_name", &"")) == &"ColumnCollar"
	)
	_check(
		copies_exact,
		"landmark and batch retain all three exact transforms, copper identity, renderer state and zero authority"
	)
	_check(
		shared_mesh != null
		and is_equal_approx(
			shared_mesh.inner_radius,
			HabitatSpine.GARDEN_COLUMN_COLLAR_INNER_RADIUS
		)
		and is_equal_approx(
			shared_mesh.outer_radius,
			HabitatSpine.GARDEN_COLUMN_COLLAR_OUTER_RADIUS
		)
		and shared_mesh.rings == HabitatSpine.GARDEN_COLUMN_COLLAR_BUDGETED_RINGS
		and shared_mesh.ring_segments \
			== HabitatSpine.GARDEN_COLUMN_COLLAR_BUDGETED_RING_SEGMENTS
		and shared_mesh.get_meta(
			TorusGeometryBudget.AUTHORED_META, Vector2i.ZERO
		) == Vector2i(48, 16)
		and shared_mesh.get_meta_list().size() == 1
		and shared_mesh.get_meta_list().has(TorusGeometryBudget.AUTHORED_META)
		and shared_mesh.get_surface_count() == 1
		and shared_mesh.material == null
		and not shared_mesh.resource_local_to_scene
		and sharing.authored_tessellation == Vector2i(48, 16)
		and sharing.live_tessellation == Vector2i(40, 16),
		"shared collar resource retains the exact live 40x16 recipe and authored 48x16 budget metadata"
	)

	var detached_report := report.duplicate(true)
	(detached_report.garden_column_collar_mesh_sharing as Dictionary)[
		"primitive_mesh_allocations"
	] = -1
	var detached_transforms := (
		(detached_report.garden_column_collar_mesh_sharing as Dictionary)
			.authored_transforms as Array
	)
	detached_transforms[0] = Transform3D.IDENTITY
	var fresh_sharing := (
		module.get_render_allocation_report().garden_column_collar_mesh_sharing as Dictionary
	)
	_check(
		int(fresh_sharing.primitive_mesh_allocations) == 1
		and not ((fresh_sharing.authored_transforms as Array)[0] as Transform3D).is_equal_approx(
			Transform3D.IDENTITY
		),
		"caller mutation cannot alter detached collar allocation or transform evidence"
	)

	var baseline_errors := module.get_validation_errors()
	batch.multimesh.mesh = shared_mesh.duplicate() as TorusMesh
	_check(
		module.get_validation_errors().has(
			"garden-column collar batch recipe, transforms or render state drift"
		),
		"RED: a private batch mesh fails immutable shared-resource identity"
	)
	batch.multimesh.mesh = shared_mesh
	var original_rings := shared_mesh.rings
	shared_mesh.rings = original_rings + 1
	_check(
		module.get_validation_errors().has(
			"garden-column collar TorusMesh recipe drift"
		),
		"RED: shared collar recipe mutation fails the live tessellation gate"
	)
	shared_mesh.rings = original_rings
	var authored_tessellation: Vector2i = shared_mesh.get_meta(
		TorusGeometryBudget.AUTHORED_META
	)
	shared_mesh.set_meta(
		TorusGeometryBudget.AUTHORED_META, Vector2i(47, 16)
	)
	_check(
		module.get_validation_errors().has(
			"garden-column collar torus-budget metadata drift"
		),
		"RED: shared collar authored-budget mutation fails its 48x16 metadata gate"
	)
	shared_mesh.set_meta(TorusGeometryBudget.AUTHORED_META, authored_tessellation)
	var copper_material := batch.material_override
	batch.material_override = null
	_check(
		module.get_validation_errors().has(
			"garden-column collar batch recipe, transforms or render state drift"
		),
		"RED: collar material-identity mutation fails the renderer-state gate"
	)
	batch.material_override = copper_material
	batch.layers = 2
	_check(
		module.get_validation_errors().has(
			"garden-column collar batch recipe, transforms or render state drift"
		),
		"RED: collar renderer-layer mutation fails the renderer-state gate"
	)
	batch.layers = 1
	landmark.set_meta("station_service_detail", true)
	_check(
		module.get_validation_errors().has(
			"garden-column collar landmark gained semantic authority"
		),
		"RED: service metadata on visual collar stock fails the zero-authority gate"
	)
	landmark.remove_meta("station_service_detail")
	_check(
		module.get_validation_errors() == baseline_errors,
		"restoring collar identity, recipe, budget, renderer and authority state restores the Habitat audit"
	)


func _test_garden_branch(module: HabitatSpine) -> void:
	var door := module.get_deferred_branch_access()
	_check(door != null, "garden branch exposes a reusable StationDoor")
	if door == null:
		return
	# Every assertion here used to require the opposite, and the reason it was
	# right then is the reason it is right now: the door's state has to agree with
	# what is behind it. It was locked and explicitly deferred while nothing was
	# there; there is a garden bay there now, so a locked door would be a published
	# route the player cannot walk. The evidence caveat did not weaken — it moved
	# from "no source proves an adjacent room, so none exists" to "no source
	# describes anything here, and what is here is invented and labelled as such",
	# which is the same claim about the sources and a different claim about the
	# content.
	_check(not door.locked and not door.deferred_access, "the opened branch is neither locked nor deferred")
	_check(door.can_interact(module), "the opened branch is a usable route rather than a landmark")
	_check("GARDEN BAY ACCESS" in door.get_interaction_prompt(), "branch prompt names the room it opens onto")
	_check("No source describes" in str(door.get_meta("content_note")), "door metadata records the room behind it as invented")
	_check(module.has_room(&"garden-cupola"), "the opened branch publishes a real registered room")
	var branch_ray := await _ray_through_door(door)
	_check(not branch_ray.is_empty(), "initially closed garden door blocks a real physics ray")
	_check(not module.has_room(&"habitat-side-branch"), "obsolete side-branch placeholder never appears in room registry")
	_check(
		module.contains_room(&"garden-cupola", module.get_route_marker(&"deferred-branch").global_position),
		"garden marker sits beyond the pressure door inside its published room"
	)
	_check(door.interact(module), "garden StationDoor accepts an open interaction")
	var garden_access_opened := await _wait_for_door_state(door, StationDoor.DoorState.OPEN, 1.5)
	_check(garden_access_opened and not door.is_portal_blocked(), "garden StationDoor reaches a fully clear open state")
	var open_branch_ray := await _ray_through_door(door)
	_check(open_branch_ray.is_empty(), "open garden StationDoor exposes a clear physical threshold")


func _test_negative_space(module: HabitatSpine) -> void:
	var samples := module.get_negative_space_samples()
	_check(samples.size() == 4, "module publishes integration-critical negative-space samples")
	var every_sample_empty := true
	for sample in samples:
		var hit := await _ray_local(module, sample + Vector3.UP * 7.0, sample - Vector3.UP * 4.0)
		if not hit.is_empty():
			every_sample_empty = false
	_check(every_sample_empty, "connector shoulders and corridor-side footprint remain genuine station void")
	var corridor_roof := await _ray_local(module, Vector3(0, 1.0, 10.0), Vector3(0, 8.0, 10.0))
	_check(not corridor_roof.is_empty(), "pressurized corridor has a physical ceiling distinct from exterior void")
	var common_roof := await _ray_local(module, Vector3(0, 1.0, 24.0), Vector3(0, 8.0, 24.0))
	_check(not common_roof.is_empty(), "observation/common area has a physical pressure ceiling")


func _test_collision_contract(module: HabitatSpine) -> void:
	var bodies := module.find_children("*", "StaticBody3D", true, false)
	_check(bodies.size() >= 70, "module contains substantial collision-backed architecture, glazing, and furniture")
	var every_body_canonical := true
	var every_body_shaped := true
	for candidate in bodies:
		var body := candidate as StaticBody3D
		var layer_is_valid := body.collision_layer == WORLD_LAYER
		if body.name == "PortalBlocker":
			layer_is_valid = body.collision_layer == WORLD_LAYER or body.collision_layer == 0
		every_body_canonical = every_body_canonical and layer_is_valid and body.collision_mask == 0
		if body.find_children("*", "CollisionShape3D", true, false).is_empty():
			every_body_shaped = false
	_check(every_body_canonical, "every static collider follows canonical World layer/mask contract")
	_check(every_body_shaped, "every StaticBody owns at least one real collision shape")
	_check(module.get_main_access().collision_layer == PhysicsLayers.INTERACTABLE, "main StationDoor remains discoverable on Interactable layer")
	_check(module.get_deferred_branch_access().collision_layer == PhysicsLayers.INTERACTABLE, "garden StationDoor remains discoverable on Interactable layer")


func _test_lifecycle(module: HabitatSpine) -> void:
	var live_snapshot := _lifecycle_snapshot(module)
	var floor := module.get_node_or_null(
		^"Structure/PressurizedHabitatCorridor/HabitatFloor"
	) as StaticBody3D
	_test_root.remove_child(module)
	module.set_module_enabled(false)
	_check(
		_lifecycle_snapshot(module) == live_snapshot,
		"detached direct disable leaves retained enabled, visibility, and collision state unchanged"
	)
	_test_root.add_child(module)
	await process_frame
	module.set_module_enabled(false)
	_check(
		not module.is_module_enabled()
		and not module.visible
		and floor != null and floor.collision_layer == 0,
		"re-added Habitat accepts a fresh live disable of its root and representative floor"
	)
	module.set_module_enabled(true)
	_check(
		module.is_module_enabled()
		and module.visible
		and floor != null and floor.collision_layer == WORLD_LAYER,
		"fresh live re-enable restores the root and representative floor"
	)
	var reentered_snapshot := _lifecycle_snapshot(module)
	module.queue_free()
	module.set_module_enabled(false)
	_check(
		_lifecycle_snapshot(module) == reentered_snapshot,
		"queued direct disable leaves retained enabled, visibility, and collision state unchanged"
	)


func _stable_module_path(module: Node, node: Node) -> NodePath:
	var segments := PackedStringArray()
	while node != module:
		var segment := String(node.name)
		if segment.begins_with("@") and segment.get_slice_count("@") == 3 \
				and segment.get_slice("@", 2).is_valid_int():
			segment = "@%s@%d" % [node.get_class(), node.get_index()]
		segments.insert(0, segment)
		node = node.get_parent()
	return NodePath("/".join(segments))


func _lifecycle_snapshot(module: HabitatSpine, canonical_paths := false) -> Dictionary:
	var body_states: Array[Dictionary] = []
	for raw_body in StationModuleContract.collect_static_bodies(module):
		var body := raw_body as StaticBody3D
		var state := {
			"path": _stable_module_path(module, body) if canonical_paths else module.get_path_to(body),
			"visible": body.visible,
			"collision_layer": body.collision_layer,
			"collision_mask": body.collision_mask,
		}
		if canonical_paths:
			var shapes: Array[Dictionary] = []
			for child in body.get_children():
				if child is CollisionShape3D:
					var collision := child as CollisionShape3D
					shapes.append({
						"path": _stable_module_path(body, collision), "transform": collision.transform,
						"disabled": collision.disabled,
						"type": collision.shape.get_class() if collision.shape != null else "",
						"bounds": collision.shape.get_debug_mesh().get_aabb() if collision.shape != null else AABB(),
					})
			state["shapes"] = shapes
		body_states.append(state)
	body_states.sort_custom(
		func(first: Dictionary, second: Dictionary) -> bool:
			return str(first.path) < str(second.path)
	)
	return {
		"enabled": module.is_module_enabled(),
		"visible": module.visible,
		"body_states": body_states,
	}.duplicate(true)


func _test_cleanup(module: HabitatSpine) -> void:
	var module_reference: WeakRef = weakref(module)
	var main_access_reference: WeakRef = weakref(module.get_main_access())
	var deferred_reference: WeakRef = weakref(module.get_deferred_branch_access())
	var bunk_reference: WeakRef = weakref(module.find_child("BunkAlcove01", true, false))
	module.queue_free()
	module = null
	await process_frame
	await physics_frame
	await process_frame
	_check(module_reference.get_ref() == null, "module root cleans up without a retained instance")
	_check(main_access_reference.get_ref() == null and deferred_reference.get_ref() == null, "both StationDoor children clean up with module")
	_check(bunk_reference.get_ref() == null, "procedural room contents clean up with module")
	_test_root.queue_free()
	await process_frame


func _ray_local(module: HabitatSpine, local_from: Vector3, local_to: Vector3) -> Dictionary:
	await physics_frame
	var query := PhysicsRayQueryParameters3D.create(module.to_global(local_from), module.to_global(local_to), WORLD_LAYER)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return module.get_world_3d().direct_space_state.intersect_ray(query)


func _ray_through_door(door: StationDoor) -> Dictionary:
	await physics_frame
	var query := PhysicsRayQueryParameters3D.create(
		door.to_global(Vector3(0, 1.7, -1.65)),
		door.to_global(Vector3(0, 1.7, 1.65)),
		WORLD_LAYER
	)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return door.get_world_3d().direct_space_state.intersect_ray(query)


func _intersect_shape_local(module: HabitatSpine, shape: Shape3D, local_transform: Transform3D, max_results: int) -> Array[Dictionary]:
	await physics_frame
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = module.global_transform * local_transform
	query.collision_mask = WORLD_LAYER
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return module.get_world_3d().direct_space_state.intersect_shape(query, max_results)


## Physics frames a nominal duration of simulated time is worth at the project's
## configured tick rate, plus a fixed frame grace.
func _frame_budget(seconds: float) -> int:
	var required := int(ceil(maxf(seconds, 0.0) * float(Engine.physics_ticks_per_second)))
	return maxi(required, 1) + FRAME_BUDGET_GRACE


## Waits for a door to reach `expected_state` on the physics clock, which is the
## clock `StationDoor` actually advances its panel on.
##
## The budget deliberately counts physics steps rather than wall-clock seconds. A
## `Time.get_ticks_msec()` deadline measures the monotonic clock, and under load
## Godot drops physics steps rather than letting the simulation spiral, so the
## wall clock reaches the deadline while the panel has been stepped only part of
## the way. The wait then returned silently and the caller asserted on a door
## caught mid-travel — a false failure, not a defect. Counting frames gives the
## door the same amount of simulation however busy the box is, and still fails a
## genuinely stuck door because the budget remains finite.
##
## Returns whether the state was actually reached so callers can assert on it
## rather than assume it.
func _wait_for_door_state(door: StationDoor, expected_state: int, travel_seconds: float) -> bool:
	var frame_budget := _frame_budget(travel_seconds)
	var frames := 0
	while is_instance_valid(door) and door.get_state() != expected_state:
		if frames >= frame_budget:
			break
		await physics_frame
		frames += 1
	await process_frame
	return is_instance_valid(door) and door.get_state() == expected_state


func _capture_forward_plus(
	service_only: bool,
	galley_mugs_only: bool = false,
	approach_only: bool = false
) -> void:
	root.size = Vector2i(1400, 900)
	_check(
		RenderingServer.get_current_rendering_method() == &"forward_plus"
		and DisplayServer.get_name() == "X11"
		and not RenderingServer.get_video_adapter_name().is_empty(),
		"Habitat approach capture has a live X11 Forward+ renderer"
	)
	var capture_root := Node3D.new()
	capture_root.name = "HabitatSpineForwardPlusCapture"
	root.add_child(capture_root)
	var module := MODULE_SCENE.instantiate() as HabitatSpine
	capture_root.add_child(module)

	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("071016")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("8da6aa")
	environment.ambient_light_energy = 0.42
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	capture_root.add_child(world_environment)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-52, -32, 0)
	key_light.light_color = Color("dbe9e7")
	key_light.light_energy = 1.15
	key_light.shadow_enabled = true
	capture_root.add_child(key_light)
	var rim_light := DirectionalLight3D.new()
	rim_light.rotation_degrees = Vector3(-18, 146, 0)
	rim_light.light_color = Color("5799ad")
	rim_light.light_energy = 0.6
	capture_root.add_child(rim_light)

	var camera := Camera3D.new()
	camera.fov = 54.0
	camera.near = 0.08
	camera.current = true
	camera.position = Vector3(22.0, 14.5, -20.0)
	capture_root.add_child(camera)
	if approach_only:
		# Normal station-side connector approach: the retained sign stays high on
		# the pressure facade while the threshold and widening floor cues remain in
		# frame. This is a stable composition-only witness, not a route or collision
		# test and not a new evidence contract.
		camera.fov = 52.0
		camera.position = Vector3(0.0, 1.70, -5.10)
		camera.look_at(Vector3(0.0, 2.90, 0.10), Vector3.UP)
		for _frame in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		var approach_image := root.get_texture().get_image()
		var approach_error := approach_image.save_png("/tmp/habitat-spine-approach.png")
		if approach_error != OK:
			push_error("Failed to save habitat approach capture: %s" % approach_error)
		print("HABITAT_SPINE_APPROACH_CAPTURE_OK")
		capture_root.queue_free()
		await process_frame
		quit(0 if approach_error == OK and _failures.is_empty() else 1)
		return
	if galley_mugs_only:
		_test_galley_mug_batch(module)
		camera.fov = 45.0
		camera.position = Vector3(-4.35, 1.60, 20.55)
		camera.look_at(Vector3(-6.76, 1.16, 21.25), Vector3.UP)
		for _frame in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		var galley_image := root.get_texture().get_image()
		var galley_error := galley_image.save_png("/tmp/habitat-spine-galley-mugs.png")
		if galley_error != OK:
			push_error("Failed to save Habitat galley-mug capture: %s" % galley_error)
		print("HABITAT_SPINE_GALLEY_MUG_CAPTURE_OK")
		capture_root.queue_free()
		await process_frame
		quit(0 if galley_error == OK and _failures.is_empty() else 1)
		return
	if service_only:
		_test_cabinet_louvre_batch(module)
		camera.position = Vector3(1.9, 1.68, 16.6)
		camera.look_at(Vector3(-4.6, 1.5, 6.4), Vector3.UP)
		for _frame in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		var service_image := root.get_texture().get_image()
		var service_error := service_image.save_png("/tmp/habitat-spine-cabinet-louvres.png")
		if service_error != OK:
			push_error("Failed to save habitat cabinet-louvre capture: %s" % service_error)
		print("HABITAT_SPINE_SERVICE_CAPTURE_OK")
		capture_root.queue_free()
		await process_frame
		quit(0 if service_error == OK and _failures.is_empty() else 1)
		return
	camera.look_at(Vector3(0, 2.1, 13.0), Vector3.UP)
	for _frame in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var overview := root.get_texture().get_image()
	var overview_error := overview.save_png("/tmp/habitat-spine-overview.png")
	if overview_error != OK:
		push_error("Failed to save habitat overview capture: %s" % overview_error)

	camera.position = Vector3(0, 2.5, 18.7)
	camera.look_at(Vector3(0, 1.65, 27.5), Vector3.UP)
	for _frame in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	var interior := root.get_texture().get_image()
	var interior_error := interior.save_png("/tmp/habitat-spine-common.png")
	if interior_error != OK:
		push_error("Failed to save habitat common capture: %s" % interior_error)
	print("HABITAT_SPINE_CAPTURE_OK")
	capture_root.queue_free()
	await process_frame
	quit(0 if overview_error == OK and interior_error == OK else 1)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: ", description)
	else:
		_failures.append(description)
		push_error("FAIL: " + description)


func _finish() -> void:
	if _failures.is_empty():
		print("HABITAT_SPINE_TEST_OK")
		quit(0)
	else:
		print("HABITAT_SPINE_TEST_FAILED: ", ", ".join(_failures))
		quit(1)
