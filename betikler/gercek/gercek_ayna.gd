class_name GercekAyna
extends MeshInstance3D
## Dairedeki ayna. Kamera aynanın arkasındaki yansımış gözden yalnız camın çerçevesini görür; doku camla bire bir örtüşür.

const YAKIN := 2.4            ## bundan uzakta yansıma tazelenmez
const KN := Vector2i(72, 120)
var kirli := true
var _vp := SubViewport.new()
var _kam := Camera3D.new()
var _boy: Vector2
var _mz := ShaderMaterial.new()
var _kir := Image.create(KN.x, KN.y, false, Image.FORMAT_L8)
var _kir_d: ImageTexture
var _ekran := VisibleOnScreenNotifier3D.new()
var _canli := 0.0
var _kare := 0
var _acikti := false
var _olcek := 0.0
var _tw: Tween
var bugu := 0.0:
	set(b):
		bugu = b
		_mz.set_shader_parameter("bugu", b)

func _init(boy: Vector2) -> void:
	_boy = boy
	var q := QuadMesh.new()
	q.size = boy
	mesh = q
	layers = 2 # kendini yansıtmaz
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_kir.fill(Color.WHITE)
	_kir_d = ImageTexture.create_from_image(_kir)
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_vp.use_hdr_2d = true
	_vp.mesh_lod_threshold = 3.0
	_vp.positional_shadow_atlas_size = 512
	_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	_vp.size = Vector2i(352, int(352 * boy.y / boy.x))
	add_child(_vp)
	_vp.add_child(_kam)
	_kam.cull_mask = 1 | 4
	_ekran.aabb = AABB(Vector3(-boy.x * 0.5, -boy.y * 0.5, -0.02), Vector3(boy.x, boy.y, 0.04))
	add_child(_ekran)
	_mz.shader = preload("res://golgelendirici/ayna_gercek.gdshader")
	_mz.set_shader_parameter("yansima", _vp.get_texture())
	_mz.set_shader_parameter("kir", _kir_d)
	_mz.set_shader_parameter("gurultu", load("res://gorsel/gurultu.png"))
	_mz.set_shader_parameter("en_boy", boy.x / boy.y)
	material_override = _mz

## Odanın ortamı, ucuz hâliyle: sis, parlama ve köşe gölgesi yok; ton asıl görüntüde verilir.
func ortam(o: Environment) -> void:
	var e: Environment = o.duplicate()
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.tonemap_exposure = 1.0
	e.adjustment_enabled = false
	e.glow_enabled = false
	e.volumetric_fog_enabled = false
	e.ssao_enabled = false
	e.ssil_enabled = false
	e.ssr_enabled = false
	_kam.environment = e

func calisiyor() -> bool:
	return _vp.render_target_update_mode != SubViewport.UPDATE_DISABLED

func _process(dt: float) -> void:
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	var n := global_basis.z.normalized()
	var g := k.global_position - global_position
	var uz := n.dot(g)
	var acik := is_visible_in_tree() and uz > 0.05 and g.length() < YAKIN and _ekran.is_on_screen()
	_canli = move_toward(_canli, clampf((YAKIN - g.length()) / 0.9, 0.0, 1.0) if acik else 0.0, dt * 3.0)
	_mz.set_shader_parameter("canli", _canli)
	_kare += 1
	# temiz aynanın önünde oda iki kez çizilir; asıl görüntü biraz küçülerek bedeli karşılar
	if not kirli and _olcek == 0.0 and g.length() < 1.3:
		_olcek = get_viewport().scaling_3d_scale
		get_viewport().scaling_3d_scale = _olcek * 0.88
	elif _olcek > 0.0 and g.length() > 1.9:
		get_viewport().scaling_3d_scale = _olcek
		_olcek = 0.0
	if acik and not _acikti: # iri duman ve toz zaten camın önünde; ikinci kez çizmek pahalı
		for p: GPUParticles3D in get_parent().find_children("*", "GPUParticles3D", true, false):
			p.layers = 2
	_acikti = acik
	if not acik:
		_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	# kirliyken bulanık görünür: iki karede bir yeter
	if kirli or g.length() > 1.5:
		_vp.render_target_update_mode = SubViewport.UPDATE_ONCE if _kare % 3 == 0 else SubViewport.UPDATE_DISABLED
	else:
		_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var y := global_basis.y.normalized()
	var b := Basis(y.cross(-n), y, -n)
	var p := k.global_position - 2.0 * uz * n
	_kam.global_transform = Transform3D(b, p)
	var m := global_position - p
	_kam.set_frustum(_boy.y, Vector2(m.dot(b.x), m.dot(b.y)), uz, 8.4)

## Camın bir noktasını siler; r metre.
func sil(yer: Vector3, r := 0.055) -> void:
	var l := to_local(yer)
	var c := Vector2((l.x / _boy.x + 0.5) * KN.x, (0.5 - l.y / _boy.y) * KN.y)
	var u := r / _boy.y * KN.y
	for j in range(maxi(0, int(c.y - u)), mini(KN.y, int(c.y + u) + 1)):
		for i in range(maxi(0, int(c.x - u)), mini(KN.x, int(c.x + u) + 1)):
			var f := smoothstep(0.55, 1.0, Vector2(i - c.x, j - c.y).length() / u)
			var e := _kir.get_pixel(i, j).r
			var v := maxf(minf(e, f), 0.04)
			_kir.set_pixel(i, j, Color(v, v, v))
	_kir_d.update(_kir)

func temizlik() -> float:
	var t := 0.0
	for j in range(20, 100, 4):
		for i in range(14, 58, 4):
			t += 1.0 - _kir.get_pixel(i, j).r
	return t / 220.0

func hohla() -> void:
	if _tw:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_property(self, "bugu", 1.0, 1.0)
	_tw.tween_interval(2.5)
	_tw.tween_property(self, "bugu", 0.0, 9.0)
