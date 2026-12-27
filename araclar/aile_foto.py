"""Deniz, Elif ve Defne'nin eski fotoğrafları. MakeHuman gövdesi (CC0) giydirilir, poz verilir, Godot'ta çekilir, kâğıda basılmış gibi eskitilir.
Kullanım: python araclar/aile_foto.py poz <ara klasör> | bas <ara klasör>   (arada: godot --path . testler/foto_cek.tscn -- <ara klasör>)"""
import json, os, sys
import numpy as np
from scipy.spatial.transform import Rotation as Rt
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mh_yuz import YUZ, yap, Parca
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); MH = K+'/varliklar/makehuman/'
V0, GR, g = [], {}, ''
for l in open(MH+'base.obj', encoding='utf8'):
    p = l.split()
    if not p: continue
    if p[0] == 'v': V0.append([float(x) for x in p[1:4]])
    elif p[0] == 'g': g = p[1]
    elif p[0] == 'f':
        q = [int(x.split('/')[0])-1 for x in p[1:]]; GR.setdefault(g, []).extend([[q[0], q[i], q[i+1]] for i in range(1, len(q)-1)])
V0 = np.array(V0); GR = {k: np.array(v) for k, v in GR.items()}
SK = json.load(open(MH+'default.mhskel', encoding='utf8')); AG = json.load(open(MH+'default_weights.mhw', encoding='utf8'))['weights']
B = []; # ebeveyn önce
def _ekle(b):
    if b in B: return
    if SK['bones'][b]['parent']: _ekle(SK['bones'][b]['parent'])
    B.append(b)
for b in SK['bones']: _ekle(b)
W = np.zeros((len(V0), len(B)))
for b, l in AG.items():
    for i, w in l: W[i, B.index(b)] += w
bos = W.sum(1) < 1e-6; W[bos, B.index('head')] = 1; W /= W.sum(1, keepdims=True)
def cocuk():
    v = V0.copy(); k = (0.1875-7/48)/0.1875
    for y, w in (('baby', k), ('child', 1-k)):
        for ad, s in ((f'caucasian-female-{y}', w), (f'universal-female-{y}-averagemuscle-averageweight', w)):
            for l in open(MH+ad+'.target', encoding='utf8'):
                if l[0] != '#' and l.strip(): a = l.split(); v[int(a[0])] += s*np.array([float(x) for x in a[1:4]])
    return v
def normal(v, f):
    n = np.zeros_like(v); c = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]])
    for i in range(3): np.add.at(n, f[:, i], c)
    return n/np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
def yumusat(v, f, n):
    e = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]); e = np.concatenate([e, e[:, ::-1]]); d = np.bincount(e[:, 0], minlength=len(v)).clip(1)[:, None]
    for _ in range(n): t = np.zeros_like(v); np.add.at(t, e[:, 0], v[e[:, 1]]); v = np.where(d > 1, v*.45+t/d*.55, v)
    return v
def bol(v, w, f): # her üçgeni dörde böler
    e = np.sort(np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]), 1); u, t = np.unique(e, axis=0, return_inverse=True); t = t.ravel()+len(v); m = len(f); a, b, c = t[:m], t[m:2*m], t[2*m:]
    return np.concatenate([v, v[u].mean(1)]), np.concatenate([w, w[u].mean(1)]), np.concatenate([np.stack(x, 1) for x in ((f[:, 0], a, c), (a, f[:, 1], b), (c, b, f[:, 2]), (a, b, c))])
def kivrim_(v, toh, sik=1.0): # kumaş kırışığı: eğilip bükülen sırtlar
    q = np.random.default_rng(toh); y = v*sik+.02*np.sin(v[:, [1, 2, 0]]*23+q.uniform(0, 6, 3)); n = 0
    for i in range(7): d = q.normal(size=3)*[.75, 1.35, .75]; d /= np.linalg.norm(d); n = n+np.sin(y@d*q.uniform(26, 78)+q.uniform(0, 6))
    return np.clip(1-abs(n)/2.6, 0, 1)**2
