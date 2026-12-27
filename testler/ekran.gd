extends Node
## Seçme ekranını gezer, görüntü alır ve kare süresi ile VRAM ölçer. Kaydı geçici dosyaya yazar.
func _ready() -> void:
	var yol: String = OS.get_cmdline_user_args()[0]
	KarakterDeposu.kayit_yolu = "user://test_ekran.json"
	KarakterDeposu.serbest = true
	KarakterDeposu.yukle()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var s: Node = load("res://sahneler/karakter_secimi.tscn").instantiate()
	add_child(s)
	s.set_process_unhandled_input(false) # test sırasında fare karışmasın
	var tarzlar: Array = KarakterDeposu.karakter("deniz")["tarzlar"]
	for i in 4:
		s._tarz(tarzlar[i])
		await _bekle(20)
		_cek(yol, "ekran%d" % i)
	s._yakinlas(1.0)
	for i in 4:
		s._tarz(tarzlar[i])
		await _bekle(130 if i == 0 else 20)
		_cek(yol, "yakin%d" % i)
	s.isigi_degistir()
	await _bekle(20)
	_cek(yol, "buro_yakin")
	s._yakinlas(0.0)
	s._hedef_donus = 28.0
	await _bekle(400)
	_cek(yol, "buro")
	s.isigi_degistir()
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	await _bekle(60)
	var sure := []
	var t := Time.get_ticks_usec()
	for i in 600:
		await get_tree().process_frame
		var y := Time.get_ticks_usec()
		sure.append((y - t) / 1000.0)
		t = y
	sure.sort()
	print("Boyut %s | ortanca %.2f ms | %%99 %.2f ms | GPU %.2f ms | VRAM %.0f MB" % [get_viewport().get_visible_rect().size, sure[300], sure[594], RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	s.queue_free()
	await _bekle(3)
	DirAccess.remove_absolute(KarakterDeposu.kayit_yolu)
	get_tree().quit()

func _bekle(n: int) -> void:
	for i in n:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw

func _cek(yol: String, ad: String) -> void:
	get_viewport().get_texture().get_image().save_jpg(yol.path_join(ad + ".jpg"), 0.9)
