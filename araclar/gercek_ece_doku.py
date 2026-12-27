"""Ece'nin kese kâğıdı, ayakkabı ve el dokuları -> gorsel/ece/"""
import os, json, numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as gf, map_coordinates
from scipy.interpolate import LinearNDInterpolator
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); O = K+'/gorsel/ece/'; o = json.load(open(K+'/modeller/ece/kese.json'))
W, H = 2048, 1024; mx, my = o['cevre']/W, o['yuk']/.92/H; r = np.random.default_rng(4)
yy, xx = np.mgrid[0:H, 0:W]; q = np.c_[xx.ravel()*mx, yy.ravel()*my]
def kirik(n, boy, sd):                            # düz yüzler, aralarında kesintisiz kıvrımlar; iki yanda birleşir
    r = np.random.default_rng(sd); c = r.random((n, 2))*[o['cevre'], H*my*1.1]-[0, H*my*.05]; v = r.uniform(-1, 1, n)*boy
    h = LinearNDInterpolator(np.concatenate([c+[k*o['cevre'], 0] for k in (-1, 0, 1)]), np.tile(v, 3), fill_value=0)(q).reshape(H, W); h = gf(h, .9, mode=('nearest', 'wrap'))
    k = np.abs(np.roll(h, 1, 0)+np.roll(h, -1, 0)+np.roll(h, 1, 1)+np.roll(h, -1, 1)-4*h); return h, np.clip(k/np.percentile(k, 97), 0, 1)
h, k1 = kirik(420, .0022, 1); h2, k2 = kirik(2600, .0008, 2)
y = h+h2; lif = gf(r.standard_normal((H, W)), (.6, 5), mode='wrap'); lif /= lif.std(); y += lif*.000012
iplik = np.zeros((H, W)); ax = lambda m: int(W/2+m/mx)
cy = int((.08*H)+.022/my)
def daire(cx, cy_, R, kal): d = np.hypot((xx-cx)*mx, (yy-cy_)*my); return np.exp(-((d-R)/kal)**2*1.2)
for i in range(6):                               # sekiz biçimli düğümler
    cx = ax(-.075+i*.030)
    for s in (-1, 1): iplik = np.maximum(iplik, daire(cx+s*.0052/mx, cy, .0050, .0012))
    if i < 5: iplik = np.maximum(iplik, np.exp(-(((yy-cy)*my)/.0010)**2)*(xx > cx+.0102/mx)*(xx < cx+.0198/mx))
y += iplik*.0011
gx = (np.roll(y, -1, 1)-np.roll(y, 1, 1))/(2*mx); gy = np.gradient(y, my, axis=0); n = np.stack([-gx, gy, np.ones_like(gx)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
Image.fromarray(((n*.5+.5)*255).round().astype('u1')).save(O+'kese_nor.png')
leke = gf(r.standard_normal((H, W)), 60, mode='wrap'); leke /= leke.std()
t = 1+.045*lif*.5+.05*leke-.13*k1-.07*k2
c = np.array([.70, .53, .36])*t[..., None]
c *= (1-.22*np.clip((yy/H-.80)/.2, 0, 1)**1.5)[..., None]          # atkıya sürtünen kir
y1 = Image.open(K+'/gorsel/ece_yuz.png').convert('RGBA'); en = .205; w, hh = int(en/mx), int(en/my); y1 = np.asarray(y1.resize((w, hh), Image.LANCZOS)).astype(float)/255
x0, yo = W//2-w//2, int(.08*H+.055/my); hh = min(hh, H-yo); y1 = y1[:hh]; doku = np.clip(.80+.30*gf(r.standard_normal((hh, w)), 1.0)*2.2, .35, 1)   # mum boya kâğıdın tümseklerinde kalır
a = (y1[..., 3]*doku)[..., None]*.93; c[yo:yo+hh, x0:x0+w] = c[yo:yo+hh, x0:x0+w]*(1-a)+(y1[..., :3]**1.0*.85)*a
ip = np.clip(iplik*1.4, 0, 1)[..., None]; c = c*(1-ip)+np.array([.55, .09, .06])*(.75+.35*np.sin(xx*.9+yy*.7)[..., None]*.4)*ip
Image.fromarray((np.clip(c, 0, 1)*255).astype('u1')).save(O+'kese_renk.png')
M = K+'/varliklar/makehuman/'
for a, b, s in (('young_lightskinned_female_diffuse.png', 'deri.png', 1024), ('shoes01_diffuse.png', 'ayakkabi_renk.png', 1024), ('shoes01_normal.png', 'ayakkabi_nor.png', 1024)):
    i = Image.open(M+a).convert('RGB'); i.thumbnail((s, s), Image.LANCZOS); i.save(O+b); print(b, i.size)
