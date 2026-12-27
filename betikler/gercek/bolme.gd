class_name DoluBolme
extends Node3D
## Yan olay 3: ortak banyonun dolu bölmesindeki kiracı. Kapısı örülünce "dolu" yazan tek yere girmiştir.
## Gazetedeki haberinin karelerini Deniz bulup kapının altından uzatır; yanan sonu Deniz'in cevabı belirler.
## Sözler veri/bolme.json (bl_...), kareler araclar/bolme_kagit.py, kayıt user://daire_bolme.json. Oyun hiçbir cevaba doğru ya da yanlış demez.

const ON := OrtakBanyo.BOLME            ## bölmenin önü (x)
const C := 7.275                        ## ortası (z)
const DURAK := Vector3(-8.78, 0, 7.30)  ## konuşurken durulan yer
const KARE := Vector2(0.125, 0.161)
const TUGLA_Z := DaireKoridor.Z1 + 0.05 ## örülü kapının ön yüzü
const DELIK := [0.33, 0.77, 1.20, 1.54] ## sökülen tuğlalar: x0, x1, y0, y1

static var sinama_yolu := ""            ## yalnız kendi sınaması yazar; öteki sınamalar kayıtsız başlar
var d: Daire
var k: DaireKoridor
var b: OrtakBanyo
var yol := "user://daire_bolme.json"
var gitti := false                      ## karar uygulandı
var acik := false                       ## boşalan bölmenin kapısı
var el: GercekEl
var egildi := false                     ## göz bedenden ayrıldı; Deniz'in gövdesi görüntüyü kapatmasın
var _birak := false
var _soruldu := false
var _t := 0.0
var _goruldu := false
var _yer := {}                          ## yerlerinde duran kareler
var _elde: MeshInstance3D               ## Deniz'in elinde okunan kâğıt
var _veris: MeshInstance3D              ## kapının altından geçen
var _kalem: Node3D
var _takunya: Node3D
var _ev := Node3D.new()                 ## bölmenin içi
var _oda := Node3D.new()                ## örülü kapının ardı
var _duvar := {}
var _not: MeshInstance3D
var _slip: MeshInstance3D
var _ip := {}
var _tw: Tween
var _mz := {}
var _sira := 0

func kur() -> void:
	k._ayri(self)
	k.add_child(k._ayri(_oda))
	if Oyun.test_modu:
		yol = sinama_yolu
	var ek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://veri/bolme.json"))
	for i: String in ek:
		Oyun.bolum["dugumler"][i] = ek[i]
	_temizle()
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(yol)) if yol != "" and FileAccess.file_exists(yol) else null
	if v is Dictionary:
		for x: String in v.get("bayrak", []):
			Oyun.bayrak[x] = true
		gitti = v.get("gitti", false) and son() != ""
	Oyun.olay.connect(_olay)
	_takunya = b._o["takunya"]
	_kareler()
	_el_kur()
	_ip_kur()
	_ev_kur()
	_oda_kur()

func _temizle() -> void:
	for x: String in Oyun.bayrak.keys():
		if x.begins_with("bl_") or x.begins_with("secildi_bl_"):
			Oyun.bayrak.erase(x)

func _exit_tree() -> void:
	_temizle()

func kaydet() -> void:
	if yol == "":
		return
	var f := FileAccess.open(yol, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"gitti": gitti, "bayrak": Oyun.bayrak.keys().filter(func(x: String) -> bool: return x.begins_with("bl_") or x.begins_with("secildi_bl_"))}, "\t"))

func son() -> String:
	for x: String in ["ben", "kalem", "kimse"]:
		if Oyun.kosul("bl_son_" + x):
			return x
	return ""

## Bölme boşaldı mı (kalem sonunda kiracı kalır).
func bos() -> bool:
	return gitti and son() != "kalem"

# ------------------------------------------------------------------ kurulum
func _kagit_mz(ad: String, isik := 0.0) -> StandardMaterial3D:
	if not _mz.has(ad):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://gorsel/bolme_%s.png" % ad)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.95
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if isik > 0.0: # eldeyken göz alışır, loş yerde de okunur
			m.emission_enabled = true
			m.emission_texture = m.albedo_texture
			m.emission_energy_multiplier = isik
		_mz[ad] = m
	return _mz[ad]

## Hafif bombeli kâğıt; yüzü +z.
func _sayfa(ad: String, yer: Vector3, don: Vector3, eb: Node3D = self, bombe := 0.006, o := 1.0) -> MeshInstance3D:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 7:
		for i in 7:
			var u := i / 6.0
			var v := j / 6.0
			s.set_uv(Vector2(u, v))
			s.add_vertex(Vector3((u - 0.5) * KARE.x * o, (0.5 - v) * KARE.y * o, bombe * (sin(u * PI) * 0.7 + 0.5 * v * v)))
	for j in 6:
		for i in 6:
			var a := j * 7 + i
			for q: int in [a, a + 1, a + 7, a + 1, a + 8, a + 7]:
				s.add_index(q)
	s.generate_normals()
	var n := d.koy(s.commit(), yer, _kagit_mz(ad), eb, don)
	n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return n

