extends SceneTree

const CENSUS := preload("res://tools/station_walkable_area_census.gd")
const WORLD_SCENE := preload("res://scenes/world/shipyard_world.tscn")
# Current walkability baseline: the freight branch's connection leaf B grew 0.30 m
# eastward over its 4.2 m depth so its edge meets the registry shelf instead of
# stopping short of it over open space (+1.259996 m2 raw). Leaves A and C already
# lap that strip for 0.30 m at each end, so the coplanar union counts 1.094984 m2
# of it. The breaker overlook adds two surfaces and one ramp (15 m2 projected);
# all 420 representative support probes remain backed by live World collision.
const EXPECTED_GROSS_PROJECTED_M2 := 8592.079173
const EXPECTED_COUNTED_PROJECTED_M2 := 8421.793383
const EXPECTED_TRUE_SURFACE_M2 := 8437.193255
const ORIGINAL_STATION_BASELINE_M2 := 6849.844560
const EXPECTED_EXPANSION_M2 := 1571.948823
const EXPECTED_EXPANSION_PERCENT := 22.948678751

var _failures: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var world := WORLD_SCENE.instantiate() as Node3D
	_check(world != null, "production station world instantiates")
	if world == null:
		_finish()
		return
	root.add_child(world)
	await process_frame
	await physics_frame
	await physics_frame

	var report: Dictionary = CENSUS.measure_production(
		world, world.get_world_3d().direct_space_state
	)
	_test_production_baseline(world, report)
	var repeat: Dictionary = CENSUS.measure_production(
		world, world.get_world_3d().direct_space_state
	)
	_check(
		CENSUS.canonical_aggregate_json(report) == CENSUS.canonical_aggregate_json(repeat),
		"a repeated live census emits byte-identical aggregate JSON"
	)

	world.queue_free()
	await process_frame
	await physics_frame
	await _test_invalid_and_extension_fixtures()
	_finish()


