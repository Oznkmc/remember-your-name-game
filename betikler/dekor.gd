class_name Dekor
extends RefCounted
## Eşya kütüphanesi. Her işlev verilen mekâna duran bir eşya kurar; Mekan.birlestir() sonra hepsini toplar.

static func supurgelik(m: Mekan, gen: float, der: float, renk: String, boy := 0.14, lambri := 0.0, kapi := Vector2.ZERO, kapi_z := 1.0) -> void:
	## Duvar dibi çıtası; lambri > 0 ise o yüksekliğe kadar tahta kaplama. kapi: güney duvarında boş bırakılan x aralığı.
	var mz := m.malz(renk, {"desen": 2, "olcu": Vector2(1.6, 0.4), "kir": 0.5})
	var lm := m.malz(renk, {"desen": 5, "olcu": Vector2(3.0, 0.13), "kir": 0.6})
	for s: float in [-1.0, 1.0]:
		var par := [[-gen * 0.5, gen * 0.5]]
		if kapi != Vector2.ZERO and s == kapi_z:
			par = [[-gen * 0.5, kapi.x], [kapi.y, gen * 0.5]]
		for p: Array in par:
			var u: float = p[1] - p[0]
			var x: float = (p[0] + p[1]) * 0.5
			var z := s * der * 0.5
			m.kutu(Vector3(u, boy, 0.03), Vector3(x, boy * 0.5, z - s * 0.015), mz)
			if lambri > 0.0:
				m.kutu(Vector3(u, lambri, 0.014), Vector3(x, lambri * 0.5, z - s * 0.007), lm)
				m.kutu(Vector3(u, 0.045, 0.04), Vector3(x, lambri, z - s * 0.02), mz)
		m.kutu(Vector3(0.03, boy, der), Vector3(s * (gen * 0.5 - 0.015), boy * 0.5, 0), mz)
		if lambri > 0.0:
			m.kutu(Vector3(0.014, lambri, der), Vector3(s * (gen * 0.5 - 0.007), lambri * 0.5, 0), lm)
			m.kutu(Vector3(0.04, 0.045, der), Vector3(s * (gen * 0.5 - 0.02), lambri, 0), mz)

static func tavan_citasi(m: Mekan, gen: float, der: float, yuk: float, renk: String) -> void:
	var mz := m.malz(renk, {"kir": 0.7})
	for s: float in [-1.0, 1.0]:
		m.kutu(Vector3(gen, 0.10, 0.07), Vector3(0, yuk - 0.05, s * (der * 0.5 - 0.035)), mz)
		m.kutu(Vector3(0.07, 0.10, der), Vector3(s * (gen * 0.5 - 0.035), yuk - 0.05, 0), mz)

static func kablo(m: Mekan, a: Vector3, b: Vector3, sarkma := 0.25, r := 0.008, renk := "17171b", adet := 7, eb: Node3D = null) -> void:
	var n := []
	for i in adet + 1:
		var t := i / float(adet)
		n.append(a.lerp(b, t) - Vector3(0, sarkma * 4.0 * t * (1.0 - t), 0))
	ince(m, n, r, m.malz(renk, {"kir": 0.1}), eb)

## Hortumdan ucuz: dört köşeli çubuklar.
static func ince(m: Mekan, n: Array, r: float, mz: Material, eb: Node3D = null) -> void:
	for i in n.size() - 1:
		var a: Vector3 = n[i]
		var b: Vector3 = n[i + 1]
		var c := BoxMesh.new()
		c.size = Vector3(r * 2, a.distance_to(b) + r, r * 2)
		var k := m.ag(c, (a + b) * 0.5, mz, eb if eb else m)
		var y := (b - a).normalized()
		k.quaternion = Quaternion(Vector3.UP, y) if absf(y.y) < 0.9999 else Quaternion.IDENTITY

static func boru(m: Mekan, n: Array, r: float, mz: Material, kelepce := 1.4) -> void:
	m.hortum(n, r, mz)
	for i in n.size() - 1:
		var a: Vector3 = n[i]
		var b: Vector3 = n[i + 1]
		var y := (b - a).normalized()
		var don := Quaternion(Vector3.UP, y) if absf(y.y) < 0.9999 else Quaternion.IDENTITY
		var k := maxi(1, int(a.distance_to(b) / kelepce))
		for j in k:
			var s := m.silindir(r * 1.35, r * 0.7, a.lerp(b, (j + 0.5) / k), mz, m, Vector3.ZERO, -1, 12)
			s.quaternion = don