func _kareler() -> void:
	# ikincisi birinci bölmenin çivisinde, destenin en altında
	_yer[2] = _sayfa("2", Vector3(-10.765, 0.700, 6.679), Vector3(0, 180, 6))
	# üçüncüsü sandalyenin kısa ayağının altında, dörde katlı
	var y3 := d.grup(Vector3(-10.560, 0, 8.240), Vector3(0, 14, 0), self)
	var kt := d.madde("b5aa8c", 0.95)
	for i in 4:
		d.blok(Vector3(0.105, 0.0024, 0.074), Vector3(0.001 * i, 0.0014 + i * 0.0026, 0.0012 * (i % 2)), kt, false, y3, Vector3(0, i * 1.5, 0))
	_yer[3] = y3
	# dördüncüsü kazanın ağzına sokulmuş, yarısı yanık
	_yer[4] = _sayfa("4", Vector3(-4.345, 0.325, 9.875), Vector3(-14, -90, 9), self, 0.012)
	_elde = _sayfa("2", Vector3.ZERO, Vector3.ZERO, self, 0.004)
	_elde.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_elde.visible = false
	_veris = _sayfa("2", Vector3.ZERO, Vector3(-90, 90, 0))
	_veris.visible = false
	_kalem = d.grup(Vector3.ZERO, Vector3.ZERO, self)
	d.boru(0.0040, 0.13, Vector3.ZERO, d.madde("7a2c1e", 0.45), _kalem, Vector3(90, 0, 0))
	d.boru(0.0006, 0.016, Vector3(0, 0, 0.073), d.madde("a98a5c", 0.8), _kalem, Vector3(90, 0, 0), 0.0040)
	_kalem.visible = false
	_slip = _sayfa("son_kalem", Vector3(ON + 0.15, 0.004, C + 0.05), Vector3(-90, 97, 0), self, 0.004)
	_not = _sayfa("36", Vector3(0.56, 1.50, TUGLA_Z - 0.005), Vector3(0, 180, 2.5), _oda, 0.002, 1.35)

func _el_kur() -> void:
	el = GercekEl.new(true)
	add_child(el)
	GercekEl.hepsi.erase(el) # Deniz'in kolu bu ele uzanmasın
	el.kolluk.visible = false
	el.gomlek.visible = false
	var m := el._m.material_override as StandardMaterial3D # günlerdir ıslak
	m.albedo_color = m.albedo_color * Color(1.12, 1.27, 1.30)
	m.roughness = 0.16
	m.metallic_specular = 0.6
	el.rotation_degrees = Vector3(0, -90, 0)
	# çıplak ön kol: kapının ardına kadar uzanır
	var kb := el.global_transform.affine_inverse() * el._m.global_transform * el._m.get_aabb()
	var br := kb.end.z
	var ko := d.koy(b._tekne([[-0.030, 0.0, 0.0, 0, 2.0, 0.0], [-0.029, 0.0300, 0.0215, 0, 2.2, 0.0], [0.02, 0.0310, 0.0230, 0, 2.2, 0.0], [0.10, 0.034, 0.028, 0, 2.1, 0.0], [0.20, 0.043, 0.037, 0, 2.0, 0.0], [0.30, 0.045, 0.040, 0, 2.0, 0.0]], 28), Vector3(kb.get_center().x * 0.3, 0.0, br), d.madde("9e8462", 0.45), el, Vector3(90, 0, 0))
	ko.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

## Dış kapının kilidinden dolu bölmeye giden ip.
func _ip_kur() -> void:
	var m := d.madde("8a8068", 0.95)
	var cv := d.madde("4a4238", 0.6, 0.6)
	var gergin := d.grup(Vector3.ZERO, Vector3.ZERO, self)
	d.kivrim([Vector3(-6.525, 1.17, 5.650), Vector3(-6.53, 1.70, 5.640), Vector3(-6.53, 2.17, 5.650), Vector3(-6.62, 2.20, 5.72), Vector3(-7.20, 2.115, 6.27), Vector3(-7.72, 2.085, 6.76), Vector3(-8.00, 2.085, 6.90), Vector3(-8.90, 2.075, 7.08), Vector3(ON, 2.112, 7.18), Vector3(-10.0, 2.02, 7.20), Vector3(-10.45, 1.25, 7.22)], 0.0022, m, gergin)
	var gevsek := d.grup(Vector3.ZERO, Vector3.ZERO, self)
	d.kivrim([Vector3(-6.525, 1.17, 5.650), Vector3(-6.545, 1.70, 5.655), Vector3(-6.53, 2.17, 5.650), Vector3(-6.62, 2.20, 5.72), Vector3(-6.66, 1.90, 5.70), Vector3(-6.68, 1.32, 5.68), Vector3(-6.67, 1.10, 5.675)], 0.0022, m, gevsek)
	d.boru(0.004, 0.05, Vector3(-6.53, 2.185, 5.640), cv, self, Vector3(90, 0, 0))
	d.boru(0.005, 0.03, Vector3(-6.525, 1.17, 5.640), cv, self, Vector3(90, 0, 0))
	_ip = {"gergin": gergin, "gevsek": gevsek}

