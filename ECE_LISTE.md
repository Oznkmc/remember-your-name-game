# Gerçekçi Ece denemesi: indirilecekler

Durum: **34 dosyanın hepsi indirildi ve doğrulandı** (açılmış hâli 29,6 MB). Ece gerçekçi dairede: `sahneler/daire_deneme.tscn`.
Toplam: 34 dosya. Hepsi CC0: ticari kullanım serbest, ad verme zorunluluğu yok.
Kurulacak program ya da açılacak hesap yok.

| Ne için | Varlık | Kaynak | Dosya | Boyut |
|---|---|---|---|---|
| Beden, iskelet, 8 yaş ölçüleri | MakeHuman temel bedeni (`base.obj`, `default.mhskel`, `default_weights.mhw`), 11 yaş, boy ve oran ayarı, lisans metni | [github.com/makehumancommunity/makehuman](https://github.com/makehumancommunity/makehuman) | 15 | 6,0 MB |
| El derisi | `young_caucasian_female` | [MakeHuman system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | 2 | 4,4 MB |
| Kahverengi bağcıklı ayakkabı ve çorap | `shoes01` | aynı paket | 6 | 2,4 MB |
| Yürüyüş, duruş ve oturuş | Universal Animation Library, ücretsiz sürüm (yalnız Godot dosyası ve lisansı) | [Quaternius, OpenGameArt](https://opengameart.org/content/universal-animation-library) | 2 | 2,4 MB |
| Palto kumaşı | [poly_wool_herringbone](https://polyhaven.com/a/poly_wool_herringbone) 1k | Poly Haven | 3 | 3,2 MB |
| Kırmızı atkının örgüsü | [knitted_fleece](https://polyhaven.com/a/knitted_fleece) 1k, kırmızıya boyanacak | Poly Haven | 3 | 3,2 MB |
| Pantolon | [jersey_melange](https://polyhaven.com/a/jersey_melange) 1k, koyultulacak | Poly Haven | 3 | 3,3 MB |

MakeHuman paketi 281 MB, hareket arşivi 14,5 MB. İçlerinden yalnız yukarıdaki dosyalar çekilecek.

## Lisanslar
- MakeHuman bedeni ve ayarları: [LICENSE.ASSETS.md](https://github.com/makehumancommunity/makehuman/blob/master/LICENSE.ASSETS.md), CC0. Programın kaynak kodu ayrı lisanslı; onu kullanmıyoruz.
- Deri ve ayakkabı: paket sayfasında tek tek CC0 yazıyor.
- Hareketler: OpenGameArt sayfasında CC0.
- Kumaşlar: [Poly Haven lisansı](https://polyhaven.com/license), CC0.

## Kendimiz modelleyeceklerimiz
- **Kese kâğıdı:** buruşuk kâğıt, üstünde Ece'nin şimdiki çocuk çizimi yüzü.
- **Palto ve atkı:** bedene göre dikilecek. Hazır pakette çocuk paltosu yok. Atkı yürürken sallanacak.
- **Pantolon:** bedenin üstünden çıkarılacak.

## Bilinen riskler
- Hareketler yetişkin bedeni için hazırlanmış. Çocuğun adımına göre kısaltıp yumuşatmam gerekecek; en çok burada sırıtabilir.
- Ücretsiz sürümde 45 hareket var ama tam adları sayfada yazmıyor. Konuşma ya da çekingen duruş çıkmazsa onları şimdiki Ece'deki gibi kodla yaparım.
- Ayakkabı yetişkin ölçüsünde; bedene göre küçültülecek.

## Elenenler
- **Mixamo:** Adobe hesabı istiyor.
- **CMU hareket arşivi:** resmî lisans sayfası açılmadı, doğrulayamadım.
- **Blender ve MPFB:** dosyaları doğrudan okuyabildiğim için kuruluma gerek yok.
