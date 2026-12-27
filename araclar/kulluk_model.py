"""Vintage Metal Ashtray (mattyu, CC BY 4.0) -> modeller/kulluk/kulluk.obj, izmarit.obj ve gorsel/kulluk_*.png
Kenarda sabit duran sigara çıkarılır (oyununki konur), metal donuklaştırılıp lekelenir, doku 1024'e iner.
Çalıştır: python araclar/kulluk_model.py"""
import io, json, struct, sys
from pathlib import Path
if len(sys.argv) > 1: sys.path.append(sys.argv[1])
import numpy as np
from PIL import Image, ImageFilter
KOK = Path(__file__).resolve().parent.parent
b = (KOK / "varliklar/indirilen/vintage_metal_ashtray.glb").read_bytes()
n = struct.unpack("<I", b[12:16])[0]
j = json.loads(b[20:20 + n]); g = b[28 + n:]

def oku(k):
    a = j["accessors"][k]; v = j["bufferViews"][a["bufferView"]]
    t = {5126: "f4", 5125: "u4", 5123: "u2"}[a["componentType"]]; c = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
    o = v.get("byteOffset", 0) + a.get("byteOffset", 0); st = v.get("byteStride", np.dtype(t).itemsize * c)
    return np.array([np.frombuffer(g, t, c, o + i * st) for i in range(a["count"])])

p = j["meshes"][0]["primitives"][0]
P, N, UV, I = oku(p["attributes"]["POSITION"]), oku(p["attributes"]["NORMAL"]), oku(p["attributes"]["TEXCOORD_0"]), oku(p["indices"]).reshape(-1, 3)
OLCEK = 0.00206042 * 1.06
yon = lambda v: np.stack([v[:, 0], v[:, 2], -v[:, 1]], 1)
P = yon(P) * OLCEK; N = yon(N)
_, inv = np.unique(np.round(P, 7), axis=0, return_inverse=True); inv = inv.ravel()
par = np.arange(inv.max() + 1)
def kok(x):
    while par[x] != x: par[x] = par[par[x]]; x = par[x]
    return x
for t in inv[I]:
    a = kok(t[0]); par[kok(t[1])] = a; par[kok(t[2])] = a
grup = np.array([kok(x) for x in inv])
parca = {u: P[grup == u] for u in np.unique(grup)}
sigara = [u for u, q in parca.items() if q[:, 2].max() > 0.080]
assert len(sigara) == 1, sigara

def yaz(ad, F, P, N):
    kul, ters = np.unique(F, return_inverse=True); ters = ters.reshape(-1, 3) + 1
    with open(KOK / "modeller/kulluk" / ad, "w") as f:
        for x in P[kul]: f.write("v %.6f %.6f %.6f\n" % tuple(x))
        for x in UV[kul]: f.write("vt %.5f %.5f\n" % (x[0], 1 - x[1]))
        for x in N[kul]: f.write("vn %.4f %.4f %.4f\n" % tuple(x))
        for t in ters: f.write("f " + " ".join("%d/%d/%d" % (q, q, q) for q in t) + "\n")
    print(ad, len(F), P[kul].min(0).round(4), P[kul].max(0).round(4))

yaz("kulluk.obj", I[~np.isin(grup[I[:, 0]], sigara)], P, N)
# tek izmarit: ortası sıfırda, boyu z ekseninde
u = min((x for x in parca if (grup[I[:, 0]] == x).sum() == 306), key=lambda x: parca[x][:, 1].max())
q = parca[u]; m = (q.min(0) + q.max(0)) / 2
_, _, V = np.linalg.svd(q - q.mean(0), full_matrices=False); R = np.stack([V[1], V[2], V[0]])
if np.linalg.det(R) < 0: R[0] *= -1
yaz("izmarit.obj", I[grup[I[:, 0]] == u], (P - m) @ R.T, N @ R.T)

