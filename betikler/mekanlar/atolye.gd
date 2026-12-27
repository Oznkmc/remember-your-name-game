class_name Atolye
extends Mekan

var gece := false
var ciger: Node3D
var _kirmizi: Array[OmniLight3D] = []
var _siren := 0.0
var _dikis: AudioStreamPlayer3D
var _pervane: Node3D
var _hat: MultiMesh
var _kanca: MultiMesh
var _kazan_isik: OmniLight3D
const HAT := [Vector3(-6.4, 3.9, -5.6), Vector3(6.2, 3.9, -5.6), Vector3(6.2, 3.9, 4.0), Vector3(-6.4, 3.9, 4.0)]

func kur() -> void:
	if oynanir:
		gece = Oyun.kosul("gece")
	ortam.ambient_light_color = Color("5c6a82") if gece else Color("7c8794")
	ortam.ambient_light_energy = 0.62 if gece else 0.85
	ortam.fog_light_color = Color("14171f") if gece else Color("2c3036")
	ortam.fog_density = 0.85
	ortam.fog_depth_begin = 5
	ortam.fog_depth_end = 26
	var zemin := malz("4a4c4e", {"desen": 4, "ikinci": "444648", "olcu": Vector2(0.8, 0.8), "kir": 0.9, "kul": 0.22, "parlak": 0.2, "islak": 0.27})
	var tugla := malz("5d4a42", {"desen": 1, "olcu": Vector2(0.36, 0.14), "kir": 0.9, "siva": 0.36, "ikinci": "6d6a60"})
	var demir := malz("33363c", {"kir": 0.6, "parlak": 0.4})
	var ahsap := malz("5a4636", {"desen": 2, "olcu": Vector2(1.2, 0.18), "kir": 0.6})
	oda(16, 14, 7, zemin, tugla, malz("26272c"))
	for x: float in [-6.0, -2.0, 2.0, 6.0]:
		kutu(Vector3(0.16, 0.3, 14), Vector3(x, 6.7, 0), demir)
	for z: float in [-4.5, 0.0, 4.5]:
		kutu(Vector3(16, 0.26, 0.16), Vector3(0, 6.45, z), demir)
	# dev ciğer
	ciger = esya("esya_ciger", Vector3(0, 4.35, -1.4), 1.0, {"ciger": "95545a", "lastik": "55474a"})
	for s: float in [-1.0, 1.0]:
		hortum([Vector3(0, 6.7, -1.4), Vector3(s * 3.4, 6.5, -1.4), Vector3(s * 7.7, 5.6, -1.4)], 0.16, malz("6d5a50", {"kir": 0.6}))
		for z: float in [-2.1, -0.7]:
			hortum([Vector3(s * 0.9, 5.2, z), Vector3(s * 1.1, 6.6, z)], 0.02, demir)
	spot(Vector3(0, 6.2, -3.4), Vector3(0, 4.9, -6.95), "ffd9a0", 3.0, 6, 55, false)
	isik(Vector3(0, 3.2, 0.6), "ff8a78", 0.9 if gece else 1.5, 5.0)
	yazi("NEFES ALIYORSAN BORÇLUSUN.\nBORÇLUYSAN BİZDENSİN.", Vector3(0, 4.9, -6.95), 0.42, "c9b98a").modulate = Color("b6a87f")
	kutu(Vector3(7.4, 1.5, 0.05), Vector3(0, 4.9, -6.99), malz("5a2a24", {"kir": 0.6}))
	_tezgahlar(ahsap, demir)
	_kenarlar(ahsap, demir, tugla)
	kul_yagdir(Vector3(0, 3, 0), Vector3(7, 3, 6), 200, Color(0.8, 0.77, 0.7, 0.4))
	if gece:
		for x: float in [-6.5, 6.5]:
			var l := isik(Vector3(x, 5.2, -5.5), "ff2a18", 0.0, 13)
			_kirmizi.append(l)
			silindir(0.14, 0.22, Vector3(x, 5.4, -6.6), isikli("7a1a12", 1.0))
	_ayrinti(ahsap, demir)
	if oynanir:
		_etkilesimler()

