extends SceneTree

## Proof that sharing procedural ship stock arrays per recipe changes nothing a
## craft builds.
##
## `ShipMeshRecipes` lets a second craft of one type skip the per-vertex loops
## that produced its hull, armour and cockpit stock. That is only sound if
##
## 1. a craft built from kept arrays is the craft built from scratch: the same
##    nodes in the same order, each drawing the same vertices, indices and
##    materials;
## 2. every keyed generator is a pure function of its recipe, so the arrays kept
##    for a recipe are the arrays any craft would have generated for it;
## 3. resource identity is untouched: two craft never share a mesh they did not
##    share before, because mesh censuses and the fitout consolidation's
##    shared-stock arithmetic both read identity.
##
## Each craft below is built cold, built again from the warm cache, and built a
## third time with `ShipMeshRecipes.set_verify(true)`, which regenerates every
## recipe and compares it with the kept payload.

const RECIPES := preload("res://scripts/ships/ship_mesh_recipes.gd")

## Every opponent hull recipe, plus two `HeroShip` craft that share the common
## cockpit rig.
const CRAFT_SCENES: Array[String] = [
	"res://scenes/ships/range_opponent.tscn",
	"res://scenes/ships/standoff_picket_opponent.tscn",
	"res://scenes/ships/flanking_skirmisher_opponent.tscn",
	"res://scenes/ships/torpedo_boat_opponent.tscn",
	"res://scenes/ships/press_repeater_opponent.tscn",
	"res://scenes/ships/courier_runner_opponent.tscn",
	"res://scenes/ships/torrent_interceptor.tscn",
	"res://scenes/ships/arrow_recon_ship.tscn",
]

var _assertions := 0
var _failures := PackedStringArray()


func _init() -> void:
	call_deferred("_run")


func _check(condition: bool, label: String) -> void:
	_assertions += 1
	if not condition:
		_failures.append(label)


func _run() -> void:
	_test_recipe_key_is_copied()
	var holder := Node3D.new()
	holder.name = "ShipMeshRecipeCacheTestRoot"
	root.add_child(holder)
	RECIPES.clear()
	for scene_path in CRAFT_SCENES:
		var label := scene_path.get_file().get_basename()
		var packed := load(scene_path) as PackedScene
		_check(packed != null, "%s loads" % label)
		if packed == null:
			continue
		var before := RECIPES.get_report()
		var cold := packed.instantiate()
		holder.add_child(cold)
		var between := RECIPES.get_report()
		var warm := packed.instantiate()
		holder.add_child(warm)
		var after := RECIPES.get_report()
		_check(
			int(between["recipes"]) > int(before["recipes"])
			or int(between["hits"]) > int(before["hits"]),
			"%s builds stock through the recipe cache" % label
		)
		_check(
			int(after["hits"]) > int(between["hits"]),
			"%s second build reuses kept arrays" % label
		)
		_check(
			int(after["recipes"]) == int(between["recipes"]),
			"%s second build keeps no new recipe (%d -> %d)" % [
				label, int(between["recipes"]), int(after["recipes"])]
		)
		var meshes := {}
		var difference := _first_difference(cold, warm, ".", meshes)
		_check(difference.is_empty(), "%s warm build equals cold build: %s" % [label, difference])

		RECIPES.set_verify(true)
		var verified := packed.instantiate()
		holder.add_child(verified)
		var report := RECIPES.get_report()
		RECIPES.set_verify(false)
		_check(
			int(report["verify_checked"]) > 0,
			"%s regenerates kept recipes under verification" % label
		)
		_check(
			(report["verify_mismatches"] as PackedStringArray).is_empty(),
			"%s generators are pure functions of their recipes: %s" % [
				label, ", ".join(report["verify_mismatches"] as PackedStringArray)]
		)
		var verified_difference := _first_difference(cold, verified, ".", {})
		_check(
			verified_difference.is_empty(),
			"%s regenerated build equals cold build: %s" % [label, verified_difference]
		)
		for craft: Node in [cold, warm, verified]:
			holder.remove_child(craft)
			craft.free()
	holder.queue_free()
	if _failures.is_empty():
		print("SHIP_MESH_RECIPE_CACHE_TEST_OK: %d assertions" % _assertions)
		quit(0)
		return
	for failure in _failures:
		push_error("SHIP_MESH_RECIPE_CACHE_TEST_FAILED: %s" % failure)
	quit(1)


