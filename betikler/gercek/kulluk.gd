class_name Kulluk
extends Node3D
## Taşınabilir küllük. Sol elde taşınır, bakılan düz yere bırakılır, orada kalır (user://daire_kulluk.json).
## Model: Vintage Metal Ashtray, mattyu, CC BY 4.0 (araclar/kulluk_model.py hazırlar).
## Kenarına konan sigara kendi kendine yanar, külü uzar, bitince izmariti içine düşer.

const YER := Vector3(Daire.PX - 0.34, 0.792, -1.48)
const R := 0.068
const YANMA := 180.0          ## bütün bir sigaranın kenarda tükenme süresi
const COK := 16
var k: Kullanim
var yol := "user://daire_kulluk.json"
var elde := false
var mesgul := false
var izmarit := 0
var e: Etkilesim
var yanan: Node3D             ## kenarda yanan sigara
var kalan := 0.0
var duman: DumanTeli
var _kagit: MeshInstance3D
var _kul: MeshInstance3D
var _kor: MeshInstance3D
var _kor_mz: StandardMaterial3D
var _kul_boy := 0.0
var _al := 0.0                ## 0 yerinde, 1 elde
var _bas: Transform3D
var _in := 0.0
var _t := 0.0
var _aglar := {}
var _mz: StandardMaterial3D

func kur(kk: Kullanim) -> void:
	k = kk
	var d := k.d
	_mz = StandardMaterial3D.new()
	_mz.albedo_texture = preload("res://gorsel/kulluk_renk.png")
	_mz.normal_enabled = true
	_mz.normal_texture = preload("res://gorsel/kulluk_nor.png")
	_mz.metallic = 1.0
	_mz.metallic_texture = preload("res://gorsel/kulluk_orm.png")
	_mz.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	_mz.roughness_texture = _mz.metallic_texture
	_mz.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	d.koy(preload("res://modeller/kulluk/kulluk.obj"), Vector3.ZERO, _mz, self) # içindeki beş izmarit modelin kendisinde
	duman = DumanTeli.new()
	add_child(duman)
	if Oyun.test_modu:
		yol = "user://test_daire_kulluk_%d.json" % OS.get_process_id() # yan yana koşan sınamalar karışmasın
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(yol)) if FileAccess.file_exists(yol) else null
	var dis := false
	position = YER
	if v is Dictionary:
		var y: Array = v.get("yer", [YER.x, YER.y, YER.z])
		position = Vector3(y[0], y[1], y[2])
		rotation.y = v.get("yon", 0.0)
		dis = v.get("koridor", false)
		for i in mini(int(v.get("izmarit", 0)), COK):
			izmarit += 1
			_ekle_izmarit(izmarit)
	(d as Node3D if not dis else (d._koridor.birinci if position.y < -1.75 else d._koridor as Node3D)).add_child(self)
	if get_parent() == d._koridor.birinci:
		position.y += DaireKoridor.KAT_BOY
	for n in find_children("*", "GeometryInstance3D", true, false):
		(n as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED

func kaydet() -> void:
	var f := FileAccess.open(yol, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"yer": [global_position.x, global_position.y, global_position.z], "yon": rotation.y, "koridor": get_parent() != k.d, "izmarit": izmarit}, "\t"))

func _ekle_izmarit(i: int) -> void:
	var a := i * 2.4 + 0.9
	var r := 0.010 + 0.030 * fmod(i * 0.618, 1.0)
	k.d.koy(preload("res://modeller/kulluk/izmarit.obj"), Vector3(cos(a) * r, 0.0275 + 0.0018 * floorf(i / 4.0), sin(a) * r), _mz, self, Vector3(-14.0 + 9.0 * (i % 4), rad_to_deg(a) + 50.0 * (i % 3), 70.0 * i))

## İçine bir izmarit düşer.
func izmarit_al() -> void:
	if izmarit < COK:
		izmarit += 1
		_ekle_izmarit(izmarit)
	if not elde:
		kaydet()

