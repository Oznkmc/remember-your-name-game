class_name Meydan
extends Mekan
## Şehrin meydanı: açılışın, menünün ve bir sonun sahnesi. yil() ile yaşlanır.

const PENCERE := Vector3(6.55, 6.4, -9.0)   ## Deniz'in penceresi
var gok := ShaderMaterial.new()
var gunes := DirectionalLight3D.new()
var agac := Node3D.new()
var yapraklar := Node3D.new()
var sayac := Node3D.new()
var masa := Node3D.new()
var su := Node3D.new()
var tabela: Label3D
var pencereler: Array[bool] = []         ## pencerenin lambası var mı
var _pyer: Array[Transform3D] = []
var _pen: MultiMesh
var _dumanlar: Array[GPUParticles3D] = []
var ekler: Array[Node3D] = []
var _yer: ShaderMaterial
var _kis := Node3D.new()
var insan: Array[KarakterModeli] = []
var esyali: Array[Kisi] = []
var kalabalik: Array[Kisi] = []
var cocuk: Kisi
var aziz: Kisi
var siren_isik: Array[OmniLight3D] = []

func kur() -> void:
	ortam.ambient_light_color = Color("a89a70")
	ortam.ambient_light_energy = 0.7
	ortam.ssao_enabled = false
	ortam.fog_depth_begin = 7.0
	ortam.fog_depth_end = 46.0
	ortam.fog_density = 0.85
	gok.shader = preload("res://golgelendirici/gok.gdshader")
	var g := SphereMesh.new()
	g.radius = 70
	g.height = 140
	g.radial_segments = 48
	g.rings = 24
	ag(g, Vector3(0, -6, -6), gok).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gunes.rotation_degrees = Vector3(-52, 28, 0)
	gunes.shadow_enabled = true
	gunes.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	gunes.directional_shadow_max_distance = 30
	gunes.shadow_normal_bias = 2.0
	add_child(gunes)
	_yer = malz("6b6660", {"desen": 4, "ikinci": "625d57", "olcu": Vector2(0.9, 0.9), "kir": 0.7, "kul": 0.35, "islak": 0.25})
	kutu(Vector3(60, 0.2, 60), Vector3(0, -0.1, -4), _yer)
	_binalar()
	_pencere_kur()
	_cesme()
	_agac()
	# kapı ve tabela
	var demir := malz("2f3138", {"kir": 0.5, "parlak": 0.3})
	for s: float in [-1.0, 1.0]:
		kutu(Vector3(0.5, 5.6, 0.5), Vector3(s * 3.1, 2.8, -10.5), malz("6a5d50", {"desen": 1, "olcu": Vector2(0.5, 0.25), "kir": 0.6}))
	kutu(Vector3(7.6, 1.15, 0.7), Vector3(0, 5.4, -10.5), malz("2f4a42", {"kir": 0.4}))
	tabela = yazi("HOŞ GELDİNİZ", Vector3(0, 5.4, -10.12), 0.85, "f0e2bc")
	tabela.shaded = false
	# hoparlör direği
	hortum([Vector3(-4.2, 0, -5.6), Vector3(-4.2, 4.6, -5.6)], 0.06, demir)
	for s: float in [-1.0, 1.0]:
		silindir(0.05, 0.6, Vector3(-4.2 + s * 0.35, 4.5, -5.45), malz("8a6a38", {"parlak": 0.7}), self, Vector3(90, 0, -s * 25), 0.28)
	_cepheler()
	_insanlar()
	_kefiller()
	for x: float in [-6.0, 6.0]:
		siren_isik.append(isik(Vector3(x, 5.0, -4.0), "ff2a18", 0.0, 16))
	kul_disarida(kul_yagdir(Vector3(0, 4, -2), Vector3(10, 5, 9), 700))
	add_child(_kis)
	kis(Vector3(0, 4.5, -3), Vector3(11, 5.5, 9), 1300, 1300, _kis)
	yil(0)

