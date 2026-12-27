class_name Pul
extends Control
## Konuşanın pulu: tırtıklı kenar, kafasının çizimi, üstünde posta damgası.

const MUREKKEP := Color("2a2430")
const KREM := Color("e6dcc4")
var resim := ""
var zemin := Color.GRAY
var deger := ""
var konusuyor := false
var ruh := "sakin"
var _t := 0.0

func _init() -> void:
	size = Vector2(108, 132)
	pivot_offset = size * 0.5
	rotation_degrees = -3.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func kur(r: String, z: Color, d: String, h := "sakin") -> void:
	resim = r
	ruh = h
	zemin = z.lerp({"kizgin": Color("a8321f"), "urkek": Color("6f8791"), "kirgin": Color("4a4a58"), "yumusak": Color("e0b064")}.get(h, z), 0.62)
	deger = d
	queue_redraw()

func _process(d: float) -> void:
	if konusuyor and is_visible_in_tree():
		_t += d
		queue_redraw()

func _tirtik(kaydir := Vector2.ZERO) -> PackedVector2Array:
	var n := PackedVector2Array()
	var kose := [Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]
	for i in 4:
		var a: Vector2 = kose[i]
		var b: Vector2 = kose[(i + 1) % 4]
		var yon := (b - a).normalized()
		var ic := Vector2(-yon.y, yon.x)
		var adet := 9 if i % 2 == 0 else 11
		for k in adet:
			var o := a.lerp(b, (k + 0.5) / adet)
			for q in 5:
				var u := PI * q / 4.0
				n.append(o - yon * cos(u) * 3.6 + ic * sin(u) * 3.6 + kaydir)
	return n

func _sekil(n: Array, dolgu: Color, kal := 3.0) -> void:
	var p := PackedVector2Array(n)
	if dolgu.a > 0.0:
		draw_colored_polygon(p, dolgu)
	p.append(p[0])
	draw_polyline(p, MUREKKEP, kal, true)

func _yuvarlak(o: Vector2, rx: float, ry: float, dolgu: Color, kal := 3.0) -> void:
	var n := []
	for i in 32:
		n.append(o + Vector2(cos(TAU * i / 32.0) * rx, sin(TAU * i / 32.0) * ry))
	_sekil(n, dolgu, kal)

func _hat(n: Array, kal := 3.0, renk := MUREKKEP) -> void:
	draw_polyline(PackedVector2Array(n), renk, kal, true)

func _draw() -> void:
	draw_colored_polygon(_tirtik(Vector2(2, 4)), Color(0, 0, 0, 0.30))
	var t := _tirtik()
	draw_colored_polygon(t, KREM)
	t.append(t[0])
	draw_polyline(t, Color(MUREKKEP, 0.55), 1.2, true)
	draw_rect(Rect2(10, 10, size.x - 20, size.y - 20), zemin)
	for i in 9: # tarama çizgileri
		draw_line(Vector2(10, 24 + i * 11), Vector2(size.x - 10, 18 + i * 11), Color(MUREKKEP, 0.09), 2.0, true)
	draw_rect(Rect2(10, 10, size.x - 20, size.y - 20), MUREKKEP, false, 2.0, true)
	var oyna := Vector2(sin(_t * 9.0) * 0.8, -absf(sin(_t * 13.0)) * 3.0) if konusuyor else Vector2.ZERO
	draw_set_transform(Vector2(size.x * 0.5, size.y * 0.5 - 2) + oyna, sin(_t * 6.0) * 0.035 if konusuyor else 0.0)
	_kafa()
	match ruh: # ruh hâli başın çevresine mürekkeple işlenir
		"kizgin":
			for i in 5:
				var y := Vector2.from_angle(-PI * 0.5 + (i - 2) * 0.42)
				_hat([y * 41, y * 48], 4.0, Color("5a1009"))
		"urkek":
			for x: float in [-38.0, 38.0]:
				_hat([Vector2(x, -18), Vector2(x + 3, -10), Vector2(x - 3, -2), Vector2(x + 3, 6), Vector2(x, 14)], 2.6)
		"kirgin":
			for i in 5:
				_hat([Vector2(-30 + i * 15, -50), Vector2(-33 + i * 15, -41)], 2.6)
		"yumusak":
			draw_arc(Vector2.ZERO, 43, -2.6, -0.55, 20, KREM, 3.0, true)
	draw_set_transform(Vector2.ZERO)
	draw_string(get_theme_default_font(), Vector2(16, size.y - 16), deger, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, MUREKKEP)
	# damga
	var o := Vector2(size.x - 6, 24)
	var dm := Color(0.50, 0.13, 0.10, 0.62)
	for r: float in [23.0, 17.0]:
		draw_arc(o, r, 0.3, 5.9, 30, dm, 2.0, true)
	for i in 3:
		var dalga := []
		for k in 13:
			dalga.append(o + Vector2(-13 + k * 2.2, -6 + i * 6 + sin(k * 1.1) * 1.6))
		_hat(dalga, 1.8, dm)

