class_name KarsiBina
extends Node3D
## Pencereden görünen karşı sıra: dört apartman, camlarının ardındaki odalar ve o odaların gece hayatı.
## Odaların derinliğini golgelendirici/karsi_oda.gdshader çizer; insanların resmi testler/karsi_pisir.tscn'den çıkar.

const S := Daire.SOKAK
const K := Daire.KARSI
const NEON := Vector3(3.4, S + 9.0, K + 0.35)
## x, en, çatı, zemin kat, kat boyu, sıralar [x, tür]: p pencere, b balkon, m merdiven
const BINA := [
	[-17.0, 11.0, 15.0, 4.3, 3.15, [[-21.2, "p"], [-19.2, "p"], [-17.0, "m"], [-14.8, "b"], [-12.8, "p"]]],
	[-5.6, 11.0, 17.6, 4.2, 3.05, [[-10.1, "p"], [-8.3, "p"], [-6.3, "m"], [-4.1, "b"], [-2.5, "p"], [-0.95, "p"]]],
	[5.9, 11.4, 15.9, 4.0, 3.25, [[1.35, "p"], [5.6, "p"], [7.4, "b"], [9.2, "m"], [10.8, "p"]]],
	[17.5, 11.0, 18.4, 4.4, 3.10, [[13.0, "p"], [14.8, "p"], [16.8, "m"], [18.8, "b"], [20.8, "p"]]]]
## bina, x, kat, huy
const HANE := [[1, -0.95, 2, "komsu"], [2, 1.35, 1, "gezen"], [1, -2.5, 1, "tabak"], [2, 5.6, 2, "golge"], [1, -4.1, 3, "gezen"], [2, 7.4, 1, "gazete"], [1, -8.3, 2, "golge"],
	[2, 10.8, 2, "gezen"], [1, -4.1, 1, "bakan"], [2, 5.6, 0, "ocak"], [3, 14.8, 2, "gezen"], [0, -12.8, 2, "sofra"], [1, -2.5, 3, "bakan"], [3, 13.0, 1, "golge"], [2, 1.35, 2, "bakan"]]
const YURU_HIZ := 0.62

var d: Daire
var camlar: Array[Dictionary] = []
var hane: Array[Dictionary] = []      ## içinde birileri yaşayan camlar
var tabak: Dictionary         ## her gece iki tabak koyan kişinin penceresi
var komsu: Dictionary                 ## perdesini Deniz'le birlikte çeken
var merdiven := {}                    ## bina -> aşağıdan yukarı sahanlık camları
var _r := RandomNumberGenerator.new()
var _t := 0.0
var _mz: ShaderMaterial
var _cikan := {}                      ## merdivende yürüyen: bina, t, yon, kat, hedef
var _cik_sure := 14.0

func kur() -> void:
	_r.seed = 35
	_mz = ShaderMaterial.new()
	_mz.shader = load("res://golgelendirici/karsi_oda.gdshader")
	_mz.set_shader_parameter("kisiler", load("res://gorsel/karsi_kisi.png"))
	_mz.set_shader_parameter("gurultu", load("res://gorsel/gurultu.png"))
	var dv := [d.dokulu("worn_plaster_wall", "2k", 3.2, "8b8c80"), d.dokulu("worn_plaster_wall", "2k", 3.6, "a08a6c"), d.dokulu("red_brick", "2k", 1.4, "8d8078"), d.dokulu("worn_plaster_wall", "2k", 3.0, "74808a")]
	for i in BINA.size():
		_bina(i, dv[i])
	_neon_ask()
	_teller()
	_haneler()
	d._kutulari_topla(self)