static func vana(m: Mekan, yer: Vector3, don := Vector3.ZERO, r := 0.13, renk := "a3452c") -> void:
	var g := m.grup(yer, don)
	var mz := m.malz(renk, {"parlak": 0.6, "kir": 0.4})
	var t := TorusMesh.new()
	t.inner_radius = r * 0.78
	t.outer_radius = r
	t.rings = 18
	t.ring_segments = 8
	m.ag(t, Vector3.ZERO, mz, g)
	for i in 2:
		m.kutu(Vector3(r * 1.8, 0.014, 0.022), Vector3.ZERO, mz, false, g, Vector3(0, i * 90, 0))
	m.silindir(0.016, 0.14, Vector3(0, -0.06, 0), mz, g, Vector3.ZERO, -1, 8)

static func gosterge(m: Mekan, yer: Vector3, don := Vector3.ZERO, r := 0.12, aci := 40.0) -> void:
	var g := m.grup(yer, don)
	m.silindir(r, 0.05, Vector3.ZERO, m.malz("8a7a55", {"parlak": 0.8}), g, Vector3(90, 0, 0), -1, 18)
	m.silindir(r * 0.84, 0.052, Vector3(0, 0, 0.003), m.malz("ddd2b6", {"kir": 0.25}), g, Vector3(90, 0, 0), -1, 18)
	m.kutu(Vector3(r * 0.09, r * 0.72, 0.006), Vector3(sin(deg_to_rad(aci)) * -r * 0.3, cos(deg_to_rad(aci)) * r * 0.3, 0.032), m.malz("a3302a", {"kir": 0.0}), false, g, Vector3(0, 0, aci))
	for i in 7:
		var a := deg_to_rad(-120 + i * 40)
		m.kutu(Vector3(0.006, r * 0.16, 0.004), Vector3(sin(a) * r * 0.68, cos(a) * r * 0.68, 0.03), m.malz("2b2622", {"kir": 0.0}), false, g, Vector3(0, 0, -rad_to_deg(a)))

static func radyator(m: Mekan, yer: Vector3, don := Vector3.ZERO, dilim := 9, yuk := 0.62) -> void:
	var g := m.grup(yer, don)
	var mz := m.malz("8a867a", {"kir": 0.9, "parlak": 0.3})
	for i in dilim:
		m.silindir(0.036, yuk, Vector3((i - (dilim - 1) * 0.5) * 0.08, 0.10 + yuk * 0.5, 0), mz, g, Vector3.ZERO, -1, 10)
	for y: float in [0.14, 0.06 + yuk]:
		m.silindir(0.022, dilim * 0.08 + 0.1, Vector3(0, y, 0), mz, g, Vector3(0, 0, 90), -1, 8)
	m.silindir(0.016, 0.12, Vector3(dilim * 0.04 + 0.05, 0.06, 0), mz, g, Vector3.ZERO, -1, 8)

static func kasa(m: Mekan, yer: Vector3, boy: Vector3, derece := 0.0, renk := "6a523a", kati := true) -> void:
	var g := m.grup(yer, Vector3(0, derece, 0))
	var mz := m.malz(renk, {"desen": 2, "olcu": Vector2(1.1, 0.13), "kir": 0.6})
	var ct := m.malz("4a3828", {"desen": 2, "olcu": Vector2(1.4, 0.3), "kir": 0.5})
	m.kutu(boy, Vector3(0, boy.y * 0.5, 0), mz, false, g)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			m.kutu(Vector3(0.05, boy.y + 0.01, 0.05), Vector3(x * boy.x * 0.5, boy.y * 0.5, z * boy.z * 0.5), ct, false, g)
		for y: float in [0.04, boy.y - 0.04]:
			m.kutu(Vector3(boy.x, 0.05, 0.03), Vector3(0, y, x * boy.z * 0.5), ct, false, g)
			m.kutu(Vector3(0.03, 0.05, boy.z), Vector3(x * boy.x * 0.5, y, 0), ct, false, g)
	if kati:
		m.engel(boy * Vector3(1.05, 1, 1.05), yer + Vector3(0, boy.y * 0.5, 0))

