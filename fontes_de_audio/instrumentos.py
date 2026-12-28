"""Timbres sintetizados do zero. Nenhuma amostra gravada: cordas por Karplus-Strong, palhetas e arco por soma aditiva, pele e metal por modos."""
import os, math
import numpy as np
SR = 44100
AUD = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "jogo", "audio")
NOMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
_cache = {}

def midi(n):
    a = 1 if "#" in n else -1 if "b" in n else 0
    return 12 * (int(n[-1]) + 1) + NOMES[n[0]] + a
def hz(m): return 440.0 * 2 ** ((m - 69) / 12)
def tempo(d): return np.arange(int(d * SR)) / SR
def env(n, a, r):
    e = np.ones(n); a = max(1, int(a * SR)); r = max(1, int(r * SR)); a = min(a, n); r = min(r, n)
    e[:a] *= np.linspace(0, 1, a); e[-r:] *= np.linspace(1, 0, r) ** 1.5; return e
def filtro(x, corte, tipo="pb", q=.7):
    """biquad aplicado no domínio da frequência: rápido e sem laço por amostra"""
    n = len(x); m = 1 << (n + 2048).bit_length(); X = np.fft.rfft(x, m); f = np.fft.rfftfreq(m, 1 / SR); s = 1j * f / corte
    H = {"pb": 1 / (s * s + s / q + 1), "pa": s * s / (s * s + s / q + 1), "pf": (s / q) / (s * s + s / q + 1)}[tipo]
    return np.fft.irfft(X * H, m)[:n]

def corda(m, d, brilho=.5, rs=0, amort=.996):
    """corda pulsada: um período de ruído circula por uma média, bloco a bloco"""
    k = ("c", round(m, 3), round(d, 3), brilho, rs, amort)
    if k in _cache: return _cache[k]
    f = hz(m); per = SR / f - .5; P = int(per); fr = per - P; n = int(d * SR); r = np.random.RandomState(rs + int(m * 7))
    exc = r.uniform(-1, 1, P + 2); w = max(1, int((1 - brilho) * 9))
    exc = np.convolve(exc, np.ones(w) / w, "same"); pos = int(P * .18) + 1; exc = exc - np.roll(exc, pos)     # ponto de ataque perto do cavalete
    y = np.zeros(n + P + 2); y[:P + 2] = exc; i = P + 2; g = amort ** (110 / max(f, 60)) if f < 110 else amort
    while i < n + P + 2:
        j = min(i + P - 1, n + P + 2); a = y[i - P - 1:j - P - 1]; b = y[i - P - 2:j - P - 2] if i - P - 2 >= 0 else np.r_[0, y[0:j - P - 2]]
        s = (1 - fr) * y[i - P:j - P] + fr * a; s2 = (1 - fr) * a + fr * b; y[i:j] = g * (.52 * s + .48 * s2); i = j
    y = y[:n] * env(n, .001, min(.08, d * .3)); _cache[k] = y; return y

def viola(m, d, v=1.0, brilho=.55):
    """viola de dez cordas: pares levemente desafinados, os graves com oitava acima; corpo ressoando em 190 e 420 Hz"""
    x = corda(m, d, brilho, 1) + .7 * corda(m + .05, d, brilho, 2)
    if m < 62: x = x + .45 * corda(m + 12.03, d, min(.9, brilho + .2), 3)
    x = x + .5 * filtro(x, 190, "pf", 2) + .35 * filtro(x, 420, "pf", 2.5); return v * .30 * x

def baixo(m, d, v=1.0):
    x = corda(m, d, .12, 5, .9975); return v * .55 * filtro(x, 600)

def sanfona(m, d, v=1.0, voz=(1, .8), fole=5.2):
    """duas palhetas em batimento, ataque de fole, corte suave"""
    t = tempo(d); f = hz(m); x = np.zeros(len(t)); vb = .0025 * np.sin(2 * np.pi * fole * t) * np.minimum(1, t / .35)
    for des, a in ((0.0, voz[0]), (.11, voz[1])):
        ph = 2 * np.pi * np.cumsum(f * 2 ** (des / 12) * (1 + vb)) / SR
        for k in range(1, 15):
            if f * k > 9000: break
            x += a * np.sin(k * ph + k * .3) / k ** .92 * (1.25 if k % 2 else .8) * (1 / (1 + (f * k / 3600) ** 4))
    x = x * env(len(t), .035, min(.09, d * .35)) * (1 + .10 * np.sin(2 * np.pi * fole * t + 1)); return v * .085 * x

