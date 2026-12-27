extends Node3D
## araclar/aile_foto.py'nin pozlarını deniz kıyısında çeker: -- <ara klasör> [poz]
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	for ad: String in (["kiyi", "omuz", "iskele"] if a.size() < 2 else [a[1]]):
		await _cek(a[0], ad)
	get_tree().quit()

func _mz(r: String, p := 0.8, kumas = null) -> Material:
	if kumas == "sac_kart":
		var s := StandardMaterial3D.new()
		s.albedo_texture = load("res://gorsel/yuz/sac_kivircik.png"); s.albedo_color = Color(r); s.roughness = 0.9; s.metallic_specular = 0.08; s.cull_mode = BaseMaterial3D.CULL_DISABLED
		s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; s.alpha_scissor_threshold = 0.3; s.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE;
		return s
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(r); m.roughness = p; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.rim_enabled = true; m.rim = 0.35; m.rim_tint = 0.6
	if kumas == "sac":
		m.rim = 0.10; m.rim_tint = 0.9; m.metallic_specular = 0.25; m.backlight_enabled = true; m.backlight = Color("24130a")
	elif kumas:
		var y := "res://varliklar/polyhaven/%s/textures/" % kumas
		for f in DirAccess.get_files_at(y):
			if f.ends_with(".import") or f.get_extension() not in ["jpg", "png"]: continue
			if "_diff_" in f: m.albedo_texture = load(y + f); m.albedo_color = Color(r).lightened(0.25)
			if "_nor_gl_" in f: m.normal_enabled = true; m.normal_texture = load(y + f); m.normal_scale = 1.3
		m.uv1_triplanar = true; m.uv1_scale = Vector3.ONE * 3.2
		m.rim = 0.7; m.rim_tint = 0.7
		if kumas == "rough_linen": m.backlight_enabled = true; m.backlight = Color("8a7458")
	return m