func _ev_kur() -> void:
	add_child(_ev)
	var x0: float = OrtakBanyo.W[0]
	var civi := d.madde("3a3630", 0.5, 0.8)
	# haber, yan paravanda yan yana
	var u3 := "3y" if Oyun.kosul("bl_yirtik") else "3"
	for q: Array in [["1", 0, 0, 1.2], ["2", 1, 0, -0.8], [u3, 0, 1, -1.6], ["4", 1, 1, 0.9]]:
		var n := _sayfa(q[0], Vector3(-10.36 + q[1] * 0.130, 1.44 - q[2] * 0.168, 6.7185 + 0.001 * q[2]), Vector3(0, 0, q[3]), _ev, 0.002)
		n.name = "Haber" + str(q[1] + q[2] * 2)
		d.koy(d._top(0.0024), n.position + Vector3(0, 0.0765, 0.002), civi, _ev)
	for x: String in ["ben", "kimse"]:
		var n := _sayfa("son_" + x, Vector3(-10.23, 1.168, 6.7165), Vector3(0, 0, -1.4), _ev, 0.0)
		n.name = "Son_" + x
	# arka duvarda raf: sabundan kapı, mum dibi, tarak
	var ah: Material = b._m["ham"]
	d.blok(Vector3(0.11, 0.018, 0.30), Vector3(x0 + 0.055, 1.12, 7.60), ah, false, _ev)
	for z: float in [7.50, 7.70]:
		d.blok(Vector3(0.085, 0.06, 0.012), Vector3(x0 + 0.043, 1.085, z), ah, false, _ev)
	var sb := d.madde("b9b292", 0.38)
	var kp := d.grup(Vector3(x0 + 0.060, 1.129, 7.60), Vector3(0, 90, 0), _ev)
	kp.name = "Sabun_ben"
	d.blok(Vector3(0.068, 0.006, 0.030), Vector3(0, 0.003, 0), sb, false, kp)
	d.blok(Vector3(0.050, 0.092, 0.012), Vector3(0, 0.050, 0), sb, false, kp)
	for q: Array in [[-0.028, 0.050, 0.007, 0.098], [0.028, 0.050, 0.007, 0.098]]:
		d.blok(Vector3(q[2], q[3], 0.018), Vector3(q[0], q[1] + 0.002, 0), sb, false, kp)
	d.blok(Vector3(0.066, 0.008, 0.019), Vector3(0, 0.102, 0), sb, false, kp)
	for y: float in [0.030, 0.071]:
		d.blok(Vector3(0.032, 0.028, 0.003), Vector3(0, y, 0.0068), sb, false, kp)
	d.koy(d._top(0.0030), Vector3(0.019, 0.050, 0.009), b._m["pirinc"], kp)
	var er := d.koy(b._tekne([[0.0, 0.050, 0.034, 0, 2.6, 0.0], [0.006, 0.047, 0.031, 0, 2.4, 0.1], [0.014, 0.034, 0.022, 0.003, 2.2, 0.1], [0.024, 0.018, 0.012, 0.004, 2.0, 0.1], [0.027, 0.0, 0.0, 0.004, 2.0, 0.1]], 28), Vector3(x0 + 0.060, 1.129, 7.60), sb, _ev, Vector3(0, 70, 0))
	er.name = "Sabun_kimse"
	d.koy(d.torna([[0.0, 0.0], [0.024, 0.0], [0.021, 0.006], [0.013, 0.010], [0.012, 0.026], [0.009, 0.029], [0.0, 0.026]], 20), Vector3(x0 + 0.055, 1.129, 7.49), d.madde("c4b48c", 0.5), _ev)
	d.boru(0.0010, 0.008, Vector3(x0 + 0.055, 1.159, 7.49), d.madde("17120e", 0.9), _ev, Vector3(0, 0, 12))
	var tr := d.madde("2c1a12", 0.35)
	d.blok(Vector3(0.012, 0.004, 0.085), Vector3(x0 + 0.075, 1.132, 7.695), tr, false, _ev, Vector3(0, 12, 0))
	for i in 15:
		if i not in [4, 9, 10]:
			d.blok(Vector3(0.022, 0.003, 0.0026), Vector3(x0 + 0.060, 1.132, 7.695) + Vector3(0.001 * i - 0.007, 0, 0.005 * i - 0.035), tr, false, _ev, Vector3(0, 12, 0))
	# dörde katlanmış havlu oturağın üstünde kalmış
	var hv := d.grup(Vector3(x0 + 0.44, 0.446, C), Vector3(0, 6, 0), _ev)
	hv.name = "Havlu_kimse"
	var hm := d.dokulu("rough_linen", "1k", 0.16, "8f917e")
	for i in 4:
		d.koy(b.a._yuzey(12, 10, func(u: float, v: float) -> Vector3: return Vector3((u - 0.5) * 0.30, 0.014 + i * 0.013 - 0.012 * pow(absf(u - 0.5) * 2.0, 6.0) - 0.010 * pow(absf(v - 0.5) * 2.0, 6.0) + 0.0015 * sin(u * 17.0 + i * 2.0), (v - 0.5) * 0.36)), Vector3(0.003 * i, 0, 0), b.a._iki_yuz(hm), hv, Vector3(0, i * 1.2, 0))
	_ev.visible = false

