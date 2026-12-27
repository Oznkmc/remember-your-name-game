shader_type spatial;
render_mode specular_schlick_ggx;
// Eski ayna: yansıma, üstünde kir (elle silinir) ve buğu.
uniform sampler2D yansima : filter_linear, repeat_disable;
uniform sampler2D kir : filter_linear, repeat_disable;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform float bugu = 0.0;
uniform float canli = 1.0;    // uzaktayken yansıma sönükleşir
uniform float en_boy = 0.6;
vec3 al(vec2 u) { return texture(yansima, vec2(1.0 - u.x, u.y)).rgb; }
void fragment() {
	vec2 m = (UV - 0.5) * vec2(0.44, 0.68);                                 // metre; üstü kemerli cam
	if (m.y < -0.19 && length((m - vec2(0.0, -0.19)) / vec2(0.222, 0.155)) > 1.0) { discard; }
	vec2 k = vec2(UV.x * en_boy, UV.y);
	float g1 = texture(gurultu, k * 1.3).r; float g2 = texture(gurultu, k * 5.1 + 0.3).r; float g3 = texture(gurultu, k * vec2(19.0, 2.6)).r;
	float kenar = smoothstep(0.32, 0.52, length((UV - 0.5) * vec2(0.86, 0.90)));
	float d = texture(kir, UV).r;
	float toz = clamp(d * (0.62 + 0.45 * g1 + 0.25 * (g2 - 0.5)), 0.0, 0.93);
	float iz = (1.0 - d) * smoothstep(0.55, 0.9, g3) * 0.07;               // bezin bıraktığı izler
	float b = bugu * smoothstep(0.42 + 0.1 * (g1 - 0.5), 0.10, length((UV - vec2(0.5, 0.45)) * vec2(0.8, 1.0)));
	float ortu = clamp(max(toz, b * 0.86) + iz + kenar * 0.18, 0.0, 0.95);
	float r = 0.0015 + 0.030 * max(toz * 0.8, b);
	vec3 c = al(UV);
	if (r > 0.004) {
		c *= 0.12;
		for (int i = 0; i < 11; i++) {
			float a = float(i) * 2.4; float u = sqrt((float(i) + 0.5) / 11.0);
			c += al(UV + vec2(cos(a) / en_boy, sin(a)) * u * r) * 0.08;
		}
	}
	// sırı dökülmüş yerler: kenardan içeri kararır
	float dok = smoothstep(0.80, 0.92, g1 * 0.50 + g2 * 0.30 + kenar * 0.45);
	c *= vec3(0.86, 0.90, 0.87) * canli;
	ALBEDO = mix(mix(vec3(0.17, 0.155, 0.13), vec3(0.44, 0.47, 0.50), b / max(b + toz, 0.001)) * (0.8 + 0.4 * g2) * ortu, vec3(0.035, 0.028, 0.022), dok);
	EMISSION = c * (1.0 - ortu) * (1.0 - dok * 0.93);
	ROUGHNESS = mix(0.12, 0.85, ortu);
	SPECULAR = 0.35;
}