func _b(boy: Vector3, yer: Vector3, mz: Material) -> void:
	d.blok(boy, yer, mz, false, self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _bina(no: int, dv: Material) -> void:
	var a: Array = BINA[no]
	var x0: float = a[0]
	var w: float = a[1]
	var yk: float = a[2]
	var g: float = a[3]
	var h: float = a[4]
	var tas := d.madde(["66645c", "6d6455", "5b5650", "5e6267"][no], 0.85)
	var kr := d.kar_mz()
	var sol := x0 - w * 0.5
	var sag := x0 + w * 0.5
	var kat := int((yk - g - 0.7) / h)
	var arka := d.madde("0c0b0b", 1.0)
	_b(Vector3(w, yk, 7.0), Vector3(x0, S + yk * 0.5, K - 0.42 - 3.5), arka)
	# zemin kat: taş kaplama, derzleri
	_b(Vector3(w, g, 0.44), Vector3(x0, S + g * 0.5, K - 0.21), dv)
	_b(Vector3(w, 0.9, 0.08), Vector3(x0, S + 0.45, K + 0.03), tas)
	_b(Vector3(w + 0.1, 0.24, 0.24), Vector3(x0, S + g - 0.12, K + 0.06), tas)
	_b(Vector3(w + 0.1, 0.05, 0.24), Vector3(x0, S + g + 0.02, K + 0.07), kr)
	# üst katlar sıra sıra örülür; camlar duvarın içinde kalır
	var kenar := sol
	for q: Array in a[5]:
		var x: float = q[0]
		var tur: String = q[1]
		var cw: float = {"p": 1.02, "b": 1.10, "m": 0.90}[tur]
		var ch: float = {"p": 1.62, "b": 2.16, "m": 1.30}[tur]
		_b(Vector3(x - cw * 0.5 - kenar, yk - g, 0.42), Vector3((x - cw * 0.5 + kenar) * 0.5, S + (yk + g) * 0.5, K - 0.21), dv)
		kenar = x + cw * 0.5
		var alt := S + g
		for i in kat:
			var tb := S + g + i * h + 0.05 # dairenin döşemesi
			var taban: float = {"p": 1.58, "b": 1.14, "m": 1.45}[tur]
			var orta := tb + taban - (h * 0.5 if tur == "m" and i > 0 else 0.0) # merdiven camları kat arasındadır
			_b(Vector3(cw, orta - ch * 0.5 - alt, 0.42), Vector3(x, (orta - ch * 0.5 + alt) * 0.5, K - 0.21), dv)
			alt = orta + ch * 0.5
			_pencere(no, i, x, orta, cw, ch, tur, tas, kr, taban)
		_b(Vector3(cw, S + yk - alt, 0.42), Vector3(x, (S + yk + alt) * 0.5, K - 0.21), dv)
	_b(Vector3(sag - kenar, yk - g, 0.42), Vector3((sag + kenar) * 0.5, S + (yk + g) * 0.5, K - 0.21), dv)
	_dam(no, x0, w, yk, tas, kr)
	_zemin_kat(no, a, tas, kr)

func _pencere(no: int, i: int, x: float, y: float, w: float, h: float, tur: String, tas: Material, kr: Material, taban: float) -> void:
	var ah := d.madde(["8b8672", "5d4a38", "4d4a45", "787f80"][no], 0.7)
	var cz := K - 0.17
	# söve, denizlik, üst taş
	for s: float in [-1.0, 1.0]:
		_b(Vector3(0.10, h + 0.02, 0.05), Vector3(x + s * (w * 0.5 + 0.05), y, K + 0.02), tas)
	_b(Vector3(w + 0.30, 0.15, 0.09), Vector3(x, y + h * 0.5 + 0.07, K + 0.03), tas)
	_b(Vector3(w + 0.30, 0.035, 0.10), Vector3(x, y + h * 0.5 + 0.16, K + 0.035), kr)
	if tur != "b":
		_b(Vector3(w + 0.26, 0.09, 0.34), Vector3(x, y - h * 0.5 - 0.045, K - 0.02), tas)
		_b(Vector3(w - 0.02 + _r.randf_range(0.0, 0.2), _r.randf_range(0.03, 0.07), 0.24), Vector3(x + _r.randf_range(-0.03, 0.03), y - h * 0.5 + 0.02, K + 0.02), kr)
	# bazı pencereler çoktan kapanmış: örülmüş ya da tahtayla çakılmış
	var z := _r.randf() if not HANE.any(func(q: Array) -> bool: return q[0] == no and q[1] == x and q[2] == i) else 1.0
	if tur == "p" and z < 0.10 and absf(x) > 2.0:
		_b(Vector3(w, h, 0.1), Vector3(x, y, K - 0.16), d.dokulu("red_brick", "2k", 1.4, "a59a92"))
		return
	if tur == "p" and z < 0.17 and absf(x) > 2.0:
		_b(Vector3(w, h, 0.05), Vector3(x, y, K - 0.24), d.madde("090807", 1.0))
		var th := d.madde("4f3f2e", 0.9)
		for j in 6:
			d.blok(Vector3(w + 0.06, 0.19, 0.03), Vector3(x, y - h * 0.5 + 0.14 + j * h / 6.0, K - 0.10 + 0.02 * (j % 2)), th, false, self, Vector3(0, 0, _r.randf_range(-5.0, 5.0)))
		return
	# doğrama
	for s: float in [-1.0, 1.0]:
		_b(Vector3(0.06, h, 0.07), Vector3(x + s * (w * 0.5 - 0.03), y, cz + 0.03), ah)
		_b(Vector3(w, 0.06, 0.07), Vector3(x, y + s * (h * 0.5 - 0.03), cz + 0.03), ah)
	_b(Vector3(0.055, h, 0.055), Vector3(x, y, cz + 0.03), ah)
	_b(Vector3(w, 0.05, 0.055), Vector3(x, y + h * 0.20, cz + 0.03), ah)
	if tur == "b":
		_b(Vector3(w, 0.55, 0.05), Vector3(x, y - h * 0.5 + 0.30, cz + 0.02), ah)
		_balkon(x, y - h * 0.5, i, tas, kr)
	# cam ve ardındaki oda
	var q := QuadMesh.new()
	q.size = Vector2(w - 0.06, h - 0.06)
	var n := d.koy(q, Vector3(x, y, cz), _mz, self)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var c := {"n": n, "no": no, "kat": i, "x": x, "y": y, "tur": tur, "isik": 0.0, "hedef": 0.0, "sol": 0.0, "sag": 0.0, "h_sol": 0.0, "h_sag": 0.0, "tul": 0.0,
		"tohum": camlar.size() * 1.37 + 0.5, "soba": 0.0, "sofra": 2.0 if tur == "m" else 0.0, "tabaklar": Vector4(-2, 0, 0, 0), "a": Vector4(0, 1.5, 0, 0), "b": Vector4(0, 1.5, 0, 0), "titrek": 0.0, "ses": _r.randf() * 9.0}
	var rk := Color("ffc07a") if _r.randf() < 0.7 else Color("ffe0ae")
	if tur == "m":
		rk = Color("d9e0a8")
		merdiven.get_or_add(no, []).append(c)
	else:
		var pe := _r.randf()
		c["h_sol"] = 0.16 + 0.12 * _r.randf() if pe < 0.55 else (1.0 if pe < 0.80 else 0.0)
		c["h_sag"] = 0.16 + 0.12 * _r.randf() if pe < 0.50 else (1.0 if pe < 0.78 else 0.0)
		c["tul"] = 1.0 if _r.randf() < 0.3 else 0.0
		c["hedef"] = _r.randf_range(0.55, 1.0) if _r.randf() < 0.26 else 0.0
	c["sol"] = c["h_sol"]
	c["sag"] = c["h_sag"]
	c["isik"] = c["hedef"]
	c["guc"] = maxf(c["hedef"], 0.8)
	n.set_instance_shader_parameter("renk", Vector4(rk.r, rk.g * rk.g, rk.b * rk.b, taban))
	n.set_instance_shader_parameter("boy", q.size)
	camlar.append(c)
	_yaz(c)

func _balkon(x: float, y: float, i: int, tas: Material, kr: Material) -> void:
	var dm := d.madde("1d1c1c", 0.6, 0.5)
	var on := K + 0.78
	_b(Vector3(1.9, 0.12, 0.82), Vector3(x, y - 0.06, K + 0.40), tas)
	_b(Vector3(1.8, 0.06, 0.62), Vector3(x, y + 0.03, K + 0.47), kr)
	for s: float in [-1.0, 1.0]: # altındaki konsollar, yan korkuluk
		_b(Vector3(0.12, 0.26, 0.5), Vector3(x + s * 0.72, y - 0.24, K + 0.24), tas)
		_b(Vector3(0.03, 0.03, 0.76), Vector3(x + s * 0.92, y + 0.96, K + 0.40), dm)
		for j in 6:
			_b(Vector3(0.018, 0.94, 0.018), Vector3(x + s * 0.92, y + 0.48, K + 0.10 + j * 0.13), dm)
	_b(Vector3(1.87, 0.035, 0.04), Vector3(x, y + 0.96, on), dm)
	_b(Vector3(1.84, 0.035, 0.05), Vector3(x, y + 0.99, on), kr)
	_b(Vector3(1.87, 0.025, 0.025), Vector3(x, y + 0.12, on), dm)
	for j in 15:
		_b(Vector3(0.018, 0.94, 0.018), Vector3(x - 0.91 + j * 0.13, y + 0.48, on), dm)
	if i % 2 == 0: # ipte donup kalmış çamaşır
		_b(Vector3(1.84, 0.006, 0.006), Vector3(x, y + 1.42, on - 0.08), dm)
		for s: float in [-1.0, 1.0]:
			_b(Vector3(0.022, 0.46, 0.022), Vector3(x + s * 0.92, y + 1.2, on - 0.08), dm)
		# gömlek, uzun don, havlu; hepsi buz tutmuş
		var bz := [d.madde("8d877a", 0.95), d.madde("6b5a52", 0.95), d.madde("5f6872", 0.95)]
		var u := y + 1.41
		var z := on - 0.08
		for p: Array in [[0, 0.36, 0.56, -0.56, 0.28, 0.0], [0, 0.13, 0.46, -0.80, 0.25, -14.0], [0, 0.13, 0.46, -0.32, 0.25, 14.0], [1, 0.34, 0.20, 0.06, 0.10, 0.0], [1, 0.15, 0.62, -0.03, 0.44, -3.0], [1, 0.15, 0.58, 0.16, 0.42, 4.0], [2, 0.40, 0.50, 0.60, 0.25, 0.0]]:
			d.blok(Vector3(p[1], p[2], 0.016), Vector3(x + p[3], u - p[4], z), bz[(p[0] + i) % 3], false, self, Vector3(0, 0, p[5]))
	else: # kömür kovası ve sandık
		_b(Vector3(0.42, 0.34, 0.34), Vector3(x - 0.62, y + 0.22, K + 0.34), d.madde("5a4632", 0.9))
		_b(Vector3(0.42, 0.05, 0.34), Vector3(x - 0.62, y + 0.41, K + 0.34), kr)
		d.boru(0.13, 0.30, Vector3(x + 0.60, y + 0.20, K + 0.36), d.madde("36393c", 0.5, 0.6), self)

func _dam(no: int, x0: float, w: float, yk: float, tas: Material, kr: Material) -> void:
	var u := S + yk
	var dm := d.madde("2b2a2a", 0.6, 0.5)
	_b(Vector3(w + 0.2, 0.30, 0.34), Vector3(x0, u - 0.05, K + 0.10), tas)
	_b(Vector3(w + 0.36, 0.14, 0.50), Vector3(x0, u + 0.16, K + 0.16), tas)
	_b(Vector3(w + 0.30, 0.13, 0.62), Vector3(x0, u + 0.29, K + 0.10), kr)
	for j in int(w / 0.42): # saçak altı dişleri
		_b(Vector3(0.16, 0.17, 0.16), Vector3(x0 - w * 0.5 + 0.3 + j * 0.42, u - 0.27, K + 0.10), tas)
	d.boru(0.065, w + 0.2, Vector3(x0, u + 0.13, K + 0.44), dm, self, Vector3(0, 0, 90)) # yağmur oluğu
	var ix := x0 + w * 0.5 - 0.16
	d.boru(0.05, yk - 0.3, Vector3(ix, S + yk * 0.5 + 0.1, K + 0.10), dm, self)
	for j in int(yk / 2.4):
		_b(Vector3(0.15, 0.04, 0.12), Vector3(ix, S + 1.2 + j * 2.4, K + 0.07), dm)
	var bz := StandardMaterial3D.new() # oluktan sarkan buz
	bz.albedo_color = Color(0.62, 0.72, 0.85, 0.75)
	bz.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bz.roughness = 0.1
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var kn := CylinderMesh.new()
	kn.top_radius = 0.022
	kn.bottom_radius = 0.0
	kn.height = 1.0
	kn.radial_segments = 6
	mm.mesh = kn
	mm.instance_count = 46
	for j in 46:
		var uz := 0.08 + 0.42 * pow(_r.randf(), 2.5)
		mm.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3(0.7 + uz, uz, 0.7 + uz)), Vector3(x0 + _r.randf_range(-0.5, 0.5) * w, u + 0.08 - uz * 0.5, K + 0.46)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = bz
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	# bacalar
	var tg := d.dokulu("red_brick", "2k", 1.4, "6d625c")
	for s: float in [-0.32, 0.12, 0.36]:
		var bx := x0 + s * w
		_b(Vector3(0.9, 1.7, 0.6), Vector3(bx, u + 0.9, K - 2.2), tg)
		_b(Vector3(1.02, 0.14, 0.72), Vector3(bx, u + 1.76, K - 2.2), kr)
		for e: float in [-0.22, 0.22]:
			d.boru(0.11, 0.5, Vector3(bx + e, u + 2.0, K - 2.2), d.madde("5e3b2c", 0.9), self)
	if no in [1, 2]:
		_duman(Vector3(x0 + 0.12 * w, u + 2.3, K - 2.2))

