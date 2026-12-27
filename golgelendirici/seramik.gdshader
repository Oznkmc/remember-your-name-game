shader_type spatial;
render_mode cull_disabled;
// Eski sıhhi seramik: sararmış sır, kılcal çatlak, kopmuş kenar, pas ve kireç izi. COLOR.r leke miktarıdır.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 renk : source_color = vec3(0.70, 0.68, 0.60);
varying vec3 yer;
varying vec3 yn;
void vertex() { yer = VERTEX; yn = NORMAL; }
float nz(vec3 p, vec3 a) { return texture(gurultu, p.zy).r * a.x + texture(gurultu, p.xz + 0.31).r * a.y + texture(gurultu, p.xy + 0.67).r * a.z; }
void fragment() {
	vec3 a = pow(abs(normalize(yn)), vec3(5.0));
	a /= a.x + a.y + a.z;
	float n1 = nz(yer * 1.1, a);
	float n2 = nz(yer * 4.3 + 0.2, a);
	float n3 = nz(yer * 15.0, a);
	vec3 c = renk * (0.86 + 0.18 * n2);
	c = mix(c, c * vec3(1.0, 0.90, 0.68), smoothstep(0.3, 1.0, n1) * 0.7);
	float ct = nz(yer * 9.0 + 0.4, a);
	float sir = (1.0 - smoothstep(0.0, 0.016, abs(ct - 0.5))) * (1.0 - smoothstep(0.8, 2.2, -VERTEX.z));
	c *= 1.0 - 0.38 * sir * (0.4 + n1);
	float ak = texture(gurultu, vec2((yer.x + yer.z) * 5.0, yer.y * 0.35)).r;
	float l = COLOR.r * (1.0 - COLOR.g); // renksiz örgüler beyaz gelir: leke yok
	c = mix(c, vec3(0.27, 0.135, 0.045) * (0.6 + 0.6 * n3), smoothstep(0.35, 1.0, l * (0.55 + 0.75 * mix(ak, n2, a.y)) + l * 0.15) * 0.92);
	c *= mix(vec3(1.0), vec3(0.62, 0.50, 0.34), smoothstep(0.62, 0.95, ak) * 0.45 * (1.0 - a.y));
	c *= mix(0.45, 1.0, smoothstep(0.0, 0.16, yer.y + (n2 - 0.5) * 0.1));
	float kop = smoothstep(0.815, 0.83, n1 * 0.35 + n2 * 0.40 + n3 * 0.25);
	c = mix(c, vec3(0.10, 0.075, 0.055), kop);
	ALBEDO = c;
	ROUGHNESS = mix(0.10 + 0.22 * n2 * n1 + l * 0.35, 0.9, kop);
	SPECULAR = 0.55;
}
