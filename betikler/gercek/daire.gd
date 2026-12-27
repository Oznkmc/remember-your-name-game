class_name Daire
extends Mekan
## Gerçekçi deneme: Deniz'in tek odalı dairesi. Asıl oyundan ayrıdır, kaydına dokunmaz.

const VAR := "res://varliklar/polyhaven/"
const G := 6.8     # genişlik (x)
const D := 5.8     # derinlik (z)
const Y := 2.85    # yükseklik
const PX := 0.6    # pencerenin ortası
const SOKAK := -9.7
const KARSI := -15.0
const AYNA_BOY := Vector2(0.44, 0.68)
const AYNA_YER := Vector3(1.95, 1.56, D * 0.5 - 0.0165)
const GI_YOLU := "res://gorsel/daire_isik.res"   # testler/daire_pisir.tscn üretir; oda değişince yeniden

var gi: VoxelGI
var anlati := true   ## girişteki iç ses; sınamalar kapatır
var _eski_kayit := ""
var _neon: OmniLight3D
var _balik: Node3D
var _p := {}
var _t := 0.0
var karsi: KarsiBina           ## pencereden görünen apartmanlar ve içlerindekiler
var kapi: Node3D              ## menteşesi x 1.4'te; içeri açılır
var ece: GercekEce
var _hazir: GercekEce
var _koridor: DaireKoridor     ## koridorlar; kapı açılınca görünür
var _calma := -1.0            ## kapının yeniden çalmasına kalan süre; eksi: çalmıyor
var _gecen := 0.0
var _bakilan := 0             ## oyuncunun baktığı eşya sayısı
var _mesguldu := false
var oynar := {}               ## elle oynayan parçalar (kullanim.gd kullanır)
var kullanim: Kullanim
var ayrinti: DaireAyrinti      ## duran küçük şeyler
var yasam: DaireYasam          ## kendi kendine olanlar: rüzgâr, sızıntı, komşular, sokak
var _yem_k := 0.0
var yem := 0.0                ## Hüsnü'nün yem peşinde kalan süresi

func _ready() -> void:
	_eski_kayit = Oyun.kayit_yolu
	Oyun.kayit_yolu = "user://daire_deneme.json"
	var ek: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://veri/daire.json"))
	for k: String in ek:
		Oyun.bolum["dugumler"][k] = ek[k]
	Oyun.mekan = "daire"
	super()
	_ortam()

func _exit_tree() -> void:
	Oyun.kayit_yolu = _eski_kayit
	for b: String in Oyun.bayrak.keys():
		if b in ["d_calindi", "d_ece_icerde", "d_ece_soz", "d_e_son_dendi", "d_cevap_geldi", "dava_kapandi", "d_kova_dolu"] or b.begins_with("secildi_d_"):
			Oyun.bayrak.erase(b)
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	get_viewport().scaling_3d_scale = 1.0

# çizgi film konturu bu sahnede yok
func ekran_islemi(_k: Camera3D) -> void: pass
func birlestir() -> void: pass

func _ortam() -> void:
	ortam.background_color = Color("0c1018")
	ortam.ambient_light_color = Color("5a6988")
	ortam.ambient_light_energy = 0.35
	ortam.tonemap_mode = Environment.TONE_MAPPER_AGX
	ortam.tonemap_exposure = 1.35
	ortam.tonemap_white = 5.0
	ortam.glow_intensity = 0.45
	ortam.glow_bloom = 0.02
	ortam.glow_hdr_threshold = 1.1
	ortam.fog_enabled = false
	ortam.ssao_radius = 0.6
	ortam.ssao_intensity = 2.4
	ortam.volumetric_fog_enabled = true
	ortam.volumetric_fog_density = 0.009
	ortam.volumetric_fog_albedo = Color("b9c0cc")
	ortam.volumetric_fog_length = 32.0
	ortam.volumetric_fog_ambient_inject = 0.15
	ortam.volumetric_fog_gi_inject = 0.4
	ortam.adjustment_enabled = true
	ortam.adjustment_contrast = 1.14
	ortam.adjustment_saturation = 1.0
	# 1080p'de 60 kareyi pencere önünde de tutsun diye biraz küçük çizilip keskinleştirilir
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
	get_viewport().scaling_3d_scale = 0.76
	(oynar["ayna"] as GercekAyna).ortam(ortam)

# --- yardımcılar
func dokulu(ad: String, coz: String, metre: float, renk := "ffffff", puruz := 1.0) -> StandardMaterial3D:
	var k := ad + renk + str(metre) + str(puruz)
	if not _p.has(k):
		var m := StandardMaterial3D.new()
		var y := VAR + "%s/textures/%s_%%s_%s.jpg" % [ad, ad, coz]
		m.albedo_texture = load(y % "diff")
		m.albedo_color = Color(renk)
		m.normal_enabled = true
		m.normal_texture = load(y % "nor_gl")
		m.roughness_texture = load(y % "arm")
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.roughness = puruz
		m.ao_enabled = true
		m.ao_texture = load(y % "arm")
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE / metre
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		_p[k] = m
	return _p[k]

## Düz renkli gerçekçi madde; pürüzü lekeli gürültüyle bozulur.
func madde(renk: String, puruz := 0.6, metal := 0.0, isima := 0.0, leke := 3.0) -> StandardMaterial3D:
	var k := "m%s%s%s%s%s" % [renk, puruz, metal, isima, leke]
	if not _p.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(renk)
		m.metallic = metal
		m.roughness = minf(puruz * 1.28, 1.0)
		m.roughness_texture = load("res://gorsel/puruz.png")
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * leke
		if isima > 0.0:
			m.emission_enabled = true
			m.emission = Color(renk)
			m.emission_energy_multiplier = isima
		_p[k] = m
	return _p[k]

func cam(renk := "dfeaf0", saydam := 0.16) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(Color(renk), saydam)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.03
	m.metallic_specular = 0.8
	return m

func koy(m: Mesh, yer: Vector3, mz: Material, eb: Node3D = self, don := Vector3.ZERO) -> MeshInstance3D:
	var n := ag(m, yer, mz, eb, don)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return n

func blok(boy: Vector3, yer: Vector3, mz: Material, kati := false, eb: Node3D = self, don := Vector3.ZERO) -> MeshInstance3D:
	var n := kutu(boy, yer, mz, kati, eb, don)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return n

func boru(r: float, h: float, yer: Vector3, mz: Material, eb: Node3D = self, don := Vector3.ZERO, r2 := -1.0) -> MeshInstance3D:
	var n := silindir(r, h, yer, mz, eb, don, r2, 32)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return n

func kivrim(noktalar: Array, r: float, mz: Material, eb: Node3D = self) -> void:
	hortum(noktalar, r, mz, eb)
	for c in eb.get_children():
		if c is MeshInstance3D and c.mesh is CapsuleMesh:
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

## Tornadan çıkmış biçim: [yarıçap, yükseklik] profili döndürülür.
func torna(profil: Array, kenar := 40) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in kenar + 1:
		var a := TAU * i / kenar
		for j in profil.size():
			s.set_uv(Vector2(float(i) / kenar, float(j) / (profil.size() - 1)))
			s.add_vertex(Vector3(sin(a) * profil[j][0], profil[j][1], cos(a) * profil[j][0]))
	var n := profil.size()
	for i in kenar:
		for j in n - 1:
			var b := i * n + j
			for k: int in [b, b + 1, b + n, b + n, b + 1, b + n + 1]:
				s.add_index(k)
	s.generate_normals()
	return s.commit()

## İndirilen modeli koyar. yalniz: takım hâlindeki modellerden istenen parçalar.
func varlik(ad: String, yer: Vector3, don := 0.0, yalniz: Array = [], kati := Vector3.ZERO, eb: Node3D = self) -> Node3D:
	var n: Node3D = (load(VAR + "%s/%s.gltf" % [ad, ad]) as PackedScene).instantiate()
	n.position = yer
	n.rotation_degrees.y = don
	eb.add_child(n)
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		m.gi_mode = GeometryInstance3D.GI_MODE_STATIC
		if not yalniz.is_empty() and not yalniz.any(func(p: String) -> bool: return String(m.name).contains(p)):
			m.get_parent().remove_child(m)
			m.queue_free()
	if kati != Vector3.ZERO:
		var b := StaticBody3D.new()
		var c := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = kati
		c.shape = s
		c.position.y = kati.y * 0.5
		b.add_child(c)
		n.add_child(b)
	return n

## Modelin boyasını koyultur ya da soldurur; yalnız bu sahnedeki kopyasında.
func boya(n: Node3D, renk: String) -> Node3D:
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var z: Material = m.mesh.surface_get_material(i)
			if z is BaseMaterial3D:
				z = z.duplicate()
				z.albedo_color = Color(renk)
				m.set_surface_override_material(i, z)
	return n

## Aynı maddeden bütün kutuları tek çizimde toplar.
func _kutulari_topla(eb: Node3D) -> void:
	var y := {}
	for c in eb.get_children():
		if c is MeshInstance3D and c.mesh is BoxMesh and c.get_child_count() == 0 and c.material_override:
			y.get_or_add(c.material_override, []).append(c)
	for mz: Material in y:
		if y[mz].size() < 4:
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = BoxMesh.new()
		mm.instance_count = y[mz].size()
		var i := 0
		for c: MeshInstance3D in y[mz]:
			mm.set_instance_transform(i, c.transform.scaled_local((c.mesh as BoxMesh).size))
			i += 1
			c.queue_free()
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = mz
		n.gi_mode = GeometryInstance3D.GI_MODE_STATIC
		eb.add_child(n)

