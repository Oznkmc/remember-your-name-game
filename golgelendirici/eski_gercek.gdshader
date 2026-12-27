shader_type spatial;
// Bakımsız pansiyonun eşyası: dökülen boya, altında astar, onun altında ahşap ya da pas. İsteğe göre altında fotoğraf doku vardır.
// Desen nesnenin kendi uzayından gelir; eğri yüzeyde ek yeri görünmesin diye tek bir eğik izdüşüm kullanılır.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D doku : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D doku_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D doku_p : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform float metre = 0.0;          // 0: doku yok
uniform vec3 boya : source_color = vec3(0.3);
uniform vec3 astar : source_color = vec3(0.4);
uniform float miktar = 0.0;         // dökülme
uniform float pas = 0.0;            // 0 ahşap, 1 demir, 2 pirinç
uniform float puruz = 0.6;
uniform float metal = 0.0;
uniform float tur = 0.0;            // 0 eşya, 1 döşeme, 2 yol halısı, 3 lambri, 4 kumaş, 5 mantar
uniform vec2 duvar = vec2(3.23, 5.3); // koridorun iki duvarı (z)
instance uniform vec3 tohum = vec3(0.0); // aynı örgünün kopyaları başka yerden dökülsün
varying vec3 yer;
varying vec3 yn;

