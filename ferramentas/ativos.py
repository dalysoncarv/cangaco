"""Gera docs/ativos.csv: caminho, autoria, origem, licença, modificações e crédito de cada recurso do jogo."""
import csv, os
raiz = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); J = os.path.join(raiz, "jogo")
AUT = "Claude (Anthropic), a pedido da autoria do projeto"; LIC = "A definir pela autoria do projeto (conteúdo próprio)"; CRED = "Cangaço Celeste"
# prefixo do caminho -> programa que gera o arquivo
def fontes():
    r = {}
    for p in ("fontes_de_arte", "fontes_de_audio"):
        for f in os.listdir(os.path.join(raiz, p)):
            if f.endswith(".py"): r[f] = open(os.path.join(raiz, p, f), encoding="utf-8").read()
    return r
F = fontes()
def origem(c, ext):
    if c.startswith("audio/musicas"): return "Composição e síntese próprias: fontes_de_audio/musicas.py e instrumentos.py"
    if c.startswith("audio/"): return "Síntese própria: fontes_de_audio/efeitos.py"
    if ext == ".fnt" or c.startswith("fontes/"): return "Desenho próprio, letra a letra: fontes_de_arte/fonte.py"
    pasta = os.path.dirname(c); base = os.path.splitext(os.path.basename(c))[0]
    if ext == ".gdshader": return "Código próprio"
    if ext == ".json": return "Texto próprio"
    if "mapa/fase" in c: return "Quadro do próprio jogo: fontes_de_arte/cartoes.py"
    cand = [f for f, t in F.items() if base in t] or [f for f, t in F.items() if pasta in t or pasta.split("/")[-1] in t]
    return "Desenho próprio por programa: fontes_de_arte/" + (cand[0] if cand else "(ver pasta)")
MOD = {".png": "Exportado em PNG sem perdas; importado sem filtro", ".ogg": "Mixado e codificado em Ogg Vorbis", ".wav": "Mixado em mono ou estéreo, 16 bits", ".fnt": "Gerado", ".gdshader": "", ".json": "", ".ico": "Várias resoluções a partir do mesmo desenho", ".tres": "Montado pelo script de autoria"}
linhas = []
for d, ds, fs in os.walk(J):
    ds[:] = sorted(x for x in ds if x not in (".godot", "testes", "saves"))
    for f in sorted(fs):
        ext = os.path.splitext(f)[1]
        if ext in MOD and ext != ".tres":
            c = os.path.relpath(os.path.join(d, f), J).replace("\\", "/")
            linhas.append(["jogo/" + c, AUT, origem(c, ext), LIC, MOD[ext], CRED])
for f in sorted(os.listdir(os.path.join(raiz, "referencias"))):
    linhas.append(["referencias/" + f, "Fornecido pela autoria do projeto", "Anexo do pedido; só referência de direção de arte", "Não verificada; não faz parte do jogo distribuído", "Nenhuma", ""])
linhas.append(["(motor) CangacoCeleste.exe", "Juan Linietsky, Ariel Manzur e colaboradores", "Godot Engine 4.8 estável, modelo de exportação oficial", "MIT", "Ícone e dados de versão", "licencas/GODOT_LICENSE.txt"])
with open(os.path.join(raiz, "docs", "ativos.csv"), "w", encoding="utf-8-sig", newline="") as s:
    w = csv.writer(s, delimiter=";"); w.writerow(["caminho", "autoria", "origem", "licença", "modificações", "crédito"]); w.writerows(linhas)
print(len(linhas), "ativos;", sum("(ver pasta)" in l[2] for l in linhas), "sem programa identificado")
