class_name Eldeki
extends Node
## Sol el: içki şişesi, bardak ve lokma burada tutulur. Sağ el sigaranındır.
## Ağza aynı anda yalnız biri gider; şişe kalkmadan sigara sağ ele iner, sigara çekilirken şişe sol elde bekler.

var k: Kullanim
var el: GercekEl
var n: Node3D                 ## eldeki şişe; boşsa null
var mesgul := false           ## el ya da şişe yolda
var id := ""
var _e: Etkilesim
var _ilk: Transform3D         ## alındığı yer (dünya)
var _dolapta := false
var _boy := 0.2
var _bas: Transform3D         ## yolun dünyadaki ucu
var _al := 0.0                ## 0 dünyadaki yerinde, 1 elde
var _bak := 0.0               ## etiketine bakıyor
var _dik := 0.0               ## 1 ağızda
var _in := 0.0                ## 1 görüntünün altında
var _uz := 0.0                ## el ne kadar gelmiş
var _t := 0.0
var _birakti: Callable        ## şişe bitince (true) ya da yerine konunca (false)
var _yudumla: Callable        ## bir yudum: kalan oranı döndürür
var _kalan := 1.0
var _bos := false             ## eldeki şişe bitti, artık çöp
const DON := -PI * 0.5        ## etiket yüze bakar

func _ready() -> void:
	el = GercekEl.new(true)
	k.d.oyuncu.kamera.add_child(el)
	el.hemen("kavra")

## Kamera uzayında şişe (etiket dönüşü hariç).
func _sise() -> Transform3D:
	var e := smoothstep(0.0, 1.0, _dik)
	var b := Basis(Vector3.RIGHT, lerpf(0.10, 1.86, e)) * Basis(Vector3.BACK, lerpf(0.10, 0.0, maxf(e, _bak)))
	var agiz := Vector3(-0.185 + 0.003 * sin(_t * 0.9), -0.075 + 0.004 * sin(_t * 1.25), -0.40).lerp(Vector3(-0.02, -0.10 + _boy * 0.5, -0.34), smoothstep(0.0, 1.0, _bak))
	agiz = agiz.lerp(Vector3(0.0, -0.062, -0.075), e)
	return Transform3D(b, agiz - b * Vector3(0, _boy, 0) - Vector3(0, 0.42, -0.06) * smoothstep(0.0, 1.0, _in))

## Şişeyi yanından kavrayan el.
func _kavra(s: Transform3D) -> Transform3D:
	var y := Vector3(-0.90, 0.0, 0.42).normalized()
	var z := Vector3(-0.30, -0.42, 0.86)
	z = (z - y * z.dot(y)).normalized()
	var b := s.basis.orthonormalized() * Basis(y.cross(z), y, z)
	return Transform3D(b, s * Vector3(0, _boy * 0.36, 0) - b * Vector3(0.0, -0.052, -0.088))

func _process(dt: float) -> void:
	_t += dt
	if n == null:
		return
	if _bos and not mesgul: # iki el de gerekince boş şişe aşağıda bekler
		_in = move_toward(_in, 1.0 if k.el_iste() else 0.0, dt * 2.5)
	var kam := k.d.oyuncu.kamera.global_transform
	var s := _sise()
	n.global_transform = _bas.interpolate_with(kam * s * Transform3D(Basis(Vector3.UP, DON), Vector3.ZERO), smoothstep(0.0, 1.0, _al))
	# el şişenin üstünde kalır, kolun açısı kameraya göre durur
	s.origin = (kam.affine_inverse() * n.global_transform).origin
	var h := _kavra(s)
	h.origin = Vector3(-0.30, -0.55, 0.0).lerp(h.origin, smoothstep(0.0, 1.0, _uz))
	el.transform = h
	el.visible = _uz > 0.02

func _tw(oz: String, v: float, sure: float) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, oz, v, sure)
	await t.finished

## Sigara ağızdan çekilip sağ ele inene kadar bekler.
func agiz_bosalsin(b: bool) -> void:
	k.sigara.bekle = b
	while b and not k.sigara.agiz_bos():
		await get_tree().process_frame

func al(sise: Node3D, e: Etkilesim, kim: String, kalan: float, yudum: Callable, birakti: Callable) -> void:
	if mesgul:
		return
	mesgul = true
	if n:
		await _koy()
	_ilk = sise.global_transform
	_bas = _ilk
	_boy = sise.get_meta("h")
	_kalan = kalan
	_yudumla = yudum
	_birakti = birakti
	_dolapta = kim in Kullanim.BUZ_IC
	_e = e
	id = kim
	_al = 0.0
	_bak = 1.0
	_dik = 0.0
	_in = 0.0
	_uz = 0.0
	_bos = false
	n = sise
	e.kosul = ""
	el.hemen("kavra")
	await _tw("_uz", 1.0, 0.42)
	Ses.efekt("bardak_koy", -15.0, 1.3)
	await _tw("_al", 1.0, 0.85)
	var kp := n.get_node("Kapak") as Node3D
	if kp.visible:
		await get_tree().create_timer(0.6, false).timeout
		kp.visible = false
		Ses.efekt("kapak", -7.0)
	await get_tree().create_timer(0.4, false).timeout
	await _ic()
	mesgul = false
	k.soyle(id, _e)
	if bos():
		k.hatirlat(BIRAK_YAZI, 7.0)
	elif n:
		k.hatirlat("Sol tık: yudumla    Sağ tık: yerine koy", 7.0)

