# Gerçekçi yüz: indirilecekler

Durum: **onaylandı, hepsi indirildi ve kuruldu (25.12.2026).** Yeri: `varliklar/makehuman/yuz/`.
Toplam: 91 dosya, 37,7 MB. Hepsi CC0: ticari kullanım serbest, ad verme zorunluluğu yok.
Kurulacak program ya da açılacak hesap yok.

| Ne için | Varlık | Kaynak | Dosya | Boyut |
|---|---|---|---|---|
| Yüz biçimi: yaş, zayıflık, elmacık, çene, burun, göz altı | 27 biçim ayarı | [makehuman, GitHub](https://github.com/makehumancommunity/makehuman) | 27 | 1,3 MB |
| Göz kırpma, kaş çatma, üflerken dudak büzme | 8 ifade ayarı | [makehuman, GitHub](https://github.com/makehumancommunity/makehuman) | 8 | 56 KB |
| Genç yüz derisi | `young_caucasian_male` | [system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | 2 | 3,7 MB |
| Yorgun, kırışmış yüz derisi | `middleage_caucasian_male` | [system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | 2 | 3,7 MB |
| Göz yuvarlağı, kahverengi göz | `high-poly`, `brown` | [system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | 4 | 785 KB |
| Kaş, dolgun | `eyebrow009` | [system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | 4 | 249 KB |
| Kaş, ince ve dağınık | `eyebrow012` | [system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | 4 | 113 KB |
| Kirpik, en seyrek olanı | `eyelashes01` | [system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | 4 | 114 KB |
| Saç: Geriye taranmış | `short04` | [system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | 4 | 2,4 MB |
| Saç: Yandan ayrık | `short03` | [system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | 4 | 2,5 MB |
| Saç: Kıvırcık | `short01` | [system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | 4 | 2,8 MB |
| Saç: Uzun, dağınık | `o4saken_long01` (punkduck) | [hair01](https://static.makehumancommunity.org/assets/assetpacks/hair01.html) | 5 | 9,5 MB |
| Saç: Arkada toplu | `rehmanpolanski_hair_bun_brown` (RehmanPolanski) | [hair01](https://static.makehumancommunity.org/assets/assetpacks/hair01.html) | 4 | 4,7 MB |
| Sakal: Kısa | `grinsegold_beard_sigmund_wip` (grinsegold) | [bodyparts05](https://static.makehumancommunity.org/assets/assetpacks/bodyparts05.html) | 7 | 3,5 MB |
| Sakal: Uzun | `rehmanpolanski_beard_viking` (RehmanPolanski) | [bodyparts05](https://static.makehumancommunity.org/assets/assetpacks/bodyparts05.html) | 4 | 1,9 MB |
| Sakal: Bıyık | `rehmanpolanski_moustache_viking` (RehmanPolanski) | [bodyparts05](https://static.makehumancommunity.org/assets/assetpacks/bodyparts05.html) | 4 | 448 KB |

Başın kendisi için yeni dosya gerekmiyor: Ece'yi ve elini çıkardığımız MakeHuman bedeni (`base.obj`) zaten projede.
Paketler büyük (system assets 281 MB, hair01 228 MB, bodyparts05 6,6 MB). İçlerinden yalnız bu dosyalar çekilecek.

## Menüdeki seçimlerin karşılığı
- **Dört yüz** (kemikli, köşeli, yorgun, yaralı): aynı baştan, biçim ayarlarıyla. Yaralı yüzün kırık burnu ayarla, yara izi elle yapılacak.
- **Saç ve sakal rengi, ten rengi:** menüde seçtiğin renge boyanacak.
- **Kendim yapacaklarım:** sıfıra vurulmuş saç, kirli sakal, keçi sakalı, yuvarlak gözlük, derinin gözenekleri. Kel için dosya gerekmiyor.

## Yüz nerede görünecek
Duvarda zaten kirli bir ayna asılı, şimdilik yalnız hohlanıyor. Önerim: kiri hafif bir yansıma bıraksın, elinle silince yüzün belirsin. Başını çevirince o da çevirir, göz kırpar, sigarayı üflerken dudağını büzer; hohlayınca yine buğulanır. Aynadaki cümle ("Silmiyorum, bir de hohluyorum…") buna göre değişir.

## Bilinen riskler
- **Hız:** ayna sahneyi ikinci kez çizdirir, dumanda payımız zaten az (16,0 ms, sınır 16,7). Yalnız aynanın yakınındayken ve düşük çözünürlükte çalıştırıp ölçeceğim; sınırı aşarsa önce aynayı sadeleştiririm.
- **Gerçekçilik:** yüz, eller ve Ece ile aynı düzeyde olur; fotoğraf gibi ya da büyük stüdyo oyunları gibi olmaz.
- **Saç ve sakal** en zayıf halka. Önizlemede uzun sakal ve bıyık tel tel ve seyrek, kısa sakal ise kır renkli duruyor; boyamam ve sıklaştırmam gerekecek.
- Saçlar menüdekilerin aynısı değil, en yakın karşılıkları.
- Menüdeki çizgi film yüz değişmez; gerçekçi yüz yalnız dairede olur.

## Elenenler
- **CC-BY saç ve sakal paketleri** (hair02, hair03, bodyparts06): ad verme zorunluluğu var, CC0 karşılıkları yetiyor.
- **Hazır gözlükler** (glasses01): sayfasında gördüklerimin çoğu köşeli, yuvarlak olan leopar desenli.
- **Diş ve dil:** ağız neredeyse hep kapalı kalacağı için gerek yok.

## Lisanslar
- Biçim ve ifade ayarları: [LICENSE.ASSETS.md](https://github.com/makehumancommunity/makehuman/blob/master/LICENSE.ASSETS.md), CC0.
- Deri, göz, kaş, kirpik, saç, sakal: paket sayfalarında tek tek CC0 yazıyor.

## Dosyaların tam dökümü
- **Yüz biçimi: yaş, zayıflık, elmacık, çene, burun, göz altı:** `caucasian-male-young.target` 396 KB, `caucasian-male-old.target` 400 KB, `universal-male-young-averagemuscle-averageweight.target` 1 KB, `universal-male-young-averagemuscle-minweight.target` 147 KB, `universal-male-old-averagemuscle-averageweight.target` 1 KB, `universal-male-old-averagemuscle-minweight.target` 149 KB, `l-cheek-bones-incr.target` 2 KB, `r-cheek-bones-incr.target` 2 KB, `l-cheek-inner-decr.target` 1 KB, `r-cheek-inner-decr.target` 1 KB, `l-cheek-volume-decr.target` 4 KB, `r-cheek-volume-decr.target` 3 KB, `chin-bones-incr.target` 12 KB, `chin-width-incr.target` 4 KB, `chin-prominent-incr.target` 2 KB, `head-square.target` 13 KB, `head-rectangular.target` 11 KB, `head-fat-decr.target` 14 KB, `head-age-incr.target` 59 KB, `nose-hump-incr.target` 7 KB, `nose-trans-out.target` 9 KB, `nose-width2-incr.target` 2 KB, `nose-point-down.target` 2 KB, `l-eye-bag-incr.target` 2 KB, `r-eye-bag-incr.target` 1 KB, `mouth-angles-down.target` 8 KB, `mouth-laugh-lines-out.target` 2 KB
- **Göz kırpma, kaş çatma, üflerken dudak büzme:** `eye-left-closure.target` 4 KB, `eye-right-closure.target` 4 KB, `eyebrows-left-down.target` 2 KB, `eyebrows-right-down.target` 2 KB, `eyebrows-left-inner-up.target` 1 KB, `eyebrows-right-inner-up.target` 1 KB, `mouth-pursing.target` 16 KB, `mouth-open.target` 27 KB
- **Genç yüz derisi:** `young_lightskinned_male_diffuse.png` 3,7 MB, `young_caucasian_male.mhmat` 1 KB
- **Yorgun, kırışmış yüz derisi:** `middleage_lightskinned_male_diffuse.png` 3,7 MB, `middleage_caucasian_male.mhmat` 1 KB
- **Göz yuvarlağı, kahverengi göz:** `high-poly.obj` 101 KB, `high-poly.mhclo` 72 KB, `brown.mhmat` 1 KB, `brown_eye.png` 611 KB
- **Kaş, dolgun:** `eyebrow009.mhmat` 1 KB, `eyebrow009.png` 231 KB, `eyebrow009.mhclo` 9 KB, `eyebrow009.obj` 8 KB
- **Kaş, ince ve dağınık:** `eyebrow012.png` 94 KB, `eyebrow012.obj` 8 KB, `eyebrow012.mhmat` 1 KB, `eyebrow012.mhclo` 9 KB
- **Kirpik, en seyrek olanı:** `eyelashes01.obj` 19 KB, `eyelashes01.mhclo` 2 KB, `eyelashes01.png` 92 KB, `eyelashes01.mhmat` 1 KB
- **Saç: Geriye taranmış:** `short04.mhmat` 1 KB, `short04.obj` 55 KB, `short04.mhclo` 59 KB, `short04_diffuse.png` 2,3 MB
- **Saç: Yandan ayrık:** `short03_diffuse.png` 2,4 MB, `short03.obj` 75 KB, `short03.mhclo` 69 KB, `short03.mhmat` 1 KB
- **Saç: Kıvırcık:** `short01.mhclo` 202 KB, `short01.mhmat` 1 KB, `short01.obj` 194 KB, `short01_diffuse.png` 2,4 MB
- **Saç: Uzun, dağınık:** `o4saken_long01.mhclo` 1,0 MB, `o4saken_long01_nrm.png` 3,5 MB, `o4saken_long01.png` 4,1 MB, `o4saken_long01.mhmat` 1 KB, `o4saken_long01.obj` 908 KB
- **Saç: Arkada toplu:** `hair_bun_brown.obj` 195 KB, `hair_bun_brown.mhmat` <1 KB, `rehmanpolanski_hair_bun_brown.mhclo` 172 KB, `Hair_bun_brown.png` 4,3 MB
- **Sakal: Kısa:** `Material_Diffuse_Color1_hn.png` 1,3 MB, `grinsegold_beard_sigmund_wip.mhclo` 35 KB, `Material_Diffuse_Color1_s.png` 827 KB, `beard_sigmund.obj` 35 KB, `Material_Diffuse_Color1_d.png` 859 KB, `Material_Diffuse_Color1_h.png` 447 KB, `beard_sigmund.mhmat` 1 KB
- **Sakal: Uzun:** `beardviking.mhmat` 1 KB, `beardviking.obj` 381 KB, `rehmanpolanski_beard_viking.mhclo` 445 KB, `BeardViking.png` 1,1 MB
- **Sakal: Bıyık:** `rehmanpolanski_moustache_viking.mhclo` 109 KB, `MoustacheViking.png` 248 KB, `moustacheviking.mhmat` 1 KB, `moustacheviking.obj` 90 KB
