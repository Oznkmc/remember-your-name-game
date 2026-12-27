"""Uzaklık alanı (SDF) ile heykel: ızgara, temel biçimler, yüzey çıkarma, GLB yazma."""
import json, struct
import numpy as np
from scipy.ndimage import map_coordinates
from scipy.interpolate import PchipInterpolator

F = np.float32

class Izgara:
    def __init__(s, lo, hi, h):
        s.lo, s.h = np.array(lo, F), h
        n = [int(np.ceil((b - a) / h)) + 1 for a, b in zip(lo, hi)]
        s.n = n
        ax = [(lo[i] + h * np.arange(n[i])).astype(F) for i in range(3)]
        s.X, s.Y, s.Z = ax[0][:, None, None], ax[1][None, :, None], ax[2][None, None, :]

    def dolu(s, v=9.0):
        return np.full(s.n, v, F)

    def alt(s, lo, hi):
        a = [max(0, int((lo[i] - s.lo[i]) / s.h)) for i in range(3)]
        b = [min(s.n[i], int((hi[i] - s.lo[i]) / s.h) + 2) for i in range(3)]
        if any(a[i] >= b[i] for i in range(3)):
            return None
        g = object.__new__(Izgara)
        g.h, g.n = s.h, [b[i] - a[i] for i in range(3)]
        g.lo = s.lo + s.h * np.array(a, F)
        g.X, g.Y, g.Z = s.X[a[0]:b[0]], s.Y[:, a[1]:b[1]], s.Z[:, :, a[2]:b[2]]
        g.dilim = tuple(slice(a[i], b[i]) for i in range(3))
        return g

# --- birleştirme
def smin(a, b, k):
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25
def smax(a, b, k): return -smin(-a, -b, k)
def yumusak(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)
def gauss(d2, r): return np.exp(-d2 / (r * r))

# --- biçimler
def kure(g, c, r): return np.sqrt((g.X-c[0])**2 + (g.Y-c[1])**2 + (g.Z-c[2])**2) - r
def elipsoit(g, c, r, donme=None):
    x, y, z = g.X-c[0], g.Y-c[1], g.Z-c[2]
    if donme is not None:
        R = donme
        x, y, z = (R[0][0]*x+R[1][0]*y+R[2][0]*z, R[0][1]*x+R[1][1]*y+R[2][1]*z, R[0][2]*x+R[1][2]*y+R[2][2]*z)
    k0 = np.sqrt((x/r[0])**2 + (y/r[1])**2 + (z/r[2])**2)
    k1 = np.sqrt((x/r[0]**2)**2 + (y/r[1]**2)**2 + (z/r[2]**2)**2)
    return k0 * (k0 - 1) / np.maximum(k1, 1e-5)
def kapsul(g, a, b, ra, rb=None):
    rb = ra if rb is None else rb
    a, b = np.array(a, F), np.array(b, F)
    d = b - a
    x, y, z = g.X-a[0], g.Y-a[1], g.Z-a[2]
    t = np.clip((x*d[0]+y*d[1]+z*d[2]) / max(float(d@d), 1e-9), 0, 1)
    return np.sqrt((x-d[0]*t)**2+(y-d[1]*t)**2+(z-d[2]*t)**2) - (ra+(rb-ra)*t)
def kutu(g, c, b, r, R=None):
    x, y, z = g.X-c[0], g.Y-c[1], g.Z-c[2]
    if R is not None:
        x, y, z = (R[0][0]*x+R[1][0]*y+R[2][0]*z, R[0][1]*x+R[1][1]*y+R[2][1]*z, R[0][2]*x+R[1][2]*y+R[2][2]*z)
    q = [np.abs(x)-b[0]+r, np.abs(y)-b[1]+r, np.abs(z)-b[2]+r]
    return (np.sqrt(np.maximum(q[0],0)**2+np.maximum(q[1],0)**2+np.maximum(q[2],0)**2)
            + np.minimum(np.maximum(q[0], np.maximum(q[1], q[2])), 0) - r)
def cokgen(x, y, pts):
    """İmzalı 2B çokgen uzaklığı (içi eksi)."""
    pts = np.array(pts, F)
    x, y = np.broadcast_arrays(x, y)
    d = np.full(x.shape, 1e9, F); ic = np.zeros(x.shape, bool)
    for i in range(len(pts)):
        a, b = pts[i], pts[i-1]
        e = b - a
        wx, wy = x-a[0], y-a[1]
        t = np.clip((wx*e[0]+wy*e[1]) / max(float(e@e), 1e-12), 0, 1)
        d = np.minimum(d, (wx-e[0]*t)**2+(wy-e[1]*t)**2)
        k = ((a[1] > y) != (b[1] > y)) & (x < (b[0]-a[0])*(y-a[1])/((b[1]-a[1]) or 1e-12)+a[0])
        ic ^= k
    d = np.sqrt(d)
    return np.where(ic, -d, d)