func _duman(yer: Vector3) -> void:
	var p := GPUParticles3D.new()
	p.amount = 14
	p.lifetime = 7.0
	p.preprocess = 7.0
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3(0.5, 1, 0)
	m.spread = 8.0
	m.initial_velocity_min = 0.5
	m.initial_velocity_max = 0.8
	m.gravity = Vector3(0.10, 0.02, 0)
	m.scale_min = 0.8
	m.scale_max = 1.3
	var bc := Curve.new()
	bc.add_point(Vector2(0, 0.25))
	bc.add_point(Vector2(1, 1.0))
	var bt := CurveTexture.new()
	bt.curve = bc
	m.scale_curve = bt
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 0.0))
	gr.set_color(1, Color(1, 1, 1, 0.0))
	gr.add_point(0.12, Color(1, 1, 1, 0.30))
	var gt := GradientTexture1D.new()
	gt.gradient = gr
	m.color_ramp = gt
	p.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(2.4, 2.4)
	var z := StandardMaterial3D.new()
	z.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	z.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	z.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	z.vertex_color_use_as_albedo = true
	z.albedo_color = Color("2b303c")
	var rg := GradientTexture2D.new()
	rg.fill = GradientTexture2D.FILL_RADIAL
	rg.fill_from = Vector2(0.5, 0.5)
	rg.fill_to = Vector2(0.5, 0.0)
	rg.gradient = Gradient.new()
	rg.gradient.set_color(0, Color.WHITE)
	rg.gradient.set_color(1, Color(1, 1, 1, 0))
	z.albedo_texture = rg
	q.material = z
	p.draw_pass_1 = q
	p.position = yer
	p.visibility_aabb = AABB(Vector3(-3, -1, -3), Vector3(9, 8, 6))
	add_child(p)

