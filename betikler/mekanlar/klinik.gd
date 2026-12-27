class_name Klinik
extends Mekan

var _tabela: Label3D
var _cekmece := Node3D.new()
var _kapsul: Array[Node3D] = []
var _boru_yolu := Curve3D.new()
var _ibre: Array[Node3D] = []
var _kus := Node3D.new()
var _kullu: Array[Kisi] = []
var _gezgin: Kisi
var _gorulmedi := 0.0
var _koltuk := 0

func kur() -> void:
	ortam.ambient_light_color = Color("8fa39a")
	ortam.ambient_light_energy = 0.6
	ortam.fog_light_color = Color("28302e")
	ortam.fog_density = 0.8
	ortam.fog_depth_begin = 6
	ortam.fog_depth_end = 30
	var fayans := malz("7d8a80", {"desen": 4, "ikinci": "4e5a54", "olcu": Vector2(0.6, 0.6), "kir": 0.7, "parlak": 0.4, "islak": 0.24})
	var duvar := malz("6f7d72", {"desen": 4, "ikinci": "6b796e", "olcu": Vector2(0.3, 0.15), "kir": 0.8})
	oda(12, 17, 10, fayans, duvar, malz("1d211f"))
	var demir := malz("4d5a52", {"kir": 0.5, "parlak": 0.4})
	_dolaplar(demir)
	_bekleme(demir)
	# kürsü
	var ahsap := malz("5a4030", {"desen": 2, "olcu": Vector2(1.6, 0.2), "kir": 0.4, "parlak": 0.3})
	kutu(Vector3(3.2, 1.05, 0.7), Vector3(0, 0.525, -1.6), ahsap, true)
	kutu(Vector3(3.4, 0.07, 0.85), Vector3(0, 1.08, -1.6), malz("3d2c22", {"parlak": 0.5}))
	for i in 5:
		kutu(Vector3(0.22, 0.04 + 0.05 * i, 0.3), Vector3(-1.4 + i * 0.27, 1.135 + 0.025 * i, -1.65), malz("cfc5aa", {"desen": 3, "ikinci": "b3a888", "olcu": Vector2(1, 0.02)}))
	kutu(Vector3(0.12, 0.08, 0.12), Vector3(0.6, 1.16, -1.5), malz("7a2f24"))
	silindir(0.05, 0.05, Vector3(1.0, 1.14, -1.45), malz("b99a50", {"parlak": 1.0}), self, Vector3.ZERO, 0.02)
	hortum([Vector3(0, 10, -1.9), Vector3(0, 3.4, -1.9)], 0.02, demir)
	silindir(0.75, 0.4, Vector3(0, 3.3, -1.9), malz("2f4a42", {"parlak": 0.6}), self, Vector3.ZERO, 0.12)
	kure(0.14, Vector3(0, 3.08, -1.9), isikli("fff0cc", 2.4))
	spot(Vector3(0, 3.1, -1.9), Vector3(0, 0, -1.8), "ffe9bf", 9.0, 7, 58)
	# numara tabelası
	kutu(Vector3(3.4, 0.9, 0.12), Vector3(0, 4.4, -1.4), malz("17191a", {"parlak": 0.3}))
	yazi("ŞU ANDA HİZMET VERİLEN NUMARA", Vector3(0, 4.68, -1.33), 0.14, "a9b8ac")
	_tabela = yazi("4" if Oyun.kosul("selim_acik") else "3", Vector3(0, 4.28, -1.33), 0.55, "ff7a4a")
	_tabela.shaded = false
	kul_yagdir(Vector3(0, 4, 0), Vector3(5, 4, 7), 140, Color(0.8, 0.82, 0.76, 0.45))
	_ayrinti(demir)
	if oynanir:
		_etkilesimler()

