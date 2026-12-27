class_name Mekan
extends Node3D
## Mekân kurucu: kutudan, silindirden, yazıdan sahne. Her mekân bunu genişletip kur() yazar.

const YUZEY := preload("res://golgelendirici/yuzey.gdshader")
const CIZGI := preload("res://golgelendirici/cizgi.gdshader")
const GURULTU := preload("res://gorsel/gurultu.png")
const BOYA := preload("res://gorsel/adini_hatirla.png")
const HUZME := preload("res://golgelendirici/huzme.gdshader")
const BUHAR := preload("res://golgelendirici/buhar.gdshader")
const YER_SISI := preload("res://golgelendirici/yer_sisi.gdshader")
const BEZ := preload("res://golgelendirici/bez.gdshader")
const KUL := preload("res://golgelendirici/kul.gdshader")
const YAGMUR := preload("res://golgelendirici/yagmur.gdshader")
const CAM := preload("res://golgelendirici/cam.gdshader")

## Sinematikte dekor olarak kullanılırken ikisi de kapatılır.
var ortamli := true
var oynanir := true
var ortam := Environment.new()
var oyuncu: Oyuncu
var son_islem: ShaderMaterial
var kisiler: Dictionary = {}
var etkilesimler: Dictionary = {}
var _malz: Dictionary = {}
var _konusanlar: Array[Kisi] = []
var _titrek: Array = []       ## [ışık, güç, tohum]
static var _bicim: Dictionary = {}   ## aynı ölçüdeki biçimler paylaşılır, ekran kartı tek seferde çizer

func _ready() -> void:
	ortam.background_mode = Environment.BG_COLOR
	ortam.background_color = Color("15161b")
	ortam.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ortam.ambient_light_color = Color("7f8aa8")
	ortam.ambient_light_energy = 0.45
	ortam.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ortam.glow_enabled = true
	ortam.glow_intensity = 0.55
	ortam.glow_bloom = 0.04
	ortam.fog_enabled = true
	ortam.fog_mode = Environment.FOG_MODE_DEPTH
	ortam.fog_density = 0.6
	ortam.fog_depth_begin = 4.0
	ortam.fog_depth_end = 40.0
	ortam.fog_light_color = Color("23252d")
	ortam.ssao_enabled = true
	ortam.ssao_radius = 0.7
	ortam.ssao_intensity = 2.2
	if ortamli:
		var we := WorldEnvironment.new()
		we.environment = ortam
		add_child(we)
	kur()
	birlestir()
	if oynanir:
		Oyun.olay.connect(_olay)
		_ac.call_deferred()

func _ac() -> void:
	Arayuz.sinema(false)
	Arayuz.oynanis_goster(true)
	Arayuz.karart(false, 1.2)
	basla()

func kur() -> void: pass
func basla() -> void: pass
func _olay(_ad: String) -> void: pass

func ekran_islemi(kam: Camera3D) -> void:
	var q := MeshInstance3D.new()
	var m := QuadMesh.new()
	m.size = Vector2.ONE
	q.mesh = m
	son_islem = ShaderMaterial.new()
	son_islem.shader = CIZGI
	son_islem.render_priority = -100
	q.material_override = son_islem
	q.extra_cull_margin = 16384.0
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.position.z = -1.0
	kam.add_child(q)

func oyuncu_koy(yer: Vector3, derece: float, zemin := "tas") -> void:
	oyuncu = Oyuncu.new()
	oyuncu.position = yer
	oyuncu.zemin_sesi = zemin
	add_child(oyuncu)
	oyuncu.yonel(derece)
	ekran_islemi(oyuncu.kamera)
	Arayuz.oyuncu = oyuncu
	for k: Kisi in _konusanlar:
		k.bakis = oyuncu.kamera
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# --- malzeme ve biçimler
func malz(renk: String, o := {}) -> ShaderMaterial:
	var k := renk + str(o)
	if not _malz.has(k):
		var m := ShaderMaterial.new()
		m.shader = YUZEY
		m.set_shader_parameter("gurultu", GURULTU)
		m.set_shader_parameter("renk", Color(renk))
		for a: String in o:
			m.set_shader_parameter(a, Color(o[a]) if a in ["ikinci", "isima"] else o[a])
		_malz[k] = m
	return _malz[k]

