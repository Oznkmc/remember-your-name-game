shader_type spatial;
// Ortak banyonun camı: çekiçlenmiş buzlu cam, kenarı kireç ve kir, silinmemiş parmak izleri, köşesi çatlak. Işık içerideki tek ampulden.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float isik = 1.0;
uniform vec3 renk : source_color = vec3(0.81, 0.83, 0.65);
uniform float yayik = 0.0; // 1: dışarıdan gelen düz ışık
uniform vec2 yari = vec2(0.325);
varying vec3 yer;
void vertex() { yer = VERTEX; }
float hucre(vec2 p, out vec2 yon) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float m = 9.0;
	yon = vec2(0.0);
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y));
		vec2 h = fract(sin(vec2(dot(i + g, vec2(127.1, 311.7)), dot(i + g, vec2(269.5, 183.3)))) * 43758.5);
		vec2 r = g + h - f;
		float d = dot(r, r);
		if (d < m) { m = d; yon = r; }
	}
	return sqrt(m);
}
void fragment() {
	vec2 p = yer.xy;
	vec2 y;
	float h = hucre(p * 95.0, y);
	float uz = smoothstep(1.2, 3.0, -VERTEX.z);
	vec2 k = y * (1.0 - uz * 0.8);
	float n1 = texture(gurultu, p * 1.3 + 0.2).r;
	float n2 = texture(gurultu, p * 6.0).r;
	float ak = texture(gurultu, vec2(p.x * 7.0, p.y * 0.5)).r;
	// arkadaki ampul: her tümsek onu başka yerde gösterir
	vec2 b = p + k * 0.075 - vec2(0.10, 0.16);
	float parla = mix(0.055 + 0.75 * exp(-dot(b, b) * 42.0) + 0.17 * exp(-dot(b, b) * 6.0), 0.34 + 0.16 * n1, yayik);
	parla *= 0.80 + 0.35 * dot(k, vec2(0.5, 0.8)) + 0.2 * (0.5 - h);
	float kenar = min(yari.x - abs(p.x), yari.y - abs(p.y));
	float kir = (1.0 - smoothstep(0.0, 0.10, kenar + (n2 - 0.5) * 0.05)) * 0.85;
	kir = max(kir, smoothstep(0.55, 1.0, n1) * 0.55);
	kir = max(kir, smoothstep(0.62, 1.0, ak) * smoothstep(-0.35, 0.30, p.y) * 0.60);
	kir = max(kir, (1.0 - smoothstep(-0.30, -0.12, p.y * 0.325 / yari.y + (n2 - 0.5) * 0.10)) * 0.75);
	// alt köşedeki çatlak: üç kol, üstünde sararmış bant
	vec2 c = p + yari;
	float cat = 9.0;
	for (int i = 0; i < 3; i++) {
		float a = 0.42 + float(i) * 0.42;
		vec2 e = vec2(cos(a), sin(a));
		float t = dot(c, e);
		float s = dot(c, vec2(-e.y, e.x)) + (texture(gurultu, vec2(t * 2.0, float(i) * 0.37)).r - 0.5) * 0.020;
		cat = min(cat, abs(s) + step(0.22 + 0.07 * float(i % 2), t));
	}
	float cz = 1.0 - smoothstep(0.0006, 0.0018 + uz * 0.001, cat);
	vec2 q = c - vec2(0.115, 0.115);
	q = vec2(q.x + q.y, q.y - q.x) * 0.7071;
	float bant = step(abs(q.x), 0.013) * step(abs(q.y), 0.085);
	vec3 cam = vec3(0.10, 0.115, 0.10);
	vec3 kr = vec3(0.115, 0.095, 0.062) * (0.6 + 0.7 * n2);
	ALBEDO = mix(cam, kr, kir);
	ALBEDO = mix(ALBEDO, vec3(0.22, 0.23, 0.21), cz * 0.6);
	ALBEDO = mix(ALBEDO, vec3(0.24, 0.17, 0.085) * (0.7 + 0.5 * n2), bant * 0.92);
	EMISSION = renk * parla * isik * (1.0 - kir * 0.72) * (1.0 - cz * 0.6) * (1.0 - bant * 0.75);
	ROUGHNESS = mix(0.22, 0.9, max(kir, bant));
	SPECULAR = 0.4;
	NORMAL = normalize(NORMAL + (mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * vec3(k * 0.45, 0.0)) * (1.0 - max(kir * 0.6, bant)));
}
