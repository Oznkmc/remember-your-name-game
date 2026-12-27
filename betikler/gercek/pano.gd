class_name Pano
extends Node3D
## Oyuncunun kendi panosu: küçük kare kâğıtlara kalemle yazar, asar, taşır, iple bağlar. Oyun doğru ya da yanlış demez.
## Kendi +z'si odaya bakar.

const EN := 1.34
const BOY := 0.80
const RENK := {"beyaz": "ddd6c4", "sari": "d8c06a", "mavi": "9db4bd", "kirmizi": "c98676"}
const UZAK := 1.12
const EN_COK := 60
const HARF_COK := 140
const KARE := Vector2(0.125, 0.125)

signal kapandi
var d: Daire
var yol := "user://daire_pano.json"
var acik := false
var notlar: Array = []            ## {id, metin, renk, x, y, aci}
var ipler: Array = []             ## [id, id]
var _el: GercekEl
var _kalem := Node3D.new()
var _el_k := 0.0
var yazilan := -1                 ## yazılmakta olan notun id'si
var _dugum := {}                  ## id: Node3D
var _ip_ag := {}                  ## "a-b": MeshInstance3D
var _son_id := 0
var _bak := Vector3(0, 0, UZAK)   ## kameranın pano üstündeki yeri
var _hedef := Vector3(0, 0, UZAK)
var _ustunde := -1
var _tut := -1
var _tut_fark := Vector2.ZERO
var _ip_bas := -1
var _taslak: MeshInstance3D
var _kat: CanvasLayer
var _ipucu: Label
var _geri_d: Button
var _atilan: Array = []
var _el_yt := SystemFont.new()
var _t := 0.0
var _ip_mz: StandardMaterial3D
var _pin_mz: StandardMaterial3D
var _acildi := 0.0
var defter := Defter.new()
var cepte := {"sigara": false, "defter": false} ## Deniz'in üstünde taşıdıkları
var _sira := ""                  ## defterden seçilip kalemle yazılmayı bekleyen
var _sira_t := 0.0

func _ready() -> void:
	_el_yt.font_names = PackedStringArray(["Ink Free", "Segoe Print", "Segoe Script"])
	_el_yt.font_weight = 700
	_ip_mz = d.madde("8d1f18", 0.9)
	_pin_mz = d.madde("b3261c", 0.25)
	if Oyun.test_modu:
		yol = "user://test_daire_pano.json"
	_oku()
	_arayuz()
	defter.yazi = _el_yt
	defter.secildi.connect(sec)
	defter.ogrenildi.connect(kaydet)
	_kat.add_child(defter)
	_el = GercekEl.new()
	_el.hemen("tut")
	add_child(_el)
	add_child(_kalem)
	d.boru(0.0035, 0.120, Vector3(0, 0.074, 0), d.madde("8a3526", 0.5), _kalem)
	d.boru(0.0002, 0.013, Vector3(0, 0.0065, 0), d.madde("c9a878", 0.8), _kalem, Vector3.ZERO, 0.0034)
	d.boru(0.0002, 0.004, Vector3(0, 0.0020, 0), d.madde("1c1c1e", 0.4), _kalem, Vector3.ZERO, 0.0011)
	d.boru(0.0037, 0.010, Vector3(0, 0.139, 0), d.madde("a5a49c", 0.3, 1.0), _kalem)
	_kalem.visible = false

# --- kayıt
func _oku() -> void:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(yol)) if FileAccess.file_exists(yol) else null
	if not v is Dictionary:
		v = {"notlar": [{"id": 0, "metin": "", "renk": "beyaz", "x": 0.02, "y": 0.04, "aci": 1.0}]}
	ipler = v.get("ipler", []).map(func(a: Array) -> Array: return [int(a[0]), int(a[1])])
	defter.bilinen = v.get("defter", []).filter(func(x: String) -> bool: return not defter.bul(x).is_empty())
	defter.notum = str(v.get("notum", ""))
	for x: String in cepte:
		cepte[x] = x != "sigara" and bool(v.get("cepte", {}).get(x, false)) # paket her açılışta masada durur: görülsün
	for n: Dictionary in v.get("notlar", []):
		n["id"] = int(n["id"])
		_son_id = maxi(_son_id, n["id"])
		notlar.append(n)
		_kur(n)
	_sirala()

func kaydet() -> void:
	var f := FileAccess.open(yol, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"notlar": notlar, "ipler": ipler, "defter": defter.bilinen, "notum": defter.notum, "cepte": cepte}, "\t"))

