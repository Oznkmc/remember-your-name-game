class_name Sokak
extends Node3D
## Pansiyonun önündeki sokak: üçüncü katın penceresinden de, kapının önünden de aynısı görünür. Yer Y'dedir.

const BURO_Y := -9.74                    # büro üçüncü kattadır
var Y := BURO_Y
const KARSI := -16.8                     # karşı cephenin yüzü
const ARA := Vector2(-6.2, -2.4)         # iki bina arasındaki yokuş
var m: Mekan
var _yuruyen: Array = []                 # [kişi, hız, sol sınır, sağ sınır]
var _lambalar: Array[Node3D] = []
var _koltuk := Node3D.new()
var _tramvay := Node3D.new()
var _yuz: StandardMaterial3D
var _yuz_isik: OmniLight3D

func _init(mekan: Mekan, yer_y := BURO_Y) -> void:
	m = mekan
	Y = yer_y

func kur() -> void:
	set_meta("sabit", true)
	name = "Sokak"
	m.add_child(self)
	var tas := m.malz("4a4c54", {"desen": 1, "olcu": Vector2(0.34, 0.24), "kir": 0.5, "islak": 0.42, "parlak": 0.0, "kar": 0.40})
	var kaldirim := m.malz("666468", {"desen": 4, "ikinci": "605e62", "olcu": Vector2(0.8, 0.8), "kir": 0.7, "kar": 0.62})
	m.kutu(Vector3(60, 0.2, 60), Vector3(-2, Y - 0.1, -32), tas, false, self)
	m.kutu(Vector3(ARA.x + 32.0, 0.14, 3.2), Vector3((ARA.x - 32.0) * 0.5, Y + 0.07, KARSI + 1.6), kaldirim, false, self)
	m.kutu(Vector3(28.0 - ARA.y, 0.14, 3.2), Vector3((ARA.y + 28.0) * 0.5, Y + 0.07, KARSI + 1.6), kaldirim, false, self)
	m.kutu(Vector3(60, 0.14, 4.4), Vector3(-2, Y + 0.07, -5.2), kaldirim, false, self)
	_binalar()
	_dukkan()
	_esyalar()
	_yasam()

func _cephe(x0: float, x1: float, yuk: float, renk: String, r: RandomNumberGenerator, z := KARSI, der := 14.0) -> void:
	var g := x1 - x0
	var o := (x0 + x1) * 0.5
	m.kutu(Vector3(g, yuk, der), Vector3(o, Y + yuk * 0.5, z - der * 0.5), m.malz(renk, {"desen": 1, "olcu": Vector2(0.5, 0.24), "kir": 0.8, "siva": 0.45, "ikinci": Color(renk).lightened(0.10).to_html(false)}), false, self)
	m.kutu(Vector3(g + 0.3, 0.28, der + 0.4), Vector3(o, Y + yuk, z - der * 0.5), m.malz("a9b2c4", {"kir": 0.2}), false, self)
	m.kutu(Vector3(g + 0.1, 0.18, 0.2), Vector3(o, Y + 3.15, z + 0.06), m.malz("a9b2c4", {"kir": 0.4}), false, self)
	var n := int(g / 1.75)
	for k in int((yuk - 3.9) / 2.15) + 1:
		for i in n:
			_pencere(Vector3(o + (i - (n - 1) * 0.5) * 1.75, Y + 4.35 + k * 2.15, z), 0.0, r)

func _pencere(p: Vector3, don: float, r: RandomNumberGenerator) -> void:
	var g := m.grup(p, Vector3(0, don, 0), self)
	var koyu := m.malz("241f1e", {"kir": 0.2})
	m.kutu(Vector3(0.96, 1.36, 0.06), Vector3.ZERO, koyu, false, g)
	var z := r.randf()
	m.kutu(Vector3(0.80, 1.20, 0.08), Vector3.ZERO, m.isikli("d9964a" if z < 0.10 else ("b9a27c" if z < 0.17 else "171a22"), 0.85), false, g)
	m.kutu(Vector3(0.04, 1.2, 0.10), Vector3.ZERO, koyu, false, g)
	m.kutu(Vector3(0.8, 0.04, 0.10), Vector3(0, 0.2, 0), koyu, false, g)
	m.kutu(Vector3(1.10, 0.09, 0.24), Vector3(0, -0.72, 0.08), m.malz("a9b2c4", {"kir": 0.3}), false, g)
	if z > 0.82: # yarım kapalı kepenk
		m.kutu(Vector3(0.82, 0.7, 0.11), Vector3(0, 0.27, 0), m.malz("4b5a52", {"desen": 1, "olcu": Vector2(3, 0.08), "kir": 0.7}), false, g)

