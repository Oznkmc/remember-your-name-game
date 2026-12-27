extends Node
## Boş şişe ve izmarit: elde kalır, bakılan yere bırakılır, geri alınır, çöpe atılır, kaydedilir. Klasör verilirse kare alır: -- <klasör>
var hata := 0
var s: Daire
var k: Kullanim
var kls := ""
func ol(b: bool, ad: String) -> void:
	if not b:
		hata += 1
		print("HATA ", ad)
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func kare(ad: String) -> void:
	if kls != "":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(kls.path_join("cp_%s.jpg" % ad), 0.92)
func sag() -> void:
	var o := InputEventMouseButton.new()
	o.button_index = MOUSE_BUTTON_RIGHT; o.pressed = true
	Input.parse_input_event(o)
func tus(t: Key) -> void:
	for b: bool in [true, false]:
		var o := InputEventKey.new()
		o.physical_keycode = t; o.keycode = t; o.pressed = b
		Input.parse_input_event(o)
func bak(p: Vector3, h: Vector3) -> void:
	s.oyuncu.position = p
	await bek(0.25)
	var f := h - s.oyuncu.kamera.global_position
	s.oyuncu.yonel(rad_to_deg(atan2(-f.x, -f.z)), rad_to_deg(atan2(f.y, Vector2(f.x, f.z).length())))
	await bek(0.35)
func sol_bekle() -> void:
	await bek(0.1)
	while k.sol.mesgul: await get_tree().process_frame
	await bek(0.5)
func ac() -> void:
	s = load("res://sahneler/daire_deneme.tscn").instantiate(); s.anlati = false; add_child(s)
	Arayuz.ortu_ayarla(0)
	await bek(1.0)
	k = s.kullanim
	s.oyuncu.set_process_unhandled_input(false) # oynayanın faresi karışmasın
	for id: String in Oyun.bolum["dugumler"]: k._dendi[id] = true
func bira(yudum := 4) -> void:
	await bak(Vector3(-2.1, 0, 1.55), Vector3(-2.9, 0.85, 1.45))
	if not k.acik.get("d_buzdolabi", false):
		s.etkilesimler["d_buzdolabi"].kullan(); await bek(1.0)
	k._bira_yudum = 4 - yudum
	s.etkilesimler["d_bira"].kullan()
	await sol_bekle()
	while k.sol.n and not k.sol.bos():
		k.sol.yudum(); await sol_bekle()
func son_iz() -> Node3D: return k.cop.izmaritler[-1]
func sigara(kal := 0.0085) -> void:
	k.pano.cepte["sigara"] = true
	await k.sigara_yak()
	await bek(2.6)
	k.sigara.kalan = kal
	await bek(3.5)
