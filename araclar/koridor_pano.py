"""Koridordaki broşür panosunun kâğıtları: haber, duyuru, şikâyet, fatura. Yazılar dokunun içindedir, kâğıda oturur.
Kullanım: python araclar/koridor_pano.py   (gorsel/kp_*.png ve veri/koridor_pano.json üretir)"""
import json
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
F = 'C:/Windows/Fonts/'
OLCEK = 4200            # metre başına piksel
r = np.random.default_rng(31)
KAGIT = []
ft = lambda f, b: ImageFont.truetype(F + f, b)

# Eski yazı tiplerinin çoğunda İ, ı, ş, ğ yoktur: harf tabanından ve işaretinden birleştirilir.
TABAN = {'İ': 'I', 'ı': 'i', 'ş': 's', 'Ş': 'S', 'ğ': 'g', 'Ğ': 'G'}
_yaz, _boy, _yok = ImageDraw.ImageDraw.text, ImageDraw.ImageDraw.textlength, {}
def yok(c, f):
    k = (f.path, c)
    if k not in _yok: _yok[k] = c in TABAN and bytes(f.getmask(c)) == bytes(f.getmask('\u0a7f'))
    return _yok[k]
def cevir(m, f): return ''.join(TABAN[c] if yok(c, f) else c for c in m)
def boy(d, m, font=None, *a, **q): return _boy(d, cevir(m, font), font, *a, **q)
def yaz(d, xy, m, font=None, fill=None, **q):
    t = cevir(m, font); _yaz(d, xy, t, font=font, fill=fill, **q)
    if t == m: return
    kal = max(3, _boy(d, 'I', font)*.36); e = font.size
    for i, c in enumerate(m):
        if t[i] == c: continue
        x = xy[0]+_boy(d, t[:i], font); u0, v0, u1, v1 = d.textbbox((x, xy[1]), t[i], font=font); o = (u0+u1)/2
        assert c != 'ı', 'noktasız ı yok: '+str(font.path)
        if c == 'İ': d.ellipse((o-kal*.55, v0-kal*1.5, o+kal*.55, v0-kal*.4), fill=fill)
        elif c in 'ğĞ': d.arc((o-e*.13, v0-e*.20, o+e*.13, v0-e*.03), 15, 165, fill=fill, width=max(3, int(e*.055)))
        else:
            d.line((o, v1-2, o, v1+e*.05), fill=fill, width=max(3, int(e*.05))); d.arc((o-e*.10, v1+e*.015, o+e*.09, v1+e*.15), -90, 130, fill=fill, width=max(3, int(e*.055)))
ImageDraw.ImageDraw.text, ImageDraw.ImageDraw.textlength = yaz, boy

