extends Node
## Tuşlara basarak yürür: üçüncü kattan sokağa iner, sokaktan yeniden çıkar. Takılırsa yerini söyler.
var _hata := 0
func _ready() -> void:
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_merdiven.json"
	Oyun.sifirla()
	for b: String in ["pansiyon_goruldu", "dava_alindi"]:
		Oyun.bayrak[b] = true
	Oyun.mekan = "pansiyon"
	var s: Pansiyon = load("res://sahneler/pansiyon.tscn").instantiate()
	add_child(s)
	for i in 6:
		await get_tree().physics_frame
	var o: Oyuncu = s.oyuncu
	o.position = Vector3(-5.6, 9.62, 1.9)
	var yol: Array[Vector3] = []
	for n in [3, 2, 1]:
		var y: float = n * 3.2
		yol.append_array([Vector3(-7.8, y, 2.0), Vector3(-7.8, y - 1.6, -1.9), Vector3(-9.1, y - 1.6, -1.9), Vector3(-9.1, y - 3.2, 2.0)])
	yol.append_array([Vector3(-6.3, 0, 2.0), Vector3(-2.0, 0, 1.2), Vector3(1.2, 0, -1.0), Vector3(1.2, 0, -4.2), Vector3(1.2, 0, -7.4)])
	var geri := yol.duplicate()
	geri.reverse()
	geri.append(Vector3(-5.6, 9.6, 1.9))
	Engine.time_scale = 4.0
	Engine.physics_ticks_per_second = 240
	await _yuru(o, yol, "iniş")
	await _yuru(o, geri, "çıkış")
	Input.action_release("ileri")
	print("SONUÇ merdiven: ", "TAMAM" if _hata == 0 else "BAŞARISIZ")
	get_tree().quit(mini(_hata, 1))

func _yuru(o: Oyuncu, yol: Array, ad: String) -> void:
	for h: Vector3 in yol:
		var n := 0
		while Vector2(o.position.x - h.x, o.position.z - h.z).length() > 0.22 and n < 2400:
			var f := h - o.position
			o.yonel(rad_to_deg(atan2(-f.x, -f.z)))
			Input.action_press("ileri")
			n += 1
			await get_tree().physics_frame
		if n >= 2400 or absf(o.position.y - h.y) > 0.25:
			_hata += 1
			printerr("BAŞARISIZ %s: hedef %s, durduğu yer %s" % [ad, h, o.position])
			o.position = h + Vector3(0, 0.05, 0)
	print("%s bitti, yer %s" % [ad, o.position])
