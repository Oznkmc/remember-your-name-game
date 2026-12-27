class_name DaireAyrinti
extends Node3D
## Dairede yaşanmışlık: tebeşirden dolap ve palto, nefes sayacı, akan tavan, kapı önü, mutfak, köşeler.
## Kıpırdamayan her şey sonunda madde madde tek örgüde toplanır; oynayanlar d.oynar'a yazılır.

const KOVA := Vector3(-2.22, 0, 0.62)
const SAYAC := Vector3(0.09, 1.56, 2.885)
const DOLAP := Vector3(-0.95, 0, 2.90)
const BUZ := Vector3(-3.07, 0, 1.55)
const MUM := Vector3(-3.235, 0.625, -0.17)
var d: Daire
var s: Node3D                    ## birleşecekler
var _r := RandomNumberGenerator.new()

func kur() -> void:
	_r.seed = 31
	s = Node3D.new()
	add_child(s)
	_dolap()
	_kapi_onu()
	_sayac()
	_sizinti()
	_basucu()
	_koltuk_yani()
	_masa_yani()
	_mutfak()
	_koseler()
	_teller()
	_fotograflar()
	_buzdolabi()
	_birlestir()

# --- yardımcılar
func _gr(yer: Vector3, don := Vector3.ZERO, eb: Node3D = null) -> Node3D:
	return d.grup(yer, don, eb if eb else s)

func _ayri(n: Node3D) -> Node3D:
	n.set_meta("ayri", true)
	return n

func _leke(tur: int, yer: Vector3, boy: Vector2, don: Vector3, guc := 1.0, eb: Node3D = self) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = boy
	var m := ShaderMaterial.new()
	m.shader = preload("res://golgelendirici/leke_gercek.gdshader")
	m.set_shader_parameter("gurultu", preload("res://gorsel/gurultu.png"))
	m.set_shader_parameter("tur", tur)
	m.set_shader_parameter("boy", boy)
	m.set_shader_parameter("tohum", _r.randf())
	m.set_shader_parameter("guc", guc)
	var n := d.ag(q, yer, m, eb, don)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_ayri(n)
	return n

## Izgaradan örgü: f(u, v) -> nokta.
func _yuzey(nu: int, nv: int, f: Callable) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in nv + 1:
		for i in nu + 1:
			st.set_uv(Vector2(float(i) / nu, float(j) / nv))
			st.add_vertex(f.call(float(i) / nu, float(j) / nv))
	for j in nv:
		for i in nu:
			var b := j * (nu + 1) + i
			for k: int in [b, b + nu + 1, b + 1, b + 1, b + nu + 1, b + nu + 2]:
				st.add_index(k)
	st.generate_normals()
	return st.commit()

func _gur(tohum: int, sik := 1.0) -> FastNoiseLite:
	var g := FastNoiseLite.new()
	g.seed = tohum
	g.frequency = sik
	return g

func _iki_yuz(m: StandardMaterial3D) -> StandardMaterial3D:
	var k := "iki" + str(m.get_instance_id())
	if not d._p.has(k):
		var y := m.duplicate() as StandardMaterial3D
		y.cull_mode = BaseMaterial3D.CULL_DISABLED
		d._p[k] = y
	return d._p[k]

func _birlestir() -> void:
	var y := {}
	for n: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		if n.has_meta("ayri") or n.material_override == null or n.get_child_count() > 0:
			continue
		y.get_or_add(n.material_override, []).append(n)
	var ters := global_transform.affine_inverse()
	for mz: Material in y:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for n: MeshInstance3D in y[mz]:
			st.append_from(n.mesh, 0, ters * n.global_transform)
			n.queue_free()
		var o := MeshInstance3D.new()
		o.mesh = st.commit()
		o.material_override = mz
		o.gi_mode = GeometryInstance3D.GI_MODE_STATIC
		add_child(o)

# --- haczedilen dolabın resmi ve içine asılan palto
## Tebeşir çizgisi: duvarın üstünden, lambrinin üstünden giderek.
func _tebesir(g: Node3D, noktalar: Array, kal := 0.011) -> void:
	for i in noktalar.size() - 1:
		var a: Vector2 = noktalar[i]
		var b: Vector2 = noktalar[i + 1]
		var uz := a.distance_to(b)
		var n := maxi(2, int(uz / 0.06))
		var yan := (b - a).normalized().orthogonal()
		var g1 := _gur(_r.randi() % 9000, 3.0)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in n + 1:
			var v := float(j) / n
			var p := a.lerp(b, v) + yan * (0.010 * g1.get_noise_1d(v * uz) + 0.0025 * g1.get_noise_1d(v * uz * 9.0 + 50.0))
			var z := 0.0035 if p.y > 0.965 else (0.052 if p.y > 0.90 else 0.0285 if p.y > 0.13 else 0.0365)
			for k: float in [-1.0, 1.0]:
				var q := p + yan * kal * 0.5 * k
				st.set_uv(Vector2(v * uz, k * 0.5 + 0.5))
				st.set_normal(Vector3.BACK)
				st.add_vertex(Vector3(q.x, q.y, z))
		for j in n:
			for k: int in [j * 2, j * 2 + 1, j * 2 + 2, j * 2 + 1, j * 2 + 3, j * 2 + 2]:
				st.add_index(k)
		d.ag(st.commit(), Vector3.ZERO, _tebesir_mz(), g)

func _tebesir_mz() -> ShaderMaterial:
	if not d._p.has("tebesir"):
		var m := ShaderMaterial.new()
		m.shader = preload("res://golgelendirici/leke_gercek.gdshader")
		m.set_shader_parameter("gurultu", preload("res://gorsel/gurultu.png"))
		m.set_shader_parameter("tur", 4)
		d._p["tebesir"] = m
	return d._p["tebesir"]

func _dolap() -> void:
	var g := _gr(DOLAP, Vector3(0, 180, 0)) # yerel +x bakana göre sağ
	var v := func(l: Array) -> Array: return l.map(func(p: Array) -> Vector2: return Vector2(p[0], p[1]))
	for k in 2: # el iki kez geçmiş
		_tebesir(g, v.call([[-0.50, 0.10], [-0.50, 2.02], [0.50, 2.02], [0.50, 0.10], [-0.50, 0.10]]))
	_tebesir(g, v.call([[-0.56, 2.02], [-0.53, 2.10], [0.53, 2.10], [0.56, 2.02]]))
	_tebesir(g, v.call([[0.0, 0.10], [0.0, 2.02]]))
	_tebesir(g, v.call([[-0.44, 0.10], [-0.44, 0.02], [-0.38, 0.02], [-0.38, 0.10]]))
	_tebesir(g, v.call([[0.44, 0.10], [0.44, 0.02], [0.38, 0.02], [0.38, 0.10]]))
	_tebesir(g, v.call([[0.07, 0.20], [0.07, 0.95], [0.43, 0.95], [0.43, 0.20], [0.07, 0.20]]), 0.007)
	_tebesir(g, v.call([[0.07, 1.06], [0.07, 1.93], [0.43, 1.93], [0.43, 1.06], [0.07, 1.06]]), 0.007)
	# açık kanat
	_tebesir(g, v.call([[-0.50, 2.02], [-0.74, 1.94], [-0.74, 0.18], [-0.50, 0.10]]))
	_tebesir(g, v.call([[-0.54, 1.90], [-0.70, 1.85], [-0.70, 0.28], [-0.54, 0.22]]), 0.006)
	# içerideki sırık ve boş askılar
	_tebesir(g, v.call([[-0.50, 1.90], [0.0, 1.90]]), 0.014)
	for x: float in [-0.43, -0.07]:
		_tebesir(g, v.call([[x, 1.905], [x + 0.008, 1.86], [x - 0.035, 1.80], [x + 0.04, 1.80], [x + 0.008, 1.86]]), 0.006)
	var kp := []
	for i in 13: # kapak topuzu
		kp.append([0.045 + 0.018 * cos(TAU * i / 12.0), 1.02 + 0.018 * sin(TAU * i / 12.0)])
	_tebesir(g, v.call(kp), 0.006)
	_leke(2, DOLAP + Vector3(0.24, 0.0045, -0.24), Vector2(0.52, 0.34), Vector3(-90, 0, 0), 0.8)
	_palto(_gr(Vector3(-0.255, 1.90, 0.0), Vector3.ZERO, g))

