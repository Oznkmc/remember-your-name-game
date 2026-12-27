extends Node
## Diyalog kutusunu her konuşanla ve seçenek türüyle çizer: ... testler/diyalog.tscn -- <klasör>
func _ready() -> void:
	var yol: String = OS.get_cmdline_user_args()[0]
	var a := ColorRect.new()
	a.color = Color("5a5550")
	a.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(a)
	Arayuz._ortu.modulate.a = 0.0
	var uzun := {}
	for k: String in Oyun.bolum["dugumler"]:
		for s: Array in Oyun.bolum["dugumler"][k].get("satir", []):
			if (s[1] as String).length() > (uzun.get(s[0], "") as String).length():
				uzun[s[0]] = s[1]
	await get_tree().create_timer(1.0).timeout
	var n := 0
	for k: String in uzun:
		a.color = Color("5a5550") if n % 2 else Color("1d2026")
		Arayuz._satir(k, uzun[k])
		await get_tree().create_timer(0.5).timeout
		Arayuz._yaziliyor = false
		Arayuz._metin.visible_characters = -1
		Arayuz._yazi_bitti()
		await _cek(yol, n)
		if k == "ic":
			print(Arayuz._panel.visible, Arayuz._panel.get_global_rect(), Arayuz._tutanak.get_global_rect(), Arayuz._tutanak.modulate, Arayuz._metin.get_global_rect(), Arayuz._metin.text.left(20), " kök ", (Arayuz._panel.get_parent() as Control).size)
		n += 1
	Oyun.kanitlar.assign(["makbuz"])
	for s: Array in [["kadir", "e_kadir_sor"], ["riza", "a_riza_sor"], ["nur", "g_karar"], ["ic", "k_bekleyen"]]:
		Arayuz._satir(s[0], "Kısa bir söz.")
		Arayuz._sec(s[1], Oyun.bolum["dugumler"][s[1]]["sec"])
		await get_tree().create_timer(0.6).timeout
		(Arayuz._secenekler.get_child(1) as Button).mouse_entered.emit()
		await get_tree().create_timer(0.3).timeout
		await _cek(yol, n)
		n += 1
	get_tree().quit()

func _cek(yol: String, n: int) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(yol.path_join("dy_%02d.jpg" % n), 0.93)
