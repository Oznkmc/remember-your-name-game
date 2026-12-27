class_name KarsiMektup
extends Node3D
## Karşı pencereyle yazışma: komşu camına kâğıt yapıştırır, Deniz dürbünle okur, kendi camına cevap asar.
## Sözler veri/komsu.json, iç sesler veri/daire.json (kk_...). Kayıt user://daire_komsu.json.
## Komşu davadan habersizdir; oyuncuya ne doğru ne yanlış der.

const DURBUN := Vector3(1.03, 0.868, -2.80)
const DESTE := Vector3(0.16, 0.870, -2.845)
const GOZ := Vector3(0.12, 1.63, -2.86)
const KAGIDIM := Vector3(1.24, 1.165, -3.026)
const BOY := Vector2(0.38, 0.60)      ## komşunun kâğıdı
const BENIM := Vector2(0.30, 0.42)
const SINIR := 60                     ## daha uzunu karşıdan okunmaz
const MESAFE := 12.5

var d: Daire
var k: Kullanim
var veri := {"sira": 0, "hal": "bekler", "kagit": "", "okundu": false, "siradaki": "", "sonraki": -1, "kalan": 75.0, "benim": "", "ad": "",
	"tanik": false, "silindi": false, "kullanilan": [], "ic": "", "olay": false, "gecmis": []}
var yol := "user://daire_komsu.json"
var isle := true                      ## sınamalar kendi sınar; başkaları beklemez
var bakiyor := false                  ## dürbün gözde
var yaziyor := false
var evre := ""                        ## "", git, yok, gel, as, oku, sayim
var _et := 0.0
var _tab: Dictionary
var _c: Dictionary                    ## karşı bina kaydı (KarsiBina.komsu)
var _karsi := Node3D.new()
var _kendi := Node3D.new()
var _durbun := Node3D.new()
var _yt := SystemFont.new()           ## komşunun eli
var _oku_t := 0.0
var _fov0 := 68.0
var _haber := true
var _perde_t := 0.0
var _kat := CanvasLayer.new()
var _mercek := ColorRect.new()
var _yaz_kap := Control.new()
var _yazi := TextEdit.new()
var _asd: Button

func _ready() -> void:
	_tab = JSON.parse_string(FileAccess.get_file_as_string("res://veri/komsu.json"))
	_c = d.karsi.komsu
	_yt.font_names = PackedStringArray(["Segoe Print", "Comic Sans MS", "Segoe UI"])
	_yt.font_weight = 700
	if Oyun.test_modu:
		yol = "user://test_daire_komsu.json"
		isle = false
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(yol)) if FileAccess.file_exists(yol) else null
	if v is Dictionary:
		veri.merge(v, true)
		for a: String in ["sira", "sonraki"]: # JSON sayıları kesirli okur
			veri[a] = int(veri[a])
	_kur_esya()
	_kur_arayuz()
	_kagit_yaz(_karsi, veri["kagit"], BOY, _yt)
	_kagit_yaz(_kendi, veri["benim"], BENIM, k.pano._el_yt)
	if veri["silindi"]:
		evre = "yok"
		_c["posta"] = "yok"
		_c["hedef"] = 0.0
	_bayraklar()

func kaydet() -> void:
	_bayraklar()
	var f := FileAccess.open(yol, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(veri, "\t"))

func _bayraklar() -> void:
	var yeni: bool = veri["kagit"] != "" and not veri["okundu"]
	for b: Array in [["kk_hic", yeni and veri["gecmis"].is_empty()], ["kk_yeni", yeni], ["kk_yazar", not veri["gecmis"].is_empty()], ["kk_asili", veri["benim"] != ""]]:
		if b[1]:
			Oyun.bayrak[b[0]] = true
		else:
			Oyun.bayrak.erase(b[0])