func _test_production_baseline(world: Node3D, report: Dictionary) -> void:
	print("STATION_WALKABLE_AREA_CENSUS: surfaces=%d ramps=%d gross=%.6f union=%.6f true=%.6f ramp_projected=%.9f ramp_true=%.9f support=%d/%d landing_decks=%d landing_deck_projected=%.6f landing_deck_support=%d/%d" % [
		report.surface_count, report.ramp_count, report.gross_projected_horizontal_m2,
		report.total_projected_horizontal_m2, report.total_true_surface_m2,
		report.ramp_projected_horizontal_m2, report.ramp_true_surface_m2,
		report.physics_support_samples, report.physics_support_samples_total,
		report.landing_deck_count, report.landing_deck_projected_horizontal_m2,
		report.landing_deck_support_samples, report.landing_deck_support_samples_total,
	])
	for error: String in report.errors:
		print("STATION_WALKABLE_AREA_ERROR: ", error)
	_check(bool(report.valid) and (report.errors as PackedStringArray).is_empty(), "production census is structurally valid")
	# f2d41984f seated the Cinder craft on four colliding `landing_deck` bodies.
	# They are validated and fully supported but reported apart from the
	# pedestrian circulation roster, so the frozen totals below do not move.
	_check(
		int(report.landing_deck_count) == 4
		and _near(report.landing_deck_projected_horizontal_m2, 2595.880005)
		and int(report.landing_deck_support_samples) == 20
		and int(report.landing_deck_support_samples_total) == 20,
		"four Cinder landing decks report 2595.880005 m2 separately with live support at every probe"
	)
	_check(int(report.surface_count) == 84 and int(report.ramp_count) == 6, "trimmed station roster contains exactly 84 surfaces and six ramps")
	_check(_near(report.gross_projected_horizontal_m2, EXPECTED_GROSS_PROJECTED_M2), "raw declared footprint is frozen at 8592.079173 m2")
	_check(_near(report.total_projected_horizontal_m2, EXPECTED_COUNTED_PROJECTED_M2), "coplanar-unioned walkable baseline is frozen at 8421.793383 m2")
	_check(_near(report.total_true_surface_m2, EXPECTED_TRUE_SURFACE_M2), "true-surface baseline is frozen at 8437.193255 m2")
	var expansion_m2 := float(report.total_projected_horizontal_m2) - ORIGINAL_STATION_BASELINE_M2
	var expansion_percent := expansion_m2 / ORIGINAL_STATION_BASELINE_M2 * 100.0
	_check(
		_near(expansion_m2, EXPECTED_EXPANSION_M2)
		and absf(expansion_percent - EXPECTED_EXPANSION_PERCENT) <= 0.0000005
		and expansion_percent >= 18.0
		and expansion_percent <= 23.0,
		"live merged union adds exactly 1571.948823 m2 / 22.948678751 percent against the original 6849.844560 m2 baseline"
	)
	_check(
		_near(report.ramp_projected_horizontal_m2, 147.979998)
		and _near(report.ramp_true_surface_m2, 163.379870),
		"ramps separately report exact projected and inclined surface area"
	)
	_check(
		int(report.physics_support_samples) == 420
		and int(report.physics_support_samples_total) == 420,
		"all five representative points on every trimmed-station surface have live World support"
	)
	var fleet_owner := (report.owner_totals as Array).filter(
		func(row: Dictionary) -> bool: return row.owner == "fleet-expansion-berths"
	)
	_check(
		fleet_owner.size() == 1
		and int((fleet_owner[0] as Dictionary).surface_count) == 6
		and _near(float((fleet_owner[0] as Dictionary).gross_projected_horizontal_m2), 164.75)
		and _near(float((fleet_owner[0] as Dictionary).projected_horizontal_m2), 162.749991),
		"Fleet declares all six boxes, including the Dock 05 apron, as exactly 164.75 gross / 162.75 unique m2"
	)

	var identities := PackedStringArray()
	var forbidden_selected := false
	for row: Dictionary in report.rows:
		identities.append("%s/%s" % [row.owner, row.surface_id])
		var path := String(row.path)
		for forbidden in ["NearbySectorCluster", "JovianFreightShipBerth", "Vehicle", "Roof", "Ceiling"]:
			forbidden_selected = forbidden_selected or path.contains(forbidden)
	var sorted_identities := identities.duplicate()
	sorted_identities.sort()
	_check(identities == sorted_identities, "per-owner and per-surface rows are stably sorted")
	_check(not forbidden_selected, "ships, vehicles, roofs, ceilings, and nearby-sector geometry select no census row")
	_check(
		not world.has_node(^"NearbySectorCluster")
		and world.has_node(^"JovianFreightShipBerth"),
		"the station census excludes streamed Cinder by architectural absence and live berth geometry by contract"
	)
	_check(
		String(report.source_sha).length() == 40
		and not String(report.engine).is_empty()
		and report.profile == "production_station_walkable_collision_v1",
		"aggregate records source SHA, engine, and measurement profile"
	)