# --- kuruluş
func kur() -> void:
	_kabuk()
	_pencere()
	var ds := get_child_count()
	_sokak()
	var dis := grup()
	for c in get_children().slice(ds):
		if c is MeshInstance3D and c != dis:
			remove_child(c)
			dis.add_child(c)
			c.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		elif c is GPUParticles3D: # yağış: koridordayken daireyle birlikte kapanır
			remove_child(c)
			dis.add_child(c)
	_kutulari_topla(dis)
	_calisma()
	_yatak()
	_mutfak()
	_dogu()
	ayrinti = DaireAyrinti.new()
	ayrinti.d = self
	add_child(ayrinti)
	ayrinti.kur()
	_koridor = DaireKoridor.new()
	_koridor.d = self
	add_child(_koridor)
	_koridor.kur()
	_isiklar()
	if oynanir:
		_etkilesimler()

func _duvar_mz() -> ShaderMaterial:
	if not _p.has("duvar"):
		var m := ShaderMaterial.new()
		m.shader = load("res://golgelendirici/duvar_gercek.gdshader")
		for a: Array in [["k", "decrepit_wallpaper"], ["s", "worn_plaster_wall"]]:
			for b: Array in [["renk", "diff"], ["norm", "nor_gl"], ["arm", "arm"]]:
				m.set_shader_parameter(a[0] + "_" + b[0], load(VAR + "%s/textures/%s_%s_2k.jpg" % [a[1], a[1], b[1]]))
		m.set_shader_parameter("gurultu", GURULTU)
		_p["duvar"] = m
	return _p["duvar"]

func _kabuk() -> void:
	var dv := _duvar_mz()
	var zemin := dokulu("old_wooden_floor_01", "2k", 2.0, "8d918e", 0.9)
	var tavan := dokulu("worn_plaster_wall", "2k", 1.8, "8d8a84")
	var lam := dokulu("wooden_panels", "2k", 2.1, "8f8d86", 0.9)
	var ahsap := madde("2c1d14", 0.38)
	blok(Vector3(G + 0.6, 0.2, D + 0.6), Vector3(0, -0.1, 0), zemin, true)
	blok(Vector3(G + 0.6, 0.2, D + 0.6), Vector3(0, Y + 0.1, 0), tavan)
	for s: float in [-1.0, 1.0]:
		blok(Vector3(0.3, Y, D + 0.6), Vector3(s * (G * 0.5 + 0.15), Y * 0.5, 0), dv, true)
	# kuzey: pencere boşluğu x PX±0.95, y 0.85..2.35
	var z := -D * 0.5 - 0.15
	var sol := PX - 0.95 + G * 0.5
	var sag := G * 0.5 - PX - 0.95
	blok(Vector3(sol, Y, 0.3), Vector3(-G * 0.5 + sol * 0.5, Y * 0.5, z), dv, true)
	blok(Vector3(sag, Y, 0.3), Vector3(G * 0.5 - sag * 0.5, Y * 0.5, z), dv, true)
	blok(Vector3(1.9, 0.85, 0.3), Vector3(PX, 0.425, z), dv, true)
	blok(Vector3(1.9, Y - 2.35, 0.3), Vector3(PX, (Y + 2.35) * 0.5, z), dv, true)
	engel(Vector3(1.9, 1.5, 0.1), Vector3(PX, 1.6, -D * 0.5 - 0.1))
	# güney: kapı x 0.4..1.4
	z = D * 0.5 + 0.15
	blok(Vector3(3.8, Y, 0.3), Vector3(-1.5, Y * 0.5, z), dv, true)
	blok(Vector3(2.0, Y, 0.3), Vector3(2.4, Y * 0.5, z), dv, true)
	blok(Vector3(1.0, Y - 2.1, 0.3), Vector3(0.9, (Y + 2.1) * 0.5, z), dv, true)
	kapi = grup(Vector3(1.4, 0, D * 0.5 + 0.10))
	var kp := grup(Vector3(-0.5, 0, 0), Vector3.ZERO, kapi)
	blok(Vector3(1.0, 2.1, 0.05), Vector3(0, 1.05, 0), madde("3a281c", 0.45), true, kp).visible = false # yalnız çarpışma
	var kn := grup(Vector3(-0.495, 0.004, 0), Vector3.ZERO, kp)
	var kt := koy(GercekKapi.kanat_ag(), Vector3.ZERO, GercekKapi.mz(), kn)
	kt.set_meta("ayri", true)
	GercekKapi.boya(kt, ["5e4433", "5b4433", "6f745e"], Vector4(3.1, 0.015, 0.075, 1.0))
	GercekKapi.kol(self, kn, 0.075, 1.0, -1.0)
	GercekKapi.kol(self, kn, 0.075, 1.0, 1.0)
	GercekKapi.mentese(self, kn, 0.988, -1.0)
	for y: float in [1.35, 1.55]: # iki ayrı kilit: alışkanlık
		GercekKapi.gobek(self, kn, 0.075, y, 1.0)
	_ic_kilitler(kn)
	GercekKapi.birlestir(kn)
	var pv := koy(GercekKapi.pervaz_ag(0.10, false), Vector3(0.9, 0, D * 0.5 + 0.005), GercekKapi.mz(), self, Vector3(0, 180, 0))
	GercekKapi.boya(pv, ["5b4433", "5b4433", "7f8a70"], Vector4(8.2, 0.0, -9.0, 0.0))
	# süpürgelik ve lambri
	var h := 0.92
	for b: Array in [[Vector3(sol, h, 0.03), Vector3(-G * 0.5 + sol * 0.5, h * 0.5, -D * 0.5 + 0.01)], [Vector3(sag, h, 0.03), Vector3(G * 0.5 - sag * 0.5, h * 0.5, -D * 0.5 + 0.01)], [Vector3(1.9, 0.83, 0.03), Vector3(PX, 0.415, -D * 0.5 + 0.01)],
			[Vector3(0.03, h, D), Vector3(-G * 0.5 + 0.01, h * 0.5, 0)], [Vector3(0.03, h, D), Vector3(G * 0.5 - 0.01, h * 0.5, 0)],
			[Vector3(3.70, h, 0.03), Vector3(-1.55, h * 0.5, D * 0.5 - 0.01)], [Vector3(1.9, h, 0.03), Vector3(2.45, h * 0.5, D * 0.5 - 0.01)]]:
		blok(b[0], b[1], lam)
		var c: Vector3 = b[0]
		var ust := Vector3(c.x if c.x > 0.1 else 0.06, 0.035, c.z if c.z > 0.1 else 0.06)
		if c.y > 0.9:
			blok(ust, b[1] + Vector3(0, h * 0.5 + 0.01, 0), ahsap)
		blok(Vector3(c.x if c.x > 0.1 else 0.045, 0.13, c.z if c.z > 0.1 else 0.045), Vector3(b[1].x, 0.065, b[1].z), ahsap)
	# tavan kornişi
	for s: float in [-1.0, 1.0]:
		blok(Vector3(0.09, 0.09, D), Vector3(s * (G * 0.5 - 0.04), Y - 0.045, 0), tavan)
		blok(Vector3(G, 0.09, 0.09), Vector3(0, Y - 0.045, s * (D * 0.5 - 0.04)), tavan)
	# halı
	var hl := dokulu("dirty_carpet", "1k", 0.6, "8d5f52")
	var hi := dokulu("dirty_carpet", "1k", 0.6, "6a4a44")
	hi.albedo_color = Color(1.15, 0.98, 0.86)
	hl.albedo_color = Color(1.05, 0.62, 0.55)
	blok(Vector3(2.7, 0.012, 1.9), Vector3(0.35, 0.006, 0.45), hl, false, self, Vector3(0, 3, 0))
	blok(Vector3(2.5, 0.014, 1.7), Vector3(0.35, 0.0065, 0.45), hi, false, self, Vector3(0, 3, 0))

## Kapının iç yüzü: kutu kilit, sürgü ve boşta sallanan zincir.
func _ic_kilitler(kn: Node3D) -> void:
	var z := -GercekKapi.KAL * 0.5
	var de := madde("55493e", 0.58, 0.45, 0.0, 8.0)
	var pr := madde("a8895a", 0.42, 0.62, 0.0, 9.0)
	blok(Vector3(0.115, 0.085, 0.024), Vector3(0.066, 1.35, z - 0.012), de, false, kn)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			koy(_top(0.004), Vector3(0.066 + x * 0.048, 1.35 + y * 0.034, z - 0.024), pr, kn).scale.z = 0.5
	koy(torna([[0.0, 0.0], [0.013, 0.0], [0.013, 0.004], [0.006, 0.007], [0.006, 0.013], [0.0, 0.013]], 20), Vector3(0.080, 1.35, z - 0.024), pr, kn, Vector3(-90, 0, 0))
	blok(Vector3(0.030, 0.008, 0.012), Vector3(0.080, 1.35, z - 0.041), pr, false, kn, Vector3(0, 0, 32))
	# sürgü: mili iki halkadan geçer
	blok(Vector3(0.150, 0.036, 0.003), Vector3(0.085, 1.55, z - 0.0015), de, false, kn)
	boru(0.0058, 0.150, Vector3(0.075, 1.55, z - 0.012), pr, kn, Vector3(0, 0, 90))
	for x: float in [0.030, 0.090, 0.145]:
		blok(Vector3(0.010, 0.026, 0.018), Vector3(x, 1.55, z - 0.010), de, false, kn)
	boru(0.0045, 0.022, Vector3(0.118, 1.55, z - 0.024), pr, kn, Vector3(90, 0, 0))
	koy(_top(0.0075), Vector3(0.118, 1.55, z - 0.036), pr, kn)
	# zincir: yuvası kanatta, ucu takılı değil
	blok(Vector3(0.140, 0.030, 0.003), Vector3(0.175, 1.70, z - 0.0015), pr, false, kn)
	blok(Vector3(0.110, 0.006, 0.002), Vector3(0.175, 1.70, z - 0.0032), madde("060505", 0.95), false, kn)
	var tr := TorusMesh.new()
	tr.inner_radius = 0.0040
	tr.outer_radius = 0.0070
	tr.rings = 10
	tr.ring_segments = 6
	for i in 15:
		koy(tr, Vector3(0.125 + 0.0016 * sin(i * 1.9), 1.695 - i * 0.0112, z - 0.009), de, kn, Vector3(90 if i % 2 else 0, 0, 90 if i % 2 == 0 else 0))
	koy(_top(0.0085), Vector3(0.125, 1.695 - 15 * 0.0112, z - 0.010), pr, kn)

