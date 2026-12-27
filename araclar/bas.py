"""Baş parçaları: yüz, kaş, göz, sakal, saç, gözlük. Birim: santimetre, göz hizası orijin, +Z ön."""
from heykel import *

GOZ = (3.25, 0.0, 6.55); GR = 1.42

YUZLER = {
 # kemikli: uzun, çökük yanaklı, kartal burunlu
 'kemikli': dict(cene_x=5.1, cene_y=-6.2, cene_r=1.35, uc_w=1.35, uc_y=-10.9, uc_z=6.9, elmacik=1.0, cokuk=1.0,
                 burun_y=-3.9, burun_z=11.5, burun_w=.92, kemer=.75, egri=0, kas=1.0, ust=.50, alt=.78, egim=-.10, torba=.7, dudak=.8, yag=0, iz=0, kirisik=.8),
 # köşeli: geniş çene, güçlü kaş kemeri, düz burun
 'koseli': dict(cene_x=4.95, cene_y=-6.2, cene_r=1.2, uc_w=1.9, uc_y=-10.9, uc_z=7.3, elmacik=.8, cokuk=.75,
                 burun_y=-3.5, burun_z=11.0, burun_w=1.08, kemer=.2, egri=0, kas=1.35, ust=.46, alt=.70, egim=.12, torba=.35, dudak=1.0, yag=.1, iz=0, kirisik=.5),
 # yorgun: dolgun, göz torbalı, düşük kapaklı
 'yorgun': dict(cene_x=5.4, cene_y=-6.9, cene_r=1.65, uc_w=1.7, uc_y=-10.3, uc_z=6.8, elmacik=.45, cokuk=0,
                 burun_y=-3.7, burun_z=11.2, burun_w=1.28, kemer=.35, egri=0, kas=.8, ust=.36, alt=.80, egim=-.30, torba=1.25, dudak=1.0, yag=.75, iz=0, kirisik=1.1),
 # yaralı: kırık burunlu, izli, kısık gözlü
 'yarali': dict(cene_x=5.35, cene_y=-6.1, cene_r=1.4, uc_w=1.8, uc_y=-10.7, uc_z=7.4, elmacik=1.15, cokuk=.7,
                 burun_y=-3.5, burun_z=10.7, burun_w=1.2, kemer=.6, egri=.55, kas=1.3, ust=.38, alt=.60, egim=.16, torba=.5, dudak=.85, yag=0, iz=1, kirisik=.7),
}

def bas_izgara(h=.19): return Izgara((-10.2, -21, -13.2), (10.2, 13.2, 13.4), h)

def sakal_maskesi(g, tur='tam'):
    """0..1: sakalın çıktığı bölge."""
    ax = np.abs(g.X)
    ust_cizgi = -3.4 - 2.6*yumusak(6.5, 2.4, ax) - .0*g.Z          # yanak çizgisi
    ust_cizgi = np.where(g.Z < 2.2, ust_cizgi + 2.4*yumusak(2.2, .2, g.Z)*yumusak(4.5, 6.2, ax), ust_cizgi)
    m = yumusak(.5, -.5, g.Y-ust_cizgi)*yumusak(-15.2, -13.0, g.Y)
    m = m*yumusak(-1.6, -.2, g.Z)*yumusak(-1.0, 3.0, g.Z + (g.Y+13.5)*1.2 + 1.5)
    biyik = yumusak(.35, -.2, np.sqrt((g.X/3.3)**2 + ((g.Y+5.75+.10*g.X**2)/1.0)**2)-1)*yumusak(6, 7, g.Z)
    agiz = yumusak(.25, -.15, np.sqrt((g.X/2.5)**2 + ((g.Y+7.45)/.85)**2)-1)*yumusak(6, 7, g.Z)
    keci = yumusak(.3, -.2, np.sqrt((g.X/(2.7))**2 + ((g.Y+9.6)/2.7)**2)-1)*yumusak(4, 6, g.Z)
    if tur == 'biyik': return biyik*(1-agiz)
    if tur == 'keci': return np.maximum(biyik, keci)*(1-agiz)
    return np.maximum(m, biyik)*(1-agiz)

