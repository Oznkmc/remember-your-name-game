class_name DaireYasam
extends Node3D
## Dairede kendi kendine olanlar. Hiçbiri oyuncudan bir şey istemez: rüzgâr perdeyi oynatır, tavan akar,
## komşular ve borular duyulur, sokaktan araç geçer, elektrik düşer, sayaç nefesleri yazar, saat üçü çalar.

const SAAT_BAS := 2.0 * 3600.0 + 41.0 * 60.0   # duvar saati; gerçek saatten yedi dakika geri
const SIREN := 2.0 * 3600.0 + 53.0 * 60.0      # saat bunu gösterirken gerçekte üçtür
var d: Daire
var zaman := {}              ## olay adı -> kalan süre (sınama değiştirir)
var olan := {}               ## olay adı -> kaç kez oldu (sınama okur)
var saat := SAAT_BAS
var su := 0.45               ## kovanın doluluğu
var nefes := 48213
var tutuyor := false         ## nefesini tutuyor
var gerilim := 1.0           ## elektriğin gücü
var sondu := false           ## kapının yanındaki anahtar kapalı: evde elektrik yok
var _sonuk := 1.0
var _siren := false
var _t := 0.0
var _esinti := 0.0
var _nefes_f := 0.0
var _borc := 0
var _ibre := 0.0
var _far: SpotLight3D
var _neon_oda: SpotLight3D
var _arac: Node3D
var _arac_x := INF
var _damla: MeshInstance3D
var _halka: MeshInstance3D
var _sokak_guc := 30.0
var _isik_guc := {}
var _ibreler := {}
var _yurudu := 0.0
var _seyrek := 1.0

func _ready() -> void:
	_isik_kur()
	_arac_kur()
	_sizinti_kur()
	_saat_kur()
	zaman = {"esinti": 7.0, "komsu": 18.0, "arac": 30.0, "elektrik": randf_range(80.0, 130.0), "gok": 35.0, "damla": 2.0}

# --- kuruluş
func _isik_kur() -> void:
	_far = d.spot(Vector3(-13, -3.2, -14.2), Vector3(Daire.PX, 1.7, -2.9), "ffdfae", 0.0, 24.0, 9, true, self)
	_far.shadow_blur = 1.4
	_far.light_bake_mode = Light3D.BAKE_DISABLED
	_far.light_volumetric_fog_energy = 1.6
	_far.visible = false
	# karşıdaki neon yüzün kızıllığı pencereden tavana vurur
	_neon_oda = d.spot(Vector3(3.4, -0.7, -13.9), Vector3(Daire.PX - 0.1, 1.75, -2.9), "ff3a20", 14.0, 19.0, 9, true, self)
	_neon_oda.shadow_blur = 2.5
	_neon_oda.light_volumetric_fog_energy = 0.5
	_neon_oda.light_specular = 0.4
	_neon_oda.light_bake_mode = Light3D.BAKE_DISABLED
	_sokak_guc = (d.oynar["sokak"] as Light3D).light_energy
	for a: String in ["lamba", "dolgu", "ocak_isik", "ayna_lamba"]:
		_isik_guc[a] = (d.oynar[a] as Light3D).light_energy

func _arac_kur() -> void:
	_arac = Node3D.new()
	add_child(_arac)
	_arac.position = Vector3(0, Daire.SOKAK, -9.4)
	var k := d.madde("0f1114", 0.22, 0.4)
	var kr := d.kar_mz()
	d.blok(Vector3(3.3, 0.62, 1.62), Vector3(0, 0.72, 0), k, false, _arac)
	d.blok(Vector3(1.95, 0.66, 1.50), Vector3(-0.45, 1.34, 0), k, false, _arac)
	d.blok(Vector3(1.90, 0.05, 1.46), Vector3(-0.45, 1.69, 0), kr, false, _arac)
	d.blok(Vector3(1.0, 0.03, 1.2), Vector3(1.05, 1.045, 0), kr, false, _arac)
	for x: float in [-1.12, 1.15]:
		for z: float in [-0.74, 0.74]:
			d.boru(0.36, 0.20, Vector3(x, 0.36, z), d.madde("0a0a0b", 0.9), _arac, Vector3(90, 0, 0))
			var c := d.boru(0.46, 0.26, Vector3(x, 0.44, z), k, _arac, Vector3(90, 0, 0))
			c.scale = Vector3(1.25, 1, 0.75)
	for z: float in [-0.55, 0.55]:
		d.koy(d._top(0.12), Vector3(1.66, 0.82, z), d.madde("ffe3b0", 0.3, 0.0, 9.0), _arac)
		d.koy(d._top(0.05), Vector3(-1.66, 0.75, z), d.madde("ff1a0c", 0.3, 0.0, 5.0), _arac)
	for n: MeshInstance3D in _arac.find_children("*", "MeshInstance3D", true, false):
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var y := d.spot(Vector3(1.8, 0.8, 0), Vector3(8.0, -0.3, 0), "ffdfae", 14.0, 13.0, 24, false, _arac)
	y.light_volumetric_fog_energy = 5.0
	y.light_bake_mode = Light3D.BAKE_DISABLED
	_arac.visible = false

