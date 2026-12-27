class_name KarakterModeli
extends Node3D
## Bir karakteri parçalarından kurar. Oyunun her yerinde kayıtlı seçimi kullanır.

const PARCALAR := "res://modeller/parcalar/"
const TOON := preload("res://golgelendirici/toon.gdshader")
const KONTUR := preload("res://golgelendirici/kontur.gdshader")
const GOZ := preload("res://golgelendirici/goz.gdshader")
const GURULTU := preload("res://gorsel/gurultu.png")
const KUMAS := ["dis", "dis2", "ic", "aksan", "pantolon", "cep", "canta", "kese", "ortu", "yazma"]

@export var karakter_id := "deniz"
@export var kayitli_secimi_kullan := true

var secim: Dictionary = {}
var iskelet: Skeleton3D
var _durus: Dictionary = {}
var _yuzeyler: Dictionary = {}
var _kontur := ShaderMaterial.new()
var _ten_kontur := ShaderMaterial.new()
var _malzemeler: Dictionary = {}
var _zaman := randf() * 40.0
var eylem := "dur"            ## dur, yuru, otur, dik, saril, suruklen, bak, uzan, komut
var ugras := ""               ## boştayken yaptığı iş: karistir, kur, muhur, mum, atki, bekle, kol_bagla...
var konusuyor := false
var kasik := 0.0             ## "kase" uğraşı: 0 kaşık tabakta, 1 başta, 2 havada selam
var bas_ek := Vector3.ZERO    ## başa eklenen dönüş (derece)
var bakis: Node3D             ## yakınsa başını buna çevirir
var birinci := false          ## oyuncunun kendi bedeni: öne eğilmez
var donuk := false            ## zamanı durmuş; yalnız başı döner
var igne_x := -0.15           ## dikiş makinesinin iğnesi
var uzan_yer: Variant = null  ## sağ elin uzandığı dünya noktası
signal adim_atti              ## topuk yere değdi

# iskelet sayıları
var _ix: Dictionary = {}
var _yer: Dictionary = {}
var _kol0: Array = []         # her yan için [üst uz., alt uz., ters çerçeveler..., parmak ekseni]
var _bac0: Array = []
# hareket durumu
var _faz := randf()
var _hiz := 0.0
var _donus := 0.0
var _son_yer := Vector3.INF
var _son_yon := 0.0
var _gecis := 1.0
var _gecis_sure := 0.5
var _son_eylem := ""
var _simdi: Array = []        # son kare: [kök, omurga, ayaklar, kollar]
var _once: Array = []
var _konus := 0.0
var _jest := 0
var _jest_t := 0.0
var _jest_sure := 2.0
var _bak := Vector2.ZERO
var _uzan := 0.0
var _uzan_son := Vector3.ZERO
var _atla := 0
var _bekleyen := 0.0

func _ready() -> void:
	_kontur.shader = KONTUR
	_ten_kontur.shader = KONTUR
	_ten_kontur.set_shader_parameter("geri", 0.014)
	_iskelet_kur()
	if kayitli_secimi_kullan:
		uygula(KarakterDeposu.secim(karakter_id))
		KarakterDeposu.secim_degisti.connect(func(id: String) -> void:
			if id == karakter_id:
				uygula(KarakterDeposu.secim(id)))

func _iskelet_kur() -> void:
	iskelet = Skeleton3D.new()
	add_child(iskelet)
	var kemikler: Array = JSON.parse_string(FileAccess.get_file_as_string("res://modeller/iskelet.json"))
	for k: Dictionary in kemikler:
		var i := iskelet.add_bone(k["ad"])
		var p := Vector3(k["konum"][0], k["konum"][1], k["konum"][2])
		if int(k["ebeveyn"]) >= 0:
			iskelet.set_bone_parent(i, int(k["ebeveyn"]))
			var e: Array = kemikler[int(k["ebeveyn"])]["konum"]
			p -= Vector3(e[0], e[1], e[2])
		iskelet.set_bone_rest(i, Transform3D(Basis(), p))
	iskelet.reset_bone_poses()
	_olculeri_al()

func uygula(yeni: Dictionary) -> void:
	secim = yeni.duplicate()
	var k := KarakterDeposu.karakter(karakter_id)
	var istenen: Array[String] = ["goz", "eller", "yuz_" + secim["yuz"], "kas_" + secim["yuz"]]
	if secim["sac"] != "":
		istenen.append("sac_" + secim["sac"])
	if secim["sakal"] not in ["", "kirli"]:
		istenen.append("sakal_%s_%s" % [secim["sakal"], secim["yuz"]])
	if secim["gozluk"] != "":
		istenen.append("aksesuar_" + secim["gozluk"])
	for p: String in _kiyafet_parcalari(secim["kiyafet"]):
		istenen.append(p)
	for ad: String in _yuzeyler.keys():
		if ad not in istenen:
			_yuzeyler[ad].queue_free()
			_yuzeyler.erase(ad)
	for ad in istenen:
		if not _yuzeyler.has(ad):
			_parca_ekle(ad)
	_renkleri_uygula(k)
	var b: Array = k["beden"][secim["kiyafet"]]
	iskelet.scale = Vector3(b[1], b[0], b[1])
	# geniş bedende baş ve eller ölçüsünü korusun
	for ad in ["bas", "el_sol", "el_sag"]:
		iskelet.set_bone_pose_scale(iskelet.find_bone(ad), Vector3(1.0 / b[1], 1.0 / b[0], 1.0 / b[1]))
	_durusu_ayarla()

static func _kiyafet_parcalari(ad: String) -> Array[String]:
	var c: Array[String] = []
	for d in ResourceLoader.list_directory(PARCALAR):
		if d.begins_with("kiyafet_%s__" % ad):
			c.append(d.get_basename())
	return c

func _parca_ekle(ad: String) -> void:
	var m := MeshInstance3D.new()
	m.name = ad
	m.mesh = load(PARCALAR + ad + ".res")
	iskelet.add_child(m)
	m.skin = iskelet.create_skin_from_rest_transforms()
	m.skeleton = NodePath("..")
	m.extra_cull_margin = 0.4
	# minik parçaların gölgesi seçilmez, bedeli kalabalıkta büyür
	if ad.begins_with("goz") or ad.begins_with("kas_") or ad.begins_with("sakal") or ad.get_slice("__", 1) in ["cep", "metal", "aksan", "ibre", "ic"] and ad.begins_with("kiyafet"):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_yuzeyler[ad] = m

