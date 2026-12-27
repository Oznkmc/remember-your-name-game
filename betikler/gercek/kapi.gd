class_name GercekKapi
## Pansiyonun eski kapıları: marangoz işi kanat (dikme, kayıt, pahlı ayna tahtası), profilli pervaz, kol takımı, kilitler.
## Kanat yerel x 0..EN, y 0..BOY; ön yüzü +z, kalınlığı ortalı. Pervaz açıklığın orta alt noktasına göre; +z odaya bakar.

const EN := 0.99
const BOY := 2.09
const KAL := 0.045
const AYNALAR := [[0.115, 0.23, 0.445, 0.83], [0.545, 0.23, 0.875, 0.83], [0.115, 1.09, 0.445, 1.87], [0.545, 1.09, 0.875, 1.87]]
## [içeri, yükseklik, çıkıntı, oyuk]
const KESIT := [[0.0, 0.0, 0.25, 0.0], [0.004, 0.0045, 1.0, 0.0], [0.011, 0.0045, 0.9, 0.0], [0.018, -0.003, 0.1, 0.5], [0.024, -0.011, 0.0, 1.0], [0.032, -0.011, 0.0, 0.9], [0.040, -0.0105, 0.0, 0.25], [0.082, -0.003, 0.7, 0.0], [0.090, -0.003, 0.15, 0.0]]
const PERVAZ := [[0.0, 0.0], [0.0, 0.020], [0.005, 0.027], [0.015, 0.027], [0.021, 0.020], [0.066, 0.023], [0.074, 0.033], [0.086, 0.039], [0.102, 0.039], [0.110, 0.031], [0.110, 0.0]]

static var _mz: ShaderMaterial

static func mz() -> ShaderMaterial:
	if _mz == null:
		_mz = ShaderMaterial.new()
		_mz.shader = load("res://golgelendirici/kapi_gercek.gdshader")
		_mz.set_shader_parameter("gurultu", load("res://gorsel/gurultu.png"))
	return _mz

## r: [ön boya, arka boya, alt kat]; hal: tohum, aşınma, kolun x'i, zorlanmış
static func boya(n: MeshInstance3D, r: Array, hal: Vector4) -> void:
	for i in 3:
		var c := Color(r[i]).srgb_to_linear()
		n.set_instance_shader_parameter(["boya_on", "boya_ic", "alt_boya"][i], Vector3(c.r, c.g, c.b))
	n.set_instance_shader_parameter("hal", hal)

static func _dort(s: SurfaceTool, p: Array, r: Array) -> void: # p: saat yönünün tersine dört köşe
	var n: Vector3 = (p[2] - p[0]).cross(p[1] - p[0])
	if n.length_squared() < 1e-14:
		n = (p[3] - p[0]).cross(p[2] - p[0])
	n = -n.normalized()
	for i: int in [0, 2, 1, 0, 3, 2]:
		s.set_normal(n)
		s.set_color(r[i])
		s.add_vertex(p[i])

static func _kut(s: SurfaceTool, a: Vector3, b: Vector3, r: Color) -> void:
	var k := func(i: int) -> Vector3: return Vector3(b.x if i & 1 else a.x, b.y if i & 2 else a.y, b.z if i & 4 else a.z)
	for q: Array in [[4, 5, 7, 6], [1, 0, 2, 3], [5, 1, 3, 7], [0, 4, 6, 2], [6, 7, 3, 2], [0, 1, 5, 4]]:
		_dort(s, [k.call(q[0]), k.call(q[1]), k.call(q[2]), k.call(q[3])], [r, r, r, r])

