"""Gerçekçi Ece: MakeHuman bedeni (8 yaş), elde dikilmiş giysi, Quaternius hareketleri -> modeller/ece/ece.glb
Kemiklerin dinlenme dönüşü sıfırdır; bütün ölçüler metre."""
import json, struct, sys, os
import numpy as np
from scipy.spatial import cKDTree
from scipy.interpolate import LinearNDInterpolator
from scipy.spatial.transform import Rotation as Rt
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from heykel import *
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); MH = K+'/varliklar/makehuman/'
BOY = 1.27

# --- beden
def obj_oku(f):
    v, t, yuz, g = [], [], [], ''
    for l in open(f, encoding='utf8'):
        p = l.split()
        if not p: continue
        if p[0] == 'v': v.append([float(x) for x in p[1:4]])
        elif p[0] == 'vt': t.append([float(x) for x in p[1:3]])
        elif p[0] == 'g': g = p[1]
        elif p[0] == 'f':
            q = [x.split('/') for x in p[1:]]
            yuz.append((g, [int(x[0])-1 for x in q], [int(x[1])-1 if len(x) > 1 and x[1] else 0 for x in q]))
    return np.array(v), np.array(t), yuz
V, UV, YUZ = obj_oku(MH+'base.obj')
def hedef(ad, w):
    for l in open(MH+ad+'.target', encoding='utf8'):
        if l[0] != '#' and l.strip():
            a = l.split(); V[int(a[0])] += w*np.array([float(x) for x in a[1:4]])
bebek = (0.1875-7/48)/0.1875                     # MakeHuman yaş ölçeği: 8 yaş
for y, w in (('baby', bebek), ('child', 1-bebek)):
    hedef('caucasian-female-'+y, w)
    for a, b in (('average', .7), ('min', .3)): hedef(f'universal-female-{y}-averagemuscle-{a}weight', w*b)
gov = np.unique(np.concatenate([f[1] for f in YUZ if f[0] == 'body']))
olc = BOY/np.ptp(V[gov, 1]); V *= olc; V[:, 1] -= V[gov, 1].min()

# --- iskelet
sk = json.load(open(MH+'default.mhskel', encoding='utf8'))
def ek(b, u='head'): return V[sk['joints'][sk['bones'][b][u]]].mean(0)
KEMIK = [('hips', None, 'root', 'DEF-hips'), ('spine1', 'hips', 'spine04', 'DEF-spine.001'), ('spine2', 'spine1', 'spine02', 'DEF-spine.002'),
         ('spine3', 'spine2', 'spine01', 'DEF-spine.003'), ('neck', 'spine3', 'neck01', 'DEF-neck'), ('head', 'neck', 'head', 'DEF-head')]
for s in 'LR':
    KEMIK += [('shoulder.'+s, 'spine3', 'clavicle.'+s, 'DEF-shoulder.'+s), ('upper_arm.'+s, 'shoulder.'+s, 'upperarm01.'+s, 'DEF-upper_arm.'+s),
              ('forearm.'+s, 'upper_arm.'+s, 'lowerarm01.'+s, 'DEF-forearm.'+s), ('hand.'+s, 'forearm.'+s, 'wrist.'+s, 'DEF-hand.'+s)]
    for i, p in enumerate(('thumb', 'f_index', 'f_middle', 'f_ring', 'f_pinky')):
        for j in (1, 2, 3):
            KEMIK.append((f'{p}.0{j}.{s}', 'hand.'+s if j == 1 else f'{p}.0{j-1}.{s}', f'finger{i+1}-{j}.{s}', f'DEF-{p}.0{j}.{s}'))
    KEMIK += [('thigh.'+s, 'hips', 'upperleg01.'+s, 'DEF-thigh.'+s), ('shin.'+s, 'thigh.'+s, 'lowerleg01.'+s, 'DEF-shin.'+s),
              ('foot.'+s, 'shin.'+s, 'foot.'+s, 'DEF-foot.'+s), ('toe.'+s, 'foot.'+s, 'toe2-1.'+s, 'DEF-toe.'+s)]
AD = [k[0] for k in KEMIK]; NO = {a: i for i, a in enumerate(AD)}
EB = [-1 if k[1] is None else NO[k[1]] for k in KEMIK]; P = np.array([ek(k[2]) for k in KEMIK])
P[NO['hips']] = (P[NO['thigh.L']]+P[NO['thigh.R']])/2+[0, .02, 0]
def esle(b):
    s = b[-2:] if b[-2:] in ('.L', '.R') else ''
    q = b[:-2] if s else b
    for a, c in (('clavicle', 'shoulder'), ('shoulder01', 'shoulder'), ('upperarm', 'upper_arm'), ('lowerarm', 'forearm'), ('wrist', 'hand'), ('metacarpal', 'hand'),
                 ('upperleg', 'thigh'), ('lowerleg', 'shin'), ('foot', 'foot'), ('toe', 'toe')):
        if q.startswith(a): return c+s
    if q.startswith('finger'):
        return ['thumb', 'f_index', 'f_middle', 'f_ring', 'f_pinky'][int(q[6])-1]+'.0'+q[8]+s
    return {'root': 'hips', 'pelvis': 'hips', 'spine05': 'hips', 'spine04': 'spine1', 'spine03': 'spine1', 'spine02': 'spine2', 'breast': 'spine2', 'spine01': 'spine3',
            'neck01': 'neck', 'neck02': 'neck', 'neck03': 'neck'}.get(q, 'head')