func _bina(yer: Vector3, boy: Vector3, renk: String, yon: int, r: RandomNumberGenerator) -> void:
	kutu(boy, yer + Vector3(0, boy.y * 0.5, 0), malz(renk, {"desen": 1, "olcu": Vector2(0.42, 0.2), "kir": 0.85, "siva": 0.42, "ikinci": Color(renk).lightened(0.14).to_html(false)}))
	kutu(Vector3(boy.x + 0.3, 0.25, boy.z + 0.3), yer + Vector3(0, boy.y, 0), malz("3a3532", {"kir": 0.6}))
	var gen := boy.z if yon != 0 else boy.x
	var n := int(gen / 1.5)
	for k in int((boy.y - 1.4) / 1.9):
		for i in n:
			var u := (i - (n - 1) * 0.5) * 1.45
			var p := yer + (Vector3(yon * (boy.x * 0.5 + 0.02), 2.1 + k * 1.9, u) if yon != 0 else Vector3(u, 2.1 + k * 1.9, boy.z * 0.5 + 0.02))
			var b := Vector3(0.06, 1.05, 0.7) if yon != 0 else Vector3(0.7, 1.05, 0.06)
			kutu(b + Vector3(0.06, 0.16, 0.16) if yon != 0 else b + Vector3(0.16, 0.16, 0.06), p - (Vector3(yon * 0.06, 0, 0) if yon != 0 else Vector3(0, 0, 0.06)), malz("2c2724"))
			if p.distance_to(PENCERE) < 1.5:
				continue
			pencereler.append(r.randf() < 0.55)
			_pyer.append(Transform3D(Basis.from_scale(b), p))

func _pencere_kur() -> void:
	_pen = MultiMesh.new()
	_pen.transform_format = MultiMesh.TRANSFORM_3D
	_pen.use_colors = true
	_pen.mesh = BoxMesh.new()
	_pen.instance_count = _pyer.size()
	for i in _pyer.size():
		_pen.set_instance_transform(i, _pyer[i])
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	var n := MultiMeshInstance3D.new()
	n.multimesh = _pen
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	pencere_yak(1.0)