def rabeca(m, d, v=1.0, desde=None, aspero=.5):
    """arco: serra com vibrato tardio, chiado e três formantes de madeira pequena"""
    t = tempo(d); f0 = hz(m); f = np.full(len(t), f0)
    if desde is not None: g = min(len(t), int(.09 * SR)); f[:g] = hz(desde) * (f0 / hz(desde)) ** np.linspace(0, 1, g)
    vb = .007 * np.sin(2 * np.pi * 5.4 * t + .4) * np.clip((t - .25) / .5, 0, 1); ph = 2 * np.pi * np.cumsum(f * (1 + vb)) / SR; x = np.zeros(len(t))
    for k in range(1, 24):
        if f0 * k > 11000: break
        x += np.sin(k * ph + k * k * .13) / k ** .95
    r = np.random.RandomState(int(m)); x += aspero * .35 * filtro(r.randn(len(t)), f0 * 3, "pf", 1.5) * (.4 + .6 * np.exp(-t * 6))
    y = .5 * x + 1.0 * filtro(x, 520, "pf", 3) + .9 * filtro(x, 1250, "pf", 4) + .5 * filtro(x, 2600, "pf", 4)
    return v * .085 * y * env(len(t), .06, min(.16, d * .4)) * (.75 + .25 * np.sin(np.pi * np.clip(t / d, 0, 1)))

def zabumba(v=1.0, tipo="grave"):
    if tipo == "grave": t = tempo(.55); x = np.sin(2 * np.pi * np.cumsum(58 + 60 * np.exp(-t * 38)) / SR) * np.exp(-t * 7.5) + .25 * np.sin(2 * np.pi * 118 * t) * np.exp(-t * 16) + .12 * np.random.RandomState(1).randn(len(t)) * np.exp(-t * 130); return v * .85 * x
    if tipo == "abafado": t = tempo(.22); x = np.sin(2 * np.pi * np.cumsum(80 + 50 * np.exp(-t * 40)) / SR) * np.exp(-t * 24); return v * .7 * x
    t = tempo(.12); r = np.random.RandomState(2).randn(len(t)); return v * .33 * (filtro(r, 1900, "pf", .9) * np.exp(-t * 48) + .4 * np.sin(2 * np.pi * 330 * t) * np.exp(-t * 60))    # bacalhau

def triangulo(v=1.0, aberto=False):
    t = tempo(.9 if aberto else .10); x = sum(a * np.sin(2 * np.pi * f * t + i) for i, (f, a) in enumerate(((3150, .8), (4870, .7), (6920, .55), (8310, .45), (10450, .3), (12300, .2)))); return v * .055 * x * np.exp(-t * (5.5 if aberto else 42))
def ganza(v=1.0, d=.07): t = tempo(d); return v * .10 * filtro(np.random.RandomState(4).randn(len(t)), 6500, "pf", .8) * np.sin(np.pi * t / d) ** 1.5
def lata(v=1.0, f=640):
    t = tempo(1.1); x = sum(a * np.sin(2 * np.pi * f * k * t + k) * np.exp(-t * z) for k, a, z in ((1, .8, 6), (2.31, .5, 9), (3.87, .4, 13), (5.4, .25, 20))); return v * .16 * x
def eixo(v=1.0, d=1.3, f=310):
    """metal rangendo: fricção com altura escorregando"""
    t = tempo(d); r = np.random.RandomState(9); g = f * (1 + .22 * np.sin(2 * np.pi * .8 * t + .5) + .03 * np.sin(2 * np.pi * 7 * t)); ph = 2 * np.pi * np.cumsum(g) / SR; tr = .55 + .45 * np.sign(np.sin(2 * np.pi * 31 * t))
    x = (np.sin(ph) + .6 * np.sin(2.01 * ph) + .4 * np.sin(3.4 * ph)) * tr; return v * .10 * filtro(x, 1500, "pf", .8) * np.sin(np.pi * t / d) ** .7
def sino(v=1.0, f=392, d=4.0):
    t = tempo(d); return v * .22 * sum(a * np.sin(2 * np.pi * f * k * t) * np.exp(-t * z) for k, a, z in ((.5, .5, .7), (1, .9, 1.0), (1.19, .6, 1.4), (1.5, .4, 1.8), (2, .6, 2.2), (2.74, .35, 3.5), (3.76, .22, 5), (5.1, .15, 8)))
