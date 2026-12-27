class_name KapiGec
extends RefCounted
## Sınamalar için: daire kapısını oyuncu gibi E ile açar, eşikten yürür, ardından kapatır.

static func _bekle(k: DaireKoridor, kosul: Callable, sure := 12.0) -> bool:
	var t := 0.0
	while not kosul.call():
		await k.get_tree().process_frame
		t += k.get_process_delta_time()
		if t > sure:
			return false
	return true

static func _yuru(k: DaireKoridor, h: Vector3) -> void:
	var o := k.d.oyuncu
	o.yonel(rad_to_deg(atan2(-(h.x - o.position.x), -(h.z - o.position.z))))
	Input.action_press("ileri")
	await _bekle(k, func() -> bool:
		o.yonel(rad_to_deg(atan2(-(h.x - o.position.x), -(h.z - o.position.z))))
		return Vector2(h.x - o.position.x, h.z - o.position.z).length() < 0.15, 8.0)
	Input.action_release("ileri")

static func _kapi(k: DaireKoridor, ac: bool) -> void:
	if k.ev.acik() != ac:
		k.kapi()
	await _bekle(k, func() -> bool: return not k.ev.oynuyor)

static func cik(k: DaireKoridor) -> void:
	k.d.oyuncu.position = Vector3(0.75, 0, 1.75)
	await _kapi(k, true)
	await _yuru(k, Vector3(0.80, 0, 2.6))
	await _yuru(k, Vector3(0.9, 0, 4.15))
	await _kapi(k, false)
	await k.get_tree().process_frame

static func gir(k: DaireKoridor) -> void:
	k.d.oyuncu.position = Vector3(0.9, 0, 4.15)
	await _kapi(k, true)
	await _yuru(k, Vector3(0.80, 0, 2.6))
	await _yuru(k, Vector3(0.45, 0, 1.4))
	await _kapi(k, false)
	await k.get_tree().process_frame
