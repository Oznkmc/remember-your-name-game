class_name Yapboz
extends Control
## Yırtılmış belge: 15 gerçek parça ve başka bir belgeden karışmış 4 parça. Sürükle, sağ tık ya da tekerlekle çevir.

signal bitti(sonuc: String)
const BOY := Vector2(570, 780)
const YER := Vector2(495, 66)      ## belgenin tamamlanacağı çerçeve
const SUTUN := 3
const SIRA := 5

class Parca:
	extends Node2D
	var no := 0                      ## yabancı parçalar 100'den başlar
	var cokgen: PackedVector2Array   ## belgenin üstündeki yeri
	var orta := Vector2.ZERO
	var tam := false
	var hedef_aci := 0.0
	func icinde(p: Vector2) -> bool:
		return Geometry2D.is_point_in_polygon(to_local(p) + orta, cokgen)

var parcalar: Array[Parca] = []
var _tut: Parca
var _fark := Vector2.ZERO
var _r := RandomNumberGenerator.new()
var _bitiyor := false
var _tahta := Node2D.new()

func _init() -> void:
	custom_minimum_size = Vector2(1560, 900)
	clip_contents = false

func _ready() -> void:
	var b: Label = Arayuz._yazi(Label.new(), "İmha edilmiş belge", 32, Arayuz.YAZI, ["Bahnschrift"])
	add_child(b)
	var i: Label = Arayuz._yazi(Label.new(), "Sürükle, sağ tıkla çevir." + ("" if Oyun.kosul("selim_dost") else " Her parça bu belgeye ait olmayabilir."), 20, Arayuz.SOLUK)
	i.position = Vector2(330, 12)
	add_child(i)
	var c: Button = Arayuz.dugme("Zarfa koy")
	c.position = Vector2(1430, 0)
	c.pressed.connect(func() -> void: bitti.emit("birak"))
	add_child(c)
	add_child(_tahta)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var d: Dictionary = Rapor.veri()["yapboz"]
	_r.seed = 1913
	var asil := _belge(d["asil"], Color("d3c8ab"), Color("7a2a20"))
	var yab := _belge(d["yabanci"], Color("d0c6a6"), Color("7a2a20"))
	var tam: Array = Oyun.durum.get("yapboz", []).map(func(x): return int(x))
	var cok := _yirt()
	var yerler := []
	for k in cok.size() + 4:
		yerler.append(k)
	for k in range(yerler.size() - 1, 0, -1):
		var j := _r.randi_range(0, k)
		var t: int = yerler[k]
		yerler[k] = yerler[j]
		yerler[j] = t
	for k in cok.size():
		_parca_ekle(k, cok[k], asil, yerler[k], k in tam)
	if not Oyun.kosul("selim_dost"): # Selim yumuşadıysa yabancı parçaları kendisi ayırır
		var y := 0
		for k: int in [1, 4, 9, 12]:
			_parca_ekle(100 + k, cok[k], yab, yerler[cok.size() + y], false)
			y += 1

func _draw() -> void:
	draw_rect(Rect2(YER - Vector2(14, 14), BOY + Vector2(28, 28)), Color("1d1f22"))
	draw_rect(Rect2(YER - Vector2(14, 14), BOY + Vector2(28, 28)), Color("4d5a50"), false, 3.0)

## Belge bir kez küçük bir görüntüye basılır, parçalar oradan kesilir.
func _belge(satir: Array, zemin: Color, basrenk: Color) -> Texture2D:
	var vp := SubViewport.new()
	vp.size = Vector2i(BOY)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(vp)
	var z := ColorRect.new()
	z.color = zemin
	z.size = BOY
	vp.add_child(z)
	var y := 24.0
	for i in satir.size():
		var l: Label = Arayuz._yazi(Label.new(), satir[i], 34 if i == 1 else (25 if i == 2 else 24), basrenk if i == 1 else Color("2b2622"), ["Bahnschrift"] if i < 3 or i == 13 else ["Consolas", "Courier New"])
		l.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
		l.position = Vector2(34, y)
		z.add_child(l)
		y += 46.0 if i == 1 else (20.0 if satir[i] == "" else 39.0)
	return vp.get_texture()

