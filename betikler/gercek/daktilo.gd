class_name Daktilo
extends Node3D
## Gerçekten yazan daktilo. Klavyeden basılan harf kâğıda düşer, şaryo kayar, zil çalar, sayfa çıkar.
## Kendi +z'si masada oturana bakar.

const SUTUN := 34
const SATIR := 24
const ADIM := 0.0052       # harf aralığı (m)
const ARA := 0.0090        # satır aralığı
const EN := 0.205
const UST := 0.028
const SOL := 0.0141
const BOY := UST + SATIR * ARA + 0.020
const PX_M := 5000.0       # kâğıt dokusu: metrede nokta
const TUSLAR := ["1234567890-", "fgğıodrnhpq", "uieaütkmlyş", "jövcçzsbx.,"]
const VURUS := Vector3(0, 0.168, -0.0955)   # harfin kâğıda değdiği yer

signal sayfa_cikti(satirlar: Array, silik: Array)
signal kalkildi
signal degisti
var d: Daire
var acik := false
var satirlar: Array = [""]
var bas := 0                       ## raporun hazır gelen başlık satırları, silinmez
var silik: Array = []              ## silinen harflerin izi: "satır,sütun,harf"
var _saryo := Node3D.new()
var _kagit := MeshInstance3D.new()
var _gor: SubViewport
var _ciz: Sayfa
var _tus_mm: Array[MultiMesh] = []
var _tus_yer: Array[Vector3] = []
var _basik := {}                   ## tuş no: kalan süre
var _cubuk := Node3D.new()
var _cubuk_t := 0.0
var _kol := Node3D.new()
var _eller: Array[GercekEl] = []
var _el_hedef: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _el_t := [0.0, 0.0]
var _gelis := 0.0
var _mesgul := false

## Kâğıdın üstündeki yazıyı çizen yüz.
class Sayfa extends Control:
	var satirlar: Array = [""]
	var silik: Array = []
	var yt := SystemFont.new()
	func _init() -> void:
		yt.font_names = PackedStringArray(["Courier New", "Consolas", "monospace"])
		yt.font_weight = 700
		size = Vector2(EN, BOY) * PX_M
	func _harf(r: int, c: int, h: String, renk: Color) -> void:
		var o := absi(hash("%d:%d:%s" % [r, c, h]))
		var p := Vector2(SOL + c * ADIM, UST + r * ARA) * PX_M + Vector2((o % 7) - 3, (o / 7 % 9) - 4) * 0.28
		if h in "eE":
			p.y += 4.0          # bu makinede e düşük basar, r yukarı kaçar, a'nın karnı dolmuştur
		elif h in "rR":
			p.y -= 3.5
		elif h in "aA":
			draw_circle(p + Vector2(ADIM * PX_M * 0.46, -5.0), 3.2, renk)
		renk.a *= 0.74 + 0.26 * float(o / 63 % 10) / 9.0
		var b := int(ADIM * PX_M / 0.6)
		draw_char(yt, p, h, b, renk)
		draw_char(yt, p + Vector2(0.9, 0.3), h, b, Color(renk, renk.a * 0.7))
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("d9d0ba"))
		var r := RandomNumberGenerator.new()
		r.seed = 5
		for i in 260:
			var p := Vector2(r.randf() * size.x, r.randf() * size.y)
			draw_line(p, p + Vector2(r.randf_range(-9, 9), r.randf_range(-9, 9)), Color(0.42, 0.36, 0.26, r.randf_range(0.03, 0.10)), 1.0)
		for s: String in silik:
			var a := s.split(",", true, 2)
			var p := Vector2(SOL + (int(a[1]) + 0.5) * ADIM, UST + int(a[0]) * ARA - 0.0022) * PX_M
			draw_set_transform(p, 0, Vector2(1.0, 1.25))
			draw_circle(Vector2.ZERO, ADIM * PX_M * 0.55, Color("e6dfcd", 0.8))
			draw_set_transform(Vector2.ZERO)
			_harf(int(a[0]), int(a[1]), a[2], Color(0.1, 0.09, 0.1, 0.16))
		for i in satirlar.size():
			var m: String = satirlar[i]
			for c in m.length():
				if m[c] != " ":
					_harf(i, c, m[c], Color(0.09, 0.085, 0.11, 0.92))

