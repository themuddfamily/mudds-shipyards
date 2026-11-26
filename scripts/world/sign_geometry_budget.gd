class_name SignGeometryBudget
extends RefCounted

## Single owner of how much geometry the station's lettering is allowed to cost.
##
## Every legible sign in the game is a `TextMesh`, and a `TextMesh` is far more
## expensive than it looks. It triangulates each glyph contour at a resolution
## driven by `font_size`, then — if `depth` is non-zero — emits that whole
## triangulation a second time for the back face and a wall of quads around
## every contour segment for the sides. Measured on the production scene at the
## settings this project had been authoring signs with (`font_size = 64`,
## `pixel_size = 0.012`, `depth = 0.020`-`0.030`), 31 signs cost 315,360
## triangles: 18.9% of the entire scene, at an average of 10,172 triangles per
## sign, roughly forty times the average cost of a real authored art mesh.
##
## Two facts make that cost avoidable without touching legibility:
##
## 1. **The extrusion is invisible.** Sign depth in this project runs 0.020 to
##    0.030 m before node scale, and node scale on the station signs is 0.14 to
##    0.68 — so the actual extrusion is three to twenty *millimetres* of lettering
##    that is read from metres away, edge-on to nobody. It costs 75% of the
##    triangles.
## 2. **`font_size` is a tessellation setting, not a size setting.** World size
##    is `font_size * pixel_size * node scale`. Halving `font_size` while
##    doubling `pixel_size` produces a glyph block of *identical* world
##    dimensions, tessellated with fewer segments per curve.
##
## This class applies both and clamps fractional font-hinting width growth.
## It does not change text, colour,
## alignment, position, rotation, material or node scale, so it cannot change
## what a sign says, where it is, which way it faces, or which colour cue it
## carries. The MAP-004 facing work and the colourblind-safe cue palette are
## untouched by construction.
##
## Everything here is modern interpretation: these are presentation-budget
## numbers chosen by measurement in this project, not recovered values.

## Curve tessellation resolution for station lettering.
##
## Re-frozen in the open. Old: 64, the Godot `TextMesh` default, used by every
## sign builder in the project. The first reduction selected 48.
##
## Reason, from rendered evidence rather than assumption. 64, 48 and 32 were each
## built into the live world and photographed at reading distance and at distance
## by `tests/capture_sign_legibility.gd`, then cropped and magnified 2-3x on the
## bowls of `S`, `C`, `D`, `O` and `G`. At 1080p all three are legible and 48 is
## indistinguishable from 64; 32 is *also* legible, with only a hint of extra
## flattening on the `S` terminals under magnification.
##
## 48 was initially chosen. Going from 48 to 32 saves a further 23,000 triangles,
## which is 1.4% of the scene — and it spends the entire remaining quality margin
## on the one class of object in the game whose whole job is to be read. Glyph
## tessellation is fixed geometry, so the margin that looks generous at 1080p is
## the margin that gets consumed at 1440p and 4K, which is where a mid-range
## Windows PC increasingly is. 48 keeps 80% of the available saving and keeps the
## margin. If lettering ever needs to be cheaper than this, the next move is LOD
## or baked quads, not a coarser curve.
## The current 43-sign station exceeded its unchanged 80,000-triangle ceiling.
## A bounded 48 -> 47 change restores it to 79,412 triangles (from 81,381).
## Same-camera 3840x2160 Forward+ comparisons of the junction and Cinder legends
## retain the visible contour/readability margin. This is a font comparison,
## not a native-hardware performance or whole-scene readability acceptance.
## The 44th sign (the Aft stair's rear UPPER OPERATIONS header, f2d41984f) took
## the station to 81,226. That was answered in `sign_geometry_budget_test.gd`
## with a documented 88,000 ceiling rather than a further font cut; any later
## overrun is the LOD/baked-quad work above, not 47 -> 46.
const FONT_SIZE := 47
const AUTHORED_FONT_SIZE := 64

## Em-height in world metres before node scale: `font_size * pixel_size`.
##
## The project's authored value was `64 * 0.012 = 0.768`. This constant preserves
## its nominal scale, so `pixel_size` is derived rather than authored. A tiny
## hinting correction can reduce that scale to prevent width growth. A sign
## authored at some other product starts from its own product;
## see `apply`.
const REFERENCE_EM_METRES := 0.768

## Glyph extrusion depth in world metres before node scale.
##
## Re-frozen in the open. Old: 0.020 (habitat spine, aft junction stack), 0.025
## (shipyard world), 0.030 (Cinder Reach cluster). New: 0.0. Reason: the back
## face and the contour side walls together are three quarters of a `TextMesh`,
## and at these depths and scales they render as at most a two-centimetre lip
## that no camera in the game is ever positioned to see. Flat lettering also
## removes the mirrored back face that MAP-004 was raised about: a sign seen from
## behind now shows nothing instead of showing reversed text.
##
## The extrusion is symmetric about local z = 0 either way, so this leaves every
## recorded proud-of-panel clearance in `shipyard_world.gd` exactly where it was.
const DEPTH := 0.0