W = np.zeros((len(V), len(AD)))
for b, l in json.load(open(MH+'default_weights.mhw', encoding='utf8'))['weights'].items():
    l = np.array(l); W[l[:, 0].astype(int), NO[esle(b)]] += l[:, 1]
var = W.sum(1) > 1e-6; W[var] /= W[var].sum(1, keepdims=True)
print('ağırlıksız nokta', (~var).sum(), 'boy', BOY, 'omuz', P[NO['upper_arm.L']].round(3), 'bilek', P[NO['hand.L']].round(3), 'kalça', P[NO['thigh.L']].round(3), 'diz', P[NO['shin.L']].round(3), 'baş', P[NO['head']].round(3))

PARCA = []     # ad, nokta, normal, yüz, ağırlık, uv, uv2, renk
def normal(v, f):
    n = np.zeros_like(v); c = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]])
    for i in range(3): np.add.at(n, f[:, i], c)
    return n/np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
def ucgen(q): return np.concatenate([[(a[0], a[i], a[i+1])] for a in q for i in range(1, len(a)-1)])
def uvli(ad, v, w, yuzler, uv):
    """OBJ yüzleri: (nokta, uv) çiftleri ayrı köşe olur; normaller birleşik yüzeyden gelir."""
    f = ucgen([a for a, _ in yuzler]); n = normal(v, f); c = {}; yeni = []
    for a, b in yuzler:
        yeni.append([c.setdefault((x, y), len(c)) for x, y in zip(a, b)])
    i = np.array(list(c)); PARCA.append((ad, v[i[:, 0]], n[i[:, 0]], ucgen(yeni), w[i[:, 0]], uv[i[:, 1]]*[1, -1]+[0, 1], None, None))

# eller: kolun ağzından görünen kadarı
el = {'hand.L', 'hand.R'} | {a for a in AD if a.startswith(('thumb', 'f_'))}
ew = W[:, [NO[a] for a in el]].sum(1); bil = np.minimum(np.linalg.norm(V-P[NO['hand.L']], axis=1), np.linalg.norm(V-P[NO['hand.R']], axis=1))
uvli('Eller', V, W, [(a, b) for g, a, b in YUZ if g == 'body' and all(ew[x] > .5 or (bil[x] < .05 and ew[x] > .0) or bil[x] < .035 for x in a)], UV)

# ayakkabı
sv, suv, sy = obj_oku(MH+'shoes01.obj'); ol = {}; L = []; ver = False
for l in open(MH+'shoes01.mhclo', encoding='utf8'):
    p = l.split()
    if not p: continue
    if p[0][1:] == '_scale': ol['xyz'.index(p[0][0])] = abs(V[int(p[1])]-V[int(p[2])])['xyz'.index(p[0][0])]/float(p[3])
    elif p[0] == 'verts': ver = True
    elif ver and p[0].lstrip('-').isdigit(): L.append([float(x) for x in p])
    elif ver: ver = False
o3 = np.array([ol[i] for i in range(3)]); av = np.zeros((len(L), 3)); aw = np.zeros((len(L), len(AD)))
for i, p in enumerate(L):
    if len(p) == 1: av[i] = V[int(p[0])]; aw[i] = W[int(p[0])]
    else:
        ii = [int(x) for x in p[:3]]; b = np.array(p[3:6]); av[i] = b@V[ii]+np.array(p[6:9])*o3; aw[i] = np.maximum(b, 0)@W[ii]
aw /= aw.sum(1, keepdims=True); taban = av[:, 1].min()
uvli('Ayakkabi', av, aw, [(a, b) for _, a, b in sy], suv)

# --- giysi: uzaklık alanı
don = np.unique(np.concatenate([f[1] for f in YUZ if f[0] == 'body'])); DV, DW = V[don], W[don]; AG = cKDTree(DV)
def agirlik(v, izin=None, k=10):
    d, i = AG.query(v, k); a = 1/(d+.004)**2; w = np.einsum('nk,nkj->nj', a/a.sum(1, keepdims=True), DW[i])
    if izin: 
        m = np.zeros(len(AD)); m[[NO[x] for x in izin]] = 1; w = w*m+1e-9*m
    return w/w.sum(1, keepdims=True)
def yay(w, f, n):
    """Ağırlıkları yüzey boyunca yumuşatır, kumaş bükülünce kırılmaz."""
    from scipy.sparse import coo_matrix, diags
    e = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]); N = len(w)
    A = coo_matrix((np.ones(len(e)*2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), (N, N)).tocsr(); A = diags(1/np.maximum(np.asarray(A.sum(1)).ravel(), 1))@A
    for _ in range(n): w = .4*w+.6*(A@w)
    return w/w.sum(1, keepdims=True)
def gur(g, s, t=0):
    """Yumuşak, yönsüz gürültü (sinüs toplamı)."""
    r = np.random.default_rng(t); d = 0
    for i in range(7):
        k = r.normal(size=3); k *= s*(.6+.9*r.random())/np.linalg.norm(k); d = d+np.sin(g.X*k[0]+g.Y*k[1]+g.Z*k[2]+r.random()*6.28)
    return d/3.0
def kumas(ad, D, g, w_f):
    q = yuzey(D, g); v, f = q['P'].astype(float), q['T']
    n = normal(v, f); c = v[f].mean(1)
    if (np.einsum('ij,ij->i', n[f[:, 0]], np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]))).sum() < 0: f = f[:, ::-1]; n = -n
    dis = v+n*g.h*2; i = np.clip(((dis-g.lo)/g.h).round().astype(int), 0, np.array(D.shape)-1)
    if (D[tuple(i.T)] < 0).mean() > .5: f = f[:, ::-1]; n = -n
    ao = np.ones(len(v))          # açıklık: normal boyunca ilerleyince yüzeye ne kadar yakın kalınıyor
    for a, p in ((.012, .35), (.03, .35), (.06, .3)):
        i = np.clip(((v+n*a-g.lo)/g.h).round().astype(int), 0, np.array(D.shape)-1); ao -= p*np.clip(1-D[tuple(i.T)]/a, 0, 1)
    w = w_f(v, f); PARCA.append((ad, v, n, f, w, v[:, :2], np.c_[v[:, 2], np.clip(ao, 0, 1)], np.c_[n*.5+.5, np.ones(len(v))]))
    print(ad, len(v), 'nokta', len(f), 'üçgen')