static func varil(m: Mekan, yer: Vector3, renk := "4b5a58", r := 0.29, h := 0.86) -> void:
	var mz := m.malz(renk, {"kir": 0.9, "parlak": 0.4})
	m.silindir(r, h, yer + Vector3(0, h * 0.5, 0), mz, m, Vector3.ZERO, -1, 20)
	for y: float in [0.03, 0.34, 0.66, 0.97]:
		m.silindir(r * 1.045, 0.03, yer + Vector3(0, h * y, 0), mz, m, Vector3.ZERO, -1, 20)
	m.silindir(r * 0.92, 0.02, yer + Vector3(0, h * 0.995, 0), m.malz("26292b", {"kir": 0.6}), m, Vector3.ZERO, -1, 20)
	m.engel(Vector3(r * 1.8, h, r * 1.8), yer + Vector3(0, h * 0.5, 0))

static func sise(m: Mekan, yer: Vector3, renk := "2f4a3a", h := 0.26, eb: Node3D = null) -> void:
	var mz := m.malz(renk, {"parlak": 1.0, "kir": 0.2})
	var e: Node3D = eb if eb else m
	m.silindir(h * 0.15, h * 0.58, yer + Vector3(0, h * 0.29, 0), mz, e, Vector3.ZERO, -1, 12)
	m.silindir(h * 0.15, h * 0.16, yer + Vector3(0, h * 0.66, 0), mz, e, Vector3.ZERO, h * 0.055, 12)
	m.silindir(h * 0.055, h * 0.28, yer + Vector3(0, h * 0.86, 0), mz, e, Vector3.ZERO, -1, 10)
	m.silindir(h * 0.153, h * 0.26, yer + Vector3(0, h * 0.30, 0), m.malz("c9bd9c", {"kir": 0.4}), e, Vector3.ZERO, -1, 12)

static func kagit_yigini(m: Mekan, yer: Vector3, adet: int, tohum := 1, boy := Vector2(0.21, 0.29), eb: Node3D = null) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = tohum
	var y := yer.y
	for i in adet:
		var h := r.randf_range(0.008, 0.03)
		m.kutu(Vector3(boy.x, h, boy.y), Vector3(yer.x + r.randf_range(-0.02, 0.02), y + h * 0.5, yer.z + r.randf_range(-0.02, 0.02)), m.malz(["d3c8ab", "c4b897", "b9ad8d", "8f6f4c", "a3483a", "6f7f78"][r.randi() % 6], {"kir": 0.3}), false, eb if eb else m, Vector3(0, r.randf_range(-14, 14), 0))
		y += h

static func kagit_sac(m: Mekan, merkez: Vector3, yari: Vector2, adet: int, tohum := 3) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = tohum
	for i in adet:
		var b := Vector3(r.randf_range(0.12, 0.21), 0.003, r.randf_range(0.17, 0.29))
		m.kutu(b, merkez + Vector3(r.randf_range(-yari.x, yari.x), 0.004 + i * 0.0006, r.randf_range(-yari.y, yari.y)), m.malz(["d3c8ab", "c4b897", "cfc6b4"][r.randi() % 3], {"kir": 0.4}), false, m, Vector3(0, r.randf_range(0, 360), 0))

static func burusuk(m: Mekan, yer: Vector3, r := 0.045) -> void:
	var c := SphereMesh.new()
	c.radius = r
	c.height = r * 1.7
	c.radial_segments = 6
	c.rings = 3
	m.ag(c, yer + Vector3(0, r * 0.8, 0), m.malz("cfc6b0", {"kir": 0.1}), m, Vector3(yer.x * 900, yer.z * 700, 30))

