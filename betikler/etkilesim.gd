class_name Etkilesim
extends StaticBody3D
## Bakılıp E ile kullanılan şey. Metni ve etkisi veri/bolum1.json içindeki düğümdedir.

var dugum := ""
var etiket := ""
var eylem := "İncele"
var kosul: Variant = null
var kisi: Kisi
var egil_yer: Variant = null     ## bakarken başın gideceği yer
var egil_hedef := Vector3.ZERO
var okunur := false              ## üstünde yazı var: söz bitse de oyuncu kıpırdayana kadar göz orada kalır
var yap := Callable()            ## varsa konuşma yerine bu çalışır (gerçekçi dairedeki eşyalar)

func _init(d := "", ad := "", boy := Vector3.ONE, ey := "İncele") -> void:
	dugum = d
	etiket = ad
	eylem = ey
	collision_layer = 2
	collision_mask = 0
	var s := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = boy
	s.shape = b
	add_child(s)

func _physics_process(_d: float) -> void:
	collision_layer = 2 if acik() else 0 # üst üste duran iki etkileşimden yalnız açık olanı yakalansın

## Kullanınca oyuncu o noktaya eğilip bakar.
func egil(yer: Vector3, hedef: Vector3) -> void:
	egil_yer = yer
	egil_hedef = hedef

## Koşul: null her zaman açık, "" hep kapalı ("!" kapalı değildir, "bayrak yok" demektir).
func acik() -> bool:
	return is_visible_in_tree() and Oyun.kosul(kosul)

func kullan() -> void:
	if yap.is_valid():
		yap.call()
		return
	Arayuz.diyalog(dugum, kisi if kisi else self)
