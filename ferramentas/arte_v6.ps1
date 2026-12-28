# Gera a arte da v6. Uso: powershell -ExecutionPolicy Bypass -File ferramentas\arte_v6.ps1 [fundos|bonecos|rapto_fundos|rapto_bonecos|final_fundos|final_bonecos|steam|tudo]
param([string]$O = 'tudo')
$r = Split-Path $PSScriptRoot; $j = "$r\jogo"
$ErrorActionPreference = "Stop"
Add-Type -IgnoreWarnings -Path (Get-ChildItem "$r\fontes_de_arte\v6\*.cs").FullName -ReferencedAssemblies System.Drawing, System.Core
if ($O -in 'fundos', 'tudo') { [Fundos]::Tudo("$j\cenarios", "$j\interfaces\mapa") }
if ($O -in 'bonecos', 'tudo') { [Bonecos]::Tudo($j) }
if ($O -in 'rapto_fundos', 'tudo') { [Fundos]::Rapto("$j\cenarios", "$j\interfaces\mapa") }
if ($O -in 'rapto_bonecos', 'tudo') { [Bonecos]::Rapto($j) }
if ($O -in 'final_fundos', 'tudo') { [Fundos]::Final("$j\cenarios", "$j\interfaces\mapa") }
if ($O -in 'final_bonecos', 'tudo') { [Bonecos]::Final($j) }
if ($O -eq 'steam') { [Cartaz]::Tudo($r, "$(Split-Path $r)\Arte_Steam") }   # artes da biblioteca da Steam
