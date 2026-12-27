shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Tozlu ışık huzmesi. UV.y: 0 kaynakta, 1 uçta.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 renk : source_color = vec3(1.0, 0.85, 0.6);
uniform float guc = 0.12;
varying vec3 dp;
void vertex() { dp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float kenar = pow(abs(dot(normalize(NORMAL), VIEW)), 1.6);
	float boy = pow(1.0 - clamp(UV.y, 0.0, 1.0), 1.15) * smoothstep(0.0, 0.03, UV.y);
	float toz = texture(gurultu, vec2(dp.x + dp.z * 0.7, dp.y) * 0.30 + vec2(TIME * 0.008, TIME * 0.013)).r;
	float yakin = smoothstep(0.25, 1.4, -VERTEX.z);
	ALBEDO = renk * guc * kenar * boy * (0.55 + 0.9 * toz) * yakin;
}
