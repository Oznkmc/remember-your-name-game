"""Yüzünü rehin bırakanların ödünç başları. Birim: cm, göz hizası orijin, +Z ön (bas.py ile aynı uzay)."""
from heykel import *

def G(x=13, y0=-20, y1=17, z=13, h=.27): return Izgara((-x, y0, -z), (x, y1, z), h)
def silindir_z(g, c, r, yari, k=.3):
    return smax(np.sqrt((g.X-c[0])**2+(g.Y-c[1])**2)-r, np.abs(g.Z-c[2])-yari, k)
def silindir_y(g, c, r, yari, k=.3):
    return smax(np.sqrt((g.X-c[0])**2+(g.Z-c[2])**2)-r, np.abs(g.Y-c[1])-yari, k)
def halka_y(g, c, R, r): return np.sqrt((np.sqrt((g.X-c[0])**2+(g.Z-c[2])**2)-R)**2+(g.Y-c[1])**2)-r
def halka_z(g, c, R, r): return np.sqrt((np.sqrt((g.X-c[0])**2+(g.Y-c[1])**2)-R)**2+(g.Z-c[2])**2)-r
def en(*d):
    r = d[0]
    for q in d[1:]: r = np.minimum(r, q)
    return r

def boyun():
    g = G(8, -21, -6, 8, .25)
    d = smin(kapsul(g, (0, -8, -1.4), (0, -21, -2.6), 4.6, 5.2), elipsoit(g, (0, -21.5, -2), (9, 3.4, 6)), 2)
    k = smax(np.abs(np.sqrt(g.X**2+(g.Z+1.5)**2)-5.2)-.75, np.abs(g.Y+10.2)-1.1, .3)
    k = en(k, kutu(g, (0, -11.9, 4.2), (1.3, 1.6, .35), .2), kapsul(g, (0, -10.2, 4), (0, -11, 4.2), .3))
    return {'deri': (d, g), 'metal': (k, g)}
def kese():
    g = G(11, -14, 15, 10, .24); y = g.Y
    x = g.X*(1+.010*y*np.sin(y*.5)); b = kutu(g, (0, 0, 0), (8.3+0*y, 12.4, 6.6), 1.1)
    kir = .32*np.sin(g.X*.75+y*.55+1.2*np.sin(g.Z*.4+y*.2))*np.sin(y*.62-g.X*.33+g.Z*.5)
    kir = kir*yumusak(7.0, 5.2, g.Z)+.06*np.sin(g.X*1.1+y*.8)
    d = b-kir
    ust = 11.2+.6*np.sin(g.X*1.9)*.5+.35*np.sign(np.sin(g.X*3.2)); d = smax(d, y-ust, .15)
    d = smax(d, -kutu(g, (0, 6, 0), (7.7, 14, 6.0), 1.0), .15)
    kat = smax(smax(b-.25, np.abs(y-8.7)-.25, .1), -(b+.4), .1)
    dk = None                                       # özel dikiş düğümü: sekiz biçimli ilmekler
    for i in range(6):
        cx = -5.2+i*2.1
        for s in (-1, 1):
            q = np.sqrt((np.sqrt((g.X-cx-s*.42)**2+(y-8.7)**2)-.42)**2+(g.Z-7.0)**2)-.14; dk = q if dk is None else np.minimum(dk, q)
    return {'kese': (np.minimum(d, kat), g), 'iplik': (dk, g)}
def kafes():
    g = G(11, -11, 18, 11, .23); R = 8.2; c = None
    aci = np.arctan2(g.X, g.Z); n = 16; a = (aci*n/(2*np.pi)+.5) % 1-.5
    r = np.sqrt(g.X**2+g.Z**2); rr = np.where(g.Y < 4, R, np.sqrt(np.maximum(R*R-((g.Y-4)*.86)**2, 0)))
    tel = np.sqrt((r-rr)**2*.55+(a*2*np.pi*np.maximum(rr, 1)/n)**2)-.26; tel = smax(tel, np.maximum(-8.6-g.Y, g.Y-13.2), .1)
    c = en(tel, halka_y(g, (0, 4, 0), R, .36), halka_y(g, (0, -2.5, 0), R, .3), silindir_y(g, (0, -9, 0), 8.9, .8), kure(g, (0, 13.4, 0), .9),
           halka_z(g, (0, 15.4, 0), 1.3, .28), kapsul(g, (-8, -1.6, 0), (8, -1.6, 0), .3))
    kus = smin(elipsoit(g, (0, .3, 0), (1.7, 2.1, 2.4)), kure(g, (0, 2.6, 1.4), 1.25), .8)
    kus = en(smin(kus, elipsoit(g, (0, -.5, -3), (.8, .5, 2.2), donme('x', 20)), .6), kapsul(g, (0, 2.5, 2.4), (0, 2.3, 3.5), .35, .08))
    o = np.where(g.Y < 4, r-R-.5, np.sqrt(r**2+((g.Y-4)*.9)**2)-R-.55)       # örtü
    kv = .45*np.sin(aci*9+.4*np.sin(g.Y*.3))*yumusak(8, -6, g.Y); o = np.abs(o-kv-.3)-.28
    o = smax(o, -7.2+1.1*np.sin(aci*5)-g.Y, .2); o = smax(o, g.Y-13.1, .2)
    return {'metal': (c, g), 'kus': (kus, g), 'ortu': (o, g)}
