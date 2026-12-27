class_name GercekYuz
extends Node
## Deniz'in gerçekçi başı (araclar/gercek_yuz.py). Bedenin iskeletine takılır, yalnız aynada görünür (4. katman değeri).
## Menüdeki yüz, saç, sakal, gözlük ve renkleri giyer; göz kırpar, kaş çatar, sigara içerken dudağını büzer.

const KLS := "res://modeller/deniz/yuz/%s/%s.res"
const DERI := {"kemikli": "yorgun", "koseli": "genc", "yorgun": "yorgun", "yarali": "genc"}
static var _bilgi: Dictionary = {}
var iskelet: Skeleton3D
var katman := 4
var buz := 0.0          ## 0..1 dudak büzme (sigara, üfleme)
var cat := 0.0          ## 0..1 kaş çatma (duman göze kaçınca)
var ac := 0.0           ## 0..1 ağzın aralanması
var _p: Dictionary = {}
var _kirp := 0.0
var _kirp_t := 1.5
var _simdi := {"kirp": 0.0, "cat": 0.0, "kaldir": 0.0, "buz": 0.0, "ac": 0.0}

func _init(i: Skeleton3D) -> void:
	iskelet = i
	if _bilgi.is_empty():
		_bilgi = JSON.parse_string(FileAccess.get_file_as_string("res://modeller/deniz/yuz.json"))

func giy(s: Dictionary, k: Dictionary) -> void:
	for m: MeshInstance3D in _p.values():
		m.queue_free()
	_p.clear()
	var palet: Dictionary = k["paletler"][0]
	for p: Dictionary in k["paletler"]:
		if p["id"] == s["palet"]:
			palet = p
	var sac := Color(k["sac_renkleri"][0][2])
	for r: Array in k["sac_renkleri"]:
		if r[0] == s["sac_rengi"]:
			sac = Color(r[2])
	sac = sac.darkened(0.25) # menüdeki düz boya; gerçek telde ışık açar
	var yuz: String = s["yuz"]
	var d := ShaderMaterial.new()
	d.shader = preload("res://golgelendirici/deri_gercek.gdshader")
	var ton: String = DERI[yuz]
	var ort: Array = _bilgi[ton]
	var ten := Color(palet["deri"])
	d.set_shader_parameter("boya", Vector3(_oran(ten.r, ort[0]), _oran(ten.g, ort[1]), _oran(ten.b, ort[2])))
	d.set_shader_parameter("d_renk", load("res://gorsel/yuz/deri_%s.jpg" % ton))
	d.set_shader_parameter("d_norm", load("res://gorsel/yuz/deri_nor%s.png" % ("_yara" if yuz == "yarali" else "")))
	d.set_shader_parameter("d_maske", load("res://gorsel/yuz/maske.png"))
	d.set_shader_parameter("kil_rengi", sac.darkened(0.2))
	d.set_shader_parameter("sakal", {"": 0.35, "kirli": 1.35, "biyik": 0.6, "keci": 0.7}.get(s["sakal"], 1.3))
	d.set_shader_parameter("sac", 0.0 if s["sac"] == "" else (0.85 if s["sac"] == "sifir" else 0.95))
	d.set_shader_parameter("yara", 1.0 if yuz == "yarali" else 0.0)
	_ekle(yuz, "deri", d)
	var g := StandardMaterial3D.new()
	g.albedo_texture = load("res://gorsel/yuz/goz.png")
	g.albedo_color = Color(0.92, 0.90, 0.88)
	g.roughness = 0.25
	_ekle(yuz, "goz", g)
	var kr := StandardMaterial3D.new()
	kr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	kr.albedo_color = Color(1, 1, 1, 0.04)
	kr.roughness = 0.04
	kr.metallic_specular = 0.7
	_ekle(yuz, "kornea", kr)
	_ekle(yuz, "kas", _sac("kas_dolgun" if yuz in ["koseli", "yarali"] else "kas_ince", sac, 0.62, 0.2))
	_ekle(yuz, "kirpik", _sac("kirpik", Color(0.03, 0.025, 0.02), 0.3, 0.0))
	if s["sac"] not in ["", "sifir"]:
		_ekle(yuz, "sac_" + s["sac"], _sac("sac_" + s["sac"], sac, 0.35, 1.0))
	var kisa := _sac("sakal_kisa", sac, 0.4, 0.35)
	var uzun := _sac("sakal_uzun", sac, 0.22, 0.4)
	var biyik := _sac("sakal_biyik", sac, 0.2, 0.4)
	match String(s["sakal"]):
		"kisa":
			_ekle(yuz, "sakal_kisa", kisa)
		"uzun":
			_ekle(yuz, "sakal_kisa", kisa)
			_ekle(yuz, "sakal_uzun", uzun)
			_ekle(yuz, "sakal_biyik", biyik)
		"keci":
			_ekle(yuz, "sakal_kecialt", kisa)
			_ekle(yuz, "sakal_keci", uzun)
			_ekle(yuz, "sakal_biyik", biyik)
		"biyik":
			_ekle(yuz, "sakal_biyik", biyik)
	if s["gozluk"] != "":
		_gozluk()