func bul(id: int) -> Dictionary:
	for n: Dictionary in notlar:
		if n["id"] == id:
			return n
	return {}

# --- kâğıtlar
static func _kagit_ag(b: Vector2, tohum: int) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var k := 10
	var r := absf(sin(tohum * 12.9))
	for j in k + 1:
		for i in k + 1:
			var u := float(i) / k
			var v := float(j) / k
			var kv := pow(v, 5.0) * (0.004 + 0.012 * lerpf(r, 1.0 - r, u)) # alt köşeler hafif kalkar
			s.set_uv(Vector2(u, v))
			s.add_vertex(Vector3((u - 0.5) * b.x, (0.5 - v) * b.y, 0.0012 + kv))
	for j in k:
		for i in k:
			var a := j * (k + 1) + i
			for x: int in [a, a + 1, a + k + 1, a + 1, a + k + 2, a + k + 1]:
				s.add_index(x)
	s.generate_normals()
	return s.commit()

func _kur(n: Dictionary) -> void:
	var g := Node3D.new()
	add_child(g)
	_dugum[n["id"]] = g
	var b := KARE
	var m := MeshInstance3D.new()
	m.name = "Kagit"
	m.mesh = _kagit_ag(b, n["id"])
	m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var z := StandardMaterial3D.new()
	z.albedo_color = Color(RENK.get(n.get("renk", "beyaz"), RENK["beyaz"]))
	z.roughness = 0.95
	z.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = z
	g.add_child(m)
	var l := Label3D.new()
	l.name = "Yazi"
	l.font = _el_yt
	l.modulate = Color("23262e")
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.line_spacing = -6
	l.render_priority = 1
	l.position = Vector3(0, b.y * 0.5 - 0.017, 0.0042)
	g.add_child(l)
	_yaz(n)
	var p := MeshInstance3D.new()
	p.name = "Igne"
	p.mesh = d._top(0.0075)
	p.material_override = _pin_mz
	p.position = Vector3(0, b.y * 0.5 - 0.011, 0.0085)
	p.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	g.add_child(p)
	_yerles(n)