static func dosya_dolabi(m: Mekan, yer: Vector3, derece: float, renk: String, etiket: String, tasan := false) -> void:
	var g := m.grup(yer, Vector3(0, derece, 0))
	var mz := m.malz(renk, {"kir": 0.7, "parlak": 0.35})
	var kn := m.malz("20231f", {"kir": 0.2})
	m.kutu(Vector3(0.5, 1.32, 0.56), Vector3(0, 0.66, 0), mz, false, g)
	for i in 4:
		var acik := 0.26 if tasan and i == 2 else (0.10 if tasan and i == 3 else 0.0)
		m.kutu(Vector3(0.45, 0.29, 0.02 + acik), Vector3(0, 0.18 + i * 0.32, 0.285 + acik * 0.5), mz, false, g)
		if acik > 0.0:
			m.kutu(Vector3(0.41, 0.01, acik - 0.02), Vector3(0, 0.325 + i * 0.32, 0.285 + acik * 0.5), kn, false, g)
			for k in 5:
				m.kutu(Vector3(0.36, 0.13, 0.008), Vector3(0.01 * (k % 3), 0.33 + i * 0.32, 0.30 + k * acik * 0.17), m.malz(["d3c8ab", "b9ad8d", "a3483a"][k % 3], {"kir": 0.2}), false, g, Vector3(k * 6 - 14, 0, k * 3 - 6))
		m.kutu(Vector3(0.13, 0.018, 0.03), Vector3(0, 0.14 + i * 0.32, 0.305 + acik), m.malz("b09a62", {"parlak": 0.9}), false, g)
		m.kutu(Vector3(0.12, 0.05, 0.006), Vector3(0, 0.23 + i * 0.32, 0.298 + acik), m.malz("cfc5aa", {"kir": 0.2}), false, g)
	m.yazi(etiket, yer + Vector3(0, 1.375, 0) + Basis(Vector3.UP, deg_to_rad(derece)) * Vector3(0, 0, 0.285), 0.075, "d8d0bf", Vector3(0, derece, 0))
	var b := Basis(Vector3.UP, deg_to_rad(derece))
	m.engel(Vector3(0.56, 1.4, 0.56) if absf(b.z.z) > 0.7 or absf(b.z.x) > 0.7 else Vector3(0.7, 1.4, 0.7), yer + Vector3(0, 0.7, 0))

static func hali(m: Mekan, yer: Vector3, boy: Vector2, derece: float, a: String, b: String, c: String) -> void:
	var g := m.grup(yer, Vector3(0, derece, 0))
	var k := {"kir": 0.7}
	m.kutu(Vector3(boy.x, 0.012, boy.y), Vector3(0, 0.006, 0), m.malz(a, k), false, g)
	m.kutu(Vector3(boy.x - 0.16, 0.002, boy.y - 0.16), Vector3(0, 0.0135, 0), m.malz(b, k), false, g)
	m.kutu(Vector3(boy.x - 0.24, 0.002, boy.y - 0.24), Vector3(0, 0.0155, 0), m.malz(a, k), false, g)
	for i in 3:
		var s := boy.y * (0.44 - i * 0.12)
		m.kutu(Vector3(s, 0.002, s), Vector3(0, 0.0175 + i * 0.002, 0), m.malz([c, b, a][i], k), false, g, Vector3(0, 45, 0))
	for x: float in [-1.0, 1.0]:
		var s := boy.y * 0.20
		m.kutu(Vector3(s, 0.002, s), Vector3(x * boy.x * 0.33, 0.0175, 0), m.malz(c, k), false, g, Vector3(0, 45, 0))
		for i in int(boy.y / 0.045):
			m.kutu(Vector3(0.05, 0.004, 0.012), Vector3(x * (boy.x * 0.5 + 0.022), 0.004, -boy.y * 0.5 + 0.02 + i * 0.045), m.malz("b9ad8d", {"kir": 0.4}), false, g, Vector3(0, (i * 37) % 23 - 11, 0))

static func aski(m: Mekan, yer: Vector3, palto: String) -> void:
	var ah := m.malz("3a281d", {"desen": 2, "olcu": Vector2(3, 0.2), "kir": 0.3})
	m.silindir(0.024, 1.78, yer + Vector3(0, 0.89, 0), ah, m, Vector3.ZERO, -1, 10)
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		var d := Vector3(cos(a), 0, sin(a))
		m.hortum([yer + Vector3(0, 0.16, 0), yer + d * 0.26 + Vector3(0, 0.02, 0)], 0.018, ah)
		m.hortum([yer + Vector3(0, 1.62, 0), yer + d * 0.13 + Vector3(0, 1.66, 0), yer + d * 0.17 + Vector3(0, 1.74, 0)], 0.013, ah)
	if palto != "":
		var p := m.malz(palto, {"kir": 0.5, "desen": 3, "ikinci": Color(palto).darkened(0.16).to_html(false), "olcu": Vector2(0.09, 1)})
		m.silindir(0.23, 0.95, yer + Vector3(0.06, 1.10, 0.10), p, m, Vector3(3, 0, 0), 0.09, 9)
		m.silindir(0.07, 0.62, yer + Vector3(-0.13, 1.15, 0.12), p, m, Vector3(0, 0, -8), 0.055, 8)
		m.silindir(0.19, 0.018, yer + Vector3(0, 1.80, 0), m.malz("26262b", {"kir": 0.3}), m, Vector3(4, 0, 5), -1, 18)
		m.silindir(0.115, 0.12, yer + Vector3(0, 1.86, 0), m.malz("26262b", {"kir": 0.3}), m, Vector3(4, 0, 5), 0.10, 18)

