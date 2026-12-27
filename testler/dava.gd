extends Node
## "Kim haber verdi?" sorusu her yolda çözülebiliyor mu? Pencereyle ve "-- <klasör>" ile çalışınca görüntü de alır.
const HEP := ["d_ece_aksam", "d_kartlar", "d_nuri_gun", "d_nuri_ocak", "d_nuri_aksam", "d_fitil_aksam", "d_fitil_abla"]
const DOST := ["d_talep", "d_gise", "d_kadir_aksam", "d_kadir_gun", "d_kadir_312", "d_riza_gun", "d_riza_aksam"]
var _hata := 0
var _gorulen := {}
var _adim := 0

func _ol(s: bool, ad: String) -> void:
	if not s:
		_hata += 1
		printerr("HATA ", ad)

func _sec(id: String, acik: Array) -> int:
	_adim += 1
	if _adim > 400:
		printerr("SONSUZ DÖNGÜ ", id)
		get_tree().quit(2)
	var l: Array = Oyun.bolum["dugumler"][id]["sec"]
	for i: int in acik:
		if not l[i].get("cik", false) and not l[i].get("sert", false) and not _gorulen.has([id, i]):
			_gorulen[[id, i]] = true
			return i
	for i: int in acik:
		if l[i].get("cik", false):
			return i
	return acik[-1]

func _konus(id: String) -> void:
	Arayuz.diyalog(id)
	var n := 0
	while Arayuz.diyalogda and n < 3000:
		n += 1
		await get_tree().process_frame
	_ol(n < 3000, "bitmedi: " + id)

func _kur(b: Array, k: Array) -> void:
	Oyun.sifirla()
	_gorulen.clear()
	_adim = 0
	for x: String in b:
		Oyun.bayrak[x] = true
	Oyun.kanitlar.assign(k)
	Oyun.notlar.assign(["kart", "tasnif"])

func _ready() -> void:
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_dava.json"
	Arayuz.otomatik = _sec
	var tanis := ["dava_alindi", "selim_acik", "selim_tanis", "kadir_tanis", "kadir_itiraf", "riza_tanis", "klinik_acik", "nuri_konustu", "fitil_konustu"]
	# fişten önce kimse fişten söz etmez
	_kur(tanis, [])
	for i in 2:
		for d: String in ["b_ece_son", "e_kadir", "a_riza", "a_nuri", "a_fitil", "a_pano", "k_selim"]:
			await _konus(d)
	_ol(HEP.all(func(n): return n not in Oyun.notlar), "fişten önce ipucu açılmaz")
	_ol("d_talep" in Oyun.notlar, "Selim sırayı söyler")
	# fişin çekmecesi
	var dl := Dolap.new()
	add_child(dl)
	dl.gun = 12
	dl.hane = [7, 7, 1, 9]
	_ol(Oyun.bolum["dugumler"]["k_dolap"]["sonuc"][dl.sonuc()] == "k_d12", "12 Kül çekmecesi")
	dl.queue_free()
	Oyun.etki(["al:ihbar"])
	_ol("ihbar" in Oyun.kanitlar, "fiş alındı")
	# iyi yol: gündüz, herkes konuşuyor
	_kur(tanis, ["ihbar", "rapor"])
	for i in 2: # ikincisinde öbür kanıt gösterilir
		for d: String in ["b_ece_son", "e_kadir", "a_riza", "a_nuri", "a_fitil", "a_pano", "k_selim"]:
			await _konus(d)
	for n: String in HEP + DOST:
		if n != "d_talep":
			_ol(n in Oyun.notlar, "iyi yol: " + n)
	# en kötü yol: herkes kapalı, gece olmuş, Nuri ve Fitil'le hiç konuşulmamış
	_kur(["dava_alindi", "selim_acik", "selim_tanis", "kapali_selim", "kadir_tanis", "kadir_itiraf", "kapali_kadir", "riza_tanis", "kapali_riza", "klinik_acik", "gece"], ["belge", "form"])
	await _konus("k_dolap") # fiş yoksa dolap yeniden açılır
	_ol(not Arayuz.diyalogda, "dolap kapanır")
	Oyun.etki(["al:ihbar"])
	for d: String in ["b_gece", "e_kadir", "a_nuri", "a_fitil", "a_pano", "k_selim", "k_dolap"]:
		await _konus(d)
	for n: String in HEP:
		_ol(n in Oyun.notlar, "kötü yol: " + n)
	for n: String in Oyun.bolum["notlar"]:
		_ol(not n.begins_with("d_") or n == "d_makine" or n in HEP + DOST, "sınanmayan not: " + n)
	var a := OS.get_cmdline_user_args()
	if not a.is_empty() and DisplayServer.get_name() != "headless":
		Arayuz.otomatik = Callable()
		_kur(tanis, ["ihbar"])
		Oyun.notlar.append_array(HEP + DOST)
		Arayuz.defter(true)
		await get_tree().create_timer(0.8).timeout
		get_viewport().get_texture().get_image().save_jpg(a[0] + "/dava_fis.jpg")
		Arayuz._pencereyi_kapat()
		Arayuz.diyalog("a_n_ek")
		for i in 2: # yazıyı bitir, sonra ilerle
			await get_tree().create_timer(0.6).timeout
			for b in [true, false]:
				var o := InputEventMouseButton.new()
				o.button_index = MOUSE_BUTTON_LEFT
				o.position = Vector2(960, 300)
				o.pressed = b
				Input.parse_input_event(o)
		await get_tree().create_timer(1.4).timeout
		get_viewport().get_texture().get_image().save_jpg(a[0] + "/dava_soru.jpg")
	print("SONUÇ dava: ", "TAMAM" if _hata == 0 else "BAŞARISIZ %d" % _hata)
	DirAccess.remove_absolute(Oyun.kayit_yolu)
	get_tree().quit(mini(_hata, 1))
