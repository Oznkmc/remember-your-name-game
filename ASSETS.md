# Varlıklar ve kaynakları

| Varlık | Kaynak | Lisans |
|---|---|---|
| Karakter parçaları (`modeller/parcalar/`, `modeller/iskelet.json`) | Bu proje için `araclar/` içindeki Python betikleriyle üretildi | Projeye ait, dış kaynak yok |
| Sokak ve büro önizleme ortamı, kül parçacıkları | `betikler/atmosfer.gd` içinde kodla üretiliyor | Projeye ait |
| Gölgelendiriciler (`golgelendirici/`) | Bu proje için yazıldı | Projeye ait |
| Müzik ve ses efektleri (`sesler/`) | `araclar/ses_uret.py`, `araclar/kis_uret.py` ve `araclar/mirilti_uret.py` ile sıfırdan sentezlendi | Projeye ait, örnek ses kullanılmadı |
| Yüzey gürültü haritası (`gorsel/gurultu.png`) | `araclar/doku_uret.py` ile sıfırdan üretildi | Projeye ait |
| Diyalog kâğıdı ve konuşan pulları | `betikler/kagit.gd`, `betikler/pul.gd` ve `golgelendirici/kagit.gdshader` içinde kodla çiziliyor | Projeye ait |
| Çocuk çizimi yüzler (`gorsel/`) | Bu proje için Python ile çizildi | Projeye ait |
| Mekânlar (büro, pansiyon, sokak, ev, atölye, klinik, meydan) | `betikler/mekanlar/` içinde kodla kuruluyor | Projeye ait |
| `icon.svg` | Godot'nun varsayılan proje simgesi | CC BY 4.0 (Godot Engine) |
| Yazı tipleri | Windows'ta kurulu Bahnschrift, Segoe UI, Segoe Print, Constantia ve Consolas kullanılıyor, projeyle dağıtılmıyor | Windows ile gelir |

