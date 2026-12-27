class_name Pansiyon
extends Mekan
## Deniz'in kaldığı pansiyon: zemin salon, üç kat, merdiven ve kapının önündeki sokak.
## Her kat ayrı toplanır; oyuncunun göremeyeceği katlar çizilmez.

const H := 3.2                          ## kattan kata
const KAPI_DENIZ := Vector3(2.0, 0, 0.75)   ## Deniz'in kapısı, 3. katta
const SOKAK_KAY := Vector3(1.35, 0, -2.15)
## kat: [ortam rengi, gücü, sis rengi, sis sonu, zemin sesi, sesler]
const HAVA := [
	["9a8468", 0.62, "3a2c22", 46.0, "tas", {"salon_dongu": -19.0, "soba_dongu": -27.0, "yagmur_ic_dongu": -21.0}],
	["7a4a56", 0.62, "2c1218", 24.0, "hali", {"saat_dongu": -27.0, "yagmur_ic_dongu": -30.0, "nefes_dongu": -27.0}],
	["7fa07a", 0.70, "3a4a30", 20.0, "tas", {"yagmur_ic_dongu": -24.0, "vizilti_dongu": -33.0}],
	["6c7ea6", 0.62, "1c2434", 30.0, "ahsap", {"ruzgar_dongu": -20.0, "yagmur_ic_dongu": -12.0}],
	["7484a8", 0.80, "2a3244", 74.0, "kar", {"yagmur_dongu": -13.0, "ruzgar_dongu": -21.0}],
]
var katlar: Array[Kat] = []
var merdiven: Kat
var sokak: Kat
var kapi := Node3D.new()
var _hava := -1
var _neon: SpotLight3D
var _damla := 0.0
var _uyurgezer: Kisi
var _uyur_e: Etkilesim
var _uyur_t := 0.0
var _nefes_t := 0.0
var _izi: Kat
var _uyuyan: Kat

func kur() -> void:
	ortam.background_color = Color("1a1e29")
	ortam.fog_depth_begin = 5.0
	merdiven = _ekle(_merdiven, 0.0)
	katlar = [_ekle(_salon, 0.0), _ekle(_kadife, H), _ekle(_sera, H * 2.0), _ekle(_akinti, H * 3.0)]
	sokak = _ekle(_sokak, 0.0)
	_izi = _ekle(_izler, H)
	_uyuyan = _ekle(_uyuyan_kur, H)
	_kapi_kur()
	for k: Kat in [merdiven, sokak] + katlar:
		etkilesimler.merge(k.etkilesimler)
		kisiler.merge(k.kisiler)
		_konusanlar.append_array(k._konusanlar)

func _ekle(f: Callable, y: float) -> Kat:
	var k := Kat.new(f)
	k.position.y = y
	add_child(k)
	return k

func basla() -> void:
	if Oyun.durum.get("pansiyon", "kat") == "sokak":
		oyuncu_koy(Vector3(5.2, 0, -7.6), 120, "kar")
	else:
		oyuncu_koy(KAPI_DENIZ + Vector3(0, H * 3.0, 0.75), 180, "ahsap")
	oyuncu.floor_snap_length = 0.35
	_muzik_ayarla(true)
	_havayi_degistir(true)
	if not Oyun.kosul("pansiyon_goruldu"):
		giris("p_giris", "pansiyon_goruldu", 1.2)

func _muzik_ayarla(ilk := false) -> void:
	# iğne yokken salondaki radyo uzaktan, boğuk çalar; konunca vals bütün binaya yayılır
	if Oyun.kosul("gece"):
		Ses.muzik("gece")
	else:
		Ses.muzik("pansiyon", 2.5, true, -7.0 if Oyun.kosul("igne_yerinde") else -19.0)
	if not ilk and Oyun.kosul("igne_yerinde"):
		var i: int = Ses._etkin
		create_tween().tween_property(Ses._muzik[i], "volume_db", -6.0, 3.0)

func kat_no() -> int:
	return clampi(roundi(oyuncu.position.y / H), 0, 3)

func _havayi_degistir(hemen := false) -> void:
	var n := kat_no()
	if n == 0 and oyuncu.position.z < -5.0:
		n = 4
	var p := oyuncu.position
	var merdivende := p.x < -7.0
	merdiven.visible = n != 4 and (p.x < -1.0 or n > 0 or p.z > 0.0)
	for i in 4:
		katlar[i].visible = i == n or (n == 4 and i == 0) or (merdivende and absf(p.y - i * H) < 2.3)
	sokak.visible = n == 4 or katlar[0].visible
	_izi.visible = katlar[1].visible and Oyun.kosul(["igne_basla", "!igne_yerinde"])
	_uyuyan.visible = katlar[1].visible and Oyun.kosul("sukru_uyur")
	_uyurgezer.visible = not Oyun.kosul("sukru_uyur")
	if n == _hava:
		return
	_hava = n
	var h: Array = HAVA[n]
	oyuncu.zemin_sesi = h[4]
	Ses.ortam(h[5])
	var guc: float = h[1] * (0.72 if Oyun.kosul("gece") else 1.0)
	if hemen:
		ortam.ambient_light_color = Color(h[0])
		ortam.ambient_light_energy = guc
		ortam.fog_light_color = Color(h[2])
		ortam.fog_depth_end = h[3]
		return
	var t := create_tween().set_parallel()
	t.tween_property(ortam, "ambient_light_color", Color(h[0]), 1.4)
	t.tween_property(ortam, "ambient_light_energy", guc, 1.4)
	t.tween_property(ortam, "fog_light_color", Color(h[2]), 1.4)
	t.tween_property(ortam, "fog_depth_end", h[3], 1.4)

func neon_yan(yan: float) -> void:
	if _neon:
		_neon.light_energy = lerpf(0.2, 3.4, yan)

func _olay(ad: String) -> void:
	match ad:
		"harita":
			Arayuz.harita()
		"vals":
			Ses.efekt_3b("bardak", kisiler["virjin"], -8)
			_muzik_ayarla()

func _process(d: float) -> void:
	if oyuncu == null or not is_visible_in_tree():
		return
	_havayi_degistir()
	# sokak kapısı yaklaşanı içeri alır
	var u := Vector2(oyuncu.position.x - 1.2, oyuncu.position.z + 4.95).length()
	var ac := -100.0 if u < 1.7 and oyuncu.position.y < 1.0 else 0.0
	if ac != 0.0 and kapi.rotation_degrees.y > -2.0 and _hava in [0, 4]:
		Ses.efekt_3b("kapi_ac", kapi, -8)
	kapi.rotation_degrees.y = lerpf(kapi.rotation_degrees.y, ac, 1.0 - exp(-5.0 * d))
	_damla -= d
	if _damla < 0.0 and _hava == 3:
		_damla = randf_range(0.35, 1.1) * (1.0 if Oyun.yagan == "yagmur" else 4.0) # karda yalnız eriyen damlar
		var n := Node3D.new()
		n.position = Vector3(randf_range(-5, 5), H * 3.0 + 0.3, 1.9)
		add_child(n)
		Ses.efekt_3b("damla%d" % (randi() % 4), n, -9.0, false, 10.0).finished.connect(n.queue_free)
	# soğukta Deniz'in nefesi görünür
	_nefes_t = fmod(_nefes_t + d, 4.2)
	if _uyurgezer:
		_yurut(d)

## Şükrü uykusunda koridoru arşınlar; biri yaklaşınca durur.
func _yurut(d: float) -> void:
	var k := _uyurgezer
	var yakin := (oyuncu.global_position - k.global_position).length() < 2.3
	var once := k.position
	if not yakin:
		_uyur_t += d
	var t := fposmod(_uyur_t * 0.55, 13.0)
	var x := t if t < 6.5 else 13.0 - t
	k.position.x = -5.2 + x
	k.eylem = "dur" if yakin else "yuru"
	if not yakin and absf(k.position.x - once.x) > 0.0001:
		k.rotation_degrees.y = rad_to_deg(lerp_angle(k.rotation.y, PI * 0.5 * signf(k.position.x - once.x), 1.0 - exp(-4.0 * d)))
	_uyur_e.position = k.position + Vector3(0, 0.95, 0)

# ------------------------------------------------------------------ merdiven
func _merdiven(k: Kat) -> void:
	var tas := malz("55524e", {"desen": 4, "ikinci": "4a4743", "olcu": Vector2(0.4, 0.4), "kir": 0.8, "parlak": 0.15})
	var duvar := malz("4b4a45", {"desen": 1, "olcu": Vector2(0.5, 0.24), "kir": 0.9, "siva": 0.75, "ikinci": "5c574f"})
	var ahsap := malz("4a3222", {"desen": 2, "olcu": Vector2(0.9, 0.12), "kir": 0.5, "parlak": 0.25})
	var demir := malz("22242a", {"kir": 0.4, "parlak": 0.4})
	var top := H * 3.0 + 3.0
	k.kutu(Vector3(0.2, top, 6.0), Vector3(-9.8, top * 0.5, 0.12), duvar, true)
	k.kutu(Vector3(2.7, top, 0.2), Vector3(-8.45, top * 0.5, -2.8), duvar, true)
	k.kutu(Vector3(2.7, top, 0.2), Vector3(-8.45, top * 0.5, 3.05), duvar, true)
	k.kutu(Vector3(0.2, top, 3.55), Vector3(-7.1, top * 0.5, -1.02), duvar, true)
	k.kutu(Vector3(2.9, 0.2, 6.0), Vector3(-8.45, top + 0.1, 0.12), tas)
	k.kutu(Vector3(2.7, 0.2, 6.0), Vector3(-8.45, -0.1, 0.12), tas, true)
	k.engel(Vector3(0.10, top, 2.6), Vector3(-8.45, top * 0.5, 0))
	var aci := rad_to_deg(atan2(H * 0.5, 2.6))
	var boy := Vector2(H * 0.5, 2.6).length()
	for n in 3:
		var y := n * H
		k.kutu(Vector3(2.7, 0.2, 1.65), Vector3(-8.45, y + H - 0.1, 2.125), tas, true)
		k.kutu(Vector3(2.7, 0.2, 1.4), Vector3(-8.45, y + H * 0.5 - 0.1, -2.0), tas, true)
		for kol in 2:
			var s := 1.0 if kol == 0 else -1.0
			var x := -9.1 if kol == 0 else -7.8
			var y0 := y + kol * H * 0.5
			var g := StaticBody3D.new()   # basamakların altında düz rampa
			var c := CollisionShape3D.new()
			var b := BoxShape3D.new()
			b.size = Vector3(1.2, 0.2, boy)
			c.shape = b
			g.add_child(c)
			g.rotation_degrees.x = aci * s
			g.position = Vector3(x, y0 + H * 0.25 + 0.05, 0) - g.basis.y * 0.1
			k.add_child(g)
			for i in 9:
				k.kutu(Vector3(1.2, H / 18.0, 0.32), Vector3(x, y0 + H / 18.0 * (i + 0.5), s * (1.3 - 2.6 / 9.0 * (i + 0.5))), ahsap)
				k.kutu(Vector3(0.62, 0.012, 0.31), Vector3(x, y0 + H / 18.0 * (i + 1) + 0.003, s * (1.3 - 2.6 / 9.0 * (i + 0.5))), malz("5a2a2a", {"desen": 3, "ikinci": "4a2222", "olcu": Vector2(0.06, 1), "kir": 0.6}))
			var ix := x + (0.58 if kol == 0 else -0.58)
			k.hortum([Vector3(ix, y0 + 0.92, s * 1.3), Vector3(ix, y0 + 0.92 + H * 0.5, s * -1.3)], 0.028, ahsap)
			k.kutu(Vector3(0.05, 0.26, boy), Vector3(ix, y0 + H * 0.25 - 0.02, 0), ahsap, false, k, Vector3(aci * s, 0, 0))
			for i in 9:
				var yy := y0 + H / 18.0 * (i + 0.5)
				k.kutu(Vector3(0.018, 0.92, 0.018), Vector3(ix, yy + 0.46, s * (1.3 - 2.6 / 9.0 * (i + 0.5))), demir)
		# sahanlık penceresi ve lambası
		k.kis_cami(Vector3(-9.69, y + H * 0.5 + 1.45, -2.0), Vector2(0.8, 1.15), Vector3(0, 90, 0))
		k.kure(0.35, Vector3(-9.72, y + H * 0.5 + 0.84, -2.0), malz("a9b2c4", {"kir": 0.1}), k, 0.18)
		k.isik(Vector3(-9.0, y + H * 0.5 + 1.5, -1.9), "8fa8d8", 1.3, 3.2)
	for n in 4:
		var y := n * H
		k.titret(k.isik(Vector3(-8.45, y + 2.35, 2.1), ["ffc487", "ff8a6a", "b8e08a", "a8c0ff"][n], 1.5, 3.6))
		k.kure(0.07, Vector3(-8.45, y + 2.62, 2.1), k.isikli("ffd9a0", 1.6))
		k.silindir(0.14, 0.05, Vector3(-8.45, y + 2.72, 2.1), demir, k, Vector3.ZERO, 0.03, 14)
		var l := k.yazi(["Z", "1", "2", "3"][n], Vector3(-9.69, y + 1.75, 2.1), 0.62, "b9ad8d", Vector3(0, 90, 0))
		l.name = "KatNo%d" % n
	# en üstte yukarı çıkan kol yok; boşluğun başında korkuluk
	var u := H * 3.0
	k.engel(Vector3(1.3, 1.2, 0.08), Vector3(-9.1, u + 0.6, 1.32))
	k.hortum([Vector3(-9.7, u + 0.95, 1.32), Vector3(-8.5, u + 0.95, 1.32)], 0.028, ahsap)
	for i in 7:
		k.kutu(Vector3(0.02, 0.95, 0.02), Vector3(-9.6 + i * 0.17, u + 0.47, 1.32), demir)
	# zeminde merdiven altı: kömürlük
	k.kutu(Vector3(1.25, 2.95, 0.08), Vector3(-7.8, 1.47, 1.24), ahsap, true)
	k.kutu(Vector3(0.75, 1.75, 0.10), Vector3(-7.8, 0.88, 1.25), malz("3a2a1e", {"desen": 5, "olcu": Vector2(3, 0.15), "kir": 0.6}))
	k.kure(0.03, Vector3(-7.52, 0.9, 1.31), malz("a88a50", {"parlak": 1.0}))

