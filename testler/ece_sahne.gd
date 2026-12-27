extends Node
## Gerçekçi Ece'nin gelişini baştan sona oynar: -- <al|ret> [kare klasörü]
## Kapı çalar, oyuncu açar, Ece yürür, bütün seçenekler konuşulur; yolda eşyaya, kapıya ve oyuncuya değmediği ölçülür.
var _hata := 0
var _yol := "al"
var _kls := ""
var _no := 0
var _us := 0
var _sakin := 0      ## kare kaydından beri geçen kare (kaydın kendi takılması sayılmasın)
var s: Daire

func _ol(k: bool, ad: String) -> void:
	if not k:
		_hata += 1
		print("HATA ", ad)

func _kare(ad: String) -> void:
	if _kls == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(_kls.path_join("s_%02d_%s.jpg" % [_no, ad]), 0.92)
	_no += 1
	_sakin = 0

func _sec(id: String, acik: Array) -> int:
	if id == "d_e_karar" and 1 not in acik:
		return 0 if _yol == "al" else 2
	return 1 if id == "d_e_karar" else acik[0]

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	_yol = a[0]
	_kls = a[1] if a.size() > 1 else ""
	Oyun.test_modu = true
	Oyun.hava_kur("kar")
	Engine.time_scale = 1.0 if _kls != "" else 3.0
	Arayuz.otomatik = _sec
	s = load("res://sahneler/daire_deneme.tscn").instantiate()
	add_child(s)
	while not Arayuz.mesgul(): # girişteki iç ses
		await get_tree().process_frame
	while Arayuz.mesgul():
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	for e: String in ["d_yatak", "d_dolap", "d_koli"]:
		_ol(not Oyun.kosul("d_calindi"), "kapı erken çaldı")
		await s.etkilesimler[e].kullan()
		while Arayuz.mesgul():
			await get_tree().process_frame
		await get_tree().create_timer(0.3).timeout
	for i in 90: # hızlı sınamada tek satırlık söz bir karede biter, sayılmaz; o zaman 40 saniye kuralı çalar
		if Oyun.kosul("d_calindi"):
			break
		await get_tree().create_timer(0.5).timeout
	_ol(Oyun.kosul("d_calindi"), "kapı çaldı")
	_ol(s.etkilesimler["d_kapi"].eylem == "Aç", "kapı açılabilir")
	s.oyuncu.position = Vector3(0.9, 0, 2.1) # en kötü yer: tam kapının önü
	s.oyuncu.yonel(180)
	await get_tree().create_timer(0.6).timeout
	await _kare("vurus")
	s.etkilesimler["d_kapi"].kullan()
	var kar := 0
	var son := Vector3.INF
	var t := 0.0
	var d0 := 0.0
	var d := 0.0
	var en_uzun := 0.0
	var en_oy := 9.0
	var en_kl := 9.0
	var kons := 0.0
	var cekim := {}
	while t < 60.0 and not s.etkilesimler.has("d_e_son"):
		await get_tree().process_frame
		d0 = d
		d = get_process_delta_time()
		t += d
		var us := Time.get_ticks_usec()
		if t > 0.2 and us - _us < 1000000 and _sakin > 3:
			en_uzun = maxf(en_uzun, (us - _us) / 1000.0)
		_us = us
		_sakin += 1
		if s.ece == null:
			continue
		var p := s.ece.position
		if s.ece.eylem == "yuru":
			kar += 1
			en_oy = minf(en_oy, Vector2(p.x - s.oyuncu.position.x, p.z - s.oyuncu.position.z).length())
			en_kl = minf(en_kl, Vector2(p.x - 0.30, p.z - 0.42).length())
			if p.z > 1.9:
				_ol(s.kapi.rotation_degrees.y < -80.0, "kapı kapalıyken geçti")
			if son != Vector3.INF:
				_ol(p.distance_to(son) < 1.2 * maxf(d, d0) + 0.01, "sıçradı")
			son = p
			for c: Array in [["esik", 2.6], ["yaninda", 1.45], ["koltuk", 0.9]]:
				if p.z < c[1] and not cekim.has(c[0]):
					cekim[c[0]] = true
					await _kare(c[0])
					son = Vector3.INF
		elif p.z < 0.1 and not Arayuz.mesgul() and _kls != "" and not cekim.has("konusma"):
			Arayuz.otomatik = Callable()
		elif Arayuz.mesgul() and _kls != "":
			kons += d
			var ad := "esikte" if p.z > 3.0 else "konusma"
			if not cekim.has(ad):
				cekim[ad] = true
				Arayuz.otomatik = Callable() # yazının ekranda kalması için dur
				await get_tree().create_timer(2.0).timeout
				await _kare(ad)
				Arayuz.otomatik = _sec
				if ad == "konusma":
					Arayuz._secildi.emit(0)
					continue
				var o := InputEventAction.new()
				o.action = "ilerlet"
				o.pressed = true
				for i in 2:
					Input.parse_input_event(o)
					await get_tree().create_timer(0.3).timeout
	_ol(s.etkilesimler.has("d_e_son"), "konuşma bitti")
	if s.ece:
		_ol(s.ece.position.distance_to(Daire.ECE_YERI) < 0.05, "Ece yerinde")
		_ol(s.oyuncu.position.distance_to(Daire.KARSI_YER) < 0.12, "oyuncu karşılama yerinde %s" % s.oyuncu.position)
		_ol(en_oy > 0.5 and en_kl > 0.62, "yol çok yakın: oyuncu %.2f koltuk %.2f" % [en_oy, en_kl])
		_ol(absf(s.kapi.rotation_degrees.y) < 0.5 and not s._koridor.visible, "kapı kapandı")
		_ol(not s.oyuncu.kilitli and not Arayuz.mesgul(), "oyuncu serbest")
		_ol(Oyun.kosul("d_ece_soz") == (_yol == "al"), "karar tutuldu")
		if _yol == "al": # öbür yolda son söz söylenmeden kapıya gidilir
			await s.etkilesimler["d_e_son"].kullan()
			await get_tree().create_timer(0.5).timeout
			await _kare("sonra")
	if _kls != "":
		s.oyuncu.position = Vector3(-0.55, 0, 1.0)
		s.oyuncu.bak(s.ece.bas_konumu() - Vector3(0, 0.15, 0))
		await get_tree().create_timer(1.2).timeout
		await _kare("yakin")
		s.oyuncu.position = Vector3(-1.75, 0, 0.6)
		s.oyuncu.bak(s.ece.position + Vector3(0, 0.75, 0))
		await get_tree().create_timer(1.2).timeout
		await _kare("yandan")
	await _gidis()
	print("yol: oyuncuya en yakın %.2f m, koltuğa %.2f m, %d kare, en uzun kare %.0f ms" % [en_oy, en_kl, kar, en_uzun])
	while Arayuz.mesgul():
		await get_tree().process_frame
	var df: Array = (s.oynar["pano"] as Pano).defter.bilinen
	print("defter: ", df)
	_ol("ece" in df and "siren" not in df, "Ece'nin anlattığı deftere geçti")
	s.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	_ol(not Oyun.bayrak.keys().any(func(b): return b.begins_with("d_") or b.begins_with("secildi_d_")), "bayraklar silindi")
	print("SONUÇ ece %s: %s" % [_yol, "TAMAM" if _hata == 0 else "BAŞARISIZ %d" % _hata])
	get_tree().quit()