func _ayrinti(ahsap: Material, demir: Material) -> void:
	# duvardaki dev pervane: arkasındaki ışığı doğrar
	var P := Vector3(-7.86, 5.0, -3.4)
	var cer := grup(P, Vector3(0, 90, 0))
	var hal := TorusMesh.new()
	hal.inner_radius = 1.02
	hal.outer_radius = 1.22
	hal.rings = 28
	hal.ring_segments = 8
	ag(hal, Vector3.ZERO, demir, cer, Vector3(90, 0, 0))
	silindir(1.04, 0.02, Vector3(0, 0, -0.05), isikli("7f93ab" if gece else "b9c3c4", 0.75), cer, Vector3(90, 0, 0), -1, 28)
	for i in 3:
		kutu(Vector3(2.1, 0.03, 0.03), Vector3(0, 0, 0.16), demir, false, cer, Vector3(0, 0, i * 60))
	_pervane = Dekor.pervane(self, 1.0, 5, "24262b", 0.42)
	_pervane.position = P + Vector3(0.10, 0, 0)
	_pervane.rotation_degrees.y = 90
	spot(P + Vector3(-1.5, 0.75, 0), Vector3(-1.2, 0, -1.0), "a9c0dc" if gece else "cfd9dc", 7.0 if gece else 6.0, 13, 24)
	huzme(P + Vector3(0.12, -0.1, 0), Vector3(-0.6, 0.2, -0.7), 0.95, 1.9, "a9c0dc", 0.085)
	# kazan: şikâyetle yanar
	var K := Vector3(6.6, 0, -5.4)
	var kz := malz("4a4038", {"kir": 0.8, "parlak": 0.5})
	silindir(0.85, 2.7, K + Vector3(0, 1.5, 0), kz, self, Vector3.ZERO, -1, 26)
	silindir(0.85, 0.35, K + Vector3(0, 3.02, 0), kz, self, Vector3.ZERO, 0.35, 26)
	silindir(0.95, 0.18, K + Vector3(0, 0.09, 0), demir, self, Vector3.ZERO, -1, 26)
	for y: float in [0.5, 1.5, 2.5]:
		silindir(0.875, 0.07, K + Vector3(0, y, 0), demir, self, Vector3.ZERO, -1, 26)
		for i in 14:
			var a := TAU * i / 14.0
			kutu(Vector3(0.035, 0.035, 0.035), K + Vector3(cos(a) * 0.885, y, sin(a) * 0.885), malz("8a7a55", {"parlak": 0.7}))
	engel(Vector3(1.9, 3, 1.8), K + Vector3(0, 1.5, 0))
	var on := grup(K + Vector3(-0.60, 0.98, 0.62), Vector3(0, -44, 0))
	kutu(Vector3(0.62, 0.50, 0.08), Vector3.ZERO, demir, false, on)
	kutu(Vector3(0.44, 0.30, 0.09), Vector3(0, 0.02, 0), isikli("ff7a2c", 1.5), false, on)
	for i in 4:
		kutu(Vector3(0.022, 0.32, 0.10), Vector3(-0.15 + i * 0.10, 0.02, 0), demir, false, on)
	_kazan_isik = isik(K + Vector3(-1.15, 1.0, 1.15), "ff7a35", 2.4, 4.6)
	Dekor.gosterge(self, K + Vector3(-0.62, 1.75, 0.62), Vector3(0, -45, 0), 0.17, -52)
	yazi("MEMNUN", K + Vector3(-0.66, 1.50, 0.66), 0.075, "e6dcc4", Vector3(0, -45, 0))
	Dekor.vana(self, K + Vector3(-0.93, 1.35, 0.05), Vector3(0, 0, 90), 0.16)
	Dekor.boru(self, [K + Vector3(0, 3.1, 0), K + Vector3(0, 6.9, 0)], 0.2, malz("3f3a36", {"kir": 0.8}))
	Dekor.boru(self, [Vector3(-7.4, 0.35, 5.2), Vector3(-7.4, 0.35, 6.75), Vector3(-7.4, 3.0, 6.75), Vector3(7.7, 3.0, 6.75), Vector3(7.7, 3.0, -4.6), K + Vector3(0.7, 2.4, 0.4)], 0.09, malz("6a4f3a", {"kir": 0.7, "parlak": 0.4}))
	for q: Array in [[Vector3(7.62, 3.0, -0.2), Vector3(-0.7, 0.15, 0)], [Vector3(-2.2, 3.0, 6.7), Vector3(0.1, -0.1, -0.7)], [K + Vector3(-0.2, 3.25, 0.3), Vector3(-0.2, 0.6, 0.1)]]:
		buhar(q[0], q[1], 0.55, 14, Color(0.72, 0.70, 0.68, 0.20), 2.6)
	# borular ve göstergeler, kuzey duvarı
	for i in 3:
		Dekor.boru(self, [Vector3(-7.8, 3.1 + i * 0.28, -6.8), Vector3(5.6, 3.1 + i * 0.28, -6.8)], 0.055 + 0.02 * (i % 2), malz(["6a4f3a", "4b5a58", "5a3a30"][i], {"kir": 0.8, "parlak": 0.4}), 1.8)
	for i in 3:
		Dekor.gosterge(self, Vector3(1.4 + i * 0.42, 1.9, -6.9), Vector3.ZERO, 0.15, 30 - i * 55)
		Dekor.ince(self, [Vector3(1.4 + i * 0.42, 2.05, -6.92), Vector3(1.4 + i * 0.42, 3.1, -6.85)], 0.018, demir)
	Dekor.vana(self, Vector3(0.9, 3.1, -6.62), Vector3(90, 0, 0), 0.18)
	Dekor.vana(self, Vector3(-4.6, 3.38, -6.62), Vector3(90, 0, 0), 0.15, "4b6a5a")
	# kumaş topları ve makaralar
	for i in 7:
		var x := 2.0 + (i % 4) * 0.42 + (0.21 if i > 3 else 0.0)
		silindir(0.20, 1.5, Vector3(x, 0.21 + (0.36 if i > 3 else 0.0), -6.05), malz(["8d8d80", "7a7f78", "9a8f78", "6e7470"][i % 4], {"desen": 0, "kir": 0.5}), self, Vector3(90, 0, 0), -1, 16)
		silindir(0.05, 1.56, Vector3(x, 0.21 + (0.36 if i > 3 else 0.0), -6.05), ahsap, self, Vector3(90, 0, 0), -1, 8)
	engel(Vector3(2.0, 0.9, 1.6), Vector3(2.65, 0.45, -6.05))
	Dekor.kasa(self, Vector3(-6.9, 0, -6.0), Vector3(0.95, 0.75, 0.8), 6)
	Dekor.kasa(self, Vector3(-6.85, 0.75, -6.1), Vector3(0.7, 0.55, 0.6), -14, "7a6248", false)
	Dekor.kasa(self, Vector3(-5.7, 0, -6.2), Vector3(0.8, 0.6, 0.7), -5, "5f5140")
	for v: Array in [[Vector3(7.4, 0, 0.6), "4b5a58"], [Vector3(7.45, 0, 1.25), "7a3a2a"], [Vector3(-7.4, 0, -4.6), "4b5a58"]]:
		Dekor.varil(self, v[0], v[1])
	# işçi dolapları
	var dl := malz("55625e", {"kir": 0.8, "parlak": 0.3})
	for i in 7:
		var x := -2.6 + i * 0.42
		var on19 := i == 4
		kutu(Vector3(0.40, 1.85, 0.42), Vector3(x, 0.925, 6.74), dl)
		if on19:
			kutu(Vector3(0.34, 1.70, 0.012), Vector3(x, 0.93, 6.525), malz("191b1d", {"kir": 0.1}))
			kutu(Vector3(0.36, 1.74, 0.016), Vector3(x + 0.27, 0.93, 6.36), dl, false, self, Vector3(0, 62, 0))
			kutu(Vector3(0.32, 0.016, 0.02), Vector3(x, 1.30, 6.515), dl)
			kure(0.045, Vector3(x - 0.06, 1.355, 6.50), malz("a89a45", {"kir": 0.6}), self, 0.85)
			for s: float in [-1.0, 1.0]:
				kutu(Vector3(0.06, 0.11, 0.025), Vector3(x + s * 0.05, 0.80, 6.50), malz("b8352a", {"kir": 0.1}), false, self, Vector3(0, 0, s * 9))
		else:
			kutu(Vector3(0.36, 1.74, 0.016), Vector3(x, 0.93, 6.525), dl)
			for k in 3:
				kutu(Vector3(0.18, 0.012, 0.006), Vector3(x, 1.52 + k * 0.045, 6.515), malz("191b1d", {"kir": 0.1}))
			kutu(Vector3(0.02, 0.08, 0.02), Vector3(x + 0.13, 0.95, 6.508), malz("8a7a55", {"parlak": 0.8}))
		yazi(str(15 + i), Vector3(x + (0.0 if not on19 else -0.02), 1.72 if not on19 else 1.62, 6.512), 0.10, "e0d6bc", Vector3(0, 180, 0))
	engel(Vector3(3.0, 1.9, 0.5), Vector3(-1.34, 0.95, 6.74))
	# kazasız gün tabelası
	var t := grup(Vector3(1.9, 2.1, 6.93), Vector3(0, 180, 0))
	kutu(Vector3(1.7, 1.0, 0.06), Vector3.ZERO, malz("3f5a4a", {"kir": 0.5}), false, t)
	kutu(Vector3(1.58, 0.88, 0.066), Vector3.ZERO, malz("d6ccb2", {"kir": 0.5}), false, t)
	for x: float in [0.42, -0.42]:
		kutu(Vector3(0.34, 0.40, 0.074), Vector3(x, -0.14, 0), malz("1b1c20", {"kir": 0.2}), false, t)
	yazi("KAZASIZ GEÇEN GÜN          REKORUMUZ", Vector3(1.9, 2.42, 6.89), 0.078, "2b2622", Vector3(0, 180, 0))
	for x: float in [0.42, -0.42]:
		yazi("0", Vector3(1.9 + x, 1.96, 6.885), 0.36, "ff7a4a", Vector3(0, 180, 0)).shaded = false
	var ck := []
	for i in 13:
		ck.append(Vector3(1.9 + 0.26 * cos(TAU * i / 12), 1.22 + 0.26 * sin(TAU * i / 12), 6.90))
	hortum(ck, 0.055, malz("3f5238", {"kir": 0.6}))
	for i in 6:
		kure(0.045, Vector3(1.9 + 0.27 * cos(TAU * i / 6), 1.22 + 0.27 * sin(TAU * i / 6), 6.84), malz("a3302a", {"kir": 0.2}))
	spot(Vector3(1.9, 3.6, 5.2), Vector3(1.9, 1.7, 6.95), "ffe0b0", 2.2, 4, 40, false)
	# yerde boya çizgileri, saçılmış iplik ve filtre
	var sari := malz("8f7a35", {"kir": 1.0})
	for x: float in [-5.0, 2.9]:
		kutu(Vector3(0.09, 0.004, 8.2), Vector3(x, 0.003, -0.9), sari)
	for z: float in [-5.0, 3.2]:
		kutu(Vector3(7.99, 0.004, 0.09), Vector3(-1.05, 0.003, z), sari)
	var r := RandomNumberGenerator.new()
	r.seed = 12
	for i in 26:
		var q := Vector3(r.randf_range(-4.6, 2.6), 0.008, r.randf_range(-4.4, 2.6))
		if i % 3 == 0:
			filtre(q + Vector3(0, 0.015, 0), Vector3(r.randf_range(-4, 4), 0, 0))
		else:
			Dekor.ince(self, [q, q + Vector3(r.randf_range(-0.2, 0.2), 0, r.randf_range(-0.2, 0.2)), q + Vector3(r.randf_range(-0.3, 0.3), 0, r.randf_range(-0.3, 0.3))], 0.003, malz("b5402e", {"kir": 0.0}))
	# tezgâh üstü: makara, makas, yağdanlık
	for i in 9:
		var p := Vector3(-3.6 + (i % 3) * 2.6, 0.78, -3.4 + (i / 3) * 2.4)
		for k in 3:
			silindir(0.022, 0.05, p + Vector3(-0.30 + k * 0.055, 0.025, -0.24), malz(["b5402e", "c9b98a", "5a6f78"][(i + k) % 3], {"kir": 0.0}), self, Vector3.ZERO, -1, 10)
		kutu(Vector3(0.30, 0.006, 0.26), p + Vector3(-0.15 + (0.34 if i == 0 else 0.0), 0.004, -0.10), malz("9a988a", {"kir": 0.2}), false, self, Vector3(0, i * 13 % 20 - 10, 0))
		if i % 2 == 0:
			silindir(0.035, 0.07, p + Vector3(0.50, 0.035, 0.18), malz("8a5a2a", {"parlak": 0.9}), self, Vector3.ZERO, 0.012, 12)
		if not gece or i == 0:
			huzme(p + Vector3(0, 1.55, 0), p + Vector3(0, -0.70, 0), 0.10, 1.15, "ffc98c", 0.055)
	# zincirler, kablolar
	for q: Vector3 in [Vector3(-5.6, 6.4, 1.6), Vector3(3.9, 6.4, -3.0), Vector3(4.6, 6.4, 2.4)]:
		Dekor.zincir(self, q, 2.1 + 0.4 * sin(q.x))
	for i in 3:
		Dekor.kablo(self, Vector3(-7.9, 6.2 - i * 0.12, -5 + i * 4.0), Vector3(7.9, 6.3, -4.4 + i * 3.8), 0.55, 0.012, "17171b", 10)
	# Nuri'nin köşesi
	for i in 3:
		silindir(0.055, 0.06, Vector3(-4.75, 1.03 + i * 0.028, 4.75), malz("b7ad9a", {"parlak": 0.6}), self, Vector3.ZERO, 0.095, 14)
	silindir(0.16, 0.28, Vector3(-6.15, 1.14, 4.78), malz("5c6064", {"parlak": 0.7, "kir": 0.6}), self, Vector3.ZERO, -1, 18)
	silindir(0.145, 0.01, Vector3(-6.15, 1.275, 4.78), malz("a5602c", {"kir": 0.0}))
	buhar(Vector3(-6.15, 1.32, 4.78), Vector3(0.02, 0.28, 0), 0.30, 12, Color(0.88, 0.80, 0.70, 0.18), 2.8)
	Dekor.supurgelik(self, 16, 14, "2c2f33", 0.22, 0.0, Vector2(3.3, 5.7))
	_hatti_kur(demir)
	yer_sisi(Vector3(0, 0.22, -0.5), Vector2(15, 13), Color(0.42, 0.46, 0.54, 0.30) if gece else Color(0.55, 0.54, 0.52, 0.22))

