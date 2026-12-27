"""Buzdolabındaki şişelerin etiketleri: eski taşbaskı görünümü, sararmış kâğıt. Kullanım: python araclar/daire_etiket.py"""
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
F = 'C:/Windows/Fonts/'
r = np.random.default_rng(12)
def yaz(d, y, m, f, b, renk, ara=0):
    ft = ImageFont.truetype(F+f, b)
    g = sum(d.textlength(c, ft) for c in m)+ara*(len(m)-1); x = (d.im.size[0]-g)/2
    for c in m: d.text((x, y), c, font=ft, fill=renk); x += d.textlength(c, ft)+ara
def bitir(im, ad):
    a = np.asarray(im.filter(ImageFilter.GaussianBlur(.7)), float)
    n = np.asarray(Image.fromarray((r.random((12, 16))*255).astype('uint8')).resize(im.size, Image.BICUBIC), float)/255
    a = a*(.80+.22*n[..., None])+r.normal(0, 5, a.shape[:2])[..., None]
    Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save(f'gorsel/etiket_{ad}.png')
def yeni(z, k): im = Image.new('RGB', (640, 400), z); d = ImageDraw.Draw(im); d.rectangle((12, 12, 627, 387), outline=k, width=7); d.rectangle((26, 26, 613, 373), outline=k, width=2); return im, d
im, d = yeni('#d8c79c', '#6d1f16') # bira: kubbe ve altında kalan şehir
d.pieslice((210, 40, 430, 260), 180, 360, fill='#6d1f16')
for i in range(5): d.arc((210+i*22, 40, 430-i*22, 260), 180, 360, fill='#d8c79c', width=3)
for i in range(9): h = [14, 26, 18, 34, 22, 30, 16, 24, 12][i]; d.rectangle((222+i*22, 150-h, 236+i*22, 150), fill='#d8c79c')
yaz(d, 158, 'KUBBE', 'georgiab.ttf', 108, '#6d1f16', 8); yaz(d, 280, 'BİRASI', 'georgiab.ttf', 40, '#2c1c12', 14); yaz(d, 330, 'resmî teselli', 'georgiai.ttf', 30, '#2c1c12', 2); bitir(im, 'bira')
im, d = yeni('#cfc4a6', '#3a2a20') # şarap
d.ellipse((275, 44, 365, 134), fill='#9c3a1e')
for i in range(4): d.rectangle((255, 92+i*13, 385, 97+i*13), fill='#cfc4a6')
yaz(d, 146, 'Son Yaz', 'georgiai.ttf', 112, '#3a1512'); yaz(d, 296, 'KIRMIZI ŞARAP', 'georgia.ttf', 36, '#3a2a20', 6); bitir(im, 'sarap')
im, d = yeni('#c9cfc6', '#1c3550') # rakı
yaz(d, 52, 'SESSİZ', 'georgiab.ttf', 96, '#1c3550', 8); yaz(d, 168, 'RAKI', 'georgiab.ttf', 120, '#7a1c18', 16); yaz(d, 318, '45°', 'georgia.ttf', 40, '#1c3550', 4); bitir(im, 'raki')
im, d = yeni('#d9cf9f', '#1f5a3c') # gazoz
for i in range(26): x, y, b = r.integers(50, 580), r.integers(40, 350), r.integers(5, 17); d.ellipse((x, y, x+b, y+b), outline='#7fa07a', width=3)
yaz(d, 110, 'Gazoz', 'georgiab.ttf', 150, '#1f5a3c'); bitir(im, 'gazoz')
