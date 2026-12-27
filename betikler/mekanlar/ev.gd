class_name Ev
extends Mekan

var cekmece := Node3D.new()
var kedi := Node3D.new()
var _kedi_bas := Node3D.new()
var _kedi_kuyruk: Array[Node3D] = []
var _kedi_yer := 0
var _lamba := Node3D.new()
var _tv: Array[Node3D] = []
var _damla: MeshInstance3D
var _damla_t := 0.0
const KEDI_YERLERI := [[Vector3(-2.75, 0.44, 1.25), 150.0], [Vector3(1.05, 0.77, -0.62), 20.0], [Vector3(2.9, 1.77, -2.35), 5.0], [Vector3(-0.9, 0.62, -2.62), 10.0]]

func kur() -> void:
	ortam.ambient_light_color = Color("7a7d8c")
	ortam.ambient_light_energy = 0.75
	var duvar := malz("5a5a4e", {"desen": 3, "ikinci": "535347", "olcu": Vector2(0.26, 1), "kir": 0.9})
	oda(7, 6, 2.8, malz("57493c", {"desen": 2, "olcu": Vector2(1.5, 0.2), "kir": 0.8}), duvar, malz("3e3c37", {"kir": 0.9}))
	# duvarda eşyaların solmamış izleri
	for k: Array in [[Vector3(1.9, 1.9, 0.01), Vector3(-1.9, 0.95, -2.99)], [Vector3(0.9, 0.6, 0.01), Vector3(1.0, 1.6, -2.99)]]:
		kutu(k[0], k[1], malz("6b6b5d", {"desen": 3, "ikinci": "636356", "olcu": Vector2(0.26, 1), "kir": 0.1}))
	# kapı yerine kâğıt
	kutu(Vector3(1.1, 2.15, 0.06), Vector3(0, 1.07, 2.98), malz("3c5a45", {"kir": 0.5}))
	kutu(Vector3(0.94, 2.02, 0.07), Vector3(0, 1.01, 2.97), malz("17171c", {"kir": 0.0}))
	kutu(Vector3(0.42, 0.28, 0.01), Vector3(0, 1.5, 2.92), malz("d6ccb2", {"kir": 0.1}), false, self, Vector3(0, 0, 3))
	yazi("KAPI", Vector3(0, 1.5, 2.91), 0.17, "2b2622", Vector3(0, 180, -3), true)
	# tebeşir eşyalar
	tebesir_kutu(Vector3(1.3, 0.05, 0.8), Vector3(0.7, 0.74, -0.5))
	for x: float in [-0.6, 0.6]:
		for z: float in [-0.35, 0.35]:
			tebesir([Vector3(0.7 + x, 0, -0.5 + z), Vector3(0.7 + x, 0.72, -0.5 + z)])
	for s: Array in [[Vector3(-0.25, 0, -0.5), 1], [Vector3(1.65, 0, -0.5), 1]]:
		tebesir_kutu(Vector3(0.42, 0.04, 0.42), s[0] + Vector3(0, 0.46, 0))
		tebesir_kutu(Vector3(0.04, 0.5, 0.42), s[0] + Vector3(-0.2 if s[0].x < 0 else 0.2, 0.75, 0))
		for x: float in [-0.18, 0.18]:
			for z: float in [-0.18, 0.18]:
				tebesir([s[0] + Vector3(x, 0, z), s[0] + Vector3(x, 0.45, z)])
	tebesir_kutu(Vector3(1.7, 0.42, 0.8), Vector3(-2.4, 0.22, 1.3))
	tebesir_kutu(Vector3(1.7, 0.45, 0.16), Vector3(-2.4, 0.65, 1.65))
	tebesir_kutu(Vector3(0.75, 1.75, 0.65), Vector3(2.9, 0.88, -2.5))
	tebesir([Vector3(2.53, 1.2, -2.17), Vector3(3.27, 1.2, -2.17)])
	# çizilmiş kahvaltı
	for x: float in [0.35, 1.05]:
		var h := []
		for i in 13:
			h.append(Vector3(x + 0.11 * cos(TAU * i / 12), 0.78, -0.45 + 0.11 * sin(TAU * i / 12)))
		tebesir(h)
	# duvardaki komodin: 2B çizim, ortadaki çekmece gerçekten açılır
	var kom := Node3D.new()
	kom.position = Vector3(-3.47, 0, -0.9)
	kom.rotation_degrees.y = 90
	add_child(kom)
	for y: float in [0.05, 0.38, 0.71, 1.04]:
		tebesir([Vector3(-0.45, y, 0), Vector3(0.45, y, 0)], kom)
	for x: float in [-0.45, 0.45]:
		tebesir([Vector3(x, 0.0, 0), Vector3(x, 1.04, 0)], kom)
	for y: float in [0.21, 0.88]:
		tebesir([Vector3(-0.09, y, 0), Vector3(0.09, y, 0)], kom, 0.018)
	kom.add_child(cekmece)
	cekmece.position = Vector3(0, 0.545, -0.27)
	kutu(Vector3(0.86, 0.29, 0.02), Vector3(0, 0, 0.27), malz("5a5a4e", {"kir": 0.3}), false, cekmece)
	kutu(Vector3(0.8, 0.02, 0.5), Vector3(0, -0.13, 0.0), malz("57493c"), false, cekmece)
	for x: float in [-0.4, 0.4]:
		kutu(Vector3(0.02, 0.22, 0.5), Vector3(x, -0.03, 0.0), malz("57493c"), false, cekmece)
	tebesir([Vector3(-0.09, 0, 0.29), Vector3(0.09, 0, 0.29)], cekmece, 0.018)
	kutu(Vector3(0.24, 0.12, 0.004), Vector3(0.0, 0.0, 0.283), malz("46463c", {"kir": 0.0}), false, cekmece) # parmak izi lekesi
	# yüzler: raf raf kese kâğıdı
	var r := RandomNumberGenerator.new()
	r.seed = 6
	for i in 3:
		tebesir([Vector3(3.45, 0.55 + i * 0.52, -1.5), Vector3(3.45, 0.55 + i * 0.52, 1.7)])
		kutu(Vector3(0.24, 0.03, 3.1), Vector3(3.37, 0.52 + i * 0.52, 0.1), malz("4a3a2c", {"desen": 2, "olcu": Vector2(2, 0.2)}))
		for k in 8:
			var y := esya("kafa_kese", Vector3(3.32, 0.54 + i * 0.52 + 0.17, -1.25 + k * 0.39), 1.15, {"kese": ["a98a62", "9c7f5a", "b39670"][r.randi() % 3]})
			y.rotation_degrees.y = -90 + r.randf_range(-14, 14)
			var q := MeshInstance3D.new()
			var qm := QuadMesh.new()
			qm.size = Vector2(0.14, 0.14) * r.randf_range(0.85, 1.05)
			q.mesh = qm
			var m := StandardMaterial3D.new()
			m.albedo_texture = load("res://gorsel/ece_yuz.png" if r.randf() < 0.6 else "res://gorsel/anne_yuz.png")
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			q.material_override = m
			q.position = Vector3(0, -0.007, 0.0795)
			y.add_child(q)
	engel(Vector3(0.3, 2, 3.2), Vector3(3.36, 1, 0.1))
	# dikiş kutusu
	kutu(Vector3(0.4, 0.42, 0.4), Vector3(-0.9, 0.21, -2.6), malz("6a4a34", {"desen": 2, "olcu": Vector2(0.8, 0.14)}), true)
	kutu(Vector3(0.36, 0.16, 0.26), Vector3(-0.9, 0.5, -2.6), malz("8a5a3e", {"kir": 0.2}))
	for i in 4:
		silindir(0.022, 0.05, Vector3(-1.02 + i * 0.08, 0.6, -2.55), malz(["b5402e", "5a6f78", "c9b98a", "3f3a45"][i]))
	kutu(Vector3(0.2, 0.004, 0.14), Vector3(-0.82, 0.585, -2.5), malz("d6ccb2"), false, self, Vector3(0, 20, 0))
	# duvar saati (çizim) ve kömür yazı
	var s := []
	for i in 21:
		s.append(Vector3(1.0 + 0.2 * cos(TAU * i / 20), 2.15 + 0.2 * sin(TAU * i / 20), -2.98))
	tebesir(s)
	tebesir([Vector3(1.0, 2.31, -2.98), Vector3(1.0, 2.15, -2.98), Vector3(1.11, 2.15, -2.98)])
	duvar_yazisi(Vector3(2.9, 1.42, -2.995), Vector3.ZERO, 0.19)
	# pencere: gri ışık
	kis_cami(Vector3(-3.49, 1.65, 1.3), Vector2(1.26, 1.18), Vector3(0, 90, 0), "4f5f7c", "3a2c22")
	spot(Vector3(-3.3, 2.3, 1.3), Vector3(0.6, 0.2, -0.4), "a9bad2", 5.0, 9, 46)
	# sarkan ampul hafifçe sallanır, gölgeler de
	_lamba.position = Vector3(0.7, 2.8, -0.5)
	add_child(_lamba)
	hortum([Vector3(0, 0, 0), Vector3(0, -0.75, 0)], 0.008, malz("1c1c20"), _lamba)
	kure(0.05, Vector3(0, -0.8, 0), isikli("ffc27a", 1.9), _lamba)
	titret(isik(Vector3(0, -0.9, 0), "ffb873", 2.4, 5.0, true, _lamba))
	_ayrinti()
	if oynanir:
		_etkilesimler()

