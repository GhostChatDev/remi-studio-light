// Style 23 — Painted HD action. 1920x1080. The world is painted: soft brush dabs, haze between the layers, light shafts
// from the moon, edges blurred a little more the further away they are. The characters are crisper and more saturated:
// soft cel shading (the shade edge is blurred, the silhouette is not), painted highlights, thin coloured outlines.
// Light: warm lantern on the front, cool moon rim on the back. Same scene as every style picture.
GENRES['23'] = {
  posterize: 8,
  draw(ctx) {
    const r = RNG(2323); let LAMP = [0, 0];
    const GP = [[0, 0.84], [0.15, 0.80], [0.40, 0.755], [0.58, 0.745], [0.78, 0.725], [0.92, 0.75], [1.0, 0.78]];
    const gyN = u => { for (let i = 0; i < GP.length - 1; i++) { const [a, ya] = GP[i], [b, yb] = GP[i + 1]; if (u <= b) { const t = (u - a) / (b - a); return ya + (yb - ya) * (1 - Math.cos(t * Math.PI)) / 2; } } return GP[GP.length - 1][1]; };
    const gy = x => gyN(x / W) * H;
    // ---------- painting helpers ----------
    const SKY = [[0, '#141a38'], [0.28, '#2a2b5c'], [0.5, '#5e3d74'], [0.63, '#b0607e'], [0.72, '#ec9a7a'], [1, '#f2b084']];
    const skyAt = y => { const t = Math.max(0, Math.min(1, y / H)); for (let i = 0; i < SKY.length - 1; i++) if (t <= SKY[i + 1][0]) return mix(SKY[i][1], SKY[i + 1][1], (t - SKY[i][0]) / (SKY[i + 1][0] - SKY[i][0])); return SKY[SKY.length - 1][1]; };
    const withBlur = (b, fn) => { ctx.save(); if (b) ctx.filter = `blur(${b}px)`; fn(); ctx.restore(); };
    // brush dabs: elongated soft ellipses
    const dabs = (clip, n, x0, y0, x1, y1, colFn, s0, s1, a0, a1, ang = -0.1, angJ = 0.5, flat = 0.32) => {
      ctx.save(); if (clip) ctx.clip(clip);
      for (let i = 0; i < n; i++) { const x = x0 + r() * (x1 - x0), y = y0 + r() * (y1 - y0), s = s0 + r() * (s1 - s0);
        ctx.globalAlpha = a0 + r() * (a1 - a0); ctx.fillStyle = colFn(x, y); ctx.beginPath(); ctx.ellipse(x, y, s, s * flat, ang + (r() - 0.5) * angJ, 0, 7); ctx.fill(); }
      ctx.restore();
    };
    // the part of a shape NOT covered by the same shape moved by (dx,dy): a crescent on the far side of the move
    const cres = (path, dx, dy, col, blur = 0, alpha = 1) => { ctx.save(); ctx.clip(path); if (blur) ctx.filter = `blur(${blur}px)`; ctx.globalAlpha = alpha;
      const q = new Path2D(); q.addPath(path, new DOMMatrix().translate(dx, dy)); q.rect(-4000, -4000, 12000, 12000); ctx.fillStyle = typeof col === 'function' ? col() : col; ctx.fill(q, 'evenodd'); ctx.restore(); };
    // a character part: base, soft cel shade away from the lantern, warm lantern edge, cool moon rim, thin coloured line
    const part = (path, c, o = {}) => {
      ctx.fillStyle = c.b; ctx.fill(path);
      const sd = o.sd ?? 14; cres(path, sd, -sd * 0.25, c.s, 3);
      if (c.d) cres(path, sd * 2.2, -sd * 0.4, c.d, 4, 0.8);
      if (o.warm !== 0) cres(path, -(o.warm ?? 7), o.wy ?? -3, () => { const [lx, ly] = LAMP, g = ctx.createRadialGradient(lx, ly, 10, lx, ly, 300); g.addColorStop(0, rgba(c.w || '#ffbe78', 1)); g.addColorStop(0.45, rgba(c.w || '#ffbe78', 0.75)); g.addColorStop(1, rgba(c.w || '#ffbe78', 0)); return g; }, 2, o.wa ?? 0.95);
      if (o.rim !== 0) cres(path, o.rim ?? 6, o.ry ?? 7, c.r || '#a4d8ff', 1.5, o.ra ?? 0.9);
      if (c.l && o.lw) { ctx.save(); ctx.lineJoin = 'round'; ctx.lineWidth = o.lw; ctx.strokeStyle = c.l; ctx.stroke(path); ctx.restore(); }
    };
    const stroke = (pts, col, lw, alpha = 1, blur = 0) => { ctx.save(); if (blur) ctx.filter = `blur(${blur}px)`; ctx.globalAlpha = alpha; ctx.strokeStyle = col; ctx.lineWidth = lw; ctx.lineCap = 'round'; ctx.lineJoin = 'round'; ctx.stroke(blobP(pts, false)); ctx.restore(); };

    // ---------- sky: gradient, cloud strokes, brush texture ----------
    vgradFill(ctx, 0, 0, W, H, SKY);
    withBlur(26, () => { for (let i = 0; i < 16; i++) { const y = 0.2 * H + r() * 0.42 * H, x = r() * W; ctx.globalAlpha = 0.22 + r() * 0.2; ctx.fillStyle = mix(skyAt(y), r() < 0.5 ? '#f4b08a' : '#3a3468', 0.35); ctx.beginPath(); ctx.ellipse(x, y, 180 + r() * 260, 16 + r() * 26, -0.06, 0, 7); ctx.fill(); } });
    dabs(null, 2600, -40, 0, W + 40, 0.74 * H, (x, y) => mix(skyAt(y + (r() - 0.5) * 80), r() < 0.5 ? '#f0a888' : '#2e2c60', 0.12), 10, 34, 0.12, 0.3, -0.12, 0.4);
    // stars: a few soft ones high up
    for (let i = 0; i < 40; i++) { const x = r() * W, y = r() * 0.36 * H, s = 0.8 + r() * 1.6; ctx.fillStyle = rgba('#fff2dc', 0.4 + r() * 0.5); ctx.beginPath(); ctx.arc(x, y, s, 0, 7); ctx.fill(); }
    // moon: big soft glow, painted disc
    const MX = 0.14 * W, MY = 0.18 * H;
    { ctx.save(); ctx.globalCompositeOperation = 'screen'; const g = ctx.createRadialGradient(MX, MY, 40, MX, MY, 420); g.addColorStop(0, 'rgba(255,236,206,0.55)'); g.addColorStop(0.25, 'rgba(240,200,190,0.18)'); g.addColorStop(1, 'rgba(240,200,190,0)'); ctx.fillStyle = g; ctx.fillRect(0, 0, 900, 700); ctx.restore(); }
    withBlur(1.2, () => { fillP(ctx, ellP(MX, MY, 62, 62), '#fff1d8'); });
    { const mp = ellP(MX, MY, 62, 62); cres(mp, -16, -14, '#e6cdb8', 8, 0.9); dabs(mp, 40, MX - 60, MY - 60, MX + 60, MY + 60, () => r() < 0.5 ? '#e8d2ba' : '#d8bca8', 4, 12, 0.3, 0.6, 0, 3, 0.8); }
    // light shafts from the moon through the haze
    ctx.save(); ctx.globalCompositeOperation = 'screen'; ctx.filter = 'blur(16px)';
    for (const [a, wd, al] of [[0.42, 0.035, 0.26], [0.58, 0.05, 0.22], [0.74, 0.03, 0.24], [0.9, 0.045, 0.17], [1.06, 0.03, 0.14]]) {
      const L = 1900, g = ctx.createLinearGradient(MX, MY, MX + Math.cos(a) * L * 0.8, MY + Math.sin(a) * L * 0.8);
      g.addColorStop(0, `rgba(255,226,196,${al})`); g.addColorStop(0.5, `rgba(255,210,190,${al * 0.5})`); g.addColorStop(1, 'rgba(255,210,190,0)');
      ctx.fillStyle = g; ctx.fill(polyP([[MX, MY], [MX + Math.cos(a - wd) * L, MY + Math.sin(a - wd) * L], [MX + Math.cos(a + wd) * L, MY + Math.sin(a + wd) * L]]));
    }
    ctx.restore();

    // ---------- distant hills: three hazy painted layers ----------
    const bandP = (base, a1, f1, p1, a2, f2) => { const pts = [[-40, H + 40]]; for (let x = -40; x <= W + 40; x += 30) pts.push([x, (base + a1 * Math.sin(x / W * f1 + p1) + a2 * Math.sin(x / W * f2)) * H]); pts.push([W + 40, H + 40]); return polyP(pts); };
    const ridge = (base, a1, f1, p1, a2, f2) => x => (base + a1 * Math.sin(x / W * f1 + p1) + a2 * Math.sin(x / W * f2)) * H;
    const haze = (y0, y1, col, a) => { const g = ctx.createLinearGradient(0, y0, 0, y1); g.addColorStop(0, rgba(col, 0)); g.addColorStop(0.5, rgba(col, a)); g.addColorStop(1, rgba(col, 0)); ctx.fillStyle = g; ctx.fillRect(0, y0, W, y1 - y0); };
    const layer = (args, col, lit, blur, treeCol, nTrees) => {
      const R2 = ridge(...args), p = bandP(...args);
      if (treeCol) withBlur(blur + 2.5, () => { for (let i = 0; i < nTrees; i++) { const x = r() * W, y = R2(x); fillP(ctx, blobP([[x - 22, y + 10], [x - 18, y - 30 - r() * 20], [x, y - 58 - r() * 30], [x + 18, y - 30 - r() * 20], [x + 22, y + 10]]), treeCol); } });
      withBlur(blur, () => fillP(ctx, p, col));
      dabs(p, 700, 0, R2(W / 2) - 80, W, R2(W / 2) + 140, (x, y) => (y - R2(x) < 26 ? lit : mix(col, '#1a1838', r() * 0.3)), 8, 26, 0.16, 0.34, -0.1, 0.5);
    };
    layer([0.60, 0.035, 7, 1, 0.015, 19], '#7a6292', '#a882a4', 4);
    haze(0.6 * H, 0.7 * H, '#f0a080', 0.35);
    layer([0.665, 0.035, 5, 2.5, 0.012, 23], '#544a82', '#80689c', 2.5, '#4c4480', 16);
    haze(0.66 * H, 0.74 * H, '#d88a84', 0.28);
    layer([0.715, 0.03, 4, 0.5, 0.01, 17], '#363c6a', '#5a5c8a', 1.5, '#30365e', 12);
    // warm haze glowing up behind the actors (the sky's last light + the lantern)
    { ctx.save(); ctx.globalCompositeOperation = 'screen'; const g = ctx.createRadialGradient(900, 0.72 * H, 20, 900, 0.72 * H, 620); g.addColorStop(0, 'rgba(255,170,120,0.32)'); g.addColorStop(0.5, 'rgba(220,120,120,0.12)'); g.addColorStop(1, 'rgba(220,120,120,0)'); ctx.fillStyle = g; ctx.beginPath(); ctx.ellipse(900, 0.72 * H, 900, 300, 0, 0, 7); ctx.fill(); ctx.restore(); }

    // ---------- the ruined tower: painted on its own canvas, then softened and hazed a touch ----------
    const TX = 0.78 * W - 100, TW = 200, TT = 0.2 * H, TB = gy(0.78 * W) + 16;
    const tc = document.createElement('canvas'); tc.width = W; tc.height = H; const t = tc.getContext('2d');
    {
      const save = ctx; // draw the tower with the same helpers by pointing them at the tower canvas
      const towerP = blobP([[TX - 8, TB], [TX + 2, TT + 60], [TX + 4, TT + 4], [TX + 44, TT - 2], [TX + 48, TT - 34], [TX + 80, TT - 30], [TX + 86, TT + 20], [TX + 108, TT + 52], [TX + 128, TT + 24], [TX + 154, TT + 86], [TX + 172, TT + 70], [TX + TW - 2, TT + 130], [TX + TW + 8, TB], [TX + 100, TB + 10]]);
      const g = t.createLinearGradient(TX, 0, TX + TW, 0); g.addColorStop(0, '#a29ab6'); g.addColorStop(0.3, '#837c9c'); g.addColorStop(0.65, '#5e5a7c'); g.addColorStop(1, '#423e5e');
      t.fillStyle = g; t.fill(towerP);
      t.save(); t.clip(towerP);
      // painted bricks: soft dark joints, lit top edges, a few odd stones
      for (let row = 0, y = TT - 40; y < TB; row++, y += 36) for (let x = TX - (row & 1 ? 36 : 0); x < TX + TW; x += 72) {
        const sh = (x - TX) / TW; t.globalAlpha = 0.5; t.strokeStyle = '#2e2a48'; t.lineWidth = 3.5; t.beginPath(); t.roundRect(x + 4 + r() * 3, y + 4, 64, 28, 8); t.stroke();
        t.globalAlpha = 0.35 * (1 - sh); t.strokeStyle = '#d2cae0'; t.lineWidth = 3; t.beginPath(); t.moveTo(x + 12, y + 8); t.lineTo(x + 58, y + 8); t.stroke();
        if (r() < 0.22) { t.globalAlpha = 0.3; t.fillStyle = r() < 0.5 ? '#3a3656' : '#9a92b0'; t.beginPath(); t.roundRect(x + 10, y + 10, 46, 16, 6); t.fill(); }
      }
      t.globalAlpha = 1;
      for (let i = 0; i < 900; i++) { const x = TX + r() * TW, y = TT - 40 + r() * (TB - TT + 40), s = 4 + r() * 12; t.globalAlpha = 0.12 + r() * 0.14; t.fillStyle = ['#b0a8c4', '#6a6488', '#3e3a5a', '#8a7a9a'][i % 4]; t.beginPath(); t.ellipse(x, y, s, s * 0.4, (r() - 0.5) * 0.6, 0, 7); t.fill(); }
      t.globalAlpha = 1;
      // window and door: dark arches, a faint cool light on their sills
      const arch = (cx, top, hw, bot) => P(p => { p.moveTo(cx - hw, bot); p.lineTo(cx - hw, top); p.arc(cx, top, hw, Math.PI, 0); p.lineTo(cx + hw, bot); p.closePath(); });
      t.fillStyle = '#211e38'; t.fill(arch(TX + 96, TT + 170, 22, TT + 236)); t.fill(arch(TX + 100, TB - 118, 32, TB + 4));
      t.fillStyle = 'rgba(190,180,220,0.5)'; t.fillRect(TX + 70, TT + 236, 52, 6);
      // cracks
      t.strokeStyle = '#2a2644'; t.lineWidth = 3; t.lineCap = 'round'; t.beginPath(); t.moveTo(TX + 150, TT + 270); t.lineTo(TX + 138, TT + 306); t.lineTo(TX + 152, TT + 336); t.lineTo(TX + 140, TT + 380); t.stroke();
      t.beginPath(); t.moveTo(TX + 30, TT + 120); t.lineTo(TX + 44, TT + 150); t.lineTo(TX + 36, TT + 176); t.stroke();
      // moon rim down the left edge (soft)
      t.restore();
      ctx = t;
      cres(towerP, 12, 8, '#d6cce8', 4, 0.75);
      // moss along the broken top and ivy on the shadow side
      { const mc = document.createElement('canvas'); mc.width = W; mc.height = H; const m = mc.getContext('2d'); ctx = m;
        dabs(null, 220, TX - 10, TT - 50, TX + TW + 10, TT + 150, () => ['#6e9a64', '#4a7a58', '#a4c47a', '#3a6250'][r() * 4 | 0], 5, 14, 0.55, 0.95, 0, 3, 0.6);
        m.globalCompositeOperation = 'destination-in'; m.fillStyle = '#000';
        m.fill(P(p => { for (const [x, y] of [[TX + 4, TT + 4], [TX + 24, TT + 1], [TX + 44, TT - 2], [TX + 48, TT - 34], [TX + 64, TT - 32], [TX + 80, TT - 30], [TX + 86, TT + 20], [TX + 97, TT + 36], [TX + 108, TT + 52], [TX + 128, TT + 24], [TX + 141, TT + 55], [TX + 154, TT + 86], [TX + 172, TT + 70], [TX + 185, TT + 100], [TX + TW - 2, TT + 130]]) { p.moveTo(x + 18, y + 8); p.ellipse(x, y + 8, 18, 12, 0, 0, 7); } }));
        ctx = t; t.drawImage(mc, 0, 0); }
      stroke([[TX + TW - 12, TT + 140], [TX + TW - 30, TT + 260], [TX + TW - 8, TT + 380], [TX + TW - 26, TB - 20]], '#2c4a40', 5);
      dabs(null, 70, TX + TW - 60, TT + 150, TX + TW, TB - 30, () => ['#3e6a50', '#5e8a5c', '#2c4a40'][r() * 3 | 0], 7, 13, 0.7, 1, 0, 3, 0.6);
      // haze over the whole tower (it stands further back than the actors)
      t.globalCompositeOperation = 'source-atop'; t.fillStyle = rgba('#b07090', 0.12); t.fillRect(0, 0, W, H); t.globalCompositeOperation = 'source-over';
      ctx = save;
    }
    withBlur(0.8, () => ctx.drawImage(tc, 0, 0));

    // ---------- main hill ----------
    const hillPts = []; for (let x = -20; x <= W + 20; x += 20) hillPts.push([x, gy(x)]);
    const hill = P(p => { p.moveTo(-20, H + 10); for (const [x, y] of hillPts) p.lineTo(x, y); p.lineTo(W + 20, H + 10); p.closePath(); });
    { const g = ctx.createLinearGradient(0, 0.72 * H, 0, H); g.addColorStop(0, '#3e6e5e'); g.addColorStop(0.35, '#2c544e'); g.addColorStop(1, '#162a38'); ctx.fillStyle = g; ctx.fill(hill); }
    dabs(hill, 2600, -20, 0.7 * H, W + 20, H, (x, y) => { const t2 = (y - gy(x)) / 260; return mix(['#5a8a6c', '#3a6a5a', '#2a5048', '#5e7e5e'][r() * 4 | 0], '#14263a', Math.max(0, Math.min(0.8, t2))); }, 8, 30, 0.18, 0.4, -0.05, 0.7);
    ctx.save(); ctx.clip(hill); stroke(hillPts.map(([x, y]) => [x, y + 5]), '#8cbc94', 9, 0.7, 2.5); ctx.restore();
    // grass strokes on the crest, denser near the actors
    for (let i = 0; i < 300; i++) { const x = r() * W, near = Math.abs(x - 900) < 420, y = gy(x) + 2 + r() * (near ? 60 : 24), hh = 10 + r() * 20;
      ctx.save(); ctx.globalAlpha = 0.45 + r() * 0.4; ctx.strokeStyle = ['#4e8468', '#2e5a4c', '#76a684', '#24443e'][r() * 4 | 0]; ctx.lineWidth = 3 + r() * 3; ctx.lineCap = 'round';
      ctx.beginPath(); ctx.moveTo(x, y); ctx.quadraticCurveTo(x + 3, y - hh * 0.6, x + 4 + r() * 8, y - hh); ctx.stroke(); ctx.restore(); }
    // flowers: soft dots
    for (let i = 0; i < 34; i++) { const x = r() * W, y = gy(x) + 20 + r() * 200; withBlur(1.5, () => fillP(ctx, ellP(x, y, 4, 3), rgba(['#ffd2a8', '#f0d8d0', '#f4a0b4'][i % 3], 0.5))); }
    // rubble and a tumbled block (painted, a little hazy)
    const rock = (x, y, s) => { const p = blobP([[x - 30 * s, y + 10 * s], [x - 24 * s, y - 16 * s], [x + 6 * s, y - 24 * s], [x + 30 * s, y - 6 * s], [x + 26 * s, y + 12 * s]]);
      withBlur(4, () => fillP(ctx, ellP(x + 18 * s, y + 10 * s, 44 * s, 9 * s), 'rgba(16,20,40,0.45)'));
      fillP(ctx, p, '#6e6a8a'); cres(p, 10 * s, -2, '#46425e', 3); cres(p, 6 * s, 6 * s, '#b8b0cc', 2, 0.8); dabs(p, 20, x - 30 * s, y - 24 * s, x + 30 * s, y + 12 * s, () => r() < 0.5 ? '#8a84a2' : '#3e3a56', 3, 8, 0.2, 0.4); };
    rock(TX - 46, TB - 6, 1); rock(TX - 96, TB + 10, 0.65); rock(TX + TW + 52, TB, 0.9); rock(TX + TW + 104, TB + 16, 0.6);
    { const bx = 0.65 * W, by = gy(0.65 * W) + 6; withBlur(5, () => fillP(ctx, ellP(bx + 34, by + 4, 84, 12), 'rgba(16,20,40,0.45)'));
      ctx.save(); ctx.translate(bx, by); ctx.rotate(-0.12); const p = rrP(-42, -56, 84, 58, 12); fillP(ctx, p, '#77729a'); cres(p, 16, -4, '#4a4664', 3); cres(p, 7, 7, '#c4bcd8', 2, 0.8); dabs(p, 24, -42, -56, 42, 2, () => r() < 0.5 ? '#9690b0' : '#3e3a58', 3, 9, 0.2, 0.4); ctx.restore(); }

    // ---------- lantern light on the ground, contact shadows ----------
    const OX = 0.40 * W, OY = gy(0.40 * W), S = 10;
    const U = (x, y) => [OX + x * S, OY + y * S];
    const B = pts => blobP(pts.map(([x, y]) => U(x, y)));
    const [LX, LY] = U(9.6, -12.4); LAMP = [LX, LY];
    ctx.save(); ctx.globalCompositeOperation = 'screen';
    { const g = ctx.createRadialGradient(LX, OY, 10, LX, OY, 420); g.addColorStop(0, 'rgba(255,196,110,0.55)'); g.addColorStop(0.5, 'rgba(255,170,100,0.16)'); g.addColorStop(1, 'rgba(255,170,100,0)'); ctx.fillStyle = g; ctx.beginPath(); ctx.ellipse(LX, OY + 6, 420, 100, 0, 0, 7); ctx.fill(); }
    ctx.restore();
    withBlur(7, () => { fillP(ctx, ellP(OX - 10, OY + 2, 120, 15), 'rgba(14,18,40,0.55)'); });
    const FXo = 1070, FYo = gy(1070);
    withBlur(6, () => { fillP(ctx, ellP(FXo + 10, FYo + 2, 120, 11), 'rgba(14,18,40,0.5)'); });

    // ---------- colours of the actors (more saturated than the world) ----------
    const CLOAK = { b: '#2c7cb6', s: '#1c4f86', d: '#163464', w: '#ffb878', r: '#9ad6ff', l: '#0e2850' };
    const PANTS = { b: '#2e3e66', s: '#1c2646', w: '#d0906a', r: '#7ab0e0', l: '#101830' };
    const BOOT = { b: '#8e5034', s: '#56301f', w: '#ffb070', r: '#c8b0d8', l: '#2a1210' };
    const SAT = { b: '#aa663a', s: '#683a22', w: '#ffc078', r: '#e8c4c0', l: '#3a1a10' };
    const SCARF = { b: '#ff6a30', s: '#c4362a', d: '#8a1e24', w: '#ffd08a', r: '#ffb4c4', l: '#5a1418' };
    const SKIN = { b: '#ffd2ae', s: '#e49a80', w: '#fff0d4', r: '#ffe4e4', l: '#7a3a34' };
    const BRASS = { b: '#e8a844', s: '#9c5e22', w: '#fff0a0', r: '#ffe0b0', l: '#4a2a10' };
    const FOX = { b: '#ff7a2c', s: '#c04620', d: '#8a2a18', w: '#ffd890', r: '#ffc4a8', l: '#5a1a12' };
    const CREAM = { b: '#fff2e0', s: '#d8bcb4', w: '#fff8e8', r: '#ffffff', l: '#7a5a50' };
    const SOCK = { b: '#3a2630', s: '#22141c', w: '#b07858', r: '#8a7aa0', l: '#140a10' };
    const hl = (pts, col, lw, a = 0.9) => stroke(pts.map(([x, y]) => U(x, y)), col, lw, a, 0.6);

    // each actor is painted on its own canvas, gets a brush texture, then ONE thin coloured outline around the silhouette
    const actor = (fn, lineCol, lw = 2.5) => {
      const c = document.createElement('canvas'); c.width = W; c.height = H; const save = ctx; ctx = c.getContext('2d'); fn();
      ctx.save(); ctx.globalCompositeOperation = 'source-atop';
      for (let i = 0; i < 900; i++) { const x = 560 + r() * 700, y = 420 + r() * 420, s = 3 + r() * 9; ctx.globalAlpha = 0.05 + r() * 0.07; ctx.fillStyle = r() < 0.5 ? '#ffffff' : '#000020'; ctx.beginPath(); ctx.ellipse(x, y, s, s * 0.35, -0.6 + (r() - 0.5) * 0.5, 0, 7); ctx.fill(); }
      { const g = ctx.createLinearGradient(0, 560, 0, 830); g.addColorStop(0, 'rgba(14,20,60,0)'); g.addColorStop(1, 'rgba(14,20,60,0.4)'); ctx.globalAlpha = 1; ctx.fillStyle = g; ctx.fillRect(0, 0, W, H); }
      ctx.restore(); ctx = save;
      const o = document.createElement('canvas'); o.width = W; o.height = H; const ox = o.getContext('2d');
      for (let a = 0; a < 8; a++) ox.drawImage(c, Math.cos(a * Math.PI / 4) * lw, Math.sin(a * Math.PI / 4) * lw);
      ox.globalCompositeOperation = 'source-in'; ox.fillStyle = lineCol; ox.fillRect(0, 0, W, H);
      ctx.drawImage(o, 0, 0); ctx.drawImage(c, 0, 0);
    };
    const edge = (path, col, lw = 2, a = 0.55) => { ctx.save(); ctx.globalAlpha = a; ctx.lineWidth = lw; ctx.strokeStyle = col; ctx.lineJoin = 'round'; ctx.stroke(path); ctx.restore(); };

    // ---------- the fox (trotting right, lantern light on its left side) ----------
    actor(() => {
      const F = (x, y) => [FXo + x * S, FYo + y * S], FB = pts => blobP(pts.map(([x, y]) => F(x, y)));
      const fo = { sd: -14, warm: -9, wy: -2, rim: 5, ry: 7 };
      const leg = (a, b, c2, d, far) => { const p = capP(...F(a, b), ...F(c2, d), 1.05 * S, 0.5 * S); part(p, far ? { ...FOX, b: '#c8521f', s: '#8a2e18' } : FOX, far ? { ...fo, warm: 0, rim: 0 } : fo);
        ctx.save(); ctx.clip(p); fillP(ctx, P(q => q.rect(F(-20, 0)[0], F(0, d - 2.2)[1], 400, 200)), far ? '#1e1218' : SOCK.b); cres(p, -4, 0, rgba('#b07858', far ? 0 : 0.7), 1); ctx.restore(); };
      leg(3.4, -5, 2.8, -0.2, 1); leg(-2.6, -5, -1.6, -0.2, 1);
      const tail = FB([[-5.4, -6.8], [-8.8, -10], [-13.4, -10.8], [-16.4, -8.6], [-14.2, -6], [-10, -4.6], [-6.4, -4.4]]);
      part(tail, FOX, fo);
      ctx.save(); ctx.clip(tail); withBlur(2, () => fillP(ctx, FB([[-12.4, -12], [-18, -11], [-18, -4], [-13, -4.6], [-13.8, -8]]), CREAM.b)); cres(tail, 6, 6, '#ffffff', 1.5, 0.7); ctx.restore();
      stroke([F(-7, -8.4), F(-10.6, -9.6), F(-13, -9.6)], '#ffc890', 4, 0.6, 1);
      const body = FB([[-6.6, -5.4], [-4, -8.2], [3, -8.6], [6.8, -7.4], [7.2, -3.8], [3, -2.6], [-4, -2.8]]);
      part(body, FOX, fo);
      stroke([F(-4.4, -7.8), F(0, -8.4), F(3.4, -8.2)], '#ffd29a', 4, 0.75, 0.8);
      const chest = FB([[5, -7.2], [7.8, -7.8], [8.6, -5], [7, -2.8], [5, -3.6]]);
      part(chest, CREAM, { ...fo, warm: 0 });
      leg(5.8, -5, 6.6, -0.2); leg(-4, -5, -5.4, -0.2);
      const ear1 = FB([[6.6, -10.6], [6.8, -14.6], [8.6, -11.6]]), ear2 = FB([[8.4, -11.4], [9.8, -14.8], [10.4, -10.8]]);
      part(ear1, FOX, fo); fillP(ctx, FB([[7.1, -11.2], [7.2, -13.4], [8.1, -11.6]]), '#3a1a20');
      const head = FB([[5.8, -9.6], [7, -11.8], [9.6, -12], [11, -10], [13.8, -8.8], [13.4, -7.8], [10, -7.2], [7, -7.4]]);
      part(head, FOX, fo); edge(head, FOX.d, 1.5, 0.5);
      const muzzle = FB([[9.4, -8.6], [13.6, -8.6], [13.2, -7.7], [10, -7.1], [8.6, -7.6]]);
      part(muzzle, CREAM, { ...fo, warm: 0, rim: 0 });
      part(ear2, FOX, fo); fillP(ctx, FB([[8.9, -11.4], [9.8, -13.8], [10, -11.2]]), '#3a1a20');
      fillP(ctx, ellP(...F(13.7, -8.7), 4, 3.4), '#1a0e12');
      fillP(ctx, ellP(...F(9.8, -10.1), 3.2, 4), '#1a0e12'); fillP(ctx, ellP(...F(9.9, -10.3), 1.2, 1.4), '#fff');
      stroke([F(7.2, -11.4), F(9, -11.8)], '#ffd29a', 3, 0.8, 0.6);
    }, '#3a1020', 2);

    // ---------- the wanderer: slimmer, action proportions, tattered cloak in the wind ----------
    actor(() => {
      // scarf tails behind
      const tails = B([[-2, -24.6], [-8, -25.8], [-14, -25.4], [-19.4, -23], [-15.4, -23.2], [-17.6, -21.2], [-12.4, -22.2], [-7, -22.4], [-2.4, -22]]);
      part(tails, SCARF, { rim: 5, ry: 6, warm: 0 });
      stroke([U(-6, -25), U(-11, -25.2), U(-15.6, -24.2)], '#ffb070', 3, 0.7, 0.8);
      // legs (two segments each) + boots
      part(capP(...U(-1, -13), ...U(-3.4, -7), 1.25 * S, 1.05 * S), PANTS, { warm: 0 }); part(capP(...U(-3.4, -7), ...U(-6, -1.6), 1.05 * S, 0.9 * S), PANTS, { warm: 0 });
      part(B([[-8.6, -0.1], [-8, -2.6], [-4.6, -2.8], [-3.6, -0.3]]), BOOT, { warm: 0 });
      part(capP(...U(1.4, -13), ...U(4.4, -7.4), 1.3 * S, 1.1 * S), PANTS); part(capP(...U(4.4, -7.4), ...U(5.8, -1.8), 1.1 * S, 0.95 * S), PANTS);
      part(B([[3.6, -0.1], [3.8, -2.8], [6.8, -3], [9, -1.5], [8.8, 0.1]]), BOOT);
      stroke([U(4.8, -2.6), U(7.2, -2.6)], '#ffc48a', 2.5, 0.8, 0.6);
      // cloak with a torn hem flaring back
      const cloak = B([[-3.4, -24.8], [3.2, -24.6], [5, -19.4], [5.8, -14], [5.2, -10], [3.6, -9.2], [2.4, -10.2], [0.6, -8.8], [-1.6, -10], [-3.6, -8.6], [-5.6, -10.2], [-8.4, -9], [-10.4, -11], [-13.6, -10.6], [-16.4, -11.8], [-13, -14.6], [-9.2, -18.6], [-5.8, -22.8]]);
      part(cloak, CLOAK, { sd: 18 });
      stroke([U(0.6, -21), U(1.6, -15.4), U(1.8, -10)], CLOAK.d, 4, 0.6, 1.2); stroke([U(-3, -19), U(-5.6, -14.6), U(-7.6, -10.6)], CLOAK.d, 4, 0.55, 1.2);
      stroke([U(-1.4, -22), U(-2.4, -16), U(-3.4, -10.4)], '#4aa0d8', 3, 0.45, 1.2);
      stroke([U(4.2, -18.6), U(5.2, -14), U(5, -10.6)], '#ffd29a', 4, 0.85, 0.8); stroke([U(-4.4, -23), U(-8, -18.4), U(-12.8, -12.6)], '#c2e6ff', 3.5, 0.75, 0.8);
      // satchel, strap, belt
      part(rrP(...U(-7.4, -17.4), 3.8 * S, 4 * S, 9), SAT, { warm: 0 }); fillP(ctx, rrP(...U(-7.4, -17.4), 3.8 * S, 1.4 * S, 7), '#c07a48'); fillP(ctx, ellP(...U(-5.5, -15.4), 3.6, 3.6), '#f0c060');
      stroke([U(3, -23.6), U(-1, -20.4), U(-4.6, -16.6)], '#4a2416', 6); stroke([U(3, -23.6), U(-1, -20.4), U(-4.6, -16.6)], '#9a5a34', 3);
      stroke([U(-4, -16.4), U(0.6, -16), U(5, -16.6)], '#3a1e16', 8); stroke([U(-4, -16.6), U(0.6, -16.2), U(5, -16.8)], '#7a4a30', 3.5); fillP(ctx, rrP(...U(1.2, -17), 12, 11, 3), '#f0c060');
      // hood: tip trailing back, head, face deeper in the hood
      const tip = B([[-2, -31.6], [-7, -34.4], [-12.4, -35.6], [-9.2, -31.6], [-3.6, -27.4]]);
      part(tip, CLOAK, { warm: 0 });
      const head = ellP(...U(1, -29.4), 4.8 * S, 4.8 * S);
      part(head, CLOAK, { sd: 14, warm: 5, wy: -6 });
      stroke([U(-2.8, -32.6), U(-0.6, -33.8), U(2, -34)], '#c4e8ff', 3.5, 0.8, 0.6);
      const face = ellP(...U(3.4, -29), 2.5 * S, 2.9 * S);
      part(face, SKIN, { sd: 9, warm: 5, wy: -5, rim: 0 });
      fillP(ctx, ellP(...U(1.6, -29.2), 1.1 * S, 2.6 * S), rgba('#163464', 0.55));
      fillP(ctx, ellP(...U(4.3, -29.6), 0.42 * S, 0.6 * S), '#1a1020'); fillP(ctx, ellP(...U(4.45, -29.85), 0.16 * S, 0.2 * S), '#fff');
      fillP(ctx, ellP(...U(3.8, -27.8), 0.7 * S, 0.36 * S), rgba('#ff8a8a', 0.5));
      stroke([U(3.6, -31), U(4.4, -31.2), U(5.2, -30.8)], '#5a2a24', 2.5);
      stroke([U(4.6, -27.1), U(5.2, -26.9)], '#7a3a34', 2.5);
      const brim = B([[-0.6, -32.6], [2.4, -34], [5.6, -32.8], [6.2, -31.2], [4.4, -32], [1.6, -31.8]]);
      part(brim, CLOAK, { sd: 6, warm: 0, rim: 4, ry: 6 });
      // scarf band
      const band = rrP(...U(-2.4, -25.6), 7.2 * S, 2.6 * S, 12);
      part(band, SCARF, { sd: 12 }); stroke([U(-1, -25.2), U(2, -25.4), U(4.2, -25)], '#ffc084', 3, 0.8, 0.6);
      // arm forward, hand
      const arm = capP(...U(2.2, -22.6), ...U(8.4, -18), 1.35 * S, 1.15 * S);
      part(arm, CLOAK, { sd: 9, warm: 5, wy: -7 }); edge(arm, CLOAK.d, 2, 0.6);
      part(ellP(...U(9.4, -17.4), 1.1 * S, 1.05 * S), SKIN, { sd: 6, rim: 0 });
      // lantern
      stroke([U(8.8, -16.6), U(9.6, -15.6), U(10.4, -16.6)], BRASS.l, 3.5);
      part(polyP([U(8, -15), U(8.7, -15.8), U(10.5, -15.8), U(11.2, -15)]), BRASS, { sd: 6, rim: 3, ry: 3, warm: 0 });
      const glass = rrP(...U(7.7, -15), 3.8 * S, 4.8 * S, 6);
      fillP(ctx, glass, '#ffe8a0'); withBlur(3, () => fillP(ctx, ellP(...U(9.6, -12.6), 1.4 * S, 2 * S), '#fffbe0'));
      fillP(ctx, P(p => { const [a, b] = U(9.6, -14.2); p.moveTo(a, b); p.quadraticCurveTo(a + 9, b + 13, a, b + 21); p.quadraticCurveTo(a - 9, b + 13, a, b); }), '#ff9638');
      fillP(ctx, ellP(...U(9.6, -12.1), 3.6, 5.4), '#fff6d0');
      strokeP(ctx, glass, BRASS.l, 2.5);
      for (const xx of [8.4, 10.8]) stroke([U(xx, -15), U(xx, -10.2)], BRASS.s, 3);
      part(rrP(...U(7.4, -10.4), 4.4 * S, 1 * S, 4), BRASS, { sd: 6, rim: 3, ry: 3, warm: 0 });
    }, '#101834', 2.5);

    // ---------- glow: lantern bloom, fireflies, floating motes ----------
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    { const g = ctx.createRadialGradient(LX, LY, 4, LX, LY, 300); g.addColorStop(0, 'rgba(255,214,130,0.6)'); g.addColorStop(0.15, 'rgba(255,170,90,0.26)'); g.addColorStop(0.5, 'rgba(255,140,80,0.07)'); g.addColorStop(1, 'rgba(255,140,80,0)'); ctx.fillStyle = g; ctx.fillRect(LX - 300, LY - 300, 600, 600); }
    for (const [x, y, s0] of [[480, 690, 1], [560, 600, 0.8], [1040, 640, 0.7], [1196, 660, 0.9], [380, 780, 1], [1250, 560, 0.7], [910, 520, 1], [1700, 640, 0.8], [1350, 700, 0.6], [300, 640, 0.7], [1820, 730, 0.9], [1160, 470, 0.6], [1520, 880, 1.1], [1720, 950, 1], [1270, 990, 1.2], [700, 470, 0.6]]) {
      const g = ctx.createRadialGradient(x, y, 0, x, y, 30 * s0); g.addColorStop(0, 'rgba(230,255,150,0.7)'); g.addColorStop(0.25, 'rgba(190,240,110,0.25)'); g.addColorStop(1, 'rgba(190,240,110,0)'); ctx.fillStyle = g; ctx.fillRect(x - 32 * s0, y - 32 * s0, 64 * s0, 64 * s0);
      fillP(ctx, ellP(x, y, 3.2 * s0, 3.2 * s0), '#f4ffc0');
    }
    for (let i = 0; i < 30; i++) { const a = r() * 7, d = 40 + r() * 200, x = LX + Math.cos(a) * d * 1.3, y = LY + Math.sin(a) * d * 0.7 - 30; fillP(ctx, ellP(x, y, 1.6 + r() * 1.6, 1.6 + r() * 1.6), rgba('#ffd08a', 0.25 + r() * 0.4)); }
    ctx.restore();

    // ---------- foreground: dark, out-of-focus grass framing the corners ----------
    withBlur(6, () => {
      const blade = (x, y, hh, lean, wd, col) => fillP(ctx, P(p => { p.moveTo(x - wd, y); p.quadraticCurveTo(x - wd * 0.3 + lean * 0.4, y - hh * 0.6, x + lean, y - hh); p.quadraticCurveTo(x + wd * 0.4 + lean * 0.4, y - hh * 0.55, x + wd, y); p.closePath(); }), col);
      for (let i = 0; i < 26; i++) { const x = 1580 + r() * 380; blade(x, H + 20, 140 + r() * 220, -60 + r() * 50, 12 + r() * 10, i % 3 ? '#0c1622' : '#142430'); }
      for (let i = 0; i < 14; i++) { const x = -20 + r() * 260; blade(x, H + 20, 60 + r() * 90, 10 + r() * 40, 9 + r() * 6, '#0e1a26'); }
    });
    // soft vignette
    { const g = ctx.createRadialGradient(W / 2, H * 0.55, H * 0.45, W / 2, H * 0.55, H * 1.1); g.addColorStop(0, 'rgba(10,10,30,0)'); g.addColorStop(1, 'rgba(10,10,30,0.45)'); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H); }

    // ---------- label card: dark glass panel, swatches as painted dabs ----------
    const cx0 = 32, cy0 = 902, ch = 146, label = '23 · Painted HD action';
    ctx.font = '800 36px "Inter"'; const cw = Math.max(560, ctx.measureText(label).width + 60);
    withBlur(10, () => fillP(ctx, rrP(cx0 + 6, cy0 + 10, cw, ch, 22), 'rgba(0,0,10,0.45)'));
    const card = rrP(cx0, cy0, cw, ch, 22);
    fillP(ctx, card, 'rgba(22,22,48,0.9)'); dabs(card, 120, cx0, cy0, cx0 + cw, cy0 + ch, () => r() < 0.5 ? '#2c2c5a' : '#1a1a3a', 10, 30, 0.2, 0.4);
    cres(card, 0, 3, rgba('#ffd09a', 0.5), 1); strokeP(ctx, card, rgba('#e8a868', 0.7), 2);
    htext(ctx, label, cx0 + 30, cy0 + 56, { size: 36, weight: 800, fill: '#fff2e0', stroke: 'rgba(0,0,0,0.35)', lw: 4 });
    [['#ec9a7a', '#f6c09a'], ['#544a82', '#80689c'], ['#3e6e5e', '#8cbc94'], ['#2c7cb6', '#9ad6ff'], ['#ff6a30', '#ffd08a'], ['#ffe8a0', '#fffbe0']].forEach(([c, l], i) => {
      const p = rrP(cx0 + 30 + i * 84, cy0 + 78, 68, 44, 12);
      fillP(ctx, p, c); cres(p, 8, -2, mix(c, '#101028', 0.35), 3); dabs(p, 8, cx0 + 30 + i * 84, cy0 + 78, cx0 + 98 + i * 84, cy0 + 122, () => l, 6, 14, 0.3, 0.6, -0.3, 0.3);
      cres(p, 5, 5, l, 1.5, 0.8); strokeP(ctx, p, mix(c, '#000', 0.5), 2);
    });
    this.info = 'HD painted';
  }
};
