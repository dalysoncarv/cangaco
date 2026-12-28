"""Monta os dois ZIPs da entrega. Uso: empacotar.py 0.1"""
import os, sys, zipfile
raiz = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); v = sys.argv[1]; b = os.path.join(raiz, "build")
def junta(zip_, base, dentro, pula_pasta=(), pula_ext=()):
    for d, ds, fs in os.walk(base):
        ds[:] = sorted(x for x in ds if x not in pula_pasta)
        for f in sorted(fs):
            if f.endswith(tuple(pula_ext)) if pula_ext else False: continue
            c = os.path.join(d, f); zip_.write(c, os.path.join(dentro, os.path.relpath(c, base)))
w = os.path.join(b, f"CangacoCeleste_{v}_Windows_x64.zip")
with zipfile.ZipFile(w, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z: junta(z, os.path.join(b, "windows"), f"CangacoCeleste_{v}")
f = os.path.join(b, f"CangacoCeleste_{v}_Fontes.zip"); r = f"CangacoCeleste_{v}_Fontes"
with zipfile.ZipFile(f, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for p in ("jogo", "fontes_de_arte", "fontes_de_audio", "docs", "licencas", "referencias"):
        junta(z, os.path.join(raiz, p), os.path.join(r, p), pula_pasta=(".godot", "__pycache__", ".git"), pula_ext=(".pyc", ".tmp"))
    for a in ("construir.ps1", "validar_exe.ps1", "empacotar.py", "licencas.gd", "ativos.py", "folha.py", "rotas.sh"):
        c = os.path.join(raiz, "ferramentas", a)
        if os.path.exists(c): z.write(c, os.path.join(r, "ferramentas", a))
for p in (w, f):
    with zipfile.ZipFile(p) as z:
        ruim = z.testzip(); nomes = z.namelist(); assert ruim is None, ruim
        assert not any(".godot/" in n or n.endswith((".pyc", "credentials.json")) or "/.env" in n for n in nomes)
        print("%-44s %6.1f MB  %4d arquivos" % (os.path.basename(p), os.path.getsize(p) / 1e6, len(nomes)))