func _malzeme(rol: String) -> ShaderMaterial:
	if not _malzemeler.has(rol):
		var m := ShaderMaterial.new()
		m.shader = GOZ if rol == "goz" else TOON
		if rol != "goz":
			m.next_pass = _konturu(rol)
			m.set_shader_parameter("gurultu", GURULTU)
			m.set_shader_parameter("kumas", 1.0 if KUMAS.any(func(k: String) -> bool: return rol.begins_with(k)) else 0.0)
		_malzemeler[rol] = m
	return _malzemeler[rol]

func _renkleri_uygula(k: Dictionary) -> void:
	var palet: Dictionary = k["paletler"][0]
	for p: Dictionary in k["paletler"]:
		if p["id"] == secim["palet"]:
			palet = p
	var sac := Color(k["sac_renkleri"][0][2])
	for s: Array in k["sac_renkleri"]:
		if s[0] == secim["sac_rengi"]:
			sac = Color(s[2])
	for ad: String in _yuzeyler:
		var m: MeshInstance3D = _yuzeyler[ad]
		var rol: String = m.mesh.get_meta("rol")
		var mz := _malzeme(rol)
		m.material_override = mz
		if rol == "goz":
			continue
		mz.set_shader_parameter("renk", sac if rol == "sac" else Color(palet[rol]))
		mz.set_shader_parameter("ten", 1.0 if rol == "deri" else 0.0)
		mz.set_shader_parameter("parlak", {"metal": 1.0, "ayakkabi": 0.3, "sac": 0.2, "kemer": 0.35}.get(rol, 0.0))
		if rol == "deri":
			mz.set_shader_parameter("sakal_rengi", sac)
			mz.set_shader_parameter("kirli_sakal", {"kirli": 0.85, "biyik": 0.35, "keci": 0.4, "": 0.12}.get(secim["sakal"], 0.5))
			mz.set_shader_parameter("murekkep", 0.55)
	if _malzemeler.has("dis"):
		_malzemeler["dis"].set_shader_parameter("parlak", 0.28 if secim["kiyafet"] == "ceket" else 0.0)
	_kontur_ayarla(secim["kontur"])

func _kontur_ayarla(k: float) -> void:
	_kontur.set_shader_parameter("kalinlik", k)
	_ten_kontur.set_shader_parameter("kalinlik", k * 0.7)
	for rol: String in _malzemeler:
		var m := _malzemeler[rol] as ShaderMaterial
		if m != null and m.shader == TOON:
			m.next_pass = _konturu(rol) if k > 0.05 else null

func _konturu(rol: String) -> ShaderMaterial:
	return _ten_kontur if rol in ["deri", "sac"] else _kontur

# --- duruş: her kıyafetin beden dili başka
func _durusu_ayarla() -> void:
	_durus = _beden_dili(secim["kiyafet"])

static func _beden_dili(kiyafet: String) -> Dictionary:
	return {
		"trenckot": {"kol": 20.0, "dirsek": 14.0, "bas": 5.0, "sirt": 2.0, "acik": 2.0},
		"palto": {"kol": 20.0, "dirsek": 8.0, "bas": 9.0, "sirt": 5.0, "acik": 0.5},
		"hirka": {"kol": 19.0, "dirsek": 20.0, "bas": 7.0, "sirt": 6.0, "acik": 1.5},
		"ceket": {"kol": 15.0, "dirsek": 24.0, "bas": 2.0, "sirt": 1.0, "acik": 5.0},
	}.get(kiyafet, {"kol": 20.0, "dirsek": 12.0, "bas": 4.0, "sirt": 2.0, "acik": 1.0})

func parcayi_goster(ad: String, gorunsun: bool) -> void:
	for p: String in _yuzeyler:
		if ad in p:
			_yuzeyler[p].visible = gorunsun

## Birinci şahısta baş görünmez ama gölgesi kalır.
func basi_gizle() -> void:
	for p: String in _yuzeyler:
		if p.get_slice("_", 0) in ["yuz", "kas", "goz", "sac", "sakal", "aksesuar"]:
			_yuzeyler[p].layers = 4 # yalnız aynanın kamerası ve gölgeler görür

# --- hareket: ayaklar yere, eller işine ters kinematikle bağlanır
static func _cer(x: Vector3, y: Vector3) -> Basis:
	var z := x.cross(y).normalized()
	return Basis(x, z.cross(x), z)

func _olculeri_al() -> void:
	for i in iskelet.get_bone_count():
		var ad := iskelet.get_bone_name(i)
		_ix[ad] = i
		_yer[ad] = iskelet.get_bone_global_rest(i).origin
	for a: String in ["sol", "sag"]:
		var u: Vector3 = _yer["onkol_" + a] - _yer["ustkol_" + a]
		var v: Vector3 = _yer["el_" + a] - _yer["onkol_" + a]
		var h := Vector3.FORWARD.cross(u).normalized()
		var on := (Vector3.BACK - v.normalized() * v.normalized().z).normalized()
		var ic := v.normalized().cross(on)
		if ic.x * u.x > 0:
			ic = -ic
		_kol0.append([u.length(), v.length(), _cer(u.normalized(), h).inverse(), _cer(v.normalized(), h).inverse(), _cer(v.normalized(), ic).inverse(), v.normalized().cross(ic).normalized(), ic])
		u = _yer["altbacak_" + a] - _yer["ustbacak_" + a]
		v = _yer["ayak_" + a] - _yer["altbacak_" + a]
		_bac0.append([u.length(), v.length(), _cer(u.normalized(), Vector3.RIGHT).inverse(), _cer(v.normalized(), Vector3.RIGHT).inverse()])