func _cek(kl: String, ad: String) -> void:
	var vp := SubViewport.new()
	vp.size = {"kiyi": Vector2i(1536, 1024), "omuz": Vector2i(1024, 1408), "iskele": Vector2i(2048, 1400)}[ad]
	vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_8X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var k := Node3D.new(); vp.add_child(k)
	for p: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(kl.path_join("poz_%s.json" % ad))):
		var d := []; d.resize(Mesh.ARRAY_MAX)
		var v := PackedVector3Array(); var n := PackedVector3Array()
		for i in range(0, p["v"].size(), 3):
			v.append(Vector3(p["v"][i], p["v"][i + 1], p["v"][i + 2])); n.append(Vector3(p["n"][i], p["n"][i + 1], p["n"][i + 2]))
		var f := PackedInt32Array(p["f"])
		f.reverse() # Godot'da ön yüz saat yönündedir
		d[Mesh.ARRAY_VERTEX] = v; d[Mesh.ARRAY_NORMAL] = n; d[Mesh.ARRAY_INDEX] = f
		if p.has("u"):
			var u := PackedVector2Array()
			for i in range(0, p["u"].size(), 2): u.append(Vector2(p["u"][i], p["u"][i + 1]))
			d[Mesh.ARRAY_TEX_UV] = u
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, d)
		var o := MeshInstance3D.new(); o.mesh = m; o.material_override = _mz(p["renk"], p["puruz"], p.get("kumas")); k.add_child(o)
	# gök, güneş (+z ufkunda, alçakta), deniz, kum
	var gm := ShaderMaterial.new(); gm.shader = Shader.new()
	gm.shader.code = "shader_type sky; uniform sampler2D g : repeat_enable, filter_linear; uniform vec3 gun; void sky() { float y = max(EYEDIR.y, 0.0); vec3 c = mix(vec3(0.62, 0.42, 0.24), vec3(0.16, 0.26, 0.38), smoothstep(0.0, 0.55, y)); vec2 u = EYEDIR.xz / (y + 0.16); float b = smoothstep(0.48, 0.80, texture(g, u * 0.07 + 0.2).r * 0.6 + texture(g, u * vec2(0.10, 0.30)).r * 0.4) * smoothstep(0.02, 0.2, y); c = mix(c, vec3(0.72, 0.56, 0.42), b * 0.7); float s = dot(EYEDIR, normalize(gun)); c += vec3(1.0, 0.72, 0.40) * (pow(max(s, 0.0), 90.0) * 0.55 + pow(max(s, 0.0), 10.0) * 0.16) + vec3(4.0, 3.0, 2.0) * smoothstep(0.9988, 0.9992, s); COLOR = c; }"
	gm.set_shader_parameter("g", load("res://gorsel/gurultu.png"))
	var gun: Vector3 = {"kiyi": Vector3(-0.30, 0.17, 1), "omuz": Vector3(0.42, 0.24, 1), "iskele": Vector3(-0.20, 0.13, 1)}[ad]
	gm.set_shader_parameter("gun", gun)
	var e := Environment.new(); e.sky = Sky.new(); e.sky.sky_material = gm; e.background_mode = Environment.BG_SKY; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("c9b49a"); e.ambient_light_energy = 0.34; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; e.glow_enabled = true; e.glow_intensity = 0.3; e.ssao_enabled = true
	var we := WorldEnvironment.new(); we.environment = e; k.add_child(we)
	var l := DirectionalLight3D.new(); k.add_child(l); l.look_at_from_position(gun, Vector3.ZERO); l.light_energy = 2.3; l.light_color = Color("ffd9a6"); l.shadow_enabled = true; l.shadow_blur = 1.5; l.directional_shadow_max_distance = 30
	var dn := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(900, 700); dn.mesh = q
	dn.position = Vector3(0, -0.02 if ad != "iskele" else -0.75, 350 + (2.3 if ad != "iskele" else -40.0))
	var dm := ShaderMaterial.new(); dm.shader = Shader.new()
	dm.shader.code = "shader_type spatial; uniform sampler2D g : repeat_enable, filter_linear_mipmap_anisotropic; varying vec3 w; void vertex() { w = VERTEX; } void fragment() { float a = texture(g, w.xz * vec2(0.05, 0.16)).r - 0.5; float b = texture(g, w.xz * vec2(0.31, 0.9)).r - 0.5; float c = texture(g, w.xz * vec2(0.013, 0.05)).r - 0.5; ALBEDO = vec3(0.05, 0.12, 0.15); ROUGHNESS = 0.24; SPECULAR = 0.4; vec3 n = normalize(vec3((a * 0.5 + b * 0.35 + c * 0.5) * 0.35, 1.0, (a * 0.7 + b * 0.5 + c) * 0.55)); NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); }"
	dm.set_shader_parameter("g", load("res://gorsel/gurultu.png")); dn.material_override = dm; k.add_child(dn)
	if ad == "iskele":
		var tm := StandardMaterial3D.new(); var y := "res://varliklar/polyhaven/old_wooden_floor_01/textures/old_wooden_floor_01_%s_2k.jpg"
		tm.albedo_texture = load(y % "diff"); tm.albedo_color = Color("9a9288"); tm.normal_enabled = true; tm.normal_texture = load(y % "nor_gl"); tm.roughness = 0.75; tm.uv1_triplanar = true; tm.uv1_scale = Vector3.ONE * 0.5
		for i in 34:
			var t := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(3.0, 0.05, 0.145); t.mesh = b; t.material_override = tm; t.position = Vector3(0.02 * sin(i * 7.0), -0.025, 0.13 - i * 0.155); t.rotation.y = 0.004 * sin(i * 3.0); k.add_child(t)
		for x: float in [-1.42, 1.42]:
			var t := MeshInstance3D.new(); var b := CylinderMesh.new(); b.top_radius = 0.11; b.bottom_radius = 0.12; b.height = 1.7; t.mesh = b; t.material_override = tm; t.position = Vector3(x, -0.35, 0.02); k.add_child(t)
	else:
		var t := MeshInstance3D.new(); var b := PlaneMesh.new(); b.size = Vector2(80, 26); t.mesh = b; t.position = Vector3(0, 0, -10.4)
		var sm := ShaderMaterial.new(); sm.shader = Shader.new()
		sm.shader.code = "shader_type spatial; uniform sampler2D g : repeat_enable, filter_linear_mipmap_anisotropic; varying vec3 w; void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; } void fragment() { float n = texture(g, w.xz * 0.05).r; float i = texture(g, w.xz * 0.9).g; float s = smoothstep(-1.2, 1.5, w.z + (n - 0.5) * 2.5); ALBEDO = mix(vec3(0.42, 0.33, 0.23), vec3(0.16, 0.125, 0.09), s) * (0.85 + 0.3 * i); ROUGHNESS = mix(0.95, 0.34, s); float k = smoothstep(0.10, 0.0, abs(w.z - 2.25 - (n - 0.5) * 1.4)); ALBEDO = mix(ALBEDO, vec3(0.85), k * 0.8); float b = texture(g, w.xz * 0.35).r - 0.5; NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(b * 0.35 * (1.0 - s), 1.0, (texture(g, w.zx * 0.33).r - 0.5) * 0.35 * (1.0 - s))), 0.0)).xyz); }"
		sm.set_shader_parameter("g", load("res://gorsel/gurultu.png")); t.material_override = sm; k.add_child(t)
	var c := Camera3D.new(); k.add_child(c)
	match ad:
		"kiyi": c.look_at_from_position(Vector3(0.9, 1.15, -4.9), Vector3(0.0, 0.98, 0.4)); c.fov = 32
		"omuz": c.look_at_from_position(Vector3(-1.3, 1.15, -4.6), Vector3(-0.16, 1.30, 0.0)); c.fov = 32
		"iskele": c.look_at_from_position(Vector3(0.45, 1.05, -3.7), Vector3(-0.05, 0.42, 0.4)); c.fov = 34
	var at := CameraAttributesPractical.new() # açık diyafram: arkadaki deniz yumuşar
	at.dof_blur_far_enabled = true; at.dof_blur_far_distance = 6.6; at.dof_blur_far_transition = 9.0; at.dof_blur_amount = 0.07
	at.dof_blur_near_enabled = ad == "iskele"; at.dof_blur_near_distance = 2.9; at.dof_blur_near_transition = 1.4
	c.attributes = at
	c.current = true
	for i in 30: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(kl.path_join("foto_%s.png" % ad))
	vp.queue_free()
	print("çekildi ", ad)