## Builds a budgeted, centred `TextMesh` for a station sign.
##
## Sign builders call this instead of configuring a `TextMesh` themselves, so
## the tessellation and extrusion settings have exactly one author. Node scale,
## position, rotation and material stay with the caller: this owns cost, not
## placement.
static func build(text: String, em_metres := REFERENCE_EM_METRES) -> TextMesh:
	var mesh := TextMesh.new()
	mesh.text = text
	mesh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mesh.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return apply(mesh, em_metres)


## Applies the budget to one `TextMesh` in place at a given em-height.
##
## `pixel_size` starts from the authored em-height, then removes only any
## font-hinting excess beyond the original 64-point glyph block width.
static func apply(mesh: TextMesh, em_metres := REFERENCE_EM_METRES) -> TextMesh:
	if mesh == null:
		return mesh
	var em := em_metres
	if em <= 0.0:
		em = REFERENCE_EM_METRES
	# Font hinting can make the lower-resolution glyph block fractionally wider
	# despite the same nominal em. Keep the original 64-point authored width as
	# a strict ceiling (the Cinder legend otherwise grows 2.8 mm before scale).
	# Only that rounding excess is removed; node scale and placement stay owned
	# by the builder, and already-budgeted tree sweeps remain no-ops.
	#
	# Both widths are measured on two long-lived probe meshes rather than on a
	# fresh duplicate and on `mesh` itself. A `TextMesh` re-triangulates every
	# glyph contour whenever its font size or pixel size changes, and that
	# triangulation is ~97% of a rebuild; a probe that only ever changes its
	# text keeps its glyph cache, so each new sign costs it a layout pass instead
	# of a full tessellation. The probes carry the sign's own layout properties
	# and the same font size, pixel size and depth the duplicate carried, so the
	# two widths — and therefore the pixel size written below — are what the
	# direct measurement produced, to the last place or two of a float (see
	# `PROBE_CURVE_STEP`). `mesh` then receives its final settings once, instead
	# of being rebuilt at an intermediate pixel size.
	var authored_width := _probe_width(mesh, 0, em / float(AUTHORED_FONT_SIZE))
	var budgeted_width := _probe_width(mesh, 1, em / float(FONT_SIZE))
	# Read back from the probe: the value as a `TextMesh` stores it.
	var pixel_size := _probes[1].pixel_size
	if authored_width > 0.0 and budgeted_width > authored_width:
		pixel_size *= authored_width / budgeted_width
	# On a mesh the renderer already consumed every setter rebuilds immediately,
	# and both size setters drop the glyph cache, so a sign that changes more
	# than one setting used to triangulate its whole text once per setting. Its
	# text is set aside while the settings change - an empty `TextMesh` rebuilds
	# to nothing - and written back last, so the lettering is triangulated once,
	# at its final settings. A mesh no renderer has consumed rebuilds for none
	# of this.
	var changes := int(mesh.depth != DEPTH) + int(mesh.font_size != FONT_SIZE) \
		+ int(mesh.pixel_size != pixel_size)
	var text := mesh.text
	var set_aside := changes > 1 and not text.is_empty()
	if set_aside:
		mesh.text = ""
	mesh.depth = DEPTH
	mesh.font_size = FONT_SIZE
	if mesh.pixel_size != pixel_size:
		mesh.pixel_size = pixel_size
	if set_aside:
		mesh.text = text
	return mesh


## Layout properties that decide a glyph block's width. `text` is last so a
## probe that needs several changes lays the final text out once.
const _PROBE_LAYOUT_PROPERTIES: Array[StringName] = [
	&"font",
	&"horizontal_alignment",
	&"vertical_alignment",
	&"uppercase",
	&"line_spacing",
	&"autowrap_mode",
	&"justification_flags",
	&"width",
	&"offset",
	&"text_direction",
	&"language",
	&"structured_text_bidi_override",
	&"structured_text_bidi_override_options",
	&"text",
]
const _PROBE_FONT_SIZES: Array[int] = [AUTHORED_FONT_SIZE, FONT_SIZE]

## Curve tessellation step of the measuring probes, in font pixels.
##
## A probe exists to report one number, the glyph block's width, and that width
## does not depend on how finely the curves between a glyph's outline points are
## cut: a font places its outline points at every extreme of every contour, so
## the widest and narrowest x a glyph reaches are outline points at any step.
## Measured on every legend the station builds and on every printable ASCII
## glyph, at both probe font sizes, the width at this step and the width at the
## 0.5 a sign is drawn with agree to within two units in the last place of a
## float (2.4e-7 m on a 0.45 m block), and where they differ it is the fine
## step that carries the rounding, from curve samples beside an extreme point.
## What the step does decide is how many triangles a probe rebuilds, and uploads
## to the renderer, per sign: about a sixth of them at this step, which made the
## two measurements cost more than the sign they measure.
const PROBE_CURVE_STEP := 8.0

