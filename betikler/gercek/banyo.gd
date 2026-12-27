class_name OrtakBanyo
extends Node3D
## Üçüncü katın ortak banyosu: lavabolu giriş, ayrı WC bölümü, ayrı duş bölümü. Koridorun çocuğudur, aynı uzayı kullanır.
## Yalnız kapısı açıkken ya da Deniz içerideyken çizilir. İlk çalışta su kesilir, kilit kendiliğinden döner.

const KX := -6.0            ## kapının ortası
const G := [-7.8, -4.2, 5.6, 9.0]       ## giriş: x0, x1, z0, z1
const W := [-11.2, -7.9, 5.6, 9.0]      ## WC
const S := [-8.4, -3.6, 9.12, 12.5]     ## duşlar
const Y := Daire.Y
const BOLME := -9.7         ## WC bölmelerinin önü (x)
const DUS := -6.6           ## çalışan duşun ortası
const KABIN := 11.3         ## duş kabinlerinin önü (z)
const LAVABO := [6.98, 7.68, 8.38]

var d: Daire
var k: DaireKoridor
var a: DaireAyrinti
var kanat: Node3D           ## koridordaki kapı kanadı
var kanat_c: CollisionShape3D
var cam_mz: ShaderMaterial
var acildi := false         ## kilit bir kez döndü
var acik := false           ## kapı açık
var isik_acik := true
var ayna: GercekAyna
var bolme: DoluBolme          ## ikinci bölmedeki kiracının yan olayı

var _m := {}
var _hal := {}              ## açılıp kapananlar
var _ses := {}
var _o := {}                ## oynayan parçalar
var _isiklar: Array[Light3D] = []
var _ampuller: Array[MeshInstance3D] = []
var _r := RandomNumberGenerator.new()
var kn: SerbestKanat
var _calindi := false       ## çalındı, kilidin dönmesi bekleniyor

func kur() -> void:
	_r.seed = 35
	_maddeler()
	_kabuk()
	_lavabolar()
	_wc()
	_duslar()
	_izler()
	_isik_kur()
	bolme = DoluBolme.new()
	bolme.d = d
	bolme.k = k
	bolme.b = self
	add_child(bolme)
	bolme.kur()
	k._birlestir(self)
	visible = false

# ------------------------------------------------------------------ maddeler
func _maddeler() -> void:
	var gu := load("res://gorsel/gurultu.png")
	for q: Array in [["giris", "aeaa92", "24413a", "6f7a68", 1.65, 0.15, 0.10], ["wc", "a3a28c", "3a2320", "7a7a5e", 1.65, 0.15, 0.45], ["dus", "8b9c93", "1f3a40", "66756c", 2.10, 0.15, 0.90], ["yer", "b4ac92", "33393a", "000000", 1.0, 0.10, 0.35]]:
		var z := ShaderMaterial.new()
		z.shader = load("res://golgelendirici/fayans.gdshader")
		z.set_shader_parameter("gurultu", gu)
		for i in 3:
			z.set_shader_parameter(["renk", "kusak", "boya"][i], Color(q[i + 1]))
		z.set_shader_parameter("ust", q[4])
		z.set_shader_parameter("boyut", q[5])
		z.set_shader_parameter("nem", q[6])
		_m[q[0]] = z
	for q: Array in [["seramik", "b5b09a"], ["seramik2", "a3a594"]]:
		var z := ShaderMaterial.new()
		z.shader = load("res://golgelendirici/seramik.gdshader")
		z.set_shader_parameter("gurultu", gu)
		z.set_shader_parameter("renk", Color(q[1]))
		_m[q[0]] = z
	var bos := StandardMaterial3D.new()
	var iki := StandardMaterial3D.new()
	iki.cull_mode = BaseMaterial3D.CULL_DISABLED
	for q: Array in [
		["boru", bos, ["77735f", "5e3a2c", 0.03, 1, 0.60, 0.0, 0]], ["demir", bos, ["4a4a42", "5a3626", 0.09, 1, 0.65, 0.3, 0]],
		["pirinc", bos, ["94855c", "5c5438", 0.03, 2, 0.42, 0.6, 0]], ["bakir", bos, ["70503c", "4e5a4c", 0.035, 2, 0.52, 0.40, 0]],
		["bolme", bos, ["535f52", "7a745c", -0.030, 0, 0.55, 0.0, 0]], ["ahsap", bos, ["5e4632", "8a7a60", 0.03, 0, 0.70, 0.0, 0]],
		["ham", bos, ["7a664a", "4a3c2a", 0.0, 0, 0.90, 0.0, 0]], ["emaye", iki, ["a3a294", "24262a", 0.045, 1, 0.32, 0.0, 0]],
		["lastik", bos, ["4e241c", "2c1812", 0.0, 0, 0.75, 0.0, 0]], ["kapak", bos, ["3a2418", "6a5236", 0.055, 0, 0.35, 0.0, 0]]]:
		_m[q[0]] = k._eski_mz(q[1], q[2])
	_m["siyah"] = d.madde("050505", 0.95)
	var pr := ShaderMaterial.new()
	pr.shader = load("res://golgelendirici/dus_perde.gdshader")
	pr.set_shader_parameter("gurultu", gu)
	_m["perde"] = pr
	var iz := StandardMaterial3D.new()
	iz.albedo_texture = load("res://gorsel/ayak_izi.png")
	iz.albedo_color = Color(0.020, 0.020, 0.018, 0.72)
	iz.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	iz.roughness = 0.04
	iz.metallic_specular = 0.8
	_m["iz"] = iz
	var iz2 := iz.duplicate() as StandardMaterial3D
	iz2.uv1_scale = Vector3(-1, 1, 1)
	iz2.uv1_offset = Vector3(1, 0, 0)
	_m["iz2"] = iz2

func _kut(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, mz: String, kati := false) -> MeshInstance3D:
	return d.blok(Vector3(x1 - x0, y1 - y0, z1 - z0), Vector3(x0 + x1, y0 + y1, z0 + z1) * 0.5, _m[mz], kati, self)

## Halkalardan örülen biçim. Halka: [y, yarı en, yarı derinlik, derinlik kayması, köşelilik, leke]
func _tekne(h: Array, kenar := 56) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r: Array in h:
		for i in kenar + 1:
			var t := TAU * i / kenar
			var c := cos(t)
			var n := sin(t)
			var u: float = 2.0 / r[4]
			s.set_color(Color(r[5], 0, 0))
			s.add_vertex(Vector3(r[1] * signf(c) * pow(absf(c), u), r[0], r[3] + r[2] * signf(n) * pow(absf(n), u)))
	for j in h.size() - 1:
		for i in kenar:
			var b := j * (kenar + 1) + i
			for q: int in [b, b + kenar + 1, b + 1, b + 1, b + kenar + 1, b + kenar + 2]:
				s.add_index(q)
	s.generate_normals()
	return s.commit()

func _boru(p: Array, r: float, mz := "boru", eb: Node3D = self) -> void:
	d.kivrim(p, r, _m[mz], eb)

func _kelepce(yer: Vector3, r: float, don := Vector3.ZERO) -> void:
	d.boru(r + 0.007, 0.030, yer, _m["demir"], self, don)

# ------------------------------------------------------------------ duvarlar
## z düzlemindeki duvar; delikler: [x0, x1, y0, y1]
func _duvar_z(x0: float, x1: float, z0: float, z1: float, mz: String, delik: Array = []) -> void:
	var x := x0
	for q: Array in delik:
		_kut(x, q[0], 0, Y, z0, z1, mz, true)
		if q[2] > 0.0:
			_kut(q[0], q[1], 0, q[2], z0, z1, mz, true)
		_kut(q[0], q[1], q[3], Y, z0, z1, mz, q[2] > 0.0)
		x = q[1]
	_kut(x, x1, 0, Y, z0, z1, mz, true)

func _kabuk() -> void:
	_kut(-11.3, -3.5, -0.2, 0.0, 5.56, 12.6, "yer", true)
	_kut(W[0], W[1], Y, Y + 0.1, 5.56, 9.06, "wc")
	_kut(W[1], G[1], Y, Y + 0.1, 5.56, 9.06, "giris")
	_kut(S[0], S[1], Y, Y + 0.1, 9.06, 12.6, "dus")
	# kuzey
	_kut(W[0], W[1], 0, Y, 5.602, 5.622, "wc")
	k._engel(Vector3(3.4, Y, 0.2), Vector3(-9.6, Y * 0.5, 5.52))
	_kut(W[1], KX - 0.5, 0, Y, 5.602, 5.622, "giris")
	_kut(KX + 0.5, G[1], 0, Y, 5.602, 5.622, "giris")
	_kut(KX - 0.5, KX + 0.5, 2.1, Y, 5.602, 5.622, "giris")
	# iç duvarlar
	_kut(W[0] - 0.1, W[0], 0, Y, 5.5, 9.12, "wc", true)
	for q: Array in [[5.6, 6.3, 0.0], [7.5, 9.02, 0.0], [6.3, 7.5, 2.15]]: # WC ile giriş arası; geçit z 6.3..7.5
		_kut(W[1], W[1] + 0.05, q[2], Y, q[0], q[1], "wc", true)
		_kut(W[1] + 0.05, G[0], q[2], Y, q[0], q[1], "giris", true)
	_kut(G[1], G[1] + 0.1, 0, Y, 5.6, 9.06, "giris", true)
	_duvar_z(-11.3, G[0], 9.0, 9.06, "wc", [[-9.4, -8.7, 1.75, 2.35]])
	_duvar_z(-11.3, S[0], 9.06, 9.12, "wc", [[-9.4, -8.7, 1.75, 2.35]])
	_duvar_z(G[0], S[1], 9.0, 9.06, "giris", [[-6.75, -5.25, 0.0, 2.2]])
	_duvar_z(S[0], S[1], 9.06, 9.12, "dus", [[-6.75, -5.25, 0.0, 2.2]])
	_kut(S[0] - 0.1, S[0], 0, Y, 9.12, 12.6, "dus", true)
	_kut(S[1], S[1] + 0.1, 0, Y, 9.0, 12.6, "dus", true)
	_duvar_z(S[0], S[1], S[3], S[3] + 0.12, "dus", [[-7.55, -6.85, 2.18, 2.62], [-5.15, -4.45, 2.18, 2.62]])
	# geçitlerin aşınmış söveleri ve eşikler
	for x: float in [-6.75, -5.25]:
		_kut(x - 0.03, x + 0.03, 0, 2.2, 8.985, 9.135, "ahsap")
	_kut(-6.78, -5.22, 2.17, 2.23, 8.985, 9.135, "ahsap")
	_kut(-6.75, -5.25, 0.0, 0.022, 8.98, 9.14, "seramik2")
	for z: float in [6.3, 7.5]:
		_kut(W[1] - 0.015, G[0] + 0.015, 0, 2.15, z - 0.03, z + 0.03, "ahsap")
	_kut(W[1] - 0.015, G[0] + 0.015, 2.12, 2.18, 6.27, 7.53, "ahsap")
	_kut(W[1] - 0.02, G[0] + 0.02, 0.0, 0.022, 6.3, 7.5, "seramik2")
	_kut(KX - 0.5, KX + 0.5, 0.0, 0.016, 5.26, 5.66, "seramik2") # kapı eşiği
	# kapının iç pervazı
	var pv := d.koy(GercekKapi.pervaz_ag(0.02), Vector3(KX, 0, 5.622), GercekKapi.mz(), self)
	GercekKapi.boya(pv, ["6e7363", "6e7363", "5b4433"], Vector4(9.3, 0.03, -9.0, 0.0))
	pv.set_instance_shader_parameter("nem", 1.0)
	k._ayri(pv)
	# pencereler
	_pencere(Vector3(-9.05, 2.05, 9.06), 0.70, 0.60)
	_pencere(Vector3(-7.2, 2.40, 12.56), 0.70, 0.44)
	_pencere(Vector3(-4.8, 2.40, 12.56), 0.70, 0.44)
	# levhalar
	k._levha("b_wc", Vector2(0.26, 0.136), Vector3(G[0] + 0.012, 2.33, 6.9), self, Vector3(0, 90, 0))
	k._levha("b_dus", Vector2(0.26, 0.136), Vector3(-6.0, 2.38, 8.988), self, Vector3(0, 180, 0))
	# yer süzgeçleri
	for q: Array in [[-6.4, 8.1], [-8.7, 7.6]]:
		_suzgec(Vector3(q[0], 0.0, q[1]))