## Tahta askıda yıpranmış yün palto: omuzdan düşer, eteğe doğru kıvrılır.
func _palto(g: Node3D) -> void:
	var ah := d.madde("4a301c", 0.5)
	d.kivrim([Vector3(0, -0.085, 0.10), Vector3(0, -0.045, 0.10), Vector3(0.012, -0.012, 0.07), Vector3(0, 0.004, 0.045), Vector3(0, -0.012, 0.018)], 0.0022, d.madde("8b8780", 0.3, 1.0), g)
	d.kivrim([Vector3(-0.19, -0.150, 0.10), Vector3(-0.10, -0.105, 0.10), Vector3(0, -0.088, 0.10), Vector3(0.10, -0.105, 0.10), Vector3(0.19, -0.150, 0.10)], 0.011, ah, g)
	var yun := _iki_yuz(d.dokulu("poly_wool_herringbone", "1k", 0.30, "6e675c"))
	var n1 := _gur(5, 1.0)
	var en := Curve.new()
	en.max_value = 1.0
	for p: Array in [[0.0, 0.075], [0.05, 0.115], [0.11, 0.205], [0.17, 0.222], [0.45, 0.205], [0.62, 0.215], [1.0, 0.275]]:
		en.add_point(Vector2(p[0], p[1]))
	var govde := func(u: float, v: float) -> Vector3:
		var a := u * TAU
		var w := en.sample(v)
		var der := lerpf(0.045, 0.095, smoothstep(0.0, 0.35, v)) + 0.02 * v
		var kv := smoothstep(0.25, 1.0, v) * (0.020 * sin(a * 7.0 + 2.5 * n1.get_noise_2d(a, v * 1.2)) + 0.030 * n1.get_noise_2d(cos(a) * 1.4 + 7.0, sin(a) * 1.4 + v))
		kv += 0.008 * n1.get_noise_2d(a * 3.0, v * 6.0)
		var x := (w + kv) * signf(cos(a)) * pow(absf(cos(a)), 0.75)
		var z := 0.118 + (der + kv) * sin(a)
		return Vector3(x + 0.012 * v, -0.095 - v * 1.10 - 0.055 * smoothstep(0.03, 0.17, absf(x)) * (1.0 - v) + 0.012 * n1.get_noise_1d(a * 2.0) * v, maxf(z, 0.034 if v < 0.72 else 0.058))
	d.koy(_yuzey(96, 60, govde), Vector3.ZERO, yun, g)
	for y: float in [-1.0, 1.0]: # kollar
		var kol := func(u: float, v: float) -> Vector3:
			var a := u * TAU
			var o := Vector3(y * (0.200 + 0.055 * smoothstep(0.0, 0.4, v) - 0.012 * v), -0.165 - v * 0.60, 0.115 + 0.035 * sin(v * 2.2) + 0.025 * v * v)
			var w := lerpf(0.062, 0.056, v) + 0.006 * sin(v * 34.0 + a + y) * smoothstep(0.35, 0.5, v) * smoothstep(0.75, 0.55, v) + 0.005 * n1.get_noise_2d(a * 2.0 + y * 9.0, v * 5.0)
			w *= smoothstep(-0.02, 0.10, v)
			return o + Vector3(cos(a) * w * 0.82, 0.02 * sin(a) * (1.0 - v), sin(a) * w)
		d.koy(_yuzey(24, 40, kol), Vector3.ZERO, yun, g)
		d.koy(_yuzey(24, 1, func(u: float, v: float) -> Vector3: return Vector3(y * 0.243 + cos(u * TAU) * 0.048 * (1.0 - v), -0.752, 0.168 + sin(u * TAU) * 0.056 * (1.0 - v))), Vector3.ZERO, d.madde("0b0a09", 1.0), g)
		# yaka: devrik, boyna doğru kalkık
		d.koy(_yuzey(8, 14, func(u: float, v: float) -> Vector3:
			var gen := 0.085 * sin(minf(v * 1.25 + 0.18, 1.0) * PI * 0.92) * (1.0 - 0.35 * v)
			return Vector3(y * (0.012 + 0.052 * (1.0 - v) + u * gen), -0.075 - v * 0.36 + 0.03 * u * (1.0 - v), 0.168 + 0.052 * smoothstep(0.0, 0.3, v) + 0.012 * sin(u * PI) - 0.020 * u)), Vector3.ZERO, yun, g)
		d.blok(Vector3(0.125, 0.045, 0.010), Vector3(y * 0.115 + 0.006, -0.70, 0.224), yun, false, g, Vector3(4, y * 13.0, y * -5.0)) # cep kapağı
	for i in 3:
		d.boru(0.013, 0.005, Vector3(0.028, -0.50 - i * 0.155, 0.232 + i * 0.003), d.madde("1d1512", 0.3), g, Vector3(90, 0, 0))
	d.blok(Vector3(0.0035, 0.66, 0.004), Vector3(-0.004, -0.82, 0.229), d.madde("0b0a09", 1.0), false, g, Vector3(-1.2, 0, 0.6))
	# atkı: bir ucu cepten sarkar
	var ork := _iki_yuz(d.dokulu("knitted_fleece", "1k", 0.35, "7a3b30"))
	for y: float in [-1.0, 1.0]:
		var uz := 0.62 if y > 0.0 else 0.47
		d.koy(_yuzey(12, 30, func(u: float, v: float) -> Vector3:
			var x := y * lerpf(0.045, 0.085, smoothstep(0.0, 0.3, v)) + (u - 0.5) * lerpf(0.07, 0.105, v)
			return Vector3(x, -0.052 - v * uz - 0.01 * absf(u - 0.5), lerpf(0.135, 0.246, smoothstep(0.0, 0.18, v)) + 0.010 * sin(u * 9.0 + v * 3.0 + y) + 0.006 * n1.get_noise_2d(u * 4.0, v * 7.0 + y))), Vector3.ZERO, ork, g)
		for i in 11: # saçak
			d.boru(0.0022, 0.045, Vector3(y * 0.085 + (i / 10.0 - 0.5) * 0.10, -0.075 - uz, 0.246 + 0.010 * sin(i * 0.9 + 3.0 + y)), ork, g, Vector3(_r.randf_range(-8, 8), 0, _r.randf_range(-9, 9)))
	d.kivrim([Vector3(-0.06, -0.056, 0.135), Vector3(-0.03, -0.045, 0.085), Vector3(0.03, -0.045, 0.085), Vector3(0.06, -0.056, 0.135)], 0.022, ork, g)

# --- kapı önü: gazetenin üstünde ıslak ayakkabılar, şemsiye
func _kapi_onu() -> void:
	var g := _gr(Vector3(-0.72, 0, 2.66), Vector3(0, 6, 0))
	_gazete(g, Vector3(0, 0.003, 0), 0.0, 2)
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://gorsel/ayakkabi_diffuse.png")
	m.albedo_color = Color(0.42, 0.36, 0.33)
	m.roughness = 0.42
	m.normal_enabled = true
	m.normal_texture = load("res://gorsel/ayakkabi_normal.png")
	for a: Array in [["sol", -0.085, 0.02, 172], ["sag", 0.075, -0.015, 191]]:
		var n := d.koy(load("res://modeller/deniz/ayakkabi_%s.obj" % a[0]), Vector3(a[1], 0.008, a[2]), m, g, Vector3(0, a[3], 0))
		n.scale = Vector3.ONE * 1.06
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		_ayri(n)
	# şemsiye, dolapla sayaç arasında duvara dayalı
	var u := _gr(Vector3(-0.13, 0, 2.70), Vector3(10, 0, 3))
	var kt := d.madde("121214", 0.75)
	d.boru(0.004, 0.10, Vector3(0, 0.05, 0), d.madde("8b8780", 0.35, 1.0), u)
	d.koy(_yuzey(40, 16, func(x: float, v: float) -> Vector3:
		var a := x * TAU
		var w := (0.012 + 0.034 * sin(pow(v, 0.7) * PI * 0.86)) * (1.0 + 0.22 * sin(a * 8.0 + v * 5.0))
		return Vector3(cos(a) * w, 0.09 + v * 0.60, sin(a) * w)), Vector3.ZERO, _iki_yuz(kt), u)
	d.boru(0.006, 0.16, Vector3(0, 0.75, 0), d.madde("8b8780", 0.35, 1.0), u)
	var sp := []
	for i in 11:
		var a := PI * i / 10.0
		sp.append(Vector3(-0.036 + 0.036 * cos(a), 0.86 + 0.036 * sin(a), 0))
	d.kivrim([Vector3(0, 0.80, 0)] + sp + [Vector3(-0.072, 0.845, 0)], 0.010, d.madde("3a2114", 0.35), u)
	_leke(2, Vector3(-0.13, 0.0042, 2.66), Vector2(0.24, 0.20), Vector3(-90, 0, 0), 0.9)

func _gazete(eb: Node3D, y: Vector3, don: float, kat := 1) -> void:
	for k in kat:
		var g := _gur(_r.randi() % 999, 2.0)
		var n := _yuzey(10, 8, func(u: float, v: float) -> Vector3: return Vector3((u - 0.5) * 0.56, 0.0015 + 0.006 * absf(g.get_noise_2d(u * 2.0, v * 2.0)) + 0.005 * pow(absf(u - 0.5) * 2.0, 4.0), (v - 0.5) * 0.40))
		d.koy(n, y + Vector3(0.012 * k, 0.003 * k, 0.01 * k), _gazete_mz(), eb, Vector3(0, don + 5.0 * k, 0))

## Okunmayan gazete dokusu: sütunlar ve başlıklar, yazı değil iz.
func _gazete_mz() -> StandardMaterial3D:
	if not d._p.has("gazete"):
		var r := RandomNumberGenerator.new()
		r.seed = 8
		var im := Image.create(256, 192, true, Image.FORMAT_RGB8)
		im.fill(Color(0.60, 0.56, 0.46))
		for s2 in 2:
			for c in 3:
				var x0 := 8 + s2 * 128 + c * 38
				var yy := 10
				if c == 0:
					im.fill_rect(Rect2i(x0, 8, 110, 7), Color(0.16, 0.15, 0.14))
				yy = 22
				while yy < 182:
					if r.randf() < 0.05:
						var h := r.randi_range(14, 30)
						im.fill_rect(Rect2i(x0, yy, 33, mini(h, 182 - yy)), Color(0.30, 0.28, 0.25))
						yy += h + 3
					else:
						im.fill_rect(Rect2i(x0, yy, r.randi_range(20, 33), 1), Color(0.33, 0.31, 0.28))
						yy += 3
		im.generate_mipmaps()
		var m := StandardMaterial3D.new()
		m.albedo_texture = ImageTexture.create_from_image(im)
		m.roughness = 0.95
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		d._p["gazete"] = m
	return d._p["gazete"]

