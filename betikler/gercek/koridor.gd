class_name DaireKoridor
extends Node3D
## Nefes Pansiyonu'nun gerçekçi üçüncü kat koridoru. Yalnız dairenin kapısı açıkken ya da Deniz dışarıdayken çizilir.
## Duvardaki panonun kâğıtları gorsel/kp_*.png, yerleri veri/koridor_pano.json içindedir (araclar/koridor_pano.py).

const X0 := -8.1            ## merdiven ağzı
const X1 := 5.9
const Z0 := 3.2             ## dairenin tarafındaki duvar
const Z1 := 5.3
const Y := Daire.Y
const KAPI := 0.9           ## 35 numaranın ortası
const DELIK := Vector3(4.65, Y, 4.22)
const PANO := Vector3(-1.72, 1.56, Z0 + 0.03)
const NOBET := Vector3(-0.72, 0, 4.90)
const MERDIVEN := -9.3      ## ilk basamak
const FOV_KAGIT := 40.0
const ASN := -6.65          ## asansörün ortası (x)
const ASN_K := 0.70          ## asansör kapısının yarı genişliği
const ASN_G := 0.96          ## kabinin iç yarı genişliği
const ASN_D := 1.90          ## kabinin derinliği; önü z 3.08'de
const ASN_PANO := Vector3(ASN + ASN_G - 0.03, 1.30, 2.70)
const DUGMELER := ["3", "2", "1", "Z", "imdat"]
const DUGME_YAZI := "Tıkla ya da bas: 3, 2, 1, Z, İ    Boşluk: çekil"
const KAT_ADI := {"3": "3. kat", "2": "2. kat", "1": "1. kat", "Z": "Zemin kat", "imdat": "İmdat zili"}
const KAT_ACI := {"3": -67.5, "2": -22.5, "1": 22.5, "Z": 67.5}
const KAT_BOY := 3.2
const KAT_Y := {"3": 0.0, "2": -46.6, "1": -KAT_BOY, "Z": -2.0 * KAT_BOY} ## döşemelerin gerçek yeri
## Merdiven üçüncü katı doğrudan birinciye bağlar: arada kat yoktur. Asansör ise aradaki ikinci kattan geçer.
## İkinci katın kuyusu başka yerdedir (y -42'nin altı); kabin karşısında yalnız tuğla varken oraya atlar, dikiş görünmez.
## Atlama boyu tuğla dokusunun (1.4 m) katıdır.
const DERIN := {"3": 0.0, "2": -4.6, "1": -10.2, "Z": -13.4} ## kuyunun yolcuya göründüğü derinlik
const GEC1 := -2.3             ## bundan aşağısı ikinci katın kuyusudur
const GEC2 := -6.9             ## bundan aşağısı yine gerçek kuyu
const KURULU := ["3", "2", "1"]     ## asansörün durabildiği katlar; yeni koridor kuruldukça buraya eklenir
const KOVALAR := [Vector3(-3.55, 0, 4.98), Vector3(2.32, 0, 4.55)]

var d: Daire
var a: DaireAyrinti
var e := {}                 ## etkileşimler
var disarida := false
var mesgul := false         ## kapıdan geçiyor
var okunan := -1            ## panoda okunan kâğıt
var kagitlar: Array = []
var _saklanan := {}         ## dışarıdayken kapatılan parçalar ve önceki görünürlükleri
var _son := -1
var _goz := Vector3.ZERO
var _su: AudioStreamPlayer3D
var _cizirti: AudioStreamPlayer3D
var _damla := [1.0, 2.2]
var _damla_n: Array[MeshInstance3D] = []
var _seyrek := 1.0
var _r := RandomNumberGenerator.new()
var _kabin: Node3D          ## asansör kabini
var kat := "Z"               ## kabinin bulunduğu kat
var kafesler := {}          ## kat -> {p: parçalar [düğüm, tür, sıra, yön], c: çarpma, acik, e: etkileşim, ibre, dugme}
var _kafes_acik: bool:
	get: return kafesler.get(kat, {}).get("acik", false)
var evre := -1              ## yolcu kuyunun neresinde: 0 üst, 1 ikinci katın kuyusu, 2 alt, -1 yolda değil
var _derin := -13.4
var _kapak1: Node3D         ## yolculukta öteki katın kapısını örten tuğla
var _kapak3: Node3D
var _parca: MeshInstance3D  ## yerdeki gazete parçası
var _parca_elde := false
var _parca_birak := false
var _duyuruda := false
var yolda := false          ## kabin iki kat arasında
var kovan: Node3D           ## merdiven kovası: iki kattan da görünür
var _kuyu: Node3D           ## asansör kuyusu
var birinci: BirinciKat
var _ust_gizli := {}        ## aşağıdayken çizilmeyen üçüncü kat parçaları
var _kat_ses := 2
var dugmede := false        ## düğme panosuna eğilmiş
var _ustunde := -1          ## farenin üstünde durduğu düğme
var _asn_isik: OmniLight3D
var _asn_cam: StandardMaterial3D
var _asn_dugme: Array[MeshInstance3D] = []
var _dil: MeshInstance3D
var banyo: OrtakBanyo
var orulu: MeshInstance3D       ## örülmüş kapının tuğlası
var _wc_isik: OmniLight3D
var _radyo_isik: MeshInstance3D

func kur() -> void:
	_r.seed = 17
	a = d.ayrinti
	banyo = OrtakBanyo.new()
	banyo.k = self
	banyo.d = d
	banyo.a = a
	add_child(_ayri(banyo))
	kovan = _ayri(d.grup(Vector3.ZERO, Vector3.ZERO, self))
	_kuyu = _ayri(d.grup(Vector3.ZERO, Vector3.ZERO, self))
	_kabuk()
	_kapilar()
	_merdiven()
	_asansor()
	_delik()
	_pano_kur()
	_nobet()
	_kovalar_kur()
	_borular()
	_isiklar()
	_eskit()
	banyo.kur()
	_birlestir()
	_birlestir(kovan)
	_birlestir(_kuyu)
	birinci = BirinciKat.new()
	birinci.k = self
	birinci.d = d
	birinci.a = a
	birinci.position.y = -KAT_BOY
	add_child(_ayri(birinci))
	birinci.kur()
	visible = false

# ------------------------------------------------------------------ yardımcılar
func _ayri(n: Node3D) -> Node3D:
	n.set_meta("ayri", true)
	return n

func _engel(boy: Vector3, yer: Vector3, kok: Node3D = self) -> CollisionShape3D:
	var s := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = boy
	c.shape = b
	s.position = yer
	s.add_child(c)
	kok.add_child(s)
	return c

func _ekle(id: String, ad: String, yer: Vector3, boy: Vector3, ey: String, yap := Callable(), kok: Node3D = self) -> Etkilesim:
	var n := Etkilesim.new(id, ad, boy, ey)
	n.position = yer
	n.yap = func() -> void:
		if yap.is_valid():
			yap.call()
		else:
			Arayuz.diyalog(id, n)
	kok.add_child(n)
	e[id] = n
	return n