func yakin() -> bool:
	return elde or (is_visible_in_tree() and global_position.distance_to(k.d.oyuncu.global_position) < 2.2)

# --- kenarda yanan sigara
const EGIM := 0.19
func _yuva() -> Transform3D: ## süzgecin ucu dışarıda, kor külün üstünde (-z içeri bakar)
	return Transform3D(Basis(Vector3.RIGHT, -EGIM), Vector3(0, 0.0425, R + 0.018))

func _yanan_kur(kal: float, kul: float) -> void:
	var s := k.sigara
	yanan = Node3D.new()
	add_child(yanan)
	kalan = kal
	_kul_boy = kul
	s._sil(Sigara.YARICAP, Sigara.FILTRE, s._mz("b98048"), yanan).position.z = -Sigara.FILTRE * 0.5
	_kagit = s._sil(Sigara.YARICAP * 0.98, 1.0, s._mz("e6e1d5"), yanan)
	_kul = s._sil(Sigara.YARICAP * 0.95, 1.0, s._mz("8d8a86"), yanan)
	_kor_mz = s._kor_mz.duplicate()
	_kor = s._sil(Sigara.YARICAP, 0.0034, _kor_mz, yanan)
	for n: GeometryInstance3D in yanan.get_children():
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_olc()

func _olc() -> void:
	var b := maxf(kalan, 0.0005)
	_kagit.scale.y = b
	_kagit.position.z = -Sigara.FILTRE - b * 0.5
	_kor.position.z = -Sigara.FILTRE - b - 0.0012
	_kul.scale.y = maxf(_kul_boy, 0.0004)
	_kul.position.z = -Sigara.FILTRE - b - 0.0024 - _kul_boy * 0.5
	_kul.visible = _kul_boy > 0.0008

## Elindeki sigarayı kenara bırakır.
func sigara_koy() -> void:
	if mesgul or yanan:
		return
	mesgul = true
	if not await k.sigara_ele():
		mesgul = false
		return
	var s := k.sigara
	var ilk := s.tutus()
	var kal := s.kalan
	var kul := s._kul_boy
	k._yere = true
	s.sondur()
	k._yere = false
	_yanan_kur(kal, kul)
	yanan.global_transform = ilk
	if not elde:
		k.uzan("tut")
		k._uz_p = global_transform * Vector3(0, 0.05, R)
	duman.yanik = true
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_method(func(x: float) -> void: yanan.global_transform = ilk.interpolate_with(global_transform * _yuva(), x), 0.0, 1.0, 0.36)
	await t.finished
	yanan.transform = _yuva()
	Ses.efekt_3b("raptiye", self, -27.0, false, 4.0).pitch_scale = 1.4
	mesgul = false

## Yanan sigarayı kenardan geri alır.
func sigara_al() -> void:
	if mesgul or yanan == null or k.sigara.durum != Sigara.YOK:
		return
	mesgul = true
	if not elde:
		k.uzan("tut")
		k._uz_p = global_transform * Vector3(0, 0.05, R)
		await get_tree().create_timer(0.32, false).timeout
	duman.yanik = false
	if yanan == null: # o sırada tükendi
		mesgul = false
		return
	yanan.queue_free()
	yanan = null
	k._uz_t = -1.0
	k.el.visible = false
	k.sigara.geri(kalan, _kul_boy)
	mesgul = false

