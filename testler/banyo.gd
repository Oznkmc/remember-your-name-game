extends Node
## Ortak banyo: çalınca kilit döner, kapı açılıp kapanır, üç bölümde yürünür, her şey açılıp kapanır, eve dönünce sular susar.
var hata := 0
var s: Daire
var k: DaireKoridor
var b: OrtakBanyo

func ol(x: bool, ad: String) -> void:
	if not x:
		hata += 1
		print("HATA ", ad)

func bek(t: float) -> void: await get_tree().create_timer(t).timeout

func sus() -> void:
	for i in 2:
		while Arayuz.mesgul() or k.mesgul:
			await get_tree().process_frame
		await bek(0.3)

## Verilen noktaya bakıp düz yürür.
func yuru(x: float, z: float, ad: String, varmali := true) -> void:
	var o := s.oyuncu
	for i in 500:
		var f := Vector2(x - o.position.x, z - o.position.z)
		if f.length() < 0.15:
			break
		o.yonel(rad_to_deg(atan2(-f.x, -f.y)), 0)
		Input.action_press("ileri")
		await get_tree().physics_frame
	Input.action_release("ileri")
	var v := Vector2(x - o.position.x, z - o.position.z).length() < 0.25
	ol(v == varmali, "%s (%.2f, %.2f)" % [ad, o.position.x, o.position.z])
	ol(absf(o.position.y) < 0.12, "yerde: " + ad)

func kul(id: String, t := 0.6) -> void:
	k.e[id].kullan()
	await bek(t)
	await sus()

func bakar(id: String, yer: Vector3) -> void: # göz bir şeye takılmadan etkileşimi buluyor mu
	var o := s.oyuncu
	o.position = yer
	var h: Vector3 = k.e[id].global_position - (yer + Vector3(0, 1.62, 0))
	o.yonel(rad_to_deg(atan2(-h.x, -h.z)), rad_to_deg(atan2(h.y, Vector2(h.x, h.z).length())))
	await bek(0.5)
	ol(o.hedef == k.e[id], "bakınca bulunur: %s, bulunan %s" % [id, o.hedef.dugum if o.hedef else "yok"])

