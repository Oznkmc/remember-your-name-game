class_name Kullanim
extends Node3D
## Gerçekçi dairede eşyaların elle kullanımı: gramofon, oturma, uzanma, sigara, çekmeceler, ışıklar, musluk...
## Kural: ilk kullanışta Deniz içinden bir şey söyler, sonra eşya yalnızca çalışır.

const FOV := 68.0
const ZARF := Vector3(0.98, 0.006, 2.62)
var d: Daire
var el: GercekEl
var sigara: Sigara
var kulluk: Kulluk
var toz: DaireToz
var daktilo: Daktilo
var pano: Pano
var yer := ""                    ## "", koltuk, sandalye, kenar, yatak
var acik := {}                   ## ac_kapa durumları
var _dendi := {}
var _uz_t := -1.0
var _ayna_t := 0.0
var _sil_t := -1.0           ## aynayı silerken geçen süre
var _uz_p := Vector3.ZERO
var _otur_t := 0.0
var _hatirlat: Label
var _hat_tw: Tween
var _fov_tw: Tween
var _isik_tw: Tween
# gramofon
## Plaklar: ad, kılıfın yeri, etiketin rengi. Kılıflar kademelidir: aynı düzlemde üst üste binerlerse titrerler. Yeni plak buraya ve veri/daire.json'daki d_plak_sec seçeneklerine eklenir.
const PLAKLAR := {
	"rodrigo": ["Rodrigo: Gitar Konçertosu", Vector3(3.285, 1.09, -0.12), "8a3526"],
	"ayisigi": ["Beethoven: Ay Işığı Sonatı", Vector3(3.259, 1.09, 0.165), "2c4270"],
	"yalan": ["Candan Erçetin: Yalan", Vector3(3.233, 1.09, 0.45), "2f5a48"],
}
var plak_ad := "rodrigo"         ## tablada duran plak
var _istenen := "rodrigo"
var _degisiyor := false
var _disk := {}                 ## plağın kendisi; ya tabladadır ya kılıfında
var _kilif := {}
var plak: AudioStreamPlayer3D
var _citir: AudioStreamPlayer3D
var _plak_ani := 0.0
var _basa := false              ## iğne plağın başına konacak
var _donus := 0.0
var _calisiyor := false          ## gramofonun düğmesi açık
var _gr_mesgul := false
var _kurma_hiz := 0.0
# öbürleri
var _ahize := false
var _hat: AudioStreamPlayer3D
var _su: AudioStreamPlayer3D
var _kase := 3
var _ans := 0
var _uyuyor := false
var _bardak_mesgul := false
const BUZ_IC := ["d_kavanoz", "d_bira", "d_gazoz", "d_sarap", "d_raki", "d_peynir", "d_sucuk", "d_zeytin"] ## yalnız dolap açıkken
var sol: Eldeki                  ## sol el: şişe, lokma
var _bira_yudum := 0
var icilen := 0                  ## boşalan bira
var cop: Cop                     ## boş şişeler, izmaritler, çöp sepeti
var _promil := 0.0
var _yudum := {}
var _buz_ses: AudioStreamPlayer3D
var _duman_k := 0.3
var cep: CepDefteri
var gazete: Gazete
var sofra: KarsiSofra            ## karşıda iki tabak koyan kişi
var mektup: KarsiMektup          ## karşı pencereyle yazışma
var evrak: Dictionary = {"tur": "", "satirlar": [""], "silik": [], "dosya": [], "bekleyen": [], "kalan": 0.0}
var evrak_yolu := "user://daire_evrak.json"
var _evrak_veri: Dictionary = {}

func _ready() -> void:
	var k := d.oyuncu.kamera
	el = GercekEl.new()
	k.add_child(el)
	k.attributes = CameraAttributesPractical.new()
	sigara = Sigara.new()
	k.add_child(sigara)
	sigara.bitti.connect(_izmarit_birak)
	sigara.tukendi.connect(func() -> void: hatirlat("X: izmariti baktığın yere at", 6.0))
	sol = Eldeki.new()
	sol.k = self
	add_child(sol)
	toz = DaireToz.new()
	toz.d = d
	add_child(toz)
	var kt := CanvasLayer.new()
	kt.layer = 3 # dürbünün ve kâğıdın üstünde de okunsun
	add_child(kt)
	_hatirlat = Label.new()
	_hatirlat.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hatirlat.offset_top = -84
	_hatirlat.offset_bottom = -44
	_hatirlat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hatirlat.add_theme_font_size_override("font_size", 21)
	_hatirlat.add_theme_color_override("font_color", Color("d8d0bf"))
	_hatirlat.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_hatirlat.modulate.a = 0.0
	kt.add_child(_hatirlat)
	_evrak_oku()
	daktilo.degisti.connect(_evrak_kaydet)
	daktilo.kalkildi.connect(_daktilodan_kalk)
	daktilo.sayfa_cikti.connect(_evrak_bitti)
	pano.kapandi.connect(_panodan_cekil)
	_kur()
	var rz := d.grup(Vector3(Daire.PX + 0.46, 1.6, -3.0))
	d.oynar["cop_ruzgar"] = rz
	_pen_kar = Zerre.yap(rz, Vector3(0, 0.1, 0), {"adet": 46, "omur": 2.6, "hiz": 0.75, "yayil": 26.0, "yon": Vector3(-0.1, -0.12, 1), "fren": 0.35, "cekim": Vector3(0, -0.22, 0), "girdap": 0.5, "boy": 0.011, "bulut": 0.0, "renk": Color(0.92, 0.95, 1.0, 0.9), "isik": 0.5, "alan": 2.5, "yakin_a": 0.05, "yakin_b": 0.15, "acik": false})
	cop = Cop.new()
	cop.k = self
	add_child(cop)
	cop.kur()
	mektup = KarsiMektup.new()
	mektup.d = d
	mektup.k = self
	add_child(mektup)
	sofra = KarsiSofra.new()
	sofra.d = d
	sofra.k = self
	add_child(sofra)
	cep = CepDefteri.new()
	cep.d = d
	cep.k = self
	add_child(cep)
	gazete = Gazete.new()
	gazete.d = d
	gazete.k = self
	add_child(gazete)
	gazete.yatir((d.oynar["cay"] as Node3D).global_position.y - 0.004)

# --- daktilo: resmî evrak
## Daktilo not defteri değildir: dilekçe, çağrı, imzasız not ve dava kapanınca rapor yazılır.
## Kâğıt kapının altından gider; cevabı zarfla aynı yerden gelir. Başlıklar ve cevaplar veri/daire_evrak.json içinde.
func _evrak_oku() -> void:
	if Oyun.test_modu:
		evrak_yolu = "user://test_daire_evrak.json"
	_evrak_veri = JSON.parse_string(FileAccess.get_file_as_string("res://veri/daire_evrak.json"))
	if "rapor" in OS.get_cmdline_user_args(): # denemek için: dava kapanmış sayılır
		Oyun.bayrak["dava_kapandi"] = true
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(evrak_yolu)) if FileAccess.file_exists(evrak_yolu) else null
	if v is Dictionary:
		evrak = v
	if evrak["tur"] != "":
		daktilo.yukle(evrak["satirlar"], evrak["silik"], _basliklar(evrak["tur"]).size())
	else:
		daktilo.yukle([], [])

func _basliklar(tur: String) -> Array:
	return (_evrak_veri["turler"][tur]["baslik"] as Array).map(func(m: String) -> String: return KarakterDeposu.isle(m))

func _evrak_kaydet() -> void:
	if evrak["tur"] != "":
		evrak["satirlar"] = daktilo.satirlar
		evrak["silik"] = daktilo.silik
	var f := FileAccess.open(evrak_yolu, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(evrak, "\t"))

## Seçilen evrakı makineye takar ve masaya oturur.
func evrak_basla(tur: String) -> void:
	while Arayuz.mesgul():
		await get_tree().process_frame
	evrak["tur"] = tur
	daktilo.yukle(_basliklar(tur) + [""], [], _basliklar(tur).size())
	Ses.efekt("kurma", -14.0, 1.4)
	_evrak_kaydet()
	_daktiloya_otur()

func _evrak_bitti(y: Array, i: Array) -> void:
	var tur: String = evrak["tur"]
	var metin := "\n".join(y.slice(_basliklar(tur).size()))
	evrak["tur"] = ""
	(evrak["dosya"] as Array).append({"tur": tur, "satirlar": y, "silik": i})
	if tur != "not":
		Ses.efekt("kalem", -8.0, 0.8) # imza
	if tur != "rapor":
		evrak["bekleyen"] = _cevap_sec(tur, metin)
		evrak["kalan"] = randf_range(70.0, 130.0)
	_evrak_kaydet()
	daktilo.kapat()
	await get_tree().create_timer(1.2, false).timeout
	if tur == "rapor":
		soyle("d_rapor")
	else:
		Ses.efekt("kagit", -10.0)
		Arayuz.bildir("Kâğıt kapının altından gitti")

## Cevap, yazılan konuya bakılarak seçilir; aynısı üst üste gelmez.
func _cevap_sec(tur: String, metin: String) -> Array:
	var m := metin.replace("I", "ı").replace("İ", "i").to_lower()
	var uygun := []
	for c: Dictionary in _evrak_veri["cevaplar"]:
		if tur in c["tur"] and c["cevap"] != evrak.get("son", []) and c["konu"].any(func(k: String) -> bool: return m.contains(k)):
			uygun.append(c["cevap"])
	if uygun.is_empty():
		for c: Dictionary in _evrak_veri["cevaplar"]:
			if tur in c["tur"] and c["konu"].is_empty() and c["cevap"] != evrak.get("son", []):
				uygun.append(c["cevap"])
	var s: Array = uygun.pick_random()
	evrak["son"] = s
	return s

func _posta(dt: float) -> void:
	if evrak["bekleyen"].is_empty() or Oyun.kosul("d_cevap_geldi"):
		return
	evrak["kalan"] -= dt
	if evrak["kalan"] > 0.0 or Arayuz.soz() or d.oyuncu.kilitli:
		return
	Oyun.bayrak["d_cevap_geldi"] = true
	var z: Node3D = d.oynar["zarf"]
	z.visible = true
	z.position = ZARF + Vector3(0.02, 0, 0.42)
	Ses.efekt_3b("kagit", z, 2.0)
	_kay(z, "position", ZARF, 0.9)

func _zarfi_ac(e: Etkilesim) -> void:
	Ses.efekt("kagit", -5.0)
	Oyun.bayrak.erase("d_cevap_geldi")
	(d.oynar["zarf"] as Node3D).visible = false
	Oyun.bolum["dugumler"]["d_cevap"] = {"satir": evrak["bekleyen"].map(func(m: String) -> Array: return ["ic", m]), "dur": true}
	evrak["bekleyen"] = []
	_evrak_kaydet()
	Arayuz.diyalog("d_cevap", e)

