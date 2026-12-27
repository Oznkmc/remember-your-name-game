"""MakeHuman bedeni, yüz biçimleri ve giydirme. gercek_yuz.py (oyundaki baş) ile aile_foto.py (fotoğraf) aynı kişiyi buradan alır."""
import os
import numpy as np
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); MH = K+'/varliklar/makehuman/'; Y = MH+'yuz/'

def obj_oku(f, grup=None):
    v, t, q, g = [], [], [], ''
    for l in open(f, encoding='utf8', errors='ignore'):
        p = l.split()
        if not p: continue
        if p[0] == 'v': v.append([float(x) for x in p[1:4]])
        elif p[0] == 'vt': t.append([float(x) for x in p[1:3]])
        elif p[0] == 'g' and len(p) > 1: g = p[1]
        elif p[0] == 'f' and (grup is None or g == grup):
            a = [x.split('/') for x in p[1:]]; q.append(([int(x[0])-1 for x in a], [int(x[1])-1 for x in a]))
    return np.array(v), np.array(t), q
B0, BT, BQ = obj_oku(MH+'base.obj', 'body')
def hedef(ad):
    o = np.zeros_like(B0)
    for l in open(Y+ad+'.target', encoding='utf8'):
        if l[0] != '#' and l.strip(): a = l.split(); o[int(a[0])] = [float(x) for x in a[1:4]]
    return o
iki = lambda ad, w: {f'l-{ad}': w, f'r-{ad}': w}
# yüz -> (yaşlılık, zayıflık, ayarlar)
YUZ = {
    'kemikli': (.30, .75, {**iki('cheek-bones-incr', .9), **iki('cheek-inner-decr', .7), **iki('cheek-volume-decr', .8), 'head-rectangular': .35, 'head-fat-decr': .6, 'nose-hump-incr': .35, 'nose-point-down': .35, 'chin-prominent-incr': .3}),
    'koseli': (.22, .15, {'head-square': .7, 'chin-width-incr': .8, 'chin-bones-incr': .7, 'chin-prominent-incr': .5, **iki('cheek-bones-incr', .35), 'nose-width2-incr': .3}),
    'yorgun': (.40, .45, {**iki('eye-bag-incr', 1.0), **iki('cheek-volume-decr', .55), 'mouth-angles-down': .5, 'mouth-laugh-lines-out': .8, 'head-age-incr': .25, 'nose-point-down': .4, 'head-rectangular': .3}),
    'yarali': (.28, .25, {'head-square': .4, 'chin-width-incr': .5, 'chin-bones-incr': .5, 'nose-hump-incr': .9, 'nose-width2-incr': .8, **iki('cheek-bones-incr', .5), **iki('cheek-volume-decr', .3), **iki('eye-bag-incr', .4), 'mouth-angles-down': .25})}
def yap(yas, zay, ay):
    o = B0.copy()
    for y, w in (('young', 1-yas), ('old', yas)):
        o += w*hedef('caucasian-male-'+y)
        for z, k in (('average', 1-zay), ('min', zay)): o += w*k*hedef(f'universal-male-{y}-averagemuscle-{z}weight')
    for a, w in ay.items(): o += w*hedef(a)
    return o

# --- giydirme (mhclo): her nokta bedenin üç noktasına bağlıdır
class Parca:
    def __init__(s, mhclo, obj):
        s.v, s.t, s.q = obj_oku(Y+obj); s.ol = {}; a, w, d = [], [], []; oku = False
        for l in open(Y+mhclo, encoding='utf8', errors='ignore'):
            p = l.split()
            if not p or p[0][0] == '#': continue
            if p[0] in ('x_scale', 'y_scale', 'z_scale'): s.ol['xyz'.index(p[0][0])] = (int(p[1]), int(p[2]), float(p[3]))
            elif p[0] == 'verts': oku = True; continue
            elif oku:
                if not p[0].isdigit():
                    if p[0] == 'delete_verts': break
                    continue
                if len(p) == 1: a.append([int(p[0])]*3); w.append([1, 0, 0]); d.append([0, 0, 0])
                elif len(p) >= 9: a.append([int(x) for x in p[:3]]); w.append([float(x) for x in p[3:6]]); d.append([float(x) for x in p[6:9]])
        s.a, s.w, s.d = np.array(a), np.array(w), np.array(d); assert len(s.a) == len(s.v), (mhclo, len(s.a), len(s.v))
        s.b = None
    def yer(s, V):
        o = np.array([abs(V[s.ol[i][0], i]-V[s.ol[i][1], i])/s.ol[i][2] for i in range(3)]); return (V[s.a]*s.w[..., None]).sum(1)+s.d*o