def yuz_sdf(g, p):
    ax = np.abs(g.X)
    y = type('G', (), {})(); y.X, y.Y, y.Z, y.h, y.n, y.lo = ax, g.Y, g.Z, g.h, g.n, g.lo   # simetrik
    d = elipsoit(y, (0, 3.3, -1.0), (7.55, 8.5, 9.3))
    d = smin(d, elipsoit(y, (0, 3.6, 3.4), (6.3, 5.6, 5.2)), 2.0)             # alın
    d = smin(d, elipsoit(y, (0, -3.6, 2.4), (6.0+.6*p['yag'], 7.6, 6.2)), 2.2)
    d = smin(d, kapsul(y, (p['cene_x'], p['cene_y'], -.2), (p['uc_w'], p['uc_y'], p['uc_z']-.7), p['cene_r'], 1.35), 2.4)
    d = smin(d, elipsoit(y, (0, p['uc_y']+.1, p['uc_z']), (p['uc_w']+.75, 1.55, 1.6)), 1.3)
    d = smin(d, elipsoit(y, (5.0, -2.5, 4.9), (1.7+.3*p['elmacik'], 1.0+.2*p['elmacik'], 2.2+.3*p['elmacik'])), 1.8)
    if p['cokuk']: d = smax(d, -elipsoit(y, (6.9, -6.0, 5.9), (1.9*p['cokuk']+.3, 2.6, 2.4)), 1.8)
    if p['yag']:
        d = smin(d, elipsoit(y, (4.3, -6.6, 5.0), (2.1, 2.6, 2.3)), 1.8)
        d = smin(d, elipsoit(y, (0, -11.7, 3.4), (4.2, 1.7, 3.6)), 1.8)
    # boyun
    d = smin(d, kapsul(y, (0, -7, -2.0), (0, -20, -3.2), 5.1, 5.6), 2.2)
    d = smin(d, kapsul(y, (6.0, -5.0, -2.6), (1.4, -18.5, 2.0), .95, .85), 1.3)
    d = smin(d, elipsoit(y, (0, -14.2, 3.0), (.9, 1.3, 1.0)), 1.3)
    d = smin(d, elipsoit(y, (0, -21.5, -2), (10.5, 3.6, 6.2)), 2.5)
    # göz çukuru ve kaş kemeri
    d = smax(d, -elipsoit(y, (3.35, -.15, 9.3), (2.5, 1.55, 2.3)), 1.5)
    d = smin(d, kapsul(y, (1.3, 1.95, 8.05), (5.3, 2.15+p['egim'], 5.9), .55+.35*p['kas'], .5+.25*p['kas']), 1.1)
    d = smax(d, -kapsul(y, (0, 2.2, 9.6), (0, 3.4, 9.7), .35), .8)
    # burun
    e = p['egri']; by, bz, bw = p['burun_y'], p['burun_z'], p['burun_w']
    b = kapsul(g, (0, 1.3, 7.95), (e, -1.0, 9.0+p['kemer']), .72*bw**.5, .80*bw**.5)
    b = smin(b, kapsul(g, (e, -1.0, 9.0+p['kemer']), (-e*.3, by+.35, bz-.75), .80*bw**.5, .92*bw**.5), .5)
    b = smin(b, elipsoit(g, (-e*.3, by, bz-.75), (1.08*bw, .92, 1.05)), .5)
    for s in (-1, 1): b = smin(b, elipsoit(g, (s*1.38*bw-e*.3, by-.12, bz-2.0), (.72*bw, .78, 1.1)), .55)
    d = smin(d, b, 1.1)
    for s in (-1, 1): d = smax(d, -elipsoit(g, (s*.72*bw-e*.3, by-.95, bz-1.35), (.38*bw, .5, .62)), .25)
    # dudaklar
    du = p['dudak']
    d = smin(d, elipsoit(y, (0, -7.1, 6.9), (3.2, 2.4, 2.2)), 1.5)
    ud = smin(kapsul(y, (.35, -6.72, 9.0), (2.55, -7.35, 7.55), .42*du, .16), kapsul(y, (0, -6.85, 9.05), (.35, -6.72, 9.0), .4*du), .2)
    d = smin(d, ud, .45)
    d = smin(d, kapsul(y, (0, -7.95, 8.75), (2.1, -7.6, 7.75), .55*du, .22), .55)
    d = smax(d, -kapsul(y, (0, -7.38, 9.55), (2.75, -7.55, 7.75), .15, .12), .22)
    d = smax(d, -elipsoit(y, (0, -9.0, 9.35), (1.5, .45, .7)), .7)
    # kırışıklar
    k = p['kirisik']
    d = smax(d, -kapsul(y, (1.9, -4.2, 9.35), (3.5, -7.6, 7.75), .20*k+.05, .12*k), .75)
    for i, yy in enumerate((4.6, 6.0)): d = smax(d, -kapsul(y, (0, yy, 9.0-.35*i), (3.4, yy-.25, 7.9-.35*i), .10*k+.02), .5)
    # gözler: yuva, kapak, yarık
    gz = (GOZ[0], GOZ[1], GOZ[2])
    ust = kure(y, gz, GR+.30); 
    d = smin(d, ust, .45)
    sx = (y.X-gz[0]); egim = p['egim']*sx
    u = np.sqrt(np.maximum(1-(sx/1.62)**2, 0))
    yarik = np.maximum((g.Y-gz[1]) - (p['ust']*u**1.0+egim*.7), -(g.Y-gz[1]) - (p['alt']*.72*u-egim*.7))
    yarik = np.maximum(yarik, np.abs(sx)-1.55)
    on = 6.35-g.Z
    d = smax(d, -np.maximum(yarik, on), .12)
    d = smax(d, -np.maximum(kure(y, gz, GR+.03), yarik-.25), .05)
    # kapak kıvrımı, torba
    ey = lambda x: gz[1]+p['egim']*(x-gz[0])*.7
    d = smax(d, -kapsul(y, (2.0, ey(2)+p['ust']+.42, 7.95), (4.7, ey(4.7)+p['ust']+.25, 7.25), .08), .3)
    if p['torba']:
        t = p['torba']
        d = smin(d, kapsul(y, (2.2, -1.30, 7.75), (4.3, -1.35, 7.15), .30*t+.12), .7)
        d = smax(d, -kapsul(y, (1.7, -1.55-.35*t, 8.35), (4.4, -2.0-.3*t, 7.45), .11*t+.03), .5)
    # kulak
    R = donme('y', 24) @ donme('x', -8)
    kl = elipsoit(y, (7.75, -.9, -1.0), (.55, 3.0, 1.75), R)
    kl = smax(kl, -elipsoit(y, (8.35, -.6, -.75), (.55, 2.1, 1.05), R), .35)
    kl = smin(kl, elipsoit(y, (7.8, -.9, .35), (.4, .75, .4)), .3)
    d = smin(d, kl, .5)
    if p['iz']:
        for a, b in (((-4.6, 4.6, 8.2), (-3.9, 1.6, 8.6)), ((-3.5, -1.6, 8.5), (-2.9, -5.0, 8.6))):
            d = smax(d, -kapsul(g, a, b, .28, .2), .3)
    return d