func _resim(dosya: String, puruz := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(dosya)
	m.roughness = puruz
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m

func _levha(ad: String, boy: Vector2, yer: Vector3, eb: Node3D, don := Vector3.ZERO) -> void:
	var q := QuadMesh.new()
	q.size = boy
	_ayri(d.koy(q, yer, _resim("res://gorsel/tabela_%s.png" % ad, 0.32), eb, don))

## Duran parçalar maddesine göre tek ağda toplanır.
## Düz duran maddeleri yıpranmış karşılıklarıyla değiştirir; hazır modellerin üstüne kir örtüsü takar.
## [boya, astar, dökülme, pas (0 ahşap, 1 demir, 2 pirinç), pürüz, metal, tür]
func _eskit() -> void:
	var ES := {
		d.madde("35291f", 0.45): ["523f31", "8a8468", -0.010, 0, 0.62, 0.0, 0],
		d.dokulu("wooden_panels", "2k", 2.1, "8fa0a2", 0.9): ["c9bfae", "", 0.0, 0, 0.9, 0.0, 3],
		d.dokulu("wooden_panels", "2k", 2.1, "5d4432", 0.8): ["a08568", "", 0.0, 0, 0.9, 0.0, 3],
		d.dokulu("wooden_panels", "2k", 2.1, "6a4a34", 0.6): ["b08a66", "", 0.0, 0, 0.8, 0.0, 3],
		d.dokulu("old_wooden_floor_01", "2k", 2.0, "8a9390", 0.72): ["9aa09a", "", 0.0, 0, 0.80, 0.0, 1],
		d.dokulu("dirty_carpet", "1k", 0.6, "a85a4e"): ["b0685a", "", 0.0, 0, 1.0, 0.0, 2],
		d.dokulu("dirty_carpet", "1k", 0.6, "c8a08c"): ["b88f7c", "", 0.0, 0, 1.0, 0.0, 2],
		d.madde("2b2d2f", 0.45, 0.75): ["56605a", "5e3a2c", -0.010, 1, 0.55, 0.25, 0],
		d.madde("26282b", 0.5, 0.7): ["4c5450", "5e3a2c", -0.015, 1, 0.55, 0.25, 0],
		d.madde("5b4a3c", 0.55, 0.6, 0.0, 5.0): ["7d725c", "5e3a2c", 0.045, 1, 0.60, 0.0, 0],
		d.madde("3a3530", 0.5, 0.8): ["4a4238", "4a3024", 0.055, 1, 0.70, 0.3, 0],
		d.madde("8f8c82", 0.42, 0.25): ["8c8672", "6a4636", 0.005, 1, 0.58, 0.0, 0],
		d.madde("6d5a3a", 0.4, 0.9): ["8a7046", "5a5236", -0.010, 2, 0.48, 0.5, 0],
		d.madde("2a1d16", 0.4): ["4a3426", "2c201a", 0.000, 0, 0.6, 0.0, 0],
		d.madde("6e2018", 0.45): ["7a261c", "4a4038", 0.010, 1, 0.55, 0.0, 0],
		d.madde("8a6a34", 0.32, 1.0): ["94784a", "5c5438", -0.010, 2, 0.46, 0.5, 0],
		d.madde("8a6a34", 0.4, 0.9): ["94784a", "5c5438", -0.010, 2, 0.46, 0.5, 0],
		d.madde("7a6034", 0.35, 1.0): ["8a7044", "5c5438", 0.000, 2, 0.48, 0.5, 0],
		d.madde("a08a58", 0.3, 0.9): ["94845c", "5c5438", -0.010, 2, 0.46, 0.5, 0],
		d.madde("9a8a60", 0.3, 1.0): ["8a7c58", "5a4a34", -0.005, 1, 0.5, 0.5, 0],
		d.madde("8b8780", 0.35, 1.0): ["857f74", "5a4636", 0.005, 1, 0.5, 0.45, 0],
		d.madde("6f6a60", 0.4, 1.0): ["6f685c", "5a3626", 0.025, 1, 0.55, 0.4, 0],
		d.madde("3a2114", 0.35): ["4e3120", "7a6248", 0.000, 0, 0.55, 0.0, 0],
		d.madde("6b5430", 0.5, 0.3): ["7a6440", "5c5438", 0.000, 2, 0.5, 0.4, 0],
		a._iki_yuz(d.madde("6f7c80", 0.26, 0.0, 0.0, 7.0)): ["7d898a", "24262a", 0.000, 1, 0.34, 0.0, 0],
		a._iki_yuz(d.madde("8a5a48", 0.26, 0.0, 0.0, 7.0)): ["8e6150", "24262a", 0.010, 1, 0.34, 0.0, 0],
	}
	for r: String in ["4a463c", "55503f"]: # paspaslar
		ES[d.dokulu("dirty_carpet", "1k", 0.6, r)] = ["6e6654", "", 0.0, 0, 1.0, 0.0, 4]
	for r: String in ["3f464d", "6a3a30"]:
		ES[a._iki_yuz(d.dokulu("poly_wool_herringbone", "1k", 0.30, r))] = [{"3f464d": "5a636a", "6a3a30": "80493c"}[r], "", 0.0, 0, 1.0, 0.0, 4]
	var kar := ShaderMaterial.new()
	kar.shader = load("res://golgelendirici/kar_gercek.gdshader")
	kar.set_shader_parameter("gurultu", load("res://gorsel/gurultu.png"))
	var kr := d.madde("b9c0cc", 0.72, 0.0, 0.0, 1.5)
	var mantar := d._mantar()
	var yeni := {kr: kar, a._iki_yuz(kr): kar}
	for m: StandardMaterial3D in ES:
		yeni[m] = _eski_mz(m, ES[m])
	yeni[mantar] = _eski_mz(mantar, ["ffffff", "", 0.0, 0, 1.0, 0.0, 5])
	for n: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if yeni.has(n.material_override):
			n.material_override = yeni[n.material_override]

func _eski_mz(m: StandardMaterial3D, q: Array) -> ShaderMaterial:
	var z := ShaderMaterial.new()
	var g: Shader = load("res://golgelendirici/eski_gercek.gdshader")
	if m.cull_mode == BaseMaterial3D.CULL_DISABLED:
		g = g.duplicate()
		g.code = g.code.replace("shader_type spatial;", "shader_type spatial;\nrender_mode cull_disabled;")
	z.shader = g
	z.set_shader_parameter("gurultu", load("res://gorsel/gurultu.png"))
	z.set_shader_parameter("boya", Color(q[0]))
	z.set_shader_parameter("astar", Color(q[1] if q[1] != "" else q[0]))
	z.set_shader_parameter("miktar", q[2])
	z.set_shader_parameter("pas", float(q[3]))
	z.set_shader_parameter("puruz", q[4])
	z.set_shader_parameter("metal", q[5])
	z.set_shader_parameter("tur", float(q[6]))
	if m.albedo_texture:
		z.set_shader_parameter("metre", 1.0 / m.uv1_scale.x)
		z.set_shader_parameter("doku", m.albedo_texture)
		if m.normal_texture:
			z.set_shader_parameter("doku_n", m.normal_texture)
		if m.roughness_texture:
			z.set_shader_parameter("doku_p", m.roughness_texture)
	return z

func _kirlet(n: Node3D, kir: String, alt: String, dokul := 0.0, olcek := 1.0) -> void:
	var z := ShaderMaterial.new()
	z.shader = load("res://golgelendirici/kir_ortu.gdshader")
	z.set_shader_parameter("gurultu", load("res://gorsel/gurultu.png"))
	z.set_shader_parameter("kir", Color(kir))
	z.set_shader_parameter("alt", Color(alt))
	z.set_shader_parameter("dokul", dokul)
	z.set_shader_parameter("olcek", olcek)
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		m.material_overlay = z

func _birlestir(kok: Node3D = self) -> void:
	var y := {}
	for n: MeshInstance3D in kok.find_children("*", "MeshInstance3D", true, false):
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		var p: Node = n
		var ayri := false
		while p != kok:
			ayri = ayri or p.has_meta("ayri")
			p = p.get_parent()
		if ayri or n.material_override == null or n.get_children().any(func(c: Node) -> bool: return not c is StaticBody3D):
			continue
		for c in n.get_children(): # çarpma gövdesi kalır, örgü birleşir: desen bütün duvarda aynı uzaydan gelir
			c.reparent(kok)
		y.get_or_add(n.material_override, []).append(n)
	var ters := kok.global_transform.affine_inverse()
	for mz: Material in y:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for n: MeshInstance3D in y[mz]:
			st.append_from(n.mesh, 0, ters * n.global_transform)
			n.queue_free()
		var o := MeshInstance3D.new()
		o.mesh = st.commit()
		o.material_override = mz
		o.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		kok.add_child(o)

# ------------------------------------------------------------------ duvar, zemin, tavan
func _duvar_mz() -> ShaderMaterial:
	var m := d._duvar_mz().duplicate() as ShaderMaterial
	m.set_shader_parameter("boya", Color(0.34, 0.40, 0.44))
	m.set_shader_parameter("yirtik", 0.575)
	return m

func _kabuk() -> void:
	var dv := _duvar_mz()
	var sv := d.dokulu("worn_plaster_wall", "2k", 1.8, "8a8881")
	var zm := d.dokulu("old_wooden_floor_01", "2k", 2.0, "8a9390", 0.72)
	var lm := d.dokulu("wooden_panels", "2k", 2.1, "8fa0a2", 0.9)
	var ah := d.madde("35291f", 0.45)
	var orta := (X0 + X1) * 0.5
	var gen := X1 - X0
	var zo := (Z0 + Z1) * 0.5
	d.blok(Vector3(gen + 1.4, 0.2, Z1 - Z0 + 0.3), Vector3(orta - 0.6, -0.1, zo + 0.05), zm, true, self)
	# tavan: deliğin çevresinden dört parça
	var dx := 0.62
	var dz := 0.52
	for q: Array in [[X0, DELIK.x - dx, Z0, Z1], [DELIK.x + dx, X1, Z0, Z1], [DELIK.x - dx, DELIK.x + dx, Z0, DELIK.z - dz], [DELIK.x - dx, DELIK.x + dx, DELIK.z + dz, Z1]]:
		d.blok(Vector3(q[1] - q[0], 0.2, q[3] - q[2]), Vector3((q[0] + q[1]) * 0.5, Y + 0.1, (q[2] + q[3]) * 0.5), sv, false, self)
	# kuzey duvarı: 35'in kapı boşluğu x 0.4..1.4
	for q: Array in [[X0, ASN - ASN_K], [ASN + ASN_K, 0.4], [1.4, X1]]:
		d.blok(Vector3(q[1] - q[0], Y, 0.06), Vector3((q[0] + q[1]) * 0.5, Y * 0.5, Z0 + 0.03 - 0.03), dv, true, self)
	d.blok(Vector3(1.0, Y - 2.1, 0.06), Vector3(KAPI, (Y + 2.1) * 0.5, Z0), dv, false, self)
	d.blok(Vector3(ASN_K * 2.0, Y - 2.15, 0.06), Vector3(ASN, (Y + 2.15) * 0.5, Z0), dv, false, self)
	d.blok(Vector3(1.0, 0.025, 0.32), Vector3(KAPI, 0.002, Z0 - 0.13), ah, false, self) # eşik
	# güney duvarı: örülmüş kapı ve aralık duran 34 için boşluklu
	var x := X0
	for b: float in [OrtakBanyo.KX, 0.55, 3.15]:
		d.blok(Vector3(b - 0.5 - x, Y, 0.3), Vector3((b - 0.5 + x) * 0.5, Y * 0.5, Z1 + 0.15), dv, true, self)
		d.blok(Vector3(1.0, Y - 2.1, 0.3), Vector3(b, (Y + 2.1) * 0.5, Z1 + 0.15), dv, false, self)
		x = b + 0.5
	d.blok(Vector3(X1 - x, Y, 0.3), Vector3((X1 + x) * 0.5, Y * 0.5, Z1 + 0.15), dv, true, self)
	d.blok(Vector3(0.3, Y, Z1 - Z0 + 0.4), Vector3(X1 + 0.15, Y * 0.5, zo), dv, true, self)
	# lambri, süpürgelik, korniş; kapılarda kesilir
	var kuzey := [[X0, ASN - ASN_K - 0.11], [ASN + ASN_K + 0.11, -5.05], [-3.95, 0.27], [1.53, X1]]
	var guney := [[X0, -6.55], [-5.45, -2.70], [-1.60, -0.03], [1.13, 2.57], [3.73, X1]]
	for t: Array in [[kuzey, Z0 + 0.03, 1.0], [guney, Z1, -1.0]]:
		for p: Array in t[0]:
			var g: float = p[1] - p[0]
			var c: float = (p[0] + p[1]) * 0.5
			d.blok(Vector3(g, 0.96, 0.024), Vector3(c, 0.48, t[1] + t[2] * 0.010), lm, false, self)
			d.blok(Vector3(g, 0.034, 0.050), Vector3(c, 0.975, t[1] + t[2] * 0.022), ah, false, self)
			d.blok(Vector3(g, 0.13, 0.040), Vector3(c, 0.065, t[1] + t[2] * 0.020), ah, false, self)
		d.blok(Vector3(gen, 0.08, 0.08), Vector3(orta, Y - 0.04, t[1] + t[2] * 0.036), sv, false, self)
	d.blok(Vector3(0.024, 0.96, Z1 - Z0), Vector3(X1 - 0.010, 0.48, zo), lm, false, self)
	d.blok(Vector3(0.050, 0.034, Z1 - Z0), Vector3(X1 - 0.022, 0.975, zo), ah, false, self)
	# yol halısı: ortası yürünmekten solmuş
	var h1 := d.dokulu("dirty_carpet", "1k", 0.6, "a85a4e")
	var h2 := d.dokulu("dirty_carpet", "1k", 0.6, "c8a08c")
	d.blok(Vector3(11.0, 0.010, 1.02), Vector3(-2.35, 0.005, zo + 0.02), h1, false, self)
	d.blok(Vector3(10.96, 0.012, 0.78), Vector3(-2.35, 0.006, zo + 0.02), h2, false, self)
	for q: Array in [[-6.0, 0.9], [-3.4, 1.4], [2.35, 1.6], [3.5, 1.7]]: # ıslaklık
		_ayri(a._leke(2, Vector3(q[0], 0.0135, zo + _r.randf_range(-0.3, 0.4)), Vector2(q[1], q[1] * 0.8), Vector3(-90, 0, 0), 0.8, self))
	for q: Array in [[-3.55, 4.98, 1.5], [2.32, 4.55, 1.7], [-4.95, 4.0, 1.3], [4.65, 4.22, 3.2]]:
		_ayri(a._leke(0, Vector3(q[0], Y - 0.0035, minf(q[1], Z1 - 0.72)), Vector2(q[2], minf(q[2], 1.4)), Vector3(90, _r.randf_range(-8, 8), 0), 1.0, self))

# ------------------------------------------------------------------ kapılar
## Kapı kanadı; ön yüzü yerel +z. ac: aralık (derece), menteşe solda.
func _kanat(x: float, guney: bool, renk: String, no: String, ac := 0.0, cukur := 0.0) -> Node3D:
	var pr := d.madde("a8895a", 0.42, 0.62, 0.0, 9.0)
	var g := d.grup(Vector3(x, 0, Z1 if guney else Z0 + 0.03), Vector3(0, 180 if guney else 0, 0), self)
	var th := absf(x) * 1.7 + 0.4
	var pv := d.koy(GercekKapi.pervaz_ag(0.30 if cukur > 0.0 else 0.06), Vector3.ZERO, GercekKapi.mz(), g)
	GercekKapi.boya(pv, ["5b4433", "5b4433", "8a8468"], Vector4(th + 4.0, 0.01, -9.0, 0.0))
	_ayri(pv)
	var y := d.grup(Vector3(-0.495, 0.006, 0.0 - cukur), Vector3(0, ac, 0), g)
	var kt := d.koy(GercekKapi.kanat_ag() if no != "wc" else GercekKapi.kanat_ag([[0.115, 0.23, 0.875, 0.83]], Rect2(0.175, 1.285, 0.65, 0.65)), Vector3.ZERO, GercekKapi.mz(), y)
	_ayri(kt)
	GercekKapi.boya(kt, [renk, renk, {"32": "6e3a2b", "33": "b0a688", "34": "5f6f5c", "wc": "55696c"}[no]], Vector4(th, {"32": 0.0, "33": 0.02, "34": 0.03, "wc": 0.02}[no], 0.915, 0.0))
	GercekKapi.kol(d, y, 0.915, -1.0, 1.0, {"33": 17.0, "34": 4.0}.get(no, 0.0))
	match no:
		"32": # içeriden üç kilit; birinin yeri tıpayla kapanmış
			GercekKapi.gobek(d, y, 0.915, 1.36, 1.0)
			GercekKapi.gobek(d, y, 0.915, 1.50, 1.0)
			d.boru(0.021, 0.003, Vector3(0.915, 1.64, 0.0225), d.madde("7a5c3c", 0.85, 0.0, 0.0, 12.0), y, Vector3(90, 0, 0))
		"33": # alt aynası çatlamış, kontrplakla yamanmış
			GercekKapi.gobek(d, y, 0.915, 1.36, 1.0)
			GercekKapi.tekmelik(d, y, 1.0)
			var yk := d.grup(Vector3(0.285, 0.60, 0.0285), Vector3(0, 0, -2.4), y)
			GercekKapi.tahta(d, yk, Vector3(0.40, 0.30, 0.006), Vector3.ZERO, 2.7)
			for q: Array in [[-0.18, 0.13], [0.0, 0.135], [0.18, 0.13], [-0.18, -0.13], [0.01, -0.13], [0.175, -0.125]]:
				d.koy(d._top(0.0042), Vector3(q[0], q[1], 0.003), d.madde("2c2622", 0.7, 0.6), yk).scale.z = 0.5
		"34":
			GercekKapi.gobek(d, y, 0.915, 1.36, 1.0)
	if no == "wc": # buzlu camlı banyo kapısı; altında menfez
		GercekKapi.tekmelik(d, y, 1.0, 0.15)
		GercekKapi.tekmelik(d, y, -1.0, 0.20)
		GercekKapi.kol(d, y, 0.915, -1.0, -1.0, 6.0)
		kt.set_instance_shader_parameter("nem", 1.0)
		d.kivrim([Vector3(0.30, 1.225, -0.024), Vector3(0.30, 1.215, -0.060), Vector3(0.30, 1.245, -0.070)], 0.006, pr, y) # iç yüzünde askı
		var dm := d.madde("5d5a50", 0.55, 0.7, 0.0, 6.0)
		d.blok(Vector3(0.44, 0.19, 0.004), Vector3(0.495, 0.42, 0.016), dm, false, y)
		d.blok(Vector3(0.44, 0.19, 0.004), Vector3(0.495, 0.42, -0.016), dm, false, y)
		for i in 7:
			for yz: float in [-1.0, 1.0]:
				d.blok(Vector3(0.40, 0.014, 0.002), Vector3(0.495, 0.355 + i * 0.022, 0.022 * yz), dm, false, y, Vector3(40 * yz, 0, 0))
			d.blok(Vector3(0.40, 0.006, 0.001), Vector3(0.495, 0.345 + i * 0.022, 0.0186), d.madde("060505", 0.95), false, y)
		var cb := d.blok(Vector3(0.65, 0.65, 0.012), Vector3(0.5, 1.61, 0), d.madde("4d5850"), false, y)
		var cz := ShaderMaterial.new()
		cz.shader = load("res://golgelendirici/buzlu_cam.gdshader")
		cz.set_shader_parameter("gurultu", load("res://gorsel/gurultu.png"))
		cb.material_override = cz
		banyo.cam_mz = cz
		_ayri(cb)
		_dil = d.blok(Vector3(0.055, 0.022, 0.004), Vector3(0.93, 1.16, 0.034), d.madde("6e2219", 0.6), false, y)
		_ayri(_dil)
		d.blok(Vector3(0.085, 0.050, 0.014), Vector3(0.93, 1.16, 0.025), pr, false, y)
	if no == "wc":
		_levha("wc", Vector2(0.46, 0.192), Vector3(0, 2.36, 0.012), g)
	else:
		_levha(no, Vector2(0.125, 0.090), Vector3(0.5, 1.965, 0.0250), y)
	return y

func _kapilar() -> void:
	_kanat(-4.5, false, "566473", "33")
	var bk := _kanat(OrtakBanyo.KX, true, "8d9284", "wc", 0.0, 0.26)
	_ayri(bk)
	GercekKapi.birlestir(bk)
	banyo.kanat = bk
	var gv := AnimatableBody3D.new()
	gv.sync_to_physics = false
	banyo.kanat_c = CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.98, 2.08, 0.05)
	banyo.kanat_c.shape = bs
	banyo.kanat_c.position = Vector3(0.495, 1.045, 0)
	gv.add_child(banyo.kanat_c)
	bk.add_child(gv)
	_kanat(-2.15, true, "625c5a", "32")
	# 35: kanat dairenindir; dış pervazı ve numarası burada
	var ah := d.madde("35291f", 0.45)
	var pv := d.koy(GercekKapi.pervaz_ag(0.28), Vector3(KAPI, 0, Z0 + 0.03), GercekKapi.mz(), self)
	GercekKapi.boya(pv, ["5b4433", "5b4433", "8a8468"], Vector4(1.3, 0.02, -9.0, 0.0))
	_ayri(pv)
	_levha("35", Vector2(0.125, 0.090), Vector3(-0.5, 1.969, 0.0252), d.kapi)
	var pas := d.dokulu("dirty_carpet", "1k", 0.6, "4a463c")
	d.blok(Vector3(0.78, 0.016, 0.44), Vector3(KAPI, 0.008, Z0 + 0.36), pas, false, self, Vector3(0, 2, 0))
	# 34: dört santim aralık, arkası karanlık, zinciri takılı
	var k := _kanat(3.15, true, "66503a", "34", 7.0, 0.05)
	d.blok(Vector3(0.90, 2.1, 0.02), Vector3(3.15, 1.05, Z1 + 0.27), d.madde("050506", 1.0), true, self)
	_engel(Vector3(1.0, 2.1, 0.12), Vector3(3.15, 1.05, Z1 + 0.05))
	var zn := d.madde("9a8a60", 0.3, 1.0)
	var bas := k.to_global(Vector3(0.90, 1.32, 0.030)) if k.is_inside_tree() else Vector3(2.72, 1.32, Z1)
	var son := Vector3(2.60, 1.33, Z1 - 0.035)
	for i in 9:
		var t := i / 8.0
		var tr := TorusMesh.new()
		tr.inner_radius = 0.0045
		tr.outer_radius = 0.0080
		tr.rings = 10
		tr.ring_segments = 6
		d.koy(tr, bas.lerp(son, t) - Vector3(0, 0.035 * sin(PI * t), 0), zn, self, Vector3(90 if i % 2 else 0, 0, 0))
	# örülmüş kapı: pervazı duruyor, içi tuğla
	var po := d.koy(GercekKapi.pervaz_ag(0.10), Vector3(0.55, 0, Z1), GercekKapi.mz(), self, Vector3(0, 180, 0))
	GercekKapi.boya(po, ["5b4433", "5b4433", "8a8468"], Vector4(6.6, 0.06, -9.0, 0.0))
	_ayri(po)
	orulu = d.blok(Vector3(1.0, 2.1, 0.10), Vector3(0.55, 1.05, Z1 + 0.10), d.dokulu("red_brick", "2k", 1.2, "6f7a78"), true, self)
	_ayri(orulu)

