<#
Valida o jogo exportado como um jogador faria: extrai o ZIP numa pasta fora do projeto, abre o EXE, manda teclas só para a janela dele,
fotografa só a janela dele, fecha, reabre e confere o save em outro processo.
Uso: validar_exe.ps1 -Pasta <pasta vazia fora do projeto> -Saida <pasta das fotos> -Parte jogar|telas|fps|capturas
As teclas vão por mensagem de janela, nunca para o programa que estiver em foco.
#>
param([Parameter(Mandatory)][string]$Pasta, [Parameter(Mandatory)][string]$Saida, [string]$Parte = "jogar")
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$ErrorActionPreference = "Stop"
$raiz = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.Runtime.InteropServices;
public static class Jan {
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L, T, Rr, B; }
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern bool GetClientRect(IntPtr h, out R r);
  [DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
  [DllImport("user32.dll")] static extern uint MapVirtualKey(uint c, uint t);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  public static void Tecla(IntPtr h, int vk, bool baixo) {
    long sc = MapVirtualKey((uint)vk, 0), l = 1 | (sc << 16);
    if (vk >= 0x25 && vk <= 0x28) l |= 1 << 24;
    if (!baixo) l |= 0xC0000000L;
    PostMessage(h, baixo ? 0x100u : 0x101u, (IntPtr)vk, unchecked((IntPtr)(int)l));
  }
  public static string Foto(IntPtr h, string arq) {
    R r; GetClientRect(h, out r); int w = r.Rr, a = r.B; if (w < 8) return "sem janela";
    using (var b = new Bitmap(w, a)) { using (var g = Graphics.FromImage(b)) { var dc = g.GetHdc(); PrintWindow(h, dc, 3); g.ReleaseHdc(dc); } b.Save(arq); }
    return w + "x" + a;
  }
}
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class Enumerador {}
[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IEnumerador { int a(); int GetDefaultAudioEndpoint(int f, int p, out IDisp d); }
[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IDisp { int Activate(ref Guid i, int c, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o); }
// Ordem dos métodos conferida com audiopolicy.h e endpointvolume.h. Só leitura: nenhum Set é chamado.
[Guid("C02216F6-8C67-4B5B-9D00-D008E73E0064"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IMedidor { [PreserveSig] int GetPeakValue(out float p); }
[Guid("77AA99A0-1BD6-484F-8BC7-2C654C9A9B6F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IGerente { int GetAudioSessionControl(); int GetSimpleAudioVolume(); [PreserveSig] int GetSessionEnumerator(out ILista l); }
[Guid("E2F5BB11-0570-40CA-ACDD-3AA01277DEE8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface ILista { [PreserveSig] int GetCount(out int n); [PreserveSig] int GetSession(int i, [MarshalAs(UnmanagedType.IUnknown)] out object s); }
[Guid("BFB7FF88-7239-4FC9-8FA2-07C950BE9C6D"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface ISessao {
  int GetState(); int GetDisplayName(); int SetDisplayName(); int GetIconPath(); int SetIconPath(); int GetGroupingParam(); int SetGroupingParam(); int RegisterAudioSessionNotification(); int UnregisterAudioSessionNotification();
  int GetSessionIdentifier(); int GetSessionInstanceIdentifier(); [PreserveSig] int GetProcessId(out uint p); }
public static class Som {
  public static string Pico(uint pid, int ms) {      // pico do som que este processo entrega ao Windows
    IDisp d; ((IEnumerador)new Enumerador()).GetDefaultAudioEndpoint(0, 1, out d);
    var g = typeof(IGerente).GUID; object o; d.Activate(ref g, 23, IntPtr.Zero, out o); ILista l; ((IGerente)o).GetSessionEnumerator(out l);
    int n; l.GetCount(out n);
    for (int i = 0; i < n; i++) {
      object s; l.GetSession(i, out s); uint q; ((ISessao)s).GetProcessId(out q); if (q != pid) continue;
      var m = (IMedidor)s; float x = 0, p; for (int t = 0; t < ms; t += 20) { m.GetPeakValue(out p); if (p > x) x = p; System.Threading.Thread.Sleep(20); }
      return x.ToString("0.000");
    }
    return "sem sessão de som";
  }
}
'@
[void][Jan]::SetProcessDPIAware()
$dados = Join-Path $env:APPDATA "CangacoCeleste"; $save = Join-Path $dados "saves\partida.json"; $pref = Join-Path $dados "settings.cfg"
New-Item -ItemType Directory -Force $Pasta, $Saida | Out-Null
$exe = Get-ChildItem $Pasta -Recurse -Filter CangacoCeleste.exe | Select-Object -First 1
if (-not $exe) {
    Expand-Archive (Join-Path $raiz "build\CangacoCeleste_0.1_Windows_x64.zip") $Pasta
    $exe = Get-ChildItem $Pasta -Recurse -Filter CangacoCeleste.exe | Select-Object -First 1
}
function Open-Game([string[]]$a = @("--print-fps")) {
    $script:p = Start-Process $exe.FullName -ArgumentList $a -WorkingDirectory $exe.DirectoryName -PassThru -RedirectStandardOutput "$Saida\saida.txt" -RedirectStandardError "$Saida\erros.txt"
    $null = $script:p.Handle
    $t = Get-Date
    while ($script:p.MainWindowHandle -eq 0 -and ((Get-Date) - $t).TotalSeconds -lt 15) { Start-Sleep -Milliseconds 100; $script:p.Refresh() }
    $script:h = $script:p.MainWindowHandle
    Start-Sleep -Milliseconds 1800
}
function Close-Game { [void][Jan]::PostMessage($h, 0x10, [IntPtr]::Zero, [IntPtr]::Zero); if (-not $p.WaitForExit(6000)) { $p.Kill(); "   precisou forçar o fechamento" }; Get-Content "$Saida\erros.txt" | Where-Object { $_ -match "ERROR" } | Select-Object -First 5 }
function Send-Key([int]$vk, [int]$ms = 70) { [Jan]::Tecla($h, $vk, $true); Start-Sleep -Milliseconds $ms; [Jan]::Tecla($h, $vk, $false); Start-Sleep -Milliseconds 160 }
function Save-Photo([string]$n) { "   $n " + [Jan]::Foto($h, "$Saida\$n.png") }
function Get-Fps { $v = @(Select-String -Path "$Saida\saida.txt" -Pattern "FPS: (\d+)" | ForEach-Object { [int]$_.Matches[0].Groups[1].Value } | Select-Object -Skip 3); if ($v) { $o = $v | Sort-Object; "min {0}  mediana {1}  max {2}  ({3} s)" -f $o[0], $o[[int]($o.Count / 2)], $o[-1], $o.Count } else { "sem leitura" } }

if ($Parte -eq "jogar") {
    Open-Game; Save-Photo "exe_titulo"
    "som no título: " + [Som]::Pico($p.Id, 1500)
    Send-Key 0x0D; Start-Sleep 2; Save-Photo "exe_01A"
    [Jan]::Tecla($h, 0x44, $true); Start-Sleep -Milliseconds 700; Send-Key 0x20 220; Start-Sleep -Milliseconds 500; Send-Key 0x10 60; Start-Sleep -Milliseconds 300; Save-Photo "exe_corrida"; [Jan]::Tecla($h, 0x44, $false)
    "som em jogo: " + [Som]::Pico($p.Id, 1000)
    Send-Key 0x1B; Start-Sleep -Milliseconds 500; Save-Photo "exe_pausa"; Send-Key 0x1B
    Close-Game; "código de saída $($p.ExitCode); save gravado: $(Test-Path $save)"
    Open-Game; Save-Photo "exe_reaberto"; Send-Key 0x0D; Start-Sleep 2; Save-Photo "exe_continuar"; Close-Game; "FPS com sincronia: $(Get-Fps)"
}
if ($Parte -eq "telas") {
    foreach ($r in 0, 1, 3) { Set-Content $pref "[geral]`nresolucao=$r`n" -Encoding ASCII; Open-Game; Save-Photo "exe_res$r"; Close-Game }
    Set-Content $pref "[geral]`ntela_cheia=true`n" -Encoding ASCII; Open-Game; Save-Photo "exe_cheia"; Close-Game
    Remove-Item $pref
}
if ($Parte -eq "fps") {
    $molde = Get-Content $save -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($q in @("02A", 1), @("02A", 0), @("03D", 1), @("03D", 0), @("01B", 1)) {
        $molde.sala = $q[0]; $molde.sala_avancada = $q[0]; $molde.entrada = "inicio"
        [IO.File]::WriteAllText($save, ($molde | ConvertTo-Json -Depth 6))
        Set-Content $pref "[geral]`nvsync=false`nefeitos=$($q[1])`nresolucao=3`n" -Encoding ASCII
        Open-Game; Send-Key 0x0D; Start-Sleep 7
        if ($q[1]) { Save-Photo "exe_fps_$($q[0])" }; Close-Game
        "$($q[0]) efeitos $(@('econômicos','completos')[$q[1]]), 1920x1080, sem sincronia: $(Get-Fps)"
    }
    Remove-Item $pref
}
if ($Parte -eq "capturas") {
    # saves montados só para chegar logo a cada cena; tudo o que aparece é o jogo exportado rodando
    $molde = Get-Content $save -Raw -Encoding UTF8 | ConvertFrom-Json
    function Set-Scene([string]$sala, [string]$entrada, [string[]]$marcas) {
        $molde.sala = $sala; $molde.sala_avancada = $sala; $molde.entrada = $entrada; $molde.fases_abertas = 1, 2, 3
        $m = @{}; foreach ($x in $marcas) { $m[$x] = $true }; $molde.marcas = $m
        [IO.File]::WriteAllText($save, ($molde | ConvertTo-Json -Depth 6))
    }
    function Hold-Key([int]$vk, [int]$ms) { [Jan]::Tecla($h, $vk, $true); Start-Sleep -Milliseconds $ms; [Jan]::Tecla($h, $vk, $false) }
    Set-Scene "02A" "retorno" @("valvula_bica")
    Open-Game; Send-Key 0x28; Send-Key 0x28; Send-Key 0x0D; Start-Sleep -Milliseconds 600; Save-Photo "04_configuracoes"; Send-Key 0x1B; Send-Key 0x26; Send-Key 0x26
    Send-Key 0x0D; Start-Sleep -Milliseconds 1500; Hold-Key 0x41 900; Start-Sleep -Milliseconds 300; Send-Key 0x45; Start-Sleep -Milliseconds 2200; Save-Photo "03_conversa"; Close-Game
    Set-Scene "03D" "inicio" @("coronel_apresentado")
    Open-Game; Send-Key 0x0D; Start-Sleep -Milliseconds 1700
    foreach ($i in 1..7) { Start-Sleep -Milliseconds 330; Save-Photo "05_duelo_$i" }; Close-Game
    Set-Scene "02A" "retorno" @("agua", "coronel_vencido", "coronel_apresentado", "epilogo_visto", "sino", "chapa_cobre", "matriz_encontrada", "matriz_entregue")
    Open-Game; Send-Key 0x0D; Start-Sleep -Milliseconds 1700; Save-Photo "06_vila_1"; Hold-Key 0x44 1900; Save-Photo "06_vila_2"; Hold-Key 0x44 1700; Save-Photo "06_vila_3"; Close-Game
}