# --- eşya
func _kur_esya() -> void:
	var deri := d.madde("17130f", 0.62)
	var pr := d.madde("7a6238", 0.35, 1.0)
	add_child(_durbun)
	_durbun.position = DURBUN
	_durbun.rotation_degrees.y = 24
	for s: float in [-1.0, 1.0]: # merceklerinin üstüne dikilmiş durur
		d.boru(0.0265, 0.052, Vector3(s * 0.031, 0.026, 0), deri, _durbun)
		d.boru(0.0275, 0.006, Vector3(s * 0.031, 0.004, 0), pr, _durbun)
		d.boru(0.0185, 0.050, Vector3(s * 0.031, 0.075, 0), deri, _durbun, Vector3.ZERO, 0.0255)
		d.boru(0.0190, 0.005, Vector3(s * 0.031, 0.100, 0), pr, _durbun)
		d.boru(0.0175, 0.012, Vector3(s * 0.031, 0.108, 0), d.madde("0c0b0a", 0.4), _durbun, Vector3.ZERO, 0.0205)
	d.blok(Vector3(0.030, 0.010, 0.014), Vector3(0, 0.045, 0), pr, false, _durbun)
	d.blok(Vector3(0.030, 0.008, 0.012), Vector3(0, 0.090, 0), pr, false, _durbun)
	d.boru(0.008, 0.016, Vector3(0, 0.098, 0), pr, _durbun)
	d.kivrim([Vector3(-0.055, 0.050, 0), Vector3(-0.080, 0.020, 0.012), Vector3(-0.090, 0.004, 0.035), Vector3(-0.040, 0.003, 0.062), Vector3(0.020, 0.003, 0.058), Vector3(0.075, 0.003, 0.040), Vector3(0.082, 0.020, 0.012), Vector3(0.057, 0.050, 0)], 0.0028, deri, _durbun)
	# kâğıt destesi ve yağlı kalem
	var g := d.grup(DESTE, Vector3(0, -4, 0), self)
	for i in 4:
		d.blok(Vector3(BENIM.y, 0.0014, BENIM.x), Vector3(0.002 * (i % 2), 0.0008 + i * 0.0016, 0), d.madde(["8f8468", "9d9275", "948a6d", "a89d80"][i], 0.95), false, g, Vector3(0, [2.0, -1.2, 1.5, -0.4][i], 0))
	d.boru(0.0052, 0.125, Vector3(0.05, 0.0118, 0.02), d.madde("1c1d22", 0.5), g, Vector3(90, 58, 0))
	d.boru(0.0010, 0.014, Vector3(0.05 + 0.0695 * sin(deg_to_rad(58.0)), 0.0118, 0.02 + 0.0695 * cos(deg_to_rad(58.0))), d.madde("0a0a0b", 0.7), g, Vector3(90, 58, 0), 0.0045)
	# komşunun kâğıdı camın sol alt gözünde, bizimki kendi camımızın sağında; yazısı sokağa bakar
	d.karsi.add_child(_karsi)
	_karsi.position = Vector3(_c["x"] - 0.232, _c["y"] - 0.225, Daire.KARSI - 0.163)
	_karsi.rotation_degrees.z = 1.4
	_kagit_kur(_karsi, BOY, false)
	add_child(_kendi)
	_kendi.position = KAGIDIM
	_kendi.rotation_degrees = Vector3(0, 180, -1.6)
	_kagit_kur(_kendi, BENIM, true)
	_kendi.reparent(d.oynar["kanat"]) # açılan kanadın camında asılı
	k.ekle("x_durbun", "Dürbün", DURBUN + Vector3(0, 0.06, 0.01), Vector3(0.15, 0.14, 0.12), "Karşıya bak", func(_e: Etkilesim) -> void: durbun_al())
	k.ekle("x_kagitlar", "Kâğıt ve kalem", DESTE + Vector3(0, 0.025, 0.03), Vector3(0.44, 0.06, 0.24), "Cevap yaz", func(_e: Etkilesim) -> void: yaz(), "", "kk_yazar")
	k.ekle("x_kagidim", "Kâğıdım", KAGIDIM + Vector3(0, 0, 0.22), Vector3(BENIM.x, BENIM.y, 0.03), "Sök", func(_e: Etkilesim) -> void: sok(), "tut", "kk_asili")

