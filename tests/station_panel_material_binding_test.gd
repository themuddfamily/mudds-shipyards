extends SceneTree

const KIT := preload("res://scripts/world/station_surface_kit.gd")
const PanelMaterial := preload("res://scripts/world/station_panel_material.gd")
const AFT_SCENE := preload("res://scenes/world/modules/aft_junction_stack.tscn")
const COMB_SCENE := preload("res://scenes/world/modules/fleet_dock_comb.tscn")
var _failed := false

class ObservedWorld:
	extends Node3D
	var binding: StationPanelMaterialBinding
	var late_filter: Callable
	func _enter_tree() -> void:
		if is_instance_valid(binding): binding.observe_subtree(self, late_filter)

class SemanticReference:
	extends Node
	var kept: WeakRef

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
	_check(KIT.panel_material_matches_source(proxy, source)
		and KIT.panel_material_matches_source(source, source)
		and not KIT.panel_material_matches_source(proxy, unrelated),
		"canonical producer audits require exact source ownership and synchronized live proxy")
	var observed_material_ids := {source.get_instance_id(): true, proxy.get_instance_id(): true}
	var material_census := KIT.panel_material_allocation_census({source.get_instance_id(): true})
	_check(material_census.source_material_resources == 1 and material_census.observed_bound_material_id_union == 1
		and material_census.render_proxy_material_resources == 0 and material_census.retained_material_resource_union == 1,
		"native-only census preserves its original allocation identity without adapter overhead")
	material_census = KIT.panel_material_allocation_census(observed_material_ids)
	_check(material_census.source_material_resources == 1
		and material_census.observed_bound_material_id_union == 2
		and material_census.render_proxy_material_resources == 1
		and material_census.retained_native_source_material_resources == 1
		and material_census.retained_material_resource_union == 2,
		"mixed native/proxy census preserves one authored source and reports both retained materials")
	material_census = KIT.panel_material_allocation_census({proxy.get_instance_id(): true})
	_check(material_census.source_material_resources == 1
		and material_census.observed_bound_material_id_union == 1
		and material_census.retained_material_resource_union == 2,
		"observed bound proxy alone still retains its separate native source")
	_test_habitat_arch_proxy_reuse(source)
	var references := StationDressingBatch._collect_script_referenced_objects(world)
	_check(not references.has(first.get_instance_id()) and not references.has(second.get_instance_id()),
		"renderer slot bookkeeping preserves dressing consolidation eligibility")
	var semantic := SemanticReference.new()
	semantic.kept = weakref(second)
	world.add_child(semantic)
	references = StationDressingBatch._collect_script_referenced_objects(world)
	_check(references.has(second.get_instance_id()) and not references.has(first.get_instance_id()),
		"real semantic WeakRefs remain protected beside renderer bookkeeping")
	proxy.set_shader_parameter("panel_roughness", 0.01)
	_check(not proxy.is_synchronized_to_source(), "audit detects actual uniform tampering before synchronization")
	_check(not KIT.panel_material_matches_source(proxy, source),
		"canonical ownership cannot hide tampered shader parameters")
	_check(KIT.panel_material_allocation_census(observed_material_ids).source_material_resources == 2,
		"unsynchronized proxy cannot alias its native source in the allocation budget")
	binding.synchronize()
	_check(proxy.is_synchronized_to_source(), "synchronization repairs actual uniform value rather than trusting a cache")
	proxy.set("_source", unrelated)
	_check(not proxy.is_synchronized_to_source(), "audit detects foreign source identity before synchronization")
	material_census = KIT.panel_material_allocation_census(observed_material_ids)
	_check(material_census.source_material_resources == 2
		and material_census.retained_native_source_material_resources == 2
		and material_census.retained_material_resource_union == 3,
		"foreign proxy ownership cannot alias the original source in the allocation budget")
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
	var scalar_source := StandardMaterial3D.new()
	scalar_source.albedo_color = Color("55dce2")
	scalar_source.metallic = 0.12
	scalar_source.roughness = 0.34
	scalar_source.clearcoat_enabled = true
	scalar_source.clearcoat = 0.18
	scalar_source.clearcoat_roughness = 0.48
	scalar_source.emission_enabled = true
	scalar_source.emission = Color("3acbd3")
	scalar_source.emission_energy_multiplier = 1.45
	var scalar_mesh := _mesh(world, scalar_source)
	_check(binding.bind_renderer(scalar_mesh) == 0 and scalar_mesh.material_override == scalar_source,
		"identical unmarked scalar material stays native outside producer-owned opt-in")
	KIT.declare_untextured_panel_source(scalar_source)
	_check(binding.bind_renderer(scalar_mesh) == 1, "actual captured cyan CabinetStatus recipe binds scalar family")
	var scalar_proxy := scalar_mesh.material_override as StationPanelMaterial
	_check(scalar_proxy != null and scalar_proxy.shader != proxy.shader
		and "NORMAL_MAP" not in scalar_proxy.shader.code and "TANGENT" not in scalar_proxy.shader.code
		and "vertex()" not in scalar_proxy.shader.code and "texture(" not in scalar_proxy.shader.code
		and "source_color" in scalar_proxy.shader.code and scalar_proxy.is_synchronized_to_source(),
		"distinct scalar shader removes only constant default texture reads and preserves geometric normals")
	_check(scalar_proxy.get_shader_parameter("panel_albedo") == scalar_source.albedo_color
		and scalar_proxy.get_shader_parameter("panel_metallic") == scalar_source.metallic
		and scalar_proxy.get_shader_parameter("panel_specular") == scalar_source.metallic_specular
		and scalar_proxy.get_shader_parameter("panel_roughness") == scalar_source.roughness
		and scalar_proxy.get_shader_parameter("panel_clearcoat") == scalar_source.clearcoat
		and scalar_proxy.get_shader_parameter("panel_clearcoat_roughness") == scalar_source.clearcoat_roughness
		and scalar_proxy.get_shader_parameter("panel_emission") == scalar_source.emission
		and scalar_proxy.get_shader_parameter("panel_emission_energy") == scalar_source.emission_energy_multiplier,
		"scalar family retains every CabinetStatus PBR, source color and emission-energy value")
	_check(PanelMaterial.shader_variant_key(scalar_source) != PanelMaterial.shader_variant_key(deck),
		"family cache separates untextured and triplanar sources with identical sampler settings")
	var scalar_shader := scalar_proxy.shader
	scalar_source.albedo_color = Color("d0a350")
	scalar_source.metallic = 0.54
	scalar_source.metallic_specular = 0.37
	scalar_source.roughness = 0.30
	scalar_source.emission = Color("8f5f20")
	scalar_source.emission_energy_multiplier = 0.62
	scalar_source.clearcoat = 0.23
	scalar_source.clearcoat_roughness = 0.41
	scalar_source.render_priority = 2
	await process_frame
	await process_frame
	_check(scalar_proxy.shader == scalar_shader and scalar_proxy.is_synchronized_to_source()
		and scalar_proxy.get_shader_parameter("panel_albedo") == scalar_source.albedo_color
		and scalar_proxy.get_shader_parameter("panel_metallic") == scalar_source.metallic
		and scalar_proxy.get_shader_parameter("panel_specular") == scalar_source.metallic_specular
		and scalar_proxy.get_shader_parameter("panel_roughness") == scalar_source.roughness
		and scalar_proxy.get_shader_parameter("panel_emission") == scalar_source.emission
		and scalar_proxy.get_shader_parameter("panel_emission_energy") == scalar_source.emission_energy_multiplier
		and scalar_proxy.get_shader_parameter("panel_clearcoat") == scalar_source.clearcoat
		and scalar_proxy.get_shader_parameter("panel_clearcoat_roughness") == scalar_source.clearcoat_roughness
		and scalar_proxy.render_priority == 2,
		"scalar edits including gold cue values synchronize without replacing shader or source identities")
	scalar_proxy.set_shader_parameter("panel_metallic", 0.0)
	_check(not scalar_proxy.is_synchronized_to_source(), "scalar audit inspects actual renderer parameters")
	binding.synchronize()
	_check(scalar_proxy.is_synchronized_to_source(), "scalar uniform tampering is repaired")
	scalar_source.remove_meta(PanelMaterial.UNTEXTURED_SOURCE_META)
	binding.synchronize()
	_check(scalar_mesh.material_override == scalar_source, "revoked producer opt-in restores exact native source")
	KIT.declare_untextured_panel_source(scalar_source)
	binding.synchronize()
	_check(scalar_mesh.material_override == scalar_proxy, "restored producer opt-in reuses same scalar renderer")
	# Even an inactive feature's explicit texture makes the scalar contract unsupported.
	scalar_source.set_texture(BaseMaterial3D.TEXTURE_RIM, source.albedo_texture)
	binding.synchronize()
	_check(scalar_mesh.material_override == scalar_source, "any explicit texture restores exact native scalar source")
	scalar_source.set_texture(BaseMaterial3D.TEXTURE_RIM, null)
	binding.synchronize()
	_check(scalar_mesh.material_override == scalar_proxy, "removing unsupported texture restores same scalar proxy")
	scalar_source.normal_enabled = true
	binding.synchronize()
	_check(scalar_mesh.material_override == scalar_source, "scalar normal mapping remains on its native renderer")
	scalar_source.normal_enabled = false
	scalar_source.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	binding.synchronize()
	_check(scalar_mesh.material_override == scalar_source, "unsupported emission operator remains native")
	scalar_source.emission_operator = BaseMaterial3D.EMISSION_OP_ADD
	var physical_setting := "rendering/lights_and_shadows/use_physical_light_units"
	var previous_physical: Variant = ProjectSettings.get_setting(physical_setting, false)
	var physical_panel_shader := proxy.shader
	ProjectSettings.set_setting(physical_setting, true)
	binding.synchronize()
	_check(scalar_mesh.material_override == scalar_source and first.material_override == source
		and second.material_override == source and surface.get_surface_override_material(0) == null
		and surface.get_active_material(0) == source,
		"physical-light-unit projects restore exact native override and surface slots for both families")
	ProjectSettings.set_setting(physical_setting, previous_physical)
	binding.synchronize()
	_check(scalar_mesh.material_override == scalar_proxy and scalar_proxy.shader == scalar_shader
		and first.material_override == proxy and second.material_override == proxy
		and surface.get_active_material(0) == proxy and proxy.shader == physical_panel_shader
		and proxy.is_synchronized_to_source() and scalar_proxy.is_synchronized_to_source(),
		"restored native settings recover same exact source proxies and shaders for both families")

	source.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_check(not KIT.panel_material_matches_source(proxy, source),
		"canonical audit rejects unsupported live source before the next synchronization")
	_check(KIT.panel_material_allocation_census(observed_material_ids).source_material_resources == 2,
		"unsupported proxy source cannot alias its native material in the allocation budget")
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
	references = StationDressingBatch._collect_script_referenced_objects(world)
	_check(not references.has(late.get_instance_id()),
		"pending renderer discovery preserves dressing consolidation eligibility")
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
	var retained_scalar_id := scalar_proxy.get_instance_id()
	var retained_proxy_id := proxy.get_instance_id()
	var retained_shader := proxy.shader
	var retained_count: int = binding.get_snapshot().source_count
	root.remove_child(world)
	await process_frame
	_check(not binding.get_snapshot().frame_connected and not binding.get_snapshot().tree_connected
		and binding.get_snapshot().source_count == retained_count and second.material_override == proxy,
		"temporary real tree detach disconnects callbacks but retains configured sources and exact renderer proxies")
	_check(scalar_mesh.material_override == scalar_proxy and scalar_proxy.shader == scalar_shader,
		"detached scalar renderer retains exact source association and shader")
	var old_scalar_energy: float = scalar_proxy.get_shader_parameter("panel_emission_energy")
	scalar_source.emission_energy_multiplier += 0.2
	var old_offset: Vector3 = proxy.get_shader_parameter("panel_uv_offset")
	source.uv1_offset += Vector3.ONE
	await process_frame
	_check(proxy.get_shader_parameter("panel_uv_offset") == old_offset, "detached binding receives no stale frame callback")
	_check(scalar_proxy.get_shader_parameter("panel_emission_energy") == old_scalar_energy,
		"detached scalar renderer receives no stale synchronization")
	root.add_child(world)
	await process_frame
	_check(scalar_mesh.material_override == scalar_proxy and scalar_proxy.get_instance_id() == retained_scalar_id
		and scalar_proxy.shader == scalar_shader and scalar_proxy.is_synchronized_to_source(),
		"scalar reentry synchronizes same exact source, proxy and shader identities")
	_check(binding.get_snapshot().frame_connected and binding.get_snapshot().tree_connected
		and second.material_override == proxy and proxy.get_instance_id() == retained_proxy_id and proxy.shader == retained_shader
		and proxy.get_shader_parameter("panel_uv_offset") == source.uv1_offset,
		"real tree reentry reconnects retained scope/configuration and synchronizes same exact proxy and Shader IDs")
	outside.queue_free()

	var weak_proxy: WeakRef = weakref(proxy)
	proxy = null
	var weak_scalar_proxy: WeakRef = weakref(scalar_proxy)
	scalar_proxy = null
	binding.queue_free()
	await process_frame
	await process_frame
	_check(first.material_override == replacement and surface.get_surface_override_material(0) == null
		and deck_mesh.material_override == deck and early.material_override == source and weak_proxy.get_ref() == null
		and scalar_mesh.material_override == scalar_source and weak_scalar_proxy.get_ref() == null,
		"binding exit disconnects frame callback, restores owned originals and releases cached proxy")
	world.queue_free()
	await process_frame
	await _test_actual_mapped_producers()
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


