class_name Buro
extends Mekan

const PX := -0.9      # pencerenin ortası
var kapi := Node3D.new()
var masa_lambasi: SpotLight3D
var _telefon: AudioStreamPlayer3D
var _vantilator: Node3D
var _neon: SpotLight3D
var isimlik: Node3D
var _plak: Node3D

func kur() -> void:
	ortam.ambient_light_color = Color("6c7088")
	ortam.ambient_light_energy = 0.75
	ortam.fog_depth_begin = 6.0
	var zemin := malz("4d3828", {"desen": 2, "olcu": Vector2(1.7, 0.16), "kir": 0.6, "parlak": 0.25})
	var duvar := malz("43483f", {"desen": 3, "ikinci": "3b4038", "olcu": Vector2(0.34, 1), "kir": 0.8})
	var tavan := malz("34332f", {"kir": 0.9})
	var ahsap := malz("3f2c20", {"desen": 2, "olcu": Vector2(1.4, 0.2), "kir": 0.4})
	var demir := malz("2b2c32", {"kir": 0.5, "parlak": 0.4})
	kutu(Vector3(6.8, 0.2, 5.8), Vector3(0, -0.1, 0), zemin, true)
	kutu(Vector3(6.8, 0.2, 5.8), Vector3(0, 3.1, 0), tavan)
	kutu(Vector3(0.2, 3, 5.8), Vector3(-3.3, 1.5, 0), duvar, true).layers = 2
	kutu(Vector3(0.2, 3, 5.8), Vector3(3.3, 1.5, 0), duvar, true)
	# kuzey: pencereli duvar
	var sol := PX - 0.8 + 3.2
	kutu(Vector3(sol, 3, 0.2), Vector3(-3.2 + sol * 0.5, 1.5, -2.8), duvar, true)
	kutu(Vector3(3.2 - PX - 0.8, 3, 0.2), Vector3((PX + 0.8 + 3.2) * 0.5, 1.5, -2.8), duvar, true)
	kutu(Vector3(1.6, 0.85, 0.2), Vector3(PX, 0.425, -2.8), duvar, true)
	kutu(Vector3(1.6, 0.65, 0.2), Vector3(PX, 2.675, -2.8), duvar)
	engel(Vector3(1.6, 3, 0.2), Vector3(PX, 1.5, -2.8))
	for x: float in [-0.82, 0.0, 0.82]:
		kutu(Vector3(0.06, 1.5, 0.12), Vector3(PX + x, 1.6, -2.76), ahsap)
	for y: float in [0.86, 1.72, 2.34]:
		kutu(Vector3(1.72, 0.06, 0.13), Vector3(PX, y, -2.76), ahsap)
	kutu(Vector3(1.9, 0.05, 0.3), Vector3(PX, 0.84, -2.62), ahsap)
	# güney: kapı
	for s: float in [-1.0, 1.0]:
		var g := 2.75 if s < 0 else 1.55
		kutu(Vector3(g, 3, 0.2), Vector3((-3.2 + g * 0.5) if s < 0 else (3.2 - g * 0.5), 1.5, 2.8), duvar, true)
	kutu(Vector3(2.1, 0.8, 0.2), Vector3(0.6, 2.6, 2.8), duvar)
	kutu(Vector3(0.6, 2.2, 0.2), Vector3(-0.15, 1.1, 2.8), duvar, true)
	kutu(Vector3(0.5, 2.2, 0.2), Vector3(1.4, 1.1, 2.8), duvar, true)
	kapi.position = Vector3(0.15, 0, 2.78)
	add_child(kapi)
	kutu(Vector3(1.0, 2.2, 0.07), Vector3(0.5, 1.1, 0), malz("4a3a2c", {"desen": 2, "olcu": Vector2(0.25, 3), "kir": 0.5}), true, kapi)
	kutu(Vector3(0.62, 0.7, 0.08), Vector3(0.5, 1.62, 0), malz("6e7a72", {"kir": 0.5, "isima": "0c0f0e"}), false, kapi)
	# buzlu camın çıtaları
	kutu(Vector3(0.62, 0.03, 0.10), Vector3(0.5, 1.62, 0), ahsap, false, kapi)
	kutu(Vector3(0.03, 0.7, 0.10), Vector3(0.5, 1.62, 0), ahsap, false, kapi)
	kure(0.035, Vector3(0.92, 1.05, -0.07), malz("a88a50", {"parlak": 1.0}), kapi)
	kutu(Vector3(3, 2.6, 0.1), Vector3(0.6, 1.3, 4.6), malz("2a2b30"))
	kutu(Vector3(3, 0.1, 2), Vector3(0.6, -0.05, 3.8), malz("2c2a2a"), true)
	engel(Vector3(3, 3, 0.2), Vector3(0.6, 1.5, 3.1))
	isik(Vector3(0.6, 2.3, 3.7), "c4b49a", 2.2, 3.4)
	isik(Vector3(0.4, 2.7, 1.5), "b99a78", 0.9, 4.5)
	_masa(ahsap, demir)
	_duvarlar(ahsap, demir)
	_disari()
	_ayrinti(ahsap, demir)
	if oynanir:
		_etkilesimler()

