extends Node
## Dolu bölmenin yan olayı: kareler bulunur, uzatılır, üç son ayrı ayrı yaşanır, kayıttan geri gelir. Kullanım: -- ben|kalem|kimse
const YOLLAR := { ## düğüm -> seçilecek seçenek; yoksa ilk açık seçenek
	"ben": {"bl_haber": 0, "bl_ver3": 0, "bl_v3a": 0, "bl_ver4": 0, "bl_s1": 0},
	"kalem": {"bl_haber": 1, "bl_ver3": 1, "bl_v3b": 1, "bl_ver4": 0, "bl_s1": [0, 1], "bl_s_red": 1},
	"kimse": {"bl_haber": 2, "bl_ver3": 0, "bl_v3a": 2, "bl_ver4": 0, "bl_s1": 2}}
var hata := 0
var s: Daire
var k: DaireKoridor
var f: DoluBolme
var yolu: Dictionary
var gorulen := {}

func ol(x: bool, ad: String) -> void:
	if not x:
		hata += 1
		print("HATA ", ad)
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func sus() -> void:
	for i in 2:
		while Arayuz.mesgul() or k.mesgul or (f and is_instance_valid(f) and f._elde.visible):
			await get_tree().process_frame
		await bek(0.4)
func sec(id: String, a: Array) -> int:
	ol(not a.is_empty(), "seçeneksiz düğüm " + id)
	gorulen[id] = gorulen.get(id, 0) + 1
	if yolu.has(id):
		var v: Variant = yolu[id]
		if v is Array:
			v = v[mini(gorulen[id] - 1, v.size() - 1)]
		ol(v in a, "%s içinde %s kapalı: %s" % [id, v, a])
		return v if v in a else a[0]
	return a[0]
func ac() -> void:
	s = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	await bek(0.6)
	k = s._koridor
	f = k.banyo.bolme
	s._gecen = 0.0
	Arayuz.otomatik = sec
	await sus()
func cik() -> void:
	await KapiGec.cik(k)
	await bek(0.5)
	await sus()
	k.banyo.acildi = true
	if not k.banyo.acik:
		k.banyo.kapi()
		await bek(0.4)
		await sus()
func kul(id: String, t := 0.5) -> void:
	k.e[id].kullan()
	await bek(t)
	await sus()
func bakar(id: String, yer: Vector3) -> void:
	var o := s.oyuncu
	o.position = yer
	var h: Vector3 = k.e[id].global_position - (yer + Vector3(0, 1.62, 0))
	o.yonel(rad_to_deg(atan2(-h.x, -h.z)), rad_to_deg(atan2(h.y, Vector2(h.x, h.z).length())))
	await bek(0.4)
	ol(o.hedef == k.e[id], "bakınca bulunur: %s, bulunan %s" % [id, o.hedef.dugum if o.hedef else "yok"])
func eve() -> void:
	await KapiGec.gir(k)
	await bek(0.5)
	await sus()

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var ne := a[0] if a.size() > 0 else "ben"
	Oyun.test_modu = true
	Engine.time_scale = 3.0
	yolu = YOLLAR[ne].duplicate()
	DoluBolme.sinama_yolu = "user://test_daire_bolme_%s.json" % ne
	if FileAccess.file_exists(DoluBolme.sinama_yolu):
		DirAccess.remove_absolute(DoluBolme.sinama_yolu)
	await ac()
	ol(f.son() == "" and not f.gitti and not Oyun.kosul("bl_tanisti"), "baştan başlar")
	await cik()
	ol(not k.e["wb_kare2"].acik() and f._yer[2].visible, "istenmeden kare alınmaz")
	await kul("wb_dolu", 2.0)
	ol(not Oyun.kosul("bl_tanisti"), "ilk çalış sessiz")
	await bakar("wb_dolu", Vector3(-8.7, 0, 7.3))
	await kul("wb_dolu", 2.5)
	ol(Oyun.kosul("bl_tanisti") and Oyun.kosul("bl_gorev"), "tanıştı, iş verdi")
	ol(not s.oyuncu.kilitli and s.oyuncu._egil == null, "konuşma sonunda serbest")
	k.banyo._bolme()
	await bek(1.0)
	await bakar("wb_kare2", Vector3(-10.25, 0, 6.05))
	await bakar("wb_kare3", Vector3(-9.6, 0, 8.35))
	await bakar("wb_kare4", Vector3(-5.1, 0, 9.85))
	# sırası gelmeyen kare alınmaz
	s.oyuncu.position = Vector3(-5.1, 0, 9.85)
	await kul("wb_kare4", 1.5)
	ol(Oyun.kosul("bl_k4") and not f._yer[4].visible and not f._elde.visible, "dördüncü kare cepte")
	yolu["bl_hub"] = 3
	await _hub(3, "bl_sira")
	for i: int in [2, 3]:
		await kul("wb_kare%d" % i, 1.5)
		ol(Oyun.kosul("bl_k%d" % i), "kare %d cepte" % i)
	ol(not k.e["wb_kare2"].acik(), "alınan kare bir daha alınmaz")
	await kul("wb_kare2")
	await _hub(0, "bl_v2")
	await bek(3.0)
	ol(not f.el.visible and not f._veris.visible, "el çekildi")
	await _hub(1, "bl_v3")
	ol(Oyun.kosul("bl_yirtik") == (ne == "kalem"), "yırtık")
	await _hub(2, "bl_v4")
	ol(f.son() == ne, "son: " + f.son())
	ol(not f.gitti, "Deniz oradayken gitmez")
	await kul("wb_dolu", 2.5)
	await eve()
	await bek(8.0)
	await sus()
	ol(f.gitti, "evdeyken oldu")
	await bek(5.0)
	await sus()
	await _sonra(ne)
	# kayıttan geri gelir
	await eve()
	s.queue_free()
	await bek(0.5)
	ol(not Oyun.kosul("bl_tanisti"), "bayraklar sahneyle temizlendi")
	await ac()
	ol(f.gitti and f.son() == ne and Oyun.kosul("bl_tanisti"), "kayıt geri geldi")
	ol(k.banyo.acildi == (ne != "kalem"), "dış kapının kilidi")
	await _sonra(ne)
	DirAccess.remove_absolute(DoluBolme.sinama_yolu)
	print("SONUÇ bölme %s: %s, hata %d" % [ne, "TAMAM" if hata == 0 else "BAŞARISIZ", hata])
	get_tree().quit(mini(hata, 1))