## Tavanda dolaşan askı hattı: biten filtreler bir yere gidiyor. Dönüp aynı yere geliyor.
func _hatti_kur(demir: Material) -> void:
	for i in 4:
		var a: Vector3 = HAT[i] + Vector3(0, 0.55, 0)
		var b: Vector3 = HAT[(i + 1) % 4] + Vector3(0, 0.55, 0)
		kutu(Vector3(absf(b.x - a.x) + 0.08, 0.10, absf(b.z - a.z) + 0.08), (a + b) * 0.5, demir)
		hortum([a, a + Vector3(0, 2.0, 0)], 0.02, demir)
	for tur in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var c: PrimitiveMesh
		if tur == 0:
			var s := CylinderMesh.new()
			s.top_radius = 0.17
			s.bottom_radius = 0.17
			s.height = 0.05
			s.radial_segments = 16
			c = s
			_hat = mm
		else:
			var s := BoxMesh.new()
			s.size = Vector3(0.012, 0.42, 0.012)
			c = s
			_kanca = mm
		mm.mesh = c
		mm.instance_count = 30
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = malz("9a988a", {"kir": 0.0}) if tur == 0 else demir
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.custom_aabb = AABB(Vector3(-8, 0, -7), Vector3(16, 7, 14))
		add_child(n)

