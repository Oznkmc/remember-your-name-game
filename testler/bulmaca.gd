extends Node
## Bulmacaları gerçek fareyle çözer: -- <klasör>
var yol := ""
var hata := 0
var _n := 0

func _ready() -> void:
	yol = OS.get_cmdline_user_args()[0]
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_bulmaca.json"
	await get_tree().process_frame
	get_tree().current_scene = null
	Oyun.sifirla()
	Oyun.etki(["bayrak:selim_acik", "bayrak:dava_alindi", "bayrak:klinik_goruldu", "bayrak:atolye_goruldu"])
	Oyun.git("klinik")
	await _bek(3.0)
	# pano: tek çözüm var mı, tuzaklar doğru yere mi gider
	var k := KartPanosu.new()
	k._kart = Rapor.veri()["kartlar"]
	var say := {}
	for a in k._kart.size():
		for b in range(a + 1, k._kart.size()):
			var s := k.sonuc(a, b)
			say[s] = int(say.get(s, 0)) + 1
	print("pano: ", say)
	_ol(say.get("coz", 0) == 1 and say.get("sema2", 0) == 1 and say.get("baska", 0) >= 2, "panoda tek doğru çift")
	k.free()
	Arayuz.diyalog("a_pano")
	await _gec(func(): return Arayuz._pencere != null)
	await _cek("pano")
	k = _pencerede("KartPanosu")
	await _tik(k._dugme[12].get_global_rect().get_center())
	await _tik(k._dugme[19].get_global_rect().get_center())
	await _cek("pano_secili")
	await _tik(k._bak.get_global_rect().get_center())
	await _gec(func(): return not Arayuz.diyalogda)
	_ol(Oyun.kosul("not:kart"), "pano çözülünce not düşer")
	# dolap: yanlış gün, sonra doğrusu
	Arayuz.diyalog("k_dolap")
	await _gec(func(): return Arayuz._pencere != null)
	var d: Dolap = _pencerede("Dolap")
	d.gun = 14
	d.hane = [7, 7, 1, 9]
	d._goster()
	await _cek("dolap")
	_ol(d.sonuc() == "gun14", "yanlış gün ayırt edilir")
	await _tik(_bul("▼").get_global_rect().get_center())
	_ol(d.gun == 13, "çark döner")
	await _tik(_bul("Çekmeceyi çek").get_global_rect().get_center())
	# yapboz: her parçayı çevir ve sürükle
	await _gec(func(): return _pencerede("Yapboz") != null)
	await _bek(0.4)
	await _cek("yapboz")
	var y: Yapboz = _pencerede("Yapboz")
	_ol(y.parcalar.size() == 19, "15 asıl, 4 yabancı parça")
	for p: Yapboz.Parca in y.parcalar.duplicate():
		if p.no >= 100:
			continue
		if p.no == 9:
			await _cek("yapboz_yarim")
		y._tahta.move_child(p, -1)
		while absf(wrapf(p.hedef_aci, -PI, PI)) > 0.1:
			await _tik(y.global_position + p.position, MOUSE_BUTTON_RIGHT)
			await _bek(0.15)
		await _surukle(y.global_position + p.position, y.global_position + Yapboz.YER + p.orta + Vector2(9, -8))
		_ol(p.tam, "parça %d oturdu" % p.no)
	await _bek(0.5)
	await _cek("yapboz_tam")
	# oturan parçalar gerçekten görünmeli: çerçevenin ortası kâğıt renginde
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	var acik := 0
	for i in 40:
		var q: Vector2 = get_viewport().get_screen_transform() * (y.global_position + Yapboz.YER + Vector2(20 + (i % 8) * 75, 30 + (i / 8) * 175))
		acik += 1 if im.get_pixelv(Vector2i(q)).get_luminance() > 0.35 else 0
	_ol(acik > 28, "tamamlanan belge görünür (%d/40)" % acik)
	await _gec(func(): return not Arayuz.diyalogda)
	_ol("belge" in Oyun.kanitlar and Oyun.kosul("gece"), "belge onarılınca bölüm ilerler")
	# rapor: bütün kelimeler açıkken yanlış ve doğru sayfa
	Oyun.etki(["al:makbuz", "al:filtre", "al:kese", "al:rapor", "not:ece", "not:bozuk", "not:saatler", "not:sikayet", "not:ninni", "not:yuzler", "bayrak:atolye_acik", "bayrak:kadir_tanis", "bayrak:riza_tanis", "bayrak:selim_tanis", "bayrak:nuri_konustu"])
	Arayuz.diyalog("b_ipler")
	await _gec(func(): return Arayuz._pencere != null)
	await _bek(0.3)
	_ol(not Arayuz.diyalogda, "rapor diyalog bitince açık kalır")
	await _cek("rapor")
	for s in 3:
		var satir: Array = Rapor.veri()["sayfalar"][s]["satir"]
		await _tik(_bul(["I. sayfa", "II. sayfa", "III. sayfa"][s]).get_global_rect().get_center())
		if s == 0:
			for i in satir.size():
				await _tik(_bul("12 Kül" if i == 3 else satir[i][1], true).get_global_rect().get_center())
			await _tik(_bul("Mühürle").get_global_rect().get_center())
			await _cek("rapor_yanlis")
			_ol(not Oyun.kosul("sayfa_0"), "yanlış sayfa mühürlenmez")
			(_pencerede("Rapor") as Rapor)._bos = 3
			await _tik(_bul("13 Kül", true).get_global_rect().get_center())
		else:
			for i in satir.size():
				await _tik(_bul(satir[i][1], true).get_global_rect().get_center())
		if s == 2:
			await _tik(_bul("Emanet", true).get_global_rect().get_center())
		await _tik(_bul("Mühürle").get_global_rect().get_center())
		await _bek(0.1)
		_ol(Oyun.kosul("sayfa_%d" % s), "sayfa %d mühürlendi" % s)
	await _cek("rapor_tam")
	_ol(Oyun.kosul("dosya_tamam") and Oyun.kosul("suclu_emanet"), "dosya çözüldü")
	await _tus(KEY_ESCAPE)
	_ol(Arayuz._pencere == null, "Esc raporu kapatır")
	Oyun.kaydet()
	var once := JSON.stringify(Oyun.durum)
	Oyun.sifirla()
	Oyun.devam_et()
	_ol(JSON.stringify(Oyun.durum).length() > 100 and Oyun.kosul("dosya_tamam") and once.length() > 100, "bulmacalar kayda geçer")
	await _bek(3.5)
	# ruh hâlleri
	for r: String in ["kizgin", "urkek", "kirgin", "yumusak"]:
		Arayuz._satir({"kizgin": "riza", "urkek": "selim", "kirgin": "kadir", "yumusak": "ece"}[r], "Bu satırın ruh hâli yalnızca yazıda değil, pulda, kâğıtta ve seste de duyulmalı.", r)
		await _bek(1.3)
		await _cek("ruh_" + r)
		await _tus(KEY_SPACE)
		await _tus(KEY_SPACE)
	DirAccess.remove_absolute(Oyun.kayit_yolu)
	print("SONUÇ bulmaca: ", "TAMAM" if hata == 0 else "%d HATA" % hata)
	get_tree().quit(mini(hata, 1))

