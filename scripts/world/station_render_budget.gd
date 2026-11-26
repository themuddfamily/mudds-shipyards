class_name StationRenderBudget
extends Node3D

## Single owner of how much shadow and light workload the finished station
## submits per frame. It runs after every module, sign and dressing pass has
## built its geometry, and it changes no mesh, material, transform or light
## recipe. It only removes work whose result cannot reach the screen.
##
## Measured on the production scene (Forward+, 1280x720, tree paused so that
## only the sun's four cascades are counted), the shadow passes submitted
## 2,300-4,000 draw calls per frame from the places a player stands, against
## 750-2,300 for everything the camera actually shows. A cascade has no
## occlusion and no level of detail, so every static bracket, chair and console
## is submitted again in each cascade it touches.
##
## **Shadow chunks.** Static opaque shadow casters are merged, per 12 m cell,
## into one position-only `SHADOWS_ONLY` render instance per culling mode. The
## merged triangles are the sources' own triangles at the sources' own
## positions, so every shadow map receives the same depth; only the number of
## draws changes. Each source keeps its `cast_shadow` property and simply stops
## casting at the RenderingServer, which is what lets a chunk be dissolved and
## the source cast for itself again: in the same frame when it hides or is
## freed, and within one pass of the rotating watch when it moves. Movers, doors, vehicles, activities, skinned meshes, lettering and
## anything that is not plainly opaque are never merged. A source whose mesh
## resource is rewritten in place, or whose material turns transparent, keeps
## its merged shadow until it next moves or hides: do that to a station piece
## and it belongs under one of `MOVER_SCRIPT_MARKERS`.
##
## **Never-lit volumes.** `NEVER_LIT_VOLUMES` lists boxes, in station space,
## inside which no shadow-casting light can see anything: sealed rooms under a
## roof, cabinet interiors, under-deck voids. A caster wholly inside one is
## left out of every chunk. The list was derived by rendering the station from
## the sun (2.3 cm per texel) and from each shadowed work mast with every static
## opaque caster drawn in its own colour, doors and movers removed: a caster
## that owns no texel in any of those views is behind something nearer the
## light along every ray, so removing it leaves each shadow map unchanged. A
## box is listed only when no visible, moving or unclassified caster fits
## wholly inside it. Re-derive the list after cutting a new opening into a
## sealed room, re-aiming the key light or moving a work mast.
##
## **Light distance fades** release an omni or spot from the cluster once its
## whole pool is a few pixels wide; see [method apply_light_distance_fades].
##
## With no display there is nothing to budget: headless runs leave shadow
## casting exactly as authored unless a test calls `run_to_completion(true)`.

## A light starts to fade once its pool, `2 * reach` wide, is about 8 pixels at
## 1080p with the authored 72 degree vertical field of view, and is released
## 30% further out. At 24 pixels the fade was visible in a 600 m capture as a
## few dozen changed pixels; at 8 it removes a pool smaller than the lamp's own
## bloom, and the emissive lamp itself is never touched.
const LIGHT_FADE_BEGIN_PER_METRE := 186.0
const LIGHT_FADE_LENGTH_PER_METRE := 56.0

## Footprint classes. A caster joins the smallest cell it fits in, so one long
## pipe cannot stretch a cell of small dressing across every cascade.
const CELL_METRES: Array[float] = [12.0, 48.0, 192.0]
const SETTLE_FRAMES := 45
const REBUILD_DELAY_FRAMES := 30
const FRAME_BUDGET_USEC := 1500
const WATCH_SOURCES_PER_FRAME := 32

## Subtrees whose geometry moves, opens or is replaced at runtime.
const MOVER_SCRIPT_MARKERS: Array[String] = [
	"station_door", "station_service_agent", "station_operations_activity",
	"titan_cargo_panel", "/ships/", "/vehicles/", "/activities/", "/combat/", "/effects/",
]

