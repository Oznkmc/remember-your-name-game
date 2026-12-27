"""İskelet, eller ve kıyafetler. Birim: metre, +Z ön, +X karakterin solu. Dinlenme duruşu: A."""
from heykel import *

OMUZ, DIRSEK, BILEK = (.185, 1.455, -.010), (.312, 1.205, -.018), (.422, .985, .012)
KALCA, DIZ, AYAK = (.092, .915, 0), (.102, .500, .012), (.108, .090, -.012)
def _s(p, s): return (p[0]*s, p[1], p[2])
KEMIKLER = [('kalca', -1, (0, .95, 0)), ('bel', 0, (0, 1.08, 0)), ('gogus', 1, (0, 1.24, 0)), ('boyun', 2, (0, 1.50, -.012)), ('bas', 3, (0, 1.575, -.004))]
for ad, s, in (('sol', 1), ('sag', -1)):
    i = len(KEMIKLER)
    KEMIKLER += [(f'kopru_{ad}', 2, (s*.05, 1.46, 0)), (f'ustkol_{ad}', i, _s(OMUZ, s)), (f'onkol_{ad}', i+1, _s(DIRSEK, s)), (f'el_{ad}', i+2, _s(BILEK, s)),
                 (f'ustbacak_{ad}', 0, _s(KALCA, s)), (f'altbacak_{ad}', i+4, _s(DIZ, s)), (f'ayak_{ad}', i+5, _s(AYAK, s))]
def _elcer():
    a = np.array(BILEK, float)-np.array(DIRSEK, float); a /= np.linalg.norm(a)
    on = np.array([0, 0, 1.]); on -= a*(on@a); on /= np.linalg.norm(on)
    ic = np.cross(a, on); ic *= -np.sign(ic[0])          # avuç gövdeye bakar
    return a, on, ic
def _elp(u, v, w): a, on, ic = _elcer(); return np.array(BILEK, float)+a*u+on*v+ic*w
for ad, s in (('sol', 1), ('sag', -1)):                  # parmaklar sona eklenir, eski parçaların sıraları bozulmaz
    e = next(i for i, k in enumerate(KEMIKLER) if k[0] == f'el_{ad}'); i = len(KEMIKLER)
    KEMIKLER += [(f'parmak1_{ad}', e, _s(tuple(_elp(.086, 0, .004)), s)), (f'parmak2_{ad}', i, _s(tuple(_elp(.121, 0, .018)), s)), (f'bas_{ad}', e, _s(tuple(_elp(.022, .024, .010)), s))]
K = {k[0]: i for i, k in enumerate(KEMIKLER)}

def _kn(a, b): d = np.array(b, F)-np.array(a, F); return d/np.linalg.norm(d)
def nokta_dogru(P, a, b):
    a, b = np.array(a, F), np.array(b, F); d = b-a
    t = np.clip((P-a)@d/(d@d), 0, 1); return np.linalg.norm(P-a-t[:, None]*d, axis=1)

def agirlik(P, kol=True, bacak='pantolon'):
    """Köşe ağırlıkları: gövde yükseklikle, kol gövdeye göre uzaklıkla, bacak yanla paylaşılır."""
    n = len(P); W = np.zeros((n, len(KEMIKLER)), F); x, y, z = P.T
    gk = yumusak(1.00, 1.14, y); gg = yumusak(1.14, 1.32, y); gb = yumusak(1.50, 1.60, y)
    gv = np.zeros((n, len(KEMIKLER)), F)
    gv[:, K['kalca']] = 1-gk; gv[:, K['bel']] = gk*(1-gg); gv[:, K['gogus']] = gg*(1-gb); gv[:, K['boyun']] = gb
    kolw = np.zeros(n, F); W[:] = gv
    if kol:
        for ad, s in (('sol', 1), ('sag', -1)):
            Q = P*np.array([s, 1, 1], F)
            dk = np.minimum(nokta_dogru(Q, OMUZ, DIRSEK), nokta_dogru(Q, DIRSEK, BILEK))
            gov = np.maximum(np.sqrt((Q[:, 0]/.165)**2+(z/.115)**2)-1, 0)*.13
            w = yumusak(-.035, .035, gov+.055-dk)*yumusak(.115, .215, Q[:, 0]+.25*(1.455-Q[:, 1])*(Q[:, 1] < 1.455))
            w = np.maximum(w, yumusak(.24, .28, Q[:, 0])*(y < 1.40)*(y > .9)*(dk < .13))
            u1 = _kn(OMUZ, DIRSEK); td = (Q-np.array(DIRSEK, F))@_kn(OMUZ, BILEK); te = (Q-np.array(BILEK, F))@_kn(DIRSEK, BILEK)
            d1 = yumusak(-.045, .045, td); d2 = yumusak(-.012, .02, te)
            W *= (1-w)[:, None]
            W[:, K['ustkol_'+ad]] += w*(1-d1); W[:, K['onkol_'+ad]] += w*d1*(1-d2); W[:, K['el_'+ad]] += w*d1*d2
    if bacak:
        yan = yumusak(-.035, .035, x)
        b = yumusak(.97, .80, y) if bacak == 'pantolon' else .72*yumusak(.96, .66, y)
        diz = yumusak(.56, .44, y) if bacak == 'pantolon' else 0*y; ay = yumusak(.115, .075, y) if bacak == 'pantolon' else 0*y
        W *= (1-b)[:, None]
        for ad, s in (('sol', yan), ('sag', 1-yan)):
            W[:, K['ustbacak_'+ad]] += b*s*(1-diz); W[:, K['altbacak_'+ad]] += b*s*diz*(1-ay); W[:, K['ayak_'+ad]] += b*s*diz*ay
    return dort(W)
def dort(W):
    J = np.argsort(-W, axis=1)[:, :4]; w = np.take_along_axis(W, J, 1); return J, w/w.sum(1, keepdims=True)
