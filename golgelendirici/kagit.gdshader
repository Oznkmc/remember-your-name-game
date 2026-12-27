shader_type canvas_item;
// Diyalog kâğıdı: yırtık kenar, lif, leke, yanık. tur 1: kâğıt yok, yalnız kurum (iç ses).
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform vec2 olcu = vec2(1280.0, 200.0); // çizilen alan, piksel
uniform float pay = 24.0;                // kâğıdın çevresindeki boşluk (gölge ve yırtık için)
uniform vec4 renk : source_color = vec4(0.80, 0.76, 0.66, 1.0);
uniform int tur = 0;
uniform float yirtik = 7.0;
uniform float yanik = 0.0;
uniform float leke = 0.5;
uniform float cizgi = 0.0;               // satır aralığı, 0: çizgisiz
uniform float cizgi_y = 0.0;
uniform float kir = 46.0;                // kenar kirinin genişliği, piksel
uniform float vurgu = 0.0;
uniform float tohum = 0.0;

float kutu(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float kenar(vec2 px) {
	vec2 s = vec2(tohum * 0.37, tohum * 0.71);
	float iri = texture(gurultu, px / 620.0 + s).r - 0.5;
	float ince = texture(gurultu, px / 210.0 + s).r - 0.5;
	float lif = texture(gurultu, px / 900.0 + s).g - 0.5;
	// yan kenarlar makasla, alt ve üst elle kesilmiş
	vec2 n = abs(px / olcu - 0.5);
	float el = mix(0.35, 1.0, step(n.x * olcu.x - olcu.x * 0.5, n.y * olcu.y - olcu.y * 0.5));
	return kutu(px - olcu * 0.5, olcu * 0.5 - pay, 3.0) + (iri * 1.1 + ince * 0.8 + lif * 0.35) * yirtik * el;
}

void fragment() {
	vec2 px = UV * olcu;
	vec2 s = vec2(tohum * 0.37, tohum * 0.71);
	if (tur == 1) {
		vec2 ak = vec2(TIME * 0.006, -TIME * 0.004);
		float b = texture(gurultu, px / 900.0 + s + ak).r * 0.6 + texture(gurultu, px / 380.0 + s - ak * 1.7).r * 0.4;
		float d = kutu(px - olcu * 0.5, olcu * 0.5 - pay * 1.3, 40.0) + (b - 0.5) * 46.0;
		float a = 1.0 - smoothstep(-26.0, 20.0, d);
		float t = texture(gurultu, px / 700.0).g;
		vec3 c = mix(vec3(0.030, 0.030, 0.040), vec3(0.085, 0.085, 0.105), b * b);
		c += step(0.985, t) * 0.10 * a;
		COLOR = vec4(c, a * 0.93) * COLOR;
	} else {
		float d = kenar(px);
		float g = texture(gurultu, px / 640.0 + s).g;
		float r = texture(gurultu, px / 1100.0 + s).r;
		float r2 = texture(gurultu, px / 420.0 - s).r;
		vec3 c = renk.rgb * (0.93 + 0.12 * g);
		// çay ve kül lekeleri
		c = mix(c, c * vec3(0.80, 0.70, 0.55), smoothstep(0.66, 0.80, r) * leke * 0.55);
		c = mix(c, c * vec3(0.78, 0.64, 0.46), smoothstep(0.018, 0.0, abs(r - 0.66)) * leke * 0.55);
		c = mix(c, c * 0.80, smoothstep(0.74, 1.0, r2) * leke * 0.5);
		if (cizgi > 1.0) {
			float y = mod(px.y - cizgi_y + cizgi * 0.5, cizgi) - cizgi * 0.5;
			float ic = step(pay + 14.0, px.x) * step(px.x, olcu.x - pay - 14.0) * step(cizgi_y - 2.0, px.y) * step(px.y, olcu.y - pay - 22.0);
			c = mix(c, vec3(0.32, 0.42, 0.50), (1.0 - smoothstep(0.4, 1.3, abs(y))) * 0.32 * ic);
		}
		// kat izi
		float kat = px.x - olcu.x * 0.63 + (r - 0.5) * 5.0;
		c *= 1.0 - 0.10 * exp(-kat * kat * 0.35) ;
		c *= 1.0 + 0.05 * exp(-(kat - 3.0) * (kat - 3.0) * 0.25);
		// kenara doğru kir, en uçta açık lif
		c *= mix(0.80, 1.0, smoothstep(0.0, kir, -d + r2 * kir * 0.3));
		c = mix(c, renk.rgb * 1.13, smoothstep(-4.5, -2.0, d) * (1.0 - yanik) * 0.8);
		// yanık
		float y = -d + (r2 - 0.5) * kir * 0.65;
		float yk = 1.0 - smoothstep(kir * 0.08, kir * 0.57 * yanik + 0.1 + kir * 0.08, y);
		c = mix(c, vec3(0.30, 0.16, 0.08), yk * yanik * 0.85);
		c = mix(c, vec3(0.06, 0.05, 0.05), (1.0 - smoothstep(kir * 0.02, kir * 0.2, y)) * yanik);
		c = mix(c, c * vec3(1.16, 1.02, 0.80), vurgu);
		float dolu = 1.0 - smoothstep(-0.7, 0.7, d);
		float hat = 1.0 - smoothstep(1.4, 2.8, d);   // mürekkep dış çizgi
		vec2 gp = px - vec2(3.0, 8.0);
		float golge = 1.0 - smoothstep(-12.0, 15.0, kutu(gp - olcu * 0.5, olcu * 0.5 - pay, 6.0));
		vec4 o = vec4(0.0, 0.0, 0.0, golge * 0.55);
		o = mix(o, vec4(0.07, 0.06, 0.07, 1.0), hat);
		o = mix(o, vec4(c, 1.0), dolu);
		COLOR = o * COLOR;
	}
}
