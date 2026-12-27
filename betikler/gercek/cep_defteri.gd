class_name CepDefteri
extends CanvasLayer
## Deniz'in cebindeki defter: solda duyulup görülenler, sağda kendi eliyle yazdıkları. Her yerde açılır.
## Kendi satırları panonun yanındaki listede de çıkar (bkz. Defter.notum).

const EN := 560.0
const BOY := 800.0
var d: Daire
var k: Kullanim
var acik := false
var _t := 0.0
var _kap := Control.new()
var _liste := VBoxContainer.new()
var _yazi := TextEdit.new()
var _karart := ColorRect.new()
var _df: Defter

func _ready() -> void:
	_df = k.pano.defter
	layer = 2
	visible = false
	_karart.color = Color(0.01, 0.01, 0.015, 0.45)
	_karart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_karart)
	_kap.size = Vector2(EN * 2.0, BOY)
	_kap.pivot_offset = _kap.size * 0.5
	_kap.draw.connect(_ciz)
	add_child(_kap)
	var kay := ScrollContainer.new()
	kay.position = Vector2(40, 37)
	kay.size = Vector2(EN - 78, Defter.SATIR * 23)
	kay.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kay.scroll_vertical_custom_step = Defter.SATIR
	_liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_liste.add_theme_constant_override("separation", 0)
	kay.add_child(_liste)
	_kap.add_child(kay)
	_yazi.position = Vector2(EN + 40, 37)
	_yazi.size = Vector2(EN - 78, Defter.SATIR * 23)
	_yazi.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_yazi.context_menu_enabled = false
	_yazi.placeholder_text = "Buraya yaz."
	_yazi.caret_blink = true
	_yazi.scroll_fit_content_height = false
	for x: String in ["normal", "focus", "read_only"]:
		_yazi.add_theme_stylebox_override(x, StyleBoxEmpty.new())
	_yazi.add_theme_font_override("font", _df.yazi)
	_yazi.add_theme_font_size_override("font_size", 26)
	_yazi.add_theme_constant_override("line_spacing", int(Defter.SATIR - _df.yazi.get_height(26)))
	_yazi.add_theme_color_override("font_color", Defter.MUREKKEP)
	_yazi.add_theme_color_override("caret_color", Defter.KIRMIZI)
	_yazi.add_theme_color_override("font_placeholder_color", Color(Defter.MUREKKEP, 0.38))
	_yazi.add_theme_color_override("selection_color", Color(0.86, 0.67, 0.20, 0.45))
	_yazi.text_changed.connect(func() -> void: Ses.efekt("kalem", -20.0, randf_range(0.9, 1.2)))
	_kap.add_child(_yazi)

func _ciz() -> void:
	var c := _kap
	var z := StyleBoxFlat.new() # deri kapak
	z.bg_color = Color("2a1a12")
	z.set_corner_radius_all(16)
	z.shadow_color = Color(0, 0, 0, 0.6)
	z.shadow_size = 30
	z.shadow_offset = Vector2(0, 12)
	c.draw_style_box(z, Rect2(-20, -18, EN * 2.0 + 40, BOY + 36))
	var r := RandomNumberGenerator.new()
	r.seed = 12
	for s in 2:
		var x0 := EN * s
		for i in 4: # alttaki yaprakların kenarı
			c.draw_rect(Rect2(x0 - 7 + i * 2 if s == 0 else x0, 3 + i, EN + 7 - i * 2, BOY - 2), Color("a89c7e").darkened(0.16 - i * 0.03))
		c.draw_rect(Rect2(x0, 0, EN, BOY), Defter.KAGIT)
		for i in 26:
			var p := Vector2(r.randf_range(20, 160), r.randf_range(10, 90))
			c.draw_rect(Rect2(Vector2(x0 + r.randf_range(0, EN - p.x), r.randf_range(0, BOY - p.y)), p), Color(0.45, 0.33, 0.16, 0.018))
		for i in 23:
			var y := 37.0 + (i + 1) * Defter.SATIR - 6.0
			c.draw_line(Vector2(x0 + 14, y), Vector2(x0 + EN - 14, y), Color(0.25, 0.33, 0.45, 0.17), 1.0)
	for i in 46: # ortadaki kıvrım
		var g := 0.34 * pow(1.0 - i / 46.0, 2.2)
		c.draw_rect(Rect2(EN - i - 1, 0, 1, BOY), Color(0.08, 0.05, 0.03, g))
		c.draw_rect(Rect2(EN + i, 0, 1, BOY), Color(0.08, 0.05, 0.03, g))
	for y: float in [120.0, 400.0, 680.0]: # dikiş
		c.draw_line(Vector2(EN, y - 26), Vector2(EN, y + 26), Color("c8bfa6"), 2.0, true)
	c.draw_arc(Vector2(EN * 2.0 - 90, 706), 52, 0.4, 5.6, 48, Color(0.35, 0.20, 0.08, 0.12), 5.0, true)