## Örülü kapı: sağlam hâli koridorda durur; sökülmüş hâli ve ardındaki oda burada.
func _oda_kur() -> void:
	var tg: Material = k.orulu.material_override
	_duvar["tam"] = k.orulu
	var g := d.grup(Vector3.ZERO, Vector3.ZERO, _oda)
	_duvar["delik"] = g
	var z := DaireKoridor.Z1 + 0.10
	var kut := func(x0: float, x1: float, y0: float, y1: float) -> void:
		d.blok(Vector3(x1 - x0, y1 - y0, 0.10), Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, z), tg, false, g)
	kut.call(0.05, 1.05, 0.0, DELIK[2])
	kut.call(0.05, 1.05, DELIK[3], 2.10)
	kut.call(0.05, DELIK[0], DELIK[2], DELIK[3])
	kut.call(DELIK[1], 1.05, DELIK[2], DELIK[3])
	for i in 5: # diş diş kalan kenarlar
		var y: float = DELIK[2] + i * 0.068
		if i % 2 == 0:
			kut.call(DELIK[0], DELIK[0] + 0.075 + 0.02 * (i % 3), y, y + 0.062)
		else:
			kut.call(DELIK[1] - 0.085, DELIK[1], y, y + 0.062)
	GercekKapi.birlestir(g)
	# sökülen tuğlalar, boy sırasıyla
	for i in 7:
		var boy: float = [0.21, 0.21, 0.20, 0.19, 0.17, 0.12, 0.09][i]
		var kat := i / 3
		d.blok(Vector3(0.066, 0.066, boy) if i == 6 else Vector3(boy, 0.062, 0.098), Vector3(0.80 + (i % 3) * 0.225 if kat < 2 else 0.86, 0.031 + kat * 0.064, DaireKoridor.Z1 - 0.075), tg, false, g, Vector3(0, [2, -3, 1, 4, -2, 5, 20][i], 0))
	k._ayri(b.a._leke(3, Vector3(0.60, 0.003, DaireKoridor.Z1 - 0.10), Vector2(0.75, 0.30), Vector3(-90, 0, 0), 0.7, g))
	# içerisi
	var dv := k._duvar_mz()
	var z0 := DaireKoridor.Z1 + 0.151
	var o := d.grup(Vector3.ZERO, Vector3.ZERO, g)
	d.blok(Vector3(2.7, 2.7, 0.04), Vector3(0.6, 1.35, z0 + 2.0), dv, false, o)
	for x: float in [-0.75, 1.95]:
		d.blok(Vector3(0.04, 2.7, 2.0), Vector3(x, 1.35, z0 + 1.0), dv, false, o)
	d.blok(Vector3(2.7, 0.04, 2.0), Vector3(0.6, -0.02, z0 + 1.0), d.dokulu("old_wooden_floor_01", "2k", 2.0, "8a9390", 0.72), false, o)
	d.blok(Vector3(2.7, 0.04, 2.0), Vector3(0.6, 2.72, z0 + 1.0), d.madde("4a4438", 0.95), false, o)
	var dm := d.madde("2b2d2f", 0.45, 0.75)
	for x: float in [-0.35, 1.45]: # karyolanın başı ve ayağı
		for zz: float in [z0 + 0.95, z0 + 1.88]:
			d.boru(0.016, 0.95 if x < 0.0 else 0.70, Vector3(x, 0.475 if x < 0.0 else 0.35, zz), dm, o)
		d.boru(0.014, 0.93, Vector3(x, 0.93 if x < 0.0 else 0.68, z0 + 1.415), dm, o, Vector3(90, 0, 0))
		for i in 4:
			d.boru(0.007, 0.5, Vector3(x, 0.68 if x < 0.0 else 0.45, z0 + 1.10 + i * 0.21), dm, o)
	var ort := b.a._iki_yuz(d.dokulu("rough_linen", "1k", 0.3, "8d8672"))
	d.blok(Vector3(1.70, 0.07, 0.84), Vector3(0.55, 0.345, z0 + 1.415), d.madde("6b6552", 0.95), false, o)
	d.koy(b.a._yuzey(90, 60, func(u: float, v: float) -> Vector3: # bir yanı çukur, öbür yanı düz
		var cu := 0.105 * exp(-pow((v - 0.27) / 0.15, 2.0)) * smoothstep(0.05, 0.25, u) * (1.0 - smoothstep(0.75, 0.98, u))
		var kn := pow(absf(v - 0.5) * 2.0, 10.0)
		return Vector3((u - 0.5) * 1.78, 0.115 - cu - kn * 0.10 + cu * 0.07 * sin(atan2(v - 0.27, (u - 0.5) * 1.9) * 13.0 + 2.0 * sin(u * 9.0)) + 0.004 * sin(u * 23.0 + v * 9.0 + 2.0 * sin(v * 7.0)), (v - 0.5) * 0.92)), Vector3(0.55, 0.38, z0 + 1.415), ort, o)
	var ys := b.a._iki_yuz(d.dokulu("rough_linen", "1k", 0.2, "b1aa94"))
	for i in 2:
		d.koy(b._tekne([[-0.045, 0.02, 0.02, 0, 2.6, 0], [-0.03, 0.13, 0.17, 0, 3.0, 0], [0.0, 0.155, 0.20, 0, 3.2, 0], [0.032 - 0.012 * (1 - i), 0.13, 0.17, 0, 3.0, 0], [0.046 - 0.024 * (1 - i), 0.0, 0.0, 0, 2.6, 0]], 32), Vector3(-0.12, 0.53 - 0.035 * (1 - i), z0 + 1.20 + i * 0.44), ys, o)
	var am := d.koy(d.torna([[0.0, -0.042], [0.020, -0.038], [0.030, -0.018], [0.029, 0.004], [0.016, 0.030], [0.013, 0.045]], 24), Vector3(1.05, 1.62, z0 + 1.55), d.madde("ffd9a0", 0.3, 0.0, 5.0), o)
	am.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	d.boru(0.004, 1.04, Vector3(1.05, 2.18, z0 + 1.55), d.madde("111111", 0.8), o)
	var l := d.isik(Vector3(1.05, 1.50, z0 + 1.55), "ffc27a", 1.5, 2.6, false, o)
	l.light_specular = 0.2
	l.light_cull_mask = 1 << 10 # duvardan koridora sızmasın, yalnız odayı aydınlatsın
	for m: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false):
		m.layers |= 1 << 10
	var sp := d.spot(Vector3(0.62, 1.75, z0 + 0.35), Vector3(0.45, 0.55, DaireKoridor.Z0), "ffc27a", 1.6, 2.8, 24, false, o)
	sp.light_specular = 0.2
	for n in o.find_children("*", "Light3D", true, false):
		(n as Light3D).light_bake_mode = Light3D.BAKE_DISABLED
	for n: MeshInstance3D in _oda.find_children("*", "MeshInstance3D", true, false):
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