func isikli(renk: String, guc := 1.0, saydam := 1.0) -> StandardMaterial3D:
	var k := "i%s%s%s" % [renk, guc, saydam]
	if not _malz.has(k):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var c := Color(renk) * guc
		c.a = saydam
		m.albedo_color = c
		if saydam < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_malz[k] = m
	return _malz[k]

func ag(m: Mesh, yer: Vector3, mz: Material, eb: Node3D = self, don := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mz
	n.position = yer
	n.rotation_degrees = don
	if mz is StandardMaterial3D:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eb.add_child(n)
	return n

func kutu(boy: Vector3, yer: Vector3, mz: Material, kati := false, eb: Node3D = self, don := Vector3.ZERO) -> MeshInstance3D:
	if not _bicim.has(boy):
		var y := BoxMesh.new()
		y.size = boy
		_bicim[boy] = y
	var n := ag(_bicim[boy], yer, mz, eb, don)
	if kati:
		var s := StaticBody3D.new()
		var c := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = boy
		c.shape = sh
		s.add_child(c)
		n.add_child(s)
	return n

func silindir(r: float, h: float, yer: Vector3, mz: Material, eb: Node3D = self, don := Vector3.ZERO, r2 := -1.0, kenar := 20) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r if r2 < 0 else r2
	c.height = h
	c.radial_segments = kenar
	c.rings = 1
	return ag(c, yer, mz, eb, don)

func kure(r: float, yer: Vector3, mz: Material, eb: Node3D = self, ezik := 1.0) -> MeshInstance3D:
	var c := SphereMesh.new()
	c.radius = r
	c.height = r * 2 * ezik
	c.radial_segments = 20
	c.rings = 10
	return ag(c, yer, mz, eb)

func hortum(noktalar: Array, r: float, mz: Material, eb: Node3D = self) -> void:
	for i in noktalar.size() - 1:
		var a: Vector3 = noktalar[i]
		var b: Vector3 = noktalar[i + 1]
		var c := CapsuleMesh.new()
		c.radius = r
		c.height = a.distance_to(b) + r * 2
		c.radial_segments = 10
		c.rings = 3
		var n := ag(c, (a + b) * 0.5, mz, eb)
		var y := (b - a).normalized()
		n.quaternion = Quaternion(Vector3.UP, y) if absf(y.y) < 0.9999 else Quaternion.IDENTITY

func yazi(metin: String, yer: Vector3, boy: float, renk := "d8d0bf", don := Vector3.ZERO, el := false, eb: Node3D = self) -> Label3D:
	var l := Label3D.new()
	var f := SystemFont.new()
	f.font_names = ["Segoe Print", "Ink Free", "Comic Sans MS"] if el else ["Bahnschrift", "Segoe UI", "Arial"]
	l.font = f
	l.text = metin
	l.font_size = 96
	l.pixel_size = boy / 96.0
	l.modulate = Color(renk)
	l.outline_size = 0
	l.shaded = not el
	l.position = yer
	l.rotation_degrees = don
	l.double_sided = false
	l.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	l.line_spacing = -8
	eb.add_child(l)
	return l

func isik(yer: Vector3, renk: String, guc: float, uzak: float, golge := false, eb: Node3D = self) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = yer
	l.light_color = Color(renk)
	l.light_energy = guc
	l.omni_range = uzak
	l.shadow_enabled = golge
	l.shadow_normal_bias = 2.0
	eb.add_child(l)
	return l

func spot(yer: Vector3, hedef: Vector3, renk: String, guc: float, uzak: float, aci := 40.0, golge := true, eb: Node3D = self) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.light_color = Color(renk)
	l.light_energy = guc
	l.spot_range = uzak
	l.spot_angle = aci
	l.spot_angle_attenuation = 0.7
	l.shadow_enabled = golge
	l.shadow_normal_bias = 2.0
	eb.add_child(l)
	l.position = yer
	l.look_at_from_position(eb.global_transform * yer, eb.global_transform * hedef, Vector3.RIGHT if absf((hedef - yer).normalized().y) > 0.98 else Vector3.UP)
	return l

## Girişte iç ses: bitene kadar oyuncu kıpırdamaz, yarım kalırsa sonra yeniden çalar.
func giris(d: String, isaret := "", bekle := 1.5) -> void:
	oyuncu.kilitli = true
	await get_tree().create_timer(bekle, false).timeout
	oyuncu.kilitli = false
	await Arayuz.diyalog(d)
	if isaret != "":
		Oyun.bayrak[isaret] = true

func kisi(id: String, yer: Vector3, derece: float, eylem := "dur", ad := "") -> Kisi:
	var k := Kisi.yarat(id)
	k.eylem = eylem
	k.position = yer
	k.rotation_degrees.y = derece
	add_child(k)
	kisiler[ad if ad != "" else id] = k
	return k

func etkilesim(d: String, ad: String, yer: Vector3, boy: Vector3, ey := "İncele", kosul: Variant = null) -> Etkilesim:
	var e := Etkilesim.new(d, ad, boy, ey)
	e.position = yer
	e.kosul = kosul
	add_child(e)
	etkilesimler[d] = e
	return e

func konusulan(id: String, d: String, boy := Vector3(0.7, 1.9, 0.7), kosul: Variant = null) -> Etkilesim:
	var k: Kisi = kisiler[id]
	var e := etkilesim(d, k.tanim["ad"], k.position + Vector3(0, boy.y * 0.5, 0), boy, "Konuş", kosul)
	e.kisi = k
	_konusanlar.append(k)
	if oyuncu:
		k.bakis = oyuncu.kamera
	return e

func esya(ad: String, yer: Vector3, olcek: float, renkler: Dictionary, eb: Node3D = self) -> Node3D:
	## Üretilmiş baş ya da eşya parçalarını iskeletsiz, dekor olarak koyar.
	var n := Node3D.new()
	n.position = yer
	n.scale = Vector3.ONE * olcek
	eb.add_child(n)
	for d in ResourceLoader.list_directory(KarakterModeli.PARCALAR):
		if d.begins_with(ad + "__"):
			var m := MeshInstance3D.new()
			m.mesh = load(KarakterModeli.PARCALAR + d)
			var rol: String = m.mesh.get_meta("rol")
			var t := ShaderMaterial.new()
			t.shader = KarakterModeli.TOON
			t.set_shader_parameter("renk", Color(renkler.get(rol, Kisi.VARSAYILAN.get(rol, "777777"))))
			m.material_override = isikli(Kisi.VARSAYILAN[rol], 1.2) if rol in ["ampul", "alev"] else t
			if ad.begins_with("kafa_"):
				m.position = Vector3(0, -1.685, -0.012)
			n.add_child(m)
	return n

func kul_yagdir(merkez: Vector3, yari: Vector3, adet: int, renk := Color(0.72, 0.72, 0.75, 0.75)) -> GPUParticles3D:
	var p := ParticleProcessMaterial.new()
	p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(yari.x, 0.3, yari.z)
	p.direction = Vector3(0.2, -1, 0.1)
	p.spread = 14.0
	p.initial_velocity_min = 0.3
	p.initial_velocity_max = 0.65
	p.gravity = Vector3(0.02, -0.02, 0)
	p.scale_min = 0.4
	p.scale_max = 1.3
	var q := QuadMesh.new()
	q.size = Vector2(0.026, 0.026)
	var m := ShaderMaterial.new()
	m.shader = KUL
	m.set_shader_parameter("renk", renk)
	q.material = m
	var g := GPUParticles3D.new()
	g.process_material = p
	g.draw_pass_1 = q
	g.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD
	g.amount = adet
	g.lifetime = yari.y * 2.0 / 0.45
	g.preprocess = g.lifetime
	g.position = merkez + Vector3(0, yari.y, 0)
	g.visibility_aabb = AABB(Vector3(-yari.x - 2, -yari.y * 2 - 2, -yari.z - 2), Vector3(yari.x * 2 + 4, yari.y * 2 + 4, yari.z * 2 + 4))
	add_child(g)
	return g

## Açık havadaki kül yağmurda yere iner; havada kalsa kar sanılır.
func kul_disarida(g: GPUParticles3D) -> void:
	g.set_meta("yagis", "kar")
	g.add_to_group("hava")
	Oyun.hava_ver(g)

## Kış: yağmur ve kar. Hangisinin yağacağını Oyun.hava seçer, ikisi birden yağmaz. merkez kutunun ortası, yari yarı boyları.
func kis(merkez: Vector3, yari: Vector3, yagmur := 420, kar := 420, eb: Node3D = self) -> void:
	for tur in 2:
		var p := ParticleProcessMaterial.new()
		p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		p.emission_box_extents = Vector3(yari.x, 0.2, yari.z)
		p.direction = Vector3(0.10, -1, 0.03) if tur == 0 else Vector3(0.3, -1, 0.1)
		p.spread = 1.5 if tur == 0 else 16.0
		var v := 9.0 if tur == 0 else 1.0
		p.initial_velocity_min = v * 0.85
		p.initial_velocity_max = v * 1.25
		p.gravity = Vector3.ZERO
		p.scale_min = 0.6
		p.scale_max = 1.5
		if tur == 1:
			p.turbulence_enabled = true
			p.turbulence_noise_strength = 0.35
			p.turbulence_noise_scale = 2.5
			p.turbulence_influence_min = 0.02
			p.turbulence_influence_max = 0.06
		var q := QuadMesh.new()
		q.size = Vector2(0.007, 0.34) if tur == 0 else Vector2(0.042, 0.042)
		var m := ShaderMaterial.new()
		m.shader = YAGMUR if tur == 0 else KUL
		if tur == 1:
			m.set_shader_parameter("renk", Color(0.86, 0.89, 0.96, 0.9))
		q.material = m
		var g := GPUParticles3D.new()
		g.process_material = p
		g.draw_pass_1 = q
		g.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY if tur == 0 else GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD
		g.amount = maxi(1, yagmur if tur == 0 else kar)
		g.lifetime = yari.y * 2.0 / (v * 1.02)
		g.preprocess = g.lifetime
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.position = merkez + Vector3(0, yari.y, 0)
		g.visibility_aabb = AABB(Vector3(-yari.x - 2, -yari.y * 2 - 2, -yari.z - 2), Vector3(yari.x * 2 + 4, yari.y * 2 + 4, yari.z * 2 + 4))
		eb.add_child(g)
		g.set_meta("yagis", "yagmur" if tur == 0 else "kar")
		g.add_to_group("hava")
		Oyun.hava_ver(g)

## Arkasında kış olan pencere: cam, çerçeve, denizlik.
func kis_cami(yer: Vector3, boy: Vector2, don := Vector3.ZERO, gok_rengi := "212b42", cerceve := "3a2a20") -> void:
	var g := grup(yer, don)
	var q := QuadMesh.new()
	q.size = boy
	var m := ShaderMaterial.new()
	m.shader = CAM
	m.set_shader_parameter("gurultu", GURULTU)
	m.set_shader_parameter("gok", Color(gok_rengi))
	m.set_shader_parameter("boy", boy)
	m.set_shader_parameter("tohum", fmod(absf(yer.x * 3.7 + yer.y * 1.3 + yer.z * 5.1), 17.0))
	var cam_ := ag(q, Vector3(0, 0, 0.012), m, g)
	cam_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam_.add_to_group("hava")
	Oyun.hava_ver(cam_)
	var a := malz(cerceve, {"desen": 2, "olcu": Vector2(1.4, 0.2), "kir": 0.5})
	for s: float in [-1.0, 1.0]:
		kutu(Vector3(0.07, boy.y + 0.14, 0.07), Vector3(s * (boy.x * 0.5 + 0.035), 0, 0.02), a, false, g)
		kutu(Vector3(boy.x + 0.14, 0.07, 0.07), Vector3(0, s * (boy.y * 0.5 + 0.035), 0.02), a, false, g)
	kutu(Vector3(0.035, boy.y, 0.04), Vector3(0, 0, 0.02), a, false, g)
	kutu(Vector3(boy.x, 0.035, 0.04), Vector3(0, boy.y * 0.18, 0.02), a, false, g)
	kutu(Vector3(boy.x + 0.24, 0.04, 0.17), Vector3(0, -boy.y * 0.5 - 0.08, 0.08), a, false, g)

## Havada duran tebeşir çizgisi; haczedilmiş eşyanın hatırası.
func tebesir(noktalar: Array, eb: Node3D = self, kal := 0.011) -> void:
	var mz := isikli("d9d6cc", 0.86, 0.96)
	mz.render_priority = 5 # mürekkep çizgisinin üstünde kalsın
	for i in noktalar.size() - 1:
		var a: Vector3 = noktalar[i] + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.006
		var b: Vector3 = noktalar[i + 1] + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.006
		var c := BoxMesh.new()
		c.size = Vector3(kal, a.distance_to(b) + kal, kal)
		var n := ag(c, (a + b) * 0.5, mz, eb)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var y := (b - a).normalized()
		n.quaternion = Quaternion(Vector3.UP, y) if absf(y.y) < 0.9999 else Quaternion.IDENTITY

func tebesir_kutu(boy: Vector3, yer: Vector3, eb: Node3D = self) -> void:
	var h := boy * 0.5
	for s: float in [-1.0, 1.0]:
		var y := h.y * s
		tebesir([yer + Vector3(-h.x, y, -h.z), yer + Vector3(h.x, y, -h.z), yer + Vector3(h.x, y, h.z), yer + Vector3(-h.x, y, h.z), yer + Vector3(-h.x, y, -h.z)], eb)
		for k: float in [-1.0, 1.0]:
			tebesir([yer + Vector3(h.x * s, -h.y, h.z * k), yer + Vector3(h.x * s, h.y, h.z * k)], eb)

func duvar_yazisi(yer: Vector3, don: Vector3, boy := 0.2, renk := "1a171b") -> void:
	# boya duvara işler: çıkartma, altındaki tuğlanın ve sıvanın biçimini alır
	var l := Decal.new()
	l.texture_albedo = BOYA
	l.modulate = Color(renk)
	l.size = Vector3(boy * 4.6, 0.24, boy * 4.6 * 0.625)
	l.basis = Basis.from_euler(don * (PI / 180.0)) * Basis(Vector3.BACK, deg_to_rad(3.0)) * Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN)
	l.position = yer
	l.upper_fade = 0.0
	l.lower_fade = 0.0
	l.normal_fade = 0.5
	l.name = "DuvarYazisi"
	add_child(l)

