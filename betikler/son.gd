extends Sinematik
## Bölüm 1'in üç sonu ve ortak kapanış. Replikler veri/son.json içinde.

const KAPANIS := 20.0
var tur := "hatirlat"
var t0 := 0.0
var b: Buro

func kur() -> void:
	sonra = "menu"
	for t: String in ["hatirlat", "birak", "yayinla"]:
		if Oyun.kosul("son_" + t):
			tur = t
	var v: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://veri/son.json"))
	muzik_adi = v["muzik"]
	t0 = v[tur]["sure"]
	sure = t0 + KAPANIS + 9.0
	# beşinci öğe koşuldur: aynı son, yapılanlara göre başka cümlelerle anlatılır
	altyazilar = v[tur]["altyazi"].filter(func(a: Array) -> bool: return a.size() < 5 or Oyun.kosul(a[4])).map(func(a: Array) -> Array: return a.slice(0, 4))
	for a: Array in v["kapanis"]:
		altyazilar.append([a[0] + t0, a[1], a[2], a[3]])
	call("_" + tur)
	b = set_ekle("buro", Buro.new())
	cekimler.append([t0, "buro", Vector3(-0.7, 1.62, 0.4), Vector3(-0.75, 1.7, -8), Vector3(-0.48, 1.42, -3.7), Vector3(-0.05, 1.55, -8), 52, 34])
	olaylar.append([0.0, func() -> void: Ses.ortam({"ruzgar_dongu": -26.0})])
	olaylar.append([t0, func() -> void: Ses.ortam({"ruzgar_dongu": -20.0, "saat_dongu": -28.0})])
	olaylar.append([t0 + KAPANIS, func() -> void: Arayuz.baslik_kur("BİRİNCİ BÖLÜMÜN SONU", "İşe Giden Ölü", 76)])

func _hatirlat() -> void:
	var e := set_ekle("ev", Ev.new())
	var s := e.kisi("sema", Vector3(-0.25, 0, -0.5), 90, "otur")
	s.get_node(NodePath(s.get_path_to(s.find_child("Yuz", true, false)))).visible = false
	var ece := e.kisi("ece", Vector3(0.32, 0, -0.42), -95, "uzan")
	e.kisi("kadir", Vector3(-2.9, 0, 2.3), 130).visible = not Oyun.kosul("kapali_kadir")
	cekimler = [
		[0.0, "ev", Vector3(1.9, 1.5, 2.2), Vector3(0, 1.0, -0.5), Vector3(1.3, 1.4, 1.5), Vector3(0, 1.0, -0.5), 48, 42],
		[11.6, "ev", Vector3(0.75, 1.3, 0.1), Vector3(-0.2, 1.17, -0.5), Vector3(0.6, 1.28, -0.02), Vector3(-0.2, 1.17, -0.5), 34, 28],
		[20.6, "ev", Vector3(-0.9, 1.35, 0.7), Vector3(0.32, 1.0, -0.42), Vector3(-0.75, 1.3, 0.55), Vector3(0.32, 1.0, -0.42), 40, 36],
		[31.0, "ev", Vector3(0.4, 1.5, 0.6), Vector3(0, 1.3, 3), Vector3(0.2, 1.5, 1.4), Vector3(0, 1.4, 3), 50, 42],
		[38.4, "ev", Vector3(1.2, 1.6, -0.2), Vector3(-2.9, 1.1, 2.3), Vector3(0.7, 1.6, 0.1), Vector3(-2.9, 1.1, 2.3), 40, 36],
		[43.6, "ev", Vector3(2.4, 1.7, 2.3), Vector3(0, 1.0, -0.5), Vector3(2.9, 1.9, 2.7), Vector3(0, 1.0, -0.5), 46, 50]]
	olaylar = [[12.2, func() -> void:
		s.find_child("Yuz", true, false).visible = true
		Ses.efekt("kagit", -6, 1.3)
		ece.eylem = "dur"],
		[17.4, func() -> void: s.eylem = "otur"],
		[25.4, func() -> void:
			ece.eylem = "saril"
			ece.position = Vector3(0.14, 0, -0.44)
			ece.bas_ek = Vector3(14, 0, 12)
			s.bas_ek = Vector3(14, 0, -8)],
		[32.0, func() -> void: Ses.efekt("kapi_vur", -16, 0.8)],
		[34.6, func() -> void: Ses.efekt("kapi_vur", -14, 0.8)]]

func _birak() -> void:
	var e := set_ekle("ev", Ev.new())
	var ece := e.kisi("ece", Vector3(0.0, 0, 1.2), 10)
	var kese := e.esya("kafa_kese", Vector3(0.05, 0.17, 2.55), 1.15, {"kese": "a98a62"})
	kese.visible = false
	kese.rotation_degrees.y = 170
	cekimler = [
		[0.0, "ev", Vector3(0.9, 1.6, 2.7), Vector3(0, 1.0, 1.2), Vector3(0.7, 1.45, 2.5), Vector3(0, 1.0, 1.2), 46, 40],
		[15.6, "ev", Vector3(-0.8, 0.9, 1.5), Vector3(0.05, 0.25, 2.55), Vector3(-0.55, 0.65, 1.75), Vector3(0.05, 0.22, 2.55), 44, 36],
		[22.0, "ev", Vector3(-1.5, 1.3, 0.6), Vector3(0, 0.85, 1.9), Vector3(-1.2, 1.2, 0.8), Vector3(0, 0.85, 1.9), 44, 38],
		[33.6, "ev", Vector3(1.6, 1.5, 1.6), Vector3(3.3, 1.1, -0.2), Vector3(1.9, 1.35, -0.9), Vector3(3.3, 1.15, -0.4), 46, 40],
		[41.4, "ev", Vector3(2.4, 1.3, -0.4), Vector3(3.3, 1.18, -0.3), Vector3(2.65, 1.25, -0.4), Vector3(3.3, 1.2, -0.3), 40, 32]]
	olaylar = [[15.6, func() -> void:
		kese.visible = true
		ece.position.z = 1.9
		ece.rotation_degrees.y = 0
		ece.bas_ek.x = 26],
		[22.2, func() -> void:
			ece.rotation_degrees.y = -130
			ece.bas_ek.x = -6
			kese.position = Vector3(0.05, 0.17, 2.6)]]