func _ayrinti(demir: Material) -> void:
	Dekor.supurgelik(self, 12, 17, "3b4a42", 0.20, 0.0, Vector2(-1.05, 1.05))
	var bordo := malz("5a3a34", {"kir": 0.5, "parlak": 0.4})
	for s: float in [-1.0, 1.0]:
		var bz := -1.2 if s < 0 else 2.0
		kutu(Vector3(0.03, 0.10, 8.5 - bz), Vector3(s * 5.985, 1.55, (8.5 + bz) * 0.5), bordo)
	for x: float in [-1.1, 1.1]:
		kutu(Vector3(0.14, 2.75, 0.08), Vector3(x, 1.37, 8.46), malz("2f3b36", {"kir": 0.5}))
	kutu(Vector3(2.34, 0.14, 0.08), Vector3(0, 2.75, 8.46), malz("2f3b36", {"kir": 0.5}))
	# havalı tüp: kapsüller kürsüden dolaplara gidip gelir
	for q: Vector3 in [Vector3(1.45, 1.15, -1.75), Vector3(1.45, 5.0, -1.75), Vector3(1.7, 5.35, -1.75), Vector3(4.8, 5.35, -1.75), Vector3(5.05, 5.35, -1.5), Vector3(5.05, 5.35, 6.8), Vector3(4.8, 5.35, 7.1), Vector3(-4.8, 5.35, 7.1), Vector3(-5.05, 5.35, 6.8), Vector3(-5.05, 5.35, -7.2), Vector3(-5.05, 9.5, -7.4)]:
		_boru_yolu.add_point(q)
	var cam := isikli("9fc4b8", 1.0, 0.11)
	var nk := []
	for i in _boru_yolu.point_count:
		nk.append(_boru_yolu.get_point_position(i))
	for i in nk.size() - 1:
		var a: Vector3 = nk[i]
		var b: Vector3 = nk[i + 1]
		var y := (b - a).normalized()
		var t := silindir(0.11, a.distance_to(b), (a + b) * 0.5, cam, self, Vector3.ZERO, -1, 14)
		t.quaternion = Quaternion(Vector3.UP, y) if absf(y.y) < 0.9999 else Quaternion.IDENTITY
		var adet := maxi(1, int(a.distance_to(b) / 1.5))
		for k in adet + 1:
			var h := silindir(0.128, 0.07, a.lerp(b, k / float(adet)), malz("a07f3c", {"parlak": 1.0, "kir": 0.4}), self, Vector3.ZERO, -1, 14)
			h.quaternion = t.quaternion
	silindir(0.17, 0.10, Vector3(1.45, 1.17, -1.75), malz("a07f3c", {"parlak": 1.0}), self, Vector3.ZERO, 0.13, 16)
	for i in 3:
		var n := Node3D.new()
		add_child(n)
		silindir(0.075, 0.24, Vector3.ZERO, malz("8a3a2c", {"parlak": 0.9, "kir": 0.1}), n, Vector3(90, 0, 0), -1, 14)
		for z: float in [-0.12, 0.12]:
			silindir(0.088, 0.04, Vector3(0, 0, z), malz("c9b98a", {"parlak": 0.7, "kir": 0.0}), n, Vector3(90, 0, 0), -1, 14)
		_kapsul.append(n)
	# sıra ipleri
	for s: float in [-1.0, 1.0]:
		var once := Vector3.ZERO
		for i in 4:
			var p := Vector3(s * 1.25, 0, -0.35 + i * 0.85)
			silindir(0.13, 0.03, p + Vector3(0, 0.015, 0), malz("a07f3c", {"parlak": 0.9, "kir": 0.5}), self, Vector3.ZERO, -1, 16)
			silindir(0.022, 0.92, p + Vector3(0, 0.46, 0), malz("a07f3c", {"parlak": 0.9, "kir": 0.5}), self, Vector3.ZERO, -1, 10)
			kure(0.042, p + Vector3(0, 0.95, 0), malz("a07f3c", {"parlak": 1.0, "kir": 0.3}))
			if i > 0:
				Dekor.kablo(self, once + Vector3(0, 0.86, 0), p + Vector3(0, 0.86, 0), 0.16, 0.022, "7a2f2a", 8)
			once = p
	# acı kavanozları
	var ah := malz("4a3828", {"desen": 2, "olcu": Vector2(1.6, 0.2), "kir": 0.4})
	for i in 3:
		kutu(Vector3(0.30, 0.04, 1.9), Vector3(-5.84, 0.95 + i * 0.46, 0.15), ah)
	for z: float in [-0.80, 1.10]:
		kutu(Vector3(0.30, 1.5, 0.04), Vector3(-5.84, 1.32, z), ah)
	var ad := ["YAS", "ÖFKE", "ÖZLEM", "UTANÇ", "KORKU", "PİŞMANLIK", "HASRET", "MERAK"]
	var rn := ["6a7fb0", "c2503a", "b07aa0", "c29a5a", "6f9a6a", "8a6ab0", "5aa0a0", "4a4d50"]
	for i in 8:
		var p := Vector3(-5.82, 0.97 + (2 - i / 3) * 0.46 - (0.0 if i < 6 else 0.0), -0.45 + (i % 3) * 0.58)
		silindir(0.115, 0.27, p + Vector3(0, 0.135, 0), isikli("b9d0c8", 0.8, 0.22), self, Vector3.ZERO, -1, 16)
		if i < 7:
			silindir(0.098, 0.17, p + Vector3(0, 0.09, 0), isikli(rn[i], 0.75), self, Vector3.ZERO, -1, 16)
			kure(0.045, p + Vector3(0.01, 0.13, 0.02), isikli(rn[i], 1.25))
		silindir(0.12, 0.035, p + Vector3(0, 0.285, 0), malz("6c6a66", {"parlak": 0.8, "kir": 0.3}), self, Vector3.ZERO, -1, 16)
		kutu(Vector3(0.006, 0.075, 0.16), p + Vector3(0.117, 0.10, 0), malz("d6ccb2", {"kir": 0.2}))
		yazi(ad[i], p + Vector3(0.122, 0.10, 0), 0.042 if ad[i].length() < 7 else 0.030, "2b2622", Vector3(0, 90, 0))
	engel(Vector3(0.4, 2.4, 2.0), Vector3(-5.84, 1.2, 0.15))
	isik(Vector3(-5.2, 1.7, 0.15), "9fb4c8", 1.1, 2.0)
	# gözyaşı sebili
	var B := Vector3(-2.6, 0, 8.18)
	kutu(Vector3(0.38, 0.95, 0.38), B + Vector3(0, 0.475, 0), malz("c4bda9", {"kir": 0.6, "parlak": 0.4}), true)
	silindir(0.16, 0.36, B + Vector3(0, 1.18, 0), isikli("8fb4cc", 0.85, 0.55), self, Vector3.ZERO, -1, 18)
	silindir(0.05, 0.08, B + Vector3(0, 0.98, 0), isikli("8fb4cc", 0.85, 0.55), self, Vector3.ZERO, 0.15, 18)
	buhar(B + Vector3(0, 1.05, 0), Vector3(0, 0.16, 0), 0.03, 5, Color(0.85, 0.95, 1.0, 0.7), 1.8)
	kutu(Vector3(0.05, 0.05, 0.06), B + Vector3(-0.07, 0.80, -0.21), malz("7a2f24", {"parlak": 0.7}))
	kutu(Vector3(0.05, 0.05, 0.06), B + Vector3(0.07, 0.80, -0.21), malz("35527a", {"parlak": 0.7}))
	yazi("GÖZYAŞI\n2 SOLUK", B + Vector3(0, 0.58, -0.195), 0.07, "2b2622", Vector3(0, 180, 0))
	# geri giden saat
	var S := Vector3(0, 4.2, 8.40)
	silindir(0.78, 0.10, S, malz("2f3b36", {"parlak": 0.5}), self, Vector3(90, 0, 0), -1, 32)
	silindir(0.69, 0.11, S, malz("d8d0b8", {"kir": 0.4}), self, Vector3(90, 0, 0), -1, 32)
	for i in 12:
		var a := TAU * i / 12.0
		kutu(Vector3(0.035, 0.12 if i % 3 == 0 else 0.07, 0.01), S + Vector3(sin(a) * 0.58, cos(a) * 0.58, -0.06), malz("2b2622", {"kir": 0.0}), false, self, Vector3(0, 0, -rad_to_deg(a)))
	for i in 2:
		var n := Node3D.new()
		n.position = S + Vector3(0, 0, -0.075 - i * 0.012)
		add_child(n)
		kutu(Vector3(0.05 - i * 0.015, 0.36 + i * 0.16, 0.012), Vector3(0, 0.15 + i * 0.07, 0), malz("2b2622", {"kir": 0.0}), false, n)
		_ibre.append(n)
	spot(Vector3(0, 6.6, 6.4), Vector3(0, 4.0, 8.4), "cfe0d2", 3.0, 5, 34, false)
	# palto ve kül: bekleyenlerden geriye kalan
	var pl := malz("4a4742", {"kir": 0.9, "kul": 0.9})
	silindir(0.24, 0.10, Vector3(5.28, 0.52, 2.45), pl, self, Vector3.ZERO, 0.12, 12)
	silindir(0.19, 0.42, Vector3(5.42, 0.76, 2.45), pl, self, Vector3(0, 0, -7), 0.10, 10)
	silindir(0.30, 0.09, Vector3(5.0, 0.045, 2.45), malz("77767a", {"kir": 0.5}), self, Vector3.ZERO, 0.03, 12)
	kutu(Vector3(0.10, 0.004, 0.14), Vector3(5.12, 0.58, 2.40), malz("d6ccb2", {"kir": 0.0}), false, self, Vector3(0, 30, 0))
	# yuva yapmış kuş
	var yv := Vector3(5.42, 1.05, 4.77)
	for i in 16:
		var a := TAU * i / 16.0
		Dekor.ince(self, [yv + Vector3(cos(a) * 0.085, 0.0, sin(a) * 0.085), yv + Vector3(cos(a + 0.7) * 0.09, 0.03, sin(a + 0.7) * 0.09)], 0.006, malz(["6b5a3e", "8a7850", "5a4a34"][i % 3], {"kir": 0.0}))
	_kus.position = yv + Vector3(0, 0.055, 0)
	add_child(_kus)
	var tuy := malz("3f4650", {"kir": 0.0, "parlak": 0.3})
	var gv := kure(0.05, Vector3.ZERO, tuy, _kus)
	gv.scale = Vector3(0.85, 0.85, 1.35)
	var kb := Node3D.new()
	kb.name = "Bas"
	kb.position = Vector3(0, 0.055, 0.05)
	_kus.add_child(kb)
	kure(0.033, Vector3.ZERO, tuy, kb)
	silindir(0.010, 0.04, Vector3(0, -0.004, 0.045), malz("d8a23c", {"kir": 0.0}), kb, Vector3(90, 0, 0), 0.001, 8)
	kutu(Vector3(0.05, 0.03, 0.002), Vector3(0, -0.022, 0.058), malz("d6ccb2", {"kir": 0.0}), false, kb)
	for s: float in [-1.0, 1.0]:
		kure(0.007, Vector3(s * 0.024, 0.010, 0.022), malz("f0e2bc", {"kir": 0.0}), kb)
	silindir(0.022, 0.09, Vector3(0, -0.005, -0.08), tuy, _kus, Vector3(82, 0, 0), 0.012, 6)
	# yerdeki formlar, köşe ağları, düşen kâğıtlar
	Dekor.kagit_sac(self, Vector3(-2.6, 0, 1.4), Vector2(1.6, 1.4), 16, 21)
	Dekor.kagit_sac(self, Vector3(3.2, 0, -4.6), Vector2(1.2, 1.8), 18, 22)
	Dekor.kagit_yigini(self, Vector3(-3.6, 0, -6.9), 26, 31)
	Dekor.kagit_yigini(self, Vector3(-3.2, 0, -7.1), 17, 32)
	Dekor.kagit_yigini(self, Vector3(4.2, 0, -6.6), 30, 33)
	for i in 2:
		Dekor.radyator(self, Vector3(5.88, 0, 6.6) if i == 0 else Vector3(-5.88, 0, 7.4), Vector3(0, 90, 0), 9, 0.7)
	Dekor.kablo(self, Vector3(-5.9, 6.5, 3), Vector3(5.9, 6.8, 5), 0.6, 0.012)
	huzme(Vector3(0, 3.05, -1.9), Vector3(0, 0.6, -1.85), 0.30, 1.75, "ffe9bf", 0.10)
	huzme(Vector3(0, 6.4, 4.4), Vector3(0, 0.0, 4.0), 0.35, 3.6, "cfe0d2", 0.05)
	for x: float in [-3.4, 3.4]:
		huzme(Vector3(x, 4.08, -5.2), Vector3(x * 0.8, 0.4, -6.4), 0.12, 1.9, "d3e6d4", 0.045)
	yer_sisi(Vector3(0, 0.18, 0), Vector2(11.5, 16.5), Color(0.55, 0.64, 0.60, 0.22))