func oda(gen: float, der: float, yuk: float, zemin: Material, duvar: Material, tavan: Material) -> void:
	kutu(Vector3(gen + 0.4, 0.2, der + 0.4), Vector3(0, -0.1, 0), zemin, true)
	kutu(Vector3(gen + 0.4, 0.2, der + 0.4), Vector3(0, yuk + 0.1, 0), tavan)
	for s: float in [-1.0, 1.0]:
		kutu(Vector3(0.2, yuk, der + 0.4), Vector3(s * (gen * 0.5 + 0.1), yuk * 0.5, 0), duvar, true)
		kutu(Vector3(gen, yuk, 0.2), Vector3(0, yuk * 0.5, s * (der * 0.5 + 0.1)), duvar, true)

func engel(boy: Vector3, yer: Vector3) -> void: ## görünmez duvar
	var s := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = boy
	c.shape = b
	s.position = yer
	s.add_child(c)
	add_child(s)

# --- yığın: duran parçalar malzemeye göre tek ağda toplanır, ekran kartı az çağrıyla çizer
func grup(yer := Vector3.ZERO, don := Vector3.ZERO, eb: Node3D = self) -> Node3D:
	var n := Node3D.new()
	n.position = yer
	n.rotation_degrees = don
	n.set_meta("sabit", true)
	eb.add_child(n)
	return n

