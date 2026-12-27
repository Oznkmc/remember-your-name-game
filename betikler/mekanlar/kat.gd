class_name Kat
extends Mekan
## Büyük bir mekânın kendi başına toplanan, görünmeyince çizilmeyen parçası.

var _kurucu: Callable

func _init(kurucu: Callable) -> void:
	_kurucu = kurucu
	ortamli = false
	oynanir = false

func kur() -> void:
	_kurucu.call(self)

## Z sabit bir duvar; delikler: [x orta, genişlik, alt, üst]
func delikli_duvar(x0: float, x1: float, z: float, yuk: float, delikler: Array, mz: Material, kal := 0.2, y0 := 0.0) -> void:
	var x := x0
	for d: Array in delikler:
		var a: float = d[0] - d[1] * 0.5
		var b: float = d[0] + d[1] * 0.5
		kutu(Vector3(a - x, yuk, kal), Vector3((a + x) * 0.5, y0 + yuk * 0.5, z), mz, true)
		if d[2] > 0.0:
			kutu(Vector3(d[1], d[2], kal), Vector3(d[0], y0 + d[2] * 0.5, z), mz, true)
		kutu(Vector3(d[1], yuk - d[3], kal), Vector3(d[0], y0 + (yuk + d[3]) * 0.5, z), mz)
		x = b
	kutu(Vector3(x1 - x, yuk, kal), Vector3((x1 + x) * 0.5, y0 + yuk * 0.5, z), mz, true)

func sandalye(yer: Vector3, derece: float, renk := "4a3222") -> void:
	var a := malz(renk, {"desen": 2, "olcu": Vector2(0.5, 0.1), "kir": 0.4, "parlak": 0.2})
	var g := grup(yer, Vector3(0, derece, 0))
	kutu(Vector3(0.42, 0.045, 0.42), Vector3(0, 0.44, -0.02), a, false, g)
	for x: float in [-0.18, 0.18]:
		kutu(Vector3(0.04, 0.44, 0.04), Vector3(x, 0.22, 0.16), a, false, g)
		kutu(Vector3(0.04, 0.95, 0.04), Vector3(x, 0.475, -0.20), a, false, g)
	for y: float in [0.66, 0.78, 0.90]:
		kutu(Vector3(0.36, 0.06, 0.025), Vector3(0, y, -0.20), a, false, g)
	engel(Vector3(0.44, 0.5, 0.44), yer + Vector3(0, 0.25, 0))

func masa(yer: Vector3, r := 0.42, ortu := "") -> void:
	var a := malz("4a3222", {"desen": 2, "olcu": Vector2(0.9, 0.14), "kir": 0.4, "parlak": 0.3})
	silindir(r, 0.035, yer + Vector3(0, 0.725, 0), a if ortu == "" else malz(ortu, {"desen": 4, "ikinci": "cfc5aa", "olcu": Vector2(0.09, 0.09), "kir": 0.3}), self, Vector3.ZERO, -1, 24)
	silindir(0.035, 0.7, yer + Vector3(0, 0.36, 0), malz("2b2c32", {"parlak": 0.4}), self, Vector3.ZERO, -1, 10)
	silindir(0.22, 0.03, yer + Vector3(0, 0.02, 0), malz("2b2c32", {"parlak": 0.4}), self, Vector3.ZERO, 0.14, 14)
	engel(Vector3(r * 1.5, 0.74, r * 1.5), yer + Vector3(0, 0.37, 0))

func koltuk(yer: Vector3, derece: float, renk: String) -> void:
	var k := malz(renk, {"kir": 0.45})
	var g := grup(yer, Vector3(0, derece, 0))
	kutu(Vector3(0.62, 0.26, 0.62), Vector3(0, 0.30, 0), k, false, g)
	kutu(Vector3(0.56, 0.10, 0.54), Vector3(0, 0.43, 0.03), k, false, g)
	kutu(Vector3(0.74, 0.78, 0.16), Vector3(0, 0.62, -0.33), k, false, g, Vector3(-6, 0, 0))
	for x: float in [-0.38, 0.38]:
		kutu(Vector3(0.15, 0.38, 0.66), Vector3(x, 0.36, 0), k, false, g)
		silindir(0.085, 0.66, Vector3(x, 0.55, 0), k, g, Vector3(90, 0, 0), -1, 12)
	engel(Vector3(0.8, 0.5, 0.8), yer + Vector3(0, 0.25, 0))

## Oturan biri: uğraşı ve elindekiyle.
func oturan(id: String, yer: Vector3, derece: float, ugras: String, ad := "") -> Kisi:
	var k := Kisi.yarat(id)
	k.eylem = "otur"
	k.ugras = ugras
	k.position = yer
	k.rotation_degrees.y = derece
	add_child(k)
	if ugras == "cay":
		k.eline_ver("sag", k._el_esyasi("fincan"))
	kisiler[ad if ad != "" else id] = k
	return k

