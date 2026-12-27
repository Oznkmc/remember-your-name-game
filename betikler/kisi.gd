class_name Kisi
extends KarakterModeli
## Yan karakter: veri/kisiler.json içindeki tanımdan kurulur. Başı ödünç bir eşyadır.

static var _tanimlar: Dictionary = {}
var kisi_id := ""
var tanim: Dictionary = {}

static func yarat(id: String) -> Kisi:
	var k := Kisi.new()
	k.kisi_id = id
	k.kayitli_secimi_kullan = false
	k.name = id.to_pascal_case()
	return k

func _ready() -> void:
	super()
	if _tanimlar.is_empty():
		_tanimlar = JSON.parse_string(FileAccess.get_file_as_string("res://veri/kisiler.json"))
	tanim = _tanimlar[kisi_id]
	var gizle: Array = tanim.get("gizle", [])
	for p: String in _kiyafet_parcalari(tanim["kiyafet"]):
		if p.get_slice("__", 1) not in gizle:
			_parca_ekle(p)
	for p: String in tanim.get("ek", []):
		_parca_ekle(p)
	_parca_ekle("eller")
	for on: String in ["kafa_boyun__", "kafa_%s__" % tanim["kafa"]]:
		if on == "kafa_boyun__" and tanim["kafa"] == "maske":
			continue
		for d in ResourceLoader.list_directory(PARCALAR):
			if d.begins_with(on):
				_parca_ekle(d.get_basename())
	_boya()
	var o: Array = tanim.get("olcek", [1.0, 1.0])
	iskelet.scale = Vector3(o[1], o[0], o[1])
	var b: float = tanim.get("bas_olcek", 1.0)
	iskelet.set_bone_pose_scale(iskelet.find_bone("bas"), Vector3(b * o[0] / o[1], b, b * o[0] / o[1]))
	_durus = _beden_dili(tanim["kiyafet"]).duplicate()
	_durus.merge(tanim.get("durus", {}), true)
	if tanim.has("atki"):
		_atki(Color(tanim["atki"]))
	if tanim.has("bas_esya"):
		_bas_kur(tanim["bas_esya"])
	if tanim.has("yuz_resmi"):
		_yuz_ciz(tanim["yuz_resmi"])
	if ugras == "":
		ugras = tanim.get("ugras", "")
	okudugu()
	for yan: String in tanim.get("elinde", {}):
		eline_ver(yan, _el_esyasi(tanim["elinde"][yan]))