func _binalar() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 77
	_cephe(ARA.y, 9.5, 16.2, "4c4a50", r)
	_cephe(9.6, 19.0, 13.6, "57483f", r)
	_cephe(-13.8, ARA.x, 14.6, "54463e", r)
	_cephe(-23.0, -13.9, 17.2, "454a4c", r)
	# yokuşun iki yanı, geriye doğru alçalıp yükselen evler
	for i in 4:
		var z := -31.0 - i * 6.0
		var h := 12.0 + 2.2 * sin(i * 2.2)
		for s: float in [-1.0, 1.0]:
			var x := ARA.x - 3.0 if s < 0 else ARA.y + 3.0
			m.kutu(Vector3(6, h + s, 5.9), Vector3(x, Y + (h + s) * 0.5, z - 3.0), m.malz("3d3e46", {"desen": 1, "olcu": Vector2(0.5, 0.24), "kir": 0.6}), false, self)
	for i in 9:
		for s: float in [-1.0, 1.0]:
			for k in 4:
				_pencere(Vector3(ARA.x if s < 0 else ARA.y, Y + 2.6 + k * 2.2, -18.4 - i * 2.9), 90.0 if s < 0 else -90.0, r)
	# sokağın iki ucunu kapatan binalar; tramvay altlarındaki geçitten girip çıkar
	for s: float in [-1.0, 1.0]:
		var x := -2.0 + s * 27.0
		m.kutu(Vector3(1.0, 15.5 + s, 34.0), Vector3(x, Y + 7.75 + s * 0.5, -14.0), m.malz("4a4448", {"desen": 1, "olcu": Vector2(0.5, 0.24), "kir": 0.8, "siva": 0.4}), false, self)
		m.kutu(Vector3(1.4, 0.3, 34.2), Vector3(x, Y + 15.6 + s, -14.0), m.malz("a9b2c4", {"kir": 0.2}), false, self)
		m.kutu(Vector3(0.3, 5.0, 4.2), Vector3(x - s * 0.40, Y + 2.5, -10.1), m.isikli("0b0c11", 1.0), false, self)
		m.kutu(Vector3(0.6, 0.4, 5.0), Vector3(x - s * 0.40, Y + 5.2, -10.1), m.malz("55514c", {"kir": 0.6}), false, self)
		for k in 5:
			for i in 9:
				if k > 1 or absf(-3.0 - i * 2.4 + 10.1) > 3.2:
					_pencere(Vector3(x - s * 0.5, Y + 2.2 + k * 2.4, -3.0 - i * 2.4), -90.0 * s, r)
	# yokuşun sonunda şehrin bacaları
	var uzak := m.isikli("262b38", 1.0)
	m.kutu(Vector3(26, 10, 1), Vector3(-4, Y + 5.0, -58), uzak, false, self)
	for i in 5:
		m.silindir(0.7, 19.0 + 3.0 * sin(i * 1.9), Vector3(-9.0 + i * 2.5, Y + 8.0, -57), uzak, self, Vector3.ZERO, 0.5, 10)
	for x: float in [-4.0, 1.0]:
		m.buhar(Vector3(x, Y + 19.0, -56), Vector3(0.5, 0.6, 0), 5.0, 10, Color(0.30, 0.31, 0.37, 0.5), 7.0, self)