# --- ortak
func hatirlat(m: String, sure := 5.0) -> void:
	if _hat_tw:
		_hat_tw.kill()
	_hatirlat.text = m
	_hat_tw = create_tween()
	_hat_tw.tween_property(_hatirlat, "modulate:a", 1.0 if m != "" else 0.0, 0.4)
	if sure > 0.0:
		_hat_tw.tween_interval(sure)
		_hat_tw.tween_property(_hatirlat, "modulate:a", 0.0, 0.8)

func _fov(f: float, sure := 0.9) -> void:
	if _fov_tw:
		_fov_tw.kill()
	_fov_tw = create_tween().set_trans(Tween.TRANS_SINE)
	_fov_tw.tween_property(d.oyuncu.kamera, "fov", f, sure)

## Göz ışığa alışır: lambanın altına eğilince kararır, uzaklaşınca açılır.
func _alis(k: float) -> void:
	if _isik_tw:
		_isik_tw.kill()
	_isik_tw = create_tween()
	_isik_tw.tween_property(d.oyuncu.kamera.attributes, "exposure_multiplier", k, 1.0)

## Elindekine bakarken yürürse bırakır; söz sürer.
func _yurudu() -> bool:
	return Vector2(d.oyuncu.velocity.x, d.oyuncu.velocity.z).length() > 0.4

## Eşyanın iç sesi, yalnız ilk seferinde.
func soyle(id: String, e: Etkilesim = null, bekle := 0.0) -> void:
	if _dendi.has(id) or not Oyun.bolum["dugumler"].has(id):
		return
	_dendi[id] = true
	if bekle > 0.0:
		await get_tree().create_timer(bekle, false).timeout
	while Arayuz.mesgul() or d.oyuncu.kilitli or (e == null and Arayuz.akiyor): # kendiliğinden gelen söz sırasını bekler
		await get_tree().process_frame
	await Arayuz.diyalog(id, e)

const DUGME := Vector3(0.225, 1.18, 2.86)

## Ana anahtar kapalıyken lamba yakmaya çalışırsa nedenini söyler.
func _karanlikta(yakti: bool) -> void:
	if yakti and d.yasam.sondu:
		soyle("d_karanlik", null, 0.3)

## Deniz kapının yanındaki anahtara gider ve çevirir (yalnız kapı çalınınca, ev karanlıksa).
func isiga_git(ac: bool) -> void:
	d.oyuncu.bak(DUGME)
	await d._cekil(Vector3(0.44, 0, 2.28)).finished
	uzan("uzat")
	_uz_p = DUGME
	await get_tree().create_timer(0.3, false).timeout
	d.yasam.isik(ac)
	await get_tree().create_timer(0.45, false).timeout

## Eli bakılan noktaya uzatır.
func uzan(poz := "tut") -> void:
	if poz == "" or sigara.el.visible or daktilo.acik or pano.acik:
		return
	var o := d.oyuncu
	_uz_p = o._ray.get_collision_point() if o._ray.is_colliding() else o.kamera.global_transform * Vector3(0.1, -0.15, -0.6)
	el.hemen("dur")
	el.poz = poz
	_uz_t = 0.0

func ekle(id: String, ad: String, y: Vector3, boy: Vector3, ey: String, yap: Callable, poz := "tut", kosul: Variant = null) -> Etkilesim:
	var e := d.etkilesim(id, ad, y, boy, ey, kosul)
	e.yap = func() -> void:
		uzan(poz)
		yap.call(e)
		Arayuz.ipucu(e if d.oyuncu.hedef == e else d.oyuncu.hedef)
	return e

## Açılıp kapanan eşya: is_ac(bool, etkileşim).
func ac_kapa(id: String, ad: String, y: Vector3, boy: Vector3, sozler: Array, is_ac: Callable, poz := "tut", ses_id := "") -> Etkilesim:
	return ekle(id, ad, y, boy, sozler[0], func(e: Etkilesim) -> void:
		var a: bool = not acik.get(id, false)
		acik[id] = a
		e.eylem = sozler[1] if a else sozler[0]
		is_ac.call(a, e)
		soyle(ses_id if ses_id != "" else id, e), poz)

func _kay(n: Object, oz: String, deger: Variant, sure := 0.5) -> void:
	var t := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(n, oz, deger, sure)

## Modelin çekmecesi: yönünde kayar, içindekiler açıkken görünür.
func cekmece(id: String, ad: String, n: MeshInstance3D, mesafe: float, ses_id := "", ic := "") -> void:
	var kutu := n.global_transform * n.get_aabb()
	var yon := n.global_basis.z.normalized().round()
	var b := kutu.size
	var on := kutu.get_center() + yon * absf(b.dot(yon)) * 0.5
	var eb := Vector3(b.x if yon.x == 0.0 else 0.10, b.y * 0.94, b.z if yon.z == 0.0 else 0.10)
	var ye := n.global_position
	var icerik := _icerik(n, ic)
	ac_kapa(id, ad, on, eb, ["Aç", "Kapat"], func(a: bool, e: Etkilesim) -> void:
		icerik.visible = true
		Ses.efekt_3b("cekmece", n, -5.0 if a else -8.0)
		_kay(n, "global_position", ye + yon * (mesafe if a else 0.0), 0.65 if a else 0.45)
		_kay(e, "position", on + yon * (mesafe if a else 0.0), 0.65 if a else 0.45)
		if not a:
			await get_tree().create_timer(0.5, false).timeout
			icerik.visible = acik.get(id, false), "tut", ses_id)

func _icerik(n: MeshInstance3D, tur: String) -> Node3D:
	var g := Node3D.new()
	n.add_child(g)
	g.visible = false
	var a := n.get_aabb()
	var c := a.get_center()
	var r := RandomNumberGenerator.new()
	r.seed = hash(n.name)
	match tur:
		"dosya":
			var renk := ["8a7a5c", "75684f", "93856a", "6b6250"]
			for i in 15:
				var h := a.size.y * r.randf_range(0.66, 0.76)
				d.blok(Vector3(a.size.x * 0.80, h, r.randf_range(0.004, 0.014)), Vector3(c.x + r.randf_range(-0.006, 0.006), a.position.y + 0.03 + h * 0.5, a.position.z + 0.10 + i * (a.size.z - 0.20) / 15.0), d.madde(renk[r.randi() % 4], 0.95), false, g, Vector3(r.randf_range(-7, 2), 0, 0))
		"kagit":
			for i in 5:
				d.blok(Vector3(0.21, 0.004, 0.29), Vector3(c.x + r.randf_range(-0.04, 0.04), a.position.y + 0.024 + i * 0.0045, a.end.z - 0.22 + r.randf_range(-0.02, 0.02)), d.madde(["cfc5ab", "b9b09a", "d8cfb8"][i % 3], 0.95), false, g, Vector3(0, r.randf_range(-14, 14), 0))
		"ufak":
			for i in 4: # yedek sigara, kurşun kalemler
				d.boru(0.0036, 0.17, Vector3(c.x - 0.05 + i * 0.016, a.position.y + 0.022, a.end.z - 0.17), d.madde(["7a3f1a", "2b3436", "8a713c", "7a3f1a"][i], 0.5), g, Vector3(90, r.randf_range(-16, 16), 0))
			_paket(g, Vector3(c.x + 0.09, a.position.y + 0.030, a.end.z - 0.15), 24)
	return g

func _parca(ad: String) -> MeshInstance3D:
	for n: Node in d.find_children(ad, "MeshInstance3D", true, false):
		return n
	push_error("daire parçası yok: " + ad)
	return null

# --- oturmak, uzanmak
func otur(nerede: String) -> void:
	var o := d.oyuncu
	yer = nerede
	_otur_t = 0.0
	match nerede:
		"koltuk": o.otur(Vector3(0.31, 1.18, 0.40), 8, -4)
		"sandalye": o.otur(Vector3(0.70, 1.20, -1.98), 178, -16, 100)
		"kenar": o.otur(Vector3(-2.52, 1.14, -1.45), -90, -6)
		"yatak": o.otur(Vector3(-2.90, 0.76, -2.36), 180, 34, 80)
	_alis(0.7 if nerede == "sandalye" else 1.0)
	var y := nerede in ["kenar", "yatak"]
	Ses.efekt("yay" if y or nerede == "koltuk" else "anahtar", -9.0 if y else -14.0, 0.9 if y else 1.15)
	toz.otur({"koltuk": Vector3(0.30, 0.55, 0.30), "sandalye": Vector3(0.7, 0.4, -2.0), "kenar": Vector3(-2.6, 0.62, -1.45), "yatak": Vector3(-2.9, 0.66, -1.6)}[nerede])
	hatirlat({"kenar": "Yatağa bakıp E: uzan    Boşluk: kalk", "yatak": "G: gözlerini kapat    Boşluk: kalk"}.get(nerede, "Boşluk: kalk"))

func kalk() -> void:
	if yer == "":
		return
	if daktilo.acik:
		daktilo.kapat()
	var y := yer
	yer = ""
	d.oyuncu.kalk()
	if y == "durbun":
		hatirlat("", 0.0)
		mektup.durbun_birak()
		return
	_alis(1.0)
	Ses.efekt("yay" if y != "sandalye" else "anahtar", -15.0, 1.15)
	hatirlat("", 0.0)

## Gözünü kapatır; açtığında dışarıda hava dönmüş olabilir. Yağmurla kar hiç birlikte yağmaz.
func uyu() -> void:
	if _uyuyor or yer != "yatak":
		return
	_uyuyor = true
	sol.birak()
	hatirlat("", 0.0)
	d.oyuncu.kilitli = true
	Arayuz.karart(true, 1.6)
	await get_tree().create_timer(3.4, false).timeout
	if randf() < 0.6:
		Oyun.hava_kur("kar" if Oyun.hava == "yagmur" else "yagmur")
	await get_tree().create_timer(1.2, false).timeout
	Arayuz.karart(false, 2.4)
	await get_tree().create_timer(1.6, false).timeout
	d.oyuncu.kilitli = false
	_uyuyor = false
	evrak["kalan"] = minf(evrak["kalan"], 4.0) # uyuyunca posta gelir
	mektup.uyudu()
	sofra.uyudu()
	soyle("d_uyku")

func _daktiloya_otur() -> void:
	sol.birak()
	yer = "sandalye"
	var o := d.oyuncu
	o.otur(daktilo.global_transform * Vector3(0, 0.42, 0.30), 176, -42, 40)
	o.kilitli = true
	_fov(46)
	_alis(0.36)
	sigara.elsiz = true
	daktilo.ac()
	hatirlat("Yaz.   Enter: satır başı    Tab: çıkar, yolla    Esc: sonraya bırak", 9.0)

func _daktilodan_kalk() -> void:
	d.oyuncu.kilitli = false
	sigara.elsiz = false
	_fov(FOV)
	otur("sandalye")

func _panoya_gec() -> void:
	sol.birak()
	kalk()
	hatirlat("", 0.0)
	pano.ac()
	d.oyuncu.otur(pano.goz(), -90, 0, 1)
	d.oyuncu.kilitli = true
	_fov(52)