## Üretilmiş modeli olmayan başlar: boynun üstüne eşyadan kurulur. Ön yüz +z.
func _bas_kur(ad: String) -> void:
	var b := BoneAttachment3D.new()
	b.bone_name = "bas"
	iskelet.add_child(b)
	var ekle := func(m: Mesh, renk: String, yer: Vector3, don := Vector3.ZERO, parlak := 0.0) -> MeshInstance3D:
		var i := MeshInstance3D.new()
		i.mesh = m
		var mz: ShaderMaterial = _malzeme("bas" + renk + str(parlak))
		mz.set_shader_parameter("renk", Color(renk))
		mz.set_shader_parameter("parlak", parlak)
		i.material_override = mz
		i.position = yer
		i.rotation_degrees = don
		b.add_child(i)
		return i
	var sil := func(r: float, r2: float, h: float, n := 18) -> CylinderMesh:
		var c := CylinderMesh.new()
		c.bottom_radius = r
		c.top_radius = r2
		c.height = h
		c.radial_segments = n
		c.rings = 1
		return c
	var kut := func(x: float, y: float, z: float) -> BoxMesh:
		var c := BoxMesh.new()
		c.size = Vector3(x, y, z)
		return c
	var kur := func(r: float, ez := 1.0) -> SphereMesh:
		var c := SphereMesh.new()
		c.radius = r
		c.height = r * 2.0 * ez
		c.radial_segments = 16
		c.rings = 8
		return c
	match ad:
		"yazarkasa":
			ekle.call(kut.call(0.27, 0.10, 0.22), "7a3b2e", Vector3(0, 0.05, 0), Vector3.ZERO, 0.5)
			ekle.call(kut.call(0.21, 0.035, 0.03), "c9a860", Vector3(0, 0.045, 0.108), Vector3.ZERO, 0.9)
			ekle.call(kut.call(0.25, 0.11, 0.16), "8c4636", Vector3(0, 0.15, -0.025), Vector3(-24, 0, 0), 0.5)
			for y in 3:
				for x in 5:
					ekle.call(sil.call(0.013, 0.013, 0.018, 8), "e4dcc4", Vector3(-0.08 + x * 0.04, 0.125 + y * 0.032, 0.072 - y * 0.016), Vector3(62, 0, 0), 0.4)
			ekle.call(kut.call(0.24, 0.085, 0.06), "c9a860", Vector3(0, 0.255, -0.06), Vector3.ZERO, 0.9)
			ekle.call(kut.call(0.18, 0.05, 0.065), "efe6cc", Vector3(0, 0.255, -0.057))
			for x: float in [-0.05, 0.05]:
				ekle.call(kut.call(0.026, 0.034, 0.07), "2a2422", Vector3(x, 0.255, -0.055))
			ekle.call(sil.call(0.008, 0.008, 0.14, 8), "c9a860", Vector3(0.155, 0.20, 0.0), Vector3(28, 0, 0), 0.9)
			ekle.call(kur.call(0.02), "2a2422", Vector3(0.155, 0.265, 0.035))
		"semsiye":
			ekle.call(sil.call(0.011, 0.011, 0.40, 8), "8a6a44", Vector3(0, 0.18, 0), Vector3.ZERO, 0.3)
			ekle.call(sil.call(0.33, 0.20, 0.10, 8), "2c3a50", Vector3(0, 0.285, 0), Vector3.ZERO, 0.3)
			ekle.call(sil.call(0.20, 0.015, 0.075, 8), "33435c", Vector3(0, 0.372, 0), Vector3.ZERO, 0.3)
			for i in 8:
				var a := TAU * (i + 0.5) / 8.0
				ekle.call(kur.call(0.012), "c9a860", Vector3(sin(a) * 0.325, 0.235, cos(a) * 0.325), Vector3.ZERO, 0.9)
			ekle.call(sil.call(0.008, 0.002, 0.07, 6), "c9a860", Vector3(0, 0.45, 0), Vector3.ZERO, 0.9)
			ekle.call(kur.call(0.062, 1.2), "c9ae8e", Vector3(0, 0.10, 0.0))
			for x: float in [-0.024, 0.024]:
				ekle.call(sil.call(0.019, 0.019, 0.01, 12), "20242c", Vector3(x, 0.115, 0.058), Vector3(90, 0, 0), 0.8)
			ekle.call(kut.call(0.075, 0.02, 0.022), "8d8d8a", Vector3(0, 0.072, 0.058))
		"saksi":
			ekle.call(sil.call(0.088, 0.128, 0.19), "a5553a", Vector3(0, 0.105, 0))
			ekle.call(sil.call(0.140, 0.144, 0.045), "b5644a", Vector3(0, 0.205, 0))
			ekle.call(sil.call(0.122, 0.122, 0.01), "33261d", Vector3(0, 0.226, 0))
			for x: float in [-0.042, 0.042]:
				ekle.call(kur.call(0.013), "2a1a14", Vector3(x, 0.125, 0.106))
			ekle.call(kut.call(0.06, 0.010, 0.02), "2a1a14", Vector3(0, 0.075, 0.098), Vector3(0, 0, 5))
			var r := RandomNumberGenerator.new()
			r.seed = 5
			for i in 15:
				var a := i * 2.4
				var h := r.randf_range(0.10, 0.34)
				var y := Vector3(cos(a) * 0.09, 0.23 + h * 0.5, sin(a) * 0.09)
				ekle.call(sil.call(0.005, 0.004, h, 5), "4c6a3a", y, Vector3(sin(a) * 26.0, 0, -cos(a) * 26.0))
				var u: MeshInstance3D = ekle.call(kur.call(0.062, 0.32), "5d8447" if i % 3 else "78a058", y + Vector3(cos(a) * 0.05, h * 0.5, sin(a) * 0.05), Vector3(r.randf_range(-40, 40), rad_to_deg(-a), 24))
				u.scale.z = 0.55
			for p: Vector3 in [Vector3(0.09, 0.36, 0.08), Vector3(-0.10, 0.30, 0.09), Vector3(0.0, 0.44, 0.06)]:
				ekle.call(kur.call(0.026), "c43a26", p, Vector3.ZERO, 0.8)
		"gramofon":
			ekle.call(kut.call(0.19, 0.09, 0.19), "5a3424", Vector3(0, 0.045, 0), Vector3.ZERO, 0.4)
			ekle.call(sil.call(0.085, 0.085, 0.012, 24), "17171b", Vector3(0, 0.097, 0), Vector3.ZERO, 0.9)
			ekle.call(sil.call(0.03, 0.03, 0.014, 14), "a3452c", Vector3(0, 0.098, 0))
			for i in 5:
				var g: Array = [0.018, 0.032, 0.055, 0.092, 0.140, 0.205]
				ekle.call(sil.call(g[i], g[i + 1], 0.056, 14), "b58a3c" if i % 2 else "c79a48", Vector3(0, 0.155 + i * 0.030, -0.085 + i * 0.042), Vector3(54, 0, 0), 0.9)
			ekle.call(sil.call(0.150, 0.150, 0.004, 14), "2a1a12", Vector3(0, 0.292, 0.103), Vector3(54, 0, 0))
		"yastik":
			var y1: MeshInstance3D = ekle.call(kur.call(0.17, 0.90), "d9d3c4", Vector3(0, 0.14, 0))
			y1.scale = Vector3(1.12, 1.0, 0.58)
			for x: float in [-1.0, 1.0]:
				for y: float in [-1.0, 1.0]:
					ekle.call(sil.call(0.035, 0.004, 0.075, 8), "cfc8b6", Vector3(x * 0.155, 0.14 + y * 0.125, 0), Vector3(0, 0, -x * (48.0 if y > 0 else 132.0)))
			for x: float in [-0.055, 0.055]:
				ekle.call(kut.call(0.055, 0.007, 0.012), "3a3436", Vector3(x, 0.155, 0.093), Vector3(0, 0, x * 130.0))
			ekle.call(kur.call(0.013), "3a3436", Vector3(0.01, 0.095, 0.09))
			for i in 5:
				ekle.call(kut.call(0.008, 0.26, 0.004), "8fa3b8", Vector3(-0.12 + i * 0.06, 0.14, -0.096 + 0.012 * absf(i - 2)))
		"kitap":
			for x: float in [-1.0, 1.0]:
				ekle.call(kut.call(0.155, 0.235, 0.012), "6a2f2a", Vector3(x * 0.076, 0.118, -0.028 + 0.0), Vector3(0, -x * 22.0, 0), 0.2)
				ekle.call(kut.call(0.118, 0.22, 0.030), "e6dcc2", Vector3(x * 0.071, 0.118, -0.006), Vector3(0, -x * 22.0, 0))
				for i in 6:
					ekle.call(kut.call(0.10 - 0.02 * (i % 3), 0.006, 0.004), "4a4240", Vector3(x * 0.071 , 0.198 - i * 0.030, 0.011), Vector3(0, -x * 22.0, 0))
				ekle.call(sil.call(0.030, 0.030, 0.008, 16), "2a2a30", Vector3(x * 0.055, 0.138, 0.030), Vector3(90, 0, 0), 0.9)
				ekle.call(sil.call(0.024, 0.024, 0.010, 16), "b9c8c8", Vector3(x * 0.055, 0.138, 0.031), Vector3(90, 0, 0), 0.9)
			ekle.call(kut.call(0.014, 0.10, 0.008), "b5402e", Vector3(0.0, -0.01, 0.012))
		"valiz":
			ekle.call(kut.call(0.30, 0.215, 0.135), "7a5636", Vector3(0, 0.125, 0), Vector3.ZERO, 0.3)
			for x: float in [-0.085, 0.085]:
				ekle.call(kut.call(0.028, 0.222, 0.142), "4a3020", Vector3(x, 0.125, 0), Vector3.ZERO, 0.4)
				ekle.call(kut.call(0.036, 0.030, 0.012), "c9a860", Vector3(x, 0.165, 0.074), Vector3.ZERO, 0.9)
			ekle.call(kut.call(0.31, 0.008, 0.143), "3a2618", Vector3(0, 0.165, 0))
			for p: Array in [[Vector3(-0.115, 0.08, 0.069), "3f6a7a"], [Vector3(0.01, 0.075, 0.069), "b5402e"], [Vector3(0.12, 0.10, 0.069), "cfc5aa"]]:
				ekle.call(kut.call(0.042, 0.034, 0.004), p[1], p[0], Vector3(0, 0, p[0].x * 90.0))
			ekle.call(kut.call(0.10, 0.016, 0.02), "2a1c14", Vector3(0, 0.262, 0))
			for x: float in [-0.045, 0.045]:
				ekle.call(kut.call(0.014, 0.03, 0.02), "2a1c14", Vector3(x, 0.245, 0))
		"soba":
			ekle.call(sil.call(0.115, 0.115, 0.23), "34363c", Vector3(0, 0.125, 0), Vector3.ZERO, 0.4)
			for y: float in [0.02, 0.235]:
				ekle.call(sil.call(0.128, 0.128, 0.022), "26272c", Vector3(0, y, 0), Vector3.ZERO, 0.4)
			ekle.call(sil.call(0.034, 0.034, 0.30, 12), "2a2b30", Vector3(0.03, 0.39, -0.03))
			ekle.call(sil.call(0.060, 0.012, 0.05, 12), "2a2b30", Vector3(0.03, 0.56, -0.03))
			ekle.call(kut.call(0.115, 0.075, 0.02), "1c1c20", Vector3(0, 0.085, 0.108))
			for i in 4:
				ekle.call(kut.call(0.016, 0.055, 0.014), "ff8a3a", Vector3(-0.036 + i * 0.024, 0.085, 0.116)).material_override = _kor()
			for x: float in [-0.042, 0.042]:
				ekle.call(sil.call(0.017, 0.017, 0.014, 12), "ff8a3a", Vector3(x, 0.175, 0.108), Vector3(90, 0, 0)).material_override = _kor()

