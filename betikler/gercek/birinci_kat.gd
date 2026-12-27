class_name BirinciKat
extends Node3D
## Pansiyonun birinci kat koridoru: ses çıkmasın diye duvarları kapitone kadifeyle kaplanmış "sessiz kat".
## Düğüm döşemesinin yüksekliğindedir (y -3.2); içindeki ölçüler üçüncü katınkiyle aynıdır, iki kat üst üste oturur.
## Fikir pansiyon.gd'deki kadife kattan gelir. Bu katta iç ses yoktur; kapıların ardındakiler konuşur.

const X0 := DaireKoridor.X0
const X1 := DaireKoridor.X1
const Z0 := DaireKoridor.Z0
const Z1 := DaireKoridor.Z1
const Y := DaireKoridor.Y
const ZO := (Z0 + Z1) * 0.5
const KAP := 1.30            ## kapitonenin üst kenarı
const YOL := 0.72            ## yol halısının yarı eni
const K11 := -4.5
const K12 := -2.15
const K13 := 0.9
const K14 := 3.15
const SAATLER := [[-3.02, 1.86, 0], [-2.36, 1.72, 1], [-1.72, 1.93, 2], [-1.08, 1.76, 3]]
const LEGEN := Vector3(4.42, 0, 4.10)
const CAM_Z := 4.20          ## uçtaki pencerenin ortası

var k: DaireKoridor
var d: Daire
var a: DaireAyrinti
var _r := RandomNumberGenerator.new()
var _p := {}
var _tik: AudioStreamPlayer3D
var _damla: MeshInstance3D
var _damla_t := 1.5
var _perdeler: Array[Node3D] = []
var _perde_acik := false
var _ay: SpotLight3D
var _tabla: Node3D
var _kol: Node3D
var _donus := 0.0
var _doner := false
var _hisir: AudioStreamPlayer3D
var _mesgul := false
var _dinliyor := false

func kur() -> void:
	_r.seed = 11
	_kabuk()
	_kapilar()
	k.asansor_kapisi(self, "1")
	_inis_kapisi()
	_saatler()
	_yatak()
	_yastiklik()
	_kose()
	_sizinti()
	_pencere()
	_borular()
	_isiklar()
	k._birlestir(self)
	visible = false

func _ayri(n: Node3D) -> Node3D:
	return k._ayri(n)

# ------------------------------------------------------------------ maddeler
## Yıpranmış madde: [boya, astar, dökülme, pas, pürüz, metal, tür]
func esk(ad: String, m: StandardMaterial3D, q: Array) -> ShaderMaterial:
	if not _p.has(ad):
		_p[ad] = k._eski_mz(m, q)
	return _p[ad]

func _ahsap() -> Material: return esk("ah", d.madde("35291f", 0.45), ["4a2a22", "8a7458", -0.010, 0, 0.60, 0.0, 0])
func _pirinc() -> Material: return esk("pr", d.madde("8a6a34", 0.32, 1.0), ["94784a", "5c5438", -0.010, 2, 0.46, 0.5, 0])
func _demir() -> Material: return esk("dm", d.madde("2b2d2f", 0.45, 0.75), ["4c4a46", "5e3a2c", -0.010, 1, 0.55, 0.25, 0])
func _siva() -> Material: return d.dokulu("worn_plaster_wall", "2k", 1.8, "857a74")

func _bez(ad: String, renk: String) -> ShaderMaterial:
	return esk("bez" + ad, a._iki_yuz(d.dokulu("rough_linen", "1k", 0.24, renk)), [renk, "", 0.0, 0, 1.0, 0.0, 4])

func kadife(renk := Color(0.270, 0.098, 0.118), olcu := Vector2(0.24, 0.30), kab := 0.030, eski := 1.0) -> ShaderMaterial:
	var ad := "kd%s%s%s%s" % [renk, olcu, kab, eski]
	if not _p.has(ad):
		var m := ShaderMaterial.new()
		m.shader = load("res://golgelendirici/kapitone.gdshader")
		m.set_shader_parameter("gurultu", load("res://gorsel/gurultu.png"))
		m.set_shader_parameter("boya", renk)
		m.set_shader_parameter("olcu", olcu)
		m.set_shader_parameter("kabarik", kab)
		m.set_shader_parameter("eski", eski)
		_p[ad] = m
	return _p[ad]

## Kapitone levha: +z'ye bakan düzlem, sık örgülü; desen metreyle gider.
func _kapitone(boy: Vector2, bas: Vector2, mz: Material, yer: Vector3, don: Vector3, eb: Node3D) -> MeshInstance3D:
	var nx := maxi(int(boy.x / 0.030), 2)
	var ny := maxi(int(boy.y / 0.030), 2)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in ny + 1:
		for i in nx + 1:
			var q := Vector2(float(i) / nx, float(j) / ny) * boy
			st.set_uv(bas + q)
			st.set_normal(Vector3.BACK)
			st.set_tangent(Plane(1, 0, 0, 1))
			st.add_vertex(Vector3(q.x - boy.x * 0.5, q.y - boy.y * 0.5, 0))
	for j in ny:
		for i in nx:
			var b := j * (nx + 1) + i
			for x: int in [b, b + nx + 1, b + 1, b + 1, b + nx + 1, b + nx + 2]:
				st.add_index(x)
	var n := d.koy(st.commit(), yer, mz, eb, don)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin = 0.05
	return _ayri(n)

## İçi dolu, köşeleri çekik yastık.
func yastik(boy: Vector3, yer: Vector3, don: Vector3, mz: Material, eb: Node3D, tohum := 1, bel := 0.0) -> MeshInstance3D:
	var g := a._gur(tohum, 1.0)
	return d.koy(a._yuzey(44, 22, func(u: float, v: float) -> Vector3:
		var t := u * TAU
		var f := v * PI
		var s := pow(maxf(sin(f), 0.0), 0.55)
		var x := signf(cos(t)) * pow(absf(cos(t)), 0.50) * s
		var z := signf(sin(t)) * pow(absf(sin(t)), 0.50) * s
		var y := signf(cos(f)) * pow(absf(cos(f)), 0.75) * (1.0 - 0.72 * pow(maxf(absf(x), absf(z)), 4.0))
		var kv := g.get_noise_3d(x * 1.6, y * 0.8, z * 1.6) * 0.20 + g.get_noise_3d(x * 5.0, y * 2.0, z * 5.0) * 0.07
		y *= (1.0 + kv) * (1.0 - bel * exp(-x * x / 0.012)) # ipin sıktığı yer
		x *= 1.0 - 0.05 * absf(g.get_noise_2d(z * 3.0, 4.0))
		return Vector3(x, y, z * (1.0 - bel * 0.25 * exp(-x * x / 0.012))) * boy * 0.5), yer, mz, eb, don)