func birlestir() -> void:
	var yigin := {}
	_topla(self, Transform3D(), yigin)
	for k: Array in yigin:
		var p: Array = yigin[k]
		if p.size() < 2:
			continue
		var nokta := PackedVector3Array()
		var normal := PackedVector3Array()
		var sira := PackedInt32Array()
		for x: Array in p:
			var n: MeshInstance3D = x[0]
			var d := _bicim_dizi(n.mesh)
			var t: Transform3D = x[1] * Transform3D(Basis.from_scale(d[3]), Vector3.ZERO)
			var bas := nokta.size()
			nokta.append_array(t * (d[0] as PackedVector3Array))
			normal.append_array(Transform3D(t.basis.inverse().transposed(), Vector3.ZERO) * (d[1] as PackedVector3Array))
			var y0 := sira.size()
			sira.append_array(d[2])
			for i in range(y0, sira.size()):
				sira[i] += bas
			for c in n.get_children(): # çarpışma gövdesi kalsın
				if c is StaticBody3D:
					n.remove_child(c)
					add_child(c)
					c.transform = x[1]
			n.free()
		for i in normal.size():
			normal[i] = normal[i].normalized()
		var dz := []
		dz.resize(Mesh.ARRAY_MAX)
		dz[Mesh.ARRAY_VERTEX] = nokta
		dz[Mesh.ARRAY_NORMAL] = normal
		dz[Mesh.ARRAY_INDEX] = sira
		var ay := ArrayMesh.new()
		ay.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dz)
		var y := MeshInstance3D.new()
		y.mesh = ay
		y.material_override = k[0]
		y.cast_shadow = k[1]
		y.layers = k[2]
		y.name = "Yigin"
		add_child(y)

