extends Node
## Eşyaları kullanırken kare alır: -- <klasör> <sahne> ...
var s: Daire
var kls := ""
var no := 0
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func kare(ad: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(kls.path_join("k_%02d_%s.jpg" % [no, ad]), 0.92)
	no += 1
func yer(p: Vector3, y: float, e := 0.0) -> void:
	s.oyuncu.position = p; s.oyuncu.yonel(y, e); await bek(0.4)
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	kls = a[0]
	Oyun.test_modu = true
	if FileAccess.file_exists("user://test_daire_pano.json"): DirAccess.remove_absolute("user://test_daire_pano.json")
	if FileAccess.file_exists("user://test_daire_sofra.json"): DirAccess.remove_absolute("user://test_daire_sofra.json")
	if FileAccess.file_exists("user://test_daire_komsu.json"): DirAccess.remove_absolute("user://test_daire_komsu.json")
	if FileAccess.file_exists("user://test_daire_evrak.json"): DirAccess.remove_absolute("user://test_daire_evrak.json")
	Oyun.hava_kur("kar")
	s = load("res://sahneler/daire_deneme.tscn").instantiate(); s.anlati = false; add_child(s)
	Arayuz.ortu_ayarla(0)
	await bek(1.0)
	s.oyuncu.set_process_unhandled_input(false)
	var k := s.kullanim
	for id: String in Oyun.bolum["dugumler"]: k._dendi[id] = true
	for x: String in a.slice(1):
		no = {"sigara": 0, "daktilo": 10, "pano": 20, "gramofon": 30, "otur": 40, "esya": 50, "toz": 70, "hiz": 90, "yeni": 100, "an": 130, "dolap": 150, "foto": 160, "defter": 170, "iki": 180, "lavabo": 200, "beden": 240, "yandan": 270, "kiyafet": 290, "tart": 300, "ayna": 310, "ayhiz": 330, "aytart": 340, "koridor": 350, "korpano": 370, "kordon": 390, "korhiz": 400, "cep": 410, "uzan": 420, "karsi": 430, "mektup": 450, "sofra": 470, "sofhiz": 490, "kapi": 510, "korid": 530, "banyo": 560, "banhiz": 590, "bolme": 610, "bolson": 640, "icses": 680}[x]
		match x:
			"sigara":
				await yer(Vector3(-0.6, 0, 1.2), -20, -4)
				k.sigara_yak(); await bek(0.75); await kare("getir"); await bek(1.65); await kare("kibrit"); await bek(1.1); await kare("yan")
				while k.sigara.durum != Sigara.AGIZDA: await get_tree().process_frame
				await bek(1.2); await kare("agizda")
				k.sigara.cek(true); await bek(1.6); await kare("cekis"); k.sigara.cek(false); await bek(0.35); await kare("indir"); await bek(0.55); await kare("ufle1"); await bek(0.5); await kare("ufle2"); await bek(0.8); await kare("ufle3"); await bek(1.6); await kare("elde"); s.oyuncu.yonel(-20, -30); await bek(1.6); await kare("tel")
			"daktilo":
				k.evrak_basla("dilekce"); await bek(1.6); await kare("bos")
				for h in "Kalorifer gece üçte sönüyor.\nSaat yediye kadar üşüyorum.\nGereğini arz ederim.":
					if h == "\n": s.oynar["daktilo"].satir_basi(); await bek(0.35)
					else: s.oynar["daktilo"].harf(h); await bek(0.045)
				await kare("yazi"); s.oynar["daktilo"].sil(); s.oynar["daktilo"].harf("k"); await bek(0.03); await kare("vurus")
				await bek(1.5); await kare("dinlen"); s.oynar["daktilo"].cikar(); await bek(0.6); await kare("cikar"); await bek(1.0); await bek(1.0); await kare("kalk"); k.kalk(); k.evrak["kalan"] = 0.1; await bek(1.5); await yer(Vector3(0.85, 0, 1.7), 185, -42); await kare("zarf")
			"pano":
				await yer(Vector3(1.9, 0, -0.3), -90, 8); await kare("uzak")
				k._panoya_gec(); await bek(1.6)
				var p: Pano = s.oynar["pano"]
				var bos := 0
				p.yaz(bos); p.bul(bos)["metin"] = "Kim yalan söylüyor?"; await bek(1.2); p.bitir()
				var n1 := p.ekle({"renk": "sari", "metin": "Ayakkabısı hep ıslak. Nereden dönüyor?", "x": -0.42, "y": 0.2}); 
				var n2 := p.ekle({"renk": "mavi", "metin": "14 Kül", "x": 0.40, "y": 0.22})
				var n3 := p.ekle({"renk": "kirmizi", "metin": "Kâğıt mühürlü. Mührü basan kim? Hangi daire, hangi memur, hangi gün?", "x": -0.40, "y": -0.2})
				p.bagla(bos, n1); p.bagla(bos, n2); p.bagla(n1, n3); await bek(1.5); await kare("dolu")
				p.yaz(n1); await bek(1.3); await kare("yaz"); p._t = 0.02; await bek(0.05); await kare("kalem"); p.bitir(); p.kapat(); await bek(1.4); await kare("oda")
			"gramofon":
				await yer(Vector3(2.05, 0, 1.25), -66, -14); await kare("durur")
				s.etkilesimler["d_gramofon"].kullan(); await bek(0.35); await kare("el"); await bek(4.6); await kare("calar"); print("çalıyor ", k.plak.playing)
				k._dendi["d_gramofon"] = true; Arayuz.otomatik = Callable(); s.etkilesimler["d_gramofon"].kullan(); await bek(1.0); await kare("soru_calar"); Arayuz._secildi.emit(0); await bek(3.5); s.etkilesimler["d_gramofon"].kullan(); await bek(1.0); await kare("soru_durur"); Arayuz._secildi.emit(1); await bek(5.0); print("baştan ", k._plak_ani); await kare("bastan")
			"otur":
				for y: String in ["koltuk", "sandalye", "kenar", "yatak"]:
					k.otur(y); await bek(1.5); await kare(y)
				k.kalk(); await bek(1.0)
			"esya":
				var l := {"x_lamba": [Vector3(1.5, 0, -0.2), 5, -30], "d_dolap": [Vector3(1.4, 0, -0.25), -90, -35], "x_masa1": [Vector3(0.0, 0, -2.45), 165, -48], "x_firin": [Vector3(-1.7, 0, 1.1), 172, -35], "x_tencere": [Vector3(-1.75, 0, 1.9), 180, -50],
					"d_ocak": [Vector3(-1.75, 0, 1.7), 180, -40], "x_musluk": [Vector3(-2.6, 0, 1.8), 180, -40], "d_perde": [Vector3(0.6, 0, 0.0), 0, 5], "d_telefon": [Vector3(-0.1, 0, -0.5), 0, -40], "d_corba": [Vector3(0.0, 0, -0.4), 0, -40], "d_ayna": [Vector3(1.95, 0, 2.1), 180, -5], "d_bavul": [Vector3(-2.4, 0, 0.7), 90, -40], "d_kitaplik": [Vector3(2.1, 0, -1.9), -90, -20], "x_ampul": [Vector3(-0.9, 0, 1.7), 0, 25], "d_balik": [Vector3(2.2, 0, -0.2), -90, -28]}
				for id: String in l:
					await yer(l[id][0], l[id][1], l[id][2]); s.etkilesimler[id].kullan(); await bek(0.36 if id in ["d_balik", "d_bavul"] else 1.15); await kare(id)
					if id == "d_telefon": k._telefon(false, s.etkilesimler[id])
					if id == "d_kitaplik":
						while Arayuz.mesgul(): Arayuz._ilerledi.emit(); await bek(0.2)
					if id in ["x_lamba", "d_perde"]: s.etkilesimler[id].kullan()
					await bek(0.8)
			"hiz":
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
				var olc := func(ad: String) -> void:
					var b := Time.get_ticks_usec()
					var en := 0
					for i in 60:
						var c := Time.get_ticks_usec(); await get_tree().process_frame; en = maxi(en, Time.get_ticks_usec() - c)
					print("%s: ortalama %.1f ms, en uzun %.1f ms" % [ad, (Time.get_ticks_usec() - b) / 60000.0, en / 1000.0])
				var e := GercekEce.new(); e.position = Daire.ECE_YERI; e.bakis = s.oyuncu.kamera; s.add_child(e)
				await yer(Vector3(0.75, 0, 2.2), 8, -4)
				await bek(2.0); await k.sigara_yak(); await bek(0.8); await olc.call("sigara, duman, Ece")
				k.sigara.cek(true); await bek(2.5); k.sigara.cek(false); await bek(1.6); await olc.call("üfleme, Ece")
				for i in 4: k.toz.kaldir(i)
				await bek(1.0); await olc.call("üfleme ve bütün tozlar")
				s.yasam.arac(); s.yasam.esinti(); s.etkilesimler["d_mum"].kullan(); s.etkilesimler["d_buzdolabi"].kullan()
				while s.yasam._arac_x < -5.0: await get_tree().process_frame
				k.sigara.cek(true); await bek(0.4); k.sigara.cek(false); await olc.call("far, rüzgâr, mum, dolap, sigara, Ece")
				s.oyuncu.yonel(75, -10); await olc.call("aynısı, mutfağa bakarken")
				k.evrak_basla("not"); await bek(1.8); await olc.call("daktilo başı")
				s.oynar["daktilo"].kapat(); k._panoya_gec(); await bek(1.5); s.oynar["pano"].yeni(); await bek(1.5); await olc.call("pano başı")
			"yeni":
				k.d.yasam.zaman = {}
				var l := {"sayac": [Vector3(0.15, 0, 2.1), 176, -9], "lavabo": [Vector3(-2.7, 0, 2.05), 180, -46], "komodin": [Vector3(-2.5, 0, -0.25), 90, -48], "gazete": [Vector3(1.6, 0, 0.75), 60, -52], "sepet": [Vector3(1.75, 0, -0.2), 0, -48], "sapka": [Vector3(2.25, 0, 0.3), -90, -32], "ayakkabi": [Vector3(-0.6, 0, 1.85), 178, -62], "tavan": [Vector3(-2.0, 0, 1.4), 40, 42], "kose": [Vector3(-2.3, 0, -1.0), 45, 34], "yer": [Vector3(-1.0, 0, -0.5), 20, -42]}
				for id: String in l:
					await yer(l[id][0], l[id][1], l[id][2]); await kare(id)
				await yer(Vector3(-1.9, 0, 1.75), 86, -22); s.etkilesimler["d_buzdolabi"].kullan(); await bek(2.2); await kare("buz")
				await yer(Vector3(-2.35, 0, 1.6), 90, -40); await kare("buz_ic")
				s.etkilesimler["d_kavanoz"].kullan(); await bek(2.4); await kare("kavanoz"); await bek(3.5)
				await yer(Vector3(0.9, 0, -2.05), 180, -40); await kare("masa"); s.etkilesimler["d_foto_kiyi"].kullan(); await bek(2.4); await kare("foto1"); await bek(3.5)
				s.etkilesimler["d_foto_omuz"].kullan(); await bek(2.4); await kare("foto2"); await bek(3.5)
				await yer(Vector3(-2.2, 0, 0.1), 90, 0); s.etkilesimler["d_foto_iskele"].kullan(); await bek(2.2); await kare("foto3"); await bek(3.0)
				await yer(Vector3(-2.2, 0, 0.35), 78, -25); s.etkilesimler["d_mum"].kullan(); await bek(1.6); await kare("mum")
			"iki":
				k.d.yasam.zaman = {}
				for q: String in Oyun.bolum["dugumler"]: k._dendi[q] = true
				await yer(Vector3(-1.9, 0, 1.6), 88, -20)
				s.etkilesimler["d_buzdolabi"].kullan(); k.sigara_yak()
				while k.sigara.durum != Sigara.AGIZDA: await get_tree().process_frame
				await bek(1.0); s.etkilesimler["d_bira"].kullan(); await bek(0.5); await kare("uzanir"); await bek(0.9); await kare("bakar")
				while k.sol._dik < 0.98: await get_tree().process_frame
				await bek(0.4); await kare("yudum")
				while k.sol.mesgul: await get_tree().process_frame
				await yer(Vector3(-0.6, 0, 1.2), -20, -4); await kare("iki_elde"); await bek(6.0); await kare("dudakta_sise_elde")
				k.sigara.cek(true); await bek(1.5); await kare("ceker"); k.sigara.cek(false); await bek(3.0)
				k.sol.yudum(); await bek(2.4); await kare("yine_yudum")
				while k.sol.mesgul: await get_tree().process_frame
				await yer(Vector3(-1.9, 0, 1.6), 88, -20); s.etkilesimler["d_peynir"].kullan(); await bek(2.4); await kare("lokma")
				while k.sol.mesgul: await get_tree().process_frame
				s.etkilesimler["d_sarap"].kullan(); await bek(1.7); await kare("sarap"); 
				while k.sol.mesgul: await get_tree().process_frame
				await yer(Vector3(-0.6, 0, 1.2), -20, -4); await kare("sarap_elde")
			"beden":
				k.d.yasam.zaman = {}
				for q: String in Oyun.bolum["dugumler"]: k._dendi[q] = true
				await yer(Vector3(0.6, 0, 1.6), 20, -35); await kare("asagi35")
				await yer(Vector3(0.6, 0, 1.6), 20, -72); await kare("ayak")
				k.sigara_yak()
				while k.sigara.durum != Sigara.AGIZDA: await get_tree().process_frame
				k.sigara.bekle = true; await yer(Vector3(-0.6, 0, 1.2), -20, -8); await bek(0.8); await kare("sigara"); s.oyuncu.yonel(-20, -50); await bek(0.4); await kare("sigara_asagi"); k.sigara.bekle = false
				await yer(Vector3(-1.9, 0, 1.6), 88, -20); s.etkilesimler["d_buzdolabi"].kullan(); await bek(1.2); s.etkilesimler["d_bira"].kullan(); await bek(1.6); await kare("bira")
				while k.sol._dik < 0.98: await get_tree().process_frame
				await bek(0.3); await kare("yudum")
				while k.sol.mesgul: await get_tree().process_frame
				await yer(Vector3(-0.6, 0, 1.2), -20, -30); await kare("iki_el"); k.sol.birak(); await bek(1.5)
				k.otur("koltuk"); await bek(2.0); s.oyuncu.yonel(8, -45); await bek(0.5); await kare("koltuk"); k.kalk(); await bek(1.5)
				k.otur("yatak"); await bek(2.0); await kare("yatak"); k.kalk(); await bek(1.5)
				k._daktiloya_otur(); await bek(2.0); await kare("daktilo"); k.kalk(); s.oynar["daktilo"].kapat(); await bek(1.5); k.kalk(); await bek(1.2)
				k._panoya_gec(); await bek(1.6); s.oynar["pano"].yaz(0); await bek(1.6); await kare("pano"); s.oynar["pano"].bitir(); s.oynar["pano"].kapat(); await bek(1.4)
			"kiyafet": # menüdeki her tarz, dışarıdan ve sigarayla gözden
				k.d.yasam.zaman = {}
				for q: String in Oyun.bolum["dugumler"]: k._dendi[q] = true
				var kam := Camera3D.new(); s.add_child(kam); kam.fov = 55
				var li := OmniLight3D.new(); s.add_child(li); li.light_energy = 1.2; li.omni_range = 6.0; li.position = Vector3(-0.3, 1.8, -0.6)
				k.sigara_yak()
				while k.sigara.durum != Sigara.AGIZDA: await get_tree().process_frame
				k.sigara.bekle = true
				s.oyuncu.position = Vector3(-0.6, 0, 1.2)
				for tz: Dictionary in KarakterDeposu.karakter("deniz")["tarzlar"].slice(0, 3):
					s.oyuncu.beden.uygula(tz["secim"]); s.oyuncu.beden.basi_gizle()
					s.oyuncu.yonel(0, -25); await bek(0.8); await kare("goz_" + tz["id"])
					kam.look_at_from_position(Vector3(-0.1, 1.2, -0.75), Vector3(-0.6, 0.95, 1.2)); kam.make_current(); await bek(0.4); await kare("dis_" + tz["id"]); s.oyuncu.kamera.make_current()
				k.sigara.sondur(); s.oyuncu.yonel(0, -62); s.oyuncu.position = Vector3(-1.2, 0, 1.9)
				Input.action_press("ileri"); await bek(0.55); await kare("yuru1"); await bek(0.3); await kare("yuru2"); Input.action_release("ileri")
			"ayna": # yüz aynada: kirli, silinirken, temiz, sigarayla, hohlanmış
				k.d.yasam.zaman = {}
				for q: String in Oyun.bolum["dugumler"]: k._dendi[q] = true
				await yer(Vector3(1.55, 0, 1.0), 192, -4); await kare("uzak")
				await yer(Vector3(1.85, 0, 1.9), 183, -4); await bek(0.8); await kare("kirli")
				s.etkilesimler["d_ayna"].kullan(); await bek(2.1); await kare("silerken"); 
				while k._sil_t >= 0.0: await get_tree().process_frame
				await bek(1.0); print("temizlik ", s.oynar["ayna"].temizlik()); await kare("temiz")
				s.oyuncu.yonel(196, -8); await bek(0.8); await kare("yandan"); s.oyuncu.yonel(180, -2)
				k.sigara_yak()
				while k.sigara.durum != Sigara.AGIZDA: await get_tree().process_frame
				await bek(0.6); k.sigara.cek(true); await bek(1.6); await kare("cekis"); k.sigara.cek(false); await bek(1.0); await kare("ufler"); await bek(2.0); k.sigara.sondur(); await bek(1.5)
				s.etkilesimler["d_ayna"].kullan(); await bek(1.6); await kare("bugu"); s.oynar["ayna"]._tw.kill(); s.oynar["ayna"].bugu = 0.0
			"ayhiz": # aynanın bedeli, 1080p
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); k.d.yasam.zaman = {}
				for q: String in Oyun.bolum["dugumler"]: k._dendi[q] = true
				var olc := func(ad: String) -> void:
					var b := Time.get_ticks_usec(); var en := 0
					for i in 80:
						var c := Time.get_ticks_usec(); await get_tree().process_frame; en = maxi(en, Time.get_ticks_usec() - c)
					print("%s: ortalama %.1f ms, en uzun %.1f ms" % [ad, (Time.get_ticks_usec() - b) / 80000.0, en / 1000.0])
				var e := GercekEce.new(); e.position = Daire.ECE_YERI; e.bakis = s.oyuncu.kamera; s.add_child(e)
				var ay: GercekAyna = s.oynar["ayna"]
				await yer(Vector3(1.55, 0, 0.4), 192, -4); await bek(1.5); await olc.call("ayna uzakta, kirli")
				await yer(Vector3(1.97, 0, 2.32), 180, -2); await bek(1.0); await olc.call("önünde, kirli")
				ay.kirli = false; ay._kir.fill(Color.BLACK); ay._kir_d.update(ay._kir); await bek(0.8); await olc.call("önünde, temiz"); print("ölçek ", get_viewport().scaling_3d_scale); await kare("tam")
				ay.set_process(false); ay._vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; await bek(0.3); await olc.call("önünde, yansıma kapalı"); ay.set_process(true)
				k.sigara_yak()
				while k.sigara.durum != Sigara.AGIZDA: await get_tree().process_frame
				k.sigara.cek(true); await bek(1.9); k.sigara.cek(false); await bek(4.0); k.sigara.cek(true); await bek(3.0); await olc.call("önünde, çekerken"); k.sigara.cek(false); await bek(1.3); await olc.call("önünde, üflerken"); await kare("uf")
				print("ekran belleği %.0f MB" % (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0))
			"aytart": # üflerken neyin ne tuttuğu
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); k.d.yasam.zaman = {}
				for q: String in Oyun.bolum["dugumler"]: k._dendi[q] = true
				var ay: GercekAyna = s.oynar["ayna"]
				await yer(Vector3(1.97, 0, 2.32), 180, -2); ay.kirli = false; ay._kir.fill(Color.BLACK); ay._kir_d.update(ay._kir); await bek(1.0)
				k.sigara_yak()
				while k.sigara.durum != Sigara.AGIZDA: await get_tree().process_frame
				for v: String in ["ısınma", "olduğu gibi", "yansımasız", "0.66", "duman bulutu yok", "olduğu gibi", "yansımasız", "0.66"]:
					get_viewport().scaling_3d_scale = 0.66 if v == "0.66" else 0.76
					ay.set_process(v != "yansımasız")
					if v == "yansımasız": ay._vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
					k.sigara._bulut.visible = v != "duman bulutu yok"
					k.sigara.cek(true); await bek(1.9); k.sigara.cek(false); await bek(1.2); var b := Time.get_ticks_usec()
					for i in 50: await get_tree().process_frame
					print("%s: %.1f ms" % [v, (Time.get_ticks_usec() - b) / 50000.0]); await bek(1.6)
				await kare("son")
			"tart": # bedenin ve dumanın bedeli
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); k.d.yasam.zaman = {}
				var olc := func(ad: String) -> void:
					var b := Time.get_ticks_usec()
					for i in 60: await get_tree().process_frame
					print("%s: %.1f ms" % [ad, (Time.get_ticks_usec() - b) / 60000.0])
				var e := GercekEce.new(); e.position = Daire.ECE_YERI; e.bakis = s.oyuncu.kamera; s.add_child(e)
				await yer(Vector3(0.75, 0, 2.2), 8, -4); await bek(1.5)
				await olc.call("beden var"); s.oyuncu.beden.visible = false; await bek(0.3); await olc.call("beden yok"); s.oyuncu.beden.visible = true
				k.sigara_yak()
				while k.sigara.durum != Sigara.AGIZDA: await get_tree().process_frame
				await bek(0.9); await olc.call("ilk nefes"); await bek(6.0); await olc.call("yalnız tel")
				k.sigara.cek(true); await bek(3.0); k.sigara.cek(false); await bek(1.5); await olc.call("uzun nefes"); k.sigara._uf.visible = false; await bek(0.1); await olc.call("uzun nefes, öz yok"); k.sigara._bulut.visible = false; await bek(0.1); await olc.call("ikisi de yok")
			"yandan": # bedeni dışarıdan, ek ışıkla gösterir
				k.d.yasam.zaman = {}
				for q: String in Oyun.bolum["dugumler"]: k._dendi[q] = true
				var kam := Camera3D.new(); s.add_child(kam); kam.fov = 50
				var li := OmniLight3D.new(); s.add_child(li); li.light_energy = 1.5; li.omni_range = 6.0
				var bak_ := func(ad: String, yan: float) -> void:
					var h: Vector3 = s.oyuncu.beden.iskelet.global_transform * s.oyuncu.beden.iskelet.get_bone_global_pose(1).origin
					kam.look_at_from_position(h + Vector3(0, 0.45, -1.75).rotated(Vector3.UP, yan), h); li.position = kam.position + Vector3(0, 0.4, 0); kam.make_current()
					await bek(0.4); await kare(ad); s.oyuncu.kamera.make_current(); await bek(0.1)
				s.oyuncu.position = Vector3(-0.6, 0, 1.2); s.oyuncu.yonel(0, 0); await bek(0.5)
				await bak_.call("on", 0.3); await bak_.call("yan", 1.6); await bak_.call("arka", 3.4)
				for q: String in ["koltuk", "sandalye", "kenar", "yatak"]:
					k.otur(q); await bek(2.0)
					await bak_.call(q, deg_to_rad({"koltuk": 80.0, "sandalye": 120.0, "kenar": -60.0, "yatak": -80.0}[q])); k.kalk(); await bek(1.4)
				k._daktiloya_otur(); await bek(2.0); await bak_.call("daktilo", 2.0); k.kalk(); s.oynar["daktilo"].kapat(); await bek(1.5); k.kalk(); await bek(1.0)
				k._panoya_gec(); await bek(1.6); s.oynar["pano"].yaz(0); await bek(1.6); await bak_.call("pano", 1.0)
			"lavabo":
				var gor := {"genel": [Vector3(-2.3, 0, 1.6), 180, -35], "yakin": [Vector3(-2.7, 0, 2.0), 180, -50], "yan": [Vector3(-1.6, 0, 1.6), 140, -30]}
				for q: String in gor: await yer(gor[q][0], gor[q][1], gor[q][2]); await kare(q)
				k.d.yasam.zaman = {}
				for tur: String in ["kuru", "su"]:
					if tur == "su": s.etkilesimler["x_musluk"].kullan(); await bek(1.5)
					await yer(Vector3(-2.7, 0, 1.75), 180, -46); await bek(1.2)
					for i in 14: # titreme ölçüsü: bakış çok yavaş kayar
						s.oyuncu.yonel(180 + i * 0.02, -46); await get_tree().process_frame; await kare("tit_" + tur)
			"kapi":
				k.d.yasam.zaman = {}
				await yer(Vector3(0.75, 0, 1.0), 183, -4); await kare("icten")
				await yer(Vector3(0.75, 0, 2.05), 176, -22); await kare("ic_kol")
				var kr := k.d._koridor
				await KapiGec.cik(kr); await bek(0.5)
				while kr.mesgul: await get_tree().process_frame
				for q: Array in [["dis35", Vector3(0.75, 0, 4.75), 0, -5], ["dis35_kol", Vector3(0.62, 0, 3.95), 0, -26], ["33", Vector3(-4.4, 0, 4.75), 0, -5], ["33_kol", Vector3(-4.15, 0, 3.95), 0, -26], ["wc", Vector3(-6.0, 0, 3.75), 180, -5], ["32", Vector3(-2.15, 0, 3.75), 180, -5], ["34", Vector3(3.0, 0, 3.75), 180, -5], ["34_kol", Vector3(2.85, 0, 4.55), 180, -10], ["boy", Vector3(-1.0, 0, 4.2), 62, -4]]:
					await yer(q[1], q[2], q[3]); await kare(q[0])
			"korid":
				k.d.yasam.zaman = {}
				var kr := k.d._koridor
				await KapiGec.cik(kr); await bek(0.5)
				while kr.mesgul: await get_tree().process_frame
				for q: Array in [["kalorifer", Vector3(1.9, 0, 4.4), 0, -25], ["nobet", Vector3(-0.72, 0, 3.75), 180, -22], ["nobet2", Vector3(0.3, 0, 4.1), 135, -20], ["kova1", Vector3(-3.0, 0, 4.0), 150, -35], ["kova2", Vector3(2.0, 0, 3.8), 200, -35], ["tavan", Vector3(-3.0, 0, 4.2), 90, 28], ["tavan2", Vector3(1.5, 0, 4.2), -90, 28], ["tugla", Vector3(0.55, 0, 3.75), 180, -8], ["delik", Vector3(3.4, 0, 4.2), -95, 5], ["dogu", Vector3(3.9, 0, 4.2), -90, -14], ["merdiven", Vector3(-7.3, 0, 4.2), 90, -8], ["merdiven2", Vector3(-8.6, 0, 4.6), 60, -14], ["asansor", Vector3(-6.65, 0, 4.7), 0, -5], ["kolon", Vector3(-3.2, 0, 4.2), -100, -8], ["boru", Vector3(-1.3, 0, 3.7), 205, -5], ["wc", Vector3(-6.0, 0, 4.45), 180, -6], ["vana", Vector3(-3.1, 0, 4.5), 180, -14], ["cagri", Vector3(-6.0, 0, 4.0), 0, -8], ["genel", Vector3(4.2, 0, 4.2), 90, -4], ["genel2", Vector3(-7.4, 0, 4.2), -90, -4]]:
					await yer(q[1], q[2], q[3]); await kare(q[0])
			"banyo":
				k.d.yasam.zaman = {}
				var kr := k.d._koridor
				await KapiGec.cik(kr); await bek(0.5)
				while kr.mesgul: await get_tree().process_frame
				await yer(Vector3(-5.7, 0, 4.0), 170, -8); await kare("kapi")
				kr.banyo.acildi = true
				await kr.banyo.kapi()
				await yer(Vector3(-6.0, 0, 4.6), 180, -6); await kare("esik")
				for q: Array in [["giris", Vector3(-6.3, 0, 6.2), 180, -8], ["lavabo", Vector3(-5.6, 0, 7.4), -90, -14], ["lavabo2", Vector3(-4.95, 0, 7.55), -80, -34], ["ayna", Vector3(-4.95, 0, 7.68), -90, -3], ["geri", Vector3(-6.4, 0, 8.6), 0, -6], ["gecit", Vector3(-6.6, 0, 7.0), 90, -6], ["wc", Vector3(-8.2, 0, 6.9), 90, -8], ["wc2", Vector3(-8.3, 0, 5.95), 140, -12], ["takunya", Vector3(-8.1, 0, 7.10), 90, -36], ["sandalye", Vector3(-9.1, 0, 8.3), 92, -14], ["dus", Vector3(-6.0, 0, 9.3), 180, -8], ["dus2", Vector3(-4.6, 0, 9.5), 130, -12], ["kabin", Vector3(-6.45, 0, 11.0), 175, -4], ["kazan", Vector3(-5.4, 0, 9.9), -92, -14], ["izler", Vector3(-6.2, 0, 7.4), 100, -40], ["bank", Vector3(-6.3, 0, 10.9), 45, -14]]:
					await yer(q[1], q[2], q[3]); await kare(q[0])
				kr.banyo._bolme(); await bek(1.0)
				await yer(Vector3(-9.95, 0, 6.16), 90, -28); await kare("klozet")
				kr.banyo._dus_ac(); await bek(7.0)
				await yer(Vector3(-6.2, 0, 10.2), 170, -6); await kare("su")
			"sofhiz":
				k.d.yasam.zaman = {}
				var olc := func(ad: String) -> void:
					await bek(0.6)
					var bas_t := Time.get_ticks_usec()
					for i in 100: await get_tree().process_frame
					print("HIZ %s: %.1f ms" % [ad, (Time.get_ticks_usec() - bas_t) / 100000.0])
				var sf := k.sofra
				sf.veri["kalan"] = 0.0
				while sf.evre != "ye": sf.ilerle(0.05); s.karsi._process(0.05)
				await yer(Vector3(0.3, 0, -2.2), 12, -8); await olc.call("goz")
				s.etkilesimler["x_durbun"].kullan(); await bek(1.8); await olc.call("dürbün")
				await kare("sofra")
				var vr := get_viewport().get_viewport_rid()
				RenderingServer.viewport_set_measure_render_time(vr, true)
				var son := Time.get_ticks_usec()
				var top := [0.0, 0.0, 0.0, 0.0]
				for i in 700:
					await get_tree().process_frame
					var t := Time.get_ticks_usec()
					top[0] += (t - son) / 1000.0; son = t
					top[1] += RenderingServer.viewport_get_measured_render_time_gpu(vr)
					top[2] += RenderingServer.viewport_get_measured_render_time_cpu(vr)
					top[3] += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
					if i % 20 == 19:
						print("HIZ %.1f s  kare %.1f  gpu %.1f  cpu %.1f  betik %.1f  çizim %d  %s" % [Time.get_ticks_msec() / 1000.0, top[0] / 20, top[1] / 20, top[2] / 20, top[3] / 20, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), sf.evre])
						top = [0.0, 0.0, 0.0, 0.0]
			"sofra":
				k.d.yasam.zaman = {}
				var sf := k.sofra
				var ilerle := func(sn: float) -> void:
					for i in int(sn * 30.0): sf.ilerle(1.0 / 30.0); s.karsi._process(1.0 / 30.0)
				sf.veri["kalan"] = 0.0; ilerle.call(5.0)
				await yer(Vector3(0.3, 0, -2.2), 12, -8); await kare("goz")
				s.etkilesimler["x_durbun"].kullan(); await bek(1.6); await kare("gelir")
				while sf.kendi < 0.0: ilerle.call(0.1)
				await kare("koyar")
				while sf.evre == "kur": ilerle.call(0.1)
				ilerle.call(1.0); await kare("ye0"); ilerle.call(1.0); await kare("ye1"); ilerle.call(0.7); await kare("ye2"); ilerle.call(12.0); await kare("bakar")
				sf.yudum(); ilerle.call(2.5); await kare("indi"); sf.yudum(); sf.yudum(); ilerle.call(7.0); await kare("selam")
				while sf.evre == "ye": ilerle.call(0.5)
				ilerle.call(12.0); await kare("bitti")
				while sf.evre == "dur": ilerle.call(0.2)
				while sf.oteki >= 0.0: ilerle.call(0.1)
				ilerle.call(4.2); await kare("toplar"); ilerle.call(8.0); await kare("karanlik")
				sf.veri["birlikte"] = 0; sf.veri["gece"] = 3; sf.veri["kalan"] = 0.0; ilerle.call(24.0); await kare("bos_yer")
				k.kalk(); await bek(1.0); sf.veri["kase_bos"] = true; sf._kaseyi_goster(); await yer(Vector3(0.0, 0, -0.4), 0, -40); await kare("kase")
			"mektup":
				k.d.yasam.zaman = {}
				var mk := k.mektup
				var ilerle := func(sn: float) -> void:
					for i in int(sn * 30.0): mk.ilerle(1.0 / 30.0); s.karsi._process(1.0 / 30.0)
				await yer(Vector3(0.6, 0, -1.75), 0, -32); await kare("denizlik")
				mk.veri["kalan"] = 0.0; ilerle.call(12.5)
				await yer(Vector3(0.3, 0, -2.2), 4, 0); await kare("asiyor"); ilerle.call(4.0); await kare("ciplak_goz")
				s.etkilesimler["x_durbun"].kullan(); await bek(1.5); await kare("durbun"); await bek(1.6); print("okundu ", mk.veri["okundu"])
				k.kalk(); await bek(1.2); s.etkilesimler["x_kagitlar"].kullan(); await bek(0.5); await kare("bos_kagit")
				mk._yazi.text = "Evet, sizi\ngörüyorum."; mk._yazildi(); await bek(0.2); await kare("yazi"); mk.as_(); await bek(0.35); await kare("yapistir"); await bek(1.0)
				await yer(Vector3(0.75, 0, -1.9), -12, -8); await kare("camimda")
				ilerle.call(55.0); await yer(Vector3(0.3, 0, -2.2), 4, 0); s.etkilesimler["x_durbun"].kullan(); await bek(1.5); await kare("cevap"); k.kalk(); await bek(1.0)
				mk._kagit_yaz(mk._karsi, "CAMA BAKTILAR. SİZ ORADAYDINIZ. BİR YIL VERDİLER.", KarsiMektup.BOY, mk._yt)
				s.etkilesimler["x_durbun"].kullan(); await bek(1.5); await kare("uzun")
				mk.veri["olay"] = true; mk.veri["siradaki"] = ""; mk.veri["kalan"] = 0.0; mk.evre = ""; ilerle.call(27.0); await kare("sayim"); s.kullanim.acik["d_perde"] = true; mk._perde_t = 0.0; mk._et = 26.0; ilerle.call(9.0); s.kullanim.acik["d_perde"] = false; ilerle.call(6.0); await kare("silindi")
				k.kalk()
			"karsi":
				k.d.yasam.zaman = {}
				var hv := OS.get_cmdline_user_args()
				if "+yagmur" in hv: Oyun.hava_kur("yagmur"); await bek(4.0)
				await yer(Vector3(0.6, 0, -0.35), 0, -4); await kare("masadan")
				await yer(Vector3(0.6, 0, -2.1), 0, 3); await kare("duz")
				await yer(Vector3(0.95, 0, -2.2), 32, -4); await kare("sol")
				await yer(Vector3(0.25, 0, -2.2), -32, -4); await kare("sag")
				await yer(Vector3(0.6, 0, -2.3), 0, -28); await kare("asagi")
				s.oyuncu.kamera.fov = 30; await yer(Vector3(0.25, 0, -2.45), 6, 1); await kare("yakin"); await yer(Vector3(0.95, 0, -2.45), -12, -3); await kare("yakin2")
				var kb: KarsiBina = k.d.karsi
				var ilerle := func(sn: float) -> void:
					for i in int(sn * 30.0): kb._process(1.0 / 30.0)
				for i in 3: ilerle.call(9.0); await kare("hayat%d" % i)
				await yer(Vector3(0.25, 0, -2.45), 14, -4)
				kb._cik_sure = 0.0; ilerle.call(0.1); kb._cikan = {"no": 1, "kat": 3, "t": 0.0, "hedef": {}, "yukari": true}
				ilerle.call(8.5); await kare("merdiven")
				ilerle.call(5.0); await kare("merdiven2")
				await yer(Vector3(0.25, 0, -2.45), 5, 1)
				k.acik["d_perde"] = true; ilerle.call(0.5); await kare("komsu_ceker"); ilerle.call(4.0); await kare("komsu_kapali")
			"uzan":
				k.d.yasam.zaman = {}
				for q: Array in [["x_defter", Vector3(0.62, 0, -0.35), 8, -58], ["x_dugme", Vector3(0.45, 0, 2.2), 160, -28], ["x_masa1", Vector3(1.2, 0, -2.2), 150, -50], ["d_kitaplik", Vector3(2.2, 0, -1.9), -90, 5]]:
					await yer(q[1], q[2], q[3]); s.etkilesimler[q[0]].kullan(); await bek(0.33); await kare(q[0]); await bek(1.5)
					while Arayuz.mesgul(): Arayuz._ilerledi.emit(); await get_tree().process_frame
			"cep":
				k.d.yasam.zaman = {}
				await yer(Vector3(0.62, 0, -0.35), 0, -48); await kare("masa")
				await yer(Vector3(0.62, 0, -0.35), 8, -58); s.etkilesimler["x_defter"].kullan(); s.etkilesimler["x_paket"].kullan(); await bek(0.2); await kare("al"); await bek(1.2); await kare("aldi")
				for q: String in ["d_e_kapi", "d_e_anne", "d_e_yol", "d_perde", "d_telefon"]: k.pano.defter.ogren(q)
				k.pano.defter.notum = "Merdiven neden hacizli?\nŞemsiyenin altındaki çay hâlâ sıcak. Rauf Bey'e sor.\nKapı 34: ölçülmek istemiyor, üşüyor."
				await KapiGec.cik(s._koridor)
				while s._koridor.mesgul: await get_tree().process_frame
				await yer(Vector3(0.4, 0, 4.2), 90, -4); k.cep.ac(); await bek(1.0); await kare("defter"); k.cep.kapat(); await bek(0.6)
				await k.sigara_yak(); await bek(0.8); k.sigara.cek(true); await bek(1.6); k.sigara.cek(false); await bek(0.9); await kare("sigara"); await yer(Vector3(-3.0, 0, 4.2), 165, -40); await bek(0.4); await kare("kova")
				k.pano.defter.notum += "\nyeni"; k._panoya_gec(); await bek(1.6); k.pano.yaz(k.pano.notlar[0]["id"]); await bek(1.3); await kare("pano")
			"icses":
				Arayuz.otomatik = Callable()
				for i in 20:
					Arayuz.akisi_kes(); await bek(0.05)
				await yer(Vector3(0.9, 0, 1.9), 180, -4); k.hatirlat("Sol tık: yudumla    Sağ tık: yerine koy", 7.0)
				Arayuz.diyalog("d_kapi" if Oyun.bolum["dugumler"]["d_kapi"]["satir"][0][0] == "ic" else "d_saat"); await bek(0.8); await kare("kisa")
				Arayuz.diyalogu_birak(); await bek(0.6)
				var uz := ""
				for i: String in Oyun.bolum["dugumler"]:
					if Arayuz._saf_mi(i) and not Oyun.bolum["dugumler"][i].get("satir", []).is_empty() and Oyun.bolum["dugumler"][i]["satir"][0][1].length() > 95: uz = i; break
				await yer(Vector3(0.3, 0, -0.6), 0, -8); Arayuz.diyalog(uz); await bek(0.8); await kare("uzun")
				Arayuz._parca_t = 0.0; await bek(0.8); await kare("uzun2")
				Arayuz.akisi_kes(); await bek(0.12); await kare("sonme"); await bek(0.5)
				Oyun.bolum["dugumler"]["tt"] = {"satir": [["ic", "Kâğıdı yuvarladım. Makine bekliyor."]], "git": "d_evrak"}
				Arayuz.diyalog("tt"); await bek(0.8); await kare("once"); await bek(3.5); await kare("secim")
			"bolme", "bolson":
				k.d.yasam.zaman = {}
				var kr := s._koridor
				var bl := kr.banyo.bolme
				await KapiGec.cik(kr); await bek(0.5)
				while kr.mesgul: await get_tree().process_frame
				kr.banyo.acildi = true
				await kr.banyo.kapi()
				var kur := func(l: Array, g: bool) -> void:
					bl._temizle()
					for b: String in l: Oyun.bayrak["bl_" + b] = true
					bl.gitti = g; bl.acik = false; bl.uygula(); bl._dendi_say()
				var kes := func() -> void:
					Arayuz.otomatik = func(_i: String, a: Array) -> int: return a[-1]
					for i in 60:
						if not Arayuz.mesgul(): break
						Arayuz._ilerledi.emit(); Arayuz._secildi.emit(-1); await bek(0.1)
					Arayuz.otomatik = Callable()
				if x == "bolme":
					kur.call(["tanisti", "neden", "gorev"], false)
					await yer(Vector3(-6.3, 0, 6.6), 0, 6); await kare("ip")
					await yer(Vector3(-7.0, 0, 6.9), 92, 8); await kare("ip2")
					kr.banyo._bolme(); await bek(1.2)
					await yer(Vector3(-10.2, 0, 6.05), 150, -52); await kare("k2yer")
					await yer(Vector3(-9.7, 0, 8.3), 88, -58); await kare("k3yer")
					await yer(Vector3(-5.0, 0, 9.85), -90, -50); await kare("k4yer")
					for i: int in [4, 3, 2]:
						if i == 3: await yer(Vector3(-9.7, 0, 8.3), 88, -30)
						if i == 2: await yer(Vector3(-10.2, 0, 6.05), 141, -30)
						bl.al(i); await bek(2.6); await kare("elde%d" % i); Arayuz._ilerledi.emit(); await bek(0.2); Arayuz._ilerledi.emit(); await bek(0.2); Arayuz._ilerledi.emit(); await bek(0.2); Arayuz._ilerledi.emit(); await bek(2.4)
					await yer(DoluBolme.DURAK, 90, -20)
					bl._konus("bl_hub", kr.e["wb_dolu"]); await bek(1.6); await kare("merkez")
					await kes.call(); await bek(0.8)
					Oyun.bayrak["bl_v2"] = true
					bl._konus("bl_ver2", kr.e["wb_dolu"]); bl._olay("bl_ver2"); await bek(1.35); await kare("el1"); await bek(0.7); await kare("el2"); await bek(0.45); await kare("el3"); await kes.call(); await bek(0.8)
					bl._konus("bl_s_kalem", kr.e["wb_dolu"]); bl._olay("bl_kalem"); await bek(2.4); await kare("kalem"); await kes.call(); await bek(1.0)
				else:
					for q: String in ["ben", "kimse"]:
						kur.call(["tanisti", "neden", "gorev", "k2", "k3", "k4", "v2", "v3", "v4", "son_" + q] + (["yirtik"] if q == "kimse" else []), true)
						await yer(Vector3(-8.4, 0, 6.9), 100, -12); await kare(q + "_aralik")
						bl._kanat(); await bek(1.4); await kes.call(); await bek(0.6)
						await yer(Vector3(-9.2, 0, 7.3), 88, -16); await kare(q + "_ic")
						await yer(Vector3(-10.0, 0, 7.4), 40, -14)
						bl._oku("bl_haber_" + q, "wb_haber", Vector3(-10.28, 1.36, 7.27), Vector3(-10.295, 1.27, 6.72)); await bek(1.5); await kare(q + "_haber"); await kes.call(); await bek(0.8)
						bl._oku("bl_sabun_" + q, "wb_sabun", Vector3(-10.78, 1.33, 7.58), Vector3(-11.14, 1.17, 7.60)); await bek(1.5); await kare(q + "_raf"); await kes.call(); await bek(0.8)
						await yer(Vector3(0.9, 0, 3.75), 172, -14); await kare(q + "_karsi")
						await yer(Vector3(-0.9, 0, 4.1), 236, -14); await kare(q + "_yan")
						await yer(Vector3(0.5, 0, 4.4), 180, -12)
						bl.orulu(); await bek(1.7); await kare(q + "_konus"); await kes.call(); await bek(0.8)
					kur.call(["tanisti", "neden", "gorev", "k2", "k3", "k4", "v2", "v3", "v4", "son_kalem"], true)
					await yer(Vector3(-8.8, 0, 7.3), 90, -42); await kare("kalem_yer")
					bl._slip_oku(); await bek(2.4); await kare("kalem_oku"); await kes.call(); await bek(2.0)
					await yer(Vector3(0.5, 0, 4.3), 180, -6); await kare("kalem_karsi")
			"banhiz":
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
				k.d.yasam.zaman = {}
				var kr := s._koridor
				var olc := func(ad: String) -> void:
					await bek(0.8)
					var b := Time.get_ticks_usec()
					var en := 0
					for i in 120:
						var c := Time.get_ticks_usec(); await get_tree().process_frame; en = maxi(en, Time.get_ticks_usec() - c)
					print("%s: ortalama %.1f ms, en uzun %.1f ms, %.0f MB" % [ad, (Time.get_ticks_usec() - b) / 120000.0, en / 1000.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
				await KapiGec.cik(kr); await bek(0.5)
				while kr.mesgul: await get_tree().process_frame
				kr.banyo.acildi = true
				await yer(Vector3(-6.0, 0, 4.6), 180, -6)
				var enk := 0
				kr.banyo.kapi()
				while kr.mesgul:
					var c := Time.get_ticks_usec(); await get_tree().process_frame; enk = maxi(enk, Time.get_ticks_usec() - c)
				print("banyo kapısı açılırken en uzun kare %.1f ms" % (enk / 1000.0))
				kr.banyo._dus_ac(); kr.banyo._musluk(1); await bek(5.0)
				for q: Array in [["eşik", Vector3(-6.0, 0, 4.6), 180], ["giriş", Vector3(-6.3, 0, 6.2), 180], ["ayna önü", Vector3(-4.95, 0, 7.68), -90], ["wc", Vector3(-8.2, 0, 6.9), 90], ["duş", Vector3(-6.0, 0, 9.3), 180], ["buhar içinde", Vector3(-6.5, 0, 11.0), 178], ["duştan geriye", Vector3(-6.0, 0, 11.0), 0]]:
					await yer(q[1], q[2], -6); await olc.call(q[0])
				var bl := kr.banyo.bolme
				await yer(DoluBolme.DURAK, 90, -30); bl._olay("bl_ver2"); await olc.call("bölmeden el çıkarken")
				for b: String in ["tanisti", "gorev", "k2", "k3", "k4", "son_ben"]: Oyun.bayrak["bl_" + b] = true
				bl.gitti = true; bl.uygula(); bl._dendi_say()
				await yer(Vector3(-9.0, 0, 7.3), 88, -10); await olc.call("boş bölme")
				await yer(Vector3(0.55, 0, 4.5), 180, -12); await olc.call("otuz altının önü")
				await yer(Vector3(-3.0, 0, 4.2), -98, -6); await olc.call("koridor, otuz altı açık")
			"korhiz":
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
				k.d.yasam.zaman = {}
				var kr := s._koridor
				var olc := func(ad: String) -> void:
					await bek(0.8)
					var b := Time.get_ticks_usec()
					var en := 0
					for i in 120:
						var c := Time.get_ticks_usec(); await get_tree().process_frame; en = maxi(en, Time.get_ticks_usec() - c)
					print("%s: ortalama %.1f ms, en uzun %.1f ms, %.0f MB" % [ad, (Time.get_ticks_usec() - b) / 120000.0, en / 1000.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
				await yer(Vector3(0.9, 0, 1.9), 180, -4); await olc.call("isinma"); await olc.call("daire, kapıya karşı")
				await yer(Vector3(0.6, 0, -0.35), 0, -4); await olc.call("masadan pencereye"); await yer(Vector3(0.25, 0, -2.3), 5, 0); await olc.call("pencerenin önünde"); s.etkilesimler["x_durbun"].kullan(); await bek(1.6); await kare("durbun"); await olc.call("dürbünle"); k.sofra.veri["kalan"] = 0.0; k.sofra.isle = true; await bek(16.0); s.oyuncu.bak(k.sofra.hedef()); await bek(1.0); s.oyuncu.bak(null); await kare("sofra"); await olc.call("dürbünle sofra"); k.kalk(); await bek(1.4); await yer(Vector3(0.9, 0, 1.9), 180, -4)
				await KapiGec.cik(kr); await bek(2.6); var enk := 0
				while kr.mesgul:
					var c := Time.get_ticks_usec(); await get_tree().process_frame; enk = maxi(enk, Time.get_ticks_usec() - c)
				print("kapıdan geçerken en uzun kare %.1f ms" % (enk / 1000.0))
				kr.e["k_cagir"].kullan()
				for q: Array in [["doğu, kar", Vector3(-1.0, 0, 4.3), -90], ["delik dibi", Vector3(2.6, 0, 4.1), -92], ["batı, bütün koridor", Vector3(4.0, 0, 4.2), 90], ["pano", Vector3(-1.7, 0, 4.3), 0], ["asansör", Vector3(-6.5, 0, 4.7), 5], ["merdiven", Vector3(-7.4, 0, 4.3), 90]]:
					await yer(q[1], q[2], -3); await olc.call(q[0])
				await yer(Vector3(0.9, 0, 4.4), 0, 0); await KapiGec.gir(kr); await bek(1.0)
				while kr.mesgul: await get_tree().process_frame
				await olc.call("dönüş, daire")
			"koridor", "korpano", "kordon":
				k.d.yasam.zaman = {}
				var kr := s._koridor
				await yer(Vector3(0.9, 0, 1.9), 180, -4)
				if x == "kordon": await kare("once")
				if x == "kordon":
					await yer(Vector3(0.5, 0, 2.1), 170, -14); await kare("anahtar")
				await KapiGec.cik(kr)
				if x == "kordon": await bek(1.35); await kare("cevirir"); await bek(3.6); await kare("aciliyor"); await bek(1.6); await kare("esikte")
				while kr.mesgul: await get_tree().process_frame
				await bek(0.5)
				if x == "koridor" and "+son" in OS.get_cmdline_user_args():
					kr.e["k_cagir"].kullan(); await bek(10.5); await yer(Vector3(-6.65, 0, 4.1), 0, -10); await kare("acik"); await yer(Vector3(-7.2, 0, 1.75), -138, -14); await kare("kose"); await yer(Vector3(-6.5, 0, 2.5), 82, -4); kr._dugmelere_bak(); await bek(1.2); kr._ustune_gel(3); await bek(0.5); await kare("sec"); kr._dugmelerden_cekil(); await bek(0.8); await yer(Vector3(-6.2, 0, 2.7), 35, -14); await kare("ayna"); await yer(Vector3(-6.65, 0, 1.7), 180, -8); await kare("asansor"); await KapiGec.gir(kr); await bek(1.0)
					while kr.mesgul: await get_tree().process_frame
					await yer(Vector3(0.45, 0, 2.2), 165, -18); await kare("anahtar")
				elif x == "koridor":
					var g := {"cikinca": [Vector3(0.9, 0, 4.2), 180, 0], "dogu": [Vector3(-1.0, 0, 4.3), -90, -4], "delik": [Vector3(2.6, 0, 4.1), -92, 2], "bati": [Vector3(1.6, 0, 4.2), 90, -4], "pano": [Vector3(-1.7, 0, 4.75), 0, -2], "nobet": [Vector3(-1.2, 0, 3.7), -160, -14], "wc": [Vector3(-5.2, 0, 3.75), 155, -2], "merdiven": [Vector3(-7.9, 0, 4.35), 92, -14], "kapi31": [Vector3(1.7, 0, 5.0), 24, -4], "k34": [Vector3(2.75, 0, 4.2), 188, -4], "tavan": [Vector3(3.2, 0, 4.2), -90, 42], "kardan": [Vector3(3.95, 0, 4.75), -80, -14], "ev": [Vector3(0.75, 0, 4.4), 0, 6], "kova": [Vector3(-3.0, 0, 4.2), 150, -30]}
					kr.e["k_cagir"].kullan(); await yer(Vector3(-6.3, 0, 4.6), 8, 4); await bek(5.0); await kare("asansor_yol"); await bek(4.0); await kare("asansor"); await yer(Vector3(-6.6, 0, 3.95), 0, -8); await bek(0.4); await kare("kabin")
					for q: String in g: await yer(g[q][0], g[q][1], g[q][2]); await bek(0.5); await kare(q)
				elif x == "korpano":
					await yer(Vector3(-1.7, 0, 4.3), 0, -2)
					for i in kr.kagitlar.size(): kr.oku(i); await bek(1.7); await kare(kr.kagitlar[i]["ad"])
				else:
					await yer(Vector3(0.9, 0, 4.4), 0, 0); await KapiGec.gir(kr); await bek(2.6); await kare("donus"); await bek(3.4); await kare("yakar")
					while kr.mesgul: await get_tree().process_frame
					await bek(0.6); await kare("iceri")
			"defter":
				var p: Pano = s.oynar["pano"]
				k._panoya_gec(); await bek(1.6); p.yeni("beyaz"); await bek(1.5); await kare("bos"); p.bitir()
				for q in ["d_e_kapi", "d_e_anne", "d_e_kese"]: Arayuz.goruldu.emit(q)
				p.yeni("sari"); await bek(1.5); p.sec("Ece'nin annesi"); p.sec("gece çıkıyor"); await bek(0.55); await kare("yaziyor"); p.sec("nerede?", true); await bek(1.5); await kare("yazdi"); p.bitir()
				for q in ["d_e_yol", "d_e_is", "d_e_kork", "d_telefon", "d_perde", "d_uc"]: Arayuz.goruldu.emit(q)
				p.yeni("mavi"); await bek(1.6); await kare("dolu")
			"foto":
				k.d.yasam.zaman = {}
				await yer(Vector3(0.9, 0, -2.05), 180, -40); await kare("masa")
				s.etkilesimler["d_foto_kiyi"].kullan(); await bek(2.4); await kare("kiyi"); await bek(5.0)
				s.etkilesimler["d_foto_omuz"].kullan(); await bek(2.4); await kare("omuz"); await bek(5.0)
				await yer(Vector3(-2.2, 0, 0.1), 90, 0); await kare("duvar"); s.etkilesimler["d_foto_iskele"].kullan(); await bek(2.2); await kare("iskele")
			"dolap":
				k.d.yasam.zaman = {}
				await yer(Vector3(-1.75, 0, 1.65), 88, -28); s.etkilesimler["d_buzdolabi"].kullan(); await bek(4.0); await kare("genel")
				await yer(Vector3(-2.15, 0, 1.55), 90, -36); await kare("orta")
				k._fov(32, 0.1); await yer(Vector3(-2.1, 0, 1.55), 90, -43); await bek(0.4); await kare("raflar")
				await yer(Vector3(-1.75, 0, 1.55), 90, -46); await bek(0.4); await kare("dip")
				await yer(Vector3(-2.0, 0, 1.75), 60, -36); await bek(0.4); await kare("kapi"); k._fov(68, 0.1)
				await yer(Vector3(-2.15, 0, 1.55), 90, -30); s.etkilesimler["d_bira"].kullan(); await bek(1.4); await kare("bira"); await bek(3.0); await kare("ic"); await bek(5.0)
				k.icilen = 1; for i in 3: s.etkilesimler["d_bira"].kullan(); await bek(9.3)
				await yer(Vector3(-2.3, 0, 1.9), 95, -45); await kare("bos")
			"an":
				var ya: DaireYasam = s.yasam
				ya.zaman = {}
				await yer(Vector3(0.9, 0, 2.2), 14, 6)
				ya.arac()
				for i in 5:
					while ya._arac_x < [-10.0, -4.0, 1.0, 5.0, 9.0][i]: await get_tree().process_frame
					await kare("far%d" % i)
				await bek(4.0); ya._esinti = 1.0; await kare("esinti"); ya._esinti = 0.0
				ya.elektrik(); await bek(0.6); await kare("dusuk"); await bek(4.0)
				Oyun.hava_kur("yagmur"); ya.gok(); await bek(0.06); await kare("simsek")
				await bek(2.0); s.oyuncu.egil(s.etkilesimler["d_pencere"].egil_yer); s.oyuncu.bak(s.etkilesimler["d_pencere"].egil_hedef); await bek(1.6)
				ya.arac(); while ya._arac_x < -3.0: await get_tree().process_frame
				await kare("sokak")
			"toz":
				await yer(Vector3(1.9, 0, 0.6), 140, -22)
				for i in 4: k.toz.kaldir(i)
				await bek(1.6); await kare("guney"); await bek(2.4); await kare("iner")
				await yer(Vector3(-0.6, 0, 1.0), 62, -20); k.toz.kaldir(0); k.toz.kaldir(3); await bek(1.6); await kare("bati")
				await yer(Vector3(1.4, 0, 1.2), 25, 0); await kare("oda")
	Ses.muzik("", 0.01)
	get_tree().quit()
