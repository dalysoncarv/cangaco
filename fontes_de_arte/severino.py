"""Severino: 48x48 por quadro, pés em (24,46). Cabeça desenhada à mão em matriz, corpo articulado por pose."""
import math
from pincel import *

CABECA = """
...........KKKKKKKK.........
........KKKlLLLLLLLKKK......
......KKlLHHHHHHHHHHHHKK....
....KKlLHHHHHHHHHHHHHHHHK...
...KlLHHHHHWHHHHHHHWHHHHLK..
..KlLHHHHHHWHHHHHHHWHHHHHK..
.KlLHHHHHWWWWWHHHWWWWWHHHLK.
.KlHHHHHHHWWWHHHHHWWWHHHHHK.
KlLHHHHHHHWHWHHHHHWHWHHHHHLK
KlHHHHHhlhlhlhlhlhlhlhhHHHHK
KlHHHhhKKKKKKKKKKKKKKKKhhHHK
KLHhhKKbbBbbbBbbbbBbbbbKKhhK
KhhhKbBbbSbbbSSSbbSSSbbKKhK.
.KKK.KbbbSSSSSSSSSSSSSSK.K..
.....KbsSSSSeeSSSSeeSSSK....
.....KbsSSSSeeSSSSeeSSSK....
.....KbdsSSSeeSSSSeeSSSK....
......KbsSSSSSSSSSSSSSK.....
.......KdsSSSSSSSSSSSsK.....
........KKdssSSSSSsKKK......
"""
_f = [("S", x, y) for x in (12, 13, 18, 19) for y in (14, 15)] + [("d", x, 16) for x in (12, 13, 18, 19)]
_d = [("S", x, y) for x in (12, 13, 18, 19) for y in (14, 15, 16)] + [("e", 12, 14), ("e", 13, 15), ("e", 12, 16), ("e", 19, 14), ("e", 18, 15), ("e", 19, 16)]
OLHOS = {"aberto": None, "fecha": _f, "dor": _d}
CHAPEU_OURO = {PAL["L"]: "#c67a2e", PAL["l"]: "#FFD154", PAL["H"]: "#7b3f26"}

def lenco(t, x, y, vento, fase, comp=15, queda=3.0, abre=2.5):
    """duas pontas do lenço; vento -1..1 (negativo = para trás), fase anima a onda. Espessura na normal do tecido."""
    for ponta, (cb, cl, cs) in enumerate([(PAL["q"], "#b01c3c", "#5c1030"), (PAL["r"], PAL["R"], PAL["q"])]):
        p = Tela(t.w, t.h); n = (comp - (3 if ponta == 0 else 0)) * 2; pts = []
        for i in range(n):
            u = i / (n - 1); k = i / 2
            pts.append((x + vento * k, y + u * u * queda * (1.15 if ponta else .7) + math.sin(fase + k * .55 + ponta * 1.2) * (0.4 + 1.5 * u) + (ponta - .5) * abre * u * 1.6))
        for i in range(n):
            u = i / (n - 1); a, b = pts[max(0, i - 1)], pts[min(n - 1, i + 1)]
            dx, dy = b[0] - a[0], b[1] - a[1]; d = math.hypot(dx, dy) or 1; nx, ny = -dy / d, dx / d
            if ny < 0 or (ny == 0 and nx < 0): nx, ny = -nx, -ny
            larg = 3 if u < .15 else 5 if u < .82 else 4 if u < .93 else 2
            for w in range(larg * 2 + 1):
                o = (w / 2) - larg / 2; f = w / (larg * 2)
                p.px(pts[i][0] + nx * o, pts[i][1] + ny * o, cl if f < .22 else cs if f > .8 else cb)
        p.contorno(); t.cola(p)

