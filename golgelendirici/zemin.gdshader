shader_type spatial;
render_mode specular_disabled;
// Küllü, ıslak taş zemin ve duvarlar. Dünya konumundan desen üretir, doku dosyası gerekmez.
uniform vec3 renk : source_color = vec3(0.25, 0.26, 0.29);
uniform vec3 kul : source_color = vec3(0.52, 0.52, 0.54);
uniform vec2 tas = vec2(0.42, 0.26);
uniform float kul_miktari = 0.5;
uniform bool duvar = false;
varying vec3 dp;
varying vec3 dn;

float rast(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float gur(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rast(i), rast(i + vec2(1, 0)), f.x), mix(rast(i + vec2(0, 1)), rast(i + vec2(1, 1)), f.x), f.y);
}
void vertex() {
	dp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	dn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec2 u = duvar ? (abs(dn.x) > 0.5 ? dp.zy : dp.xy) : dp.xz;
	vec2 h = u / tas; h.x += 0.5 * mod(floor(h.y), 2.0);
	vec2 k = fract(h);
	float aa = clamp(length(fwidth(h)) * 1.2, 0.02, 0.5);
	float derz = 1.0 - smoothstep(0.03, 0.03 + aa, min(min(k.x, 1.0 - k.x) * tas.x / tas.y, min(k.y, 1.0 - k.y)));
	derz *= 1.0 - smoothstep(0.2, 0.5, aa);
	vec3 c = renk * (0.86 + 0.24 * rast(floor(h)));
	c = mix(c, renk * 0.45, derz * 0.8);
	float g = gur(u * 1.3) * 0.6 + gur(u * 4.0) * 0.4;
	c = mix(c, kul, smoothstep(0.52, 0.60, g) * kul_miktari);
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
void light() {
	float n = smoothstep(0.0, 0.25, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * n * ATTENUATION;
}