# ------------------------------------------------------------------ merdiven başı
func _merdiven() -> void:
	var dv := _duvar_mz()
	dv.set_shader_parameter("kuyu", 1.0)
	var sv := d.dokulu("worn_plaster_wall", "2k", 1.8, "8a8881")
	var zm := d.dokulu("old_wooden_floor_01", "2k", 2.0, "8a9390", 0.72)
	var ah := d.madde("35291f", 0.45)
	var dm := d.madde("26282b", 0.5, 0.7)
	var zo := (Z0 + Z1) * 0.5
	var son := -13.3
	var alt := -5.6
	# kovanın duvarları, tavanı, sahanlıkları
	for z: float in [Z0 - 0.07, Z1 + 0.1]:
		d.blok(Vector3(X0 - son, Y - alt, 0.2), Vector3((X0 + son) * 0.5, (Y + alt) * 0.5, z), dv, true, kovan)
	d.blok(Vector3(X0 - son, 0.2, Z1 - Z0 + 0.4), Vector3((X0 + son) * 0.5, Y + 0.1, zo), sv, false, kovan)
	for y: float in [-1.70, -4.90]:
		d.blok(Vector3(1.4, 0.2, Z1 - Z0 + 0.4), Vector3(son + 0.7, y, zo), zm, true, kovan)
	d.blok(Vector3(2.6, 0.2, Z1 - Z0 + 0.4), Vector3(-10.6, alt + 0.1, zo), d.madde("060607", 1.0), false, kovan)
	# uç duvar: her sahanlıkta bir pencere
	var pz := zo + 0.45
	_engel(Vector3(0.2, Y - alt, Z1 - Z0 + 0.4), Vector3(son, (Y + alt) * 0.5, zo), kovan)
	d.blok(Vector3(0.2, Y - alt, pz - 0.42 - Z0), Vector3(son, (Y + alt) * 0.5, (pz - 0.42 + Z0) * 0.5), dv, false, kovan)
	d.blok(Vector3(0.2, Y - alt, Z1 - pz - 0.42), Vector3(son, (Y + alt) * 0.5, (pz + 0.42 + Z1) * 0.5), dv, false, kovan)
	for q: Array in [[alt, -4.0], [-2.45, -0.80], [0.75, Y]]:
		d.blok(Vector3(0.2, q[1] - q[0], 0.84), Vector3(son, (q[0] + q[1]) * 0.5, pz), dv, false, kovan)
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color("3c4a60")
	cm.roughness = 0.25
	cm.emission_enabled = true
	cm.emission = Color("6f8fc4")
	cm.emission_texture = load("res://gorsel/puruz.png")
	cm.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	cm.emission_energy_multiplier = 0.55
	for yk: float in [0.0, -KAT_BOY]:
		_ayri(d.blok(Vector3(0.02, 1.55, 0.84), Vector3(son - 0.04, yk - 0.02, pz), cm, false, kovan))
		for q: Array in [[Vector3(0.05, 1.55, 0.04), Vector3(son + 0.0, -0.02, pz)], [Vector3(0.05, 0.04, 0.84), Vector3(son, 0.25, pz)], [Vector3(0.16, 0.05, 0.96), Vector3(son + 0.10, -0.79, pz)]]:
			d.blok(q[0], q[1] + Vector3(0, yk, 0), ah, false, kovan)
		for i in 2: # inen kol (güney) ve çıkan kol (kuzey)
			var zk := Z1 - 0.52 if i == 0 else Z0 + 0.55
			var yn := -1.0 if i == 0 else 1.0
			for n in 10:
				var x := MERDIVEN - 0.135 - n * 0.27
				var y := yk + yn * 0.16 * (n + 1.0)
				d.blok(Vector3(0.29, 0.035, 0.96), Vector3(x, y - 0.018, zk), zm, false, kovan)
				d.blok(Vector3(0.02, 0.16, 0.96), Vector3(x + 0.130, y + (0.065 if i == 0 else -0.095), zk), ah, false, kovan)
				d.boru(0.008, 0.90, Vector3(x, y + 0.45, zo - 0.02 if i == 0 else zo + 0.02), dm, kovan)
			var b0 := Vector3(MERDIVEN, yk + 0.90 + yn * 0.08, zo - 0.02 if i == 0 else zo + 0.02)
			d.kivrim([b0, b0 + Vector3(-2.7, yn * 1.60, 0)], 0.026, ah, kovan)
			var eg := rad_to_deg(atan2(1.6, 2.7))
			for z: float in [zk - 0.49, zk + 0.49]:
				d.blok(Vector3(3.14, 0.26, 0.03), Vector3(MERDIVEN - 1.35, yk + yn * 0.88 - 0.08, z), ah, false, kovan, Vector3(0, 0, -yn * eg))
		# başlangıç babası
		d.koy(d.torna([[0.0, 0.0], [0.055, 0.0], [0.055, 0.16], [0.032, 0.20], [0.040, 0.50], [0.030, 0.86], [0.055, 0.92], [0.055, 1.02], [0.030, 1.04], [0.052, 1.09], [0.040, 1.14], [0.0, 1.16]]), Vector3(MERDIVEN + 0.06, yk, zo), ah, kovan)
	# yürünen iki kol: basamakların burnundan geçen eğik yüzey
	_rampa(Vector2(MERDIVEN - 0.10, 0.0), Vector2(MERDIVEN - 2.71, -1.6), Z1 - 0.52) # döşemenin kenarından başlar, eşik kalmaz
	_rampa(Vector2(MERDIVEN + 0.265, -KAT_BOY), Vector2(MERDIVEN - 2.435, -1.6), Z0 + 0.55)
	_engel(Vector3(2.62, 4.4, 0.05), Vector3(MERDIVEN - 1.33, -1.0, zo), kovan) # iki kolun arasındaki korkuluk
	# yukarısı yok: sekizinci basamaktan sonra tahta kapatılmış
	for i in 7:
		d.blok(Vector3(0.025, 0.155, 1.06), Vector3(MERDIVEN - 2.02 + 0.012 * (i % 2), 1.36 + i * 0.175, Z0 + 0.55), d.dokulu("old_wooden_floor_01", "2k", 2.0, "8f8377", 0.9), false, kovan, Vector3(_r.randf_range(-3, 3), 0, 0))
	_engel(Vector3(0.1, 2.4, zo - Z0 + 0.1), Vector3(MERDIVEN + 0.02, 1.2, (zo + Z0) * 0.5 - 0.05))
	# iniş haczinden kalan: çözülmüş ip babadan değil duvardaki halkadan sarkar, kartı yere düşmüş. İniş de çıkış da açıktır.
	var ip := d.madde("8a7550", 0.95, 0.0, 0.0, 14.0)
	var s := []
	for i in 13:
		var t := i / 12.0
		s.append(Vector3(MERDIVEN + 0.115 + 0.012 * sin(t * 9.0), maxf(0.94 - 1.10 * t, 0.012), Z1 - 0.022 - 0.20 * smoothstep(0.80, 1.0, t)))
	d.kivrim(s, 0.009, ip, self)
	var q := QuadMesh.new()
	q.size = Vector2(0.21, 0.29)
	_ayri(d.koy(q, Vector3(MERDIVEN + 0.24, 0.006, Z1 - 0.30), _resim("res://gorsel/tabela_haciz.png", 0.9), self, Vector3(-90, 0, 24)))
	# ağız: pervaz
	for z: float in [Z0 + 0.06, Z1 - 0.03]:
		d.blok(Vector3(0.16, Y, 0.07), Vector3(X0, Y * 0.5, z), ah, false, self)
	d.blok(Vector3(0.16, 0.22, Z1 - Z0), Vector3(X0, Y - 0.11, zo), ah, false, self)

func _rampa(a0: Vector2, b0: Vector2, z: float) -> void:
	var y := (b0 - a0).normalized()
	var n := Vector2(y.y, -y.x) if y.x < 0.0 else Vector2(-y.y, y.x)
	var o := (a0 + b0) * 0.5 - n * 0.1
	var c := _engel(Vector3(a0.distance_to(b0), 0.2, 1.04), Vector3(o.x, o.y, z), kovan)
	(c.get_parent() as Node3D).rotation.z = atan2(n.y, n.x) - PI * 0.5

# ------------------------------------------------------------------ asansör
## Kabin ayrı düğümdür: öbür katlar kurulunca aynı kabin aşağı da iner (bkz. HIKAYE.md).
func _asansor() -> void:
	var dm := d.madde("2b2d2f", 0.45, 0.75)
	var tg := d.dokulu("red_brick", "2k", 1.4, "4d504f")
	# kuyu: zeminden çatıya
	var oz := 3.12 - (ASN_D + 0.25) * 0.5
	for x: float in [-1.0, 1.0]:
		d.blok(Vector3(0.1, 10.6, ASN_D + 0.35), Vector3(ASN + x * (ASN_G + 0.15), -1.7, oz), tg, false, _kuyu)
		d.blok(Vector3(0.03, 10.4, 0.05), Vector3(ASN + x * (ASN_G + 0.075), -1.7, 2.05), dm, false, _kuyu) # raylar
		# kuyunun koridor duvarına bakan yüzü
		d.blok(Vector3(ASN_G - ASN_K + 0.12, 10.6, 0.03), Vector3(ASN + x * (ASN_K + ASN_G + 0.12) * 0.5, -1.7, 3.145), tg, false, _kuyu)
	d.blok(Vector3(ASN_G * 2.0 + 0.4, 10.6, 0.1), Vector3(ASN, -1.7, 3.0 - ASN_D - 0.1), tg, false, _kuyu)
	d.blok(Vector3(ASN_G * 2.0 + 0.4, 0.1, ASN_D + 0.35), Vector3(ASN, 3.6, oz), dm, false, _kuyu)
	for y: Array in [[-1.03, -0.02], [-5.6, -3.22]]: # iki kapının arası: kabin yürürken önünden geçer
		d.blok(Vector3(ASN_K * 2.0 + 0.02, y[1] - y[0], 0.03), Vector3(ASN, (y[0] + y[1]) * 0.5, 3.145), tg, true, _kuyu)
	_kabini_kur(d.madde("35291f", 0.45), dm)
	asansor_kapisi(self, "3")
	_ikinci_kat(tg, dm, oz)
	_ekle("k_asansor", "Kat düğmeleri", ASN_PANO - _kabin.position + Vector3(0, _kabin.position.y, 0), Vector3(0.07, 0.42, 0.20), "Seç", _dugmelere_bak, _kabin)
	_asansor_kagitlari()
	_ekle("k_asn_ayna", "Asansör aynası", Vector3(0, 1.52, 3.13 - ASN_D - _kabin.position.z), Vector3(0.72, 0.98, 0.06), "Bak", Callable(), _kabin)

## İkinci kat: kapısı vardır, ardı örülüdür. Yalnız asansörden görünür.
func _ikinci_kat(tg: Material, dm: Material, oz: float) -> void:
	var y0 := -50.2
	var y1 := -41.4
	var h := y1 - y0
	var o := (y0 + y1) * 0.5
	var f: float = KAT_Y["2"]
	for x: float in [-1.0, 1.0]:
		d.blok(Vector3(0.1, h, ASN_D + 0.35), Vector3(ASN + x * (ASN_G + 0.15), o, oz), tg, false, _kuyu)
		d.blok(Vector3(0.03, h, 0.05), Vector3(ASN + x * (ASN_G + 0.075), o, 2.05), dm, false, _kuyu)
		d.blok(Vector3(ASN_G - ASN_K + 0.12, h, 0.03), Vector3(ASN + x * (ASN_K + ASN_G + 0.12) * 0.5, o, 3.145), tg, false, _kuyu)
	d.blok(Vector3(ASN_G * 2.0 + 0.4, h, 0.1), Vector3(ASN, o, 3.0 - ASN_D - 0.1), tg, false, _kuyu)
	for y: Array in [[y0, f - 0.02], [f + 2.17, y1]]:
		d.blok(Vector3(ASN_K * 2.0 + 0.02, y[1] - y[0], 0.03), Vector3(ASN, (y[0] + y[1]) * 0.5, 3.145), tg, true, _kuyu)
	# yolculukta öteki katın kapısını örtenler
	_kapak1 = _ayri(d.blok(Vector3(ASN_K * 2.0 + 0.02, 2.19, 0.03), Vector3(ASN, -2.125, 3.145), tg, false, _kuyu))
	_kapak3 = _ayri(d.blok(Vector3(ASN_K * 2.0 + 0.02, 2.62, 0.03), Vector3(ASN, 1.29, 3.145), tg, false, _kuyu))
	_kapak1.visible = false
	_kapak3.visible = false
	var g := _ayri(d.grup(Vector3(0, f, 0), Vector3.ZERO, _kuyu))
	asansor_kapisi(g, "2")
	d.blok(Vector3(1.8, 0.1, 0.34), Vector3(ASN, -0.05, 3.30), d.dokulu("old_wooden_floor_01", "2k", 2.0, "8a9390", 0.72), true, g)
	# acele örülmüş duvar: sıralar kaçık, harç dolgun
	var tu := d.dokulu("red_brick", "2k", 1.2, "7d8280")
	var hr := d.dokulu("worn_plaster_wall", "2k", 1.8, "77736b")
	d.blok(Vector3(1.8, 2.4, 0.06), Vector3(ASN, 1.15, 3.329), hr, true, g)
	var r := RandomNumberGenerator.new()
	r.seed = 2
	for j in 30:
		var y := 0.036 + j * 0.0735
		var x := -0.80 + (0.11 if j % 2 else 0.0)
		while x < 0.80:
			var b := 0.205 + r.randf_range(-0.012, 0.004)
			d.blok(Vector3(b, 0.061 + r.randf_range(-0.004, 0.003), 0.07), Vector3(ASN + x + 0.10, y + r.randf_range(-0.004, 0.004), 3.325 + r.randf_range(-0.010, 0.006)), tu, false, g, Vector3(r.randf_range(-1.5, 1.5), r.randf_range(-1.6, 1.6), r.randf_range(-1.1, 1.1)))
			x += 0.220
	_birlestir(g)
	_ekle("k2_duvar", "İkinci kat", Vector3(ASN, 1.10, 3.32), Vector3(ASN_K * 2.0, 2.1, 0.10), "Vur", _duvara_vur, g)

## Duvara vurulur; biraz sonra öteki yandan karşılık gelir.
func _duvara_vur() -> void:
	if mesgul:
		return
	mesgul = true
	d.kullanim.uzan("tut")
	var n: Etkilesim = e["k2_duvar"]
	for i in 3:
		Ses.efekt_3b("kapi_vur", n, -13.0).pitch_scale = 0.62
		await get_tree().create_timer(0.34, false).timeout
	await get_tree().create_timer(1.7, false).timeout
	for i in 2:
		Ses.efekt_3b("kapi_vur", n, -21.0).pitch_scale = 0.46
		await get_tree().create_timer(0.55, false).timeout
	mesgul = false

