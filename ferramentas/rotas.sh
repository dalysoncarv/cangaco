#!/bin/bash
# uso: rotas.sh 01A 01B:inicio:marcas ... (executa em paralelo)
cd "$(dirname "$0")/../jogo"
G=../ferramentas/godot/Godot_v4.8-stable_win64_console.exe
for r in "$@"; do
  IFS=: read -r s e m <<< "$r"
  (timeout 90 $G --headless --path . --fixed-fps 60 --script res://testes/rota.gd -- $s ${e:-inicio} "$m" 2>&1 | grep -E "vida|OK|FALHOU|SCRIPT ERROR|^ERROR|^   at: .*res:" | awk '!v[$0]++' | head -${N:-10}) &
done; wait
