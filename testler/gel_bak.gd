extends Node
## Asansörün gelişi, koridordan ve gerçek E tuşuyla: -- <klasör>
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func _ready() -> void:
	var kls: String = OS.get_cmdline_user_args()[0]
	Oyun.test_modu = true
	Oyun.hava_kur("kar")
	var s: Daire = load("res://sahneler/daire_deneme.tscn").instantiate(); s.anlati = false; add_child(s)
	Arayuz.ortu_ayarla(0)
	await bek(0.8)
	var k := s._koridor
	s.oyuncu.position = Vector3(k.ASN + 0.75, 0.02, 4.2); var h: Vector3 = k.kafesler["3"]["dugme"].global_position; var g0: Vector3 = s.oyuncu.position + Vector3(0, 1.6, 0); s.oyuncu.yonel(rad_to_deg(atan2(-(h.x - g0.x), -(h.z - g0.z))), rad_to_deg(atan2(h.y - s.oyuncu.kamera.global_position.y, Vector2(h.x - g0.x, h.z - g0.z).length()))); await bek(0.8)
	print("HEDEF ", s.oyuncu.hedef.dugum if s.oyuncu.hedef else "yok")
	for b in [true, false]:
		var g := InputEventKey.new(); g.keycode = KEY_E; g.physical_keycode = KEY_E; g.pressed = b
		Input.parse_input_event(g); await bek(0.1)
	s.oyuncu.yonel(20, -10)
	for i in 10:
		await bek(1.0)
		await RenderingServer.frame_post_draw
		print("GEL %d y %.2f açık %s" % [i, k._kabin.position.y, k._kafes_acik])
		get_viewport().get_texture().get_image().save_jpg(kls.path_join("b1_gel%d.jpg" % i), 0.9)
	Input.action_press("ileri"); s.oyuncu.yonel(24, 0); await bek(1.1); Input.action_release("ileri")
	print("GİRDİ ", s.oyuncu.position)
	get_tree().quit()
