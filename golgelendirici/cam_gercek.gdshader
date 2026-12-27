shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, shadows_disabled, fog_disabled;
// Soğuk cam: içeriden buğu, kenarda buz çiçeği, yağmurda duran ve akan damlalar.
uniform sampler2D ekran : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform vec2 boy = vec2(0.9, 1.5);
uniform float tohum = 0.0;
uniform float kar = 1.0;
uniform float yagmur = 0.0;
vec2 r2(vec2 p) { vec3 a = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy); }
// damla: xy eğim, z örtü
vec3 duran(vec2 u, float s, float esik) {
	vec2 p = u / s; vec2 z = floor(p); vec2 f = fract(p) - 0.5;
	vec2 r = r2(z + tohum);
	vec2 m = f - (r - 0.5) * 0.6;
	float k = 0.10 + 0.22 * r.x;
	float o = step(esik, r.y) * (1.0 - smoothstep(k * 0.75, k, length(m)));
	return vec3(m / k * o, o);
}
vec3 akan(vec2 u) {
	float w = 0.075; float st = floor(u.x / w); vec2 r = r2(vec2(st, 7.0 + tohum));
	float x = fract(u.x / w) - 0.5 - 0.22 * sin(u.y * 11.0 + r.x * 20.0) * (0.4 + r.y);
	float y = fract(u.y * 0.45 - TIME * (0.035 + 0.10 * r.x) + r.y * 3.0);
	vec2 m = vec2(x * w, (y - 0.86) / 0.45 * 0.5);
	float bas = 1.0 - smoothstep(0.006, 0.009, length(m * vec2(1.0, 0.7)));
	float iz = (1.0 - smoothstep(0.002, 0.005, abs(x * w))) * smoothstep(0.15, 0.85, y) * step(y, 0.86);
	float ac = step(0.35, r.x);
	return vec3(m / 0.009 * bas + vec2(sign(x) * iz * 0.35, 0.0), max(bas, iz * 0.55)) * ac;
}
void fragment() {
	vec2 u = UV * boy;
	vec3 d = duran(u, 0.020, 0.55) + duran(u + 3.7, 0.011, 0.45) * 0.7;
	d += akan(u) * 1.0;
	d *= yagmur;
	vec2 ke = min(UV, 1.0 - UV) * boy;
	float g1 = texture(gurultu, u * 1.3 + tohum).r;
	float g2 = texture(gurultu, u * 6.0 + tohum).r;
	float g3 = texture(gurultu, u * 19.0).r;
	float kn = min(ke.x, ke.y * mix(1.0, 0.55, step(0.5, UV.y)));
	float buz = 1.0 - smoothstep(0.0, 0.04 + 0.16 * g1, kn);
	// buz çiçeği: sırt sırt ince dallar, kenarda dolu, içeri doğru seyrek
	vec2 w = u + (vec2(g1, g2) - 0.5) * 0.10;
	float dal = 1.0 - abs(texture(gurultu, w * vec2(9.0, 5.0)).r * 2.0 - 1.0);
	float ince = 1.0 - abs(texture(gurultu, w * vec2(31.0, 23.0) + 0.3).r * 2.0 - 1.0);
	buz = smoothstep(0.42, 0.80, buz + (pow(dal, 3.0) * 0.45 + pow(ince, 3.0) * 0.30 - 0.18) * smoothstep(0.02, 0.35, buz));
	buz *= mix(1.0, 0.45, yagmur);
	float bugu = smoothstep(0.35, 1.0, UV.y) * 0.45 + 0.12;
	bugu *= 0.6 + 0.8 * g1;
	bugu *= 1.0 - clamp(d.z, 0.0, 1.0);
	float lod = clamp(bugu * 4.2 + buz * 4.0, 0.0, 5.0);
	vec2 kir = d.xy * 0.028 + (vec2(g2, g3) - 0.5) * 0.02 * buz;
	vec3 c = textureLod(ekran, SCREEN_UV + kir * vec2(1.0, -1.0), lod).rgb;
	ALBEDO = vec3(0.50, 0.62, 0.78) * (buz * 0.30 + bugu * 0.06);
	EMISSION = c * (1.0 - buz * 0.45) * mix(vec3(1.0), vec3(0.88, 0.95, 1.0), 0.6) + vec3(0.045, 0.062, 0.095) * buz * (0.6 + 0.8 * ince);
	ROUGHNESS = mix(0.04, 0.6, max(buz, bugu));
	SPECULAR = 0.22;
	NORMAL = normalize(NORMAL + vec3(d.x, -d.y, 0.0) * 0.35);
	// açık kalan yerden arkadaki kar ve yağmur olduğu gibi görünür
	ALPHA = clamp(max(buz * 1.3, max(d.z, smoothstep(0.10, 0.55, bugu))) + 0.12, 0.0, 1.0);
}