func _ayrinti() -> void:
	Dekor.supurgelik(self, 7, 6, "3f3226", 0.13, 0.0, Vector2(-0.62, 0.62))
	Dekor.tavan_citasi(self, 7, 6, 2.8, "3a352e")
	var ah := malz("3a2c22", {"desen": 2, "olcu": Vector2(3, 0.2)})
	for x: float in [-0.60, 0.60]:
		kutu(Vector3(0.10, 2.2, 0.05), Vector3(x, 1.1, 2.955), ah)
	kutu(Vector3(1.3, 0.10, 0.05), Vector3(0, 2.2, 2.955), ah)
	# sökülen süpürgelik parçası, prizler, çıplak kablolar
	Dekor.kablo(self, Vector3(-3.48, 2.6, -1.8), Vector3(0.7, 2.79, -0.5), 0.05, 0.006)
	Dekor.ince(self, [Vector3(-1.2, 1.62, -2.985), Vector3(-1.18, 1.35, -2.93), Vector3(-1.10, 1.28, -2.90)], 0.006, malz("a3452c"))
	kutu(Vector3(0.09, 0.09, 0.012), Vector3(-1.2, 1.66, -2.985), malz("cfc5aa"))
	# duvardaki çiviler ve haciz etiketleri
	for i in 6:
		var x := [-2.7, -1.9, -1.1, 0.62, 1.0, 1.38][i] as float
		var y := [1.55, 1.62, 1.5, 1.95, 1.98, 1.93][i] as float
		if i == 2:
			continue
		kutu(Vector3(0.012, 0.012, 0.05), Vector3(x, y, -2.97), malz("6c6a66", {"parlak": 0.8}))
		var g := grup(Vector3(x, y - 0.10, -2.955), Vector3(0, 0, (i * 41) % 17 - 8))
		kutu(Vector3(0.11, 0.15, 0.004), Vector3.ZERO, malz("c9b98a", {"kir": 0.3}), false, g)
		kutu(Vector3(0.075, 0.075, 0.005), Vector3(0, -0.02, 0), malz("a3302a", {"kir": 0.1}), false, g, Vector3(0, 0, 8))
	# kapı altından atılmış ihtarlar
	Dekor.kagit_sac(self, Vector3(0.75, 0, 2.45), Vector2(0.45, 0.32), 14, 9)
	Dekor.kagit_yigini(self, Vector3(1.35, 0, 2.72), 14, 4)
	# çizilmiş musluk, gerçek damla, gerçek kova
	var ms := grup(Vector3(-3.47, 1.02, -2.15), Vector3(0, 90, 0))
	tebesir([Vector3(-0.12, 0.10, 0), Vector3(0.12, 0.10, 0)], ms, 0.016)
	tebesir([Vector3(0, 0.10, 0), Vector3(0, 0, 0), Vector3(0, 0, 0.17), Vector3(0, -0.06, 0.17)], ms, 0.02)
	for x: float in [-0.12, 0.12]:
		tebesir([Vector3(x, 0.07, 0), Vector3(x, 0.13, 0)], ms, 0.012)
	tebesir([Vector3(-0.36, -0.25, 0), Vector3(-0.32, -0.42, 0), Vector3(0.32, -0.42, 0), Vector3(0.36, -0.25, 0), Vector3(-0.36, -0.25, 0)], ms)
	Dekor.kova(self, Vector3(-3.27, 0, -2.15))
	_damla = kure(0.012, Vector3(-3.27, 0.9, -2.15), isikli("a9c9d6", 1.0))
	_damla.set_meta("oynar", true)
	kutu(Vector3(0.9, 0.004, 0.7), Vector3(-2.95, 0.003, -2.05), malz("2f2a26", {"parlak": 1.0, "kir": 0.0}))
	# çamaşır ipi: çocuğunki gerçek, büyüğünki çizim
	Dekor.kablo(self, Vector3(-3.48, 2.18, 0.35), Vector3(-1.4, 2.35, 2.98), 0.10, 0.004, "b9ad8d")
	for i in 3:
		var t := [0.24, 0.40, 0.86][i] as float
		var y := Vector3(-3.48, 2.18, 0.35).lerp(Vector3(-1.4, 2.35, 2.98), t) - Vector3(0, 0.4 * t * (1.0 - t), 0)
		bez(y, [Vector2(0.24, 0.34), Vector2(0.10, 0.20), Vector2(0.10, 0.20)][i], ["8a4a3a", "b9ad8d", "b9ad8d"][i], Vector3(0, -52, 0), 0.02)
	var gm := grup(Vector3(-2.18, 2.18, 1.99), Vector3(0, -52, 0))
	tebesir([Vector3(-0.12, 0, 0), Vector3(-0.32, -0.16, 0), Vector3(-0.25, -0.26, 0), Vector3(-0.15, -0.18, 0), Vector3(-0.16, -0.62, 0), Vector3(0.16, -0.62, 0), Vector3(0.15, -0.18, 0), Vector3(0.25, -0.26, 0), Vector3(0.32, -0.16, 0), Vector3(0.12, 0, 0), Vector3(-0.12, 0, 0)], gm)
	_tv_kur()
	_kedi_kur()
	# perdesiz korniş, pencere pervazı, ışık huzmesi
	hortum([Vector3(-3.42, 2.42, 0.45), Vector3(-3.42, 2.42, 2.15)], 0.014, malz("8a7a55", {"parlak": 0.7}))
	bez(Vector3(-3.42, 2.40, 2.02), Vector2(0.26, 1.35), "6a6456", Vector3(0, 90, 0), 0.03)
	for y: float in [1.03, 2.27]:
		kutu(Vector3(0.12, 0.06, 1.45), Vector3(-3.45, y, 1.3), ah)
	huzme(Vector3(-3.5, 2.0, 1.3), Vector3(0.1, -0.1, -0.2), 0.55, 1.35, "a9bad2", 0.075)
	huzme(Vector3(0.7, 1.96, -0.5), Vector3(0.7, 0.4, -0.5), 0.04, 1.0, "ffb873", 0.05)
	Dekor.ag_orumcek(self, Vector3(3.49, 2.69, -2.99), -1, 1, 0.6)
	Dekor.ag_orumcek(self, Vector3(-3.49, 2.69, -2.99), 1, 1, 0.45)
	Dekor.ag_orumcek(self, Vector3(-3.49, 2.69, 2.99), 1, -1, 0.35)
	# çocuğun yerdeki kurşun kalem dünyası
	for i in 5:
		silindir(0.007, 0.11, Vector3(2.2 + 0.13 * sin(i * 2.1), 0.008, 1.9 + 0.12 * cos(i * 3.3)), malz(["b5402e", "5a6f78", "c98d2f", "4f6a45", "3f3a45"][i], {"kir": 0.0}), self, Vector3(90, i * 47, 0), -1, 6)
	Dekor.kagit_sac(self, Vector3(2.3, 0, 2.15), Vector2(0.28, 0.20), 5, 6)
	tebesir([Vector3(1.9, 0.006, 2.5), Vector3(1.9, 0.006, 2.2), Vector3(2.05, 0.006, 2.05), Vector3(2.2, 0.006, 2.2), Vector3(2.2, 0.006, 2.5), Vector3(1.9, 0.006, 2.5)])