func _asansor_kagitlari() -> void:
	var dz := -ASN_D * 0.5 + 0.062
	var q := QuadMesh.new()
	q.size = Vector2(0.27, 0.362)
	var g: Node3D = _ayri(d.grup(Vector3(0.64, 1.53, dz), Vector3(0, 0, -1.6), _kabin))
	_ayri(d.koy(q, Vector3.ZERO, _resim("res://gorsel/kp_akil.png", 0.9), g))
	for x: float in [-0.122, 0.122]:
		for y: float in [-0.168, 0.168]:
			_ayri(d.koy(d._top(0.0055), Vector3(x, y, 0.001), d.madde("8a6a34", 0.32, 1.0), g)).scale.z = 0.5
	_ekle("k_asn_duyuru", "Yönetim duyurusu", Vector3(0.64, 1.53, dz), Vector3(0.28, 0.37, 0.05), "Oku", _duyuru_oku, _kabin)
	# yerdeki gazete parçası: buruşuk, bir köşesi kalkık
	var gr := a._gur(17, 1.0)
	_parca = _ayri(d.koy(a._yuzey(24, 32, func(u: float, v: float) -> Vector3:
		var k := smoothstep(0.55, 1.0, u) * smoothstep(0.55, 1.0, 1.0 - v)
		return Vector3((u - 0.5) * 0.277, (0.5 - v) * 0.3835, 0.004 + 0.045 * k * k + 0.006 * absf(gr.get_noise_2d(u * 3.0, v * 4.0)) + 0.004 * absf(sin(v * PI)))), Vector3(-0.42, 0.004, 0.30), _parca_mz(), _kabin, Vector3(-90, 0, 24)))
	_parca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ekle("k_asn_gazete", "Gazete parçası", Vector3(-0.42, 0.05, 0.30), Vector3(0.38, 0.11, 0.42), "Al, oku", _parca_oku, _kabin)

func _parca_mz() -> StandardMaterial3D:
	var m := _resim("res://gorsel/kp_kayipkat.png", 0.95)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true
	m.emission_texture = m.albedo_texture
	m.emission_energy_multiplier = 0.0
	return m

## Duyuruya eğilir; bir tuşa basınca doğrulur.
func _duyuru_oku() -> void:
	if mesgul or yolda or _duyuruda:
		return
	_duyuruda = true
	var o := d.oyuncu
	o.kilitli = true
	o.velocity = Vector3.ZERO
	var h: Vector3 = (e["k_asn_duyuru"] as Node3D).global_position
	o.egil(h + Vector3(0, 0, 0.362 * 1.12 * 0.5 / tan(deg_to_rad(FOV_KAGIT * 0.5))))
	o.bak(h)
	d.kullanim._fov(FOV_KAGIT, 0.8)
	d.kullanim._alis(0.55)
	d.kullanim.hatirlat("Boşluk: çekil", 0.0)
	Ses.efekt("kagit", -18.0)

func _duyuru_birak() -> void:
	_duyuruda = false
	var o := d.oyuncu
	o.bak(null)
	o.egil(null)
	d.kullanim._fov(Kullanim.FOV)
	d.kullanim._alis(1.0)
	d.kullanim.hatirlat("", 0.0)
	await get_tree().create_timer(0.7, false).timeout
	o.kilitli = false

## Yerden alınır, göz hizasında tutulur, bırakınca yerine konur. Asansör yürürken de okunur.
func _parca_oku() -> void:
	if mesgul or _parca_elde:
		return
	_parca_elde = true
	_parca_birak = false
	d.kullanim.sigara.cek(false)
	d.kullanim.uzan("tut")
	(e["k_asn_gazete"] as Etkilesim).kosul = ""
	Ses.efekt("kagit", -9.0, 1.05)
	var yer := _parca.transform
	var m := _parca.material_override as StandardMaterial3D
	var kam := d.oyuncu.kamera
	var t := 0.0
	var sorul := false
	while true:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		var tut := not _parca_birak and kabinde(d.oyuncu.position)
		t = clampf(t + (dt / 0.8 if tut else -dt / 0.6), 0.0, 1.0)
		if t >= 1.0 and not sorul:
			sorul = true
			d.kullanim.hatirlat("Boşluk: bırak", 0.0)
		var s := Time.get_ticks_msec() * 0.001
		var uz := 0.3835 * 1.14 * 0.5 / tan(deg_to_rad(kam.fov * 0.5))
		var el := kam.global_transform * Transform3D(Basis.from_euler(Vector3(-0.05, 0.03 * sin(s * 0.7), 0.012 * sin(s * 0.9))), Vector3(0.0015 * sin(s * 1.1), 0.0018 * sin(s * 1.7), -uz))
		_parca.global_transform = (_kabin.global_transform * yer).interpolate_with(el, smoothstep(0.0, 1.0, t))
		m.emission_energy_multiplier = 0.16 * t
		if not tut and t <= 0.0:
			break
	_parca.transform = yer
	d.kullanim.hatirlat("", 0.0)
	Ses.efekt("kagit", -13.0, 0.9)
	(e["k_asn_gazete"] as Etkilesim).kosul = null
	_parca_elde = false

## Bir katın asansör kapısı: pervaz, katlanır kafes, kat göstergesi, çağırma düğmesi. kok o katın döşemesindedir.
func asansor_kapisi(kok: Node3D, no: String) -> void:
	var dm := d.madde("2b2d2f", 0.45, 0.75)
	var pr := d.madde("8a6a34", 0.32, 1.0)
	var on := "k_" if no == "3" else "k%s_" % no
	var kp := {"p": [], "acik": false}
	kafesler[no] = kp
	for x: float in [-1.0, 1.0]:
		d.blok(Vector3(0.11, 2.21, 0.07), Vector3(ASN + x * (ASN_K + 0.055), 1.105, Z0 + 0.055), dm, false, kok)
	d.blok(Vector3(ASN_K * 2.0 + 0.22, 0.11, 0.08), Vector3(ASN, 2.205, Z0 + 0.058), dm, false, kok)
	d.blok(Vector3(ASN_K * 2.0, 0.03, 0.12), Vector3(ASN, 0.012, Z0), pr, false, kok)
	# katlanır kafes: dikmeler ve makas çıtaları; açılırken sola toplanır
	var zk := Z0 + 0.015
	var kf: Node3D = _ayri(d.grup(Vector3(ASN - ASN_K + 0.03, 0, zk), Vector3.ZERO, kok))
	var l: Array = kp["p"]
	for i in 11:
		l.append([d.blok(Vector3(0.016, 2.10, 0.010), Vector3(0, 1.08, 0), dm, false, kf), "dikme", i, 0.0])
	for y0: float in [0.18, 0.86, 1.54]:
		for i in 5:
			for s: float in [-1.0, 1.0]:
				l.append([d.blok(Vector3(0.013, 0.555, 0.006), Vector3(0, y0 + 0.245, s * 0.008), dm, false, kf), "cita", i, s])
		for i in 11:
			l.append([d.koy(d._top(0.008), Vector3(0, y0 + (0.245 if i % 2 else 0.0), 0.012), pr, kf), "dikme", i, 0.0])
	l.append([d.blok(Vector3(0.022, 0.16, 0.034), Vector3(0, 1.06, 0.018), pr, false, kf), "dikme", 10, 0.0]) # tutamak
	_kafesi_ser(0.0, no)
	for y: float in [0.05, 2.12]:
		d.blok(Vector3(ASN_K * 2.0, 0.03, 0.03), Vector3(ASN, y, zk - 0.02), dm, false, kok)
	kp["c"] = _engel(Vector3(ASN_K * 2.0, 2.2, 0.08), Vector3(ASN, 1.1, zk), kok)
	# kat göstergesi
	var q := QuadMesh.new()
	q.size = Vector2(0.40, 0.22)
	_ayri(d.koy(q, Vector3(ASN, 2.40, Z0 + 0.036), _resim("res://gorsel/tabela_kat.png", 0.4), kok))
	var ib := d.grup(Vector3(ASN, 2.31, Z0 + 0.042), Vector3.ZERO, kok)
	_ayri(ib)
	d.blok(Vector3(0.007, 0.115, 0.003), Vector3(0, 0.055, 0), d.madde("7a1c16", 0.4), false, ib)
	d.koy(d._top(0.011), Vector3.ZERO, pr, ib).scale.z = 0.5
	ib.rotation_degrees.z = KAT_ACI["Z"]
	kp["ibre"] = ib
	# çağırma düğmesi
	var dg := Vector3(ASN + ASN_K + 0.25, 1.18, Z0 + 0.034)
	d.blok(Vector3(0.080, 0.140, 0.008), dg, d.madde("6b5430", 0.5, 0.3), false, kok)
	(_ayri(_asn_yuzey(Vector2(0.078, 0.1365), "asn_cagir", 0.5, Vector3.ZERO, dg + Vector3(0, 0, 0.0045), kok)) as MeshInstance3D).material_override.metallic = 0.3
	kp["dugme"] = d.koy(d.torna([[0.0, 0.0], [0.016, 0.0], [0.016, 0.006], [0.012, 0.010], [0.0, 0.011]], 24), dg + Vector3(0, -0.018, 0.003), d.madde("1a1a1a", 0.3), kok, Vector3(90, 0, 0))
	_ayri(kp["dugme"])
	kp["cagir"] = _ekle(on + "cagir", "Asansör", dg + Vector3(0, 0, 0.01), Vector3(0.16, 0.22, 0.06), "Çağır", _cagir.bind(no), kok)
	kp["e"] = _ekle(on + "kafes", "Kafes", Vector3(ASN, 1.1, zk), Vector3(ASN_K * 2.0 - 0.1, 2.1, 0.05), "Aç", _kafes.bind(no), kok)
	(kp["e"] as Etkilesim).kosul = ""

## Kabin neredeyse kafes orada açılır; öteki kattan yalnız çağrılır.
func _asn_yazi() -> void:
	for no: String in kafesler:
		(kafesler[no]["cagir"] as Etkilesim).kosul = "" if yolda or kat == no else null
		(kafesler[no]["e"] as Etkilesim).kosul = null if kat == no and not yolda else ""
	(e["k_asansor"] as Etkilesim).kosul = "" if yolda else null
	(e["k_asn_duyuru"] as Etkilesim).kosul = "" if yolda else null

func _ibreler(der: float) -> void:
	for no: String in kafesler:
		(kafesler[no]["ibre"] as Node3D).rotation_degrees.z = der

func _ibre_yeri() -> float:
	return (kafesler["3"]["ibre"] as Node3D).rotation_degrees.z

## t 0 kapalı, 1 açık. Çıtaların boyu değişmez, yalnız dikleşir: gerçek makas gibi.
func _kafesi_ser(t: float, no: String) -> void:
	var ara := lerpf(0.134, 0.021, t)
	for p: Array in kafesler[no]["p"]:
		var n: Node3D = p[0]
		if p[1] == "dikme":
			n.position.x = p[2] * ara
		else:
			n.position.x = (p[2] * 2.0 + 1.0) * ara
			n.rotation.z = p[3] * asin(ara * 2.0 / 0.555)

func _kafes(no := kat) -> void:
	if mesgul or yolda or kat != no:
		return
	mesgul = true
	var kp: Dictionary = kafesler[no]
	var n: Etkilesim = kp["e"]
	var ac: bool = not kp["acik"]
	kp["acik"] = ac
	Ses.efekt_3b("kepenk", n, -9.0).pitch_scale = 1.35
	if not ac:
		kp["c"].disabled = false
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_method(_kafesi_ser.bind(no), 0.0 if ac else 1.0, 1.0 if ac else 0.0, 1.0)
	await t.finished
	kp["c"].disabled = ac
	Ses.efekt_3b("anahtar", n, -8.0).pitch_scale = 0.7
	n.eylem = "Kapat" if ac else "Aç"
	# açıkken etkileşim, toplanmış kafesin üstünde kalır
	n.position.x = ASN - (ASN_K - 0.13 if ac else 0.0)
	(n.get_child(0) as CollisionShape3D).shape.size.x = 0.22 if ac else ASN_K * 2.0 - 0.1
	mesgul = false

## Kabin kata varınca kafes kendiliğinden açılır.
func _kafes_ac() -> void:
	while mesgul: # oyuncu o sırada başka bir işteyse biter bitmez
		await get_tree().process_frame
	if not _kafes_acik:
		await _kafes()

## Panoya eğilir; düğme fareyle ya da kendi tuşuyla seçilir.
func _dugmelere_bak() -> void:
	if mesgul or dugmede:
		return
	dugmede = true
	_ustunde = -1
	var o := d.oyuncu
	d.kullanim.sigara.cek(false)
	o.kilitli = true
	o.velocity = Vector3.ZERO
	var pn := ASN_PANO + Vector3(0, _kabin.position.y, 0)
	o.egil(pn + Vector3(-0.52, 0.01, 0))
	o.bak(pn)
	d.kullanim._fov(52.0, 0.6)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Arayuz.oynanis_goster(false)
	d.kullanim.hatirlat(DUGME_YAZI, 0.0)

func _dugmelerden_cekil() -> void:
	if not dugmede:
		return
	dugmede = false
	_ustune_gel(-1)
	var o := d.oyuncu
	o.bak(null)
	o.egil(null)
	d.kullanim._fov(Kullanim.FOV)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Arayuz.oynanis_goster(true)
	d.kullanim.hatirlat("", 0.0)
	o.kilitli = false

func _dugme_mz(i: int, isik := 0.0) -> Material:
	var m := _resim("res://gorsel/asn_d%d.png" % i, 0.42)
	if isik > 0.0: # arkasındaki küçük ampul bakaliti içten aydınlatır
		m.emission_enabled = true
		m.emission = Color("ffa040") if i < 4 else Color("ff5a38")
		m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.emission_texture = m.albedo_texture
		m.emission_energy_multiplier = isik
	return m

func _ustune_gel(i: int) -> void:
	if i == _ustunde:
		return
	if _ustunde >= 0:
		_asn_dugme[_ustunde].material_override = _dugme_mz(_ustunde)
	_ustunde = i
	if i >= 0:
		_asn_dugme[i].material_override = _dugme_mz(i, 1.1)
	if dugmede:
		d.kullanim.hatirlat(KAT_ADI[DUGMELER[i]] if i >= 0 else DUGME_YAZI, 0.0)

## Farenin altındaki düğme; yoksa -1.
func _fare_dugme(p: Vector2) -> int:
	var k := d.oyuncu.kamera
	for i in _asn_dugme.size():
		var m := _asn_dugme[i].global_position
		if k.unproject_position(m).distance_to(p) < k.unproject_position(m).distance_to(k.unproject_position(m + Vector3(0, 0.025, 0))):
			return i
	return -1

func _dugme_girdi(o: InputEvent) -> void:
	if o is InputEventMouseMotion:
		_ustune_gel(_fare_dugme(o.position))
		return
	if not o.is_pressed() or o.is_echo():
		return
	get_viewport().set_input_as_handled()
	if o is InputEventMouseButton:
		if o.button_index == MOUSE_BUTTON_LEFT and _fare_dugme(o.position) >= 0:
			_kat_sec(DUGMELER[_fare_dugme(o.position)])
		elif o.button_index == MOUSE_BUTTON_RIGHT:
			_dugmelerden_cekil()
	elif o is InputEventKey:
		var h := char(o.unicode).to_upper() if o.unicode else ""
		if o.keycode in [KEY_1, KEY_KP_1]: _kat_sec("1")
		elif o.keycode in [KEY_3, KEY_KP_3]: _kat_sec("3")
		elif o.keycode in [KEY_2, KEY_KP_2]: _kat_sec("2")
		elif o.keycode in [KEY_Z, KEY_0, KEY_KP_0]: _kat_sec("Z")
		elif o.keycode == KEY_I or h in ["İ", "I"]: _kat_sec("imdat")
		elif o.is_action("ilerlet") or o.is_action("duraklat") or o.is_action("kullan") or o.is_action("geri"):
			_dugmelerden_cekil()

