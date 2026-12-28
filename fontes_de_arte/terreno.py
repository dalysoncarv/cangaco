"""Blocos de terreno 16x16. Um atlas por fase: massa 128x128 contínua em 3 profundidades + bordas por máscara + peças."""
import math, sys
import numpy as np
from pincel import *

FASES = {
    # rampa do fundo do bloco ao realce; topo = luz da linha de pisar
    "sertao": dict(rampa=["#1a1033", "#2e1a48", "#4a2550", "#713349", "#a04a48"], topo=["#B94846", "#F78650", "#FFBE78"], reboco="#100C24", mato=["#286055", "#7b8a4a", "#d9a54e"], seed=11),
    "vila": dict(rampa=["#20123a", "#3a2148", "#5d3150", "#8a4a55", "#b56c5a"], topo=["#c77a58", "#f0a56b", "#ffd9a0"], reboco="#160f2a", mato=["#1f4c45", "#429B8E", "#a7d977"], seed=23),
    "vale": dict(rampa=["#120e2c", "#1f1a48", "#312a6a", "#4a3f8c", "#6a5cb0"], topo=["#5b62b4", "#8198DA", "#D4D9FF"], reboco="#0c0a1e", mato=["#193640", "#286055", "#7fb0c9"], seed=37),
}

def ruido(seed, n=128, esc=16):
    """ruído de valor, periódico em n"""
    r = np.random.RandomState(seed); g = r.rand(n // esc, n // esc)
    yy, xx = np.mgrid[0:n, 0:n] / esc; x0 = xx.astype(int); y0 = yy.astype(int); fx = xx - x0; fy = yy - y0
    fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy); m = n // esc
    a = g[y0 % m, x0 % m]; b = g[y0 % m, (x0 + 1) % m]; c = g[(y0 + 1) % m, x0 % m]; d = g[(y0 + 1) % m, (x0 + 1) % m]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy

def alvenaria(seed, n=128):
    """pedras irregulares num toro n×n. devolve id, bordas (distâncias) e altura"""
    r = np.random.RandomState(seed); ident = np.zeros((n, n), int); caixa = {}
    y = 0; k = 1
    alturas = []
    while sum(alturas) < n:
        h = int(r.choice([8, 8, 16, 11, 13])); alturas.append(h)
    alturas[-1] -= sum(alturas) - n
    if alturas[-1] < 6: alturas[-2] += alturas[-1]; alturas.pop()
    for h in alturas:
        x = int(r.randint(0, 20)); ini = x
        while x < ini + n:
            w = int(r.choice([10, 14, 16, 20, 24, 12])); 
            if ini + n - (x + w) < 8: w = ini + n - x
            for j in range(h):
                for i in range(w): ident[(y + j) % n, (x + i) % n] = k
            caixa[k] = (x, y, w, h); k += 1; x += w
        y += h
    return ident, caixa

def massa(cfg, prof):
    """prof 0 = perto da superfície, 1 = meio, 2 = fundo"""
    n = 128; seed = cfg["seed"]; ident, caixa = alvenaria(seed); r = np.random.RandomState(seed + 7)
    rp = [cor(c) for c in cfg["rampa"]]; reb = cor(cfg["reboco"])
    base = {k: r.randint(0, 100) for k in caixa}; nz = ruido(seed + 1, n, 8); nf = ruido(seed + 2, n, 32); r2 = np.random.RandomState(seed + 5).rand(n, n)
    a = np.zeros((n, n, 4), np.uint8); alt = np.zeros((n, n))
    for y in range(n):
        for x in range(n):
            k = ident[y, x]; bx, by, bw, bh = caixa[k]; i = (x - bx) % n; j = (y - by) % n
            d = min(i, j, bw - 1 - i, bh - 1 - j)
            canto = (i in (0, bw - 1)) and (j in (0, bh - 1)); quina = (min(i, bw - 1 - i) + min(j, bh - 1 - j)) == 1
            if d == 0 or (quina and base[k] % 3 == 0):
                a[y, x] = reb; alt[y, x] = 0; continue
            t = 2.0 + (base[k] % 5 - 2) * .22 + (nz[y, x] - .5) * 1.7
            if j == 1: t += 1.15
            elif j == 2 and nz[y, x] > .45: t += .6
            if i == 1: t += .35
            if j >= bh - 2: t -= 1.1
            if i == bw - 2: t -= .6
            if r2[y, x] > .965: t -= 1.2          # lasca
            if r2[y, x] < .02: t += .9
            t -= [0, .95, 1.75][prof]; t += (nf[y, x] - .5) * [.6, 1.2, 1.6][prof]
            fr = t - math.floor(t); lim = BAYER4[y % 4, x % 4]
            q = int(math.floor(t)) + (1 if fr > .35 + lim * .6 else 0)
            q = max(0, min([4, 3, 2][prof], q))
            if prof == 2 and (base[k] % 100) < 55 and q < 2: a[y, x] = reb if nf[y, x] < .62 else rp[0]
            elif prof == 1 and (base[k] % 100) < 22 and q < 2: a[y, x] = rp[0]
            else: a[y, x] = rp[q]
            alt[y, x] = min(d, 3) / 3 * .8 + nz[y, x] * .2
    t = Tela(n, n); t.a = a; return t, alt