## Yüz rehincisi: yazıya gerek yok, vitrini yeter.
func _dukkan() -> void:
	var o := Vector3(4.3, Y, KARSI)
	var ah := m.malz("5a2a24", {"kir": 0.5, "parlak": 0.4})
	m.kutu(Vector3(3.9, 2.75, 0.16), o + Vector3(0, 1.4, 0.06), ah, false, self)
	m.kutu(Vector3(2.2, 1.45, 0.18), o + Vector3(-0.65, 1.55, 0.07), m.isikli("c98a4a", 0.95), false, self)
	m.kutu(Vector3(0.85, 2.2, 0.18), o + Vector3(1.25, 1.15, 0.07), m.malz("2a2322", {"desen": 5, "olcu": Vector2(3, 0.2)}), false, self)
	for y in 2:
		m.kutu(Vector3(2.2, 0.04, 0.26), o + Vector3(-0.65, 0.95 + y * 0.72, 0.16), ah, false, self)
		for i in 5:
			var p := o + Vector3(-1.5 + i * 0.43, 1.25 + y * 0.72, 0.24)
			if i == 3 and y == 1:
				continue # satılmış
			m.kure(0.135, p, m.malz(["d8c8a8", "b98a6a", "e2d8c4", "8f6a50"][(i + y * 2) % 4], {"kir": 0.0}), self, 1.3)
			for s: float in [-1.0, 1.0]:
				m.kutu(Vector3(0.045, 0.022, 0.02), p + Vector3(s * 0.05, 0.03, 0.125), m.malz("1b1718", {"kir": 0.0}), false, self)
			m.kutu(Vector3(0.06, 0.014, 0.02), p + Vector3(0, -0.075, 0.115), m.malz("7a2f24", {"kir": 0.0}), false, self)
	m.kutu(Vector3(4.0, 0.05, 1.3), o + Vector3(0, 2.95, 0.65), m.malz("7a3328", {"desen": 3, "ikinci": "b3a383", "olcu": Vector2(0.5, 1), "kir": 0.6}), false, self, Vector3(16, 0, 0))
	m.isik(o + Vector3(-0.6, 1.5, 1.2), "ffab62", 2.0, 4.5, false, self)
	# neon yüz
	_yuz = StandardMaterial3D.new()
	_yuz.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_yuz.albedo_color = Color("ff5a3c")
	var n := Node3D.new()
	n.set_meta("oynar", true)
	n.position = o + Vector3(-1.2, 8.4, 0.35)
	add_child(n)
	var yay := func(c: Vector2, rx: float, ry: float, a0: float, a1: float) -> void:
		var l := []
		for i in 17:
			var a := lerpf(a0, a1, i / 16.0)
			l.append(Vector3(c.x + cos(a) * rx, c.y + sin(a) * ry, 0))
		m.hortum(l, 0.035, _yuz, n)
	yay.call(Vector2.ZERO, 0.62, 0.85, 0.0, TAU)
	for s: float in [-1.0, 1.0]:
		yay.call(Vector2(s * 0.25, 0.10), 0.13, 0.08, PI, TAU)
	yay.call(Vector2(0, -0.30), 0.24, 0.16, PI, TAU)
	m.kutu(Vector3(0.08, 0.08, 0.5), o + Vector3(-1.2, 9.1, 0.15), m.malz("26282e"), false, self)
	_yuz_isik = m.isik(n.position + Vector3(0, 0, 0.8), "ff5a3c", 2.0, 6.0, false, self)

func _esyalar() -> void:
	var demir := m.malz("22242a", {"kir": 0.5, "parlak": 0.3})
	for q: Vector3 in [Vector3(-1.9, Y, -14.1), Vector3(8.2, Y, -14.1), Vector3(-10.8, Y, -14.1), Vector3(-5.7, Y, -27.0)]:
		var g := Node3D.new()
		add_child(g)
		g.set_meta("oynar", true)
		_lambalar.append(g)
		m.silindir(0.14, 0.4, q + Vector3(0, 0.3, 0), demir, g, Vector3.ZERO, 0.09, 10)
		m.silindir(0.05, 3.5, q + Vector3(0, 1.9, 0), demir, g, Vector3.ZERO, -1, 8)
		m.silindir(0.10, 0.36, q + Vector3(0, 3.8, 0), m.isikli("ffd08a", 1.5), g, Vector3.ZERO, 0.18, 8)
		m.silindir(0.24, 0.15, q + Vector3(0, 4.05, 0), demir, g, Vector3.ZERO, 0.03, 8)
		m.isik(q + Vector3(0, 3.4, 0.2), "ffbf7a", 3.6, 7.5, false, g)
		m.huzme(q + Vector3(0, 3.7, 0), q + Vector3(0, 0.1, 0), 0.14, 1.7, "ffc98a", 0.07, g)
	# bakkal kepengi, kapılar
	m.kutu(Vector3(2.6, 2.3, 0.12), Vector3(-9.0, Y + 1.25, KARSI + 0.03), m.malz("56605c", {"desen": 1, "olcu": Vector2(6, 0.11), "kir": 0.9}), false, self)
	for x: float in [-12.6, 1.95, 11.4]:
		m.kutu(Vector3(1.2, 2.45, 0.10), Vector3(x, Y + 1.3, KARSI + 0.02), m.malz("4a4440", {"kir": 0.6}), false, self)
		m.kutu(Vector3(0.95, 2.2, 0.14), Vector3(x, Y + 1.22, KARSI + 0.03), m.malz("2f3b3a", {"desen": 5, "olcu": Vector2(3, 0.24), "kir": 0.5}), false, self)
	# raylar, kablolar, rögar buharı
	for z: float in [-9.4, -10.8]:
		m.kutu(Vector3(60, 0.03, 0.09), Vector3(-2, Y + 0.012, z), m.malz("8a8f98", {"parlak": 1.0, "kir": 0.2}), false, self)
	Dekor.kablo(m, Vector3(-22, Y + 5.1, -10.1), Vector3(20, Y + 5.1, -10.1), 0.5, 0.012, "17171b", 14, self)
	for i in 3:
		Dekor.kablo(m, Vector3(-14 + i * 7.0, Y + 9.0 + i * 0.5, KARSI + 0.1), Vector3(-9 + i * 7.0, Y + 10.2, -3.2), 0.9, 0.012, "17171b", 10, self)
	m.buhar(Vector3(-4.4, Y, -13.0), Vector3(0.12, 0.7, 0), 1.0, 16, Color(0.62, 0.64, 0.70, 0.20), 3.4, self)
	Dekor.varil(m, Vector3(-6.9, Y + 0.14, KARSI + 0.5), "4b5a58")

