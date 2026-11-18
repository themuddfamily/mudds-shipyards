class_name StationPanelMaterialBinding
extends Node

## Explicitly selected renderers only. Source recipes remain caller-owned.
const PanelMaterial := preload("res://scripts/world/station_panel_material.gd")
var _recipe: Dictionary = {}
var _defaults: Dictionary = {}
var _materials: Dictionary = {}
var _shaders: Dictionary = {}
var _slots: Array[Dictionary] = []
var _slot_keys: Dictionary = {}
var _scope: WeakRef
var _observed_tree: SceneTree
var _late_filter: Callable
var _pending_late_bindings: Dictionary = {}

func configure(recipe: Dictionary) -> void:
	_recipe = recipe.duplicate(true)
	_defaults = PanelMaterial.unsupported_property_defaults()

## The producer calls this in its enter callback, before children enter/build.
## It also works before this binding child itself has entered the SceneTree.
func observe_subtree(root: Node, late_filter: Callable = Callable()) -> void:
	_disconnect_tree_callbacks()
	_scope = weakref(root)
	_late_filter = late_filter
	_connect_scope_callbacks()
	_connect_tree_callback()

func _enter_tree() -> void:
	_connect_scope_callbacks()
	_connect_tree_callback()
	if not RenderingServer.frame_pre_draw.is_connected(synchronize):
		RenderingServer.frame_pre_draw.connect(synchronize)
	set_process(DisplayServer.get_name() == "headless")
	synchronize()

func _process(_delta: float) -> void:
	synchronize()

func _exit_tree() -> void:
	# Detach is temporary: retain configuration, slots and exact resource IDs.
	_disconnect_callbacks()

func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	_disconnect_callbacks()
	for slot in _slots:
		var renderer: Variant = (slot.renderer as WeakRef).get_ref()
		if is_instance_valid(renderer) and _get_slot(renderer, slot.surface) == slot.proxy:
			_set_slot(renderer, slot.surface, slot.original)
	_slots.clear()
	_slot_keys.clear()
	_materials.clear()
	_shaders.clear()
	_defaults.clear()
	_recipe.clear()
	_scope = null
	_late_filter = Callable()

func _connect_scope_callbacks() -> void:
	var root: Variant = _scope.get_ref() if _scope != null else null
	if is_instance_valid(root) and not root.tree_exiting.is_connected(_on_scope_tree_exiting):
		root.tree_exiting.connect(_on_scope_tree_exiting)

func _connect_tree_callback() -> void:
	var root: Variant = _scope.get_ref() if _scope != null else null
	if not is_instance_valid(root) or not root.is_inside_tree():
		return
	_observed_tree = root.get_tree()
	if not _observed_tree.node_added.is_connected(_on_node_added):
		_observed_tree.node_added.connect(_on_node_added)

func _disconnect_tree_callbacks() -> void:
	_pending_late_bindings.clear()
	if is_instance_valid(_observed_tree) and _observed_tree.node_added.is_connected(_on_node_added):
		_observed_tree.node_added.disconnect(_on_node_added)
	_observed_tree = null
	var root: Variant = _scope.get_ref() if _scope != null else null
	if is_instance_valid(root) and root.tree_exiting.is_connected(_on_scope_tree_exiting):
		root.tree_exiting.disconnect(_on_scope_tree_exiting)

func _disconnect_callbacks() -> void:
	if RenderingServer.frame_pre_draw.is_connected(synchronize):
		RenderingServer.frame_pre_draw.disconnect(synchronize)
	_disconnect_tree_callbacks()

func _on_scope_tree_exiting() -> void:
	_disconnect_callbacks()

func _on_node_added(node: Node) -> void:
	var root: Variant = _scope.get_ref() if _scope != null else null
	if is_instance_valid(root) and node is GeometryInstance3D and root.is_ancestor_of(node):
		if bind_renderer(node as GeometryInstance3D) == 0 and _late_filter.is_valid() and bool(_late_filter.call(node)):
			var identity := node.get_instance_id()
			if not _pending_late_bindings.has(identity):
				var renderer_ref: WeakRef = weakref(node)
				_pending_late_bindings[identity] = renderer_ref
				call_deferred("_retry_late_binding", identity, renderer_ref, _scope)

func _retry_late_binding(identity: int, renderer_ref: WeakRef, queued_scope: WeakRef) -> void:
	if _scope != queued_scope or _pending_late_bindings.get(identity) != renderer_ref:
		return
	_pending_late_bindings.erase(identity)
	var root: Variant = _scope.get_ref() if _scope != null else null
	var renderer := renderer_ref.get_ref() as GeometryInstance3D
	if not is_instance_valid(root) or not root.is_inside_tree() or not is_instance_valid(_observed_tree) \
			or not is_instance_valid(renderer) or not renderer.is_inside_tree() or not root.is_ancestor_of(renderer) \
			or not _late_filter.is_valid() or not bool(_late_filter.call(renderer)):
		return
	bind_renderer(renderer)