static var _kalip: Dictionary = {}

## Biçimin [nokta, normal, sıra, ölçek] dizileri. Ekran kartından geri okumak kartı bekletir;
## o yüzden temel biçimler işlemcide üretilir, yalnız birer kalıp okunur.
static func _bicim_dizi(m: Mesh) -> Array:
	if m is BoxMesh:
		if not _kalip.has("kup"):
			var b := BoxMesh.new()
			b.size = Vector3.ONE
			_kalip["kup"] = _bicim_oku(b)
		return _kalip["kup"] + [m.size]
	if m is SphereMesh and not m.is_hemisphere:
		var k := "kure%d,%d" % [m.radial_segments, m.rings]
		if not _kalip.has(k):
			var b := SphereMesh.new()
			b.radius = 1.0
			b.height = 2.0
			b.radial_segments = m.radial_segments
			b.rings = m.rings
			_kalip[k] = _bicim_oku(b)
		return _kalip[k] + [Vector3(m.radius, m.height * 0.5, m.radius)]
	if m is CylinderMesh and m.cap_top and m.cap_bottom:
		return _bicim_boru(m.bottom_radius, m.top_radius, m.height, m.radial_segments) + [Vector3.ONE]
	if m is CapsuleMesh:
		return _bicim_kapsul(m.radius, m.height, m.radial_segments) + [Vector3.ONE]
	if not m.has_meta("dizi"):
		m.set_meta("dizi", _bicim_oku(m))
	return m.get_meta("dizi") + [Vector3.ONE]

