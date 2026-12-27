class_name Sigara
extends Node3D
## Birinci şahıs sigara. Kameranın çocuğudur: dudaktan görünür, el gelip tutar, çekince kor parlar, bırakınca duman çıkar.

const BOY := 0.058           # yanacak kâğıt
const FILTRE := 0.024
const DIP := 0.009           ## içilmeden kalan uç
const YARICAP := 0.0039
enum {YOK, YAKILIYOR, AGIZDA, ELDE, BITIK} ## BITIK: sönmüş izmarit parmakların arasında bekler
var durum := YOK
var kalan := BOY
var cekiyor := false
var bekle := false:          ## ağza başka şey gidiyor: sigara sağ elde bekler
	set(b):
		bekle = b
		if not b and _basili and iciliyor():
			_cek_t = 0.0
			cekiyor = true
var _basili := false
var elsiz := false           ## iki el de doluyken (daktilo) sigara dudakta kalır
var el: GercekEl
var _s := Node3D.new()       ## sigara: süzgeç z 0'da, uç -z
var _kagit: MeshInstance3D
var _kul: MeshInstance3D
var _kor: MeshInstance3D
var _kor_mz := StandardMaterial3D.new()
var _isik := OmniLight3D.new()
const AGIZ := Vector3(0, -0.055, -0.075)
var _duman: DumanTeli       ## yanan uçtan yükselen tel
var _bulut: GPUParticles3D
var _uf: GPUParticles3D
var _kibrit := Node3D.new()
var _alev: MeshInstance3D
var _alev_isik := OmniLight3D.new()
var _k := 0.0                ## 0 ağızda, 1 elde
var _el_k := 0.0             ## el sigarayı tutuyor mu
var seyrek := 1.0            ## duman duvara dayanınca zerreler üst üste biner, azı yeter
var _nefes := 0.0            ## bu çekişte içe alınan
var _kul_boy := 0.0
var _bos := 0.0              ## elde boşta geçen süre
var _uf_t := 0.0
var _cek_t := 0.0            ## bu çekiş başlayalı geçen süre
const CEKIS := 1.45         ## en uzun çekiş; duman basıştan en geç 2 sn sonra çıkar
const TUTMA := 0.45         ## dumanı içinde tutma
var atiliyor := false       ## yere atılmak üzere elde
var _z := 0.0
var _kor_g := 0.0
var _ses: AudioStreamPlayer
signal bitti
signal tukendi
var gizle := false           ## izmaritli el başka iş görülürken aşağıda durur
var _giz := 0.0

func _sil(r: float, h: float, mz: Material, eb: Node3D) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	c.radial_segments = 20
	c.rings = 1
	var n := MeshInstance3D.new()
	n.mesh = c
	n.material_override = mz
	n.rotation_degrees.x = 90
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eb.add_child(n)
	return n

