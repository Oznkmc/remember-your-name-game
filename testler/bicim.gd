extends Node
## İşlemcide üretilen biçimler motorunkiyle aynı yöne mi bakıyor, aynı hacmi mi kaplıyor?
func _hacim(v: PackedVector3Array, s: PackedInt32Array) -> float:
	var h := 0.0
	for i in range(0, s.size(), 3):
		h += v[s[i]].dot(v[s[i + 1]].cross(v[s[i + 2]])) / 6.0
	return h
func _ready() -> void:
	var hata := 0
	var c := CylinderMesh.new()
	c.bottom_radius = 0.4; c.top_radius = 0.15; c.height = 1.3; c.radial_segments = 20; c.rings = 1
	var k := CapsuleMesh.new()
	k.radius = 0.2; k.height = 1.7; k.radial_segments = 10; k.rings = 3
	var b := BoxMesh.new(); b.size = Vector3(1, 2, 3)
	var q := SphereMesh.new(); q.radius = 0.3; q.height = 0.4; q.radial_segments = 20; q.rings = 10
	for m: Mesh in [c, k, b, q]:
		var d := Mekan._bicim_dizi(m)
		var o := Mekan._bicim_oku(m)
		var a := _hacim(Transform3D(Basis.from_scale(d[3]), Vector3.ZERO) * (d[0] as PackedVector3Array), d[2])
		var g := _hacim(o[0], o[2])
		var ters := 0
		for i in range(0, (d[2] as PackedInt32Array).size(), 3): # ön yüz saat yönünde: çarpım normale ters
			var p: PackedInt32Array = d[2]
			var x := (d[0][p[i + 1]] - d[0][p[i]] as Vector3).cross(d[0][p[i + 2]] - d[0][p[i]])
			if x.length() > 1e-7 and x.dot(d[1][p[i]]) > 0.0:
				ters += 1
		var ok := absf(a - g) < absf(g) * 0.04 and ters == 0
		hata += 0 if ok else 1
		print("%s: hacim %.4f / %.4f, ters yüz %d %s" % [m.get_class(), a, g, ters, "" if ok else "HATA"])
	print("SONUÇ biçim: ", "TAMAM" if hata == 0 else "HATA")
	get_tree().quit(mini(hata, 1))
