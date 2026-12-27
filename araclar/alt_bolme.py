"""Catmull-Clark bölme (tek adım, doğrusal işlem olarak) ve dörtgen ağ normali."""
import numpy as np
def bol(F, T, n, nt):
    """Bölünmüş yüzler ve doğrusal işlem: yeni nokta = M @ eski."""
    from scipy.sparse import lil_matrix
    ke = {}; kf = {}
    for f, a in enumerate(F):
        for i in range(4): k = tuple(sorted((a[i], a[(i+1) % 4]))); ke.setdefault(k, len(ke)); kf.setdefault(k, []).append(f)
    N = n+len(ke)+len(F); M = lil_matrix((N, n)); fs = [[] for _ in range(n)]; es = [[] for _ in range(n)]
    for f, a in enumerate(F):
        for b in a: fs[b].append(f); M[n+len(ke)+f, b] = .25
    for k in ke: es[k[0]].append(k); es[k[1]].append(k)
    for k, i in ke.items():
        if len(kf[k]) == 2:
            for b in k: M[n+i, b] += .25
            for f in kf[k]:
                for b in F[f]: M[n+i, b] += .0625
        else:
            for b in k: M[n+i, b] = .5
    for b in range(n):
        kn = [k for k in es[b] if len(kf[k]) == 1]
        if kn:
            M[b, b] = .75
            for k in kn: M[b, k[0] if k[1] == b else k[1]] += .125
        else:
            m = len(fs[b]); M[b, b] += (m-3)/m
            for f in fs[b]:
                for c in F[f]: M[b, c] += .25/m/m
            for k in es[b]:
                for c in k: M[b, c] += 1/m/m
    # uv: köşe başına ayrı, düz bölme
    nf, nq = [], []
    for f, a in enumerate(F):
        for i in range(4):
            nf.append([a[i], n+ke[tuple(sorted((a[i], a[(i+1) % 4])))], n+len(ke)+f, n+ke[tuple(sorted((a[i-1], a[i])))]])
            u = T[f]; nq.append([u[i], (u[i]+u[(i+1) % 4])/2, u.mean(0), (u[i-1]+u[i])/2])
    return M.tocsr(), np.array(nf), np.array(nq)
def nrm(v, F):
    n = np.zeros_like(v); c = np.cross(v[F[:, 2]]-v[F[:, 0]], v[F[:, 3]]-v[F[:, 1]])
    for i in range(4): np.add.at(n, F[:, i], c)
    return n/np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