## Merkezde önce verilen seçeneği, dönünce son seçeneği ("Sonra uğrarım") seçer.
func _hub(i: int, bekle: String) -> void:
	yolu["bl_hub"] = [i, 11]
	gorulen.erase("bl_hub")
	var gor := []
	var iz := func(x: String) -> void: gor.append(x)
	Arayuz.goruldu.connect(iz)
	await kul("wb_dolu", 2.5)
	Arayuz.goruldu.disconnect(iz)
	ol(Oyun.kosul(bekle) or bekle in gor, "merkezden %s, görülen %s" % [bekle, gor])

func _sonra(ne: String) -> void:
	await cik()
	var o := s.oyuncu
	if ne == "kalem":
		ol(f._slip.visible and f._not.visible and k.orulu.visible, "kâğıtlar asıldı")
		ol(absf(f._takunya.rotation_degrees.y + 90.0) < 0.1 and f._takunya.is_visible_in_tree(), "takunyalar döndü")
		await bakar("wb_slip", Vector3(-8.9, 0, 7.3))
		await kul("wb_slip", 1.5)
		ol(f._slip.visible, "kâğıt yerine döndü")
		for i in 5:
			await kul("wb_dolu", 2.0)
	else:
		ol(f._ev.visible and not k.banyo._o["izler"].visible, "bölme boş")
		await bakar("wb_dolu", Vector3(-8.5, 0, 7.0))
		await kul("wb_dolu", 1.2)
		ol(f.acik and k.e["wb_dolu"].eylem == "Kapat", "bölme açıldı")
		o.position = Vector3(-8.9, 0, 7.3)
		for i in 160:
			var h := Vector2(-10.0 - o.position.x, 7.28 - o.position.z)
			if h.length() < 0.12: break
			o.yonel(rad_to_deg(atan2(-h.x, -h.y)), 0)
			Input.action_press("ileri")
			await get_tree().physics_frame
		Input.action_release("ileri")
		ol(o.position.x < -9.85, "bölmeye girildi %.2f" % o.position.x)
		await bakar("wb_haber", Vector3(-10.0, 0, 7.4))
		await kul("wb_haber")
		await bakar("wb_sabun", Vector3(-10.0, 0, 7.3))
		await kul("wb_sabun")
		o.position = Vector3(-8.6, 0, 6.9)
		await kul("wb_dolu", 1.2)
		ol(not f.acik, "bölme kapandı")
	await bakar("wb_ip", Vector3(-6.4, 0, 6.6))
	await kul("wb_ip")
	await bakar("k_orulu", Vector3(0.5, 0, 4.3))
	ol(f._duvar["delik"].visible == (ne == "ben") and k.orulu.visible != (ne == "ben"), "örülü kapının hâli")
	for i in 5:
		await kul("k_orulu")
	ol(not o.kilitli and o._egil == null, "sonunda serbest")