def egri(ys, vs):
    f = PchipInterpolator(ys, vs)
    return lambda y: f(np.clip(y, ys[0], ys[-1])).astype(F)
def donme(ax, derece):
    a = np.radians(derece); c, s = np.cos(a), np.sin(a)
    return np.array({'x': [[1,0,0],[0,c,-s],[0,s,c]], 'y': [[c,0,s],[0,1,0],[-s,0,c]], 'z': [[c,-s,0],[s,c,0],[0,0,1]]}[ax], F)
def bezier(p, n=8):
    p = np.array(p, float); t = np.linspace(0, 1, n+1)[:, None]
    if len(p) == 3: return (1-t)**2*p[0]+2*t*(1-t)*p[1]+t*t*p[2]
    return (1-t)**3*p[0]+3*t*(1-t)**2*p[1]+3*t*t*(1-t)*p[2]+t**3*p[3]
def tutam(D, g, p, r0, r1, k=0.25, n=8, uc=0.15):
    """Uçlara incelen saç tutamını alana ekler."""
    pts = bezier(p, n); m = max(r0, r1) + k + 3*g.h
    s = g.alt(pts.min(0)-m, pts.max(0)+m)
    if s is None: return
    d = None
    for i in range(n):
        ta, tb = i/n, (i+1)/n
        ra, rb = [max(uc*r0, (r0+(r1-r0)*min(1, t*2)) * (1-max(0, t-.45)/.55)**.8) for t in (ta, tb)]
        c = kapsul(s, pts[i], pts[i+1], ra, rb)
        d = c if d is None else np.minimum(d, c)
    D[s.dilim] = smin(D[s.dilim], d, k)

# --- yüzey çıkarma (naif surface nets)
def yuzey(D, g, kenar_kirp=None):
    D = np.asarray(D, F).copy()
    for ax in range(3):   # sınırda kapat
        i = [slice(None)]*3
        for e in (0, -1):
            i[ax] = e; D[tuple(i)] = np.maximum(D[tuple(i)], g.h*.5)
    ic = D < 0
    nx, ny, nz = D.shape
    say = np.zeros((nx-1, ny-1, nz-1), np.int8)
    for a in (0,1):
        for b in (0,1):
            for c in (0,1):
                say += ic[a:nx-1+a, b:ny-1+b, c:nz-1+c]
    akt = np.argwhere((say > 0) & (say < 8))
    idx = np.full(say.shape, -1, np.int64); idx[tuple(akt.T)] = np.arange(len(akt))
    top = np.zeros((len(akt), 3)); adet = np.zeros(len(akt))
    kose = [(a,b,c) for a in (0,1) for b in (0,1) for c in (0,1)]
    for i, p in enumerate(kose):
        for q in kose[i+1:]:
            if sum(abs(np.subtract(p, q))) != 1: continue
            da = D[tuple((akt+p).T)]; db = D[tuple((akt+q).T)]
            m = (da < 0) != (db < 0)
            t = np.where(m, da/np.where(m, da-db, 1), 0)
            top += (np.array(p)+t[:, None]*np.subtract(q, p))*m[:, None]; adet += m
    v = akt + top/adet[:, None]
    q4 = []
    for ax in range(3):
        u, w = (ax+1) % 3, (ax+2) % 3
        A = np.moveaxis(ic, ax, 0)
        deg = np.moveaxis(A[:-1] != A[1:], 0, ax)
        e = np.argwhere(deg)
        e = e[(e[:, u] > 0) & (e[:, w] > 0) & (e[:, u] < D.shape[u]-1) & (e[:, w] < D.shape[w]-1)]
        du = np.eye(3, dtype=int)[u]; dw = np.eye(3, dtype=int)[w]
        q = np.stack([idx[tuple((e-du-dw).T)], idx[tuple((e-dw).T)], idx[tuple(e.T)], idx[tuple((e-du).T)]], 1)
        yon = ic[tuple(e.T)]
        q[~yon] = q[~yon][:, ::-1]
        q4.append(q)
    q4 = np.concatenate(q4)
    G = np.gradient(D, g.h)
    ornek = lambda A, p: map_coordinates(A, p.T, order=1, mode='nearest')
    N = np.stack([ornek(G[i], v) for i in range(3)], 1)
    N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-6)
    ao = np.ones(len(v))
    for hh, w in ((2.5, .5), (6, .5)):
        ao -= w*np.clip(1-ornek(D, v+N*hh)/(hh*g.h), 0, 1)
    tri = np.concatenate([q4[:, [0,1,2]], q4[:, [0,2,3]]])
    P = g.lo + v*g.h
    return temizle(dict(P=P.astype(F), N=N.astype(F), T=tri, ao=np.clip(ao, 0, 1).astype(F)))

