shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled;
// Akan su: tel tel, hızla inen parlak çizgiler.
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform float sik = 9.0;
uniform float guc = 1.0;
void fragment() {
	vec2 u = UV;
	float t1 = texture(gurultu, vec2(u.x * sik, 0.37)).r;
	float t2 = texture(gurultu, vec2(u.x * sik * 0.7 + 0.2, u.y * 0.35 - TIME * 1.5)).r;
	float t3 = texture(gurultu, vec2(u.x * sik * 1.9, u.y * 0.8 - TIME * 2.3)).r;
	float a = smoothstep(0.50, 0.95, t1) * (0.35 + 0.65 * smoothstep(0.35, 0.9, t2)) + smoothstep(0.80, 1.0, t3) * 0.5;
	ALBEDO = vec3(0.72, 0.78, 0.80);
	EMISSION = vec3(0.05, 0.055, 0.052) * a;
	ROUGHNESS = 0.08;
	ALPHA = clamp(a * 0.26 * guc, 0.0, 0.6);
}
