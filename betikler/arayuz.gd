extends CanvasLayer
## Bütün ekran öğeleri: ipucu, diyalog, altyazı, defter, harita, duraklatma. Otomatik yüklenir: Arayuz

signal goruldu(dugum: String)          ## bir düğümün bütün satırları okundu
signal _ilerledi
signal _secildi(i: int)
signal _kanit_secildi(id: String)
signal _bulmaca_bitti(sonuc: String)

const VURGU := Color("e0683f")
const YAZI := Color("e9e3d6")
const MUREKKEP := Color("2a2430")
const SOLUK := Color("a39d94")
const RUH_ADI := {"sakin": "", "urkek": "tedirgin", "kizgin": "öfkeli", "kirgin": "kırgın", "yumusak": "yumuşadı"}
const RUH_BOGUK := {"sakin": 0.0, "urkek": 0.42, "kizgin": 0.30, "kirgin": 0.62, "yumusak": 0.0}
const SAYI := ["sıfır", "bir", "iki", "üç", "dört", "beş", "altı"]
const KISILER := {"deniz": ["Deniz", "e9e3d6"], "ic": ["", "c9c2b4"], "ece": ["Ece", "e8795f"], "kadir": ["Kadir", "d9bd6a"], "riza": ["Rıza Usta", "9fb0b8"], "selim": ["Selim", "9dbb9c"],
	"nur": ["Nur", "e6e4dd"], "nuri": ["Çorbacı Nuri", "d99a5a"], "fitil": ["Fitil", "ffc56e"], "sevda": ["Sevda, telefonda", "b9a3c9"], "bekleyen": ["Dört numara", "b8a878"], "leyla": ["Leyla", "f0b45c"], "sema": ["Sema", "e6e4dd"],
	"mukerrem": ["Mükerrem Hanım", "e0a08c"], "rauf": ["Rauf Bey", "a9c0d6"], "cevdet": ["Cevdet", "b4cf94"], "virjin": ["Madam Virjin", "d9a6c2"], "sukru": ["Şükrü, uykusunda", "aeb6da"], "halil": ["Çaycı Halil", "e09a78"], "muhsin": ["Muhsin Bey", "d6c78e"], "yolcu": ["Yolcu", "d6b87a"], "hidir": ["Kestaneci Hıdır", "ff9a5e"], "kapi": ["Kapı 34", "b8a888"], "kapi11": ["Kapı 11", "aeb6da"], "kapi12": ["Kapı 12", "d9a6c2"], "kapi13": ["Kapı 13", "c9bc96"], "takunyali": ["Takunyalı", "9cc0b8"]}

var oyuncu: Oyuncu
var diyalogda := false
var akiyor := false                     ## yalnız iç ses: alt yazı akar, oyuncu serbesttir
var _akan := ""                         ## akan sözün ilk düğümü
var _saf := false                       ## bu konuşmada iç sesten başka bir şey yok
var _kesik := false                     ## yarıda kesildi: kalan satırlar geçilir, etkileri yine işler
var _parcalar: Array = []               ## alt yazının sıradaki parçaları: [metin, süre]
var _parca_t := -1.0                    ## parçanın kalan süresi; eksiyse akan satır yok
var _dublaj := AudioStreamPlayer.new()  ## iç sesin kaydı varsa satır onun süresince kalır
var _solma: Tween
var icses_yolu := "res://sesler/icses/%s.%s"
var _bekliyor := false                  ## söz bitti, göz okunan yazıda
var _iptal := false
var otomatik: Callable = Callable()     ## test: func(dugum, secenekler) -> int
var _ortu := ColorRect.new()
var _nokta := Label.new()
var _ipucu := Label.new()
var _bildirimler := VBoxContainer.new()
var _panel := PanelContainer.new()
var _tutanak := PanelContainer.new()
var _kagit: Kagit
var _etiket := PanelContainer.new()
var _etiket_kagit: Kagit
var _pul := Pul.new()
var _tarife := Label.new()
var _gorunum: Dictionary = {}
var _uzat_tw: Tween
var _ad := Label.new()
var _metin := RichTextLabel.new()
var _secenekler := VBoxContainer.new()
var _devam := Label.new()
var _pencere: Control = null
var _pencere_ad := ""
var _yaziliyor := false
var _yazi_t := 0.0
var _blip := 0.0
var _kim := ""
var _ruh := "sakin"
var _konusma := Konusma.new()
var _dur := 0.0          ## noktalama durağı
var _alt_konusma := Konusma.new()
var _alt_i := 0.0
var _alt_n := 0
var _alt_leyla := Label.new()
var _alt_deniz := Label.new()
var _sinema_ust := ColorRect.new()
var _sinema_alt := ColorRect.new()
var _baslik := VBoxContainer.new()
var sahne_gecilebilir: Callable = Callable()
var _onceki_fare := Input.MOUSE_MODE_VISIBLE
var _karart_tw: Tween
var _tema := Theme.new()
var _yazitipleri: Dictionary[String, SystemFont] = {}

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	var kok := Control.new()
	kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tema.default_font = _font(["Segoe UI"])
	_tema.default_font_size = 22
	kok.theme = _tema
	add_child(kok)
	for b: ColorRect in [_sinema_ust, _sinema_alt]:
		b.color = Color.BLACK
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.visible = false
		kok.add_child(b)
	_sinema_ust.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_sinema_alt.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_sinema_ust.offset_bottom = 112
	_sinema_alt.offset_top = -150
	_yazi(_nokta, "•", 22, Color(YAZI, 0.6))
	kok.add_child(_nokta)
	_nokta.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_yazi(_ipucu, "", 24, YAZI)
	_ipucu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kok.add_child(_ipucu)
	_ipucu.anchor_left = 0.5
	_ipucu.anchor_right = 0.5
	_ipucu.anchor_top = 0.57
	_ipucu.offset_left = -400
	_ipucu.offset_right = 400
	kok.add_child(_bildirimler)
	_bildirimler.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_bildirimler.offset_left = -640
	_bildirimler.offset_right = -40
	_bildirimler.offset_top = 36
	_diyalog_kur(kok)
	_dublaj.bus = "Dublaj"
	add_child(_dublaj)
	_ortu.color = Color.BLACK
	_ortu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ortu.set_anchors_preset(Control.PRESET_FULL_RECT)
	kok.add_child(_ortu)
	_altyazi_kur(kok) # karanlıkta konuşulan replikler örtünün üstünde kalsın
	kok.add_child(_baslik)
	_baslik.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_baslik.alignment = BoxContainer.ALIGNMENT_CENTER
	_baslik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ortu.modulate.a = 0.0
	oynanis_goster(false)

func _font(adlar: Array, egik := false, kalin := 400) -> SystemFont:
	# aynı yazı tipi bir kez yüklenir; kullanan yazı dururken silinmesin
	var anahtar := "%s|%s|%d" % [adlar, egik, kalin]
	if not _yazitipleri.has(anahtar):
		var f := SystemFont.new()
		f.font_names = PackedStringArray(adlar + ["Segoe UI", "Arial"])
		f.font_italic = egik
		f.font_weight = kalin
		_yazitipleri[anahtar] = f
	return _yazitipleri[anahtar]

