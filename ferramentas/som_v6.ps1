# Gera os sons e as músicas da v6. Uso: powershell -ExecutionPolicy Bypass -File ferramentas\som_v6.ps1 [efeitos|musicas|rapto|final|tudo]
param([string]$O = 'tudo')
$ErrorActionPreference = 'Stop'
$r = Split-Path $PSScriptRoot; $j = "$r\jogo\audio"
Add-Type -IgnoreWarnings -Path (Get-ChildItem "$r\fontes_de_audio\v6\*.cs").FullName -ReferencedAssemblies System.Core
if ($O -in 'efeitos', 'tudo') { [Efeitos]::Tudo("$j\efeitos") }
if ($O -in 'musicas', 'tudo') { [Musicas]::Tudo("$j\musicas") }
if ($O -in 'rapto', 'tudo') { [Efeitos]::Rapto("$j\efeitos", "$j\vozes"); [Musicas]::Rapto("$j\musicas") }
if ($O -in 'final', 'tudo') { [Efeitos]::Final("$j\efeitos", "$j\vozes"); [Musicas]::Final("$j\musicas") }