func _kor() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("ff8a3a") * 1.4
	return m

func _el_esyasi(ad: String) -> Node3D:
	var n := Node3D.new()
	var ekle := func(m: Mesh, renk: String, yer: Vector3, parlak := 0.0) -> void:
		var i := MeshInstance3D.new()
		i.mesh = m
		var mz: ShaderMaterial = _malzeme("esya" + renk)
		mz.set_shader_parameter("renk", Color(renk))
		mz.set_shader_parameter("parlak", parlak)
		i.material_override = mz
		i.position = yer
		n.add_child(i)
	var sil := func(r: float, r2: float, h: float) -> CylinderMesh:
		var c := CylinderMesh.new()
		c.bottom_radius = r
		c.top_radius = r2
		c.height = h
		c.radial_segments = 14
		return c
	var kut := func(b: Vector3) -> BoxMesh:
		var c := BoxMesh.new()
		c.size = b
		return c
	match ad:
		"kasik":
			ekle.call(sil.call(0.005, 0.007, 0.17), "b9b19a", Vector3(0, 0.02, 0.03), 0.8)
			ekle.call(sil.call(0.021, 0.021, 0.008), "c4bca4", Vector3(0, 0.11, 0.03), 0.8)
		"kepce":
			ekle.call(sil.call(0.008, 0.010, 0.46), "8d8570", Vector3(0, -0.14, 0), 0.8)
			ekle.call(sil.call(0.025, 0.045, 0.045), "8d8570", Vector3(0.02, -0.37, 0), 0.8)
		"muhur":
			ekle.call(sil.call(0.030, 0.022, 0.03), "6a3428", Vector3(0, -0.075, 0))
			ekle.call(sil.call(0.012, 0.016, 0.10), "8a5a3a", Vector3(0, -0.02, 0), 0.4)
			ekle.call(sil.call(0.031, 0.031, 0.008), "a8322a", Vector3(0, -0.092, 0))
		"kagit":
			ekle.call(kut.call(Vector3(0.10, 0.003, 0.15)), "d9cfb4", Vector3(0.02, 0.0, 0.01))
		"fincan":
			ekle.call(sil.call(0.026, 0.036, 0.062), "ddd6c4", Vector3(0.0, 0.0, 0.0), 0.6)
			ekle.call(sil.call(0.031, 0.031, 0.004), "6a3a1c", Vector3(0, 0.028, 0), 0.8)
		"bilet":
			ekle.call(kut.call(Vector3(0.05, 0.075, 0.003)), "d9cfb4", Vector3(0, 0.035, 0))
	return n