func _engel(boy: Vector3, yer: Vector3) -> void:
	k._engel(boy, yer, self)

func _ekle(id: String, ad: String, yer: Vector3, boy: Vector3, ey: String, yap := Callable()) -> Etkilesim:
	return k._ekle(id, ad, yer, boy, ey, yap, self)

# ------------------------------------------------------------------ duvar, döşeme, tavan
func _duvar_mz() -> ShaderMaterial:
	var m := d._duvar_mz().duplicate() as ShaderMaterial
	m.set_shader_parameter("boya", Color(0.46, 0.40, 0.38))
	m.set_shader_parameter("yirtik", 0.600)
	m.set_shader_parameter("taban", -DaireKoridor.KAT_BOY)
	return m

func _kabuk() -> void:
	var dv := _duvar_mz()
	var sv := _siva()
	var ah := _ahsap()
	var pr := _pirinc()
	var gen := X1 - X0
	var orta := (X0 + X1) * 0.5
	var AS := DaireKoridor.ASN
	var AK := DaireKoridor.ASN_K
	var zm := esk("zemin", d.dokulu("old_wooden_floor_01", "2k", 2.0, "8a9390", 0.72), ["94867a", "", 0.0, 0, 0.80, 0.0, 1])
	d.blok(Vector3(gen + 1.4, 0.2, Z1 - Z0 + 0.3), Vector3(orta - 0.6, -0.1, ZO + 0.05), zm, true, self)
	d.blok(Vector3(gen, 0.14, Z1 - Z0), Vector3(orta, Y + 0.07, ZO), sv, false, self)
	# kuzey
	for q: Array in [[X0, AS - AK], [AS + AK, X1]]:
		d.blok(Vector3(q[1] - q[0], Y, 0.06), Vector3((q[0] + q[1]) * 0.5, Y * 0.5, Z0), dv, true, self)
	d.blok(Vector3(AK * 2.0, Y - 2.15, 0.06), Vector3(AS, (Y + 2.15) * 0.5, Z0), dv, false, self)
	# güney ve pencereli uç
	d.blok(Vector3(gen, Y, 0.3), Vector3(orta, Y * 0.5, Z1 + 0.15), dv, true, self)
	_engel(Vector3(0.3, Y, Z1 - Z0 + 0.4), Vector3(X1 + 0.15, Y * 0.5, ZO))
	var cz := CAM_Z
	for q: Array in [[Z0 - 0.2, cz - 0.42, 0.0, Y], [cz + 0.42, Z1 + 0.2, 0.0, Y], [cz - 0.42, cz + 0.42, 0.0, 0.92], [cz - 0.42, cz + 0.42, 2.18, Y]]:
		d.blok(Vector3(0.3, q[3] - q[2], q[1] - q[0]), Vector3(X1 + 0.15, (q[2] + q[3]) * 0.5, (q[0] + q[1]) * 0.5), dv, false, self)
	# kapitone: kapılarda kesilir, üstü ahşap başlıklı, pirinç çivili
	var kd := kadife()
	var kuzey := [[X0 + 0.09, AS - AK - 0.12], [AS + AK + 0.12, K11 - 0.62], [K11 + 0.62, K13 - 0.62], [K13 + 0.62, X1]]
	var guney := [[X0 + 0.09, K12 - 0.62], [K12 + 0.62, K14 - 0.62], [K14 + 0.62, X1]]
	for t: Array in [[kuzey, Z0 + 0.034, 1.0], [guney, Z1 - 0.004, -1.0]]:
		for q: Array in t[0]:
			var g: float = q[1] - q[0]
			if g < 0.05:
				continue
			var c: float = (q[0] + q[1]) * 0.5
			var yz: float = t[2]
			_kapitone(Vector2(g, KAP - 0.12), Vector2(q[0] if yz > 0.0 else -q[1], 0.12), kd, Vector3(c, (KAP + 0.12) * 0.5, t[1]), Vector3(0, 0.0 if yz > 0.0 else 180.0, 0), self)
			d.blok(Vector3(g, 0.036, 0.070), Vector3(c, KAP + 0.012, t[1] + yz * 0.030), ah, false, self)
			d.blok(Vector3(g, 0.012, 0.050), Vector3(c, KAP - 0.012, t[1] + yz * 0.030), pr, false, self)
			d.blok(Vector3(g, 0.14, 0.046), Vector3(c, 0.07, t[1] + yz * 0.018), ah, false, self)
			for x: float in [q[0] + 0.012, q[1] - 0.012]:
				d.blok(Vector3(0.024, KAP - 0.12, 0.046), Vector3(x, (KAP + 0.12) * 0.5, t[1] + yz * 0.018), ah, false, self)
		d.blok(Vector3(gen, 0.09, 0.09), Vector3(orta, Y - 0.045, t[1] + t[2] * 0.040), sv, false, self)
		d.blok(Vector3(gen, 0.030, 0.026), Vector3(orta, Y - 0.105, t[1] + t[2] * 0.012), ah, false, self)
	_kapitone(Vector2(Z1 - Z0, 0.92 - 0.12), Vector2(7.0, 0.12), kd, Vector3(X1 - 0.004, 0.52, ZO), Vector3(0, -90, 0), self)
	d.blok(Vector3(0.046, 0.14, Z1 - Z0), Vector3(X1 - 0.022, 0.07, ZO), ah, false, self)
	# duvardan duvara yakın, kalın yol halısı; kenarı bordürlü, üst üste iki kat serilmiş
	var h1 := esk("hali1", d.dokulu("dirty_carpet", "1k", 0.6, "a85a4e"), ["83434a", "", 0.0, 0, 1.0, 0.0, 2])
	var h2 := esk("hali2", d.dokulu("dirty_carpet", "1k", 0.6, "c8a08c"), ["b0726c", "", 0.0, 0, 1.0, 0.0, 2])
	d.blok(Vector3(gen - 0.12, 0.014, YOL * 2.0), Vector3(orta + 0.02, 0.007, ZO + 0.02), h1, false, self)
	d.blok(Vector3(gen - 0.40, 0.017, YOL * 2.0 - 0.26), Vector3(orta + 0.02, 0.0085, ZO + 0.02), h2, false, self)
	# ağız: pervaz
	for z: float in [Z0 + 0.06, Z1 - 0.03]:
		d.blok(Vector3(0.16, Y, 0.07), Vector3(X0, Y * 0.5, z), ah, false, self)
	d.blok(Vector3(0.16, 0.22, Z1 - Z0), Vector3(X0, Y - 0.11, ZO), ah, false, self)
	# lekeler: üstteki karın altı, boru boyları
	for q: Array in [[4.65, 4.22, 2.4, 1.0], [-2.9, 4.75, 1.2, 0.7], [1.0, 3.9, 1.0, 0.5]]:
		_ayri(a._leke(0, Vector3(q[0], Y - 0.0035, q[1]), Vector2(q[2], minf(q[2], 1.6)), Vector3(90, _r.randf_range(-8, 8), 0), q[3], self))
	# sessiz kat levhası: asansörden ve merdivenden gelenin karşısında
	k_levha("sessiz", Vector2(0.48, 0.224), Vector3(-5.42, 1.74, Z0 + 0.034), self)
	for x: float in [-0.215, 0.215]:
		d.koy(d._top(0.0055), Vector3(-5.42 + x, 1.74, Z0 + 0.036), pr, self).scale.z = 0.5