## Duvara çizilmiş televizyon. Yayın sürüyor: üç kişilik bir aile yemek yiyor.
func _tv_kur() -> void:
	var g := grup(Vector3(-2.75, 1.0, -2.975))
	tebesir([Vector3(-0.42, -0.30, 0), Vector3(0.42, -0.30, 0), Vector3(0.42, 0.30, 0), Vector3(-0.42, 0.30, 0), Vector3(-0.42, -0.30, 0)], g, 0.015)
	tebesir([Vector3(-0.35, -0.23, 0), Vector3(0.24, -0.23, 0), Vector3(0.24, 0.23, 0), Vector3(-0.35, 0.23, 0), Vector3(-0.35, -0.23, 0)], g, 0.009)
	tebesir([Vector3(-0.04, 0.30, 0), Vector3(-0.18, 0.55, 0)], g)
	tebesir([Vector3(0.04, 0.30, 0), Vector3(0.16, 0.52, 0)], g)
	for y: float in [0.14, 0.03]:
		tebesir([Vector3(0.30, y, 0), Vector3(0.36, y, 0)], g, 0.03)
	for x: float in [-0.32, 0.32]:
		tebesir([Vector3(x, -0.30, 0), Vector3(x * 1.1, -0.98, 0)], g)
	for f in 3:
		var k := Node3D.new()
		k.position = g.position + Vector3(-0.055, 0, 0.004)
		add_child(k)
		tebesir([Vector3(-0.22, -0.09, 0), Vector3(0.22, -0.09, 0)], k, 0.007)
		for i in 3:
			var x := -0.16 + i * 0.16
			var h := 0.0 if i != 1 else -0.045
			var egil := 0.03 if f == i else 0.0
			var bas := []
			for a in 9:
				bas.append(Vector3(x + egil + 0.032 * cos(TAU * a / 8), 0.10 + h - egil + 0.036 * sin(TAU * a / 8), 0))
			tebesir(bas, k, 0.006)
			tebesir([Vector3(x + egil, 0.064 + h - egil, 0), Vector3(x, -0.09, 0)], k, 0.006)
			tebesir([Vector3(x, 0.02 + h, 0), Vector3(x + 0.055, -0.05 + (0.08 if f == i else 0.0), 0), Vector3(x + 0.02 + egil, -0.075 + (0.14 if f == i else 0.0) + h * 0.6, 0)], k, 0.005)
		k.visible = f == 0
		_tv.append(k)

