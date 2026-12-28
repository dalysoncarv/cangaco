// Som das fases 17 a 20 e do epílogo: luz, mina, torre, chefes finais e sete músicas 8 bits compostas aqui.
using System; using System.Collections.Generic; using System.Threading.Tasks;
public static partial class Efeitos {
  public static void Final(string d, string vozes) { dir = d + "\\"; Func<double, double, double> cai = (t, k) => Math.Exp(-t / k);
    Simples("luz_liga", .5, (t, r) => (Sn(t * 880) + Sn(t * 1320) * .6 + Sn(t * 2640) * .25) * cai(t, .14) * Math.Min(1, t / .01) * .5 + r.Banda(6000, .2) * cai(t, .05) * .3, .4);
    Simples("luz_pisca", .22, (t, r) => Sn(t * (1180 - 900 * t)) * cai(t, .05) * .5, .3);
    Simples("espelho_vira", .7, (t, r) => (Sn(t * 1568) + Sn(t * 2349) * .5) * cai(t, .22) * .45 + r.Banda(900 + 1500 * t, .12) * Math.Exp(-Math.Abs(t - .1) / .07) * .8, .6);
    Simples("feixe_aviso", .8, (t, r) => Sn(520 * t + 520 * t * t) * Math.Min(1, t / .3) * Math.Min(1, (.8 - t) / .08) * .45 + Sn(1040 * t + 1060 * t * t) * .2 * Math.Min(1, t / .5) * Math.Min(1, (.8 - t) / .08), .4);
    Simples("feixe", .9, (t, r) => Math.Tanh((Q(t * 196, .5) * .3 + Q(t * 294.6, .3) * .3 + Sn(t * 784) * .3 + r.Banda(4200, .2) * .5) * Math.Min(1, t / .015) * Math.Min(1, (.9 - t) / .35) * 1.5), .55);
    Simples("estrela_cai", .55, (t, r) => Sn(1900 * t - 1300 * t * t) * Math.Min(1, t / .03) * cai(t, .3) * .5 + Sn(2850 * t - 1900 * t * t) * cai(t, .2) * .2, .35);
    Simples("sol_volta", 2.6, (t, r) => (Sn(t * 392) + Sn(t * 494) * .8 + Sn(t * 587) * .8 + Sn(t * 784) * .6 * Math.Min(1, t / .8) + Sn(t * 1175) * .35 * Math.Min(1, t / 1.4)) * Math.Min(1, t / .25) * Math.Min(1, (2.6 - t) / 1.1) * .32 + r.Banda(5000, .1) * .15 * Math.Exp(-Math.Abs(t - .9) / .5), .6);
    Simples("carrinho", 1.2, (t, r) => Math.Tanh((r.Baixa(700) * 1.8 + r.Banda(2600, .3) * .4 * (.6 + .4 * Sn(t * 13)) + ((t % .2) < .03 ? Sn(t * 340) * 1.1 : 0)) * Math.Min(1, t / .05) * Math.Min(1, (1.2 - t) / .25)), .5);
    Simples("minerio", .7, (t, r) => { double k = Math.Floor(t / .08); double[] n = { 1047, 1319, 1568, 2093 }; double u = t - Math.Min(3, k) * .08; return (Sn(t * n[(int)Math.Min(3, k)]) + Sn(t * n[(int)Math.Min(3, k)] * 2.76) * .3) * cai(u, k > 2 ? .18 : .07) * .5; }, .55);
    Simples("farol_acende", 1.8, (t, r) => Math.Tanh(r.Baixa(500 + 2600 * Math.Min(1, t / .3)) * Math.Min(1, t / .12) * Math.Min(1, (1.8 - t) / .7) * 2.6 + r.Banda(3400, .5) * ((t * 17) % 1 < .12 ? .7 : .08) + Sn(46 * t) * cai(t, .3) * 1.2), .8);
    Simples("vila_responde", 1.4, (t, r) => (Sn(t * 659) + .5 * Sn(t * 659 * 2.76) * cai(t, .15) + .25 * Sn(t * 659 * 5.4) * cai(t, .05)) * cai(t, .45) * .6, .5);
    Simples("elevador", .9, (t, r) => ((t % .11) < .02 ? r.Banda(1800, .5) * 1.3 : 0) + Q(t * 62, .4) * .18 * Math.Min(1, t / .05) * Math.Min(1, (.9 - t) / .1), .4);
    Simples("areia_vento", 2.0, (t, r) => r.Banda(700 + 1100 * Math.Sin(t / 2.0 * 3.1416), .25) * Math.Sin(t / 2.0 * 3.1416) * 1.6 + r.Banda(5200, .4) * .12 * Math.Sin(t / 2.0 * 3.1416), .55);
    Simples("chifre", 1.5, (t, r) => Math.Tanh((Q(t * (98 + 3 * Sn(t * 5)), .4) * .7 + Q(t * 147.4, .3) * .45 + r.Baixa(900) * .3) * Math.Min(1, t / .12) * Math.Min(1, (1.5 - t) / .5) * 1.3), .7);
    Simples("mascara_racha", .8, (t, r) => Math.Tanh(r.Banda(2700, .5) * cai(t, .03) * 3 + r.Banda(1300, .5) * (t > .1 ? cai(t - .1, .05) : 0) * 2.4 + Sn(t * 190) * cai(t, .08) * 1.2), .8);
    { var f = new Fita(3.4); var r = new Ruido(311); var r2 = new Ruido(47); for (int i = 0; i < f.N; i++) { double t = i / (double)Fita.SR, e = Math.Min(1, t / .5) * Math.Min(1, (3.4 - t) / 1.3); double s = r.Baixa(320 + 900 * Math.Min(1, t)) * 2.6 + r2.Banda(2400, .3) * .35 * (1 + .4 * Sn(t * 1.7)); f.Poe(i, Math.Tanh(s * e * 1.4), .4 * Sn(t * .4)); } f.Salva(dir + "enchente.wav", .9, false); }
    dir = vozes + "\\"; Func<double, double, double, Func<double, Ruido, double>> v = (hz, du, asp) => (t, r) => Math.Tanh((Q(t * hz * (1 + .04 * Sn(t * 9)), du) * .6 + Sn(t * hz * 3.1) * .25 + r.Baixa(1800) * asp) * Math.Min(1, t / .008) * Math.Exp(-t / .045) * 1.4);
    Simples("santa", .2, (t, r) => (Sn(t * 523) * .6 + Sn(t * 1046) * .25 + Sn(t * 1568) * .12) * Math.Min(1, t / .015) * Math.Exp(-t / .07), .5); Simples("senhor", .15, v(58, .22, 1.1), .7); Simples("deserto", .12, v(96, .3, .8), .6); }
}
public static partial class Musicas {
  public static void Final(string dir) { d = dir + "\\"; Parallel.Invoke(
    // 17 · a montanha: compasso largo, sinos claros por cima do sopro
    () => Fase("fase17", 96, new[] { "Em G D C Em G D A", "C G Bm Em C G A B" }, new[] {
      "E5 - B5 - - - A5 G5 | D5 - G5 - - - B5 - | A5 - F#5 - D5 - - - | E5 - G5 - - - - . | E5 - B5 - - - D6 C#6 | B5 - G5 - D5 - G5 - | F#5 - A5 - D6 - - - | C#6 - A5 - E5 - - .",
      "G5 - - E5 C5 - G5 - | B5 - - G5 D5 - - - | F#5 - - B5 D6 - C#6 - | B5 - - G5 E5 - - . | C6 - - B5 G5 - E5 - | D6 - - B5 G5 - - - | C#6 - B5 - A5 - E5 - | D#5 - F#5 - B5 - - ." }, new[] { 0, 0, 1, 0, 1, 1, 0 }, 0, "sino", "corda", .5, "k.....t.s...k.t.", .46, .17, "1...5.8."),
    // 18 · a mina: a bigorna marca, o baixo puxa o carrinho
    () => Fase("fase18", 134, new[] { "Am Am C D Am Am F E", "Dm Am F C Dm Am E E" }, new[] {
      "A4 . A4 C5 . A4 E5 . | D5 . C5 A4 . G4 A4 . | C5 . C5 E5 . C5 G5 . | F#5 . E5 D5 . A4 . . | A4 . A4 C5 . A4 E5 . | G5 . E5 D5 . C5 A4 . | A5 . F5 C5 . F5 A5 . | G#5 . E5 B4 . . . .",
      "D5 - F5 - A5 - F5 - | E5 - C5 - A4 - - . | C5 - F5 - A5 - C6 - | G5 - - E5 C5 - - . | D5 - F5 - D6 - A5 - | C6 - A5 - E5 - - . | B5 - G#5 - E5 - D5 - | B4 - E5 - G#5 - B5 -" }, new[] { 0, 0, 1, 0, 1, 0, 1, 1 }, 0, "lider", "corda", .25, "k.t.m.t.k.k.s.t.", .34, .12, "1.11.151"),
    // 19 · a torre: marcha de zabumba que não deixa ninguém descansar
    () => Fase("fase19", 148, new[] { "Dm Dm Gm A Dm Bb Gm A", "Bb C Dm A Bb C A A" }, new[] {
      "D5 . D5 D5 F5 - D5 . | A5 - G5 F5 D5 - - . | G5 . G5 G5 Bb5 - G5 . | A5 - G5 E5 C#5 - - . | D5 . D5 D5 F5 - A5 . | D6 - C6 Bb5 F5 - - . | G5 A5 Bb5 - D6 - Bb5 - | A5 - C#6 - E6 - - .",
      "D6 - - Bb5 F5 - Bb5 - | E6 - - C6 G5 - C6 - | F6 - E6 D6 A5 - F5 - | E5 - A5 - C#6 - - . | Bb5 - D6 - F6 - D6 - | C6 - E6 - G6 - E6 - | C#6 - A5 - E5 - A5 - | G5 F5 E5 - C#5 - - ." }, new[] { 0, 0, 1, 0, 1, 1, 0, 1 }, 0, "sanfona", "arpejo", .25, "z.zzs.z.zz.zs.ss", .22, .15, "1.1115.8"),
    // 20 · o horizonte: pedaços das vilas por onde ele passou, juntos pela primeira vez
    () => Fase("fase20", 128, new[] { "Am G F E Am G F E", "G D Em C G D C D", "Dm Bb F C Dm Bb E E" }, new[] {
      "E5 - - D5 C5 - B4 C5 | D5 - - C5 B4 - G4 . | A4 - - C5 F5 - E5 D5 | E5 - - - G#4 - B4 . | A5 - - G5 E5 - C5 E5 | G5 - B5 - D6 - B5 - | C6 - A5 - F5 - A5 - | B5 - G#5 - E5 - - .",
      "B4 D5 G5 . B5 - G5 - | A5 - F#5 - D5 - - . | E5 - G5 - B5 - G5 - | C6 - B5 - G5 - E5 - | D6 - B5 G5 - B5 D6 - | F#5 - A5 - D6 - - . | E5 G5 C6 - E6 - D6 - | C6 - A5 - F#5 - D5 -",
      "F5 - - A5 D6 - A5 - | Bb5 - F5 - D5 - - . | C6 - A5 - F5 - C5 - | E5 - G5 - C6 - - . | D6 - - C6 A5 - F5 - | D6 - Bb5 - F5 - Bb5 - | B5 - G#5 - E5 - G#5 - | B5 - D6 - E6 - - ." }, new[] { 0, 1, 0, 2, 1, 0, 2 }, 0, "corda", "arpejo", .25, "z..zp.x.z..zs.xt", .3, .16, "1.51.158"),
    // a Santa: não é luta, é prova. Três sinos e um coro que sobe
    () => Fase("santa", 140, new[] { "Em C G D Em C Am B", "Am Em C G Am Em B B" }, new[] {
      "B4 E5 G5 . B5 - - . | C6 - B5 G5 E5 - - . | D5 G5 B5 . D6 - - . | A5 - F#5 - D5 - - . | E5 G5 B5 . E6 - - . | G5 - C6 - E6 - C6 - | A5 - E5 - C5 - E5 - | F#5 - B5 - D#6 - - .",
      "C6 - A5 - E5 - A5 - | B5 - G5 - E5 - - . | G5 - C6 - E6 - - - | D6 - B5 - G5 - - . | A5 B5 C6 - E6 - C6 - | G5 A5 B5 - E6 - B5 - | F#5 - B5 - D#6 - F#6 - | B5 - - - - - . ." }, new[] { 0, 0, 1, 0, 1, 1, 0 }, 0, "sino", "arpejo", .25, "k.t.k.t.k.tmk.ts", .36, .2, "1.8.1.85"),
    // o Senhor do Deserto: o tema do primeiro encontro, mais pesado e sem respiro
    () => Fase("senhor", 172, new[] { "Dm Dm Eb Dm Dm Bb Gm A", "Gm Dm Eb Bb Gm Dm A A", "Dm F Gm Bb Dm F A A" }, new[] {
      "D5 . D5 Eb5 . D5 A5 . | G5 F5 Eb5 . D5 . A4 . | Eb5 . Eb5 G5 . Eb5 Bb5 . | A5 G5 F5 . D5 . . . | D5 . D5 Eb5 . D5 A5 . | D6 . C6 Bb5 . F5 D5 . | G5 . Bb5 D6 . Bb5 G5 . | A5 . C#6 E6 . C#6 A5 .",
      "Bb5 - - A5 G5 - D5 G5 | A5 - - F5 D5 - - . | Bb5 - - G5 Eb5 - G5 - | F5 - Bb5 - D6 - - . | D6 - C6 Bb5 G5 - Bb5 - | F6 - E6 D6 A5 - F5 - | E5 - A5 - C#6 - E6 - | A5 G5 F5 E5 C#5 - A4 -",
      "A5 - - - D6 - F6 - | C6 - - - A5 - F5 - | Bb5 - - - D6 - G6 - | F6 - - D6 Bb5 - - . | A5 - - - D6 - F6 - | A6 - - F6 C6 - A5 - | E6 - C#6 - A5 - E5 - | A5 - C#6 - E6 - A6 -" }, new[] { 0, 0, 1, 0, 2, 1, 0, 2 }, 0, "sax", "arpejo", .25, "k.kksskkk.kkskss", .16, .17, "11811581"),
    // epílogo: a água chegou
    () => Fase("epilogo", 118, new[] { "C G Am F C G F G", "F G Em Am F G C C" }, new[] {
      "G4 - C5 - E5 - G5 - | D5 - - B4 G4 - B4 - | C5 - E5 - A5 - G5 E5 | F5 - - - C5 - - . | E5 - G5 - C6 - G5 - | B5 - A5 G5 D5 - - . | A5 - G5 F5 C5 - F5 - | D5 - - - G5 - - .",
      "A5 - - C6 A5 - F5 - | B5 - - D6 B5 - G5 - | G5 - B5 - E6 - B5 - | C6 - - B5 A5 - - . | A5 - C6 - F6 - C6 - | D6 - B5 - G5 - B5 - | C6 - G5 - E5 - G5 - | C6 - - - - - . ." }, new[] { 0, 0, 1, 0, 1, 1 }, 0, "sanfona", "corda", .5, "z..zt.x.z..zt.xt", .32, .15, "1.5.1.58")); }
}