func _mz(renk: String, puruz := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(renk)
	m.roughness = puruz
	return m

func _ready() -> void:
	add_child(_s)
	_sil(YARICAP, FILTRE, _mz("b98048"), _s).position.z = -FILTRE * 0.5
	_sil(YARICAP * 1.015, 0.0012, _mz("c9a860", 0.4), _s).position.z = -FILTRE + 0.002
	_kagit = _sil(YARICAP * 0.98, 1.0, _mz("e6e1d5"), _s)
	var km := _mz("8d8a86")
	km.normal_enabled = true
	km.normal_texture = load("res://varliklar/polyhaven/worn_plaster_wall/textures/worn_plaster_wall_nor_gl_2k.jpg")
	km.normal_scale = 2.0
	_kul = _sil(YARICAP * 0.95, 1.0, km, _s)
	_kor_mz.albedo_color = Color("2a1008")
	_kor_mz.emission_enabled = true
	_kor_mz.emission = Color("ff5a18")
	_kor = _sil(YARICAP * 1.0, 0.0034, _kor_mz, _s)
	_isik.light_color = Color("ff7a38")
	_isik.omni_range = 0.55
	_isik.light_volumetric_fog_energy = 0.0
	_s.add_child(_isik)
	_duman = DumanTeli.new()
	add_child(_duman)
	# nefes: dudaktan dar ve hızlı çıkan öz, arkasından açılıp havada asılı kalan bulut
	_uf = Zerre.yap(self, AGIZ, {"nefes": true, "adet": 90, "omur": 1.7, "hiz": 1.05, "yayil": 5.0, "yon": Vector3(-0.09, 0.03, -1), "fren": 0.62, "cekim": Vector3(0, 0.03, 0), "girdap": 0.5, "girdap_olcek": 2.4, "boy": 0.36, "bas": 0.07,
		"renk": Color(0.84, 0.88, 0.95, 0.24), "isik": 0.42, "dogus": 0.05, "alan": 3.0, "yakin_a": 0.09, "yakin_b": 0.26, "acik": false})
	_bulut = Zerre.yap(self, AGIZ, {"nefes": true, "adet": 95, "omur": 5.5, "hiz": 0.72, "yayil": 13.0, "yon": Vector3(-0.07, 0.06, -1), "fren": 0.36, "cekim": Vector3(0.004, 0.022, 0), "girdap": 0.8, "girdap_olcek": 1.6, "boy": 0.72, "bas": 0.09,
		"renk": Color(0.78, 0.83, 0.92, 0.135), "isik": 0.42, "dogus": 0.12, "alan": 4.0, "yakin_a": 0.10, "yakin_b": 0.42, "acik": false})
	el = GercekEl.new()
	el.hemen("sigara")
	add_child(el)
	# kibrit: çöp, baş ve alev
	add_child(_kibrit)
	_sil(0.0011, 0.042, _mz("b8935c"), _kibrit).position.z = -0.021
	var bs := SphereMesh.new()
	bs.radius = 0.0021
	bs.height = 0.0050
	var b := MeshInstance3D.new()
	b.mesh = bs
	b.material_override = _mz("1c1412")
	b.position.z = -0.043
	_kibrit.add_child(b)
	var am := StandardMaterial3D.new()
	am.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	am.albedo_color = Color(2.6, 1.35, 0.42, 0.85)
	am.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	am.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var ac := SphereMesh.new()
	ac.radius = 0.0052
	ac.height = 0.026
	_alev = MeshInstance3D.new()
	_alev.mesh = ac
	_alev.material_override = am
	_alev.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_alev)
	_alev_isik.light_color = Color("ffb060")
	_alev_isik.omni_range = 2.2
	_alev_isik.light_energy = 0.0
	add_child(_alev_isik)
	_alev.visible = false
	_kibrit.visible = false
	_s.visible = false
	_olc()

## Odadaki ışığa göre dumanın parlaklığı.
func aydinlik(k: float) -> void:
	_duman.malzeme.set_shader_parameter("isik", k * 1.25)
	for p: GPUParticles3D in [_uf, _bulut]:
		((p.draw_pass_1 as QuadMesh).material as ShaderMaterial).set_shader_parameter("isik", k)

func _olc() -> void:
	var b := maxf(kalan, 0.0005)
	_kagit.scale.y = b
	_kagit.position.z = -FILTRE - b * 0.5
	var k := maxf(_kul_boy, 0.0004)
	_kor.position.z = -FILTRE - b - 0.0012
	_kul.scale.y = k
	_kul.position.z = -FILTRE - b - 0.0024 - k * 0.5
	_kul.visible = _kul_boy > 0.0008
	_isik.position.z = -FILTRE - b - 0.012

func uc() -> Vector3:
	return Vector3(0, 0, -FILTRE - kalan)

# --- duruşlar (kamera uzayında)
func _agiz() -> Transform3D:
	var b := Basis.from_euler(Vector3(deg_to_rad(5.0 + 1.6 * sin(_z * 1.35) + 0.8 * sin(_z * 3.1)), deg_to_rad(-9.0 + 0.8 * sin(_z * 0.8)), 0))
	return Transform3D(b, Vector3(0.006, -0.0585, -0.050))

## Sigaranın el içindeki yeri: iki parmağın arasında, ucu elin sırtına bakar.
func _elde_yeri() -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, PI * 0.5), el.nokta("sigara_yer") - Vector3(0, 0.015, 0))

func _el_elde() -> Transform3D:
	var z := Vector3(0.50, -0.52, 0.69).normalized()
	var y := Vector3(-0.18, 0.80, 0.30)
	y = (y - z * y.dot(z)).normalized()
	return Transform3D(Basis(y.cross(z), y, z), Vector3(0.155 + 0.004 * sin(_z * 0.9), -0.150 + 0.004 * sin(_z * 1.3), -0.27))

func _el_agizda(kayma := 0.0) -> Transform3D:
	# elin sırtı ileri, parmaklar sola ve yukarı
	var z := Vector3(0.78, -0.60, 0.16).normalized()
	var y := Vector3(0.05, 0.10, -1.0)
	y = (y - z * y.dot(z)).normalized()
	var b := Basis(y.cross(z), y, z)
	var s := _agiz()
	return Transform3D(b, s * Vector3(0, 0, -0.015) - b * el.nokta("sigara_yer") + b * Vector3(0, 0, kayma))