## Bekleyenler yalnız sen bakmazken kıpırdar.
func _bekleyenler(d: float) -> void:
	if oyuncu == null:
		return
	var kam := oyuncu.kamera
	for k in _kullu:
		if kam.is_position_in_frustum(k.bas_konumu()) or kam.is_position_in_frustum(k.global_position + Vector3(0, 0.6, 0)):
			continue
		var y := k.to_local(kam.global_position)
		k.bas_ek = Vector3(-6, clampf(rad_to_deg(atan2(y.x, y.z)), -78, 78), 4)
	# biri hiç yerinde durmaz: arkanı döndükçe başka sandalyede
	if _gezgin == null:
		return
	var koltuklar := [Vector3(-2.2, 0, 3.32), Vector3(-0.7, 0, 3.32), Vector3(0.65 + 0.75, 0, 3.32), Vector3(2.15, 0, 3.32)]
	var gorunur := kam.is_position_in_frustum(_gezgin.bas_konumu()) or kam.is_position_in_frustum(_gezgin.global_position + Vector3(0, 0.6, 0))
	_gorulmedi = 0.0 if gorunur or Arayuz.soz() else _gorulmedi + d
	if _gorulmedi > 3.0:
		_gorulmedi = 0.0
		var yeni := (_koltuk + 1 + randi() % 3) % 4
		var y: Vector3 = koltuklar[yeni]
		if kam.global_position.distance_to(y) > 2.2 and not kam.is_position_in_frustum(y + Vector3(0, 1.2, 0)) and not kam.is_position_in_frustum(y + Vector3(0, 0.6, 0)):
			_koltuk = yeni
			_gezgin.position = y
			_gezgin._son_yer = Vector3.INF
			Ses.efekt_3b("surukle", _gezgin, -16, false, 9).pitch_scale = 1.6

