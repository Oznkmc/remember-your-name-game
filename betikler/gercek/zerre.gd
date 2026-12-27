class_name Zerre
extends RefCounted
## Gerçekçi dairenin toz ve duman parçacıkları.

static func yap(eb: Node3D, yer: Vector3, o: Dictionary) -> GPUParticles3D:
	var p := ParticleProcessMaterial.new()
	var kutu: Vector3 = o.get("kutu", Vector3.ZERO)
	if kutu != Vector3.ZERO:
		p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		p.emission_box_extents = kutu
	p.direction = o.get("yon", Vector3.UP)
	p.spread = o.get("yayil", 10.0)
	var h: float = o.get("hiz", 0.1)
	p.initial_velocity_min = h * 0.6
	p.initial_velocity_max = h * 1.3
	p.gravity = o.get("cekim", Vector3.ZERO)
	p.damping_min = o.get("fren", 0.0) * 0.7
	p.damping_max = o.get("fren", 0.0) * 1.3
	p.angle_min = -180
	p.angle_max = 180
	p.scale_min = 0.6
	p.scale_max = 1.4
	var tr: float = o.get("girdap", 0.0)
	if tr > 0.0:
		p.turbulence_enabled = true
		p.turbulence_noise_strength = tr
		p.turbulence_noise_scale = o.get("girdap_olcek", 2.0)
		p.turbulence_influence_min = 0.05
		p.turbulence_influence_max = 0.14
	var e := Curve.new()
	e.max_value = 1.0
	e.add_point(Vector2(0, o.get("bas", 1.0)))
	e.add_point(Vector2(1, 1.0))
	var et := CurveTexture.new()
	et.curve = e
	p.scale_curve = et
	var renk: Color = o.get("renk", Color(1, 1, 1, 0.3))
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, o.get("dogus", 0.15), 1.0])
	g.colors = PackedColorArray([Color(renk, 0.0), renk, Color(renk, 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = g
	p.color_ramp = gt
	var q := QuadMesh.new()
	q.size = Vector2.ONE * float(o.get("boy", 0.01))
	var m := ShaderMaterial.new()
	m.shader = preload("res://golgelendirici/duman_gercek.gdshader") if o.get("duz", false) else preload("res://golgelendirici/toz_gercek.gdshader")
	if o.get("nefes", false):
		m.shader = preload("res://golgelendirici/nefes_duman.gdshader")
	m.set_shader_parameter("gurultu", preload("res://gorsel/gurultu.png"))
	for k: String in ["isik", "bulut", "yakin_a", "yakin_b"]:
		if o.has(k):
			m.set_shader_parameter(k, o[k])
	q.material = m
	var n := GPUParticles3D.new()
	n.process_material = p
	n.draw_pass_1 = q
	n.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD
	n.amount = o.get("adet", 20)
	n.lifetime = o.get("omur", 3.0)
	n.randomness = 0.4
	n.explosiveness = o.get("patlama", 0.0)
	n.one_shot = o.get("tek", false)
	n.emitting = o.get("acik", true)
	n.preprocess = n.lifetime if o.get("onceden", false) else 0.0
	n.position = yer
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var u: float = o.get("alan", 1.5)
	n.visibility_aabb = AABB(Vector3.ONE * -u, Vector3.ONE * u * 2.0)
	eb.add_child(n)
	return n
