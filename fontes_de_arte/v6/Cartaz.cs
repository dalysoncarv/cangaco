// Severino em tamanho de cartaz e as artes de divulgação (capa, fundo, logotipo e capa larga da Steam).
using System; using System.Collections.Generic;
public static partial class Cartaz {
  static readonly int K = Tela.C("14101c"), OLHO = Tela.C("fff4e0"), OURO = Tela.C("ffc840"), OURO2 = Tela.C("b87820");
  static readonly int[] GIBAO = Tela.R("2a1420 4a2428 6e3a30 96573a bc7a4c"), PANO = Tela.R("5c0c24 8c1434 c01c38 e51f3a ff5a50 ff9480"), JEANS = Tela.R("120e2c 1f1a48 302c6c 4a4a94 6c70bc"), BOTA = Tela.R("1c0e16 3c1e20 663628 925438 bc7c50"), LATA = Tela.R("1c2c44 34506c 5c84a0 94bccc d4ecec"), ACO = Tela.R("1c2034 343c54 5c6880 98a4b8 e4ecf4"), PELE = Tela.R("8c4c34 b06c44 d8935c f4bc84");
  static double S(double a) { return Math.Sin(a); } static double Co(double a) { return Math.Cos(a); }

  // membro com volume: raio muda ao longo do osso, luz vem da direita e de cima
  static void Osso(Tela t, double x0, double y0, double x1, double y1, double r0, double r1, int[] c, double tom = 0) { double dx = x1 - x0, dy = y1 - y0, L = Math.Max(1, Math.Sqrt(dx * dx + dy * dy)), nx = -dy / L, ny = dx / L; int m = (int)Math.Max(r0, r1) + 2;
    for (int y = (int)Math.Min(y0, y1) - m; y <= Math.Max(y0, y1) + m; y++) for (int x = (int)Math.Min(x0, x1) - m; x <= Math.Max(x0, x1) + m; x++) { double u = ((x - x0) * dx + (y - y0) * dy) / (L * L), v = Math.Max(0, Math.Min(1, u)), px = x - x0 - dx * v, py = y - y0 - dy * v, r = r0 + (r1 - r0) * v; if (px * px + py * py > r * r) continue;
      double luz = (px * .72 - py * .55) / r; t.P(x, y, Tela.T(c, (c.Length - 1) * (.46 + luz * .42) + tom, x, y)); } }
  // faixa do lenço ao vento: duas ondas, ponta rasgada
  static void Faixa(Tela t, double x0, double y0, double comp, double sobe, double larg, double fase, double tom) { for (int i = 0; i <= comp; i++) { double u = i / comp, x = x0 - i, y = y0 - sobe * u + S(u * 6.2 + fase) * (3 + u * 9), h = larg * (.62 + u * .5) + S(u * 9 + fase) * 1.6; double corte = 0; if (u > .86) corte = (u - .86) / .14 * h * .9;
      double dob = Co(u * 6.2 + fase); for (double k = -h; k <= h; k += .5) { if (corte > 0 && Math.Abs(k) < corte) continue; double q = k / h; int px = (int)x, py = (int)Math.Round(y + k); t.P(px, py, Tela.T(PANO, 2.6 - q * 1.1 + dob * 1.0 + tom + (Math.Abs(q - .25 * S(u * 7)) < .07 ? -1.1 : 0), px, py)); } } }
  static void Luger(Tela t, double x, double y, double a) { double c = Co(a), s = S(a); Func<double[], double[]> q = p => { var r = new double[p.Length]; for (int i = 0; i < p.Length; i += 2) { r[i] = x + p[i] * c - p[i + 1] * s; r[i + 1] = y + p[i] * s + p[i + 1] * c; } return r; };
    Action<int, double[]> pol = (co, p) => t.Pol(co, q(p));
    pol(GIBAO[1], new double[] { -5, 0, 4, 0, 0, 17, -9, 17 }); pol(GIBAO[3], new double[] { -3, 1, 2, 1, -2, 15, -7, 15 }); for (int i = 0; i < 4; i++) { var l = q(new double[] { -4 - i * 1.2, 4 + i * 3, 1 - i * 1.1, 5 + i * 3 }); t.Lin(l[0], l[1], l[2], l[3], 1, GIBAO[1]); }
    pol(ACO[1], new double[] { 4, 2, 12, 2, 11, 9, 5, 9 }); pol(0, new double[] { 6, 3, 10, 3, 9, 7, 6, 7 });
    pol(ACO[1], new double[] { -9, -6, 14, -6, 14, 3, -7, 3 }); pol(ACO[2], new double[] { -8, -6, 14, -6, 14, 0, -7, 0 }); pol(ACO[3], new double[] { -7, -6, 13, -6, 13, -4, -7, -4 });
    pol(ACO[1], new double[] { 14, -4, 33, -4, 33, 1, 14, 1 }); pol(ACO[2], new double[] { 14, -4, 33, -4, 33, -1, 14, -1 }); pol(ACO[4], new double[] { 14, -4, 32, -4, 32, -3, 14, -3 }); pol(ACO[1], new double[] { 29, -7, 32, -7, 32, -4, 29, -4 });
    var z = q(new double[] { -5, -7 }); t.Eli(z[0], z[1], 3.4, 3.4, ACO[1]); t.Eli(z[0], z[1], 2.4, 2.4, ACO[3]); t.P((int)z[0], (int)z[1], ACO[0]); }
  // cabeça do retrato do jogo, sem o fundo e sem os ombros
  static Tela Cabeca(string j) { var o = Tela.Abre(j + "\\interfaces\\retratos\\severino.png"); var fundo = new HashSet<int>(); for (int y = 0; y < 72; y++) foreach (int x in new[] { 0, 1, 94, 95 }) if (y < 20 || y > 48) fundo.Add(o.G(x, y)); for (int x = 0; x < 20; x++) fundo.Add(o.G(x, 0)); fundo.Remove(o.G(26, 50)); fundo.Remove(Tela.C("1b1640"));
    var fora = new bool[96 * 96]; var f = new Queue<int>(); for (int i = 0; i < 96; i++) { f.Enqueue(i); f.Enqueue(i * 96); f.Enqueue(i * 96 + 95); }
    while (f.Count > 0) { int i = f.Dequeue(), x = i % 96, y = i / 96; if (fora[i] || !fundo.Contains(o.D[i])) continue; fora[i] = true; if (x > 0) f.Enqueue(i - 1); if (x < 95) f.Enqueue(i + 1); if (y > 0) f.Enqueue(i - 96); if (y < 95) f.Enqueue(i + 96); }
    for (int i = 0; i < fora.Length; i++) { int c = o.D[i], r = (c >> 16) & 255, g = (c >> 8) & 255; if (fora[i] || i / 96 > 93 || (i / 96 > 73 && !(r > 90 && r > g * 2.6))) o.D[i] = 0; } o.Contorno(K); return o; }

