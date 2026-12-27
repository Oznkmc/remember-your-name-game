extends Node3D
## Karakter tarzı seçme ekranı. Tanımlar veri/karakterler.json içindedir.

const VURGU := Color("e0683f")
const YAZI := Color("e6e0d4")
const SOLUK := Color("a09b94")
const ZEMIN := Color(0.055, 0.055, 0.07, 0.86)

var karakter_id := "deniz"
var secim: Dictionary = {}
var model: KarakterModeli
var atmosfer := Atmosfer.new()
var kamera := Camera3D.new()

var _donus := -14.0
var _hedef_donus := -14.0
var _yakin := 0.0
var _hedef_yakin := 0.0
var _egim := 0.0
var _suruklenen := false
var _tarz_dugmeleri: Dictionary = {}
var _secenekler: Dictionary = {}
var _palet_dugmeleri: Dictionary = {}
var _sac_dugmeleri: Dictionary = {}
var _kontur: HSlider
var _kontur_deger: Label
var _durum := Label.new()
var _aciklama := Label.new()
var _baslik := Label.new()
var _sag := VBoxContainer.new()
var _tarz_kutusu := VBoxContainer.new()
var _kaydet: Button
var _yakin_dugme: Button
var _isik_dugme: Button
var _buro_isigi := false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Arayuz.karart(false, 0.8)
	Ses.muzik("menu")
	add_child(atmosfer)
	model = KarakterModeli.new()
	model.kayitli_secimi_kullan = false
	add_child(model)
	kamera.fov = 26.0
	add_child(kamera)
	kamera.make_current()
	_arayuzu_kur()
	karakteri_ac(karakter_id)

func karakteri_ac(id: String) -> void:
	karakter_id = id
	model.karakter_id = id
	secim = KarakterDeposu.secim(id)
	_tanima_gore_doldur()
	_degisti(false)
	_durum.text = "Kayıtlı seçimin yüklendi." if KarakterDeposu.secilmis_mi(id) else "Henüz kaydedilmiş bir seçim yok."

func _tarz(t: Dictionary) -> void:
	secim = t["secim"].duplicate()
	_degisti()

func _degisti(yeni := true) -> void:
	model.uygula(secim)
	if yeni:
		_durum.text = "Kaydedilmemiş değişiklik var."
	_durum.add_theme_color_override("font_color", VURGU if yeni else SOLUK)
	var k := KarakterDeposu.karakter(karakter_id)
	_aciklama.text = "Kendi karışımın. Bir tarza basarsan ona dönersin."
	for t: Dictionary in k["tarzlar"]:
		var ayni := _ayni(secim, t["secim"])
		_tarz_dugmeleri[t["id"]].set_pressed_no_signal(ayni)
		if ayni:
			_aciklama.text = t["aciklama"]
	for alan: String in _secenekler:
		var o: Dictionary = _secenekler[alan]
		for i in o["liste"].size():
			if o["liste"][i][0] == secim[alan]:
				o["etiket"].text = o["liste"][i][1]
	for id: String in _palet_dugmeleri:
		_palet_dugmeleri[id].set_pressed_no_signal(id == secim["palet"])
	for id: String in _sac_dugmeleri:
		_sac_dugmeleri[id].set_pressed_no_signal(id == secim["sac_rengi"])
	_kontur.set_value_no_signal(secim["kontur"])
	_kontur_deger.text = "Yok" if secim["kontur"] < 0.05 else ("%.1f" % secim["kontur"]).replace(".", ",")

func _ayni(a: Dictionary, b: Dictionary) -> bool:
	for k: String in b:
		if b[k] is String:
			if a[k] != b[k]:
				return false
		elif not is_equal_approx(a[k], b[k]):
			return false
	return true

func _cevir(alan: String, yon: int) -> void:
	var liste: Array = _secenekler[alan]["liste"]
	for i in liste.size():
		if liste[i][0] == secim[alan]:
			secim[alan] = liste[wrapi(i + yon, 0, liste.size())][0]
			break
	if alan in ["yuz", "sac", "sakal", "gozluk"]:
		_yakinlas(1.0)
	elif alan == "kiyafet":
		_yakinlas(0.0)
	_degisti()

