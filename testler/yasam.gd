extends Node
## Dairenin kendi hayatı ve sonradan eklenen eşyalar: sızıntı, sayaç, elektrik, araç, siren, fotoğraflar, buzdolabı.
var hata := 0
var s: Daire
var k: Kullanim
var y: DaireYasam

func ol(b: bool, ad: String) -> void:
	if not b:
		hata += 1
		print("HATA ", ad)

func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func kullan(id: String) -> void: (s.etkilesimler[id] as Etkilesim).kullan()

func _ready() -> void:
	Oyun.test_modu = true
	Engine.time_scale = 3.0
	Arayuz.otomatik = func(_d: String, a: Array) -> int: return a[0]
	Oyun.hava_kur("yagmur")
	s = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	await bek(0.8)
	k = s.kullanim
	y = s.yasam
	for id: String in Oyun.bolum["dugumler"]:
		k._dendi[id] = true
	if "dolap" in OS.get_cmdline_user_args(): # -- dolap: yalnız yemek içmek, öbürüyle aynı anda çalışabilir
		y.zaman = {}
		kullan("d_buzdolabi")
		await bek(2.0)
		await _ye_ic()
		_bitir("dolap")
		return
	# olaylar kendiliğinden gelir
	for a: String in ["komsu", "arac", "elektrik", "gok"]:
		y.zaman[a] = 0.2
	var ilk_su := y.su
	var ilk_nefes := y.nefes
	var enaz := 1.0
	var far := false
	for i in 200:
		await bek(0.06)
		enaz = minf(enaz, y.gerilim)
		far = far or y._far.visible
	for a: String in ["komsu", "arac", "elektrik", "gok", "damla", "esinti"]:
		ol(y.olan.get(a, 0) > 0, "olay " + a)
	ol(far and enaz < 0.3 and y.gerilim > 0.99, "far geçti, elektrik düştü ve döndü")
	ol(y.su > ilk_su, "kova doluyor")
	ol(y.nefes > ilk_nefes, "sayaç nefesleri yazıyor")
	ol(absf((s.oynar["lamba"] as Light3D).light_energy - 2.6) < 0.05, "lamba eski gücünde")
	# nefesini tutmak
	kullan("d_sayac")
	await bek(1.6)
	var n := y.nefes
	await bek(3.5)
	ol(y.nefes == n and y.tutuyor, "tutarken sayaç durur")
	await bek(6.0)
	ol(y.nefes >= n + 3 and not y.tutuyor, "bırakınca birikeni yazar")
	# kar: gök gürlemez, sızıntı seyrelip kesilir; sonra yağmurla yeniden başlar
	Oyun.hava_kur("kar")
	y._seyrek = 40.0
	y.zaman["damla"] = 0.1
	y.zaman["gok"] = 0.1
	var g: int = y.olan["gok"]
	await bek(2.0)
	var dm: int = y.olan["damla"]
	await bek(6.0)
	ol(y.olan["gok"] == g and y.olan["damla"] == dm, "karda gök ve sızıntı sustu")
	Oyun.hava_kur("yagmur")
	await bek(5.0)
	ol(y.olan["damla"] > dm, "yağmurda yeniden akıyor")
	kullan("d_kova")
	await bek(3.0)
	ol(y.su < 0.1, "kova boşaldı")
	# kapının yanındaki anahtar bütün lambaları keser ve geri verir
	kullan("x_dugme")
	await bek(1.0)
	for a: String in ["lamba", "ampul", "ayna_lamba", "ocak_isik"]:
		ol(s.oynar[a].light_energy < 0.01, "anahtar söndürdü: " + a)
	ol(s.etkilesimler["x_dugme"].eylem == "Yak", "anahtar yazısı")
	kullan("x_dugme")
	await bek(1.0)
	for a: String in ["lamba", "ampul", "ayna_lamba", "ocak_isik"]:
		ol(s.oynar[a].light_energy > 0.1, "anahtar yaktı: " + a)
	kullan("d_mum")
	await bek(1.0)
	ol(s.oynar["alev"].visible and s.oynar["mum_isik"].visible, "mum yandı")
	kullan("d_mum")
	await bek(0.4)
	ol(not s.oynar["alev"].visible, "mum söndü")
	# buzdolabı ve kavanoz
	ol(not s.etkilesimler["d_kavanoz"].acik(), "kapalıyken kavanoz alınmaz")
	for i in 3: # hızlı aç kapa aç
		kullan("d_buzdolabi")
	await bek(2.0)
	ol(s.oynar["buz_isik"].visible and s.oynar["buz_kapi"].rotation.y > 1.8 and s.etkilesimler["d_kavanoz"].acik(), "dolap açıldı")
	for e: Array in [["d_kavanoz", "kavanoz"], ["d_foto_kiyi", "foto_kiyi"], ["d_foto_omuz", "foto_omuz"]]:
		var o: Node3D = s.oynar[e[1]]
		var yer := o.global_transform
		kullan(e[0])
		await bek(2.5)
		ol(o.global_position.distance_to(s.oyuncu.kamera.global_position) < 0.4, "elde " + e[0])
		await bek(5.0)
		ol(o.global_transform.is_equal_approx(yer) and s.etkilesimler[e[0]].acik(), "yerine kondu " + e[0])
	kullan("d_buzdolabi")
	await bek(1.5)
	ol(not s.oynar["buz_isik"].visible and s.oynar["buz_kapi"].rotation.y < 0.02, "dolap kapandı")
	kullan("d_foto_iskele")
	await bek(3.0)
	ol(s.oyuncu.kamera.fov < 36.0, "fotoğrafa yaklaştı")
	await bek(5.0)
	ol(absf(s.oyuncu.kamera.fov - 68.0) < 0.5 and s.oyuncu._bak == null, "geri çekildi")
	# duvar saati üçe yedi kala siren çalar, bir kez
	k._dendi.erase("d_uc")
	y.saat = DaireYasam.SIREN - 1.0
	await bek(1.5)
	ol(y.olan.get("siren", 0) == 1, "siren çaldı")
	var dedi := false
	var son := Time.get_ticks_msec() + 9000
	while not dedi and Time.get_ticks_msec() < son:
		await get_tree().process_frame
		dedi = Arayuz.mesgul()
	if not dedi:
		print("İZ kilitli ", s.oyuncu.kilitli, " dendi ", k._dendi.has("d_uc"), " düğüm ", Oyun.bolum["dugumler"].has("d_uc"))
	ol(dedi, "Deniz sirene söylendi")
	while Arayuz.mesgul():
		await get_tree().process_frame
	ol(y.olan["siren"] == 1, "siren bir kez")
	_bitir("yaşam")