func _process(d: float) -> void:
	if _durus.is_empty() or not is_visible_in_tree():
		return
	var gt := global_transform
	var yer := gt.origin
	var yon := gt.basis.get_euler().y
	if d > 0.0:
		if _son_yer != Vector3.INF:
			var y := yer - _son_yer
			var v := Vector2(y.x, y.z).length() / d / maxf(gt.basis.get_scale().y * iskelet.scale.y, 0.1)
			_hiz = lerpf(_hiz, v if v < 6.0 else 0.0, 1.0 - exp(-10.0 * d))
			_donus = lerpf(_donus, absf(angle_difference(_son_yon, yon)) / d if v < 6.0 else 0.0, 1.0 - exp(-8.0 * d))
		_son_yer = yer
		_son_yon = yon
	# uzaktakiler ve arkada kalanlar seyrek güncellenir
	_atla += 1
	_bekleyen += d
	if not birinci and not _simdi.is_empty():
		var k := get_viewport().get_camera_3d()
		if k:
			var u := k.global_position.distance_squared_to(yer)
			var sik := 1 if u < 60.0 else 2
			if u > 9.0 and k.is_position_behind(yer + Vector3.UP):
				sik = 5
			if (_atla + _ix.size() + get_index()) % sik != 0:
				return
	d = _bekleyen
	_bekleyen = 0.0
	if donuk:
		d = 0.0
	_zaman += d
	if eylem != _son_eylem:
		_once = _simdi
		_gecis_sure = 0.85 if "otur" in [eylem, _son_eylem] or "dik" in [eylem, _son_eylem] else 0.42
		_gecis = 0.0 if not _simdi.is_empty() and _son_eylem != "" else 1.0
		_son_eylem = eylem
	_gecis = minf(1.0, _gecis + d / _gecis_sure)
	_konus = move_toward(_konus, 1.0 if konusuyor else 0.0, d * 3.0)
	_jest_t += d
	if _jest_t > _jest_sure:
		_jest_t = 0.0
		_jest_sure = randf_range(1.7, 3.2)
		_jest = (_jest + 1 + randi() % 4) % 6
	_uzan = move_toward(_uzan, 0.0 if uzan_yer == null else 1.0, d * 3.6)
	if uzan_yer != null:
		_uzan_son = uzan_yer
	_bakisi_guncelle(d)
	_uygula_poz(_poz_hesapla(d))

func _bakisi_guncelle(d: float) -> void:
	var h := Vector2.ZERO
	if bakis and is_instance_valid(bakis) and bakis.is_inside_tree():
		var y := global_transform.affine_inverse() * bakis.global_position - Vector3(0, 1.62 * iskelet.scale.y - (0.44 if eylem in ["otur", "dik"] else 0.0), 0)
		if y.length() < 4.2 and y.z > -0.5:
			h = Vector2(clampf(rad_to_deg(atan2(y.x, maxf(y.z, 0.05))), -72, 72), clampf(-rad_to_deg(atan2(y.y, Vector2(y.x, y.z).length())), -35, 32))
	_bak = _bak.lerp(h, 1.0 - exp(-(3.2 if h != Vector2.ZERO else 1.6) * d))

## Yumuşak gürültü: tekrar ettiği belli olmayan küçük oynamalar.
func _gur(t: float, tohum: float) -> float:
	return (sin(t + tohum * 7.1) + sin(t * 1.73 + tohum * 3.3) * 0.6 + sin(t * 0.61 + tohum) * 0.8) / 2.4

# kol hedefi: [yer, avucun baktığı yön, parmak yönü, dirsek yönü, parmak bükümü, göğse bağlı mı]
func _sarkan(i: int, one: float, dirsek: float, acik: float, bukum := 0.3) -> Array:
	var f := 1.0 if i == 0 else -1.0
	var a := deg_to_rad(acik)
	var o: Vector3 = _yer["ustkol_sol" if i == 0 else "ustkol_sag"]
	var p := deg_to_rad(one)
	var q := deg_to_rad(one + dirsek)
	var u := Vector3(sin(a) * f, -cos(p) * cos(a), sin(p) * cos(a))
	var v := Vector3(sin(a * 0.7) * f, -cos(q), sin(q)).normalized()
	return [o + u * _kol0[i][0] + v * _kol0[i][1], Vector3(-f, 0, -0.35), v, Vector3(f * 0.35, 0, -1), bukum, true]

func _el(yer: Vector3, avuc: Vector3, parmak: Vector3, dirsek: Vector3, bukum := 0.3, gogus := false) -> Array:
	return [yer, avuc, parmak, dirsek, bukum, gogus]

static func _kar(a: Array, b: Array, k: float) -> Array:
	if k <= 0.0:
		return a
	if k >= 1.0:
		return b
	var c := a.duplicate()
	for i in 5:
		c[i] = lerp(a[i], b[i], k)
	return c

## 0..1..0 biçiminde zarf: t anında başlar, s kadar sürer.
static func _zarf(t: float, s: float, kenar := 0.4) -> float:
	return smoothstep(0.0, kenar, t) * (1.0 - smoothstep(s - kenar, s, t))

