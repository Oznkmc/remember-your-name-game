shader_type spatial;
// Eski duvar: duvar kâğıdı yer yer kalkmış, altından sıva çıkmış, tavandan nem inmiş.
uniform sampler2D k_renk : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D k_norm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D k_arm : filter_linear_mipmap, repeat_enable;
uniform sampler2D s_renk : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s_norm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s_arm : filter_linear_mipmap, repeat_enable;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform vec3 boya : source_color = vec3(0.42, 0.50, 0.44);
uniform float yirtik = 0.60;
uniform float tavan = 2.85;
uniform float taban = 0.0;   // döşemenin yüksekliği
uniform float kuyu = 0.0;    // 1: merdiven kovası, kat çizgisi yok
varying vec3 dunya;
varying vec3 dn;
void vertex() {
	dunya = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	dn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 t = abs(dn.x) > 0.5 ? vec3(0.0, 0.0, -sign(dn.x)) : vec3(abs(dn.z) > 0.5 ? sign(dn.z) : 1.0, 0.0, 0.0);
	mat3 ters = transpose(mat3(MODEL_MATRIX));
	TANGENT = normalize(ters * t);
	BINORMAL = normalize(ters * (abs(dn.y) > 0.5 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0)));
}
void fragment() {
	vec2 u = abs(dn.x) > 0.5 ? vec2(-sign(dn.x) * dunya.z, -dunya.y) : (abs(dn.y) > 0.5 ? dunya.xz : vec2(sign(dn.z) * dunya.x, -dunya.y));
	vec2 a = u / 2.5;
	vec2 b = u / 1.8;
	float n = texture(gurultu, u * 0.16 + 0.37).r * 0.62 + texture(gurultu, u * 0.71).r * 0.28 + texture(gurultu, u * 3.1).r * 0.10;
	float yuk = mix(clamp((dunya.y - taban) / tavan, 0.0, 1.0), 0.45, kuyu);
	float m = n + smoothstep(0.80, 1.0, yuk) * 0.10;
	float y = smoothstep(yirtik, yirtik + 0.012, m);
	float kenar = smoothstep(yirtik - 0.035, yirtik, m) * (1.0 - y);
	vec3 kr = texture(k_renk, a).rgb;
	float gri = dot(kr, vec3(0.33)) * 2.3;
	// solmuş desen: ince çizgi ve sıralı küçük motif
	float serit = smoothstep(0.42, 0.46, abs(fract(u.x / 0.21) - 0.5));
	vec2 h = vec2(fract(u.x / 0.21) - 0.5, fract(u.y / 0.26 + 0.5 * mod(floor(u.x / 0.21), 2.0)) - 0.5);
	float dal = 1.0 - smoothstep(0.02, 0.05, abs(length(h * vec2(1.0, 1.5)) - 0.17 - 0.05 * sin(atan(h.y, h.x) * 4.0)));
	vec3 kagit = boya * gri * (1.0 - 0.20 * serit) * (1.0 - 0.17 * dal);
	kagit = mix(kagit, kr * 0.95, 0.35);
	vec3 siva = texture(s_renk, b).rgb * vec3(0.72, 0.68, 0.62);
	vec3 c = mix(kagit, siva, y);
	c *= 1.0 - kenar * 0.35;
	c = mix(c, c * 1.35, smoothstep(yirtik - 0.012, yirtik, m) * (1.0 - y) * 0.6);
	// nem ve is
	float nem = smoothstep(0.47, 0.70, texture(gurultu, vec2(u.x * 0.23, u.y * 0.09) + 0.11).r + smoothstep(0.60, 1.0, yuk) * 0.22);
	c *= mix(vec3(1.0), vec3(0.56, 0.50, 0.42), nem * 0.75);
	c *= mix(0.70, 1.0, smoothstep(0.0, 0.10, yuk));
	ALBEDO = c;
	vec3 ka = texture(k_arm, a).rgb;
	vec3 sa = texture(s_arm, b).rgb;
	AO = mix(ka.r, sa.r, y);
	ROUGHNESS = clamp(mix(ka.g, sa.g, y) - nem * 0.22, 0.25, 1.0);
	SPECULAR = 0.4;
	vec3 nk = mix(texture(k_norm, a).rgb, texture(s_norm, b).rgb, y);
	float e = 0.02;
	NORMAL_MAP = nk;
	NORMAL_MAP_DEPTH = mix(1.0, 1.5, max(y, kenar));
}