static func _bicim_oku(m: Mesh) -> Array:
	var a := m.surface_get_arrays(0)
	return [a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_INDEX]]

static func _bicim_boru(r0: float, r1: float, h: float, n: int) -> Array:
	var k := "boru%.4f,%.4f,%.4f,%d" % [r0, r1, h, n]
	if _kalip.has(k):
		return _kalip[k]
	var v := PackedVector3Array()
	var nr := PackedVector3Array()
	var s := PackedInt32Array()
	var e := (r0 - r1) / maxf(h, 0.0001)
	for i in n + 1: # yan yüz
		var a := TAU * i / n
		var y := Vector3(sin(a), 0, cos(a))
		v.append(y * r0 - Vector3(0, h * 0.5, 0))
		v.append(y * r1 + Vector3(0, h * 0.5, 0))
		var q := Vector3(y.x, e, y.z).normalized()
		nr.append(q)
		nr.append(q)
	for i in n:
		var b := i * 2
		s.append_array([b, b + 1, b + 2, b + 2, b + 1, b + 3])
	for u: float in [-1.0, 1.0]: # kapaklar
		var r := r0 if u < 0 else r1
		if r <= 0.0:
			continue
		var b := v.size()
		for i in n:
			var a := TAU * i / n
			v.append(Vector3(sin(a) * r, u * h * 0.5, cos(a) * r))
			nr.append(Vector3(0, u, 0))
		for i in range(1, n - 1):
			if u > 0:
				s.append_array([b, b + i + 1, b + i])
			else:
				s.append_array([b, b + i, b + i + 1])
	_kalip[k] = [v, nr, s]
	return _kalip[k]