## `[min_x, min_y, min_z, max_x, max_y, max_z]` in station space.
const NEVER_LIT_VOLUMES: Array[Array] = [
	# AftJunctionStack: under-deck service void, operations room.
	[-6.89, -2.03, 53.08, 6.89, 1.38, 56.91],
	[-3.31, 4.18, 61.19, -1.79, 6.17, 61.80],
	[-1.35, -0.03, 57.26, 11.30, 4.62, 59.18],
	[0.00, -0.02, 59.30, 11.30, 4.54, 65.54],
	[10.84, 3.77, 57.53, 11.28, 4.61, 63.57],
	[-6.19, 2.34, 50.97, -4.61, 2.50, 51.01],
	# CentralBerthServiceLine and LandingPad: closed service cabinets.
	[-11.29, 0.06, -2.16, -9.40, 1.25, -0.18],
	[-11.14, 0.06, 3.09, -9.93, 1.96, 4.20],
	[-11.93, 0.06, -3.27, -8.43, 0.21, 4.46],
	# ExposedDockLattice and FleetDockComb: enclosed truss cores.
	[-6.02, 11.33, 21.82, 6.02, 12.67, 22.03],
	[12.48, 3.28, 47.88, 59.52, 3.68, 69.56],
	# HabitatSpine: garden branch, corridor, common room, service layer.
	[63.57, -0.02, 0.22, 67.85, 2.38, 4.55],
	[68.56, 1.10, 0.46, 69.84, 1.30, 1.74],
	[70.55, -0.02, 0.44, 72.59, 2.38, 3.61],
	[66.03, 0.86, 5.20, 77.51, 4.83, 8.24],
	[51.78, -0.02, 9.36, 66.89, 4.52, 13.10],
	[49.86, -0.02, 14.81, 66.89, 4.52, 21.64],
	[67.14, 1.30, 9.07, 67.37, 4.02, 21.37],
	[68.18, -0.02, 8.48, 73.51, 4.64, 22.52],
	[73.88, -0.02, 9.87, 77.57, 2.09, 19.13],
	[74.60, 4.01, 8.48, 77.30, 4.34, 22.52],
	# JovianFreightBerth control room.
	[-36.56, 0.36, 53.28, -30.95, 4.74, 61.80],
	# ModernFleetRegistry kiosk interiors.
	[-45.97, 2.68, 22.80, -40.04, 5.72, 25.33],
	[-39.69, 0.03, 26.53, -37.30, 3.42, 28.67],
	[-48.32, 1.63, 30.34, -40.18, 4.17, 30.57],
	# UpperOperations dock operations pod.
	[38.58, 0.38, 26.83, 46.69, 1.77, 30.30],
	[38.68, 2.10, 22.66, 46.45, 5.54, 30.60],
	# VipReceptionSuite fitout.
	[-11.97, 4.18, 77.38, -10.22, 5.22, 81.82],
	[-7.85, 3.73, 70.58, -2.56, 7.76, 80.40],
	[-2.52, 4.18, 77.32, -1.44, 5.29, 79.71],
]

enum Phase { IDLE, COLLECT, SETTLE, BUILD, WATCH }

const _CHUNK_PENDING := 0
const _CHUNK_BUILT := 1
const _SOURCE_NEVER_LIT := -1
const _SOURCE_RELEASED := -2

var _phase := Phase.IDLE
var _frame := 0
var _settle_until := 0
var _walk_stack: Array[Node] = []
var _never_lit: Array[AABB] = []
var _shadow_materials: Array[StandardMaterial3D] = []

var _source_ids := PackedInt64Array()
var _source_meshes := PackedInt64Array()
var _source_transforms: Array[Transform3D] = []
var _source_chunks := PackedInt32Array()
var _watch_cursor := 0

var _chunk_lookup := {}
var _chunk_sources: Array[PackedInt32Array] = []
var _chunk_instances: Array[Array] = []
var _chunk_meshes: Array[Array] = []
var _chunk_state := PackedByteArray()
var _chunk_due := PackedInt32Array()
var _build_cursor := 0
var _dirty_chunks := PackedInt32Array()
var _soup_cache := {}

var _never_lit_sources := 0
var _merged_sources := 0
var _merged_triangles := 0
var _released_sources := 0


