extends Node
## Gazete: yığından alınır, yaklaşır, çevrilir, bırakılır; oyuncu kilidi geri gelir, iç ses çıkmaz.
var hata := 0
var s: Daire
func ol(b: bool, ad: String) -> void:
	if not b:
		hata += 1
		print("HATA ", ad)
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func bas(ad: String) -> void:
	for b: bool in [true, false]:
		var o := InputEventAction.new()
		o.action = ad
		o.pressed = b
		Input.parse_input_event(o)
		Input.flush_buffered_events()
func fare(i: int) -> void:
	var o := InputEventMouseButton.new()
	o.button_index = i as MouseButton
	o.pressed = true
	Input.parse_input_event(o)
	Input.flush_buffered_events()
func cek(ad: String) -> void:
	var a := OS.get_cmdline_user_args()
	if a.is_empty():
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[0].path_join("gz_%s.png" % ad))
func _ready() -> void:
	Oyun.test_modu = true
	s = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	await bek(1.5)
	var o := s.oyuncu
	var g := s.kullanim.gazete
	o.position = Vector3(1.0, 0, 1.25)
	o.bak(Vector3(0.92, 0.35, 0.44))
	print("tepe ", g._yatan.global_position.y)
	await bek(1.6)
	o.bak(null)
	await bek(0.3)
	ol(o.hedef == s.etkilesimler["d_gazete"], "yığın seçilmedi")
	await cek("0yigin")
	bas("kullan")
	await bek(1.2)
	ol(g.acik and o.kilitli and not Arayuz.mesgul() and not Arayuz.akiyor, "açılmadı ya da söz çıktı")
	ol(o.position.distance_to(Vector3(1.0, 0, 1.25)) < 0.1, "oyuncu yürütüldü")
	await cek("1on")
	fare(MOUSE_BUTTON_LEFT)
	await bek(1.0)
	ol(g.yakin == 1.0 and g._kay.y > 0.9, "yaklaşmadı")
	await cek("2yakin")
	Input.action_press("geri")
	await bek(1.6)
	await cek("3orta")
	await bek(1.6)
	Input.action_release("geri")
	ol(g.kay.y <= -0.99, "dibe inmedi")
	await cek("4dip")
	bas("sag")
	await bek(0.8)
	ol(g.yaprak == 0 and g._kay.x > 0.9, "yakınken yandaki sayfaya geçmedi")
	await cek("5yan")
	bas("sag")
	await bek(2.2)
	ol(g.yaprak == 1 and g._d < 0.0 and g._kay.x < -0.9, "yaprak çevrilmedi")
	await cek("6yurt")
	fare(MOUSE_BUTTON_LEFT)
	await bek(0.8)
	for y: String in ["sag", "sol"]: # çevirmenin kareleri
		bas(y)
		for i in 6:
			await bek(0.16)
			await cek("7%s%d" % [y, i])
		await bek(0.7)
	ol(g.yaprak == 1, "geri çevrilmedi")
	bas("sag")
	await bek(1.6)
	await cek("8son")
	bas("sag")
	await bek(0.2)
	ol(g.yaprak == 2 and g._d < 0.0, "son yapraktan sonrası çevrildi")
	bas("kullan")
	await bek(1.0)
	ol(not g.acik and not o.kilitli and not g._kok.visible and g._yatan.visible, "bırakılmadı")
	bas("kullan")
	await bek(1.0)
	ol(g.acik, "yeniden açılmadı")
	bas("duraklat")
	await bek(1.0)
	ol(not g.acik and not get_tree().paused, "Esc bırakmadı")
	# sigara içerken okunur, sonra sigara eldedir; hız ölçülür
	s.kullanim.pano.cepte["sigara"] = true
	await s.kullanim.sigara_yak()
	await bek(1.0)
	var g0: bool = s.kullanim.sigara.visible
	g.ac()
	await bek(1.2)
	if not OS.get_cmdline_user_args().is_empty():
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		for ad: String in ["açık dururken", "yaprak dönerken", "yakından"]:
			if ad == "yaprak dönerken": bas("sag")
			if ad == "yakından":
				fare(MOUSE_BUTTON_LEFT)
				await bek(1.0)
			var b := Time.get_ticks_usec()
			var en := 0
			for i in 60:
				var c := Time.get_ticks_usec()
				await get_tree().process_frame
				en = maxi(en, Time.get_ticks_usec() - c)
			print("HIZ %s: %.1f ms, en uzun %.1f" % [ad, (Time.get_ticks_usec() - b) / 60000.0, en / 1000.0])
	g.kapat()
	await bek(1.0)
	ol(s.kullanim.sigara.visible == g0 and not o.kilitli, "sigara geri gelmedi")
	print("SONUÇ hata=%d" % hata)
	get_tree().quit(hata)