## El yazısı kâğıda sığacak en büyük boyda.
func _yaz(n: Dictionary) -> void:
	var l: Label3D = _dugum[n["id"]].get_node_or_null("Yazi")
	if l == null:
		return
	var b := KARE
	var m: String = n["metin"]
	l.text = m + ("|" if yazilan == n["id"] and fmod(_t, 1.0) < 0.55 else "")
	var olc := 0.021
	var en := b.x - 0.014
	while olc > 0.0070:
		var fs := l.font.get_multiline_string_size(m + "|", HORIZONTAL_ALIGNMENT_LEFT, en / (olc / 48.0), 48, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
		if fs.y * (olc / 48.0) < b.y - 0.024:
			break
		olc -= 0.001
	l.font_size = 48
	l.pixel_size = olc / 48.0
	l.width = en / l.pixel_size
	l.position.x = -en * 0.5

func _yerles(n: Dictionary) -> void:
	var g: Node3D = _dugum[n["id"]]
	g.position = Vector3(n["x"], n["y"], 0.0105 + notlar.find(n) * 0.0009)
	g.rotation_degrees.z = n["aci"]

func _sirala() -> void:
	for n: Dictionary in notlar:
		_yerles(n)
	_ipleri_kur()

func igne(id: int) -> Vector3:
	var g: Node3D = _dugum[id]
	return g.transform * (g.get_node("Igne") as Node3D).position

func ekle(ek := {}) -> int:
	if notlar.size() >= EN_COK:
		Arayuz.bildir("Panoda yer kalmadı")
		return -1
	_son_id += 1
	var r := RandomNumberGenerator.new()
	r.randomize()
	var n := {"id": _son_id, "metin": "", "renk": "beyaz", "x": 0.0, "y": 0.0, "aci": r.randf_range(-3.5, 3.5)}
	n.merge(ek, true)
	# bakılan yerin yakınında, başka kâğıdın üstüne en az binen nokta
	var en_iyi := INF
	for i in 60:
		var x := clampf(_bak.x + r.randf_range(-0.55, 0.55), -EN * 0.5 + 0.11, EN * 0.5 - 0.11)
		var y := clampf(_bak.y + r.randf_range(-0.30, 0.30), -BOY * 0.5 + 0.10, BOY * 0.5 - 0.10)
		var c := 0.15 * Vector2(x - _bak.x, y - _bak.y).length()
		for o: Dictionary in notlar:
			c += maxf(0.0, 0.17 - Vector2(o["x"] - x, o["y"] - y).length())
		if c < en_iyi:
			en_iyi = c
			n["x"] = x
			n["y"] = y
	notlar.append(n)
	_kur(n)
	Ses.efekt("raptiye", -6.0, randf_range(0.93, 1.08))
	kaydet()
	return _son_id

func kaldir(id: int) -> void:
	var n := bul(id)
	if n.is_empty():
		return
	if yazilan == id:
		yazilan = -1
		_sira = ""
		defter.goster = false
	var bag := ipler.filter(func(a: Array) -> bool: return id in a)
	ipler = ipler.filter(func(a: Array) -> bool: return not id in a)
	notlar.erase(n)
	(_dugum[id] as Node3D).queue_free()
	_dugum.erase(id)
	_atilan.append([n, bag])
	Ses.efekt("kagit", -10.0, 1.2)
	_sirala()
	kaydet()
	_dugmeler()

## Son sökülen notu ipleriyle geri asar.
func geri_as() -> void:
	if _atilan.is_empty():
		return
	var a: Array = _atilan.pop_back()
	notlar.append(a[0])
	_kur(a[0])
	for b: Array in a[1]:
		if _dugum.has(b[0]) and _dugum.has(b[1]):
			ipler.append(b)
	_sirala()
	kaydet()
	Ses.efekt("raptiye", -6.0)
	_dugmeler()

# --- ipler
func bagla(a: int, b: int) -> void:
	if a == b or a < 0 or b < 0:
		return
	for i: Array in ipler:
		if a in i and b in i:
			return
	ipler.append([a, b])
	Ses.efekt("raptiye", -9.0, 1.25)
	_ipleri_kur()
	kaydet()

func _ip_mesh(a: Vector3, b: Vector3) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 12
	var k := 5
	var sark := 0.035 * a.distance_to(b)
	var y := (b - a).normalized()
	var yan := y.cross(Vector3.BACK).normalized() if absf(y.z) < 0.99 else Vector3.RIGHT
	for j in n + 1:
		var t := float(j) / n
		var p := a.lerp(b, t) - Vector3(0, sark * 4.0 * t * (1.0 - t), 0)
		for i in k:
			var o := TAU * i / k
			var e := yan * cos(o) + Vector3.BACK * sin(o)
			s.set_normal(e)
			s.add_vertex(p + e * 0.0013)
	for j in n:
		for i in k:
			var u := j * k + i
			var v := j * k + (i + 1) % k
			for x: int in [u, v, u + k, v, v + k, u + k]:
				s.add_index(x)
	return s.commit()

func _ipleri_kur() -> void:
	for k: String in _ip_ag:
		(_ip_ag[k] as Node).queue_free()
	_ip_ag.clear()
	for i: Array in ipler:
		if not _dugum.has(i[0]) or not _dugum.has(i[1]):
			continue
		var m := MeshInstance3D.new()
		m.mesh = _ip_mesh(igne(i[0]) + Vector3(0, 0, 0.004), igne(i[1]) + Vector3(0, 0, 0.004))
		m.material_override = _ip_mz.duplicate()
		(m.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
		m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(m)
		_ip_ag["%d-%d" % i] = m

func _ip_altinda(p: Vector2) -> int:
	for k in ipler.size():
		var a := igne(ipler[k][0])
		var b := igne(ipler[k][1])
		var son := Vector2(a.x, a.y)
		var sark := 0.035 * a.distance_to(b)
		for j in range(1, 9):
			var t := j / 8.0
			var q := a.lerp(b, t)
			var y := Vector2(q.x, q.y - sark * 4.0 * t * (1.0 - t))
			if Geometry2D.get_closest_point_to_segment(p, son, y).distance_to(p) < 0.009:
				return k
			son = y
	return -1

# --- pano başında
func _arayuz() -> void:
	_kat = CanvasLayer.new()
	_kat.visible = false
	add_child(_kat)
	var a := MarginContainer.new()
	a.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	a.grow_vertical = Control.GROW_DIRECTION_BEGIN
	a.add_theme_constant_override("margin_bottom", 26)
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kat.add_child(a)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.add_child(v)
	_ipucu = Label.new()
	_ipucu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ipucu.add_theme_font_size_override("font_size", 20)
	_ipucu.add_theme_color_override("font_color", Color("d8d0bf"))
	_ipucu.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_ipucu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_ipucu)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(h)
	for r: String in RENK:
		var b := Button.new()
		b.custom_minimum_size = Vector2(74, 54)
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = "Yeni kâğıt as"
		b.text = "+"
		b.add_theme_font_size_override("font_size", 26)
		for x: String in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(x, Color("2a2420"))
		for x: String in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(x, Arayuz.stil(Color(RENK[r]).lightened(0.18 if x == "hover" else 0.0).darkened(0.12 if x == "normal" else 0.0), Color.TRANSPARENT, 0, 8))
		b.pressed.connect(func() -> void: yeni(r))
		h.add_child(b)
	_geri_d = Arayuz.dugme("Söktüğünü geri as", 21)
	_geri_d.focus_mode = Control.FOCUS_NONE
	_geri_d.pressed.connect(geri_as)
	h.add_child(_geri_d)
	_geri_d.add_theme_stylebox_override("normal", Arayuz.stil(Color("17161a", 0.86), Color.TRANSPARENT, 0, 12))
	_dugmeler()

func _dugmeler() -> void:
	_geri_d.visible = not _atilan.is_empty()

func ac() -> void:
	acik = true
	_acildi = 0.0
	_bak = Vector3(0, 0, UZAK)
	_hedef = _bak
	_kat.visible = true
	_dugmeler()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func kapat() -> void:
	bitir()
	acik = false
	_tut = -1
	_ip_birak()
	_kat.visible = false
	_el.visible = false
	_kalem.visible = false
	_el_k = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	kaydet()
	kapandi.emit()

func yeni(renk := "beyaz") -> void:
	bitir()
	var id := ekle({"renk": renk})
	if id >= 0:
		yaz(id)

func yaz(id: int) -> void:
	var n := bul(id)
	if n.is_empty():
		return
	_sirayi_bitir()
	yazilan = id
	_t = 0.0
	defter.doldur(_butun_yazi())
	defter.goster = true
	_hedef = Vector3(n["x"] + 0.035, n["y"] - 0.015, 0.34) # sağda deftere yer kalır

func _butun_yazi() -> String:
	return "\n".join(notlar.map(func(n: Dictionary) -> String: return n["metin"]))

## Defterden seçilen satır nota eklenir; kalem harf harf yazar. Araya gereken virgülü ya da boşluğu kendisi koyar.
func sec(m: String, kalem := false) -> void:
	if yazilan < 0:
		return
	var once: String = bul(yazilan)["metin"] + _sira
	var son := once.strip_edges(false, true)
	var ara := ""
	if son != "" and not once.ends_with("\n"):
		var bagli := son.get_slice(" ", son.get_slice_count(" ") - 1) in ["ile", "sonra", "sor:"]
		if m == "?":
			ara = ""
			once = once.rstrip(" ")
		elif kalem or bagli or son[-1] in ",.?!:;":
			ara = " "
		else:
			ara = ", "
		if once.ends_with(" "):
			ara = ara.strip_edges(false, true) if not ara.begins_with(",") else " "
	if once.length() + ara.length() + m.length() > HARF_COK:
		Arayuz.bildir("Kâğıtta yer kalmadı")
		return
	_sira += ara + m
	Ses.efekt("kagit", -24.0, 1.6)

func _sirayi_bitir() -> void:
	if yazilan >= 0 and _sira != "":
		bul(yazilan)["metin"] += _sira
		_yaz(bul(yazilan))
	_sira = ""

func _sirayi_yaz(dt: float) -> void:
	if _sira == "":
		return
	_sira_t += dt
	while _sira_t > 0.026 and _sira != "":
		_sira_t -= 0.026
		bul(yazilan)["metin"] += _sira[0]
		if _sira[0] != " " and randi() % 3 == 0:
			Ses.efekt("kalem", -13.0, randf_range(0.9, 1.2))
		_sira = _sira.substr(1)
	_t = 0.0
	_yaz(bul(yazilan))
	if _sira == "":
		_sira_t = 0.0
		defter.doldur(_butun_yazi())

## Yazının bittiği yer: kalemin ucu buraya değer.
func _imlec(n: Dictionary) -> Vector3:
	var l: Label3D = _dugum[n["id"]].get_node("Yazi")
	var satir: PackedStringArray = (n["metin"] as String).split("\n")
	var y := 0
	var x := 0.0
	for i in satir.size():
		x = 0.0
		for soz: String in satir[i].split(" "):
			var w := l.font.get_string_size(soz + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size).x
			if x > 0.0 and x + w > l.width + l.font_size * 0.3:
				y += 1
				x = 0.0
			x += w
		if i < satir.size() - 1:
			y += 1
	var h := l.font.get_height(l.font_size) + l.line_spacing
	return (_dugum[n["id"]] as Node3D).transform * (l.position + Vector3(minf(x, l.width), -(y + 0.75) * h, 0) * l.pixel_size + Vector3(0, 0, 0.002))

func _kalemi_tut(dt: float) -> void:
	_el_k = move_toward(_el_k, 1.0 if yazilan >= 0 else 0.0, dt * 3.0)
	_el.visible = _el_k > 0.01
	_kalem.visible = _el.visible
	if yazilan < 0:
		_kalem.position += Vector3(0.25, -0.45, 0.10) * dt
	else:
		var u := _imlec(bul(yazilan)) + (Vector3(0.0015 * sin(_t * 47.0), 0.002 * sin(_t * 61.0), 0) if _t < 0.16 else Vector3(0.006, -0.004, 0.012))
		_kalem.position = (u + Vector3(0.10, -0.20, 0.06) * (1.0 - _el_k)).lerp(_kalem.position, exp(-22.0 * dt) if _el_k >= 1.0 else 0.0)
	# kalem sağa ve odaya doğru yatar; el onu ucundan üç santim yukarıda, alttan kavrar
	var ky := Vector3(0.50, -0.02, 0.86).normalized()
	_kalem.basis = Basis(Quaternion(Vector3.UP, ky))
	var z := Vector3(0.48, -0.84, 0.26).normalized()
	var y := Vector3(0.35, 0.05, 0.94)
	y = (y - z * y.dot(z)).normalized()
	_el.basis = Basis(y.cross(z), y, z)
	_el.position = _kalem.position + ky * 0.034 - _el.basis * _el.nokta("tut_yer")

func bitir() -> void:
	if yazilan < 0:
		return
	_sirayi_bitir()
	defter.goster = false
	defter.yeni.clear()
	var n := bul(yazilan)
	yazilan = -1
	_yaz(n)
	_hedef = Vector3(0, 0, UZAK)
	kaydet()

## Kameranın dünyadaki yeri.
func goz() -> Vector3:
	return global_transform * _bak

func _nokta(ekran: Vector2) -> Vector2:
	var k := get_viewport().get_camera_3d()
	var ter := global_transform.affine_inverse()
	var o := ter * k.project_ray_origin(ekran)
	var y := ter.basis * k.project_ray_normal(ekran)
	var p := o + y * ((0.014 - o.z) / minf(y.z, -0.001))
	return Vector2(p.x, p.y)

func _altinda(p: Vector2) -> int:
	for i in range(notlar.size() - 1, -1, -1):
		var n: Dictionary = notlar[i]
		var y := (p - Vector2(n["x"], n["y"])).rotated(-deg_to_rad(n["aci"]))
		var b := KARE * 0.5
		if absf(y.x) < b.x and absf(y.y) < b.y:
			return n["id"]
	return -1

func _igne_altinda(p: Vector2) -> int:
	for i in range(notlar.size() - 1, -1, -1):
		var g := igne(notlar[i]["id"])
		if Vector2(g.x, g.y).distance_to(p) < 0.016:
			return notlar[i]["id"]
	return -1

func _ip_birak() -> void:
	_ip_bas = -1
	if _taslak:
		_taslak.queue_free()
		_taslak = null

func _input(o: InputEvent) -> void:
	if not acik or Arayuz.mesgul() or not o is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if not o.pressed:
		return
	if yazilan >= 0:
		_sirayi_bitir()
		var n := bul(yazilan)
		var m: String = n["metin"]
		match o.keycode:
			KEY_ESCAPE, KEY_TAB: bitir()
			KEY_BACKSPACE:
				n["metin"] = m.left(m.rstrip(" ").rfind(" ") + 1) if o.ctrl_pressed else m.left(-1)
			KEY_ENTER, KEY_KP_ENTER: n["metin"] = m + "\n"
			_:
				if o.unicode >= 32 and o.unicode != 127 and m.length() < HARF_COK:
					n["metin"] = m + char(o.unicode)
					if randi() % 2 == 0:
						Ses.efekt("kalem", -13.0, randf_range(0.9, 1.2))
		if yazilan >= 0:
			_t = 0.0
			_yaz(n)
	elif o.keycode in [KEY_ESCAPE, KEY_E] and _acildi > 0.5 and not o.echo:
		kapat()
	elif o.keycode == KEY_DELETE and _ustunde >= 0:
		kaldir(_ustunde)

func _unhandled_input(o: InputEvent) -> void:
	if not acik or Arayuz.mesgul() or not o is InputEventMouse:
		return
	var p := _nokta(o.position)
	if o is InputEventMouseMotion:
		_ustunde = _altinda(p)
		if _tut >= 0:
			var n := bul(_tut)
			n["x"] = clampf(p.x + _tut_fark.x, -EN * 0.5 + 0.05, EN * 0.5 - 0.05)
			n["y"] = clampf(p.y + _tut_fark.y, -BOY * 0.5 + 0.05, BOY * 0.5 - 0.05)
			_yerles(n)
			_ipleri_kur()
		elif _ip_bas >= 0:
			if _taslak == null:
				_taslak = MeshInstance3D.new()
				_taslak.material_override = _ip_mz
				add_child(_taslak)
			_taslak.mesh = _ip_mesh(igne(_ip_bas), Vector3(p.x, p.y, 0.05))
		return
	if not o is InputEventMouseButton:
		return
	get_viewport().set_input_as_handled()
	match o.button_index:
		MOUSE_BUTTON_LEFT:
			if o.pressed:
				var ig := _igne_altinda(p)
				var id := _altinda(p)
				if yazilan >= 0 and id != yazilan:
					bitir()
					return
				if o.double_click and id >= 0:
					_tut = -1
					yaz(id)
				elif ig >= 0 and yazilan < 0:
					_ip_bas = ig
				elif id >= 0 and yazilan < 0:
					var n := bul(id)
					notlar.erase(n) # tutulan en üste çıkar
					notlar.append(n)
					_sirala()
					_tut = id
					_tut_fark = Vector2(n["x"], n["y"]) - p
					Ses.efekt("kagit", -20.0, 1.5)
			else:
				if _tut >= 0:
					Ses.efekt("raptiye", -10.0, randf_range(0.95, 1.1))
					_tut = -1
					kaydet()
				if _ip_bas >= 0:
					var id := _igne_altinda(p)
					bagla(_ip_bas, id if id >= 0 else _altinda(p))
					_ip_birak()
		MOUSE_BUTTON_RIGHT:
			if o.pressed and yazilan < 0 and _tut < 0:
				var ip := _ip_altinda(p)
				var id := _altinda(p)
				if ip >= 0 and _igne_altinda(p) < 0:
					ipler.remove_at(ip)
					_ipleri_kur()
					kaydet()
					Ses.efekt("raptiye", -12.0, 1.5)
				elif id >= 0:
					kaldir(id)
					_ustunde = -1
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			if o.pressed and yazilan < 0:
				var yn := 1.0 if o.button_index == MOUSE_BUTTON_WHEEL_UP else -1.0
				if o.shift_pressed and _altinda(p) >= 0:
					var n := bul(_altinda(p))
					n["aci"] = clampf(n["aci"] + yn * 2.0, -40.0, 40.0)
					_yerles(n)
					_ipleri_kur()
				else:
					var u := clampf(_hedef.z - yn * 0.14, 0.40, UZAK)
					var k := (u - 0.40) / (UZAK - 0.40)
					_hedef = Vector3(lerpf(clampf(p.x, -0.5, 0.5), 0.0, k), lerpf(clampf(p.y, -0.3, 0.3), 0.0, k), u)

func _process(dt: float) -> void:
	if not acik:
		return
	_acildi += dt
	_kalemi_tut(dt)
	_bak = _bak.lerp(_hedef, 1.0 - exp(-6.0 * dt))
	if yazilan >= 0:
		_sirayi_yaz(dt)
		var once := fmod(_t, 1.0) < 0.55
		_t += dt
		if once != (fmod(_t, 1.0) < 0.55):
			_yaz(bul(yazilan))
		_ipucu.text = "Yaz ya da defterden seç.    Enter: alt satır    Esc: bitir"
	elif _ip_bas >= 0:
		_ipucu.text = "İpi bağlayacağın kâğıda bırak."
	elif _ustunde >= 0:
		_ipucu.text = "Sürükle: taşı    İğneden sürükle: ip çek    Sağ tık: sök    " + "Çift tık: yaz    " + "Shift + teker: çevir"
	else:
		_ipucu.text = "Renkli kâğıtlardan birini seçip yaz.    Teker: yaklaş    Esc: çekil"
