"""Peças de fachada em escala de jogo: janelas, portas, sobrado da escada, coluna da bica, arco de passagem e viga."""
from objetos import *
CAL = ("#fff0ce", "#d8b48a", "#a07a80")

def janela(cd, ce, aberta=True):
    def f(p):
        p.ret(0, 0, 24, 26, CAL[2]); p.ret(2, 2, 20, 21, "#3a2148")
        if aberta:
            p.ret(6, 4, 12, 18, "#ffc890"); p.ret(6, 4, 12, 3, "#F78650"); p.ret(11, 4, 2, 18, "#713349"); p.ret(6, 12, 12, 1, "#713349")
            for x in (2, 18): p.ret(x, 2, 4, 21, cd); [p.ret(x, y, 4, 1, ce) for y in range(4, 23, 3)]
        else:
            p.ret(3, 2, 18, 21, cd); [p.ret(3, y, 18, 1, ce) for y in range(4, 23, 3)]; p.ret(11, 2, 2, 21, ce)
        p.ret(0, 23, 24, 3, CAL[1]); p.ret(0, 23, 24, 1, CAL[0])
    return T(26, 28, f)

def porta(cd, ce):
    def f(p):
        p.ret(0, 0, 26, 44, CAL[2]); p.ret(3, 3, 20, 41, cd); p.ret(3, 3, 20, 2, ce); p.ret(12, 3, 2, 41, ce)
        for x in (5, 15):
            for y in (8, 22): p.ret(x, y, 6, 11, ce); p.ret(x + 1, y + 1, 5, 1, cd)
        p.px(10, 24, "#FFD154"); p.px(15, 24, "#FFD154"); p.ret(0, 0, 26, 2, CAL[1])
    return T(28, 46, f)

def sobrado(p):
    """dois pisos com telhado; a escada da feira encosta nele"""
    b = p.h - 2; w, h = 104, 98; y0 = b - h; r = np.random.RandomState(5); yy, xx = np.mgrid[0:p.h, 0:p.w]; B = BAYER4[yy % 4, xx % 4]
    p.ret(8, y0, w, h, CAL[0]); p.ret(8, y0, 8, h, CAL[1]); m = (xx >= 8) & (xx < 8 + w) & (yy >= y0) & (yy < b)
    p.a[m & (yy < y0 + 12) & ((yy - y0) / 14 < B)] = cor(CAL[1]); p.a[m & (yy > b - 14) & ((b - yy) / 16 < B)] = cor(CAL[1]); p.ret(8, b - 6, w, 6, "#2E70CC"); p.ret(8, b - 6, w, 1, "#8198DA")
    p.ret(8, y0 + 46, w, 3, CAL[1]); p.ret(8, y0 + 49, w, 1, CAL[2])
    for _ in range(8): x, y = r.randint(16, w - 8), r.randint(y0 + 8, b - 14); p.ret(x, y, 7, 4, "#b56c5a"); p.ret(x, y, 7, 1, "#8a4a55"); p.ret(x + 3, y + 2, 1, 2, "#8a4a55")
    for x, c in ((30, True), (62, False), (86, True)): p.cola(janela("#429B8E", "#193640", c), x, y0 + 12)
    p.cola(porta("#429B8E", "#193640"), 36, b - 45); p.cola(janela("#429B8E", "#193640"), 76, b - 42)
    tel = 22
    for y in range(tel):
        l = int((tel - y) * .5)
        for x in range(l, w + 16 - l):
            q = (x + (y // 6) * 3) % 6; p.px(x, y0 - tel + y + 3, "#F78650" if q == 1 and y % 6 < 4 else "#dd6345" if q in (0, 2) else "#B94846" if q in (3, 4) else "#713349")
        if y % 6 == 5: p.ret(l, y0 - tel + y + 3, w + 16 - 2 * l, 1, "#713349")
    p.ret(0, y0 + 3, w + 16, 2, "#442761"); p.ret(11, y0 - tel + 2, w - 6, 2, "#FFBE78")

def coluna(p):
    """parede de pedra que segura a bica"""
    r = np.random.RandomState(3); p.ret(0, 0, 18, 74, "#4d2f58"); y = 0; k = 0
    while y < 74:
        for x in (-6 + (k % 2) * 6, 6 + (k % 2) * 6, 18): p.ret(max(0, x), y, min(11, 18 - max(0, x)), 7, ["#7d4a6a", "#8a5574", "#6b3f62"][r.randint(3)]); p.ret(max(0, x), y, min(11, 18 - max(0, x)), 1, "#b0788a")
        y += 8; k += 1
    p.ret(-1, 0, 20, 3, "#d99a7a")

def arco(p):
    """batente de passagem sob a torre"""
    p.ret(0, 0, 44, 6, CAL[1]); p.ret(0, 0, 44, 1, CAL[0]); p.ret(0, 5, 44, 1, CAL[2]); [p.ret(x, 6, 4, 4, CAL[2]) for x in (2, 38)]

def viga(p): p.ret(0, 2, 60, 6, MAD[2]); p.ret(0, 2, 60, 1, MAD[4]); p.ret(0, 7, 60, 1, MAD[0]); [p.ret(x, 0, 3, 10, FER[1]) for x in (4, 52)]

if __name__ == "__main__":
    PV.clear()
    for n, a, b in (("azul", "#2E70CC", "#18265A"), ("verde", "#429B8E", "#193640"), ("rubra", "#E51F3A", "#8c1434")):
        unico("janela_" + n, janela(a, b)); unico("janela_" + n + "_f", janela(a, b, False)); unico("porta_" + n, porta(a, b))
    unico("sobrado", T(122, 124, sobrado)); unico("coluna", T(20, 76, coluna)); unico("arco", T(46, 12, arco)); unico("viga", T(62, 12, viga))
    prova(PV, "fachadas.png", 3, 8)