func _poz_hesapla(d: float) -> Array:
	var z := _zaman
	var du := _durus
	var nefes := sin(z * 1.35)
	var sirt: float = du["sirt"]
	var agir := clampf(sin(z * 0.37) * 2.2 + sin(z * 0.23 + 1.0), -1.0, 1.0)  # ağırlık hangi bacakta
	var kok := Vector3(agir * 0.022, -0.012 - absf(agir) * 0.004, 0)
	var om := [Vector3(0, agir * 2.0, -agir * 1.8),
		Vector3(sirt * 0.5 + nefes * 0.3, _gur(z * 0.4, 1) * 1.5, agir * 1.2),
		Vector3(sirt * 0.5 - nefes * 0.9, _gur(z * 0.35, 2) * 2.2, agir * 0.9),
		Vector3(du["bas"] * 0.4 - sirt * 0.3, 0, 0),
		Vector3(du["bas"] * 0.6 + nefes * 0.3 - sirt * 0.5 + _gur(z * 0.5, 4) * 2.0, _gur(z * 0.31, 3) * 7.0, _gur(z * 0.4, 5) * 2.0)]
	var ac: float = du["acik"]
	var ay := []
	var ko := []
	var kol_ac := 27.0 - float(du["kol"])
	for i in 2:
		var f := 1.0 if i == 0 else -1.0
		ay.append([Vector3(f * (0.10 + ac * 0.005), 0.09, 0.015 * f * agir + (0.03 if i == 1 else -0.01)), Vector3(0, f * (7.0 + ac * 1.6), 0), Vector3(f * 0.16, 0, 1)])
		ko.append(_sarkan(i, 3.0 + _gur(z * 0.7, i + 6.0) * 2.0, du["dirsek"] + nefes * 0.8, kol_ac + nefes * 0.4, 0.32 + 0.06 * _gur(z * 0.6, i)))
	var yurur := eylem == "yuru" or (birinci and _hiz > 0.35)
	if yurur or (eylem in ["dur", "bak", "uzan"] and (_donus > 0.6 or _hiz > 0.25)):
		_yuru(d, kok, om, ay, ko, kol_ac)
		kok = om.pop_back()
	else:
		_faz = 0.12
	match eylem:
		"dur":
			if not yurur and _donus < 0.6:
				_ugras(z, om, ay, ko)
		"otur", "dik":
			kok = Vector3(agir * 0.01, -0.44, 0)
			om[0] = Vector3(-4, 0, -agir)
			var one := 13.0 if eylem == "dik" else 4.0 + sirt * 0.4
			om[1] = Vector3(one * 0.6 + nefes * 0.3, _gur(z * 0.3, 1) * 1.5, agir)
			om[2] = Vector3(one * 0.6 - nefes * 0.9, _gur(z * 0.27, 2) * 2.0, 0)
			om[4] = Vector3(17.0 if eylem == "dik" else 5.0 + du["bas"] * 0.7, _gur(z * 0.3, 3) * 5.0, _gur(z * 0.4, 5) * 2.0)
			for i in 2:
				var f := 1.0 if i == 0 else -1.0
				ay[i] = [Vector3(f * (0.125 + 0.012 * agir * f), 0.09, 0.45 - (0.05 if i == 1 else 0.0)), Vector3(0, f * 9.0, 0), Vector3(f * 0.22, 0.5, 1)]
				ko[i] = _el(Vector3(f * 0.13, 0.615, 0.235 + 0.02 * _gur(z * 0.5, i)), Vector3(-f * 0.12, -1, -0.1), Vector3(-f * 0.2, -0.22, 1), Vector3(f, 0.1, -0.8), 0.38)
			if eylem == "dik":
				_dik(z, om, ay, ko)
			else:
				_ugras(z, om, ay, ko)
		"saril":
			var s := sin(z * 0.8) * 1.5
			om[0] = Vector3(0, 0, s)
			om[1] = Vector3(4, 0, s)
			om[2] = Vector3(4, 0, 0)
			om[4] = Vector3(9, 14, 13)
			ko[0] = _el(Vector3(-0.02, 1.32 + 0.012 * sin(z * 2.1), 0.47), Vector3(0.1, 0, -1), Vector3(-1, 0.25, -0.1), Vector3(1, -0.35, 0.1), 0.25)
			ko[1] = _el(Vector3(0.02, 1.17, 0.47), Vector3(-0.1, 0, -1), Vector3(1, 0.1, -0.1), Vector3(-1, -0.45, 0.1), 0.25)
		"suruklen":
			kok = Vector3(0.05 * sin(z * 3.1), -0.20 + 0.03 * sin(z * 5.3), 0)
			om[0] = Vector3(14, 0, 6.0 * sin(z * 4.0))
			om[1] = Vector3(-14, 8.0 * sin(z * 3.3), 9.0 * sin(z * 4.0))
			om[2] = Vector3(-8, 0, 0)
			om[4] = Vector3(12 + 9.0 * sin(z * 5.1), 26.0 * sin(z * 3.0), 12.0 * sin(z * 2.3))
			for i in 2:
				var f := 1.0 if i == 0 else -1.0
				var tek := maxf(0.0, sin(z * 4.6 + i * PI))
				ay[i] = [Vector3(f * 0.12, 0.13 + 0.20 * tek, -0.46 + 0.34 * tek), Vector3(55 - 50 * tek, f * 10, 0), Vector3(f * 0.3, -0.2, 1)]
				ko[i] = _el(Vector3(f * 0.50, 1.20 + 0.05 * sin(z * 5.0 + f), 0.05), Vector3(0, -1, 0.2), Vector3(f, 0.5, 0.2), Vector3(f * 0.2, -1, -0.4), 0.9 + 0.5 * sin(z * 6.0 + i))
		"bak":
			om[2] = Vector3(-7, 0, 0)
			om[3] = Vector3(-10, 0, 0)
			om[4] = Vector3(-19 + nefes, _gur(z * 0.4, 3) * 9.0, 0)
			if get_index() % 3 == 0: # kimi elini gözüne siper eder
				ko[1] = _el(Vector3(-0.17, 1.72, 0.17), Vector3(0.1, -1, 0.2), Vector3(1, 0.12, 0.15), Vector3(-1, -0.5, 0.2), 0.12, true)
		"uzan":
			om[1] += Vector3(6, 4, 0)
			ko[1] = _el(Vector3(-0.13, 1.47 + 0.01 * sin(z * 2.0), 0.46), Vector3(0.5, 0, -0.1), Vector3(0.12, 0.2, 1), Vector3(-0.6, -1, -0.2), 0.22)
		"komut":
			var v := sin(z * 1.6)
			var w := sin(z * 1.6 + 0.7)
			om[1] = Vector3(-3, 7.0 * w, 0)
			om[2] = Vector3(-4, 6.0 * w, 0)
			om[4] = Vector3(-6, 9.0 * sin(z * 0.8), 0)
			ko[1] = _el(Vector3(-0.44, 1.62 + 0.18 * v, 0.24 + 0.08 * w), Vector3(0.25, -0.5, 1), Vector3(-0.3, 0.9, 0.35), Vector3(-0.6, -1, -0.2), 0.12)
			ko[0] = _el(Vector3(0.42, 1.36 - 0.14 * w, 0.30), Vector3(-0.2, 1, 0.1), Vector3(0.3, 0.2, 1), Vector3(0.7, -1, -0.3), 0.15)
	if ugras == "tabak": # iki elinde birer tabak
		for i in 2:
			var f := 1.0 if i == 0 else -1.0
			ko[i] = _el(Vector3(f * 0.17, 1.08, 0.36), Vector3(0, 1, 0), Vector3(-f * 0.1, 0.1, 1), Vector3(f * 0.6, -1, -0.4), 0.25)
	elif ugras == "koy": # masaya eğilir
		om[1].x += 16.0
		om[2].x += 12.0
		for i in 2:
			var f := 1.0 if i == 0 else -1.0
			ko[i] = _el(Vector3(f * 0.13, 0.83, 0.50), Vector3(-f, 0.2, 0), Vector3(0, -0.3, 1), Vector3(f, -0.2, -0.6), 0.35)
	if _konus > 0.01:
		var k := _konus
		om[4] += Vector3(3.0 * _gur(z * 6.3, 1), 5.0 * _gur(z * 2.3, 2), 4.0 * _gur(z * 3.1, 3)) * k
		om[2] += Vector3(1.6 * _gur(z * 2.6, 4), 2.5 * _gur(z * 1.4, 5), 0) * k
		if eylem != "dik":
			_jest_yap(ko, k)
	# bakış: göğüs, boyun ve baş paylaşır
	om[2] += Vector3(0, _bak.x * 0.14, 0)
	om[3] += Vector3(_bak.y * 0.3, _bak.x * 0.26, 0)
	om[4] += Vector3(_bak.y * 0.6, _bak.x * 0.55, -_bak.x * 0.06)
	om[4] += bas_ek
	return [kok, om, ay, ko]