func _pencerede(t: String) -> Control:
	if Arayuz._pencere == null:
		return null
	for c: Control in Arayuz._pencere.find_children("*", "Control", true, false):
		if c.get_script() and c.get_script().get_global_name() == t:
			return c
	return null

func _gec(k: Callable) -> void:
	for i in 400:
		if k.call():
			await get_tree().process_frame
			return
		if Arayuz.diyalogda and Arayuz._pencere == null:
			await _tus(KEY_SPACE)
		await get_tree().process_frame
	_ol(false, "beklenen ekran gelmedi")

func _bul(m: String, tam := false) -> Button:
	for b: Button in get_tree().root.find_children("*", "Button", true, false):
		if (b.text == m if tam else b.text.begins_with(m)) and b.is_visible_in_tree() and not b.disabled:
			return b
	_ol(false, "düğme yok: " + m)
	return Button.new()

func _ol(s: bool, ad: String) -> void:
	if not s:
		hata += 1
		printerr("BAŞARISIZ: ", ad)

func _bek(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _tus(k: Key) -> void:
	for b: bool in [true, false]:
		var o := InputEventKey.new()
		o.physical_keycode = k
		o.keycode = k
		o.pressed = b
		Input.parse_input_event(o)
		await get_tree().process_frame

func _git(p: Vector2) -> void:
	var h := InputEventMouseMotion.new()
	h.position = get_viewport().get_screen_transform() * p
	h.global_position = h.position
	Input.parse_input_event(h)
	await get_tree().process_frame

func _dugme(p: Vector2, b: bool, d := MOUSE_BUTTON_LEFT) -> void:
	var o := InputEventMouseButton.new()
	o.button_index = d
	o.position = get_viewport().get_screen_transform() * p
	o.global_position = o.position
	o.pressed = b
	Input.parse_input_event(o)
	await get_tree().process_frame

func _tik(p: Vector2, d := MOUSE_BUTTON_LEFT) -> void:
	await _git(p)
	await _dugme(p, true, d)
	await _dugme(p, false, d)
	for i in 4: # yeniden dizilen düğmeler yerine otursun
		await get_tree().process_frame

func _surukle(a: Vector2, b: Vector2) -> void:
	await _git(a)
	await _dugme(a, true)
	await _git(a.lerp(b, 0.5))
	await _git(b)
	await _dugme(b, false)

func _cek(ad: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(yol.path_join("b_%02d_%s.jpg" % [_n, ad]), 0.92)
	_n += 1
