class_name KartPanosu
extends VBoxContainer
## Atölyenin kart panosu: ölü yazılan işçi ile ertesi gün işe başlayan "yeni" işçi eşleştirilir.

signal bitti(sonuc: String)
var _secili: Array[int] = []
var _dugme: Array[Button] = []
var _kart: Array
var _alt := Label.new()
var _bak: Button

func _init() -> void:
	custom_minimum_size = Vector2(1560, 900)
	add_theme_constant_override("separation", 10)

func _ready() -> void:
	_kart = Rapor.veri()["kartlar"]
	add_child(Arayuz._yazi(Label.new(), "Kart panosu: iki kart seç", 32, Arayuz.YAZI, ["Bahnschrift"]))
	var g := GridContainer.new()
	g.columns = 7
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 14)
	g.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(g)
	for i in _kart.size():
		var k: Dictionary = _kart[i]
		var b := Button.new()
		b.custom_minimum_size = Vector2(210, 188)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = "%s\nNo. %s\nİlk giriş  %d Kül\nSon giriş  %d Kül\nVardiya  %s\nTezgâh  %s%s" % [k["ad"], k["no"], k["ilk"], k["son"], k["vardiya"], k["tezgah"], "\nVEFAT  %d Kül" % k["vefat"] if k["vefat"] > 0 else ""]
		b.add_theme_font_override("font", Arayuz._font(["Consolas", "Courier New"]))
		b.add_theme_font_size_override("font_size", 19)
		b.add_theme_constant_override("line_spacing", -2)
		for r: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(r, Color("2b2622"))
		b.pressed.connect(_sec.bind(i))
		g.add_child(b)
		_dugme.append(b)
		_boya(i)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	add_child(h)
	Arayuz._yazi(_alt, "", 23, Arayuz.SOLUK, ["Constantia"], true)
	_alt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(_alt)
	_bak = Arayuz.dugme("Yan yana koy")
	_bak.disabled = true
	_bak.pressed.connect(_karsilastir)
	h.add_child(_bak)
	var c := Arayuz.dugme("Bırak")
	c.pressed.connect(func() -> void: bitti.emit("birak"))
	h.add_child(c)

func _boya(i: int) -> void:
	var s := i in _secili
	var renk := Color(["cfc5a4", "c4b998", "d3c8ab"][i % 3])
	for d: String in ["normal", "hover", "pressed", "focus"]:
		var e: StyleBoxFlat = Arayuz.stil(renk.lightened(0.12) if d == "hover" or s else renk, Color("b5402e") if s else Color("8f8564"), 5 if s else 2, 13)
		_dugme[i].add_theme_stylebox_override(d, e)

func _sec(i: int) -> void:
	Ses.efekt("kagit", -16, randf_range(1.2, 1.5))
	if i in _secili:
		_secili.erase(i)
	else:
		_secili.append(i)
		if _secili.size() > 2:
			_secili.pop_front()
	for k in _dugme.size():
		_boya(k)
	_bak.disabled = _secili.size() < 2
	_alt.text = ""

func _karsilastir() -> void:
	bitti.emit(sonuc(_secili[0], _secili[1]))

func sonuc(a: int, b: int) -> String:
	var x: String = _kart[a]["no"]
	var y: String = _kart[b]["no"]
	if x.trim_suffix("-B") != y.trim_suffix("-B") or _kart[a]["vefat"] + _kart[b]["vefat"] == 0:
		return "*"
	return "coz" if x.trim_suffix("-B") == "7719" else ("sema2" if x.trim_suffix("-B") == "7179" else "baska")
