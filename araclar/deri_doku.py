"""Eskimiş ceket derisi: döşenebilir renk, normal ve arm (ao, pürüz, metal) -> gorsel/deri_*_1k.jpg"""
import os, numpy as np
from PIL import Image
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter as gf
O = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'gorsel') + '/'; N = 1024; r = np.random.default_rng(11)
def hucre(n):
    p = r.random((n, 2)); q = np.concatenate([p+[i, j] for i in (-1, 0, 1) for j in (-1, 0, 1)]); y, x = np.mgrid[0:N, 0:N]/N
    s = np.stack([gf(r.standard_normal((N, N)), 14, mode='wrap') for _ in 'xy']); s = s/s.std()*.0035
    d, i = cKDTree(q).query(np.c_[(x+s[0]).ravel(), (y+s[1]).ravel()], 2); return (d[:, 1]-d[:, 0]).reshape(N, N)*np.sqrt(n), r.random(n)[i[:, 0] % n].reshape(N, N)
def gur(a, b=None): g = gf(r.standard_normal((N, N)), (a, b or a), mode='wrap'); return g/g.std()
k1, t1 = hucre(5200); k2, _ = hucre(420)
h = np.clip(k1*2.2, 0, 1)**.6*.55 + .12*t1 + np.clip(k2*5, 0, 1)**.5*.45 + .10*gur(3) + .16*gur(24)
gx = np.roll(h, -1, 1)-np.roll(h, 1, 1); gy = np.roll(h, -1, 0)-np.roll(h, 1, 0); n = np.stack([-gx*1.5, gy*1.5, np.ones_like(h)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
cat = 1-np.clip(k2*5, 0, 1)**.5; asin = np.clip(gur(40)*.5+gur(9)*.25-.35, 0, 1)
c = .62+.10*t1-.22*cat+.06*gur(60)+.30*asin; c = np.stack([c*1.02, c, c*.97], -1)
p = np.clip(.50+.12*cat-.10*asin+.05*gur(12), .25, .9); ao = np.clip(.75+.25*np.clip(k1*3, 0, 1)-.2*cat, 0, 1)
for ad, a in (('diff', c), ('nor_gl', n*.5+.5), ('arm', np.stack([ao, p, np.zeros_like(p)], -1))): Image.fromarray((np.clip(a, 0, 1)*255).astype('u1')).save(O+f'deri_{ad}_1k.jpg', quality=94)