func _zemin_kat(no: int, a: Array, tas: Material, kr: Material) -> void:
	var mx: float = a[5].filter(func(q: Array) -> bool: return q[1] == "m")[0][0]
	var ah := d.madde(["3b2f22", "33251a", "2a3330", "3a2622"][no], 0.6)
	var ks := d.madde("0a0a0b", 1.0)
	# apartman kapısı: taş söve, iki kanat, üstünde ışıklık ve lamba
	_b(Vector3(1.9, 2.9, 0.10), Vector3(mx, S + 1.45 + 0.16, K + 0.04), tas)
	_b(Vector3(1.5, 2.62, 0.04), Vector3(mx, S + 1.31 + 0.2, K + 0.09), ks)
	for s: float in [-1.0, 1.0]:
		_b(Vector3(0.70, 2.02, 0.05), Vector3(mx + s * 0.36, S + 1.22, K + 0.11), ah)
		_b(Vector3(0.46, 0.80, 0.02), Vector3(mx + s * 0.36, S + 1.62, K + 0.14), ks)
		_b(Vector3(0.46, 0.55, 0.02), Vector3(mx + s * 0.36, S + 0.72, K + 0.14), d.madde("1d1610", 0.7))
	_b(Vector3(1.44, 0.44, 0.03), Vector3(mx, S + 2.52, K + 0.11), d.madde("c79a5c", 0.6, 0.0, 0.55))
	for j in 5:
		_b(Vector3(0.025, 0.44, 0.03), Vector3(mx - 0.56 + j * 0.28, S + 2.52, K + 0.13), ah)
	_b(Vector3(2.1, 0.16, 0.5), Vector3(mx, S + 0.24, K + 0.3), tas)
	_b(Vector3(2.2, 0.08, 0.7), Vector3(mx, S + 3.10, K + 0.34), tas)
	_b(Vector3(2.2, 0.10, 0.7), Vector3(mx, S + 3.18, K + 0.34), kr)
	# dükkânlar: inik kepenk, tente, karanlık vitrin
	var sac := d.madde("3e4246", 0.5, 0.8)
	var ciz := d.madde("565a5e", 0.5, 0.8)
	for q: Array in [[4.6, 3.4, true], [-3.0, 3.6, false], [-8.9, 3.4, true], [-13.6, 3.2, false], [-20.0, 3.4, true], [14.1, 3.0, false], [20.2, 3.4, true]]:
		if absf(q[0] - a[0]) > a[1] * 0.5:
			continue
		var w: float = q[1]
		_b(Vector3(w + 0.3, 2.95, 0.08), Vector3(q[0], S + 1.6, K + 0.03), ah)
		_b(Vector3(w + 0.3, 0.46, 0.14), Vector3(q[0], S + 3.12, K + 0.08), ah) # boş kalmış tabela yeri
		_b(Vector3(w + 0.3, 0.05, 0.18), Vector3(q[0], S + 3.37, K + 0.09), kr)
		if q[2]:
			_b(Vector3(w, 2.6, 0.06), Vector3(q[0], S + 1.4, K + 0.08), sac)
			for i in 22:
				_b(Vector3(w, 0.025, 0.05), Vector3(q[0], S + 0.2 + i * 0.118, K + 0.12), ciz)
		else:
			_b(Vector3(w - 0.2, 1.75, 0.03), Vector3(q[0], S + 1.78, K + 0.08), d.madde("10151c", 0.08))
			for i in 4:
				_b(Vector3(0.05, 1.8, 0.05), Vector3(q[0] - w * 0.5 + 0.1 + i * (w - 0.2) / 3.0, S + 1.78, K + 0.10), ah)
			for i in 12: # çizgili tente
				d.blok(Vector3(w / 12.0, 0.025, 1.05), Vector3(q[0] - w * 0.5 + (i + 0.5) * w / 12.0, S + 2.78, K + 0.58), d.madde("6b2f28" if i % 2 == 0 else "8f8571", 0.95), false, self, Vector3(20, 0, 0))
			d.blok(Vector3(w, 0.05, 0.75), Vector3(q[0], S + 2.86, K + 0.46), kr, false, self, Vector3(20, 0, 0))