func _process(d: float) -> void:
	_hareket(d)
	_duman.guc = move_toward(_duman.guc, 0.45 if cekiyor and _k < 0.05 else 1.0, d * 2.0) # çekerken duman içe gider
	_duman.ilerle(d, _s.global_transform * (uc() + Vector3(0, 0, -0.002)))

func _hareket(d: float) -> void:
	_z += d
	if durum not in [AGIZDA, ELDE, BITIK]: # yakarken el ve sigarayı yak() taşır
		return
	if durum == BITIK:
		_bitik(d)
	else:
		_ic(d)
	if durum == YOK:
		return
	# el ve sigara
	var tutuyor := durum in [ELDE, BITIK]
	var he := _k if tutuyor else 0.0
	var at := _agiz()
	if tutuyor or _el_k > 0.0:
		var ag := _el_agizda()
		var yu := smoothstep(0.0, 1.0, he)
		var h := ag.interpolate_with(_el_elde(), yu)
		h.origin += Vector3(0.02, -0.02, -0.05) * sin(yu * PI) # yüze sürtmeden, öne doğru bir yay
		var uzak := Transform3D(ag.basis.rotated(Vector3.RIGHT, -0.5), Vector3(0.26, -0.42, -0.10))
		el.transform = uzak.interpolate_with(h, smoothstep(0.0, 1.0, _el_k))
		el.position -= Vector3(-0.05, 0.40, 0) * smoothstep(0.0, 1.0, _giz)
		el.visible = _el_k > 0.01 and _giz < 0.98
		if tutuyor:
			at = at.interpolate_with(el.transform * _elde_yeri(), smoothstep(0.0, 0.25, yu))
	else:
		el.visible = false
	_s.transform = at
	if durum == BITIK:
		_s.visible = _giz < 0.98
		return
	_kor_g = lerpf(_kor_g, (1.0 if cekiyor and _k < 0.05 else 0.16) + 0.05 * sin(_z * 7.0) * sin(_z * 2.3), 1.0 - exp(-5.0 * d))
	_kor_mz.emission_energy_multiplier = _kor_g * 7.0
	_isik.light_energy = _kor_g * 0.05

func _ic(d: float) -> void:
	var cek := cekiyor and _k < 0.05 and _el_k > 0.9
	var yan := BOY / (18.0 if cek else 420.0) * d
	kalan -= yan
	_kul_boy += yan * 0.8
	if _kul_boy > 0.013 or (_kul_boy > 0.006 and durum == ELDE and _k > 0.9 and _bos > 1.0):
		_kul_dok()
	if bekle and _nefes <= 0.0:
		cekiyor = false
		_bos = 0.0
		_el_k = move_toward(_el_k, 1.0, d * 3.4)
		if _el_k >= 1.0:
			durum = ELDE
			_k = move_toward(_k, 1.0, d * 1.9)
	elif cekiyor and not bekle:
		_bos = 0.0
		_cek_t += d
		_el_k = move_toward(_el_k, 1.0, d * 3.8)
		_k = move_toward(_k, 0.0, d * 3.0)
		if cek:
			_nefes += d
			if _ses == null:
				_ses = Ses.efekt("nefes_cek", -8.0, randf_range(0.94, 1.04))
				Ses.efekt("kor_dongu", -6.0, randf_range(0.9, 1.1))
		if _cek_t >= CEKIS:
			cekiyor = false
	elif _nefes > 0.0: # bıraktı: el çekilir, sonra duman
		durum = ELDE
		_k = move_toward(_k, 1.0, d * 1.9)
		_uf_t += d
		if _uf_t > TUTMA:
			_ufle(_nefes)
			_nefes = 0.0
			_uf_t = 0.0
	elif durum == ELDE:
		_bos += d + (9.0 if elsiz else 0.0)
		_el_k = move_toward(_el_k, 1.0, d * 3.0)
		if _bos > 5.5: # yeniden dudağa
			_k = move_toward(_k, 0.0, d * 1.5)
			if _k <= 0.0:
				durum = AGIZDA
		else:
			_k = move_toward(_k, 1.0, d * 1.9)
	else:
		_el_k = move_toward(_el_k, 0.0, d * 2.2)
	if cek and _k < 0.05:
		durum = AGIZDA
	_olc()
	if kalan <= DIP:
		tukensin()