## Tebeşirden bir kedi. Haczedilmiş, haberi yok.
func _kedi_kur() -> void:
	add_child(kedi)
	kedi.position = KEDI_YERLERI[0][0]
	kedi.rotation_degrees.y = KEDI_YERLERI[0][1]
	var k := 0.008
	tebesir([Vector3(-0.09, 0, 0.05), Vector3(-0.115, 0.07, 0), Vector3(-0.075, 0.17, -0.01), Vector3(-0.045, 0.235, 0), Vector3(0.045, 0.235, 0), Vector3(0.075, 0.17, -0.01), Vector3(0.115, 0.07, 0), Vector3(0.09, 0, 0.05), Vector3(-0.09, 0, 0.05)], kedi, k)
	tebesir([Vector3(-0.03, 0.14, 0.03), Vector3(-0.03, 0.0, 0.07)], kedi, k)
	tebesir([Vector3(0.03, 0.14, 0.03), Vector3(0.03, 0.0, 0.07)], kedi, k)
	tebesir([Vector3(-0.115, 0.07, 0), Vector3(-0.09, 0.04, -0.12), Vector3(0.09, 0.04, -0.12), Vector3(0.115, 0.07, 0)], kedi, k)
	tebesir([Vector3(0, 0.235, -0.02), Vector3(0, 0.15, -0.10), Vector3(0, 0.03, -0.13)], kedi, k)
	_kedi_bas.position = Vector3(0, 0.30, 0.01)
	kedi.add_child(_kedi_bas)
	tebesir([Vector3(-0.07, -0.03, 0), Vector3(-0.078, 0.03, 0), Vector3(-0.072, 0.11, 0), Vector3(-0.032, 0.066, 0), Vector3(0.032, 0.066, 0), Vector3(0.072, 0.11, 0), Vector3(0.078, 0.03, 0), Vector3(0.07, -0.03, 0), Vector3(0.0, -0.062, 0.015), Vector3(-0.07, -0.03, 0)], _kedi_bas, k)
	for s: float in [-1.0, 1.0]:
		var goz := tebesir_grup(_kedi_bas, "Goz")
		tebesir([Vector3(s * 0.034, 0.022, 0.01), Vector3(s * 0.034, 0.002, 0.012)], goz, 0.012)
		tebesir([Vector3(s * 0.025, -0.022, 0.01), Vector3(s * 0.12, -0.012, 0)], _kedi_bas, 0.003)
		tebesir([Vector3(s * 0.025, -0.028, 0.01), Vector3(s * 0.115, -0.038, 0)], _kedi_bas, 0.003)
	tebesir([Vector3(-0.01, -0.012, 0.018), Vector3(0.01, -0.012, 0.018), Vector3(0, -0.024, 0.02), Vector3(-0.01, -0.012, 0.018)], _kedi_bas, 0.004)
	var eb: Node3D = kedi
	for i in 5:
		var n := Node3D.new()
		n.position = Vector3(0.05, 0.03, -0.12) if i == 0 else Vector3(0.062, 0, 0)
		eb.add_child(n)
		tebesir([Vector3.ZERO, Vector3(0.062, 0, 0)], n, k)
		_kedi_kuyruk.append(n)
		eb = n

