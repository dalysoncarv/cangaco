"""Laje e mandacaru em primeiro plano da tela de título."""
import random
from pincel import *
t = Tela(640, 360); r = random.Random(7)
topo = 272
def borda(x): return topo if x < 262 else topo + int((x - 262) * 1.1) + (int(x / 7) * 5) % 9
for x in range(0, 330):
    y0 = borda(x)
    for y in range(y0, 360):
        b = BAYER4[y % 4, x % 4]; fundo = (y - y0) / 70
        t.px(x, y, "#241740" if fundo > b * 1.0 else "#442761")
    t.px(x, y0, "#ffb27a" if x < 262 else "#dd6a9a"); t.px(x, y0 + 1, "#c9566e")
# tijolos à mostra e rachaduras
for i in range(46):
    x = r.randrange(4, 270); y = topo + 10 + r.randrange(0, 70); y -= y % 7; x -= (x + (y // 7 % 2) * 6) % 13
    if y > borda(x) + 6 and y > borda(x + 11) + 6: t.ret(x, y, 11, 5, r.choice(["#54306e", "#5e356f", "#33204f"])); t.ret(x, y, 11, 1, "#8a4676")
# beiral de telha: meia-cana com luz de cima
for x in range(-4, 262, 11):
    t.ret(x, topo + 2, 10, 5, "#8c3c4c"); t.ret(x, topo + 2, 10, 1, "#f28a6c"); t.ret(x + 8, topo + 3, 2, 4, "#4d2348"); t.ret(x + 1, topo + 7, 8, 1, "#241740")
# mandacaru grande à esquerda, recortado contra o sol
def braco(x, y0, y1, w):
    t.ret(x, y0 + 2, w, y1 - y0 - 2, "#2a1a48"); t.ret(x + 1, y0, w - 2, 2, "#2a1a48"); t.ret(x + w - 1, y0 + 2, 1, y1 - y0 - 2, "#dd6a9a"); t.ret(x + w // 2, y0 + 2, 1, y1 - y0 - 2, "#442761")
    for y in range(y0 + 4, y1, 6): t.px(x - 1, y, "#442761"); t.px(x + w, y + 2, "#f28a9c")
braco(48, 176, topo, 13); braco(26, 200, 236, 10); t.ret(26, 234, 24, 9, "#2a1a48"); t.ret(28, 242, 22, 1, "#442761"); braco(74, 190, 222, 10); t.ret(60, 220, 24, 9, "#2a1a48"); t.ret(61, 220, 13, 1, "#dd6a9a")
for x, y in ((53, 172), (30, 196), (78, 186)): t.ret(x, y, 4, 4, "#FFF0CE"); t.ret(x - 1, y + 2, 6, 2, "#ff9e8a")
# cerca e capim na quebra
for x in (286, 300): t.ret(x, borda(x) - 16, 3, 20, "#241740"); t.ret(x + 2, borda(x) - 16, 1, 18, "#dd6a9a")
t.linha(286, borda(286) - 10, 303, borda(300) - 9, "#241740")
for i in range(30):
    x = r.randrange(90, 320)
    if 170 < x < 225: continue
    y = borda(x); h = r.randrange(3, 8); t.linha(x, y, x + h // 2 + 1, y - h, "#33204f")
t.salva("interfaces/titulo/laje.png")