J = lambda a: P[NO[a]]
kol = [a+'.'+s for s in 'LR' for a in ('upper_arm', 'forearm', 'hand')]
kw = DW[:, [NO[a] for a in kol] + [NO[a] for a in el if a[:4] != 'hand']].sum(1); bw = DW[:, [NO['head'], NO['neck']]].sum(1)
GO = DV[(kw < .5) & (bw < .5)]
def dilim(y, b=.018):
    q = GO[np.abs(GO[:, 1]-y) < b]; return np.abs(q[:, 0]).max(), q[:, 2].min(), q[:, 2].max()
omz, dz, kal = J('upper_arm.L'), J('shin.L'), J('thigh.L'); ust = J('neck')[1]+.035; etek = dz[1]+.045
ys = np.linspace(kal[1]-.03, ust-.045, 14); d3 = np.array([dilim(y) for y in ys]); gog = d3[5:11, 0].max()
a_ = d3[:, 0]+.020; on = d3[:, 2]+.026; ar = d3[:, 1]-.020
for i in range(len(ys)):                         # çocuk paltosu: belden kısılmaz, aşağı açılır
    if ys[i] < ys[8]: t = (ys[8]-ys[i])/(ys[8]-ys[0]); a_[i] = max(a_[i], a_[8]+.012*t); on[i] = max(on[i], on[8]+.004*t); ar[i] = min(ar[i], ar[8]-.006*t)
ys2 = np.r_[etek-.03, etek+.10, ys, ust]; a2 = np.r_[a_[0]+.040, a_[0]+.022, a_, .058]; o2 = np.r_[on[0]+.044, on[0]+.026, on, J('neck')[2]+.050]; r2 = np.r_[ar[0]-.040, ar[0]-.022, ar, J('neck')[2]-.050]
fa, fo, fr = egri(ys2, a2), egri(ys2, o2), egri(ys2, r2)
g = Izgara((-.52, etek-.04, -.24), (.52, ust+.03, .26), .0048)
def govde(pay=0.):
    a, o, r = fa(g.Y)+pay, fo(g.Y)+pay, fr(g.Y)-pay; c, b = (o+r)/2, (o-r)/2
    k = (np.abs(g.X/a)**2.5+np.abs((g.Z-c)/b)**2.5)**(1/2.5); return (k-1)*np.minimum(a, b)*.92
aci = np.arctan2(g.X, g.Z-.01); asg = yumusak(ys[7], etek, g.Y)
kv = asg*(.0085*np.sin(aci*9+1.2*np.sin(g.Y*9))+.004*np.sin(aci*17+.8+g.Y*14))+.0022*gur(g, 26, 3)+.0014*gur(g, 60, 5)
D = govde()-kv
for s, i in (('L', 1), ('R', -1)):
    o, e, b = J('upper_arm.'+s), J('forearm.'+s), J('hand.'+s); u = (b-e)/np.linalg.norm(b-e); b = b+u*.004
    q = smin(kapsul(g, o+[-i*.012, -.004, 0], e, .050, .043), kapsul(g, e, b, .043, .039), .02)
    t = ((g.X-e[0])*u[0]+(g.Y-e[1])*u[1]+(g.Z-e[2])*u[2]); yk = gauss(t*t, .055)
    q = q-.0042*yk*np.sin(t*165+2.2*np.sin(g.Z*60+i))-.0022*np.sin(t*95+3*np.sin(g.X*30+g.Z*40))*yumusak(-.02, .09, t)-.0018*gur(g, 40, 8+i)
    q = smax(q, t-np.linalg.norm(b-e), .006)
    q = np.minimum(q, smax(smax(kapsul(g, e, b, .046, .0425), t-np.linalg.norm(b-e), .003), np.linalg.norm(b-e)-.040-t, .003))      # kol ağzı kapağı
    q = smax(q, -smax(kapsul(g, e, b+u*.05, .031), np.linalg.norm(b-e)-.05-t, .004), .003)
    D = smin(D, q, .030)
D = smax(D, etek-g.Y, .004); ic_ = smax(govde(-.013)-kv, g.Y-(etek+.13), .01); D = smax(D, -ic_, .003)
D = smax(D, g.Y-ust, .008)
one = g.Z > .02
D = D-np.where(one, .0032*yumusak(.0275, .0245, g.X)*yumusak(-.060, -.055, g.X)*yumusak(ust-.03, ust-.06, g.Y), 0)     # ön kapama payı
D = D+np.where(one, .0022*gauss((g.X-.0262)**2, .0022), 0)
cy = kal[1]-.005
for i in (-1, 1):                                # cep kapakları
    x = (g.X-i*.082); m = yumusak(.042, .039, np.abs(x))*yumusak(.021, .018, np.abs(g.Y-cy-.10*i*x)); D = D-np.where(one, .0045*m, 0)
