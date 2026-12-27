extends Sinematik
## Oyunun açılışı. Replikler ve süreler veri/acilis.json içinde.

const YILLAR := [63.0, 69.6, 76.2, 82.6, 87.4, 91.6, 96.0]
var m: Meydan
var b: Buro
var deniz: KarakterModeli
var kurban: Kisi
var tutan: Array[Kisi] = []
var _sapka: Array[Node3D] = []

func kur() -> void:
	Oyun.hava_kur("kar")
	var v: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://veri/acilis.json"))
	altyazilar = v["altyazi"].map(func(a): return [a[0], a[1], a[2], a[3]])
	sure = v["sure"]
	muzik_adi = v["muzik"]
	m = set_ekle("meydan", Meydan.new())
	b = set_ekle("buro", Buro.new())
	b.get_node("DuvarYazisi").visible = false # yansımadaki yüzü örtmesin; oyuncu yazıyı sonra kendi bulur
	for l in (b.get_node("Sokak") as Sokak)._lambalar: # aynı sebeple
		l.visible = false
	_buro_ekle()
	_gece_ekle()
	var P := Meydan.PENCERE
	cekimler = [
		[0.0, "meydan", Vector3(0, 9.5, 9.5), Vector3(0, 7, -12), Vector3(0, 9.5, 9.5), Vector3(0, 7, -12), 60, 60],
		[12.4, "meydan", Vector3(0, 9.5, 9.5), Vector3(0, 8, -12), Vector3(0.6, 2.4, 6.6), Vector3(0, 1.4, -4), 60, 50],
		[20.2, "meydan", Vector3(-3.4, 1.55, 3.4), Vector3(-1.4, 1.25, -1.4), Vector3(2.6, 1.55, 3.6), Vector3(2.0, 1.25, -1.2), 42, 42],
		[29.6, "meydan", Vector3(0.9, 1.15, 4.4), Vector3(0.35, 1.0, 1.1), Vector3(0.55, 1.08, 2.55), Vector3(0.35, 0.98, 1.1), 40, 34],
		[36.4, "meydan", Vector3(0.9, 1.7, 10.6), Vector3(-0.2, 3.6, 0), Vector3(-0.5, 1.6, 9.9), Vector3(0, 6.5, 0), 52, 62],
		[43.6, "meydan", Vector3(-1.6, 0.7, 4.6), Vector3(0, 10, -9), Vector3(-0.6, 0.8, 4.2), Vector3(0, 12, -7), 74, 78],
		[50.0, "meydan", Vector3(3.0, 1.6, 4.0), Vector3(-0.4, 1.2, -1.0), Vector3(-2.2, 1.7, 4.3), Vector3(0, 1.2, -1.0), 40, 38],
		[55.6, "meydan", Vector3(0.1, 1.0, 2.7), Vector3(0.35, 1.0, 1.1), Vector3(0.0, 1.0, 2.35), Vector3(0.35, 1.05, 1.1), 36, 30],
		[63.0, "meydan", Vector3(-0.4, 2.3, 5.4), Vector3(0, 2.3, -6), Vector3(-0.4, 2.3, 5.4), Vector3(0, 2.3, -6), 54, 54],
		[96.0, "meydan", Vector3(-0.4, 2.3, 5.4), Vector3(0, 2.3, -6), Vector3(-0.1, 1.9, 2.2), Vector3(0, 3.0, -7), 54, 46],
		[104.0, "meydan", Vector3(-3.5, 2.4, 5.4), Vector3(8, 4.2, -5), Vector3(-2.5, 2.4, 3.4), Vector3(8, 4.8, -7), 58, 54],
		[111.0, "meydan", Vector3(-4.4, 0.55, 2.4), Vector3(0.6, 0.9, -1.6), Vector3(-3.0, 0.5, 2.0), Vector3(2.0, 0.9, -2.6), 50, 48],
		[117.0, "meydan", Vector3(-3.4, 2.6, -2.6), Vector3(-4.2, 4.5, -5.6), Vector3(-3.7, 3.4, -3.4), Vector3(-4.2, 4.5, -5.6), 42, 30],
		[124.2, "meydan", Vector3(-4.5, 1.7, 3.0), P, Vector3(-1.0, 5.4, -6.4), P, 46, 26],
		[133.2, "buro", Vector3(-0.1, 1.75, 1.5), Vector3(-0.95, 1.15, -1.6), Vector3(-0.35, 1.5, 0.55), Vector3(-0.95, 1.1, -1.6), 46, 40],
		[138.6, "buro", Vector3(-0.35, 1.12, -0.72), Vector3(-0.72, 0.85, -1.36), Vector3(-0.62, 1.08, -0.78), Vector3(-0.72, 0.85, -1.36), 44, 38],
		[144.0, "buro", Vector3(0.2, 1.55, -1.3), Vector3(0.75, 1.62, -2.7), Vector3(0.45, 1.58, -1.7), Vector3(0.75, 1.62, -2.7), 40, 34],
		[149.6, "buro", Vector3(-0.42, 1.40, -0.62), Vector3(-0.80, 1.36, -4.6), Vector3(-0.46, 1.40, -1.0), Vector3(-0.84, 1.34, -4.6), 17, 12],
	]
	olaylar = [
		[0.0, func() -> void:
			Arayuz.ortu_ayarla(1.0)
			Ses.ortam({"nefes_dongu": -6.0})
			m.pencere_yak(0.25)
			m.gokyuzu(Color("e2b32a"), Color("7d6414"), Color("9c7f28"), Color("bba04c"), 0.75, Color("ffe08a"), 0.7)],
		[12.6, func() -> void:
			Arayuz.bildir("Esc: duraklat ya da geç")
			Ses.ortam({"ruzgar_dongu": -14.0, "nefes_dongu": -20.0})],
		[29.6, func() -> void: Ses.ortam({"ruzgar_dongu": -20.0})],
		[36.4, func() -> void: m.cocuk.eylem = "bak"],
		[42.4, func() -> void:
			Ses.efekt("kubbe", -5)
			for k in m.kalabalik:
				k.eylem = "bak"],
		[50.0, func() -> void:
			for k in m.kalabalik:
				k.eylem = "saril"
			m.aziz.visible = false],
		[104.0, func() -> void:
			m.masa.visible = false
			m.gece_yap()
			for k in m.esyali:
				k.visible = false
			Ses.efekt("siren", -8)
			Ses.ortam({"ruzgar_dongu": -22.0})],
		[111.0, func() -> void:
			Ses.efekt("surukle", -4)
			for k: Kisi in tutan + [kurban]:
				k.visible = true],
		[116.8, func() -> void: Ses.efekt("siren", -13)],
		[121.9, func() -> void:
			Ses.efekt("cizirti", -3)
			Arayuz.altyaziyi_boz("“Uyuyan yurttaş, mutlu yu█▒ ▒ t ░")],
		[124.2, func() -> void:
			Ses.ortam({"ruzgar_dongu": -24.0})
			for k: Kisi in tutan + [kurban]:
				k.visible = false],
		[133.2, func() -> void: Ses.ortam({"saat_dongu": -20.0, "ruzgar_dongu": -32.0})],
		[138.6, func() -> void: b.isimlik.visible = false], # yakın çekimde kâselerin önünü kesmesin
		[144.0, func() -> void: b.isimlik.visible = true],
		[149.6, func() -> void: deniz.eylem = "otur"],
		[152.4, func() -> void: Ses.efekt("kapi_vur", -3)],
		[163.0, func() -> void: Arayuz.baslik_kur("REMEMBER YOUR NAME", "Adını Hatırla")],
	]
	for i in YILLAR.size():
		olaylar.append([YILLAR[i], _yil.bind(i + 1)])
	for i in 7:
		olaylar.append([106.2 + i * 0.72, _kepenk.bind(1.0 - (i + 1) / 7.0)])

