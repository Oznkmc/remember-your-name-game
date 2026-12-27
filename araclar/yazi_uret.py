"""Duvardaki 'ADINI HATIRLA' boyası: fırça izi, aşınma ve akıntı. Kullanım: python araclar/yazi_uret.py"""
import numpy as np, os
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter, map_coordinates
W, H = 1024, 640; r = np.random.default_rng(5)
yazi = ImageFont.truetype('C:/Windows/Fonts/segoeprb.ttf', 205)
g = Image.new('L', (W, H)); d = ImageDraw.Draw(g)
def harfler(s, y):
    en = [d.textlength(c, font=yazi)*.93 for c in s]; x = (W-sum(en))/2
    for c, e in zip(s, en):
        k = Image.new('L', (420, 420)); ImageDraw.Draw(k).text((110, 30), c, 255, font=yazi, stroke_width=5, stroke_fill=255)
        k = k.rotate(r.uniform(-5, 5), Image.BICUBIC); g.paste(255, (int(x)-110, int(y+r.uniform(-9, 9))-30), k); x += e
harfler('ADINI', 0); harfler('HATIRLA', 285)
a = np.asarray(g, float)/255
n = [gaussian_filter(r.standard_normal((H, W)), s, mode='wrap') for s in (9, 9, 2.2, (.8, 14))]; n = [x/x.std() for x in n]
Y, X = np.mgrid[:H, :W]; a = map_coordinates(a, [Y+n[0]*2.2, X+n[1]*2.2], order=1)
a = gaussian_filter(a, 1.2)
for _ in range(17): # akıntı
    x = r.integers(90, W-90); s = np.where(a[:, x] > .6)[0]
    if not len(s): continue
    y0 = int(s[-1] if r.random() < .6 else s[len(s)//2]); u = int(r.uniform(30, 105)); k = r.uniform(2.2, 4.2)
    for y in range(y0, min(H-4, y0+u)):
        w = k*(1-.55*(y-y0)/u); a[y] = np.maximum(a[y], np.clip(w+.7-abs(X[0]-x-n[0][y, x]*.6), 0, 1))
a = np.clip((a-.5)*3+.5, 0, 1)*np.clip(.86+.30*n[3]*.5+.22*n[2], .25, 1)
p = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'gorsel', 'adini_hatirla.png')
Image.fromarray(np.dstack([np.full((H, W, 3), 255, np.uint8), (a*255).astype(np.uint8)]), 'RGBA').save(p); print('tamam')