func _test_invalid_and_extension_fixtures() -> void:
	var fixture := Node3D.new()
	fixture.name = "CensusFixtures"
	root.add_child(fixture)
	var overlap_a := _add_box(fixture, "OverlapA", Vector3(2.0, 0.2, 2.0), Vector3(1000.0, 0.0, 0.0), 1)
	var overlap_b := _add_box(fixture, "OverlapB", Vector3(2.0, 0.2, 2.0), Vector3(1000.5, 0.0, 0.0), 1)
	var unsupported := _add_box(fixture, "Unsupported", Vector3(2.0, 0.2, 2.0), Vector3(2000.0, 0.0, 0.0), 0)
	var tagged := _add_box(fixture, "TaggedExtension", Vector3(3.0, 0.2, 2.0), Vector3(3000.0, 0.0, 0.0), 1)
	tagged.set_meta("walkable_surface", true)
	tagged.set_meta("walkable_surface_id", &"extension-slab")
	tagged.set_meta("walkable_surface_owner", &"later_module")
	tagged.set_meta("walkable_surface_kind", &"level")
	await process_frame
	await physics_frame
	await physics_frame
	var space := fixture.get_world_3d().direct_space_state

	var overlap_declarations: Array[Dictionary] = [
		_declaration(overlap_a, fixture, &"overlap-a"),
		_declaration(overlap_b, fixture, &"overlap-b"),
	]
	var rejected: Dictionary = CENSUS.measure(fixture, overlap_declarations, space)
	_check(_errors_contain(rejected, "coplanar walkable surfaces overlap"), "undeclared coplanar overlap is rejected")
	_check(
		_near(rejected.gross_projected_horizontal_m2, 8.0)
		and _near(rejected.total_projected_horizontal_m2, 5.0),
		"overlapping slabs retain 8 m2 raw audit area but contribute only their 5 m2 union"
	)
	var accepted_union: Dictionary = CENSUS.measure(fixture, overlap_declarations, space, false, true)
	_check(bool(accepted_union.valid) and _near(accepted_union.total_projected_horizontal_m2, 5.0), "explicit handoff-union policy is valid and cannot double-count a slab")

	var missing: Dictionary = CENSUS.measure(fixture, [{
		"owner": &"fixture",
		"surface_id": &"missing",
		"path": NodePath("Absent"),
		"kind": &"level",
	}], space)
	_check(_errors_contain(missing, "missing declared surface"), "missing declared surface is rejected")

	var duplicate_path: Array[Dictionary] = [
		_declaration(overlap_a, fixture, &"first-name"),
		_declaration(overlap_a, fixture, &"second-name"),
	]
	var duplicate: Dictionary = CENSUS.measure(fixture, duplicate_path, space)
	_check(_errors_contain(duplicate, "one collision body declared more than once"), "one collision body cannot be counted under duplicate identities")

	var unsupported_report: Dictionary = CENSUS.measure(
		fixture, [_declaration(unsupported, fixture, &"unsupported")], space
	)
	_check(
		_errors_contain(unsupported_report, "unsupported collision policy")
		and _errors_contain(unsupported_report, "no representative live physics support"),
		"a declared shape without live World support is rejected"
	)

	var discovered: Dictionary = CENSUS.measure(fixture, [], space, true)
	_check(
		bool(discovered.valid)
		and int(discovered.surface_count) == 1
		and discovered.rows[0].owner == "later_module"
		and discovered.rows[0].surface_id == "extension-slab"
		and _near(discovered.total_projected_horizontal_m2, 6.0),
		"later modules join the census through stable live surface metadata"
	)
	fixture.queue_free()
	await process_frame


func _add_box(
		parent: Node3D,
		body_name: String,
		size: Vector3,
		position: Vector3,
		layer: int
	) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = body_name
	body.position = position
	body.collision_layer = layer
	body.collision_mask = 0
	var collision := CollisionShape3D.new()
	collision.name = "Collision"
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)
	return body


func _declaration(body: StaticBody3D, fixture: Node3D, surface_id: StringName) -> Dictionary:
	return {
		"owner": &"fixture",
		"surface_id": surface_id,
		"path": fixture.get_path_to(body),
		"kind": &"level",
	}


func _errors_contain(report: Dictionary, fragment: String) -> bool:
	for error: String in report.errors:
		if error.contains(fragment):
			return true
	return false


func _near(actual: Variant, expected: float) -> bool:
	return absf(float(actual) - expected) <= 0.0000015


func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: ", description)
	else:
		_failures.append(description)
		push_error("FAIL: " + description)


func _finish() -> void:
	if _failures.is_empty():
		print("STATION_WALKABLE_AREA_CENSUS_TEST_OK")
		quit(0)
	else:
		print("STATION_WALKABLE_AREA_CENSUS_TEST_FAILED: ", ", ".join(_failures))
		quit(1)