def saat():
    g = G(13, -12, 17, 9, .25); m = (0, 1.2, 0)
    govde = smax(silindir_z(g, m, 10.6, 4.8, .8), -silindir_z(g, (0, 1.2, 5), 9.3, 1.6, .2), .2)
    govde = smin(govde, kutu(g, (0, -9.2, -.5), (4.6, 2.2, 3.6), .8), .6)
    govde = smax(govde, -kutu(g, (0, -9.4, 3.2), (3.2, .35, 2.0), .1), .1)
    k = silindir_z(g, (0, 1.2, 3.0), 9.4, .6, .1)
    ib = en(kapsul(g, (0, 1.2, 4.4), (6.0, 1.2, 4.4), .62, .28), kapsul(g, (0, 1.2, 4.7), (0, 8.7, 4.7), .45, .18), kure(g, (0, 1.2, 4.6), .8))
    for i in range(12):
        a = i*np.pi/6; u = np.array([np.sin(a), np.cos(a)]); r0 = 7.2 if i % 3 == 0 else 7.8
        ib = np.minimum(ib, kapsul(g, (u[0]*r0, 1.2+u[1]*r0, 3.6), (u[0]*8.6, 1.2+u[1]*8.6, 3.6), .34 if i % 3 == 0 else .2))
    z = None
    for s in (-1, 1):
        q = smax(elipsoit(g, (s*5.2, 12.0, 0), (4.0, 3.2, 4.0), donme('z', -s*25)), -(g.Y*np.cos(.43)+s*g.X*np.sin(.43)-12.4), .2); z = q if z is None else np.minimum(z, q)
    z = en(z, kapsul(g, (0, 11, 0), (0, 15.4, 0), .4), kure(g, (0, 15.4, 0), 1.0))
    return {'saat': (govde, g), 'kadran': (k, g), 'ibre': (ib, g), 'metal': (z, g)}
def dolap():
    g = G(11, -12, 15, 14, .25); b = kutu(g, (0, 1.4, -.8), (8.4, 12.2, 7.4), .5); m = k = None; b = smax(b, -kutu(g, (0, 9, 2), (7.2, 3.0, 6.5), .2), .15)
    for i, (y, z) in enumerate(((9.0, 9.4), (1.3, 6.9), (-6.4, 7.6))):
        o = kutu(g, (0, y, z), (7.3, 3.2, .5), .25); b = np.minimum(b, o)
        t = kutu(g, (0, y-.4, (z+1)/2), (6.9, 2.5, z/2), .2); t = smax(t, -kutu(g, (0, y+.6, (z-.6)/2), (6.4, 2.6, z/2-.4), .2), .1); b = np.minimum(b, t)
        q = en(kapsul(g, (-1.9, y-1.1, z+1.2), (1.9, y-1.1, z+1.2), .36), kapsul(g, (-1.9, y-1.1, z), (-1.9, y-1.1, z+1.2), .3), kapsul(g, (1.9, y-1.1, z), (1.9, y-1.1, z+1.2), .3))
        m = q if m is None else np.minimum(m, q); e = kutu(g, (0, y+1.3, z+.55), (2.5, .85, .12), .05); k = e if k is None else np.minimum(k, e)
    r = np.random.default_rng(2)
    for i in range(9): k = np.minimum(k, kutu(g, (r.normal()*.6, 11+r.random()*1.4, 2.2+i*.75), (5.6, 2.2, .10), .05, donme('x', r.normal()*7)))
    return {'dolap': (b, g), 'metal': (m, g), 'kagit': (k, g)}