func _hat_yeri(t: float) -> Vector3:
	var kenar := [12.6, 9.6, 12.6, 9.6]
	var u := fposmod(t, 44.4)
	for i in 4:
		if u <= kenar[i]:
			return (HAT[i] as Vector3).lerp(HAT[(i + 1) % 4], u / kenar[i])
		u -= kenar[i]
	return HAT[0]

func _makine(yer: Vector3, demir: Material) -> void:
	var m := malz("23242a", {"parlak": 0.9, "kir": 0.2})
	kutu(Vector3(0.42, 0.05, 0.2), yer + Vector3(0, 0.03, 0), m)
	kutu(Vector3(0.09, 0.26, 0.1), yer + Vector3(0.15, 0.17, 0), m)
	kutu(Vector3(0.36, 0.09, 0.1), yer + Vector3(0.0, 0.29, 0), m)
	kutu(Vector3(0.07, 0.14, 0.09), yer + Vector3(-0.15, 0.21, 0), m)
	hortum([yer + Vector3(-0.15, 0.15, 0), yer + Vector3(-0.15, 0.05, 0)], 0.006, demir)
	silindir(0.075, 0.03, yer + Vector3(0.21, 0.28, 0), malz("8a7a55", {"parlak": 0.8}), self, Vector3(0, 0, 90))
	silindir(0.02, 0.05, yer + Vector3(0.05, 0.36, 0), malz("b5402e"))

