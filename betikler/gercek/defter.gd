class_name Defter
extends Control
## Panonun sağında açılan cep defteri: yalnız duyulan ve görülenler yazar. Sonuç çıkarmaz, neyin önemli olduğunu söylemez.
## Bir satıra tıklanınca "secildi" yayılır; notu Pano kalemle yazar.

signal ogrenildi
signal secildi(metin: String, kalem: bool)
const EN := 430.0
const SATIR := 31.0               ## çizgi aralığı; her satır bir çizgiye oturur
const KAGIT := Color("cdc2a4")
const MUREKKEP := Color("1c1d26")
const KIRMIZI := Color("8c2f22")
var yazi: Font
var bilinen: Array = []           ## öğrenilenlerin kimlikleri, öğrenme sırasıyla
var yeni: Array = []              ## henüz defterde görülmemişler
var _veri: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://veri/daire_defter.json"))
var _liste := VBoxContainer.new()
var _k := 0.0
var goster := false
var notum := ""                  ## cep defterine elle yazılanlar

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := Panel.new()
	s.name = "Sayfa"
	s.size = Vector2(EN, 800)
	s.rotation_degrees = 0.7
	s.mouse_filter = Control.MOUSE_FILTER_STOP
	var z := StyleBoxFlat.new()
	z.bg_color = KAGIT
	z.set_corner_radius_all(7)
	z.shadow_color = Color(0, 0, 0, 0.55)
	z.shadow_size = 22
	z.shadow_offset = Vector2(-4, 9)
	s.add_theme_stylebox_override("panel", z)
	add_child(s)
	var c := Control.new() # çizgiler, kenar payı, sarmal delikleri
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void: _ciz(c))
	s.add_child(c)
	var kay := ScrollContainer.new()
	kay.name = "Kay"
	kay.position = Vector2(62, 37)
	kay.scroll_vertical_custom_step = SATIR
	kay.size = Vector2(EN - 74, SATIR * 24)
	kay.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.add_child(kay)
	var kalin := FontVariation.new() # kurşun kalem bastırılarak yazılmış
	kalin.base_font = yazi
	kalin.variation_embolden = 0.45
	yazi = kalin
	_liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_liste.add_theme_constant_override("separation", 0)
	kay.add_child(_liste)
	Arayuz.goruldu.connect(ogren)
	visible = false

func _ciz(c: Control) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 26:
		c.draw_rect(Rect2(r.randf_range(0, EN), r.randf_range(0, 800), r.randf_range(20, 160), r.randf_range(10, 90)), Color(0.45, 0.33, 0.16, 0.018))
	for i in 24:
		c.draw_line(Vector2(8, 62 + i * 31), Vector2(EN - 8, 62 + i * 31), Color(0.25, 0.33, 0.45, 0.17), 1.0)
	c.draw_line(Vector2(50, 4), Vector2(50, 796), Color(0.55, 0.16, 0.12, 0.30), 1.5)
	for i in 19:
		var y := 30.0 + i * 41.0
		c.draw_circle(Vector2(20, y), 7.0, Color(0.06, 0.045, 0.035, 0.92))
		c.draw_line(Vector2(-9, y - 5), Vector2(19, y), Color(0.50, 0.49, 0.46), 3.0, true)
	c.draw_arc(Vector2(EN - 74, 716), 52, 0.4, 5.6, 48, Color(0.35, 0.20, 0.08, 0.13), 5.0, true) # çay bardağının izi

func ogren(dugum: String) -> void:
	var once := bilinen.size()
	for x: Dictionary in _veri["ogrenilen"]:
		if dugum in x["d"] and x["id"] not in bilinen:
			bilinen.append(x["id"])
			yeni.append(x["id"])
	if bilinen.size() > once:
		ogrenildi.emit()

func bul(id: String) -> Dictionary:
	for x: Dictionary in _veri["ogrenilen"]:
		if x["id"] == id:
			return x
	return {}

