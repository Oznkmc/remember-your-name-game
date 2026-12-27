extends Node
## Oyuncunun adı: temizleme, ekler, metinlere geçme, kayıt ve kimlik penceresi. -- <klasör> verilirse kare alır.
var _hata := 0
func ol(a: Variant, b: Variant, ne: String) -> void:
	if a != b:
		_hata += 1
		print("HATA ", ne, ": ", a, " / beklenen ", b)
func _ready() -> void:
	Oyun.test_modu = true
	KarakterDeposu.ad_yolu = "user://test_isim.json"
	if FileAccess.file_exists("user://test_isim.json"): DirAccess.remove_absolute("user://test_isim.json")
	KarakterDeposu.adi_yukle()
	ol(KarakterDeposu.ad, "Deniz", "varsayılan"); ol(KarakterDeposu.ad_secildi, false, "seçilmemiş")
	for x: Array in [["  ayşe ", "Ayşe"], ["irem", "İrem"], ["IŞIL", "Işıl"], ["ali can", "Ali Can"], ["[b]x{1}\"", "Bx"], ["12", ""], ["anna-maria", "Anna-Maria"], ["çok uzun bir ad olsun", "Çok Uzun Bir A"]]:
		ol(KarakterDeposu.ad_temizle(x[0]), x[1], "temizle")
	for x: Array in [["Deniz", "Deniz'in Deniz'i Deniz'e Deniz'de Deniz'den Deniz'le"], ["Ayşe", "Ayşe'nin Ayşe'yi Ayşe'ye Ayşe'de Ayşe'den Ayşe'yle"], ["Murat", "Murat'ın Murat'ı Murat'a Murat'ta Murat'tan Murat'la"], ["Umut", "Umut'un Umut'u Umut'a Umut'ta Umut'tan Umut'la"], ["Özgür", "Özgür'ün Özgür'ü Özgür'e Özgür'de Özgür'den Özgür'le"], ["Işık", "Işık'ın Işık'ı Işık'a Işık'ta Işık'tan Işık'la"], ["Banu", "Banu'nun Banu'yu Banu'ya Banu'da Banu'dan Banu'yla"]]:
		KarakterDeposu.ad_ver(x[0]); ol(KarakterDeposu.isle("{ad:in} {ad:i} {ad:e} {ad:de} {ad:den} {ad:le}"), x[1], "ek")
	KarakterDeposu.ad_ver("irem"); KarakterDeposu.ad = ""; KarakterDeposu.adi_yukle()
	ol(KarakterDeposu.ad, "İrem", "kayıttan"); ol(KarakterDeposu.isle("{AD} ARAL"), "İREM ARAL", "büyük")
	for y in DirAccess.get_files_at("res://veri"): # düz yazıda eski ad kalmasın, tanınmayan yer tutucu olmasın
		if y.ends_with(".json"):
			var m := FileAccess.get_file_as_string("res://veri/" + y)
			if y not in ["diyalog.json", "karakterler.json"]: ol(m.contains("Deniz ") or m.contains("Deniz.") or m.contains("Deniz!"), y == "daire.json" and m.contains("Deniz boyaydı"), y + " içinde ad")
			ol(KarakterDeposu.isle(m).contains("{ad"), false, y + " yer tutucu")
	# pencere
	Arayuz.set_meta("ad_dene", true)
	var a := OS.get_cmdline_user_args()
	for k: Array in [["mehmet", true, "Mehmet"], ["zeynep", false, "Mehmet"], ["", true, "Deniz"]]:
		var bitti := [null]
		(func() -> void: bitti[0] = await Arayuz.ad_sor(true)).call()
		await get_tree().process_frame
		var g: LineEdit = Arayuz._pencere.find_children("*", "LineEdit", true, false)[0]
		g.text = k[0]
		if a.size() > 0 and k[1]:
			await get_tree().create_timer(0.5).timeout; await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(a[0].path_join("ad_%s.jpg" % (k[0] if k[0] != "" else "bos")), 0.92)
		if k[1]: g.text_submitted.emit(k[0])
		else: Arayuz._ad_bitti.emit(false)
		await get_tree().process_frame
		ol(bitti[0], k[1], "pencere sonucu"); ol(KarakterDeposu.ad, k[2], "pencere adı"); ol(Arayuz._pencere, null, "pencere kapandı")
	# dairenin ilk açılışı: ad sorulur, sonra konuşma kutusunda görünür; duraklatmadan değişir
	KarakterDeposu.ad_secildi = false
	var d: Daire = load("res://sahneler/daire_deneme.tscn").instantiate(); add_child(d)
	await get_tree().create_timer(1.0).timeout
	ol(Arayuz._pencere_ad, "ad", "dairede ad sorulur")
	var g: LineEdit = Arayuz._pencere.find_children("*", "LineEdit", true, false)[0]
	Arayuz._ad_bitti.emit(false); await get_tree().process_frame
	ol(Arayuz._pencere_ad, "ad", "ilk soruş geçilmez")
	g.text = "ışıl"; g.text_submitted.emit("ışıl"); await get_tree().process_frame
	ol(Arayuz._pencere_ad, "", "pencere kapanır")
	Arayuz._satir("deniz", "{ad}. {AD}"); await get_tree().process_frame
	ol(Arayuz._ad.text, "Işıl", "konuşma kutusunun etiketi"); ol(Arayuz._metin.text, "Işıl. IŞIL", "satır")
	ol(d.kullanim._basliklar("rapor")[2], "Yazan: Işıl Aral", "evrak")
	Arayuz._yaziliyor = false; Arayuz._ilerledi.emit(); await get_tree().create_timer(3.0).timeout
	Arayuz.diyalogu_birak(); await get_tree().process_frame
	Arayuz.duraklat()
	var b: Button = Arayuz._pencere.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.text.begins_with("Adını"))[0]
	ol(b.text, "Adını değiştir:  Işıl", "duraklatma düğmesi"); b.pressed.emit(); await get_tree().process_frame
	(Arayuz._pencere.find_children("*", "LineEdit", true, false)[0] as LineEdit).text = "cem"; Arayuz._ad_bitti.emit(true); await get_tree().process_frame
	ol(KarakterDeposu.ad, "Cem", "duraklatmadan değişti"); ol(get_tree().paused, false, "oyun sürer")
	if FileAccess.file_exists("user://test_isim.json"): DirAccess.remove_absolute("user://test_isim.json")
	print("SONUÇ: ", "TAMAM" if _hata == 0 else "BAŞARISIZ %d" % _hata)
	get_tree().quit(_hata)
