extends Node
## Sinematikten kare alır: -- <klasör> <sahne> <önek> <bayrak> t1 t2 ...
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	Oyun.test_modu = true
	Oyun.kayit_yolu = "user://test_%s.json" % a[2]
	Oyun.bayrak[a[3]] = true
	var s: Sinematik = load("res://sahneler/%s.tscn" % a[1]).instantiate()
	add_child(s)
	for i in range(4, a.size()):
		var t := float(a[i])
		s.git_zamana(t - 0.45)
		while s.zaman < t:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(a[0].path_join("%s_%02d.jpg" % [a[2], i - 4]), 0.9)
	print("%s tamam, VRAM %d MB" % [a[2], Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	Ses.muzik("", 0.01)
	get_tree().quit()