## Söner ama elden çıkmaz: atılana kadar parmakların arasında durur.
func tukensin() -> void:
	if not iciliyor():
		return
	durum = BITIK
	cekiyor = false
	_basili = false
	atiliyor = false
	_giz = 0.0
	_kul_dok()
	_duman.yanik = false
	_isik.visible = false
	_olc()
	create_tween().tween_property(_kor_mz, "emission_energy_multiplier", 0.0, 0.8)
	tukendi.emit()

func _bitik(d: float) -> void:
	_giz = move_toward(_giz, 1.0 if gizle or elsiz else 0.0, d * 2.8)
	if _nefes > 0.0: # içindeki son dumanı verir
		_uf_t += d
		if _uf_t > TUTMA:
			_ufle(_nefes)
			_nefes = 0.0
			_uf_t = 0.0
	_el_k = move_toward(_el_k, 1.0, d * 3.0)
	if _el_k >= 1.0:
		_k = move_toward(_k, 1.0, d * 1.9)

func bitik_hazir() -> bool:
	return durum == BITIK and _k > 0.9 and _giz < 0.1

## Yerden alınan izmarit.
func bitik_al(kal: float) -> void:
	geri(kal, 0.0)
	_nefes = 0.0
	tukensin()

## İzmarit elden çıktı.
func birak() -> void:
	durum = YOK
	_nefes = 0.0
	_s.visible = false
	el.visible = false
	_el_k = 0.0

func _ufle(g: float) -> void:
	if _ses and is_instance_valid(_ses):
		_ses.stop()
	_ses = null
	_uf.amount_ratio = clampf(g / 1.1, 0.35, 1.0) * seyrek
	_bulut.amount_ratio = _uf.amount_ratio
	_uf.emitting = true
	_bulut.emitting = true
	Ses.efekt("nefes_ver", -7.0, randf_range(0.92, 1.05))
	await get_tree().create_timer(0.6 + g * 0.6, false).timeout
	if is_instance_valid(_uf):
		_uf.emitting = false
		_bulut.emitting = false

func _kul_dok() -> void:
	var p := Zerre.yap(self, _s.transform * (uc() + Vector3(0, 0, -0.006)), {"adet": 9, "omur": 1.1, "tek": true, "patlama": 0.95, "hiz": 0.05, "yayil": 60.0, "yon": Vector3.DOWN, "cekim": Vector3(0, -0.7, 0), "boy": 0.0042, "bulut": 0.0, "renk": Color(0.62, 0.60, 0.58, 0.95), "isik": 0.4, "yakin_a": 0.02, "yakin_b": 0.05})
	p.finished.connect(p.queue_free)
	_kul_boy = 0.0