func _kaydet_basildi() -> void:
	var hata := KarakterDeposu.kaydet(karakter_id, secim)
	if hata != OK:
		_durum.text = "Kaydedilemedi: %s" % error_string(hata)
		return
	_degisti(false)
	_durum.text = KarakterDeposu.isle("Kaydedildi. Oyun artık {ad:i} böyle gösterecek.")
	_durum.add_theme_color_override("font_color", Color("8fbf8a"))

func _yakinlas(v: float) -> void:
	_hedef_yakin = v
	_yakin_dugme.text = "Tüm bedene bak" if v > 0.5 else "Yüzüne bak"

# --- girdi ve kamera
func _unhandled_input(o: InputEvent) -> void:
	if o is InputEventMouseButton:
		if o.button_index == MOUSE_BUTTON_LEFT:
			_suruklenen = o.pressed
		elif o.pressed and o.button_index == MOUSE_BUTTON_WHEEL_UP:
			_yakinlas(minf(_hedef_yakin + 0.2, 1.0))
		elif o.pressed and o.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_yakinlas(maxf(_hedef_yakin - 0.2, 0.0))
	elif o is InputEventMouseMotion and _suruklenen:
		_hedef_donus += o.relative.x * 0.35
		_egim = clampf(_egim + o.relative.y * 0.0025, -0.35, 0.5)

func _process(d: float) -> void:
	_hedef_donus += (float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))) * 120.0 * d
	_donus = lerpf(_donus, _hedef_donus, 1.0 - exp(-10.0 * d))
	_yakin = lerpf(_yakin, _hedef_yakin, 1.0 - exp(-6.0 * d))
	model.rotation_degrees.y = _donus
	var e := smoothstep(0.0, 1.0, _yakin)
	var hedef := Vector3(0, lerpf(0.90, 1.665, e), 0)
	var uzak := lerpf(4.75, 1.45, e)
	kamera.position = hedef + Vector3(0, sin(_egim) * uzak + lerpf(0.12, 0.0, e), cos(_egim) * uzak)
	kamera.look_at(hedef)

# --- arayüz
func _yazi(m: String, boy: int, renk := YAZI, ad := "Segoe UI") -> Label:
	var l := Label.new()
	l.text = m
	_yazi_ayarla(l, boy, renk, ad)
	return l

func _yazi_ayarla(l: Label, boy: int, renk: Color, ad := "Segoe UI") -> void:
	var f := SystemFont.new()
	f.font_names = [ad, "Segoe UI", "Arial"]
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", boy)
	l.add_theme_color_override("font_color", renk)

func _stil(zemin: Color, kenar := Color.TRANSPARENT, kal := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = zemin
	s.border_color = kenar
	s.set_border_width_all(kal)
	s.set_corner_radius_all(3)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 9
	s.content_margin_bottom = 9
	return s

func _dugme(m: String, boy := 21) -> Button:
	var b := Button.new()
	b.text = m
	b.add_theme_font_size_override("font_size", boy)
	b.add_theme_stylebox_override("normal", _stil(Color(1, 1, 1, 0.055)))
	b.add_theme_stylebox_override("hover", _stil(Color(1, 1, 1, 0.13)))
	b.add_theme_stylebox_override("pressed", _stil(Color(VURGU, 0.22), VURGU, 2))
	b.add_theme_stylebox_override("hover_pressed", _stil(Color(VURGU, 0.30), VURGU, 2))
	b.add_theme_stylebox_override("focus", _stil(Color.TRANSPARENT, Color(YAZI, 0.7), 2))
	b.add_theme_stylebox_override("disabled", _stil(Color(1, 1, 1, 0.02)))
	for d in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(d, YAZI)
	b.add_theme_color_override("font_disabled_color", Color(SOLUK, 0.55))
	return b

func _panel(kok: Control, sol: bool, gen: float) -> VBoxContainer:
	var p := PanelContainer.new()
	var s := _stil(ZEMIN)
	s.set_corner_radius_all(0)
	s.content_margin_left = 34
	s.content_margin_right = 34
	s.content_margin_top = 34
	s.content_margin_bottom = 30
	p.add_theme_stylebox_override("panel", s)
	kok.add_child(p)
	p.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE if sol else Control.PRESET_RIGHT_WIDE)
	if sol:
		p.offset_right = gen
	else:
		p.offset_left = -gen
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	return v