# --- nefes sayacı: kiracı aldığı havayı öder
func _sayac() -> void:
	var g := _gr(SAYAC, Vector3(0, 180, 0))
	var pr := d.madde("7d6334", 0.38, 0.9)
	var kr := d.madde("2f3230", 0.55, 0.5)
	d.blok(Vector3(0.20, 0.34, 0.022), Vector3(0, -0.02, 0.008), d.madde("2b1c12", 0.5), false, g)
	d.koy(d.torna([[0.0, 0.0], [0.084, 0.0], [0.088, 0.008], [0.088, 0.046], [0.082, 0.056], [0.074, 0.056], [0.074, 0.046], [0.0, 0.046]]), Vector3(0, 0.035, 0.016), kr, g, Vector3(90, 0, 0))
	d.koy(d.torna([[0.072, 0.046], [0.073, 0.060], [0.080, 0.061], [0.085, 0.055]]), Vector3(0, 0.035, 0.016), pr, g, Vector3(90, 0, 0))
	d.boru(0.073, 0.002, Vector3(0, 0.035, 0.0635), d.madde("b5ab90", 0.45, 0.0, 0.0, 9.0), g, Vector3(90, 0, 0))
	for i in 25:
		var a := deg_to_rad(210.0 - i * 10.0)
		var uz := 0.012 if i % 6 == 0 else 0.006
		d.blok(Vector3(uz, 0.0014 if i % 6 else 0.0024, 0.0006), Vector3(cos(a) * (0.066 - uz * 0.5), 0.035 + sin(a) * (0.066 - uz * 0.5), 0.0648), d.madde("8a2a1c" if i > 19 else "1a1816", 0.7), false, g, Vector3(0, 0, rad_to_deg(a)))
	var ib := _gr(Vector3(0, 0.035, 0.0665), Vector3.ZERO, g)
	_ayri(d.blok(Vector3(0.062, 0.0024, 0.0010), Vector3(0.022, 0, 0), d.madde("120f0d", 0.5), false, ib))
	_ayri(d.boru(0.0055, 0.004, Vector3.ZERO, pr, ib, Vector3(90, 0, 0)))
	d.oynar["ibre"] = ib
	# rakam tamburları
	d.blok(Vector3(0.076, 0.020, 0.003), Vector3(0, 0.010, 0.0650), d.madde("0d0c0c", 0.5), false, g)
	var y := Label3D.new()
	y.text = "48213"
	y.font_size = 64
	y.pixel_size = 0.00024
	y.outline_size = 0
	y.modulate = Color("cfc6ac")
	y.shaded = true
	y.position = Vector3(0, 0.010, 0.0672)
	y.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	g.add_child(y)
	d.oynar["sayi"] = y
	var c := d.ag(d.torna([[0.0, 0.007], [0.045, 0.005], [0.073, 0.0]]), Vector3(0, 0.035, 0.0690), d.cam("dfeaf0", 0.07), g, Vector3(90, 0, 0))
	_ayri(c).set("cast_shadow", GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	# hava deliği, kurşun mühür, tavandaki boruya giden hat
	for i in 5:
		d.blok(Vector3(0.060, 0.0035, 0.004), Vector3(0, -0.085 - i * 0.011, 0.0195), d.madde("0b0a09", 1.0), false, g)
	d.kivrim([Vector3(0.060, -0.045, 0.045), Vector3(0.080, -0.075, 0.034), Vector3(0.078, -0.105, 0.026)], 0.0010, d.madde("8b8780", 0.4, 0.9), g)
	d.boru(0.0085, 0.005, Vector3(0.078, -0.112, 0.026), d.madde("7a1f1a", 0.5), g, Vector3(90, 0, 0))
	d.boru(0.010, 1.10, Vector3(0, 0.67, 0.040), pr, g)
	d.boru(0.015, 0.022, Vector3(0, 0.132, 0.040), pr, g)
	for h: float in [0.45, 0.95]:
		d.blok(Vector3(0.046, 0.016, 0.004), Vector3(0, h, 0.050), kr, false, g)
		d.blok(Vector3(0.012, 0.016, 0.05), Vector3(0.018, h, 0.026), kr, false, g)

# --- akan tavan ve kova
func _sizinti() -> void:
	_leke(0, Vector3(KOVA.x, Daire.Y - 0.0035, KOVA.z), Vector2(1.7, 1.45), Vector3(90, 20, 0))
	_leke(0, Vector3(-3.392, 2.42, 1.05), Vector2(1.3, 0.9), Vector3(0, 90, 0), 0.8)
	var g := _gr(KOVA)
	var em := _iki_yuz(d.madde("a9a794", 0.24, 0.0, 0.0, 7.0))
	d.koy(d.torna([[0.0, 0.006], [0.098, 0.006], [0.100, 0.0], [0.104, 0.008], [0.142, 0.235]]), Vector3.ZERO, em, g)
	var kn := TorusMesh.new()
	kn.inner_radius = 0.1385
	kn.outer_radius = 0.1465
	d.koy(kn, Vector3(0, 0.236, 0), d.madde("1d2a3a", 0.3), g)
	for i in 5: # dökülmüş emaye
		var a := _r.randf() * TAU
		var y := _r.randf_range(0.03, 0.21)
		var rr := lerpf(0.104, 0.142, (y - 0.008) / 0.227)
		d.koy(d._top(0.012), Vector3(cos(a) * rr, y, sin(a) * rr), d.madde("241a16", 0.8, 0.3), g, Vector3(0, -rad_to_deg(a), 0)).scale = Vector3(0.12, _r.randf_range(0.7, 1.5), _r.randf_range(0.6, 1.2))
	var sap := []
	for i in 15:
		var a := PI * i / 14.0
		sap.append(Vector3(0.147 * cos(a), 0.215 - 0.060 * sin(a), 0.148 * sin(a) + 0.004)) # yana yatmış
	d.kivrim(sap, 0.0030, d.madde("6f6a60", 0.4, 1.0), g)
	var su := StandardMaterial3D.new()
	su.albedo_color = Color(0.030, 0.027, 0.020)
	su.roughness = 0.04
	su.metallic_specular = 0.6
	var sd := d.boru(0.128, 0.002, Vector3(KOVA.x, 0.13, KOVA.z), su, self)
	sd.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	d.oynar["kova_su"] = sd
	_leke(2, KOVA + Vector3(0.07, 0.0045, -0.05), Vector2(0.62, 0.55), Vector3(-90, 0, 0), 0.75)
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var cs := CylinderShape3D.new()
	cs.radius = 0.15
	cs.height = 0.24
	c.shape = cs
	c.position.y = 0.12
	b.add_child(c)
	b.position = KOVA
	add_child(b)

# --- başucu: ilaç, su, mum; yerde terlik ve yarım kitaplar
func _basucu() -> void:
	var y := 0.625
	for a: Array in [[-2.93, -0.21, 0.020, 0.058], [-2.965, -0.165, 0.016, 0.044]]:
		var g := _gr(Vector3(a[0], y, a[1]))
		_ayri(d.koy(d.torna([[0.0, 0.0], [a[2], 0.0], [a[2] + 0.001, a[3] * 0.75], [a[2] * 0.6, a[3] * 0.9], [a[2] * 0.6, a[3]]]), Vector3.ZERO, d.cam("5a2c10", 0.72), g))
		d.boru(a[2] * 0.72, 0.012, Vector3(0, a[3] + 0.003, 0), d.madde("1b1a1a", 0.5), g)
		d.boru(a[2] + 0.0014, a[3] * 0.40, Vector3(0, a[3] * 0.36, 0), d.madde("b9ae92", 0.9), g)
	d.koy(d._top(0.0052), Vector3(-2.915, y + 0.003, -0.165), d.madde("b8b2a2", 0.6), s).scale.y = 0.5
	_bardak(Vector3(-2.945, y, -0.56), 0.55, Color("6f8a90"))
	# şişeye dikilmiş mum
	var m := _gr(MUM)
	_ayri(d.koy(d.torna([[0.0, 0.0], [0.030, 0.0], [0.032, 0.006], [0.032, 0.085], [0.024, 0.108], [0.012, 0.125], [0.012, 0.158], [0.014, 0.160]]), Vector3.ZERO, d.cam("31432a", 0.78), m))
	var bm := d.madde("b9ac8c", 0.42)
	d.boru(0.0095, 0.075, Vector3(0, 0.192, 0), bm, m)
	d.koy(d._top(0.0135), Vector3(0, 0.160, 0), bm, m).scale.y = 0.6
	for i in 5:
		var a := i * 1.35
		d.koy(d._top(0.0055), Vector3(cos(a) * 0.0135, 0.150 - 0.013 * (i % 3), sin(a) * 0.0135), bm, m).scale = Vector3(0.8, 2.6 + (i % 2), 0.8)
	d.boru(0.0010, 0.012, Vector3(0, 0.235, 0), d.madde("0b0a09", 1.0), m)
	var al := QuadMesh.new()
	al.size = Vector2(0.030, 0.062)
	var am := ShaderMaterial.new()
	am.shader = preload("res://golgelendirici/alev_gercek.gdshader")
	var an := d.ag(al, MUM + Vector3(0, 0.264, 0), am, self)
	an.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	an.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	an.visible = false
	d.oynar["alev"] = an
	var l := d.isik(MUM + Vector3(0.03, 0.30, 0.02), "ff9a45", 0.75, 2.6, false, self)
	l.visible = false
	l.light_size = 0.02
	d.oynar["mum_isik"] = l
	# terlikler: biri düzgün, öbürü çıktığı gibi
	var kc := d.dokulu("rough_linen", "1k", 0.27, "6b5140")
	for a: Array in [[-2.27, -1.12, 84.0, 0.0], [-2.20, -0.93, 121.0, 0.0]]:
		var g := _gr(Vector3(a[0], 0.010, a[1]), Vector3(0, a[2], a[3]))
		d.koy(d._top(1.0), Vector3.ZERO, d.madde("2a1d16", 0.8), g).scale = Vector3(0.046, 0.011, 0.132)
		d.koy(_yuzey(18, 12, func(u: float, v: float) -> Vector3:
			var q := (u - 0.5) * PI
			var w := 0.046 * sqrt(maxf(1.0 - pow((v - 0.45) * 1.05, 2.0) * 1.4, 0.05))
			return Vector3(sin(q) * w, 0.004 + cos(q) * 0.046 * pow(sin(clampf(v * 0.9 + 0.1, 0.0, 1.0) * PI), 0.45) * (1.0 - 0.30 * v), 0.005 + v * 0.125)), Vector3.ZERO, _iki_yuz(kc), g)
	_kitap_yigini(Vector3(-2.31, 0, -0.52), 4, 17)
	_leke(1, Vector3(-1.08, 0.0032, -1.78), Vector2(2.9, 0.78), Vector3(-90, 8, 0))

func _bardak(y: Vector3, dolu: float, renk: Color) -> void:
	var g := _gr(y)
	_ayri(d.koy(d.torna([[0.0, 0.004], [0.026, 0.004], [0.026, 0.0], [0.029, 0.0], [0.034, 0.095], [0.0325, 0.095], [0.0275, 0.008], [0.0, 0.008]]), Vector3.ZERO, d.cam("e4eef0", 0.13), g))
	if dolu > 0.0:
		_ayri(d.boru(0.0275, 0.085 * dolu, Vector3(0, 0.008 + 0.0425 * dolu, 0), d.cam(renk.to_html(false), 0.30), g, Vector3.ZERO, 0.0305))

func _kitap_yigini(y: Vector3, n: int, toh: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = toh
	var h := y.y
	for i in n:
		var b := Vector3(r.randf_range(0.13, 0.17), r.randf_range(0.018, 0.042), r.randf_range(0.19, 0.24))
		var g := _gr(Vector3(y.x + r.randf_range(-0.014, 0.014), h, y.z + r.randf_range(-0.014, 0.014)), Vector3(0, r.randf_range(-22, 22) + toh * 13.0, 0))
		var mz := d.madde(["3b2a22", "2b3436", "4c3d2a", "43201d", "2c3527"][r.randi() % 5], 0.72)
		for k: float in [0.0015, b.y - 0.0015]:
			d.blok(Vector3(b.x, 0.003, b.z), Vector3(0, k, 0), mz, false, g)
		d.blok(Vector3(0.004, b.y, b.z), Vector3(-b.x * 0.5, b.y * 0.5, 0), mz, false, g)
		d.blok(Vector3(b.x - 0.008, b.y - 0.006, b.z - 0.010), Vector3(0.001, b.y * 0.5, 0), d.madde("a3977c", 0.95), false, g)
		h += b.y

# --- koltuğun yanı: sehpa yerine gazete yığını, yarım çay, şişeler
func _koltuk_yani() -> void:
	var g := _gr(Vector3(1.01, 0.012, 0.40), Vector3(0, 11, 0))
	var kn := d.madde("97907a", 0.95, 0.0, 0.0, 14.0)
	var kn2 := d.madde("857c64", 0.95, 0.0, 0.0, 14.0)
	var h := 0.0
	for i in 21:
		var y := _r.randf_range(0.010, 0.022)
		d.blok(Vector3(0.40 + _r.randf_range(-0.008, 0.008), y - 0.0015, 0.29 + _r.randf_range(-0.006, 0.006)), Vector3(_r.randf_range(-0.012, 0.012), h + y * 0.5, _r.randf_range(-0.012, 0.012)), kn if i % 3 else kn2, false, g, Vector3(0, _r.randf_range(-4, 4), 0))
		h += y
	_gazete(g, Vector3(0, h, 0), 90.0)
	(g.get_child(g.get_child_count() - 1) as Node3D).scale = Vector3(0.52, 1, 1.0)
	var ip := d.madde("6d5636", 0.95)
	for x: float in [-0.10, 0.11]:
		for z: float in [-1.0, 1.0]:
			d.blok(Vector3(0.004, h * 0.62, 0.004), Vector3(x, h * 0.31, z * 0.160), ip, false, g)
		d.blok(Vector3(0.004, 0.004, 0.32), Vector3(x, h * 0.62, 0), ip, false, g)
	# ince belli bardak
	var c := _gr(Vector3(0.05, h + 0.006, 0.02), Vector3.ZERO, g)
	d.koy(d.torna([[0.0, 0.003], [0.030, 0.003], [0.052, 0.010], [0.054, 0.013], [0.050, 0.012], [0.028, 0.006], [0.0, 0.006]]), Vector3.ZERO, d.madde("a7a08c", 0.25), c)
	_ayri(d.koy(d.torna([[0.0, 0.0], [0.021, 0.0], [0.023, 0.010], [0.018, 0.038], [0.020, 0.058], [0.026, 0.080], [0.0248, 0.080], [0.0188, 0.058], [0.0168, 0.038], [0.0, 0.006]]), Vector3(0, 0.006, 0), d.cam("e8eeee", 0.14), c))
	var cy := d.koy(d.torna([[0.0, 0.0], [0.0195, 0.002], [0.0215, 0.010], [0.0165, 0.038], [0.0178, 0.050], [0.0, 0.050]]), Vector3(0, 0.0065, 0), d.cam("5a1c08", 0.86), c)
	_ayri(cy)
	d.oynar["cay"] = cy
	d.blok(Vector3(0.006, 0.0012, 0.075), Vector3(0.036, 0.0135, 0.005), d.madde("a5a49c", 0.25, 1.0), false, c, Vector3(6, 34, 0))
	d.engel(Vector3(0.36, h, 0.27), Vector3(1.01, h * 0.5, 0.40))
	_sise(Vector3(1.30, 0.0, 0.62), Vector3.ZERO, 0.25) # yanında yatan boşu Cop kurar, atılabilir

func _sise(y: Vector3, don: Vector3, dolu: float, eb: Node3D = null) -> Node3D:
	var g := _gr(y, don, eb)
	_ayri(d.koy(d.torna([[0.0, 0.010], [0.034, 0.0], [0.036, 0.008], [0.036, 0.170], [0.028, 0.200], [0.0135, 0.226], [0.0125, 0.278], [0.0150, 0.280], [0.0150, 0.292], [0.0110, 0.292]]), Vector3.ZERO, d.cam("3c5240", 0.55), g))
	d.boru(0.0365, 0.075, Vector3(0, 0.095, 0), d.madde("a49a80", 0.9), g)
	if dolu > 0.0:
		_ayri(d.boru(0.033, 0.2 * dolu, Vector3(0, 0.006 + 0.1 * dolu, 0), d.cam("8a7a4a", 0.4), g))
	return g

# --- masanın yanı: tel sepet, buruşturulmuş kâğıtlar; dolabın üstünde fötr
func _masa_yani() -> void:
	var g := d.grup(Cop.SEPET, Vector3.ZERO, self) # taşınır, boşaltılır
	d.oynar["sepet"] = g
	var tel := d.madde("8f8c80", 0.55, 0.25)
	for h: float in [0.004, 0.10, 0.20, 0.295]:
		var t := TorusMesh.new()
		var w := lerpf(0.098, 0.132, h / 0.295)
		t.inner_radius = w - 0.0018
		t.outer_radius = w + 0.0018
		t.rings = 36
		t.ring_segments = 6
		d.koy(t, Vector3(0, h, 0), tel, g)
	for i in 26:
		var a := TAU * i / 26.0
		d.blok(Vector3(0.0022, 0.297, 0.0022), Vector3(cos(a) * 0.115, 0.148, sin(a) * 0.115), tel, false, g, Vector3(rad_to_deg(sin(a) * 0.115), 0, -rad_to_deg(cos(a) * 0.115)))
	d.boru(0.096, 0.003, Vector3(0, 0.003, 0), tel, g)
	var st := SurfaceTool.new() # bütün teller tek parça
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for n: MeshInstance3D in g.get_children():
		st.append_from(n.mesh, 0, n.transform)
		n.free()
	d.koy(st.commit(), Vector3.ZERO, tel, g).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var kg := d.grup(Vector3.ZERO, Vector3.ZERO, g)
	kg.name = "Kagit"
	for i in 13: # üst yarısı boş kalsın ki atılan görünsün
		var a := _r.randf() * TAU
		if i > 6:
			continue
		_buruk(kg, Vector3(cos(a) * 0.055, 0.035 + i * 0.019, sin(a) * 0.055), i)
	for p: Array in [[0.27, 0.10], [0.20, -0.24], [-0.02, 0.34], [0.46, 0.38]]: # tutturamadıkları
		_buruk(s, Cop.SEPET + Vector3(p[0], 0.030, p[1]), int(p[0] * 100.0) + 40)
	_fotr(_gr(Vector3(2.80, 1.092, 0.30), Vector3(0, 35, 0)))
	_kitap_yigini(Vector3(2.98, 0, -0.98), 7, 5)
	for a: Array in [[3.22, -1.02, 0.86, 7.0], [3.26, -0.86, 0.72, 10.0], [3.20, -0.74, 0.95, 6.0]]: # rulo haritalar
		var r := _gr(Vector3(a[0], 0, a[1]), Vector3(_r.randf_range(-3, 3), 0, -a[3]))
		d.boru(0.021, a[2], Vector3(0, a[2] * 0.5, 0), d.madde("a39674", 0.95, 0.0, 0.0, 8.0), r)
		d.boru(0.017, 0.002, Vector3(0, a[2] + 0.0008, 0), d.madde("15110d", 1.0), r)
		d.boru(0.0222, 0.006, Vector3(0, a[2] * 0.6, 0), d.madde("7a1f1a", 0.8), r)

func _buruk(eb: Node3D, y: Vector3, toh: int) -> void:
	var g := _gur(toh + 60, 1.0)
	var b := 0.030 + 0.008 * g.get_noise_1d(3.0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1) # yüzler kırık dursun
	var n := func(i: int, j: int) -> Vector3:
		var v := Vector3(sin(PI * j / 7.0) * cos(TAU * i / 11.0), cos(PI * j / 7.0), sin(PI * j / 7.0) * sin(TAU * i / 11.0))
		return v * b * (1.0 + 0.55 * g.get_noise_3dv(v * 1.9 + Vector3.ONE * toh))
	for i in 11:
		for j in 7:
			for k: Array in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				st.add_vertex(n.call(i + k[0], j + k[1]))
	st.generate_normals()
	d.koy(st.commit(), y, d.madde(["b9b09a", "a89f86"][absi(toh) % 2], 0.95), eb)

func _fotr(g: Node3D) -> void:
	var kc := _iki_yuz(d.madde("3b362f", 1.0, 0.0, 0.0, 12.0))
	d.koy(_yuzey(56, 34, func(u: float, v: float) -> Vector3:
		var a := u * TAU
		var p := Vector2(cos(a), sin(a) * 1.16)
		if v < 0.62: # tepe: ortasından çökük, önü iki yandan sıkılmış
			var t := v / 0.62
			var w := 0.092 * pow(sin(minf(t * 1.12, 1.0) * PI * 0.5), 0.55)
			var on := smoothstep(0.1, 1.0, sin(a))
			var x := p.x * w * (1.0 - 0.30 * on * (1.0 - t))
			var z := p.y * w
			var y := 0.128 - 0.128 * pow(t, 3.2) - 0.030 * exp(-pow(x / 0.026, 2.0)) * smoothstep(0.75, 0.2, t) - 0.012 * on * (1.0 - t)
			return Vector3(x, y, z)
		var q := (v - 0.62) / 0.38
		var w := 0.092 + 0.062 * q
		return Vector3(p.x * w, 0.0015 + 0.016 * q * q * (0.4 + pow(absf(cos(a)), 2.0)) - 0.008 * q * maxf(sin(a), 0.0) + 0.008, p.y * w)), Vector3.ZERO, kc, g)
	d.koy(_yuzey(56, 2, func(u: float, v: float) -> Vector3: return Vector3(cos(u * TAU) * (0.0935 - 0.002 * v), 0.008 + 0.026 * v, sin(u * TAU) * 1.16 * (0.0935 - 0.002 * v))), Vector3.ZERO, _iki_yuz(d.madde("14110f", 0.6)), g)

# --- mutfak
func _mutfak() -> void:
	# çaydanlık, yanmayan gözde
	var ce := d.madde("8f9088", 0.34, 0.85)
	var g := _gr(Vector3(-2.045, 0.866, 2.665), Vector3(0, 150, 0))
	d.koy(d.torna([[0.0, 0.0], [0.072, 0.0], [0.080, 0.014], [0.080, 0.050], [0.062, 0.085], [0.050, 0.094]]), Vector3.ZERO, ce, g)
	d.kivrim([Vector3(0, 0.040, 0.074), Vector3(0, 0.058, 0.104), Vector3(0, 0.088, 0.120)], 0.0085, ce, g)
	d.kivrim([Vector3(0, 0.078, -0.064), Vector3(0, 0.090, -0.108), Vector3(0, 0.060, -0.120), Vector3(0, 0.026, -0.108)], 0.0075, d.madde("1d1512", 0.45), g)
	d.koy(d.torna([[0.040, 0.094], [0.052, 0.098], [0.058, 0.118], [0.056, 0.142], [0.040, 0.166], [0.034, 0.170], [0.030, 0.176], [0.0, 0.180]]), Vector3.ZERO, ce, g)
	d.kivrim([Vector3(0, 0.130, 0.054), Vector3(0, 0.146, 0.078), Vector3(0, 0.166, 0.088)], 0.0065, ce, g)
	d.kivrim([Vector3(0, 0.158, -0.046), Vector3(0, 0.166, -0.080), Vector3(0, 0.142, -0.090), Vector3(0, 0.116, -0.082)], 0.0062, d.madde("1d1512", 0.45), g)
	d.koy(d._top(0.010), Vector3(0, 0.188, 0), d.madde("1d1512", 0.45), g)
	# yıkanmamışlar
	var tb := d.madde("a7a08c", 0.25)
	for i in 3:
		d.koy(d.torna([[0.0, 0.002], [0.055, 0.0], [0.088, 0.014], [0.090, 0.017], [0.054, 0.006], [0.0, 0.006]]), Vector3(-2.765 + i * 0.006, 0.728 + i * 0.011, 2.565 - i * 0.008), tb, s, Vector3([0, 3, -5][i], 0, [0, 4, 7][i]))
	_bardak(Vector3(-2.80, 0.768, 2.575), 0.0, Color.WHITE)
	d.blok(Vector3(0.18, 0.003, 0.012), Vector3(-2.50, 0.735, 2.49), d.madde("a5a49c", 0.25, 1.0), false, s, Vector3(0, 28, 3))
	# tezgâh: kesme tahtası, bayat ekmek, bıçak, sabun
	var t := _gr(Vector3(-3.13, 0.871, 2.52), Vector3(0, 12, 0))
	d.blok(Vector3(0.21, 0.016, 0.31), Vector3(0, 0.008, 0), d.dokulu("old_wooden_floor_01", "2k", 0.9, "6f6a60"), false, t)
	var ek := _gur(3, 1.0)
	d.koy(_yuzey(26, 18, func(u: float, v: float) -> Vector3:
		var a := u * TAU
		var w := sqrt(maxf(1.0 - pow(v, 5.0), 0.0))
		return Vector3(cos(a) * 0.052 * w, 0.050 + sin(a) * (0.038 if sin(a) < 0.0 else 0.050) * w, -0.075 + v * 0.155) * (1.0 + 0.22 * ek.get_noise_2d(a, v * 4.0))), Vector3(0.02, 0.0, 0.03), d.madde("4a2a14", 0.9, 0.0, 0.0, 16.0), t)
	d.koy(_yuzey(26, 3, func(u: float, v: float) -> Vector3: return Vector3(cos(u * TAU) * 0.049 * v, 0.050 + sin(u * TAU) * (0.035 if sin(u * TAU) < 0.0 else 0.046) * v, -0.0765 + 0.004 * v)), Vector3(0.02, 0.0, 0.03), _iki_yuz(d.madde("b49a70", 0.95, 0.0, 0.0, 20.0)), t)
	for i in 22:
		d.blok(Vector3.ONE * _r.randf_range(0.002, 0.005), Vector3(_r.randf_range(-0.09, 0.09), 0.018, _r.randf_range(-0.14, -0.03)), d.madde("8a6238", 0.95), false, t, Vector3(0, _r.randf() * 90.0, 0))
	d.blok(Vector3(0.018, 0.0015, 0.15), Vector3(-0.075, 0.0175, -0.02), d.madde("a5a49c", 0.22, 1.0), false, t, Vector3(0, 8, 0))
	d.blok(Vector3(0.017, 0.012, 0.09), Vector3(-0.058, 0.022, 0.10), d.madde("2a1d16", 0.5), false, t, Vector3(0, 8, 0))
	d.koy(d._top(0.026), Vector3(-2.42, 0.884, 2.80), d.madde("8f8a5c", 0.35), s).scale = Vector3(1.2, 0.42, 0.75)
	# çividen sarkan bez
	var bz := _iki_yuz(d.dokulu("rough_linen", "1k", 0.27, "8f8064"))
	var b := _gr(Vector3(-3.385, 1.50, 2.12), Vector3(0, 90, 0))
	var n1 := _gur(12, 1.0)
	d.koy(_yuzey(30, 30, func(u: float, v: float) -> Vector3:
		var a := (u - 0.5) * 2.0
		var gen := lerpf(0.012, 0.115, pow(v, 0.6))
		return Vector3(a * gen, -v * (0.44 - 0.09 * absf(a)), 0.014 + 0.018 * smoothstep(0.0, 0.2, v) * (1.0 + sin(a * 8.0 + 1.5 * n1.get_noise_1d(v * 3.0))) + (0.045 * smoothstep(0.72, 0.95, v)))), Vector3.ZERO, bz, b)
	d.boru(0.003, 0.035, Vector3(0, 0.002, 0.016), d.madde("3a3a38", 0.5, 0.8), b, Vector3(80, 0, 0))
	# ocağın ardındaki yağ ve is, fayansın üstünde
	_leke(5, Vector3(-1.98, 1.20, 2.8795), Vector2(1.0, 0.75), Vector3(0, 180, 0))
	_leke(5, Vector3(-2.95, 1.12, 2.8792), Vector2(0.9, 0.45), Vector3(0, 180, 0), 0.6)

# --- köşeler, kalkan duvar kâğıdı, dökülen sıva
func _koseler() -> void:
	for a: Array in [[-1, -1, 45], [1, -1, -45], [-1, 1, 135], [1, 1, -135]]:
		var k := Vector3(a[0] * 3.36, Daire.Y - 0.095, a[1] * 2.86)
		var g := _gr(k, Vector3(0, a[2], 0), self) # yerel +z odaya bakar
		var b := 0.44 + 0.12 * _r.randf()
		var n := _leke(3, Vector3.ZERO, Vector2(b, b), Vector3.ZERO, 0.9, g)
		n.transform = Transform3D(Basis(Vector3(0.707, 0, 0.45), Vector3(0, 1, 0), Vector3(0, 0, 1)), Vector3(b * 0.32, -b * 0.5, 0.16))
		n = _leke(3, Vector3.ZERO, Vector2(b * 0.8, b * 0.8), Vector3.ZERO, 0.8, g)
		n.transform = Transform3D(Basis(Vector3(-0.707, 0, 0.50), Vector3(0, 1, 0), Vector3(0, 0, -1)), Vector3(-b * 0.27, -b * 0.4, 0.15))
	var on := _iki_yuz(d.madde("4d5145", 0.95, 0.0, 0.0, 5.0))
	var ar := _iki_yuz(d.madde("7d6d50", 0.95, 0.0, 0.0, 5.0))
	for a: Array in [[Vector3(-3.398, 1.92, 0.42), 90, 0.17, 0.42], [Vector3(-3.398, 2.30, -0.62), 90, 0.24, 0.30], [Vector3(-2.35, 2.12, -2.898), 0, 0.20, 0.50], [Vector3(3.398, 2.45, 1.55), -90, 0.26, 0.36], [Vector3(2.05, 2.28, -2.898), 0, 0.16, 0.44]]:
		var g := _gr(a[0], Vector3(0, a[1], 0))
		var gur := _gur(_r.randi() % 900, 1.0)
		for yuz in 2:
			d.koy(_yuzey(10, 26, func(u: float, v: float) -> Vector3: # dibi duvarda, ucu öne kıvrık
				var w: float = a[2] * (1.0 - 0.45 * v * v) * (0.9 + 0.35 * gur.get_noise_1d(v * 6.0 + u))
				var t := v * (1.15 + 0.7 * gur.get_noise_1d(u * 2.0 + 30.0))
				var rr: float = a[3] * 0.62
				return Vector3((u - 0.5) * w, rr * sin(t) * (1.0 - 0.18 * v), rr * (1.0 - cos(t)) * (1.0 - 0.18 * v) + 0.002 + yuz * 0.0008)), Vector3.ZERO, [on, ar][1 - yuz], g)
	# süpürgelik dibine dökülmüş sıva ve kâğıt parçaları
	var kr := d.madde("6d675a", 1.0, 0.0, 0.0, 8.0)
	for i in 90:
		var y := Vector3(-3.32 + absf(_r.randfn(0.0, 0.10)), 0.002, _r.randf_range(-0.05, 2.2)) if i < 60 else Vector3(_r.randf_range(2.1, 3.0), 0.002, 2.82 - absf(_r.randfn(0.0, 0.07)))
		var b := _r.randf_range(0.004, 0.018)
		d.blok(Vector3(b, b * 0.35, b * _r.randf_range(0.5, 1.2)), y, kr if i % 4 else ar, false, s, Vector3(_r.randf_range(-12, 12), _r.randf() * 180.0, 0))

# --- döşenmiş teller: tavana giden kumaş kordon, porselen makaralar, prizler
func _teller() -> void:
	var kd := d.madde("4a3d2c", 0.9)
	var ps := d.madde("a9a391", 0.22)
	var x := 0.225
	var z := 2.878
	var g := _gr(Vector3(x, 1.18, 2.895), Vector3(0, 180, 0))
	d.boru(0.040, 0.010, Vector3(0, 0, 0.005), d.madde("2b1c12", 0.5), g, Vector3(90, 0, 0))
	d.koy(d.torna([[0.030, 0.0], [0.028, 0.012], [0.018, 0.019], [0.0, 0.020]]), Vector3(0, 0, 0.010), d.madde("d9cfb6", 0.25), g, Vector3(90, 0, 0))
	d.koy(d._top(0.0028), Vector3(0, -0.021, 0.026), d.madde("b9d8a0", 0.5, 0.0, 0.55), g) # karanlıkta seçilen fosforlu nokta
	g.scale = Vector3.ONE * 1.55 # karanlıkta da el yordamıyla bulunsun
	var dg := _gr(Vector3(0, 0, 0.034), Vector3(0, 0, 45), g)
	_ayri(d.blok(Vector3(0.009, 0.030, 0.012), Vector3.ZERO, d.madde("1d1512", 0.3), false, dg))
	d.oynar["dugme"] = dg
	d.kivrim([Vector3(x, 1.21, z), Vector3(x, Daire.Y - 0.22, z)], 0.0042, kd, s)
	d.kivrim([Vector3(x, Daire.Y - 0.22, z), Vector3(x, Daire.Y - 0.115, z - 0.05), Vector3(x, Daire.Y - 0.10, z - 0.10), Vector3(x - 0.02, Daire.Y - 0.022, z - 0.16)], 0.0042, kd, s)
	var son := Vector3(-0.90, Daire.Y - 0.024, 0.72)
	var bas := Vector3(x - 0.02, Daire.Y - 0.022, z - 0.16)
	var nk := []
	for i in 13: # makaraların arasında hafif sarkar
		var v := i / 12.0
		nk.append(bas.lerp(son, v) - Vector3(0, 0.030 * absf(sin(v * PI * 3.0)), 0))
	d.kivrim(nk, 0.0042, kd, s)
	for i in 4:
		var p := bas.lerp(son, i / 3.0)
		d.koy(d.torna([[0.0, 0.0], [0.013, 0.0], [0.013, 0.007], [0.008, 0.011], [0.013, 0.015], [0.013, 0.022], [0.0, 0.022]]), Vector3(p.x, Daire.Y - 0.023, p.z), ps, s)
	for h: float in [1.65, 2.15]:
		d.koy(d.torna([[0.0, 0.0], [0.013, 0.0], [0.013, 0.007], [0.008, 0.011], [0.013, 0.015], [0.013, 0.022], [0.0, 0.022]]), Vector3(x, h, 2.897), ps, s, Vector3(-90, 0, 0))
	# masa lambasının ve telefonun kordonu
	for a: Array in [[[Vector3(1.40, 0.797, -1.50), Vector3(1.44, 0.795, -1.68), Vector3(1.46, 0.760, -1.765), Vector3(1.47, 0.40, -1.80), Vector3(1.50, 0.06, -1.90), Vector3(1.60, 0.008, -2.15), Vector3(1.86, 0.008, -2.45), Vector3(1.95, 0.02, -2.72), Vector3(1.96, 0.15, -2.835), Vector3(1.96, 0.30, -2.855)], 0.0038], [[Vector3(-0.16, 0.797, -1.62), Vector3(-0.20, 0.795, -1.70), Vector3(-0.22, 0.760, -1.765), Vector3(-0.24, 0.35, -1.80), Vector3(-0.28, 0.03, -1.92), Vector3(-0.45, 0.008, -2.25), Vector3(-0.72, 0.008, -2.60), Vector3(-0.78, 0.05, -2.82), Vector3(-0.78, 0.24, -2.855)], 0.0028]]:
		var c := Curve3D.new()
		var n: Array = a[0]
		for i in n.size():
			var t: Vector3 = (n[mini(i + 1, n.size() - 1)] - n[maxi(i - 1, 0)]) / 6.0
			c.add_point(n[i], -t, t)
		var p := []
		for i in 41:
			p.append(c.sample_baked(c.get_baked_length() * i / 40.0))
		d.kivrim(p, a[1], d.madde("17130f", 0.7), s)
		var u: Vector3 = n[-1]
		d.koy(d.torna([[0.0, 0.026], [0.012, 0.026], [0.026, 0.012], [0.030, 0.0]]), Vector3(u.x, u.y + 0.01, -2.876), d.madde("231811", 0.35), s, Vector3(90, 0, 0))

# --- fotoğraflar
## Çerçeve çıtası: kesit [dışa uzaklık, yükseklik] köşelerde gönye birleşir.
func _cita(boy: Vector2, kesit: Array, mz: Material, eb: Node3D) -> void:
	for kenar in 4:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var yat := kenar % 2 == 0
		var uz := (boy.x if yat else boy.y) * 0.5
		var ic := (boy.y if yat else boy.x) * 0.5
		var b := Basis(Vector3.BACK, PI * 0.5 * kenar)
		for i in kesit.size() - 1:
			var p: Vector2 = kesit[i]
			var q: Vector2 = kesit[i + 1]
			var n := b * Vector3(0, -(q.y - p.y), q.x - p.x).normalized()
			var kv := [[-1.0, p], [1.0, p], [1.0, q], [-1.0, q]]
			for t: int in [0, 2, 1, 0, 3, 2]:
				var o: Vector2 = kv[t][1]
				st.set_normal(n)
				st.set_uv(Vector2(kv[t][0] * (uz + o.x) * 4.0 + kenar * 0.37, o.x * 22.0 + kenar * 0.21))
				st.add_vertex(b * Vector3(kv[t][0] * (uz + o.x), ic + o.x, o.y))
		st.generate_tangents()
		d.koy(st.commit(), Vector3.ZERO, mz, eb).gi_mode = GeometryInstance3D.GI_MODE_DISABLED

func _cerceve_mz() -> StandardMaterial3D:
	if not d._p.has("cerceve"):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://gorsel/cerceve_ahsap.png")
		m.normal_enabled = true
		m.normal_texture = load("res://gorsel/cerceve_ahsap_normal.png")
		m.albedo_color = Color(0.62, 0.56, 0.46)
		m.roughness = 0.52
		m.metallic_specular = 0.25
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		d._p["cerceve"] = m
	return d._p["cerceve"]

## Ahşap çerçeveli, camlı fotoğraf; yüzü +z'ye bakar.
func _foto(ad: String, boy: Vector2, eb: Node3D, kal := 0.012) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://gorsel/foto_%s.png" % ad)
	m.albedo_color = Color(0.88, 0.88, 0.88) if ad == "iskele" else Color(0.66, 0.53, 0.35) # masadakiler lambanın dibinde, beyazı patlamasın
	m.roughness = 0.85
	m.metallic_specular = 0.08
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var q := QuadMesh.new()
	q.size = boy
	d.ag(q, Vector3(0, 0, 0.0005), m, eb).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var g := kal
	_cita(boy, [Vector2(0.0, 0.0005), Vector2(0.0, 0.0050), Vector2(g * 0.10, 0.0066), Vector2(g * 0.20, 0.0066)], d.madde("8a6a34", 0.42, 0.85, 0.0, 30.0), eb) # yaldızlı iç pervaz
	_cita(boy, [Vector2(g * 0.20, 0.0060), Vector2(g * 0.24, 0.0082), Vector2(g * 0.40, 0.0112), Vector2(g * 0.60, 0.0126), Vector2(g * 0.80, 0.0116), Vector2(g * 0.94, 0.0086), Vector2(g, 0.0050), Vector2(g, -0.0060)], _cerceve_mz(), eb)
	d.blok(Vector3(boy.x + g * 1.9, boy.y + g * 1.9, 0.003), Vector3(0, 0, -0.0050), d.madde("1d1512", 0.9), false, eb)
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://golgelendirici/cam_tozu.gdshader")
	sm.set_shader_parameter("gurultu", preload("res://gorsel/gurultu.png"))
	sm.set_shader_parameter("boy", boy)
	sm.set_shader_parameter("tohum", float(ad.length()) * 0.173)
	var c := d.ag(q, Vector3(0, 0, 0.0032), sm, eb)
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

func _fotograflar() -> void:
	for a: Array in [["kiyi", Vector2(0.186, 0.124), Vector3(0.90, 0.792, -0.975), 171.0], ["omuz", Vector2(0.105, 0.144), Vector3(1.475, 0.792, -1.06), 203.0]]:
		var kok := d.grup(a[2], Vector3(0, a[3], 0), self) # sandalyede oturana dönük
		var b: Vector2 = a[1]
		var g := d.grup(Vector3(0, b.y * 0.5 + 0.012, 0), Vector3(-13, 0, 0), kok)
		_foto(a[0], b, g)
		d.blok(Vector3(0.028, b.y * 0.80, 0.003), Vector3(0, -b.y * 0.06, -0.026), d.madde("1d1512", 0.9), false, g, Vector3(19, 0, 0))
		d.oynar["foto_" + a[0]] = kok
	var w := d.grup(Vector3(-3.386, 1.58, 0.10), Vector3(0, 90, -1.4), self)
	_foto("iskele", Vector2(0.44, 0.30), w, 0.022)
	d.boru(0.0035, 0.03, Vector3(0, 0.215, 0.0), d.madde("3a3a38", 0.5, 0.8), w, Vector3(80, 0, 0))
	d.kivrim([Vector3(-0.15, 0.165, -0.002), Vector3(0, 0.213, 0.002), Vector3(0.15, 0.165, -0.002)], 0.0009, d.madde("6d5636", 0.9), w)
	d.oynar["foto_iskele"] = w

# --- buzdolabı: yuvarlak omuzlu, emayesi sararmış; içinde ne varsa saklanmak için
func _yuv(b: Vector3, r: float, mz: Material, y: Vector3, eb: Node3D) -> MeshInstance3D: ## köşeleri yuvarlak kutu, ön yüzü +x
	return d.koy(_yuzey(64, 20, func(u: float, v: float) -> Vector3:
		var a := u * TAU
		var c := Vector2(cos(a), sin(a))
		var h := Vector2(b.z, b.y) * 0.5
		var kk := Vector2(signf(c.x) * (h.x - r), signf(c.y) * (h.y - r))
		var p := kk + c * r
		var x := b.x * 0.5
		if v < 0.30: # arka kapak
			return Vector3(-x, p.y * v / 0.30, p.x * v / 0.30)
		if v < 0.55:
			return Vector3(lerpf(-x, x - 0.022, (v - 0.30) / 0.25), p.y, p.x)
		if v < 0.80:
			var t := (v - 0.55) / 0.25 * PI * 0.5
			p -= c * 0.022 * (1.0 - cos(t))
			return Vector3(x - 0.022 + 0.022 * sin(t), p.y, p.x)
		var q := 1.0 - (v - 0.80) / 0.20
		p -= c * 0.022
		return Vector3(x + 0.008 * (1.0 - q * q), p.y * q, p.x * q)), y, _iki_yuz(mz), eb)

func _buzdolabi() -> void:
	var em := d.madde("aaa184", 0.26, 0.0, 0.0, 4.0)
	var ic := d.madde("a9b3ae", 0.30, 0.0, 0.0, 6.0)
	var kr := d.madde("a5a49c", 0.22, 1.0)
	var g := _gr(BUZ, Vector3.ZERO)
	var h := 1.42
	var w := 0.60
	for k: float in [-1.0, 1.0]:
		d.blok(Vector3(0.52, h - 0.16, 0.035), Vector3(-0.03, h * 0.5 + 0.03, k * (w * 0.5 - 0.0175)), em, false, g)
		d.blok(Vector3(0.50, h - 0.20, 0.006), Vector3(-0.03, h * 0.5 + 0.03, k * (w * 0.5 - 0.038)), ic, false, g)
		for x: float in [-0.22, 0.17]:
			d.boru(0.022, 0.07, Vector3(x, 0.035, k * 0.24), d.madde("1b1a1a", 0.6), g)
	d.blok(Vector3(0.52, 0.05, w), Vector3(-0.03, 0.095, 0), em, false, g)
	d.blok(Vector3(0.50, 0.006, w - 0.07), Vector3(-0.03, 0.123, 0), ic, false, g)
	d.blok(Vector3(0.02, h - 0.12, w), Vector3(-0.28, h * 0.5 + 0.03, 0), em, false, g)
	d.blok(Vector3(0.006, h - 0.20, w - 0.07), Vector3(-0.266, h * 0.5 + 0.03, 0), ic, false, g)
	# kavisli tepe
	d.koy(_yuzey(24, 8, func(u: float, v: float) -> Vector3:
		var a := (u - 0.5) * 2.0
		return Vector3(-0.29 + 0.52 * v, h - 0.045 + 0.075 * pow(maxf(1.0 - pow(absf(a), 4.0), 0.0), 0.5), a * w * 0.5)), Vector3.ZERO, _iki_yuz(em), g)
	d.blok(Vector3(0.50, 0.05, w - 0.01), Vector3(-0.03, h - 0.055, 0), em, false, g)
	# buzluk: kapağı düşmüş, kar bağlamış
	d.blok(Vector3(0.34, 0.006, w - 0.09), Vector3(-0.09, 1.10, 0), kr, false, g)
	var kz := _gur(8, 1.0)
	d.koy(_yuzey(30, 20, func(u: float, v: float) -> Vector3: return Vector3(-0.25 + 0.34 * v, 1.105 + (0.10 + 0.07 * kz.get_noise_2d(u * 5.0, v * 4.0) + 0.02 * kz.get_noise_2d(u * 26.0, v * 20.0)) * sqrt(sin(PI * clampf(u, 0.02, 0.98))) * sqrt(1.0 - v * v * 0.96), (u - 0.5) * (w - 0.10))), Vector3.ZERO, _iki_yuz(d.kar_mz()), g)
	for i in 7: # sarkan buzlar
		var bz := _r.randf_range(0.02, 0.07)
		_ayri(d.boru(0.005, bz, Vector3(0.07 - 0.01 * (i % 2), 1.097 - bz * 0.5, -0.20 + i * 0.065), d.cam("cfe2ee", 0.45), g, Vector3.ZERO, 0.0005))
	for y: float in [0.42, 0.74]: # tel raflar
		for i in 17:
			d.blok(Vector3(0.42, 0.003, 0.003), Vector3(-0.05, y, -0.256 + i * 0.032), kr, false, g)
		for x: float in [-0.25, -0.05, 0.155]:
			d.blok(Vector3(0.005, 0.005, w - 0.085), Vector3(x, y - 0.003, 0), kr, false, g)
	_erzak(g)
	# kavanoz: kapağı bezle bağlanmış, içi boş görünür
	var kc := d.cam("c4dad8", 0.24)
	kc.rim_enabled = true
	kc.rim = 1.0
	kc.rim_tint = 0.2
	kc.cull_mode = BaseMaterial3D.CULL_DISABLED
	var kv := d.grup(BUZ + Vector3(0.02, 0.7425, 0.0), Vector3(0, 20, 0), self)
	d.koy(d.torna([[0.0, 0.004], [0.046, 0.0], [0.050, 0.006], [0.050, 0.088], [0.040, 0.104], [0.040, 0.112]]), Vector3.ZERO, kc, kv)
	d.koy(d.torna([[0.0, 0.007], [0.045, 0.004]]), Vector3.ZERO, d.cam("b9d2d0", 0.45), kv)
	d.koy(_yuzey(48, 10, func(u: float, v: float) -> Vector3:
		var a := u * TAU
		var rr := 0.042 * minf(v / 0.45, 1.0) + maxf(v - 0.62, 0.0) * 0.062
		return Vector3(cos(a) * rr, 0.116 - maxf(v - 0.45, 0.0) * 0.060 + 0.004 * sin(a * 11.0) * maxf(v - 0.6, 0.0) * 2.5, sin(a) * rr)), Vector3.ZERO, _iki_yuz(d.dokulu("rough_linen", "1k", 0.10, "a84a3c")), kv)
	var ip := TorusMesh.new()
	ip.inner_radius = 0.0405
	ip.outer_radius = 0.0445
	d.koy(ip, Vector3(0, 0.1055, 0), d.madde("8f8064", 0.9), kv)
	for k: float in [-1.0, 1.0]:
		d.kivrim([Vector3(0, 0.1055, 0.045), Vector3(k * 0.012, 0.114, 0.050), Vector3(k * 0.020, 0.104, 0.050), Vector3(0, 0.1055, 0.046), Vector3(k * 0.012, 0.085, 0.052)], 0.0012, d.madde("8f8064", 0.9), kv)
	for n: MeshInstance3D in kv.find_children("*", "MeshInstance3D", true, false):
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	d.oynar["kavanoz"] = kv
	# kapı: menteşe pencere yanında
	var kp := d.grup(BUZ + Vector3(0.235, 0, -w * 0.5), Vector3.ZERO, self)
	_yuv(Vector3(0.075, h - 0.105, w), 0.085, em, Vector3(0.040, 0.755, w * 0.5), kp)
	d.blok(Vector3(0.008, h - 0.23, w - 0.10), Vector3(-0.001, 0.755, w * 0.5), ic, false, kp)
	for y: float in [0.40, 0.95]:
		d.blok(Vector3(0.055, 0.045, w - 0.14), Vector3(-0.028, y, w * 0.5), ic, false, kp)
	var kl := [Vector3(0.082, 0.80, w - 0.075), Vector3(0.112, 0.82, w - 0.075), Vector3(0.118, 0.90, w - 0.075), Vector3(0.112, 0.98, w - 0.075), Vector3(0.082, 1.00, w - 0.075)]
	d.kivrim(kl, 0.0095, kr, kp)
	d.blok(Vector3(0.006, 0.018, 0.15), Vector3(0.082, 1.24, w * 0.5), kr, false, kp)
	for i in 7: # pas ve dökük emaye
		var z := _r.randf_range(0.05, w - 0.05)
		d.koy(d._top(0.012), Vector3(0.0775, _r.randf_range(0.16, 0.34) if i < 5 else 1.32, z), d.madde("3a2216", 0.9, 0.2), kp).scale = Vector3(0.10, _r.randf_range(0.5, 1.9), _r.randf_range(0.5, 1.3))
	_kapi_erzak(kp)
	d.oynar["buz_kapi"] = kp
	for n: MeshInstance3D in kp.find_children("*", "MeshInstance3D", true, false):
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var l := d.isik(BUZ + Vector3(0.10, 1.05, 0), "dff0e6", 0.0, 1.15, false, self)
	l.visible = false
	l.light_volumetric_fog_energy = 0.0
	d.oynar["buz_isik"] = l
	d.oynar["buz_nefes"] = Zerre.yap(self, BUZ + Vector3(0.22, 0.60, 0), {"kutu": Vector3(0.03, 0.40, 0.22), "adet": 26, "omur": 2.6, "acik": false, "yon": Vector3(1, -0.5, 0), "yayil": 18.0, "hiz": 0.22, "fren": 0.07, "cekim": Vector3(0, -0.10, 0), "girdap": 0.3, "boy": 0.30, "bas": 0.4, "renk": Color(0.82, 0.90, 0.96, 0.045), "isik": 0.6, "alan": 1.6})
	# içi boş engel: açık dolabın rafına uzanılabilsin, ama içine girilemesin
	for k: float in [-1.0, 1.0]:
		d.engel(Vector3(0.60, h, 0.04), BUZ + Vector3(0, h * 0.5, k * (w * 0.5 - 0.02)))
	d.engel(Vector3(0.04, h, w), BUZ + Vector3(-0.28, h * 0.5, 0))
	d.engel(Vector3(0.36, 0.30, w), BUZ + Vector3(-0.09, 1.25, 0)) # buzluk
	d.engel(Vector3(0.60, 0.06, w), BUZ + Vector3(0, h - 0.03, 0))
	for y: float in [0.09, 0.42, 0.735]:
		d.engel(Vector3(0.56 if y < 0.1 else 0.42, 0.02, w), BUZ + Vector3(-0.02 if y < 0.1 else -0.05, y, 0))
	_leke(5, BUZ + Vector3(-0.315, 0.72, 0), Vector2(0.95, 1.65), Vector3(0, 90, 0), 0.7)

# --- dolabın içindekiler: Deniz hâlâ üç kişilik alışveriş yapar
const SISE := {
	"bira": {"p": [[0.0, 0.006], [0.028, 0.0], [0.030, 0.006], [0.030, 0.120], [0.026, 0.142], [0.0145, 0.172], [0.0128, 0.205], [0.0142, 0.207], [0.0142, 0.214]], "cam": "4a2207", "s": 0.78, "sivi": "7a4208", "kapak": "a8792c", "et": [0.030, 0.034, 0.090]},
	"gazoz": {"p": [[0.0, 0.006], [0.025, 0.0], [0.027, 0.006], [0.025, 0.060], [0.027, 0.112], [0.024, 0.132], [0.0140, 0.165], [0.0125, 0.190], [0.0140, 0.192], [0.0140, 0.199]], "cam": "a9d0b4", "s": 0.30, "sivi": "c9a94a", "kapak": "2f6b48", "et": [0.0272, 0.048, 0.092]},
	"sarap": {"p": [[0.0, 0.016], [0.030, 0.0], [0.036, 0.005], [0.036, 0.180], [0.029, 0.206], [0.0140, 0.226], [0.0130, 0.272], [0.0150, 0.274], [0.0150, 0.284]], "cam": "1c2a16", "s": 0.84, "sivi": "3c0a10", "kapak": "5c1518", "et": [0.036, 0.060, 0.128]},
	"raki": {"p": [[0.0, 0.008], [0.031, 0.0], [0.033, 0.006], [0.033, 0.160], [0.028, 0.182], [0.0140, 0.200], [0.0130, 0.232], [0.0145, 0.234], [0.0145, 0.242]], "cam": "d6e6ea", "s": 0.24, "sivi": "dfe9ea", "kapak": "1d3a5c", "et": [0.033, 0.056, 0.120]},
}

## Etiketi +x'e bakan şişe. İçindeki "Sivi" ve "Kapak" oynatılabilir.
func _icki(tur: String, y: Vector3, eb: Node3D, don := 0.0) -> Node3D:
	var b: Dictionary = SISE[tur]
	var n := d.grup(y, Vector3(0, don, 0), eb)
	var h: float = b["p"][-1][1]
	var ck := "sise" + tur
	if not d._p.has(ck):
		var c := d.cam(b["cam"], b["s"])
		c.rim_enabled = true
		c.rim = 0.6
		c.rim_tint = 0.4
		d._p[ck] = c
		d._p[ck + "s"] = d.cam(b["sivi"], {"raki": 0.22, "gazoz": 0.30}.get(tur, 0.85))
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://gorsel/etiket_%s.png" % tur)
		m.roughness = 0.75
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		d._p[ck + "e"] = m
		d._p[ck + "o"] = d.torna(b["p"], 28)
		var e: Array = b["et"]
		var ac: float = (e[2] - e[1]) * 1.6 / e[0]
		d._p[ck + "k"] = _yuzey(16, 1, func(u: float, v: float) -> Vector3:
			var a: float = (0.5 - u) * ac
			return Vector3(cos(a) * (e[0] + 0.0006), lerpf(e[2], e[1], v), sin(a) * (e[0] + 0.0006)))
	d.koy(d._p[ck + "o"], Vector3.ZERO, d._p[ck], n)
	d.koy(d._p[ck + "k"], Vector3.ZERO, d._p[ck + "e"], n)
	var sv := d.grup(Vector3(0, 0.007, 0), Vector3.ZERO, n)
	sv.name = "Sivi"
	var sh := h * 0.60
	d.boru(b["et"][0] - 0.004, sh, Vector3(0, sh * 0.5, 0), d._p[ck + "s"], sv)
	var kp := d.boru(0.0160, 0.009 if tur in ["bira", "gazoz"] else 0.030, Vector3(0, h - (0.002 if tur in ["bira", "gazoz"] else 0.011), 0), d.madde(b["kapak"], 0.35, 0.7), n)
	kp.name = "Kapak"
	n.set_meta("h", h)
	return n

func _meyve(y: Vector3, r: float, renk: String, eb: Node3D, yas := 0.92) -> void:
	d.koy(d._top(r), y + Vector3(0, r * yas, 0), d.madde(renk, 0.32, 0.0, 0.0, 9.0), eb, Vector3(_r.randf_range(-12, 12), _r.randf_range(0, 360), 0)).scale = Vector3(1, yas, 1)
	d.boru(0.0016, 0.012, y + Vector3(0, r * yas * 2.0, 0), d.madde("3d3a1c", 0.9), eb, Vector3(14, 0, 9))

func _kavanozcuk(y: Vector3, r: float, h: float, renk: String, kapak: String, eb: Node3D) -> void:
	_ayri(d.koy(d.torna([[0.0, 0.003], [r * 0.93, 0.0], [r, 0.005], [r, h * 0.80], [r * 0.82, h * 0.90], [r * 0.82, h]], 28), y, d.cam("cfe0da", 0.22), eb))
	_ayri(d.boru(r - 0.004, h * 0.72, y + Vector3(0, h * 0.37 + 0.004, 0), d.madde(renk, 0.35, 0.0, 0.0, 16.0), eb))
	d.boru(r * 0.90, 0.012, y + Vector3(0, h + 0.002, 0), d.madde(kapak, 0.4, 0.6), eb)

func _erzak(g: Node3D) -> void:
	var ic := d.grup(BUZ, Vector3.ZERO, self) # oynayanlar
	var tb := d.madde("a7a08c", 0.25)
	var tabak := func(y: Vector3, o: float) -> void:
		d.koy(d.torna([[0.0, 0.002], [0.055 * o, 0.0], [0.098 * o, 0.018 * o], [0.100 * o, 0.021 * o], [0.054 * o, 0.006], [0.0, 0.006]]), y, tb, g)
	# orta raf: kavanozun sağında biralar, solunda peynir; arkada gazoz
	var bl: Array = []
	for p: Vector2 in [Vector2(0.105, -0.140), Vector2(0.100, -0.215), Vector2(0.030, -0.150), Vector2(0.025, -0.222), Vector2(-0.045, -0.185)]:
		bl.append(_icki("bira", Vector3(p.x, 0.7425, p.y), ic, _r.randf_range(-16, 16)))
	d.oynar["biralar"] = bl
	d.oynar["gazoz"] = _icki("gazoz", Vector3(-0.055, 0.7425, 0.118), ic, 8)
	for z: float in [0.185, 0.245]:
		_icki("gazoz", Vector3(-0.080, 0.7425, z), g, _r.randf_range(-20, 20))
	tabak.call(Vector3(0.085, 0.7425, 0.165), 0.80)
	var py := d.madde("cfc7ae", 0.55, 0.0, 0.0, 7.0)
	d.blok(Vector3(0.070, 0.040, 0.050), Vector3(0.080, 0.769, 0.188), py, false, g, Vector3(0, 6, 0))
	var pl: Array = []
	for i in 3:
		pl.append(d.blok(Vector3(0.066, 0.038, 0.011), Vector3(0.084, 0.768, 0.152 - i * 0.015), py, false, ic, Vector3(-9 - i * 5, 6, 0)))
	d.oynar["peynir"] = pl
	# alt raf: örtülmüş tabak, sucuk, limon, yumurta, süt, zeytin
	tabak.call(Vector3(-0.135, 0.424, -0.135), 1.0)
	d.koy(d.torna([[0.062, 0.0], [0.066, 0.003], [0.060, 0.032], [0.026, 0.048], [0.0, 0.050]]), Vector3(-0.135, 0.434, -0.135), tb, g)
	var kg := d.madde("8f7a56", 0.95, 0.0, 0.0, 6.0) # yağlı kâğıt
	d.blok(Vector3(0.17, 0.0012, 0.19), Vector3(0.065, 0.4235, -0.145), kg, false, g, Vector3(0, 11, 0))
	var sc := d.madde("5a1c12", 0.42, 0.0, 0.0, 22.0)
	var nk: Array = []
	for i in 23:
		var a := 0.5 + 5.1 * i / 22.0
		nk.append(Vector3(0.050 + cos(a) * 0.046, 0.4385, -0.165 + sin(a) * 0.050))
	d.kivrim(nk, 0.0145, sc, g)
	d.kivrim([nk[22], nk[22] + Vector3(0.010, 0.004, -0.018), nk[22] + Vector3(0.020, 0.0, -0.028)], 0.0014, d.madde("b09a70", 0.9), g)
	var dl: Array = []
	for i in 4:
		dl.append(d.boru(0.0150, 0.0055, Vector3(0.120 - 0.012 * i, 0.4285 + 0.0022 * i, -0.082 + 0.006 * (i % 2)), d.madde("7a2a1a", 0.45, 0.0, 0.0, 60.0), ic, Vector3(4 * i, 0, 13)))
	d.oynar["sucuk"] = dl
	d.koy(d._top(0.027), Vector3(0.085, 0.440, 0.020), d.madde("9c8a2e", 0.6, 0.0, 0.0, 14.0), g).scale = Vector3(1, 0.62, 1)
	_ayri(d.boru(0.0255, 0.002, Vector3(0.085, 0.4445, 0.020), d.madde("c9bf86", 0.4, 0.0, 0.0, 20.0), g, Vector3(0, 0, -10)))
	for z: float in [0.015, 0.065]:
		d.koy(d._top(0.022), Vector3(-0.15, 0.4475, z), d.madde("b59f82", 0.7), g).scale = Vector3(1, 1.25, 1)
	var st := d.grup(Vector3(-0.055, 0.4215, 0.200), Vector3.ZERO, g)
	_ayri(d.koy(d.torna([[0.0, 0.004], [0.038, 0.0], [0.040, 0.006], [0.040, 0.120], [0.022, 0.165], [0.021, 0.200], [0.024, 0.202], [0.024, 0.212]]), Vector3.ZERO, d.cam("dfe8e6", 0.14), st))
	_ayri(d.boru(0.0375, 0.105, Vector3(0, 0.0575, 0), d.madde("b8b29c", 0.35), st))
	d.koy(d.torna([[0.0, 0.004], [0.026, 0.0], [0.050, 0.022], [0.056, 0.036], [0.053, 0.036], [0.044, 0.020], [0.0, 0.012]]), Vector3(0.080, 0.4225, 0.145), d.madde("3f5a63", 0.25), g)
	var zy: Array = []
	for i in 19:
		var a := i * 2.4
		var rr := 0.0088 * sqrt(float(i))
		var o := d.koy(d._top(0.0088), Vector3(0.080 + cos(a) * rr, 0.4600 - rr * 0.10, 0.145 + sin(a) * rr), d.madde("231a22" if i % 4 else "4a4a22", 0.18), ic if i < 6 else g)
		o.scale = Vector3(1, 0.86, 1.18)
		if i < 6:
			zy.append(o)
	d.oynar["zeytin"] = zy
	# dip: şarap, rakı, turşu, lahana, elma, domates
	d.oynar["sarap"] = _icki("sarap", Vector3(0.095, 0.1265, 0.205), ic, -6)
	d.oynar["raki"] = _icki("raki", Vector3(0.095, 0.1265, 0.112), ic, 7)
	_kavanozcuk(Vector3(-0.12, 0.1265, 0.155), 0.062, 0.20, "6a6e2c", "8a7a3a", g)
	var gl := _gur(5, 1.0)
	d.koy(_yuzey(40, 24, func(u: float, v: float) -> Vector3:
		var a := u * TAU
		var b := v * PI
		var rr := 0.088 * (1.0 + 0.05 * sin(a * 5.0 + 3.0 * b) + 0.05 * gl.get_noise_2d(cos(a) * 3.0, b * 2.0 + sin(a) * 3.0))
		return Vector3(cos(a) * sin(b) * rr, cos(b) * rr * 0.86, sin(a) * sin(b) * rr)), Vector3(-0.13, 0.203, -0.13), _iki_yuz(d.madde("7c8a58", 0.55, 0.0, 0.0, 8.0)), g)
	for a: Array in [[0.080, -0.215, 0.034, "7a1f14"], [0.095, -0.140, 0.035, "8a2a18"], [0.020, -0.215, 0.032, "7a1f14"], [0.085, -0.050, 0.031, "9a7a2a"], [0.010, -0.010, 0.033, "8f4a1e"]]:
		_meyve(Vector3(a[0], 0.1265, a[1]), a[2], a[3], g, 0.86)
	for n: Node in ic.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED

## Kapı rafları: yumurta, reçel, hardal, tereyağı; altta gazozlar ve su.
func _kapi_erzak(kp: Node3D) -> void:
	for i in 5:
		d.koy(d._top(0.0215), Vector3(-0.030, 0.997, 0.115 + i * 0.048), d.madde("b59f82" if i != 3 else "c9c2b2", 0.7), kp).scale = Vector3(1, 1.22, 1)
	_kavanozcuk(Vector3(-0.030, 0.9725, 0.385), 0.024, 0.075, "5a1420", "b09a5a", kp)
	_kavanozcuk(Vector3(-0.030, 0.9725, 0.450), 0.024, 0.060, "a07a1c", "6a2018", kp)
	for z: float in [0.13, 0.20, 0.27]:
		_icki("bira", Vector3(-0.031, 0.4225, z), kp, 180 + _r.randf_range(-12, 12))
	_kavanozcuk(Vector3(-0.030, 0.4225, 0.345), 0.025, 0.110, "8a2a14", "8a8a84", kp)
	d.blok(Vector3(0.042, 0.055, 0.085), Vector3(-0.031, 0.450, 0.430), d.madde("b5a469", 0.7, 0.0, 0.0, 5.0), false, kp)
	for y: float in [0.475, 1.022]: # şişeleri tutan tel
		d.blok(Vector3(0.0035, 0.0035, 0.45), Vector3(-0.0615, y, 0.30), d.madde("a5a49c", 0.22, 1.0), false, kp)
		for k: float in [0.077, 0.523]:
			d.blok(Vector3(0.0035, y - (0.42 if y < 0.6 else 0.97), 0.0035), Vector3(-0.0615, y * 0.5 + (0.21 if y < 0.6 else 0.485), k), d.madde("a5a49c", 0.22, 1.0), false, kp)
			d.blok(Vector3(0.058, 0.0035, 0.0035), Vector3(-0.032, y, k), d.madde("a5a49c", 0.22, 1.0), false, kp)
