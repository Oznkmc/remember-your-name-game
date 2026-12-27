shader_type spatial;
render_mode specular_disabled;
uniform vec3 iris : source_color = vec3(0.35, 0.42, 0.45);
uniform vec2 bakis = vec2(0.0);

void fragment() {
	vec2 u = UV - bakis;
	float r = length(u);
	vec3 c = vec3(0.70, 0.68, 0.63);
	c = mix(c, vec3(0.62, 0.40, 0.36), smoothstep(0.62, 1.0, r) * 0.5);
	vec3 ir = iris * (0.65 + 0.6 * smoothstep(0.25, -0.35, u.y));
	c = mix(ir, c, smoothstep(0.47, 0.50, r));
	c = mix(c, iris * 0.18, smoothstep(0.38, 0.43, r) * (1.0 - smoothstep(0.49, 0.52, r)));
	c = mix(vec3(0.012), c, smoothstep(0.19, 0.22, r));
	float ust = smoothstep(0.62, 0.10, UV.y);
	ALBEDO = c * mix(0.45, 1.0, ust);
	float p = 1.0 - smoothstep(0.085, 0.11, length(u - vec2(-0.15, 0.17)));
	EMISSION = vec3(0.75) * p;
	ROUGHNESS = 1.0;
}

void light() {
	float n = smoothstep(-0.2, 0.2, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * n * ATTENUATION;
}