func _suzgec(yer: Vector3) -> void:
	d.boru(0.075, 0.004, yer + Vector3(0, 0.001, 0), _m["siyah"], self)
	d.koy(d.torna([[0.062, 0.0], [0.062, 0.006], [0.082, 0.006], [0.086, 0.0]], 28), yer, _m["demir"], self)
	for i in 5:
		var x := (i - 2) * 0.024
		d.blok(Vector3(0.009, 0.003, 2.0 * sqrt(0.0040 - x * x)), yer + Vector3(x, 0.0045, 0), _m["demir"], false, self)

func _pencere(yer: Vector3, en: float, boy: float) -> void:
	var c := ShaderMaterial.new()
	c.shader = load("res://golgelendirici/buzlu_cam.gdshader")
	c.set_shader_parameter("gurultu", load("res://gorsel/gurultu.png"))
	c.set_shader_parameter("renk", Color(0.20, 0.30, 0.50))
	c.set_shader_parameter("yayik", 1.0)
	c.set_shader_parameter("yari", Vector2(en, boy) * 0.5)
	k._ayri(d.blok(Vector3(en, boy, 0.008), yer, c, false, self, Vector3(0, 180, 0))).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for s: float in [-1.0, 1.0]:
		d.blok(Vector3(0.045, boy + 0.05, 0.07), yer + Vector3(s * en * 0.5, 0, -0.02), _m["ahsap"], false, self)
		d.blok(Vector3(en + 0.05, 0.045, 0.07), yer + Vector3(0, s * boy * 0.5, -0.02), _m["ahsap"], false, self)
	d.blok(Vector3(0.022, boy, 0.03), yer + Vector3(0, 0, -0.015), _m["ahsap"], false, self)
	d.blok(Vector3(en + 0.12, 0.025, 0.15), yer + Vector3(0, -boy * 0.5 - 0.03, -0.075), _m["seramik2"], false, self)

# ------------------------------------------------------------------ giriş: lavabolar
func _lavabolar() -> void:
	var x: float = G[1]
	for i in 3:
		var g := d.grup(Vector3(x, 0, LAVABO[i]), Vector3(0, -90, 0), self) # yerel +z odaya bakar
		_lavabo(g, i)
	k._engel(Vector3(0.46, 0.4, 2.0), Vector3(x - 0.23, 0.66, LAVABO[1]))
	# ortak su borusu ve gider
	for q: Array in [[0.52, 0.013, "boru"], [0.46, 0.013, "bakir"]]:
		_boru([Vector3(x - 0.03, q[0], 6.62), Vector3(x - 0.03, q[0], 8.98)], q[1], q[2])
	_boru([Vector3(x - 0.10, 0.20, 6.86), Vector3(x - 0.10, 0.16, 8.98)], 0.030, "demir")
	for z: float in [6.8, 7.33, 8.03, 8.7]:
		_kelepce(Vector3(x - 0.03, 0.52, z), 0.013, Vector3(90, 0, 0))
	# aynalar: soldaki sökülmüş, ortadaki sağlam, sağdaki çatlak
	ayna = GercekAyna.new(Vector2(0.42, 0.56))
	add_child(ayna)
	ayna.position = Vector3(x - 0.026, 1.53, LAVABO[1])
	ayna.rotation_degrees.y = -90
	ayna.kirli = false
	for q: Vector2 in [Vector2(-0.08, 0.16), Vector2(0.05, 0.12), Vector2(-0.02, 0.04), Vector2(0.07, -0.02), Vector2(-0.08, -0.05), Vector2(0.02, -0.10), Vector2(-0.05, 0.10), Vector2(0.09, 0.18), Vector2(0.0, 0.19)]:
		ayna.sil(ayna.to_global(Vector3(q.x, q.y, 0)), 0.115)
	var ct := k._asn_yuzey(Vector2(0.42, 0.56), "asn_ayna", 0.24, Vector3(0, -90, 0), Vector3(x - 0.020, 1.53, LAVABO[2]), self)
	(ct.material_override as StandardMaterial3D).metallic = 0.5
	for i in [1, 2]:
		for s: float in [-1.0, 1.0]:
			_kut(x - 0.034, x - 0.002, 1.225, 1.835, LAVABO[i] + s * 0.222 - 0.012, LAVABO[i] + s * 0.222 + 0.012, "ahsap")
			_kut(x - 0.034, x - 0.002, 1.53 + s * 0.292 - 0.012, 1.53 + s * 0.292 + 0.012, LAVABO[i] - 0.234, LAVABO[i] + 0.234, "ahsap")
	for q: Vector2 in [Vector2(-0.19, 0.25), Vector2(0.19, 0.25), Vector2(-0.19, -0.25), Vector2(0.18, -0.26)]:
		d.koy(d._top(0.007), Vector3(x - 0.004, 1.53 + q.y, LAVABO[0] + q.x), _m["demir"], self)
	k._ayri(a._leke(1, Vector3(x - 0.003, 1.53, LAVABO[0]), Vector2(0.62, 0.78), Vector3(0, -90, 0), 0.8, self))
	# cam raf, bardakta tek fırça, kalıp sabun
	for z: float in [LAVABO[1] - 0.17, LAVABO[1] + 0.17]:
		_boru([Vector3(x - 0.005, 1.135, z), Vector3(x - 0.105, 1.135, z)], 0.005, "pirinc")
	_kut(x - 0.115, x - 0.004, 1.141, 1.153, LAVABO[1] - 0.23, LAVABO[1] + 0.23, "seramik2")
	var by := Vector3(x - 0.062, 1.153, LAVABO[1] - 0.13)
	k._ayri(d.koy(d.torna([[0.0, 0.002], [0.028, 0.002], [0.033, 0.095], [0.031, 0.095], [0.026, 0.005]], 28), by, a._iki_yuz(d.cam("b9c4b8", 0.34)), self))
	_boru([by + Vector3(0.008, 0.008, 0.010), by + Vector3(-0.020, 0.150, -0.022)], 0.0042, "lastik")
	d.blok(Vector3(0.010, 0.026, 0.012), by + Vector3(-0.026, 0.160, -0.020), d.madde("a39c84", 0.95), false, self, Vector3(20, 0, 12))
	d.koy(_tekne([[0.0, 0.032, 0.020, 0, 3.0, 0.0], [0.004, 0.036, 0.024, 0, 3.0, 0.1], [0.016, 0.034, 0.022, 0, 3.0, 0.2], [0.020, 0.024, 0.014, 0, 2.6, 0.5], [0.018, 0.001, 0.001, 0, 2.0, 0.6]], 28), Vector3(x - 0.062, 1.153, LAVABO[1] + 0.12), _m["seramik2"], self, Vector3(0, 74, 0))
	# kapının arkasındaki askılar, kaskatı havlu
	_kut(x - 0.03, x, 1.60, 1.70, 5.75, 6.45, "ahsap")
	for i in 3:
		var z := 5.86 + i * 0.24
		_boru([Vector3(x - 0.03, 1.65, z), Vector3(x - 0.085, 1.64, z), Vector3(x - 0.10, 1.675, z)], 0.006, "pirinc")
	_havlu(Vector3(x - 0.075, 1.66, 6.10), -90, 0.42, 0.78, "8a8a72")
	# radyatör ve bidon
	_radyator(Vector3(G[0] + 0.15, 0, 8.25), 90)
	k._engel(Vector3(0.24, 0.8, 1.4), Vector3(G[0] + 0.14, 0.4, 8.25))
	_kova(Vector3(-7.35, 0, 7.72), 0.9)