## Dışarıdan indirilenler
Yalnız gerçekçi daire denemesinde (`sahneler/daire_deneme.tscn`) kullanılıyor. Hepsi [Poly Haven](https://polyhaven.com), lisans [CC0](https://polyhaven.com/license): ticari kullanım serbest, ad verme zorunluluğu yok. Klasör: `varliklar/polyhaven/`.

- [ArmChair_01](https://polyhaven.com/a/ArmChair_01)
- [binder_notebook](https://polyhaven.com/a/binder_notebook)
- [book_encyclopedia_set_01](https://polyhaven.com/a/book_encyclopedia_set_01)
- [cardboard_box_01](https://polyhaven.com/a/cardboard_box_01)
- [decrepit_wallpaper](https://polyhaven.com/a/decrepit_wallpaper)
- [desk_lamp_arm_01](https://polyhaven.com/a/desk_lamp_arm_01)
- [dirty_carpet](https://polyhaven.com/a/dirty_carpet)
- [electric_stove](https://polyhaven.com/a/electric_stove)
- [hanging_picture_frame_02](https://polyhaven.com/a/hanging_picture_frame_02)
- [metal_office_desk](https://polyhaven.com/a/metal_office_desk)
- [modular_pipes](https://polyhaven.com/a/modular_pipes)
- [office_notepads](https://polyhaven.com/a/office_notepads)
- [old_wooden_floor_01](https://polyhaven.com/a/old_wooden_floor_01)
- [ornate_mirror_01](https://polyhaven.com/a/ornate_mirror_01)
- [painted_wooden_chair_01](https://polyhaven.com/a/painted_wooden_chair_01)
- [painted_wooden_nightstand](https://polyhaven.com/a/painted_wooden_nightstand)
- [pot_enamel_01](https://polyhaven.com/a/pot_enamel_01)
- [pull_chain_light_socket](https://polyhaven.com/a/pull_chain_light_socket)
- [red_brick](https://polyhaven.com/a/red_brick)
- [rough_linen](https://polyhaven.com/a/rough_linen)
- [standing_picture_frame_01](https://polyhaven.com/a/standing_picture_frame_01)
- [street_lamp_01](https://polyhaven.com/a/street_lamp_01)
- [vintage_day_bed](https://polyhaven.com/a/vintage_day_bed)
- [vintage_suitcase](https://polyhaven.com/a/vintage_suitcase)
- [vintage_wooden_drawer_01](https://polyhaven.com/a/vintage_wooden_drawer_01)
- [wall_clock](https://polyhaven.com/a/wall_clock)
- [wooden_bookshelf_worn](https://polyhaven.com/a/wooden_bookshelf_worn)
- [wooden_bowl_01](https://polyhaven.com/a/wooden_bowl_01)
- [wooden_panels](https://polyhaven.com/a/wooden_panels)
- [worn_plaster_wall](https://polyhaven.com/a/worn_plaster_wall)

Gerçekçi Ece için (hepsi CC0, yalnız aynı denemede):

- Beden ve iskelet: [MakeHuman](https://github.com/makehumancommunity/makehuman), `varliklar/makehuman/`, [lisans](https://github.com/makehumancommunity/makehuman/blob/master/LICENSE.ASSETS.md)
- El derisi `young_caucasian_female` ve ayakkabı `shoes01`: [MakeHuman system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html)
- Hareketler: Quaternius [Universal Animation Library](https://opengameart.org/content/universal-animation-library), `varliklar/quaternius/`
- Kumaşlar: [poly_wool_herringbone](https://polyhaven.com/a/poly_wool_herringbone), [knitted_fleece](https://polyhaven.com/a/knitted_fleece), [jersey_melange](https://polyhaven.com/a/jersey_melange)

Palto, atkı, pantolon ve kese kâğıdı `araclar/gercek_ece.py` ile, kâğıdın dokusu `araclar/gercek_ece_doku.py` ile bu proje için üretildi. Sonuç `modeller/ece/ece.glb` ve `gorsel/ece/` içindedir.

Denemedeki gramofon, daktilo, telefon, kalorifer, akvaryum, perde ve battaniye `betikler/gercek/daire.gd` içinde kodla modellendi. `gorsel/puruz.png`, `gorsel/eski_deniz.png`, `gorsel/pencere_isik.png` ve `gorsel/daire_isik.res` bu proje için üretildi.

İndirilmiş ses ya da müzik yok. Yeni bir şey eklenirse adı, bağlantısı ve lisansı buraya yazılır.

İç ses kayıtları (`sesler/icses/`, dinleme sayfaları `ses_deneme/`) bu bilgisayarda [VoxCPM2](https://huggingface.co/openbmb/VoxCPM2) (Apache-2.0, [GGUF sürümü](https://huggingface.co/ggml-org/VoxCPM2-GGUF)) ve [llama.cpp](https://github.com/ggml-org/llama.cpp) b13714 (MIT) ile üretildi. Yapay seslerdir, yazılı tariften kuruldu, gerçek bir kişiden kopyalanmadı. Araç ve model proje dışında: `C:/Users/oznko/SesAraci`.

## Küllük
- **Vintage Metal Ashtray**, yapımcısı mattyu ([Sketchfab](https://sketchfab.com/3d-models/vintage-metal-ashtray-e3a5fd374386419680a26a3acaa18728)), lisans [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Kullanıcı 26.12.2026'da indirdi. **Oyun yayımlanırsa jeneriğe yapımcının adı, bağlantı ve lisans yazılmalı.** Değişiklikler: kenardaki sabit sigara çıkarıldı, metal donuklaştırılıp lekelendi, ışıma dokusu kaldırıldı, dokular 1024'e indi (`araclar/kulluk_model.py`). Asıl dosya `varliklar/indirilen/`, sonuç `modeller/kulluk/` ve `gorsel/kulluk_*.png` içindedir.

## Gramofon plağı ve Deniz'in eli
- `sesler/plak/rodrigo.ogg`: kullanıcının kendi dosyasından (`rodrigonun koncertosu.mp3`) sıkıştırıldı. **Telifli olabilir, yalnız kişisel kullanım içindir.** Oyun yayımlanırsa çıkarılmalı.
- `sesler/plak/ayisigi.ogg`: kullanıcının kendi dosyasından (`Beethoven - Moonlight Sonata 1st Movement.mp3`) sıkıştırıldı. Beste kamuya açıktır, **bu icranın kaydı telifli olabilir, yalnız kişisel kullanım içindir.** Oyun yayımlanırsa çıkarılmalı.
- `sesler/plak/yalan.ogg`: kullanıcının kendi dosyasından (`Candan Erçetin - Yalan.mp3`) sıkıştırıldı. **Telifli, yalnız kişisel kullanım içindir.** Oyun yayımlanırsa çıkarılmalı.
- `sesler/efekt/cam_kir.wav`: `araclar/cop_ses.py` ile üretildi, dışarıdan dosya kullanılmadı.
- `gorsel/kilif_*.png`: plak kılıfları, `araclar/plak_kilif.py` ile üretildi, dışarıdan dosya kullanılmadı.
- `gorsel/deri_*_1k.jpg`: ceket ve bot derisi, `araclar/deri_doku.py` ile üretildi, dışarıdan dosya kullanılmadı.
- `modeller/deniz/el.glb`, `gorsel/deniz_el.png`: MakeHuman gövdesinden (CC0) `araclar/gercek_el.py` ile üretildi.
- `sesler/efekt/` içindeki daire eşyası sesleri `araclar/daire_ses.py` ile üretildi.
- Dairenin çevre sesleri (adım, öksürük, boru, rüzgâr, vapur, araç, gök, kova, buzdolabı, şişe, yudum) `araclar/daire_hava_ses.py` ile sıfırdan sentezlendi.
- `modeller/deniz/ayakkabi_*.obj`, `gorsel/ayakkabi_*.png`: MakeHuman `shoes01` (CC0), `araclar/daire_ayakkabi.py` ile hazırlandı.
- `gorsel/foto_kiyi.png`, `foto_omuz.png`, `foto_iskele.png`: MakeHuman gövdelerinden (CC0) `araclar/aile_foto.py` ve `testler/foto_cek.tscn` ile bu proje için üretildi. Gerçek kişi fotoğrafı değildir.
- `gorsel/etiket_*.png`: şişe etiketleri, `araclar/daire_etiket.py` ile çizildi; markalar uydurmadır.
- `gorsel/cerceve_ahsap*.png`: çerçeve ahşabı, `araclar/cerceve_ahsap.py` ile üretildi. Fotoğraflardaki kumaşlar Poly Haven (CC0) dokularıdır.
- Gerçekçi yüz, saç ve sakal (91 dosya, CC0): MakeHuman ve MakeHuman topluluğu (punkduck, RehmanPolanski, grinsegold), `varliklar/makehuman/yuz/`; tam liste ve bağlantılar `YUZ_LISTE.md`. Bunlardan `araclar/gercek_yuz.py` ile `modeller/deniz/yuz/` ve `gorsel/yuz/` üretildi.

- Koridor ve asansör (`gorsel/asn_*.png`, `tabela_*.png`): `araclar/koridor_tabela.py` ve `araclar/koridor_asansor.py` ile bu proje için çizildi; dışarıdan dosya indirilmedi.
- Ortak banyo ve kapılar: fayans, seramik, boya ve pas gölgelendiriciyle, `gorsel/ayak_izi.png` `araclar/koridor_tabela.py` ile bu proje için yapıldı; dosya indirilmedi. Sandalye daha önce indirilen Poly Haven (CC0) modelidir.
- `gorsel/bolme_*.png`: dolu bölmenin gazete kareleri ve el yazıları, `araclar/bolme_kagit.py` ile bu proje için çizildi; dosya indirilmedi.
- `gorsel/gazete_1..6.png`: elde okunan Kül Postası, `araclar/gazete_bas.py` ile bu proje için basıldı (metin `veri/gazete.json`, resimler çizim ve oyunun kendi sahnesi); dosya indirilmedi. Gerçek kulüp, futbolcu, yurt adları geçer: oyun yayımlanacaksa bu adlar değiştirilmeli.
- `gorsel/karsi_kisi.png`: karşı pencerelerdeki insanlar, oyunun kendi karakterlerinden `testler/karsi_pisir.tscn` ile basıldı. Binalar Poly Haven (CC0) sıva ve tuğla dokularını kullanır.