class K:
    """Bir kâğıt: en, boy metre."""
    def __init__(s, ad, en, boy, x, y, aci, renk, tur):
        s.ad, s.tur, s.W, s.H = ad, tur, round(en*OLCEK/4)*4, round(boy*OLCEK/4)*4
        s.im = Image.new('RGB', (s.W, s.H), renk); s.d = ImageDraw.Draw(s.im); s.renk = renk
        s.a = Image.new('L', (s.W, s.H), 255); s.y = 0
        KAGIT.append({'ad': ad, 'tur': tur, 'en': round(en*1.18, 4), 'boy': round(boy*1.18, 4), 'x': x, 'y': y, 'aci': aci})
    def orta(s, m, f, b, renk='#1d1a18', ara=0, bosluk=1.16, x0=0, x1=None):
        x1 = s.W if x1 is None else x1
        t = ft(f, b); g = sum(s.d.textlength(c, t) for c in m) + ara*(len(m)-1)
        while g > (x1-x0)*0.97: b -= 1; t = ft(f, b); g = sum(s.d.textlength(c, t) for c in m) + ara*(len(m)-1)
        x = x0 + (x1-x0-g)/2
        if ara:
            for c in m: s.d.text((x, s.y), c, font=t, fill=renk); x += s.d.textlength(c, t) + ara
        else: s.d.text((x, s.y), m, font=t, fill=renk)
        s.y += round(b*bosluk)
    def blok(s, m, f, b, x0, x1, renk='#1d1a18', aralik=1.28, iki=False, titre=0.0, orta=False):
        """Paragrafı sütuna dizer; iki: iki yana yaslı; titre: el yazısı oynaması."""
        t = ft(f, b)
        for par in m.split('\n'):
            sz, st = par.split(' '), []
            while sz:
                n = 1
                while n < len(sz) and s.d.textlength(' '.join(sz[:n+1]), t) <= x1-x0: n += 1
                st.append((sz[:n], n == len(sz))); sz = sz[n:]
            for w, son in st:
                if titre:
                    x = x0 + r.normal(0, titre*3)
                    for k in w:
                        yk = Image.new('L', (int(s.d.textlength(k, t))+b, b*2), 0)
                        ImageDraw.Draw(yk).text((b//3, b//3), k, font=t, fill=255)
                        yk = yk.rotate(r.normal(0, titre*1.1), Image.BICUBIC)
                        s.im.paste(renk, (int(x)-b//3, int(s.y+r.normal(0, titre*2.2))-b//3), yk)
                        x += s.d.textlength(k+' ', t)*(1+r.normal(0, .02))
                elif iki and not son and len(w) > 1:
                    bos = (x1-x0-sum(s.d.textlength(k, t) for k in w))/(len(w)-1); x = x0
                    for k in w: s.d.text((x, s.y), k, font=t, fill=renk); x += s.d.textlength(k, t)+bos
                else:
                    c = ' '.join(w); s.d.text((x0+(x1-x0-s.d.textlength(c, t))/2 if orta else x0, s.y), c, font=t, fill=renk)
                s.y += round(b*aralik)
    def cizgi(s, x0, x1, kal=3, renk='#1d1a18', ust=0, alt=0):
        s.y += ust; s.d.rectangle((x0, s.y, x1, s.y+kal-1), fill=renk); s.y += kal+alt
    def damga(s, x, y, m1, m2, renk=(150, 32, 26), cap=150, aci=-14, guc=.72):
        n = cap*2+40; g = Image.new('L', (n, n), 0); d = ImageDraw.Draw(g); c = n//2
        d.ellipse((c-cap, c-cap, c+cap, c+cap), outline=255, width=9); d.ellipse((c-cap+20, c-cap+20, c+cap-20, c+cap-20), outline=255, width=3)
        for m, b, dy in ((m1, cap//3, -.36), (m2, cap//5, .14)):
            t = ft('ROCKB.TTF', b)
            while d.textlength(m, t) > cap*1.62: b -= 1; t = ft('ROCKB.TTF', b)
            d.text((c-d.textlength(m, t)/2, c+dy*cap), m, font=t, fill=255)
        n2 = np.asarray(Image.fromarray((r.random((60, 60))*255).astype('uint8')).resize((n, n), Image.BICUBIC), float)/255
        g = Image.fromarray((np.asarray(g.rotate(aci, Image.BICUBIC), float)*np.clip(n2*1.7, .15, 1)*guc).astype('uint8'))
        s.im.paste(renk, (int(x-n/2), int(y-n/2)), g)
    def bitir(s, kat=(), yirtik=0.0, sari=1.0, leke=True):
        im = s.im.filter(ImageFilter.GaussianBlur(.6)); a = np.asarray(im, float)
        def gur(n, m): return np.asarray(Image.fromarray((r.random((n, m))*255).astype('uint8')).resize((s.W, s.H), Image.BICUBIC), float)/255
        n = .6*gur(5, 4)+.4*gur(18, 14)
        yy, xx = np.mgrid[0:s.H, 0:s.W]; k = np.minimum(np.minimum(xx, s.W-xx), np.minimum(yy, s.H-yy))/s.W
        solma = np.exp(-k/.05)*(.35+.65*n)
        a *= (1-.10*sari*n)[..., None]*np.array([1, .985, .95])**(sari*(.6+n))[..., None]
        a *= 1-solma[..., None]*np.array([.12, .17, .26])*sari
        for yon, yer in kat:            # kat izi: bir yanı ışıkta, bir yanı gölgede
            u = (yy/s.H if yon == 'y' else xx/s.W)-yer-.0015*np.sin((xx if yon == 'y' else yy)/37.)
            a *= (1+.10*np.exp(-(u/.004)**2)*np.sign(u)-.05*np.exp(-(u/.012)**2))[..., None]
        if leke:                        # su halkası
            cx, cy, R = r.uniform(.1, .9)*s.W, r.uniform(.6, 1.05)*s.H, r.uniform(.22, .42)*s.W
            q = np.hypot(xx-cx, yy-cy)/R+.12*(gur(9, 9)-.5)
            a *= 1-(.09*np.exp(-((q-1)/.03)**2)+.045*(q < 1))[..., None]*np.array([.6, .9, 1.5])
        a += r.normal(0, 3.2, a.shape[:2])[..., None]
        al = np.asarray(s.a, float)
        al = np.where(k*s.W < 2.0+5*gur(140, 100)*gur(20, 16), 0, al)      # kenar hafif yenik
        if yirtik:
            q = yy/s.H+.03*gur(6, 24)+.012*gur(6, 90); al = np.where(q > 1-yirtik, 0, al)
        out = np.dstack([np.clip(a, 0, 255), al]).astype('uint8')
        Image.fromarray(out, 'RGBA').save(f'gorsel/kp_{s.ad}.png')

M = '#1d1a18'
# ---------------------------------------------------------------- asansörün duyurusu ve yerdeki gazete parçası: ... koridor_pano.py asansor
if 'asansor' in __import__('sys').argv:
    k = K('akil', .250, .335, 0, 0, 0, '#d6cfbc', 'Yönetim duyurusu')
    k.y = 62; k.orta('NEFES PANSİYONU YÖNETİMİ', 'georgia.ttf', 42, ara=3, bosluk=1.5); k.cizgi(64, k.W-64, 4, alt=28)
    k.orta('ASANSÖRÜ KULLANANLARA', 'georgiab.ttf', 62, bosluk=1.75, x0=64, x1=k.W-64)
    for n, m in (('1.', 'Pansiyonumuzda aklınızla alay edilir. Hizmet kiraya dâhildir, ayrıca istenmez.'), ('2.', 'Asansör ikinci katta durur. Kafesin ardındaki duvar ikinci kattır. Kapı aramayınız.'), ('3.', 'Merdiven birinci kattan üçüncü kata çıkar, üçüncü kattan birinci kata iner. Basamak sayan kiracıya eksik çıkan basamaklar borç yazılır.'), ('4.', '“İkinci kat nerede?” sorusu yılda bir kez sorulabilir. Bu yılınki soruldu.')):
        y = k.y; k.d.text((64, y), n, font=ft('georgiab.ttf', 45), fill=M); k.blok(m, 'georgia.ttf', 45, 132, k.W-64); k.y += 18
    k.y += 16; k.cizgi(64, k.W-64, 2, alt=22); k.blok('Şikâyetler, ikinci kattaki müdüriyete elden teslim edilir.', 'georgiai.ttf', 43, 64, k.W-300)
    k.damga(k.W-170, k.H-165, 'AYNEN', 'YÖNETİM', cap=118, aci=-11)
    print('akil', k.y, k.H); k.bitir([('y', .5)], sari=1.0)
    k = K('kayipkat', .235, .325, 0, 0, 0, '#cdc4ac', 'Gazete parçası')
    k.y = 30; k.orta('KÜL POSTASI', 'OLDENGL.TTF', 84, bosluk=1.15); k.cizgi(46, k.W-46, 3, alt=8); k.orta('Şehir  ·  Binalar ve Eksikleri', 'georgiai.ttf', 27); k.cizgi(46, k.W-46, 5, ust=6, alt=20)
    k.orta('PANSİYONDA İKİNCİ KAT', 'BOD_CB.TTF', 116, bosluk=1.0, x0=46, x1=k.W-60); k.orta('BULUNAMADI, KİRASI BULUNDU', 'BOD_CB.TTF', 116, bosluk=1.22, x0=46, x1=k.W-60)
    k.orta('Yönetim: “Kat yerinde. Yeri bizde.”', 'georgiai.ttf', 38, bosluk=1.6)
    y0 = k.y; o = k.W//2
    k.blok('Nefes Pansiyonu’nda sayı saymak yine sonuç vermedi. Muhabirimiz katları aşağıdan yukarı saydı: bir, üç. Yukarıdan aşağı saydı: üç, bir. Biraz dinlenip yeniden saydı, bu kez yalnız yoruldu.\nBirinci kattan merdivene adım atan kiracı üçüncü katta iniyor. Aradaki katı soranlara yönetim, “Çıkarken görmediyseniz inerken de görmezsiniz” diyor.\nÖte yandan ikinci katın kirası her ay günü gününe yatıyor. Yönetim, parayı getirenin yüzünü hatırlamıyor, yalnız paspasta tuğla tozu bıraktığını söylüyor.', 'georgia.ttf', 28, 46, o-18, iki=True, aralik=1.3)
    y1 = k.y; k.y = y0
    g0, g1 = o+20, k.W-46; k.d.rectangle((g0, y0+6, g1, y0+236), fill='#2b2723')      # resim: kafesin ardında duvar
    for j in range(12):
        for i in range(-1, 9):
            x = g0+70+i*44+(j % 2)*22; q = 96+int(r.integers(0, 46)); X0, X1 = max(x, g0+60), min(x+40, g1-60)
            if X1 > X0: k.d.rectangle((X0, y0+16+j*18, X1, y0+30+j*18), fill=(q, q-6, q-14))
    for i in range(13): x = g0+60+i*(g1-g0-120)/12; k.d.line((x, y0+10, x, y0+232), fill='#14110f', width=4)
    k.y = y0+242; k.blok('İkinci katın cepheden görünüşü.', 'georgiai.ttf', 23, g0, g1)
    k.y += 6; k.blok('Asansör ise ikinci katta nezaketle duruyor, kafesini açıyor ve müşteriye bir duvar takdim ediyor. Duvarı gören bir kiracı, “Oda servisi daha hızlı olabilirdi” dedi.\nGazetemizin ikinci kata yolladığı mektup, “Adreste duvar vardır” notuyla geri geldi. Pulu içeriden yapıştırılmıştı.\nAklıyla alay edildiğini öne süren kiracılar ikinci kattaki müdüriyete başvurmak üzere sıraya girdi. Sıranın başı', 'georgia.ttf', 28, g0, g1, iki=True, aralik=1.3)
    k.d.line((o, y0, o, k.H), fill=M, width=2); y2 = k.y; k.y = y1+14; k.cizgi(46, o-18, 3, alt=10); k.blok('KATLARIN SON DURUMU', 'georgiab.ttf', 28, 46, o-18, orta=True)
    k.blok('Zemin: yerinde.\nBirinci: uyuyor.\nİkinci: ısrarcı değil.\nÜçüncü: tavanı eksik.', 'georgia.ttf', 28, 46, o-18)
    yy, xx = np.mgrid[0:k.H, 0:k.W]; gz = lambda n, m: np.asarray(Image.fromarray((r.random((n, m))*255).astype('uint8')).resize((k.W, k.H), Image.BICUBIC), float)/255
    n = 30*gz(14, 10)+14*gz(80, 60)+7*gz(300, 220); kes = (k.W-xx < n-10) | (xx+yy*.9 < 34+n) | ((k.W-xx)*.8+(k.H-yy) < 150+2.2*n)   # elle koparılmış
    k.a = Image.fromarray(np.where(kes, 0, 255).astype('uint8'))
    print('kayipkat', y1, y2, k.y, k.H); k.bitir([('y', .48), ('x', .5)], sari=1.7, yirtik=.03)
    raise SystemExit
# ---------------------------------------------------------------- haberler
k = K('yaz', .240, .282, -.868, .165, -1.6, '#cdc4ac', 'Gazete kupürü')
k.y = 34; k.orta('KÜL POSTASI', 'OLDENGL.TTF', 118, bosluk=1.12)
k.cizgi(50, k.W-50, 3, alt=8); k.orta('22 Kül  ·  Yıl: aynı  ·  Fiyatı 2 soluk, okumadan bırakana 1', 'georgiai.ttf', 26); k.cizgi(50, k.W-50, 6, ust=6, alt=22)
k.orta('YAZ BU YIL DA', 'BOD_CB.TTF', 158, bosluk=.98); k.orta('İADE EDİLMİYOR', 'BOD_CB.TTF', 158, bosluk=1.08)
k.orta('Emanet: “Borç bitmeden mevsim verilmez”', 'georgiai.ttf', 38, bosluk=1.7)
y0 = k.y; o = k.W//2
k.blok('Yıllar önce haczedilen yazın açık artırmayla satılacağı söylentisi yalanlandı. Emanet sözcüsü, mevsimin serin ve karanlık bir depoda, güneş görmeden saklandığını bildirdi.\nSözcü, “Bozulmasın diye içinden her gün bir saat eksiltiyoruz” dedi. Eksiltilen saatlerin nereye gittiği sorusuna “Akşama” karşılığını verdi.', 'georgia.ttf', 28, 50, o-18, iki=True)
y1 = k.y; k.y = y0
k.d.rectangle((o+20, y0+6, k.W-50, y0+268), fill='#3a3631')               # resim: kapı aralığından sızan ışık
for i in range(60): k.d.line((o+250+i*.9, y0+6, o+214+i*2.6, y0+268), fill=tuple(int(58+(205-58)*(1-abs(i-30)/30)**.7) for _ in range(3)), width=2)
for i in range(11):
    x, h = o+44+i*37+(i % 3)*5, 74+(i*37) % 30
    k.d.ellipse((x-13, y0+268-h-24, x+13, y0+268-h+4), fill='#14120f'); k.d.pieslice((x-24, y0+268-h, x+24, y0+268+h), 180, 360, fill='#14120f')
k.y = y0+276; k.blok('Depo kapısında ısınanlar.', 'georgiai.ttf', 23, o+20, k.W-50)
k.y += 6; k.blok('Depo önünde toplanan otuz kadar vatandaş, kapı aralığından sızan ışıkta ısınırken gözaltına alındı. Işığa da el kondu.', 'georgia.ttf', 28, o+20, k.W-50, iki=True)
k.d.line((o, y0, o, max(k.y, y1)), fill=M, width=2)
k.y = max(k.y, y1)+14; k.cizgi(50, k.W-50, 4, alt=10)
k.orta('HAVA: Kar ya da yağmur. İkisi birden verilmiyor.', 'georgiab.ttf', 32)
print('yaz', k.y, k.H); k.bitir([('y', .5)], sari=1.5)

k = K('marti', .170, .182, -.880, -.170, 2.4, '#c9bfa6', 'Gazete kupürü')
k.y = 40; k.orta('LİMAN’DA MARTI', 'BOD_CB.TTF', 118, bosluk=.98); k.orta('GÖRÜLDÜ, SANILDI', 'BOD_CB.TTF', 118, bosluk=1.16); k.cizgi(40, k.W-40, 3, alt=14)
k.blok('Dün sabah Liman’da bir vatandaş martı gördüğünü bildirdi. Olay yerine üç memur gönderildi. İncelemede cismin gazete kâğıdı olduğu anlaşıldı.\nKâğıt uçmaya devam ediyor.\nVatandaşa, izinsiz umut vermekten beş soluk ceza yazıldı. Vatandaş cezayı ödedi, ama gökyüzüne bakmayı bırakmadı. O da ayrıca yazıldı.', 'georgia.ttf', 33, 40, k.W-40, iki=True)
print('marti', k.y, k.H); k.bitir([('x', .5)], yirtik=.02, sari=1.6)

# ---------------------------------------------------------------- etkinlikler
k = K('konser', .255, .338, -.560, .130, 1.2, '#b9a77e', 'Konser ilanı')
KR, BR = '#1b2430', '#8e2a1c'
k.d.rectangle((26, 26, k.W-27, k.H-27), outline=KR, width=9)
k.y = 62; k.orta('KUBBE FİLARMONİ', 'ROCKB.TTF', 62, KR, 8, 1.15); k.orta('eksik kadroyla sunar', 'ROCKI.TTF', 40, KR, bosluk=1.5)
k.orta('SESSİZLİK', 'BERNHC.TTF', 250, BR, bosluk=1.1); k.orta('KONSERİ', 'BERNHC.TTF', 250, BR, bosluk=1.24)
c, y = k.W//2, k.y+4                                                     # telsiz keman
k.d.ellipse((c-300, y+10, c-120, y+176), fill=KR); k.d.ellipse((c-150, y-6, c+60, y+192), fill=KR); k.d.rectangle((c-200, y+40, c-100, y+146), fill=KR)
k.d.rectangle((c+40, y+82, c+300, y+104), fill=KR); k.d.ellipse((c+286, y+72, c+334, y+114), fill=KR)
for q in (-190, -168): k.d.arc((c+q-10, y+58, c+q+34, y+130), 90, 270, fill='#b9a77e', width=5)
k.y = y+218
k.blok('1.  Es  (uzun)\n2.  Es  (daha uzun)\n3.  Dinleyicinin isteği üzerine: Es', 'ROCK.TTF', 46, 150, k.W-60, KR, 1.3)
k.y += 14; k.cizgi(90, k.W-90, 5, KR, alt=16)
k.orta('Cumartesi 20.00, Orta Kat Halkevi', 'ROCKB.TTF', 45, KR); k.orta('Öksürük 1 soluk. Alkış yasaktır.', 'ROCK.TTF', 39, KR); k.orta('Çalgılarımız rehindedir.', 'ROCKI.TTF', 36, BR)
print('konser', k.y, k.H); k.bitir([('y', .5), ('x', .5)])

k = K('gulme', .175, .205, .205, .200, 2.0, '#c7b7a2', 'Kurs ilanı')
k.y = 46; k.orta('GÜLME KURSU', 'COOPBL.TTF', 106, '#2e4a3a', bosluk=1.2); k.orta('(başlangıç)', 'georgiai.ttf', 38, '#2e4a3a', bosluk=1.5)
c, y = k.W//2, k.y                                                       # ağız: sırayla açılan üç çizim
for i in range(3):
    x = c-220+i*220; k.d.ellipse((x-84, y, x+84, y+168), outline='#2e4a3a', width=7)
    for q in (-32, 32): k.d.ellipse((x+q-7, y+56, x+q+7, y+70), fill='#2e4a3a')
    if i == 0: k.d.line((x-36, y+118, x+36, y+118), fill='#2e4a3a', width=7)
    elif i == 1: k.d.arc((x-44, y+74, x+44, y+134), 20, 160, fill='#2e4a3a', width=7)
    else: k.d.pieslice((x-50, y+66, x+50, y+146), 0, 180, fill='#2e4a3a')
k.y = y+200
k.blok('Unutanlar ve hiç öğrenmemiş olanlar için.', 'georgiab.ttf', 36, 60, k.W-60, orta=True); k.y += 10
k.blok('1. hafta: ağız\n2. hafta: ses\n3. hafta: sebep (yer kalmadı)', 'georgia.ttf', 38, 130, k.W-40); k.y += 12
k.blok('Geçen dönem mezunlarımızdan ikisi hâlâ gülüyor. Durdurma kursu açılınca kendilerine haber verilecektir.', 'georgia.ttf', 31, 60, k.W-60, orta=True)
print('gulme', k.y, k.H); k.bitir([('y', .5)])

# ---------------------------------------------------------------- faturalar
k = K('nefes', .205, .250, -.300, .180, -.8, '#cfd0c4', 'Nefes faturası')
MV = '#23405c'
k.d.rectangle((0, 0, k.W, 128), fill=MV); k.y = 22; k.orta('EMANET', 'ROCKB.TTF', 74, '#d9dace', 22); k.y = 146
k.orta('NEFES FATURASI', 'BOD_B.TTF', 66, MV, 4, 1.25)
k.blok('Abone: Nefes Pansiyonu, 3. kat (32, 33, 34, 35)\nDönem: Kül', 'ROCK.TTF', 29, 50, k.W-50, MV, 1.35); k.y += 14
k.cizgi(50, k.W-50, 4, MV, alt=8)
TOP = 0
for a, n, t in (('Kalem', 'Adet', 'Soluk'), ('Gündüz nefesi', '14.200', 142), ('Gece nefesi', '7.150', 71), ('İç çekme (lüks)', '212', 106), ('Esneme (bulaşıcı)', '38', 38), ('Hıçkırık (yarım)', '12', 6), ('Tutulan nefes, gecikme', '4', 40), ('Rüyada koşma', '1', 9)):
    b = isinstance(t, str); f = ft('ROCKB.TTF' if b else 'ROCK.TTF', 32); TOP += 0 if b else t; t = str(t)
    k.d.text((56, k.y), a, font=f, fill=MV); k.d.text((590-k.d.textlength(n, f), k.y), n, font=f, fill=MV); k.d.text((k.W-56-k.d.textlength(t, f), k.y), t, font=f, fill=MV)
    k.y += 48; k.d.line((50, k.y, k.W-50, k.y), fill='#8b9aa3', width=2); k.y += 8
assert TOP == 412
k.y += 8; f = ft('ROCKB.TTF', 48); k.d.text((56, k.y), 'TOPLAM', font=f, fill=MV); k.d.text((k.W-56-k.d.textlength('412', f), k.y), '412', font=f, fill=MV); k.y += 72
k.blok('Son ödeme: dün.\nİtiraz için derin bir nefes alınız. Ücretlidir.\nÖdemeyen abonenin havası kesilmez, yalnız geri istenir.', 'ROCKI.TTF', 28, 50, k.W-50, MV, 1.36)
k.damga(k.W-140, 270, 'SON', 'İHTAR', cap=92, aci=17)
print('nefes', k.y, k.H); k.bitir([('y', .333), ('y', .667)], sari=.7)

k = K('gider', .120, .222, -.010, .185, -2.2, '#d3cdb9', 'Ortak gider fişi')
k.y = 40; k.orta('NEFES PANSİYONU', 'consolab.ttf', 44); k.orta('ORTAK GİDERLER, 3. KAT', 'consola.ttf', 34, bosluk=1.7)
for a, t in (('Koridora yağan kar', '18'), ('Akan su, arıtılmamış', '7'), ('Kova aşınma payı', '3'), ('Ampulün titremesi', '5'), ('Sessizlik, 23-07 arası', '12'), ('Örülen kapı, tuğlası', '40'), ('Merdiven, çıkış', '0'), ('Merdiven, iniş', '15')):
    f = ft('consola.ttf', 31); w = k.d.textlength(t, f); k.d.text((34, k.y), a, font=f, fill=M); k.d.text((k.W-34-w, k.y), t, font=f, fill=M)
    x = 34+k.d.textlength(a, f)+10
    while x < k.W-34-w-16: k.d.text((x, k.y), '.', font=f, fill=M); x += 14
    k.y += 47
k.cizgi(34, k.W-34, 3, ust=6, alt=10); f = ft('consolab.ttf', 42); k.d.text((34, k.y), 'Daire başı', font=f, fill=M); k.d.text((k.W-34-k.d.textlength('25', f), k.y), '25', font=f, fill=M); k.y += 76
k.blok('Kardan kiracı kirasını yine ödemedi. Payı ötekilere bölünmüştür.\nErimesi beklenmektedir.', 'consola.ttf', 28, 34, k.W-34, aralik=1.32)
k.y += 22; k.orta('Fiş değil, hatıradır.', 'consola.ttf', 28)
print('gider', k.y, k.H); k.bitir([('y', .5)], yirtik=.025)

# ---------------------------------------------------------------- yönetim, kayıp, satılık
k = K('merdiven', .205, .252, .455, .175, -1.0, '#d6cfbc', 'Yönetim duyurusu')
k.y = 60; k.orta('NEFES PANSİYONU YÖNETİMİ', 'georgia.ttf', 36, ara=3, bosluk=1.5); k.cizgi(60, k.W-60, 4, alt=26)
k.orta('KİRACILARIN DİKKATİNE', 'georgiab.ttf', 56, bosluk=1.6)
k.blok('Merdivenimizin iniş yönü haczedilmiştir. Çıkış yönü borçsuzdur, kullanılabilir.', 'georgia.ttf', 36, 60, k.W-60, iki=True); k.y += 20
for n, m in (('1.', 'Basamaklar gece yarısından sabah altıya kadar yalnız çıkmaya yarar.'), ('2.', 'İnen kiracı, çıktığını beyan etse dahi inmiş sayılır.'), ('3.', 'Yuvarlanmak da inmektir.'), ('4.', 'Acil hâllerde bir üst kata çıkıp beklenir. Üst kat geçen kış haczedilmiştir.')):
    y = k.y; k.d.text((60, y), n, font=ft('georgiab.ttf', 34), fill=M); k.blok(m, 'georgia.ttf', 34, 116, k.W-60); k.y += 10
k.y += 20; k.blok('Anlayışınız kayda geçmiştir.', 'georgiai.ttf', 34, 60, k.W-60)
k.damga(k.W-200, k.H-180, 'HACİZ', 'EMANET', cap=128, aci=-12)
print('merdiven', k.y, k.H); k.bitir([('y', .5)], sari=.8)

k = K('golge', .200, .275, .745, .165, 1.7, '#d4cdbd', 'Kayıp ilanı')
k.y = 40; k.orta('KAYIP', 'impact.ttf', 176, bosluk=1.2)
c, y = k.W//2, k.y+10                                                    # aranan: yere uzanan gölge
g = Image.new('L', (k.W, k.H), 0); d = ImageDraw.Draw(g)
d.ellipse((c-44, y, c+44, y+100), fill=235); d.polygon([(c-30, y+88), (c+30, y+88), (c+88, y+128), (c+66, y+300), (c+34, y+300), (c+22, y+430), (c+2, y+430), (c, y+300), (c-14, y+430), (c-36, y+430), (c-44, y+300), (c-70, y+290), (c-88, y+128)], fill=235)
g = g.transform(g.size, Image.AFFINE, (1, .34, -.34*(y+215), 0, 1, 0), Image.BICUBIC).filter(ImageFilter.GaussianBlur(5)); k.im.paste('#2b2a2c', (0, 0), g)
k.y = y+450; k.orta('GÖLGE', 'georgiab.ttf', 62, bosluk=1.25)
k.blok('Salı akşamı sokak lambasının altında görüldü. Boyu saate göre değişir. Uzun olduğu saatlerde biraz kibirlidir. Çağırmayınız, lamba tutunuz.', 'georgia.ttf', 29, 56, k.W-56, orta=True)
h = 176; n = 8; b = k.W/n; k.d.line((0, k.H-h, k.W, k.H-h), fill='#9a9384', width=2)     # koparılacak uçlar
for i in range(n):
    if i in (2, 5): ImageDraw.Draw(k.a).rectangle((i*b+3, k.H-h+int(r.integers(4, 20)), (i+1)*b-3, k.H), fill=0); continue
    e = Image.new('L', (h, int(b)), 0); ImageDraw.Draw(e).text((22, b/2-20), '32 numara', font=ft('georgia.ttf', 29), fill=255); e = e.rotate(90, expand=True)
    k.im.paste(M, (int(i*b), k.H-h), e); ImageDraw.Draw(k.a).line((i*b, k.H-h+6, i*b, k.H), fill=0, width=3)
print('golge', k.y, k.H-h); k.bitir()

k = K('agustos', .150, .092, -.600, -.215, -2.8, '#cdbb72', 'Satılık ilanı')
k.y = 34; k.orta('ACELE SATILIK', 'ROCKEB.TTF', 74, bosluk=1.2); k.orta('AZ KULLANILMIŞ AĞUSTOS', 'ROCKB.TTF', 45, bosluk=1.45)
k.blok('Yirmi altı günü duruyor. Beş günü yağmurlu geçti, fiyattan düşülür. Kokusu yerinde. Görmek isteyen hava kararınca gelsin, gündüz belli oluyor.', 'ROCK.TTF', 30, 40, k.W-40, orta=True)
print('agustos', k.y, k.H); k.bitir(leke=False)

# ---------------------------------------------------------------- broşür
k = K('brosur', .270, .200, -.262, -.170, 1.5, '#c9cfc8', 'Emanet broşürü')
YS = '#2f5148'; b = k.W/3
k.d.rectangle((0, 0, k.W, 104), fill=YS); k.y = 20; k.orta('NEFESİNİ BİLEREK AL', 'GILB____.TTF', 62, '#dfe3da', 6)
for i, (bas, m) in enumerate((('AL', 'Yalnız ihtiyacın kadar. Derin nefes, derin borçtur.'), ('BEKLET', 'En çok dört saniye. Beşinci saniyeden sonra faiz işler.'), ('GERİ VER', 'Verdiğin hava senin değildir. Arkasından bakma.'))):
    x0, x1 = i*b, (i+1)*b; cx = (x0+x1)/2; y = 150
    k.d.ellipse((cx-100, y, cx+100, y+200), outline=YS, width=8)
    if i == 0:
        for q in (-46, 0, 46): k.d.line((cx+q, y+30, cx+q*.35, y+106), fill=YS, width=8)
        k.d.polygon([(cx-26, y+100), (cx+26, y+100), (cx, y+156)], fill=YS)
    elif i == 1: k.d.rectangle((cx-40, y+52, cx-14, y+148), fill=YS); k.d.rectangle((cx+14, y+52, cx+40, y+148), fill=YS)
    else:
        for q in (-46, 0, 46): k.d.line((cx+q*.35, y+100, cx+q, y+172), fill=YS, width=8)
        k.d.polygon([(cx-26, y+100), (cx+26, y+100), (cx, y+42)], fill=YS)
    k.y = 384; k.orta(bas, 'GILB____.TTF', 58, YS, 3, 1.3, x0, x1); k.blok(m, 'GIL_____.TTF', 34, x0+30, x1-30, YS, 1.22, orta=True)
k.y = k.H-150; k.cizgi(40, k.W-40, 3, YS, alt=14); k.orta('Son nefes peşin ödenir. Kalanlarınız için taksit yapılır.', 'GILI____.TTF', 38, YS); k.orta('EMANET HALK SAĞLIĞI', 'GILB____.TTF', 30, YS, 5)
print('brosur', k.y, k.H); k.bitir([('x', 1/3), ('x', 2/3)], sari=.6)

# ---------------------------------------------------------------- şikâyetler ve Rauf Bey'in raporu
k = K('ust', .165, .190, .055, -.160, -1.8, '#d5d0c2', 'Şikâyet')
for y in range(150, k.H-20, 62): k.d.line((0, y, k.W, y), fill='#a9b4bd', width=2)
k.d.line((74, 0, 74, k.H), fill='#c08a84', width=2)
k.y = 98; k.blok('Üst katımda biri bütün gece yürüyor. Üst kat geçen kış haczedildi. Tavanın üstünde gökyüzü var.\nYürüyen her kimse terlik giysin.\n                    No 33', 'segoepr.ttf', 40, 92, k.W-24, '#26345c', 1.55, titre=.7)
k.y += 6; k.blok('Bakıldı. Adımların kirası düzenli yatıyor. İşlem yapılmadı. Yönetim', 'BRUSHSCI.TTF', 47, 92, k.W-24, '#8e241c', 1.24, titre=.4)
print('ust', k.y, k.H); k.bitir([('y', .5)])

k = K('aralik', .150, .182, .345, -.155, 2.6, '#cfc8b4', 'Şikâyet')
for y in range(0, k.H, 42): k.d.line((0, y, k.W, y), fill='#bdb9aa', width=1)
for x in range(0, k.W, 42): k.d.line((x, 0, x, k.H), fill='#bdb9aa', width=1)
k.y = 54; k.blok('34’ün kapı aralığı hakkında:\nDört santimdi. Dün ölçtüm, beş. Bir şey çıkmıyor ama cereyan soru sorar gibi esiyor.\nDurdurulsun. Durmuyorsa aralık da kira ödesin.', 'LHANDW.TTF', 38, 44, k.W-36, '#3a3836', 1.42, titre=.6)
k.y += 10; k.blok('Beni ölçmeyin. Üşüyorum. 34', 'Inkfree.ttf', 48, 60, k.W-30, '#5a4a30', 1.25, titre=1.1)
print('aralik', k.y, k.H); k.bitir()

k = K('hava', .205, .146, .690, -.165, -1.2, '#cbc3ad', 'Hava raporu')
k.y = 34; k.orta('HAVA RAPORU', 'segoescb.ttf', 62, '#1f2c33', bosluk=1.5)
k.blok('Yarın: kış.\nÖbür gün: kış.\nDaha ötesini söylemem, umut sanıyorsunuz.\nKoridor: yer yer tavan, doğuda açık gökyüzü.', 'segoesc.ttf', 39, 50, k.W-30, '#1f2c33', 1.5, titre=.5)
k.blok('Rauf', 'segoesc.ttf', 50, k.W-230, k.W-20, '#1f2c33', 1.2, titre=.5)
print('hava', k.y, k.H); k.bitir([('x', .5)])

json.dump(KAGIT, open('veri/koridor_pano.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
# mantarın üstünde deneme dizilişi
if __name__ == '__main__':
    import sys
    if len(sys.argv) > 1:
        P = 1500; on = Image.new('RGB', (int(2.06*P), int(.90*P)), '#8a6a45')
        for q in KAGIT:
            i = Image.open(f"gorsel/kp_{q['ad']}.png").resize((int(q['en']*P), int(q['boy']*P)), Image.LANCZOS).rotate(q['aci'], Image.BICUBIC, True)
            on.paste(i, (int((q['x']+1.03)*P-i.width/2), int((.45-q['y'])*P-i.height/2)), i)
        on.save(sys.argv[1])
