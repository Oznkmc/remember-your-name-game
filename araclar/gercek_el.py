"""Deniz'in gerçekçi eli: MakeHuman bedeninden sağ el ve ön kol -> modeller/deniz/el.glb, gorsel/deniz_el.png
Bilek sıfırda, parmaklar -z, avuç -y, başparmak -x. Duruşlar biçim anahtarıdır."""
import json, struct, os
import numpy as np
from PIL import Image
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); MH = K+'/varliklar/makehuman/'
V, UV, Q = [], [], []; g = ''
for l in open(MH+'base.obj', encoding='utf8'):
    p = l.split()
    if not p: continue
    if p[0] == 'v': V.append([float(x)*.1 for x in p[1:4]])
    elif p[0] == 'vt': UV.append([float(x) for x in p[1:3]])
    elif p[0] == 'g': g = p[1]
    elif p[0] == 'f' and g == 'body': a = [x.split('/') for x in p[1:]]; Q.append(([int(x[0])-1 for x in a], [int(x[1])-1 for x in a]))
V, UV = np.array(V), np.array(UV)
sk = json.load(open(MH+'default.mhskel', encoding='utf8')); ek = lambda b, u='head': V[sk['joints'][sk['bones'][b][u]]].mean(0)
# kemikler: 0 bilek ve kol, sonra parmak i eklem j
AD = ['el']+[f'{i}-{j}' for i in range(1, 6) for j in (1, 2, 3)]; W = np.zeros((len(V), 16))
KOL = np.zeros(len(V))
for b, l in json.load(open(MH+'default_weights.mhw', encoding='utf8'))['weights'].items():
    if not b.endswith('.R'): continue
    q = b[:-2]; l = np.array(l); i = l[:, 0].astype(int)
    if q.startswith('finger'): W[i, AD.index(q[6:])] += l[:, 1]
    elif q.startswith(('wrist', 'metacarpal', 'lowerarm')): W[i, 0] += l[:, 1]
bl = ek('wrist.R'); dr = ek('lowerarm01.R'); E1 = {i: [ek(f'finger{i}-{j}.R') for j in (1, 2, 3)]+[ek(f'finger{i}-3.R', 'tail')] for i in range(1, 6)}
z = E1[3][0]-bl; z = -z/np.linalg.norm(z); x = E1[5][0]-E1[2][0]; x -= z*(x@z); x /= np.linalg.norm(x); y = np.cross(z, x); R = np.stack([x, y, z])
al = lambda p: (np.asarray(p)-bl)@R.T
V = al(V); E1 = {i: [al(p) for p in a] for i, a in E1.items()}; dr = al(dr)
print('elin boyu', E1[3][3].round(3), 'dirsek', dr.round(3), 'baş parmak', E1[1][3].round(3), 'el yönü', np.linalg.det(R).round(2))
# yalnız el ve ön kolun yarısı
hr = np.linalg.norm(dr); kd = dr/hr
sec = [q for q in Q if all(W[a].sum() > .6 and (V[a]@kd) < .15 for a in q[0])]
kul = np.unique(np.concatenate([q[0] for q in sec])); yeni = {a: i for i, a in enumerate(kul)}; v0 = V[kul]; w0 = W[kul]; w0 /= w0.sum(1, keepdims=True)
F0 = np.array([[yeni[a] for a in q[0]] for q in sec]); T0 = np.array([q[1] for q in sec])
def dn(ax, d): ax = ax/np.linalg.norm(ax); a = np.radians(d); K_ = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); return np.eye(3)+np.sin(a)*K_+(1-np.cos(a))*K_@K_
def duruş(bük, aç=None, bas=None):
    """bük: parmak -> üç eklemin kıvrımı (derece, avuca doğru). aç: parmak -> yana açılma. bas: başparmağın ilk eklemine ek dönüş (x,y,z)."""
    aç = aç or {}; G = [(np.eye(3), np.zeros(3))]*16
    for i in range(1, 6):
        R_, T_ = np.eye(3), np.zeros(3)
        for j in range(3):
            p = E1[i][j]; d = E1[i][j+1]-p
            e = np.array([-1., 0, 0]) if i > 1 else np.cross(d/np.linalg.norm(d), np.array([.55, -.8, 0])); e = e-d*(e@d)/(d@d)
            r = dn(e, bük[i][j])
            if j == 0:
                r = dn(np.array([0, 1., 0]), aç.get(i, 0))@r
                if i == 1 and bas is not None: r = dn(np.array([1., 0, 0]), bas[0])@dn(np.array([0, 1., 0]), bas[1])@dn(np.array([0, 0, 1.]), bas[2])@r
            T_ = T_+R_@(p-r@p); R_ = R_@r; G[(i-1)*3+j+1] = (R_, T_)
    o = np.zeros_like(v0)
    for k, (a, b) in enumerate(G): o += w0[:, k:k+1]*(v0@a.T+b)
    return o, G