def bordas(cfg, var):
    """16 máscaras N,L,S,O (bit = lado exposto)"""
    r = np.random.RandomState(cfg["seed"] * 100 + var); tp = cfg["topo"]; K0 = cfg["reboco"]; out = []
    dentes = [int(r.choice([2, 2, 3, 3, 4, 5, 6])) for _ in range(16)]
    for i in range(1, 16):
        if r.rand() < .55: dentes[i] = dentes[i - 1]
    for m in range(16):
        t = Tela(16, 16); N, L, S, O = m & 1, m & 2, m & 4, m & 8
        if N:
            for x in range(16):
                t.px(x, 0, K0)
                d = dentes[x]
                for y in range(1, 1 + d):
                    c = tp[2] if y == 1 else tp[1] if y < d - 1 else tp[0]
                    if y == 2 and r.rand() < .35: c = tp[2]
                    if y == d and r.rand() < .35: continue
                    t.px(x, y, c)
                if r.rand() < .12: t.px(x, 1, tp[1])
            if var % 2 == 0:            # junta de pedra que corta a luz
                jx = 5 + (var * 3) % 8
                for y in range(1, 6): t.px(jx, y, K0)
        if S:
            for x in range(16):
                t.px(x, 15, K0); t.px(x, 14, cfg["rampa"][0])
                if (x + var) % 3 == 0: t.px(x, 13, cfg["rampa"][0])
        if L:
            for y in range(16):
                if N and y == 0: continue
                t.px(15, y, K0)
                if r.rand() < .6: t.px(14, y, tp[1] if y < 7 and N else tp[0])
                if r.rand() < .25: t.px(13, y, tp[0])
        if O:
            for y in range(16):
                t.px(0, y, K0)
                if r.rand() < .35: t.px(1, y, cfg["rampa"][3])
        if N and L: t.px(15, 0, (0, 0, 0, 0)); t.px(15, 1, K0); t.px(14, 1, K0) if False else None
        if N and O: t.px(1, 0, K0)
        out.append(t)
    return out

def mato(cfg, var):
    """tufos que nascem na linha de cima: desenhados num tile acima do chão"""
    t = Tela(16, 16); r = np.random.RandomState(cfg["seed"] * 7 + var); c = cfg["mato"]
    for _ in range(3 + var % 3):
        x = r.randint(1, 15); h = r.randint(2, 6); inc = r.choice([-1, 0, 1])
        for k in range(h): t.px(x + (inc if k > h * .6 else 0), 15 - k, c[2] if k == h - 1 else c[1] if k > 1 else c[0])
    if var == 5:
        for x, y in ((6, 15), (7, 15), (8, 15), (9, 15), (7, 14), (8, 14)): t.px(x, y, cfg["rampa"][3])
        t.px(7, 14, cfg["topo"][1])
    return t

