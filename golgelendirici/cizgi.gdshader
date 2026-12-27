shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// Tam ekran mürekkep çizgisi, renk düzeni, film greni ve köşe karartması.
uniform sampler2D ekran : hint_screen_texture, filter_linear;
uniform sampler2D derinlik : hint_depth_texture, filter_nearest;
uniform sampler2D normaller : hint_normal_roughness_texture, filter_nearest;
uniform float cizgi = 1.0;
uniform float gren = 0.022;
uniform float kosegen = 0.38;
uniform float soluk = 0.18;
uniform float kirmizi = 0.0;
uniform float bozulma = 0.0;
uniform vec3 murekkep : source_color = vec3(0.03, 0.028, 0.045);

void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); }

float uz(vec2 u, mat4 ip) { vec4 p = ip * vec4(u * 2.0 - 1.0, texture(derinlik, u).r, 1.0); return -p.z / p.w; }
float rast(vec2 p) { uvec2 q = uvec2(ivec2(p)) * uvec2(1597334673u, 3812015801u); uint n = (q.x ^ q.y) * 1597334673u; n ^= n >> 15u; n *= 2246822519u; n ^= n >> 13u; return float(n) / 4294967295.0; }

void fragment() {
	vec2 u = SCREEN_UV;
	if (bozulma > 0.0) { u.x += (rast(vec2(floor(u.y * 90.0), floor(TIME * 24.0))) - 0.5) * 0.05 * bozulma * step(0.72, rast(vec2(floor(u.y * 14.0), floor(TIME * 12.0)))); }
	vec3 c = texture(ekran, u).rgb;
	vec2 px = 1.15 * VIEWPORT_SIZE.y / 1080.0 / VIEWPORT_SIZE;
	float d = uz(u, INV_PROJECTION_MATRIX);
	vec3 n = texture(normaller, u).xyz * 2.0 - 1.0;
	float dk = 0.0, nk = 0.0;
	vec2 y[4] = vec2[4](vec2(1, 0), vec2(0, 1), vec2(-1, 0), vec2(0, -1));
	float dt = 0.0;
	for (int i = 0; i < 4; i++) {
		float e = uz(u + y[i] * px, INV_PROJECTION_MATRIX);
		dt += e;
		vec3 m = texture(normaller, u + y[i] * px).xyz * 2.0 - 1.0;
		nk = max(nk, 1.0 - dot(normalize(n), normalize(m)));
	}
	dk = abs(dt - 4.0 * d) / d;
	float k = max(smoothstep(0.035, 0.09, dk), smoothstep(0.35, 0.6, nk) * 0.8);
	k *= cizgi * (1.0 - smoothstep(9.0, 26.0, d));
	c = mix(c, murekkep, k);
	c = max(c, vec3(0.0)); c = mix(pow(c, vec3(0.80)) * 0.96, c, smoothstep(0.0, 0.45, dot(c, vec3(0.333)))); // karanlıkta ayrıntı kalsın
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(c, vec3(l), soluk);
	c = mix(c * vec3(0.94, 0.99, 1.07), c * vec3(1.05, 1.0, 0.93), smoothstep(0.05, 0.5, l));
	c = mix(c, vec3(l * 1.5, l * 0.25, l * 0.2), kirmizi * 0.7);
	vec2 v = SCREEN_UV - 0.5;
	c *= 1.0 - kosegen * smoothstep(0.25, 0.85, length(v * vec2(1.15, 1.0)));
	c += (rast(FRAGCOORD.xy + floor(TIME * 24.0) * vec2(37.0, 91.0)) - 0.5) * gren;
	ALBEDO = c;
}
