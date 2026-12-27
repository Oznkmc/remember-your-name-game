class_name GercekDeniz
extends KarakterModeli
## Menüde seçilen Deniz'in gerçekçi dairedeki bedeni. Parçalar ve duruş ana oyundakiyle aynıdır, yalnız kumaş, deri ve metal gerçektir.
## Görünen her el (GercekEl) bu bedenin koluna bağlanır; elde iş yoksa kollar yanda sallanır.

const VARLIK := "res://varliklar/polyhaven/%s/textures/%s_"
# rol: [doku, metre, derinlik, tüy, kazanç, en düz pürüz, parlaklık]
const KUMASLAR := {
	"dis": ["poly_wool_herringbone", 0.24, 1.0, 0.35, 1.9, 0.6, 0.25], "dis2": ["knitted_fleece", 0.13, 1.5, 0.7, 1.9, 0.75, 0.2],
	"ic": ["jersey_melange", 0.20, 0.8, 0.25, 1.9, 0.6, 0.25], "aksan": ["rough_linen", 0.20, 1.0, 0.3, 1.7, 0.6, 0.25],
	"pantolon": ["rough_linen", 0.22, 1.0, 0.12, 1.9, 0.6, 0.25], "ayakkabi": ["deri", 0.20, 0.8, 0.0, 1.9, 0.34, 0.45],
	"kemer": ["deri", 0.16, 0.8, 0.0, 1.8, 0.34, 0.45], "canta": ["deri", 0.24, 0.8, 0.0, 1.8, 0.38, 0.4], "taban": ["deri", 0.10, 0.6, 0.0, 1.2, 0.7, 0.2]}
static var _aglar := {}
var d: Daire
var _bos_el: Array[GercekEl] = []   ## yanda sallanan eller: sol, sağ
var _tutan: Array = [null, null]
var _pay := Vector3.ZERO            ## uzak işlere yetişmek için gövdenin öne gidişi
var _otur := 0.0
var _ayak_y := 0.0
var ez_yer := Vector3.ZERO     ## sağ ayağın bastığı nokta (izmarit)
var ez_k := 0.0                ## 0 yerinde, 1 noktanın üstünde
var ez_kalk := 0.0             ## tabanın yerden yüksekliği
var ez_don := 0.0              ## topuğun üstünde sağa sola
var _burul := 0.0
var _tur := ""
var _golge := false
var yuz: GercekYuz
var _ayna_k := 0.0           ## 1: ayna karşısında; baş gözün yerine gelir ki el ve sigara yansımada yüze otursun

func _ready() -> void:
	super()
	yuz = GercekYuz.new(iskelet)
	add_child(yuz)
	if not secim.is_empty():
		yuz.giy(secim, KarakterDeposu.karakter(karakter_id))
	process_priority = 20 # eller yerini bulduktan sonra
	var bas := BoneAttachment3D.new()
	bas.bone_name = "bas"
	iskelet.add_child(bas)
	var kure := SphereMesh.new()
	kure.radius = 0.085
	kure.height = 0.25
	kure.radial_segments = 16
	kure.rings = 8
	var bg := MeshInstance3D.new()
	bg.mesh = kure
	bg.position = Vector3(0, 0.11, 0.01)
	bg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	bas.add_child(bg)
	for i in 2:
		var e := GercekEl.new(i == 0)
		add_child(e)
		e.top_level = true
		e.hemen("dur")
		e.visible = true
		_kol_goster(e, false)
		_bos_el.append(e)

func uygula(yeni: Dictionary) -> void:
	super(yeni)
	if yuz:
		yuz.giy(secim, KarakterDeposu.karakter(karakter_id))
	_yuzeyler["eller"].visible = false
	for ad: String in _yuzeyler:
		if ad.get_slice("_", 0) in ["yuz", "kas", "goz", "sac", "sakal", "aksesuar"]:
			_yuzeyler[ad].visible = false # çizgi film yüzü; dairede GercekYuz var, gölgesini tek bir küre verir
		elif ad.get_slice("__", 1) in ["ic", "taban", "dis2", "ayakkabi"]:
			_yuzeyler[ad].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # dış giysinin gölgesi yeter
		_yuzeyler[ad].gi_mode = GeometryInstance3D.GI_MODE_STATIC # ışığı alır