func _kafa() -> void:
	match resim:
		"kese":
			_sekil([Vector2(-26, 34), Vector2(-28, -26), Vector2(-20, -33), Vector2(-13, -26), Vector2(-6, -33), Vector2(1, -26), Vector2(8, -33), Vector2(15, -26), Vector2(22, -33), Vector2(28, -26), Vector2(26, 34)], Color("c9a878"))
			for x: float in [-11.0, 11.0]:
				_yuvarlak(Vector2(x, -4), 4.5, 5.5, MUREKKEP, 1.0)
			_hat([Vector2(-12, 13), Vector2(-5, 19), Vector2(5, 19), Vector2(12, 12)], 3.0, Color("a3302a"))
		"kafes":
			var u := []
			for i in 13:
				u.append(Vector2(-cos(PI * i / 12.0) * 26, -8 - sin(PI * i / 12.0) * 27))
			u.append_array([Vector2(26, 30), Vector2(-26, 30)])
			_sekil(u, Color(KREM, 0.45))
			for x: float in [-13.0, 0.0, 13.0]:
				_hat([Vector2(x, 30), Vector2(x, -8), Vector2(x * 0.5, -28), Vector2(0, -35)], 2.2)
			_hat([Vector2(-26, -8), Vector2(26, -8)], 2.2)
			_yuvarlak(Vector2(0, -39), 4, 4, Color.TRANSPARENT, 2.4)
			_hat([Vector2(-30, 31), Vector2(30, 31)], 5.0)
		"saat":
			for x: float in [-17.0, 17.0]:
				_yuvarlak(Vector2(x, -28), 9, 7, Color("a07f3c"), 2.6)
				_hat([Vector2(x, 24), Vector2(x * 1.35, 35)], 4.0)
			_yuvarlak(Vector2(0, 0), 29, 29, KREM, 4.0)
			for i in 12:
				var y := Vector2(sin(TAU * i / 12.0), -cos(TAU * i / 12.0))
				_hat([y * 25, y * (19 if i % 3 == 0 else 22)], 2.0)
			_hat([Vector2.ZERO, Vector2(16, 0)], 4.0)
			_hat([Vector2.ZERO, Vector2(0, -20)], 2.6)
		"dolap":
			_sekil([Vector2(-24, -35), Vector2(24, -35), Vector2(24, 35), Vector2(-24, 35)], Color("7d8c80"))
			for i in 3:
				var y := -29.0 + i * 21.0
				var kay := 4.0 if i == 1 else 0.0
				_sekil([Vector2(-19 - kay, y), Vector2(19 + kay, y), Vector2(19 + kay, y + 17), Vector2(-19 - kay, y + 17)], Color("93a294"), 2.2)
				_hat([Vector2(-6, y + 11), Vector2(6, y + 11)], 3.4)
				draw_rect(Rect2(-6, y + 3, 12, 5), KREM)
		"porselen":
			var n := []
			for i in 32:
				var a := TAU * i / 32.0
				n.append(Vector2(cos(a) * (25 - 6 * maxf(sin(a), 0.0)), sin(a) * 34))
			_sekil(n, Color("f1efe8"))
			for x: float in [-10.0, 10.0]:
				_hat([Vector2(x - 6, -4), Vector2(x - 2, -1), Vector2(x + 2, -1), Vector2(x + 6, -4)], 2.6)
			_hat([Vector2(-4, 17), Vector2(4, 17)], 3.0, Color("a3524a"))
			_hat([Vector2(9, -32), Vector2(5, -22), Vector2(12, -16), Vector2(8, -9)], 1.8)
		"kazan":
			for x: float in [-10.0, 2.0, 14.0]:
				_hat([Vector2(x, -20), Vector2(x - 4, -26), Vector2(x + 2, -31), Vector2(x - 2, -38)], 2.4)
			_sekil([Vector2(-26, -12), Vector2(26, -12), Vector2(23, 26), Vector2(15, 33), Vector2(-15, 33), Vector2(-23, 26)], Color("8a8f92"))
			_hat([Vector2(-31, -13), Vector2(31, -13)], 5.0)
			for s: float in [-1.0, 1.0]:
				_hat([Vector2(25 * s, 0), Vector2(33 * s, 2), Vector2(33 * s, 10), Vector2(24 * s, 12)], 3.0)
				_yuvarlak(Vector2(9 * s, 6), 3.4, 3.4, MUREKKEP, 1.0)
			_hat([Vector2(-7, 19), Vector2(7, 19)], 3.0)
		"mum":
			_sekil([Vector2(-14, -6), Vector2(-7, -10), Vector2(8, -9), Vector2(14, -5), Vector2(14, 35), Vector2(-14, 35)], KREM)
			_hat([Vector2(-14, 2), Vector2(-9, 14), Vector2(-6, 3), Vector2(0, 8), Vector2(4, 0)], 2.4)
			_sekil([Vector2(0, -40), Vector2(8, -25), Vector2(6, -16), Vector2(0, -12), Vector2(-6, -16), Vector2(-8, -25)], Color("ffb347"))
		"telefon":
			_sekil([Vector2(-30, -22), Vector2(-14, -32), Vector2(-8, -20), Vector2(-16, -12), Vector2(12, 14), Vector2(20, 6), Vector2(31, 14), Vector2(21, 29), Vector2(6, 27), Vector2(-27, -5)], Color("3f3a45"))
			var kv := []
			for i in 24:
				kv.append(Vector2(-22 + i * 1.6, 34 + sin(i * 1.7) * 4.0))
			_hat(kv, 2.0)
		"kilit":
			var y := []
			for i in 13:
				y.append(Vector2(-cos(PI * i / 12.0) * 16, -10 - sin(PI * i / 12.0) * 24))
			_hat([Vector2(-16, 2)] + y + [Vector2(16, 2)], 8.0)
			_sekil([Vector2(-27, -4), Vector2(27, -4), Vector2(27, 34), Vector2(-27, 34)], Color("b09a5c"))
			_yuvarlak(Vector2(0, 11), 6, 6, MUREKKEP, 1.0)
			_sekil([Vector2(-3, 13), Vector2(3, 13), Vector2(5, 26), Vector2(-5, 26)], MUREKKEP, 1.0)
		"yazarkasa":
			_sekil([Vector2(-22, -14), Vector2(20, -20), Vector2(28, 12), Vector2(-28, 12)], Color("a85a48"))
			_sekil([Vector2(-30, 12), Vector2(30, 12), Vector2(30, 32), Vector2(-30, 32)], Color("7a3b2e"))
			_sekil([Vector2(-18, -38), Vector2(18, -38), Vector2(18, -20), Vector2(-18, -20)], KREM)
			for i in 6:
				_yuvarlak(Vector2(-14 + (i % 3) * 14, -6 + (i / 3) * 11), 4, 3.4, KREM, 1.6)
			_hat([Vector2(-12, 22), Vector2(12, 22)], 3.0, KREM)
		"semsiye":
			_sekil([Vector2(-34, 2), Vector2(-24, -20), Vector2(0, -34), Vector2(24, -20), Vector2(34, 2), Vector2(22, -4), Vector2(11, 2), Vector2(0, -4), Vector2(-11, 2), Vector2(-22, -4)], Color("4a5c74"))
			_hat([Vector2(0, -4), Vector2(0, 28), Vector2(4, 34), Vector2(11, 32), Vector2(12, 26)], 3.4)
			_hat([Vector2(0, -34), Vector2(0, -41)], 3.0)
		"saksi":
			for x: float in [-1.0, 0.0, 1.0]:
				_hat([Vector2(0, 2), Vector2(x * 12, -18), Vector2(x * 22, -30)], 2.6)
				_yuvarlak(Vector2(x * 22, -30), 9, 6, Color("6f9a55"), 2.0)
			_sekil([Vector2(-24, 2), Vector2(24, 2), Vector2(16, 34), Vector2(-16, 34)], Color("b5644a"))
			_hat([Vector2(-27, 3), Vector2(27, 3)], 5.0)
			for x: float in [-7.0, 7.0]:
				_yuvarlak(Vector2(x, 15), 2.6, 2.6, MUREKKEP, 1.0)
		"gramofon":
			_sekil([Vector2(-34, -30), Vector2(18, -38), Vector2(33, -10), Vector2(4, 4), Vector2(-6, 14), Vector2(-12, 10), Vector2(-8, -4)], Color("c79a48"))
			_sekil([Vector2(-22, 14), Vector2(22, 14), Vector2(26, 33), Vector2(-26, 33)], Color("5a3424"))
			_hat([Vector2(-24, 12), Vector2(24, 12)], 4.0)
		"yastik":
			_sekil([Vector2(-32, -20), Vector2(0, -14), Vector2(32, -20), Vector2(27, 4), Vector2(32, 26), Vector2(0, 21), Vector2(-32, 26), Vector2(-27, 4)], KREM)
			for x: float in [-11.0, 11.0]:
				_hat([Vector2(x - 6, 1), Vector2(x, 4), Vector2(x + 6, 1)], 2.6)
			draw_string(get_theme_default_font(), Vector2(12, -22), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, MUREKKEP)
		"caydanlik":
			_sekil([Vector2(18, 4), Vector2(36, -14), Vector2(38, -9), Vector2(22, 22)], Color("c4584a"))
			_yuvarlak(Vector2(0, 10), 25, 21, Color("c4584a"), 3.0)
			_hat([Vector2(-22, -2), Vector2(-20, -26), Vector2(14, -28), Vector2(18, -4)], 3.4)
			_yuvarlak(Vector2(0, -13), 5, 4, MUREKKEP, 1.0)
		"kitap":
			for x: float in [-1.0, 1.0]:
				_sekil([Vector2(0, -20), Vector2(x * 32, -28), Vector2(x * 32, 20), Vector2(0, 29)], KREM)
				for i in 3:
					_hat([Vector2(x * 7, -9 + i * 11), Vector2(x * 25, -14 + i * 11)], 2.0)
			_hat([Vector2(0, -20), Vector2(0, 29)], 3.0)
		"valiz":
			_hat([Vector2(-10, -16), Vector2(-10, -27), Vector2(10, -27), Vector2(10, -16)], 4.0)
			_sekil([Vector2(-32, -16), Vector2(32, -16), Vector2(32, 28), Vector2(-32, 28)], Color("9a6f48"))
			for x: float in [-17.0, 17.0]:
				_hat([Vector2(x, -16), Vector2(x, 28)], 5.0)
			_hat([Vector2(-32, -3), Vector2(32, -3)], 2.0)
		"soba":
			_hat([Vector2(6, -16), Vector2(6, -40)], 8.0)
			_sekil([Vector2(-22, -16), Vector2(22, -16), Vector2(22, 30), Vector2(-22, 30)], Color("5a5c64"))
			_sekil([Vector2(-13, 6), Vector2(13, 6), Vector2(13, 22), Vector2(-13, 22)], Color("ff9a4a"))
			for x: float in [-8.0, 8.0]:
				_yuvarlak(Vector2(x, -4), 4, 4, Color("ff9a4a"), 2.0)
		"takunya": # iki takunya, üstünde damla
			for x: float in [-14.0, 14.0]:
				_sekil([Vector2(x - 9, -24), Vector2(x + 7, -26), Vector2(x + 11, -8), Vector2(x + 7, 30), Vector2(x - 8, 30), Vector2(x - 11, -4)], Color("a57a4e"))
				_sekil([Vector2(x - 12, -10), Vector2(x + 12, -12), Vector2(x + 11, 3), Vector2(x - 12, 5)], Color("54382a"), 2.5)
				_hat([Vector2(x - 4, 12), Vector2(x - 3, 25)], 2.0)
			_yuvarlak(Vector2(0, -34), 4, 6, Color("8fc0c8"), 2.0)
		"kapi", "kapi11", "kapi12", "kapi13":
			_sekil([Vector2(-20, -36), Vector2(20, -36), Vector2(20, 34), Vector2(-20, 34)], Color("7a5a40"))
			_sekil([Vector2(-13, -28), Vector2(13, -28), Vector2(13, -4), Vector2(-13, -4)], Color("8f6d50"), 2.0)
			_sekil([Vector2(-13, 3), Vector2(13, 3), Vector2(13, 28), Vector2(-13, 28)], Color("8f6d50"), 2.0)
			_yuvarlak(Vector2(14, 0), 3, 3, MUREKKEP, 1.0)
		_: # büyüteç
			_hat([Vector2(13, 13), Vector2(31, 33)], 9.0)
			_yuvarlak(Vector2(-5, -7), 24, 24, Color("a9c0c4"), 5.0)
			_hat([Vector2(-19, -10), Vector2(-14, -19), Vector2(-7, -23)], 3.0, KREM)