func _boya() -> void:
	var r: Dictionary = tanim["renk"]
	for ad: String in _yuzeyler:
		var m: MeshInstance3D = _yuzeyler[ad]
		var rol: String = m.mesh.get_meta("rol")
		var c := Color(r.get(ad.get_slice("__", 0).trim_prefix("kafa_") + "." + rol, r.get(rol, VARSAYILAN.get(rol, "777777"))))
		if rol == "cam":
			var s := StandardMaterial3D.new()
			s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			s.albedo_color = Color(c, 0.28)
			s.roughness = 0.1
			m.material_override = s
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif rol in ["alev", "ampul"]:
			var s := StandardMaterial3D.new()
			s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			s.albedo_color = c * (1.7 if rol == "alev" else 1.15)
			m.material_override = s
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_malzemeler[ad] = s
		else:
			var anahtar := rol + c.to_html()
			var mz := _malzeme(anahtar)
			m.material_override = mz
			mz.set_shader_parameter("renk", c)
			mz.set_shader_parameter("ten", 1.0 if rol == "deri" else 0.0)
			mz.set_shader_parameter("parlak", {"metal": 0.9, "porselen": 0.8, "emaye": 0.7, "saat": 0.5, "boru": 0.8, "kazan": 0.4, "ayakkabi": 0.3}.get(rol, 0.0))
	_kontur_ayarla(tanim.get("kontur", 2.6))