## Neon yüzün duvara tutunduğu demir; yüzün önünde pencere yoktur.
func _neon_ask() -> void:
	var dm := d.madde("1d1c1c", 0.6, 0.5)
	for s: float in [-1.0, 1.0]:
		_b(Vector3(0.05, 0.05, 0.36), Vector3(NEON.x + s * 0.5, NEON.y + 0.48, K + 0.17), dm)
		_b(Vector3(0.05, 0.05, 0.36), Vector3(NEON.x + s * 0.5, NEON.y - 0.48, K + 0.17), dm)
	_b(Vector3(0.30, 0.40, 0.14), Vector3(NEON.x + 0.95, NEON.y - 0.75, K + 0.07), dm) # trafosu
	d.kivrim([Vector3(NEON.x + 0.9, NEON.y - 0.6, K + 0.12), Vector3(NEON.x + 0.75, NEON.y - 0.35, K + 0.2), Vector3(NEON.x + 0.55, NEON.y - 0.3, K + 0.33)], 0.012, dm, self)

func _teller() -> void:
	var tl := d.madde("0d0d0f", 0.7)
	for q: Array in [[Vector3(-9.2, S + 13.6, K + 0.1), Vector3(-4.5, S + 12.6, -3.3), 1.0], [Vector3(-9.0, S + 13.5, K + 0.1), Vector3(-4.3, S + 12.5, -3.3), 1.2], [Vector3(11.7, S + 14.4, K + 0.1), Vector3(5.8, S + 13.0, -3.3), 1.1]]:
		var n := []
		for i in 13:
			var u := i / 12.0
			n.append((q[0] as Vector3).lerp(q[1], u) - Vector3(0, q[2] * 4.0 * u * (1.0 - u) * 0.5, 0))
		d.kivrim(n, 0.012, tl, self)