func _dolaplar(demir: Material) -> void:
	# arka duvar ve yanlar: tavana kadar çekmece
	var on := malz("5f6e64", {"kir": 0.7, "parlak": 0.25})
	var kulp := malz("b09a62", {"parlak": 0.9})
	var kagit := malz("cfc5aa", {"kir": 0.2})
	var cek: Array[Transform3D] = []
	for yan in 3:
		var adet := 14 if yan == 0 else 10
		for i in adet:
			for j in 17:
				var t := Transform3D()
				if yan == 0:
					t.origin = Vector3(-5.6 + i * 0.86, 0.32 + j * 0.56, -8.15)
				else:
					var s := -1.0 if yan == 1 else 1.0
					t = t.rotated(Vector3.UP, PI * 0.5 * -s)
					t.origin = Vector3(s * 5.7, 0.32 + j * 0.56, -7.6 + i * 0.52 * 1.65 * 0.75)
				cek.append(t)
	_coklu(Vector3(0.8, 0.5, 0.5), Vector3.ZERO, on, cek)
	_coklu(Vector3(0.24, 0.035, 0.05), Vector3(0, -0.08, 0.27), kulp, cek)
	_coklu(Vector3(0.24, 0.1, 0.01), Vector3(0, 0.09, 0.255), kagit, cek)
	engel(Vector3(12, 5, 0.9), Vector3(0, 2.5, -8.1))
	engel(Vector3(0.9, 5, 7.2), Vector3(-5.6, 2.5, -4.9))
	engel(Vector3(0.9, 5, 7.2), Vector3(5.6, 2.5, -4.9))
	for i in 4:
		var x := -1.32 + i * 0.86
		kutu(Vector3(0.62, 0.26, 0.02), Vector3(x + 0.04, 1.72, -7.84), malz("7a2f24", {"kir": 0.2}))
		yazi("%d KÜL" % (12 + i), Vector3(x + 0.04, 1.72, -7.825), 0.17, "efe4ca")
	add_child(_cekmece)
	_cekmece.position = Vector3(-0.44, 1.44, -8.14)
	kutu(Vector3(0.8, 0.5, 0.52), Vector3.ZERO, malz("6b7b70", {"kir": 0.5}), false, _cekmece)
	kutu(Vector3(0.24, 0.035, 0.05), Vector3(0, -0.08, 0.28), kulp, false, _cekmece)
	for k in 6:
		kutu(Vector3(0.66, 0.1, 0.012), Vector3(0, 0.215, -0.18 + k * 0.07), kagit, false, _cekmece, Vector3(6 - k * 3, 0, 0))
	# merdiven
	for x: float in [2.6, 3.1]:
		hortum([Vector3(x, 0, -6.7), Vector3(x, 8.6, -7.85)], 0.03, demir)
	for j in 18:
		var t := j / 18.0
		hortum([Vector3(2.6, 0.3 + t * 8.2, lerpf(-6.74, -7.84, t)), Vector3(3.1, 0.3 + t * 8.2, lerpf(-6.74, -7.84, t))], 0.018, demir)
	engel(Vector3(0.7, 3, 0.7), Vector3(2.85, 1.5, -7.0))
	for x: float in [-3.4, 3.4]:
		hortum([Vector3(x, 10, -5.2), Vector3(x, 4.3, -5.2)], 0.012, demir)
		silindir(0.3, 0.2, Vector3(x, 4.2, -5.2), malz("2f4a42", {"parlak": 0.6}), self, Vector3.ZERO, 0.06)
		kure(0.07, Vector3(x, 4.08, -5.2), isikli("e6f0d8", 1.8))
		spot(Vector3(x, 4.1, -5.2), Vector3(x * 0.6, 0.5, -7.4), "d3e6d4", 5.0, 9, 56, x < 0)
	spot(Vector3(0, 4.6, -4.4), Vector3(0, 1.5, -8), "ffe2b4", 3.2, 6, 30, false)

