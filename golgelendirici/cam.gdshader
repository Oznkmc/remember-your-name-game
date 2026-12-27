shader_type spatial;
render_mode unshaded, shadows_disabled;
// Kış penceresi: arkasında kar ya da yağmur yağan şehir, yağmurda akan damlalar, kenarında buz.
uniform vec3 gok : source_color = vec3(0.13, 0.17, 0.26);
uniform vec2 boy = vec2(1.0, 1.4);
uniform float tohum = 0.0;
uniform float kar = 1.0;      // biri 1 iken öbürü 0
uniform float yagmur = 0.0;
uniform sampler2D gurultu : filter_linear_mipmap, repeat_enable;
float rast(vec2 p) { p = fract(p * vec2(0.1031, 0.1030) + 0.13); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 57.0); }
void fragment() {
	vec2 u = UV * boy;
	float asagi = UV.y;
	// akan damlalar görüntüyü büker
	vec2 h = vec2(floor(u.x / 0.055), 0.0);
	float r = rast(h + tohum);
	float yol = fract(u.y * 0.55 - TIME * (0.05 + 0.13 * r) + r * 7.0);
	float iz = (1.0 - smoothstep(0.0, 0.010, abs(fract(u.x / 0.055) - 0.5 - 0.2 * sin(u.y * 9.0 + r * 9.0)) * 0.055)) * smoothstep(0.55, 1.0, yol) * step(0.45, r) * yagmur;
	vec2 bak = u + VIEW.xy * -0.55 + vec2(iz * 0.05, 0.0);
	vec3 c = mix(gok * 0.75, gok * 1.7, asagi);
	// karşı evlerin karaltısı ve lambaları
	float s = floor(bak.x / 0.34 + tohum);
	float ev = boy.y * (0.46 + 0.22 * rast(vec2(s, 3.0)));
	if (bak.y > ev) {
		c = gok * 0.55;
		vec2 p = vec2(bak.x / 0.085, bak.y / 0.12);
		vec2 f = fract(p) - 0.5;
		float yan = step(0.80, rast(floor(p) + tohum + 11.0));
		c += vec3(0.95, 0.55, 0.22) * yan * (1.0 - smoothstep(0.18, 0.42, length(f))) * 0.8;
	} else if (bak.y > ev - 0.018) { c = vec3(0.62, 0.67, 0.78); }   // çatıdaki kar
	for (int i = 0; i < 3; i++) {
		float k = 0.10 + float(i) * 0.055;
		vec2 q = bak / k + vec2(sin(TIME * 0.5 + float(i)) * 0.4 + tohum, -TIME * (2.6 - float(i) * 0.4));
		vec2 z = floor(q);
		vec2 m = vec2(rast(z + 2.0), rast(z + 9.0)) * 0.6 + 0.2;
		c = mix(c, vec3(0.80, 0.84, 0.92), (1.0 - smoothstep(0.05, 0.13, length(fract(q) - m))) * step(0.45, rast(z + 5.0)) * 0.75 * kar);
		// yağmur: ince, hızlı çizgiler
		vec2 e = vec2(bak.x / (0.030 + float(i) * 0.014) + bak.y * 0.8 + tohum, bak.y / 0.55);
		float st = floor(e.x);
		float yy = fract(e.y - TIME * (1.9 + 0.5 * rast(vec2(st, 4.0))) + rast(vec2(st, float(i))) * 5.0);
		c += vec3(0.42, 0.48, 0.60) * smoothstep(0.75, 0.97, yy) * (1.0 - smoothstep(0.97, 1.0, yy)) * (1.0 - smoothstep(0.03, 0.10, abs(fract(e.x) - 0.5))) * yagmur * 0.8;
	}
	float n = texture(gurultu, u * 0.9 + tohum).r;
	vec2 k2 = min(UV, 1.0 - UV) * boy;
	float buz = 1.0 - smoothstep(0.02, 0.11 + 0.10 * n, min(k2.x, min(k2.y * 1.4, 9.0)));
	c = mix(c, vec3(0.70, 0.77, 0.88) * (0.7 + 0.5 * n), buz * 0.75);
	ALBEDO = c + vec3(0.30, 0.34, 0.42) * iz * 0.6;
}
