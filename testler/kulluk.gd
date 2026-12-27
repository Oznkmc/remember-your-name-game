extends Node
## Taşınabilir küllük: alınır, bakılan düz yere konur, orada kalır; kenarındaki sigara yanıp tükenir, geri alınır.
var hata := 0
var s: Daire
var k: Kullanim
func ol(b: bool, ad: String) -> void:
	if not b:
		hata += 1
		print("HATA ", ad)
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func ac() -> void:
	s = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	await bek(1.0)
	k = s.kullanim
	for id: String in Oyun.bolum["dugumler"]: k._dendi[id] = true
func sag() -> void:
	var o := InputEventMouseButton.new()
	o.button_index = MOUSE_BUTTON_RIGHT
	o.pressed = true
	Input.parse_input_event(o)
	Input.flush_buffered_events()
func dur(p: Vector3, hedef: Vector3) -> void:
	s.oyuncu.position = p
	s.oyuncu.bak(hedef)
	await bek(1.6)
	s.oyuncu.bak(null)
	await bek(0.1)
func yak() -> void:
	k.pano.cepte["sigara"] = true
	await k.sigara_yak()
	await bek(3.0)
func _ready() -> void:
	Oyun.test_modu = true
	Engine.time_scale = 2.0
	for y: String in ["pano"]:
		if FileAccess.file_exists("user://test_daire_%s.json" % y): DirAccess.remove_absolute("user://test_daire_%s.json" % y)
	await ac()
	s.oyuncu.set_process_unhandled_input(false)
	var c := k.kulluk
	ol(c.position.distance_to(Kulluk.YER) < 0.001 and c.is_visible_in_tree(), "masada")
	# al ve yatağın yanındaki düz yere, sonra yere, sonra komodine
	var n := 0
	for y: Array in [["yer", Vector3(-1.2, 0, 1.6), Vector3(-1.3, 0, 0.6), 0.0], ["halı", Vector3(0.9, 0, 2.0), Vector3(0.5, 0, 1.15), 0.0], ["masa", Vector3(0.6, 0, -0.1), Vector3(0.75, 0.79, -1.05), 0.79]]:
		c.al()
		await bek(1.0)
		ol(c.elde and c.get_parent() == s.oyuncu and k.sol.mesgul, "elde " + y[0])
		await dur(y[1], y[2])
		var t0 := Time.get_ticks_usec()
		sag()
		print("%s: arama %.0f ms" % [y[0], (Time.get_ticks_usec() - t0) / 1000.0])
		await bek(1.0)
		ol(not c.elde and not k.sol.mesgul, "bırakıldı " + y[0])
		print("   konduğu yer ", c.global_position)
		ol(absf(c.global_position.y - y[3]) < 0.03 and Vector2(c.global_position.x - y[2].x, c.global_position.z - y[2].z).length() < 0.4, "yeri " + y[0])
	# sigara konur, kendi kendine yanar; geri alınır
	await yak()
	var kal := k.sigara.kalan
	k.d.etkilesimler["x_kulluk"].yap.call()
	await bek(3.0)
	ol(k.sigara.durum == Sigara.YOK and c.yanan != null and c.duman.yanik, "kenarda yanıyor")
	ol(c.kalan < kal and c.kalan > kal - 0.01, "kısalıyor")
	ol(c.izmarit == 0, "sönmedi")
	c.al(); await bek(1.0)
	ol(c.elde and c.yanan != null, "yanarken taşınır")
	c.sigara_al(); await bek(1.0)
	ol(c.yanan == null and k.sigara.iciliyor() and k.sigara.kalan < kal, "geri alındı")
	c.sigara_koy(); await bek(3.0)
	ol(c.yanan != null, "eldeki küllüğe kondu")
	await dur(Vector3(0.6, 0, -0.1), Vector3(0.75, 0.79, -1.05)); sag(); await bek(1.0)
	var y0 := c.global_transform
	c.kalan = 0.0035
	await bek(4.0)
	ol(c.yanan == null and c.izmarit == 1 and not c.duman.yanik, "tükendi, izmarit kaldı")
	# ikincisi bastırılıp söner
	await yak(); k.kullukte_sondur(); await bek(3.0)
	ol(k.sigara.durum == Sigara.YOK and c.izmarit == 2, "içinde söndü")
	# koridora götür
	c.al(); await bek(1.0)
	await KapiGec.cik(s._koridor)
	ol(c.elde and c.is_visible_in_tree(), "kapıdan elde geçti")
	await dur(Vector3(-0.6, 0, 4.3), Vector3(-1.4, 0, 4.3)); sag(); await bek(1.0)
	ol(not c.elde and c.get_parent() == s._koridor and absf(c.global_position.y) < 0.03, "koridora kondu")
	await KapiGec.gir(s._koridor)
	ol(not c.is_visible_in_tree(), "koridorda kaldı")
	s.queue_free()
	await bek(0.3)
	await ac()
	c = k.kulluk
	print(FileAccess.get_file_as_string(c.yol), c.get_parent(), c.izmarit)
	ol(c.get_parent() == s._koridor and c.izmarit == 2, "yeniden açınca yerinde")
	c.reparent(s); c.global_transform = y0; c.kaydet()
	s.queue_free()
	await bek(0.3)
	await ac()
	ol(k.kulluk.global_transform.is_equal_approx(y0), "masadaki yerinde")
	DirAccess.remove_absolute(k.kulluk.yol)
	print("SONUÇ küllük: ", "TAMAM" if hata == 0 else "BAŞARISIZ %d" % hata)
	get_tree().quit()