func _yazi(l: Label, m: String, boy: int, renk := YAZI, adlar := ["Segoe UI"], egik := false) -> Label:
	l.text = m
	l.add_theme_font_override("font", _font(adlar, egik))
	l.add_theme_font_size_override("font_size", boy)
	l.add_theme_color_override("font_color", renk)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func stil(z: Color, kenar := Color.TRANSPARENT, kal := 0, ic := 18.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = z
	s.border_color = kenar
	s.set_border_width_all(kal)
	s.set_content_margin_all(ic)
	s.set_corner_radius_all(3)
	return s

func dugme(m: String, boy := 24) -> Button:
	var b := Button.new()
	b.text = m
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", boy)
	b.add_theme_stylebox_override("normal", stil(Color(1, 1, 1, 0.05), Color.TRANSPARENT, 2, 11))
	b.add_theme_stylebox_override("hover", stil(Color(VURGU, 0.25), Color.TRANSPARENT, 2, 11))
	b.add_theme_stylebox_override("pressed", stil(Color(VURGU, 0.4), Color.TRANSPARENT, 2, 11))
	b.add_theme_stylebox_override("focus", stil(Color.TRANSPARENT, Color(YAZI, 0.7), 2, 11))
	b.add_theme_stylebox_override("disabled", stil(Color(1, 1, 1, 0.02), Color.TRANSPARENT, 2, 11))
	b.add_theme_color_override("font_color", YAZI)
	b.add_theme_color_override("font_disabled_color", Color(SOLUK, 0.5))
	b.mouse_entered.connect(func() -> void: if not b.disabled: Ses.efekt("tik", -18))
	b.pressed.connect(func() -> void: Ses.efekt("sec", -10))
	return b

func mesgul() -> bool:
	return diyalogda or _pencere != null or Oyun.geciste or (akiyor and otomatik.is_valid())

## Söz sürüyor mu: oyuncuyu bağlayan konuşma ya da serbestken akan iç ses.
func soz() -> bool:
	return mesgul() or akiyor

func oynanis_goster(g: bool) -> void:
	_nokta.visible = g
	_ipucu.visible = g

func ipucu(e: Etkilesim) -> void:
	_ipucu.text = "" if e == null else "[E]  " + e.eylem + (": " + e.etiket if e.etiket != "" else "")
	_nokta.add_theme_color_override("font_color", VURGU if e else Color(YAZI, 0.6))

func bildir(m: String) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", stil(Color.TRANSPARENT, Color.TRANSPARENT, 0, 14))
	p.size_flags_horizontal = Control.SIZE_SHRINK_END
	Kagit.ser(p, {"renk": Color("cfc5aa"), "yirtik": 5.0, "kir": 20.0, "tohum": float(m.hash() % 50)})
	var y := _yazi(Label.new(), m, 22, MUREKKEP)
	y.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	p.add_child(y)
	_bildirimler.add_child(p)
	p.modulate.a = 0
	var t := create_tween()
	t.tween_property(p, "modulate:a", 1.0, 0.3)
	t.tween_interval(3.6)
	t.tween_property(p, "modulate:a", 0.0, 0.7)
	t.tween_callback(p.queue_free)

func karart(koyu: bool, sure := 0.9) -> void:
	if _karart_tw:
		_karart_tw.kill()
	_karart_tw = create_tween()
	_karart_tw.tween_property(_ortu, "modulate:a", 1.0 if koyu else 0.0, sure)
	await get_tree().create_timer(sure + 0.02).timeout

func ortu_ayarla(a: float) -> void:
	if _karart_tw:
		_karart_tw.kill()
	_ortu.modulate.a = a

# --- başlık kartı
func baslik(ust: String, alt: String, sure: float, boy := 92) -> void:
	for c in _baslik.get_children():
		c.queue_free()
	var a := _yazi(Label.new(), ust, boy, YAZI, ["Bahnschrift"])
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var b := _yazi(Label.new(), alt, 34, SOLUK, ["Constantia", "Georgia"], true)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_baslik.add_child(a)
	_baslik.add_child(b)
	_baslik.modulate.a = 0
	b.modulate.a = 0
	var t := create_tween()
	t.tween_property(_baslik, "modulate:a", 1.0, 1.1)
	t.tween_property(b, "modulate:a", 1.0, 1.0)
	t.tween_interval(maxf(sure - 3.2, 0.1))
	t.tween_property(_baslik, "modulate:a", 0.0, 1.1)
	await get_tree().create_timer(sure).timeout

func basligi_sil() -> void:
	for c in _baslik.get_children():
		c.queue_free()

# --- sinematik altyazı: Leyla ortada, sıcak ve süslü; Deniz solda, düz ve daktilo gibi
func _altyazi_kur(kok: Control) -> void:
	_yazi(_alt_leyla, "", 35, Color("f3bf6b"), ["Constantia", "Georgia"], true)
	_alt_leyla.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_alt_leyla.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_yazi(_alt_deniz, "", 32, Color("f1ede4"), ["Consolas", "Courier New"])
	_alt_deniz.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for l: Label in [_alt_leyla, _alt_deniz]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		kok.add_child(l)
		l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		l.offset_top = -146
		l.offset_bottom = -14
		l.offset_left = 300
		l.offset_right = -300
	_alt_deniz.offset_left = 220

func sinema(acik: bool) -> void:
	_sinema_ust.visible = acik
	_sinema_alt.visible = acik
	if not acik:
		altyazi("", "")
		sahne_gecilebilir = Callable()

func altyazi(kim: String, metin: String) -> void:
	metin = KarakterDeposu.isle(metin)
	_alt_leyla.text = "“%s”" % metin if kim == "leyla" else ""
	_alt_deniz.text = metin if kim != "leyla" else ""
	if kim != "leyla" and kim != "":
		_alt_deniz.add_theme_color_override("font_color", Color(KISILER[kim][1]) if kim not in ["deniz", "ic"] else Color("f1ede4"))
		if kim not in ["deniz", "ic"]:
			_alt_deniz.text = "%s:  %s" % [KISILER[kim][0], metin]
			metin = _alt_deniz.text
	_alt_deniz.visible_characters = 0 if kim != "leyla" else -1
	for l: Label in [_alt_leyla, _alt_deniz]:
		l.modulate.a = 1.0
	_alt_konusma.basla(kim, metin if kim != "ic" else "", "sakin", -5.0)
	_alt_i = 0.0
	_alt_n = 0
	if metin != "":
		var t := create_tween().bind_node(self)
		if kim == "leyla":
			_alt_leyla.modulate.a = 0
			t.tween_property(_alt_leyla, "modulate:a", 1.0, 0.5)
		else:
			t.tween_property(_alt_deniz, "visible_characters", metin.length(), metin.length() * 0.034)

func altyaziyi_boz(metin: String) -> void:
	_alt_leyla.text = metin

# --- diyalog
func _diyalog_kur(kok: Control) -> void:
	_gorunum = JSON.parse_string(FileAccess.get_file_as_string("res://veri/diyalog.json"))
	_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	kok.add_child(_panel)
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 1
	_panel.anchor_bottom = 1
	_panel.offset_left = -640
	_panel.offset_right = 640
	_panel.offset_bottom = -44
	_panel.offset_top = -200
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var dis := VBoxContainer.new()
	dis.add_theme_constant_override("separation", 12)
	_panel.add_child(dis)
	# konuşmanın yazıldığı tutanak
	dis.add_child(_tutanak)
	_kagit = Kagit.ser(_tutanak)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_tutanak.add_child(v)
	_metin.bbcode_enabled = true
	_metin.fit_content = true
	_metin.scroll_active = false
	_metin.clip_contents = false # ilk satırda Ü ve İ noktaları kırpılmasın
	_metin.custom_minimum_size.y = 88
	_metin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_metin)
	var alt := HBoxContainer.new()
	v.add_child(alt)
	_yazi(_tarife, "", 17, MUREKKEP, ["Consolas", "Courier New"])
	_tarife.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alt.add_child(_tarife)
	_yazi(_devam, "Boşluk ya da tıkla  ▸", 17, SOLUK)
	alt.add_child(_devam)
	for l: Label in [_tarife, _devam, _ad]:
		l.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	# pul ve isim etiketi kâğıdın üstüne yapıştırılmıştır
	var ust := Node2D.new()
	_tutanak.add_child(ust)
	ust.add_child(_pul)
	_pul.position = Vector2(32, 26)
	_yazi(_ad, "", 24, MUREKKEP, ["Bahnschrift"])
	_ad.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	var es := StyleBoxEmpty.new()
	es.content_margin_left = 20
	es.content_margin_right = 24
	es.content_margin_top = 5
	es.content_margin_bottom = 5
	_etiket.add_theme_stylebox_override("panel", es)
	_etiket.add_child(_ad)
	_etiket_kagit = Kagit.ser(_etiket, {"yirtik": 3.0, "leke": 0.2, "kir": 9.0, "tohum": 3.0})
	_etiket.position = Vector2(166, -24)
	_etiket.rotation_degrees = -1.3
	ust.add_child(_etiket)
	_secenekler.add_theme_constant_override("separation", 7)
	dis.add_child(_secenekler)
	_panel.visible = false