def cc(v, F, nv):                                # Catmull-Clark, bir adım
    fp = v[F].mean(1); return fp
def bol(F, T, n, nt):
    """Bölünmüş yüzler ve doğrusal işlem: yeni nokta = M @ eski."""
    from scipy.sparse import lil_matrix
    ke = {}; kf = {}
    for f, a in enumerate(F):
        for i in range(4): k = tuple(sorted((a[i], a[(i+1) % 4]))); ke.setdefault(k, len(ke)); kf.setdefault(k, []).append(f)
    N = n+len(ke)+len(F); M = lil_matrix((N, n)); fs = [[] for _ in range(n)]; es = [[] for _ in range(n)]
    for f, a in enumerate(F):
        for b in a: fs[b].append(f); M[n+len(ke)+f, b] = .25
    for k in ke: es[k[0]].append(k); es[k[1]].append(k)
    for k, i in ke.items():
        if len(kf[k]) == 2:
            for b in k: M[n+i, b] += .25
            for f in kf[k]:
                for b in F[f]: M[n+i, b] += .0625
        else:
            for b in k: M[n+i, b] = .5
    for b in range(n):
        kn = [k for k in es[b] if len(kf[k]) == 1]
        if kn:
            M[b, b] = .75
            for k in kn: M[b, k[0] if k[1] == b else k[1]] += .125
        else:
            m = len(fs[b]); M[b, b] += (m-3)/m
            for f in fs[b]:
                for c in F[f]: M[b, c] += .25/m/m
            for k in es[b]:
                for c in k: M[b, c] += 1/m/m
    # uv: köşe başına ayrı, düz bölme
    nf, nq = [], []
    for f, a in enumerate(F):
        for i in range(4):
            nf.append([a[i], n+ke[tuple(sorted((a[i], a[(i+1) % 4])))], n+len(ke)+f, n+ke[tuple(sorted((a[i-1], a[i])))]])
            u = T[f]; nq.append([u[i], (u[i]+u[(i+1) % 4])/2, u.mean(0), (u[i-1]+u[i])/2])
    return M.tocsr(), np.array(nf), np.array(nq)
M1, F1, U1 = bol(F0, UV[T0], len(v0), 0); F_, U_ = F1, U1; M = M1
print('nokta', M.shape[0])
def nrm(v, F):
    n = np.zeros_like(v); c = np.cross(v[F[:, 2]]-v[F[:, 0]], v[F[:, 3]]-v[F[:, 1]])
    for i in range(4): np.add.at(n, F[:, i], c)
    return n/np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
rh = {1: (8, 14, 10), 2: (16, 20, 12), 3: (22, 24, 14), 4: (28, 28, 16), 5: (32, 30, 18)}
D = {'dur': duruş(rh, {2: 2, 5: -3}),
     'sigara': duruş({1: (14, 24, 18), 2: (12, 12, 6), 3: (18, 15, 8), 4: (46, 50, 28), 5: (54, 56, 32)}, {2: 4, 3: -3}),
     'tut': duruş({1: (26, 26, 26), 2: (48, 46, 26), 3: (54, 50, 28), 4: (60, 56, 30), 5: (62, 58, 32)}, None, (-18, -8, 0)),
     'kavra': duruş({1: (26, 34, 34), 2: (72, 84, 46), 3: (76, 86, 48), 4: (78, 86, 48), 5: (78, 84, 46)}, None, (-20, 0, 0)),
     'uzat': duruş({1: (18, 26, 20), 2: (4, 6, 4), 3: (38, 44, 24), 4: (52, 56, 30), 5: (56, 58, 32)}),
     'tus': duruş({1: (6, 12, 8), 2: (26, 44, 24), 3: (30, 46, 26), 4: (30, 44, 24), 5: (26, 38, 22)}, {2: 4, 5: -5})}