# ------------------------------------------------------------------ koridorların ortak gövdesi
func _koridor(k: Kat, zemin: Material, duvar: Material, tavan: Material, lambri: Material, citali := 0.9) -> void:
	k.kutu(Vector3(14.4, 0.2, 2.6), Vector3(0, -0.1, 1.85), zemin, true)
	k.kutu(Vector3(14.4, 0.2, 2.6), Vector3(0, 2.9, 1.85), tavan)
	for z: float in [0.65, 3.05]:
		var s := 1.0 if z < 1.0 else -1.0
		k.kutu(Vector3(14.0, 2.8, 0.2), Vector3(0, 1.4, z), duvar, true)
		k.kutu(Vector3(14.0, citali, 0.03), Vector3(0, citali * 0.5, z + s * 0.11), lambri)
		k.kutu(Vector3(14.0, 0.05, 0.06), Vector3(0, citali + 0.02, z + s * 0.12), lambri)
		k.kutu(Vector3(14.0, 0.12, 0.05), Vector3(0, 0.06, z + s * 0.125), lambri)
		k.kutu(Vector3(14.0, 0.09, 0.09), Vector3(0, 2.755, z + s * 0.14), lambri)
	k.kutu(Vector3(0.2, 2.8, 2.4), Vector3(7.1, 1.4, 1.85), duvar, true)
	_merdiven_agzi(k, duvar, lambri)

func _merdiven_agzi(k: Kat, duvar: Material, lambri: Material) -> void:
	k.kutu(Vector3(0.2, 2.8, 0.6), Vector3(-7.1, 1.4, 1.05), duvar, true)
	k.kutu(Vector3(0.2, 2.8, 0.2), Vector3(-7.1, 1.4, 2.85), duvar, true)
	k.kutu(Vector3(0.2, 0.6, 1.4), Vector3(-7.1, 2.5, 2.05), duvar)
	for z: float in [1.37, 2.73]:
		k.kutu(Vector3(0.26, 2.2, 0.08), Vector3(-7.1, 1.1, z), lambri)
	k.kutu(Vector3(0.26, 0.09, 1.44), Vector3(-7.1, 2.2, 2.05), lambri)

## Koridor kapısı. kuzey: duvarı z=0.75'te; değilse 2.95'te.
func _oda_kapisi(k: Kat, x: float, kuzey: bool, no: String, renk: String, pervaz: Material, aralik := 0.0) -> void:
	var z := 0.75 if kuzey else 2.95
	var g := k.grup(Vector3(x, 0, z), Vector3(0, 0 if kuzey else 180, 0))
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(0.11, 2.2, 0.10), Vector3(s * 0.52, 1.1, 0.04), pervaz, false, g)
	k.kutu(Vector3(1.24, 0.12, 0.12), Vector3(0, 2.22, 0.04), pervaz, false, g)
	k.kutu(Vector3(0.94, 2.16, 0.02), Vector3(0, 1.08, 0.015), malz("0b0b0e", {"kir": 0.0}), false, g)
	var y := k.grup(Vector3(-0.46, 0, 0.04), Vector3(0, -aralik, 0), g)
	var m := malz(renk, {"desen": 2, "olcu": Vector2(0.24, 3), "kir": 0.55, "parlak": 0.15})
	var ic := malz(Color(renk).darkened(0.18).to_html(false), {"desen": 2, "olcu": Vector2(0.24, 3), "kir": 0.55})
	k.kutu(Vector3(0.92, 2.14, 0.05), Vector3(0.46, 1.07, 0.0), m, false, y)
	for p: Array in [[0.26, 0.62, 0.80], [0.66, 0.62, 0.80], [0.26, 1.56, 0.62], [0.66, 1.56, 0.62]]:
		k.kutu(Vector3(0.28, p[2], 0.06), Vector3(p[0], p[1], 0.0), ic, false, y)
	k.kure(0.034, Vector3(0.84, 1.02, 0.06), malz("b08d46", {"parlak": 1.0, "kir": 0.2}), y)
	if no != "":
		k.kutu(Vector3(0.17, 0.11, 0.012), Vector3(0.46, 1.98, 0.030), malz("b08d46", {"parlak": 0.9, "kir": 0.25}), false, y)
		k.yazi(no, Vector3(0.46, 1.985, 0.038), 0.085, "1f1712", Vector3.ZERO, false, y)

func _aplik(k: Kat, x: float, kuzey: bool, renk: String, guc: float, golge := false, titrer := false, abajur := "8a6a4a") -> void:
	var z := 0.75 if kuzey else 2.95
	var s := 1.0 if kuzey else -1.0
	k.kutu(Vector3(0.08, 0.18, 0.03), Vector3(x, 1.85, z + s * 0.015), malz("7a6238", {"parlak": 0.9}))
	k.hortum([Vector3(x, 1.82, z + s * 0.02), Vector3(x, 1.80, z + s * 0.12), Vector3(x, 1.88, z + s * 0.13)], 0.010, malz("7a6238", {"parlak": 0.9}))
	k.silindir(0.10, 0.15, Vector3(x, 1.98, z + s * 0.13), malz(abajur, {"kir": 0.2, "isima": Color(renk).darkened(0.72).to_html(false)}), k, Vector3.ZERO, 0.06, 14)
	k.kure(0.035, Vector3(x, 1.90, z + s * 0.13), k.isikli(renk, 1.9))
	var l := k.isik(Vector3(x, 1.95, z + s * 0.32), renk, guc, 4.6, golge)
	if titrer:
		k.titret(l)

