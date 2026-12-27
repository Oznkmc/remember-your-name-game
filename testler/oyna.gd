extends Node
## Bölümü baştan sona oynar: -- <son: hatirlat|birak|yayinla> <sert: 0|1>
## Her mekânda koşulu tutan bütün etkileşimleri dener, her seçeneği en az bir kez seçer, sonra ilerler.
var _hata := 0
var _gorulen: Dictionary = {}
var _hedef := ""
var _sert := false
var _hep_sert := false   ## 2: yalnızca sert seçenekler, hiç anlayış göstermez
var _adim := 0

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	_hedef = a[0]
	_sert = a[1] != "0"
	_hep_sert = a[1] == "2"
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_oyna_%s_%s.json" % [a[0], a[1]]
	Engine.time_scale = 6.0
	var agac := get_tree()
	await agac.process_frame
	agac.current_scene = null # sahne değişirken bu düğüm silinmesin
	Arayuz.otomatik = _sec
	Oyun.git("buro")
	await _bekle_mekan("buro")
	await _sus()
	_ol(Arayuz.oyuncu != null, "oyuncu var")
	await _kullan("b_kapi")
	_ol(Oyun.kosul("dava_alindi"), "dava alındı")
	await get_tree().create_timer(12).timeout
	await _hepsini("buro")
	await _pansiyon()
	await _git("ev")
	await _hepsini("ev")
	_ol("makbuz" in Oyun.kanitlar, "makbuz bulundu")
	for i in 4:
		if not Oyun.kosul("kadir_itiraf"):
			await _kullan("e_kadir")
	_ol(Oyun.kosul("atolye_acik"), "atölye açıldı")
	await _git("atolye")
	await _hepsini("atolye")
	await _hepsini("atolye")
	_ol("filtre" in Oyun.kanitlar, "filtre bulundu")
	_ol(Oyun.kosul("klinik_acik"), "klinik açıldı")
	# kaydet ve yeniden yükle
	var once := [Oyun.guven.duplicate(), Oyun.ruh.duplicate(), Oyun.kanitlar.duplicate(), Oyun.notlar.duplicate(), Oyun.gorev, Oyun.bayrak.duplicate()]
	Oyun.kaydet()
	Oyun.sifirla()
	_ol(Oyun.devam_et(), "kayıt yüklendi")
	await _bekle_mekan("atolye")
	await _sus()
	_ol(once == [Oyun.guven, Oyun.ruh, Oyun.kanitlar, Oyun.notlar, Oyun.gorev, Oyun.bayrak], "kayıt aynı durumu verir")
	await _git("klinik")
	for e: String in ["k_makine", "k_bekleyen", "k_selim"]:
		await _kullan(e)
	await _hepsini("klinik")
	await _hepsini("klinik")
	_ol("belge" in Oyun.kanitlar and "form" in Oyun.kanitlar, "belge ve form bulundu")
	_ol(Oyun.kosul("gece"), "gece oldu")
	await _git("pansiyon") # gece, sokaktan
	_ol(Oyun.durum["pansiyon"] == "sokak" and get_tree().current_scene.oyuncu.position.z < -5.0, "gece sokaktan girilir")
	await _hepsini("pansiyon")
	await _kullan("p_31")
	await _bekle_mekan("buro")
	await _sus()
	await _hepsini("buro")
	# rapor yalnızca bu yolda toplanan kelimelerle çözülebilmeli
	var acik := Rapor.acik_kelimeler().map(func(k): return k[0])
	for i in 3:
		for s: Array in Rapor.veri()["sayfalar"][i]["satir"]:
			_ol(s[1] in acik, "kelime toplandı: " + s[1])
		if _hedef == "yayinla":
			Oyun.durum["rapor"][str(i)] = Rapor.veri()["sayfalar"][i]["satir"].map(func(s): return s[1])
			_ol(Rapor.muhurle(i), "sayfa mühürlendi")
	_ol(Oyun.kosul("dosya_tamam") == (_hedef == "yayinla"), "dosya durumu")
	Rapor.suclu_yaz("riza")
	await _git("atolye")
	_ol(get_tree().current_scene.gece, "atölye gece")
	await _kullan("g_nur")
	await get_tree().create_timer(2).timeout
	_ol(Oyun.kosul("son_" + _hedef), "karar: " + _hedef)
	await _bekle_mekan("son")
	_ol(get_tree().current_scene is Sinematik and get_tree().current_scene.tur == _hedef, "son sahnesi: " + _hedef)
	print("YOL %s: " % _hedef, ["kadir_dost", "kapali_kadir", "riza_dost", "riza_kirildi", "selim_dost", "kapali_selim", "sema_tam", "dosya_tamam"].filter(func(b): return Oyun.kosul(b)), " güven ", Oyun.guven, " son metni ", get_tree().current_scene.altyazilar.size())
	get_tree().current_scene.muzik_adi = "" # hızlandırılmış saat müziğe bağlanmasın
	get_tree().current_scene.git_zamana(get_tree().current_scene.sure - 3.0)
	await get_tree().create_timer(24).timeout
	_ol(Oyun.mekan == "menu", "sondan menüye dönüldü")
	var tum := 0
	for d: String in Oyun.bolum["dugumler"]:
		if _gorulen.has(d):
			tum += 1
	print("SONUÇ %s sert=%s: %s | seçimli düğüm %d, hata %d" % [_hedef, _sert, "TAMAM" if _hata == 0 else "BAŞARISIZ", tum, _hata])
	DirAccess.remove_absolute(Oyun.kayit_yolu)
	get_tree().quit(mini(_hata, 1))