## Seçilen düğmeye basar. Kurulu kata iner ya da çıkar; kurulmamış katta motor yüklenir, ibre oynar, kabin yerinde kalır.
func _kat_sec(sec: String) -> void:
	if mesgul or yolda:
		return
	mesgul = true
	var i := DUGMELER.find(sec)
	_ustune_gel(-1)
	var n: Etkilesim = e["k_asansor"]
	var g := _asn_dugme[i]
	g.material_override = _dugme_mz(i, 3.2)
	Ses.efekt("tik", -6.0, 0.8)
	var b := create_tween()
	b.tween_property(g, "position:z", 0.0115, 0.06)
	b.tween_property(g, "position:z", 0.0155, 0.14)
	await get_tree().create_timer(0.45, false).timeout
	_dugmelerden_cekil()
	var soz := "k_asansor"
	if sec == "imdat":
		for x in 3:
			Ses.efekt_3b("zil", _kabin, -7.0)
			await get_tree().create_timer(0.55, false).timeout
		soz = "k_asn_imdat"
	elif sec == kat:
		soz = "k_asn_uc" if kat == "3" else "" # söz üçüncü katı anlatır
	elif _kafes_acik:
		soz = "k_asn_kafes"
	elif sec in KURULU:
		soz = ""
		mesgul = false # yolda serbestçe bakar, kabinin içinde dolaşır
		await _git(sec)
		await _kafes_ac()
	else:
		await _niyetlen(KAT_ACI[sec])
	g.material_override = _dugme_mz(i)
	mesgul = false
	if soz != "":
		Arayuz.diyalog(soz, n)

func kabinde(p: Vector3) -> bool:
	var f := p - _kabin.position
	return _kabin.visible and absf(f.x) < ASN_G + 0.05 and absf(f.z) < ASN_D * 0.5 + 0.02 and f.y > -0.2 and f.y < 2.2

## Kabin yürür; içindeki oyuncu onunla birlikte iner, çıkar.
func _git(hedef: String, sure := 0.0) -> void:
	yolda = true
	_asn_yazi()
	var v1: float = DERIN[hedef]
	if sure <= 0.0:
		sure = 1.4 + absf(v1 - _derin) / 0.95
	var s := Ses.efekt_3b("buz_dongu", _kabin, 2.0, true, 12.0)
	s.pitch_scale = 0.62
	Ses.efekt_3b("kepenk", _kabin, -12.0)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	if kabinde(d.oyuncu.position):
		t.tween_method(_kabin_v, _derin, v1, sure)
	else: # dışarıdan bakan görür: boş kabin kuyuda kesintisiz yürür, ikinci kata uğramaz
		t.tween_method(_kabin_koy, _kabin.position.y, KAT_Y[hedef], sure)
	t.tween_method(_ibreler, _ibre_yeri(), KAT_ACI[hedef], sure)
	await t.finished
	_derin = v1
	s.queue_free()
	Ses.efekt_3b("gicirti", _kabin, -4.0)
	Ses.efekt_3b("can", _kabin, -12.0)
	kat = hedef
	yolda = false
	evre = 1 if hedef == "2" and kabinde(d.oyuncu.position) else -1
	_kapak1.visible = false
	_kapak3.visible = false
	_asn_yazi()

## Yolcunun gördüğü derinliği kuyudaki gerçek yere çevirir.
func _kabin_v(v: float) -> void:
	_derin = v
	var ev := 0 if v > GEC1 else (1 if v > GEC2 else 2)
	if kabinde(d.oyuncu.position):
		evre = ev
		_kapak1.visible = ev == 0
		_kapak3.visible = ev == 2
	_kabin_koy([v, v - 42.0, v + 7.0][ev])

func _kabin_koy(y: float) -> void:
	var ic := kabinde(d.oyuncu.position)
	var f := y - _kabin.position.y
	_kabin.position.y = y
	if ic:
		d.oyuncu.position.y += f

func _niyetlen(aci: float) -> void:
	var s := Ses.efekt_3b("buz_dongu", _kabin, 2.0, true, 12.0)
	s.pitch_scale = 0.5
	var bas: float = KAT_ACI[kat]
	var git := lerpf(bas, aci, 0.30)
	var y: float = KAT_Y[kat]
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_method(_kabin_koy, y, y - 0.022, 0.5)
	t.parallel().tween_property(_asn_isik, "light_energy", 0.45, 0.4)
	t.parallel().tween_method(_ibreler, bas, git, 1.6)
	t.tween_method(_ibreler, git, git - 5.0, 0.4)
	t.tween_method(_ibreler, git - 5.0, bas, 0.7)
	t.parallel().tween_method(_kabin_koy, y - 0.022, y, 0.5)
	t.parallel().tween_property(_asn_isik, "light_energy", 1.0, 0.5)
	await t.finished
	s.queue_free()
	Ses.efekt_3b("can", _kabin, -12.0)

func _yanik() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("d9902e")
	m.emission_enabled = true
	m.emission = Color("ff9a2a")
	m.emission_energy_multiplier = 2.5
	return m

func _asn_yuzey(boy: Vector2, dosya: String, puruz: float, don := Vector3.ZERO, yer := Vector3.ZERO, eb: Node3D = null, kabartma := "", ters := false) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = boy
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://gorsel/%s.png" % dosya)
	m.roughness = puruz
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if kabartma != "":
		m.normal_enabled = true
		m.normal_texture = load("res://gorsel/%s.png" % kabartma)
	if ters: # yan duvarlar birbirinin aynısı durmasın
		m.uv1_scale.x = -1.0
	return d.koy(q, yer, m, eb, don)

func _kabini_kur(_ah: Material, dm: Material) -> void:
	_kabin = _ayri(d.grup(Vector3(ASN, KAT_Y["Z"], 3.08 - ASN_D * 0.5), Vector3.ZERO, self))
	_engel(Vector3(ASN_G * 2.0 + 0.2, 0.1, ASN_D + 0.04), Vector3(0, -0.05, 0.02), _kabin) # kabinin tabanı ve duvarları
	_engel(Vector3(ASN_G * 2.0 + 0.2, 2.2, 0.1), Vector3(0, 1.1, -ASN_D * 0.5 - 0.05), _kabin)
	for x: float in [-1.0, 1.0]:
		_engel(Vector3(0.1, 2.2, ASN_D), Vector3(x * (ASN_G + 0.05), 1.1, 0), _kabin)
		_engel(Vector3(ASN_G - ASN_K, 2.2, 0.06), Vector3(x * (ASN_G + ASN_K) * 0.5, 1.1, ASN_D * 0.5 - 0.03), _kabin)
	var g := d.grup(Vector3.ZERO, Vector3.ZERO, _kabin)
	var ks := d.madde("2a1e17", 0.8)
	var pr := d.madde("6b5430", 0.46, 0.6)
	var on := ASN_D * 0.5
	# taban, tavan, duvarlar
	d.blok(Vector3(ASN_G * 2.0 + 0.06, 0.06, ASN_D), Vector3(0, -0.031, 0), ks, false, g)
	_asn_yuzey(Vector2(ASN_G * 2.0, ASN_D), "asn_zemin", 0.55, Vector3(-90, 0, 0), Vector3(0, 0.001, 0), g)
	d.blok(Vector3(ASN_G * 2.0 + 0.06, 0.06, ASN_D), Vector3(0, 2.23, 0), d.madde("5b5446", 0.85), false, g)
	d.blok(Vector3(ASN_G * 2.0 + 0.06, 2.2, 0.03), Vector3(0, 1.1, -on - 0.016), ks, false, g)
	_asn_yuzey(Vector2(ASN_G * 2.0, 2.2), "asn_duvar", 0.62, Vector3.ZERO, Vector3(0, 1.1, -on), g, "asn_duvar_n")
	for s: float in [-1.0, 1.0]:
		d.blok(Vector3(0.03, 2.2, ASN_D), Vector3(s * (ASN_G + 0.016), 1.1, 0), ks, false, g)
		_asn_yuzey(Vector2(ASN_D, 2.2), "asn_duvar", 0.62, Vector3(0, -90 * s, 0), Vector3(s * ASN_G, 1.1, 0), g, "asn_duvar_n", s > 0.0)
		# kapının iki yanındaki dar duvar
		var dar := ASN_G - ASN_K
		d.blok(Vector3(dar + 0.03, 2.2, 0.03), Vector3(s * (ASN_K + dar * 0.5 + 0.015), 1.1, on - 0.015), ks, false, g)
		var dy := _asn_yuzey(Vector2(dar, 2.2), "asn_duvar", 0.62, Vector3(0, 180, 0), Vector3(s * (ASN_K + dar * 0.5), 1.1, on - 0.032), g, "asn_duvar_n")
		(dy.material_override as StandardMaterial3D).uv1_scale.x = dar / (ASN_G * 2.0)
		(dy.material_override as StandardMaterial3D).uv1_offset.x = 0.06
		d.blok(Vector3(0.012, 0.15, ASN_D - 0.04), Vector3(s * (ASN_G - 0.007), 0.075, 0), pr, false, g) # tekmelik
		d.boru(0.016, ASN_D - 0.70, Vector3(s * (ASN_G - 0.060), 0.94, -0.22), pr, g, Vector3(90, 0, 0)) # tutunma demiri
		for z: float in [-0.70, -0.22, 0.26]:
			d.boru(0.009, 0.06, Vector3(s * (ASN_G - 0.030), 0.94, z), pr, g, Vector3(0, 0, 90))
		d.blok(Vector3(0.035, 0.035, ASN_D), Vector3(s * (ASN_G - 0.017), 2.183, 0), ks, false, g) # tavan çıtası
	d.blok(Vector3(ASN_G * 2.0, 0.035, 0.035), Vector3(0, 2.183, -on + 0.017), ks, false, g)
	d.blok(Vector3(ASN_G * 2.0, 0.15, 0.012), Vector3(0, 0.075, -on + 0.007), pr, false, g)
	d.boru(0.016, ASN_G * 2.0 - 0.20, Vector3(0, 0.94, -on + 0.060), pr, g, Vector3(0, 0, 90))
	for x: float in [-0.70, 0.0, 0.70]:
		d.boru(0.009, 0.06, Vector3(x, 0.94, -on + 0.030), pr, g, Vector3(90, 0, 0))
	for x: float in [-0.10, 0.0, 0.10]: # halatlar
		d.boru(0.007, 5.0, Vector3(x, 4.76, 0), dm, g)
	# sırı dökülmüş ayna
	var ay := _asn_yuzey(Vector2(0.66, 0.92), "asn_ayna", 0.24, Vector3.ZERO, Vector3(0, 1.52, -on + 0.010), g)
	(ay.material_override as StandardMaterial3D).metallic = 0.55
	for s: float in [-1.0, 1.0]:
		d.blok(Vector3(0.028, 0.97, 0.018), Vector3(s * 0.342, 1.52, -on + 0.009), pr, false, g)
		d.blok(Vector3(0.712, 0.028, 0.018), Vector3(0, 1.52 + s * 0.471, -on + 0.009), pr, false, g)
	# düğme panosu: 3, 2, 1, zemin, imdat
	var pn := d.grup(Vector3(ASN_G - 0.001, ASN_PANO.y, ASN_PANO.z - _kabin.position.z), Vector3(0, -90, 0), g)
	d.blok(Vector3(0.192, 0.412, 0.010), Vector3.ZERO, pr, false, pn)
	(_asn_yuzey(Vector2(0.186, 0.403), "asn_pano", 0.5, Vector3.ZERO, Vector3(0, 0, 0.0056), pn).material_override as StandardMaterial3D).metallic = 0.3
	for i in 5:
		var y := 0.2015 - (176.0 + i * 170.0) / 1040.0 * 0.403
		d.koy(d.torna([[0.0275, 0.0], [0.0275, 0.004], [0.0235, 0.0065], [0.0225, 0.002]], 32), Vector3(0, y, 0.0055), dm, pn, Vector3(90, 0, 0))
		var dq := QuadMesh.new()
		dq.size = Vector2(0.043, 0.043)
		d.koy(d.torna([[0.0216, 0.0], [0.0216, 0.0098]], 32), Vector3(0, y, 0.0055), d.madde("7a6540" if i < 4 else "4a130e", 0.5), pn, Vector3(90, 0, 0))
		_asn_dugme.append(d.koy(dq, Vector3(0, y, 0.0155), _dugme_mz(i), pn))
	# taşıma sınırı
	(_asn_yuzey(Vector2(0.30, 0.187), "asn_sinir", 0.5, Vector3(0, 90, 0), Vector3(-ASN_G + 0.004, 1.56, 0.30), g).material_override as StandardMaterial3D).metallic = 0.3
	# tavanda buzlu cam küre ve havalandırma yarıkları
	_asn_cam = StandardMaterial3D.new()
	_asn_cam.albedo_color = Color("cdb88c")
	_asn_cam.emission_enabled = true
	_asn_cam.emission = Color("ffbf7c")
	_asn_cam.emission_energy_multiplier = 1.3
	d.koy(d.torna([[0.0, -0.085], [0.070, -0.070], [0.112, -0.034], [0.120, 0.0]], 32), Vector3(0, 2.195, 0), _asn_cam, g).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	d.koy(d.torna([[0.134, -0.012], [0.134, 0.004], [0.0, 0.004]], 32), Vector3(0, 2.196, 0), pr, g).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 6:
		d.blok(Vector3(0.30, 0.006, 0.012), Vector3(0, 2.198, -0.60 + i * 0.026), d.madde("0b0a09", 1.0), false, g)
	_asn_isik = d.isik(Vector3(0, 1.95, 0.05), "ffc488", 1.0, 3.4, false, g)
	_asn_isik.light_specular = 0.3
	_kabin.visible = false

func _cagir(no := "3") -> void:
	if yolda or kat == no:
		return
	var ilk := not _kabin.visible
	var kp: Dictionary = kafesler[no]
	Ses.efekt("tik", -6.0, 0.8)
	(kp["dugme"] as MeshInstance3D).material_override = _yanik()
	if ilk:
		d.kullanim.soyle("k_cagir", null, 1.4)
	yolda = true
	_asn_yazi()
	if kafesler.has(kat) and kafesler[kat]["acik"]: # öteki katta açık bırakılmış: kendi ağırlığıyla kapanır
		var es := kat
		var kq: Dictionary = kafesler[es]
		yolda = false
		await _kafes(es)
		yolda = true
		(kq["e"] as Etkilesim).kosul = ""
	await get_tree().create_timer(0.8, false).timeout
	_kabin.visible = true
	await _git(no, 7.0)
	await _kafes_ac()
	(kp["dugme"] as MeshInstance3D).material_override = d.madde("1a1a1a", 0.3)

# ------------------------------------------------------------------ tavandaki delik, kar, kardan kiracı
func _kar_yuksek(x: float, z: float) -> float:
	var g := a._gur(5, 1.3)
	var b := Vector2((x - DELIK.x) / 0.80, (z - DELIK.z) / 0.62).length_squared()
	var h := 0.30 * exp(-b) + 0.20 * smoothstep(4.5, X1, x) + 0.10 * smoothstep(3.6, 4.6, x)
	h += 0.07 * smoothstep(0.35, 0.0, minf(z - Z0, Z1 - z)) * smoothstep(3.2, 4.4, x)
	h += (g.get_noise_2d(x * 1.1, z * 1.1) * 0.09 + g.get_noise_2d(x * 4.0, z * 4.0) * 0.022) * smoothstep(3.0, 4.4, x)
	return h - 0.075 * (1.0 - smoothstep(2.9, 4.1, x + g.get_noise_2d(z * 1.7, 9.0) * 0.8))

