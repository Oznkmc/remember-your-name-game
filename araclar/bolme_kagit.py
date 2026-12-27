"""Dolu bölmenin gazete kareleri ve kalemle yazılan sonları. Kullanım: python araclar/bolme_kagit.py"""
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
F = 'C:/Windows/Fonts/'; r = np.random.default_rng(36); W, H = 620, 800
def yt(f, b):
    t = ImageFont.truetype(F+f, b)
    for c in 'şŞğĞıİçöü': assert bytes(t.getmask(c)) != bytes(t.getmask('\u0a7f')), (f, c)
    return t
def gur(n, m, w=W, h=H): return np.asarray(Image.fromarray((r.random((n, m))*255).astype('uint8')).resize((w, h), Image.BICUBIC), float)/255
def dizgi(d, m, f, b, x0, x1, y, renk='#1b1916', ara=1.30, iki=True):
    t = yt(f, b); st, s = [], []
    for k in m.split():
        if d.textlength(' '.join(s+[k]), font=t) > x1-x0: st.append(s); s = []
        s.append(k)
    st.append(s)
    for i, s in enumerate(st):
        bos = (x1-x0-sum(d.textlength(k, font=t) for k in s))/max(len(s)-1, 1); x = x0
        if iki and i < len(st)-1 and bos < b*.75:
            for k in s: d.text((x, y), k, font=t, fill=renk); x += d.textlength(k, font=t)+bos
        else: d.text((x0, y), ' '.join(s), font=t, fill=renk)
        y += b*ara
    return y
def bitir(im, ad, alt=0.0, yanik=False, taze=False):
    a = np.asarray(im.filter(ImageFilter.GaussianBlur(.7)), float); yy, xx = np.mgrid[0:H, 0:W]
    a = a*(.80+.26*gur(6, 5))[..., None]*(.95+.08*gur(90, 70))[..., None]
    k = np.minimum.reduce([xx, W-1-xx, yy, H-1-yy]).astype(float); a = a*(1-np.exp(-k/26.)*.30)[..., None]*np.array([1, .985, .94])
    n = gur(40, 30)*8+gur(120, 90)*5; al = (k > n-2).astype(float)                                             # makasla değil elle koparılmış kenar
    if alt:
        s = H*(1-alt)+(gur(3, 9)-.5)*60+(gur(60, 70)-.5)*20; u = s-yy; al *= u > 0
        if yanik:
            z = np.clip(1-u/95., 0, 1); a = a*(1-np.clip(z*1.25, 0, 1)[..., None]*np.array([.62, .80, .94])); a = a*(1-np.clip(1-u/20., 0, 1)[..., None])+np.array([14, 11, 9])*np.clip(1-u/20., 0, 1)[..., None]
        if taze: a = np.where((u < 13+6*gur(30, 30))[..., None], np.array([226, 220, 204.]), a)
    a = Image.fromarray(np.dstack([np.clip(a, 0, 255), al*255]).astype('uint8'), 'RGBA'); a.save(f'gorsel/{ad}.png')
Z = '#b7ab8c'
def kare(ad, metin, baslik=False, b=43, **q):
    im = Image.new('RGB', (W, H), Z); d = ImageDraw.Draw(im); y = 40
    if baslik:
        d.text((W/2, 66), 'KÜL POSTASI', font=yt('georgiab.ttf', 40), fill='#1b1916', anchor='mm'); d.line((38, 100, W-38, 100), fill='#1b1916', width=4)
        for i, m in enumerate(('TAKUNYALI KİRACI', 'NEREDE?')): d.text((W/2, 150+i*62), m, font=yt('georgiab.ttf', 50), fill='#1b1916', anchor='mm')
        y = 262
    y = dizgi(d, metin, 'georgia.ttf', b, 40, W-40, y); print(ad, int(y))
    bitir(im, ad, **q)
kare('bolme_1', 'Nefes Pansiyonu’nun otuz altı numarasında oturan kiracı, önceki akşam havlusunu alıp koridora çıktı. Duşun sesini üç komşusu duydu. Suyun kesildiğini dört komşusu duydu. Odasına dönen', True, 47)
kare('bolme_2', 'olmadı. Müdüriyet iki gün bekledi, sonra kapıyı ördürdü. Duvarcıya göre içerisi boştu, yalnız yatağın bir yanı çukurdu. Müdüriyet çukurun kirasını da istiyor. Kiracıyı tanıyan olup olmadığı komşularına soruldu. Otuz iki numara, soruya', b=48)
U = 'içeriden üç kere çalarak cevap verdi. Otuz üç numara öksürdü. Otuz dört numara, kiracıyı dört santimden tanıdığını söyledi.'
kare('bolme_3', U+' Kapısının tam karşısında oturan otuz beş numara evdeydi. Kapıyı açmadı.', b=52)
kare('bolme_3y', U, b=52, alt=.30, taze=True)
kare('bolme_4', 'Gazetemiz baskıya girerken örülen kapıyı bir kişi çaldı. Kendisine orada artık oda olmadığı söylendi. Kişi bir daha çaldı. Adını soran muhabirimize dönüp', b=48, alt=.27, yanik=True)
def el(ad, satir, b, w=W, h=H, zemin='#c4b999'):
    im = Image.new('RGB', (W, H), zemin); d = ImageDraw.Draw(im); y = (H-sum(x[1]*1.45 for x in satir))/2
    for m, bb in satir:
        s = Image.new('L', (W, H), 0); ImageDraw.Draw(s).text((W/2, y+bb*.7), m, font=yt('segoepr.ttf', bb), fill=215, anchor='mm'); s = s.rotate(r.uniform(-1.6, .6), center=(W/2, y), resample=Image.BICUBIC)
        g = Image.fromarray((np.asarray(s, float)*(.62+.38*(gur(400, 310) > .30))).astype('uint8')); im.paste(Image.new('RGB', (W, H), '#2b2a2c'), (0, 0), g); y += bb*1.45
    bitir(im, ad)
el('bolme_son_ben', [('kapıyı çalanın', 62), ('karşı komşusu', 62), ('olduğu anlaşıldı.', 62), ('Kiracı evine', 62), ('dönmüştür', 62)], 0)
el('bolme_son_kimse', [('duvarcı olduğunu', 58), ('söyledi.', 58), ('', 30), ('Kiracı bu arada', 58), ('kurumuştur.', 58)], 0)
el('bolme_son_kalem', [('Kiracı bulunduğu', 60), ('yerde bulunmuştur', 60), ('ve', 60)], 0)
el('bolme_36', [('36', 210), ('yerindedir.', 80), ('Banyoda.', 62)], 0)
