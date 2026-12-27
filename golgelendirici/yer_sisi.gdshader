shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 renk : source_color = vec4(0.5, 0.55, 0.62, 0.25);
varying vec3 dp;
void vertex() { dp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float a = texture(gurultu, dp.xz * 0.060 + vec2(TIME * 0.0050, TIME * 0.003)).r;
	float b = texture(gurultu, dp.xz * 0.035 - vec2(TIME * 0.0040, 0.0)).r;
	vec2 k = smoothstep(vec2(0.0), vec2(0.22), min(UV, 1.0 - UV));
	ALBEDO = renk.rgb;
	ALPHA = renk.a * smoothstep(0.42, 0.95, a * 0.6 + b * 0.5) * k.x * k.y * smoothstep(0.6, 2.6, -VERTEX.z);
}