func etkilesimler() -> void:
	b._ekle("wb_kare2", "Gazete karesi", Vector3(-10.775, 0.76, 6.655), Vector3(0.17, 0.32, 0.05), "Al", al.bind(2))
	b._ekle("wb_kare3", "Katlı kâğıt", Vector3(-10.47, 0.08, 8.245), Vector3(0.26, 0.16, 0.18), "Al", al.bind(3))
	b._ekle("wb_kare4", "Yanık kâğıt", Vector3(-4.38, 0.33, 9.875), Vector3(0.10, 0.20, 0.18), "Al", al.bind(4))
	for i: int in [2, 3, 4]:
		(k.e["wb_kare%d" % i] as Etkilesim).kosul = ["bl_gorev", "!bl_k%d" % i]
	b._ekle("wb_haber", "Duvardaki haber", Vector3(-10.295, 1.34, 6.74), Vector3(0.28, 0.42, 0.05), "Oku", func() -> void: _oku("bl_haber_" + son(), "wb_haber", Vector3(-10.28, 1.36, 7.27), Vector3(-10.295, 1.27, 6.72)))
	(k.e["wb_haber"] as Etkilesim).okunur = true
	b._ekle("wb_sabun", "Raf", Vector3(OrtakBanyo.W[0] + 0.07, 1.17, 7.60), Vector3(0.14, 0.16, 0.30), "Bak", func() -> void: _oku("bl_sabun_" + son(), "wb_sabun", Vector3(-10.78, 1.33, 7.58), Vector3(OrtakBanyo.W[0] + 0.06, 1.17, 7.60)))
	b._ekle("wb_slip", "Kâğıt", _slip.position + Vector3(0, 0.03, 0), Vector3(0.18, 0.06, 0.15), "Oku", _slip_oku)
	b._ekle("wb_ip", "İp", Vector3(-6.53, 1.62, 5.66), Vector3(0.07, 0.80, 0.07), "Bak", func() -> void: _de("bl_ip_bos" if bos() else "bl_ip_bak"))
	var n: Etkilesim = k.e["wb_dolu"]
	n.yap = dolu
	n.egil(Vector3(-8.72, 0.74, 7.33), Vector3(ON, -0.26, C + 0.02))
	(k.e["k_orulu"] as Etkilesim).yap = orulu
	uygula()

