"""Deniz'in gerçekçi başı: MakeHuman bedeni + biçim ayarları -> dört yüz (menüdeki yuz seçenekleri), saç, sakal, kaş, göz.
Çıktı: <klasör>/yuz_<ad>.glb (betikler/arac/pisir_yuz.gd .res yapar) ve gorsel/yuz/*.png
Kullanım: python araclar/gercek_yuz.py <geçici klasör>"""
import json, struct, os, sys
import numpy as np
from PIL import Image, ImageFilter
from scipy.ndimage import gaussian_filter, distance_transform_edt
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from alt_bolme import bol, nrm
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); MH = K+'/varliklar/makehuman/'; Y = MH+'yuz/'
CIK = sys.argv[1]; GR = K+'/gorsel/yuz/'; os.makedirs(GR, exist_ok=True)
smooth = lambda a, b, x: (lambda t: t*t*(3-2*t))(np.clip((x-a)/(b-a), 0, 1))

from mh_yuz import obj_oku, hedef, B0, BT, BQ, YUZ, yap, Parca
IFADE = {'kirp': (('eye-left-closure', 1), ('eye-right-closure', 1)), 'cat': (('eyebrows-left-down', 1), ('eyebrows-right-down', 1)), 'kaldir': (('eyebrows-left-inner-up', 1), ('eyebrows-right-inner-up', 1)),
         'buz': (('mouth-pursing', 1),), 'ac': (('mouth-open', 1),)}
IF = {k: sum(w*hedef(a) for a, w in v) for k, v in IFADE.items()}

P = {k: Parca(m, o) for k, m, o in (
    ('goz', 'high-poly.mhclo', 'high-poly.obj'), ('kas_dolgun', 'eyebrow009.mhclo', 'eyebrow009.obj'), ('kas_ince', 'eyebrow012.mhclo', 'eyebrow012.obj'), ('kirpik', 'eyelashes01.mhclo', 'eyelashes01.obj'),
    ('sac_geriye', 'short04.mhclo', 'short04.obj'), ('sac_yandan', 'short03.mhclo', 'short03.obj'), ('sac_kivircik', 'short01.mhclo', 'short01.obj'), ('sac_uzun_daginik', 'o4saken_long01.mhclo', 'o4saken_long01.obj'),
    ('sac_topuz', 'rehmanpolanski_hair_bun_brown.mhclo', 'hair_bun_brown.obj'), ('sakal_kisa', 'grinsegold_beard_sigmund_wip.mhclo', 'beard_sigmund.obj'), ('sakal_uzun', 'rehmanpolanski_beard_viking.mhclo', 'beardviking.obj'),
    ('sakal_biyik', 'rehmanpolanski_moustache_viking.mhclo', 'moustacheviking.obj'))}

# --- oyunun iskeletine yerleştirme (metre): göz 1.685, boyun ekseni z -0.011
gozv = lambda V: P['goz'].yer(V)
def yerlestir(V):
    g = gozv(V); gy = (g[:, 1].min()+g[:, 1].max())/2; bas = np.unique(np.concatenate([q[0] for q in BQ])); tepe = V[bas, 1].max()
    s = .126/(tepe-gy)*.985; n = V[bas]; m = (abs(n[:, 1]-(gy-1.55)) < .12) & (abs(n[:, 0]) < .75); z0 = (n[m, 2].min()+n[m, 2].max())/2
    def f(p):
        o = np.stack([p[:, 0]*s, (p[:, 1]-gy)*s+1.685, (p[:, 2]-z0)*s-.012], 1); return o
    return f
def boyna_sig(o):
    """Yakanın içine sığsın: boyun aşağı doğru oyundaki boynun ölçüsüne iner."""
    k = smooth(1.575, 1.50, o[:, 1]); c = np.array([0, -.012]); r = o[:, [0, 2]]-c; u = np.linalg.norm(r/np.array([.0545, .058]), axis=1); h = np.where(u > 1, 1/np.maximum(u, 1e-6), 1)
    o = o.copy(); o[:, [0, 2]] = c+r*(1+(h-1)*k)[:, None]; return o

def ag(V, T, Q):
    return V, T, Q
