class_name KarsiSofra
extends Node
## Karşıda her gece iki tabak koyan kişi. Tek söz yok: Deniz çorbasını o sofra kuruluyken içerse boş yerin tabağı azalır.
## İç sesler veri/daire.json (st_...). Kayıt user://daire_sofra.json.

const YER := -0.02         ## kendi yeri (pencerenin ortasına göre)
const BOS := -0.36         ## boş yerin tabağı
const ARKA := 1.62         ## masanın arkasında yürüdüğü derinlik
const OTUR := 1.52
const TABAKLI := 40        ## resimdeki kareler
const YURUR := 56
const KASIK := [48, 49, 50, 49]
const KASIK_T := [1.5, 1.8, 2.8, 3.1, 3.5]

var d: Daire
var k: Kullanim
var veri := {"gece": 0, "birlikte": 0, "kalan": 150.0, "kase_bos": false, "dendi": []}
var yol := "user://daire_sofra.json"
var isle := true           ## başka sınamalarda işlemez
var evre := ""             ## "", kur, bekler, ye, dur, topla
var yerinde := true        ## kendi yerinde mi; uzun süre yalnız kalırsa boş yere oturur
var kendi := -1.0          ## tabaklar: -1 yok, 0..1 çorba
var oteki := -1.0
var ic := ""               ## dürbün inince söylenecek
var _c: Dictionary
var _et := 0.0
var _isler: Array = []
var _is_t := 0.0
var _oteki_h := -1.0
var _tepki := -1.0         ## Deniz yudum aldıktan sonra geçen süre
var _katildi := false
var _goz := 0.0
var _haber := true
var _son := -1
var _gec := 1.0
var _kase_t := 0.0

func _ready() -> void:
	_c = d.karsi.tabak
	if Oyun.test_modu:
		yol = "user://test_daire_sofra.json"
		isle = false
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(yol)) if FileAccess.file_exists(yol) else null
	if v is Dictionary:
		veri.merge(v, true)
		for a: String in ["gece", "birlikte"]:
			veri[a] = int(veri[a])
		veri["kalan"] = minf(veri["kalan"], 150.0)
	_kaseyi_goster()

func kaydet() -> void:
	var f := FileAccess.open(yol, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(veri, "\t"))

func soyle(id: String) -> void:
	if id in veri["dendi"]:
		return
	veri["dendi"].append(id)
	kaydet()
	k.soyle(id)

func kurulu() -> bool:
	return evre in ["bekler", "ye", "dur"]

func perde_kapali() -> bool:
	return k.acik.get("d_perde", false)

func uyudu() -> void:
	if evre == "":
		veri["kalan"] = minf(veri["kalan"], 14.0)

# --- Deniz'in tarafı
## Deniz çorbasından bir yudum aldı.
func yudum() -> void:
	if not kurulu() or perde_kapali() or oteki <= 0.0:
		return
	_oteki_h = maxf(_oteki_h - 1.0 / 3.0, 0.0)
	if _oteki_h < 0.05:
		_oteki_h = 0.0
	_tepki = 0.0
	if not _katildi:
		_katildi = true
		veri["birlikte"] += 1
		kaydet()
	if isle:
		get_tree().create_timer(1.6, false).timeout.connect(func() -> void: soyle("st_yudum"))

## Kâseler tencereden dolduruldu.
func dolduruldu() -> void:
	if veri["kase_bos"]:
		veri["kase_bos"] = false
		kaydet()
	_kaseyi_goster()

func _kaseyi_goster() -> void:
	(d.oynar["corba2"] as Node3D).visible = not veri["kase_bos"]

## Dürbünle o pencereye bakılıyor mu; ne görüldüyse iç sesi dürbün inince gelir.
func _bak(dt: float) -> void:
	var o := d.oyuncu.kamera
	if o.fov > 14.0 or ic != "":
		return
	var a := rad_to_deg((-o.global_basis.z).angle_to(hedef() - o.global_position))
	_goz = _goz + dt if a < 3.0 and evre != "" else 0.0
	if _goz < 1.6:
		return
	var g: Array = veri["dendi"]
	for x: Array in [["st_selam", oteki == 0.0 and _katildi], ["st_inen", _katildi and oteki < 0.95 and oteki >= 0.0], ["st_yer", kurulu() and not yerinde], ["st_bekler", evre == "bekler"], ["st_durbun", evre == "ye" and yerinde and not _katildi]]:
		if x[1] and x[0] not in g:
			ic = x[0]
			return