## A kept recipe must not alias the caller's array: builders go on appending to
## the part lists they key their joined batches on.
func _test_recipe_key_is_copied() -> void:
	RECIPES.clear()
	var parts: Array = [Vector3(1.0, 2.0, 3.0), [Vector4(0.1, 0.2, 0.3, 0.4)]]
	var recipe: Array = [&"ShipMeshRecipeCacheTest.fixture", parts]
	var payload: Array = []
	payload.resize(Mesh.ARRAY_MAX)
	payload[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	_check(RECIPES.find(recipe).is_empty(), "an unseen recipe misses")
	RECIPES.keep(recipe, payload)
	_check(RECIPES.find(recipe) == payload, "a kept recipe is found")
	(parts[1] as Array).append(Vector4.ONE)
	_check(RECIPES.find(recipe).is_empty(), "an edited recipe is a different recipe")
	(parts[1] as Array).pop_back()
	_check(RECIPES.find(recipe) == payload, "the kept key survived the caller's edit")
	_check(
		int(RECIPES.get_report()["kept_vertices"]) == 3,
		"kept vertices are counted"
	)
	var first := RECIPES.mesh(payload)
	var second := RECIPES.mesh(payload)
	_check(first != second, "every caller receives its own mesh")
	_check(
		first.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] == payload[Mesh.ARRAY_VERTEX],
		"a mesh carries the kept vertices"
	)
	RECIPES.clear()


## The first structural or drawn difference between two built craft, or "".
##
## Walks both trees in child order. `meshes` maps each mesh of `left` to the mesh
## at the same place in `right`, so sharing inside one craft must be mirrored
## exactly in the other and no mesh may be common to both.
func _first_difference(left: Node, right: Node, path: String, meshes: Dictionary) -> String:
	if left.get_class() != right.get_class():
		return "%s class %s != %s" % [path, left.get_class(), right.get_class()]
	if left.get_child_count() != right.get_child_count():
		return "%s child count %d != %d" % [path, left.get_child_count(), right.get_child_count()]
	if left is Node3D and (left as Node3D).transform != (right as Node3D).transform:
		return "%s transform" % path
	if left is MeshInstance3D:
		var difference := _mesh_difference(
			(left as MeshInstance3D).mesh, (right as MeshInstance3D).mesh, meshes
		)
		if not difference.is_empty():
			return "%s %s" % [path, difference]
	elif left is MultiMeshInstance3D:
		var left_multi := (left as MultiMeshInstance3D).multimesh
		var right_multi := (right as MultiMeshInstance3D).multimesh
		if (left_multi == null) != (right_multi == null):
			return "%s multimesh presence" % path
		if left_multi != null:
			var difference := _mesh_difference(left_multi.mesh, right_multi.mesh, meshes)
			if not difference.is_empty():
				return "%s multimesh %s" % [path, difference]
	for index in left.get_child_count():
		var child := left.get_child(index)
		var difference := _first_difference(
			child, right.get_child(index), "%s/%s" % [path, child.name], meshes
		)
		if not difference.is_empty():
			return difference
	return ""


func _mesh_difference(left: Mesh, right: Mesh, meshes: Dictionary) -> String:
	if (left == null) != (right == null):
		return "mesh presence"
	if left == null:
		return ""
	if left.get_class() != right.get_class():
		return "mesh class %s != %s" % [left.get_class(), right.get_class()]
	if not (left is ArrayMesh):
		return ""
	if left == right:
		# Imported art is one resource by design; generated stock never is.
		return "" if not left.resource_path.is_empty() \
			else "one generated mesh is shared between two craft"
	var left_id := left.get_instance_id()
	if meshes.has(left_id):
		return "" if meshes[left_id] == right.get_instance_id() \
			else "mesh sharing differs between the two craft"
	if meshes.values().has(right.get_instance_id()):
		return "mesh sharing differs between the two craft"
	meshes[left_id] = right.get_instance_id()
	if left.get_surface_count() != right.get_surface_count():
		return "surface count %d != %d" % [left.get_surface_count(), right.get_surface_count()]
	for surface in left.get_surface_count():
		if left.surface_get_arrays(surface) != right.surface_get_arrays(surface):
			return "surface %d arrays" % surface
		var left_material := left.surface_get_material(surface) as BaseMaterial3D
		var right_material := right.surface_get_material(surface) as BaseMaterial3D
		if (left_material == null) != (right_material == null):
			return "surface %d material presence" % surface
		if left_material != null and left_material.albedo_color != right_material.albedo_color:
			return "surface %d material" % surface
	return ""
