"""Composições originais do capítulo 0.1. Uso: python musicas.py [nome ...]"""
import sys
from instrumentos import *

def vento_na_lata(resposta=False):
    """sertão · 84 bpm · Ré com quarta aumentada e sétima menor; frases curtas que param para o eixo e o vento"""
    p = Pista(84, 96); A = "D4/.5 F#4/.5 A4/1 G#4/.5 A4/.5 B4/.5 A4/.5"; B = "C5/1 A4/.5 F#4/.5 G#4/.5 E4/.5 D4/1"; C = "A3/.5 D4/.5 E4/.5 F#4/1 E4/.5 C4/.5 D4/.5"
    D = "F#5!/1 E5/.5 C5/.5 D5/1 A4/1"; E = "B4/.5 C5/.5 B4/.5 A4/.5 F#4/1 E4/.5 F#4/.5"; F = "D4/.5 r/.5 A4+D5/1 r/2"
    fala = [A, B, "r/4", A, C, "r/4", D, E, B, "r/4", A.replace("D4/.5", "C4/.5", 1), F, D, "C5/.5 B4/.5 A4/1 G#4/.5 F#4/.5 E4/1", C, "r/4", A, B, E, "D4+A4/2 r/2", "r/4", D, C, "D4+A4+D5/3 r/1"]
    for i, f in enumerate(fala): p.toca(viola, f, i * 4, .95, -.12, .35, 1.9)
    grave = {0: "D3/2 A2/1 D3/1", 1: "C3/2 G2/1 A2/1", 2: "D3/3 r/1"}; ordem = [0, 1, 2, 0, 0, 2, 0, 1, 0, 2, 1, 2, 0, 1, 0, 2, 0, 1, 0, 2, 2, 0, 0, 2]
    for i, o in enumerate(ordem): p.toca(viola, grave[o], i * 4, .8, .1, .3, 1.7, brilho=.3)
    for i in (6, 7, 8, 12, 13, 14, 17, 18, 21, 22):     # dedilhado de apoio só nos trechos cheios
        ac = [("D3", "A3", "F#4"), ("C3", "G3", "E4")][ordem[i] == 1]; p.toca(viola, " ".join(f"r/.5 {ac[1]}/.5 {ac[2]}/.5 {ac[1]}/.5" for _ in range(2)), i * 4, .38, .35, .4, 1.4, brilho=.4)
    for i in (2, 9, 15, 20): p.poe(eixo(.9, 1.5, 290 + i * 4), i * 4 + .6, .5, .5); p.poe(lata(.8, 610), i * 4 + 2.5, -.4, .6); p.poe(lata(.4, 742), i * 4 + 3.0, -.3, .6)
    for i in (5, 11, 19): p.poe(lata(.6, 560), i * 4 + 1.5, .45, .6)
    for i in list(range(6, 9)) + list(range(12, 15)) + list(range(16, 19)) + [21, 22]: p.bate("x..o..x.", {"x": (zabumba(.42, "abafado"), 0, .1), "o": (ganza(.8), .3, .2)}, i * 4, .5)
    if resposta:        # depois da água: o fole responde nas pausas e a zabumba acorda
        for i, f in ((2, "A4/.5 B4/.5 C5/.5 B4/.5 A4/1 F#4/1"), (5, "D5/1 C5/.5 A4/.5 B4/1 A4/1"), (9, "F#4/.5 A4/.5 D5/1 C5/.5 B4/.5 A4/1"), (11, "r/2 A4/.5 G#4/.5 A4/1"), (15, "D5/.5 E5/.5 F#5/1 E5/.5 D5/.5 A4/1"), (19, "r/2 C5/.5 B4/.5 A4/1"), (20, "F#4/.5 G#4/.5 A4/.5 B4/.5 C5/1 D5/1"), (23, "r/2 A4/1 D5/1")): p.toca(sanfona, f, i * 4, 1.0, .22, .35, .95)
        for i in range(24): p.toca(sanfona, ("F#3+A3/4" if ordem[i] != 1 else "E3+G3/4"), i * 4, .32, -.3, .4, .98)
        for i in range(24): p.bate("G..m.mG.", {"G": (zabumba(.5), 0, .1), "m": (zabumba(.5, "bacalhau"), .1, .15)}, i * 4, .5); p.bate("tutTtutT", {"t": (triangulo(.35), .4, .2), "T": (triangulo(.45, True), .4, .2)}, i * 4, .5)
    v = ruido_vento(p.n, 5, 380) * .05; p.x += np.stack([v, np.roll(v, SR // 3)], 1); return p.final(.105)

def peso_de_mel():
    """vila · xote 92 bpm · Sol; melodia de sanfona em pergunta e resposta, viola no contratempo"""
    p = Pista(92, 96); I = {"G": ("G2", "G3+B3+D4"), "C": ("C3", "G3+C4+E4"), "D": ("D3", "F#3+A3+D4"), "F": ("F2", "F3+A3+C4"), "Em": ("E3", "G3+B3+E4"), "Am": ("A2", "A3+C4+E4")}
    har = "G G C G Em Am D D G G F C G D G G C C G Em Am D G G".split(); dn = lambda n: n[:-1] + str(int(n[-1]) + (1 if n[0] in "GAF" and n[-1] == "2" else 0))
    mel = ["B4/.75 D5/.25 D5/.5 B4/.5 A4/.5 G4/.5 A4/.5 B4/.5", "G4/1.5 r/.5 D4/.5 G4/.5 A4/.5 B4/.5", "C5/.75 E5/.25 E5/.5 C5/.5 B4/.5 A4/.5 G4/1", "B4/1 A4/.5 G4/.5 D4/1 r/1",
           "E5/.75 D5/.25 B4/.5 G4/.5 B4/1 A4/.5 G4/.5", "A4/.75 C5/.25 E5/.5 C5/.5 A4/1 r/1", "D5/.5 C5/.5 A4/.5 F#4/.5 A4/1 G4/.5 F#4/.5", "A4/2 r/2",
           "B4/.75 D5/.25 G5/.5 D5/.5 B4/.5 A4/.5 G4/.5 A4/.5", "B4/1.5 r/.5 G4/.5 B4/.5 D5/1", "C5/.75 A4/.25 F4/.5 A4/.5 C5/1 A4/.5 F4/.5", "E4/.5 G4/.5 C5/1 B4/.5 A4/.5 G4/1",
           "D5/1 B4/.5 G4/.5 A4/.5 B4/.5 G4/1", "F#4/.5 A4/.5 D5/.5 C5/.5 A4/1 F#4/1", "G4/3 r/1", "r/4",
           "E5/1.5 D5/.5 C5/1 r/1", "G5/1 E5/.5 C5/.5 D5/1 r/1", "D5/1.5 B4/.5 G4/1 r/1", "E5/.5 D5/.5 B4/.5 G4/.5 E4/1 r/1", "A4/.5 B4/.5 C5/.5 E5/.5 D5/.5 C5/.5 A4/1", "F#4/.5 A4/.5 C5/.5 A4/.5 D5/2", "B4/.75 A4/.25 G4/.5 A4/.5 B4/.5 D5/.5 G4/1", "G4/2 r/2"]
    for i, (h, m) in enumerate(zip(har, mel)):
        t = i * 4; bx, ac = I[h]; q = {"G": "D3", "C": "G2", "D": "A2", "F": "C3", "Em": "B2", "Am": "E3"}[h]
        p.toca(sanfona, m, t, .95 if i < 16 else .85, .12, .3, .92); p.toca(baixo, f"{bx}/1.5 {bx}/.5 {q}/1.5 {q}/.5", t, .75, 0, .08, 1.0)
        p.toca(viola, " ".join(f"r/.5 {ac}/.5" for _ in range(4)), t, .30, -.38, .25, .8, brilho=.45)
        if 8 <= i < 16: p.toca(sanfona, ac + "/4", t, .20, -.25, .35, .98)
        if i >= 16: p.toca(viola, {"C": "E4/.5 G4/.5 C5/.5 G4/.5 E4/.5 G4/.5 C5/1", "G": "D4/.5 G4/.5 B4/.5 G4/.5 D4/.5 G4/.5 B4/1", "Em": "E4/.5 G4/.5 B4/.5 G4/.5 E4/2", "Am": "C4/.5 E4/.5 A4/.5 E4/.5 C4/2", "D": "D4/.5 F#4/.5 A4/.5 F#4/.5 D4/2", "F": "F4/4"}[h], t, .42, .4, .35, 1.4)
        p.bate("G..mg..mG..mg.m.", {"G": (zabumba(.62), 0, .08), "g": (zabumba(.42), 0, .08), "m": (zabumba(.5, "bacalhau"), .15, .15)}, t, .25)
        p.bate("tuTututTu" if False else "t.T.t.T.", {"t": (triangulo(.30), .45, .15), "T": (triangulo(.42, True), .45, .2)}, t, .5)
    return p.final(.11)

def pena_sobre_pedra():
    """vale · 70 bpm · Lá menor com sexta maior e segunda baixa de passagem; rabeca espaçada, pulso contido, silêncio antes da rajada"""
    p = Pista(70, 80)
    fr = {0: "A4/2.5 C5/.5 B4/1", 1: "~E4/3 r/1", 3: "F#4/1 A4/.5 G4/.5 E4/2", 4: "D4/1 ~E4/3", 6: "E5/1.5 D5/.5 C5/1 B4/1", 7: "~A4/3 r/1", 8: "Bb4/1.5 A4/.5 F4/1 E4/1", 10: "A4/1 C5/1 E5/1 F#5/1", 11: "~E5/2.5 D5/.5 B4/1", 12: "C5/1 A4/.5 F#4/.5 G4/2", 13: "~E4/3 r/1", 15: "D5/1.5 C5/.5 A4/2", 16: "Bb4/1 A4/1 G4/.5 F4/.5 E4/1", 17: "~A4/3 r/1"}
    for i, f in fr.items(): p.toca(rabeca, f, i * 4, .85, .18, .55, 1.02)
    ped = ["A2", "A2", "A2", "D3", "D3", "A2", "A2", "A2", "F2", "E2", "A2", "A2", "C3", "E2", "E2", "D3", "F2", "A2", "A2", "E2"]
    for i, b in enumerate(ped):
        if i in (9, 14, 19):       # vãos: só vento e pedra
            p.poe(zabumba(.35, "abafado"), i * 4, 0, .5); continue
        p.toca(baixo, f"{b}/1.5 {b}/.5 r/2" if i % 2 else f"{b}/2 r/1 {b}/1", i * 4, .8, 0, .2, 1.3); p.poe(zabumba(.40), i * 4, 0, .25); p.poe(zabumba(.24, "abafado"), i * 4 + 1.5, 0, .3); p.poe(zabumba(.28, "abafado"), i * 4 + 2.5, 0, .3)
        if i in (3, 4, 6, 7, 10, 11, 12, 15, 16, 17): n = {"A2": "A3/.5 E4/.5 r/1 C4/.5 E4/.5 r/1", "D3": "A3/.5 D4/.5 r/1 F#4/.5 D4/.5 r/1", "F2": "A3/.5 C4/.5 r/1 F4/.5 C4/.5 r/1", "C3": "G3/.5 C4/.5 r/1 E4/.5 C4/.5 r/1", "E2": "G3/.5 B3/.5 r/3"}[b]; p.toca(viola, n, i * 4, .42, -.4, .5, 2.2, brilho=.35)
    for i in (2, 5, 13, 18): p.toca(rabeca, {2: "A3+E4/4", 5: "A3+E4/4", 13: "E3+B3/4", 18: "A3+E4/4"}[i], i * 4, .30, -.2, .6, 1.0, aspero=.9)
    for i in (1, 7, 12, 17): p.poe(lata(.22, 930), i * 4 + 3, .5, .9)
    v = ruido_vento(p.n, 11, 300, .6) * .045; p.x += np.stack([v, np.roll(v, SR // 2)], 1); return p.final(.10, 2.4, 1.1)

def ferro_sem_dono(camada):
    """duelo · 138 bpm · marcha quebrada em 4+3; Mi com segunda baixa. Três camadas do mesmo comprimento, somadas por etapa"""
    p = Pista(138, 7 * 24); T = 7
    if camada == 1:
        for i in range(24):
            p.bate("G..mG.m." + "G.mG.m", {"G": (zabumba(.8), 0, .06), "m": (zabumba(.75, "bacalhau"), .1, .1)}, i * T, .5)
            b = ["E2", "E2", "F2", "E2", "G2", "F2", "E2", "D2"][i % 8] if i < 16 else ["A2", "G2", "F2", "E2"][i % 4]; p.toca(baixo, f"{b}/1 {b}/.5 {b}/.5 {b}/1 {b}/1 | {b}/1 {b}/1 {b}/1", i * T, .85, 0, .06, .9)
        mel = {0: "E4!/.5 F4/.5 E4/.5 D4/.5 E4/2 | r/3", 2: "F4!/.5 A4/.5 G4/.5 F4/.5 E4/2 | D4/.5 E4/.5 r/2", 4: "G4!/.5 B4/.5 A4/.5 G4/.5 F4/2 | E4/1 D4/1 r/1", 6: "E4!/.5 G4/.5 F4/.5 E4/.5 D4/1 C4/1 | E4/2 r/1", 8: "B4!/1 A4/.5 G4/.5 F4/1 E4/1 | F4/.5 G4/.5 r/2", 10: "A4!/.5 C5/.5 B4/.5 A4/.5 G4/2 | r/3", 12: "B4!/.5 D5/.5 C5/.5 B4/.5 A4/1 G4/1 | F4/1 E4/2", 14: "E4!/.5 F4/.5 G4/.5 A4/.5 B4/2 | C5/.5 B4/.5 A4/.5 G4/.5 F4/1", 16: "C5!/1.5 B4/.5 A4/2 | G4/1 A4/2", 17: "B4!/1.5 A4/.5 G4/2 | F4/1 G4/2", 18: "A4!/1.5 G4/.5 F4/2 | E4/1 F4/2", 19: "E4/4 | r/3", 20: "C5!/.5 E5/.5 D5/.5 C5/.5 B4/2 | A4/3", 21: "B4!/.5 D5/.5 C5/.5 B4/.5 A4/2 | G4/3", 22: "A4!/.5 C5/.5 B4/.5 A4/.5 G4/1 F4/1 | E4/1 F4/1 G4/1", 23: "E4!/2 E4/2 | r/3"}
        for i, m in mel.items(): p.toca(sanfona, m, i * T, 1.0, .15, .2, .75)
    elif camada == 2:
        for i in range(24):
            ac = [("E3+B3+E4", "F3+C4"), ("E3+B3", "D3+A3")][i % 2]; p.toca(viola, f"r/.5 {ac[0]}/.5 r/.5 {ac[0]}/.5 r/.5 {ac[0]}/.5 {ac[1]}/1 | r/.5 {ac[0]}/.5 {ac[1]}/1 r/1", i * T, .62, -.4, .15, .6, brilho=.7); p.bate("t.Tt.T.t" + "T.t.T.", {"t": (triangulo(.5), .5, .1), "T": (triangulo(.55, True), .5, .12)}, i * T, .5)
        for i in (3, 7, 11, 15, 19, 23): p.toca(sanfona, "r/4 | E3+E4/.5 F3+F4/.5 E3+E4/.5 r/1.5", i * T, .9, .3, .2, .7)
    else:
        for i in range(24): p.bate("n.nnn.nnn.nnnn", {"n": (ganza(.9), -.3, .1)}, i * T, .5); p.poe(lata(.5, 410), i * T + 4, .4, .25)
        for i in range(0, 24, 2): p.toca(rabeca, ["E5/3.5 F5/.5 | E5/3", "B4/3.5 C5/.5 | D5/3", "G5/2 F5/2 | E5/3", "E5/1 D5/1 C5/1 B4/1 | A4/1 B4/2"][(i // 2) % 4], i * T, .62, .32, .35, .98, aspero=.9)
        for i in range(1, 24, 2): p.toca(rabeca, "E4+B4/.5 r/.5 E4+B4/.5 r/.5 F4+C5/1 r/1 | E4+B4/1 r/2", i * T, .5, .32, .3, .8, aspero=1.0)
    return p

def resolucao():
    """o cadeado cede: Mi baixo vira Ré e a frase do sertão volta inteira"""
    p = Pista(84, 22); p.circ = False
    p.toca(sanfona, "E4/1 F4/.5 E4/.5 D4/2", 0, .8, .1, .5); p.toca(viola, "D3/.5 A3/.5 D4/.5 F#4/.5 A4/1 G#4/.5 A4/.5 B4/.5 A4/.5 D5/2", 4, 1.0, -.2, .5, 2.4); p.toca(sanfona, "r/2 D4+F#4/2 | E4+A4/2 F#4+A4/6", 4, .55, .25, .5); p.toca(rabeca, "r/4 A4/2 ~B4/1 ~D5/5", 4, .6, .3, .6)
    p.toca(baixo, "D2/4 D2/2 A2/2 D2/6", 4, .9, 0, .2, 1.4); [p.poe(zabumba(v), t, 0, .3) for t, v in ((0, .6), (4, .8), (8, .6), (12, .9))]; p.poe(sino(.5, 293.7, 6), 12, 0, .5); p.poe(triangulo(.7, True), 12, .4, .4)
    y = p.final(.11, 2.0); y[-SR * 2:] *= np.linspace(1, 0, SR * 2)[:, None]; return y

def titulo():
    """variação da abertura: a mesma frase em andamento largo, com rabeca e pedal de fole"""
    p = Pista(66, 64)
    for i, f in enumerate(["D4/1 F#4/1 A4/2", "G#4/.5 A4/.5 B4/1 A4/2", "C5/2 A4/1 F#4/1", "E4/1 D4/3", "A3/1 D4/1 F#4/2", "E4/1 C4/1 D4/2", "r/4", "D5+A4/3 r/1"] * 2): p.toca(viola, f, i * 4, .9, -.15, .5, 2.2, brilho=.45)
    for i, g in enumerate(["D3", "D3", "C3", "D3", "G2", "C3", "D3", "D3"] * 2): p.toca(viola, f"{g}/4", i * 4, .75, .1, .4, 1.5, brilho=.25); p.toca(sanfona, {"D3": "A3+D4/4", "C3": "G3+C4/4", "G2": "G3+B3/4"}[g], i * 4, .26, .2, .5, 1.0)
    for i, f in ((8, "A4/3 ~B4/1"), (9, "~A4/4"), (10, "C5/2 ~B4/1 A4/1"), (11, "~F#4/4"), (12, "D5/3 ~C5/1"), (13, "~A4/4"), (14, "F#4/1 A4/1 ~D5/2"), (15, "~D5/3 r/1")): p.toca(rabeca, f, i * 4, .62, .25, .7, 1.05)
    p.poe(eixo(.6, 1.7, 280), 6 * 4 + 1, .4, .6); p.poe(eixo(.5, 1.5, 300), 14 * 4 + .5, .4, .6); p.poe(lata(.4, 610), 7 * 4 + 2, -.4, .7); v = ruido_vento(p.n, 7, 360) * .045; p.x += np.stack([v, np.roll(v, SR // 3)], 1); return p.final(.10, 2.2)

if __name__ == "__main__":
    q = sys.argv[1:]
    if not q or "vento" in q: grava_ogg("musicas/vento_na_lata.ogg", vento_na_lata())
    if not q or "vento2" in q: grava_ogg("musicas/vento_na_lata_agua.ogg", vento_na_lata(True))
    if not q or "mel" in q: grava_ogg("musicas/peso_de_mel.ogg", peso_de_mel())
    if not q or "pena" in q: grava_ogg("musicas/pena_sobre_pedra.ogg", pena_sobre_pedra())
    if not q or "ferro" in q:
        for c, r in ((1, .11), (2, .055), (3, .055)): grava_ogg("musicas/ferro_sem_dono_%d.ogg" % c, ferro_sem_dono(c).final(r, 1.0, .5))
    if not q or "curtas" in q: grava_ogg("musicas/resolucao.ogg", resolucao()); grava_ogg("musicas/titulo.ogg", titulo())