## Aynanın önüne geçer, eliyle siler; yüzü altından çıkar.
func _aynayi_sil(e: Etkilesim) -> void:
	var ou := d.oyuncu
	ou.kilitli = true
	ou.bak(Daire.AYNA_YER + Vector3(0, 0.02, 0))
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(ou, "position", Vector3(Daire.AYNA_YER.x + 0.02, ou.position.y, Daire.AYNA_YER.z - 0.56), clampf(ou.position.distance_to(Daire.AYNA_YER) * 0.4, 0.3, 0.9))
	await t.finished
	_sil_t = 0.0
	Ses.efekt("kagit", -20.0, 0.55)
	while _sil_t >= 0.0:
		await get_tree().process_frame
	(d.oynar["ayna"] as GercekAyna).kirli = false
	e.eylem = "Hohla"
	ou.bak(null)
	ou.kilitli = false
	Arayuz.ipucu(ou.hedef)
	soyle("d_ayna", e, 1.6)

const SIL_SURE := 3.4
func _silme(dt: float) -> void:
	var once := _sil_t
	_sil_t += dt
	var n := clampf((_sil_t - 0.45) / (SIL_SURE - 0.9), 0.0, 1.0)
	var ay: GercekAyna = d.oynar["ayna"]
	# yukarıdan aşağı dört geniş kavis; avuç cama yatık
	var yol := func(k: float) -> Vector3:
		return ay.global_transform * Vector3(-sin(k * PI * 7.0 + 0.4) * 0.145, lerpf(0.25, -0.27, k), 0.012)
	var hedef: Vector3 = yol.call(n)
	if n > 0.0 and n < 1.0:
		for i in 4:
			ay.sil(yol.call(clampf(n - dt / SIL_SURE * i / 4.0, 0.0, 1.0)), 0.075)
	if int(once / 0.42) != int(_sil_t / 0.42) and n > 0.0 and n < 0.9:
		Ses.efekt("kagit", -22.0, randf_range(0.5, 0.62))
	var gir := smoothstep(0.0, 0.45, _sil_t) * (1.0 - smoothstep(SIL_SURE - 0.45, SIL_SURE, _sil_t))
	var kam := d.oyuncu.kamera.global_transform
	var y := -ay.global_basis.z            # el sırtı bize, avuç cama
	y = -y
	var parmak := (Vector3.UP + kam.basis.x * (-0.35 + 0.18 * sin(n * PI * 7.0))).normalized()
	var z := -parmak
	z = (z - y * z.dot(y)).normalized()
	var b := Basis(y.cross(z), y, z)
	var om := kam * Vector3(0.24, -0.42, -0.10)
	el.global_transform = Transform3D(b, om.lerp(hedef + y * 0.022 - b * Vector3(0, 0, -0.085), gir))
	el.poz = "dur"
	el.visible = gir > 0.03
	if _sil_t >= SIL_SURE:
		_sil_t = -1.0
		el.visible = false

func _panodan_cekil() -> void:
	d.oyuncu.kilitli = false
	d.oyuncu.kalk()
	_fov(FOV)

# --- sigara
func _paket(eb: Node3D, y: Vector3, don: float) -> void:
	var g := d.grup(y, Vector3(0, don, 0), eb)
	d.blok(Vector3(0.056, 0.022, 0.086), Vector3(0, 0, 0), d.madde("6e2a22", 0.5), false, g)
	d.blok(Vector3(0.0564, 0.0224, 0.022), Vector3(0, 0, -0.018), d.madde("cfc4a8", 0.55), false, g)
	d.blok(Vector3(0.050, 0.018, 0.004), Vector3(0, 0, -0.0445), d.madde("b9b5a8", 0.3, 0.8), false, g)
	d.boru(0.0039, 0.030, Vector3(0.012, 0.002, -0.054), d.madde("b98048", 0.9), g, Vector3(90, 0, 0))

func _izmarit_birak() -> void:
	if not _yere and kulluk.yakin(): # yanındaki küllüğe düşer
		kulluk.izmarit_al()

## Masadaki paketi ya da defteri cebe koyar, yerine bırakır.
func cebe(ne: String, al: bool) -> void:
	pano.cepte[ne] = al
	pano.kaydet()
	Ses.efekt("kagit", -12.0, 0.7 if ne == "defter" else 1.3)
	await get_tree().create_timer(0.3, false).timeout
	_cep_goster(ne)
	if al:
		hatirlat("F: sigara yak" if ne == "sigara" else "Tab: defteri aç", 5.0)

func _cep_goster(ne: String) -> void:
	for n: Node3D in d.oynar["paket" if ne == "sigara" else "defter"]:
		n.visible = not pano.cepte[ne]
	(d.etkilesimler["x_paket" if ne == "sigara" else "x_defter"] as Etkilesim).eylem = "Yerine bırak" if pano.cepte[ne] else "Al"

func defteri_ac() -> void:
	if pano.cepte["defter"]:
		cep.ac()
	else:
		hatirlat("Cep defteri masada", 3.0)

## Elinde boş şişe varken sol el başka iş görmez.
func sol_dolu() -> bool:
	if sol.n and sol._bos:
		hatirlat("Önce elindeki boş şişeyi bırak", 2.5)
		return true
	return sol.mesgul or _bardak_mesgul

## Eller başka işte: boş şişe de izmarit de aşağı iner.
func el_iste() -> bool:
	return daktilo.acik or pano.acik or cep.acik or gazete.acik or mektup.yaziyor or yer == "durbun" or _bardak_mesgul or _sil_t >= 0.0 or d._koridor.mesgul or d._koridor.okunan >= 0

func sigara_yak() -> void:
	if sigara.durum == Sigara.BITIK:
		hatirlat("Önce izmariti at: X", 2.5)
		return
	if sigara.durum != Sigara.YOK or sigara.bekle: # ağzı doluyken yakılmaz
		return
	if d.ece:
		if _dendi.has("d_sigara_ece"):
			Arayuz.bildir("Çocuğun yanında olmaz")
		else:
			soyle("d_sigara_ece")
		return
	_uz_t = -1.0
	el.visible = false
	await sigara.yak()
	hatirlat("F basılı tut: çek    X: söndür", 6.0)
	soyle("d_sigara", null, 2.5)

func sigara_sondur() -> void:
	if sigara.iciliyor():
		Ses.efekt("kor_dongu", -4.0, 0.7)
		sigara.sondur()
	elif sigara.durum == Sigara.BITIK:
		sigara.birak()

const YERDE_COK := 14
var _yere := false
var _yerdeki: Array[Node3D]:
	get: return cop.izmaritler

## Önünde izmaritin düşeceği boş yer: eşyanın üstüne atılmaz.
func _atilacak_yer() -> Vector3:
	var o := d.oyuncu
	var u := o.get_world_3d().direct_space_state
	for a: float in [-8.0, -35.0, 25.0, -65.0, 60.0, -110.0, 110.0, 180.0]:
		var p := o.global_position + Basis(Vector3.UP, o._yaw + deg_to_rad(a)) * Vector3(0, 0, -0.40)
		var q := PhysicsRayQueryParameters3D.create(o.global_position + Vector3(0, 0.9, 0), p + Vector3(0, 0.9, 0), 0xFFFFFFFF, [o.get_rid()])
		if not u.intersect_ray(q).is_empty():
			continue
		q = PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.9, 0), p - Vector3(0, 0.4, 0), 0xFFFFFFFF, [o.get_rid()])
		var v := u.intersect_ray(q)
		if not v.is_empty() and absf(v["position"].y - o.global_position.y) < 0.07:
			return v["position"]
	return o.global_position + Basis(Vector3.UP, o._yaw) * Vector3(0.06, 0, -0.22)

## Sigara ağızdan çekilip dumanı çıkana kadar bekler; elde hazırsa true.
func sigara_ele() -> bool:
	if not sigara.iciliyor() or sigara.atiliyor or sigara.bekle:
		return false
	sigara.cek(false)
	sigara.atiliyor = true
	sigara.bekle = true
	while sigara.iciliyor() and not (sigara.durum == Sigara.ELDE and sigara._k > 0.92 and sigara._nefes <= 0.0):
		await get_tree().process_frame
	sigara.bekle = false
	sigara.atiliyor = false
	return sigara.iciliyor() and not d.oyuncu.kilitli and not Arayuz.mesgul()

## Küllüğün içine bastırıp söndürür.
func kullukte_sondur() -> void:
	if not await sigara_ele():
		return
	if not kulluk.elde:
		uzan("tut")
		_uz_p = kulluk.global_transform * Vector3(0, 0.04, 0)
	Ses.efekt("kor_dongu", -4.0, 0.7)
	_yere = true
	sigara.sondur()
	_yere = false
	kulluk.izmarit_al()

## Dumanın bulunduğu yerdeki ışık.
func duman_isigi() -> float:
	return 0.34 if d._koridor.disarida else (0.07 if d.yasam.sondu else 0.07 + (0.36 if (d.oynar["ampul"] as Light3D).visible else 0.0) + (0.24 if (d.oynar["lamba"] as Light3D).visible else 0.0))

## Sigarayı parmaklarının ucundan yere bırakır, ayağıyla ezer. Karda ezmeye gerek kalmaz, kar söndürür.
func yere_at() -> void:
	var o := d.oyuncu
	if o.kilitli or _bardak_mesgul or (sol.mesgul and not kulluk.elde and not cop.tasiyor):
		return
	if sigara.durum == Sigara.BITIK:
		cop.izmarit_at()
		return
	if o.hedef == d.etkilesimler["d_sepet"] and sigara.iciliyor():
		cop.sigara_at()
		return
	if kulluk.elde or o.hedef == kulluk.e:
		kullukte_sondur()
		return
	if not await sigara_ele():
		return
	var ayakta := not o.oturuyor
	o.kilitli = true
	o.velocity = Vector3.ZERO
	var yer_n := _atilacak_yer()
	var kar := o.zemin_sesi == "kar"
	yer_n.y += 0.0175 if _halida(yer_n) else 0.0045 # halının ve yolluğun üstünde kalır
	var kal := sigara.kalan
	var n := sigara.izmarit()
	d._koridor.taraf(yer_n).add_child(n)
	n.global_transform = sigara.tutus().translated_local(Vector3(0, 0, -(Sigara.FILTRE + sigara.kalan) * 0.5))
	_yere = true
	sigara.sondur()
	_yere = false
	o.bak(yer_n)
	# düşer, bir kez seker, yarım tur yuvarlanır
	var p0 := n.global_position
	var b0 := n.global_basis.get_rotation_quaternion()
	var aci := randf() * TAU
	var b1 := Quaternion(Vector3.UP, aci)
	var once := yer_n - Vector3(sin(aci + PI * 0.5), 0, cos(aci + PI * 0.5)) * 0.035
	var t := create_tween()
	t.tween_method(func(k: float) -> void:
		n.global_position = Vector3(lerpf(p0.x, once.x, k), lerpf(p0.y, once.y, k * k), lerpf(p0.z, once.z, k))
		n.global_basis = Basis(Quaternion(Vector3.RIGHT, k * 5.0 * (1.0 - k)) * b0.slerp(b1, k)), 0.0, 1.0, 0.50)
	t.tween_callback(func() -> void: Ses.efekt_3b("raptiye", n, -26.0, false, 4.0).pitch_scale = 1.5)
	t.tween_method(func(k: float) -> void:
		n.global_position = once.lerp(yer_n, k) + Vector3(0, 0.022 * 4.0 * k * (1.0 - k), 0)
		n.global_basis = Basis(b1 * Quaternion(Vector3.BACK, k * 9.0)), 0.0, 1.0, 0.26)
	await t.finished
	var kor: MeshInstance3D = n.get_node("kor")
	var km := kor.material_override as StandardMaterial3D
	var tel := Zerre.yap(n.get_parent(), n.position + Vector3(0, 0.01, 0), {"adet": 14, "omur": 1.8, "hiz": 0.12, "yayil": 6.0, "girdap": 0.25, "boy": 0.06, "bas": 0.15, "renk": Color(0.8, 0.8, 0.82, 0.10), "duz": true, "isik": 0.4, "alan": 1.0})
	await get_tree().create_timer(0.35, false).timeout
	if kar:
		Ses.efekt_3b("kor_dongu", n, -6.0, false, 5.0).pitch_scale = 0.6
	elif ayakta:
		await _ez(n, yer_n)
	else:
		Ses.efekt("adim_%s0" % o.zemin_sesi, -12.0, 0.9)
	var s := create_tween()
	s.tween_property(km, "emission_energy_multiplier", 0.0, 0.5 if kar else 0.12)
	tel.emitting = false
	get_tree().create_timer(2.5, false).timeout.connect(tel.queue_free)
	await get_tree().create_timer(0.25, false).timeout
	km.emission_energy_multiplier = 0.0
	cop.izmarit_ekle(n, kal)
	o.bak(null)
	o.kilitli = false

