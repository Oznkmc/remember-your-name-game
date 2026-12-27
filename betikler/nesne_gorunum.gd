class_name NesneGorunum
extends SubViewportContainer
## Kanıtı elde çevirir gibi 3D inceleme.

var _vp := SubViewport.new()
var _kok := Node3D.new()
var _tut := false

func _init(model: String) -> void:
	stretch = true
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	_vp.msaa_3d = Viewport.MSAA_4X
	add_child(_vp)
	var ev := Environment.new()
	ev.background_mode = Environment.BG_COLOR
	ev.background_color = Color(0, 0, 0, 0)
	ev.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ev.ambient_light_color = Color("8d95ad")
	ev.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = ev
	_vp.add_child(we)
	var g := DirectionalLight3D.new()
	g.rotation_degrees = Vector3(-35, 40, 0)
	g.light_color = Color("ffe0b8")
	_vp.add_child(g)
	var k := Camera3D.new()
	k.position.z = 0.62
	k.fov = 38
	_vp.add_child(k)
	_vp.add_child(_kok)
	if model == "kese":
		_kese_kur()
	else:
		_filtre_kur()
	_kok.rotation_degrees = Vector3(8, -24, 0)

func _toon(renk: String) -> ShaderMaterial:
	var t := ShaderMaterial.new()
	t.shader = KarakterModeli.TOON
	t.set_shader_parameter("renk", Color(renk))
	var o := ShaderMaterial.new()
	o.shader = KarakterModeli.KONTUR
	o.set_shader_parameter("kalinlik", 2.5)
	t.next_pass = o
	return t

func _ag(m: Mesh, mz: Material, yer := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mz
	n.position = yer
	_kok.add_child(n)
	return n

func _kese_kur() -> void:
	for r in ["kese", "iplik"]:
		_ag(load(KarakterModeli.PARCALAR + "kafa_kese__%s.res" % r), _toon(Kisi.VARSAYILAN[r]), Vector3(0, -1.685, -0.012))
	var q := QuadMesh.new()
	q.size = Vector2(0.15, 0.15)
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://gorsel/ece_yuz.png")
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	_ag(q, m, Vector3(0, -0.007, 0.0795))

func _filtre_kur() -> void:
	var c := CylinderMesh.new()
	c.top_radius = 0.12
	c.bottom_radius = 0.12
	c.height = 0.05
	_ag(c, _toon("8d8c7e")).rotation_degrees.x = 90
	for i in 9:
		var b := BoxMesh.new()
		b.size = Vector3(0.012, sqrt(maxf(0.0, 0.0125 - pow((i - 4) * 0.024, 2))) * 2.0, 0.062)
		_ag(b, _toon("6e7470"), Vector3((i - 4) * 0.024, 0, 0))
	for i in 24:
		for s: float in [-1.0, 1.0]:
			var t := TorusMesh.new()
			t.inner_radius = 0.0045
			t.outer_radius = 0.0075
			t.rings = 12
			t.ring_segments = 6
			var a := TAU * i / 24.0
			var n := _ag(t, _toon("b5402e"), Vector3(sin(a + s * 0.045) * 0.119, cos(a + s * 0.045) * 0.119, 0.031))
			n.rotation_degrees.x = 90

func _gui_input(o: InputEvent) -> void:
	if o is InputEventMouseButton and o.button_index == MOUSE_BUTTON_LEFT:
		_tut = o.pressed
	elif o is InputEventMouseMotion and _tut:
		_kok.rotate_y(o.relative.x * 0.01)
		_kok.rotate_x(o.relative.y * 0.01)

func _process(d: float) -> void:
	if not _tut:
		_kok.rotate_y(d * 0.25)
