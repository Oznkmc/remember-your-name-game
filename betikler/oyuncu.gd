class_name Oyuncu
extends CharacterBody3D
## Birinci şahıs Deniz. Aşağı bakınca seçilen kıyafetini görür.

const GOZ_YUKSEKLIGI := 1.66
var kamera := Camera3D.new()
var sarhos := 0.0                ## 0 ayık, 1 çok içmiş
var beden: KarakterModeli
var kilitli := false
var zemin_sesi := "tas"
var hedef: Etkilesim
var _ray := RayCast3D.new()
var _yaw := 0.0
var _pitch := 0.0
var _egik := 0.0
var _zaman := 0.0
var _bak: Variant = null
var _egil: Variant = null
var _egil_son := Vector3.ZERO
var _egil_k := 0.0
var oturuyor := false    ## bir yere oturmuş ya da uzanmış: bakar, uzanır, yürüyemez
var _koltuk := Vector3.ZERO
var _on := 0.0
var _sinir := PI
var fare_payi := 1.0     ## dürbünle bakarken fare ağırlaşır
var _don_tw: Tween
var _yakalandi := 0.0   ## farenin yakalanmasından beri geçen süre

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	var s := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.27
	c.height = 1.75
	s.shape = c
	s.position.y = 0.88
	add_child(s)
	kamera.fov = 72
	kamera.near = 0.04
	kamera.cull_mask = 0xFFFFF & ~4
	kamera.position.y = GOZ_YUKSEKLIGI
	add_child(kamera)
	kamera.make_current()
	_ray.target_position = Vector3(0, 0, -2.6)
	_ray.collision_mask = 3
	kamera.add_child(_ray)
	beden_kur(KarakterModeli.new())
	_yaw = rotation.y

## Bedeni takar; varsa eskisini çıkarır.
func beden_kur(b: KarakterModeli) -> void:
	if beden:
		beden.queue_free()
	beden = b
	b.birinci = true
	add_child(b)
	b.rotation.y = PI
	b.position.z = 0.17
	b.basi_gizle()
	b.adim_atti.connect(_adim_sesi)

func yonel(derece: float, egim := 0.0) -> void:
	_yaw = deg_to_rad(derece)
	_pitch = deg_to_rad(egim)

## Konuşurken bakılacak nokta; null bırakınca serbest.
func bak(nokta: Variant) -> void:
	_bak = nokta

## Bedeni yerinde bırakıp başı bir noktaya uzatır (pencereden bakmak gibi); null geri çeker.
func egil(yer: Variant) -> void:
	if yer == null and oturuyor:
		yer = _koltuk
	_egil = yer
	if yer != null:
		_egil_son = yer

## Oturur ya da uzanır: göz bu noktaya iner, bakış öne göre sınırlıdır (derece). Beden durduğu yerde kalır.
func otur(goz: Vector3, derece: float, egim := 0.0, sinir := 115.0) -> void:
	oturuyor = true
	_koltuk = goz
	_sinir = deg_to_rad(sinir)
	_on = _yaw + angle_difference(_yaw, deg_to_rad(derece))
	egil(goz)
	if _don_tw:
		_don_tw.kill()
	_don_tw = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_don_tw.tween_property(self, "_yaw", _on, 0.9)
	_don_tw.tween_property(self, "_pitch", deg_to_rad(egim), 0.9)

func kalk() -> void:
	oturuyor = false
	egil(null)

func _unhandled_input(o: InputEvent) -> void:
	if kilitli or Arayuz.mesgul():
		return
	if o is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and _yakalandi > 0.12: # yakalanma anındaki sıçramayı yut
		var h: float = 0.0021 * Oyun.ayar["fare"] * fare_payi
		_yaw -= o.relative.x * h
		_pitch = clampf(_pitch - o.relative.y * h, -1.35, 1.4)
		if oturuyor:
			_yaw = clampf(_yaw, _on - _sinir, _on + _sinir)
	elif o.is_action_pressed("kullan") and hedef:
		get_viewport().set_input_as_handled()
		_uzan(hedef)
		hedef.kullan()

