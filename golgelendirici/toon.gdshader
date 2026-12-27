shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// Oyunun ortak çizgi film ışığı. Köşe rengi: R girinti, G sakal, B kızarıklık, A yara izi.

uniform vec3 renk : source_color = vec3(0.6);
uniform vec3 golge_tonu : source_color = vec3(0.36, 0.38, 0.52);
uniform vec3 sakal_rengi : source_color = vec3(0.2);
uniform float kirli_sakal : hint_range(0.0, 1.0) = 0.0;
uniform float ten : hint_range(0.0, 1.0) = 0.0;
uniform float parlak : hint_range(0.0, 1.0) = 0.0;
uniform float kenar_isigi : hint_range(0.0, 1.0) = 0.35;
uniform float murekkep : hint_range(0.0, 1.0) = 0.7;
uniform float kumas : hint_range(0.0, 1.0) = 0.0;   // dokuma, leke ve tarama
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;

void fragment() {
	vec3 c = renk;
	if (ten > 0.5) {
		c = mix(c, c * vec3(1.02, 0.66, 0.60), COLOR.b * 0.55);
		c = mix(c, mix(c, sakal_rengi, 0.62), COLOR.g * kirli_sakal);
		c = mix(c, vec3(0.80, 0.52, 0.47), COLOR.a * 0.75);
	}
	float g = smoothstep(0.22, 0.62, COLOR.r);
	if (kumas > 0.0) {
		vec4 k = texture(gurultu, UV * 1.7);
		float px = length(fwidth(UV));
		float yakin = 1.0 - smoothstep(0.0015, 0.005, px);
		c *= 1.0 - kumas * (0.16 * smoothstep(0.62, 0.65, k.r) + 0.10 * (k.g - 0.5));
		float tr = abs(fract((UV.x + UV.y * 0.7) * 70.0 + k.r) - 0.5) * 2.0;
		float bant = smoothstep(0.30, 0.55, COLOR.r) * (1.0 - smoothstep(0.62, 0.86, COLOR.r));
		c *= 1.0 - kumas * 0.38 * bant * yakin * (1.0 - smoothstep(0.32, 0.32 + px * 160.0, tr));
	}
	c = mix(c * mix(vec3(1.0), golge_tonu * 0.75, murekkep), c, g);
	ALBEDO = c;
	ROUGHNESS = 1.0;
	float f = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	RIM = 0.0;
	EMISSION = c * smoothstep(0.62, 0.72, f) * kenar_isigi * 0.10 * COLOR.r;
}

void light() {
	float n = dot(NORMAL, LIGHT);
	float orta = smoothstep(-0.02, 0.05, n);
	float tam = smoothstep(0.38, 0.46, n);
	float golge = smoothstep(0.15, 0.55, ATTENUATION) * 0.6 + ATTENUATION * 0.4;
	vec3 isik = LIGHT_COLOR / PI;
	DIFFUSE_LIGHT += isik * (orta * 0.55 + tam * 0.45) * golge;
	float s = smoothstep(0.93, 0.955, dot(NORMAL, normalize(LIGHT + VIEW)));
	SPECULAR_LIGHT += isik * s * parlak * golge * 0.35;
}