D = D-.0016*yumusak(etek+.024, etek+.021, g.Y)
def pw(v, f):
    w = agirlik(v, [a for a in AD if a not in el and not a.startswith(('neck', 'head', 'foot', 'toe', 'shin'))]); w = yay(w, f, 14)
    t = yumusak(kal[1]+.05, etek, v[:, 1])*.62; ko = w[:, [NO[a] for a in AD if 'arm' in a]].sum(1); t = t*(1-np.clip(ko*3, 0, 1)); sg = 1/(1+np.exp(-v[:, 0]/.035))
    h = np.zeros_like(w); h[:, NO['hips']] = 1-t; h[:, NO['thigh.L']] = t*sg; h[:, NO['thigh.R']] = t*(1-sg)
    m = (yumusak(kal[1]+.09, kal[1]+.02, v[:, 1])*(1-np.clip(ko*3, 0, 1)))[:, None]; return w*(1-m)+h*m
kumas('Palto', D, g, pw)
PD, PG = D, g
def yuzeyde(x, y):                                # önden bakınca paltonun yüzeyi
    i = int(round((x-PG.lo[0])/PG.h)); j = int(round((y-PG.lo[1])/PG.h)); k = np.where(PD[i, j] < 0)[0].max(); return PG.lo[2]+PG.h*k
# düğmeler
db = {'v': [], 'f': [], 'w': []}; pv, pw_ = PARCA[-1][1], PARCA[-1][4]; pt = cKDTree(pv)
yd = [J('spine3')[1]-.015-i*.083 for i in range(4)]
for y in yd:
    z = yuzeyde(-.016, y); n = 28; pr = [(0, .0040), (.0055, .0036), (.0085, .0042), (.0112, .0040), (.0122, .0022), (.0118, -.002)]; b0 = sum(map(len, db['v']))
    egim = (yuzeyde(-.016, y+.015)-yuzeyde(-.016, y-.015))/.03
    v = np.array([[-.016+r*np.sin(2*np.pi*i/n), y+r*np.cos(2*np.pi*i/n), z+h+.0015+egim*r*np.cos(2*np.pi*i/n)] for r, h in pr for i in range(n)])
    db['f'] += [[b0+a*n+i, b0+(a+1)*n+i, b0+(a+1)*n+(i+1) % n, b0+a*n+(i+1) % n] for a in range(len(pr)-1) for i in range(n)]; db['v'].append(v); db['w'].append(np.repeat(pw_[pt.query([[-.016, y, z]])[1]], len(v), 0))
v = np.concatenate(db['v']); f = ucgen(db['f']); n = normal(v, f)
if n[:, 2].mean() < 0: f = f[:, ::-1]; n = -n
PARCA.append(('Dugme', v, n, f, np.concatenate(db['w']), v[:, :2]*20, None, None))

# pantolon
g = Izgara((-.22, .02, -.16), (.22, kal[1]+.10, .18), .0048); D = None
def yaricap(c, y, b=.012):
    q = DV[(np.abs(DV[:, 1]-y) < b) & (np.sign(DV[:, 0]) == np.sign(c[0])) & (kw < .3)]; return np.abs(q[:, 0]-c[0]).max()
for s in 'LR':
    k, d, a = J('thigh.'+s), J('shin.'+s), J('foot.'+s); al = a+[0, -.012, 0]
    q = smin(kapsul(g, k+[0, -.01, 0], d, .078, .056), kapsul(g, d, al, .056, .046), .03); u = g.Y
    q = q-.0040*np.sin((u-d[1])*120+2*np.sin(g.X*50+g.Z*30))*gauss((u-d[1])**2, .06)-.0050*np.sin((u-a[1])*150+2.4*np.sin(g.X*45-g.Z*55))*yumusak(a[1]+.13, a[1]+.02, u)-.0020*gur(g, 34, 12)
    q = smax(q, al[1]-u, .005); q = smax(q, -smax(kapsul(g, d, al-[0, .05, 0], .046, .040), u-(al[1]+.06), .005), .003); D = q if D is None else smin(D, q, .02)
D = smin(D, elipsoit(g, J('hips')+[0, .0, .0], (.115, .085, .088)), .03)
kumas('Pantolon', D, g, lambda v, f: yay(agirlik(v, ['hips']+[a+'.'+s for a in ('thigh', 'shin') for s in 'LR']), f, 8))

# atkı: iki dolam, önden iki uç
b = J('neck')+[0, .012, .010]; g = Izgara((-.17, b[1]-.40, -.14), (.17, b[1]+.085, .22), .0042); D = None
r = np.sqrt((g.X/1.10)**2+(g.Z-b[2])**2); ac = np.arctan2(g.X, g.Z-b[2])
for i, (R, y, eg, a, h) in enumerate(((.083, -.006, .16, .024, .030), (.076, .030, -.13, .021, .026))):
    yy = g.Y-b[1]-y+eg*(g.Z-b[2])*.9-.10*eg*g.X-.008*np.sin(ac*2+i*2)
    q = np.sqrt(((r-R-.005*np.sin(ac*3+i))/a)**2+(yy/h)**2); q = (q-1)*a*.9-.0040*np.sin(yy*230+1.6*np.sin(ac*3+i*2))-.0022*np.sin(ac*13+yy*60+i)
    D = q if D is None else smin(D, q, .006)