def ruido_vento(n, rs, base=420, larg=.8):
    """vento periódico em n amostras: espectro filtrado, volta sem emenda"""
    r = np.random.RandomState(rs); f = np.fft.rfftfreq(n, 1 / SR); mag = np.exp(-((np.log(np.maximum(f, 1)) - math.log(base)) ** 2) / larg); x = np.fft.irfft(mag * np.exp(1j * r.uniform(0, 6.28, len(f))), n)
    m = np.zeros(n); t = np.arange(n) / n
    for k in (1, 2, 3, 5, 7): m += np.sin(2 * np.pi * k * t + r.uniform(0, 6.28)) / k ** .6
    m = (m - m.min()) / (m.max() - m.min()); return x / np.abs(x).max() * (.25 + .75 * m ** 1.4)

class Pista:
    """faixa circular: o que passa do fim volta ao começo, então o laço fecha sem corte"""
    def __init__(s, bpm, tempos): s.bpm = bpm; s.b = 60 / bpm; s.n = int(round(tempos * s.b * SR)); s.x = np.zeros((s.n, 2)); s.envio = np.zeros((s.n, 2)); s.circ = True
    def poe(s, y, t, pan=0.0, eco=.25, g=1.0):
        i = int(t * s.b * SR); e, d = math.cos((pan + 1) * math.pi / 4), math.sin((pan + 1) * math.pi / 4); st = np.stack([y * e * g, y * d * g], 1); p = 0
        if not s.circ: st = st[:max(0, s.n - i)]
        while p < len(st):
            a = (i + p) % s.n; q = min(len(st) - p, s.n - a); s.x[a:a + q] += st[p:p + q]; s.envio[a:a + q] += eco * st[p:p + q]; p += q
    def toca(s, inst, seq, t=0.0, v=1.0, pan=0.0, eco=.25, leg=1.0, **k):
        """seq: 'D4/1 r/.5 F#4+A4/2' — nota(s)/duração em tempos; '!' acento, '~' escorrega da anterior"""
        ant = None
        for tok in seq.split():
            if tok == "|": continue
            ns, d = tok.split("/"); d = float(d); ac = 1.25 if "!" in ns else 1.0; esc = "~" in ns; ns = ns.replace("!", "").replace("~", "")
            if ns != "r":
                for j, nn in enumerate(ns.split("+")):
                    m = midi(nn); kk = dict(k)
                    if esc and ant is not None: kk["desde"] = ant
                    s.poe(inst(m, d * s.b * leg, v * ac, **kk), t + j * .012 / s.b * (1 if inst is viola else 0), pan, eco)
                    ant = m
            t += d
        return t
    def bate(s, pad, sons, t0, passo, v=1.0):
        for i, c in enumerate(pad):
            if c in sons: y, pan, eco = sons[c]; s.poe(y, t0 + i * passo, pan, eco, v)
    def final(s, rms=.115, cauda=1.5, sala=.9):
        n = int(cauda * SR); r = np.random.RandomState(3); t = np.arange(n) / SR; out = s.x.copy()
        for c in range(2):
            ir = r.randn(n) * np.exp(-t * 5.2 / cauda); ir = filtro(ir, 3200); ir[:int(.012 * SR)] = 0; ir /= np.sqrt((ir ** 2).sum()); m = s.n; N = np.fft.rfft(s.envio[:, c]) ; I = np.zeros(m); I[:min(n, m)] = ir[:m]; out[:, c] += sala * np.fft.irfft(N * np.fft.rfft(I), m)
        out -= out.mean(0); g = rms / np.sqrt((out ** 2).mean()); out *= g; lim = .89; return np.tanh(out / lim * 1.02) * lim

def grava_ogg(rel, x):
    import soundfile as sf
    p = os.path.join(AUD, rel); os.makedirs(os.path.dirname(p), exist_ok=True); x = np.asarray(x, np.float32); x = x if x.ndim == 2 else x[:, None]
    with sf.SoundFile(p, "w", SR, x.shape[1], format="OGG", subtype="VORBIS") as f:
        for i in range(0, len(x), 4096): f.write(x[i:i + 4096])       # blocos curtos: a escrita longa estoura a pilha do codificador
    print("%-34s %6.2f s  pico %.2f  rms %.3f" % (rel, len(x) / SR, np.abs(x).max(), np.sqrt((x ** 2).mean())))
