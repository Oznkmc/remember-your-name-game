class_name Rapor
extends VBoxContainer
## Dosya raporu: üç sayfa boşluk, toplanan kelimeler. Sayfa dolunca mühürlenir ya da geri döner.

signal bitti(sonuc: String)
static var _veri: Dictionary = {}
var _sayfa := 0
var _bos := -1                       ## seçili satır
var _satirlar := VBoxContainer.new()
var _kelimeler := VBoxContainer.new()
var _ust := HBoxContainer.new()
var _cevap := Label.new()
var _muhur: Button

static func veri() -> Dictionary:
	if _veri.is_empty():
		_veri = JSON.parse_string(FileAccess.get_file_as_string("res://veri/dosya.json"))
	return _veri

static func acik_kelimeler() -> Array:
	return veri()["kelimeler"].filter(func(k): return Oyun.kosul(k[2]))

static func dolu(s: int) -> Array:
	var d: Dictionary = Oyun.durum.get_or_add("rapor", {})
	return d.get_or_add(str(s), veri()["sayfalar"][s]["satir"].map(func(_x): return ""))

static func yanlis(s: int) -> int:
	var n := 0
	var d := dolu(s)
	for i in d.size():
		if d[i] != veri()["sayfalar"][s]["satir"][i][1]:
			n += 1
	return n

## Sayfa doğruysa mühürler; üçü de mühürlenince dosya çözülür.
static func muhurle(s: int) -> bool:
	if yanlis(s) > 0:
		return false
	Oyun.etki(["bayrak:sayfa_%d" % s])
	if Oyun.kosul(["sayfa_0", "sayfa_1", "sayfa_2"]) and not Oyun.kosul("dosya_tamam"):
		Oyun.etki(["bayrak:dosya_tamam"])
	return true

func _init() -> void:
	custom_minimum_size = Vector2(1560, 880)
	add_theme_constant_override("separation", 14)

func _ready() -> void:
	add_child(_ust)
	_ust.add_theme_constant_override("separation", 10)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 26)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(h)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Arayuz.stil(Color("cfc5aa"), Color("a3977a"), 2, 28))
	p.custom_minimum_size.x = 860
	h.add_child(p)
	p.add_child(_satirlar)
	_satirlar.add_theme_constant_override("separation", 9)
	var k := ScrollContainer.new()
	k.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(k)
	_kelimeler.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kelimeler.add_theme_constant_override("separation", 7)
	k.add_child(_kelimeler)
	var alt := HBoxContainer.new()
	alt.add_theme_constant_override("separation", 12)
	add_child(alt)
	Arayuz._yazi(_cevap, "", 24, Color("e8b48f"), ["Constantia"], true)
	_cevap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alt.add_child(_cevap)
	_muhur = Arayuz.dugme("Mühürle")
	_muhur.pressed.connect(_dene)
	alt.add_child(_muhur)
	for a: Array in [["Defter", "defter"], ["Kapat", "kapat"]]:
		var b: Button = Arayuz.dugme(a[0])
		b.pressed.connect(func() -> void: bitti.emit(a[1]))
		alt.add_child(b)
	for i in 3: # ilk bitmemiş sayfadan başla
		if not Oyun.kosul("sayfa_%d" % i):
			_sayfa = i
			break
	_ciz()

func _kapali() -> bool:
	return Oyun.kosul("sayfa_%d" % _sayfa)

