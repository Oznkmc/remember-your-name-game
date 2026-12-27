extends Node
## Müzik geçişleri, ortam döngüleri ve efektler. Otomatik yüklenir: Ses

var _muzik: Array[AudioStreamPlayer] = []
var _etkin := 0
var _gecis: Array = [null, null]
var _calan := ""
var _ortam: Dictionary = {}
var _agiz := AudioStreamPlayer.new()
var _son_hece := -1
var _boguk := AudioEffectLowPassFilter.new()
var _boguk_tw: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for ad in ["Muzik", "Efekt", "Mirilti", "Dublaj"]:
		if AudioServer.get_bus_index(ad) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, ad)
	_boguk.cutoff_hz = 20000.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Muzik"), _boguk)
	for ad: String in ["Muzik", "Efekt"]: # iç ses konuşurken arkadakiler çekilir
		var k := AudioEffectCompressor.new()
		k.sidechain = "Dublaj"
		k.threshold = -27.0 if ad == "Muzik" else -25.0
		k.ratio = 1.9 if ad == "Muzik" else 1.5
		k.attack_us = 2000.0
		k.release_ms = 700.0
		AudioServer.add_bus_effect(AudioServer.get_bus_index(ad), k)
	_agiz.bus = "Mirilti"
	add_child(_agiz)
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Muzik"
		add_child(p)
		_muzik.append(p)

func _yukle(yol: String, dongu: bool) -> AudioStream:
	var s: AudioStreamWAV = load(yol)
	if dongu and s.loop_mode == AudioStreamWAV.LOOP_DISABLED:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = int(s.get_length() * s.mix_rate)
	return s

func muzik(ad: String, sure := 2.5, dongu := true, db := -7.0) -> void:
	if ad == _calan:
		return
	_calan = ad
	var eski := _muzik[_etkin]
	_etkin = 1 - _etkin
	var yeni := _muzik[_etkin]
	for i in 2: # yarım kalan geçiş yeni parçayı susturmasın
		if _gecis[i]:
			_gecis[i].kill()
	yeni.stop()
	var t := create_tween()
	_gecis[0] = t
	t.tween_property(eski, "volume_db", -60.0, sure)
	t.tween_callback(eski.stop)
	if ad != "":
		yeni.stream = _yukle("res://sesler/muzik/%s.wav" % ad, dongu)
		yeni.volume_db = -40.0 if sure > 0.1 else db
		yeni.play()
		_gecis[1] = create_tween()
		_gecis[1].tween_property(yeni, "volume_db", db, maxf(sure, 0.01))

func muzik_ani() -> float:
	return _muzik[_etkin].get_playback_position() if _muzik[_etkin].playing else -1.0

func muzigi_duraklat(d: bool) -> void:
	for m in _muzik:
		m.stream_paused = d

## Ağzı kapalı tek hece; aynı hece art arda gelmez.
func hece(kim: String, perde: float, db: float) -> void:
	var n := randi() % 7
	if n == _son_hece:
		n = (n + 1) % 7
	_son_hece = n
	var yol := "res://sesler/mirilti/%s_%d.wav" % [kim, n]
	if not ResourceLoader.exists(yol):
		return
	_agiz.stream = load(yol)
	_agiz.pitch_scale = perde
	_agiz.volume_db = -4.0 + db
	_agiz.play()

## Odadaki gerginlik müziği boğar: 0 açık, 1 suyun altında.
func gerilim(k: float, sure := 1.2) -> void:
	if _boguk_tw:
		_boguk_tw.kill()
	_boguk_tw = create_tween()
	_boguk_tw.tween_method(func(x: float) -> void: _boguk.cutoff_hz = 20000.0 * pow(0.03, x), log(_boguk.cutoff_hz / 20000.0) / log(0.03), k, sure)

func efekt(ad: String, db := 0.0, perde := 1.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = _yukle("res://sesler/efekt/%s.wav" % ad, false)
	p.bus = "Efekt"
	p.volume_db = db
	p.pitch_scale = perde
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p

func efekt_3b(ad: String, dugum: Node3D, db := 0.0, dongu := false, mesafe := 14.0) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = _yukle("res://sesler/efekt/%s.wav" % ad, dongu)
	p.bus = "Efekt"
	p.volume_db = db
	p.unit_size = 3.0
	p.max_distance = mesafe
	dugum.add_child(p)
	if not dongu:
		p.finished.connect(p.queue_free)
	p.play()
	return p

var _ortam_db: Dictionary = {}

## Yağmur sesi yalnız yağmur yağarken duyulur; kar sessizdir.
func hava_uygula() -> void:
	for ad: String in _ortam:
		if ad.begins_with("yagmur"):
			create_tween().tween_property(_ortam[ad], "volume_db", _hava_db(ad), 2.0)

func _hava_db(ad: String) -> float:
	return -70.0 if ad.begins_with("yagmur") and Oyun.yagan != "yagmur" else float(_ortam_db[ad])

func ortam(adlar: Dictionary) -> void: ## {ad: desibel}
	_ortam_db = adlar
	for ad: String in _ortam.keys():
		if not adlar.has(ad):
			var p: AudioStreamPlayer = _ortam[ad]
			_ortam.erase(ad)
			var t := create_tween()
			t.tween_property(p, "volume_db", -60.0, 1.2)
			t.tween_callback(p.queue_free)
	for ad: String in adlar:
		if not _ortam.has(ad):
			var p := AudioStreamPlayer.new()
			p.stream = _yukle("res://sesler/efekt/%s.wav" % ad, true)
			p.bus = "Efekt"
			p.volume_db = -50.0
			add_child(p)
			p.play()
			_ortam[ad] = p
		create_tween().tween_property(_ortam[ad], "volume_db", _hava_db(ad), 1.5)