## Cephelerdeki hayat: çıtalar, balkonlar, ipler, borular, tenteler.
func _cepheler() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 33
	var demir := malz("26282e", {"kir": 0.5, "parlak": 0.3})
	var tas := malz("7a7268", {"kir": 0.8})
	for i in _pyer.size():
		var t := _pyer[i]
		var yan := t.basis.x.x < 0.2          # yan cephe
		var on := (Vector3(-signf(t.origin.x), 0, 0) if yan else Vector3(0, 0, 1))
		var sag := Vector3(0, 0, 1) if yan else Vector3(1, 0, 0)
		var p := t.origin
		# pencere çıtası ve denizlik
		kutu(Vector3(0.03, 1.05, 0.03), p + on * 0.04, malz("2c2724"))
		kutu((sag.abs() * 0.7 + Vector3(0, 0.03, 0) + on.abs() * 0.03), p + on * 0.04 + Vector3(0, 0.12, 0), malz("2c2724"))
		kutu((sag.abs() * 0.92 + Vector3(0, 0.07, 0) + on.abs() * 0.16), p + on * 0.06 - Vector3(0, 0.57, 0), tas)
		if p.distance_to(PENCERE) < 2.6:
			continue
		var z := r.randf()
		if z < 0.10 and p.y > 3.5: # balkon
			kutu(sag.abs() * 1.2 + Vector3(0, 0.08, 0) + on.abs() * 0.6, p + on * 0.32 - Vector3(0, 0.62, 0), tas)
			for k in 7:
				kutu(Vector3(0.022, 0.55, 0.022), p + on * 0.60 + sag * (-0.57 + k * 0.19) - Vector3(0, 0.32, 0), demir)
			kutu(sag.abs() * 1.2 + Vector3(0, 0.035, 0) + on.abs() * 0.035, p + on * 0.60 - Vector3(0, 0.04, 0), demir)
		elif z < 0.17: # panjur
			for s: float in [-1.0, 1.0]:
				kutu(sag.abs() * 0.30 + Vector3(0, 1.05, 0) + on.abs() * 0.03, p + on * 0.05 + sag * s * 0.53, malz(["3f5a4a", "5a3a34", "4a4d5a"][i % 3], {"desen": 1, "olcu": Vector2(2, 0.07), "kir": 0.7}))
		elif z < 0.23: # dışarı taşan havalandırma
			kutu(sag.abs() * 0.5 + Vector3(0, 0.36, 0) + on.abs() * 0.34, p + on * 0.16 - Vector3(0, 0.82, 0), malz("5f6468", {"kir": 0.9, "desen": 1, "olcu": Vector2(2, 0.05)}))
	# iniş boruları, elektrik kabloları, çamaşır
	for s: float in [-1.0, 1.0]:
		for i in 4:
			var zb := 5.0 - i * 5.0 + 2.42
			Dekor.boru(self, [Vector3(s * 6.42, 0, zb), Vector3(s * 6.42, 7.5, zb)], 0.06, malz("4a3f38", {"kir": 0.9}), 2.4)
	for i in 5:
		var z := -1.0 - i * 1.9
		Dekor.kablo(self, Vector3(-6.4, 6.6 + i * 0.25, z), Vector3(6.4, 7.0 - i * 0.2, z - 0.8), 0.9, 0.014, "17171b", 10)
	var bz := ["7a7f86", "8a4a3a", "a39c88", "5a6a72", "8f8468", "6a4a50"]
	for i in 2:
		var a := Vector3(-6.4, 7.0, -7.2 - i * 1.3)
		var b := Vector3(6.4, 8.7 - i * 0.3, -7.6 - i * 1.0)
		Dekor.kablo(self, a, b, 0.55, 0.010, "8a8068", 10)
		for k in 9:
			var t := 0.08 + k * 0.105
			if absf(t - 0.5) < 0.31:
				continue
			bez(a.lerp(b, t) - Vector3(0, 2.2 * t * (1.0 - t), 0), Vector2(r.randf_range(0.35, 0.7), r.randf_range(0.5, 0.95)), bz[(k + i * 2) % 6], Vector3(0, 0, 0), 0.10)
	# sokak lambaları, banklar, çöpler
	for q: Vector3 in [Vector3(-5.3, 0, 1.2), Vector3(5.2, 0, -7.6), Vector3(5.4, 0, 2.2)]:
		silindir(0.13, 0.30, q + Vector3(0, 0.15, 0), demir, self, Vector3.ZERO, 0.09, 12)
		silindir(0.045, 3.5, q + Vector3(0, 1.9, 0), demir, self, Vector3.ZERO, -1, 10)
		silindir(0.10, 0.34, q + Vector3(0, 3.82, 0), isikli("ffd08a", 1.5), self, Vector3.ZERO, 0.17, 8)
		silindir(0.22, 0.14, q + Vector3(0, 4.06, 0), demir, self, Vector3.ZERO, 0.03, 8)
		huzme(q + Vector3(0, 3.7, 0), q + Vector3(0, 0.1, 0), 0.14, 1.5, "ffc98a", 0.07)
	for q: Array in [[Vector3(-5.4, 0, -4.6), 90.0], [Vector3(5.5, 0, -0.6), -90.0]]:
		var b := grup(q[0], Vector3(0, q[1], 0))
		for k in 3:
			kutu(Vector3(1.5, 0.035, 0.11), Vector3(0, 0.45, -0.13 + k * 0.13), malz("5a4434", {"desen": 2, "olcu": Vector2(2, 0.2)}), false, b)
			if k < 2:
				kutu(Vector3(1.5, 0.11, 0.03), Vector3(0, 0.68 + k * 0.15, -0.22), malz("5a4434", {"desen": 2, "olcu": Vector2(2, 0.2)}), false, b)
		for x: float in [-0.65, 0.65]:
			kutu(Vector3(0.05, 0.45, 0.36), Vector3(x, 0.225, -0.02), demir, false, b)
	Dekor.kasa(self, Vector3(-5.7, 0, -7.6), Vector3(0.8, 0.6, 0.7), 12, "6a523a", false)
	Dekor.kasa(self, Vector3(-5.5, 0.6, -7.6), Vector3(0.6, 0.45, 0.5), -20, "7a6248", false)
	Dekor.varil(self, Vector3(5.9, 0, -4.9), "4b5a58")
	Dekor.varil(self, Vector3(5.8, 0, -5.6), "7a3a2a")
	Dekor.kagit_sac(self, Vector3(0, 0, -1.0), Vector2(5.0, 5.0), 34, 14)
	# rögar kapakları, bacalar, dumanlar
	for q: Vector3 in [Vector3(-3.6, 0, -0.6), Vector3(3.6, 0, -6.8)]:
		silindir(0.38, 0.02, q + Vector3(0, 0.008, 0), malz("33363b", {"desen": 4, "ikinci": "2a2c31", "olcu": Vector2(0.08, 0.08), "kir": 0.6}), self, Vector3.ZERO, -1, 20)
		_dumanlar.append(buhar(q, Vector3(0.08, 0.62, 0), 0.95, 16, Color(0.72, 0.73, 0.76, 0.22), 3.4))
	for i in 5:
		var q := Vector3(-9.5 + i * 4.9, 13.5 + 1.5 * sin(i * 2.0), -18.2)
		silindir(0.34, 2.6, q, malz("4a3a34", {"desen": 1, "olcu": Vector2(0.3, 0.14)}), self, Vector3.ZERO, 0.26, 12)
		_dumanlar.append(buhar(q + Vector3(0, 1.4, 0), Vector3(0.55, 0.75, 0), 2.6, 12, Color(0.38, 0.37, 0.40, 0.42), 6.0))
	yer_sisi(Vector3(0, 0.25, -3.5), Vector2(14, 18), Color(0.52, 0.55, 0.62, 0.26))