## Yer noktası halının ya da yolluğun üstünde mi?
func _halida(p: Vector3) -> bool:
	if d._koridor.taraf(p) == d._koridor.birinci:
		return d._koridor.birinci.halida(p)
	if d._koridor.taraf(p) == d._koridor:
		return absf(p.z - 4.27) < 0.5 and p.x > -7.85 and p.x < 3.35
	return absf(p.x - 0.35) < 1.35 and absf(p.z - 0.45) < 0.95

func _ez(n: Node3D, y: Vector3) -> void:
	var b := d.oyuncu.beden as GercekDeniz
	b.ez_yer = y
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(b, "ez_k", 1.0, 0.34)
	t.parallel().tween_property(b, "ez_kalk", 0.09, 0.20)
	t.parallel().tween_property(b, "ez_kalk", 0.0, 0.14).set_delay(0.20)
	t.tween_callback(func() -> void:
		Ses.efekt("adim_%s%d" % [d.oyuncu.zemin_sesi, randi() % 4], -10.0, 0.85)
		n.scale = Vector3(1.25, 0.42, 1.0) # yassılır
		n.global_position.y -= Sigara.YARICAP * 0.5)
	for a: float in [16.0, -14.0, 11.0, 0.0]:
		t.tween_property(b, "ez_don", a, 0.15)
		t.tween_callback(func() -> void: Ses.efekt("kagit", -22.0, 0.55))
	t.tween_property(b, "ez_kalk", 0.06, 0.14)
	t.tween_property(b, "ez_k", 0.0, 0.30)
	t.parallel().tween_property(b, "ez_kalk", 0.0, 0.30)
	await t.finished

# --- gramofon
## E: çalarken ya da yarıda durmuşken seçim, plak baştaysa plak listesi açılır; kol yoldaysa düğme doğrudan çalışır.
func _gramofona_dokun(e: Etkilesim) -> void:
	if _gr_mesgul:
		_gramofon_kur(not _calisiyor)
		return
	Arayuz.diyalog("d_plak_calar" if _calisiyor else ("d_plak_sec" if _plak_ani < 2.0 else "d_plak_durur"), e)

func plak_sec(ne: String) -> void:
	if ne.begins_with("koy_"): # seçilen plak hep baştan başlar
		_istenen = ne.trim_prefix("koy_")
		_gramofon_kur(true, true)
		if _istenen == "rodrigo": # söz bu plağı anlatır
			soyle("d_gramofon", d.etkilesimler["d_gramofon"])
		return
	if ne != "sus" or _calisiyor: # soru sorulurken plak bitmiş olabilir
		_gramofon_kur(ne != "sus", ne == "bas")

func _gramofon_kur(ac: bool, basa := false) -> void:
	acik["d_gramofon"] = ac
	_basa = basa
	gramofon(ac)

func gramofon(ac: bool) -> void:
	_calisiyor = ac
	if _gr_mesgul:
		return
	_gr_mesgul = true
	var kol: Node3D = d.oynar["kol"]
	while true:
		var istek := _calisiyor
		if istek:
			Ses.muzik("", 2.0)
			if plak.playing: # çalarken başa alınıyor: önce iğne kalkar
				plak.stop()
				_citir.stop()
				Ses.efekt_3b("igne", d.oynar["plak"], -4.0)
				_kay(kol, "rotation_degrees:x", -5.0, 0.3)
				await get_tree().create_timer(0.4, false).timeout
			if _istenen != plak_ad:
				await _plagi_degistir()
			if _basa:
				_plak_ani = 0.0
				_basa = false
			Ses.efekt_3b("kurma", d.oynar["plak"], -4.0)
			_kurma_hiz = 9.0
			await get_tree().create_timer(1.3, false).timeout
			_kurma_hiz = 0.0
			_kay(kol, "rotation_degrees:x", -5.0, 0.35)
			await get_tree().create_timer(0.35, false).timeout
			_kay(kol, "rotation_degrees:y", _kol_aci(), 0.9)
			await get_tree().create_timer(0.95, false).timeout
			_kay(kol, "rotation_degrees:x", 0.0, 0.45)
			await get_tree().create_timer(0.4, false).timeout
			Ses.efekt_3b("igne", d.oynar["plak"], 0.0)
			_citir.play()
			await get_tree().create_timer(0.9, false).timeout
			plak.play(_plak_ani)
		else:
			if plak.playing:
				_plak_ani = plak.get_playback_position()
			plak.stop()
			_citir.stop()
			Ses.efekt_3b("igne", d.oynar["plak"], -4.0)
			_kay(kol, "rotation_degrees:x", -5.0, 0.3)
			await get_tree().create_timer(0.35, false).timeout
			_kay(kol, "rotation_degrees:y", 17.0, 0.8)
			await get_tree().create_timer(0.85, false).timeout
			_kay(kol, "rotation_degrees:x", 0.0, 0.3)
			Ses.muzik("buro", 4.0, true, -12.0)
		if istek == _calisiyor and not _basa and (not istek or _istenen == plak_ad):
			break
	_gr_mesgul = false

## Kol çekilir, tabla durur; plak kılıfına girer, öteki kılıfından çıkıp tablaya oturur.
func _plagi_degistir() -> void:
	_degisiyor = true
	var kol: Node3D = d.oynar["kol"]
	_kay(kol, "rotation_degrees:x", -5.0, 0.3)
	await get_tree().create_timer(0.3, false).timeout
	_kay(kol, "rotation_degrees:y", 17.0, 0.6)
	while _donus > 0.05 or absf(kol.rotation_degrees.y - 17.0) > 0.5:
		await get_tree().process_frame
	var yeni := _istenen
	_plak_yazi()
	await _tasi(plak_ad, false)
	await _tasi(yeni, true)
	plak_ad = yeni
	plak.stream = load("res://sesler/plak/%s.ogg" % yeni)
	_plak_ani = 0.0
	_degisiyor = false
	_plak_yazi()

func _tasi(ad: String, tablaya: bool) -> void:
	var n: Node3D = _disk[ad]
	var tb: Node3D = d.oynar["plak"]
	var gr: Node3D = d.oynar["gramofon"]
	var kl: Node3D = _kilif[ad]
	n.reparent(d)
	var ust := tb.global_transform * Transform3D(Basis.IDENTITY, Vector3(0, 0.178, 0))
	var kalk := Transform3D(ust.basis, ust.origin + Vector3(0, 0.035, 0))
	var on := Transform3D(kl.global_basis * Basis(Vector3.RIGHT, PI * 0.30), gr.global_transform * Vector3(-0.06, 0.32, 0.36))
	var ic := kl.global_transform * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.180, 0))
	var agz := Transform3D(ic.basis, ic.origin + kl.global_basis.y * 0.30)
	var yol := [ust, kalk, on, agz, ic]
	var sure := [0.22, 0.45, 0.45, 0.32]
	if tablaya:
		yol.reverse()
		sure.reverse()
	Ses.efekt_3b("surukle" if tablaya else "kagit", kl if tablaya else tb, -17.0)
	n.global_transform = yol[0]
	for i in 4:
		var t := create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_method(func(k: float) -> void: n.global_transform = (yol[i] as Transform3D).interpolate_with(yol[i + 1], k), 0.0, 1.0, sure[i])
		await t.finished
	Ses.efekt_3b("tik" if tablaya else "surukle", n, -16.0).pitch_scale = 0.7
	n.reparent(tb if tablaya else kl)

## Tabladaki plağın kılıfı boştur, ondan plak alınmaz.
func _plak_yazi() -> void:
	for x: String in PLAKLAR:
		(d.etkilesimler["x_plak_" + x] as Etkilesim).kosul = "" if x == plak_ad or _degisiyor else null

func _plaklari_kur() -> void:
	var tb: Node3D = d.oynar["plak"]
	var ilk := Node3D.new()
	var et := d.madde("8a3526", 0.6)
	for n: Node3D in tb.get_children():
		_aktar(n, ilk)
	for x: String in PLAKLAR:
		var q: Array = PLAKLAR[x]
		var k := d.grup(q[1], Vector3(-13, -90, 0) + Vector3(0, 0, {"rodrigo": 0.9, "ayisigi": -0.7}.get(x, 0.5)))
		_kilif[x] = k
		var kr := d.madde({"rodrigo": "4a3a2c", "ayisigi": "23283a"}.get(x, "2a3a32"), 0.9)
		for s: float in [-1.0, 1.0]: # iki karton yüz, arasında plak
			d.blok(Vector3(0.300, 0.300, 0.0016), Vector3(0, 0.150, s * 0.0040), kr, false, k)
			d.blok(Vector3(0.0016, 0.300, 0.0090), Vector3(s * 0.1492, 0.150, 0), kr, false, k)
		d.blok(Vector3(0.300, 0.0016, 0.0090), Vector3(0, 0.0008, 0), kr, false, k)
		var yz := QuadMesh.new()
		yz.size = Vector2(0.298, 0.298)
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://gorsel/kilif_%s.png" % x)
		m.roughness = 0.72
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		d.koy(yz, Vector3(0, 0.150, 0.0052), m, k)
		var n: Node3D = ilk if x == "rodrigo" else ilk.duplicate()
		_disk[x] = n
		if x == plak_ad:
			tb.add_child(n)
			n.position = Vector3(0, 0.178, 0)
		else:
			k.add_child(n)
			n.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.180, 0))
			for c: MeshInstance3D in n.get_children():
				if c.material_override == et:
					c.material_override = d.madde(q[2], 0.6)
		ekle("x_plak_" + x, q[0], (q[1] as Vector3) + Vector3(0.02, 0.155, 0), Vector3(0.10, 0.32, 0.27), "Gramofona koy", func(_e: Etkilesim) -> void:
			plak_sec("koy_" + x), "tut")
	_plak_yazi()

