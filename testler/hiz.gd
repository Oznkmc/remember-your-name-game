extends Node
## Bütün sahnelerde 1080p kare süresi ve VRAM ölçer.
func _ready() -> void:
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_hiz.json"
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await get_tree().process_frame
	get_tree().current_scene = null
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var yalniz := OS.get_cmdline_user_args()   # istenirse yalnız adı verilen sahneler
	for t: Array in [["menu", 0], ["acilis", 17], ["acilis", 71], ["acilis", 99], ["acilis", 137], ["buro", 0], ["ev", 0], ["atolye", 0], ["klinik", 0], ["atolye", 1], ["pansiyon", 0], ["pansiyon", 1], ["pansiyon", 2], ["pansiyon", 3], ["pansiyon", 4]]:
		if not yalniz.is_empty() and t[0] not in yalniz:
			continue
		Oyun.bayrak = {"dava_alindi": true, "ev_goruldu": true, "atolye_goruldu": true, "klinik_goruldu": true, "atolye_gece_goruldu": true, "pansiyon_goruldu": true, "igne_basla": true}
		if t[0] == "atolye" and t[1] == 1:
			Oyun.bayrak["gece"] = true
		var y := Time.get_ticks_msec()
		if t[0] != "acilis" or t[1] == 17:
			get_tree().change_scene_to_file(Oyun.SAHNELER[t[0]])
			await get_tree().process_frame
			await get_tree().process_frame
		y = Time.get_ticks_msec() - y
		if t[0] == "acilis":
			get_tree().current_scene.git_zamana(t[1])
		Arayuz.ortu_ayarla(0)
		if t[0] == "pansiyon": # salon, birinci, ikinci, üçüncü kat, sokak
			var o: Oyuncu = get_tree().current_scene.oyuncu
			o.position = [Vector3(-6.3, 0, 2.0), Vector3(-6, 3.2, 1.9), Vector3(-6, 6.4, 1.9), Vector3(-6, 9.6, 1.9), Vector3(-6.5, 0, -7.6)][t[1]]
			o.yonel([-50, -90, -90, -90, -75][t[1]])
		for i in 25:
			await get_tree().process_frame
		var s := []
		var g := 0.0
		var a := Time.get_ticks_usec()
		for i in 90:
			await get_tree().process_frame
			var b := Time.get_ticks_usec()
			s.append((b - a) / 1000.0)
			a = b
			g = maxf(g, RenderingServer.viewport_get_measured_render_time_gpu(vp))
		s.sort()
		print("%-7s %3d | açılma %4d ms | ortanca %5.2f ms | %%99 %5.2f ms | GPU en çok %5.2f ms | VRAM %d MB" % [t[0], t[1], y, s[s.size() / 2], s[int(s.size() * 0.99)], g, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	get_tree().quit()