## Dokunun kumaşla birlikte gitmesi için dikildiği yer ve yön köşelere yazılır (kumas_gercek.gdshader).
func _giydir(ad: String, m: ArrayMesh) -> ArrayMesh:
	if not _aglar.has(ad):
		var y := ArrayMesh.new()
		for i in m.get_surface_count():
			var a := m.surface_get_arrays(i)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
			if m.get_meta("rol") in ["dis", "dis2"]:
				_kol_agzi(v)
			var u := PackedVector2Array()
			var w := PackedVector2Array()
			var r := PackedColorArray()
			for j in v.size():
				u.append(Vector2(v[j].x, v[j].y))
				w.append(Vector2(v[j].z, c[j].r))
				r.append(Color(n[j].x * 0.5 + 0.5, n[j].y * 0.5 + 0.5, n[j].z * 0.5 + 0.5))
			a[Mesh.ARRAY_VERTEX] = v
			a[Mesh.ARRAY_TEX_UV] = u
			a[Mesh.ARRAY_TEX_UV2] = w
			a[Mesh.ARRAY_COLOR] = r
			y.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		y.set_meta("rol", m.get_meta("rol"))
		_aglar[ad] = y
	return _aglar[ad]

## Çizgi film eli iriydi; gerçek bileğe geniş kalan kol ağzını daraltır.
func _kol_agzi(v: PackedVector3Array) -> void:
	for a: String in ["sol", "sag"]:
		var o: Vector3 = _yer["onkol_" + a]
		var b: Vector3 = _yer["el_" + a] - o
		var uz := b.length()
		b /= uz
		var en := 0.0
		for p in v:
			var t := (p - o).dot(b)
			if absf(p.x) > 0.27 and t > uz * 0.72 and p.x * o.x > 0.0:
				var u := (p - o - b * t).length()
				if u < 0.11: # etek ucu kola karışmasın
					en = maxf(en, u)
		if en < 0.046:
			continue
		for j in v.size():
			var p := v[j]
			var t := (p - o).dot(b)
			if absf(p.x) > 0.27 and t > 0.0 and p.x * o.x > 0.0:
				var r := p - o - b * t
				if r.length() < 0.11 and t < uz * 1.3:
					v[j] = o + b * t + r * lerpf(1.0, 0.046 / en, smoothstep(0.15, 0.85, t / uz))

func _parca_ekle(ad: String) -> void:
	super(ad)
	if ad.begins_with("kiyafet") and _yuzeyler[ad].mesh.get_meta("rol") in KUMASLAR:
		_yuzeyler[ad].mesh = _giydir(ad, _yuzeyler[ad].mesh)

func _renkleri_uygula(k: Dictionary) -> void:
	super(k)
	var palet: Dictionary = k["paletler"][0]
	for p: Dictionary in k["paletler"]:
		if p["id"] == secim["palet"]:
			palet = p
	for ad: String in _yuzeyler:
		var rol: String = _yuzeyler[ad].mesh.get_meta("rol")
		if rol in KUMASLAR and ad.begins_with("kiyafet"):
			var t: Array = KUMASLAR["ayakkabi" if rol == "dis" and secim["kiyafet"] == "ceket" else rol]
			var m := ShaderMaterial.new()
			m.shader = preload("res://golgelendirici/kumas_gercek.gdshader")
			var yol: String = "res://gorsel/deri_" if t[0] == "deri" else VARLIK % [t[0], t[0]]
			for a: Array in [["d_renk", "diff"], ["d_norm", "nor_gl"], ["d_arm", "arm"]]:
				m.set_shader_parameter(a[0], load(yol + a[1] + "_1k.jpg"))
			m.set_shader_parameter("gurultu", GURULTU)
			m.set_shader_parameter("boya", Color(palet[rol]))
			var ay := ["metre", "derin", "tuy", "kazanc", "puruz_alt", "aynasal"]
			for i in ay.size():
				m.set_shader_parameter(ay[i], t[i + 1])
			_yuzeyler[ad].material_override = m
		elif rol != "goz":
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(palet.get(rol, "2a2420"))
			m.metallic = 1.0 if rol == "metal" else 0.0
			m.roughness = 0.38 if rol == "metal" else 0.6
			_yuzeyler[ad].material_override = m

