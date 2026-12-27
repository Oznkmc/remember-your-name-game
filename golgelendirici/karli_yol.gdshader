shader_type spatial;
// Islak yol ve üstündeki kar: teker izleri açılmış, kenarda birikmiş, yağmurda sulanmış.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float dolu = 0.0;
varying vec3 d;
void vertex() { d = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float yuk(vec2 p) {
	float n = texture(gurultu, p * 0.045).r * 0.55 + texture(gurultu, p * 0.17 + 0.4).r * 0.30 + texture(gurultu, p * 0.9).r * 0.15;
	float k = 0.0;
	for (int i = 0; i < 4; i++) {
		float z = -6.9 - float(i) * 1.35 - (i > 1 ? 0.5 : 0.0) + 0.10 * sin(p.x * 0.35 + float(i));
		k += 1.0 - smoothstep(0.10, 0.34, abs(p.y - z));
	}
	float kenar = smoothstep(5.0, 6.4, abs(p.y + 9.3) + 2.6);
	return n + kenar * 0.25 - k * 0.30 + dolu;
}
void fragment() {
	vec2 p = d.xz;
	float h = yuk(p);
	float m = smoothstep(0.42, 0.56, h);
	float ince = texture(gurultu, p * 2.7).r;
	vec3 asf = vec3(0.016, 0.017, 0.020) * (0.6 + 0.9 * ince);
	vec3 kar = mix(vec3(0.27, 0.27, 0.29), vec3(0.60, 0.65, 0.74), smoothstep(0.46, 0.72, h)) * (0.86 + 0.24 * ince);
	ALBEDO = mix(asf, kar, m);
	ROUGHNESS = mix(mix(0.10, 0.45, ince), 0.75, m);
	float e = 0.06;
	vec2 g = vec2(yuk(p + vec2(e, 0.0)) - h, yuk(p + vec2(0.0, e)) - h) / e;
	vec3 nd = normalize(vec3(-g.x * 0.55 * m, 1.0, -g.y * 0.55 * m));
	if (abs((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y) > 0.7) { NORMAL = normalize((VIEW_MATRIX * vec4(nd, 0.0)).xyz); }
}