  public static Tela Severino(string j) { var fim = new Tela(300, 200); var t = new Tela(300, 200); Action junta = () => { t.Contorno(K); fim.Cola(t, 0, 0); t = new Tela(300, 200); }; double cx = 176, chao = 190;
    Faixa(t, cx - 14, 88, 128, 20, 9, .4, -1.1); junta(); Faixa(t, cx - 12, 84, 150, 34, 11, 1.7, 0); junta();
    // braço de trás segurando a lata d'água
    Osso(t, cx - 23, 101, cx - 39, 120, 8, 7, GIBAO, -.9); Osso(t, cx - 39, 120, cx - 41, 136, 7, 5.5, GIBAO, -.7); t.Ret((int)cx - 47, 134, 12, 3, GIBAO[0]); t.Eli(cx - 42, 142, 5, 5, PELE[1]); t.Eli(cx - 41, 141, 3.4, 3.4, PELE[2]);
    junta(); double lx = cx - 45, ly = 153; for (int i = 0; i <= 40; i++) { double a = Math.PI + i / 40.0 * Math.PI; t.Ret((int)(lx + Co(a) * 12), (int)(ly + S(a) * 9), 1, 2, ACO[3]); }
    t.Pol((x, y) => { double u = (x - lx) / 15; double v = 2.0 + u * 1.6; int fy = y - (int)ly; if (fy == 7 || fy == 17) v -= 1.3; if (fy == 8 || fy == 18) v += .9; return Tela.T(LATA, v, x, y); }, lx - 14, ly, lx + 14, ly, lx + 13, ly + 26, lx - 13, ly + 26); t.Eli(lx, ly, 14, 3.4, LATA[4]); t.Eli(lx, ly + .6, 12, 2.3, LATA[0]);
    junta();
    // pernas e botas
    for (int l = 0; l < 2; l++) { double s = l == 0 ? -1 : 1, tom = l == 0 ? -.6 : 0, hx = cx + s * 10, jx = cx + s * 16, fx = cx + s * 20; Osso(t, hx, 138, jx, 156, 11.5, 9.5, JEANS, tom); Osso(t, jx, 156, fx, 172, 9.5, 8, JEANS, tom);
      Osso(t, fx, 170, fx, chao - 11, 8.5, 8, BOTA, tom); t.Pol((x, y) => Tela.T(BOTA, 2.3 + tom + (chao - 10 - y) * .16 + (x - fx) * .05, x, y), fx - 9, chao - 10, fx + 7, chao - 12, fx + 18, chao - 6, fx + 19, chao - 2, fx - 9, chao - 2); t.Ret((int)fx - 10, (int)chao - 2, 30, 3, BOTA[0]); t.Ret((int)fx - 10, 165, 20, 4, BOTA[l == 0 ? 2 : 3]); for (int i = 0; i < 5; i++) t.Ret((int)fx - 9 + i * 4, 166, 2, 1, OLHO); t.Ret((int)fx - 13, (int)chao - 7, 4, 3, OURO2); t.P((int)fx - 13, (int)chao - 7, OURO); junta(); }
    // gibão de couro
    t.Pol((x, y) => { double u = (x - cx) / 28.0; double v = 2.0 + u * 1.5 - (y - 110) * .012 + (Tela.N2(x * 5, y * 5, 80, 4) - .5) * .7; return Tela.T(GIBAO, v, x, y); }, cx - 17, 86, cx + 17, 86, cx + 29, 95, cx + 27, 112, cx + 21, 126, cx + 26, 146, cx + 10, 143, cx, 147, cx - 10, 143, cx - 26, 146, cx - 21, 126, cx - 27, 112, cx - 29, 95);
    t.Pol((x, y) => Tela.T(Tela.R("a87850 d8b48a f3dcb4 fff0ce"), 1.4 + (x - cx) * .12, x, y), cx - 7, 86, cx + 7, 86, cx + 5, 128, cx - 5, 128); t.Lin(cx - 7, 86, cx - 5, 143, 1, GIBAO[0]); t.Lin(cx + 7, 86, cx + 5, 143, 1, GIBAO[4]);
    for (int i = 0; i < 9; i++) { t.Ret((int)cx - 24 + i * 5, 141 + (i % 2), 3, 1, OLHO); if (i < 6) { t.P((int)cx + 10, 96 + i * 8, OLHO); t.P((int)cx + 10, 97 + i * 8, OLHO); t.P((int)cx - 11, 96 + i * 8, Tela.C("d8b48a")); t.P((int)cx - 11, 97 + i * 8, Tela.C("d8b48a")); } }
    // cartucheiras cruzadas
    for (int l = 0; l < 2; l++) for (int i = 0; i <= 60; i++) { double u = i / 60.0, x = l == 0 ? cx + 24 - u * 46 : cx - 24 + u * 46, y = 92 + u * 35; t.Ret((int)x - 1, (int)y, 3, 7, GIBAO[l == 0 ? 0 : 1]); t.P((int)x, (int)y, GIBAO[l == 0 ? 2 : 3]); if (i % 6 == 3) { t.Ret((int)x - 1, (int)y + 1, 2, 5, l == 0 ? OURO2 : OURO); t.Ret((int)x - 1, (int)y + 1, 2, 1, OLHO); } }
    t.Pol((x, y) => Tela.T(GIBAO, .8 + (x - cx) * .03, x, y), cx - 22, 125, cx + 22, 125, cx + 23, 133, cx - 23, 133); t.Ret((int)cx - 22, 125, 45, 1, GIBAO[4]); t.Ret((int)cx - 7, 123, 14, 12, OURO2); t.Ret((int)cx - 6, 124, 12, 10, OURO); t.Ret((int)cx - 6, 124, 12, 1, OLHO); Estrela(t, cx, 129, 4, GIBAO[0]);
    junta();
    // braço da frente com a Luger para cima
    Osso(t, cx + 24, 101, cx + 43, 121, 9, 7.5, GIBAO, .2); Luger(t, cx + 53, 98, -1.32); Osso(t, cx + 43, 121, cx + 51, 107, 7.5, 5.5, GIBAO, .3); Osso(t, cx + 49.5, 109, cx + 51, 106, 6.4, 6.2, BOTA, -.6); t.Eli(cx + 53, 101, 5.6, 5.6, PELE[1]); t.Eli(cx + 53.5, 100.5, 4.6, 4.6, PELE[2]); for (int i = 0; i < 3; i++) t.Ret((int)cx + 53, 97 + i * 3, 5, 1, PELE[i == 0 ? 3 : 1]);
    junta(); fim.Ret((int)cx - 11, 72, 17, 16, PELE[1]); fim.Ret((int)cx - 11, 72, 6, 16, PELE[0]); fim.Cola(Cabeca(j), (int)cx - 52, 4); return fim; }
  static void Estrela(Tela t, double x, double y, double r, int c) { var p = new double[20]; for (int i = 0; i < 10; i++) { double a = -Math.PI / 2 + i * Math.PI / 5, q = i % 2 == 0 ? r : r * .45; p[i * 2] = x + Co(a) * q; p[i * 2 + 1] = y + S(a) * q; } t.Pol(c, p); }