const SEPET_DUR := Vector3(1.75, 0, 0.0)
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	kls = a[0] if a.size() else ""
	Oyun.test_modu = true
	for y: String in ["pano"]:
		if FileAccess.file_exists("user://test_daire_%s.json" % y): DirAccess.remove_absolute("user://test_daire_%s.json" % y)
	Engine.time_scale = 2.0 if kls == "" else 1.6
	await ac()
	var c := k.cop
	ol(s.oynar["paket"][0].visible and s.etkilesimler["x_paket"].acik(), "paket masada")
	await bak(Vector3(0.45, 0, -0.35), Vector3(0.375, 0.80, -1.31)); await kare("paket")
	ol(s.oyuncu.hedef == s.etkilesimler["x_paket"], "pakete bakılıyor")
	ol(c.siseler.size() == 1, "koltuğun yanındaki boş")
	# bitmemiş bira yerine döner
	if kls == "":
		await bak(Vector3(-2.1, 0, 1.55), Vector3(-2.9, 0.85, 1.45))
		s.etkilesimler["d_buzdolabi"].kullan(); await bek(1.0)
		var b0: Vector3 = s.oynar["biralar"][0].global_position
		s.etkilesimler["d_bira"].kullan(); await sol_bekle()
		ol(k.sol.n and not k.sol.bos(), "yarım bira elde"); sag(); await sol_bekle()
		ol(k.sol.n == null and s.oynar["biralar"][0].global_position.distance_to(b0) < 0.001 and c.siseler.size() == 1, "yarım bira dolaba döndü")
	await bira(2 if kls == "" else 1)
	ol(k.sol.bos() and k.icilen == 1, "biten şişe elde")
	await kare("bos_elde")
	await bek(1.0); ol(k.sol.bos(), "kendiliğinden bırakılmadı")
	k.sol.birak(); await bek(0.3); ol(k.sol.bos(), "oyun kendisi bırakmaz")
	s.etkilesimler["d_bira"].kullan(); await bek(0.5); ol(k.sol.bos() and k.icilen == 1, "elde boş varken yenisi alınmadı")
	# üç ayrı yere
	var yerler := [["yer", Vector3(-1.2, 0, 1.4), Vector3(-1.25, 0, 0.45), 0.0], ["masa", Vector3(0.6, 0, -0.1), Vector3(0.95, 0.79, -1.20), 0.79], ["çekmeceli", Vector3(2.0, 0, 0.1), Vector3(2.75, 1.09, 0.05), 1.09]]
	for i in yerler.size():
		var y: Array = yerler[i]
		await bak(y[1], y[2]); sag(); await sol_bekle()
		ol(k.sol.n == null and c.siseler.size() == 2, "%s: bırakıldı" % y[0])
		var n: Node3D = c.siseler[-1]
		var p := n.global_position
		ol(absf(p.y - y[3]) < 0.03 and Vector2(p.x - y[2].x, p.z - y[2].z).length() < 0.25 and n.global_basis.y.y > 0.99, "%s: %s" % [y[0], p])
		await kare("sise_" + ["yer", "masa", "dolap"][i])
		await bak(y[1], p + Vector3(0, 0.10, 0))
		ol(s.oyuncu.hedef == n.get_meta("e"), "%s: şişeye bakılıyor (%s)" % [y[0], s.oyuncu.hedef.dugum if s.oyuncu.hedef else "yok"])
		(n.get_meta("e") as Etkilesim).kullan(); await sol_bekle()
		ol(k.sol.bos() and c.siseler.size() == 1, "%s: geri alındı" % y[0])
	# duvara bakınca dibine
	await bak(Vector3(-0.9, 0, 1.9), Vector3(-0.9, 1.2, 2.9)); sag(); await sol_bekle()
	print("duvara bakınca: ", c.siseler[-1].global_position if k.sol.n == null else "sığmadı")
	if k.sol.n == null: (c.siseler[-1].get_meta("e") as Etkilesim).kullan(); await sol_bekle()
	# daktiloda aşağı iner, sonra geri gelir
	k._daktiloya_otur(); await bek(1.5); ol(k.sol.n and k.sol._in > 0.95, "daktiloda indi"); k.daktilo.kapat(); await bek(0.8); k.kalk(); await bek(1.5)
	ol(k.sol.bos() and k.sol._in < 0.05, "geri geldi")
	# sepete: sağ tık ve E
	await bak(SEPET_DUR, Vector3(1.87, 0.18, -1.02))
	var se: Etkilesim = s.etkilesimler["d_sepet"]
	ol(s.oyuncu.hedef == se and se.eylem == "Şişeyi at", "sepet yazısı " + se.eylem)
	await kare("sepet_once")
	sag(); await sol_bekle(); await bek(0.4)
	ol(c.sepette == ["bira"] and k.sol.n == null and c.siseler.size() == 1, "şişe çöpte")
	ol(se.eylem == "Eline al", "sepet alınabilir")
	await kare("sepet_1")
	(c.siseler[0].get_meta("e") as Etkilesim).kullan(); await sol_bekle(); await kare("eski_elde")
	await bak(SEPET_DUR, Vector3(1.87, 0.18, -1.02)); se.kullan(); await sol_bekle(); await bek(0.4)
	ol(c.sepette == ["bira", "eski"] and c.siseler.is_empty(), "eski şişe de çöpte")
	# sigara biter, elde kalır
	await bak(Vector3(-0.6, 0, 1.2), Vector3(-0.9, 0.9, 0.0))
	await sigara()
	var iz0 := k.kulluk.izmarit
	ol(k.sigara.durum == Sigara.BITIK and k.sigara.bitik_hazir() and k.sigara.el.visible and not k.sigara._duman.yanik, "biten sigara elde")
	await kare("izmarit_elde")
	tus(KEY_F); await bek(0.5); ol(k.sigara.durum == Sigara.BITIK, "elde izmarit varken yakılmaz")
	await bak(Vector3(-0.6, 0, 1.2), Vector3(-0.75, 0.0, -0.1)); tus(KEY_X); await bek(1.6)
	ol(k.sigara.durum == Sigara.YOK and c.izmaritler.size() == 1 and not s.oyuncu.kilitli, "yere atıldı")
	if c.izmaritler.size():
		var p := son_iz().global_position
		ol(Vector2(p.x + 0.75, p.z + 0.1).length() < 0.12 and p.y < 0.04 and p.y > 0.0, "baktığı yerde %s" % p)
		await bak(Vector3(-0.6, 0, 0.75), p); await kare("izmarit_yer")
		ol(s.oyuncu.hedef == son_iz().get_meta("e"), "izmarite bakılıyor")
		(son_iz().get_meta("e") as Etkilesim).kullan(); await bek(1.6)
		ol(k.sigara.bitik_hazir() and c.izmaritler.is_empty(), "yerden alındı")
	await bak(SEPET_DUR, Vector3(1.87, 0.18, -1.02)); ol(se.eylem == "İzmariti at", "sepet: " + se.eylem)
	se.kullan(); await bek(1.2); ol(c.sepette_iz == 1 and k.sigara.durum == Sigara.YOK, "izmarit çöpte")
	await kare("sepet_2")
	# yanan sigara önce söner
	await sigara(0.03); await bak(SEPET_DUR, Vector3(1.87, 0.18, -1.02)); ol(se.eylem == "Sigarayı söndür, at", "yanan: " + se.eylem)
	tus(KEY_X); await bek(4.0); ol(c.sepette_iz == 2 and k.sigara.durum == Sigara.YOK, "yanan sigara sönüp atıldı")
	# küllüğe
	await sigara(); await bak(Vector3(0.45, 0, -0.45), k.kulluk.global_position + Vector3(0, 0.03, 0))
	ol(s.oyuncu.hedef == k.kulluk.e and k.kulluk.e.eylem == "İzmariti at", "küllük yazısı"); k.kulluk.e.kullan(); await bek(1.2)
	ol(k.kulluk.izmarit == iz0 + 1 and k.sigara.durum == Sigara.YOK, "izmarit küllükte")
	# sepet dolar: söylenir, çöp elde kalır
	while not c.dolu():
		var tr: String = ["bira", "gazoz", "sarap"][c.sepette.size() % 3]
		c._sepete_sise(c._sise_yap(tr, c.ic), tr)
	await bek(0.2); await bak(SEPET_DUR, Vector3(1.87, 0.18, -1.02)); await kare("sepet_dolu")
	ol(se.etiket == "Çöp sepeti (dolu)" and se.eylem == "Eline al", "dolu yazısı")
	var dolu0 := c.hacim()
	c._sise_ekle(c._sise_yap("bira", s), "bira", Transform3D(Basis(), Vector3(-0.4, 0, 1.3))); c._sise_al(c.siseler[-1]); await sol_bekle()
	sag(); await bek(0.8)
	ol(k.sol.bos() and c.hacim() == dolu0 and "dolu" in k._hatirlat.text, "dolu denildi, şişe elde: " + k._hatirlat.text); await kare("dolu_soz")
	await bak(Vector3(-0.6, 0, 1.2), Vector3(-0.9, 0, 0.2)); sag(); await sol_bekle(); ol(k.sol.n == null, "başka yere kondu")
	# sepeti al, pencereyi aç, boşalt
	await bak(SEPET_DUR, Vector3(1.87, 0.18, -1.02)); se.kullan(); await bek(1.3); await kare("sepet_elde")
	ol(c.tasiyor and not se.acik(), "sepet elde")
	var pn: Etkilesim = s.etkilesimler["x_pencere"]
	await bak(Vector3(0.7, 0, -0.3), Vector3(1.06, 1.6, -2.9)); pn.kullan(); await bek(0.3); ol(not k.pencere_acik, "uzaktan açılmaz")
	await bak(Vector3(1.0, 0, -2.35), Vector3(1.06, 1.55, -2.9)); ol(s.oyuncu.hedef == pn and pn.eylem == "Aç", "pencereye bakılıyor"); await kare("pen_kapali")
	s.oyuncu.position.z = -2.35; await bek(0.2)
	pn.kullan(); await bek(1.6); ol(k.pencere_acik and pn.eylem == "Boşalt", "açıldı: " + pn.eylem); await kare("pen_acik")
	pn.kullan()
	for i in 8: await bek(0.33 if kls == "" else 0.28); await kare("dok%d" % i)
	while c._sepet_mesgul: await get_tree().process_frame
	ol(c.hacim() == 0 and not c.kagit and c.tasiyor, "boşaldı"); await bek(2.0); ol(c._dusen.is_empty(), "düşenler sokakta")
	pn.kullan(); await bek(0.4); ol("boş" in k._hatirlat.text, "zaten boş")
	await kare("bos_sepet")
	await bak(Vector3(1.75, 0, 0.0), Vector3(1.80, 0, -0.75)); sag(); await bek(1.4)
	ol(not c.tasiyor and se.acik() and k.sol.n == null and not k.sol.mesgul and absf(c.ic.global_position.y) < 0.03, "sepet bırakıldı %s" % c.ic.global_position); await kare("sepet_yerde")
	await bak(Vector3(1.0, 0, -2.35), Vector3(1.06, 1.55, -2.9)); ol(pn.eylem == "Kapat", "kapat yazısı"); pn.kullan(); await bek(1.5); ol(not k.pencere_acik and k._pen_ses.is_empty(), "kapandı")
	await kare("pen_son")
	c._sepete_sise(c._sise_yap("bira", c.ic), "bira"); c.siseler.map(func(x: Node3D) -> void: c._sil(x)); c.siseler.clear(); c.izmaritler.map(func(x: Node3D) -> void: c._sil(x)); c.izmaritler.clear()
	var sy0: Vector3 = c.ic.global_position
	# koridorda ve birinci katta
	if kls == "":
		for q: Array in [["k", 0.0], ["b", -3.2]]:
			c._sise_ekle(c._sise_yap("bira", s), "bira", Transform3D(Basis(), Vector3(-0.4, 0, 1.3))); c._sise_al(c.siseler[-1]); await sol_bekle()
			await bak(Vector3(-1.5, q[1], 4.3), Vector3(-2.5, q[1], 4.3)); sag(); await sol_bekle()
			ol(k.sol.n == null and c._kok_adi(c.siseler[-1].get_parent()) == q[0] and absf(c.siseler[-1].global_position.y - q[1]) < 0.04, "kat %s: %s" % [q[0], c.siseler[-1].global_position])
			await sigara(); await bak(Vector3(-1.5, q[1], 4.3), Vector3(-2.3, q[1], 4.5)); tus(KEY_X); await bek(1.6)
			ol(c.izmaritler.size() == 1 and absf(son_iz().global_position.y - q[1]) < 0.05 and c._kok_adi(son_iz().get_parent()) == q[0], "kat %s izmarit" % q[0])
			for x: Node3D in [c.siseler.pop_back(), c.izmaritler.pop_back()]: c._sil(x)
	# kayıt
	c._sise_ekle(c._sise_yap("bira", s), "bira", Transform3D(Basis(), Vector3(-0.4, 0, 1.0)))
	await sigara(); await bak(Vector3(-0.6, 0, 1.2), Vector3(-0.75, 0.0, 0.2)); tus(KEY_X); await bek(1.6)
	var y0: Vector3 = son_iz().global_position
	var n0 := c.sepette.size()
	ol(k.pano.cepte["sigara"], "paket cepte")
	s.queue_free(); await bek(0.3); await ac(); c = k.cop
	ol(c.siseler.size() == 1 and c.siseler[0].global_position.distance_to(Vector3(-0.4, 0, 1.0)) < 0.001, "şişe yerinde kaldı")
	ol(c.izmaritler.size() == 1 and c.izmaritler[0].global_position.distance_to(y0) < 0.001, "izmarit yerinde kaldı")
	ol(c.sepette.size() == n0 and c.sepette_iz == 0 and not c.kagit and c.ic.global_position.distance_to(sy0) < 0.001, "sepet kaydı %d %d" % [c.sepette.size(), c.sepette_iz])
	ol(s.oynar["paket"][0].visible and not k.pano.cepte["sigara"], "açılışta paket yine masada")
	print("SONUÇ cop: %s, hata %d" % ["TAMAM" if hata == 0 else "BAŞARISIZ", hata])
	get_tree().quit(mini(hata, 1))
