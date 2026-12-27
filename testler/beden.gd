extends Node
## Dairedeki beden: oyunun tek Denizini giyer, eller kollara bağlıdır, ayaklar yerdedir.
var _hata := 0
var s: Daire
func ol(b: bool, ne: String) -> void:
	if not b:
		_hata += 1
		print("HATA ", ne)
func bek(t: float) -> void: await get_tree().create_timer(t).timeout
func bagli(ne: String) -> void:
	var b: GercekDeniz = s.oyuncu.beden
	for i in 2:
		var g := b.iskelet.global_transform * b.iskelet.get_bone_global_pose(b._ix["el_sol" if i == 0 else "el_sag"])
		var e: GercekEl = b._tutan[i] if b._tutan[i] else b._bos_el[i]
		var u := e.global_position.distance_to(g.origin)
		ol(e.is_visible_in_tree() and u < 0.03, "%s: %s bilek %.3f m" % [ne, "sol" if i == 0 else "sağ", u])
	var acik := GercekEl.hepsi.filter(func(e: GercekEl) -> bool: return e.is_visible_in_tree())
	ol(acik.size() == 2, "%s: %d el görünüyor" % [ne, acik.size()])
func ayak(ne: String) -> void:
	var b: GercekDeniz = s.oyuncu.beden
	for a in ["ayak_sol", "ayak_sag"]:
		var y := (b.iskelet.global_transform * b.iskelet.get_bone_global_pose(b._ix[a])).origin.y
		ol(y > 0.05 and y < 0.16, "%s: %s %.3f" % [ne, a, y])
func _ready() -> void:
	Oyun.test_modu = true
	KarakterDeposu.kayit_yolu = "user://test_beden.json"
	s = load("res://sahneler/daire_deneme.tscn").instantiate(); s.anlati = false; add_child(s)
	await bek(1.0)
	var k := s.kullanim
	k.d.yasam.zaman = {}
	for q: String in Oyun.bolum["dugumler"]: k._dendi[q] = true
	var b: GercekDeniz = s.oyuncu.beden
	ol(b.secim == KarakterDeposu.karakter("deniz")["sabit"] and b.yuz._p.has("sac_kivircik"), "tek Deniz")
	ol(b.secim["kiyafet"] == "ceket" and b._yuzeyler.has("kiyafet_ceket__dis"), "kıyafeti")
	s.oyuncu.position = Vector3(-0.6, 0, 1.2); s.oyuncu.yonel(-20, -10); await bek(0.8)
	bagli("ayakta"); ayak("ayakta")
	Input.action_press("ileri"); await bek(0.6); bagli("yürürken"); ol(b._hiz > 0.8, "bacaklar yürüyor"); Input.action_release("ileri")
	s.oyuncu.position = Vector3(-0.6, 0, 1.2)
	k.sigara_yak()
	while k.sigara.durum != Sigara.AGIZDA: await get_tree().process_frame
	ol(k.sigara._duman.yanik and k.sigara._duman._n.size() > 10, "uçtan duman yükseliyor")
	k.sigara.cek(true); await bek(1.5); bagli("çekerken"); k.sigara.cek(false); await bek(0.8)
	ol(k.sigara._uf.emitting and k.sigara._bulut.emitting, "üfleyince duman çıkıyor"); await bek(1.0); bagli("sigara elde")
	k.sigara.bekle = true
	for q: String in ["koltuk", "sandalye", "kenar"]:
		k.otur(q); await bek(2.2); bagli(q); ayak(q); ol(b.eylem == "otur", q + " oturur"); k.kalk(); await bek(1.5)
	k.sigara.bekle = false; k.sigara.sondur(); ol(not k.sigara._duman.yanik, "sönünce duman kesilir")
	k._daktiloya_otur(); await bek(2.4); bagli("daktilo"); s.oynar["daktilo"].kapat(); k.kalk(); await bek(1.6)
	s.etkilesimler["d_buzdolabi"].kullan(); await bek(1.2); s.oyuncu.position = Vector3(-1.9, 0, 1.6); s.oyuncu.yonel(88, -20); s.etkilesimler["d_bira"].kullan(); await bek(7.0); bagli("şişe elde")
	# arşivdeki başka bir tip
	KarakterDeposu.serbest = true
	var sec: Dictionary = KarakterDeposu.karakter("deniz")["tarzlar"][0]["secim"]; KarakterDeposu.kaydet("deniz", sec); await bek(0.3)
	ol(b._yuzeyler.has("kiyafet_trenckot__dis") and not b._yuzeyler.has("kiyafet_ceket__dis"), "kıyafet değişince beden de değişir")
	DirAccess.remove_absolute("user://test_beden.json")
	print("SONUÇ beden: ", "TAMAM" if _hata == 0 else "BAŞARISIZ %d" % _hata)
	get_tree().quit(_hata)
