extends Node
## Dairenin dolaylı ışık haritasını bir kez hesaplayıp dosyaya yazar.
func _ready() -> void:
	if FileAccess.file_exists(Daire.GI_YOLU):
		DirAccess.remove_absolute(Daire.GI_YOLU)
	var s: Daire = load("res://sahneler/daire_deneme.tscn").instantiate()
	s.anlati = false
	add_child(s)
	for i in 5:
		await get_tree().process_frame
	print("kaydedildi: ", ResourceSaver.save(s.gi.data, Daire.GI_YOLU, ResourceSaver.FLAG_COMPRESS) == OK, " TAMAM")
	get_tree().quit()