def quadro(q=(0, -10), pes=((-3, 0), (3, 0)), maos=((-6, -11), (5, -11)), cab=(0, 0), incl=0, vento=-.85, fase=0, comp=15, queda=5,
           olho="aberto", frente=1, ouro=False, boca=None, pe_inc=(0, 0), abre=2.5, estica=0, alpha_corpo=True, mao_frente=True, acima=False):
    """q: quadril; pes/maos: (trás, frente); cab: deslocamento da cabeça"""
    t = Tela(48, 48); O = (24, 46)
    P = lambda p: (O[0] + p[0], O[1] + p[1])
    qx, qy = P(q); ox, oy = qx + incl, qy - 6 - estica          # ombro
    lenco(t, ox - 3 + cab[0], oy - 1 + cab[1], vento, fase, comp, queda, abre)
    def perna(pe, tras, inc):
        p = Tela(48, 48); px, py = P(pe); hx = qx + (-2 if tras else 1.6)
        j = ik((hx, qy), (px, py - 3), 4.2, 4.6, frente)
        membro(p, [(hx, qy), j, (px, py - 3)], 4, "#201c44" if tras else "#353070", None if tras else "#5a57a0")
        bx, by = int(round(px)) - 2, int(round(py)) - 3
        c1, c2 = ("#2c1626", "#43222c") if tras else ("#4a2428", "#84452f")
        if inc == 0:
            p.ret(bx, by, 4, 3, c1); p.ret(bx + 1, by + 1, 5, 2, c1); p.ret(bx, by, 4, 1, c2); p.px(bx + 5, by + 1, c2)
        elif inc > 0:   # ponta para baixo
            p.ret(bx, by - 1, 4, 3, c1); p.ret(bx + 1, by + 2, 3, 2, c1); p.px(bx + 3, by + 2, c2); p.ret(bx, by - 1, 4, 1, c2)
        else:           # calcanhar apoiado
            p.ret(bx, by, 4, 3, c1); p.ret(bx + 3, by - 1, 3, 2, c1); p.px(bx + 5, by - 1, c2); p.ret(bx, by, 3, 1, c2)
        p.contorno(); t.cola(p)
    def braco(m, tras):
        p = Tela(48, 48); mx, my = P(m); sx, sy = ox + (-3 if tras else 2.5), oy + 1.5
        j = ik((sx, sy), (mx, my), 4, 4, -1)
        membro(p, [(sx, sy), j, (mx, my)], 3, "#4a2a30" if tras else "#7a4634", None if tras else "#a8683f")
        ax, ay = int(round(mx)) - 2, int(round(my)) - 2
        p.ret(ax, ay, 4, 4, PAL["s"] if tras else PAL["S"]); p.ret(ax, ay + 3, 4, 1, PAL["d"] if tras else PAL["s"])
        if not tras: p.ret(ax + 1, ay, 2, 1, PAL["E"])
        p.contorno(); t.cola(p)
    braco(maos[0], True); perna(pes[0], True, pe_inc[0])
    # tronco: gibão de couro, correias cruzadas e fivela
    p = Tela(48, 48); topo = int(round(oy)) - 1; base = int(round(qy)) + 1
    for y in range(topo, base + 1):
        u = (y - topo) / max(1, base - topo); cx = ox + (qx - ox) * u; x0 = int(round(cx - 5)); lar = 10
        p.ret(x0, y, lar, 1, "#6b3a30"); p.ret(x0, y, 2, 1, "#46242c"); p.ret(x0 + lar - 2, y, 2, 1, "#96573a")
        k = y - topo
        for a in (2 + k, 7 - k + 1):
            if 1 <= a < lar - 1: p.px(x0 + a, y, "#dcae7c" if (k + a) % 2 else "#b98256")
    p.ret(int(round(qx - 5)), base - 1, 10, 1, "#2c1626"); p.px(int(round(qx)) + 1, base - 1, PAL["g"]); p.px(int(round(qx)), base - 1, PAL["g"])
    p.contorno(); t.cola(p)
    perna(pes[1], False, pe_inc[1])
    if mao_frente and not acima: braco(maos[1], False)
    # cabeça
    c = Tela(28, 20); c.matriz(0, 0, CABECA)
    if OLHOS[olho]:
        for ch, x, y in OLHOS[olho]: c.px(x, y, PAL[ch])
    if boca: 
        for x, y, ch in boca: c.px(x, y, PAL[ch])
    if ouro: c.troca(CHAPEU_OURO)
    hx, hy = int(round(ox - 14 + cab[0])), int(round(oy - 19 + cab[1]))
    t.cola(c, hx, hy)
    # lenço no pescoço
    n = Tela(48, 48); nx, ny = hx + 7, hy + 19
    n.matriz(nx, ny, "..qrrrrrrrr.\n.qrRRRrrrrrr\n..qqrrrrrrq.\n....qrrq....")
    n.contorno(); t.cola(n)
    if mao_frente and acima: braco(maos[1], False)
    return t