func yudum() -> void:
	if n == null or mesgul:
		return
	mesgul = true
	await _ic()
	mesgul = false
	if bos():
		k.hatirlat(BIRAK_YAZI, 7.0)

func _ic() -> void:
	await agiz_bosalsin(true)
	await _tw("_dik", 1.0, 0.75)
	Ses.efekt("yudum", -8.0, randf_range(0.95, 1.05))
	var once := _kalan
	_kalan = _yudumla.call()
	var sv := n.get_node("Sivi") as Node3D
	var t := create_tween()
	t.tween_method(func(v: float) -> void: sv.scale.y = maxf(v, 0.001), once, _kalan, 1.7)
	await t.finished
	sv.visible = _kalan > 0.01
	_tw("_bak", 0.0, 0.6)
	await _tw("_dik", 0.0, 0.7)
	k.sigara.bekle = false
	if _kalan <= 0.01: # biten şişe elinde kalır; nereye koyacağına oyuncu karar verir
		_bos = true
		n.set_meta("tur", id.trim_prefix("d_"))
		_e.kosul = null
		_birakti.call(true)

const BIRAK_YAZI := "Sağ tık: baktığın yere bırak"

func bos() -> bool:
	return n != null and _bos and not mesgul

## Ortada duran boş şişeyi eline alır.
func bos_al(sise: Node3D) -> void:
	mesgul = true
	_bas = sise.global_transform
	_boy = sise.get_meta("h")
	_kalan = 0.0
	_bos = true
	_al = 0.0
	_bak = 0.0
	_dik = 0.0
	_in = 0.0
	_uz = 0.0
	n = sise
	el.hemen("kavra")
	await _tw("_uz", 1.0, 0.35)
	Ses.efekt("bardak_koy", -17.0, 1.3)
	await _tw("_al", 1.0, 0.65)
	mesgul = false
	k.hatirlat(BIRAK_YAZI, 5.0)

## Boş şişeyi verilen yere götürüp elden çıkarır.
func bos_birak(yer: Transform3D) -> Node3D:
	mesgul = true
	k.hatirlat("", 0.0)
	_bas = yer
	await _tw("_al", 0.0, 0.70)
	var s := n
	s.global_transform = yer
	n = null
	_bos = false
	mesgul = false
	el_cek()
	return s

## Dolu şişeyi yerine koyar. Boş şişeye dokunmaz, onu oyuncu bırakır.
func birak() -> void:
	if n == null or mesgul or _bos:
		return
	mesgul = true
	await _koy()
	mesgul = false

## Yakınsa yerine uzanır; uzaksa ya da dolap kapalıysa el görüntüden iner, şişe yerine döner.
func _koy() -> void:
	var son := _ilk
	var kam := k.d.oyuncu.kamera
	var yakin := kam.global_position.distance_to(son.origin) < 2.0 and -kam.global_basis.z.dot((son.origin - kam.global_position).normalized()) > 0.35
	if _dolapta and not k.acik.get("d_buzdolabi", false):
		yakin = false
	if yakin:
		_bas = son
		await _tw("_al", 0.0, 0.95)
		Ses.efekt_3b("bardak_koy", n, -8.0, false)
	else:
		await _tw("_in", 1.0, 0.5)
	n.global_transform = son
	n = null
	_e.kosul = null
	_birakti.call(false)
	el_cek()

func el_cek() -> void:
	var y := el.transform
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		if n == null:
			el.transform = Transform3D(y.basis, y.origin + Vector3(-0.08, -0.40, 0.12) * v), 0.0, 1.0, 0.35)
	t.tween_callback(func() -> void: el.visible = n != null)

## Lokmayı sol elin parmak ucuyla ağza götürür.
func lokma(l: Node3D) -> void:
	mesgul = true
	if n:
		await _koy()
		await get_tree().create_timer(0.35, false).timeout
	var ilk := l.global_transform
	var olc := ilk.basis.get_scale()
	var kam := k.d.oyuncu.kamera
	k.sigara.bekle = true
	el.hemen("tut")
	var tasi := func(v: float, gel: float) -> void:
		l.global_transform = ilk.interpolate_with(kam.global_transform * Transform3D(Basis.from_scale(olc), Vector3(0, -0.078, -0.105)), smoothstep(0.0, 1.0, v))
		var p := kam.to_local(l.global_position)
		var z := Vector3(-0.52, -0.80, 0.30).normalized()
		var y := Vector3(-0.35, 0.10, 0.94)
		y = (y - z * y.dot(z)).normalized()
		var b := Basis(y.cross(z), y, z)
		var h := p - b * el.nokta("tut_yer")
		el.transform = Transform3D(b, Vector3(-0.30, -0.55, 0.0).lerp(h, smoothstep(0.0, 1.0, gel)))
		el.visible = true
	var t := create_tween()
	t.tween_method(func(g: float) -> void: tasi.call(0.0, g), 0.0, 1.0, 0.40)
	t.tween_method(func(v: float) -> void: tasi.call(v, 1.0), 0.0, 0.72, 0.65)
	await t.finished
	while not k.sigara.agiz_bos():
		tasi.call(0.72, 1.0)
		await get_tree().process_frame
	t = create_tween()
	t.tween_method(func(v: float) -> void: tasi.call(v, 1.0), 0.72, 1.0, 0.30)
	await t.finished
	l.visible = false
	el_cek()
	Ses.efekt("cigne", -9.0, randf_range(0.94, 1.06))
	await get_tree().create_timer(1.6, false).timeout
	k.sigara.bekle = false
	mesgul = false