for i in range(1, 6):
    b = {1: (6, 12, 8), 2: (26, 44, 24), 3: (30, 46, 26), 4: (30, 44, 24), 5: (26, 38, 22)}; b[i] = tuple(np.array(b[i])+((14, 4, 0) if i > 1 else (12, 6, 0))); D[f'bas{i}'] = duruş(b, {2: 4, 5: -5})
def uc(ad, i, t=1.0): R_, T_ = D[ad][1][(i-1)*3+3]; return (R_@(E1[i][2]+(E1[i][3]-E1[i][2])*t)+T_)
bilgi = {'sigara_yer': ((uc('sigara', 2, .1)+uc('sigara', 3, .1))/2).round(4).tolist(), 'sigara_uc2': uc('sigara', 2, .1).round(4).tolist(), 'sigara_uc3': uc('sigara', 3, .1).round(4).tolist(),
         'tut_yer': ((uc('tut', 1, .9)+uc('tut', 2, .9))/2).round(4).tolist(), 'uzat_uc': uc('uzat', 2, 1.).round(4).tolist(), 'tus_uc': [uc('tus', i, 1.).round(4).tolist() for i in range(1, 6)], 'kol': kd.round(4).tolist()}
json.dump(bilgi, open(K+'/modeller/deniz/el.json', 'w')); print(bilgi)
# köşe birleştirme (nokta, uv)
uvd = np.round(U_.reshape(-1, 2), 6); fi = F_.reshape(-1); ky, ters = np.unique(np.c_[fi, uvd], axis=0, return_inverse=True); ters = ters.ravel(); ni = ky[:, 0].astype(int); uv = ky[:, 1:]
f4 = ters.reshape(-1, 4); tri = np.concatenate([f4[:, [0, 1, 2]], f4[:, [0, 2, 3]]])
P = {k: M@d[0] for k, d in D.items()}; Nn = {k: nrm(p, F_) for k, p in P.items()}
print('yön', np.einsum('ij,ij->i', Nn['dur'], P['dur']-P['dur'].mean(0)).mean().round(4))
# doku: yalnız elin bulunduğu bölüm, tam çözünürlükte
im = Image.open(MH+'young_lightskinned_female_diffuse.png').convert('RGB'); lo, hi = uv.min(0)-.004, uv.max(0)+.004; w, h = im.size
kt = im.crop((int(lo[0]*w), int((1-hi[1])*h), int(hi[0]*w), int((1-lo[1])*h))); print('doku parçası', kt.size, lo, hi); kt = kt.resize((min(1024, kt.width*2), min(1024, kt.height*2)), Image.LANCZOS); kt.save(K+'/gorsel/deniz_el.png')
uv = np.c_[(uv[:, 0]-lo[0])/(hi[0]-lo[0]), (hi[1]-uv[:, 1])/(hi[1]-lo[1])]
# kol: ceketin ve gömleğin ağzı, kıvrımlı boru
rk = np.random.default_rng(3); ekN = np.cross(kd, [0, 1., 0]); ekN /= np.linalg.norm(ekN); ekB = np.cross(kd, ekN)
def kolluk(b0, b1, r0, r1, kv, th, nu=72, nv=46):
    v, n_ = [], []; ph = rk.uniform(0, 6.28, 6)
    for j in range(nv+1):
        s = j/nv; q = b0+(b1-b0)*s
        for i in range(nu+1):
            a = 2*np.pi*i/nu; r = r0+(r1-r0)*s; r += kv*(np.sin(s*17+1.6*np.sin(a*2+ph[0])+ph[1])*.6+.5*np.sin(s*29+2.2*np.sin(a+ph[2])+ph[3])*np.sin(a*3+ph[4]))*np.clip(s*5, 0, 1); r += .0016*np.exp(-((s-.10)/.012)**2)*-1
            v.append(kd*q+(ekN*np.cos(a)*1.12+ekB*np.sin(a)*.92)*r)
    ic = [kd*(b0+t)+(ekN*np.cos(2*np.pi*i/nu)*1.12+ekB*np.sin(2*np.pi*i/nu)*.92)*(r0-th-t*.05) for t in (0, .035) for i in range(nu+1)]
    v = np.array(ic[::-1][:nu+1][::-1]+ic[:nu+1]+v); s_ = nu+1; F = [[j*s_+i, (j+1)*s_+i, (j+1)*s_+i+1, j*s_+i+1] for j in range(nv+2) for i in range(nu)]; F = np.array(F); n = nrm(v, F)
    d = (n[-s_:]*(v[-s_:]-kd*b1)).sum(1).mean()
    if d < 0: F = F[:, ::-1]; n = -n
    m = np.arange(0, len(v), s_); a = n[m]+n[m+nu]; a /= np.linalg.norm(a, axis=1, keepdims=True); n[m] = a; n[m+nu] = a
    return v, n, np.concatenate([F[:, [0, 1, 2]], F[:, [0, 2, 3]]]), np.c_[np.tile(np.linspace(0, 1, s_), nv+3), np.repeat(np.linspace(0, 1, nv+3), s_)]