static func ag_orumcek(m: Mekan, kose: Vector3, dx: float, dz: float, boy := 0.5) -> void:
	## Tavan köşesinde örümcek ağı.
	var mz := m.isikli("9a9da6", 0.55)
	var u := [Vector3(dx * boy, 0, 0), Vector3(dx * boy * 0.62, -boy * 0.35, dz * boy * 0.25), Vector3(dx * boy * 0.42, -boy * 0.55, dz * boy * 0.42), Vector3(dx * boy * 0.25, -boy * 0.35, dz * boy * 0.62), Vector3(0, 0, dz * boy)]
	for v: Vector3 in u:
		ince(m, [kose, kose + v], 0.0012, mz)
	for k: float in [0.35, 0.6, 0.85]:
		for i in 4:
			var a: Vector3 = kose + u[i] * k
			var b: Vector3 = kose + u[i + 1] * k
			ince(m, [a, (a + b) * 0.5 + (kose - (a + b) * 0.5) * 0.12, b], 0.001, mz)

static func afis(m: Mekan, yer: Vector3, don: Vector3, boy: Vector2, zemin: String, yaz: String, metin: String, olcek: float, yirtik := true) -> void:
	var g := m.grup(yer, don)
	m.kutu(Vector3(boy.x, boy.y, 0.006), Vector3.ZERO, m.malz(zemin, {"kir": 0.6}), false, g)
	if yirtik:
		m.kutu(Vector3(boy.x * 0.24, boy.x * 0.24, 0.008), Vector3(boy.x * 0.5, -boy.y * 0.5, 0.001), m.malz(Color(zemin).lightened(0.25).to_html(false), {"kir": 0.2}), false, g, Vector3(0, 0, 45))
	var b := Basis.from_euler(don * (PI / 180.0))
	m.yazi(metin, yer + b * Vector3(0, 0, 0.006), olcek, yaz, don)

static func zincir(m: Mekan, ust: Vector3, boy: float, kanca := true) -> void:
	var mz := m.malz("3a3c42", {"parlak": 0.7, "kir": 0.5})
	for i in int(boy / 0.07):
		m.kutu(Vector3(0.034, 0.075, 0.01), ust - Vector3(0, 0.035 + i * 0.07, 0), mz, false, m, Vector3(0, 90 * (i % 2), 0))
	if kanca:
		var a := ust - Vector3(0, boy + 0.02, 0)
		m.hortum([a, a - Vector3(0, 0.08, 0), a + Vector3(0.05, -0.14, 0), a + Vector3(0.10, -0.08, 0)], 0.012, mz)

static func kova(m: Mekan, yer: Vector3, renk := "6f7579") -> void:
	var mz := m.malz(renk, {"parlak": 0.6, "kir": 0.7})
	m.silindir(0.11, 0.26, yer + Vector3(0, 0.13, 0), mz, m, Vector3.ZERO, 0.15, 18)
	m.silindir(0.135, 0.004, yer + Vector3(0, 0.258, 0), m.malz("2c3a44", {"parlak": 1.0, "kir": 0.0}), m, Vector3.ZERO, -1, 18)
	m.silindir(0.156, 0.016, yer + Vector3(0, 0.262, 0), mz, m, Vector3.ZERO, -1, 18)

static func pervane(m: Mekan, r: float, kanat: int, renk: String, genislik := 0.34) -> Node3D:
	## Dönen pervane; XY düzleminde. Döndürmek çağırana kalır.
	var g := Node3D.new()
	g.set_meta("oynar", true)
	var mz := m.malz(renk, {"parlak": 0.5, "kir": 0.7})
	m.silindir(r * 0.16, 0.12, Vector3.ZERO, mz, g, Vector3(90, 0, 0), -1, 16)
	for i in kanat:
		var k := Node3D.new()
		k.rotation_degrees.z = 360.0 * i / kanat
		g.add_child(k)
		m.kutu(Vector3(r * genislik, r * 0.86, 0.012), Vector3(0, r * 0.55, 0), mz, false, k, Vector3(0, 24, 0))
	m.add_child(g)
	return g
