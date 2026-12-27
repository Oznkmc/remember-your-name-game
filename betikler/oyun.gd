extends Node
## Oyunun durumu: bayraklar, kanıtlar, notlar, sabır, kayıt ve mekân geçişleri. Otomatik yüklenir: Oyun

signal olay(ad: String)
signal degisti

const SAHNELER := {
	"menu": "res://sahneler/menu.tscn", "acilis": "res://sahneler/acilis.tscn", "karakter": "res://sahneler/karakter_secimi.tscn",
	"buro": "res://sahneler/buro.tscn", "ev": "res://sahneler/ev.tscn", "atolye": "res://sahneler/atolye.tscn", "klinik": "res://sahneler/klinik.tscn", "pansiyon": "res://sahneler/pansiyon.tscn", "son": "res://sahneler/son.tscn",
}
const AYAR_YOLU := "user://ayarlar.json"
var kayit_yolu := "user://kayit.json"
var bolum: Dictionary = {}
var ayar := {"muzik": 0.8, "efekt": 0.9, "mirilti": 0.7, "dublaj": 1.0, "altyazi": 1.0, "fare": 1.0, "tam_ekran": true}
var bayrak: Dictionary = {}
var kanitlar: Array = []
var notlar: Array = []
var sabir: Dictionary = {}
var guven: Dictionary = {}    ## kişi: ne kadar açıldığı
var ruh: Dictionary = {}      ## kişi: sakin, urkek, kizgin, kirgin, yumusak
var durum: Dictionary = {}    ## yarım kalan bulmacalar
var gorev := ""
var mekan := ""
var sure_sn := 0.0
var geciste := false
var test_modu := false

# --- hava: ya yağmur yağar ya kar; ikisi hiçbir zaman aynı anda yağmaz
var hava := "kar"            ## içinde bulunulan hava: "kar" ya da "yagmur"
var yagan := "kar"           ## şu an gökten düşen; hava dönerken kısa süre ""
var _hava_t := 200.0         ## bu havanın kalan süresi
const HAVA_ARA := {"kar": 23.0, "yagmur": 3.0} ## son tane yere inene kadar beklenir

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	bolum = JSON.parse_string(FileAccess.get_file_as_string("res://veri/bolum1.json"))
	var a = _oku(AYAR_YOLU)
	if a is Dictionary:
		for k: String in ayar:
			if typeof(a.get(k)) == typeof(ayar[k]):
				ayar[k] = a[k]
	hava = ["kar", "yagmur"][randi() % 2]
	yagan = hava
	_hava_t = randf_range(150.0, 270.0)
	sifirla()
	ayar_uygula.call_deferred(false)

func _oku(yol: String) -> Variant:
	if not FileAccess.file_exists(yol):
		return null
	var j := JSON.new()
	return j.data if j.parse(FileAccess.get_file_as_string(yol)) == OK else null

func ayar_uygula(yaz := true) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Muzik"), linear_to_db(maxf(ayar["muzik"], 0.0001)))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Efekt"), linear_to_db(maxf(ayar["efekt"], 0.0001)))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Mirilti"), linear_to_db(maxf(ayar["mirilti"], 0.0001)))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Dublaj"), linear_to_db(maxf(ayar["dublaj"], 0.0001)))
	if not test_modu and DisplayServer.get_name() != "headless":
		get_window().mode = Window.MODE_FULLSCREEN if ayar["tam_ekran"] else Window.MODE_WINDOWED
	if yaz:
		var d := FileAccess.open(AYAR_YOLU, FileAccess.WRITE)
		if d:
			d.store_string(JSON.stringify(ayar))

func sifirla() -> void:
	bayrak = {}
	kanitlar = []
	notlar = []
	sabir = bolum["sabir"].duplicate()
	guven = {}
	ruh = {}
	durum = {}
	gorev = ""
	mekan = ""
	sure_sn = 0.0

func kayit_var() -> bool:
	return _oku(kayit_yolu) is Dictionary

func kaydet() -> void:
	var d := FileAccess.open(kayit_yolu, FileAccess.WRITE)
	if d == null:
		Arayuz.bildir("Kayıt yazılamadı.")
		return
	d.store_string(JSON.stringify({"surum": 1, "bayrak": bayrak, "kanitlar": kanitlar, "notlar": notlar, "sabir": sabir, "guven": guven, "ruh": ruh, "durum": durum, "gorev": gorev, "mekan": mekan, "sure": sure_sn}, "\t"))

func devam_et() -> bool:
	var k = _oku(kayit_yolu)
	if not (k is Dictionary) or not SAHNELER.has(k.get("mekan", "")):
		return false
	sifirla()
	bayrak = k.get("bayrak", {})
	kanitlar = k.get("kanitlar", []).filter(func(x): return bolum["kanitlar"].has(x))
	notlar = k.get("notlar", []).filter(func(x): return bolum["notlar"].has(x))
	sabir.merge(k.get("sabir", {}), true)
	guven = k.get("guven", {})
	for g: String in guven: # JSON sayıları ondalıklı okur
		guven[g] = int(guven[g])
	ruh = k.get("ruh", {})
	durum = k.get("durum", {})
	gorev = k.get("gorev", "")
	sure_sn = k.get("sure", 0.0)
	git(k["mekan"], false)
	return true

