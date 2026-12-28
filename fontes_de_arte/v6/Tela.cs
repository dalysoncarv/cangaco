// Tela de pixels usada por toda a arte da v6. C# 5, compilado pelo Add-Type do Windows (nada para instalar).
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public class Tela {
  public int W, H; public int[] D; public bool Volta; // Volta: o desenho emenda na horizontal
  public Tela(int w, int h) { W = w; H = h; D = new int[w * h]; }
  static readonly int[] B4 = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 };
  public static double Bay(int x, int y) { return (B4[(y & 3) * 4 + (x & 3)] + .5) / 16.0; }
  public static int C(string s) { return unchecked((int)(0xFF000000u | Convert.ToUInt32(s.TrimStart('#'), 16))); }
  public static int[] R(string s) { var p = s.Split(' '); var r = new int[p.Length]; for (int i = 0; i < r.Length; i++) r[i] = C(p[i]); return r; }
  public static int Mix(int a, int b, double t) { t = Math.Max(0, Math.Min(1, t)); int r = 0; for (int s = 0; s < 24; s += 8) { double v = ((a >> s) & 255) * (1 - t) + ((b >> s) & 255) * t; r |= ((int)(v + .5)) << s; } return unchecked(r | (int)0xFF000000); }
  public void P(int x, int y, int c) { if (Volta) x = ((x % W) + W) % W; if (x < 0 || y < 0 || x >= W || y >= H) return; D[y * W + x] = c; }
  public int G(int x, int y) { if (Volta) x = ((x % W) + W) % W; if (x < 0 || y < 0 || x >= W || y >= H) return 0; return D[y * W + x]; }
  // tom em rampa com pontilhado
  public static int T(int[] r, double v, int x, int y) { v = Math.Max(0, Math.Min(r.Length - 1.001, v)); int i = (int)v; return (v - i) > Bay(x, y) ? r[i + 1] : r[i]; }
  public void Ret(int x, int y, int w, int h, int c) { for (int j = y; j < y + h; j++) for (int i = x; i < x + w; i++) P(i, j, c); }
  public void Eli(double cx, double cy, double rx, double ry, int c) { for (int y = (int)(cy - ry - 1); y <= cy + ry + 1; y++) for (int x = (int)(cx - rx - 1); x <= cx + rx + 1; x++) { double a = (x - cx) / rx, b = (y - cy) / ry; if (a * a + b * b <= 1) P(x, y, c); } }
  // esfera sombreada: luz de cima e da direita
  public void Vol(double cx, double cy, double rx, double ry, int[] r) { for (int y = (int)(cy - ry - 1); y <= cy + ry + 1; y++) for (int x = (int)(cx - rx - 1); x <= cx + rx + 1; x++) { double a = (x - cx) / rx, b = (y - cy) / ry; if (a * a + b * b <= 1) { double v = (.5 + a * .38 - b * .48) * (r.Length - .3); P(x, y, T(r, v, x, y)); } } }
  public void Pol(int c, params double[] p) { Pol((x, y) => c, p); }
  public void Pol(Func<int, int, int> f, params double[] p) {
    int n = p.Length / 2; double y0 = 1e9, y1 = -1e9; for (int i = 0; i < n; i++) { y0 = Math.Min(y0, p[i * 2 + 1]); y1 = Math.Max(y1, p[i * 2 + 1]); }
    var xs = new List<double>();
    for (int y = (int)Math.Floor(y0); y <= (int)Math.Ceiling(y1); y++) { xs.Clear(); double yy = y + .5;
      for (int i = 0; i < n; i++) { int j = (i + 1) % n; double ax = p[i * 2], ay = p[i * 2 + 1], bx = p[j * 2], by = p[j * 2 + 1]; if ((ay <= yy) != (by <= yy)) xs.Add(ax + (yy - ay) / (by - ay) * (bx - ax)); }
      xs.Sort(); for (int k = 0; k + 1 < xs.Count; k += 2) for (int x = (int)Math.Round(xs[k]); x < (int)Math.Round(xs[k + 1]); x++) P(x, y, f(x, y)); } }
  public void Lin(double x0, double y0, double x1, double y1, int g, int c) { double d = Math.Max(1, Math.Max(Math.Abs(x1 - x0), Math.Abs(y1 - y0))); for (int i = 0; i <= d * 2; i++) { double t = i / (d * 2); int x = (int)Math.Round(x0 + (x1 - x0) * t - (g - 1) / 2.0), y = (int)Math.Round(y0 + (y1 - y0) * t - (g - 1) / 2.0); Ret(x, y, g, g, c); } }
  // membro: linha grossa com borda clara em cima e escura embaixo
  public void Mem(double x0, double y0, double x1, double y1, int g, int esc, int med, int cla) { Lin(x0, y0, x1, y1, g, esc); if (g > 2) Lin(x0, y0 - .5, x1, y1 - .5, g - 1, med); if (g > 3) Lin(x0 + .5, y0 - g * .28, x1 + .5, y1 - g * .28, Math.Max(1, g / 4), cla); }
  public void Cola(Tela o, int dx, int dy, bool esp = false) { for (int y = 0; y < o.H; y++) for (int x = 0; x < o.W; x++) { int c = o.D[y * o.W + x]; if (c != 0) P(dx + (esp ? o.W - 1 - x : x), dy + y, c); } }
  public Tela Corta(int x, int y, int w, int h) { var t = new Tela(w, h); for (int j = 0; j < h; j++) for (int i = 0; i < w; i++) t.D[j * w + i] = G(x + i, y + j); return t; }
  public void Contorno(int c) { var o = (int[])D.Clone(); for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) if (o[y * W + x] == 0) { bool v = (x > 0 && o[y * W + x - 1] != 0) || (x < W - 1 && o[y * W + x + 1] != 0) || (y > 0 && o[(y - 1) * W + x] != 0) || (y < H - 1 && o[(y + 1) * W + x] != 0); if (v) D[y * W + x] = c; } }
  public void Ascii(string[] l, int dx, int dy, Dictionary<char, int> pal) { for (int y = 0; y < l.Length; y++) for (int x = 0; x < l[y].Length; x++) { int c; if (pal.TryGetValue(l[y][x], out c)) P(dx + x, dy + y, c); } }
  public static Tela Abre(string f) { using (var b0 = new Bitmap(f)) { var t = new Tela(b0.Width, b0.Height); using (var b = b0.Clone(new Rectangle(0, 0, t.W, t.H), PixelFormat.Format32bppArgb)) { var d = b.LockBits(new Rectangle(0, 0, t.W, t.H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb); Marshal.Copy(d.Scan0, t.D, 0, t.D.Length); b.UnlockBits(d); } return t; } }
  public void Salva(string f) { System.IO.Directory.CreateDirectory(System.IO.Path.GetDirectoryName(f)); using (var b = new Bitmap(W, H, PixelFormat.Format32bppArgb)) { var d = b.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb); Marshal.Copy(D, 0, d.Scan0, D.Length); b.UnlockBits(d); b.Save(f, ImageFormat.Png); } }
  // ruído suave periódico em x
  static double Hs(int a, int b, int s) { unchecked { uint h = (uint)(a * 374761393 + b * 668265263 + s * 974711); h = (h ^ (h >> 13)) * 1274126177; h ^= h >> 16; return h / 4294967295.0; } }
  public static double N1(double x, double per, int s) { double u = x / 960.0 * per; int i = (int)Math.Floor(u); double f = u - i; f = f * f * (3 - 2 * f); int p = (int)per; return Hs(((i % p) + p) % p, 0, s) * (1 - f) + Hs((((i + 1) % p) + p) % p, 0, s) * f; }
  public static double N2(double x, double y, double per, int s) { double u = x / 960.0 * per, w = y / 960.0 * per; int i = (int)Math.Floor(u), j = (int)Math.Floor(w); double f = u - i, g = w - j; f = f * f * (3 - 2 * f); g = g * g * (3 - 2 * g); int p = (int)per; int a = ((i % p) + p) % p, b = (((i + 1) % p) + p) % p; return (Hs(a, j, s) * (1 - f) + Hs(b, j, s) * f) * (1 - g) + (Hs(a, j + 1, s) * (1 - f) + Hs(b, j + 1, s) * f) * g; }
  public static double Hz(int a, int b, int s) { return Hs(a, b, s); }
}
