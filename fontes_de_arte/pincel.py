"""Pincel de pixels de Cangaço Celeste.
Rasteriza sem suavização, sempre na grade. Todas as figuras do jogo saem daqui."""
import json, math, os
import numpy as np
from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JOGO = os.path.join(RAIZ, "jogo")
PROVAS = os.path.join(RAIZ, "fontes_de_arte", "provas")

def cor(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)

K = "#100C24"
PAL = {  # letras usadas nas matrizes autorais
    "K": K, "k": "#241740", "P": "#442761", "p": "#704084",
    "h": "#3d1c2a", "H": "#6b3329", "L": "#a4573a", "l": "#dd8f58", "g": "#FFD154", "G": "#E86B3D",
    "W": "#FFF9ED", "w": "#e9c9a6", "b": "#1b1640", "B": "#3b3a78",
    "S": "#e3a06a", "s": "#b9714a", "d": "#7d4238", "E": "#f8c690", "e": "#100C24",
    "r": "#E51F3A", "R": "#ff6a5e", "q": "#8c1434",
    "c": "#d8b48a", "C": "#f3dcb4", "m": "#8d6a58", "n": "#4d3644",
    "i": "#c9c3da", "I": "#ffffff", "j": "#8b83a8",
    "v": "#286055", "V": "#58C447", "x": "#193640", "X": "#429B8E",
    "u": "#442761", "U": "#7d4aa0", "y": "#C771F5",
    "a": "#2E70CC", "o": "#b98a2c", "O": "#ffe9a0", "t": "#713349", "T": "#B94846",
}

BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 + 1 / 32.0