func _lavabo(g: Node3D, i: int) -> void:
	var l := 0.35 if i == 1 else 0.6
	var se: Material = _m["seramik" if i != 2 else "seramik2"]
	d.koy(_tekne([[0.615, 0.0, 0.0, 0.19, 2.0, 0.0], [0.620, 0.075, 0.065, 0.19, 2.2, 0.0], [0.655, 0.150, 0.115, 0.20, 2.6, 0.0], [0.72, 0.225, 0.175, 0.215, 3.2, 0.0], [0.775, 0.262, 0.208, 0.222, 3.8, 0.0], [0.806, 0.272, 0.219, 0.225, 4.4, 0.0], [0.820, 0.271, 0.218, 0.225, 4.4, 0.0], [0.826, 0.264, 0.211, 0.225, 4.2, 0.0], [0.826, 0.246, 0.166, 0.252, 3.4, 0.05], [0.818, 0.234, 0.155, 0.254, 3.2, 0.10], [0.775, 0.215, 0.140, 0.254, 3.0, 0.15], [0.715, 0.165, 0.108, 0.250, 2.6, l], [0.688, 0.080, 0.060, 0.245, 2.2, l + 0.35], [0.684, 0.022, 0.022, 0.245, 2.0, 1.0]]), Vector3.ZERO, se, g)
	_kutu_yerel(g, Vector3(0.54, 0.10, 0.02), Vector3(0, 0.86, 0.011), "seramik") # arkalık
	d.koy(d.torna([[0.0, 0.002], [0.014, 0.002], [0.022, 0.004], [0.024, 0.0]], 24), Vector3(0, 0.684, 0.245), _m["pirinc"], g)
	d.boru(0.013, 0.003, Vector3(0, 0.6855, 0.245), _m["siyah"], g)
	for s: float in [-1.0, 1.0]: # döküm konsollar
		_boru([Vector3(s * 0.19, 0.50, 0.012), Vector3(s * 0.19, 0.60, 0.10), Vector3(s * 0.19, 0.70, 0.30)], 0.010, "demir", g)
		_kutu_yerel(g, Vector3(0.022, 0.26, 0.012), Vector3(s * 0.19, 0.60, 0.006), "demir")
	# sifon
	_boru([Vector3(0, 0.62, 0.20), Vector3(0, 0.40, 0.20), Vector3(0, 0.345, 0.175), Vector3(0, 0.345, 0.125), Vector3(0, 0.40, 0.10), Vector3(0, 0.40, 0.03)], 0.019, "pirinc" if i == 1 else "demir", g)
	d.boru(0.025, 0.025, Vector3(0, 0.50, 0.20), _m["pirinc"], g)
	# iki eski musluk
	for s: float in [-1.0, 1.0]:
		if i == 0 and s > 0.0: # sökülmüş, yeri tıpalı
			d.koy(d.torna([[0.0, 0.012], [0.012, 0.012], [0.017, 0.0]], 16), Vector3(0.12, 0.826, 0.052), _m["lastik"], g)
			continue
		var m := d.grup(Vector3(s * 0.12, 0.826, 0.052), Vector3.ZERO, g)
		d.koy(d.torna([[0.0, 0.0], [0.022, 0.0], [0.022, 0.006], [0.013, 0.010], [0.012, 0.035], [0.016, 0.040], [0.016, 0.066], [0.010, 0.074], [0.008, 0.088], [0.0, 0.088]], 24), Vector3.ZERO, _m["pirinc"], m)
		_boru([Vector3(0, 0.050, 0), Vector3(0, 0.058, 0.055), Vector3(0, 0.050, 0.092), Vector3(0, 0.028, 0.098)], 0.0095, "pirinc", m)
		var kl := d.grup(Vector3(0, 0.090, 0), Vector3(0, 20 + 30 * s, 0), m)
		k._ayri(kl)
		for y: float in [0.0, 90.0]:
			d.boru(0.0045, 0.062, Vector3.ZERO, _m["pirinc"], kl, Vector3(90, y, 0))
			for u: float in [-1.0, 1.0]:
				d.koy(d._top(0.0072), Vector3(0, 0, u * 0.031).rotated(Vector3.UP, deg_to_rad(y)), _m["pirinc"], kl)
		d.koy(d._top(0.0085), Vector3(0, 0.003, 0), _m["seramik"], kl)
		if s < 0.0:
			_o["kol%d" % i] = kl
	if i > 0:
		var su := d.boru(0.0055, 0.158, Vector3(-0.12, 0.770, 0.150), d._su_mz().duplicate(), g, Vector3.ZERO, 0.0075)
		su.visible = false
		k._ayri(su)
		_o["su%d" % i] = su
		_o["sicra%d" % i] = k._ayri(Zerre.yap(g, Vector3(-0.12, 0.700, 0.150), {"adet": 30, "omur": 0.30, "hiz": 0.5, "yayil": 62.0, "cekim": Vector3(0, -5.5, 0), "boy": 0.006, "bulut": 0.0, "renk": Color(0.85, 0.92, 1.0, 0.7), "isik": 0.6, "acik": false, "alan": 0.4}))
	else: # dibinde kurumuş yaprak gibi bir kalıntı
		k._ayri(a._leke(2, Vector3(0, 0.6900, 0.245), Vector2(0.24, 0.16), Vector3(-90, 0, 0), 0.7, g))

func _kutu_yerel(g: Node3D, boy: Vector3, yer: Vector3, mz: String, don := Vector3.ZERO) -> MeshInstance3D:
	return d.blok(boy, yer, _m[mz], false, g, don)

func _havlu(yer: Vector3, don: float, en: float, boy: float, renk: String) -> void:
	var f := _r.randf() * 9.0
	var h := a._yuzey(26, 22, func(u: float, v: float) -> Vector3:
		var ac := lerpf(0.26, 1.0, smoothstep(0.0, 0.30, v))
		return Vector3((u - 0.5) * en * ac, -v * boy + 0.05 * absf(u - 0.5) * (1.0 - v), 0.012 + 0.020 * sin(u * 15.0 + f + v * 1.5) * (0.4 + 0.6 * v) + 0.03 * (1.0 - ac)))
	var mz := k._eski_mz(a._iki_yuz(d.dokulu("rough_linen", "1k", 0.16, renk)), [renk, "", 0.0, 0, 1.0, 0.0, 4])
	d.koy(h, yer, mz, self, Vector3(0, don, 0))

func _radyator(yer: Vector3, don: float) -> void:
	var es := [d.oynar.get("vana"), d.oynar.get("vana_buhar")]
	var n := d.get_child_count()
	d._radyator(Vector3.ZERO)
	var rd: Node3D = d.get_child(n)
	d.oynar["vana"] = es[0]
	d.oynar["vana_buhar"] = es[1]
	d.remove_child(rd)
	add_child(rd)
	rd.position = yer
	rd.rotation_degrees.y = don
	var mz := k._eski_mz(StandardMaterial3D.new(), ["807b68", "6a4636", 0.0, 1, 0.58, 0.0, 0])
	for m: MeshInstance3D in rd.find_children("*", "MeshInstance3D", true, false):
		m.material_override = mz
	for p in rd.find_children("*", "GPUParticles3D", true, false):
		p.queue_free()

func _kova(yer: Vector3, o := 1.0) -> void:
	var g := d.grup(yer, Vector3(0, _r.randf() * 360.0, 0), self)
	g.scale = Vector3.ONE * o
	d.koy(d.torna([[0.0, 0.006], [0.098, 0.006], [0.100, 0.0], [0.104, 0.008], [0.142, 0.235]]), Vector3.ZERO, _m["emaye"], g)
	var kn := TorusMesh.new()
	kn.inner_radius = 0.1385
	kn.outer_radius = 0.1465
	d.koy(kn, Vector3(0, 0.236, 0), _m["demir"], g)
	var sap := []
	for j in 15:
		var t := PI * j / 14.0
		sap.append(Vector3(0.147 * cos(t), 0.215 - 0.060 * sin(t), 0.148 * sin(t) + 0.004))
	_boru(sap, 0.003, "demir", g)

# ------------------------------------------------------------------ WC
func _wc() -> void:
	var x0: float = W[0]
	# üç bölme: tahta paravanlar yerden kesik, demir ayaklı
	for z: float in [6.70, 7.85]:
		_kut(x0, BOLME, 0.20, 2.02, z - 0.014, z + 0.014, "bolme", true)
		for y: float in [0.30, 1.92]:
			_kut(x0, BOLME, y - 0.035, y + 0.035, z + 0.014, z + 0.032, "bolme")
		d.boru(0.013, 0.20, Vector3(BOLME - 0.03, 0.10, z), _m["demir"], self)
	_kut(BOLME - 0.03, BOLME + 0.03, 2.02, 2.10, 5.62, 9.0, "bolme") # üst kuşak
	var orta := [6.16, 7.275, 8.425]
	for i in 3:
		var c: float = orta[i]
		var z0: float = [5.622, 6.714, 7.864][i]
		var z1: float = [6.686, 7.836, 9.0][i]
		for q: Array in [[z0, c - 0.34], [c + 0.34, z1]]: # sabit yan parçalar
			_kut(BOLME - 0.016, BOLME + 0.016, 0.20, 2.02, q[0], q[1], "bolme", true)
			_kut(BOLME - 0.024, BOLME + 0.024, 0.0, 2.04, (q[1] if q[1] < c else q[0]) - 0.022, (q[1] if q[1] < c else q[0]) + 0.022, "bolme")
		if i < 2:
			_klozet(Vector3(x0, 0, c), i)
			_bolme_kapisi(i, c)
	# üçüncü bölme: klozet sökülmüş, yerine sandalye konmuş
	var s := d.varlik("painted_wooden_chair_01", Vector3(x0 + 0.42, 0, orta[2]), 90.0, [], Vector3(0.42, 0.46, 0.44), self)
	d.boya(s, "8a8068")
	k._kirlet(s, "3a2c1e", "5e4630", 0.03, 1.5)
	k._ayri(s)
	_o["sandalye"] = s
	d.boru(0.055, 0.03, Vector3(x0 + 0.16, 0.015, orta[2] + 0.36), _m["demir"], self)
	d.boru(0.045, 0.004, Vector3(x0 + 0.16, 0.031, orta[2] + 0.36), _m["siyah"], self)
	_havlu(Vector3(BOLME + 0.05, 2.06, 8.86), 90, 0.34, 0.60, "7a7264")
	# yerdeki kapı: menteşesinden kopmuş, duvara dayalı
	var kp := d.grup(Vector3(-7.96, -0.215, 8.73), Vector3(-7, 180, 0), self)
	_bolme_tahtasi(kp, 0.0)
	# pencerenin altında yer teknesi, paspas
	var tk := Vector3(-9.05, 0, 8.72)
	d.koy(_tekne([[0.0, 0.26, 0.22, 0, 5.0, 0.2], [0.26, 0.29, 0.25, 0, 5.0, 0.1], [0.275, 0.285, 0.245, 0, 5.0, 0.1], [0.270, 0.255, 0.215, 0, 4.5, 0.2], [0.10, 0.225, 0.185, 0, 4.0, 0.7], [0.075, 0.03, 0.03, 0, 2.0, 1.0]]), tk, _m["seramik2"], self)
	k._engel(Vector3(0.6, 0.3, 0.5), tk + Vector3(0, 0.15, 0))
	_boru([tk + Vector3(0.05, 0.62, 0.27), tk + Vector3(0.05, 0.62, 0.14), tk + Vector3(0.05, 0.57, 0.12)], 0.011, "pirinc")
	_boru([tk + Vector3(0.05, 0.0, 0.265), tk + Vector3(0.05, 0.66, 0.265)], 0.011)
	_boru([tk + Vector3(-0.12, 0.12, 0.02), tk + Vector3(-0.30, 1.45, 0.255)], 0.012, "ham")
	for i in 26: # paspasın ipleri
		var t := TAU * i / 26.0
		var u := Vector3(cos(t), 0, sin(t)) * _r.randf_range(0.05, 0.12)
		_boru([tk + Vector3(-0.12, 0.17, 0.02), tk + Vector3(-0.12, 0.13, 0.02) + u * 0.7, tk + Vector3(-0.12, 0.085, 0.0) + u], 0.006, "ham")
	_kova(Vector3(-8.42, 0, 8.36))
	# duvar boyunca su borusu
	_boru([Vector3(x0 + 0.05, 2.42, 5.64), Vector3(x0 + 0.05, 2.42, 8.98)], 0.018)
	for z: float in [5.9, 7.0, 8.1]:
		_kelepce(Vector3(x0 + 0.05, 2.42, z), 0.018, Vector3(90, 0, 0))

