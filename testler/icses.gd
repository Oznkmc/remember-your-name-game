extends Node
## İç ses: tıklamasız akar, oyuncu serbesttir, kesilince etkisi kaybolmaz, okunmadan geçmez, kaydı varsa süresine uyar.
var hata := 0
func ol(x: bool, ad: String) -> void:
	if not x:
		hata += 1
		print("HATA ", ad)
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func bas(k: int, sure := 0.1) -> void: # gerçek tuş olayı
	for b: bool in [true, false]:
		var o := InputEventKey.new()
		o.physical_keycode = k as Key
		o.keycode = k as Key
		o.pressed = b
		Input.parse_input_event(o)
		await bek(sure)
func tus(k: int) -> void:
	for b: bool in [true, false]:
		var o := InputEventKey.new()
		o.physical_keycode = k as Key
		o.keycode = k as Key
		o.pressed = b
		Input.parse_input_event(o)
		await bek(0.05)

func _ready() -> void:
	Oyun.test_modu = true
	# bütün iç ses satırları: parçalar eksiksiz, okunacak boyda ve sürede
	var n := 0
	var uzun := 0
	for f: String in ["bolum1", "daire", "bolme", "komsu"]:
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://veri/%s.json" % f))
		var g: Dictionary = j.get("dugumler", j)
		for id: String in g:
			if not (g[id] is Dictionary and g[id].has("satir")): continue
			for s: Array in g[id]["satir"]:
				if s[0] != "ic": continue
				n += 1
				var p: Array = Arayuz._parcala(s[1], 0.0)
				ol(" ".join(p.map(func(q: Array) -> String: return q[0])) == s[1].strip_edges(), "parça eksik: " + id)
				for q: Array in p:
					uzun = maxi(uzun, q[0].length())
					ol(q[1] >= q[0].length() / 16.0 and q[1] >= 1.7, "kısa süre %s: %s" % [id, q])
	print("iç ses satırı ", n, ", en uzun parça ", uzun)
	ol(uzun <= 125, "uzun parça")
	var s: Daire = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	await bek(1.0)
	while Arayuz.soz():
		Arayuz.akisi_kes()
		await bek(0.1)
	var o := s.oyuncu
	var dg: Dictionary = Oyun.bolum["dugumler"]
	dg["t1"] = {"satir": [["ic", "Birinci söz burada."], ["ic", "İkinci söz de burada."]], "etki": ["bayrak:t_bir"]}
	dg["t2"] = {"satir": [["ic", "Başka bir söz."]], "etki": ["bayrak:t_iki"]}
	dg["t3"] = {"satir": [["ic", "Kendi geçer."], ["deniz", "Bu tıklama bekler."]]}
	dg["t4"] = {"satir": [["ic", "Olay var."]], "git": "t5"}
	dg["t5"] = {"satir": [["ic", "Sonra olay."]], "etki": ["olay:t_yok"]}
	# yürürken akar
	o.position = Vector3(0.3, 0, -0.6)
	o.yonel(0, 0)
	await bek(0.3)
	var y := o.position
	var t0 := Time.get_ticks_msec()
	Arayuz.diyalog("t1")
	ol(Arayuz.akiyor and not Arayuz.mesgul() and Arayuz.soz() and Arayuz._panel.visible, "serbest akar")
	await bas(KEY_S, 0.6)
	ol(o.position.distance_to(y) > 0.25, "iç ses sürerken yürünür %.2f" % o.position.distance_to(y))
	ol(Arayuz._metin.text == "Birinci söz burada.", "ilk satır")
	while Arayuz.akiyor: await get_tree().process_frame
	var sure := (Time.get_ticks_msec() - t0) / 1000.0
	ol(sure > 3.5 and sure < 5.5, "süre %.1f" % sure)
	ol(Oyun.kosul("t_bir"), "etkisi işledi")
	await bek(0.5)
	ol(not Arayuz._panel.visible, "alt yazı söndü")
	# yeni söz eskisini keser, eskinin etkisi kalır
	Oyun.bayrak.erase("t_bir")
	Arayuz.diyalog("t1")
	await bek(0.3)
	Arayuz.diyalog("t1")
	ol(Arayuz._metin.text == "Birinci söz burada." and Arayuz._akan == "t1", "aynı söz baştan başlamaz")
	Arayuz.diyalog("t2")
	ol(Oyun.kosul("t_bir") and Arayuz._metin.text == "Başka bir söz." and Arayuz.akiyor, "kesildi, etkisi kaldı")
	# duraklatınca ve pencere açıkken bekler
	var kal := Arayuz._parca_t
	get_tree().paused = true
	await get_tree().create_timer(0.5, true).timeout
	ol(absf(Arayuz._parca_t - kal) < 0.1 and Arayuz._panel.modulate.a == 0.0, "duraklayınca durur")
	get_tree().paused = false
	# boşluk geçer
	await tus(KEY_SPACE)
	ol(not Arayuz.akiyor and Oyun.kosul("t_iki"), "boşluk geçer")
	# kişiyle konuşurken: iç ses geçer, söz bekler
	await bek(0.5)
	Arayuz.diyalog("t3")
	ol(Arayuz.diyalogda, "karışık konuşma bağlar")
	await bek(3.0)
	ol(Arayuz._kim == "deniz", "iç ses kendi geçti")
	await bek(4.0)
	ol(Arayuz.diyalogda, "Deniz'in sözü tıklama bekler")
	Arayuz._ilerledi.emit()
	await bek(0.2)
	Arayuz.diyalog("t4")
	ol(Arayuz.diyalogda, "olaya giden iç ses bağlar")
	await bek(5.0)
	ol(not Arayuz.diyalogda, "o da tıklamasız biter")
	# eğilip bakarken yürüyünce göz döner, söz sürer
	var e := Etkilesim.new("t1", "Sınama")
	s.add_child(e)
	e.egil(o.kamera.global_position + Vector3(0, -0.3, 0), o.position)
	Arayuz.diyalog("t1", e)
	ol(Arayuz.diyalogda and o._egil != null, "eğildi")
	await bek(0.5)
	await bas(KEY_S)
	ol(Arayuz.akiyor and not Arayuz.diyalogda and o._egil == null, "yürüyünce serbest")
	while Arayuz.akiyor: await get_tree().process_frame
	# üstünde yazı olan şey, söz bitse de önünde kalır
	e.okunur = true
	Arayuz.diyalog("t1", e)
	await bek(6.0)
	ol(Arayuz.diyalogda and Arayuz._bekliyor and not Arayuz._panel.visible and o._egil != null, "okunurken kalır")
	await bas(KEY_S)
	await bek(0.1)
	ol(not Arayuz.soz() and o._egil == null, "kıpırdayınca çekilir")
	# ses kaydı: satır onun süresince kalır
	Arayuz.icses_yolu = "res://sesler/mirilti/%s.%s"
	dg["deniz"] = {"satir": [["ic", "Kaydı olan söz."]]}
	var kayit: AudioStream = load("res://sesler/mirilti/deniz_0.wav")
	Arayuz.diyalog("deniz")
	ol(Arayuz._dublaj.playing and absf(Arayuz._parca_t - kayit.get_length() - 0.35) < 0.05, "kaydın süresi")
	Arayuz.akisi_kes()
	ol(not Arayuz._dublaj.playing, "kesilince ses susar")
	Arayuz.icses_yolu = "res://sesler/icses/%s.%s"
	# gerçek kayıtlar: hepsi bir satırın, eşyanın bütün satırları kayıtlı, sesi ve süresi yerinde
	var kayitli := {}
	for f: String in ResourceLoader.list_directory("res://sesler/icses") if DirAccess.dir_exists_absolute("res://sesler/icses") else PackedStringArray():
		var ad := f.get_basename()
		var d := ad.left(ad.rfind("_"))
		var no := int(ad.substr(ad.rfind("_") + 1))
		var st: Array = dg.get(d, {}).get("satir", [])
		ol(no < st.size() and st[no][0] == "ic", "sahipsiz kayıt: " + f)
		kayitli.get_or_add(d, {})[no] = true
		var sn: float = (load("res://sesler/icses/" + f) as AudioStream).get_length()
		if no < st.size():
			var hs: float = st[no][1].length() / sn
			ol(hs > 5.0 and hs < 19.0, "kayıt süresi %s: %.1f sn, %.1f harf/sn" % [f, sn, hs])
			for q: Array in Arayuz._parcala(st[no][1], sn):
				ol(q[1] > 0.7, "parça hızlı geçer: " + f)
	for d: String in kayitli:
		for no in dg[d]["satir"].size():
			ol(dg[d]["satir"][no][0] != "ic" or kayitli[d].has(no), "yarısı kayıtsız: %s_%d" % [d, no])
	for d: String in dg:
		if d.length() > 2 and kayitli.has(d):
			ol(dg[d]["satir"].filter(func(q: Array) -> bool: return q[0] == "ic").size() == 1, "birden çok iç ses: " + d)
	print("kayıtlı düğüm ", kayitli.size())
	ol(not kayitli.has("d_cevap"), "metni değişen satırın kaydı olmaz")
	var dj := {}
	for f: String in ["daire", "bolme"]:
		var j2: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://veri/%s.json" % f))
		dj.merge(j2.get("dugumler", j2))
	for d: String in dj:
		if d != "d_cevap" and dj[d] is Dictionary and dj[d].get("satir", []).any(func(q: Array) -> bool: return q[0] == "ic"):
			ol(kayitli.has(d), "kayıtsız: " + d)
	var eski_ayar: float = Oyun.ayar["dublaj"]
	Oyun.ayar["dublaj"] = 0.25
	Oyun.ayar_uygula(false)
	ol(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Dublaj")) - linear_to_db(0.25)) < 0.1, "iç ses sürgüsü")
	Oyun.ayar["dublaj"] = eski_ayar
	Oyun.ayar_uygula(false)
	if kayitli.has("d_giris"):
		Arayuz.diyalog("d_giris")
		ol(Arayuz._dublaj.playing and Arayuz._dublaj.bus == "Dublaj", "giriş dublajlı")
		await bek(0.6)
		var once := Arayuz._dublaj.get_playback_position()
		get_tree().paused = true
		await get_tree().create_timer(0.5, true).timeout
		ol(absf(Arayuz._dublaj.get_playback_position() - once) < 0.15, "duraklayınca ses de durur")
		get_tree().paused = false
		Arayuz.akisi_kes()
		await bek(0.2)
		var eski_ad := KarakterDeposu.ad
		KarakterDeposu.ad = "Sınama"
		ol(Arayuz._kayit("d_giris_0", false) != null and Arayuz._kayit("d_giris_0", true) == null, "başka ad kayıtsız")
		KarakterDeposu.ad = eski_ad
	for b: String in ["Muzik", "Efekt"]:
		var bi := AudioServer.get_bus_index(b)
		var var_mi := false
		for i in AudioServer.get_bus_effect_count(bi):
			var fx := AudioServer.get_bus_effect(bi, i)
			var_mi = var_mi or (fx is AudioEffectCompressor and fx.sidechain == &"Dublaj")
		ol(var_mi, "konuşurken çekilir: " + b)
	# yarıda bırakmak
	Arayuz.diyalog("t1")
	Arayuz.diyalogu_birak()
	ol(not Arayuz.soz(), "bırakıldı")
	await bek(0.5)
	ol(not Arayuz._panel.visible and not o.kilitli, "temiz")
	print("SONUÇ iç ses: %s, hata %d" % ["TAMAM" if hata == 0 else "BAŞARISIZ", hata])
	get_tree().quit(mini(hata, 1))