static func _bicim_kapsul(r: float, h: float, n: int) -> Array:
	var k := "kapsul%d" % n
	if not _kalip.has(k): # birim yarım küreler; aradaki boy ötelemeyle açılır
		var ust := PackedVector3Array()
		var alt := PackedVector3Array()
		var s0 := PackedInt32Array()
		for j in 4:
			var f := PI * 0.5 * j / 3.0
			for i in n + 1:
				var a := TAU * i / n
				ust.append(Vector3(sin(a) * sin(f), cos(f), cos(a) * sin(f)))
		for j in 4:
			var f := PI * 0.5 * (1.0 + j / 3.0)
			for i in n + 1:
				var a := TAU * i / n
				alt.append(Vector3(sin(a) * sin(f), cos(f), cos(a) * sin(f)))
		for j in 7:
			for i in n:
				var b := j * (n + 1) + i
				var c := b + n + 1
				s0.append_array([c, b, c + 1, c + 1, b, b + 1])
		_kalip[k] = [ust, alt, s0]
	var q: Array = _kalip[k]
	var o := Basis.from_scale(Vector3.ONE * r)
	var u := Vector3(0, h * 0.5 - r, 0)
	return [Transform3D(o, u) * (q[0] as PackedVector3Array) + Transform3D(o, -u) * (q[1] as PackedVector3Array), (q[0] as PackedVector3Array) + (q[1] as PackedVector3Array), q[2]]

func _topla(eb: Node3D, t: Transform3D, yigin: Dictionary) -> void:
	for c in eb.get_children():
		if c.has_meta("oynar"):
			continue
		if c.get_class() == "MeshInstance3D" and c.get_script() == null and not c.has_meta("lamba"):
			var m: MeshInstance3D = c
			if m.material_override == null or m.mesh.get_surface_count() != 1 or m.get_children().any(func(x: Node) -> bool: return not x is StaticBody3D):
				continue
			var mz := m.material_override
			if mz is StandardMaterial3D and mz.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and mz.albedo_color.a < 0.9:
				continue
			if mz is ShaderMaterial and mz.shader != YUZEY:
				continue
			var k := [mz, m.cast_shadow, m.layers]
			if not yigin.has(k):
				yigin[k] = []
			yigin[k].append([m, t * m.transform])
		elif c.has_meta("sabit"):
			_topla(c, t * (c as Node3D).transform, yigin)

