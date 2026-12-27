shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled;
uniform vec4 renk : source_color = vec4(0.72, 0.72, 0.75, 0.75);
void fragment() {
	vec2 u = UV - 0.5;
	float r = length(u) + 0.035 * sin(atan(u.y, u.x) * 2.0 + 1.0) + 0.012 * sin(atan(u.y, u.x) * 5.0);
	ALBEDO = renk.rgb;
	float yakin = smoothstep(1.3, 2.4, -VERTEX.z);
	ALPHA = renk.a * (1.0 - smoothstep(0.30, 0.42, r)) * yakin;
}
