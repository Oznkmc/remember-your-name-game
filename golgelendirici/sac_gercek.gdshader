shader_type spatial;
render_mode cull_disabled;
// Saç, sakal, kaş, kirpik kartları. Doku renksizdir, renk menüden gelir.
uniform sampler2D d : filter_linear_mipmap_anisotropic;
uniform vec3 renk : source_color = vec3(0.1);
uniform float esik = 0.3;
uniform float parlak = 1.0;
uniform float sik = 1.6;   // uzaktan seyrelmesin
varying vec3 tel;
varying float ton;
void fragment() {
	vec3 as = (VIEW_MATRIX * vec4(0.0, -1.0, 0.0, 0.0)).xyz; // iki yarının parıltısı ortada kopmasın
	tel = normalize(BINORMAL * (dot(BINORMAL, as) < 0.0 ? -1.0 : 1.0) + as * 0.25);
	vec4 t = texture(d, UV);
	ton = smoothstep(0.35, 0.85, t.r); // yalnız öndeki teller parlar
	float a = clamp(t.a * sik, 0.0, 1.0);
	ALPHA = a;
	ALPHA_SCISSOR_THRESHOLD = esik;
	vec3 c = renk * mix(0.35, 1.9, t.r);
	ALBEDO = c + vec3(0.010) * t.r;
	NORMAL = normalize(dot(NORMAL, VIEW) < 0.0 ? -NORMAL : NORMAL); // kart hangi yana dönükse bize bakan yüzü aydınlanır
	ROUGHNESS = 0.55;
	SPECULAR = 0.12;
}
// telin boyunca değil, enine parlar
void light() {
	float n = clamp(dot(NORMAL, LIGHT) * 0.8 + 0.2, 0.0, 1.0) * 0.75; // teller birbirini gölgeler
	DIFFUSE_LIGHT += n * ATTENUATION * LIGHT_COLOR / PI;
	vec3 h = normalize(LIGHT + VIEW); float th = dot(tel, h);
	float s = pow(sqrt(max(1.0 - th * th, 0.0)), 90.0) * smoothstep(-0.1, 0.4, dot(NORMAL, LIGHT));
	SPECULAR_LIGHT += (vec3(0.012) + ALBEDO * 0.45) * s * ton * parlak * ATTENUATION * LIGHT_COLOR / PI;
}
