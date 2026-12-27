extends Node
## Birinci katın karelerini alır: -- <klasör> [hiz]
var s: Daire
var kls := ""
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	kls = a[0]
	Oyun.test_modu = true
	Oyun.hava_kur("kar")
	s = load("res://sahneler/daire_deneme.tscn").instantiate(); s.anlati = false; add_child(s)
	Arayuz.ortu_ayarla(0)
	await bek(1.0)
	s.oyuncu.set_process_unhandled_input(false)
	var k := s._koridor
	var hiz := "hiz" in a
	if hiz: DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var K := -3.2
	var l := [["genel", Vector3(-7.6, K, 4.25), -90, -4], ["bati", Vector3(4.0, K, 4.0), 92, -4], ["saat", Vector3(-1.9, K, 4.5), 8, 2], ["k12", Vector3(-2.2, K, 3.75), 180, -8], ["k13", Vector3(1.0, K, 4.45), 6, -8], ["yatak", Vector3(1.9, K, 3.75), 128, -22], ["kose", Vector3(3.3, K, 3.95), -96, -10], ["gramofon", Vector3(4.75, K, 3.9), -62, -28], ["yastiklik", Vector3(-6.3, K, 3.75), 172, -6], ["asansor", Vector3(-6.2, K, 4.6), 10, 0], ["k11", Vector3(-4.6, K, 4.7), -4, -8], ["k14", Vector3(2.9, K, 3.8), 188, -10], ["legen", Vector3(3.7, K, 4.1), -90, -38], ["tavan", Vector3(3.2, K, 4.1), -90, 32], ["merdiven", Vector3(-8.0, K, 4.25), 92, -4], ["sahanlik", Vector3(-12.6, -1.6, 4.3), -90, -12], ["iniste", Vector3(-9.0, K, 3.8), 100, 10], ["ust_ip", Vector3(-8.3, 0, 4.6), 92, -20], ["kapitone", Vector3(-0.6, K, 4.0), 30, -28]]
	for q: Array in l:
		s.oyuncu.position = q[1]; s.oyuncu.yonel(q[2], q[3]); s.oyuncu.velocity = Vector3.ZERO
		await bek(0.7)
		if hiz:
			var b := Time.get_ticks_usec()
			for i in 60: await get_tree().process_frame
			print("HIZ %s %.1f ms, %.0f MB, y %.2f" % [q[0], (Time.get_ticks_usec() - b) / 60000.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, s.oyuncu.position.y])
		else:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(kls.path_join("b1_%s.jpg" % q[0]), 0.92)
	if not hiz:
		k.birinci._perde(); s.oyuncu.position = Vector3(2.6, K, 4.1); s.oyuncu.yonel(-90, -6); await bek(2.0)
		get_viewport().get_texture().get_image().save_jpg(kls.path_join("b1_perde.jpg"), 0.92)
	print("BİTTİ")
	get_tree().quit()
