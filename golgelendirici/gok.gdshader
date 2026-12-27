shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
// Zehirli gökyüzü ve üstüne panel panel kapanan kubbe.
uniform vec3 ufuk : source_color = vec3(0.82, 0.66, 0.24);
uniform vec3 tepe : source_color = vec3(0.42, 0.36, 0.14);
uniform vec3 panel : source_color = vec3(0.20, 0.23, 0.29);
uniform vec3 kaburga : source_color = vec3(0.62, 0.60, 0.52);
uniform float kapanis = 0.0;
uniform float gunes = 0.0;
varying vec3 yon;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 23758.5); }
float g(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float bulut(vec2 p) { return g(p) * 0.5 + g(p * 2.1 + 3.0) * 0.28 + g(p * 4.3 + 9.0) * 0.15 + g(p * 9.0) * 0.07; }
void vertex() { yon = VERTEX; }
void fragment() {
	vec3 d = normalize(yon);
	float e = clamp(d.y, 0.0, 1.0);
	vec2 p = d.xz / (e + 0.22);
	float b = bulut(p * 1.5 + vec2(TIME * 0.03, TIME * 0.012));
	vec3 c = mix(ufuk, tepe, smoothstep(0.0, 0.75, e));
	c = mix(c * 0.62, c * 1.25, floor(smoothstep(0.25, 0.75, b) * 5.0) / 4.0);
	float a = atan(d.z, d.x);
	float kat = asin(e) / 1.5708;
	float n = 28.0;
	vec2 hu = vec2(a / 6.28318 * n, kat * 11.0);
	vec2 id = floor(hu), fr = fract(hu);
	float sinir = kapanis * 1.12 - 0.12 * h(id) ;
	float yer = (id.y + 1.0) / 11.0;
	if (yer <= sinir + 0.001 && kapanis > 0.01) {
		float taze = smoothstep(0.14, 0.0, sinir - yer) * (1.0 - step(0.999, kapanis));
		vec2 k = min(fr, 1.0 - fr);
		float cizgi = 1.0 - smoothstep(0.02, 0.05, min(k.x * mix(1.0, 0.25, kat), k.y));
		vec3 q = panel * (0.75 + 0.5 * h(id + 7.0));
		q = mix(q, kaburga, cizgi * 0.75);
		q += vec3(1.0, 0.72, 0.35) * taze * 0.55;
		c = q;
	}
	float gd = max(dot(d, normalize(vec3(-0.25, 0.9, -0.55))), 0.0);
	c += vec3(1.0, 0.86, 0.6) * gunes * (pow(gd, 90.0) * 1.6 + pow(gd, 9.0) * 0.35);
	ALBEDO = c;
}