static func _oran(ten: float, ort: float) -> float:
	return minf(pow(ten / ort, 2.2) * 1.25, 1.2) # doku doğrusal uzayda boyanır; elin tonuyla aynı düşer

func _sac(ad: String, renk: Color, esik: float, parlak: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://golgelendirici/sac_gercek.gdshader")
	m.set_shader_parameter("d", load("res://gorsel/yuz/%s.png" % ad))
	m.set_shader_parameter("renk", renk)
	m.set_shader_parameter("esik", esik)
	m.set_shader_parameter("parlak", parlak)
	return m

func _ekle(yuz: String, ad: String, mz: Material) -> void:
	var m := MeshInstance3D.new()
	m.mesh = load(KLS % [yuz, ad])
	m.material_override = mz
	iskelet.add_child(m)
	m.skin = iskelet.create_skin_from_rest_transforms()
	m.skeleton = NodePath("..")
	m.layers = katman
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	m.extra_cull_margin = 0.3
	_p[ad] = m

func _gozluk() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var boru := func(n: Array, r: float, kapali: bool) -> void:
		var s := n.size()
		for i in (s if kapali else s - 1):
			for j in 8:
				for q: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
					var a: int = i + q[0]
					var p: Vector3 = n[a % s]
					var t: Vector3 = (n[(a + 1) % s] - n[(a - 1 + s) % s]).normalized() if kapali or (a > 0 and a < s - 1) else (n[mini(a + 1, s - 1)] - n[maxi(a - 1, 0)]).normalized()
					var u := t.cross(Vector3.UP if absf(t.y) < 0.9 else Vector3.RIGHT).normalized()
					var v := t.cross(u)
					var w: Vector3 = u * cos(TAU * (j + q[1]) / 8.0) + v * sin(TAU * (j + q[1]) / 8.0)
					st.set_normal(w)
					st.add_vertex(p + w * r)
	var on := 0.0
	var gz: AABB = _p["goz"].mesh.get_aabb()
	on = gz.end.z + 0.016
	var ex := (gz.end.x - 0.012) # göz bebeğinin yanı
	for f: float in [-1.0, 1.0]:
		var h := []
		for i in 40:
			var a := TAU * i / 40.0
			h.append(Vector3(f * ex + cos(a) * 0.0235, 1.682 + sin(a) * 0.0225, on - absf(cos(a) * 0.5 + 0.5 * f * signf(f)) * 0.0 - maxf(0.0, f * cos(a)) * 0.005))
		boru.call(h, 0.0011, true)
		var k := f * (ex + 0.0235)
		boru.call([Vector3(k, 1.687, on - 0.005), Vector3(k + f * 0.008, 1.688, on - 0.010), Vector3(f * 0.078, 1.686, 0.045), Vector3(f * 0.082, 1.680, 0.004), Vector3(f * 0.080, 1.664, -0.012)], 0.0011, false)
	boru.call([Vector3(-ex + 0.0225, 1.686, on), Vector3(-0.005, 1.691, on + 0.003), Vector3(0.005, 1.691, on + 0.003), Vector3(ex - 0.0225, 1.686, on)], 0.0012, false)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var z := StandardMaterial3D.new()
	z.metallic = 1.0
	z.roughness = 0.35
	z.albedo_color = Color("8a7a58")
	m.material_override = z
	m.layers = katman
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var b := BoneAttachment3D.new()
	b.bone_name = "bas"
	iskelet.add_child(b)
	b.add_child(m)
	m.position = -iskelet.get_bone_global_rest(iskelet.find_bone("bas")).origin
	m.tree_exiting.connect(b.queue_free)
	_p["gozluk"] = m

func _process(dt: float) -> void:
	_kirp_t -= dt
	if _kirp_t < 0.0:
		_kirp_t = 0.22 if randf() < 0.12 else randf_range(2.2, 6.0)
		_kirp = 1.0
	_kirp = maxf(0.0, _kirp - dt * 5.5)
	var h := {"kirp": clampf(sin(_kirp * PI) * 1.25, 0.0, 1.0) + cat * 0.18, "cat": 0.18 + cat * 0.8, "kaldir": 0.0, "buz": buz, "ac": ac}
	for a: String in h:
		_simdi[a] = h[a] if a == "kirp" else lerpf(_simdi[a], h[a], 1.0 - exp(-9.0 * dt))
		for m: MeshInstance3D in _p.values():
			if m.mesh is ArrayMesh and (m.mesh as ArrayMesh).get_blend_shape_count() > 0:
				m.set("blend_shapes/" + a, minf(_simdi[a], 1.0))