# --- ışık, duman
## Kaynaktan hedefe açılan tozlu ışık konisi.
func huzme(yer: Vector3, hedef: Vector3, r0: float, r1: float, renk: String, guc := 0.12, eb: Node3D = self) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = r0
	c.bottom_radius = r1
	c.height = yer.distance_to(hedef)
	c.radial_segments = 24
	c.rings = 1
	c.cap_top = false
	c.cap_bottom = false
	var m := ShaderMaterial.new()
	m.shader = HUZME
	m.set_shader_parameter("gurultu", GURULTU)
	m.set_shader_parameter("renk", Color(renk))
	m.set_shader_parameter("guc", guc)
	var n := ag(c, (yer + hedef) * 0.5, m, eb)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var y := (yer - hedef).normalized()
	n.quaternion = Quaternion(Vector3.UP, y) if absf(y.y) < 0.9999 else Quaternion.IDENTITY
	return n

func buhar(yer: Vector3, yon: Vector3, boy: float, adet: int, renk: Color, omur := 3.0, eb: Node3D = self) -> GPUParticles3D:
	var p := ParticleProcessMaterial.new()
	p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = boy * 0.18
	p.direction = yon.normalized()
	p.spread = 9.0
	p.initial_velocity_min = yon.length() * 0.75
	p.initial_velocity_max = yon.length() * 1.15
	p.gravity = Vector3(0.03, 0.05, 0)
	p.damping_min = 0.05
	p.damping_max = 0.12
	p.angle_min = -180
	p.angle_max = 180
	p.scale_min = 0.75
	p.scale_max = 1.3
	var e := Curve.new()
	e.add_point(Vector2(0, 0.25))
	e.add_point(Vector2(1, 1.0))
	var et := CurveTexture.new()
	et.curve = e
	p.scale_curve = et
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.18, 1.0])
	g.colors = PackedColorArray([Color(renk, 0.0), renk, Color(renk, 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = g
	p.color_ramp = gt
	var q := QuadMesh.new()
	q.size = Vector2.ONE * boy
	var m := ShaderMaterial.new()
	m.shader = BUHAR
	m.set_shader_parameter("gurultu", GURULTU)
	q.material = m
	var n := GPUParticles3D.new()
	n.process_material = p
	n.draw_pass_1 = q
	n.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD
	n.amount = adet
	n.lifetime = omur
	n.preprocess = omur
	n.position = yer
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var u := yon.length() * omur + boy * 2.0
	n.visibility_aabb = AABB(Vector3.ONE * -u, Vector3.ONE * u * 2.0)
	eb.add_child(n)
	return n

func yer_sisi(merkez: Vector3, boy: Vector2, renk: Color, kat := 2) -> void:
	for i in kat:
		var q := QuadMesh.new()
		q.size = boy
		q.orientation = PlaneMesh.FACE_Y
		var m := ShaderMaterial.new()
		m.shader = YER_SISI
		m.set_shader_parameter("gurultu", GURULTU)
		m.set_shader_parameter("renk", renk)
		ag(q, merkez + Vector3(i * 1.3, i * 0.17, i * 0.7), m).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func bez(yer: Vector3, boy: Vector2, renk: String, don := Vector3.ZERO, ruzgar := 0.08, eb: Node3D = self) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = boy
	q.subdivide_width = 7
	q.subdivide_depth = 7
	q.center_offset = Vector3(0, -boy.y * 0.5, 0)
	var k := "bez%s%s" % [renk, ruzgar]
	if not _malz.has(k):
		var m := ShaderMaterial.new()
		m.shader = BEZ
		m.set_shader_parameter("renk", Color(renk))
		m.set_shader_parameter("ruzgar", ruzgar)
		_malz[k] = m
	return ag(q, yer, _malz[k], eb, don)

func titret(l: Light3D) -> Light3D:
	_titrek.append([l, l.light_energy, randf() * 100.0])
	return l

func _physics_process(_d: float) -> void:
	if _titrek.is_empty() or not is_visible_in_tree():
		return
	var z := Time.get_ticks_msec() * 0.001
	for t: Array in _titrek:
		var s: float = z * 1.0 + t[2]
		var bozuk := sin(s * 0.9) * sin(s * 0.37) > 0.62 and sin(s * 41.0) + sin(s * 67.0) > 0.4
		(t[0] as Light3D).light_energy = t[1] * (0.25 if bozuk else 1.0 + 0.04 * sin(s * 13.0))