func durbun_bitti() -> void:
	_goz = 0.0
	if ic != "":
		soyle(ic)
		ic = ""

func hedef() -> Vector3:
	return Vector3(_c["x"], _c["y"], Daire.KARSI)

# --- karşının tarafı
func _process(dt: float) -> void:
	if k.mektup.bakiyor:
		_bak(dt)
	if not isle or not d.karsi.is_visible_in_tree():
		return
	ilerle(dt)
	var o := d.oyuncu
	if o.kilitli or Arayuz.soz() or k.yer == "durbun":
		return
	if not _haber and evre in ["kur", "bekler", "ye"] and not perde_kapali() and o.global_position.z < 0.6 and -o.kamera.global_basis.z.z < -0.75:
		_haber = true
		if "st_ilk" not in veri["dendi"]:
			soyle("st_ilk")
		elif k.yer == "":
			k.hatirlat("Karşıda sofra kuruluyor", 4.0)
	if veri["kase_bos"] and "st_kase" not in veri["dendi"]: # kendi ikinci kâsesinin başına gelince
		var f: Vector3 = (d.oynar["corba2"] as Node3D).global_position - o.kamera.global_position
		_kase_t = _kase_t + dt if f.length() < 1.7 and (-o.kamera.global_basis.z).angle_to(f) < 0.40 else 0.0
		if _kase_t > 0.7:
			soyle("st_kase")

func _evreye(e: String) -> void:
	evre = e
	_et = 0.0

func ilerle(dt: float) -> void:
	_et += dt
	_gec = minf(_gec + dt * 4.0, 1.0)
	if _tepki >= 0.0:
		_tepki += dt
	if oteki >= 0.0 and _oteki_h >= 0.0:
		oteki = move_toward(oteki, _oteki_h, dt * 0.22)
	match evre:
		"":
			if not perde_kapali():
				veri["kalan"] -= dt
			if veri["kalan"] <= 0.0:
				veri["gece"] += 1
				kaydet()
				_basla()
		"kur":
			if _yap(dt):
				_evreye("bekler" if veri["birlikte"] > 0 and yerinde else "ye")
		"bekler": # geçen gece biri eşlik etmişti; başlamadan ona bakar
			_kare(YER, OTUR, 53 if fmod(_et, 9.0) > 6.2 else 52)
			if _tepki >= 0.0 or _et > 40.0:
				_evreye("ye")
		"ye":
			_ye(dt)
		"dur": # kendi tabağı bitti, ötekine bakar
			if not _tepkide():
				if yerinde:
					_kare(YER, OTUR, 51 if fmod(_et, 14.0) < 10.5 else 52)
				else:
					_kare(-0.50, 1.18, 55)
			if _et > 26.0 and (_tepki < 0.0 or _tepki > 24.0):
				_evreye("topla")
				_isler = [["git", BOS if yerinde else -0.36, YURUR], ["al", 1], ["git", YER, TABAKLI], ["al", 0], ["git", 2.4, TABAKLI]]
				_is_t = 0.0
				_c["px"] = YER if yerinde else -0.50
		"topla":
			if _yap(dt):
				_c["a"].w = 0.0
				_c["hedef"] = 0.0
				if _katildi and veri["birlikte"] >= 2:
					veri["kase_bos"] = true
					_kaseyi_goster()
				veri["kalan"] = 240.0
				_evreye("")
				kaydet()
	_c["b"] = Vector4(_c.get("eski", Vector4.ZERO))
	_c["b"].w *= 1.0 - _gec
	if absf(_c["a"].w) > 0.01 and _gec < 1.0:
		_c["a"].w = signf(_c["a"].w) * maxf(_gec, 0.02)
	_c["tabaklar"] = Vector4(kendi, oteki, clampf(_c["isik"], 0.0, 1.0) * (1.0 if evre in ["kur", "bekler", "ye"] else 0.4), 0.0)

