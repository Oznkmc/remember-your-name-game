extends Node
## Daireyi oyuncunun açtığı gibi açar: giriş sesi, bütün etkileşimler, hava değişimi, kayda dokunmama.
func _ready() -> void:
	Oyun.test_modu = true
	var asil := FileAccess.get_file_as_string("user://kayit.json")
	var s: Daire = load("res://sahneler/daire_deneme.tscn").instantiate()
	add_child(s)
	var hata := 0
	var gecti := 0.0
	var duyuldu := false
	while gecti < 6.0:
		duyuldu = duyuldu or Arayuz.soz()
		await get_tree().create_timer(0.1).timeout
		gecti += 0.1
	if not duyuldu:
		hata += 1
		print("HATA giriş sesi başlamadı")
	for e: String in s.etkilesimler:
		var n: Dictionary = Oyun.bolum["dugumler"].get(e, {})
		var x: Etkilesim = s.etkilesimler[e]
		if (n.is_empty() and not x.yap.is_valid()) or (x.acik() == (e in Kullanim.BUZ_IC) and x.kosul == null): # içindekiler yalnız dolap açıkken alınır
			hata += 1
			print("HATA düğüm yok ya da kapalı ", e)
	for h: String in ["yagmur", "kar", "yagmur"]:
		Oyun.hava_kur(h)
		await get_tree().create_timer(0.5).timeout
		var yagan := {}
		for g in get_tree().get_nodes_in_group("hava"):
			if g is GPUParticles3D and g.has_meta("yagis") and g.emitting:
				yagan[g.get_meta("yagis")] = true
		print(h, " -> ", yagan.keys())
		if yagan.size() > 1:
			hata += 1
	if FileAccess.get_file_as_string("user://kayit.json") != asil or FileAccess.file_exists("user://daire_deneme.json"):
		hata += 1
		print("HATA kayda dokundu")
	s.queue_free()
	await get_tree().process_frame
	if Oyun.kayit_yolu != "user://kayit.json":
		hata += 1
	print("SONUÇ daire: ", "TAMAM" if hata == 0 else "BAŞARISIZ %d" % hata)
	get_tree().quit()