## Yürüyüş: basan ayak yerde kalır, gövde kalçadan döner, kollar karşı bacakla gider.
func _yuru(d: float, kok: Vector3, om: Array, ay: Array, ko: Array, kol_ac: float) -> void:
	var v := _hiz
	var yerinde := v < 0.25
	var S := clampf(0.32 + 0.24 * v, 0.30, 0.92) if not yerinde else 0.05
	var bas := clampf(0.63 - 0.035 * v, 0.50, 0.63)
	var once := _faz
	_faz += d * (v / (S / bas) if not yerinde else 1.25)
	if int(_faz * 2.0) != int(once * 2.0):
		adim_atti.emit()
	_faz = fmod(_faz, 1.0)
	var g := clampf(v / 1.3, 0.0, 1.5) if not yerinde else 0.25
	var kosu := smoothstep(2.4, 3.6, v)
	for i in 2:
		var f := 1.0 if i == 0 else -1.0
		var p := fmod(_faz + 0.5 * i, 1.0)
		var y := 0.09
		var egim := 0.0
		var zz := 0.0
		if p < bas:
			var t := p / bas
			zz = S * (0.52 - t)
			egim = -17.0 * g * (1.0 - smoothstep(0.0, 0.16, t)) + 34.0 * minf(g, 1.1) * smoothstep(0.62, 1.0, t)
			y += 0.13 * sin(deg_to_rad(maxf(egim, 0.0))) + 0.05 * sin(deg_to_rad(maxf(-egim, 0.0)))
		else:
			var t := (p - bas) / (1.0 - bas)
			zz = S * (-0.48 + smoothstep(0.0, 1.0, t))
			egim = lerpf(34.0 * minf(g, 1.1), -17.0 * g, smoothstep(0.05, 0.8, t))
			y += 0.13 * sin(deg_to_rad(maxf(egim, 0.0))) + 0.05 * sin(deg_to_rad(maxf(-egim, 0.0))) + (0.045 + 0.05 * g + 0.10 * kosu) * sin(PI * t)
		ay[i] = [Vector3(f * (0.082 + 0.004 * float(_durus["acik"])), y, zz + 0.01), Vector3(egim, f * 6.0, 0), Vector3(f * 0.12, 0.1, 1)]
		# kol, bacağın yarım çevrim gerisinde ve biraz gecikmeli salınır
		var s := cos(TAU * (p + 0.5 - 0.04))
		var gen := (17.0 + 9.0 * kosu) * g
		ko[i] = _sarkan(i, 2.0 + gen * s, float(_durus["dirsek"]) + 7.0 * g + 11.0 * g * maxf(0.0, s) + 55.0 * kosu, kol_ac + 1.0, 0.42 + 0.5 * kosu)
	var a := TAU * _faz
	kok = Vector3(0.024 * sin(a + 0.2) * minf(g, 1.0), -0.026 - 0.018 * g - 0.015 * kosu + 0.017 * g * cos(2.0 * (a - TAU * 0.31)), 0)
	var don := cos(a) * minf(g, 1.2)
	var egil := (2.5 * g + 7.0 * kosu) * (0.0 if birinci else 1.0)
	var sirt: float = _durus["sirt"]
	om[0] = Vector3(egil * 0.3, -6.5 * don, -2.8 * sin(a + 0.3) * minf(g, 1.0))
	om[1] = Vector3(sirt * 0.5 + egil * 0.5, 4.5 * don, 1.8 * sin(a + 0.3) * minf(g, 1.0))
	om[2] = Vector3(sirt * 0.5 + egil * 0.4 + 0.8 * cos(2.0 * a), 7.0 * don, 0.8 * sin(a))
	om[3] = Vector3(float(_durus["bas"]) * 0.4 - sirt * 0.3, -2.5 * don, 0)
	om[4] = Vector3(float(_durus["bas"]) * 0.6 - sirt * 0.5 - egil * 0.9 + 1.2 * cos(2.0 * a + 0.5), -2.5 * don, -0.6 * sin(a))
	om.append(kok)

func _dik(z: float, om: Array, ay: Array, ko: Array) -> void:
	# kumaşı yavaşça iter, çabucak geri alır; arada iğneye eğilip bakar
	var t := fmod(z * 0.42 + float(get_index()) * 0.37, 1.0)
	var it := smoothstep(0.0, 0.8, t) - smoothstep(0.84, 1.0, t)
	var kalk := sin(PI * clampf((t - 0.82) / 0.18, 0.0, 1.0))
	var dikkat := smoothstep(0.55, 0.9, sin(z * 0.31))
	om[1].x += 6.0 + 5.0 * dikkat
	om[2].x += 6.0 + 4.0 * dikkat
	om[2].y += igne_x * -40.0
	om[4] = Vector3(20 + 8.0 * dikkat, igne_x * -30.0 + _gur(z * 0.5, 2) * 3.0, _gur(z * 0.3, 1) * 5.0)
	for i in 2:
		var f := 1.0 if i == 0 else -1.0
		ko[i] = _el(Vector3(igne_x + f * 0.105, 0.885 + 0.035 * kalk, 0.40 + 0.075 * it), Vector3(-f * 0.25, -1, 0.05), Vector3(-f * 0.45, -0.18, 1), Vector3(f, -0.35, -0.5), 0.30 + 0.2 * sin(z * 5.0 + i))
	var pedal := sin(z * 7.5)
	ay[1][1].x = 7.0 + 9.0 * pedal
	ay[1][0].y += 0.012 * maxf(0.0, pedal)

