class_name Ayna
extends MeshInstance3D
## Düzlemsel ayna: ikinci kamera, ekran koordinatıyla örneklenir. Duvarı 2. katmanda bırakmak gerekir.

var _vp := SubViewport.new()
var _kam := Camera3D.new()
var _cam := false
var _gorunur := VisibleOnScreenNotifier3D.new()   ## kadraj dışındaki ayna boşuna çizilmesin

func _init(boy: Vector2) -> void:
	var q := QuadMesh.new()
	q.size = boy
	mesh = q
	_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_vp.mesh_lod_threshold = 5.0
	_vp.positional_shadow_atlas_size = 0 # lamba gölgeleri yansımada yeniden hesaplanmasın
	_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	_vp.msaa_3d = Viewport.MSAA_DISABLED
	add_child(_vp)
	_vp.add_child(_kam)
	_kam.cull_mask = 1 | 4
	_kam.near = 0.05
	layers = 2
	_gorunur.aabb = AABB(Vector3(-boy.x * 0.5, -boy.y * 0.5, -0.02), Vector3(boy.x, boy.y, 0.04))
	add_child(_gorunur)
	var s := Shader.new()
	s.code = "shader_type spatial; render_mode unshaded; uniform sampler2D g : source_color, filter_linear; void fragment(){ vec3 c = texture(g, vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y)).rgb; float k = sin(UV.x*31.0+UV.y*17.0)*sin(UV.y*23.0-UV.x*9.0); ALBEDO = c * vec3(0.78,0.84,0.82) + 0.004*k; }"
	var m := ShaderMaterial.new()
	m.shader = s
	m.set_shader_parameter("g", _vp.get_texture())
	material_override = m

func _process(_d: float) -> void:
	if not is_visible_in_tree():
		_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	var k := get_viewport().get_camera_3d()
	if k == null or k == _kam:
		return
	var uzak := k.global_position.distance_to(global_position)
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if uzak < 6.5 and _gorunur.is_on_screen() else SubViewport.UPDATE_DISABLED
	var b := get_viewport().get_visible_rect().size
	_vp.size = Vector2i(b * ((0.4 if k.fov < 30.0 else 0.25) if _cam else 0.5))
	var n := global_basis.z.normalized()
	var p := k.global_position - 2.0 * n * n.dot(k.global_position - global_position)
	var kb := k.global_basis
	var yan := func(v: Vector3) -> Vector3: return v - 2.0 * n * n.dot(v)
	_kam.global_transform = Transform3D(Basis(-yan.call(kb.x), yan.call(kb.y), yan.call(kb.z)), p)
	_kam.fov = k.fov
	if _cam: # yalnız cama yakın olanlar yansır
		_kam.far = absf(n.dot(k.global_position - global_position)) + 2.6
	_kam.near = maxf(0.05, absf(n.dot(k.global_position - global_position)) * 0.9)

## Pencere camı: arkası görünür, yalnız parlak yansıma eklenir.
func make_cam() -> void:
	var m: ShaderMaterial = material_override
	m.shader.code = "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never; uniform sampler2D g : source_color, filter_linear; void fragment(){ vec4 c = texture(g, vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y)); ALBEDO = c.rgb * 0.85; ALPHA = 0.82 * c.a; }"
	_vp.transparent_bg = true
	_cam = true