## Elini baktığı şeye uzatır, sonra çeker.
func _uzan(e: Etkilesim) -> void:
	if e.kisi:
		return
	beden.uzan_yer = _ray.get_collision_point() + kamera.global_basis.x * 0.06 - Vector3(0, 0.05, 0)
	get_tree().create_timer(0.75, false).timeout.connect(func() -> void: beden.uzan_yer = null)

func _adim_sesi() -> void:
	var v := Vector2(velocity.x, velocity.z).length()
	if v > 0.35:
		Ses.efekt("adim_%s%d" % [zemin_sesi, randi() % 4], -13.0 if v < 2.8 else -9.0, randf_range(0.92, 1.08))

func _physics_process(d: float) -> void:
	var serbest := not kilitli and not oturuyor and _egil_k <= 0.0 and not Arayuz.mesgul()
	var y := Vector2.ZERO
	if serbest:
		y = Input.get_vector("sol", "sag", "ileri", "geri")
	var hiz := 3.6 if Input.is_action_pressed("kos") else 2.1
	var yon := Basis(Vector3.UP, _yaw) * Vector3(y.x, 0, y.y) * hiz
	velocity.x = lerpf(velocity.x, yon.x, 1.0 - exp(-11.0 * d))
	velocity.z = lerpf(velocity.z, yon.z, 1.0 - exp(-11.0 * d))
	velocity.y = 0.0 if is_on_floor() else velocity.y - 9.8 * d
	move_and_slide()
	var v := Vector2(velocity.x, velocity.z).length()
	beden.eylem = "yuru" if v > 0.35 else "dur"

func _process(d: float) -> void:
	_yakalandi = _yakalandi + d if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else 0.0
	if _bak != null:
		var g: Vector3 = (_bak as Vector3) - kamera.global_position
		_yaw = lerp_angle(_yaw, atan2(-g.x, -g.z), 1.0 - exp(-4.0 * d))
		_pitch = lerpf(_pitch, atan2(g.y, Vector2(g.x, g.z).length()), 1.0 - exp(-4.0 * d))
	rotation.y = _yaw
	# baş, bedenin adımlarıyla aynı anda iner kalkar; dururken nefes alır
	_zaman += d
	var v := clampf(Vector2(velocity.x, velocity.z).length() / 2.1, 0.0, 1.5)
	var a := TAU * beden._faz
	_egik = lerpf(_egik, -(global_basis.inverse() * velocity).x * 0.0035, 1.0 - exp(-6.0 * d))
	kamera.rotation = Vector3(_pitch + 0.0022 * v * cos(2.0 * a), 0, _egik + 0.0032 * sin(a + 0.3) * v)
	if sarhos > 0.001: # içkiden sonra baş ağır ağır döner
		kamera.rotation += Vector3(0.016 * sin(_zaman * 0.83), 0.022 * sin(_zaman * 0.57 + 1.0), 0.040 * sin(_zaman * 0.69)) * sarhos
	kamera.position.y = GOZ_YUKSEKLIGI + 0.017 * v * cos(2.0 * (a - TAU * 0.31)) + 0.004 * sin(_zaman * 1.35) * (1.0 - minf(v, 1.0))
	kamera.position.x = 0.010 * v * sin(a + 0.2)
	kamera.position.z = 0.0
	_egil_k = move_toward(_egil_k, 1.0 if _egil != null else 0.0, d * 1.1)
	if _egil_k > 0.0:
		kamera.global_position = kamera.global_position.lerp(_egil_son, smoothstep(0.0, 1.0, _egil_k))
	var yeni: Etkilesim = null
	if not kilitli and not Arayuz.mesgul() and _ray.enabled:
		var c := _ray.get_collider()
		if c is Etkilesim and c.acik():
			yeni = c
	if yeni != hedef:
		hedef = yeni
		Arayuz.ipucu(hedef)
