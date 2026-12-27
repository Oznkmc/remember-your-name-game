shader_type spatial;
// Eski boyalı kapı ve pervaz: üst üste sürülmüş iki kat boya, altında ahşap. Kenarlar, kolun çevresi ve tekme yeri aşınır.
// COLOR.r çıkıntı (aşınır), COLOR.g oyuk (kir tutar), COLOR.b lif yatay. Desen kapının kendi ölçüsünden gelir, kapıyla birlikte döner.
uniform sampler2D gurultu : filter_linear_mipmap_anisotropic, repeat_enable;
instance uniform vec3 boya_on : source_color = vec3(0.35, 0.22, 0.14);
instance uniform vec3 boya_ic : source_color = vec3(0.35, 0.22, 0.14);
instance uniform vec3 alt_boya : source_color = vec3(0.5, 0.52, 0.42);
instance uniform vec4 hal = vec4(0.0, 0.0, 0.92, 0.0); // tohum, aşınma, kolun x'i (-9 yok), kilit zorlanmış
instance uniform vec2 boy = vec2(0.99, 2.09);
instance uniform float nem = 0.0; // banyo kapısı: şişmiş etek, küf, kireç
varying vec3 yer;
varying vec3 yn;
void vertex() { yer = VERTEX; yn = NORMAL; }
void fragment() {
	bool on = yn.z > 0.0;
	vec3 an = abs(yn);
	vec2 u = an.x > 0.7 ? vec2(yer.z + 3.0, yer.y) : (an.y > 0.7 ? vec2(yer.z + 5.0, yer.x) : yer.xy);
	if (!on) u.x += 1.73;
	vec2 l = COLOR.b > 0.5 && an.y < 0.7 ? u.yx : u; // l.y lif boyunca
	float s = hal.x;
	vec2 k = vec2(s * 0.37, s * 0.61);
	float n1 = texture(gurultu, u * 0.55 + k).r;
	float n2 = texture(gurultu, u * 2.1 + k.yx).r;
	float n3 = texture(gurultu, u * 8.3 + k).r;
	float lif = texture(gurultu, vec2(l.x * 7.0, l.y * 0.35) + k).r;
	float lif2 = texture(gurultu, vec2(l.x * 23.0, l.y * 0.8) + k).r;
	// aşınma
	vec2 kn = min(yer.xy, boy - yer.xy);
	float kenar = hal.z > -5.0 ? 1.0 - smoothstep(0.0, 0.016, min(kn.x, kn.y) + (n3 - 0.5) * 0.02) : 0.0;
	vec2 kf = (yer.xy - vec2(hal.z, 1.00)) * vec2(1.0, 0.62);
	float kol = hal.z > -5.0 ? exp(-dot(kf, kf) / 0.0075) : 0.0;
	vec2 zf = (yer.xy - vec2(hal.z > 0.5 ? boy.x : 0.0, 1.38)) * vec2(1.0, 0.45);
	float zor = hal.w * exp(-dot(zf, zf) / 0.0022);
	float tekme = 1.0 - smoothstep(0.02, 0.34, yer.y);
	float as = hal.y + COLOR.r * 0.15 + kenar * 0.16 + kol * 0.10 + tekme * 0.09 + zor * 0.24 + step(0.7, yn.y) * 0.22 * (1.0 - smoothstep(0.0, 0.05, yer.y));
	float sis = nem * (1.0 - smoothstep(0.10, 0.62, yer.y + (n1 - 0.5) * 0.30)); // suyun çektiği yer
	as += sis * 0.10;
	float d = n1 * 0.44 + n2 * 0.30 + lif * 0.16 + n3 * 0.10 + as;
	float c1 = smoothstep(0.690, 0.700, d);            // üst kat kalkmış
	float c2 = smoothstep(0.700, 0.712, d + (texture(gurultu, u * 1.3 + k * 3.0).r - 0.42) * 0.16 + (n3 - 0.5) * 0.04); // alt kat da
	float dudak = smoothstep(0.670, 0.690, d) * (1.0 - c1);
	// boya çatlakları: lif boyunca ince, kısa
	float ct = texture(gurultu, vec2(l.x * 9.0, l.y * 1.7) + k * 2.0).r;
	float catlak = (1.0 - smoothstep(0.0, 0.020, abs(ct - 0.5))) * smoothstep(0.42, 0.58, n1 + as) * (1.0 - c1);
	vec3 ust = (on ? boya_on : boya_ic) * (0.84 + 0.32 * n1) * (0.93 + 0.14 * lif2);
	ust = mix(ust, vec3(dot(ust, vec3(0.33))) * 1.15, 0.22 * n2); // solma
	vec3 alt = mix(alt_boya, ust, 0.30) * (0.62 + 0.40 * n2);
	vec3 aga = mix(vec3(0.30, 0.19, 0.105), vec3(0.13, 0.075, 0.042), smoothstep(0.35, 0.65, lif)) * (0.75 + 0.5 * lif2);
	vec3 c = mix(mix(ust, alt, c1), aga, c2);
	c *= 1.0 - 0.55 * catlak;
	c = mix(c, c * 1.16, dudak * 0.5);          // kalkan kabuğun ışığa dönen kenarı
	c *= 1.0 - 0.35 * smoothstep(0.712, 0.690, d) * c1;
	// kir: oyuklar, yukarıdan süzülen su, el yağı, ayakkabı izi
	float kir = COLOR.g * (0.55 + 0.45 * n2);
	float su = smoothstep(0.56, 0.72, texture(gurultu, vec2(u.x * 1.3, u.y * 0.10) + k).r) * smoothstep(0.2, 2.0, yer.y);
	float iz = smoothstep(0.60, 0.66, texture(gurultu, vec2(u.x * 1.6, u.y * 9.0) + k.yx).r) * (1.0 - smoothstep(0.10, 0.30, yer.y)) * (1.0 - c2);
	c *= mix(1.0, 0.30, clamp(kir, 0.0, 1.0));
	c *= mix(vec3(1.0), vec3(0.62, 0.54, 0.43), su * 0.65);
	c *= mix(vec3(1.0), vec3(0.48, 0.41, 0.34), clamp(kol * (0.5 + n2) * 1.1, 0.0, 1.0));
	c = mix(c, vec3(0.018, 0.017, 0.016), iz * 0.65);
	c *= mix(0.55, 1.0, smoothstep(0.0, 0.10, yer.y + (n2 - 0.5) * 0.06));
	if (nem > 0.0) {
		float cz = abs(yer.y + (n1 - 0.5) * 0.30 - 0.47);
		c *= mix(vec3(1.0), vec3(0.50, 0.43, 0.32), sis * 0.85);
		c = mix(c, vec3(0.34, 0.30, 0.20), (1.0 - smoothstep(0.0, 0.022, cz)) * 0.35 * n2); // suyun bıraktığı çizgi
		float ks = smoothstep(0.62, 0.90, n3 * 0.45 + n2 * 0.35 + sis * 0.32 + COLOR.g * 0.25);
		c = mix(c, vec3(0.030, 0.036, 0.024), ks * 0.85);
		float kr = smoothstep(0.70, 0.98, texture(gurultu, vec2(u.x * 2.6, u.y * 0.12) + k * 2.0).r);
		c = mix(c, vec3(0.52, 0.51, 0.45), kr * 0.30 * (1.0 - c2)); // kireçli su akıntısı
		float ps = smoothstep(0.55, 0.95, texture(gurultu, vec2(u.x * 5.0 + 0.3, u.y * 0.25)).r) * exp(-pow((yer.x - 0.915) / 0.045, 2.0)) * smoothstep(0.88, 0.80, yer.y) * smoothstep(0.25, 0.75, yer.y);
		c = mix(c, vec3(0.20, 0.085, 0.030), ps * 0.8); // kolun altından inen pas
	}
	ALBEDO = c;
	ROUGHNESS = clamp(mix(mix(0.40 + 0.25 * n2, 0.62, c1), 0.88, c2) + 0.25 * kir + 0.10 * su - kol * 0.14, 0.22, 1.0);
	SPECULAR = 0.42;
	// kabartı: ekrandaki türevden
	float h = -(c1 * 0.00045 + c2 * 0.00045 + catlak * 0.0004) + lif2 * mix(0.00010, 0.00045, c2) + n3 * 0.00012 + sis * (smoothstep(0.35, 0.75, texture(gurultu, u * 5.0 + k).r) * 0.0011 + lif * 0.0009);
	vec3 dx = dFdx(VERTEX);
	vec3 dy = dFdy(VERTEX);
	vec3 r1 = cross(dy, NORMAL);
	vec3 r2 = cross(NORMAL, dx);
	float det = dot(dx, r1);
	vec3 g = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
	float yakin = 1.0 - smoothstep(2.5, 6.0, -VERTEX.z);
	NORMAL = normalize(abs(det) * NORMAL - g * yakin);
}
