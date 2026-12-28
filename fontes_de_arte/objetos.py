"""Objetos de cena, mecanismos, ícones, interface, logotipo e ícone do executável."""
import math, sys
from pincel import *
from fundos import cacto, roda_vento
from retratos import estrela, chapeu_couro
OB = "cenarios/objetos/"; PV = []; TAU = math.tau
MAD = ["#2a1626", "#54303a", "#84452f", "#c07a4a", "#eab070"]; LAT = ["#5c3a2a", "#a87830", "#FFD154", "#fff0ce"]; FER = ["#241740", "#4d3a68", "#8b83a8", "#c9c3da"]

def T(w, h, f, cont=True):
    p = Tela(w, h); f(p)
    if not cont: return p
    o = Tela(w, h); o.cola(p, 1, 1); return o.contorno()   # margem para o contorno não ser cortado
def folha(nome, fw, fh, anims, pasta=OB):
    fo = Folha(fw, fh, 12)
    for n, (q, fps, lp) in anims.items(): fo.anim(n, q, fps, lp); PV.extend(q[:3])
    fo.salva(pasta + nome)
def unico(nome, t, pasta=OB): t.salva(pasta + nome + ".png"); PV.append(t)

def fita(p, x, y, comp, fase, dirx=1, dy=.35, esp=3, c=("#8c1434", "#E51F3A", "#ff6a5e")):
    """fita bifurcada ao vento"""
    for i in range(comp):
        u = i / comp; yy = y + math.sin(fase + i * .5) * (0.4 + 1.6 * u) + i * dy; fenda = u > .66
        for w in range(esp + 1):
            if fenda and w == esp // 2 + (i % 2 == 0) * 0: continue
            p.px(x + dirx * i, yy + w, c[2] if w == 0 else c[0] if w == esp else c[1])

# ---------------------------------------------------------------- mecanismos
def argola(fase, brilho=False):
    def f(p):
        fita(p, 14, 17, 11, fase, 1, .5)
        for k in range(60): a = k / 60 * TAU; p.disco(12 + math.cos(a) * 6, 10 + math.sin(a) * 6, 1.3, LAT[2] if math.sin(a - .9) < -.2 else LAT[1])
        for k in range(14): a = 3.4 + k * .1; p.px(12 + math.cos(a) * 6, 10 + math.sin(a) * 6, LAT[3])
        p.ret(10, 0, 4, 4, FER[1]); p.ret(10, 0, 4, 1, FER[2]); p.ret(11, 15, 4, 4, "#E51F3A"); p.px(12, 16, "#ff6a5e")
    t = T(28, 28, f)
    if brilho:
        m = t.mascara(); v = Tela(28, 28); v.a = t.a.copy(); v.contorno("#FFF0CE"); t = v
        for k in range(4): a = fase + k * TAU / 4; t.px(12 + math.cos(a) * 11, 10 + math.sin(a) * 11, "#fff9ed")
    return t