func _kagit_kur(g: Node3D, boy: Vector2, bizim: bool) -> void:
	var s := SurfaceTool.new() # köşeleri bantlı, ortası camdan az kalkık
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 9:
		for i in 9:
			var u := i / 8.0
			var v := j / 8.0
			s.set_uv(Vector2(u, v))
			s.add_vertex(Vector3((u - 0.5) * boy.x, (0.5 - v) * boy.y, -0.004 * sin(u * PI) * sin(v * PI) + (0.0025 if bizim else 0.0)))
	for j in 8:
		for i in 8:
			var a := j * 9 + i
			for q: int in [a, a + 1, a + 9, a + 1, a + 10, a + 9]:
				s.add_index(q)
	s.generate_normals()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("b9ae92") if bizim else Color("d6c8a4")
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if not bizim: # arkasındaki ampul kâğıdı aydınlatır
		m.emission_enabled = true
		m.emission = Color("d9b27a")
	else:
		m.backlight_enabled = true
		m.backlight = Color(0.12, 0.12, 0.14)
	var n := d.koy(s.commit(), Vector3.ZERO, m, g)
	n.name = "Kagit"
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var l := Label3D.new()
	l.name = "Yazi"
	l.outline_size = 0
	l.shaded = bizim
	l.double_sided = true # bizimkini arkadan, ters görürüz
	l.modulate = Color("15161a") if not bizim else Color(0.08, 0.08, 0.10, 0.62)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.line_spacing = -2
	l.render_priority = 1
	l.position.z = 0.0035 if not bizim else -0.006
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	g.add_child(l)
	var bt := d.madde("8f7d52", 0.4)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			d.blok(Vector3(0.055, 0.020, 0.0012), Vector3(x * (boy.x * 0.5 - 0.008), y * (boy.y * 0.5 - 0.008), 0.003 if not bizim else -0.0035), bt, false, g, Vector3(0, 0, -45.0 * x * y)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Yazıyı kâğıda sığan en büyük boyda dizer.
func _kagit_yaz(g: Node3D, m: String, boy: Vector2, yt: Font) -> void:
	g.visible = m != ""
	var l: Label3D = g.get_node("Yazi")
	l.font = yt
	l.text = m
	l.font_size = 72
	var en := boy.x - 0.030
	var olc := boy.x * 0.30
	var uzun := 0.0
	for s in m.replace("\n", " ").split(" "):
		uzun = maxf(uzun, yt.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x)
	while olc > 0.012:
		var p := olc / 72.0
		var h := yt.get_multiline_string_size(m, HORIZONTAL_ALIGNMENT_CENTER, en / p, 72, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND)
		var satir := roundf(h.y / yt.get_height(72))
		if (uzun * p <= en or olc < 0.022) and (h.y - 2.0 * (satir - 1.0)) * p < boy.y - 0.035:
			break
		olc -= 0.001
	l.pixel_size = olc / 72.0
	l.width = en / l.pixel_size

# --- dürbün
func durbun_al() -> void:
	if bakiyor or k.yer != "":
		return
	bakiyor = true
	_fov0 = d.oyuncu.kamera.fov
	k.sol.birak()
	k.sigara.cek(false)
	_durbun.visible = false
	k.yer = "durbun"
	k._otur_t = 0.0
	var o := d.oyuncu
	var goz := GOZ
	var h := Vector3(_c["x"], _c["y"], Daire.KARSI)
	if k.sofra.evre != "" and (veri["kagit"] == "" or veri["okundu"]): # okunacak kâğıt yoksa sofraya döner
		h = k.sofra.hedef()
		goz.x -= 0.14 # camın buğusuz yeri
	var f := h - goz
	o.otur(goz, rad_to_deg(atan2(-f.x, -f.z)) + 0.8, rad_to_deg(atan2(f.y, Vector2(f.x, f.z).length())) - 0.4, 48)
	o._ray.enabled = false
	Ses.efekt("kagit", -16.0, 0.6)
	k.hatirlat("Fare: gez    Boşluk: dürbünü bırak", 5.0)
	await get_tree().create_timer(0.75, false).timeout
	if bakiyor:
		o.fare_payi = 0.17
		k._fov(10.5, 0.45)
		create_tween().tween_property(_mercek, "modulate:a", 1.0, 0.3)
		_mercek.visible = true

## Kullanim.kalk çağırır.
func durbun_birak() -> void:
	bakiyor = false
	d.oyuncu.fare_payi = 1.0
	d.oyuncu._ray.enabled = true
	k._fov(_fov0, 0.5)
	var t := create_tween()
	t.tween_property(_mercek, "modulate:a", 0.0, 0.2)
	t.tween_callback(_mercek.hide)
	await get_tree().create_timer(0.8, false).timeout
	_durbun.visible = true
	if veri["ic"] != "" and veri["okundu"]:
		var id: String = veri["ic"]
		veri["ic"] = ""
		kaydet()
		k.soyle(id)
	k.sofra.durbun_bitti()

# --- cevap yazmak
func _kur_arayuz() -> void:
	_kat.layer = 2
	add_child(_kat)
	_mercek.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mercek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mercek.visible = false
	_mercek.modulate.a = 0.0
	var m := ShaderMaterial.new()
	m.shader = load("res://golgelendirici/durbun.gdshader")
	_mercek.material = m
	_kat.add_child(_mercek)
	_yaz_kap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_yaz_kap.visible = false
	_kat.add_child(_yaz_kap)
	var kr := ColorRect.new()
	kr.color = Color(0.01, 0.01, 0.015, 0.55)
	kr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_yaz_kap.add_child(kr)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 26)
	_yaz_kap.add_child(v)
	var kg := Control.new()
	kg.custom_minimum_size = Vector2(540, 756)
	kg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	kg.draw.connect(func() -> void:
		var z := StyleBoxFlat.new()
		z.bg_color = Color("cbc1a5")
		z.shadow_color = Color(0, 0, 0, 0.55)
		z.shadow_size = 26
		z.shadow_offset = Vector2(0, 10)
		kg.draw_style_box(z, Rect2(Vector2.ZERO, kg.size))
		var r := RandomNumberGenerator.new()
		r.seed = 7
		for i in 60:
			var p := Vector2(r.randf_range(30, 260), r.randf_range(20, 160))
			kg.draw_rect(Rect2(Vector2(r.randf_range(0, 540 - p.x), r.randf_range(0, 756 - p.y)), p), Color(0.42, 0.31, 0.16, 0.016))
		kg.draw_line(Vector2(0, 378), Vector2(540, 380), Color(0.3, 0.22, 0.12, 0.16), 2.0, true) # kat izi
		kg.draw_line(Vector2(0, 381), Vector2(540, 383), Color(1, 1, 0.94, 0.20), 2.0, true))
	v.add_child(kg)
	_yazi.position = Vector2(32, 34)
	_yazi.size = Vector2(476, 690)
	_yazi.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_yazi.context_menu_enabled = false
	_yazi.placeholder_text = "Büyük yaz, karşıdan okunacak."
	_yazi.caret_blink = true
	for x: String in ["normal", "focus", "read_only"]:
		_yazi.add_theme_stylebox_override(x, StyleBoxEmpty.new())
	_yazi.add_theme_font_override("font", k.pano._el_yt)
	_yazi.add_theme_color_override("font_color", Color("17181c"))
	_yazi.add_theme_color_override("caret_color", Color("8d1f18"))
	_yazi.add_theme_color_override("font_placeholder_color", Color(0.09, 0.09, 0.11, 0.35))
	_yazi.add_theme_color_override("selection_color", Color(0.86, 0.67, 0.20, 0.45))
	_yazi.text_changed.connect(_yazildi)
	kg.add_child(_yazi)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 14)
	v.add_child(h)
	_asd = Arayuz.dugme("Cama yapıştır", 24)
	_asd.focus_mode = Control.FOCUS_NONE
	_asd.pressed.connect(as_)
	h.add_child(_asd)
	var vz := Arayuz.dugme("Vazgeç", 24)
	vz.focus_mode = Control.FOCUS_NONE
	vz.pressed.connect(yazmayi_birak)
	h.add_child(vz)

