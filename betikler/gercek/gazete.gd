class_name Gazete
extends Node3D
## Koltuğun yanındaki Kül Postası: elde iki sayfa yan yana açık durur. Yaprak dış köşesinden tutulup kıvrılarak
## ortadaki kattan öbür yana devrilir; ön yüzü sağdaki, arka yüzü yeni gelen soldaki sayfadır.
## Sayfalar araclar/gazete_bas.py ile basılır, metinleri veri/gazete.json içindedir. Okurken iç ses yoktur.

const OLCU := Vector2(0.30, 0.45)   ## tek sayfa
const YER := Vector3(1.01, 0.0, 0.40)
const SAYFA := 6
const SURE := 1.25                  ## bir yaprağın devrilmesi
const TUT := 0.70                   ## ellerin tuttuğu yükseklik (0 üst, 1 alt)
const GOLGE := "shader_type spatial;
render_mode cull_back, specular_disabled;
uniform sampler2D sayfa : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
// yaprağın yeri (0 sağda, 1 solda) düğümün z ölçeğinde taşınır; böylece önceki kare de bilinir, yazı bulanmaz
uniform float ust = 0.0;    // dönen yaprak öbürlerinin üstünde durur
uniform float golge = 0.0;  // üstünden geçen yaprağın gölgesi
uniform float isik = 0.2;
varying float s_;
float aci(float t, float s, float v) {
	float e = 4.0 * t * (1.0 - t);
	float u = clamp(t + e * (mix(0.42, -0.20, t) * (s - 0.35) + 0.16 * (v - 0.5) * (1.0 - t)), 0.0, 1.0);
	float d = 0.42 * exp(-s * 5.5) - 0.10 * s;
	return mix(d, PI - d, smoothstep(0.0, 1.0, u)) + e * s * 0.13 * sin(9.0 * s - 17.0 * t + 2.5 * v);
}
void vertex() {
	float olc = length(MODEL_MATRIX[2].xyz) / length(MODEL_MATRIX[0].xyz);
	float t = clamp(olc - 1.0, 0.0, 1.0);
	float s = VERTEX.x / 0.30;
	float v = 0.5 - VERTEX.y / 0.45;
	vec2 p = vec2(0.0);
	for (int i = 0; i < 16; i++) {
		float a = aci(t, s * (float(i) + 0.5) / 16.0, v);
		p += vec2(cos(a), sin(a)) * s * 0.30 / 16.0;
	}
	float a = aci(t, s, v);
	VERTEX = vec3(p.x, VERTEX.y, (p.y + ust) / olc);
	NORMAL = vec3(-sin(a), 0.0, cos(a) * olc) * sign(NORMAL.z);
	TANGENT = vec3(cos(a), 0.0, sin(a) / olc);
	s_ = s;
	Z_CLIP_SCALE = 0.12;
}
void fragment() {
	vec4 c = texture(sayfa, UV);
	float g = 1.0 - golge * (1.0 - 0.55 * s_);
	ALBEDO = c.rgb * g;
	ROUGHNESS = 0.95;
	EMISSION = c.rgb * isik * g;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}"
const PARMAK := Vector3(-0.30, 0.62, -0.72)   ## sağ elin parmakları: yukarı ve kâğıdın arkasına
const AVUC := Vector3(-0.90, -0.05, 0.30)     ## avucu kâğıdın kenarına bakar, başparmak önde kalır

var d: Daire
var k: Kullanim
var acik := false
var yaprak := 0                  ## açık duran çift: 0, 1, 2
var yakin := 0.0                 ## 0 iki sayfa birden, 1 sütunlar okunacak kadar yakın
var kay := Vector2.ZERO          ## bakılan yer; ortası sıfır, x -1 sol sayfa, 1 sağ sayfa
var _yakin := 0.0
var _kay := Vector2.ZERO
var _t := 0.0                    ## yığından ele
var _d := -1.0                   ## süren çevirmenin zamanı; yoksa -1
var _yon := 1
var _s := 0.0
var _kondu := false
var _doku: Array[Texture2D] = []
var _sol_s := MeshInstance3D.new()
var _sag_s := MeshInstance3D.new()
var _yap := MeshInstance3D.new()
var _el: Array[GercekEl] = []    ## sol, sağ
var _birak := [0.0, 0.0]         ## elin kâğıttan ayrılması
var _kok := Node3D.new()
var _yatan := MeshInstance3D.new()