func k_levha(ad: String, boy: Vector2, yer: Vector3, eb: Node3D, don := Vector3.ZERO) -> void:
	k._levha(ad, boy, yer, eb, don)

# ------------------------------------------------------------------ kapılar
func _kanat(x: float, guney: bool, renk: String, alt: String, no: String, asinma: float) -> Node3D:
	var g := d.grup(Vector3(x, 0, Z1 if guney else Z0 + 0.03), Vector3(0, 180 if guney else 0, 0), self)
	var th := absf(x) * 2.3 + 1.1
	var pv := d.koy(GercekKapi.pervaz_ag(0.06), Vector3.ZERO, GercekKapi.mz(), g)
	GercekKapi.boya(pv, ["4a2a22", "4a2a22", "8a7458"], Vector4(th + 4.0, 0.01, -9.0, 0.0))
	_ayri(pv)
	var y := d.grup(Vector3(-0.495, 0.006, 0.0), Vector3.ZERO, g)
	var kt := d.koy(GercekKapi.kanat_ag(), Vector3.ZERO, GercekKapi.mz(), y)
	GercekKapi.boya(kt, [renk, renk, alt], Vector4(th, asinma, 0.915, 0.0))
	_ayri(kt)
	GercekKapi.kol(d, y, 0.915, -1.0, 1.0, {"11": 9.0, "14": 14.0}.get(no, 0.0))
	GercekKapi.gobek(d, y, 0.915, 1.36, 1.0)
	k_levha(no, Vector2(0.125, 0.090), Vector3(0.5, 1.965, 0.0250 if no != "12" else 0.058), y)
	return y

func _kapilar() -> void:
	var pr := _pirinc()
	# 11: altından ışık sızmaz, eşiğine bez doldurulmuş
	_kanat(K11, false, "3d4a63", "8a8468", "11", 0.02)
	yastik(Vector3(0.96, 0.10, 0.13), Vector3(K11, 0.055, Z0 + 0.115), Vector3(0, 1.5, 0), _bez("b", "6c6a72"), self, 21)
	# 12: baştan aşağı kapitone, kenarı pirinç çivili
	var y := _kanat(K12, true, "4a2028", "8a7458", "12", 0.0)
	_kapitone(Vector2(0.80, 1.86), Vector2(3.0, 1.1), kadife(Color(0.215, 0.070, 0.125), Vector2(0.20, 0.25), 0.026, 0.55), Vector3(0.44, 1.05, 0.024), Vector3.ZERO, y)
	for i in 24:
		for x: float in [0.034, 0.846]:
			d.koy(d._top(0.0068), Vector3(x, 0.13 + i * 0.080, 0.0245), pr, y).scale.z = 0.55
	for i in 11:
		for yy: float in [0.115, 1.985]:
			d.koy(d._top(0.0068), Vector3(0.04 + i * 0.080, yy, 0.0245), pr, y).scale.z = 0.55
	# 13: önüne şilte kayışlanmış
	y = _kanat(K13, false, "5f5a3e", "8a8468", "13", 0.03)
	var sl := esk("silte", a._iki_yuz(d.dokulu("rough_linen", "1k", 0.20, "b8ab8c")), ["b8ab8c", "", 0.0, 0, 1.0, 0.0, 4])
	var g := a._gur(8, 1.6)
	d.koy(a._yuzey(50, 90, func(u: float, v: float) -> Vector3: # çizgi çizgi dikilmiş, kayışın altında çökmüş
		var x := (u - 0.5) * 0.80
		var yy := v * 1.62
		var kn := minf(minf(u, 1.0 - u) * 0.80, minf(v, 1.0 - v) * 1.62)
		var h := 0.085 * pow(smoothstep(0.0, 0.055, kn), 0.6)
		h -= 0.012 * exp(-pow(sin((u * 8.0) * PI), 2.0) / 0.02) * smoothstep(0.0, 0.05, kn)
		h -= 0.040 * (exp(-pow((yy - 0.42) / 0.035, 2.0)) + exp(-pow((yy - 1.20) / 0.035, 2.0))) * smoothstep(0.0, 0.05, kn)
		h += 0.010 * g.get_noise_2d(x * 2.0, yy * 2.0) * smoothstep(0.0, 0.05, kn)
		return Vector3(x + 0.012 * g.get_noise_2d(yy * 0.8, 3.0), yy, h)), Vector3(0.435, 0.10, 0.024), sl, y)
	var ky := esk("kayis", d.madde("3a2114", 0.35), ["4e3120", "7a6248", 0.0, 0, 0.55, 0.0, 0])
	for h: float in [0.52, 1.30]:
		d.blok(Vector3(0.87, 0.034, 0.005), Vector3(0.435, h, 0.075), ky, false, y)
		for x: float in [0.0, 0.87]:
			d.blok(Vector3(0.005, 0.034, 0.055), Vector3(x, h, 0.049), ky, false, y)
		d.blok(Vector3(0.052, 0.052, 0.004), Vector3(0.60, h, 0.079), pr, false, y)
		d.blok(Vector3(0.036, 0.036, 0.005), Vector3(0.60, h, 0.080), ky, false, y)
		d.blok(Vector3(0.040, 0.005, 0.004), Vector3(0.60, h, 0.084), pr, false, y)
	# 14: anahtar deliğine pamuk, eşiğine havlu
	y = _kanat(K14, true, "5a4650", "8a8468", "14", 0.04)
	yastik(Vector3(0.030, 0.030, 0.028), Vector3(0.915, 0.930, 0.034), Vector3(20, 0, 12), _bez("pamuk", "b8b2a2"), y, 31)
	yastik(Vector3(0.92, 0.085, 0.12), Vector3(K14 + 0.02, 0.048, Z1 - 0.085), Vector3(0, -2, 0), _bez("havlu", "7d6a58"), self, 22)