func tebesir_grup(eb: Node3D, ad: String) -> Node3D:
	var n := Node3D.new()
	n.name = ad
	n.add_to_group("kedi_goz")
	eb.add_child(n)
	return n

func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	var z := Time.get_ticks_msec() * 0.001
	_lamba.rotation = Vector3(0.035 * sin(z * 1.9), 0, 0.05 * sin(z * 1.57))
	for i in _tv.size():
		_tv[i].visible = i == [0, 0, 1, 2, 2, 1, 0, 2][int(z * 2.2) % 8]
	# damla: çizimden düşer, kovaya varır
	_damla_t += d
	var yol := 0.96 - 4.9 * pow(maxf(0.0, _damla_t - 0.9), 2)
	if yol < 0.27:
		if oynanir and _damla_t < 50.0:
			Ses.efekt_3b("tik", _damla.get_parent() if not oyuncu else _damla, -14.0, false, 7.0).pitch_scale = randf_range(1.7, 2.1)
		_damla_t = randf_range(-1.6, 0.0)
		yol = 0.96
	_damla.position.y = minf(yol, 0.96)
	_damla.scale = Vector3.ONE * clampf(_damla_t / 0.9, 0.05, 1.0)
	# kedi: kuyruğu sallanır, başı seni izler, arada göz kırpar
	for i in 5:
		_kedi_kuyruk[i].rotation = Vector3(0, 0.45 * sin(z * 1.6 - i * 0.7), 0.35 + 0.18 * sin(z * 1.1 - i * 0.9))
	var kam := get_viewport().get_camera_3d()
	if kam:
		var h := _kedi_bas.get_parent_node_3d().to_local(kam.global_position) - _kedi_bas.position
		var q := Vector2(clampf(atan2(h.x, h.z), -1.3, 1.3), clampf(-atan2(h.y, Vector2(h.x, h.z).length()), -0.7, 0.4))
		_kedi_bas.rotation.y = lerp_angle(_kedi_bas.rotation.y, q.x, 1.0 - exp(-3.0 * d))
		_kedi_bas.rotation.x = lerp_angle(_kedi_bas.rotation.x, q.y, 1.0 - exp(-3.0 * d))
	for g in get_tree().get_nodes_in_group("kedi_goz"):
		(g as Node3D).scale.y = 0.15 if fmod(z, 4.3) > 4.15 else 1.0

