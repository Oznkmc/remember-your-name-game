shader_type spatial;
render_mode cull_disabled;
// Kapitone kadife: düğmelerle çekilmiş baklava dolgular. El ve omuz değen yerin havı yatmış, bazı düğmeler kopmuş, dikişten içi görünür.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 boya : source_color = vec3(0.33, 0.11, 0.14);
uniform vec2 olcu = vec2(0.24, 0.30);
uniform float kabarik = 0.030;
uniform float eski = 1.0;
varying vec2 m;
varying vec3 sag;
varying vec3 yuz;

float rast(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float kab(vec2 p) { // 0 dikişte, 1 baklavanın göbeğinde
	vec2 q = vec2(p.x / olcu.x + p.y / olcu.y, p.x / olcu.x - p.y / olcu.y);
	float s = abs(sin(PI * q.x) * sin(PI * q.y));
	vec2 k = abs(q - round(q));
	float dugme = 1.0 - exp(-dot(k, k) / 0.012);
	return pow(s + 0.0008, 0.42) * 0.78 + dugme * 0.22;
}
void vertex() {
	m = UV;
	VERTEX += NORMAL * kabarik * kab(m);
	sag = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(TANGENT, 0.0)).xyz);
	yuz = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	float e = 0.004;
	float h = kab(m);
	vec2 g = vec2(kab(m + vec2(e, 0.0)) - h, kab(m + vec2(0.0, e)) - h) * kabarik / e;
	float n1 = texture(gurultu, m * 0.31 + 0.2).r;
	float n2 = texture(gurultu, m * 1.7).r;
	float n3 = texture(gurultu, m * vec2(9.0, 7.0)).r;
	g += vec2(n2 - 0.5, texture(gurultu, m * 1.7 + 0.5).r - 0.5) * 0.55 * (1.0 - h * 0.5); // dikişe doğru buruşur
	vec3 Yz = normalize(yuz);
	vec3 Sg = normalize(sag - Yz * dot(sag, Yz));
	vec3 Yk = cross(Yz, Sg);
	NORMAL = normalize(Yz - Sg * clamp(g.x, -1.6, 1.6) - Yk * clamp(g.y, -1.6, 1.6));
	// düğme
	vec2 q = vec2(m.x / olcu.x + m.y / olcu.y, m.x / olcu.x - m.y / olcu.y);
	vec2 no = round(q);
	vec2 mer = vec2((no.x + no.y) * 0.5 * olcu.x, (no.x - no.y) * 0.5 * olcu.y);
	float r = length(m - mer);
	float kopuk = step(0.84, rast(no)) * eski;
	float dg = (1.0 - smoothstep(0.0105, 0.0120, r)) * (1.0 - kopuk);
	float delik = (1.0 - smoothstep(0.006, 0.013, r + (n3 - 0.5) * 0.006)) * kopuk;
	float asin = smoothstep(0.52, 0.74, n1 * 0.6 + n2 * 0.4 + exp(-pow((m.y - 0.95) / 0.22, 2.0)) * 0.14) * smoothstep(0.55, 0.95, h) * eski;
	vec3 c = boya * (0.70 + 0.55 * n2) * mix(0.42, 1.0, smoothstep(0.0, 0.55, h));
	c = mix(c, boya * 1.35 + vec3(0.055, 0.045, 0.035), asin * 0.55);
	float yirt = smoothstep(0.835, 0.85, n1 * 0.55 + n2 * 0.35 + n3 * 0.16) * eski; // yırtıktan çıkan pamuk
	c = mix(c, vec3(0.34, 0.29, 0.20) * (0.6 + 0.7 * n3), yirt);
	c *= mix(0.50, 1.0, smoothstep(0.10, 0.42, m.y + (n2 - 0.5) * 0.25)); // etekte kir
	c = mix(c, vec3(0.19, 0.12, 0.09) * (0.5 + n2), smoothstep(0.62, 0.80, texture(gurultu, vec2(m.x * 0.55, m.y * 0.10) + 0.7).r) * 0.55 * eski); // akmış su
	c = mix(c, boya * 0.75 + 0.015, dg);
	c = mix(c, vec3(0.012), delik);
	ALBEDO = c;
	ROUGHNESS = mix(0.94, 0.62, dg);
	SPECULAR = mix(0.12, 0.4, dg);
	float kn = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO += boya * kn * 0.85 * (1.0 - asin) * (1.0 - yirt); // hav, yandan bakınca ağarır
	AO = mix(0.35, 1.0, smoothstep(0.0, 0.6, h));
	AO_LIGHT_AFFECT = 0.5;
}