# --- hayat
func _sec(no: int, x: float, kat: int) -> Dictionary:
	for c in camlar:
		if c["no"] == no and c["kat"] == kat and absf(c["x"] - x) < 0.3:
			return c
	return {}

## Her hanenin bir alışkanlığı vardır.
func _haneler() -> void:
	for q: Array in HANE:
		var c := _sec(q[0], q[1], q[2])
		if c.is_empty():
			continue
		c["huy"] = q[3]
		c["is"] = ""
		c["sure"] = _r.randf_range(0.0, 6.0)
		c["yuru"] = 0 if hane.size() % 2 == 0 else 16
		# yürüyen, duran ve perde çeken aynı kişidir: çaydanlık ya da saat; komşu ampul
		c["kisi"] = 0 if q[3] == "komsu" else [1, 3, 6, 7][hane.size() % 4] if q[3] == "bakan" else 4 if c["yuru"] == 0 else 5
		c["el"] = 27 if c["yuru"] == 0 else 30
		c["px"] = -2.4
		c["guc"] = _r.randf_range(0.75, 1.0)
		c["hedef"] = c["guc"]
		c["isik"] = c["guc"]
		c["tul"] = 1.0 if q[3] == "golge" else 0.0
		c["acik_sol"] = 0.17 + 0.1 * _r.randf()
		c["acik_sag"] = 0.17 + 0.1 * _r.randf()
		for s: String in ["sol", "sag"]:
			c["h_" + s] = c["acik_" + s]
			c[s] = c["acik_" + s]
		match q[3]:
			"sofra":
				c["sofra"] = 1.0
				c["a"] = Vector4(-0.62, 1.35, 24, 1)
				c["b"] = Vector4(0.62, 1.40, 25, 1)
			"gazete":
				c["a"] = Vector4(0.12, 1.2, 29, 1)
			"ocak":
				c["soba"] = 1.0
				c["hedef"] = 0.16
				c["guc"] = 0.16
				c["a"] = Vector4(0.1, 1.3, 28, 1)
			"tabak": # sofra.gd yönetir
				tabak = c
				c["tabaklar"] = Vector4(-1, -1, 0, 0)
				c["tohum"] = 11.5
				c["hedef"] = 0.0
				c["isik"] = 0.0
				c["guc"] = 1.0
				for s: String in ["sol", "sag"]:
					c["acik_" + s] = 0.03
					c["h_" + s] = 0.03
					c[s] = 0.03
			"komsu":
				komsu = c
				c["px"] = 0.23
				c["yuru"] = 32
		hane.append(c)

