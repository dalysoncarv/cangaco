<#
Constrói Cangaço Celeste para Windows x64: confere o editor, importa, testa, exporta e empacota. Para na primeira falha.
Uso:  powershell -ExecutionPolicy Bypass -File ferramentas\construir.ps1 [-Godot C:\caminho\Godot.exe] [-Completo] [-SemPacotes]
  -Completo   também roda a partida inteira automática e a comparação 30/60/120 FPS
#>
param([string]$Godot = "", [switch]$Completo, [switch]$SemPacotes)
$ErrorActionPreference = "Stop"
$raiz = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))
$jogo = Join-Path $raiz "jogo"
$destino = Join-Path $raiz "build\windows"
$versaoJogo = "1.0"
$log = Join-Path $raiz "build\registro"
New-Item -ItemType Directory -Force $destino, $log | Out-Null

function Stop-Build([string]$m) { Write-Host "FALHOU  $m" -ForegroundColor Red; exit 1 }
function Invoke-Step([string]$nome, [string[]]$argumentos, [string]$exige = "") {
    Write-Host "== $nome"
    $arq = Join-Path $log ("{0}.txt" -f ($nome -replace '[^\w]+', '_'))
    $p = Start-Process -FilePath $script:Godot -ArgumentList $argumentos -NoNewWindow -Wait -PassThru -RedirectStandardOutput $arq -RedirectStandardError "$arq.err"
    $saida = @(Get-Content $arq -Encoding UTF8) + @(Get-Content "$arq.err" -Encoding UTF8)
    if ($p.ExitCode -ne 0) { $saida | Select-Object -Last 25 | Write-Host; Stop-Build "$nome (código $($p.ExitCode))" }
    if ($saida -match "SCRIPT ERROR|Parse Error|Compile Error") { $saida -match "SCRIPT ERROR|Parse Error|Compile Error" | Select-Object -First 5 | Write-Host; Stop-Build "$nome teve erro de script" }
    if ($exige -and -not ($saida -match $exige)) { Stop-Build "$nome não confirmou '$exige'" }
    return $saida
}

# 1. editor
if (-not $Godot) {
    $lista = @(Get-ChildItem (Join-Path $raiz "ferramentas\godot") -Filter "Godot*_console.exe" -ErrorAction SilentlyContinue | ForEach-Object FullName)
    foreach ($n in "godot", "godot4") { $c = Get-Command $n -ErrorAction SilentlyContinue; if ($c) { $lista += $c.Source } }
    if (-not $lista) { Stop-Build "editor do Godot não encontrado. Informe com -Godot C:\caminho\Godot_v4.8-stable_win64_console.exe" }
    $Godot = $lista[0]
}
if (-not (Test-Path $Godot)) { Stop-Build "caminho inexistente: $Godot" }
$v = (& $Godot --version | Select-Object -Last 1)
Write-Host "Editor $Godot`nVersão $v"
if ($v -notmatch '^4\.8\..*stable') { Stop-Build "o projeto está fixado no Godot 4.8 estável; encontrado $v" }
$j = '"{0}"' -f $jogo

# 2. importação e testes
Invoke-Step "importar" @("--headless", "--path", $j, "--import") | Out-Null
# cada trabalho usa a própria pasta de saves, então podem rodar ao mesmo tempo
$certo = "RESULTADO: [1-9]\d* aprovados, 0 falharam"
$trabalhos = @("estrutura", "fisica", "saves", "historia", "salas", "combate", "menus" | ForEach-Object { , @($_, "60", "executar.gd", $certo) })
if ($Completo) {
    $trabalhos += , @("travessia", "60", "travessia.gd", "^TRAVESSIA OK")
    foreach ($f in "30", "60", "120") { $trabalhos += , @("cadencia_$f", $f, "cadencia.gd", "^TRAJETO") }
}
Write-Host "== testes"
$proc = foreach ($t in $trabalhos) {
    $arq = Join-Path $log "teste_$($t[0]).txt"
    $p = Start-Process -FilePath $Godot -ArgumentList @("--headless", "--path", $j, "--fixed-fps", $t[1], "--script", "res://testes/$($t[2])", "--", $t[0]) -NoNewWindow -PassThru -RedirectStandardOutput $arq -RedirectStandardError "$arq.err"
    $null = $p.Handle      # sem isto o ExitCode some no PowerShell 5.1
    [pscustomobject]@{ Nome = $t[0]; Exige = $t[3]; P = $p; Arq = $arq }
}
$ruins = 0; $trajetos = @()
foreach ($x in $proc) {
    if (-not $x.P.WaitForExit(180000)) { $x.P.Kill(); Write-Host "   $($x.Nome) passou de 3 minutos"; $ruins++; continue }
    $x.P.WaitForExit()
    $s = @(Get-Content $x.Arq -Encoding UTF8) + @(Get-Content "$($x.Arq).err" -Encoding UTF8)
    $r = @($s -match $x.Exige)
    if ($x.Nome -like "cadencia*") { $trajetos += $r } else { Write-Host ("   {0,-10} {1}" -f $x.Nome, ($r -join "")) }
    if ($x.P.ExitCode -ne 0 -or -not $r -or ($s -match "SCRIPT ERROR|Parse Error|Compile Error")) {
        $ruins++
        Write-Host "   $($x.Nome) FALHOU"
        $s -match "FALHOU|SCRIPT ERROR|Parse Error|Compile Error" | Select-Object -First 8 | Write-Host
    }
}
if ($ruins) { Stop-Build "$ruins teste(s)" }
if ($Completo) {
    if (@($trajetos | Select-Object -Unique).Count -ne 1) { Stop-Build "trajetórias diferentes entre 30, 60 e 120 FPS" }
    Write-Host "   cadencia   trajetória idêntica a 30, 60 e 120 FPS"
}

# 3. exportação
$exe = Join-Path $destino "CangacoCeleste.exe"
Invoke-Step "exportar" @("--headless", "--path", $j, "--export-release", '"Windows Desktop"', ('"{0}"' -f $exe)) | Out-Null
$pck = [IO.Path]::ChangeExtension($exe, ".pck")
foreach ($a in $exe, $pck) { if (-not (Test-Path $a) -or (Get-Item $a).Length -lt 1MB) { Stop-Build "arquivo exportado ausente ou pequeno: $a" } }
New-Item -ItemType Directory -Force (Join-Path $destino "licencas") | Out-Null
Copy-Item (Join-Path $raiz "licencas\*") (Join-Path $destino "licencas") -Force
Copy-Item (Join-Path $raiz "docs\LEIA-ME.txt") $destino -Force
Get-ChildItem $destino -File | ForEach-Object { "{0,-28} {1,8:N1} MB" -f $_.Name, ($_.Length / 1MB) } | Write-Host

# 4. pacotes
if (-not $SemPacotes) {
    $py = Join-Path $raiz "ferramentas\venv\Scripts\python.exe"
    if (-not (Test-Path $py)) { $py = (Get-Command python -ErrorAction SilentlyContinue).Source }
    if (-not $py) { Stop-Build "Python não encontrado para montar os ZIPs" }
    & $py (Join-Path $raiz "ferramentas\empacotar.py") $versaoJogo
    if ($LASTEXITCODE -ne 0) { Stop-Build "empacotar" }
}
Write-Host "PRONTO" -ForegroundColor Green
exit 0