# --- yerleşme: beden gözün altında durur; oturunca oturur, uzanınca uzanır
func _process(dt: float) -> void:
	if d == null or d.kullanim == null:
		return
	uzan_yer = null
	var o := d.oyuncu
	var ay: GercekAyna = d._koridor.banyo.ayna if d._koridor.disarida else d.oynar["ayna"]
	_ayna_k = move_toward(_ayna_k, 1.0 if ay.calisiyor() and o._pitch > -0.62 and not o.oturuyor else 0.0, dt * 2.5)
	var si := d.kullanim.sigara
	var ufler := si._uf.emitting
	si.seyrek = 0.5 if ay.calisiyor() and not ay.kirli else 1.0
	yuz.buz = 0.95 if ufler else (0.75 if si.cekiyor else (0.35 if si.durum == Sigara.AGIZDA and si._k < 0.5 else 0.0))
	yuz.ac = 0.10 if ufler else 0.0
	yuz.cat = 0.6 if si.cekiyor else 0.0
	if o.oturuyor:
		_tur = d.kullanim.yer
	_otur = smoothstep(0.0, 1.0, o._egil_k) if _tur != "-" and (o.oturuyor or _otur > 0.0) else 0.0
	var yaw := o._yaw
	var dik := Transform3D(Basis(Vector3.UP, yaw + PI), o.global_position + Basis(Vector3.UP, yaw) * Vector3(0, 0, lerpf(0.17, 0.055, _ayna_k)))
	var hd := dik
	_burul = 0.0
	if _otur > 0.0 and _tur != "": # panoda beden yerinde kalır
		var g := o.kamera.global_position
		var on := o._on
		_burul = clampf(angle_difference(on, yaw), -1.1, 1.1)
		if _tur == "yatak":
			var ile := Basis(Vector3.UP, on) * Vector3.FORWARD
			var u := (-ile * 0.95 + Vector3.UP * 0.31).normalized()
			var z := (Vector3.UP - u * u.y).normalized()
			hd.basis = Basis(u.cross(z), u, z)
			hd.origin = g - hd.basis * Vector3(0, 1.62, 0.12)
			_burul = 0.0
		else:
			hd = Transform3D(Basis(Vector3.UP, on + PI), g + Basis(Vector3.UP, on) * Vector3(0, 0, 0.17))
			hd.origin.y = g.y - (1.17 if _tur == "koltuk" else 1.22)
		_hiz = 0.0
		_son_yer = Vector3.INF
		eylem = "otur" if _tur in ["koltuk", "sandalye", "kenar"] and o.oturuyor else "dur"
	_ayak_y = (o.global_position.y - hd.origin.y) * _otur if _tur not in ["yatak", ""] else 0.0
	var t := dik.interpolate_with(hd, _otur)
	_elleri_bul()
	_golge_ol(d.oynar["pano"].acik or d._koridor.banyo.bolme.egildi)
	# kol yetişmiyorsa gövde o yana uzanır
	var ek := Vector3.ZERO
	for i in 2:
		if _tutan[i]:
			var om := t * (Vector3(0.185 if i == 0 else -0.185, 1.44, 0.0))
			var y: Vector3 = (_tutan[i] as GercekEl).global_position - om
			var fazla := y.length() - 0.50
			if fazla > 0.0:
				ek += y.normalized() * minf(fazla, 0.14)
	ek.y *= 0.4
	_pay = _pay.lerp(ek, 1.0 - exp(-12.0 * dt))
	t.origin += _pay
	global_transform = t
	super(dt)
	_elleri_bagla()

## Panoya yanaşınca kendi sırtımız ve kolumuz yazıyı örtmesin: bedenin yalnız gölgesi kalır, elin kendi kolu görünür.
func _golge_ol(g: bool) -> void:
	if g == _golge:
		return
	_golge = g
	for ad: String in _yuzeyler:
		var y: MeshInstance3D = _yuzeyler[ad]
		if y.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			y.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if g else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		else:
			y.transparency = 1.0 if g else 0.0

func _kol_goster(e: GercekEl, g: bool) -> void:
	e.kolluk.visible = g
	e.gomlek.visible = g

func _elleri_bul() -> void:
	_tutan = [null, null]
	if _golge:
		for e: GercekEl in GercekEl.hepsi:
			if e not in _bos_el:
				_kol_goster(e, true)
		return
	for e: GercekEl in GercekEl.hepsi:
		if e not in _bos_el and e.is_visible_in_tree():
			_tutan[0 if e.sol else 1] = e