func _yazildi() -> void:
	var m := _yazi.text
	if m.length() > SINIR or _yazi.get_line_count() > 6:
		_yazi.undo()
		if _yazi.text.length() > SINIR or _yazi.get_line_count() > 6: # yapıştırılmış uzun metin
			_yazi.text = "\n".join(m.left(SINIR).split("\n").slice(0, 6))
		_yazi.set_caret_line(_yazi.get_line_count() - 1)
		_yazi.set_caret_column(_yazi.get_line(_yazi.get_line_count() - 1).length())
		k.hatirlat("Daha uzunu karşıdan okunmaz", 2.5)
	else:
		Ses.efekt("kalem", -18.0, randf_range(0.7, 0.95))
	_boy()

func _boy() -> void:
	var yt: Font = k.pano._el_yt
	var b := 104
	while b > 40:
		var uz := 0.0
		for s in _yazi.text.replace("\n", " ").split(" "):
			uz = maxf(uz, yt.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x)
		if uz < 455.0 and yt.get_multiline_string_size(_yazi.text + " ", HORIZONTAL_ALIGNMENT_LEFT, 455, b).y < 660.0:
			break
		b -= 4
	_yazi.add_theme_font_size_override("font_size", b if _yazi.text != "" else 58)
	_asd.disabled = _yazi.text.strip_edges() == ""