  // ------------------------------------------------ cenário dos cartazes: o pôr do sol do título, com a água escondida embaixo do chão
  static readonly int[] CEU = Tela.R("2c1c60 443080 6c3894 983f9c c4509a e46c98 f88c98 ffb098 ffd0a4");
  static void Ceu(Tela t, double hor, double sx, double sy, double r) { for (int y = 0; y < t.H; y++) for (int x = 0; x < t.W; x++) { double b = Math.Pow(Math.Max(0, y / hor), 1.15) * 7.4, d = Math.Sqrt((x - sx) * (x - sx) + (y - sy) * (y - sy)); if (d < r) { double e = Math.Sqrt((x - sx + r * .08) * (x - sx + r * .08) + (y - sy + r * .05) * (y - sy + r * .05)); t.P(x, y, Tela.C(e < r * .93 ? "fffaee" : "ffefca")); continue; }
      double g = 1 - (d - r) / (r * 1.15); if (g > 0) b += (8 - b) * Math.Pow(g, 1.3) * .92; t.P(x, y, Tela.T(CEU, b, x, y)); } }
  static Tela Peca(string j, string n) { var t = Tela.Abre(j + "\\interfaces\\titulo\\" + n + ".png"); for (int i = 0; i < t.D.Length; i++) if (((t.D[i] >> 24) & 255) < 128) t.D[i] = 0; return t; }
  static void Urubu(Tela t, int x, int y, int a) { int c = Tela.C("3c2060"); for (int i = 0; i <= a; i++) { t.P(x + i, y - (i * 2 < a ? i : a - i) - (i < 2 ? 0 : 0), c); t.P(x - i, y - (i * 2 < a ? i : a - i), c); if (i < a - 1) { t.P(x + i, y + 1 - (i * 2 < a ? i : a - i), c); t.P(x - i, y + 1 - (i * 2 < a ? i : a - i), c); } } }
  static void Chao(Tela t, string raiz, int y0, int passo, int vx0, int vx1) { var f = Tela.Abre(raiz + "\\docs\\arte\\fundo\\01_chao.png"); int fundo = t.H - y0;
    for (int x = 0; x < t.W; x++) for (int y = -16; y < fundo; y++) { int yy = y + 16; while (yy >= 112) yy -= 32; int c = f.G((x + passo) % 256, yy); if (c != 0) t.P(x, y0 + y, c); }
    int[] agua = Tela.R("0c2458 14488c 2078b8 34ace0 8ce4f4"); int brilho = Tela.C("3c9cdc"); double meio = (vx0 + vx1) / 2.0, meia = (vx1 - vx0) / 2.0;
    Func<int, double> arco = x => { double u = (x - meio) / meia; if (u < -1 || u > 1) return 999; return fundo - Math.Sqrt(1 - u * u * u * u) * (fundo - 24) + (Tela.N1(x * 6, 60, 5) - .5) * 9; };
    for (int x = 0; x < t.W; x++) for (int y = 10; y < fundo; y++) { double a = arco(x); if (y > a) { double nivel = fundo * .5 + S(x * .11) * 1.2 + S(x * .043) * 1.6 + 5; int px = x, py = y0 + y; if (y < nivel) t.P(px, py, Tela.T(Tela.R("0a0a24 10184c 183070"), (y - a) / Math.Max(4, nivel - a) * 2 + .2, px, py)); else { double v = 3.2 - (y - nivel) * .13 + S(x * .21 + y * .9) * .5; if (y - nivel < 1.2) v = 4; else if ((int)(y - nivel) % 6 == 3 && Tela.Hz(x / 9, y, 7) > .55) v += 1.2; t.P(px, py, Tela.T(agua, v, px, py)); } }
      else { double perto = 999; for (int k = -10; k <= 10; k += 2) perto = Math.Min(perto, Math.Sqrt(k * k + Math.Pow(Math.Max(0, arco(x + k) - y), 2))); if (perto < 15) { double f2 = 1 - perto / 15; if (f2 * .8 > Tela.Bay(x, y0 + y)) t.P(x, y0 + y, Tela.Mix(t.G(x, y0 + y), brilho, .30 + f2 * .16)); } } } }
  static Tela Amplia(Tela o, int k) { var t = new Tela(o.W * k, o.H * k); for (int y = 0; y < t.H; y++) for (int x = 0; x < t.W; x++) t.D[y * t.W + x] = o.D[y / k * o.W + x / k]; return t; }
  static Tela Apara(Tela o) { int a = o.W, b = o.H, c = 0, d = 0; for (int y = 0; y < o.H; y++) for (int x = 0; x < o.W; x++) if (o.G(x, y) != 0) { a = Math.Min(a, x); b = Math.Min(b, y); c = Math.Max(c, x); d = Math.Max(d, y); } return o.Corta(a, b, c - a + 1, d - b + 1); }
  static void Mandacaru(Tela t, Tela laje, int x, int y) { t.Cola(laje.Corta(20, 170, 70, 102), x, y - 102); }