func _test_habitat_arch_proxy_reuse(source: StandardMaterial3D) -> void:
	var fixture := Node3D.new()
	root.add_child(fixture)
	var room := Node3D.new()
	fixture.add_child(room)
	var binding := KIT.create_panel_material_binding()
	fixture.add_child(binding)
	binding.observe_subtree(fixture)
	# Exercise the actual production grouping function with late native sources
	# and the synchronous node_added proxy replacement of its first live batch.
	var habitat := HabitatSpine.new()
	var stock := BoxMesh.new()
	var arc_mesh := ArrayMesh.new()
	arc_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, stock.get_mesh_arrays())
	for index in 2:
		var arch := Node3D.new()
		arch.position.x = float(index) * 3.0
		room.add_child(arch)
		var piece := MeshInstance3D.new()
		piece.mesh = arc_mesh
		arch.add_child(piece)
		piece.material_override = source
		var sources: Array[MeshInstance3D] = [piece]
		habitat.call("_batch_arch_colour_sources", sources)
		if index == 0:
			var first_batches: Array = habitat.get("_arch_visual_batches")
			_check(first_batches.size() == 1 and first_batches[0].material_override is StationPanelMaterial
				and first_batches[0].material_override != source,
				"actual Habitat first arch batch is synchronously replaced by its live proxy")
	var batches: Array = habitat.get("_arch_visual_batches")
	_check(batches.size() == 1 and batches[0].multimesh.instance_count == 2
		and KIT.panel_material_matches_source(batches[0].material_override, source),
		"actual Habitat grouping reuses the existing proxy batch for an identical native recipe")
	habitat.free()
	fixture.free()


