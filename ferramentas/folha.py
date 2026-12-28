"""Junta capturas numa folha para inspeção: folha.py saida colunas arq1 arq2 ..."""
import sys
from PIL import Image
s, n, arqs = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
ims = [Image.open(a).convert('RGB') for a in arqs]; w, h = ims[0].size
f = Image.new('RGB', (w * n, h * ((len(ims) + n - 1) // n)))
for i, m in enumerate(ims): f.paste(m, (i % n * w, i // n * h))
f.save(s)