static func _gorus(s: Sayfa) -> SubViewport:
	var g := SubViewport.new()
	g.size = Vector2i(s.size)
	g.disable_3d = true
	g.render_target_update_mode = SubViewport.UPDATE_ONCE
	g.add_child(s)
	return g

func _ready() -> void:
	var k := d.madde("16181a", 0.26, 0.2)
	var cr := d.madde("9a9890", 0.28, 1.0)
	var ls := d.madde("0f0f10", 0.55)
	d.blok(Vector3(0.34, 0.035, 0.34), Vector3(0, 0.024, 0), k, false, self)
	d.blok(Vector3(0.33, 0.085, 0.15), Vector3(0, 0.08, -0.08), k, false, self, Vector3(-9, 0, 0))
	d.blok(Vector3(0.26, 0.02, 0.12), Vector3(0, 0.125, -0.055), k, false, self, Vector3(14, 0, 0))
	for s: float in [-1.0, 1.0]:
		d.boru(0.036, 0.012, Vector3(s * 0.085, 0.142, -0.06), k, self)
		d.boru(0.008, 0.016, Vector3(s * 0.085, 0.144, -0.06), cr, self)
		d.hortum([Vector3(s * 0.055, 0.143, -0.078), Vector3(s * 0.008, 0.160, -0.0935)], 0.0022, ls, self) # şerit
		for z: float in [-0.13, 0.13]:
			d.boru(0.016, 0.01, Vector3(s * 0.14, 0.005, z), d.madde("0c0c0d", 0.9), self)
		d.blok(Vector3(0.003, 0.020, 0.003), Vector3(s * 0.007, 0.160, -0.0915), cr, false, self) # harf kılavuzu
	d.blok(Vector3(0.017, 0.003, 0.003), Vector3(0, 0.1515, -0.0915), cr, false, self)
	d.blok(Vector3(0.17, 0.008, 0.014), Vector3(0, 0.044, 0.168), k, false, self) # aralık çubuğu
	# şaryo: merdane, tutamaklar, satır kolu, kâğıt
	add_child(_saryo)
	d.boru(0.022, 0.38, Vector3(0, 0.165, -0.12), ls, _saryo, Vector3(0, 0, 90))
	d.blok(Vector3(0.36, 0.012, 0.030), Vector3(0, 0.143, -0.137), cr, false, _saryo)
	d.boru(0.0018, 0.30, Vector3(0, 0.232, -0.0935), cr, _saryo, Vector3(0, 0, 90))
	for s: float in [-1.0, 1.0]:
		d.boru(0.021, 0.018, Vector3(s * 0.205, 0.165, -0.12), k, _saryo, Vector3(0, 0, 90))
		d.boru(0.0055, 0.012, Vector3(s * 0.118, 0.232, -0.0935), ls, _saryo, Vector3(0, 0, 90))
		d.hortum([Vector3(s * 0.15, 0.232, -0.0935), Vector3(s * 0.17, 0.180, -0.12)], 0.0016, cr, _saryo)
	_kol.position = Vector3(-0.19, 0.172, -0.105)
	_saryo.add_child(_kol)
	d.hortum([Vector3.ZERO, Vector3(-0.030, 0.018, 0.045), Vector3(-0.034, 0.014, 0.075)], 0.0036, cr, _kol)
	_ciz = Sayfa.new()
	_ciz.satirlar = satirlar
	_ciz.silik = silik
	_gor = _gorus(_ciz)
	add_child(_gor)
	var km := StandardMaterial3D.new()
	km.albedo_texture = _gor.get_texture()
	km.albedo_color = Color(0.92, 0.91, 0.88)
	km.roughness = 0.95
	km.cull_mode = BaseMaterial3D.CULL_DISABLED
	km.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	_kagit.material_override = km
	_kagit.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_kagit.position = Vector3(0, VURUS.y, VURUS.z)
	_saryo.add_child(_kagit)
	# harf çubuğu: tuşla birlikte sepetten kalkıp vurur
	_cubuk.position = Vector3(0, 0.128, -0.030)
	add_child(_cubuk)
	d.blok(Vector3(0.0022, 0.0022, 0.066), Vector3(0, 0, -0.033), cr, false, _cubuk)
	d.blok(Vector3(0.006, 0.008, 0.005), Vector3(0, 0.002, -0.068), cr, false, _cubuk)
	_cubuk.visible = false
	# tuşlar: kapak, halka, sap
	for p: Array in [[0.0095, 0.004, "d3c9ae", 0.35, 0.0, Vector3.ZERO], [0.0112, 0.003, "9a9890", 0.28, 1.0, Vector3(0, -0.002, 0)], [0.0020, 0.030, "9a9890", 0.28, 1.0, Vector3(0, -0.015, -0.004)]]:
		var c := CylinderMesh.new()
		c.top_radius = p[0]
		c.bottom_radius = p[0]
		c.height = p[1]
		c.radial_segments = 18
		c.rings = 1
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = c
		mm.instance_count = 44
		mm.set_meta("ek", p[5])
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = d.madde(p[2], p[3], p[4])
		n.gi_mode = GeometryInstance3D.GI_MODE_STATIC
		add_child(n)
		_tus_mm.append(mm)
	var yt := SystemFont.new()
	yt.font_names = PackedStringArray(["Courier New", "Consolas"])
	yt.font_weight = 700
	for s in 4:
		for i in 11:
			_tus_yer.append(Vector3(-0.135 + i * 0.026 + (s % 2) * 0.012, 0.050 + (3 - s) * 0.016, 0.145 - (3 - s) * 0.030))
			var l := Label3D.new()
			l.text = {"i": "İ", "ı": "I"}.get(TUSLAR[s][i], String(TUSLAR[s][i]).to_upper())
			l.font = yt
			l.font_size = 40
			l.pixel_size = 0.00028
			l.modulate = Color("1b1816")
			l.outline_size = 0
			l.shaded = true
			l.double_sided = false
			l.position = _tus_yer[-1] + Vector3(0, 0.0024, 0.0006)
			l.rotation_degrees.x = -76
			l.visibility_range_end = 1.3
			l.name = "Harf%d" % (s * 11 + i)
			add_child(l)
	for i in 44:
		_tus_koy(i, 0.0)
	for sol: bool in [true, false]:
		var e := GercekEl.new(sol)
		e.hemen("tus")
		e.rotation_degrees = Vector3(6, -14.0 if sol else 14.0, 0)
		add_child(e)
		_eller.append(e)
	_dinlen(0)
	_dinlen(1)
	_yerles(true)