def yuz_boya(P, p):
    """renk: R gölge çarpanı (AO ayrı), G sakal maskesi, B kızarıklık, A iz"""
    q = type('G', (), {})(); q.X, q.Y, q.Z = P[:, 0], P[:, 1], P[:, 2]
    x, y, z = np.abs(q.X), q.Y, q.Z
    m = sakal_maskesi(q)
    goz = gauss(((x-3.4)/2.3)**2+((y+.55)/1.45)**2, 1)*(z > 4)
    koyu = 1-(.20+.18*p['torba'])*goz
    kizar = .75*gauss(((x-0)/1.7)**2+((y-p['burun_y'])/1.3)**2, 1)*(z > 8) + .4*gauss(((x-5)/2.2)**2+((y+3.2)/1.7)**2, 1)*(z > 3)
    dudak = yumusak(.25, -.1, np.sqrt((x/2.5)**2+((y+7.45)/.95)**2)-1)*(z > 7)
    kizar = np.maximum(kizar, dudak) + .5*(x > 7.6)*(np.abs(y+1) < 3.4)*(np.abs(z+.8) < 2.5)
    iz = np.zeros(len(P))
    if p['iz']:
        for a, b in (((-4.6, 4.6), (-3.9, 1.6)), ((-3.5, -1.6), (-2.9, -5.0))):
            a, b = np.array(a), np.array(b); t = np.clip(((P[:, :2]-a)@(b-a))/((b-a)@(b-a)), 0, 1)
            iz = np.maximum(iz, yumusak(.42, .18, np.linalg.norm(P[:, :2]-a-t[:, None]*(b-a), axis=1))*(z > 4))
    return koyu, m, np.clip(kizar, 0, 1), iz

def kas_sdf(g, D, p):
    x = np.abs(g.X); t = np.clip((x-1.25)/4.6, 0, 1)
    orta = 2.35 + p['egim']*2.2*(t-.35) + 1.0*np.sin(t*2.2) - .35*t
    kal = (.30+.32*p['kas'])*(1-t)**.35*yumusak(-.05, .12, t)+.02
    m = np.abs(g.Y-orta)-kal
    if p['iz']: m = np.maximum(m, .28-np.abs(g.X+3.95+(1.6-g.Y)*.23))
    m = np.maximum(m, np.maximum(1.1-x, x-5.75))
    tel = .10*np.sin(x*9+g.Y*7)
    return smax(np.maximum(D-(.34+tel*.8), -D-.3), m, .2)