## Kâğıdı, pulu ve mürekkebi konuşana göre değiştirir.
func _giydir(kim: String) -> void:
	var g: Dictionary = _gorunum.get(kim, _gorunum["deniz"])
	var kurum: bool = g.get("kurum", false)
	var ks := StyleBoxEmpty.new()
	ks.content_margin_left = 96 if kurum else 176
	ks.content_margin_right = 96 if kurum else 52
	ks.content_margin_top = 40
	ks.content_margin_bottom = 24
	_tutanak.add_theme_stylebox_override("panel", ks)
	_metin.custom_minimum_size.x = 1280 - ks.content_margin_left - ks.content_margin_right
	_metin.size.x = _metin.custom_minimum_size.x
	_pul.visible = not kurum
	_etiket.visible = not kurum
	var f := _font(["Constantia", "Georgia"], kurum)
	_metin.add_theme_font_override("normal_font", f)
	_metin.add_theme_font_size_override("normal_font_size", 29)
	_metin.custom_minimum_size.y = 40 if kurum else 88
	_metin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if kurum else HORIZONTAL_ALIGNMENT_LEFT
	(_tarife.get_parent() as Control).visible = not kurum
	_metin.add_theme_color_override("default_color", Color("e2dccd") if kurum else MUREKKEP)
	_tarife.add_theme_color_override("font_color", Color("a39d94") if kurum else MUREKKEP)
	_devam.add_theme_color_override("font_color", Color("a39d94") if kurum else Color(MUREKKEP, 0.80))
	_kagit.ayarla({"tur": 1 if kurum else 0, "renk": Color(g.get("kagit", "cfc5aa")), "leke": g.get("leke", 0.5), "yirtik": g.get("yirtik", 8.0), "yanik": g.get("yanik", 0.0),
		"cizgi": 30.0 if g.get("cizgi", false) else 0.0, "cizgi_y": 90.0, "tohum": float(kim.hash() % 97)})
	if not kurum:
		_ad.text = (KarakterDeposu.ad if kim == "deniz" else String(g["ad"])) + (", " + RUH_ADI[_ruh] if RUH_ADI[_ruh] != "" else "")
		_etiket.reset_size()
		_etiket_kagit.ayarla({"renk": Color(KISILER[kim][1])})
		_pul.kur(g["pul"], Color(g["zemin"]), g["deger"], _ruh)

## Söz sayacı: konuşmak soluk harcar, makine sayar.
func _tarife_yaz(oran: float) -> void:
	var g: Dictionary = _gorunum.get(_kim, _gorunum["deniz"])
	if g.has("not"):
		_tarife.text = g["not"]
		return
	var soz := _metin.get_parsed_text()
	soz = soz.left(int(ceilf(soz.length() * oran)))
	_tarife.text = g["tarife"] % maxi(1, ceili(soz.split(" ", false).size() * float(g["carpan"])))

func diyalog(id: String, kaynak: Node3D = null) -> void:
	if diyalogda or (akiyor and _akan == id):
		return
	akisi_kes()
	var kisi := kaynak as Kisi
	_saf = kisi == null and _saf_mi(id)
	if _saf and oyuncu_var() and not (kaynak is Etkilesim and (kaynak as Etkilesim).egil_yer != null) and not Oyun.bolum["dugumler"][id].get("dur", false):
		akiyor = true
		_akan = id
	else:
		diyalogda = true
		ipucu(null)
		oynanis_goster(false)
		if not _saf: # iç seste tıklanacak bir şey yok, imleç çıkmaz
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if diyalogda and oyuncu and kaynak:
		oyuncu.bak(kisi.bas_konumu() if kisi else null)
		var e := kaynak as Etkilesim
		if e and e.egil_yer != null:
			oyuncu.bak(e.egil_hedef)
			oyuncu.egil(e.egil_yer)
	while id != "":
		var d: Dictionary = Oyun.bolum["dugumler"][id]
		var sapma := _dal(d.get("dal", []))
		if sapma != "":
			id = sapma
			continue
		var satirlar: Array = d.get("satir", [])
		for no in satirlar.size():
			if _kesik:
				break
			var s: Array = satirlar[no]
			if kisi:
				kisi.konusuyor = s[0] not in ["deniz", "ic"]
			var r: String = s[2] if s.size() > 2 else Oyun.ruh.get(s[0], "sakin")
			if kisi and kisi.konusuyor:
				kisi.ruhlan(r)
			await _satir(s[0], s[1].replace("{soru}", SAYI[clampi(int(Oyun.sabir.get("nur", 0)), 0, 6)]), r, "%s_%d" % [id, no])
			if _iptal:
				return
		goruldu.emit(id)
		if kisi:
			kisi.konusuyor = false
		Oyun.etki(d.get("etki", []))
		var yeni: String = _dal(d.get("dal_sonra", []))
		if yeni == "":
			yeni = d.get("git", "")
		if d.has("sec"):
			if d.has("soru"): # seçeneklerin üstündeki kısa başlık; tıklama beklemez
				_kim = "ic"
				_ruh = "sakin"
				_giydir("ic")
				_metin.text = d["soru"]
			yeni = await _sec(id, d["sec"])
			if _iptal:
				return
		elif d.has("bulmaca"):
			var sonuc: String = await _bulmaca(d["bulmaca"])
			if _iptal:
				return
			yeni = d["sonuc"].get(sonuc, d["sonuc"].get("*", "") if sonuc != "birak" else "")
		id = yeni
	if _kaynak_okunur(kaynak) and diyalogda and not _kesik and not otomatik.is_valid():
		_kapat() # yazı sürer: Deniz kıpırdayana kadar gözü orada kalır
		_bekliyor = true
		await _ilerledi
		_bekliyor = false
		if _iptal:
			return
	Ses.gerilim(0.0)
	if akiyor:
		akiyor = false
		_akan = ""
		_kapat()
		if not Oyun.geciste and Oyun.bolum["mekanlar"].has(Oyun.mekan):
			Oyun.kaydet()
		return
	if _saf:
		_kapat()
	else:
		_panel.visible = false
	diyalogda = false
	if oyuncu and is_instance_valid(oyuncu):
		oyuncu.bak(null)
		oyuncu.egil(null)
	if Oyun.geciste:
		return
	oynanis_goster(true)
	if Oyun.bolum["mekanlar"].has(Oyun.mekan):
		Oyun.kaydet()
	if _pencere == null and not get_tree().paused:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _dal(liste: Array) -> String:
	for d: Array in liste:
		if Oyun.kosul(d[0]):
			return d[1]
	return ""

