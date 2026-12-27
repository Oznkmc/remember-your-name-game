# Karakter arşivi
Hiçbir tip silinmedi. Oyunun tek Deniz'i **A** (yorgun yüz, dağınık kısa kahve saç, kirli sakal, ince deri ceket). Ötekiler burada kayıtlı, ileride yeni karakter ya da ek seçenek olarak eklenebilir.

- `karakterler.json`: dört tarzın (Kül Dedektifi, Arşiv Hayaleti, Yorgun Filozof, Dip Kavgacısı) ve altı Deniz adayının (A-F) tam tarifi; ayrıca bütün yüz, saç, sakal, kıyafet, palet ve saç renkleri.
- `tarzlar_onizleme.jpg`, `deniz_adaylari.jpg`: görüntüleri.

## Parçalar nerede
Yerlerinden oynatılmadı, oyun da onları kullanıyor:
- Gerçekçi başlar: `modeller/deniz/yuz/<kemikli|koseli|yorgun|yarali>/`, dokular `gorsel/yuz/`
- Çizgi film parçaları ve kıyafetler: `modeller/parcalar/`
- Kaynak dosyalar: `varliklar/makehuman/yuz/`, üreten betik `araclar/gercek_yuz.py`

## Geri eklemek
1. `karakterler.json` içindeki `secim` bölümünü al.
2. Çizgi film gövdesi için `KarakterModeli.uygula(secim)`, gerçekçi baş için `GercekYuz.giy(secim, KarakterDeposu.karakter("deniz"))` çağır.
3. Oyunun Deniz'ini değiştirmek için `veri/karakterler.json` içindeki `sabit` satırını değiştir. Aile fotoğraflarının da uyması için `araclar/aile_foto.py` içindeki `DENIZ` ve `SAC` satırlarını aynı yüze göre ayarlayıp fotoğrafları yeniden bas.
4. Seçim ekranını geri getirmek için `KarakterDeposu.serbest = true` yap ve `betikler/menu.gd` içine şu satırı ekle: `_ekle("Karakter", func() -> void: Oyun.git("karakter"))`. Ekran `sahneler/karakter_secimi.tscn` hâlâ çalışır, `testler/ekran.tscn` onu sınar.