## Ece'nin gidişi: kendiliğinden ya da kapıya basınca; kapıdan geçer, sonra koridora çıkılır.
func _gidis() -> void:
	if s.ece == null:
		return
	if _yol == "ret":
		s.oyuncu.position = Vector3(0.75, 0, 2.2) # kanadın önü: kenara çekilmesi gerekir
		(s.etkilesimler["d_kapi"] as Etkilesim).yap.call()
	else:
		s.oyuncu.position = Vector3(1.2, 0, -0.6)
		s.kullanim.otur("yatak") # otururken vakit dolar: önce kalkmalı
	var t := 0.0
	var yurudu := 0.0
	var son := s.ece.position
	var en_oy := 9.0
	var vedalasti := false
	var cek := {}
	while t < 70.0 and s.ece:
		await get_tree().process_frame
		if s.ece == null:
			break
		t += get_process_delta_time()
		vedalasti = vedalasti or (s._ece_gidiyor and Arayuz.mesgul())
		var p := s.ece.position
		yurudu += p.distance_to(son)
		son = p
		if s.ece.eylem == "yuru":
			en_oy = minf(en_oy, Vector2(p.x - s.oyuncu.position.x, p.z - s.oyuncu.position.z).length())
			if p.z > 1.9:
				_ol(s.kapi.rotation_degrees.y < -80.0, "giderken kapı kapalı")
		for c: Array in [["kalkis", 0.5], ["kapida", 1.45], ["cikis", 2.6], ["disarida", 3.6]]:
			if _kls != "" and p.z > c[1] and not cek.has(c[0]):
				cek[c[0]] = true
				await _kare("git_" + c[0])
	print("gidiş: %.1f sn, %.1f m, oyuncuya en yakın %.2f m" % [t, yurudu, en_oy])
	_ol(s.ece == null and vedalasti and son.z > 3.5 and yurudu > 3.0, "Ece vedalaşıp kapıdan çıktı")
	_ol(not s.oyuncu.oturuyor, "ayağa kalktı")
	_ol(en_oy > 0.5, "giderken oyuncuya değdi %.2f" % en_oy)
	_ol(absf(s.kapi.rotation_degrees.y) < 0.5 and not s._koridor.visible and not s.oyuncu.kilitli, "kapı kapandı, oyuncu serbest")
	_ol(not s.kisiler.has("ece") and not s.etkilesimler.has("d_e_son") and s.etkilesimler["d_kapi"].eylem == "Aç", "izi kalmadı")
	await get_tree().create_timer(1.0).timeout
	_ol(not Oyun.kosul("d_calindi") and s.ece == null, "kapı yeniden çalmıyor")
	await KapiGec.cik(s._koridor)
	t = 0.0
	while t < 25.0 and (not s._koridor.disarida or s._koridor.mesgul):
		await get_tree().process_frame
		t += get_process_delta_time()
	_ol(s._koridor.disarida and not s.oyuncu.kilitli, "koridora çıkıldı")
	await get_tree().create_timer(1.5).timeout
	await _kare("koridor")
	await KapiGec.gir(s._koridor)
	_ol(not s._koridor.disarida and not s.oyuncu.kilitli, "eve dönüldü")