func _kedi_git() -> void:
	_kedi_yer = (_kedi_yer + 1) % KEDI_YERLERI.size()
	var y: Array = KEDI_YERLERI[_kedi_yer]
	buhar(kedi.position + Vector3(0, 0.15, 0), Vector3(0, 0.12, 0), 0.30, 9, Color(0.86, 0.85, 0.80, 0.5), 1.1).one_shot = true
	Ses.efekt_3b("kagit", kedi, -12, false, 8).pitch_scale = 1.8
	kedi.position = y[0]
	kedi.rotation_degrees.y = y[1]
	etkilesimler["e_kedi"].position = y[0] + Vector3(0, 0.2, 0)

func _etkilesimler() -> void:
	etkilesim("e_kedi", "Kedi çizimi", kedi.position + Vector3(0, 0.2, 0), Vector3(0.4, 0.5, 0.4), "Sev")
	etkilesim("e_tv", "Televizyon çizimi", Vector3(-2.75, 1.0, -2.95), Vector3(0.9, 0.7, 0.1), "İzle")
	etkilesim("e_musluk", "Musluk çizimi", Vector3(-3.38, 0.92, -2.15), Vector3(0.2, 0.55, 0.7), "Bak")
	kisi("kadir", Vector3(1.65, 0, -0.5), -70, "otur")
	if Oyun.kosul("kadir_itiraf"):
		kisiler["kadir"].parcayi_goster("ortu", false)
	konusulan("kadir", "e_kadir", Vector3(0.8, 1.7, 0.8))
	etkilesim("e_cekmece", "Çizilmiş çekmece", Vector3(-3.42, 0.55, -0.9), Vector3(0.25, 0.36, 0.95), "Aç")
	if Oyun.kosul("var:makbuz"):
		cekmece.position.z = 0.05
	etkilesim("e_yuzler", "Kese kâğıtları", Vector3(3.36, 1.1, 0.1), Vector3(0.4, 1.9, 3.1), "Bak")
	etkilesim("e_dikis", "Dikiş kutusu", Vector3(-0.9, 0.4, -2.6), Vector3(0.5, 0.75, 0.5))
	etkilesim("e_duvar", "Duvardaki yazı", Vector3(2.9, 1.42, -2.95), Vector3(0.9, 0.7, 0.12), "Oku")
	etkilesim("e_saat", "Saat", Vector3(1.0, 2.15, -2.95), Vector3(0.45, 0.45, 0.1), "Bak")
	etkilesim("e_cikis", "'Kapı' yazan kâğıt", Vector3(0, 1.05, 2.95), Vector3(1.0, 2.1, 0.15), "Çık")

func basla() -> void:
	oyuncu_koy(Vector3(0, 0, 2.2), 0, "ahsap")
	Ses.muzik("ev")
	Ses.ortam({"ruzgar_dongu": -28.0, "vizilti_dongu": -42.0, "yagmur_ic_dongu": -20.0})
	if not Oyun.kosul("ev_goruldu"):
		giris("e_giris", "ev_goruldu")

func _olay(ad: String) -> void:
	match ad:
		"cekmece":
			Ses.efekt_3b("cekmece", cekmece, 2)
			create_tween().tween_property(cekmece, "position:z", 0.05, 0.9).set_trans(Tween.TRANS_BACK)
		"ortu_acilir":
			kisiler["kadir"].parcayi_goster("ortu", false)
			Ses.efekt("kagit", -4, 0.6)
		"kedi":
			_kedi_git()
		"harita":
			Arayuz.harita()
