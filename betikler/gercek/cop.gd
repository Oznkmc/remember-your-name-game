class_name Cop
extends Node
## Tükenenler: boş şişeler ve izmaritler. Deniz nereye bakıyorsa oraya bırakılır, geri alınır, çöp sepetine atılır.
## Nerede kaldıkları user://daire_cop.json içindedir.

const SEPET := Vector3(1.87, 0, -1.02)
const SISE_COK := 20          ## ortalıkta duran en çok şişe; fazlasında en eskisi kalkar
const HACIM := 21             ## sepetin aldığı: şişe 3, izmarit 1 yer tutar
const ESKI := Transform3D(Basis(Vector3(0.6157, 0, -0.7880), Vector3(0.7880, 0, 0.6157), Vector3(0, -1, 0)), Vector3(1.41, 0.036, 0.80))
var k: Kullanim
var yol := "user://daire_cop.json"
var siseler: Array[Node3D] = []
var izmaritler: Array[Node3D] = []
var ic: Node3D                ## sepet
var kagit := true             ## içinde ilk günkü buruşuk kâğıtlar duruyor
var tasiyor := false          ## sepet elde
var _sepet_mesgul := false
var _al := 0.0
var _bas: Transform3D
var _in := 0.0
var _t := 0.0
var _dusen := []              ## pencereden atılanlar: [düğüm, hız, dönüş ekseni, sürtünme, cam mı]
var sepette := []             ## şişe türleri, eskiden yeniye
var sepette_iz := 0
var _icerik: Array[Node3D] = []
var _sira := 0
var _mesgul := false          ## izmarit yolda

func kur() -> void:
	ic = k.d.oynar["sepet"]
	(k.d.etkilesimler["d_sepet"] as Etkilesim).reparent(ic)
	if Oyun.test_modu:
		yol = "user://test_daire_cop_%d.json" % OS.get_process_id()
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(yol)) if FileAccess.file_exists(yol) else null
	if not v is Dictionary: # koltuğun yanındaki eski boş şişe
		v = {"sise": [["eski", "d"] + _dizi(ESKI)]}
	for a: Array in v.get("sise", []):
		if a.size() == 9:
			_sise_ekle(_sise_yap(a[0], _kok(a[1])), a[0], _yer(a))
	for a: Array in v.get("izmarit", []):
		if a.size() == 10:
			var n := k.sigara.izmarit(float(a[9]))
			(n.get_node("kor") as MeshInstance3D).material_override.emission_energy_multiplier = 0.0
			_kok(a[1]).add_child(n)
			n.transform = _yer(a)
			izmarit_ekle(n, float(a[9]), false)
	kagit = v.get("kagit", true)
	(ic.get_node("Kagit") as Node3D).visible = kagit
	var sy: Array = v.get("sepet_yer", [])
	if sy.size() == 9:
		ic.reparent(_kok(sy[1]))
		ic.transform = _yer(sy)
	for t: String in v.get("sepet", []):
		if not dolu():
			_sepete_sise(_sise_yap(t, ic), t)
	for i in mini(int(v.get("sepet_iz", 0)), HACIM - sepette.size() * 3):
		var n := k.sigara.izmarit(Sigara.DIP)
		(n.get_node("kor") as MeshInstance3D).material_override.emission_energy_multiplier = 0.0
		ic.add_child(n)
		_sepete_iz(n)

# --- kayıt: [tür, kök, x, y, z, dönüş x, y, z, w]
func _dizi(t: Transform3D) -> Array:
	var q := t.basis.get_rotation_quaternion()
	return [t.origin.x, t.origin.y, t.origin.z, q.x, q.y, q.z, q.w]

func _yer(a: Array) -> Transform3D:
	return Transform3D(Basis(Quaternion(a[5], a[6], a[7], a[8]).normalized()), Vector3(a[2], a[3], a[4]))

func _kok(ad: String) -> Node3D:
	var ko := k.d._koridor
	return {"k": ko, "b": ko.birinci, "a": ko._kabin}.get(ad, k.d)

func _kok_adi(n: Node) -> String:
	var ko := k.d._koridor
	return "k" if n == ko else "b" if n == ko.birinci else "a" if n == ko._kabin else "d"

