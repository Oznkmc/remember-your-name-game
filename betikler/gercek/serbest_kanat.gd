class_name SerbestKanat
extends Node
## Oyuncunun bakışına ve adımına karışmadan açılıp kapanan kapı kanadı.
## Yolunda durana dokunmaz: usulca kenara iter, hâlâ değiyorsa bekler.

signal bitti
const PAY := 0.30             ## oyuncunun yarıçapı ile kanadın yarı kalınlığı
var o: Oyuncu
var kanat: Node3D
var acik_aci := 86.0
var yon := 1.0                ## açılırken dönüş yönü
var uc := 1.0                 ## kanat menteşeden yerel x'te bu yana uzanır
var ic := 1.0                 ## açıldığı oda dünyada +z'de mi, -z'de mi
var hedef := 0.0
var oynuyor := false
var _aci := 0.0
var _hiz := 0.0

func acik() -> bool:
	return hedef > 1.0

func cevir(ac: bool) -> void:
	hedef = acik_aci if ac else 0.0
	_aci = absf(kanat.rotation_degrees.y)
	oynuyor = true

func hemen_kapat() -> void:
	hedef = 0.0
	_hiz = 0.0
	oynuyor = false
	kanat.rotation_degrees.y = 0.0

## Kapı düzleminden odanın içine doğru uzaklık.
func _derin() -> float:
	return (o.global_position.z - kanat.global_position.z) * ic

## Kanat bu açıdayken oyuncuya olan boşluk.
func bosluk(aci: float) -> float:
	var v := (kanat.get_parent() as Node3D).global_basis * (Basis(Vector3.UP, deg_to_rad(aci * yon)) * Vector3(uc, 0, 0))
	var m := Vector2(kanat.global_position.x, kanat.global_position.z)
	var p := Vector2(o.global_position.x, o.global_position.z)
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, m, m + Vector2(v.x, v.z))) - PAY

func _physics_process(dt: float) -> void:
	if not oynuyor:
		return
	var kapanir := hedef < 1.0
	var v := (kanat.get_parent() as Node3D).global_basis * Vector3(uc * 0.5, 0, 0)
	if kapanir and _aci > 70.0 and _derin() > -0.30 and _derin() < 0.40 and absf(o.global_position.x - kanat.global_position.x - v.x) < 0.5:
		# eşiğin içinde: kapı kıpırdamadan önce bulunduğu tarafa çekilir
		o.move_and_collide(Vector3(0, 0, 1.25 * dt * ic * (1.0 if _derin() > -0.05 else -1.0)))
		_hiz = 0.0
		return
	_hiz = move_toward(_hiz, clampf(absf(hedef - _aci) * 3.5, 14.0, 92.0), 260.0 * dt)
	var yeni := move_toward(_aci, hedef, _hiz * dt)
	if minf(bosluk(yeni), bosluk(move_toward(_aci, hedef, 16.0))) < 0.02 and not o.oturuyor:
		var it := o.global_position - kanat.global_position
		it.y = 0.0
		if _derin() < 0.38: # kanatla boşluk arasında kalan ancak öteki yana çıkabilir
			it = Vector3(0, 0, -ic if kapanir else ic)
		o.move_and_collide(it.normalized() * 1.25 * dt)
	if bosluk(yeni) < 0.0:
		_hiz = 0.0
		return
	_aci = yeni
	kanat.rotation_degrees.y = _aci * yon
	if is_equal_approx(_aci, hedef):
		oynuyor = false
		_hiz = 0.0
		bitti.emit()
