extends Node3D
## Geliştirme aracı: tarzları yan yana çizip PNG yazar. godot --path . res://testler/goruntu.tscn -- <klasör> [yuz]
func _ready() -> void:
	var arg := OS.get_cmdline_user_args()
	get_window().size = Vector2i(1600, 900)
	var ev := Environment.new()
	ev.background_mode = Environment.BG_COLOR
	ev.background_color = Color("7b7f86")
	ev.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ev.ambient_light_color = Color("8d95ad")
	ev.ambient_light_energy = 0.55
	var we := WorldEnvironment.new(); we.environment = ev; add_child(we)
	var g := DirectionalLight3D.new(); g.rotation_degrees = Vector3(-38, 38, 0); g.light_energy = 1.1; g.light_color = Color("fff0dc"); g.shadow_enabled = true; g.shadow_normal_bias = 2.5; g.directional_shadow_max_distance = 12.0; add_child(g)
	var tarzlar: Array = KarakterDeposu.karakter("deniz")["tarzlar"]
	var kam := Camera3D.new(); add_child(kam)
	var hepsi := []
	for i in 4:
		var m := KarakterModeli.new(); m.kayitli_secimi_kullan = false; add_child(m)
		m.uygula(tarzlar[i]["secim"]); m.position.x = (i - 1.5) * 1.05; hepsi.append(m)
	for is_ in [["on", 0.0, 0], ["yan", 55.0, 0], ["arka", 180.0, 0], ["yuz", 0.0, 1], ["yuzyan", 50.0, 1]]:
		for i in 4:
			hepsi[i].rotation_degrees.y = is_[1]
			hepsi[i].position.x = (i - 1.5) * (0.42 if is_[2] else 1.05)
		kam.fov = 28
		kam.position = Vector3(0, 1.68, 1.95) if is_[2] else Vector3(0, 0.95, 4.6)
		for k in 12: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(arg[0].path_join(is_[0] + ".jpg"), 0.92)
	get_tree().quit()