func _jest_yap(ko: Array, k: float) -> void:
	var otur := -0.44 if eylem in ["otur", "dik"] else 0.0
	var w := k * _zarf(_jest_t, _jest_sure, 0.45)
	var t := _jest_t
	var s := 0.02 * sin(t * 7.0)
	var sag: Array = ko[1]
	var sol: Array = ko[0]
	match _jest:
		0: # avucunu açar
			sag = _el(Vector3(-0.24, 1.20 + s, 0.33), Vector3(0.15, 1, 0.1), Vector3(-0.15, 0.1, 1), Vector3(-0.5, -1, -0.5), 0.18, true)
		1: # iki yana: ne bileyim
			sag = _el(Vector3(-0.36, 1.18 + s, 0.25), Vector3(0.1, 1, 0.25), Vector3(-0.6, 0.1, 0.8), Vector3(-0.4, -1, -0.5), 0.15, true)
			sol = _el(Vector3(0.36, 1.17 + s, 0.25), Vector3(-0.1, 1, 0.25), Vector3(0.6, 0.1, 0.8), Vector3(0.4, -1, -0.5), 0.15, true)
		2: # eli göğsünde
			sag = _el(Vector3(-0.10, 1.29, 0.215), Vector3(0.05, 0, -1), Vector3(1, 0.3, 0.05), Vector3(-1, -0.6, 0), 0.2, true)
		3: # parmağıyla gösterir gibi vurgular
			sag = _el(Vector3(-0.17, 1.30 + 0.05 * maxf(0.0, sin(t * 6.0)), 0.36), Vector3(0.6, -0.7, 0), Vector3(0.05, 0.45, 1), Vector3(-0.5, -1, -0.3), 0.75, true)
		4: # avucuna sayar
			sag = _el(Vector3(-0.07, 1.20 + 0.03 * absf(sin(t * 4.5)), 0.30), Vector3(0.2, -1, 0), Vector3(0.9, -0.2, 0.4), Vector3(-1, -0.5, -0.2), 0.6, true)
			sol = _el(Vector3(0.12, 1.11, 0.30), Vector3(-0.1, 1, 0), Vector3(-0.8, 0.05, 0.6), Vector3(1, -0.6, -0.2), 0.2, true)
		5: # elini savurur
			sag = _el(Vector3(-0.30 - 0.10 * sin(t * 3.0), 1.27, 0.27), Vector3(0.4, -0.4, 1), Vector3(-0.4, 0.6, 0.6), Vector3(-0.7, -1, -0.4), 0.2, true)
	ko[1] = _bag(ko[1], sag, w)
	ko[0] = _bag(ko[0], sol, w)

## Farklı uzaydaki iki el hedefini karıştırır (göğse bağlı olan _uygula_poz içinde çevrilir).
func _bag(a: Array, b: Array, w: float) -> Array:
	if w <= 0.001 or a == b:
		return a
	if a.size() > 3 and b.size() > 3 and a[5] == b[5]:
		return _kar(a, b, w)
	return [a, b, w]