class Kisi:
    def __init__(s, v, boy, omuz=1.0):
        gv = np.unique(GR['body']); s.o = boy/np.ptp(v[gv, 1]); s.v = v*s.o; s.v[:, 1] -= s.v[gv, 1].min()
        if omuz != 1: y = s.v[:, 1]/boy; s.v[:, 0] *= 1+(omuz-1)*np.clip((y-.5)/.2, 0, 1)*np.clip((.90-y)/.06, 0, 1)
        s.boy = boy; s.j = {b: s.v[SK['joints'][SK['bones'][b]['head']]].mean(0) for b in B}; s.G = {b: Rt.identity() for b in B}
    def poz(s, yer, don, yon={}, ek={}, el={}):
        """yon: kemik -> bakacağı yön; ek: kemik -> derece; el: 'L'/'R' -> (dünya noktası, dirsek yönü)"""
        s.yer = np.array(yer, float); s.R = Rt.from_euler('y', don, degrees=True); P = {}
        for b in B:
            pr = SK['bones'][b]['parent']; ug = s.G[pr] if pr else Rt.identity(); G = ug
            p = P[pr]+ug.apply(s.j[b]-s.j[pr]) if pr else s.j[b]
            if b in ek: G = Rt.from_euler('xyz', ek[b], degrees=True)*ug
            for yn, (h, kutup) in el.items():
                u, a, w = (f'{x}.{yn}' for x in ('upperarm01', 'lowerarm01', 'wrist'))
                if b in (u, a):
                    h2 = s.R.inv().apply(np.array(h)-s.yer); l1 = np.linalg.norm(s.j[a]-s.j[u]); l2 = np.linalg.norm(s.j[w]-s.j[a])
                    if b == u: s._p = p; s._h = h2
                    d = s._h-s._p; m = min(np.linalg.norm(d), (l1+l2)*.995); d = d/np.linalg.norm(d); k = np.array(kutup, float); k -= d*(k@d); k /= np.linalg.norm(k)
                    c = (l1*l1+m*m-l2*l2)/(2*l1*m); dr = s._p+d*l1*c+k*l1*np.sqrt(max(1-c*c, 0)); hd = (dr-s._p) if b == u else (s._p+d*m-dr)
                    G = s._don(s.j[a]-s.j[u] if b == u else s.j[w]-s.j[a], hd)
            if b in yon: ch = {'upperarm01': 'lowerarm01', 'lowerarm01': 'wrist', 'upperleg01': 'lowerleg01', 'lowerleg01': 'foot'}[b[:-2]]+b[-2:]; G = s._don(s.j[ch]-s.j[b], yon[b])
            s.G[b] = G; P[b] = p
        s.P = P; return s
    def _don(s, a, b): a = np.array(a, float)/np.linalg.norm(a); b = np.array(b, float)/np.linalg.norm(b); return Rt.align_vectors([b, np.cross(np.cross(a, b)+1e-9, b)], [a, np.cross(np.cross(a, b)+1e-9, a)])[0]
    def deri(s, v, w): 
        o = np.zeros_like(v)
        for i in np.nonzero(w.sum(0) > 1e-9)[0]: b = B[i]; o += w[:, i:i+1]*(s.G[b].apply(v-s.j[b])+s.P[b])
        return s.R.apply(o)+s.yer
    def nokta(s, b): return s.R.apply(s.P[b])+s.yer
    def parca(s, renk, gr, kosul=None, sisir=0, yum=0, es=None, puruz=.8, kumas=None, kir=.007):
        f = GR[gr]; v = s.v.copy()
        if kosul is not None: k = kosul(v, W); f = f[k[f].all(1)]
        if yum: v = yumusat(v, f, yum)
        if sisir: v = v+normal(v, f)*sisir
        if es: v = es(v)
        u, t = np.unique(f, return_inverse=True); v, w, f = v[u], W[u], t.reshape(-1, 3)
        if kumas:
            for _ in range(2): v, w, f = bol(v, w, f)
            v = yumusat(v, f, 3); v = v+normal(v, f)*(kivrim_(v, len(renk)+len(v) % 97)*kir)[:, None]
        p = s.deri(v, w); return dict(renk=renk, puruz=puruz, kumas=kumas, v=np.round(p, 4).ravel().tolist(), f=f.ravel().tolist(), n=np.round(normal(p, f), 3).ravel().tolist())
    def etek(s, renk, ust, alt, bel, etk, kemik='root', sav=(0, 0, 0), der=.72, kivrim=.03, n=144, m=40, puruz=.85, kumas='rough_linen'):
        """Belden aşağı açılan kumaş; sav rüzgârın eteği savurduğu yer."""
        i, k = np.meshgrid(np.arange(n), np.arange(m+1)); a = 2*np.pi*i/n; t = k/m; r = bel+(etk-bel)*t**.8+kivrim*t*np.sin(a*9+2*np.sin(a*2+3)+t)
        v = np.stack([r*np.cos(a), ust+(alt-ust)*t, r*der*np.sin(a)+.012], -1).reshape(-1, 3)*1.0; v[:, 1] *= 1; tt = t.ravel()[:, None]; v = v+np.array(sav)*tt**1.7*(1+.35*np.sin(a.ravel()*2+1)[:, None])
        q = lambda x, y: (y*n+x % n); f = [[q(x, y), q(x, y+1), q(x+1, y)] for y in range(m) for x in range(n)]+[[q(x+1, y), q(x, y+1), q(x+1, y+1)] for y in range(m) for x in range(n)]
        w = np.zeros((len(v), len(B))); w[:, B.index(kemik)] = 1; p = s.deri(v, w); f = np.array(f); p = p+normal(p, f)*(kivrim_(p, 5)*.006)[:, None]; return dict(renk=renk, puruz=puruz, kumas=kumas, v=np.round(p, 4).ravel().tolist(), f=f.ravel().tolist(), n=np.round(normal(p, f), 3).ravel().tolist())
