shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Çizgi film dumanı: gürültüyle yenen yumuşak top. COLOR parçacıktan gelir, a ömürle söner.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
varying float tohum;
void vertex() { tohum = float(INSTANCE_ID % 17) * 0.173; }
void fragment() {
	vec2 u = UV - 0.5;
	float g = texture(gurultu, UV * 0.22 + tohum + vec2(0.0, TIME * 0.02)).r;
	float r = length(u) * 2.0 + (g - 0.5) * 1.5;
	float ic = 1.0 - smoothstep(0.05, 0.95, r);
	float yakin = smoothstep(0.3, 1.3, -VERTEX.z);
	ALBEDO = COLOR.rgb * (0.82 + 0.25 * smoothstep(0.45, 0.55, g));
	ALPHA = COLOR.a * ic * yakin;
}