func cay(yer: Vector3, kahve := false) -> void:
	silindir(0.055, 0.008, yer + Vector3(0, 0.004, 0), malz("d6ccb2", {"parlak": 0.7, "kir": 0.1}), self, Vector3.ZERO, -1, 14)
	if kahve:
		silindir(0.024, 0.05, yer + Vector3(0, 0.033, 0), malz("d6ccb2", {"parlak": 0.7, "kir": 0.1}), self, Vector3.ZERO, 0.034, 14)
		silindir(0.030, 0.004, yer + Vector3(0, 0.057, 0), malz("3a2012", {"kir": 0.0, "parlak": 0.6}), self, Vector3.ZERO, -1, 14)
	else:
		silindir(0.020, 0.045, yer + Vector3(0, 0.030, 0), malz("a8421c", {"kir": 0.0, "parlak": 1.0, "isima": "3a1004"}), self, Vector3.ZERO, 0.016, 12)
		silindir(0.016, 0.035, yer + Vector3(0, 0.070, 0), malz("b8542a", {"kir": 0.0, "parlak": 1.0, "isima": "3a1004"}), self, Vector3.ZERO, 0.026, 12)

func kahvalti(yer: Vector3) -> void:
	var tabak := malz("d6ccb2", {"parlak": 0.7, "kir": 0.1})
	silindir(0.09, 0.014, yer + Vector3(0, 0.007, 0), tabak, self, Vector3.ZERO, 0.12, 18)
	kure(0.045, yer + Vector3(-0.04, 0.018, 0.02), malz("efe8d8", {"kir": 0.0}), self, 0.35)
	kure(0.020, yer + Vector3(-0.04, 0.030, 0.02), malz("e8a42c", {"kir": 0.0, "parlak": 0.8}), self, 0.8)
	for i in 5:
		kure(0.011, yer + Vector3(0.045 + 0.022 * cos(i * 1.3), 0.024, 0.022 * sin(i * 1.3)), malz("23241c", {"parlak": 1.0, "kir": 0.0}))
	kutu(Vector3(0.05, 0.022, 0.04), yer + Vector3(0.01, 0.026, -0.055), malz("e9e2c8", {"kir": 0.0}))
	var t := TorusMesh.new() # simit
	t.inner_radius = 0.030
	t.outer_radius = 0.062
	t.rings = 16
	t.ring_segments = 8
	ag(t, yer + Vector3(0.17, 0.016, 0.06), malz("9a5a28", {"kir": 0.2}))

## Bitki yaprağı: ucuz, yassı küre.
func yaprak(yer: Vector3, r: float, renk: String, don: Vector3) -> void:
	if not _bicim.has("yaprak"):
		var s := SphereMesh.new()
		s.radius = 1.0
		s.height = 0.30
		s.radial_segments = 6
		s.rings = 3
		_bicim["yaprak"] = s
	var n := ag(_bicim["yaprak"], yer, malz(renk, {"kir": 0.1}), self, don)
	n.scale = Vector3(r, r, r * 0.55)

func saksi(yer: Vector3, r := 0.13, renk := "a5553a") -> void:
	silindir(r * 0.7, r * 1.6, yer + Vector3(0, r * 0.8, 0), malz(renk, {"kir": 0.5}), self, Vector3.ZERO, r, 14)
	silindir(r * 1.08, r * 0.28, yer + Vector3(0, r * 1.55, 0), malz(renk, {"kir": 0.5}), self, Vector3.ZERO, -1, 14)
	silindir(r * 0.92, 0.01, yer + Vector3(0, r * 1.70, 0), malz("33261d"), self, Vector3.ZERO, -1, 14)

func bitki(yer: Vector3, boy: float, adet: int, tohum: int, renkler: Array) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = tohum
	for i in adet:
		var a := i * 2.4 + r.randf() * 0.5
		var h := boy * r.randf_range(0.35, 1.0)
		var u := yer + Vector3(cos(a) * h * 0.42, h, sin(a) * h * 0.42)
		hortum([yer, yer.lerp(u, 0.5) + Vector3(0, h * 0.10, 0), u], 0.005, malz("4c6a3a", {"kir": 0.1}))
		for k in 3:
			yaprak(yer.lerp(u, 0.55 + k * 0.22) + Vector3(cos(a + k * 2.0), 0.3, sin(a + k * 2.0)) * 0.05, r.randf_range(0.055, 0.10), renkler[r.randi() % renkler.size()], Vector3(r.randf_range(-35, 35), rad_to_deg(-a) + k * 70, r.randf_range(-30, 30)))