const VARSAYILAN := {"deri": "b58d74", "taban": "161418", "ayakkabi": "2a2422", "kemer": "4a382c", "metal": "a08650", "pantolon": "3a3b42", "ic": "a5a096", "aksan": "8d3a2e",
	"kese": "a98a62", "iplik": "b5402e", "kus": "d8b23c", "ortu": "4a4654", "saat": "6c6a66", "kadran": "d8cdb2", "ibre": "1a181b", "dolap": "5c6a5e", "kagit": "cfc6ae",
	"mum": "d9cba4", "alev": "ffb14a", "kazan": "3a3b40", "corba": "b8682c", "porselen": "ddd8cd", "yazma": "6d7f86", "boru": "a37b3a", "ampul": "ffe3a6", "emaye": "7d9290",
	"kelepce": "8e8f94", "lastik": "2d2e33", "cam": "a9c3c4", "sac": "2c272b", "sehir": "e0b45e", "beyin": "b98a8a", "dis": "55565e", "dis2": "45464d", "ciger": "a0555a"}

func _atki(renk: Color) -> void:
	var b := BoneAttachment3D.new()
	b.bone_name = "boyun"
	iskelet.add_child(b)
	var mz := _malzeme("atki")
	mz.set_shader_parameter("renk", renk)
	for i in 2:
		var t := TorusMesh.new()
		t.inner_radius = 0.052
		t.outer_radius = 0.122 - i * 0.012
		var n := MeshInstance3D.new()
		n.mesh = t
		n.material_override = mz
		n.position = Vector3(0, 0.0 + i * 0.05, 0.012)
		n.rotation_degrees = Vector3(10 - i * 6, 0, 6 - i * 10)
		b.add_child(n)
	for i in 2:
		var k := MeshInstance3D.new()
		var c := BoxMesh.new()
		c.size = Vector3(0.085, 0.34 - i * 0.08, 0.03)
		k.mesh = c
		k.material_override = mz
		k.position = Vector3(0.05 - i * 0.045, -0.17 + i * 0.03, 0.135 + i * 0.012)
		k.rotation_degrees = Vector3(-7, 0, 6 - i * 13)
		b.add_child(k)

