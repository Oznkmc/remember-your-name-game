shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Asılı bez: üst kenarından tutulur, rüzgârla dalgalanır.
uniform vec3 renk : source_color = vec3(0.6);
uniform float ruzgar = 0.12;
void vertex() {
	vec3 d = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float s = clamp(UV.y, 0.0, 1.0);
	float w = sin(TIME * 1.7 + d.x * 2.1 + d.z * 1.3) + 0.5 * sin(TIME * 2.9 + d.x * 5.0 + s * 3.0);
	VERTEX.z += w * ruzgar * s;
	VERTEX.z += sin(UV.x * 18.0) * 0.015 * s;
}
void fragment() {
	ALBEDO = 0.62 * renk * (0.88 + 0.12 * smoothstep(-0.2, 0.2, sin(UV.x * 18.0)));
	ROUGHNESS = 1.0;
}
void light() {
	float n = abs(dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * (0.45 + 0.55 * smoothstep(0.3, 0.4, n)) * ATTENUATION;
}