static func kanat_ag(aynalar: Array = AYNALAR, delik := Rect2()) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dik := Color(0, 0, 0)
	var yat := Color(0, 0, 1)
	for yz: float in [1.0, -1.0]:
		var z := KAL * 0.5
		var d := func(x0: float, y0: float, x1: float, y1: float, r: Color) -> void:
			if x1 - x0 < 0.001 or y1 - y0 < 0.001:
				return
			var p := [Vector3(x0, y0, yz * z), Vector3(x1, y0, yz * z), Vector3(x1, y1, yz * z), Vector3(x0, y1, yz * z)]
			if yz < 0.0:
				p.reverse()
			_dort(s, p, [r, r, r, r])
		# yatay kuşaklar: aynaların ve camın bıraktığı yerler
		var hep := aynalar.duplicate()
		if delik.size.x > 0.0:
			hep.append([delik.position.x, delik.position.y, delik.end.x, delik.end.y])
		var ys := [0.0, BOY]
		for q: Array in hep:
			for i: int in [1, 3]:
				if q[i] not in ys:
					ys.append(q[i])
		ys.sort()
		var sol: float = hep[0][0]
		var sag: float = hep[-1][2]
		d.call(0.0, 0.0, sol, BOY, dik)
		d.call(sag, 0.0, EN, BOY, dik)
		for i in ys.size() - 1:
			var y0: float = ys[i]
			var y1: float = ys[i + 1]
			var x := sol
			var bos := true
			for q: Array in hep:
				if q[1] < y0 + 0.001 and q[3] > y1 - 0.001:
					d.call(x, y0, q[0], y1, dik)
					x = q[2]
					bos = false
			d.call(x, y0, sag, y1, yat if bos else dik)
		for q: Array in aynalar:
			_ayna(s, q, z, yz)
	# kalınlık
	var h := KAL * 0.5
	_dort(s, [Vector3(EN, 0, h), Vector3(EN, 0, -h), Vector3(EN, BOY, -h), Vector3(EN, BOY, h)], [dik, dik, dik, dik])
	_dort(s, [Vector3(0, 0, -h), Vector3(0, 0, h), Vector3(0, BOY, h), Vector3(0, BOY, -h)], [dik, dik, dik, dik])
	_dort(s, [Vector3(0, BOY, h), Vector3(EN, BOY, h), Vector3(EN, BOY, -h), Vector3(0, BOY, -h)], [yat, yat, yat, yat])
	if delik.size.x > 0.0: # camın yuvası ve çıtası
		var a := delik.position
		var b := delik.end
		var r := Color(0.8, 0.1, 0)
		for z: float in [-1.0, 1.0]:
			var z0 := minf(z * 0.008, z * 0.029)
			var z1 := maxf(z * 0.008, z * 0.029)
			_kut(s, Vector3(a.x - 0.004, a.y, z0), Vector3(a.x + 0.018, b.y, z1), r)
			_kut(s, Vector3(b.x - 0.018, a.y, z0), Vector3(b.x + 0.004, b.y, z1), r)
			_kut(s, Vector3(a.x, a.y - 0.004, z0), Vector3(b.x, a.y + 0.018, z1), Color(0.8, 0.1, 1))
			_kut(s, Vector3(a.x, b.y - 0.018, z0), Vector3(b.x, b.y + 0.004, z1), Color(0.8, 0.1, 1))
	return s.commit()

static func _ayna(s: SurfaceTool, q: Array, z: float, yz: float) -> void:
	var kose := func(k: Array) -> Array:
		var i: float = k[0]
		var zz: float = yz * (z + k[1])
		return [Vector3(q[0] + i, q[1] + i, zz), Vector3(q[2] - i, q[1] + i, zz), Vector3(q[2] - i, q[3] - i, zz), Vector3(q[0] + i, q[3] - i, zz)]
	for j in KESIT.size() - 1:
		var a: Array = kose.call(KESIT[j])
		var b: Array = kose.call(KESIT[j + 1])
		for i in 4:
			var m := (i + 1) % 4
			var yt := 1.0 if i % 2 == 0 else 0.0
			var ra := Color(KESIT[j][2], KESIT[j][3], yt if j < 5 else 0.0)
			var rb := Color(KESIT[j + 1][2], KESIT[j + 1][3], yt if j < 5 else 0.0)
			var p := [a[i], a[m], b[m], b[i]]
			var r := [ra, ra, rb, rb]
			if yz < 0.0:
				p.reverse()
				r.reverse()
			_dort(s, p, r)
	var o: Array = kose.call(KESIT[-1])
	if yz < 0.0:
		o.reverse()
	var c := Color(0, 0, 0)
	_dort(s, o, [c, c, c, c])

