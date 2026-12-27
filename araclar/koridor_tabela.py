"""Koridorun emaye levhaları: kapı numaraları, WC/duş, merdivenin haciz kartı. Kullanım: python araclar/koridor_tabela.py"""
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
F = 'C:/Windows/Fonts/'; r = np.random.default_rng(7)
def levha(ad, w, h, zemin, yazi, satir, oval=False, pas=.62):
    im = Image.new('RGB', (w, h), zemin); d = ImageDraw.Draw(im)
    (d.ellipse if oval else d.rectangle)((14, 14, w-15, h-15), outline=yazi, width=7)
    for m, f, b, y in satir:
        t = ImageFont.truetype(F+f, b); assert bytes(t.getmask('Ş')) != bytes(t.getmask('\u0a7f')); d.text((w/2, y), m, font=t, fill=yazi, anchor='mm')
    a = np.asarray(im.filter(ImageFilter.GaussianBlur(.8)), float)
    g = lambda n: np.asarray(Image.fromarray((r.random((max(2, n*h//w), n))*255).astype('uint8')).resize((w, h), Image.BICUBIC), float)/255
    n = .5*g(9)+.3*g(26)+.2*g(70); yy, xx = np.mgrid[0:h, 0:w]
    k = np.hypot((xx-w/2)/(w/2), (yy-h/2)/(h/2)) if oval else np.maximum(np.abs(xx-w/2)/(w/2), np.abs(yy-h/2)/(h/2))
    p = np.clip((n+.30*np.clip(k-.72, 0, 1)/.28-pas)/.03, 0, 1)          # emayesi atmış yerler, kenarda çok
    p2 = np.clip((n+.30*np.clip(k-.72, 0, 1)/.28-pas+.05)/.07, 0, 1)
    a = a*(.80+.25*g(5))[..., None]; a = a*(1-p2[..., None]*np.array([.15, .35, .5])); a = a*(1-p[..., None])+np.array([58, 34, 22])*(.6+.7*g(60))[..., None]*p[..., None]
    v = Image.new('L', (w, h), 0); (ImageDraw.Draw(v).ellipse((2, 2, w-3, h-3), fill=255) if oval else ImageDraw.Draw(v).rounded_rectangle((1, 1, w-2, h-2), 26, fill=255))
    Image.fromarray(np.dstack([np.clip(a, 0, 255), np.asarray(v)]).astype('uint8'), 'RGBA').save(f'gorsel/tabela_{ad}.png')
for n in ('32', '33', '34', '35'): levha(n, 360, 260, '#1c2f49', '#d9d6c8', [(n, 'georgiab.ttf', 150, 122)], True)
levha('wc', 720, 300, '#cfccbd', '#20262b', [('WC  /  DUŞ', 'bahnschrift.ttf', 128, 118), ('ORTAK KULLANIM', 'bahnschrift.ttf', 48, 226)], pas=.80)
# birinci kat
if 'b1' in __import__('sys').argv:
    for n in ('11', '12', '13', '14'): levha(n, 360, 260, '#3a1a20', '#d9d0b8', [(n, 'georgiab.ttf', 150, 122)], True)
    levha('sessiz', 900, 420, '#cfccbd', '#3a161b', [('SESSİZ KAT', 'bahnschrift.ttf', 132, 128), ('Fısıltı saat 22.00’ye kadardır.', 'bahnschrift.ttf', 54, 250), ('Sonrası düşünmekle geçirilir.', 'bahnschrift.ttf', 54, 322)], pas=.80)
    raise SystemExit
# merdivenin ipine asılı haciz kartı
im = Image.new('RGB', (620, 860), '#c9bd98'); d = ImageDraw.Draw(im); K = '#8a1f18'; d.rectangle((26, 26, 593, 833), outline=K, width=10)
def yz(m, f, b, y, c=K): d.text((310, y), m, font=ImageFont.truetype(F+f, b), fill=c, anchor='mm')
yz('HACİZLİDİR', 'georgiab.ttf', 88, 190); yz('İNİLMEZ', 'georgiab.ttf', 112, 320)
d.line((90, 400, 530, 400), fill=K, width=5)
for i, m in enumerate(('Çıkmak serbesttir.', 'Yuvarlanmak', 'inmek sayılır.', '', '00.00 ile 06.00 arası')): yz(m, 'georgia.ttf', 44, 460+i*58, '#241d18')
yz('EMANET', 'georgiab.ttf', 46, 780); d.ellipse((284, 60, 336, 112), fill='#201a14')
a = np.asarray(im.filter(ImageFilter.GaussianBlur(.7)), float); n = np.asarray(Image.fromarray((r.random((9, 7))*255).astype('uint8')).resize(im.size, Image.BICUBIC), float)/255
Image.fromarray(np.clip(a*(.74+.3*n[..., None])+r.normal(0, 4, a.shape[:2])[..., None], 0, 255).astype('uint8')).save('gorsel/tabela_haciz.png')
# ortak banyonun iki bölümü
levha('b_wc', 420, 220, '#cfccbd', '#20262b', [('WC', 'bahnschrift.ttf', 140, 108)], pas=.72)
levha('b_dus', 420, 220, '#cfccbd', '#20262b', [('DUŞ', 'bahnschrift.ttf', 140, 108)], pas=.70)
# ıslak çıplak ayak izi (sol); alfa ıslaklıktır
im = Image.new('L', (200, 440), 0); d = ImageDraw.Draw(im)
d.ellipse((58, 300, 146, 424), fill=255); d.ellipse((40, 110, 168, 236), fill=255); d.polygon([(100, 190), (164, 170), (138, 370), (92, 350)], fill=235)
for x, y, q in ((52, 66, 23), (88, 48, 15), (116, 56, 13), (139, 72, 12), (158, 94, 10)): d.ellipse((x-q, y-q*1.25, x+q, y+q*1.25), fill=255)
a = np.asarray(im.filter(ImageFilter.GaussianBlur(5)), float)/255; n = np.asarray(Image.fromarray((r.random((44, 20))*255).astype('uint8')).resize(im.size, Image.BICUBIC), float)/255
a = np.clip((a*(.62+.7*n)-.36)/.16, 0, 1)
Image.fromarray(np.dstack([np.full((440, 200, 3), 255.), a*255]).astype('uint8'), 'RGBA').save('gorsel/ayak_izi.png')
