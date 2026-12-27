"""Dairedeki gazetenin altı sayfası. Metin veri/gazete.json, sonuç gorsel/gazete_1..6.png.
Kullanım (proje klasöründe): python araclar/gazete_bas.py"""
import json, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
F = 'C:/Windows/Fonts/'; W, H = 1536, 2304; K = 64; ARA = 34; MUR = 26
r = np.random.default_rng(35)
_f = {}
def yt(f, b):
    if (f, b) not in _f: _f[f, b] = ImageFont.truetype(F + f, b)
    return _f[f, b]
METIN, KALIN, EGIK = 'georgia.ttf', 'georgiab.ttf', 'georgiai.ttf'
def denetle(f, m): # yazı tipinde olmayan harf basılmasın
    t = yt(f, 40); yok = bytes(t.getmask('\u0a7f'))
    for c in set(m) - {' '}: assert bytes(t.getmask(c)) != yok, (f, c)
SES = 'aeıioöuüâîûAEIİOÖUÜÂÎÛ'
def hece(k): # Türkçe heceleme: ünlüden önceki tek ünsüz öteki heceye geçer
    y = []
    for i in range(2, len(k) - 1):
        if k[i].isalpha() and k[i] not in SES and k[i + 1] in SES and any(c in SES for c in k[:i]) and k[:i].isalpha(): y.append(i)
        elif k[i] in SES and k[i - 1] in SES and k[:i + 1].isalpha(): y.append(i)
    return y
def satirla(d, m, t, en, bol=True):
    st, s = [], ''; kel = m.split(); i = 0
    while i < len(kel):
        k = kel[i]; a = (s + ' ' + k).strip()
        if d.textlength(a, font=t) <= en: s = a; i += 1; continue
        if bol and s:
            dolu = d.textlength(s, font=t)
            for p in reversed(hece(k)):
                if len(k) - p >= 3 and d.textlength(s + ' ' + k[:p] + '-', font=t) <= en and en - dolu > t.size * 1.6:
                    s += ' ' + k[:p] + '-'; kel[i] = k[p:]; break
        assert s, k
        st.append(s); s = ''
    return st + [s]
def satir_yaz(d, x, y, s, t, en, iki):
    kel = s.split()
    if iki and len(kel) > 1:
        bos = (en - sum(d.textlength(k, font=t) for k in kel)) / (len(kel) - 1)
        for k in kel: d.text((x, y), k, font=t, fill=MUR); x += d.textlength(k, font=t) + bos
    else: d.text((x, y), s, font=t, fill=MUR)
def parag(d, x, y, m, f, b, en, ara, girinti=0, ciz=True):
    t = yt(f, b); st = satirla(d, m, t, en)
    for i, s in enumerate(st):
        if ciz: satir_yaz(d, x, y, s, t, en, i < len(st) - 1)
        y += ara
    return y
def ortali(d, m, f, b, en, x, y, ara, ciz=True):
    t = yt(f, b)
    # satırlar dengeli dursun
    n = len(satirla(d, m, t, en, False)); e = en
    uzun = max(d.textlength(k, font=t) for k in m.split())
    while e - 8 > max(en * .5, uzun) and len(satirla(d, m, t, e - 8, False)) == n: e -= 8
    for s in satirla(d, m, t, e, False):
        if ciz: d.text((x + en / 2, y), s, font=t, fill=MUR, anchor='ma')
        y += ara
    return y
def tram(g, w, h): # gazete fotoğrafı: 45 derece tram noktaları
    g = np.asarray(g.resize((w, h), Image.LANCZOS), float) / 255; g = np.clip((g - g.min()) / (np.percentile(g, 99) - g.min()), 0, 1) ** .72
    yy, xx = np.mgrid[0:h, 0:w]; p = 4.3; a = (xx + yy) / p * np.pi / 1.414; c = (xx - yy) / p * np.pi / 1.414
    e = .5 + .25 * (np.cos(a) + np.cos(c)); return Image.fromarray((np.clip((g * 1.08 - e) * 3.2 + .5, 0, 1) * 215 + 18).astype('u1'))
def gur(n, m, w=W, h=H): return np.asarray(Image.fromarray((r.random((n, m)) * 255).astype('u1')).resize((w, h), Image.BICUBIC), float) / 255

