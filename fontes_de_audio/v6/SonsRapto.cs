// Som das fases 11 a 16: efeitos do bando, vozes e sete músicas 8 bits compostas aqui.
using System; using System.Collections.Generic; using System.Threading.Tasks;
public static partial class Efeitos {
  static double Sn(double t) { return Math.Sin(6.2832 * t); }
  public static void Rapto(string d, string vozes) { dir = d + "\\";
    Simples("pavio", .9, (t, r) => r.Banda(5200, .4) * (.35 + .3 * Math.Max(0, Sn(t * 23))) * Math.Min(1, t / .02), .35);
    { var f = new Fita(1.9); var r = new Ruido(77); var r2 = new Ruido(91); double fase = 0; for (int i = 0; i < f.N; i++) { double t = i / (double)Fita.SR; fase += 6.2832 * (34 + 120 * Math.Exp(-t / .05)) / Fita.SR; double s = r.Baixa(300 + 7000 * Math.Exp(-t / .07)) * Math.Exp(-t / .22) * 4 + Math.Sin(fase) * Math.Exp(-t / .24) * 1.8 + r2.Baixa(420) * Math.Exp(-t / .55) * 2.2; f.Poe(i, Math.Tanh(s * 1.5) * Math.Min(1, (1.9 - t) / .1), 0); } f.Salva(dir + "explosao.wav", .97, false); }
    Simples("escudo_quebra", .6, (t, r) => Math.Tanh(r.Banda(1300 + 900 * Math.Exp(-t / .04), .4) * Math.Exp(-t / .07) * 3 + (Sn(t * 410) + Sn(t * 1090) * .5) * Math.Exp(-t / .1) * .6 + r.Baixa(600) * Math.Exp(-t / .12) * 2), .85);
    // tábua levando bala: cada estado soa mais oco e mais trincado
    for (int k = 0; k < 3; k++) { double oco = 330 - k * 62, tr = .5 + k * .9; Simples("escudo_bate_" + k, .3 + k * .06, (t, r) => Math.Tanh(Sn(t * oco) * Math.Exp(-t / .045) * 1.4 + Sn(t * oco * 2.3) * Math.Exp(-t / .02) * .7 + r.Banda(2100 + 700 * tr, .5) * Math.Exp(-t / (.012 + .02 * tr)) * 2.2 * tr + ((t > .05 && t < .09) ? r.Banda(3200, .5) * .8 * tr : 0)), .7); }
    Simples("espingarda", 1.0, (t, r) => Math.Tanh(r.Baixa(500 + 6000 * Math.Exp(-t / .03)) * Math.Exp(-t / .1) * 5 + Sn(52 * t + 2.4 * (1 - Math.Exp(-t / .03))) * Math.Exp(-t / .12) * 1.7), .92);
    Simples("alarme", 1.5, (t, r) => Q(t * (Sn(t * 1.35) > 0 ? 740 : 560), .3) * .5 + Q(t * (Sn(t * 1.35) > 0 ? 745 : 564), .5) * .2, .42);
    Simples("buzina", .9, (t, r) => ((t % .45) < .3 ? 1 : 0) * (Q(t * 311, .4) * .5 + Q(t * 392, .4) * .4 + r.N() * .02), .5);
    Simples("motor", 1.6, (t, r) => Math.Tanh((Q(38 * t + 10 * t * t, .3) * .8 + r.Baixa(500) * 2.2 + Q(76 * t + 20 * t * t, .5) * .3) * Math.Min(1, t / .06) * Math.Min(1, (1.6 - t) / .5)), .7);
    Simples("apito_trem", 1.7, (t, r) => (Q(t * 415, .5) * .3 + Q(t * 494, .5) * .3 + Q(t * 587, .5) * .3 + r.Banda(2400, .3) * .35) * Math.Min(1, t / .06) * ((t < .45 || t > .6) ? 1 : .1) * Math.Min(1, (1.7 - t) / .4), .5);
    Simples("assobio", .5, (t, r) => Sn(1500 * t + 900 * t * t) * Math.Min(1, t / .02) * Math.Exp(-Math.Max(0, t - .3) / .06) * .6 + r.Banda(3000, .2) * .1, .45);
    Simples("jaula_abre", .8, (t, r) => (Sn(t * 1240) + Sn(t * 1870) * .6 + Sn(t * 2660) * .3) * Math.Exp(-(t % .28) / .05) * .5 + r.Banda(700 + 900 * t, .1) * Math.Exp(-Math.Abs(t - .5) / .12) * .5, .7);
    Simples("tesoura", .5, (t, r) => r.Banda(6200, .2) * (Math.Exp(-(t % .16) / .02)) * 1.2 + Sn(t * 3300) * Math.Exp(-(t % .16) / .03) * .4, .6);
    dir = vozes + "\\"; Func<double, double, double, Func<double, Ruido, double>> v = (hz, du, asp) => (t, r) => Math.Tanh((Q(t * hz * (1 + .04 * Sn(t * 9)), du) * .6 + Sn(t * hz * 3.1) * .25 + r.Baixa(1800) * asp) * Math.Min(1, t / .008) * Math.Exp(-t / .045) * 1.4);
    Simples("sebastiao", .12, v(82, .3, .9), .6); Simples("capanga", .1, v(118, .25, .7), .5); Simples("sanfoneiro", .1, v(172, .5, .3), .5); }
}
public static partial class Musicas {
  public static void Rapto(string dir) { d = dir + "\\"; Parallel.Invoke(
    // 11 · a noite: menor, cheia de pausa, com o triângulo longe
    () => Fase("fase11", 126, new[] { "Am Am F E Am Am F E", "Dm Am E Am Dm F E E" }, new[] {
      "A4 . . C5 - . B4 - | A4 - E4 - A4 - - . | F4 . . A4 - . C5 - | B4 - G#4 - E4 - - . | A4 . . C5 - . E5 - | D#5 - E5 - C5 - A4 - | F5 - E5 - C5 - A4 - | G#4 - B4 - E5 - - .",
      "D5 - - F5 - - A5 - | G5 - E5 - C5 - A4 - | B4 - - D5 - - G#5 - | A5 - E5 - C5 - - . | F5 - E5 - D5 - A4 - | C5 - F5 - A5 - - - | B5 - A5 - G#5 - F5 - | E5 - - - B4 - G#4 -" }, new[] { 0, 0, 1, 0, 1, 1, 0 }, 0, "sax", "corda", .5, "k..zt...k.kzt.x.", .34, .15, "1..11.5."),
    // 12 · a estrada: galope de zabumba, mixolídio
    () => Fase("fase12", 144, new[] { "D C G D D C G A", "Bm G D A Bm G A A" }, new[] {
      "D5 . D5 E5 F#5 - A5 - | G5 - E5 - C5 - - . | B4 . B4 D5 G5 - F#5 E5 | D5 - A4 - D5 - - . | D5 . D5 E5 F#5 - A5 - | C6 - B5 A5 G5 - E5 - | D5 - G5 - B5 - A5 G5 | A5 - - - - - . .",
      "B5 - A5 F#5 D5 - F#5 - | G5 - - B5 D6 - B5 - | A5 - F#5 - D5 - A4 - | C#5 - E5 - A5 - - . | B5 - A5 F#5 D5 - B4 - | G5 - F#5 - E5 - D5 - | E5 - - C#5 E5 - G5 - | A5 - G5 - E5 - C#5 -" }, new[] { 0, 0, 1, 0, 1, 0, 1, 1 }, 0, "sanfona", "arpejo", .25, "z.xzz.x.z.xzz.xt", .24, .11, "1.115.1."),
    // 13 · o trem: bateria imita a roda no trilho
    () => Fase("fase13", 160, new[] { "G G C D G Em C D", "Em C G D Em C D D" }, new[] {
      "G4 B4 D5 . G5 - D5 - | B4 D5 G5 . B5 - - . | C6 - A5 - E5 - G5 - | F#5 - D5 - A4 - - . | G4 B4 D5 . G5 - A5 - | B5 - G5 - E5 - - . | A5 G5 E5 - C5 - E5 - | D5 - F#5 - A5 - - .",
      "E5 - G5 - B5 - G5 - | C6 - B5 - G5 - E5 - | D5 - G5 - B5 - D6 - | A5 - - F#5 D5 - - . | E5 - G5 - B5 - E6 - | D6 - C6 - G5 - E5 - | F#5 - A5 - D6 - C6 - | A5 - F#5 - D5 - C5 -" }, new[] { 0, 0, 1, 0, 1, 1, 0, 1 }, 0, "lider", "arpejo", .25, "k.hhs.hhk.hhs.hh", .2, .12, "15151515"),
    // 14 · a garganta: duelo ao sol, sino e viola
    () => Fase("fase14", 100, new[] { "Dm Dm C Bb Dm Gm A A", "F C Gm Dm Bb F A A" }, new[] {
      "D5 . A5 . . D5 A5 . | F5 - E5 D5 E5 - - . | C5 . G5 . . C5 G5 . | D5 - C5 Bb4 A4 - - . | D5 . A5 . . D5 A5 . | Bb5 - A5 G5 D5 - G5 - | A5 - - G5 E5 - C#5 - | A4 - - - - - . .",
      "A5 - - - C6 - A5 - | G5 - - - E5 - C5 - | Bb5 - A5 - G5 - D5 - | F5 - - E5 D5 - - . | F5 - - - Bb5 - D6 - | C6 - A5 - F5 - - - | E5 - G5 - A5 - C#6 - | A5 - - - - - . ." }, new[] { 0, 0, 1, 0, 1, 0 }, 0, "corda", "corda", .5, "k...m..tk..km..x", .5, .17, "1...1.5."),
    // 15 · a fazenda: passo de quem não quer ser ouvido
    () => Fase("fase15", 112, new[] { "Em Em C B Em Em Am B", "Am Em F B Am C B B" }, new[] {
      "E4 . G4 . . B4 . A4 | G4 . E4 . . . D#4 . | C5 . E5 . . G5 . F#5 | D#5 . B4 . . . . . | E5 . G5 . . B5 . A5 | G5 . E5 . . . B4 . | C5 . E5 . A5 . G5 . | F#5 . D#5 . B4 . . .",
      "A4 - C5 - E5 - - . | G5 - E5 - B4 - - . | F5 - A5 - C6 - B5 - | A5 - F#5 - D#5 - - . | E5 - A5 - C6 - A5 - | G5 - E5 - C5 - E5 - | D#5 - F#5 - A5 - C6 - | B5 - - - - - . ." }, new[] { 0, 0, 1, 0, 1, 0, 1 }, 0, "lider", "sino", .5, "k.t...t.k.t.x.t.", .4, .13, "1.1...5."),
    // 16 · o casarão: marcha de salão, pomposa
    () => Fase("fase16", 132, new[] { "Cm Cm Fm G Cm Ab G G", "Eb Bb Ab G Fm Cm G G" }, new[] {
      "C5 - G5 - Eb5 - C5 - | D5 Eb5 D5 C5 G4 - - . | F5 - Ab5 - C6 - Ab5 - | G5 - F5 D5 B4 - - . | C5 - G5 - C6 - Bb5 - | Ab5 - Eb5 - C5 - Eb5 - | D5 - G5 - B5 - D6 - | G5 - - - - - . .",
      "G5 - Bb5 - Eb6 - Bb5 - | F5 - Bb5 - D6 - - . | C6 - Ab5 - Eb5 - Ab5 - | B5 - G5 - D5 - - . | Ab5 - G5 F5 C5 - F5 - | G5 - Eb5 - C5 - - . | B4 - D5 - F5 - Ab5 - | G5 - F5 - D5 - B4 -" }, new[] { 0, 0, 1, 0, 1, 1, 0 }, 0, "sanfona", "corda", .25, "k..ks..kk..ks.ss", .3, .15, "1.515.1."),
    // Sebastião: tango de salteador, dobra de sax e sanfona
    () => Fase("sebastiao", 168, new[] { "Am Am Dm E Am F Dm E", "Dm Am E Am F C Dm E" }, new[] {
      "A4 . A4 . A4 B4 C5 E5 | A5 - G#5 A5 E5 - C5 . | D5 . D5 . D5 E5 F5 A5 | G#5 - F5 E5 D5 - B4 . | A4 . A4 . A4 B4 C5 E5 | C6 - B5 A5 F5 - A5 . | D6 - C6 B5 A5 - F5 - | E5 - G#5 - B5 - - .",
      "F5 - A5 - D6 - A5 F5 | E5 - A5 - C6 - A5 E5 | G#5 - B5 - E6 - D6 B5 | C6 - B5 - A5 - - . | A5 . A5 C6 . A5 F5 . | G5 . G5 E5 . C5 E5 . | D5 E5 F5 A5 D6 - C6 - | B5 - G#5 - E5 - D5 -" }, new[] { 0, 0, 1, 0, 1, 1, 0, 1 }, 0, "sax", "arpejo", .25, "k..kk.s.k..kk.ss", .18, .15, "1..11.58")); }
}
