'use strict';
const $ = s => document.querySelector(s), $$ = s => [...document.querySelectorAll(s)];
const calmo = matchMedia('(prefers-reduced-motion:reduce)').matches;
const figura = u => { const i = new Image(); i.src = 'arte/' + u + '.png'; return i; };
const pronta = i => i.complete && i.naturalWidth > 0;
const mod = (a, n) => ((a % n) + n) % n;

/* ---------- cenários: as mesmas camadas do jogo ---------- */
const CAMADAS = ['ceu', 'nuvens_longe', 'nuvens_perto', 'serra_longe', 'casario', 'ruinas'];
const FATOR = [0, .05, .09, .16, .3, .48], VENTO = [0, 2.2, 4.6, 0, 0, 0];
// cor mais comum da primeira linha do céu (sem as estrelas), para completar telas altas
function corDoAlto(i) {
  const c = document.createElement('canvas'); c.width = 640; c.height = 1; const g = c.getContext('2d'); g.drawImage(i, 0, 0);
  const d = g.getImageData(0, 0, 640, 1).data, n = {}; let m = '';
  for (let k = 0; k < d.length; k += 4) { const q = `rgb(${d[k]},${d[k + 1]},${d[k + 2]})`; n[q] = (n[q] || 0) + 1; if (!m || n[q] > n[m]) m = q; }
  return m;
}
class Cenario {
  constructor(n) { this.n = n; }
  carrega() { this.f ??= CAMADAS.map(c => figura(`fundo/${this.n}_${c}`)); this.chao ??= figura(`fundo/${this.n}_chao`); }
  // cam: pixels do mundo; H: altura da tela; solo: y do chão
  pinta(g, W, H, cam, t, solo) {
    this.carrega();
    const o = solo - 288, ceu = this.f[0];
    if (pronta(ceu)) {
      if (o > 0) { g.fillStyle = this.alto ??= corDoAlto(ceu); g.fillRect(0, 0, W, o); }
      const x0 = Math.round((W - 640) * .5);
      for (let k = -1; k <= 1; k++) {
        const x = x0 + k * 640; if (x >= W || x + 640 <= 0) continue;
        g.save(); g.translate(k ? x + 640 : x, 0); if (k) g.scale(-1, 1);
        g.drawImage(ceu, 0, o); g.restore();
      }
    }
    for (let i = 1; i < 6; i++) {
      const f = this.f[i]; if (!pronta(f)) continue;
      for (let x = -mod(Math.round(cam * FATOR[i] + t * VENTO[i]), 960); x < W; x += 960) g.drawImage(f, x, o);
    }
    if (pronta(this.chao)) for (let x = -mod(cam, 256); x < W; x += 256) for (let y = solo - 16, p = 0; y < H; y += p ? 32 : 112, p = 1)
      p ? g.drawImage(this.chao, 0, 80, 256, 32, x, y, 256, 32) : g.drawImage(this.chao, x, y);
  }
}
class Tela {
  constructor(c, base) { this.c = c; this.g = c.getContext('2d'); this.base = base; this.visivel = false; this.mede(); addEventListener('resize', () => { this.mede(); this.quadro?.(0); }); }
  mede() {
    const r = this.c.parentElement.getBoundingClientRect();
    this.s = Math.max(innerWidth < 700 ? 2 : 1, Math.round(r.height / this.base));
    this.W = Math.ceil(r.width / this.s); this.H = Math.ceil(r.height / this.s);
    this.c.width = this.W; this.c.height = this.H; this.c.style.width = this.W * this.s + 'px'; this.c.style.height = this.H * this.s + 'px';
    this.g.imageSmoothingEnabled = false;
  }
  roda(f) {
    let id = 0, antes = 0; this.quadro = f;
    const passo = a => { id = 0; const dt = Math.min(.05, (a - antes) / 1000); antes = a; f(dt); if (this.visivel) id = requestAnimationFrame(passo); };
    new IntersectionObserver(e => { this.visivel = e.at(-1).isIntersecting; if (this.visivel && !id) { antes = performance.now(); id = requestAnimationFrame(passo); } }).observe(this.c.parentElement);
  }
}