func _doldur() -> void:
	for c in _liste.get_children():
		_liste.remove_child(c)
		c.queue_free()
	for g: String in _df._veri["gruplar"]:
		var l: Array = _df.bilinen.map(_df.bul).filter(func(x: Dictionary) -> bool: return x.get("g", "") == g).map(func(x: Dictionary) -> String: return x["m"])
		if g == "esya":
			for x: String in Oyun.kanitlar:
				if Oyun.bolum["kanitlar"].has(x):
					l.append(Oyun.bolum["kanitlar"][x]["ad"])
		if l.is_empty():
			continue
		_ekle(_df._veri["gruplar"][g], 23, Defter.KIRMIZI)
		for m: String in l:
			_ekle(m, 26, Defter.MUREKKEP)
	if _liste.get_child_count() == 0:
		_ekle("Henüz kimse bir şey anlatmadı.", 24, Color(Defter.MUREKKEP, 0.55))

func _ekle(m: String, b: int, renk: Color) -> void:
	var l := Label.new()
	l.text = m
	l.custom_minimum_size.y = Defter.SATIR
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", _df.yazi)
	l.add_theme_font_size_override("font_size", b)
	l.add_theme_constant_override("line_spacing", int(Defter.SATIR - _df.yazi.get_height(b)))
	l.add_theme_color_override("font_color", renk)
	_liste.add_child(l)

func ac() -> void:
	if acik:
		return
	acik = true
	k.sigara.cek(false)
	d.oyuncu.kilitli = true
	d.oyuncu.velocity = Vector3.ZERO
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Arayuz.oynanis_goster(false)
	_doldur()
	_yazi.text = _df.notum
	_yazi.set_caret_line(_yazi.get_line_count() - 1)
	_yazi.set_caret_column(_yazi.get_line(_yazi.get_line_count() - 1).length())
	_yazi.grab_focus()
	Ses.efekt("kagit", -10.0, 0.85)
	k.hatirlat("Tab ya da Esc: defteri kapat", 4.0)

func kapat() -> void:
	if not acik:
		return
	acik = false
	_df.notum = _yazi.text
	_df.yeni.clear()
	k.pano.kaydet()
	_yazi.release_focus()
	d.oyuncu.kilitli = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Arayuz.oynanis_goster(true)
	Ses.efekt("kagit", -13.0, 0.75)
	k.hatirlat("", 0.0)

func _exit_tree() -> void:
	if acik:
		kapat()

func _process(dt: float) -> void:
	_t = move_toward(_t, 1.0 if acik else 0.0, dt * 3.4)
	visible = _t > 0.0
	if not visible:
		return
	var e := smoothstep(0.0, 1.0, _t)
	var b := get_viewport().get_visible_rect().size
	_karart.modulate.a = e
	_kap.scale = Vector2.ONE * minf(1.0, (b.y - 90.0) / (BOY + 40.0)) * lerpf(0.86, 1.0, e)
	_kap.position = (b - _kap.size) * 0.5 + Vector2(0, (1.0 - e) * b.y * 0.95 - 14.0)
	_kap.rotation_degrees = lerpf(-7.0, -0.5, e)
