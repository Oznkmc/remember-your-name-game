extends SceneTree
## araclar/gercek_yuz.py çıktısını (yuz_<ad>.glb) ifadeleriyle birlikte modeller/deniz/yuz/<yüz>/<parça>.res yapar.

func _init() -> void:
	for yol in OS.get_cmdline_user_args():
		var belge := GLTFDocument.new()
		var durum := GLTFState.new()
		if belge.append_from_file(yol, durum) != OK:
			push_error("GLB okunamadı: %s" % yol)
			quit(1)
			return
		var kls := "res://modeller/deniz/yuz/%s" % yol.get_file().get_basename().trim_prefix("yuz_")
		DirAccess.make_dir_recursive_absolute(kls)
		var top := 0
		for gm: GLTFMesh in durum.get_meshes():
			var im: ImporterMesh = gm.mesh
			var yeni := ImporterMesh.new()
			var mor: Array[Array] = []
			for i in im.get_blend_shape_count():
				yeni.add_blend_shape(im.get_blend_shape_name(i))
				mor.append(im.get_surface_blend_shape_arrays(0, i))
			yeni.set_blend_shape_mode(im.get_blend_shape_mode())
			var a := im.get_surface_arrays(0)
			yeni.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, mor, {}, null, String(gm.original_name))
			if a[Mesh.ARRAY_INDEX].size() > 3000:
				yeni.generate_lods(25.0, 60.0, [])
			var m := yeni.get_mesh()
			top += a[Mesh.ARRAY_INDEX].size() / 3
			ResourceSaver.save(m, "%s/%s.res" % [kls, gm.original_name], ResourceSaver.FLAG_COMPRESS)
		print(yol.get_file(), " ", durum.get_meshes().size(), " parça, ", top, " üçgen")
	quit()