func _aktar(n: Node3D, eb: Node3D) -> void:
	n.get_parent().remove_child(n)
	eb.add_child(n)
	n.position.y -= 0.178

func _kol_aci() -> float:
	return lerpf(10.5, -8.5, clampf(_plak_ani / plak.stream.get_length(), 0.0, 1.0))

func _plak_bitti() -> void: # sonuna gelen plak kendi susar
	_plak_ani = 0.0
	if _calisiyor:
		_gramofon_kur(false)

# --- eşyaların listesi
func _kur() -> void:
	var o: Dictionary = d.oynar
	# oturacak yerler
	ekle("d_koltuk", "Koltuk", Vector3(0.30, 0.56, 0.44), Vector3(0.95, 1.10, 0.90), "Otur", func(_e: Etkilesim) -> void:
		otur("koltuk")
		soyle("d_koltuk", null, 1.2), "dur")
	ekle("d_sandalye", "Sandalye", Vector3(0.71, 0.48, -2.11), Vector3(0.56, 0.97, 0.62), "Otur", func(_e: Etkilesim) -> void:
		otur("sandalye")
		soyle("d_sandalye", null, 1.2), "dur")
	ekle("d_yatak", "Yatak", Vector3(-2.90, 0.45, -1.72), Vector3(0.95, 0.9, 2.0), "Otur", func(e: Etkilesim) -> void:
		otur("yatak" if yer == "kenar" else "kenar")
		soyle("d_yatak", null, 1.2)
		e.eylem = "Uzan" if yer == "kenar" else "Otur", "dur")
	# daktilo ve pano
	ekle("d_daktilo", "Daktilo", Vector3(Daire.PX + 0.05, 0.92, -1.46), Vector3(0.42, 0.30, 0.38), "Başına otur", func(e: Etkilesim) -> void:
		if evrak["tur"] != "":
			_daktiloya_otur() # yarım kalan kâğıt makinede bekler
			return
		await get_tree().create_timer(0.30, false).timeout
		daktilo.dokun()
		await soyle("d_daktilo", null, 0.4)
		Arayuz.diyalog("d_evrak", e), "uzat")
	var zf := d.grup(ZARF, Vector3(0, 14, 0))
	zf.visible = false
	d.oynar["zarf"] = zf
	d.blok(Vector3(0.22, 0.003, 0.11), Vector3.ZERO, d.madde("b7a987", 0.95), false, zf)
	d.blok(Vector3(0.030, 0.0012, 0.030), Vector3(0, 0.002, 0), d.madde("7a1f1a", 0.5), false, zf)
	ekle("d_cevap", "Zarf", ZARF + Vector3(0, 0.05, 0), Vector3(0.32, 0.12, 0.26), "Aç", _zarfi_ac, "tut", "d_cevap_geldi")
	ekle("d_pano", "Mantar pano", Vector3(3.34, 1.90, -0.32), Vector3(0.12, 0.86, 1.40), "Başına geç", func(_e: Etkilesim) -> void:
		_panoya_gec(), "dur")
	# sigara
	ekle("x_paket", "Sigara", Vector3(0.375, 0.82, -1.31), Vector3(0.18, 0.08, 0.13), "Al", func(_e: Etkilesim) -> void:
		cebe("sigara", not pano.cepte["sigara"]), "tut")
	ekle("x_defter", "Cep defteri", Daire.DEFTER + Vector3(0, 0.03, 0), Vector3(0.17, 0.08, 0.19), "Al", func(_e: Etkilesim) -> void:
		cebe("defter", not pano.cepte["defter"]), "tut")
	for x: String in pano.cepte:
		_cep_goster(x)
	kulluk = Kulluk.new()
	kulluk.kur(self)
	var ke := d.etkilesim("x_kulluk", "Küllük", Vector3.ZERO, Vector3(0.17, 0.09, 0.17), "Eline al")
	ke.reparent(kulluk, false)
	ke.position = Vector3(0, 0.03, 0)
	kulluk.e = ke
	ke.yap = func() -> void:
		if sigara.durum == Sigara.BITIK:
			cop.izmarit_at()
		elif not sigara.iciliyor():
			await kulluk.al()
			soyle("d_kulluk")
		elif kulluk.yanan:
			kullukte_sondur()
		else:
			kulluk.sigara_koy()
	# gramofon
	plak = AudioStreamPlayer3D.new()
	plak.stream = load("res://sesler/plak/rodrigo.ogg")
	plak.bus = "Muzik"
	plak.unit_size = 4.5
	plak.max_distance = 30.0
	plak.volume_db = 1.0
	plak.position = Vector3(0.05, 0.45, 0.0)
	(o["gramofon"] as Node3D).add_child(plak)
	plak.finished.connect(_plak_bitti)
	_citir = Ses.efekt_3b("plak_dongu", o["gramofon"], -9.0, true)
	_citir.stop()
	(o["kol"] as Node3D).rotation_degrees.y = 17.0
	_plaklari_kur()
	ekle("d_gramofon", "", Vector3(2.96, 1.38, 0.88), Vector3(0.6, 0.6, 0.6), "Gramofonu kullan", _gramofona_dokun, "tut")
	# çekmeceler
	for i in 6:
		cekmece("d_dolap" if i == 0 else "x_dolap%d" % (i + 1), "Dosya çekmecesi", _parca("vintage_wooden_drawer_01_drawer0%d" % (i + 1)), 0.40, "d_dolap", "dosya")
		cekmece("x_masa%d" % (i + 1), "Çekmece", _parca("metal_office_desk_drawer_0%d" % (i + 1)), 0.36, "d_cekmece", ["ufak", "kagit", "", "kagit", "", "kagit"][i])
	for i in 2:
		cekmece("x_tabla%d" % (i + 1), "Yazı tablası", _parca("metal_office_desk_tray_0%d" % (i + 1)), 0.30, "", "")
	cekmece("d_komodin", "Komodin", _parca("painted_wooden_nightstand_drawer"), 0.19, "", "kagit")
	# ışıklar
	ac_kapa("x_lamba", "Masa lambası", Vector3(1.33, 1.12, -1.46), Vector3(0.52, 0.72, 0.40), ["Söndür", "Yak"], func(a: bool, _e: Etkilesim) -> void:
		Ses.efekt("anahtar", -5.0)
		(o["lamba"] as Light3D).visible = not a
		_karanlikta(not a), "uzat")
	ac_kapa("x_ampul", "Ampulün zinciri", Vector3(-0.92, 2.62, 0.70), Vector3(0.24, 0.42, 0.24), ["Söndür", "Yak"], func(a: bool, _e: Etkilesim) -> void:
		Ses.efekt("anahtar", -4.0, 0.85)
		(o["ampul"] as Light3D).visible = not a
		(o["dolgu"] as Light3D).visible = not a
		_karanlikta(not a)
		var m := (o["ampul_cam"] as MeshInstance3D).material_override as StandardMaterial3D
		m.emission_energy_multiplier = 0.0 if a else 2.2
		var z := _parca("pull_chain_light_socket_chain")
		var t := create_tween()
		t.tween_property(z, "position:y", -0.03, 0.08).as_relative()
		t.tween_property(z, "position:y", 0.03, 0.25).as_relative().set_trans(Tween.TRANS_ELASTIC))
	# pencere, perde, kalorifer
	for i in 2:
		_perde(i)
	ac_kapa("d_radyator", "Kalorifer", Vector3(Daire.PX, 0.40, -2.75), Vector3(1.55, 0.75, 0.25), ["Vanayı aç", "Vanayı kıs"], func(a: bool, _e: Etkilesim) -> void:
		Ses.efekt("menfez", -5.0, 1.0 if a else 1.2)
		_kay(o["vana"], "rotation:y", 3.5 if a else 0.0, 0.9)
		(o["vana_buhar"] as GPUParticles3D).emitting = a)
	# ocak
	ac_kapa("d_ocak", "Ocak", Vector3(-1.98, 0.788, 2.235), Vector3(0.36, 0.09, 0.07), ["Yak", "Söndür"], func(a: bool, _e: Etkilesim) -> void:
		Ses.efekt("anahtar", -6.0, 0.8)
		_kay(_parca("dial_1"), "rotation:z", 2.2 if a else 0.0, 0.3)
		_kay((o["goz"] as MeshInstance3D).material_override, "emission_energy_multiplier", 1.6 if a else 0.0, 4.0 if a else 7.0)
		(o["tencere_buhar"] as GPUParticles3D).emitting = a
		if a and not o.has("corba_ses"):
			o["corba_ses"] = Ses.efekt_3b("corba", o["goz"], -14.0, true, 6.0)
		elif not a and o.has("corba_ses"):
			(o["corba_ses"] as Node).queue_free()
			o.erase("corba_ses"))
	ac_kapa("x_firin", "Fırın kapağı", Vector3(-1.92, 0.54, 2.235), Vector3(0.50, 0.36, 0.08), ["Aç", "Kapat"], func(a: bool, e: Etkilesim) -> void:
		Ses.efekt_3b("cekmece", _parca("door_top"), -8.0, false)
		_kay(_parca("door_top"), "rotation:x", deg_to_rad(82) if a else 0.0, 0.7)
		_kay(e, "position", Vector3(-1.92, 0.40, 2.08) if a else Vector3(-1.92, 0.54, 2.235), 0.5), "tut", "d_firin")
	ac_kapa("x_tencere", "Tencere", Vector3(-1.80, 0.96, 2.50), Vector3(0.32, 0.20, 0.27), ["Kapağını kaldır", "Kapağını ört"], func(a: bool, _e: Etkilesim) -> void:
		var k := _parca("pot_enamel_01_lid")
		if not o.has("kapak_yer"):
			o["kapak_yer"] = k.global_position
		Ses.efekt_3b("bardak_koy", k, -7.0)
		_kay(k, "global_position", o["kapak_yer"] + (Vector3(-0.26, -0.105, 0.0) if a else Vector3.ZERO), 0.7), "tut", "d_tencere")
	# musluk
	ac_kapa("x_musluk", "Musluk", Vector3(-2.62, 1.01, 2.70), Vector3(0.34, 0.34, 0.34), ["Aç", "Kapat"], func(a: bool, _e: Etkilesim) -> void:
		(o["su"] as Node3D).visible = a
		(o["damla"] as GPUParticles3D).emitting = a
		_kay(o["musluk_kol"], "rotation:y", 1.6 if a else 0.5, 0.35)
		if a:
			_su = Ses.efekt_3b("su_dongu", o["su"], -6.0, true, 9.0)
		elif _su:
			_su.queue_free()
			_su = null, "tut", "d_musluk")
	# çorba, telefon, balık
	ekle("d_corba", "Çorba", Vector3(Daire.PX - 0.56, 0.83, -1.06), Vector3(0.62, 0.12, 0.24), "İç", func(e: Etkilesim) -> void:
		_corba_ic(e))
	ekle("d_telefon", "Telefon", Vector3(Daire.PX - 0.74, 0.88, -1.52), Vector3(0.28, 0.2, 0.26), "Ahizeyi kaldır", func(e: Etkilesim) -> void:
		_telefon(not _ahize, e))
	ekle("d_balik", "Hüsnü", Vector3(2.90, 1.195, -0.22), Vector3(0.28, 0.21, 0.28), "Yem ver", func(e: Etkilesim) -> void:
		Ses.efekt("kagit", -20.0, 1.7)
		d.yem = 9.0
		var y := Zerre.yap(d, Vector3(2.90, 1.35, -0.22), {"kutu": Vector3(0.03, 0.004, 0.03), "adet": 16, "omur": 2.6, "tek": true, "patlama": 0.7, "hiz": 0.03, "yayil": 40.0, "yon": Vector3.DOWN, "cekim": Vector3(0, -0.055, 0), "boy": 0.0055, "bulut": 0.0, "renk": Color(0.75, 0.42, 0.20, 1.0), "alan": 0.4})
		y.finished.connect(y.queue_free)
		soyle("d_balik", e))
	# yarım bırakılanlar: Deniz bunları sonuna kadar açamaz
	ekle("d_cerceve", "Yüzüstü çerçeve", Vector3(-3.10, 0.70, -0.40), Vector3(0.42, 0.18, 0.42), "Kaldır", func(e: Etkilesim) -> void:
		var c: Node3D = o["cerceve"]
		var t := create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_property(c, "rotation_degrees:z", 82.0, 0.8)
		t.tween_interval(0.5)
		t.tween_property(c, "rotation_degrees:z", 96.0, 0.9)
		t.tween_callback(func() -> void: Ses.efekt("bardak_koy", -16.0, 0.8))
		soyle("d_cerceve", e))
	ekle("d_bavul", "Bavul", Vector3(-3.17, 0.30, 0.62), Vector3(0.75, 0.6, 0.35), "Tokasını aç", func(e: Etkilesim) -> void:
		Ses.efekt("anahtar", -4.0, 0.75)
		var b := _parca("vintage_suitcase_02_top")
		var t := create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_property(b, "rotation:x", 0.10, 0.6)
		t.tween_interval(0.7)
		t.tween_property(b, "rotation:x", 0.0, 0.5)
		t.tween_callback(func() -> void: Ses.efekt("anahtar", -6.0, 0.65))
		soyle("d_bavul", e))
	# koli, kitaplık, ayna, saat, tablo
	ekle("d_koli", "Koli", Vector3(2.95, 0.2, 2.35), Vector3(0.6, 0.5, 0.6), "Karıştır", func(e: Etkilesim) -> void:
		Ses.efekt("kagit", -8.0, 0.8)
		if _dendi.has("d_koli"):
			e.eylem = "Düdüğü çal"
			Ses.efekt("duduk", -9.0)
		else:
			e.eylem = "Düdüğü çal"
			soyle("d_koli", e))
	ekle("d_kitaplik", "Kitaplık", Vector3(3.09, 1.03, -1.92), Vector3(0.62, 2.06, 1.4), "Cilt çek", func(e: Etkilesim) -> void:
		_cilt_cek(e))
	ekle("d_ayna", "Ayna", Vector3(1.95, 1.58, 2.86), Vector3(0.5, 0.8, 0.1), "Sil", func(e: Etkilesim) -> void:
		var ay: GercekAyna = o["ayna"]
		if _sil_t >= 0.0:
			return
		if ay.kirli:
			_aynayi_sil(e)
			return
		Ses.efekt("nefes_ver", -9.0)
		ay.hohla()
		soyle("d_ayna_hoh", e, 1.2), "")
	ekle("x_ayna_lamba", "Ayna lambası", Vector3(1.95, 2.10, 2.83), Vector3(0.16, 0.18, 0.18), "Söndür", func(e: Etkilesim) -> void:
		var li: Light3D = o["ayna_lamba"]
		li.visible = not li.visible
		(o["ayna_abajur"] as StandardMaterial3D).emission_energy_multiplier = 1.5 if li.visible else 0.0
		Ses.efekt("anahtar", -8.0, 1.2)
		_karanlikta(li.visible)
		e.eylem = "Söndür" if li.visible else "Yak", "uzat")
	ekle("d_saat", "Duvar saati", Vector3(-1.30, 2.02, -2.84), Vector3(0.36, 0.36, 0.14), "Kur", func(e: Etkilesim) -> void:
		Ses.efekt("kurma", -10.0, 1.3)
		soyle("d_saat", e))
	ekle("d_tablo", "Çerçeveli deniz", Vector3(-3.36, 1.84, -1.75), Vector3(0.12, 0.56, 0.80), "Düzelt", func(e: Etkilesim) -> void:
		var t: Node3D = o["tablo"]
		_kay(t, "rotation:x", 0.0 if absf(t.rotation.x) > 0.01 else 0.035, 0.5)
		Ses.efekt("bardak_koy", -20.0, 0.7)
		soyle("d_tablo", e))
	# sonradan gelen ayrıntılar (ayrinti.gd, yasam.gd)
	ekle("d_resim", "Dolap", Vector3(-1.14, 1.06, 2.86), Vector3(0.62, 2.0, 0.10), "Kapağını aç", func(e: Etkilesim) -> void:
		soyle("d_resim", e), "uzat")
	ekle("d_palto", "Palto", Vector3(-0.70, 1.24, 2.77), Vector3(0.52, 1.24, 0.26), "Ceplerine bak", func(e: Etkilesim) -> void:
		Ses.efekt("kagit", -17.0, 0.6)
		soyle("d_palto", e))
	ekle("d_ayakkabi", "Ayakkabılar", Vector3(-0.72, 0.10, 2.62), Vector3(0.44, 0.22, 0.40), "Bak", func(e: Etkilesim) -> void:
		soyle("d_ayakkabi", e), "dur")
	ekle("d_sayac", "Nefes sayacı", DaireAyrinti.SAYAC + Vector3(0, 0, -0.03), Vector3(0.22, 0.36, 0.12), "Nefesini tut", func(e: Etkilesim) -> void:
		d.yasam.nefes_tut(e), "dur")
	ekle("x_dugme", "Işıklar", DUGME, Vector3(0.13, 0.15, 0.10), "Söndür", func(_e: Etkilesim) -> void:
		d.yasam.isik(d.yasam.sondu), "uzat")
	ekle("d_kova", "Kova", DaireAyrinti.KOVA + Vector3(0, 0.14, 0), Vector3(0.34, 0.30, 0.34), "Boşalt", func(e: Etkilesim) -> void:
		d.yasam.bosalt()
		soyle("d_kova", e, 1.4))
	ac_kapa("d_mum", "Mum", DaireAyrinti.MUM + Vector3(0, 0.13, 0), Vector3(0.12, 0.30, 0.12), ["Yak", "Üfle"], func(a: bool, _e: Etkilesim) -> void:
		if a:
			Ses.efekt("kibrit", -6.0)
			await get_tree().create_timer(0.55, false).timeout
		else:
			Ses.efekt("nefes_ver", -12.0, 1.6)
			var du := Zerre.yap(d, DaireAyrinti.MUM + Vector3(0, 0.24, 0), {"adet": 16, "omur": 2.6, "tek": true, "patlama": 0.25, "hiz": 0.13, "yayil": 5.0, "girdap": 0.3, "boy": 0.09, "bas": 0.15, "renk": Color(0.8, 0.8, 0.82, 0.10), "duz": true, "isik": 0.4, "alan": 1.0})
			du.finished.connect(du.queue_free)
		(o["alev"] as Node3D).visible = acik.get("d_mum", false)
		(o["mum_isik"] as Node3D).visible = acik.get("d_mum", false), "uzat")
	ekle("d_ilac", "İlaçlar", Vector3(-2.94, 0.67, -0.19), Vector3(0.14, 0.12, 0.14), "Salla", func(e: Etkilesim) -> void:
		Ses.efekt("raptiye", -13.0, 1.7)
		soyle("d_ilac", e))
	ekle("d_cay", "Yarım çay", Vector3(1.06, 0.40, 0.41), Vector3(0.10, 0.12, 0.10), "Yudumla", func(e: Etkilesim) -> void:
		if sigara.bekle:
			return
		await sol.agiz_bosalsin(true)
		get_tree().create_timer(1.2, false).timeout.connect(func() -> void: sigara.bekle = false)
		Ses.efekt("nefes_cek", -14.0, 1.3)
		var c: Node3D = o["cay"]
		var k := maxf(c.scale.y - 0.34, 0.0)
		if k < 0.2:
			c.visible = false
			Ses.efekt("bardak_koy", -12.0, 1.25)
			e.kosul = ""
		_kay(c, "scale:y", maxf(k, 0.05), 0.6)
		soyle("d_cay", e))
	ekle("d_gazete", "Eski gazeteler", Vector3(1.01, 0.18, 0.40), Vector3(0.44, 0.34, 0.34), "Karıştır", func(_e: Etkilesim) -> void: gazete.ac())
	ekle("d_sepet", "Çöp sepeti", Vector3(1.87, 0.16, -1.02), Vector3(0.32, 0.34, 0.32), "Birini aç", func(e: Etkilesim) -> void:
		if cop.sepet():
			return
		Ses.efekt("kagit", -6.0, 1.25)
		soyle("d_sepet", e))
	ekle("d_fotr", "Şapka", Vector3(2.80, 1.17, 0.30), Vector3(0.34, 0.17, 0.34), "Tozunu al", func(e: Etkilesim) -> void:
		Ses.efekt("adim_hali1", -12.0, 1.7)
		toz.otur(Vector3(2.80, 1.20, 0.30))
		soyle("d_fotr", e))
	ekle("d_ekmek", "Ekmek", Vector3(-3.13, 0.92, 2.53), Vector3(0.24, 0.12, 0.32), "Vur", func(e: Etkilesim) -> void:
		Ses.efekt("adim_ahsap2", -8.0, 1.5)
		soyle("d_ekmek", e))
	# fotoğraflar
	ekle("d_foto_kiyi", "Fotoğraf", Vector3(0.90, 0.87, -0.975), Vector3(0.22, 0.17, 0.08), "Eline al", func(e: Etkilesim) -> void:
		_eline_al(o["foto_kiyi"], Vector3(0, -0.072, -0.225), e, "d_foto_kiyi"))
	ekle("d_foto_omuz", "Fotoğraf", Vector3(1.475, 0.88, -1.06), Vector3(0.14, 0.19, 0.08), "Eline al", func(e: Etkilesim) -> void:
		_eline_al(o["foto_omuz"], Vector3(0, -0.084, -0.225), e, "d_foto_omuz"))
	ekle("d_foto_iskele", "Fotoğraf", Vector3(-3.36, 1.58, 0.10), Vector3(0.08, 0.36, 0.50), "Yaklaş", func(e: Etkilesim) -> void:
		_yaklas(o["foto_iskele"], e), "dur")
	# buzdolabı
	_buz_ses = Ses.efekt_3b("buz_dongu", o["buz_isik"], -20.0, true, 7.0)
	ac_kapa("d_buzdolabi", "Buzdolabı", DaireAyrinti.BUZ + Vector3(0.30, 0.76, 0), Vector3(0.12, 1.36, 0.58), ["Aç", "Kapat"], func(a: bool, e: Etkilesim) -> void:
		_buzdolabi(a, e))
	ekle("d_kavanoz", "Kavanoz", DaireAyrinti.BUZ + Vector3(0.04, 0.81, 0), Vector3(0.16, 0.17, 0.16), "Eline al", func(e: Etkilesim) -> void:
		_eline_al(o["kavanoz"], Vector3(0, -0.06, -0.30), e, "d_kavanoz"))
	var bz := DaireAyrinti.BUZ
	ekle("d_bira", "Bira", bz + Vector3(0.04, 0.85, -0.180), Vector3(0.21, 0.22, 0.14), "İç", func(e: Etkilesim) -> void: _bira(e), "")
	ekle("d_gazoz", "Gazoz", bz + Vector3(-0.055, 0.87, 0.180), Vector3(0.07, 0.17, 0.18), "Yudumla", func(e: Etkilesim) -> void: _yudumla(o["gazoz"], e, "d_gazoz", 4, 0.0), "")
	ekle("d_sarap", "Şarap", bz + Vector3(0.095, 0.27, 0.205), Vector3(0.08, 0.29, 0.085), "Yudumla", func(e: Etkilesim) -> void: _yudumla(o["sarap"], e, "d_sarap", 6, 0.16), "")
	ekle("d_raki", "Rakı", bz + Vector3(0.095, 0.25, 0.112), Vector3(0.08, 0.25, 0.085), "Yudumla", func(e: Etkilesim) -> void: _yudumla(o["raki"], e, "d_raki", 6, 0.24), "")
	ekle("d_peynir", "Peynir", bz + Vector3(0.085, 0.772, 0.160), Vector3(0.15, 0.06, 0.13), "Ye", func(e: Etkilesim) -> void: _ye(o["peynir"], e, "d_peynir"), "")
	ekle("d_sucuk", "Sucuk", bz + Vector3(0.065, 0.445, -0.140), Vector3(0.16, 0.05, 0.17), "Ye", func(e: Etkilesim) -> void: _ye(o["sucuk"], e, "d_sucuk"), "")
	ekle("d_zeytin", "Zeytin", bz + Vector3(0.080, 0.450, 0.145), Vector3(0.12, 0.06, 0.12), "Ye", func(e: Etkilesim) -> void: _ye(o["zeytin"], e, "d_zeytin"), "")
	for id: String in BUZ_IC:
		(d.etkilesimler[id] as Etkilesim).visible = false
	d.etkilesim("d_pencere", "Pencere", Vector3(Daire.PX - 0.47, 1.6, -2.88), Vector3(0.93, 1.45, 0.12), "Dışarı bak").egil(Vector3(Daire.PX - 0.42, 1.72, -2.92), Vector3(1.2, Daire.SOKAK + 2.2, Daire.KARSI))
	ekle("x_pencere", "Pencere", Vector3(Daire.PX + 0.47, 1.6, -2.88), Vector3(0.90, 1.45, 0.12), "Aç", _pencere_kullan)
	var kp := d.etkilesim("d_kapi", "Kapı", Vector3(0.9, 1.05, 2.93), Vector3(1.0, 2.1, 0.12), "Aç")
	kp.yap = func() -> void: # çalınıyorsa ya da Ece'yle konuşma bitmediyse söz; yoksa kapı açılır, kapanır
		if (Oyun.kosul("d_calindi") and d.ece == null) or (d.ece and not d.etkilesimler.has("d_e_son")):
			Arayuz.diyalog("d_kapi", kp)
		elif d.ece: # çocuk içerideyken çıkılmaz, önce o uğurlanır
			d.ece_git()
		else:
			d._koridor.kapi()

