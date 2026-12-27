extends Node
## Bir sahnede hangi öğenin kaç ms tuttuğunu ölçer: -- <sahne> <zaman>
var _vp: RID
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_yuk.json"
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await get_tree().process_frame
	var ag := get_tree()
	ag.current_scene = null
	_vp = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_vp, true)
	for b in ["dava_alindi", "ev_goruldu", "atolye_goruldu", "klinik_goruldu"]:
		Oyun.bayrak[b] = true
	ag.change_scene_to_file(Oyun.SAHNELER[a[0]])
	await ag.process_frame
	await ag.process_frame
	var s := ag.current_scene
	if a[0] == "acilis":
		s.git_zamana(float(a[1]))
	Arayuz.ortu_ayarla(0)
	await _olc("temel")
	for n in s.find_children("*", "Light3D", true, false):
		if n.is_visible_in_tree(): print(n.get_class(), " ", n.global_position, " gölge ", n.shadow_enabled, " ", n.get_path())
		if n is DirectionalLight3D and a.size() > 1: n.shadow_enabled = false
	await _olc("güneş gölgesiz")
	for n in s.find_children("*", "SubViewport", true, false):
		n.get_parent().set_process(false)
		n.render_target_update_mode = SubViewport.UPDATE_DISABLED
	await _olc("yansıma yok")
	for n in s.find_children("*", "Node3D", true, false):
		if not n.is_visible_in_tree(): n.set_process(false); n.set_physics_process(false)
	await _olc("gizliler durdu")
	var hepsi := s.find_children("*", "", true, false)
	var gr := {"parçacık": [], "saydam": [], "gölge": [], "gölgesiz ağ": [], "yüzey": [], "çizgi": [], "toon": []}
	for n in hepsi:
		if n is GPUParticles3D: gr["parçacık"].append(n)
		if n is Light3D and n.shadow_enabled: gr["gölge"].append(n)
		if n is MeshInstance3D:
			var m = n.material_override if n.material_override else (n.get_active_material(0) if n.mesh and n.mesh.get_surface_count() else null)
			var y: String = m.shader.resource_path.get_file() if m is ShaderMaterial and m.shader else ""
			if y in ["huzme.gdshader", "yer_sisi.gdshader"]: gr["saydam"].append(n)
			if y == "yuzey.gdshader": gr["yüzey"].append(n)
			if y == "toon.gdshader": gr["toon"].append(n)
			if y == "cizgi.gdshader": gr["çizgi"].append(n)
	for g: String in (gr if a.size() > 2 else {}):
		if gr[g].is_empty(): continue
		var eski: Array = gr[g].map(func(n): return n.shadow_enabled if g == "gölge" else n.visible)
		for n in gr[g]:
			if g == "gölge": n.shadow_enabled = false
			else: n.visible = false
		await _olc("%s yok (%d)" % [g, gr[g].size()])
		for i in gr[g].size():
			if g == "gölge": gr[g][i].shadow_enabled = eski[i]
			else: gr[g][i].visible = eski[i]
	get_viewport().msaa_3d = Viewport.MSAA_2X
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	await _olc("msaa+fxaa")
	get_viewport().get_texture().get_image().save_png("user://test_aa_eski.png")
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA
	await _olc("smaa")
	get_viewport().get_texture().get_image().save_png("user://test_aa_yeni.png")
	get_viewport().scaling_3d_scale = 0.8
	await _olc("ölçek 0.8")
	get_viewport().scaling_3d_scale = 1.0
	get_viewport().anisotropic_filtering_level = Viewport.ANISOTROPY_DISABLED
	await _olc("aniso yok")
	await _olc("temel")
	ag.quit()

func _olc(ad: String) -> void:
	for i in 20: await get_tree().process_frame
	var g := []
	var f := Time.get_ticks_usec()
	for i in 60:
		await get_tree().process_frame
		g.append(RenderingServer.viewport_get_measured_render_time_gpu(_vp))
	g.sort()
	print("%-24s kare %5.2f GPU %5.2f | çizim %d üçgen %dk" % [ad, (Time.get_ticks_usec() - f) / 60000.0, g[30], Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