def sakal(g, D, tur):
    """Yüz yüzeyinin üstüne oturan sakal; her yüze ayrı üretilir."""
    x, y, z = g.X, g.Y, g.Z
    aci = np.arctan2(x, z+1.0)
    if tur == 'kisa':
        m = sakal_maskesi(g); t = -.35+m*(.95+.35*yumusak(-7, -11, y))
        t = t+m*.13*np.abs(np.sin(aci*26+y*1.1))
    elif tur == 'biyik':
        m = sakal_maskesi(g, 'biyik'); t = -.4+m*1.25+m*.12*np.abs(np.sin(x*5+y))
    elif tur == 'keci':
        m = sakal_maskesi(g, 'keci'); t = -.4+m*1.3+m*.12*np.abs(np.sin(aci*24+y))
    elif tur == 'uzun':
        m = sakal_maskesi(g); t = -.35+m*(1.15+.9*yumusak(-6, -11, y))
        t = t+m*.18*np.abs(np.sin(aci*20+.6*np.sin(y*.9)))
    d = D-t
    if tur == 'uzun':
        rng = np.random.default_rng(4)
        gov = elipsoit(g, (0, -11.6, 6.3), (4.6, 5.2, 3.1))
        gov = gov-.28*np.abs(np.sin(x*2.6+.5*np.sin(y*.8)))
        d = smin(d, gov, 1.2)
        for i in range(17):
            a = -1+2*i/16; b = rng.uniform(-.5, .5)
            tutam(d, g, [(a*4.6, -9.2+1.1*abs(a), 8.2-2.2*a*a), (a*4.5+b, -13, 9.4-2.4*a*a), (a*1.7+b, -17.2+2.6*abs(a)+b, 7.6-1.5*a*a)], .85, .75, .3)
        ag = np.sqrt((x/2.35)**2+((y+7.45)/.72)**2)-1
        d = smax(d, -np.maximum(ag, 6.5-z), .3)
    return np.broadcast_to(d, g.n)

def sac_cizgisi(g, geri=0., seyrek=0.):
    """0..1 saçlı deri. geri: alın açıklığı"""
    x = np.abs(g.X)
    on = 6.9+geri - .35*yumusak(2.2, 0, x) + seyrek*1.0*gauss((x-3.8)**2, 1.9) - 3.0*yumusak(4.6, 6.6, x)
    yan = np.where(g.Z > 1.4, on, on-(1.4-g.Z)*1.9)
    kulak = np.maximum(yan, 2.0*yumusak(-4.5, -2.2, g.Z)-1.5+0*x)
    ense = -8.5+0*x
    sinir = np.where(g.Z > -3.4, kulak, ense+yumusak(-6.2, -3.4, g.Z)*(8.4))
    f = yumusak(5.0, 5.8, x)*yumusak(.2, 1.0, g.Z)*yumusak(4.4, 2.2, g.Z)
    sinir = np.minimum(sinir, sinir*(1-f)-2.4*f)
    return yumusak(-.45, .45, g.Y-sinir)

def sac_izgara(tur):
    if tur == 'uzun_daginik': return Izgara((-13, -17, -15), (13, 15.5, 13), .24)
    return Izgara((-12, -13, -16), (12, 16, 13), .21)