func _bolme_tahtasi(g: Node3D, x: float, ar := -1.0) -> void: # kanat: yerel x boyunca 0.66; ar: kuşakların çakıldığı yüz
	for i in 5:
		_kutu_yerel(g, Vector3(0.130, 1.66, 0.020), Vector3(x + 0.068 + i * 0.132, 1.05, 0), "bolme")
	for y: float in [0.42, 1.66]:
		_kutu_yerel(g, Vector3(0.62, 0.085, 0.018), Vector3(x + 0.33, y, 0.019 * ar), "bolme")
	_kutu_yerel(g, Vector3(1.32, 0.075, 0.016), Vector3(x + 0.33, 1.04, 0.019 * ar), "bolme", Vector3(0, 0, 65))

func _bolme_kapisi(i: int, c: float) -> void:
	# menteşe geçide yakın tarafta (z küçük); kanat koridora, +x'e açılır
	var g := d.grup(Vector3(BOLME, 0, c - 0.33), Vector3(0, -90, 0), self)
	k._ayri(g)
	_bolme_tahtasi(g, 0.0, 1.0)
	for y: float in [0.42, 1.66]:
		_kutu_yerel(g, Vector3(0.20, 0.030, 0.004), Vector3(0.10, y, -0.012), "demir")
		d.boru(0.009, 0.07, Vector3(0.0, y, -0.012), _m["demir"], g)
	d.boru(0.024, 0.006, Vector3(0.58, 1.06, -0.012), _m["pirinc"], g, Vector3(90, 0, 0))
	_boru([Vector3(0.58, 1.12, -0.014), Vector3(0.58, 1.11, -0.045), Vector3(0.58, 0.98, -0.045), Vector3(0.58, 0.97, -0.014)], 0.006, "pirinc", g)
	_o["dil%d" % i] = null
	var dl := _kutu_yerel(g, Vector3(0.048, 0.020, 0.003), Vector3(0.58, 1.19, -0.013), "siyah")
	dl.material_override = d.madde("6e2219" if i == 1 else "8f9684", 0.6)
	dl.set_meta("ayri", true)
	_o["dil%d" % i] = dl
	k._engel(Vector3(0.05, 1.7, 0.66), Vector3(BOLME, 1.05, c))
	_o["bolme%d" % i] = g
	_o["bolme_c%d" % i] = k.get_child(k.get_child_count() - 1).get_child(0)
	GercekKapi.birlestir(g)
	for m in g.get_children():
		if m is MeshInstance3D and m.material_override is ShaderMaterial:
			m.set_instance_shader_parameter("tohum", Vector3(3.7, 1.9, 5.3) * (i + 1))

func _klozet(yer: Vector3, i: int) -> void:
	var g := d.grup(yer, Vector3(0, 90, 0), self) # yerel +z bölmenin kapısına
	var c := 0.40
	d.koy(_tekne([[0.0, 0.118, 0.165, c - 0.05, 2.6, 0.3], [0.03, 0.112, 0.158, c - 0.05, 2.6, 0.2], [0.07, 0.095, 0.135, c - 0.05, 2.4, 0.0], [0.17, 0.092, 0.130, c - 0.03, 2.3, 0.0], [0.26, 0.125, 0.170, c - 0.01, 2.3, 0.0], [0.34, 0.172, 0.225, c + 0.02, 2.3, 0.0], [0.385, 0.188, 0.245, c + 0.03, 2.3, 0.0], [0.402, 0.187, 0.244, c + 0.03, 2.3, 0.0], [0.408, 0.176, 0.232, c + 0.03, 2.3, 0.05], [0.402, 0.142, 0.194, c + 0.03, 2.2, 0.15], [0.385, 0.134, 0.184, c + 0.03, 2.2, 0.25], [0.30, 0.112, 0.150, c + 0.02, 2.1, 0.45], [0.215, 0.080, 0.105, c, 2.0, 0.95], [0.15, 0.050, 0.060, c - 0.02, 2.0, 1.0]]), Vector3.ZERO, _m["seramik"], g)
	_boru([Vector3(0, 0.22, c - 0.12), Vector3(0, 0.20, 0.12), Vector3(0, 0.02, 0.08)], 0.050, "seramik2", g)
	# ahşap oturak: kenarı aşınmış, arkada menteşesi
	var ot := d.grup(Vector3(0, 0.417, c - 0.19), Vector3(0, 0, 0), g)
	d.koy(_tekne([[0.0, 0.180, 0.225, 0.22, 2.3, 0.0], [0.009, 0.192, 0.240, 0.22, 2.3, 0.0], [0.020, 0.188, 0.236, 0.22, 2.3, 0.0], [0.024, 0.168, 0.214, 0.22, 2.3, 0.0], [0.019, 0.132, 0.176, 0.225, 2.2, 0.0], [0.006, 0.122, 0.164, 0.225, 2.2, 0.0], [0.0, 0.130, 0.172, 0.225, 2.2, 0.0], [0.0, 0.180, 0.225, 0.22, 2.3, 0.0]]), Vector3.ZERO, _m["oturak"] if _m.has("oturak") else _oturak_mz(), ot)
	_boru([Vector3(-0.09, 0.010, -0.018), Vector3(0.09, 0.010, -0.018)], 0.008, "pirinc", ot)
	# su
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.060, 0.050, 0.026)
	sm.roughness = 0.03
	sm.metallic_specular = 0.7
	var su := d.boru(0.074, 0.002, Vector3(0, 0.206, c - 0.002), sm, g)
	su.scale.z = 1.28
	k._ayri(su)
	_o["klozet_su%d" % i] = su
	# yüksek rezervuar, iniş borusu, zincir
	d.koy(_tekne([[0.0, 0.215, 0.085, 0.115, 6.0, 0.0], [0.02, 0.232, 0.098, 0.115, 6.0, 0.0], [0.27, 0.240, 0.104, 0.115, 6.0, 0.0], [0.285, 0.250, 0.110, 0.115, 6.0, 0.0], [0.300, 0.250, 0.110, 0.115, 6.0, 0.0], [0.306, 0.236, 0.098, 0.115, 5.0, 0.0], [0.308, 0.0, 0.0, 0.115, 2.0, 0.0]]), Vector3(0, 1.93, 0), _m["emaye"], g)
	for s: float in [-1.0, 1.0]:
		_boru([Vector3(s * 0.17, 1.76, 0.01), Vector3(s * 0.17, 1.86, 0.06), Vector3(s * 0.17, 1.925, 0.19)], 0.009, "demir", g)
	_boru([Vector3(0, 1.93, 0.10), Vector3(0, 1.86, 0.06), Vector3(0, 0.52, 0.045), Vector3(0, 0.36, 0.07), Vector3(0, 0.34, 0.19)], 0.017, "boru", g)
	for y: float in [0.7, 1.4]:
		d.boru(0.024, 0.024, Vector3(0, y, 0.05), _m["demir"], g)
	_boru([Vector3(0.12, 2.42, 0.05), Vector3(0.12, 2.20, 0.05)], 0.009, "boru", g)
	_boru([Vector3(0.10, 2.25, 0.115), Vector3(0.275, 2.262, 0.125)], 0.006, "demir", g)
	var zn := d.grup(Vector3(0.272, 2.255, 0.125), Vector3.ZERO, g)
	k._ayri(zn)
	for j in 40: # baklalar
		var b := TorusMesh.new()
		b.inner_radius = 0.0035
		b.outer_radius = 0.0068
		b.rings = 8
		b.ring_segments = 5
		var n := d.koy(b, Vector3(0, -0.012 - j * 0.0205, 0), _m["demir"], zn, Vector3(90, 90.0 * (j % 2), 0))
		n.scale = Vector3(1, 1, 1.75)
	d.koy(d.torna([[0.0, 0.0], [0.010, 0.004], [0.016, 0.022], [0.013, 0.050], [0.009, 0.075], [0.005, 0.088], [0.0, 0.090]], 20), Vector3(0, -0.925, 0), _m["ham"], zn)
	GercekKapi.birlestir(zn)
	_o["zincir%d" % i] = zn
	k._engel(Vector3(0.62, 0.45, 0.40), yer + Vector3(0.34, 0.22, 0))
	# çiviye geçirilmiş gazete kareleri
	var cv := Vector3(-0.485 if i == 0 else 0.525, 0.86, 0.42)
	_boru([cv + Vector3(-0.042 if i == 0 else 0.042, -0.004, 0), cv + Vector3(0.002 if i == 0 else -0.002, -0.001, 0)], 0.0016, "demir", g)
	for j in 9:
		var kr := a._yuzey(5, 5, func(u: float, v: float) -> Vector3: return Vector3(0.0016 * j + 0.012 * v * v, -v * 0.15, (u - 0.5) * 0.12) * Vector3(1.0 if i == 0 else -1.0, 1, 1))
		d.koy(kr, cv + Vector3((-0.03 if i == 0 else 0.03) + 0.0, 0.0, 0), a._iki_yuz(a._gazete_mz()), g, Vector3(_r.randf_range(-7, 7), 0, 0))