def bitir(D, g, kemik=None, **kw):
    m = yuzey(np.broadcast_to(D, g.n), g); return donat(m, kemik, **kw)
def donat(m, kemik=None, **kw):
    n = len(m['P'])
    if kemik: J = np.zeros((n, 4), int); J[:, 0] = K[kemik]; W = np.zeros((n, 4), F); W[:, 0] = 1
    else: J, W = agirlik(m['P'], **kw)
    m['J'], m['W'] = J, W
    m['renk'] = np.stack([m['ao'], np.zeros(n), np.zeros(n), np.zeros(n)], 1)
    P = m['P']; m['uv'] = np.stack([np.arctan2(P[:, 0], P[:, 2])*.17, P[:, 1]], 1).astype(F)
    return m

def eller():
    a = _kn(DIRSEK, BILEK); on = np.array([0, 0, 1], F); on -= a*(on@a); on /= np.linalg.norm(on)
    ic = np.cross(a, on); ic *= -np.sign(ic[0])          # avuç gövdeye bakar
    B = np.array(BILEK, F)
    p = lambda u, v, w: B+a*u+on*v+ic*w                  # uzunluk, öne, avuca
    g = Izgara((.37, .755, -.08), (.56, 1.04, .13), .0028)
    d = kapsul(g, p(-.05, 0, 0), p(.015, 0, 0), .0265, .025)
    for v0, v1, r in ((-.024, -.028, .0135), (-.008, -.009, .0145), (.009, .010, .0145), (.022, .026, .0135)):
        d = smin(d, kapsul(g, p(.018, v0*.7, 0), p(.088, v1, .004), .017, r), .012)
    for v, L, c in ((-.031, .064, .034), (-.0105, .078, .030), (.0105, .083, .026), (.030, .074, .020)):
        q = [p(.088, v, .003), p(.088+L*.45, v*1.03, .006+c*.30), p(.088+L*.76, v*1.02, .010+c*.8), p(.088+L*.93, v, .016+c*1.25)]
        f = np.minimum(np.minimum(kapsul(g, q[0], q[1], .0105, .0098), kapsul(g, q[1], q[2], .0098, .009)), kapsul(g, q[2], q[3], .009, .0078))
        d = smin(d, f, .006)
    q = [p(.018, .020, .008), p(.052, .047, .022), p(.082, .052, .030), p(.106, .050, .034)]
    d = smin(d, smin(kapsul(g, q[0], q[1], .0165, .0125), np.minimum(kapsul(g, q[1], q[2], .0122, .0105), kapsul(g, q[2], q[3], .0105, .0085)), .006), .012)
    m = yuzey(np.broadcast_to(d, g.n), g)
    r = donat(m, 'el_sol'); Q = m['P']-B; u, v = Q@a, Q@on
    bp = yumusak(.030, .040, v-.10*np.maximum(u-.05, 0))*yumusak(.022, .046, u)   # başparmak
    p1 = yumusak(.078, .096, u)*(1-bp); p2 = yumusak(.112, .130, u)*(1-bp)
    W = np.zeros((len(u), len(KEMIKLER)), F)
    W[:, K['bas_sol']] = bp; W[:, K['parmak2_sol']] = p2; W[:, K['parmak1_sol']] = p1-p2; W[:, K['el_sol']] = 1-p1-bp
    r['J'], r['W'] = dort(W); r2 = aynala(r)
    es = np.arange(len(KEMIKLER))
    for t in ('el', 'parmak1', 'parmak2', 'bas'): es[K[t+'_sol']] = K[t+'_sag']
    r2['J'] = es[r2['J']]
    return birlestir([r, r2])

# --- gövde profili
YY = [.78, .90, 1.0, 1.08, 1.20, 1.32, 1.41, 1.47, 1.515, 1.555, 1.60]
RX = [.160, .168, .160, .151, .162, .176, .172, .134, .096, .073, .070]
RZ = [.112, .118, .108, .104, .114, .122, .112, .094, .078, .070, .068]
CZ = [0, -.004, .002, .008, .010, .006, -.004, -.012, -.016, -.014, -.008]
def profil(g, rx=RX, rz=RZ, yy=YY, ek=0., us=2.35, cz=CZ, cyy=YY):
    a, b, c = egri(yy, rx)(g.Y)+ek, egri(yy, rz)(g.Y)+ek, egri(cyy, cz)(g.Y)
    z = g.Z-c; k = ((np.abs(g.X)/a)**us+(np.abs(z)/b)**us)**(1/us)
    R = np.sqrt(g.X**2+z**2)
    return (k-1)*(R+1e-4)/(k+1e-4*(1/b))
def omuzlar(g, d, r=.062, ek=0., gen=1.):
    y = type('G', (), {})(); y.X, y.Y, y.Z = np.abs(g.X), g.Y, g.Z
    return smin(d, kapsul(y, (.055, 1.485, -.012), (OMUZ[0]*gen-.016, 1.428, -.010), .042+ek, r-.006+ek), .055)
