"""NPCs, inimigos, animais e Coronel. Cabeças em matriz autoral, corpos por pose."""
import math, sys
from pincel import *
from severino import lenco, TAU

CAB = {}
CAB["antonio"] = """
...........KKKKKKKK.........
........KKKlLLLLLLLKKK......
......KKlLHHHHHHHHHHHHKK....
....KKlLHHHHWHHHHHWHHHHHK...
...KlLHHHHHWWWHHHWWWHHHHLK..
..KlLHHHHHHHWHHHHHWHHHHHHK..
.KlLHHHHHHHWHWHHHWHWHHHHHLK.
.KlHHHHHHHHHHHHHHHHHHHHHHHK.
KlLHHHHhlhlhlhlhlhlhlhhHHHLK
KlHHHhhKKKKKKKKKKKKKKKKhhHHK
KLHhhKKjijiijiijiijjiijKKhhK
KhhhKijisSSSSSSSSSSSSSiKKhK.
.KKK.KijsSIIISSSSIIISSK.K...
.....KiisSSeeSSSSeeSSSK.....
.....KiisSSeeSSSSeeSSSK.....
.....KiIIIsSSSSsSSSSIIK.....
.....KiIIIIIIIssIIIIIIK.....
......KiIIIIIIIIIIIIIK......
......KjiIIIIIIIIIIIiK......
.......KjiIIIIIIIIIjK.......
........KKjiIIIIIjKK........
..........KKjiijKK..........
"""
CAB["maria"] = """
.......KKKKKKKKKK.......
.....KKbbbbbbbbbbKK.....
....KbBBBbbbbbbbbbbK....
...KbBBbbbbbbbbbbbbbK...
..KrRrBbbbbbbBBBbbbbbK..
.KrRgRrbbbbbbbbBBbbbbK..
.KrrRrrbbbSSbbbbbbbbbK..
..KrrrKbbSSSSSbbbbbbbK..
..KbbKbbSSSSSSSSSbbbK...
..KbbbbsSSeeSSSSeeSbK...
..KbBbbsSSeeSSSSeeSbK...
.KbbBbbdsSeeSSSSeeSSK...
.KbbbbKbdsSSSSSSSSSK....
.KbBbK.KbdsSSSrrSSSK....
..KbbbK.KKddsSSSSsKK....
..KbBbK...KKKKKKKK......
...KbK..................
"""
CAB["ze"] = """
..........KKKKKKK.........
........KKCCCCCCCKK.......
.......KCCCcCCCcCCCK......
......KcCCcCCCcCCCCcK.....
......KcCcCCCcCCCcCcK.....
......KtttttttttttttK.....
..KKKKKttTtttTtttTttKKKKK.
.KCCCCCCCcCCcCCcCCcCCCCCCK
KcCcCCcCCcCCcCCcCCcCCcCCcK
.KKmmcmmcmmcmmcmmcmmcmmKK.
...KKKbbbbbbbbbbbbbbKKK...
.....KbbBbbSbbSSbbSSK.....
.....KbsSSSSSSSSSSSSSK....
.....KbsSSeeSSSSeeSSSK....
.....KbdsSeeSSSSeeSSSK....
......KbsSeeSSSSeeSSK.....
......KbdsSSSSSSSSSSK.....
.......KdsSSIIIISSSK......
........KKdssSSSSKK.......
"""
CAB["padre"] = """
..........KKKKKKKKK.........
.........KCCCCCCCCCK........
........KcCCCCCCCCCcK.......
........KcCCCCCCCCCcK.......
........KnnnnnnnnnnnK.......
..KKKKKKKnnnnnnnnnnnKKKKKKK.
.KCCCCCCCCCCCCCCCCCCCCCCCCCK
KccccccccccccccccccccccccccK
.KKmmmmmmmmmmmmmmmmmmmmmmKK.
...KKKKKijijijijijijiKKKK...
......KijSSSSSSSSSSSSK......
......KjsSbbbSSSbbbSSK......
......KisSSeeSSSSeeSSK......
......KjsSSeeSSSSeeSSK......
......KidsSSSSSsSSSSSK......
.......KdsSSSSSSSSSSK.......
.......KddsSSddddSSsK.......
........KKddsSSSSsKK........
..........KIIIIIIK..........
"""
CAB["celina"] = """
...KKKK.................
..KiIiiKKKKKKKKK........
.KiIijiKiIiIiIiIKK......
.KijjijKIiIIiIIiIiK.....
..KKKKKiIiIIiIIiIiiK....
.....KiIiiIiIiIiIiiiK...
.....KiijiSSSSSSSijiK...
.....KijisSSSSSSSSSiK...
.....KijsnnnnSSnnnnSK...
.....KijnIeenSnIeenSK...
.....KjinIeennnIeenSK...
.....KijsnnnnSSnnnnSK...
......KjdssSSSsSSSSSK...
......KKdsdSSSSSSdSK....
.......KKddsSddSSsK.....
.........KKddssKKK......
"""
CAB["ronaldo"] = """
.........KKKKKKKKK........
.......KKTTTTTTTTTKK......
......KTTTTTTTTTTTTtK.....
......KTTTTTTTTTTTTtK.....
......KnnnnnnnnnnnnnK.....
...KKKKnnnnnnnnnnnnnKKKK..
..KTTTTTTTTTTTTTTTTTTTTTK.
..KtttttttttttttttttttttK.
...KKKKKKKKKKKKKKKKKKKKK..
.....KbbbsSSSSSSSSSSK.....
.....KbbssbbbSSSbbbSK.....
.....KbbsSSeeSSSSeeSK.....
.....KbbsSSeeSSSSeeSK.....
.....KbbbsSSSSssSSSSK.....
.....KbbBbbbSSSSSbbbK.....
.....KbbbBbbbbbbbbbbK.....
.....KbbBbbbrrrrbbbbK.....
......KbbbBbbbbbbbbK......
.......KbbbBbbbBbbK.......
........KKbbBbbbKK........
..........KKKKKK..........
"""
CAB["sentinela"] = """
...........KKKKKKKK.........
........KKKHHHHHHHHKKK......
......KKLHHHHHHHHHHHHHKK....
....KKLHHHHHhhhhhhhHHHHHK...
...KLHHHHHHhhhWWhhhHHHHHHK..
..KLHHHHHHhhhWWWWhhhHHHHHK..
.KLHHHHHHHHhhhWWhhhHHHHHHLK.
.KLHHHHHHHHHhhhhhhHHHHHHHHK.
KLHHHHHhhhhhhhhhhhhhhhhHHHHK
KLHHhhhKKKKKKKKKKKKKKKKhhHHK
KhhhhKKbbbbbbbbbbbbbbbbKKhhK
KhhhKbbnnnnnnnnnnnnnnnnKKhK.
.KKK.KbndWWeddddWWednnK.K...
.....KbndWeeddddWeednnK.....
.....KbnnnddddddddnnnK......
.....KkkPkkkkkkkkkPkkK......
......KkkPPkkkkkkPkkK.......
.......KkkkkPPPkkkkK........
........KKkkkkkkkKK.........
"""
CAB["coronel"] = """
............KKKKKKKKK.........
.........KKKlLLLLLLLLKKK......
.......KKlLHHHHWHHHHHHHHKK....
.....KKlLHHWHHWWWHHWHHHHHHK...
....KlLHHHWWWHHWHHWWWHHHHHHK..
...KlLHHHHHWHHWHWHHWHHHHHHHLK.
..KlLHHHHHWHWHHHHHWHWHHHHHHHK.
..KlHHHHHHHHHHHHHHHHHHHHHHHHLK
.KlLHHHhlhlhlhlhlhlhlhlhlhHHHK
.KlHHhhKKKKKKKKKKKKKKKKKKKhhHK
.KLhhKKnnssSSSSSSSSSSSSSSKKhK.
..KKK.KnnsSbbbSSSSSbbbSSSK.K..
......KnnsSSbbbSSSbbbSSSSK....
......KnnsSSSeeSSSeeSSSSSK....
......KnnssSSSSSsSSSSSSSSK....
......KKnnsSbbbbbbbbbbbSSK....
.......KnnsbbbbbbbbbbbbbK.....
.......KKnsbbSddddddSbbsK.....
........KnnssSSSSSSSSssK......
.........KKnnsssSSssKKK.......
"""
def cabeca(nome, fecha=None, pal=None):
    lin = CAB[nome].strip("\n").split("\n"); t = Tela(max(len(l) for l in lin), len(lin)); t.matriz(0, 0, CAB[nome], pal)
    if fecha:
        ys = [j for j, l in enumerate(lin) if "ee" in l]
        for j in ys:
            for i, ch in enumerate(lin[j]):
                if ch == "e": t.px(i, j, PAL["d"] if j == ys[-1] else PAL["S"])
    return t

