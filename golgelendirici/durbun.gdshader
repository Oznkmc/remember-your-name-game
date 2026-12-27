shader_type canvas_item;
// Eski dürbün: iki göz üst üste binmiş, kenarı bulanık ve hafif renkli, camı tozlu.
uniform sampler2D ekran : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment() {
	float o = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 p = (SCREEN_UV - 0.5) * vec2(o, 1.0);
	float u = min(length(p - vec2(0.27, 0.0)), length(p + vec2(0.27, 0.0)));
	float k = smoothstep(0.30, 0.47, u);
	vec2 y = (SCREEN_UV - 0.5);
	vec3 c = vec3(textureLod(ekran, 0.5 + y * (1.0 + 0.006 * k), k * 2.4).r, textureLod(ekran, SCREEN_UV, k * 2.4).g, textureLod(ekran, 0.5 + y * (1.0 - 0.006 * k), k * 2.4).b);
	c *= mix(vec3(1.0), vec3(0.92, 0.95, 0.84), 0.6);
	float t = fract(sin(dot(floor(p * 90.0), vec2(12.9, 78.2))) * 43758.5);
	vec2 h = fract(p * 90.0) - 0.5;
	c *= 1.0 - 0.10 * step(0.985, t) * (1.0 - smoothstep(0.1, 0.42, length(h)));
	COLOR = vec4(c * (1.0 - smoothstep(0.425, 0.475, u)), COLOR.a);
}