def uc(x0, y0, y1, en, eg, kat):
    y = np.clip(g.Y, y1, y0); zz = np.interp(y.ravel(), *np.array([(t, yuzeyde(np.clip(x0+eg*(y0-t), -.1, .1), min(t, ust-.012))) for t in np.linspace(y1, y0, 24)]).T).reshape(y.shape)
    mx = g.X-(x0+eg*(y0-g.Y)); z = g.Z-zz-.012-kat-.005*np.sin(mx*90+1)*1.0-.10*np.maximum(g.Y-(y0-.06), 0)
    q = np.sqrt(np.maximum(np.abs(mx)-en+.008, 0)**2+np.maximum(np.abs(z)-.001, 0)**2)-.0085; q = smax(q, np.maximum(y1-g.Y, g.Y-y0), .004)
    return q+.0010*np.sin(mx*420)
UCY = b[1]-.02; rn0 = np.random.default_rng(7)
D = smin(D, uc(.030, UCY+.015, UCY-.255, .036, .10, .012), .010); D = smin(D, uc(-.006, UCY+.012, UCY-.175, .034, -.16, .002), .006)
for x0, eg, y1, en in ((.030, .10, UCY-.255, .036), (-.006, -.16, UCY-.175, .034)):       # püsküller
    for k in range(5):
        x = x0+eg*(UCY+.015-y1)+(k-2)*en*.46; z = yuzeyde(np.clip(x, -.1, .1), y1-.02)+.016; e_ = rn0.normal(size=2)*.005
        D = smin(D, kapsul(g, (x, y1+.006, z), (x+e_[0], y1-.034-.006*rn0.random(), z+abs(e_[1])), .0056, .0042), .0015)
AD += ['atki1', 'atki2']; EB += [NO['spine3'], len(P)]; P = np.r_[P, [[.032, UCY-.03, yuzeyde(.03, UCY-.05)+.01], [.045, UCY-.14, yuzeyde(.04, UCY-.14)+.01]]]; NO = {a: i for i, a in enumerate(AD)}
PARCA = [(p[0], p[1], p[2], p[3], np.c_[p[4], np.zeros((len(p[4]), 2))], *p[5:]) for p in PARCA]
def sw(v, f):
    w = np.zeros((len(v), len(AD))); t = yumusak(b[1]-.03, b[1]+.05, v[:, 1])*.5; w[:, NO['neck']] = t; w[:, NO['spine3']] = 1-t
    a = yumusak(UCY-.02, UCY-.07, v[:, 1])*(v[:, 2] > b[2]+.03); c = yumusak(UCY-.11, UCY-.17, v[:, 1])*a
    w *= (1-a)[:, None]; w[:, NO['atki1']] = a-c; w[:, NO['atki2']] = c; return w
kumas('Atki', D, g, sw)

# --- kese kâğıdı: katlı, buruşuk, dibi yukarıda
rn = np.random.default_rng(11)
def burus(p, n, boy, seed, lo, hi):
    """Buruşuk kâğıt: rastgele noktalar arasında düz yüzler, aralarında kesintisiz kıvrımlar."""
    r = np.random.default_rng(seed); c = lo+(hi-lo)*r.random((n, 3)); k = np.array([[a, b_, d] for a in (0, 1) for b_ in (0, 1) for d in (0, 1)])*(hi-lo)*1.4+lo-.2*(hi-lo)
    return LinearNDInterpolator(np.r_[c, k], np.r_[r.uniform(-1, 1, n), np.zeros(8)]*boy)(p)
bh, kw_, kd, ku = J('head'), .104, .100, .295; y0 = b[1]+.030; nx, ny, nt = 224, 118, 26
def halka(t):                                     # yuvarlatılmış dikdörtgenin çevresi, köşeler dar
    a = 2*np.pi*t; s, c = np.sin(a), np.cos(a); e = 2/7.0; return np.sign(s)*np.abs(s)**e*kw_, np.sign(c)*np.abs(c)**e*kd
u = np.linspace(-.5, .5, 4001); X, Z = halka(u); m = np.r_[0, np.cumsum(np.hypot(np.diff(X), np.diff(Z)))]; cev = m[-1]; u = np.interp(np.linspace(0, cev, nx+1), m, u)
X, Z = halka(u); pts, uv = [], []
mz = bh[2]+.022
for j in range(ny+1):
    t = j/ny; dr = 1-.10*np.exp(-t*9)-.012*np.sin(t*7); pts.append(np.c_[X*dr, np.full(nx+1, y0+ku*t), Z*dr+mz-.006*(1-t)]); uv.append(np.c_[np.linspace(0, 1, nx+1), np.full(nx+1, .92*(1-t)+.08)])
for j in range(1, nt+1):
    t = 1-j/nt; pts.append(np.c_[X*t, np.full(nx+1, y0+ku-.004*np.sin(np.pi*min(1, 2*(1-t)))), Z*t+mz]); uv.append(np.c_[np.linspace(0, 1, nx+1), np.full(nx+1, .08*t)])
