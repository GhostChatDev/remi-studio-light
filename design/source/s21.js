// Style 21 — Retro-modern arcade HD ("arcade revival"). Hand-drawn HD characters with thick tapered black ink (heavier on
// the shadow side), bold cel shading (2 hard shadow tones + a sharp highlight), saturated colours and a dynamic pose;
// a painted, softer, lower-contrast world with no black ink. Label card styled like an arcade HUD panel. Same scene as every style.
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
    if (shade && o.s2) { ctx.fillStyle = o.s2; ctx.fill(path); ctx.save(); ctx.translate(sd[0] * 0.45, sd[1] * 0.45); ctx.fillStyle = shade; ctx.fill(path); ctx.restore(); }
    if (shade) { ctx.save(); ctx.translate(sd[0], sd[1]); ctx.fillStyle = base; ctx.fill(path); ctx.restore(); }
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

  GENRES['21'] = {
    posterize: 4,
    draw(ctx) {
      const r = RNG(2121);
      const GP = [[0, 0.83], [0.15, 0.795], [0.40, 0.765], [0.58, 0.752], [0.78, 0.73], [0.92, 0.755], [1.0, 0.785]];
      const gyN = u => { for (let i = 0; i < GP.length - 1; i++) { const [a, ya] = GP[i], [b, yb] = GP[i + 1]; if (u <= b) { const t = (u - a) / (b - a); return ya + (yb - ya) * (1 - Math.cos(t * Math.PI)) / 2; } } return GP[GP.length - 1][1]; };
      const gy = x => gyN(x / W) * H;
      const PAL = { sky0: '#1c1848', sky1: '#3c2470', sky2: '#a2307e', sky3: '#ff6a5a', sky4: '#ffb86a', grass: '#1f8a6a', grassS: '#14584e', grassD: '#0e3a3a', grassL: '#5ad08a', stone: '#a49ac8', stoneS: '#6a5e9a', stoneD: '#4a3e78' };
      // ================= SKY (painted, soft) =================
      vgradFill(ctx, 0, 0, W, H, [[0, PAL.sky0], [0.3, PAL.sky1], [0.55, PAL.sky2], [0.68, PAL.sky3], [0.76, PAL.sky4], [1, PAL.sky4]]);
      // stars (more near the top)
      for (let i = 0; i < 70; i++) { const x = r() * W, y = Math.pow(r(), 1.6) * 520, s = 1.5 + r() * 4; ctx.fillStyle = rgba('#fff2e0', 0.4 + r() * 0.6 * (1 - y / 600)); ctx.fill(polyP(star(x, y, s * 1.8, s * 0.35, 4, 0))); }
      // moon top-left: halo, cel-shaded disc
      const mx = 0.14 * W, my = 0.18 * H;
      let g = ctx.createRadialGradient(mx, my, 60, mx, my, 330); g.addColorStop(0, 'rgba(255,236,210,0.35)'); g.addColorStop(1, 'rgba(255,236,210,0)'); ctx.fillStyle = g; ctx.fillRect(mx - 330, my - 330, 660, 660);
      cel3(ctx, ellP(mx, my, 68, 68), '#fff3dc', '#e8c8b8', '#ffffff', { sd: [-16, -14], hd: [5, 5], lw: 0 });
      for (const [dx, dy, cr] of [[20, 16, 12], [-24, 22, 8], [12, -28, 7], [-20, -8, 5]]) fillP(ctx, ellP(mx + dx, my + dy, cr, cr * 0.9), rgba('#d8b4b0', 0.6));
      // painted clouds with lit undersides (warm from the set sun)
      const cloud = (x, y, w, h) => {
        const p = P(q => { for (let k = 0; k < 6; k++) { const cx = x + (k / 5) * w, cy = y - Math.sin(k / 5 * Math.PI) * h * 0.6, rr = h * (0.5 + 0.4 * Math.sin(k / 5 * Math.PI)); q.moveTo(cx + rr, cy); q.ellipse(cx, cy, rr * 1.4, rr, 0, 0, 7); } });
        ctx.save(); ctx.globalAlpha = 0.32; cel3(ctx, p, '#7a3a8a', '#55286e', '#ff9a7a', { sd: [0, -10], hd: [0, -8], lw: 0 }); ctx.restore();
      };
      cloud(420, 300, 300, 46); cloud(1080, 230, 380, 54); cloud(1500, 400, 260, 40); cloud(760, 480, 220, 30);
      // ================= DISTANT HILLS (three painted layers, lighter and cooler with distance) =================
      const band = (base, a1, f1, p1, a2, f2, c0, c1, trees) => {
        const yAt = x => (base + a1 * Math.sin(x / W * f1 + p1) + a2 * Math.sin(x / W * f2)) * H;
        if (trees) for (let i = 0; i < trees; i++) { const x = r() * W, y = yAt(x); const tp = P(q => { q.moveTo(x - 28, y + 10); q.ellipse(x, y - 26, 26 + r() * 10, 40 + r() * 14, 0, 0, 7); }); fillP(ctx, tp, c0); }
        const pts = [[0, H]]; for (let x = 0; x <= W; x += 16) pts.push([x, yAt(x)]); pts.push([W, H]);
        const gg = ctx.createLinearGradient(0, base * H - 40, 0, base * H + 160); gg.addColorStop(0, c0); gg.addColorStop(1, c1);
        fillP(ctx, polyP(pts), gg);
        // a lit crest line (sunset side)
        strokeP(ctx, polyP(pts.slice(1, -1), false), rgba('#ffb07a', 0.35), 3);
      };
      band(0.60, 0.03, 7, 1, 0.014, 19, '#b4588a', '#8a467e', 0);
      band(0.655, 0.035, 5, 2.5, 0.012, 23, '#7a3a7a', '#5e2e6e', 16);
      band(0.71, 0.03, 4, 0.5, 0.01, 17, '#43306a', '#33285a', 10);
      // atmospheric haze at the horizon
      g = ctx.createLinearGradient(0, 0.58 * H, 0, 0.74 * H); g.addColorStop(0, 'rgba(255,150,120,0.0)'); g.addColorStop(0.5, 'rgba(255,140,130,0.16)'); g.addColorStop(1, 'rgba(255,140,130,0)'); ctx.fillStyle = g; ctx.fillRect(0, 0.58 * H, W, 0.16 * H);
      // ================= MAIN HILL =================
      const hillPts = []; for (let x = -20; x <= W + 20; x += 16) hillPts.push([x, gy(x)]);
      const hill = P(p => { p.moveTo(-20, H + 10); for (const [x, y] of hillPts) p.lineTo(x, y); p.lineTo(W + 20, H + 10); p.closePath(); });
      g = ctx.createLinearGradient(0, 0.72 * H, 0, H); g.addColorStop(0, PAL.grass); g.addColorStop(1, PAL.grassD); fillP(ctx, hill, g);
      ctx.save(); ctx.clip(hill);
      // moonlit rim on the crest, painted grass strokes, darker patches
      strokeP(ctx, P(p => { hillPts.forEach(([x, y], i) => i ? p.lineTo(x, y + 5) : p.moveTo(x, y + 5)); }), PAL.grassL, 10);
      for (let i = 0; i < 18; i++) { const x = r() * W, y = gy(x) + 60 + r() * 260; fillP(ctx, ellP(x, y, 60 + r() * 90, 10 + r() * 8), rgba('#0e3a3a', 0.35)); }
      for (let i = 0; i < 260; i++) { const x = r() * W, y = gy(x) + 10 + Math.pow(r(), 1.4) * 300; const l = 8 + r() * 16; strokeP(ctx, P(q => { q.moveTo(x, y); q.quadraticCurveTo(x + 2, y - l * 0.6, x + (r() - 0.3) * 8, y - l); }), rgba(r() < 0.5 ? '#3aae7a' : '#155a4e', 0.7), 2.5); }
      ctx.restore();
      // ================= RUINED TOWER (painted: thin coloured lines, no black ink) =================
      const TL = '#3a2e66', TLW = 3;
      const tx = 0.78 * W - 95, tw = 190, tb = gy(0.78 * W) + 14, tt = 0.21 * H;
      const towerP = polyP([[tx - 6, tb], [tx + 4, tt + 30], [tx + 4, tt], [tx + 42, tt], [tx + 42, tt - 26], [tx + 76, tt - 26], [tx + 80, tt + 22], [tx + 104, tt + 52], [tx + 122, tt + 20], [tx + 150, tt + 80], [tx + 168, tt + 64], [tx + tw - 4, tt + 120], [tx + tw + 6, tb]]);
      fillP(ctx, towerP, PAL.stone);
      ctx.save(); ctx.clip(towerP);
      g = ctx.createLinearGradient(0, tt, 0, tb); g.addColorStop(0, 'rgba(255,255,255,0.08)'); g.addColorStop(1, 'rgba(40,20,80,0.25)'); ctx.fillStyle = g; ctx.fillRect(tx - 20, tt - 40, tw + 40, tb - tt + 60);
      fillP(ctx, polyP([[tx + 128, tt - 40], [tx + tw + 20, tt - 40], [tx + tw + 20, tb + 10], [tx + 138, tb + 10]]), PAL.stoneS);
      fillP(ctx, polyP([[tx + 168, tt - 40], [tx + tw + 20, tt - 40], [tx + tw + 20, tb + 10], [tx + 172, tb + 10]]), PAL.stoneD);
      // moon rim on the left edge
      fillP(ctx, polyP([[tx - 10, tt - 40], [tx + 12, tt - 40], [tx + 6, tb + 10], [tx - 12, tb + 10]]), '#d8d0f4');
      for (let row = 0, y = tt - 30; y < tb; row++, y += 44) for (let x = tx - (row & 1 ? 38 : 0); x < tx + tw; x += 76) {
        const bw = 66 + r() * 6;
        strokeP(ctx, rrP(x + 5, y + 5, bw, 33, 6), rgba(TL, 0.65), 2.5);
        if (r() < 0.35) fillP(ctx, rrP(x + 12, y + 10, 24, 6, 3), rgba('#e8e2ff', 0.5));
        if (r() < 0.12) strokeP(ctx, polyP([[x + 30, y + 8], [x + 38, y + 20], [x + 32, y + 34]], false), TL, 2);
      }
      ctx.restore();
      strokeP(ctx, towerP, TL, TLW);
      const win = P(p => { p.moveTo(tx + 70, tt + 220); p.lineTo(tx + 70, tt + 160); p.arc(tx + 95, tt + 160, 25, Math.PI, 0); p.lineTo(tx + 120, tt + 220); p.closePath(); });
      fillP(ctx, win, '#241a44'); strokeP(ctx, win, TL, TLW);
      const door = P(p => { p.moveTo(tx + 62, tb); p.lineTo(tx + 62, tb - 120); p.arc(tx + 95, tb - 120, 33, Math.PI, 0); p.lineTo(tx + 128, tb); p.closePath(); });
      fillP(ctx, door, '#241a44'); strokeP(ctx, door, TL, TLW);
      strokeP(ctx, polyP([[tx + 150, tt + 260], [tx + 136, tt + 300], [tx + 150, tt + 330], [tx + 138, tt + 370]], false), TL, 3.5);
      // ivy + moss
      strokeP(ctx, P(p => { p.moveTo(tx + tw - 10, tt + 140); p.bezierCurveTo(tx + tw - 40, tt + 260, tx + tw, tt + 380, tx + tw - 30, tb); }), '#155a4e', 5);
      for (let i = 0; i < 30; i++) { const y = tt + 150 + r() * (tb - tt - 170), x = tx + tw - 6 - r() * 40; fillP(ctx, ellP(x, y, 12, 7, r() * 3), i % 2 ? PAL.grass : PAL.grassL); }
      for (const [x1, y1, x2, y2] of [[tx + 4, tt, tx + 42, tt], [tx + 42, tt - 26, tx + 76, tt - 26], [tx + 80, tt + 22, tx + 104, tt + 52], [tx + 104, tt + 52, tx + 122, tt + 20], [tx + 150, tt + 80, tx + 168, tt + 64]]) {
        const n = Math.max(2, Math.round(Math.hypot(x2 - x1, y2 - y1) / 16));
        for (let k = 0; k <= n; k++) { const t = k / n; fillP(ctx, ellP(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t - 2, 10 + (k % 2) * 4, 6), k % 2 ? PAL.grassL : PAL.grass); }
      }
      // tower cast shadow (moon top-left -> falls right) + rubble
      fillP(ctx, P(p => { p.moveTo(tx + tw - 10, tb - 6); p.lineTo(tx + tw + 260, tb + 6); p.quadraticCurveTo(tx + tw + 290, tb + 26, tx + tw + 230, tb + 34); p.lineTo(tx - 10, tb + 22); p.quadraticCurveTo(tx - 30, tb + 8, tx, tb - 6); p.closePath(); }), 'rgba(14,20,50,0.35)');
      for (const [x, y, s] of [[tx - 50, tb - 4, 1], [tx - 100, tb + 12, 0.7], [tx + tw + 50, tb + 2, 0.9], [tx + tw + 100, tb + 18, 0.6]]) { const p = blobP([[x - 30 * s, y + 12 * s], [x - 26 * s, y - 14 * s], [x + 4 * s, y - 22 * s], [x + 30 * s, y - 6 * s], [x + 28 * s, y + 14 * s]]); cel3(ctx, p, PAL.stone, PAL.stoneS, '#e0d8ff', { sd: [-8, -8], hd: [4, 4], line: TL, lw: TLW }); }
      const bx = 0.65 * W, by = gy(0.65 * W) + 8; fillP(ctx, ellP(bx + 30, by + 2, 80, 12), 'rgba(14,20,50,0.35)'); ctx.save(); ctx.translate(bx, by); ctx.rotate(-0.12); cel3(ctx, rrP(-40, -54, 80, 56, 8), PAL.stone, PAL.stoneS, '#e0d8ff', { sd: [-12, -10], hd: [5, 5], line: TL, lw: TLW }); ctx.restore();
      // ================= LANTERN LIGHT ON THE GROUND (under the actors) =================
      const x0 = 0.40 * W, y0 = gy(0.40 * W), k = 1.05;
      const U = (x, y) => [x0 + x * k, y0 + y * k];
      const LX = U(110, -164)[0], LY = U(110, -164)[1];
      ctx.save(); ctx.globalCompositeOperation = 'screen';
      g = ctx.createRadialGradient(LX, y0, 10, LX, y0, 380); g.addColorStop(0, 'rgba(255,200,100,0.5)'); g.addColorStop(1, 'rgba(255,190,100,0)');
      ctx.fillStyle = g; ctx.beginPath(); ctx.ellipse(LX, y0 + 6, 380, 92, 0, 0, 7); ctx.fill();
      g = ctx.createRadialGradient(LX, LY, 10, LX, LY, 300); g.addColorStop(0, 'rgba(255,214,120,0.6)'); g.addColorStop(0.35, 'rgba(255,170,100,0.2)'); g.addColorStop(1, 'rgba(255,170,100,0)');
      ctx.fillStyle = g; ctx.fillRect(LX - 300, LY - 300, 600, 600);
      ctx.restore();
      // contact shadows (cool, falling away from the lantern)
      fillP(ctx, ellP(x0 - 20, y0 + 4, 130, 15), 'rgba(10,14,40,0.4)'); fillP(ctx, ellP(x0 - 20, y0 + 3, 70, 8), 'rgba(10,14,40,0.3)');
      const fx = 0.555 * W, fy = gy(0.555 * W);
      fillP(ctx, ellP(fx + 10, fy + 4, 110, 12), 'rgba(10,14,40,0.38)');
      // ================= CHARACTERS (thick tapered ink, 2 shadow tones + highlight) =================
      const M = {
        cloak: ['#ec3442', '#a81c4c', '#ff9480', '#6a1240'], tunic: ['#3048b0', '#1c2470', '#6a8af0', '#121446'],
        scarf: ['#ffcc3a', '#e0782a', '#fff4b0', '#a0402a'], boot: ['#7a4430', '#4a2428', '#b8785a', '#2a1420'],
        skin: ['#ffd2b2', '#e08a84', '#fff0e2', '#a85a6a'], brass: ['#f2aa3a', '#a85a2a', '#fff0a0', '#6a3020'],
        fox: ['#ff7a2a', '#cc4430', '#ffc490', '#8a2a3a'], cream: ['#fff4e6', '#d8bcc8', '#ffffff', '#9a7a9a'], dark: ['#3a2236', '#22121e', '#6a4a6a', '#140a12'],
      };
      const C = (x, path, m, o = {}) => cel3(x, path, M[m][0], M[m][1], o.nohi ? null : M[m][2], { s2: M[m][3], ...o });
      const T = (x, pts, w, col, prof) => taper(x, pts.map(([a, b]) => U(a, b)), w, col, prof);
      const B = pts => blobP(pts.map(([a, b]) => U(a, b)));
      const Pl = pts => polyP(pts.map(([a, b]) => U(a, b)));
      const L = (pts, prof) => limbP(pts.map(([a, b]) => U(a, b)), prof);
      const drawWanderer = (x) => {
        // scarf tail streaming back (behind)
        C(x, taperP([[-6, -234], [-54, -250], [-100, -238], [-146, -256], [-188, -244]].map(([a, b]) => U(a, b)), 34, t => 0.35 + 0.65 * Math.pow(1 - t, 0.6)), 'scarf', { sd: [-6, -8], hd: [3, 4] });
        // cloak back flaring in the wind
        const cb = B([[-14, -236], [-46, -206], [-92, -160], [-150, -120], [-124, -110], [-142, -86], [-92, -92], [-50, -100], [-6, -116]]);
        C(x, cb, 'cloak', { sd: [-16, -14] });
        T(x, [[-40, -196], [-80, -150], [-110, -118]], 6); T(x, [[-20, -170], [-50, -130], [-70, -104]], 5);
        // back arm swinging back
        C(x, L([[-6, -220], [-34, -184]], [[0, 15, 15], [1, 13, 13]]), 'tunic');
        C(x, L([[-34, -184], [-52, -160]], [[0, 12, 12], [1, 11, 11]]), 'tunic');
        C(x, ellP(...U(-56, -154), 12, 12), 'skin', { sd: [-4, -4] });
        // back leg + boot (heel up, pushing off)
        C(x, L([[-8, -130], [-38, -76], [-70, -22]], [[0, 18, 18], [0.5, 14, 14], [1, 12, 12]]), 'tunic', { sd: [-8, -8] });
        C(x, B([[-98, -12], [-90, -30], [-64, -34], [-50, -16], [-46, 0], [-94, 2]]), 'boot', { sd: [-6, -6] });
        // front leg + boot
        C(x, L([[14, -130], [52, -82], [56, -24]], [[0, 19, 19], [0.5, 15, 15], [1, 13, 13]]), 'tunic', { sd: [-8, -8] });
        T(x, [[40, -96], [54, -84]], 4);
        C(x, B([[38, -32], [66, -34], [78, -18], [100, -10], [100, 2], [38, 2]]), 'boot', { sd: [-6, -6] });
        fillP(x, rrP(...U(36, -4), 66 * k, 7, 3), '#3a1a20');
        // tunic body + belt
        C(x, B([[-22, -126], [28, -128], [36, -170], [36, -214], [14, -234], [-18, -228], [-28, -186]]), 'tunic', { sd: [-12, -10] });
        C(x, Pl([[-24, -138], [32, -140], [33, -126], [-24, -122]]), 'boot', { nohi: true });
        C(x, rrP(...U(0, -141), 14 * k, 17 * k, 3), 'brass', { lw: 2.5 });
        // short capelet over the shoulders
        const cap = B([[-24, -234], [30, -234], [48, -200], [22, -184], [-8, -174], [-38, -190]]);
        C(x, cap, 'cloak', { sd: [-10, -10] });
        T(x, [[8, -224], [12, -200], [8, -182]], 5); T(x, [[-16, -222], [-24, -196]], 4);
        strokeP(x, P(p => { const a = U(48, -200), b = U(22, -184), c = U(-8, -174), d = U(-38, -190); p.moveTo(...a); p.lineTo(...b); p.lineTo(...c); p.lineTo(...d); }), M.scarf[0], 5);
        // scarf wrap at the neck
        C(x, rrP(...U(-18, -246), 54 * k, 18 * k, 9), 'scarf', { sd: [-6, -6] });
        // hood with the pointed tip trailing back
        const tip = B([[-18, -298], [-60, -320], [-100, -326], [-76, -300], [-32, -266]]);
        C(x, tip, 'cloak', { sd: [-8, -10] });
        const hood = ellP(...U(12, -274), 43 * k, 42 * k);
        C(x, hood, 'cloak', { sd: [-12, -12] });
        T(x, [[-18, -300], [0, -312], [30, -310]], 5, M.cloak[2]); // hood brim shine
        // face opening
        const face = ellP(...U(36, -268), 25 * k, 28 * k);
        C(x, face, 'skin', { sd: [-7, -8], lw: 4 });
        // hair fringe peeking out
        C(x, B([[18, -294], [40, -298], [56, -286], [46, -282], [40, -288], [32, -280], [22, -286]]), 'dark', { sd: [-3, -4], lw: 2.5 });
        // big anime eye: dark lash line, teal iris, two catch-lights
        const eye = ellP(...U(46, -270), 6.5 * k, 9.5 * k);
        fillP(x, eye, '#1a2a4a'); fillP(x, ellP(...U(46, -267), 5 * k, 6 * k), '#2ab8c8');
        fillP(x, ellP(...U(44, -274), 2.6, 3.4), '#ffffff'); fillP(x, ellP(...U(48.5, -265), 1.5, 1.5), '#ffffff');
        T(x, [[36, -282], [46, -284], [56, -279]], 5); // lash
        T(x, [[38, -290], [48, -292], [56, -288]], 3.5); // brow
        fillP(x, ellP(...U(38, -256), 6, 3.6), rgba('#ff6a7a', 0.6)); // blush
        const mouth = P(p => { const a = U(50, -254), b = U(56, -251), c = U(58, -256); p.moveTo(...a); p.quadraticCurveTo(...b, ...c); p.closePath(); });
        fillP(x, mouth, '#8a2a3a'); strokeP(x, mouth, INK, 2.5);
        // front arm reaching forward with the lantern
        C(x, L([[24, -218], [66, -206]], [[0, 16, 16], [1, 13, 13]]), 'tunic', { sd: [-6, -8] });
        C(x, L([[64, -206], [100, -204]], [[0, 13, 13], [1, 11, 11]]), 'tunic', { sd: [-6, -8] });
        C(x, rrP(...U(54, -219), 14 * k, 27 * k, 5), 'cloak', { nohi: true }); // cuff
        // lantern: bail, cap, glowing glass, flame, base
        strokeP(x, P(p => { const [a, b] = U(110, -190); p.arc(a, b, 13, Math.PI, 0); }), INK, 4);
        const glass = rrP(...U(98, -184), 25 * k, 38 * k, 5);
        fillP(x, glass, '#ffe48a'); fillP(x, ellP(...U(110, -165), 8, 12), '#fffbe0');
        fillP(x, P(p => { const [a, b] = U(110, -178); p.moveTo(a, b); p.quadraticCurveTo(a + 9, b + 12, a, b + 20); p.quadraticCurveTo(a - 9, b + 12, a, b); }), '#ff9a2a');
        strokeP(x, glass, INK, 3.5);
        strokeP(x, P(p => { p.moveTo(...U(110, -184)); p.lineTo(...U(110, -146)); }), M.brass[1], 3);
        C(x, Pl([[94, -184], [126, -184], [120, -194], [100, -194]]), 'brass', { sd: [-3, -3], lw: 3 });
        C(x, rrP(...U(94, -148), 32 * k, 9 * k, 3), 'brass', { sd: [-3, -3], lw: 3 });
        C(x, ellP(...U(108, -204), 11, 10), 'skin', { sd: [-4, -4], lw: 3 });
      };
      // ---------- fox mid-bound ----------
      const fs = 0.88, FU = (x, y) => [fx + x * fs, fy + y * fs];
      const FB = pts => blobP(pts.map(([a, b]) => FU(a, b)));
      const FT = (x, pts, w, col) => taper(x, pts.map(([a, b]) => FU(a, b)), w, col);
      const FL = (pts, prof) => limbP(pts.map(([a, b]) => FU(a, b)), prof);
      const drawFox = (x) => {
        // far legs (darker)
        C(x, FL([[-40, -56], [-60, -32], [-90, -16]], [[0, 14, 14], [1, 8, 8]]), 'dark', { sd: [-4, -4] });
        C(x, FL([[36, -58], [64, -34], [88, -26]], [[0, 12, 12], [1, 8, 8]]), 'dark', { sd: [-4, -4] });
        // big fluffy tail streaming back with a white tip
        const tail = FB([[-50, -78], [-92, -110], [-140, -126], [-192, -120], [-180, -94], [-130, -80], [-84, -56]]);
        C(x, tail, 'fox', { sd: [-12, -12] });
        x.save(); x.clip(tail); C(x, FB([[-150, -132], [-206, -126], [-198, -84], [-156, -88], [-142, -110]]), 'cream', { sd: [-6, -6], lw: 3 }); x.restore();
        strokeP(x, tail, INK, 3.5);
        FT(x, [[-84, -92], [-122, -104], [-154, -108]], 4.5); FT(x, [[-100, -76], [-130, -84]], 3.5);
        // body
        const body = FB([[-58, -80], [-20, -94], [30, -92], [62, -78], [68, -52], [34, -38], [-20, -40], [-60, -50]]);
        C(x, body, 'fox', { sd: [-14, -12] });
        C(x, FB([[30, -60], [64, -64], [70, -46], [40, -38]]), 'cream', { sd: [-4, -4], lw: 3 });
        FT(x, [[-30, -60], [-10, -50]], 3.5);
        // near legs: front reaching forward, back pushing off
        C(x, FL([[48, -58], [82, -32], [106, -16]], [[0, 17, 16], [1, 9, 9]]), 'fox', { sd: [-5, -5] });
        C(x, FB([[100, -24], [118, -18], [120, -8], [100, -8]]), 'dark', { lw: 3 });
        C(x, FL([[-44, -60], [-70, -32], [-102, -12]], [[0, 21, 20], [0.5, 13, 13], [1, 9, 9]]), 'fox', { sd: [-6, -6] });
        C(x, FB([[-114, -18], [-98, -20], [-94, -6], [-114, -6]]), 'dark', { lw: 3 });
        // head with big ears
        C(x, FB([[60, -116], [64, -158], [88, -122]]), 'fox', { sd: [-4, -4] });
        C(x, FB([[67, -122], [68, -146], [80, -122]]), 'dark', { nohi: true, lw: 0 });
        const head = FB([[50, -100], [66, -124], [98, -122], [112, -108], [142, -96], [138, -82], [106, -74], [66, -76]]);
        C(x, head, 'fox', { sd: [-9, -9] });
        C(x, FB([[88, -120], [102, -160], [116, -112]]), 'fox', { sd: [-4, -4] });
        C(x, FB([[96, -120], [102, -146], [108, -116]]), 'dark', { nohi: true, lw: 0 });
        C(x, FB([[102, -94], [140, -92], [122, -78], [90, -76]]), 'cream', { sd: [-4, -4], lw: 3 });
        fillP(x, ellP(...FU(140, -94), 5, 4.5), INK);
        const fe = blobP([FU(96, -106), FU(108, -110), FU(110, -101), FU(98, -100)]); fillP(x, fe, '#1a1020'); fillP(x, ellP(...FU(103, -106), 1.8, 1.8), '#ffffff');
        FT(x, [[92, -112], [104, -116], [114, -112]], 4);
      };
      // a small cel-shaded dust puff kicked up by the fox's back foot
      { const blobs = [[-112, -8, 14], [-130, -14, 11], [-146, -6, 9], [-124, -2, 10]]; const cl = P(q => { for (const [bx, by, br] of blobs) { const [cx, cy] = FU(bx, by); q.moveTo(cx + br * 1.2, cy); q.ellipse(cx, cy, br * 1.2, br, 0, 0, 7); } }); ctx.save(); ctx.globalAlpha = 0.85; cel3(ctx, cl, '#b8a8c8', '#7a6a9a', '#f0e6f4', { sd: [6, -5], hd: [-3, 3], lw: 0 }); ctx.restore(); }
      inked(ctx, drawWanderer, { w: 4, bias: [2.6, 2.2], rim: [{ col: '#a8d8ff', dx: 4, dy: 5, a: 0.7 }, { col: '#ffd27a', dx: -7, dy: 1, at: [LX, LY, 320] }] });
      inked(ctx, drawFox, { w: 3.6, bias: [2.4, 2], rim: [{ col: '#a8d8ff', dx: 3, dy: 6, a: 0.8 }, { col: '#ffd27a', dx: 7, dy: 1, at: [LX, LY, 420] }] });
      // lantern glow over everything near it (screen) + a hot core
      ctx.save(); ctx.globalCompositeOperation = 'screen';
      g = ctx.createRadialGradient(LX, LY, 0, LX, LY, 90); g.addColorStop(0, 'rgba(255,240,180,0.85)'); g.addColorStop(0.3, 'rgba(255,200,110,0.35)'); g.addColorStop(1, 'rgba(255,180,100,0)'); ctx.fillStyle = g; ctx.fillRect(LX - 90, LY - 90, 180, 180);
      ctx.restore();
      // ================= FIREFLIES (glow + short coloured trails) =================
      for (let i = 0; i < 28; i++) {
        let x = r() * W, y = 0.42 * H + r() * 0.5 * H;
        if (Math.abs(x - 0.42 * W) < 180 && y < 0.8 * H && y > 0.45 * H) x += 380;
        if (x < 720 && y > 0.8 * H) continue; // keep the label card area calm
        const s = 0.7 + r() * 0.6;
        g = ctx.createRadialGradient(x, y, 0, x, y, 26 * s); g.addColorStop(0, 'rgba(220,255,140,0.7)'); g.addColorStop(1, 'rgba(200,255,120,0)'); ctx.fillStyle = g; ctx.fillRect(x - 30 * s, y - 30 * s, 60 * s, 60 * s);
        const a = r() * Math.PI * 2; taper(ctx, [[x, y], [x + Math.cos(a) * 26 * s, y + Math.sin(a) * 12 * s], [x + Math.cos(a) * 44 * s, y + Math.sin(a) * 26 * s]], 4 * s, rgba('#8affb0', 0.55), 'start');
        fillP(ctx, ellP(x, y, 4.5 * s, 4.5 * s), '#f4ffc0');
      }
      // ================= FOREGROUND (dark grass partly out of frame) =================
      const tuft = (x, y, s, col) => fillP(ctx, P(p => { p.moveTo(x - 30 * s, y); for (let i = 0; i < 7; i++) { const bx = x - 30 * s + i * 10 * s; p.quadraticCurveTo(bx + 2 * s, y - 40 * s, bx + (i - 3) * 6 * s, y - (60 + (i % 3) * 30) * s); p.quadraticCurveTo(bx + 8 * s, y - 30 * s, bx + 10 * s, y); } p.closePath(); }), col);
      for (const [x, s] of [[1720, 1.5], [1800, 1.9], [1880, 1.4], [1640, 1.1], [1960, 1.7], [760, 1.0], [860, 1.3]]) tuft(x, H + 10, s, '#08262a');
      for (const [x, s] of [[1760, 1.2], [1850, 1.0], [820, 0.8]]) tuft(x, H + 10, s, '#0e3a3a');
      // flowers on the slope (cel-shaded, small)
      for (let i = 0; i < 22; i++) { const x = r() * W, y = gy(x) + 30 + r() * 200; if (x < 720 && y > 870) continue; if (Math.abs(x - x0) < 140 && y < y0 + 30) continue; const c = ['#ffd06a', '#fff2e6', '#ff8ab0'][i % 3]; for (let q = 0; q < 5; q++) { const a = q * 1.256; fillP(ctx, ellP(x + Math.cos(a) * 6, y + Math.sin(a) * 6, 5, 5), c); } fillP(ctx, ellP(x, y, 4, 4), '#ff9a2a'); }
      // ================= LABEL CARD: an arcade HUD panel =================
      const lx0 = 32, ly0 = 896, lw0 = 660, lh0 = 152, sk = 26;
      const outer = para(lx0, ly0, lw0, lh0, sk);
      ctx.save(); ctx.translate(7, 7); fillP(ctx, outer, '#08040e'); ctx.restore();
      g = ctx.createLinearGradient(0, ly0, 0, ly0 + lh0); g.addColorStop(0, '#f4f2ff'); g.addColorStop(0.45, '#8a88a8'); g.addColorStop(0.55, '#5a5878'); g.addColorStop(1, '#c8c6e0');
      fillP(ctx, outer, g); strokeP(ctx, outer, '#08040e', 5);
      const inner = para(lx0 + 10, ly0 + 10, lw0 - 20, lh0 - 20, sk - 4);
      g = ctx.createLinearGradient(0, ly0, 0, ly0 + lh0); g.addColorStop(0, '#2e1c58'); g.addColorStop(1, '#120a26'); fillP(ctx, inner, g); strokeP(ctx, inner, '#08040e', 3);
      ctx.save(); ctx.clip(inner); for (let yy = ly0 + 12; yy < ly0 + lh0; yy += 4) { ctx.fillStyle = 'rgba(255,255,255,0.035)'; ctx.fillRect(lx0, yy, lw0 + 40, 2); } ctx.restore();
      const title = (str, x, y, size, fill) => { ctx.save(); ctx.font = `italic 900 ${size}px "Inter", sans-serif`; ctx.lineJoin = 'round'; ctx.lineWidth = 9; ctx.strokeStyle = '#08040e'; ctx.fillStyle = '#08040e'; ctx.strokeText(str, x + 3, y + 3); ctx.fillText(str, x + 3, y + 3); ctx.strokeText(str, x, y); ctx.fillStyle = fill; ctx.fillText(str, x, y); const w = ctx.measureText(str).width; ctx.restore(); return w; };
      let tx2 = lx0 + 48;
      const gg2 = ctx.createLinearGradient(0, ly0 + 30, 0, ly0 + 66); gg2.addColorStop(0, '#fff6a0'); gg2.addColorStop(1, '#ff8a10');
      tx2 += title('21', tx2, ly0 + 64, 40, gg2);
      tx2 += title(' · ', tx2, ly0 + 64, 40, '#ffffff');
      title('Retro-modern arcade HD', tx2, ly0 + 64, 40, '#ffffff');
      const SW = ['#3c2470', '#a2307e', '#1f8a6a', '#ec3442', '#ff7a2a', '#ffcc3a'];
      SW.forEach((c, i) => {
        const sx = lx0 + 40 + i * 98, sy = ly0 + 86, chip = para(sx, sy, 80, 40, 10);
        ctx.save(); ctx.translate(4, 4); fillP(ctx, chip, '#08040e'); ctx.restore();
        fillP(ctx, chip, c); ctx.save(); ctx.clip(chip); ctx.fillStyle = 'rgba(255,255,255,0.35)'; ctx.fillRect(sx, sy + 4, 100, 6); ctx.fillStyle = 'rgba(0,0,0,0.22)'; ctx.fillRect(sx, sy + 28, 100, 12); ctx.restore();
        strokeP(ctx, chip, '#08040e', 4);
      });
    },
  };
})();