## Releases station omni and spot lights from the cluster where their whole lit
## pool is a few pixels wide. Authored fades and vehicle-mounted lights are left
## alone, and a shadowed light keeps its shadow for as long as it is lit.
static func apply_light_distance_fades(world: Node3D) -> int:
	var changed := 0
	for candidate in world.find_children("*", "Light3D", true, false):
		var light := candidate as Light3D
		if light is DirectionalLight3D or light.distance_fade_enabled or _rides_a_body(light, world):
			continue
		var reach := 0.0
		if light is OmniLight3D:
			reach = (light as OmniLight3D).omni_range
		elif light is SpotLight3D:
			var spot := light as SpotLight3D
			reach = spot.spot_range * minf(1.0, tan(deg_to_rad(spot.spot_angle)))
		if reach <= 0.0:
			continue
		light.distance_fade_begin = reach * LIGHT_FADE_BEGIN_PER_METRE
		light.distance_fade_length = reach * LIGHT_FADE_LENGTH_PER_METRE
		light.distance_fade_shadow = light.distance_fade_begin + light.distance_fade_length
		light.distance_fade_enabled = true
		changed += 1
	return changed


static func _rides_a_body(node: Node, world: Node) -> bool:
	var ancestor := node.get_parent()
	while ancestor != null and ancestor != world:
		if ancestor is CharacterBody3D or ancestor is RigidBody3D or ancestor is AnimatableBody3D:
			return true
		ancestor = ancestor.get_parent()
	return false


func _init() -> void:
	name = "StationRenderBudget"
	set_process(false)
	for volume: Array in NEVER_LIT_VOLUMES:
		var from := Vector3(volume[0], volume[1], volume[2])
		_never_lit.append(AABB(from, Vector3(volume[3], volume[4], volume[5]) - from))


## Starts the incremental shadow pass over this node's parent, the station.
func begin(force: bool = false) -> void:
	if _phase != Phase.IDLE or not is_inside_tree() or get_parent() is not Node3D:
		return
	if DisplayServer.get_name() == "headless" and not force:
		return
	_walk_stack = [get_parent()]
	_phase = Phase.COLLECT
	set_notify_transform(true)
	set_process(true)


## Finishes collection and every pending chunk in one call. Tests use this;
## production lets `_process` spread the same work across frames.
func run_to_completion(force: bool = false) -> void:
	begin(force)
	if _phase == Phase.IDLE:
		return
	while _phase == Phase.COLLECT:
		_collect_step(-1)
	_phase = Phase.BUILD
	while _phase == Phase.BUILD:
		_build_step(-1)


func get_report() -> Dictionary:
	var instances := 0
	for chunk_instances: Array in _chunk_instances:
		instances += chunk_instances.size()
	return {
		"phase": Phase.keys()[_phase],
		"shadow_chunks": _chunk_instances.size(),
		"shadow_chunk_instances": instances,
		"merged_sources": _merged_sources,
		"merged_triangles": _merged_triangles,
		"never_lit_sources": _never_lit_sources,
		"released_sources": _released_sources,
	}


func _process(_delta: float) -> void:
	_frame += 1
	match _phase:
		Phase.COLLECT:
			_collect_step(FRAME_BUDGET_USEC)
			if _phase == Phase.SETTLE:
				_settle_until = _frame + SETTLE_FRAMES
		Phase.SETTLE:
			if _frame >= _settle_until:
				_phase = Phase.BUILD
		Phase.BUILD:
			_build_step(FRAME_BUDGET_USEC)
		Phase.WATCH:
			if is_visible_in_tree():
				_watch_step()
				_rebuild_due_chunk()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_TRANSFORM_CHANGED:
			var station := global_transform
			for instances: Array in _chunk_instances:
				for instance: RID in instances:
					RenderingServer.instance_set_transform(instance, station)
		NOTIFICATION_VISIBILITY_CHANGED:
			var shown := is_inside_tree() and is_visible_in_tree()
			for instances: Array in _chunk_instances:
				for instance: RID in instances:
					RenderingServer.instance_set_visible(instance, shown)
		NOTIFICATION_ENTER_WORLD:
			var scenario := get_world_3d().scenario
			for instances: Array in _chunk_instances:
				for instance: RID in instances:
					RenderingServer.instance_set_scenario(instance, scenario)
		NOTIFICATION_EXIT_WORLD:
			for instances: Array in _chunk_instances:
				for instance: RID in instances:
					RenderingServer.instance_set_scenario(instance, RID())
		NOTIFICATION_PREDELETE:
			for chunk in _chunk_instances.size():
				_free_chunk_instances(chunk)
			for index in _source_ids.size():
				_restore_source_casting(index)


# --- collection -------------------------------------------------------------

