class_name StationPanelMaterial
extends ShaderMaterial

## The live renderer owns its source only; no source signals or global cache.
const PANEL_SHADER := preload("res://shaders/world/station_panel.gdshader")
const UNTEXTURED_SHADER := preload("res://shaders/world/station_untextured.gdshader")
const FAMILY_PANEL := "world_panel"
const FAMILY_UNTEXTURED := "untextured_clearcoat"
const UNTEXTURED_SOURCE_META := &"station_untextured_panel_source"
const SUPPORTED_PROPERTIES := [
	"albedo_color", "albedo_texture", "metallic", "metallic_specular", "metallic_texture", "metallic_texture_channel",
	"roughness", "roughness_texture", "roughness_texture_channel", "normal_enabled", "normal_scale", "normal_texture",
	"clearcoat_enabled", "clearcoat", "clearcoat_roughness", "ao_enabled", "ao_texture", "ao_texture_channel", "ao_light_affect",
	"emission_enabled", "emission", "emission_energy_multiplier", "emission_operator",
	"uv1_scale", "uv1_offset", "uv1_triplanar", "uv1_world_triplanar", "uv1_triplanar_sharpness",
	"texture_filter", "texture_repeat", "cull_mode", "render_priority",
]
var _source: StandardMaterial3D
var _configured_source_id := 0
var _assigned_shader: Shader
var _assigned_shader_code := ""

func get_panel_source_material() -> StandardMaterial3D:
	return _source

func configure(source: StandardMaterial3D) -> bool:
	if source == null or (_configured_source_id != 0 and source.get_instance_id() != _configured_source_id):
		return false
	_source = source
	_configured_source_id = source.get_instance_id()
	return true

## Every unsupported native feature retains its default. Physical light units
## change native emission energy, so leave those projects on their native source.
static func source_is_supported(source: StandardMaterial3D, defaults: Dictionary, recipe: Dictionary) -> bool:
	if source == null or bool(ProjectSettings.get_setting("rendering/lights_and_shadows/use_physical_light_units", false)) \
			or source_family(source, recipe).is_empty():
		return false
	for property: String in defaults:
		if source.get(property) != defaults[property]:
			return false
	return source.texture_filter >= BaseMaterial3D.TEXTURE_FILTER_NEAREST \
		and source.texture_filter <= BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC \
		and source.cull_mode == BaseMaterial3D.CULL_BACK

## The scalar family removes only native white/black fallback texture reads.
## It never substitutes a neutral normal map for the original geometric normal.
static func source_family(source: StandardMaterial3D, recipe: Dictionary) -> String:
	if source == null or not source.clearcoat_enabled or source.emission_operator != BaseMaterial3D.EMISSION_OP_ADD:
		return ""
	if not source.uv1_triplanar:
		if source.get_meta(UNTEXTURED_SOURCE_META, false) != true \
				or source.uv1_world_triplanar or source.normal_enabled or source.ao_enabled or not source.emission_enabled:
			return ""
		for texture_slot in BaseMaterial3D.TEXTURE_MAX:
			if source.get_texture(texture_slot) != null:
				return ""
		return FAMILY_UNTEXTURED
	if not source.uv1_world_triplanar or not source.normal_enabled \
			or not is_equal_approx(source.normal_scale, float(recipe.normal_scale)) or source.uv1_triplanar_sharpness != recipe.sharpness \
			or _path(source.albedo_texture) != recipe.albedo or _path(source.normal_texture) != recipe.normal \
			or _path(source.roughness_texture) != recipe.roughness \
			or source.roughness_texture_channel != BaseMaterial3D.TEXTURE_CHANNEL_RED:
		return ""
	if source.ao_enabled and (_path(source.ao_texture) != recipe.orm or source.ao_texture_channel != BaseMaterial3D.TEXTURE_CHANNEL_RED):
		return ""
	if source.metallic_texture != null and (_path(source.metallic_texture) != recipe.orm \
			or source.metallic_texture_channel != BaseMaterial3D.TEXTURE_CHANNEL_BLUE):
		return ""
	return FAMILY_PANEL