func filtre(yer: Vector3, don := Vector3.ZERO) -> void:
	silindir(0.13, 0.045, yer, malz("9a988a", {"kir": 0.3}), self, don)
	silindir(0.10, 0.05, yer, malz("6e7470", {"desen": 3, "ikinci": "5a605c", "olcu": Vector2(0.03, 1)}), self, don)

func _tezgahlar(ahsap: Material, demir: Material) -> void:
	var basi := ["isci_ampul", "isci_caydanlik", "isci_kilit"]
	var n := 0
	for sira in 3:
		for kol in 3:
			var p := Vector3(-3.6 + kol * 2.6, 0, -3.4 + sira * 2.4)
			var on_dokuz := sira == 0 and kol == 0
			kutu(Vector3(1.3, 0.06, 0.65), p + Vector3(0, 0.75, 0), ahsap)
			for x: float in [-0.55, 0.55]:
				kutu(Vector3(0.06, 0.74, 0.55), p + Vector3(x, 0.37, 0), demir)
			engel(Vector3(1.3, 0.8, 0.65), p + Vector3(0, 0.4, 0))
			_makine(p + Vector3(0.34 if on_dokuz else 0.0, 0.78, 0.02), demir)
			for k in 3:
				filtre(p + Vector3(-0.48, 0.81 + k * 0.05, 0.08))
			silindir(0.17, 0.05, p + Vector3(0, 0.44, -0.62), ahsap)
			silindir(0.03, 0.42, p + Vector3(0, 0.21, -0.62), demir)
			yazi(str(19 if on_dokuz else 20 + n), p + Vector3(0.4, 0.62, 0.335), 0.16, "c9b98a")
			# sarkan lamba
			hortum([p + Vector3(0, 6.4, 0), p + Vector3(0, 2.5, 0)], 0.008, demir)
			silindir(0.2, 0.14, p + Vector3(0, 2.42, 0), malz("3d4a44", {"parlak": 0.6}), self, Vector3.ZERO, 0.05)
			var yanar := not gece or on_dokuz
			kure(0.05, p + Vector3(0, 2.33, 0), isikli("ffd9a0", 2.0 if yanar else 0.25))
			if yanar:
				spot(p + Vector3(0, 2.36, 0), p, "ffc98c", 3.2 if on_dokuz and gece else 3.4, 4.2, 52, on_dokuz or n % 3 == 0)
			if not on_dokuz and (not gece or n % 2 == 0) and n < 7:
				var k := kisi(basi[n % 3], p + Vector3(0, 0, -0.62), 0, "otur" if gece else "dik", "isci%d" % n)
				k.bas_ek = Vector3(26, 0, 8) if gece else Vector3.ZERO
			n += 1

