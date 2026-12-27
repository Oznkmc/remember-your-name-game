class_name Dolap
extends VBoxContainer
## Arşiv çekmecesi: gün ve sicil çarkları. Doğru gün, olayın değil kararın günüdür.

signal bitti(sonuc: String)
var gun := 1
var hane := [0, 0, 0, 0]
var _yazi: Array[Label] = []

func _init() -> void:
	custom_minimum_size = Vector2(980, 560)
	add_theme_constant_override("separation", 18)

func _ready() -> void:
	var d: Dictionary = Oyun.durum.get("dolap", {})
	gun = int(d.get("gun", 1))
	hane = d.get("hane", [0, 0, 0, 0]).map(func(x): return int(x))
	add_child(Arayuz._yazi(Label.new(), "Çekmece seç", 32, Arayuz.YAZI, ["Bahnschrift"]))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 14)
	add_child(h)
	_cark(h, "GÜN (KÜL)", 150, func(y: int) -> void: gun = wrapi(gun + y - 1, 0, 30) + 1)
	var ara := Control.new()
	ara.custom_minimum_size.x = 60
	h.add_child(ara)
	for i in 4:
		_cark(h, ["S", "İ", "C", "İL"][i], 104, func(y: int) -> void: hane[i] = wrapi(hane[i] + y, 0, 10))
	_goster()
	var alt := HBoxContainer.new()
	alt.alignment = BoxContainer.ALIGNMENT_END
	alt.add_theme_constant_override("separation", 14)
	add_child(alt)
	var c := Arayuz.dugme("Çekmeceyi çek", 26)
	c.pressed.connect(func() -> void:
		Ses.efekt("cekmece", -2)
		bitti.emit(sonuc()))
	alt.add_child(c)
	var b := Arayuz.dugme("Bırak", 26)
	b.pressed.connect(func() -> void: bitti.emit("birak"))
	alt.add_child(b)

func _cark(h: HBoxContainer, ad: String, en: float, cevir: Callable) -> void:
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	h.add_child(v)
	var et: Label = Arayuz._yazi(Label.new(), ad, 20, Color("b09a62"), ["Bahnschrift"])
	et.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(et)
	var l: Label = Arayuz._yazi(Label.new(), "", 74, Color("2b2622"), ["Bahnschrift"])
	l.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	l.add_theme_stylebox_override("normal", Arayuz.stil(Color("cfc5aa"), Color("5c6a5e"), 8, 14))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = en
	l.mouse_filter = Control.MOUSE_FILTER_STOP
	_yazi.append(l)
	var don := func(y: int) -> void:
		cevir.call(y)
		Ses.efekt("tik", -12, 0.8 + 0.1 * y)
		_goster()
	l.gui_input.connect(func(o: InputEvent) -> void:
		if o is InputEventMouseButton and o.pressed and o.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			don.call(1 if o.button_index == MOUSE_BUTTON_WHEEL_UP else -1))
	for y: int in [1, -1]:
		var b: Button = Arayuz.dugme("▲" if y > 0 else "▼", 22)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.pressed.connect(don.bind(y))
		v.add_child(b)
		if y > 0:
			v.add_child(l)

func _goster() -> void:
	_yazi[0].text = str(gun)
	for i in 4:
		_yazi[i + 1].text = str(hane[i])
	Oyun.durum["dolap"] = {"gun": gun, "hane": hane}

func sonuc() -> String:
	var d: Dictionary = Rapor.veri()["dolap"]
	var s := "%d%d%d%d" % hane
	if gun == int(d["gun"]) and s == d["sicil"]:
		return "coz"
	Oyun.durum["dolap_yanlis"] = int(Oyun.durum.get("dolap_yanlis", 0)) + 1
	if int(Oyun.durum["dolap_yanlis"]) == 6 and not Oyun.kosul("emanet_uyandi"):
		return "uyari"
	if s == d["sicil"]:
		return "gun%d" % gun if gun in [12, 14, 15] else "gun"
	if gun == int(d["gun"]):
		return "sicil"
	return "*"