  public static void Tudo(string raiz, string sai) { string j = raiz + "\\jogo"; Tela sev = Severino(j), nuv = Peca(j, "nuvens"), serra = Peca(j, "serra"), cap = Peca(j, "capela"), laje = Peca(j, "laje"), logo = Apara(Peca(j, "logo")), bomba = Tela.Abre(j + "\\cenarios\\objetos\\bomba.png"), boi = Tela.Abre(j + "\\cenarios\\objetos\\caveira_boi.png");
    nuv.Volta = true; Tela n1 = nuv.Corta(170, 30, 236, 76), n2 = nuv.Corta(520, 50, 422, 80), n3 = nuv.Corta(912, 130, 274, 58);
    { var t = new Tela(340, 510); int ch = 424; Ceu(t, 430, 196, 262, 104); t.Cola(n1, -96, 150); t.Cola(n3, 214, 168); t.Cola(n3, -190, 296); Urubu(t, 262, 214, 7); Urubu(t, 281, 226, 5); Urubu(t, 244, 232, 4);
      t.Cola(serra, -470, ch - 352); t.Cola(cap, -262, ch - 346); Chao(t, raiz, ch, 40, 26, 314); Mandacaru(t, laje, -4, ch + 2); t.Cola(boi, 292, ch - 15); t.Cola(sev, 24, ch - 189); t.Cola(logo, (340 - logo.W) / 2, 22); Amplia(t, 3).Salva(sai + "\\1_capa.png"); }
    { var t = new Tela(960, 310); int ch = 252; Ceu(t, 262, 640, 128, 88); t.Cola(n2, 60, 26); t.Cola(n1, 716, 20); t.Cola(n3, 372, 92); t.Cola(n3, 838, 118); t.Cola(n3, -130, 120); Urubu(t, 548, 66, 8); Urubu(t, 572, 80, 6); Urubu(t, 530, 88, 5);
      t.Cola(serra, 0, ch - 346); t.Cola(cap, -160, ch - 338); t.Cola(cap, 800, ch - 338); Chao(t, raiz, ch, 0, 60, 900); Mandacaru(t, laje, 842, ch + 2); Mandacaru(t, laje, 60, ch + 2); t.Cola(boi, 800, ch - 15); t.Cola(bomba, 566, ch - 41); t.Cola(sev, 506, ch - 189); Amplia(t, 4).Salva(sai + "\\2_fundo.png"); }
    Amplia(logo, 4).Salva(sai + "\\3_logotipo.png");
    { var t = new Tela(460, 215); int ch = 196; Ceu(t, 206, 372, 96, 74); t.Cola(n1, 44, -12); t.Cola(n3, -120, 96); t.Cola(serra, -330, ch - 350); t.Cola(cap, -590, ch - 340); t.Cola(sev, 206, ch - 189); Chao(t, raiz, ch, 0, 999, 1000); t.Cola(logo, 8, 58); Amplia(t, 4).Salva(sai + "\\4_capa_larga.png"); }
    // site: imagem que aparece ao compartilhar o link e capa do trailer
    foreach (int w in new[] { 600, 640 }) { int h = w == 600 ? 315 : 360, ch = h - 52; var t = new Tela(w, h); Ceu(t, ch + 8, w - 164, ch - 122, 88); t.Cola(n2, -40, 10); t.Cola(n1, w - 150, 26); t.Cola(n3, 226, 92); Urubu(t, 366, 66, 7); Urubu(t, 386, 78, 5); t.Cola(serra, -120, ch - 346); t.Cola(cap, -440, ch - 308); Chao(t, raiz, ch, 0, 30, w - 30); t.Cola(bomba, 300, ch - 41); t.Cola(sev, w - 336, ch - 189); t.Cola(logo, 18, w == 600 ? 20 : 44); Amplia(t, 2).Salva(raiz + (w == 600 ? "\\docs\\compartilhar.png" : "\\docs\\fases\\trailer.png")); }
    { var t = Tela.Abre(sai + "\\4_capa_larga.png"); var m = new Tela(920, 430); for (int y = 0; y < 430; y++) for (int x = 0; x < 920; x++) m.D[y * 920 + x] = t.D[y * 2 * 1840 + x * 2]; m.Salva(raiz + "\\documentos\\imagens\\capa.png"); }
    Tela.Abre(j + "\\icones\\icone_256.png").Salva(sai + "\\5_icone.png"); }
}
