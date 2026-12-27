extends Node
## Gerçek tuş ve fare olaylarıyla menü, açılış, duraklatma, diyalog, defter, harita, yürüme: -- <klasör>
var yol := ""
var hata := 0
var n := 0

func _ready() -> void:
	yol = OS.get_cmdline_user_args()[0]
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_girdi.json"
	DirAccess.remove_absolute(Oyun.kayit_yolu)
	await get_tree().process_frame
	get_tree().current_scene = null
	Oyun.git("menu")
	await _bek(2.2)
	await _cek("menu")
	var yeni: Button = get_tree().current_scene._yeni
	await _tik(yeni.get_global_rect().get_center())
	await _bek(2.0)
	_ol(Oyun.mekan == "acilis", "yeni oyun açılışı başlatır")
	var s: Sinematik = get_tree().current_scene
	_ol(Ses.muzik_ani() > 0.3 and absf(Ses.muzik_ani() - s.zaman) < 0.3, "altyazı saati müzikle eş")
	await _tus(KEY_ESCAPE)
	var z := s.zaman
	var mz := Ses.muzik_ani()
	await _bek(0.8)
	_ol(get_tree().paused and s.zaman == z and absf(Ses.muzik_ani() - mz) < 0.1, "Esc açılışı ve müziği durdurur")
	await _cek("duraklat")
	await _tus(KEY_ESCAPE)
	await _bek(0.4)
	_ol(not get_tree().paused and s.zaman > z, "Esc ile sürer")
	await _tus(KEY_ESCAPE)
	await _tik(_bul("Sahneyi geç").get_global_rect().get_center())
	await _bek(1.5)
	_ol(Oyun.mekan == "buro", "sahne geçilir")
	await _bek(2.6)
	_ol(Arayuz.akiyor and not Arayuz.mesgul(), "büro iç sesle başlar")
	await _tus(KEY_SPACE)
	await _tus(KEY_SPACE)
	await _bek(0.3)
	_ol(not Arayuz.soz(), "Boşluk ilerletir")
	var o: Oyuncu = Arayuz.oyuncu
	var p := o.position
	_bas(KEY_W, true)
	await _bek(0.7)
	_bas(KEY_W, false)
	_ol(o.position.distance_to(p) > 0.7, "W yürütür (%.2f m)" % o.position.distance_to(p))
	await _bek(0.5)
	print("bakış %.1f°, eğim %.1f°" % [rad_to_deg(o._yaw), rad_to_deg(o._pitch)])
	_ol(o.hedef != null and o.hedef.dugum == "b_kapi", "kapıya bakınca ipucu çıkar")
	await _cek("ipucu")
	await _tus(KEY_E)
	_ol(Arayuz.diyalogda, "E kapıyı açar")
	await _bek(1.6)
	await _cek("ece")
	for i in 40:
		if Arayuz._secenekler.get_child_count() > 0:
			break
		await _tus(KEY_SPACE)
	await _bek(1.2)
	await _cek("secim")
	await _tus(KEY_5)
	for i in 60:
		if Arayuz._secenekler.get_child_count() > 0:
			break
		await _tus(KEY_SPACE)
	await _bek(0.3)
	await _tik((Arayuz._secenekler.get_child(0) as Button).get_global_rect().get_center())
	for i in 60:
		if not Arayuz.diyalogda:
			break
		await _tus(KEY_SPACE)
	_ol(Oyun.kosul("dava_alindi"), "dava alınır")
	await _bek(4.5)
	Oyun.etki(["al:makbuz", "al:filtre", "al:belge", "bayrak:atolye_acik", "bayrak:klinik_acik", "not:ninni"])
	await _tus(KEY_TAB)
	await _cek("defter")
	await _tik(_bul("Ece'nin eski yüzü").get_global_rect().get_center())
	await _bek(0.3)
	await _cek("kese")
	await _tik(_bul("Yeni filtre").get_global_rect().get_center())
	await _bek(0.3)
	await _cek("filtre")
	await _tik(_bul("Ölüm belgesi").get_global_rect().get_center())
	await _bek(0.2)
	await _cek("belge")
	await _tus(KEY_TAB)
	_ol(Arayuz._pencere == null, "Tab defteri kapatır")
	Arayuz.diyalog("b_harita")
	await _bek(0.4)
	await _cek("harita")
	await _tik(_bul("Sema'nın evi").get_global_rect().get_center())
	await _bek(2.0)
	_ol(Oyun.mekan == "ev", "haritadan eve gidilir")
	await _bek(2.5)
	await _tus(KEY_ESCAPE)
	await _tik(_bul("Ana menüye dön").get_global_rect().get_center())
	await _bek(2.0)
	_ol(Oyun.mekan == "menu" and not Arayuz.soz(), "konuşma sırasında menüye dönülür")
	await _tik(_bul("Devam et").get_global_rect().get_center())
	await _bek(4.0)
	_ol(Oyun.mekan == "ev" and "makbuz" in Oyun.kanitlar and Arayuz.soz(), "Devam et kaldığı yerden açar")
	DirAccess.remove_absolute(Oyun.kayit_yolu)
	print("SONUÇ girdi: ", "TAMAM" if hata == 0 else "%d HATA" % hata)
	get_tree().quit(mini(hata, 1))

func _bul(m: String) -> Button:
	for b: Button in get_tree().root.find_children("*", "Button", true, false):
		if m in b.text and b.is_visible_in_tree():
			return b
	_ol(false, "düğme yok: " + m)
	return Button.new()

func _ol(s: bool, ad: String) -> void:
	if not s:
		hata += 1
		printerr("BAŞARISIZ: ", ad)

func _bek(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _bas(k: Key, b: bool) -> void:
	var o := InputEventKey.new()
	o.physical_keycode = k
	o.keycode = k
	o.pressed = b
	Input.parse_input_event(o)

func _tus(k: Key) -> void:
	_bas(k, true)
	await get_tree().process_frame
	_bas(k, false)
	await get_tree().process_frame

func _tik(p: Vector2) -> void:
	var g := get_viewport().get_screen_transform() * p
	for b: bool in [true, false]:
		var h := InputEventMouseMotion.new()
		h.position = g
		h.global_position = g
		Input.parse_input_event(h)
		await get_tree().process_frame
		var o := InputEventMouseButton.new()
		o.button_index = MOUSE_BUTTON_LEFT
		o.position = g
		o.global_position = g
		o.pressed = b
		Input.parse_input_event(o)
		await get_tree().process_frame

func _cek(ad: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(yol.path_join("g_%02d_%s.jpg" % [n, ad]), 0.92)
	n += 1
