extends Node
## Dairedeki her eylemi çalıştırır: gramofon, oturma, uzanma, sigara, daktilo ve cevabı, pano, çekmeceler, ışıklar.
var hata := 0
var s: Daire
var k: Kullanim

func ol(b: bool, ad: String) -> void:
	if not b:
		hata += 1
		print("HATA ", ad)

func bek(t: float) -> void: await get_tree().create_timer(t).timeout

func tus(kod: Key, h := "", bas := true) -> void:
	var o := InputEventKey.new()
	o.keycode = kod
	o.physical_keycode = kod
	o.unicode = h.unicode_at(0) if h != "" else 0
	o.pressed = bas
	Input.parse_input_event(o)
	Input.flush_buffered_events()

func kullan(id: String) -> void: (s.etkilesimler[id] as Etkilesim).kullan()

func _ac() -> void:
	s = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	await bek(0.8)
	k = s.kullanim

func _ready() -> void:
	Oyun.test_modu = true
	for y: String in ["pano", "evrak", "kulluk"]:
		if FileAccess.file_exists("user://test_daire_%s.json" % y):
			DirAccess.remove_absolute("user://test_daire_%s.json" % y)
	Engine.time_scale = 3.0
	Arayuz.otomatik = func(_d: String, a: Array) -> int: return a[0]
	await _ac()
	# ilk kullanışta iç ses, ikincide yalnız eylem
	kullan("x_masa1")
	for i in 60:
		if not Arayuz.mesgul():
			await get_tree().process_frame
	ol(Arayuz.mesgul(), "çekmece iç sesi")
	while Arayuz.mesgul():
		await get_tree().process_frame
	kullan("x_masa1")
	await bek(1.0)
	ol(not Arayuz.mesgul(), "ikinci kullanışta sustu")
	for id: String in Oyun.bolum["dugumler"]:
		if not id.begins_with("d_ev"):
			k._dendi[id] = true
	# gramofon
	kullan("d_gramofon")
	await bek(5.0)
	ol(k.plak.playing and k.plak.stream.get_length() > 190.0, "plak çalıyor")
	ol(Ses._calan == "", "arka müzik sustu")
	k.plak.seek(10.0)
	await bek(0.3)
	kullan("d_gramofon")
	await bek(3.5)
	ol(not k.plak.playing and k._plak_ani > 0.02, "plak durdu, yerini tuttu")
	ol(Ses._calan == "buro", "arka müzik döndü")
	# kaldığı yerden / baştan
	var don := k._plak_ani
	ol(don > 2.0, "plak ilerledi %.1f" % don)
	Arayuz.otomatik = func(_d: String, _a: Array) -> int: return 0
	kullan("d_gramofon")
	await bek(6.0)
	ol(k.plak.playing and k._plak_ani > don, "kaldığı yerden sürdü")
	k.plak.seek(90.0)
	await bek(0.5)
	Arayuz.otomatik = func(_d: String, _a: Array) -> int: return 3
	kullan("d_gramofon")
	await bek(1.0)
	ol(k.plak.playing and k._plak_ani > 90.0, "vazgeçince çalmayı sürdürdü")
	Arayuz.otomatik = func(_d: String, _a: Array) -> int: return 1
	kullan("d_gramofon")
	await bek(7.0)
	ol(k.plak.playing and k._plak_ani < 8.0, "çalarken başa alındı %.1f" % k._plak_ani)
	k.plak.seek(120.0)
	await bek(0.5)
	Arayuz.otomatik = func(_d: String, _a: Array) -> int: return 0
	kullan("d_gramofon")
	await bek(3.5)
	ol(not k.plak.playing and k._plak_ani > 119.0, "durdu")
	Arayuz.otomatik = func(_d: String, _a: Array) -> int: return 1
	kullan("d_gramofon")
	await bek(7.0)
	ol(k.plak.playing and k._plak_ani < 8.0, "dururken baştan başladı %.1f" % k._plak_ani)
	Arayuz.otomatik = func(_d: String, a: Array) -> int: return a[0]
	kullan("d_gramofon")
	await bek(3.5)
	k._plak_ani = 0.5
	for i in 5: # art arda basmak bozmasın
		kullan("d_gramofon")
	await bek(12.0)
	ol(k.plak.playing and not k._gr_mesgul, "hızlı basış sonrası çalıyor")
	k.plak.seek(196.8)
	await bek(8.0)
	ol(not k.plak.playing and not k.acik["d_gramofon"], "plak bitince kapandı")
	# oturmak, uzanmak
	var ilk := s.oyuncu.position
	for id: Array in [["d_koltuk", "koltuk", 1.18], ["d_sandalye", "sandalye", 1.20], ["d_yatak", "kenar", 1.14], ["d_yatak", "yatak", 0.76]]:
		kullan(id[0])
		await bek(1.6)
		ol(k.yer == id[1] and absf(s.oyuncu.kamera.global_position.y - id[2]) < 0.03, "oturma " + id[1])
	k.uyu()
	await bek(9.0)
	ol(not s.oyuncu.kilitli and k.yer == "yatak", "uyandı")
	tus(KEY_SPACE)
	tus(KEY_SPACE, "", false)
	await bek(1.6)
	ol(k.yer == "" and s.oyuncu.kamera.global_position.y > 1.6 and s.oyuncu.position.distance_to(ilk) < 0.05, "kalktı")
	# sigara ve defter masada durur; alınmadan kullanılmaz
	ol(s.oynar["paket"][0].visible and s.oynar["defter"][0].visible, "paket ve defter masada")
	tus(KEY_F)
	tus(KEY_F, "", false)
	tus(KEY_TAB)
	await bek(0.5)
	ol(k.sigara.durum == Sigara.YOK and not k.cep.acik and not Arayuz.mesgul(), "almadan kullanılmadı")
	kullan("x_paket")
	kullan("x_defter")
	await bek(0.8)
	ol(not s.oynar["paket"][0].visible and not s.oynar["defter"][0].visible and s.etkilesimler["x_defter"].eylem == "Yerine bırak", "cebe girdi")
	tus(KEY_TAB)
	await bek(0.8)
	ol(k.cep.acik and s.oyuncu.kilitli, "cep defteri açıldı")
	tus(KEY_F, "f")
	tus(KEY_F, "", false)
	ol(k.sigara.durum == Sigara.YOK, "deftere yazarken sigara yanmaz")
	k.cep._yazi.text = "Merdiven neden hacizli?\nRauf Bey'e sor"
	tus(KEY_ESCAPE)
	await bek(0.8)
	ol(not k.cep.acik and not s.oyuncu.kilitli and not get_tree().paused, "Esc yalnız defteri kapattı")
	tus(KEY_F)
	tus(KEY_F, "", false)
	await bek(7.0)
	ol(k.sigara.durum == Sigara.AGIZDA, "sigara ağızda")
	var kalan := k.sigara.kalan
	tus(KEY_F)
	await bek(1.0)
	ol(k.sigara.cekiyor, "çekiyor")
	tus(KEY_F, "", false)
	await bek(0.8)
	ol(k.sigara.kalan < kalan - 0.001, "sigara kısaldı")
	ol(k.sigara.durum == Sigara.ELDE, "ele aldı")
	await bek(9.0)
	ol(k.sigara.durum == Sigara.AGIZDA, "yeniden dudakta")
	k.kullukte_sondur()
	await bek(1.5)
	ol(k.sigara.durum == Sigara.YOK and k.kulluk.izmarit == 1, "söndü")
	# basılı tutulsa da en geç 2 sn sonra üfler; X yere atar, ezer
	await k.sigara_yak()
	await bek(3.0)
	tus(KEY_F)
	var cek_t := 0.0
	while cek_t < 5.0 and k.sigara._uf_t < Sigara.TUTMA - 0.03:
		await get_tree().process_frame
		cek_t += get_process_delta_time()
	ol(cek_t > 1.2 and cek_t < 2.1, "üfleme süresi %.2f" % cek_t)
	print("basıştan üflemeye %.2f sn" % cek_t)
	await bek(1.5)
	tus(KEY_F, "", false)
	tus(KEY_X)
	tus(KEY_X, "", false)
	await bek(0.2)
	while k.sigara.iciliyor() or s.oyuncu.kilitli: await get_tree().process_frame
	ol(k._yerdeki.size() == 1 and k.kulluk.izmarit == 1, "yere atıldı, küllüğe gitmedi")
	if k._yerdeki.size() == 1:
		var iz: Node3D = k._yerdeki[0]
		ol(iz.global_position.y < 0.03 and iz.global_position.y > 0.0, "yerde %.3f" % iz.global_position.y)
		ol((iz.get_node("kor") as MeshInstance3D).material_override.emission_energy_multiplier < 0.1, "koru söndü")
		ol(Vector2(iz.global_position.x - s.oyuncu.position.x, iz.global_position.z - s.oyuncu.position.z).length() < 0.6, "önünde")
	ol((s.oyuncu.beden as GercekDeniz).ez_k < 0.01, "ayağı yerine döndü")
	# daktilo: seç, yaz, yolla, cevabı oku
	var dk := k.daktilo
	ol(not dk._kagit.visible, "makine boş duruyor")
	kullan("d_daktilo")
	await bek(1.0)
	while not dk.acik:
		await get_tree().process_frame
	await bek(1.0)
	for h: String in "Kalorifer ığüşöç EF":
		tus(KEY_A, h)
		await bek(0.04)
	ol(dk.satirlar[-1] == "Kalorifer ığüşöç EF", "harfler: " + str(dk.satirlar))
	ol(s.oyuncu.kilitli and not Arayuz.mesgul(), "yazarken oyun tuşları çalışmıyor")
	tus(KEY_BACKSPACE)
	ol(dk.satirlar[-1].ends_with("E") and dk.silik.size() == 1, "silme izi")
	for i in 60:
		tus(KEY_BACKSPACE)
	ol(dk.satir() == dk.bas, "başlık silinmez")
	for h: String in "bir iki üç dört beş altı yedi sekiz dokuz on soğuk":
		tus(KEY_A, h)
	ol(dk.satirlar.all(func(m: String) -> bool: return m.length() <= Daktilo.SUTUN), "satır taşmaz")
	tus(KEY_ESCAPE)
	await bek(0.6)
	ol(not dk.acik and not Arayuz.mesgul() and k.yer == "sandalye", "Esc sandalyeye döndürdü")
	kullan("d_daktilo")
	await bek(1.2)
	ol(dk.acik and dk.satir() > dk.bas, "yarım kâğıt bekliyordu")
	tus(KEY_TAB)
	await bek(3.0)
	ol(not dk.acik and not dk._kagit.visible and k.evrak["bekleyen"].size() == 2, "dilekçe gitti")
	ol("Üşüdüğünüz" in str(k.evrak["bekleyen"]), "cevap konuya uygun: " + str(k.evrak["bekleyen"]))
	k.evrak["kalan"] = 0.1
	await bek(1.5)
	ol(s.oynar["zarf"].visible and s.etkilesimler["d_cevap"].acik(), "zarf geldi")
	kullan("d_cevap")
	ol(Arayuz.mesgul(), "cevap okundu")
	while Arayuz.mesgul():
		await get_tree().process_frame
	ol(not s.oynar["zarf"].visible, "zarf kalktı")
	k.kalk()
	# pano
	kullan("d_pano")
	await bek(2.0)
	var p := k.pano
	ol(p.acik, "pano açıldı")
	p.yeni("sari")
	var id := p.yazilan
	for h: String in "Ayakkabısı ıslak":
		tus(KEY_A, h)
	tus(KEY_ENTER)
	tus(KEY_A, "?")
	ol(p.bul(id)["metin"] == "Ayakkabısı ıslak\n?", "nota yazıldı")
	tus(KEY_ESCAPE)
	ol(p.acik and p.yazilan < 0, "Esc önce yazıyı bitirir")
	# defter: yalnız öğrenilen çıkar, tıklayınca kalem yazar, elle yazmakla karışabilir
	var satirlar := func() -> Array: return p.defter._liste.find_children("*", "Button", true, false).map(func(b: Button) -> String: return b.get_meta("metin"))
	p.defter.bilinen.clear(); p.defter.notum = ""
	p.yeni("mavi")
	var df := p.yazilan
	ol(p.defter.goster and satirlar.call().size() == p.defter._veri["kalem"].size(), "boş defterde yalnız kalem ucu")
	p.bitir()
	ol(not p.defter.goster, "defter kapandı")
	Arayuz.goruldu.emit("d_e_anne")
	ol("atolye" in FileAccess.get_file_as_string(p.yol), "öğrenilen hemen kaydedildi")
	Arayuz.goruldu.emit("d_e_anne")
	p.yaz(df)
	ol("filtre atölyesi" in satirlar.call() and "1412 adım" not in satirlar.call() and p.defter.bilinen.count("atolye") == 1, "yalnız duyulan yazıldı")
	for b: Button in p.defter._liste.find_children("*", "Button", true, false):
		if b.get_meta("metin") == "filtre atölyesi":
			await bek(1.5)
			var orta := b.get_global_transform_with_canvas() * (b.size * 0.5) # gerçek tıklama
			for bas: bool in [true, false]:
				var f := InputEventMouseButton.new()
				f.button_index = MOUSE_BUTTON_LEFT
				f.pressed = bas
				f.position = orta
				f.global_position = orta
				get_viewport().push_input(f, true)
			ol(p.yazilan == df, "deftere tıklamak yazıyı bitirmez")
			break
	p.sec("gece çıkıyor")
	await bek(1.6)
	ol(p.bul(df)["metin"] == "filtre atölyesi, gece çıkıyor", "seçilen yazıldı: " + p.bul(df)["metin"])
	p.sec("neden?", true)
	tus(KEY_A, "x")
	ol(p.bul(df)["metin"] == "filtre atölyesi, gece çıkıyor neden?x", "elle yazınca sıradaki tamamlandı")
	for i in 20:
		p.sec("mühürlü ölüm kâğıdı")
	p.bitir()
	ol(p.bul(df)["metin"].length() <= Pano.HARF_COK and p._sira == "", "kâğıt taşmadı")
	for x: Dictionary in p.defter._veri["ogrenilen"]:
		for u: String in x["d"]:
			ol(Oyun.bolum["dugumler"].has(u), "defter düğümü " + u)
	ol(p.defter._gecti("Ece", "Ece, neden?") and not p.defter._gecti("Ece", "Ece'nin annesi"), "kullanılmış satır ayrımı")
	p.kaldir(df)
	p._atilan.clear()
	p.bagla(0, id)
	p.bagla(id, 0)
	ol(p.ipler.size() == 1, "tek ip")
	p.kaldir(id)
	ol(p.ipler.is_empty() and p.bul(id).is_empty(), "söküldü")
	p.geri_as()
	ol(p.ipler.size() == 1 and p.bul(id)["renk"] == "sari", "geri asıldı")
	await bek(0.6)
	tus(KEY_ESCAPE)
	await bek(1.5)
	ol(not p.acik and not s.oyuncu.kilitli and not s.oyuncu.oturuyor, "panodan çekildi")
	# geri kalan her şey iki kez
	for e: String in s.etkilesimler:
		if e.begins_with("cop_") or e in ["d_gramofon", "d_koltuk", "d_sandalye", "d_yatak", "d_daktilo", "d_pano", "d_cevap", "d_pencere", "d_sepet", "d_kapi", "x_paket", "x_durbun", "x_kagitlar"]:
			continue
		for i in 2:
			kullan(e)
			await bek(0.4)
			while Arayuz.mesgul():
				await get_tree().process_frame
	ol(s.oynar["lamba"].visible and s.oynar["ampul"].visible, "ışıklar geri yandı")
	await bek(6.0)
	# tozlar kendiliğinden kalkar
	var tz := k.toz.kalkis
	await bek(34.0)
	ol(k.toz.kalkis > tz, "toz kendiliğinden kalktı")
	# kapatıp açınca pano ve evrak yerinde
	k.pano.defter.notum = "Merdiven neden hacizli?"
	k.pano.kaydet()
	s.queue_free()
	await bek(0.3)
	await _ac()
	ol(k.pano.bul(id).get("metin", "") == "Ayakkabısı ıslak\n?" and k.pano.ipler.size() == 1, "pano kaydı")
	ol("atolye" in k.pano.defter.bilinen, "defter kaydı")
	ol(k.pano.defter.notum == "Merdiven neden hacizli?" and not k.pano.cepte["sigara"] and s.oynar["paket"][0].visible, "defter notu, paket yine masada")
	ol(k.evrak["dosya"].size() == 1, "evrak kaydı")
	s.queue_free()
	await bek(0.2)
	for y: String in ["pano", "evrak", "kulluk"]:
		DirAccess.remove_absolute("user://test_daire_%s.json" % y)
	Ses.muzik("", 0.01)
	await bek(0.3)
	print("SONUÇ kullanım: ", "TAMAM" if hata == 0 else "BAŞARISIZ %d" % hata)
	get_tree().quit()
