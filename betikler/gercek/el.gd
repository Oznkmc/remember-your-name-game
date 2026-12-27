class_name GercekEl
extends Node3D
## Deniz'in gerçekçi eli (araclar/gercek_el.py). Bilek sıfırda, parmaklar -z, avuç aşağı. sol=true aynada çevirir.

static var bilgi: Dictionary = {}
var sol := false
var _m: MeshInstance3D
var _agir := {"sigara": 0.0, "tut": 0.0, "kavra": 0.0, "uzat": 0.0, "tus": 0.0, "bas1": 0.0, "bas2": 0.0, "bas3": 0.0, "bas4": 0.0, "bas5": 0.0}
var poz := "dur"
var bas := 0       ## daktiloda basan parmak
var hiz := 9.0

static var hepsi: Array[GercekEl] = []
var gomlek: Node3D
var kolluk: Node3D            ## elin kendi ceket kolu; beden kola yetişemezse görünür

func _enter_tree() -> void: hepsi.append(self)
func _exit_tree() -> void: hepsi.erase(self)

func _init(solak := false) -> void:
	sol = solak
	if bilgi.is_empty():
		bilgi = JSON.parse_string(FileAccess.get_file_as_string("res://modeller/deniz/el.json"))
	var n: Node3D = (load("res://modeller/deniz/el.glb") as PackedScene).instantiate()
	n.scale.x = -1.0 if sol else 1.0
	add_child(n)
	var pal := {}
	var s := KarakterDeposu.secim("deniz")
	for p: Dictionary in KarakterDeposu.karakter("deniz")["paletler"]:
		if p["id"] == s["palet"] or pal.is_empty():
			pal = p
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var z := StandardMaterial3D.new()
		match String(m.name):
			"El":
				_m = m
				var t := Color(pal["deri"])
				z.albedo_texture = load("res://gorsel/deniz_el.png")
				z.albedo_color = Color(minf(t.r / 0.80, 1.0), minf(t.g / 0.63, 1.0), minf(t.b / 0.53, 1.0))
				z.roughness = 0.58
				z.metallic_specular = 0.4
			"Gomlek":
				z.albedo_color = Color(pal["ic"])
				z.roughness = 0.95
			_:
				var deri: bool = s["kiyafet"] == "ceket"
				z.albedo_color = Color(pal["dis"]).lerp(Color.WHITE, 0.10)
				z.roughness = 0.52 if deri else 1.0
				z.normal_enabled = true
				z.normal_scale = 0.35 if deri else 0.9
				z.normal_texture = load("res://varliklar/polyhaven/%s/textures/%s_nor_gl_1k.jpg" % ["poly_wool_herringbone", "poly_wool_herringbone"])
				z.uv1_triplanar = true
				z.uv1_scale = Vector3.ONE * (9.0 if deri else 5.0)
		z.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.material_override = z
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.gi_mode = GeometryInstance3D.GI_MODE_STATIC
		m.extra_cull_margin = 0.3
	kolluk = n.find_child("Ceket", true, false)
	gomlek = n.find_child("Gomlek", true, false)
	visible = false

func nokta(ad: String, i := -1) -> Vector3:
	var a: Array = bilgi[ad] if i < 0 else bilgi[ad][i]
	return Vector3(a[0] * (-1.0 if sol else 1.0), a[1], a[2])

func _process(d: float) -> void:
	if not visible:
		return
	for k: String in _agir:
		var h := 1.0 if (k == poz and bas == 0) or (bas > 0 and k == "bas%d" % bas) else 0.0
		if _agir[k] != h:
			_agir[k] = move_toward(_agir[k], h, d * (26.0 if poz == "tus" else hiz))
			_m.set("blend_shapes/" + k, _agir[k])

## Pozu beklemeden alır.
func hemen(p: String) -> void:
	poz = p
	for k: String in _agir:
		_agir[k] = 1.0 if k == p else 0.0
		_m.set("blend_shapes/" + k, _agir[k])