# ------------------------------------------------------------------ dünyanın durumu
func uygula() -> void:
	var s := son()
	for i: int in _yer:
		(_yer[i] as Node3D).visible = not Oyun.kosul("bl_k%d" % i)
	(b._o["sandalye"] as Node3D).rotation_degrees.z = -1.6 if Oyun.kosul("bl_k3") else 0.0
	var bs := bos()
	_ev.visible = bs
	for x: String in ["ben", "kimse"]:
		for y: String in ["Son_", "Sabun_"]:
			(_ev.get_node(y + x) as Node3D).visible = x == s
	(_ev.get_node("Havlu_kimse") as Node3D).visible = s == "kimse"
	(_ev.get_node("Haber2") as MeshInstance3D).material_override = _kagit_mz("3y" if Oyun.kosul("bl_yirtik") else "3")
	(_ip["gergin"] as Node3D).visible = not bs
	(_ip["gevsek"] as Node3D).visible = bs
	(b._o["izler"] as Node3D).visible = not bs
	(b._o["dil1"] as MeshInstance3D).material_override = d.madde("8f9684" if bs else "6e2219", 0.6)
	# takunyalar
	var eb: Node3D = _oda if bs else b
	if _takunya.get_parent() != eb:
		_takunya.get_parent().remove_child(_takunya)
		eb.add_child(_takunya)
	_takunya.position = Vector3(ON - 0.24, 0, C)
	_takunya.rotation_degrees.y = -90.0 if gitti else 90.0 # burun yerel -z
	if bs:
		_takunya.position = Vector3(0.36 if s == "ben" else 0.55, 0, DaireKoridor.Z1 - 0.17)
		_takunya.rotation_degrees.y = 0.0 if s == "ben" else 180.0
	# örülü kapı
	var dl := gitti and s == "ben"
	(_duvar["tam"] as Node3D).visible = not dl
	(_duvar["delik"] as Node3D).visible = dl
	_not.visible = gitti and s == "kalem"
	_slip.visible = _not.visible
	var or_: Etkilesim = k.e["k_orulu"]
	or_.eylem = "Konuş" if dl else "Bak"
	or_.etiket = "Otuz altı" if dl else "Örülmüş kapı"
	# kapı
	var n: Etkilesim = k.e["wb_dolu"]
	if not bs:
		acik = false
		(b._o["bolme1"] as Node3D).rotation_degrees.y = -90.0
		(b._o["bolme_c1"] as CollisionShape3D).disabled = false
	n.eylem = "Çal" if not bs else ("Kapat" if acik else "Aç")
	if bs:
		if not acik:
			(b._o["bolme1"] as Node3D).rotation_degrees.y = -64.0
			n.position = Vector3(ON + 0.14, 1.05, C - 0.02)
			n.rotation_degrees.y = 26.0
		if not b.acildi: # ipi çeken yok, dış kapı da kilitlenmez
			b.acildi = true
			k._dil.material_override = d.madde("9aa08c", 0.6)
			(k.e["k_wc"] as Etkilesim).eylem = "Aç"
			if k._su:
				k._su.queue_free()
				k._su = null

## Hikâye başladıysa ilk karşılaşma sözleri bir daha gelmez.
func _dendi_say() -> void:
	if Oyun.kosul("bl_tanisti"):
		d.kullanim._dendi["wb_dolu"] = true

func _unhandled_input(o: InputEvent) -> void:
	if _elde.visible and not Arayuz.soz() and o.is_action_pressed("ilerlet"):
		_birak = true

func _process(dt: float) -> void:
	if egildi and not Arayuz.diyalogda and d.oyuncu._egil_k <= 0.0: # söz sürerken yürüdü
		egildi = false
	if not _goruldu and d.kullanim:
		_goruldu = true
		_dendi_say()
	if gitti or son() == "" or k.disarida or k.mesgul or k.acik_mi():
		_t = 0.0
		return
	_t += dt
	if _t > 6.0:
		git()

## Deniz evdeyken olur; kimse görmez, yalnız sesi gelir.
func git() -> void:
	gitti = true
	uygula()
	kaydet()
	var s := son()
	Ses.efekt_3b("surukle" if s == "ben" else ("adim_tas1" if s == "kalem" else "adim_ahsap2"), d.kapi, -8.0).pitch_scale = 1.35 if s == "ben" else 0.9
	if s != "ben":
		for i in 5:
			await b._bekle(0.62)
			Ses.efekt_3b("adim_tas%d" % (i % 4) if s == "kalem" else "adim_ahsap%d" % (i % 4), d.kapi, -9.0 - i * 0.6).pitch_scale = 0.9
	d.kullanim.soyle("bl_ev_" + s, null, 1.2)

# ------------------------------------------------------------------ konuşma
func _de(id: String) -> void:
	if not Arayuz.mesgul() and not k.mesgul:
		d.kullanim._dendi[id] = true
		await Arayuz.diyalog(id)