func yaz() -> void:
	if yaziyor or not Oyun.kosul("kk_yazar"):
		return
	yaziyor = true
	k.sigara.cek(false)
	d.oyuncu.kilitli = true
	d.oyuncu.velocity = Vector3.ZERO
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Arayuz.oynanis_goster(false)
	_yazi.text = ""
	_yazi.clear_undo_history()
	_boy()
	_yaz_kap.visible = true
	_yaz_kap.modulate.a = 0.0
	create_tween().tween_property(_yaz_kap, "modulate:a", 1.0, 0.25)
	_yazi.grab_focus()
	Ses.efekt("kagit", -10.0, 0.9)

func yazmayi_birak() -> void:
	if not yaziyor:
		return
	yaziyor = false
	_yazi.release_focus()
	_yaz_kap.visible = false
	d.oyuncu.kilitli = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Arayuz.oynanis_goster(true)

func as_() -> void:
	var m := _yazi.text.strip_edges()
	if m == "":
		return
	yazmayi_birak()
	k._uz_p = KAGIDIM
	k.uzan("uzat")
	k._uz_p = KAGIDIM
	await get_tree().create_timer(0.35, false).timeout
	Ses.efekt("kagit", -6.0, 1.1)
	cevapla(m)

func sok() -> void:
	veri["benim"] = ""
	_kendi.visible = false
	Ses.efekt("kagit", -8.0, 1.3)
	kaydet()

# --- yazışmanın mantığı
static func _sade(m: String) -> String:
	return m.replace("I", "ı").replace("İ", "i").to_lower().replace("â", "a").replace("î", "i").replace("û", "u")

static func buyuk(m: String) -> String:
	return m.replace("i", "İ").replace("ı", "I").to_upper()

static func _kelimeler(m: String) -> PackedStringArray:
	var s := ""
	for h in m:
		s += h if h.to_lower() != h.to_upper() or h.is_valid_int() else " "
	return s.split(" ", false)