# ------------------------------------------------------------------ corpo genérico
FW, FH, OX, OY = 56, 58, 26, 56
def corpo(cfg, q=(0, -11), pes=((-3, 0), (3, 0)), maos=((-6, -12), (6, -12)), cab=(0, 0), incl=0, fecha=False, extra=None, atras=None, frente_cab=False, dir_pe=0, seg=None, W=FW, H=FH, O=(OX, OY)):
    """cfg: cab, tipo (calca|saia|batina), cores: tronco, manga, perna, bota"""
    t = Tela(W, H); P = lambda p: (O[0] + p[0], O[1] + p[1]); qx, qy = P(q); alt = cfg.get("tronco_alt", 7); ox, oy = qx + incl, qy - alt; lg = cfg.get("larg", 11)
    tr, trl, tre = cfg["tronco"]; mg, mgl = cfg["manga"]; pn, pnl = cfg.get("perna", ("#353070", "#5a57a0")); bt, btl = cfg.get("bota", ("#4a2428", "#84452f"))
    if atras: atras(t, ox, oy, qx, qy)
    def braco(m, tras):
        p = Tela(W, H); mx, my = P(m); sx, sy = ox + (-lg * .32 if tras else lg * .28), oy + 1.5; j = ik((sx, sy), (mx, my), 4.6, 4.8, -1)
        membro(p, [(sx, sy), j, (mx, my)], cfg.get("esp_braco", 3), tre if tras else mg, None if tras else mgl); ax, ay = int(round(mx)) - 2, int(round(my)) - 2
        p.ret(ax, ay, 4, 4, PAL["s"] if tras else PAL["S"]); p.ret(ax, ay + 3, 4, 1, PAL["d"] if tras else PAL["s"]); p.contorno(); t.cola(p)
    def perna(pe, tras):
        p = Tela(W, H); px, py = P(pe); hx = qx + (-2 if tras else 2); j = ik((hx, qy), (px, py - 3), 5, 5.2, 1)
        if cfg.get("tipo", "calca") == "calca": membro(p, [(hx, qy), j, (px, py - 3)], 4, PAL["k"] if tras else pn, None if tras else pnl)
        bx, by = int(round(px)) - 2, int(round(py)) - 3; c1, c2 = ("#2c1626", "#43222c") if tras else (bt, btl); p.ret(bx, by, 4, 3, c1); p.ret(bx + 1, by + 1, 5, 2, c1); p.ret(bx, by, 4, 1, c2); p.contorno(); t.cola(p)
    braco(maos[0], True); perna(pes[0], True); perna(pes[1], False)
    p = Tela(W, H); topo = int(round(oy)) - 1; tipo = cfg.get("tipo", "calca"); fim = int(round(qy)) + 1 if tipo == "calca" else O[1] - cfg.get("barra", 3)
    ab = cfg.get("roda", 0); bal = (pes[0][0] + pes[1][0]) * .25
    for y in range(topo, fim + 1):
        u = (y - topo) / max(1, fim - topo); cx = ox + (qx - ox) * min(1, u * 1.6) + bal * u * u; l = lg + (ab * max(0, u - .3) / .7 if tipo != "calca" else 0); x0 = int(round(cx - l / 2)); l = int(round(l))
        p.ret(x0, y, l, 1, tr); p.ret(x0, y, max(1, l // 4), 1, tre); p.ret(x0 + l - max(1, l // 5), y, max(1, l // 5), 1, trl)
        if tipo != "calca" and u > .45:
            for k in (.38, .62): p.px(x0 + l * k + math.sin(y) * .3, y, tre)
        if cfg.get("correias"):
            k = y - topo
            if k <= alt + 1:
                for a in (1 + k * (lg - 2) / alt, lg - 2 - k * (lg - 2) / alt): 
                    if 0 < a < lg - 1: p.px(x0 + a, y, cfg["correias"][0] if (k + int(a)) % 2 else cfg["correias"][1])
        if cfg.get("barra_cor") and y >= fim - 1: p.ret(x0, y, l, 1, cfg["barra_cor"])
    if cfg.get("cinto"): p.ret(int(round(qx - lg / 2)), int(round(qy)), lg, 1, cfg["cinto"]); p.px(int(qx) + 1, int(round(qy)), PAL["g"])
    if cfg.get("cruz"): 
        cx = int(ox) + 2; p.ret(cx, topo + 4, 1, 6, PAL["g"]); p.ret(cx - 1, topo + 6, 3, 1, PAL["g"]); p.px(cx, topo + 4, PAL["O"])
    p.contorno(); t.cola(p)
    if not frente_cab: braco(maos[1], False)
    c = cabeca(cfg["cab"], fecha); hx, hy = int(round(ox - c.w / 2 + cab[0] + cfg.get("cx", 0))), int(round(oy - c.h + 1 + cab[1]))
    t.cola(c, hx, hy)
    if cfg.get("lenco"):
        n = Tela(W, H); a, b, d = cfg["lenco"]; nx, ny = int(ox) - 5, hy + c.h - 1; n.ret(nx + 1, ny, 10, 2, a); n.ret(nx + 2, ny, 4, 1, b); n.ret(nx + 3, ny + 2, 6, 1, a); n.ret(nx + 5, ny + 3, 2, 1, d); n.contorno(); t.cola(n)
    if frente_cab: braco(maos[1], False)
    if extra: 
        e = Tela(W, H); extra(e, P(maos[1]), P(maos[0])); e.contorno(); t.cola(e)
        ax, ay = P(maos[1]); 
        if cfg.get("mao_sobre", True): t.ret(int(round(ax)) - 1, int(round(ay)) - 1, 3, 2, PAL["S"])
    return t

def andar(n, larg=5, alto=3):
    r = []
    for i in range(n):
        a = i / n * TAU; f = lambda b: (math.cos(b) * larg, -max(0, math.sin(b)) * alto); p1, p2 = f(-a + math.pi), f(-a); r.append(((p1[0], -max(0, -math.sin(a)) * alto), (p2[0], -max(0, math.sin(a)) * alto), math.sin(a), [0, -1][int((i * 4 / n) % 2)]))
    return r

def cajado(t, m, _): t.linha(m[0] + 1, m[1] - 15, m[0] + 1, OY, "#a4573a", 1); t.disco(m[0] + 1, m[1] - 16, 2, "#a4573a"); t.px(m[0] + 1, m[1] - 10, "#dd8f58")
def ramo(t, m, _):
    t.linha(m[0], m[1] + 3, m[0] + 4, m[1] - 11, "#286055", 1)
    for k in range(5):
        x, y = m[0] + k * .9, m[1] - 1 - k * 2.4
        for s, c in ((-1, "#429B8E"), (1, "#58C447")): t.linha(x + s, y, x + s * 3.4, y - 1.8, c, 1); t.px(x + s * 3, y - 1, c)
    t.px(m[0] + 4, m[1] - 12, "#a7d977"); t.px(m[0] + 4, m[1] - 13, "#a7d977")
def pote(t, m, _): t.ret(m[0] - 1, m[1] - 8, 7, 8, "#E86B3D"); t.ret(m[0], m[1] - 6, 5, 5, "#FFD154"); t.ret(m[0] - 1, m[1] - 9, 7, 2, "#c9c3da"); t.px(m[0] + 1, m[1] - 5, "#fff9ed")
def vela(t, m, _): t.ret(m[0], m[1] - 6, 2, 7, "#FFF0CE"); t.ret(m[0], m[1] - 9, 2, 3, "#FFD154"); t.px(m[0], m[1] - 10, "#F78650")
def saco(t, ox, oy, qx, qy):
    p = Tela(t.w, t.h); p.disco(ox - 9, oy + 4, 9, "#b07a50"); p.disco(ox - 7, oy + 2, 7, "#cc9a68"); p.disco(ox - 12, oy + 8, 4, "#8d5a40"); p.ret(ox - 6, oy - 7, 5, 4, "#b07a50"); p.linha(ox - 8, oy - 3, ox - 2, oy - 3, "#6b3a30"); p.contorno(); t.cola(p)
def tranca(t, ox, oy, qx, qy):
    p = Tela(t.w, t.h)
    for k in range(5): p.ret(ox - 9 - (k % 2), oy - 2 + k * 3, 4, 3, PAL["b"]); p.px(ox - 8, oy - 2 + k * 3, PAL["B"])
    p.ret(ox - 9, oy + 13, 3, 2, "#E51F3A"); p.contorno(); t.cola(p)

NPCS = {
    "antonio": dict(cab="antonio", tronco=("#7a4a38", "#a8683f", "#4a2a30"), manga=("#7a4a38", "#a8683f"), perna=("#54303a", "#7a4a45"), correias=("#e9c9a6", "#b98256"), cinto="#2c1626"),
    "maria": dict(cab="maria", tipo="saia", roda=8, tronco=("#b3203c", "#E51F3A", "#7a1434"), manga=("#e3a06a", "#f8c690"), correias=("#FFD154", "#7d4238"), cinto="#2c1626", lenco=(PAL["r"], PAL["R"], PAL["q"]), cx=1, barra=5, barra_cor="#FFD154"),
    "ze": dict(cab="ze", tronco=("#c98a3a", "#FFD154", "#8a5a30"), manga=("#c98a3a", "#FFD154"), perna=("#4d3644", "#8d6a58"), correias=("#2c1626", "#54303a"), tronco_alt=6, larg=10),
    "padre": dict(cab="padre", tipo="batina", roda=5, tronco=("#241d44", "#3f3568", "#171230"), manga=("#241d44", "#3f3568"), cruz=True, barra=2),
    "celina": dict(cab="celina", tipo="saia", roda=9, tronco=("#6a3a88", "#8f58b0", "#442761"), manga=("#7d4aa0", "#a86cc8"), barra=3, cx=0, lenco=("#7d4aa0", "#C771F5", "#442761"), barra_cor="#a86cc8"),
    "ronaldo": dict(cab="ronaldo", tronco=("#d8b48a", "#f3dcb4", "#9c7458"), manga=("#d8b48a", "#f3dcb4"), perna=("#54303a", "#7a4a45"), larg=13, cinto="#6b3a30"),
}
def npc(nome):
    c = NPCS[nome]; pr = {"antonio": cajado, "celina": ramo, "ronaldo": pote}.get(nome); at = {"ronaldo": saco, "maria": tranca}.get(nome); y0 = -9 if nome == "ze" else -11
    f = lambda **k: corpo(c, **{**dict(q=(0, y0), extra=pr, atras=at), **k}); A = {}; mf = (7, y0 - 2)
    A["repouso"] = ([f(cab=(0, [0, 0, 1, 1][i]), maos=((-6, y0 - 1 + [0, 0, 1, 1][i]), (mf[0], mf[1] + [0, 1, 1, 0][i])), fecha=i == 3) for i in range(4)], 4, True)
    A["caminhada"] = ([f(q=(0, y0 + b), pes=(a, d), maos=((-3 - 4 * s, y0 - 1), (6 + (2 if pr else 4) * s, y0 - 2)), incl=1) for a, d, s, b in andar(6)], 9, True)
    if nome == "antonio":     # cutuca e alinha pedrinhas com o cajado
        tr = [f(q=(1, y0 + 1), incl=2, cab=(1, 1), maos=((-2, y0 + 1), (9 + [0, 2, 4, 2][i], y0 - 1 + [0, 1, 1, 0][i]))) for i in range(4)]
    elif nome == "maria":     # puxa a corda do toldo
        def corda(t, m, n): t.linha(m[0], m[1], m[0] + 6, 0, "#e9c9a6", 1); t.linha(m[0], m[1], n[0], n[1], "#e9c9a6", 1)
        tr = [f(maos=((4, y0 - [6, 9, 6, 3][i]), (8, y0 - [15, 11, 8, 12][i])), extra=corda, cab=(0, [0, 0, 1, 1][i]), incl=[0, 0, -1, -1][i], frente_cab=False) for i in range(4)]
    elif nome == "ze":        # conta telhas nos dedos e pula
        tr = [f(q=(0, y0 - [0, 2, 4, 1][i]), pes=((-3, -[0, 2, 4, 1][i]), (3, -[0, 2, 4, 1][i])), maos=((-8, y0 - [3, 8, 10, 6][i]), (9, y0 - [6, 11, 13, 8][i]))) for i in range(4)]
    elif nome == "padre":     # acende velas
        tr = [f(q=(0, y0), incl=1, cab=(1, [0, 1, 1, 0][i]), maos=((-3, y0 - 2), (9, y0 - 3 - [0, 1, 2, 1][i])), extra=vela) for i in range(4)]
    elif nome == "celina":    # separa sementes, inclina
        tr = [f(q=(0, y0), incl=2, cab=(2, [1, 2, 2, 1][i]), maos=((7, y0 + [2, 3, 4, 3][i]), (9, y0 - [2, 1, 0, 1][i]))) for i in range(4)]
    else:                     # pesa o pote
        tr = [f(cab=(0, [0, 0, 1, 0][i]), maos=((-6, y0 - [2, 4, 6, 4][i]), (9, y0 - [4, 2, 1, 2][i]))) for i in range(4)]
    A["trabalho"] = (tr, 5, True)
    A["pausa"] = ([f(cab=([-1, -1, 0, 0][i], 0), maos=((-5, y0), (5, y0 - [1, 6, 8, 2][i]))) if nome != "padre" else f(cab=(0, 1), maos=((3, y0 - 5), (5, y0 - 5)), fecha=i in (1, 2)) for i in range(4)], 3, True)
    A["reacao"] = ([f(cab=(0, -[0, 1, 0][i]), maos=((-6, y0 - 1), (10, y0 - [8, 11, 9][i])), extra=None if nome != "antonio" else None) for i in range(3)], 6, False)
    return A

# ------------------------------------------------------------------ armas e inimigos
def fuzil(t, mx, my, ang, comp=26, brilho=False, clarao=False):
    e = Tela(t.w, t.h); ca, sa = math.cos(ang), math.sin(ang); p = lambda d, n=0: (mx + ca * d - sa * n, my + sa * d + ca * n)
    a, b = p(-9, 2), p(-2, 0); e.linha(*a, *b, "#84452f", 3); a, b = p(-2), p(comp * .45); e.linha(*a, *b, "#6b3a30", 3); a, b = p(comp * .3, -1), p(comp, -1); e.linha(*a, *b, "#8b83a8", 1); e.linha(*p(comp * .3, 0), *p(comp, 0), "#4d3a68", 1); e.px(*p(0, 2), "#c9c3da")
    e.contorno(); t.cola(e); x, y = p(comp, -1)
    if brilho:
        for d in range(-3, 4): t.px(x + d, y, "#fff9ed"); t.px(x, y + d, "#fff9ed")
        t.px(x + 1, y + 1, "#FFD154"); t.px(x - 1, y - 1, "#FFD154"); t.px(x + 1, y - 1, "#FFD154"); t.px(x - 1, y + 1, "#FFD154")
    if clarao:
        x, y = p(comp + 4, -1); t.disco(x, y, 4, "#F78650"); t.disco(x, y, 2.6, "#FFD154"); t.disco(x, y, 1.2, "#fff9ed")
        for k in range(5): t.linha(x, y, x + math.cos(ang + (k - 2) * .5) * 7, y + math.sin(ang + (k - 2) * .5) * 7, "#FFD154")

SENT = dict(cab="sentinela", tronco=("#54303a", "#8a4a40", "#2c1626"), manga=("#54303a", "#8a4a40"), perna=("#2b2352", "#453a78"), correias=("#d9a54e", "#7d4238"), cinto="#2c1626", larg=10, tronco_alt=6)
def sentinela():
    A = {}; dd = dict(W=64, H=52, O=(26, 50)); y0 = -9
    def f(ang=None, br=False, cl=False, gm=(8, -13), **k):
        t = corpo(SENT, **{**dict(q=(0, y0), maos=((3, -12), gm)), **dd, **k})
        if ang is not None: fuzil(t, 26 + gm[0], 50 + gm[1], ang, 20, br, cl); t.ret(26 + gm[0] - 1, 50 + gm[1], 3, 2, "#7d4238")
        return t
    A["patrulha"] = ([f(.35, q=(0, y0 + b), pes=(a, d), gm=(7, -11 + b)) for a, d, s, b in andar(8, 5, 3)], 9, True)
    A["repouso"] = ([f(.35, cab=(0, [0, 0, 1, 1][i]), gm=(7, -11)) for i in range(4)], 4, True)
    A["mira"] = ([f([.18, .05, 0][i], br=i == 2, pes=((-5, 0), (5, 0)), gm=(9, -14)) for i in range(3)], 8, False)
    A["tiro"] = ([f([0, -.12, -.04][i], cl=i == 0, pes=((-5, 0), (5, 0)), gm=(9 - [0, 3, 1][i], -14), incl=[0, -2, -1][i], cab=([0, -1, 0][i], 0)) for i in range(3)], 14, False)
    A["recarga"] = ([f(.75, pes=((-3, 0), (4, 0)), gm=(6, -9), maos=((([4, 9, 11, 9, 4, 2][i]), [-9, -8, -6, -9, -11, -9][i]), (6, -9)), cab=(1, 1 + i % 2), incl=1) for i in range(6)], 8, True)
    A["dano"] = ([f(None, incl=-2, cab=(-2 - i, 0), maos=((-9, -15), (9, -17)), pes=((-2, 0), (5, -2))) for i in range(2)], 12, False)
    d = [f(None, incl=-3, q=(0, y0 + 1), cab=(-3, 1), maos=((-10, -14), (7, -17)), pes=((0, -1), (6, -3))), f(None, incl=-5, q=(-1, y0 + 3), cab=(-4, 3), maos=((-12, -8), (4, -13)), pes=((2, 0), (7, -3)))]
    for k in range(3):
        t = Tela(64, 52); p = Tela(64, 52); p.ret(24, 44, 13, 5, "#54303a"); p.ret(36, 45, 7, 4, "#2b2352"); p.ret(43, 43, 4, 6, "#4a2428"); p.contorno(); t.cola(p); t.cola(cabeca("sentinela"), 2 - min(k, 1), 31 + min(k, 1))
        for (x, y) in ((10, 28 - k * 2), (17, 26 - k), (24, 28 - k * 2)): t.px(x, y, "#FFD154"); t.px(x + 1, y, "#FFD154"); t.px(x, y + 1, "#FFD154")
        d.append(t)
    A["derrota"] = (d, 10, False); return A

def mandacaru():
    """barril espinhento; fenda preta com olhos; flor no topo quando exausto"""
    A = {}
    def f(alt=26, larg=28, olho="normal", flor=0, bx=0, br=0, puls=0):
        t = Tela(48, 48); cx, b = 24 + bx, 46; p = Tela(48, 48); cy = b - alt / 2
        for s in (-1, 1):       # braços
            ay = b - alt * .55 - br; p.elipse(cx + s * (larg / 2 + 1), ay, 4, 5 + br * .5, "#286055"); p.elipse(cx + s * (larg / 2 + 2), ay - 1, 2.4, 3.4, "#3f8a50")
        p.elipse(cx, cy, larg / 2, alt / 2, "#286055"); p.ret(cx - larg / 2 + 3, b - alt * .35, larg - 6, int(alt * .35) + 1, "#286055")
        p.elipse(cx + 1, cy - 1, larg / 2 - 3, alt / 2 - 3, "#3f8a50"); p.elipse(cx + 3, cy - 3, larg / 2 - 7, alt / 2 - 6, "#58a84e")
        for k in range(-3, 4):   # gomos
            xx = cx + k * larg / 7.5
            for y in range(int(cy - alt / 2) + 2, b): 
                if (y + k) % 7 == 0: p.px(xx, y, "#fff9ed"); p.px(xx, y + 1, "#193640")
                elif y % 2 == 0: p.px(xx - math.copysign(abs(k) ** .5, k) * (1 - abs(y - cy) / alt), y, "#1f5048")
        e = Tela(48, 48); n = 11
        for k in range(n):
            a = math.pi + math.pi * k / (n - 1); l = 5 + (k % 2) * 2 + puls; x0, y0 = cx + math.cos(a) * larg / 2 * .92, cy + math.sin(a) * alt / 2 * .92; e.linha(x0, y0, x0 + math.cos(a) * l, y0 + math.sin(a) * l, "#c9c3da", 1); e.linha(x0, y0, x0 + math.cos(a) * l * .5, y0 + math.sin(a) * l * .5, "#8b83a8", 2); e.px(x0 + math.cos(a) * l, y0 + math.sin(a) * l, "#fff9ed")
        e.contorno(); t.cola(e); p.contorno(); t.cola(p)
        ey = int(cy); t.ret(cx - 8, ey - 3, 17, 8, "#0b0818"); t.ret(cx - 7, ey - 4, 15, 1, "#0b0818"); t.ret(cx - 7, ey + 5, 15, 1, "#0b0818"); t.ret(cx - 7, ey + 5, 15, 1, "#a7d977") if False else None
        c = {"normal": "#a7d977", "raiva": "#FFD154", "tonto": "#87D9BA"}[olho]
        if olho == "normal": t.ret(cx - 4, ey - 1, 2, 3, c); t.ret(cx + 4, ey - 1, 2, 3, c)
        elif olho == "raiva":
            for i in range(4): t.ret(cx - 5 + i, ey - 1 + i // 2, 1, 3, c); t.ret(cx + 6 - i, ey - 1 + i // 2, 1, 3, c)
        else: t.ret(cx - 5, ey + 1, 4, 1, c); t.ret(cx + 3, ey + 1, 4, 1, c)
        for x in (-9, -3, 4): t.ret(cx + x, b - 1, 5, 1, "#193640")
        if flor:
            q = Tela(48, 48); fy = cy - alt / 2 - 2
            for k in range(6): a = k / 6 * TAU + .3; q.disco(cx + math.cos(a) * flor, fy + math.sin(a) * flor * .7, 2.2, "#ff6a9e" if k % 2 else "#ff9ec0")
            q.disco(cx, fy, 1.8, "#FFD154"); q.contorno(); t.cola(q)
        return t
    A["repouso"] = ([f(26 + [0, 1, 1, 0][i], 28 - [0, 0, 1, 0][i], br=[0, 1, 1, 0][i]) for i in range(4)], 5, True)
    A["encolhe"] = ([f([24, 20, 17, 16][i], [29, 30, 31, 31][i], "raiva", br=-[1, 3, 5, 5][i], bx=[0, 0, 1, -1][i], puls=-[0, 2, 3, 3][i]) for i in range(4)], 8, True)
    A["disparo"] = ([f([31, 29, 27][i], [25, 27, 28][i], "raiva", br=[4, 2, 0][i], puls=[3, 1, 0][i]) for i in range(3)], 14, False)
    A["flor"] = ([f(25 + [0, 1, 0, -1][i], 28, "tonto", flor=[3, 4, 4.6, 4][i], br=-2) for i in range(4)], 6, True)
    A["dano"] = ([f(22, 30, "tonto", flor=4, bx=[-2, 2][i]) for i in range(2)], 14, False)
    d = [f(18, 31, "tonto"), f(12, 32, "tonto")]
    for k in range(3):
        t = Tela(48, 48); r = np.random.RandomState(4)
        for i in range(12): x = 24 + (r.rand() - .5) * (22 + k * 12); y = 44 - r.rand() * (14 - k * 3) + k; t.ret(x, y, 4 - k, 3 - (k > 1), ["#286055", "#3f8a50", "#ff9ec0", "#58a84e"][i % 4])
        t.contorno(); d.append(t)
    A["derrota"] = (d, 10, False); return A

def corvo(coroa=False):
    A = {}; W, H = 48, 40
    def f(asa, corpo_ang=0, cy=26, abre=1, bico=0, pes=True, olho="#E51F3A", cx=22):
        """asa: ângulo das asas (rad, negativo = para cima)"""
        t = Tela(W, H); ca, sa = math.cos(corpo_ang), math.sin(corpo_ang); p = lambda x, y: (cx + x * ca - y * sa, cy + x * sa + y * ca)
        def wing(ang, comp, c, cl, dx):
            e = Tela(W, H); bx, by = p(dx, -2); L = comp
            pts = [(bx - 3, by + 1), (bx + 4, by - 1)] + [(bx + 3 - math.cos(ang) * L * .5, by + math.sin(ang) * L * .75 - 3), (bx - math.cos(ang) * L, by + math.sin(ang) * L)]
            for k in range(4): u = 1 - (k + 1) * .2; pts += [(bx - math.cos(ang) * L * u - 1, by + math.sin(ang) * L * u + 6 - k * .3), (bx - math.cos(ang) * L * (u - .08), by + math.sin(ang) * L * (u - .08) + 3)]
            e.poli(pts, c); e.linha(bx + 1, by - 1, bx + 2 - math.cos(ang) * L * .55, by + math.sin(ang) * L * .72 - 2, cl, 1); e.contorno(); t.cola(e)
        if abre: wing(asa, 19 * abre, "#2b1f56", "#53409a", 2)
        c = Tela(W, H); c.poli([p(-16, 1), p(-7, -4), p(5, -5), p(8, 1), p(2, 5), p(-7, 4), p(-15, 5)], "#352868"); c.linha(*p(-6, -3), *p(4, -4), "#6a55b8", 1); hx, hy = p(8, -5); c.disco(hx, hy, 4.6, "#352868"); c.linha(hx - 2, hy - 4, hx + 2, hy - 4, "#6a55b8", 1)
        a = corpo_ang * .6; b0 = (hx + 3.5 * math.cos(a), hy + 1 + 3.5 * math.sin(a)); b1 = (hx + 10 * math.cos(a), hy + 3 + 10 * math.sin(a)); c.linha(*b0, *b1, "#d9a54e", 2); c.linha(b0[0], b0[1] + 1 + bico, b1[0] - 2, b1[1] + 1 + bico, "#a4573a", 1)
        if pes:
            for k in (-2, 2): x, y = p(k, 5); c.linha(x, y, x, 38, "#d9a54e", 1); c.ret(x - 1, 38, 4, 1, "#d9a54e")
        c.contorno(); t.cola(c); t.ret(round(hx), round(hy) - 2, 2, 2, olho); t.px(round(hx) + 1, round(hy) - 2, "#ffb0a0")
        if abre: wing(asa + .15, 17 * abre, "#3d2f78", "#7d68cc", 0)
        return t
    A["pousado"] = ([f(.9, 0, 30 + [0, 0, 1, 0][i], .62, bico=[0, 0, 0, 2][i]) for i in range(4)], 4, True)
    A["alerta"] = ([f([-.6, -1.0, -.8][i], -.15, 29 - i % 2, 1.0, bico=2, olho="#ff6a5e") for i in range(3)], 8, True)
    A["voo"] = ([f([-.95, -.2, .6, .1][i], -.05, [24, 22, 21, 23][i], 1, pes=False) for i in range(4)], 10, True)
    A["mergulho"] = ([f([-.35, -.25, -.3][i], .85, 20, .85, pes=False, olho="#ff6a5e", cx=22) for i in range(3)], 14, True)
    A["cansado"] = ([f(1.1, .18, 31, .75, bico=[2, 1, 2, 1][i], olho="#8c1434") for i in range(4)], 6, True)
    A["dano"] = ([f([-1.1, .8][i], -.5, 24, 1, bico=2, pes=False) for i in range(2)], 14, False)
    d = []
    for k in range(4):
        t = Tela(W, H); r = np.random.RandomState(9)
        for i in range(11): a = r.rand() * TAU; x = 24 + math.cos(a) * (3 + k * 5) * r.uniform(.5, 1.2); y = 24 + math.sin(a) * (2 + k * 3) + k * 2; t.linha(x, y, x + 4 - k * .6, y + 2, ["#3d2f78", "#2b1f56", "#7d68cc"][i % 3], 2 if k < 2 else 1)
        t.contorno(); d.append(t)
    A["derrota"] = (d, 12, False); return A

def cabra():
    A = {}
    def f(fr, cab=0, para=False):
        t = Tela(36, 30); p = Tela(36, 30); a = fr / 6 * TAU
        for k, (x, fa) in enumerate(((10, 0), (22, math.pi), (12, math.pi), (24, 0))):
            s = 0 if para else math.sin(a + fa) * 3; p.linha(x, 18, x + s, 28, "#b98a6a" if k < 2 else "#e9c9a6", 2); p.ret(x + s - 1, 27, 3, 2, "#4d3644")
        p.elipse(17, 15, 10, 6, "#e9c9a6"); p.elipse(18, 13, 8, 3.4, "#fff0ce"); p.elipse(12, 17, 4, 3, "#b98a6a"); p.linha(7, 12, 5, 9, "#e9c9a6", 2)
        hx, hy = 27, 9 + cab; p.linha(24, 13, hx, hy, "#e9c9a6", 5); p.elipse(hx + 1, hy, 4, 3, "#fff0ce"); p.ret(hx + 3, hy, 4, 3, "#e9c9a6"); p.linha(hx - 2, hy + 2, hx - 4, hy + 5, "#b98a6a", 2); p.linha(hx - 1, hy - 3, hx - 4, hy - 7, "#8d6a58", 1); p.linha(hx + 1, hy - 3, hx - 1, hy - 7, "#8d6a58", 1); p.ret(hx + 3, hy + 3, 1, 3, "#c9c3da")
        p.contorno(); t.cola(p); t.px(hx + 2, hy - 1, K); t.ret(20, 11, 1, 3, "#E51F3A") if False else None; return t
    A["andar"] = ([f(i) for i in range(6)], 9, True); A["repouso"] = ([f(0, [0, 0, 1, 8, 9, 8][i], True) for i in range(6)], 3, True); return A

def galinha():
    A = {}; M = ["""
....KKK...
...KIIIKr.
K.KIIIIIeg
KKIIIIIIK.
KiIIiIIK..
.KiiiIK...
..KKKK....
...g.g....
""", """
..........
K..KKKK...
KKKIIIIKK.
KiIIIIIIIK
.KiiiIIeIg
..KKKKKKr.
...g.g....
...g.g....
"""]
    def f(i, dx=0): t = Tela(16, 14); t.matriz(3 + dx, 5, M[i], {"r": "#E51F3A"}); return t
    A["andar"] = ([f(0), f(0, 1), f(0), f(0, -1)], 8, True); A["repouso"] = ([f(0), f(0), f(1), f(1), f(1), f(0)], 4, True); return A

# ------------------------------------------------------------------ Coronel
CORO = dict(cab="coronel", tronco=("#5a3436", "#8a5040", "#331a2c"), manga=("#5a3436", "#8a5040"), perna=("#3b2b48", "#5d4668"), correias=("#d9a54e", "#8c5a30"), cinto="#2c1626", larg=16, tronco_alt=11, esp_braco=4, bota=("#3a1c24", "#7a4030"))
def coronel():
    A = {}; W, H, O = 112, 72, (52, 70); y0 = -13
    def capa(fase, vento=1.0, abre=0):
        def g(t, ox, oy, qx, qy):
            p = Tela(W, H); n = 7; sup = []; inf = []
            for i in range(n):
                u = i / (n - 1); sup.append((ox - 4 - u * (20 + 14 * vento), oy - 1 + u * (24 - 10 * vento) + math.sin(fase + u * 4) * 2.4 * u - abre * 10 * u)); inf.append((ox + 5 - u * (24 + 10 * vento), min(69, oy + 6 + (1 - (1 - u) ** 2) * 28 + math.sin(fase + u * 4 + .6) * 2 * u)))
            p.poli(sup + inf[::-1], "#b01c34"); 
            for k in (.3, .55, .8):   # dobras
                pts = [(a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k) for a, b in zip(sup, inf)]
                for a, b in zip(pts, pts[1:]): p.linha(*a, *b, "#74122e" if k != .3 else "#E51F3A", 2 if k != .55 else 1)
            for a, b in zip(sup, sup[1:]): p.linha(*a, *b, "#ff6a5e", 1)
            p.contorno(); t.cola(p)
        return g
    def f(ang=None, br=False, cl=False, gm=(12, -21), fase=0., vento=.6, abre=0, **k):
        t = corpo(CORO, **{**dict(q=(0, y0), maos=((6, -20), gm), pes=((-6, 0), (6, 0)), atras=capa(fase, vento, abre), W=W, H=H, O=O), **k})
        if ang is not None: fuzil(t, O[0] + gm[0], O[1] + gm[1], ang, 34, br, cl); t.ret(O[0] + gm[0] - 2, O[1] + gm[1], 4, 3, PAL["S"])
        return t
    A["repouso"] = ([f(.5, cab=(0, [0, 0, 1, 1, 1, 0][i]), fase=-i, gm=(11, -17)) for i in range(6)], 7, True)
    A["andar"] = ([f(.4, q=(0, y0 + b), pes=((a[0] * 1.6, a[1] * 1.3), (d[0] * 1.6, d[1] * 1.3)), fase=-i, vento=.8, gm=(11, -17)) for i, (a, d, s, b) in enumerate(andar(8, 5, 3))], 10, True)
    A["fala"] = ([f(.9, cab=(0, i % 2), maos=((-10, -22 - 2 * (i % 2)), (9, -14)), gm=(9, -14), fase=-i) for i in range(4)], 6, True)
    for nome, ang, gy in (("mira", 0, -21), ("mira_alta", 0, -27), ("mira_baixa", 0, -10)):
        q = (0, y0 + (4 if "baixa" in nome else 0)); A[nome] = ([f(ang + [.3, .1, 0, 0][i], br=i >= 2, gm=(13, gy + [4, 1, 0, 0][i]), q=q, cab=(1, [0, 0, 0, 1][i]), pes=((-8, 0), (8, 0)), fase=-i) for i in range(4)], 9, False)
        A[nome.replace("mira", "tiro")] = ([f(ang + [0, -.12, -.05][i], cl=i == 0, gm=(13 - [0, 5, 2][i], gy), q=q, incl=[0, -3, -1][i], pes=((-9, 0), (8, 0)), fase=-i * 2, vento=1) for i in range(3)], 14, False)
    A["recarga"] = ([f(.8, gm=(9, -13), maos=(([6, 13, 16, 13, 7, 4][i], [-14, -11, -7, -12, -16, -13][i]), (9, -13)), cab=(2, 2 + i % 2), incl=1, fase=-i, vento=.3) for i in range(6)], 8, True)
    A["preparo"] = ([f(-.4, gm=(7, -20), q=(-2, y0 + [1, 2, 3, 3][i]), pes=((-13 - [0, 2, 4, 5][i], 0), (6, 0)), incl=[2, 3, 4, 4][i], fase=i, vento=.9, abre=[.3, .7, 1, 1][i], cab=(1, 1)) for i in range(4)], 8, False)
    A["investida"] = ([f(.12, gm=(14, -20), q=(2, y0 + b + 1), incl=6, cab=(3, 1), pes=((a[0] * 2.2, a[1] * 1.8), (d[0] * 2.2, d[1] * 1.8)), fase=-i * 1.5, vento=1.35) for i, (a, d, s, b) in enumerate(andar(6, 5, 3))], 16, True)
    A["tonto"] = ([f(None, q=(0, y0 + 2), incl=[-2, -1, 0, -1][i], cab=([-2, 0, 2, 0][i], 2), maos=((-10, -14), (11, -13 + i % 2)), fecha=True, fase=i, vento=.2) for i in range(4)], 7, True)
    A["dano"] = ([f(.9, incl=-4, cab=(-3 - i, 0), gm=(10, -17), maos=((-13, -24), (10, -17)), fase=i * 2, vento=1.1, fecha=True) for i in range(3)], 14, False)
    A["derrota"] = ([f(1.0, incl=-4, cab=(-4, 1), gm=(12, -14), maos=((-13, -22), (12, -14)), fecha=True, vento=1),
                     f(None, incl=-2, q=(0, y0 + 2), cab=(-1, 2), maos=((-11, -16), (12, -12)), fecha=True, vento=.6),
                     f(None, incl=1, q=(0, y0 + 4), pes=((-9, 0), (6, 0)), cab=(1, 3), maos=((-8, -9), (10, -8)), fecha=True, vento=.3),
                     f(None, incl=2, q=(-1, y0 + 6), pes=((-12, 0), (6, 0)), cab=(2, 4), maos=((-6, -5), (10, -6)), fecha=True, vento=.1),
                     f(None, incl=2, q=(-1, y0 + 6), pes=((-12, 0), (6, 0)), cab=(2, 5), maos=((-6, -4), (10, -5)), fecha=True, vento=.05, fase=1)], 7, False)
    def chapa(t, m, _): t.ret(m[0], m[1] - 6, 11, 8, "#b9714a"); t.ret(m[0], m[1] - 6, 11, 1, "#f2b57f"); t.ret(m[0] + 2, m[1] - 3, 7, 1, "#7d4238"); t.ret(m[0] + 2, m[1] - 1, 5, 1, "#7d4238")
    A["rendido"] = ([f(None, incl=1, q=(-1, y0 + 6), pes=((-12, 0), (6, 0)), cab=(1, 4 + [0, 0, 1, 1][i]), maos=((-6, -5), (12, -10)), extra=chapa, vento=.05, fase=i * .5) for i in range(4)], 4, True)
    return A

def salva(nome, rel, A, fw, fh, cols=12):
    fo = Folha(fw, fh, cols)
    for n, (q, fps, lp) in A.items(): fo.anim(n, q, fps, lp)
    fo.salva(rel); return [k for q, _, _ in A.values() for k in q]

def gera():
    todos = []
    for n in NPCS: todos += salva(n, f"personagens/npcs/{n}", npc(n), FW, FH)
    prova(todos, "npcs.png", 2, 21)
    i = salva("sentinela", "personagens/inimigos/sentinela", sentinela(), 64, 52); prova(i, "sentinela.png", 3, 11)
    i = salva("mandacaru", "personagens/inimigos/mandacaru", mandacaru(), 48, 48) + salva("corvo", "personagens/inimigos/corvo", corvo(), 48, 40) + salva("cabra", "personagens/animais/cabra", cabra(), 36, 30) + salva("galinha", "personagens/animais/galinha", galinha(), 16, 14); prova(i, "inimigos.png", 3, 12)
    prova(salva("coronel", "personagens/chefes/coronel", coronel(), 112, 72, 8), "coronel.png", 2, 8)

if __name__ == "__main__": gera()
