extends SceneTree

## Behaviour of the station render budget on a small authored fixture: which
## casters are merged, which are left alone, what a merge is made of, how a
## merged caster is handed back, and which lights gain a distance fade.

var _failures: Array[String] = []
var _assertions := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var world := Node3D.new()
	world.name = "FixtureWorld"
	root.add_child(world)

	var opaque := StandardMaterial3D.new()
	var two_sided := StandardMaterial3D.new()
	two_sided.cull_mode = BaseMaterial3D.CULL_DISABLED
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var lamp := StandardMaterial3D.new()
	lamp.emission_enabled = true

	var crate := _box(world, "Crate", Vector3(100.0, 1.0, 100.0), Vector3.ONE, opaque)
	var bracket := _box(world, "Bracket", Vector3(101.5, 1.0, 100.0), Vector3(0.2, 0.2, 0.2), opaque)
	var panel := _box(world, "Panel", Vector3(103.0, 1.0, 100.0), Vector3.ONE, two_sided)
	var window := _box(world, "Window", Vector3(104.5, 1.0, 100.0), Vector3.ONE, glass)
	var lens := _box(world, "Lens", Vector3(106.0, 1.0, 100.0), Vector3(0.1, 0.1, 0.1), lamp)
	var far_crate := _box(world, "FarCrate", Vector3(160.0, 1.0, 100.0), Vector3.ONE, opaque)
	var mirrored := _box(world, "Mirrored", Vector3(100.0, 1.0, 103.0), Vector3.ONE, opaque)
	mirrored.scale = Vector3(-1.0, 1.0, 1.0)
	var envelope := _box(world, "ShadowEnvelope", Vector3(102.0, 1.0, 103.0), Vector3.ONE, opaque)
	envelope.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	var hidden := _box(world, "Hidden", Vector3(100.0, 1.0, 106.0), Vector3.ONE, opaque)
	hidden.visible = false
	var body := CharacterBody3D.new()
	body.position = Vector3(100.0, 1.0, 109.0)
	world.add_child(body)
	var hull := _box(body, "Hull", Vector3.ZERO, Vector3.ONE, opaque)
	# Wholly inside the first listed never-lit volume.
	var volume: Array = StationRenderBudget.NEVER_LIT_VOLUMES[0]
	var volume_centre := (Vector3(volume[0], volume[1], volume[2]) + Vector3(volume[3], volume[4], volume[5])) * 0.5
	var sealed := _box(world, "Sealed", volume_centre, Vector3(0.2, 0.2, 0.2), opaque)

	var budget := StationRenderBudget.new()
	world.add_child(budget)
	await process_frame
	budget.begin()
	_check(str(budget.get_report().phase) == "IDLE" or DisplayServer.get_name() != "headless",
		"a headless run leaves the authored scene alone unless the pass is forced")
	budget.run_to_completion(true)
	var report := budget.get_report()
	_check(str(report.phase) == "WATCH", "the forced pass runs to its upkeep phase")
	_check(int(report.merged_sources) == 5,
		"only static, visible, plainly opaque casters are merged (crate, bracket, panel, lens, far crate): %d" % int(report.merged_sources))
	_check(int(report.merged_triangles) == 5 * 12,
		"a merge holds exactly its sources' triangles: %d" % int(report.merged_triangles))
	_check(int(report.shadow_chunks) == 2 and int(report.shadow_chunk_instances) == 3,
		"casters merge per 12 m cell and per culling mode: %d chunks, %d instances" % [
			int(report.shadow_chunks), int(report.shadow_chunk_instances)])
	_check(int(report.never_lit_sources) == 1, "a caster wholly inside a never-lit volume joins no merge")
	_check(envelope.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,
		"an existing shadows-only envelope is left to cast for itself, so it can never be drawn")
	var untouched := true
	for node: MeshInstance3D in [crate, bracket, panel, window, lens, far_crate, mirrored, hull, sealed]:
		untouched = untouched and node.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_check(untouched, "every source keeps its authored cast_shadow property")
	_check(is_zero_approx(bracket.visibility_range_end) and bracket.layers == 1,
		"no source gains a visibility range or changes layer")

	# A merged caster that moves is handed its own shadow back.
	crate.position.x += 0.5
	for _frame in StationRenderBudget.REBUILD_DELAY_FRAMES + 8:
		await process_frame
	report = budget.get_report()
	_check(int(report.released_sources) == 1, "a moved caster is released from its merge: %d" % int(report.released_sources))
	_check(int(report.merged_sources) == 4 and int(report.merged_triangles) == 4 * 12,
		"its cell is rebuilt from the casters that stayed put: %d sources" % int(report.merged_sources))

	# Hiding a merged caster is answered at once, not on the next watch pass.
	bracket.visible = false
	report = budget.get_report()
	_check(int(report.released_sources) == 2 and int(report.shadow_chunk_instances) == 1,
		"a hidden caster is released, and its cell dissolved, in the same frame: %d released, %d instances" % [
			int(report.released_sources), int(report.shadow_chunk_instances)])
	world.visible = false
	world.visible = true
	_check(int(budget.get_report().released_sources) == 2, "hiding and showing the whole station releases nothing")

	# Freeing the pass hands every caster back and leaves nothing behind.
	budget.free()
	_check(crate.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON and is_instance_valid(sealed),
		"freeing the pass leaves the authored tree intact")

	_check_light_fades(world, body)

	world.queue_free()
	await process_frame
	_finish()