func _perde(i: int) -> void:
	var p: Dictionary = d.oynar["perde%d" % i]
	var yon: float = p["yon"] # içeri doğru
	ekle("d_perde" if i == 0 else "x_perde", "Perde", Vector3(p["x"] - yon * 0.06, 1.40, -2.68), Vector3(0.44, 1.9, 0.10), "Çek", func(e: Etkilesim) -> void:
		_perde_cek(not acik.get("d_perde", false))
		soyle("d_perde", e), "tut")

# --- sağ kanat dışarı açılır: rüzgâr, sokağın sesi, içeri savrulan kar
var pencere_acik := false
var _pen_ses: Array[AudioStreamPlayer3D] = []
var _pen_kar: GPUParticles3D
var _pen_k := 0.0
var _pen_t := 0.0

func _pencere_kullan(_e: Etkilesim) -> void:
	if cop.tasiyor and pencere_acik:
		cop.bosalt()
	elif cop.pencereye_yakin():
		pencere_ac(not pencere_acik)

func pencere_ac(a: bool) -> void:
	pencere_acik = a
	var kn: Node3D = d.oynar["kanat"]
	Ses.efekt_3b("gicirti", kn, -10.0, false).pitch_scale = 1.25 if a else 1.4
	_kay(kn, "rotation:y", -1.75 if a else 0.0, 1.0 if a else 0.7)
	if a:
		for x: String in ["ruzgar_dongu", "yagmur_dongu"]:
			_pen_ses.append(Ses.efekt_3b(x, d.oynar["cop_ruzgar"], -60.0, true, 16.0))
		Ses.efekt_3b("ruzgar_esinti", d.oynar["cop_ruzgar"], -7.0, false, 14.0)
	else:
		await get_tree().create_timer(0.6, false).timeout
		if not pencere_acik:
			Ses.efekt_3b("kapi_uzak", kn, -12.0, false).pitch_scale = 1.5
			for s in _pen_ses:
				s.queue_free()
			_pen_ses.clear()