func _tus_koy(i: int, k: float) -> void:
	var t := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(14)), _tus_yer[i] - Vector3(0, 0.009 * k, 0))
	for mm in _tus_mm:
		mm.set_instance_transform(i, t.translated_local(mm.get_meta("ek")))
	(get_node("Harf%d" % i) as Label3D).position = _tus_yer[i] + Vector3(0, 0.0024 - 0.009 * k, 0.0006)

# --- kâğıt
func satir() -> int: return satirlar.size() - 1
func sutun() -> int: return (satirlar[-1] as String).length()
func bos() -> bool: return satirlar.slice(bas).all(func(m: String) -> bool: return m.strip_edges() == "")

func _saryo_x() -> float:
	return EN * 0.5 - (SOL + (sutun() + 0.5) * ADIM)

func _tazele() -> void:
	_ciz.satirlar = satirlar
	_ciz.silik = silik
	_ciz.queue_redraw()
	_gor.render_target_update_mode = SubViewport.UPDATE_ONCE

## Kâğıdın merdaneden çıkmış kısmı: satır ilerledikçe uzar, uzadıkça geriye yatar.
func _yerles(ani := false) -> void:
	var asagi := 0.030
	var gor := UST + satir() * ARA + asagi
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 16
	var y := -asagi
	var z := 0.0
	var dl := gor / n
	for j in n + 1:
		var yol := j * dl
		var v := (gor - yol) / BOY
		for u in 2:
			s.set_uv(Vector2(u, v))
			s.add_vertex(Vector3((u - 0.5) * EN, y, z))
		var a := 0.02 + maxf(yol - asagi, 0.0) * 2.1
		y += cos(a) * dl
		z -= sin(a) * dl
	for j in n:
		var b := j * 2
		for k: int in [b, b + 2, b + 1, b + 1, b + 2, b + 3]:
			s.add_index(k)
	s.generate_normals()
	_kagit.mesh = s.commit()
	if ani:
		_saryo.position.x = _saryo_x()