func kaydet() -> void:
	var f := FileAccess.open(yol, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"sise": siseler.map(func(n: Node3D) -> Array: return [n.get_meta("tur"), _kok_adi(n.get_parent())] + _dizi(n.transform)),
			"izmarit": izmaritler.map(func(n: Node3D) -> Array: return ["iz", _kok_adi(n.get_parent())] + _dizi(n.transform) + [n.get_meta("kalan")]),
			"sepet": sepette, "sepet_iz": sepette_iz, "kagit": kagit,
			"sepet_yer": [] if tasiyor else ["sepet", _kok_adi(ic.get_parent())] + _dizi(ic.transform)}, "\t"))

# --- şişeler
func _sise_yap(tur: String, eb: Node3D) -> Node3D:
	var n: Node3D
	if tur == "eski":
		n = k.d.ayrinti._sise(Vector3.ZERO, Vector3.ZERO, 0.0, eb)
		n.set_meta("h", 0.292)
	else:
		n = k.d.ayrinti._icki(tur if DaireAyrinti.SISE.has(tur) else "bira", Vector3.ZERO, eb)
	n.set_meta("tur", tur)
	_bosalt(n)
	return n

func _bosalt(n: Node3D) -> void:
	for x: String in ["Sivi", "Kapak"]:
		if n.has_node(x):
			(n.get_node(x) as Node3D).visible = false
	for g in n.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED

func _sise_ekle(n: Node3D, tur: String, yer: Transform3D) -> void:
	n.set_meta("tur", tur)
	n.transform = yer
	var h: float = n.get_meta("h")
	_dugme(n, "Boş şişe", Vector3(0.085, h + 0.02, 0.085), Vector3(0, h * 0.5, 0), func() -> void: _sise_al(n))
	siseler.append(n)
	if siseler.size() > SISE_COK:
		_sil(siseler.pop_front())

func _dugme(n: Node3D, ad: String, boy: Vector3, y: Vector3, yap: Callable) -> void:
	_sira += 1
	var e := k.d.etkilesim("cop_%d" % _sira, ad, Vector3.ZERO, boy, "Eline al")
	e.reparent(n, false)
	e.position = y
	e.yap = yap
	n.set_meta("e", e)

func _sil(n: Node3D) -> void:
	_dugmesiz(n)
	n.queue_free()

func _dugmesiz(n: Node3D) -> void:
	var e: Etkilesim = n.get_meta("e")
	if k.d.oyuncu.hedef == e: # silinen şeye bakılı kalmasın
		k.d.oyuncu.hedef = null
		Arayuz.ipucu(null)
	k.d.etkilesimler.erase(e.dugum)
	n.remove_meta("e")
	e.collision_layer = 0
	e.queue_free()

func _sise_al(n: Node3D) -> void:
	if k.sol_dolu():
		return
	siseler.erase(n)
	_dugmesiz(n)
	k.sol.bos_al(n)

## Eldeki boş şişeyi bakılan yere koyar; sepete bakıyorsa atar.
func sise_koy() -> void:
	var s := k.sol
	if not s.bos():
		return
	if k.d.oyuncu.hedef == k.d.etkilesimler["d_sepet"]:
		sise_at()
		return
	var y: Variant = k.kulluk.birakilacak(0.030, s.n)
	if y == null:
		k.hatirlat("Buraya sığmaz", 2.0)
		return
	var g: Vector3 = k.d.oyuncu.global_position - (y as Vector3)
	var n := await s.bos_birak(Transform3D(Basis(Vector3.UP, atan2(-g.z, g.x)), y)) # etiketi Deniz'e döner
	var dy := n.global_transform
	n.reparent(k.d._koridor.taraf(dy.origin + Vector3(0, 0.05, 0)))
	_sise_ekle(n, _tur(n), n.transform)
	Ses.efekt_3b("bardak_koy", n, -8.0, false)
	kaydet()

func _tur(n: Node3D) -> String:
	return n.get_meta("tur", "bira")

