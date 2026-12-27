shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
// Yüzeye sinmiş izler. tur 0: su lekesi, 1: yürünmekten aşınmış tahta, 2: ıslaklık, 3: örümcek ağı, 4: tebeşir, 5: yağ ve is
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform int tur = 0;
uniform vec2 boy = vec2(1.0);
uniform float tohum = 0.0;
uniform float guc = 1.0;
void fragment() {
	vec2 m = UV * boy;
	vec2 p = UV * 2.0 - 1.0;
	float g1 = texture(gurultu, m * 0.45 + tohum).r;
	float g2 = texture(gurultu, m * 1.7 + tohum * 1.7).r;
	float g3 = texture(gurultu, m * 6.0 + tohum).g;
	float r = length(p) + (g1 - 0.5) * 0.75 + (g2 - 0.5) * 0.22;
	vec3 c = vec3(0.0);
	float a = 0.0;
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
	if (tur == 0) { // kuruyup yeniden ıslanan suyun iç içe halkaları
		float dis = smoothstep(0.80, 0.74, r);
		float h1 = smoothstep(0.62, 0.79, r) * dis;
		float h2 = smoothstep(0.40, 0.52, r) * smoothstep(0.56, 0.52, r);
		float ic = smoothstep(0.34, 0.05, r);
		c = mix(vec3(0.16, 0.10, 0.045), vec3(0.030, 0.026, 0.018), ic);
		a = clamp(dis * 0.30 + h1 * 0.42 + h2 * 0.34 + ic * 0.62, 0.0, 0.86) * (0.75 + 0.35 * g2);
		ROUGHNESS = mix(0.95, 0.35, ic * guc);
	} else if (tur == 1) {
		float en = smoothstep(1.0, 0.25, abs(p.y) + (g1 - 0.5) * 0.9);
		float uz = smoothstep(1.0, 0.45, abs(p.x));
		ROUGHNESS = 0.80;
		a = en * uz * (0.55 + 0.45 * g2) * (0.7 + 0.5 * g3) * 0.34;
		c = vec3(0.105, 0.072, 0.048);
	} else if (tur == 2) {
		a = smoothstep(0.80, 0.60, r) * 0.62;
		c = vec3(0.012, 0.010, 0.008);
		ROUGHNESS = 0.08 + 0.10 * g2;
		SPECULAR = 0.5;
	} else if (tur == 3) { // köşeye gerilmiş ağ: köşe UV'nin sıfırı
		vec2 q = UV;
		float d = length(q);
		float aci = atan(q.y, q.x) / 1.5708;
		float w = fwidth(aci) + 0.0001;
		float n = 9.0;
		float s1 = abs(fract(aci * n + (g1 - 0.5) * 0.8) - 0.5) / n;
		float isin = 1.0 - smoothstep(0.0, w * 0.9 + 0.0014 / max(d, 0.08), abs(0.5 / n - s1));
		float sark = 0.05 * (1.0 - pow(abs(fract(aci * n + (g1 - 0.5) * 0.8) - 0.5) * 2.0, 2.0));
		float dd = (d + sark + (g2 - 0.5) * 0.05) * 12.0;
		float hal = (1.0 - smoothstep(0.02, 0.06 + fwidth(dd), abs(fract(dd) - 0.5))) * step(0.36, g1 + 0.12);
		float kenar = smoothstep(0.96, 0.70, d + (g1 - 0.5) * 0.5);
		a = clamp(isin * 0.34 + hal * 0.22 + 0.05 * g2, 0.0, 1.0) * kenar * 0.75;
		c = vec3(0.34, 0.33, 0.30);
	} else if (tur == 4) { // tebeşir: kâğıdın çukurlarında yer yer tutmaz
		float kn = smoothstep(1.0, 0.45, abs(p.y));
		float tane = texture(gurultu, vec2(UV.x * 0.9, UV.y * 0.05) + tohum).g;
		float ince = texture(gurultu, vec2(UV.x * 0.13, tohum)).r;
		a = kn * smoothstep(0.18, 0.62, tane + (ince - 0.5) * 0.5) * 0.86;
		c = vec3(0.60, 0.585, 0.54);
	} else {
		float dik = smoothstep(1.0, 0.1, UV.y) * 0.35 + 0.65;
		a = smoothstep(0.95, 0.15, r) * 0.55 * dik * (0.55 + 0.6 * g2);
		c = vec3(0.055, 0.036, 0.016);
		ROUGHNESS = 0.42;
	}
	ALBEDO = c;
	ALPHA = clamp(a * guc, 0.0, 1.0);
}