func _yaz(c: Dictionary) -> void:
	var n: MeshInstance3D = c["n"]
	n.set_instance_shader_parameter("oda", Vector4(c["tohum"], c["isik"] * (1.0 - c["titrek"]), c["soba"] * (0.8 + 0.2 * sin(_t * 7.0) * sin(_t * 3.1)), c["sofra"]))
	n.set_instance_shader_parameter("perde", Vector4(c["sol"], c["sag"], c["tul"], _t * 0.7 + c["ses"]))
	n.set_instance_shader_parameter("kisi_a", c["a"])
	n.set_instance_shader_parameter("kisi_b", c["b"])
	if c["tabaklar"].x > -1.5:
		n.set_instance_shader_parameter("sofra", c["tabaklar"])

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	_t += dt
	for c in hane:
		c["sure"] -= dt
		_yasa(c, dt)
	_merdiven(dt)
	for c in camlar:
		var once: float = c["isik"] + c["sol"] + c["sag"]
		c["isik"] = move_toward(c["isik"], c["hedef"], dt * 9.0)
		for s: String in ["sol", "sag"]:
			c[s] = lerpf(c[s], c["h_" + s], 1.0 - exp(-dt * 2.6))
		if c.has("huy") or c["tur"] == "m" or absf(once - c["isik"] - c["sol"] - c["sag"]) > 0.0005:
			_yaz(c)

func _perde_ayarla(c: Dictionary, kapali: bool) -> void:
	c["h_sol"] = 1.0 if kapali else c["acik_sol"]
	c["h_sag"] = 1.0 if kapali else c["acik_sag"]

## Yürüyerek hedefe gider; varınca doğru döner.
func _git(c: Dictionary, x: float, z: float, dt: float) -> bool:
	var k: float = x - c["px"]
	if absf(k) < 0.03:
		return true
	c["px"] += signf(k) * minf(absf(k), YURU_HIZ * dt)
	c["a"] = Vector4(c["px"], z, c["yuru"] + int(_t * 5.6) % 8, signf(k))
	return false

func _dur(c: Dictionary, z: float, kare: int) -> void:
	c["a"] = Vector4(c["px"], z, kare, 1)