## Defteri baştan yazar. kullanilan: panodaki bütün yazılar; oraya geçmiş satırlar soluk durur.
func doldur(kullanilan: String) -> void:
	var kay := get_node("Sayfa/Kay") as ScrollContainer
	var ye := kay.scroll_vertical
	(func() -> void: kay.scroll_vertical = ye).call_deferred() # seçince liste başa dönmesin
	for c in _liste.get_children():
		_liste.remove_child(c)
		c.queue_free()
	_baslik("Kalem ucu")
	var h := HFlowContainer.new()
	h.add_theme_constant_override("h_separation", 6)
	h.add_theme_constant_override("v_separation", 0)
	_liste.add_child(h)
	for m: String in _veri["kalem"]:
		h.add_child(_satir(m, true, false, false))
	for g: String in _veri["gruplar"]:
		var l: Array = bilinen.map(bul).filter(func(x: Dictionary) -> bool: return x.get("g", "") == g)
		var ek: Array = Oyun.kanitlar.filter(func(x: String) -> bool: return Oyun.bolum["kanitlar"].has(x)) if g == "esya" else []
		if l.is_empty() and ek.is_empty():
			continue
		_baslik(_veri["gruplar"][g])
		for x: Dictionary in l:
			_liste.add_child(_satir(x["m"], false, _gecti(x["m"], kullanilan), x["id"] in yeni))
		for x: String in ek: # ana oyunda bulunan kanıtlar
			var ad: String = Oyun.bolum["kanitlar"][x]["ad"]
			_liste.add_child(_satir(ad, false, _gecti(ad, kullanilan), false))
	var el := Array(notum.split("\n", false)).map(func(x: String) -> String: return x.strip_edges()).filter(func(x: String) -> bool: return x != "")
	if not el.is_empty():
		_baslik("Kendi yazdıklarım")
		for m: String in el:
			_liste.add_child(_satir(m, false, _gecti(m, kullanilan), false))
	if bilinen.is_empty() and Oyun.kanitlar.is_empty() and el.is_empty():
		var b := Label.new()
		b.text = "Bu sayfa boş. Henüz kimse bir şey anlatmadı."
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_override("font", yazi)
		b.add_theme_font_size_override("font_size", 22)
		b.add_theme_color_override("font_color", Color(MUREKKEP, 0.6))
		_liste.add_child(b)

## Söz panoda kendi başına geçiyor mu? "Ece'nin annesi", "Ece" sayılmaz.
func _gecti(m: String, yazilar: String) -> bool:
	var i := yazilar.find(m)
	while i >= 0:
		var son := yazilar.substr(i + m.length(), 1)
		if son == "" or (son != "'" and son.to_lower() == son.to_upper()):
			return true
		i = yazilar.find(m, i + 1)
	return false

func _baslik(m: String) -> void:
	var l := Label.new()
	l.text = m
	l.custom_minimum_size.y = SATIR
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	l.add_theme_font_override("font", yazi)
	l.add_theme_font_size_override("font_size", 23)
	l.add_theme_color_override("font_color", KIRMIZI)
	_liste.add_child(l)

func _satir(m: String, kalem: bool, soluk: bool, isaretli: bool) -> Button:
	var b := Button.new()
	b.text = m + ("  *" if isaretli else "")
	b.set_meta("metin", m)
	b.custom_minimum_size.y = SATIR
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_OFF if kalem else TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_FILL
	b.add_theme_font_override("font", yazi)
	b.add_theme_font_size_override("font_size", 26)
	b.add_theme_color_override("font_color", Color(MUREKKEP, 0.42 if soluk else 1.0))
	for x: String in ["font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(x, Color("15151c"))
	for x: String in ["normal", "hover", "pressed"]:
		var s := StyleBoxFlat.new()
		s.bg_color = Color(0.86, 0.67, 0.20, {"normal": 0.0, "hover": 0.42, "pressed": 0.66}[x]) # fosfor değil, sarı boya kalemi
		s.set_corner_radius_all(4)
		s.content_margin_left = 7
		s.content_margin_right = 7
		s.content_margin_top = 0
		s.content_margin_bottom = 0
		if kalem:
			s.border_color = Color(MUREKKEP, 0.35)
			s.border_width_bottom = 1
		b.add_theme_stylebox_override(x, s)
	b.pressed.connect(func() -> void: secildi.emit(m, kalem))
	return b

func _process(dt: float) -> void:
	_k = move_toward(_k, 1.0 if goster else 0.0, dt * 3.2)
	visible = _k > 0.0
	if not visible:
		return
	var s := get_node("Sayfa") as Panel
	var e := smoothstep(0.0, 1.0, _k)
	s.position = Vector2(size.x - (EN + 56.0) * e + 30.0 * (1.0 - e), (size.y - 800.0) * 0.5 - 20.0 + 60.0 * (1.0 - e))