def mecanismos():
    folha("argola", 28, 28, {"normal": ([argola(-i * TAU / 6) for i in range(6)], 8, True), "alvo": ([argola(-i * TAU / 6, True) for i in range(6)], 12, True)})
    def trava(sol, br=0):   # trava de comporta: alavanca sobre base de ferro
        def f(p):
            p.ret(6, 20, 20, 8, FER[1]); p.ret(6, 20, 20, 1, FER[3]); p.ret(6, 27, 20, 1, FER[0]); p.disco(16, 20, 5, FER[2]); p.disco(16, 20, 2, LAT[1]); a = -.7 if not sol else .75; p.linha(16, 20, 16 + math.sin(a) * 16, 20 - math.cos(a) * 16, MAD[3], 3); p.disco(16 + math.sin(a) * 16, 20 - math.cos(a) * 16, 3, LAT[2] if not sol else LAT[1])
            for x in (8, 23): p.px(x, 23, FER[3]); p.px(x, 25, FER[0])
            if not sol: fita(p, 5, 8, 8, br, -1, .5, 2)
        return T(32, 30, f)
    folha("trava", 32, 30, {"presa": ([trava(False, -i) for i in range(4)], 7, True), "solta": ([trava(True)], 1, False)})
    def valvula(a, cor0=2):
        def f(p):
            p.ret(0, 16, 40, 9, FER[1]); p.ret(0, 16, 40, 2, FER[2]); p.ret(0, 23, 40, 2, FER[0]); p.ret(15, 12, 10, 16, FER[1]); p.ret(15, 12, 10, 1, FER[3])
            for k in range(50): b = k / 50 * TAU; p.disco(20 + math.cos(b) * 10, 14 + math.sin(b) * 10, 1.4, "#E51F3A" if math.sin(b - .9) > -.3 else "#ff6a5e")
            for k in range(4): b = a + k * TAU / 4; p.linha(20, 14, 20 + math.cos(b) * 9, 14 + math.sin(b) * 9, "#8c1434", 2)
            p.disco(20, 14, 2.6, LAT[2])
        return T(40, 30, f)
    folha("valvula", 40, 30, {"presa": ([valvula(0)], 1, False), "gira": ([valvula(i * TAU / 24) for i in range(6)], 14, True), "solta": ([valvula(.4)], 1, False)})
    # cata-vento interativo
    c = dict(e="#3d2348", m="#713349", l="#F78650", j="#000")
    folha("roda", 72, 72, {"parada": ([T(72, 72, lambda p: roda_vento(p, 36, 36, 32, .12, dict(e="#54303a", m="#a4573a", l="#eab070")))], 1, False), "gira": ([T(72, 72, lambda p, i=i: roda_vento(p, 36, 36, 32, .12 + i * TAU / 8 / 6, dict(e="#54303a", m="#a4573a", l="#eab070"))) for i in range(6)], 12, True)})
    def torre(p):
        h = 128; cx = 30
        for s in (-1, 1): p.linha(cx + s * 4, 2, cx + s * 24, h, MAD[2], 3); p.linha(cx + s * 4 + 1, 2, cx + s * 24 + 1, h, MAD[3], 1)
        for k in range(5):
            y0, y1 = 8 + k * 24, 32 + k * 24; a0, a1 = 4 + 20 * y0 / h, 4 + 20 * y1 / h; p.linha(cx - a0, y0, cx + a1, y1, MAD[1], 1); p.linha(cx + a0, y0, cx - a1, y1, MAD[1], 1); p.linha(cx - a1, y1, cx + a1, y1, MAD[2], 2)
    unico("torre_vento", T(60, 130, torre))
    def bomba(p): p.ret(8, 34, 24, 6, FER[1]); p.ret(14, 14, 11, 22, FER[1]); p.ret(14, 14, 3, 22, FER[0]); p.ret(22, 14, 2, 22, FER[2]); p.ret(12, 10, 15, 5, FER[2]); p.ret(12, 10, 15, 1, FER[3]); p.linha(20, 10, 34, 2, MAD[3], 3); p.ret(24, 20, 10, 4, FER[1]); p.ret(31, 20, 4, 7, FER[2]); p.ret(14, 28, 11, 1, "#a4573a")
    unico("bomba", T(40, 42, bomba))
    def lata(p, n=0):
        p.ret(3, 6, 12, 13, FER[2]); p.ret(3, 6, 3, 13, FER[1]); p.ret(12, 6, 2, 13, FER[3]); p.ret(3, 10, 12, 1, FER[1]); p.linha(3, 6, 9, 1, FER[1], 1); p.linha(14, 6, 9, 1, FER[1], 1)
        if n: p.ret(4, 6, 10, 2, "#87D9BA"); p.px(6, 6, "#fff9ed")
    unico("lata", T(20, 20, lata)); unico("lata_cheia", T(20, 20, lambda p: lata(p, 1)))
    # telha que cede
    def telha(d=0, q=0):
        def f(p):
            for k in range(4):
                x = k * 8 + (d if k % 2 else -d) * .5; p.ret(x, 1 + q, 8, 8, "#B94846"); p.ret(x, 1 + q, 8, 1, "#F78650"); p.ret(x + 1, 2 + q, 2, 6, "#dd6345"); p.ret(x + 6, 2 + q, 2, 7, "#713349"); p.ret(x + 1, 9 + q, 6, 1, "#713349"); p.ret(x, 1 + q, 1, 8, K)
            if q > 0: p.linha(10, 1 + q, 14, 9 + q, K, 1); p.linha(20, 9 + q, 24, 2 + q, K, 1)
        return T(34, 14, lambda p: f(_desl(p)))
    def _desl(p): return p
    folha("telha", 34, 14, {"firme": ([telha()], 1, False), "range": ([telha(1), telha(-1, 1), telha(1, 1), telha(0, 1)], 16, True)})
    # sino e corda
    def sino(a):
        def f(p):
            cx, cy = 24, 4; ca, sa = math.cos(a), math.sin(a); P = lambda x, y: (cx + x * ca - y * sa, cy + x * sa + y * ca)
            p.poli([P(-5, 4), P(5, 4), P(8, 10), P(10, 24), P(15, 31), P(-15, 31), P(-10, 24), P(-8, 10)], LAT[1]); p.poli([P(1, 5), P(5, 5), P(8, 12), P(9, 24), P(13, 30), P(5, 30)], LAT[2]); p.linha(*P(6, 10), *P(8, 26), LAT[3], 1); p.linha(*P(-9, 24), *P(9, 24), LAT[0], 1); p.linha(*P(-14, 30), *P(14, 30), LAT[0], 2); p.disco(*P(0, 2), 3, FER[2])
        return T(48, 44, f)
    folha("sino", 48, 44, {"parado": ([sino(0)], 1, False), "toca": ([sino(math.sin(i / 8 * TAU) * .5) for i in range(8)], 10, True)})
    def corda(p):
        for y in range(0, 64): p.ret(3 + (y // 2) % 2, y, 3, 1, "#e9c9a6" if y % 4 < 2 else "#b98256")
        p.ret(1, 56, 8, 7, "#b98256"); p.ret(1, 56, 8, 1, "#f3dcb4"); p.ret(2, 62, 6, 2, "#8c1434")
    unico("corda", T(10, 66, corda))
    # bica
    def bica(p): p.ret(0, 6, 22, 7, FER[1]); p.ret(0, 6, 22, 2, FER[3]); p.ret(18, 6, 7, 13, FER[1]); p.ret(18, 6, 2, 13, FER[2]); p.ret(16, 17, 11, 4, FER[2]); p.ret(16, 17, 11, 1, FER[3]); p.ret(6, 3, 5, 13, LAT[1]); p.ret(6, 3, 5, 1, LAT[3])
    unico("bica", T(30, 24, bica))
    def tanque(cheio):
        def f(p):
            p.ret(1, 6, 62, 18, "#5d3150"); p.ret(1, 6, 62, 3, "#c77a58"); p.ret(1, 6, 62, 1, "#ffd9a0"); r = np.random.RandomState(3)
            for y in (10, 16, 21): p.ret(1, y, 62, 1, "#3a2148")
            for y in (11, 17): 
                for x in range(4 + (y % 2) * 7, 62, 13): p.ret(x, y, 1, 5, "#3a2148"); p.ret(x + 1, y, 10, 1, "#8a4a55")
            p.ret(5, 3, 54, 4, "#2E70CC" if cheio else "#20123a"); cheio and (p.ret(5, 3, 54, 1, "#87D9BA"), p.ret(12, 4, 10, 1, "#D4D9FF"), p.ret(36, 5, 14, 1, "#87D9BA"))
        return T(64, 26, f)
    unico("tanque_seco", tanque(0)); unico("tanque_cheio", tanque(1))
    # comporta: moldura e folha móvel separadas
    def moldura(p):
        for x in (0, 60): p.ret(x, 0, 12, 128, "#312a6a"); p.ret(x, 0, 3, 128, "#1f1a48"); p.ret(x + 9, 0, 3, 128, "#6a5cb0"); [p.ret(x, y, 12, 2, "#120e2c") for y in range(14, 128, 16)]; [p.px(x + 6, y, FER[3]) for y in range(8, 128, 16)]
        p.ret(0, 0, 72, 14, "#4a3f8c"); p.ret(0, 0, 72, 2, "#D4D9FF"); p.ret(0, 12, 72, 2, "#1f1a48"); [p.disco(x, 7, 2, FER[3]) for x in (8, 26, 46, 64)]
    def folha_c(p):
        p.ret(0, 0, 48, 112, FER[1]); 
        for y in range(4, 112, 18): p.ret(0, y, 48, 3, FER[2]); p.ret(0, y + 3, 48, 1, FER[0]); [p.disco(x, y + 1, 1.2, FER[3]) for x in (6, 24, 42)]
        for x in (14, 33): p.ret(x, 0, 2, 112, FER[0]); p.ret(x + 2, 0, 1, 112, FER[2])
        r = np.random.RandomState(6)
        for _ in range(40): x, y = r.randint(1, 45), r.randint(4, 108); p.ret(x, y, 1, r.randint(2, 7), "#8f4a3e")
        p.disco(24, 52, 11, "#8c1434"); p.disco(24, 52, 9, "#E51F3A"); estrela_p(p, 24, 52, 7, "#FFD154")
    unico("comporta_moldura", T(74, 130, moldura)); unico("comporta_folha", T(50, 114, folha_c))
    def porta(p): 
        p.ret(0, 0, 14, 48, FER[1]); p.ret(0, 0, 3, 48, FER[0]); p.ret(11, 0, 2, 48, FER[3]); [p.ret(0, y, 14, 2, FER[0]) for y in range(6, 48, 10)]; [p.px(7, y, LAT[2]) for y in range(3, 48, 10)]
    unico("portao", T(16, 50, porta))
    def escada(p): [p.ret(x, 0, 3, 16, MAD[2]) for x in (1, 12)]; [p.ret(1, y, 14, 3, MAD[3]) for y in (2, 10)]; [p.ret(1, y, 14, 1, MAD[4]) for y in (2, 10)]
    unico("escada", T(16, 16, escada, False))
    def poleiro(p): p.ret(12, 6, 6, 58, MAD[1]); p.ret(12, 6, 2, 58, MAD[0]); p.ret(17, 6, 1, 58, MAD[3]); p.ret(0, 6, 30, 5, MAD[2]); p.ret(0, 6, 30, 1, MAD[4]); p.linha(4, 11, 13, 20, MAD[1], 2); p.linha(26, 11, 17, 20, MAD[1], 2)
    unico("poleiro", T(32, 66, poleiro))

def estrela_p(p, x, y, r, c):
    pts = []
    for k in range(10): a = -math.pi / 2 + k * math.pi / 5; q = r if k % 2 == 0 else r * .42; pts.append((x + .5 + math.cos(a) * q, y + .5 + math.sin(a) * q))
    p.poli(pts, c)

# ---------------------------------------------------------------- cenário
def decor():
    R2 = np.random.RandomState
    def verde(n, h, s):
        t = cacto(dict(e="#193640", m="#286055", l="#7fb36a"), h, s); m = (t.a == np.array(cor("#286055"))).all(-1); t.a[m & np.roll(m, 3, 1) & (np.indices(m.shape)[1] % 3 == 0)] = cor("#1f5048"); t.contorno()
        t.disco(21, 3, 2, "#ff9ec0"); t.px(21, 3, "#FFD154"); unico(n, t)
    verde("mandacaru_a", 72, 1); verde("mandacaru_b", 46, 4)
    def palma(p):
        for x, y, rx, ry, c in ((16, 25, 5, 7, "#286055"), (10, 16, 5, 7, "#3f8a50"), (22, 14, 5, 8, "#3f8a50"), (28, 21, 4, 6, "#286055"), (5, 22, 4, 5, "#286055"), (17, 6, 4, 5, "#58a84e")):
            p.elipse(x, y, rx, ry, c); p.elipse(x + 1, y - 2, rx - 2, ry - 3, "#7fb36a" if c != "#286055" else "#3f8a50")
            for k in range(3): p.px(x - 2 + k * 2, y + (k % 2) * 2, "#fff9ed")
        for x, y in ((17, 0), (23, 5), (10, 8)): p.disco(x, y + 1, 1.5, "#E51F3A")
    unico("palma", T(34, 34, palma))
    def arb(p, s=0):
        r = R2(s + 3)
        for k in range(9): a = -math.pi * (.12 + .76 * k / 8); l = r.uniform(10, 18); x, y = 18 + math.cos(a) * l, 22 + math.sin(a) * l; p.linha(18, 22, x, y, "#8d6a58" if k % 2 else "#54303a", 1); p.ret(x - 1, y - 1, 3, 2, "#b98a5a" if k % 3 else "#d9a54e")
    unico("arbusto", T(38, 24, arb))
    def pedra(p): p.curva([(2, 18), (5, 7), (15, 2), (26, 6), (30, 18)], "#713349"); p.curva([(12, 5), (18, 3), (26, 8), (28, 15), (20, 10)], "#B94846"); p.linha(13, 4, 22, 4, "#F78650", 1); p.linha(10, 12, 14, 17, "#442761", 1)
    unico("pedra", T(34, 20, pedra))
    def cav(p): p.elipse(12, 6, 5, 5, "#fff0ce"); p.ret(9, 9, 6, 7, "#fff0ce"); p.ret(9, 9, 2, 7, "#d8b48a"); p.linha(7, 5, 1, 1, "#d8b48a", 2); p.linha(17, 5, 23, 1, "#d8b48a", 2); p.ret(8, 6, 3, 3, K); p.ret(14, 6, 3, 3, K); p.px(11, 13, K); p.px(13, 13, K)
    unico("caveira_boi", T(26, 18, cav))
    def cerca(p): 
        for x in (2, 18, 34): p.ret(x, 2, 4, 22, MAD[2]); p.ret(x, 2, 1, 22, MAD[1]); p.ret(x + 3, 2, 1, 22, MAD[3]); p.ret(x + 1, 0, 2, 2, MAD[3])
        for y in (7, 15): p.ret(0, y, 40, 3, MAD[2]); p.ret(0, y, 40, 1, MAD[4])
    unico("cerca", T(42, 26, cerca))
    def arame(p):
        for x in (3, 36): p.ret(x, 0, 4, 28, MAD[2]); p.ret(x, 0, 1, 28, MAD[1]); p.ret(x + 3, 0, 1, 28, MAD[3])
        for y in (6, 14, 21):
            for x in range(0, 42): p.px(x, y + (x % 8 == 3) * -1 + math.sin(x * .2), FER[3])
    unico("arame", T(44, 30, arame, False))
    def caixote(p): 
        p.ret(0, 0, 22, 20, MAD[2]); [p.ret(0, y, 22, 1, MAD[1]) for y in (5, 10, 15)]; p.ret(0, 0, 22, 1, MAD[4]); p.ret(0, 0, 3, 20, MAD[3]); p.ret(19, 0, 3, 20, MAD[3]); p.linha(3, 18, 18, 2, MAD[3], 2)
    unico("caixote", T(24, 22, caixote))
    def barril(p): p.curva([(3, 2), (0, 12), (3, 23), (17, 23), (20, 12), (17, 2)], MAD[2]); p.ret(5, 2, 3, 21, MAD[3]); p.ret(14, 2, 3, 21, MAD[1]); p.ret(1, 6, 18, 2, FER[2]); p.ret(1, 17, 18, 2, FER[2]); p.ret(3, 1, 14, 1, MAD[4])
    unico("barril", T(22, 26, barril))
    def potes(p):
        for x, y, w, h, c, l in ((0, 8, 12, 14, "#a4573a", "#dd8f58"), (13, 4, 14, 18, "#B94846", "#F78650"), (28, 11, 10, 11, "#8a4a55", "#c77a58")): p.elipse(x + w / 2, y + h * .55, w / 2, h * .48, c); p.ret(x + 3, y, w - 6, 3, c); p.ret(x + 2, y, w - 4, 1, l); p.linha(x + w - 4, y + 5, x + w - 3, y + h - 6, l, 1); p.ret(x + 2, y + h * .5, w - 4, 1, "#fff0ce")
    unico("potes", T(40, 24, potes))
    # banca do Ronaldo, toldo da Maria
    def toldo(p, w, y, cs):
        for k in range(0, w, 8): p.ret(k, y, 8, 11, cs[(k // 8) % 2]); p.ret(k, y, 8, 1, "#fff9ed"); p.ret(k + 1, y + 11, 6, 2, cs[(k // 8) % 2]); p.ret(k, y + 8, 8, 2, cs[2 + (k // 8) % 2])
    def banca(p):
        for x in (3, 70): p.ret(x, 10, 3, 52, MAD[2]); p.ret(x + 2, 10, 1, 52, MAD[3])
        p.ret(0, 40, 76, 22, MAD[2]); p.ret(0, 40, 76, 3, MAD[4]); [p.ret(x, 43, 1, 19, MAD[1]) for x in range(8, 76, 9)]; p.ret(0, 60, 76, 2, MAD[1])
        for x, c in ((8, "#FFD154"), (19, "#E86B3D"), (30, "#FFD154")): p.ret(x, 30, 8, 10, c); p.ret(x + 1, 31, 2, 7, "#fff0ce"); p.ret(x - 1, 28, 10, 3, FER[3])
        p.ret(54, 24, 2, 16, LAT[1]); p.linha(44, 26, 66, 24, LAT[2], 1); [p.linha(x, 26, x - 3, 33, LAT[1], 1) or p.linha(x, 26, x + 3, 33, LAT[1], 1) or p.ret(x - 4, 33, 9, 2, LAT[2]) for x in (45, 65)]
        toldo(p, 76, 1, ("#E51F3A", "#fff0ce", "#8c1434", "#d8b48a"))
    unico("banca", T(78, 64, banca))
    def toldo2(p): 
        for x in (4, 84): p.ret(x, 8, 3, 56, MAD[2]); p.ret(x + 2, 8, 1, 56, MAD[3])
        toldo(p, 92, 1, ("#2E70CC", "#fff0ce", "#18265A", "#d8b48a"))
    unico("toldo", T(94, 66, toldo2))
    # varal de cordel
    def varal(p):
        for x in range(0, 96): p.px(x, 3 + 5 * math.sin(math.pi * x / 95), "#e9c9a6")
        r = R2(7)
        for k in range(6):
            x = 5 + k * 15; y = int(3 + 5 * math.sin(math.pi * (x + 5) / 95)); c = ["#f3dcb4", "#ffb0a0", "#a9d6e6", "#f3dcb4", "#ffe9a0", "#c9e0b0"][k]; p.ret(x, y + 1, 11, 15, c); p.ret(x + 9, y + 1, 2, 15, "#b98a5a"); p.ret(x + 2, y + 3, 6, 1, K); p.ret(x + 2, y + 6, 6, 7, "#4d2f44"); [p.px(x + 2 + r.randint(6), y + 6 + r.randint(7), c) for _ in range(14)]; p.ret(x + 4, y - 1, 2, 3, MAD[3])
    unico("varal", T(98, 28, varal, False))
    def bandeirinhas(p):
        cs = ["#E51F3A", "#FFD154", "#2E70CC", "#58C447", "#C771F5", "#E86B3D"]
        for x in range(0, 128): p.px(x, 1 + 9 * math.sin(math.pi * x / 127), "#e9c9a6")
        for k in range(12): x = 3 + k * 10.5; y = 2 + 9 * math.sin(math.pi * (x + 3) / 127); c = cs[k % 6]; p.ret(x, y, 7, 6, c); p.ret(x, y, 7, 1, "#fff9ed"); p.poli([(x, y + 5), (x + 7, y + 5), (x + 7, y + 10), (x + 3.5, y + 6.5), (x, y + 10)], c)
    unico("bandeirinhas", T(128, 24, bandeirinhas, False))
    def lampiao(p): p.ret(9, 12, 3, 52, MAD[1]); p.ret(11, 12, 1, 52, MAD[3]); p.ret(9, 12, 12, 2, MAD[2]); p.ret(17, 14, 1, 3, FER[2]); p.ret(13, 17, 9, 2, FER[1]); p.ret(14, 19, 7, 8, "#FFD154"); p.ret(16, 20, 3, 6, "#fff9ed"); p.ret(13, 27, 9, 2, FER[1]); p.ret(6, 62, 9, 2, MAD[0])
    unico("lampiao", T(24, 66, lampiao))
    def fog(i):
        def f(p):
            p.linha(4, 27, 22, 24, MAD[2], 3); p.linha(4, 24, 22, 27, MAD[1], 3); r = R2(i)
            for h, w, c in ((18, 13, "#E51F3A"), (14, 9, "#F78650"), (9, 6, "#FFD154"), (4, 3, "#fff9ed")): dx = math.sin(i * TAU / 6 + h) * 2; p.poli([(13 - w / 2, 24), (13 - w * .55, 24 - h * .4), (13 + dx - 1, 24 - h - (i * 7 % 3)), (13 + w * .5, 24 - h * .45), (13 + w / 2, 24)], c)
        return T(28, 30, f)
    folha("fogueira", 28, 30, {"arde": ([fog(i) for i in range(6)], 10, True)})
    def velas(p): [(p.ret(x, y, 4, 24 - y, "#fff0ce"), p.ret(x, y, 1, 24 - y, "#d8b48a"), p.ret(x + 1, y - 4, 2, 4, "#FFD154"), p.px(x + 1, y - 5, "#F78650")) for x, y in ((2, 12), (8, 8), (14, 14))]
    unico("velas", T(20, 26, velas))
    def bandeira(p):
        p.ret(0, 0, 24, 2, MAD[3]); p.ret(2, 2, 20, 44, "#b01c34"); p.ret(2, 2, 4, 44, "#74122e"); p.ret(18, 2, 2, 44, "#E51F3A"); p.poli([(2, 45), (22, 45), (22, 54), (12, 46), (2, 54)], "#b01c34"); p.disco(12, 20, 6, "#74122e"); estrela_p(p, 12, 20, 5, "#FFD154"); p.ret(4, 34, 16, 1, "#FFD154")
    unico("bandeira", T(26, 56, bandeira))
    def gaiola(p): p.ret(10, 0, 2, 10, FER[2]); p.curva([(3, 14), (11, 8), (19, 14), (19, 14)], FER[1]); [p.ret(x, 12, 1, 18, FER[2]) for x in range(3, 20, 4)]; p.ret(2, 30, 19, 3, FER[1]); p.ret(2, 30, 19, 1, FER[3])
    unico("gaiola", T(24, 36, gaiola))
    def cobertura(p):
        r = R2(8); p.ret(0, 0, 40, 30, "#312a6a"); p.ret(0, 0, 40, 2, "#D4D9FF"); p.ret(0, 2, 40, 2, "#8198DA")
        for y, o in ((4, 0), (13, 9), (22, 3)): p.ret(0, y + 8, 40, 1, "#120e2c"); [p.ret(x, y, 1, 9, "#120e2c") for x in range(o, 40, 17)]; [p.ret(x + 2, y + 1, 9, 1, "#6a5cb0") for x in range(o, 30, 17)]
    unico("cobertura", T(42, 32, cobertura))
    def cristal(p): p.poli([(8, 0), (13, 9), (9, 22), (6, 22), (2, 9)], "#7d4aa0"); p.poli([(8, 0), (13, 9), (9, 22), (8, 10)], "#C771F5"); p.linha(7, 3, 5, 10, "#fff9ed", 1); p.poli([(17, 8), (20, 14), (17, 22), (14, 22), (13, 14)], "#7d4aa0"); p.linha(17, 10, 16, 18, "#C771F5", 1)
    unico("cristal", T(24, 24, cristal))
    def placa(p): p.ret(13, 14, 4, 18, MAD[1]); p.ret(16, 14, 1, 18, MAD[3]); p.poli([(0, 3), (24, 3), (30, 9), (24, 15), (0, 15)], MAD[2]); p.ret(0, 3, 24, 1, MAD[4]); p.ret(4, 7, 14, 1, "#fff0ce"); p.ret(4, 10, 10, 1, "#fff0ce")
    unico("placa", T(32, 34, placa))
    def quadro(p): p.ret(0, 0, 34, 24, MAD[1]); p.ret(2, 2, 30, 20, "#f3dcb4"); p.ret(2, 2, 30, 1, "#fff9ed"); [p.ret(5, y, w, 1, "#4d2f44") for y, w in ((6, 20), (9, 24), (12, 16), (15, 22))]; p.disco(27, 17, 2.5, "#8c1434")
    unico("aviso", T(36, 26, quadro))

def casas():
    """fachadas caiadas em escala de jogo"""
    CAL = {"a": ("#fff0ce", "#d8b48a", "#a07a80", "#2E70CC", "#18265A"), "b": ("#ffd9b0", "#d99a7a", "#94586a", "#429B8E", "#193640"), "c": ("#f7c4c0", "#c98a9a", "#7e5078", "#E51F3A", "#8c1434")}
    def fachada(k, w, h, porta_x, janelas, tel=20):
        c0, c1, c2, d0, d1 = CAL[k]
        def f(p):
            b = p.h - 2; y0 = b - h; r = np.random.RandomState(w)
            p.ret(8, y0, w, h, c0); p.ret(8, y0, 8, h, c1); yy, xx = np.mgrid[0:p.h, 0:p.w]; B = BAYER4[yy % 4, xx % 4]; m = (xx >= 8) & (xx < 8 + w) & (yy >= y0) & (yy < b)
            p.a[m & (yy < y0 + 12) & ((yy - y0) / 14 < B)] = cor(c1); p.a[m & (yy > b - 14) & ((b - yy) / 16 < B)] = cor(c1); p.ret(8, b - 6, w, 6, c2); p.ret(8, b - 6, w, 1, c1)
            for _ in range(7):    # reboco caído
                x, y = r.randint(14, w - 12), r.randint(y0 + 10, b - 14); p.ret(x, y, 7, 4, "#b56c5a"); p.ret(x, y, 7, 1, "#8a4a55"); p.ret(x + 3, y + 2, 1, 2, "#8a4a55")
            x = 8 + porta_x; p.ret(x - 2, b - 38, 24, 38, c2); p.ret(x, b - 36, 20, 36, d0); p.ret(x, b - 36, 20, 2, d1); p.ret(x + 9, b - 36, 2, 36, d1); [p.ret(x + o, b - 31 + q, 6, 10, d1) for o in (2, 12) for q in (0, 14)]; p.px(x + 13, b - 18, "#FFD154")
            for jx in janelas: x = 8 + jx; p.ret(x - 2, b - 36, 20, 20, c2); p.ret(x, b - 34, 16, 16, "#3a2148"); p.ret(x + 9, b - 34, 7, 16, d0); p.ret(x, b - 34, 4, 16, d0); p.ret(x + 5, b - 32, 3, 12, "#ffc890"); p.ret(x - 3, b - 17, 22, 2, c0)
            # telhado colonial
            for y in range(tel):
                l = int((tel - y) * .55); x0 = l; x1 = w + 16 - l
                for x in range(x0, x1):
                    q = (x + (y // 6) * 3) % 6; p.px(x, y0 - tel + y + 3, "#F78650" if q == 1 and y % 6 < 4 else "#dd6345" if q in (0, 2) else "#B94846" if q in (3, 4) else "#713349")
                if y % 6 == 5: p.ret(x0, y0 - tel + y + 3, x1 - x0, 1, "#713349")
            p.ret(0, y0 + 3, w + 16, 2, "#442761"); p.ret(int(tel * .55), y0 - tel + 2, w + 16 - 2 * int(tel * .55), 2, "#FFBE78")
        return T(w + 18, h + tel + 6, f)
    unico("casa_a", fachada("a", 96, 56, 14, (46, 70))); unico("casa_b", fachada("b", 78, 50, 46, (12,))); unico("casa_c", fachada("c", 112, 60, 46, (12, 78), 24))
    def igreja(p):
        c0, c1, c2 = "#fff0ce", "#d8b48a", "#a07a80"; b = 158; yy, xx = np.mgrid[0:p.h, 0:p.w]; B = BAYER4[yy % 4, xx % 4]
        p.ret(10, b - 80, 100, 80, c0); p.curva([(8, b - 78), (22, b - 92), (38, b - 96), (48, b - 112), (60, b - 116), (72, b - 112), (82, b - 96), (98, b - 92), (112, b - 78), (60, b - 76)], c0); p.ret(10, b - 80, 14, 80, c1)
        for x in (10, 34, 82, 106): p.ret(x, b - 80, 4, 80, c1); p.ret(x + 3, b - 80, 1, 80, c2)
        p.ret(8, b - 82, 104, 4, "#E86B3D"); p.ret(8, b - 82, 104, 1, "#FFD154"); p.ret(8, b - 44, 104, 2, "#E86B3D"); p.ret(10, b - 8, 100, 8, "#2E70CC"); p.ret(10, b - 8, 100, 1, "#8198DA")
        p.ret(42, b - 150, 36, 40, c0); p.ret(42, b - 150, 6, 40, c1); p.poli([(38, b - 150), (60, b - 166 + 8), (82, b - 150)], "#E86B3D"); p.ret(50, b - 144, 20, 30, "#241740"); p.disco(60, b - 144, 10, "#241740"); p.ret(40, b - 112, 40, 3, "#E86B3D")
        p.ret(46, b - 34, 28, 34, "#713349"); p.disco(60, b - 34, 14, "#713349"); p.ret(49, b - 32, 10, 32, "#a4573a"); p.ret(61, b - 32, 10, 32, "#a4573a"); [p.ret(x, y, 5, 9, "#713349") for x in (51, 64) for y in (b - 28, b - 14)]
        for x in (20, 90): p.ret(x, b - 70, 10, 18, "#241740"); p.disco(x + 5, b - 70, 5, "#241740"); p.ret(x + 2, b - 66, 2, 12, "#ffc890"); p.ret(x + 6, b - 66, 2, 12, "#C771F5")
        p.disco(60, b - 62, 8, "#241740"); [p.linha(60, b - 62, 60 + math.cos(a) * 6, b - 62 + math.sin(a) * 6, "#C771F5" if i % 2 else "#ffc890", 2) for i, a in enumerate(np.linspace(0, TAU, 7)[:-1])]
    unico("igreja", T(122, 160, igreja))
    def torre_sino(p):
        c0, c1, c2 = "#d9b8c0", "#a8809c", "#6e4a78"; p.ret(4, 14, 88, 5, c0); p.ret(4, 14, 88, 1, "#fff0ce")
        for x in (6, 80): p.ret(x, 19, 10, 70, c0); p.ret(x, 19, 3, 70, c1); p.ret(x + 8, 19, 2, 70, "#fff0ce")
        p.poli([(0, 14), (48, -8), (96, 14)], "#B94846"); p.linha(8, 11, 48, 0, "#F78650", 1); p.ret(24, 19, 48, 3, MAD[2]); p.ret(24, 19, 48, 1, MAD[4])
    unico("campanario", T(98, 92, torre_sino))
    def arv(p):
        r = np.random.RandomState(12); p.linha(46, 96, 48, 52, MAD[1], 9); p.linha(49, 96, 50, 52, MAD[2], 3); p.linha(48, 66, 24, 42, MAD[1], 5); p.linha(48, 62, 74, 40, MAD[1], 5)
        bl = [(r.uniform(16, 80), r.uniform(16, 44), r.uniform(9, 15)) for _ in range(16)]
        for x, y, a in bl: p.disco(x, y, a, "#193640")
        for x, y, a in bl: p.disco(x + 1, y - 2, a * .8, "#286055")
        for x, y, a in bl: p.disco(x + 3, y - 4, a * .45, "#429B8E")
        for _ in range(260):
            x, y = r.randint(2, 92), r.randint(2, 58)
            if p.a[y, x, 3]: p.ret(x, y, 2, 1, ["#87D9BA", "#193640", "#429B8E", "#286055"][r.randint(4)])
    unico("juazeiro", T(96, 98, arv))
    # máscara de espessura para luz atravessando a copa
    t = Image.open(os.path.join(JOGO, OB, "juazeiro.png")); a = np.array(t); m = a[..., 3] > 0; e = np.zeros_like(a); d = np.zeros(m.shape); n = m.copy()
    for k in range(6): d[n] = k + 1; q = n.copy(); q[1:] &= n[:-1]; q[:-1] &= n[1:]; q[:, 1:] &= n[:, :-1]; q[:, :-1] &= n[:, 1:]; n = q
    e[..., 0] = np.clip(255 - d * 42, 0, 255) * m; e[..., 3] = 255 * m; Image.fromarray(e).save(os.path.join(JOGO, OB, "juazeiro_espessura.png"))

# ---------------------------------------------------------------- itens, partículas, ícones
def itens():
    def moeda(i): w = [6, 5, 3, 1, 3, 5][i]; return T(16, 16, lambda p: (p.elipse(7.5, 7.5, w, 6, LAT[1]), p.elipse(7.5 + .5, 7, max(w - 1, .6), 5, LAT[2]), w > 2 and (p.elipse(7.5, 7.5, w - 3, 3, LAT[1]), p.ret(8 - w // 2, 3, 2, 1, LAT[3]))))
    folha("moeda", 16, 16, {"gira": ([moeda(i) for i in range(6)], 9, True)})
    def matriz(p): p.ret(1, 2, 14, 12, MAD[2]); p.ret(1, 2, 14, 1, MAD[4]); p.ret(3, 4, 10, 8, MAD[0]); p.matriz(3, 4, "..C....C..\n.CCC..CCC.\n..C.CC.C..\nCCCCCCCCCC\n.C.C..C.C.\nCC.CCCC.CC")
    unico("matriz", T(17, 17, matriz)); unico("chapa", T(18, 14, lambda p: (p.ret(1, 1, 15, 11, "#b9714a"), p.ret(1, 1, 15, 1, "#f2b57f"), p.ret(3, 4, 10, 1, "#7d4238"), p.ret(3, 6, 8, 1, "#7d4238"), p.ret(3, 8, 9, 1, "#7d4238"), p.px(2, 2, "#fff9ed"))))
    ic = {}
    CO = ".KKK.KKK.\nKrRrKrrrK\nKRrrrrrrK\nKrrrrrrqK\n.KrrrrqK.\n..KrrqK..\n...KqK...\n....K...."
    ic["coracao"] = T(11, 10, lambda p: p.matriz(1, 1, CO), False); ic["coracao_vazio"] = T(11, 10, lambda p: p.matriz(1, 1, CO, {"r": "#2c1d62", "R": "#442761", "q": "#1d1444"}), False)
    ic["moeda"] = moeda(0); ic["folheto"] = T(16, 16, lambda p: (p.ret(3, 1, 10, 13, "#f3dcb4"), p.ret(11, 1, 2, 13, "#c99a6a"), p.ret(5, 3, 5, 1, "#4d2f44"), p.ret(5, 5, 5, 5, "#4d2f44"), p.px(6, 6, "#f3dcb4"), p.px(8, 8, "#f3dcb4"), p.ret(5, 12, 5, 1, "#4d2f44")))
    ic["lenco"] = T(16, 16, lambda p: (p.matriz(1, 3, "rrrrrrrrrrrrr\n.rRRrrrrrrrq.\n..rRrrrrrrq..\n...rrrrrrq...\n....rrrrq....\n.....rrq.....\n......q......")))
    ic["estrela"] = T(16, 16, lambda p: (p.disco(7.5, 7.5, 6.5, LAT[1]), p.disco(7.5, 7.5, 5.4, "#7d4238"), estrela_p(p, 7, 7, 5, LAT[2])))
    ic["dash"] = T(13, 13, lambda p: estrela_p(p, 6, 6, 5.4, "#fff9ed")); ic["dash_vazio"] = T(13, 13, lambda p: estrela_p(p, 6, 6, 5.4, "#442761"))
    ic["cristal"] = T(16, 16, lambda p: (p.poli([(7.5, 0), (13, 6), (7.5, 15), (2, 6)], "#C771F5"), p.poli([(7.5, 0), (7.5, 15), (2, 6)], "#e6b8ff"), p.linha(2, 6, 12, 6, "#fff9ed", 1)))
    ic["chapeu"] = T(18, 14, lambda p: (p.curva([(0, 10), (3, 4), (8, 1), (13, 3), (16, 10), (12, 8), (4, 8)], "#7a3a2c"), p.matriz(7, 3, ".W.\nWWW\nW.W")))
    ic["chapeu_ouro"] = T(18, 14, lambda p: (p.curva([(0, 10), (3, 4), (8, 1), (13, 3), (16, 10), (12, 8), (4, 8)], "#b9803a"), p.matriz(7, 3, ".W.\nWWW\nW.W"), [p.px(x, 8, "#FFD154") for x in range(3, 14, 2)]))
    ic["remendo"] = T(16, 16, lambda p: (p.ret(2, 2, 11, 11, "#2E70CC"), p.ret(2, 2, 11, 2, "#8198DA"), [p.px(x, y, "#fff9ed") for x in range(2, 13, 2) for y in (3, 11)], p.ret(6, 5, 3, 5, "#FFD154"), p.ret(5, 6, 5, 3, "#FFD154")))
    ic["matriz"] = T(17, 17, matriz); ic["chapa"] = T(18, 14, lambda p: (p.ret(1, 1, 15, 11, "#b9714a"), p.ret(1, 1, 15, 1, "#f2b57f"), p.ret(3, 4, 10, 1, "#7d4238"), p.ret(3, 6, 8, 1, "#7d4238"), p.ret(3, 8, 9, 1, "#7d4238")))
    ic["relogio"] = T(13, 14, lambda p: (p.disco(6, 7, 5, "#fff9ed"), p.ret(6, 4, 1, 4, K), p.ret(6, 7, 3, 1, K), p.ret(5, 0, 3, 2, "#fff9ed")))
    ic["cadeado"] = T(14, 14, lambda p: (p.ret(2, 6, 9, 7, LAT[1]), p.ret(2, 6, 9, 1, LAT[2]), p.ret(4, 1, 5, 1, FER[3]), p.ret(3, 2, 2, 4, FER[3]), p.ret(8, 2, 2, 4, FER[3]), p.ret(6, 8, 1, 3, K)))
    # ícones das configurações
    B = "#e9e2f6"
    def desenha(n, f): ic["cfg_" + n] = T(16, 16, f, False)
    desenha("tela", lambda p: (p.ret(1, 2, 14, 9, B), p.ret(2, 3, 12, 7, "#2c1d62"), p.ret(6, 11, 4, 2, B), p.ret(4, 13, 8, 1, B)))
    desenha("modo", lambda p: [p.ret(x, y, w, h, B) for x, y, w, h in ((1, 2, 4, 2), (1, 2, 2, 4), (11, 2, 4, 2), (13, 2, 2, 4), (1, 12, 4, 2), (1, 10, 2, 4), (11, 12, 4, 2), (13, 10, 2, 4), (6, 7, 4, 2))])
    desenha("vsync", lambda p: (p.ret(1, 3, 14, 10, B), p.ret(2, 4, 12, 8, "#2c1d62"), p.linha(3, 6, 5, 10, B), p.linha(7, 6, 5, 10, B), p.ret(9, 6, 4, 1, B), p.ret(9, 6, 1, 2, B), p.ret(9, 8, 4, 1, B), p.ret(12, 8, 1, 2, B), p.ret(9, 10, 4, 1, B)))
    desenha("brilho", lambda p: (p.disco(7.5, 7.5, 3, B), [p.linha(7.5 + math.cos(a) * 5, 7.5 + math.sin(a) * 5, 7.5 + math.cos(a) * 7, 7.5 + math.sin(a) * 7, B) for a in np.arange(8) * TAU / 8]))
    desenha("contraste", lambda p: (p.disco(7.5, 7.5, 6.5, B), p.disco(7.5, 7.5, 5, "#2c1d62"), p.ret(8, 3, 4, 10, B), p.ret(12, 5, 1, 6, B)))
    desenha("escala", lambda p: (p.ret(1, 1, 14, 14, B), p.ret(2, 2, 12, 12, "#2c1d62"), p.ret(4, 8, 4, 4, B), p.linha(7, 8, 11, 4, B), p.ret(8, 4, 4, 1, B), p.ret(11, 4, 1, 4, B)))
    desenha("musica", lambda p: (p.ret(5, 2, 2, 10, B), p.ret(12, 1, 2, 9, B), p.ret(5, 1, 9, 3, B), p.disco(4, 12, 2, B), p.disco(11, 10, 2, B)))
    desenha("sfx", lambda p: (p.ret(1, 5, 4, 6, B), p.poli([(4, 8), (9, 2), (9, 14)], B), p.linha(11, 5, 11, 10, B), p.linha(13, 3, 13, 12, B)))
    desenha("voz", lambda p: (p.ret(5, 1, 5, 9, B), p.ret(3, 7, 1, 4, B), p.ret(11, 7, 1, 4, B), p.ret(4, 11, 7, 1, B), p.ret(7, 12, 1, 2, B), p.ret(5, 14, 5, 1, B)))
    desenha("ambiente", lambda p: [p.linha(1, y, 11, y, B) or p.disco(12, y - 1.5, 1.6, B) or p.px(12, y - 1, "#2c1d62") for y in (5, 9, 13)])
    desenha("geral", lambda p: (p.disco(7.5, 7.5, 5, B), [p.disco(7.5 + math.cos(a) * 6, 7.5 + math.sin(a) * 6, 1.4, B) for a in np.arange(8) * TAU / 8], p.disco(7.5, 7.5, 2, "#2c1d62")))
    desenha("idioma", lambda p: (p.disco(7.5, 7.5, 6.5, B), p.disco(7.5, 7.5, 5.4, "#2c1d62"), p.ret(7, 1, 1, 14, B), p.ret(1, 7, 14, 1, B), p.linha(4, 3, 4, 12, B), p.linha(11, 3, 11, 12, B)))
    desenha("dificuldade", lambda p: (p.ret(1, 10, 3, 5, B), p.ret(6, 6, 3, 9, B), p.ret(11, 2, 3, 13, B)))
    for n, t in ic.items(): t.salva(f"icones/{n}.png")
    PV.extend(ic.values())
    # projéteis e partículas
    unico("bala", T(12, 6, lambda p: (p.ret(1, 1, 9, 3, "#FFD154"), p.ret(7, 1, 3, 3, "#fff9ed"), p.ret(1, 2, 3, 1, "#F78650")))); unico("espinho_tiro", T(14, 7, lambda p: (p.poli([(0, 1), (13, 3), (0, 6)], "#c9c3da"), p.linha(1, 2, 10, 3, "#fff9ed", 1), p.ret(1, 4, 5, 1, "#58a84e"))))
    def poeira(i): r = np.random.RandomState(2); return T(16, 16, lambda p: [p.disco(8 + math.cos(k * 1.26) * (1 + i * 1.3), 11 - i * 1.2 + math.sin(k * 1.26) * (1 + i * .5), max(.4, 2.6 - i * .5), ["#ffd9a0", "#e9b48a", "#c98a7a"][k % 3]) for k in range(5)], False)
    folha("poeira", 16, 16, {"some": ([poeira(i) for i in range(5)], 16, False)})
    def impacto(i): return T(24, 24, lambda p: [p.linha(12 + math.cos(a) * (2 + i * 2.4), 12 + math.sin(a) * (2 + i * 2.4), 12 + math.cos(a) * (5 + i * 2.2), 12 + math.sin(a) * (5 + i * 2.2), "#fff9ed" if i < 2 else "#FFD154", 2 if i < 2 else 1) for a in np.arange(7) * TAU / 7 + .3], False)
    folha("impacto", 24, 24, {"some": ([impacto(i) for i in range(4)], 20, False)})
    def agua(i): 
        def f(p):
            for y in range(48): x = 5 + math.sin(y * .3 - i * TAU / 4) * .8; p.ret(x, y, 6, 1, "#429B8E"); p.ret(x + 1, y, 3, 1, "#87D9BA"); ((y + i * 4) % 16 < 5) and p.ret(x + 2, y, 1, 1, "#fff9ed")
        return T(16, 48, f, False)
    folha("jorro", 16, 48, {"corre": ([agua(i) for i in range(4)], 12, True)})
    # luz pontual e halo
    for n, s in (("luz", 128), ("halo", 48)):
        t = Tela(s, s); yy, xx = np.mgrid[0:s, 0:s]; d = np.hypot(xx - s / 2 + .5, yy - s / 2 + .5) / (s / 2); v = np.clip(1 - d, 0, 1) ** 1.6; q = np.floor(v * 7 + BAYER4[yy % 4, xx % 4]) / 7; t.a[..., :3] = 255; t.a[..., 3] = np.clip(q * 255, 0, 255).astype(np.uint8); t.salva(f"cenarios/efeitos/{n}.png")
    t = Tela(64, 64); r = np.random.RandomState(77); g = r.rand(64, 64); t.a = np.stack([(g * 255)] * 3 + [np.full((64, 64), 255)], -1).astype(np.uint8); t.salva("cenarios/efeitos/ruido.png")
    from terreno import ruido
    y, x = np.mgrid[0:64, 0:64]; r = np.random.RandomState(9); pts = r.rand(14, 2) * 64; ds = []
    for a, b in pts: dx = np.minimum(abs(x - a), 64 - abs(x - a)); dy = np.minimum(abs(y - b), 64 - abs(y - b)); ds.append(np.hypot(dx, dy))
    ds = np.sort(np.array(ds), 0); c = np.clip(1 - (ds[1] - ds[0]) / 3.2, 0, 1); t = Tela(64, 64); t.a = np.stack([(c * 255)] * 3 + [np.full((64, 64), 255)], -1).astype(np.uint8); t.salva("cenarios/efeitos/caustica.png")

# ---------------------------------------------------------------- interface
def interface():
    V = ["#0d0a20", "#161034", "#2c1d62", "#4b2f96", "#7a4ad8", "#a878ff"]
    def painel(p, brilho=V[3]):
        w, h = p.w, p.h; p.ret(2, 2, w - 4, h - 4, V[1]); p.ret(1, 3, w - 2, h - 6, V[1]); p.ret(3, 1, w - 6, h - 2, V[1])
        for i, c in ((0, V[0]), (1, brilho), (2, V[2])):
            p.ret(4, i, w - 8, 1, c); p.ret(4, h - 1 - i, w - 8, 1, c); p.ret(i, 4, 1, h - 8, c); p.ret(w - 1 - i, 4, 1, h - 8, c)
        # ornamento de canto
        orn = "KKKKKKK.\nK44544K.\nK4KKK4K.\nK5K5K4K.\nK4KKK4K.\nK44444K.\nKKKKKKK.\n........"
        c = Tela(8, 8); c.matriz(0, 0, orn, {"4": V[4], "5": V[5]})
        for fx in (0, 1):
            for fy in (0, 1): o = Tela(8, 8); a = c.a[:, ::-1] if fx else c.a; o.a = (a[::-1] if fy else a).copy(); p.cola(o, 0 if not fx else w - 8, 0 if not fy else h - 8)
    for n, br in (("painel", V[3]), ("painel_foco", "#FFD154")): t = Tela(48, 48); painel(t, br); t.salva(f"interfaces/tema/{n}.png"); PV.append(t)
    def bot(c0, c1, c2, borda):
        t = Tela(24, 20); t.ret(1, 0, 22, 20, borda); t.ret(0, 1, 24, 18, borda); t.ret(1, 1, 22, 18, c1); t.ret(2, 1, 20, 1, c0); t.ret(1, 16, 22, 3, c2); return t
    for n, a in (("aba_foco", ("#ffe9a0", "#FFB63A", "#d9812a", "#5c2a1a")), ("aba", ("#4b2f96", "#1d1444", "#161034", "#4b2f96")), ("botao", ("#4b2f96", "#241850", "#1a1240", "#4b2f96")), ("botao_foco", ("#ffe9a0", "#FFB63A", "#d9812a", "#fff0ce")), ("linha_foco", ("#4b2f96", "#2c1d62", "#241850", "#FFD154")), ("fala", ("#4b2f96", "#110c2a", "#110c2a", "#7a4ad8"))): bot(*a).salva(f"interfaces/tema/{n}.png")
    t = Tela(6, 12); t.ret(0, 3, 6, 6, "#fff0ce"); t = T(8, 12, lambda p: (p.ret(1, 1, 5, 9, "#FFB63A"), p.ret(1, 1, 5, 2, "#fff0ce"), p.ret(1, 8, 5, 2, "#d9812a"))); t.salva("interfaces/tema/pino.png")
    for n, f in (("seta_e", 1), ("seta_d", 0)): t = T(9, 11, lambda p: p.poli([(1, 0), (7, 5), (1, 10), (1, 7), (4, 5), (1, 3)], "#FFB63A")); (t.a.__setitem__(slice(None), t.a[:, ::-1].copy()) if f else None); t.salva(f"interfaces/tema/{n}.png")
    # comandos: teclas e botões de controle
    for n, c0, c1 in (("a", "#58C447", "#286055"), ("b", "#E51F3A", "#8c1434"), ("x", "#2E70CC", "#18265A"), ("y", "#FFD154", "#a87830")):
        t = T(15, 15, lambda p: (p.disco(7, 7, 6, c0), p.disco(7, 6.5, 5, c0), p.linha(4, 11, 10, 11, c1, 1), p.linha(5, 3, 8, 2, "#fff9ed", 1))); L = {"a": ".W.\nW.W\nWWW\nW.W\nW.W", "b": "WW.\nW.W\nWW.\nW.W\nWW.", "x": "W.W\nW.W\n.W.\nW.W\nW.W", "y": "W.W\nW.W\n.W.\n.W.\n.W."}[n]; t.matriz(6, 5, L, {"W": K if n == "y" else "#fff9ed"}); t.salva(f"icones/botao_{n}.png"); PV.append(t)
    t = T(16, 15, lambda p: (p.ret(1, 1, 13, 12, "#c9c3da"), p.ret(1, 1, 13, 9, "#fff9ed"), p.ret(1, 12, 13, 1, "#8b83a8"))); t.salva("icones/tecla.png")
    t = T(20, 13, lambda p: (p.curva([(1, 11), (2, 3), (8, 1), (16, 2), (18, 11)], "#8b83a8"), p.linha(4, 3, 15, 2, "#fff9ed", 1))); t.salva("icones/gatilho.png"); PV.append(t)
    t = T(9, 7, lambda p: p.poli([(0, 0), (8, 0), (4, 6)], "#FFD154")); t.salva("interfaces/tema/avanca.png")
    t = T(14, 14, lambda p: (p.curva([(1, 6), (2, 1), (11, 1), (12, 6), (8, 9), (5, 12), (5, 9)], "#fff0ce"), [p.ret(x, 5, 2, 2, "#442761") for x in (3, 6, 9)])); t.salva("interfaces/hud/balao.png"); PV.append(t)
    t = Tela(196, 14); t.ret(2, 0, 192, 14, V[0]); t.ret(0, 3, 196, 8, V[0]); t.ret(3, 2, 190, 10, "#c9c3da"); t.ret(4, 3, 188, 8, "#2a0d20"); t.salva("interfaces/hud/barra_chefe.png")
    t = Tela(30, 8); t.ret(0, 0, 30, 8, "#E51F3A"); t.ret(0, 0, 30, 2, "#ff6a5e"); t.ret(0, 6, 30, 2, "#8c1434"); t.ret(29, 0, 1, 8, "#5c1030"); t.salva("interfaces/hud/marca_chefe.png")
    med = T(16, 20, lambda p: (p.ret(4, 0, 3, 8, "#E51F3A"), p.ret(8, 0, 3, 8, "#2E70CC"), p.disco(7.5, 12, 6, LAT[1]), p.disco(7.5, 12, 4.6, LAT[2]), estrela_p(p, 7, 12, 3.6, "#fff9ed"))); med.salva("icones/medalha.png"); PV.append(med)

def logo():
    """lettering à mão: cada letra é um conjunto de hastes grossas, inclinado e serrilhado como goiva de xilogravura"""
    G = {  # traços em grade 0-10 (x) por 0-14 (y)
        "C": [[(9, 3), (7, 1), (3, 1), (1, 4), (1, 10), (3, 13), (7, 13), (9, 11)]], "A": [[(0, 13), (4, 1), (6, 1), (10, 13)], [(2, 9), (8, 9)]], "N": [[(1, 13), (1, 1), (9, 13), (9, 1)]], "G": [[(9, 3), (7, 1), (3, 1), (1, 4), (1, 10), (3, 13), (7, 13), (9, 11), (9, 7), (6, 7)]],
        "Ç": [[(9, 3), (7, 1), (3, 1), (1, 4), (1, 10), (3, 13), (7, 13), (9, 11)], [(5, 13), (6, 16), (4, 18)]], "O": [[(3, 1), (7, 1), (9, 4), (9, 10), (7, 13), (3, 13), (1, 10), (1, 4), (3, 1)]], "E": [[(9, 1), (1, 1), (1, 13), (9, 13)], [(1, 7), (7, 7)]], "L": [[(1, 1), (1, 13), (9, 13)]], "S": [[(9, 3), (7, 1), (3, 1), (1, 3), (2, 6), (8, 8), (9, 11), (7, 13), (3, 13), (1, 11)]], "T": [[(0, 1), (10, 1)], [(5, 1), (5, 13)]]}
    def escreve(p, txt, x, y, esc, larg, inc, sobe, esp, base, luz, som):
        m = Tela(p.w, p.h); cx = x
        for i, ch in enumerate(txt):
            k = 1.22 if i == 0 else 1.0; ex, ey = larg * k / 10, esc * k / 14; oy = y - sobe * (cx - x) - (k - 1) * esc * .55
            for tr in G[ch]:
                for a, b in zip(tr, tr[1:]): fx = lambda q: (cx + q[0] * ex + (14 - q[1]) * ey * inc, oy + q[1] * ey); m.linha(*fx(a), *fx(b), base, esp)
            cx += larg * k + esp * .72 + 1
        mk = m.mascara(); yy, xx = np.mgrid[0:p.h, 0:p.w]; r = np.random.RandomState(5); alto = mk & ~np.roll(np.roll(mk, 2, 0), 0, 1); m.a[alto] = cor(luz); baixo = mk & ~np.roll(mk, -3, 0); m.a[baixo] = cor(som)
        for _ in range(60):     # sulcos de goiva
            a, b = r.randint(2, p.w - 10), r.randint(2, p.h - 3)
            if mk[b, a] and mk[b, min(p.w - 1, a + 6)]: m.linha(a, b, a + r.randint(3, 7), b - 1, som, 1)
        return m
    def monta(W, H, e1, l1, e2, l2, esp, x1, y1, x2, y2, est=True):
        t = Tela(W, H); a = escreve(t, "CANGAÇO", x1, y1, e1, l1, .22, .10, esp, "#FFF0CE", "#ffffff", "#d8a884"); b = escreve(t, "CELESTE", x2, y2, e2, l2, .22, .10, esp, "#E51F3A", "#ff6a5e", "#8c1434")
        u = Tela(W, H); u.a[a.mascara() | b.mascara()] = cor(K); m = u.mascara(); g = m.copy()
        for k in range(max(3, esp // 2 + 3)): v = g.copy(); v[1:] |= g[:-1]; v[:-1] |= g[1:]; v[:, 1:] |= g[:, :-1]; v[:, :-1] |= g[:, 1:]; g = v
        r = np.random.RandomState(8); bd = g & ~(np.roll(g, 2, 0) & np.roll(g, -2, 0) & np.roll(g, 2, 1) & np.roll(g, -2, 1)); g &= ~(bd & (np.repeat(np.repeat(r.rand(H // 3 + 1, W // 4 + 1), 3, 0), 4, 1)[:H, :W] > .7)); t.a[g] = cor("#160f2e")
        if est:
            for x, y, q in ((x1 + l1 * 4.6, 20, 12), (x1 + l1 * 3.7, 30, 7), (x1 + l1 * 5.6, 20, 7)): e = Tela(W, H); estrela_p(e, x, y, q, "#E86B3D"); estrela_p(e, x, y - 1, q * .62, "#FFD154"); e.contorno("#160f2e"); t.cola(e)
            for k in range(26): x = r.randint(4, W - 4); y = r.choice([H - 5, H - 8]) - int(x * .06); t.ret(x, y, r.randint(1, 5), 1, "#8c1434")
        t.cola(a); t.cola(b); return t
    a = monta(356, 178, 52, 34, 52, 34, 9, 14, 56, 34, 114); a.salva("interfaces/titulo/logo.png"); b = monta(158, 78, 21, 13, 21, 13, 4, 8, 24, 18, 50, False); b.salva("interfaces/titulo/logo_pequeno.png"); prova([a, b], "logo.png", 3, 2)

def icone():
    """rosto de Severino legível de 16 a 256"""
    def base(n):
        t = Tela(32, 32); t.ret(2, 0, 28, 32, "#3a2070"); t.ret(0, 2, 32, 28, "#3a2070"); t.ret(1, 1, 30, 30, "#3a2070"); t.disco(16, 13, 11, "#dd6a9a"); t.disco(16, 13, 9, "#FFF0CE")
        from severino import CABECA
        c = Tela(28, 20); c.matriz(0, 0, CABECA); b = Tela(32, 32); b.ret(8, 24, 17, 4, PAL["r"]); b.ret(10, 24, 8, 1, PAL["R"]); b.ret(9, 28, 15, 4, "#6b3a30"); b.contorno(); t.cola(b); t.cola(c, 2, 5); return t
    def mini():
        t = Tela(16, 16); t.ret(0, 0, 16, 16, "#5a2f8c"); t.matriz(0, 1, "....KKKKKKKK....\n..KKLLLLLLLLKK..\n.KLHHWHHHHWHHLK.\nKLHHWWWHHWWWHHLK\nKHHHHWHHHHWHHHHK\nKHKKKKKKKKKKKKHK\n.KKbbbbSbbSSbKK.\n..KbSSeSSSeSSK..\n..KbSSeSSSeSSK..\n..KKdSSSSSSSKK..\n.KrrRRrrrrrrrqK.\n..KqrrrrrrrqKK..\n..KHHHHHHHHHHK.."); return t
    g = base(32); g.salva("icones/icone.png") ; im = []
    for s in (256, 128, 64, 48, 32, 24, 16):
        src = mini().img() if s in (16, 24, 48) else g.img(); im.append(src.resize((s, s), Image.NEAREST))
    im[0].save(os.path.join(JOGO, "icones/icone.ico"), sizes=[(i.width, i.height) for i in im], append_images=im[1:]); im[0].save(os.path.join(JOGO, "icones/icone_256.png"))

if __name__ == "__main__":
    mecanismos(); decor(); casas(); itens(); interface(); logo(); icone(); prova(PV, "objetos.png", 1, 14)
