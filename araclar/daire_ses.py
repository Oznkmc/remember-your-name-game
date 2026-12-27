"""Gerçekçi dairenin eşya sesleri. Kullanım: python araclar/daire_ses.py"""
import numpy as np
from ses_uret import SR, KOK, suz, t_, gurultu, metal, tik, zarf, yaz
r = np.random.default_rng(77)
def dongu(y, k=.6): k = int(k*SR); a = np.linspace(0, 1, k); y = y.copy(); y[:k] = y[:k]*np.sqrt(a)+y[-k:]*np.sqrt(1-a); return y[:-k]
def kat(sure, *p):
    y = np.zeros(int(sure*SR))
    for z, d in p: i = int(z*SR); d = d[:max(0, len(y)-i)]; y[i:i+len(d)] += d
    return y
def carp(sure, f, s): t = t_(sure); return (np.sin(2*np.pi*f*t)*.8+suz(gurultu(sure, r), [f*2, f*9], 'band')*1.4)*np.exp(-t*s)
def yumusak(sure, ust, a, b): t = t_(sure); return suz(gurultu(sure, r), ust, 'band' if isinstance(ust, list) else 'low')*np.clip(t/a, 0, 1)*np.clip((sure-t)/b, 0, 1)
E = {}
cit = np.zeros(int(6*SR))
for _ in range(170): d = tik(.012, r.uniform(1500, 6000), r)*r.uniform(.05, 1)**3; i = r.integers(len(cit)); cit[(i+np.arange(len(d))) % len(cit)] += d
E['plak_dongu'] = (dongu(suz(gurultu(6.6, r), [900, 6000], 'band')*.05)+cit*.5, .22)
E['igne'] = (kat(.7, (.02, carp(.16, 95, 30)), (.10, suz(gurultu(.5, r), [700, 5000], 'band')*np.exp(-t_(.5)*11)*.5), (.16, tik(.02, 2600, r))), .4)
E['kurma'] = (kat(1.5, *[(i*.062+r.uniform(0, .008), tik(.03, r.uniform(1500, 2300), r)*r.uniform(.5, 1)) for i in range(22)])+yumusak(1.5, [200, 700], .1, .2)*.15, .35)
E['nefes_cek'] = (yumusak(1.7, [900, 3800], .5, .5)*(1+.3*np.sin(t_(1.7)*9)), .16)
E['nefes_ver'] = (yumusak(2.2, [250, 1900], .12, 1.7), .22)
E['kor_dongu'] = (sum(kat(3, *[(r.uniform(0, 2.9), tik(.008, r.uniform(2500, 7000), r)*r.uniform(.1, 1)) for _ in range(30)]) for _ in range(2)), .13)
E['su_dongu'] = (dongu(suz(gurultu(4.6, r), [400, 5200], 'band')*(.6+.25*suz(gurultu(4.6, r), 14)*12)+suz(gurultu(4.6, r), [120, 400], 'band')*.5), .3)
t = t_(3); E['hat_dongu'] = (np.sin(2*np.pi*425*t)*.7+np.sin(2*np.pi*850*t)*.08+suz(gurultu(3, r), [300, 3000], 'band')*.03, .14)
E['satirbasi'] = (kat(.8, *[(i*.017, tik(.012, 1900+r.uniform(-200, 200), r)*.45) for i in range(26)], (.46, carp(.2, 160, 28)*1.5)), .42)
E['can'] = (metal(2650, 1.1), .3)
E['tus'] = (kat(.12, (0, carp(.05, 210, 90)*.7), (.012, tik(.05, 2900, r)*1.2), (.018, carp(.06, 480, 80))), .45)
E['anahtar'] = (kat(.12, (0, tik(.03, 2100, r)), (.022, carp(.05, 330, 90)*.7)), .4)
E['yay'] = (kat(1.0, (0, yumusak(.5, [90, 700], .05, .4)), (.05, sum(np.sin(2*np.pi*(f+30*np.sin(t_(.7)*21))*t_(.7))*np.exp(-t_(.7)*(5+k)) for k, f in enumerate((310, 437, 622)))*.10)), .3)
E['raptiye'] = (kat(.2, (0, carp(.05, 260, 95)), (.004, tik(.02, 3300, r)*.5)), .35)
z = np.zeros(int(.5*SR))
for i in range(5): d = yumusak(.085, [2200, 6500], .02, .04); k = int((i*.09+r.uniform(0, .02))*SR); z[k:k+len(d)] += d[:len(z)-k]*r.uniform(.5, 1)
E['kalem'] = (z, .12)
E['menfez'] = (yumusak(.55, [160, 1500], .1, .3)+kat(.55, (.42, carp(.12, 120, 45)*.8)), .35)
t = t_(1.0); f = 2350+45*np.sign(np.sin(2*np.pi*24*t)); E['duduk'] = ((np.sin(2*np.pi*np.cumsum(f)/SR)+suz(gurultu(1.0, r), [1500, 5000], 'band')*.35)*np.clip(t/.03, 0, 1)*np.clip((1-t)/.12, 0, 1), .16)
E['bardak_koy'] = (metal(1450, .3)*.5+kat(.3, (0, carp(.08, 230, 60))), .3)
for ad, (y, k) in E.items(): y = y-y.mean(); yaz(f'{KOK}/efekt/{ad}.wav', y/np.percentile(np.abs(y), 99.9)*k)
print(len(E), 'ses')