float nz(vec3 p, vec3 agr) { // üç eksenli gürültü: eğri yüzeyde de çekilme olmaz
	float r = 0.0;
	if (agr.x > 0.02) r += texture(gurultu, p.zy).r * agr.x;
	if (agr.y > 0.02) r += texture(gurultu, p.xz + 0.31).r * agr.y;
	if (agr.z > 0.02) r += texture(gurultu, p.xy + 0.67).r * agr.z;
	return r / max((agr.x > 0.02 ? agr.x : 0.0) + (agr.y > 0.02 ? agr.y : 0.0) + (agr.z > 0.02 ? agr.z : 0.0), 0.001);
}
void vertex() {
	yer = VERTEX;
	yn = NORMAL;
	vec3 t = abs(yn.x) > 0.7 ? vec3(0.0, 0.0, -sign(yn.x)) : vec3(abs(yn.y) > 0.7 ? 1.0 : sign(yn.z + 0.001), 0.0, 0.0);
	TANGENT = normalize(t - yn * dot(t, yn));
	BINORMAL = normalize(cross(yn, TANGENT)) * -1.0;
}
void fragment() {
	vec3 agr = pow(abs(normalize(yn)), vec3(6.0));
	agr /= agr.x + agr.y + agr.z;
	vec3 an = abs(yn);
	vec2 u = vec2(dot(yer, vec3(1.0, 0.12, 0.74)), dot(yer, vec3(0.10, 1.0, 0.62)));
	vec2 w = an.x > 0.7 ? vec2(-sign(yn.x) * yer.z, -yer.y) : (an.y > 0.7 ? yer.xz : vec2(sign(yn.z) * yer.x, -yer.y));
	float n1 = nz((yer + tohum) * 0.47 + 0.13, agr);
	float n2 = nz((yer + tohum) * 1.9 + 0.57, agr);
	float n3 = nz((yer + tohum) * 7.7, agr);
	vec3 c = boya;
	float pz = puruz;
	float mt = metal;
	float h = 0.0;
	if (metre > 0.0) {
		c = texture(doku, w / metre).rgb * boya;
		pz = clamp(texture(doku_p, w / metre).g * puruz * 1.15, 0.0, 1.0);
		NORMAL_MAP = texture(doku_n, w / metre).rgb;
		NORMAL_MAP_DEPTH = 1.1;
	}
	float gri = dot(c, vec3(0.33));
	if (tur < 0.5) { // boyalı eşya
		c *= 0.80 + 0.36 * n2;
		float d = n1 * 0.46 + n2 * 0.34 + n3 * 0.20 + miktar;
		float c1 = smoothstep(0.750, 0.762, d);
		float c2 = smoothstep(0.765, 0.785, d + (nz(yer * 3.3 + 0.7, agr) - 0.45) * 0.14);
		vec3 alt;
		float lif = texture(gurultu, vec2(u.x * 0.6 + u.y * 9.0, u.y * 0.5 + u.x * 0.3)).r;
		if (pas < 0.5) alt = mix(vec3(0.24, 0.15, 0.085), vec3(0.10, 0.058, 0.034), smoothstep(0.35, 0.65, lif));
		else if (pas < 1.5) alt = mix(vec3(0.135, 0.068, 0.034), vec3(0.055, 0.034, 0.025), smoothstep(0.35, 0.62, n3)) * (0.7 + 0.7 * n2);
		else alt = mix(vec3(0.10, 0.085, 0.045), vec3(0.09, 0.13, 0.10), smoothstep(0.55, 0.65, n3));
		if (pas > 0.5 && pas < 1.5) { // pas suyu: dökülen yerin altına süzülür
			float ak = nz(yer * 0.47 + 0.13 + vec3(0.0, 0.028, 0.0), agr) * 0.46 + texture(gurultu, vec2(u.x * 5.0, u.y * 0.5)).r * 0.54;
			c = mix(c, c * vec3(0.60, 0.36, 0.22), smoothstep(0.66, 0.90, ak + miktar) * 0.75);
		}
		c = mix(c, mix(astar, boya, 0.35) * (0.5 + 0.4 * n2), c1);
		c = mix(c, alt, c2);
		c *= 1.0 - 0.35 * smoothstep(0.735, 0.75, d) * (1.0 - c1) * 0.6;
		pz = mix(pz * (0.85 + 0.35 * n3), 0.90, max(c1 * 0.6, c2));
		mt *= 1.0 - c2;
		h = -(c1 + c2) * 0.0004 + n3 * 0.0002;
		c *= mix(0.62, 1.0, smoothstep(0.0, 0.22, yer.y + (n2 - 0.5) * 0.2) + step(yer.y, -0.02)); // yere yakın kir
		c = mix(c, vec3(0.20, 0.18, 0.15), smoothstep(0.55, 1.0, yn.y) * 0.45 * (0.5 + n2)); // üstte toz
	} else if (tur < 1.5) { // döşeme: cilası gitmiş, dibi kirli
		c = mix(vec3(gri), c, 0.60) * (1.05 + 0.60 * n1);
		float dv = min(yer.z - duvar.x, duvar.y - yer.z) + (n2 - 0.5) * 0.22;
		c *= mix(0.45, 1.0, smoothstep(0.02, 0.30, dv));
		float cizik = smoothstep(0.82, 0.94, texture(gurultu, vec2(yer.x * 0.7, yer.z * 11.0)).r) * n1;
		c = mix(c, c * 1.55 + 0.012, cizik * 0.8);
		float leke = smoothstep(0.66, 1.0, texture(gurultu, yer.xz * 0.9 + 0.3).r + (n3 - 0.5) * 0.10);
		c *= mix(vec3(1.0), vec3(0.50, 0.44, 0.38), leke * 0.45);
		pz = clamp(pz + 0.22 + 0.15 * n2 - leke * 0.18, 0.34, 1.0);
	} else if (tur < 2.5) { // yol halısı: ortası yürünmekten ağarmış, yer yer ipliği çıkmış
		float orta = (duvar.x + duvar.y) * 0.5 + 0.02;
		float iz = exp(-pow((yer.z - orta + 0.10 * (n1 - 0.5)) / 0.20, 2.0));
		c = mix(c * (0.95 + 0.6 * n1), vec3(0.17, 0.145, 0.115) * (0.6 + 1.4 * gri * 3.0) , iz * (0.18 + 0.30 * n2));
		float del = smoothstep(0.80, 0.85, n1 * 0.35 + n2 * 0.40 + n3 * 0.25 + iz * 0.05);
		float ip = 0.5 + 0.5 * sin(yer.x * 900.0) * sin(yer.z * 900.0);
		c = mix(c, vec3(0.12, 0.095, 0.065) * (0.55 + 0.35 * ip), del * 0.7);
		float leke = smoothstep(0.66, 1.0, texture(gurultu, yer.xz * 0.6 + 0.61).r + (n3 - 0.5) * 0.10);
		c *= mix(1.0, 0.50, leke);
		pz = 0.97 - leke * 0.22;
		h = -del * 0.002;
	} else if (tur < 3.5) { // lambri: vernik yanmış, altından nem yürümüş, küf
		c = mix(vec3(gri), c, 0.72) * (0.75 + 0.50 * n1);
		float d = n1 * 0.44 + n2 * 0.30 + n3 * 0.10 + texture(gurultu, vec2(w.x * 6.0, w.y * 0.4)).r * 0.16;
		float ag = smoothstep(0.66, 0.86, d + (n3 - 0.5) * 0.12);
		c = mix(c, vec3(0.235, 0.165, 0.105) * (0.45 + 4.0 * gri), ag * 0.55); // verniği kalkmış
		float su = smoothstep(0.03, -0.03, yer.y - 0.10 - 0.42 * smoothstep(0.35, 1.0, texture(gurultu, vec2(w.x * 0.30, 0.21)).r));
		float cizgi = 1.0 - smoothstep(0.0, 0.028, abs(yer.y - 0.10 - 0.42 * smoothstep(0.35, 1.0, texture(gurultu, vec2(w.x * 0.30, 0.21)).r)) - 0.004 * n3);
		c *= mix(vec3(1.0), vec3(0.46, 0.44, 0.40), su * 0.8);
		c = mix(c, vec3(0.27, 0.26, 0.23), cizgi * 0.18 * n2 * 1.6); // tuz çizgisi
		c = mix(c, vec3(0.060, 0.070, 0.045), su * smoothstep(0.62, 0.95, n2) * 0.45); // küf
		pz = clamp(mix(pz * 0.95 + 0.16, 0.92, max(ag, su * 0.6)), 0.38, 1.0);
	} else if (tur < 4.5) { // kumaş: güneşte solmuş, su halkaları, toz
		c = mix(c, vec3(gri) * 1.5 + 0.01, 0.30 * n1 + 0.40 * smoothstep(0.60, 1.0, n2));
		float hl = nz(yer * 0.9 + 0.31, agr);
		c *= 1.0 - 0.45 * (1.0 - smoothstep(0.0, 0.018, abs(hl - 0.52)));
		c *= 0.75 + 0.4 * n1;
		c = mix(c, vec3(0.16, 0.14, 0.12), smoothstep(0.4, 0.9, yn.y) * 0.30 * (0.4 + n2));
		pz = 0.96;
	} else { // mantar: güneş ve nem lekeli, iğne delikli
		c = mix(vec3(gri), c, 0.72) * (0.55 + 0.50 * n1);
		float su = smoothstep(0.62, 0.90, texture(gurultu, vec2(yer.x * 0.8, yer.y * 0.35 + 0.4)).r);
		c *= mix(vec3(1.0), vec3(0.62, 0.52, 0.42), su);
		vec2 g = fract(yer.xy * 31.0) - 0.5;
		vec2 hu = floor(yer.xy * 31.0);
		float r = fract(sin(dot(hu, vec2(12.98, 78.2))) * 4375.5);
		c *= 1.0 - 0.75 * step(0.80, r) * (1.0 - smoothstep(0.03, 0.05, length(g + vec2(r - 0.9, fract(r * 57.0) - 0.5) * 0.7)));
		pz = 0.95;
	}
	ALBEDO = c;
	ROUGHNESS = pz;
	METALLIC = mt;
	SPECULAR = 0.38;
	if (metre <= 0.0) {
		vec3 dx = dFdx(VERTEX);
		vec3 dy = dFdy(VERTEX);
		vec3 r1 = cross(dy, NORMAL);
		vec3 r2 = cross(NORMAL, dx);
		float det = dot(dx, r1);
		NORMAL = normalize(abs(det) * NORMAL - sign(det) * (dFdx(h) * r1 + dFdy(h) * r2) * (1.0 - smoothstep(2.0, 5.0, -VERTEX.z)));
	}
}