## Pervaz, kasanın içi (derinlik kadar geriye), dip takozları ve eşik.
static func pervaz_ag(derin := 0.06, esik := true, en := 1.0, boy := 2.1) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y := en * 0.5
	for j in PERVAZ.size() - 1:
		var a: Array = PERVAZ[j]
		var b: Array = PERVAZ[j + 1]
		var r := func(q: Array, yt: float) -> Color: return Color(smoothstep(0.024, 0.030, q[1]) * 0.8, 1.0 if absf(q[0] - 0.021) < 0.001 else 0.0, yt)
		var a0: Color = r.call(a, 0.0)
		var b0: Color = r.call(b, 0.0)
		var a1: Color = r.call(a, 1.0)
		var b1: Color = r.call(b, 1.0)
		_dort(s, [Vector3(-y - b[0], 0, b[1]), Vector3(-y - a[0], 0, a[1]), Vector3(-y - a[0], boy + a[0], a[1]), Vector3(-y - b[0], boy + b[0], b[1])], [b0, a0, a0, b0])
		_dort(s, [Vector3(y + a[0], 0, a[1]), Vector3(y + b[0], 0, b[1]), Vector3(y + b[0], boy + b[0], b[1]), Vector3(y + a[0], boy + a[0], a[1])], [a0, b0, b0, a0])
		_dort(s, [Vector3(-y - a[0], boy + a[0], a[1]), Vector3(y + a[0], boy + a[0], a[1]), Vector3(y + b[0], boy + b[0], b[1]), Vector3(-y - b[0], boy + b[0], b[1])], [a1, a1, b1, b1])
	var c := Color(0, 0.15, 0)
	for x: float in [-1.0, 1.0]:
		_kut(s, Vector3(minf(x * (y - 0.004), x * (y + 0.01)), 0, -derin), Vector3(maxf(x * (y - 0.004), x * (y + 0.01)), boy, 0.010), c)
		_kut(s, Vector3(x * (y + 0.056) - 0.060, 0, 0), Vector3(x * (y + 0.056) + 0.060, 0.19, 0.044), Color(0.35, 0, 0))
	_kut(s, Vector3(-y, boy - 0.004, -derin), Vector3(y, boy + 0.01, 0.010), c)
	if esik:
		_kut(s, Vector3(-y, 0, -derin), Vector3(y, 0.014, 0.030), Color(0.9, 0, 1))
	return s.commit()

## Ham tahta parçası (yama, kapak).
static func tahta(d: Daire, g: Node3D, b: Vector3, yer: Vector3, tohum: float, don := Vector3.ZERO, yatay := true) -> void:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	_kut(s, -b * 0.5, b * 0.5, Color(0, 0, 1.0 if yatay else 0.0))
	var n := d.koy(s.commit(), yer, mz(), g, don)
	n.set_meta("ayri", true)
	boya(n, ["7d6140", "7d6140", "7d6140"], Vector4(tohum, 0.7, -9.0, 0.0))

# --- madeni eşya
## Uzun aynalı kol takımı. yon: kolun uzandığı taraf (±1), yz: yüz (±1), egik: yayı gevşemiş kolun sarkması.
static func kol(d: Daire, g: Node3D, x: float, yon: float, yz: float, egik := 0.0) -> void:
	var pr := d.madde("a8895a", 0.42, 0.62, 0.0, 9.0)
	var ko := d.madde("5b482f", 0.66, 0.4, 0.0, 9.0)
	var si := d.madde("060505", 0.95)
	var z := yz * KAL * 0.5
	d.blok(Vector3(0.042, 0.190, 0.004), Vector3(x, 0.985, z + yz * 0.002), ko, false, g)
	d.blok(Vector3(0.034, 0.182, 0.004), Vector3(x, 0.985, z + yz * 0.0038), pr, false, g)
	for y: float in [0.890, 1.080]:
		d.boru(0.021, 0.004, Vector3(x, y, z + yz * 0.002), ko, g, Vector3(90, 0, 0))
		d.boru(0.017, 0.004, Vector3(x, y, z + yz * 0.0038), pr, g, Vector3(90, 0, 0))
		d.koy(d._top(0.0042), Vector3(x, y, z + yz * 0.005), ko, g).scale.z = 0.6
	d.boru(0.0052, 0.002, Vector3(x, 0.936, z + yz * 0.0052), si, g, Vector3(90, 0, 0))
	d.blok(Vector3(0.0044, 0.017, 0.002), Vector3(x, 0.927, z + yz * 0.0052), si, false, g)
	d.koy(d.torna([[0.0, 0.0], [0.016, 0.0], [0.016, 0.004], [0.010, 0.009], [0.0085, 0.030], [0.011, 0.036], [0.011, 0.052], [0.0, 0.055]], 20), Vector3(x, 1.035, z + yz * 0.004), pr, g, Vector3(90 * yz, 0, 0))
	var k := d.grup(Vector3(x, 1.035, z + yz * 0.048), Vector3(0, 0, -yon * egik), g)
	var s := SurfaceTool.new() # kol: ortada kalınlaşan, ucu kıvrık
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var N := 18
	for i in N + 1:
		var t := i / float(N)
		var m := Vector3(yon * 0.118 * t, 0.007 * sin(t * PI * 1.1) - 0.010 * smoothstep(0.78, 1.0, t), -yz * 0.012 * smoothstep(0.80, 1.0, t))
		var r := (0.0070 + 0.0032 * sin(t * PI)) * (1.0 - 0.9 * smoothstep(0.965, 1.0, t))
		for j in 13:
			var a := TAU * j / 12.0
			s.add_vertex(m + Vector3(0, cos(a) * r * 1.15, sin(a) * r * 0.85))
	for i in N:
		for j in 12:
			var a := i * 13 + j
			for q: int in ([a, a + 1, a + 13, a + 1, a + 14, a + 13] if yon > 0.0 else [a, a + 13, a + 1, a + 1, a + 13, a + 14]):
				s.add_index(q)
	s.generate_normals()
	d.koy(s.commit(), Vector3.ZERO, pr, k)