func _bitir(ad: String) -> void:
	Ses.muzik("", 0.01)
	s.queue_free()
	await bek(0.5)
	print("SONUÇ " + ad + ": ", "TAMAM" if hata == 0 else "BAŞARISIZ %d" % hata)
	get_tree().quit()

func _ye_ic() -> void:
	# yemek içmek
	var bosal := func() -> void:
		while k.sol.mesgul:
			await get_tree().process_frame
	for i in 5:
		kullan("d_bira")
		kullan("d_sarap") # şişe yoldayken ikincisi alınmaz
		await bosal.call()
		ol(k.sol.n == s.oynar["biralar"][i], "bira elde bekliyor")
		if i == 0: # yarım şişe yerine döner, sonra aynısı alınır
			k.sol.birak()
			await bosal.call()
			ol(k.sol.n == null and s.etkilesimler["d_bira"].acik() and k.icilen == 0, "yarım bira yerine kondu")
			kullan("d_bira")
			await bosal.call()
		while k.sol.n:
			k.sol.yudum()
			await bosal.call()
	ol(k._bira_yudum == 0, "yudum sayacı")
	var b: Array = s.oynar["biralar"]
	ol(k.icilen == 5 and not s.etkilesimler["d_bira"].acik(), "biralar bitti")
	ol(b.all(func(x: Node3D) -> bool: return x.global_position.y < 0.02 and not x.get_node("Sivi").visible), "boşlar yerde")
	ol(s.oyuncu.sarhos > 0.5, "baş dönüyor")
	ol(k._yudum.get("d_sarap", 0) == 0, "şarap dokunulmadı")
	for id: String in ["d_sarap", "d_raki", "d_gazoz"]:
		var n: Node3D = s.oynar[id.substr(2)]
		var yer := n.global_transform
		kullan(id)
		await bosal.call()
		k.sol.birak()
		await bosal.call()
		ol(n.global_transform.is_equal_approx(yer) and k._yudum[id] == 1 and s.etkilesimler[id].acik(), "yudum " + id)
	# sigara ile içki aynı anda ağızda olmaz
	k.sigara_yak()
	while k.sigara.durum != Sigara.AGIZDA:
		await get_tree().process_frame
	kullan("d_gazoz")
	var cakisma := 0
	var gordu := false
	for tur in 3:
		if tur == 1: # yudum sırasında F'ye basılırsa sırasını bekler
			k.sol.yudum()
			k.sigara.cek(true)
		elif tur == 2:
			k.sigara.cek(false)
			k.sol.yudum()
		while k.sol.mesgul:
			await get_tree().process_frame
			if k.sol._dik > 0.4:
				gordu = true
				if k.sigara._k < 0.8 or k.sigara.durum != Sigara.ELDE or k.sigara.cekiyor:
					cakisma += 1
		if tur == 1:
			await bek(0.9)
			ol(k.sigara.cekiyor and k.sol.n != null and k.sol._dik < 0.01, "sigara çekilirken şişe elde")
	ol(gordu and cakisma == 0, "ağızda tek şey (%d kare)" % cakisma)
	k.sigara.sondur()
	k.sol.birak()
	await bosal.call()
	for id: String in ["d_peynir", "d_sucuk", "d_zeytin"]:
		var ka: int = s.oynar[id.substr(2)].size()
		for i in ka:
			ol(s.etkilesimler[id].acik(), "yenir " + id)
			kullan(id)
			await bosal.call()
			await get_tree().process_frame
		ol(s.oynar[id.substr(2)].is_empty() and not s.etkilesimler[id].acik(), "bitti " + id)