class Tela:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.a = np.zeros((h, w, 4), np.uint8)

    def copia(self):
        t = Tela(self.w, self.h); t.a = self.a.copy(); return t

    def px(self, x, y, c):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < self.w and 0 <= y < self.h and c is not None:
            self.a[y, x] = cor(c) if isinstance(c, str) else c

    def ler(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h: return tuple(self.a[y, x])
        return (0, 0, 0, 0)

    def ret(self, x, y, w, h, c):
        x0, y0 = max(0, int(x)), max(0, int(y)); x1, y1 = min(self.w, int(x + w)), min(self.h, int(y + h))
        if x1 > x0 and y1 > y0: self.a[y0:y1, x0:x1] = cor(c) if isinstance(c, str) else c

    def linha(self, x0, y0, x1, y1, c, esp=1):
        n = int(max(abs(x1 - x0), abs(y1 - y0)) * 2) + 1
        for i in range(n + 1):
            t = i / n; x = x0 + (x1 - x0) * t; y = y0 + (y1 - y0) * t
            if esp <= 1: self.px(x, y, c)
            else: self.disco(x, y, esp / 2, c)

    def disco(self, cx, cy, r, c):
        for y in range(int(cy - r) - 1, int(cy + r) + 2):
            for x in range(int(cx - r) - 1, int(cx + r) + 2):
                if (x - cx) ** 2 + (y - cy) ** 2 <= r * r + 0.2: self.px(x, y, c)

    def elipse(self, cx, cy, rx, ry, c, cond=None):
        yy, xx = np.mgrid[0:self.h, 0:self.w]
        m = ((xx - cx) / max(rx, .1)) ** 2 + ((yy - cy) / max(ry, .1)) ** 2 <= 1.0
        if cond is not None: m &= cond(xx, yy)
        self.a[m] = cor(c) if isinstance(c, str) else c

    def mpoli(self, pts):
        """máscara de polígono (par-ímpar) nos centros dos pixels"""
        yy, xx = np.mgrid[0:self.h, 0:self.w]
        X = xx + 0.5; Y = yy + 0.5
        m = np.zeros((self.h, self.w), bool); n = len(pts); j = n - 1
        for i in range(n):
            xi, yi = pts[i]; xj, yj = pts[j]
            if yi != yj:
                cruz = ((yi > Y) != (yj > Y)) & (X < (xj - xi) * (Y - yi) / (yj - yi) + xi)
                m ^= cruz
            j = i
        return m

    def poli(self, pts, c, recorte=None):
        m = self.mpoli(pts)
        if recorte is not None: m &= recorte
        self.a[m] = cor(c) if isinstance(c, str) else c
        return m

    def curva(self, pts, c, recorte=None, passos=8):
        return self.poli(suaviza(pts, passos), c, recorte)

    def matriz(self, x, y, txt, pal=None, espelha=False):
        pal = {**PAL, **(pal or {})}
        for j, lin in enumerate(txt.strip("\n").split("\n")):
            lin = lin.rstrip()
            for i, ch in enumerate(lin):
                if ch in ". ": continue
                xx = x + (len(lin) - 1 - i if espelha else i)
                self.px(xx, y + j, pal[ch])

    def cola(self, o, x=0, y=0, espelha=False):
        x, y = int(round(x)), int(round(y))
        src = o.a[:, ::-1] if espelha else o.a
        x0, y0 = max(0, x), max(0, y); x1, y1 = min(self.w, x + o.w), min(self.h, y + o.h)
        if x1 <= x0 or y1 <= y0: return
        s = src[y0 - y:y1 - y, x0 - x:x1 - x]; m = s[..., 3] > 0
        self.a[y0:y1, x0:x1][m] = s[m]

    def mascara(self): return self.a[..., 3] > 0

    def contorno(self, c=K, diag=False):
        m = self.mascara(); v = np.zeros_like(m)
        v[1:] |= m[:-1]; v[:-1] |= m[1:]; v[:, 1:] |= m[:, :-1]; v[:, :-1] |= m[:, 1:]
        if diag:
            v[1:, 1:] |= m[:-1, :-1]; v[:-1, :-1] |= m[1:, 1:]; v[1:, :-1] |= m[:-1, 1:]; v[:-1, 1:] |= m[1:, :-1]
        self.a[v & ~m] = cor(c); return self

    def troca(self, mapa):
        for de, para in mapa.items():
            d = np.array(cor(de)); m = (self.a == d).all(-1); self.a[m] = cor(para)
        return self

    def img(self): return Image.fromarray(self.a, "RGBA")

    def salva(self, rel):
        p = rel if os.path.isabs(rel) else os.path.join(JOGO, rel)
        os.makedirs(os.path.dirname(p), exist_ok=True); self.img().save(p, optimize=True); return p

def suaviza(pts, passos=8):
    """Catmull-Rom fechada"""
    n = len(pts); out = []
    for i in range(n):
        p0, p1, p2, p3 = pts[(i - 1) % n], pts[i], pts[(i + 1) % n], pts[(i + 2) % n]
        for s in range(passos):
            t = s / passos; t2 = t * t; t3 = t2 * t
            out.append(tuple(0.5 * (2 * p1[k] + (p2[k] - p0[k]) * t + (2 * p0[k] - 5 * p1[k] + 4 * p2[k] - p3[k]) * t2
                                    + (3 * p1[k] - p0[k] - 3 * p2[k] + p3[k]) * t3) for k in (0, 1)))
    return out

def membro(t, pts, larg, base, luz=None, sombra=None):
    """Segmento articulado com volume em até três tons. larg: número ou [ini, fim]."""
    li, lf = (larg, larg) if not isinstance(larg, (list, tuple)) else larg
    seg = []; total = 0
    for i in range(len(pts) - 1):
        d = math.dist(pts[i], pts[i + 1]); seg.append(d); total += d
    ac = 0; amostras = []
    for i, d in enumerate(seg):
        n = max(1, int(d * 3))
        for s in range(n + 1):
            u = s / n; f = (ac + d * u) / max(total, .01)
            amostras.append((pts[i][0] + (pts[i + 1][0] - pts[i][0]) * u, pts[i][1] + (pts[i + 1][1] - pts[i][1]) * u, li + (lf - li) * f))
        ac += d
    for x, y, l in amostras: bloco(t, x, y, l, base)
    if sombra:
        for x, y, l in amostras:
            if l >= 3: t.px(math.floor(x - l / 2 + .5), y + .5, sombra)
    if luz:
        for x, y, l in amostras:
            if l >= 3: t.px(math.floor(x + l / 2 - .5), y - .5, luz)

def bloco(t, x, y, l, c):
    x0 = int(math.floor(x - l / 2 + .5)); y0 = int(math.floor(y - l / 2 + .5)); n = max(1, int(round(l)))
    for j in range(n):
        for i in range(n):
            if n >= 4 and (i in (0, n - 1)) and (j in (0, n - 1)): continue
            t.px(x0 + i, y0 + j, c)

def ik(quadril, pe, a, b, frente=1):
    """joelho de dois segmentos"""
    dx, dy = pe[0] - quadril[0], pe[1] - quadril[1]; d = max(.01, min(math.hypot(dx, dy), a + b - .01))
    ang = math.atan2(dy, dx); cs = (a * a + d * d - b * b) / (2 * a * d); an = math.acos(max(-1, min(1, cs)))
    t = ang - an * frente
    return (quadril[0] + a * math.cos(t), quadril[1] + a * math.sin(t))

class Folha:
    """Spritesheet de grade uniforme + SpriteFrames (.tres) com nomes estáveis."""
    def __init__(self, fw, fh, cols=12):
        self.fw, self.fh, self.cols = fw, fh, cols; self.anims = []
    def anim(self, nome, quadros, fps=10, loop=True): self.anims.append((nome, quadros, fps, loop))
    def salva(self, rel, extra=None):
        linhas = []; pos = {}
        y = 0
        for nome, qs, fps, loop in self.anims:
            pos[nome] = []
            for i, q in enumerate(qs):
                if i and i % self.cols == 0: y += 1
                pos[nome].append((i % self.cols, y)); linhas.append((i % self.cols, y, q))
            y += 1
        cols = max(x for x, _, _ in linhas) + 1
        t = Tela(cols * self.fw, y * self.fh)
        for cx, cy, q in linhas: t.cola(q, cx * self.fw, cy * self.fh)
        t.salva(rel + ".png")
        self._tres(rel, pos); return t
    def _tres(self, rel, pos):
        s = ['[gd_resource type="SpriteFrames" format=3]\n', f'[ext_resource type="Texture2D" path="res://{rel}.png" id="1"]\n']
        an = []
        for nome, qs, fps, loop in self.anims:
            fr = []
            for i, (cx, cy) in enumerate(pos[nome]):
                sid = f"a_{nome}_{i}"
                s.append(f'[sub_resource type="AtlasTexture" id="{sid}"]\natlas = ExtResource("1")\nregion = Rect2({cx*self.fw}, {cy*self.fh}, {self.fw}, {self.fh})\n')
                fr.append('{\n"duration": 1.0,\n"texture": SubResource("%s")\n}' % sid)
            an.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %.1f\n}' % (", ".join(fr), "true" if loop else "false", nome, fps))
        s.append("[resource]\nanimations = [" + ", ".join(an) + "]\n")
        p = os.path.join(JOGO, rel + ".tres"); os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, "w", encoding="utf-8", newline="\n").write("\n".join(s))

def prova(telas, rel, escala=4, cols=8, fundo="#5b4a7a"):
    """prancha de inspeção: escala real + ampliada"""
    fw = max(t.w for t in telas); fh = max(t.h for t in telas); n = len(telas); li = math.ceil(n / cols)
    im = Image.new("RGBA", (cols * fw * escala, li * fh * escala), cor(fundo))
    for i, t in enumerate(telas):
        g = t.img().resize((t.w * escala, t.h * escala), Image.NEAREST)
        im.alpha_composite(g, ((i % cols) * fw * escala, (i // cols) * fh * escala))
    os.makedirs(PROVAS, exist_ok=True); p = os.path.join(PROVAS, rel); im.save(p); return p
