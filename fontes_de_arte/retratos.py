"""Retratos 96x96 em três quartos. Cada rosto tem estrutura, idade e acessórios próprios."""
import math
from pincel import *

def fundo(t, tom):
    c = {"roxo": ["#1d1444", "#2c1d62", "#3d2a80"], "vinho": ["#2a1236", "#471a4a", "#6a2450"]}[tom]; yy, xx = np.mgrid[0:96, 0:96]; d = np.hypot(xx - 60, yy - 40) / 70; B = BAYER4[yy % 4, xx % 4]
    q = np.clip(np.floor((1 - d) * 2.6 + B * .9), 0, 2).astype(int); t.a = np.array([cor(x) for x in c], np.uint8)[q]
    r = np.random.RandomState(4)
    for x in range(0, 96, 9):
        h = r.randint(10, 34); t.ret(x, 96 - h, r.randint(6, 12), h, c[0]); t.ret(x, 96 - h, r.randint(3, 6), 1, c[1])

def camada(f, contorno=True):
    p = Tela(96, 96); f(p)
    if contorno: p.contorno()
    return p

def rosto(t, pele, forma=None, idade=0, sobr="#1b1640", iris="#241226", olhar=0, boca="neutra", nariz=1.0, larg=0, bravo=0, cabelo_orelha=None, olho_h=5, dente=False, oculos=False):
    s0, s1, s2, s3 = pele   # fundo, sombra, base, luz
    forma = forma or [(30, 34), (30, 50), (33, 62), (42, 72), (53, 74), (63, 69), (69, 58), (70, 44), (68, 32), (50, 26)]
    def f(p):
        p.elipse(30 - larg / 2, 52, 4.5, 7, s2); p.elipse(31 - larg / 2, 53, 2, 4, s0)
        m = p.curva(forma, s2)
        yy, xx = np.mgrid[0:96, 0:96]; B = BAYER4[yy % 4, xx % 4]; som = (xx - 30) / 16 + (yy - 50) * -.012
        p.a[m & (som < .55 + (B - .5) * .5)] = cor(s1); p.a[m & (som < .12)] = cor(s0)
        p.a[m & (yy > 66 + (xx - 50) * -.08) & (yy > 64)] = cor(s1)
        p.a[m & (np.hypot((xx - 62) / 1.3, yy - 57) < 5 + B * 2)] = cor(s3); p.a[m & (yy < 38) & (xx > 50) & (B > .5)] = cor(s3)
        # órbitas
        p.elipse(45, 49, 6, 4, s1); p.elipse(61, 49, 5, 4, s1)
    t.cola(camada(f))
    for cx, w in ((45, 9), (61, 8)):
        y = 48; t.ret(cx - w // 2, y, w, olho_h - 1, "#fff4e6"); t.px(cx - w // 2, y, s0); t.px(cx - w // 2, y + olho_h - 2, s1); t.px(cx - w // 2 + w - 1, y + olho_h - 2, s1)
        ix = cx - 1 + olhar; t.ret(ix, y, 4, olho_h - 1, iris); t.px(ix + 1, y + 1, "#8d5a40"); t.px(ix + 2, y, "#fff9ed"); t.ret(cx - w // 2 - 1, y - 1, w + 2, 1, K); t.px(cx + w // 2 + (1 if w % 2 else 0), y, K); t.ret(cx - w // 2 + 1, y + olho_h - 1, w - 2, 1, s0)
        lado = -1 if cx < 53 else 1
        for i in range(w + 1):
            yb = 43 + (bravo * (i / w) if lado < 0 else bravo * (1 - i / w)) + (abs(i - w * .5) * .22 if not bravo else 0); t.ret(cx - w // 2 + i - 1, yb, 1, 3 if 1 < i < w else 2, sobr)
        if idade: t.ret(cx - w // 2, y + olho_h + 2, w - 1, 1, s1); t.px(cx + lado * (w // 2 + 2), y + 3, s0); t.px(cx + lado * (w // 2 + 3), y + 5, s0)
    # nariz
    t.linha(52, 49, 51, 57, s1, 1); t.linha(51, 57, 50, 60, s0, 1); t.ret(51, 61, 7, 1, s0); t.px(58, 60, s0); t.ret(54, 51, 2, 7, s3); t.ret(54, 58, 3, 2, s3); t.px(52, 62, s1); t.px(57, 62, s1)
    if idade: t.linha(47, 60, 45, 66, s0, 1); t.linha(62, 60, 64, 65, s0, 1); t.ret(42, 37, 18, 1, s1); t.ret(46, 34, 14, 1, s1)
    if boca == "neutra": t.ret(48, 67, 11, 1, "#7a2f38"); t.px(47, 66, s0); t.px(59, 66, s0); t.ret(50, 69, 7, 1, s1); t.ret(50, 66, 7, 1, "#b05a50")
    elif boca == "sorriso": 
        t.ret(46, 65, 15, 1, K); t.ret(47, 66, 13, 3, "#fff4e6"); t.ret(49, 69, 9, 1, "#7a2f38"); t.px(45, 64, s0); t.px(61, 64, s0); t.px(46, 66, K); t.px(60, 66, K); t.ret(48, 69, 1, 1, K); t.px(58, 69, K); t.ret(50, 70, 7, 1, s1); t.px(53, 66, "#c9c3da")
    elif boca == "firme": t.ret(47, 67, 12, 1, "#5c2030"); t.px(46, 68, s0); t.px(59, 68, s0); t.ret(50, 70, 6, 1, s1)
    elif boca == "batom": t.ret(48, 66, 11, 1, "#8c1434"); t.ret(49, 65, 4, 1, "#c8203c"); t.ret(54, 65, 4, 1, "#c8203c"); t.ret(49, 67, 9, 2, "#E51F3A"); t.ret(51, 67, 4, 1, "#ff6a5e")

def chapeu_couro(t, estrelas=3, ouro=False, dy=0, inclin=0):
    c = ["#3d1c2a", "#5a2a28", "#7a3a2c", "#a4573a", "#dd8f58"]
    if ouro: c = ["#4a2424", "#6e3a22", "#96562a", "#c98a35", "#FFD154"]
    def f(p):
        m = p.curva([(3, 42 + dy), (6, 24 + dy), (20, 9 + dy), (44, 2 + dy), (68, 5 + dy), (86, 18 + dy), (93, 36 + dy), (90, 45 + dy), (78, 36 + dy), (54, 30 + dy), (30, 33 + dy), (12, 46 + dy)], c[2])
        yy, xx = np.mgrid[0:96, 0:96]; B = BAYER4[yy % 4, xx % 4]; v = np.hypot((xx - 58) / 1.7, yy - 8 - dy) / 26
        p.a[m & (v < .45 + B * .25)] = cor(c[3]); p.a[m & (v > .95 + B * .3)] = cor(c[1]); p.a[m & (xx < 14 + B * 8)] = cor(c[1])
        # aba rebatida e pesponto
        borda = m & ~np.roll(m, 1, 0); p.a[borda] = cor(c[4]); b2 = m & ~np.roll(m, 2, 0) & ~borda; p.a[b2] = cor(c[3])
        baixo = m & ~np.roll(m, -3, 0); p.a[baixo] = cor(c[0])
        for x in range(8, 90):
            col = np.where(m[:, x])[0]
            if len(col) and x % 4 < 2: p.a[col[-1] - 5, x] = cor("#f2d3a0" if not ouro else "#FFF0CE")
            if len(col) and x % 4 < 2 and len(col) > 14: p.a[col[0] + 4, x] = cor(c[4])
    t.cola(camada(f))
    pos = {2: [(36, 17, 7), (62, 16, 7)], 3: [(26, 20, 6), (48, 15, 7), (71, 18, 6)]}[estrelas]
    for x, y, r in pos: estrela(t, x, y + dy, r)

def estrela(t, x, y, r, c="#fff9ed", s="#e9c9a6"):
    pts = []
    for k in range(10): a = -math.pi / 2 + k * math.pi / 5; q = r if k % 2 == 0 else r * .42; pts.append((x + .5 + math.cos(a) * q, y + .5 + math.sin(a) * q))
    e = Tela(96, 96); m = e.poli(pts, c); yy, xx = np.mgrid[0:96, 0:96]; e.a[m & (yy - y + (x - xx) * .6 > r * .35)] = cor(s); e.contorno("#3d1c2a"); t.cola(e)

def ombros(t, c, larg=40, alto=76, gola=None):
    def f(p):
        m = p.curva([(50 - larg, 100), (50 - larg + 3, 88), (32, alto), (50, alto + 3), (66, alto), (48 + larg, 87), (50 + larg, 100), (50, 110)], c[1]); yy, xx = np.mgrid[0:96, 0:96]; B = BAYER4[yy % 4, xx % 4]
        p.a[m & (xx < 34 + B * 10)] = cor(c[0]); p.a[m & (xx > 66 + (yy - 80) * .8 - B * 6)] = cor(c[2]) 
    t.cola(camada(f))

def pescoco(t, pele):
    def f(p): p.ret(40, 64, 20, 18, pele[1]); p.ret(40, 64, 8, 18, pele[0]); p.ret(40, 70, 20, 3, pele[0])
    t.cola(camada(f))

def correias(t, balas=True):
    for (x0, y0, x1, y1) in ((22, 80, 74, 104), (76, 80, 28, 104)):
        p = Tela(96, 96); p.linha(x0, y0, x1, y1, "#7a4634", 7); p.linha(x0, y0 - 2, x1, y1 - 2, "#a4573a", 2); p.contorno(); t.cola(p)
        for k in range(8):
            u = k / 8; x, y = x0 + (x1 - x0) * u, y0 + (y1 - y0) * u
            if balas and k % 1 == 0: t.ret(x, y - 2, 3, 5, "#d9a54e"); t.ret(x, y - 2, 3, 1, "#FFE9A0"); t.ret(x + 3, y - 2, 1, 5, "#7d4238")

def lenco_p(t, c=("#8c1434", "#E51F3A", "#ff6a5e"), ponta=True):
    def f(p):
        m = p.curva([(26, 72), (40, 78), (56, 79), (70, 70), (73, 78), (62, 88), (44, 89), (28, 82)], c[1]); p.curva([(28, 78), (44, 85), (60, 85), (71, 77), (62, 88), (44, 89)], c[0], m); p.linha(34, 76, 50, 80, c[2], 1); p.linha(52, 80, 64, 76, c[2], 1); p.linha(40, 82, 52, 84, c[0], 1)
    if ponta:
        def g(p): p.curva([(30, 74), (18, 74), (4, 82), (1, 90), (10, 88), (14, 93), (24, 86), (34, 82)], c[1]); p.linha(28, 77, 8, 86, c[2], 1); p.linha(30, 81, 14, 91, c[0], 2)
        t.cola(camada(g))
    t.cola(camada(f))

MORENA = ("#7d4238", "#b46a45", "#dd9560", "#f4bd88"); CLARA = ("#8f4e3e", "#c47f58", "#eab080", "#fbd6a8"); ESCURA = ("#5a2f30", "#8a4e3c", "#b87650", "#dba070"); IDOSA = ("#84483c", "#bb7550", "#e0a272", "#f6cba0")

def severino(ouro=False):
    t = Tela(96, 96); fundo(t, "roxo"); ombros(t, ("#3a1f2a", "#6b3a30", "#96573a")); correias(t, False); pescoco(t, MORENA)
    t.cola(camada(lambda p: (p.curva([(24, 34), (22, 52), (24, 66), (34, 72), (38, 60), (36, 42)], "#1b1640"), p.linha(26, 44, 28, 62, "#3b3a78", 1), p.linha(31, 48, 32, 66, "#3b3a78", 1))))
    rosto(t, MORENA, boca="firme", olho_h=7)
    def franja(p):
        p.poli([(28, 28), (72, 26), (73, 40), (70, 47), (67, 39), (63, 45), (58, 38), (53, 46), (47, 38), (41, 47), (37, 40), (33, 54), (29, 46)], "#1b1640")
        for x, y in ((36, 34), (48, 33), (59, 33), (67, 34)): p.linha(x, y, x - 2, y + 6, "#3b3a78", 1); p.px(x, y, "#5a57a0")
    t.cola(camada(franja)); chapeu_couro(t, 2, ouro); lenco_p(t); return t

def antonio():
    t = Tela(96, 96); fundo(t, "roxo"); ombros(t, ("#3a1f2a", "#6e4034", "#9c6244"), 42); correias(t, False); pescoco(t, IDOSA)
    t.cola(camada(lambda p: p.curva([(24, 34), (22, 54), (27, 70), (36, 70), (34, 46)], "#c9c3da")))
    rosto(t, IDOSA, idade=1, sobr="#ffffff", boca="neutra", olho_h=4)
    def barba(p):
        m = p.curva([(28, 56), (30, 72), (38, 86), (50, 93), (62, 86), (70, 72), (71, 56), (65, 61), (59, 63), (52, 62), (44, 63), (36, 62)], "#f2effa"); yy, xx = np.mgrid[0:96, 0:96]; B = BAYER4[yy % 4, xx % 4]
        p.a[m & (xx < 38 + B * 8)] = cor("#c9c3da"); p.a[m & (xx < 32 + B * 5)] = cor("#8b83a8")
        for x, y, h in ((42, 72, 10), (48, 76, 12), (55, 74, 13), (62, 72, 9), (37, 70, 9)): p.linha(x, y, x + 1, y + h, "#c9c3da", 1)
    t.cola(camada(barba)); t.cola(camada(lambda p: (p.curva([(40, 63), (46, 60), (53, 62), (60, 60), (67, 63), (61, 68), (53, 66), (46, 68)], "#ffffff"), p.linha(43, 65, 50, 65, "#c9c3da", 1), p.linha(57, 65, 63, 65, "#c9c3da", 1)))); t.ret(49, 69, 9, 1, "#7a2f38"); t.ret(50, 70, 7, 1, "#b05a50")
    chapeu_couro(t, 3)
    def caj(p): p.linha(86, 44, 86, 96, "#84452f", 4); p.linha(87, 44, 87, 96, "#c07a4a", 1); p.disco(86, 42, 5, "#a4573a"); p.disco(87, 41, 2.5, "#dd8f58"); p.ret(80, 74, 12, 12, IDOSA[2]); p.ret(80, 74, 12, 2, IDOSA[3]); p.ret(80, 77, 12, 1, IDOSA[0]); p.ret(80, 81, 12, 1, IDOSA[0])
    t.cola(camada(caj)); return t

def maria():
    t = Tela(96, 96); fundo(t, "vinho")
    t.cola(camada(lambda p: (p.curva([(20, 20), (10, 44), (14, 70), (10, 96), (32, 96), (36, 60), (40, 26)], "#1b1640"), [p.curva([(12 + (k % 2) * 3, 56 + k * 9), (18, 52 + k * 9), (28, 56 + k * 9), (26, 64 + k * 9), (15, 65 + k * 9)], "#2b2a62" if k % 2 else "#1b1640") for k in range(5)], [p.linha(16, 58 + k * 9, 24, 62 + k * 9, "#4a49a0", 1) for k in range(5)])))
    ombros(t, ("#7a1434", "#b3203c", "#E51F3A"), 36); pescoco(t, MORENA); correias(t)
    rosto(t, MORENA, forma=[(31, 34), (31, 50), (34, 61), (43, 71), (53, 74), (61, 69), (67, 59), (69, 45), (67, 32), (50, 26)], boca="batom", bravo=0)
    for cx in (45, 61): t.px(cx - 6 if cx == 45 else cx + 6, 46, K); t.px(cx - 6 if cx == 45 else cx + 6, 45, K)
    def cab(p):
        m = p.curva([(24, 58), (19, 36), (26, 14), (46, 5), (66, 10), (76, 26), (75, 46), (70, 52), (69, 38), (60, 27), (46, 30), (36, 38), (32, 52), (30, 62)], "#1b1640")
        for a in ((30, 30, 44, 14), (34, 34, 52, 18), (50, 12, 66, 20), (56, 18, 71, 32), (24, 44, 28, 28)): p.linha(*a, "#3b3a78", 2); p.linha(a[0] + 1, a[1] - 1, a[2] + 1, a[3] - 1, "#5a57a0", 1)
    t.cola(camada(cab))
    def flor(p):
        for k in range(6): a = k / 6 * math.tau; p.disco(26 + math.cos(a) * 6, 26 + math.sin(a) * 6, 4.5, "#E51F3A" if k % 2 else "#ff5a5a")
        p.disco(26, 26, 3.5, "#8c1434"); p.disco(26, 25, 2, "#FFD154")
    t.cola(camada(flor)); lenco_p(t, ponta=False); t.cola(camada(lambda p: (p.disco(30, 62, 2, "#FFD154")))); return t

def ze():
    t = Tela(96, 96); fundo(t, "roxo"); ombros(t, ("#8a5a30", "#c98a3a", "#FFD154"), 34, 78); pescoco(t, MORENA); correias(t, False)
    rosto(t, MORENA, forma=[(31, 36), (31, 52), (34, 64), (43, 72), (53, 74), (62, 70), (68, 61), (69, 46), (67, 34), (50, 28)], boca="sorriso", olho_h=7)
    t.cola(camada(lambda p: p.poli([(29, 30), (71, 28), (72, 40), (68, 44), (65, 37), (60, 41), (55, 35), (50, 43), (44, 36), (39, 44), (35, 38), (32, 50), (29, 42)], "#1b1640")))
    def ch(p):
        m = p.curva([(28, 32), (30, 14), (42, 5), (60, 5), (71, 14), (73, 31)], "#f3dcb4"); yy, xx = np.mgrid[0:96, 0:96]; p.a[m & ((xx + yy) % 5 == 0)] = cor("#d8b48a"); p.a[m & ((xx - yy) % 7 == 0) & (xx < 46)] = cor("#b98a5a"); p.a[m & (yy > 21) & (yy < 28)] = cor("#713349"); p.a[m & (yy == 21)] = cor("#B94846")
        a = p.curva([(4, 36), (20, 28), (50, 27), (80, 27), (94, 34), (82, 38), (50, 36), (20, 40)], "#e6c894"); p.a[a & ((xx * 2 + yy) % 6 == 0)] = cor("#b98a5a"); p.a[a & ~np.roll(a, 1, 0)] = cor("#fff0ce"); p.a[a & ~np.roll(a, -2, 0)] = cor("#8d6a58")
        for x in (12, 33, 58, 80): p.linha(x, 38, x + 2, 42, "#d8b48a", 1)
    t.cola(camada(ch))
    def pol(p): p.ret(76, 74, 14, 13, MORENA[2]); p.ret(78, 62, 5, 13, MORENA[2]); p.ret(78, 62, 5, 2, MORENA[3]); p.ret(76, 77, 14, 1, MORENA[0]); p.ret(76, 81, 14, 1, MORENA[0]); p.ret(76, 85, 14, 1, MORENA[0]); p.ret(79, 88, 12, 8, "#c98a3a"); p.px(80, 70, "#2E70CC"); p.px(81, 72, "#2E70CC"); p.ret(85, 75, 3, 1, "#2E70CC")
    t.cola(camada(pol)); return t

def padre():
    t = Tela(96, 96); fundo(t, "roxo"); ombros(t, ("#120d28", "#241d44", "#3f3568"), 42, 77); pescoco(t, IDOSA)
    t.cola(camada(lambda p: p.curva([(26, 34), (25, 52), (29, 58), (35, 50), (34, 36)], "#8b83a8")))
    rosto(t, IDOSA, idade=1, sobr="#4d3644", boca="neutra", olho_h=5)
    t.cola(camada(lambda p: (p.ret(40, 76, 20, 6, "#fff9ed"), p.ret(40, 80, 20, 2, "#c9c3da"), p.ret(46, 76, 8, 6, "#171230"))))
    for y in (86, 92): t.disco(51, y, 1.2, "#5a4a8c")
    def ch(p):
        m = p.curva([(30, 30), (31, 13), (42, 6), (60, 6), (69, 13), (71, 30)], "#e6c49a"); yy, xx = np.mgrid[0:96, 0:96]; B = BAYER4[yy % 4, xx % 4]; p.a[m & (xx < 42 + B * 8)] = cor("#b98d68"); p.a[m & (xx > 58 - B * 6) & (yy < 18)] = cor("#fbe6c2"); p.a[m & (yy > 21) & (yy < 28)] = cor("#4d2f44")
        a = p.curva([(2, 33), (18, 27), (50, 25), (82, 26), (95, 31), (84, 39), (50, 37), (18, 41)], "#e6c49a"); p.a[a & ~np.roll(a, 2, 0)] = cor("#fbe6c2"); p.a[a & ~np.roll(a, -4, 0)] = cor("#8d6450"); p.a[a & (xx < 20 + B * 8)] = cor("#b98d68")
    t.cola(camada(ch))
    def cr(p): p.ret(49, 80, 5, 16, "#FFD154"); p.ret(43, 85, 17, 4, "#FFD154"); p.ret(49, 80, 1, 16, "#fff0ce"); p.ret(43, 85, 17, 1, "#fff0ce"); p.ret(53, 89, 1, 7, "#b98a2c")
    t.linha(38, 78, 50, 82, "#d9a54e", 1); t.linha(64, 78, 53, 82, "#d9a54e", 1); t.cola(camada(cr)); return t

def celina():
    t = Tela(96, 96); fundo(t, "roxo")
    t.cola(camada(lambda p: (p.disco(24, 22, 12, "#a9a2c0"), p.disco(26, 20, 8, "#d9d4e8"), p.linha(16, 24, 30, 14, "#8b83a8", 1), p.linha(18, 28, 32, 20, "#8b83a8", 1))))
    ombros(t, ("#442761", "#6a3a88", "#8f58b0"), 38); pescoco(t, ESCURA)
    rosto(t, ESCURA, idade=1, sobr="#c9c3da", boca="neutra", olho_h=5)
    def cab(p):
        m = p.curva([(25, 56), (22, 36), (30, 16), (48, 9), (66, 14), (75, 30), (74, 48), (70, 44), (66, 32), (54, 27), (42, 32), (34, 42), (32, 54)], "#c9c3da"); yy, xx = np.mgrid[0:96, 0:96]; B = BAYER4[yy % 4, xx % 4]; p.a[m & (xx < 34 + B * 8)] = cor("#8b83a8")
        for a in ((30, 34, 46, 14), (36, 34, 54, 14), (46, 28, 62, 16), (58, 27, 70, 26)): p.linha(*a, "#f2effa", 1); p.linha(a[0] + 2, a[1] + 1, a[2] + 2, a[3] + 2, "#8b83a8", 1)
    t.cola(camada(cab))
    for cx in (45, 62):
        for k in range(48): a = k / 48 * math.tau; t.px(cx + math.cos(a) * 8, 50 + math.sin(a) * 7.4, "#241740"); 
        for k in range(10): a = math.pi * 1.1 + k / 10 * 1.2; t.px(cx + math.cos(a) * 7, 50 + math.sin(a) * 6.4, "#fff9ed")
    t.ret(53, 48, 2, 1, "#241740"); t.linha(37, 48, 30, 46, "#241740", 1)
    def ram(p):
        p.linha(78, 96, 84, 48, "#286055", 2)
        for k in range(8):
            x, y = 79 + k * .8, 86 - k * 5
            for s, c, l in ((-1, "#429B8E", "#87D9BA"), (1, "#58C447", "#a7d977")): p.poli([(x, y), (x + s * 5, y - 7), (x + s * 11, y - 7), (x + s * 7, y - 1)], c); p.linha(x, y, x + s * 8, y - 5, l, 1)
        p.ret(74, 82, 12, 12, ESCURA[2]); p.ret(74, 82, 12, 2, ESCURA[3]); p.ret(74, 86, 12, 1, ESCURA[0]); p.ret(74, 90, 12, 1, ESCURA[0])
    t.cola(camada(ram)); return t

def ronaldo():
    t = Tela(96, 96); fundo(t, "vinho")
    def sc(p): 
        m = p.curva([(2, 96), (0, 66), (8, 46), (24, 42), (38, 58), (42, 96)], "#b07a50"); yy, xx = np.mgrid[0:96, 0:96]; B = BAYER4[yy % 4, xx % 4]; p.a[m & (np.hypot(xx - 22, yy - 56) < 14 + B * 6)] = cor("#d3a06c"); p.a[m & (xx < 8 + B * 6)] = cor("#7d5040"); p.linha(14, 50, 20, 70, "#7d5040", 1); p.linha(28, 48, 26, 66, "#7d5040", 1)
    t.cola(camada(sc)); ombros(t, ("#9c7458", "#d8b48a", "#f3dcb4"), 42); pescoco(t, MORENA); t.cola(camada(lambda p: p.linha(26, 78, 34, 98, "#6b3a30", 6)))
    rosto(t, MORENA, sobr="#1b1230", boca="neutra", olho_h=5)
    def barba(p):
        m = p.curva([(28, 50), (30, 68), (38, 82), (52, 87), (64, 81), (71, 68), (72, 50), (67, 58), (61, 61), (52, 62), (43, 61), (36, 58)], "#1f1636"); r = np.random.RandomState(2)
        for _ in range(26): x, y = r.randint(32, 70), r.randint(60, 84); p.linha(x, y, x + 1, y + 3, "#3b2b5a", 1) if m[y, x] else None
    t.cola(camada(barba)); t.ret(48, 68, 11, 2, "#9a3f40"); t.ret(49, 68, 8, 1, "#c86a58"); t.cola(camada(lambda p: p.curva([(42, 64), (52, 61), (63, 64), (60, 67), (52, 65), (46, 67)], "#1f1636"), False))
    def ch(p):
        m = p.curva([(30, 32), (31, 15), (40, 8), (50, 11), (62, 8), (70, 15), (72, 32)], "#a4573a"); yy, xx = np.mgrid[0:96, 0:96]; B = BAYER4[yy % 4, xx % 4]; p.a[m & (xx < 42 + B * 8)] = cor("#713349"); p.a[m & (xx > 58 - B * 5) & (yy < 20)] = cor("#d07a50"); p.a[m & (yy > 23) & (yy < 30)] = cor("#33203a")
        a = p.curva([(10, 36), (22, 29), (50, 27), (80, 28), (90, 34), (80, 40), (50, 38), (22, 42)], "#a4573a"); p.a[a & ~np.roll(a, 2, 0)] = cor("#d07a50"); p.a[a & ~np.roll(a, -3, 0)] = cor("#5a2a38")
    t.cola(camada(ch))
    def pt(p): p.ret(74, 70, 18, 22, "#E86B3D"); p.ret(76, 73, 14, 16, "#FFD154"); p.ret(76, 73, 4, 16, "#fff0ce"); p.ret(73, 66, 20, 5, "#c9c3da"); p.ret(73, 66, 20, 1, "#ffffff"); p.ret(72, 84, 22, 9, MORENA[2]); p.ret(72, 84, 22, 2, MORENA[3]); p.ret(72, 88, 22, 1, MORENA[0])
    t.cola(camada(pt)); return t

def coronel():
    t = Tela(96, 96); fundo(t, "vinho")
    t.cola(camada(lambda p: (p.curva([(0, 96), (2, 78), (18, 70), (40, 74), (58, 76), (80, 72), (96, 82), (96, 100), (50, 104)], "#b01c34"), p.linha(8, 82, 16, 96, "#74122e", 3), p.linha(24, 78, 28, 96, "#E51F3A", 2), p.linha(84, 78, 82, 96, "#74122e", 3))))
    ombros(t, ("#331a2c", "#5a3436", "#8a5040"), 28, 80); correias(t); pescoco(t, MORENA)
    t.cola(camada(lambda p: p.curva([(25, 34), (24, 54), (29, 62), (36, 52), (34, 38)], "#3a2434")))
    rosto(t, ("#5f3034", "#96563f", "#c58255", "#e6ae7c"), forma=[(29, 34), (29, 52), (32, 66), (40, 75), (53, 77), (65, 72), (71, 60), (71, 44), (69, 32), (50, 26)], idade=1, sobr="#17101e", bravo=5, boca="firme", olho_h=4)
    def big(p): p.curva([(33, 66), (40, 61), (49, 62), (53, 63), (57, 62), (66, 61), (73, 66), (76, 63), (72, 72), (63, 70), (54, 67), (45, 70), (34, 72), (30, 63)], "#17101e"); p.linha(40, 64, 48, 65, "#4a3348", 1); p.linha(58, 65, 67, 64, "#4a3348", 1)
    t.cola(camada(big)); chapeu_couro(t, 3)
    t.linha(64, 54, 68, 64, "#8f4a3e", 1); return t

R = {"severino": severino, "severino_ouro": lambda: severino(True), "antonio": antonio, "maria": maria, "ze": ze, "padre": padre, "celina": celina, "ronaldo": ronaldo, "coronel": coronel}
def gera():
    ts = []
    for n, f in R.items(): t = f(); t.salva(f"interfaces/retratos/{n}.png"); ts.append(t)
    # HUD: recorte circular 34x34 reduzido à mão pela cabeça do jogo
    from severino import CABECA, CHAPEU_OURO
    for n, o in (("severino", 0), ("severino_ouro", 1)):
        h = Tela(38, 38); h.disco(18.5, 18.5, 18, K); h.disco(18.5, 18.5, 17, "#fff0ce"); h.disco(18.5, 18.5, 15.5, "#2c1d62"); c = Tela(28, 20); c.matriz(0, 0, CABECA); o and c.troca(CHAPEU_OURO); b = Tela(38, 38); b.ret(10, 28, 18, 4, PAL["r"]); b.ret(12, 28, 8, 1, PAL["R"]); b.ret(12, 32, 14, 3, "#6b3a30"); b.contorno(); b.cola(c, 5, 8); yy, xx = np.mgrid[0:38, 0:38]; b.a[(np.hypot(xx - 18.5, yy - 18.5) > 15.5)] = 0; h.cola(b); h.salva(f"interfaces/hud/rosto_{n}.png")
    prova(ts, "retratos.png", 4, 5)
if __name__ == "__main__": gera()
