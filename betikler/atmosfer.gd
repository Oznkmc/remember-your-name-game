class_name Atmosfer
extends Node3D
## Oyunun ışığı: kül, sis ve iki ışık düzeni. Önizleme de oyun da bunu kullanır.

const ZEMIN := preload("res://golgelendirici/zemin.gdshader")
const KUL := preload("res://golgelendirici/kul.gdshader")

var _ortam := Environment.new()
var _gok := DirectionalLight3D.new()
var _lamba := SpotLight3D.new()
var _arka := OmniLight3D.new()
var _sokak := Node3D.new()
var _buro := Node3D.new()
var _kul := GPUParticles3D.new()

func _ready() -> void:
	_ortam.background_mode = Environment.BG_COLOR
	_ortam.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_ortam.fog_enabled = true
	_ortam.fog_mode = Environment.FOG_MODE_DEPTH
	_ortam.fog_depth_begin = 5.5
	_ortam.fog_depth_curve = 0.8
	_ortam.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_ortam.glow_enabled = true
	_ortam.glow_intensity = 0.5
	_ortam.glow_bloom = 0.05
	_ortam.adjustment_enabled = true
	_ortam.adjustment_saturation = 0.92
	var we := WorldEnvironment.new()
	we.environment = _ortam
	add_child(we)
	_gok.shadow_enabled = true
	_gok.shadow_normal_bias = 2.5
	_gok.directional_shadow_max_distance = 14.0
	_gok.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_lamba.shadow_enabled = true
	_lamba.shadow_normal_bias = 2.0
	_lamba.spot_range = 9.0
	_lamba.spot_angle = 38.0
	_lamba.position = Vector3(-1.9, 3.5, 1.9)
	_arka.omni_range = 5.0
	for i: Node3D in [_gok, _lamba, _arka, _sokak, _buro]:
		add_child(i)
	_lamba.look_at(Vector3(0, 1.1, 0))
	_sokagi_kur()
	_buroyu_kur()
	_kulu_kur()
	duzen("sokak")

func duzen(ad: String) -> void:
	var sokak := ad == "sokak"
	_sokak.visible = sokak
	_buro.visible = not sokak
	_kul.visible = sokak
	if sokak:
		_ortam.background_color = Color("474d57")
		_ortam.fog_light_color = Color("4a515b")
		_ortam.fog_density = 0.97
		_ortam.fog_depth_end = 34.0
		_ortam.ambient_light_color = Color("8a96b4")
		_ortam.ambient_light_energy = 0.5
		_gok.rotation_degrees = Vector3(-42, 55, 0)
		_gok.light_color = Color("c5d0e0")
		_gok.light_energy = 0.55
		_lamba.light_color = Color("ffc98a")
		_lamba.light_energy = 4.6
		_arka.position = Vector3(1.6, 2.2, -1.6)
		_arka.light_color = Color("7fa3c7")
		_arka.light_energy = 1.6
	else:
		_ortam.background_color = Color("120e0d")
		_ortam.fog_light_color = Color("1c1512")
		_ortam.fog_density = 0.5
		_ortam.fog_depth_end = 30.0
		_ortam.ambient_light_color = Color("6f6a86")
		_ortam.ambient_light_energy = 0.42
		_gok.rotation_degrees = Vector3(-25, 150, 0)
		_gok.light_color = Color("6d86b8")
		_gok.light_energy = 0.35
		_lamba.light_color = Color("ffb066")
		_lamba.light_energy = 7.5
		_arka.position = Vector3(1.5, 1.7, -1.3)
		_arka.light_color = Color("5f86c9")
		_arka.light_energy = 1.4