def mum():
    g = G(9, -13, 18, 9, .22); aci = np.arctan2(g.X, g.Z); r = np.sqrt(g.X**2+g.Z**2)
    R = 5.6+.5*yumusak(4, -10, g.Y)+.35*np.maximum(np.sin(aci*5+1), 0)*yumusak(-7, 5, g.Y); d = smax(r-R, np.abs(g.Y+1)-9.6-.8*np.sin(aci*2+.5), .9)
    for a, y in ((.4, -4), (1.5, 1), (2.7, -6), (4.0, -1), (5.2, -5)): d = smin(d, kapsul(g, (5.6*np.sin(a), 8, 5.6*np.cos(a)), (6.0*np.sin(a), y, 6.0*np.cos(a)), .7, 1.15), .8)
    d = smax(d, -elipsoit(g, (0, 9.4, 0), (4.0, 1.6, 4.0)), .5)
    for s in (-1, 1): d = smax(d, -elipsoit(g, (s*2.1, .6, 6.2), (.75, 1.25, 1.6)), .3)     # erimiş gözler
    d = smax(d, -kapsul(g, (-1.6, -3.4, 6.6), (1.9, -3.0, 6.6), .38), .2)
    f = kapsul(g, (0, 7, 0), (.4, 11, 0), .32)
    al = smin(elipsoit(g, (.3, 12.6, 0), (1.7, 2.4, 1.7)), kapsul(g, (.4, 13.5, 0), (.9, 17, 0), 1.1, .1), 1.2)
    return {'mum': (d, g), 'ibre': (f, g), 'alev': (al, g)}
def kazan():
    g = G(13, -12, 18, 13, .26); r = np.sqrt(g.X**2+g.Z**2); d = elipsoit(g, (0, -.5, 0), (10, 9.6, 10)); d = smax(np.abs(d)-.55, g.Y-5.4, .2)
    d = en(d, halka_y(g, (0, 5.5, 0), 8.6, .8), silindir_y(g, (0, -10, 0), 5, .9)); 
    for s in (-1, 1): d = np.minimum(d, np.sqrt((np.sqrt((g.X-s*10.2)**2+(g.Y-2.6)**2)-1.8)**2+g.Z**2)-.5)
    c = smax(silindir_y(g, (0, 3.2, 0), 8.7, 1.0, .2), -9*np.ones_like(g.Y), .1)-.18*np.sin(g.X*1.3)*np.sin(g.Z*1.2)
    k = en(kapsul(g, (-2, 4, 1), (6.5, 16, -2), .5), smax(np.abs(kure(g, (-2.6, 3.8, 1.4), 2.4))-.3, g.Y-4.6, .1))
    return {'kazan': (d, g), 'corba': (c, g), 'metal': (k, g)}
def porselen():
    g = G(11, -14, 14, 12, .24); d = elipsoit(g, (0, .4, .2), (7.3, 10.6, 8.2)); d = smin(d, elipsoit(g, (0, -5, 1.8), (5.0, 5.6, 5.8)), 3)
    d = smin(d, elipsoit(g, (0, -2.0, 7.6), (.8, 1.9, 1.0)), 2.0)
    for s in (-1, 1): d = smax(d, -elipsoit(g, (s*3.0, .5, 9.6), (2.2, 1.2, 1.7)), 1.8)
    r = elipsoit(g, (0, 1.2, -1.0), (8.6, 11.0, 9.2)); aci = np.arctan2(g.Y-1, g.X)
    y = smin(r, elipsoit(g, (0, -7, -2.5), (6.6, 6.2, 6.4)), 3)-.22*np.sin(aci*7+g.Z*.5)-.12*np.sin(g.Z*1.5+aci*3)
    y = smax(y, -np.maximum(np.sqrt((g.X/6.4)**2+((g.Y+.6)/9.4)**2)*7-7, -g.Z), .5)
    y = smin(y, smin(kure(g, (0, -11.2, 4.6), 1.5), elipsoit(g, (1.6, -13, 5.2), (1.0, 2.4, .6), donme('z', 25)), .8), .8)
    return {'porselen': (d, g), 'yazma': (y, g)}
