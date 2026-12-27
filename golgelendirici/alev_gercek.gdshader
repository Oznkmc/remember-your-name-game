shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Mum alevi: hep oyuncuya döner, dik kalır.
uniform float es = 0.0;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 y = normalize(vec3(CAMERA_POSITION_WORLD.x - o.x, 0.0, CAMERA_POSITION_WORLD.z - o.z));
	vec3 x = normalize(cross(vec3(0.0, 1.0, 0.0), y));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(x, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(y, 0.0), vec4(o, 1.0));
}
void fragment() {
	float y = 1.0 - UV.y;
	float x = (UV.x - 0.5) * 2.0 + (0.16 * sin(TIME * 5.3 + y * 3.0) + 0.09 * sin(TIME * 13.0 + y * 6.0) + es) * y * y;
	float boy = 0.90 + 0.08 * sin(TIME * 7.7) * sin(TIME * 2.9);
	float t = clamp(y / boy, 0.0, 1.0);
	float en = 0.62 * pow(sin(pow(t, 0.62) * 3.14159), 0.9) * (1.0 - 0.45 * t);
	float d = abs(x) / max(en, 0.001);
	float a = smoothstep(1.0, 0.35, d) * step(y, boy);
	vec3 c = mix(vec3(1.0, 0.36, 0.07), vec3(1.0, 0.80, 0.42), smoothstep(0.9, 0.1, d));
	c = mix(vec3(0.10, 0.18, 0.75) * 0.5, c, smoothstep(0.02, 0.24, t));
	ALBEDO = c * a * 2.6;
}