func _geciyor(m: String, l: Variant) -> bool:
	if l is String:
		l = _tab[l]
	var s := _sade(m)
	var kl := _kelimeler(s)
	for x: String in l:
		x = _sade(x)
		if x.begins_with("="):
			if x.substr(1) in kl:
				return true
		elif x.contains(" "):
			if s.contains(x):
				return true
		else:
			for q in kl:
				if q.begins_with(x):
					return true
	return false

func _doldur(m: String, dedi: String) -> String:
	var kl := _kelimeler(dedi)
	return m.replace("{DEDI}", buyuk(dedi)).replace("{SON}", buyuk(kl[-1]) if not kl.is_empty() else "…").replace("{AD}", veri["ad"])

## Yazılandan adı çıkarır: "Adım Ozan" -> OZAN. Uzunsa olduğu gibi kısaltır.
func _ad_bul(m: String) -> String:
	var kl := Array(_kelimeler(m)).filter(func(x: String) -> bool: return _sade(x) not in ["adım", "ismim", "ben", "benim", "im", "ım"])
	var ad := buyuk(" ".join(kl.slice(0, 2)))
	return ad.left(16) if ad != "" else "BİRİ"

func _sira_bul(id: String) -> int:
	for i in _tab["sira"].size():
		if _tab["sira"][i]["id"] == id:
			return i
	return -1

func cevapla(m: String) -> void:
	veri["benim"] = m
	_kagit_yaz(_kendi, m, BENIM, k.pano._el_yt)
	veri["gecmis"].append(["D", m])
	var c := {}
	if veri["silindi"]:
		c = {"m": _tab["sayim"]["dondu"], "ic": "kk_dondu", "geri": true}
	elif veri["hal"] == "soruldu" and not _tab["sira"][veri["sira"]]["cevap"].is_empty():
		for x: Dictionary in _tab["sira"][veri["sira"]]["cevap"]:
			if x["k"] is Array and x["k"].is_empty() or _geciyor(m, x["k"]):
				c = x
				break
		if _tab["sira"][veri["sira"]]["id"] == "ad":
			veri["ad"] = _ad_bul(m)
			veri["tanik"] = c.get("tanik", false)
		veri["sonraki"] = _sira_bul(c["sonra"]) if c.has("sonra") else int(veri["sira"]) + 1
		if c.get("hemen", false): # bu cevap yeni sorunun kendisidir
			veri["sira"] = veri["sonraki"]
			c = {"m": c["m"], "ic": _tab["sira"][veri["sira"]]["ic"], "soru": true}
	elif veri["olay"]:
		kaydet() # sayım gecesi: komşu camda, cevap yazacak hâli yok
		return
	else:
		c = _sohbet(m)
	_sirala(_doldur(c["m"], m), randf_range(16.0, 28.0), c.get("ic", ""), "soruldu" if c.get("soru", false) else "cevaplandi")
	if c.get("geri", false):
		veri["geri"] = true
	if evre == "" or evre == "oku":
		_evreye("oku")
	kaydet()

func _sohbet(m: String) -> Dictionary:
	var ky: Array = veri["kullanilan"]
	var uygun: Array = _tab["sohbet"].filter(func(x: Dictionary) -> bool: return not x["k"].is_empty() and _geciyor(m, x["k"]))
	var yeni := uygun.filter(func(x: Dictionary) -> bool: return x["m"] not in ky)
	if yeni.is_empty(): # konu bittiyse genel sözler, en eskisi önce
		var soru := m.contains("?")
		yeni = _tab["sohbet"].filter(func(x: Dictionary) -> bool: return x["k"].is_empty() and x.get("soru", false) == soru)
		yeni.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return ky.rfind(a["m"]) < ky.rfind(b["m"]))
	ky.append(yeni[0]["m"])
	return {"m": yeni[0]["m"]}

func _sirala(m: String, sure: float, ic: String, hal: String) -> void:
	veri["siradaki"] = m
	veri["kalan"] = sure
	veri["bekleyen_ic"] = ic
	veri["bekleyen_hal"] = hal