## Zemine inen kol: gece kapalı katlanır demir kapı. Zemin kat kurulunca açılacak.
func _inis_kapisi() -> void:
	var dm := _demir()
	var x := DaireKoridor.MERDIVEN + 0.02
	var z0 := ZO + 0.05
	var z1 := Z1 - 0.02
	var g: Node3D = d.grup(Vector3(x, 0, 0), Vector3.ZERO, self)
	for i in 9:
		d.blok(Vector3(0.012, 2.04, 0.020), Vector3(0, 1.05, lerpf(z0, z1, i / 8.0)), dm, false, g)
	var ara := (z1 - z0) / 8.0
	for y0: float in [0.12, 0.60, 1.08, 1.56]:
		for i in 7:
			for s: float in [-1.0, 1.0]:
				d.blok(Vector3(0.006, 0.48, 0.013), Vector3(s * 0.008, y0 + 0.22, z0 + (i + 1.0) * ara), dm, false, g, Vector3(s * rad_to_deg(atan(ara * 2.0 / 0.42)), 0, 0))
	for y: float in [0.03, 2.09]:
		d.blok(Vector3(0.045, 0.035, z1 - z0 + 0.04), Vector3(0, y, (z0 + z1) * 0.5), dm, false, g)
	# asma kilit
	var pr := _pirinc()
	d.blok(Vector3(0.022, 0.052, 0.046), Vector3(0.026, 0.98, z0 + 0.06), pr, false, g)
	d.kivrim([Vector3(0.026, 1.000, z0 + 0.044), Vector3(0.026, 1.038, z0 + 0.044), Vector3(0.026, 1.050, z0 + 0.060), Vector3(0.026, 1.038, z0 + 0.076), Vector3(0.026, 1.000, z0 + 0.076)], 0.004, dm, g)
	_engel(Vector3(0.08, 2.2, z1 - z0 + 0.1), Vector3(x, 1.1, (z0 + z1) * 0.5))

# ------------------------------------------------------------------ yastığa sarılı saatler
func _saatler() -> void:
	var ip := _bez("ip", "7d6a4a")
	var renk := ["8d8474", "7a5a58", "74788a", "918a6a"]
	for i in SAATLER.size():
		var q: Array = SAATLER[i]
		var g := d.grup(Vector3(q[0], q[1], Z0 + 0.034), Vector3(0, 0, [-3, 4, -1, 6][i]), self)
		var s := d.varlik("wall_clock", Vector3.ZERO, 0.0, [], Vector3.ZERO, g)
		_ayri(s)
		k._kirlet(s, "3a2c1e", "5a4028", 0.02, 1.6)
		for n: Node3D in s.find_children("*", "MeshInstance3D", true, false): # her biri başka saatte durmuş
			if String(n.name).contains("hand"):
				n.rotate_object_local(Vector3.BACK, [0.6, 2.4, 4.1, 5.5][i] * (1.0 if String(n.name).contains("minute") else 0.35))
		# yastık kadranın alt yarısını ya da tamamını örter; ip arkadan dolanır
		var ort := [-0.075, -0.05, -0.085, 0.0][i] as float
		yastik(Vector3(0.44, 0.15, 0.30 if i != 3 else 0.40), Vector3(0, ort, 0.095), Vector3(90, 0, 0), _bez("y%d" % i, renk[i]), g, 40 + i, 0.42)
		var boy := 0.150 if i != 3 else 0.195
		d.kivrim([Vector3(0.004, ort + boy + 0.02, 0.01), Vector3(0.002, ort + boy - 0.02, 0.085), Vector3(-0.002, ort + boy * 0.4, 0.142), Vector3(0.0, ort - boy * 0.4, 0.142), Vector3(0.003, ort - boy + 0.02, 0.085), Vector3(0.0, ort - boy - 0.02, 0.01)], 0.0045, ip, g)
		for s1: float in [-1.0, 1.0]: # fiyonk
			d.kivrim([Vector3(0, ort, 0.146), Vector3(s1 * 0.030, ort + 0.018, 0.158), Vector3(s1 * 0.040, ort - 0.004, 0.154), Vector3(0, ort, 0.146)], 0.0035, ip, g)
			d.kivrim([Vector3(0, ort, 0.146), Vector3(s1 * 0.018, ort - 0.035, 0.150), Vector3(s1 * 0.026, ort - 0.070, 0.140)], 0.0035, ip, g)
	_tik = Ses.efekt_3b("saat_dongu", _nokta(Vector3(-2.05, 1.8, Z0 + 0.1)), -30.0, true, 5.0)
	_tik.pitch_scale = 0.86

func _nokta(p: Vector3) -> Node3D:
	return _ayri(d.grup(p, Vector3.ZERO, self))

## Kulağını yastığa dayar: tıkırtılar ancak o zaman duyulur.
func _dinle() -> void:
	if _dinliyor:
		return
	_dinliyor = true
	var o := d.oyuncu
	d.kullanim.sigara.cek(false)
	o.kilitli = true
	o.velocity = Vector3.ZERO
	var x := clampf(o.global_position.x, -3.0, -1.1)
	var en: Array = SAATLER[0]
	for q: Array in SAATLER:
		if absf(q[0] - x) < absf(en[0] - x):
			en = q
	var g := to_global(Vector3(en[0] + 0.16, en[1] - 0.10, Z0 + 0.42))
	o.egil(g)
	o.bak(to_global(Vector3(en[0] - 1.6, en[1] - 0.18, Z0 + 0.30)))
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(_tik, "volume_db", -1.0, 1.2)
	t.tween_interval(3.0)
	t.tween_callback(func() -> void:
		o.bak(null)
		o.egil(null))
	t.tween_property(_tik, "volume_db", -30.0, 0.9)
	await t.finished
	o.kilitli = false
	_dinliyor = false