func _ready() -> void:
	Oyun.test_modu = true
	Engine.time_scale = 3.0
	Arayuz.otomatik = func(_d: String, a: Array) -> int: return a[0]
	s = load("res://sahneler/daire_deneme.tscn").instantiate()
	add_child(s)
	await bek(1.0)
	k = s._koridor
	b = k.banyo
	s._gecen = 0.0
	await sus()
	await KapiGec.cik(k)
	await bek(0.5)
	await sus()
	ol(not b.visible, "kapı kapalıyken banyo çizilmez")
	await bakar("k_wc", Vector3(-6.0, 0, 4.3))
	await yuru(-6.0, 6.5, "kapalı kapıdan geçilmez", false)
	s.oyuncu.position = Vector3(-6.0, 0, 4.5)
	await kul("k_wc", 4.0)
	await bek(5.0)
	await sus()
	ol(b.acildi and k.e["k_wc"].eylem == "Aç" and not b.acik, "çalınca kilit döndü")
	await kul("k_wc")
	ol(b.acik and b.visible and k.e["k_wc"].eylem == "Kapat", "kapı açıldı")
	await yuru(-6.0, 4.5, "kapının önü")
	await yuru(-6.1, 7.4, "girişe girildi")
	ol(b.icinde() and s.oyuncu.zemin_sesi == "tas", "içeride, yer taş")
	await yuru(-6.0, 10.2, "duşlara geçildi")
	await yuru(-6.6, 11.0, "kabinin önü")
	await yuru(-6.45, 11.9, "çalışan duşa girildi")
	await yuru(-6.45, 11.0, "duştan çıkıldı")
	await yuru(-6.0, 9.9, "duş bölümünün ortası")
	await yuru(-6.0, 7.6, "girişe dönüldü")
	await yuru(-7.4, 6.9, "WC geçidi")
	await yuru(-8.9, 6.9, "WC bölümü")
	await yuru(-10.0, 7.27, "dolu bölmeye girilmez", false)
	await yuru(-9.0, 6.16, "birinci bölmenin önü")
	await bakar("wb_bolme", Vector3(-8.7, 0, 6.16))
	await kul("wb_bolme", 1.2)
	await yuru(-10.1, 6.16, "birinci bölmeye girildi")
	await bakar("wb_sifon", Vector3(-10.1, 0, 6.16))
	await bakar("wb_klozet", Vector3(-10.1, 0, 6.16))
	var su: Node3D = b._o["klozet_su0"]
	var y := su.position.y
	b._sifon()
	await bek(1.2)
	ol(absf(su.position.y - y) > 0.005, "sifon suyu oynattı")
	await bek(12.0)
	await sus()
	ol(absf(su.position.y - y) < 0.002 and not b._hal["sifon"], "su eski yerinde")
	for q: Array in [["wb_musluk_olu", Vector3(-5.0, 0, 6.98)], ["wb_musluk", Vector3(-5.0, 0, 7.68)], ["wb_musluk2", Vector3(-5.0, 0, 8.38)], ["wb_ayna", Vector3(-5.0, 0, 7.68)], ["wb_isik", Vector3(-6.75, 0, 6.3)], ["wb_dolu", Vector3(-8.8, 0, 7.27)], ["wb_iskemle", Vector3(-9.4, 0, 8.43)], ["wb_dus", Vector3(-6.5, 0, 11.6)], ["wb_perde", Vector3(-6.7, 0, 10.6)], ["wb_kazan", Vector3(-5.0, 0, 9.8)]]:
		await bakar(q[0], q[1])
	s.oyuncu.position = Vector3(-6.0, 0, 7.6)
	await kul("wb_musluk", 2.0)
	ol(b._o["su1"].visible and b._ses.size() == 1, "musluk aktı")
	await kul("wb_musluk2")
	await kul("wb_dus", 5.0)
	ol(b._o["dus"].visible and b._o["dus_buhar"].emitting, "duş aktı, buhar çıktı")
	await kul("wb_dus")
	ol(not b._o["dus"].visible, "duş kapandı")
	await kul("wb_dus", 4.0)
	await kul("wb_isik")
	ol(not b.isik_acik and not b._isiklar[0].visible, "ışık söndü")
	await kul("wb_isik")
	ol(b.isik_acik and b._isiklar[0].visible, "ışık yandı")
	await kul("wb_perde", 1.0)
	ol(absf(b._o["perde"].scale.x - 1.0) < 0.01, "perde çekildi")
	await kul("wb_perde", 1.0)
	for id: String in ["wb_dolu", "wb_dolu", "wb_iskemle", "wb_klozet", "wb_ayna", "wb_kazan", "wb_musluk_olu"]:
		await kul(id, 2.0)
	# sigara klozette söner
	s.kullanim.pano.cepte = {"sigara": true, "defter": true}
	await s.kullanim.sigara_yak()
	await bek(1.0)
	await sus()
	ol(k.e["wb_klozet"].eylem == "Sigarayı at", "klozete sigara atılır")
	await kul("wb_klozet")
	ol(not s.kullanim.sigara.iciliyor(), "sigara söndü")
	# kapıyı arkasından kapatır, kanadın önünde dursa da sıkışmaz
	s.oyuncu.position = Vector3(-5.9, 0, 6.2)
	await kul("k_wc", 2.0)
	ol(not b.acik and b.visible and s.oyuncu.position.z > 5.9 and not s.oyuncu.kilitli, "içeriden kapandı")
	await kul("k_wc", 2.0)
	await yuru(-6.1, 6.9, "kapıya doğru")
	await yuru(-6.1, 4.5, "koridora çıkıldı")
	s.oyuncu.position = Vector3(0.9, 0, 4.2)
	await KapiGec.gir(k)
	await bek(1.0)
	await sus()
	ol(b._ses.is_empty() and not b._o["dus"].visible and not b._o["su1"].visible, "eve dönünce sular sustu")
	ol(absf(b.kanat.rotation_degrees.y) < 0.1 and not b.acik, "banyo kapısı kapandı")
	await KapiGec.cik(k)
	await bek(0.5)
	await sus()
	ol(k._su == null and k.e["k_wc"].eylem == "Aç", "ikinci çıkışta kapı açılabilir")
	for id: String in k.e:
		if id.begins_with("wb_"):
			ol(k.e[id].yap.is_valid() and k.e[id].etiket != "", "adı var: " + id)
	print("SONUÇ banyo: %s, hata %d" % ["TAMAM" if hata == 0 else "BAŞARISIZ", hata])
	get_tree().quit(mini(hata, 1))