## Makineye kâğıt takar; boş liste kâğıtsız bırakır.
func yukle(yazi: Array, iz: Array, baslik := 0) -> void:
	satirlar = yazi if not yazi.is_empty() else [""]
	silik = iz
	bas = baslik
	_kagit.visible = not yazi.is_empty()
	_tazele()
	_yerles(true)

# --- eller
func _dinlen(i: int) -> void:
	_el_hedef[i] = _el_yeri(i, 3, 11 + (2 if i == 0 else 7) + 11) + Vector3(0, 0.014, 0.004)

## Bu parmak bu tuşa değsin diye bileğin olacağı yer.
func _el_yeri(i: int, parmak: int, tus: int) -> Vector3:
	return _tus_yer[tus] + Vector3(0, 0.004, 0) - _eller[i].basis * _eller[i].nokta("tus_uc", parmak - 1)

func _vur(tus: int) -> void:
	var c := tus % 11
	var i := 0 if c < 5 else 1
	var p: int = [5, 4, 3, 2, 2, 2, 2, 3, 4, 5, 5][c]
	_el_hedef[i] = _el_yeri(i, p, tus)
	_eller[i].bas = p
	_el_t[i] = 0.11
	_basik[tus] = 0.09
	_cubuk_t = 0.10
	Ses.efekt("tus", -7.0, randf_range(0.93, 1.07))

## Kâğıtsız makinede tek tuşa dokunur: çubuk merdaneye boş vurur.
func dokun() -> void:
	_basik[16] = 0.16
	_tus_koy(16, 1.0)
	_cubuk_t = 0.10
	_gelis = maxf(_gelis, 0.001)
	Ses.efekt("tus", -4.0, 0.92)

# --- yazma
func ac() -> void:
	acik = true
	_gelis = 0.0
	for e in _eller:
		e.visible = true

func kapat() -> void:
	acik = false
	degisti.emit()
	kalkildi.emit()

func harf(h: String) -> void:
	if _mesgul or h.length() != 1:
		return
	if sutun() >= SUTUN:
		if h == " ":
			satir_basi()
			return
		if satir() >= SATIR - 1:
			Ses.efekt("anahtar", -8.0)
			return
		# yarım kalan sözcük alt satıra taşınır
		var m: String = satirlar[-1]
		var b := m.rfind(" ")
		if b > SUTUN / 2:
			satirlar[-1] = m.left(b)
			var kalan := m.substr(b + 1)
			satir_basi()
			satirlar[-1] = kalan
		else:
			satir_basi()
	if h == " ":
		_eller[1].bas = 1
		_el_t[1] = 0.11
		Ses.efekt("anahtar", -13.0, randf_range(1.1, 1.25))
	else:
		var k := h.to_lower() if h != "I" else "ı"
		if h == "İ":
			k = "i"
		var no := -1
		for s in 4:
			var i: int = TUSLAR[s].find(k)
			if i >= 0:
				no = s * 11 + i
		_vur(no if no >= 0 else absi(hash(h)) % 44)
	satirlar[-1] += h
	if sutun() == SUTUN - 5:
		Ses.efekt("can", -9.0)
	_tazele()

