extends Node
## Gerçekçi daireden kare alır ve hız ölçer: -- <klasör> <kar|yagmur> x,y,z,derece,egim ...
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Oyun.test_modu = true
	Oyun.hava_kur(a[1].get_slice("+", 0))
	var s: Daire = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	var bas := Time.get_ticks_msec()
	add_child(s)
	for i in 10:
		await get_tree().process_frame
	if "+ece" in a[1]:
		var e := GercekEce.new()
		e.position = Daire.ECE_YERI
		e.bakis = s.oyuncu.kamera
		s.add_child(e)
		if "+kapi" in a[1]:
			e.position = Vector3(0.92, 0, 3.6)
			s.kapi.rotation_degrees.y = -86.0
			s._koridor.visible = true
		if "+golgesiz" in a[1]:
			for m in e.find_children("*", "MeshInstance3D", true, false):
				m.cast_shadow = 0
	print("yükleme %d ms" % (Time.get_ticks_msec() - bas))
	s.oyuncu.kilitli = true
	s.oyuncu.set_physics_process(false)
	Arayuz.ortu_ayarla(0)
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for i in range(2, a.size()):
		var v := a[i].split_floats(",")
		s.oyuncu.position = Vector3(v[0], v[1], v[2])
		s.oyuncu.yonel(v[3], v[4])
		if v.size() > 5: # pencereden eğilmiş
			s.oyuncu.egil(s.etkilesimler["d_pencere"].egil_yer)
			s.oyuncu.bak(s.etkilesimler["d_pencere"].egil_hedef)
			for k in 110:
				await get_tree().process_frame
		else:
			s.oyuncu.egil(null)
			s.oyuncu.bak(null)
			s.oyuncu._egil_k = 0.0
		for k in 45:
			await get_tree().process_frame
		if v.size() > 6: # aşağıdan araç geçerken
			s.yasam.arac()
			while s.yasam._arac_x < -4.0:
				await get_tree().process_frame
		var sn := Time.get_ticks_usec()
		var g := 0.0
		for k in 30:
			await get_tree().process_frame
			g += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		sn = Time.get_ticks_usec() - sn
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(a[0].path_join("d_%02d.jpg" % (i - 2)), 0.92)
		print("%d: kare %.1f ms, GPU %.1f ms, çizim %d, VRAM %d MB" % [i - 2, sn / 30000.0, g / 30.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	Ses.muzik("", 0.01)
	get_tree().quit()