def temizle(m, tut=None):
    """Kullanılmayan köşeleri at; tut verilirse yalnızca o köşelere değen üçgenleri tut."""
    T = m['T']
    if tut is not None: T = T[tut[T].any(1)]
    kul = np.unique(T); yeni = np.full(len(m['P']), -1); yeni[kul] = np.arange(len(kul))
    r = {k: v[kul] for k, v in m.items() if k != 'T'}
    r['T'] = yeni[T]
    return r
def birlestir(ms):
    o = 0; T = []
    for m in ms: T.append(m['T']+o); o += len(m['P'])
    r = {k: np.concatenate([m[k] for m in ms]) for k in ms[0] if k != 'T'}
    r['T'] = np.concatenate(T); return r
def aynala(m):
    r = {k: v.copy() for k, v in m.items()}
    r['P'][:, 0] *= -1; r['N'][:, 0] *= -1; r['T'] = r['T'][:, ::-1]
    return r

# --- GLB
def glb_yaz(yol, kemikler, parcalar):
    """kemikler: [(ad, ebeveyn, konum)], parcalar: {ad: (rol, mesh)}; mesh: P N T renk(4) uv J W"""
    buf, gor, eri = bytearray(), [], []
    def ekle(a, ct, tip, hedef=None, mm=False, norm=False):
        while len(buf) % 4: buf.append(0)
        b = a.tobytes(); v = dict(buffer=0, byteOffset=len(buf), byteLength=len(b))
        if hedef: v['target'] = hedef
        buf.extend(b); gor.append(v)
        e = dict(bufferView=len(gor)-1, componentType=ct, count=len(a), type=tip)
        if norm: e['normalized'] = True
        if mm: e['min'], e['max'] = a.min(0).tolist(), a.max(0).tolist()
        eri.append(e); return len(eri)-1
    dugum, mesh, malz, mi = [], [], [], {}
    for ad, eb, kon in kemikler:
        ek = kemikler[eb][2] if eb >= 0 else (0,0,0)
        dugum.append(dict(name=ad, translation=[float(a-b) for a, b in zip(kon, ek)]))
        if eb >= 0: dugum[eb].setdefault('children', []).append(len(dugum)-1)
    ibm = np.zeros((len(kemikler), 4, 4), F)
    for i, k in enumerate(kemikler): ibm[i] = np.eye(4); ibm[i, 3, :3] = -np.array(k[2])
    skin = dict(joints=list(range(len(kemikler))), skeleton=0, inverseBindMatrices=ekle(ibm.reshape(-1, 16), 5126, 'MAT4'))
    kok = [0]
    for ad, (rol, m) in parcalar.items():
        if rol not in mi: mi[rol] = len(malz); malz.append(dict(name=rol))
        at = dict(POSITION=ekle(m['P'].astype('<f4'), 5126, 'VEC3', 34962, True),
                  NORMAL=ekle(m['N'].astype('<f4'), 5126, 'VEC3', 34962),
                  TEXCOORD_0=ekle(m['uv'].astype('<f4'), 5126, 'VEC2', 34962),
                  COLOR_0=ekle((np.clip(m['renk'], 0, 1)*255+.5).astype('u1'), 5121, 'VEC4', 34962, norm=True),
                  JOINTS_0=ekle(m['J'].astype('u1'), 5121, 'VEC4', 34962),
                  WEIGHTS_0=ekle(m['W'].astype('<f4'), 5126, 'VEC4', 34962))
        ix = ekle(m['T'].astype('<u4').reshape(-1), 5125, 'SCALAR', 34963)
        mesh.append(dict(name=ad, primitives=[dict(attributes=at, indices=ix, material=mi[rol])]))
        dugum.append(dict(name=ad, mesh=len(mesh)-1, skin=0)); kok.append(len(dugum)-1)
    while len(buf) % 4: buf.append(0)
    j = dict(asset=dict(version='2.0', generator='remember-your-name heykel.py'), scene=0, scenes=[dict(nodes=kok)],
             nodes=dugum, meshes=mesh, materials=malz, skins=[skin], accessors=eri, bufferViews=gor, buffers=[dict(byteLength=len(buf))])
    js = json.dumps(j).encode(); js += b' '*(-len(js) % 4)
    with open(yol, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, 28+len(js)+len(buf)))
        f.write(struct.pack('<II', len(js), 0x4E4F534A)+js+struct.pack('<II', len(buf), 0x004E4942)+bytes(buf))
