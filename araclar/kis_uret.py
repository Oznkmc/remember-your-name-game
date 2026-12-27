"""Kış ve pansiyon sesleri: yağmur, soba, salon uğultusu, kar üstünde adım. Kullanım: python araclar/kis_uret.py"""
import glob, os, wave
import numpy as np
from ses_uret import SR, KOK, suz, t_, gurultu, metal, tik, zarf, yaz
r = np.random.default_rng(21)
def dongu(y, k=1.0): k = int(k*SR); a = np.linspace(0, 1, k); y = y.copy(); y[:k] = y[:k]*np.sqrt(a)+y[-k:]*np.sqrt(1-a); return y[:-k]
def serp(n, sure, yap):      # sonuna taşanı başa sarar, döngü kesilmez
    y = np.zeros(int(sure*SR))
    for _ in range(n): d = yap(); i = r.integers(len(y)); y[(i+np.arange(len(d))) % len(y)] += d
    return y
def damla(f): t = t_(.09); return np.sin(2*np.pi*(f+f*1.6*t)*t)*np.exp(-t*55)
E = {}
E['yagmur_dongu'] = dongu(suz(gurultu(11, r), [500, 5200], 'band')*.5+suz(gurultu(11, r), [150, 500], 'band')*.35)+serp(700, 10, lambda: damla(r.uniform(900, 2600))*r.uniform(.05, .4))
E['yagmur_ic_dongu'] = dongu(suz(gurultu(11, r), [120, 700], 'band')*.8)+serp(26, 10, lambda: damla(r.uniform(500, 1100))*r.uniform(.4, 1.2))
E['soba_dongu'] = dongu(suz(gurultu(9, r), [60, 260], 'band')*.8)+serp(46, 8, lambda: tik(.05, r.uniform(1200, 3500), r)*r.uniform(.2, 1.4))
hece = []
for f in glob.glob(f'{KOK}/mirilti/*.wav'):
    if not any(k in f for k in ('riza', 'sevda', 'leyla', 'ece')):
        w = wave.open(f); hece.append(np.frombuffer(w.readframes(w.getnframes()), '<i2')/32768)
y = np.zeros(14*SR)
for kisi in range(7):        # yedi kişi, cümle cümle, birbirini dinlemeden
    ses = [h for h in hece[(kisi*7) % len(hece):][:7]]; t = r.uniform(0, 3); g = r.uniform(.3, .8)
    while t < 13.4:
        for _ in range(r.integers(4, 11)):
            h = ses[r.integers(len(ses))]; i = int(t*SR); y[(i+np.arange(len(h))) % len(y)] += h*g; t += len(h)/SR*r.uniform(.8, 1.1)
        t += r.uniform(.6, 3.2)
kas = lambda: metal(r.uniform(1900, 3200), .22)*r.uniform(.04, .16)
E['salon_dongu'] = suz(y, 1300)*1.2+serp(16, 14, kas)
for i in range(4):
    n = gurultu(.26, r); E[f'adim_kar{i}'] = suz(n, [700, 4200], 'band')*(np.abs(suz(gurultu(.26, r), 60))*9)*zarf(len(n), .015, .14)
    E[f'adim_hali{i}'] = suz(gurultu(.15, r), 300)*np.exp(-t_(.15)*30)+.3*suz(gurultu(.15, r), [900, 2500], 'band')*np.exp(-t_(.15)*50)
    E[f'damla{i}'] = np.concatenate([damla(620+i*140), np.zeros(int(.2*SR))])+.0
E['bardak'] = metal(2350, .5)+np.roll(metal(2800, .5), int(.07*SR))*.6
for ad, y in E.items(): y = y-y.mean(); yaz(f'{KOK}/efekt/{ad}.wav', y/np.percentile(np.abs(y), 99.95)*.6)
print(len(E), 'ses')