# ------------------------------------------------------------------ koridora çıkarılmış yatak
func _yatak() -> void:
	var yr := Vector3(0.55, 0, 4.83)
	var y := d.varlik("vintage_day_bed", yr, 180, [], Vector3(1.95, 0.5, 0.80), self)
	_ayri(y)
	k._kirlet(y, "3a2a1c", "5a4028", 0.02, 1.2)
	var g := d.grup(yr, Vector3(0, 180, 0), self)
	d._battaniye(g)
	yastik(Vector3(0.52, 0.17, 0.38), Vector3(0.66, 0.60, 0.02), Vector3(4, 82, 10), _bez("yy", "a39c8c"), g, 51)
	yastik(Vector3(0.48, 0.15, 0.36), Vector3(0.52, 0.66, -0.12), Vector3(-10, 74, 22), _bez("yy2", "8a7f74"), g, 52)
	# yatağın altında bir çift keçe terlik
	var ke := _bez("kece", "4c4450")
	for s: float in [-1.0, 1.0]:
		var t := d.grup(yr + Vector3(-0.30 + s * 0.075, 0.018, -0.56), Vector3(0, 8 * s + 176, 0), self)
		yastik(Vector3(0.095, 0.022, 0.255), Vector3(0, 0.010, 0), Vector3.ZERO, ke, t, 60)
		d.koy(a._yuzey(20, 14, func(u: float, v: float) -> Vector3: # burnu örten kubbe
			var an := u * PI
			var zz := 0.115 - v * 0.135
			var gn := 0.046 * sqrt(maxf(1.0 - pow(maxf(zz - 0.02, 0.0) / 0.108, 2.0), 0.0))
			return Vector3(cos(an) * gn, 0.012 + sin(an) * 0.052 * smoothstep(0.0, 0.45, v + 0.02), zz)), Vector3.ZERO, ke, t)

# ------------------------------------------------------------------ yastıklık
## Gürültücü eşyası olan buradan bir yastık alır: eski kitaplık, ağzına kadar yastık.
func _yastiklik() -> void:
	var yr := Vector3(-6.62, 0, Z1 - 0.30)
	var r := d.varlik("wooden_bookshelf_worn", yr, 180, [], Vector3(1.36, 2.0, 0.54), self)
	_ayri(r)
	k._kirlet(r, "2e2016", "5a4028", 0.02, 1.2)
	var renk := ["8d8474", "7a5a58", "74788a", "918a6a", "8a7f74", "6f7a6c", "a39c8c"]
	var n := 0
	for raf: float in _raflar(r):
		var ust := raf
		for i in 3:
			for s: float in [-0.31, 0.31]:
				n += 1
				if _r.randf() < 0.16 and i > 0:
					continue
				var kal := _r.randf_range(0.145, 0.175)
				if i == 2 and raf > 1.5:
					continue
				if ust - raf + (i + 1.0) * 0.105 > 0.33:
					continue
				yastik(Vector3(_r.randf_range(0.52, 0.60), kal, _r.randf_range(0.36, 0.42)), yr + Vector3(s + _r.randf_range(-0.02, 0.02), raf + 0.058 + i * 0.105, -0.03 + _r.randf_range(-0.03, 0.02)), Vector3(_r.randf_range(-4, 4), _r.randf_range(-6, 6), _r.randf_range(-3, 3)), _bez("r%d" % (n % 7), renk[n % 7]), self, 70 + n)

## Rafların yüksekliği modelin kendisinden okunur: yukarı bakan geniş yüzler.
func _raflar(m: Node3D) -> Array:
	var y := {}
	for n: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		var f := n.mesh.get_faces()
		for i in range(0, f.size(), 3):
			var c := (f[i + 1] - f[i]).cross(f[i + 2] - f[i])
			if c.length() > 0.02 and absf(c.normalized().y) > 0.98:
				var h := snappedf(f[i].y, 0.01)
				y[h] = y.get(h, 0.0) + c.length() * 0.5
	var l := []
	for h: float in y:
		if y[h] > 0.25 and h > 0.05 and h < 1.85:
			l.append(h)
	l.sort()
	var s := []
	for i in l.size(): # her tahtanın yalnız üst yüzü
		if i == l.size() - 1 or l[i + 1] - l[i] > 0.08:
			s.append(l[i])
	return s

# ------------------------------------------------------------------ susturulmuş gramofonun köşesi
func _kose() -> void:
	var kl := d.varlik("ArmChair_01", Vector3(5.28, 0, 4.76), 236, [], Vector3(0.78, 0.5, 0.72), self)
	_ayri(kl)
	d.boya(kl, "8a5058")
	k._kirlet(kl, "3a2420", "4a3a2c", 0.0, 1.3)
	var sh := Vector3(5.55, 0, 3.50)
	var ko := d.varlik("painted_wooden_nightstand", sh, 270, [], Vector3(0.5, 0.62, 0.5), self)
	_ayri(ko)
	d.boya(ko, "7a5a50")
	k._kirlet(ko, "3a2a20", "5a4028", 0.03, 1.4)
	# daireninkiyle aynı gramofon; oynayan parçaları burada kalır
	var es := {}
	for x: String in ["gramofon", "plak", "kol", "kurma"]:
		es[x] = d.oynar.get(x)
	d._gramofon(Vector3.ZERO)
	var g: Node3D = d.oynar["gramofon"]
	_tabla = _ayri(d.oynar["plak"])
	_kol = _ayri(d.oynar["kol"])
	for x: String in es:
		d.oynar[x] = es[x]
	g.get_parent().remove_child(g)
	add_child(g)
	g.position = sh + Vector3(0, 0.622, 0)
	g.rotation_degrees = Vector3(0, -112, 0)
	_kol.rotation_degrees = Vector3(0, 24, 0)
	# borunun ağzına tıkılmış yastık ve şal
	var bo := d.grup(Vector3(0.02, 0.33, -0.20), Vector3(33, 12, 0), g)
	yastik(Vector3(0.43, 0.26, 0.40), Vector3(0.0, 0.455, 0.0), Vector3(0, 28, 0), _bez("tikac", "8d8474"), bo, 81)
	yastik(Vector3(0.26, 0.14, 0.22), Vector3(0.05, 0.560, 0.05), Vector3(14, 70, 24), _bez("tikac2", "6e3a44"), bo, 82)
	# duvara yaslı plaklar
	var kr := ["8a7a58", "5a3034", "4a5260", "7a6c50", "3f4a40", "8a5a48"]
	for i in 9:
		d.blok(Vector3(0.312, 0.312, 0.0045), Vector3(4.72 + _r.randf_range(-0.012, 0.012), 0.168, Z0 + 0.105 + i * 0.0075), esk("kap%d" % (i % 6), d.madde(kr[i % 6], 0.8), [kr[i % 6], "9a8a68", 0.03, 0, 0.8, 0.0, 0]), false, self, Vector3(-9.0 - i * 0.7, _r.randf_range(-2, 2), 0))
	# resmi çıkarılıp içine kadife gerilmiş çerçeveler
	for q: Array in [[2.15, 1.82, -1.5, 0.92], [2.92, 1.90, 2.0, 0.78], [3.62, 1.80, -0.8, 0.88]]:
		var c := d.grup(Vector3(q[0], q[1], Z0 + 0.040), Vector3(0, 0, q[2]), self)
		c.scale = Vector3.ONE * float(q[3])
		var cr: Node3D = _ayri(d.varlik("hanging_picture_frame_02", Vector3.ZERO, 0, [], Vector3.ZERO, c))
		d.boya(cr, "7a5638")
		k._kirlet(cr, "3a2a1c", "8a7a58", 0.02, 2.0)
		_kapitone(Vector2(0.62, 0.38), Vector2(q[0], 0.7), kadife(Color(0.20, 0.10, 0.13), Vector2(0.10, 0.12), 0.012, 0.3), Vector3(0, -0.03, 0.006), Vector3.ZERO, c)