func _check_light_fades(world: Node3D, body: CharacterBody3D) -> void:
	var guide := OmniLight3D.new()
	guide.omni_range = 7.0
	world.add_child(guide)
	var mast := SpotLight3D.new()
	mast.spot_range = 36.0
	mast.spot_angle = 47.0
	mast.shadow_enabled = true
	world.add_child(mast)
	var authored := OmniLight3D.new()
	authored.distance_fade_enabled = true
	authored.distance_fade_begin = 60.0
	authored.distance_fade_length = 25.0
	world.add_child(authored)
	var mounted := OmniLight3D.new()
	body.add_child(mounted)
	var changed := StationRenderBudget.apply_light_distance_fades(world)
	_check(changed == 2, "only unfaded station omni and spot lights gain a fade: %d" % changed)
	_check(guide.distance_fade_enabled
		and is_equal_approx(guide.distance_fade_begin, 7.0 * StationRenderBudget.LIGHT_FADE_BEGIN_PER_METRE)
		and is_equal_approx(guide.distance_fade_length, 7.0 * StationRenderBudget.LIGHT_FADE_LENGTH_PER_METRE),
		"an omni fades where its pool is a few pixels wide")
	_check(mast.distance_fade_enabled
		and is_equal_approx(mast.distance_fade_shadow, mast.distance_fade_begin + mast.distance_fade_length),
		"a shadowed light keeps its shadow for as long as it is lit")
	_check(is_equal_approx(authored.distance_fade_begin, 60.0) and is_equal_approx(authored.distance_fade_length, 25.0),
		"an authored fade is left exactly as written")
	_check(not mounted.distance_fade_enabled, "a light riding a body is left to its owner")
	_check(StationRenderBudget.apply_light_distance_fades(world) == 0, "the fade pass is idempotent")


func _box(parent: Node3D, node_name: String, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance


func _check(condition: bool, description: String) -> void:
	_assertions += 1
	if condition:
		print("PASS: ", description)
	else:
		_failures.append(description)
		push_error("FAIL: " + description)


func _finish() -> void:
	if _failures.is_empty():
		print("STATION_RENDER_BUDGET_TEST_OK: %d assertions" % _assertions)
		quit(0)
	else:
		print("STATION_RENDER_BUDGET_TEST_FAILED: ", "; ".join(_failures))
		quit(1)