def sac(tur):
    g = sac_izgara(tur); x, y, z = g.X, g.Y, g.Z
    K = elipsoit(g, (0, 3.3, -1.0), (7.55, 8.5, 9.3))
    K = smin(K, elipsoit(g, (0, 3.6, 3.4), (6.3, 5.6, 5.2)), 2.0)
    K = smin(K, elipsoit(g, (0, -5.0, -3.2), (5.5, 7.5, 5.6)), 2.0)
    rng = np.random.default_rng({'geriye': 1, 'uzun_daginik': 7, 'sifir': 3, 'yandan': 12, 'kivircik': 5, 'topuz': 6}[tur])
    aci = np.arctan2(x, y-1.0)
    if tur == 'sifir':
        m = sac_cizgisi(g, .5, .9)
        return g, np.broadcast_to(K-(-.4+m*.60), g.n).copy()
    if tur in ('geriye', 'topuz'):
        m = sac_cizgisi(g, .4, .9 if tur == 'geriye' else .5)
        ust = yumusak(2, 9, y)
        kal = .75+.95*ust*yumusak(-9, 6, z)+(.35 if tur == 'geriye' else 0)*yumusak(-2, -9, z)
        ol = .24*np.abs(np.sin(aci*11+.25*np.sin(z*.5)))+.10*np.abs(np.sin(aci*29+z*.15))
        D = np.broadcast_to(K-(-.4+m*(kal+.4-ol)), g.n).copy()
        if tur == 'geriye':
            for i in range(11):     # alından arkaya yatan tutamlar
                a = -1+2*i/10; s = rng.uniform(-.3, .3)
                tutam(D, g, [(a*4.6, 8.0-1.3*a*a, 7.2-1.2*a*a), (a*5.0+s, 13.7-2.6*a*a, 6.0), (a*5.6+s, 14.2-3*a*a, -4), (a*5.4, 7.5, -11.0)], .75, .95, .5)
            for a in (-1, 1):
                tutam(D, g, [(a*1.2, 8.8, 7.6), (a*2.4, 9.9, 9.9), (a*3.6, 6.4, 9.9), (a*3.9, 3.6, 8.9)], .34, .30, .2)
        else:
            tp = (0, 9.2, -10.2)
            D[:] = smin(D, kure(g, tp, 2.7)+.25*np.abs(np.sin(4*np.arctan2(y-tp[1], x)+1.4*np.sqrt((x**2+(y-tp[1])**2)))), .4)
            for i in range(9):
                a = rng.uniform(0, 6.28); r = rng.uniform(2.6, 4.0)
                tutam(D, g, [(np.cos(a)*1.5, tp[1]+np.sin(a)*1.5, tp[2]-1), (np.cos(a)*r, tp[1]+np.sin(a)*r, tp[2]-1.5), (np.cos(a+.6)*(r+1.2), tp[1]+np.sin(a+.6)*(r+1), tp[2]-.6)], .4, .35, .2)
            for a in (-1, 1):
                tutam(D, g, [(a*5.6, 6.8, 4.6), (a*8.3, 5.2, 6.0), (a*7.8, 0, 5.0), (a*7.0, -4.5, 5.6)], .42, .36, .2)
        return g, D
    if tur == 'kivircik':
        m = sac_cizgisi(g, .2, .5)
        D = np.broadcast_to(K-(-.4+m*1.6), g.n).copy()
        n = 330; i = np.arange(n)+.5; fi = np.arccos(1-2*i/n); th = np.pi*(1+5**.5)*i
        for a, b, j in zip(fi, th, range(n)):
            u = np.array([np.cos(b)*np.sin(a), np.cos(a), np.sin(b)*np.sin(a)])
            pt = np.array([0, 3.3, -1.0])+u*np.array([7.55, 8.5, 9.3])
            q = type('G', (), {})(); q.X, q.Y, q.Z = [np.array([v]) for v in pt]
            if sac_cizgisi(q, .2, .5)[0] < .6: continue
            uz = 1.25+.75*max(0, u[1])
            r = rng.uniform(.95, 1.35); c = pt+u*uz+rng.normal(0, .18, 3)
            s = g.alt(c-r-1, c+r+1)
            if s is None: continue
            t1 = np.cross(u, rng.normal(size=3)); t1 /= np.linalg.norm(t1); t2 = np.cross(u, t1)
            px = (s.X-c[0])*t1[0]+(s.Y-c[1])*t1[1]+(s.Z-c[2])*t1[2]; py = (s.X-c[0])*t2[0]+(s.Y-c[1])*t2[1]+(s.Z-c[2])*t2[2]
            rr = np.sqrt(px*px+py*py)
            b_ = kure(s, c, r)+.16*np.abs(np.sin(rr*2.6+np.arctan2(py, px)))
            D[s.dilim] = smin(D[s.dilim], b_, .22)
        return g, D
    if tur == 'yandan':
        m = sac_cizgisi(g, .1, .3); ust = yumusak(3.5, 7.5, y)
        kal = .45+1.0*ust
        D = np.broadcast_to(K-(-.4+m*(kal+.4)), g.n).copy()
        for sira, (zz, n) in enumerate(((6.4, 8), (3.6, 8), (.4, 8), (-3, 8), (-6.4, 7))):
            for i in range(n):      # ayrım solda (x=+3.4), saç sağa akar
                t = i/(n-1); s = rng.normal(0, .35, 3)
                z0 = zz+rng.uniform(-1.2, 1.2); yb = 11.2-.03*(z0-1)**2
                sx = 3.6-t*4.2
                ucy = 4.6+3.0*t if sira == 0 else 3.6+rng.uniform(-1, 1)
                on = 3.0 if sira == 0 else rng.uniform(-.3, 1.2)
                tutam(D, g, [(sx, yb-.05*sx**2, z0), (sx-3.0, yb+2.3, z0+on*.8), (-6.8+2*t, yb+1.2, z0+on), (-7.9+4.0*t*(sira == 0)+s[0], ucy+s[1], z0+on*.6-.3)], .85, .85, .3)
        for i in range(5):
            t = i/4; tutam(D, g, [(3.4, 11.0, 5.5-3*t), (5.6, 11.6, 6.2-3.4*t), (7.6, 8.4, 5.0-4*t), (7.9, 4.4, 3.0-4*t)], .7, .7, .3)
        return g, D
    if tur == 'uzun_daginik':
        m = sac_cizgisi(g, .1, .3)
        D = np.broadcast_to(K-(-.4+m*1.5), g.n).copy()
        for i in range(74):
            a = 2*np.pi*(i+rng.uniform(-.3, .3))/74*3.0      # üç kat
            kat = i//25; a = a % (2*np.pi)
            ux, uz = np.sin(a), np.cos(a)                    # uz>0 ön
            on = uz > .72
            r0 = 1.5+1.2*kat; r = np.array([8.7, 10.4])+rng.uniform(-.2, 1.1)
            alt_y = rng.uniform(-13.5, -8.5)+2.5*kat
            if on:                                           # yüzü açık bırak, kâkül yana düşer
                yon = 1 if ux >= 0 else -1
                p = [(yon*(.6+abs(ux)*2), 11.6, 1.5+kat), (yon*3.2, 14.0-kat*.4, 8.6), (yon*(7.6+rng.uniform(0, .8)), 7.5, 9.4-kat*1.3), (yon*(6.4+rng.uniform(0, 1.6)), rng.uniform(-3.5, 1.0), 7.6-kat*1.4)]
                tutam(D, g, p, .62, .7, .25); continue
            zc = -1.0
            geri = .4 if uz > .2 else 0
            p = [(ux*r0, 12.2-.4*kat, zc+uz*r0), (ux*r[0]*1.0, 13.0-kat, zc+uz*r[1]*.85), (ux*(r[0]+1.0), 2, zc+uz*(r[1]+.6)-geri*3), (ux*(r[0]+rng.uniform(-1.4, 1.6)), alt_y, zc+uz*(r[1]-1.5)-geri*4)]
            tutam(D, g, p, .85, 1.0, .35, n=10)
        return g, D