func _yil(n: int) -> void:
	m.kalabalik_goster(false)
	m.aziz.visible = false
	m.yil(n)
	Oyun.hava_kur("yagmur" if n == 6 else "kar") # bir yıl yağmur, bir yıl kar
	m.pencere_yak(0.95 - n * 0.09)
	Ses.efekt("tik" if n > 1 else "kagit", -4)

func _kepenk(oran: float) -> void:
	m.pencere_yak(oran)
	Ses.efekt("kepenk", -9, randf_range(0.85, 1.15))

func _buro_ekle() -> void:
	deniz = KarakterModeli.new()
	deniz.position = Vector3(-0.9, 0, -0.72)
	deniz.rotation_degrees.y = 180
	deniz.eylem = "otur"
	b.add_child(deniz)
	var ahsap := b.malz("3f2c20", {"desen": 2, "olcu": Vector2(1.4, 0.2), "kir": 0.4})
	b.kutu(Vector3(0.46, 0.05, 0.44), Vector3(-0.9, 0.43, -0.66), ahsap)
	for x: float in [-0.19, 0.19]:
		for z: float in [-0.18, 0.18]:
			b.kutu(Vector3(0.04, 0.42, 0.04), Vector3(-0.9 + x, 0.21, -0.66 + z), ahsap)
	var a := Ayna.new(Vector2(1.6, 1.5))
	a.make_cam()
	a.position = Vector3(Buro.PX, 1.6, -2.69)
	b.add_child(a)
	b.isik(Vector3(-1.1, 1.25, -1.35), "ffb46a", 0.3, 2.2)

