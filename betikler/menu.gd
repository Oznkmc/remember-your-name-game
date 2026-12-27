extends Sinematik
## Ana menü: arkada uyuyan meydan.

var m: Meydan
var _kutu := VBoxContainer.new()
var _yeni: Button

func kur() -> void:
	sure = 1.0e9
	m = set_ekle("meydan", Meydan.new())
	m.kalabalik_goster(false)
	m.yil(7)
	m.masa.visible = false
	m.gece_yap()
	m.pencere_yak(0.12)
	m.aziz.visible = false
	for i in m.esyali.size():
		m.esyali[i].visible = i in [0, 2, 4]
	cekimler = [[0.0, "meydan", Vector3(-1.0, 1.9, 5.4), Vector3(-4.6, 3.1, -7), Vector3(-1.0, 1.9, 5.4), Vector3(-4.6, 3.1, -7), 60, 60]]

func _ready() -> void:
	super()
	Arayuz.sinema(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Ses.muzik("menu", 1.5)
	Ses.ortam({"ruzgar_dongu": -24.0, "yagmur_dongu": -20.0})
	var c := CanvasLayer.new()
	add_child(c)
	var k := Control.new()
	k.set_anchors_preset(Control.PRESET_FULL_RECT)
	k.theme = Arayuz._tema
	c.add_child(k)
	var golge := TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.colors = PackedColorArray([Color(0.02, 0.02, 0.035, 0.94), Color(0.02, 0.02, 0.035, 0.0)])
	golge.texture = gt
	golge.stretch_mode = TextureRect.STRETCH_SCALE
	golge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_child(golge)
	golge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	golge.anchor_right = 0.55
	k.add_child(_kutu)
	_kutu.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	_kutu.grow_vertical = Control.GROW_DIRECTION_BOTH
	_kutu.offset_left = 130
	_kutu.custom_minimum_size.x = 420
	_kutu.add_theme_constant_override("separation", 10)
	_kutu.add_child(Arayuz._yazi(Label.new(), "REMEMBER\nYOUR NAME", 84, Arayuz.YAZI, ["Bahnschrift"]))
	_kutu.add_child(Arayuz._yazi(Label.new(), "Adını Hatırla", 30, Color("d8a27c"), ["Constantia", "Georgia"], true))
	var b := Control.new()
	b.custom_minimum_size.y = 36
	_kutu.add_child(b)
	var var_mi := Oyun.kayit_var()
	if var_mi:
		_ekle("Devam et", func() -> void: Oyun.devam_et())
	_yeni = _ekle("Yeni oyun", _yeni_oyun)
	_ekle("Ayarlar", func() -> void: Arayuz.ayarlar())
	_ekle("Çıkış", func() -> void: get_tree().quit())
	Arayuz.karart(false, 1.4)

func _ekle(ad: String, f: Callable) -> Button:
	var d := Arayuz.dugme(ad, 26)
	d.pressed.connect(f)
	_kutu.add_child(d)
	return d

func _yeni_oyun() -> void:
	if Oyun.kayit_var() and not _yeni.has_meta("emin"):
		_yeni.set_meta("emin", true)
		_yeni.text = "Kaydın silinecek. Yine de başla"
		return
	if not await Arayuz.ad_sor(true):
		return
	Oyun.sifirla()
	Oyun.git("acilis")

func her_kare() -> void:
	var f := get_viewport().get_mouse_position() / get_viewport().get_visible_rect().size - Vector2(0.5, 0.5)
	kam.position += Vector3(f.x * 0.35, -f.y * 0.15, 0)
