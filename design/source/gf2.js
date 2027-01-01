// 15 (second picture) Fighting game, "arcade revival" retro-modern HD 2D.
// Hand-drawn HD fighters: thick black ink that tapers (heavier on the shadow side), bold cel shading (1-2 hard shadow tones
// + a sharp highlight), saturated colours. Painted stage (street under an overpass at dusk), softer and lower in contrast.
// Loud arcade HUD. All characters, names, signs and HUD words are invented.
(function () {
  const INK = '#120a18';
  // ---------- helpers (local to this file) ----------
  const layer = () => { const c = document.createElement('canvas'); c.width = W; c.height = H; return [c, c.getContext('2d')]; };
  // Catmull-Rom densify an open polyline
  function dens(pts, n = 10) {
    const out = [];
    for (let i = 0; i < pts.length - 1; i++) {
      const p0 = pts[Math.max(0, i - 1)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[Math.min(pts.length - 1, i + 2)];
      for (let k = 0; k < n; k++) {
        const t = k / n, t2 = t * t, t3 = t2 * t;
        out.push([0.5 * ((2 * p1[0]) + (-p0[0] + p2[0]) * t + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3),
          0.5 * ((2 * p1[1]) + (-p0[1] + p2[1]) * t + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3)]);
      }
    }
    out.push(pts[pts.length - 1]); return out;
  }
  // tapered ink stroke: thin at both ends, w in the middle (prof: 'both' | 'start' (thick at start) | 'end')
  function taperP(pts, w, prof = 'both') {
    const d = dens(pts, 12), L = [], R = [];
    for (let i = 0; i < d.length; i++) {
      const a = d[Math.max(0, i - 1)], b = d[Math.min(d.length - 1, i + 1)];
      let nx = -(b[1] - a[1]), ny = b[0] - a[0]; const l = Math.hypot(nx, ny) || 1; nx /= l; ny /= l;
      const t = i / (d.length - 1);
      const f = typeof prof === 'function' ? prof(t) : prof === 'both' ? Math.pow(Math.sin(Math.PI * t), 0.6) : prof === 'start' ? Math.pow(1 - t, 0.7) : Math.pow(t, 0.7);
      const ww = w * Math.max(0.12, f) / 2;
      L.push([d[i][0] + nx * ww, d[i][1] + ny * ww]); R.push([d[i][0] - nx * ww, d[i][1] - ny * ww]);
    }
    return polyP(L.concat(R.reverse()));
  }
  const taper = (ctx, pts, w, col = INK, prof) => { ctx.fillStyle = col; ctx.fill(taperP(pts, w, prof)); };
  // cel shading: base, a hard shadow (path shifted toward the light shows base; the rest is shade), optional 2nd shadow, highlight
  function cel3(ctx, path, base, shade, hi, o = {}) {
    const sd = o.sd || [-12, -12], hd = o.hd || [7, 7];
    ctx.save(); ctx.clip(path);
    ctx.fillStyle = shade || base; ctx.fill(path);
    if (shade) { ctx.save(); ctx.translate(sd[0], sd[1]); ctx.fillStyle = base; ctx.fill(path); ctx.restore(); }
    if (o.shade2) { ctx.save(); ctx.translate(-sd[0] * 0.55, -sd[1] * 0.55); ctx.globalCompositeOperation = 'source-atop'; ctx.restore(); }
    if (hi) {
      // highlight = path minus path shifted away from the light, only on the lit rim
      const [hc, hx] = layer(); hx.fillStyle = hi; hx.fill(path); hx.globalCompositeOperation = 'destination-out'; hx.translate(hd[0], hd[1]); hx.fill(path);
      ctx.drawImage(hc, 0, 0);
    }
    ctx.restore();
    if (o.lw !== 0) strokeP(ctx, path, o.line || INK, o.lw || 3.5);
  }
  // draw a character layer with a weighted outer ink line (heavier toward the bottom-right shadow side) and an optional rim light
  function inked(ctx, drawFn, o = {}) {
    const [A, ax] = layer(); drawFn(ax);
    if (o.rim) for (const rm of [].concat(o.rim)) {
      // rim band starts ~3 px inside the edge so the ink line stays on the outside
      const l = Math.hypot(rm.dx, rm.dy) || 1, ux = rm.dx / l * 3, uy = rm.dy / l * 3;
      const [R, rx] = layer(); rx.drawImage(A, ux, uy); rx.globalCompositeOperation = 'source-in'; rx.fillStyle = rm.col; rx.fillRect(0, 0, W, H);
      rx.globalCompositeOperation = 'destination-out'; rx.drawImage(A, rm.dx + ux, rm.dy + uy);
      if (rm.at) { // fade the rim with distance from a light source
        rx.globalCompositeOperation = 'destination-in'; const gg = rx.createRadialGradient(rm.at[0], rm.at[1], 0, rm.at[0], rm.at[1], rm.at[2]);
        gg.addColorStop(0, 'rgba(0,0,0,1)'); gg.addColorStop(0.55, 'rgba(0,0,0,0.8)'); gg.addColorStop(1, 'rgba(0,0,0,0)'); rx.fillStyle = gg; rx.fillRect(0, 0, W, H);
      }
      ax.save(); ax.globalCompositeOperation = 'source-atop'; ax.globalAlpha = rm.a || 1; ax.drawImage(R, 0, 0); ax.restore();
    }
    const [O, ox] = layer(); const w = o.w || 4.5, b = o.bias || [2.2, 2.2];
    for (let i = 0; i < 24; i++) { const a = i / 24 * Math.PI * 2; ox.drawImage(A, Math.cos(a) * w + b[0] * (0.5 + 0.5 * Math.cos(a - Math.atan2(b[1], b[0]))), Math.sin(a) * w + b[1] * (0.5 + 0.5 * Math.cos(a - Math.atan2(b[1], b[0])))); }
    ox.globalCompositeOperation = 'source-in'; ox.fillStyle = INK; ox.fillRect(0, 0, W, H);
    ctx.drawImage(O, 0, 0); ctx.drawImage(A, 0, 0);
  }
  // limb outline from a bone polyline and a width profile [[t, left, right], ...]
  function limbP(bone, prof) {
    const d = dens(bone, 16), L = [], R = [], n = d.length;
    const at = t => { for (let i = 0; i < prof.length - 1; i++) if (t <= prof[i + 1][0]) { const u = (t - prof[i][0]) / (prof[i + 1][0] - prof[i][0]), s = (1 - Math.cos(u * Math.PI)) / 2; return [prof[i][1] + (prof[i + 1][1] - prof[i][1]) * s, prof[i][2] + (prof[i + 1][2] - prof[i][2]) * s]; } const l = prof[prof.length - 1]; return [l[1], l[2]]; };
    for (let i = 0; i < n; i++) {
      const a = d[Math.max(0, i - 1)], b = d[Math.min(n - 1, i + 1)];
      let nx = -(b[1] - a[1]), ny = b[0] - a[0]; const l = Math.hypot(nx, ny) || 1; nx /= l; ny /= l;
      const [wl, wr] = at(i / (n - 1));
      L.push([d[i][0] + nx * wl, d[i][1] + ny * wl]); R.push([d[i][0] - nx * wr, d[i][1] - ny * wr]);
    }
    // round caps
    const cap = (p, q, c) => { const out = []; const cx = (p[0] + q[0]) / 2, cy = (p[1] + q[1]) / 2, r = Math.hypot(p[0] - q[0], p[1] - q[1]) / 2, a0 = Math.atan2(p[1] - cy, p[0] - cx); for (let k = 1; k < 8; k++) { const a = a0 + c * k / 8 * Math.PI; out.push([cx + Math.cos(a) * r, cy + Math.sin(a) * r]); } return out; };
    const Rr = R.slice().reverse();
    return polyP(L.concat(cap(L[n - 1], R[n - 1], -1), Rr, cap(R[0], L[0], -1)));
  }
  // slanted parallelogram path
  const para = (x, y, w, h, sk) => polyP([[x + sk, y], [x + w + sk, y], [x + w, y + h], [x, y + h]]);

  GENRES['f2'] = {
    posterize: 6,
    draw(ctx) {
      const r = RNG(1502);
      // the impact point of the special move
      const IX = 1222, IY = 552;
      // ================= STAGE (painted, softer, no black ink) =================
      const VPX = 960, HOR = 690;
      // sky: dusk, warm low, cool high
      vgradFill(ctx, 0, 0, W, HOR, [[0, '#231c4a'], [0.35, '#4a2d6e'], [0.62, '#a8487a'], [0.82, '#f0805a'], [1, '#ffc27a']]);
      // low sun glow behind the skyline (key light: warm, from the back-left)
      let g = ctx.createRadialGradient(560, 560, 10, 560, 560, 620); g.addColorStop(0, 'rgba(255,214,140,0.85)'); g.addColorStop(0.25, 'rgba(255,160,100,0.35)'); g.addColorStop(1, 'rgba(255,120,90,0)');
      ctx.fillStyle = g; ctx.fillRect(0, 0, W, HOR);
      fillP(ctx, ellP(560, 560, 70, 70), '#fff0c8');
      // thin clouds
      for (const [x, y, w] of [[260, 300, 420], [1180, 250, 520], [1500, 360, 360], [720, 410, 300]]) { ctx.fillStyle = rgba('#ffb08a', 0.35); ctx.fill(rrP(x, y, w, 12, 6)); ctx.fillStyle = rgba('#ffd8b0', 0.3); ctx.fill(rrP(x + 40, y - 8, w * 0.6, 8, 4)); }
      // far skyline (cool, hazy)
      ctx.fillStyle = '#7a4a86';
      for (let x = -20; x < W; x += 50 + r() * 50) { const w = 60 + r() * 90, h = 120 + r() * 230; ctx.fillRect(x, HOR - 60 - h, w, h + 60); if (r() < 0.3) ctx.fillRect(x + w / 2 - 3, HOR - 60 - h - 40, 6, 40); }
      ctx.fillStyle = rgba('#ffd6a0', 0.5); for (let i = 0; i < 120; i++) ctx.fillRect(r() * W | 0, HOR - 300 + r() * 230 | 0, 5, 7);
      // mid buildings (warmer, more detail)
      const mid = [[-20, 250, 330, '#5a3060'], [300, 330, 230, '#4e2c5c'], [1330, 300, 260, '#4e2c5c'], [1580, 210, 360, '#5a3060']];
      for (const [x, top, w, col] of mid) {
        ctx.fillStyle = col; ctx.fillRect(x, top, w, HOR - top);
        ctx.fillStyle = rgba('#ffb080', 0.25); ctx.fillRect(x, top, w, 6);
        for (let wy = top + 30; wy < HOR - 60; wy += 46) for (let wx = x + 22; wx < x + w - 40; wx += 52) { const lit = r() < 0.45; ctx.fillStyle = lit ? '#ffc070' : '#3a2048'; ctx.fillRect(wx, wy, 30, 26); if (lit) { ctx.fillStyle = '#ffe2a8'; ctx.fillRect(wx, wy, 30, 8); } }
      }
      // ---------- the overpass (deck crossing the screen) ----------
      const DT = 300, DB = 392; // deck face top/bottom
      // underside seen from below: dark band with girders converging to the vanishing point
      ctx.fillStyle = '#2a1a36'; ctx.fillRect(0, DB, W, 70);
      for (let i = -12; i <= 12; i++) { const x0 = VPX + i * 170, x1 = VPX + i * 210; ctx.fillStyle = '#3a2648'; ctx.beginPath(); ctx.moveTo(x0 - 8, DB); ctx.lineTo(x0 + 8, DB); ctx.lineTo(x1 + 12, DB + 70); ctx.lineTo(x1 - 12, DB + 70); ctx.fill(); }
      ctx.fillStyle = '#1e1228'; ctx.fillRect(0, DB + 62, W, 14);
      // deck face: concrete with panel joints, warm light on top edge
      vgradFill(ctx, 0, DT, W, DB - DT, ['#8a6a8a', '#6a4e72', '#523c5e']);
      ctx.fillStyle = '#b08a96'; ctx.fillRect(0, DT, W, 8);
      ctx.fillStyle = '#3a2848'; for (let x = 60; x < W; x += 240) ctx.fillRect(x, DT + 8, 4, DB - DT - 8);
      // railing on top of the deck
      ctx.fillStyle = '#3a2a4a'; ctx.fillRect(0, DT - 34, W, 6); for (let x = 0; x < W; x += 26) ctx.fillRect(x, DT - 34, 4, 34);
      // hazard stripe band along the deck bottom
      ctx.save(); ctx.beginPath(); ctx.rect(0, DB - 24, W, 18); ctx.clip(); ctx.fillStyle = '#d8a83a'; ctx.fillRect(0, DB - 24, W, 18); ctx.fillStyle = '#2a1e30';
      for (let x = -40; x < W + 40; x += 44) { ctx.beginPath(); ctx.moveTo(x, DB - 6); ctx.lineTo(x + 22, DB - 6); ctx.lineTo(x + 40, DB - 24); ctx.lineTo(x + 18, DB - 24); ctx.fill(); }
      ctx.restore();
      // overhead green road sign on the deck (invented)
      const sign = (x, y, w, h, t1, t2) => {
        ctx.fillStyle = '#2a2a3a'; ctx.fillRect(x + 20, y + h, 6, 26); ctx.fillRect(x + w - 26, y + h, 6, 26);
        ctx.fillStyle = '#1f6a52'; ctx.fill(rrP(x, y, w, h, 8)); ctx.strokeStyle = '#d8e8d8'; ctx.lineWidth = 3; ctx.stroke(rrP(x + 6, y + 6, w - 12, h - 12, 5));
        htext(ctx, t1, x + w / 2, y + h * 0.48, { size: 26, fill: '#e8f0e0', align: 'center', weight: 800 });
        htext(ctx, t2, x + w / 2, y + h * 0.82, { size: 18, fill: '#bcd8c8', align: 'center', weight: 700 });
      };
      sign(380, 218, 260, 84, 'ROUTE 7  NORTH', 'HARBOR  2 KM');
      sign(1270, 218, 230, 84, 'EXIT 12', 'KESTREL AVE');
      // ---------- under the deck: shadowed street level with glowing shop signs ----------
      vgradFill(ctx, 0, DB + 76, W, HOR - DB - 76, ['#2c1c3c', '#3a2448', '#4a2e52']);
      // the far end of the underpass opens onto the sunset: a bright warm window right behind the fighters (back light)
      g = ctx.createLinearGradient(0, DB + 76, 0, HOR); g.addColorStop(0, '#d0607a'); g.addColorStop(0.55, '#ff9a66'); g.addColorStop(1, '#ffd08a');
      ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(600, DB + 76); ctx.lineTo(1330, DB + 76); ctx.lineTo(1330, HOR); ctx.lineTo(600, HOR); ctx.fill();
      fillP(ctx, ellP(980, HOR - 40, 60, 60), '#fff2cc');
      // far skyline at the end of the tunnel (hazy, warm)
      ctx.fillStyle = '#c0607a'; for (let x = 600; x < 1330; x += 34 + r() * 30) { const h = 30 + r() * 90; ctx.fillRect(x, HOR - 30 - h, 26 + r() * 30, h + 30); }
      ctx.fillStyle = '#a04a72'; for (let x = 600; x < 1330; x += 60 + r() * 40) { const h = 16 + r() * 40; ctx.fillRect(x, HOR - 14 - h, 50 + r() * 40, h + 14); }
      // the far street running to the sun
      ctx.fillStyle = '#7a3a62'; ctx.beginPath(); ctx.moveTo(940, HOR - 14); ctx.lineTo(1020, HOR - 14); ctx.lineTo(1330, HOR); ctx.lineTo(600, HOR); ctx.fill();
      // shop fronts on both sides under the deck
      for (let x = 0; x < W; x += 160) { if (x > 520 && x < 1320) continue; ctx.fillStyle = r() < 0.5 ? '#3e2850' : '#36224a'; ctx.fillRect(x, DB + 120, 156, HOR - DB - 120); ctx.fillStyle = r() < 0.6 ? rgba('#ffb060', 0.55) : rgba('#60c0d0', 0.4); ctx.fillRect(x + 18, HOR - 120, 120, 60); ctx.fillStyle = rgba('#20142a', 0.6); ctx.fillRect(x + 76, HOR - 120, 4, 60); }
      // bridge-pier shadows framing the bright window
      ctx.fillStyle = '#2a1a38'; ctx.fillRect(560, DB + 76, 44, HOR - DB - 76); ctx.fillRect(1326, DB + 76, 44, HOR - DB - 76);
      // neon box signs (soft glow, invented words)
      const neon = (x, y, w, h, col, txt, vert) => {
        const gg = ctx.createRadialGradient(x + w / 2, y + h / 2, 4, x + w / 2, y + h / 2, Math.max(w, h) * 1.1); gg.addColorStop(0, rgba(col, 0.45)); gg.addColorStop(1, rgba(col, 0));
        ctx.fillStyle = gg; ctx.fillRect(x - w, y - h, w * 3, h * 3);
        ctx.fillStyle = '#20142a'; ctx.fill(rrP(x, y, w, h, 6)); ctx.strokeStyle = col; ctx.lineWidth = 4; ctx.stroke(rrP(x + 4, y + 4, w - 8, h - 8, 4));
        if (vert) { [...txt].forEach((ch, i) => htext(ctx, ch, x + w / 2, y + 40 + i * 38, { size: 32, fill: mix(col, '#ffffff', 0.55), align: 'center', weight: 900 })); }
        else htext(ctx, txt, x + w / 2, y + h / 2 + 11, { size: 30, fill: mix(col, '#ffffff', 0.55), align: 'center', weight: 900 });
      };
      neon(230, 476, 60, 196, '#ff4a8a', 'NOODL', true);
      neon(340, 520, 190, 56, '#40e0ff', 'OPEN 24H');
      neon(1340+40, 600, 130, 50, '#ffb040', 'GAR 88');
      neon(1530, 476, 60, 196, '#9a6aff', 'ARCAD', true);
      // ---------- pillars ----------
      const pillar = (x, w) => {
        vgradFill(ctx, x, DB, w, HOR + 40 - DB, ['#5a4268', '#4a3658']);
        ctx.fillStyle = rgba('#ffb080', 0.28); ctx.fillRect(x, DB, 12, HOR + 40 - DB); // warm light on the sun side
        ctx.fillStyle = rgba('#1a0e24', 0.35); ctx.fillRect(x + w - 20, DB, 20, HOR + 40 - DB);
        // hazard stripes at the base
        ctx.save(); ctx.beginPath(); ctx.rect(x, HOR - 40, w, 70); ctx.clip(); ctx.fillStyle = '#d8a83a'; ctx.fillRect(x, HOR - 40, w, 70); ctx.fillStyle = '#2a1e30';
        for (let k = -80; k < w + 80; k += 40) { ctx.beginPath(); ctx.moveTo(x + k, HOR + 30); ctx.lineTo(x + k + 20, HOR + 30); ctx.lineTo(x + k + 90, HOR - 40); ctx.lineTo(x + k + 70, HOR - 40); ctx.fill(); }
        ctx.restore();
        // a torn poster and cracks
        ctx.fillStyle = '#c8b090'; ctx.fillRect(x + 22, 520, w - 50, 80); ctx.fillStyle = '#a03a4a'; ctx.fillRect(x + 28, 528, w - 62, 26);
        htext(ctx, 'FIGHT NITE', x + w / 2 - 4, 548, { size: 16, fill: '#ffe8d0', align: 'center', weight: 900 });
        ctx.fillStyle = '#6a5a5a'; ctx.fillRect(x + 28, 562, w - 62, 4); ctx.fillRect(x + 28, 572, w - 80, 4);
        strokeP(ctx, polyP([[x + 30, DB + 20], [x + 44, DB + 60], [x + 38, DB + 90], [x + 52, DB + 120]], false), '#3a2848', 2);
      };
      pillar(40, 150); pillar(1730, 150);
      // ---------- sidewalk, curb, crowd, barriers ----------
      ctx.fillStyle = '#5a4462'; ctx.fillRect(0, HOR - 10, W, 40);
      ctx.fillStyle = '#7a5e78'; ctx.fillRect(0, HOR + 28, W, 8);
      // crowd silhouettes behind the barriers (cool and dim)
      for (let i = 0; i < 46; i++) {
        const x = 20 + i * 41 + r() * 16, h = 74 + r() * 30, y = HOR - 6, c = r() < 0.5 ? '#3a2648' : '#33213f';
        ctx.fillStyle = c; ctx.fill(rrP(x - 18, y - h + 30, 36, h, 14)); ctx.fill(ellP(x, y - h + 18, 15, 17));
        if (r() < 0.35) { ctx.save(); ctx.strokeStyle = c; ctx.lineWidth = 10; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(x + 12, y - h + 44); ctx.lineTo(x + 26, y - h - 10); ctx.stroke(); ctx.restore(); }
      }
      // jersey barriers with hazard stripes
      const barrier = (x, w) => {
        const y = HOR - 34;
        ctx.fillStyle = '#b8a8b8'; ctx.fill(polyP([[x, y + 70], [x + 10, y + 30], [x + 22, y], [x + w - 22, y], [x + w - 10, y + 30], [x + w, y + 70]]));
        ctx.save(); ctx.clip(polyP([[x, y + 70], [x + 10, y + 30], [x + 22, y], [x + w - 22, y], [x + w - 10, y + 30], [x + w, y + 70]]));
        ctx.fillStyle = '#c8473a'; ctx.fillRect(x, y + 14, w, 22); ctx.fillStyle = '#f2e6e0';
        for (let k = 0; k < w; k += 36) ctx.fillRect(x + k, y + 14, 18, 22);
        ctx.fillStyle = rgba('#2a1a36', 0.35); ctx.fillRect(x, y + 44, w, 30);
        ctx.restore();
      };
      for (let x = 260; x < 1720; x += 190) barrier(x, 180);
      // crates and a drum at the left (story props)
      const crate = (x, y, s) => {
        ctx.fillStyle = '#8a5a3a'; ctx.fillRect(x, y, s, s); ctx.fillStyle = '#6a422c'; ctx.fillRect(x + s - 14, y, 14, s); ctx.fillRect(x, y + s - 10, s, 10);
        ctx.strokeStyle = '#4a2c22'; ctx.lineWidth = 4; ctx.strokeRect(x + 2, y + 2, s - 4, s - 4); ctx.beginPath(); ctx.moveTo(x + 4, y + 4); ctx.lineTo(x + s - 4, y + s - 4); ctx.stroke();
        ctx.fillStyle = rgba('#ffc890', 0.35); ctx.fillRect(x, y, s, 6); ctx.fillRect(x, y, 6, s);
        ctx.fillStyle = '#3a2420'; for (let k = 18; k < s; k += 26) ctx.fillRect(x + 8, y + k, s - 26, 2);
      };
      crate(18, 640, 110); crate(124, 664, 86); crate(40, 548, 92);
      ctx.fillStyle = '#3a5a7a'; ctx.fill(rrP(1790, 628, 86, 130, 10)); ctx.fillStyle = '#2a405a'; ctx.fillRect(1850, 628, 26, 130); ctx.fillStyle = '#5a7a9a'; ctx.fillRect(1790, 660, 86, 6); ctx.fillRect(1790, 718, 86, 6);
      // traffic light on the right (red is on)
      ctx.fillStyle = '#2a2034'; ctx.fillRect(1640, 330, 14, HOR - 300);
      ctx.fill(rrP(1612, 330, 70, 180, 10));
      for (const [k, col, on] of [[0, '#ff4a3a', 1], [1, '#d8a030', 0], [2, '#40c070', 0]]) {
        const cy = 362 + k * 56;
        if (on) { const gg = ctx.createRadialGradient(1647, cy, 2, 1647, cy, 70); gg.addColorStop(0, rgba(col, 0.6)); gg.addColorStop(1, rgba(col, 0)); ctx.fillStyle = gg; ctx.fillRect(1570, cy - 70, 160, 140); }
        fillP(ctx, ellP(1647, cy, 20, 20), on ? '#ffd0b0' : mix(col, '#2a2034', 0.7)); if (on) { ctx.strokeStyle = col; ctx.lineWidth = 5; ctx.stroke(ellP(1647, cy, 18, 18)); }
      }
      // street lamp glow on the left, under the deck
      for (const lx of [420, 1030]) { const gg = ctx.createRadialGradient(lx, DB + 80, 4, lx, DB + 80, 260); gg.addColorStop(0, 'rgba(255,220,150,0.5)'); gg.addColorStop(1, 'rgba(255,200,140,0)'); ctx.fillStyle = gg; ctx.fillRect(lx - 260, DB + 70, 520, 330); ctx.fillStyle = '#fff2c8'; ctx.fillRect(lx - 30, DB + 74, 60, 8); }
      // ---------- the street (the fight floor) ----------
      const FL = HOR + 36;
      vgradFill(ctx, 0, FL, W, H - FL, ['#4e3a5a', '#3e2e4c', '#2a1e36']);
      // warm sunset sheen on the asphalt, cool far edge
      g = ctx.createRadialGradient(620, FL + 40, 10, 620, FL + 40, 700); g.addColorStop(0, 'rgba(255,160,110,0.35)'); g.addColorStop(1, 'rgba(255,140,110,0)'); ctx.fillStyle = g; ctx.fillRect(0, FL, W, H - FL);
      // lane markings in perspective
      ctx.fillStyle = rgba('#e8d8b0', 0.55);
      for (let k = 0; k < 7; k++) { const y0 = FL + 30 + k * k * 9 + k * 28, y1 = y0 + 14 + k * 5; const sx = t => VPX + (t - VPX); ctx.beginPath(); ctx.moveTo(VPX - 6 - k * 3, y0); ctx.lineTo(VPX + 6 + k * 3, y0); ctx.lineTo(VPX + 8 + k * 4, y1); ctx.lineTo(VPX - 8 - k * 4, y1); ctx.fill(); }
      ctx.strokeStyle = rgba('#e8d8b0', 0.35); ctx.lineWidth = 5;
      for (const s of [-1, 1]) { ctx.beginPath(); ctx.moveTo(VPX + s * 600, FL); ctx.lineTo(VPX + s * 1500, H); ctx.stroke(); }
      // cracks, a manhole and stains
      ctx.fillStyle = rgba('#20142a', 0.5); ctx.fill(ellP(1540, 1000, 120, 24)); ctx.strokeStyle = rgba('#7a6680', 0.5); ctx.lineWidth = 3; ctx.stroke(ellP(1540, 998, 112, 21));
      for (let i = 0; i < 14; i++) { const x = r() * W, y = FL + 30 + r() * (H - FL - 40); strokeP(ctx, polyP([[x, y], [x + 20 + r() * 30, y + r() * 10 - 5], [x + 50 + r() * 30, y + r() * 14 - 7]], false), rgba('#1e1428', 0.55), 2); }
      // puddle reflecting the sky
      ctx.fillStyle = rgba('#f0906a', 0.35); ctx.fill(ellP(330, 960, 150, 18)); ctx.fillStyle = rgba('#ffd0a0', 0.3); ctx.fill(ellP(300, 958, 70, 6));
      // ---------- haze over the stage so the fighters pop (lower contrast, a bit lighter and warmer) ----------
      ctx.fillStyle = rgba('#7a4a7a', 0.16); ctx.fillRect(0, 0, W, H);
      // ================= FIGHTERS =================
      const M = {
        skin: ['#f4b48c', '#c06a64', '#ffe2c6'], red: ['#ee2a3c', '#98184a', '#ff8e7c'], white: ['#f6f2ee', '#a8a2c8', '#ffffff'],
        tank: ['#2e2840', '#18131f', '#5a5078'], denim: ['#3d62c8', '#26307e', '#86aaf2'], boot: ['#4a3430', '#24181e', '#94685a'],
        hair: ['#2a2036', '#140e1c', '#6e5eb0'], yellow: ['#ffd23a', '#d0742a', '#fff6b4'],
        bskin: ['#d8906e', '#8e4a5a', '#ffcaa2'], navy: ['#2e2e66', '#16153a', '#6262b4'], gold: ['#f4b832', '#a65e2a', '#fff4a4'],
        crimson: ['#c81c42', '#6a0c32', '#ff6a78'], lining: ['#5e2c8e', '#33164e', '#8a5ac0'], silver: ['#eeeaf8', '#9890ca', '#ffffff'],
      };
      const C = (x, path, m, o = {}) => cel3(x, path, M[m][0], M[m][1], o.nohi ? null : M[m][2], o);
      const T = (x, pts, w, col, prof) => taper(x, pts, w, col, prof);
      // ---------------- the boss: LORD OBRAN (huge, caped, recoiling from the hit) ----------------
      const drawBoss = (x) => {
        // cape (behind): crimson outside, purple lining, flaring up and back from the shock
        const capeOut = blobP([[1300, 438], [1380, 392], [1500, 370], [1610, 318], [1735, 280], [1712, 360], [1808, 448], [1760, 520], [1838, 622], [1770, 676], [1812, 790], [1712, 806], [1660, 884], [1590, 812], [1534, 720], [1480, 600]]);
        C(x, capeOut, 'crimson', { sd: [-26, -18], hd: [10, 8] });
        const capeIn = blobP([[1330, 452], [1430, 420], [1560, 400], [1660, 360], [1690, 420], [1640, 520], [1690, 620], [1630, 700], [1640, 790], [1580, 760], [1530, 660], [1480, 560]]);
        C(x, capeIn, 'lining', { sd: [-20, -10], nohi: true });
        for (const f of [[[1560, 420], [1600, 560], [1590, 700]], [[1650, 400], [1640, 520], [1700, 640], [1680, 760]], [[1720, 330], [1740, 460], [1780, 560]]]) T(x, f, 7);
        // back leg
        C(x, limbP([[1408, 676], [1482, 795], [1530, 900]], [[0, 52, 54], [0.45, 38, 36], [0.62, 42, 44], [1, 26, 26]]), 'navy');
        T(x, [[1450, 740], [1470, 790], [1500, 820]], 5, '#5a5aa8');
        C(x, blobP([[1500, 846], [1556, 842], [1580, 890], [1622, 914], [1624, 938], [1502, 938], [1494, 890]]), 'gold');
        T(x, [[1504, 872], [1560, 868]], 6);
        // back arm (flung back)
        C(x, limbP([[1500, 446], [1596, 508]], [[0, 40, 38], [0.4, 42, 40], [1, 29, 29]]), 'bskin');
        C(x, limbP([[1596, 508], [1668, 468]], [[0, 29, 29], [0.4, 31, 29], [1, 22, 22]]), 'bskin');
        C(x, polyP([[1622, 470], [1666, 450], [1684, 492], [1640, 514]]), 'gold');
        C(x, blobP([[1674, 446], [1708, 426], [1740, 436], [1744, 466], [1720, 488], [1686, 486]]), 'bskin', { sd: [-6, -6] }); T(x, [[1716, 434], [1724, 456]], 4); T(x, [[1730, 446], [1736, 468]], 4); T(x, [[1690, 452], [1712, 446]], 4);
        // torso: dark armoured coat leaning back, a deep V showing the chest
        const torso = blobP([[1300, 692], [1262, 640], [1238, 566], [1246, 500], [1290, 448], [1380, 418], [1462, 412], [1520, 444], [1500, 530], [1470, 610], [1440, 692]]);
        C(x, torso, 'navy', { sd: [-18, -14] });
        const chest = polyP([[1258, 478], [1318, 440], [1392, 428], [1360, 520], [1318, 600], [1300, 640], [1268, 630], [1244, 560]]);
        x.save(); x.clip(torso); C(x, chest, 'bskin', { sd: [-14, -12] }); x.restore();
        // pecs and abs (tapered ink)
        T(x, [[1262, 520], [1300, 528], [1350, 498]], 7); T(x, [[1300, 470], [1302, 530]], 4);
        T(x, [[1264, 560], [1300, 566]], 5); T(x, [[1270, 592], [1300, 596]], 5); T(x, [[1300, 540], [1300, 630]], 4);
        // gold trim along the V and the coat front
        strokeP(x, P(p => { p.moveTo(1258, 478); p.lineTo(1318, 440); p.lineTo(1392, 428); p.lineTo(1360, 520); p.lineTo(1318, 600); p.lineTo(1300, 644); }), INK, 13);
        strokeP(x, P(p => { p.moveTo(1258, 478); p.lineTo(1318, 440); p.lineTo(1392, 428); p.lineTo(1360, 520); p.lineTo(1318, 600); p.lineTo(1300, 644); }), M.gold[0], 7);
        T(x, [[1420, 470], [1440, 560], [1430, 650]], 5, '#5a5aa8');
        // belt with an invented emblem (a crowned ring)
        C(x, polyP([[1288, 660], [1446, 650], [1452, 704], [1290, 712]]), 'gold');
        C(x, polyP([[1350, 650], [1392, 646], [1408, 680], [1372, 714], [1336, 684]]), 'crimson');
        // front leg (toward P1, sliding back)
        C(x, limbP([[1332, 680], [1270, 795], [1234, 896]], [[0, 54, 52], [0.45, 38, 38], [0.62, 44, 42], [1, 26, 26]]), 'navy');
        T(x, [[1300, 740], [1280, 780]], 5, '#5a5aa8');
        C(x, blobP([[1206, 852], [1262, 850], [1268, 936], [1160, 936], [1150, 906], [1196, 892]]), 'gold');
        T(x, [[1206, 878], [1262, 876]], 6);
        // pauldrons: stacked angular gold plates with a spike
        const pauldron = (cx, cy, s) => {
          C(x, polyP([[cx - 20 * s, cy - 50], [cx - 2 * s, cy - 108], [cx + 18 * s, cy - 54]]), 'silver', { sd: [-6, -6] });
          C(x, polyP([[cx - 70 * s, cy + 8], [cx - 50 * s, cy - 40], [cx + 6 * s, cy - 62], [cx + 62 * s, cy - 40], [cx + 74 * s, cy + 10], [cx + 30 * s, cy - 6], [cx - 30 * s, cy - 4]]), 'gold', { sd: [-10, -10] });
          C(x, polyP([[cx - 66 * s, cy + 6], [cx - 30 * s, cy - 8], [cx + 30 * s, cy - 10], [cx + 72 * s, cy + 8], [cx + 62 * s, cy + 30], [cx + 20 * s, cy + 18], [cx - 24 * s, cy + 20], [cx - 60 * s, cy + 32]]), 'gold', { sd: [-8, -8] });
          C(x, polyP([[cx - 56 * s, cy + 30], [cx - 22 * s, cy + 18], [cx + 20 * s, cy + 16], [cx + 58 * s, cy + 28], [cx + 48 * s, cy + 48], [cx - 46 * s, cy + 52]]), 'gold', { sd: [-6, -6] });
          fillP(x, ellP(cx, cy - 26, 9, 9), M.crimson[0]); strokeP(x, ellP(cx, cy - 26, 9, 9), INK, 3);
        };
        pauldron(1500, 436, 0.88);
        // head thrown back: face to the upper left, mouth open, white mane flying back
        C(x, capP(1428, 424, 1446, 380, 36, 32), 'bskin', { nohi: true });
        const face = blobP([[1452, 300], [1416, 296], [1386, 312], [1372, 330], [1360, 334], [1366, 350], [1378, 362], [1376, 384], [1392, 398], [1420, 404], [1458, 392], [1480, 352], [1478, 318]]);
        C(x, face, 'bskin', { sd: [-12, -10] });
        const mane = polyP([[1388, 316], [1396, 290], [1430, 268], [1478, 250], [1540, 222], [1610, 200], [1576, 246], [1662, 250], [1596, 286], [1676, 322], [1590, 336], [1630, 384], [1544, 372], [1528, 420], [1478, 398], [1474, 360], [1464, 324], [1430, 306], [1404, 318]]);
        C(x, mane, 'silver', { sd: [-14, -12], hd: [6, 6] });
        for (const f of [[[1440, 286], [1520, 256], [1590, 220]], [[1476, 310], [1560, 290], [1640, 262]], [[1490, 340], [1560, 340], [1640, 324]], [[1500, 366], [1560, 372], [1610, 380]]]) T(x, f, 5, '#7a72aa');
        // beard and brow
        C(x, blobP([[1376, 384], [1392, 412], [1426, 424], [1452, 404], [1442, 390], [1412, 398], [1390, 386]]), 'silver', { nohi: true });
        T(x, [[1380, 322], [1404, 314], [1430, 322]], 9);
        // eye: white, no pupil (stunned)
        const eye = polyP([[1390, 332], [1414, 328], [1410, 340], [1394, 342]]); fillP(x, eye, '#ffffff'); strokeP(x, eye, INK, 3);
        T(x, [[1364, 340], [1356, 350], [1366, 354]], 4); // nose
        // open mouth (pain) + teeth
        const mouth = polyP([[1372, 362], [1398, 358], [1404, 384], [1384, 388], [1372, 376]]); fillP(x, mouth, '#5a1020'); fillP(x, polyP([[1374, 364], [1396, 360], [1397, 367], [1376, 370]]), '#ffffff'); strokeP(x, mouth, INK, 3.5);
        T(x, [[1450, 334], [1462, 348], [1456, 364]], 4); // ear
        // front arm flung up (open hand)
        C(x, limbP([[1292, 456], [1206, 378]], [[0, 42, 40], [0.4, 44, 40], [1, 30, 28]]), 'bskin');
        T(x, [[1270, 424], [1236, 398]], 5);
        C(x, limbP([[1206, 378], [1170, 292]], [[0, 30, 28], [0.4, 33, 30], [1, 22, 22]]), 'bskin');
        C(x, polyP([[1160, 342], [1218, 328], [1206, 288], [1160, 296]]), 'gold');
        const hand = blobP([[1154, 290], [1134, 252], [1144, 244], [1160, 270], [1158, 228], [1172, 226], [1176, 264], [1188, 232], [1202, 236], [1194, 272], [1214, 256], [1222, 268], [1198, 300], [1170, 306]]);
        C(x, hand, 'bskin', { sd: [-8, -8] });
        pauldron(1294, 450, 1);
        // spit drops flying from the face
        for (const [dx, dy, s] of [[-40, -6, 7], [-62, -20, 5], [-30, -30, 4], [-76, 6, 4]]) { const p = blobP([[1370 + dx, 368 + dy - s], [1370 + dx + s * 1.6, 368 + dy], [1370 + dx, 368 + dy + s], [1370 + dx - s, 368 + dy]]); fillP(x, p, '#dff6ff'); strokeP(x, p, INK, 2.5); }
      };
      // ---------------- P1: ROCCO VALE (street brawler, cropped jacket) mid special move ----------------
      const drawP1 = (x) => {
        // rear arm (behind the body): elbow driven back
        C(x, limbP([[808, 560], [736, 612]], [[0, 29, 27], [1, 24, 23]]), 'red');
        C(x, limbP([[736, 612], [796, 646]], [[0, 20, 20], [1, 17, 17]]), 'skin');
        C(x, blobP([[786, 628], [816, 626], [826, 650], [810, 668], [784, 664]]), 'white', { sd: [-6, -6] });
        // rear leg
        C(x, limbP([[766, 700], [690, 812], [612, 902]], [[0, 40, 40], [0.48, 27, 26], [0.66, 29, 28], [1, 18, 18]]), 'denim', { sd: [-14, -12] });
        T(x, [[730, 760], [712, 790], [690, 806]], 4);
        C(x, blobP([[592, 884], [632, 886], [668, 912], [680, 936], [588, 938], [580, 910]]), 'boot', { sd: [-8, -8] });
        fillP(x, rrP(584, 928, 98, 10, 4), '#efe8e0'); strokeP(x, rrP(584, 928, 98, 10, 4), INK, 3);
        // hips / jeans seat
        C(x, blobP([[740, 688], [838, 680], [854, 726], [800, 748], [746, 738]]), 'denim');
        // torso: black tank top, leaning into the punch
        const torso = blobP([[748, 700], [834, 694], [862, 640], [908, 590], [914, 556], [878, 528], [800, 536], [766, 600], [750, 660]]);
        C(x, torso, 'tank', { sd: [-12, -12] });
        T(x, [[808, 650], [836, 660], [858, 646]], 4, '#5a5078'); T(x, [[800, 676], [830, 680]], 4, '#5a5078');
        // belt
        C(x, polyP([[744, 684], [840, 676], [844, 700], [746, 708]]), 'boot', { nohi: true });
        fillP(x, rrP(790, 680, 22, 20, 3), M.yellow[0]); strokeP(x, rrP(790, 680, 22, 20, 3), INK, 3);
        // front leg (bent, driving forward)
        C(x, limbP([[816, 702], [926, 776], [924, 898]], [[0, 44, 42], [0.45, 31, 29], [0.62, 34, 31], [1, 19, 19]]), 'denim', { sd: [-14, -12] });
        T(x, [[860, 742], [900, 760], [920, 770]], 4); T(x, [[912, 820], [930, 850]], 4);
        C(x, blobP([[902, 880], [944, 882], [986, 908], [1000, 936], [898, 938], [892, 906]]), 'boot', { sd: [-8, -8] });
        fillP(x, rrP(894, 928, 110, 10, 4), '#efe8e0'); strokeP(x, rrP(894, 928, 110, 10, 4), INK, 3);
        // cropped jacket: red with white trim, short hem flapping back
        const jacket = blobP([[796, 534], [880, 522], [918, 552], [912, 590], [888, 604], [846, 604], [800, 618], [752, 634], [726, 612], [760, 600], [772, 566]]);
        C(x, jacket, 'red', { sd: [-14, -14] });
        // white hem band + front edge
        strokeP(x, P(p => { p.moveTo(890, 604); p.lineTo(846, 604); p.lineTo(800, 618); p.lineTo(752, 634); }), INK, 14);
        strokeP(x, P(p => { p.moveTo(890, 604); p.lineTo(846, 604); p.lineTo(800, 618); p.lineTo(752, 634); }), M.white[0], 8);
        strokeP(x, P(p => { p.moveTo(912, 562); p.lineTo(902, 590); p.lineTo(890, 604); }), M.white[0], 6);
        // folds
        T(x, [[806, 556], [800, 590], [780, 616]], 6); T(x, [[838, 552], [852, 584]], 5); T(x, [[760, 610], [740, 622]], 4);
        // back emblem patch (an invented star)
        C(x, polyP(star(790, 580, 15, 7, 5, -1.9)), 'yellow', { sd: [-3, -3], lw: 2.5 });
        // popped white collar
        C(x, blobP([[846, 520], [900, 512], [912, 540], [880, 548], [852, 544]]), 'white', { sd: [-6, -6] });
        // neck + head (shouting, fierce)
        C(x, capP(872, 540, 896, 506, 20, 18), 'skin', { nohi: true });
        // headband tails (white ribbons) flying back, behind the head
        for (const [pts, w] of [[[[866, 462], [826, 440], [784, 452], [744, 428], [700, 440], [666, 420]], 26], [[[866, 470], [828, 484], [790, 500], [752, 488], [716, 508], [684, 500]], 22]]) {
          const rib = taperP(pts, w, 'start'); C(x, rib, 'white', { sd: [-4, -6], hd: [3, 3] });
        }
        const face = blobP([[858, 470], [886, 440], [930, 446], [948, 468], [958, 486], [949, 497], [946, 514], [922, 524], [892, 516], [870, 500]]);
        C(x, face, 'skin', { sd: [-10, -10] });
        C(x, blobP([[884, 476], [898, 474], [900, 494], [886, 496]]), 'skin', { nohi: true });
        // eye (narrow, angry) + brow
        const eye = polyP([[920, 474], [942, 470], [938, 481], [922, 482]]); fillP(x, eye, '#ffffff'); fillP(x, ellP(934, 476, 3.5, 4.5), INK); strokeP(x, eye, INK, 3);
        T(x, [[908, 468], [928, 466], [950, 459]], 9);
        // shouting mouth
        const mouth = polyP([[930, 500], [952, 497], [946, 514], [932, 511]]); fillP(x, mouth, '#6a1426'); fillP(x, polyP([[931, 501], [951, 498], [950, 503], [932, 505]]), '#ffffff'); strokeP(x, mouth, INK, 3);
        T(x, [[952, 482], [956, 490], [950, 494]], 3);
        // spiky hair, swept back by the move
        const hair = polyP([[948, 456], [934, 424], [918, 436], [912, 396], [892, 426], [866, 394], [862, 430], [816, 410], [846, 450], [802, 456], [848, 472], [824, 498], [864, 488], [872, 504], [884, 480], [900, 468], [924, 462]]);
        C(x, hair, 'hair', { sd: [-10, -10], hd: [6, 6] });
        // white headband
        C(x, polyP([[948, 452], [944, 466], [868, 474], [864, 458]]), 'white', { sd: [-4, -4] });
        // punching arm (front): sleeve, rolled cuff, forearm, wrapped fist
        C(x, limbP([[906, 560], [1008, 552]], [[0, 34, 31], [0.4, 31, 29], [1, 25, 24]]), 'red', { sd: [-10, -12] });
        T(x, [[940, 574], [976, 578]], 5); T(x, [[930, 542], [960, 536]], 4);
        C(x, limbP([[1004, 552], [1096, 548]], [[0, 22, 22], [0.35, 25, 21], [1, 17, 17]]), 'skin', { sd: [-8, -10] });
        T(x, [[1030, 560], [1060, 560]], 3.5);
        C(x, rrP(994, 522, 26, 60, 8), 'white', { sd: [-5, -6] });
        C(x, rrP(1076, 530, 26, 38, 6), 'white', { sd: [-5, -6] });
        const fist = blobP([[1098, 522], [1150, 516], [1172, 530], [1176, 566], [1160, 580], [1104, 580], [1094, 552]]);
        C(x, fist, 'white', { sd: [-8, -8] });
        for (const k of [0, 1, 2]) T(x, [[1148 - k * 2, 534 + k * 14], [1170, 536 + k * 14]], 4);
        T(x, [[1104, 536], [1140, 532]], 4);
      };
      // ================= EFFECTS BEHIND THE FIGHTERS =================
      // super-move dim: darken the stage toward the edges so the hit is the brightest spot
      g = ctx.createRadialGradient(IX - 120, IY, 120, IX - 120, IY, 1250); g.addColorStop(0, 'rgba(30,10,50,0)'); g.addColorStop(1, 'rgba(24,8,44,0.5)');
      ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
      // radial speed lines from the impact
      for (let i = 0; i < 90; i++) {
        const a = r() * Math.PI * 2, r0 = 260 + r() * 160, r1 = 900 + r() * 700, wd = 0.004 + r() * 0.01;
        ctx.fillStyle = rgba(r() < 0.25 ? '#9af4ff' : '#ffffff', 0.06 + r() * 0.12);
        ctx.beginPath(); ctx.moveTo(IX + Math.cos(a) * r0, IY + Math.sin(a) * r0); ctx.lineTo(IX + Math.cos(a - wd) * r1, IY + Math.sin(a - wd) * r1); ctx.lineTo(IX + Math.cos(a + wd) * r1, IY + Math.sin(a + wd) * r1); ctx.fill();
      }
      // skid marks and dust behind the boss's sliding feet
      for (const [x0, y0] of [[1170, 934], [1520, 936]]) for (let k = 0; k < 3; k++) { ctx.fillStyle = rgba('#1a1028', 0.35); ctx.fill(rrP(x0 - 150 + k * 8, y0 - 2 + k * 5, 150, 4, 2)); }
      // the energy trail of the special move (TEMPEST DRIVE): magenta > cyan > white-hot core, thick at the fist
      const trail = [[640, 300], [700, 380], [790, 470], [900, 530], [1040, 550], [1190, 552]];
      const comet = t => Math.pow(t, 0.45) * (0.75 + 0.25 * Math.sin(t * Math.PI));
      ctx.save(); ctx.filter = 'blur(12px)'; taper(ctx, trail, 190, rgba('#ff3aa8', 0.5), comet); ctx.restore();
      taper(ctx, trail, 150, '#ff3aa8', comet);
      taper(ctx, trail.map(([a, b]) => [a + 14, b + 8]), 104, '#36e4ff', comet);
      taper(ctx, trail.map(([a, b]) => [a + 30, b + 14]), 46, '#ffffff', comet);
      // swirl ribbons in the trail
      for (const [off, col, w] of [[0, '#ffffff', 9], [2.1, '#b8f8ff', 7], [4.2, '#ff9ad8', 7]]) {
        const pts = dens(trail, 6).map(([a, b], i, arr) => { const t = i / (arr.length - 1); return [a + Math.sin(t * 16 + off) * 46 * (1 - t * 0.6) * 0.5, b + Math.cos(t * 16 + off) * 46 * (1 - t * 0.6)]; });
        taper(ctx, pts, w, col, 'end');
      }
      // contact shadows (cool) on the floor
      ctx.fillStyle = rgba('#140a20', 0.45); ctx.fill(ellP(800, 938, 240, 22)); ctx.fill(ellP(1400, 940, 290, 26));
      ctx.fillStyle = rgba('#140a20', 0.35); ctx.fill(ellP(800, 938, 150, 12)); ctx.fill(ellP(1400, 940, 200, 14));
      // ================= FIGHTERS ON SCREEN =================
      inked(ctx, drawBoss, { w: 4.5, bias: [3, 2.5], rim: [{ col: '#8ff6ff', dx: 8, dy: 1, at: [IX, IY, 620] }, { col: '#ffb070', dx: 5, dy: 5, a: 0.55 }] });
      // shockwave rings
      ctx.save(); ctx.translate(IX, IY); ctx.rotate(-0.25);
      for (const [rx, ry, lw, a] of [[250, 120, 10, 0.7], [330, 160, 6, 0.45], [420, 200, 3, 0.3]]) { ctx.strokeStyle = rgba('#e8fdff', a); ctx.lineWidth = lw; ctx.beginPath(); ctx.ellipse(0, 0, rx, ry, 0, -1.2, 2.6); ctx.stroke(); }
      ctx.restore();
      // white-hot impact star: inked cyan burst, white star, glowing core
      const burst = (n, r1, r2, jit, rot) => { const pts = []; for (let i = 0; i < n * 2; i++) { const a = rot + i * Math.PI / n, rr = (i % 2 ? r2 : r1) * (1 - jit / 2 + r() * jit); pts.push([IX + Math.cos(a) * rr * 1.15, IY + Math.sin(a) * rr]); } return polyP(pts); };
      ctx.save(); ctx.filter = 'blur(18px)'; fillP(ctx, ellP(IX, IY, 150, 125), rgba('#7ff0ff', 0.7)); ctx.restore();
      const b1 = burst(13, 170, 70, 0.5, 0.2); fillP(ctx, b1, '#3ad8ff'); strokeP(ctx, b1, INK, 6);
      const b2 = burst(11, 128, 54, 0.4, 0.5); fillP(ctx, b2, '#ff4ab8'); strokeP(ctx, b2, INK, 4);
      const b3 = burst(9, 100, 42, 0.35, 0.0); fillP(ctx, b3, '#ffffff');
      g = ctx.createRadialGradient(IX, IY, 0, IX, IY, 66); g.addColorStop(0, '#ffffff'); g.addColorStop(0.6, 'rgba(255,255,240,0.9)'); g.addColorStop(1, 'rgba(255,255,255,0)'); ctx.fillStyle = g; ctx.fillRect(IX - 100, IY - 100, 200, 200);
      // energy aura wrapping the forearm and fist (translucent so the fist still reads)
      ctx.save(); ctx.globalAlpha = 0.4; taper(ctx, [[960, 552], [1060, 548], [1150, 548], [1200, 552]], 120, '#36e4ff', t => Math.pow(t, 0.5)); ctx.globalAlpha = 0.35; taper(ctx, [[1000, 552], [1090, 548], [1200, 552]], 70, '#ffffff', t => Math.pow(t, 0.5)); ctx.restore();
      inked(ctx, drawP1, { w: 4.5, bias: [3, 2.5], rim: [{ col: '#ffb070', dx: 5, dy: 4, a: 0.75 }, { col: '#9af6ff', dx: -7, dy: 0, at: [IX - 60, IY, 360] }] });
      // ================= EFFECTS IN FRONT =================
      // lightning coiling round the punching arm
      for (const [ph, col] of [[0, '#ffffff'], [3, '#7ff0ff']]) {
        const pts = []; for (let t = 0; t <= 1.0001; t += 0.08) pts.push([920 + t * 250, 552 + Math.sin(t * 13 + ph) * 34 * (0.4 + t * 0.6) + (r() - 0.5) * 8]);
        taper(ctx, pts, 5, col, 'end');
      }
      g = ctx.createRadialGradient(IX - 20, IY, 0, IX - 20, IY, 60); g.addColorStop(0, 'rgba(255,255,255,0.95)'); g.addColorStop(1, 'rgba(255,255,255,0)'); ctx.fillStyle = g; ctx.fillRect(IX - 80, IY - 60, 120, 120);
      // spark streaks flying away (mostly along the force, to the right)
      for (let i = 0; i < 22; i++) {
        const a = (r() - 0.5) * Math.PI * 1.25, r0 = 110 + r() * 50, l = 50 + r() * 130;
        const p0 = [IX + Math.cos(a) * r0, IY + Math.sin(a) * r0], p1 = [IX + Math.cos(a) * (r0 + l), IY + Math.sin(a) * (r0 + l)];
        const col = ['#ffffff', '#9af6ff', '#ffe066', '#ff7ad0'][i % 4];
        taper(ctx, [p0, p1], 10 + r() * 8, INK, 'start'); taper(ctx, [p0, p1], 6 + r() * 4, col, 'start');
      }
      // energy sparks (little 4-point stars)
      for (let i = 0; i < 22; i++) { const a = r() * Math.PI * 2, d = 160 + r() * 260, s = 6 + r() * 12; const p = polyP(star(IX + Math.cos(a) * d * 1.2, IY + Math.sin(a) * d, s, s * 0.25, 4, 0)); fillP(ctx, p, r() < 0.5 ? '#ffffff' : '#9af6ff'); }
      // dust clouds kicked up by P1's front foot and the boss's feet (cel-shaded puffs with ink)
      const puff = (cx, cy, s, dir) => {
        const blobs = []; for (let k = 0; k < 9; k++) blobs.push([cx + dir * (r() * 120 - 20) * s, cy - r() * 46 * s, (16 + r() * 22) * s]);
        blobs.sort((a, b) => b[2] - a[2]);
        const cloud = P(p => { for (const [bx, by, br] of blobs) { p.moveTo(bx + br, by); p.ellipse(bx, by, br * 1.15, br, 0, 0, Math.PI * 2); } });
        ctx.save(); ctx.globalAlpha = 0.92; cel3(ctx, cloud, '#c8a8c0', '#8a6a92', '#f4e0e8', { sd: [-7 * dir, -7], hd: [4 * dir, 4], lw: 0 }); ctx.restore();
        strokeP(ctx, cloud, rgba('#120a18', 0.0), 1);
      };
      puff(1040, 920, 0.8, 1); puff(1130, 924, 1, -1); puff(1630, 926, 0.9, 1);
      // foreground speed lines at the screen edges (frame the action)
      for (let i = 0; i < 40; i++) {
        const a = r() * Math.PI * 2, r0 = 820 + r() * 300, r1 = r0 + 500, wd = 0.006 + r() * 0.01;
        const sx = Math.cos(a), sy = Math.sin(a);
        if (Math.abs(IX + sx * r0 - W / 2) < 760 && Math.abs(IY + sy * r0 - H / 2) < 380) continue;
        ctx.fillStyle = rgba('#ffffff', 0.18 + r() * 0.2);
        ctx.beginPath(); ctx.moveTo(IX + sx * r0, IY + sy * r0); ctx.lineTo(IX + Math.cos(a - wd) * r1, IY + Math.sin(a - wd) * r1); ctx.lineTo(IX + Math.cos(a + wd) * r1, IY + Math.sin(a + wd) * r1); ctx.fill();
      }
      // dark foreground corners (out-of-focus street edge) for depth
      ctx.fillStyle = rgba('#120a1c', 0.55); ctx.fill(blobP([[-40, 1000], [260, 1040], [420, 1100], [-40, 1100]])); ctx.fill(blobP([[1500, 1100], [1700, 1030], [1960, 990], [1960, 1100]]));
      // ================= ARCADE HUD =================
      const hudText = (str, x, y, o) => { // bold italic caps with a thick outline and a hard drop shadow
        const sh = o.shadow === undefined ? Math.max(3, o.size * 0.06) : o.shadow;
        if (sh) htext(ctx, str, x + sh, y + sh, { ...o, fill: '#0a0610', stroke: '#0a0610', lw: o.lw });
        htext(ctx, str, x, y, o);
      };
      const gradText = (str, x, y, size, stops, o = {}) => {
        ctx.save(); ctx.font = `italic 900 ${size}px "Inter", sans-serif`; ctx.textAlign = o.align || 'left'; ctx.textBaseline = 'alphabetic'; ctx.lineJoin = 'round';
        const sh = o.shadow || size * 0.07;
        ctx.lineWidth = o.lw || size * 0.16; ctx.strokeStyle = '#0a0610'; ctx.strokeText(str, x + sh, y + sh); ctx.fillStyle = '#0a0610'; ctx.fillText(str, x + sh, y + sh);
        ctx.strokeText(str, x, y);
        if (o.inner) { ctx.lineWidth = o.inner[1]; ctx.strokeStyle = o.inner[0]; ctx.strokeText(str, x, y); }
        const gg = ctx.createLinearGradient(0, y - size * 0.8, 0, y); stops.forEach((c, i) => gg.addColorStop(i / (stops.length - 1), c)); ctx.fillStyle = gg; ctx.fillText(str, x, y);
        ctx.restore();
      };
      const M0 = 28; // margin
      // portraits in angled frames (cut from the real fighter drawings, so they match)
      const portrait = (drawFn, sx, sy, sw, sh, fx, fy, flip, bg) => {
        const fw = 156, fh = 124, sk = 22;
        const frame = para(fx, fy, fw, fh, flip ? -sk : sk);
        ctx.save(); ctx.fillStyle = '#0a0610'; ctx.translate(5, 5); ctx.fill(frame); ctx.restore();
        ctx.save(); ctx.clip(frame);
        const gg = ctx.createLinearGradient(0, fy, 0, fy + fh); gg.addColorStop(0, bg[0]); gg.addColorStop(1, bg[1]); ctx.fillStyle = gg; ctx.fillRect(fx - 30, fy, fw + 60, fh);
        for (let k = 0; k < 8; k++) { ctx.fillStyle = rgba('#ffffff', 0.07); ctx.fillRect(fx - 30 + k * 30, fy, 12, fh); }
        const [Lc] = layer(); const lx = Lc.getContext('2d'); inked(lx, drawFn, { w: 3.5, bias: [2, 2] });
        if (flip) { ctx.translate(fx + fw / 2, 0); ctx.scale(-1, 1); ctx.translate(-(fx + fw / 2), 0); }
        ctx.drawImage(Lc, sx, sy, sw, sh, fx - 10, fy - 6, fw + 20, (fw + 20) * sh / sw);
        ctx.restore();
        ctx.lineJoin = 'round'; ctx.strokeStyle = '#0a0610'; ctx.lineWidth = 9; ctx.stroke(frame);
        ctx.strokeStyle = '#ffd860'; ctx.lineWidth = 4; ctx.stroke(frame);
      };
      portrait(drawP1, 832, 400, 170, 150, M0, M0, false, ['#ff5a4a', '#7a1030']);
      portrait(drawBoss, 1326, 240, 220, 194, W - M0 - 156, M0, false, ['#7a4ac8', '#2a1050']);
      // long angled health bars
      const bar = (x, y, w, h, fillPct, lagPct, right) => {
        const sk = right ? -16 : 16;
        const outer = para(x - 8, y - 8, w + 16, h + 16, sk);
        ctx.save(); ctx.translate(5, 5); fillP(ctx, outer, '#0a0610'); ctx.restore();
        let gg = ctx.createLinearGradient(0, y - 8, 0, y + h + 8); gg.addColorStop(0, '#f4f2ff'); gg.addColorStop(0.45, '#8a88a8'); gg.addColorStop(0.55, '#5a5878'); gg.addColorStop(1, '#c8c6e0');
        fillP(ctx, outer, gg); strokeP(ctx, outer, '#0a0610', 4);
        const inner = para(x, y, w, h, sk); fillP(ctx, inner, '#1e1430');
        ctx.save(); ctx.clip(inner);
        const fx0 = right ? x + w * (1 - fillPct) : x, fx1 = right ? x + w + 20 : x + w * fillPct;
        if (lagPct) { const lx0 = right ? x + w * (1 - fillPct - lagPct) : x + w * fillPct, lx1 = right ? fx0 : x + w * (fillPct + lagPct); ctx.fillStyle = '#e8203a'; ctx.fillRect(lx0, y, lx1 - lx0, h); ctx.fillStyle = '#ff7a7a'; ctx.fillRect(lx0, y, lx1 - lx0, 5); }
        gg = ctx.createLinearGradient(0, y, 0, y + h); gg.addColorStop(0, '#fff6a0'); gg.addColorStop(0.35, '#ffd426'); gg.addColorStop(1, '#ff8a10');
        ctx.fillStyle = gg; ctx.fillRect(Math.min(fx0, fx1) - 20, y, Math.abs(fx1 - fx0) + 20, h);
        ctx.fillStyle = rgba('#ffffff', 0.55); ctx.fillRect(Math.min(fx0, fx1) - 20, y + 4, Math.abs(fx1 - fx0) + 20, 5);
        ctx.fillStyle = rgba('#0a0610', 0.35); for (let k = 1; k < 20; k++) ctx.fillRect(x + k * w / 20 + (right ? -6 : 6), y, 3, h);
        ctx.restore();
        strokeP(ctx, inner, '#0a0610', 3);
      };
      const BY = 66, BH = 42;
      bar(214, BY, 610, BH, 0.74, 0, false);
      bar(W - 214 - 610, BY, 610, BH, 0.31, 0.2, true);
      // score line above the bars
      hudText('1P', 236, 50, { size: 26, italic: true, weight: 900, fill: '#ff5a5a', stroke: '#0a0610', lw: 6, shadow: 2 });
      hudText('0058400', 282, 50, { size: 26, italic: true, weight: 900, fill: '#ffffff', stroke: '#0a0610', lw: 6, shadow: 2 });
      hudText('HI 0120000', W - 236, 50, { size: 26, italic: true, weight: 900, fill: '#ffe26a', stroke: '#0a0610', lw: 6, shadow: 2, align: 'right' });
      // names + tags under the bars
      const tag = (str, x, y, col) => { const p = para(x, y - 26, 70, 32, 8); ctx.save(); ctx.translate(3, 3); fillP(ctx, p, '#0a0610'); ctx.restore(); fillP(ctx, p, col); strokeP(ctx, p, '#0a0610', 4); htext(ctx, str, x + 39, y - 2, { size: 22, italic: true, weight: 900, fill: '#ffffff', align: 'center' }); };
      tag('1P', 214, 156, '#e8203a');
      hudText('ROCCO', 298, 156, { size: 44, italic: true, weight: 900, fill: '#ffffff', stroke: '#0a0610', lw: 9, shadow: 4 });
      tag('COM', W - 214 - 78, 156, '#3a5ad8');
      hudText('OBRAN', W - 214 - 92, 156, { size: 44, italic: true, weight: 900, fill: '#ffffff', stroke: '#0a0610', lw: 9, shadow: 4, align: 'right' });
      // round wins (P1 has one)
      for (const [x, on] of [[848, 1], [882, 0], [1038, 0], [1072, 0]]) { const p = polyP([[x, 128], [x + 12, 116], [x + 24, 128], [x + 12, 140]]); fillP(ctx, p, on ? '#ffd426' : '#2a2040'); strokeP(ctx, p, '#0a0610', 4); }
      // the big chunky round timer
      const tf = polyP([[884, M0], [1036, M0], [1056, 64], [1030, 114], [890, 114], [864, 64]]);
      ctx.save(); ctx.translate(6, 6); fillP(ctx, tf, '#0a0610'); ctx.restore();
      let tg = ctx.createLinearGradient(0, M0, 0, 114); tg.addColorStop(0, '#3a2a60'); tg.addColorStop(1, '#140c24'); fillP(ctx, tf, tg);
      strokeP(ctx, tf, '#0a0610', 10); strokeP(ctx, tf, '#ffd860', 4);
      gradText('47', 960, 106, 92, ['#ffffff', '#ffe46a', '#ff8a10'], { align: 'center', lw: 14, shadow: 5 });
      // combo callout: big slanted "12 HIT!"
      ctx.save(); ctx.translate(70, 400); ctx.transform(1, -0.08, -0.12, 1, 0, 0);
      gradText('12', 0, 0, 190, ['#ffffff', '#ffe84a', '#ff9a1a', '#ff3a2a'], { lw: 26, shadow: 12, inner: ['#ffffff', 8] });
      gradText('HIT!', 236, -4, 104, ['#ffffff', '#9af6ff', '#2ab8ff'], { lw: 18, shadow: 9, inner: ['#ffffff', 5] });
      // move name banner under the combo
      const bn = para(-6, 26, 470, 50, 16); ctx.save(); ctx.translate(6, 6); fillP(ctx, bn, '#0a0610'); ctx.restore();
      const bg2 = ctx.createLinearGradient(-6, 0, 470, 0); bg2.addColorStop(0, '#ff3aa8'); bg2.addColorStop(1, '#6a2ad8'); fillP(ctx, bn, bg2); strokeP(ctx, bn, '#0a0610', 5);
      htext(ctx, 'SUPER  TEMPEST DRIVE', 222, 63, { size: 30, italic: true, weight: 900, fill: '#ffffff', align: 'center', stroke: '#0a0610', lw: 6 });
      hudText('COUNTER!', 10, 124, { size: 38, italic: true, weight: 900, fill: '#ff4a4a', stroke: '#0a0610', lw: 8, shadow: 4 });
      hudText('3,250 DMG', 236, 124, { size: 30, italic: true, weight: 900, fill: '#ffffff', stroke: '#0a0610', lw: 7, shadow: 3 });
      ctx.restore();
      // super / gear meters in the bottom corners
      const meter = (x, y, w, segs, filled, cols, label, lvl, right) => {
        const h = 34, sk = right ? -14 : 14;
        const out = para(x - 6, y - 6, w + 12, h + 12, sk); ctx.save(); ctx.translate(4, 4); fillP(ctx, out, '#0a0610'); ctx.restore();
        let gg = ctx.createLinearGradient(0, y - 6, 0, y + h + 6); gg.addColorStop(0, '#e8e6f8'); gg.addColorStop(0.5, '#6a6888'); gg.addColorStop(1, '#b8b6d0'); fillP(ctx, out, gg); strokeP(ctx, out, '#0a0610', 4);
        const inn = para(x, y, w, h, sk); fillP(ctx, inn, '#1a1028');
        ctx.save(); ctx.clip(inn);
        for (let k = 0; k < segs; k++) {
          const i = right ? segs - 1 - k : k, sx = x + i * w / segs;
          const on = k < Math.floor(filled), part = k === Math.floor(filled) ? filled % 1 : 0;
          if (on || part) { gg = ctx.createLinearGradient(0, y, 0, y + h); gg.addColorStop(0, cols[0]); gg.addColorStop(0.5, cols[1]); gg.addColorStop(1, cols[2]); ctx.fillStyle = gg; const ww = (w / segs) * (on ? 1 : part); ctx.fillRect(right ? sx + w / segs - ww : sx, y, ww + 14, h); ctx.fillStyle = rgba('#ffffff', 0.6); ctx.fillRect(right ? sx + w / segs - ww : sx, y + 4, ww + 14, 4); }
          ctx.fillStyle = '#0a0610'; ctx.fillRect(sx - 2 + (right ? 0 : 0), y, 5, h);
        }
        ctx.restore(); strokeP(ctx, inn, '#0a0610', 3);
        // level badge
        const bx = right ? x + w + 34 : x - 74, badge = polyP([[bx, y - 26], [bx + 46, y - 26], [bx + 62, y + 17], [bx + 46, y + 60], [bx, y + 60], [bx - 16, y + 17]]);
        ctx.save(); ctx.translate(4, 4); fillP(ctx, badge, '#0a0610'); ctx.restore();
        fillP(ctx, badge, '#2a1a48'); strokeP(ctx, badge, '#0a0610', 8); strokeP(ctx, badge, cols[1], 3);
        gradText(String(lvl), bx + 23, y + 40, 56, ['#ffffff', cols[0], cols[1]], { align: 'center', lw: 10, shadow: 3 });
        hudText(label, right ? x + w - 4 : x + 18, y - 14, { size: 26, italic: true, weight: 900, fill: '#ffffff', stroke: '#0a0610', lw: 7, shadow: 3, align: right ? 'right' : 'left' });
      };
      meter(120, 970, 520, 3, 2.6, ['#c8fbff', '#36e4ff', '#ff3aa8'], 'SUPER', 2, false);
      meter(W - 120 - 520, 970, 520, 3, 1.3, ['#fff2b0', '#ffb020', '#e8203a'], 'GEAR', 1, true);
      hudText('CREDIT 01', W - M0, 1056, { align: 'right', size: 22, italic: true, weight: 900, fill: '#ffffff', stroke: '#0a0610', lw: 5, shadow: 2 });
    },
  };
})();