def plataforma(cfg):
    """prancha de madeira: ponta esq, meio A, meio B, ponta dir, sozinha"""
    out = []; c = ["#2a1626", "#54303a", "#84452f", "#c07a4a", "#eab070"]
    for i in range(5):
        t = Tela(16, 16); t.ret(0, 0, 16, 7, K); t.ret(0, 1, 16, 5, c[2]); t.ret(0, 1, 16, 1, c[4]); t.ret(0, 2, 16, 1, c[3]); t.ret(0, 5, 16, 1, c[1])
        r = np.random.RandomState(i + 50)
        for _ in range(5): x = r.randint(1, 13); t.ret(x, r.choice([3, 4]), r.randint(2, 5), 1, c[1])
        if i in (1, 3): t.ret(8, 1, 1, 5, K); t.px(9, 1, c[4])
        if i in (0, 4): t.ret(0, 0, 1, 7, (0, 0, 0, 0)); t.ret(1, 1, 1, 5, K); t.px(4, 3, "#c9c3da"); t.px(4, 4, K); t.ret(5, 7, 3, 5, c[1]); t.ret(5, 7, 1, 5, K); t.ret(8, 7, 1, 4, K); t.px(6, 12, K); t.px(7, 11, K)
        if i in (3, 4): t.ret(15, 0, 1, 7, (0, 0, 0, 0)); t.ret(14, 1, 1, 5, K); t.px(11, 3, "#c9c3da"); t.px(11, 4, K); t.ret(9, 7, 3, 5, c[1]); t.ret(8, 7, 1, 4, K); t.ret(12, 7, 1, 5, K); t.px(10, 12, K); t.px(9, 11, K)
        out.append(t)
    return out

def espinhos():
    """quatro direções: cima, direita, baixo, esquerda"""
    t = Tela(16, 16)
    for x0, h in ((0, 9), (5, 12), (11, 8)):
        w = 5
        for y in range(h):
            l = max(1, int(round((y + 1) / h * w))); xi = x0 + (w - l) // 2
            for i in range(l): t.px(xi + i, 16 - h + y, "#fff9ed" if i == 0 or y < 2 else "#c9c3da" if i < l - 1 else "#8b83a8")
        t.px(x0 + 2, 15, "#8c1434"); t.px(x0 + 3, 15, "#8c1434"); t.px(x0 + 2, 14, "#E51F3A")
    t.contorno(); out = [t]
    for k in (3, 2, 1):
        o = Tela(16, 16); o.a = np.rot90(t.a, k).copy(); out.append(o)
    return out