def kol(g, r0, r1, r2, bitis=1., kiris=.006, ek=0., tohum=0):
    """İki kol kılıfı; dirsek ve bilekte kumaş kırışığı."""
    r = None
    for s in (1, -1):
        o, e, b = [np.array(_s(q, s), F) for q in (OMUZ, DIRSEK, BILEK)]; b = e+(b-e)*bitis
        o = o+np.array([-.012*s, -.030, 0], F)       # omuz eğimi
        d = smin(kapsul(g, o, e, r0-.005+ek, r1+ek), kapsul(g, e, b, r1+ek, r2+ek), .02)
        ax = _kn(o, b); t = (g.X-e[0])*ax[0]+(g.Y-e[1])*ax[1]+(g.Z-e[2])*ax[2]
        yan = (g.Z-e[2])
        f = np.sin(t*150+yan*55*s+tohum)*np.exp(-(t/.055)**2)+.8*np.sin(t*190-yan*40+1.3*s)*np.exp(-((t-.19*bitis)/.05)**2)+.5*np.sin(t*95+yan*70+s)*np.exp(-((t+.17)/.07)**2)
        d = d-kiris*f
        uc = (g.X-b[0])*ax[0]+(g.Y-b[1])*ax[1]+(g.Z-b[2])*ax[2]
        d = smax(d, uc-.012, .008)
        d = smax(d, -np.maximum(kapsul(g, b-ax*.03, b+ax*.05, r2+ek-.011), -uc-.022), .004)     # yen boşluğu
        r = d if r is None else np.minimum(r, d)
    return r
def manset(g, r2, bitis=1., gen=.028, ek=.006):
    r = None
    for s in (1, -1):
        e, b = np.array(_s(DIRSEK, s), F), np.array(_s(BILEK, s), F); b = e+(b-e)*bitis; ax = _kn(np.array(_s(OMUZ, s), F), b)
        t = (g.X-b[0])*ax[0]+(g.Y-b[1])*ax[1]+(g.Z-b[2])*ax[2]
        d = kapsul(g, b-ax*.08, b+ax*.08, r2+ek); d = smax(d, -kapsul(g, b-ax*.1, b+ax*.1, r2-.006), .004)
        d = smax(d, np.abs(t+gen*.4)-gen, .006); r = d if r is None else np.minimum(r, d)
    return r
def pli(g, n, a, y0, y1, faz=0.):
    """Etekte aşağı doğru artan dikey kıvrım."""
    th = np.arctan2(g.X, g.Z); s = yumusak(y0, y1, g.Y)
    return a*s*(np.sin(th*n+faz+.9*np.sin(th*2+faz))+.35*np.sin(th*(2*n+1)+2*faz+g.Y*3))
def on_kes(g, d, pts, z0=0.):
    return smax(d, -np.maximum(cokgen(g.X, g.Y, pts), z0-g.Z), .006)
def yama(g, taban, pts, kal, z_on=True, r=.004, ince=.003):
    """Yüzeye oturan 2B kesimli parça (yaka, cep, kapak)."""
    s = cokgen(g.X, g.Y, pts); return smax(smax(taban-kal, s, r), -(taban+ince) if ince else -9, r) if not z_on else np.maximum(smax(smax(taban-kal, s, r), -(taban+ince), r), -g.Z)
def dugme(g, taban, yerler, r=.0095, kal=.006):
    d = None
    for x, y in yerler:
        q = np.maximum(np.maximum(np.sqrt((g.X-x)**2+(g.Y-y)**2)-r, taban-kal), -g.Z); d = q if d is None else np.minimum(d, q)
    return d
def yaka_dik(g, y0, y1, r0, r1, kal, on_ac=.03, egim=.0, on_dus=.0, us=2.2, cz=-.012, c1=0.):
    """Dik yaka: yukarı doğru açılan halka."""
    t = np.clip((g.Y-y0)/(y1-y0), -.2, 1.2); R = r0+(r1-r0)*t; z = g.Z-cz-c1*t
    k = (np.abs(g.X/1.0)**us+np.abs(z/.95)**us)**(1/us); d = np.abs(k-R)-kal
    th = np.arctan2(np.abs(g.X), z); ust = y1-on_dus*yumusak(1.7, .4, th)
    d = smax(smax(d, g.Y-ust, .006), y0-g.Y, .004)
    return smax(d, -np.maximum(np.abs(g.X)-(on_ac+egim*np.maximum(g.Y-y0, 0)), -z), .006)

def gomlek(g, ek=.0, dis=None):
    d = omuzlar(g, profil(g, ek=ek, us=2.1), .046, ek)
    if dis is not None: d = smax(d, dis(g)+.021, .004)
    return smax(smax(d, .88-g.Y, .01), g.Y-1.508, .008)
def oyuk(g, gov, ek, kal=.015): return smax(profil(g, ek=ek), gov+kal, .004)   # iç boşluk dış yüzeyi delmesin
def ust_kes(g, d, y=1.530): return smax(d, g.Y-y, .008)
def pantolon(g, r=(.094, .068, .064), kir=.005, paca=.062, tohum=0., bol=0., ust=1.03):
    d = None
    for s in (1, -1):
        a, b, c = _s(KALCA, s), _s(DIZ, s), (AYAK[0]*s, paca, AYAK[2])
        q = smin(kapsul(g, a, b, r[0], r[1]+bol), kapsul(g, b, c, r[1]+bol, r[2]+bol), .03)
        yz = g.Z*70*s
        q = q-kir*(np.sin(g.Y*120+yz+tohum)*np.exp(-((g.Y-.13)/.075)**2)*1.3+.8*np.sin(g.Y*105-yz+s)*np.exp(-((g.Y-.50)/.07)**2)+.9*np.sin(g.Y*80+g.X*60*s)*np.exp(-((g.Y-.86)/.05)**2))
        d = q if d is None else smin(d, q, .012)
    lg = smax(smax(profil(g, ek=.004), g.Y-ust, .01), .865+.10*np.abs(g.X)-g.Y, .05)
    d = smin(d, lg, .022)
    d = smax(d, paca-.012-g.Y, .008)
    return smax(d, g.Y-ust, .01)