func sise_at() -> void:
	var s := k.sol
	if not s.bos():
		return
	if dolu():
		dolu_de()
		return
	var ag := Transform3D(Basis(Vector3.BACK, 0.25), ic.global_position + Vector3(0, 0.36, 0))
	var n := await s.bos_birak(ag)
	n.reparent(ic)
	var bas := n.transform
	var tur := _tur(n)
	var son := _yuva()
	var t := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_method(func(x: float) -> void: n.transform = bas.interpolate_with(son, x), 0.0, 1.0, 0.20)
	await t.finished
	_bosalt(n)
	_sepete_sise(n, tur)
	Ses.efekt_3b("bardak_koy", ic, -3.0, false).pitch_scale = 0.72
	Ses.efekt_3b("kagit", ic, -10.0, false).pitch_scale = 0.8
	kaydet()

func hacim() -> int:
	return sepette.size() * 3 + sepette_iz

## Bir şişelik yer kalmadıysa doludur.
func dolu() -> bool:
	return hacim() + 3 > HACIM

func dolu_de() -> void:
	k.hatirlat("Çöp sepeti dolu. Pencereden boşaltabilirsin.", 4.0)
	Ses.efekt_3b("tik", ic, -12.0, false).pitch_scale = 0.6

## Sepette sıradaki yer: altısı kenara yaslı, biri ortada.
func _yuva() -> Transform3D:
	var i := sepette.size()
	var tb := 0.105 if kagit else 0.006
	if i == 6:
		return Transform3D(Basis(Vector3.RIGHT, 0.06), Vector3(0.0, tb + 0.02, 0.0))
	var a := i * TAU / 6.0 * 5.0 + 0.4 # komşu yuvalar art arda dolmasın
	var dis := Vector3(cos(a), 0, sin(a))
	return Transform3D(Basis(Vector3.UP.cross(dis).normalized(), 0.15) * Basis(Vector3.UP, i * 1.3), dis * 0.060 + Vector3(0, tb + 0.012 * (i % 3), 0))

func _sepete_sise(n: Node3D, tur: String) -> void:
	n.transform = _yuva()
	sepette.append(tur)
	_icerik.append(n)

# --- izmaritler
## Yerdeki izmaritler listesine girer; sonra elle alınabilir.
func izmarit_ekle(n: Node3D, kalan: float, yaz := true) -> void:
	n.set_meta("kalan", kalan)
	_dugme(n, "İzmarit", Vector3(0.09, 0.09, 0.09), Vector3.ZERO, func() -> void: _izmarit_al(n))
	izmaritler.append(n)
	if izmaritler.size() > Kullanim.YERDE_COK:
		_sil(izmaritler.pop_front())
	if yaz:
		kaydet()

func _izmarit_al(n: Node3D) -> void:
	if k.sigara.durum != Sigara.YOK:
		k.hatirlat("Elinde izmarit var" if k.sigara.durum == Sigara.BITIK else "Elinde sigara var", 2.5)
		return
	izmaritler.erase(n)
	var kal: float = n.get_meta("kalan")
	k.uzan("tut")
	k._uz_p = n.global_position
	await get_tree().create_timer(0.32, false).timeout
	_sil(n)
	k._uz_t = -1.0
	k.el.visible = false
	k.sigara.bitik_al(kal)
	k.hatirlat("X: at", 4.0)
	kaydet()

func _izmarit_yap() -> Node3D:
	var s := k.sigara
	var n := s.izmarit()
	(n.get_node("kor") as MeshInstance3D).material_override.emission_energy_multiplier = 0.0
	n.set_meta("kalan", s.kalan)
	k.d.add_child(n)
	n.global_transform = s.tutus().translated_local(Vector3(0, 0, -(Sigara.FILTRE + s.kalan) * 0.5))
	s.birak()
	return n