func _tukendi() -> void:
	var y := yanan
	yanan = null
	duman.yanik = false
	var t := create_tween().set_parallel()
	t.tween_property(_kor_mz, "emission_energy_multiplier", 0.0, 1.2)
	t.chain().tween_property(y, "position", Vector3(0, 0.032, R * 0.55), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	y.queue_free()
	izmarit_al()

# --- taşıma
func al() -> void:
	if elde or mesgul:
		return
	if k.sol.n or k.sol.mesgul or k._bardak_mesgul:
		if not k.sol_dolu():
			k.hatirlat("Sol elin dolu", 2.5)
		return
	mesgul = true
	elde = true
	k.sol.mesgul = true
	_bas = global_transform
	reparent(k.d.oyuncu)
	e.kosul = ""
	k.sol.el.hemen("dur")
	Ses.efekt_3b("bardak_koy", self, -16.0, false).pitch_scale = 1.2
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_al", 1.0, 0.7)
	await t.finished
	mesgul = false
	k.hatirlat("Sağ tık: bırak", 6.0)

## Bakılan yere bırakır. Yer düz değilse yakınında düz bir yer arar.
func birak() -> void:
	if not elde or mesgul:
		return
	var y: Variant = birakilacak()
	if y != null and k.d._koridor.taraf(y) == k.d._koridor._kabin: # asansörde kalmasın
		y = null
	if y == null:
		k.hatirlat("Buraya sığmaz", 2.0)
		return
	mesgul = true
	_bas = Transform3D(Basis(Vector3.UP, k.d.oyuncu._yaw), y)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "_al", 0.0, 0.7)
	await t.finished
	reparent(k.d._koridor.taraf(_bas.origin))
	global_transform = _bas
	elde = false
	mesgul = false
	k.sol.mesgul = false
	k.sol.el_cek()
	e.kosul = null
	Ses.efekt_3b("bardak_koy", self, -11.0, false).pitch_scale = 0.9
	kaydet()

func birakilacak(r := R, haric: Node3D = null) -> Variant:
	var o := k.d.oyuncu
	var u := o.get_world_3d().direct_space_state
	var g := o.kamera.global_position
	var y := -o.kamera.global_basis.z
	var v := u.intersect_ray(PhysicsRayQueryParameters3D.create(g, g + y * 2.3, 1, [o.get_rid()]))
	var p: Vector3 = g + y * 1.3
	if not v.is_empty():
		p = v["position"]
		if v["normal"].y < 0.7: # dik yüz: biraz beri
			p += v["normal"] * (r + 0.02) + Vector3(0, 0.05, 0)
	var ust := minf(p.y + 0.30, g.y - 0.12)
	var ag := _yakin_aglar(p, ust, haric)
	for h: float in [0.0, 0.05, 0.10, 0.16, 0.22]:
		for i in (1 if h == 0.0 else 8):
			var a := i * TAU / 8.0 + h * 9.0
			var q := p + Vector3(cos(a) * h, 0, sin(a) * h)
			var yy := _duz(ag, q, ust, u, o, r)
			if yy > -100.0 and Vector2(q.x - o.global_position.x, q.z - o.global_position.z).length() > 0.27:
				return Vector3(q.x, yy, q.z)
	return null

## Küllüğün tabanı bu noktada düz oturuyorsa yüksekliği, oturmuyorsa -999.
func _duz(ag: Array, q: Vector3, ust: float, u: PhysicsDirectSpaceState3D, o: Node3D, yc := R) -> float:
	var en := -999.0
	var az := 999.0
	for i in 9:
		var a := i * TAU / 8.0
		var r := 0.0 if i == 8 else yc
		var b := Vector3(q.x + cos(a) * r, ust, q.z + sin(a) * r)
		var y := yuzey(ag, b)
		if y < -100.0:
			return -999.0
		en = maxf(en, y)
		az = minf(az, y)
	if en - az > 0.008:
		return -999.0
	# duvarın içine ya da ardına düşmesin
	var g: Vector3 = k.d.oyuncu.kamera.global_position
	var v := u.intersect_ray(PhysicsRayQueryParameters3D.create(g, Vector3(q.x, en + 0.05, q.z), 1, [(o as CollisionObject3D).get_rid()]))
	if not v.is_empty() and v["position"].distance_to(Vector3(q.x, en, q.z)) > 0.14:
		return -999.0
	return en