func _masa(ahsap: Material, demir: Material) -> void:
	kutu(Vector3(1.7, 0.06, 0.8), Vector3(-0.9, 0.76, -1.45), ahsap, true)
	for x: float in [-0.75, 0.75]:
		kutu(Vector3(0.08, 0.74, 0.7), Vector3(-0.9 + x, 0.37, -1.45), ahsap, true)
	engel(Vector3(1.7, 0.76, 0.8), Vector3(-0.9, 0.38, -1.45))
	# lamba
	silindir(0.09, 0.03, Vector3(-1.55, 0.80, -1.62), demir)
	hortum([Vector3(-1.55, 0.8, -1.62), Vector3(-1.6, 1.08, -1.66), Vector3(-1.4, 1.26, -1.55)], 0.012, demir)
	silindir(0.13, 0.13, Vector3(-1.36, 1.24, -1.52), malz("7a2f22", {"parlak": 0.7}), self, Vector3(0, 0, 18), 0.05)
	kure(0.045, Vector3(-1.34, 1.18, -1.52), isikli("ffd08a", 2.2))
	masa_lambasi = spot(Vector3(-1.34, 1.2, -1.5), Vector3(-0.9, 0.7, -1.2), "ffb46a", 2.3, 5.5, 62)
	isik(Vector3(-1.2, 1.35, -1.2), "ffa860", 1.0, 4.8)
	# iki kâse çorba, yarım kitap
	for x: float in [-0.95, -0.45]:
		silindir(0.055, 0.06, Vector3(x, 0.82, -1.35), malz("b7ad9a", {"parlak": 0.6, "kir": 0.1}), self, Vector3.ZERO, 0.095)
		silindir(0.082, 0.006, Vector3(x, 0.845, -1.35), malz("a5602c", {"kir": 0.0}))
		hortum([Vector3(x + 0.06, 0.85, -1.33), Vector3(x + 0.15, 0.89, -1.27)], 0.007, demir)
	var kitap := Node3D.new()
	kitap.position = Vector3(-1.22, 0.80, -1.2)
	kitap.rotation_degrees.y = 14
	add_child(kitap)
	kitap.set_meta("sabit", true)
	for s: float in [-1.0, 1.0]:
		kutu(Vector3(0.15, 0.022, 0.21), Vector3(s * 0.076, 0.012, 0), malz("cfc4a8", {"kir": 0.1}), false, kitap, Vector3(0, 0, s * 5))
	kutu(Vector3(0.32, 0.008, 0.225), Vector3(0, -0.002, 0), malz("5b2a26"), false, kitap)
	_isimlik()
	# telefon
	kutu(Vector3(0.2, 0.09, 0.17), Vector3(-0.22, 0.835, -1.6), malz("1f1f24", {"parlak": 0.8}))
	silindir(0.05, 0.02, Vector3(-0.22, 0.885, -1.56), malz("b9b09a"), self, Vector3(20, 0, 0))
	hortum([Vector3(-0.34, 0.93, -1.64), Vector3(-0.10, 0.93, -1.64)], 0.022, malz("1f1f24", {"parlak": 0.8}))
	# üç ayaklı sandalye
	var c := Node3D.new()
	c.position = Vector3(0.5, 0, -1.0)
	c.rotation_degrees.y = -35
	add_child(c)
	c.set_meta("sabit", true)
	kutu(Vector3(0.44, 0.05, 0.44), Vector3(0, 0.46, 0), ahsap, true, c)
	kutu(Vector3(0.44, 0.5, 0.04), Vector3(0, 0.75, 0.2), ahsap, false, c)
	for p: Vector2 in [Vector2(-0.18, -0.18), Vector2(0.18, 0.18), Vector2(-0.18, 0.18)]:
		kutu(Vector3(0.045, 0.45, 0.045), Vector3(p.x, 0.225, p.y), ahsap, false, c)
	tebesir([Vector3(0.18, 0.44, -0.18), Vector3(0.18, 0.0, -0.18)], c)
	kutu(Vector3(0.12, 0.08, 0.004), Vector3(0.18, 0.40, -0.225), malz("c9b98a"), false, c)
	yazi("HACİZLİ\n1 AYAK", Vector3(0.18, 0.40, -0.229), 0.026, "7a1f18", Vector3(0, 180, 0), false, c)

