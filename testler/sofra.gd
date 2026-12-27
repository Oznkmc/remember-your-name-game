extends Node
## Karşıdaki iki tabaklı sofra: yalnız geceler, birlikte içilen çorba, boş kâse, perde, kayıt, iç sesler.
var s: Daire
var f: KarsiSofra
var hata := 0
func ol(iyi: bool, ne: String) -> void:
	if not iyi:
		hata += 1
		print("HATA ", ne)
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func ac() -> void:
	s = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	for i in 4: await get_tree().process_frame
	f = s.kullanim.sofra
func git(sn: float) -> void:
	for i in int(sn * 20.0):
		f.ilerle(0.05)
		s.karsi._process(0.05)
func dek(e: String, en := 200.0) -> void:
	var t := 0.0
	while f.evre != e and t < en:
		git(0.5)
		t += 0.5
	ol(f.evre == e, "evre gelmedi: %s (%s)" % [e, f.evre])
func sesler() -> void:
	for i in 60:
		if Arayuz.mesgul():
			Arayuz._ilerledi.emit()
		await bek(0.05)
func _ready() -> void:
	Oyun.test_modu = true
	var yol := "user://test_daire_sofra.json"
	if FileAccess.file_exists(yol): DirAccess.remove_absolute(yol)
	await ac()
	var c := s.karsi.tabak
	ol(not c.is_empty() and c["isik"] == 0.0, "pencere yok ya da ışığı açık")
	# yalnız geceler
	for g in 5:
		f.uyudu()
		ol(f.veri["kalan"] <= 14.0, "uyku kısaltmadı")
		dek("kur"); git(0.5)
		ol(f.kendi < 0.0 and f.oteki < 0.0 and c["isik"] > 0.5, "sofra boş başlamadı")
		dek("ye")
		ol(f.kendi > 0.97 and f.oteki == 1.0, "iki tabak konmadı")
		ol(f.yerinde == (g != 3), "gece %d yanlış yerde" % (g + 1))
		dek("dur")
		ol(f.oteki == 1.0 and (f.kendi == 0.0) == f.yerinde, "gece %d tabaklar %.2f %.2f" % [g + 1, f.kendi, f.oteki])
		dek("")
		git(2.0)
		ol(c["isik"] < 0.05 and absf(c["a"].w) < 0.01 and f.oteki < 0.0, "toplanmadı")
	ol(not f.veri["kase_bos"] and f.veri["birlikte"] == 0, "yalnızken eşlik sayıldı")
	# perde kapalıyken yudum görülmez, gece ilerlemez
	s.kullanim.acik["d_perde"] = true
	var ka: float = f.veri["kalan"]
	git(5.0)
	ol(f.veri["kalan"] == ka, "perde kapalıyken gece ilerledi")
	s.kullanim.acik["d_perde"] = false
	f.uyudu(); dek("ye")
	s.kullanim.acik["d_perde"] = true
	f.yudum()
	ol(f._oteki_h == 1.0, "perde kapalı yudum")
	s.kullanim.acik["d_perde"] = false
	# birlikte: gerçek çorba, gerçek zaman
	f.isle = true
	s.oyuncu.position = Vector3(0.0, 0, -0.4)
	for i in 3:
		s.kullanim._corba_ic(s.etkilesimler["d_corba"])
		await bek(3.6)
	ol(f.veri["birlikte"] == 1 and f.oteki < 0.05, "tabak inmedi %.2f" % f.oteki)
	await sesler()
	ol("st_yudum" in f.veri["dendi"], "yudum iç sesi")
	s.etkilesimler["x_durbun"].kullan()
	await bek(3.6)
	ol(f.ic == "st_selam", "dürbün bir şey görmedi: " + f.ic)
	s.kullanim.kalk()
	await bek(1.2)
	await sesler()
	ol("st_selam" in f.veri["dendi"] and f.ic == "", "selam iç sesi")
	f.isle = false
	dek("")
	ol(not f.veri["kase_bos"], "kâse erken boşaldı")
	# ikinci birlikte gece: bekler, sonra bizim kâse boşalır; kayıt sürer
	f.uyudu(); dek("bekler"); git(5.0)
	ol(f.evre == "bekler" and f.kendi == 1.0, "beklemeden başladı")
	f.yudum(); git(1.0)
	ol(f.evre == "ye", "yudumla başlamadı")
	dek(""); git(1.0)
	ol(f.veri["kase_bos"] and not s.oynar["corba2"].visible, "ikinci kâse boşalmadı")
	s.queue_free()
	await get_tree().process_frame
	await ac()
	ol(f.veri["kase_bos"] and not s.oynar["corba2"].visible and f.veri["birlikte"] == 2, "kayıt")
	f.isle = true
	f.veri["kalan"] = 0.0
	s.oyuncu.position = Vector3(0.3, 0, -0.35)
	s.oyuncu.yonel(0, 0)
	await bek(1.0)
	await sesler()
	ol("st_ilk" in f.veri["dendi"], "sofrayı fark etmedi")
	s.oyuncu.bak(s.oynar["corba2"].global_position)
	await bek(2.5)
	await sesler()
	s.oyuncu.bak(null)
	ol("st_kase" in f.veri["dendi"], "boş kâse iç sesi")
	s.kullanim._kase = 0
	s.kullanim._corba_ic(s.etkilesimler["d_corba"])
	ol(s.oynar["corba2"].visible and not f.veri["kase_bos"], "kâse dolmadı")
	f.isle = false
	f.veri["birlikte"] = 0; f.veri["gece"] = 4; f._basla(); dek("ye"); git(2.0)
	ol(not f.yerinde, "boş yere oturmadı")
	f.yudum(); git(7.0)
	ol(f.yerinde and absf(c["px"] - KarsiSofra.YER) < 0.1 or absf(s.karsi.tabak["px"] - KarsiSofra.YER) < 0.1, "yerine dönmedi")
	for id: String in ["st_ilk", "st_durbun", "st_yudum", "st_inen", "st_bekler", "st_selam", "st_yer", "st_kase"]:
		ol(Oyun.bolum["dugumler"].has(id), "iç ses yok " + id)
	DirAccess.remove_absolute(yol)
	print("SONUÇ sofra: ", "TAMAM" if hata == 0 else "HATA")
	get_tree().quit(mini(hata, 1))