def foto_mac():
    w, h = 1500, 900; yy, xx = np.mgrid[0:h, 0:w]
    a = np.where(yy < 430, 34 + 18 * gur(12, 22, w, h) + 26 * (r.random((h // 9, w // 9)).repeat(9, 0).repeat(9, 1)[:h, :w] if (h % 9 == 0 and w % 9 == 0) else gur(90, 150, w, h)), 0)
    c = 92 + 26 * (((xx - 750) / (yy - 300 + 1e-3) * 1.2 % 1) > .5) + (yy - 430) * .06 + 34 * gur(200, 260, w, h); a = np.where(yy >= 430, c, a) # tribün, çizgili çim
    im = Image.fromarray(np.clip(a, 0, 255).astype('u1')).filter(ImageFilter.GaussianBlur(2.4)); d = ImageDraw.Draw(im)
    sol, sag, ust, alt = 210, 1290, 120, 610
    ag = Image.new('L', (w, h), 0); g = ImageDraw.Draw(ag)
    for i in range(0, 46): x = sol + (sag - sol) * i / 45; g.line((x, ust, 750 + (x - 750) * .86, alt - 60), fill=120, width=2)
    for i in range(0, 20): y = ust + (alt - 60 - ust) * i / 19; e = .14 * i / 19 * 540; g.line((sol + e, y, sag - e, y + 5 * np.sin(i)), fill=120, width=2)
    im.paste(205, (0, 0), ag)
    d.line((0, 640, w, 640), fill=232, width=9)                                    # kale çizgisi
    for q in ((sol, ust - 6, sol, 640), (sag, ust - 6, sag, 640), (sol - 8, ust, sag + 8, ust)): d.line(q, fill=244, width=17)
    # kaleci: ayakları havada, sırtüstü inerken (dört kat büyük çizilip küçültülür)
    B = Image.new('LA', (w * 2, h * 2), (0, 0)); e = ImageDraw.Draw(B)
    def uzuv(n, k0, k1, renk): # incelen kol, bacak
        for i in range(61):
            t = i / 60 * (len(n) - 1); j = min(int(t), len(n) - 2); u = t - j; x = n[j][0] + (n[j + 1][0] - n[j][0]) * u; y = n[j][1] + (n[j + 1][1] - n[j][1]) * u; q = k0 + (k1 - k0) * i / 60
            e.ellipse((2 * (x - q), 2 * (y - q), 2 * (x + q), 2 * (y + q)), fill=(renk, 255))
    d.ellipse((400, 700, 980, 748), fill=50)
    uzuv([(520, 560), (420, 500), (360, 420)], 25, 17, 205); uzuv([(362, 420), (345, 392)], 24, 27, 250)          # arka kol, eldiven
    uzuv([(735, 590), (850, 520), (930, 405)], 35, 19, 190); uzuv([(930, 405), (946, 380), (985, 372)], 20, 15, 35) # arka bacak, krampon
    uzuv([(520, 575), (620, 610), (730, 600)], 62, 47, 238); uzuv([(720, 600), (775, 578)], 50, 44, 70)            # gövde, şort
    uzuv([(745, 600), (880, 600), (985, 500)], 38, 20, 226); uzuv([(985, 500), (1000, 474), (1040, 462)], 21, 15, 28)
    uzuv([(535, 545), (600, 455), (560, 350)], 26, 17, 246); uzuv([(560, 350), (552, 318)], 25, 28, 255)
    uzuv([(470, 585), (440, 590)], 24, 24, 168)                                                                  # boyun
    e.ellipse((752, 1090, 896, 1250), fill=(176, 255)); e.pieslice((744, 1084, 900, 1256), 100, 300, fill=(34, 255)) # baş, saç
    e.ellipse((836, 1140, 850, 1154), fill=(25, 255)); e.ellipse((846, 1180, 880, 1216), fill=(30, 255))          # göz, açık ağız
    e.text((1170, 1180), '1', font=yt(KALIN, 110), fill=(45, 255), anchor='mm')
    B = B.resize((w, h), Image.LANCZOS); gl = np.asarray(B.getchannel('L'), float) * (1.06 - .34 * np.clip((yy - 330) / 330, 0, 1)); gl = Image.fromarray(np.clip(gl, 0, 255).astype('u1'))
    kon = B.getchannel('A').filter(ImageFilter.MaxFilter(7)); im.paste(24, (0, 0), kon); im.paste(gl, (0, 0), B.getchannel('A'))
    for x in (1010, 1050, 1090): d.arc((x - 330, 690, x - 90, 740), 200, 340, fill=60, width=5)
    d.ellipse((1086, 548, 1162, 624), fill=236); d.ellipse((1112, 572, 1138, 598), fill=40)
    for q in ((1088, 576, 1104, 596), (1146, 580, 1160, 600), (1118, 548, 1134, 556), (1116, 614, 1134, 622)): d.ellipse(q, fill=50)
    d.ellipse((1080, 632, 1180, 652), fill=70)
    a = np.asarray(im.filter(ImageFilter.GaussianBlur(1.5)), float); n = r.random((h, w)); a[n > .9992] = 235
    return Image.fromarray(a.astype('u1')).filter(ImageFilter.GaussianBlur(1.1))
def foto_eylem():
    im = Image.open('araclar/gazete/sokak.png').convert('L').resize((1500, 1031), Image.LANCZOS)
    def pankart(m, x, y, aci, b, sop):
        t = yt('georgiab.ttf', b); s = Image.new('LA', (900, 900), (0, 0)); d = ImageDraw.Draw(s); q = d.textbbox((450, 450), m, font=t, anchor='mm', align='center')
        d.rectangle((444, 450, 455, 450 + sop), fill=(58, 255)); d.rectangle((q[0] - 22, q[1] - 16, q[2] + 22, q[3] + 18), fill=(226, 255), outline=(90, 255), width=3); d.multiline_text((450, 450), m, font=t, anchor='mm', align='center', fill=(20, 255))
        s = s.rotate(aci, resample=Image.BICUBIC); g = Image.new('L', im.size, 0); g.paste(70, (x - 450 + 14, y - 450 + 14), s.getchannel('A')); im.paste(30, (0, 0), g.filter(ImageFilter.GaussianBlur(7))); im.paste(s.getchannel('L'), (x - 450, y - 450), s.getchannel('A'))
    pankart('NEFES\nBİZİM', 330, 560, 9, 54, 330); pankart('BORÇ\nÖLMEZ', 1130, 850, -74, 48, 260); pankart('YETER', 720, 880, 97, 56, 240)
    d = ImageDraw.Draw(im)
    for x, y in ((520, 830), (556, 846), (930, 760), (1290, 730), (1322, 742), (190, 905)): d.ellipse((x, y, x + 46, y + 17), fill=22); d.ellipse((x + 4, y - 9, x + 24, y + 9), fill=30) # kalan ayakkabılar
    return im.filter(ImageFilter.GaussianBlur(1.0))

def kisi(im, sx, sy, boy, x, y, ay=1.6): # karşı apartmanın insanlarından biri
    k = Image.open('gorsel/karsi_kisi.png').convert('RGBA'); hx, hy = k.width / 8, k.height / 8
    c = k.crop((int(hx * sx), int(hy * sy), int(hx * (sx + 1)), int(hy * (sy + 1)))); r3 = np.asarray(c.convert('RGB'), float).max(2); al = Image.fromarray(np.where(r3 > 12, 255, 0).astype('u1')).filter(ImageFilter.MedianFilter(5)); bb = al.getbbox()
    l = Image.fromarray(np.clip(np.asarray(c.convert('L'), float) * ay + 14, 0, 255).astype('u1')).crop(bb); al = al.crop(bb); n = (int(l.width * boy / l.height), boy); l, al = l.resize(n, Image.LANCZOS), al.resize(n, Image.LANCZOS); im.paste(l, (int(x - n[0] / 2), int(y - boy)), al)
def foto_yurt():
    w, h = 1500, 900; yy, xx = np.mgrid[0:h, 0:w].astype(float); R = np.hypot(xx - 760, (yy - 470) * 1.1)
    a = 20 + 100 * np.exp(-(R / 430) ** 1.5) + 14 * (gur(20, 30, w, h) - .5); im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); d = ImageDraw.Draw(im)
    for x in (30, 1070): # ranzalar
        for y in (300, 640): d.rectangle((x, y, x + 400, y + 26), fill=16); d.rectangle((x + 8, y - 44, x + 392, y), fill=88 if y > 400 else 66); d.rectangle((x + (14 if x < 500 else 300), y - 74, x + (100 if x < 500 else 386), y - 40), fill=120)
        for q in (x, x + 388): d.rectangle((q, 150, q + 14, 800), fill=12)
        for q in range(6): d.line((x + 330, 340 + q * 50, x + 388, 340 + q * 50), fill=12, width=7)
    d.line((470, 130, 1060, 130), fill=20, width=5)                                             # ipte tek çorap, havlu
    d.polygon([(560, 130), (596, 130), (596, 206), (634, 222), (628, 244), (572, 236), (560, 210)], fill=236); d.polygon([(880, 130), (980, 130), (976, 262), (884, 262)], fill=196)
    for y in (150, 232, 244): d.line((884, y, 978, y), fill=120, width=4)
    d.rectangle((0, 800, w, h), fill=26)
    kisi(im, 3, 1, 440, 545, 846, 1.5); kisi(im, 4, 3, 330, 330, 838, 1.6); kisi(im, 1, 3, 390, 770, 846, 1.2); kisi(im, 0, 6, 330, 1010, 838, 1.6); kisi(im, 7, 1, 440, 1240, 846, 1.5)
    d.rectangle((640, 846, 900, 872), fill=60); d.ellipse((560, 806, 650, 850), fill=225); d.ellipse((568, 804, 642, 822), fill=60) # makarna tası
    for i in range(6): d.arc((572 + i * 10, 786, 600 + i * 10, 822), 180, 350, fill=240, width=4)
    d.polygon([(1080, 790), (1150, 790), (1140, 866), (1090, 866)], fill=150); d.arc((1080, 740, 1150, 840), 180, 360, fill=170, width=5)   # boş kova
    G = np.asarray(im, float); P = np.hypot(xx - 810, yy - 492); G = np.maximum(G, 150 * np.exp(-P / 95)); G = np.maximum(G, 255 * np.exp(-(P / 46) ** 6)); return Image.fromarray(np.clip(G, 0, 255).astype('u1')).filter(ImageFilter.GaussianBlur(1.2))
def foto_gok():
    w, h = 1500, 900; yy, xx = np.mgrid[0:h, 0:w].astype(float); R = np.hypot((xx - 750) / 1.25, yy - 1150)
    a = 60 + 125 * np.clip((yy - 60) / 700, 0, 1) + 70 * (gur(7, 11, w, h) - .5) + 40 * (gur(24, 34, w, h) - .5)
    im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); d = ImageDraw.Draw(im)
    for q in (560, 700, 850, 1010): d.ellipse((750 - q * 1.25, 1150 - q, 750 + q * 1.25, 1150 + q), outline=38, width=9)   # kubbenin kaburgaları
    for t in np.linspace(-1.15, 1.15, 13): d.line((750 + 500 * 1.25 * np.sin(t), 1150 - 500 * np.cos(t), 750 + 1300 * 1.25 * np.sin(t), 1150 - 1300 * np.cos(t)), fill=38, width=7)
    def kose(r, t): return (750 + r * 1.25 * np.sin(t), 1150 - r * np.cos(t))
    g = np.linspace(-1.15, 1.15, 13); t0, t1 = g[7], g[8]; t2 = g[9]
    d.polygon([kose(850, t0), kose(1010, t0), kose(1010, t1), kose(850, t1)], fill=6, outline=240)
    o = [kose(850, t1), kose(1010, t1), kose(1010, t2), kose(850, t2)]; m = Image.new('L', (w, h), 0); ImageDraw.Draw(m).polygon(o, fill=255) # kareli masa örtüsü
    im.paste(Image.fromarray(np.where(((xx + yy * .2) // 26 + (yy - xx * .2) // 26) % 2, 236, 96).astype('u1')), (0, 0), m); d.polygon(o, outline=250)
    p = kose(850, (t0 + t1) / 2); b = np.array([[610., 905], [690, 905]]); u = np.array([[p[0] - 24, p[1] - 26], [p[0] + 24, p[1] - 22]]) # merdiven
    for i in range(2): d.line((*b[i], *u[i]), fill=8, width=11)
    for i in range(1, 22):
        if i not in (9, 10): c = 1 - (1 - i / 22) ** 1.0; d.line((*(b[0] + (u[0] - b[0]) * c), *(b[1] + (u[1] - b[1]) * c)), fill=8, width=8)
    c = b.mean(0) + (u.mean(0) - b.mean(0)) * .60; kisi(im, 3, 3, 270, c[0] + 6, c[1] + 40)          # merdivendeki usta
    d.rectangle((0, 868, w, h), fill=30); kisi(im, 2, 1, 330, 420, 892); kisi(im, 4, 1, 330, 1130, 892); kisi(im, 0, 1, 330, 1290, 892)
    return im.filter(ImageFilter.GaussianBlur(1.2))
def foto_kursu():
    w, h = 1500, 900; yy, xx = np.mgrid[0:h, 0:w].astype(float)
    a = 70 + 95 * np.exp(-(((xx - 750) / 430) ** 2 + ((yy - 330) / 330) ** 2)) + 16 * np.sin(xx / 21) * (yy < 700) + 24 * (gur(16, 24, w, h) - .5)
    im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); d = ImageDraw.Draw(im)
    d.rectangle((210, 40, 1290, 150), fill=232); d.text((750, 95), 'BİZE TEŞEKKÜRLER, BİZDEN', font=yt(KALIN, 62), fill=24, anchor='mm')
    for y in (150,): d.line((210, y, 210, y - 110), fill=30, width=5)
    d.polygon([(560, 700), (592, 470), (690, 428), (750, 452), (810, 428), (908, 470), (940, 700)], fill=30)            # palto
    d.polygon([(692, 430), (750, 560), (712, 600), (655, 446)], fill=58); d.polygon([(808, 430), (750, 560), (788, 600), (845, 446)], fill=58)
    d.polygon([(706, 432), (794, 432), (750, 552)], fill=238); d.polygon([(742, 462), (758, 462), (764, 540), (750, 556), (736, 540)], fill=20)
    d.ellipse((700, 412, 800, 446), fill=12, outline=225, width=5)                                                      # boş yaka: yetkilinin başı yok
    d.ellipse((622, 292, 878, 346), fill=22); d.pieslice((666, 196, 834, 380), 180, 360, fill=26); d.rectangle((666, 286, 834, 314), fill=26); d.rectangle((666, 288, 834, 308), fill=120) # havada duran şapka
    for x, s in ((520, 1), (980, -1)):                                                                                   # kendi elini sıkıyor
        d.line((750 - s * 175, 520, x, 640), fill=30, width=62)
    d.line((520, 640, 716, 610), fill=36, width=54); d.line((980, 640, 784, 610), fill=36, width=54); d.ellipse((690, 574, 764, 640), fill=215); d.ellipse((738, 578, 812, 644), fill=196)
    for i in range(3): d.line((736 + i * 14, 584 + i * 6, 748 + i * 14, 628), fill=110, width=3)
    d.polygon([(500, 668), (1000, 668), (960, 900), (540, 900)], fill=104); d.rectangle((484, 652, 1016, 682), fill=140); d.ellipse((690, 712, 810, 832), outline=226, width=8); d.text((750, 772), '1', font=yt(KALIN, 84), fill=230, anchor='mm')
    for x in (610, 890): d.line((x, 654, x + (750 - x) * .34, 560), fill=14, width=6); d.ellipse((x + (750 - x) * .34 - 15, 528, x + (750 - x) * .34 + 15, 574), fill=16)
    for i, x in enumerate(range(20, 1500, 176)):                                                                         # önde alkışlayan şapkalar
        y = 836 + 16 * (i % 2); d.ellipse((x - 88, y + 34, x + 88, y + 200), fill=16); d.ellipse((x - 66, y - 6, x + 66, y + 24), fill=10); d.pieslice((x - 42, y - 58, x + 42, y + 62), 180, 360, fill=12)
        if x < 420 or x > 1060: d.ellipse((x + 40, y - 96, x + 74, y - 44), fill=214); d.ellipse((x + 62, y - 92, x + 94, y - 42), fill=190)
    return im.filter(ImageFilter.GaussianBlur(1.3))

def kutu(d, x, y, en, q, b, ara, ciz=True, ince=False):
    y0 = y; y += 12 if ince else 16; bb = 48 if q.get('buyuk') else (32 if ince else 34); ic = 16; e = en - 2 * ic
    y = ortali(d, q['baslik'], KALIN, bb, e, x + ic, y, int(bb * 1.14), ciz) + 8
    if ciz: d.line((x + en / 2 - 46, y, x + en / 2 + 46, y), fill=MUR, width=2)
    y += 12
    for a, c in q.get('satir', []):
        t, u = yt(METIN, b), yt(KALIN, b)
        if ciz:
            d.text((x + ic, y), a, font=t, fill=MUR); d.text((x + en - ic, y), c, font=u, fill=MUR, anchor='ra'); s0, s1 = x + ic + d.textlength(a, font=t) + 8, x + en - ic - d.textlength(c, font=u) - 8
            for i in np.arange(s0, s1, 9): d.ellipse((i, y + b, i + 2, y + b + 2), fill=70)
            assert s1 > s0, a
        y += ara + 2
    y += 6 if q.get('satir') else 0
    for m in q['metin']: y = parag(d, x + ic, y, m, METIN, b, e, ara, 0, ciz) + 9
    y += 6
    if ciz: d.rectangle((x, y0, x + en, y), outline=MUR, width=2)
    return y

def q_bb(q, ilk): return 104 if ilk else 128 if q.get('kisa') else 96 if q.get('ilanlar') else 66 if len(q['baslik']) > 80 else 72
def fotograf(q): return {'gazete_1': foto_mac, 'gazete_2': foto_eylem, 'gazete_3': foto_yurt, 'gazete_4': foto_gok, 'gazete_6': foto_kursu}[q['ad']]()
def kirp(f, w, h, ust=.5):
    o = w / h; w0, h0 = f.size
    if w0 / h0 > o: c = (w0 - h0 * o) / 2; return f.crop((int(c), 0, int(w0 - c), h0))
    c = h0 - w0 / o; return f.crop((0, int(c * ust), w0, int(h0 - c * (1 - ust))))
def kisa(im, d, q, y, en):
    """Kısa sayfa: bütün eninde fotoğraf, iri yazılı üç sütun, altta iki kutu."""
    s = (en - 2 * ARA) // 3; t = yt(METIN, 33); ha = 44; e = (en - 22) // 2
    ky = max(kutu(d, 0, 0, e, z, 30, 40, False) for z in q['kutular']); dip = H - 64 - ky
    for i, z in enumerate(q['kutular']): kutu(d, K + i * (e + 22), dip, e, z, 30, 40)
    n = max(len(satirla(d, m, t, s)) for m in q['haber']) * ha; fh = int(dip - 40 - n - 60 - y)
    im.paste(tram(kirp(fotograf(q), en, fh), en, fh), (K, y)); d.rectangle((K, y, K + en, y + fh), outline=MUR, width=2); y += fh + 10
    d.text((K, y), q['foto'], font=yt(EGIK, 27), fill=MUR); y += 54
    for i, m in enumerate(q['haber']):
        parag(d, K + i * (s + ARA), y, m, METIN, 33, s, ha)
        if i: d.line((K + i * (s + ARA) - ARA / 2, y, K + i * (s + ARA) - ARA / 2, y + n), fill=110, width=1)
    print(q['ad'], 'foto', en, fh); return im
def ilanlar(im, d, q, y, en):
    """Küçük ilanlar: üç sütun, ortada bütün kareleri dolu bir bulmaca."""
    s = (en - 2 * ARA) // 3; b = q['bulmaca']; n = 11; kr = 62; g = n * kr; dip = H - 62
    def ilan(x, y, z, ciz, pt, bosluk):
        y = ortali(d, z[0], KALIN, pt + 8, s, x, y, int((pt + 8) * 1.2), ciz) + 4; y = parag(d, x, y, z[1], METIN, pt, s, round(pt * 1.32), 0, ciz) + bosluk
        if ciz: d.line((x + s / 2 - 30, y - bosluk / 2, x + s / 2 + 30, y - bosluk / 2), fill=MUR, width=2)
        return y
    L = q['liste']; by = y + 16; bh = g + 150
    d.rectangle((K, y, K + en, y + bh), outline=MUR, width=3); d.text((K + 30, by + 4), b['baslik'], font=yt(KALIN, 46), fill=MUR)
    gy = by + 78
    for j in range(n):
        for i in range(n):
            dolu = not (j == 5 and i == 5); c = (K + 30 + i * kr, gy + j * kr, K + 30 + (i + 1) * kr, gy + (j + 1) * kr); d.rectangle(c, fill=34 if dolu else 255, outline=255 if dolu else MUR, width=2)
    d.rectangle((K + 28, gy - 2, K + 32 + g, gy + g + 2), outline=MUR, width=4); d.text((K + 36 + 5 * kr, gy + 5 * kr + 2), '1', font=yt(METIN, 22), fill=MUR)
    x = K + g + 74; w = K + en - 28 - x; yy = gy - 8
    for ad, k in (('Soldan sağa', 'sol'), ('Yukarıdan aşağıya', 'alt')):
        d.text((x, yy), ad, font=yt(KALIN, 38), fill=MUR); yy += 60
        for m in b[k]: yy = parag(d, x, yy, m, METIN, 34, w, 45) + 10
        yy += 24
    for m in b['metin']: yy = parag(d, x, yy, m, EGIK, 34, w, 45)
    assert yy < y + bh, yy
    y += bh + 30
    for pt in range(38, 22, -1): # üç sütuna sırayla, en büyük punto
        S = [[], [], []]; h = [0, 0, 0]
        for z in L: k = int(np.argmin(h)); S[k].append(z); h[k] += ilan(0, 0, z, False, pt, 34)
        if max(h) - 34 <= dip - y: break
    for k in range(3):
        x = K + k * (s + ARA); ek = (dip - y - h[k] + 34) / max(len(S[k]) - 1, 1); yy = y
        for i, z in enumerate(S[k]): yy = ilan(x, yy, z, True, pt, 34 + min(ek, 40)) if i < len(S[k]) - 1 else parag(d, x, ortali(d, z[0], KALIN, pt + 8, s, x, yy, int((pt + 8) * 1.2)) + 4, z[1], METIN, pt, s, round(pt * 1.32))
        if k: d.line((x - ARA / 2, y, x - ARA / 2, dip), fill=110, width=1)
    print(q['ad'], 'ilan', pt); return im
def sayfa(q, ilk):
    im = Image.new('L', (W, H), 255); d = ImageDraw.Draw(im); en = W - 2 * K; y = 54
    def hepsi(v):
        if isinstance(v, str): yield v
        elif isinstance(v, dict):
            for z in v.values(): yield from hepsi(z)
        elif isinstance(v, list):
            for z in v: yield from hepsi(z)
    for m in hepsi(q):
        for f in (METIN, KALIN, EGIK): denetle(f, m)
    if ilk:
        d.text((W / 2, y - 6), 'KÜL POSTASI', font=yt(KALIN, 148), fill=MUR, anchor='ma'); y += 176
        d.line((K, y, W - K, y), fill=MUR, width=6); y += 12
    for m, x, an in zip(q['ust'], (K, W / 2, W - K), ('la', 'ma', 'ra')): d.text((x, y), m, font=yt(KALIN if an == 'ma' else EGIK, 27), fill=MUR, anchor=an)
    y += 40; d.line((K, y, W - K, y), fill=MUR, width=2); d.line((K, y + 6, W - K, y + 6), fill=MUR, width=2); y += 26
    bb = q_bb(q, ilk)
    y = ortali(d, q['baslik'], KALIN, bb, en, K, y, int(bb * 1.10)) + 14
    if 'spot' in q: y = ortali(d, q['spot'], EGIK, 40, en - 60, K + 30, y, 50) + 14
    d.line((K, y, W - K, y), fill=MUR, width=2); y += 24
    if q.get('ilanlar'): return ilanlar(im, d, q, y, en)
    if q.get('kisa'): return kisa(im, d, q, y, en)
    s = (en - 2 * ARA) // 3; iki = 2 * s + ARA; x3 = K + iki + ARA
    # alttaki küçük ilanlar
    ien = (en - 2 * 18) // 3; ib, ia = 24, 31
    iy = H - 60 - max(kutu(d, 0, 0, ien, z, ib, ia, False, True) for z in q['ilan'])
    for i, z in enumerate(q['ilan']): kutu(d, K + i * (ien + 18), iy, ien, z, ib, ia, True, True)
    d.line((K, iy - 20, W - K, iy - 20), fill=MUR, width=2); dip = iy - 36
    # sağ sütun: kutular; sığan en büyük punto
    for b in range(30, 20, -1):
        ara = round(b * 1.30); yk = [kutu(d, 0, 0, s, z, b, ara, False) for z in q['kutular']]
        if sum(yk) + 14 * (len(yk) - 1) <= dip - y: break
    bos = min((dip - y - sum(yk)) / max(len(yk) - 1, 1), 46); yy = y
    for z, h in zip(q['kutular'], yk): kutu(d, x3, int(yy), s, z, b, ara); yy += h + bos
    # fotoğraf ve haber, iki sütun
    for hb in range(32, 20, -1):
        ha = round(hb * 1.31); t = yt(METIN, hb); L = []
        for m in q['haber']:
            st = satirla(d, m, t, s); L += [(c, i < len(st) - 1) for i, c in enumerate(st)] + [None]
        L.pop(); ys = lambda P: sum(ha if c else ha * .35 for c in P)
        fh_en_az = 470
        n = ys(L) / 2 + ha * 1.5; alt = len(satirla(d, q['foto'], yt(EGIK, 25), iki, False)) * 32 + 22
        if y + fh_en_az + alt + n <= dip: break
    fh = int(min(dip - y - alt - n, iki * .70)); f = kirp(fotograf(q), iki, fh)
    im.paste(tram(f, iki, fh), (K, y)); d.rectangle((K, y, K + iki, y + fh), outline=MUR, width=2); y += fh + 10
    for c in satirla(d, q['foto'], yt(EGIK, 25), iki, False): d.text((K, y), c, font=yt(EGIK, 25), fill=MUR); y += 32
    y += 12; top = ys(L); p, x, yy, sut = 0, K, y, 0
    for c in L:
        if sut == 0 and yy + ha - y > top / 2 + ha * .5: sut, x, yy = 1, K + s + ARA, y; 
        if c is None:
            if yy > y: yy += ha * .35
            continue
        satir_yaz(d, x, yy, c[0], t, s, c[1]); yy += ha
        assert yy <= dip + 6, (q['ad'], yy, dip)
    d.line((K + s + ARA / 2, y, K + s + ARA / 2, dip), fill=110, width=1)
    print(q['ad'], 'haber', hb, 'kutu', b, 'foto', iki, fh, 'bos', round(bos)); return im

def kagit(m, ters, ad, sag, kenar):
    """Mürekkep dağılması, sararma, kat izi, arkadan geçen baskı, çay lekesi, yıpranmış kenar."""
    a = np.asarray(m.filter(ImageFilter.GaussianBlur(.75)), float) / 255; a = np.clip((a - .5) * 1.25 + .5, 0, 1)
    ink = (1 - a) * (.80 + .16 * gur(9, 6) + .10 * (gur(700, 470) - .5) + .08 * r.random((H, W)))
    arka = 1 - np.asarray(ters.transpose(Image.FLIP_LEFT_RIGHT).filter(ImageFilter.GaussianBlur(3.2)), float) / 255
    k = np.array([205, 192, 160.]) * (.90 + .13 * gur(5, 4))[..., None] * (.965 + .05 * gur(420, 280))[..., None] * (.985 + .03 * r.random((H, W)))[..., None]
    lif = gur(30, 1100) * gur(1500, 40); k *= (1 - .03 * (lif > .62))[..., None]
    yy, xx = np.mgrid[0:H, 0:W].astype(float); kn = np.minimum.reduce([xx + 9e3 * sag, W - 1 - xx + 9e3 * (not sag), yy, H - 1 - yy]) + 26 * (gur(26, 18) - .5)
    k *= (1 - np.exp(-np.clip(kn, 0, 999) / 60) * .26)[..., None] * np.array([1, .975, .91]) ** np.exp(-np.clip(kn, 0, 999) / 110)[..., None]
    k *= (1 - .085 * arka)[..., None]
    if ad == 'gazete_1': # ince belli bardağın bıraktığı halka
        R = np.hypot(xx - 1255, (yy - 1985) * 1.02) + 5 * gur(8, 8); h = np.exp(-((R - 92) / 5) ** 2) * (.35 + .65 * gur(7, 7)) + .16 * (R < 90); k *= 1 - h[..., None] * np.array([.22, .36, .50])
    c = k * (1 - ink[..., None]) + np.array([34, 31, 30.]) * ink[..., None]
    for eks, p, g in ((yy, H * .5, 1), (xx, W * .5, .75)): # iki kat izi
        u = eks - p + 5 * (gur(12, 12) - .5); c *= (1 - g * .10 * np.exp(-(u / 3.0) ** 2) + g * .07 * np.exp(-((u - 9) / 7.0) ** 2) - g * .06 * np.exp(-((u + 14) / 16.0) ** 2))[..., None]
        s = np.exp(-(u / 2.2) ** 2) * (gur(160, 110) > .60); c = c * (1 - .20 * s[..., None]) + np.array([200, 188, 158.]) * .20 * s[..., None]
    u = xx if sag else W - 1 - xx # iç kenar yırtık değil, kattır
    c *= (1 - .34 * np.exp(-u / 9) - .16 * np.exp(-u / 60))[..., None]
    Image.fromarray(np.dstack([np.clip(c, 0, 255), kenar * 255.]).astype('u1'), 'RGBA').save(f'gorsel/{ad}.png')

def yirtik(sag, seed):
    global r
    r = np.random.default_rng(seed); yy, xx = np.mgrid[0:H, 0:W].astype(float); n = gur(70, 46) * 9 + gur(300, 200) * 5
    dis = W - 1 - xx if sag else xx; al = np.minimum.reduce([dis, yy, H - 1 - yy]) > n - 4
    for y0, b in ((0, 62), (H, 90)): al &= (dis + np.abs(yy - y0)) > b * (.7 + .6 * gur(40, 30))
    return al
v = json.load(open('veri/gazete.json', encoding='utf-8'))['sayfalar']
m = [sayfa(q, i == 0) for i, q in enumerate(v)]
if len(sys.argv) > 1:
    for i, x in enumerate(m): x.save(f'{sys.argv[1]}/duz_{i}.png')
# 2 ile 3, 4 ile 5 aynı yaprağın iki yüzü: kenarları ters eşit, baskı birbirinin arkasından geçer
A, B = yirtik(True, 7), yirtik(True, 19)
for i, ters, sag, k in ((0, 5, False, yirtik(False, 3)), (1, 2, True, A), (2, 1, False, A[:, ::-1]), (3, 4, True, B), (4, 3, False, B[:, ::-1]), (5, 0, True, yirtik(True, 11))):
    kagit(m[i], m[ters], f'gazete_{i + 1}', sag, k)