## Masadaki isimlik: müşterinin geldiği tarafa bakar.
func _isimlik() -> void:
	var g := grup(Vector3(-0.42, 0.79, -1.115), Vector3(0, -4, 0))
	g.remove_meta("sabit")
	isimlik = g
	var koyu := malz("2e1f17", {"parlak": 0.7, "kir": 0.2})
	kutu(Vector3(0.46, 0.022, 0.075), Vector3(0, 0.011, 0), koyu, false, g)
	kutu(Vector3(0.45, 0.095, 0.022), Vector3(0, 0.060, -0.004), koyu, false, g, Vector3(-16, 0, 0))
	kutu(Vector3(0.42, 0.074, 0.024), Vector3(0, 0.060, -0.003), malz("b08d46", {"parlak": 0.9, "kir": 0.25}), false, g, Vector3(-16, 0, 0))
	var y := Basis(Vector3.RIGHT, deg_to_rad(-16)) * Vector3(0, 0, 0.0135)
	yazi(KarakterDeposu.isle("{AD} ARAL"), Vector3(0, 0.071, -0.003) + y, 0.043, "1f1712", Vector3(-16, 0, 0), false, g)
	yazi("DEDEKTİF", Vector3(0, 0.036, 0.007) + y, 0.021, "3b2a1c", Vector3(-16, 0, 0), false, g)

