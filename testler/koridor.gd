extends Node
## Koridora çıkış ve dönüş: daire saklanıp aynen geri gelmeli, her etkileşim çalışmalı, yağmurla kar birlikte düşmemeli.
var hata := 0
var s: Daire
var k: DaireKoridor

func ol(b: bool, ad: String) -> void:
	if not b:
		hata += 1
		print("HATA ", ad)

func bek(t: float) -> void: await get_tree().create_timer(t).timeout

func sus() -> void:
	for i in 2:
		while Arayuz.mesgul() or k.mesgul:
			await get_tree().process_frame
		await bek(0.3)

func gor() -> Dictionary:
	var g := {}
	for n in s.get_children():
		if n is Node3D and n != k and n != s.kapi:
			g[n] = n.visible
	return g

func _ready() -> void:
	Oyun.test_modu = true
	Engine.time_scale = 3.0
	Arayuz.otomatik = func(_d: String, a: Array) -> int: return a[0]
	s = load("res://sahneler/daire_deneme.tscn").instantiate()
	add_child(s)
	await bek(1.0)
	k = s._koridor
	await sus()
	s._gecen = 0.0
	var once := gor()
	var guc: float = s.oynar["lamba"].light_energy
	# kapı kendi açılır, oyuncunun bakışına ve adımına karışmaz; tam önünde dursa da sıkışmaz
	while s.oyuncu.kilitli: # girişteki açılış bitsin
		await get_tree().process_frame
	s.oyuncu.position = Vector3(0.9, 0, 2.3)
	s.oyuncu.yonel(180)
	await bek(0.2)
	ol(s.oyuncu.hedef == s.etkilesimler["d_kapi"], "kapıya bakınca bulunur: %s, kilit %s, söz %s, bak %s, yaw %.2f" % [s.oyuncu.hedef.dugum if s.oyuncu.hedef else "yok", s.oyuncu.kilitli, Arayuz.mesgul(), s.oyuncu._bak, s.oyuncu._yaw])
	s.etkilesimler["d_kapi"].kullan()
	var kilit := false
	var sure := 0.0
	while k.ev.oynuyor and sure < 10.0:
		await get_tree().process_frame
		sure += get_process_delta_time()
		kilit = kilit or s.oyuncu.kilitli or s.oyuncu._bak != null
	ol(not kilit and absf(s.oyuncu._yaw - PI) < 0.01, "kapı açılırken denetim oyuncuda: %s %.3f" % [kilit, s.oyuncu._yaw])
	ol(absf(s.kapi.rotation_degrees.y + 86.0) < 0.6, "önünde dururken de açıldı %.1f sn, oyuncu %s" % [sure, s.oyuncu.position])
	await bek(0.2)
	ol(k.visible and not k.disarida and not s.yasam.sondu, "açık kapıdan koridor görünür, ışık yanık kaldı")
	s.oyuncu.position = Vector3(0.7, 0, 2.3)
	s.oyuncu.yonel(-108)
	await bek(0.2)
	ol(s.oyuncu.hedef == s.etkilesimler["d_kapi"] and s.oyuncu.hedef.eylem == "Kapat", "açık kanada bakınca kapatılır")
	await KapiGec._yuru(k, Vector3(0.8, 0, 2.6))
	await KapiGec._yuru(k, Vector3(0.9, 0, 4.1))
	ol(k.disarida and gor().values().any(func(v: bool) -> bool: return v), "kapı açıkken dışarıdan daire görünür")
	s.oyuncu.yonel(0)
	await bek(0.2)
	ol(s.oyuncu.hedef == k.e["k_ev"], "dışarıdan kapıya bakınca bulunur")
	# uzaklaşınca kapı açık kalsa da görünmeyen daire çizilmez, dönünce gelir
	s.oyuncu.position = Vector3(-6.5, 0, 4.3)
	await bek(0.3)
	ol(not s.oynar["lamba"].is_visible_in_tree(), "uzaktan daire çizilmez")
	s.oyuncu.position = Vector3(0.9, 0, 4.1)
	await bek(0.3)
	ol(s.etkilesimler["d_pencere"].is_visible_in_tree(), "yaklaşınca daire geri geldi")
	k.e["k_ev"].kullan()
	await KapiGec._bekle(k, func() -> bool: return not k.ev.oynuyor)
	await bek(0.2)
	s.oyuncu.yonel(180)
	await sus()
	ol(k.disarida and k.visible and not s.oyuncu.kilitli, "dışarı çıktı")
	ol(s.oyuncu.position.z > k.Z0 and absf(s.oyuncu.kamera.global_rotation_degrees.x) < 25.0, "koridorda, karşıya bakıyor %.0f" % s.oyuncu.kamera.global_rotation_degrees.x)
	ol(not s.yasam.sondu, "çıkarken ışığa dokunulmadı")
	ol(absf(s.kapi.rotation_degrees.y) < 1.0, "kapı kapandı")
	for id: String in ["d_kapi", "x_lamba", "d_pencere"]:
		ol(not s.etkilesimler[id].acik(), "dışarıdayken kapalı: " + id)
	# Ece dışarıdayken kapıyı çalmaz
	s._gecen = 100.0
	await bek(3.0)
	ol(s._calma < 0.0, "dışarıdayken kimse çalmadı")
	s._gecen = 0.0
	s._bakilan = 0
	# cepteki defter ve sigara koridorda da çalışır, kovada söner
	s.kullanim.pano.cepte = {"sigara": true, "defter": true}
	s.kullanim.defteri_ac()
	await bek(0.8)
	ol(s.kullanim.cep.acik, "defter koridorda açıldı")
	s.kullanim.cep.kapat()
	await s.kullanim.sigara_yak()
	await bek(1.0)
	await sus()
	ol(s.kullanim.sigara.iciliyor() and k.e["k_kova"].eylem == "Sigarayı söndür", "koridorda sigara")
	k.e["k_kova"].kullan()
	await bek(0.5)
	ol(not s.kullanim.sigara.iciliyor(), "kovada söndü")
	# asansör
	ol(k.e["k_cagir"].acik() and not k.e["k_kafes"].acik(), "asansör önce çağrılır")
	k.e["k_cagir"].kullan()
	await bek(9.0)
	await sus()
	ol(k.e["k_asansor"].acik() and absf(k._kabin.position.y) < 0.01, "asansör geldi")
	# kafes kendiliğinden açılır, içeri yürünür, kapatılır, düğmeye basılır, dışarı çıkılır
	ol(k._kafes_acik, "kafes gelince açıldı")
	s.oyuncu.position = Vector3(k.ASN, 0, 4.0)
	s.oyuncu.yonel(0, 0)
	Input.action_press("ileri")
	await bek(1.2)
	Input.action_release("ileri")
	ol(s.oyuncu.position.z < 2.6 and s.oyuncu.position.z > 1.3 and absf(s.oyuncu.position.y) < 0.05, "asansöre girildi %s" % s.oyuncu.position)
	k._kat_sec("Z")
	await bek(0.2)
	await sus()
	k.e["k_kafes"].kullan()
	await sus()
	for x: Array in [[KEY_3, 1], [KEY_Z, 1], [KEY_I, 1], ["fare", 3]]: # tuşla ve fareyle
		k.e["k_asansor"].kullan()
		await bek(1.2)
		ol(k.dugmede and s.oyuncu.kilitli, "düğmelere eğildi")
		var g: InputEvent
		if x[0] is String:
			g = InputEventMouseButton.new()
			g.button_index = MOUSE_BUTTON_LEFT
			g.position = s.oyuncu.kamera.unproject_position(k._asn_dugme[x[1]].global_position)
			ol(k._fare_dugme(g.position) == x[1], "fare düğmeyi buldu")
		else:
			g = InputEventKey.new()
			g.keycode = x[0]
		g.pressed = true
		k._input(g)
		ol(k.mesgul, "düğmeye basıldı %s" % x[0])
		await bek(0.3)
		await sus()
		ol(not k.dugmede and not s.oyuncu.kilitli, "panodan çekildi")
	k.e["k_asansor"].kullan()
	await bek(1.0)
	k._dugmelerden_cekil()
	await sus()
	ol(absf(k._kabin.position.y) < 0.001 and not s.oyuncu.kilitli, "asansör yerinde durdu")
	k.e["k_kafes"].kullan()
	await sus()
	s.oyuncu.yonel(180, 0)
	Input.action_press("ileri")
	await bek(1.2)
	Input.action_release("ileri")
	ol(s.oyuncu.position.z > 3.6, "asansörden çıkıldı")
	# pano: bütün kâğıtlar, sonra çekil
	k.oku(0)
	for i in k.kagitlar.size():
		ol(k.okunan == i, "kâğıt %d" % i)
		var o := InputEventAction.new()
		o.action = "sag"
		o.pressed = true
		k._input(o)
		await bek(0.2)
	ol(k.okunan == 0, "kâğıtlar başa döndü")
	k.birak()
	await bek(1.5)
	await sus()
	ol(k.okunan < 0 and not s.oyuncu.kilitli, "panodan çekildi")
	# geri kalan her şey iki kez
	for id: String in k.e:
		if id in ["k_ev", "k_cagir", "k_asansor", "k1_cagir", "k1_kafes"] or id.begins_with("b1_") or id.begins_with("k2_") or id in ["k_asn_duyuru", "k_asn_gazete"] or id.begins_with("k_kagit"):
			continue
		var n: Etkilesim = k.e[id]
		ol(n.etiket != "" and n.eylem != "", "adı var: " + id)
		ol(Oyun.bolum["dugumler"].has(id) or n.yap.is_valid(), "metni var: " + id)
		for i in 2:
			n.kullan()
			await bek(0.4)
			await sus()
		ol(not s.oyuncu.kilitli, "kilit kalmadı: " + id)
	# delikten yağan: yağmur ve kar aynı anda olmaz
	var son := {"kar": -99.0, "yagmur": -99.0}
	var t := 0.0
	for tur in 1500:
		if tur % 50 == 0:
			await get_tree().process_frame
		Oyun._hava_isle(0.5)
		t += 0.5
		for n in get_tree().get_nodes_in_group("hava"):
			if n is GPUParticles3D and n.emitting:
				var y: String = n.get_meta("yagis")
				if t < son["kar" if y == "yagmur" else "yagmur"]:
					hata += 1
					print("HATA birlikte yağdı")
				son[y] = maxf(son[y], t + n.lifetime)
	ol(son["kar"] > 0.0 and son["yagmur"] > 0.0, "ikisi de sırayla yağdı")
	# dönüş
	await KapiGec.gir(k)
	await bek(1.0)
	await sus()
	ol(not k.disarida and not k.visible and not s.oyuncu.kilitli and s.oyuncu.position.z < 3.0, "eve döndü")
	ol(not s.yasam.sondu, "dönünce ışık bıraktığı gibi")
	await bek(1.0)
	ol(absf(s.oynar["lamba"].light_energy - guc) < 0.1, "lamba eski gücünde")
	for n: Node3D in once:
		if is_instance_valid(n):
			ol(n.visible == once[n] or n is GPUParticles3D or n is Light3D, "görünürlük geri geldi: " + str(n.name))
	# ışığı kendi söndürüp çıkarsa dönünce de karanlık kalır
	s.etkilesimler["x_dugme"].kullan()
	await bek(0.5)
	await KapiGec.cik(k)
	await bek(0.5)
	await sus()
	await KapiGec.gir(k)
	await bek(0.5)
	await sus()
	ol(s.yasam.sondu, "kendi söndürdüğü ışık sönük kaldı")
	# Ece karanlıkta gelirse önce ışık yanar; içerideyken çıkınca ışık açık kalır
	s._ece_gir()
	for i in 6000:
		await get_tree().process_frame
		if s.ece and s.ece.eylem != "yuru" and not Arayuz.mesgul() and not s.oyuncu.kilitli:
			break
	ol(not s.yasam.sondu, "Ece aydınlığa girdi")
	ol(absf(s.kapi.rotation_degrees.y) < 0.6 and not k.visible, "Ece girince kapı kapandı")
	print("SONUÇ koridor: %s, hata %d" % ["TAMAM" if hata == 0 else "BAŞARISIZ", hata])
	get_tree().quit(mini(hata, 1))