def ayakkabi(g, bot=False):
    """(üst, taban)"""
    u = t = None
    for s in (1, -1):
        cx = .110*s; R = donme('y', 9*s); y = type('G', (), {})()
        x, z = g.X-cx, g.Z+.012; y.X = R[0][0]*x+R[2][0]*z; y.Z = R[0][2]*x+R[2][2]*z; y.Y = g.Y
        w = .044+.010*np.exp(-((y.Z-.115)/.06)**2)-.004*np.exp(-((y.Z-.02)/.04)**2)
        iz2 = np.sqrt(np.maximum(np.abs(y.Z-.055)-.075, 0)**2+y.X**2)-w
        tb = smax(iz2-(.006 if bot else .002), np.abs(y.Y-(.016 if bot else .012))-(.016 if bot else .012), .004)
        tb = smax(tb, -np.maximum(np.abs(y.Z-.012)-.022, y.Y-.009), .003)
        yuk = .052+.055*yumusak(.10, .0, y.Z)+(.012 if bot else 0)
        q = smax(iz2, y.Y-yuk, .045); q = smax(q, .012-y.Y, .004)
        if bot:
            q = smin(q, smax(smax(kapsul(y, (0, .06, -.012), (0, .24, -.008), .054, .062), y.Y-.235, .01), .03-y.Y, .01), .03)
            for i in range(5): q = smin(q, kapsul(y, (-.022, .105+.027*i, .052-.012*min(i, 1)), (.022, .105+.027*i, .052-.012*min(i, 1)), .0045), .003)
        else:
            q = smin(q, smax(kapsul(y, (0, .06, -.02), (0, .12, -.015), .044), y.Y-.115, .01), .02)
            for i in range(3): q = smin(q, kapsul(y, (-.015, .083+.011*i, .080-.018*i), (.015, .083+.011*i, .080-.018*i), .0032), .002)
        u = q if u is None else np.minimum(u, q); t = tb if t is None else np.minimum(t, tb)
    return u, t
def ayak_parca(c, ad, bot=False):
    g = Izgara((-.21, -.01, -.13), (.21, .27 if bot else .15, .24), .0038); u, t = ayakkabi(g, bot)
    c[f'kiyafet_{ad}__ayakkabi'] = ('ayakkabi', bitir(u, g, kol=False)); c[f'kiyafet_{ad}__taban'] = ('taban', bitir(t, g, kol=False))
def pant_parca(c, ad, **k):
    g = Izgara((-.23, .03, -.17), (.23, 1.05, .17), .0062); c[f'kiyafet_{ad}__pantolon'] = ('pantolon', bitir(pantolon(g, **k), g, kol=False))
def ust_izgara(alt, h=.0062, z=.27): return Izgara((-.50, alt, -z), (.50, 1.68, z), h)
def ic_izgara(h=.005): return Izgara((-.22, .86, -.17), (.22, 1.64, .20), h)
def gomlek_yaka(g):
    y = type('G', (), {})(); y.X, y.Y, y.Z = np.abs(g.X), g.Y, g.Z
    d = yaka_dik(g, 1.495, 1.562, .078, .072, .0045, .004, .10, .012)
    t = np.clip((1.560-g.Y)/.06, -.1, 1.2); Rr = .076+.030*t; k = (np.abs(g.X)**2.2+np.abs((g.Z+.012)/.95)**2.2)**(1/2.2)
    kv = smax(np.abs(k-Rr)-.0045, g.Y-1.565, .005)
    kv = np.maximum(kv, cokgen(y.X, y.Y, [(.004, 1.557), (.012, 1.535), (.050, 1.470), (.085, 1.505), (.13, 1.512), (.13, 1.60), (0, 1.60)]))
    return np.minimum(d, kv)

T_YY = [.40, .60, .80, .95, 1.055, 1.10, 1.20, 1.32, 1.41, 1.47, 1.515, 1.56, 1.60]
T_RX = [.262, .245, .222, .200, .177, .180, .194, .206, .200, .156, .116, .096, .09]; T_RZ = [.212, .190, .168, .150, .133, .134, .144, .150, .140, .116, .098, .09, .088]
def dis_trenckot(g): return omuzlar(g, profil(g, T_RX, T_RZ, T_YY, us=2.25), .070, .008, 1.05)
P_YY = [.20, .45, .70, .95, 1.08, 1.20, 1.32, 1.41, 1.47, 1.515, 1.56, 1.60]
P_RX = [.262, .240, .218, .194, .184, .186, .192, .186, .148, .112, .098, .094]; P_RZ = [.222, .196, .170, .146, .134, .138, .148, .140, .115, .098, .092, .09]
def dis_palto(g): return omuzlar(g, profil(g, P_RX, P_RZ, P_YY, us=2.25), .062, .008)
H_YY = [.70, .80, .84, .95, 1.08, 1.20, 1.32, 1.41, 1.47, 1.515, 1.56, 1.60]
H_RX = [.194, .198, .222, .222, .210, .204, .206, .194, .152, .112, .092, .09]; H_RZ = [.156, .160, .182, .184, .172, .162, .160, .148, .120, .098, .088, .086]
def dis_hirka(g): return omuzlar(g, profil(g, H_RX, H_RZ, H_YY, us=2.2), .068, .006, 1.02)
C_YY = [.84, .90, .955, .99, 1.08, 1.20, 1.32, 1.41, 1.47, 1.515, 1.56, 1.60]
C_RX = [.180, .180, .180, .184, .180, .187, .200, .194, .152, .112, .096, .096]; C_RZ = [.132, .133, .133, .136, .132, .136, .144, .134, .112, .096, .090, .088]
def dis_ceket(g): return omuzlar(g, profil(g, C_RX, C_RZ, C_YY, us=2.3), .064, .005, 1.03)

