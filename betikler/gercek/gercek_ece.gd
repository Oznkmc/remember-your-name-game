class_name GercekEce
extends Kisi
## Gerçekçi Ece. Diyalog kutusu Kisi beklediği için ondan türer, ama bedeni tümüyle ayrıdır (araclar/gercek_ece.py).

const YURUME := 0.651   # basan ayağın hızı; gövde bundan hızlı ya da yavaş giderse ayak kayar
const TEMPO := 1.35     # çocuk adımı: kısa ve sık
var oynatici: AnimationPlayer
var isk: Skeleton3D
var bakilan := Vector3.INF
var bakiyor := 0.0
var _bas := Vector3.ZERO
var _z := 0.0
var _uclar: Array = []       ## atkı uçları: [kemik, açı, hız]
var _eski := Vector3.ZERO
var _son := ""
var _yol: Curve3D
var _gidilen := 0.0
var _adim := 0
signal vardi

func _ready() -> void:
	kisi_id = "ece"
	tanim = JSON.parse_string(FileAccess.get_file_as_string("res://veri/kisiler.json"))["ece"]
	_govde()
	var n: Node3D = (load("res://modeller/ece/ece.glb") as PackedScene).instantiate()
	add_child(n)
	isk = n.find_children("*", "Skeleton3D", true, false)[0]
	oynatici = n.find_children("*", "AnimationPlayer", true, false)[0]
	oynatici.playback_default_blend_time = 0.35
	_z = randf() * 10.0
	var kumas := func(doku: String, renk: String, metre: float, derin: float, tuy: float, kazanc: float) -> ShaderMaterial:
		var m := ShaderMaterial.new()
		m.shader = load("res://golgelendirici/kumas_gercek.gdshader")
		for a: Array in [["d_renk", "diff"], ["d_norm", "nor_gl"], ["d_arm", "arm"]]:
			m.set_shader_parameter(a[0], load("res://varliklar/polyhaven/%s/textures/%s_%s_1k.jpg" % [doku, doku, a[1]]))
		m.set_shader_parameter("gurultu", load("res://gorsel/gurultu.png"))
		m.set_shader_parameter("boya", Color(renk))
		m.set_shader_parameter("metre", metre)
		m.set_shader_parameter("derin", derin)
		m.set_shader_parameter("tuy", tuy)
		m.set_shader_parameter("kazanc", kazanc)
		return m
	var resim := func(ad: String, nor: String, puruz: float) -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://gorsel/ece/%s.png" % ad)
		if nor != "":
			m.normal_enabled = true
			m.normal_texture = load("res://gorsel/ece/%s.png" % nor)
		m.roughness = puruz
		m.metallic_specular = 0.35
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		return m
	var ks: StandardMaterial3D = resim.call("kese_renk", "kese_nor", 0.88)
	ks.cull_mode = BaseMaterial3D.CULL_DISABLED
	ks.backlight_enabled = true
	ks.backlight = Color(0.10, 0.06, 0.03)
	var el: StandardMaterial3D = resim.call("deri", "", 0.55)
	el.subsurf_scatter_enabled = true
	el.subsurf_scatter_strength = 0.25
	var ay: StandardMaterial3D = resim.call("ayakkabi_renk", "ayakkabi_nor", 0.5)
	ay.albedo_color = Color("6e5f58")
	var dg := StandardMaterial3D.new()
	dg.albedo_color = Color("2a1d15")
	dg.roughness = 0.3
	var mz := {"Palto": kumas.call("poly_wool_herringbone", "8d99a6", 0.24, 1.0, 0.35, 1.15), "Pantolon": kumas.call("jersey_melange", "4a4450", 0.24, 0.8, 0.2, 1.3),
		"Atki": kumas.call("knitted_fleece", "c04a3c", 0.16, 1.3, 0.5, 2.0), "Kese": ks, "Eller": el, "Ayakkabi": ay, "Dugme": dg}
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		m.material_override = mz[String(m.name)]
		m.gi_mode = GeometryInstance3D.GI_MODE_STATIC # ışığı alır; DYNAMIC her kare 3,5 ms tutuyor
	for a in ["atki1", "atki2"]:
		_uclar.append([isk.find_bone(a), Vector2.ZERO, Vector2.ZERO])
	oynatici.mixer_applied.connect(_ekle)
	_eski = global_position