func _basla() -> void:
	yerinde = veri["birlikte"] > 0 or veri["gece"] < 4 or veri["gece"] % 2 == 1
	_katildi = false
	_tepki = -1.0
	_haber = false
	kendi = -1.0
	oteki = -1.0
	_oteki_h = -1.0
	_c["hedef"] = _c["guc"]
	_c["px"] = 2.4
	_evreye("kur")
	_is_t = 0.0
	_isler = [["bekle", 2.0], ["git", YER, TABAKLI], ["koy", 0], ["git", BOS, TABAKLI], ["koy", 1], ["bekle", 1.4], ["git", YER if yerinde else -0.50, YURUR]]

## Sıradaki işi yapar; işler bitince doğru döner.
func _yap(dt: float) -> bool:
	if _isler.is_empty():
		return true
	_is_t += dt
	var i: Array = _isler[0]
	var bitti := false
	match i[0]:
		"bekle":
			bitti = _is_t > i[1]
		"git":
			var u: float = i[1] - _c["px"]
			if absf(u) < 0.02:
				bitti = true
			else:
				_c["px"] += signf(u) * minf(absf(u), 0.62 * dt)
				_kare(_c["px"], ARKA, i[2] + int(_is_t * 5.6) % 8, signf(u))
		"koy", "al":
			_kare(_c["px"], 1.56, 54)
			if _is_t > 0.8:
				var v := 1.0 if i[0] == "koy" else -1.0
				if i[1] == 0:
					kendi = v
				else:
					oteki = v
					_oteki_h = v
			bitti = _is_t > 1.5
	if bitti:
		_isler.pop_front()
		_is_t = 0.0
	return false

## Bir kareyi gösterir; duruş değişince eskisi kısa bir an içinde silinir.
func _kare(x: float, z: float, kare: int, yon := 1.0) -> void:
	var tur := kare / 8 * 8 if kare < 48 or kare > 55 else kare
	if tur != _son:
		if absf(_c["a"].w) > 0.5:
			_c["eski"] = _c["a"]
			_gec = 0.0
		_son = tur
	_c["a"] = Vector4(x, z, kare, yon)

## Deniz yudum aldığında: durur, boş yerin tabağına bakar, sonra cama. Tabak dibini bulduysa kaşığını kaldırır.
func _tepkide() -> bool:
	if _tepki < 0.0 or _tepki > (16.0 if oteki <= 0.0 else 8.0):
		return false
	if not yerinde: # sahibinin yeri doldu; kendi yerine döner
		yerinde = true
		_c["px"] = -0.50
		_isler = [["git", YER, YURUR]]
		_is_t = 0.0
	if not _isler.is_empty():
		_yap(get_process_delta_time() if isle else 1.0 / 30.0)
	elif _tepki < 4.0:
		_kare(YER, OTUR, 51)
	elif oteki <= 0.0 and _tepki > 5.5:
		_kare(YER, OTUR, 53)
	else:
		_kare(YER, OTUR, 52)
	return true

func _ye(dt: float) -> void:
	if _tepkide():
		return
	if not yerinde: # boş yerde kendi oturuyor; iki tabağa da el sürmez
		_kare(-0.50, 1.18, 55)
		if _et > 70.0:
			_evreye("dur")
		return
	var t := fmod(_et, 17.5)
	if t > 14.0: # her dört kaşıkta bir yan tabağa bakar
		_kare(YER, OTUR, 51)
	else:
		var u := fmod(t, 3.5)
		var i := 0
		while i < 3 and u > KASIK_T[i]:
			i += 1
		_kare(YER, OTUR, 48 if u > KASIK_T[3] else KASIK[i])
		kendi = maxf(kendi - dt / 52.0, 0.0)
	if kendi <= 0.0:
		_evreye("dur")
