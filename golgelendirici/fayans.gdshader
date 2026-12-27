shader_type spatial;
// Ortak banyonun duvarı, yeri ve tavanı: çatlak ve eksik fayans, küflü derz, kireç akıntısı; üstte dökülen boya.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 renk : source_color = vec3(0.72, 0.71, 0.62);
uniform vec3 kusak : source_color = vec3(0.10, 0.19, 0.16);
uniform vec3 boya : source_color = vec3(0.42, 0.47, 0.40);
uniform float ust = 1.65;    // fayansın bittiği yükseklik
uniform float boyut = 0.15;
uniform float nem = 0.0;
varying vec3 yer;
varying vec3 yn;
void vertex() { yer = VERTEX; yn = NORMAL; }
float kar(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
void fragment() {
	vec3 an = abs(yn);
	bool zemin = an.y > 0.7;
	bool tavan = zemin && yn.y < 0.0;
	vec2 w = an.x > 0.7 ? vec2(yer.z, yer.y) : (zemin ? yer.xz : yer.xy);
	vec2 k = an.x > 0.7 ? vec2(0.37, 0.11) + floor(yer.x * 1.3) * 0.17 : vec2(floor(yer.z * 1.3) * 0.13);
	if (zemin) k = vec2(0.71);
	float n1 = texture(gurultu, w * 0.31 + k).r;
	float n2 = texture(gurultu, w * 1.7 + k.yx).r;
	mat2 dn = mat2(vec2(0.82, 0.57), vec2(-0.57, 0.82)); // doku kendini sıralı göstermesin
	float n3 = mix(texture(gurultu, w * 7.9 + k).r, texture(gurultu, dn * w * 4.3 + k).r, 0.5);
	float yuk = zemin ? 0.0 : yer.y;
	float uz = -VERTEX.z;
	vec3 c;
	float pz;
	float h = 0.0;
	float kose = zemin ? 0.0 : 1.0 - smoothstep(0.0, 0.5, yuk + (n2 - 0.5) * 0.3);
	if (!tavan && yuk < ust) {
		vec2 b = vec2(boyut);
		vec2 g = fract(w / b);
		vec2 id = floor(w / b) + floor(k * 37.0);
		float r1 = kar(id);
		float r2 = kar(id + 7.7);
		vec2 e2 = min(g, 1.0 - g) * b;
		float e = min(e2.x, e2.y);
		float gen = max(0.0022, length(fwidth(w)) * 0.7);
		float derz = 1.0 - smoothstep(gen * 0.55, gen * 1.1, e);
		float obek = texture(gurultu, (id + 0.5) * b * 0.55 + 0.4).r;
		float yok = step(0.993 - smoothstep(0.80, 1.0, obek) * 0.22, r1);
		vec3 f = renk;
		if (zemin) f = mod(floor(w.x / b.x) + floor(w.y / b.y), 2.0) < 0.5 ? renk * 0.80 : kusak * 1.1;
		else if (yuk > ust - b.y) f = kusak;
		f *= 0.88 + 0.20 * r2;
		f = mix(f, f * vec3(1.02, 0.95, 0.78), smoothstep(0.3, 1.0, n1) * 0.8); // sararma
		// kılcal çatlaklar (sır) ve bazı fayansta boydan kırık
		float kc = texture(gurultu, w * 5.3 + r2).r;
		float sir = (1.0 - smoothstep(0.0, 0.018, abs(kc - 0.5))) * smoothstep(0.45, 0.8, n2) * (1.0 - smoothstep(1.0, 2.6, uz));
		float r3 = kar(id + 19.3);
		vec2 yo = vec2(cos(r3 * 6.28), sin(r3 * 6.28));
		float kr = abs(dot(g - 0.5, yo) + (r1 - 0.5) * 0.5 + (texture(gurultu, w * 2.3 + r1).r - 0.5) * 0.22);
		float kirik = (1.0 - smoothstep(0.004, 0.012 + uz * 0.004, kr)) * step(0.91 - 0.06 * nem, r2);
		float kopuk = kirik > 0.0 || r2 > 0.88 ? smoothstep(0.70, 0.74, n3 * 0.5 + (1.0 - min(e * 40.0, 1.0)) * 0.5) * step(0.8, r2) : 0.0; // kenardan kopmuş sır
		// derzin rengi: aşağıda ve ıslak yerde kapkara küf
		float kuf = clamp(nem * 0.55 + kose * 0.6 + smoothstep(0.55, 1.0, n1) * 0.7, 0.0, 1.0);
		vec3 dz = mix(vec3(0.27, 0.25, 0.20), vec3(0.030, 0.034, 0.024), kuf * (0.5 + 0.7 * n2));
		c = f;
		c *= 1.0 - 0.40 * sir;
		c = mix(c, vec3(0.05, 0.045, 0.035), kirik * 0.85);
		c = mix(c, vec3(0.42, 0.29, 0.18) * (0.6 + 0.5 * n3), kopuk);
		// kireç ve pas akıntısı
		if (!zemin) {
			float ak = texture(gurultu, vec2(w.x * 2.1, w.y * 0.11) + k).r;
			float kirec = smoothstep(0.62, 0.95, ak) * (0.35 + 0.5 * nem);
			c = mix(c, vec3(0.50, 0.49, 0.43), kirec * (0.4 + 0.5 * n3) * (yuk > ust - b.y ? 0.45 : 1.0));
			float ps = smoothstep(0.80, 0.98, texture(gurultu, vec2(w.x * 1.3 + 0.5, w.y * 0.07) + k).r);
			c *= mix(vec3(1.0), vec3(0.66, 0.42, 0.24), ps * 0.7);
		}
		float kir = zemin ? smoothstep(0.25, 0.95, n1) * 0.65 + 0.15 : kose * 0.9 + smoothstep(0.45, 1.0, n1) * 0.45 + 0.10;
		kir += (1.0 - smoothstep(0.0, 0.016, e)) * 0.35; // derz dibinde birikir
		c *= mix(vec3(1.0), vec3(0.36, 0.31, 0.22), clamp(kir, 0.0, 1.0) * (0.55 + 0.5 * n2));
		c = mix(c, dz, derz);
		vec3 hc = vec3(0.150, 0.138, 0.112) * (0.45 + 0.7 * n3) * (0.88 + 0.14 * sin(w.y * 260.0 + n2 * 9.0));
		c = mix(c, hc, yok * (1.0 - derz * 0.3));
		c *= 1.0 - 0.45 * yok * (1.0 - smoothstep(0.0, 0.010, e2.y)) ;
		pz = mix(0.13 + 0.30 * clamp(kir, 0.0, 1.0) * n2 + 0.12 * n3, 0.92, max(max(derz, yok), kopuk));
		if (zemin) { // ıslak yerler parlar
			float su = smoothstep(0.52, 0.72, texture(gurultu, w * 0.42 + 0.2).r + nem * 0.18);
			pz = mix(pz + 0.18, 0.05, su * (1.0 - yok));
			c *= 1.0 - 0.35 * su;
			h -= derz * 0.0010 * (1.0 - su);
		} else h -= derz * 0.0012;
		h -= yok * 0.005 + kirik * 0.0006 + kopuk * 0.0008;
		h += (r2 - 0.5) * 0.02 * dot(g - 0.5, vec2(r1 - 0.5, fract(r1 * 9.0) - 0.5)) * boyut; // hiçbiri aynı düzlemde değil
	} else { // boyalı sıva
		float d = n1 * 0.44 + n2 * 0.34 + n3 * 0.22 + (tavan ? 0.05 : 0.02) + nem * 0.05;
		float c1 = smoothstep(0.715, 0.725, d);
		float c2 = smoothstep(0.80, 0.815, d);
		c = boya * (0.80 + 0.30 * n2);
		float ak = tavan ? n1 : texture(gurultu, vec2(w.x * 0.9, w.y * 0.13) + k).r;
		c *= mix(vec3(1.0), vec3(0.62, 0.54, 0.38), smoothstep(0.45, 0.95, ak) * 0.8);
		c = mix(c, vec3(0.30, 0.285, 0.23) * (0.7 + 0.4 * n3), c1);
		c = mix(c, vec3(0.23, 0.20, 0.165) * (0.6 + 0.6 * n3), c2);
		float bn = texture(gurultu, w * 0.55 + 0.83).r;
		float kuf = smoothstep(0.62 - nem * 0.14, 0.95, bn * 0.52 + texture(gurultu, dn * w * 1.27 + 0.3).r * 0.30 + n3 * 0.18 + (tavan ? 0.06 : smoothstep(2.3, 2.85, yuk) * 0.16));
		c = mix(c, vec3(0.032, 0.038, 0.028), kuf * 0.85);
		c *= 1.0 - 0.4 * smoothstep(0.69, 0.715, d) * (1.0 - c1);
		pz = mix(0.55 + 0.2 * n3, 0.93, max(c1, kuf));
		h = -(c1 + c2 * 1.6) * 0.0011 + n3 * 0.0006;
	}
	ALBEDO = c;
	ROUGHNESS = pz;
	SPECULAR = 0.5;
	vec3 dx = dFdx(VERTEX);
	vec3 dy = dFdy(VERTEX);
	vec3 r1v = cross(dy, NORMAL);
	vec3 r2v = cross(NORMAL, dx);
	float det = dot(dx, r1v);
	NORMAL = normalize(abs(det) * NORMAL - sign(det) * (dFdx(h) * r1v + dFdy(h) * r2v) * (1.0 - smoothstep(2.0, 5.5, uz)));
}