def trenckot():
    """Kül Dedektifi: kemerli, geniş yakalı uzun trençkot, gömlek, gevşek kravat."""
    c = {}; ad = 'trenckot'
    g = ic_izgara(); s = smax(gomlek(g, .002, dis_trenckot), .99-g.Y, .01); s = np.minimum(s, gomlek_yaka(g))
    s = smin(s, dugme(g, s, [(0, 1.44), (0, 1.36)], .006, .003), .002)
    c[f'kiyafet_{ad}__ic'] = ('ic', bitir(s, g, kol=False, bacak=None))
    t = gomlek(g, .002, dis_trenckot); kr = smax(np.maximum(cokgen(g.X, g.Y, [(-.016, 1.468), (.012, 1.475), (.020, 1.30), (.036, 1.12), (.006, 1.05), (-.026, 1.12), (-.012, 1.30)]), -g.Z), np.abs(t-.006)-.005, .004)
    kr = smin(kr, kutu(g, (0, 1.480, .082), (.019, .020, .014), .009, donme('x', -14)), .004)
    c[f'kiyafet_{ad}__aksan'] = ('aksan', bitir(kr, g, 'gogus'))
    pant_parca(c, ad); ayak_parca(c, ad)
    g = ust_izgara(.44)
    yy, rx, rz = T_YY, T_RX, T_RZ
    gov = profil(g, rx, rz, yy, us=2.25)+pli(g, 7, .012, 1.02, .5, .6)
    gov = gov-.0035*np.sin(np.arctan2(g.X, g.Z)*17)*np.exp(-((g.Y-1.09)/.035)**2)-.003*np.sin(np.arctan2(g.X, g.Z)*15+1)*np.exp(-((g.Y-1.02)/.04)**2)
    gov = omuzlar(g, gov, .070, .008, 1.05); kl = kol(g, .076, .068, .062, .985, .0065)
    d = smin(gov, kl, .028); disi = d
    d = smax(d, .455+.012*np.sin(np.arctan2(g.X, g.Z)*3)-g.Y, .008)
    ic = profil(g, rx, rz, yy, ek=-.012, us=2.25)+pli(g, 7, .012, 1.02, .5, .6)
    d = smax(d, -np.maximum(ic, g.Y-1.0), .004)                              # etek içi boş
    d = smax(d, -np.maximum(oyuk(g, gov, .010), 1.0-g.Y), .004)              # gövde içi boş
    d = on_kes(g, d, [(-.004, 1.17), (.062, 1.50), (.070, 1.70), (-.070, 1.70), (-.062, 1.50), (-.02, 1.30)])
    d = on_kes(g, d, [(-.030, 1.02), (-.022, 1.02), (.045, .40), (-.085, .40)])   # etek açılır
    d = smax(d, -np.maximum(np.abs(g.X+.026)-.0025, np.maximum(-g.Z, np.abs(disi)-.004)), .002)
    d = smax(d, -(kapsul(g, (0, 1.50, -.012), (0, 1.75, -.0), .083, .10)), .006)
    rg = yama(g, gov, [(-.20, 1.475), (-.055, 1.51), (-.070, 1.32), (-.10, 1.268), (-.21, 1.30)], .010)  # sağ omuz kapağı
    sirt = np.maximum(smax(smax(gov-.010, 1.27+.02*np.cos(g.X*14)-g.Y, .004), np.abs(g.X)-.17, .004), np.maximum(g.Z+.03, -(gov+.004)))
    d = np.minimum(d, np.minimum(rg, sirt))
    for sx in (1, -1):
        cep = [(sx*.115, .975), (sx*.185, .935), (sx*.175, .895), (sx*.105, .935)]; d = np.minimum(d, yama(g, gov, cep, .010))
    d = ust_kes(g, d)
    c[f'kiyafet_{ad}__dis'] = ('dis', bitir(d, g, bacak='etek'))
    # yaka, kemer, apolet, yen kayışı
    ya = None
    for sx in (1, -1):
        L = [(sx*.066, 1.525), (sx*.120, 1.485), (sx*.150, 1.445), (sx*.118, 1.425), (sx*.152, 1.400), (sx*.090, 1.27), (sx*-.004 if sx > 0 else -.022, 1.150), (sx*.012, 1.20), (sx*.050, 1.42)]
        q = yama(g, gov, L, .017, ince=-.002); ya = q if ya is None else np.minimum(ya, q)
    dik = yaka_dik(g, 1.485, 1.590, .098, .118, .0055, .040, .30, .045, cz=-.016, c1=-.012)
    ya = smin(ya, dik, .010)
    c[f'kiyafet_{ad}__dis2'] = ('dis2', bitir(ya, g, bacak=None, kol=False))
    km = smax(smax(gov-.012, np.abs(g.Y-1.055-.010*g.X)-.023, .005), -(gov-.002), .003)
    sark = yama(g, gov, [(.035, 1.05), (.075, 1.05), (.098, .845), (.075, .825), (.055, .845)], .017, ince=-.006)
    km = np.minimum(km, sark)
    for sx in (1, -1):
        a, b = np.array(_s(DIRSEK, sx), F), np.array(_s(BILEK, sx), F); u = _kn(a, b); m0 = a+(b-a)*.78
        tt = (g.X-m0[0])*u[0]+(g.Y-m0[1])*u[1]+(g.Z-m0[2])*u[2]
        km = np.minimum(km, smax(smax(kl-.006, np.abs(tt)-.013, .004), -(kl+.004), .003)) if True else km
        ap = np.maximum(smax(smax(gov-.011, np.abs(g.Z+.012)-.019, .004), np.abs(np.abs(g.X)-.128)-.046, .004), np.maximum(-(gov+.003), np.maximum(1.42-g.Y, g.Y-1.52))); km = np.minimum(km, ap)
    c[f'kiyafet_{ad}__kemer'] = ('kemer', bitir(km, g, bacak=None))
    toka = smax(smax(gov-.020, np.maximum(np.abs(g.X-.028)-.026, np.abs(g.Y-1.055)-.030), .004), -np.maximum(np.abs(g.X-.028)-.017, np.abs(g.Y-1.055)-.021), .002)
    toka = np.maximum(toka, np.maximum(-g.Z, -(gov-.004)))
    db = dugme(g, gov, [(.070, 1.235), (.082, 1.145), (-.082, 1.235), (-.085, 1.145), (.075, .965), (-.095, .965)], .0105, .015)
    c[f'kiyafet_{ad}__metal'] = ('metal', bitir(np.minimum(toka, db), g, bacak=None, kol=False))
    return c