## Düğümden ulaşılan her şey iç ses mi? Seçim, bulmaca ya da olay varsa konuşma oyuncuyu bekletir.
func _saf_mi(id: String) -> bool:
	var sira: Array[String] = [id]
	var i := 0
	while i < sira.size():
		var d: Dictionary = Oyun.bolum["dugumler"].get(sira[i], {})
		i += 1
		if d.has("sec") or d.has("bulmaca"):
			return false
		for s: Array in d.get("satir", []):
			if s[0] != "ic":
				return false
		var e: Variant = d.get("etki", [])
		for x: String in (e if e is Array else [e]):
			if x.get_slice(":", 0) in ["olay", "git", "dosya"]:
				return false
		for q: Array in d.get("dal", []) + d.get("dal_sonra", []) + [["", d.get("git", "")]]:
			if q[1] != "" and q[1] not in sira:
				sira.append(q[1])
	return true

func _kaynak_okunur(k: Node3D) -> bool:
	return is_instance_valid(k) and k is Etkilesim and (k as Etkilesim).okunur

## Akan iç sesi hemen bitirir; söylenmeyen satırların etkileri de işler.
func akisi_kes() -> void:
	if not akiyor:
		return
	_kesik = true
	_ilerledi.emit()
	_kesik = false

## Eğilip bakarken yürümek isteyen beklemez: göz döner, söz sürer.
func _serbest_birak() -> void:
	if _bekliyor:
		_ilerledi.emit()
		return
	diyalogda = false
	akiyor = true
	oyuncu.bak(null)
	oyuncu.egil(null)
	oynanis_goster(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

## Alt yazıyı söndürür.
func _kapat() -> void:
	_parca_t = -1.0
	_dublaj.stop()
	if otomatik.is_valid() or not _panel.visible:
		_panel.visible = false
		return
	if _uzat_tw:
		_uzat_tw.kill()
	_solma = create_tween()
	_solma.tween_property(_tutanak, "modulate:a", 0.0, 0.30)
	_solma.tween_callback(func() -> void:
		_panel.visible = false
		_tutanak.modulate.a = 1.0)

func _solmayi_durdur() -> bool:
	if _solma == null or not _solma.is_running():
		return false
	_solma.kill()
	_tutanak.modulate.a = 1.0
	return true

## Uzun sözü cümle sonlarından böler; her parça okunacak kadar, kaydı varsa söylendiği kadar kalır.
func _parcala(metin: String, ses: float) -> Array:
	var cumle: Array[String] = []
	var bas := 0
	for i in metin.length():
		if metin[i] in ".?!…:;" and i + 1 < metin.length() and metin[i + 1] == " " and not (metin[i] == "." and i > 0 and metin[i - 1].is_valid_int()):
			cumle.append(metin.substr(bas, i + 1 - bas).strip_edges())
			bas = i + 1
	cumle.append(metin.substr(bas).strip_edges())
	var p: Array[String] = []
	for c in cumle:
		if not p.is_empty() and p[-1].length() + c.length() < (76 if p[-1].length() > 15 else 115): # "Bir yıl." tek başına görünüp kaybolmaz
			p[-1] += " " + c
		elif c != "":
			p.append(c)
	var hepsi := 0.0
	for c in p:
		hepsi += c.length()
	return p.map(func(c: String) -> Array:
		return [c, (ses + 0.35) * c.length() / hepsi if ses > 0.0 else maxf(1.9, 1.0 + c.length() * 0.060) / float(Oyun.ayar["altyazi"])])

## Kaydı olan satır: sesler/icses/<düğüm>_<satır>.ogg (ya da mp3, wav).
func _kayit(yol: String, isim_var: bool) -> AudioStream:
	if yol == "" or (isim_var and KarakterDeposu.ad != "Deniz"): # kayıtta başka ad söylenir
		return null
	for u: String in ["ogg", "mp3", "wav"]:
		var y := icses_yolu % [yol, u]
		if ResourceLoader.exists(y):
			return load(y)
	return null

## Tek satıra sığmayan parçayı ortasından böler; alt satıra tek kelime düşmez.
func _ortala(m: String) -> String:
	if m.length() <= 78:
		return m
	var orta := m.length() / 2
	for k in orta:
		for i: int in [orta + k, orta - k]:
			if m[i] == " ":
				return m.left(i) + "\n" + m.substr(i + 1)
	return m

func _parca_goster() -> void:
	var p: Array = _parcalar.pop_front()
	_metin.text = _ortala(p[0])
	_metin.visible_characters = -1
	_parca_t = p[1]
	_panel_yerles()
	if not otomatik.is_valid():
		_metin.modulate.a = 0.0
		_metin.create_tween().tween_property(_metin, "modulate:a", 1.0, 0.22)

## İç ses satırı: yazılmaz, tıklama beklemez; alt yazı gibi gelir geçer.
func _ic_satir(metin: String, yol: String) -> void:
	var ham := metin
	metin = KarakterDeposu.isle(metin)
	var yeni := _solmayi_durdur() or _kim != "ic" or not _panel.visible
	_kim = "ic"
	_ruh = "sakin"
	_yaziliyor = false
	_konusma.basla("", "", "sakin")
	_giydir("ic")
	_temizle(_secenekler)
	_devam.visible = false
	_panel.visible = true
	var s := _kayit(yol, ham != metin)
	_dublaj.stop()
	if s and not otomatik.is_valid():
		_dublaj.stream = s
		_dublaj.play()
	_parcalar = _parcala(metin, s.get_length() if s else 0.0)
	_parca_goster()
	if yeni:
		_kagidi_uzat()
	if otomatik.is_valid():
		await get_tree().process_frame
		_parca_t = -1.0
		return
	await _ilerledi
	_parca_t = -1.0

## Pencere açıkken ya da oyun duraklatılmışken söz de bekler.
func _akisi_isle(d: float) -> void:
	var dur := get_tree().paused or _pencere != null
	_dublaj.stream_paused = dur
	if akiyor or _saf:
		_panel.modulate.a = 0.0 if dur else 1.0
	if dur or otomatik.is_valid():
		return
	if diyalogda and _saf and oyuncu_var():
		for a: String in ["ileri", "geri", "sol", "sag"]:
			if Input.is_action_just_pressed(a):
				_serbest_birak()
				break
	if _parca_t < 0.0:
		return
	_parca_t -= d
	if _parca_t <= 0.0:
		if _parcalar.is_empty():
			_parca_t = -1.0
			_ilerledi.emit()
		else:
			_parca_goster()

func _satir(kim: String, metin: String, r := "sakin", yol := "") -> void:
	if kim == "ic":
		await _ic_satir(metin, yol)
		return
	metin = KarakterDeposu.isle(metin)
	_metin.modulate.a = 1.0
	var yeni_ses := _solmayi_durdur() or kim != _kim or not _panel.visible
	_kim = kim
	_ruh = r
	if kim not in ["ic", "deniz"]:
		Ses.gerilim(RUH_BOGUK[r])
	_giydir(kim)
	_panel.visible = true
	_metin.text = {"urkek": "[shake rate=9 level=5]%s[/shake]", "kizgin": "[shake rate=22 level=9]%s[/shake]"}.get(r, "%s") % metin
	_metin.visible_characters = 0
	_konusma.basla("" if kim == "ic" else kim, metin, r)
	_dur = 0.0
	_yazi_t = 0.0
	_yaziliyor = true
	_pul.konusuyor = true
	_devam.modulate.a = 0.0
	_tarife_yaz(0.0)
	_temizle(_secenekler)
	_devam.visible = true
	_panel_yerles()
	if yeni_ses:
		_kagidi_uzat()
	if otomatik.is_valid():
		await get_tree().process_frame
		_yaziliyor = false
		return
	await _ilerledi

## Yeni konuşan, kâğıdını alttan uzatır.
func _kagidi_uzat() -> void:
	if _uzat_tw:
		_uzat_tw.kill()
	if _kim != "ic":
		Ses.efekt("kagit", -24, randf_range(1.15, 1.4))
	_tutanak.pivot_offset = Vector2(640, 200)
	_tutanak.modulate.a = 0.0
	_tutanak.rotation_degrees = 0.0 if _kim == "ic" else randf_range(-1.4, 1.4)
	_tutanak.scale = Vector2.ONE * (1.0 if _kim == "ic" else 0.965)
	_uzat_tw = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_uzat_tw.tween_property(_tutanak, "modulate:a", 1.0, 0.16)
	_uzat_tw.tween_property(_tutanak, "rotation_degrees", 0.0, 0.26)
	_uzat_tw.tween_property(_tutanak, "scale", Vector2.ONE, 0.26)

func _panel_yerles() -> void:
	_panel.custom_minimum_size.x = 1280
	_panel.offset_left = -640
	_panel.offset_right = 640
	var alt := 104.0 if _kim == "ic" and _secenekler.get_child_count() == 0 else 44.0 # tuş hatırlatması alt yazının altında kalır
	_panel.offset_bottom = -alt
	_panel.offset_top = -alt - _panel.get_combined_minimum_size().y

func _temizle(k: Node) -> void:
	for c in k.get_children():
		k.remove_child(c)
		c.queue_free()

func _sec(id: String, liste: Array) -> String:
	_solmayi_durdur()
	_temizle(_secenekler)
	_panel.visible = true
	_devam.visible = false
	_yaziliyor = false
	_metin.visible_characters = -1
	_yazi_bitti()
	var acik: Array = []
	for i in liste.size():
		var s: Dictionary = liste[i]
		var iz := "secildi_%s_%d" % [id, i]
		if s.get("bir", false) and Oyun.bayrak.get(iz, false):
			continue
		var olur := Oyun.kosul(s.get("kosul"))
		if not olur and not s.has("kilit"):
			continue
		if s.has("goster") and Oyun.kanitlar.is_empty():
			continue
		acik.append(i if olur else -1)
		var m: String = KarakterDeposu.isle(s["m"])
		if s.get("sert", false):
			m = "Sert çık:  " + m
		elif s.get("yumusak", false):
			m = "Anlayış göster:  " + m
		elif s.get("sus", false):
			m = "Sus.  " + m
		elif s.has("goster"):
			m = "Kanıt göster:  " + m
		var alt: String = s.get("alt", "") if olur else s["kilit"]
		var tur := "kilit" if not olur else ("sert" if s.get("sert", false) else ("kanit" if s.has("goster") else ("yumusak" if s.get("yumusak", false) else ("sus" if s.get("sus", false) else ""))))
		var b := _serit(acik.size(), m + ("\n" + alt if alt != "" else ""), tur)
		b.disabled = not olur
		b.pressed.connect(func() -> void: _secildi.emit(i))
		_secenekler.add_child(b)
	_panel_yerles()
	var i: int
	if otomatik.is_valid():
		await get_tree().process_frame
		i = otomatik.call(id, acik.filter(func(x): return x >= 0))
	else:
		i = await _secildi
		if i < 0:
			return ""
	var s: Dictionary = liste[i]
	if s.get("bir", false):
		Oyun.bayrak["secildi_%s_%d" % [id, i]] = true
	if s.get("sert", false):
		Ses.efekt("sert", -4)
	_temizle(_secenekler)
	Oyun.etki(s.get("etki", []))
	if s.has("goster"):
		var k: String = await _kanit_sec(s["goster"])
		if k == "":
			return id
		return s["goster"].get(k, s["goster"]["*"])
	return s.get("git", "")

## Seçenek: kâğıttan koparılmış şerit. Üstüne gelince öne kayar.
func _serit(no: int, m: String, tur: String) -> Button:
	var b := dugme(m, 24)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size.x = 1200
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_override("font", _font(["Constantia", "Georgia"]))
	for d: String in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		var e: StyleBox = StyleBoxEmpty.new()
		if d == "focus":
			e = stil(Color.TRANSPARENT, Color("b5492a"), 3, 0)
		e.content_margin_left = 78 if d in ["hover", "pressed", "hover_pressed"] else 68
		e.content_margin_right = 26
		e.content_margin_top = 8
		e.content_margin_bottom = 8
		b.add_theme_stylebox_override(d, e)
	var murekkep: Color = {"sert": Color("7a1d12"), "kanit": Color("1f3f5c"), "yumusak": Color("2f4a2c"), "sus": Color("4a4552"), "kilit": Color("2c2723")}.get(tur, MUREKKEP)
	for d: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
		b.add_theme_color_override(d, murekkep)
	var k := Kagit.ser(b, {"renk": Color({"sert": "e0bd9d", "kanit": "c3cbc8", "yumusak": "cdd0ac", "sus": "bdb8b8", "kilit": "a59d8b"}.get(tur, "cfc5aa")), "yirtik": 5.0, "leke": 0.35, "kir": 17.0, "yanik": 0.75 if tur == "sert" else 0.0, "tohum": float(no * 7)})
	var no_ciz := Control.new()
	no_ciz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.tasiyan.add_child(no_ciz)
	var f := _font(["Bahnschrift"])
	no_ciz.draw.connect(func() -> void:
		var o := Vector2(36, 23)
		no_ciz.draw_arc(o, 15, 0.5, 6.5, 28, Color(murekkep, 0.75), 2.4, true)
		no_ciz.draw_string(f, o + Vector2(-15, 7), str(no), HORIZONTAL_ALIGNMENT_CENTER, 30, 20, murekkep))
	if tur != "kilit":
		var kay := func(x: float) -> void:
			var t := b.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			t.tween_property(k.tasiyan, "position:x", x * 10.0, 0.12)
			t.tween_method(func(q: float) -> void: k.m.set_shader_parameter("vurgu", q), 1.0 - x, x, 0.12)
		b.mouse_entered.connect(kay.bind(1.0))
		b.mouse_exited.connect(kay.bind(0.0))
	b.modulate.a = 0.0
	b.create_tween().tween_property(b, "modulate:a", 1.0, 0.14).set_delay(0.035 * no)
	return b

func _kanit_sec(harita: Dictionary) -> String:
	if otomatik.is_valid():
		for k: String in harita:
			if k in Oyun.kanitlar:
				return k
		return Oyun.kanitlar[0]
	_panel.visible = false
	defter(true)
	var k: String = await _kanit_secildi
	_pencereyi_kapat()
	return k

func _process(d: float) -> void:
	_akisi_isle(d)
	if _alt_konusma.metin != "" and not get_tree().paused: # sinematik altyazısı da mırıldanır
		_alt_i += d * 24.0
		_alt_konusma.ilerle(int(_alt_i), _alt_i / 24.0)
	# satır sayısı bir kare geç belli olur; kutu hep içeriği kadar kalsın
	if _panel.visible and absf(_panel.size.y - _panel.get_combined_minimum_size().y) > 0.5:
		_panel_yerles()
	if _yaziliyor and not get_tree().paused:
		if _dur > 0.0:
			_dur -= d
		else:
			var eski := int(_yazi_t)
			_yazi_t += d * Konusma.hiz(_ruh)
			for i in range(eski + 1, int(_yazi_t) + 1):
				_dur = maxf(_dur, Konusma.durak(_konusma.metin, i))
		_metin.visible_characters = int(_yazi_t)
		_konusma.ilerle(int(_yazi_t), Time.get_ticks_msec() * 0.001)
		_blip -= d
		if _blip <= 0 and _yazi_t < _metin.get_total_character_count():
			_blip = 0.085
		if _yazi_t >= _metin.get_total_character_count():
			_yaziliyor = false
			_metin.visible_characters = -1
			_yazi_bitti()
		else:
			_tarife_yaz(_yazi_t / maxf(1.0, _metin.get_total_character_count()))
	elif _panel.visible and _devam.visible:
		_devam.modulate.a = 0.72 + 0.28 * sin(Time.get_ticks_msec() * 0.004)

func _yazi_bitti() -> void:
	_pul.konusuyor = false
	_pul.queue_redraw()
	_tarife_yaz(1.0)

func _input(o: InputEvent) -> void:
	if Oyun.geciste:
		return
	if o.is_action_pressed("duraklat"):
		if _pencere_ad == "kanit":
			_kanit_secildi.emit("")
		elif _pencere_ad == "ad":
			_ad_bitti.emit(false)
		elif _pencere_ad == "bulmaca":
			_bulmaca_bitti.emit("birak")
		elif _pencere_ad == "ayar":
			surdur()
		elif _pencere:
			_pencereyi_kapat()
		elif _pencere == null and (oyuncu_var() or sahne_gecilebilir.is_valid()):
			duraklat()
		get_viewport().set_input_as_handled()
		return
	if o.is_action_pressed("defter") and not get_tree().paused:
		if _pencere_ad == "defter":
			_pencereyi_kapat()
			get_viewport().set_input_as_handled()
		elif not mesgul() and oyuncu_var():
			defter(false)
			get_viewport().set_input_as_handled()
		return
	if akiyor and _pencere == null and o.is_action_pressed("ilerlet") and not o.is_echo():
		get_viewport().set_input_as_handled()
		_ilerledi.emit()
		return
	if diyalogda and _pencere == null and (_panel.visible or _bekliyor):
		var tik: bool = o is InputEventMouseButton and o.pressed and o.button_index == MOUSE_BUTTON_LEFT
		if _secenekler.get_child_count() == 0 and (tik or o.is_action_pressed("ilerlet") or o.is_action_pressed("kullan")):
			get_viewport().set_input_as_handled()
			if _yaziliyor:
				_yaziliyor = false
				_metin.visible_characters = -1
				_yazi_bitti()
			else:
				_ilerledi.emit()
		elif o is InputEventKey and o.pressed and not o.echo and o.physical_keycode >= KEY_1 and o.physical_keycode <= KEY_9:
			var n: int = o.physical_keycode - KEY_1
			if n < _secenekler.get_child_count():
				var b: Button = _secenekler.get_child(n)
				if not b.disabled:
					b.pressed.emit()

func oyuncu_var() -> bool:
	return oyuncu != null and is_instance_valid(oyuncu)

# --- bulmacalar
## Diyaloğun içinden açılır; sonucu düğümün "sonuc" sözlüğünde aranır.
func _bulmaca(ad: String) -> String:
	if otomatik.is_valid():
		await get_tree().process_frame
		return "coz"
	_panel.visible = false
	var c: Control = {"pano": KartPanosu, "dolap": Dolap, "yapboz": Yapboz}[ad].new()
	var v := _pencere_ac("bulmaca", c.custom_minimum_size + Vector2(68, 68))
	c.bitti.connect(func(s: String) -> void: _bulmaca_bitti.emit(s))
	v.add_child(c)
	var s: String = await _bulmaca_bitti
	_pencereyi_kapat()
	return s

## Dosya raporu: defterden ve bürodaki panodan açılır.
func dosya() -> void:
	Ses.efekt("kagit", -6)
	var r := Rapor.new()
	var v := _pencere_ac("defter", r.custom_minimum_size + Vector2(68, 68))
	v.add_child(r)
	r.bitti.connect(func(s: String) -> void:
		if s == "defter":
			defter(false)
		else:
			_pencereyi_kapat())

# --- pencereler
func _pencere_ac(ad: String, boy: Vector2) -> VBoxContainer:
	_pencereyi_kapat(false)
	_pencere_ad = ad
	_onceki_fare = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var k := ColorRect.new()
	k.color = Color(0, 0, 0, 0.62)
	k.set_anchors_preset(Control.PRESET_FULL_RECT)
	k.theme = _tema
	add_child(k)
	_pencere = k
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	k.add_child(c)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", stil(Color("121218"), Color.TRANSPARENT, 0, 34))
	p.custom_minimum_size = boy
	c.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	return v

func _pencereyi_kapat(fare := true) -> void:
	if _pencere:
		_pencere.queue_free()
		_pencere = null
		_pencere_ad = ""
		if fare:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if diyalogda or not oyuncu_var() else Input.MOUSE_MODE_CAPTURED

func defter(sec: bool) -> void:
	Ses.efekt("kagit", -8)
	var v := _pencere_ac("kanit" if sec else "defter", Vector2(1420, 800))
	v.add_child(_yazi(Label.new(), "Hangi kanıtı göstereceksin?" if sec else "Defter", 34, YAZI, ["Bahnschrift"]))
	if not sec and Oyun.gorev != "":
		v.add_child(_yazi(Label.new(), "Şimdi: " + Oyun.bolum["gorevler"][Oyun.gorev], 24, Color("f0a07a")))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 36)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	var sol := VBoxContainer.new()
	sol.custom_minimum_size.x = 380
	sol.add_theme_constant_override("separation", 8)
	h.add_child(sol)
	var sag := VBoxContainer.new()
	sag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sag.add_theme_constant_override("separation", 14)
	h.add_child(sag)
	sol.add_child(_yazi(Label.new(), "Kanıtlar", 21, SOLUK))
	if Oyun.kanitlar.is_empty():
		sol.add_child(_yazi(Label.new(), "Henüz yok.", 22, SOLUK))
	for id: String in Oyun.kanitlar:
		var b := dugme(Oyun.bolum["kanitlar"][id]["ad"])
		b.pressed.connect(func() -> void: _kanit_goster(sag, id, sec))
		sol.add_child(b)
	if not sec:
		var n := dugme("Notlar")
		n.pressed.connect(func() -> void: _notlar(sag))
		sol.add_child(_yazi(Label.new(), "", 8))
		sol.add_child(n)
		if Oyun.kosul("dava_alindi"):
			var r := dugme("Dosyayı tamamla" if not Oyun.kosul("dosya_tamam") else "Dosya: çözüldü")
			r.pressed.connect(dosya)
			sol.add_child(r)
		_notlar(sag)
	else:
		_kanit_goster(sag, Oyun.kanitlar[0], true)
	var b2 := dugme("Vazgeç" if sec else "Kapat")
	b2.size_flags_horizontal = Control.SIZE_SHRINK_END
	b2.pressed.connect(func() -> void:
		if sec:
			_kanit_secildi.emit("")
		else:
			_pencereyi_kapat())
	v.add_child(b2)