# ------------------------------------------------------------------ üçüncü kat: akıntı
func _akinti(k: Kat) -> void:
	var zemin := malz("40332c", {"desen": 2, "olcu": Vector2(1.6, 0.15), "kir": 0.8, "islak": 0.34, "parlak": 0.0})
	var duvar := malz("46505e", {"desen": 3, "ikinci": "3c4653", "olcu": Vector2(0.26, 1), "kir": 1.0})
	var tavan := malz("4a4d52", {"kir": 1.0})
	var lambri := malz("2c3038", {"desen": 2, "olcu": Vector2(0.18, 2), "kir": 0.7})
	_koridor(k, zemin, duvar, tavan, lambri)
	_oda_kapisi(k, KAPI_DENIZ.x, true, "35", "4a3a2c", lambri)
	_oda_kapisi(k, -3.4, true, "33", "38475a", lambri)
	_oda_kapisi(k, -1.0, false, "32", "3f4148", lambri)
	_oda_kapisi(k, 4.4, false, "34", "5a4632", lambri, 11.0)
	k.hortum([Vector3(4.86, 1.35, 2.93), Vector3(4.80, 1.30, 2.86), Vector3(4.74, 1.35, 2.80)], 0.006, malz("a88a50", {"parlak": 1.0}))
	# paspas
	k.kutu(Vector3(0.8, 0.014, 0.42), Vector3(KAPI_DENIZ.x, 0.007, 1.02), malz("4b4438", {"desen": 3, "ikinci": "3d372d", "olcu": Vector2(0.05, 1), "kir": 0.8}))
	_aplik(k, 0.4, true, "ffb873", 2.0, false, true)
	_aplik(k, -5.4, false, "a8c4ff", 1.5, false, true, "5a6a80")
	# tavanda delik: hava koridora yağar, kiracı olur
	var kr := malz("a9b2c4", {"kir": 0.12})
	k.kutu(Vector3(1.0, 0.05, 0.9), Vector3(5.9, 2.79, 1.85), k.isikli("8ea6d6", 0.9))
	for i in 9:
		var a := TAU * i / 9.0
		k.kutu(Vector3(0.42, 0.05, 0.12), Vector3(5.9 + 0.52 * cos(a), 2.76 - 0.03 * (i % 3), 1.85 + 0.46 * sin(a)), malz("5a4636", {"desen": 2, "olcu": Vector2(1, 0.1), "kir": 0.6}), false, k, Vector3(i * 7, rad_to_deg(-a) + 90, 10))
	k.spot(Vector3(5.9, 2.72, 1.85), Vector3(5.85, 0, 1.85), "a8c0f0", 5.0, 5.5, 42)
	k.huzme(Vector3(5.9, 2.75, 1.85), Vector3(5.9, 0.1, 1.85), 0.40, 0.95, "a8c0f0", 0.13)
	k.kis(Vector3(5.9, 1.4, 1.85), Vector3(0.42, 1.35, 0.36), 26, 60)
	for p: Array in [[5.95, 1.75, 0.95, 0.24], [6.45, 2.2, 0.6, 0.26], [5.35, 2.3, 0.5, 0.18], [6.5, 1.2, 0.5, 0.22]]:
		k.kure(p[2], Vector3(p[0], 0.0, p[1]), kr, k, p[3])
	# kardan kiracı
	var kk := Vector3(6.2, 0.10, 1.75)
	k.kure(0.34, kk + Vector3(0, 0.24, 0), kr, k, 0.9)
	k.kure(0.25, kk + Vector3(0, 0.70, 0), kr, k, 0.95)
	k.kure(0.17, kk + Vector3(0, 1.06, 0), kr)
	for z: float in [-0.055, 0.055]:
		k.kure(0.018, kk + Vector3(-0.155, 1.10, z), malz("17171b"))
	k.silindir(0.022, 0.14, kk + Vector3(-0.22, 1.045, 0), malz("b5602c"), k, Vector3(0, 0, 90), 0.004, 8)
	k.silindir(0.15, 0.02, kk + Vector3(0, 1.20, 0), malz("26282e"), k, Vector3(0, 0, 5), -1, 14)
	k.silindir(0.10, 0.16, kk + Vector3(0.01, 1.28, 0), malz("26282e"), k, Vector3(0, 0, 5), 0.09, 14)
	k.hortum([kk + Vector3(-0.12, 0.90, 0.14), kk + Vector3(-0.21, 0.87, 0), kk + Vector3(-0.10, 0.88, -0.15), kk + Vector3(0.1, 0.9, -0.12), kk + Vector3(0.1, 0.9, 0.12), kk + Vector3(-0.12, 0.90, 0.14), kk + Vector3(-0.24, 0.66, 0.14)], 0.028, malz("8a3a30"))
	k.hortum([kk + Vector3(-0.05, 0.75, 0.2), kk + Vector3(-0.35, 0.62, 0.42)], 0.012, malz("3a2a1e"))
	k.kutu(Vector3(0.16, 0.36, 0.26), kk + Vector3(-0.38, 0.52, 0.45), malz("5a3a28", {"kir": 0.3})) # evrak çantası
	k.engel(Vector3(0.7, 0.8, 0.7), kk + Vector3(0, 0.4, 0))
	# kovalar, tersine asılmış şemsiyeler, ıslak tavan lekeleri
	for p: Array in [[-5.9, 1.05], [-4.6, 2.62], [-2.1, 1.10], [0.6, 2.60], [3.3, 2.55]]:
		Dekor.kova(k, Vector3(p[0], 0, p[1]), ["6f7579", "7a5a4a", "5a6a5c"][absi(int(p[0])) % 3])
		k.engel(Vector3(0.28, 0.5, 0.28), Vector3(p[0], 0.25, p[1]))
		k.buhar(Vector3(p[0], 2.74, p[1]), Vector3(0, -2.4, 0), 0.035, 3, Color(0.75, 0.85, 1.0, 0.9), 1.05)
	k.kutu(Vector3(0.24, 0.12, 0.17), Vector3(-0.2, 0.06, 1.05), malz("8a8d90", {"parlak": 0.8}))
	for p: Array in [[-4.4, 1.5, "7a3b2e"], [-1.0, 2.0, "4b6a4a"], [1.6, 2.1, "3a4458"]]:
		var g := k.grup(Vector3(p[0], 2.36, p[1]), Vector3(8, p[0] * 40.0, 6))
		k.silindir(0.02, 0.17, Vector3.ZERO, malz(p[2], {"kir": 0.3}), g, Vector3.ZERO, 0.46, 8)
		k.silindir(0.45, 0.004, Vector3(0, 0.075, 0), malz("2c3a44", {"parlak": 1.0, "kir": 0.0}), g, Vector3.ZERO, -1, 8)
		k.hortum([Vector3(0, -0.08, 0), Vector3(0, 0.44, 0)], 0.008, malz("2b2c32"), g)
	# donmuş çamaşır ipi
	Dekor.kablo(k, Vector3(-6.9, 2.45, 1.0), Vector3(-2.9, 2.45, 2.8), 0.12, 0.005, "b9a878")
	for i in 4:
		var t := 0.24 + i * 0.17
		k.kutu(Vector3([0.40, 0.14, 0.44, 0.16][i], [0.56, 0.34, 0.48, 0.34][i], 0.014), Vector3(-6.9, 2.45, 1.0).lerp(Vector3(-2.9, 2.45, 2.8), t) + Vector3(0, -0.40 + 0.1 * (i % 2), 0), malz(["8d95a8", "7a4a42", "9a927c", "7a4a42"][i], {"kir": 0.3}), false, k, Vector3([4, -9, 3, 12][i], -24, [3, 0, -4, 0][i]))
	# buz sarkıtları
	var r := RandomNumberGenerator.new()
	r.seed = 9
	for i in 26:
		var h := r.randf_range(0.06, 0.30)
		k.silindir(0.002, h, Vector3(r.randf_range(-6.5, 5.2), 2.71 - h * 0.5, 0.87 if i % 2 else 2.83), malz("9fb4d0", {"parlak": 1.0, "kir": 0.0}), k, Vector3.ZERO, 0.018, 6)
	Dekor.radyator(k, Vector3(-0.6, 0, 0.90), Vector3.ZERO, 9, 0.55)
	k.kutu(Vector3(0.62, 0.42, 0.20), Vector3(-0.6, 0.42, 0.92), malz("7a4a42", {"desen": 4, "ikinci": "8d8468", "olcu": Vector2(0.1, 0.1), "kir": 0.3}))
	k.yer_sisi(Vector3(3.5, 0.10, 1.85), Vector2(7, 2.1), Color(0.55, 0.65, 0.85, 0.16), 1)
	Dekor.kagit_yigini(k, Vector3(2.75, 0, 1.0), 14, 2)
	# örülmüş kapı: bulan adamınki
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(0.11, 2.2, 0.10), Vector3(1.6 + s * 0.52, 1.1, 2.91), lambri)
	k.kutu(Vector3(1.24, 0.12, 0.12), Vector3(1.6, 2.22, 2.91), lambri)
	k.kutu(Vector3(0.94, 2.16, 0.06), Vector3(1.6, 1.08, 2.93), malz("6a4a3c", {"desen": 1, "olcu": Vector2(0.24, 0.10), "kir": 0.6}))
	var ra := k.kisi("rauf", Vector3(-2.3, 0, 1.35), 20)
	ra.eline_ver("sag", ra._el_esyasi("fincan"))
	var saganak := k.buhar(Vector3(-2.3, 2.45, 1.35), Vector3(0, -2.2, 0), 0.03, 10, Color(0.75, 0.85, 1.0, 0.8), 0.32)
	saganak.set_meta("yagis", "yagmur") # karda diner
	saganak.add_to_group("hava")
	Oyun.hava_ver(saganak)
	k.konusulan("rauf", "p_rauf")
	k.etkilesim("p_31", "Kapı 35", KAPI_DENIZ + Vector3(0, 1.1, 0.05), Vector3(0.95, 2.1, 0.16), "Gir")
	k.etkilesim("p_34", "Kapı 34", Vector3(4.4, 1.15, 2.88), Vector3(0.95, 2.1, 0.2), "Konuş")
	k.etkilesim("p_kardan", "Kardan kiracı", kk + Vector3(0, 0.65, 0), Vector3(0.75, 1.3, 0.75), "Bak")
	k.etkilesim("p_kova", "Kovalar", Vector3(0.6, 0.2, 2.6), Vector3(0.42, 0.42, 0.42), "Bak")
	k.etkilesim("p_orulu", "Örülmüş kapı", Vector3(1.6, 1.1, 2.88), Vector3(0.95, 2.1, 0.1), "Bak")