static func unsupported_property_defaults() -> Dictionary:
	var reference := StandardMaterial3D.new()
	var result := {}
	for property: Dictionary in reference.get_property_list():
		var key := String(property.name)
		if (int(property.usage) & PROPERTY_USAGE_STORAGE) == 0 or key.begins_with("resource_") or key.begins_with("metadata/") \
				or key in SUPPORTED_PROPERTIES:
			continue
		result[key] = reference.get(key)
	return result

static func shader_variant_key(source: StandardMaterial3D) -> String:
	return "%s:%d:%d:%d" % [FAMILY_PANEL if source.uv1_triplanar else FAMILY_UNTEXTURED,
		source.texture_filter, int(source.texture_repeat), source.cull_mode]

static func make_shader_variant(source: StandardMaterial3D) -> Shader:
	var filters := ["filter_nearest", "filter_linear", "filter_nearest_mipmap", "filter_linear_mipmap",
		"filter_nearest_mipmap_anisotropic", "filter_linear_mipmap_anisotropic"]
	var culling := ["cull_back", "cull_front", "cull_disabled"]
	var result := Shader.new()
	var template := PANEL_SHADER if source.uv1_triplanar else UNTEXTURED_SHADER
	result.code = template.code.replace("filter_linear_mipmap", filters[source.texture_filter]) \
		.replace("repeat_enable", "repeat_enable" if source.texture_repeat else "repeat_disable") \
		.replace("render_mode cull_back;", "render_mode %s;" % culling[source.cull_mode])
	return result

func synchronize(render_shader: Shader) -> void:
	if _source == null or _source.get_instance_id() != _configured_source_id:
		return
	if _assigned_shader != render_shader:
		_assigned_shader = render_shader
		_assigned_shader_code = render_shader.code
	elif render_shader.code != _assigned_shader_code:
		render_shader.code = _assigned_shader_code
	if shader != render_shader:
		shader = render_shader
	var values := _source_uniform_values()
	for uniform: String in values:
		if get_shader_parameter(uniform) != values[uniform]:
			set_shader_parameter(uniform, values[uniform])
	if render_priority != _source.render_priority:
		render_priority = _source.render_priority

## Inspect actual renderer parameters and code, never a remembered parameter
## dictionary. Producers can retain the native property guarantees in audits.
func is_synchronized_to_source() -> bool:
	if _source == null or _source.get_instance_id() != _configured_source_id \
			or shader == null or shader != _assigned_shader or shader.code != _assigned_shader_code \
			or render_priority != _source.render_priority:
		return false
	var values := _source_uniform_values()
	for uniform: String in values:
		if get_shader_parameter(uniform) != values[uniform]:
			return false
	return true

func _source_uniform_values() -> Dictionary:
	var values := {
		"panel_albedo": _source.albedo_color, "panel_metallic": _source.metallic, "panel_specular": _source.metallic_specular,
		"panel_roughness": _source.roughness,
		"panel_clearcoat": _source.clearcoat, "panel_clearcoat_roughness": _source.clearcoat_roughness,
		"panel_emission_enabled": _source.emission_enabled,
		"panel_emission": _source.emission, "panel_emission_energy": _source.emission_energy_multiplier,
	}
	if _source.uv1_triplanar:
		values.merge({
			"panel_normal_strength": _source.normal_scale,
			"panel_uv_scale": _source.uv1_scale, "panel_uv_offset": _source.uv1_offset,
			"panel_ao_enabled": _source.ao_enabled, "panel_metal_mask_enabled": _source.metallic_texture != null,
			"panel_ao_light_affect": _source.ao_light_affect,
			"panel_albedo_texture": _source.albedo_texture, "panel_normal_texture": _source.normal_texture,
			"panel_roughness_texture": _source.roughness_texture,
			"panel_orm_texture": _source.ao_texture if _source.ao_enabled else _source.metallic_texture,
		})
	return values

static func _path(texture: Texture2D) -> String:
	return texture.resource_path if texture != null else ""
