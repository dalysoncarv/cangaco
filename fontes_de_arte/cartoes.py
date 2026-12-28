"""Ilustrações dos cartões de fase: recorte 1:1 de quadros do próprio jogo sem HUD (testes/captura.gd com SEM_HUD=1).
Uso: cartoes.py entrada.png numero x y"""
import sys
from pincel import *
arq, n, x, y = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
im = Image.open(arq).convert("RGBA").crop((x, y, x + 184, y + 104)); a = np.array(im).astype(float)
yy = np.arange(104)[:, None]; xx = np.arange(184)[None, :]; b = np.tile(BAYER4, (26, 46))
baixo = np.clip((yy - 80) / 24.0, 0, 1) * .8 > b                       # base escurece em trama, para apoiar o nome
a[baixo, :3] = a[baixo, :3] * .45 + np.array([16, 12, 36]) * .55
p = os.path.join(JOGO, "interfaces/mapa/fase%02d.png" % n); Image.fromarray(a.astype(np.uint8)).save(p, optimize=True); print(p)