def construido(cfg, v):
    """telhado, taipa, caiada (paredes e coberturas que Severino pisa)"""
    r = np.random.RandomState(v + 900); a = Tela(16, 16)
    for y in range(16):
        for x in range(16):
            q = (x + (y // 8) * 4) % 8; k = y % 8; a.px(x, y, "#713349" if k == 7 or q == 7 else "#F78650" if q == 1 and k < 5 else "#dd6345" if q in (0, 2, 3) else "#B94846")
            if k == 0 and q < 7: a.px(x, y, "#FFBE78" if y == 0 else "#F78650")
    b = Tela(16, 16); b.ret(0, 0, 16, 16, "#a4623f")
    for _ in range(16): b.ret(r.randint(0, 14), r.randint(0, 16), r.randint(2, 6), 1, ["#c58255", "#8a4a38", "#b9714a"][r.randint(3)])
    if v % 2 == 0: b.ret(3, 0, 3, 16, "#54303a"); b.ret(5, 0, 1, 16, "#84452f")
    if v in (1, 2): b.ret(0, 9, 16, 2, "#54303a"); b.ret(0, 9, 16, 1, "#84452f")
    c = Tela(16, 16); c.ret(0, 0, 16, 16, "#d9b4a8"); yy, xx = np.mgrid[0:16, 0:16]
    for _ in range(9): c.ret(r.randint(0, 13), r.randint(0, 16), r.randint(2, 6), 1, ["#efd0b8", "#c59a98"][r.randint(2)])
    if v == 2: c.ret(4, 5, 9, 6, "#8a4a55"); c.ret(5, 6, 3, 2, "#b56c5a"); c.ret(9, 6, 3, 2, "#b56c5a"); c.ret(6, 9, 5, 1, "#b56c5a")
    return a, b, c

def contorno_seco():
    out = []
    for m in range(16):
        t = Tela(16, 16)
        if m & 1: t.ret(0, 0, 16, 1, K)
        if m & 2: t.ret(15, 0, 1, 16, K); t.ret(14, 1 if m & 1 else 0, 1, 15, "#442761")
        if m & 4: t.ret(0, 15, 16, 1, K); t.ret(0, 14, 16, 1, "#442761")
        if m & 8: t.ret(0, 0, 1, 16, K)
        out.append(t)
    return out

def normal(alt, forca=2.2, per=True):
    gx = np.roll(alt, -1, 1) - np.roll(alt, 1, 1); gy = np.roll(alt, -1, 0) - np.roll(alt, 1, 0)
    nx, ny, nz = -gx * forca, -gy * forca, np.ones_like(alt); l = np.sqrt(nx**2 + ny**2 + nz**2)
    return np.stack([(nx / l * .5 + .5) * 255, (-ny / l * .5 + .5) * 255, (nz / l * .5 + .5) * 255, np.full_like(alt, 255)], -1).astype(np.uint8)

def atlas(nome):
    """colunas 0-7: massa prof 0,1,2 empilhadas (24 linhas). colunas 8-23: bordas (4 variações), mato, pranchas, espinhos"""
    cfg = FASES[nome]; t = Tela(24 * 16, 24 * 16); nm = Tela(t.w, t.h); nm.a[:] = (128, 128, 255, 255); sp = Tela(t.w, t.h)
    for p in range(3):
        m, alt = massa(cfg, p); t.cola(m, 0, p * 128); nm.a[p * 128:p * 128 + 128, 0:128] = normal(alt)
        g = (alt * 90 + 20).astype(np.uint8); sp.a[p * 128:p * 128 + 128, 0:128] = np.stack([g, g, g, np.full_like(g, 255)], -1)
    for v in range(4):
        for m, b in enumerate(bordas(cfg, v)): t.cola(b, (8 + m) * 16, v * 16)
    for v in range(6): t.cola(mato(cfg, v), (8 + v) * 16, 4 * 16)
    for i, b in enumerate(plataforma(cfg)): t.cola(b, (8 + i) * 16, 5 * 16)
    for i, b in enumerate(espinhos()): t.cola(b, (8 + i) * 16, 6 * 16)
    for v in range(4):
        for k, b in enumerate(construido(cfg, v)): t.cola(b, (8 + v) * 16, (7 + k) * 16)
    for m, b in enumerate(contorno_seco()): t.cola(b, (8 + m) * 16, 10 * 16)
    t.salva(f"cenarios/tilesets/{nome}.png"); nm.salva(f"cenarios/tilesets/{nome}_n.png"); sp.salva(f"cenarios/tilesets/{nome}_s.png")
    return t

def monta_prova(nome, at):
    """mostra um trecho de terreno montado como no jogo"""
    W, H = 30, 16; g = np.zeros((H + 2, W + 2), bool)
    g[12:, :] = 1; g[9:, :7] = 1; g[5:7, 4:12] = 1; g[8:, 20:26] = 1; g[:, 0] = 1; g[13:, 12:16] = 0; g[3:6, 26:] = 1
    t = Tela(W * 16, H * 16); t.ret(0, 0, t.w, t.h, {"sertao": "#F78650", "vila": "#c890b0", "vale": "#4b3a90"}[nome])
    ex = lambda x, y: not g[max(0, min(H + 1, y)), max(0, min(W + 1, x))]
    def sub(cx, cy): s = Tela(16, 16); s.a = at.a[cy * 16:cy * 16 + 16, cx * 16:cx * 16 + 16].copy(); return s
    for y in range(H):
        for x in range(W):
            if g[y, x]:
                d = 3
                for k in range(1, 4):
                    if any(ex(x + i, y + j) for i in range(-k, k + 1) for j in range(-k, k + 1)): d = k; break
                p = 0 if d == 1 else 1 if d == 2 else 2
                t.cola(sub(x % 8, p * 8 + y % 8), x * 16, y * 16)
                m = ex(x, y - 1) * 1 | ex(x + 1, y) * 2 | ex(x, y + 1) * 4 | ex(x - 1, y) * 8
                if m: t.cola(sub(8 + m, (x * 7 + y * 3) % 4), x * 16, y * 16)
            elif g[y + 1, x] and (x * 13 + y) % 3: t.cola(sub(8 + (x * 5) % 6, 4), x * 16, y * 16)
    for i in range(4): t.cola(sub(8 + (0 if i == 0 else 3 if i == 3 else 1 + i % 2), 5), (13 + i) * 16, 9 * 16)
    for i in range(3): t.cola(sub(8, 6), (12 + i) * 16, 14 * 16)
    return t

if __name__ == "__main__":
    ts = [monta_prova(n, atlas(n)) for n in FASES]; prova(ts, "terreno.png", 2, 2)