func _ready() -> void:
	var g := Shader.new()
	g.code = GOLGE
	for i in SAYFA:
		_doku.append(load("res://gorsel/gazete_%d.png" % (i + 1)))
	var m := ArrayMesh.new()
	for i in 2:
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _yuz(i == 1))
	add_child(_kok)
	_kok.visible = false
	for n: MeshInstance3D in [_sol_s, _sag_s, _yap]:
		n.mesh = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
		n.custom_aabb = AABB(Vector3(-0.35, -0.3, -0.35), Vector3(0.7, 0.6, 0.7))
		for i in 2:
			var z := ShaderMaterial.new()
			z.shader = g
			n.set_surface_override_material(i, z)
		_kok.add_child(n)
	for i in 2:
		var e := GercekEl.new(i == 0)
		_kok.add_child(e)
		e.hemen("tut")
		for x: MeshInstance3D in e.find_children("*", "MeshInstance3D", true, false):
			var z := x.material_override as StandardMaterial3D
			z.use_z_clip_scale = true
			z.z_clip_scale = 0.12
		_el.append(e)
	# yığının üstünde duran nüsha
	var q := PlaneMesh.new()
	q.size = Vector2(0.262, 0.393)
	var y := StandardMaterial3D.new()
	y.albedo_texture = _doku[0]
	y.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	y.roughness = 0.95
	y.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_yatan.mesh = q
	_yatan.material_override = y
	_yatan.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	add_child(_yatan)

## Yığının tepesi rastgele yükseklikte olduğundan ayrıntı kurulunca konur.
func yatir(y: float) -> void:
	_yatan.position = Vector3(YER.x, y, YER.z)
	_yatan.rotation_degrees = Vector3(0, 101, 0)

## x sırttan dış kenara gider; yaprağın iki yüzü ayrı yüzeydir.
func _yuz(arka: bool) -> Array:
	var p := PackedVector3Array()
	var n := PackedVector3Array()
	var tg := PackedFloat32Array()
	var u := PackedVector2Array()
	var s := PackedInt32Array()
	for j in 15:
		for i in 33:
			var a := Vector2(i / 32.0, j / 14.0)
			p.append(Vector3(a.x * OLCU.x, (0.5 - a.y) * OLCU.y, 0))
			n.append(Vector3(0, 0, -1 if arka else 1))
			tg.append_array([1, 0, 0, 1])
			u.append(Vector2(1.0 - a.x if arka else a.x, a.y))
			if i < 32 and j < 14:
				var b := j * 33 + i
				s.append_array([b, b + 34, b + 1, b, b + 33, b + 34] if arka else [b, b + 1, b + 34, b, b + 34, b + 33])
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = p
	o[Mesh.ARRAY_NORMAL] = n
	o[Mesh.ARRAY_TANGENT] = tg
	o[Mesh.ARRAY_TEX_UV] = u
	o[Mesh.ARRAY_INDEX] = s
	return o

## Gölgelendiricideki eğrinin aynısı: dış kenarın yeri ve açısı (el oradan tutar).
func _kenar(t: float, v: float) -> Vector3:
	var p := Vector2.ZERO
	var a := 0.0
	var e := 4.0 * t * (1.0 - t)
	for i in 16:
		var s := (i + 0.5) / 16.0
		var u := clampf(t + e * (lerpf(0.42, -0.20, t) * (s - 0.35) + 0.16 * (v - 0.5) * (1.0 - t)), 0.0, 1.0)
		var b := 0.42 * exp(-s * 5.5) - 0.10 * s
		a = lerpf(b, PI - b, smoothstep(0.0, 1.0, u)) + e * s * 0.13 * sin(9.0 * s - 17.0 * t + 2.5 * v)
		p += Vector2(cos(a), sin(a)) * OLCU.x / 16.0
	return Vector3(p.x, p.y, a)

func _ver(n: MeshInstance3D, ad: String, v: Variant) -> void:
	for i in 2:
		(n.get_surface_override_material(i) as ShaderMaterial).set_shader_parameter(ad, v)

