extends Node3D
## Gerçekçi yüzleri tek başına gösterir: -- <klasör>
func _ready() -> void:
	Oyun.test_modu = true
	var kls := OS.get_cmdline_user_args()[0]
	var w := WorldEnvironment.new(); var o := Environment.new(); o.background_mode = Environment.BG_COLOR; o.background_color = Color("2b2e33"); o.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; o.ambient_light_color = Color("7d8796"); o.ambient_light_energy = 0.35; o.tonemap_mode = Environment.TONE_MAPPER_AGX; w.environment = o; add_child(w)
	for a: Array in [[Vector3(-0.8, 2.2, 1.4), Color("ffd9b0"), 1.5], [Vector3(1.2, 1.6, -0.6), Color("9db8ff"), 1.6], [Vector3(1.6, 1.7, 1.6), Color("ffe8d0"), 0.5]]:
		var l := OmniLight3D.new(); l.position = a[0]; l.light_color = a[1]; l.light_energy = a[2]; l.omni_range = 7; add_child(l)
	var kam := Camera3D.new(); add_child(kam); kam.fov = 24; kam.make_current()
	var k := KarakterDeposu.karakter("deniz")
	var b := KarakterModeli.new(); b.kayitli_secimi_kullan = false; add_child(b)
	await get_tree().process_frame
	var y := GercekYuz.new(b.iskelet); y.katman = 1; add_child(y)
	var sira: Array = k["tarzlar"].map(func(t: Dictionary) -> Dictionary: return t["secim"].duplicate())
	for e: Array in [["yorgun", "yandan", "kisa", ""], ["kemikli", "topuz", "", ""], ["koseli", "", "kirli", ""], ["yarali", "geriye", "keci", "gozluk"]]:
		var s: Dictionary = sira[0].duplicate(); s["yuz"] = e[0]; s["sac"] = e[1]; s["sakal"] = e[2]; s["gozluk"] = e[3]; s["sac_rengi"] = "kahve"; sira.append(s)
	var lev := Image.create(1920, 1080 * 2, false, Image.FORMAT_RGB8)
	var i := 0
	for s: Dictionary in sira:
		b.uygula(s); b.basi_gizle()
		for ad: String in b._yuzeyler:
			if b._yuzeyler[ad].layers == 4: b._yuzeyler[ad].visible = false
		y.giy(s, k)
		for ac: float in [12.0, 62.0]:
			var a := deg_to_rad(ac)
			kam.look_at_from_position(Vector3(sin(a) * 0.95, 1.68, cos(a) * 0.95 + 0.03), Vector3(0, 1.655, 0.03))
			y._kirp_t = 9.0; y._kirp = 0.0; b._zaman = 3.0
			for q in 6: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var g := get_viewport().get_texture().get_image(); g.convert(Image.FORMAT_RGB8)
			lev.blit_rect(g.get_region(Rect2i(g.get_width() / 2 - 240, g.get_height() / 2 - 270, 480, 540)), Rect2i(0, 0, 480, 540), Vector2i((i % 4) * 480, (i / 4) * 540)); i += 1
	lev.save_jpg(kls.path_join("yuzler.jpg"), 0.93)
	get_tree().quit()