p = np.concatenate(pts); q = np.concatenate(uv); N = nx+1; R = ny+nt+1
f = np.array([[j*N+i, j*N+i+1, (j+1)*N+i+1, (j+1)*N+i] for j in range(R-1) for i in range(nx)]); f = np.concatenate([f[:, [0, 1, 2]], f[:, [0, 2, 3]]])
n = normal(p, f)
if (n*(p-[0, y0+.15, mz])).sum(1).mean() < 0: f = f[:, ::-1]; n = -n
lo, hi = p.min(0)-.02, p.max(0)+.02; h = burus(p, 150, .0085, 1, lo, hi)+burus(p, 1500, .0030, 2, lo, hi); h = np.clip(h, -.008, .006)
yz = np.exp(-(np.abs(p[:, 0])/.085)**4)*(p[:, 2] > mz+.05); h *= 1-.45*yz      # yüzün çizildiği yer daha düzgün
p = p+n*h[:, None]
for j in range(R): p[j*N+nx] = p[j*N]
n = normal(p, f)
for j in range(R): a = n[j*N]+n[j*N+nx]; n[j*N] = n[j*N+nx] = a/np.linalg.norm(a)
w = np.zeros((len(p), len(AD))); t = yumusak(y0+.05, y0-.01, p[:, 1])*.35; w[:, NO['head']] = 1-t; w[:, NO['neck']] = t
PARCA.append(('Kese', p, n, f, w, q, None, None)); print('Kese çevre', round(cev, 3), 'en', kw_*2)
json.dump({'cevre': cev, 'yuk': ku, 'en': kw_*2}, open(K+'/modeller/ece/kese.json', 'w'))

# --- hareketler
B = open(K+'/varliklar/quaternius/AnimationLibrary_Godot_Standard.glb', 'rb').read(); jn, = struct.unpack('<I', B[12:16]); G = json.loads(B[20:20+jn]); bn = 28+jn
def oku(i):
    a = G['accessors'][i]; bv = G['bufferViews'][a['bufferView']]; c = {'SCALAR': 1, 'VEC3': 3, 'VEC4': 4}[a['type']]
    return np.frombuffer(B, 'f4', a['count']*c, bn+bv.get('byteOffset', 0)+a.get('byteOffset', 0)).reshape(-1, c).astype(float)
ND = G['nodes']; ust_ = {c: i for i, x in enumerate(ND) for c in x.get('children', [])}; SN = {x.get('name'): i for i, x in enumerate(ND)}
def sira():
    s = [i for i in range(len(ND)) if i not in ust_]; r = []
    while s: i = s.pop(); r.append(i); s += ND[i].get('children', [])
    return r
SI = sira()
def dunya(tr, ro):
    gR, gT = {}, {}
    for i in SI:
        q = Rt.from_quat(ro.get(i, ND[i].get('rotation', [0, 0, 0, 1]))); t = np.array(tr.get(i, ND[i].get('translation', [0, 0, 0])))
        if i in ust_: e = ust_[i]; gT[i] = gT[e]+gR[e].apply(t); gR[i] = gR[e]*q
        else: gT[i], gR[i] = t, q
    return gR, gT
R0, T0 = dunya({}, {}); ko = [SN[k[3]] for k in KEMIK]
COC = {}                                          # yön veren çocuk kemik
for a, c in [('hips', 'spine1'), ('spine1', 'spine2'), ('spine2', 'spine3'), ('spine3', 'neck'), ('neck', 'head')]+[(a+'.'+s, c+'.'+s) for s in 'LR' for a, c in
     [('shoulder', 'upper_arm'), ('upper_arm', 'forearm'), ('forearm', 'hand'), ('hand', 'f_middle.01'), ('thigh', 'shin'), ('shin', 'foot')]+[(f'{p}.0{j}', f'{p}.0{j+1}') for p in ('thumb', 'f_index', 'f_middle', 'f_ring', 'f_pinky') for j in (1, 2)]]: COC[a] = c
def cerceve(a, b):
    x = a/np.linalg.norm(a); z = np.cross(x, b); z /= np.linalg.norm(z); return np.stack([x, np.cross(z, x), z], 1)
A = [Rt.identity()]*len(KEMIK)
for a, c in COC.items():
    s = T0[SN[KEMIK[NO[c]][3]]]-T0[SN[KEMIK[NO[a]][3]]]; h = P[NO[c]]-P[NO[a]]
    if a[:4] in ('hips', 'spin', 'neck'): continue
    if a.startswith('hand'):
        x = a[-1]; f1, f2 = NO['f_index.01.'+x], NO['f_pinky.01.'+x]; A[NO[a]] = Rt.from_matrix(cerceve(s, T0[ko[f1]]-T0[ko[f2]])@cerceve(h, P[f1]-P[f2]).T)
    else: A[NO[a]] = Rt.align_vectors([s], [h])[0]
for a in AD[:-2]:
    if a[:-1].endswith('.03.'): A[NO[a]] = A[NO[a.replace('.03.', '.02.')]]
