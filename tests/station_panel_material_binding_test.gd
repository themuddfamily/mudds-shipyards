extends SceneTree

const KIT := preload("res://scripts/world/station_surface_kit.gd")
const PanelMaterial := preload("res://scripts/world/station_panel_material.gd")
var _failed := false

class ObservedWorld:
	extends Node3D
	var binding: StationPanelMaterialBinding
	var late_filter: Callable
	func _enter_tree() -> void:
		if is_instance_valid(binding): binding.observe_subtree(self, late_filter)

class ReadyMesh:
	extends MeshInstance3D
	var captured_material_id := 0
	func _ready() -> void:
		if material_override != null: captured_material_id = material_override.get_instance_id()


func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := ObservedWorld.new()
	root.add_child(world)
	var source := StandardMaterial3D.new()
	source.albedo_color = Color(0.3, 0.4, 0.5)
	source.metallic = 0.72
	source.roughness = 0.64
	_check(KIT.apply_panel_triplanar(source, 0.22) and KIT.apply_panel_orm(source), "actual registered world-panel recipe")
	var first := _mesh(world, source)
	var second := _mesh(world, source)
	var unrelated := StandardMaterial3D.new()
	var other := _mesh(world, unrelated)
	var surface := MeshInstance3D.new()
	var surface_mesh := BoxMesh.new()
	surface_mesh.material = source
	surface.mesh = surface_mesh
	world.add_child(surface)
	var binding := KIT.create_panel_material_binding()
	world.add_child(binding)
	_check(binding.bind_tree(world) == 3, "explicit selected world installs override and surface proxies only for eligible recipe")
	var proxy := first.material_override as StationPanelMaterial
	_check(proxy != null and second.material_override == proxy and surface.get_active_material(0) == proxy
		and other.material_override == unrelated and surface_mesh.material == source,
		"one proxy per owned source preserves unrelated material and shared mesh resource")
	_check(KIT.get_panel_source_material(proxy) == source and KIT.get_panel_source_material(source) == source,
		"live renderer is explicit ShaderMaterial with separate original StandardMaterial source")
	_check(proxy.is_synchronized_to_source(), "actual renderer code, source identity and parameters match configured recipe")
	proxy.set_shader_parameter("panel_roughness", 0.01)
	_check(not proxy.is_synchronized_to_source(), "audit detects actual uniform tampering before synchronization")
	binding.synchronize()
	_check(proxy.is_synchronized_to_source(), "synchronization repairs actual uniform value rather than trusting a cache")
	proxy.set("_source", unrelated)
	_check(not proxy.is_synchronized_to_source(), "audit detects foreign source identity before synchronization")
	proxy.set("_source", source)
	var exact_shader := proxy.shader
	proxy.shader = PanelMaterial.PANEL_SHADER
	_check(not proxy.is_synchronized_to_source(), "audit detects substituted Shader resource even with equivalent code")
	binding.synchronize()
	_check(proxy.shader == exact_shader and proxy.is_synchronized_to_source(), "synchronization restores assigned Shader resource")
	var exact_code := proxy.shader.code
	proxy.shader.code += "\n// external code edit"
	_check(not proxy.is_synchronized_to_source(), "audit detects code edits on the same Shader resource")
	binding.synchronize()
	_check(proxy.shader.code == exact_code and proxy.is_synchronized_to_source(), "synchronization restores canonical Shader code")

	_check(proxy.get_shader_parameter("panel_albedo") == source.albedo_color
		and proxy.get_shader_parameter("panel_metallic") == source.metallic
		and proxy.get_shader_parameter("panel_roughness") == source.roughness
		and proxy.get_shader_parameter("panel_normal_strength") == source.normal_scale
		and is_equal_approx(source.normal_scale, 0.32)
		and proxy.get_shader_parameter("panel_uv_scale") == source.uv1_scale
		and proxy.get_shader_parameter("panel_roughness_texture") == source.roughness_texture
		and proxy.get_shader_parameter("panel_orm_texture") == source.ao_texture,
		"actual shader binds exact scalar values, normal strength, metric grain, roughness import and ORM import")
	source.albedo_color = Color(0.6, 0.2, 0.1)
	source.uv1_offset = Vector3(1, 2, 3)
	source.emission_enabled = true
	source.emission = Color(0.2, 0.4, 0.6)
	source.emission_energy_multiplier = 2.5
	await process_frame
	await process_frame
	_check(proxy.get_shader_parameter("panel_albedo") == source.albedo_color
		and proxy.get_shader_parameter("panel_uv_offset") == source.uv1_offset
		and proxy.get_shader_parameter("panel_emission_enabled") == true
		and proxy.get_shader_parameter("panel_emission") == source.emission
		and proxy.get_shader_parameter("panel_emission_energy") == 2.5,
		"frame synchronization observes native color, phase and emission edits without relying on Resource.changed")
	source.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	source.texture_repeat = false
	binding.synchronize()
	_check("filter_linear_mipmap_anisotropic" in proxy.shader.code and "repeat_disable" in proxy.shader.code,
		"actual sampler variant retains source filtering and repeat settings")
	_check("pow(" not in proxy.shader.code and "squared * squared" in proxy.shader.code
		and "panel_roughness_texture" in proxy.shader.code and "vec4 orm = panel_triplanar(panel_orm_texture)" in proxy.shader.code,
		"fixed fourth-power expression and shared AO/metal sampling retain independent mipmapped roughness")
	var deck := StandardMaterial3D.new()
	deck.metallic = 0.1
	KIT.apply_panel_triplanar(deck, 0.3, KIT.PanelFinish.WALKED_DECK)
	KIT.apply_panel_orm(deck, KIT.PanelFinish.WALKED_DECK)
	var deck_mesh := _mesh(world, deck)
	_check(binding.bind_renderer(deck_mesh) == 1, "walked finish binds through same supported shader recipe")
	var deck_proxy := deck_mesh.material_override as StationPanelMaterial
	_check(deck_proxy.get_shader_parameter("panel_metal_mask_enabled") == false
		and deck_proxy.get_shader_parameter("panel_clearcoat") == deck.clearcoat
		and is_equal_approx(deck.clearcoat, KIT.WALKED_CLEARCOAT)
		and deck_proxy.get_shader_parameter("panel_ao_light_affect") == deck.ao_light_affect
		and is_equal_approx(deck.ao_light_affect, 0.35),
		"walked finish keeps scalar metalness, full AO family and clearcoat response")
	source.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	binding.synchronize()
	_check(first.material_override == source and second.material_override == source and surface.get_surface_override_material(0) == null,
		"unsupported live feature restores exact source slots without approximating or disabling it")
	source.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	binding.synchronize()
	_check(first.material_override == proxy, "return to exact supported recipe reuses original owned proxy")
	world.binding = binding
	binding.observe_subtree(world)
	var early := ReadyMesh.new()
	early.mesh = BoxMesh.new()
	early.material_override = source
	world.add_child(early)
	_check(early.material_override == proxy and early.captured_material_id == proxy.get_instance_id(),
		"scoped node_added binds actual renderer before its ready fingerprint is captured")
	world.late_filter = func(renderer: GeometryInstance3D) -> bool: return not renderer.has_meta("audited")
	binding.observe_subtree(world, world.late_filter)
	var late := MeshInstance3D.new()
	world.add_child(late)
	late.mesh = surface_mesh
	var audited := MeshInstance3D.new()
	audited.set_meta("audited", true)
	world.add_child(audited)
	audited.mesh = surface_mesh
	_check(late.get_active_material(0) == source and audited.get_active_material(0) == source,
		"post-insertion surface assignment starts with exact native source before deferred retry")
	await process_frame
	_check(late.get_active_material(0) == proxy and audited.get_active_material(0) == source
		and audited.get_surface_override_material(0) == null,
		"one filtered deferred retry binds late eligible surface while excluded audited renderer remains untouched")
	var outside := _mesh(root, source)
	_check(outside.material_override == source, "global node-added callback leaves renderers outside exact selected subtree untouched")
	var replacement := StandardMaterial3D.new()
	KIT.apply_panel_triplanar(replacement, 0.4)
	first.material_override = replacement
	_check(binding.bind_renderer(first) == 1 and first.material_override is StationPanelMaterial
		and first.material_override != proxy and KIT.get_panel_source_material(first.material_override) == replacement
		and second.material_override == proxy,
		"explicit door restyling replaces existing slot with exact new source association without stale-key refusal")
	var retained_proxy_id := proxy.get_instance_id()
	var retained_shader := proxy.shader
	var retained_count: int = binding.get_snapshot().source_count
	root.remove_child(world)
	await process_frame
	_check(not binding.get_snapshot().frame_connected and not binding.get_snapshot().tree_connected
		and binding.get_snapshot().source_count == retained_count and second.material_override == proxy,
		"temporary real tree detach disconnects callbacks but retains configured sources and exact renderer proxies")
	var old_offset: Vector3 = proxy.get_shader_parameter("panel_uv_offset")
	source.uv1_offset += Vector3.ONE
	await process_frame
	_check(proxy.get_shader_parameter("panel_uv_offset") == old_offset, "detached binding receives no stale frame callback")
	root.add_child(world)
	await process_frame
	_check(binding.get_snapshot().frame_connected and binding.get_snapshot().tree_connected
		and second.material_override == proxy and proxy.get_instance_id() == retained_proxy_id and proxy.shader == retained_shader
		and proxy.get_shader_parameter("panel_uv_offset") == source.uv1_offset,
		"real tree reentry reconnects retained scope/configuration and synchronizes same exact proxy and Shader IDs")
	outside.queue_free()

	var weak_proxy: WeakRef = weakref(proxy)
	proxy = null
	binding.queue_free()
	await process_frame
	await process_frame
	_check(first.material_override == replacement and surface.get_surface_override_material(0) == null
		and deck_mesh.material_override == deck and early.material_override == source and weak_proxy.get_ref() == null,
		"binding exit disconnects frame callback, restores owned originals and releases cached proxy")
	world.queue_free()
	await process_frame
	if not _failed: print("STATION_PANEL_MATERIAL_BINDING_TEST_PASS")
	quit(1 if _failed else 0)

func _mesh(parent: Node, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = BoxMesh.new()
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _check(condition: bool, message: String) -> void:
	print("PASS: " if condition else "FAIL: ", message)
	if not condition: _failed = true