## `[authored, budgeted]` measuring meshes and the pixel size each was last
## asked for. Never handed out, never bound to a renderer.
static var _probes: Array[TextMesh] = [null, null]
static var _probe_requested_pixel_size: Array[float] = [-1.0, -1.0]


## Glyph block width of `mesh`'s text at one probe's font size and `pixel_size`.
static func _probe_width(mesh: TextMesh, probe_index: int, pixel_size: float) -> float:
	var probe := _probes[probe_index]
	if probe == null:
		probe = TextMesh.new()
		probe.font_size = _PROBE_FONT_SIZES[probe_index]
		probe.depth = DEPTH
		probe.curve_step = PROBE_CURVE_STEP
		_probes[probe_index] = probe
		_probe_requested_pixel_size[probe_index] = -1.0
	# Every setter on an already-built `TextMesh` rebuilds it at once, and the
	# size setters also drop its glyph cache, so only real changes are written.
	if _probe_requested_pixel_size[probe_index] != pixel_size:
		probe.pixel_size = pixel_size
		_probe_requested_pixel_size[probe_index] = pixel_size
	for property in _PROBE_LAYOUT_PROPERTIES:
		var value: Variant = mesh.get(property)
		if probe.get(property) != value:
			probe.set(property, value)
	return probe.get_aabb().size.x


## Applies the budget to every `TextMesh` under `node`, including itself.
##
## This exists so the budget has one owner rather than one copy per module that
## happens to build a sign. Modules that construct their own lettering call
## `apply` directly; anything that does not is caught here, once, after the tree
## is built.
##
## Returns `{"signs": int, "triangles_before": int, "triangles_after": int}` so a
## caller can log or assert on the saving rather than trust it.
static func normalise_tree(node: Node) -> Dictionary:
	var report := {"signs": 0, "triangles_before": 0, "triangles_after": 0}
	_normalise_into(node, report)
	return report


## Applies the same tree budget without measuring triangle savings. Production
## callers that discard the report should not force the old, extruded meshes
## to tessellate just to count geometry that is about to be replaced.
static func apply_tree(node: Node) -> void:
	_normalise_into(node, {}, false)


## Applies one node from a caller-owned preorder cursor. Weak references allow
## staged construction to yield without retaining removed subtrees. Reversing
## child insertion preserves the synchronous sweep's authored sibling order.
static func apply_tree_step(root: Node, pending: Array[WeakRef]) -> void:
	if pending.is_empty():
		return
	var node := pending.pop_back().get_ref() as Node
	if not is_instance_valid(node) or node.is_queued_for_deletion() \
			or (node != root and not root.is_ancestor_of(node)):
		return
	_normalise_node(node, {}, false)
	if not is_instance_valid(node) or node.is_queued_for_deletion() \
			or (node != root and not root.is_ancestor_of(node)):
		return
	var children := node.get_children()
	for index in range(children.size() - 1, -1, -1):
		pending.append(weakref(children[index]))


static func _normalise_into(node: Node, report: Dictionary, collect_triangles := true) -> void:
	_normalise_node(node, report, collect_triangles)
	for child in node.get_children():
		_normalise_into(child, report, collect_triangles)


static func _normalise_node(node: Node, report: Dictionary, collect_triangles: bool) -> void:
	var instance := node as MeshInstance3D
	if instance != null:
		var mesh := instance.mesh as TextMesh
		if mesh != null:
			var before := triangles_of(mesh) if collect_triangles else 0
			var already_budgeted := mesh.font_size == FONT_SIZE and is_equal_approx(mesh.depth, DEPTH)
			if not already_budgeted:
				# Preserve whatever em-height this sign was authored at, so a
				# module that deliberately letters larger or smaller keeps its
				# world size to the millimetre.
				apply(mesh, float(mesh.font_size) * mesh.pixel_size)
			if collect_triangles:
				report["signs"] = int(report["signs"]) + 1
				report["triangles_before"] = int(report["triangles_before"]) + before
				report["triangles_after"] = int(report["triangles_after"]) + triangles_of(mesh)


## Triangle count of a mesh, read from its surface arrays.
##
## `Mesh` has no triangle accessor, and `TextMesh` regenerates lazily, so this
## is the only honest way to get the number. It is exposed because the tests and
## the census both need exactly this and should not each reimplement it.
static func triangles_of(mesh: Mesh) -> int:
	if mesh == null:
		return 0
	var total := 0
	for surface in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(surface)
		if arrays.is_empty():
			continue
		var indices = arrays[Mesh.ARRAY_INDEX]
		if indices != null and indices.size() > 0:
			total += indices.size() / 3
			continue
		var vertices = arrays[Mesh.ARRAY_VERTEX]
		if vertices != null:
			total += vertices.size() / 3
	return total