func _kenarlar(ahsap: Material, demir: Material, _tugla: Material) -> void:
	# giriş kapısı
	kutu(Vector3(2.2, 2.6, 0.1), Vector3(4.5, 1.3, 6.97), malz("3f4a4c", {"desen": 2, "olcu": Vector2(3, 0.3), "kir": 0.7}))
	# kart panosu (doğu duvarı)
	var pano := Node3D.new()
	pano.position = Vector3(7.95, 1.65, 2.6)
	pano.rotation_degrees.y = -90
	add_child(pano)
	pano.set_meta("sabit", true)
	kutu(Vector3(1.9, 1.3, 0.06), Vector3.ZERO, ahsap, false, pano)
	for y in 4:
		for x in 7:
			var one := x == 4 and y == 1
			kutu(Vector3(0.19, 0.24, 0.012), Vector3(-0.75 + x * 0.25, 0.44 - y * 0.29, 0.045), malz("d8cfae" if one else ["b9ae90", "a89d80", "c4b897"][(x * 5 + y) % 3], {"kir": 0.3}), false, pano, Vector3(0, 0, (x * 7 + y * 3) % 5 - 2))
	kutu(Vector3(1.9, 0.17, 0.04), Vector3(0, 0.76, -0.01), malz("33251c", {"kir": 0.3}), false, pano)
	yazi("GİRENLER, ÇIKANLAR, VEFAT EDENLER", Vector3(0, 0.76, 0.03), 0.085, "c9b98a", Vector3.ZERO, false, pano)
	spot(Vector3(6.4, 3.4, 2.6), Vector3(7.95, 1.6, 2.6), "ffe0b0", 3.0, 4, 40, false)
	# Rıza'nın kürsüsü
	kutu(Vector3(2.0, 0.3, 1.8), Vector3(6.6, 0.15, -1.6), ahsap, true)
	kutu(Vector3(0.9, 0.05, 0.5), Vector3(6.0, 1.25, -0.95), ahsap)
	kutu(Vector3(0.1, 0.95, 0.4), Vector3(6.0, 0.77, -0.95), ahsap, true)
	kutu(Vector3(0.24, 0.05, 0.32), Vector3(5.85, 1.3, -0.95), malz("d6ccb2"))
	silindir(0.035, 0.1, Vector3(5.85, 1.37, -0.95), malz("8a4a2a", {"parlak": 0.7}), self, Vector3.ZERO, 0.045)
	spot(Vector3(5.6, 4.2, 0.2), Vector3(6.4, 1.2, -1.5), "cfe0ee", 0.8 if gece else 4.0, 6, 36)
	# ayın elemanı
	var ay := Node3D.new()
	ay.position = Vector3(-7.95, 1.75, 1.4)
	ay.rotation_degrees.y = 90
	add_child(ay)
	ay.set_meta("sabit", true)
	kutu(Vector3(0.8, 1.05, 0.05), Vector3.ZERO, malz("a88a45", {"parlak": 0.7}), false, ay)
	kutu(Vector3(0.68, 0.93, 0.06), Vector3.ZERO, malz("6a746e", {"kir": 0.1}), false, ay)
	hortum([Vector3(0, 0.36, 0.05), Vector3(0, -0.12, 0.05)], 0.016, malz("a5865a"), ay)
	kutu(Vector3(0.26, 0.2, 0.05), Vector3(0, -0.22, 0.05), malz("c2a050", {"desen": 3, "ikinci": "a58540", "olcu": Vector2(0.03, 1)}), false, ay)
	kutu(Vector3(0.8, 0.27, 0.04), Vector3(0, -0.68, 0.0), malz("33251c", {"kir": 0.3}), false, ay)
	yazi("AYIN ELEMANI\nSÜPÜRGE", Vector3(0, -0.68, 0.03), 0.10, "c9b98a", Vector3.ZERO, false, ay)
	spot(Vector3(-6.6, 3.4, 1.4), Vector3(-7.95, 1.6, 1.4), "ffe0b0", 2.6, 4, 36, false)
	# kurallar ve şikâyet kutusu
	kutu(Vector3(0.05, 1.3, 1.0), Vector3(-7.96, 1.7, -1.0), malz("cfc5aa", {"kir": 0.5}))
	for m: Array in [["MADDE 1\nVefat, mazeret\ndeğildir.", 2.02], ["MADDE 2\nVefat eden personel\nyerine bakacak\nbirini bulur.", 1.47]]:
		yazi(m[0], Vector3(-7.93, m[1], -1.0), 0.09, "2b2622", Vector3(0, 90, 0))
	kutu(Vector3(0.4, 0.5, 0.5), Vector3(-7.7, 1.2, 3.6), malz("7a2f24", {"parlak": 0.4}))
	yazi("DİLEK VE\nŞİKÂYET", Vector3(-7.49, 1.25, 3.6), 0.1, "e6dcc4", Vector3(0, 90, 0))
	hortum([Vector3(-7.7, 1.0, 3.6), Vector3(-7.7, 0.4, 3.6), Vector3(-7.4, 0.35, 5.2)], 0.09, demir)
	# Nuri'nin köşesi
	kutu(Vector3(1.9, 0.95, 0.6), Vector3(-5.4, 0.475, 4.6), malz("6a4a34", {"desen": 2, "olcu": Vector2(0.9, 0.16), "kir": 0.5}), true)
	kutu(Vector3(2.1, 0.06, 0.7), Vector3(-5.4, 0.97, 4.6), ahsap)
	for x: float in [-6.0, -5.7]:
		silindir(0.055, 0.06, Vector3(x, 1.03, 4.5), malz("b7ad9a", {"parlak": 0.6}), self, Vector3.ZERO, 0.095)
		silindir(0.082, 0.006, Vector3(x, 1.055, 4.5), malz("a5602c", {"kir": 0.0}))
	for x: float in [-6.35, -4.45]:
		hortum([Vector3(x, 0.95, 4.85), Vector3(x, 2.4, 4.85)], 0.025, demir)
	kutu(Vector3(2.3, 0.06, 1.3), Vector3(-5.4, 2.45, 4.7), malz("a3452c", {"desen": 3, "ikinci": "c9b48a", "olcu": Vector2(0.4, 1), "kir": 0.4}), false, self, Vector3(9, 0, 0))
	yazi("NURİ. ÇORBA. VERESİYE DE NAKİT DE AYNI ACI.", Vector3(-5.4, 0.7, 4.295), 0.078, "e6dcc4", Vector3(0, 180, 0))
	isik(Vector3(-5.4, 2.2, 4.5), "ffa858", 2.6, 4.2, true)
	# filtre dağları
	var r := RandomNumberGenerator.new()
	r.seed = 2
	for i in 34:
		filtre(Vector3(2.4 + r.randf_range(-1.1, 1.1), 0.05 + r.randf() * 0.5, 5.9 + r.randf_range(-0.5, 0.6)), Vector3(r.randf_range(-40, 40), 0, r.randf_range(-40, 40)))
	engel(Vector3(2.4, 1, 1.4), Vector3(2.4, 0.5, 6.1))
	duvar_yazisi(Vector3(-2.6, 1.7, -6.96), Vector3.ZERO, 0.4, "a59c8a")