func sil() -> void:
	if _mesgul:
		return
	if sutun() == 0:
		if satir() > bas:
			satirlar.pop_back()
			_yerles()
			_tazele()
			Ses.efekt("satirbasi", -16.0, 1.5)
		return
	var h: String = satirlar[-1][-1]
	satirlar[-1] = satirlar[-1].left(-1)
	if h != " ":
		var iz := "%d,%d,%s" % [satir(), sutun(), h]
		silik = silik.filter(func(s: String) -> bool: return not s.begins_with("%d,%d," % [satir(), sutun()]))
		silik.append(iz)
	Ses.efekt("kalem", -12.0, 1.3)
	_tazele()

func satir_basi() -> void:
	if satir() >= SATIR - 1:
		Arayuz.bildir("Sayfa doldu")
		Ses.efekt("can", -9.0)
		return
	satirlar.append("")
	Ses.efekt("satirbasi", -6.0, randf_range(0.96, 1.04))
	_yerles()
	_tazele()
	_kol.rotation.y = 0.0
	var t := create_tween()
	t.tween_property(_kol, "rotation:y", 0.55, 0.10)
	t.tween_property(_kol, "rotation:y", 0.0, 0.35)

## Dolu sayfayı makineden çeker; makine kâğıtsız kalır.
func cikar() -> void:
	if _mesgul or bos():
		return
	_mesgul = true
	Ses.efekt("satirbasi", -8.0, 0.8)
	Ses.efekt("kagit", -8.0)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(_kagit, "position", _kagit.position + Vector3(0, 0.16, 0.05), 0.45)
	t.tween_property(_kagit, "position", _kagit.position + Vector3(0, 0.10, 0.30), 0.45)
	await t.finished
	var y := satirlar
	var i := silik
	_kagit.position = Vector3(0, VURUS.y, VURUS.z)
	yukle([], [])
	_mesgul = false
	sayfa_cikti.emit(y, i)
	degisti.emit()

func _input(o: InputEvent) -> void:
	if not acik or Arayuz.mesgul() or not o is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if not o.pressed or _gelis < 0.5:
		return
	match o.keycode:
		KEY_ESCAPE:
			if not _mesgul:
				kapat()
		KEY_TAB:
			if not o.echo:
				cikar()
		KEY_BACKSPACE:
			sil()
		KEY_ENTER, KEY_KP_ENTER:
			if not o.echo and not _mesgul:
				satir_basi()
		_:
			if o.unicode >= 32 and o.unicode != 127 and not o.echo:
				harf(char(o.unicode))

func _process(dt: float) -> void:
	if not acik and _gelis <= 0.0 and _basik.is_empty():
		return
	_gelis = move_toward(_gelis, 1.0 if acik else 0.0, dt * 1.5)
	_saryo.position.x = lerpf(_saryo.position.x, _saryo_x(), 1.0 - exp(-(9.0 if _saryo.position.x < _saryo_x() - 0.02 else 38.0) * dt))
	for t: int in _basik.keys():
		_basik[t] -= dt
		_tus_koy(t, clampf(_basik[t] / 0.05, 0.0, 1.0))
		if _basik[t] <= 0.0:
			_basik.erase(t)
	_cubuk_t = maxf(_cubuk_t - dt, 0.0)
	_cubuk.visible = _cubuk_t > 0.0
	_cubuk.rotation.x = 0.42 * sin(_cubuk_t / 0.10 * PI)
	for i in 2:
		_el_t[i] -= dt
		if _el_t[i] <= 0.0:
			_eller[i].bas = 0
			if _el_t[i] < -0.7:
				_dinlen(i)
		var h := _el_hedef[i] + (Vector3(0, 0.012, 0.004) if _el_t[i] <= 0.0 else Vector3.ZERO)
		var uz := h + Vector3(-0.10 if i == 0 else 0.10, -0.02, 0.32)
		h = uz.lerp(h, smoothstep(0.0, 1.0, _gelis))
		_eller[i].position = _eller[i].position.lerp(h, 1.0 - exp(-24.0 * dt)) if _gelis > 0.05 else h
		_eller[i].visible = _gelis > 0.02
