extends Node
## Gerçekçi Ece'yi dairenin ışığında çeşitli açı ve hareketlerde çeker: -- <klasör> eylem,zaman,kamera_açısı,uzaklık,bakış_yüksekliği ...
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	Oyun.test_modu = true
	Oyun.hava_kur("kar")
	var s: Daire = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	for i in 5:
		await get_tree().process_frame
	Arayuz.visible = false
	var e := GercekEce.new()
	e.position = Vector3(-0.65, 0, -0.10)
	s.add_child(e)
	var k := Camera3D.new()
	k.fov = 40
	s.add_child(k)
	k.make_current()
	for i in range(1, a.size()):
		var v := a[i].split(",")
		e.eylem = v[0]
		e.konusuyor = v[0] == "konus"
		if v[0] == "konus":
			e.eylem = "dur"
		var c := deg_to_rad(float(v[2]))
		var h := e.position + Vector3(0, float(v[4]), 0)
		k.look_at_from_position(h + Vector3(sin(c), 0.12, cos(c)) * float(v[3]), h)
		e.bakis = k if v.size() > 5 else null
		for q in int(float(v[1]) * 60.0):
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(a[0].path_join("e_%02d.jpg" % (i - 1)), 0.93)
	get_tree().quit()
