"""Fotoğraf çerçevelerinin ceviz çıtası: damar, cila aşınması, çentik. Kullanım: python araclar/cerceve_ahsap.py"""
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as gf, map_coordinates
r = np.random.default_rng(8); h, w = 256, 1024
g = lambda sy, sx: (lambda n: n/n.std())(gf(r.normal(size=(h, w)), (sy, sx), mode='wrap'))
y, x = np.mgrid[:h, :w]; kay = g(30, 120)*9
damar = map_coordinates(g(1.6, 90)*.6+g(5, 160)*.8, [y+kay, x], order=1, mode='wrap'); goz = np.clip(map_coordinates(g(.7, 14), [y+kay, x], order=1, mode='wrap')-1.3, 0, 2)
c = np.array([.235, .125, .070])*(1+.24*damar+.10*g(40, 60))[..., None]*(1-.35*goz)[..., None]
asin = np.clip(g(9, 26)*.5+g(2, 5)*.35-.95, 0, 1)[..., None]; c = c+(np.array([.40, .27, .17])-c)*asin*.75 # cilası gitmiş yerler
cent = np.zeros((h, w))
for _ in range(34): x0, y0, b, a = r.uniform(0, w), r.uniform(0, h), r.uniform(4, 34), r.normal(0, .6); d = abs((x-x0)*np.sin(a)-(y-y0)*np.cos(a)); s = abs((x-x0)*np.cos(a)+(y-y0)*np.sin(a)); cent = np.maximum(cent, np.exp(-(d/.9)**2)*(s < b)*r.uniform(.3, 1))
c = c*(1-.55*cent[..., None]); c = c*(1+.03*r.normal(size=(h, w)))[..., None]
Image.fromarray((np.clip(c, 0, 1)**(1/1.5)*255).astype('uint8')).save('gorsel/cerceve_ahsap.png')
z = gf(damar*.25-goz*.5-cent*2.2-asin[..., 0]*.5, .8); n = np.stack([-(np.roll(z, -1, 1)-np.roll(z, 1, 1)), (np.roll(z, -1, 0)-np.roll(z, 1, 0)), np.full((h, w), 1.4)], -1); n /= np.linalg.norm(n, axis=2, keepdims=True)
Image.fromarray(((n*.5+.5)*255).astype('uint8')).save('gorsel/cerceve_ahsap_normal.png')
