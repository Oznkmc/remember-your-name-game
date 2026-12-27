class_name DumanTeli
extends MeshInstance3D
## Yanan sigaranın ucundan çıkan duman: önce ip gibi düz yükselir, sonra kıvrılıp açılır, sonra dağılır.

const OMUR := 2.9
const SIKLIK := 1.0 / 34.0
var yanik := false
var guc := 1.0
var malzeme := ShaderMaterial.new()
var _n: Array[PackedFloat32Array] = [] ## x, y, z, yaş, doğuş zamanı
var _t := 0.0
var _birik := 0.0
var _son := Vector3.INF
var _ag := ArrayMesh.new()

func _init() -> void:
	malzeme.shader = preload("res://golgelendirici/duman_teli.gdshader")
	malzeme.set_shader_parameter("gurultu", preload("res://gorsel/gurultu.png"))
	mesh = _ag
	material_override = malzeme
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	top_level = true
	custom_aabb = AABB(Vector3.ONE * -8.0, Vector3.ONE * 16.0)

## uc: sigaranın yanan ucu (dünya)
func ilerle(d: float, uc: Vector3) -> void:
	_t += d
	global_transform = Transform3D.IDENTITY
	for i in range(_n.size() - 1, -1, -1):
		var p := _n[i]
		p[3] += d
		if p[3] > OMUR:
			_n.remove_at(i)
			continue
		var y := p[3]
		var k := smoothstep(0.35, 1.7, y) # ilk karış düzgün akar, sonra bozulur
		var a := p[1] * 17.0 - _t * 1.9
		var b := p[1] * 31.0 - _t * 2.7
		p[0] += (0.010 + k * (0.062 * sin(a + 1.3 * sin(_t * 0.7)) + 0.034 * sin(b + p[2] * 9.0))) * d
		p[2] += k * (0.058 * cos(a * 0.9 + 0.8) + 0.030 * sin(b * 1.1 + p[0] * 9.0)) * d
		p[1] += (0.145 - 0.045 * k + 0.018 * k * sin(a * 1.4)) * d
		_n[i] = p
	if yanik:
		_birik += d
		var adet := int(_birik / SIKLIK)
		_birik -= adet * SIKLIK
		for i in adet: # hızlı el hareketinde boşluk kalmasın
			var y := (adet - 1 - i) * SIKLIK + _birik
			var yer := uc if _son == Vector3.INF else uc.lerp(_son, clampf(y / maxf(d, 0.001), 0.0, 1.0))
			_n.append(PackedFloat32Array([yer.x, yer.y + 0.145 * y, yer.z, y, _t - y]))
		_son = uc
	else:
		_son = Vector3.INF
		_birik = 0.0
	_ciz()

func _ciz() -> void:
	_ag.clear_surfaces()
	var n := _n.size()
	var kam := get_viewport().get_camera_3d()
	if n < 4 or kam == null:
		return
	var goz := kam.global_position
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var u := PackedVector2Array()
	var w := PackedVector2Array()
	for i in n:
		var p := Vector3(_n[i][0], _n[i][1], _n[i][2])
		var a := _n[maxi(i - 1, 0)]
		var b := _n[mini(i + 1, n - 1)]
		var tg := Vector3(a[0] - b[0], a[1] - b[1], a[2] - b[2])
		var yan := tg.cross(goz - p).normalized()
		var y := _n[i][3] / OMUR
		var bk := _n[i][4]
		# şerit kendi ekseninde döner: kâh incecik, kâh tül gibi
		var en := 0.0016 + 0.030 * pow(y, 1.25) * (0.50 + 0.50 * absf(sin(bk * 2.1 + y * 3.0)))
		var al := guc * smoothstep(0.0, 0.03, y) * (1.0 - smoothstep(0.45, 1.0, y)) * lerpf(0.62, 0.26, smoothstep(0.0, 0.5, y))
		if n > 1 and (absf(_n[i][4] - a[4]) > 0.2 or absf(_n[i][4] - b[4]) > 0.2):
			al = 0.0
		for s in 2:
			v.append(p + yan * en * (0.5 - s))
			c.append(Color(0.80, 0.85, 0.95, al))
			u.append(Vector2(s, y))
			w.append(Vector2(0, bk))
	var d := []
	d.resize(Mesh.ARRAY_MAX)
	d[Mesh.ARRAY_VERTEX] = v
	d[Mesh.ARRAY_COLOR] = c
	d[Mesh.ARRAY_TEX_UV] = u
	d[Mesh.ARRAY_TEX_UV2] = w
	_ag.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, d)