## Gazete ya da kitap elde değil, ellerin arasında durur; duruş sabit olduğu için yerinden oynamaz.
func okudugu() -> void:
	if ugras not in ["gazete", "kitap"]:
		return
	var g := ugras == "gazete"
	var n := Node3D.new()
	n.name = "Okudugu"
	n.position = Vector3(0, 0.955, 0.40)
	n.rotation_degrees.x = -22
	iskelet.add_child(n)
	for s: float in [-1.0, 1.0]:
		var i := MeshInstance3D.new()
		var q := BoxMesh.new()
		q.size = Vector3(0.24, 0.34, 0.006) if g else Vector3(0.115, 0.17, 0.020)
		i.mesh = q
		var mz := _malzeme("okudugu")
		mz.set_shader_parameter("renk", Color("cfc8b4") if g else Color("5a3a4a"))
		i.material_override = mz
		i.position = Vector3(s * q.size.x * 0.49, 0, -0.02)
		i.rotation_degrees.y = -s * (11.0 if g else 16.0)
		n.add_child(i)
		if g: # dışarı bakan yüzdeki sütunlar
			for k in 7:
				var c := MeshInstance3D.new()
				var b := BoxMesh.new()
				b.size = Vector3(0.19 if k == 0 else 0.085, 0.026 if k == 0 else 0.030, 0.002)
				c.mesh = b
				var m2 := _malzeme("yazi_izi")
				m2.set_shader_parameter("renk", Color("6f6a5e"))
				m2.next_pass = null
				c.material_override = m2
				c.position = Vector3(0 if k == 0 else (-0.05 if k % 2 else 0.05), 0.135 - (0 if k == 0 else ((k + 1) / 2) * 0.055), 0.004)
				i.add_child(c)

## Kese kâğıdının üstüne çocuk resmi gibi bir yüz.
func _yuz_ciz(yol: String) -> void:
	var b := BoneAttachment3D.new()
	b.bone_name = "bas"
	iskelet.add_child(b)
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.150, 0.150)
	q.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(yol)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.35
	m.roughness = 1.0
	q.material_override = m
	q.position = Vector3(0, 1.678 - 1.575, 0.012 + 0.0755 + 0.004)
	q.name = "Yuz"
	if tanim["kafa"] == "porselen":
		qm.size = Vector2(0.115, 0.125)
		q.position += Vector3(0, -0.012, 0.031)
	b.add_child(q)

func bas_konumu() -> Vector3:
	return iskelet.global_transform * iskelet.get_bone_global_pose(iskelet.find_bone("bas")) * Vector3(0, 0.1, 0)

## Ruh hâli bedende: başın duruşu ve omuzların titremesi.
var _ruh_tw: Tween
func ruhlan(r: String) -> void:
	var h: Vector3 = {"urkek": Vector3(9, 14, -5), "kizgin": Vector3(-7, 0, 0), "kirgin": Vector3(16, -20, 3), "yumusak": Vector3(4, 0, 9)}.get(r, Vector3.ZERO)
	if _ruh_tw:
		_ruh_tw.kill()
	_ruh_tw = create_tween().set_trans(Tween.TRANS_SINE)
	_ruh_tw.tween_property(self, "bas_ek", h, 0.35 if r == "kizgin" else 0.9)
