"""Dairenin çevresinden gelen sesler: komşular, borular, rüzgâr, sokak. Kullanım: python araclar/daire_hava_ses.py"""
import numpy as np
from scipy.signal import fftconvolve
from ses_uret import SR, KOK, suz, t_, gurultu, metal, tik, yaz
r = np.random.default_rng(4107)
def kat(sure, *p):
    y = np.zeros(int(sure*SR))
    for z, d in p: i = int(z*SR); d = d[:max(0, len(y)-i)]; y[i:i+len(d)] += d
    return y
def zrf(sure, a, b): t = t_(sure); return np.clip(t/a, 0, 1)**1.5*np.clip((sure-t)/b, 0, 1)**1.5
def tok(f, s, sure=.4): t = t_(sure); return np.sin(2*np.pi*f*t*(1+.25*np.exp(-t*40)))*np.exp(-t*s)+suz(gurultu(sure, r), [f*1.5, f*7], 'band')*np.exp(-t*s*1.5)*.9
def yanki(y, sure=1.2, k=.35, ust=1200): # duvarın ardı: kısa, boğuk kuyruk
    n = int(sure*SR); h = suz(r.normal(size=n), ust)*np.exp(-np.arange(n)/SR*6/sure); h /= np.sqrt((h**2).sum())
    return np.concatenate([y, np.zeros(n)])+np.append(fftconvolve(y, h), 0)*k
E = {}
# üst kat: topuk, sonra taban; duvardan yalnız pesi geçer
adim = []
z = .1
for i in range(9):
    g = r.uniform(.6, 1); adim += [(z, tok(62+r.uniform(-6, 6), 17)*g), (z+.09, tok(88, 26, .25)*g*.5)]
    if r.random() < .35: adim.append((z+.12, suz(np.sin(2*np.pi*np.cumsum(330+90*np.sin(t_(.35)*13))/SR)*np.sign(np.sin(2*np.pi*47*t_(.35))), [250, 1400], 'band')*zrf(.35, .08, .2)*.10))
    z += r.uniform(.56, .70)
E['ust_adim'] = (yanki(suz(kat(z+.3, *adim), 420), .7, .5, 500), .42)
# yan oda: bir adam öksürür; gırtlak tınısı ve gürültü
def oksur(s, g):
    t = t_(s); f = 125*np.exp(-t*1.6)+18; k = suz(np.sign(np.sin(2*np.pi*np.cumsum(f)/SR))*.5+gurultu(s, r)*1.1, [180, 1500], 'band')
    k = k+suz(k, [480, 760], 'band')*1.8; return k*(np.exp(-t*13)+.25*np.exp(-t*4))*np.clip(t/.008, 0, 1)*g
E['komsu_oksuruk'] = (yanki(suz(kat(2.6, (.05, oksur(.35, 1)), (.42, oksur(.3, .8)), (.72, oksur(.45, .9)), (1.6, oksur(.4, .5))), 620), .8, .45, 600), .30)
# boru: su çekici, uzaklaşan tıklar
E['boru'] = (yanki(kat(2.6, *[q for z, f, g in [(.05, 410, 1), (.30, 432, .7), (.47, 405, .85), (1.1, 520, .4), (1.32, 530, .3), (1.9, 640, .15)] for q in ((z, metal(f, .7)*.35*g), (z, tok(140, 30, .3)*g))]), 1.1, .5, 2200), .34)
# ahşap ve sac kendi kendine gerilir
def gicir(s, f0, f1):
    t = t_(s); f = np.linspace(f0, f1, len(t))*(1+.05*suz(r.normal(size=len(t)), 9)*30); dis = np.sign(np.sin(2*np.pi*np.cumsum(f)/SR))
    y = np.diff(dis, prepend=0)*.5; return (suz(y, [300, 900], 'band')+.7*suz(y, [1300, 2600], 'band'))*zrf(s, .15, .3)
