class_name Konusma
extends RefCounted
## Yazı aktıkça konuşanın ağzı kapalı sesini hece hece çalar. Söz yok, tonu var.

const SESLI := "aeıioöuüAEIİOÖUÜâî"
## Ruh hâli: perde, ses farkı (dB), harf hızı, iki hece arası en az süre
const RUH := {"sakin": [1.0, 0.0, 46.0, 0.15], "urkek": [1.13, -3.0, 54.0, 0.115], "kizgin": [0.93, 3.5, 60.0, 0.12], "kirgin": [0.91, -4.0, 31.0, 0.25], "yumusak": [0.97, -1.5, 37.0, 0.19]}
const BENZER := {"sema": "nur", "takunyali": "cevdet", "kapi11": "sukru", "kapi12": "virjin", "kapi13": "muhsin"}

var kim := ""
var ruh := "sakin"
var metin := ""
var db := 0.0
var _i := 0
var _son := -1.0

func basla(k: String, m: String, r := "sakin", ses := 0.0) -> void:
	kim = BENZER.get(k, k)
	metin = m
	ruh = r if RUH.has(r) else "sakin"
	db = ses
	_i = 0
	_son = -1.0

static func hiz(r: String) -> float:
	return RUH.get(r, RUH["sakin"])[2]

## Noktada durulur, virgülde nefes alınır.
static func durak(m: String, i: int) -> float:
	if i < 1 or i >= m.length() or m[i] != " ":
		return 0.0
	return 0.26 if m[i - 1] in ".?!" else (0.11 if m[i - 1] in ",:;" else 0.0)

func ilerle(n: int, zaman: float) -> void:
	var calacak := false
	while _i < mini(n, metin.length()):
		calacak = calacak or metin[_i] in SESLI
		_i += 1
	var a: Array = RUH[ruh]
	if not calacak or zaman - _son < a[3]:
		return
	_son = zaman
	# cümlenin sonuna doğru ses iner, soruda kalkar
	var kalan := metin.substr(_i, 14)
	var son := 1.0
	if "?" in kalan:
		son = 1.13
	elif "." in kalan:
		son = 0.93
	Ses.hece(kim, a[0] * son * randf_range(0.97, 1.03), a[1] + db)