func _oturak_mz() -> ShaderMaterial:
	var iki := StandardMaterial3D.new()
	iki.cull_mode = BaseMaterial3D.CULL_DISABLED
	_m["oturak"] = k._eski_mz(iki, ["543622", "7a6040", 0.03, 0, 0.34, 0.0, 0])
	return _m["oturak"]

# ------------------------------------------------------------------ duşlar
func _duslar() -> void:
	var arka: float = S[3]
	var orta := [-7.8, DUS, -5.4, -4.2]
	for x: float in [-7.2, -6.0, -4.8]:
		_kut(x - 0.045, x + 0.045, 0, 1.95, KABIN, arka, "dus", true)
		_kut(x - 0.055, x + 0.055, 1.95, 1.985, KABIN - 0.01, arka, "seramik2")
	for i in 4:
		var x: float = orta[i]
		var x0: float = [S[0], -7.155, -5.955, -4.755][i]
		var x1: float = [-7.245, -6.045, -4.845, S[1]][i]
		_kut(x0, x1, 0, 0.075, KABIN, KABIN + 0.09, "seramik2")
		_dus(x, i)
		if i != 3:
			_suzgec(Vector3(x, 0.0, arka - 0.42))
	k._engel(Vector3(4.8, 0.075, 0.09), Vector3(-6.0, 0.03, KABIN + 0.045))
	# sıcak ve soğuk su boruları, askılar
	for q: Array in [[2.10, 0.017, "bakir"], [2.04, 0.017, "boru"]]:
		_boru([Vector3(S[0] + 0.02, q[0], arka - 0.03), Vector3(S[1] - 0.05, q[0], arka - 0.03), Vector3(S[1] - 0.05, q[0], 10.0)], q[1], q[2])
	for i in 9:
		_kelepce(Vector3(-8.1 + i * 0.52, 2.10, arka - 0.03), 0.017, Vector3(0, 0, 90))
	# perde rayı
	_boru([Vector3(S[0], 2.06, KABIN + 0.04), Vector3(S[1], 2.06, KABIN + 0.04)], 0.011, "demir")
	_perde(-8.36, 1.08, 1.0, false)
	_o["perde"] = _perde(-7.15, 1.08, 0.40, true)
	for x: float in [-5.8, -5.55, -5.3, -5.02]: # üçüncüde yalnız halkalar kalmış
		_halka(self, Vector3(x, 2.05, KABIN + 0.04))
	# dördüncü kabin: malzeme yığını
	d.koy(_tekne([[0.0, 0.30, 0.20, 0, 2.4, 0], [0.02, 0.32, 0.215, 0, 2.4, 0], [0.24, 0.40, 0.27, 0, 2.4, 0], [0.25, 0.41, 0.28, 0, 2.4, 0], [0.24, 0.395, 0.265, 0, 2.4, 0], [0.03, 0.31, 0.205, 0, 2.4, 0], [0.028, 0.0, 0.0, 0, 2.0, 0]]), Vector3(-4.18, 0.10, 12.02), _m["emaye"], self, Vector3(-64, 6, 0))
	_kova(Vector3(-4.45, 0, 11.75), 1.0)
	_boru([Vector3(-3.72, 0.02, 11.85), Vector3(-3.66, 1.55, 12.40)], 0.012, "ham")
	_kut(-4.0, -3.66, 0.0, 0.05, 11.62, 11.74, "ham")
	k._engel(Vector3(1.1, 0.9, 0.7), Vector3(-4.2, 0.45, 12.05))
	# çalışan duşun içi: köşe rafı, sabun, tahta ızgara
	_kut(-7.155, -6.98, 1.02, 1.04, arka - 0.18, arka, "seramik2")
	d.koy(_tekne([[0.0, 0.034, 0.022, 0, 3.0, 0.0], [0.006, 0.038, 0.025, 0, 3.0, 0.1], [0.020, 0.034, 0.021, 0, 3.0, 0.1], [0.023, 0.0, 0.0, 0, 2.0, 0.3]], 28), Vector3(-7.07, 1.04, arka - 0.09), _m["seramik2"], self, Vector3(0, 24, 0))
	for i in 8:
		_kut(DUS - 0.36, DUS + 0.36, 0.028, 0.048, 11.62 + i * 0.085, 11.672 + i * 0.085, "ham")
	for s: float in [-0.27, 0.27]:
		_kut(DUS + s - 0.02, DUS + s + 0.02, 0.002, 0.028, 11.62, 12.27, "ham")
	# bank ve askılık
	for i in 4:
		_kut(-8.30, -7.02, 0.425, 0.450, 9.24 + i * 0.085, 9.312 + i * 0.085, "ham")
	for x: float in [-8.12, -7.20]:
		_kut(x - 0.025, x + 0.025, 0.0, 0.425, 9.26, 9.31, "demir")
		_kut(x - 0.025, x + 0.025, 0.0, 0.425, 9.51, 9.56, "demir")
		_kut(x - 0.025, x + 0.025, 0.385, 0.425, 9.26, 9.56, "demir")
	k._engel(Vector3(1.3, 0.45, 0.36), Vector3(-7.66, 0.225, 9.41))
	_kut(-8.30, -7.02, 1.60, 1.70, 9.12, 9.15, "ahsap")
	for i in 5:
		var x := -8.18 + i * 0.26
		_boru([Vector3(x, 1.65, 9.15), Vector3(x, 1.64, 9.205), Vector3(x, 1.675, 9.22)], 0.006, "pirinc")
	_havlu(Vector3(-7.92, 1.66, 9.19), 0, 0.46, 0.86, "7d6a58")
	_havlu(Vector3(-7.14, 1.66, 9.19), 0, 0.36, 0.62, "8f917e")
	_kazan(Vector3(-3.98, 0, 9.80))
	# gider oluğu
	_kut(-8.35, -4.5, 0.0005, 0.0035, 10.90, 11.03, "siyah")
	for i in 74:
		var x := -8.33 + i * 0.052
		_kut(x, x + 0.014, 0.002, 0.009, 10.89, 11.04, "demir")
	for z: float in [10.885, 11.035]:
		_kut(-8.36, -4.48, 0.001, 0.010, z, z + 0.010, "demir")

func _halka(eb: Node3D, yer: Vector3) -> void:
	var t := TorusMesh.new()
	t.inner_radius = 0.016
	t.outer_radius = 0.021
	t.rings = 18
	t.ring_segments = 6
	d.koy(t, yer - Vector3(0, 0.008, 0), _m["demir"], eb, Vector3(0, 0, 90 + _r.randf_range(-14, 14)))

func _perde(x: float, en: float, t: float, oynar: bool) -> Node3D:
	var g := d.grup(Vector3(x, 2.035, KABIN + 0.04), Vector3.ZERO, self)
	k._ayri(g)
	var f := _r.randf() * 6.0
	d.koy(a._yuzey(150, 14, func(u: float, v: float) -> Vector3:
		var kv := 0.030 + 0.014 * v
		return Vector3(u * en, -v * 1.86 - 0.012 * absf(sin(u * 11.0 * PI)) * (1.0 - v), kv * sin(u * 22.0 * PI + 0.6 * sin(v * 3.0 + f)) + 0.02 * sin(u * 5.0 + v * 2.0 + f) * v)), Vector3.ZERO, _m["perde"], g)
	for i in 12:
		_halka(g, Vector3((i + 0.5) / 12.0 * en, 0.010, 0))
	g.scale.x = t
	if not oynar:
		k._engel(Vector3(en, 1.9, 0.06), Vector3(x + en * 0.5, 1.0, KABIN + 0.04))
	return g

