"""Ağzı kapalı konuşma heceleri: sesler/mirilti/<kişi>_<n>.wav. Kullanım: python araclar/mirilti_uret.py"""
import os, wave, numpy as np
from scipy.signal import butter, sosfilt, lfilter
SR = 32000; N = 7
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'sesler', 'mirilti'); os.makedirs(K, exist_ok=True)
def suz(x, f, tip='low', o=2): return sosfilt(butter(o, np.array(f)/(SR/2), tip, output='sos'), x)
def rez(x, f, bw): r = np.exp(-np.pi*bw/SR); return lfilter([1-r], [1, -2*r*np.cos(2*np.pi*f/SR), r*r], x)
# temel frekans, genizin boyu, boğukluk (alçak geçiren), hışırtı, süre
KIM = {'deniz': (92, 1.0, 750, .10, .20), 'ece': (285, .72, 1500, .06, .15), 'kadir': (128, .95, 950, .12, .20), 'riza': (104, 1.0, 1000, .05, .13),
       'selim': (168, .85, 1500, .05, .14), 'nur': (208, .85, 1200, .02, .24), 'nuri': (84, 1.15, 700, .08, .20), 'fitil': (248, .75, 1500, .16, .13),
       'sevda': (186, .85, 1900, .06, .17), 'bekleyen': (112, 1.05, 700, .22, .27), 'leyla': (212, .85, 1500, .03, .21),
       'mukerrem': (196, .9, 1700, .04, .14), 'rauf': (118, 1.0, 1100, .16, .24), 'cevdet': (138, 1.1, 800, .10, .26), 'virjin': (178, .9, 1300, .05, .30), 'sukru': (98, 1.05, 600, .26, .34),
       'halil': (152, .9, 1300, .14, .15), 'muhsin': (106, .95, 1200, .14, .19), 'yolcu': (164, .95, 1000, .05, .16), 'hidir': (88, 1.1, 900, .18, .20), 'kapi': (122, 1.2, 480, .03, .18)}
for kim, (f0, boy, bog, his, sure) in KIM.items():
    r = np.random.default_rng(sum(map(ord, kim)))
    for i in range(N):
        d = sure*r.uniform(.8, 1.25); n = int(d*SR); t = np.arange(n)/SR; u = t/d
        egri = [(.96, 1.05), (1.06, .93), (1., .97), (.94, 1.08), (1.1, .98), (1.02, .88), (.98, 1.02)][i]
        if kim == 'nur': egri = (1, 1)   # süpürülmüş ses: hiç inip çıkmaz
        f = f0*np.interp(u, [0, .5, 1], [egri[0], (egri[0]+egri[1])/2*1.02, egri[1]])*(1+.012*np.sin(2*np.pi*5.5*t+i))
        faz = 2*np.pi*np.cumsum(f)/SR
        y = sum(np.sin(k*faz)/k**1.25 for k in range(1, 26) if f0*k < 6000)
        y = y+his*4*suz(r.normal(size=n), [300, 2600], 'band')
        a = r.uniform(.92, 1.1)/boy      # dudak kapalı: geniz tınısı, üst perdeler yutulur
        y = 1.0*rez(y, 255*a, 70)+.55*rez(y, 980*a, 160)+.22*rez(y, 2150*a, 260)
        y = suz(y, bog, 'low', 2)
        if kim == 'riza': y = y*(1+.5*np.sign(np.sin(2*np.pi*26*t))); y = y/np.abs(y).max(); y[:260] += .5*r.normal(size=260)*np.exp(-np.arange(260)/50)   # zemberek
        if kim == 'selim': y = rez(y, 520, 45)*1.; y = y/np.abs(y).max()+.05*suz(r.normal(size=n), 2500, 'high')*(u < .25)                                   # teneke çekmece
        if kim == 'nuri': y = y/np.abs(y).max()+.5*rez(y, 170, 25)*(1+.6*np.sin(2*np.pi*7*t))/np.abs(rez(y, 170, 25)).max()                                               # kazan
        if kim == 'nur': y = y/np.abs(y).max()+.10*np.sin(2*np.pi*1660*t)*np.exp(-t*24)                                                                       # porselen
        if kim == 'kadir': q = np.sin(2*np.pi*np.cumsum(2500+500*np.sin(2*np.pi*19*t))/SR)*np.exp(-((u-.75)/.12)**2); y = y/np.abs(y).max()+(.07*q if i in (2, 5) else 0)  # örtünün altındaki kuş
        if kim == 'mukerrem' and i in (1, 4): y = y/np.abs(y).max()+.12*np.sin(2*np.pi*2100*t)*np.exp(-t*18)                                              # kasanın zili
        if kim == 'ece': y = y/np.abs(y).max()+.05*suz(r.normal(size=n), [1800, 6000], 'band')*np.abs(np.sin(2*np.pi*11*t))                                    # kâğıt
        if kim in ('sevda', 'leyla', 'virjin'): y = np.tanh(2.2*suz(y/np.abs(y).max(), [380, 2300], 'band'))                                                             # tel ve hoparlör
        e = np.clip(u/.18, 0, 1)**.8*np.clip((1-u)/.38, 0, 1)**1.2
        y = .35*y+suz(y, 260, 'high', 1)   # küçük hoparlörde de duyulsun: düzey 250 Hz üstüne göre eşitlenir
        y = y*e; y = y/np.sqrt((suz(y, 250, 'high')**2).mean())*.085; y = .9*np.tanh(y/.9); y = np.clip(y, -.9, .9)
        w = wave.open(f'{K}/{kim}_{i}.wav', 'wb'); w.setparams((1, 2, SR, 0, 'NONE', '')); w.writeframes((y*32767).astype('<i2').tobytes()); w.close()
print(len(KIM)*N, 'hece')