def palto():
    """Arşiv Hayaleti: yerlere yakın, önü açık, dik yakalı ince palto, boğazlı kazak, atkı."""
    c = {}; ad = 'palto'; g = ic_izgara()
    s = gomlek(g, .004, dis_palto); bg = yaka_dik(g, 1.48, 1.585, .080, .072, .007, -.01, 0, 0)
    rib = .0014*np.sin(np.arctan2(g.X, g.Z)*46); s = smin(s, bg, .012)+rib
    c[f'kiyafet_{ad}__ic'] = ('ic', bitir(s, g, kol=False, bacak=None))
    pant_parca(c, ad, r=(.088, .060, .054), kir=.004, ust=.915); ayak_parca(c, ad)
    g = ust_izgara(.24, .0066)
    yy, rx, rz = P_YY, P_RX, P_RZ
    pl = pli(g, 6, .017, 1.12, .35, 2.1)
    gov = omuzlar(g, profil(g, rx, rz, yy, us=2.25)+pl, .062, .008); kl = kol(g, .068, .060, .060, 1.06, .005)
    d = smin(gov, kl, .025); d = smax(d, .26+.03*np.sin(np.arctan2(g.X, g.Z)*2+.7)-g.Y, .008)
    d = smax(d, -np.maximum(profil(g, rx, rz, yy, ek=-.013, us=2.25)+pl, g.Y-1.02), .004)
    d = smax(d, -np.maximum(oyuk(g, gov, .012), 1.02-g.Y), .004)
    d = on_kes(g, d, [(-.062, 1.75), (-.070, 1.50), (-.062, 1.20), (-.075, .90), (-.135, .10), (.125, .10), (.070, .90), (.058, 1.20), (.070, 1.50), (.062, 1.75)])
    d = smax(d, -kapsul(g, (0, 1.50, -.012), (0, 1.75, 0), .085, .10), .006)
    for sx in (1, -1): d = np.minimum(d, yama(g, gov, [(sx*.105, .965), (sx*.180, .955), (sx*.182, .925), (sx*.107, .932)], .009))
    d = ust_kes(g, d)
    c[f'kiyafet_{ad}__dis'] = ('dis', bitir(d, g, bacak='etek'))
    ya = None
    for sx in (1, -1):
        L = [(sx*.060, 1.545), (sx*.108, 1.495), (sx*.128, 1.42), (sx*.112, 1.24), (sx*.088, 1.02), (sx*.066, .97), (sx*.056, 1.20), (sx*.066, 1.45)]
        q = yama(g, gov, L, .014, ince=.004); ya = q if ya is None else np.minimum(ya, q)
    ya = smin(ya, yaka_dik(g, 1.480, 1.655, .102, .136, .006, .050, .30, .055, cz=-.020, c1=-.022), .012)
    c[f'kiyafet_{ad}__dis2'] = ('dis2', bitir(ya, g, bacak=None, kol=False))
    g = Izgara((-.17, .90, -.16), (.17, 1.60, .24), .0048)
    th = np.arctan2(g.X, g.Z+.012); at = None                                 # atkı: boyunda iki dolam, önde iki uç
    for y0, r, e, k in ((1.500, .090, .010, .020), (1.528, .086, -.009, .018)):
        R = np.sqrt(g.X**2+((g.Z+.010)/1.0)**2); yk = g.Y-(y0+e*np.sin(th)-.016*np.cos(th))
        q = np.sqrt(((R-r)/.75)**2+(yk/1.25)**2)-k+.0022*np.sin(np.arctan2(yk, R-r)*7+th*2); at = q if at is None else np.minimum(at, q)
    pg = gomlek(g, .008, dis_palto)
    for p in ([(.010, 1.50), (.062, 1.50), (.074, 1.02), (.018, 1.00)], [(-.058, 1.50), (-.010, 1.50), (-.016, 1.19), (-.070, 1.20)]):
        at = smin(at, np.maximum(smax(np.abs(pg-.010)-.0075+.0018*np.sin(g.X*330), cokgen(g.X, g.Y, p), .006), -g.Z), .008)
    c[f'kiyafet_{ad}__aksan'] = ('aksan', bitir(at, g, kol=False, bacak=None))
    return c