print('kaynak ileri', (T0[SN['DEF-toe.L']]-T0[SN['DEF-foot.L']]).round(3), 'hedef ileri', (P[NO['toe.L']]-P[NO['foot.L']]).round(3), 'sol x', T0[SN['DEF-hand.L']][0].round(2), P[NO['hand.L']][0].round(2))
oran = P[NO['thigh.L'], 1]/T0[SN['DEF-thigh.L']][1]; HZ = 30
tb = [(NO['foot.'+s], av[(np.sign(av[:, 0]) == i)]) for s, i in (('L', 1), ('R', -1))]
tb = [(k, q[(q[:, 1] < taban+.012)][::9]) for k, q in tb]
def hareket(ad, ek_, atla=1.0):
    a = next(x for x in G['animations'] if x['name'] == ad); kn = {}; son = 0
    for c in a['channels']:
        s = a['samplers'][c['sampler']]; t = oku(s['input'])[:, 0]; kn[(c['target']['node'], c['target']['path'])] = (t, oku(s['output'])); son = max(son, t[-1])
    K_ = int(round(son*HZ)); cik = np.zeros((K_+1, len(AD), 4)); cik[..., 3] = 1; kal_ = np.zeros((K_+1, 3)); ayak = []
    for k in range(K_+1):
        z = min(k/HZ, son); tr, ro = {}, {}
        for (n_, y), (t, d) in kn.items():
            j = np.clip(np.searchsorted(t, z), 1, len(t)-1) if len(t) > 1 else 0
            if len(t) == 1: d_ = d[0]
            else:
                w_ = np.clip((z-t[j-1])/(t[j]-t[j-1]), 0, 1); p1, p2 = d[j-1], d[j]
                if y == 'rotation' and p1@p2 < 0: p2 = -p2
                d_ = p1*(1-w_)+p2*w_
            if y == 'rotation': ro[n_] = d_/np.linalg.norm(d_)
            elif y == 'translation': tr[n_] = d_
        gR, gT = dunya(tr, ro); H = [gR[ko[i]]*R0[ko[i]].inv()*A[i] for i in range(len(KEMIK))]
        H = ek_(H, k/K_); H += [H[NO['spine3']]]*2
        yp = np.zeros((len(AD), 3)); h0 = P[0]+(gT[ko[0]]-T0[ko[0]])*oran
        for i in range(len(AD)): yp[i] = h0 if EB[i] < 0 else yp[EB[i]]+H[EB[i]].apply(P[i]-P[EB[i]])
        en = min((yp[i]+H[i].apply(q-P[i]))[:, 1].min() for i, q in tb); h0 = h0-[0, en, 0]; yp[:, 1] -= en
        for i in range(len(AD)): cik[k, i] = (H[i] if EB[i] < 0 else H[EB[i]].inv()*H[i]).as_quat()
        kal_[k] = h0; ayak.append([yp[NO['foot.'+s]] for s in 'LR'])
    for k in range(1, K_+1): m_ = (cik[k]*cik[k-1]).sum(-1) < 0; cik[k][m_] *= -1
    ayak = np.array(ayak); vz = np.gradient(ayak[..., 2], 1/HZ, axis=0); al = np.argmin(ayak[..., 1], 1); hiz = -np.median(vz[np.arange(K_+1), al])
    print(ad, K_+1, 'kare, basan ayağın hızı', hiz.round(3)); return cik, kal_, hiz
def E_(x, d): return Rt.from_euler('xyz', d, degrees=True)*x
def ara(a, b, t): return a*Rt.from_rotvec((a.inv()*b).as_rotvec()*t)
def yon(a, c, d): return Rt.align_vectors([np.array(d)/np.linalg.norm(d)], [P[NO[c]]-P[NO[a]]])[0]
def sakin(H, kol_, bacak):
    """Yetişkinin geniş, tetikte duruşunu çocuğun derli toplu duruşuna çeker."""
    for s, i in (('L', 1), ('R', -1)):
        if bacak:
            for a, c, d in (('thigh', 'shin', (i*.05, -1, .035)), ('shin', 'foot', (i*.01, -1, -.045))): H[NO[a+'.'+s]] = ara(H[NO[a+'.'+s]], yon(a+'.'+s, c+'.'+s, d), bacak)
            for a in ('foot.', 'toe.'): H[NO[a+s]] = ara(H[NO[a+s]], E_(Rt.identity(), (0, i*10, 0)), bacak)
        u, f_ = yon('upper_arm.'+s, 'forearm.'+s, (i*.20, -1, -.04)), yon('forearm.'+s, 'hand.'+s, (i*.05, -1, .20)); el0 = H[NO['hand.'+s]]
        H[NO['upper_arm.'+s]] = ara(H[NO['upper_arm.'+s]], u, kol_); H[NO['forearm.'+s]] = ara(H[NO['forearm.'+s]], f_, kol_)
        h1 = Rt.from_matrix(cerceve(np.array([i*.02, -1, .10]), np.array([0, 0., 1]))@cerceve(P[NO['f_middle.01.'+s]]-P[NO['hand.'+s]], P[NO['f_index.01.'+s]]-P[NO['f_pinky.01.'+s]]).T)
        hy = ara(el0, h1, kol_); eks = hy.apply(P[NO['f_index.01.'+s]]-P[NO['f_pinky.01.'+s]]); eks /= np.linalg.norm(eks)
        for a in AD[:-2]:
            if a.endswith('.'+s) and a.startswith(('thumb', 'f_')):
                j = int(a[-3]); H[NO[a]] = ara(hy*(el0.inv()*H[NO[a]]), Rt.from_rotvec(eks*i*np.radians((6 if a[0] == 't' else 9)*j))*hy, .75)
        H[NO['hand.'+s]] = hy
    return H
def cocuk(kolac, bas, omuz=0., salin=1.0, sk=0., bc=0.):
    """Yetişkin duruşunu çocuğa uyarlar: kollar paltodan açılır, baş öne iner, omuzlar kalkar."""
    def f(H, t):
        for s, i in (('L', 1), ('R', -1)):
            for a in AD[:-2]:
                if a.endswith('.'+s) and a.startswith(('upper_arm', 'forearm', 'hand', 'thumb', 'f_')): H[NO[a]] = E_(H[NO[a]], (0, 0, i*kolac))
            for a in ('foot.', 'toe.'): H[NO[a+s]] = E_(H[NO[a+s]], (0, -i*6, 0))      # ayak uçları içe
            H[NO['shoulder.'+s]] = E_(H[NO['shoulder.'+s]], (0, 0, i*omuz))
        H = sakin(H, sk, bc)
        H[NO['head']] = E_(H[NO['head']], (bas, 0, 0)); H[NO['neck']] = E_(H[NO['neck']], (bas*.5, 0, 0)); return H
    return f