func _zemin_malz(renk: Color, duvar: bool, tas: Vector2, kul: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = ZEMIN
	m.set_shader_parameter("renk", renk)
	m.set_shader_parameter("duvar", duvar)
	m.set_shader_parameter("tas", tas)
	m.set_shader_parameter("kul_miktari", kul)
	return m

func _kutu(ebeveyn: Node3D, boy: Vector3, yer: Vector3, malz: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = boy
	m.mesh = b
	m.material_override = malz
	m.position = yer
	ebeveyn.add_child(m)
	return m

func _isikli(renk: Color, guc: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = renk * guc
	return m

func _sokagi_kur() -> void:
	_kutu(_sokak, Vector3(40, 0.2, 60), Vector3(0, -0.1, -15), _zemin_malz(Color("3c3f47"), false, Vector2(0.42, 0.26), 0.55))
	var duvar := _zemin_malz(Color("4b4e57"), true, Vector2(0.5, 0.22), 0.12)
	var pencere := _isikli(Color("e8a95a"), 1.0)
	var karanlik := _isikli(Color("23262d"), 1.0)
	var r := RandomNumberGenerator.new()
	r.seed = 3
	for yan: float in [-1.0, 1.0]:
		for i in 6:
			var h := r.randf_range(9.0, 20.0)
			var x := yan * r.randf_range(6.6, 7.6)
			var z := -4.0 - i * 5.2
			_kutu(_sokak, Vector3(5, h, 5.0), Vector3(x, h * 0.5, z), duvar)
			for kat in int(h / 2.6):
				for s in 2:
					var yanik := r.randf() < 0.13
					_kutu(_sokak, Vector3(0.08, 1.25, 0.8), Vector3(x - yan * 2.5, 2.2 + kat * 2.5, z - 1.1 + s * 2.2), pencere if yanik else karanlik)
	# sokak lambası, borular ve kubbenin kaburgaları
	var demir := _isikli(Color("1d1f25"), 1.0)
	_kutu(_sokak, Vector3(0.09, 4.4, 0.09), Vector3(-2.7, 2.2, -1.4), demir)
	_kutu(_sokak, Vector3(0.7, 0.07, 0.07), Vector3(-2.4, 4.35, -1.4), demir)
	_kutu(_sokak, Vector3(0.36, 0.1, 0.24), Vector3(-2.1, 4.27, -1.4), _isikli(Color("ffd59a"), 1.8))
	for i in 3:
		_kutu(_sokak, Vector3(11, 0.16, 0.16), Vector3(0, 6.0 + i * 1.6, -7.0 - i * 6.0), demir)

func _buroyu_kur() -> void:
	_kutu(_buro, Vector3(8, 0.2, 8), Vector3(0, -0.1, 0), _zemin_malz(Color("4a3527"), false, Vector2(1.6, 0.16), 0.0))
	_kutu(_buro, Vector3(8, 4, 0.2), Vector3(0, 2, -2.6), _zemin_malz(Color("46493f"), true, Vector2(0.62, 4.0), 0.0))
	var ahsap := _zemin_malz(Color("3b291e"), true, Vector2(2.0, 0.3), 0.0)
	var r := RandomNumberGenerator.new()
	r.seed = 9
	for raf in 5:
		_kutu(_buro, Vector3(2.1, 0.05, 0.34), Vector3(-2.0, 0.3 + raf * 0.48, -2.3), ahsap)
		var x := -3.0
		while x < -1.05 and raf < 4:
			var w := r.randf_range(0.03, 0.075)
			var h := r.randf_range(0.24, 0.38)
			if r.randf() > 0.14:
				var c: Color = [Color("5b3a2c"), Color("3f4a45"), Color("6d6250"), Color("2f3440"), Color("7a3b2e")][r.randi() % 5]
				_kutu(_buro, Vector3(w, h, 0.22), Vector3(x + w * 0.5, 0.33 + raf * 0.48 + h * 0.5, -2.3), _zemin_malz(c, true, Vector2(3, 3), 0.0))
			x += w + 0.006
	for x in [-3.08, -0.92]:
		_kutu(_buro, Vector3(0.06, 2.35, 0.36), Vector3(x, 1.17, -2.3), ahsap)
	# pencere: dışarıda soluk şehir ışığı, önünde jaluzi
	_kutu(_buro, Vector3(1.7, 1.5, 0.04), Vector3(1.75, 1.85, -2.48), _isikli(Color("6f7f96"), 0.8))
	for i in 11:
		var j := _kutu(_buro, Vector3(1.74, 0.09, 0.02), Vector3(1.75, 1.16 + i * 0.138, -2.40), ahsap)
		j.rotation_degrees.x = 28

func _kulu_kur() -> void:
	var p := ParticleProcessMaterial.new()
	p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(5, 0.3, 5)
	p.direction = Vector3(0.25, -1, 0.1)
	p.spread = 14.0
	p.initial_velocity_min = 0.28
	p.initial_velocity_max = 0.6
	p.gravity = Vector3(0.02, -0.02, 0)
	p.scale_min = 0.4
	p.scale_max = 1.3
	p.turbulence_enabled = true
	p.turbulence_noise_strength = 0.35
	p.turbulence_influence_min = 0.03
	p.turbulence_influence_max = 0.09
	var q := QuadMesh.new()
	q.size = Vector2(0.024, 0.024)
	var m := ShaderMaterial.new()
	m.shader = KUL
	q.material = m
	_kul.process_material = p
	_kul.draw_pass_1 = q
	_kul.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD
	_kul.amount = 700
	_kul.lifetime = 11.0
	_kul.preprocess = 11.0
	_kul.position = Vector3(0, 4.2, -0.5)
	_kul.visibility_aabb = AABB(Vector3(-7, -6, -7), Vector3(14, 8, 14))
	add_child(_kul)