func _binalar() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 21
	var renk := ["6e5a4c", "5e5f5c", "75664f", "5b4b46", "4f565c"]
	for s: float in [-1.0, 1.0]:
		for i in 4:
			var h := r.randf_range(6.5, 11.0)
			_bina(Vector3(s * 9.0, 0, 5.0 - i * 5.0), Vector3(5, h, 4.8), renk[(i + int(s) + 1) % 5], -int(s), r)
	for i in 5:
		_bina(Vector3(-10.4 + i * 5.2, 0, -19.0), Vector3(5, r.randf_range(9, 15), 5), renk[i], 0, r)
	# yıllar içinde büyüyen katlar
	for i in 9:
		var n := Node3D.new()
		n.position = Vector3([-9.0, 9.0, -10.4 + (i % 5) * 5.2][i % 3], [8.6, 8.6, 13.0][i % 3], [2.0 - i * 1.7, 2.0 - i * 1.7, -19.0][i % 3])
		add_child(n)
		kutu(Vector3(4.6, 5.5, 4.0), Vector3(0, 2.75, 0), malz("3c3d43", {"desen": 3, "ikinci": "34353b", "olcu": Vector2(0.5, 1), "kir": 0.9}), false, n)
		hortum([Vector3(1.2, 5, 0), Vector3(1.2, 8.5, 0)], 0.25, malz("2a2b30"), n)
		ekler.append(n)

func _cesme() -> void:
	var tas := malz("8b857a", {"kir": 0.7})
	silindir(1.75, 0.55, Vector3(0, 0.27, -4), tas, self, Vector3.ZERO, 1.65, 28)
	silindir(1.5, 0.02, Vector3(0, 0.56, -4), malz("37434a", {"parlak": 1.0}), self, Vector3.ZERO, -1, 28)
	silindir(0.24, 1.6, Vector3(0, 1.0, -4), tas, self, Vector3.ZERO, 0.17)
	silindir(0.35, 0.16, Vector3(0, 1.85, -4), tas, self, Vector3.ZERO, 0.75, 24)
	su.position = Vector3(0, 0, -4)
	add_child(su)
	for i in 10:
		var a := TAU * i / 10.0
		var y := []
		for k in 6:
			var t := k / 5.0
			y.append(Vector3(cos(a) * (0.7 + 0.5 * t), 1.95 + 0.25 * t - 1.6 * t * t, sin(a) * (0.7 + 0.5 * t)))
		hortum(y, 0.022, isikli("bfd6da", 0.85, 0.8), su)
	sayac.position = Vector3(0, 0, -2.18)
	add_child(sayac)
	kutu(Vector3(0.85, 0.95, 0.25), Vector3(0, 0.95, 0), malz("7a2f24", {"parlak": 0.5, "kir": 0.3}), false, sayac)
	silindir(0.27, 0.05, Vector3(0, 1.08, 0.13), malz("d8cdb2"), sayac, Vector3(90, 0, 0))
	hortum([Vector3(0, 1.08, 0.17), Vector3(0.12, 1.22, 0.17)], 0.018, malz("1a181b"), sayac)
	yazi("YUDUM: 4 SOLUK", Vector3(0, 0.66, 0.135), 0.1, "f0e2bc", Vector3.ZERO, false, sayac).shaded = false

