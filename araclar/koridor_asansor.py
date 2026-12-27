"""Asansörün yıpranmış yüzeyleri: duvar kaplaması, muşamba, pirinç levhalar, düğme yüzleri, ayna. Kullanım: python araclar/koridor_asansor.py"""
import glob
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
F = 'C:/Windows/Fonts/'; r = np.random.default_rng(36)
KY = (30, 21, 11)                                   # kazınmış yazıya dolan kir: bütün levhalarda ve düğmelerde aynı
def gur(w, h, n, m=None):
    return np.asarray(Image.fromarray((r.random((max(2, m or n*h//w), n))*255).astype('uint8')).resize((w, h), Image.BICUBIC), float)/255
def kaydet(a, ad): Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save(f'gorsel/{ad}.png')
def yumus(x, a, b): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def cizik(w, h, n, boy, acik=1.0, yatay=.5):
    im = Image.new('L', (w*2, h*2), 0); d = ImageDraw.Draw(im)
    for _ in range(n):
        x, y = r.random()*w*2, r.random()*h*2; t = r.normal(0, .5) if r.random() < yatay else r.random()*np.pi; u = r.random()**2*boy*2
        d.line((x, y, x+np.cos(t)*u, y+np.sin(t)*u), fill=int(60+r.random()*150), width=int(r.integers(1, 3)))
    return np.asarray(im.resize((w, h), Image.LANCZOS), float)/255*acik

# --- duvar kaplaması: 2.0 x 2.2 m; cilası atmış, el değen yerler kararmış, tekmelikte kir
W, H = 1280, 1408
o = Image.open(glob.glob('varliklar/polyhaven/wooden_panels/textures/*diff*')[0]).convert('RGB').resize((1344, 1344), Image.LANCZOS)
o = np.asarray(o, float); o = np.concatenate([o, o[:H-1344]], 0)[:H, :W]
L = o.mean(2, keepdims=True); a = (L*np.array([1.02, .86, .66])*.80+o*.20)*1.12+6
y, x = np.mgrid[0:H, 0:W]; m = 2.2*(1-y/H)                        # yerden yükseklik
n = .5*gur(W, H, 7)+.3*gur(W, H, 24)+.2*gur(W, H, 90)
asin = yumus(n+.17*np.exp(-((m-1.02)/.20)**2)+.12*np.exp(-((m-.30)/.22)**2), .60, .68)   # cila kalkmış, çıplak ahşap
a = a*(1-.62*asin[..., None])+(L*np.array([1.30, 1.02, .74])+np.array([34, 27, 19]))*.62*asin[..., None]
a *= (1-.42*yumus(gur(W, H, 9)+.45*np.exp(-((m-1.25)/.22)**2), .62, 1.05))[..., None]     # yağlı el izi karası
a *= (1-.55*yumus(.34-m+.10*gur(W, H, 30), 0, .34))[..., None]; a *= (1-.35*yumus(m+.12*gur(W, H, 12), 1.95, 2.35))[..., None]
ak = gur(W, H, 150, 3)*gur(W, H, 40, 5); a *= (1-.30*yumus(ak, .42, .70)*yumus(m, .1, 1.6))[..., None]                   # tavandan inen akıntı
a += (cizik(W, H, 420, 120)*yumus(1.5-m, 0, .8))[..., None]*np.array([74, 62, 48]); a -= (cizik(W, H, 120, 90))[..., None]*46
kaydet(a, 'asn_duvar')
Image.open(glob.glob('varliklar/polyhaven/wooden_panels/textures/*nor_gl*')[0]).convert('RGB').resize((1344, 1344), Image.LANCZOS).save(f'{(t := "gorsel/asn_duvar_n.png")}')
q = np.asarray(Image.open(t)); Image.fromarray(np.concatenate([q, q[:H-1344]], 0)[:H, :W]).save(t)

# --- muşamba: dama, kapıdan ortaya aşınmış yol, kopmuş köşe
W = H = 1024; y, x = np.mgrid[0:H, 0:W]; n = .5*gur(W, H, 6)+.3*gur(W, H, 22)+.2*gur(W, H, 100); N = 8; k = W//N
dama = ((x//k+y//k) % 2)[..., None]; a = np.where(dama, np.array([112, 101, 80]), np.array([44, 38, 34])).astype(float)
a *= (.80+.4*gur(W, H, 5))[..., None]; a *= (.93+.14*r.random((N, N))[y//k, x//k])[..., None]
yol = np.exp(-((x-W/2)/(W*.24))**2)*yumus(y/H, .15, .75); s = yumus(n*.62+yol*.52, .58, .84)
a = a*(1-.72*s[..., None])+np.array([92, 78, 60])*(.7+.5*gur(W, H, 60))[..., None]*.72*s[..., None]
der = np.minimum(np.minimum(x % k, k-x % k), np.minimum(y % k, k-y % k)); a *= (1-.55*np.clip(1-der/2.2, 0, 1))[..., None]
kop = yumus(gur(W, H, 18)+.5*np.clip(1-np.hypot(x-W*.93, y-H*.12)/210, 0, 1)*2, 1.0, 1.04)[..., None]; a = a*(1-kop)+np.array([34, 27, 21])*(.7+.6*gur(W, H, 120))[..., None]*kop
ken = np.minimum(np.minimum(x, W-x), y)/W; a *= (1-.6*np.clip(1-ken/.09, 0, 1))[..., None]; a += cizik(W, H, 260, 110)[..., None]*34
kaydet(a, 'asn_zemin')

# --- pirinç
def pirinc(ad, w, h, satir, delik=(), alt=None):
    f = np.asarray(Image.fromarray((r.random((h//3, w//150+2))*255).astype('uint8')).resize((w, h), Image.BICUBIC), float)/255
    yy, xx = np.mgrid[0:h, 0:w]; ken = np.minimum(np.minimum(xx, w-xx), np.minimum(yy, h-yy))/min(w, h)
    k = yumus(.5*gur(w, h, 5)+.3*gur(w, h, 16)+.2*gur(w, h, 60)+.26*np.clip(1-ken/.16, 0, 1), .40, .74)      # oksit
    for m, ft, b, x, y in satir:                                                                                        # yazıların üstü silinmiş: kir orada incedir
        k = k*(1-.72*np.exp(-((xx-x)/(len(m)*b*.36))**6-((yy-y)/(b*.95))**4))
    a = np.array([140, 112, 64])*(.80+.12*f+.20*gur(w, h, 4))[..., None]; a = a*(1-.74*k[..., None])+np.array([54, 41, 25])*.74*k[..., None]
    ys = yumus(gur(w, h, 11)+.22*np.clip(1-ken/.10, 0, 1), .84, .98)[..., None]*.55; a = a*(1-ys)+np.array([72, 92, 74])*ys                       # bakır yeşili
    for cx, cy, R in delik:                                                                                             # parmak değdikçe parlayan yer
        p = np.exp(-(np.hypot(xx-cx, yy-cy)/R)**4)[..., None]*.42; a = a*(1-p)+np.array([164, 134, 80])*p
    a += cizik(w, h, 150, 90)[..., None]*52; a -= cizik(w, h, 60, 60)[..., None]*40
    ya = Image.new('L', (w*2, h*2), 0); d = ImageDraw.Draw(ya)
    d.rectangle((26, 26, w*2-27, h*2-27), outline=210, width=6)
    for m, ft, b, x, y in satir: d.text((x*2, y*2), m, font=ImageFont.truetype(F+ft, b*2), fill=255, anchor='mm')
    for x, y in ((36, 36), (w-36, 36), (36, h-36), (w-36, h-36)): d.ellipse((x*2-21, y*2-21, x*2+21, y*2+21), outline=230, width=5); d.line((x*2-13, y*2-9, x*2+13, y*2+9), fill=255, width=6)
    ya = np.asarray(ya.resize((w, h), Image.LANCZOS), float)/255
    ya = ya*(1-.55*yumus(gur(w, h, 26), .66, .84)); isik = np.roll(np.roll(ya, 2, 0), 1, 1)                               # kazıma: dolgusu yer yer dökülmüş, alt kenarı parlar
    a += (np.clip(isik-ya, 0, 1)*46)[..., None]; a = a*(1-.92*ya[..., None])+np.array(KY)*.92*ya[..., None]
    if alt: a = alt(a)
    kaydet(a, ad)
pirinc('asn_pano', 480, 1040, [('KAT', 'georgiab.ttf', 54, 240, 74), ('İMDAT', 'georgiab.ttf', 46, 240, 978)], [(240, 176+i*170, 118) for i in range(5)])
pirinc('asn_sinir', 900, 560, [('TAŞIMA SINIRI', 'georgiab.ttf', 82, 450, 118), ('4 kişi   ·   300 kg', 'georgiab.ttf', 70, 450, 226), ('Dertler ayrıca tartılır.', 'georgiai.ttf', 58, 450, 338), ('Emanet Asansör İdaresi', 'georgia.ttf', 42, 450, 448)])
pirinc('asn_cagir', 240, 420, [('ÇAĞIR', 'georgiab.ttf', 40, 120, 96)], [(120, 260, 90)])
# kat göstergesi: aynı kir, aynı yazı
w, h = 800, 440; m = Image.new('L', (w, h), 0); d = ImageDraw.Draw(m); d.pieslice((10, 10, 790, 790), 180, 360, fill=255); d.rectangle((10, 398, 790, 430), fill=255)
ic = Image.new('L', (w, h), 0); ImageDraw.Draw(ic).pieslice((38, 38, 762, 762), 180, 360, fill=255); ic = np.asarray(ic, float)[..., None]/255; ic[398:] = 0
kir = yumus(.5*gur(w, h, 6)+.5*gur(w, h, 26), .42, .82)[..., None]; pr = np.array([128, 102, 58])*(.7+.4*gur(w, h, 20))[..., None]; kd = np.array([176, 160, 122])*(.84+.2*gur(w, h, 5))[..., None]
kd = kd*(1-.62*kir)+np.array([82, 62, 38])*.62*kir; a = pr*(1-ic)+kd*ic
ya = Image.new('L', (w*2, h*2), 0); d = ImageDraw.Draw(ya)
for i, c in enumerate('Z123'):
    t = np.pi*(1-(i+.5)/4); d.text((800+560*np.cos(t), 800-560*np.sin(t)), c, font=ImageFont.truetype(F+'georgiab.ttf', 184), fill=255, anchor='mm'); d.line((800+712*np.cos(t), 800-712*np.sin(t), 800+672*np.cos(t), 800-672*np.sin(t)), fill=255, width=15)
ya = (np.asarray(ya.resize((w, h), Image.LANCZOS), float)/255*(1-.5*yumus(gur(w, h, 30), .66, .86)))[..., None]; a = a*(1-.92*ya)+np.array(KY)*.92*ya; a -= cizik(w, h, 70, 70)[..., None]*34
Image.fromarray(np.dstack([np.clip(a, 0, 255), np.asarray(m)]).astype('uint8'), 'RGBA').save('gorsel/tabela_kat.png')

# --- düğme yüzleri: sararmış bakalit; rakam levhalarla aynı yazıdan kazınmış
def dugme(ad, harf, silik=0.0, bant=False, kirmizi=False):
    w = 256; yy, xx = np.mgrid[0:w, 0:w]; R = np.hypot(xx-128, yy-128)/126
    a = np.array([112, 30, 22] if kirmizi else [190, 170, 122])*(.82+.26*gur(w, w, 4))[..., None]
    k = yumus(.6*gur(w, w, 7)+.4*gur(w, w, 24)+.5*np.clip((R-.62)/.38, 0, 1), .52, 1.0)[..., None]; a = a*(1-.70*k)+np.array([58, 40, 22])*.70*k
    im = Image.new('L', (512, 512), 0); d = ImageDraw.Draw(im)                                                            # kılcal çatlaklar
    for _ in range(4):
        t = r.random()*6.28; p = np.array([256+240*np.cos(t), 256+240*np.sin(t)]); t += np.pi+r.normal(0, .5)
        for _ in range(int(r.integers(5, 12))):
            q = p+np.array([np.cos(t), np.sin(t)])*r.uniform(16, 38); d.line((*p, *q), fill=200, width=3); p = q; t += r.normal(0, .5)
    a = a*(1-.62*np.asarray(im.resize((w, w), Image.LANCZOS), float)[..., None]/255)
    if bant:                                                                                                          # rakamı kopmuş, yerine bant yapıştırılıp elle yazılmış
        b = Image.new('RGBA', (512, 512), (0, 0, 0, 0)); d = ImageDraw.Draw(b); d.polygon([(70, 142), (446, 122), (440, 376), (78, 392)], fill=(198, 184, 146, 255))
        for i in range(16): d.line((70+i*24, 130, 76+i*24, 388), fill=(176, 160, 120, 255), width=2)
        d.text((258, 258), harf, font=ImageFont.truetype(F+'Inkfree.ttf', 250), fill=(38, 34, 52, 255), anchor='mm', stroke_width=7, stroke_fill=(38, 34, 52, 255))
        b = np.asarray(b.rotate(4, Image.BICUBIC).resize((w, w), Image.LANCZOS), float); o = b[..., 3:]/255; a = a*(1-o)+b[..., :3]*(.80+.2*gur(w, w, 6))[..., None]*o
    elif harf:
        t = Image.new('L', (512, 512), 0); ft = ImageFont.truetype(F+'georgiab.ttf', 300); x0, y0, x1, y1 = ft.getbbox(harf); ImageDraw.Draw(t).text((256-(x0+x1)/2, 256-(y0+y1)/2), harf, font=ft, fill=255)
        t = np.asarray(t.resize((w, w), Image.LANCZOS), float)/255; il = np.roll(np.roll(t, 3, 0), 2, 1)
        g = t*(1-.5*yumus(gur(w, w, 14), .62, .82))*(1-silik*np.exp(-(R/.62)**2)); a += (np.clip(il-t, 0, 1)*40)[..., None]; a = a*(1-.92*g[..., None])+np.array(KY)*.92*g[..., None]
    a += cizik(w, w, 40, 50)[..., None]*36
    Image.fromarray(np.dstack([np.clip(a, 0, 255), np.where(R < 1, 255, 0)]).astype('uint8'), 'RGBA').save(f'gorsel/asn_d{ad}.png')
dugme(0, '3'); dugme(1, '2', bant=True); dugme(2, '1'); dugme(3, 'Z', silik=.68); dugme(4, '', kirmizi=True)

# --- sırı dökülmüş ayna
r = np.random.default_rng(5)
w, h = 600, 840; yy, xx = np.mgrid[0:h, 0:w]
g = lambda n: gur(w, h, n)
k = np.minimum(np.minimum(xx, w-xx)/w, np.minimum(yy, h-yy)/w); p = np.clip((.55*g(14)+.45*g(48)-.36-k*4.2)/.10, 0, 1); q = np.clip((g(60)-.97)/.02, 0, 1)
a = np.array([150, 146, 132])*(.72+.34*g(5))[..., None]; m = np.maximum(p, q*.8)[..., None]; a = a*(1-m)+np.array([26, 20, 15])*m
Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save('gorsel/asn_ayna.png')
