"""Mekân yüzeylerinin gürültü haritası (kendi üretimimiz, döşenebilir).
R: leke bulutu, G: ince tane, B: çatlak uzaklığı, A: akıntı izi. Kullanım: python araclar/doku_uret.py"""
import numpy as np, os
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.spatial import cKDTree
N = 1024; r = np.random.default_rng(7)
def bulut(us, sx=1., sy=1.):
    fx = np.fft.fftfreq(N)*N; X, Y = np.meshgrid(fx*sx, fx*sy); k = np.hypot(X, Y); k[0, 0] = 1
    s = np.fft.fft2(r.standard_normal((N, N)))/k**us; s[0, 0] = 0
    a = np.real(np.fft.ifft2(s)); return a
def esit(a): # değerleri eşit dağıt: eşikler öngörülür olsun
    o = np.empty(a.size); o[np.argsort(a, axis=None)] = np.linspace(0, 1, a.size); return o.reshape(a.shape)
R = esit(bulut(1.75))
G = esit(gaussian_filter(r.standard_normal((N, N)), .8, mode='wrap')*.6+bulut(.6)/bulut(.6).std()*.4)
def catlak(n):
    p = r.random((n, 2))*N; p = np.concatenate([p+np.array([i, j])*N for i in (-1, 0, 1) for j in (-1, 0, 1)])
    b1, b2 = bulut(1.6), bulut(1.6); b1 *= 14/b1.std()/1.6; b2 *= 14/b2.std()/1.6
    Y, X = np.mgrid[:N, :N]; q = np.stack([(Y+b1).ravel(), (X+b2).ravel()], 1)
    d, _ = cKDTree(p).query(q, k=2, workers=2); return (d[:, 1]-d[:, 0]).reshape(N, N)
B = np.clip(np.minimum(catlak(26), catlak(90)*1.6+6*esit(bulut(1.5)))/14, 0, 1)
A = esit(gaussian_filter(bulut(1.2, 1, 9), (3, .5), mode='wrap'))
yol = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'gorsel', 'gurultu.png')
Image.fromarray((np.stack([R, G, B, A], 2)*255).astype(np.uint8), 'RGBA').save(yol); print('tamam')