func _collect_step(budget_usec: int) -> void:
	var started := Time.get_ticks_usec()
	var station_inverse := global_transform.affine_inverse()
	var visited := 0
	while not _walk_stack.is_empty():
		var node: Node = _walk_stack.pop_back()
		if not is_instance_valid(node) or node == self or _is_mover_root(node):
			continue
		if node is MeshInstance3D:
			_consider_source(node as MeshInstance3D, station_inverse)
		for child in node.get_children():
			_walk_stack.append(child)
		visited += 1
		if budget_usec >= 0 and visited % 16 == 0 and Time.get_ticks_usec() - started >= budget_usec:
			return
	_phase = Phase.SETTLE


func _is_mover_root(node: Node) -> bool:
	if node is CharacterBody3D or node is RigidBody3D or node is AnimatableBody3D:
		return true
	var script := node.get_script() as Script
	if script == null:
		return false
	var path := script.resource_path
	for marker in MOVER_SCRIPT_MARKERS:
		if path.contains(marker):
			return true
	return false


func _consider_source(source: MeshInstance3D, station_inverse: Transform3D) -> void:
	# A renderer with a visibility range is one half of a near/far pair.
	if not source.is_visible_in_tree() or source.visibility_range_end > 0.0 \
			or source.visibility_range_begin > 0.0 or source.visibility_parent != NodePath():
		return
	var local := station_inverse * source.global_transform
	if _shadow_surfaces(source, local).is_empty():
		return
	var bounds := local * source.get_aabb()
	var index := _source_ids.size()
	_source_ids.append(source.get_instance_id())
	_source_meshes.append(source.mesh.get_instance_id())
	_source_transforms.append(local)
	# Hiding and freeing are announced, so they are answered in the same frame;
	# only a silent transform change waits for the rotating watch.
	source.visibility_changed.connect(_on_source_changed.bind(index))
	source.tree_exiting.connect(_on_source_changed.bind(index))
	for volume in _never_lit:
		if volume.encloses(bounds):
			_source_chunks.append(_SOURCE_NEVER_LIT)
			_never_lit_sources += 1
			RenderingServer.instance_geometry_set_cast_shadows_setting(
				source.get_instance(), RenderingServer.SHADOW_CASTING_SETTING_OFF)
			return
	var footprint := maxf(bounds.size.x, bounds.size.z)
	var level := 0
	while level < CELL_METRES.size() - 1 and footprint > CELL_METRES[level]:
		level += 1
	var centre := bounds.get_center()
	var key := Vector3i(floori(centre.x / CELL_METRES[level]), floori(centre.z / CELL_METRES[level]), level)
	var chunk: int = _chunk_lookup.get(key, -1)
	if chunk < 0:
		chunk = _chunk_sources.size()
		_chunk_lookup[key] = chunk
		_chunk_sources.append(PackedInt32Array())
		_chunk_instances.append([])
		_chunk_meshes.append([])
		_chunk_state.append(_CHUNK_PENDING)
		_chunk_due.append(0)
	_chunk_sources[chunk].append(index)
	_source_chunks.append(chunk)


## Returns `[surface, cull_mode, ...]` for the surfaces that provably draw the
## same depth through a plain opaque material, or nothing when the renderer
## must keep casting for itself.
func _shadow_surfaces(source: MeshInstance3D, local: Transform3D) -> PackedInt32Array:
	var surfaces := PackedInt32Array()
	var mesh := source.mesh
	# A SHADOWS_ONLY renderer is already one merged draw, and switching its
	# casting off at the server would make it visible.
	if mesh == null or source.skin != null or source.layers == 0 or not is_zero_approx(source.transparency) \
			or source.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
			or source.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY \
			or local.basis.determinant() <= 0.0 or source.get_blend_shape_count() != 0:
		return surfaces
	# Lettering is re-set in place by live boards, so text keeps its own shadow.
	var array_mesh := mesh as ArrayMesh
	if array_mesh == null and (mesh is not PrimitiveMesh or mesh is TextMesh):
		return surfaces
	var double_sided := source.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	for surface in mesh.get_surface_count():
		if array_mesh != null and array_mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
			return PackedInt32Array()
		var material := source.get_active_material(surface)
		var cull := BaseMaterial3D.CULL_BACK
		if material != null:
			var base := material as BaseMaterial3D
			if base == null or base.grow or base.fixed_size or base.no_depth_test \
					or base.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED \
					or base.depth_draw_mode == BaseMaterial3D.DEPTH_DRAW_DISABLED:
				return PackedInt32Array()
			if base.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
				continue  # Blended surfaces are not drawn into shadow maps.
			if base.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				return PackedInt32Array()
			cull = base.cull_mode
		surfaces.append(surface)
		surfaces.append(BaseMaterial3D.CULL_DISABLED if double_sided else cull)
	return surfaces


