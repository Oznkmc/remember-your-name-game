"""Gramofonun yanındaki plak kılıfları: gorsel/kilif_*.png. Kullanım (proje klasöründe): python araclar/plak_kilif.py"""
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
F = 'C:/Windows/Fonts/'; N = 1024
r = np.random.default_rng(78)
gur = lambda n: np.asarray(Image.fromarray((r.random((n, n))*255).astype('u1')).resize((N, N), Image.BICUBIC), float)/255
yy, xx = np.mgrid[0:N, 0:N].astype(float)
def yaz(d, y, m, f, b, renk, ara=0):
    t = ImageFont.truetype(F+f, b); g = sum(d.textlength(c, t) for c in m)+ara*(len(m)-1); x = (N-g)/2
    for c in m: d.text((x, y), c, font=t, fill=renk); x += d.textlength(c, t)+ara
def bitir(im, ad): # kılıf yıpranmış: içindeki plağın halkası çıkmış, köşeleri açılmış
    a = np.asarray(im.filter(ImageFilter.GaussianBlur(.7)), float); n = .6*gur(6)+.4*gur(40); ince = gur(300)
    R = np.hypot(xx-N/2, yy-N/2); h = np.exp(-((R-455)/7)**2)*(.25+.75*n)*(ince > .38)
    k = np.minimum.reduce([xx, yy, N-xx, N-yy]); ke = np.clip(np.exp(-k/9)*1.5*(.3+n)*(ince > .3)+np.exp(-(np.minimum(xx, N-xx)+np.minimum(yy, N-yy))/26)*1.6*n, 0, 1)
    b = np.clip(.42*h+ke, 0, .9)[..., None]; a = a*(1-b)+np.array([176, 160, 128.])*b
    a *= (.86+.22*n)[..., None]*np.array([1, .975, .92]); a += r.normal(0, 3, (N, N, 1))
    Image.fromarray(np.clip(a, 0, 255).astype('u1')).save(f'gorsel/kilif_{ad}.png')
# Ay ışığı: karanlık su, suya düşen ay
u = yy/N; a = np.stack([14+22*u, 22+30*u, 44+34*u], -1)
ay = np.hypot(xx-512, yy-400); isik = np.exp(-np.clip(ay-105, 0, None)/90)
a += isik[..., None]*np.array([70, 78, 84]); a = np.where((ay < 105)[..., None], np.array([214, 208, 186.])*(.86+.20*gur(9))[..., None], a)
su = yy > 640; a = np.where(su[..., None], a*.62, a)
dal = np.sin(yy*.42+5*gur(7)*3)+1.4*(gur(90)-.5); en = 34+(yy-640)*.42
a += (su*(dal > .35)*np.exp(-((xx-512)/np.maximum(en, 1))**2)*150*np.clip((830-yy)/60, 0, 1))[..., None]*np.array([1, .98, .88])
im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); d = ImageDraw.Draw(im)
yaz(d, 78, 'BEETHOVEN', 'georgia.ttf', 104, '#d8d0b6', 14); yaz(d, 838, 'Ay Işığı Sonatı', 'georgiai.ttf', 82, '#e2dac0'); yaz(d, 940, 'BİRİNCİ BÖLÜM', 'georgia.ttf', 34, '#c9c1a6', 6)
bitir(im, 'ayisigi')
# Rodrigo: kiremit duvar, açık kemer, gitarın gölgesi
a = np.stack([146+30*gur(5), 66+18*gur(5), 40+12*gur(5)], -1); im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); d = ImageDraw.Draw(im)
d.pieslice((292, 230, 732, 670), 180, 360, fill='#d9a552'); d.rectangle((292, 449, 732, 800), fill='#d9a552')
g = '#2a1512'; d.ellipse((398, 590, 626, 806), fill=g); d.ellipse((424, 478, 600, 646), fill=g); d.rectangle((497, 262, 527, 520), fill=g); d.polygon([(488, 222), (536, 222), (530, 286), (494, 286)], fill=g)
d.ellipse((478, 572, 546, 640), fill='#d9a552'); d.rectangle((462, 726, 562, 740), fill='#8a4a2c')
for i in range(6): d.line((501+i*4.4, 236, 501+i*4.4, 730), fill='#a8875a', width=1)
yaz(d, 78, 'RODRIGO', 'georgiab.ttf', 112, '#eadcb4', 18); yaz(d, 846, 'Gitar Konçertosu', 'georgiai.ttf', 80, '#eadcb4')
bitir(im, 'rodrigo')
# Yalan: yeşil perde önünde çatlak yarım maske
kv = np.sin(xx*.045+1.2*gur(4)*3)+.35*np.sin(xx*.11); a = (np.array([20, 62, 52.])*(1+.42*kv)[..., None])*(1.12-.55*yy/N)[..., None]
im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); d = ImageDraw.Draw(im); K = '#e4dac2'; Z = '#0d221d'
yuz = [(300, 330), (400, 300), (512, 318), (624, 300), (724, 330), (716, 500), (664, 640), (590, 742), (512, 786), (434, 742), (360, 640), (308, 500)]
mk = Image.new('L', (N, N), 0); ImageDraw.Draw(mk).polygon(yuz, fill=255); mk = mk.filter(ImageFilter.GaussianBlur(16)).point(lambda v: 255 if v > 128 else 0).filter(ImageFilter.GaussianBlur(1))
go = np.clip(1.06-.42*np.abs(xx-512)/210+.05*gur(30)-.03, 0, 1.05)[..., None]*np.array([228, 218, 194.]); go = np.where((xx > 512)[..., None], go*.80, go)
im.paste(Image.fromarray(np.clip(go, 0, 255).astype('u1')), (0, 0), mk)
for s in (-1, 1): # iki yarının ağzı birbirini tutmaz
    c = 512+s*98; d.polygon([(c-58, 474), (c-20, 442), (c+26, 444), (c+58, 474), (c+22, 494), (c-22, 494)], fill=Z)
    d.arc((c-66, 392, c+66, 470), 200, 340, fill=Z, width=9)
d.arc((432, 590, 592, 690), 90, 165, fill=Z, width=13); d.arc((432, 672, 592, 772), 270, 345, fill=Z, width=13)
d.line([(516, 316), (504, 372), (524, 430), (506, 500), (520, 566), (505, 640), (517, 712), (510, 786)], fill=Z, width=6)
d.ellipse((597, 506, 621, 540), fill='#9c2f2a'); d.polygon([(609, 484), (598, 518), (620, 518)], fill='#9c2f2a')
yaz(d, 92, 'CANDAN ERÇETİN', 'georgia.ttf', 82, '#e6dcc2', 9); yaz(d, 822, 'Yalan', 'georgiai.ttf', 124, '#e6dcc2')
bitir(im, 'yalan')