func _yayinla() -> void:
	var m: Meydan = set_ekle("meydan", Meydan.new())
	m.kalabalik_goster(false)
	m.aziz.visible = false
	m.yil(6)
	m.gok.set_shader_parameter("kapanis", 1.0)
	m.gok.set_shader_parameter("panel", Color("4b515e"))
	m.gokyuzu(Color.WHITE, Color.WHITE, Color("4d5058"), Color("a9abb5"), 0.75, Color("e6d8c4"), 0.9)
	for k in m.esyali:
		k.eylem = "bak"
	var ece := m.kisi("ece", Vector3(0.4, 0, 1.4), 10)
	ece.visible = false
	var kagit := m.kul_yagdir(Vector3(0, 4, -2), Vector3(8, 5, 8), 260, Color("e2d9c0"))
	var q := QuadMesh.new()
	q.size = Vector2(0.17, 0.24)
	q.material = m.isikli("d9cfb4", 0.95)
	(q.material as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	(q.material as StandardMaterial3D).billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	kagit.draw_pass_1 = q
	kagit.transform_align = GPUParticles3D.TRANSFORM_ALIGN_DISABLED
	var pm: ParticleProcessMaterial = kagit.process_material
	pm.angle_min = -180
	pm.angle_max = 180
	pm.angular_velocity_min = -90
	pm.angular_velocity_max = 90
	var a := Atolye.new()
	a.gece = true
	set_ekle("atolye", a)
	var r := a.kisi("riza", Vector3(6.6, 0.3, -1.7), -35)
	var nur := a.kisi("nur", Vector3(-3.6, 0, -4.02), 0, "dik")
	cekimler = [
		[0.0, "meydan", Vector3(0, 7.5, 7.5), Vector3(0, 5, -8), Vector3(0.4, 2.2, 6.0), Vector3(0, 2.0, -5), 58, 52],
		[7.0, "meydan", Vector3(-2.6, 2.6, -2.2), Vector3(-4.2, 4.4, -5.6), Vector3(-3.0, 2.8, -2.6), Vector3(-4.2, 4.5, -5.6), 46, 40],
		[14.6, "meydan", Vector3(-3.6, 1.6, 2.4), Vector3(-1.8, 1.4, -1.2), Vector3(0.6, 1.6, 2.4), Vector3(1.8, 1.4, -1.8), 42, 42],
		[21.0, "atolye", Vector3(5.2, 1.9, 0.3), Vector3(6.6, 2.0, -1.7), Vector3(5.6, 1.95, -0.3), Vector3(6.6, 2.02, -1.7), 38, 28],
		[26.6, "atolye", Vector3(-1.4, 1.7, -1.4), Vector3(-3.6, 1.0, -3.7), Vector3(-0.9, 1.8, -0.9), Vector3(-3.6, 1.0, -3.7), 44, 46],
		[33.4, "meydan", Vector3(1.3, 1.2, 3.6), Vector3(0.4, 1.0, 1.4), Vector3(1.0, 1.15, 3.0), Vector3(0.4, 1.0, 1.4), 42, 36],
		[44.0, "meydan", Vector3(0.2, 1.8, 4.4), Vector3(0.4, 1.5, -4), Vector3(0.2, 5.5, 9.0), Vector3(0, 2.5, -8), 46, 56]]
	olaylar = [[21.0, func() -> void: Ses.efekt("saat_dongu", -6)],
		[29.6, func() -> void:
			nur.visible = Oyun.kosul("dosya_tamam")
			Ses.efekt("kapi_ac", -10, 0.8)],
		[33.4, func() -> void: ece.visible = true]]
	a.spot(Vector3(4.8, 3.2, 0.6), Vector3(6.6, 1.9, -1.7), "ffe0b0", 3.5, 6, 34)
	r.bas_ek.z = 4

func her_kare() -> void:
	var o := 1.0 - ara(0.2, 1.8)
	for i in range(1, cekimler.size()):
		var c: float = cekimler[i][0]
		if cekimler[i][1] != cekimler[i - 1][1] or tur == "birak" and i == 1:
			o = maxf(o, ara(c - 0.8, c - 0.05) * (1.0 - ara(c + 0.05, c + 1.0)))
	o = maxf(o, ara(t0 + KAPANIS - 1.0, t0 + KAPANIS))
	Arayuz.ortu_ayarla(o)
	if zaman > t0 + KAPANIS:
		Arayuz.baslik_ayarla(ara(t0 + KAPANIS + 0.2, t0 + KAPANIS + 1.4) * (1.0 - ara(sure - 1.6, sure - 0.4)), ara(t0 + KAPANIS + 1.6, t0 + KAPANIS + 2.6))