def im(i):
    v = j["bufferViews"][j["images"][i]["bufferView"]]
    return Image.open(io.BytesIO(g[v.get("byteOffset", 0):][:v["byteLength"]])).convert("RGB").resize((1024, 1024), Image.LANCZOS)
renk, mr, nor = (np.asarray(im(i)).astype(float) for i in (0, 1, 3))
rng = np.random.default_rng(35)
# leke gövdenin üç boyutlu yerinden hesaplanır: dokunun ek yerinde iz kalmaz
yerler = np.full((1024, 1024, 3), np.nan)
for t in I:
    uv = UV[t] * 1024; a0 = np.floor(uv.min(0)).astype(int) - 2; a1 = np.ceil(uv.max(0)).astype(int) + 3
    a0 = np.clip(a0, 0, 1023); a1 = np.clip(a1, 1, 1024)
    if (a1 <= a0).any(): continue
    x, y = np.meshgrid(np.arange(a0[0], a1[0]) + 0.5, np.arange(a0[1], a1[1]) + 0.5)
    e1, e2 = uv[1] - uv[0], uv[2] - uv[0]; det = e1[0] * e2[1] - e1[1] * e2[0]
    if abs(det) < 1e-9: continue
    dx, dy = x - uv[0, 0], y - uv[0, 1]
    v = (dx * e2[1] - dy * e2[0]) / det; w = (dy * e1[0] - dx * e1[1]) / det
    pay = 2.0 / max(np.sqrt(abs(det)), 2.0)
    ic = (v >= -pay) & (w >= -pay) & (v + w <= 1 + pay)
    q2 = P[t[0]] + v[..., None] * (P[t[1]] - P[t[0]]) + w[..., None] * (P[t[2]] - P[t[0]])
    yerler[a0[1]:a1[1], a0[0]:a1[0]][ic] = q2[ic]
yerler = np.nan_to_num(yerler)
def bulut(*adimlar):
    s = np.zeros((1024, 1024))
    for ad2 in adimlar:
        kafes = rng.random((32, 32, 32)); c = yerler @ np.linalg.qr(rng.normal(size=(3, 3)))[0] / ad2 + 500.0; t0 = np.floor(c).astype(int); f = c - t0; f = f * f * (3 - 2 * f)
        for kx in (0, 1):
            for ky in (0, 1):
                for kz in (0, 1):
                    ag = np.abs(1 - kx - f[..., 0]) * np.abs(1 - ky - f[..., 1]) * np.abs(1 - kz - f[..., 2])
                    s += ag * kafes[(t0[..., 0] + kx) % 32, (t0[..., 1] + ky) % 32, (t0[..., 2] + kz) % 32]
    s /= len(adimlar); return np.clip((s - 0.5) * 2.0 + 0.5, 0, 1)
leke, ince = bulut(0.030, 0.017, 0.010, 0.006), bulut(0.0036, 0.0024, 0.0016, 0.0011)
is_ = np.clip((leke - 0.58) * 3, 0, 1) * (0.5 + 0.5 * ince)
metal = np.clip(mr[..., 2] / 200.0, 0, 1)
ton = (1.02 - 0.22 * leke - 0.34 * is_)[..., None] * np.array([0.93, 0.965, 1.0])
renk = renk * (1 - metal[..., None]) + renk * ton * metal[..., None]
kaba = mr[..., 1] * (1 - metal) + np.clip(mr[..., 1] + 42 + 60 * leke + 55 * is_ + 10 * ince, 0, 235) * metal
mr[..., 1] = kaba; mr[..., 2] *= 1 - 0.35 * is_
kum = rng.normal(size=(1024, 1024)) * metal # ince kumlama: düz geçişler basamaklanmasın
renk += 3.0 * kum[..., None]; mr[..., 1] += 6.0 * kum
for ad, a in (("renk", renk), ("orm", mr), ("nor", nor)):
    Image.fromarray(np.clip(a, 0, 255).astype("u1")).save(KOK / f"gorsel/kulluk_{ad}.png")
