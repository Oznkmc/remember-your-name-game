extends Node
## Daire ve banyo kapısı: oyuncu nerede dursa da açılır kapanır, onu duvara ya da kanada sıkıştırmaz.
func _ready() -> void:
	Oyun.test_modu = true
	Engine.time_scale = 3.0
	var s: Daire = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	await get_tree().create_timer(2.0).timeout
	var k := s._koridor
	var o := s.oyuncu
	var hata := 0
	k.banyo.acildi = true
	# kapı düzlemine göre: yana kayma, odanın içine derinlik (eksi: koridor)
	var yerler := [Vector2(0.0, 0.4), Vector2(-0.3, 0.45), Vector2(0.2, 0.7), Vector2(-0.45, 0.8), Vector2(0.0, 1.1), Vector2(0.1, 0.95), Vector2(0.35, 0.8), Vector2(-0.15, 0.1), Vector2(-0.05, -0.1), Vector2(0.0, -0.6), Vector2(0.1, -0.35)]
	for w: Array in [["daire", k.ev, 0.9, k.kapi], ["banyo", k.banyo.kn, OrtakBanyo.KX, k.banyo.kapi]]:
		var n: SerbestKanat = w[1]
		for ac: bool in [true, false]:
			for y: Vector2 in yerler:
				if ac and absf(y.y) < 0.32:
					continue # kapalı kapının içinde durulmaz
				n.oynuyor = false
				n.hedef = 0.0 if ac else n.acik_aci
				n.kanat.rotation_degrees.y = n.hedef * n.yon
				k.banyo.acik = k.banyo.kn.acik()
				var p := Vector3(w[2] + y.x, 0, n.kanat.global_position.z + y.y * n.ic)
				o.position = p
				o.yonel(37.0)
				await get_tree().physics_frame
				await get_tree().process_frame
				await get_tree().process_frame
				(w[3] as Callable).call()
				var t := 0.0
				var kilit := false
				while n.oynuyor and t < 6.0:
					await get_tree().process_frame
					t += get_process_delta_time()
					kilit = kilit or o.kilitli or o._bak != null or k.mesgul
				var iyi := not n.oynuyor and n.acik() == ac and not kilit and absf(o._yaw - deg_to_rad(37.0)) < 0.001 and n.bosluk(absf(n.kanat.rotation_degrees.y)) > -0.02 and absf(o.position.y) < 0.05
				iyi = iyi and (n._derin() > 0.0) == (y.y > -0.05) and Vector2(o.position.x - p.x, o.position.z - p.z).length() < 0.9
				hata += 0 if iyi else 1
				print("%s%s %s %s -> %s, %.1f sn" % ["" if iyi else "HATA ", w[0], "aç" if ac else "kapat", p.snappedf(0.01), o.position.snappedf(0.01), t])
	print("SONUÇ kapı: %s, hata %d" % ["TAMAM" if hata == 0 else "BAŞARISIZ", hata])
	get_tree().quit(mini(hata, 1))