# ------------------------------------------------------------------ ikinci kat: sera
func _sera(k: Kat) -> void:
	var zemin := malz("4a4438", {"desen": 4, "ikinci": "565a42", "olcu": Vector2(0.4, 0.4), "kir": 1.0})
	var duvar := malz("5c6a4c", {"desen": 3, "ikinci": "526044", "olcu": Vector2(0.30, 1), "kir": 0.9})
	var tavan := malz("565e48", {"kir": 1.0})
	var lambri := malz("3e4a34", {"desen": 2, "olcu": Vector2(0.18, 2), "kir": 0.7})
	_koridor(k, zemin, duvar, tavan, lambri, 0.7)
	_oda_kapisi(k, -3.6, true, "21", "4f6347", lambri)
	_oda_kapisi(k, 1.0, true, "22", "5a5a3e", lambri)
	_oda_kapisi(k, -1.2, false, "23", "4a5a44", lambri)
	_oda_kapisi(k, 3.6, false, "24", "4f6347", lambri)
	k.kis_cami(Vector3(6.99, 1.6, 1.85), Vector2(1.1, 1.3), Vector3(0, -90, 0), "24303a", "3e4a34")
	var y3 := ["5d8447", "78a058", "4c6a3a", "8fae5a"]
	var r := RandomNumberGenerator.new()
	r.seed = 12
	# büyüme lambaları: biri pembe, biri sarı
	for p: Array in [[-3.0, "ff9ac0"], [1.2, "ffe08a"], [4.9, "ff9ac0"]]:
		k.kutu(Vector3(1.3, 0.05, 0.16), Vector3(p[0], 2.42, 1.85), malz("8a8d90", {"parlak": 0.7}))
		k.kutu(Vector3(1.2, 0.03, 0.09), Vector3(p[0], 2.39, 1.85), k.isikli(p[1], 1.6))
		for s: float in [-0.5, 0.5]:
			k.hortum([Vector3(p[0] + s, 2.44, 1.85), Vector3(p[0] + s, 2.8, 1.85)], 0.005, malz("2b2c32"))
		k.isik(Vector3(p[0], 2.2, 1.85), p[1], 2.1, 4.6)
	# duvar dipleri: oluk, saksılar, toprak
	for x in 12:
		var px := -6.2 + x * 1.08
		for kuzey: bool in [true, false]:
			var kapida := false
			for d: float in ([-3.6, 1.0] if kuzey else [-1.2, 3.6]):
				kapida = kapida or absf(px - d) < 0.95
			if kapida or (not kuzey and px < -5.0) or r.randf() < 0.12:
				continue
			var pz := 0.98 if kuzey else 2.72
			var b := r.randf_range(0.11, 0.17)
			var tur := r.randi() % 5
			if tur == 0: # ayakkabı da saksıdır
				k.kutu(Vector3(0.10, 0.07, 0.27), Vector3(px, 0.045, pz), malz("3a2620", {"parlak": 0.4}))
				k.kutu(Vector3(0.10, 0.10, 0.12), Vector3(px, 0.11, pz - 0.06), malz("3a2620", {"parlak": 0.4}))
				k.bitki(Vector3(px, 0.15, pz - 0.06), 0.45, 4, x * 7, y3)
			else:
				k.saksi(Vector3(px, 0, pz), b, ["a5553a", "7a6a52", "8a4a3a", "5a6a78"][tur - 1])
				k.bitki(Vector3(px, b * 1.6, pz), r.randf_range(0.6, 1.45), 9, x * 5 + int(kuzey), y3)
			k.engel(Vector3(0.3, 0.6, 0.3), Vector3(px, 0.3, pz))
	# sarmaşık: tavandan, borulardan, kapıların üstünden
	Dekor.boru(k, [Vector3(-6.9, 2.62, 0.95), Vector3(6.9, 2.62, 0.95)], 0.045, malz("7a5a3a", {"parlak": 0.5, "kir": 0.7}))
	for i in 34:
		var x0 := r.randf_range(-6.6, 6.4)
		var zz := 0.96 if i % 2 else 2.80
		var boy := r.randf_range(0.30, 1.35)
		var n := []
		for t in 6:
			n.append(Vector3(x0 + 0.10 * sin(t * 1.4 + i), 2.72 - boy * t / 5.0, zz + 0.03 * cos(t * 2.0)))
		k.hortum(n, 0.006, malz("4c6a3a", {"kir": 0.1}))
		for v: Vector3 in n:
			for t in 2:
				k.yaprak(v + Vector3(r.randf_range(-0.07, 0.07), r.randf_range(-0.06, 0.06), 0.02), r.randf_range(0.05, 0.10), y3[r.randi() % 4], Vector3(r.randf_range(40, 100), r.randf_range(0, 360), 0))
	# tavanı kaplayan dallar
	for i in 90:
		k.yaprak(Vector3(r.randf_range(-6.7, 6.7), 2.72 - r.randf() * 0.12, 0.95 + pow(r.randf(), 2.0) * 0.55 if i % 2 else 2.80 - pow(r.randf(), 2.0) * 0.55), r.randf_range(0.08, 0.17), y3[r.randi() % 4], Vector3(r.randf_range(-30, 30), r.randf_range(0, 360), r.randf_range(-30, 30)))
	# marul ekili yatak
	var ya := Vector3(5.75, 0, 2.35)
	var de := malz("3a3c42", {"parlak": 0.5})
	k.kutu(Vector3(1.75, 0.07, 0.8), ya + Vector3(0, 0.34, 0), de)
	k.kutu(Vector3(1.70, 0.20, 0.76), ya + Vector3(0, 0.46, 0), malz("3a2a1e", {"kir": 0.9}))
	for x: float in [-0.88, 0.88]:
		k.kutu(Vector3(0.05, 0.95 if x > 0 else 0.7, 0.8), ya + Vector3(x, 0.45, 0), de)
	for i in 10:
		var p := ya + Vector3(-0.68 + (i % 5) * 0.34, 0.57, -0.18 + (i / 5) * 0.36)
		for t in 7:
			k.yaprak(p + Vector3(cos(t * 0.9) * 0.05, 0.03, sin(t * 0.9) * 0.05), 0.085, "8fae5a" if t % 2 else "a8c46a", Vector3(0, -t * 51.0, 42))
	k.kutu(Vector3(0.34, 0.12, 0.55), ya + Vector3(0.62, 0.62, 0), malz("c9c2b0", {"kir": 0.3}))
	k.engel(Vector3(1.8, 0.7, 0.85), ya + Vector3(0, 0.35, 0))
	# kaktüs rafı
	var ra := Vector3(-0.9, 0, 0.98)
	k.kutu(Vector3(1.25, 0.05, 0.34), ra + Vector3(0, 0.82, 0), malz("4a3222", {"desen": 2, "olcu": Vector2(1, 0.12)}))
	for x: float in [-0.55, 0.55]:
		k.kutu(Vector3(0.05, 0.8, 0.30), ra + Vector3(x, 0.40, 0), malz("4a3222", {"desen": 2, "olcu": Vector2(1, 0.12)}))
	k.engel(Vector3(1.3, 0.84, 0.36), ra + Vector3(0, 0.42, 0))
	for i in 3:
		var p := ra + Vector3(-0.40 + i * 0.40, 0.845, 0.02)
		var h: float = [0.52, 0.20, 0.34][i]
		k.saksi(p, 0.085, ["7a6a52", "a5553a", "5a6a78"][i])
		var ty := p + Vector3(0, 0.14 + h * 0.5, 0)
		var ye := malz(["4f7a52", "5d8a5a", "4a6e58"][i], {"desen": 3, "ikinci": "44664a", "olcu": Vector2(0.02, 1), "kir": 0.1})
		var g := k.kure(0.055 if i != 1 else 0.075, ty, ye)
		g.scale.y = h * 0.5 / (0.055 if i != 1 else 0.075)
		if i == 0:
			k.hortum([ty, ty + Vector3(0.11, 0.02, 0), ty + Vector3(0.11, 0.14, 0)], 0.028, ye)
		if i == 2:
			k.kure(0.032, ty + Vector3(0, h * 0.5, 0), malz("d86a8a", {"kir": 0.0}))
		for t in 26:
			var a := t * 2.4
			var yy := (t / 26.0 - 0.5) * h * 0.85
			var rr := (0.055 if i != 1 else 0.075) * sqrt(maxf(0.05, 1.0 - pow(yy / (h * 0.5), 2)))
			var e := ty + Vector3(cos(a) * rr, yy, sin(a) * rr)
			Dekor.ince(k, [e, e + Vector3(cos(a), 0.25, sin(a)) * 0.022], 0.0012, malz("e2dcc4", {"kir": 0.0}))
	# hortum, süzgeçli kova, buhar, nem
	k.hortum([Vector3(-6.0, 0.02, 1.5), Vector3(-4.8, 0.02, 1.9), Vector3(-3.6, 0.02, 1.4), Vector3(-2.2, 0.02, 1.7), Vector3(-1.8, 0.02, 2.3), Vector3(-2.3, 0.02, 2.5)], 0.016, malz("3f6a4a", {"parlak": 0.6}))
	var sk := Vector3(-2.55, 0, 2.45)
	k.silindir(0.11, 0.22, sk + Vector3(0, 0.11, 0), malz("6f8a8a", {"parlak": 0.8}), k, Vector3.ZERO, -1, 16)
	k.hortum([sk + Vector3(0.1, 0.06, 0), sk + Vector3(0.28, 0.26, 0)], 0.016, malz("6f8a8a", {"parlak": 0.8}))
	k.silindir(0.02, 0.04, sk + Vector3(0.30, 0.28, 0), malz("6f8a8a", {"parlak": 0.8}), k, Vector3(0, 0, -45), 0.05, 12)
	for x: float in [-5.5, 2.4]:
		k.buhar(Vector3(x, 2.5, 1.0), Vector3(0.1, -0.35, 0.18), 0.6, 9, Color(0.75, 0.85, 0.70, 0.12), 3.0)
	k.yer_sisi(Vector3(0, 0.12, 1.85), Vector2(13.6, 2.1), Color(0.62, 0.72, 0.55, 0.20), 2)
	k.kul_yagdir(Vector3(0, 1.4, 1.85), Vector3(6.6, 1.3, 1.0), 60, Color(0.86, 0.90, 0.62, 0.55))
	k.kisi("cevdet", Vector3(0.05, 0, 1.45), 25)
	k.konusulan("cevdet", "p_cevdet")
	k.etkilesim("p_kaktus", "Kaktüsler", ra + Vector3(-0.05, 1.08, 0.02), Vector3(1.0, 0.55, 0.36), "İncele")
	k.etkilesim("p_yatak", "Ekili yatak", ya + Vector3(0, 0.5, 0), Vector3(1.8, 0.7, 0.9), "Bak")

# ------------------------------------------------------------------ birinci kat: kadife ve uyku
func _kadife(k: Kat) -> void:
	var zemin := malz("5a1f26", {"desen": 4, "ikinci": "4c1920", "olcu": Vector2(0.5, 0.5), "kir": 0.6})
	var duvar := malz("5c2a34", {"desen": 3, "ikinci": "6a3038", "olcu": Vector2(0.44, 1), "kir": 0.6})
	var tavan := malz("3a2026", {"kir": 0.7})
	var lambri := malz("33191a", {"desen": 2, "olcu": Vector2(0.18, 2), "kir": 0.4, "parlak": 0.5})
	_koridor(k, zemin, duvar, tavan, lambri, 1.0)
	var sari := malz("b08d46", {"parlak": 0.9, "kir": 0.3})
	_oda_kapisi(k, 3.6, true, "11", "4a1f2a", lambri)
	_oda_kapisi(k, -4.2, true, "12", "2f3450", lambri)
	_oda_kapisi(k, -1.6, false, "13", "3a2a2c", lambri)
	_aplik(k, 2.2, true, "ff9a5a", 1.8, false, false, "8a3a34")
	_aplik(k, 5.2, false, "ff9a5a", 1.8, true, false, "8a3a34")
	_aplik(k, -0.2, true, "ff7a4a", 1.1, false, false, "8a3a34")
	_aplik(k, -5.6, false, "7a86d8", 1.5, false, true, "3a4270")
	# uyuyan taraf kadifeyle ayrılmış
	k.hortum([Vector3(1.0, 2.62, 0.8), Vector3(1.0, 2.62, 2.9)], 0.02, sari)
	for p: Array in [[0.98, 0.52], [2.74, 0.52]]:
		for i in 4:
			k.bez(Vector3(1.0 + 0.03 * (i % 2), 2.60, p[0] - 0.12 + i * 0.11), Vector2(0.16, 2.5), "6e1f2a" if i % 2 else "5c1822", Vector3(0, 90 + 24 * (1 if i % 2 else -1), 0), 0.02)
	k.bez(Vector3(1.01, 2.66, 1.85), Vector2(2.1, 0.34), "6e1f2a", Vector3(0, 90, 0), 0.02)
	# Virjin'in köşesi: kanepe, sehpa, plaklar, afiş yerine boş çerçeveler
	var kd := malz("7a2430", {"kir": 0.3})
	var kn := Vector3(5.4, 0, 2.48)
	k.kutu(Vector3(1.7, 0.30, 0.66), kn + Vector3(0, 0.28, 0), kd)
	k.kutu(Vector3(1.7, 0.56, 0.16), kn + Vector3(0, 0.66, 0.30), kd)
	for x: float in [-0.86, 0.86]:
		k.silindir(0.12, 0.66, kn + Vector3(x, 0.52, 0), kd, k, Vector3(90, 0, 0), -1, 14)
		k.kutu(Vector3(0.18, 0.50, 0.62), kn + Vector3(x, 0.26, 0), kd)
	for i in 5:
		k.kure(0.016, kn + Vector3(-0.6 + i * 0.3, 0.70, 0.215), sari)
	k.engel(Vector3(2.0, 0.6, 0.75), kn + Vector3(0, 0.3, 0))
	var sh := Vector3(5.6, 0, 1.0)
	k.kutu(Vector3(0.6, 0.62, 0.40), sh + Vector3(0, 0.31, 0), lambri)
	k.engel(Vector3(0.6, 0.62, 0.40), sh + Vector3(0, 0.31, 0))
	for i in 9:
		k.silindir(0.15, 0.007, sh + Vector3(0.01 * sin(i * 2.0), 0.626 + i * 0.009, 0.01 * cos(i * 3.0)), malz(["c9b98a", "7a4a42", "5a6a78"][i % 3], {"kir": 0.4}), k, Vector3.ZERO, -1, 20)
	for i in 6:
		k.kutu(Vector3(0.006, 0.30, 0.30), Vector3(6.35 + i * 0.03, 0.16, 1.02), malz(["c9b98a", "7a4a42", "5a6a78", "8a7a55"][i % 4], {"kir": 0.4}), false, k, Vector3(0, 0, 9))
	for p: Array in [[2.9, 1.75, 0.34, 0.44, false], [4.95, 1.72, 0.44, 0.34, true], [6.2, 1.8, 0.36, 0.46, true]]:
		var z := 0.765 if p[4] else 2.935
		k.kutu(Vector3(p[2] + 0.08, p[3] + 0.08, 0.03), Vector3(p[0], p[1], z), sari)
		k.kutu(Vector3(p[2], p[3], 0.034), Vector3(p[0], p[1], z), malz("8a5a5c", {"kir": 0.6}))
	k.kutu(Vector3(0.10, 0.62, 0.10), Vector3(6.75, 0.31, 2.7), sari)
	k.saksi(Vector3(6.75, 0.62, 2.7), 0.11, "3a4270")
	for i in 7: # kadife güller, solmaz
		var a := i * 0.9
		var p := Vector3(6.75 + 0.12 * cos(a), 1.05 + 0.04 * (i % 3), 2.7 + 0.12 * sin(a))
		k.hortum([Vector3(6.75, 0.8, 2.7), p], 0.004, malz("3a4a34"))
		k.kure(0.034, p, malz("a3283a", {"kir": 0.0}))
	k.kis_cami(Vector3(6.99, 1.65, 1.75), Vector2(0.9, 1.2), Vector3(0, -90, 0), "2a2440", "33191a")
	for z: float in [1.18, 2.32]:
		k.bez(Vector3(6.90, 2.42, z), Vector2(0.34, 2.2), "6e1f2a", Vector3(0, 78, 0), 0.03)
	k.buhar(Vector3(4.6, 0.95, 2.2), Vector3(0.03, 0.14, -0.03), 0.4, 10, Color(0.80, 0.62, 0.66, 0.07), 5.0)
	# uyuyan taraf: koridora çıkarılmış yatak, yastığa sarılı saatler
	var ya := Vector3(-3.0, 0, 2.52)
	var cr := malz("8d95b8", {"desen": 3, "ikinci": "9aa2c4", "olcu": Vector2(0.10, 1), "kir": 0.3})
	k.kutu(Vector3(1.8, 0.10, 0.74), ya + Vector3(0, 0.30, 0), lambri)
	k.kutu(Vector3(1.75, 0.18, 0.72), ya + Vector3(0, 0.44, 0), malz("c9c2b0", {"kir": 0.3}))
	for x: float in [-0.90, 0.90]:
		k.kutu(Vector3(0.06, 0.95 if x < 0 else 0.62, 0.78), ya + Vector3(x, 0.45, 0), lambri)
	k.kutu(Vector3(1.15, 0.07, 0.80), ya + Vector3(0.28, 0.55, 0), cr)
	k.kutu(Vector3(0.36, 0.10, 0.52), ya + Vector3(-0.66, 0.57, 0), malz("d9d3c4", {"kir": 0.1}), false, k, Vector3(0, 0, 9))
	k.engel(Vector3(1.9, 0.6, 0.8), ya + Vector3(0, 0.3, 0))
	var r := RandomNumberGenerator.new()
	r.seed = 3
	for i in 5:
		var p := Vector3(-6.3 + i * 1.05 + (0.9 if i > 1 else 0.0), 1.62 + 0.14 * sin(i * 2.1), 0.80)
		k.silindir(0.15, 0.06, p, sari, k, Vector3(90, 0, 0), -1, 20)
		k.silindir(0.13, 0.065, p, malz("d6ccb2", {"kir": 0.2}), k, Vector3(90, 0, 0), -1, 20)
		var a := r.randf() * TAU
		Dekor.ince(k, [p + Vector3(0, 0, 0.038), p + Vector3(cos(a) * 0.10, sin(a) * 0.10, 0.038)], 0.004, malz("1f1712"))
		k.kutu(Vector3(0.40, 0.17, 0.10), p + Vector3(0, -0.06, 0.05), malz("a9a4b8", {"kir": 0.2}), false, k, Vector3(0, 0, r.randf_range(-14, 14)))
		k.hortum([p + Vector3(-0.08, -0.17, 0.10), p + Vector3(-0.06, 0.16, 0.04)], 0.006, malz("6e1f2a"))
	k.kisi("virjin", Vector3(4.35, 0, 1.35), 40)
	k.konusulan("virjin", "p_virjin")
	k.etkilesim("p_saatler", "Sarılmış saatler", Vector3(-2.6, 1.6, 0.86), Vector3(1.8, 0.6, 0.22), "Bak")
	k.etkilesim("p_toprak", "Halıdaki toprak", Vector3(2.6, 0.05, 1.7), Vector3(1.6, 0.14, 0.8), "İncele", ["igne_basla", "!igne_yerinde"])
	k.etkilesim("p_sukru_yatak", "Şükrü", ya + Vector3(0, 0.6, 0), Vector3(1.8, 0.5, 0.8), "Dinle", "sukru_uyur")
	_uyurgezer = k.kisi("sukru", Vector3(-4.5, 0, 1.55), 90)
	_uyur_e = k.konusulan("sukru", "p_sukru", Vector3(0.7, 1.9, 0.7), "!sukru_uyur")

