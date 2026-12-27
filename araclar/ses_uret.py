"""Oyunun bütün müzik ve efektlerini sıfırdan sentezler. Kullanım: python araclar/ses_uret.py [ad ...]"""
import sys, os, wave
import numpy as np
from multiprocessing import Pool
from scipy.signal import fftconvolve, butter, sosfilt

SR = 32000
KOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'sesler')
NOTA = {n: i for i, n in enumerate(['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'])}
def hz(n): return 440*2**((NOTA[n[:-1]]+12*(int(n[-1])+1)-69)/12)
def t_(d): return np.arange(int(d*SR))/SR
def suz(x, f, tip='low', o=2): return sosfilt(butter(o, np.array(f)/(SR/2), tip, output='sos'), x)
def zarf(n, a, r):
    e = np.ones(n); a, r = min(int(a*SR), n), min(int(r*SR), n)
    if a: e[:a] = np.linspace(0, 1, a)
    if r: e[-r:] *= np.linspace(1, 0, r)**1.5
    return e

# --- çalgılar
def kutu(f, d=2.2, r=None, bozuk=0.):
    t = t_(d); r = r or np.random.default_rng(int(f))
    f = f*(1+bozuk*r.normal()*.012)
    y = np.sin(2*np.pi*f*t)*np.exp(-t*2.2)+.45*np.sin(2*np.pi*f*2.76*t)*np.exp(-t*5)+.25*np.sin(2*np.pi*f*5.4*t)*np.exp(-t*11)
    k = r.normal(size=len(t))*np.exp(-t*220)*.12
    return (y+suz(k, 3000, 'high'))*zarf(len(t), .001, .05)
def piyano(f, d=2.5, sert=1., bozuk=0.):
    t = t_(d); y = 0
    for ak in (-1, 1):
        for n in range(1, 9):
            fn = f*n*np.sqrt(1+.0004*n*n)*(1+ak*(.0006+bozuk*.004))
            if fn < SR/2.2: y = y+np.sin(2*np.pi*fn*t+n)*np.exp(-t*(.9+.55*n))/n**(1.5-.3*sert)
    return y*.5*zarf(len(t), .003, .08)
def yay(f, d, a=.8, r=1.2, parlak=1., tit=.004):
    t = t_(d); y = 0
    for i, de in enumerate((-.004, .0, .0045)):
        fz = 2*np.pi*np.cumsum(f*(1+de+tit*np.sin(2*np.pi*(4.6+i*.35)*t+i)))/SR
        for n in range(1, 10):
            if f*n < SR/2.2: y = y+np.sin(n*fz+i*2)/n**(1.9-.35*parlak)
    return y*.3*zarf(len(t), a, r)
def tuba(f, d=.55):
    t = t_(d); y = sum(np.sin(2*np.pi*f*n*t*(1+.002*np.sin(2*np.pi*5*t)))*np.exp(-n*.45)*(1-np.exp(-t*(60/n))) for n in range(1, 8))
    return y*zarf(len(t), .015, .18)*np.exp(-t*1.6)
def boru(f, d, a=.15, r=.4):   # yorgun trompet / klarnet
    t = t_(d); v = 1+.006*np.sin(2*np.pi*5.2*t)*np.clip(t*2, 0, 1)
    fz = 2*np.pi*np.cumsum(f*v)/SR
    return sum(np.sin(n*fz)*w for n, w in ((1, 1), (2, .25), (3, .6), (4, .12), (5, .3), (7, .12)))*.5*zarf(len(t), a, r)
def alt(f, d): t = t_(d); return np.tanh(1.6*np.sin(2*np.pi*f*t)+.3*np.sin(4*np.pi*f*t))*zarf(len(t), .02, .1)*.7
def gurultu(d, r): return r.normal(size=int(d*SR))
def vurus(f0=95, f1=38, d=.5): t = t_(d); return np.sin(2*np.pi*(f1*t+(f0-f1)/18*(1-np.exp(-18*t))))*np.exp(-t*7)
def tik(d=.06, f=3500, r=None): r = r or np.random.default_rng(1); return suz(gurultu(d, r), f, 'high')*np.exp(-t_(d)*70)
def metal(f, d=1.2, r=None):
    t = t_(d); return sum(np.sin(2*np.pi*f*k*t)*np.exp(-t*(3+k)) for k in (1, 1.48, 2.09, 2.56, 3.39, 4.1))*.3

