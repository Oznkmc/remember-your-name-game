extends Node
## Asansör yolculuğunun kare süresi, iki sıçrama dâhil.
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func _ready() -> void:
	Oyun.test_modu = true
	Oyun.hava_kur("kar")
	var s: Daire = load("res://sahneler/daire_deneme.tscn").instantiate(); s.anlati = false; add_child(s)
	Arayuz.ortu_ayarla(0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await bek(1.0)
	var k := s._koridor
	k._cagir("3"); await bek(10.0); k._kafes(); await bek(1.3)
	s.oyuncu.position = Vector3(k.ASN, 0.02, 1.75); s.oyuncu.yonel(180, -4); await bek(1.0)
	for h: String in ["1", "3"]:
		k._git(h)
		var n := 0; var en := 0.0; var b := Time.get_ticks_usec(); var o := b
		while k.yolda:
			await get_tree().process_frame
			var t := Time.get_ticks_usec(); en = maxf(en, (t - o) / 1000.0); o = t; n += 1
		print("YOL %s: ortalama %.1f ms, en uzun %.1f ms, %.0f MB" % [h, (o - b) / 1000.0 / n, en, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	get_tree().quit()
