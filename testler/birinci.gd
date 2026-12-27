extends Node
## Birinci kat: asansörle inilir, gezilir, merdivenden çıkılır, ip çözülür, asansör iki kat arasında doğru çalışır.
var hata := 0
var s: Daire
var k: DaireKoridor
var o: Oyuncu
func ol(b: bool, ad: String) -> void:
	if not b:
		hata += 1
		print("HATA ", ad)
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func sus() -> void:
	for i in 2:
		while Arayuz.mesgul() or k.mesgul or k.yolda or k.birinci._mesgul or k.birinci._dinliyor:
			await get_tree().process_frame
		await bek(0.2)
func yuru(x: float, z: float, ad := "", sinir := 9.0) -> void:
	var t := 0.0
	Input.action_press("ileri")
	while Vector2(x - o.position.x, z - o.position.z).length() > 0.14 and t < sinir:
		o.yonel(rad_to_deg(atan2(-(x - o.position.x), -(z - o.position.z))))
		await get_tree().process_frame
		t += get_process_delta_time()
	Input.action_release("ileri")
	if ad != "":
		ol(t < sinir, "yürüyüş: %s %s" % [ad, o.position])
func bas(kod: int) -> void:
	k.e["k_asansor"].kullan()
	await bek(1.2)
	ol(k.dugmede, "düğmelere eğildi")
	var g := InputEventKey.new()
	g.keycode = kod
	g.pressed = true
	k._input(g)
	await bek(0.6)
func tus(kod: int) -> void:
	for b in [true, false]:
		var g := InputEventKey.new()
		g.keycode = kod
		g.physical_keycode = kod
		g.pressed = b
		Input.parse_input_event(g)
		await get_tree().process_frame
## Çağrılan kabin hep aynı yöne, sıçramadan yürür; oyuncu katta bekler.
func izle(id: String, yon: float) -> void:
	k.e[id].kullan()
	while not k.yolda:
		await get_tree().process_frame
	await bek(1.0)
	var y: float = k._kabin.position.y
	var ters := 0.0
	var sic := 0.0
	while k.yolda:
		await get_tree().physics_frame
		var f: float = k._kabin.position.y - y
		y += f
		ters = maxf(ters, -f * yon)
		sic = maxf(sic, absf(f))
	ol(ters < 0.001 and sic < 0.12, "kabin düz geldi: ters %.3f, sıçrama %.3f" % [ters, sic])
	await sus()
	ol(k._kafes_acik and k.kafesler[k.kat]["c"].disabled, "gelince kafes açıldı")