# baş: gövdenin boyundan yukarısı
V_ref = yap(*YUZ['koseli']); f_ref = yerlestir(V_ref); R_ref = f_ref(V_ref)
sec = [q for q in BQ if len(q[0]) == 4 and all(R_ref[a, 1] > 1.445 and abs(R_ref[a, 0]) < .125 for a in q[0])]
kul = np.unique(np.concatenate([q[0] for q in sec])); yeni = {a: i for i, a in enumerate(kul)}
F0 = np.array([[yeni[a] for a in q[0]] for q in sec]); T0 = np.array([q[1] for q in sec])
M, F1, U1 = bol(F0, BT[T0], len(kul), 0); print('baş', len(kul), '->', M.shape[0], 'nokta')

# --- doku adaları: yalnız başta kullanılan parçalar yeni bir atlasa dizilir (genişlik x yükseklik piksel)
AW, AH = 1536, 2048
def adalar(U):
    k = np.round(U.reshape(-1, 2), 5); _, id_ = np.unique(k, axis=0, return_inverse=True); id_ = id_.reshape(-1, 4); e = np.arange(id_.max()+1)
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    r = np.concatenate([id_[:, 0]]*3); c = np.concatenate([id_[:, i] for i in (1, 2, 3)]); return connected_components(coo_matrix((np.ones(len(r)), (r, c)), shape=(len(e), len(e))), directed=False)[1][id_[:, 0]]
ADA = adalar(U1); YERL = []; UA = np.zeros_like(U1); yy = 4
for i in sorted(set(ADA), key=lambda i: -np.prod(np.ptp(U1[ADA == i].reshape(-1, 2), axis=0))):
    m = ADA == i; a = U1[m].reshape(-1, 2).min(0); b = U1[m].reshape(-1, 2).max(0); g = (b-a)*2048
    if a[0] > .6 and g[1] > 1200: r = (4, 4, 1016, 2040); boyut = r[2:]
    else: o = min(500/g[0], (1.0 if g[0] < 300 else 1.6), 620/g[1]); boyut = (g[0]*o, g[1]*o); r = (1026, yy, *boyut); yy += boyut[1]+8
    assert r[1]+r[3] <= AH, (i, r); YERL.append((i, a, b, r)); t = (U1[m]-a)/(b-a); UA[m] = np.stack([(r[0]+t[..., 0]*r[2])/AW, 1-(r[1]+(1-t[..., 1])*r[3])/AH], -1)
    print('ada', i, m.sum(), a.round(2), b.round(2), np.round(r))
ESKI = U1; U1 = UA

def kemik(o):
    """bas (4), boyun (3), göğüs (2)"""
    y = o[:, 1]+o[:, 2].clip(0, .06)*.55; b = smooth(1.515, 1.60, y); g = 1-smooth(1.44, 1.50, o[:, 1]); w = np.zeros((len(o), 4)); w[:, 0] = b*(1-g); w[:, 1] = (1-b)*(1-g); w[:, 2] = g
    return np.tile([4, 3, 2, 0], (len(o), 1)), w