## Yorganın altında biri.
func _uyuyan_kur(k: Kat) -> void:
	for i in 6:
		k.kure(0.22 - 0.015 * i, Vector3(-3.35 + i * 0.22, 0.55, 2.52 + 0.02 * sin(i * 2.0)), malz("8d95b8", {"desen": 3, "ikinci": "9aa2c4", "olcu": Vector2(0.10, 1), "kir": 0.3}), k, 0.72)
	k.kutu(Vector3(0.30, 0.17, 0.42), Vector3(-3.66, 0.69, 2.52), malz("d9d3c4", {"kir": 0.0}), false, k, Vector3(0, 0, 14))

## Kapı 11'den merdivene giden çıplak ayak izleri.
func _izler(k: Kat) -> void:
	for i in 9:
		var s := 1.0 if i % 2 else -1.0
		var g := k.grup(Vector3(3.3 - i * 0.42, 0.004, 1.62 + s * 0.09 + 0.05 * sin(i)), Vector3(0, -90 + 9 * s, 0))
		k.kure(0.05, Vector3(0, 0, 0.05), malz("2a1c14", {"kir": 0.0}), g, 0.10)
		k.kure(0.034, Vector3(0, 0, -0.07), malz("2a1c14", {"kir": 0.0}), g, 0.12)
		for t in 5:
			k.kure(0.011, Vector3(-0.036 + t * 0.018, 0, 0.115 - 0.006 * absi(t - 1)), malz("2a1c14", {"kir": 0.0}), g, 0.25)

# ------------------------------------------------------------------ zemin kat: salon ve vezne
func _salon(k: Kat) -> void:
	var gece := Oyun.kosul("gece")
	var zemin := malz("6e6455", {"desen": 4, "ikinci": "3f3a36", "olcu": Vector2(0.55, 0.55), "kir": 0.8, "parlak": 0.35, "islak": 0.12})
	var duvar := malz("6a5a42", {"desen": 3, "ikinci": "62523c", "olcu": Vector2(0.36, 1), "kir": 0.8})
	var tavan := malz("5a5040", {"kir": 1.0})
	var lambri := malz("3b2619", {"desen": 2, "olcu": Vector2(0.2, 2), "kir": 0.5, "parlak": 0.35})
	var sari := malz("b08d46", {"parlak": 0.9, "kir": 0.3})
	var demir := malz("22242a", {"kir": 0.5, "parlak": 0.4})
	k.kutu(Vector3(14.4, 0.2, 8.2), Vector3(0, -0.1, -0.95), zemin, true)
	k.kutu(Vector3(14.4, 0.2, 8.2), Vector3(0, 2.9, -0.95), tavan)
	k.kutu(Vector3(14.0, 2.8, 0.2), Vector3(0, 1.4, 3.05), duvar, true)
	k.kutu(Vector3(0.2, 2.8, 8.2), Vector3(7.1, 1.4, -0.95), duvar, true)
	k.kutu(Vector3(0.2, 2.8, 5.9), Vector3(-7.1, 1.4, -2.05), duvar, true)
	_merdiven_agzi(k, duvar, lambri)
	var pen := [[-5.0, 1.9, 0.75, 2.30], [-2.2, 1.9, 0.75, 2.30], [1.2, 1.2, 0.0, 2.25], [4.7, 2.2, 0.75, 2.30]]
	k.delikli_duvar(-7.0, 7.0, -4.95, 2.8, pen, duvar)
	# lambri ve tavan kirişleri
	k.kutu(Vector3(14.0, 0.95, 0.03), Vector3(0, 0.475, 2.935), lambri)
	k.kutu(Vector3(14.0, 0.06, 0.07), Vector3(0, 0.97, 2.92), lambri)
	k.kutu(Vector3(0.03, 0.95, 5.8), Vector3(-6.985, 0.475, -2.0), lambri)
	k.kutu(Vector3(0.07, 0.06, 5.8), Vector3(-6.97, 0.97, -2.0), lambri)
	for x: float in [-4.6, 0.0, 4.6]:
		k.kutu(Vector3(0.24, 0.18, 7.8), Vector3(x, 2.71, -0.95), lambri)
	for x: float in [-3.6, 3.4]:
		k.kutu(Vector3(0.30, 2.8, 0.30), Vector3(x, 1.4, 0.4), lambri, true)
		k.kutu(Vector3(0.42, 0.16, 0.42), Vector3(x, 0.08, 0.4), lambri)
	# pencere çerçeveleri, denizlikteki kar, perdeler
	for p: Array in pen:
		if p[2] == 0.0:
			continue
		var g: float = p[1]
		for x: float in [-0.5, 0.0, 0.5]:
			k.kutu(Vector3(0.06, 1.55, 0.10), Vector3(p[0] + x * g, 1.525, -4.95), lambri)
		for y: float in [0.76, 1.85, 2.29]:
			k.kutu(Vector3(g + 0.06, 0.06, 0.10), Vector3(p[0], y, -4.95), lambri)
		k.kutu(Vector3(g + 0.3, 0.05, 0.34), Vector3(p[0], 0.75, -4.80), lambri)
		k.engel(Vector3(g, 1.6, 0.15), Vector3(p[0], 1.52, -4.95))
		for i in 3:
			k.kure(0.42, Vector3(p[0] + (i - 1) * g * 0.32, 0.79, -5.06), malz("a9b2c4", {"kir": 0.1}), k, 0.24)
		for s: float in [-1.0, 1.0]:
			k.bez(Vector3(p[0] + s * (g * 0.5 - 0.05), 2.48, -4.78), Vector2(0.42, 1.95), "6a3a2a", Vector3(0, s * 14, 0), 0.02)
		k.hortum([Vector3(p[0] - g * 0.62, 2.50, -4.78), Vector3(p[0] + g * 0.62, 2.50, -4.78)], 0.016, sari)
		Dekor.radyator(k, Vector3(p[0], 0, -4.72), Vector3.ZERO, 13, 0.52)
	# kapı eşiği: paspas, erimiş kar
	k.kutu(Vector3(1.3, 0.016, 0.8), Vector3(1.2, 0.008, -4.3), malz("4b4438", {"desen": 3, "ikinci": "3d372d", "olcu": Vector2(0.05, 1), "kir": 0.8}))
	for i in 5:
		k.kure(0.12 + 0.03 * (i % 3), Vector3(1.2 + 0.5 * sin(i * 2.2), 0.012, -4.4 + 0.35 * cos(i * 1.7)), malz("a9b2c4", {"kir": 0.3}), k, 0.10)
	Dekor.aski(k, Vector3(2.45, 0, -4.45), "4a4038")
	k.silindir(0.15, 0.5, Vector3(0.05, 0.25, -4.55), malz("6f7a5a", {"parlak": 0.6}), k, Vector3.ZERO, 0.17, 14)
	for i in 4:
		k.hortum([Vector3(0.05 + 0.04 * cos(i * 1.6), 0.3, -4.55 + 0.04 * sin(i * 1.6)), Vector3(0.05 + 0.12 * cos(i * 1.6), 0.86, -4.55 + 0.12 * sin(i * 1.6))], 0.024, malz(["26282e", "4a2a2a", "2f3b46", "3a3a2a"][i], {"kir": 0.2}))
	_soba(k, demir)
	_vezne(k, lambri, sari, demir)
	_cay_ocagi(k, lambri, sari)
	_masalar(k, gece)
	# aydınlatma: tavanda üç sarı küre
	for p: Array in [[-4.4, -2.4], [0.4, -2.6], [4.6, -2.7], [-1.6, 1.1]]:
		var y := 2.30
		k.hortum([Vector3(p[0], 2.8, p[1]), Vector3(p[0], y + 0.1, p[1])], 0.008, demir)
		k.silindir(0.21, 0.13, Vector3(p[0], y + 0.05, p[1]), malz("7a3b2e", {"parlak": 0.6}), k, Vector3.ZERO, 0.05, 18)
		k.kure(0.06, Vector3(p[0], y - 0.02, p[1]), k.isikli("ffd08a", 1.9))
		k.isik(Vector3(p[0], y - 0.18, p[1]), "ffbd78", 1.4 if gece else 2.3, 4.6)
		k.huzme(Vector3(p[0], y - 0.02, p[1]), Vector3(p[0], 0.5, p[1]), 0.12, 1.05, "ffbd78", 0.05)
	# sigara ve çay dumanı
	for p: Array in [[-4.4, -2.6], [1.0, -1.2]]:
		k.buhar(Vector3(p[0], 1.9, p[1]), Vector3(0.05, 0.05, 0.02), 1.5, 5, Color(0.80, 0.72, 0.60, 0.05), 7.0)
	# yaz manzaraları: hepsinin köşesinde haciz numarası
	for p: Array in [[-6.0, 0.62, 0.46, 0], [-5.1, 0.46, 0.60, 1], [-2.4, 0.74, 0.50, 2], [-0.9, 0.44, 0.40, 0]]:
		var g := k.grup(Vector3(p[0], 1.72, 2.93), Vector3(0, 180, [1, -3, 0][p[3]]))
		var w: float = p[1]
		var h: float = p[2]
		k.kutu(Vector3(w + 0.09, h + 0.09, 0.03), Vector3.ZERO, sari, false, g)
		k.kutu(Vector3(w, h, 0.034), Vector3.ZERO, malz("8fb4b8", {"kir": 0.3}), false, g)
		k.kutu(Vector3(w, h * [0.42, 0.34, 0.5][p[3]], 0.048), Vector3(0, -h * 0.5 * (1.0 - [0.42, 0.34, 0.5][p[3]]), 0), malz(["c9a24a", "7f8f4a", "4f7f8f"][p[3]], {"kir": 0.3}), false, g)
		k.silindir(0.055, 0.004, Vector3(w * 0.22, h * 0.24, 0.024), malz("e8b83c", {"kir": 0.0}), g, Vector3(90, 0, 0), -1, 16)
		k.kutu(Vector3(0.09, 0.045, 0.003), Vector3(-w * 0.5 + 0.06, -h * 0.5 + 0.04, 0.021), malz("d6ccb2", {"kir": 0.1}), false, g)
	k.etkilesim("p_yaz", "Yaz manzarası", Vector3(-2.4, 1.72, 2.90), Vector3(0.9, 0.7, 0.12), "Bak")
	Dekor.kagit_sac(k, Vector3(-5.9, 0, 0.6), Vector2(0.4, 0.3), 4)
	# ayaklı saat: kapağı açık, içi boş, çalışıyor
	var st := Vector3(-6.75, 0, 0.55)
	k.kutu(Vector3(0.36, 1.95, 0.46), st + Vector3(0, 0.98, 0), lambri, true)
	k.kutu(Vector3(0.40, 0.10, 0.52), st + Vector3(0, 1.98, 0), lambri)
	k.silindir(0.17, 0.02, st + Vector3(0.185, 1.66, 0), malz("d6ccb2", {"kir": 0.2}), k, Vector3(0, 0, 90), -1, 22)
	Dekor.ince(k, [st + Vector3(0.20, 1.66, 0), st + Vector3(0.20, 1.76, 0.06)], 0.005, malz("1f1712"))
	Dekor.ince(k, [st + Vector3(0.20, 1.66, 0), st + Vector3(0.20, 1.60, -0.05)], 0.007, malz("1f1712"))
	k.kutu(Vector3(0.02, 0.95, 0.26), st + Vector3(0.176, 0.92, 0), malz("0f0d0c"))