## Çevrilirken altta kalan ve yeni açılan sayfaları dizer.
func _diz() -> void:
	var a := yaprak if _d < 0.0 else mini(yaprak, yaprak - _yon) # dönen yaprağın önündeki çift
	_ver(_sol_s, "sayfa", _doku[a * 2])
	_sol_s.scale.z = 2.0
	_sag_s.scale.z = 1.0
	_yap.visible = _d >= 0.0
	if _d < 0.0:
		_ver(_sag_s, "sayfa", _doku[a * 2 + 1])
		return
	_ver(_sag_s, "sayfa", _doku[a * 2 + 3])
	(_yap.get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("sayfa", _doku[a * 2 + 1])
	(_yap.get_surface_override_material(1) as ShaderMaterial).set_shader_parameter("sayfa", _doku[a * 2 + 2])
	_ver(_yap, "ust", 0.0012)
	_yap.scale.z = 1.0 if _yon > 0 else 2.0

func ac() -> void:
	if acik or _t > 0.0 or d.oyuncu.kilitli:
		return
	acik = true
	yaprak = 0
	_d = -1.0
	yakin = 0.0
	_yakin = 0.0
	kay = Vector2.ZERO
	_kay = kay
	_diz()
	k.sigara.cek(false)
	d.oyuncu.kilitli = true
	d.oyuncu.velocity = Vector3.ZERO
	Arayuz.oynanis_goster(false)
	_yatan.visible = false
	_kok.visible = true
	Ses.efekt("kagit", -7.0, 0.85)
	k.hatirlat("Tekerlek: yaklaş    W / S ya da fare: gezin    A / D: sayfayı çevir    E: bırak", 6.0)

func kapat() -> void:
	if not acik:
		return
	acik = false
	d.oyuncu.kilitli = false
	Arayuz.oynanis_goster(true)
	Ses.efekt("kagit", -11.0, 0.75)
	k.hatirlat("", 0.0)

## Yakındayken önce yandaki sayfaya geçer, sayfanın ucunda yaprağı çevirir.
func cevir(y: int) -> void:
	if _d >= 0.0:
		return
	if yakin > 0.5 and signf(kay.x) != y:
		kay = Vector2(y, 1.0)
		return
	if yaprak + y < 0 or yaprak + y > SAYFA / 2 - 1:
		return
	yaprak += y
	_yon = y
	_d = 0.0
	_kondu = false
	if yakin > 0.5:
		kay = Vector2(-y, 1.0)
	_diz()
	Ses.efekt("kagit", -8.0, randf_range(0.86, 0.94))

func _exit_tree() -> void:
	if acik:
		kapat()

func _input(o: InputEvent) -> void:
	if not acik or get_tree().paused:
		return
	if o is InputEventMouseMotion:
		if _yakin > 0.2:
			kay += Vector2(o.relative.x * 0.8, -o.relative.y) * 0.0011 * float(Oyun.ayar["fare"])
		get_viewport().set_input_as_handled()
		return
	if o is InputEventMouseButton:
		if not o.pressed:
			return
		match o.button_index:
			MOUSE_BUTTON_WHEEL_UP: yaklas(0.25)
			MOUSE_BUTTON_WHEEL_DOWN: yaklas(-0.25)
			MOUSE_BUTTON_LEFT: yaklas(1.0 if yakin < 0.5 else -1.0)
			MOUSE_BUTTON_RIGHT: kapat()
		get_viewport().set_input_as_handled()
		return
	if not (o is InputEventKey or o is InputEventAction) or not o.is_pressed():
		return
	get_viewport().set_input_as_handled()
	if o.is_echo():
		return
	if o.is_action("sag"):
		cevir(1)
	elif o.is_action("sol"):
		cevir(-1)
	elif (o.is_action("ileri") or o.is_action("geri")) and yakin < 0.5:
		yaklas(1.0)
	elif o.is_action("kullan") or o.is_action("ilerlet") or o.is_action("duraklat"):
		kapat()

func yaklas(m: float) -> void:
	if yakin < 0.1 and m > 0.0:
		kay = Vector2(-1, 1) # okumaya sol sayfanın başından başlanır
	yakin = clampf(yakin + m, 0.0, 1.0)

func _process(dt: float) -> void:
	if acik and Arayuz.diyalogda: # kapı çalıp söz başlarsa gazete iner
		kapat()
	_t = move_toward(_t, 1.0 if acik else 0.0, dt * 1.9)
	if _t <= 0.0:
		if _kok.visible:
			_kok.visible = false
			_yatan.visible = true
			for e in _el:
				e.visible = false
			k.sigara.visible = true
			if k.sol.n:
				k.sol.n.visible = true
		return
	_s += dt
	k.sigara.visible = false # iki el de gazetede
	if k.sol.n:
		k.sol.n.visible = false
		k.sol.el.visible = false
	if acik and yakin > 0.1 and not get_tree().paused:
		kay.y += Input.get_axis("geri", "ileri") * dt * 0.75
	kay = kay.clamp(-Vector2.ONE, Vector2.ONE)
	_cevir_isle(dt)
	var don := maxf(_d, 0.0)
	var ara := smoothstep(0.0, 0.25, don) * (1.0 - smoothstep(0.70, 1.0, don)) # çevirirken kolunu uzatır
	var h := 1.0 - exp(-9.0 * dt)
	_yakin = lerpf(_yakin, yakin * (1.0 - ara), h)
	_kay = _kay.lerp(kay * (1.0 - 0.4 * ara), h)
	var kam := d.oyuncu.kamera
	var b := get_viewport().get_visible_rect().size
	var tn := tan(deg_to_rad(kam.fov * 0.5))
	var uz_tum := OLCU.y / 0.90 * 0.5 / tn                                  # açık gazetenin boyu ekrana sığar
	var uz_yak := OLCU.x / 0.80 * 0.5 / (tn * b.x / b.y)                    # bir sayfanın eni ekranın beşte dördü
	var uz := lerpf(uz_tum, uz_yak, _yakin) + 0.05 * ara
	var gor := tn * uz
	var y := Vector2(_kay.x * OLCU.x * 0.49 * smoothstep(0.0, 0.7, _yakin), _kay.y * maxf(OLCU.y * 0.5 - gor + 0.012, 0.0))
	var sal := 1.0 - _yakin
	var w := Vector2(0.0012 * sin(_s * 0.9), 0.0014 * sin(_s * 1.35)) * sal
	var ac := Vector3(0.012 * sin(_s * 0.6) - 0.05 * ara, (0.09 * sin(PI * don)) * -float(_yon), 0.006 * sin(_s * 0.8) + 0.02 * sin(PI * don) * _yon)
	var g := kam.global_transform * Transform3D(Basis.from_euler(ac * sal), Vector3(w.x - y.x, w.y - y.y, -uz))
	var i := _yatan.global_transform * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * 0.87), Vector3.ZERO)
	_kok.global_transform = i.interpolate_with(g, smoothstep(0.0, 1.0, _t))
	_eller(dt)