class Cikti:
    def __init__(s): s.b = bytearray(); s.g = {'asset': {'version': '2.0'}, 'accessors': [], 'bufferViews': [], 'meshes': [], 'nodes': [], 'materials': [], 'scene': 0}
    def ek(s, a, t, ty, mm=False):
        a = np.ascontiguousarray(a, t); s.b.extend(b'\0'*(-len(s.b) % 4)); s.g['bufferViews'].append({'buffer': 0, 'byteOffset': len(s.b), 'byteLength': a.nbytes}); s.b.extend(a.tobytes())
        c = {'bufferView': len(s.g['bufferViews'])-1, 'componentType': {'f4': 5126, 'u4': 5125, 'u2': 5123}[t], 'count': len(a), 'type': ty}
        if mm: c['min'] = a.min(0).astype(float).tolist(); c['max'] = a.max(0).astype(float).tolist()
        s.g['accessors'].append(c); return len(s.g['accessors'])-1
    def parca(s, ad, F, T, v, n, mor=(), renk=None, jw=None, tarak=False):
        """F: köşe -> nokta, T: köşe -> uv (yüz x 3 ya da 4). mor: (ad, v, n)"""
        if F.shape[1] == 4: F, T = np.concatenate([F[:, [0, 1, 2]], F[:, [0, 2, 3]]]), np.concatenate([T[:, [0, 1, 2]], T[:, [0, 2, 3]]])
        F = F[:, ::-1] if False else F
        u = np.round(T.reshape(-1, 2), 6); ky, ters = np.unique(np.c_[F.reshape(-1), u], axis=0, return_inverse=True); ni = ky[:, 0].astype(int); uv = np.c_[ky[:, 1], 1-ky[:, 2]]
        # tanjant
        i = ters.reshape(-1, 3); p = v[ni]; e1, e2 = p[i[:, 1]]-p[i[:, 0]], p[i[:, 2]]-p[i[:, 0]]; d1, d2 = uv[i[:, 1]]-uv[i[:, 0]], uv[i[:, 2]]-uv[i[:, 0]]; r = d1[:, 0]*d2[:, 1]-d2[:, 0]*d1[:, 1]; r = np.where(abs(r) < 1e-12, 1e-12, r)[:, None]
        ta, bi = np.zeros_like(p), np.zeros_like(p); tt, bb = (e1*d2[:, 1:]-e2*d1[:, 1:])/r, (e2*d1[:, :1]-e1*d2[:, :1])/r
        for k in range(3): np.add.at(ta, i[:, k], tt); np.add.at(bi, i[:, k], bb)
        nn = n[ni]; ta -= nn*(ta*nn).sum(1, keepdims=True); l = np.linalg.norm(ta, axis=1, keepdims=True); ta = np.where(l > 1e-9, ta/np.maximum(l, 1e-9), [1., 0, 0]); el = np.where((np.cross(nn, ta)*bi).sum(1) < 0, -1., 1.)
        if tarak: # iki yarının birleştiği yerde parıltı kopmasın: tel yönü komşularla ortalanır
            from scipy.spatial import cKDTree
            tl = np.cross(nn, ta)*el[:, None]; tl *= np.where(tl[:, 1:2] > 0, -1, 1); kd = cKDTree(p); _, km = kd.query(p, 48, distance_upper_bound=.028); tl = np.vstack([tl, [0, 0, 0]]); n2 = np.vstack([nn, [0, 0, 0]])
            tl = tl[km].sum(1)+[0, -1e-4, 0]; nn = n2[km].sum(1); nn /= np.linalg.norm(nn, axis=1, keepdims=True); tl -= nn*(tl*nn).sum(1, keepdims=True); tl /= np.linalg.norm(tl, axis=1, keepdims=True); ta = np.cross(tl, nn); el = np.ones(len(p))
        J, W = kemik(v) if jw is None else jw
        at = {'POSITION': s.ek(p, 'f4', 'VEC3', True), 'NORMAL': s.ek(nn, 'f4', 'VEC3'), 'TANGENT': s.ek(np.c_[ta, el], 'f4', 'VEC4'), 'TEXCOORD_0': s.ek(uv, 'f4', 'VEC2'), 'JOINTS_0': s.ek(J[ni], 'u2', 'VEC4'), 'WEIGHTS_0': s.ek(W[ni], 'f4', 'VEC4')}
        if renk is not None: at['COLOR_0'] = s.ek(np.c_[renk[ni], np.ones(len(ni))], 'f4', 'VEC4')
        pr = {'attributes': at, 'indices': s.ek(i.reshape(-1), 'u4', 'SCALAR'), 'material': len(s.g['materials'])}; s.g['materials'].append({'name': ad.split('_')[0]}); m = {'name': ad, 'primitives': [pr]}
        if mor: pr['targets'] = [{'POSITION': s.ek((a-v)[ni], 'f4', 'VEC3', True), 'NORMAL': s.ek((b-n)[ni], 'f4', 'VEC3')} for _, a, b in mor]; m['weights'] = [0]*len(mor); m['extras'] = {'targetNames': [k for k, _, _ in mor]}
        s.g['meshes'].append(m); s.g['nodes'].append({'name': ad, 'mesh': len(s.g['meshes'])-1}); return len(i)
    def yaz(s, f):
        s.g['scenes'] = [{'nodes': list(range(len(s.g['nodes'])))}]; s.g['buffers'] = [{'byteLength': len(s.b)}]; js = json.dumps(s.g).encode(); js += b' '*(-len(js) % 4); s.b += b'\0'*(-len(s.b) % 4)
        open(f, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28+len(js)+len(s.b))+struct.pack('<I4s', len(js), b'JSON')+js+struct.pack('<I4s', len(s.b), b'BIN\0')+s.b)

