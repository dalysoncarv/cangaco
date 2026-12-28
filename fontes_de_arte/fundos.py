"""Planos de fundo com paralaxe. Cada fase tem céu, astro, nuvens (2), serra (2), ruínas/casario e silhueta próxima."""
import math
import numpy as np
from pincel import *
W, H = 960, 360

def ceu(rampa, w=640, h=360, dur=1.0, desl=None):
    t = Tela(w, h); n = len(rampa) - 1; yy, xx = np.mgrid[0:h, 0:w]
    v = (yy / (h - 1)) ** dur * n
    if desl is not None: v = v + desl
    v = np.clip(v, 0, n - .001); b = np.floor(v).astype(int); f = v - b
    f = np.clip((f - .28) / .44, 0, 1)                      # faixas chapadas com transição pontilhada
    q = np.clip(b + (f > BAYER4[yy % 4, xx % 4]), 0, n); r = np.array([cor(c) for c in rampa], np.uint8)
    t.a = r[q]; return t

def halo(t, cx, cy, r, cores):
    """disco com anéis pontilhados"""
    yy, xx = np.mgrid[0:t.h, 0:t.w]; d = np.hypot(xx - cx, yy - cy); B = BAYER4[yy % 4, xx % 4]
    for i, c in enumerate(cores):
        ri = r * (1.0 + (len(cores) - i) * .32); fa = r * .32
        m = d < ri; u = np.clip((ri - d) / fa, 0, 1); t.a[m & (u > B)] = cor(c)

