class_name HaritaCizim
extends Control
## Kül Şehri'nin dikey kesiti: kubbe, beş kat ve taşıyıcı boru.

const KATLAR := ["Çatı Mahallesi", "Arşiv Kulesi", "Orta Kat", "Liman", "Dip"]
const RENK := ["5a6070", "50535f", "4a4744", "39464a", "2a2024"]

static func kat_y(i: int) -> float:
	return 150.0 + i * 148.0

func _draw() -> void:
	var o := Vector2(size.x * 0.5, 720)
	var r := RandomNumberGenerator.new()
	r.seed = 12
	draw_circle(o, 690, Color("16171d"))
	draw_rect(Rect2(0, 860, size.x, 80), Color("0b0b0f"))
	for i in 5:
		var y := kat_y(i)
		var yari := sqrt(maxf(0.0, 690.0 * 690.0 - pow(720.0 - (y + 110.0), 2))) if i < 4 else 560.0
		var x := o.x - yari + 16
		while x < o.x + yari - 40:
			var w := r.randf_range(22, 64)
			var h := r.randf_range(24, 92) * (1.15 if i in [1, 2] else 0.85)
			draw_rect(Rect2(x, y + 112 - h, w, h), Color(RENK[i]).darkened(r.randf_range(0, 0.3)))
			for p in int(h / 18):
				if r.randf() < 0.3:
					draw_rect(Rect2(x + r.randf_range(4, w - 8), y + 118 - h + p * 18, 5, 7), Color("d9a45a", 0.8) if i != 4 else Color("a5402c", 0.8))
			x += w + r.randf_range(2, 9)
		draw_rect(Rect2(o.x - yari, y + 110, yari * 2, 7), Color("0a0a0d"))
	draw_rect(Rect2(o.x - 9, 60, 18, 800), Color("0d0d12"))
	draw_arc(o, 690, PI, TAU, 96, Color("c9c2b2", 0.55), 4.0, true)
	for i in 9:
		var a := PI + PI * (i + 0.5) / 9.0
		draw_line(o + Vector2.from_angle(a) * 690, o + Vector2.from_angle(a) * 660, Color("c9c2b2", 0.4), 3.0)
	for i in 160:
		draw_circle(Vector2(r.randf_range(0, size.x), r.randf_range(0, 860)), r.randf_range(0.8, 2.4), Color(0.75, 0.75, 0.78, 0.35))