func _test_actual_mapped_producers() -> void:
	# Build the actual owner scenes rather than a second full Main session.
	var fixture := Node3D.new()
	root.add_child(fixture)
	var aft := AFT_SCENE.instantiate() as AftJunctionStack
	var comb := COMB_SCENE.instantiate() as FleetDockComb
	fixture.add_child(aft)
	fixture.add_child(comb)
	var binding := KIT.create_panel_material_binding()
	fixture.add_child(binding)
	binding.bind_tree(fixture)
	for spec in [
		[aft, ^"Structure/UpperOpenDeck/UpperFloor/Mesh", PanelMaterial.FAMILY_PANEL, "AftUpperFloor"],
		[aft, ^"Structure/OperationsRoom/OperationsFloor/Mesh", PanelMaterial.FAMILY_PANEL, "OperationsFloor"],
		[comb, ^"GeneratedComb/WalkableSurfaces/Trunk/Mesh", PanelMaterial.FAMILY_PANEL, "CombTrunk"],
		[aft, ^"Structure/OperationsRoom/ServiceWall/CabinetStatus", PanelMaterial.FAMILY_UNTEXTURED, "CabinetStatus"],
	]:
		var renderer := (spec[0] as Node).get_node_or_null(spec[1]) as MeshInstance3D
		_check(renderer != null, "actual mapped producer exists: %s" % spec[3])
		if renderer == null:
			continue
		var actual := renderer.material_override as StationPanelMaterial
		var source := KIT.get_panel_source_material(renderer.material_override)
		_check(actual != null and source != null and actual.is_synchronized_to_source()
			and PanelMaterial.source_family(source, binding.get("_recipe")) == spec[2],
			"actual mapped %s uses intended synchronized renderer family" % spec[3])
	var aft_materials: Dictionary = aft.get("_materials")
	for key in ["cyan", "gold"]:
		var source := aft_materials[key] as StandardMaterial3D
		var actual := binding.get_render_material(source) as StationPanelMaterial
		_check(actual != null and actual.is_synchronized_to_source()
			and actual.get_shader_parameter("panel_emission") == source.emission
			and actual.get_shader_parameter("panel_emission_energy") == source.emission_energy_multiplier
			and actual.shader.code == PanelMaterial.UNTEXTURED_SHADER.code,
			"actual Aft %s cue retains exact untextured emission and clearcoat source" % key)
	fixture.queue_free()
	await process_frame
