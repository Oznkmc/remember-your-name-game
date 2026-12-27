shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled;
// Köşeye süpürülmüş gibi biriken ince toz: köşeden uzaklaştıkça seyrelir.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tohum = 0.0;
void fragment() {
	float d = length(UV * vec2(1.0, 1.0));
	float g = texture(gurultu, UV * 0.8 + tohum).r;
	float i = texture(gurultu, UV * 5.0 + tohum).r;
	ALBEDO = vec3(0.075, 0.064, 0.052) * (0.7 + 0.5 * i);
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
	ALPHA = smoothstep(1.0, 0.1, d + (g - 0.5) * 1.1) * smoothstep(0.25, 0.7, i * 0.6 + g * 0.6) * 0.45;
}
