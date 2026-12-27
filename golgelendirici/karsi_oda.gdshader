shader_type spatial;
render_mode unshaded, shadows_disabled;
// Karşı apartmanın camı: ardında derinliği olan bir oda, içinde insanlar, önünde tül ve perde.
// Ölçüler metre; camın ortası oda döşemesinden "taban" kadar yukarıdadır.
uniform sampler2D kisiler : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
instance uniform vec4 oda = vec4(0.0);            // tohum, ışık, soba kızıllığı, tür (0 oda, 1 sofralı, 2 merdiven)
instance uniform vec4 renk = vec4(1.0, 0.75, 0.45, 1.55); // ışığın rengi, taban
instance uniform vec4 perde = vec4(0.1, 0.1, 0.0, 0.0);  // sol ve sağ kanadın kapalılığı, tül, salınım
instance uniform vec4 kisi_a = vec4(0.0, 1.5, 0.0, 0.0); // x, derinlik, kare, görünürlük (eksi: aynalı)
instance uniform vec4 kisi_b = vec4(0.0, 1.5, 0.0, 0.0);
instance uniform vec4 sofra = vec4(-2.0, 0.0, 0.0, 0.0); // kendi tabağı, boş yerin tabağı (-1 yok, 0..1 çorba), buhar; x -2 ise sofra yok
instance uniform vec2 boy = vec2(1.0, 1.6);
varying vec3 yer;
varying vec3 goz;

void vertex() {
	yer = VERTEX;
	goz = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}
float h1(float n) { return fract(sin(n * 91.7) * 4375.5); }
float kutu(vec2 p, vec2 m, vec2 b) { vec2 d = abs(p - m) - b; return 1.0 - smoothstep(-0.012, 0.012, max(d.x, d.y)); }

// Tabak: kenarı, içi, çorbası. m masanın üstündeki nokta.
vec4 tabak(vec2 m, vec2 o, float cor) {
	float r = length(m - o);
	float ac = atan(m.y - o.y, m.x - o.x);
	vec3 c = mix(vec3(0.62, 0.58, 0.48), vec3(0.40, 0.37, 0.30) * (0.85 + 0.25 * sin(ac + 1.0)), 1.0 - smoothstep(0.082, 0.090, r));
	c = mix(c, vec3(0.20, 0.27, 0.33), smoothstep(0.003, 0.001, abs(r - 0.101))); // mavi çizgi
	float cr = 0.030 + 0.055 * sqrt(clamp(cor, 0.0, 1.0));
	vec3 su = mix(vec3(0.72, 0.30, 0.09), vec3(0.95, 0.62, 0.30), smoothstep(0.02, 0.0, length(m - o - vec2(0.02, -0.02))) * 0.6);
	c = mix(c, su, (1.0 - smoothstep(cr - 0.004, cr, r)) * step(0.02, cor));
	c = mix(c, vec3(0.42, 0.20, 0.09), (1.0 - smoothstep(0.0, 0.05, abs(r - 0.045))) * 0.35 * step(cor, 0.02));
	return vec4(c, 1.0 - smoothstep(0.112, 0.116, r));
}

vec4 kisi_al(vec4 k, vec3 p, vec3 rd, float bulanik) {
	if (abs(k.w) < 0.01) return vec4(0.0);
	vec3 q = p + rd * (k.y / -rd.z);
	vec2 u = vec2((q.x - k.x) / 1.2 * sign(k.w) + 0.5, 1.0 - (q.y + renk.w + 0.02) / 2.1);
	if (u.x < 0.02 || u.x > 0.98 || u.y < 0.01 || u.y > 0.99) return vec4(0.0);
	float kare = floor(k.z + 0.5);
	vec4 c = textureLod(kisiler, (vec2(mod(kare, 8.0), floor(kare / 8.0)) + u) / vec2(8.0, 8.0), bulanik);
	c.a *= abs(k.w);
	return c;
}

