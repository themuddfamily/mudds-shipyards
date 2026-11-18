shader_type spatial;
render_mode cull_back;

// Exact opaque StandardMaterial3D with all textures absent, additive emission,
// clearcoat, and its original geometric normal. Native default samples are
// white for albedo/metal/roughness/clearcoat and black for additive emission.
uniform vec4 panel_albedo : source_color = vec4(1.0);
uniform float panel_metallic = 0.0;
uniform float panel_specular = 0.5;
uniform float panel_roughness = 1.0;
uniform float panel_clearcoat = 0.18;
uniform float panel_clearcoat_roughness = 0.48;
uniform bool panel_emission_enabled = false;
uniform vec4 panel_emission : source_color = vec4(0.0);
uniform float panel_emission_energy = 1.0;

void fragment() {
	ALBEDO = panel_albedo.rgb;
	METALLIC = panel_metallic;
	SPECULAR = panel_specular;
	ROUGHNESS = panel_roughness;
	CLEARCOAT = panel_clearcoat;
	CLEARCOAT_ROUGHNESS = panel_clearcoat_roughness;
	EMISSION = panel_emission_enabled ? panel_emission.rgb * panel_emission_energy : vec3(0.0);
}
