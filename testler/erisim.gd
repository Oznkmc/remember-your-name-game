extends Node3D
## Her mekânda başlangıçtan yürüyerek varılan yerleri bulur; her etkileşimin oradan bakılıp kullanılabildiğini sınar.
func _ready() -> void:
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_erisim.json"
	var hata := 0
	for t: Array in [["buro", []], ["buro", ["dava_alindi"]], ["ev", []], ["atolye", []], ["klinik", []], ["atolye", ["gece"]], ["pansiyon", ["dava_alindi", "igne_basla"]], ["daire", []]]:
		Oyun.sifirla()
		for b: String in t[1] + ["pansiyon_goruldu", "ev_goruldu", "atolye_goruldu", "klinik_goruldu", "atolye_gece_goruldu"]:
			Oyun.bayrak[b] = true
		var s: Mekan = load("res://sahneler/daire_deneme.tscn" if t[0] == "daire" else Oyun.SAHNELER[t[0]]).instantiate()
		add_child(s)
		for i in 8:
			await get_tree().physics_frame
		var uz := s.get_world_3d().direct_space_state
		var q := PhysicsShapeQueryParameters3D.new()
		var c := CapsuleShape3D.new()
		c.radius = 0.27
		c.height = 1.5
		q.shape = c
		q.collision_mask = 1
		# kare: x, z ve ayak yüksekliği (santim); basamak ve rampada yükseklik ışınla bulunur
		var zemin := func(x: float, y: float, z: float) -> float:
			var r := uz.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, y + 0.45, z), Vector3(x, y - 0.45, z), 1))
			return r["position"].y if r else -99.0
		var o := s.oyuncu.position
		var bas := Vector3i(roundi(o.x / 0.2), roundi(o.y * 100.0), roundi(o.z / 0.2))
		var gor := {Vector3i(bas.x, roundi(bas.y / 100.0), bas.z): bas.y}
		var sira: Array[Vector3i] = [bas]
		while not sira.is_empty() and gor.size() < 30000:
			var p: Vector3i = sira.pop_back()
			for y: Vector3i in [Vector3i.LEFT, Vector3i.RIGHT, Vector3i.FORWARD, Vector3i.BACK]:
				var yy: float = zemin.call((p.x + y.x) * 0.2, p.y * 0.01, (p.z + y.z) * 0.2)
				if yy < -50.0:
					continue
				var a := Vector3i(p.x + y.x, roundi(yy), p.z + y.z)
				if gor.has(a):
					continue
				q.transform.origin = Vector3(a.x * 0.2, yy + 0.98, a.z * 0.2)
				if uz.intersect_shape(q, 1).is_empty():
					gor[a] = roundi(yy * 100.0)
					sira.append(Vector3i(a.x, gor[a], a.z))
		var ok := 0
		if s is Pansiyon: # katlar gizliyken etkileşimleri uykudadır; hepsini uyandır
			s.set_process(false)
			for k: Kat in s.katlar + [s.merdiven, s.sokak]:
				k.visible = true
			for i in 4:
				await get_tree().physics_frame
		if s.etkilesimler.has("d_buzdolabi"): # kavanoza dolap açıkken uzanılır
			(s.etkilesimler["d_buzdolabi"] as Etkilesim).kullan()
			await get_tree().create_timer(1.5).timeout
			await get_tree().physics_frame
		for d: String in s.etkilesimler:
			var e: Etkilesim = s.etkilesimler[d]
			if not Oyun.kosul(e.kosul): # görünmeyen kattaki de sayılır
				continue
			var boy: Vector3 = (e.get_child(0) as CollisionShape3D).shape.size
			var var_mi := false
			for p: Vector3i in gor:
				var g := Vector3(p.x * 0.2, gor[p] * 0.01 + 1.66, p.z * 0.2)
				if g.distance_to(e.global_position) > 2.6 + boy.length() * 0.5:
					continue
				for k: float in [0.0, 0.3, -0.3]:
					var h := e.global_position + Vector3(0, boy.y * k, 0)
					var r := PhysicsRayQueryParameters3D.create(g, g + (h - g).normalized() * 2.6, 3)
					var v := uz.intersect_ray(r)
					if v and v["collider"] == e:
						var_mi = true
				if var_mi:
					break
			if var_mi:
				ok += 1
			else:
				hata += 1
				printerr("ULAŞILMIYOR: %s / %s" % [t, d])
		print("%s: %d kare yürünebilir, %d etkileşim ulaşılır" % [t, gor.size(), ok])
		if gor.size() >= 30000:
			hata += 1
			printerr("DIŞARI SIZINTI: ", t)
		s.queue_free()
		await get_tree().process_frame
	print("SONUÇ erişim: ", "TAMAM" if hata == 0 else "%d HATA" % hata)
	get_tree().quit(mini(hata, 1))
