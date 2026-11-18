shader_type spatial;
render_mode cull_back;

// Match StandardMaterial3D's registered world-triplanar panel recipe.
// Only the fixed fourth power and identical packed ORM reads are simplified.
uniform vec4 panel_albedo : source_color = vec4(1.0);
uniform float panel_metallic = 0.0;
uniform float panel_specular = 0.5;
uniform float panel_roughness = 1.0;
uniform float panel_normal_strength = 0.32;
uniform vec3 panel_uv_scale = vec3(1.0);
uniform vec3 panel_uv_offset = vec3(0.0);
uniform float panel_clearcoat = 0.18;
uniform float panel_clearcoat_roughness = 0.38;
uniform bool panel_ao_enabled = false;
uniform bool panel_metal_mask_enabled = false;
uniform float panel_ao_light_affect = 0.0;
uniform bool panel_emission_enabled = false;
uniform vec4 panel_emission : source_color = vec4(0.0);
uniform float panel_emission_energy = 1.0;
uniform sampler2D panel_albedo_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D panel_normal_texture : hint_roughness_normal, filter_linear_mipmap, repeat_enable;
// Roughness has its own mipmapped import; ORM deliberately has no mipmaps.
uniform sampler2D panel_roughness_texture : hint_roughness_r, filter_linear_mipmap, repeat_enable;
uniform sampler2D panel_orm_texture : hint_default_white, filter_linear_mipmap, repeat_enable;

varying vec3 panel_weights;
varying vec3 panel_world_uv;

void vertex() {
	vec3 world_normal = MODEL_NORMAL_MATRIX * NORMAL;
	TANGENT = vec3(0.0, 0.0, -1.0) * abs(world_normal.x);
	TANGENT += vec3(1.0, 0.0, 0.0) * abs(world_normal.y);
	TANGENT += vec3(1.0, 0.0, 0.0) * abs(world_normal.z);
	TANGENT = inverse(MODEL_NORMAL_MATRIX) * normalize(TANGENT);
	BINORMAL = vec3(0.0, 1.0, 0.0) * abs(world_normal.x);
	BINORMAL += vec3(0.0, 0.0, -1.0) * abs(world_normal.y);
	BINORMAL += vec3(0.0, 1.0, 0.0) * abs(world_normal.z);
	BINORMAL = inverse(MODEL_NORMAL_MATRIX) * normalize(BINORMAL);
	vec3 squared = world_normal * world_normal;
	panel_weights = squared * squared;
	panel_weights /= dot(panel_weights, vec3(1.0));
	panel_world_uv = ((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz * panel_uv_scale) + panel_uv_offset;
	panel_world_uv *= vec3(1.0, -1.0, 1.0);
}

vec4 panel_triplanar(sampler2D image) {
	vec4 sampled = texture(image, panel_world_uv.xy) * panel_weights.z;
	sampled += texture(image, panel_world_uv.xz) * panel_weights.y;
	sampled += texture(image, panel_world_uv.zy * vec2(-1.0, 1.0)) * panel_weights.x;
	return sampled;
}

void fragment() {
	ALBEDO = panel_albedo.rgb * panel_triplanar(panel_albedo_texture).rgb;
	METALLIC = panel_metallic;
	SPECULAR = panel_specular;
	ROUGHNESS = panel_roughness * panel_triplanar(panel_roughness_texture).r;
	NORMAL_MAP = panel_triplanar(panel_normal_texture).rgb;
	NORMAL_MAP_DEPTH = panel_normal_strength;
	CLEARCOAT = panel_clearcoat;
	CLEARCOAT_ROUGHNESS = panel_clearcoat_roughness;
	AO = 1.0;
	AO_LIGHT_AFFECT = panel_ao_enabled ? panel_ao_light_affect : 0.0;
	if (panel_ao_enabled || panel_metal_mask_enabled) {
		vec4 orm = panel_triplanar(panel_orm_texture);
		if (panel_ao_enabled) { AO = orm.r; }
		if (panel_metal_mask_enabled) { METALLIC *= orm.b; }
	}
	EMISSION = panel_emission_enabled ? panel_emission.rgb * panel_emission_energy : vec3(0.0);
}