func _soba(k: Kat, demir: Material) -> void:
	var o := Vector3(0.3, 0, -0.9)
	k.kutu(Vector3(1.0, 0.03, 1.0), o + Vector3(0, 0.015, 0), malz("5a5450", {"parlak": 0.4, "kir": 0.6}))
	k.silindir(0.27, 0.85, o + Vector3(0, 0.60, 0), malz("5a2a22", {"kir": 0.5, "parlak": 0.5}), k, Vector3.ZERO, 0.25, 18)
	for y: float in [0.18, 1.03]:
		k.silindir(0.31, 0.05, o + Vector3(0, y, 0), demir, k, Vector3.ZERO, -1, 18)
	for i in 4:
		k.kutu(Vector3(0.05, 0.16, 0.05), o + Vector3(0.2 * cos(i * 1.57 + 0.78), 0.09, 0.2 * sin(i * 1.57 + 0.78)), demir)
	k.kutu(Vector3(0.30, 0.22, 0.03), o + Vector3(0, 0.46, -0.262), demir)
	for i in 4:
		k.kutu(Vector3(0.035, 0.15, 0.02), o + Vector3(-0.09 + i * 0.06, 0.46, -0.275), k.isikli("ff8a3a", 1.6))
	k.hortum([o + Vector3(0, 1.0, 0), o + Vector3(0, 2.35, 0), o + Vector3(0, 2.42, 0.4), o + Vector3(0, 2.42, 3.7)], 0.075, demir)
	k.kure(0.13, o + Vector3(0.05, 1.16, 0.02), malz("7a8a92", {"parlak": 0.9, "kir": 0.3}), k, 0.8) # güğüm
	k.buhar(o + Vector3(0.16, 1.26, 0.02), Vector3(0.06, 0.32, 0), 0.24, 12, Color(0.85, 0.80, 0.72, 0.12), 2.4)
	k.titret(k.isik(o + Vector3(0, 0.5, -0.65), "ff7a3a", 2.4, 3.8))
	k.engel(Vector3(0.62, 1.0, 0.62), o + Vector3(0, 0.5, 0))
	k.kutu(Vector3(0.36, 0.30, 0.28), o + Vector3(0.62, 0.15, 0.35), malz("4a3a2c", {"desen": 2, "olcu": Vector2(1, 0.08)}))

func _vezne(k: Kat, ah: Material, sari: Material, demir: Material) -> void:
	var x := 5.15
	k.kutu(Vector3(0.10, 1.05, 3.6), Vector3(x, 0.525, 1.15), ah, true)
	k.kutu(Vector3(0.46, 0.05, 3.7), Vector3(x, 1.07, 1.15), malz("5a3a26", {"desen": 2, "olcu": Vector2(2, 0.12), "parlak": 0.6, "kir": 0.3}))
	k.kutu(Vector3(1.9, 1.05, 0.10), Vector3(6.1, 0.525, -0.65), ah, true)
	k.kutu(Vector3(1.95, 0.05, 0.30), Vector3(6.1, 1.07, -0.65), ah)
	for i in 6:
		k.kutu(Vector3(0.02, 0.72, 0.46), Vector3(x - 0.055, 0.56, -0.35 + i * 0.60), malz("4a2f1f", {"desen": 2, "olcu": Vector2(0.15, 2), "parlak": 0.3}))
	# parmaklık: ortasında konuşma boşluğu
	for i in 23:
		var z := -0.62 + i * 0.16
		if absf(z - 0.98) < 0.40:
			continue
		k.kutu(Vector3(0.016, 1.10, 0.016), Vector3(x, 1.64, z), sari)
	for y: float in [1.12, 2.18]:
		for p: Array in ([[1.15, 3.6]] if y > 2.0 else [[-0.03, 1.2], [2.17, 1.56]]):
			k.kutu(Vector3(0.05, 0.05, p[1]), Vector3(x, y, p[0]), sari)
	for z: float in [0.56, 1.40]:
		k.kutu(Vector3(0.045, 1.10, 0.045), Vector3(x, 1.64, z), sari)
	k.kutu(Vector3(0.05, 0.05, 0.84), Vector3(x, 1.98, 0.98), sari)
	k.kutu(Vector3(0.05, 0.26, 1.15), Vector3(x - 0.01, 2.38, 0.98), ah)
	k.yazi("VEZNE", Vector3(x - 0.04, 2.38, 0.98), 0.20, "d9b45a", Vector3(0, -90, 0))
	# tezgâh üstü: zil, defter, bozuk soluk kavanozları
	k.silindir(0.045, 0.012, Vector3(5.0, 1.10, 0.62), ah, k, Vector3.ZERO, -1, 14)
	k.kure(0.036, Vector3(5.0, 1.108, 0.62), sari)
	k.kutu(Vector3(0.24, 0.03, 0.34), Vector3(5.20, 1.11, 1.22), malz("3f4a45", {"kir": 0.3}))
	k.kutu(Vector3(0.22, 0.012, 0.32), Vector3(5.20, 1.13, 1.22), malz("d6ccb2", {"kir": 0.1}))
	for i in 3:
		k.silindir(0.05, 0.15, Vector3(5.24, 1.17, 1.75 + i * 0.15), malz("8fa8a8", {"parlak": 1.0, "kir": 0.1, "isima": "10181a"}), k, Vector3.ZERO, -1, 14)
		k.silindir(0.052, 0.02, Vector3(5.24, 1.255, 1.75 + i * 0.15), malz("7a3b2e"), k, Vector3.ZERO, -1, 14)
	# anahtarlık
	k.kutu(Vector3(0.04, 1.15, 1.9), Vector3(6.98, 1.62, 1.1), ah)
	for sat in 3:
		for i in 4:
			var p := Vector3(6.95, 1.98 - sat * 0.36, 0.42 + i * 0.45)
			k.kutu(Vector3(0.03, 0.30, 0.38), p, malz("2a1c14", {"kir": 0.3}))
			k.kure(0.012, p + Vector3(-0.03, 0.09, 0), sari)
			if not (sat == 0 and i == 0) and (sat * 4 + i) % 5 != 3:
				k.kutu(Vector3(0.012, 0.09, 0.05), p + Vector3(-0.035, 0.02, 0), malz("7a3b2e", {"kir": 0.1}))
				k.kutu(Vector3(0.008, 0.08, 0.014), p + Vector3(-0.035, -0.06, 0), sari)
	k.spot(Vector3(5.7, 2.75, 0.2), Vector3(6.2, 1.1, 1.0), "ffd09a", 3.2, 3.6, 52)
	k.isik(Vector3(5.6, 2.1, 1.6), "ffbd78", 1.3, 2.8)
	k.kisi("mukerrem", Vector3(5.85, 0, 0.98), -90)
	k.konusulan("mukerrem", "p_mukerrem", Vector3(0.9, 1.9, 0.9))
	k.etkilesim("p_anahtar", "Anahtarlık", Vector3(6.92, 1.62, 2.0), Vector3(0.14, 1.1, 0.9), "Bak")

