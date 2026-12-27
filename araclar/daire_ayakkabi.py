"""Kapı önündeki ayakkabılar: MakeHuman shoes01 (CC0) metreye çevrilir, yere oturtulur. Kullanım: python araclar/daire_ayakkabi.py"""
import os
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
v, vt, f = [], [], []
for l in open(f'{K}/varliklar/makehuman/shoes01.obj'):
    p = l.split()
    if not p: continue
    if p[0] == 'v': v.append([float(x)*.1 for x in p[1:4]])
    elif p[0] == 'vt': vt.append(p[1:3])
    elif p[0] == 'f': f.append([q.split('/')[:2] for q in p[1:]])
alt = min(q[1] for q in v); z0 = (min(q[2] for q in v)+max(q[2] for q in v))/2
for ad, yon in (('sol', 1), ('sag', -1)):
    x = [q[0] for q in v if q[0]*yon > 0]; x0 = (min(x)+max(x))/2; no = {}; no_t = {}; c = ['# CC0 (MakeHuman shoes01)', 's 1']; vv, tt, ff = [], [], []
    for y in f:
        if v[int(y[0][0])-1][0]*yon <= 0: continue
        s = []
        for a, b in y:
            if a not in no: no[a] = len(no)+1; q = v[int(a)-1]; vv.append(f'v {q[0]-x0:.5f} {q[1]-alt:.5f} {q[2]-z0:.5f}')
            if b not in no_t: no_t[b] = len(no_t)+1; tt.append('vt '+' '.join(vt[int(b)-1]))
            s.append(f'{no[a]}/{no_t[b]}')
        ff.append('f '+' '.join(s))
    open(f'{K}/modeller/deniz/ayakkabi_{ad}.obj', 'w', encoding='utf-8').write('\n'.join(c[:1]+vv+tt+c[1:]+ff)+'\n'); print(ad, len(vv), len(ff))
from PIL import Image
for a in ('diffuse', 'normal'): Image.open(f'{K}/varliklar/makehuman/shoes01_{a}.png').convert('RGB').resize((512, 512)).save(f'{K}/gorsel/ayakkabi_{a}.png')
