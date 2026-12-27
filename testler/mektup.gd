extends Node
## Karşı pencereyle yazışma: bütün dallar, sayımın iki sonu, geri dönüş, kayıt, uzunluk sınırı.
var s: Daire
var hata := 0
func ol(iyi: bool, ne: String) -> void:
	if not iyi:
		hata += 1
		print("HATA ", ne)
func ac() -> KarsiMektup:
	s = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	for i in 4: await get_tree().process_frame
	return s.kullanim.mektup
func git(m: KarsiMektup, sn: float) -> void:
	for i in int(sn * 10.0):
		m.ilerle(0.1)
		s.karsi._process(0.1)
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func tus(q: Key, ctrl := false) -> void:
	for b: bool in [true, false]:
		var o := InputEventKey.new()
		o.physical_keycode = q
		o.keycode = q
		o.pressed = b
		o.ctrl_pressed = ctrl
		Input.parse_input_event(o)
## Yeni kâğıt asılana dek ilerler, okur, metnini verir.
func oku(m: KarsiMektup, en := 420.0) -> String:
	var t := 0.0
	while (m.veri["kagit"] == "" or m.veri["okundu"]) and t < en:
		git(m, 1.0)
		t += 1.0
	ol(t < en, "kâğıt gelmedi (%s)" % m.veri["hal"])
	git(m, 4.0)
	m.okundu()
	return m.veri["kagit"]