func _etkilesimler() -> void:
	kisi("nuri", Vector3(-5.2, 0, 5.45), 180)
	kisi("fitil", Vector3(-3.4, 0, 5.3), 150)
	var alev := isik(Vector3(-3.4, 1.65, 5.3), "ffb14a", 1.6, 3.5)
	alev.name = "FitilAlev"
	konusulan("nuri", "a_nuri", Vector3(1.0, 2.0, 1.2))
	konusulan("fitil", "a_fitil", Vector3(0.6, 1.5, 0.6))
	etkilesim("a_kutu", "Dilek ve şikâyet kutusu", Vector3(-7.65, 1.2, 3.6), Vector3(0.55, 0.6, 0.6))
	etkilesim("a_ayin", "Ayın elemanı", Vector3(-7.9, 1.6, 1.4), Vector3(0.15, 1.4, 0.9), "Bak")
	etkilesim("a_kural", "Çalışma kuralları", Vector3(-7.9, 1.7, -1.0), Vector3(0.15, 1.3, 1.0), "Oku")
	etkilesim("a_ciger", "Ciğer", Vector3(0, 4.0, -1.4), Vector3(3.4, 3.2, 1.6), "Bak")
	etkilesim("b_pencere_yazi", "Duvardaki yazı", Vector3(-2.6, 1.7, -6.9), Vector3(1.6, 1.0, 0.15), "Oku")
	etkilesim("a_pano", "Kart panosu", Vector3(7.9, 1.65, 2.6), Vector3(0.2, 1.4, 2.0))
	etkilesim("a_gun", "Kazasız gün tabelası", Vector3(1.9, 1.75, 6.9), Vector3(1.7, 1.5, 0.15), "Oku")
	etkilesim("a_kazan", "Kazan", Vector3(5.95, 1.2, -4.75), Vector3(0.9, 1.5, 0.7), "Bak")
	etkilesim("a_dolap19", "Dolap 19", Vector3(-0.92, 1.0, 6.42), Vector3(0.42, 1.7, 0.2), "Bak")
	etkilesim("a_cikis", "Çıkış", Vector3(4.5, 1.3, 6.9), Vector3(2.2, 2.6, 0.25), "Çık")
	if gece:
		kisi("nur", Vector3(-3.6, 0, -4.02), 0, "dik").igne_x = 0.19
		etkilesim("g_nur", "Nur", Vector3(-3.6, 0.95, -3.85), Vector3(0.9, 1.4, 0.75), "Konuş").kisi = kisiler["nur"]
		etkilesim("g_yigin", "Filtre yığını", Vector3(-4.08, 0.88, -3.3), Vector3(0.32, 0.3, 0.35))
	else:
		kisi("riza", Vector3(6.6, 0.3, -1.7), -35)
		konusulan("riza", "a_riza", Vector3(0.9, 2.1, 0.9))
		etkilesim("a_tezgah", "Tezgâh 19", Vector3(-3.6, 0.95, -3.4), Vector3(1.3, 0.5, 0.7))