def hirka():
    """Yorgun Filozof: bol örgü hırka, gömlek, çapraz askılı kitap çantası."""
    c = {}; ad = 'hirka'; g = ic_izgara(); s = np.minimum(gomlek(g, .006, dis_hirka), gomlek_yaka(g))
    s = np.minimum(s, yama(g, gomlek(g, .006, dis_hirka), [(-.012, 1.50), (.012, 1.50), (.012, .88), (-.012, .88)], .003))
    s = smin(s, dugme(g, gomlek(g, .006, dis_hirka), [(0, 1.47-.085*i) for i in range(7)], .006, .006), .001)
    c[f'kiyafet_{ad}__ic'] = ('ic', bitir(s, g, kol=False, bacak=None))
    pant_parca(c, ad, r=(.100, .080, .078), kir=.008, bol=.004, ust=.915); ayak_parca(c, ad)
    g = ust_izgara(.74, .0056, .24)
    yy, rx, rz = H_YY, H_RX, H_RZ
    th = np.arctan2(g.X, g.Z); dal = pli(g, 5, .008, 1.2, .85, 1.)
    gov = omuzlar(g, profil(g, rx, rz, yy, us=2.2)+dal, .068, .006, 1.02); kl = kol(g, .076, .078, .070, .95, .010, tohum=2)
    d = smin(gov, kl, .035)-.0016*np.sin(th*62)*(g.Y > .835)
    bant = (g.Y < .835); d = d-.0015*np.sin(th*44)*bant
    d = smax(d, .765-g.Y, .01); d = smax(d, -np.maximum(profil(g, rx, rz, yy, ek=-.016, us=2.2)+dal, g.Y-1.02), .005); d = smax(d, -np.maximum(oyuk(g, gov, .014, .017), 1.02-g.Y), .005)
    d = on_kes(g, d, [(-.040, 1.72), (-.058, 1.50), (-.030, 1.20), (-.044, .70), (.040, .70), (.026, 1.20), (.058, 1.50), (.040, 1.72)])
    d = smax(d, -kapsul(g, (0, 1.50, -.012), (0, 1.75, 0), .082, .10), .006)
    for sx in (1, -1): d = np.minimum(d, yama(g, gov, [(sx*.070, .985), (sx*.165, .985), (sx*.165, .865), (sx*.070, .865)], .009))
    d = ust_kes(g, d)
    c[f'kiyafet_{ad}__dis'] = ('dis', bitir(d, g, bacak=None))
    ya = None
    for sx in (1, -1):                                                         # şal yaka ve ön pat
        L = [(sx*.050, 1.55), (sx*.105, 1.51), (sx*.112, 1.42), (sx*.076, 1.24), (sx*.056, 1.12), (sx*.070, .765), (sx*.034, .765), (sx*.022, 1.20), (sx*.052, 1.49)]
        q = yama(g, gov, L, .016, ince=.006)-.0012*np.sin(g.Y*420); ya = q if ya is None else np.minimum(ya, q)
    ya = smin(ya, yaka_dik(g, 1.485, 1.560, .096, .100, .009, .045, .30, .02, cz=-.018), .014)
    mn = manset(g, .066, .95, .034, .006); ya = np.minimum(ya, mn)
    c[f'kiyafet_{ad}__dis2'] = ('dis2', bitir(ya, g, bacak=None))
    # çanta: sol omuzdan sağ kalçaya
    ks = smax(np.abs(gov-.011)-.0085, np.abs((g.X-.115)*.80-(g.Y-1.47)*.53+.0)-.019, .004); ks = np.maximum(ks, .93-g.Y)
    c[f'kiyafet_{ad}__kemer'] = ('kemer', bitir(ks, g, bacak=None, kol=False))
    g2 = Izgara((-.36, .60, -.16), (-.14, .98, .18), .0045); R = donme('z', -5)
    cn = kutu(g2, (-.252, .795, .012), (.036, .115, .135), .022, R); kp = kutu(g2, (-.263, .855, .012), (.040, .066, .142), .020, R)
    kt = [kutu(g2, (-.250, .905, z), (.012+.004*i, .040, .040), .003, donme('x', a)) for i, (z, a) in enumerate(((-.03, 4), (.055, -7)))]
    c[f'kiyafet_{ad}__canta'] = ('kemer', bitir(np.minimum(cn, kp), g2, 'kalca'))
    c[f'kiyafet_{ad}__aksan'] = ('aksan', bitir(np.minimum(*kt), g2, 'kalca'))
    return c

def ceket():
    """Dip Kavgacısı: bedene oturan ince deri ceket, kısa tüylü yaka, örgü iç, kargo pantolon, bot."""
    c = {}; ad = 'ceket'; g = ic_izgara(); s = gomlek(g, .008, dis_ceket)
    s = smin(s, yaka_dik(g, 1.480, 1.545, .098, .084, .010, -.01, 0, 0), .02); s = s-.003*np.sin(g.Y*60+g.X*30)*yumusak(1.0, 1.2, g.Y)
    c[f'kiyafet_{ad}__ic'] = ('ic', bitir(s, g, kol=False, bacak=None))
    pant_parca(c, ad, r=(.102, .074, .070), kir=.007, paca=.17, bol=.002); ayak_parca(c, ad, True)
    g = Izgara((-.23, .55, -.18), (.23, .84, .18), .005); pn = pantolon(g, r=(.102, .074, .070), kir=.007, paca=.17, bol=.002)
    cp = np.maximum(smax(smax(pn-.016, np.abs(g.Z-.0)-.062, .008), np.abs(g.Y-.675)-.072, .008), .135-np.abs(g.X)); kp = np.maximum(smax(smax(pn-.024, np.abs(g.Z)-.066, .006), np.abs(g.Y-.735)-.024, .006), .135-np.abs(g.X))
    c[f'kiyafet_{ad}__cep'] = ('pantolon', bitir(np.minimum(cp, kp), g, kol=False))
    g = ust_izgara(.86, .0056)
    yy, rx, rz = C_YY, C_RX, C_RZ
    th = np.arctan2(g.X, g.Z)
    gov = omuzlar(g, profil(g, rx, rz, yy, us=2.3), .064, .005, 1.03); kl = kol(g, .068, .057, .047, .98, .0042, tohum=1)
    d = smin(gov, kl, .025)
    d = d-.0028*np.sin(g.X*22+g.Y*75)*np.exp(-((g.Y-1.05)/.06)**2)-.0010*np.sin(th*34)*yumusak(.965, .95, g.Y)
    for sx in (1, -1): d = smax(d, -np.maximum(np.abs((np.abs(g.X)-.085)*.5-(1.36-g.Y)*.0-(g.Y-1.36)*.86)-.0025, np.maximum(np.abs(gov)-.006, .04-np.abs(g.X))), .003)
    d = smax(d, .875-g.Y, .01); d = smax(d, -oyuk(g, gov, .012, .013), .005)
    d = on_kes(g, d, [(-.070, 1.72), (-.090, 1.50), (-.022, 1.24), (-.030, .80), (.020, .80), (.014, 1.24), (.090, 1.50), (.070, 1.72)])
    d = smax(d, -kapsul(g, (0, 1.50, -.012), (0, 1.75, 0), .088, .10), .006)
    for sx in (1, -1): d = np.minimum(d, yama(g, gov, [(sx*.075, 1.10), (sx*.095, 1.115), (sx*.170, 1.005), (sx*.150, .992)], .009))
    d = ust_kes(g, d)
    c[f'kiyafet_{ad}__dis'] = ('dis', bitir(d, g, bacak=None))
    R = np.sqrt(g.X**2+(g.Z+.020)**2); t = yumusak(1.60, 1.40, g.Y)             # tüylü yaka
    ty = np.sqrt(((np.sqrt((g.X/1.12)**2+(g.Z+.022)**2)-.104)/.95)**2+((g.Y-1.508+.035*np.cos(np.arctan2(g.X, g.Z+.02)))/1.45)**2)-.024
    ty = np.where(g.Z > .03, smax(ty, .040-np.abs(g.X)-.0*g.Y, .01), ty)
    for sx in (1, -1): ty = smin(ty, kapsul(g, (sx*.076, 1.470, .078), (sx*.056, 1.345, .132), .022, .015), .015)
    ty = ty+.0030*np.sin(g.X*170+2*np.sin(g.Y*90))*np.sin(g.Y*150+1.5*np.sin(g.Z*110))*np.sin(g.Z*160+g.X*50)
    c[f'kiyafet_{ad}__dis2'] = ('dis2', bitir(ty, g, bacak=None, kol=False))
    fr = yama(g, gov, [(.012, 1.25), (.024, 1.25), (.030, .88), (.018, .88)], .007); cu = yama(g, gov, [(-.032, 1.25), (-.020, 1.25), (-.028, .88), (-.040, .88)], .007)
    c[f'kiyafet_{ad}__metal'] = ('metal', bitir(np.minimum(fr, cu)+.0015*np.sin(g.Y*900), g, bacak=None, kol=False))
    u = _kn(DIRSEK, OMUZ); m0 = np.array(DIRSEK, F)+u*.13; tt = (g.X-m0[0])*u[0]+(g.Y-m0[1])*u[1]+(g.Z-m0[2])*u[2]
    kb = np.maximum(smax(smax(kl-.006, np.abs(tt)-.030, .004), -(kl+.004), .003), .15-g.X)          # sol kol bandı
    c[f'kiyafet_{ad}__aksan'] = ('aksan', bitir(kb, g, bacak=None))
    return c

