shader_type spatial;
render_mode cull_disabled;
// Muşamba duş perdesi: sararmış, eteği küflü, ışığı geçirir.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 renk : source_color = vec3(0.53, 0.56, 0.52);
void fragment() {
	vec2 u = UV * vec2(2.6, 1.8);
	float n1 = texture(gurultu, u * 0.5).r;
	float n2 = texture(gurultu, u * 2.3 + 0.3).r;
	float n3 = texture(gurultu, mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * u * 4.7).r;
	float ak = texture(gurultu, vec2(u.x * 3.0, u.y * 0.2)).r;
	vec3 c = renk * (0.80 + 0.30 * n2);
	c = mix(c, c * vec3(0.94, 0.88, 0.74), smoothstep(0.4, 1.0, n1));
	vec2 b = fract(UV * vec2(9.0, 13.0) + vec2(0.0, 0.5 * mod(floor(UV.x * 9.0), 2.0))) - 0.5; // solmuş benek deseni
	c = mix(c, vec3(0.16, 0.24, 0.23), (1.0 - smoothstep(0.13, 0.17, length(b))) * 0.5 * n1);
	c *= mix(vec3(1.0), vec3(0.78, 0.70, 0.56), smoothstep(0.55, 1.0, ak));
	float kuf = smoothstep(0.42, 0.95, n3 * 0.35 + n2 * 0.25 + smoothstep(0.45, 1.0, UV.y) * 0.55);
	c = mix(c, vec3(0.028, 0.032, 0.024), kuf * 0.9);
	ALBEDO = c;
	BACKLIGHT = c * 0.35 * (1.0 - kuf);
	ROUGHNESS = 0.58 + 0.35 * kuf;
	SPECULAR = 0.4;
}