# --- miks
class Parca:
    def __init__(s, sure, dongu=True):
        s.n = int(sure*SR); s.x = np.zeros((s.n+SR*8, 2)); s.dongu = dongu; s.r = np.random.default_rng(11)
    def ekle(s, y, t, g=1., p=0.):
        i = int(t*SR)
        if i >= len(s.x): return
        y = y[:len(s.x)-i]; a = (p+1)*np.pi/4
        s.x[i:i+len(y), 0] += y*g*np.cos(a); s.x[i:i+len(y), 1] += y*g*np.sin(a)
    def yanki(s, sure=2.8, miktar=.3, koyu=2600):
        r = np.random.default_rng(5); t = t_(sure)
        for k in (0, 1):
            h = suz(r.normal(size=len(t))*np.exp(-t*6.9/sure), koyu); h[:int(.012*SR)] = 0; h /= np.sqrt((h**2).sum())
            s.x[:, k] = s.x[:, k]*(1-miktar*.4)+fftconvolve(s.x[:, k], h)[:len(s.x)]*miktar
    def plak(s, g=.012, dal=.0016):   # yıpranmış plak: hız dalgası, cızırtı
        n = len(s.x); t = np.arange(n)/SR
        k = np.arange(n)+dal*SR*np.sin(2*np.pi*.55*t)*(.6+.4*np.sin(2*np.pi*.13*t))
        for c in (0, 1): s.x[:, c] = np.interp(k, np.arange(n), s.x[:, c])
        c = (s.r.random(n) > .99985)*s.r.normal(size=n)*4+s.r.normal(size=n)*.15
        s.x += (suz(c, [500, 6000], 'band')*g)[:, None]
    def bitir(s, tepe=.8):
        y = s.x[:s.n].copy()
        if s.dongu: k = min(len(s.x)-s.n, s.n); y[:k] += s.x[s.n:s.n+k]
        else: y[-SR//2:] *= np.linspace(1, 0, SR//2)[:, None]
        y -= y.mean(0); y = np.tanh(y/np.percentile(np.abs(y), 99.7)*.85); return y/np.abs(y).max()*tepe
def yaz(yol, y):
    y = np.atleast_2d(y.T).T if y.ndim == 1 else y
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    with wave.open(yol, 'wb') as f:
        f.setnchannels(y.shape[1]); f.setsampwidth(2); f.setframerate(SR); f.writeframes((np.clip(y, -1, 1)*32000).astype('<i2').tobytes())

# Sema'nın ninnisi (bu oyun için yazıldı): 3/4, la minör. (nota, vuruş)
NINNI = [('A4', 1), ('C5', 1), ('B4', 1), ('A4', 1), ('E4', 2), ('A4', 1), ('C5', 1), ('D5', 1), ('E5', 3),
         ('F5', 1), ('E5', 1), ('D5', 1), ('C5', 1), ('B4', 1), ('A4', 1), ('B4', 1), ('G#4', 1), ('E4', 1), ('A4', 3)]
AKOR = [('A2', 'E3', 'C4'), ('A2', 'E3', 'C4'), ('F2', 'C4', 'A3'), ('C3', 'G3', 'E4'), ('D3', 'A3', 'F4'), ('A2', 'E3', 'C4'), ('E2', 'B3', 'G#3'), ('A2', 'E3', 'C4')]
MAJOR = [('C3', 'G3', 'E4'), ('A2', 'E3', 'C4'), ('F2', 'C4', 'A3'), ('G2', 'D4', 'B3'), ('F2', 'C4', 'A3'), ('C3', 'G3', 'E4'), ('G2', 'D4', 'B3'), ('C3', 'G3', 'E4')]
def ninni(p, t0, v, cal, g, okt=1., pan=0., bozuk=0., eksik=0.):
    t = t0
    for n, b in NINNI:
        if p.r.random() >= eksik: p.ekle(cal(hz(n)*okt*(1+bozuk*p.r.normal()*.01), min(b*v*1.6+.8, 4)), t+p.r.normal()*.012*(1+bozuk*3), g, pan)
        t += b*v
    return t

# --- müzikler
def m_menu():
    v = .74; p = Parca(v*3*32)
    for tur in range(4):
        for i, (b, a, c) in enumerate(AKOR):
            t = (tur*8+i)*3*v
            p.ekle(tuba(hz(b)/1, .7), t, .5, -.2)
            if tur != 2 or i % 2:
                for k in (1, 2): p.ekle(piyano(hz(a), 1, .3, 1), t+k*v, .16, .3); p.ekle(piyano(hz(c), 1, .3, 1), t+k*v+.02, .14, .35)
            p.ekle(yay(hz(a)/2, 3*v+1, 1, 1, .3), t, .13)
        if tur in (0, 3): ninni(p, tur*24*v, v, lambda f, d: kutu(f, d, p.r, .5), .34, 2, .15, .5, .12)
        if tur in (1, 2): ninni(p, tur*24*v, v, lambda f, d: boru(f, d*.7), .15, .5 if tur == 2 else 1, -.3, .5)
    p.yanki(3.2, .42, 2200); p.plak(.03, .0022); return p
def m_buro():
    v = .86; p = Parca(v*3*24)
    bas = ['A1', 'A1', 'F1', 'E1', 'D2', 'A1', 'E1', 'A1']
    for tur in range(3):
        for i in range(8):
            t = (tur*8+i)*3*v
            p.ekle(piyano(hz(bas[i])*2, 3, .2, 1), t, .42, -.3)
            for k, n in enumerate(AKOR[i][1:]): p.ekle(piyano(hz(n), 3.2, .1, 1.4), t+v*(1+k)+p.r.normal()*.03, .15, .2)
            p.ekle(yay(hz(AKOR[i][1])/2, 3*v+2, 1.5, 1.8, .2), t, .09, .4)
            if i % 4 == 3: p.ekle(tik(.05, 2500, p.r), t+2*v, .1, .7)
        if tur == 1:
            for t, n, d in ((0, 'E4', 2.4), (3, 'D#4', 1.4), (5, 'E4', 3), (9, 'C4', 2), (12, 'B3', 3.6), (16, 'A3', 1.4), (18, 'G#3', 3.6), (21, 'A3', 3)): p.ekle(boru(hz(n), d*v, .2, .8), (24+t)*v, .11, -.4)
    p.yanki(3.5, .4, 1800); p.plak(.035, .0018); return p
def m_ev():
    p = Parca(64)
    for t, n, d in ((0, 'A1', 18), (15, 'F1', 18), (31, 'D1', 18), (47, 'E1', 18)): p.ekle(yay(hz(n), d, 4, 5, .1), t, .5, -.2); p.ekle(yay(hz(n)*1.5, d, 6, 6, .1), t, .16, .4)
    t = 2.
    for i, (n, b) in enumerate(NINNI):      # ninni parçalanmış, aralar açılmış
        p.ekle(kutu(hz(n)*2, 3, p.r, .9), t, .24, .3*np.sin(i)); t += b*1.05+(2.4 if i in (4, 8, 14) else .2)
    for t in (11, 23, 37.5, 52): p.ekle(piyano(hz('A2')*(1.06 if t > 30 else 1), 5, .1, 2), t, .22, -.5)
    for i in range(60): p.ekle(tik(.04, 2800, p.r), i*64/60, .06 if i % 2 else .09, .6)
    p.yanki(5, .55, 1700); return p
def m_pansiyon():
    v = .62; p = Parca(v*3*32)               # yan odadan gelen yorgun vals; plağı kimse değiştirmemiş
    ak = [('D2', 'A3', 'F4'), ('D2', 'A3', 'F4'), ('G2', 'A#3', 'D4'), ('A2', 'G3', 'C#4'), ('A#1', 'F3', 'D4'), ('F2', 'A3', 'C4'), ('G2', 'A#3', 'E4'), ('A2', 'G3', 'C#4')]
    ez = [('D4', 2), ('F4', 1), ('E4', 3), ('D4', 1), ('A#3', 1), ('G3', 1), ('A3', 3), ('F4', 2), ('G4', 1), ('A4', 3), ('G4', 1), ('E4', 1), ('C#4', 1), ('D4', 3)]
    for i in range(32):
        t = i*3*v; a = ak[i % 8]
        p.ekle(tuba(hz(a[0]), .8), t, .42, -.2); p.ekle(piyano(hz(a[0]), 2.4, .2, 1), t, .22, -.3)
        for k in (1, 2):
            for n in a[1:]: p.ekle(piyano(hz(n), .8, .2, 1.2), t+k*v+p.r.normal()*.012, .13, .25)
        p.ekle(yay(hz(a[1])/2, 3*v+1.4, 1.2, 1.4, .3), t, .07, .4)
    for bas, okt, cal, g in ((0, 1, lambda f, d: boru(f, d*.85, .06, .3), .17), (8, .5, lambda f, d: yay(f, d+.4, .2, .5, .8), .22), (24, 1, lambda f, d: kutu(f*2, d+1.5, p.r, .8), .2)):
        t = bas*3*v
        for n, b in ez: p.ekle(cal(hz(n)*okt, b*v), t+abs(p.r.normal())*.015, g, -.25); t += b*v
    p.yanki(2.6, .34, 2100); p.plak(.04, .003); return p
def m_atolye():
    v = .25; p = Parca(v*5*48)               # 5/8 makine ritmi
    for i in range(48):
        t = i*5*v
        p.ekle(vurus(), t, .75); p.ekle(vurus(70, 45, .3), t+3*v, .4)
        for k in range(10): p.ekle(tik(.035, 4500, p.r), t+k*v/2, .10+.09*(k in (0, 6)), .5*np.sin(k))
        p.ekle(metal(210+(i % 4 == 3)*35, .6), t+3*v, .10, -.6)
        b = ['A1', 'A1', 'A#1', 'A1', 'G1', 'G1', 'G#1', 'E1'][(i//2) % 8]
        for k in (0, 2, 3): p.ekle(alt(hz(b), v*.9), t+k*v, .30)
        if i % 8 == 0 and i >= 8:
            for n, g in (('A2', .20), ('D#3', .16), ('A3', .10)): p.ekle(yay(hz(n), 8*5*v, 3, 4, .6), t, g, .3)
        if 16 <= i < 40 and i % 4 == 0:
            for k, n in enumerate((['A4', 'C5', 'B4', 'G#4'], ['A4', 'D#4', 'E4', 'A3'])[(i//4) % 2]): p.ekle(boru(hz(n)/2, .5, .02, .2), t+k*5*v*.75, .15, -.3)
    p.yanki(2, .28, 2600); return p
def m_klinik():
    v = .27; p = Parca(v*8*24)               # çürümüş bekleme salonu bossanovası
    ak = [('D3', 'F3', 'A3', 'C4'), ('G2', 'F3', 'B3', 'D4'), ('C3', 'E3', 'G3', 'B3'), ('A2', 'E3', 'G3', 'C#4'), ('D3', 'F3', 'G#3', 'C4'), ('C#3', 'F3', 'G3', 'B3'), ('C3', 'D#3', 'G3', 'A3'), ('B2', 'D#3', 'F3', 'A3')]
    for i in range(24):
        t = i*8*v; a = ak[i % 8]
        for k in (0, 3, 4, 7): p.ekle(alt(hz(a[0])/2*(1 if k in (0, 7) else 1.5), v*1.3), t+k*v, .22)
        for k in (0, 2, 5, 7) if i % 2 == 0 else (1, 3, 6):
            for n in a[1:]: p.ekle(piyano(hz(n)*(1+.006*np.sin(i)), .5, .1, 2), t+k*v, .11, .3)
        for k in range(8): p.ekle(tik(.03, 6000, p.r), t+k*v, .05, .6)
        for k in ((3, 6) if i % 2 else (2, 5)): p.ekle(metal(900, .08), t+k*v, .09, -.6)
        if i >= 8:
            m = ['A4', 'F4', 'E4', 'D4', 'B3', 'E4', 'C#4', 'G4'] ; p.ekle(kutu(hz(m[(i*3) % 8])*(1+.02*(i % 5 == 4)), 2, p.r, 1.5), t+v, .17, -.2); p.ekle(kutu(hz(m[(i*5+2) % 8]), 2, p.r, 1.5), t+4*v, .15, .3)
    for t, n in ((0, 'D2'), (17, 'C#2'), (34, 'D2')): p.ekle(yay(hz(n), 19, 5, 5, .2), t, .28)
    p.yanki(4, .4, 1900); p.plak(.03, .004); return p
def m_gece():
    p = Parca(60)
    for t, n, g in ((0, 'A0', .7), (0, 'A1', .4), (20, 'A#1', .3), (38, 'G#1', .3)): p.ekle(yay(hz(n), 24 if t else 62, 6, 6, .5), t, g)
    for i in range(48):
        t = i*1.25; p.ekle(vurus(60, 34, .4), t, .55); p.ekle(vurus(55, 32, .35), t+.28, .32)
    for t, n in ((8, 'D#5'), (21, 'E5'), (35, 'D#5'), (47, 'A#4')): p.ekle(yay(hz(n), 9, 4, 5, .3, .012), t, .05, .6*np.sin(t))
    for t in (14, 29, 44): p.ekle(metal(58, 6), t, .3, -.4)
    p.yanki(6, .5, 1500); return p
def m_son():
    v = .98; p = Parca(v*3*18, False)
    for i in range(16):
        b, a, c = AKOR[i % 8] if i < 8 else (MAJOR[i % 8] if i < 14 else AKOR[i % 8]); t = i*3*v
        p.ekle(piyano(hz(b), 4, .1, .6), t, .35, -.3); p.ekle(yay(hz(a), 3*v+2, 1.4, 2, .5), t, .13, .3); p.ekle(yay(hz(c), 3*v+2, 1.8, 2, .4), t, .10, -.3)
        p.ekle(yay(hz(b), 3*v+1.5, 1, 1.5, .3), t, .17)
    ninni(p, 0, v, lambda f, d: kutu(f, d, p.r, .3), .3, 2); ninni(p, 24*v, v, lambda f, d: yay(f, d, .3, .8, .8), .2, 1)
    p.yanki(4.5, .45, 2400); return p
def m_acilis():
    """168 saniyelik açılış müziği; zamanlar veri/acilis.json ile aynı."""
    p = Parca(172, False); r = p.r
    p.ekle(suz(gurultu(16, r), 160)*zarf(16*SR, 5, 6), 0, 2.2); p.ekle(yay(hz('A0'), 20, 8, 6, .2), 2, .4)
    # 13-36: zehirli gök
    for n, g, q in (('A1', .5, 0), ('D#2', .34, -.4), ('E2', .25, .5), ('A#2', .16, .2)): p.ekle(yay(hz(n), 25, 6, 6, .6), 12, g, q)
    for t in (14, 19.5, 25, 30.5): p.ekle(vurus(70, 28, 1.6), t, .9); p.ekle(metal(49, 5), t, .35, .3)
    for t, n in ((17, 'A3'), (22, 'C4'), (27, 'B3'), (31, 'E3')): p.ekle(boru(hz(n)/2, 4, 1, 2), t, .20, -.3)
    # 36-62: umut valsi
    v = .56; t0 = 36.5
    for i in range(16):
        b, a, c = MAJOR[i % 8]; t = t0+i*3*v; g = min(1, .35+i*.07)
        p.ekle(yay(hz(b), 3*v+1, .5, 1, .5), t, .30*g); p.ekle(yay(hz(a)*2, 3*v+1, .7, 1, .8), t, .16*g, .4); p.ekle(yay(hz(c)*2, 3*v+1, .7, 1, .9), t, .15*g, -.4)
        p.ekle(tuba(hz(b), .6), t, .3*g)
        for k in (1, 2): p.ekle(piyano(hz(a)*2, 1), t+k*v, .15*g, .3)
    umut = [('E5', 2), ('G5', 1), ('C6', 2), ('B5', 1), ('A5', 2), ('C6', 1), ('B5', 3), ('A5', 1), ('G5', 1), ('F5', 1), ('E5', 2), ('G5', 1), ('D5', 3), ('E5', 3)]
    for tur in (0, 1):
        t = t0+tur*24*v
        for n, b in umut: p.ekle(kutu(hz(n), 2.2, r), t, .2, .2); (p.ekle(yay(hz(n), b*v+.5, .15, .5, 1), t, .14, -.1) if tur else None); t += b*v
    p.ekle(vurus(60, 24, 2.5), 48, 1.3)
    # 63-103: vals her turda çürür
    t = 63.5; tur = 0
    while t < 102:
        q = (t-63)/40; vv = .56*(1+.55*q)
        for i in range(8):
            if t > 103: break
            b, a, c = (MAJOR if tur == 0 else AKOR)[i]; ak = 1-.05*q*(1+np.sin(i*2))
            p.ekle(tuba(hz(b)*ak, .7), t, .42, -.2)
            for k in (1, 2): p.ekle(piyano(hz(a)*ak, 1.2, .3, 1+3*q), t+k*vv+r.normal()*.05*q, .17, .3); p.ekle(piyano(hz(c)*(2-ak), 1.2, .3, 1+3*q), t+k*vv, .14, .3)
            n = umut[(i*2+tur) % len(umut)][0]; p.ekle(kutu(hz(n)*ak*(1-.5*(q > .6)), 2.4, r, 1+4*q), t+vv*(i % 2), .22, .2)
            for k in range(3): p.ekle(tik(.04, 3000, r), t+k*vv, .06+.16*q, .7)
            t += 3*vv
        tur += 1
    p.ekle(yay(hz('A1'), 42, 14, 6, .5), 66, .38); p.ekle(yay(hz('A#1'), 24, 10, 6, .5), 82, .28, .4)
    # 104-124: gece
    for n, g in (('A0', .7), ('A1', .4), ('D#2', .25)): p.ekle(yay(hz(n), 21, 2, 4, .7), 104, g)
    for i in range(15): p.ekle(vurus(62, 32, .45), 105+i*1.2, .85); p.ekle(vurus(55, 30, .4), 105.28+i*1.2, .45)
    # 126-158: Deniz'in odası
    v = .92; ninni(p, 128, v, lambda f, d: kutu(f, d, r, .8), .26, 2, .1, .5, .08)
    for i in range(8): p.ekle(piyano(hz(AKOR[i][0]), 4, .1, 1), 128+i*3*v, .27, -.3); p.ekle(yay(hz(AKOR[i][1])/2, 3*v+2, 1.5, 2, .2), 128+i*3*v, .10, .3)
    # 163: başlık
    p.ekle(vurus(70, 22, 4), 163.2, 1.6); p.ekle(metal(41, 7), 163.2, .8); p.ekle(yay(hz('A1'), 8, .1, 6, .8), 163.2, .5)
    for k, n in enumerate(('A4', 'C5', 'B4', 'E4')): p.ekle(kutu(hz(n)*2, 3, r, .8), 165+k*.9, .25)
    p.yanki(3.4, .36, 2400)
    # 122 civarı boşluk: Leyla'nın yayını kesilir
    a, b = int(123.4*SR), int(126.5*SR); p.x[a:b] *= np.linspace(.35, .0, b-a)[:, None]
    return p

# --- efektler
def efektler(_):
    r = np.random.default_rng(3); E = {}
    def oda(y, s=.5, m=.25, k=2500):
        h = suz(r.normal(size=int(s*SR))*np.exp(-t_(s)*7/s), k); h /= np.sqrt((h**2).sum()); y = np.concatenate([y, np.zeros(int(s*SR))]); return y+m*fftconvolve(y, h)[:len(y)]
    def koy(L, *p):
        y = np.zeros(int(L*SR))
        for t, s, g in p: i = min(int(t*SR), len(y)); s = s[:len(y)-i]; y[i:i+len(s)] += s*g
        return y
    tok = lambda f=120, d=.16: np.sin(2*np.pi*f*t_(d)*(1-.3*t_(d)))*np.exp(-t_(d)*32)+suz(gurultu(d, r), 900)*np.exp(-t_(d)*60)*.9
    E['kapi_vur'] = oda(koy(1.3, (0, tok(), 1), (.27, tok(112), .8), (.56, tok(126), 1)), .8, .35, 1500)
    g = t_(.9); E['kapi_ac'] = oda(koy(1.5, (0, tik(.05, 1500, r), .8), (.12, np.sin(2*np.pi*np.cumsum(230+90*np.sin(5*g)+60*r.normal(size=len(g)).cumsum()/200)/SR)*np.sign(np.sin(2*np.pi*38*g))*zarf(len(g), .1, .3)*.25, 1), (1.05, tok(90), .8)), .5)
    for ad, f, k in (('tas', 1500, 34), ('ahsap', 520, 28), ('metal', 2400, 24)):
        for i in range(4):
            y = suz(gurultu(.16, r), f*(1+.12*i))*np.exp(-t_(.16)*k)+.8*np.sin(2*np.pi*(75+i*6+(60 if ad == 'ahsap' else 0))*t_(.16))*np.exp(-t_(.16)*38)
            if ad == 'metal': y = y+metal(260+i*22, .16)*.6
            E[f'adim_{ad}{i}'] = oda(y, .3, .18)*.6
    n = gurultu(.5, r); E['kagit'] = suz(n, 1800, 'high')*np.abs(suz(gurultu(.5, r), 24))*6*zarf(len(n), .02, .2)
    E['al'] = koy(.5, (0, tik(.05, 1200, r), .7), (.05, kutu(880, .4), .3), (.12, kutu(1318, .4), .3))
    E['ipucu'] = oda(koy(1.8, (0, kutu(hz('A5'), 1.5), .5), (.16, kutu(hz('C6'), 1.5), .5), (.34, kutu(hz('B5')*1.012, 1.5), .5)), 1.4, .4)
    E['tik'] = tik(.03, 2600, r)*.5; E['sec'] = koy(.15, (0, tik(.04, 1800, r), .8), (.03, tok(260, .08), .5))
    E['daktilo'] = koy(.08, (0, tik(.03, 3200, r), .7), (.004, tok(420, .05), .35))
    for ad, f in (('deniz', 105), ('ece', 520), ('kadir', 300), ('riza', 160), ('selim', 230), ('nur', 640), ('leyla', 440), ('fitil', 700), ('sevda', 380)):
        t = t_(.07); y = np.sin(2*np.pi*f*t+2*np.sin(2*np.pi*f*1.5*t)*np.exp(-t*50))*np.exp(-t*55)
        if ad in ('riza', 'selim', 'sevda'): y = y*.5+metal(f*4, .07)*.8
        E['ses_'+ad] = y*zarf(len(t), .002, .02)*.6
    t = t_(9); f = 180+360*np.sin(np.pi*np.clip(t/9, 0, 1))**.55; fz = 2*np.pi*np.cumsum(f)/SR
    E['siren'] = oda((np.tanh(2*np.sin(fz))+.6*np.sin(fz*1.495)+.3*np.sin(fz*.5))*zarf(len(t), .8, 1.8)*.5, 2.5, .8, 1700)
    y = np.zeros(8*SR)
    for i in range(2):
        for a, d, k in ((i*4+.1, 1.5, 1100), (i*4+1.9, 1.9, 650)):
            m = suz(gurultu(d, r), [k*.35, k*1.6], 'band')*np.sin(np.pi*t_(d)/d)**1.6; j = int(a*SR); y[j:j+len(m)] += m*(1 if k > 1000 else .8)
    E['nefes_dongu'] = y
    def dongu(y, k=.5): k = int(k*SR); a = np.linspace(0, 1, k); y = y.copy(); y[:k] = y[:k]*np.sqrt(a)+y[-k:]*np.sqrt(1-a); return y[:-k]
    t = t_(13); y = sum(suz(gurultu(13, r), [f*.8, f*1.25], 'band')*(.6+.4*np.sin(2*np.pi*t/q+q)) for f, q in ((180, 7), (420, 4.3), (900, 3.1))); E['ruzgar_dongu'] = dongu(y, 1.5)
    y = np.zeros(4*SR)
    for i in range(32): j = int(i*SR/8); k = koy(.12, (0, tik(.03, 2600, r), .7), (.045, tok(190, .06), .5)); y[j:j+len(k)] += k[:len(y)-j]*(.8+.2*(i % 4 == 0))
    E['dikis_dongu'] = y
    t = t_(4); E['vizilti_dongu'] = (np.sign(np.sin(2*np.pi*100*t))*.2+np.sin(2*np.pi*200*t)*.3+suz(gurultu(4, r), 5000, 'high')*.05)*.5
    y = np.zeros(6*SR)
    for a, d in ((.1, 2.5), (3., 2.8)): m = suz(gurultu(d, r), [90, 480], 'band')*np.sin(np.pi*t_(d)/d)**1.3; j = int(a*SR); y[j:j+len(m)] += m
    E['ciger_dongu'] = y
    E['saat_dongu'] = koy(2, (0, tik(.03, 2000, r), .8), (1, tik(.03, 1500, r), .7))
    E['cekmece'] = oda(koy(.8, (0, suz(gurultu(.4, r), [300, 2500], 'band')*np.linspace(.2, 1, int(.4*SR)), .5), (.4, tok(140), 1), (.41, metal(420, .3), .4)), .4)
    E['zil'] = oda(koy(1.5, (0, metal(1180, 1.4), .8)), .6); E['telefon'] = oda(koy(2.6, *[(i*.055+(1.0 if i > 11 else 0), metal(1450 if i % 2 else 1620, .12), .5) for i in range(24)]), .5)
    t = t_(2.6); E['cizirti'] = (suz(gurultu(2.6, r), [700, 7000], 'band')*(.4+.6*(suz(gurultu(2.6, r), 14) > 0))+.25*np.sign(np.sin(2*np.pi*(900-280*t)*t)))*zarf(len(t), .01, .3)*.5
    E['kubbe'] = oda(koy(4, (0, vurus(80, 22, 3), 1.2), (0, metal(62, 3.5), .7), (.02, suz(gurultu(2, r), 300)*np.exp(-t_(2)*3), 1)), 3, .8, 1200)
    E['sayac'] = koy(.3, (0, metal(1900, .1), .4), (.09, metal(2400, .2), .5)); E['catlak'] = oda(koy(.7, (0, tik(.05, 3500, r), 1), (.07, tik(.04, 4200, r), .7), (.2, tik(.06, 3000, r), .9)), .5, .3)
    E['kepenk'] = oda(koy(.5, (0, tok(170), .9), (.05, metal(330, .3), .35)), .5, .4); t = t_(3); E['surukle'] = suz(gurultu(3, r), [150, 900], 'band')*(.5+.5*np.sin(2*np.pi*.9*t))*zarf(len(t), .3, .6)
    E['sert'] = oda(koy(.7, (0, vurus(120, 45, .5), 1), (0, tok(80), 1)), .5, .4); E['muhur'] = oda(koy(.5, (0, tok(95, .2), 1.2), (.01, vurus(110, 60, .3), .8)), .4, .3); E['kibrit'] = suz(gurultu(.7, r), 2500, 'high')*np.exp(-t_(.7)*5)*(t_(.7)*12).clip(0, 1)
    E['corba'] = suz(gurultu(.6, r), [300, 1600], 'band')*np.sin(np.pi*t_(.6)/.6)
    E['kutu_ninni'] = None; p = Parca(11, False); ninni(p, .1, .42, lambda f, d: kutu(f, d, r, .7), .5, 2, 0, .6); p.yanki(1.5, .25)
    yaz(f'{KOK}/efekt/kutu_ninni.wav', p.bitir(.7)); del E['kutu_ninni']
    p = Parca(16, False); ninni(p, .2, .6, lambda f, d: suz(boru(f, d*.62, .08, .2), 1100)+.4*np.sin(2*np.pi*f*t_(d*.62))*zarf(int(d*.62*SR), .1, .2) if False else suz(boru(f, d*.62, .08, .2), 1100), .5, 1, 0, .4); p.yanki(1.2, .2)
    yaz(f'{KOK}/efekt/mirilti.wav', p.bitir(.6))
    for ad, y in E.items(): y = y-y.mean(); yaz(f'{KOK}/efekt/{ad}.wav', y/np.abs(y).max()*.8)
    return f'{len(E)+2} efekt'
def is_(ad):
    if ad == 'efekt': return efektler(0)
    y = globals()['m_'+ad]().bitir(); yaz(f'{KOK}/muzik/{ad}.wav', y); return f'{ad} {len(y)/SR:.0f}s'
if __name__ == '__main__':
    ad = sys.argv[1:] or ['acilis', 'efekt', 'menu', 'buro', 'ev', 'atolye', 'klinik', 'gece', 'son']
    with Pool(4) as h:
        for s in h.imap_unordered(is_, ad, chunksize=1): print(s, flush=True)