/* ---------- abertura: Severino anda pelo sertão ---------- */
const SEV = figura('severino'), TRECHO = 1100;
const LUGARES = [['01', 'O Sertão Esquecido'], ['09', 'Cidade Perdida'], ['12', 'Estrada da Caatinga'], ['05', 'Serra Congelada'], ['08', 'Deserto Ardente']].map(([n, nome]) => ({ nome, c: new Cenario(n) }));
{
  const T = new Tela($('#cena'), 360), placa = $('#placa');
  const sev = { x: 250, y: 0, vy: 0, vx: 0, olha: 1, chao: true, t: 0 }, tecla = { e: 0, d: 0, p: 0 };
  let sozinho = !calmo, t = 0, cam = 0, atual = -1;
  const outra = document.createElement('canvas'), og = outra.getContext('2d'), masc = document.createElement('canvas');
  const BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
  const mascara = () => {      // passagem pontilhada de um lugar para o outro
    masc.width = T.W + 64; masc.height = T.H; const m = masc.getContext('2d');
    m.fillRect(64, 0, T.W, T.H);
    for (let x = 0; x < 64; x++) for (let y = 0; y < T.H; y++) if (BAYER[(y & 3) * 4 + (x & 3)] < x / 4) m.fillRect(x, y, 1, 1);
    outra.width = T.W; outra.height = T.H;
  };
  const lugar = i => LUGARES[mod(i, LUGARES.length)];
  const quadro = dt => {
    t += dt;
    if (masc.width !== T.W + 64 || masc.height !== T.H) mascara();
    const quer = sozinho ? .62 : tecla.d - tecla.e;
    sev.vx += (quer * 118 - sev.vx) * Math.min(1, dt * 12);
    if (Math.abs(sev.vx) < 2) sev.vx = 0;
    if (quer) sev.olha = Math.sign(quer);
    sev.x += sev.vx * dt; sev.t += dt;
    if (tecla.p > 0 && sev.chao) { sev.vy = -272; sev.chao = false; tecla.p = 0; }
    tecla.p = Math.max(0, tecla.p - dt);
    if (!sev.chao) { sev.vy += (sev.vy < 0 && tecla.solto ? 1500 : 760) * dt; sev.y += sev.vy * dt; if (sev.y >= 0) { sev.y = 0; sev.vy = 0; sev.chao = true; } }
    const { g, W, H } = T, solo = H - (innerWidth < 700 ? 84 : 46), lado = innerWidth < 700 ? .5 : .56;
    cam = Math.round(sev.x - W * lado);
    const i = Math.floor(cam / TRECHO), corte = (i + 1) * TRECHO - cam;
    lugar(i).c.pinta(g, W, H, cam, t, solo);
    if (corte < W + 260) lugar(i + 1).c.carrega();
    if (corte - 32 < W) {
      og.globalCompositeOperation = 'source-over'; og.imageSmoothingEnabled = false; og.clearRect(0, 0, W, H);
      lugar(i + 1).c.pinta(og, W, H, cam, t, solo);
      og.globalCompositeOperation = 'destination-in'; og.drawImage(masc, corte - 32, 0);
      g.drawImage(outra, 0, 0);
    }
    if (pronta(SEV)) {
      const an = !sev.chao ? (sev.vy < 0 ? [4, 2, 10] : [5, 3, 10]) : Math.abs(sev.vx) > 12 ? [1, 8, Math.abs(sev.vx) / 8.5] : [0, 6, 6];
      const f = Math.floor(sev.t * an[2]) % an[1];
      g.save(); g.translate(Math.round(sev.x - cam), solo + Math.round(sev.y)); if (sev.olha < 0) g.scale(-1, 1);
      g.drawImage(SEV, f * 48, an[0] * 48, 48, 48, -24, -46, 48, 48); g.restore();
    }
    const aqui = Math.floor(sev.x / TRECHO);
    if (aqui !== atual) { atual = aqui; placa.textContent = lugar(aqui).nome; }
  };
  T.roda(quadro); if (calmo) SEV.onload = () => quadro(0);
  const perto = () => scrollY < innerHeight * .6 && !document.querySelector('dialog[open]');
  const MAPA = { ArrowLeft: 'e', KeyA: 'e', ArrowRight: 'd', KeyD: 'd' };
  let jogando = false;
  addEventListener('keydown', e => {
    if (e.ctrlKey || e.metaKey || e.altKey || !perto() || /^(A|BUTTON|VIDEO)$/.test(e.target.tagName)) return;
    const k = MAPA[e.code];
    if (k) { tecla[k] = 1; sozinho = false; jogando = true; e.preventDefault(); }
    else if (e.code === 'Space' && jogando) { if (!e.repeat) { tecla.p = .12; tecla.solto = false; } e.preventDefault(); }
  });
  addEventListener('keyup', e => { const k = MAPA[e.code]; if (k) tecla[k] = 0; if (e.code === 'Space') tecla.solto = true; });
  addEventListener('blur', () => { tecla.e = tecla.d = 0; });
  for (const b of $$('.toque button')) {
    const k = b.dataset.t;
    b.addEventListener('pointerdown', e => { e.preventDefault(); sozinho = false; if (k === 'p') { tecla.p = .12; tecla.solto = false; } else tecla[k] = 1; b.setPointerCapture(e.pointerId); });
    const solta = () => { if (k === 'p') tecla.solto = true; else tecla[k] = 0; };
    b.addEventListener('pointerup', solta); b.addEventListener('pointercancel', solta);
    b.addEventListener('contextmenu', e => e.preventDefault());
  }
}