func basla() -> void:
	oyuncu_koy(Vector3(4.5, 0, 5.8), 25)
	Ses.muzik("gece" if gece else "atolye")
	if gece:
		Oyun.bayrak["eksik_kanit"] = not Oyun.kosul(["var:belge", "var:makbuz", "var:filtre"])
	Ses.ortam({"ciger_dongu": -9.0, "yagmur_ic_dongu": -24.0} if gece else {"ciger_dongu": -13.0, "dikis_dongu": -20.0, "yagmur_ic_dongu": -25.0})
	if gece:
		_dikis = Ses.efekt_3b("dikis_dongu", kisiler["nur"], 0, true, 16)
	var b := "atolye_gece_goruldu" if gece else "atolye_goruldu"
	if not Oyun.kosul(b):
		giris("g_giris" if gece else "a_giris", b)

func _olay(ad: String) -> void:
	match ad:
		"harita":
			Arayuz.harita()
		"makine_sus":
			if _dikis:
				_dikis.stop()
			kisiler["nur"].eylem = "otur"
			kisiler["nur"].bakis = oyuncu.kamera # başını ilk kez kaldırır
			Ses.ortam({"ciger_dongu": -22.0})
		"siren":
			Ses.efekt("siren", -7)
			_siren = 9.0

func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	_pervane.rotation.z -= d * 1.15
	var zh := Time.get_ticks_msec() * 0.001
	for i in 30:
		var y := _hat_yeri(zh * 0.45 + i * 1.48)
		var s := 0.10 * sin(zh * 1.8 + i * 1.3)
		_hat.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(PI * 0.5, i * 0.9, 0)), y + Vector3(s * 0.4, -0.05, 0)))
		_kanca.set_instance_transform(i, Transform3D(Basis(Vector3.BACK, s), y + Vector3(0, 0.32, 0)))
	_kazan_isik.light_energy = 2.3 + 0.5 * sin(zh * 9.0) * sin(zh * 5.3)
	var z := Time.get_ticks_msec() * 0.001
	var n := 0.5 + 0.5 * sin(z * TAU / 6.0)
	ciger.scale = Vector3(1.0 + 0.10 * n, 1.0 + 0.04 * n, 1.0 + 0.14 * n)
	_siren = maxf(0.0, _siren - d)
	for i in _kirmizi.size():
		_kirmizi[i].light_energy = (3.2 * maxf(0.0, sin(z * 4.0 + i * PI))) if _siren > 0 else 0.0
	if son_islem:
		son_islem.set_shader_parameter("kirmizi", 0.16 * minf(_siren, 1.0))
	var a := get_node_or_null("FitilAlev") as OmniLight3D
	if a:
		a.light_energy = 1.5 + 0.35 * sin(z * 11.0) * sin(z * 7.3)
