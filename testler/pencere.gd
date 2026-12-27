extends Node
## Pencereye bakınca başın eğilip sokağı göstermesi: -- <klasör>
func _ready() -> void:
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_pencere.json"
	Oyun.bayrak["dava_alindi"] = true
	var b := Buro.new()
	add_child(b)
	await get_tree().create_timer(1.0).timeout
	var o := b.oyuncu
	o.kilitli = false
	o.position = Vector3(0.7, 0, -0.4)
	var once := o.position
	for e in b.find_children("*", "Etkilesim", true, false):
		if (e as Etkilesim).dugum == "b_pencere":
			e.kullan()
	await get_tree().create_timer(2.6).timeout
	print("göz ", o.kamera.global_position)
	var iyi := o.kamera.global_position.distance_to(Vector3(Buro.PX + 0.40, 1.50, -2.30)) < 0.05
	get_viewport().get_texture().get_image().save_jpg(OS.get_cmdline_user_args()[0].path_join("pencere.jpg"), 0.9)
	for i in 8:
		if Arayuz.diyalogda:
			var t := InputEventKey.new()
			t.keycode = KEY_SPACE
			t.physical_keycode = KEY_SPACE
			t.pressed = true
			Input.parse_input_event(t)
			await get_tree().create_timer(0.25).timeout
	await get_tree().create_timer(1.3).timeout
	iyi = iyi and not Arayuz.diyalogda and absf(o.kamera.position.z) < 0.02 and o.position.distance_to(once) < 0.05
	print("SONUÇ pencere: ", "TAMAM" if iyi else "BAŞARISIZ göz %s, beden %s -> %s" % [o.kamera.position, once, o.position])
	get_tree().quit()
