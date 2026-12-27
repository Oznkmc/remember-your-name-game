extends Node
## Karşı apartmanlar: komşunun perdesi, merdiven, gelip gidenler; on beş dakikalık gece hızlandırılmış işler.
func _ready() -> void:
	Oyun.test_modu = true
	var d: Daire = load("res://sahneler/daire_deneme.tscn").instantiate()
	d.anlati = false
	add_child(d)
	for i in 6:
		await get_tree().process_frame
	var k := d.karsi
	var hata := 0
	var de := func(iyi: bool, ne: String) -> int:
		if not iyi:
			print("HATA ", ne)
		return 0 if iyi else 1
	hata += de.call(k.hane.size() == 15, "hane sayısı %d" % k.hane.size())
	hata += de.call(not k.komsu.is_empty(), "komşu yok")
	for c in k.camlar: # neon yüzün önünde cam olmasın
		hata += de.call(absf(c["x"] - KarsiBina.NEON.x) > 1.4 or absf(c["y"] - KarsiBina.NEON.y) > 1.7, "neon camın üstünde")
	var git := func(sn: float) -> void:
		for i in int(sn * 20.0):
			d.kullanim.sofra.ilerle(0.05)
			k._process(0.05)
	for kapali: bool in [true, false]:
		d.kullanim.acik["d_perde"] = kapali
		git.call(5.0)
		hata += de.call((k.komsu["sol"] > 0.9) == kapali, "komşu perdesi uymadı")
	var cikis := 0
	var once := true
	var gorulen := {}
	for i in 900:
		git.call(1.0)
		if k._cikan.is_empty() != once:
			once = not once
			cikis += 1
		for c in k.hane:
			if absf(c["a"].w) > 0.5 and c["isik"] > 0.1:
				gorulen[c["tohum"]] = true
	hata += de.call(cikis >= 16, "merdiven az işledi %d" % cikis)
	hata += de.call(gorulen.size() == k.hane.size(), "boş kalan hane %d" % (k.hane.size() - gorulen.size()))
	print("SONUÇ karsi: %s | cam %d, merdiven %d" % ["TAMAM" if hata == 0 else "HATA", k.camlar.size(), cikis / 2])
	get_tree().quit(hata)