TAU = math.tau
def animacoes(ouro=False):
    A = {}; f = lambda **k: quadro(ouro=ouro, **k)
    # repouso: respira, pisca, lenço ondula
    A["repouso"] = ([f(q=(0, -9), cab=(0, [0, 0, 1, 1, 1, 0][i]), maos=((-6, -8 + [0, 0, 1, 1, 0, 0][i]), (5, -8 + [0, 0, 1, 1, 1, 0][i])), vento=-.8, comp=15, queda=6,
                       fase=-i * TAU / 6, olho="fecha" if i == 4 else "aberto") for i in range(6)], 6, True)
    # corrida: ciclo de 8, contato em 0 e 4
    cor8 = [((-7, -3), (7, -1), 0), ((-7, -5), (4, 0), 1), ((-4, -6), (1, 0), 0), ((1, -5), (-3, 0), -1),
            ((7, -1), (-7, -3), 0), ((4, 0), (-7, -5), 1), ((1, 0), (-4, -6), 0), ((-3, 0), (1, -5), -1)]
    q = []
    for i, (a, b, bob) in enumerate(cor8):
        s = math.sin(i / 8 * TAU + .6); inc = [(1, -1), (1, 0), (1, 0), (1, 0), (-1, 1), (0, 1), (0, 1), (0, 1)][i]
        q.append(f(q=(-1, -10 + bob), pes=(a, b), incl=2, cab=(1, 0), maos=((-3 - 6 * s, -9 - abs(s)), (3 + 7 * s, -8 - abs(s))), vento=-1, comp=17, queda=1.5,
                   fase=-i / 8 * TAU, pe_inc=inc))
    A["corrida"] = (q, 14, True)
    A["freada"] = ([f(q=(-3, -8), pes=((-5, 0), (6, 0)), incl=-2 + i, cab=(-1 + i, i // 2), maos=((-9, -10 + i), (6, -9 + i)), vento=[-.2, .5, .9][i], comp=15, queda=[-3, 1, 2][i],
                       fase=i, pe_inc=(0, -1)) for i in range(3)], 14, False)
    A["decolagem"] = ([f(q=(0, -7), cab=(0, 1), maos=((-6, -5), (6, -5)), vento=-.7, queda=7, pes=((-4, 0), (4, 0))),
                       f(q=(0, -10), estica=1, pes=((-3, 0), (3, -1)), maos=((-7, -11), (9, -13)), vento=-.5, queda=11, comp=14, pe_inc=(1, 1)),
                       f(q=(0, -12), estica=1, pes=((-4, -1), (3, -4)), maos=((-8, -13), (10, -15)), vento=-.45, queda=14, comp=14, pe_inc=(1, 1))], 20, False)
    A["subida"] = ([f(q=(0, -12), pes=((-5, -3), (3, -7)), maos=((-8, -13), (10, -15)), vento=-.55, queda=13 + i, comp=15, fase=i * 2.2, pe_inc=(1, 0), estica=1) for i in range(2)], 10, True)
    A["queda"] = ([f(q=(0, -11), pes=((-4, -4), (5, -3)), maos=((-10, -16 - i % 2), (11, -16 + i % 2)), vento=-.5, queda=-13 - i, comp=15, fase=i * 2, pe_inc=(1, 0), cab=(0, -1)) for i in range(3)], 10, True)
    A["pouso"] = ([f(q=(0, -6), cab=(0, 1), pes=((-5, 0), (5, 0)), maos=((-8, -4), (8, -4)), vento=-.6, queda=-6, estica=-1),
                   f(q=(0, -7), cab=(0, 1), pes=((-5, 0), (5, 0)), maos=((-7, -6), (7, -6)), vento=-.6, queda=1),
                   f(q=(0, -8), cab=(0, 1), pes=((-4, 0), (4, 0)), maos=((-6, -7), (6, -7)), vento=-.55, queda=6)], 18, False)
    A["parede"] = ([f(q=(0, -10), pes=((1, -2), (5, -6 + i % 2)), maos=((7, -9), (11, -15 + i % 2)), vento=-.5, queda=-9, comp=13, fase=i * 2, pe_inc=(1, -1), incl=1, frente=1) for i in range(3)], 8, True)
    A["dash"] = ([f(q=(-3, -11 - (i == 1)), pes=((-12, -7 - i % 2), (-9, -11 + i % 2)), incl=5, cab=(3, 2), maos=((-6, -13), (15, -13)), vento=-1.05, comp=18, queda=2 - i, fase=i * 1.6, pe_inc=(1, 1), abre=3.5) for i in range(4)], 24, True)
    # laço: gira o braço, arremessa, sustenta e é puxado
    A["laco"] = ([f(q=(0, -9), maos=((-5, -10), (-10, -17)), vento=-.5, queda=6, incl=-1),
                  f(q=(0, -9), maos=((-6, -10), (12, -21)), vento=-.6, queda=4, incl=0, acima=True),
                  f(q=(1, -9), pes=((-5, 0), (4, 0)), maos=((-7, -11), (15, -16)), vento=-.8, queda=3, incl=2, comp=11),
                  f(q=(1, -10), pes=((-7, -2), (3, -1)), maos=((10, -13), (15, -17)), vento=-.9, queda=1, incl=2, comp=10, pe_inc=(1, 1)),
                  f(q=(0, -11), pes=((-8, -5), (1, -4)), maos=((10, -14), (15, -18)), vento=-1, queda=0, incl=3, comp=10, pe_inc=(1, 1)),
                  f(q=(-1, -12), pes=((-9, -6), (-3, -7)), maos=((9, -15), (14, -19)), vento=-1, queda=1, incl=3, comp=11, fase=2, pe_inc=(1, 1))], 20, False)
    A["dano"] = ([f(q=(-2, -10 - i % 2), pes=((-1, -3), (6, -5)), incl=-3, cab=(-2, 0), maos=((-11, -14), (9, -15 + i)), vento=.7, queda=-4 + i, comp=13, fase=i, olho="dor", boca=[(16, 18, "d"), (15, 18, "d")]) for i in range(3)], 14, False)
    A["morte"] = ([f(q=(-2, -10), pes=((-1, -4), (6, -6)), incl=-3, cab=(-2, 0), maos=((-11, -15), (9, -16)), vento=.7, queda=-8, olho="dor"),
                   f(q=(-3, -9), pes=((0, -5), (6, -8)), incl=-4, cab=(-3, 1), maos=((-12, -13), (8, -16)), vento=.8, queda=-9, olho="dor", fase=1),
                   f(q=(-3, -7), pes=((2, -2), (7, -5)), incl=-5, cab=(-3, 3), maos=((-13, -9), (7, -13)), vento=.7, queda=-7, olho="dor", fase=2),
                   deitado(ouro, 0), deitado(ouro, 1), deitado(ouro, 2)], 12, False)
    ret = []
    for i in range(5):
        k = f(q=(0, [-6, -7, -8, -9, -9][i]), cab=(0, [2, 2, 1, 1, 0][i]), maos=((-6, -5 - i), (5, -5 - i)), vento=-.5, queda=10 - i, comp=6 + 2 * i, olho="fecha" if i < 3 else "aberto")
        alto = [34, 25, 15, 6, 0][i]      # surge de baixo para cima em grãos
        yy, xx = np.mgrid[0:48, 0:48]; m = yy < (12 + alto); gr = BAYER4[yy % 4, xx % 4] > ((yy - 6) / max(1, alto + 6))
        if alto: k.a[m & gr] = 0; 
        ret.append(k)
    A["retorno"] = (ret, 14, False)
    return A

def deitado(ouro, i):
    t = Tela(48, 48)
    lenco(t, 20, 42 + min(i, 1), -.9, i * .9, 14, 1, 2)
    p = Tela(48, 48)
    p.ret(20, 40, 13, 5, "#6b3a30"); p.ret(20, 40, 13, 1, "#96573a"); p.ret(32, 41, 6, 4, "#353070"); p.ret(32, 41, 6, 1, "#5a57a0"); p.ret(37, 40, 4, 5, "#4a2428"); p.ret(40, 39, 2, 3, "#84452f")
    p.contorno(); t.cola(p)
    c = Tela(28, 20); c.matriz(0, 0, CABECA)
    for ch, x, y in OLHOS["fecha"]: c.px(x, y, PAL[ch])
    if ouro: c.troca(CHAPEU_OURO)
    t.cola(c, 4 - i // 2, 26 + min(i, 1))
    return t

def gera():
    for ouro, nome in ((False, "severino"), (True, "severino_ouro")):
        A = animacoes(ouro); fo = Folha(48, 48, 12)
        for n, (q, fps, lp) in A.items(): fo.anim(n, q, fps, lp)
        fo.salva(f"personagens/severino/{nome}")
        if not ouro: prova([k for q, _, _ in A.values() for k in q], "severino.png", 4, 10)
    return A

if __name__ == "__main__": gera()