func _oku(id: String, e: String, goz: Vector3, hedef: Vector3) -> void:
	if Arayuz.mesgul() or k.mesgul or not bos():
		return
	var n: Etkilesim = k.e[e]
	n.egil(goz, hedef)
	await _konus(id, n)

func _konus(id: String, n: Etkilesim) -> void:
	egildi = n.egil_yer != null
	await Arayuz.diyalog(id, n)
	await b._bekle(0.45)
	if not Arayuz.diyalogda:
		egildi = false

func dolu() -> void:
	if k.mesgul or Arayuz.mesgul() or not b.is_visible_in_tree():
		return
	if bos():
		await _kanat()
		return
	if not Oyun.kosul("bl_tanisti") and not d.kullanim._dendi.has("wb_dolu"):
		b._dolu() # ilk çalışta yalnız sessizlik
		return
	var id := "bl_yine" if Oyun.kosul("bl_tanisti") else "bl_ilk"
	if gitti:
		_sira += 1
		id = "bl_kal%d" % ((_sira - 1) % 4 + 1)
	elif son() != "":
		id = "bl_bek_" + son()
	await _vur()
	await _konus(id, k.e["wb_dolu"])
	kaydet()

func _vur() -> void:
	k.mesgul = true
	var o := d.oyuncu
	o.kilitli = true
	o.bak(Vector3(ON, 1.2, C))
	await k._yuru(DURAK)
	b._uzan()
	for i in 2:
		Ses.efekt_3b("kapi_vur", k.e["wb_dolu"], -10.0 - i).pitch_scale = 1.2
		await b._bekle(0.32)
	await b._bekle(0.9)
	o.bak(null)
	o.kilitli = false
	k.mesgul = false

func _kanat() -> void:
	acik = not acik
	b._uzan()
	var g: Node3D = b._o["bolme1"]
	var n: Etkilesim = k.e["wb_dolu"]
	(b._o["bolme_c1"] as CollisionShape3D).disabled = true
	Ses.efekt_3b("gicirti", g, -10.0).pitch_scale = 1.15
	if _tw:
		_tw.kill()
	_tw = create_tween().set_trans(Tween.TRANS_SINE)
	_tw.tween_property(g, "rotation_degrees:y", 8.0 if acik else -90.0, 0.9)
	n.eylem = "Kapat" if acik else "Aç"
	n.position = Vector3(ON + 0.33, 1.05, C - 0.36) if acik else Vector3(ON, 1.05, C)
	n.rotation_degrees.y = 98.0 if acik else 0.0
	b._yenile()
	await _tw.finished
	if not acik:
		(b._o["bolme_c1"] as CollisionShape3D).disabled = false
	else:
		d.kullanim.soyle("bl_bos_" + son(), null, 0.3)

func orulu() -> void:
	if Arayuz.mesgul() or k.mesgul:
		return
	var id := "k_orulu"
	var n: Etkilesim = k.e["k_orulu"]
	n.egil_yer = null
	if gitti:
		match son():
			"ben":
				_sira += 1
				id = "bl_or_ben%d" % ((_sira - 1) % 4 + 1)
				n.egil(Vector3(0.55, 1.60, DaireKoridor.Z1 - 0.28), Vector3(0.50, 0.55, DaireKoridor.Z1 + 1.5))
			"kalem":
				id = "bl_or_kalem"
				n.egil(Vector3(0.56, 1.54, DaireKoridor.Z1 - 0.40), Vector3(0.56, 1.46, TUGLA_Z))
			"kimse":
				id = "bl_or_kimse2" if d.kullanim._dendi.has("bl_or_kimse") else "bl_or_kimse"
				n.egil(Vector3(0.55, 1.25, DaireKoridor.Z1 - 0.95), Vector3(0.55, 0.12, DaireKoridor.Z1 - 0.1))
	d.kullanim._dendi[id] = true
	await _konus(id, n)
	kaydet()