func _duvarlar(ahsap: Material, demir: Material) -> void:
	# kitaplık (batı)
	var r := RandomNumberGenerator.new()
	r.seed = 4
	kutu(Vector3(0.03, 2.4, 1.7), Vector3(-3.17, 1.2, 1.55), ahsap)
	for z: float in [0.7, 2.4]:
		kutu(Vector3(0.32, 2.4, 0.05), Vector3(-3.02, 1.2, z), ahsap, true)
	for i in 6:
		kutu(Vector3(0.32, 0.04, 1.7), Vector3(-3.02, 0.1 + i * 0.46, 1.55), ahsap)
		var z := 0.75
		while z < 2.3 and i < 5:
			var w := r.randf_range(0.025, 0.07)
			var h := r.randf_range(0.24, 0.38)
			if r.randf() > 0.1:
				kutu(Vector3(0.2, h, w), Vector3(-2.99, 0.12 + i * 0.46 + h * 0.5, z + w * 0.5), malz(["5b3a2c", "3f4a45", "6d6250", "2f3440", "7a3b2e", "8a7a55"][r.randi() % 6], {"kir": 0.2}), false, self, Vector3(r.randf_range(-3, 3), 0, 0))
			z += w + 0.004
	engel(Vector3(0.36, 2.4, 1.8), Vector3(-3.02, 1.2, 1.55))
	# ayna (batı)
	kutu(Vector3(0.05, 1.0, 0.72), Vector3(-3.19, 1.6, -0.55), ahsap).layers = 2
	var a := Ayna.new(Vector2(0.62, 0.9))
	a.position = Vector3(-3.155, 1.6, -0.55)
	a.rotation_degrees.y = 90
	add_child(a)
	# harita (doğu)
	kutu(Vector3(0.04, 1.35, 2.0), Vector3(3.18, 1.65, -0.9), ahsap)
	kutu(Vector3(0.02, 1.25, 1.9), Vector3(3.155, 1.65, -0.9), malz("a89a7a", {"kir": 0.6}))
	var h := Node3D.new()
	h.position = Vector3(3.14, 1.65, -0.9)
	h.rotation_degrees.y = -90
	add_child(h)
	h.set_meta("sabit", true)
	var yay := []
	for i in 17:
		var t := PI * i / 16.0
		yay.append(Vector3(cos(t) * 0.82, -0.42 + sin(t) * 0.86, 0))
	hortum(yay, 0.006, malz("3b2f28"), h)
	for i in 5:
		var y := 0.26 - i * 0.17
		var g := sqrt(maxf(0.05, 0.67 - pow(y + 0.45, 2) * 0.9))
		kutu(Vector3(g * 2.0, 0.008, 0.006), Vector3(0, y, 0), malz("3b2f28"), false, h)
		yazi(HaritaCizim.KATLAR[i], Vector3(-g + 0.02, y + 0.045, 0.004), 0.045, "3b2f28", Vector3.ZERO, false, h).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	for p: Vector2 in [Vector2(-0.2, -0.02), Vector2(0.35, -0.05), Vector2(0.1, -0.2), Vector2(0.3, 0.13)]:
		kure(0.014, Vector3(p.x, p.y, 0.01), malz("c23a26", {"parlak": 1.0}), h)
	hortum([Vector3(-0.2, -0.02, 0.012), Vector3(0.35, -0.05, 0.012), Vector3(0.1, -0.2, 0.012), Vector3(0.3, 0.13, 0.012)], 0.002, malz("c23a26"), h)
	spot(Vector3(2.0, 2.8, -0.9), Vector3(3.2, 1.6, -0.9), "ffd2a0", 2.4, 3.5, 40, false)
	# çocuk resmi (kuzey duvarı, pencerenin sağı)
	var d := Node3D.new()
	d.position = Vector3(0.75, 1.62, -2.69)
	d.rotation_degrees.z = -3
	add_child(d)
	d.set_meta("sabit", true)
	kutu(Vector3(0.44, 0.34, 0.006), Vector3.ZERO, malz("d6ccb2", {"kir": 0.15}), false, d)
	var renk := {"9a5a3a": [Vector3(-0.17, -0.12, 0), Vector3(-0.17, 0.0, 0), Vector3(-0.1, 0.07, 0), Vector3(-0.03, 0.0, 0), Vector3(-0.03, -0.12, 0), Vector3(-0.17, -0.12, 0)], "4b6a4a": [Vector3(-0.2, -0.125, 0), Vector3(0.2, -0.125, 0)]}
	for k: String in renk:
		hortum(renk[k].map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, 0.004)), 0.004, malz(k), d)
	for i in 3:
		var x := 0.04 + i * 0.06
		var b := 0.10 if i < 2 else 0.06
		hortum([Vector3(x, -0.12, 0.004), Vector3(x, -0.12 + b, 0.004)], 0.004, malz(["2d2f3a", "7a2f3a", "c8452f"][i]), d)
		silindir(0.017, 0.004, Vector3(x, -0.12 + b + 0.02, 0.004), malz("c79a7a"), d, Vector3(90, 0, 0))
	silindir(0.035, 0.004, Vector3(0.13, 0.1, 0.004), malz("e0a92e", {"kir": 0.0}), d, Vector3(90, 0, 0))
	kutu(Vector3(0.03, 0.02, 0.004), Vector3(0.17, 0.05, 0.004), malz("55565e"), false, d)
	# akvaryum (doğu, güney köşe)
	kutu(Vector3(0.5, 0.8, 0.9), Vector3(2.9, 0.4, 1.4), ahsap, true)
	kutu(Vector3(0.42, 0.14, 0.72), Vector3(2.9, 0.89, 1.4), malz("77767a", {"kir": 0.3}))
	var cam := StandardMaterial3D.new()
	cam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cam.albedo_color = Color(0.65, 0.8, 0.8, 0.16)
	cam.roughness = 0.1
	kutu(Vector3(0.46, 0.44, 0.78), Vector3(2.9, 1.04, 1.4), cam).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var balik := Node3D.new()
	balik.name = "Husnu"
	balik.position = Vector3(2.9, 1.08, 1.4)
	add_child(balik)
	var b1 := kure(0.06, Vector3.ZERO, malz("d0662c", {"parlak": 0.8, "kir": 0.0}), balik)
	b1.scale = Vector3(0.6, 1, 1.5)
	silindir(0.05, 0.012, Vector3(0, 0, 0.11), malz("d0662c", {"kir": 0.0}), balik, Vector3(90, 0, 90), 0.0, 3)
	for s: float in [-1.0, 1.0]:
		kure(0.014, Vector3(s * 0.03, 0.02, -0.055), malz("e8e2d2", {"kir": 0.0}), balik)
		kure(0.007, Vector3(s * 0.04, 0.02, -0.06), malz("101014", {"kir": 0.0}), balik)
	isik(Vector3(2.9, 1.5, 1.4), "8fc0c0", 0.6, 1.4)
	# nefes sayacı (güney)
	kutu(Vector3(0.3, 0.42, 0.12), Vector3(-0.75, 1.6, 2.65), demir)
	silindir(0.1, 0.02, Vector3(-0.75, 1.68, 2.585), malz("d8cdb2"), self, Vector3(90, 0, 0))
	yazi("0041300", Vector3(-0.75, 1.48, 2.585), 0.07, "e08a4a", Vector3(0, 180, 0))
	yazi("SOLUK", Vector3(-0.75, 1.68, 2.57), 0.04, "2b2622", Vector3(0, 180, 0))
	hortum([Vector3(-0.75, 1.8, 2.66), Vector3(-0.75, 2.95, 2.66)], 0.025, demir)
	hortum([Vector3(-3.1, 2.85, 2.6), Vector3(3.1, 2.85, 2.6)], 0.045, demir)

func _disari() -> void:
	ortam.background_color = Color("1a1e29")
	ortam.fog_light_color = Color("262b38")
	ortam.fog_depth_end = 70.0
	Sokak.new(self).kur()
	# lambanın altında, kaldırımdaki bir insanın boyunda
	duvar_yazisi(Vector3(-0.35, Sokak.BURO_Y + 1.72, Sokak.KARSI), Vector3.ZERO, 0.62, "e6dfcd")
	kis(Vector3(PX, 0.0, -9.6), Vector3(8, 6.0, 6.6), 900, 900)
	kul_disarida(kul_yagdir(Vector3(PX, 0.0, -9.5), Vector3(8, 5.0, 6.0), 160))
	# denizlikte biriken kar
	for x: float in [-0.42, 0.40]:
		kure(0.40, Vector3(PX + x, 0.80, -2.93), malz("a9b2c4", {"kir": 0.1}), self, 0.15).scale.z = 0.3
	# neonun odaya vuran kesik kızıllığı
	_neon = spot(Vector3(0.7, 3.3, -5.6), Vector3(-0.35, 0.0, 0.4), "ff5638", 5.0, 9.5, 24)