func _zaman() -> float: # elin hareketi: tutar, hızlanır, usulca bırakır
	var t := smoothstep(0.0, 1.0, clampf(_d, 0.0, 1.0))
	return t if _yon > 0 else 1.0 - t

func _cevir_isle(dt: float) -> void:
	if _d < 0.0:
		return
	_d += dt / SURE
	if not _kondu and _d > 0.62: # yaprak öbür yana serilir
		_kondu = true
		Ses.efekt("kagit", -9.0, randf_range(1.05, 1.15))
	if _d >= 1.0:
		_d = -1.0
		_diz()
		_ver(_sol_s, "golge", 0.0)
		_ver(_sag_s, "golge", 0.0)
		return
	var t := _zaman()
	_yap.scale.z = 1.0 + t
	_ver(_sag_s, "golge", 0.55 * (1.0 - smoothstep(0.15, 0.85, t)))
	_ver(_sol_s, "golge", 0.55 * smoothstep(0.15, 0.85, t))

func _eller(dt: float) -> void:
	for i in 2:
		var e := _el[i]
		var yan := -1.0 if i == 0 else 1.0
		var dur := _kenar(1.0 if i == 0 else 0.0, TUT)   # kendi sayfasının kenarı
		var p := Vector3(dur.x, (0.5 - TUT) * OLCU.y, dur.y)
		var don := 0.0
		if _d >= 0.0 and (i == 1) == (_yon > 0): # yaprağı bu el götürür, karşıda bırakıp döner
			var kn := _kenar(_zaman(), TUT)
			var birak := smoothstep(0.66, 1.0, _d)
			var q := Vector3(kn.x, p.y, kn.y)
			don = clampf(kn.z if i == 1 else PI - kn.z, 0.0, PI) * (1.0 - birak)
			p = q.lerp(p, birak) + Vector3(0, -0.03, 0.10) * sin(PI * birak)
			e.poz = "dur" if birak > 0.02 and birak < 0.85 else "tut"
		else:
			e.poz = "tut"
		var bz := -(PARMAK * Vector3(yan, 1, 1)).normalized()
		var by := -(AVUC * Vector3(yan, 1, 1))
		by = (by - bz * by.dot(bz)).normalized()
		var bs := Basis(Vector3.UP, -don * 0.45 * yan) * Basis(by.cross(bz), by, bz)
		p.x -= 0.008 * yan * cos(don)
		e.transform = Transform3D(bs, p - bs * e.nokta("tut_yer"))
		e.visible = _t > 0.35 or not acik and _t > 0.2