void fragment() {
	float s = oda.x;
	vec3 p = yer;
	vec3 rd = normalize(yer - goz);
	float en = 1.75;
	float ox = (h1(s) - 0.5) * 0.9;
	float der = 2.6 + 1.2 * h1(s + 3.0);
	float yer_y = -renk.w;
	float tav = yer_y + 2.75;
	// odanın kutusu
	float tz = der / -rd.z;
	float tx = ((rd.x > 0.0 ? en + ox : -en + ox) - p.x) / (abs(rd.x) < 1e-4 ? 1e-4 : rd.x);
	float ty = ((rd.y > 0.0 ? tav : yer_y) - p.y) / (abs(rd.y) < 1e-4 ? 1e-4 : rd.y);
	float t = min(tz, min(tx, ty));
	vec3 q = p + rd * t;
	float yk = q.y - yer_y;
	vec3 duvar = mix(mix(vec3(0.42, 0.34, 0.22), vec3(0.24, 0.32, 0.27), step(0.35, h1(s + 1.0))), vec3(0.40, 0.23, 0.19), step(0.72, h1(s + 1.0)));
	float kir = texture(gurultu, q.xy * 0.35 + q.zz * 0.21 + s).r;
	vec3 c;
	if (t == ty) {
		c = rd.y > 0.0 ? vec3(0.42, 0.38, 0.31) : vec3(0.16, 0.09, 0.05) * (0.7 + 0.5 * step(0.08, fract(q.x * 5.0)));
	} else {
		float yan = t == tz ? q.x - ox : q.z;
		c = duvar * (0.86 + 0.14 * step(0.5, fract(yan * 6.0)));
		c = mix(c, vec3(0.13, 0.075, 0.045), 1.0 - smoothstep(0.88, 0.90, yk)); // lambri
		if (oda.w > 1.5) { // merdiven sahanlığı: yağlıboya kuşak ve basamaklar
			c = mix(vec3(0.50, 0.48, 0.37), vec3(0.17, 0.26, 0.22), 1.0 - smoothstep(1.30, 1.32, yk));
			if (t == tz) {
				float bas = floor((q.x + 2.0) * 3.6) / 3.6 * 0.72;
				c = mix(c, vec3(0.05, 0.045, 0.04), 1.0 - smoothstep(bas - 0.01, bas + 0.01, yk));
				float kol = abs(yk - 0.9 - (q.x + 2.0) * 0.72);
				c = mix(vec3(0.09, 0.05, 0.03), c, smoothstep(0.025, 0.04, kol));
			}
		} else if (t == tz) { // arka duvar: kapı, resimler, dolap
			float yon = h1(s + 7.0) > 0.5 ? 1.0 : -1.0;
			vec2 a = vec2((q.x - ox) * yon, yk);
			c = mix(c, vec3(0.10, 0.055, 0.03), kutu(a, vec2(0.95, 1.02), vec2(0.46, 1.04)));
			c = mix(c, vec3(0.19, 0.11, 0.06), kutu(a, vec2(0.95, 1.00), vec2(0.38, 0.97)));
			c = mix(c, vec3(0.12, 0.065, 0.035), kutu(a, vec2(-0.75, 0.62), vec2(0.62, 0.64)));
			c = mix(c, vec3(0.06, 0.03, 0.02), kutu(a, vec2(-0.75, 0.62), vec2(0.008, 0.58)));
			c = mix(c, vec3(0.42, 0.36, 0.26) * step(0.4, h1(floor(a.x * 9.0) + s)), kutu(a, vec2(-0.75, 1.36), vec2(0.42, 0.10)) * step(0.4, h1(floor(a.x * 9.0) + s)));
			c = mix(c, vec3(0.07, 0.04, 0.025), kutu(a, vec2(-0.62 + 0.3 * h1(s + 4.0), 1.90), vec2(0.21, 0.27)));
			c = mix(c, vec3(0.35, 0.31, 0.24) * (0.5 + kir), kutu(a, vec2(-0.62 + 0.3 * h1(s + 4.0), 1.90), vec2(0.16, 0.22)));
		}
	}
	c *= 0.62 + 0.62 * kir;
	// tavandan sarkan ampul
	vec3 lam = vec3(ox * 0.6, tav - (oda.w > 1.5 ? 0.12 : 0.62), -der * 0.52);
	float ld = distance(q, lam);
	vec3 isik = renk.rgb * oda.y;
	vec3 ort = c * isik * ((oda.w > 1.5 ? 5.5 : 4.2) / (1.0 + ld * ld * 1.5) + 0.20);
	vec3 sob = vec3(0.9 * en + ox, yer_y + 0.4, -der * 0.75);
	float sd = distance(q, sob);
	ort += c * vec3(1.0, 0.25, 0.06) * oda.z * 3.0 / (1.0 + sd * sd * 2.5);
	vec3 yl = lam - p;
	float uz = length(cross(rd, yl));
	float baslik = step(0.0, (p + rd * dot(rd, yl)).y - lam.y + 0.03);
	if (oda.w < 1.5) {
		ort = mix(ort, mix(vec3(0.05, 0.10, 0.08) * min(oda.y + 0.06, 1.0), isik * 0.8, smoothstep(0.045, 0.0, abs((p + rd * dot(rd, yl)).y - lam.y))) * (0.35 + 0.65 * uz / 0.18), (1.0 - smoothstep(0.17, 0.18, uz)) * baslik); // emaye abajur
		float ip = abs(p.x + rd.x * (lam.z / rd.z) - lam.x);
		ort *= mix(0.25, 1.0, max(smoothstep(0.004, 0.014, ip), step((p + rd * (lam.z / rd.z)).y, lam.y)));
	}
	ort += isik * ((1.0 - smoothstep(0.035, 0.06, uz)) * 4.0 + 0.10 / (1.0 + uz * uz * 40.0));
	// insanlar; uzaktaki önce
	float bul = 0.8 + perde.z * 2.6;
	vec4 a = kisi_al(kisi_a, p, rd, bul);
	vec4 b = kisi_al(kisi_b, p, rd, bul);
	float aa = oda.y * (1.25 - 0.22 * kisi_a.y);
	ort = mix(ort, b.rgb * isik * 1.0 + vec3(0.004), b.a);
	ort = mix(ort, a.rgb * isik * clamp(aa, 0.25, 1.2) + vec3(0.004), a.a);
	if (oda.w > 0.5 && oda.w < 1.5) { // sofra
		float dm = 1.15;
		vec3 m = p + rd * (dm / -rd.z);
		float my = m.y - yer_y;
		float ma = max(kutu(vec2(m.x, my), vec2(0.0, 0.74), vec2(0.62, 0.025)), kutu(vec2(abs(m.x), my), vec2(0.54, 0.36), vec2(0.03, 0.36)));
		float or = kutu(vec2(m.x, my), vec2(0.0, 0.66), vec2(0.56, 0.10 + 0.02 * sin(m.x * 14.0)));
		vec3 mc = mix(vec3(0.14, 0.08, 0.045), vec3(0.50, 0.44, 0.34) * (0.75 + 0.25 * step(0.5, fract(m.x * 7.0))), or);
		ort = mix(ort, mc * isik * 1.1, max(ma, or));
		float kap = max(kutu(vec2(abs(m.x), my), vec2(0.34, 0.785), vec2(0.10, 0.016)), max(kutu(vec2(m.x, my), vec2(0.04, 0.88), vec2(0.035, 0.11)), kutu(vec2(m.x, my), vec2(0.04, 1.02), vec2(0.013, 0.05))));
		ort = mix(ort, vec3(0.55, 0.52, 0.44) * isik * 0.8, kap);
	}
	if (sofra.x > -1.5) { // iki kişilik masa: sahibi karşımızda, solunda boş bir sandalye
		vec2 s0 = vec2(-0.55, -1.40);
		vec2 s1 = vec2(0.24, -0.80);
		const float H = 0.755;
		// sandalye: yandan, yüzü sağa
		vec3 n = p + rd * (1.10 / -rd.z);
		vec2 k = vec2(n.x, n.y - yer_y);
		float sn = max(max(kutu(k, vec2(-0.475, 0.455), vec2(0.165, 0.018)), kutu(k, vec2(-0.625 - (k.y - 0.45) * 0.09, 0.50), vec2(0.016, 0.50))), kutu(k, vec2(-0.325, 0.22), vec2(0.015, 0.22)));
		n = p + rd * (1.32 / -rd.z);
		vec2 k2 = vec2(n.x, n.y - yer_y);
		float sn2 = max(max(kutu(k2, vec2(-0.625 - (k2.y - 0.45) * 0.09, 0.50), vec2(0.014, 0.50)), kutu(k2, vec2(-0.325, 0.22), vec2(0.013, 0.22))), kutu(k2, vec2(-0.475, 0.455), vec2(0.165, 0.016)));
		vec3 sr = vec3(0.23, 0.13, 0.07);
		float od = (kisi_a.y < 1.2 && abs(kisi_a.w) > 0.01) ? 1.0 - a.a : 1.0; // sandalyede biri varsa önünde kalır
		ort = mix(ort, sr * 0.6 * isik, sn2 * od);
		float ax = (-0.655 - p.x) / (abs(rd.x) < 1e-4 ? -1e-4 : rd.x); // arkalığın çıtaları
		vec3 aq = p + rd * ax;
		float ah = aq.y - yer_y;
		float ct = step(0.0, ax) * step(-1.32, aq.z) * step(aq.z, -1.10) * step(0.5, max(max(kutu(vec2(ah, 0.0), vec2(0.945, 0.0), vec2(0.040, 1.0)), kutu(vec2(ah, 0.0), vec2(0.80, 0.0), vec2(0.022, 1.0))), kutu(vec2(ah, 0.0), vec2(0.67, 0.0), vec2(0.022, 1.0))));
		ort = mix(ort, sr * isik * 0.8, ct * od);
		ort = mix(ort, sr * isik * 1.1, sn * od);
		// masa üstü
		vec3 m = p + rd * ((yer_y + H - p.y) / min(rd.y, -1e-3));
		float us = step(rd.y, -1e-3) * step(s0.x, m.x) * step(m.x, s1.x) * step(s0.y, m.z) * step(m.z, s1.y);
		float ay = abs(kisi_a.w) > 0.01 && -m.z > kisi_a.y ? 1.0 - a.a : 1.0;
		if (us > 0.5) {
			vec3 mc = vec3(0.30, 0.17, 0.09) * (0.75 + 0.4 * texture(gurultu, m.xz * vec2(0.4, 3.0) + s).r);
			vec2 ko = step(vec2(0.5), fract(m.xz * 9.0));
			float ort_u = step(-0.48, m.x) * step(m.x, 0.17); // kısa gelen örtü
			mc = mix(mc, mix(vec3(0.55, 0.49, 0.38), vec3(0.42, 0.20, 0.15), (ko.x + ko.y) * 0.32), ort_u);
			vec2 t0 = vec2(-0.02, -1.18);
			vec2 t1 = vec2(-0.365, -1.08);
			for (int i = 0; i < 2; i++) {
				vec2 tt = i == 0 ? t0 : t1;
				float v = i == 0 ? sofra.x : sofra.y;
				mc *= 1.0 - 0.18 * (1.0 - smoothstep(0.10, 0.15, length(m.xz - tt - vec2(0.0, 0.01)))) * step(-0.5, v);
				if (v > -0.5) {
					vec4 tb = tabak(m.xz, tt, v);
					mc = mix(mc, tb.rgb * 1.15, tb.a);
				}
			}
			mc = mix(mc, vec3(0.60, 0.58, 0.50), kutu(m.xz, vec2(-0.365, -0.92), vec2(0.075, 0.005)) * step(-0.5, sofra.y)); // boş yerin kaşığı
			mc = mix(mc, vec3(0.42, 0.25, 0.11) * (0.8 + 0.4 * kir), 1.0 - smoothstep(0.9, 1.0, length((m.xz - vec2(-0.13, -0.91)) / vec2(0.085, 0.04)))); // ekmek
			float ml = distance(m, lam);
			ort = mix(ort, mc * isik * (3.2 / (1.0 + ml * ml * 1.6) + 0.2), ay);
		}
		// ön kenar, sarkan örtü, ayaklar
		n = p + rd * (0.80 / -rd.z);
		vec2 f = vec2(n.x, n.y - yer_y);
		float etek = H - 0.13 - 0.012 * sin(f.x * 23.0);
		float or2 = step(-0.48, f.x) * step(f.x, 0.17) * step(etek, f.y) * step(f.y, H);
		float kn = max(kutu(f, vec2(-0.155, H - 0.035), vec2(0.38, 0.035)), kutu(vec2(abs(f.x + 0.155), f.y), vec2(0.355, 0.36), vec2(0.022, 0.36)));
		ort = mix(ort, vec3(0.13, 0.07, 0.04) * isik, kn);
		vec2 ko2 = step(vec2(0.5), fract(f * 9.0));
		ort = mix(ort, mix(vec3(0.42, 0.37, 0.28), vec3(0.32, 0.15, 0.11), (ko2.x + ko2.y) * 0.32) * (0.78 + 0.22 * sin(f.x * 46.0)) * isik * 0.8, or2);
		// buhar
		for (int i = 0; i < 2; i++) {
			float v = i == 0 ? sofra.x : sofra.y;
			vec3 bz = p + rd * ((i == 0 ? 1.18 : 1.08) / -rd.z);
			vec2 bp = vec2(bz.x - (i == 0 ? -0.02 : -0.365), bz.y - yer_y - H);
			float du = texture(gurultu, vec2(bp.x * 1.6 + float(i) * 0.4, bp.y * 0.8 - perde.w * 0.16)).r;
			ort += isik * vec3(0.9, 0.85, 0.75) * 0.34 * sofra.z * step(0.05, v) * smoothstep(0.45, 0.75, du) * smoothstep(0.09, 0.02, abs(bp.x + 0.03 * sin(bp.y * 14.0 - perde.w))) * smoothstep(0.0, 0.05, bp.y) * smoothstep(0.32, 0.05, bp.y);
		}
	}
	// tül: ışığı tutar, arkasındakini gölgeye çevirir
	float ks = perde.w;
	float dal = sin(p.x * 34.0 + 3.0 * h1(s) + 0.8 * sin(p.y * 2.0 + ks)) * 0.5 + 0.5;
	float gol = clamp(a.a + b.a, 0.0, 1.0);
	vec3 tul = vec3(0.62, 0.56, 0.45) * isik * (0.62 + 0.22 * dal) * (1.0 - 0.62 * gol) * (0.75 + 0.5 / (1.0 + 1.6 * length(p.xy - lam.xy)));
	ort = mix(ort, tul, perde.z * 0.86);
	// kalın perde: iki kanat, kıvrımlı kenar; ardındaki ışık kumaştan sızar
	vec2 pq = (p + rd * (0.10 / -rd.z)).xy;
	float yarim = boy.x * 0.5 + 0.06;
	float dalga = 0.018 * sin(pq.y * 5.0 + s * 9.0 + ks) + 0.012 * sin(ks * 1.7 + pq.y * 2.0);
	float sol = 1.0 - smoothstep(-0.008, 0.008, pq.x + yarim - perde.x * yarim * 1.02 - dalga * step(perde.x, 0.98));
	float sag = 1.0 - smoothstep(-0.008, 0.008, -pq.x + yarim - perde.y * yarim * 1.02 - dalga * step(perde.y, 0.98));
	float ort_p = max(sol, sag);
	float sik = 26.0 / (0.45 + 0.55 * (pq.x < 0.0 ? perde.x : perde.y));
	float kiv = sin(pq.x * sik + 1.4 * sin(pq.y * 1.3 + s) + 0.3 * sin(ks)) * 0.5 + 0.5;
	vec3 kum = mix(mix(vec3(0.42, 0.13, 0.08), vec3(0.36, 0.30, 0.16), step(0.4, h1(s + 11.0))), vec3(0.16, 0.24, 0.24), step(0.75, h1(s + 11.0)));
	vec3 per = kum * isik * (0.30 + 0.55 * kiv) * (1.0 - 0.6 * gol) * (0.5 + 0.8 / (1.0 + 1.4 * length(pq - lam.xy))) + kum * 0.022 * (0.4 + kiv);
	ort = mix(ort, per, ort_p);
	// cam: gecenin yansıması, köşelerde buz, kir
	vec2 ke = boy * 0.5 - abs(p.xy);
	float buz = texture(gurultu, p.xy * 0.9 + s * 3.1).r;
	float kir2 = texture(gurultu, p.xy * 0.33 + s).r;
	float don = smoothstep(0.17, 0.0, min(ke.x, ke.y + 0.05) + (buz - 0.5) * 0.24) * (0.45 + 0.55 * step(p.y, 0.0));
	float fr = 0.05 + 0.55 * pow(1.0 - abs(rd.z), 3.0);
	vec3 gece = mix(vec3(0.030, 0.042, 0.075), vec3(0.055, 0.040, 0.030), smoothstep(0.3, -0.7, p.y / boy.y)) * (0.6 + 0.8 * kir2);
	ort = ort * (0.80 + 0.25 * kir2) + gece * (0.22 + fr);
	ort = mix(ort, vec3(0.050, 0.062, 0.092) + isik * 0.30, don * (0.42 + 0.2 * min(oda.y, 1.0)));
	ALBEDO = ort;
}