func _bosluk(v: Container, h: float) -> void:
	var c := Control.new()
	c.custom_minimum_size.y = h
	v.add_child(c)

func _arayuzu_kur() -> void:
	var kat := CanvasLayer.new()
	add_child(kat)
	var kok := Control.new()
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	kat.add_child(kok)

	var sol := _panel(kok, true, 440)
	sol.add_child(_yazi("REMEMBER YOUR NAME", 28, YAZI, "Bahnschrift"))
	_bosluk(sol, 8)
	var ks := OptionButton.new()
	ks.add_theme_font_size_override("font_size", 21)
	ks.add_theme_stylebox_override("normal", _stil(Color(1, 1, 1, 0.055)))
	for k: Dictionary in KarakterDeposu.karakterler:
		ks.add_item("%s, %s" % [KarakterDeposu.isle("{ad} Aral") if k["id"] == "deniz" else k["ad"], k["unvan"]] if k["hazir"] else "%s (henüz hazır değil)" % k["ad"])
		ks.set_item_disabled(ks.item_count - 1, not k["hazir"])
	ks.item_selected.connect(func(i: int) -> void: karakteri_ac(KarakterDeposu.karakterler[i]["id"]))
	sol.add_child(ks)
	_bosluk(sol, 8)
	_yazi_ayarla(_baslik, 22, SOLUK)
	_baslik.text = "Tarzlar"
	sol.add_child(_baslik)
	_tarz_kutusu.add_theme_constant_override("separation", 10)
	sol.add_child(_tarz_kutusu)
	_yazi_ayarla(_aciklama, 20, SOLUK)
	_aciklama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aciklama.custom_minimum_size = Vector2(372, 118)
	sol.add_child(_aciklama)
	var esnek := Control.new()
	esnek.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sol.add_child(esnek)
	_yakin_dugme = _dugme("Yüzüne bak")
	_yakin_dugme.pressed.connect(func() -> void: _yakinlas(0.0 if _hedef_yakin > 0.5 else 1.0))
	sol.add_child(_yakin_dugme)
	_isik_dugme = _dugme("Işık: Sokak")
	_isik_dugme.pressed.connect(isigi_degistir)
	sol.add_child(_isik_dugme)
	var ipucu := _yazi("Sürükle ya da A, D: döndür\nTekerlek: yaklaş", 18, SOLUK)
	sol.add_child(ipucu)

	var sag := _panel(kok, false, 470)
	_sag.add_theme_constant_override("separation", 9)
	sag.add_child(_sag)
	var e2 := Control.new()
	e2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sag.add_child(e2)
	_yazi_ayarla(_durum, 19, SOLUK)
	_durum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_durum.custom_minimum_size.x = 400
	sag.add_child(_durum)
	_kaydet = _dugme("Seç ve kaydet", 26)
	for d in [["normal", VURGU.darkened(0.28)], ["hover", VURGU.darkened(0.12)], ["pressed", VURGU.darkened(0.4)]]:
		var s := _stil(d[1])
		s.content_margin_top = 15
		s.content_margin_bottom = 15
		_kaydet.add_theme_stylebox_override(d[0], s)
	_kaydet.pressed.connect(_kaydet_basildi)
	sag.add_child(_kaydet)
	var don := _dugme("Menüye dön")
	don.pressed.connect(func() -> void: Oyun.git("menu"))
	sag.add_child(don)