func _agac() -> void:
	agac.position = Vector3(3.5, 0, -5.4)
	add_child(agac)
	var kabuk := malz("4a372a", {"kir": 0.6})
	hortum([Vector3(0, 0, 0), Vector3(0.08, 1.3, 0), Vector3(-0.05, 2.4, 0)], 0.17, kabuk, agac)
	var r := RandomNumberGenerator.new()
	r.seed = 9
	agac.add_child(yapraklar)
	for i in 7:
		var a := TAU * i / 7.0
		var u := Vector3(cos(a) * 1.1, 3.1 + r.randf_range(-0.3, 0.7), sin(a) * 1.0)
		hortum([Vector3(-0.05, 2.0 + 0.08 * i, 0), u * Vector3(0.55, 0.92, 0.55), u], 0.055, kabuk, agac)
		kure(r.randf_range(0.6, 0.85), u + Vector3(0, 0.2, 0), malz("6f7f3f", {"kir": 0.5}), yapraklar, 0.85)

func _insanlar() -> void:
	var tarz: Array = KarakterDeposu.karakter("deniz")["tarzlar"]
	var yer := [[Vector3(-2.6, 0, -1.6), 40], [Vector3(-1.9, 0, -1.0), 215], [Vector3(2.3, 0, -2.2), -30], [Vector3(3.1, 0, -1.4), -110], [Vector3(-4.6, 0, -3.3), 80], [Vector3(1.0, 0, -6.6), 10]]
	var es := ["isci_saat", "isci_caydanlik", "isci_ampul", "kadir", "isci_kilit", "nuri"]
	for i in yer.size():
		var m := KarakterModeli.new()
		m.kayitli_secimi_kullan = false
		add_child(m)
		var s: Dictionary = tarz[i % 4]["secim"].duplicate()
		s["yuz"] = ["koseli", "kemikli", "yorgun"][i % 3]
		s["sac"] = ["yandan", "kivircik", "geriye", "topuz", "uzun_daginik", "yandan"][i]
		s["sakal"] = ["", "biyik", "uzun", "", "kisa", "keci"][i]
		s["sac_rengi"] = KarakterDeposu.karakter("deniz")["sac_renkleri"][i % 4][0]
		s["kontur"] = 2.6
		m.uygula(s)
		m.position = yer[i][0]
		m.rotation_degrees.y = yer[i][1]
		insan.append(m)
		var k := kisi(es[i], yer[i][0], yer[i][1], "dur", "es%d" % i)
		esyali.append(k)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 12:
		var cift := i / 2
		var a := -2.3 + cift * 0.92
		var m := Vector3(sin(a) * r.randf_range(3.0, 4.2), 0, 1.0 - cos(a) * r.randf_range(2.6, 3.6) * 0.8)
		var on := 1.0 if i % 2 == 0 else -1.0
		var d := r.randf_range(0, 180) if i % 2 == 0 else 0.0
		if i % 2 == 1:
			d = kalabalik[i - 1].rotation_degrees.y + 180
			m = kalabalik[i - 1].position + Vector3(sin(deg_to_rad(d + 180)), 0, cos(deg_to_rad(d + 180))) * 0.42
		var k := kisi("maskeli_" + ["a", "b", "c", "d"][(i * 3 + cift) % 4], m, d, "saril", "kal%d" % i)
		k.set_meta("on", on)
		kalabalik.append(k)
	cocuk = kisi("atkili_cocuk", Vector3(0.35, 0, 1.1), 8)
	kutu(Vector3(3.0, 1.2, 1.8), Vector3(0, 0.6, 7.6), malz("5a4636", {"desen": 2, "olcu": Vector2(1.6, 0.25)}))
	aziz = kisi("aziz", Vector3(0, 1.2, 7.4), 180, "komut")

func _kefiller() -> void:
	add_child(masa)
	masa.position = Vector3(0, 0, -7.4)
	kutu(Vector3(8.4, 1.5, 2.6), Vector3(0, 0.75, -0.6), malz("2a2628", {"kir": 0.3}), false, masa)
	kutu(Vector3(7.6, 0.1, 0.9), Vector3(0, 2.32, 0.2), malz("4a2420", {"kir": 0.2}), false, masa)
	kutu(Vector3(7.6, 0.8, 0.06), Vector3(0, 1.88, 0.6), malz("6a2a22", {"desen": 3, "ikinci": "5c241d", "olcu": Vector2(0.4, 1)}), false, masa)
	for i in 5:
		var id: String = ["nermin", "cemil", "aziz", "halide", "leyla"][i]
		var k := Kisi.yarat(id)
		k.eylem = "otur"
		k.position = Vector3(-3.0 + i * 1.5, 1.45, -0.5)
		k.scale = Vector3.ONE * (1.62 if i == 2 else 1.42)
		masa.add_child(k)
		for p: String in k._yuzeyler:
			if "cam" not in p:
				k._yuzeyler[p].material_override = malz("0d0d12", {"kir": 0.0})
			else:
				k._yuzeyler[p].material_override = isikli("d8a860", 0.8, 0.35)
	for x: float in [-2.1, 0.0, 2.1]:
		spot(Vector3(x, 1.7, -3.2), Vector3(x * 1.2, 4.5, 0.6), "ff9a5a", 6.0, 8, 50, false, masa)
	# arkadan gelen kızıl ışık: gövdeler gölge kalır
	var p := QuadMesh.new()
	p.size = Vector2(8.6, 2.7)
	ag(p, Vector3(0, 3.35, -1.7), malz("6a2f1e", {"kir": 0.5, "isima": "431a10"}), masa)