func _process(d: float) -> void:
	_z += d
	_ilerle(d)
	var h := "konus" if konusuyor and eylem == "dur" else eylem
	if h != _son:
		_son = h
		oynatici.play(h, -1.0, TEMPO if h == "yuru" else 1.0)
	bakiyor = move_toward(bakiyor, 1.0 if bakis and eylem != "yuru" else (0.5 if bakis else 0.0), d * 1.2)
	# atkı uçları: gövde ivmelenince geride kalır, adımla sallanır
	var v := (global_position - _eski) / maxf(d, 0.001)
	_eski = global_position
	var y := global_basis.inverse() * v
	for i in 2:
		var u: Array = _uclar[i]
		var hf := Vector2(clampf(y.z, 0.0, 1.5) * -0.05 + 0.02 * sin(_z * 1.1 + i), clampf(-y.x, -1.0, 1.0) * 0.14 + (0.07 * sin(_z * TAU / 1.333 + 0.5 - i * 0.7) if eylem == "yuru" else 0.008 * sin(_z * 0.9 + i)))
		u[2] += ((hf - u[1]) * 60.0 - (u[2] as Vector2) * 6.0) * minf(d, 0.03)
		u[1] += u[2] * minf(d, 0.03)

## Oyuncu içinden geçemesin.
func _govde() -> void:
	var b := AnimatableBody3D.new()
	var s := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.20
	c.height = 1.30
	s.shape = c
	s.position.y = 0.66
	b.sync_to_physics = false
	b.collision_mask = 0
	b.add_child(s)
	add_child(b)

## Noktalardan geçen yumuşak bir yolda yürür; bitince "vardi" yayılır.
func yuru(noktalar: Array) -> void:
	_yol = Curve3D.new()
	_yol.bake_interval = 0.05
	var n: Array = [position] + noktalar
	for i in n.size():
		var t: Vector3 = (n[mini(i + 1, n.size() - 1)] - n[maxi(i - 1, 0)]) * (0.2 if i > 0 and i < n.size() - 1 else 0.0)
		_yol.add_point(n[i], -t, t)
	_gidilen = 0.0
	_adim = 0
	eylem = "yuru"

func _ilerle(d: float) -> void:
	if _yol == null:
		return
	var uz := _yol.get_baked_length()
	_gidilen = minf(_gidilen + YURUME * TEMPO * d, uz)
	position = _yol.sample_baked(_gidilen, true)
	var y := _yol.sample_baked(minf(_gidilen + 0.12, uz), true) - _yol.sample_baked(maxf(minf(_gidilen, uz - 0.12), 0.0), true)
	rotation.y = lerp_angle(rotation.y, atan2(y.x, y.z), 1.0 - exp(-7.0 * d))
	if int(_gidilen / 0.434) > _adim: # bir adım: yarım döngüde alınan yol
		_adim += 1
		Ses.efekt_3b("adim_ahsap%d" % (randi() % 4), self, -17.0)
	if _gidilen >= uz:
		_yol = null
		eylem = "dur"
		vardi.emit()

## Olduğu yerde bir noktaya döner.
func don(nokta: Vector3, sure := 0.9) -> void:
	var y := nokta - global_position
	var h := rotation.y + angle_difference(rotation.y, atan2(y.x, y.z))
	create_tween().tween_property(self, "rotation:y", h, sure).set_trans(Tween.TRANS_SINE)

## Hareketin üstüne eklenenler: baş oyuncuya döner, ruh hâli boyna yansır, atkı sallanır.
func _ekle() -> void:
	var b := isk.find_bone("head")
	var by := isk.find_bone("neck")
	var hed := Vector3.ZERO
	if bakis and is_instance_valid(bakis):
		var y := isk.global_transform.affine_inverse() * (bakis as Node3D).global_position - isk.get_bone_global_pose(b).origin - Vector3(0, 0.12, 0)
		hed = Vector3(clampf(-atan2(y.y, Vector2(y.x, y.z).length()), -0.62, 0.4), clampf(atan2(y.x, y.z), -1.05, 1.05), 0) if y.z > -0.25 else Vector3.ZERO
	_bas = _bas.lerp(hed * bakiyor, 0.06)
	var r := _bas + bas_ek * PI / 180.0 + Vector3(0.018 * sin(_z * 0.7), 0.03 * sin(_z * 0.43), 0.012 * sin(_z * 0.9))
	if konusuyor:
		r += Vector3(0.035 * sin(_z * 5.1) * sin(_z * 1.3), 0, 0.03 * sin(_z * 2.3))
	for k: Array in [[by, 0.4], [b, 0.6]]:
		isk.set_bone_pose_rotation(k[0], (Basis.from_euler(r * k[1]).get_rotation_quaternion() * isk.get_bone_pose_rotation(k[0])).normalized())
	for i in 2:
		isk.set_bone_pose_rotation(_uclar[i][0], Quaternion.from_euler(Vector3(_uclar[i][1].x, 0, _uclar[i][1].y)))

## Konuşurken bakılan yer: göğsü. Böylece yüzü, alttaki tutanağın üstünde kalır.
func bas_konumu() -> Vector3:
	return isk.global_transform * isk.get_bone_global_pose(isk.find_bone("head")).origin - Vector3(0, 0.28, 0)
