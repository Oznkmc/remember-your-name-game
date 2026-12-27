class_name Sinematik
extends Mekan
## Saate bağlı sinematik: çekimler, altyazılar ve olaylar. Duraklatılır, geçilir.

var zaman := 0.0
var sure := 10.0
var muzik_adi := ""
var altyazilar: Array = []      ## [başlangıç, süre, kim, metin]
var cekimler: Array = []        ## [başlangıç, set, konum0, bakış0, konum1, bakış1, fov0, fov1]
var olaylar: Array = []         ## [zaman, Callable]
var setler: Dictionary = {}     ## ad: Mekan
var kam := Camera3D.new()
var dunya := WorldEnvironment.new()
var _olay_i := 0
var _alt_i := -1
var _bitti := false
var sonra := "buro"

func _ready() -> void:
	ortamli = false
	oynanir = false
	super()
	add_child(dunya)
	kam.near = 0.04
	add_child(kam)
	kam.make_current()
	ekran_islemi(kam)
	Arayuz.oyuncu = null
	Arayuz.oynanis_goster(false)
	Arayuz.sinema(true)
	Arayuz.sahne_gecilebilir = bitir
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	olaylar.sort_custom(func(a, b): return a[0] < b[0])
	if muzik_adi != "":
		Ses.muzik(muzik_adi, 0.05, false)
	_isle()

func set_ekle(ad: String, m: Mekan) -> Mekan:
	m.ortamli = false
	m.oynanir = false
	m.visible = false
	add_child(m)
	setler[ad] = m
	return m

func git_zamana(t: float) -> void: ## sınama için ileri sar
	zaman = t
	for m in Ses._muzik:
		if m.playing:
			m.seek(t)

func _process(d: float) -> void:
	if _bitti:
		return
	zaman += d
	var m := Ses.muzik_ani()
	if muzik_adi != "" and m > 0.3 and absf(m - zaman) > 0.12 and Ses._calan == muzik_adi:
		zaman = lerpf(zaman, m, 0.08 if absf(m - zaman) < 1.5 else 1.0)
	_isle()
	if zaman >= sure:
		bitir()

func _isle() -> void:
	while _olay_i < olaylar.size() and olaylar[_olay_i][0] <= zaman:
		olaylar[_olay_i][1].call()
		_olay_i += 1
	var yeni := -1
	for i in altyazilar.size():
		if zaman >= altyazilar[i][0] and zaman < altyazilar[i][0] + altyazilar[i][1]:
			yeni = i
	if yeni != _alt_i:
		_alt_i = yeni
		Arayuz.altyazi(altyazilar[yeni][2] if yeni >= 0 else "", altyazilar[yeni][3] if yeni >= 0 else "")
	var c: Array = []
	var son := sure
	for i in cekimler.size():
		if cekimler[i][0] <= zaman:
			c = cekimler[i]
			son = cekimler[i + 1][0] if i + 1 < cekimler.size() else sure
	if c.is_empty():
		c = cekimler[0]
	for ad: String in setler:
		setler[ad].visible = ad == c[1]
	dunya.environment = setler[c[1]].ortam
	var k := clampf((zaman - c[0]) / maxf(son - c[0], 0.01), 0.0, 1.0)
	k = lerpf(k, smoothstep(0.0, 1.0, k), 0.6)
	var e := Vector3(sin(zaman * 0.9), sin(zaman * 1.23 + 1.0), 0) * 0.006
	kam.position = (c[2] as Vector3).lerp(c[4], k) + e
	kam.look_at((c[3] as Vector3).lerp(c[5], k) + e * 0.5, Vector3.UP)
	kam.fov = lerpf(c[6], c[7], k)
	her_kare()

func her_kare() -> void: pass

func bitir() -> void:
	if _bitti:
		return
	_bitti = true
	Arayuz.altyazi("", "")
	Arayuz.ortu_ayarla(maxf(Arayuz._ortu.modulate.a, 0.0))
	Ses.muzik("", 1.0)
	Ses.ortam({})
	await Oyun.git(sonra)
	Arayuz.basligi_sil()

## a..b arasında 0'dan 1'e
func ara(a: float, b: float) -> float:
	return smoothstep(a, b, zaman)
