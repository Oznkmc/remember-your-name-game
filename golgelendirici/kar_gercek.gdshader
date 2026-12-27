shader_type spatial;
render_mode cull_disabled;
// İçeri yağmış kar: taneli, üstü buz tutmuş, kenarı erimiş; tavandan düşen is ve sıva tozu.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 yer;
varying vec3 yn;

float nz(vec3 p, vec3 agr) { // üç eksenli gürültü: eğri yüzeyde de çekilme olmaz
	float r = 0.0;
	if (agr.x > 0.02) r += texture(gurultu, p.zy).r * agr.x;
	if (agr.y > 0.02) r += texture(gurultu, p.xz + 0.31).r * agr.y;
	if (agr.z > 0.02) r += texture(gurultu, p.xy + 0.67).r * agr.z;
	return r / max((agr.x > 0.02 ? agr.x : 0.0) + (agr.y > 0.02 ? agr.y : 0.0) + (agr.z > 0.02 ? agr.z : 0.0), 0.001);
}
void vertex() { yer = VERTEX; yn = NORMAL; }
void fragment() {
	vec3 agr = pow(abs(normalize(yn)), vec3(6.0));
	agr /= agr.x + agr.y + agr.z;
	float n1 = nz(yer * 0.6, agr);
	float n2 = nz(yer * 3.7 + 0.3, agr);
	float n3 = nz(yer * 17.0, agr);
	float n4 = nz(yer * 43.0, agr);
	vec3 c = mix(vec3(0.44, 0.49, 0.57), vec3(0.62, 0.65, 0.70), n2) * (0.72 + 0.42 * n1);
	float is_ = smoothstep(0.62, 0.95, n1 * 0.6 + n2 * 0.4);
	c = mix(c, vec3(0.24, 0.22, 0.20), is_ * 0.50);
	c = mix(c, vec3(0.10, 0.09, 0.08), smoothstep(0.955, 0.975, n3) * 0.55);
	float er = 1.0 - smoothstep(-0.01, 0.05, yer.y + (n2 - 0.5) * 0.03); // yere değen ince kenar sulu
	c = mix(c, vec3(0.20, 0.22, 0.25), er * 0.75);
	ALBEDO = c;
	ROUGHNESS = mix(mix(0.86, 0.48, smoothstep(0.6, 0.9, n1)), 0.18, er);
	SPECULAR = 0.45;
	float h = n2 * 0.010 + n3 * 0.0035 + n4 * 0.0012;
	vec3 dx = dFdx(VERTEX);
	vec3 dy = dFdy(VERTEX);
	vec3 nn = NORMAL;
	vec3 r1 = cross(dy, nn);
	vec3 r2 = cross(nn, dx);
	float det = dot(dx, r1);
	NORMAL = normalize(abs(det) * nn - sign(det) * (dFdx(h) * r1 + dFdy(h) * r2) * (1.0 - smoothstep(3.0, 7.0, -VERTEX.z)));
	float pr = smoothstep(0.80, 0.84, fract(n4 * 7.0 + n3 * 5.0)) * (1.0 - smoothstep(1.0, 3.0, -VERTEX.z)); // tek tük parlayan tane
	ROUGHNESS = mix(ROUGHNESS, 0.15, pr * 0.6);
}