func _ready() -> void:
	Oyun.test_modu = true
	var yol := "user://test_daire_komsu.json"
	if FileAccess.file_exists(yol): DirAccess.remove_absolute(yol)
	for x: Array in [["Evet, görüyorum!", true, "Adım Işıl", "Hüsnü bakıyor", true], ["GÖRMÜYORUM", false, "", "kimse", true], ["mavi tren", true, "hayır", "Elif", false]]:
		var m := await ac()
		var sira: Array = m._tab["sira"]
		ol(not Oyun.kosul("kk_yazar"), "okumadan yazılıyor")
		ol(oku(m) == sira[0]["kagit"] and Oyun.kosul("kk_yazar"), "ilk kâğıt")
		m.cevapla(x[0])
		ol(s.kullanim.mektup._kendi.visible, "kâğıdımız camda")
		print("  ", x[0], " -> ", oku(m))
		ol(oku(m) == sira[1]["kagit"], "ikinci soru")
		m.cevapla("Olur" if x[1] else "Hayır, istemem")
		var c := oku(m)
		if x[1]:
			ol(c.contains("ADINIZI"), "ad sorulmadı: " + c)
			m.cevapla(x[2])
			c = oku(m)
			print("  ", x[2], " -> ", c)
			ol(c.begins_with("IŞIL GÖRDÜ") if x[2] != "hayır" else c.begins_with("ADINI VERMEYEN"), "ad cevabı " + c)
		ol(oku(m) == sira[3]["kagit"], "kim bakıyor")
		m.cevapla(x[3])
		print("  ", x[3], " -> ", oku(m))
		# kayıt ortasında kapanıp açılsın
		s.queue_free()
		await get_tree().process_frame
		m = await ac()
		ol(m._kendi.visible and m.veri["gecmis"].size() > 6, "kayıt")
		ol(oku(m) == sira[4]["kagit"], "sayım haberi")
		s.kullanim.acik["d_perde"] = not x[4]
		git(m, 75.0)
		s.kullanim.acik["d_perde"] = false
		if x[4]:
			c = oku(m)
			ol(c == m._tab["sayim"]["tanikli" if m.veri["tanik"] else "taniksiz"], "sayım sonu " + c)
			ol(m._c["isik"] > 0.5, "ışık söndü")
		else:
			git(m, 10.0)
			ol(m.veri["silindi"] and m._c["isik"] < 0.05 and absf(m._c["a"].w) < 0.01, "silinmedi")
			ol(m.veri["kagit"] == m._tab["sayim"]["silindi"], "silindi kâğıdı")
			m.okundu()
			m.cevapla("Orada mısınız?")
			c = oku(m)
			ol(c == m._tab["sayim"]["dondu"] and m._c["isik"] > 0.5, "dönmedi " + c)
		for q: String in ["Nasılsınız?", "kar yağıyor", "Karım nerede", "Duvara kim yazdı?", "bu ne", "Şemsiye", "Ne zaman?", "...", "Şemsiye"]:
			m.cevapla(q)
			c = oku(m)
			ol(not c.contains("{") and c != "", "boş söz")
			if x[4] and x[1]: print("  ", q, " -> ", c)
			if q == "Duvara kim yazdı?": ol(c.contains("BENDEN TANIK ÇIKMAZ"), "duvar sorusu")
		# her söz kâğıda sığar, sözcük bölünmez
		for l: Array in [m._tab["sohbet"].map(func(z: Dictionary) -> String: return z["m"]), m._tab["kendi"], m._tab["sayim"].values()]:
			for z: String in l:
				m._kagit_yaz(m._karsi, z, KarsiMektup.BOY, m._yt)
				ol((m._karsi.get_node("Yazi") as Label3D).pixel_size * 72.0 > 0.030, "yazı küçük: " + z)
		m.yaz()
		m._yazi.text = "a".repeat(200)
		m._yazildi()
		ol(m._yazi.text.length() <= KarsiMektup.SINIR, "sınır %d" % m._yazi.text.length())
		m.yazmayi_birak()
		m.sok()
		ol(not m._kendi.visible and not Oyun.kosul("kk_asili") and not s.oyuncu.kilitli, "söküldü")
		s.queue_free()
		await get_tree().process_frame
		DirAccess.remove_absolute(yol)
	# gerçek zamanda, tuşlarla: kâğıt gelir, iç ses, dürbün, okuma, yazma
	var m := await ac()
	var k := s.kullanim
	m.isle = true
	m.veri["kalan"] = 0.3
	s.oyuncu.position = Vector3(0.3, 0, -2.0)
	s.oyuncu.yonel(3, 0)
	k.acik["d_perde"] = true
	await bek(1.5)
	ol(m.evre == "" and m.veri["kagit"] == "", "perde kapalıyken yazdı")
	k.acik["d_perde"] = false
	await bek(15.0)
	ol(m.veri["kagit"] != "" and k._dendi.has("kk_ilk"), "kâğıdı fark etmedi")
	while Arayuz.mesgul():
		Arayuz._ilerledi.emit()
		await bek(0.1)
	var fov := s.oyuncu.kamera.fov
	s.etkilesimler["x_durbun"].kullan()
	await bek(1.4)
	m._bak(0.0)
	s.oyuncu.bak(m._karsi.global_position)
	await bek(3.5)
	s.oyuncu.bak(null)
	ol(m.veri["okundu"] and s.oyuncu.fare_payi < 0.5 and s.oyuncu.hedef == null, "dürbünle okunmadı")
	tus(KEY_SPACE)
	await bek(1.5)
	ol(not m.bakiyor and k.yer == "" and absf(s.oyuncu.kamera.fov - fov) < 0.5 and s.oyuncu.fare_payi == 1.0 and m._durbun.visible, "dürbün bırakılmadı")
	ol(k._dendi.has("kk_gor"), "okuyunca iç ses")
	while Arayuz.mesgul():
		Arayuz._ilerledi.emit()
		await bek(0.1)
	s.etkilesimler["x_kagitlar"].kullan()
	await bek(0.3)
	ol(m.yaziyor and s.oyuncu.kilitli, "yazma açılmadı")
	tus(KEY_F)
	tus(KEY_TAB)
	await bek(0.2)
	ol(not k.sigara.iciliyor() and not k.cep.acik, "yazarken başka tuş çalıştı")
	tus(KEY_ESCAPE)
	await bek(0.2)
	ol(not m.yaziyor and not get_tree().paused, "Esc")
	s.etkilesimler["x_kagitlar"].kullan()
	m._yazi.text = "Evet"
	tus(KEY_ENTER, true)
	await bek(0.8)
	ol(m.veri["benim"] == "Evet" and m.evre == "oku" and not s.oyuncu.kilitli, "Ctrl+Enter asmadı")
	s.queue_free()
	await get_tree().process_frame
	DirAccess.remove_absolute(yol)
	for id: String in ["kk_ilk", "kk_yine", "kk_gor", "kk_tanik", "kk_ad", "kk_kim", "kk_sayim", "kk_silindi", "kk_dondu", "kk_kaldi"]:
		ol(Oyun.bolum["dugumler"].has(id), "iç ses yok " + id)
	print("SONUÇ mektup: ", "TAMAM" if hata == 0 else "HATA")
	get_tree().quit(mini(hata, 1))
