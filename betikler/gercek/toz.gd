class_name DaireToz
extends Node3D
## Dairenin tozu: ışıkta asılı zerreler, köşelerde biriken toz, ara sıra kalkıp inen küçük bulutlar.

const KOSELER := [Vector3(-3.33, 0, 1.22), Vector3(3.22, 0, 2.75), Vector3(3.2, 0, -2.75), Vector3(-3.22, 0, -2.78)]
const YONLER := [[1, -1], [-1, -1], [-1, 1], [1, 1]] # köşeden odaya doğru x, z
var d: Daire
var kalkis := 0              ## kaç kez toz kalktı (sınama okur)
var _bulut: Array = []       ## köşe başına [bulut, zerre, kalan süre]
var _koltuk: GPUParticles3D
var _son := Vector3.INF

func _ready() -> void:
	# havada asılı zerreler: yalnız lambanın, ampulün ve pencerenin ışığında seçilir
	Zerre.yap(self, Vector3(0, 1.35, 0), {"kutu": Vector3(3.2, 1.2, 2.7), "adet": 260, "omur": 16.0, "hiz": 0.012, "yayil": 180.0, "cekim": Vector3(0, -0.0012, 0), "girdap": 0.10, "girdap_olcek": 1.4,
		"boy": 0.0055, "bulut": 0.0, "renk": Color(1.0, 0.95, 0.86, 0.55), "isik": 0.55, "dogus": 0.3, "onceden": true, "alan": 3.6, "yakin_a": 0.12, "yakin_b": 0.5})
	for i in KOSELER.size():
		var k: Vector3 = KOSELER[i]
		var y: Array = YONLER[i]
		var q := QuadMesh.new()
		q.size = Vector2(0.62, 0.62)
		var m := ShaderMaterial.new()
		m.shader = preload("res://golgelendirici/toz_birikinti.gdshader")
		m.set_shader_parameter("gurultu", preload("res://gorsel/gurultu.png"))
		m.set_shader_parameter("tohum", i * 0.31)
		var n := MeshInstance3D.new()
		n.mesh = q
		n.material_override = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		# UV'nin sıfır köşesi duvar köşesine gelsin
		n.position = k + Vector3(y[0] * 0.27, 0.004, y[1] * 0.27)
		n.rotation_degrees = Vector3(-90, {[1, 1]: 0, [-1, 1]: -90, [-1, -1]: 180, [1, -1]: 90}[y], 0)
		add_child(n)
		var ic := Vector3(y[0], 0, y[1]).normalized()
		var b := Zerre.yap(self, k + ic * 0.22 + Vector3(0, 0.03, 0), {"kutu": Vector3(0.18, 0.01, 0.18), "adet": 22, "omur": 6.0, "tek": true, "acik": false, "patlama": 0.75, "yon": (Vector3.UP * 1.6 + ic * 0.6).normalized(), "yayil": 32.0,
			"hiz": 0.24, "fren": 0.075, "cekim": Vector3(0, -0.018, 0), "girdap": 0.35, "boy": 0.52, "bas": 0.45, "renk": Color(0.86, 0.74, 0.58, 0.05), "isik": 0.5, "dogus": 0.22, "alan": 1.2})
		var z := Zerre.yap(self, k + ic * 0.22 + Vector3(0, 0.02, 0), {"kutu": Vector3(0.2, 0.01, 0.2), "adet": 34, "omur": 6.5, "tek": true, "acik": false, "patlama": 0.7, "yon": (Vector3.UP * 1.8 + ic * 0.6).normalized(), "yayil": 38.0,
			"hiz": 0.20, "fren": 0.075, "cekim": Vector3(0, -0.028, 0), "girdap": 0.4, "boy": 0.0075, "bulut": 0.0, "renk": Color(0.95, 0.88, 0.76, 0.8), "isik": 0.6, "dogus": 0.1, "alan": 1.2})
		_bulut.append([b, z, randf_range(3.0, 22.0)])
	_koltuk = Zerre.yap(self, Vector3.ZERO, {"kutu": Vector3(0.24, 0.02, 0.24), "adet": 46, "omur": 4.5, "tek": true, "acik": false, "patlama": 0.92, "yayil": 70.0, "hiz": 0.24, "fren": 0.13, "cekim": Vector3(0, -0.02, 0), "girdap": 0.4,
		"boy": 0.0075, "bulut": 0.0, "renk": Color(0.96, 0.9, 0.8, 0.75), "isik": 0.6, "alan": 1.4})

func kaldir(i: int) -> void:
	for k in 2:
		(_bulut[i][k] as GPUParticles3D).restart()
	_bulut[i][2] = randf_range(9.0, 34.0)
	kalkis += 1

## Oturulan kumaştan çıkan toz.
func otur(yer: Vector3) -> void:
	_koltuk.position = yer
	_koltuk.restart()

func _process(dt: float) -> void:
	for i in _bulut.size():
		_bulut[i][2] -= dt
		if _bulut[i][2] <= 0.0:
			kaldir(i)
	if d.oyuncu and _son != Vector3.INF: # yanından hızlı geçince de kalkar
		var h := d.oyuncu.position.distance_to(_son) / maxf(dt, 0.001)
		for i in _bulut.size():
			if h > 1.2 and _bulut[i][2] > 1.5 and _bulut[i][2] < 26.0 and d.oyuncu.position.distance_to(KOSELER[i]) < 1.0:
				_bulut[i][2] = 0.15
	if d.oyuncu:
		_son = d.oyuncu.position