## Biten izmariti bakılan yere atar: sepete, küllüğe ya da yere.
func izmarit_at() -> void:
	var o := k.d.oyuncu
	if _mesgul or not k.sigara.bitik_hazir() or o.kilitli:
		return
	var h := o.hedef
	if k.kulluk.elde or h == k.kulluk.e:
		_mesgul = true
		var n := _izmarit_yap()
		await _dus(n, k.kulluk.to_global(Vector3(0, 0.035, 0)), 0.26, 0.05)
		n.queue_free()
		Ses.efekt_3b("raptiye", k.kulluk, -24.0, false, 4.0).pitch_scale = 1.4
		k.kulluk.izmarit_al()
		_mesgul = false
		return
	if h == k.d.etkilesimler["d_sepet"]:
		if dolu():
			dolu_de()
		else:
			_izmarit_sepete()
		return
	if h and h.dugum in ["k_kova", "wb_klozet"]:
		k.sigara_sondur()
		return
	_mesgul = true
	var y := _bakilan()
	var n := _izmarit_yap()
	var kal: float = n.get_meta("kalan")
	n.reparent(k.d._koridor.taraf(y + Vector3(0, 0.05, 0)))
	await _dus(n, y, 0.22 + 0.10 * n.global_position.distance_to(y), 0.10)
	Ses.efekt_3b("raptiye", n, -26.0, false, 4.0).pitch_scale = 1.5
	# küçük bir sekme
	var p := n.global_position
	var b := n.global_basis.get_rotation_quaternion()
	var t := create_tween()
	t.tween_method(func(x: float) -> void:
		n.global_position = p + Vector3(0, 0.016 * 4.0 * x * (1.0 - x), 0)
		n.global_basis = Basis(b * Quaternion(Vector3.BACK, x * 7.0)), 0.0, 1.0, 0.22)
	await t.finished
	izmarit_ekle(n, kal)
	_mesgul = false

func _izmarit_sepete() -> void:
	_mesgul = true
	var n := _izmarit_yap()
	n.reparent(ic)
	await _dus(n, ic.to_global(Vector3(0, 0.20, 0)), 0.30, 0.10)
	_sepete_iz(n)
	Ses.efekt_3b("kagit", ic, -17.0, false).pitch_scale = 1.7
	kaydet()
	_mesgul = false

## Yanan sigara sepeti tutuşturmasın: önce kenarında söner, sonra düşer.
func sigara_at() -> void:
	if dolu():
		dolu_de()
		return
	if _mesgul or not await k.sigara_ele():
		return
	Ses.efekt("kor_dongu", -4.0, 0.7)
	k.sigara.tukensin()
	await get_tree().create_timer(0.45, false).timeout
	if k.sigara.durum == Sigara.BITIK:
		_izmarit_sepete()

func _sepete_iz(n: Node3D) -> void:
	var i := sepette_iz
	var a := i * 2.4
	n.position = Vector3(cos(a), 0, sin(a)) * (0.020 + 0.055 * fmod(i * 0.618, 1.0)) + Vector3(0, (0.142 if kagit else 0.010) + 0.006 * floorf(i / 6.0), 0)
	n.rotation = Vector3(0.25 * sin(i * 2.0), a * 1.7, 0)
	sepette_iz += 1
	_icerik.append(n)

func _dus(n: Node3D, son: Vector3, sure: float, kavis: float) -> void:
	var p := n.global_position
	var b := n.global_basis.get_rotation_quaternion()
	var c := Quaternion(Vector3.UP, randf() * TAU)
	var t := create_tween()
	t.tween_method(func(x: float) -> void:
		n.global_position = p.lerp(son, x) + Vector3(0, kavis * 4.0 * x * (1.0 - x), 0)
		n.global_basis = Basis(Quaternion(Vector3.RIGHT, 6.0 * x * (1.0 - x)) * b.slerp(c, x)), 0.0, 1.0, sure)
	await t.finished

## Göz hizasındaki ilk yüzey; duvara bakıyorsa duvarın dibi.
func _bakilan() -> Vector3:
	var o := k.d.oyuncu
	var g := o.kamera.global_position
	var y := -o.kamera.global_basis.z
	var v := o.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(g, g + y * 2.6, 1, [o.get_rid()]))
	var p := g + y * 1.4
	if not v.is_empty():
		p = v["position"]
		if v["normal"].y < 0.7:
			p += (v["normal"] as Vector3) * 0.06
	var ust := minf(p.y + 0.10, g.y - 0.10)
	var en := k.kulluk.yuzey(k.kulluk._yakin_aglar(p, ust), Vector3(p.x, ust, p.z))
	if en < -100.0:
		return k._atilacak_yer() + Vector3(0, 0.0045, 0)
	return Vector3(p.x, en + 0.0042, p.z)