func _notlar(sag: VBoxContainer) -> void:
	_temizle(sag)
	var k := ScrollContainer.new()
	k.size_flags_vertical = Control.SIZE_EXPAND_FILL
	k.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sag.add_child(k)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 18)
	k.add_child(v)
	if Oyun.notlar.is_empty():
		v.add_child(_yazi(Label.new(), "Sayfa boş. Bir süre daha öyle kalabilir.", 25, SOLUK, ["Constantia"], true))
	for i in range(Oyun.notlar.size() - 1, -1, -1):
		var l := _yazi(Label.new(), Oyun.bolum["notlar"][Oyun.notlar[i]], 25, YAZI, ["Constantia", "Georgia"])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)

func _kanit_goster(sag: VBoxContainer, id: String, sec: bool) -> void:
	_temizle(sag)
	var k: Dictionary = Oyun.bolum["kanitlar"][id]
	if k["tur"] == "nesne":
		var g := NesneGorunum.new(k["model"])
		g.custom_minimum_size = Vector2(900, 330)
		g.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sag.add_child(g)
		sag.add_child(_yazi(Label.new(), "Çevirmek için sürükle", 18, SOLUK))
		var a := _yazi(Label.new(), k["metin"], 23, YAZI)
		a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sag.add_child(a)
	else:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", stil(Color("cfc5aa"), Color("a3977a"), 2, 26))
		p.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sag.add_child(p)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 12)
		p.add_child(v)
		for m: Array in [[k["baslik"], 26, ["Bahnschrift"]], [k["metin"], 23, ["Consolas", "Courier New"]]]:
			var l := _yazi(Label.new(), m[0], m[1], Color("2b2622"), m[2])
			l.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(l)
	var n := _yazi(Label.new(), k["not"], 24, Color("d8cfbd"), ["Constantia", "Georgia"], true)
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sag.add_child(n)
	if sec:
		var b := dugme("Bunu göster")
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.pressed.connect(func() -> void: _kanit_secildi.emit(id))
		sag.add_child(b)

