extends Node3D
## Karşı apartmanların camlarında görünen insanları tek resme basar: gorsel/karsi_kisi.png (8 x 8 göz, her göz 1,2 x 2,1 m).
## Satırlar: 0, 2 ve 4 yandan yürüyen, 1 dışarı bakan, 3 oturan, perde çeken (26 ampul, 27 çaydanlık, 30 saat).
## 5 ve 7 kilit başlı: tabakla ve boş elle yürür; 6 sofrası (48-50 kaşık, 51 yan tabağa bakar, 52 cama bakar, 53 selam, 54 koyar, 55 yandan oturur).
const EN := 256
const BOY := 448
const ONDEN := ["isci_ampul", "maskeli_a", "isci_kilit", "maskeli_b", "isci_caydanlik", "isci_saat", "maskeli_c", "bekleyen"]

func _ready() -> void:
	Oyun.test_modu = true
	var sv := SubViewport.new()
	sv.size = Vector2i(EN * 2, BOY * 2)
	sv.transparent_bg = true
	sv.own_world_3d = true
	sv.msaa_3d = Viewport.MSAA_4X
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sv)
	var w := WorldEnvironment.new()
	w.environment = Environment.new()
	w.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	w.environment.ambient_light_color = Color("b8957a")
	w.environment.ambient_light_energy = 0.45
	sv.add_child(w)
	for a: Array in [[Vector3(0.7, 2.6, 0.2), "ffd9a8", 2.2], [Vector3(-1.2, 1.9, -1.2), "ffc890", 1.6]]:
		var l := OmniLight3D.new()
		l.position = a[0]
		l.light_color = Color(a[1])
		l.light_energy = a[2]
		l.omni_range = 6.0
		sv.add_child(l)
	var kam := Camera3D.new()
	sv.add_child(kam)
	kam.projection = Camera3D.PROJECTION_ORTHOGONAL
	kam.size = 2.1
	kam.look_at_from_position(Vector3(0, 1.03, 5), Vector3(0, 1.03, 0))
	kam.make_current()
	var lev := Image.create(EN * 8, BOY * 8, false, Image.FORMAT_RGBA8)
	for r: int in [0, 2, 4, 5, 7]: # yürüyenler: kişi yürür, kamera yanından gider
		var k := Kisi.yarat({0: "isci_caydanlik", 2: "isci_saat", 4: "isci_ampul", 5: "isci_kilit", 7: "isci_kilit"}[r])
		k.eylem = "yuru"
		if r == 5:
			k.ugras = "tabak"
			for f: float in [-1.0, 1.0]:
				_tabak(k, Vector3(f * 0.17, 1.12, 0.44))
		k.rotation.y = PI * 0.5
		sv.add_child(k)
		for i in 90 + 8 * 8:
			k.position.x += 1.15 / 60.0
			kam.position.x = k.position.x
			await get_tree().process_frame
			if i >= 90 and (i - 90) % 8 == 0:
				await _bas(sv, lev, (i - 90) / 8, r)
		k.queue_free()
	kam.position.x = 0.0
	for i in 8:
		var k := Kisi.yarat(ONDEN[i])
		k.rotation.y = [0.0, 0.35, -0.2, 0.0, 0.5, 0.0, -0.4, 0.15][i]
		sv.add_child(k)
		await _bas(sv, lev, i, 1, 50)
		k.queue_free()
	var ISLER := [["maskeli_a", "otur", "", 70], ["isci_ampul", "otur", "", -70], ["isci_ampul", "dur", "karistir", 60], ["isci_caydanlik", "dur", "karistir", -110],
		["isci_caydanlik", "otur", "", 0], ["maskeli_b", "otur", "gazete", 25], ["isci_saat", "dur", "karistir", -110], ["maskeli_b", "dur", "", 160]]
	for i in 8:
		var a: Array = ISLER[i]
		var k := Kisi.yarat(a[0])
		k.eylem = a[1]
		sv.add_child(k)
		k.ugras = a[2]
		k.rotation.y = deg_to_rad(a[3])
		await _bas(sv, lev, i, 3, 80)
		k.queue_free()
	var SOFRA := [["otur", "kase", 0.0, Vector3(14, 0, 0)], ["otur", "kase", 0.55, Vector3(9, 0, 0)], ["otur", "kase", 1.0, Vector3(4, 0, 0)], ["otur", "kase", 0.0, Vector3(16, -38, 0)],
		["otur", "kase", 0.0, Vector3(-12, -8, 0)], ["otur", "kase", 2.0, Vector3(-12, -8, 5)], ["dur", "koy", 0.0, Vector3(6, 0, 0)], ["otur", "", 0.0, Vector3(12, 0, 0)]]
	for i in 8:
		var a: Array = SOFRA[i]
		var k := Kisi.yarat("isci_kilit")
		k.eylem = a[0]
		sv.add_child(k)
		k.ugras = a[1]
		k.kasik = a[2]
		k.bas_ek = a[3]
		if a[1] == "kase":
			k.eline_ver("sag", k._el_esyasi("kasik"))
		k.rotation.y = PI * 0.5 if i == 7 else 0.0
		await _bas(sv, lev, i, 6, 80)
		k.queue_free()
	lev.fix_alpha_edges()
	lev.save_png("res://gorsel/karsi_kisi.png")
	print("SONUÇ karsi_pisir: TAMAM")
	get_tree().quit()

func _tabak(k: Node3D, y: Vector3) -> void:
	var n := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.115
	c.bottom_radius = 0.06
	c.height = 0.035
	n.mesh = c
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("cfc6b0")
	n.material_override = m
	n.position = y
	k.add_child(n)

func _bas(sv: SubViewport, lev: Image, x: int, y: int, kare := 0) -> void:
	for i in kare:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var g := sv.get_texture().get_image()
	g.convert(Image.FORMAT_RGBA8)
	g.resize(EN, BOY, Image.INTERPOLATE_LANCZOS)
	lev.blit_rect(g, Rect2i(0, 0, EN, BOY), Vector2i(x * EN, y * BOY))
