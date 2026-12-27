shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled;
// Toz ve duman: yüzü yoktur, ışığın içinden geçince parlar. COLOR parçacıktan gelir.
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
uniform float isik = 0.5;
uniform float bulut = 1.0;     // 0: zerre, 1: gürültüyle yenen bulut
uniform float yakin_a = 0.05;
uniform float yakin_b = 0.35;
varying float tohum;
void vertex() { tohum = float(INSTANCE_ID % 23) * 0.137; }
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float g = texture(gurultu, UV * 0.35 + tohum + vec2(TIME * 0.012, -TIME * 0.02)).r;
	float m = mix(1.0 - smoothstep(0.2, 1.0, r), smoothstep(1.0, 0.0, r + (g - 0.5) * 1.1) * (0.55 + 0.9 * g) * (1.0 - smoothstep(0.45, 0.98, r)), bulut);
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 1.0;
	ALPHA = clamp(COLOR.a * m, 0.0, 1.0) * smoothstep(yakin_a, yakin_b, -VERTEX.z);
}
void light() { DIFFUSE_LIGHT += min(LIGHT_COLOR * ATTENUATION, vec3(2.2)) * isik; }