func _pencere_isle(dt: float) -> void:
	_pen_k = move_toward(_pen_k, 1.0 if pencere_acik else 0.0, dt * 0.9)
	if _pen_kar:
		_pen_kar.emitting = pencere_acik and Oyun.yagan == "kar"
	for i in _pen_ses.size():
		_pen_ses[i].volume_db = lerpf(-50.0, -9.0 if i == 0 else (-8.0 if Oyun.yagan == "yagmur" else -70.0), _pen_k)
	if _pen_k <= 0.0 and _pen_t == 0.0:
		return
	_pen_t = _pen_t + dt if _pen_k > 0.0 else 0.0
	for i in 2: # perdeler kornişten içeri doğru dalgalanır
		var g: Node3D = d.oynar["perde%d" % i]["grup"]
		var a := -_pen_k * (0.045 + 0.030 * sin(_pen_t * 1.7 + i * 1.3) + 0.015 * sin(_pen_t * 4.3 + i))
		var m := Vector3(0, 2.557, -Daire.D * 0.5 + 0.13)
		var b := Basis(Vector3.RIGHT, a)
		g.transform = Transform3D(b, Vector3(d.oynar["perde%d" % i]["kok"], 0, 0) + m - b * m)

## İki kanat birlikte çekilir; kapalıyken pencerenin önünü örter.
func _perde_cek(kapali: bool) -> void:
	acik["d_perde"] = kapali
	Ses.efekt("kagit", -9.0, 0.6)
	for i in 2:
		var p: Dictionary = d.oynar["perde%d" % i]
		var t := create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_method(func(k: float) -> void:
			p["k"] = k
			(p["ag"] as Node3D).scale.x = k
			for h: Array in p["halka"]:
				(h[0] as Node3D).position.x = h[1] * k, p["k"], [2.75, 3.45][i] if kapali else 1.0, 1.2)
		var e: Etkilesim = d.etkilesimler[["d_perde", "x_perde"][i]]
		e.eylem = "Aç" if kapali else "Çek"
		var c := e.get_child(0) as CollisionShape3D
		(c.shape as BoxShape3D).size.x = 1.10 if kapali else 0.44
		c.position.x = p["yon"] * (0.33 if kapali else 0.0)

## Eşyayı gözünün önüne getirir, bir süre bakar, yerine koyar.
func _eline_al(n: Node3D, y: Vector3, e: Etkilesim, id: String) -> void:
	if sol_dolu():
		return
	_bardak_mesgul = true
	sol.birak()
	e.kosul = ""
	var ilk := n.global_transform
	var kam := d.oyuncu.kamera
	var tasi := func(v: float) -> void:
		var sal := 0.0022 * Vector3(sin(_otur_t + Time.get_ticks_msec() * 0.0011), sin(Time.get_ticks_msec() * 0.0017), 0)
		n.global_transform = ilk.interpolate_with(kam.global_transform * Transform3D(Basis(Vector3.RIGHT, 0.16), y + sal), smoothstep(0.0, 1.0, v))
	Ses.efekt("bardak_koy", -19.0, 0.85)
	var t := create_tween()
	t.tween_method(tasi, 0.0, 1.0, 1.1)
	t.tween_method(func(_v: float) -> void: tasi.call(1.0), 0.0, 1.0, 1.2)
	await t.finished
	soyle(id)
	var kal := 2.4
	while kal > 0.0 or (Arayuz.soz() and not _yurudu()): # söz bitene kadar elinde kalır
		await get_tree().process_frame
		kal -= get_process_delta_time()
		tasi.call(1.0)
	t = create_tween()
	t.tween_method(tasi, 1.0, 0.0, 1.1)
	await t.finished
	n.global_transform = ilk
	Ses.efekt("bardak_koy", -15.0, 0.9)
	e.kosul = null
	_bardak_mesgul = false

## Duvardaki fotoğrafa gözünü diker.
func _yaklas(n: Node3D, e: Etkilesim) -> void:
	e.kosul = ""
	_fov(34, 1.6)
	d.oyuncu.bak(n.global_position)
	await get_tree().create_timer(1.8, false).timeout
	soyle("d_foto_iskele")
	var kal := 2.2
	while kal > 0.0 or (Arayuz.soz() and not _yurudu()):
		await get_tree().process_frame
		kal -= get_process_delta_time()
	d.oyuncu.bak(null)
	_fov(FOV, 1.2)
	e.kosul = null

func _buzdolabi(a: bool, e: Etkilesim) -> void:
	var o: Dictionary = d.oynar
	Ses.efekt_3b("buz_ac" if a else "buz_kapa", o["buz_isik"], -4.0)
	_kay(o["buz_kapi"], "rotation:y", 1.95 if a else 0.0, 1.0 if a else 0.55)
	(o["buz_nefes"] as GPUParticles3D).emitting = a
	for id: String in BUZ_IC:
		(d.etkilesimler[id] as Etkilesim).visible = a
	var l: OmniLight3D = o["buz_isik"]
	if a:
		l.visible = true
	_kay(l, "light_energy", 0.5 if a else 0.0, 0.25 if a else 0.45)
	# açıkken kapının kendisi tutulur, içerideki kavanoz seçilebilsin
	var c := e.get_child(0) as CollisionShape3D
	(c.shape as BoxShape3D).size = Vector3(0.16, 1.36, 0.60) if a else Vector3(0.12, 1.36, 0.58)
	c.position = Vector3(0.24, 0, -0.42) if a else Vector3.ZERO
	c.rotation.y = 1.95 if a else 0.0
	if not a:
		await get_tree().create_timer(0.5, false).timeout
		if not acik.get("d_buzdolabi", false):
			l.visible = false

