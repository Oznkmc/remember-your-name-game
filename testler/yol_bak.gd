extends Node
## Asansörle inerken kabinin içinden kareler: -- <klasör>
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func _ready() -> void:
	var kls: String = OS.get_cmdline_user_args()[0]
	Oyun.test_modu = true
	Oyun.hava_kur("kar")
	var s: Daire = load("res://sahneler/daire_deneme.tscn").instantiate(); s.anlati = false; add_child(s)
	Arayuz.ortu_ayarla(0)
	await bek(0.8)
	s.oyuncu.set_process_unhandled_input(false)
	var k := s._koridor
	k._cagir("3"); await bek(10.0); k._kafes(); await bek(1.3)
	s.oyuncu.position = Vector3(k.ASN, 0.02, 1.75); s.oyuncu.yonel(180, -4); await bek(0.5)
	k._git("2")
	for i in 5:
		await kare(kls, "yol%d" % i)
		await bek(1.25)
	await bek(1.2)
	k._kafes(); await bek(1.6)
	await kare(kls, "duvar")
	k._kafes(); await bek(1.6)
	k._git("1")
	for i in 5:
		await bek(1.3)
		await kare(kls, "in%d" % i)
	await bek(2.5)
	s.oyuncu.position = Vector3(k.ASN, -3.18, 2.55); s.oyuncu.yonel(-8, -6); await bek(0.6)
	await kare(kls, "icerisi")
	k.e["k_asn_duyuru"].kullan(); await bek(1.8); await kare(kls, "duyuru")
	k._duyuru_birak(); await bek(1.2)
	s.oyuncu.position = Vector3(k.ASN + 0.1, -3.18, 1.7); s.oyuncu.yonel(150, -48); await bek(0.6)
	await kare(kls, "yerde")
	k.e["k_asn_gazete"].kullan(); s.oyuncu.yonel(150, -10); await bek(2.0); await kare(kls, "parca")
	get_tree().quit()
func kare(kls: String, ad: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(kls.path_join("b1_%s.jpg" % ad), 0.92)