func bind_tree(root: Node) -> int:
	var count := bind_renderer(root) if root is GeometryInstance3D else 0
	for child in root.get_children():
		count += bind_tree(child)
	return count

func bind_renderer(renderer: GeometryInstance3D) -> int:
	if _recipe.is_empty():
		return 0
	if renderer.material_override != null:
		return _bind_slot(renderer, -1, renderer.material_override)
	if renderer is MeshInstance3D:
		var instance := renderer as MeshInstance3D
		if instance.mesh == null:
			return 0
		var count := 0
		for surface in instance.mesh.get_surface_count():
			count += _bind_slot(instance, surface, instance.get_active_material(surface))
		return count
	if renderer is MultiMeshInstance3D:
		var batch := renderer as MultiMeshInstance3D
		# A whole-object override is exact only for a single-surface source.
		if batch.multimesh != null and batch.multimesh.mesh != null and batch.multimesh.mesh.get_surface_count() == 1:
			return _bind_slot(batch, -1, batch.multimesh.mesh.surface_get_material(0))
	return 0

func _bind_slot(renderer: GeometryInstance3D, surface: int, source: Material) -> int:
	if source is PanelMaterial or not source is StandardMaterial3D or not PanelMaterial.source_is_supported(source, _defaults, _recipe):
		return 0
	var identity := source.get_instance_id()
	var proxy: StationPanelMaterial = _materials.get(identity)
	if proxy == null:
		proxy = PanelMaterial.new()
		proxy.configure(source)
		_materials[identity] = proxy
	var slot := {"renderer": weakref(renderer), "surface": surface, "source": source,
		"original": _get_slot(renderer, surface), "proxy": proxy}
	var slot_key := "%d:%d" % [renderer.get_instance_id(), surface]
	var retired_identity := 0
	if _slot_keys.has(slot_key):
		retired_identity = (_slots[int(_slot_keys[slot_key])].source as StandardMaterial3D).get_instance_id()
		_slots[int(_slot_keys[slot_key])] = slot
	else:
		_slot_keys[slot_key] = _slots.size()
		_slots.append(slot)
	_update_material(proxy)
	_set_slot(renderer, surface, proxy)
	# A restyled door may retire its last use of the previous source.
	if retired_identity != 0 and retired_identity != identity:
		var retained_elsewhere := false
		for retained in _slots:
			if (retained.source as StandardMaterial3D).get_instance_id() == retired_identity:
				retained_elsewhere = true
				break
		if not retained_elsewhere:
			_materials.erase(retired_identity)
	return 1

func synchronize() -> void:
	if _recipe.is_empty():
		return
	var supported_sources := {}
	for proxy: StationPanelMaterial in _materials.values():
		var source := proxy.get_panel_source_material()
		var supported := PanelMaterial.source_is_supported(source, _defaults, _recipe)
		supported_sources[source.get_instance_id()] = supported
		if supported:
			_update_material(proxy)
	for slot in _slots:
		var renderer: Variant = (slot.renderer as WeakRef).get_ref()
		if not is_instance_valid(renderer):
			continue
		var supported := bool(supported_sources.get((slot.source as StandardMaterial3D).get_instance_id(), false))
		var current := _get_slot(renderer, slot.surface)
		if not supported and current == slot.proxy:
			_set_slot(renderer, slot.surface, slot.original)
		elif supported and current == slot.original:
			_set_slot(renderer, slot.surface, slot.proxy)

func _update_material(proxy: StationPanelMaterial) -> void:
	var source := proxy.get_panel_source_material()
	var key := PanelMaterial.shader_variant_key(source)
	if not _shaders.has(key):
		_shaders[key] = PanelMaterial.make_shader_variant(source)
	proxy.synchronize(_shaders[key])

## Inspect the existing association without creating or updating a binding.
func get_render_material(source: Material) -> Material:
	if _recipe.is_empty() or not source is StandardMaterial3D:
		return source
	var proxy: StationPanelMaterial = _materials.get(source.get_instance_id())
	if proxy == null or proxy.get_panel_source_material() != source \
			or not PanelMaterial.source_is_supported(source, _defaults, _recipe):
		return source
	return proxy

func get_snapshot() -> Dictionary:
	return {"bound_slot_count": _slots.size(), "source_count": _materials.size(), "shader_count": _shaders.size(),
		"frame_connected": RenderingServer.frame_pre_draw.is_connected(synchronize),
		"tree_connected": is_instance_valid(_observed_tree) and _observed_tree.node_added.is_connected(_on_node_added)}

func _get_slot(renderer: GeometryInstance3D, surface: int) -> Material:
	return renderer.material_override if surface < 0 else (renderer as MeshInstance3D).get_surface_override_material(surface)

func _set_slot(renderer: GeometryInstance3D, surface: int, material: Material) -> void:
	if surface < 0:
		renderer.material_override = material
	else:
		(renderer as MeshInstance3D).set_surface_override_material(surface, material)