## Bir şişe birada dört yudum var. Boşu elinde kalır, istediği yere koyar.
func _bira(e: Etkilesim) -> void:
	var b: Array = d.oynar["biralar"]
	if sol_dolu() or icilen >= b.size():
		return
	sol.al(b[icilen], e, "d_bira", 1.0 - _bira_yudum / 4.0, func() -> float:
		_bira_yudum += 1
		_promil = minf(_promil + 0.055, 1.0)
		return 1.0 - _bira_yudum / 4.0, func(bos: bool) -> void:
			if bos:
				icilen += 1
				_bira_yudum = 0
			if icilen >= b.size():
				e.kosul = "") # d_bira_son şişeleri duvar dibinde anlatır; artık orada durmadıkları için söylenmez

func _yudumla(n: Node3D, e: Etkilesim, id: String, yudum: int, guc: float) -> void:
	if sol_dolu():
		return
	sol.al(n, e, id, 1.0 - float(_yudum.get(id, 0)) / yudum, func() -> float:
		_yudum[id] = _yudum.get(id, 0) + 1
		_promil = minf(_promil + guc, 1.0)
		return 1.0 - float(_yudum[id]) / yudum, func(bos: bool) -> void:
			if bos:
				e.kosul = "")

func _ye(l: Array, e: Etkilesim, id: String) -> void:
	if sol_dolu() or l.is_empty():
		return
	e.kosul = ""
	await sol.lokma(l.pop_front() if id == "d_zeytin" else l.pop_back())
	e.kosul = null if not l.is_empty() else ""
	soyle(id, e)

func _corba_ic(e: Etkilesim) -> void:
	if sol_dolu():
		return
	if _kase <= 0: # tencereden doldur
		_kase = 3
		sofra.dolduruldu()
		e.eylem = "İç"
		Ses.efekt_3b("corba", d.oynar["kase"], -8.0)
		_corba_duzey()
		return
	_bardak_mesgul = true
	sol.birak()
	await sol.agiz_bosalsin(true)
	var k: Node3D = d.oynar["kase"]
	var ye: Transform3D = d.oynar["kase_yer"]
	var kam := d.oyuncu.kamera
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	var tasi := func(v: float) -> void:
		var h := kam.global_transform * Transform3D(Basis(Vector3.RIGHT, 0.30 + 0.35 * maxf(v - 0.8, 0.0) * 5.0), Vector3(0.0, -0.125, -0.165))
		k.global_transform = ye.interpolate_with(h, minf(v, 1.0))
	t.tween_method(tasi, 0.0, 1.0, 1.0)
	t.tween_callback(func() -> void: Ses.efekt("nefes_cek", -10.0, 0.8))
	t.tween_interval(1.1)
	t.tween_callback(func() -> void:
		_kase -= 1
		_corba_duzey()
		sofra.yudum())
	t.tween_method(tasi, 1.0, 0.0, 0.9)
	await t.finished
	Ses.efekt_3b("bardak_koy", k, -8.0)
	k.global_transform = ye
	_bardak_mesgul = false
	sigara.bekle = false
	e.eylem = "İç" if _kase > 0 else "Doldur"
	soyle("d_corba", e)

func _corba_duzey() -> void:
	var s: Node3D = d.oynar["corba"]
	s.position.y = 0.014 + 0.0074 * _kase
	s.scale = Vector3(0.62 + 0.127 * _kase, 1, 0.62 + 0.127 * _kase)
	s.visible = _kase > 0
	(d.oynar["kase_buhar"] as GPUParticles3D).emitting = _kase > 0

func _telefon(kaldir: bool, e: Etkilesim) -> void:
	if _ahize == kaldir:
		return
	_ahize = kaldir
	e.eylem = "Ahizeyi kapat" if kaldir else "Ahizeyi kaldır"
	Ses.efekt("bardak_koy", -9.0, 1.2)
	if kaldir:
		_hat = Ses.efekt_3b("hat_dongu", d.oynar["ahize"], -8.0, true, 3.0)
		soyle("d_telefon", null, 1.2)
	else:
		if _hat:
			_hat.queue_free()
			_hat = null
		_kay(d.oynar["ahize"], "transform", d.oynar["ahize_yer"], 0.5)

func _cilt_cek(e: Etkilesim) -> void:
	if not _dendi.has("d_kitaplik"):
		soyle("d_kitaplik", e)
		return
	_ans = _ans % 8 + 1
	var c := _parca("book_encyclopedia_set_01_book%02d" % (_ans * 2 - 1))
	if c == null:
		return
	Ses.efekt("kagit", -9.0, 0.8)
	var y := c.position
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(c, "position", y + Vector3(0, 0.0, 0.10), 0.5)
	await t.finished
	await Arayuz.diyalog("d_ans_%d" % _ans, e)
	t = create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(c, "position", y, 0.5)

# --- girdi
func _input(o: InputEvent) -> void:
	if mektup.yaziyor:
		return
	if cep.acik:
		if o.is_action_pressed("defter") or o.is_action_pressed("duraklat"):
			get_viewport().set_input_as_handled()
			cep.kapat()
		return
	if o.is_action_pressed("defter") and not (Arayuz.mesgul() or daktilo.acik or pano.acik or get_tree().paused):
		get_viewport().set_input_as_handled()
		if not d.oyuncu.kilitli:
			defteri_ac()
		return
	if o is InputEventMouseButton and o.pressed and o.button_index == MOUSE_BUTTON_RIGHT and (kulluk.elde or cop.tasiyor) and not (Arayuz.mesgul() or daktilo.acik or pano.acik or d.oyuncu.kilitli or get_tree().paused):
		if cop.tasiyor:
			cop.sepet_birak()
		else:
			kulluk.birak()
		return
	if o is InputEventMouseButton and o.pressed and sol.n and not (Arayuz.mesgul() or daktilo.acik or pano.acik or d.oyuncu.kilitli or get_tree().paused):
		if o.button_index == MOUSE_BUTTON_LEFT:
			sol.yudum()
		elif o.button_index == MOUSE_BUTTON_RIGHT:
			if sol.bos():
				cop.sise_koy()
			else:
				sol.birak()
	if not o is InputEventKey or o.echo or Arayuz.mesgul() or daktilo.acik or pano.acik or get_tree().paused:
		return
	if yer != "" and _otur_t > 1.0 and not _uyuyor and not d.oyuncu.kilitli:
		for a: String in ["ilerlet", "ileri", "geri", "sol", "sag"]:
			if o.is_action_pressed(a):
				get_viewport().set_input_as_handled()
				kalk()
				return
	if o.physical_keycode == KEY_F:
		if sigara.iciliyor():
			sigara.cek(o.pressed)
		elif o.pressed and not d.oyuncu.kilitli:
			if kulluk.yanan and sigara.durum == Sigara.YOK and (kulluk.elde or d.oyuncu.hedef == kulluk.e):
				kulluk.sigara_al()
			elif pano.cepte["sigara"]:
				sigara_yak()
			else:
				hatirlat("Sigara masada", 3.0)
	elif o.pressed and o.physical_keycode == KEY_X:
		yere_at()
	elif o.pressed and o.physical_keycode == KEY_G and yer == "yatak":
		uyu()

func _process(dt: float) -> void:
	var o := d.oyuncu
	var mesgul := Arayuz.mesgul()
	if mesgul:
		sigara.cek(false)
	sigara.gizle = el_iste()
	_pencere_isle(dt)
	_posta(dt)
	_promil = maxf(_promil - dt * 0.0022, 0.0) # bir şişe yüz saniyede geçer
	o.sarhos = lerpf(o.sarhos, _promil, 1.0 - exp(-0.30 * dt))
	if sigara.iciliyor():
		_duman_k = lerpf(_duman_k, duman_isigi(), 1.0 - exp(-4.0 * dt))
		sigara.aydinlik(_duman_k)
	# kalkmak
	if yer != "":
		_otur_t += dt
	var yt: Etkilesim = d.etkilesimler["d_yatak"]
	yt.eylem = "Uzan" if yer == "kenar" else "Otur"
	if pano.acik:
		o._egil_son = pano.goz()
	# temiz aynada yazı yüzün üstünde durmasın
	if o.hedef == d.etkilesimler["d_ayna"] and not (d.oynar["ayna"] as GercekAyna).kirli and not mesgul:
		_ayna_t += dt
		if _ayna_t > 2.2 and _ayna_t - dt <= 2.2:
			Arayuz.ipucu(null)
	else:
		_ayna_t = 0.0
	# el
	if _sil_t >= 0.0:
		_silme(dt)
	elif _uz_t >= 0.0:
		_uz_t += dt
		var k := smoothstep(0.0, 0.30, _uz_t) * (1.0 - smoothstep(0.46, 0.85, _uz_t))
		var hd := o.kamera.to_local(_uz_p)
		hd = hd.normalized() * minf(hd.length(), 0.60)
		var om := Vector3(0.21, -0.36, 0.05)
		var z := (om - hd).normalized()
		var y := Vector3(-0.25, 1, 0.1)
		y = (y - z * y.dot(z)).normalized()
		var b := Basis(y.cross(z), y, z)
		var uc := el.nokta("uzat_uc" if el.poz == "uzat" else "tut_yer")
		el.transform = Transform3D(b, om.lerp(hd, k) - b * uc + b * Vector3(0, -0.06, 0.10) * (1.0 - k))
		el.visible = k > 0.02 and _uz_t < 0.85
		if _uz_t >= 0.85:
			_uz_t = -1.0
	# gramofon
	var pl: Node3D = d.oynar["plak"]
	_donus = move_toward(_donus, TAU * 78.0 / 60.0 if _calisiyor and not _degisiyor else 0.0, dt * 5.0)
	pl.rotation.y -= _donus * dt
	(d.oynar["kurma"] as Node3D).rotation.x += _kurma_hiz * dt
	if plak.playing:
		_plak_ani = plak.get_playback_position()
		if not _gr_mesgul:
			(d.oynar["kol"] as Node3D).rotation_degrees.y = _kol_aci() + 0.25 * sin(pl.rotation.y)
	# ahize kulakta
	if _ahize:
		var h: Node3D = d.oynar["ahize"]
		var hd := o.kamera.global_transform * Transform3D(Basis(Vector3(0.10, 0.62, -0.78).normalized(), Vector3(-0.99, 0.05, -0.05), Vector3(0, 0.78, 0.62)).orthonormalized(), Vector3(0.135, -0.055, -0.115))
		h.global_transform = h.global_transform.interpolate_with(hd, 1.0 - exp(-7.0 * dt))
		if o.kamera.global_position.distance_to((h.get_parent() as Node3D).global_position) > 1.9:
			_telefon(false, d.etkilesimler["d_telefon"])