func _pencere() -> void:
	var z := -D * 0.5 - 0.14
	var c := madde("8c8a80", 0.55, 0.0, 0.0, 6.0)
	for x: float in [-0.92, 0.0, 0.92]:
		blok(Vector3(0.07 if x != 0.0 else 0.09, 1.5, 0.07), Vector3(PX + x, 1.6, z), c)
	for y: float in [0.88, 1.92, 2.32]:
		if y == 1.92: # sağ yarısı açılan kanadındır
			blok(Vector3(0.95, 0.045, 0.07), Vector3(PX - 0.475, y, z), c)
		else:
			blok(Vector3(1.9, 0.07, 0.07), Vector3(PX, y, z), c)
	# sağ kanat: menteşesi sağda, dışarı açılır
	var kn := grup(Vector3(PX + 0.885, 0, z - 0.012))
	oynar["kanat"] = kn
	for x: float in [-0.022, -0.818]:
		blok(Vector3(0.044, 1.366, 0.050), Vector3(x, 1.60, 0), c, false, kn)
	for y: float in [0.938, 1.92, 2.262]:
		blok(Vector3(0.752, 0.045, 0.050), Vector3(-0.42, y, 0), c, false, kn)
	boru(0.010, 0.10, Vector3(-0.815, 1.45, 0.050), madde("8a6a34", 0.3, 1.0), kn, Vector3(0, 0, 8))
	blok(Vector3(2.1, 0.045, 0.40), Vector3(PX, 0.845, -D * 0.5 + 0.02), c)
	for s: float in [-1.0, 1.0]:
		blok(Vector3(0.09, 1.66, 0.04), Vector3(PX + s * 0.99, 1.62, -D * 0.5 + 0.012), c)
	blok(Vector3(2.12, 0.10, 0.05), Vector3(PX, 2.42, -D * 0.5 + 0.015), c)
	for s: float in [-1.0, 1.0]:
		var q := QuadMesh.new()
		q.size = Vector2(0.86, 1.42) if s < 0.0 else Vector2(0.77, 1.33)
		var m := ShaderMaterial.new()
		m.shader = load("res://golgelendirici/cam_gercek.gdshader")
		m.set_shader_parameter("gurultu", GURULTU)
		m.set_shader_parameter("boy", q.size)
		m.set_shader_parameter("tohum", 3.0 + s * 2.0)
		var n := ag(q, Vector3(PX - 0.46, 1.60, z + 0.005), m) if s < 0.0 else ag(q, Vector3(-0.42, 1.60, 0.005), m, kn)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		n.add_to_group("hava")
		Oyun.hava_ver(n)
	# dış denizlikte kar
	var kr := kar_mz()
	var g := FastNoiseLite.new()
	g.seed = 8
	g.frequency = 2.2
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a in 61:
		for b in 13:
			var u := a / 60.0
			var v := b / 12.0
			var x := PX - 0.93 + u * 1.86
			var h := (0.055 + 0.055 * g.get_noise_2d(x, 0.0) + 0.05 * pow(absf(u - 0.5) * 2.0, 3.0)) * sqrt(maxf(sin(v * PI), 0.0)) + 0.006 * g.get_noise_2d(x * 9.0, v * 5.0)
			st.add_vertex(Vector3(x, 0.852 + h, z - 0.045 - v * (0.25 + 0.03 * g.get_noise_2d(x * 2.0, 9.0))))
	for a in 60:
		for b in 12:
			var q := a * 13 + b
			for k: int in [q, q + 1, q + 13, q + 13, q + 1, q + 14]:
				st.add_index(k)
	st.generate_normals()
	var kc := kr.duplicate() as StandardMaterial3D
	kc.cull_mode = BaseMaterial3D.CULL_DISABLED
	koy(st.commit(), Vector3.ZERO, kc)
	# perdeler
	boru(0.013, 2.7, Vector3(PX, 2.56, -D * 0.5 + 0.13), madde("7a6238", 0.35, 1.0), self, Vector3(0, 0, 90))
	var bez_ := dokulu("rough_linen", "1k", 0.27, "a39a88")
	bez_.backlight_enabled = true
	bez_.backlight = Color(0.16, 0.16, 0.17)
	bez_.cull_mode = BaseMaterial3D.CULL_DISABLED
	_perde(PX - 1.34, 0.62, bez_, 1.0, 0)
	_perde(PX + 1.30, 0.50, bez_, 4.0, 1)