func _dus(x: float, i: int) -> void:
	var z: float = S[3] - 0.045
	_boru([Vector3(x, 2.04, z), Vector3(x, 1.98, z), Vector3(x, 1.02, z)], 0.013)
	_boru([Vector3(x - 0.09, 2.10, z), Vector3(x - 0.09, 1.10, z)], 0.011, "bakir")
	d.koy(_tekne([[0.0, 0.10, 0.022, 0, 3.0, 0], [0.07, 0.10, 0.022, 0, 3.0, 0]], 24), Vector3(x - 0.045, 1.03, z), _m["pirinc"], self)
	for s in 2: # iki çark
		var g := d.grup(Vector3(x - 0.10 + s * 0.11, 1.065, z - 0.05), Vector3(90, 0, 0), self)
		if i == 1:
			k._ayri(g)
			_o["vana%d" % s] = g
		d.boru(0.007, 0.05, Vector3(0, 0.02, 0), _m["pirinc"], g)
		var t := TorusMesh.new()
		t.inner_radius = 0.026
		t.outer_radius = 0.035
		d.koy(t, Vector3.ZERO, _m["lastik" if s == 0 else "demir"], g)
		for j in 3:
			d.boru(0.0035, 0.058, Vector3.ZERO, _m["demir"], g, Vector3(90, j * 60, 0))
	if i == 2: # başlığı kopmuş: boru havada biter
		_boru([Vector3(x, 1.98, z), Vector3(x, 2.02, z - 0.10), Vector3(x, 2.00, z - 0.19)], 0.012)
		return
	if i == 3:
		return
	_boru([Vector3(x, 1.98, z), Vector3(x, 2.03, z - 0.12), Vector3(x, 2.03, z - 0.26), Vector3(x, 1.99, z - 0.33)], 0.012)
	var b := Vector3(x, 1.905, z - 0.335)
	d.koy(d.torna([[0.0, 0.0], [0.078, 0.002], [0.084, 0.008], [0.080, 0.016], [0.045, 0.040], [0.020, 0.062], [0.016, 0.090], [0.0, 0.092]], 36), b, _m["pirinc"], self)
	for j in 30: # delikler
		var r := 0.068 * sqrt((j + 0.5) / 30.0)
		d.boru(0.0018, 0.001, b + Vector3(cos(j * 2.4) * r, -0.0002 + 0.002 * r / 0.078, sin(j * 2.4) * r), _m["siyah"], self)
	if i != 1:
		return
	# su: iç içe iki koni; sıçrama ve buhar
	var g := d.grup(b, Vector3.ZERO, self)
	k._ayri(g)
	g.visible = false
	_o["dus"] = g
	for q: Array in [[0.070, 0.17, 9.0], [0.040, 0.095, 6.0]]:
		var sm := ShaderMaterial.new()
		sm.shader = load("res://golgelendirici/dus_su.gdshader")
		sm.set_shader_parameter("gurultu", load("res://gorsel/gurultu.png"))
		sm.set_shader_parameter("sik", q[2])
		d.koy(d.torna([[q[0], 0.0], [lerpf(q[0], q[1], 0.6), -0.9], [q[1], -1.86]], 40), Vector3.ZERO, sm, g).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_o["dus_sicra"] = k._ayri(Zerre.yap(self, Vector3(x, 0.06, b.z), {"adet": 90, "omur": 0.38, "hiz": 0.9, "yayil": 70.0, "kutu": Vector3(0.15, 0.0, 0.15), "cekim": Vector3(0, -6.0, 0), "boy": 0.008, "bulut": 0.0, "renk": Color(0.85, 0.92, 1.0, 0.6), "isik": 0.5, "acik": false, "alan": 0.8}))
	_o["dus_buhar"] = k._ayri(Zerre.yap(self, Vector3(x, 0.9, b.z - 0.1), {"adet": 22, "omur": 5.0, "hiz": 0.22, "yayil": 40.0, "yon": Vector3(0, 0.8, -0.5), "kutu": Vector3(0.3, 0.6, 0.25), "girdap": 0.3, "boy": 0.85, "bas": 0.35, "renk": Color(0.80, 0.84, 0.84, 0.060), "isik": 0.5, "acik": false, "alan": 2.6}))
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.55, 0.60, 0.62)
	dm.metallic = 0.6
	dm.roughness = 0.08
	_o["damla"] = k._ayri(d.ag(d._top(0.0050), b, dm, self))
	_o["damla_y"] = b

