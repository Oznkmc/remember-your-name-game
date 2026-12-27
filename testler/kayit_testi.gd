extends Node
## Başsız test: parçalar, tarzlar, kaydetme, bozuk kayıt ve oyunun kaydı kullanması.
var _hata := 0

func _ready() -> void:
	KarakterDeposu.kayit_yolu = "user://test_kayit.json"
	DirAccess.remove_absolute(KarakterDeposu.kayit_yolu)
	KarakterDeposu.yukle()
	var k := KarakterDeposu.karakter("deniz")
	_yaz('{"deniz": {"yuz": "yarali", "sac": "topuz"}}')
	_bekle_ki(KarakterDeposu.secim("deniz") == k["sabit"], "tek Deniz: eski kayıt görünüşü değiştirmez")
	DirAccess.remove_absolute(KarakterDeposu.kayit_yolu)
	KarakterDeposu.serbest = true # arşivdeki tipler ve seçim ekranı da bozulmasın
	KarakterDeposu.yukle()
	_bekle_ki(k["tarzlar"].size() == 4, "4 tarz var")
	_bekle_ki(KarakterDeposu.secim("deniz") == k["tarzlar"][0]["secim"], "kayıt yokken ilk tarz gelir")
	# her yüz, saç, sakal, kıyafet birleşiminin dosyaları var mı
	var p: Dictionary = k["parcalar"]
	for y: Array in p["yuz"]:
		for on in ["yuz_", "kas_"]:
			_bekle_ki(ResourceLoader.exists(KarakterModeli.PARCALAR + on + y[0] + ".res"), on + y[0])
		for s: Array in p["sakal"]:
			if s[0] not in ["", "kirli"]:
				_bekle_ki(ResourceLoader.exists(KarakterModeli.PARCALAR + "sakal_%s_%s.res" % [s[0], y[0]]), "sakal %s/%s" % [s[0], y[0]])
	for s: Array in p["sac"]:
		if s[0] != "":
			_bekle_ki(ResourceLoader.exists(KarakterModeli.PARCALAR + "sac_%s.res" % s[0]), "saç " + s[0])
	for kiy: Array in p["kiyafet"]:
		_bekle_ki(KarakterModeli._kiyafet_parcalari(kiy[0]).size() >= 6, "kıyafet " + kiy[0])
	# model her tarzı ve her seçeneği hatasız kuruyor
	var m := KarakterModeli.new()
	add_child(m)
	for t: Dictionary in k["tarzlar"]:
		m.uygula(t["secim"])
		_bekle_ki(m._yuzeyler.has("yuz_" + t["secim"]["yuz"]), "model: " + t["ad"])
	# kaydet: açık modele işler, sonra sıfırdan yüklenir
	var benim: Dictionary = k["tarzlar"][3]["secim"].duplicate()
	benim["sakal"] = "uzun"
	benim["kontur"] = 4.2
	_bekle_ki(KarakterDeposu.kaydet("deniz", benim) == OK, "kaydedildi")
	_bekle_ki(m.secim == benim, "açık model kaydı hemen kullanır")
	KarakterDeposu.yukle()
	var yeni := KarakterModeli.new()
	add_child(yeni)
	_bekle_ki(yeni.secim == benim, "yeniden açılınca oyun kaydı kullanır")
	# bozuk ve geçersiz kayıtlar oyunu düşürmez
	_yaz("{bozuk")
	_bekle_ki(KarakterDeposu.secim("deniz") == k["tarzlar"][0]["secim"], "bozuk kayıt varsayılana düşer")
	_yaz('{"deniz": {"yuz": "yok_boyle", "sac": "topuz", "kontur": 99}}')
	var c := KarakterDeposu.secim("deniz")
	_bekle_ki(c["yuz"] == "koseli" and c["sac"] == "topuz" and c["kontur"] == 6.0, "geçersiz alanlar düzeltilir")
	DirAccess.remove_absolute(KarakterDeposu.kayit_yolu)
	print("SONUÇ: ", "TAMAM" if _hata == 0 else "%d HATA" % _hata)
	get_tree().quit(mini(_hata, 1))

func _yaz(m: String) -> void:
	var d := FileAccess.open(KarakterDeposu.kayit_yolu, FileAccess.WRITE)
	d.store_string(m)
	d.close()
	KarakterDeposu.yukle()

func _bekle_ki(sart: bool, ad: String) -> void:
	if not sart:
		_hata += 1
		printerr("BAŞARISIZ: ", ad)