func _yirt() -> Array[PackedVector2Array]:
	var u := {}
	for y in SIRA + 1:
		for x in SUTUN + 1:
			var p := Vector2(x * BOY.x / SUTUN, y * BOY.y / SIRA)
			if x > 0 and x < SUTUN:
				p.x += _r.randf_range(-38, 38)
			if y > 0 and y < SIRA:
				p.y += _r.randf_range(-30, 30)
			u[Vector2i(x, y)] = p
	var kenar := func(a: Vector2, b: Vector2, duz: bool) -> Array:
		var n := [a]
		if not duz:
			var dik := (b - a).normalized().orthogonal()
			for i in range(1, 9):
				n.append(a.lerp(b, i / 9.0) + dik * _r.randf_range(-8, 8))
		return n
	var yatay := {}
	var dikey := {}
	for y in SIRA + 1:
		for x in SUTUN:
			yatay[Vector2i(x, y)] = kenar.call(u[Vector2i(x, y)], u[Vector2i(x + 1, y)], y == 0 or y == SIRA)
	for y in SIRA:
		for x in SUTUN + 1:
			dikey[Vector2i(x, y)] = kenar.call(u[Vector2i(x, y)], u[Vector2i(x, y + 1)], x == 0 or x == SUTUN)
	var ters := func(n: Array, son: Vector2) -> Array:
		var t := n.slice(1)
		t.reverse()
		return [son] + t
	var hepsi: Array[PackedVector2Array] = []
	for y in SIRA:
		for x in SUTUN:
			var n: Array = yatay[Vector2i(x, y)] + dikey[Vector2i(x + 1, y)]
			n += ters.call(yatay[Vector2i(x, y + 1)], u[Vector2i(x + 1, y + 1)]) + ters.call(dikey[Vector2i(x, y)], u[Vector2i(x, y + 1)])
			hepsi.append(PackedVector2Array(n))
	return hepsi

func _parca_ekle(no: int, c: PackedVector2Array, doku: Texture2D, yer: int, tam: bool) -> void:
	var p := Parca.new()
	p.no = no
	p.cokgen = c
	for q in c:
		p.orta += q / c.size()
	var yerel := PackedVector2Array()
	for q in c:
		yerel.append(q - p.orta)
	for s: Array in [[Vector2(3, 5), Color(0, 0, 0, 0.35), null], [Vector2.ZERO, Color.WHITE, doku]]:
		var g := Polygon2D.new()
		g.polygon = yerel
		g.position = s[0]
		g.color = s[1]
		if s[2]:
			g.texture = s[2]
			g.uv = c
		p.add_child(g)
	var l := Line2D.new()
	l.points = yerel
	l.closed = true
	l.width = 2.0
	l.default_color = Color("f0e8d2", 0.9)
	p.add_child(l)
	_tahta.add_child(p)
	parcalar.append(p)
	if tam:
		_yerlestir(p)
		return
	# yarısı sola, yarısı sağa saçılır
	var sol := yer % 2 == 0
	var k := yer / 2
	p.position = Vector2((105.0 if sol else 1180.0) + (k % 2) * 215.0 + _r.randf_range(-12, 12), 195.0 + (k / 2) * 148.0 + _r.randf_range(-10, 10))
	p.hedef_aci = _r.randi_range(0, 3) * PI * 0.5
	p.rotation = p.hedef_aci

func _yerlestir(p: Parca) -> void:
	p.tam = true
	p.position = YER + p.orta
	p.rotation = 0.0
	_tahta.move_child(p, 0)
	(p.get_child(2) as Line2D).default_color = Color("8a7f66", 0.55)
	(p.get_child(0) as Polygon2D).visible = false

func _ustteki(q: Vector2) -> Parca:
	for i in range(_tahta.get_child_count() - 1, -1, -1):
		var p: Parca = _tahta.get_child(i)
		if not p.tam and p.icinde(_tahta.global_transform * q):
			return p
	return null

func _cevir(p: Parca, yon: int) -> void:
	p.hedef_aci += yon * PI * 0.5
	Ses.efekt("kagit", -20, 1.5)
	create_tween().tween_property(p, "rotation", p.hedef_aci, 0.12)

func _gui_input(o: InputEvent) -> void:
	if _bitiyor:
		return
	if o is InputEventMouseButton:
		var p := _tut if _tut else _ustteki(o.position)
		if o.button_index == MOUSE_BUTTON_LEFT and o.pressed and p:
			_tut = p
			_fark = p.position - o.position
			_tahta.move_child(p, -1)
			Ses.efekt("kagit", -22, randf_range(1.2, 1.5))
		elif o.button_index == MOUSE_BUTTON_LEFT and not o.pressed and _tut:
			_birak(_tut)
			_tut = null
		elif o.pressed and p and o.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_cevir(p, -1 if o.button_index == MOUSE_BUTTON_WHEEL_DOWN else 1)
	elif o is InputEventMouseMotion and _tut:
		_tut.position = (o.position + _fark).clamp(Vector2(20, 20), size - Vector2(20, 20))

func _birak(p: Parca) -> void:
	var aci := wrapf(p.hedef_aci, -PI, PI)
	if p.no >= 100 or absf(aci) > 0.1 or p.position.distance_to(YER + p.orta) > 26.0:
		return
	_yerlestir(p)
	Ses.efekt("sec", -8, randf_range(0.9, 1.1))
	var tam := []
	for q in parcalar:
		if q.tam:
			tam.append(q.no)
	Oyun.durum["yapboz"] = tam
	if tam.size() == SUTUN * SIRA:
		_bitiyor = true
		Ses.efekt("muhur", -4)
		await get_tree().create_timer(2.2).timeout
		if is_inside_tree():
			bitti.emit("coz")