## Sonradan takılmış silindir kilidin göbeği.
static func gobek(d: Daire, g: Node3D, x: float, y: float, yz: float) -> void:
	var z := yz * KAL * 0.5
	var pr := d.madde("a8895a", 0.42, 0.62, 0.0, 9.0)
	d.koy(d.torna([[0.0, 0.0], [0.024, 0.0], [0.023, 0.004], [0.017, 0.007], [0.0, 0.007]], 24), Vector3(x, y, z), pr, g, Vector3(90 * yz, 0, 0))
	d.blok(Vector3(0.0022, 0.011, 0.001), Vector3(x, y, z + yz * 0.0072), d.madde("060505", 0.95), false, g, Vector3(0, 0, 8))

## Tekmelik: paslı saç levha.
static func tekmelik(d: Daire, g: Node3D, yz: float, h := 0.17) -> void:
	var sa := d.madde("75624f", 0.62, 0.40, 0.0, 5.0)
	var z := yz * (KAL * 0.5 + 0.0015)
	d.blok(Vector3(0.90, h, 0.0022), Vector3(EN * 0.5, 0.035 + h * 0.5, z), sa, false, g, Vector3(0, 0, 0.25))
	for i in 5:
		for y: float in [0.050, 0.020 + h]:
			d.koy(d._top(0.0045), Vector3(0.075 + i * 0.21, y, z + yz * 0.001), d.madde("2c2622", 0.7, 0.6), g).scale.z = 0.5

static func mentese(d: Daire, g: Node3D, x: float, yz: float) -> void:
	var de := d.madde("5c5044", 0.6, 0.45, 0.0, 8.0)
	for y: float in [0.22, 1.05, 1.86]:
		d.boru(0.0075, 0.095, Vector3(x, y, yz * (KAL * 0.5 + 0.006)), de, g)
		for s: float in [-1.0, 1.0]:
			d.koy(d._top(0.0078), Vector3(x, y + s * 0.049, yz * (KAL * 0.5 + 0.006)), de, g)

## Kapıyla birlikte dönen küçük parçaları maddesine göre tek parçada toplar.
static func birlestir(g: Node3D) -> void:
	var y := {}
	for n: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
		if n.material_override != null and not n.has_meta("ayri") and n.visible:
			y.get_or_add(n.material_override, []).append(n)
	for m: Material in y:
		if m == _mz:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for n: MeshInstance3D in y[m]:
			var t := n.transform
			var p := n.get_parent() as Node3D
			while p != g:
				t = p.transform * t
				p = p.get_parent() as Node3D
			st.append_from(n.mesh, 0, t)
			n.queue_free()
		var o := MeshInstance3D.new()
		o.mesh = st.commit()
		o.material_override = m
		g.add_child(o)