def boru_bas():
    g = G(15, -12, 20, 17, .32); z = g.Z; u = np.clip((z+5)/19, 0, 1); e = 3.0+4.5*np.clip(u, 0, 1); R = 1.3+11.5*u**2.4
    aci = np.arctan2(g.X, g.Y-e); d = np.sqrt(g.X**2+(g.Y-e)**2)-R*(1+.045*np.abs(np.sin(aci*5))); d = np.abs(d)*.75-.32; d = smax(d, np.abs(z-4.5)-9.4, .3)
    k = en(np.minimum(kapsul(g, (0, 3, -5), (0, -4, -6), 1.4, 1.8), kapsul(g, (0, -4, -6), (0, -10, -1.5), 1.8, 2.4)), kutu(g, (0, -9, -1), (5, 1.4, 4.4), .5))
    return {'boru': (d, g), 'metal': (k, g)}
def ampul():
    g = G(10, -13, 16, 10, .25); c = smin(kure(g, (0, 4.5, 0), 8.2), kapsul(g, (0, 0, 0), (0, -6, 0), 4.8, 3.6), 4); m = smax(np.sqrt(g.X**2+g.Z**2)-4.1-.35*np.sin(g.Y*3.6+np.arctan2(g.X, g.Z)), np.abs(g.Y+8.2)-2.6, .3)
    return {'ampul': (c, g), 'metal': (m, g)}
def caydanlik():
    g = G(15, -12, 14, 11, .27); d = smin(elipsoit(g, (0, -.5, 0), (8.6, 8.0, 8.6)), silindir_y(g, (0, 7.2, 0), 4.5, .6), .8); d = en(smin(d, kapsul(g, (7, -2, 0), (13.6, 5.4, 0), 2.0, 1.0), 1.2), silindir_y(g, (0, -8.8, 0), 5.5, .8))
    d = smax(d, -kapsul(g, (12.5, 4.4, 0), (15, 7, 0), .7), .2)
    k = en(elipsoit(g, (0, 7.8, 0), (4.4, 1.6, 4.4)), kure(g, (0, 10, 0), 1.1), np.sqrt((np.sqrt((g.X+9.2)**2+((g.Y-.6)*.8)**2)-4.0)**2+g.Z**2)-.75)
    return {'emaye': (d, g), 'metal': (k, g)}
def kilit():
    g = G(11, -12, 17, 7, .25); d = kutu(g, (0, -1.6, 0), (8.2, 8.4, 4.2), 1.2); d = smax(d, -np.minimum(silindir_z(g, (0, -.4, 4.6), 1.6, 2), kutu(g, (0, -3.2, 4.6), (.8, 2.8, 2), .1)), .2)
    k = np.sqrt((np.sqrt(g.X**2+(np.maximum(g.Y-9, 0))**2)-5.4)**2+g.Z**2)-1.15; k = smax(k, 6-g.Y, .2)
    return {'metal': (d, g), 'kelepce': (k, g)}
def maske():
    g = G(11, -14, 14, 13, .24); d = smin(elipsoit(g, (0, 3, -1), (7.7, 8.8, 9.4)), elipsoit(g, (0, -4, 1.6), (6.0, 7.6, 6.6)), 2)
    m = smax(d-.55, 1.5-g.Z-.35*np.abs(g.X)*0, .4); m = smax(m, g.Y-6.4, .5); m = smin(m, kapsul(g, (0, -5, 7), (0, -6.5, 11), 2.9, 2.5), 1.2)
    m = en(m, silindir_z(g, (0, -6.4, 11.4), 3.2, 1.0, .3)); by = smax(smax(d-.8, np.abs(g.Y-1.8)-.8, .2), -(d-.1), .1); c = None
    for s in (-1, 1): q = silindir_z(g, (s*3.4, .6, 8.0), 2.5, .9, .4); m = np.minimum(m, silindir_z(g, (s*3.4, .6, 7.6), 3.0, .9, .3)); c = q if c is None else np.minimum(c, q)
    s = d-.95; s = smax(s, 1.0*yumusak(2, 5, g.Z)*6.4-6*yumusak(2, -4, g.Z)+.4*np.abs(g.X)*0-g.Y, .4)
    return {'deri': (d, g), 'lastik': (np.minimum(m, by), g), 'cam': (c, g), 'sac': (s, g)}