func harita() -> void:
	Ses.efekt("kagit", -6)
	var v := _pencere_ac("harita", Vector2(1500, 960))
	var bas := HBoxContainer.new()
	v.add_child(bas)
	var bl := _yazi(Label.new(), "Kül Şehri", 32, YAZI, ["Bahnschrift"])
	bl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bas.add_child(bl)
	var kapat := dugme("Kapat")
	kapat.pressed.connect(func() -> void: _pencereyi_kapat())
	bas.add_child(kapat)
	var c := HaritaCizim.new()
	c.custom_minimum_size = Vector2(1430, 850)
	c.clip_contents = true
	v.add_child(c)
	var ac := _yazi(Label.new(), "Nereye?", 25, YAZI, ["Constantia"], true)
	v.add_child(ac)
	var yer := {"cati": Vector2(620, 0), "klinik": Vector2(860, 1), "buro": Vector2(300, 2), "pansiyon": Vector2(500, 2), "ev": Vector2(900, 2), "atolye": Vector2(560, 3), "dip": Vector2(780, 4)}
	for i in 5:
		var l := _yazi(Label.new(), HaritaCizim.KATLAR[i], 21, SOLUK)
		l.position = Vector2(8, HaritaCizim.kat_y(i) + 70)
		l.add_theme_stylebox_override("normal", stil(Color(0.055, 0.055, 0.075, 0.92), Color.TRANSPARENT, 0, 5))
		c.add_child(l)
	for id: String in yer:
		var m: Dictionary = Oyun.bolum["mekanlar"][id]
		var acik := Oyun.kosul(m.get("kosul")) and id != Oyun.mekan
		var burada: bool = id == Oyun.mekan
		if not acik and not burada and id not in ["cati", "dip"]:
			continue
		var b := dugme(("Buradasın: " if burada else "") + m["ad"], 22)
		b.add_theme_stylebox_override("normal", stil(Color("8f3f24") if acik else Color("24242c"), Color(YAZI, 0.5) if burada else Color.TRANSPARENT, 2, 10))
		b.position = Vector2(yer[id].x, HaritaCizim.kat_y(int(yer[id].y)) + 44)
		b.mouse_entered.connect(func() -> void: ac.text = m["aciklama"])
		b.pressed.connect(func() -> void:
			if acik:
				_pencereyi_kapat()
				Oyun.git(id)
			else:
				ac.text = m["aciklama"])
		c.add_child(b)