# --- chunk construction -------------------------------------------------------

func _build_step(budget_usec: int) -> void:
	var started := Time.get_ticks_usec()
	while _build_cursor < _chunk_sources.size():
		_build_chunk(_build_cursor)
		_build_cursor += 1
		if budget_usec >= 0 and Time.get_ticks_usec() - started >= budget_usec:
			return
	_soup_cache.clear()
	_phase = Phase.WATCH


func _rebuild_due_chunk() -> void:
	if _dirty_chunks.is_empty() or _frame < _chunk_due[_dirty_chunks[0]]:
		return
	var chunk := _dirty_chunks[0]
	_dirty_chunks.remove_at(0)
	_build_chunk(chunk)
	_soup_cache.clear()


## Whether `index` is still exactly the renderer that was collected.
func _source_is_unchanged(index: int, station_inverse: Transform3D) -> bool:
	var source := instance_from_id(_source_ids[index]) as MeshInstance3D
	return source != null and source.is_inside_tree() and source.is_visible_in_tree() \
		and source.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
		and source.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY \
		and source.mesh != null and source.mesh.get_instance_id() == _source_meshes[index] \
		and (station_inverse * source.global_transform).is_equal_approx(_source_transforms[index])


func _build_chunk(chunk: int) -> void:
	var station_inverse := global_transform.affine_inverse()
	var soups: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var kept := PackedInt32Array()
	for index in _chunk_sources[chunk]:
		if _source_chunks[index] != chunk:
			continue
		var surfaces := PackedInt32Array()
		if _source_is_unchanged(index, station_inverse):
			surfaces = _shadow_surfaces(
				instance_from_id(_source_ids[index]) as MeshInstance3D, _source_transforms[index])
		if surfaces.is_empty():
			_release_source(index)
			continue
		var mesh := (instance_from_id(_source_ids[index]) as MeshInstance3D).mesh
		for pair in range(0, surfaces.size(), 2):
			soups[surfaces[pair + 1]].append_array(
				_source_transforms[index] * _triangle_soup(mesh, surfaces[pair]))
		kept.append(index)
	_chunk_sources[chunk] = kept
	_chunk_state[chunk] = _CHUNK_BUILT
	var scenario := get_world_3d().scenario if is_inside_tree() else RID()
	var shown := is_inside_tree() and is_visible_in_tree()
	for cull in soups.size():
		if soups[cull].is_empty():
			continue
		# Weld the soup by position: a shadow pass reads nothing else.
		var welder := SurfaceTool.new()
		var positions := []
		positions.resize(Mesh.ARRAY_MAX)
		positions[Mesh.ARRAY_VERTEX] = soups[cull]
		welder.create_from_arrays(positions)
		welder.index()
		var welded := welder.commit_to_arrays()
		positions[Mesh.ARRAY_VERTEX] = welded[Mesh.ARRAY_VERTEX]
		positions[Mesh.ARRAY_INDEX] = welded[Mesh.ARRAY_INDEX]
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, positions)
		var instance := RenderingServer.instance_create2(mesh.get_rid(), scenario)
		RenderingServer.instance_set_transform(instance, global_transform)
		RenderingServer.instance_set_visible(instance, shown)
		RenderingServer.instance_geometry_set_material_override(instance, _shadow_material(cull).get_rid())
		RenderingServer.instance_geometry_set_cast_shadows_setting(
			instance, RenderingServer.SHADOW_CASTING_SETTING_SHADOWS_ONLY)
		_chunk_meshes[chunk].append(mesh)
		_chunk_instances[chunk].append(instance)
		_merged_triangles += soups[cull].size() / 3
	# The merged instance and its sources change hands inside one frame.
	for index in kept:
		RenderingServer.instance_geometry_set_cast_shadows_setting(
			(instance_from_id(_source_ids[index]) as MeshInstance3D).get_instance(),
			RenderingServer.SHADOW_CASTING_SETTING_OFF)
	_merged_sources += kept.size()