def onluk():
    """İşçi önlüğü: dar omuzlu uzun elbise, askılı önlük, sıvanmış kol."""
    c = {}; ad = 'onluk'; ayak_parca(c, ad); g = Izgara((-.23, .06, -.15), (.23, .60, .15), .006)
    b = None
    for sx in (1, -1): q = kapsul(g, _s(DIZ, sx), (AYAK[0]*sx, .06, AYAK[2]), .060, .042); q = smin(q, kapsul(g, (sx*.097, .62, 0), _s(DIZ, sx), .07, .060), .02); b = q if b is None else np.minimum(b, q)
    c[f'kiyafet_{ad}__pantolon'] = ('pantolon', bitir(b, g, kol=False))
    g = ust_izgara(.30, .0066, .25); yy = [.28, .50, .75, .92, 1.08, 1.20, 1.32, 1.41, 1.47, 1.515, 1.56, 1.60]
    rx = [.225, .212, .198, .186, .152, .160, .168, .162, .128, .092, .08, .08]; rz = [.195, .178, .158, .142, .116, .128, .136, .120, .098, .084, .076, .076]
    pl = pli(g, 8, .010, 1.0, .35, .3); gov = smin(profil(g, rx, rz, yy, us=2.1)+pl, kapsul(simet(g), (.05, 1.475, -.012), (.155, 1.432, -.010), .042, .054), .05); kl = kol(g, .060, .054, .050, .80, .006, tohum=4)
    d = smin(gov, kl, .03); d = smax(d, .33-g.Y, .008); d = smax(d, -np.maximum(profil(g, rx, rz, yy, ek=-.012, us=2.1)+pl, g.Y-.95), .004); d = ust_kes(g, d, 1.515)
    d = np.minimum(d, manset(g, .052, .80, .024, .006)); c[f'kiyafet_{ad}__dis'] = ('dis', bitir(d, g, bacak='etek'))
    on = None
    for p in ([(-.10, 1.36), (.10, 1.36), (.145, 1.07), (.19, .42), (-.19, .42), (-.145, 1.07)], [(-.105, 1.50), (-.07, 1.52), (-.07, 1.33), (-.10, 1.33)], [(.105, 1.50), (.07, 1.52), (.07, 1.33), (.10, 1.33)], ):
        q = yama(g, gov, p, .010); on = q if on is None else np.minimum(on, q)
    on = np.minimum(on, yama(g, gov, [(-.09, .92), (.09, .92), (.085, .76), (-.085, .76)], .017))
    yk = yaka_dik(g, 1.485, 1.530, .088, .078, .005, .012, .10, .012); on = np.minimum(on, yk)
    c[f'kiyafet_{ad}__dis2'] = ('dis2', bitir(on, g, bacak='etek', kol=False))
    km = smax(smax(gov-.013, np.abs(g.Y-1.075)-.014, .004), -(gov-.002), .003); c[f'kiyafet_{ad}__kemer'] = ('kemer', bitir(km, g, bacak=None, kol=False))
    return c
def simet(g):
    y = type('G', (), {})(); y.X, y.Y, y.Z = np.abs(g.X), g.Y, g.Z; return y

GIYSILER = {'trenckot': trenckot, 'palto': palto, 'hirka': hirka, 'ceket': ceket, 'onluk': onluk}
def uret(ad): return GIYSILER[ad]()