def ortu(V, N):
    """Çukurların gölgesi: 96 yönden bakınca kaç kez görünüyor."""
    n = 96; i = np.arange(n)+.5; ph = np.arccos(1-2*i/n); th = np.pi*(1+5**.5)*i; D = np.stack([np.cos(th)*np.sin(ph), np.cos(ph), np.sin(th)*np.sin(ph)], 1); g = np.zeros(len(V)); t = np.zeros(len(V))
    for d in D:
        c = N@d; a = np.cross(d, [0, 1, 0.01]); a /= np.linalg.norm(a); b = np.cross(d, a); u = np.floor(np.c_[V@a, V@b]/.004).astype(int); u -= u.min(0); k = u[:, 0]*(u[:, 1].max()+1)+u[:, 1]; z = V@d; m = np.full(k.max()+1, -9.); np.maximum.at(m, k, z)
        w = c.clip(0); g += w*(z > m[k]-.0055); t += w
    return (g/np.maximum(t, 1e-6)).clip(0, 1)

def ucgen(q): # n kenarlı -> üçgen
    f, t = [], []
    for a, b in q:
        for i in range(1, len(a)-1): f.append([a[0], a[i], a[i+1]]); t.append([b[0], b[i], b[i+1]])
    return np.array(f), np.array(t)
def nrm3(v, F):
    n = np.zeros_like(v); c = np.cross(v[F[:, 1]]-v[F[:, 0]], v[F[:, 2]]-v[F[:, 0]])
    for i in range(3): np.add.at(n, F[:, i], c)
    return n/np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
def kart_normali(v, n, c=(0, 1.70, -.01), k=.65):
    """Saç kartlarının ışığı tek tek değil, kafanın yuvarlağı gibi gelsin."""
    r = v-np.array(c); r /= np.linalg.norm(r, axis=1, keepdims=True); s = np.sign((n*r).sum(1, keepdims=True)); s[s == 0] = 1; o = n*s*(1-k)+r*k; return o/np.linalg.norm(o, axis=1, keepdims=True)