HR = {'yuru': hareket('Walk_Loop', cocuk(9, 4, sk=.40)), 'dur': hareket('Idle_Loop', cocuk(8, 5, 3, sk=.85, bc=.85)), 'konus': hareket('Idle_Talking_Loop', cocuk(8, 3, 3, sk=.35, bc=.85))}

# --- GLB
bin_ = bytearray(); gl = {'asset': {'version': '2.0', 'generator': 'gercek_ece.py'}, 'accessors': [], 'bufferViews': [], 'meshes': [], 'nodes': [], 'skins': [], 'animations': [], 'materials': []}
def ekle(a, t, ty, hd=None, mm=False):
    a = np.ascontiguousarray(a, t)
    while len(bin_) % 4: bin_.append(0)
    bv = {'buffer': 0, 'byteOffset': len(bin_), 'byteLength': a.nbytes}
    if hd: bv['target'] = hd
    gl['bufferViews'].append(bv); bin_.extend(a.tobytes()); ac = {'bufferView': len(gl['bufferViews'])-1, 'componentType': {'f4': 5126, 'u4': 5125, 'u2': 5123, 'u1': 5121}[t], 'count': len(a), 'type': ty}
    if mm: ac['min'] = np.atleast_1d(a.min(0)).astype(float).tolist(); ac['max'] = np.atleast_1d(a.max(0)).astype(float).tolist()
    gl['accessors'].append(ac); return len(gl['accessors'])-1
for i, a in enumerate(AD): gl['nodes'].append({'name': a.replace('.', '_'), 'translation': (P[i]-(P[EB[i]] if EB[i] >= 0 else 0)).tolist(), **({'children': c} if (c := [j for j in range(len(AD)) if EB[j] == i]) else {})})
ib = np.tile(np.eye(4), (len(AD), 1, 1)); ib[:, :3, 3] = -P
gl['skins'].append({'joints': list(range(len(AD))), 'skeleton': 0, 'inverseBindMatrices': ekle(ib.transpose(0, 2, 1).reshape(-1, 16), 'f4', 'MAT4')}); mn = []
for ad, v, n, f, w, uv, uv2, rk in PARCA:
    i = np.argsort(-w, 1)[:, :4]; ww = np.take_along_axis(w, i, 1); ww /= ww.sum(1, keepdims=True)
    at = {'POSITION': ekle(v, 'f4', 'VEC3', 34962, True), 'NORMAL': ekle(n, 'f4', 'VEC3', 34962), 'TEXCOORD_0': ekle(uv, 'f4', 'VEC2', 34962), 'JOINTS_0': ekle(i, 'u2', 'VEC4', 34962), 'WEIGHTS_0': ekle(ww, 'f4', 'VEC4', 34962)}
    if uv2 is not None: at['TEXCOORD_1'] = ekle(uv2, 'f4', 'VEC2', 34962); at['COLOR_0'] = ekle(rk, 'f4', 'VEC4', 34962)
    gl['materials'].append({'name': ad}); gl['meshes'].append({'name': ad, 'primitives': [{'attributes': at, 'indices': ekle(np.asarray(f).reshape(-1), 'u4', 'SCALAR', 34963), 'material': len(gl['materials'])-1}]})
    gl['nodes'].append({'name': ad, 'mesh': len(gl['meshes'])-1, 'skin': 0}); mn.append(len(gl['nodes'])-1)
gl['nodes'].append({'name': 'Ece', 'children': [0]+mn}); gl['scenes'] = [{'nodes': [len(gl['nodes'])-1]}]; gl['scene'] = 0
for ad, (c, h, _) in HR.items():
    t = ekle(np.arange(len(c))/HZ, 'f4', 'SCALAR', None, True); sm, ch = [], []
    for i in range(len(AD)-2):
        sm.append({'input': t, 'output': ekle(c[:, i], 'f4', 'VEC4'), 'interpolation': 'LINEAR'}); ch.append({'sampler': len(sm)-1, 'target': {'node': i, 'path': 'rotation'}})
    sm.append({'input': t, 'output': ekle(h, 'f4', 'VEC3'), 'interpolation': 'LINEAR'}); ch.append({'sampler': len(sm)-1, 'target': {'node': 0, 'path': 'translation'}})
    gl['animations'].append({'name': ad+'-loop', 'samplers': sm, 'channels': ch})
gl['buffers'] = [{'byteLength': len(bin_)}]; js = json.dumps(gl, separators=(',', ':')).encode(); js += b' '*(-len(js) % 4); bin_ += b'\0'*(-len(bin_) % 4)
open(K+'/modeller/ece/ece.glb', 'wb').write(struct.pack('<4sII', b'glTF', 2, 28+len(js)+len(bin_))+struct.pack('<I4s', len(js), b'JSON')+js+struct.pack('<I4s', len(bin_), b'BIN\0')+bin_)
print('ece.glb %.1f MB, yürüyüş hızı %.3f m/sn' % ((28+len(js)+len(bin_))/1e6, HR['yuru'][2]))
