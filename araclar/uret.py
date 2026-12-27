"""Karakter parçalarını üretir ve oyuna pişirir. Yalnızca değişenler yeniden yapılır.
Kullanım: python araclar/uret.py <godot konsol exe yolu>"""
import sys, os, time, hashlib, subprocess
from multiprocessing import Pool
from bas import *
import giysi, kafalar

BC = np.array([0, 1.685, .012], F); BO = .0106     # baş merkezi ve ölçeği (cm -> m)
ONB = os.path.join(os.environ.get('TEMP', '.'), 'ryn_onbellek')

def bas_bitir(m, renk):
    m['uv'] = m.get('uv', np.zeros((len(m['P']), 2), F))
    y = m['P'][:, 1]; t = yumusak(-17.5, -10.5, y)      # boyundan gövdeye geçiş
    k = giysi.K
    J = np.zeros((len(y), 4), int); W = np.zeros((len(y), 4), F)
    J[:, 0], J[:, 1], J[:, 2] = k['bas'], k['boyun'], k['gogus']
    alt = yumusak(-21, -16, y)
    W[:, 0] = t; W[:, 1] = (1-t)*alt; W[:, 2] = (1-t)*(1-alt)
    m['J'], m['W'] = J, W; m['renk'] = renk
    m['P'] = m['P']*BO+BC
    return m
def tek(m, tamami_bas=True):
    n = len(m['P']); r = np.stack([m['ao'], np.zeros(n), np.zeros(n), np.zeros(n)], 1)
    m = bas_bitir(m, r)
    if tamami_bas: m['W'][:] = 0; m['W'][:, 0] = 1
    return m

def is_yuz(ad):
    p = YUZLER[ad]; g = bas_izgara(); D = np.broadcast_to(yuz_sdf(g, p), g.n)
    m = yuzey(D, g); m = temizle(m, m['P'][:, 1] > -20.6)
    k, s, kz, iz = yuz_boya(m['P'], p)
    c = {f'yuz_{ad}': ('deri', bas_bitir(m, np.stack([m['ao']*k, s, kz, iz], 1)))}
    c[f'kas_{ad}'] = ('sac', tek(yuzey(np.broadcast_to(kas_sdf(g, D, p), g.n), g)))
    for t in ('kisa', 'biyik', 'keci', 'uzun'):
        B = sakal(g, D, t); m = yuzey(B, g)
        ic = map_coordinates(D, ((m['P']-g.lo)/g.h).T, order=1, mode='nearest') > -.12
        c[f'sakal_{t}_{ad}'] = ('sac', tek(temizle(m, ic)))
    return c
def is_sac(t):
    g, D = sac(t); m = yuzey(D, g)
    K = np.sqrt((m['P'][:, 0]/7.3)**2+((m['P'][:, 1]-3.3)/8.2)**2+((m['P'][:, 2]+1)/9.0)**2)
    return {f'sac_{t}': ('sac', tek(temizle(m, K > 1.0)))}
def is_diger(_):
    c = {'goz': ('goz', tek(goz_mesh()))}
    g, D = gozluk(); c['aksesuar_gozluk'] = ('metal', tek(yuzey(D, g)))
    c['eller'] = ('deri', giysi.eller())
    return c
def is_kafa(ad):
    c = {}
    if ad == 'ciger':
        for rol, (D, g) in kafalar.ciger().items():
            m = yuzey(np.broadcast_to(D, g.n), g); m['P'] = (m['P']-BC)/BO; c[f'esya_ciger__{rol}'] = (rol, tek(m))
        return c
    for rol, (D, g) in kafalar.HEPSI[ad]().items():
        m = yuzey(np.broadcast_to(D, g.n), g); m['uv'] = (m['P'][:, :2]/10).astype(F); c[f'kafa_{ad}__{rol}'] = (rol, tek(m, ad != 'boyun'))
    return c
def calis(i):
    """Kaynağı değişmeyen işi atlar; değişeni kendi GLB dosyasına yazar."""
    f, a = i; bu = os.path.dirname(os.path.abspath(__file__))
    dosya = {'giysi': ('giysi.py', 'heykel.py'), 'kafa': ('kafalar.py', 'heykel.py'), 'diger': ('bas.py', 'giysi.py', 'heykel.py')}.get(f, ('bas.py', 'heykel.py'))
    ozet = hashlib.md5(b''.join(open(os.path.join(bu, d), 'rb').read() for d in dosya)).hexdigest()
    glb = os.path.join(ONB, f'{f}_{a}.glb'); iz = glb+'.md5'
    if os.path.exists(glb) and os.path.exists(iz) and open(iz).read() == ozet: return None
    t = time.time(); par = {'yuz': is_yuz, 'sac': is_sac, 'kafa': is_kafa, 'diger': is_diger, 'giysi': giysi.uret}[f](a)
    glb_yaz(glb, giysi.KEMIKLER, par); open(iz, 'w').write(ozet)
    print(f, a, f'{time.time()-t:.1f}s', flush=True)
    return glb

if __name__ == '__main__':
    kok = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); godot = sys.argv[1]
    os.makedirs(ONB, exist_ok=True)
    isler = [('yuz', a) for a in YUZLER]+[('sac', a) for a in ('geriye', 'uzun_daginik', 'sifir', 'yandan', 'kivircik', 'topuz')]+[('giysi', a) for a in giysi.GIYSILER]+[('kafa', a) for a in [*kafalar.HEPSI, 'ciger']]+[('diger', '0')]
    with Pool(4) as p: yeni = [y for y in p.map(calis, isler, chunksize=1) if y]
    json.dump([dict(ad=a, ebeveyn=e, konum=[float(x) for x in k]) for a, e, k in giysi.KEMIKLER], open(os.path.join(kok, 'modeller', 'iskelet.json'), 'w'))
    gruplar = [g for g in (yeni[i::3] for i in range(3)) if g]
    sur = [subprocess.Popen([godot, '--headless', '--path', kok, '-s', 'res://betikler/arac/pisir.gd', '--', *g]) for g in gruplar]
    sys.exit(max([x.wait() for x in sur], default=0))