## Kurar: tabla döner, kol iner, borudan yalnız boğuk bir hışırtı gelir. Bir daha basınca durur.
func _gramofon() -> void:
	if _mesgul:
		return
	_mesgul = true
	d.kullanim.uzan("tut")
	var n: Etkilesim = k.e["b1_gramofon"]
	if _doner:
		_doner = false
		n.eylem = "Kur"
		var t := create_tween()
		t.tween_property(_kol, "rotation_degrees:y", 24.0, 0.8)
		if _hisir:
			t.parallel().tween_property(_hisir, "volume_db", -50.0, 0.8)
		await t.finished
		if _hisir:
			_hisir.queue_free()
			_hisir = null
	else:
		Ses.efekt_3b("kurma", n, -10.0)
		await get_tree().create_timer(1.3, false).timeout
		_doner = true
		n.eylem = "Durdur"
		var t := create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_property(_kol, "rotation_degrees:y", -4.0, 1.2)
		await t.finished
		_hisir = Ses.efekt_3b("plak_dongu", n, -20.0, true, 5.0)
		_hisir.pitch_scale = 0.62
	_mesgul = false

# ------------------------------------------------------------------ üstteki karın sızıntısı
func _sizinti() -> void:
	# altına leğen, içine ses etmesin diye yastık
	var em := esk("emaye", a._iki_yuz(d.madde("6f7c80", 0.26, 0.0, 0.0, 7.0)), ["8d9290", "24262a", 0.0, 1, 0.34, 0.0, 0])
	d.koy(d.torna([[0.0, 0.006], [0.150, 0.006], [0.156, 0.0], [0.166, 0.010], [0.226, 0.118], [0.248, 0.124], [0.250, 0.129], [0.222, 0.124], [0.160, 0.014], [0.0, 0.012]]), LEGEN + Vector3(0, 0.017, 0), em, self)
	var su := StandardMaterial3D.new()
	su.albedo_color = Color(0.030, 0.026, 0.024)
	su.roughness = 0.05
	_ayri(d.boru(0.196, 0.002, LEGEN + Vector3(0, 0.082, 0), su, self))
	yastik(Vector3(0.34, 0.15, 0.27), LEGEN + Vector3(0.01, 0.095, 0.0), Vector3(3, 24, -4), _bez("islak", "5e584e"), self, 90)
	_engel(Vector3(0.36, 0.3, 0.36), LEGEN + Vector3(0, 0.15, 0))
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.55, 0.60, 0.62)
	dm.metallic = 0.6
	dm.roughness = 0.08
	_damla = d.ag(d._top(0.0055), LEGEN + Vector3(0, Y - 0.01, 0), dm, self)
	_damla.scale = Vector3.ONE * 0.2
	_ayri(_damla)
	# sıvası dökülmüş tavan, altından çıta görünür
	var th := esk("cita", d.dokulu("old_wooden_floor_01", "2k", 2.0, "7d7166", 0.9), ["8a7c6c", "", 0.0, 0, 0.9, 0.0, 3])
	var sv := _siva()
	d.blok(Vector3(0.62, 0.004, 0.46), Vector3(LEGEN.x + 0.10, Y - 0.001, LEGEN.z + 0.06), d.madde("0d0a08", 1.0), false, self, Vector3(0, 6, 0))
	for i in 9:
		d.blok(Vector3(0.66 + _r.randf_range(-0.08, 0.02), 0.008, 0.030), Vector3(LEGEN.x + 0.10, Y - 0.006, LEGEN.z - 0.15 + i * 0.052), th, false, self, Vector3(0, 6 + _r.randf_range(-1.5, 1.5), 0))
	for i in 20:
		var t := TAU * i / 20.0
		var b := _r.randf_range(0.07, 0.16)
		d.blok(Vector3(b, 0.016, b * 0.75), Vector3(LEGEN.x + 0.10 + cos(t) * 0.35, Y - 0.006, LEGEN.z + 0.06 + sin(t) * 0.27), sv, false, self, Vector3(_r.randf_range(-7, 7), _r.randf() * 90.0, _r.randf_range(-7, 7)))

