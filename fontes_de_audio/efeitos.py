"""Efeitos, ambientes e vozes. WAV 16 bits mono para disparos curtos, OGG circular para ambientes."""
import wave, sys
from instrumentos import *
R = lambda s=0: np.random.RandomState(int(s * 10))

def wav(rel, x, pico=.7):
    p = os.path.join(AUD, rel + ".wav"); os.makedirs(os.path.dirname(p), exist_ok=True); x = np.asarray(x, float); x = x - x.mean(); x = x / max(1e-9, np.abs(x).max()) * pico
    k = min(len(x), 64); x[:k] *= np.linspace(0, 1, k); k = min(len(x), 400); x[-k:] *= np.linspace(1, 0, k)
    with wave.open(p, "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes())
    return rel
def ruido(d, s=0): return R(s).randn(int(d * SR))
def dec(d, z): return np.exp(-tempo(d) * z)
def varre(d, f0, f1, curva=1.0): t = tempo(d); u = (t / d) ** curva; return np.sin(2 * np.pi * np.cumsum(f0 * (f1 / f0) ** u) / SR)
def soma(*partes):
    n = max(int(t * SR) + len(y) for t, y in partes); x = np.zeros(n)
    for t, y in partes: i = int(t * SR); x[i:i + len(y)] += y
    return x
def modos(d, fs, s=0): t = tempo(d); r = R(s); return sum(a * np.sin(2 * np.pi * f * t + r.uniform(0, 6)) * np.exp(-t * z) for f, a, z in fs)
def estalo(d=.03, f=3000, s=0): return filtro(ruido(d, s), f, "pf", 1.2) * dec(d, 160)
def pano(d, f0, f1, s=0):
    """tecido cortando o ar"""
    n = int(d * SR); r = ruido(d, s); y = np.zeros(n); k = 6
    for i in range(k): c = f0 * (f1 / f0) ** (i / (k - 1)); w = np.clip(1 - np.abs(np.linspace(0, k - 1, n) - i), 0, 1); y += filtro(r, c, "pf", 1.6) * w
    return y * np.sin(np.pi * np.linspace(0, 1, n) ** .6)

def passos():
    for i in range(3):
        wav(f"efeitos/passo_areia_{i+1}", filtro(ruido(.09, i), 1500 + 250 * i, "pf", .7) * dec(.09, 42) + .3 * filtro(ruido(.09, i + 9), 260, "pb") * dec(.09, 55), .34)
        wav(f"efeitos/passo_rocha_{i+1}", soma((0, estalo(.05, 2300 + 200 * i, i)), (0, .5 * modos(.07, ((410 + 30 * i, 1, 70), (980, .5, 90)), i))), .36)
        wav(f"efeitos/passo_telha_{i+1}", modos(.12, ((890 + 60 * i, 1, 42), (1730 + 40 * i, .6, 55), (2890, .3, 80)), i) + .4 * estalo(.12, 3500, i), .34)
        wav(f"efeitos/passo_madeira_{i+1}", modos(.12, ((210 + 14 * i, 1, 38), (430 + 20 * i, .6, 50), (760, .25, 70)), i) + .2 * estalo(.12, 1400, i), .42)
        wav(f"efeitos/passo_agua_{i+1}", filtro(ruido(.16, i), 1100 + 300 * i, "pf", 1.4) * dec(.16, 20) * (1 + .6 * np.sin(2 * np.pi * (28 + 5 * i) * tempo(.16))), .36)
    wav("efeitos/pouso_terra", filtro(ruido(.2, 1), 420, "pb") * dec(.2, 26) + .8 * varre(.2, 130, 55) * dec(.2, 24), .5); wav("efeitos/pouso_madeira", modos(.24, ((150, 1, 20), (320, .7, 28), (610, .3, 40))) + .3 * estalo(.24, 1200), .5); wav("efeitos/pouso_telha", modos(.24, ((620, 1, 26), (1310, .7, 34), (2210, .4, 44))) + .5 * estalo(.24, 2600), .46)

def heroi():
    for i in range(3): wav(f"efeitos/pulo_{i+1}", .5 * pano(.17, 500, 1500 + 200 * i, i) + .35 * varre(.17, 190 + 12 * i, 370 + 20 * i) * dec(.17, 14), .40)
    wav("efeitos/dash", soma((0, pano(.30, 900, 3200, 3)), (0, .8 * varre(.12, 210, 80) * dec(.12, 20)), (.02, .2 * modos(.25, ((1480, 1, 12), (2220, .6, 14))))), .62)
    wav("efeitos/laco", soma((0, pano(.20, 700, 2600, 5)), (.10, .5 * estalo(.04, 2800, 2))), .55); wav("efeitos/laco_ar", soma((0, pano(.16, 1100, 3000, 6)), (.09, .9 * estalo(.05, 3600, 4))), .50)
    wav("efeitos/laco_metal", modos(.6, ((1318, 1, 8), (2637, .5, 11), (3520, .4, 14), (5270, .2, 20))) + .5 * estalo(.6, 4200, 1), .50); wav("efeitos/bloqueio", modos(.25, ((520, 1, 22), (1190, .8, 28), (2480, .5, 36))) + .5 * estalo(.25, 1800), .5)
    wav("efeitos/dano", soma((0, 1.0 * varre(.28, 420, 130) * dec(.28, 9)), (0, .7 * filtro(ruido(.2, 2), 900, "pf") * dec(.2, 22)), (.05, .4 * corda(50, .3, .9, 7) * 2)), .72); wav("efeitos/morte", soma((0, varre(.7, 330, 70, .7) * dec(.7, 3.2)), (0, .8 * filtro(ruido(.5, 3), 700, "pb") * dec(.5, 9)), (.12, 1.4 * corda(45, .7, .7, 2)), (.16, 1.2 * corda(46, .7, .7, 3))), .72)
    wav("efeitos/retorno", soma(*[(i * .055, 1.0 * corda(m, .5, .6, i)) for i, m in enumerate((62, 66, 69, 74))]), .42)
    wav("efeitos/moeda", soma((0, modos(.10, ((1976, 1, 14), (3951, .4, 20)))), (.07, modos(.5, ((2637, 1, 7), (5274, .35, 11), (7900, .15, 15))))), .46); wav("efeitos/item", soma(*[(t, corda(m, 1.0, .7, i) + .25 * modos(1.0, ((hz(m) * 2, 1, 4),))) for i, (t, m) in enumerate(((0, 62), (.10, 68), (.20, 69), (.32, 74), (.32, 78)))]), .55)
    wav("efeitos/chapeu", soma((0, pano(.2, 400, 1200, 8)), (.12, .8 * filtro(ruido(.06, 8), 700, "pb") * dec(.06, 60)), *[(.22 + i * .08, .9 * corda(m, .9, .7, i)) for i, m in enumerate((69, 73, 76, 81))]), .55); wav("efeitos/revela", soma(*[(i * .07, modos(.6, ((hz(m), 1, 6), (hz(m) * 2.76, .3, 12)))) for i, m in enumerate((74, 78, 80, 86))]), .42); wav("efeitos/descanso", soma(*[(i * .12, corda(m, 1.6, .45, i)) for i, m in enumerate((50, 57, 62, 66, 69))]), .5)

def mundo():
    wav("efeitos/telha_range", sum(modos(.32, ((760 * k, 1 / k, 9), (1290 * k, .5 / k, 12)), k) for k in (1, 1.7)) * (.5 + .5 * np.sign(np.sin(2 * np.pi * 26 * tempo(.32)))), .5); wav("efeitos/telha_quebra", soma(*[(t, a * modos(.16, ((f, 1, 34), (f * 2.3, .6, 48)), i)) for i, (t, a, f) in enumerate(((0, 1, 700), (.03, .8, 1100), (.08, .7, 860), (.13, .5, 1420), (.20, .4, 980)))], (0, .6 * filtro(ruido(.25, 4), 1700, "pf") * dec(.25, 18))), .6)
    clang = lambda f, d=.5, s=0: modos(d, ((f, 1, 9), (f * 1.47, .7, 11), (f * 2.09, .6, 14), (f * 3.1, .35, 20)), s)
    wav("efeitos/trava", soma((0, clang(310, .4)), (.11, 1.1 * clang(196, .7, 2)), (.11, .7 * estalo(.05, 1600))), .62); wav("efeitos/portao", soma(*[(i * .09, .55 * clang(240 + 14 * (i % 3), .22, i)) for i in range(9)], (.84, 1.2 * clang(150, .6, 5))), .55); wav("efeitos/valvula", soma((0, 6 * eixo(1.0, .9, 420)), (.75, .6 * clang(280, .4)), (.7, .5 * filtro(ruido(.6, 6), 1300, "pf", .8) * env(int(.6 * SR), .3, .2))), .55)
    wav("efeitos/corda", soma((0, .7 * filtro(ruido(.25, 7), 900, "pf", 1.5) * np.abs(np.sin(2 * np.pi * 19 * tempo(.25)))), (.2, modos(.2, ((180, 1, 20),)))), .5); wav("efeitos/eixo", eixo(1.0, 1.3, 300), .42); wav("efeitos/rajada", pano(1.2, 260, 900, 12) + .5 * pano(1.2, 900, 2400, 13), .60)
    wav("efeitos/sino", sino(1, 311, 4.5), .72); wav("efeitos/comporta", soma((0, .9 * clang(98, 1.0)), (.05, 5 * eixo(1.0, 1.6, 130)), *[(.6 + i * .16, .5 * clang(140, .3, i)) for i in range(11)], (.5, .8 * filtro(ruido(2.2, 8), 120, "pb") * env(int(2.2 * SR), .4, .8))), .72)
    n = int(2.6 * SR); wav("efeitos/agua_solta", (filtro(ruido(2.6, 9), 700, "pf", .5) + .6 * filtro(ruido(2.6, 10), 2600, "pf", .6)) * env(n, .5, 1.4), .62); wav("efeitos/ricochete", varre(.22, 3400, 1300) * dec(.22, 16) + .4 * estalo(.22, 3000), .4); wav("efeitos/espinho_bate", modos(.08, ((1250, 1, 60), (2100, .5, 80))), .34)
    wav("efeitos/cabra", (lambda t: sum(np.sin(2 * np.pi * k * np.cumsum(330 + 14 * np.sign(np.sin(2 * np.pi * 9 * t))) / SR) / k ** .8 * (1 / (1 + ((k * 330 - 1100) / 700) ** 2)) for k in range(1, 12)) * (.65 + .35 * np.sin(2 * np.pi * 9 * t)) * env(len(t), .04, .2))(tempo(.62)), .36)
    wav("efeitos/galinha", soma(*[(t0, (lambda t: sum(np.sin(2 * np.pi * k * np.cumsum(f * (1 + .35 * np.exp(-t * 30))) / SR) / k for k in range(1, 7)) * env(len(t), .008, .05))(tempo(.09))) for t0, f in ((0, 520), (.16, 540), (.31, 500), (.46, 720))]), .30)

def inimigos():
    wav("efeitos/mandacaru_encolhe", (lambda t: filtro(ruido(.55, 1), 500, "pf", 1.2) * np.abs(np.sin(2 * np.pi * (9 + 20 * t) * t)) * (t / .55) + .5 * varre(.55, 95, 210) * (t / .55))(tempo(.55)), .55); wav("efeitos/espinhos", soma(*[(i * .018, pano(.10, 2200, 4200, i)) for i in range(3)], (0, .6 * varre(.12, 300, 120) * dec(.12, 25))), .55); wav("efeitos/mandacaru_cai", soma((0, varre(.4, 240, 70) * dec(.4, 7)), (0, .6 * filtro(ruido(.3, 2), 800, "pf") * dec(.3, 14))), .55)
    clique = lambda s=0: estalo(.03, 2600, s) + .5 * modos(.03, ((1500, 1, 120),))
    tiro = lambda g, s: soma((0, 1.6 * filtro(ruido(.35, s), 1500, "pb") * dec(.35, 22)), (0, 1.1 * varre(.3, 170 * g, 42) * dec(.3, 14)), (0, .7 * estalo(.03, 4000, s)))
    wav("efeitos/sentinela_mira", soma((0, clique(1)), (.09, clique(2)), (.12, .35 * modos(.25, ((990, 1, 12),)))), .55); wav("efeitos/tiro", tiro(1, 4), .68); wav("efeitos/tiro_coronel", tiro(.7, 5), .78); wav("efeitos/recarga", soma((0, clique(3)), (.22, .8 * clique(4)), (.42, 1.1 * clique(5)), (.45, .4 * modos(.1, ((520, 1, 40),)))), .5)
    voz = lambda f0, f1, d, s: sum(np.sin(2 * np.pi * k * np.cumsum(f0 * (f1 / f0) ** (tempo(d) / d)) / SR) / k for k in range(1, 9)) * env(int(d * SR), .01, .08) + .15 * ruido(d, s) * dec(d, 18)
    wav("efeitos/sentinela_dano", filtro(voz(190, 130, .2, 1), 1400), .48); wav("efeitos/sentinela_cai", soma((0, filtro(voz(180, 90, .4, 2), 1100)), (.32, varre(.25, 120, 48) * dec(.25, 16) * 2)), .55)
    corvo = lambda f, d, s: filtro(sum(np.sin(2 * np.pi * k * np.cumsum(f * (1 - .25 * tempo(d) / d) * (1 + .06 * filtro(ruido(d, s), 90, "pb"))) / SR) / k ** .5 for k in range(1, 14)), 1700, "pf", 1.1) * env(int(d * SR), .012, .08)
    wav("efeitos/corvo_grita", soma((0, corvo(480, .20, 1)), (.24, corvo(440, .26, 2))), .62); wav("efeitos/corvo_mergulho", soma((0, varre(.42, 1500, 420) * env(int(.42 * SR), .05, .1) * .4), (0, pano(.42, 2400, 700, 4))), .60); asa = lambda s: filtro(ruido(.09, s), 520, "pf", 1) * np.sin(np.pi * np.linspace(0, 1, int(.09 * SR)))
    wav("efeitos/asas", soma(*[(i * .13, asa(i)) for i in range(4)]), .42); wav("efeitos/corvo_pousa", soma((0, asa(2)), (.05, filtro(ruido(.14, 6), 350, "pb") * dec(.14, 30) * 2)), .5); wav("efeitos/corvo_cai", soma((0, corvo(420, .3, 5)), (.2, asa(3)), (.3, asa(4))), .52)

def coronel():
    clang = lambda f, d=.5, s=0: modos(d, ((f, 1, 9), (f * 1.47, .7, 11), (f * 2.09, .6, 14), (f * 3.1, .35, 20)), s)
    # três avisos com contorno próprio: reto, subindo, descendo
    wav("efeitos/coronel_mira", soma((0, estalo(.04, 2400, 1)), (.02, .7 * modos(.5, ((880, 1, 6), (1760, .3, 9)))), (.30, .8 * estalo(.04, 2400, 2))), .66); wav("efeitos/coronel_mira_alta", soma((0, modos(.16, ((988, 1, 14),))), (.12, modos(.18, ((1318, 1, 12),))), (.24, modos(.3, ((1976, 1, 9), (3952, .2, 14))))), .60); wav("efeitos/coronel_mira_baixa", soma((0, modos(.16, ((520, 1, 12), (1040, .4, 16)))), (.12, modos(.18, ((390, 1, 11), (780, .4, 15)))), (.24, modos(.34, ((260, 1, 8), (520, .5, 11))))), .70)
    wav("efeitos/coronel_recarga", soma((0, clang(720, .16, 1)), (.24, 1.0 * estalo(.04, 1800, 3)), (.28, clang(560, .2, 2)), (.60, 1.2 * estalo(.05, 2600, 4))), .62); wav("efeitos/coronel_preparo", soma((0, 2 * varre(.18, 120, 50) * dec(.18, 18)), (.02, pano(.55, 300, 1100, 7)), (.30, 2 * varre(.18, 130, 52) * dec(.18, 18))), .70); wav("efeitos/coronel_investe", soma((0, pano(.8, 400, 1500, 9)), *[(i * .11, 1.6 * varre(.12, 110, 50) * dec(.12, 28)) for i in range(7)]), .70)
    wav("efeitos/coronel_bate", soma((0, 1.4 * clang(130, 1.0)), (0, 2 * varre(.4, 110, 36) * dec(.4, 8)), (0, .8 * filtro(ruido(.35, 5), 900, "pb") * dec(.35, 14))), .80); wav("efeitos/coronel_dano", soma((0, clang(420, .35, 3)), (.01, 1.4 * corda(57, .4, .95, 4)), (0, .8 * varre(.2, 260, 90) * dec(.2, 14))), .70); wav("efeitos/coronel_cai", soma((0, 1.2 * clang(220, .6)), (.30, clang(330, .5, 2)), (.42, .7 * clang(360, .4, 3)), (.5, 2 * varre(.5, 100, 34) * dec(.5, 7))), .78)
    for e, ns in ((2, (52, 53, 59)), (3, (52, 53, 59, 65))): wav(f"efeitos/etapa_{e}", soma((0, 1.6 * zabumba(1)), *[(.05 + i * .11, sanfona(n + 12, .5, 6)) for i, n in enumerate(ns)], (.05 + len(ns) * .11, 1.4 * zabumba(1))), .62)

def menus():
    wav("efeitos/menu_move", corda(74, .14, .5, 1), .34); wav("efeitos/menu_ok", soma((0, corda(69, .3, .7, 1)), (.05, corda(76, .4, .7, 2))), .44); wav("efeitos/menu_volta", soma((0, corda(69, .22, .5, 1)), (.05, corda(62, .3, .5, 2))), .40); wav("efeitos/menu_nega", soma((0, corda(50, .2, .2, 1)), (.08, corda(49, .25, .2, 2))), .44)
    wav("efeitos/fala_abre", soma((0, filtro(ruido(.12, 1), 1800, "pf", .8) * dec(.12, 30)), (.02, .5 * corda(67, .2, .4, 1))), .34); wav("efeitos/fala_avanca", corda(72, .12, .4, 2), .34)

def vozes():
    """sílaba curta por personagem: pulso glotal por dois formantes; altura e vogal próprias"""
    for q, f0, f1, f2, d, asp in (("severino", 205, 620, 1500, .075, .10), ("antonio", 118, 480, 1050, .10, .30), ("maria", 232, 560, 1850, .075, .10), ("ze", 330, 760, 1950, .06, .08), ("padre", 104, 420, 880, .11, .14), ("celina", 212, 430, 1650, .09, .28), ("ronaldo", 138, 640, 1150, .085, .14), ("coronel", 88, 520, 960, .11, .35)):
        t = tempo(d); ph = 2 * np.pi * np.cumsum(f0 * (1.06 - .14 * t / d)) / SR; g = sum(np.sin(k * ph) / k for k in range(1, 26)) + asp * R(int(f0)).randn(len(t)); y = 1.2 * filtro(g, f1, "pf", 5) + .8 * filtro(g, f2, "pf", 7) + .15 * filtro(g, 2900, "pf", 6) + .15 * filtro(g, 350); wav("vozes/" + q, y * env(len(t), .010, .04), .40)

def ambientes():
    n = 24 * SR; v = ruido_vento(n, 21, 420); st = lambda a, k: np.stack([a, np.roll(a, k)], 1); norma = lambda x, r: np.clip(x * r / np.sqrt((x ** 2).mean()), -.9, .9)
    def espalha(x, y, t, pan, g):
        i = int(t * SR); ix = np.arange(i, i + len(y)) % n; x[ix, 0] += y * g * (1 - pan) / 2; x[ix, 1] += y * g * (1 + pan) / 2
    a = st(v, SR // 2) * .5; r = R(4)
    for i in range(26): espalha(a, np.sin(2 * np.pi * (4100 + 300 * (i % 3)) * tempo(.35)) * np.sin(np.pi * tempo(.35) / .35) * (np.sin(2 * np.pi * 38 * tempo(.35)) > 0), r.uniform(0, 24), r.uniform(-1, 1), .025)
    for t in (5, 17): espalha(a, eixo(.7, 1.4, 270), t, .6, .5)
    grava_ogg("ambientes/vento_sertao.ogg", norma(a, .045))
    a = st(ruido_vento(n, 22, 300), SR // 3) * .15; r = R(6)
    for i in range(190):        # murmúrio de feira: sílabas distantes sem palavra
        d = r.uniform(.07, .16); t = tempo(d); f0 = r.choice([110, 128, 150, 190, 215, 240]) * r.uniform(.95, 1.06); g = sum(np.sin(2 * np.pi * k * f0 * t) / k for k in range(1, 18)); y = (filtro(g, r.uniform(400, 750), "pf", 4) + .5 * filtro(g, r.uniform(1000, 1900), "pf", 6)) * env(len(t), .02, .05); t0 = r.uniform(0, 24); [espalha(a, y * r.uniform(.6, 1), t0 + j * d * 1.25, r.uniform(-.8, .8), .035) for j in range(r.randint(1, 5))]
    for t in (3.0, 9.4, 15.8, 21.2): [espalha(a, modos(.25, ((1900 + 200 * j, 1, 16), (3100, .4, 22))), t + j * .11, .5, .03) for j in range(2)]
    for t in (7, 19): espalha(a, soma(*[(q, sum(np.sin(2 * np.pi * k * 560 * tempo(.08)) / k for k in range(1, 6)) * env(int(.08 * SR), .01, .04)) for q in (0, .15, .29)]), t, -.6, .02)
    grava_ogg("ambientes/feira.ogg", norma(a, .040))
    a = st(ruido_vento(n, 23, 240, .6), SR // 2) * .5; r = R(8)
    for t in (4, 13, 20): espalha(a, filtro(sum(np.sin(2 * np.pi * k * 420 * (1 - .2 * tempo(.3) / .3) * tempo(.3)) / k ** .5 for k in range(1, 10)), 1500, "pf", 1) * env(int(.3 * SR), .02, .1), t, r.uniform(-1, 1), .035)
    for i in range(7): espalha(a, sino(.5, 1200 + 90 * i, 2.0), r.uniform(0, 24), r.uniform(-1, 1), .03)
    grava_ogg("ambientes/vale.ogg", norma(a, .045))
    m = 8 * SR; f = np.fft.rfftfreq(m, 1 / SR); r = R(9); mag = np.exp(-((np.log(np.maximum(f, 1)) - math.log(1100)) ** 2) / 1.6); a = np.stack([np.fft.irfft(mag * np.exp(1j * r.uniform(0, 6.28, len(f))), m) for _ in range(2)], 1); a /= np.abs(a).max()
    for i in range(120):        # bolhas afinadas
        d = r.uniform(.03, .07); f0 = r.uniform(500, 1500); t = tempo(d); y = np.sin(2 * np.pi * np.cumsum(f0 * (1 + 2.5 * t / d)) / SR) * np.sin(np.pi * t / d); j = np.arange(int(r.uniform(0, 8) * SR), int(r.uniform(0, 8) * SR) + 1)[:0]; k = r.randint(0, m); ix = np.arange(k, k + len(y)) % m; a[ix, r.randint(2)] += y * .22
    grava_ogg("ambientes/agua.ogg", norma(a.mean(1), .075))

if __name__ == "__main__":
    q = sys.argv[1:] or ["passos", "heroi", "mundo", "inimigos", "coronel", "menus", "vozes", "ambientes"]
    for f in q: globals()[f]()