/* ---------- vila do forró ---------- */
const radio = $('#radio'); let bpm = 146;
const DANCA = figura('severino_danca'), MARIA = figura('maria_danca'), PARES = [1, 2, 3, 4].map(i => figura('par_' + i));
const passoDe = n => Math.floor(radio.currentTime * bpm / 60 * n);
{
  const T = new Tela($('#palco'), 360), vila = new Cenario('10'), palco = figura('palco'), caixa = figura('caixa_som'), fitas = figura('bandeirinhas');
  const banda = ['zabumba', 'sanfona', 'triangulo'].map(n => figura('banda_' + n)); let t = 0;
  T.roda(dt => {
    if (!calmo) t += dt;
    const { g, W, H } = T, solo = H - 62, m = Math.round(W / 2), toca = !radio.paused;
    vila.pinta(g, W, H, 400, t, solo);
    if (![palco, caixa, fitas, ...banda, DANCA, MARIA, ...PARES].every(pronta)) return;
    g.drawImage(palco, m - 112, solo - 112);
    for (let x = m - 64 - 128 * 5, k = 0; x < W; x += 128, k++) g.drawImage(fitas, x, solo - 128 + (k % 2) * 8);
    const pula = toca && passoDe(2) % 2 ? 1 : 0;
    g.drawImage(caixa, m - 152, solo - 62 + pula, 34, 62 - pula); g.drawImage(caixa, m + 118, solo - 62 + pula, 34, 62 - pula);
    banda.forEach((b, i) => g.drawImage(b, (toca ? passoDe(2) % 4 : 0) * 48, 0, 48, 48, m - 72 + i * 48, solo - 28 - 46, 48, 48));
    const q = toca ? passoDe(2) % 8 : 0;
    PARES.forEach((p, i) => { for (const lado of [-1, 1]) { const x = m + lado * (190 + i * 62) - 32; if (x > -64 && x < W) g.drawImage(p, ((q + i * 2) % 8) * 64, 0, 64, 56, x, solo - 55, 64, 56); } });
    g.drawImage(DANCA, q * 48, 0, 48, 48, m - 44, solo - 45, 48, 48);
    g.drawImage(MARIA, q * 56, 0, 56, 58, m - 6, solo - 57, 56, 58);
  });
  const bts = $$('.discos button'), diz = $('#tocando');
  const mostra = () => bts.forEach(b => { const s = !radio.paused && radio.src.endsWith(b.dataset.som); b.setAttribute('aria-pressed', s); if (s) diz.textContent = 'Tocando ' + b.textContent + '. Toque de novo para parar.'; });
  for (const b of bts) b.onclick = () => {
    if (!radio.paused && radio.src.endsWith(b.dataset.som)) return radio.pause();
    bpm = +b.dataset.bpm; if (!radio.src.endsWith(b.dataset.som)) radio.src = b.dataset.som;
    $('#filme').pause(); radio.play().catch(() => { diz.textContent = 'Não consegui tocar a música. Tente de novo.'; });
  };
  radio.onplay = mostra; radio.onpause = () => { mostra(); diz.textContent = ''; };
  $('#filme').onplay = () => radio.pause();
}

