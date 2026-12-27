extends Node3D
## Duruşları yan yana dizer: -- <klasör> <önek> <sayfa>
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_durus.json"
	Arayuz.ortu_ayarla(0)
	Arayuz.oynanis_goster(false)
	var m := Mekan.new()
	m.oynanir = false
	add_child(m)
	m.ortam.background_color = Color("55585f")
	m.kutu(Vector3(20, 0.2, 20), Vector3(0, -0.1, 0), m.malz("6b6660", {"desen": 4, "ikinci": "5c5751", "olcu": Vector2(0.5, 0.5)}))
	m.spot(Vector3(-3, 5, 5), Vector3(0, 0.8, 0), "ffe2bc", 9, 14, 50)
	m.isik(Vector3(3, 3, 3), "9fb4d6", 2.0, 9)
	var s: Array = [
		[["nuri", "dur", "karistir"], ["riza", "dur", "kur"], ["selim", "dur", "muhur"], ["fitil", "dur", "mum"], ["ece", "dur", "atki"], ["kadir", "otur", "diz"], ["bekleyen", "otur", "bekle"], ["nur", "dik", ""]],
		[["isci_saat", "yuru", ""], ["isci_ampul", "yuru", ""], ["maskeli_a", "saril", ""], ["aziz", "komut", ""], ["isci_caydanlik", "suruklen", ""], ["maskeli_d", "bak", ""], ["ece", "uzan", ""], ["isci_kilit", "dur", "onde"]],
		[["mukerrem", "dur", "onde"], ["rauf", "otur", "cay"], ["cevdet", "dur", ""], ["virjin", "dur", ""], ["sukru", "dur", ""], ["halil", "dur", "cay"], ["muhsin", "otur", "gazete"], ["yolcu", "otur", "yemek"]],
		[["hidir", "dur", "onde"], ["muhsin", "otur", "kitap"], ["yolcu", "dur", ""], ["mukerrem", "dur", ""], ["isci_caydanlik", "otur", "kitap"], ["maskeli_a", "otur", "gazete"], ["bekleyen", "otur", "cay"], ["isci_ampul", "otur", "yemek"]]][int(a[2])]
	var k: Array[Kisi] = []
	for i in 8:
		var y := m.kisi(s[i][0], Vector3(-2.25 + (i % 4) * 1.5, 0, 0 if i < 4 else 1.6), 25.0, s[i][1], "k%d" % i)
		y.ugras = s[i][2]
		k.append(y)
	var kam := Camera3D.new()
	add_child(kam)
	kam.fov = 40
	kam.make_current()
	m.ekran_islemi(kam)
	for t in 4:
		var arka: bool = t % 2 == 1
		for i in 8:
			k[i].visible = (i < 4) == not arka
			k[i].konusuyor = t == 2 and int(a[2]) == 1
			k[i].rotation_degrees.y = 25.0 if t < 2 else -65.0
		var z := 1.6 if arka else 0.0
		kam.look_at_from_position(Vector3(0, 1.5, z + 4.6), Vector3(0, 0.95, z))
		var once := Time.get_ticks_msec()
		while Time.get_ticks_msec() - once < 1500:
			for i in 8:
				if s[i][1] == "yuru":
					k[i]._hiz = 1.35 # yerinde yürüt
					k[i]._son_yer = Vector3.INF
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(a[0].path_join("%s_%d.jpg" % [a[1], t]), 0.92)
	get_tree().quit()