func _triangle_soup(mesh: Mesh, surface: int) -> PackedVector3Array:
	var key := Vector2i(mesh.get_rid().get_id(), surface)
	if _soup_cache.has(key):
		return _soup_cache[key]
	var arrays := mesh.surface_get_arrays(surface)
	var soup: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: Variant = arrays[Mesh.ARRAY_INDEX]
	if indices != null and not (indices as PackedInt32Array).is_empty():
		var expander := SurfaceTool.new()
		var positions := []
		positions.resize(Mesh.ARRAY_MAX)
		positions[Mesh.ARRAY_VERTEX] = soup
		positions[Mesh.ARRAY_INDEX] = indices
		expander.create_from_arrays(positions)
		expander.deindex()
		soup = expander.commit_to_arrays()[Mesh.ARRAY_VERTEX]
	_soup_cache[key] = soup
	return soup


func _shadow_material(cull: int) -> StandardMaterial3D:
	if _shadow_materials.is_empty():
		for mode in [BaseMaterial3D.CULL_BACK, BaseMaterial3D.CULL_FRONT, BaseMaterial3D.CULL_DISABLED]:
			var material := StandardMaterial3D.new()
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			material.cull_mode = mode
			_shadow_materials.append(material)
	return _shadow_materials[cull]


# --- upkeep -------------------------------------------------------------------

func _watch_step() -> void:
	if _source_ids.is_empty():
		return
	var station_inverse := global_transform.affine_inverse()
	for _step in mini(WATCH_SOURCES_PER_FRAME, _source_ids.size()):
		_watch_cursor = (_watch_cursor + 1) % _source_ids.size()
		if _source_chunks[_watch_cursor] != _SOURCE_RELEASED \
				and not _source_is_unchanged(_watch_cursor, station_inverse):
			_drop_source(_watch_cursor)


## A source was hidden, shown or is leaving the tree. The whole station doing
## so is not a change to any one source: its chunks hide and return with it.
func _on_source_changed(index: int) -> void:
	if _source_chunks[index] == _SOURCE_RELEASED or not is_inside_tree() or not is_visible_in_tree():
		return
	var source := instance_from_id(_source_ids[index]) as MeshInstance3D
	if source != null and source.is_inside_tree() and source.is_visible_in_tree() \
			and not source.is_queued_for_deletion():
		return
	var station := get_parent()
	if source != null and (not station.is_inside_tree() or station.is_queued_for_deletion()):
		return
	_drop_source(index)


func _drop_source(index: int) -> void:
	var chunk := _source_chunks[index]
	_release_source(index)
	if chunk >= 0 and _chunk_state[chunk] == _CHUNK_BUILT:
		_dissolve_chunk(chunk)


## Hands every source of `chunk` its own shadow back and queues one rebuild.
func _dissolve_chunk(chunk: int) -> void:
	for index in _chunk_sources[chunk]:
		if _source_chunks[index] == chunk:
			_restore_source_casting(index)
	_merged_sources -= _chunk_sources[chunk].size()
	for mesh: ArrayMesh in _chunk_meshes[chunk]:
		_merged_triangles -= mesh.surface_get_array_index_len(0) / 3
	_free_chunk_instances(chunk)
	_chunk_state[chunk] = _CHUNK_PENDING
	_chunk_due[chunk] = _frame + REBUILD_DELAY_FRAMES
	_dirty_chunks.append(chunk)


func _release_source(index: int) -> void:
	if _source_chunks[index] == _SOURCE_RELEASED:
		return
	_restore_source_casting(index)
	if _source_chunks[index] == _SOURCE_NEVER_LIT:
		_never_lit_sources -= 1
	_source_chunks[index] = _SOURCE_RELEASED
	_released_sources += 1


func _restore_source_casting(index: int) -> void:
	var source := instance_from_id(_source_ids[index]) as MeshInstance3D
	if source != null and _source_chunks[index] != _SOURCE_RELEASED:
		RenderingServer.instance_geometry_set_cast_shadows_setting(
			source.get_instance(), source.cast_shadow as RenderingServer.ShadowCastingSetting)


func _free_chunk_instances(chunk: int) -> void:
	for instance: RID in _chunk_instances[chunk]:
		RenderingServer.free_rid(instance)
	_chunk_instances[chunk] = []
	_chunk_meshes[chunk] = []