func _cay_ocagi(k: Kat, ah: Material, sari: Material) -> void:
	k.kutu(Vector3(2.9, 0.95, 0.10), Vector3(1.6, 0.475, 1.55), ah, true)
	k.kutu(Vector3(3.0, 0.05, 0.50), Vector3(1.6, 0.97, 1.68), malz("8a8478", {"parlak": 0.7, "kir": 0.4}))
	k.engel(Vector3(0.1, 1.0, 1.4), Vector3(0.12, 0.5, 2.25))
	k.engel(Vector3(0.1, 1.0, 1.4), Vector3(3.08, 0.5, 2.25))
	# semaver
	var o := Vector3(0.62, 0.995, 1.70)
	k.silindir(0.10, 0.05, o + Vector3(0, 0.025, 0), sari, k, Vector3.ZERO, 0.07, 18)
	k.silindir(0.09, 0.30, o + Vector3(0, 0.20, 0), sari, k, Vector3.ZERO, 0.14, 18)
	k.silindir(0.145, 0.03, o + Vector3(0, 0.36, 0), sari, k, Vector3.ZERO, -1, 18)
	k.silindir(0.05, 0.10, o + Vector3(0, 0.42, 0), sari, k, Vector3.ZERO, 0.06, 14)
	k.kure(0.075, o + Vector3(0, 0.53, 0), malz("c9c2b0", {"parlak": 0.8, "kir": 0.1}), k, 0.85)
	k.hortum([o + Vector3(0, 0.12, -0.10), o + Vector3(0, 0.10, -0.19)], 0.012, sari)
	k.buhar(o + Vector3(0, 0.62, 0), Vector3(0.02, 0.28, 0), 0.26, 14, Color(0.88, 0.84, 0.76, 0.14), 2.4)
	for i in 8:
		k.cay(Vector3(1.0 + (i % 4) * 0.13, 0.995, 1.60 + (i / 4) * 0.14), i > 4)
	# simit sırığı, yumurta sepeti, ekmek
	k.silindir(0.012, 0.52, Vector3(1.86, 1.25, 1.68), ah, k, Vector3.ZERO, -1, 8)
	k.silindir(0.08, 0.02, Vector3(1.86, 1.005, 1.68), ah, k, Vector3.ZERO, -1, 14)
	for i in 7:
		var t := TorusMesh.new()
		t.inner_radius = 0.026
		t.outer_radius = 0.068
		t.rings = 14
		t.ring_segments = 8
		k.ag(t, Vector3(1.86, 1.04 + i * 0.038, 1.68), malz("9a5a28", {"kir": 0.2}))
	k.silindir(0.11, 0.09, Vector3(2.24, 1.04, 1.68), malz("8a6a44", {"desen": 3, "ikinci": "6a4f34", "olcu": Vector2(0.03, 1)}), k, Vector3.ZERO, 0.15, 14)
	for i in 6:
		k.kure(0.034, Vector3(2.24 + 0.07 * cos(i * 1.05), 1.09, 1.68 + 0.07 * sin(i * 1.05)), malz("e2d2b4", {"kir": 0.0}), k, 1.25)
	k.kutu(Vector3(0.36, 0.03, 0.20), Vector3(2.75, 1.01, 1.68), ah)
	k.kure(0.10, Vector3(2.72, 1.06, 1.68), malz("9a6a3a", {"kir": 0.3}), k, 0.8).scale.x = 1.5
	# raf
	for y: float in [1.45, 1.95]:
		k.kutu(Vector3(2.6, 0.03, 0.20), Vector3(1.6, y, 2.84), ah)
		for i in 9:
			k.silindir(0.05, 0.14, Vector3(0.5 + i * 0.27, y + 0.085, 2.84), malz(["7a4a3a", "c9b98a", "4f5a4a", "6a7078"][(i + int(y * 10)) % 4], {"parlak": 0.4, "kir": 0.3}), k, Vector3.ZERO, 0.045, 12)
	k.kisi("halil", Vector3(1.55, 0, 2.30), 180)
	k.konusulan("halil", "p_halil", Vector3(0.9, 1.9, 0.8))

func _masalar(k: Kat, gece: bool) -> void:
	# pencere önü: kendini okuyan adam
	k.masa(Vector3(-5.0, 0, -3.05), 0.44, "7a3b2e")
	k.sandalye(Vector3(-5.85, 0, -3.05), 90)
	k.sandalye(Vector3(-4.15, 0, -3.05), -90)
	k.oturan("muhsin", Vector3(-5.85, 0, -3.05), 90, "gazete")
	k.konusulan("muhsin", "p_muhsin", Vector3(0.8, 1.45, 0.8))
	k.cay(Vector3(-4.88, 0.745, -3.22))
	k.cay(Vector3(-4.80, 0.745, -2.85), true)
	Dekor.kagit_yigini(k, Vector3(-5.02, 0.745, -2.80), 4, 5, Vector2(0.17, 0.24))
	# kahvaltı masası: gidemeyen yolcu
	k.masa(Vector3(-2.2, 0, -3.15), 0.46, "4f5f55")
	k.sandalye(Vector3(-2.2, 0, -2.30), 180)
	k.sandalye(Vector3(-2.2, 0, -3.98), 0)
	k.oturan("yolcu", Vector3(-2.2, 0, -2.30), 180, "yemek")
	k.konusulan("yolcu", "p_yolcu", Vector3(0.8, 1.45, 0.8))
	k.kahvalti(Vector3(-2.12, 0.745, -2.93))
	k.cay(Vector3(-1.90, 0.745, -3.05))
	k.kahvalti(Vector3(-2.28, 0.745, -3.42))
	k.cay(Vector3(-2.50, 0.745, -3.28))
	k.buhar(Vector3(-2.50, 0.84, -3.28), Vector3(0, 0.12, 0), 0.10, 8, Color(0.9, 0.86, 0.78, 0.12), 2.2)
	for p: Array in [[-1.45, -2.2, 0.46, 0.34, "7a5636"], [-1.40, -2.0, 0.36, 0.26, "5a3a28"], [-1.55, -1.75, 0.52, 0.4, "3f4a45"]]:
		k.kutu(Vector3(0.17, p[3], p[2]), Vector3(p[0], p[3] * 0.5, p[1]), malz(p[4], {"kir": 0.4, "parlak": 0.2}))
		k.hortum([Vector3(p[0], p[3], p[1] - 0.07), Vector3(p[0], p[3] + 0.05, p[1]), Vector3(p[0], p[3], p[1] + 0.07)], 0.009, malz("2a1c14"))
	k.engel(Vector3(0.35, 0.6, 0.9), Vector3(-1.45, 0.3, -1.98))
	# sobanın çevresi: okuyanlar
	Dekor.hali(k, Vector3(0.2, 0, -1.1), Vector2(3.6, 2.4), 3, "5a2a26", "8a7a55", "2f3b46")
	k.koltuk(Vector3(-1.45, 0, -0.65), 78, "4a5a4a")
	k.koltuk(Vector3(2.0, 0, -1.15), -82, "6a3a34")
	k.koltuk(Vector3(-5.9, 0, -0.7), 60, "5a4a3a")
	k.masa(Vector3(-5.2, 0, 0.25), 0.27)
	k.cay(Vector3(-5.2, 0.745, 0.2), true)
	if not gece:
		k.oturan("isci_ampul", Vector3(-1.45, 0, -0.65), 78, "kitap", "okur")
		k.isik(Vector3(-1.1, 1.35, -0.55), "fff0c0", 0.9, 1.8)
		k.etkilesim("p_okur", "Kitap okuyan", Vector3(-1.4, 0.8, -0.65), Vector3(0.9, 1.5, 0.9), "Bak")
	k.oturan("maskeli_a", Vector3(2.0, 0, -1.15), -82, "gazete", "gazeteci")
	k.etkilesim("p_gazeteli", "Gazeteli", Vector3(1.95, 0.8, -1.15), Vector3(0.9, 1.5, 0.9), "Bak")
	# kitaplık: ciltlerin yarısı kutu
	k.kutu(Vector3(0.28, 2.0, 1.7), Vector3(-6.82, 1.0, -2.3), malz("3b2619", {"desen": 2, "olcu": Vector2(0.2, 2), "kir": 0.5}), true)
	var r := RandomNumberGenerator.new()
	r.seed = 31
	for i in 4:
		var z := -3.08
		while z < -1.55:
			var w := r.randf_range(0.025, 0.065)
			var h := r.randf_range(0.24, 0.36)
			if r.randf() > 0.15:
				k.kutu(Vector3(0.06, h, w), Vector3(-6.67, 0.16 + i * 0.46 + h * 0.5, z + w * 0.5), malz(["5b3a2c", "3f4a45", "6d6250", "2f3440", "7a3b2e", "8a7a55"][r.randi() % 6], {"kir": 0.2}))
			z += w + 0.004
	# sağ pencere: kahve içen iki memur
	k.masa(Vector3(4.7, 0, -3.25), 0.44, "7a3b2e")
	k.sandalye(Vector3(3.85, 0, -3.25), 90)
	k.sandalye(Vector3(5.55, 0, -3.25), -90)
	k.cay(Vector3(4.55, 0.745, -3.05), true)
	k.cay(Vector3(4.86, 0.745, -3.42), true)
	k.kahvalti(Vector3(4.95, 0.745, -3.12))
	if not gece:
		k.oturan("isci_kilit", Vector3(3.85, 0, -3.25), 90, "cay", "memur1")
		k.oturan("isci_saat", Vector3(5.55, 0, -3.25), -90, "yemek", "memur2")
		k.etkilesim("p_memurlar", "Kahve içen memurlar", Vector3(4.7, 1.0, -3.2), Vector3(2.3, 1.0, 0.9), "Dinle")

# ------------------------------------------------------------------ sokak
func _sokak(k: Kat) -> void:
	var s := Sokak.new(k, -0.14)
	s.position = SOKAK_KAY
	s.kur()
	k.duvar_yazisi(SOKAK_KAY + Vector3(-0.35, 1.58, Sokak.KARSI), Vector3.ZERO, 0.62, "e6dfcd")
	k.kis(Vector3(1.0, 4.0, -10.6), Vector3(11, 5.0, 5.4), 1500, 1500)
	k.kul_disarida(k.kul_yagdir(Vector3(1.0, 4.0, -10.0), Vector3(10, 4.0, 5.0), 160))
	var kr := malz("a9b2c4", {"kir": 0.2})
	# yürünen yer: kaldırım ve rayların bu yanı
	k.kutu(Vector3(60, 0.2, 4.4), Vector3(0, -0.10, -7.35), malz("666468", {"desen": 4, "ikinci": "605e62", "olcu": Vector2(0.8, 0.8), "kir": 0.7, "kar": 0.62}), true)
	k.engel(Vector3(22, 3, 0.2), Vector3(1.0, 1.5, -9.65))
	k.engel(Vector3(0.2, 3, 5), Vector3(-8.6, 1.5, -7.3))
	k.engel(Vector3(0.2, 3, 5), Vector3(11.4, 1.5, -7.3))
	for i in 12: # kaldırım kenarındaki zincir
		var x := -9.0 + i * 1.8
		k.silindir(0.05, 0.75, Vector3(x, 0.37, -9.42), malz("22242a", {"kir": 0.5}), k, Vector3.ZERO, 0.035, 10)
		k.kure(0.06, Vector3(x, 0.78, -9.42), kr, k, 0.6)
		Dekor.kablo(k, Vector3(x, 0.66, -9.42), Vector3(x + 1.8, 0.66, -9.42), 0.16, 0.012, "22242a", 6)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 22: # küreklenip duvar dibine atılmış kar
		var x := r.randf_range(-8.5, 11.0)
		if absf(x - 1.2) < 1.2:
			continue
		var on := i % 3 == 0
		k.kure(r.randf_range(0.35, 0.8), Vector3(x, 0, -9.25 if on else -5.34), kr, k, r.randf_range(0.25, 0.5)).scale = Vector3(1.5, 1, 1 if on else 0.3)
	_on_cephe(k, kr)
	_durak(k, kr)
	_kestaneci(k)