func okundu() -> void:
	veri["okundu"] = true
	veri["gecmis"].append(["K", veri["kagit"]])
	var s: int = veri["sira"]
	if veri["hal"] == "soruldu" and _tab["sira"][s].get("olay", false):
		veri["olay"] = true
		veri["kalan"] = 25.0
		veri["hal"] = "sayim"
	elif veri["hal"] == "cevaplandi" and veri["siradaki"] == "":
		var n: int = veri["sonraki"]
		if n >= 0 and n < _tab["sira"].size():
			veri["sira"] = n
			veri["sonraki"] = -1
			_sirala(_tab["sira"][n]["kagit"], randf_range(45.0, 75.0), _tab["sira"][n]["ic"], "soruldu")
		else:
			var kalan: Array = _tab["kendi"].filter(func(x: String) -> bool: return x not in veri["kullanilan"])
			if not kalan.is_empty() and not veri["silindi"]:
				veri["kullanilan"].append(kalan[0])
				_sirala(kalan[0], randf_range(200.0, 320.0), "", "cevaplandi")
	kaydet()

func uyudu() -> void:
	veri["kalan"] = minf(veri["kalan"], 6.0)

# --- komşunun hareketi
func _evreye(e: String) -> void:
	evre = e
	_et = 0.0
	_c["posta"] = e if e in ["git", "yok", "gel", "as"] else ""

func perde_kapali() -> bool:
	return k.acik.get("d_perde", false)

func _process(dt: float) -> void:
	_c["kirp"] = 0.0
	for id: String in ["x_durbun", "x_kagitlar", "x_kagidim"]:
		(d.etkilesimler[id] as Etkilesim).visible = not perde_kapali() and (id == "x_durbun" or not k.pencere_acik)
	var kg := (_karsi.get_node("Kagit") as MeshInstance3D).material_override as StandardMaterial3D
	kg.emission_energy_multiplier = 0.05 + 0.34 * _c["isik"] * (1.0 - _c["titrek"])
	if bakiyor:
		_bak(dt)
	if not isle or not d.karsi.is_visible_in_tree():
		return
	ilerle(dt)
	if not _haber and veri["kagit"] != "" and not veri["okundu"] and not perde_kapali():
		var o := d.oyuncu
		if o.global_position.z < 0.6 and -o.kamera.global_basis.z.z < -0.75 and not (o.kilitli or Arayuz.soz() or k.yer != "" or yaziyor):
			_haber = true
			if veri["gecmis"].is_empty():
				k.soyle("kk_ilk")
			else:
				k.hatirlat("Karşı camda yeni bir kâğıt var", 4.0)

func ilerle(dt: float) -> void:
	_et += dt
	match evre:
		"": # sırası gelince kâğıdı yazmaya gider; perde kapalıyken bekler
			if veri["olay"]:
				veri["kalan"] -= dt
				if veri["kalan"] <= 0.0:
					_evreye("sayim")
					_perde_t = 0.0
					d.karsi.ziyaret()
				return
			if veri["siradaki"] == "" and veri["kagit"] == "" and veri["hal"] == "bekler":
				_sirala(_tab["sira"][0]["kagit"], veri["kalan"], _tab["sira"][0]["ic"], "soruldu")
			if veri["siradaki"] != "" and not perde_kapali():
				veri["kalan"] -= dt
				if veri["kalan"] <= 0.0:
					_evreye("git")
		"oku": # bizim kâğıdı okur, sonra yazmaya gider
			if _et > 5.0:
				_evreye("git")
		"git":
			if _et > 5.0:
				_evreye("yok")
		"yok":
			if veri["silindi"] and not veri.get("geri", false):
				return
			veri["kalan"] -= dt
			if veri["kalan"] <= 0.0 and veri["siradaki"] != "" and not perde_kapali():
				if veri["silindi"]:
					veri["silindi"] = false
					veri["geri"] = false
				_c["hedef"] = _c["guc"]
				_evreye("gel")
		"gel":
			if _et > 5.0:
				_evreye("as")
		"as":
			if _et > 1.0 and veri["siradaki"] != "":
				_as_karsi(veri["siradaki"], veri["bekleyen_ic"], veri["bekleyen_hal"])
			if _et > 2.2: # lambasını iki kez kırpar
				_c["kirp"] = 0.85 if fmod(_et - 2.2, 0.5) < 0.22 else 0.0
			if _et > 3.2:
				_evreye("")
		"sayim":
			_sayim(dt)

