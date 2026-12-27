shader_type spatial;
render_mode cull_disabled;
// Giyilen kumaş: doku, bedenin duruşuna değil kumaşın dikildiği hâle oturur (yer UV+UV2.x, yön COLOR), kayıp yüzmez.
uniform sampler2D d_renk : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D d_norm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D d_arm : filter_linear_mipmap, repeat_enable;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform vec3 boya : source_color = vec3(1.0);
uniform float gri = 1.0;
uniform float kazanc = 1.0;
uniform float metre = 0.27;
uniform float derin = 1.0;
uniform float tuy = 0.25;
uniform float puruz_alt = 0.6;
uniform float aynasal = 0.25;
varying vec3 p;
varying vec3 pn;
void vertex() { p = vec3(UV, UV2.x); pn = COLOR.rgb * 2.0 - 1.0; }
vec3 egim(vec2 u, vec3 yer, vec3 n, float g) {
	vec3 dx = dFdx(yer); vec3 dy = dFdy(yer); vec2 ux = dFdx(u); vec2 uy = dFdy(u);
	vec3 a = cross(dy, n); vec3 b = cross(n, dx);
	vec3 t = a * ux.x + b * uy.x; vec3 c = a * ux.y + b * uy.y;
	float s = inversesqrt(max(max(dot(t, t), dot(c, c)), 1e-20));
	vec2 m = texture(d_norm, u).xy * 2.0 - 1.0;
	return (t * s * m.x - c * s * m.y) * g;
}
void fragment() {
	vec3 w = pow(abs(normalize(pn)), vec3(6.0)); w /= w.x + w.y + w.z;
	vec2 ux = vec2(p.z, -p.y) / metre; vec2 uy = p.xz / metre; vec2 uz = vec2(p.x, -p.y) / metre;
	vec3 c = texture(d_renk, ux).rgb * w.x + texture(d_renk, uy).rgb * w.y + texture(d_renk, uz).rgb * w.z;
	vec3 r = texture(d_arm, ux).rgb * w.x + texture(d_arm, uy).rgb * w.y + texture(d_arm, uz).rgb * w.z;
	c = mix(c, vec3(dot(c, vec3(0.3, 0.5, 0.2))), gri) * boya * kazanc;
	float l = texture(gurultu, p.xy * 1.7 + p.z).r;
	c *= 0.82 + 0.36 * l;
	c *= mix(0.62, 1.0, smoothstep(0.0, 1.0, UV2.y));
	vec3 n = normalize(NORMAL);
	NORMAL = normalize(n + egim(ux, VERTEX, n, derin * w.x) + egim(uy, VERTEX, n, derin * w.y) + egim(uz, VERTEX, n, derin * w.z));
	float k = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = c * (1.0 + tuy * 2.0 * k);
	ROUGHNESS = clamp(r.g * 1.05, puruz_alt, 1.0);
	SPECULAR = aynasal;
	AO = UV2.y * r.r;
	AO_LIGHT_AFFECT = 0.35;
}