for ad, tarif in YUZ.items():
    V = yap(*tarif)
    if ad == 'yarali': # kırılıp eğri kaynamış burun
        e = hedef('nose-trans-out'); V = V+.35*e
    f = yerlestir(V); c = Cikti(); top = 0
    morV = {k: V+IF[k] for k in IF}
    bas = lambda v: boyna_sig(M@boyna_sig(f(v)[kul]))
    v = bas(V); n = nrm(v, F1); ao = ortu(v, n); L = [(k, bas(m)) for k, m in morV.items()]
    top += c.parca('deri', F1, U1, v, n, [(k, a, nrm(a, F1)) for k, a in L], renk=np.repeat(ao[:, None], 3, 1))
    for k in P:
        if k.startswith('kas') and k != ('kas_dolgun' if ad in ('koseli', 'yarali') else 'kas_ince'): continue
        p = P[k]; o = f(p.yer(V)); F, T = ucgen(p.q); T = p.t[T]; nn = nrm3(o, F); mor = []; kis = lambda q: q
        if k in ('kirpik', 'kas_dolgun', 'kas_ince', 'sakal_kisa', 'sakal_uzun', 'sakal_biyik'): mor = [(i, f(p.yer(m))) for i, m in morV.items()]
        if k == 'goz':
            kor = (T[:, :, 0].mean(1) > .84) & (T[:, :, 1].mean(1) < .16) # saydam kornea
            for a, s in (('goz', ~kor), ('kornea', kor)): top += c.parca(a, F[s], T[s], o, nn)
            continue
        if k.startswith('kas'): k = 'kas'
        elif k != 'kirpik': nn = kart_normali(o, nn, k=.90 if k.startswith('sac') else .45)
        if k == 'sac_uzun_daginik': # omuza dökülen tutamlar yakanın dışından geçsin
            a = smooth(1.60, 1.53, o[:, 1]); r = o[:, [0, 2]]-[0, -.03]; u = np.linalg.norm(r/np.array([.135, .145]), axis=1); h = np.where(u < 1, 1/np.maximum(u, .2), 1); o[:, [0, 2]] = [0, -.03]+r*(1+(h-1)*a)[:, None]
        if k == 'sac_yandan': # kask gibi durmasın, perçem gözü açık bıraksın
            m_ = np.array([0, 1.70, -.005]); r = o-m_; l = np.linalg.norm(r, axis=1); h = np.where(l > .116, (.116+(l-.116)*.55)/l, 1); o = m_+r*h[:, None]
            a = smooth(.045, .08, o[:, 2]); o[:, 1] += a*np.maximum(0, 1.752-o[:, 1])*.72
        if k in ('sac_topuz', 'sac_kivircik'): o = o+kart_normali(o, nn, k=1.)*.0025
        if k == 'sac_topuz': # topuz küçülsün, enseye otursun
            a = smooth(-.085, -.105, o[:, 2])[:, None]; m_ = np.array([0, 1.735, -.098]); o = o*(1-a)+(m_+(o-m_)*np.array([.62, .62, .62])+[0, -.012, .006])*a
        if k == 'sac_uzun_daginik': # kabarık durmasın
            m_ = np.array([0, 1.70, -.005]); r = o-m_; l = np.linalg.norm(r*[1, 1, .9], axis=1); a = smooth(1.62, 1.68, o[:, 1]); h = np.where(l > .130, (.130+(l-.130)*.25)/l, 1); o = m_+r*(1+(h-1)*a)[:, None]
        if k.startswith('sac'): # hiçbir tel başın içine girmesin
            from scipy.spatial import cKDTree
            kd = cKDTree(v); pay = {'sac_yandan': .009, 'sac_uzun_daginik': .006}.get(k, .003)
            for _ in range(4):
                _, j = kd.query(o, 6); g = ((o[:, None]-v[j])*n[j]).sum(2).mean(1); y = n[j].mean(1); y /= np.linalg.norm(y, axis=1, keepdims=True); a = (o[:, 1] > 1.60)*(abs(g) < .05); o = o+y*(np.maximum(0, pay-g)*a)[:, None]
        mm = [(i, a, nn) for i, a in mor]
        if k == 'sakal_uzun': # göğse kadar inmesin
            def kis(q, y0=1.545, w=.62): q = q.copy(); q[:, 1] = np.where(q[:, 1] < y0, y0+(q[:, 1]-y0)*w, q[:, 1]); return q
            o = kis(o); mm = [(i, kis(a), nn) for i, a in mor]
        top += c.parca(k, F, T, o, nn, mm, tarak=k.startswith('sac'))
        if k == 'sakal_uzun': # keçi sakalı: aynı kartların yalnız çenedekileri
            s = (abs(o[F][:, :, 0]).max(1) < .030) & (o[F][:, :, 2].min(1) > .085); ks = lambda q: kis(q, 1.55, .5); top += c.parca('sakal_keci', F[s], T[s], ks(o), nn, [(i, ks(a), nn) for i, a, _ in mm])
        if k == 'sakal_kisa':
            s = (abs(o[F][:, :, 0]).max(1) < .034) & (o[F][:, :, 1].max(1) < 1.612) & (o[F][:, :, 2].min(1) > .07); top += c.parca('sakal_kecialt', F[s], T[s], o, nn, mm)
    c.yaz(f'{CIK}/yuz_{ad}.glb'); print(ad, top, 'üçgen', len(c.b)//1024, 'KB', 'çene', v[(v[:, 2] > .05), 1].min().round(3), 'burun', v[:, 2].max().round(3), 'en', np.ptp(v[v[:, 1] > 1.6, 0]).round(3))
    if ad == 'koseli': ref = v.copy()

# --- dokular
def atlas(f):
    k = Image.open(Y+f).convert('RGB'); o = Image.new('RGB', (AW, AH), k.getpixel((1200, 1900)))
    for i, a, b, r in sorted(YERL, key=lambda y: y[3][0]):
        q = 2/2048; kutu = ((a[0]-q)*2048, (1-b[1]-q)*2048, (b[0]+q)*2048, (1-a[1]+q)*2048); ol = (r[2]/((b[0]-a[0])*2048), r[3]/((b[1]-a[1])*2048)); w, h = int(r[2]+4*ol[0]), int(r[3]+4*ol[1])
        o.paste(k.resize((w, h), Image.LANCZOS, kutu), (int(r[0]-2*ol[0]), int(r[1]-2*ol[1])))
    return np.asarray(o).astype(float)/255
genc, yorgun = atlas('young_lightskinned_male_diffuse.png'), atlas('middleage_lightskinned_male_diffuse.png')
PM = np.zeros((AH, AW, 3)); dolu = np.zeros((AH, AW), bool); px = np.stack([U1[..., 0]*AW, (1-U1[..., 1])*AH], -1)
for q, a in zip(px, F1): # her pikselin baştaki yeri
    for t in ((0, 1, 2), (0, 2, 3)):
        p, w = q[list(t)], ref[a[list(t)]]; x0, y0 = np.floor(p.min(0)-1).astype(int).clip(0); x1, y1 = np.ceil(p.max(0)+1).astype(int); x1 = min(x1, AW-1); y1 = min(y1, AH-1)
        X, Yy = np.meshgrid(np.arange(x0, x1+1)+.5, np.arange(y0, y1+1)+.5); d = (p[1, 1]-p[2, 1])*(p[0, 0]-p[2, 0])+(p[2, 0]-p[1, 0])*(p[0, 1]-p[2, 1])
        if abs(d) < 1e-9: continue
        l0 = ((p[1, 1]-p[2, 1])*(X-p[2, 0])+(p[2, 0]-p[1, 0])*(Yy-p[2, 1]))/d; l1 = ((p[2, 1]-p[0, 1])*(X-p[2, 0])+(p[0, 0]-p[2, 0])*(Yy-p[2, 1]))/d; l2 = 1-l0-l1; m = (l0 > -.02) & (l1 > -.02) & (l2 > -.02)
        PM[y0:y1+1, x0:x1+1][m] = np.c_[l0[m], l1[m], l2[m]]@w; dolu[y0:y1+1, x0:x1+1] |= m
ix = distance_transform_edt(~dolu, return_distances=False, return_indices=True); PM = PM[ix[0], ix[1]]; genc, yorgun = genc[ix[0], ix[1]], yorgun[ix[0], ix[1]]
X, Yy, Z = PM[..., 0], PM[..., 1], PM[..., 2]; ax = abs(X); rk = np.random.default_rng(7)
bas_ada = np.zeros((AH, AW), bool); bas_ada[:, :1022] = True
# saç dibi: dokudaki kahverengi bölge
lum = lambda i: i@np.array([.3, .59, .11])
yuz_l = np.median(lum(yorgun)[(ax < .03) & (Yy > 1.71) & (Yy < 1.735) & (Z > .08) & bas_ada])
sacli = smooth(.90, .74, gaussian_filter(lum(yorgun), 9)/yuz_l)*smooth(1.60, 1.66, Yy+(-Z).clip(0)*.6)*smooth(.095, .06, Z-(Yy-1.74).clip(0)*.9)*bas_ada
sacli = gaussian_filter(sacli, 5)
# sakal bölgesi (metre): bıyık, çene, yanaklar, şakağa çıkan favori
kz = gaussian_filter(yorgun[..., 0]-yorgun[..., 1], 3); mz = (ax < .012) & (Z > .10) & (Yy < 1.645) & (Yy > 1.56) & bas_ada; AGIZ = float(np.median(Yy[mz & (kz > np.quantile(kz[mz], .85))])); print('ağız', AGIZ); Yd = Yy-AGIZ+1.6165
sinir = np.interp(ax, [0, .012, .028, .045, .062, .075, .11], [1.640, 1.640, 1.630, 1.612, 1.622, 1.668, 1.70])
sakal = smooth(.004, -.006, Yd-sinir)*smooth(1.535, 1.557, Yd+(.05-Z).clip(0)*.25)*smooth(-.005, .018, Z)
dudak = np.hypot(X/.0275, (Yy-AGIZ)/.0105); sakal *= smooth(.95, 1.25, dudak)*bas_ada
sakal = gaussian_filter(sakal, 14)*smooth(.92, 1.15, dudak)*(.75+.25*gaussian_filter(rk.normal(size=(AH, AW)), 22)*40).clip(.35, 1)
# kıl noktaları
g1 = gaussian_filter(rk.normal(size=(AH, AW)), (1.0, .6)); g1 /= g1.std(); kil = smooth(.5, 1.8, g1)
# yara: sol kaştan elmacığa inen eski kesik
t = np.linspace(0, 1, 60)[:, None]; A, B, C = np.array([.038, 1.722]), np.array([.047, 1.690]), np.array([.043, 1.640]); cz = (1-t)**2*A+2*t*(1-t)*B+t*t*C; cz[:, 0] += .0012*np.sin(t[:, 0]*23)
u = np.full((AH, AW), 9.); m = (X > .02) & (X < .07) & (Yy > 1.62) & (Yy < 1.74) & (Z > .02) & bas_ada
u[m] = np.min(np.hypot(X[m][:, None]-cz[None, :, 0], Yy[m][:, None]-cz[None, :, 1]), 1); yara = smooth(.0024, .0007, u)
Image.fromarray((np.stack([sakal, sacli, yara, kil], -1)*255).astype('u1'), 'RGBA').save(GR+'maske.png')
# gözenek, ince kırışık ve yara kabarıklığı -> normal
def gur(s): a = gaussian_filter(rk.normal(size=(AH, AW)), s, mode='wrap'); return a/a.std()
gz = gur(1.3); gz = -smooth(.4, 2.2, gz)*1.0+gur(2.6)*.12+gur((1.2, 5))*.10
alin = np.exp(-((((Yy-1.735)/.0085+.25*np.sin(X*90)) % 2-1)/.22)**2)*smooth(.055, .03, ax)*smooth(1.725, 1.735, Yy)*smooth(1.775, 1.765, Yy)*smooth(.06, .09, Z)
h0 = gz*.55*(1-.75*sacli)-alin*1.7+kil*sakal*.3
for son, h in (("", h0), ("_yara", h0+yara*2.6-smooth(.0010, .0004, u)*3.4)):
    gy, gx = np.gradient(h); n = np.stack([-gx*.55, gy*.55, np.ones_like(gx)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); Image.fromarray(((n*.5+.5)*255).astype('u1')).save(GR+f'deri_nor{son}.png')
ort = lambda i: np.median(i[(ax < .035) & (Yy > 1.70) & (Yy < 1.735) & (Z > .07) & bas_ada], 0)
for a, i in (('genc', genc), ('yorgun', yorgun)):
    # saç dibinin rengi ayrı katman olarak gelsin: deri orada da temiz
    k = i/np.maximum(gaussian_filter(i, (14, 14, 0)), .02); temiz = ort(i)*np.array([.97, .95, .94])*(1+(k-1)*.35); i = i*(1-sacli[..., None])+temiz*sacli[..., None]
    Image.fromarray((i.clip(0, 1)*255).astype('u1')).save(GR+f'deri_{a}.jpg', quality=93); print(a, 'orta renk', ort(i).round(3))
json.dump({'genc': ort(genc).round(4).tolist(), 'yorgun': ort(yorgun).round(4).tolist()}, open(K+'/modeller/deniz/yuz.json', 'w'))
# saç ve kaş: renksiz, parlaklığı 0.5 çevresinde; rengi menüden gelir
for f, a, b in (('short04_diffuse', 'sac_geriye', 1024), ('short03_diffuse', 'sac_yandan', 1024), ('short01_diffuse', 'sac_kivircik', 1024), ('o4saken_long01', 'sac_uzun_daginik', 1024), ('Hair_bun_brown', 'sac_topuz', 1024),
                ('Material_Diffuse_Color1_d', 'sakal_kisa', 1024), ('BeardViking', 'sakal_uzun', 1024), ('MoustacheViking', 'sakal_biyik', 512), ('eyebrow009', 'kas_dolgun', 512), ('eyebrow012', 'kas_ince', 512), ('eyelashes01', 'kirpik', 512)):
    i = np.asarray(Image.open(Y+f+'.png').convert('RGBA')).astype(float)/255; al = i[..., 3]; l = lum(i[..., :3]); m = al > .5; md, sp = np.median(l[m]), max(l[m].std(), .02); l = (.5+(l-md)/sp*.14).clip(.06, 1)
    ix = distance_transform_edt(al < .3, return_distances=False, return_indices=True); l = l[ix[0], ix[1]] # kenarda beyaz hâle kalmasın
    o = Image.fromarray((np.stack([l, l, l, al], -1)*255).astype('u1'), 'RGBA'); o = Image.merge('RGBA', [c.resize((b, b), Image.LANCZOS) for c in o.split()]); o.save(GR+a+'.png')
Image.open(Y+'brown_eye.png').convert('RGB').resize((512, 512), Image.LANCZOS).save(GR+'goz.png')