func _ciz() -> void:
	for c: Node in [_ust, _satirlar, _kelimeler]:
		Arayuz._temizle(c)
	for i in 3:
		var b: Button = Arayuz.dugme("%s. sayfa%s" % [["I", "II", "III"][i], "  ✓" if Oyun.kosul("sayfa_%d" % i) else ""])
		if i == _sayfa:
			b.add_theme_stylebox_override("normal", Arayuz.stil(Color(Arayuz.VURGU, 0.45), Color.TRANSPARENT, 2, 11))
		b.pressed.connect(func() -> void:
			_sayfa = i
			_bos = -1
			_cevap.text = ""
			_ciz())
		_ust.add_child(b)
	var s: Dictionary = veri()["sayfalar"][_sayfa]
	var d := dolu(_sayfa)
	for m: Array in [[s["baslik"], 28, ["Bahnschrift"], false], [s["alt"], 23, ["Constantia", "Georgia"], true]]:
		_satirlar.add_child(_murekkep(m[0], m[1], m[2], m[3]))
	for i in d.size():
		_satir(s["satir"][i][0], d[i], i == _bos, func() -> void:
			if not _kapali():
				_bos = i
				_ciz())
	if _sayfa == 2: # doğrusu olmayan tek soru
		_satirlar.add_child(_murekkep("Suçlu kim? Bu satırın doğrusu yok, imzası var.", 22, ["Constantia", "Georgia"], true))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		_satirlar.add_child(h)
		for a: Array in veri()["suclu"]:
			var b: Button = Arayuz.dugme(a[0], 21)
			_kagit_dugme(b, Oyun.durum.get("suclu", "") == a[1])
			b.pressed.connect(func() -> void:
				suclu_yaz(a[1])
				Ses.efekt("daktilo", -10)
				_ciz())
			h.add_child(b)
	if _kapali():
		var o: Label = _murekkep("MÜHÜRLENDİ", 34, ["Bahnschrift"], false)
		o.add_theme_color_override("font_color", Color("a3302a"))
		_satirlar.add_child(o)
	var acik := acik_kelimeler()
	for t: String in veri()["turler"]:
		var f := HFlowContainer.new()
		f.add_theme_constant_override("h_separation", 7)
		f.add_theme_constant_override("v_separation", 7)
		for k: Array in acik:
			if k[1] != t:
				continue
			var b: Button = Arayuz.dugme(k[0], 22)
			b.disabled = _kapali()
			b.pressed.connect(yaz.bind(k[0]))
			f.add_child(b)
		if f.get_child_count() > 0:
			_kelimeler.add_child(Arayuz._yazi(Label.new(), veri()["turler"][t], 17, Arayuz.SOLUK, ["Bahnschrift"]))
			_kelimeler.add_child(f)
	_muhur.disabled = _kapali() or "" in d

static func suclu_yaz(k: String) -> void:
	for a: Array in veri()["suclu"]:
		Oyun.bayrak.erase("suclu_" + a[1])
	Oyun.bayrak["suclu_" + k] = true
	Oyun.durum["suclu"] = k

func _murekkep(m: String, boy: int, f: Array, egik: bool) -> Label:
	var l: Label = Arayuz._yazi(Label.new(), m, boy, Color("2b2622"), f, egik)
	l.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	return l

func _kagit_dugme(b: Button, secili: bool) -> void:
	for r: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(r, Color("2b2622"))
	for n: String in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(n, Arayuz.stil(Color("e0d8c0") if secili or n == "hover" else Color("bfb496"), Color("b5402e") if secili else Color("8f8564"), 3 if secili else 1, 8))

func _satir(soru: String, cevap: String, secili: bool, bas: Callable) -> void:
	var h := HBoxContainer.new()
	var l := _murekkep(soru, 25, ["Constantia", "Georgia"], false)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var b: Button = Arayuz.dugme(cevap if cevap != "" else "........", 24)
	b.custom_minimum_size.x = 300
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kagit_dugme(b, secili)
	b.pressed.connect(bas)
	h.add_child(b)
	_satirlar.add_child(h)

## Kelimeyi seçili boşluğa, seçili yoksa ilk boşluğa yazar.
func yaz(k: String) -> void:
	var d := dolu(_sayfa)
	var i := _bos if _bos >= 0 else d.find("")
	if i < 0:
		return
	d[i] = k
	Ses.efekt("daktilo", -10)
	_bos = d.find("")
	_cevap.text = ""
	_ciz()

func _dene() -> void:
	var n := yanlis(_sayfa)
	if muhurle(_sayfa):
		Ses.efekt("muhur", 0)
		_cevap.text = "Dosya tamam. Kimseye göstermeden önce bir kez daha okudum." if Oyun.kosul("dosya_tamam") else "Sayfa ayakta duruyor."
		_ciz()
	else:
		Ses.efekt("sert", -10)
		_cevap.text = "Neredeyse. Bir ya da iki satır yalan söylüyor." if n <= 2 else "Bu sayfa ayakta durmuyor. Birden çok satır yalan söylüyor."