func _as_karsi(m: String, ic: String, hal: String) -> void:
	veri["kagit"] = m
	veri["okundu"] = false
	veri["ic"] = ic
	veri["hal"] = hal
	veri["siradaki"] = ""
	_haber = false
	_kagit_yaz(_karsi, m, BOY, _yt)
	kaydet()

## Sayım: sahanlıkta ayak sesi değil ışık yürür, sonra odada ikinci biri belirir. Perdemiz açıksa bir tanık vardır.
func _sayim(dt: float) -> void:
	if _et < 2.0:
		return
	if veri["kagit"] != "" and _et < 4.0:
		veri["kagit"] = ""
		_karsi.visible = false
		kaydet()
	var x := 2.4
	if _et > 17.0 and _et < 21.5:
		x = 2.4 - (_et - 17.0) * 0.62
	elif _et >= 21.5 and _et < 33.0:
		x = -0.39
	elif _et >= 33.0:
		x = -0.39 + (_et - 33.0) * 0.62
	var yuruyor := (_et > 17.0 and _et < 21.5) or _et >= 33.0
	_c["b"] = Vector4(x, 0.95, 16 + int(_et * 5.6) % 8 if yuruyor else 13, (-1.0 if _et < 21.5 else 1.0) if yuruyor else 1.0) if _et > 17.0 and x < 2.4 else Vector4(0, 1.5, 0, 0)
	if _et > 21.5 and _et < 31.0:
		_perde_t += dt if not perde_kapali() else 0.0
		_c["kirp"] = 0.6 if fmod(_et * 7.0, 1.0) > 0.6 and fmod(_et, 3.0) < 0.7 else 0.0
	if _et > 31.0 and veri["olay"]:
		veri["olay"] = false
		veri["sonraki"] = -1
		if _perde_t > 6.0:
			_sirala(_tab["sayim"]["tanikli" if veri["tanik"] else "taniksiz"], 12.0, "kk_kaldi", "cevaplandi")
		else:
			veri["silindi"] = true
			_as_karsi(_tab["sayim"]["silindi"], "kk_silindi", "cevaplandi")
		kaydet()
	if veri["silindi"] and _et > 33.0:
		_c["hedef"] = 0.0
		_c["posta"] = "yok"
	if _et > 38.0:
		_c["b"] = Vector4(0, 1.5, 0, 0)
		_evreye("yok" if veri["silindi"] else "")

func _bak(dt: float) -> void:
	var o := d.oyuncu.kamera
	if veri["kagit"] == "" or veri["okundu"] or o.fov > 14.0:
		return
	var a := rad_to_deg((-o.global_basis.z).angle_to(_karsi.global_position - o.global_position))
	_oku_t = _oku_t + dt if a < 2.6 else 0.0
	if _oku_t > 1.4:
		_oku_t = 0.0
		okundu()

func _input(o: InputEvent) -> void:
	if not yaziyor:
		return
	if o.is_action_pressed("duraklat"):
		get_viewport().set_input_as_handled()
		yazmayi_birak()
	elif o is InputEventKey and o.pressed and o.physical_keycode in [KEY_ENTER, KEY_KP_ENTER] and o.ctrl_pressed:
		get_viewport().set_input_as_handled()
		as_()

func _exit_tree() -> void:
	if yaziyor:
		yazmayi_birak()