func duraklat() -> void:
	get_tree().paused = true
	Ses.muzigi_duraklat(true)
	var v := _pencere_ac("duraklat", Vector2(620, 0))
	v.add_child(_yazi(Label.new(), "Duraklatıldı", 34, YAZI, ["Bahnschrift"]))
	var d := dugme("Devam et")
	d.pressed.connect(surdur)
	v.add_child(d)
	if sahne_gecilebilir.is_valid():
		var g := dugme("Sahneyi geç")
		g.pressed.connect(func() -> void:
			var f := sahne_gecilebilir
			surdur()
			f.call())
		v.add_child(g)
	if oyuncu_var() and not diyalogda:
		var a := dugme("Adını değiştir:  " + KarakterDeposu.ad)
		a.pressed.connect(func() -> void:
			await ad_sor(true)
			surdur())
		v.add_child(a)
	_ayar_ekle(v)
	var m := dugme("Ana menüye dön")
	m.pressed.connect(func() -> void:
		if oyuncu_var() and not diyalogda and Oyun.bolum["mekanlar"].has(Oyun.mekan):
			Oyun.kaydet()
		surdur()
		menuye_don())
	v.add_child(m)
	v.add_child(_yazi(Label.new(), "Oyun her mekân girişinde ve menüye dönerken kaydedilir.\nKonuşma sırasında dönersen o konuşma baştan başlar.", 17, SOLUK))
	_pencere_ad = "ayar"
	d.grab_focus()

signal _ad_bitti(tamam: bool)