def nuvem(w, h, seed, c):
    """cúmulo de base reta; c = [sombra, meio, luz]"""
    r = np.random.RandomState(seed); W0 = w; mg = h // 2; t = Tela(w + 2 * mg, h); w = w + 2 * mg; yy, xx = np.mgrid[0:h, 0:w]; m = np.zeros((h, w), bool); topo = np.full((h, w), 99.)
    n = max(4, W0 // 14)
    for i in range(n):
        u = (i + .5) / n; ra = (h * .5) * (0.35 + .75 * math.sin(math.pi * u)) * r.uniform(.7, 1.1); cx = mg + u * W0; cy = h - 3 - ra * .55 - r.uniform(0, h * .15) * math.sin(math.pi * u)
        d = np.hypot(xx - cx, (yy - cy) * 1.25); mm = d < ra; m |= mm; topo = np.where(mm, np.minimum(topo, (yy - (cy - ra)) / ra), topo)
    m &= yy < h - 2
    # fiapos
    for i in range(3): x = r.randint(0, max(1, w - 20)); l = r.randint(10, 26); m[h - 2 - i % 2, x:x + l] = True
    B = BAYER4[yy % 4, xx % 4]; q = np.where(topo + B * .3 < .42, 2, np.where(topo + B * .4 < 1.15, 1, 0))
    cs = np.array([cor(x) for x in c], np.uint8); t.a[m] = cs[q][m]; return t

def cola_t(t, o, x, y):
    """cola repetindo na horizontal"""
    for k in (-t.w, 0, t.w): t.cola(o, x + k, y)

def camada_nuvens(seed, n, c, y0, y1, tam=(60, 150)):
    t = Tela(W, H); r = np.random.RandomState(seed)
    for i in range(n):
        w = r.randint(*tam); h = int(w * r.uniform(.22, .34)); cola_t(t, nuvem(w, h, seed * 50 + i, c), int((i + r.uniform(.1, .9)) * W / n), r.randint(y0, y1))
    return t

def crista(seed, base, amp, passos, w=W):
    """linha de serra periódica por soma de senos com ruído, recortada em degraus"""
    r = np.random.RandomState(seed); x = np.arange(w); y = np.zeros(w)
    for k in range(1, passos): y += np.sin(2 * np.pi * k * x / w + r.uniform(0, 6.28)) / k ** 1.05 * r.uniform(.5, 1)
    y = (y - y.min()) / (y.max() - y.min()); return (base - amp * y)

def serra(seed, base, amp, c, passos=22, luz=1, quina=3):
    """c = [sombra, meio, luz, (névoa na base)]"""
    t = Tela(W, H); y = np.round(crista(seed, base, amp, passos) / quina) * quina; yy, xx = np.mgrid[0:H, 0:W]; m = yy >= y[None, :]
    r = np.random.RandomState(seed + 9); inc = np.roll(y, -3) - np.roll(y, 3); face = (inc * luz > 0)[None, :]   # lado virado para o astro
    prof = yy - y[None, :]; s = np.repeat(np.repeat(r.rand(H // 6 + 1, W // 8 + 1), 6, 0), 8, 1)[:H, :W]; B = BAYER4[yy % 4, xx % 4]
    q = np.where(face & (prof < 4 + s * 26), 2, np.where(prof < 12 + s * 40, 1, 0))
    cs = np.array([cor(x) for x in c], np.uint8); t.a[m] = cs[q][m]
    if len(c) > 3: t.a[m & (np.clip((yy - (base + 6)) / 70, 0, 1) > B)] = cor(c[3])
    return t

# ---- silhuetas construídas (c: e=escuro, m=médio, l=luz, j=janela)
def capela(c, esc=1.0):
    t = Tela(110, 110); b = 109
    t.ret(24, b - 46, 62, 47, c["m"]); t.poli([(20, b - 45), (55, b - 74), (90, b - 45)], c["m"]); t.ret(24, b - 46, 12, 47, c["e"])
    t.ret(44, b - 86, 22, 42, c["m"]); t.ret(44, b - 86, 5, 42, c["e"]); t.poli([(42, b - 85), (55, b - 98), (68, b - 85)], c["m"]); t.ret(54, b - 108, 2, 12, c["m"]); t.ret(51, b - 105, 8, 2, c["m"])
    for x in (28, 78): t.ret(x - 6, b - 60, 12, 20, c["m"]); t.ret(x - 6, b - 60, 3, 60, c["e"]); t.poli([(x - 8, b - 59), (x, b - 68), (x + 8, b - 59)], c["m"]); t.ret(x, b - 74, 1, 8, c["m"]); t.ret(x - 1, b - 72, 3, 1, c["m"])
    for a, w in ((b - 46, 62), (b - 30, 62)): t.ret(24, a, w, 1, c["l"])
    t.ret(44, b - 86, 22, 1, c["l"]); t.ret(65, b - 86, 1, 40, c["l"]); t.ret(85, b - 46, 1, 47, c["l"])
    for x, y, w, h in ((51, b - 80, 8, 12), (49, b - 22, 12, 22), (31, b - 24, 6, 11), (73, b - 24, 6, 11), (51, b - 58, 8, 8)):
        t.ret(x, y, w, h, c["j"]); t.ret(x + 1, y - 1, w - 2, 1, c["j"]); t.ret(x + 2, y - 2, w - 4, 1, c["j"])
    return t

def casa(c, w=50, h=26, tel=14, seed=0, jan=True):
    t = Tela(w + 12, h + tel + 8); b = t.h - 1; r = np.random.RandomState(seed)
    t.ret(6, b - h, w, h + 1, c["m"]); t.ret(6, b - h, 6, h + 1, c["e"]); t.poli([(1, b - h + 2), (9, b - h - tel), (w + 3, b - h - tel), (w + 11, b - h + 2)], c.get("t", c["e"]))
    t.ret(9, b - h - tel, w - 6, 1, c["l"]); t.ret(3, b - h + 1, w + 6, 1, c["l"])
    if jan:
        t.ret(w // 2 + 2, b - 15, 8, 16, c["j"])
        for x in (14, w - 6): t.ret(x, b - 17, 6, 7, c["j"])
    return t

def cacto(c, h=60, seed=0):
    t = Tela(44, h + 4); b = t.h - 1; r = np.random.RandomState(seed); cx = 21
    def coluna(x, y0, y1, l):
        t.ret(x - l // 2, y0 + 1, l, y1 - y0, c["m"]); t.ret(x - l // 2 + 1, y0, l - 2, 1, c["m"]); t.ret(x - l // 2, y0 + 1, max(1, l // 3), y1 - y0, c["e"]); t.ret(x + l // 2 - (0 if l % 2 else 1), y0 + 2, 1, y1 - y0 - 1, c["l"])
        for y in range(y0 + 3, y1, 5): t.px(x - l // 2 - 1, y, c["m"]); t.px(x + l // 2 + (1 if l % 2 else 0), y + 2, c["m"])
    coluna(cx, b - h, b + 1, 9)
    for lado, y, l, a in ((-1, .42, 11, 20), (1, .55, 12, 26), (-1, .72, 9, 13)):
        if h < 40 and y > .7: continue
        yb = int(b - h + h * y); x = cx + lado * l
        t.ret(min(cx, x), yb - 2, abs(x - cx), 6, c["m"]); t.ret(min(cx, x), yb + 3, abs(x - cx), 1, c["e"]); coluna(x, yb - int(a * h / 62), yb + 3, 7)
    return t

def catavento(c, h=110, ang=.2, roda=True, r=24):
    t = Tela(2 * r + 12, h + r + 6); b = t.h - 1; cx = r + 6; cy = b - h
    for s in (-1, 1): t.linha(cx + s * 3, cy, cx + s * 17, b, c["m"], 3)
    for k in range(5):
        y0 = cy + 12 + k * (h - 14) / 5; y1 = cy + 12 + (k + 1) * (h - 14) / 5; a0 = 3 + 14 * (y0 - cy) / h; a1 = 3 + 14 * (y1 - cy) / h
        t.linha(cx - a0, y0, cx + a1, y1, c["e"], 1); t.linha(cx + a0, y0, cx - a1, y1, c["e"], 1); t.linha(cx - a1, y1, cx + a1, y1, c["m"], 2)
    for s in (1,): t.linha(cx + s * 4, cy, cx + s * 18, b, c["l"], 1)
    if roda: roda_vento(t, cx, cy, r, ang, c)
    return t

def roda_vento(t, cx, cy, r, ang, c, pas=8):
    for k in range(pas):
        a = ang + k * math.tau / pas; ca, sa = math.cos(a), math.sin(a); d = .26
        pts = [(cx + math.cos(a - .1) * r * .28, cy + math.sin(a - .1) * r * .28), (cx + math.cos(a - d) * r, cy + math.sin(a - d) * r), (cx + math.cos(a + d * .7) * r, cy + math.sin(a + d * .7) * r)]
        t.poli(pts, c["m"] if sa > 0 else c["l"]); t.linha(cx, cy, cx + ca * r * .9, cy + sa * r * .9, c["e"], 1)
    t.disco(cx, cy, 3, c["e"]); t.disco(cx, cy, 1.2, c["l"])

def torre(c, w=34, h=110, seed=0):
    r = np.random.RandomState(seed); t = Tela(w + 16, h + 12); b = t.h - 1; x0 = 8
    topo = [int(b - h + r.choice([0, 0, 3, 8, 14]) * (1 if i > w * .4 else .3)) for i in range(0, w, 4)]
    for i, y in enumerate(topo): t.ret(x0 + i * 4, y, 4, b - y + 1, c["m"]); t.ret(x0 + i * 4, y, 4, 1, c["l"])
    m = t.mascara().copy(); t.a[:, x0:x0 + w // 4][m[:, x0:x0 + w // 4]] = cor(c["e"])
    for k in range(int(w * h / 90)):
        x, y = x0 + r.randint(0, w - 6), b - r.randint(4, h - 10)
        if m[y, x] and m[y, min(t.w - 1, x + 6)]: t.ret(x, y, r.randint(4, 8), 1, c["e"])
    for x in range(x0 - 3, x0 + w + 3): t.px(x, b - int(h * .72), c["l"])
    t.ret(x0 - 3, b - int(h * .72) + 1, w + 6, 4, c["m"]); t.ret(x0 - 3, b - int(h * .72) + 4, w + 6, 1, c["e"])
    for y in (.6, .36): 
        yy = b - int(h * y); t.ret(x0 + w // 2 - 2, yy, 6, 11, c["j"]); t.ret(x0 + w // 2 - 1, yy - 1, 4, 1, c["j"])
    t.ret(x0 + w - 1, b - h + 14, 1, h - 13, c["l"]); return t

def arco(c, w=64, h=58):
    t = Tela(w, h); t.ret(0, 6, w, h - 6, c["m"]); t.ret(0, 6, w, 1, c["l"]); 
    yy, xx = np.mgrid[0:h, 0:w]; cx = w / 2; ra = w * .3; m = (np.abs(xx - cx + .5) < ra) & (yy > h * .5) | (np.hypot(xx - cx + .5, yy - h * .5) < ra)
    b = (np.abs(xx - cx + .5) < ra + 3) & (yy > h * .5) | (np.hypot(xx - cx + .5, yy - h * .5) < ra + 3); t.a[b] = cor(c["e"]); t.a[m] = 0
    for x in range(0, w, 9): t.ret(x, 0, 6, 7, c["m"]); t.ret(x, 0, 6, 1, c["l"])
    return t

def arvore(c, w=70, h=66, seed=0):
    r = np.random.RandomState(seed); t = Tela(w, h); t.linha(w / 2, h, w / 2 + 2, h * .5, c["e"], 6); t.linha(w / 2, h * .7, w * .28, h * .42, c["e"], 3); t.linha(w / 2 + 1, h * .65, w * .74, h * .4, c["e"], 3)
    bolas = [(w * r.uniform(.2, .8), h * r.uniform(.2, .45), w * r.uniform(.13, .2)) for _ in range(9)]
    for x, y, a in bolas: t.disco(x, y, a, c["f0"])
    for x, y, a in bolas: t.disco(x + 1, y - 2, a * .78, c["f1"])
    for x, y, a in bolas: t.disco(x + 3, y - 4, a * .4, c["f2"])
    for _ in range(90):
        x, y = r.randint(2, w - 2), r.randint(2, int(h * .6))
        if t.a[y, x, 3]: t.ret(x, y, 2, 1, c[["f0", "f2", "f1"][r.randint(3)]])
    return t

def chao(t, seed, base, amp, c, passos=30):
    y = np.round(crista(seed, base, amp, passos)); yy, _ = np.mgrid[0:H, 0:W]; t.a[yy >= y[None, :]] = cor(c["m"]); t.a[(yy >= y[None, :]) & (yy < y[None, :] + 1)] = cor(c["l"]); t.a[yy > y[None, :] + 14] = cor(c["e"]); return y

def assenta(t, o, x, y, ys): 
    yb = int(ys[int(x + o.w / 2) % W]) + 3; cola_t(t, o, x, yb - o.h + y)

def sertao():
    p = "cenarios/fase01/fundo/"; R = ["#6b2f5c", "#93395a", "#B94846", "#dd6345", "#F78650", "#ffa463", "#FFBE78", "#ffd6a0"]
    t = ceu(R, dur=.92); halo(t, 408, 196, 46, ["#ffa463", "#ffc27e", "#ffd9a0", "#ffe6bb"]); t.disco(408, 196, 45, "#FFF0CE"); t.disco(404, 192, 38, "#FFF9ED"); t.salva(p + "ceu.png")
    camada_nuvens(3, 6, ["#c9574a", "#e87a4e", "#ffb070"], 40, 120).salva(p + "nuvens_longe.png")
    camada_nuvens(8, 5, ["#a8405a", "#d05f50", "#f79058"], 10, 80, (110, 220)).salva(p + "nuvens_perto.png")
    a = serra(5, 262, 74, ["#b45a5a", "#c46a58", "#e0865c", "#e79a68"], 20); c = dict(e="#a04c58", m="#ae5558", l="#e08c60", j="#ffc98a", t="#96465a")
    a.salva(p + "serra_longe.png")
    b = serra(17, 286, 58, ["#7d3558", "#93405a", "#c2625a", "#a84f58"], 16); 
    c = dict(e="#6a2c54", m="#7d3558", l="#c8685a", j="#ffb070", t="#5c2650"); y = crista(17, 286, 58, 16)
    assenta(b, capela(c), 560, 10, y); assenta(b, casa(c, 44, 20, 11, 1), 664, 8, y); assenta(b, casa(c, 36, 18, 9, 2), 520, 8, y); assenta(b, casa(c, 40, 16, 9, 2), 712, 12, y); assenta(b, catavento(c, 84, .3, r=19), 210, 6, y); assenta(b, cacto(c, 40, 1), 300, 6, y); assenta(b, torre(c, 24, 66, 4), 860, 6, y)
    b.salva(p + "casario.png")
    f = Tela(W, H); c = dict(e="#331a48", m="#4a2350", l="#8a4055", j="#e87a4e", t="#331a48"); y = chao(f, 29, 330, 34, c)
    for x, o in ((40, cacto(c, 74, 2)), (150, cacto(c, 38, 3)), (330, torre(c, 40, 78, 7)), (376, torre(c, 26, 50, 9)), (520, cacto(c, 56, 4)), (610, arco(c, 58, 50)), (672, torre(c, 22, 60, 12)), (800, cacto(c, 84, 5)), (880, cacto(c, 44, 6))): assenta(f, o, x, 4, y)
    f.salva(p + "ruinas.png")

def vila():
    p = "cenarios/fase02/fundo/"
    R = ["#3c3584", "#5a4aa0", "#8460b4", "#b577b8", "#dd90b0", "#f7ab9c", "#ffc890", "#ffdfae"]
    t = ceu(R, dur=.95); halo(t, 214, 214, 38, ["#f7ab9c", "#ffc890", "#ffdfae"]); t.disco(214, 214, 37, "#FFF0CE"); t.disco(211, 211, 31, "#FFF9ED"); t.salva(p + "ceu.png")
    R2 = ["#1c5aa0", "#2E70CC", "#4f94dc", "#7db8e4", "#a9d6e6", "#cfe9dc", "#ffeec0", "#fff4d4"]
    t = ceu(R2, dur=.9); halo(t, 420, 96, 26, ["#a9d6e6", "#cfe9dc", "#ffeec0"]); t.disco(420, 96, 25, "#FFF9ED"); t.salva(p + "ceu_agua.png")
    camada_nuvens(31, 6, ["#a36cb0", "#d08ab4", "#ffc0a4"], 40, 130).salva(p + "nuvens_longe.png"); camada_nuvens(37, 4, ["#7a58ac", "#a872b6", "#e79cb0"], 6, 70, (120, 220)).salva(p + "nuvens_perto.png")
    serra(41, 268, 66, ["#9a68a8", "#ad78ac", "#d796ae", "#e0a4a4"], 18).salva(p + "serra_longe.png")
    b = serra(43, 292, 40, ["#5e4a86", "#6e5590", "#a874a0", "#8a6496"], 14); y = crista(43, 292, 40, 14)
    c = dict(e="#584480", m="#6b528e", l="#c085a6", j="#ffd08c", t="#4a3a76", f0="#4a4a80", f1="#5e6490", f2="#8f86a8")
    for x, o in ((90, casa(c, 46, 20, 12, 1)), (150, casa(c, 38, 18, 10, 2)), (230, capela(c)), (350, casa(c, 52, 22, 12, 3)), (420, arvore(c, 60, 54, 3)), (520, casa(c, 40, 18, 10, 4)), (600, casa(c, 56, 24, 13, 5)), (690, arvore(c, 70, 60, 5)), (800, casa(c, 44, 20, 11, 6)), (860, casa(c, 38, 17, 9, 6))): assenta(b, o, x, 6, y)
    b.salva(p + "casario.png")
    f = Tela(W, H); c = dict(e="#241a48", m="#352458", l="#7a4a78", j="#ffbe78", t="#241a48", f0="#232650", f1="#31386a", f2="#565a8c"); y = chao(f, 47, 338, 18, c)
    for x, o in ((10, arvore(c, 96, 92, 11)), (150, casa(c, 74, 34, 20, 7)), (300, cacto(c, 58, 8)), (380, casa(c, 88, 38, 22, 8)), (520, arvore(c, 84, 78, 13)), (640, casa(c, 66, 32, 18, 9)), (770, cacto(c, 70, 9)), (840, casa(c, 80, 36, 20, 10))): assenta(f, o, x, 5, y)
    f.salva(p + "ruinas.png")

def lua(t, cx, cy, r, c):
    halo(t, cx, cy, r, c[:3]); t.disco(cx, cy, r, c[4]); t.disco(cx - 2, cy - 2, r - 4, c[5]); g = np.random.RandomState(5)
    for _ in range(9):
        a = g.uniform(0, 6.28); d = g.uniform(0, r * .72); q = g.uniform(2, r * .17); t.elipse(cx + math.cos(a) * d, cy + math.sin(a) * d, q * 1.3, q, c[4]); t.elipse(cx + math.cos(a) * d + 1, cy + math.sin(a) * d + 1, q * .8, q * .6, c[3])

def vale():
    p = "cenarios/fase03/fundo/"; R = ["#100c2c", "#191446", "#251f63", "#372a80", "#523598", "#7444a8", "#985ab4", "#bb7ac0"]
    t = ceu(R, dur=.95); g = np.random.RandomState(3)
    for _ in range(120): x, y = g.randint(0, 640), g.randint(0, 190); t.px(x, y, g.choice(["#8198DA", "#D4D9FF", "#523598", "#7444a8"]))
    lua(t, 440, 104, 40, ["#523598", "#6a45a4", "#8a5cb8", "#b9a8e0", "#D4D9FF", "#f2f0ff"]); t.salva(p + "ceu.png")
    camada_nuvens(53, 6, ["#33287a", "#48368e", "#7a55b0"], 60, 170).salva(p + "nuvens_longe.png"); camada_nuvens(59, 5, ["#221b5c", "#2f2672", "#533a94"], 20, 110, (120, 240)).salva(p + "nuvens_perto.png")
    serra(61, 270, 96, ["#45308c", "#523a9a", "#8260b8", "#6e4aa6"], 24, luz=-1).salva(p + "serra_longe.png")
    b = serra(67, 296, 80, ["#2c2268", "#362a7a", "#5f4aa4", "#45348c"], 20, luz=-1); y = crista(67, 296, 80, 20); c = dict(e="#271e60", m="#32276f", l="#7560b8", j="#5a469e", t="#271e60")
    for x, o in ((70, torre(c, 30, 96, 1)), (112, torre(c, 22, 66, 2)), (260, arco(c, 70, 60)), (330, torre(c, 34, 120, 3)), (520, torre(c, 26, 84, 4)), (552, arco(c, 56, 52)), (610, torre(c, 30, 104, 5)), (780, torre(c, 38, 128, 6)), (822, torre(c, 20, 70, 7))): assenta(b, o, x, 8, y)
    b.salva(p + "casario.png")
    f = Tela(W, H); c = dict(e="#120f30", m="#1b1744", l="#45408a", j="#4a3f98", t="#120f30", f0="#120f30", f1="#1b1744", f2="#2d2866"); y = chao(f, 71, 336, 40, c)
    for x, o in ((20, cacto(c, 78, 1)), (120, torre(c, 44, 90, 8)), (260, cacto(c, 46, 2)), (360, arco(c, 74, 60)), (430, torre(c, 30, 74, 9)), (560, cacto(c, 88, 3)), (650, torre(c, 40, 100, 10)), (800, cacto(c, 60, 4)), (870, torre(c, 26, 58, 11))): assenta(f, o, x, 4, y)
    f.salva(p + "ruinas.png")

def titulo():
    p = "interfaces/titulo/"; R = ["#3a2070", "#5a2f8c", "#8a409c", "#b8509c", "#dd6a9a", "#f28a9c", "#ffae9c", "#ffc8a0"]
    t = ceu(R, dur=.9); halo(t, 196, 176, 78, ["#dd6a9a", "#f28a9c", "#ffb8a4"]); t.disco(196, 176, 78, "#FFF0CE"); t.disco(190, 170, 70, "#FFF9ED"); t.salva(p + "ceu.png")
    camada_nuvens(83, 5, ["#a8489a", "#d0609c", "#f58fa0"], 30, 170, (120, 260)).salva(p + "nuvens.png")
    a = serra(89, 296, 60, ["#5a2f80", "#6c3888", "#a0509a", "#84448f"], 18, luz=-1); a.salva(p + "serra.png")
    b = serra(97, 322, 46, ["#331a5c", "#3e2068", "#6c3888"], 14, luz=-1); y = crista(97, 322, 46, 14); c = dict(e="#2a1650", m="#361c5e", l="#8a4a98", j="#d0609c", t="#2a1650")
    assenta(b, capela(c), 500, 6, y); assenta(b, casa(c, 44, 20, 11, 1), 430, 6, y); assenta(b, cacto(c, 58, 2), 372, 4, y); assenta(b, casa(c, 40, 18, 10, 2), 604, 6, y); assenta(b, cacto(c, 40, 3), 30, 4, y); b.salva(p + "capela.png")

def compoe(pasta, nomes, w=640):
    t = Tela(640, 360)
    for n in nomes:
        im = np.array(Image.open(os.path.join(JOGO, pasta, n + ".png")).convert("RGBA")); o = Tela(im.shape[1], im.shape[0]); o.a = im; t.cola(o, 0 if im.shape[1] == 640 else -160 if "titulo" not in pasta else 0, 0)
    return t

if __name__ == "__main__":
    sertao(); vila(); vale(); titulo(); n = ["ceu", "nuvens_longe", "nuvens_perto", "serra_longe", "casario", "ruinas"]
    prova([compoe("cenarios/fase01/fundo", n), compoe("cenarios/fase02/fundo", n), compoe("cenarios/fase03/fundo", n), compoe("interfaces/titulo", ["ceu", "nuvens", "serra", "capela"])], "fundos.png", 2, 2)