## Herkesin kendine göre bir boş durma biçimi var.
func _ugras(z: float, om: Array, ay: Array, ko: Array) -> void:
	var sus := 1.0 - _konus
	match ugras:
		"karistir": # başındaki çorbayı karıştırır
			var a := z * 2.3
			ko[1] = _el(Vector3(-0.11 + 0.035 * cos(a), 2.0 + 0.012 * sin(a * 2.0), 0.03 + 0.045 * sin(a)), Vector3(-0.2, 0, -1), Vector3(1, 0, -0.2), Vector3(-1, 0.1, 0.35), 1.25)
			ko[0] = _bag(ko[0], _el(Vector3(0.30, 1.06, 0.33), Vector3(0, -1, 0), Vector3(-0.2, -0.1, 1), Vector3(1, -0.2, -0.6), 0.2), sus)
			om[4] = Vector3(-2 + 1.5 * sin(a), 1.5 * cos(a), 3)
		"kur": # başını kurar, saatine göre dikilir
			var t := fmod(z, 11.0)
			var k := _zarf(t, 3.6, 0.5)
			var cevir := sin(t * 7.0)
			ko[1] = _bag(_el(Vector3(-0.10, 1.00, -0.17), Vector3(0, 0, -1), Vector3(1, -0.25, 0), Vector3(-1, 0, -0.6), 0.7), _el(Vector3(-0.265, 1.63 + 0.012 * cevir, 0.04), Vector3(0.8, 0.5 * cevir, 0.3), Vector3(0.6, 0.6, 0.1 + 0.5 * cevir), Vector3(-1, -0.5, 0.2), 0.95), k)
			ko[0] = _el(Vector3(0.10, 0.98, -0.18), Vector3(0, 0, -1), Vector3(-1, -0.25, 0), Vector3(1, 0, -0.6), 0.6)
			om[4] += Vector3(0, 0, -5.0 * k + 1.5 * cevir * k)
			om[2] += Vector3(-4, 0, 0)
		"muhur": # başındaki çekmeceden kâğıt alır, mühürler
			var t := fmod(z, 7.0)
			var al := _zarf(t, 2.2, 0.5)
			var vur := smoothstep(3.0, 3.25, t) * (1.0 - smoothstep(3.32, 3.7, t)) + smoothstep(4.2, 4.4, t) * (1.0 - smoothstep(4.46, 4.9, t))
			ko[1] = _bag(_el(Vector3(-0.17, 1.30 - 0.115 * vur, 0.40), Vector3(1, 0, 0), Vector3(0.1, -0.1, 1), Vector3(-1, -0.3, -0.4), 1.2), ko[1], _konus)
			ko[0] = _bag(_bag(_el(Vector3(0.12, 1.19, 0.38), Vector3(0, -1, 0), Vector3(-0.35, -0.05, 1), Vector3(1, -0.3, -0.5), 0.2), _el(Vector3(0.14, 1.66, 0.24), Vector3(-0.2, 0, -1), Vector3(-0.6, 0.5, -0.2), Vector3(1, -0.6, 0.2), 0.6), al), ko[0], _konus)
			om[4] += Vector3(13.0 * (1.0 - al), 0, 0) * sus
			om[1].x += 5.0 + 4.0 * vur
		"mum": # alevini rüzgârdan korur
			var t := fmod(z, 9.0)
			var k := _zarf(t, 4.4, 0.4) * sus
			ko[0] = _bag(ko[0], _el(Vector3(0.12, 1.86, 0.10), Vector3(-1, 0, -0.3), Vector3(-0.15, 1, 0), Vector3(1, -0.7, 0.2), 0.45), k)
			om[4] += Vector3(0, 6.0 * k, -6.0 * k)
			ay[1][1].x = 9.0 * maxf(0.0, sin(z * 6.0)) * (1.0 - k)
		"atki": # atkısının ucuyla oynar, ayağını sürter
			var k := _zarf(fmod(z, 12.0), 7.0, 0.7) * sus
			for i in 2:
				var f := 1.0 if i == 0 else -1.0
				ko[i] = _bag(ko[i], _el(Vector3(f * 0.055, 1.24 + 0.02 * sin(z * 3.0 + i * 2.0), 0.27), Vector3(-f, 0, -0.4), Vector3(-f * 0.5, 0.55, 0.3), Vector3(f, -0.8, -0.1), 0.95), k)
			ay[1][0] += Vector3(0, 0, 0.05 * sin(z * 1.9)) * (1.0 - k)
			ay[1][1].x += 6.0 * maxf(0.0, sin(z * 1.9))
			om[4].x += 7.0 * k
		"diz": # dizlerini ovar, arada kafesin örtüsünü yoklar
			var t := fmod(z, 14.0)
			var k := _zarf(t, 3.0, 0.6) * sus
			for i in 2:
				ko[i][0].z += 0.05 * sin(z * 1.7 + i * 0.4) + 0.03
			ko[0] = _bag(ko[0], _el(Vector3(0.15, 1.30, 0.13), Vector3(-1, 0, -0.2), Vector3(-0.2, 1, 0), Vector3(1, -0.6, 0.3), 0.4), k)
			om[1].x += 7.0
			om[4] += Vector3(6.0, 0, 8.0 * k)
		"bekle": # sıra kâğıdını tutar, dizi seğirir
			for i in 2:
				var f := 1.0 if i == 0 else -1.0
				ko[i] = _el(Vector3(f * 0.055, 0.76 + 0.01 * _gur(z, i), 0.28), Vector3(-f, 0.3, -0.2), Vector3(-f * 0.55, 0.1, 0.8), Vector3(f, -0.4, -0.5), 0.8)
			ay[1][1].x = 11.0 + 9.0 * sin(z * 11.0) * smoothstep(-0.2, 0.4, sin(z * 0.5))
			om[1].x += 8.0
			om[4] += Vector3(8.0 - 24.0 * _zarf(fmod(z, 10.0), 2.4, 0.4), 0, 0)
		"gazete", "kitap": # okur, arada sayfa çevirir
			var a := 0.215 if ugras == "gazete" else 0.105
			var cv := _zarf(fmod(z + 3.0 * get_index(), 13.0), 1.3, 0.4) * sus
			for i in 2:
				var f := 1.0 if i == 0 else -1.0
				ko[i] = _el(Vector3(f * a - (0.16 * f * cv if i == 1 else 0.0), 0.90 + 0.004 * sin(z * 1.3), 0.385 + (0.05 * cv if i == 1 else 0.0)), Vector3(-f, 0.1, -0.1), Vector3(-f * 0.2, 0.75, 0.5), Vector3(f, -0.6, -0.4), 0.75)
			om[4] += Vector3(9.0 * sus, 6.0 * sin(z * 0.5) * sus, 0)
		"cay": # fincanı kaldırır, düşünür, vazgeçip gene içer
			var t := fmod(z + 2.3 * get_index(), 9.0)
			var k := _zarf(t, 2.8, 0.8) * sus
			ko[1] = _bag(_el(Vector3(-0.13, 0.80, 0.33), Vector3(1, 0, 0), Vector3(0.1, 0.1, 1), Vector3(-1, -0.4, -0.4), 0.95), _el(Vector3(-0.045, 1.17, 0.205), Vector3(1, 0, -0.1), Vector3(0.3, 0.5, 0.6), Vector3(-1, -0.7, 0), 0.95), k)
			om[4] += Vector3(-7.0 * k, 0, 0)
		"yemek": # çatal tabağa iner, başa çıkar
			var k := 0.5 - 0.5 * cos(z * 1.6 + get_index())
			k = k * k * sus
			ko[1] = _bag(_el(Vector3(-0.09, 0.82, 0.36), Vector3(0.6, -0.8, 0), Vector3(0.2, -0.4, 1), Vector3(-1, -0.3, -0.3), 0.9), _el(Vector3(-0.05, 1.18, 0.20), Vector3(0.8, 0.1, -0.4), Vector3(0.4, 0.6, -0.1), Vector3(-1, -0.6, 0), 0.9), k)
			ko[0] = _el(Vector3(0.17, 0.79, 0.33), Vector3(0, -1, 0), Vector3(-0.4, 0, 1), Vector3(1, -0.2, -0.4), 0.3)
			om[1].x += 5.0
			om[4] += Vector3(10.0 * (1.0 - k), 0, 0)
		"kase": # çorba içer; kaşığın yeri dışarıdan verilir
			var ta := _el(Vector3(-0.06, 0.87, 0.36), Vector3(0.6, -0.8, 0), Vector3(0.2, -0.4, 1), Vector3(-1, -0.3, -0.3), 0.9)
			var ba := _el(Vector3(-0.07, 1.20, 0.24), Vector3(0.8, 0.1, -0.4), Vector3(0.4, 0.6, -0.1), Vector3(-1, -0.6, 0), 0.9)
			var se := _el(Vector3(-0.27, 1.27, 0.27), Vector3(0.7, -0.3, -0.2), Vector3(0.3, 0.1, 0.6), Vector3(-1, -0.8, 0), 0.9)
			ko[1] = _bag(ta, ba, kasik) if kasik <= 1.0 else _bag(ba, se, kasik - 1.0)
			ko[0] = _el(Vector3(0.17, 0.81, 0.33), Vector3(0, -1, 0), Vector3(-0.4, 0, 1), Vector3(1, -0.2, -0.4), 0.3)
			om[1].x += 5.0
		"onde": # ellerini önünde bağlar
			ko[0] = _el(Vector3(0.045, 0.96, 0.21), Vector3(0, 0.2, -1), Vector3(-1, -0.45, 0.1), Vector3(1, 0, -0.5), 0.5, true)
			ko[1] = _el(Vector3(-0.045, 0.98, 0.245), Vector3(0, 0.2, -1), Vector3(1, -0.45, 0), Vector3(-1, 0, -0.5), 0.5, true)