func _yasam() -> void:
	# haciz memuru, ipe bağlı koltuğu yürüyüşe çıkarmış
	for a: Array in [["isci_saat", -14.0, -15.0, 1.05], ["isci_ampul", 6.0, -14.6, -1.25], ["maskeli_b", -5.0, -15.7, 0.8], ["isci_caydanlik", 11.0, -15.9, -0.95]]:
		var k := Kisi.yarat(a[0])
		k.eylem = "yuru"
		k.position = Vector3(a[1], Y + 0.14, a[2])
		k.rotation_degrees.y = 90.0 if a[3] > 0 else -90.0
		k.set_meta("oynar", true)
		add_child(k)
		_yuruyen.append([k, a[3]])
	add_child(_koltuk)
	_koltuk.set_meta("oynar", true)
	var kir := m.malz("a3302a", {"kir": 0.3})
	m.kutu(Vector3(0.75, 0.22, 0.75), Vector3(0, 0.38, 0), kir, false, _koltuk)
	m.kutu(Vector3(0.2, 0.75, 0.8), Vector3(-0.36, 0.72, 0), kir, false, _koltuk, Vector3(0, 0, 8))
	for s: float in [-1.0, 1.0]:
		m.kutu(Vector3(0.75, 0.24, 0.16), Vector3(0, 0.58, s * 0.38), kir, false, _koltuk)
		for x: float in [-0.3, 0.3]:
			m.silindir(0.08, 0.05, Vector3(x, 0.09, s * 0.3), m.malz("1c1c20"), _koltuk, Vector3(90, 0, 0), -1, 10)
	m.hortum([Vector3(0.35, 0.4, 0), Vector3(0.95, 0.45, 0), Vector3(1.55, 0.85, -0.2)], 0.012, m.malz("b9a878"), _koltuk)
	# tramvay: ışıkları açık, içi boş
	add_child(_tramvay)
	_tramvay.set_meta("oynar", true)
	_tramvay.position = Vector3(60, Y, -10.1)
	m.kutu(Vector3(7.4, 1.15, 2.1), Vector3(0, 0.95, 0), m.malz("6a2a24", {"kir": 0.6, "parlak": 0.5}), false, _tramvay)
	m.kutu(Vector3(7.4, 0.22, 2.12), Vector3(0, 1.62, 0), m.malz("c4b48c", {"kir": 0.5}), false, _tramvay)
	m.kutu(Vector3(7.1, 0.95, 1.9), Vector3(0, 2.15, 0), m.isikli("e0a45a", 1.05), false, _tramvay)
	for i in 8:
		m.kutu(Vector3(0.12, 0.98, 2.06), Vector3(-3.6 + i * 1.03, 2.15, 0), m.malz("3a2220", {"kir": 0.4}), false, _tramvay)
	m.kutu(Vector3(7.7, 0.16, 2.3), Vector3(0, 2.72, 0), m.malz("3b3634", {"kir": 0.7}), false, _tramvay)
	m.kutu(Vector3(6.4, 0.3, 1.5), Vector3(0, 0.25, 0), m.malz("1a1a1e"), false, _tramvay)
	m.hortum([Vector3(0, 2.8, 0), Vector3(-0.8, 3.7, 0), Vector3(0.1, 4.75, 0)], 0.025, m.malz("1a1a1e"), _tramvay)
	m.isik(Vector3(0, 1.8, 1.6), "ffb466", 3.0, 6.0, false, _tramvay)

func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	for y: Array in _yuruyen:
		var k: Kisi = y[0]
		k.position.x += y[1] * d
		if absf(k.position.x + 2.0) > 19.0:
			k.position.x = -2.0 - 18.9 * signf(y[1])
			k._son_yer = Vector3.INF
	_koltuk.position = (_yuruyen[0][0] as Kisi).position + Vector3(-1.7, 0, 0.2)
	var t := fmod(Time.get_ticks_msec() * 0.001 + 26.0, 46.0)
	_tramvay.position.x = 30.0 - t * 5.0
	_tramvay.visible = t < 12.8
	_tramvay.position.y = Y + 0.012 * sin(t * 17.0)
	var zn := Time.get_ticks_msec() * 0.001
	var yan := 1.0 if fmod(zn, 5.2) < 3.9 or fmod(zn * 9.0, 2.0) < 0.7 else 0.0
	_yuz.albedo_color = Color("ff5a3c") * lerpf(0.25, 1.6, yan)
	_yuz_isik.light_energy = lerpf(0.2, 2.4, yan)
	if m.has_method("neon_yan"):
		m.call("neon_yan", yan)