func neon_yan(yan: float) -> void:
	_neon.light_energy = lerpf(0.25, 5.0, yan)

func _etkilesimler() -> void:
	etkilesim("b_kapi", "Kapı", Vector3(0.65, 1.1, 2.7), Vector3(1.0, 2.2, 0.25), "Aç", "!dava_alindi")
	etkilesim("b_kapi_yazi", "Kapı", Vector3(0.65, 1.1, 2.7), Vector3(1.0, 2.2, 0.25), "Çık", "dava_alindi")
	etkilesim("b_harita", "Şehir haritası", Vector3(3.15, 1.65, -0.9), Vector3(0.2, 1.3, 2.0), "Bak")
	etkilesim("b_dolap", "Dosya dolapları", Vector3(2.2, 0.75, -2.35), Vector3(1.15, 1.45, 0.6), "Aç")
	etkilesim("b_ipler", "Mantar pano", Vector3(-2.45, 1.75, -2.66), Vector3(1.05, 0.85, 0.12), "Bak")
	etkilesim("b_gramofon", "Gramofon", Vector3(-2.85, 1.0, -2.0), Vector3(0.5, 0.75, 0.5), "Bak")
	etkilesim("b_balik", "Hüsnü", Vector3(2.9, 1.05, 1.4), Vector3(0.55, 0.55, 0.85), "Bak")
	etkilesim("b_sandalye", "Sandalye", Vector3(0.5, 0.5, -1.0), Vector3(0.5, 1.0, 0.5))
	etkilesim("b_corba", "Çorba", Vector3(-0.7, 0.86, -1.35), Vector3(0.65, 0.16, 0.25), "Bak")
	etkilesim("b_kitap", "Kitap", Vector3(-1.22, 0.84, -1.2), Vector3(0.36, 0.12, 0.28), "Oku")
	etkilesim("b_isimlik", "İsimlik", Vector3(-0.42, 0.84, -1.09), Vector3(0.48, 0.12, 0.10), "Oku")
	etkilesim("b_telefon", "Telefon", Vector3(-0.22, 0.9, -1.6), Vector3(0.32, 0.2, 0.26), "Aç", "dava_alindi")
	etkilesim("b_resim", "Çocuk resmi", Vector3(0.75, 1.62, -2.66), Vector3(0.5, 0.42, 0.1), "Bak")
	etkilesim("b_ayna", "Ayna", Vector3(-3.15, 1.6, -0.55), Vector3(0.12, 1.0, 0.72), "Bak")
	etkilesim("b_sayac", "Nefes sayacı", Vector3(-0.75, 1.6, 2.62), Vector3(0.36, 0.5, 0.2))
	etkilesim("b_pencere", "Pencere", Vector3(PX, 1.6, -2.7), Vector3(1.6, 1.4, 0.15), "Bak").egil(Vector3(PX + 0.40, 1.50, -2.30), Vector3(-0.35, Sokak.BURO_Y + 1.9, Sokak.KARSI))

func basla() -> void:
	var koridordan: bool = Oyun.durum.get("koridordan", false)
	Oyun.durum.erase("koridordan")
	if koridordan:
		oyuncu_koy(Vector3(0.65, 0, 2.05), 0, "ahsap")
	else:
		oyuncu_koy(Vector3(0.6, 0, 0.2), 180, "ahsap")
	# iğne yerine konduysa Madam Virjin'in valsi döşemeden buraya kadar gelir
	Ses.muzik("pansiyon" if Oyun.kosul(["igne_yerinde", "!gece"]) else "buro", 2.5, true, -13.0 if Oyun.kosul(["igne_yerinde", "!gece"]) else -7.0)
	Ses.ortam({"ruzgar_dongu": -27.0, "saat_dongu": -30.0, "yagmur_ic_dongu": -17.0})
	if Oyun.kosul("dava_alindi"):
		_ece_koy()
		if Oyun.kosul("gece"):
			masa_lambasi.light_energy = 3.0
			etkilesim("b_gece", "Ece", kisiler["ece"].position + Vector3(0, 0.7, 0), Vector3(0.6, 1.4, 0.6), "Konuş").kisi = kisiler["ece"]
		else:
			konusulan("ece", "b_ece_son", Vector3(0.6, 1.4, 0.6))
	else:
		Ses.efekt_3b("kapi_vur", kapi, 4)
		giris("b_uyanis", "", 2.2)

