extends Node3D
## Deniz'in yüz adaylarını yan yana çeker: önden, yandan ve aile fotoğraflarındaki gibi arkadan. -- <klasör>
const ADAY := [
	["A", "yorgun", "kivircik", "kirli", "kahve"], ["B", "yorgun", "geriye", "kisa", "kahve"],
	["C", "kemikli", "kivircik", "", "siyah"], ["D", "kemikli", "geriye", "biyik", "siyah"],
	["E", "koseli", "kivircik", "kisa", "kahve"], ["F", "yarali", "kivircik", "kirli", "siyah"]]

func _ready() -> void:
	Oyun.test_modu = true
	var kls := OS.get_cmdline_user_args()[0]
	var w := WorldEnvironment.new()
	var o := Environment.new()
	o.background_mode = Environment.BG_COLOR
	o.background_color = Color("2b2e33")
	o.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	o.ambient_light_color = Color("8d8f96")
	o.ambient_light_energy = 0.45
	o.tonemap_mode = Environment.TONE_MAPPER_AGX
	w.environment = o
	add_child(w)
	for a: Array in [[Vector3(-0.8, 2.2, 1.4), Color("ffd9b0"), 1.5], [Vector3(1.6, 1.7, 1.6), Color("ffe8d0"), 0.6], [Vector3(0.9, 2.0, -1.4), Color("ffdcb4"), 1.3]]:
		var l := OmniLight3D.new()
		l.position = a[0]
		l.light_color = a[1]
		l.light_energy = a[2]
		l.omni_range = 7
		add_child(l)
	var kam := Camera3D.new()
	add_child(kam)
	kam.fov = 27
	kam.make_current()
	var k := KarakterDeposu.karakter("deniz")
	var b := GercekDeniz.new() # daire bağlı değilken yalnız durur
	b.kayitli_secimi_kullan = false
	add_child(b)
	await get_tree().process_frame
	b.yuz.katman = 1
	var lev := Image.create(960, 6 * 400, false, Image.FORMAT_RGB8)
	for i in ADAY.size():
		var s: Dictionary = k["tarzlar"][3]["secim"].duplicate()
		s["yuz"] = ADAY[i][1]
		s["sac"] = ADAY[i][2]
		s["sakal"] = ADAY[i][3]
		s["sac_rengi"] = ADAY[i][4]
		s["gozluk"] = ""
		b.uygula(s)
		for e: GercekEl in b._bos_el:
			e.visible = false
		for j in 3:
			var a := deg_to_rad([10.0, 62.0, 168.0][j])
			kam.look_at_from_position(Vector3(sin(a) * 1.0, 1.68, cos(a) * 1.0 + 0.03), Vector3(0, 1.685, 0.03))
			b.yuz._kirp_t = 9.0
			b.yuz._kirp = 0.0
			for q in 8:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var g := get_viewport().get_texture().get_image()
			g.convert(Image.FORMAT_RGB8)
			g = g.get_region(Rect2i(g.get_width() / 2 - 240, g.get_height() / 2 - 300, 480, 600))
			g.resize(320, 400, Image.INTERPOLATE_LANCZOS)
			lev.blit_rect(g, Rect2i(0, 0, 320, 400), Vector2i(j * 320, i * 400))
	lev.save_png(kls.path_join("aday_ham.png"))
	get_tree().quit()
