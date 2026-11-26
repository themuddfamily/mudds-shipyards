class_name ShipMeshRecipes
extends RefCounted

## Finished vertex arrays for procedural ship stock, kept per **exact recipe** for
## the life of the process.
##
## Every craft generates its hull, armour and cockpit stock in GDScript, one
## vertex at a time. Main builds nine opponents from six hull recipes and eleven
## `HeroShip` craft from one common cockpit rig, so most of that arithmetic
## produced arrays the process had already produced once.
##
## Only the *arrays* are shared, exactly as `ShipChamferedStock` already shares
## its chamfered boxes. Every caller still receives its own `ArrayMesh`, committed
## through the same `add_surface_from_arrays` call `SurfaceTool.commit()` makes,
## so resource identity, per-surface material binding, mesh censuses and the
## fitout consolidation's shared-stock arithmetic are all unchanged; a second
## craft of one type simply skips the per-vertex loops.
##
## A recipe is an `Array` whose first element names the generator and whose
## remaining elements are **every** input that reaches a vertex: sizes, section
## lists, segment counts, flags. Materials are never part of a recipe, because a
## material is bound to the finished surface and does not move a vertex. A
## generator may only be keyed here when it is a pure function of its recipe;
## `set_verify(true)` makes every lookup miss and compares each rebuilt payload
## against the kept one, which is how `tests/ship_mesh_recipe_cache_test.gd`
## proves that for the whole fleet.

## Upper bound on kept vertices (about 48 bytes each, so roughly 29 MiB).
## Main's whole fleet keeps 285 recipes and 238,884 vertices, about 11 MiB.
## Overflow clears the cache, which only costs a rebuild.
const VERTEX_LIMIT := 600_000

static var _payloads: Dictionary = {}
static var _kept_vertices := 0
static var _verify := false
static var _verify_checked := 0
static var _verify_mismatches: PackedStringArray = PackedStringArray()
static var _hits := 0
static var _misses := 0


## The payload kept for `recipe`, or an empty array when it must be built.
static func find(recipe: Array) -> Array:
	if not _verify:
		var kept: Variant = _payloads.get(recipe)
		if kept != null:
			_hits += 1
			return kept
	_misses += 1
	return []


## Keeps `payload` for `recipe` and returns it. `payload` is one surface's arrays
## or a list of them; it is shared between callers and must never be mutated.
static func keep(recipe: Array, payload: Array) -> Array:
	if _verify:
		if _payloads.has(recipe):
			_verify_checked += 1
			if _payloads[recipe] != payload:
				_verify_mismatches.append(str(recipe[0]))
		return payload
	var vertices := _vertex_count(payload)
	if _kept_vertices + vertices > VERTEX_LIMIT:
		_payloads.clear()
		_kept_vertices = 0
	# The key is copied: a caller's recipe may alias an array it goes on editing.
	_payloads[recipe.duplicate(true)] = payload
	_kept_vertices += vertices
	return payload


## A new single-surface triangle mesh over shared `arrays`, with `material` bound
## to the surface when given. Identical to `SurfaceTool.commit()` on the tool that
## produced `arrays` through `commit_to_arrays()`.
static func mesh(arrays: Array, material: Material = null) -> ArrayMesh:
	var built := ArrayMesh.new()
	built.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if material != null:
		built.surface_set_material(0, material)
	return built


## Appends one triangle surface over shared `arrays` to `target`, as
## `SurfaceTool.commit(target)` does.
static func add_surface(target: ArrayMesh, arrays: Array, material: Material = null) -> void:
	var surface := target.get_surface_count()
	target.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if material != null:
		target.surface_set_material(surface, material)


## Verification mode: every `find` misses, and every `keep` whose recipe is
## already held compares the rebuilt payload with the kept one.
static func set_verify(enabled: bool) -> void:
	_verify = enabled
	_verify_checked = 0
	_verify_mismatches = PackedStringArray()


static func get_report() -> Dictionary:
	return {
		"recipes": _payloads.size(),
		"kept_vertices": _kept_vertices,
		"hits": _hits,
		"misses": _misses,
		"verify_checked": _verify_checked,
		"verify_mismatches": _verify_mismatches.duplicate(),
	}


static func clear() -> void:
	_payloads.clear()
	_kept_vertices = 0
	_hits = 0
	_misses = 0


static func _vertex_count(payload: Array) -> int:
	if payload.size() == Mesh.ARRAY_MAX and payload[Mesh.ARRAY_VERTEX] is PackedVector3Array:
		return (payload[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var total := 0
	for entry in payload:
		if entry is Array:
			total += _vertex_count(entry)
	return total