func _gece_ekle() -> void:
	kurban = m.kisi("isci_caydanlik", Vector3(0.2, 0, -1.2), 60, "suruklen", "kurban")
	kurban.visible = false
	for s: float in [-1.0, 1.0]:
		var k := m.kisi("sapkali", Vector3(0.2, 0, -1.2 + s * 0.62), 100, "yuru", "sapkali%d" % s)
		k.visible = false
		tutan.append(k)
		var t := BoneAttachment3D.new()
		t.bone_name = "bas"
		k.iskelet.add_child(t)
		var kara := m.malz("141419", {"kir": 0.1})
		m.silindir(0.19, 0.02, Vector3(0, 0.13, 0.01), kara, t)
		m.silindir(0.115, 0.13, Vector3(0, 0.2, 0.01), kara, t, Vector3.ZERO, 0.10)
	# herkes karanlıktayken yanan tek pencere
	var p := Meydan.PENCERE
	m.kutu(Vector3(0.1, 1.5, 1.2), p + Vector3(-0.02, 0, 0), m.malz("2c2724"))
	m.kutu(Vector3(0.1, 1.3, 1.0), p + Vector3(-0.05, 0, 0), m.isikli("ffb45e", 1.6))
	for y: float in [-0.65, 0.0, 0.65]:
		m.kutu(Vector3(0.12, 0.05, 1.04), p + Vector3(-0.07, y, 0), m.malz("2c2724"))
	m.kutu(Vector3(0.12, 1.3, 0.05), p + Vector3(-0.07, 0, 0), m.malz("2c2724"))

func her_kare() -> void:
	# karanlık örtü
	var o := 1.0 - ara(12.4, 14.4)
	for y: float in YILLAR:
		o = maxf(o, 1.0 - clampf(absf(zaman - y) / 0.16, 0.0, 1.0))
	o = maxf(o, ara(102.9, 103.7) * (1.0 - ara(104.0, 104.6)))
	o = maxf(o, ara(123.2, 123.35) * (1.0 - ara(125.2, 126.8)))
	o = maxf(o, ara(132.4, 133.1) * (1.0 - ara(133.2, 134.0)))
	o = maxf(o, ara(162.0, 162.9))
	Arayuz.ortu_ayarla(o)
	if zaman > 163.0:
		Arayuz.baslik_ayarla(ara(163.2, 164.4) * (1.0 - ara(168.6, 169.8)), ara(165.2, 166.2))
	# kubbe
	if zaman < 63.0:
		var k := ara(41.5, 49.8)
		m.gok.set_shader_parameter("kapanis", k * 0.999 if k > 0.0 else 0.0)
		m.gok.set_shader_parameter("gunes", ara(48.6, 51.0) * 0.9)
		if zaman > 41.0:
			var s := Color("9c7f28").lerp(Color("5f6a78"), k)
			m.gokyuzu(Color("e2b32a"), Color("7d6414"), s, Color("bba04c").lerp(Color("c3c4c0"), k), 0.75, Color("ffe08a").lerp(Color("fff0d0"), k), lerpf(0.7, 1.7, k))
			m.gunes.rotation_degrees = Vector3(-60, 20, 0)
	elif zaman < 104.0:
		var k := clampf((zaman - 63.0) / 36.0, 0.0, 1.0)
		m.gok.set_shader_parameter("kapanis", 1.0)
		m.gok.set_shader_parameter("gunes", 0.7 * (1.0 - k))
		m.gok.set_shader_parameter("panel", Color("5a6270").lerp(Color("262630"), k))
		m.gokyuzu(Color.WHITE, Color.WHITE, Color("6b7480").lerp(Color("2e2c33"), k), Color("c3c4c0").lerp(Color("7d7f92"), k), lerpf(0.75, 0.6, k), Color("fff0d0").lerp(Color("b7a7a0"), k), lerpf(1.6, 0.45, k))
		m.gunes.rotation_degrees = Vector3(-52 + 12 * sin(zaman * 1.7), zaman * 14.0, 0)
	if zaman > 104.0 and zaman < 126.0:
		var i := 0
		for l in m.siren_isik:
			l.light_energy = 3.4 * maxf(0.0, sin(zaman * 4.2 + i * PI))
			i += 1
		son_islem.set_shader_parameter("kirmizi", 0.12 + 0.08 * sin(zaman * 4.2))
		var x := (zaman - 111.0) * 0.62
		kurban.position = Vector3(-0.6 + x, 0, -1.4 - x * 0.35)
		for t in 2:
			tutan[t].position = kurban.position + Vector3(0.25, 0, (t * 2 - 1) * 0.55)
	else:
		son_islem.set_shader_parameter("kirmizi", 0.0)
		for l in m.siren_isik:
			l.light_energy = 0.0
	son_islem.set_shader_parameter("bozulma", 1.0 if zaman > 121.9 and zaman < 123.4 else 0.0)
	deniz.bas_ek.x = -14.0 * ara(149.0, 151.0)
	deniz.bas_ek.y = 22.0 * ara(153.4, 155.0) * (1.0 - ara(157.0, 158.4))