# ------------------------------------------------------------------ kâğıtlar
## Kâğıdı göz hizasına getirir, sözler bitene kadar tutar.
func _tut(ad: String, bas: Transform3D, id: String, son_yer: Variant) -> void:
	k.mesgul = true
	d.kullanim.sol.birak()
	b._uzan()
	_elde.material_override = _kagit_mz_elde(ad)
	_elde.visible = true
	_birak = false
	_soruldu = false
	var kam := d.oyuncu.kamera
	var kat := [0.0]
	var tasi := func() -> void:
		var t := Time.get_ticks_msec() * 0.001
		var h: Transform3D = kam.global_transform * Transform3D(Basis.from_euler(Vector3(-0.05, 0.03 * sin(t * 0.7), 0.012 * sin(t * 0.9))), Vector3(0.0015 * sin(t * 1.1), 0.048 + 0.0018 * sin(t * 1.7), -0.265))
		_elde.global_transform = bas.interpolate_with(h, smoothstep(0.0, 1.0, kat[0]))
	Ses.efekt("kagit", -9.0, 1.1)
	while kat[0] < 1.0:
		kat[0] = minf(kat[0] + get_process_delta_time() / 0.9, 1.0)
		tasi.call()
		await get_tree().process_frame
	k.mesgul = false
	Arayuz.diyalog(id)
	var kal := 1.2
	var oku := 45.0 # söz bitse de yazıyı okuyan bırakana kadar elinde kalır
	while kal > 0.0 or Arayuz.soz() or (oku > 0.0 and not Arayuz.otomatik.is_valid()):
		if Arayuz.diyalogda: # başka konuşma başladı
			break
		if kal > 0.0:
			kal -= get_process_delta_time()
		elif Arayuz._pencere == null and not get_tree().paused:
			oku -= get_process_delta_time()
			if _birak:
				break
			if not Arayuz.soz() and oku < 44.0 and not _soruldu:
				_soruldu = true
				d.kullanim.hatirlat("Boşluk: bırak", 0.0)
		tasi.call()
		await get_tree().process_frame
	d.kullanim.hatirlat("", 0.0)
	Ses.efekt("kagit", -13.0, 0.9)
	var bit := 0.0
	while bit < 1.0: # cebe iner ya da yerine döner
		bit = minf(bit + get_process_delta_time() / 0.6, 1.0)
		if son_yer is Transform3D:
			kat[0] = 1.0 - bit
			tasi.call()
		else:
			tasi.call()
			_elde.global_transform.origin += kam.global_basis * Vector3(0.10, -0.42, 0.06) * smoothstep(0.0, 1.0, bit)
		await get_tree().process_frame
	_elde.visible = false

func _kagit_mz_elde(ad: String) -> StandardMaterial3D:
	if not _mz.has(ad + "_e"):
		var m := _kagit_mz(ad).duplicate() as StandardMaterial3D
		m.emission_enabled = true
		m.emission_texture = m.albedo_texture
		m.emission_energy_multiplier = 0.16
		_mz[ad + "_e"] = m
	return _mz[ad + "_e"]

func al(i: int) -> void:
	if k.mesgul or Arayuz.mesgul() or _elde.visible or Oyun.kosul("bl_k%d" % i) or not Oyun.kosul("bl_gorev"):
		return
	Oyun.bayrak["bl_k%d" % i] = true
	var n: Node3D = _yer[i]
	var t := n.global_transform
	if i == 3: # katlı durur, açılarak gelir
		t = Transform3D(Basis.from_euler(Vector3(-PI * 0.5, PI * 0.5, 0)).scaled(Vector3.ONE * 0.4), n.global_position)
		Ses.efekt_3b("surukle", n, -14.0).pitch_scale = 1.6
	n.visible = false
	if i == 3:
		create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).tween_property(b._o["sandalye"], "rotation_degrees:z", -1.6, 0.35)
	kaydet()
	await _tut(str(i), t, "bl_b%d" % i, null)

func _slip_oku() -> void:
	if k.mesgul or Arayuz.mesgul() or _elde.visible or not _slip.visible:
		return
	_slip.visible = false
	await _tut("son_kalem", _slip.global_transform, "bl_kagit", _slip.global_transform)
	_slip.visible = true

func _olay(ad: String) -> void:
	if ad.begins_with("bl_ver"):
		_uzat(_veris, {"bl_ver2": "2", "bl_ver3": "3", "bl_ver3y": "3y", "bl_ver4": "4"}[ad], 0.4)
	elif ad == "bl_kalem":
		_uzat(_kalem, "", 2.6)

## Kâğıt (ya da kalem) kapının altına sürülür; içeriden ıslak bir el çıkar, alır.
func _uzat(n: Node3D, ad: String, dur: float) -> void:
	if ad != "":
		(n as MeshInstance3D).material_override = _kagit_mz(ad)
	if ad == "3y":
		Ses.efekt("kagit", -2.0, 1.5)
	var z := C + 0.16
	n.position = Vector3(ON + 0.80, 0.30, z)
	n.visible = true
	d.kullanim.uzan("uzat")
	d.kullanim._uz_p = b.to_global(Vector3(ON + 0.42, 0.10, z))
	el.position = Vector3(ON - 0.34, 0.045, z + 0.01)
	el.hemen("dur")
	el.visible = true
	Ses.efekt_3b("kagit" if ad != "" else "tik", _takunya, -6.0)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(n, "position", Vector3(ON + 0.17, 0.006, z), 0.8)
	t.tween_property(el, "position:x", ON - 0.055, 0.8).set_delay(0.3)
	t.tween_interval(dur)
	t.tween_callback(func() -> void:
		el.poz = "tut"
		Ses.efekt_3b("damla%d" % (randi() % 4), _takunya, -8.0))
	t.tween_interval(0.35)
	t.tween_property(el, "position:x", ON - 0.42, 0.7)
	t.parallel().tween_property(n, "position:x", ON - 0.20, 0.7)
	t.tween_callback(func() -> void:
		n.visible = false
		el.visible = false)