func _ready() -> void:
	Oyun.test_modu = true
	Engine.time_scale = 3.0
	Arayuz.otomatik = func(_d: String, a: Array) -> int: return a[0]
	s = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	await bek(1.0)
	k = s._koridor
	o = s.oyuncu
	await KapiGec.cik(k)
	# merdivenle iniş baştan açık: üçten doğrudan bire
	ol(not k.e.has("k_merdiven"), "merdivende söz yok")
	ol(not k.birinci.visible, "yukarıdayken birinci kat çizilmez")
	await yuru(-8.6, 4.78, "merdiven ağzı")
	await yuru(-12.5, 4.78, "ilk iniş")
	await yuru(-12.5, 3.75, "sahanlık")
	await yuru(-8.6, 3.75, "üçten bire")
	ol(absf(o.position.y + 3.2) < 0.06 and k.birinci.visible, "doğrudan birinci kat %s" % o.position)
	await yuru(-12.5, 3.75)
	await yuru(-12.5, 4.78)
	await yuru(-8.6, 4.78, "birden üçe")
	ol(absf(o.position.y) < 0.05, "doğrudan üçüncü kat %s" % o.position)
	await yuru(-8.6, 4.4)
	# asansörle iniş
	await izle("k_cagir", 1.0)
	ol(k.kat == "3" and not k.e["k_cagir"].acik() and k.e["k_kafes"].acik(), "kabin üçte")
	await yuru(k.ASN, 4.2, "asansörün önü")
	await yuru(k.ASN, 2.1, "kabine giriş")
	await bek(0.3)
	ol(k.disarida and k.visible, "kabindeyken koridor görünür %s" % o.position)
	await bas(KEY_1)
	await sus()
	ol(k.kat == "3", "kafes açıkken gitmedi")
	k._kafes()
	await sus()
	# kâğıtlar: eğilir, doğrulur; parça ele gelir, yerine konur
	k.e["k_asn_duyuru"].kullan()
	await bek(1.5)
	ol(k._duyuruda and o.kilitli, "duyuruya eğildi")
	await tus(KEY_SPACE)
	await bek(1.5)
	ol(not k._duyuruda and not o.kilitli, "duyurudan çekildi")
	var py := k._parca.position
	k.e["k_asn_gazete"].kullan()
	await bek(1.8)
	ol(k._parca.global_position.distance_to(o.kamera.global_position) < 0.6 and not o.kilitli, "parça elde")
	await tus(KEY_SPACE)
	await bek(1.5)
	ol(not k._parca_elde and k._parca.position.distance_to(py) < 0.001, "parça yerine kondu")
	# ikinci kat: durur, kafesi açılır, ardı duvardır
	await bas(KEY_2)
	await sus()
	ol(k.kat == "2" and absf(o.position.y + 46.6) < 0.05, "ikinci katta %s" % o.position)
	ol(not k.birinci.visible and not k._ust_gizli.is_empty() and k.e["k2_kafes"].acik(), "ikide öteki katlar çizilmez")
	ol(k._kafes_acik, "ikide kafes kendiliğinden açıldı")
	await yuru(k.ASN, 4.4, "", 2.0)
	ol(o.position.z < 3.2 and absf(o.position.y + 46.6) < 0.05, "duvar geçirmez %s" % o.position)
	k.e["k2_duvar"].kullan()
	await sus()
	await yuru(k.ASN, 2.1, "kabine dönüş")
	k._kafes()
	await sus()
	await bas(KEY_3)
	await sus()
	ol(k.kat == "3" and absf(o.position.y) < 0.05 and k._ust_gizli.is_empty() and not k._kapak3.visible, "ikiden üçe %s" % o.position)
	k._kafes()
	await sus()
	await bas(KEY_2)
	await sus()
	k._kafes()
	await sus()
	await bas(KEY_1)
	ol(k.yolda and not o.kilitli, "yola çıktı, oyuncu serbest")
	var enk := 0.0
	while k.yolda:
		await get_tree().physics_frame
		enk = maxf(enk, absf(o.position.y - k._kabin.position.y))
	ol(enk < 0.06, "oyuncu kabinle birlikte indi, sapma %.3f" % enk)
	await bek(0.5)
	ol(k.kat == "1" and absf(o.position.y + 3.2) < 0.05, "birinci katta %s" % o.position)
	ol(k.birinci.visible and not k._ust_gizli.is_empty() and not s.oynar["lamba"].is_visible_in_tree(), "yalnız birinci kat çiziliyor")
	ol(k.e["k1_kafes"].acik() and not k.e["k1_cagir"].acik(), "bu katın kafesi")
	await sus()
	ol(k._kafes_acik, "birde kafes açıldı")
	k._kafes()
	await sus()
	await bas(KEY_Z)
	await sus()
	ol(k.kat == "1" and absf(k._kabin.position.y + 3.2) < 0.001, "zemine inmedi")
	k._kafes()
	await sus()
	await yuru(k.ASN + 0.1, 4.0, "kabinden çıkış")
	await yuru(4.0, 3.75, "koridorun ucuna", 20.0)
	ol(absf(o.position.y + 3.2) < 0.05 and o.zemin_sesi in ["hali", "ahsap"], "zemin %s %s" % [o.position, o.zemin_sesi])
	for id: String in k.e:
		if not id.begins_with("b1_"):
			continue
		var n: Etkilesim = k.e[id]
		ol(n.acik() and n.etiket != "", "açık: " + id)
		for i in 2:
			n.kullan()
			await bek(0.4)
			await sus()
		ol(not o.kilitli, "kilit kalmadı: " + id)
	# bu katta iç ses yok
	for id: String in Oyun.bolum["dugumler"]:
		if id.begins_with("b1_"):
			for q: Array in Oyun.bolum["dugumler"][id]["satir"]:
				ol(q[0] != "ic", "iç ses var: " + id)
	# bakınca bulunur mu
	for q: Array in [["b1_11", Vector3(-4.5, 0, 4.5), 0, -8], ["b1_12", Vector3(-2.15, 0, 4.0), 180, -8], ["b1_13", Vector3(0.9, 0, 4.4), 0, -8], ["b1_14", Vector3(3.15, 0, 4.0), 180, -8], ["b1_saat", Vector3(-2.0, 0, 4.3), 0, 4], ["b1_gramofon", Vector3(4.75, 0, 3.72), -76, -34], ["b1_perde", Vector3(4.6, 0, 4.0), -96, 0], ["b1_inis", Vector3(-8.3, 0, 4.75), 90, -8], ["k_asn_duyuru", Vector3(-6.2, 0, 2.2), -14, -4], ["k_asn_gazete", Vector3(-6.6, 0, 1.75), 145, -62]]:
		o.position = q[1] + Vector3(0, -3.2, 0)
		o.yonel(q[2], q[3])
		await bek(0.4)
		ol(o.hedef == k.e[q[0]], "bakınca bulunur: %s, bulunan %s" % [q[0], o.hedef.dugum if o.hedef else "yok"])
	# zemine inen kol kapalı, çıkan kol açık
	o.position = Vector3(-8.4, -3.2, 4.75)
	await yuru(-10.0, 4.78, "", 2.0)
	ol(o.position.x > -9.4 and o.position.y > -3.25, "demir kapı durdurdu %s" % o.position)
	await yuru(-8.7, 3.75, "merdiven ağzı")
	await yuru(-12.5, 3.75, "birinci kol")
	ol(absf(o.position.y + 1.6) < 0.06, "sahanlık %s" % o.position)
	await yuru(-12.5, 4.78, "sahanlık dönüşü")
	await yuru(-8.5, 4.78, "çıkış")
	await bek(0.3)
	ol(absf(o.position.y) < 0.05 and not k.birinci.visible, "merdiven doğrudan üçe çıktı %s" % o.position)
	# aşağıda açık bırakılan kafes: çağırınca kapanır, kabin gelir
	ol(k.e["k_cagir"].acik(), "yukarıdan çağrılır")
	await izle("k_cagir", 1.0)
	ol(k.kat == "3" and not k.kafesler["1"]["acik"] and not k.kafesler["1"]["c"].disabled, "kabin geri geldi, alt kafes kapalı")
	# ip çözükken merdivenden de inilir
	await yuru(-9.0, 4.78, "ip ağzı")
	await yuru(-12.5, 4.78, "iniş")
	await yuru(-12.5, 3.75, "dönüş")
	await yuru(-8.6, 3.75, "birinci kata yürüyerek")
	ol(absf(o.position.y + 3.2) < 0.06, "yürüyerek indi %s" % o.position)
	# küllük ve izmarit bu kata bağlanır
	ol(k.taraf(o.position) == k.birinci, "eşya bu katta kalır")
	await yuru(-12.5, 3.75)
	await yuru(-12.5, 4.78)
	await yuru(-8.6, 4.78, "yeniden yukarı")
	await KapiGec.gir(k)
	await bek(0.6)
	ol(not k.disarida and not k.visible and s.oynar["lamba"].is_visible_in_tree(), "eve döndü")
	print("SONUÇ birinci: %s, hata %d" % ["TAMAM" if hata == 0 else "BAŞARISIZ", hata])
	get_tree().quit(mini(hata, 1))