func _top(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	return s

func kar_mz() -> StandardMaterial3D:
	var m := madde("c4cede", 0.55, 0.0, 0.0, 1.5)
	m.metallic_specular = 0.35
	return m

func _perde(x: float, en: float, mz: Material, toh: float, no: int) -> void:
	var yn := 1.0 if no == 0 else -1.0 # açılırken pencereye doğru uzar, dış ucu yerinde kalır
	var dis := x - yn * en * 0.5
	var pg := grup(Vector3(dis, 0, 0))
	var hl := []
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g := FastNoiseLite.new()
	g.seed = int(toh * 10.0)
	g.frequency = 1.0
	var nx := 110
	var ny := 40
	for j in ny + 1:
		var v := float(j) / ny
		for i in nx + 1:
			var u := float(i) / nx
			# kıvrımlar eşit değildir: aralıkları ve derinlikleri gürültüyle kayar, aşağı indikçe birleşir
			var a := u * TAU * 5.5 + toh + 2.2 * g.get_noise_2d(u * 2.6, v * 0.5) + 1.3 * g.get_noise_2d(u * 5.0 + 9.0, v * 1.6)
			var der := (0.026 + 0.030 * v) * (0.65 + 0.9 * absf(g.get_noise_2d(u * 3.0 + 20.0, v * 0.8)))
			var dz := der * (sin(a) + 0.28 * sin(a * 2.0 + 0.7)) + 0.030 * g.get_noise_2d(u * 1.6 + 40.0, v * 2.4) * v + 0.006 * g.get_noise_2d(u * 14.0, v * 9.0)
			var gen := en * (0.78 + 0.22 * v + 0.05 * sin(v * 2.6 + toh))
			s.set_uv(Vector2(u, v))
			s.add_vertex(Vector3(x - dis + (u - 0.5) * gen + 0.012 * cos(a), 2.555 - v * 2.30 + (0.020 * g.get_noise_2d(u * 4.0, 70.0) - 0.008 * sin(a)) * v, -D * 0.5 + 0.15 + dz))
	for j in ny:
		for i in nx:
			var b := j * (nx + 1) + i
			for k: int in [b, b + 1, b + nx + 1, b + 1, b + nx + 2, b + nx + 1]:
				s.add_index(k)
	s.generate_normals()
	oynar["perde%d" % no] = {"ag": koy(s.commit(), Vector3.ZERO, mz, pg), "halka": hl, "x": x, "yon": yn, "k": 1.0, "kok": dis, "grup": pg}
	for i in 8: # halkalar
		var h := TorusMesh.new()
		h.inner_radius = 0.016
		h.outer_radius = 0.020
		var hx := x - dis + ((i + 0.5) / 8.0 - 0.5) * en * 0.78
		hl.append([koy(h, Vector3(hx, 2.557, -D * 0.5 + 0.13), madde("7a6238", 0.35, 1.0), pg, Vector3(0, 0, 90)), hx])

# --- dışarısı
func _sokak() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 12
	blok(Vector3(60, 0.2, 30), Vector3(0, SOKAK - 0.1, -15), _yol(0.0))
	for z: float in [-5.2, -13.4]:
		blok(Vector3(60, 0.16, 2.4), Vector3(0, SOKAK + 0.08, z), _yol(0.22))
	karsi = KarsiBina.new()
	karsi.d = self
	add_child(karsi)
	karsi.kur()
	duvar_yazisi(Vector3(1.55, SOKAK + 1.75, KARSI + 0.03), Vector3.ZERO, 0.62, "b9b2a2")
	for x: float in [-1.7, 9.0, -12.0]:
		varlik("street_lamp_01", Vector3(x, SOKAK + 0.16, -13.0), 90)
		var l := spot(Vector3(x, SOKAK + 3.6, -13.0), Vector3(x + 0.3, SOKAK, -13.4), "ffb469", 9.0, 8.0, 68, false)
		l.light_volumetric_fog_energy = 2.2
		isik(Vector3(x, SOKAK + 3.55, -12.7), "ffb469", 2.6, 7.0)
	# karın yansıttığı gece ışığı cepheleri dipten aydınlatır
	for x: float in [-7.0, 1.0, 9.0]:
		var gc := spot(Vector3(x, 3.0, -4.2), Vector3(x, SOKAK + 7.0, KARSI), "8fa2c8", 5.0, 26.0, 62, false)
		gc.light_volumetric_fog_energy = 0.0
		gc.light_specular = 0.2
	# uzaktaki damlar
	for i in 9:
		blok(Vector3(r.randf_range(5, 9), 8, 4), Vector3(-26 + i * 6.5, SOKAK + 15 + r.randf_range(0, 5), -34), madde("10141d", 1.0))
	# neon: kapalı gözlü yüz
	var nm := madde("ff4a2c", 0.5, 0.0, 6.0)
	var yz := grup(Vector3(3.4, SOKAK + 9.0, KARSI + 0.35))
	var halka := TorusMesh.new()
	halka.inner_radius = 0.72
	halka.outer_radius = 0.78
	koy(halka, Vector3.ZERO, nm, yz, Vector3(90, 0, 0)).scale = Vector3(0.82, 1, 1)
	for s: float in [-1.0, 1.0]:
		hortum([Vector3(s * 0.40, 0.14, 0), Vector3(s * 0.27, 0.07, 0), Vector3(s * 0.14, 0.12, 0)], 0.026, nm, yz)
	hortum([Vector3(-0.2, -0.30, 0), Vector3(0, -0.36, 0), Vector3(0.2, -0.30, 0)], 0.026, nm, yz)
	_neon = isik(Vector3(3.4, SOKAK + 9.0, KARSI + 1.4), "ff4a2c", 3.0, 7.0)
	kis(Vector3(PX, 0.0, -9.8), Vector3(8, 6.0, 6.0), 900, 1800)

func _yol(dolu: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://golgelendirici/karli_yol.gdshader")
	m.set_shader_parameter("gurultu", GURULTU)
	m.set_shader_parameter("dolu", dolu)
	return m

# --- çalışma köşesi
func _calisma() -> void:
	varlik("metal_office_desk", Vector3(PX, 0, -1.30), 180, [], Vector3(2.0, 0.8, 0.9))
	varlik("painted_wooden_chair_01", Vector3(PX + 0.12, 0, -2.08), 14)
	varlik("ArmChair_01", Vector3(0.30, 0.012, 0.42), 188, [], Vector3(0.75, 0.9, 0.7))
	boya(varlik("desk_lamp_arm_01", Vector3(PX + 0.78, 0.79, -1.42), -115), "8a6f62")
	_kulluk(Vector3(PX - 0.34, 0.792, -1.48))
	var ust := 0.792
	varlik("office_notepads", Vector3(PX + 0.62, ust, -1.02), 12, ["a4_stack"])
	var kg0 := varlik("office_notepads", Vector3(PX - 0.02, ust, -1.02), -8, ["a4_b", "yellow_pad", "a4_c"])
	for n: MeshInstance3D in kg0.find_children("*", "MeshInstance3D", true, false):
		var tas := (n.global_transform * n.get_aabb()).end.z + 0.875 # masanın ön kenarından taşan yaprak
		if tas > 0.0 and not n.is_queued_for_deletion():
			n.global_position += Vector3(-0.015, 0.0012, -tas)
	varlik("binder_notebook", Vector3(PX + 0.36, ust, -1.62), 172, ["closed"])
	_daktilo(Vector3(PX + 0.05, ust, -1.46))
	_telefon(Vector3(PX - 0.74, ust, -1.52))
	for i in 2: # iki kâse çorba
		var p := Vector3(PX - 0.74 + i * 0.36, ust, -1.06 - i * 0.03)
		var kg := grup(p)
		varlik("wooden_bowl_01", Vector3.ZERO, i * 70.0, [], Vector3.ZERO, kg).scale = Vector3.ONE * 0.62
		var su := boru(0.072, 0.004, Vector3(0, 0.036, 0), madde("a8622a", 0.18), kg)
		if i == 1:
			oynar["corba2"] = su
		if i == 0:
			oynar["kase"] = kg
			oynar["kase_yer"] = kg.transform
			oynar["corba"] = su
			oynar["kase_buhar"] = buhar(Vector3(0, 0.07, 0), Vector3(0.01, 0.20, 0), 0.10, 5, Color(0.9, 0.92, 1.0, 0.05), 2.6, kg)
	_radyator(Vector3(PX, 0, -D * 0.5 + 0.13))
	oynar["saat"] = boya(varlik("wall_clock", Vector3(-1.30, 2.02, -D * 0.5 + 0.005)), "b9ad92")

func _radyator(yer: Vector3) -> void:
	var g := grup(yer)
	var m := madde("8f8c82", 0.42, 0.25)
	for i in 13:
		var x := -0.60 + i * 0.10
		for z: float in [-0.045, 0.045]:
			var c := CapsuleMesh.new()
			c.radius = 0.024
			c.height = 0.60
			koy(c, Vector3(x, 0.43, z), m, g)
		for y: float in [0.16, 0.70]:
			koy(_top(0.043), Vector3(x, y, 0), m, g).scale = Vector3(1.05, 0.85, 1.9)
	for y: float in [0.16, 0.70]:
		boru(0.024, 1.26, Vector3(0, y, 0), m, g, Vector3(0, 0, 90))
	for x: float in [-0.60, 0.60]:
		boru(0.018, 0.14, Vector3(x, 0.07, 0), m, g, Vector3.ZERO, 0.026)
	boru(0.014, 0.18, Vector3(0.70, 0.09, 0), madde("6d5a3a", 0.4, 0.9), g)
	oynar["vana"] = koy(torna([[0.0, 0.0], [0.026, 0.0], [0.030, 0.012], [0.024, 0.03], [0.0, 0.034]], 7), Vector3(0.70, 0.19, 0), madde("2a1d16", 0.4), g)
	oynar["vana_buhar"] = Zerre.yap(g, Vector3(0.70, 0.215, 0.03), {"adet": 14, "omur": 1.3, "hiz": 0.34, "yayil": 9.0, "yon": Vector3(0.3, 0.9, 0.3), "fren": 0.25, "boy": 0.12, "bas": 0.12, "renk": Color(0.85, 0.88, 0.94, 0.12), "isik": 0.4, "acik": false, "alan": 0.8})

func _daktilo(yer: Vector3) -> void:
	var g := Daktilo.new()
	g.d = self
	g.position = yer
	g.rotation_degrees.y = 176
	add_child(g)
	oynar["daktilo"] = g

## Kibrit kutusu ve sigara paketi. Küllük: kulluk.gd
func _kulluk(yer: Vector3) -> void:
	var k := grup(Vector3(PX - 0.265, yer.y + 0.011, -1.30), Vector3(0, 28, 0))
	blok(Vector3(0.056, 0.022, 0.086), Vector3.ZERO, madde("6e2a22", 0.5), false, k)
	blok(Vector3(0.0564, 0.0224, 0.022), Vector3(0, 0, -0.018), madde("cfc4a8", 0.55), false, k)
	blok(Vector3(0.050, 0.018, 0.004), Vector3(0, 0, -0.0445), madde("b9b5a8", 0.3, 0.8), false, k)
	boru(0.0039, 0.030, Vector3(0.012, 0.002, -0.054), madde("b98048", 0.9), k, Vector3(90, 0, 0))
	var b := grup(Vector3(PX - 0.185, yer.y + 0.008, -1.325), Vector3(0, -21, 0))
	blok(Vector3(0.036, 0.015, 0.053), Vector3.ZERO, madde("4a5a4c", 0.8), false, b)
	blok(Vector3(0.0365, 0.009, 0.053), Vector3.ZERO, madde("2a1d16", 0.95), false, b)
	oynar["paket"] = [k, b]
	# cep defteri: deri kapak, sararmış yapraklar, lastik ve kısa kalem
	var c := grup(DEFTER, Vector3(0, 17, 0))
	var dr := madde("3a2317", 0.55)
	blok(Vector3(0.106, 0.0022, 0.150), Vector3(0, 0.0011, 0), dr, false, c)
	blok(Vector3(0.100, 0.0110, 0.143), Vector3(0.001, 0.0077, 0), madde("b9ad8c", 0.95), false, c)
	blok(Vector3(0.106, 0.0022, 0.150), Vector3(0, 0.0143, 0), dr, false, c)
	blok(Vector3(0.0030, 0.0154, 0.150), Vector3(-0.0530, 0.0077, 0), dr, false, c)
	blok(Vector3(0.0045, 0.0172, 0.1515), Vector3(0.036, 0.0077, 0), madde("7a1f1a", 0.8), false, c)
	boru(0.0036, 0.105, Vector3(0.0600, 0.0045, 0.004), madde("b98a34", 0.5), c, Vector3(90, 0, 0))
	boru(0.0034, 0.008, Vector3(0.0600, 0.0045, 0.060), madde("c9a878", 0.8), c, Vector3(90, 0, 0))
	oynar["defter"] = [c]

func _telefon(yer: Vector3) -> void:
	var g := grup(yer, Vector3(0, 200, 0))
	var k := madde("121214", 0.16)
	koy(torna([[0.0, 0.0], [0.098, 0.0], [0.102, 0.010], [0.094, 0.028], [0.074, 0.055], [0.060, 0.085], [0.052, 0.105], [0.0, 0.110]], 4), Vector3.ZERO, k, g, Vector3(0, 45, 0))
	koy(torna([[0.0, 0.0], [0.086, 0.0], [0.090, 0.012], [0.080, 0.040], [0.060, 0.076], [0.050, 0.108], [0.0, 0.114]]), Vector3.ZERO, k, g)
	var kd := grup(Vector3(0, 0.064, 0.066), Vector3(52, 0, 0), g)
	boru(0.046, 0.010, Vector3.ZERO, madde("bfb49a", 0.4), kd)
	boru(0.047, 0.006, Vector3(0, 0.008, 0), madde("8f8d86", 0.25, 1.0), kd)
	for i in 10:
		var a := deg_to_rad(-40 + i * 29.0)
		boru(0.0068, 0.003, Vector3(sin(a) * 0.034, 0.0112, cos(a) * 0.034), madde("1a1a1c", 0.5), kd)
	boru(0.018, 0.004, Vector3(0, 0.012, 0), madde("cfc4a8", 0.6), kd)
	var ah := grup(Vector3(0, 0.150, 0), Vector3.ZERO, g)
	oynar["ahize"] = ah
	oynar["ahize_yer"] = ah.transform
	for s: float in [-1.0, 1.0]:
		blok(Vector3(0.016, 0.03, 0.05), Vector3(s * 0.045, 0.120, 0), k, false, g)
		koy(torna([[0.0, 0.0], [0.028, 0.0], [0.031, 0.008], [0.026, 0.030], [0.012, 0.040], [0.0, 0.041]]), Vector3(s * 0.098, -0.032, 0), k, ah)
	kivrim([Vector3(-0.098, 0, 0), Vector3(-0.05, 0.016, 0), Vector3(0, 0.020, 0), Vector3(0.05, 0.016, 0), Vector3(0.098, 0, 0)], 0.0135, k, ah)
	var tel := []
	for i in 60: # kıvırcık kordon
		var v := i / 59.0
		var a := v * TAU * 14.0
		tel.append(Vector3(-0.10 - 0.07 * sin(v * PI), 0.010 + 0.006 * sin(a) + 0.09 * pow(1.0 - v, 9.0), -0.06 * v + 0.006 * cos(a)))
	hortum(tel, 0.0022, k, g)

# --- yatak köşesi
func _yatak() -> void:
	varlik("vintage_day_bed", Vector3(-2.90, 0, -1.72), 90, [], Vector3(1.95, 0.5, 0.85))
	varlik("painted_wooden_nightstand", Vector3(-3.10, 0, -0.36), 90, [], Vector3(0.5, 0.62, 0.5))
	var f := varlik("standing_picture_frame_01", Vector3(-3.10, 0.625, -0.44), 60)
	f.rotation_degrees = Vector3(0, 60, 96) # yüzüstü
	f.position.y = 0.66
	oynar["cerceve"] = f
	varlik("vintage_suitcase", Vector3(-3.17, 0, 0.62), 0, ["_02_"]).position += Vector3(0.45, 0, 0)
	_battaniye(grup(Vector3(-2.90, 0, -1.72), Vector3(0, 90, 0)))
	var tb := grup(Vector3(-G * 0.5, 1.86, -1.75), Vector3(2, 0, 0))
	oynar["tablo"] = tb
	varlik("hanging_picture_frame_02", Vector3(0.005, 0, 0), 90, [], Vector3.ZERO, tb)
	var q := QuadMesh.new()
	q.size = Vector2(0.66, 0.41)
	var rm := StandardMaterial3D.new()
	rm.albedo_texture = load("res://gorsel/eski_deniz.png")
	rm.albedo_color = Color("b0aca2")
	rm.roughness = 0.35
	koy(q, Vector3(0.026, -0.03, 0), rm, tb, Vector3(0, 90, 0))

## Gece üstünden atılmış battaniye: buruşuk, bir ucu yere sarkık.
func _battaniye(eb: Node3D) -> void:
	var g := FastNoiseLite.new()
	g.seed = 5
	g.frequency = 1.0
	g.fractal_octaves = 3
	g.domain_warp_enabled = true
	g.domain_warp_amplitude = 0.35
	g.domain_warp_frequency = 1.4
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 110
	var nz := 100
	for j in nz + 1:
		var v := float(j) / nz
		for i in nx + 1:
			var u := float(i) / nx
			var kenar := 0.10 * g.get_noise_2d(v * 2.0, 31.0)
			var x := lerpf(-0.90, 0.22 + kenar + 0.16 * v, u)
			var yol := v * (0.98 + 0.12 * g.get_noise_2d(u * 1.5, 50.0) + 0.10 * u) # arkadan öne kumaş boyunca uzaklık
			var kv := 1.0 - absf(g.get_noise_2d(x * 2.4 + 3.0, yol * 1.5)) * 2.6 # sırt sırt kıvrım
			var h := 0.018 + 0.052 * maxf(kv, 0.0) * maxf(kv, 0.0) + 0.012 * g.get_noise_2d(x * 9.0, yol * 9.0)
			h += 0.05 * exp(-pow((u - 0.93) * 11.0, 2.0)) # katlanmış ağız
			h *= smoothstep(0.0, 0.05, minf(u, minf(v, 1.0 - v))) * 0.85 + 0.15
			var z := -0.29 + yol
			var p := Vector3(x, 0.532 + h, z)
			if z > 0.36: # yatağın önünden aşağı
				var a := z - 0.36
				var t := minf(a / 0.08, 1.0)
				p = Vector3(x, 0.532 + h * (1.0 - t) - maxf(a - 0.035, 0.0) - 0.02 * t, 0.36 + 0.055 * sin(t * PI * 0.5) + h * t * 1.1)
			s.set_uv(Vector2(u, v))
			s.add_vertex(p)
	for j in nz:
		for i in nx:
			var b := j * (nx + 1) + i
			for k: int in [b, b + 1, b + nx + 1, b + 1, b + nx + 2, b + nx + 1]:
				s.add_index(k)
	s.generate_normals()
	var m := dokulu("rough_linen", "1k", 0.27, "5d6468")
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	koy(s.commit(), Vector3.ZERO, m, eb)

# --- mutfak
func _mutfak() -> void:
	boya(varlik("electric_stove", Vector3(-1.92, 0, 2.56), 180, [], Vector3(0.5, 0.86, 0.62)), "b8ab8c")
	varlik("pot_enamel_01", Vector3(-1.80, 0.862, 2.50), 200)
	boru(0.100, 0.004, Vector3(-1.80, 0.945, 2.50), madde("9a5a28", 0.2))
	oynar["tencere_buhar"] = buhar(Vector3(-1.80, 1.03, 2.50), Vector3(0.01, 0.26, -0.02), 0.16, 9, Color(0.9, 0.92, 1.0, 0.06), 2.4)
	(oynar["tencere_buhar"] as GPUParticles3D).emitting = false
	var gz := TorusMesh.new() # tencerenin altındaki göz
	gz.inner_radius = 0.075
	gz.outer_radius = 0.112
	var gm := madde("241f1d", 0.6).duplicate() as StandardMaterial3D
	gm.emission_enabled = true
	gm.emission = Color("ff3b12")
	gm.emission_energy_multiplier = 0.0
	oynar["goz"] = koy(gz, Vector3(-1.80, 0.862, 2.50), gm)
	(oynar["goz"] as Node3D).scale.y = 0.35
	var ah := madde("4b3a2a", 0.55)
	var g := grup(Vector3(-2.80, 0, 2.58))
	blok(Vector3(1.16, 0.68, 0.56), Vector3(0, 0.36, 0), madde("5c6258", 0.55, 0.0, 0.0, 5.0), true, g)
	for z: float in [-0.27, 0.27]: # lavabonun çukuru için içi boş üst kısım
		blok(Vector3(1.16, 0.14, 0.02), Vector3(0, 0.77, z), madde("5c6258", 0.55, 0.0, 0.0, 5.0), true, g)
	for x: float in [-0.57, 0.57]:
		blok(Vector3(0.02, 0.14, 0.56), Vector3(x, 0.77, 0), madde("5c6258", 0.55, 0.0, 0.0, 5.0), false, g)
	for x: float in [-0.29, 0.29]:
		blok(Vector3(0.54, 0.62, 0.02), Vector3(x, 0.42, -0.285), madde("687066", 0.5, 0.0, 0.0, 5.0), false, g)
		blok(Vector3(0.40, 0.48, 0.012), Vector3(x, 0.42, -0.292), madde("5e655c", 0.5, 0.0, 0.0, 5.0), false, g)
		koy(_top(0.014), Vector3(x - signf(x) * 0.21, 0.52, -0.305), madde("8a6a34", 0.3, 1.0), g)
	var tas := madde("8b8a84", 0.30, 0.0, 0.0, 9.0)
	# taş teknenin dış kenarında biter, tekne iki milim yukarıdadır: aynı yükseklikte üst üste binen yüzeyler titriyordu
	blok(Vector3(1.20, 0.04, 0.089), Vector3(0, 0.85, 0.2555), tas, false, g)
	blok(Vector3(1.20, 0.04, 0.099), Vector3(0, 0.85, -0.2605), tas, false, g)
	blok(Vector3(0.512, 0.04, 0.422), Vector3(-0.344, 0.85, 0), tas, false, g)
	blok(Vector3(0.152, 0.04, 0.422), Vector3(0.524, 0.85, 0), tas, false, g)
	var em := madde("b9b5a8", 0.18)
	blok(Vector3(0.54, 0.01, 0.42), Vector3(0.18, 0.72, 0), em, false, g)
	for s: float in [-1.0, 1.0]:
		blok(Vector3(0.012, 0.147, 0.398), Vector3(0.18 + s * 0.262, 0.7985, 0), em, false, g)
		blok(Vector3(0.536, 0.147, 0.012), Vector3(0.18, 0.7985, s * 0.205), em, false, g)
	var cr := madde("a5a49c", 0.38, 1.0)
	kivrim([Vector3(0.18, 0.86, 0.24), Vector3(0.18, 1.10, 0.24), Vector3(0.18, 1.15, 0.20), Vector3(0.18, 1.15, 0.10), Vector3(0.18, 1.12, 0.06)], 0.013, cr, g)
	for s: float in [-1.0, 1.0]:
		boru(0.020, 0.04, Vector3(0.18 + s * 0.10, 0.90, 0.24), cr, g)
		oynar["musluk_kol"] = blok(Vector3(0.055, 0.010, 0.012), Vector3(0.18 + s * 0.10, 0.925, 0.24), cr, false, g, Vector3(0, s * 30.0, 0))
	oynar["su"] = boru(0.0065, 0.385, Vector3(0.18, 0.92, 0.06), _su_mz(), g, Vector3.ZERO, 0.0085)
	(oynar["su"] as Node3D).visible = false
	oynar["damla"] = Zerre.yap(g, Vector3(0.18, 0.735, 0.06), {"adet": 34, "omur": 0.32, "hiz": 0.55, "yayil": 62.0, "cekim": Vector3(0, -5.5, 0), "boy": 0.006, "bulut": 0.0, "renk": Color(0.85, 0.92, 1.0, 0.7), "isik": 0.6, "acik": false, "alan": 0.4})
	# fayans
	var fy := madde("8a8b79", 0.24, 0.0, 0.0, 8.0)
	for i in 13:
		for j in 4:
			blok(Vector3(0.138, 0.138, 0.012), Vector3(-3.32 + i * 0.142, 0.96 + 0.07 + j * 0.142, D * 0.5 - 0.012), fy if (i * 5 + j * 3) % 11 else madde("6f6f60", 0.4, 0.0, 0.0, 8.0))
	# raf
	blok(Vector3(1.5, 0.028, 0.22), Vector3(-2.60, 1.72, 2.77), ah)
	for x: float in [-3.2, -2.0]:
		blok(Vector3(0.022, 0.16, 0.006), Vector3(x, 1.63, 2.885), madde("1e1f22", 0.5, 0.8))
		blok(Vector3(0.022, 0.006, 0.18), Vector3(x, 1.702, 2.79), madde("1e1f22", 0.5, 0.8))
		blok(Vector3(0.012, 0.006, 0.20), Vector3(x, 1.635, 2.815), madde("1e1f22", 0.5, 0.8), false, self, Vector3(42, 0, 0))
	for i in 3:
		varlik("wooden_bowl_01", Vector3(-3.05, 1.735 + i * 0.022, 2.77), i * 40.0).scale = Vector3.ONE * 0.55
	for i in 4: # kavanozlar
		var x := -2.72 + i * 0.17
		var h := 0.13 + 0.03 * (i % 2)
		koy(torna([[0.0, 0.0], [0.043, 0.0], [0.046, 0.008], [0.046, h - 0.02], [0.036, h]]), Vector3(x, 1.735, 2.77), cam("cfdcd6", 0.07))
		boru(0.041, h * [0.6, 0.35, 0.75, 0.2][i], Vector3(x, 1.738 + h * [0.6, 0.35, 0.75, 0.2][i] * 0.5, 2.77), madde(["7a3f1a", "a8925c", "2a1b12", "55502c"][i], 0.9))
		boru(0.040, 0.016, Vector3(x, 1.735 + h + 0.006, 2.77), madde("6b665a", 0.4, 0.9))
	# tavandan inen borular
	for p: Array in [[-3.28, 2.76, 0.035], [-3.17, 2.80, 0.022]]:
		boru(p[2], Y, Vector3(p[0], Y * 0.5, p[1]), madde("5d4a3c", 0.55, 0.7))
	boru(0.030, G, Vector3(0, Y - 0.14, D * 0.5 - 0.09), madde("5d4a3c", 0.55, 0.7), self, Vector3(0, 0, 90))

# --- doğu duvarı
func _dogu() -> void:
	varlik("wooden_bookshelf_worn", Vector3(3.09, 0, -1.92), -90, [], Vector3(1.38, 2.0, 0.55))
	_kitaplar(grup(Vector3(3.09, 0, -1.92), Vector3(0, -90, 0)))
	boya(varlik("vintage_wooden_drawer_01", Vector3(2.93, 0, 0.30), -90, [], Vector3(1.72, 1.09, 0.9)), "8b8f88")
	varlik("cardboard_box_01", Vector3(2.95, 0.01, 2.35), 24, [], Vector3(0.4, 0.34, 0.5))
	_gramofon(Vector3(2.96, 1.09, 0.88))
	_husnu(Vector3(2.90, 1.09, -0.22))
	_pano(Vector3(G * 0.5 - 0.03, 1.90, -0.32))
	varlik("ornate_mirror_01", Vector3(1.95, 1.62, D * 0.5 - 0.005), 180)
	var ay := GercekAyna.new(AYNA_BOY)
	add_child(ay)
	ay.position = AYNA_YER
	ay.rotation_degrees.y = 180
	oynar["ayna"] = ay
	# aynanın üstündeki eski duvar lambası
	var al := grup(Vector3(1.95, 2.10, D * 0.5))
	var pr := madde("7d6334", 0.42, 0.9)
	koy(torna([[0.0, 0.0], [0.034, 0.0], [0.036, 0.004], [0.026, 0.012], [0.0, 0.014]]), Vector3.ZERO, pr, al, Vector3(-90, 0, 0))
	var kv := [Vector3(0, 0, -0.01), Vector3(0, 0.022, -0.05), Vector3(0, 0.026, -0.09), Vector3(0, 0.008, -0.118)]
	for i in 3:
		var c := CylinderMesh.new()
		c.top_radius = 0.0045
		c.bottom_radius = 0.0045
		c.height = (kv[i + 1] as Vector3).distance_to(kv[i]) + 0.004
		var n := koy(c, (kv[i] + kv[i + 1]) * 0.5, pr, al)
		n.basis = Basis(Quaternion(Vector3.UP, (kv[i + 1] - kv[i]).normalized()))
	var ab := StandardMaterial3D.new()
	ab.albedo_color = Color("e8d3a4")
	ab.emission_enabled = true
	ab.emission = Color("ffb566")
	ab.emission_energy_multiplier = 1.5
	ab.cull_mode = BaseMaterial3D.CULL_DISABLED
	koy(torna([[0.013, 0.012], [0.020, 0.008], [0.030, -0.012], [0.043, -0.042], [0.052, -0.056]]), kv[3], ab, al).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var li := OmniLight3D.new()
	al.add_child(li)
	li.position = Vector3(0, -0.06, -0.15)
	li.light_color = Color("ffc183")
	li.light_energy = 0.72
	li.omni_range = 1.9
	li.omni_attenuation = 1.2
	li.light_size = 0.0
	li.light_volumetric_fog_energy = 0.3
	li.light_bake_mode = Light3D.BAKE_DISABLED
	oynar["ayna_lamba"] = li
	oynar["ayna_abajur"] = ab
	var k := varlik("pull_chain_light_socket", Vector3(-0.9, Y, 0.7))
	oynar["ampul_cam"] = koy(torna([[0.0, -0.125], [0.018, -0.120], [0.030, -0.100], [0.032, -0.080], [0.022, -0.052], [0.014, -0.040]]), Vector3.ZERO, madde("ffcf8a", 0.3, 0.0, 2.2).duplicate(), k)

func _kitaplar(g: Node3D) -> void:
	varlik("book_encyclopedia_set_01", Vector3(-0.56, 0.965, 0.05), 0, [], Vector3.ZERO, g)
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var renk := ["3b2a22", "2b3436", "4c3d2a", "43201d", "2c3527", "5a5040", "23262c"]
	for raf: Array in [[1.285, -0.60, 0.22], [0.675, -0.30, 0.62], [0.675, -0.61, -0.42]]:
		var x: float = raf[1]
		while x < raf[2]:
			var en := r.randf_range(0.018, 0.045)
			var h := r.randf_range(0.17, 0.235)
			var d := r.randf_range(0.12, 0.16)
			var eg := -11.0 if x + en * 3.0 > raf[2] else 0.0
			var k := grup(Vector3(x + en * 0.5 + (0.02 if eg else 0.0), raf[0], 0.14 - d * 0.5 + r.randf_range(-0.012, 0.004)), Vector3(0, 0, eg), g)
			var mz := madde(renk[r.randi() % renk.size()], 0.72)
			for s: float in [-1.0, 1.0]:
				blok(Vector3(0.003, h, d), Vector3(s * (en * 0.5 - 0.0015), h * 0.5, 0), mz, false, k)
			blok(Vector3(en, h, 0.004), Vector3(0, h * 0.5, d * 0.5), mz, false, k)
			blok(Vector3(en - 0.005, h - 0.010, d - 0.008), Vector3(0, h * 0.5, -0.004), madde("a3977c", 0.95), false, k)
			for c: float in [0.18, 0.80]:
				blok(Vector3(en * 1.02, 0.004, 0.005), Vector3(0, h * c, d * 0.5), madde("8a713c", 0.45, 0.6), false, k)
			x += en + 0.002
	for i in 4: # bağlanmış eski dosyalar
		blok(Vector3(0.24, 0.035, 0.31), Vector3(-0.34 + 0.01 * (i % 2), 0.41 + i * 0.037, 0.0), madde(["8a7a5c", "75684f", "93856a", "6b6250"][i], 0.95), false, g, Vector3(0, [2, -4, 1, 6][i], 0))
	blok(Vector3(0.012, 0.152, 0.318), Vector3(-0.34, 0.466, 0.0), madde("6d5636", 0.95), false, g)
	varlik("cardboard_box_01", Vector3(0.30, 0.40, -0.01), 90, [], Vector3.ZERO, g).scale = Vector3(0.72, 0.62, 0.72)

func _gramofon(yer: Vector3) -> void:
	var g := grup(yer, Vector3(0, -68, 0))
	var ah := madde("3a2114", 0.28)
	var pr := madde("a37a35", 0.27, 1.0)
	blok(Vector3(0.36, 0.13, 0.36), Vector3(0, 0.08, 0), ah, false, g)
	blok(Vector3(0.40, 0.022, 0.40), Vector3(0, 0.011, 0), ah, false, g)
	blok(Vector3(0.39, 0.018, 0.39), Vector3(0, 0.153, 0), ah, false, g)
	boru(0.140, 0.012, Vector3(0.0, 0.170, 0.02), madde("3d1c1a", 0.9), g)
	oynar["gramofon"] = g
	var pk := grup(Vector3(0, 0, 0.02), Vector3.ZERO, g)
	oynar["plak"] = pk
	boru(0.135, 0.004, Vector3(0, 0.178, 0), madde("0b0b0c", 0.20, 0.0, 0.0, 1.0), pk)
	for i in 9:
		var t := TorusMesh.new()
		t.inner_radius = 0.052 + i * 0.009
		t.outer_radius = t.inner_radius + 0.0012
		koy(t, Vector3(0.0006 * sin(i * 2.0), 0.1802, 0.0006), madde("1c1c1e", 0.15), pk)
	boru(0.042, 0.005, Vector3(0, 0.1788, 0), madde("8a3526", 0.6), pk)
	for i in 3: # etiketteki yazı: dönünce seçilir
		blok(Vector3(0.040 - i * 0.008, 0.0006, 0.0030), Vector3(0, 0.1815, 0.014 + i * 0.007), madde("cdbb8a", 0.6), false, pk)
	blok(Vector3(0.016, 0.0006, 0.016), Vector3(0, 0.1815, -0.024), madde("cdbb8a", 0.6), false, pk, Vector3(0, 45, 0))
	boru(0.004, 0.02, Vector3(0, 0.186, 0.02), pr, g)
	kivrim([Vector3(0.0, 0.17, -0.19), Vector3(0.0, 0.27, -0.22), Vector3(0.02, 0.34, -0.19)], 0.016, pr, g)
	var kl := grup(Vector3(0, 0.23, -0.19), Vector3.ZERO, g)
	oynar["kol"] = kl
	kivrim([Vector3.ZERO, Vector3(0.06, 0.005, 0.09), Vector3(0.09, -0.005, 0.19)], 0.009, pr, kl)
	boru(0.026, 0.014, Vector3(0.092, -0.018, 0.202), pr, kl, Vector3(90, 20, 0))
	boru(0.0009, 0.014, Vector3(0.094, -0.044, 0.206), pr, kl)
	var kr := grup(Vector3(0.18, 0.09, 0.03), Vector3.ZERO, g)
	oynar["kurma"] = kr
	hortum([Vector3.ZERO, Vector3(0.07, 0, 0), Vector3(0.07, -0.06, 0)], 0.006, pr, kr)
	boru(0.009, 0.034, Vector3(0.090, -0.06, 0), madde("2a1d16", 0.4), kr, Vector3(0, 0, 90))
	# boru: dilimli, ağzı kıvrık
	var pf := []
	for i in 22:
		var v := i / 21.0
		pf.append([0.015 + 0.045 * v + 0.21 * pow(v, 3.4), v * 0.48])
	pf.append([0.283, 0.474])
	var bm := madde("8f6428", 0.30, 1.0)
	bm = bm.duplicate()
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	koy(torna(pf, 12), Vector3(0.02, 0.33, -0.20), bm, g, Vector3(33, 12, 0))

func _husnu(yer: Vector3) -> void:
	var g := grup(yer)
	koy(torna([[0.0, 0.0], [0.075, 0.0], [0.095, 0.012], [0.135, 0.075], [0.142, 0.125], [0.125, 0.18], [0.098, 0.215], [0.106, 0.232]], 48), Vector3.ZERO, cam("d5e6ea", 0.13), g)
	var su := cam("4f7f86", 0.34)
	koy(torna([[0.0, 0.004], [0.073, 0.004], [0.092, 0.015], [0.131, 0.076], [0.137, 0.125], [0.126, 0.165], [0.0, 0.165]], 48), Vector3.ZERO, su, g)
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for i in 60:
		var a := r.randf() * TAU
		koy(_top(0.008), Vector3(cos(a), 0, sin(a)) * sqrt(r.randf()) * 0.072 + Vector3(0, 0.012, 0), madde(["6e665a", "8d8474", "4a4640"][i % 3], 0.6), g).scale.y = 0.7
	_balik = grup(Vector3(0, 0.10, 0), Vector3.ZERO, g)
	var t := madde("d9601c", 0.25)
	koy(_top(0.024), Vector3.ZERO, t, _balik).scale = Vector3(0.55, 0.80, 1.35)
	for s: float in [-1.0, 1.0]:
		koy(_top(0.0045), Vector3(s * 0.0105, 0.005, -0.021), madde("0a0a0a", 0.1), _balik)
		blok(Vector3(0.0015, 0.012, 0.016), Vector3(s * 0.013, -0.008, -0.004), t, false, _balik, Vector3(0, s * 40, s * 40))
	for a: float in [-28.0, 28.0]:
		blok(Vector3(0.0018, 0.014, 0.034), Vector3(0, tan(deg_to_rad(a)) * -0.017, 0.043), madde("e8843a", 0.3), false, _balik, Vector3(a, 0, 0))
	blok(Vector3(0.0018, 0.014, 0.026), Vector3(0, 0.020, 0.002), madde("e8843a", 0.3), false, _balik, Vector3(-12, 0, 0))

func _mantar() -> StandardMaterial3D:
	var m := madde("b08a62", 1.0, 0.0, 0.0, 9.0).duplicate() as StandardMaterial3D
	m.albedo_texture = load("res://gorsel/puruz.png")
	m.albedo_color = Color(0.60, 0.49, 0.36)
	m.uv1_scale = Vector3.ONE * 5.0
	return m

func _pano(yer: Vector3) -> void:
	var g := grup(yer, Vector3(0, -90, 0))
	var c := madde("3a281b", 0.5)
	blok(Vector3(1.40, 0.86, 0.02), Vector3.ZERO, _mantar(), false, g)
	for s: float in [-1.0, 1.0]:
		blok(Vector3(0.045, 0.94, 0.035), Vector3(s * 0.71, 0, 0.005), c, false, g)
		blok(Vector3(1.46, 0.045, 0.035), Vector3(0, s * 0.45, 0.005), c, false, g)
	# indirilen eski dosyanın mantarda bıraktığı solmamış yerler
	for p: Array in [[-0.46, 0.17, 0.17, 0.21, -4], [0.44, 0.19, 0.15, 0.19, 5], [-0.40, -0.21, 0.20, 0.14, 2], [0.40, -0.19, 0.19, 0.15, -3]]:
		var im := _mantar().duplicate() as StandardMaterial3D
		im.albedo_color = Color(0.50, 0.405, 0.29)
		blok(Vector3(p[2], p[3], 0.0010), Vector3(p[0], p[1], 0.0101), im, false, g, Vector3(0, 0, p[4]))
		koy(_top(0.0016), Vector3(p[0], p[1] + p[3] * 0.42, 0.0104), madde("120d09", 1.0), g)
	for i in 6: # boşta kalan iğneler
		koy(_top(0.0075), Vector3(0.52 + (i % 3) * 0.026 + 0.004 * sin(i * 3.0), -0.36 + (i / 3) * 0.024, 0.016), madde("b3261c" if i % 3 else "8a713c", 0.25), g)
	var pn := Pano.new()
	pn.d = self
	g.add_child(pn)
	oynar["pano"] = pn

func _isiklar() -> void:
	# masa lambası
	var m := spot(Vector3(PX + 0.46, 1.30, -1.36), Vector3(PX - 0.05, 0.75, -1.22), "ffbd76", 2.6, 4.5, 64)
	m.light_size = 0.03
	oynar["lamba"] = m
	m.light_volumetric_fog_energy = 1.0
	# sokaktan giren soğuk ışık, pencere çerçevesinin gölgesiyle
	var p := spot(Vector3(PX + 2.6, 4.6, -8.2), Vector3(PX - 0.9, 0.0, 0.7), "a9bde2", 30.0, 16.0, 24)
	oynar["sokak"] = p
	p.light_volumetric_fog_energy = 0.7
	p.shadow_blur = 1.6
	# tavan ampulü: zayıf, bütün odaya biraz sıcaklık
	var a := isik(Vector3(-0.9, Y - 0.20, 0.7), "ffc68c", 1.7, 7.5, true)
	a.light_specular = 0.3
	a.light_size = 0.04
	titret(a)
	oynar["ampul"] = a
	# karşı duvardan dönen loş dolgu: doğu duvarı büsbütün kararmasın
	var dg := isik(Vector3(1.7, 2.1, 0.3), "ffc490", 0.42, 3.4)
	dg.light_specular = 0.0
	oynar["dolgu"] = dg
	dg.light_volumetric_fog_energy = 0.0
	# ocağın üstündeki küçük ışık
	oynar["ocak_isik"] = isik(Vector3(-2.3, 1.62, 2.55), "ffb878", 0.8, 2.4)
	gi = VoxelGI.new()
	gi.size = Vector3(G + 0.5, Y + 0.4, D + 0.5)
	gi.position = Vector3(0, Y * 0.5, 0)
	gi.subdiv = VoxelGI.SUBDIV_128
	add_child(gi)
	var y := ReflectionProbe.new()
	y.size = Vector3(G + 0.1, Y + 0.1, D + 0.1)
	y.position = Vector3(0, Y * 0.5, 0)
	y.box_projection = true
	y.interior = true
	y.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	y.intensity = 0.7
	add_child(y)

func _su_mz() -> StandardMaterial3D:
	var m := cam("e4eef2", 0.55).duplicate() as StandardMaterial3D
	m.emission_enabled = true # kırılan ışığın yerine
	m.emission = Color("8fa4ad")
	m.emission_energy_multiplier = 0.18
	m.roughness = 0.05
	return m

# --- Ece'nin gelişi
const DEFTER := Vector3(PX + 0.12, 0.792, -0.98)   # masadaki cep defteri
const ECE_YERI := Vector3(-0.62, 0, 0.02)
const ESIK := Vector3(0.74, 0, 1.40)        # Deniz kapıyı açınca buraya çekilir, eşiği görür
const KENAR := Vector3(-0.10, 0, 2.08)      # Ece geçsin diye kenara çekildiği yer
const KARSI_YER := Vector3(-0.42, 0, 1.42)  # konuşurken durduğu yer

func _cekil(yer: Vector3, hiz := 1.1) -> Tween:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(oyuncu, "position", yer, clampf(oyuncu.position.distance_to(yer) / hiz, 0.4, 2.2))
	return t

func _ece_bekle(d: float) -> void:
	if ece:
		_ece_oyalan(d)
		return
	if _ece_geldi or not anlati or _koridor.disarida or _koridor.mesgul or _koridor.acik_mi():
		return
	if _mesguldu and not Arayuz.soz():
		_bakilan += 1
	_mesguldu = Arayuz.soz()
	if _mesguldu or oyuncu == null or oyuncu.kilitli:
		return
	_gecen += d
	if _calma < 0.0 and (_bakilan >= 4 or _gecen > 40.0): # girişteki iç ses de bir sayılır
		_calma = 0.0
		Oyun.bayrak["d_calindi"] = true
		(etkilesimler["d_kapi"] as Etkilesim).eylem = "Aç"
		Arayuz.bildir("Kapı çalınıyor")
	if _calma >= 0.0:
		_calma -= d
		if _calma <= 0.0:
			_calma = 11.0
			_cal()

func _cal() -> void:
	for i in 3:
		Ses.efekt_3b("kapi_vur", kapi, -6.0 - i)
		await get_tree().create_timer(0.34, false).timeout

func _olay(ad: String) -> void:
	if ad.begins_with("d_evrak_"):
		kullanim.evrak_basla(ad.trim_prefix("d_evrak_"))
	elif ad.begins_with("plak_"):
		kullanim.plak_sec(ad.trim_prefix("plak_"))
	elif ad == "d_ece_gir" and ece == null:
		_ece_gir.call_deferred()

## Baştan kurulur ki kapı açılırken oyun takılmasın.
func _ece_hazirla() -> void:
	_hazir = GercekEce.new()
	_hazir.position = Vector3(0.92, 0, D * 0.5 + 0.98)
	_hazir.rotation.y = PI
	_hazir.visible = false
	_hazir.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_hazir)

func _ece_gir() -> void:
	_ece_geldi = true
	_calma = -1.0 # kapı artık çalmıyor
	if _hazir == null:
		_ece_hazirla()
	ece = _hazir
	ece.visible = true
	ece.process_mode = Node.PROCESS_MODE_INHERIT
	kisiler["ece"] = ece
	ece.bakis = oyuncu.kamera
	oyuncu.kilitli = true
	Oyun.bayrak["d_ece_icerde"] = true
	while Arayuz.mesgul():
		await get_tree().process_frame
	if oyuncu.oturuyor:
		kullanim.kalk()
		await get_tree().create_timer(0.9, false).timeout
	kullanim.sigara_sondur()
	if yasam.sondu: # müşteri karanlığa alınmaz
		await kullanim.isiga_git(true)
	oyuncu.bak(Vector3(0.92, 1.45, D * 0.5 + 0.9))
	await _cekil(ESIK).finished
	_koridor.visible = true
	Ses.efekt_3b("kapi_ac", kapi)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(kapi, "rotation_degrees:y", -86.0, 1.5)
	await t.finished
	await get_tree().create_timer(0.5, false).timeout
	oyuncu.bak(ece.bas_konumu()) # kapı açılınca bakış kendiliğinden aşağı iner
	await get_tree().create_timer(0.7, false).timeout
	await Arayuz.diyalog("d_e_kapi", ece)
	oyuncu.kilitli = true
	oyuncu.bak(ece.bas_konumu())
	await _cekil(KENAR).finished
	ece.yuru([Vector3(0.88, 0, 2.3), Vector3(0.62, 0, 1.42), Vector3(-0.30, 0, 1.30), Vector3(-0.60, 0, 0.75), ECE_YERI])
	while ece.eylem == "yuru":
		oyuncu.bak(ece.bas_konumu())
		if ece.position.z < 1.7 and _koridor.visible and kapi.rotation_degrees.y < -80.0:
			t = create_tween().set_trans(Tween.TRANS_SINE)
			t.tween_property(kapi, "rotation_degrees:y", 0.0, 1.6)
			t.tween_callback(func() -> void:
				_koridor.visible = false
				Ses.efekt_3b("kapi_ac", kapi, -7.0))
		await get_tree().process_frame
	ece.don(KARSI_YER)
	_cekil(KARSI_YER, 0.8)
	await get_tree().create_timer(1.3, false).timeout
	oyuncu.kilitli = false
	await Arayuz.diyalog("d_e_bas", ece)
	var e := konusulan("ece", "d_e_son", Vector3(0.55, 1.35, 0.55))
	e.kosul = null
	_ece_kaldi = 0.0

## Konuşma bitince biraz oyalanır; son söz söylenince, vakti dolunca ya da Deniz çıkmak isteyince gider.
const OYALANMA := 12.0
var _ece_geldi := false
var _ece_kaldi := 0.0
var _ece_gidiyor := false

func _ece_oyalan(d: float) -> void:
	if _ece_gidiyor or not etkilesimler.has("d_e_son") or Arayuz.mesgul() or Arayuz.soz() or oyuncu.kilitli or _koridor.mesgul:
		return
	var k := kullanim
	if k.daktilo.acik or k.pano.acik or k._bardak_mesgul or (k.sol.mesgul and not k.kulluk.elde and not k.cop.tasiyor) or k.yer == "durbun": # elindeki işi bölmez
		return
	if Oyun.kosul("d_e_son_dendi"):
		_ece_kaldi = maxf(_ece_kaldi, OYALANMA - 2.0)
	_ece_kaldi += d
	if _ece_kaldi >= OYALANMA:
		ece_git()

func ece_git() -> void:
	if ece == null or _ece_gidiyor:
		return
	_ece_gidiyor = true
	var c := ece
	var son: Etkilesim = etkilesimler["d_e_son"]
	son.kosul = "d_yok" # vedadan sonra yeniden konuşulmaz
	oyuncu.kilitli = true
	if oyuncu.oturuyor: # ayağa kalkıp uğurlar
		kullanim.kalk()
		await get_tree().create_timer(0.9, false).timeout
		oyuncu.kilitli = true
	c.don(oyuncu.position)
	oyuncu.bak(c.bas_konumu())
	await get_tree().create_timer(0.9, false).timeout
	await Arayuz.diyalog("d_e_git", c)
	oyuncu.kilitli = true
	oyuncu.bak(c.bas_konumu())
	var yol: Array = [Vector3(-0.60, 0, 0.75), Vector3(-0.30, 0, 1.30), Vector3(0.62, 0, 1.50)]
	if _yolda(oyuncu.position):
		await _cekil(KENAR).finished
	c.yuru(yol)
	await _izle(c)
	c.don(kapi.global_position + Vector3(0.3, 0, 0), 0.5)
	await get_tree().create_timer(0.5, false).timeout
	_koridor.visible = true
	Ses.efekt_3b("kapi_ac", kapi)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(kapi, "rotation_degrees:y", -86.0, 1.5)
	await t.finished
	c.yuru([Vector3(0.88, 0, 2.3), Vector3(0.92, 0, D * 0.5 + 0.98)])
	await _izle(c)
	t = create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(kapi, "rotation_degrees:y", 0.0, 1.5)
	await t.finished
	Ses.efekt_3b("kapi_ac", kapi, -7.0)
	_koridor.visible = false
	kisiler.erase("ece")
	_konusanlar.erase(c)
	etkilesimler.erase("d_e_son")
	son.queue_free()
	ece = null
	c.queue_free()
	for b: String in ["d_ece_icerde", "d_calindi"]:
		Oyun.bayrak.erase(b)
	(etkilesimler["d_kapi"] as Etkilesim).eylem = "Aç"
	oyuncu.bak(null)
	oyuncu.kilitli = false
	_ece_gidiyor = false
	# merdivende uzaklaşır: karanlık basamağa iki kere basar
	for i in 7:
		for j in (2 if i % 3 == 2 else 1):
			Ses.efekt_3b("adim_ahsap%d" % (randi() % 4), kapi, -13.0 - i * 2.0)
			await get_tree().create_timer(0.22 if j == 0 and i % 3 == 2 else 0.45, false).timeout

## Gözü yürüyenin üstünde kalır.
func _izle(c: GercekEce) -> void:
	while c.eylem == "yuru":
		oyuncu.bak(c.bas_konumu())
		await get_tree().process_frame

## Ece'nin kapıya gideceği yolun üstünde mi, kanadın önünde mi?
func _yolda(p: Vector3) -> bool:
	var n := Vector2(p.x, p.z)
	var y: Array[Vector2] = [Vector2(ECE_YERI.x, ECE_YERI.z), Vector2(-0.60, 0.75), Vector2(-0.30, 1.30), Vector2(0.62, 1.50), Vector2(0.90, 2.9)]
	for i in y.size() - 1:
		if n.distance_to(Geometry2D.get_closest_point_to_segment(n, y[i], y[i + 1])) < 0.62:
			return true
	return n.x > 0.2 and n.y > 1.8

func _etkilesimler() -> void:
	kullanim = Kullanim.new()
	kullanim.d = self
	kullanim.daktilo = oynar["daktilo"]
	kullanim.pano = oynar["pano"]

func basla() -> void:
	oyuncu_koy(Vector3(0.75, 0, 2.2), 8, "ahsap")
	var b := GercekDeniz.new() # menüde seçilen karakter
	b.d = self
	oyuncu.beden_kur(b)
	oyuncu.kamera.fov = 68
	add_child(kullanim)
	yasam = DaireYasam.new()
	yasam.d = self
	add_child(yasam)
	_koridor.etkilesimler()
	Ses.muzik("buro", 3.0, true, -12.0)
	Ses.ortam({"ruzgar_dongu": -25.0, "saat_dongu": -29.0, "yagmur_ic_dongu": -14.0})
	_pisir.call_deferred()
	if anlati:
		_ece_hazirla()
		if not KarakterDeposu.ad_secildi:
			await Arayuz.ad_sor()
		giris("d_giris", "", 2.5)

func _pisir() -> void:
	if ResourceLoader.exists(GI_YOLU):
		gi.data = load(GI_YOLU)
	else:
		gi.bake(self)
	gi.data.energy = 1.6
	gi.data.use_two_bounces = true

func _process(d: float) -> void:
	_t += d
	_ece_bekle(d)
	var a := _t * 0.5
	yem = maxf(yem - d, 0.0)
	_yem_k = lerpf(_yem_k, 1.0 if yem > 0.0 else 0.0, 1.0 - exp(-2.0 * d))
	_balik.position = Vector3(cos(a) * 0.062, 0.095 + 0.022 * sin(_t * 0.37), sin(a) * 0.062).lerp(Vector3(cos(a) * 0.03, 0.148 + 0.004 * sin(_t * 9.0), sin(a) * 0.03), _yem_k)
	_balik.rotation = Vector3(0, -a + PI + 0.10 * sin(_t * 7.0), 0)
	_neon.light_energy = 3.0 if fmod(_t, 9.0) > 0.35 or fmod(_t * 13.0, 1.0) > 0.5 else 0.4