# --- sepeti taşımak, pencereden boşaltmak
func sepet_al() -> void:
	if tasiyor or _sepet_mesgul or k.sol_dolu():
		if k.kulluk.elde:
			k.hatirlat("Sol elin dolu", 2.5)
		return
	_sepet_mesgul = true
	tasiyor = true
	k.sol.mesgul = true
	_bas = ic.global_transform
	ic.reparent(k.d.oyuncu)
	(k.d.etkilesimler["d_sepet"] as Etkilesim).kosul = ""
	k.sol.el.hemen("tut")
	Ses.efekt_3b("tik", ic, -12.0, false).pitch_scale = 0.7
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_al", 1.0, 0.8)
	await t.finished
	_sepet_mesgul = false
	k.hatirlat("Sağ tık: bırak    Açık pencerede E: boşalt", 6.0)

func sepet_birak() -> void:
	if not tasiyor or _sepet_mesgul:
		return
	var y: Variant = k.kulluk.birakilacak(0.100, ic)
	if y == null:
		k.hatirlat("Buraya sığmaz", 2.0)
		return
	_sepet_mesgul = true
	_bas = Transform3D(Basis(Vector3.UP, k.d.oyuncu._yaw), y)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_al", 0.0, 0.8)
	await t.finished
	ic.reparent(k.d._koridor.taraf(_bas.origin + Vector3(0, 0.05, 0)))
	ic.global_transform = _bas
	tasiyor = false
	_sepet_mesgul = false
	k.sol.mesgul = false
	k.sol.el_cek()
	(k.d.etkilesimler["d_sepet"] as Etkilesim).kosul = null
	Ses.efekt_3b("bardak_koy", ic, -12.0, false).pitch_scale = 0.55
	kaydet()

func pencereye_yakin() -> bool:
	var p := k.d.oyuncu.kamera.global_position
	if p.z < -1.95 and absf(p.x - Daire.PX - 0.45) < 0.85:
		return true
	k.hatirlat("Pencereye yaklaş", 2.5)
	return false

## Sepeti pencereden uzatıp ters çevirir; içindeki ne varsa sokağa gider.
func bosalt() -> void:
	if not tasiyor or _sepet_mesgul or not pencereye_yakin():
		return
	if hacim() == 0 and not kagit:
		k.hatirlat("Sepet zaten boş", 2.5)
		return
	_sepet_mesgul = true
	var x := clampf(k.d.oyuncu.global_position.x, Daire.PX + 0.32, Daire.PX + 0.58)
	_bas = Transform3D(Basis.IDENTITY, Vector3(x, 1.32, -2.86))
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_al", 0.0, 0.75)
	await t.finished
	var b0 := _bas
	var b1 := Transform3D(Basis(Vector3.RIGHT, -2.25), Vector3(x, 1.50, -3.00))
	var dondur := func(v: float) -> void: _bas = b0.interpolate_with(b1, v)
	t = create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_method(dondur, 0.0, 1.0, 0.60)
	await get_tree().create_timer(0.42, false).timeout
	_dok()
	await t.finished
	for i in 2: # dibine vurup silkeler
		t = create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_method(dondur, 1.0, 0.90, 0.10)
		t.tween_method(dondur, 0.90, 1.0, 0.08)
		await t.finished
		Ses.efekt_3b("tik", ic, -10.0, false).pitch_scale = 0.6
	t = create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_method(dondur, 1.0, 0.0, 0.50)
	t.tween_property(self, "_al", 1.0, 0.75)
	await t.finished
	_sepet_mesgul = false
	k.hatirlat("Sağ tık: sepeti bırak", 5.0)
	kaydet()

func _dok() -> void:
	var l: Array = _icerik.duplicate()
	if kagit:
		for n: Node3D in ic.get_node("Kagit").get_children():
			var y: Node3D = n.duplicate()
			ic.add_child(y)
			y.set_meta("kagit", true)
			l.append(y)
	for n: Node3D in l:
		n.reparent(k.d)
		var kg := n.has_meta("kagit")
		_dusen.append([n, Vector3(randf_range(-0.35, 0.35), randf_range(-0.6, 0.3), randf_range(-1.5, -0.7)), Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized() * randf_range(2.0, 7.0), 1.6 if kg else 0.05, n.has_meta("tur")])
	_icerik.clear()
	sepette.clear()
	sepette_iz = 0
	kagit = false
	(ic.get_node("Kagit") as Node3D).visible = false
	Ses.efekt_3b("kagit", ic, -5.0, false).pitch_scale = 0.8
	kaydet()