## Paketten çıkar, dudağa koy, kibriti çak.
func yak() -> void:
	if durum != YOK:
		return
	durum = YAKILIYOR
	kalan = BOY
	_kul_boy = 0.0
	_nefes = 0.0
	_k = 0.0
	_bos = 0.0
	_uf_t = 0.0
	_kor.visible = false
	_isik.visible = false
	_s.visible = true
	_olc()
	el.hemen("sigara")
	var t := create_tween()
	_s.visible = true
	Ses.efekt("kagit", -20.0, 1.6)
	# el sigarayla birlikte aşağıdan gelir; durum YAKILIYOR iken sigara elde taşınır
	var tasi := func(k: float) -> void:
		var ag := _el_agizda()
		var uz := Transform3D(ag.basis.rotated(Vector3.RIGHT, -0.5), Vector3(0.24, -0.40, -0.16))
		el.visible = true
		el.transform = uz.interpolate_with(ag, k)
		_s.transform = (el.transform * _elde_yeri()).interpolate_with(_agiz(), smoothstep(0.75, 1.0, k))
	t.tween_method(tasi, 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.12)
	t.tween_method(func(k: float) -> void: el.transform = _el_agizda().interpolate_with(Transform3D(_el_agizda().basis, Vector3(0.26, -0.42, -0.10)), k), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	await t.finished
	if not is_inside_tree():
		return
	el.poz = "tut"
	el.hiz = 40.0
	await get_tree().create_timer(0.25, false).timeout
	_kibrit.visible = true
	Ses.efekt("kibrit", -4.0)
	var alev := [0.0]
	var getir := func(k: float) -> void:
		var hz := Vector3(0.50, -0.84, 0.20).normalized()
		var hy := Vector3(-0.3, 0.5, 0.8)
		hy = (hy - hz * hy.dot(hz)).normalized()
		var hb := Basis(hy.cross(hz), hy, hz)
		var uca: Vector3 = _agiz() * (uc() + Vector3(0.0, -0.007, -0.002)) # alev ucun hemen altında
		var cop := Basis.looking_at(Vector3(-0.72, 0.62, 0.10).normalized())
		var tutus: Vector3 = uca - cop * Vector3(0, 0, -0.043)
		var hd := Transform3D(hb, tutus - hb * el.nokta("tut_yer"))
		var bs := Transform3D(hb, Vector3(0.20, -0.36, -0.20))
		el.visible = true
		el.transform = bs.interpolate_with(hd, k)
		_kibrit.transform = Transform3D(cop, el.transform * el.nokta("tut_yer"))
		var ti := _z * 19.0
		_alev.position = _kibrit.transform * Vector3(0, 0, -0.045) + Vector3(0, 0.010, 0)
		_alev.scale = Vector3(1.0 + 0.10 * sin(ti), 1.0 + 0.16 * sin(ti * 0.7), 1.0) * maxf(alev[0], 0.01)
		_alev_isik.position = _alev.position
		_alev_isik.light_energy = alev[0] * (0.10 + 0.02 * sin(ti) * sin(ti * 0.37))
	_alev.visible = true
	t = create_tween()
	t.tween_method(getir, 0.0, 1.0, 0.75).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_method(func(x: float) -> void: alev[0] = x, 0.0, 1.0, 0.22).set_delay(0.12)
	t.tween_callback(func() -> void:
		Ses.efekt("nefes_cek", -8.0)
		Ses.efekt("kor_dongu", -6.0)
		_kor.visible = true
		_isik.visible = true
		_duman.yanik = true)
	t.tween_method(func(x: float) -> void:
		getir.call(1.0)
		_kor_mz.emission_energy_multiplier = 7.0 * x
		_isik.light_energy = 0.05 * x, 0.1, 1.0, 1.3)
	t.tween_callback(func() -> void: alev[0] = 0.0)
	t.tween_method(getir, 1.0, 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	await t.finished
	if not is_inside_tree():
		return
	_alev.visible = false
	_alev_isik.light_energy = 0.0
	_kibrit.visible = false
	el.visible = false
	el.hiz = 9.0
	el.hemen("sigara")
	_el_k = 0.0
	_kor_g = 0.6
	durum = AGIZDA
	_ufle(1.4)

func cek(b: bool) -> void:
	_basili = b
	if durum in [AGIZDA, ELDE] and not bekle:
		if b and _nefes == 0.0 and not atiliyor:
			_cek_t = 0.0
			cekiyor = true
		elif not b:
			cekiyor = false

## Dudakta sigara yok, son duman da çıkmış.
func agiz_bos() -> bool:
	return durum == YOK or (durum in [ELDE, BITIK] and _k > 0.85 and _nefes <= 0.0 and not _uf.emitting)

func iciliyor() -> bool:
	return durum in [AGIZDA, ELDE]

## Yere düşecek kopya: yarım kalan kâğıdı ve hâlâ yanan ucuyla. Ortası kendi başlangıcındadır.
func izmarit(kal := kalan) -> Node3D:
	var g := Node3D.new()
	var b := maxf(kal, 0.004)
	var o := (FILTRE + b) * 0.5
	_sil(YARICAP, FILTRE, _mz("b98048"), g).position.z = o - FILTRE * 0.5
	_sil(YARICAP * 0.98, b, _mz("d9d3c4"), g).position.z = o - FILTRE - b * 0.5
	var km := _kor_mz.duplicate() as StandardMaterial3D
	km.emission_energy_multiplier = 2.4
	var k := _sil(YARICAP, 0.0034, km, g)
	k.name = "kor"
	if kal <= DIP: # kâğıdın ucu is içinde
		_sil(YARICAP * 1.004, 0.0028, _mz("3a2c22"), g).position.z = -o + 0.0014
	k.position.z = -o - 0.0012
	for c: MeshInstance3D in g.get_children():
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return g

## Küllükten geri alınan yarım sigara: elde gelir.
func geri(kal: float, kul: float) -> void:
	kalan = kal
	_kul_boy = kul
	_nefes = 0.0
	_uf_t = 0.0
	_bos = 0.0
	_k = 1.0
	_el_k = 0.35
	_kor_g = 0.3
	cekiyor = false
	el.hiz = 9.0
	el.hemen("sigara")
	_kor.visible = true
	_isik.visible = true
	_s.visible = true
	_duman.yanik = true
	durum = ELDE
	_olc()

func tutus() -> Transform3D:
	return _s.global_transform

func sondur(_kendi := false) -> void:
	if not iciliyor():
		return
	durum = YOK
	cekiyor = false
	_nefes = 0.0
	atiliyor = false
	_duman.yanik = false
	_s.visible = false
	el.visible = false
	_el_k = 0.0
	bitti.emit()
