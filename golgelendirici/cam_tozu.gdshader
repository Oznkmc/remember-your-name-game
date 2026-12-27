shader_type spatial;
// Çerçeve camı: kenarda birikmiş toz, silinirken kalan bez izi, ince çizik; gerisi hafif yansıma.
render_mode blend_mix, depth_draw_never, shadows_disabled;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform vec2 boy = vec2(0.2, 0.13);
uniform float tohum = 0.0;
void fragment() {
	vec2 m = UV * boy;                       // metre
	float a = texture(gurultu, m * 3.1 + tohum).r;
	float b = texture(gurultu, m * 17.0 + tohum * 2.0).r;
	vec2 k = min(UV, 1.0 - UV) * boy;
	float kenar = exp(-min(k.x, k.y) / 0.0075);
	float kose = exp(-length(k) / 0.018);
	float alt = exp(-(1.0 - UV.y) * boy.y / 0.016);
	float toz = kenar * 0.26 + kose * 0.32 + alt * 0.14;
	toz *= 0.45 + 0.9 * a;
	// bez izi: geniş yay
	float r = length(m - vec2(boy.x * 0.1, -boy.y * 0.5));
	float bez = smoothstep(0.52, 0.80, texture(gurultu, vec2(r * 22.0, tohum + atan(m.y, m.x) * 0.10)).r) * 0.030;
	ALBEDO = vec3(0.34, 0.30, 0.24);
	ALPHA = clamp(toz * (0.7 + 0.6 * b) + bez + 0.010, 0.0, 0.62);
	ROUGHNESS = mix(0.10, 0.9, clamp(toz * 2.0, 0.0, 1.0));
	SPECULAR = 0.5;
}
