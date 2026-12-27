shader_type spatial;
render_mode blend_mix, depth_draw_never;
// Hazır modellerin üstüne ince kir, dökülme ve su lekesi. material_overlay olarak takılır.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 kir : source_color = vec3(0.13, 0.095, 0.06);
uniform vec3 alt : source_color = vec3(0.30, 0.19, 0.11);
uniform float dokul = 0.0;
uniform float olcek = 1.0;
uniform float taban = 0.0;
varying vec3 yer;
varying vec3 yn;

float nz(vec3 p, vec3 agr) { // üç eksenli gürültü: eğri yüzeyde de çekilme olmaz
	float r = 0.0;
	if (agr.x > 0.02) r += texture(gurultu, p.zy).r * agr.x;
	if (agr.y > 0.02) r += texture(gurultu, p.xz + 0.31).r * agr.y;
	if (agr.z > 0.02) r += texture(gurultu, p.xy + 0.67).r * agr.z;
	return r / max((agr.x > 0.02 ? agr.x : 0.0) + (agr.y > 0.02 ? agr.y : 0.0) + (agr.z > 0.02 ? agr.z : 0.0), 0.001);
}
void vertex() { yer = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; yn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 p = yer * olcek;
	vec3 agr = pow(abs(normalize(yn)), vec3(6.0));
	agr /= agr.x + agr.y + agr.z;
	float n1 = nz(p * 0.8, agr);
	float n2 = nz(p * 3.1 + 0.4, agr);
	float n3 = nz(p * 11.0, agr);
	float d = n1 * 0.40 + n2 * 0.36 + n3 * 0.24;
	float c = smoothstep(0.745, 0.760, d + dokul);
	float a = 0.10 + 0.40 * smoothstep(0.45, 1.0, n1) + 0.35 * (1.0 - smoothstep(0.0, 0.30, yer.y - taban + (n2 - 0.5) * 0.2)) + 0.12 * smoothstep(0.6, 1.0, yn.y);
	ALBEDO = mix(kir * (0.6 + 0.8 * n2), alt * (0.5 + n2), c);
	ALPHA = clamp(max(a * 0.75, c * 0.92), 0.0, 0.94);
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
}