## Noktanın altındaki en üst görünen yüzey; yoksa -999.
func yuzey(ag: Array, b: Vector3) -> float:
	var y := -999.0
	for m: Array in ag:
		var c: Dictionary = (m[0] as TriangleMesh).intersect_segment(m[1] * b, m[1] * (b - Vector3(0, 2.4, 0)))
		if not c.is_empty():
			y = maxf(y, ((m[2] as Transform3D) * (c["position"] as Vector3)).y)
	return y

## Görünen yüzeyler: çarpma kutuları kaba, küllük gerçek tahtanın üstüne otursun.
func _yakin_aglar(p: Vector3, ust: float, haric: Node3D = null) -> Array:
	var l := []
	var kok := k.d._koridor.taraf(p)
	var kutu := AABB(Vector3(p.x - 0.30, ust - 2.4, p.z - 0.30), Vector3(0.60, 2.4, 0.60))
	for n: MeshInstance3D in kok.find_children("*", "MeshInstance3D", true, false):
		if n.mesh == null or not n.is_visible_in_tree() or is_ancestor_of(n) or k.d.oyuncu.is_ancestor_of(n) or n is DumanTeli:
			continue
		if haric and haric.is_ancestor_of(n):
			continue
		if n.top_level or not (n.global_transform * n.get_aabb()).intersects(kutu):
			continue
		if not _aglar.has(n.mesh):
			_aglar[n.mesh] = n.mesh.generate_triangle_mesh()
		if _aglar[n.mesh]:
			l.append([_aglar[n.mesh], n.global_transform.affine_inverse(), n.global_transform])
	return l

func _process(dt: float) -> void:
	_t += dt
	if yanan:
		var y := Sigara.BOY / YANMA * dt
		kalan -= y
		_kul_boy = _kul_boy + y * 0.9
		if _kul_boy > 0.020: # kül kendi ağırlığıyla kopar
			_kul_boy = 0.002
		_olc()
		_kor_mz.emission_energy_multiplier = 1.5 + 0.35 * sin(_t * 1.7) * sin(_t * 0.6)
		if kalan <= 0.003 and not mesgul:
			_tukendi()
	if elde:
		var o := k.d.oyuncu
		var kam := o.kamera.global_transform
		_in = move_toward(_in, 1.0 if k.daktilo.acik or k.pano.acik or k.cep.acik or k.gazete.acik or k.yer == "durbun" else 0.0, dt * 2.5)
		var h := Transform3D(Basis(Vector3.UP, o._yaw), kam * (Vector3(-0.165 + 0.003 * sin(_t * 0.9), -0.175 + 0.004 * sin(_t * 1.25), -0.40) - Vector3(0, 0.5 * smoothstep(0.0, 1.0, _in), 0)))
		global_transform = _bas.interpolate_with(h, smoothstep(0.0, 1.0, _al))
		# avuç altta, parmaklar öne ve sağa: tepsi gibi taşır
		var s := kam.affine_inverse() * global_transform
		var yu := -s.basis.y.normalized()
		var z := Vector3(-0.62, -0.10, 0.78)
		z = (z - yu * z.dot(yu)).normalized()
		var b := Basis(yu.cross(z), yu, z)
		var y2 := s.origin + yu * 0.036 - b * Vector3(0.0, 0.0, -0.085)
		k.sol.el.transform = Transform3D(b, Vector3(-0.30, -0.55, 0.0).lerp(y2, smoothstep(0.0, 0.5, _al)))
		k.sol.el.visible = true
	if is_visible_in_tree():
		duman.malzeme.set_shader_parameter("isik", k.duman_isigi() * 1.25)
		duman.ilerle(dt, yanan.global_transform * Vector3(0, 0, -Sigara.FILTRE - kalan - 0.003) if yanan else global_position)
	# düğme: elde sigara varsa kenara konur
	e.eylem = ("Sigarayı söndür" if yanan else "Sigarayı koy") if k.sigara.iciliyor() else ("İzmariti at" if k.sigara.durum == Sigara.BITIK else "Eline al")