func _sizinti_kur() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.55, 0.60, 0.62)
	m.metallic = 0.6
	m.roughness = 0.08
	_damla = d.ag(d._top(0.0055), DaireAyrinti.KOVA + Vector3(0, Daire.Y - 0.008, 0), m, self)
	_damla.scale = Vector3.ONE * 0.2
	_damla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_damla.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var h := TorusMesh.new()
	h.inner_radius = 0.93
	h.outer_radius = 1.0
	h.rings = 32
	h.ring_segments = 4
	var hm := StandardMaterial3D.new()
	hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hm.albedo_color = Color(0.5, 0.5, 0.45, 0.0)
	hm.roughness = 0.1
	_halka = d.ag(h, DaireAyrinti.KOVA, hm, self)
	_halka.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_halka.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_kova_duzey()

func _saat_kur() -> void:
	for a: String in ["hours", "minute", "second"]:
		for n: MeshInstance3D in (d.oynar["saat"] as Node3D).find_children("*%s_hand" % a, "MeshInstance3D", true, false):
			# ibrenin modeldeki yönü: merkezden en uzak noktası
			var uz := Vector3.ZERO
			for p: Vector3 in (n.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				if Vector2(p.x, p.y).length() > Vector2(uz.x, uz.y).length():
					uz = p
			n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			_ibreler[a] = [n, atan2(uz.y, uz.x)]

# --- olaylar
func _oldu(ad: String) -> void:
	olan[ad] = olan.get(ad, 0) + 1

func _nokta(p: Vector3) -> Node3D:
	var n := Marker3D.new()
	n.position = p
	add_child(n)
	get_tree().create_timer(14.0, false).timeout.connect(n.queue_free)
	return n

func esinti() -> void:
	_oldu("esinti")
	Ses.efekt_3b("ruzgar_esinti", _nokta(Vector3(Daire.PX, 1.7, -2.7)), -9.0, false, 12.0)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_esinti", 1.0, 1.7)
	t.tween_property(self, "_esinti", 0.55, 1.3)
	t.tween_property(self, "_esinti", 0.8, 1.2)
	t.tween_property(self, "_esinti", 0.12, 2.6)

func komsu(ne := "") -> void:
	_oldu("komsu")
	if ne == "":
		ne = ["ust_adim", "ust_adim", "komsu_oksuruk", "boru", "boru", "gicirti", "gicirti", "kapi_uzak", "vapur"].pick_random()
	match ne:
		"ust_adim": _ust_adim()
		"komsu_oksuruk": Ses.efekt_3b(ne, _nokta(Vector3(-4.6, 1.2, -1.6)), -5.0)
		"boru": Ses.efekt_3b(ne, _nokta(Vector3(-3.25, 2.0, 2.75)), -10.0, false, 16.0)
		"gicirti": Ses.efekt_3b(ne, _nokta([Vector3(-2.9, 0.4, -1.7), Vector3(1.4, 0.1, 1.6), Vector3(0.9, 1.6, 2.9), Vector3(-1.2, 2.8, 0.4)].pick_random()), -17.0, false, 16.0)
		"kapi_uzak": Ses.efekt_3b(ne, _nokta(Vector3(3.6, 0.6, 6.0)), -5.0, false, 20.0)
		"vapur": Ses.efekt_3b(ne, _nokta(Vector3(5.0, 1.0, -9.0)), -9.0, false, 40.0)

## Üst katta biri yürür; ampulün çevresinden ince toz dökülür.
func _ust_adim() -> void:
	var z := randf_range(-1.0, 1.2)
	var yon := 1.0 if randf() < 0.5 else -1.0
	var n := _nokta(Vector3(-1.8 * yon, Daire.Y + 0.9, z))
	Ses.efekt_3b("ust_adim", n, -5.0)
	create_tween().tween_property(n, "position:x", 1.6 * yon, 5.8)
	for i in 4:
		await get_tree().create_timer(1.25, false).timeout
		if not is_inside_tree():
			return
		var p := Zerre.yap(self, Vector3(n.position.x, Daire.Y - 0.03, z), {"kutu": Vector3(0.12, 0.002, 0.12), "adet": 14, "omur": 3.4, "tek": true, "patlama": 0.85, "yon": Vector3.DOWN, "yayil": 24.0, "hiz": 0.10, "cekim": Vector3(0, -0.22, 0), "girdap": 0.2,
			"boy": 0.0065, "bulut": 0.0, "renk": Color(0.92, 0.84, 0.70, 0.8), "isik": 0.6, "dogus": 0.05, "alan": 2.8})
		p.finished.connect(p.queue_free)

func arac() -> void:
	if _arac_x != INF:
		return
	_oldu("arac")
	_arac_x = -26.0
	_arac.visible = true
	_arac.position.x = _arac_x
	Ses.efekt_3b("arac", _arac, 7.0, false, 60.0)

func elektrik() -> void:
	_oldu("elektrik")
	Ses.efekt_3b("elektrik", _nokta(Vector3(0.9, 2.5, 3.0)), -8.0)
	var t := create_tween()
	t.tween_property(self, "gerilim", 0.22, 0.07)
	t.tween_property(self, "gerilim", 0.55, 0.10)
	t.tween_property(self, "gerilim", 0.12, 0.09)
	t.tween_interval(randf_range(0.5, 1.6))
	t.tween_property(self, "gerilim", 0.50, 0.5)
	t.tween_property(self, "gerilim", 0.34, 0.12)
	t.tween_property(self, "gerilim", 1.0, 0.9)

## Uzakta gök gürler: önce pencereden solgun bir ışık, saniyeler sonra sesi.
func gok() -> void:
	_oldu("gok")
	var s: SpotLight3D = d.oynar["sokak"]
	var t := create_tween()
	for a: Array in [[5.5, 0.05], [1.6, 0.09], [4.2, 0.05], [1.0, 0.45]]:
		t.tween_property(s, "light_energy", _sokak_guc * a[0], a[1])
	await get_tree().create_timer(randf_range(1.6, 3.6), false).timeout
	Ses.efekt_3b("gok", _nokta(Vector3(2.0, 3.0, -9.0)), -3.0, false, 60.0)

func damla() -> void:
	_oldu("damla")
	var ust := Daire.Y - 0.008
	var alt := _su_y()
	_damla.position = DaireAyrinti.KOVA + Vector3(0, ust, 0)
	var t := create_tween()
	t.tween_property(_damla, "scale", Vector3(0.9, 1.35, 0.9), 0.55)
	t.tween_property(_damla, "position:y", alt, sqrt(2.0 * (ust - alt) / 9.8)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	_damla.scale = Vector3.ONE * 0.2
	_damla.position.y = ust
	su = minf(su + 0.006, 1.0)
	_kova_duzey()
	Ses.efekt_3b("kova%d" % (randi() % 3), _halka, -11.0 - 3.0 * su, false, 12.0).pitch_scale = 0.86 + 0.34 * su
	var m := _halka.material_override as StandardMaterial3D
	_halka.scale = Vector3(0.008, 0.02, 0.008)
	m.albedo_color.a = 0.55
	t = create_tween().set_parallel()
	t.tween_property(_halka, "scale", Vector3(0.115, 0.02, 0.115), 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_property(m, "albedo_color:a", 0.0, 0.7)

func _su_y() -> float:
	return 0.030 + 0.175 * su

func _kova_duzey() -> void:
	var y := _su_y()
	var s: Node3D = d.oynar["kova_su"]
	s.position.y = y
	var r := lerpf(0.104, 0.142, (y - 0.008) / 0.227) - 0.003
	s.scale = Vector3(r / 0.128, 1, r / 0.128)
	_halka.position.y = y + 0.0015

## Kovayı lavaboya döker.
func bosalt() -> void:
	Ses.efekt("kova_dok", -7.0)
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		su = v
		_kova_duzey(), su, 0.04, 1.9)

func sirene() -> void:
	_siren = true
	_oldu("siren")
	Ses.efekt_3b("boru", _nokta(Vector3(Daire.PX, 0.4, -2.75)), -4.0) # kalorifer gece üçte bir kez tıklar
	await get_tree().create_timer(2.0, false).timeout
	Ses.efekt_3b("siren", _nokta(Vector3(9.0, 4.0, -16.0)), -13.0, false, 90.0)
	d.kullanim.soyle("d_uc", null, 3.5)

# --- nefes sayacı
func _nefes_al(dt: float) -> void:
	var hiz := 14.0 + 9.0 * minf(_yurudu, 1.0) # dakikada nefes
	_yurudu = maxf(_yurudu + ((0.10 if d.oyuncu.velocity.length() > 2.6 else 0.03 if d.oyuncu.velocity.length() > 0.4 else -0.05) * dt), 0.0)
	if tutuyor:
		_ibre = lerpf(_ibre, 0.02 * sin(_t * 21.0), 1.0 - exp(-3.0 * dt))
	else:
		var once := _nefes_f
		_nefes_f += dt * hiz / 60.0
		var f := fmod(_nefes_f, 1.0)
		_ibre = lerpf(_ibre, 0.62 * sin(PI * smoothstep(0.0, 1.0, f)) + 0.03 * sin(_t * 17.0), 1.0 - exp(-7.0 * dt))
		if int(_nefes_f) > int(once):
			_say(1 + _borc)
			_borc = 0
			if d.ece:
				get_tree().create_timer(1.3, false).timeout.connect(_say.bind(1))
	(d.oynar["ibre"] as Node3D).rotation.z = deg_to_rad(210.0 - 240.0 * clampf(0.14 + _ibre, 0.0, 1.0))

func _say(n: int) -> void:
	nefes += n
	(d.oynar["sayi"] as Label3D).text = "%05d" % (nefes % 100000)
	Ses.efekt_3b("sayac_nefes", d.oynar["sayi"], -21.0, false, 5.0)

## Nefesini tutar: sayaç durur; bırakınca birikeni birden yazar.
func nefes_tut(e: Etkilesim) -> void:
	if tutuyor:
		return
	tutuyor = true
	e.kosul = ""
	Ses.efekt("nefes_cek", -8.0)
	await get_tree().create_timer(7.5, false).timeout
	tutuyor = false
	Ses.efekt("nefes_ver", -5.0, 1.15)
	_borc = 2
	_nefes_f = floorf(_nefes_f) + 0.86
	_yurudu = 1.2
	e.kosul = null
	d.kullanim.soyle("d_sayac", null, 1.6)

# --- akış
func _process(dt: float) -> void:
	_t += dt
	_perdeler()
	_saat_isle(dt)
	_nefes_al(dt)
	_gerilimle()
	_neon_oda.visible = not _disarida()
	_neon_oda.light_energy = 14.0 * d._neon.light_energy / 3.0
	if _arac_x != INF:
		_arac_git(dt)
	var m := d.oynar["mum_isik"] as OmniLight3D
	if m.visible:
		m.light_energy = 0.75 * (0.93 + 0.07 * sin(_t * 9.0) * sin(_t * 3.7) - 0.25 * _esinti * absf(sin(_t * 6.1)))
		((d.oynar["alev"] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("es", 0.5 * _esinti)
	var yagmur := Oyun.yagan == "yagmur"
	for a: String in zaman:
		if (a in ["gok"] and not yagmur) or (a == "damla" and not yagmur and zaman[a] > 60.0):
			continue
		zaman[a] -= dt
		if zaman[a] > 0.0:
			continue
		match a:
			"esinti":
				zaman[a] = randf_range(16.0, 42.0)
				esinti()
			"komsu":
				zaman[a] = randf_range(24.0, 65.0)
				komsu()
			"arac":
				zaman[a] = randf_range(55.0, 120.0)
				if d.oyuncu._egil_k <= 0.0 or randf() < 0.7:
					arac()
			"elektrik":
				zaman[a] = randf_range(110.0, 240.0)
				if not (d.kullanim.daktilo.acik or d.kullanim.pano.acik): # yazarken gözü yormasın
					elektrik()
			"gok":
				zaman[a] = randf_range(50.0, 130.0)
				gok()
			"damla": # yağmurda sık; dindikten sonra seyrelir, kesilir
				_seyrek = 1.0 if yagmur else _seyrek * 1.22
				zaman[a] = randf_range(1.5, 3.1) * _seyrek
				if zaman[a] <= 60.0:
					damla()
	if yagmur and zaman.get("damla", 0.0) > 60.0:
		zaman["damla"] = 3.0

func _perdeler() -> void:
	for i in 2:
		var p: Dictionary = d.oynar["perde%d" % i]
		var g := (p["ag"] as Node3D).get_parent() as Node3D
		var k := (0.010 + 0.050 * _esinti) * (0.55 + 0.45 * sin(_t * (0.9 + 0.23 * i) + i * 1.7)) # tepesi rayda kalır, eteği içeri savrulur
		var y := 0.010 * _esinti * sin(_t * 1.9 + i)
		g.basis.y = Vector3(y, 1, -k)
		g.position.z = 2.555 * k
		g.position.x = p["kok"] - 2.555 * y

func _saat_isle(dt: float) -> void:
	saat += dt
	for a: Array in [["hours", saat / 43200.0], ["minute", saat / 3600.0], ["second", floorf(saat) / 60.0 + 0.0011 * exp(-fmod(saat, 1.0) * 18.0) * sin(fmod(saat, 1.0) * 70.0)]]:
		if _ibreler.has(a[0]):
			(_ibreler[a[0]][0] as Node3D).rotation.z = PI * 0.5 - TAU * fmod(a[1], 1.0) - float(_ibreler[a[0]][1])
	if saat >= SIREN and not _siren:
		sirene()

## Pencereden sarkmış mı? Oda arkada kalır, içeri vuran ışıklar boşuna hesaplanmaz.
func _disarida() -> bool:
	return d.oyuncu.kamera.global_position.z < -2.7

## Kapının yanındaki ana anahtar: evdeki bütün lambaları keser, mumu kesmez.
func isik(ac: bool) -> void:
	sondu = not ac
	Ses.efekt_3b("anahtar", d.oynar["dugme"], -2.0)
	create_tween().tween_property(d.oynar["dugme"], "rotation_degrees:z", 45.0 if ac else -45.0, 0.10)
	(d.etkilesimler["x_dugme"] as Etkilesim).eylem = "Söndür" if ac else "Yak"

func _gerilimle() -> void:
	_sonuk = move_toward(_sonuk, 0.0 if sondu else 1.0, get_process_delta_time() * 9.0)
	var gerilim := self.gerilim * _sonuk
	for a: String in _isik_guc:
		(d.oynar[a] as Light3D).light_energy = _isik_guc[a] * gerilim
	for t: Array in d._titrek:
		if t[0] == d.oynar["ampul"]:
			t[1] = 1.7 * gerilim
	if (d.oynar["ampul"] as Light3D).visible:
		((d.oynar["ampul_cam"] as MeshInstance3D).material_override as StandardMaterial3D).emission_energy_multiplier = 2.2 * gerilim
	if (d.oynar["ayna_lamba"] as Light3D).visible:
		(d.oynar["ayna_abajur"] as StandardMaterial3D).emission_energy_multiplier = 1.5 * gerilim

func _arac_git(dt: float) -> void:
	_arac_x += dt * 5.9
	_arac.position.x = _arac_x
	var k := smoothstep(-19.0, -9.0, _arac_x) * smoothstep(17.0, 9.0, _arac_x)
	_far.visible = k > 0.01 and not _disarida()
	_far.light_energy = 46.0 * k
	_far.position = Vector3(_arac_x * 0.95, -3.2 + 0.05 * sin(_t * 6.0), -14.2)
	_far.look_at(Vector3(Daire.PX, 1.7, -2.9))
	if _arac_x > 28.0:
		_arac_x = INF
		_arac.visible = false
		_far.visible = false
