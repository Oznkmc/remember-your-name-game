extends SceneTree
## Python aracının ürettiği yoğun modelleri sadeleştirip parça parça .res olarak kaydeder.

const ORANLAR := {"yuz": 0.42, "goz": 1.0, "kas": 0.4, "sac": 0.3, "sakal": 0.3, "eller": 0.45, "aksesuar": 0.35, "kiyafet": 0.2, "kafa": 0.16, "esya": 0.2}

func _init() -> void:
	for yol in OS.get_cmdline_user_args():
		if not _pisir(yol):
			quit(1)
			return
	quit()

func _pisir(yol: String) -> bool:
	var belge := GLTFDocument.new()
	var durum := GLTFState.new()
	if belge.append_from_file(yol, durum) != OK:
		push_error("GLB okunamadı: %s" % yol)
		return false
	var toplam := 0
	for gm: GLTFMesh in durum.get_meshes():
		var ad := String(gm.original_name)
		var im: ImporterMesh = gm.mesh
		var oran: float = ORANLAR[ad.get_slice("_", 0)]
		var diziler := im.get_surface_arrays(0)
		var rol := im.get_surface_material(0).resource_name
		var n: int = diziler[Mesh.ARRAY_INDEX].size()
		if oran < 1.0:
			im.generate_lods(25.0, 60.0, [])
			var iyi: PackedInt32Array = diziler[Mesh.ARRAY_INDEX]
			for i in im.get_surface_lod_count(0):
				var aday := im.get_surface_lod_indices(0, i)
				if absf(aday.size() - n * oran) < absf(iyi.size() - n * oran):
					iyi = aday
			diziler[Mesh.ARRAY_INDEX] = iyi
		diziler[Mesh.ARRAY_TANGENT] = null
		diziler = _sikistir(diziler)
		toplam += diziler[Mesh.ARRAY_INDEX].size() / 3
		var yeni := ImporterMesh.new()
		yeni.add_surface(Mesh.PRIMITIVE_TRIANGLES, diziler, [], {}, null, rol)
		yeni.generate_lods(25.0, 60.0, [])
		var am := yeni.get_mesh()
		am.resource_name = ad
		am.set_meta("rol", rol)
		ResourceSaver.save(am, "res://modeller/parcalar/%s.res" % ad, ResourceSaver.FLAG_COMPRESS)
	print(yol.get_file(), ": ", toplam, " üçgen")
	return true

func _sikistir(d: Array) -> Array:
	var eski: PackedInt32Array = d[Mesh.ARRAY_INDEX]
	var harita := {}
	var sira := PackedInt32Array()
	var yeni_ix := PackedInt32Array()
	yeni_ix.resize(eski.size())
	for i in eski.size():
		var k := eski[i]
		var y: int = harita.get(k, -1)
		if y < 0:
			y = sira.size()
			harita[k] = y
			sira.append(k)
		yeni_ix[i] = y
	var c := []
	c.resize(Mesh.ARRAY_MAX)
	for a in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
		if d[a] == null:
			continue
		var kat := 4 if a in [Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS] else 1
		var h = d[a].duplicate()
		h.resize(sira.size() * kat)
		for i in sira.size():
			for j in kat:
				h[i * kat + j] = d[a][sira[i] * kat + j]
		c[a] = h
	c[Mesh.ARRAY_INDEX] = yeni_ix
	return c