/* ---------- sertão verde ---------- */
{
  const T = new Tela($('#verde'), 360), verde = new Cenario('21'); let t = 0;
  T.roda(dt => {
    if (!calmo) t += dt;
    const { g, W, H } = T, solo = H - 62, m = Math.round(W / 2), q = calmo ? 0 : Math.floor(t * 4) % 8;
    verde.pinta(g, W, H, 300, t, solo);
    if (![DANCA, MARIA, ...PARES].every(pronta)) return;
    PARES.slice(0, 2).forEach((p, i) => g.drawImage(p, ((q + i * 3) % 8) * 64, 0, 64, 56, m + (i ? 96 : -160), solo - 55, 64, 56));
    g.drawImage(DANCA, q * 48, 0, 48, 48, m - 44, solo - 45, 48, 48); g.drawImage(MARIA, q * 56, 0, 56, 58, m - 6, solo - 57, 56, 58);
  });
}

/* ---------- televisão ---------- */
{
  const v = $('#canal'), pausa = $('#pausa'), abas = $$('.canais button'); let quis = !calmo, vendo = false;
  const acerta = () => { quis && vendo ? v.play().catch(() => {}) : v.pause(); pausa.textContent = quis ? 'Pausar' : 'Tocar'; pausa.setAttribute('aria-label', quis ? 'Pausar o vídeo' : 'Tocar o vídeo'); };
  pausa.onclick = () => { quis = !quis; acerta(); };
  new IntersectionObserver(e => { vendo = e.at(-1).isIntersecting; acerta(); }, { threshold: .3 }).observe(v);
  const liga = b => { abas.forEach(a => { a.setAttribute('aria-selected', a === b); a.tabIndex = a === b ? 0 : -1; }); $('#tela').setAttribute('aria-labelledby', b.id); v.poster = b.dataset.capa; v.src = b.dataset.video; quis = true; acerta(); };
  abas.forEach((b, i) => {
    b.onclick = () => liga(b);
    b.onkeydown = e => { const d = { ArrowDown: 1, ArrowRight: 1, ArrowUp: -1, ArrowLeft: -1 }[e.key]; if (d) { e.preventDefault(); const n = abas[mod(i + d, abas.length)]; n.focus(); liga(n); } };
  });
}

/* ---------- folhetos e cartazes ---------- */
{
  const d = $('#folha'), v = $('#folha-video'); let lista = [], i = 0;
  const mostra = n => {
    i = mod(n, lista.length); const a = lista[i];
    $('#folha-rotulo').textContent = a.dataset.rotulo; $('#folha-nome').textContent = a.querySelector('b').textContent; $('#folha-texto').textContent = a.dataset.texto;
    v.poster = a.dataset.capa; v.src = a.getAttribute('href'); if (!calmo) v.play().catch(() => {});
  };
  for (const g of [$$('.folheto'), $$('.cartaz')]) g.forEach((a, n) => a.addEventListener('click', e => { if (e.ctrlKey || e.metaKey || e.shiftKey || !d.showModal) return; e.preventDefault(); lista = g; d.showModal(); mostra(n); }));
  $('#antes').onclick = () => mostra(i - 1); $('#depois').onclick = () => mostra(i + 1);
  d.addEventListener('keydown', e => { if (e.target === v) return; if (e.key === 'ArrowLeft') mostra(i - 1); if (e.key === 'ArrowRight') mostra(i + 1); });
  d.addEventListener('click', e => { if (e.target === d) d.close(); });
  d.addEventListener('close', () => { v.pause(); v.removeAttribute('src'); v.load(); lista[i]?.focus(); });
}