func _dusur(dt: float) -> void:
	var kir := 0
	for a: Array in _dusen.duplicate():
		var n: Node3D = a[0]
		a[1] += (Vector3(0, -9.8, 0) - (a[1] as Vector3) * a[3]) * dt
		n.global_position += a[1] * dt
		n.rotate((a[2] as Vector3).normalized(), (a[2] as Vector3).length() * dt)
		if n.global_position.y < Daire.SOKAK + 0.15:
			if a[4] and kir < 2:
				kir += 1
				var y := Node3D.new() # ses düştüğü yerden gelsin
				k.d.add_child(y)
				y.global_position = n.global_position
				Ses.efekt_3b("cam_kir", y, -5.0, false, 60.0).pitch_scale = randf_range(0.82, 1.15)
				get_tree().create_timer(3.0, false).timeout.connect(y.queue_free)
			n.queue_free()
			_dusen.erase(a)

func _process(dt: float) -> void:
	_t += dt
	if not _dusen.is_empty():
		_dusur(dt)
	if tasiyor:
		_tasi(dt)
	var pn: Etkilesim = k.d.etkilesimler["x_pencere"]
	var pe := "Aç" if not k.pencere_acik else "Boşalt" if tasiyor else "Kapat"
	if pe != pn.eylem:
		pn.eylem = pe
		if k.d.oyuncu.hedef == pn:
			Arayuz.ipucu(pn)
	var e: Etkilesim = k.d.etkilesimler["d_sepet"]
	var s := k.sigara
	var ey := "Eline al"
	if k.sol.bos():
		ey = "Şişeyi at"
	elif not dolu() and s.durum == Sigara.BITIK:
		ey = "İzmariti at"
	elif not dolu() and s.iciliyor():
		ey = "Sigarayı söndür, at"
	elif okunur():
		ey = "Birini aç"
	var et := "Çöp sepeti (dolu)" if dolu() else "Çöp sepeti"
	if ey != e.eylem or et != e.etiket:
		e.eylem = ey
		e.etiket = et
		if k.d.oyuncu.hedef == e:
			Arayuz.ipucu(e)

## Kâğıtlardan biri daha açılıp okunmadı.
func okunur() -> bool:
	return kagit and hacim() == 0 and not k._dendi.has("d_sepet")

func _tasi(dt: float) -> void:
	var o := k.d.oyuncu
	var kam := o.kamera.global_transform
	_in = move_toward(_in, 1.0 if k.el_iste() else 0.0, dt * 2.5)
	var h := Transform3D(Basis(Vector3.UP, o._yaw), kam * (Vector3(-0.17 + 0.003 * sin(_t * 0.9), -0.43 + 0.004 * sin(_t * 1.25), -0.50) - Vector3(0, 0.6 * smoothstep(0.0, 1.0, _in), 0)))
	ic.global_transform = _bas.interpolate_with(h, smoothstep(0.0, 1.0, _al))
	# sol el kenarından tutar
	var el := k.sol.el
	var p := kam.affine_inverse() * (ic.global_transform * (Basis(Vector3.UP, o._yaw - ic.global_rotation.y if _al > 0.5 else 0.0) * Vector3(-0.120, 0.290, 0.055)))
	var z := Vector3(-0.52, -0.62, 0.58).normalized()
	var y := Vector3(-0.35, 0.10, 0.94)
	y = (y - z * y.dot(z)).normalized()
	var b := Basis(y.cross(z), y, z)
	el.transform = Transform3D(b, p - b * el.nokta("tut_yer"))
	el.visible = _in < 0.95

## Sepetin düğmesi; kâğıt açılacaksa false.
func sepet() -> bool:
	if k.sol.bos():
		sise_at()
	elif not dolu() and k.sigara.durum == Sigara.BITIK:
		izmarit_at()
	elif not dolu() and k.sigara.iciliyor():
		sigara_at()
	elif okunur():
		return false
	else:
		sepet_al()
	return true