E['gicirti'] = (kat(1.6, (.05, gicir(.8, 38, 62)), (.95, gicir(.45, 70, 48)*.6)), .22)
# rüzgâr pencerenin aralığından ıslık çalar
s = 7.0; t = t_(s); g = np.interp(t, [0, 1.6, 2.5, 3.6, 5, 7], [0, .7, 1, .55, .75, 0])
f = 340+190*g+14*np.sin(t*7); n = suz(gurultu(s, r), [160, 900], 'band'); isl = np.sin(2*np.pi*np.cumsum(f)/SR+suz(r.normal(size=len(t)), 30)*28)*suz(np.abs(gurultu(s, r)), 5)*2.2
E['ruzgar_esinti'] = ((n*.8*g+isl*g**2*.35+suz(gurultu(s, r), 110)*g*1.6), .30)
# limandan gemi düdüğü, kubbenin altında uzar
s = 4.2; t = t_(s); d = sum(np.sin(2*np.pi*fr*k*t+k)*(.8/k**1.3) for fr in (87, 110.5) for k in range(1, 7))*zrf(s, .5, .9)
E['vapur'] = (suz(yanki(suz(d, 520), 4.0, 1.6, 700), 600), .24)
# karda ağır bir araç: motor yaklaşır, uzaklaşır
s = 9.0; t = t_(s); u = np.exp(-((t-4.4)/1.9)**2); f = 31*(1+.10*np.tanh((4.4-t)*.9))
m = np.sign(np.sin(2*np.pi*np.cumsum(f)/SR)+.5*np.sin(np.pi*np.cumsum(f)/SR)+.2)
E['arac'] = ((suz(m, [45, 260], 'band')*1.1+suz(gurultu(s, r), [200, 1300], 'band')*.45*u)*u*zrf(s, .8, 1.0), .34)
# uzak gök gürültüsü
s = 7.5; t = t_(s); z = np.zeros(len(t))
for i in range(16): a = r.uniform(.05, 3.8); z += np.exp(-np.clip(t-a, 0, None)*r.uniform(1.4, 3.2))*(t > a)*np.clip((t-a)/.05, 0, 1)*r.uniform(.2, 1)*np.exp(-a*.45)
E['gok'] = (suz(gurultu(s, r), 95, o=2)*z*2.5+suz(gurultu(s, r), [95, 420], 'band')*z*.30*np.exp(-t*.5), .50)
E['gok'] = (E['gok'][0]*np.clip((s-t)/1.5, 0, 1), .5)
# elektrik düşer: trafo inler, röle atar
s = 1.8; t = t_(s); v = sum(np.sin(2*np.pi*50*k*t*(1-.02*np.clip(t, 0, .6)))*a for k, a in ((2, 1), (4, .6), (6, .5), (10, .25)))*zrf(s, .03, .9)
E['elektrik'] = (v*.4+kat(s, (0, tik(.04, 900, r)*1.3), (.03, tok(120, 50, .2)*.6), (1.0, tik(.03, 1300, r)*.7)), .22)
# sızıntı: emaye kovaya, içi suluysa
for i in range(3):
    t = t_(.7); f = r.uniform(620, 900); b = np.sin(2*np.pi*np.cumsum(f*(1+1.3*np.clip((t-.012)/.05, 0, 1)))/SR)*np.exp(-t*42)
    E[f'kova{i}'] = (b+kat(.7, (0, tik(.01, 2600, r)*.4), (0, metal(r.uniform(700, 860), .5)*.16)), .30)
E['kova_dok'] = (suz(gurultu(2.4, r), [250, 3800], 'band')*zrf(2.4, .15, .9)*(1+.5*np.sin(t_(2.4)*31+3*np.sin(t_(2.4)*7)))+kat(2.4, (2.1, metal(720, .3)*.5)), .30)
# nefes sayacı: küçük dişli, sonra damga gibi bir vuruş
E['sayac_nefes'] = (kat(.3, (0, tik(.02, 2400, r)*.5), (.05, tik(.02, 1900, r)*.6), (.10, tok(300, 80, .15)*.8), (.105, tik(.03, 1500, r))), .25)
E['kapi_uzak'] = (yanki(suz(kat(.8, (.05, tok(70, 14)*1.2), (.09, suz(gurultu(.3, r), [150, 900], 'band')*np.exp(-t_(.3)*22)), (.30, tik(.03, 900, r)*.3)), 700), 1.4, .7, 800), .40)
# eski buzdolabı: motorun uğultusu, mandalın şaklaması
t = t_(4); m = sum(np.sin(2*np.pi*f*t+i)*a for i, (f, a) in enumerate(((50, 1), (100, .8), (150, .3), (199.5, .35), (300, .12), (401, .06))))*(1+.10*np.sin(2*np.pi*.5*t)); E['buz_dongu'] = (m+suz(gurultu(4, r), [90, 700], 'band')*.12*np.sin(np.pi*t/4), .16)
E['buz_ac'] = (kat(.9, (0, tik(.05, 700, r)), (.02, tok(120, 34, .3)*.9), (.06, suz(gurultu(.6, r), [300, 2600], 'band')*zrf(.6, .04, .5)*.35), (.10, metal(980, .5)*.05), (.22, metal(1240, .4)*.04)), .32)
E['buz_kapa'] = (kat(.8, (.36, tok(78, 22, .4)*1.3), (.37, tik(.05, 620, r)), (.38, metal(980, .4)*.07), (.45, metal(1240, .3)*.05)), .36)
# kapak açılır, gaz kaçar; üç yudum; çiğneme
E['kapak'] = (kat(1.1, (.02, tik(.03, 2300, r)), (.03, metal(2650, .35)*.22), (.04, suz(gurultu(.9, r), [3200, 9000], 'band')*np.exp(-t_(.9)*6)*.55), (.62, metal(3400, .3)*.07), (.74, metal(3300, .2)*.04)), .26)
def yut(f): t = t_(.26); return np.sin(2*np.pi*np.cumsum(f*(1.7-.9*np.clip(t/.12, 0, 1)))/SR)*zrf(.26, .03, .16)+suz(gurultu(.26, r), [200, 900], 'band')*zrf(.26, .02, .2)*.35
E['yudum'] = (kat(2.0, (.05, yut(150)), (.62, yut(138)*.9), (1.20, yut(146)*.8), (1.55, suz(gurultu(.4, r), [500, 2200], 'band')*zrf(.4, .1, .25)*.18)), .24)
E['cigne'] = (kat(2.2, *[(.08+i*.36+r.uniform(-.03, .03), suz(gurultu(.2, r)*(r.random(int(.2*SR)) < .25), [350, 2400], 'band')*zrf(.2, .03, .14)*(1-.1*i)) for i in range(5)]), .16)
for ad, (y, k) in E.items():
    assert np.isfinite(y).all(), ad
    y = y-y.mean(); yaz(f'{KOK}/efekt/{ad}.wav', y/np.percentile(np.abs(y), 99.9)*k)
print(len(E), 'ses')