P = {k: p[ni] for k, p in P.items()}; Nn = {k: p[ni] for k, p in Nn.items()}
PR = [('El', P['dur'], Nn['dur'], tri[:, ::1], uv, [(k, P[k]-P['dur'], Nn[k]-Nn['dur']) for k in D if k != 'dur']), ('Gomlek', *kolluk(.028, .12, .0345, .040, .0008, .0015), []), ('Ceket', *kolluk(.044, .34, .043, .060, .0030, .003), [])]
bin_ = bytearray(); gl = {'asset': {'version': '2.0'}, 'accessors': [], 'bufferViews': [], 'meshes': [], 'nodes': [], 'materials': [], 'scene': 0}
def ekle(a, t, ty, mm=False):
    a = np.ascontiguousarray(a, t)
    while len(bin_) % 4: bin_.append(0)
    gl['bufferViews'].append({'buffer': 0, 'byteOffset': len(bin_), 'byteLength': a.nbytes}); bin_.extend(a.tobytes()); c = {'bufferView': len(gl['bufferViews'])-1, 'componentType': {'f4': 5126, 'u4': 5125}[t], 'count': len(a), 'type': ty}
    if mm: c['min'] = a.min(0).astype(float).tolist(); c['max'] = a.max(0).astype(float).tolist()
    gl['accessors'].append(c); return len(gl['accessors'])-1
for ad, v, n, f, u, mor in PR:
    pr = {'attributes': {'POSITION': ekle(v, 'f4', 'VEC3', True), 'NORMAL': ekle(n, 'f4', 'VEC3'), 'TEXCOORD_0': ekle(u, 'f4', 'VEC2')}, 'indices': ekle(np.asarray(f).reshape(-1), 'u4', 'SCALAR'), 'material': len(gl['materials'])}
    m = {'name': ad, 'primitives': [pr]}; gl['materials'].append({'name': ad})
    if mor: pr['targets'] = [{'POSITION': ekle(a, 'f4', 'VEC3', True), 'NORMAL': ekle(b, 'f4', 'VEC3')} for _, a, b in mor]; m['weights'] = [0]*len(mor); m['extras'] = {'targetNames': [k for k, _, _ in mor]}
    gl['meshes'].append(m); gl['nodes'].append({'name': ad, 'mesh': len(gl['meshes'])-1})
gl['scenes'] = [{'nodes': list(range(len(PR)))}]; gl['buffers'] = [{'byteLength': len(bin_)}]; js = json.dumps(gl).encode(); js += b' '*(-len(js) % 4); bin_ += b'\0'*(-len(bin_) % 4)
open(K+'/modeller/deniz/el.glb', 'wb').write(struct.pack('<4sII', b'glTF', 2, 28+len(js)+len(bin_))+struct.pack('<I4s', len(js), b'JSON')+js+struct.pack('<I4s', len(bin_), b'BIN\0')+bin_)
print('el.glb', len(bin_)//1024, 'KB', len(tri), 'üçgen')
