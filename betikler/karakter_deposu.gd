extends Node
## Karakter tanımlarını okur, seçimleri user:// altında saklar. Otomatik yüklenir: KarakterDeposu

signal secim_degisti(karakter_id: String)

const VERI := "res://veri/karakterler.json"
const ALANLAR := ["yuz", "sac", "sakal", "kiyafet", "gozluk"]
var kayit_yolu := "user://karakter_secimleri.json"

## Oyunda tek bir Deniz var (karakterler.json, "sabit"). true olursa eski seçim ekranı ve kayıtlı seçim yeniden işler (arsiv/karakterler/OKU.md).
var serbest := false
var karakterler: Array = []
var _secimler: Dictionary = {}

func _ready() -> void:
	karakterler = JSON.parse_string(FileAccess.get_file_as_string(VERI))["karakterler"]
	yukle()
	adi_yukle()

func karakter(id: String) -> Dictionary:
	for k: Dictionary in karakterler:
		if k["id"] == id:
			return k
	push_error("Karakter tanımı yok: " + id)
	return {}

func yukle() -> void:
	_secimler = {}
	if not FileAccess.file_exists(kayit_yolu):
		return
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(kayit_yolu)) == OK and j.data is Dictionary:
		_secimler = j.data
	else:
		push_warning("Karakter seçimleri okunamadı, varsayılan tarz kullanılacak.")

func secilmis_mi(id: String) -> bool:
	return _secimler.has(id)

## Sabit görünüş; serbestken kayıtlı seçim, yoksa ilk tarz. Geçersiz ya da eksik alanlar varsayılana düşer.
func secim(id: String) -> Dictionary:
	var k := karakter(id)
	if k.has("sabit") and not serbest:
		return k["sabit"].duplicate()
	var temel: Dictionary = k["tarzlar"][0]["secim"].duplicate()
	var kayit = _secimler.get(id)
	if kayit is Dictionary:
		for alan: String in ALANLAR:
			if k["parcalar"][alan].any(func(p): return p[0] == kayit.get(alan)):
				temel[alan] = kayit[alan]
		if k["paletler"].any(func(p): return p["id"] == kayit.get("palet")):
			temel["palet"] = kayit["palet"]
		if k["sac_renkleri"].any(func(p): return p[0] == kayit.get("sac_rengi")):
			temel["sac_rengi"] = kayit["sac_rengi"]
		if kayit.get("kontur") is float:
			temel["kontur"] = clampf(kayit["kontur"], 0.0, 6.0)
	return temel

func kaydet(id: String, yeni: Dictionary) -> Error:
	_secimler[id] = yeni.duplicate()
	var d := FileAccess.open(kayit_yolu, FileAccess.WRITE)
	if d == null:
		return FileAccess.get_open_error()
	d.store_string(JSON.stringify(_secimler, "\t"))
	d.close()
	secim_degisti.emit(id)
	return OK

# --- oyuncunun adı: oyun başında sorulur, metinlerde {ad}, {AD} ya da ekiyle {ad:in} diye geçer
const VARSAYILAN_AD := "Deniz"
const SOYAD := "Aral"
const AD_BOY := 14
var ad_yolu := "user://isim.json"
var ad := VARSAYILAN_AD
var ad_secildi := false

func adi_yukle() -> void:
	ad = VARSAYILAN_AD
	ad_secildi = false
	if not FileAccess.file_exists(ad_yolu):
		return
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(ad_yolu)) == OK and j.data is Dictionary and j.data.get("ad") is String:
		var a := ad_temizle(j.data["ad"])
		if a != "":
			ad = a
			ad_secildi = true

func ad_ver(yeni: String) -> void:
	var a := ad_temizle(yeni)
	ad = a if a != "" else VARSAYILAN_AD
	ad_secildi = true
	var d := FileAccess.open(ad_yolu, FileAccess.WRITE)
	if d:
		d.store_string(JSON.stringify({"ad": ad}))

static func kucult(m: String) -> String:
	return m.replace("I", "ı").replace("İ", "i").to_lower()
static func buyut(m: String) -> String:
	return m.replace("i", "İ").replace("ı", "I").to_upper()

## Yalnız harf, boşluk, kısa çizgi ve kesme kalır; baş harfler büyür.
static func ad_temizle(m: String) -> String:
	var c := ""
	for h in m.strip_edges():
		if h.to_upper() != h.to_lower() or h in ["ı", "İ"] or (h in [" ", "-", "'"] and c != "" and c[-1] not in [" ", "-", "'"]):
			c += h
	c = c.left(AD_BOY)
	while c != "" and c[-1] in [" ", "-", "'"]:
		c = c.left(-1)
	var s := ""
	for i in c.length():
		s += buyut(c[i]) if i == 0 or c[i - 1] in [" ", "-"] else kucult(c[i])
	return s

## Ada gelen ek, ünlü uyumuna göre: in, e, i, de, den, le
static func ekli(a: String, ek: String) -> String:
	var k := kucult(a)
	var son := "e"
	for h in k:
		if h in "aıoueiöüâîû":
			son = {"â": "a", "î": "i", "û": "u"}.get(h, h)
	var unlu := k != "" and k[-1] in "aıoueiöüâîû"
	var dar: String = {"a": "ı", "ı": "ı", "o": "u", "u": "u", "e": "i", "i": "i", "ö": "ü", "ü": "ü"}[son]
	var genis := "a" if son in "aıou" else "e"
	var d := "t" if k != "" and k[-1] in "fstkçşhp" else "d"
	match ek:
		"in": return a + "'" + ("n" if unlu else "") + dar + "n"
		"i": return a + "'" + ("y" if unlu else "") + dar
		"e": return a + "'" + ("y" if unlu else "") + genis
		"de": return a + "'" + d + genis
		"den": return a + "'" + d + genis + "n"
		"le": return a + "'" + ("y" if unlu else "") + "l" + genis
	return a

func isle(m: String) -> String:
	if not m.contains("{"):
		return m
	m = m.replace("{ad}", ad).replace("{AD}", buyut(ad))
	for e: String in ["in", "i", "e", "de", "den", "le"]:
		m = m.replace("{ad:%s}" % e, ekli(ad, e))
	return m