func _damlat() -> void:
	var ust := Y - 0.012
	_damla.position.y = ust
	var t := create_tween()
	t.tween_property(_damla, "scale", Vector3(0.9, 1.35, 0.9), 0.6)
	t.tween_property(_damla, "position:y", 0.17, sqrt(2.0 * (ust - 0.17) / 9.8)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	_damla.scale = Vector3.ONE * 0.2
	_damla.position.y = ust
	Ses.efekt_3b("adim_hali%d" % (randi() % 4), _damla, -24.0, false, 4.0).pitch_scale = 0.62 # yastık yutar

# ------------------------------------------------------------------ uçtaki pencere
func _pencere() -> void:
	var ah := _ahsap()
	var x := X1 + 0.09
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color("3c4a60")
	cm.roughness = 0.22
	cm.emission_enabled = true
	cm.emission = Color("6f8fc4")
	cm.emission_texture = load("res://gorsel/puruz.png")
	cm.emission_energy_multiplier = 0.55
	cm.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	_ayri(d.blok(Vector3(0.01, 1.26, 0.84), Vector3(x + 0.03, 1.55, CAM_Z), cm, false, self)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for q: Array in [[Vector3(0.05, 1.26, 0.045), Vector3(x, 1.55, CAM_Z)], [Vector3(0.05, 0.040, 0.84), Vector3(x, 1.80, CAM_Z)], [Vector3(0.06, 0.06, 0.84), Vector3(x, 0.95, CAM_Z)], [Vector3(0.06, 0.06, 0.84), Vector3(x, 2.15, CAM_Z)],
			[Vector3(0.06, 1.26, 0.05), Vector3(x, 1.55, CAM_Z - 0.40)], [Vector3(0.06, 1.26, 0.05), Vector3(x, 1.55, CAM_Z + 0.40)], [Vector3(0.24, 0.045, 1.04), Vector3(X1 + 0.02, 0.915, CAM_Z)],
			[Vector3(0.036, 1.40, 0.09), Vector3(X1 - 0.012, 1.55, CAM_Z - 0.46)], [Vector3(0.036, 1.40, 0.09), Vector3(X1 - 0.012, 1.55, CAM_Z + 0.46)], [Vector3(0.040, 0.10, 1.06), Vector3(X1 - 0.014, 2.24, CAM_Z)]]:
		d.blok(q[0], q[1], ah, false, self)
	# korniş, halkalar, iki kanat ağır kadife
	var pr := _pirinc()
	d.boru(0.014, 1.62, Vector3(X1 - 0.13, 2.40, CAM_Z), pr, self, Vector3(90, 0, 0))
	for z: float in [-0.82, 0.82]:
		d.koy(d._top(0.026), Vector3(X1 - 0.13, 2.40, CAM_Z + z), pr, self)
	var kf := esk("perde", a._iki_yuz(d.dokulu("poly_wool_herringbone", "1k", 0.22, "6e2430")), ["6e2430", "", 0.0, 0, 1.0, 0.0, 4])
	var gr := a._gur(5, 1.1)
	for s: float in [-1.0, 1.0]:
		var g: Node3D = _ayri(d.grup(Vector3(X1 - 0.13, 0, CAM_Z + s * 0.78), Vector3.ZERO, self))
		_perdeler.append(g)
		d.koy(a._yuzey(110, 26, func(u: float, v: float) -> Vector3:
			var t := u * TAU * 7.0
			var gen := lerpf(0.032, 0.058, v)
			var dl := sin(t + 0.9 * gr.get_noise_2d(u * 5.0, 1.0)) + 0.30 * sin(t * 2.0 + 1.0)
			return Vector3(dl * gen + 0.03 * gr.get_noise_2d(u * 3.0, v * 1.4), lerpf(2.375, 0.045 + 0.012 * sin(t * 0.5), v), -s * (u * 0.80 + 0.012 * cos(t)))), Vector3.ZERO, kf, g)
		for i in 7:
			var h := TorusMesh.new()
			h.inner_radius = 0.017
			h.outer_radius = 0.022
			h.rings = 14
			h.ring_segments = 6
			d.koy(h, Vector3(0, 2.392, -s * (0.03 + i * 0.123)), pr, g, Vector3(90, 0, 0))
	_perde_ser(0.0)

## 0 kapalı (ortada bir karış aralık kalır), 1 toplanmış.
func _perde_ser(t: float) -> void:
	for g in _perdeler:
		g.scale = Vector3(1.0 + 0.35 * t, 1.0, lerpf(0.93, 0.36, t))
	if _ay:
		_ay.light_energy = lerpf(0.9, 5.0, t)
		_ay.spot_angle = lerpf(10.0, 26.0, t)

func _perde() -> void:
	if _mesgul:
		return
	_mesgul = true
	d.kullanim.uzan("tut")
	var t0 := 1.0 if _perde_acik else 0.0
	_perde_acik = not _perde_acik
	(k.e["b1_perde"] as Etkilesim).eylem = "Kapat" if _perde_acik else "Aç"
	Ses.efekt_3b("surukle", k.e["b1_perde"], -20.0).pitch_scale = 0.7
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_method(_perde_ser, t0, 1.0 - t0, 1.3)
	await t.finished
	_mesgul = false

# ------------------------------------------------------------------ borular: bez sarılı
func _borular() -> void:
	var m := esk("boru", d.madde("5b4a3c", 0.55, 0.6, 0.0, 5.0), ["7d725c", "5e3a2c", 0.045, 1, 0.60, 0.0, 0])
	var bz := _bez("sargi", "7c7060")
	d.boru(0.032, 11.2, Vector3(-2.5, 2.52, Z1 - 0.11), m, self, Vector3(0, 0, 90))
	d.boru(0.032, 2.60, Vector3(-3.15, 1.30, Z1 - 0.12), m, self)
	d.boru(0.032, Y - 2.52, Vector3(-3.15, (Y + 2.52) * 0.5, Z1 - 0.12), m, self)
	var g := a._gur(9, 3.0)
	# ses taşımasın diye sarılmış bez: üst üste dolanan şerit
	for q: Array in [[Vector3(-3.15, 0.20, Z1 - 0.12), Vector3.ZERO, 2.05], [Vector3(-6.9, 2.52, Z1 - 0.11), Vector3(0, 0, -90), 2.9], [Vector3(-2.4, 2.52, Z1 - 0.11), Vector3(0, 0, -90), 3.4]]:
		var boy: float = q[2]
		var ny := int(boy / 0.014)
		d.koy(a._yuzey(18, ny, func(u: float, v: float) -> Vector3:
			var t := u * TAU
			var h := fposmod(v * boy / 0.085 + u, 1.0)
			var r := 0.043 + 0.008 * h + 0.005 * g.get_noise_2d(cos(t) + v * boy, sin(t) * 2.0)
			return Vector3(cos(t) * r, v * boy, sin(t) * r)), q[0], bz, self, q[1])
	for i in 6:
		d.blok(Vector3(0.025, Y - 2.47, 0.006), Vector3(-7.0 + i * 1.9, (Y + 2.47) * 0.5, Z1 - 0.155), _demir(), false, self)

# ------------------------------------------------------------------ ışık
## Duvar apliği: pirinç kol, kumaş abajur. yz: baktığı yön.
func _aplik(x: float, yz: float, guc: float, renk := "ffb884", golge := false) -> OmniLight3D:
	var z := Z0 + 0.034 if yz > 0.0 else Z1 - 0.004
	var pr := _pirinc()
	var g := d.grup(Vector3(x, 1.86, z), Vector3(0, 0.0 if yz > 0.0 else 180.0, 0), self)
	d.koy(d.torna([[0.0, 0.0], [0.052, 0.0], [0.050, 0.008], [0.030, 0.016], [0.012, 0.022], [0.0, 0.022]], 28), Vector3.ZERO, pr, g, Vector3(90, 0, 0))
	d.kivrim([Vector3(0, 0, 0.018), Vector3(0, -0.030, 0.055), Vector3(0, -0.026, 0.100), Vector3(0, 0.020, 0.112)], 0.0065, pr, g)
	d.koy(d.torna([[0.0, 0.0], [0.020, 0.0], [0.024, 0.008], [0.013, 0.014], [0.013, 0.045], [0.0, 0.045]], 20), Vector3(0, 0.015, 0.112), pr, g)
	var ab := StandardMaterial3D.new()
	ab.albedo_color = Color("6a2a2c")
	ab.albedo_texture = load("res://varliklar/polyhaven/rough_linen/textures/rough_linen_diff_1k.jpg")
	ab.uv1_scale = Vector3(6, 1.6, 1)
	ab.roughness = 1.0
	ab.cull_mode = BaseMaterial3D.CULL_DISABLED
	if guc > 0.0:
		ab.emission_enabled = true
		ab.emission = Color("b0432a")
		ab.emission_texture = ab.albedo_texture
		ab.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		ab.emission_energy_multiplier = 0.95 * clampf(guc, 0.4, 1.4)
	var s := SurfaceTool.new() # pilili abajur
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 5:
		for i in 97:
			var v := j / 4.0
			var r := lerpf(0.060, 0.104, v) * (1.0 + 0.028 * cos(i * PI))
			var t := TAU * i / 96.0
			s.set_uv(Vector2(i / 96.0, v))
			s.add_vertex(Vector3(sin(t) * r, 0.170 - v * 0.140, cos(t) * r))
	for j in 4:
		for i in 96:
			var b := j * 97 + i
			for q: int in [b, b + 1, b + 97, b + 1, b + 98, b + 97]:
				s.add_index(q)
	s.generate_normals()
	_ayri(d.koy(s.commit(), Vector3(0, 0, 0.112), ab, g)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if guc <= 0.0:
		return null
	var am := d.koy(d._top(0.024), Vector3(0, 0.085, 0.112), d.madde("ffcf94", 0.3, 0.0, 5.0), g)
	_ayri(am).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := d.isik(Vector3(x, 1.94, z + yz * 0.20), renk, guc, 5.2, golge, self)
	l.light_specular = 0.3
	return l

func _isiklar() -> void:
	var l := _aplik(-0.35, 1.0, 2.3, "ffc090", true)
	l.light_size = 0.04
	l.shadow_blur = 1.6
	_aplik(-3.75, -1.0, 1.35)
	_aplik(4.18, 1.0, 1.25)
	var t := _aplik(-7.72, -1.0, 0.75, "ffa468")
	d.titret(t)
	_aplik(1.98, -1.0, 0.0) # ampulü çıkarılmış: cızırdıyormuş
	var y := d.isik(Vector3(1.6, 2.0, ZO), "c8a898", 0.60, 4.6, false, self) # duvarlardan dönen
	y.light_specular = 0.0
	y.light_volumetric_fog_energy = 0.0
	var onu := d.isik(Vector3(-6.5, 2.1, 4.45), "e0b090", 0.55, 2.8, false, self) # asansörün önü
	onu.light_specular = 0.2
	_ay = d.spot(Vector3(X1 + 0.02, 2.0, CAM_Z), Vector3(X1 - 3.4, 0.0, CAM_Z - 0.05), "8fb0ea", 0.9, 6.0, 10, false, self)
	_ay.light_volumetric_fog_energy = 3.0
	_ay.light_specular = 0.2
	for n in find_children("*", "Light3D", true, false):
		(n as Light3D).light_bake_mode = Light3D.BAKE_DISABLED
	_perde_ser(0.0)

# ------------------------------------------------------------------ etkileşimler
func etkilesimler() -> void:
	_ekle("b1_11", "Kapı 11", Vector3(K11, 1.05, Z0 + 0.06), Vector3(1.0, 2.1, 0.10), "Çal", _cal.bind("b1_11", 0.72, -17.0))
	_ekle("b1_12", "Kapı 12", Vector3(K12, 1.05, Z1 - 0.05), Vector3(1.0, 2.1, 0.14), "Çal", _cal.bind("b1_12", 0.0, 0.0))
	_ekle("b1_13", "Kapı 13", Vector3(K13, 1.05, Z0 + 0.09), Vector3(1.0, 2.1, 0.18), "Çal", _cal.bind("b1_13", 0.0, 0.0))
	_ekle("b1_14", "Kapı 14", Vector3(K14, 1.05, Z1 - 0.03), Vector3(1.0, 2.1, 0.10), "Çal", _cal.bind("b1_14", 0.80, -16.0))
	_ekle("b1_saat", "Sarılı saatler", Vector3(-2.05, 1.80, Z0 + 0.12), Vector3(2.45, 0.62, 0.22), "Kulağını daya", _dinle)
	_ekle("b1_gramofon", "Susturulmuş gramofon", Vector3(5.52, 0.98, 3.52), Vector3(0.62, 0.70, 0.58), "Kur", _gramofon)
	_ekle("b1_perde", "Kadife perde", Vector3(X1 - 0.13, 1.45, CAM_Z), Vector3(0.20, 1.9, 1.20), "Aç", _perde)
	_ekle("b1_inis", "Zemin kat", Vector3(DaireKoridor.MERDIVEN + 0.06, 1.05, (ZO + Z1) * 0.5), Vector3(0.12, 2.0, Z1 - ZO - 0.1), "İn", _kilitli)

## Kapıyı çalar. perde 0: vuruş dolgunun içinde kaybolur.
func _cal(id: String, perde: float, db: float) -> void:
	if _mesgul:
		return
	_mesgul = true
	var n: Etkilesim = k.e[id]
	d.kullanim.uzan("tut")
	for i in 3:
		if perde > 0.0:
			Ses.efekt_3b("kapi_vur", n, db - i).pitch_scale = perde
		else:
			Ses.efekt_3b("adim_hali%d" % i, n, -19.0).pitch_scale = 0.55
		await get_tree().create_timer(0.32, false).timeout
	await get_tree().create_timer(0.9, false).timeout
	_mesgul = false
	if Oyun.bolum["dugumler"].has(id):
		Arayuz.diyalog(id, n)
	else: # on dört: içeriden kendi ışığını söndürür gibi bir tık
		Ses.efekt_3b("tik", n, -16.0).pitch_scale = 0.7

func _kilitli() -> void:
	d.kullanim.uzan("tut")
	Ses.efekt_3b("anahtar", k.e["b1_inis"], -10.0).pitch_scale = 0.6
	d.kullanim.hatirlat("Kilitli", 1.6)

# ------------------------------------------------------------------ ayağın altı
func halida(p: Vector3) -> bool:
	return absf(p.z - ZO - 0.02) < YOL and p.x > X0 + 0.1

func zemin(p: Vector3) -> String:
	return "hali" if halida(p) else "ahsap"

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	if _doner:
		_donus = fmod(_donus + dt * 4.6, TAU)
		_tabla.rotation.y = -_donus
	_damla_t -= dt
	if _damla_t <= 0.0:
		_damla_t = _r.randf_range(2.4, 4.6)
		_damlat()