def fanus():
    g = G(11, -12, 18, 11, .25); d = np.where(g.Y < 2, np.sqrt(g.X**2+g.Z**2)-8.8, kure(g, (0, 2, 0), 8.8)); c = np.abs(d)-.3; c = smax(c, -8-g.Y, .1)
    m = en(silindir_y(g, (0, -9, 0), 9.8, 1.0, .3), kure(g, (0, 11.8, 0), 1.2)); s = None
    r = np.random.default_rng(8)
    for i in range(16):
        a, q = r.random()*6.28, r.random()**.5*5.8; hh = r.uniform(2, 9.5)*(1-q/9); b = kutu(g, (q*np.sin(a), -8+hh/2, q*np.cos(a)), (.9, hh/2, .9), .1); s = b if s is None else np.minimum(s, b)
    return {'cam': (c, g), 'metal': (m, g), 'sehir': (s, g)}
def kasa():
    g = G(12, -12, 14, 11, .27); d = kutu(g, (0, 1, 0), (9.6, 10.4, 8), .8); d = smax(d, -smax(np.abs(kutu(g, (0, 1, 8), (8, 8.8, 1), .5))-.2, 6-g.Z, .1), .1); m = en(halka_z(g, (0, 1, 9.6), 2.8, .45), silindir_z(g, (0, 1, 8.8), 1.0, 1.2))
    for a in (0, 2.09, 4.19): m = np.minimum(m, kapsul(g, (0, 1, 9.6), (4*np.sin(a), 1+4*np.cos(a), 9.6), .4))
    return {'dolap': (d, g), 'metal': (m, g)}
def terazi():
    g = Izgara((-17, -12, -7), (17, 20, 7), .3); m = en(silindir_y(g, (0, -9, 0), 5, 1), kapsul(g, (0, -9, 0), (0, 15, 0), .9, .6), kure(g, (0, 15.5, 0), 1.2), kapsul(g, (-13, 14.5, 0), (13, 11.5, 0), .6))
    for s, y in ((-1, 2), (1, -1)):
        x = s*13; yy = 14.5 if s < 0 else 11.5; m = en(m, smax(np.abs(elipsoit(g, (x*.88, y, 0), (4.6, 2.6, 4.6)))-.3, g.Y-y, .1))
        for q in (-3.6, 3.6): m = np.minimum(m, kapsul(g, (x, yy, 0), (x*.88+q, y, 0), .16))
    return {'metal': (m, g)}
def kavanoz():
    g = G(10, -12, 15, 10, .25); d = np.abs(smin(silindir_y(g, (0, 0, 0), 8.2, 9, 1.5), silindir_y(g, (0, 9.6, 0), 6, 1.4, .3), 1))-.3; m = en(silindir_y(g, (0, 12, 0), 6.8, 1.2, .3), silindir_y(g, (0, -9.6, 0), 8.6, .7))
    b = elipsoit(g, (0, 0, 0), (5, 4.4, 5.6)); b = b-.5*np.abs(np.sin(g.X*1.1+np.sin(g.Y*1.2+g.Z)))*np.sign(np.abs(g.X)-.3)
    return {'cam': (d, g), 'metal': (m, g), 'beyin': (b, g)}
HEPSI = {'boyun': boyun, 'kese': kese, 'kafes': kafes, 'saat': saat, 'dolap': dolap, 'mum': mum, 'kazan': kazan, 'porselen': porselen, 'boru': boru_bas, 'ampul': ampul,
         'caydanlik': caydanlik, 'kilit': kilit, 'maske': maske, 'fanus': fanus, 'kasa': kasa, 'terazi': terazi, 'kavanoz': kavanoz}

def ciger():
    """Atölyenin tavanındaki dev ciğer. Birim: metre, merkez orijin."""
    g = Izgara((-2.1, -2.2, -1.2), (2.1, 2.4, 1.2), .05); d = None
    for s in (-1, 1):
        q = smin(elipsoit(g, (s*.95, -.35, 0), (.78, 1.55, .72)), elipsoit(g, (s*.75, .55, 0), (.55, .95, .55)), .4); q = smax(q, -kapsul(g, (s*2.0, .5, .9), (s*.3, -.7, .75), .05), .08); q = smax(q, -kapsul(g, (s*1.9, -.5, .8), (s*.4, -1.2, .75), .05), .08)
        q = q-.03*np.sin(g.X*9+2*np.sin(g.Y*5))*np.sin(g.Y*8+g.Z*6); d = q if d is None else np.minimum(d, q)
    b = kapsul(g, (0, 2.4, 0), (0, .9, 0), .2)-.03*np.sin(g.Y*40)
    for s in (-1, 1): b = smin(b, kapsul(g, (0, .95, 0), (s*.6, .35, 0), .17, .12), .1)
    return {'ciger': (d, g), 'lastik': (b, g)}