func _ece_koy() -> void:
	kisi("ece", Vector3(2.35, 0, 0.35), -75)
	kisiler["ece"].bas_ek = Vector3(-4, 0, 6)

func _olay(ad: String) -> void:
	match ad:
		"ece_girer":
			Ses.efekt_3b("kapi_ac", kapi)
			var t := create_tween()
			t.tween_property(kapi, "rotation_degrees:y", 105.0, 1.1).set_trans(Tween.TRANS_SINE)
			var e := kisi("ece", Vector3(0.62, 0, 3.35), 180)
			t.parallel().tween_property(e, "position:z", 2.05, 1.6).set_delay(0.8)
			e.eylem = "yuru"
			t.tween_callback(func() -> void: e.eylem = "dur")
			oyuncu.bak(Vector3(0.62, 1.05, 2.1))
		"ninni_basla":
			Ses.muzik("", 1.5)
			Ses.efekt("mirilti", -8)
			var e: Kisi = kisiler["ece"]
			create_tween().tween_property(e, "rotation_degrees:y", 0.0, 1.4)
		"dava":
			Ses.muzik("buro", 3.0)
			var e: Kisi = kisiler["ece"]
			e.eylem = "yuru"
			var t := create_tween()
			t.tween_property(e, "rotation_degrees:y", 125.0, 0.5)
			t.tween_property(e, "position", Vector3(2.35, 0, 0.35), 2.0)
			t.tween_property(e, "rotation_degrees:y", -75.0, 0.5)
			t.tween_callback(func() -> void:
				e.eylem = "dur"
				konusulan("ece", "b_ece_son", Vector3(0.6, 1.4, 0.6)))
			t.parallel().tween_property(kapi, "rotation_degrees:y", 0.0, 0.9)
			t.tween_interval(6.0)
			t.tween_callback(func() -> void: _telefon = Ses.efekt_3b("telefon", self, -2, true, 20))
		"telefon_sus":
			pass
		"harita":
			Arayuz.harita()