func _kazan(yer: Vector3) -> void:
	var g := d.grup(yer, Vector3(0, -90, 0), self) # yerel +z odaya
	d.koy(d.torna([[0.0, 0.34], [0.26, 0.34], [0.275, 0.36], [0.275, 1.72], [0.262, 1.76], [0.20, 1.86], [0.09, 1.92], [0.0, 1.93]], 48), Vector3.ZERO, _m["bakir"], g)
	for y: float in [0.62, 1.16, 1.70]:
		d.koy(d.torna([[0.276, 0.0], [0.284, 0.004], [0.284, 0.036], [0.276, 0.040]], 48), Vector3(0, y, 0), _m["demir"], g)
	for i in 14: # perçinler
		var t := TAU * i / 14.0
		d.koy(d._top(0.007), Vector3(cos(t) * 0.284, 1.18, sin(t) * 0.284), _m["pirinc"], g)
	# ocak
	d.koy(d.torna([[0.0, 0.06], [0.30, 0.06], [0.30, 0.34], [0.0, 0.34]], 40), Vector3.ZERO, _m["demir"], g)
	for i in 4:
		var t := TAU * (i + 0.5) / 4.0
		d.boru(0.022, 0.06, Vector3(cos(t) * 0.24, 0.03, sin(t) * 0.24), _m["demir"], g)
	_kutu_yerel(g, Vector3(0.24, 0.17, 0.03), Vector3(0, 0.20, 0.292), "demir")
	var kz := d.madde("ff5a1c", 0.8, 0.0, 2.4)
	for i in 4: # kapağın yarıkları: içeride kor
		k._ayri(d.blok(Vector3(0.15, 0.010, 0.002), Vector3(0, 0.155 + i * 0.028, 0.3085), kz, false, g)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_boru([Vector3(0.085, 0.27, 0.31), Vector3(0.085, 0.27, 0.335), Vector3(0.085, 0.13, 0.335)], 0.006, "pirinc", g)
	# basınç göstergesi, emniyet, baca
	d.koy(d.torna([[0.0, 0.0], [0.055, 0.0], [0.058, 0.006], [0.058, 0.022], [0.050, 0.026], [0.049, 0.018], [0.0, 0.018]], 32), Vector3(0, 1.42, 0.272), _m["pirinc"], g, Vector3(90, 0, 0))
	d.boru(0.048, 0.001, Vector3(0, 1.42, 0.2915), d.madde("b8b098", 0.4), g, Vector3(90, 0, 0))
	for i in 9:
		var t := deg_to_rad(-120.0 + i * 30.0)
		d.blok(Vector3(0.002, 0.008, 0.001), Vector3(sin(t) * 0.040, 1.42 + cos(t) * 0.040, 0.2925), _m["siyah"], false, g, Vector3(0, 0, -rad_to_deg(t)))
	_o["ibre"] = k._ayri(d.grup(Vector3(0, 1.42, 0.2932), Vector3(0, 0, 70), g))
	d.blok(Vector3(0.0028, 0.036, 0.001), Vector3(0, 0.014, 0), d.madde("7a1c16", 0.5), false, _o["ibre"])
	_boru([Vector3(0, 1.90, 0), Vector3(0, 2.86, 0)], 0.055, "demir", g)
	d.boru(0.075, 0.02, Vector3(0, 2.84, 0), _m["demir"], g)
	_boru([yer + Vector3(0.12, 1.80, 0.08), yer + Vector3(0.12, 2.10, 0.20), yer + Vector3(0.33, 2.10, 0.20)], 0.017, "bakir")
	_boru([yer + Vector3(0.20, 0.50, 0.16), yer + Vector3(0.33, 0.50, 0.24), yer + Vector3(0.33, 2.04, 0.24)], 0.017)
	k._engel(Vector3(0.62, 1.9, 0.62), yer + Vector3(0.0, 0.95, 0))
	# odun ve kül kovası
	for i in 9:
		var y := 0.045 + 0.078 * (i / 4)
		d.boru(_r.randf_range(0.032, 0.044), 0.42, yer + Vector3(0.16, y, 0.52 + (i % 4) * 0.088 + 0.04 * (i / 4)), _m["ham"], self, Vector3(0, 0, 90))
	k._engel(Vector3(0.5, 0.3, 0.45), yer + Vector3(0.14, 0.15, 0.66))
	var o := d.isik(yer + Vector3(-0.42, 0.22, 0), "ff7a30", 0.5, 1.6, false, self)
	o.light_specular = 0.2
	d.titret(o)

# ------------------------------------------------------------------ yerdeki izler
func _izler() -> void:
	# duştan çıkmış, girişi geçmiş, dolu bölmeye girmiş ıslak çıplak ayaklar; dönüşü yok
	var yol := [Vector3(DUS, 0, 11.15), Vector3(-6.3, 0, 10.2), Vector3(-6.05, 0, 9.1), Vector3(-6.35, 0, 8.0), Vector3(-7.1, 0, 7.15), Vector3(-7.9, 0, 6.95), Vector3(-8.7, 0, 7.10), Vector3(-9.62, 0, 7.27)]
	var c := Curve3D.new()
	for i in yol.size():
		var t: Vector3 = (yol[mini(i + 1, yol.size() - 1)] - yol[maxi(i - 1, 0)]) * 0.17
		c.add_point(yol[i], -t, t)
	var q := QuadMesh.new()
	q.size = Vector2(0.115, 0.255)
	var izg := d.grup(Vector3.ZERO, Vector3.ZERO, self)
	k._ayri(izg)
	_o["izler"] = izg
	var u := 0.0
	var i := 0
	while u < c.get_baked_length():
		var p := c.sample_baked(u)
		var y := (c.sample_baked(u + 0.05) - c.sample_baked(maxf(u - 0.05, 0.0))).normalized()
		var s := -1.0 if i % 2 else 1.0
		var n := d.ag(q, p + Vector3(-y.z, 0, y.x) * s * 0.075 + Vector3(0, 0.0045 + (0.022 if absf(p.x + 7.85) < 0.10 or absf(p.z - 9.06) < 0.10 else 0.0), 0), _m["iz" if i % 2 else "iz2"], izg, Vector3(-90, rad_to_deg(atan2(-y.x, -y.z)) - s * 7.0, 0))
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.material_override.render_priority = 1
		u += _r.randf_range(0.30, 0.36)
		i += 1
	# kapının altından görünen takunyalar: burunları duvara dönük
	var tk := d.grup(Vector3(BOLME - 0.24, 0, 7.275), Vector3(0, 90, 0), self)
	k._ayri(tk)
	_o["takunya"] = tk
	for s: float in [-1.0, 1.0]:
		var g := d.grup(Vector3(s * 0.075, 0, 0), Vector3(0, s * 4.0, 0), tk) # burun yerel -z, duvara
		d.koy(_tekne([[0.030, 0.042, 0.128, 0, 2.5, 0], [0.034, 0.046, 0.132, 0, 2.5, 0], [0.048, 0.046, 0.132, 0, 2.5, 0], [0.052, 0.042, 0.127, 0, 2.5, 0], [0.050, 0.0, 0.0, 0, 2.0, 0]], 36), Vector3.ZERO, _m["ahsap"], g)
		for z: float in [-0.065, 0.075]:
			_kutu_yerel(g, Vector3(0.080, 0.034, 0.030), Vector3(0, 0.017, z), "ahsap")
		d.koy(a._yuzey(16, 3, func(uu: float, v: float) -> Vector3: return Vector3(-cos(uu * PI) * 0.048, 0.044 + sin(uu * PI) * 0.052, -0.075 + v * 0.055)), Vector3.ZERO, a._iki_yuz(d.madde("2a1a12", 0.55)), g)
	GercekKapi.birlestir(tk)
	# su birikintileri
	for p: Array in [[DUS, 11.05, 1.5], [-6.1, 9.7, 1.1], [-4.75, 7.7, 0.9], [-8.6, 7.7, 1.0], [-5.4, 11.75, 0.9], [-10.7, 6.16, 0.8]]:
		k._ayri(a._leke(2, Vector3(p[0], 0.0025, p[1]), Vector2(p[2], p[2] * 0.75), Vector3(-90, _r.randf() * 180.0, 0), 0.9, self))

# ------------------------------------------------------------------ ışık
func _isik_kur() -> void:
	# giriş: emaye abajurlu sarkıt
	var g := d.grup(Vector3(-6.0, 0, 7.45), Vector3.ZERO, self)
	_boru([Vector3(0, Y, 0), Vector3(0, 2.44, 0)], 0.006, "demir", g)
	d.koy(d.torna([[0.018, 0.12], [0.030, 0.09], [0.045, 0.075], [0.165, 0.0], [0.172, 0.002], [0.170, 0.008], [0.050, 0.083], [0.030, 0.12]], 48), Vector3(0, 2.34, 0), _m["emaye"], g)
	_ampul(Vector3(-6.0, 2.36, 7.45), "ffe2b0", 5.0)
	_lamba(Vector3(-6.0, 2.30, 7.45), "f0d09a", 1.55, 5.2, false)
	# WC: çıplak, can çekişen ampul
	_boru([Vector3(-8.8, Y, 7.2), Vector3(-8.8, 2.55, 7.2)], 0.004, "siyah")
	d.boru(0.019, 0.055, Vector3(-8.8, 2.53, 7.2), _m["pirinc"], self)
	_ampul(Vector3(-8.8, 2.46, 7.2), "e6ecb8", 4.0)
	_lamba(Vector3(-8.8, 2.42, 7.2), "cddca4", 1.5, 4.6, true)
	# duşlar: kafesli gemici lambası
	var b := Vector3(-6.0, Y - 0.10, 10.35)
	d.koy(d.torna([[0.0, 0.10], [0.085, 0.10], [0.085, 0.05], [0.070, 0.045], [0.0, 0.045]], 32), b, _m["demir"], self)
	k._ayri(d.koy(d.torna([[0.062, 0.045], [0.066, 0.0], [0.056, -0.055], [0.030, -0.085], [0.0, -0.092]], 32), b, a._iki_yuz(d.cam("e8d8b0", 0.30)), self)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 6:
		var t := TAU * i / 6.0
		var u := Vector3(cos(t), 0, sin(t))
		_boru([b + u * 0.078 + Vector3(0, 0.04, 0), b + u * 0.080 + Vector3(0, -0.04, 0), b + u * 0.045 + Vector3(0, -0.10, 0), b + Vector3(0, -0.115, 0)], 0.0028, "demir")
	_ampul(b + Vector3(0, -0.02, 0), "ffd090", 5.0)
	var l := _lamba(b + Vector3(0, -0.16, 0), "ffcf9c", 1.45, 5.2, false)
	l.light_volumetric_fog_energy = 2.0
	# pencerelerden gece
	for q: Array in [[Vector3(-9.05, 2.05, 8.98), Vector3(-9.3, 0.2, 7.2), 3.0], [Vector3(-7.2, 2.4, 12.42), Vector3(-7.0, 0.4, 10.4), 2.4], [Vector3(-4.8, 2.4, 12.42), Vector3(-5.0, 0.4, 10.4), 2.4]]:
		var s := d.spot(q[0], q[1], "7f9cd6", q[2], 4.2, 42, false, self)
		s.light_specular = 0.2
	# anahtar: kapının iç yanında, çevirmeli
	var an := Vector3(-6.82, 1.22, 5.622)
	d.koy(d.torna([[0.0, 0.0], [0.036, 0.0], [0.036, 0.012], [0.028, 0.022], [0.0, 0.024]], 32), an, _m["seramik"], self, Vector3(90, 0, 0))
	_o["anahtar"] = k._ayri(d.grup(an + Vector3(0, 0, 0.026), Vector3.ZERO, self))
	d.blok(Vector3(0.008, 0.034, 0.012), Vector3.ZERO, d.madde("1c1512", 0.4), false, _o["anahtar"])
	_boru([an + Vector3(0, 0.03, 0.006), an + Vector3(0, Y - an.y, 0.006)], 0.007, "demir")
	for n in find_children("*", "Light3D", true, false):
		(n as Light3D).light_bake_mode = Light3D.BAKE_DISABLED

func _ampul(yer: Vector3, renk: String, guc: float) -> void:
	var n := d.koy(d.torna([[0.0, -0.042], [0.020, -0.038], [0.030, -0.018], [0.029, 0.004], [0.016, 0.030], [0.013, 0.045]], 24), yer, d.madde(renk, 0.3, 0.0, guc), self)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	k._ayri(n)
	_ampuller.append(n)

func _lamba(yer: Vector3, renk: String, guc: float, uzak: float, bozuk: bool) -> OmniLight3D:
	var l := d.isik(yer, renk, guc, uzak, true, self)
	l.light_size = 0.03
	l.light_specular = 0.3
	l.shadow_blur = 1.5
	_isiklar.append(l)
	if bozuk:
		d.titret(l)
	return l

# ------------------------------------------------------------------ etkileşimler
func etkilesimler() -> void:
	# kapınınki kanatla döner
	var n: Etkilesim = k.e["k_wc"]
	n.get_parent().remove_child(n)
	kanat.add_child(n)
	n.position = Vector3(0.495, 1.045, 0)
	n.yap = kapi
	kn = SerbestKanat.new()
	kn.o = d.oyuncu
	kn.kanat = kanat
	kn.acik_aci = 84.0
	add_child(kn)
	var x: float = G[1]
	_ekle("wb_musluk_olu", "Lavabo", Vector3(x - 0.24, 0.86, LAVABO[0]), Vector3(0.40, 0.22, 0.46), "Aç", _olu_musluk)
	_ekle("wb_musluk", "Lavabo", Vector3(x - 0.24, 0.86, LAVABO[1]), Vector3(0.40, 0.22, 0.46), "Aç", _musluk.bind(1))
	_ekle("wb_musluk2", "Lavabo", Vector3(x - 0.24, 0.86, LAVABO[2]), Vector3(0.40, 0.22, 0.46), "Aç", _musluk.bind(2))
	_ekle("wb_ayna", "Ayna", Vector3(x - 0.03, 1.53, LAVABO[1]), Vector3(0.05, 0.56, 0.42), "Bak")
	_ekle("wb_isik", "Işık", _o["anahtar"].position, Vector3(0.12, 0.12, 0.08), "Söndür", isik)
	_ekle("wb_bolme", "Birinci bölme", Vector3(BOLME, 1.05, 6.16), Vector3(0.08, 1.66, 0.64), "Aç", _bolme)
	_ekle("wb_dolu", "İkinci bölme", Vector3(BOLME, 1.05, 7.275), Vector3(0.10, 1.90, 0.64), "Çal", _dolu)
	_ekle("wb_iskemle", "Üçüncü bölme", Vector3(W[0] + 0.45, 0.5, 8.425), Vector3(0.5, 1.0, 0.5), "Bak")
	_ekle("wb_sifon", "Zincir", Vector3(W[0] + 0.125, 1.45, 6.16 - 0.272), Vector3(0.14, 0.42, 0.14), "Çek", _sifon)
	_ekle("wb_klozet", "Klozet", Vector3(W[0] + 0.42, 0.30, 6.16), Vector3(0.52, 0.36, 0.40), "Bak", _klozete_bak)
	_ekle("wb_dus", "Duş", Vector3(DUS - 0.05, 1.07, S[3] - 0.10), Vector3(0.30, 0.22, 0.14), "Aç", _dus_ac)
	_ekle("wb_perde", "Duş perdesi", Vector3(-6.93, 1.1, KABIN + 0.04), Vector3(0.44, 1.7, 0.12), "Çek", _perde_cek)
	_ekle("wb_kazan", "Kazan", Vector3(-3.98, 1.0, 9.80), Vector3(0.70, 1.9, 0.70), "Bak")

func _ekle(id: String, ad: String, yer: Vector3, boy: Vector3, ey: String, yap := Callable()) -> void:
	var n := k._ekle(id, ad, yer, boy, ey, yap)
	k.remove_child(n)
	add_child(n) # oda görünmezken kullanılamaz

func _bekle(s: float) -> void:
	await get_tree().create_timer(s, false).timeout

func _soyle(id: String) -> void:
	d.kullanim.soyle(id, null, 0.6)

func _uzan() -> void:
	d.kullanim.uzan("tut")

func _dongu(ad: String, nere: Node3D, db: float, perde := 1.0, uzak := 10.0) -> void:
	_sustur(ad + nere.name)
	var s := Ses.efekt_3b(ad, nere, db, true, uzak)
	s.pitch_scale = perde
	_ses[ad + nere.name] = s

func _sustur(anahtar: String) -> void:
	var s: Variant = _ses.get(anahtar)
	_ses.erase(anahtar)
	if is_instance_valid(s):
		(s as Node).queue_free()

func _yenile() -> void: # bakılan şeyin yazısı değişti
	Arayuz.ipucu(d.oyuncu.hedef)

## Kapı: ilk seferde çalınır, su kesilir, kilit kendiliğinden döner. Sonra açılıp kapanır.
func kapi() -> void:
	if k.mesgul or _calindi:
		return
	if not acildi:
		_calindi = true
		await k._cal("k_wc")
		await _bekle(1.6)
		_calindi = false
		if acildi:
			return
		acildi = true
		Ses.efekt_3b("anahtar", kanat, -5.0).pitch_scale = 0.8
		k._dil.material_override = d.madde("9aa08c", 0.6)
		(k.e["k_wc"] as Etkilesim).eylem = "Aç"
		_yenile()
		return
	_kanadi_ac(not acik)

func _kanadi_ac(ac: bool) -> void:
	_uzan()
	acik = ac
	if ac:
		visible = true
		ayna.ortam(d.ortam)
	Ses.efekt_3b("kapi_ac", kanat, -3.0)
	Ses.efekt_3b("gicirti", kanat, -14.0).pitch_scale = 1.25
	kn.cevir(ac)
	(k.e["k_wc"] as Etkilesim).eylem = "Kapat" if ac else "Aç"
	_yenile()

func isik() -> void:
	isik_acik = not isik_acik
	_uzan()
	Ses.efekt("tik", -6.0, 0.8)
	(_o["anahtar"] as Node3D).rotation_degrees.z = 0.0 if isik_acik else 90.0
	for l in _isiklar:
		l.visible = isik_acik
	for n in _ampuller:
		n.visible = isik_acik
	cam_mz.set_shader_parameter("isik", 1.0 if isik_acik else 0.05)
	k._wc_isik.visible = isik_acik
	(k.e["wb_isik"] as Etkilesim).eylem = "Söndür" if isik_acik else "Yak"
	_yenile()

func _olu_musluk() -> void:
	_uzan()
	var kl: Node3D = _o["kol0"]
	var t := create_tween()
	t.tween_property(kl, "rotation_degrees:y", kl.rotation_degrees.y + 120.0, 0.5)
	t.tween_interval(1.8)
	t.tween_property(kl, "rotation_degrees:y", kl.rotation_degrees.y, 0.5)
	Ses.efekt_3b("boru", kl, -8.0)
	Ses.efekt_3b("nefes_ver", kl, -8.0).pitch_scale = 0.6
	_soyle("wb_musluk_olu")

func _musluk(i: int) -> void:
	var id := "wb_musluk" if i == 1 else "wb_musluk2"
	var ac: bool = not _hal.get(id, false)
	_hal[id] = ac
	_uzan()
	var su: MeshInstance3D = _o["su%d" % i]
	create_tween().tween_property(_o["kol%d" % i], "rotation_degrees:y", 170.0 if ac else -10.0, 0.45)
	(k.e[id] as Etkilesim).eylem = "Kapat" if ac else "Aç"
	_yenile()
	if not ac:
		su.visible = false
		(_o["sicra%d" % i] as GPUParticles3D).emitting = false
		_sustur("su_dongu" + su.name)
		return
	if i == 1:
		Ses.efekt_3b("boru", su, -9.0)
		await _bekle(0.7)
	if not _hal[id]:
		return
	su.visible = true
	(_o["sicra%d" % i] as GPUParticles3D).emitting = true
	_dongu("su_dongu", su, -8.0, 1.0 if i == 1 else 1.12)
	if i == 1: # önce pas, sonra su
		var m: StandardMaterial3D = su.material_override
		var temiz: Color = d._su_mz().albedo_color
		m.albedo_color = Color(0.30, 0.13, 0.03, 0.85)
		m.emission = Color(0.10, 0.04, 0.01)
		var t := create_tween().set_parallel()
		t.tween_property(m, "albedo_color", temiz, 5.0).set_delay(1.2)
		t.tween_property(m, "emission", Color("8fa4ad"), 5.0).set_delay(1.2)
		_soyle("wb_musluk")

func _bolme() -> void:
	var ac: bool = not _hal.get("bolme", false)
	_hal["bolme"] = ac
	_uzan()
	var g: Node3D = _o["bolme0"]
	(_o["bolme_c0"] as CollisionShape3D).disabled = true # açıkken yolu kesmez
	Ses.efekt_3b("gicirti", g, -10.0).pitch_scale = 1.35
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(g, "rotation_degrees:y", 8.0 if ac else -90.0, 0.8)
	var n: Etkilesim = k.e["wb_bolme"]
	n.eylem = "Kapat" if ac else "Aç"
	n.position = Vector3(BOLME + 0.33, 1.05, 5.80) if ac else Vector3(BOLME, 1.05, 6.16)
	n.rotation_degrees.y = 98.0 if ac else 0.0
	_yenile()
	await t.finished
	if not _hal["bolme"]:
		(_o["bolme_c0"] as CollisionShape3D).disabled = false

func _dolu() -> void:
	if k.mesgul:
		return
	k.mesgul = true
	var n: Etkilesim = k.e["wb_dolu"]
	for i in 2:
		Ses.efekt_3b("kapi_vur", n, -10.0 - i).pitch_scale = 1.2
		await _bekle(0.32)
	await _bekle(1.4)
	k.mesgul = false
	_soyle("wb_dolu")

func _sifon() -> void:
	if _hal.get("sifon", false):
		return
	_hal["sifon"] = true
	_uzan()
	var z: Node3D = _o["zincir0"]
	var su: Node3D = _o["klozet_su0"]
	var y := z.position.y
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(z, "position:y", y - 0.075, 0.22)
	t.tween_property(z, "position:y", y, 0.35)
	Ses.efekt_3b("kapak", z, -6.0).pitch_scale = 0.8
	await _bekle(0.25)
	Ses.efekt_3b("kova_dok", su, 2.0).pitch_scale = 0.62
	_dongu("su_dongu", su, -4.0, 0.7)
	var t2 := create_tween().set_trans(Tween.TRANS_SINE)
	t2.tween_property(su, "position:y", 0.245, 0.7)
	t2.parallel().tween_property(su, "rotation_degrees:y", 540.0, 1.6)
	t2.tween_property(su, "position:y", 0.160, 0.9)
	t2.parallel().tween_property(su, "scale", Vector3(0.6, 1, 0.8), 0.9)
	t2.tween_interval(1.0)
	t2.tween_property(su, "position:y", 0.206, 5.0)
	t2.parallel().tween_property(su, "scale", Vector3(1, 1, 1.28), 5.0)
	_soyle("wb_sifon")
	await _bekle(2.4)
	_dongu("su_dongu", su, -17.0, 1.5) # rezervuar dolar
	await _bekle(6.5)
	_sustur("su_dongu" + su.name)
	Ses.efekt_3b("boru", z, -16.0)
	su.rotation_degrees.y = 0.0
	_hal["sifon"] = false

func _klozete_bak() -> void:
	if d.kullanim.sigara.iciliyor() or d.kullanim.sigara.durum == Sigara.BITIK:
		d.kullanim.sigara_sondur()
	else:
		_soyle("wb_klozet")

func _dus_ac() -> void:
	var ac: bool = not _hal.get("dus", false)
	_hal["dus"] = ac
	_uzan()
	(k.e["wb_dus"] as Etkilesim).eylem = "Kapat" if ac else "Aç"
	_yenile()
	for s in 2:
		create_tween().tween_property(_o["vana%d" % s], "rotation_degrees:z", 200.0 if ac else 0.0, 0.7)
	var g: Node3D = _o["dus"]
	if not ac:
		g.visible = false
		(_o["dus_sicra"] as GPUParticles3D).emitting = false
		(_o["dus_buhar"] as GPUParticles3D).emitting = false
		_sustur("yagmur_dongu" + g.name)
		_sustur("su_dongu" + g.name)
		create_tween().tween_property(ayna, "bugu", 0.0, 18.0)
		create_tween().tween_property(_o["ibre"], "rotation_degrees:z", 70.0, 6.0)
		return
	Ses.efekt_3b("boru", g, -3.0)
	_soyle("wb_dus")
	await _bekle(1.1)
	if not _hal["dus"]:
		return
	g.visible = true
	(_o["dus_sicra"] as GPUParticles3D).emitting = true
	_dongu("su_dongu", g, -4.0, 1.25, 12.0)
	_dongu("yagmur_dongu", g, -12.0, 1.3, 12.0)
	create_tween().tween_property(_o["ibre"], "rotation_degrees:z", -40.0, 9.0)
	await _bekle(2.5)
	if _hal["dus"]:
		(_o["dus_buhar"] as GPUParticles3D).emitting = true
		create_tween().tween_property(ayna, "bugu", 0.85, 14.0)

func _perde_cek() -> void:
	var ac: bool = not _hal.get("perde", false)
	_hal["perde"] = ac
	_uzan()
	Ses.efekt_3b("surukle", _o["perde"], -12.0).pitch_scale = 1.7
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_o["perde"], "scale:x", 1.0 if ac else 0.40, 0.8)
	(k.e["wb_perde"] as Etkilesim).eylem = "Aç" if ac else "Çek"
	_yenile()
	_soyle("wb_perde")

## Eve dönünce açık kalan sular susar, kapı kapanır.
func toparla() -> void:
	for x: String in ["dus", "wb_musluk", "wb_musluk2"]:
		if _hal.get(x, false):
			(_dus_ac if x == "dus" else _musluk.bind(1 if x == "wb_musluk" else 2)).call()
	for x: String in _ses.keys():
		_sustur(x)
	acik = false
	kn.hemen_kapat()
	if acildi:
		(k.e["k_wc"] as Etkilesim).eylem = "Aç"

func icinde() -> bool:
	return d.oyuncu.position.z > 5.5 and d.oyuncu.position.y > -0.5

var _dt := 0.0
func _process(dt: float) -> void:
	if not k.disarida:
		return
	var ic := icinde()
	visible = (acik or ic or kn.oynuyor) and not k.asagida()
	if not visible:
		return
	(k.e["wb_klozet"] as Etkilesim).eylem = "Sigarayı at" if d.kullanim.sigara.iciliyor() else ("İzmariti at" if d.kullanim.sigara.durum == Sigara.BITIK else "Bak")
	# kapalı duş başlığı damlatır
	_dt -= dt
	if _dt <= 0.0 and not _hal.get("dus", false):
		_dt = _r.randf_range(1.2, 2.6)
		var n: Node3D = _o["damla"]
		n.position = _o["damla_y"]
		n.scale = Vector3.ONE * 0.2
		var t := create_tween()
		t.tween_property(n, "scale", Vector3(0.9, 1.3, 0.9), 0.5)
		t.tween_property(n, "position:y", 0.05, 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(func() -> void:
			n.scale = Vector3.ONE * 0.01
			if not _hal.get("dus", false):
				Ses.efekt_3b("damla%d" % (randi() % 4), n, -12.0, false, 9.0))