func _yasa(c: Dictionary, dt: float) -> void:
	var on: int = 8 + c["kisi"]
	match c["huy"]:
		"komsu": # Deniz'in perdesi ne yaparsa onunki de onu yapar; biraz gecikerek
			var kapali: bool = d.kullanim != null and d.kullanim.acik.get("d_perde", false)
			if kapali != (c["is"] == "kapali"):
				if c["is"] in ["", "acik", "kapali"]:
					c["is"] = "cekiyor" if kapali else "aciyor"
					c["sure"] = 1.5
			if c["is"] in ["cekiyor", "aciyor"]:
				c["a"] = Vector4(-0.1, 0.42, 26, 1)
				if c["sure"] < 0.9:
					_perde_ayarla(c, c["is"] == "cekiyor")
				if c["sure"] < 0.0:
					c["is"] = "kapali" if c["is"] == "cekiyor" else "acik"
			else: # perde kapalıyken de arkasında durur; kâğıt işini mektup.gd yönetir
				match c.get("posta", ""):
					"git", "yok":
						if _git(c, 2.4, 1.1, dt):
							c["a"].w = 0.0
					"gel":
						if _git(c, 0.23, 0.50, dt):
							_dur(c, 0.50, on)
					"as":
						c["a"] = Vector4(0.02, 0.42, 26, 1)
					_:
						if absf(c["px"] - 0.23) < 0.04 or _git(c, 0.23, 0.50, dt):
							_dur(c, 0.50, on)
			c["titrek"] = c.get("kirp", 0.0)
		"gezen", "golge":
			var z := 0.55 if c["huy"] == "golge" else 1.25
			match c["is"]:
				"":
					if c["sure"] < 0.0:
						c["is"] = "geliyor"
						c["px"] = -2.4 if _r.randf() < 0.5 else 2.4
						c["yer"] = _r.randf_range(-0.35, 0.35) if _r.randf() < 0.65 else -signf(c["px"]) * 2.4
				"geliyor":
					if _git(c, c["yer"], z, dt):
						c["is"] = "duruyor" if absf(c["yer"]) < 1.0 else ""
						c["sure"] = _r.randf_range(5.0, 11.0) if c["is"] == "duruyor" else _r.randf_range(3.0, 10.0)
						c["a"].w = 0.0 if c["is"] == "" else 1.0
						c["cek"] = c["huy"] == "gezen" and _r.randf() < 0.4
				"duruyor":
					_dur(c, 0.45 if c["huy"] == "gezen" else z, on)
					if c["cek"] and c["sure"] < 1.6:
						c["a"] = Vector4(c["px"], 0.42, c["el"], 1)
						_perde_ayarla(c, c["h_sol"] < 0.9)
						c["cek"] = false
						c["is"] = "perdede"
					elif c["sure"] < 0.0:
						c["is"] = "gidiyor"
						c["yer"] = 2.4 if _r.randf() < 0.5 else -2.4
				"perdede":
					if c["sure"] < 0.0:
						c["is"] = "gidiyor"
						c["yer"] = 2.4 if _r.randf() < 0.5 else -2.4
				"gidiyor":
					if _git(c, c["yer"], z, dt):
						c["is"] = ""
						c["a"].w = 0.0
						c["sure"] = _r.randf_range(3.0, 12.0)
						if _r.randf() < 0.3: # çıkarken ışığı söndürür
							c["hedef"] = 0.0
							c["is"] = "karanlik"
							c["sure"] = _r.randf_range(8.0, 22.0)
				"karanlik":
					if c["sure"] < 0.0:
						c["hedef"] = c["guc"]
						c["is"] = ""
						c["sure"] = 1.2
		"bakan": # uzun uzun durur; ampulü arada bayılır
			_dur(c, 0.70, on)
			c["a"].w = 1.0 if fmod(_t + c["ses"] * 7.0, 58.0) < 40.0 else 0.0
			c["titrek"] = 0.7 if fmod(_t * 11.0 + c["ses"], 1.0) > 0.5 and fmod(_t + c["ses"], 13.0) < 0.6 else 0.0

## Biri eve gelir ya da çıkar: sahanlık ışıkları yanar, gölgesi kat kat ilerler, sonunda bir dairenin ışığı değişir.
func ziyaret() -> void:
	_cikan = {"no": 1, "kat": 2, "t": 0.0, "hedef": {}, "yukari": true}

func _merdiven(dt: float) -> void:
	if _cikan.is_empty():
		_cik_sure -= dt
		if _cik_sure < 0.0:
			var no: int = 1 if _r.randf() < 0.5 else 2
			var kat := _r.randi_range(1, merdiven[no].size() - 1)
			var aday := camlar.filter(func(c: Dictionary) -> bool: return c["no"] == no and c["kat"] == kat and not c.has("huy") and c["tur"] != "m")
			_cikan = {"no": no, "kat": kat, "t": 0.0, "hedef": aday[_r.randi() % aday.size()] if not aday.is_empty() else {}}
			_cikan["yukari"] = _cikan["hedef"].is_empty() or _cikan["hedef"]["hedef"] < 0.1
			if not _cikan["yukari"]:
				_cikan["hedef"]["hedef"] = 0.0
		return
	_cikan["t"] += dt
	var t: float = _cikan["t"] - 1.5
	var sr: Array = merdiven[_cikan["no"]]
	var top: float = (_cikan["kat"] + 1) * 5.0
	for i in sr.size():
		var c: Dictionary = sr[i]
		c["hedef"] = 1.3 if t > -1.0 and t < top + 3.0 else 0.0
		var u: float = t - (i if _cikan["yukari"] else _cikan["kat"] - i) * 5.0
		var icerde: bool = u > 0.0 and u < 4.6 and i <= _cikan["kat"]
		var yn := 1.0 if _cikan["yukari"] else -1.0
		c["a"] = Vector4(yn * (-1.5 + u * 0.65), 0.9, 16 + int(_t * 5.6) % 8, yn if icerde else 0.0)
	if t > top + 1.4 and _cikan["yukari"] and not _cikan["hedef"].is_empty():
		_cikan["hedef"]["hedef"] = _cikan["hedef"]["guc"]
	if t > top + 4.0:
		_cikan = {}
		_cik_sure = _r.randf_range(18.0, 45.0)
