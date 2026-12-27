extends Node
## Mekân görüntüsü alır: -- <klasör> <mekan> <bayrak,...> x,y,z,derece,egim ...
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_kayit2.json"
	for b in a[2].split(","):
		Oyun.bayrak[b] = true
	for m in ["ev", "atolye", "klinik", "buro", "pansiyon"]:
		Oyun.bayrak[m + "_goruldu"] = true
	Oyun.bayrak["atolye_gece_goruldu"] = true
	Oyun.mekan = a[1]
	for h: String in ["kar", "yagmur"]:
		if Oyun.bayrak.has(h):
			Oyun.hava_kur(h)
	var s: Mekan = load("res://sahneler/%s.tscn" % a[1]).instantiate()
	add_child(s)
	for i in 5:
		await get_tree().process_frame
	Arayuz.ortu_ayarla(0)
	s.set_meta("test", true)
	for i in range(3, a.size()):
		var v := a[i].split_floats(",")
		s.oyuncu.position = Vector3(v[0], v[1], v[2])
		s.oyuncu.yonel(v[3], v[4])
		for k in 20:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(a[0].path_join("%s_%d.jpg" % [a[1], i - 3]), 0.9)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	for k in 15:
		await get_tree().process_frame
	print("%s GPU %.1f ms, CPU %.1f ms, çizim %d, VRAM %d MB" % [a[1], RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()), Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	get_tree().quit()
