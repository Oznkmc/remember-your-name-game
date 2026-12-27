shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, unshaded, fog_disabled;
// Üflenen sigara dumanı. Yumak yaşlandıkça kenarından yenir, tel tel açılır; üstten ışık alır.
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform sampler2D derinlik : hint_depth_texture, filter_nearest;
uniform float isik = 0.5;
uniform float yakin_a = 0.05;
uniform float yakin_b = 0.35;
varying float yas;
varying float th;
void vertex() { yas = INSTANCE_CUSTOM.y; th = fract(float(INSTANCE_ID) * 0.6180339); }
float yogun(vec2 u, float r) {
	vec2 k = u * 0.11 + vec2(th * 7.3, th * 3.1);
	vec2 b = texture(gurultu, k * 0.7 + TIME * 0.010).rg - 0.5;
	k += b * (0.05 + 0.12 * yas);
	float n = texture(gurultu, k).r * 0.70 + texture(gurultu, k * 2.1 + 0.31).r * 0.30;
	float kabuk = 1.0 - smoothstep(0.0, 1.0, r);
	return smoothstep(0.0, 0.75 + 0.25 * yas, kabuk * (0.62 + 0.95 * n) - mix(0.10, 0.42, yas) * (1.25 - n)) * smoothstep(1.0, 0.6, r);
}
void fragment() {
	float a = th * 6.283 + (th - 0.5) * yas * 1.6;
	mat2 d = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	vec2 u = d * (UV - 0.5);
	float r = length(u) * 2.0;
	if (r > 0.98) { discard; }
	float m = yogun(u, r);
	vec2 l = d * vec2(0.03, -0.075);
	float ust = yogun(u + l, length(u + l) * 2.0);
	float g = clamp(0.92 + 0.75 * (m - ust), 0.45, 1.5);
	ALBEDO = COLOR.rgb * isik * g;
	vec4 p = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(derinlik, SCREEN_UV).r, 1.0);
	float ara = VERTEX.z - p.z / p.w; // duvara, masaya bıçak gibi girmesin
	ALPHA = clamp(COLOR.a * m, 0.0, 1.0) * smoothstep(yakin_a, yakin_b, -VERTEX.z) * smoothstep(0.0, 0.14, ara);
}
