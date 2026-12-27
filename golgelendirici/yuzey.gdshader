shader_type spatial;
render_mode specular_disabled;
// Mekân yüzeyleri. Desen dünya konumundan gelir; yıpranma gorsel/gurultu.png haritasından.
// desen: 0 düz, 1 tuğla/taş, 2 tahta, 3 çizgili duvar kâğıdı, 4 kare fayans, 5 dikey tahta
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 renk : source_color = vec3(0.4);
uniform vec3 ikinci : source_color = vec3(0.3);
uniform int desen = 0;
uniform vec2 olcu = vec2(0.4, 0.25);
uniform float kir : hint_range(0.0, 1.0) = 0.35;
uniform float kul : hint_range(0.0, 1.0) = 0.0;
uniform float kar : hint_range(0.0, 1.0) = 0.0;     // yukarı bakan yüzde biriken kar
uniform float parlak : hint_range(0.0, 1.0) = 0.0;
uniform float siva : hint_range(0.0, 1.0) = 0.0;    // tuğlanın üstünde kalan sıva
uniform float islak : hint_range(0.0, 1.0) = 0.0;   // yerdeki su birikintisi
uniform vec3 isima : source_color = vec3(0.0);
varying vec3 dp;
varying vec3 dn;
varying float parla;

float rast(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 57.0); }
void vertex() {
	dp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	dn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec3 an = abs(dn);
	float dik = an.y > 0.7 ? 1.0 : 0.0;
	vec2 u = dik > 0.5 ? dp.xz : (an.x > an.z ? dp.zy : dp.xy);
	vec2 t = vec2(u.x, -u.y);
	vec4 b = texture(gurultu, t * 0.21 + 0.37 * an.xz);   // geniş lekeler, çatlak
	vec4 k = texture(gurultu, t * 0.93 + 0.11);           // yakın ayrıntı
	float px = length(fwidth(u));                          // bir pikselin dünyadaki boyu
	float yakin = 1.0 - smoothstep(0.004, 0.012, px);
	bool dikey = desen == 5;     // 5: dikey tahta (lambri)
	int ds = dikey ? 2 : desen;
	if (dikey) { u = u.yx; }
	vec3 c = renk;
	parla = parlak;
	vec2 h = u / olcu;
	float sv = 0.0;
	if (ds == 3) {
		float aa = fwidth(h.x) * 1.5;
		c = mix(renk, ikinci, smoothstep(0.5 - aa, 0.5 + aa, abs(fract(h.x) - 0.5) * 2.0));
		// duvar kâğıdının küçük motifi
		vec2 m = vec2(fract(h.x * 1.0 + 0.5) - 0.5, fract(u.y / (olcu.x * 1.3) + 0.5 * mod(floor(h.x + 0.5), 2.0)) - 0.5) * vec2(olcu.x, olcu.x * 1.3);
		float y = abs(length(m * vec2(1.0, 0.62)) - 0.022) - 0.0035;
		y = min(y, length(m) - 0.007);
		c *= 1.0 - 0.16 * (1.0 - smoothstep(0.0, 0.002 + px, y)) * yakin * step(0.2, olcu.x);
	} else if (ds > 0) {
		if (ds == 1) { h.x += 0.5 * mod(floor(h.y), 2.0); }
		if (ds == 2) { h.x += rast(vec2(floor(h.y), 3.0)) * 7.0; }
		vec2 f = fract(h);
		vec2 aa2 = clamp(fwidth(h) * 1.3, vec2(0.002), vec2(0.5));
		vec2 kal = vec2(0.008 + 0.006 * k.r) / olcu;
		vec2 dz = 1.0 - smoothstep(kal, kal + aa2, min(f, 1.0 - f));
		float uzak = 1.0 - smoothstep(0.25, 0.6, max(aa2.x, aa2.y));
		float derz = max(dz.x, dz.y) * uzak;
		float r = rast(floor(h) + 7.0);
		if (ds == 4) {
			c = mix(renk, ikinci, step(0.5, fract((floor(h.x) + floor(h.y)) * 0.5))) * (0.93 + 0.12 * r);
			// kırık fayans
			float kr = step(0.90, r) * (1.0 - smoothstep(0.02, 0.10, abs(dot(f - 0.5, vec2(0.8, r * 2.0 - 1.4)) + 0.18 * (k.r - 0.5))) );
			c *= 1.0 - 0.55 * kr * uzak;
		} else {
			c = renk * (0.76 + 0.42 * r);
			c *= mix(vec3(1.0), vec3(1.06, 0.97, 0.90), rast(floor(h) + 31.0));
		}
		if (ds == 2) {
			float dm = texture(gurultu, vec2(u.y * 3.1 + floor(h.y) * 0.37, u.x * 0.16 + r)).a;
			c *= 0.86 + 0.24 * dm;
			c *= 1.0 - 0.30 * smoothstep(0.80, 0.90, dm) * yakin;
			vec2 bd = (f - vec2(0.15 + 0.7 * rast(floor(h) + 5.0), 0.5)) * olcu;   // budak
			float bl = length(bd * vec2(0.55, 1.0));
			c *= 1.0 - 0.4 * step(0.62, r) * (1.0 - smoothstep(0.012, 0.022, bl)) - 0.18 * step(0.62, r) * (1.0 - smoothstep(0.002, 0.006, abs(bl - 0.032))) * yakin;
		}
		// üst kenar ışığı, alt kenar gölgesi: taneler kabarık dursun
		float kb = (smoothstep(1.0 - kal.y * 5.0, 1.0 - kal.y * 1.5, f.y) - smoothstep(kal.y * 5.0, kal.y * 1.5, f.y)) * uzak * yakin;
		c *= 1.0 + (ds == 2 ? 0.10 : 0.20) * kb;
		c = mix(c, renk * 0.34, derz * 0.88);
		if (siva > 0.0 && dik < 0.5) {
			float s = b.r * 0.72 + k.r * 0.28;
			float e = 1.0 - siva;
			sv = smoothstep(e, e + 0.012, s);
			c *= 1.0 - 0.45 * (1.0 - smoothstep(0.0, 0.05, e - s)) * (1.0 - sv);     // sıvanın altındaki gölge
			c = mix(c, ikinci * (0.90 + 0.16 * k.g), sv);
		}
	}
	if (dikey) { u = u.yx; }
	c *= 0.96 + 0.08 * k.g;
	// çatlak: yalnız duvarda, bölge bölge
	float ct = (1.0 - smoothstep(0.02 + px * 1.5, 0.07 + px * 3.0, b.b)) * smoothstep(0.52, 0.66, k.r * 0.35 + b.a * 0.65) * kir;
	c *= 1.0 - 0.55 * ct * (ds == 1 ? sv : 1.0) * (ds == 2 ? 0.0 : 1.0) * (1.0 - 0.6 * dik);
	// leke: basamaklı, kenarı mürekkep taramalı
	float g = b.r * 0.74 + k.r * 0.26;
	c *= 1.0 - kir * 0.46 * smoothstep(0.60, 0.625, g);
	c *= 1.0 - kir * 0.22 * smoothstep(0.76, 0.775, g);
	float ts = smoothstep(0.50, 0.60, g) * (1.0 - smoothstep(0.605, 0.625, g));
	float tr = abs(fract((u.x + u.y * 0.8) * 34.0 + k.r * 0.8) - 0.5) * 2.0;
	c *= 1.0 - kir * 0.42 * ts * (1.0 - smoothstep(0.30, 0.30 + px * 70.0, tr)) * yakin;
	if (dik < 0.5) {
		// akıntı ve dipteki rutubet
		float ak = texture(gurultu, vec2(u.x * 0.45, -u.y * 0.10)).a;
		c *= 1.0 - kir * 0.30 * smoothstep(0.74, 0.80, ak) * smoothstep(0.35, 0.7, b.g + 0.35);
		c *= 1.0 - kir * 0.38 * (1.0 - smoothstep(0.0, 0.25 + 0.5 * b.r, dp.y));
	} else {
		c = mix(c, vec3(0.44, 0.44, 0.47) * (0.92 + 0.14 * k.g), min(kul * 1.5, 1.0) * smoothstep(1.0 - kul * 0.9 - 0.06, 1.0 - kul * 0.9, 1.0 - g));
		float kr2 = kar <= 0.0 ? 0.0 : smoothstep(1.0 - kar, 1.03 - kar, b.r * 0.62 + k.r * 0.38);
		if (islak > 0.0) {
			float su = smoothstep(1.0 - islak, 1.0 - islak + 0.02, b.r * 0.85 + k.r * 0.15);
			c = mix(c, c * vec3(0.42, 0.45, 0.52), su);
			parla = max(parla, su * 3.0);
		}
		c = mix(c, vec3(0.66, 0.70, 0.79) * (0.88 + 0.16 * k.g), kr2);
		parla *= 1.0 - kr2;
	}
	ALBEDO = c;
	EMISSION = isima;
	ROUGHNESS = 1.0;
}
void light() {
	float n = dot(NORMAL, LIGHT);
	float b = smoothstep(0.0, 0.08, n) * 0.6 + smoothstep(0.35, 0.45, n) * 0.4;
	// ışık havuzları da basamaklı dursun
	float a = ATTENUATION;
	float ba = mix(a, floor(a * 5.0 + 0.5) / 5.0, 0.45);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * b * ba;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * parla * 0.35 * a * smoothstep(0.95, 0.965, dot(NORMAL, normalize(LIGHT + VIEW)));
}