func _coklu(boy: Vector3, kay: Vector3, mz: Material, yerler: Array[Transform3D]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var b := BoxMesh.new()
	b.size = boy
	mm.mesh = b
	mm.instance_count = yerler.size()
	for i in yerler.size():
		mm.set_instance_transform(i, yerler[i] * Transform3D(Basis(), kay))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mz
	add_child(n)

func _sandalye(yer: Vector3, derece: float, demir: Material) -> void:
	var s := Node3D.new()
	s.position = yer
	s.rotation_degrees.y = derece
	add_child(s)
	s.set_meta("sabit", true)
	var o := malz("7a4a36", {"kir": 0.7, "kul": 0.8})
	kutu(Vector3(0.46, 0.05, 0.44), Vector3(0, 0.45, 0), o, true, s)
	kutu(Vector3(0.46, 0.42, 0.04), Vector3(0, 0.78, -0.21), o, false, s)
	for x: float in [-0.2, 0.2]:
		for z: float in [-0.18, 0.18]:
			hortum([Vector3(x, 0, z), Vector3(x, 0.45, z)], 0.014, demir, s)

func _bekleme(demir: Material) -> void:
	for i in 5:
		for s: float in [-1.0, 1.0]:
			_sandalye(Vector3(s * 5.3, 0, 1.4 + i * 1.05), -90 * s, demir)
	for i in 6:
		_sandalye(Vector3(-2.2 + i * 0.75 + (0.6 if i > 2 else 0.0), 0, 3.4), 180, demir)
	# kül bağlamış bekleyenler
	_gezgin = kisi("maskeli_b", Vector3(-2.2, 0, 3.32), 180, "otur", "gezgin")
	_gezgin.donuk = true
	_kullu.append(_gezgin)
	_kulle(_gezgin)
	var tanim := [["isci_kilit", Vector3(-5.3, 0, 2.45), 90], ["isci_saat", Vector3(5.3, 0, 1.4), -90], ["isci_ampul", Vector3(5.3, 0, 4.55), -90]]
	for t: Array in tanim:
		var k := kisi(t[0], t[1], t[2], "otur", "kullu%s" % str(t[1]))
		k.donuk = true
		_kullu.append(k)
		_kulle(k)
	silindir(0.25, 0.4, Vector3(-4.6, 0.2, 6.6), malz("6a4030"), self, Vector3.ZERO, 0.32)
	for i in 6:
		var a := TAU * i / 6.0
		hortum([Vector3(-4.6, 0.4, 6.6), Vector3(-4.6 + cos(a) * 0.2, 0.9, 6.6 + sin(a) * 0.2), Vector3(-4.6 + cos(a) * 0.42, 0.8, 6.6 + sin(a) * 0.42)], 0.012, malz("6b6448"))
	# sıra makinesi
	silindir(0.05, 1.1, Vector3(2.6, 0.55, 6.2), demir)
	kutu(Vector3(0.34, 0.42, 0.26), Vector3(2.6, 1.25, 6.2), malz("a3452c", {"parlak": 0.7, "kir": 0.3}), true)
	kutu(Vector3(0.12, 0.16, 0.004), Vector3(2.6, 1.02, 6.06), malz("e0d6bc"))
	yazi("SIRANIZI\nALIN", Vector3(2.6, 1.32, 6.065), 0.055, "f0e6cc", Vector3(0, 180, 0))
	# afişler ve personel duvarı
	kutu(Vector3(0.04, 1.5, 1.1), Vector3(-5.97, 2.5, 2.4), malz("35524a", {"kir": 0.4}))
	yazi("ACINIZI\nBİZE BIRAKIN", Vector3(-5.945, 2.72, 2.4), 0.15, "e6dcc0", Vector3(0, 90, 0))
	yazi("İade alınmaz.", Vector3(-5.945, 2.08, 2.4), 0.10, "e6dcc0", Vector3(0, 90, 0))
	for i in 6:
		var p := Vector3(5.96, 2.0 + (i / 3) * 0.62, 3.0 + (i % 3) * 0.6)
		kutu(Vector3(0.04, 0.5, 0.42), p, malz("3a2c22"))
		kutu(Vector3(0.045, 0.42, 0.34), p, malz("8f8a78", {"kir": 0.3}))
		kure(0.085, p + Vector3(-0.02, 0.05, 0), malz("5a554a"), self).scale.x = 0.15
		if i == 4:
			for k in 4:
				hortum([p + Vector3(-0.04, 0.12 - k * 0.04, -0.1), p + Vector3(-0.04, 0.0 + k * 0.03, 0.1)], 0.006, malz("e2dcc8"))
	kutu(Vector3(0.04, 0.22, 1.2), Vector3(5.98, 3.05, 3.6), malz("33251c", {"kir": 0.3}))
	yazi("ESKİ PERSONEL", Vector3(5.955, 3.05, 3.6), 0.13, "c9b98a", Vector3(0, -90, 0))
	spot(Vector3(0, 6, 4.4), Vector3(0, 0, 4.0), "cfe0d2", 5.0, 9, 60)
	isik(Vector3(4.4, 3.2, 3.6), "ffdfae", 1.0, 3.5)
	isik(Vector3(-4.4, 3.2, 2.6), "bfe0cf", 1.0, 3.5)
	kutu(Vector3(2.0, 2.6, 0.1), Vector3(0, 1.3, 8.47), malz("3f4f48", {"desen": 2, "olcu": Vector2(3, 0.4), "kir": 0.5}))
	# duvardan ayrı duran dolap yazıyı girişten gizler
	kutu(Vector3(1.0, 2.35, 0.55), Vector3(5.5, 1.175, 1.35), malz("5f6e64", {"kir": 0.7, "parlak": 0.25}), true)
	for y in 4:
		kutu(Vector3(0.9, 0.5, 0.02), Vector3(5.5, 0.36 + y * 0.56, 1.635), malz("6b7b70", {"kir": 0.6}))
		kutu(Vector3(0.24, 0.035, 0.05), Vector3(5.5, 0.34 + y * 0.56, 1.66), malz("b09a62", {"parlak": 0.9}))
	duvar_yazisi(Vector3(6.0, 1.7, 0.25), Vector3(0, -90, 0), 0.24, "b9b2a0")

func _kulle(k: Kisi) -> void:
	for p: String in k._yuzeyler:
		var m := ShaderMaterial.new()
		m.shader = KarakterModeli.TOON
		m.set_shader_parameter("renk", Color("7d7c7c"))
		if not ("cam" in p):
			k._yuzeyler[p].material_override = m

func _etkilesimler() -> void:
	kisi("selim", Vector3(0, 0, -2.45), 0)
	konusulan("selim", "k_selim", Vector3(1.0, 2.0, 1.6))
	if not Oyun.kosul("selim_acik") or Oyun.kosul("bekleyen_kirildi"):
		kisi("bekleyen", Vector3(-5.3, 0, 5.6), 90, "otur")
		konusulan("bekleyen", "k_bekleyen", Vector3(0.9, 1.7, 0.9))
	etkilesim("k_makine", "Sıra makinesi", Vector3(2.6, 1.2, 6.2), Vector3(0.4, 0.7, 0.35), "Numara al")
	etkilesim("k_dolap", "Dosya dolapları", Vector3(0, 1.5, -7.55), Vector3(3.6, 1.4, 0.3), "Ara")
	etkilesim("k_rozet", "Eski personel", Vector3(5.9, 2.3, 3.6), Vector3(0.2, 1.5, 1.8), "Bak")
	etkilesim("k_afis", "Afiş", Vector3(-5.93, 2.4, 2.4), Vector3(0.15, 1.6, 1.1), "Oku")
	etkilesim("k_duvar", "Dolabın arkasındaki yazı", Vector3(5.95, 1.7, 0.25), Vector3(0.2, 0.9, 1.4), "Oku")
	etkilesim("k_kavanoz", "Kavanoz rafı", Vector3(-5.72, 1.35, 0.15), Vector3(0.25, 1.4, 1.8), "Bak")
	etkilesim("k_sebil", "Sebil", Vector3(-2.6, 0.75, 8.12), Vector3(0.45, 1.4, 0.45), "Bak")
	etkilesim("k_saat", "Saat", Vector3(0, 3.5, 8.35), Vector3(1.6, 1.6, 0.2), "Bak")
	etkilesim("k_kus", "Kuş", Vector3(5.36, 1.12, 4.75), Vector3(0.35, 0.35, 0.35), "Bak")
	etkilesim("k_cikis", "Çıkış", Vector3(0, 1.3, 8.4), Vector3(2.0, 2.6, 0.25), "Çık")
	if Oyun.kosul("var:belge"):
		_cekmece.position.z = -7.75

func basla() -> void:
	oyuncu_koy(Vector3(0, 0, 7.5), 0)
	Ses.muzik("klinik")
	Ses.ortam({"vizilti_dongu": -36.0, "saat_dongu": -28.0, "yagmur_ic_dongu": -24.0})
	if not Oyun.kosul("klinik_goruldu"):
		giris("k_giris", "klinik_goruldu")

func _olay(ad: String) -> void:
	match ad:
		"harita":
			Arayuz.harita()
		"bekleyen_gider":
			Ses.efekt("zil")
			_tabela.text = "4"
			var b: Kisi = kisiler["bekleyen"]
			etkilesimler["k_bekleyen"].queue_free()
			b.eylem = "yuru"
			var t := create_tween()
			t.tween_property(b, "position:x", -4.2, 1.2)
			t.tween_property(b, "rotation_degrees:y", 40.0, 0.5)
			t.tween_property(b, "position", Vector3(-0.3, 0, 8.0), 4.0)
			t.tween_callback(b.queue_free)
			kisiler.erase("bekleyen")
		"form":
			create_tween().tween_property(_cekmece, "position:z", -7.75, 0.7)
			Ses.muzik("", 1.0)
			son_islem.set_shader_parameter("bozulma", 0.5)
			Ses.efekt("kutu_ninni", -14, 0.8)
		"form_bitti":
			son_islem.set_shader_parameter("bozulma", 0.0)
			Ses.muzik("klinik", 4.0)

func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	var z := Time.get_ticks_msec() * 0.001
	var uz := _boru_yolu.get_baked_length()
	for i in _kapsul.size():
		var t := fposmod(z * 5.5 * (1.0 if i != 1 else -0.8) + i * uz * 0.37, uz + 9.0)
		_kapsul[i].visible = t < uz
		if t < uz:
			var a := _boru_yolu.sample_baked(t)
			var b := _boru_yolu.sample_baked(minf(t + 0.2, uz))
			_kapsul[i].position = a
			if a.distance_to(b) > 0.05:
				_kapsul[i].look_at_from_position(a, b, Vector3.RIGHT if absf((b - a).normalized().y) > 0.9 else Vector3.UP)
	_ibre[0].rotation.z = -z * 0.05
	_ibre[1].rotation.z = -z * 0.6
	var kb: Node3D = _kus.get_node("Bas")
	var k := int(z * 0.8)
	kb.rotation = kb.rotation.lerp(Vector3(0.3 * sin(k * 2.3), 1.0 * sin(k * 5.1), 0.5 * sin(k * 3.7)), 1.0 - exp(-14.0 * d))
	_bekleyenler(d)
	if _tabela and Oyun.kosul("selim_acik") and _tabela.text == "3":
		_tabela.text = "4"
		Ses.efekt("zil")
