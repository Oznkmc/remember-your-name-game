shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, unshaded, fog_disabled;
// Yanan uçtan yükselen ince duman şeridi. UV.x en, UV.y yaş; COLOR.a yoğunluk.
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform float isik = 0.5;
void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float n = texture(gurultu, vec2(UV.x * 0.10, UV2.y * 0.9)).r;
	float ic = exp(-x * x * 5.0) * 0.55;
	float kenar = exp(-pow((x - 0.62) * 5.0, 2.0)) * smoothstep(0.15, 0.6, UV.y) * 0.75; // açılan şeridin kıvrılan kenarı
	float m = (ic + kenar) * (0.65 + 0.7 * n) * (1.0 - smoothstep(0.78, 1.0, x));
	ALBEDO = COLOR.rgb * isik;
	ALPHA = clamp(COLOR.a * m, 0.0, 1.0) * smoothstep(0.05, 0.16, -VERTEX.z);
}
