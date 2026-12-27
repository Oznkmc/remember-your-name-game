extends Node
## Plak seçme: liste, kılıftan seçme, baştan başlama, değiştirirken durdurma. Klasör verilirse kare de alır: -- <klasör>
var hata := 0
var s: Daire
var k: Kullanim
var kls := ""
var kare_no := 0
func ol(b: bool, ad: String) -> void:
	if not b:
		hata += 1
		print("HATA ", ad)
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func kare(ad: String) -> void:
	if kls != "":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(kls.path_join("pl_%s.jpg" % ad), 0.92)
func sec(dugum_sira: Dictionary) -> void:
	Arayuz.otomatik = func(ad: String, a: Array) -> int: return dugum_sira.get(ad, a[0])
	s.etkilesimler["d_gramofon"].kullan()
func hazir(sure := 14.0) -> void:
	await bek(0.3)
	var t := 0.0
	while k._gr_mesgul and t < sure:
		await get_tree().process_frame
		t += get_process_delta_time()
	ol(t < sure, "gramofon takılmadı")
	await bek(0.3)
func calar(ad: String, ne: String) -> void:
	ol(k.plak.playing and k.plak_ad == ad and k.plak.stream.resource_path.ends_with(ad + ".ogg") and k._plak_ani < 4.0, "%s: çalan %s, yer %.1f" % [ne, k.plak_ad, k._plak_ani])
	var tb: Node3D = s.oynar["plak"]
	for x: String in Kullanim.PLAKLAR:
		var n: Node3D = k._disk[x]
		ol(n.get_parent() == (tb if x == ad else k._kilif[x]) and n.scale.is_equal_approx(Vector3.ONE), "%s: %s yerinde" % [ne, x])
		ol(s.etkilesimler["x_plak_" + x].acik() == (x != ad), "%s: %s kılıfı" % [ne, x])
	ol(k._disk[ad].position.is_equal_approx(Vector3(0, 0.178, 0)), "%s: tablada ortalı %s" % [ne, k._disk[ad].position])
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	kls = a[0] if a.size() else ""
	Oyun.test_modu = true
	s = load("res://sahneler/daire_deneme.tscn").instantiate(); s.anlati = false; add_child(s)
	Arayuz.ortu_ayarla(0)
	await bek(1.0)
	k = s.kullanim
	for id: String in Oyun.bolum["dugumler"]: k._dendi[id] = true
	if kls != "":
		s.oyuncu.position = Vector3(1.75, 0.02, 0.62); s.oyuncu.yonel(-92, -14); await bek(1.0); await kare("0")
		k.plak_sec("koy_yalan")
		for i in 9: await bek(0.42); await kare("d%d" % i)
		await hazir(); await kare("son")
		s.oyuncu.position = Vector3(2.15, 0.02, 0.30); s.oyuncu.yonel(-92, -18); await bek(0.8); await kare("bak")
		s.oyuncu.set_process_unhandled_input(false)
		for i in 12: # yavaş kayan bakış: üst üste binen yüzeyler titrerse kareden kareye benek çıkar
			s.oyuncu.position.z = 0.16 + i * 0.0005; s.oyuncu.yonel(-90, -12); s.oyuncu.kamera.fov = 30.0; await kare("t%d" % i)
		s.oyuncu.position = Vector3(2.2, 0.02, 0.62); s.oyuncu.yonel(-78, -14); await bek(0.5)
		Arayuz.otomatik = Callable()
		s.etkilesimler["d_gramofon"].kullan(); await bek(1.2); await kare("menu")
		get_tree().quit(); return
	ol(k.plak_ad == "rodrigo" and not k.plak.playing, "başta susuyor")
	sec({"d_plak_sec": 1}); await hazir(); calar("ayisigi", "listeden Beethoven")
	# bakınca kılıf bulunur; tabladakinin kılıfı bulunmaz
	for q: Array in [["rodrigo", -0.12], ["ayisigi", 0.165], ["yalan", 0.45]]:
		s.oyuncu.position = Vector3(1.95, 0.02, q[1])
		await bek(0.3)
		var f: Vector3 = Vector3(3.27, 1.25, q[1]) - s.oyuncu.kamera.global_position
		s.oyuncu.yonel(-90, rad_to_deg(atan2(f.y, f.x)))
		await bek(0.4)
		var n: Etkilesim = s.etkilesimler["x_plak_" + q[0]]
		ol((s.oyuncu.hedef == n) == (q[0] != "ayisigi"), "bakış %s: %s" % [q[0], s.oyuncu.hedef.dugum if s.oyuncu.hedef else "yok"])
	# yandan bakınca Rodrigo, kavanoza bakınca Hüsnü
	for q: Array in [[0.40, Vector3(3.27, 1.28, -0.10), "x_plak_rodrigo"], [-0.15, Vector3(2.90, 1.18, -0.22), "d_balik"], [0.40, Vector3(2.90, 1.18, -0.22), "d_balik"]]:
		s.oyuncu.position = Vector3(1.95, 0.02, q[0])
		await bek(0.3)
		var f: Vector3 = q[1] - s.oyuncu.kamera.global_position
		s.oyuncu.yonel(rad_to_deg(atan2(-f.x, -f.z)), rad_to_deg(atan2(f.y, Vector2(f.x, f.z).length())))
		await bek(0.4)
		ol(s.oyuncu.hedef == s.etkilesimler[q[2]], "yandan %s: %s" % [q[2], s.oyuncu.hedef.dugum if s.oyuncu.hedef else "yok"])
	ol(k.plak.stream.get_length() > 350.0, "bütün bölüm %.0f" % k.plak.stream.get_length())
	k.plak.seek(200.0); await bek(0.4)
	sec({"d_plak_calar": 2, "d_plak_sec": 0}); await hazir(); calar("rodrigo", "çalarken değişti, baştan")
	k.plak.seek(100.0); await bek(0.4)
	s.etkilesimler["x_plak_ayisigi"].kullan(); await hazir(); calar("ayisigi", "kılıftan seçildi, baştan")
	k.plak.seek(120.0); await bek(0.4)
	sec({"d_plak_calar": 2, "d_plak_sec": 1}); await hazir(); calar("ayisigi", "aynı plak seçilince baştan")
	k.plak.seek(150.0); await bek(0.4)
	sec({"d_plak_calar": 0}); await hazir()
	ol(not k.plak.playing and k._plak_ani > 149.0, "durdu")
	sec({"d_plak_durur": 0}); await hazir()
	ol(k.plak.playing and k._plak_ani > 149.0, "kaldığı yerden sürdü")
	sec({"d_plak_calar": 0}); await hazir()
	sec({"d_plak_durur": 2, "d_plak_sec": 0}); await hazir(); calar("rodrigo", "yarıda duran değişti, baştan")
	sec({"d_plak_calar": 2, "d_plak_sec": 2}); await hazir(); calar("yalan", "listeden Yalan")
	k.plak.seek(60.0); await bek(0.4)
	s.etkilesimler["x_plak_rodrigo"].kullan(); await hazir(); calar("rodrigo", "Yalan'dan Rodrigo'ya")
	# kılıflar birbirine değmez: titreme olmasın
	for x: String in Kullanim.PLAKLAR:
		for y: String in Kullanim.PLAKLAR:
			if x < y:
				var ara := absf((k._kilif[x].global_position - k._kilif[y].global_position).dot(k._kilif[x].global_basis.z))
				ol(ara > 0.018, "%s ile %s arası %.3f" % [x, y, ara])
	# değişirken fikir değiştirmek
	k.plak_sec("koy_ayisigi"); await bek(1.2); k.plak_sec("koy_rodrigo"); await hazir(22.0); calar("rodrigo", "değişirken geri dönüldü")
	k.plak_sec("koy_ayisigi"); await bek(1.2); s.etkilesimler["d_gramofon"].kullan(); await hazir(22.0)
	ol(not k.plak.playing and k.plak_ad == "ayisigi" and Ses._calan == "buro", "değişirken durduruldu")
	sec({"d_plak_sec": 1}); await hazir(); calar("ayisigi", "sonra başladı")
	k.plak.seek(355.6); await bek(3.5)
	ol(not k.plak.playing and not k.acik["d_gramofon"], "bitince kapandı")
	print("SONUÇ plak: %s, hata %d" % ["TAMAM" if hata == 0 else "BAŞARISIZ", hata])
	get_tree().quit(mini(hata, 1))