## Komşular ve kayıp iğne: kapıdan çık, katları gez, iğneyi bul, simidi Ece'ye getir.
func _pansiyon() -> void:
	await _kullan("b_kapi_yazi")
	await _bekle_mekan("pansiyon")
	await _sus()
	_ol(get_tree().current_scene.oyuncu.position.y > 9.0, "üçüncü kattan çıkılır")
	await _hepsini("pansiyon")
	for i in 3:
		if not Oyun.kosul("igne_basla"):
			await _kullan("p_virjin")
	_ol(Oyun.kosul("igne_basla"), "iğne arayışı başladı")
	for i in 2:
		await _hepsini("pansiyon")
	for i in 4:
		if not Oyun.kosul("igne"):
			await _kullan("p_kaktus")
	_ol(Oyun.kosul("igne"), "iğne bulundu")
	for i in 2:
		if not Oyun.kosul("igne_yerinde"):
			await _kullan("p_virjin")
	_ol(Oyun.kosul("igne_yerinde"), "iğne yerinde")
	_ol(Oyun.kosul("sukru_uyur") == (_hedef != "birak"), "Şükrü'nün uykusu")
	for i in 2:
		if not Oyun.kosul("simit"):
			await _kullan("p_halil")
	await _hepsini("pansiyon")
	_ol(Oyun.kosul("simit") != _hep_sert, "simit alındı")
	for n: String in ["igne_ses", "igne_goz", "igne_kaktus", "igne_iz", "igne_anahtar"]:
		if n not in Oyun.notlar:
			print("[%s] ipucu notu alınmadı: %s" % [_hedef, n])
	await _kullan("p_31")
	await _bekle_mekan("buro")
	await _sus()
	await _hepsini("buro")
	_ol(Oyun.kosul("simit_verildi") != _hep_sert, "simit Ece'ye verildi")

func _ol(s: bool, ad: String) -> void:
	if not s:
		_hata += 1
		printerr("BAŞARISIZ [%s]: %s" % [_hedef, ad])

func _sec(id: String, acik: Array) -> int:
	_adim += 1
	if _adim > 900:
		printerr("SONSUZ DÖNGÜ: ", id)
		get_tree().quit(2)
	if id == "g_karar":
		return {"hatirlat": 0, "birak": 1, "yayinla": 2}[_hedef]
	if id == "p_v_teslim":
		return 1 if _hedef == "birak" else 0
	var liste: Array = Oyun.bolum["dugumler"][id]["sec"]
	var g: Dictionary = _gorulen.get_or_add(id, {})
	var cik := -1
	if _hep_sert:
		acik = acik.filter(func(i): return not liste[i].get("yumusak", false) and not liste[i].get("sus", false))
		acik.sort_custom(func(a, b): return liste[a].get("sert", false) and not liste[b].get("sert", false))
	for i: int in acik:
		var s: Dictionary = liste[i]
		if s.get("cik", false) or s["m"] in ["Sonra bakarım.", "Bırak."]:
			cik = i
			continue
		if s.get("sert", false) and not _sert:
			continue
		var iz := "%d_%d" % [i, Oyun.kanitlar.size() if s.has("goster") else 0]
		if not g.has(iz):
			g[iz] = true
			return i
	return cik if cik >= 0 else acik[-1]

func _sus() -> void:
	await get_tree().create_timer(3.0).timeout
	var n := 0
	while Arayuz.diyalogda and n < 4000:
		n += 1
		await get_tree().process_frame
	_ol(n < 4000, "diyalog bitti")

func _bekle_mekan(m: String) -> void:
	var n := 0
	while (Oyun.mekan != m or Oyun.geciste) and n < 3000:
		n += 1
		await get_tree().process_frame
	_ol(n < 3000, "mekâna varıldı: " + m)

func _git(m: String) -> void:
	_ol(Oyun.kosul(Oyun.bolum["mekanlar"][m].get("kosul")), "haritada açık: " + m)
	Oyun.git(m)
	await _bekle_mekan(m)
	await _sus()

func _kullan(d: String) -> void:
	var s: Mekan = get_tree().current_scene
	if not s.etkilesimler.has(d) or not is_instance_valid(s.etkilesimler[d]):
		_ol(false, "etkileşim yok: " + d)
		return
	s.etkilesimler[d].kullan()
	await get_tree().process_frame
	var n := 0
	while Arayuz.diyalogda and n < 4000:
		n += 1
		await get_tree().process_frame
	_ol(n < 4000, "diyalog bitti: " + d)
	if Arayuz._pencere:
		Arayuz._pencereyi_kapat()

func _hepsini(_m: String) -> void:
	var s: Mekan = get_tree().current_scene
	for d: String in s.etkilesimler.keys():
		if is_instance_valid(s.etkilesimler[d]) and (s.etkilesimler[d].acik() or (s is Pansiyon and Oyun.kosul(s.etkilesimler[d].kosul))) and d not in ["g_nur", "b_kapi_yazi", "p_31"]:
			await _kullan(d)
			await get_tree().process_frame