def gozluk():
    g = Izgara((-10, -4, -4), (10, 4, 12), .13)
    y = type('G', (), {})(); y.X, y.Y, y.Z = np.abs(g.X), g.Y, g.Z
    egik = g.Z-(9.55-.10*np.maximum(y.X-1.2, 0)**1.45)
    r = np.sqrt((y.X-3.35)**2+(g.Y+.25)**2)
    d = np.sqrt((r-2.15)**2+egik**2)-.17
    d = smin(d, kapsul(y, (0, .55, 9.75), (1.35, .25, 9.6), .16), .15)
    d = smin(d, kapsul(y, (5.4, .35, 8.75), (7.75, .55, 6.2), .16), .15)
    d = smin(d, kapsul(y, (7.75, .55, 6.2), (8.35, 1.0, -1.0), .16), .15)
    return g, np.broadcast_to(d, g.n)

def goz_mesh():
    n, m = 28, 40; V, T = [], []
    for i in range(n+1):
        for j in range(m):
            a, b = np.pi*i/n, 2*np.pi*j/m
            V.append((np.sin(a)*np.cos(b), np.sin(a)*np.sin(b), np.cos(a)))
    for i in range(n):
        for j in range(m):
            a, b, c, d = i*m+j, i*m+(j+1) % m, (i+1)*m+j, (i+1)*m+(j+1) % m
            T += [(a, c, b), (b, c, d)]
    V = np.array(V, F); T = np.array(T); ms = []
    for s in (1, -1):
        ms.append(dict(P=V*GR+np.array([s*GOZ[0], GOZ[1], GOZ[2]], F), N=V, T=T, ao=np.ones(len(V), F), uv=V[:, :2].copy()))
    return birlestir(ms)