func kalabalik_goster(g: bool) -> void:
	for k in kalabalik:
		k.visible = g
	cocuk.visible = g

## 0: kubbeden önce, 1..7: düzenin yılları
func yil(n: int) -> void:
	for i in insan.size():
		insan[i].visible = n >= 1 and n < 3 + i / 2
		esyali[i].visible = n >= 3 + i / 2
		var y := insan[i].position
		if n > 0:
			insan[i].rotation_degrees.y += [35, -50, 80, 20, -65, 40][i]
			esyali[i].rotation_degrees.y = insan[i].rotation_degrees.y
			esyali[i].position = y + Vector3(sin(n * 2.0 + i), 0, cos(n * 1.4 + i * 2)) * 0.35
	sayac.visible = n >= 2
	# yaz haczedildikten sonra hep kış
	_kis.visible = n >= 5
	_yer.set_shader_parameter("kar", [0.0, 0.0, 0.0, 0.0, 0.0, 0.36, 0.48, 0.55][n])
	su.visible = n < 4
	su.scale = Vector3(1, 1, 1) if n < 2 else Vector3(0.75, 1, 0.75)
	masa.visible = n >= 7
	yapraklar.visible = n < 5
	for i in yapraklar.get_child_count():
		yapraklar.get_child(i).visible = i >= (n - 1) * 2
		(yapraklar.get_child(i) as MeshInstance3D).material_override = malz(["6f7f3f", "6f7f3f", "8a7a35", "8a5a2c", "6a4a30", "5a4a3a", "5a4a3a", "5a4a3a"][n], {"kir": 0.5})
	tabela.text = ["HOŞ GELDİNİZ", "HOŞ GELDİNİZ", "HOŞ GELDİNİZ", "HOŞ GELDİNİZ", "BORÇ GELDİNİZ", "BORCUNUZ GELDİ", "BORCUNUZ HOŞ GELDİ", "BORCUNUZ HOŞ GELDİ"][n]
	tabela.pixel_size = (0.85 if n < 5 else 0.66) / 96.0
	for i in ekler.size():
		ekler[i].visible = i < (n - 1) * 1.6

func pencere_yak(oran: float) -> void: ## 1: hepsi açık, 0: hepsi kapalı
	for i in pencereler.size():
		var yan: bool = pencereler[i] and fmod(i * 0.618, 1.0) < oran
		# her evin ışığı başka: sarı, turuncu, soğuk
		_pen.set_instance_color(i, ([Color("e6a552"), Color("d98c3e"), Color("f0c27a"), Color("b9b79a")][(i * 7) % 4] as Color).srgb_to_linear() * 1.25 if yan else Color("1a1b21").srgb_to_linear())

func gokyuzu(ufuk: Color, tepe: Color, sis: Color, ortam_rengi: Color, guc: float, gun: Color, gun_guc: float) -> void:
	gok.set_shader_parameter("ufuk", ufuk)
	gok.set_shader_parameter("tepe", tepe)
	ortam.background_color = sis
	ortam.fog_light_color = sis
	ortam.ambient_light_color = ortam_rengi
	ortam.ambient_light_energy = guc
	gunes.light_color = gun
	gunes.light_energy = gun_guc

func gece_yap() -> void:
	gok.set_shader_parameter("kapanis", 1.0)
	gok.set_shader_parameter("gunes", 0.0)
	gok.set_shader_parameter("panel", Color("1a1d28"))
	gok.set_shader_parameter("kaburga", Color("3b3d48"))
	gokyuzu(Color("1a1d28"), Color("12141c"), Color("1d2029"), Color("6d7894"), 0.75, Color("8fa3cc"), 0.55)
