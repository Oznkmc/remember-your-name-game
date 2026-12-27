extends Node
## Açık pencerenin, ortalıktaki şişelerin ve dolu sepetin hızı.
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func olc(ad: String) -> void:
	var b := Time.get_ticks_usec(); var en := 0
	for i in 180:
		var a := Time.get_ticks_usec(); await get_tree().process_frame; en = maxi(en, Time.get_ticks_usec() - a)
	print("%s: ortalama %.1f ms, en uzun %.1f ms" % [ad, (Time.get_ticks_usec() - b) / 180000.0, en / 1000.0])
func _ready() -> void:
	Oyun.test_modu = true; Oyun.hava_kur("kar"); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0
	var s: Daire = load("res://sahneler/daire_deneme.tscn").instantiate(); s.anlati = false; add_child(s); Arayuz.ortu_ayarla(0); await bek(2.0)
	s.oyuncu.set_process_unhandled_input(false)
	var c := s.kullanim.cop
	s.oyuncu.position = Vector3(1.0, 0, -2.35); s.oyuncu.yonel(-5, -8); await bek(1.5); await olc("pencere kapalı")
	s.kullanim.pencere_ac(true); await bek(2.0); await olc("pencere açık, kar giriyor")
	for i in 7: c._sepete_sise(c._sise_yap("bira", c.ic), "bira")
	for i in 19: c._sise_ekle(c._sise_yap("bira", s), "bira", Transform3D(Basis(), Vector3(-1.6 + 0.25 * (i % 6), 0, -0.6 + 0.3 * (i / 6))))
	s.oyuncu.position = Vector3(-1.0, 0, 2.0); s.oyuncu.yonel(-12, -22); await bek(1.5); await olc("yirmi şişe, oda")
	get_tree().quit()
