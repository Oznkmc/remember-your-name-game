shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled;
uniform vec4 renk : source_color = vec4(0.62, 0.70, 0.84, 0.34);
void fragment() {
	ALBEDO = renk.rgb;
	ALPHA = renk.a * (1.0 - abs(UV.x - 0.5) * 2.0) * smoothstep(0.0, 0.7, UV.y) * smoothstep(0.7, 1.8, -VERTEX.z);
}