func isigi_degistir() -> void:
	_buro_isigi = not _buro_isigi
	atmosfer.duzen("buro" if _buro_isigi else "sokak")
	_isik_dugme.text = "Işık: Büro" if _buro_isigi else "Işık: Sokak"

func _tanima_gore_doldur() -> void:
	var k := KarakterDeposu.karakter(karakter_id)
	for c in _tarz_kutusu.get_children() + _sag.get_children():
		c.queue_free()
	_tarz_dugmeleri.clear()
	_secenekler.clear()
	_palet_dugmeleri.clear()
	_sac_dugmeleri.clear()
	for t: Dictionary in k["tarzlar"]:
		var b := _dugme(t["ad"], 24)
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(_tarz.bind(t))
		_tarz_kutusu.add_child(b)
		_tarz_dugmeleri[t["id"]] = b
	for a: Array in [["yuz", "Yüz"], ["sac", "Saç"], ["sakal", "Sakal"], ["gozluk", "Gözlük"], ["kiyafet", "Kıyafet"]]:
		_secici(a[0], a[1], k["parcalar"][a[0]])
	_sag.add_child(_yazi("Saç rengi", 19, SOLUK))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	_sag.add_child(h)
	for s: Array in k["sac_renkleri"]:
		var b := _renk_dugmesi([Color(s[2])], s[1], Vector2(73, 40))
		b.pressed.connect(func() -> void:
			secim["sac_rengi"] = s[0]
			_degisti())
		h.add_child(b)
		_sac_dugmeleri[s[0]] = b
	_sag.add_child(_yazi("Renk paleti", 19, SOLUK))
	for p: Dictionary in k["paletler"]:
		var b := _renk_dugmesi([Color(p["dis"]), Color(p["ic"]), Color(p["pantolon"]), Color(p["aksan"])], p["ad"], Vector2(400, 44), true)
		b.pressed.connect(func() -> void:
			secim["palet"] = p["id"]
			_degisti())
		_sag.add_child(b)
		_palet_dugmeleri[p["id"]] = b
	var ust := HBoxContainer.new()
	var l := _yazi("Kontur kalınlığı", 19, SOLUK)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ust.add_child(l)
	_kontur_deger = _yazi("", 19)
	ust.add_child(_kontur_deger)
	_sag.add_child(ust)
	_kontur = HSlider.new()
	_kontur.min_value = 0.0
	_kontur.max_value = 6.0
	_kontur.step = 0.1
	_kontur.custom_minimum_size.y = 30
	_kontur.value_changed.connect(func(v: float) -> void:
		secim["kontur"] = v
		_degisti())
	_sag.add_child(_kontur)

func _secici(alan: String, ad: String, liste: Array) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var l := _yazi(ad, 19, SOLUK)
	l.custom_minimum_size.x = 82
	h.add_child(l)
	var geri := _dugme("‹", 24)
	var ileri := _dugme("›", 24)
	var e := _yazi("", 20)
	e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	geri.pressed.connect(_cevir.bind(alan, -1))
	ileri.pressed.connect(_cevir.bind(alan, 1))
	geri.tooltip_text = "Önceki"
	ileri.tooltip_text = "Sonraki"
	h.add_child(geri)
	h.add_child(e)
	h.add_child(ileri)
	_sag.add_child(h)
	_secenekler[alan] = {"liste": liste, "etiket": e}

func _renk_dugmesi(renkler: Array, ad: String, boy: Vector2, yazili := false) -> Button:
	var b := _dugme("", 19)
	b.toggle_mode = true
	b.custom_minimum_size = boy
	b.tooltip_text = ad
	var h := HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 7)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 0)
	b.add_child(h)
	for r: Color in renkler:
		var c := ColorRect.new()
		c.color = r
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.custom_minimum_size.x = 38
		if not yazili:
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(c)
	if yazili:
		var l := _yazi("   " + ad, 19)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(l)
	return b
