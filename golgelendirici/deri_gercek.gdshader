shader_type spatial;
// Yüz derisi. maske: r sakal bölgesi, g saç dibi, b yara, a kıl noktaları. COLOR.r çukurların gölgesi.
uniform sampler2D d_renk : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D d_norm : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D d_maske : filter_linear_mipmap_anisotropic;
uniform vec3 boya = vec3(1.0);
uniform vec3 kil_rengi : source_color = vec3(0.1);
uniform float sakal = 0.12;
uniform float sac = 0.0;
uniform float yara = 0.0;
uniform float derin = 1.0;
void fragment() {
	vec4 m = texture(d_maske, UV);
	vec3 c = texture(d_renk, UV).rgb * boya;
	float s = m.r * sakal; float g = m.g * sac;
	float k = clamp(s + g, 0.0, 1.0);
	c = mix(c, c * vec3(0.72, 0.74, 0.80), k * 0.7);
	c = mix(c, kil_rengi, k * mix(0.42, 0.80, m.a));
	c = mix(c, vec3(0.62, 0.40, 0.36) * boya, m.b * yara * 0.75);
	float o = COLOR.r;
	c *= mix(vec3(0.42, 0.20, 0.16), vec3(1.0), smoothstep(0.0, 0.75, o));
	ALBEDO = c;
	NORMAL_MAP = texture(d_norm, UV).rgb;
	NORMAL_MAP_DEPTH = derin;
	ROUGHNESS = mix(0.60, 0.74, k) - m.b * yara * 0.12;
	SPECULAR = 0.42;
	AO = o; AO_LIGHT_AFFECT = 0.5;
}
// deri ışığı biraz içinden geçirir: gölgeye dönüş kızarır
void light() {
	float n = dot(NORMAL, LIGHT);
	vec3 y = clamp((vec3(n) + vec3(0.34, 0.14, 0.09)) / (vec3(1.0) + vec3(0.34, 0.14, 0.09)), 0.0, 1.0);
	DIFFUSE_LIGHT += y * y * mix(1.0, 1.15, step(0.0, n)) * ATTENUATION * LIGHT_COLOR / PI;
	vec3 h = normalize(LIGHT + VIEW); float nh = max(dot(NORMAL, h), 0.0);
	float f = 0.028 + 0.972 * pow(1.0 - max(dot(VIEW, h), 0.0), 5.0);
	float p = mix(90.0, 14.0, ROUGHNESS);
	SPECULAR_LIGHT += pow(nh, p) * (p + 2.0) / 8.0 / PI * f * max(n, 0.0) * ATTENUATION * LIGHT_COLOR * 1.4;
}