func git(yer: String, yaz := true) -> void:
	if geciste:
		return
	Arayuz.akisi_kes()
	geciste = true
	await Arayuz.karart(true, 0.05 if test_modu else 0.9)
	if yaz and yer == "pansiyon": # kapıdan mı çıktı, sokaktan mı döndü
		durum["pansiyon"] = "kat" if mekan == "buro" else "sokak"
	if yaz and yer == "buro" and mekan == "pansiyon":
		durum["koridordan"] = true
	if yaz and bolum["mekanlar"].has(yer) and [mekan, yer] not in [["buro", "pansiyon"], ["pansiyon", "buro"]] and randf() < 0.45:
		hava_kur("yagmur" if hava == "kar" else "kar") # yolda hava dönmüş
	mekan = yer
	if yaz and bolum["mekanlar"].has(yer):
		kaydet()
	get_tree().change_scene_to_file(SAHNELER[yer])
	await get_tree().process_frame
	await get_tree().process_frame
	geciste = false

func _process(d: float) -> void:
	if not get_tree().paused:
		sure_sn += d
		if mekan not in ["acilis", "son"]: # sinemada havayı sahne seçer
			_hava_isle(d)

func _hava_isle(d: float) -> void:
	_hava_t -= d
	if _hava_t > 0.0:
		return
	if yagan != "": # önce diner
		_hava_t = HAVA_ARA[yagan]
		yagan = ""
	else: # sonra öbürü başlar
		hava = "yagmur" if hava == "kar" else "kar"
		yagan = hava
		_hava_t = randf_range(150.0, 270.0)
	_hava_uygula(false)

## Havayı bir anda değiştirir; ekran karanlıkken ya da sinemada kesme anında.
func hava_kur(h: String) -> void:
	hava = h
	yagan = h
	_hava_t = randf_range(150.0, 270.0)
	_hava_uygula(true)

func _hava_uygula(ani: bool) -> void:
	for n in get_tree().get_nodes_in_group("hava"):
		hava_ver(n, ani)
	Ses.hava_uygula()

## Yağış parçacığını ya da kış camını o anki havaya uydurur.
func hava_ver(n: Node, ani := true) -> void:
	if n is GPUParticles3D:
		var acik: bool = n.get_meta("yagis") == yagan
		if acik:
			n.preprocess = n.lifetime if ani else 0.0
			n.visible = true
			n.restart()
		elif ani:
			n.visible = false
		n.emitting = acik
		return
	var m: ShaderMaterial = (n as MeshInstance3D).material_override
	for t: String in ["kar", "yagmur"]:
		var h := 1.0 if t == yagan else 0.0
		if ani:
			m.set_shader_parameter(t, h)
		else:
			n.create_tween().tween_property(m, "shader_parameter/" + t, h, 2.5)

# --- koşul ve etkiler
func kosul(k: Variant) -> bool:
	if k == null:
		return true
	if k is Array and not k.is_empty() and k[0] is String and k[0] == "|": # biri yeter
		return k.slice(1).any(func(x): return kosul(x))
	if k is Array:
		return k.all(func(x): return kosul(x))
	var s: String = k
	if s.begins_with("!"):
		return not kosul(s.substr(1))
	if s.begins_with("var:"):
		return s.substr(4) in kanitlar
	if s.begins_with("not:"):
		return s.substr(4) in notlar
	if s.begins_with("sabir:"):
		return int(sabir.get(s.substr(6), 0)) > 0
	if s.begins_with("guven:"): # guven:kadir:2 -> en az iki
		var g := s.split(":")
		return int(guven.get(g[1], 0)) >= int(g[2])
	if s.begins_with("hava:"):
		return s.substr(5) == hava
	return bayrak.get(s, false)

func etki(liste: Variant) -> void:
	for e: String in (liste if liste is Array else [liste]):
		var p := e.split(":")
		match p[0]:
			"bayrak":
				bayrak[p[1]] = true
			"sil":
				bayrak.erase(p[1])
			"al":
				if p[1] not in kanitlar:
					kanitlar.append(p[1])
					bayrak["eksik_kanit"] = not kosul(["var:belge", "var:makbuz", "var:filtre"])
					Ses.efekt("ipucu", -4)
					Arayuz.bildir("Kanıt: " + bolum["kanitlar"][p[1]]["ad"])
			"not":
				if p[1] not in notlar:
					notlar.append(p[1])
					Ses.efekt("kagit", -8)
					Arayuz.bildir("Deftere yazıldı")
			"sabir":
				sabir[p[1]] = int(sabir.get(p[1], 0)) + int(p[2])
				if int(sabir[p[1]]) <= 0:
					bayrak["kapali_" + p[1]] = true
			"guven":
				guven[p[1]] = int(guven.get(p[1], 0)) + int(p[2])
			"ruh":
				ruh[p[1]] = p[2]
			"soru_hesapla": # gece Nur'a kaç soru sığar: gündüz kime nasıl davrandığına bağlı
				bayrak.erase("kapali_nur")
				sabir["nur"] = maxi(1, 2 + (2 if kosul("riza_dost") else 0) - (1 if kosul("riza_kirildi") else 0) - (1 if kosul("emanet_uyandi") else 0))
			"dosya":
				Arayuz.dosya()
			"gorev":
				gorev = p[1]
				Arayuz.bildir("Yeni görev: " + bolum["gorevler"][p[1]])
			"ses":
				Ses.efekt(p[1], float(p[2]) if p.size() > 2 else 0.0)
			"muzik":
				Ses.muzik(p[1])
			"git":
				git(p[1])
			"olay":
				olay.emit(p[1])
			_:
				push_error("Bilinmeyen etki: " + e)
	degisti.emit()