## Kimlik beyanı: oyuncu adını kâğıda yazar. Boş bırakılan ada "Deniz" yazılır. vazgec: Esc ile kapanabilir.
func ad_sor(vazgec := false) -> bool:
	if Oyun.test_modu and not has_meta("ad_dene"):
		return true
	var v := _pencere_ac("ad", Vector2(760, 0))
	(v.get_parent() as PanelContainer).add_theme_stylebox_override("panel", stil(Color("cfc5aa"), Color("8d8268"), 1, 44))
	v.add_theme_constant_override("separation", 14)
	var et := func(m: String, boy: int, adlar: Array, renk := MUREKKEP) -> Label:
		var l := _yazi(Label.new(), m, boy, renk, adlar)
		l.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
		return l
	v.add_child(et.call("KİMLİK BEYANI", 34, ["Bahnschrift"]))
	v.add_child(et.call("Okunaklı yazınız. Okunmayan ad, kullanılmamış sayılır.", 20, ["Constantia", "Georgia"], Color(MUREKKEP, 0.8)))
	var iz := _font(["Ink Free", "Segoe Print", "Segoe Script"])
	for s: Array in [["Adı", ""], ["Soyadı", KarakterDeposu.SOYAD]]:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 18)
		var b: Label = et.call(s[0], 24, ["Constantia", "Georgia"])
		b.custom_minimum_size.x = 110
		b.size_flags_vertical = Control.SIZE_SHRINK_END
		h.add_child(b)
		if s[1] == "":
			var g := LineEdit.new()
			g.name = "Ad"
			g.max_length = KarakterDeposu.AD_BOY
			g.text = KarakterDeposu.ad if KarakterDeposu.ad_secildi else ""
			g.placeholder_text = KarakterDeposu.VARSAYILAN_AD
			g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			g.add_theme_font_override("font", iz)
			g.add_theme_font_size_override("font_size", 44)
			for r: String in ["font_color", "caret_color", "font_selected_color"]:
				g.add_theme_color_override(r, Color("1d2b4f"))
			g.add_theme_color_override("font_placeholder_color", Color(MUREKKEP, 0.42))
			g.add_theme_color_override("selection_color", Color("1d2b4f", 0.18))
			var alt := stil(Color.TRANSPARENT, MUREKKEP, 0, 4)
			alt.border_width_bottom = 2
			alt.set_corner_radius_all(0)
			for q: String in ["normal", "focus"]:
				g.add_theme_stylebox_override(q, alt)
			g.text_changed.connect(func(_m: String) -> void: Ses.efekt("kalem", -20.0, randf_range(0.95, 1.1)))
			g.text_submitted.connect(func(_m: String) -> void: _ad_bitti.emit(true))
			g.set_meta("ad", true)
			h.add_child(g)
			v.set_meta("giris", g)
		else:
			var y: Label = et.call(s[1], 44, ["Ink Free", "Segoe Print", "Segoe Script"], Color("1d2b4f"))
			h.add_child(y)
		v.add_child(h)
	v.add_child(et.call("Boş bırakılan ada \"%s\" yazılır." % KarakterDeposu.VARSAYILAN_AD, 18, ["Constantia", "Georgia"], Color(MUREKKEP, 0.8)))
	var al := HBoxContainer.new()
	al.add_theme_constant_override("separation", 14)
	for s: Array in [["Mühürle", true], ["Vazgeç", false]]:
		if not s[1] and not vazgec:
			continue
		var b := dugme(s[0], 24)
		for q: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(q, MUREKKEP)
		b.add_theme_stylebox_override("normal", stil(Color(0, 0, 0, 0.08), Color(MUREKKEP, 0.5), 1, 11))
		b.pressed.connect(func() -> void: _ad_bitti.emit(s[1]))
		al.add_child(b)
	v.add_child(al)
	var g: LineEdit = v.get_meta("giris")
	g.grab_focus()
	g.select_all()
	var tamam := false
	while true:
		tamam = await _ad_bitti
		if tamam or vazgec:
			break
	if tamam:
		KarakterDeposu.ad_ver(g.text)
		Ses.efekt("kagit", -8.0)
	_pencereyi_kapat()
	return tamam

## Bekleyen konuşmayı arkasında iz bırakmadan keser.
func diyalogu_birak() -> void:
	if diyalogda or akiyor:
		_iptal = true
		_ilerledi.emit()
		_secildi.emit(-1)
		_kanit_secildi.emit("")
		_bulmaca_bitti.emit("birak")
		_iptal = false
	Ses.gerilim(0.0, 0.2)
	diyalogda = false
	akiyor = false
	_akan = ""
	_bekliyor = false
	_kapat()
	_yaziliyor = false

func menuye_don() -> void:
	sinema(false)
	basligi_sil()
	diyalogu_birak()
	_panel.visible = false
	oyuncu = null
	oynanis_goster(false)
	Ses.ortam({})
	Oyun.git("menu", false)

func surdur() -> void:
	get_tree().paused = false
	Ses.muzigi_duraklat(false)
	_pencereyi_kapat()

func _ayar_ekle(v: VBoxContainer) -> void:
	for a: Array in [["muzik", "Müzik", 0.0, 1.0], ["efekt", "Ses efektleri", 0.0, 1.0], ["mirilti", "Mırıltılar", 0.0, 1.0], ["dublaj", "İç ses", 0.0, 1.0], ["altyazi", "Alt yazı hızı", 0.5, 2.0], ["fare", "Fare hassasiyeti", 0.2, 3.0]]:
		if a[0] == "dublaj" and not DirAccess.dir_exists_absolute("res://sesler/icses"):
			continue # kayıt yokken ayarı da görünmez
		var h := HBoxContainer.new()
		var l := _yazi(Label.new(), a[1], 21, SOLUK)
		l.custom_minimum_size.x = 210
		h.add_child(l)
		var s := HSlider.new()
		s.min_value = a[2]
		s.max_value = a[3]
		s.step = 0.05
		s.value = Oyun.ayar[a[0]]
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		s.value_changed.connect(func(x: float) -> void:
			Oyun.ayar[a[0]] = x
			Oyun.ayar_uygula()
			if a[0] == "mirilti":
				Ses.hece("deniz", 1.0, 0.0))
		h.add_child(s)
		v.add_child(h)
	var t := CheckButton.new()
	t.text = "Tam ekran"
	t.button_pressed = Oyun.ayar["tam_ekran"]
	t.toggled.connect(func(x: bool) -> void:
		Oyun.ayar["tam_ekran"] = x
		Oyun.ayar_uygula())
	v.add_child(t)

func ayarlar() -> void:
	var v := _pencere_ac("ayarlar", Vector2(620, 0))
	v.add_child(_yazi(Label.new(), "Ayarlar", 34, YAZI, ["Bahnschrift"]))
	_ayar_ekle(v)
	var d := dugme("Kapat")
	d.pressed.connect(func() -> void: _pencereyi_kapat())
	v.add_child(d)

## Sinematik başlığı: saydamlığı sahnenin saati yönetir, böylece duraklatınca o da durur.
func baslik_kur(ust: String, alt: String, boy := 104) -> void:
	basligi_sil()
	for m: Array in [[ust, boy, YAZI, ["Bahnschrift"], false], [alt, 34, SOLUK, ["Constantia", "Georgia"], true]]:
		var a := _yazi(Label.new(), m[0], m[1], m[2], m[3], m[4])
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_baslik.add_child(a)
	_baslik.modulate.a = 0

func baslik_ayarla(a: float, b: float) -> void:
	_baslik.modulate.a = a
	if _baslik.get_child_count() > 1:
		_baslik.get_child(_baslik.get_child_count() - 1).modulate.a = b