func _delik() -> void:
	var kr := d.madde("b9c0cc", 0.72, 0.0, 0.0, 1.5)
	kr.metallic_specular = 0.35
	var tgl := d.dokulu("red_brick", "2k", 1.4, "4d504f")
	var th := d.dokulu("old_wooden_floor_01", "2k", 2.0, "7d7166", 0.9)
	var sv := d.dokulu("worn_plaster_wall", "2k", 1.8, "8a8881")
	# yukarı kuyu: kırık döşeme, kirişler, üstü gökyüzü
	for s: float in [-1.0, 1.0]:
		d.blok(Vector3(0.12, 0.9, 1.5), Vector3(DELIK.x + s * 0.80, Y + 0.62, DELIK.z), tgl, false, self)
		d.blok(Vector3(1.7, 0.9, 0.12), Vector3(DELIK.x, Y + 0.62, DELIK.z + s * 0.70), tgl, false, self)
	var gk := StandardMaterial3D.new()
	gk.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gk.albedo_color = Color(0.26, 0.33, 0.48)
	_ayri(d.blok(Vector3(1.8, 0.02, 1.6), Vector3(DELIK.x, Y + 1.10, DELIK.z), gk, false, self)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x: float in [-0.30, 0.34]:
		d.blok(Vector3(0.09, 0.14, 1.5), Vector3(DELIK.x + x, Y + 0.12, DELIK.z), d.madde("2c2019", 0.8), false, self, Vector3(0, x * 6.0, 0))
	for i in 34: # deliğin ağzına sarkan çıtalar ve sıva
		var t := TAU * i / 34.0
		var k := Vector3(clampf(cos(t) * 0.86, -0.62, 0.62), 0, clampf(sin(t) * 0.74, -0.52, 0.52))
		var ic := -Vector3(k.x, 0, k.z).normalized()
		var boy := _r.randf_range(0.10, 0.34)
		d.blok(Vector3(boy, 0.012, _r.randf_range(0.028, 0.05)), Vector3(DELIK.x, Y + _r.randf_range(0.01, 0.12), DELIK.z) + k + ic * boy * 0.28, th, false, self, Vector3(_r.randf_range(-12, 12), rad_to_deg(atan2(-ic.z, ic.x)) + _r.randf_range(-28, 28), -_r.randf_range(2, 34)))
		if i % 2 == 0:
			var b := _r.randf_range(0.07, 0.17)
			d.blok(Vector3(b, 0.022, b * 0.8), Vector3(DELIK.x, Y + 0.004, DELIK.z) + k + ic * b * 0.25, sv, false, self, Vector3(_r.randf_range(-8, 8), _r.randf() * 90, _r.randf_range(-10, 10)))
	# yerdeki kar
	d.koy(a._yuzey(90, 60, func(u: float, v: float) -> Vector3:
		var x := lerpf(2.75, X1 - 0.005, u)
		var z := lerpf(Z0 + 0.035, Z1 - 0.005, v)
		return Vector3(x, _kar_yuksek(x, z), z)), Vector3.ZERO, a._iki_yuz(kr), self)
	for i in 11: # düşmüş sıva ve tahta parçaları
		var p := Vector3(DELIK.x + _r.randfn(0.0, 0.55), 0, clampf(DELIK.z + _r.randfn(0.0, 0.4), Z0 + 0.15, Z1 - 0.15))
		if p.x > 3.3 and p.x < X1 - 0.2:
			d.blok(Vector3(_r.randf_range(0.03, 0.10), 0.014, _r.randf_range(0.02, 0.05)), p + Vector3(0, maxf(_kar_yuksek(p.x, p.z), 0.0) + 0.006, 0), sv if i % 3 else th, false, self, Vector3(_r.randf_range(-24, 24), _r.randf() * 180, _r.randf_range(-24, 24)))
	# buz sarkıtları
	var bz := StandardMaterial3D.new()
	bz.albedo_color = Color(0.62, 0.72, 0.82, 0.55)
	bz.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bz.roughness = 0.06
	bz.metallic_specular = 0.9
	for i in 46:
		var h := _r.randf_range(0.05, 0.30) * _r.randf_range(0.5, 1.0)
		var yer := Vector3(_r.randf_range(2.9, X1 - 0.1), Y - 0.075, Z0 + 0.09 if i % 2 else Z1 - 0.06)
		if i % 5 == 0:
			var t := _r.randf() * TAU
			yer = Vector3(DELIK.x + clampf(cos(t) * 0.8, -0.58, 0.58), Y + 0.01, DELIK.z + clampf(sin(t) * 0.7, -0.48, 0.48))
		d.koy(d.torna([[0.0, -h], [0.004, -h * 0.82], [0.009, -h * 0.4], [0.016, 0.0]], 8), yer, bz, self)
	_kardan(kr)
	_engel(Vector3(1.9, 1.2, Z1 - Z0), Vector3(5.12, 0.6, (Z0 + Z1) * 0.5))
	d.kis(Vector3(DELIK.x, Y * 0.5 + 0.35, DELIK.z), Vector3(0.44, Y * 0.5 + 0.25, 0.36), 90, 150, self)
	for n in get_children():
		if n is GPUParticles3D and n.has_meta("yagis"): # yakından bakılıyor: taneler küçük
			var q := (n.draw_pass_1 as QuadMesh)
			q.size *= 0.36 if n.get_meta("yagis") == "kar" else 0.6

func _yumru(r: float, yer: Vector3, mz: Material, toh: int, bas := 0.92) -> void:
	var g := a._gur(toh, 2.2)
	d.koy(a._yuzey(56, 34, func(u: float, v: float) -> Vector3:
		var t := u * TAU
		var f := v * PI
		var n := Vector3(sin(f) * cos(t), cos(f), sin(f) * sin(t))
		return n * r * (1.0 + 0.09 * g.get_noise_3dv(n * 0.5) + 0.012 * g.get_noise_3dv(n * 3.0)) * Vector3(1, bas, 1)), yer, mz, self)

func _kardan(kr: Material) -> void:
	var k := Vector3(5.02, _kar_yuksek(5.02, 4.55) - 0.04, 4.55)
	var kr2 := a._iki_yuz(kr)
	_yumru(0.33, k + Vector3(0, 0.27, 0), kr2, 3)
	_yumru(0.245, k + Vector3(-0.02, 0.74, 0.01), kr2, 4)
	_yumru(0.165, k + Vector3(-0.03, 1.08, 0.0), kr2, 6, 1.0)
	var g := d.grup(k, Vector3(0, -72, 0), self) # yüzü koridora, kapılara dönük
	var kom := d.madde("0c0c0d", 0.7)
	for x: float in [-0.055, 0.058]:
		_yumru_kucuk(g, 0.017, Vector3(x, 1.125, 0.188), kom)
	for i in 5: # ağız: kömür, düz bir çizgi
		_yumru_kucuk(g, 0.009, Vector3(-0.05 + i * 0.025, 1.025 + 0.004 * (i % 2), 0.183), kom)
	for y: float in [0.62, 0.72, 0.83]:
		_yumru_kucuk(g, 0.016, Vector3(0.0, y, 0.268 - absf(y - 0.74) * 0.22), kom)
	d.koy(d.torna([[0.0, 0.17], [0.006, 0.15], [0.012, 0.07], [0.019, 0.0]], 12), Vector3(0, 1.078, 0.182), d.madde("9a4f1e", 0.7), g, Vector3(84, 6, 0))
	# atkı
	var at := d.dokulu("knitted_fleece", "1k", 0.35, "8a3a30") if ResourceLoader.exists("res://varliklar/polyhaven/knitted_fleece/textures/knitted_fleece_diff_1k.jpg") else d.madde("6e2a22", 0.95, 0.0, 0.0, 16.0)
	d.koy(a._yuzey(48, 10, func(u: float, v: float) -> Vector3:
		var t := u * TAU
		var f := v * TAU
		var r := 0.150 + 0.030 * cos(f)
		return Vector3(cos(t) * r, 0.935 + 0.036 * sin(f) + 0.014 * sin(t * 2.0 + 0.7), sin(t) * r)), Vector3.ZERO, a._iki_yuz(at), g)
	d.koy(a._yuzey(6, 16, func(u: float, v: float) -> Vector3: return Vector3(0.055 + u * 0.085 + 0.012 * sin(v * 5.0), 0.93 - v * 0.36, 0.175 + 0.075 * sin(minf(v * 1.6, 1.0) * PI * 0.5) + 0.008 * sin(u * 9.0 + v * 4.0))), Vector3.ZERO, a._iki_yuz(at), g)
	var sp := d.grup(Vector3(0.0, 1.205, -0.01), Vector3(-5, 8, 4), g)
	sp.scale = Vector3.ONE * 1.22
	a._fotr(sp)
	var dl := d.madde("2f2119", 0.9)
	for s: float in [-1.0, 1.0]:
		var o := Vector3(s * 0.21, 0.80, 0.02)
		var u := Vector3(s * 0.50, 0.58 if s > 0 else 0.92, 0.10)
		d.kivrim([o, o.lerp(u, 0.5) + Vector3(0, 0.03, 0), u], 0.009, dl, g)
		for q: Vector3 in [Vector3(s * 0.07, 0.05, 0.03), Vector3(s * 0.08, -0.03, 0.04), Vector3(s * 0.05, 0.02, -0.05)]:
			d.kivrim([u, u + q], 0.005, dl, g)
	# evrak çantası: işe gidecekmiş gibi yanında
	var cn := d.varlik("vintage_suitcase", Vector3(4.62, _kar_yuksek(4.62, 4.98) - 0.05, 4.98), -58.0, ["vintage_suitcase_01"], Vector3.ZERO, self)
	_ayri(cn)
	cn.translate_object_local(Vector3(-0.46, 0, 0))
	cn.rotation_degrees.z = 3.0
	_ekle("k_kardan", "Kardan kiracı", k + Vector3(0, 0.66, 0), Vector3(0.75, 1.35, 0.75), "Bak", _sondur_ya_da.bind("k_kardan"))

func _yumru_kucuk(g: Node3D, r: float, yer: Vector3, mz: Material) -> void:
	d.koy(d._top(r), yer, mz, g).scale = Vector3(1.0, 0.85, 0.7)

# ------------------------------------------------------------------ broşür panosu
func _pano_kur() -> void:
	var g := d.grup(PANO, Vector3.ZERO, self)
	var en := 2.06
	var boy := 0.84
	var mn := d._mantar()
	d.blok(Vector3(en, boy, 0.018), Vector3(0, 0, 0.008), mn, false, g)
	var ah := d.dokulu("wooden_panels", "2k", 2.1, "5d4432", 0.8)
	for s: float in [-1.0, 1.0]:
		d.blok(Vector3(en + 0.10, 0.052, 0.036), Vector3(0, s * (boy * 0.5 + 0.022), 0.018), ah, false, g)
		d.blok(Vector3(0.052, boy, 0.036), Vector3(s * (en * 0.5 + 0.022), 0, 0.018), ah, false, g)
	kagitlar = JSON.parse_string(FileAccess.get_file_as_string("res://veri/koridor_pano.json"))
	var ign := ["8e2a1c", "b5a24a", "2e4a5a", "8a8d90", "3a3f38"]
	for i in kagitlar.size():
		var k: Dictionary = kagitlar[i]
		var kg := d.grup(Vector3(k["x"], k["y"] - 0.015, 0.0185 + 0.0006 * i), Vector3(0, 0, k["aci"]), g)
		var w: float = k["en"]
		var h: float = k["boy"]
		var kv := _r.randf_range(0.004, 0.011)
		var kv2 := _r.randf_range(0.003, 0.010) * (1.0 if i % 3 else -0.6)
		var n := d.koy(a._yuzey(14, 14, func(u: float, v: float) -> Vector3: # alt köşeleri hafif kalkık
			var q := pow(maxf(v - 0.35, 0.0) / 0.65, 2.2)
			return Vector3((u - 0.5) * w, (0.5 - v) * h, 0.001 + q * maxf(kv + kv2 * (u - 0.5) * 2.0, 0.001))), Vector3.ZERO, _resim("res://gorsel/kp_%s.png" % k["ad"], 0.92), kg)
		(n.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
		_ayri(n)
		var c := [Vector2(0, 0.5)] if w < 0.16 else [Vector2(-0.42, 0.5), Vector2(0.42, 0.5)]
		for q: Vector2 in c:
			d.koy(d.torna([[0.0, 0.0], [0.0022, 0.0], [0.0022, 0.004], [0.0052, 0.006], [0.0058, 0.009], [0.0040, 0.0115], [0.0, 0.0125]], 14), Vector3(q.x * w, q.y * h - 0.010, 0.001), d.madde(ign[(i + int(q.x > 0.0)) % 5], 0.3), kg, Vector3(90, 0, 0))
		_ekle("k_kagit%d" % i, k["tur"], PANO + Vector3(k["x"], k["y"] - 0.015, 0.03 + 0.001 * i), Vector3(w, h, 0.02), "Oku", oku.bind(i))
	# yırtılmış eski ilanların köşeleri, boşta kalan iğneler
	for q: Array in [[-0.42, -0.36, "b9ad90"], [0.52, 0.34, "a7a48f"], [0.93, -0.33, "b7a98c"], [-0.07, -0.30, "9aa39a"]]:
		d.blok(Vector3(0.028, 0.020, 0.0006), Vector3(q[0], q[1], 0.0185), d.madde(q[2], 0.95), false, g, Vector3(0, 0, _r.randf_range(-20, 20)))
		d.koy(d.torna([[0.0, 0.0], [0.0022, 0.0], [0.0022, 0.004], [0.0052, 0.006], [0.0058, 0.009], [0.0, 0.0125]], 14), Vector3(q[0], q[1], 0.018), d.madde(ign[absi(int(q[0] * 10.0)) % 5], 0.3), g, Vector3(90, 0, 0))
	# panonun üstündeki resim lambası
	var pr := d.madde("7a6034", 0.35, 1.0)
	d.boru(0.022, 0.50, Vector3(0, boy * 0.5 + 0.16, 0.17), pr, g, Vector3(0, 0, 90))
	for x: float in [-0.12, 0.12]:
		d.kivrim([Vector3(x, boy * 0.5 + 0.05, 0.02), Vector3(x, boy * 0.5 + 0.15, 0.05), Vector3(x, boy * 0.5 + 0.17, 0.16)], 0.005, pr, g)
	_ayri(d.boru(0.012, 0.44, Vector3(0, boy * 0.5 + 0.146, 0.175), d.madde("ffdcae", 0.4, 0.0, 5.0), g, Vector3(0, 0, 90))).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Kâğıda yaklaşır. Kâğıtlar arasında yön tuşlarıyla gezilir.
func oku(i: int) -> void:
	if mesgul:
		return
	var o := d.oyuncu
	if okunan < 0:
		o.kilitli = true
		o.velocity = Vector3.ZERO
		_goz = o.kamera.global_position.lerp(_kagit_goz(i), 0.35)
		o.egil(_goz)
		d.kullanim._fov(FOV_KAGIT, 0.8)
		d.kullanim._alis(0.55) # göz lambanın altına alışır
		d.kullanim.hatirlat("A / D: öbür kâğıt    Boşluk: çekil", 0.0)
	okunan = wrapi(i, 0, kagitlar.size())
	_son = okunan
	Ses.efekt("kagit", -16.0, randf_range(0.95, 1.15))
	o.bak(_kagit_yer(okunan))

func birak() -> void:
	if okunan < 0:
		return
	okunan = -1
	var o := d.oyuncu
	o.bak(null)
	o.egil(null)
	d.kullanim._fov(Kullanim.FOV)
	d.kullanim._alis(1.0)
	d.kullanim.hatirlat("", 0.0)
	await get_tree().create_timer(0.7, false).timeout
	o.kilitli = false

func _kagit_yer(i: int) -> Vector3:
	var k: Dictionary = kagitlar[i]
	return PANO + Vector3(k["x"], k["y"] - 0.015, 0.02)

func _kagit_goz(i: int) -> Vector3:
	var k: Dictionary = kagitlar[i]
	var h := maxf(k["boy"], float(k["en"]) / 1.6) * 1.14
	return _kagit_yer(i) + Vector3(0, 0, h * 0.5 / tan(deg_to_rad(FOV_KAGIT * 0.5)))

func _input(o: InputEvent) -> void:
	if dugmede and not get_tree().paused:
		_dugme_girdi(o)
		return
	if (_duyuruda or _parca_elde) and not Arayuz.mesgul() and not get_tree().paused and o.is_pressed() and not o.is_echo():
		if o.is_action("ui_accept") or o.is_action("ui_cancel") or (o is InputEventKey and o.keycode == KEY_SPACE) or (_duyuruda and (o is InputEventKey or o is InputEventMouseButton)):
			get_viewport().set_input_as_handled()
			if _duyuruda:
				_duyuru_birak()
			else:
				_parca_birak = true
			return
	if okunan < 0 or Arayuz.mesgul() or get_tree().paused:
		return
	var tus: bool = (o is InputEventKey or o is InputEventMouseButton or o is InputEventAction) and o.is_pressed() and not o.is_echo()
	if not tus:
		return
	get_viewport().set_input_as_handled()
	if o.is_action("sag"):
		oku(okunan + 1)
	elif o.is_action("sol"):
		oku(okunan - 1)
	elif not o is InputEventMouseButton or o.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		birak()

# ------------------------------------------------------------------ Rauf Bey'in nöbet yeri
func _semsiye(yer: Vector3, don: Vector3, renk: String, r: float, ters := false) -> Node3D:
	var g := d.grup(yer, don, self)
	var kz := a._iki_yuz(d.dokulu("poly_wool_herringbone", "1k", 0.30, renk) if ResourceLoader.exists("res://varliklar/polyhaven/poly_wool_herringbone/textures/poly_wool_herringbone_diff_1k.jpg") else d.madde(renk, 0.8))
	d.koy(a._yuzey(64, 12, func(u: float, v: float) -> Vector3:
		var t := u * TAU
		var s := absf(sin(t * 4.0))
		var w := r * v * (1.0 - 0.12 * s * v)
		return Vector3(cos(t) * w, 0.42 * r * (1.0 - pow(v, 1.9)) - 0.10 * r * s * v * v, sin(t) * w)), Vector3.ZERO, kz, g)
	var tl := d.madde("8b8780", 0.35, 1.0)
	for i in 8:
		var t := TAU * i / 8.0
		var u := Vector3(cos(t), 0, sin(t))
		var p := []
		for j in 6:
			var v := j / 5.0
			p.append(u * r * v + Vector3(0, 0.42 * r * (1.0 - pow(v, 1.9)) - 0.006, 0))
		d.kivrim(p, 0.0022, tl, g)
		d.kivrim([u * r * 0.5 + Vector3(0, 0.42 * r * (1.0 - pow(0.5, 1.9)) - 0.008, 0), Vector3(0, 0.02, 0)], 0.0018, tl, g)
	var sap := 0.70 * r / 0.5
	d.boru(0.0055, sap + 0.42 * r, Vector3(0, (0.42 * r - sap) * 0.5, 0), tl, g)
	d.boru(0.004, 0.06, Vector3(0, 0.42 * r + 0.03, 0), tl, g)
	var k := [Vector3(0, -sap, 0)]
	for i in 9:
		var t := PI * i / 8.0
		k.append(Vector3(0.034 - 0.034 * cos(t), -sap - 0.07 - 0.034 * sin(t), 0))
	d.kivrim(k, 0.0095, d.madde("3a2114", 0.35), g)
	if ters: # tersine asılı: içinde su birikmiş
		var s := d.boru(r * 0.62, 0.002, Vector3(0, 0.23 * r, 0), a.d._su_mz(), g)
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return g

func _nobet() -> void:
	var s := d.varlik("painted_wooden_chair_01", NOBET, 176.0, [], Vector3(0.42, 0.46, 0.44), self)
	d.boya(s, "a39a86")
	_kirlet(s, "4a3a28", "6e5238", 0.05, 1.6)
	_ayri(s)
	# şemsiye sandalyenin sırtına bağlı, açık
	_semsiye(NOBET + Vector3(0.03, 1.42, 0.10), Vector3(-9, 20, 5), "3f464d", 0.56)
	var ip := d.madde("8a7550", 0.95, 0.0, 0.0, 14.0)
	for y: float in [0.86, 0.90]:
		d.kivrim([NOBET + Vector3(-0.03, y, 0.20), NOBET + Vector3(0.05, y + 0.01, 0.245), NOBET + Vector3(0.06, y, 0.19), NOBET + Vector3(-0.03, y, 0.20)], 0.005, ip, self)
	# oturağında radyo ve çay
	var g := d.grup(NOBET + Vector3(-0.07, 0.468, 0.02), Vector3(0, 168, 0), self)
	var kb := d.dokulu("wooden_panels", "2k", 2.1, "6a4a34", 0.6)
	d.blok(Vector3(0.23, 0.145, 0.085), Vector3(0, 0.0725, 0), kb, false, g)
	d.blok(Vector3(0.125, 0.105, 0.004), Vector3(-0.042, 0.074, 0.0435), d.dokulu("rough_linen", "1k", 0.12, "8a7a5c") if ResourceLoader.exists("res://varliklar/polyhaven/rough_linen/textures/rough_linen_diff_1k.jpg") else d.madde("6a5c42", 0.95), false, g)
	_radyo_isik = d.blok(Vector3(0.068, 0.030, 0.003), Vector3(0.068, 0.104, 0.0435), d.madde("2a2419", 0.3), false, g)
	_ayri(_radyo_isik)
	var pr := d.madde("a08a58", 0.3, 0.9)
	for x: float in [0.048, 0.088]:
		d.koy(d.torna([[0.0, 0.0], [0.014, 0.0], [0.014, 0.008], [0.011, 0.014], [0.0, 0.015]], 20), Vector3(x, 0.052, 0.042), pr, g, Vector3(90, 0, 0))
	d.kivrim([Vector3(-0.10, 0.145, -0.02), Vector3(-0.19, 0.46, -0.05)], 0.0016, d.madde("b5b3ac", 0.25, 1.0), g)
	var b := NOBET + Vector3(0.135, 0.468, -0.10)
	var cm := d.cam()
	d.koy(d.torna([[0.0, 0.001], [0.055, 0.004], [0.057, 0.010], [0.0, 0.006]]), b, d.madde("cfcabb", 0.25), self)
	_ayri(d.koy(d.torna([[0.021, 0.008], [0.017, 0.032], [0.019, 0.055], [0.026, 0.082]]), b, a._iki_yuz(cm), self))
	_ayri(d.koy(d.torna([[0.0, 0.009], [0.0195, 0.009], [0.0160, 0.032], [0.0178, 0.055], [0.0205, 0.066], [0.0, 0.066]]), b, d.madde("6a2408", 0.1), self))
	_ayri(Zerre.yap(self, b + Vector3(0, 0.08, 0), {"adet": 6, "omur": 2.6, "hiz": 0.05, "yayil": 8.0, "cekim": Vector3(0, 0.02, 0), "girdap": 0.25, "boy": 0.07, "bas": 0.3, "renk": Color(0.85, 0.88, 0.94, 0.05), "isik": 0.5, "alan": 0.4}))
	d.blok(Vector3(0.62, 0.014, 0.50), NOBET + Vector3(0, 0.007, -0.02), d.dokulu("dirty_carpet", "1k", 0.6, "55503f"), false, self, Vector3(0, 6, 0))
	_ekle("k_nobet", "Rauf Bey'in şemsiyesi", NOBET + Vector3(0, 1.42, 0.04), Vector3(0.9, 0.55, 0.8), "Bak")
	_ekle("k_radyo", "Radyo", NOBET + Vector3(-0.07, 0.56, 0.02), Vector3(0.30, 0.22, 0.20), "Aç", _radyo)

func _radyo() -> void:
	Ses.efekt("tik", -8.0)
	var m := StandardMaterial3D.new()
	if _cizirti:
		_cizirti.queue_free()
		_cizirti = null
		m.albedo_color = Color("2a2419")
	else:
		_cizirti = Ses.efekt_3b("hat_dongu", _radyo_isik, -9.0, true, 6.0)
		_cizirti.pitch_scale = 0.82
		m.albedo_color = Color("d9a850")
		m.emission_enabled = true
		m.emission = Color("e0a040")
		m.emission_energy_multiplier = 1.8
	_radyo_isik.material_override = m
	(e["k_radyo"] as Etkilesim).eylem = "Kapat" if _cizirti else "Aç"
	d.kullanim.soyle("k_radyo", null, 1.2)

# ------------------------------------------------------------------ kovalar, borular, ufak tefek
func _kovalar_kur() -> void:
	for i in KOVALAR.size():
		var g := d.grup(KOVALAR[i], Vector3(0, 40 + i * 70, 0), self)
		var em := a._iki_yuz(d.madde(["6f7c80", "8a5a48"][i], 0.26, 0.0, 0.0, 7.0))
		d.koy(d.torna([[0.0, 0.006], [0.098, 0.006], [0.100, 0.0], [0.104, 0.008], [0.142, 0.235]]), Vector3.ZERO, em, g)
		var kn := TorusMesh.new()
		kn.inner_radius = 0.1385
		kn.outer_radius = 0.1465
		d.koy(kn, Vector3(0, 0.236, 0), d.madde("1d2226", 0.3), g)
		var sap := []
		for j in 15:
			var t := PI * j / 14.0
			sap.append(Vector3(0.147 * cos(t), 0.215 - 0.060 * sin(t), 0.148 * sin(t) + 0.004))
		d.kivrim(sap, 0.003, d.madde("6f6a60", 0.4, 1.0), g)
		var su := StandardMaterial3D.new()
		su.albedo_color = Color(0.030, 0.030, 0.026)
		su.roughness = 0.04
		_ayri(d.boru(0.130, 0.002, Vector3(0, 0.15, 0), su, g))
		_engel(Vector3(0.26, 0.4, 0.26), KOVALAR[i] + Vector3(0, 0.2, 0))
		var dm := StandardMaterial3D.new()
		dm.albedo_color = Color(0.55, 0.60, 0.62)
		dm.metallic = 0.6
		dm.roughness = 0.08
		var n := d.ag(d._top(0.0055), KOVALAR[i] + Vector3(0, Y - 0.01, 0), dm, self)
		n.scale = Vector3.ONE * 0.2
		_ayri(n)
		_damla_n.append(n)
	_ekle("k_kova", "Kova", KOVALAR[0] + Vector3(0, 0.14, 0), Vector3(0.34, 0.32, 0.34), "Bak", _sondur_ya_da.bind("k_kova"))
	# tersine asılmış şemsiye: kova yetmeyen yere
	var s := _semsiye(Vector3(-4.95, 2.10, 4.05), Vector3(180, 25, 0), "6a3a30", 0.46, true)
	_ayri(s)
	_ekle("k_ters", "Asılı şemsiye", Vector3(-4.95, 2.15, 4.05), Vector3(0.8, 0.5, 0.8), "Bak")
	# koliler banyonun yanında
	var k1 := _ayri(d.varlik("cardboard_box_01", Vector3(-5.05, 0, 5.02), 172.0, [], Vector3(0.36, 0.34, 0.5), self))
	var k2 := _ayri(d.varlik("cardboard_box_01", Vector3(-5.03, 0.345, 5.04), 187.0, [], Vector3.ZERO, self))
	k2.scale = Vector3(0.8, 0.7, 0.8)
	_kirlet(k1, "3c2c1a", "3a2c1e", -0.05)
	_kirlet(k2, "44331f", "3a2c1e", -0.06, 1.4)
	# 32'nin paspası ve gazeteleri: kimse almamış
	d.blok(Vector3(0.74, 0.014, 0.40), Vector3(-2.15, 0.007, Z1 - 0.27), d.dokulu("dirty_carpet", "1k", 0.6, "4a463c"), false, self, Vector3(0, -3, 0))
	a._gazete(d.grup(Vector3(-2.42, 0.014, Z1 - 0.26), Vector3.ZERO, self), Vector3.ZERO, 14.0, 3)

func _borular() -> void:
	var m := d.madde("5b4a3c", 0.55, 0.6, 0.0, 5.0)
	var k := d.madde("3a3530", 0.5, 0.8)
	for q: Array in [[Z1 - 0.10, 2.60, 0.032], [Z1 - 0.19, 2.66, 0.020]]:
		d.boru(q[2], 11.2, Vector3(-2.5, q[1], q[0]), m, self, Vector3(0, 0, 90))
		for i in 8:
			d.boru(q[2] + 0.010, 0.05, Vector3(-7.4 + i * 1.42, q[1], q[0]), k, self, Vector3(0, 0, 90))
	for i in 7: # askılar
		d.blok(Vector3(0.025, 0.22, 0.006), Vector3(-7.0 + i * 1.6, Y - 0.11, Z1 - 0.145), k, false, self)
		d.blok(Vector3(0.025, 0.006, 0.17), Vector3(-7.0 + i * 1.6, 2.560, Z1 - 0.115), k, false, self)
	d.boru(0.032, 2.60, Vector3(-3.15, 1.30, Z1 - 0.10), m, self)
	var vn := d.madde("6e2018", 0.45)
	var cr := TorusMesh.new()
	cr.inner_radius = 0.046
	cr.outer_radius = 0.058
	d.koy(cr, Vector3(-3.15, 1.20, Z1 - 0.185), vn, self, Vector3(90, 0, 0))
	for i in 3:
		d.boru(0.0045, 0.10, Vector3(-3.15, 1.20, Z1 - 0.185), vn, self, Vector3(0, 0, i * 60))
	d.boru(0.010, 0.09, Vector3(-3.15, 1.20, Z1 - 0.13), k, self, Vector3(90, 0, 0))
	# kalorifer: üstüne kar serpmiş, çalışmıyor
	var es := [d.oynar.get("vana"), d.oynar.get("vana_buhar")]
	var n := d.get_child_count()
	d._radyator(Vector3(2.55, 0, Z0 + 0.15))
	var rd := d.get_child(n)
	d.oynar["vana"] = es[0]
	d.oynar["vana_buhar"] = es[1]
	d.remove_child(rd)
	add_child(rd)
	_engel(Vector3(1.4, 0.8, 0.2), Vector3(2.55, 0.4, Z0 + 0.14))
	# kablo ve ampul duyu
	var kb := d.madde("151413", 0.7)
	d.kivrim([Vector3(-1.55, Y - 0.005, Z0 + 0.10), Vector3(-1.55, Y - 0.008, 4.20)], 0.004, kb, self)
	d.kivrim([Vector3(-1.55, Y - 0.005, 4.20), Vector3(-1.55, Y - 0.33, 4.20)], 0.004, kb, self)
	d.boru(0.019, 0.055, Vector3(-1.55, Y - 0.355, 4.20), d.madde("8a6a34", 0.4, 0.9), self)
	_ampul(Vector3(-1.55, Y - 0.425, 4.20), "ffcf94", 7.0)
	# ikinci ampul: ölmek üzere, merdiven başında
	d.kivrim([Vector3(-7.3, Y - 0.005, 4.25), Vector3(-7.3, Y - 0.22, 4.25)], 0.004, kb, self)
	d.boru(0.019, 0.055, Vector3(-7.3, Y - 0.245, 4.25), d.madde("8a6a34", 0.4, 0.9), self)
	_ampul(Vector3(-7.3, Y - 0.315, 4.25), "ff9a50", 2.0)

func _ampul(yer: Vector3, renk: String, guc: float) -> void:
	var n := d.koy(d.torna([[0.0, -0.042], [0.020, -0.038], [0.030, -0.018], [0.029, 0.004], [0.016, 0.030], [0.013, 0.045]], 24), yer, d.madde(renk, 0.3, 0.0, guc), self)
	_ayri(n)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# ------------------------------------------------------------------ ışık
func _isiklar() -> void:
	var l := d.isik(Vector3(-1.55, Y - 0.44, 4.20), "ffc48a", 2.6, 6.8, true, self) # panonun önündeki ampul
	l.light_size = 0.04
	l.light_specular = 0.4
	l.shadow_blur = 1.6
	d.titret(l)
	var p := d.isik(PANO + Vector3(0, 0.50, 0.34), "ffd7a4", 0.42, 1.7, false, self) # panonun lambası
	p.light_specular = 0.25
	var s := d.isik(Vector3(-7.3, Y - 0.34, 4.25), "ff9448", 0.8, 3.6, false, self)
	d.titret(s)
	var g := d.spot(Vector3(DELIK.x + 0.10, Y + 1.0, DELIK.z - 0.05), Vector3(DELIK.x, 0, DELIK.z + 0.08), "9db8ea", 7.5, 6.0, 38, true, self) # delikten inen gökyüzü
	g.light_volumetric_fog_energy = 7.0
	g.shadow_blur = 2.0
	var y := d.isik(Vector3(4.35, 0.85, 4.25), "8aa6da", 0.9, 4.2, false, self) # kardan dönen
	y.light_specular = 0.0
	y.light_volumetric_fog_energy = 0.0
	var m := d.spot(Vector3(-13.15, 0.62, 4.72), Vector3(-9.4, -0.55, 4.35), "7f9cd6", 7.0, 7.5, 44, false, self) # merdiven penceresi
	m.light_volumetric_fog_energy = 2.0
	m.light_specular = 0.15
	var kv := d.isik(Vector3(-12.7, -1.1, 4.6), "7f9cd6", 0.7, 5.0, false, kovan) # sahanlık
	kv.light_specular = 0.1
	_wc_isik = d.isik(Vector3(-6.0, 1.75, Z1 - 0.55), "b9c98e", 0.30, 2.0, false, self) # banyonun camı
	_wc_isik.light_specular = 0.0
	var k := d.isik(Vector3(0.95, 2.1, 4.35), "e0b888", 0.95, 3.8, false, self) # duvarlardan dönen dolgu
	k.light_specular = 0.0
	k.light_volumetric_fog_energy = 0.0
	for n in find_children("*", "Light3D", true, false):
		(n as Light3D).light_bake_mode = Light3D.BAKE_DISABLED

# ------------------------------------------------------------------ etkileşimler
func etkilesimler() -> void:
	ev = SerbestKanat.new()
	ev.o = d.oyuncu
	ev.kanat = d.kapi
	ev.yon = -1.0
	ev.uc = -1.0
	ev.ic = -1.0
	ev.bitti.connect(_ev_bitti)
	add_child(ev)
	_ekle("k_ev", "Kapı 35", Vector3(KAPI, 1.05, Z0 - 0.10), Vector3(1.0, 2.1, 0.12), "Aç", kapi).kosul = ""
	_ekle("k_32", "Kapı 32", Vector3(-2.15, 1.05, Z1 - 0.03), Vector3(1.0, 2.1, 0.10), "Çal", _cal.bind("k_32"))
	_ekle("k_33", "Kapı 33", Vector3(-4.5, 1.05, Z0 + 0.06), Vector3(1.0, 2.1, 0.10), "Çal", _cal.bind("k_33"))
	_ekle("k_34", "Kapı 34", Vector3(3.15, 1.05, Z1 - 0.03), Vector3(1.0, 2.1, 0.14), "Konuş")
	_ekle("k_wc", "Ortak banyo", Vector3(-6.0, 1.05, Z1 - 0.03), Vector3(1.0, 2.1, 0.10), "Çal", _cal.bind("k_wc"))
	banyo.etkilesimler()
	_ekle("k_orulu", "Örülmüş kapı", Vector3(0.55, 1.05, Z1 + 0.02), Vector3(1.0, 2.1, 0.10), "Bak")
	_ekle("k_ust", "Üst kat", Vector3(MERDIVEN - 0.05, 0.8, 3.75), Vector3(0.14, 1.5, 0.90), "Çık")
	banyo.bolme.etkilesimler()
	birinci.etkilesimler()
	_asn_yazi()

## Elinde sigara varken kova da kar da küllüktür.
func _sondur_ya_da(id: String) -> void:
	if d.kullanim.sigara.iciliyor() or (id == "k_kova" and d.kullanim.sigara.durum == Sigara.BITIK):
		d.kullanim.sigara_sondur()
	else:
		Arayuz.diyalog(id, e[id])

## Kapıyı çalar; her kapının ardı başka karşılık verir.
func _cal(id: String) -> void:
	if mesgul:
		return
	mesgul = true
	var n: Etkilesim = e[id]
	for i in 3:
		Ses.efekt_3b("kapi_vur", n, -9.0 - i)
		await get_tree().create_timer(0.30, false).timeout
	await get_tree().create_timer(0.9, false).timeout
	match id:
		"k_32":
			for i in 3:
				Ses.efekt_3b("kapi_vur", n, -15.0 - i).pitch_scale = 0.86
				await get_tree().create_timer(0.30, false).timeout
		"k_33":
			Ses.efekt_3b("komsu_oksuruk", n, -4.0)
			await get_tree().create_timer(1.0, false).timeout
		"k_wc":
			if _su:
				_su.stream_paused = true
			await get_tree().create_timer(1.1, false).timeout
	mesgul = false
	await d.kullanim.soyle(id, n)

# ------------------------------------------------------------------ çıkış ve dönüş
## Daireyi gözden kaldırır ya da olduğu gibi geri getirir. Duvarların çarpması sürer.
func _daireyi_sakla(sakla: bool) -> void:
	if sakla:
		_saklanan.clear()
		for n in d.get_children():
			if n is Node3D and n not in [self, d.oyuncu, d.kapi] and not n is StaticBody3D or n is Etkilesim:
				_saklanan[n] = n.visible
				n.visible = false
	else:
		for n: Variant in _saklanan:
			if is_instance_valid(n):
				n.visible = _saklanan[n]
		_saklanan.clear()

func _yuru(p: Vector3, hiz := 1.25) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(d.oyuncu, "position", p, clampf(d.oyuncu.position.distance_to(p) / hiz, 0.3, 2.4))
	await t.finished

# Daire kapısı: E açar ya da kapatır, eşikten oyuncu kendi yürür. Bakışa ve adıma karışılmaz.
const ORTA := Daire.D * 0.5 + 0.15  ## duvarın ortası; geçilince öteki taraftadır
const BATI := -Daire.G * 0.5 - 0.3  ## dairenin batı duvarının ardı: asansör kuyusu
var ev: SerbestKanat

func acik_mi() -> bool:
	return absf(d.kapi.rotation_degrees.y) > 0.5

func kapi() -> void:
	if mesgul:
		return
	var ac := not ev.acik()
	d.kullanim.uzan("tut")
	if ac and disarida:
		Ses.efekt("anahtar", -9.0)
	ev.cevir(ac)
	Ses.efekt_3b("kapi_ac", d.kapi, -2.0 if ac else -7.0)
	_yazi()

func _ev_bitti() -> void:
	if not ev.acik():
		Ses.efekt_3b("anahtar", d.kapi, -12.0).pitch_scale = 0.94

func _yazi() -> void:
	var ac := ev.acik()
	var ic: Etkilesim = d.etkilesimler["d_kapi"]
	var dis: Etkilesim = e["k_ev"]
	if not Oyun.kosul("d_calindi"):
		ic.eylem = "Kapat" if ac else "Aç"
	dis.eylem = "Kapat" if ac else "Aç"
	ic.kosul = "" if disarida else null
	dis.kosul = null if disarida else ""
	# açıkken içeriden tutulacak yer kanadın kendisidir
	ic.position = Vector3(1.30, 1.05, 2.50) if ac else Vector3(KAPI, 1.05, 2.93)
	ic.rotation.y = PI * 0.5 if ac else 0.0
	Arayuz.ipucu(d.oyuncu.hedef)

## Hangi taraftayız ve öteki taraf görünüyor mu? Görünmeyen taraf çizilmez.
func _taraf_bak() -> void:
	var o := d.oyuncu
	var p := o.global_position
	var dis := p.z > ORTA + (-0.06 if disarida else 0.06) or p.x < BATI or p.y < -0.5 # asansör de aşağı kat da dışarısıdır
	if dis != disarida:
		disarida = dis
		_hava(dis)
		if not dis:
			o.zemin_sesi = "ahsap"
		_yazi()
	var g := o.kamera.global_position
	var ac := acik_mi()
	visible = disarida or ac and _gorur(g, Daire.D * 0.5 - g.z)
	var sakla := disarida and not (ac and _gorur(g, g.z - Z0))
	if sakla != not _saklanan.is_empty():
		_daireyi_sakla(sakla)
	birinci.visible = evre == 2 if evre >= 0 else p.y < -0.12
	_ustu_sakla(evre > 0 if evre >= 0 else p.y < -1.75)
	var ks := 1 if p.y < -1.75 else 2
	if ks != _kat_ses:
		_kat_ses = ks
		_hava(disarida)

## Aşağıdayken üçüncü katın koridoru çizilmez; merdiven kovası, asansör ve çarpma gövdeleri kalır.
func _ustu_sakla(sakla: bool) -> void:
	if sakla == not _ust_gizli.is_empty():
		return
	if sakla:
		for n in get_children():
			if n is Node3D and not n is StaticBody3D and n not in [kovan, _kuyu, _kabin, birinci, banyo]:
				_ust_gizli[n] = n.visible
				n.visible = false
	else:
		for n: Variant in _ust_gizli:
			if is_instance_valid(n):
				n.visible = _ust_gizli[n]
		_ust_gizli.clear()

func asagida() -> bool:
	return d.oyuncu.position.y < -1.75

## Kapı boşluğunun içinden bakış çizgisi geçer mi (duvar kalın, yandan görünmez)?
func _gorur(g: Vector3, uzak: float) -> bool:
	return absf(g.x - KAPI) < 0.62 + maxf(uzak, 0.0) * 3.2

## Bu nokta hangi tarafın? Bırakılan eşya oraya bağlanır.
func taraf(p: Vector3) -> Node3D:
	if kabinde(p):
		return _kabin
	if p.y < -1.75:
		return birinci
	return self if p.z > ORTA or p.x < BATI else d as Node3D

func _hava(dis: bool) -> void:
	if dis and _kat_ses == 1: # sesin yutulduğu kat
		Ses.ortam({"ruzgar_dongu": -38.0, "vizilti_dongu": -44.0})
		if _su:
			_su.queue_free()
			_su = null
		var u := create_tween().set_parallel()
		u.tween_property(d.ortam, "ambient_light_energy", 0.80, 1.0)
		u.tween_property(d.ortam, "ambient_light_color", Color("7a6462"), 1.0)
		return
	Ses.ortam({"ruzgar_dongu": -21.0, "yagmur_ic_dongu": -11.0, "vizilti_dongu": -36.0} if dis else {"ruzgar_dongu": -25.0, "saat_dongu": -29.0, "yagmur_ic_dongu": -14.0})
	if not dis:
		banyo.toparla()
	if dis and _su == null and not banyo.acildi:
		_su = Ses.efekt_3b("su_dongu", e["k_wc"], -15.0, true, 7.0)
		_su.pitch_scale = 0.92
	elif not dis and _su:
		_su.queue_free()
		_su = null
	var t := create_tween().set_parallel()
	t.tween_property(d.ortam, "ambient_light_energy", 1.05 if dis else 0.35, 1.0)
	t.tween_property(d.ortam, "ambient_light_color", Color("6a7078") if dis else Color("5a6988"), 1.0)

func _damlat(i: int) -> void:
	var n := _damla_n[i]
	var ust := Y - 0.01
	n.position.y = ust
	var t := create_tween()
	t.tween_property(n, "scale", Vector3(0.9, 1.35, 0.9), 0.5)
	t.tween_property(n, "position:y", 0.15, sqrt(2.0 * (ust - 0.15) / 9.8)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	n.scale = Vector3.ONE * 0.2
	Ses.efekt_3b("kova%d" % (randi() % 3), n, -10.0, false, 9.0).pitch_scale = 0.95 + 0.2 * i
	n.position.y = ust

func _process(dt: float) -> void:
	if d.oyuncu == null or not e.has("k_ev") or not d.etkilesimler.has("d_kapi"):
		return
	_taraf_bak()
	if not disarida:
		return
	var ic := d.kullanim.sigara.iciliyor()
	if d.oyuncu.position.y < -0.5 or d.oyuncu.position.x < X0 - 0.5:
		d.oyuncu.zemin_sesi = birinci.zemin(d.oyuncu.position) if asagida() and d.oyuncu.position.x > MERDIVEN else ("metal" if kabinde(d.oyuncu.position) else "ahsap")
		if asagida():
			return
	(e["k_kova"] as Etkilesim).eylem = "Sigarayı söndür" if ic else ("İzmariti at" if d.kullanim.sigara.durum == Sigara.BITIK else "Bak")
	(e["k_kardan"] as Etkilesim).eylem = "Sigarayı karda söndür" if ic else "Bak"
	var o := d.oyuncu
	if o.position.x > X0 - 0.5: o.zemin_sesi = "metal" if kabinde(o.position) else "kar" if o.position.x > 3.35 else ("hali" if absf(o.position.z - 4.27) < 0.5 and o.position.x > -7.85 else "ahsap")
	if banyo.icinde():
		o.zemin_sesi = "tas"
	if okunan >= 0:
		_goz = _goz.lerp(_kagit_goz(okunan), 1.0 - exp(-5.0 * dt))
		o._egil_son = _goz
	# damlalar: yağmurda sık, dindikten sonra seyrelip kesilir
	var yagmur := Oyun.yagan == "yagmur"
	_seyrek = 1.0 if yagmur else _seyrek
	for i in _damla.size():
		if _seyrek > 30.0:
			break
		_damla[i] -= dt
		if _damla[i] <= 0.0:
			if not yagmur:
				_seyrek *= 1.25
			_damla[i] = randf_range(1.4, 3.0) * _seyrek
			_damlat(i)