func _poz_hesapla(dt: float) -> Array:
	var p := super(dt)
	for i in 2:
		p[2][i][0].y += _ayak_y / iskelet.scale.y
		if eylem == "otur" and p[3][i].size() > 3:
			p[3][i][0].y += 0.035 # avuç dizin üstünde, içinde değil
	if ez_k > 0.0: # ayağının ucuyla ezer
		var h := iskelet.global_transform.affine_inverse() * ez_yer
		var a: Array = p[2][1]
		a[0] = (a[0] as Vector3).lerp(Vector3(h.x + 0.035, 0.09, h.z - 0.115), ez_k) + Vector3(0, ez_kalk / iskelet.scale.y, 0)
		a[1] = (a[1] as Vector3) + Vector3(0, ez_don, 0) * ez_k
	p[1][1].y += rad_to_deg(_burul) * 0.3
	var eg := -rad_to_deg(d.oyuncu._pitch) if d else 0.0
	p[1][3].x = clampf(eg, -45.0, 40.0) * 0.35
	p[1][4].x = clampf(eg, -45.0, 40.0) * 0.55
	if _ayna_k > 0.0: # gözünü gözünden ayırmaz
		p[1][4].y *= 1.0 - _ayna_k
	p[1][2].y += rad_to_deg(_burul) * 0.4
	var ter := iskelet.global_transform.affine_inverse()
	for i in 2:
		var e: GercekEl = _tutan[i]
		if e:
			var h := ter * e.global_transform
			var kol := Vector3(GercekEl.bilgi["kol"][0] * (-1.0 if e.sol else 1.0), GercekEl.bilgi["kol"][1], GercekEl.bilgi["kol"][2])
			var omuz: Vector3 = _yer["ustkol_sol" if i == 0 else "ustkol_sag"] + p[0]
			var dirsek: Vector3 = (h.origin + h.basis.orthonormalized() * kol * _kol0[i][1]) - omuz
			p[3][i] = [h.origin, -h.basis.y.normalized(), -h.basis.z.normalized(), dirsek.normalized() + Vector3(0.25 if i == 0 else -0.25, -0.5, -0.1), 0.3, false]
	return p

func _elleri_bagla() -> void:
	for i in 2:
		var a := "sol" if i == 0 else "sag"
		var g := iskelet.global_transform * iskelet.get_bone_global_pose(_ix["el_" + a])
		var bos := _bos_el[i]
		var e: GercekEl = _tutan[i]
		bos.visible = e == null and not _golge
		if e:
			# beden yetişemediyse elin kendi kolu görünür, bilek boşlukta kalmaz
			_kol_goster(e, e.global_position.distance_to(g.origin) > 0.03)
			if e == d.kullanim.el and d.kullanim._uz_t >= 0.0 and not e.kolluk.visible:
				# bir şeye uzanırken el bilekten kola uyar, ön kolu ceketin yanından çıkmaz
				var kl := Vector3(GercekEl.bilgi["kol"][0], GercekEl.bilgi["kol"][1], GercekEl.bilgi["kol"][2])
				var ok := iskelet.global_transform * iskelet.get_bone_global_pose(_ix["onkol_" + a]).origin - g.origin
				e.global_basis = Basis(Quaternion((e.global_basis * kl).normalized(), ok.normalized())) * e.global_basis
			continue
		var parmak: Vector3 = (_yer["el_" + a] - _yer["onkol_" + a]).normalized()
		var avuc: Vector3 = _kol0[i][6]
		var b := g.basis.orthonormalized()
		var z := -(b * parmak).normalized()
		var y := -(b * avuc)
		y = (y - z * y.dot(z)).normalized()
		var e2 := Basis(y.cross(z), y, z)
		# elin bilek parçası kolun içinden geçsin, yandan çıkmasın
		var kol := Vector3(GercekEl.bilgi["kol"][0] * (-1.0 if bos.sol else 1.0), GercekEl.bilgi["kol"][1], GercekEl.bilgi["kol"][2])
		var onkol := iskelet.global_transform * iskelet.get_bone_global_pose(_ix["onkol_" + a]).origin - g.origin
		bos.global_transform = Transform3D(Basis(Quaternion((e2 * kol).normalized(), onkol.normalized())) * e2, g.origin)
