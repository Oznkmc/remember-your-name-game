class_name Kagit
extends Control
## Yazının altına serilen kâğıt. Sahibinin arkasında durur, onunla birlikte boyutlanır.

const GOLGE := preload("res://golgelendirici/kagit.gdshader")
const GURULTU := preload("res://gorsel/gurultu.png")
const PAY := 24.0
static var _beyaz: ImageTexture

var tasiyan := Node2D.new()     ## kapsayıcılar yerini değiştirmesin diye arada durur
var m := ShaderMaterial.new()

static func ser(sahip: Control, ayar := {}) -> Kagit:
	var k := Kagit.new()
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.m.shader = GOLGE
	k.material = k.m
	k.m.set_shader_parameter("gurultu", GURULTU)
	k.m.set_shader_parameter("pay", PAY)
	k.tasiyan.show_behind_parent = true
	sahip.add_child(k.tasiyan)
	k.tasiyan.add_child(k)
	k.ayarla(ayar)
	sahip.resized.connect(k._sig.bind(sahip))
	k._sig(sahip)
	return k

func ayarla(a: Dictionary) -> void:
	for n: String in a:
		m.set_shader_parameter(n, a[n])

func _sig(sahip: Control) -> void:
	position = -Vector2(PAY, PAY)
	size = sahip.size + Vector2(PAY, PAY) * 2.0
	m.set_shader_parameter("olcu", size)
	queue_redraw()

func _draw() -> void:
	if _beyaz == null:
		var i := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		i.fill(Color.WHITE)
		_beyaz = ImageTexture.create_from_image(i)
	draw_texture_rect(_beyaz, Rect2(Vector2.ZERO, size), false)
