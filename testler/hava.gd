extends Node
## Hava döngüsü: yağmurla kar hiçbir karede birlikte düşmemeli, ikisi de sırası gelince yağmalı.
func _ready() -> void:
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_hava.json"
	Oyun.bayrak["pansiyon_goruldu"] = true
	Oyun.mekan = "pansiyon"
	add_child(load("res://sahneler/pansiyon.tscn").instantiate())
	Oyun.hava_kur("kar")
	var son := {"kar": -99.0, "yagmur": -99.0}   # her türün son tanesinin yere indiği an
	var gorulen := {}
	var hata := 0
	var t := 0.0
	var donus := 0
	var once := "kar"
	for tur in 4000:
		await get_tree().process_frame
		Oyun._hava_isle(0.5)
		t += 0.5
		for n in get_tree().get_nodes_in_group("hava"):
			if n is GPUParticles3D and n.emitting and n.visible:
				var y: String = n.get_meta("yagis")
				son[y] = maxf(son[y], t + n.lifetime)
				gorulen[y] = true
				var o := "kar" if y == "yagmur" else "yagmur"
				if t < son[o]:
					hata += 1
		if Oyun.hava != once:
			once = Oyun.hava
			donus += 1
			if Oyun.kosul("hava:" + once) != true or Oyun.kosul("!hava:" + once):
				hata += 1
			if (Ses._hava_db("yagmur_ic_dongu") > -60.0) != (once == "yagmur"):
				hata += 1
	print("SONUÇ hava: %s | %d dönüş, %s, hata %d" % ["TAMAM" if hata == 0 and donus >= 5 and gorulen.size() == 2 else "BAŞARISIZ", donus, gorulen.keys(), hata])
	get_tree().quit(mini(hata, 1))