func _ayrinti(ahsap: Material, demir: Material) -> void:
	Dekor.supurgelik(self, 6.4, 5.4, "33241a", 0.14, 0.92, Vector2(-0.02, 1.32))
	Dekor.tavan_citasi(self, 6.4, 5.4, 3.0, "2f2a24")
	# kapı pervazı ve paspas
	for x: float in [0.10, 1.20]:
		kutu(Vector3(0.10, 2.26, 0.05), Vector3(x, 1.13, 2.69), ahsap)
	kutu(Vector3(1.2, 0.10, 0.05), Vector3(0.65, 2.26, 2.69), ahsap)
	kutu(Vector3(0.8, 0.014, 0.45), Vector3(0.65, 0.007, 2.36), malz("4b4438", {"desen": 3, "ikinci": "3d372d", "olcu": Vector2(0.05, 1), "kir": 0.8}))
	Dekor.hali(self, Vector3(0.75, 0, 0.75), Vector2(2.5, 1.55), 7, "5a2a26", "8a7a55", "2f3b46")
	# dolaplar: çözülen boş, çözülmeyen taşıyor
	Dekor.dosya_dolabi(self, Vector3(1.90, 0, -2.38), 0, "55604f", "ÇÖZÜLDÜ")
	Dekor.dosya_dolabi(self, Vector3(2.50, 0, -2.38), 0, "4d5562", "ÇÖZÜLMEDİ", true)
	Dekor.kagit_yigini(self, Vector3(2.55, 1.46, -2.40), 9, 5)
	Dekor.kagit_yigini(self, Vector3(2.98, 0, -2.10), 16, 8)
	Dekor.kagit_yigini(self, Vector3(2.90, 0, -1.72), 9, 11)
	Dekor.kagit_sac(self, Vector3(2.3, 0, -1.75), Vector2(0.55, 0.35), 9)
	Dekor.sise(self, Vector3(1.78, 1.33, -2.42))
	Dekor.sise(self, Vector3(1.95, 1.33, -2.50), "5a3a24", 0.22)
	Dekor.radyator(self, Vector3(PX, 0, -2.60), Vector3.ZERO, 13, 0.55)
	Dekor.aski(self, Vector3(1.85, 0, 2.38), "4a4038")
	# masa üstü: daktilo, küllük, kâğıtlar
	var dk := grup(Vector3(-0.86, 0.79, -1.66), Vector3(0, 6, 0))
	var kara := malz("23262b", {"parlak": 0.9, "kir": 0.2})
	kutu(Vector3(0.30, 0.055, 0.28), Vector3(0, 0.03, 0), kara, false, dk)
	kutu(Vector3(0.28, 0.07, 0.11), Vector3(0, 0.085, -0.08), kara, false, dk)
	silindir(0.022, 0.36, Vector3(0, 0.135, -0.10), kara, dk, Vector3(0, 0, 90), -1, 12)
	kutu(Vector3(0.19, 0.15, 0.003), Vector3(0, 0.20, -0.115), malz("d6ccb2", {"kir": 0.1}), false, dk, Vector3(-14, 0, 0))
	for y in 3:
		for x in 8:
			kutu(Vector3(0.020, 0.012, 0.020), Vector3(-0.112 + x * 0.032, 0.066 + (2 - y) * 0.008, 0.035 + y * 0.034), malz("cfc5aa", {"kir": 0.1}), false, dk)
	Dekor.kagit_yigini(self, Vector3(-1.60, 0.79, -1.24), 5, 3, Vector2(0.19, 0.26))
	silindir(0.06, 0.02, Vector3(-0.15, 0.80, -1.39), malz("6d7a78", {"parlak": 0.8}), self, Vector3.ZERO, 0.07, 14)
	hortum([Vector3(-0.16, 0.815, -1.39), Vector3(-0.08, 0.825, -1.36)], 0.005, malz("d6ccb2"))
	buhar(Vector3(-0.08, 0.84, -1.36), Vector3(0.02, 0.17, 0), 0.13, 26, Color(0.72, 0.74, 0.80, 0.085), 4.0)
	for x: float in [-0.95, -0.45]:
		buhar(Vector3(x, 0.88, -1.35), Vector3(0, 0.11, 0), 0.15, 12, Color(0.85, 0.80, 0.72, 0.08), 2.6)
	# çöp sepeti ve ıskalar
	silindir(0.12, 0.30, Vector3(-1.98, 0.15, -1.25), malz("5a4a38", {"desen": 3, "ikinci": "463a2c", "olcu": Vector2(0.03, 1)}), self, Vector3.ZERO, 0.15, 16)
	for i in 9:
		Dekor.burusuk(self, Vector3(-1.98 + 0.30 * sin(i * 2.4) * (0.3 if i < 4 else 1.3), 0.27 if i < 4 else 0.0, -1.15 + 0.30 * cos(i * 2.4) * (0.2 if i < 4 else 1.2)))
	# mantar pano: hepsi birbirine bağlı, hiçbiri bir şeye bağlı değil
	var p := grup(Vector3(-2.45, 1.75, -2.68))
	kutu(Vector3(1.02, 0.80, 0.03), Vector3.ZERO, ahsap, false, p)
	kutu(Vector3(0.94, 0.72, 0.035), Vector3.ZERO, malz("8a6a48", {"kir": 0.5}), false, p)
	var c := [Vector2(-0.32, 0.22), Vector2(0.02, 0.24), Vector2(0.33, 0.16), Vector2(-0.24, -0.10), Vector2(0.10, -0.06), Vector2(0.34, -0.20), Vector2(-0.06, -0.26)]
	for i in c.size():
		var foto := i % 3 != 2
		kutu(Vector3(0.15, 0.17 if foto else 0.12, 0.004), Vector3(c[i].x, c[i].y, 0.02), malz("d6ccb2" if foto else "c9b98a", {"kir": 0.2}), false, p, Vector3(0, 0, (i * 37) % 15 - 7))
		if foto:
			kutu(Vector3(0.12, 0.11, 0.004), Vector3(c[i].x, c[i].y + 0.015, 0.022), malz("4a4b50", {"kir": 0.3}), false, p, Vector3(0, 0, (i * 37) % 15 - 7))
			silindir(0.026, 0.004, Vector3(c[i].x, c[i].y + 0.03, 0.025), malz("a9a493", {"kir": 0.0}), p, Vector3(90, 0, 0), -1, 12)
	var ip := []
	for i: int in [0, 4, 2, 1, 3, 6, 5, 4, 1, 0, 3]:
		ip.append(Vector3(c[i].x, c[i].y + 0.05, 0.036))
	Dekor.ince(self, ip, 0.0022, malz("c23a26", {"kir": 0.0}), p)
	# gramofon
	kutu(Vector3(0.46, 0.62, 0.46), Vector3(-2.88, 0.31, -2.02), ahsap)
	engel(Vector3(0.5, 0.9, 0.5), Vector3(-2.88, 0.45, -2.02))
	kutu(Vector3(0.38, 0.14, 0.38), Vector3(-2.88, 0.69, -2.02), malz("5a3a28", {"desen": 2, "olcu": Vector2(1, 0.12), "parlak": 0.4}))
	_plak = Node3D.new()
	_plak.position = Vector3(-2.88, 0.775, -2.02)
	add_child(_plak)
	silindir(0.15, 0.008, Vector3.ZERO, malz("17171b", {"parlak": 1.0, "kir": 0.0}), _plak, Vector3(1.5, 0, 0), -1, 24)
	silindir(0.05, 0.010, Vector3.ZERO, malz("a3452c", {"kir": 0.0}), _plak, Vector3(1.5, 0, 0), -1, 16)
	kutu(Vector3(0.03, 0.011, 0.02), Vector3(0.028, 0.001, 0), malz("d6ccb2", {"kir": 0.0}), false, _plak)
	var pirinc := malz("a07f3c", {"parlak": 1.0, "kir": 0.4})
	hortum([Vector3(-3.03, 0.76, -2.17), Vector3(-3.05, 0.95, -2.20), Vector3(-2.98, 1.04, -2.12)], 0.016, pirinc)
	var boynuz := grup(Vector3(-2.93, 1.07, -2.06), Vector3(58, 52, 0))
	for i in 4:
		var r := [0.02, 0.05, 0.10, 0.17, 0.25]
		silindir(r[i], 0.075, Vector3(0, i * 0.075, 0), pirinc, boynuz, Vector3.ZERO, r[i + 1], 12)
	silindir(0.225, 0.004, Vector3(0, 0.265, 0), malz("3a2a18", {"kir": 0.2}), boynuz, Vector3.ZERO, -1, 12)
	silindir(0.12, 0.005, Vector3(0, 0.267, 0), malz("15100c", {"kir": 0.0}), boynuz, Vector3.ZERO, -1, 12)
	# tavan pervanesi, kablolar, ağlar
	silindir(0.02, 0.28, Vector3(0.45, 2.86, 0.55), demir)
	_vantilator = Dekor.pervane(self, 0.78, 4, "3a2c22", 0.17)
	_vantilator.position = Vector3(0.45, 2.70, 0.55)
	_vantilator.rotation_degrees.x = 90
	Dekor.kablo(self, Vector3(-3.18, 2.7, 0.4), Vector3(-1.4, 2.98, -1.5), 0.10)
	Dekor.kablo(self, Vector3(-0.22, 0.84, -1.66), Vector3(0.05, 0.02, -2.64), 0.12, 0.004)
	Dekor.ag_orumcek(self, Vector3(3.19, 2.88, -2.69), -1, 1, 0.55)
	Dekor.ag_orumcek(self, Vector3(-3.19, 2.88, 2.69), 1, -1, 0.42)
	# takvim: bütün günleri çizik
	Dekor.afis(self, Vector3(1.55, 1.72, -2.685), Vector3(0, 0, 1), Vector2(0.34, 0.44), "cfc5aa", "7a2f24", "", 0.05)
	yazi("KÜL AYI", Vector3(1.55, 1.875, -2.678), 0.055, "7a2f24", Vector3(0, 0, 1))
	for i in 28:
		var q := Vector3(1.43 + (i % 7) * 0.040, 1.78 - (i / 7) * 0.055, -2.678)
		kutu(Vector3(0.028, 0.004, 0.002), q, malz("2b2622", {"kir": 0.0}), false, self, Vector3(0, 0, 40))
	# akvaryumda küçük bir masa takımı
	kutu(Vector3(0.09, 0.012, 0.09), Vector3(2.9, 1.00, 1.18), malz("8a5a3a"))
	kutu(Vector3(0.012, 0.05, 0.012), Vector3(2.9, 0.975, 1.18), malz("8a5a3a"))
	silindir(0.014, 0.012, Vector3(2.9, 1.012, 1.18), malz("d6ccb2"), self, Vector3.ZERO, 0.02, 10)
	for i in 4:
		Dekor.ince(self, [Vector3(2.76 + i * 0.03, 0.96, 1.68), Vector3(2.77 + i * 0.03 + 0.02 * sin(i), 1.08, 1.69), Vector3(2.76 + i * 0.03, 1.16 + 0.03 * (i % 2), 1.67)], 0.004, malz("4f6a45"))
	buhar(Vector3(2.98, 0.98, 1.62), Vector3(0, 0.10, 0), 0.022, 6, Color(0.8, 0.95, 0.95, 0.6), 2.2)
	huzme(Vector3(-1.34, 1.20, -1.5), Vector3(-0.98, 0.72, -1.26), 0.05, 0.62, "ffb46a", 0.10)

func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	if _vantilator:
		_vantilator.rotation.z += d * 1.5
		_plak.rotation.y -= d * 3.4
	var b := get_node_or_null("Husnu")
	if b:
		var z := Time.get_ticks_msec() * 0.001
		b.position = Vector3(2.9 + 0.06 * sin(z * 0.7), 1.09 + 0.03 * sin(z * 1.3), 1.4 + 0.2 * sin(z * 0.45))
		b.rotation.y = 0.0 if cos(z * 0.45) < 0 else PI
	if _telefon and is_instance_valid(_telefon) and (Arayuz.diyalogda or Arayuz.akiyor):
		_telefon.queue_free()
		_telefon = null