func _uygula_poz(p: Array) -> void:
	var kok: Vector3 = p[0]
	var om: Array = p[1]
	var ay: Array = p[2]
	var ko: Array = p[3]
	var g := smoothstep(0.0, 1.0, _gecis)
	if g < 1.0:
		kok = (_once[0] as Vector3).lerp(kok, g)
		for i in 5:
			om[i] = (_once[1][i] as Vector3).lerp(om[i], g)
		for i in 2:
			for j in 3:
				ay[i][j] = (_once[2][i][j] as Vector3).lerp(ay[i][j], g)
			ay[i][0].y += 0.05 * sin(PI * g) * (1.0 if i == 0 else 0.3) # yer değiştirirken ayak kalkar
	# omurga
	var b := Basis.IDENTITY
	var y: Vector3 = _yer["kalca"] + kok
	iskelet.set_bone_pose_position(_ix["kalca"], y)
	var kalca_b := b
	var gogus_b := b
	var gogus_y := y
	var onceki: Vector3 = _yer["kalca"]
	for i in 5:
		var ad: String = ["kalca", "bel", "gogus", "boyun", "bas"][i]
		if i > 0:
			y += b * (_yer[ad] - onceki)
			onceki = _yer[ad]
		var yb := Basis.from_euler(om[i] * (PI / 180.0))
		b = b * yb
		iskelet.set_bone_pose_rotation(_ix[ad], yb.get_rotation_quaternion())
		if i == 0:
			kalca_b = b
		elif i == 2:
			gogus_b = b
			gogus_y = y
	# bacaklar
	for i in 2:
		var a: String = "sol" if i == 0 else "sag"
		var kal: Vector3 = _yer["kalca"] + kok + kalca_b * (_yer["ustbacak_" + a] - _yer["kalca"])
		var s: Array = _bac0[i]
		var r := _iki(kal, ay[i][0], ay[i][2], s[0], s[1])
		var q1: Basis = r[0] * s[2]
		var q2: Basis = r[1] * s[3]
		var qa := Basis.from_euler((ay[i][1] as Vector3) * (PI / 180.0))
		iskelet.set_bone_pose_rotation(_ix["ustbacak_" + a], (kalca_b.transposed() * q1).get_rotation_quaternion())
		iskelet.set_bone_pose_rotation(_ix["altbacak_" + a], (q1.transposed() * q2).get_rotation_quaternion())
		iskelet.set_bone_pose_rotation(_ix["ayak_" + a], (q2.transposed() * qa).get_rotation_quaternion())
	# kollar
	var son := []
	for i in 2:
		var a: String = "sol" if i == 0 else "sag"
		var f := 1.0 if i == 0 else -1.0
		var h := _cevir(ko[i], gogus_b, gogus_y)
		if g < 1.0:
			h = _kar(_once[3][i], h, g)
		if i == 1 and _uzan > 0.0:
			var m: Vector3 = iskelet.global_transform.affine_inverse() * _uzan_son
			var om_y: Vector3 = _yer["ustkol_sag"] + kok
			var yo := m - om_y
			yo = yo.normalized() * minf(yo.length() - 0.1, 0.47)
			h = _kar(h, _el(om_y + yo, Vector3(0.7, -0.7, 0), yo.normalized() + Vector3(0.1, 0.1, 0), Vector3(-0.8, -1, 0), 0.25), smoothstep(0.0, 1.0, _uzan))
		son.append(h)
		# omuz, yükselen kolla birlikte kalkar
		var kalk := clampf(((h[0] as Vector3).y - gogus_y.y - 0.12) / 0.5, 0.0, 1.0)
		var kb := Basis(Vector3.BACK, deg_to_rad((13.0 * kalk + 0.7 * sin(_zaman * 1.35)) * f))
		var kq := gogus_b * kb
		iskelet.set_bone_pose_rotation(_ix["kopru_" + a], kb.get_rotation_quaternion())
		var omuz: Vector3 = gogus_y + gogus_b * (_yer["kopru_" + a] - _yer["gogus"]) + kq * (_yer["ustkol_" + a] - _yer["kopru_" + a])
		var s: Array = _kol0[i]
		var r := _iki(omuz, h[0], h[3], s[0], s[1])
		var q1: Basis = r[0] * s[2]
		var q2: Basis = r[1] * s[3]
		var v: Vector3 = (r[1] as Basis).x
		# bileğin burkulmasını ön kolla paylaş
		var n0: Vector3 = q2 * s[6]
		var n1: Vector3 = (h[1] as Vector3)
		n1 = n1 - v * v.dot(n1)
		if n1.length_squared() > 0.001:
			q2 = Basis(v, clampf(n0.signed_angle_to(n1.normalized(), v), -2.2, 2.2) * 0.55) * q2
		var pr: Vector3 = (h[2] as Vector3).normalized()
		pr = v.slerp(pr, 0.85) if v.dot(pr) > -0.9 else v
		var qe := _cer(pr.normalized(), h[1]) * (s[4] as Basis)
		iskelet.set_bone_pose_rotation(_ix["ustkol_" + a], (kq.transposed() * q1).get_rotation_quaternion())
		iskelet.set_bone_pose_rotation(_ix["onkol_" + a], (q1.transposed() * q2).get_rotation_quaternion())
		iskelet.set_bone_pose_rotation(_ix["el_" + a], (q2.transposed() * qe).get_rotation_quaternion())
		if _ix.has("parmak1_" + a):
			var c: float = h[4]
			var e: Vector3 = s[5]
			iskelet.set_bone_pose_rotation(_ix["parmak1_" + a], Quaternion(e, c * 0.95 - 0.2))
			iskelet.set_bone_pose_rotation(_ix["parmak2_" + a], Quaternion(e, c * 1.15 - 0.15))
			iskelet.set_bone_pose_rotation(_ix["bas_" + a], Quaternion(e, c * 0.45))
	_simdi = [kok, om, ay, son]

## Ele bir eşya verir: y ekseni başparmak tarafı, köken avucun içi.
func eline_ver(yan: String, n: Node3D) -> void:
	var b := BoneAttachment3D.new()
	b.bone_name = "el_" + yan
	iskelet.add_child(b)
	var s: Array = _kol0[0 if yan == "sol" else 1]
	var a: Vector3 = (_yer["el_" + yan] - _yer["onkol_" + yan]).normalized()
	var on := (Vector3.BACK - a * a.z).normalized()
	n.transform = Transform3D(_cer(on, a) * Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)), a * 0.082 + (s[6] as Vector3) * 0.034)
	b.add_child(n)

func _cevir(h: Array, b: Basis, y: Vector3) -> Array:
	if h.size() == 3:
		return _kar(_cevir(h[0], b, y), _cevir(h[1], b, y), h[2])
	if not h[5]:
		return h
	return [y + b * ((h[0] as Vector3) - _yer["gogus"]), b * h[1], b * h[2], b * h[3], h[4], false]

## İki kemikli ters kinematik: [üst çerçeve, alt çerçeve]
func _iki(a: Vector3, t: Vector3, kutup: Vector3, l1: float, l2: float) -> Array:
	var y := t - a
	var u := clampf(y.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.998)
	var yo := y.normalized()
	var b := kutup - yo * kutup.dot(yo)
	b = b.normalized() if b.length_squared() > 0.0001 else yo.cross(Vector3.RIGHT).normalized()
	var c := clampf((l1 * l1 + u * u - l2 * l2) / (2.0 * l1 * u), -1.0, 1.0)
	var ust := yo * c + b * sqrt(1.0 - c * c)
	var alt := ((yo * u - ust * l1) / l2).normalized()
	var h := b.cross(yo)
	return [_cer(ust, h), _cer(alt, h)]