func _on_cephe(k: Kat, kr: Material) -> void:
	var tugla := malz("5a4a42", {"desen": 1, "olcu": Vector2(0.5, 0.24), "kir": 0.9, "siva": 0.35, "ikinci": "66544a"})
	var ah := malz("33241a", {"desen": 2, "olcu": Vector2(0.2, 2), "kir": 0.5})
	var ust := H * 4.0 + 0.7
	# zemin kat: salonun duvarı ve dışındaki kaplama; üst katlar tek kütle
	k.delikli_duvar(-9.9, 7.2, -5.08, 3.1, [[-5.0, 1.9, 0.75, 2.30], [-2.2, 1.9, 0.75, 2.30], [1.2, 1.2, 0.0, 2.25], [4.7, 2.2, 0.75, 2.30]], tugla, 0.08)
	k.kutu(Vector3(17.1, ust - 3.1, 0.3), Vector3(-1.35, (ust + 3.1) * 0.5, -5.0), tugla)
	k.kutu(Vector3(17.4, 0.16, 0.5), Vector3(-1.35, 3.12, -5.15), ah)
	k.kutu(Vector3(17.3, 0.10, 0.46), Vector3(-1.35, 3.24, -5.15), kr)
	k.kutu(Vector3(17.5, 0.30, 0.8), Vector3(-1.35, ust, -5.1), kr)
	var r := RandomNumberGenerator.new()
	r.seed = 8
	for kat in 3:
		for i in 7:
			var x := -8.2 + i * 2.25
			var g := k.grup(Vector3(x, H * (kat + 1) + 1.6, -5.15))
			k.kutu(Vector3(1.15, 1.6, 0.10), Vector3.ZERO, ah, false, g)
			var yanik := (kat == 2 and i in [1, 4]) or r.randf() < 0.2
			k.kutu(Vector3(0.96, 1.40, 0.13), Vector3.ZERO, k.isikli(["8a3a44", "7f9a5a", "d9964a"][kat] if yanik else "171a22", 0.9), false, g)
			k.kutu(Vector3(0.05, 1.4, 0.15), Vector3.ZERO, ah, false, g)
			k.kutu(Vector3(0.96, 0.05, 0.15), Vector3(0, 0.25, 0), ah, false, g)
			k.kutu(Vector3(1.3, 0.10, 0.30), Vector3(0, -0.84, -0.06), kr, false, g)
	# komşu binalar
	for p: Array in [[-16.4, 13.0, 11.6, "4c4a50"], [14.0, 13.4, 14.4, "57483f"]]:
		k.kutu(Vector3(p[1], p[2], 0.5), Vector3(p[0], p[2] * 0.5, -5.0), malz(p[3], {"desen": 1, "olcu": Vector2(0.5, 0.24), "kir": 0.8, "siva": 0.45}), true)
		k.kutu(Vector3(p[1] + 0.3, 0.3, 0.8), Vector3(p[0], p[2], -5.1), kr)
		for kat in 3:
			for i in 4:
				var o := Vector3(p[0] - 4.2 + i * 2.6, 2.2 + kat * 3.0, -5.27)
				k.kutu(Vector3(1.0, 1.4, 0.10), o, ah)
				k.kutu(Vector3(0.82, 1.22, 0.13), o, k.isikli("d9964a" if r.randf() < 0.15 else "171a22", 0.8))
				k.kutu(Vector3(1.15, 0.10, 0.28), o + Vector3(0, -0.76, -0.05), kr)
	# giriş: saçak, tabela, basamak feneri
	k.kutu(Vector3(2.3, 0.10, 1.1), Vector3(1.2, 2.62, -5.6), malz("5a2a24", {"kir": 0.5}), false, k, Vector3(-7, 0, 0))
	k.kutu(Vector3(2.4, 0.11, 1.15), Vector3(1.2, 2.71, -5.6), kr, false, k, Vector3(-7, 0, 0))
	for s: float in [-1.0, 1.0]:
		k.hortum([Vector3(1.2 + s * 1.0, 2.58, -6.0), Vector3(1.2 + s * 1.0, 3.4, -5.15)], 0.018, malz("22242a"))
		k.kutu(Vector3(0.12, 2.3, 0.16), Vector3(1.2 + s * 0.66, 1.15, -5.12), ah)
	k.kutu(Vector3(3.5, 0.50, 0.14), Vector3(1.2, 3.58, -5.24), malz("2a1c18", {"kir": 0.4}))
	k.yazi("NEFES PANSİYONU", Vector3(1.2, 3.58, -5.32), 0.36, "ffb466", Vector3(0, 180, 0)).shaded = false
	k.titret(k.isik(Vector3(1.2, 3.5, -6.2), "ffa04e", 2.4, 5.5))
	k.isik(Vector3(1.2, 2.3, -5.7), "ffc98a", 1.6, 3.4)
	# camlardan kaldırıma dökülen ışık
	for x: float in [-3.6, 4.7]:
		k.isik(Vector3(x, 1.4, -5.9), "ffb466", 1.7, 3.8)
	# buz sarkıtları
	for i in 34:
		var h := r.randf_range(0.10, 0.42)
		k.silindir(0.002, h, Vector3(-9.6 + i * 0.5, 3.04 - h * 0.5, -5.36), malz("9fb4d0", {"parlak": 1.0, "kir": 0.0}), k, Vector3.ZERO, 0.024, 6)
	k.engel(Vector3(3.0, 3, 0.3), Vector3(-8.5, 1.5, -5.0))
	_neon = k.spot(Vector3(2.9, 7.6, -13.5), Vector3(2.0, 0, -7.6), "ff5638", 3.4, 12.0, 34, false)

func _durak(k: Kat, kr: Material) -> void:
	var d := malz("22242a", {"kir": 0.5, "parlak": 0.4})
	var o := Vector3(8.6, 0, -8.5)
	for x: float in [-1.0, 1.0]:
		k.silindir(0.045, 2.4, o + Vector3(x, 1.2, 0.35), d, k, Vector3.ZERO, -1, 10)
	k.kutu(Vector3(2.5, 0.07, 1.2), o + Vector3(0, 2.42, 0.05), d, false, k, Vector3(5, 0, 0))
	k.kutu(Vector3(2.55, 0.14, 1.2), o + Vector3(0, 2.51, 0.05), kr, false, k, Vector3(5, 0, 0))
	k.kutu(Vector3(1.7, 0.05, 0.36), o + Vector3(0, 0.46, 0.2), malz("4a3222", {"desen": 2, "olcu": Vector2(1, 0.1)}))
	for x: float in [-0.7, 0.7]:
		k.kutu(Vector3(0.05, 0.45, 0.32), o + Vector3(x, 0.22, 0.2), d)
	k.engel(Vector3(1.8, 0.5, 0.4), o + Vector3(0, 0.25, 0.2))
	k.silindir(0.04, 2.9, o + Vector3(-1.75, 1.45, -0.3), d, k, Vector3.ZERO, -1, 10)
	k.silindir(0.26, 0.05, o + Vector3(-1.75, 2.75, -0.3), malz("7a2f24", {"kir": 0.4}), k, Vector3(90, 0, 0), -1, 24)
	k.kutu(Vector3(0.40, 0.55, 0.05), o + Vector3(-1.75, 1.55, -0.3), malz("cfc5aa", {"kir": 0.5}))
	for i in 7: # sefer çizelgesi: bütün satırlar üstü çizik
		k.kutu(Vector3(0.30, 0.012, 0.055), o + Vector3(-1.75, 1.76 - i * 0.065, -0.3), malz("3a3230", {"kir": 0.0}))
	k.isik(o + Vector3(0, 2.1, -0.1), "a8c4ff", 1.8, 3.6)
	k.kutu(Vector3(0.9, 0.03, 0.05), o + Vector3(0, 2.32, 0.05), k.isikli("cfe0ff", 1.5))
	k.etkilesim("p_durak", "Tramvay durağı", o + Vector3(-1.75, 1.6, -0.3), Vector3(0.6, 1.3, 0.3), "Bak")
	k.etkilesim("p_durak2", "Tramvay durağı", o + Vector3(0, 0.9, 0.2), Vector3(1.8, 1.0, 0.4), "Bekle")

func _kestaneci(k: Kat) -> void:
	var o := Vector3(-3.4, 0, -7.1)
	var d := malz("2b2c32", {"kir": 0.5, "parlak": 0.4})
	k.kutu(Vector3(1.2, 0.5, 0.65), o + Vector3(0, 0.62, 0), malz("7a3328", {"kir": 0.6, "parlak": 0.3}))
	for x: float in [-0.42, 0.42]:
		k.silindir(0.24, 0.05, o + Vector3(x, 0.24, -0.36), d, k, Vector3(90, 0, 0), -1, 18)
		k.kutu(Vector3(0.05, 0.4, 0.05), o + Vector3(x, 0.2, 0.28), d)
	k.silindir(0.36, 0.05, o + Vector3(-0.12, 0.90, 0), d, k, Vector3.ZERO, 0.38, 20)
	k.silindir(0.30, 0.02, o + Vector3(-0.12, 0.925, 0), k.isikli("ff7a30", 1.3), k, Vector3.ZERO, -1, 18)
	for i in 16:
		var a := i * 2.4
		k.kure(0.034, o + Vector3(-0.12 + cos(a) * 0.055 * sqrt(i), 0.95, sin(a) * 0.055 * sqrt(i)), malz("4a2416", {"kir": 0.0, "parlak": 0.5}), k, 0.7)
	for i in 3:
		k.silindir(0.045, 0.16, o + Vector3(0.44, 0.95, -0.18 + i * 0.16), malz("cfc5aa", {"kir": 0.3}), k, Vector3.ZERO, 0.06, 10)
	k.engel(Vector3(1.2, 1.0, 0.7), o + Vector3(0, 0.5, 0))
	k.titret(k.isik(o + Vector3(-0.1, 1.25, 0), "ff8a3e", 2.6, 4.2))
	k.buhar(o + Vector3(-0.1, 1.0, 0), Vector3(0.08, 0.5, 0), 0.4, 14, Color(0.80, 0.78, 0.80, 0.14), 2.8)
	var h := k.kisi("hidir", o + Vector3(0, 0, 0.72), 180)
	k.buhar(o + Vector3(-0.03, 2.55, 0.75), Vector3(0.10, 0.45, 0), 0.35, 12, Color(0.55, 0.55, 0.60, 0.22), 3.0)
	h.bas_ek = Vector3(2, 0, 0)
	k.konusulan("hidir", "p_hidir", Vector3(0.9, 2.0, 0.8))

func _kapi_kur() -> void:
	kapi.position = Vector3(0.62, 0, -4.95)
	add_child(kapi)
	kapi.set_meta("oynar", true)
	var ah := malz("4a2a20", {"desen": 2, "olcu": Vector2(0.25, 3), "kir": 0.5, "parlak": 0.2})
	for p: Array in [[Vector3(1.16, 0.95, 0.06), Vector3(0.58, 0.475, 0)], [Vector3(1.16, 0.16, 0.06), Vector3(0.58, 2.15, 0)], [Vector3(0.14, 2.22, 0.06), Vector3(0.07, 1.11, 0)], [Vector3(0.14, 2.22, 0.06), Vector3(1.09, 1.11, 0)], [Vector3(0.05, 1.2, 0.05), Vector3(0.58, 1.5, 0)]]:
		kutu(p[0], p[1], ah, false, kapi)
	kure(0.035, Vector3(1.08, 1.02, 0.06), malz("a88a50", {"parlak": 1.0}), kapi)
	kure(0.035, Vector3(1.08, 1.02, -0.06), malz("a88a50", {"parlak": 1.0}), kapi)