def sac_teli(s, renk, kosul, boy, n, sav=(0, 0, 0), en=.0022, dik=.5, toh=1, adim=18, puruz=.42):
    """Saçı tel tel uzatır: kafa derisinden çıkar, ağırlıkla iner, bedene değince üstünden kayar."""
    from scipy.spatial import cKDTree
    q = np.random.default_rng(toh); f = GR['body']; pv = s.deri(s.v, W); nv = normal(pv, f); gv = np.unique(f); ag_ = cKDTree(pv[gv])
    f = f[kosul(s.v, W)[f].all(1)]; al = np.linalg.norm(np.cross(pv[f[:, 1]]-pv[f[:, 0]], pv[f[:, 2]]-pv[f[:, 0]]), axis=1); t = f[q.choice(len(f), n, p=al/al.sum())]
    b = q.dirichlet((1, 1, 1), n)[..., None]; p = (pv[t]*b).sum(1); m = (nv[t]*b).sum(1); y = m*dik+[0, -.4, 0]; tutam = q.integers(0, max(n//28, 1), n); tk = q.normal(size=(tutam.max()+1, 3)); L = boy*q.uniform(.72, 1.08, n); kat = q.uniform(.004, .022, n)*min(boy/.2, 1)
    yol = [p]; h = L/adim; sv = np.array(sav, float)
    for i in range(adim):
        k = i/adim; y = y*.72+np.array([0, -.42, 0])*(1 if boy > .1 else .25)+sv*k*1.6+tk[tutam]*.05*(1+k)+q.normal(size=(n, 3))*.012+.045*np.sin(k*9+tutam*1.7)[:, None]*[1, 0, .4]; y /= np.linalg.norm(y, axis=1, keepdims=True); p = p+y*h[:, None]
        _, j = ag_.query(p); j = gv[j]; ic = kat-((p-pv[j])*nv[j]).sum(1); it = np.clip(ic, 0, .03)*(np.linalg.norm(p-pv[j], axis=1) < .06); p = p+nv[j]*it[:, None]; yol.append(p)
    Y = np.stack(yol, 1); T = np.gradient(Y, axis=1); T /= np.linalg.norm(T, axis=2, keepdims=True)+1e-9; yan = np.cross(T, [.1, .05, 1.0]); yan /= np.linalg.norm(yan, axis=2, keepdims=True)+1e-9; e = en*(1-.75*np.linspace(0, 1, adim+1)**2)[None, :, None]*q.uniform(.6, 1.3, (n, 1, 1))
    v = np.stack([Y-yan*e, Y+yan*e], 2).reshape(-1, 3); _, j = ag_.query(Y.reshape(-1, 3)); nr = np.repeat(nv[gv[j]]*.6+np.repeat(q.normal(size=(n, 3)), adim+1, 0)*.16, 2, 0); nr /= np.linalg.norm(nr, axis=1, keepdims=True)
    a = (np.arange(n)[:, None]*(adim+1)+np.arange(adim)).ravel()*2; F = np.concatenate([np.stack([a, a+1, a+2], 1), np.stack([a+1, a+3, a+2], 1)])
    return dict(renk=renk, puruz=puruz, kumas='sac', v=np.round(v, 4).ravel().tolist(), f=F.ravel().tolist(), n=np.round(nr, 2).ravel().tolist())
Bi = {b: i for i, b in enumerate(B)}
def ag(w, *ad): return w[:, [i for b, i in Bi.items() if any(b.startswith(a) for a in ad)]].sum(1)
TEN = 'b98a6c'
DENIZ = yap(*YUZ['yorgun']); SAC = Parca('short01.mhclo', 'short01.obj') # oyundaki Deniz: aynı baş, aynı saç
def deniz_saci(k):
    gv = np.unique(GR['body']); o = SAC.yer(DENIZ)*k.o; o[:, 1] -= (DENIZ[gv, 1]*k.o).min(); w = np.zeros((len(o), len(B))); w[:, B.index('head')] = 1; F, T = [], []
    for a, b in SAC.q:
        for i in range(1, len(a)-1): F.append([a[0], a[i], a[i+1]]); T.append([b[0], b[i], b[i+1]])
    F = np.array(F); u = SAC.t[np.array(T)].reshape(-1, 2); p = k.deri(o, w); m = k.deri(np.array([[0, .925*k.boy, 0]]), w[:1])[0]; r = p-m; r /= np.linalg.norm(r, axis=1, keepdims=True); p = p+r*.003; i = F.ravel()
    return dict(renk='38281f', puruz=.5, kumas='sac_kart', v=np.round(p[i], 4).ravel().tolist(), n=np.round(r[i], 3).ravel().tolist(), f=list(range(len(i))), u=np.round(np.c_[u[:, 0], 1-u[:, 1]], 4).ravel().tolist())
def deniz(k, ceket=True):
    ust = lambda v, w: (ag(w, 'spine', 'clavicle', 'shoulder', 'upperarm', 'lowerarm', 'pelvis', 'root', 'breast')+ag(w, 'upperleg')*(v[:, 1] > .47*k.boy)) > .5
    return [k.parca(TEN, 'body', lambda v, w: ag(w, 'head', 'neck', 'jaw', 'wrist', 'finger', 'metacarpal', 'eye', 'oris', 'levator', 'special', 'temporalis', 'risor', 'orbicularis', 'tongue') > .4, puruz=.6),
        k.parca('30231b', 'body', lambda v, w: (ag(w, 'head') > .3) & (v[:, 1] > np.where(v[:, 2] < .02, .905, .955)*k.boy), sisir=.003, yum=2), deniz_saci(k),
        k.parca('57483a', 'helper-tights', ust, sisir=.022, yum=9, kumas='poly_wool_herringbone', kir=.008), k.parca('33343a', 'helper-tights', lambda v, w: (ag(w, 'upperleg', 'lowerleg', 'pelvis', 'root', 'foot') > .5) & (v[:, 1] > .035*k.boy), sisir=.020, yum=8, kumas='jersey_melange', kir=.005),
        k.parca('1c1512', 'body', lambda v, w: (ag(w, 'foot', 'toe') > .4) & (v[:, 1] < .075*k.boy), sisir=.012, yum=4)]+([k.etek('57483a', .66*k.boy, .47*k.boy, .165, .185, 'spine05', der=.74, kivrim=.006, kumas='poly_wool_herringbone')] if ceket else [])
def elif_(k, sav=(.10, 0, 0), sac=(.06, 0, -.03), etek=True):
    b = k.boy; r = [k.parca(TEN, 'body', lambda v, w: (ag(w, 'head', 'neck', 'jaw', 'wrist', 'lowerarm', 'finger', 'metacarpal', 'eye', 'oris', 'levator', 'special', 'temporalis', 'risor', 'orbicularis', 'tongue') > .4) | ((ag(w, 'lowerleg', 'foot', 'toe') > .5)), puruz=.6),
        k.parca('d9d0bd', 'helper-tights', lambda v, w: ag(w, 'spine', 'clavicle', 'shoulder', 'upperarm', 'breast', 'pelvis', 'root', 'upperleg') > .5, sisir=.007, yum=3, kumas='rough_linen', kir=.006),
        k.parca('3a2418', 'body', lambda v, w: (ag(w, 'head') > .3) & (v[:, 1] > np.where(v[:, 2] < .01*b, .895, .955)*b), sisir=.004, yum=2, puruz=.6),
        sac_teli(k, '3a2418', lambda v, w: (ag(w, 'head') > .3) & (v[:, 1] > np.where(v[:, 2] < .01*b, .895, .955)*b), .36, 6500, np.array(sac)*3.2, toh=7)]
    if etek: r.append(k.etek('dccaa0', .60*b, .27*b, .115, .33, sav=sav))
    return r
def defne(k, sav=(0, 0, 0), sac=(.03, 0, 0), kemik='root'):
    b = k.boy; r = [k.parca('c4957a', 'body', lambda v, w: ag(w, 'spine', 'pelvis', 'root', 'upperarm', 'clavicle', 'breast', 'shoulder') < .5, puruz=.6),
        k.parca('b8392c', 'helper-tights', lambda v, w: ag(w, 'spine', 'clavicle', 'shoulder', 'upperarm', 'lowerarm', 'breast', 'pelvis', 'root') > .5, sisir=.010, yum=4, kumas='jersey_melange', kir=.005),
        k.parca('2c1b12', 'body', lambda v, w: (ag(w, 'head') > .3) & (v[:, 1] > np.where(v[:, 2] < .01*b, .87, .95)*b), sisir=.004, yum=2, puruz=.6),
        sac_teli(k, '2c1b12', lambda v, w: (ag(w, 'head') > .3) & (v[:, 1] > np.where(v[:, 2] < .01*b, .87, .95)*b), .25, 5000, np.array(sac)*3.0, en=.0019, toh=9),
        k.parca('e6ded0', 'body', lambda v, w: (ag(w, 'foot', 'toe', 'lowerleg') > .6) & (v[:, 1] < .11*b), sisir=.007, yum=3)]
    r.append(k.etek('b8392c', .60*b, .36*b, .085, .20, kemik, sav=sav, kivrim=.02)); return r
def pozlar():
    D = lambda: Kisi(DENIZ.copy(), 1.83, 1.04); E = lambda: Kisi(V0.copy(), 1.69, .97); C = cocuk(); F = lambda: Kisi(C.copy(), 1.17)
    sir = {'spine03': (6, 0, 0)}; P = {}
    # 1: kıyıda yürürken Defne'yi aralarında uçuruyorlar (yürüyüş +z, deniz yönü)
    f = F(); el1, el2 = (.36, 1.27, .16), (-.36, 1.30, .16)
    f.poz((0, .30, .12), 0, yon={'upperleg01.L': (.10, -.42, .95), 'lowerleg01.L': (.05, -.55, .85), 'upperleg01.R': (-.12, -.62, .80), 'lowerleg01.R': (-.05, -.15, 1)}, ek={'root': (-16, 0, 0), 'head': (-16, 0, 0)}, el={'L': (el1, (0, 0, -1)), 'R': (el2, (0, 0, -1))})
    d = D().poz((.74, 0, 0), 0, yon={'upperleg01.L': (.03, -1, .32), 'lowerleg01.L': (0, -1, -.02), 'upperleg01.R': (-.04, -1, -.20), 'lowerleg01.R': (0, -1, -.62), 'upperarm01.L': (.34, -1, -.42), 'lowerarm01.L': (.16, -1, .10)}, ek={'neck01': (4, -20, -5), 'spine03': (3, 0, 4)}, el={'R': (el1, (0, -.3, -1))})
    e = E().poz((-.72, 0, .04), 0, yon={'upperleg01.R': (-.03, -1, .34), 'lowerleg01.R': (0, -1, 0), 'upperleg01.L': (.04, -1, -.22), 'lowerleg01.L': (0, -1, -.55), 'upperarm01.R': (-.62, -.8, .10), 'lowerarm01.R': (-.75, .22, .55)}, ek={'neck01': (0, 22, 6), 'spine03': (3, 0, -4)}, el={'L': (el2, (0, -.3, -1))})
    P['kiyi'] = deniz(d)+elif_(e, (-.20, .03, -.10), (-.05, .02, -.03))+defne(f, (-.02, .16, -.10), (-.05, .02, -.12))
    # 2: Defne babasının omzunda, kollar açık; Elif yanlarında gülüp uzanıyor
    d = D(); d.poz((0, 0, 0), 14, yon={'upperleg01.L': (.12, -1, .05), 'lowerleg01.L': (.03, -1, -.04), 'upperleg01.R': (-.10, -1, -.03), 'lowerleg01.R': (-.02, -1, -.05)})
    ens = d.nokta('neck01'); f = F(); ay = {}
    kok = ens+np.array([0, .035, -.045]); yk = kok-np.array([0, f.j['upperleg01.L'][1]-.05, 0])
    f.poz(yk, 14, yon={'upperleg01.L': (.42, -.10, 1), 'lowerleg01.L': (-.05, -1, .10), 'upperleg01.R': (-.42, -.10, 1), 'lowerleg01.R': (.05, -1, .10), 'upperarm01.L': (1, .42, -.10), 'lowerarm01.L': (1, .52, .10), 'upperarm01.R': (-1, .30, -.10), 'lowerarm01.R': (-1, .46, .16)}, ek={'neck01': (-14, 0, 8), 'spine03': (4, 0, 3)})
    d.poz((0, 0, 0), 14, yon={'upperleg01.L': (.12, -1, .05), 'lowerleg01.L': (.03, -1, -.04), 'upperleg01.R': (-.10, -1, -.03), 'lowerleg01.R': (-.02, -1, -.05)}, ek={'neck01': (8, 0, 0)}, el={'L': (f.nokta('foot.L')+[0, .06, .05], (1, -.6, .3)), 'R': (f.nokta('foot.R')+[0, .06, .05], (-1, -.6, .3))})
    e = E().poz((-.66, 0, .10), 52, yon={'upperleg01.L': (.05, -1, .10), 'lowerleg01.L': (0, -1, -.06), 'upperleg01.R': (-.05, -1, -.06), 'lowerleg01.R': (0, -1, -.12), 'upperarm01.R': (-.55, -.85, .30), 'lowerarm01.R': (.55, .35, .85)}, ek={'neck01': (-22, 0, 0), 'spine03': (-6, 0, 0)}, el={'L': (f.nokta('foot.R')+[-.02, .20, .10], (0, -1, .1))})
    P['omuz'] = deniz(d)+elif_(e, (-.22, .02, .02), (-.07, .02, -.03))+defne(f, (-.04, -.02, 0), (-.10, .02, -.05))
    # 3: iskelenin ucunda sırtları dönük oturuyorlar
    ot = lambda a, b: {'upperleg01.L': (a, -.06, 1), 'lowerleg01.L': (0, -1, .10+b), 'upperleg01.R': (-a, -.06, 1), 'lowerleg01.R': (0, -1, .16-b)}
    y = lambda k: -k.j['upperleg01.L'][1]+.115
    e = E(); d = D(); f = F()
    e.poz((-.36, y(e), 0), 0, yon={**ot(.05, .05), 'upperarm01.R': (-.30, -1, -.42), 'lowerarm01.R': (-.02, -1, .06)}, ek={'spine04': (6, 0, -9), 'spine02': (4, 0, -5), 'neck01': (0, 0, -15), 'head': (0, 0, -8)}, el={'L': ((-.10, .30, .24), (.2, -1, -.2))})
    f.poz((.0, y(f)+.0, .02), 0, yon=ot(.06, .16), ek={'spine04': (7, 0, -6), 'neck01': (0, 0, -9), 'head': (0, 0, -6)}, el={'L': ((.13, .10, .30), (1, 0, -.4)), 'R': ((-.10, .12, .32), (-1, 0, -.4))})
    d.poz((.37, y(d), 0), 0, yon={**ot(.09, -.04), 'upperarm01.L': (.34, -1, -.36), 'lowerarm01.L': (.05, -1, .02)}, ek={'spine04': (9, 0, 6), 'spine02': (5, 0, 3), 'neck01': (2, 0, 9)}, el={'R': (e.nokta('shoulder01.L')*[1, 1, 0]+[.10, -.10, -.115], (0, -.8, -1))})
    P['iskele'] = deniz(d)+elif_(e, sac=(-.02, 0, -.01), etek=False)+[e.etek('dccaa0', .60*e.boy, .50*e.boy, .125, .19, kivrim=.012)]+defne(f, (0, .05, .05), (-.04, 0, -.01))
    return P
def bas(kl):
    """Filmden kâğıda, kâğıttan otuz yıla: gren, taşan ışık, solma, sararma, kırık köşe, toz, küf lekesi."""
    from PIL import Image, ImageDraw, ImageFilter
    from scipy.ndimage import gaussian_filter as gf, map_coordinates
    r = np.random.default_rng(23)
    for ad, (w, h), solgun in (('kiyi', (1200, 800), .50), ('omuz', (800, 1100), .46), ('iskele', (1500, 1026), .52)):
        k = int(.042*w); iw, ih = w-2*k, h-2*k-int(.008*h); g = lambda sg, b=1.: (lambda n: n/n.std()*b)(gf(r.normal(size=(h, w)), sg, mode='wrap')); y, x = np.mgrid[:h, :w]; u, v = x/w*2-1, y/h*2-1
        a = (np.asarray(Image.open(f'{kl}/foto_{ad}.png').convert('RGB').resize((iw, ih), Image.LANCZOS), float)/255)**2.0 # doğrusal ışık
        a = gf(a, (.9, .9, 0)); par = np.clip(a-.45, 0, 1); a = a*.90+gf(par, (iw/120, iw/120, 0))*[.34, .22, .13]+gf(par, (iw/18, iw/18, 0))*[.17, .12, .08]
        a = 1-np.exp(-a*2.1); a = np.clip(a, 0, 1)**(1/1.75); a = a*a*(3-2*a)*.45+a*.55 # filmin omuzu ve dizi
        lum = (a@[.3, .55, .15])[..., None]; a = lum+(a-lum)*solgun
        T = np.zeros((h, w, 3)); my, mx = k, k+r.integers(-3, 4); ic = np.zeros((h, w)); T[my:my+ih, mx:mx+iw] = a; ic[my:my+ih, mx:mx+iw] = 1; ic = gf(ic, .7)[..., None]
        L = T.mean(2); gren = g(.75)*.62+g(1.5)*.38; T = T+(gren*.040*(1-.55*abs(L*2-1)))[..., None]+np.stack([g(1.1), g(1.1), g(1.1)], -1)*.010
        T = T*[.80, .72, .56]+[.135, .098, .066] # siyahı kahveye, beyazı kreme döner
        kagit = np.array([.79, .73, .59])*(1+.018*g(1)+.030*g(40))[..., None]; T = T*ic+kagit*(1-ic)
        ken = np.clip(np.maximum(abs(u), abs(v)), 0, 1)**5; sari = np.clip(.40*ken+.10*g(90)+.05, 0, 1)[..., None]; T = T*(1-sari*[.10, .22, .46]) # kenardan içeri sararma
        yn = {'kiyi': 1, 'omuz': -1, 'iskele': 1}[ad]; gun = np.clip((yn*u+v*-.4-.35), 0, 1)[..., None]; T = T+(np.array([.74, .69, .57])-T)*gun*.34 # pencereden güneş yemiş taraf
        for _ in range(26): # küf ve pas lekeleri
            x0, y0, b = r.uniform(0, w), r.uniform(0, h), r.uniform(1.5, 7)*w/1200; b *= 1+(r.random() < .15)*1.8; d = np.hypot(x-x0, y-y0)+g(6)*b*.22 if b > 8 else np.hypot(x-x0, y-y0); T *= 1-(np.clip(1.25-d/b, 0, 1)*r.uniform(.10, .32))[..., None]*[.55, .85, 1]
        kat_ = Image.new('L', (w*2, h*2)); dr = ImageDraw.Draw(kat_) # toz, kıl, ince çizik: agrandizörden kalma beyaz izler
        for _ in range(150): x0, y0, b = r.uniform(0, 2*w), r.uniform(0, 2*h), r.exponential(1.1)+.6; dr.ellipse((x0-b, y0-b*r.uniform(.6, 1), x0+b, y0+b), fill=int(r.uniform(60, 220)))
        for _ in range(7):
            q = np.array([r.uniform(0, 2*w), r.uniform(0, 2*h)]); yo = r.uniform(0, 6.3); don = r.normal(0, .05); ns = []
            for _ in range(int(r.uniform(18, 60))): ns.append(tuple(q)); yo += don+r.normal(0, .10); q = q+3.2*np.array([np.cos(yo), np.sin(yo)])
            dr.line(ns, fill=int(r.uniform(70, 150)), width=2)
        for _ in range(16): x0, y0, b, aci = r.uniform(0, 2*w), r.uniform(0, 2*h), r.uniform(20, 170), r.normal(1.45, .18); dr.line([(x0+b*i/6*np.cos(aci)+r.normal(0, .8), y0+b*i/6*np.sin(aci)) for i in range(7)], fill=int(r.uniform(18, 55)), width=1)
        T = T+(np.array([.86, .81, .69])-T)*(np.asarray(kat_.resize((w, h), Image.LANCZOS), float)/255*.75)[..., None]
        # kırılmış köşe ve bir kat izi: emülsiyon çatlamış, altından kâğıt görünür
        for (x0, y0, x1, y1), gc in {'kiyi': [((.87, 1.0, 1.0, .80), 1.), ((.0, .16, .10, .0), .7)], 'omuz': [((.0, .885, .17, 1.0), 1.), ((.0, .965, 1.0, .945), .8)], 'iskele': [((.0, .13, .085, .0), 1.), ((.90, 1.0, 1.0, .86), .8)]}[ad]:
            ax, ay, bx, by = x0*w, y0*h, x1*w, y1*h; bo = np.hypot(bx-ax, by-ay); nx, ny = -(by-ay)/bo, (bx-ax)/bo; d = (x-ax)*nx+(y-ay)*ny+g(14)*1.3+g(3)*.5
            kir = np.exp(-(d/1.5)**2)*np.clip(.55+.55*g(5), 0, 1)*gc; T*(1+(np.exp(-((d-5)/6)**2)*.07-np.exp(-((d+5)/6)**2)*.13)*gc)[..., None]
            T = T+(np.array([.84, .79, .67])-T)*(np.clip(kir, 0, 1)*.85)[..., None]
        px, py = {'kiyi': (.13, .80), 'omuz': (.84, .13), 'iskele': (.88, .20)}[ad]; X, Yy = x-px*w, y-py*h; R = np.hypot(X, Yy*.78)+g(16)*3; iz = (np.sin(R*.62*1200/w+2*np.arctan2(Yy, X))*.5+.5)*np.clip(1-np.hypot(X/(.036*w), Yy/(.050*w))**2, 0, 1); T = T+(iz*.055*np.clip(.6+.5*g(7), 0, 1))[..., None] # parmak izi
        T *= (1-.16*np.clip(u*u+v*v-.7, 0, 2))[..., None]
        Image.fromarray((np.clip(T, 0, 1)*255).astype(np.uint8)).save(f'{K}/gorsel/foto_{ad}.png'); print(ad)
if __name__ == '__main__':
    if sys.argv[1] == 'poz':
        for a, p in pozlar().items(): json.dump(p, open(f'{sys.argv[2]}/poz_{a}.json', 'w')); print(a, sum(len(x['f'])//3 for x in p))
    else: bas(sys.argv[2])
