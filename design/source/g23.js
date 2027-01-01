// 23 Tile-matching puzzle — chibi / cute HD: round shapes, soft shading, thick soft outlines, little faces.
GENRES['23'] = {
  draw(ctx) {
    const r = RNG(2323);
    const INK = '#5a3a5e';
    // ---------- background: candy sky ----------
    vgradFill(ctx, 0, 0, W, H, ['#ffd3e6', '#f2d6ff', '#c9dcff']);
    const cloud = (x, y, s, a) => { ctx.fillStyle = `rgba(255,255,255,${a})`; for (const [dx, dy, rr] of [[0, 0, 60], [60, -24, 70], [130, 0, 56], [64, 20, 64]]) { ctx.beginPath(); ctx.arc(x + dx * s, y + dy * s, rr * s, 0, 7); ctx.fill(); } };
    cloud(80, 140, 1.2, 0.75); cloud(1500, 110, 1.0, 0.7); cloud(1660, 330, 0.7, 0.55); cloud(260, 980, 1.4, 0.6); cloud(1380, 1010, 1.2, 0.6);
    // rolling candy hills
    ctx.fillStyle = '#ffe4f0'; ctx.beginPath(); ctx.moveTo(0, H); for (let x = 0; x <= W; x += 40) ctx.lineTo(x, 820 + Math.sin(x * 0.004) * 60 + Math.sin(x * 0.013) * 20); ctx.lineTo(W, H); ctx.fill();
    // distant lollipop trees on the far hill (pale, low contrast: air in between)
    for (const [x, sc, c] of [[40, 0.8, '#f7c2dc'], [1440, 0.9, '#d9c8f6'], [1890, 0.7, '#f7c2dc'], [1530, 0.6, '#c8dcf8'], [560, 0.6, '#d9c8f6']]) {
      const hy = 820 + Math.sin(x * 0.004) * 60 + Math.sin(x * 0.013) * 20;
      fillP(ctx, rrP(x - 5 * sc, hy - 150 * sc, 10 * sc, 150 * sc, 4), '#fbe9f3');
      fillP(ctx, ellP(x, hy - 170 * sc, 58 * sc, 58 * sc), c);
      strokeP(ctx, P(p => { for (let a = 0; a < 7.5; a += 0.25) { const rr = 50 * sc * (1 - a / 8); p.lineTo(x + Math.cos(a) * rr, hy - 170 * sc + Math.sin(a) * rr); } }), 'rgba(255,255,255,0.6)', 6 * sc);
    }
    ctx.fillStyle = '#ffd0e4'; ctx.beginPath(); ctx.moveTo(0, H); for (let x = 0; x <= W; x += 40) ctx.lineTo(x, 900 + Math.sin(x * 0.006 + 2) * 40); ctx.lineTo(W, H); ctx.fill();
    // near hill: deeper, warmer pink, frames the bottom
    ctx.fillStyle = '#f7b4d2'; ctx.beginPath(); ctx.moveTo(0, H); for (let x = 0; x <= W; x += 40) ctx.lineTo(x, 1010 + Math.sin(x * 0.005 + 4) * 34); ctx.lineTo(W, H); ctx.fill();
    for (let x = 30; x < W; x += 90) { const yy = 1010 + Math.sin(x * 0.005 + 4) * 34; fillP(ctx, ellP(x, yy + 18, 16, 7), 'rgba(255,255,255,0.35)'); }
    // tiny background sparkles
    function sparkle(x, y, s, col = '#ffffff', a = 1) { ctx.save(); ctx.globalAlpha = a; ctx.fillStyle = col; ctx.beginPath(); ctx.moveTo(x, y - s); ctx.quadraticCurveTo(x + s * 0.18, y - s * 0.18, x + s, y); ctx.quadraticCurveTo(x + s * 0.18, y + s * 0.18, x, y + s); ctx.quadraticCurveTo(x - s * 0.18, y + s * 0.18, x - s, y); ctx.quadraticCurveTo(x - s * 0.18, y - s * 0.18, x, y - s); ctx.fill(); ctx.restore(); }
    for (let i = 0; i < 40; i++) sparkle(r() * W, r() * H, 6 + r() * 10, '#ffffff', 0.5 + r() * 0.4);

    // ---------- tiles ----------
    const K = [
      { n: 'heart', f: '#ff7aa8', l: '#ffd0e2', d: '#e44a84', o: '#b8336c' },
      { n: 'drop', f: '#5ab8ff', l: '#cdeeff', d: '#2f86e0', o: '#2466b0' },
      { n: 'star', f: '#ffd23f', l: '#fff4b8', d: '#f0a818', o: '#c27a10' },
      { n: 'clover', f: '#6ad879', l: '#d0f8c0', d: '#36a850', o: '#2a7e3e' },
      { n: 'hex', f: '#b48aff', l: '#e8d8ff', d: '#8050e0', o: '#6036b0' },
      { n: 'flower', f: '#ff9e52', l: '#ffdcb6', d: '#f06c22', o: '#bd4f16' },
    ];
    function shapeP(n, s) {
      if (n === 'heart') return P(p => { p.moveTo(0, 38 * s); p.bezierCurveTo(-56 * s, 2 * s, -44 * s, -44 * s, -18 * s, -42 * s); p.bezierCurveTo(-6 * s, -41 * s, 0, -32 * s, 0, -26 * s); p.bezierCurveTo(0, -32 * s, 6 * s, -41 * s, 18 * s, -42 * s); p.bezierCurveTo(44 * s, -44 * s, 56 * s, 2 * s, 0, 38 * s); p.closePath(); });
      if (n === 'drop') return P(p => { p.moveTo(0, -44 * s); p.bezierCurveTo(14 * s, -24 * s, 38 * s, -2 * s, 38 * s, 14 * s); p.arc(0, 12 * s, 38 * s, 0, Math.PI); p.bezierCurveTo(-38 * s, -2 * s, -14 * s, -24 * s, 0, -44 * s); p.closePath(); });
      if (n === 'star') return blobP(star(0, 4 * s, 46 * s, 24 * s, 5));
      if (n === 'clover') return P(p => { const pts = [[0, -46], [44, 0], [0, 46], [-44, 0]].map(([a, b]) => [a * s, b * s]); p.moveTo((pts[0][0] + pts[1][0]) / 2, (pts[0][1] + pts[1][1]) / 2); for (let i = 1; i <= 4; i++) { const a = pts[i % 4], b = pts[(i + 1) % 4]; p.arcTo(a[0], a[1], (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 16 * s); } p.closePath(); });
      if (n === 'hex') return P(p => { const pts = []; for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2 - Math.PI / 2; pts.push([Math.cos(a) * 42 * s, Math.sin(a) * 42 * s]); } p.moveTo((pts[0][0] + pts[1][0]) / 2, (pts[0][1] + pts[1][1]) / 2); for (let i = 1; i <= 6; i++) { const a = pts[i % 6], b = pts[(i + 1) % 6]; p.arcTo(a[0], a[1], (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 12 * s); } p.closePath(); });
      if (n === 'flower') { const pts = []; for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2, rr = i % 2 ? 34 : 44; pts.push([Math.cos(a) * rr * s, Math.sin(a) * rr * s]); } return blobP(pts); }
    }
    function face(s, happy, dy = 0) {
      const ey = (2 + dy) * s;
      if (happy) { for (const ex of [-13, 13]) strokeP(ctx, P(p => p.arc(ex * s, ey + 4 * s, 6 * s, Math.PI * 1.15, Math.PI * 1.85)), INK, 3.6 * s); }
      else for (const ex of [-13, 13]) { fillP(ctx, ellP(ex * s, ey, 4.6 * s, 6 * s), INK); fillP(ctx, ellP(ex * s - 1.4 * s, ey - 2.4 * s, 1.8 * s, 2 * s), '#ffffff'); }
      fillP(ctx, ellP(-22 * s, ey + 9 * s, 6 * s, 3.6 * s), 'rgba(255,90,140,0.45)'); fillP(ctx, ellP(22 * s, ey + 9 * s, 6 * s, 3.6 * s), 'rgba(255,90,140,0.45)');
      if (happy) fillP(ctx, P(p => { p.moveTo(-6 * s, ey + 8 * s); p.quadraticCurveTo(0, ey + 20 * s, 6 * s, ey + 8 * s); p.closePath(); }), '#c0305a');
      else strokeP(ctx, P(p => p.arc(0, ey + 6 * s, 4.5 * s, 0.2, Math.PI - 0.2)), INK, 3 * s);
    }
    function tile(k, x, y, s = 1, opt = {}) {
      const t = K[k];
      ctx.save(); ctx.translate(x, y); if (opt.rot) ctx.rotate(opt.rot);
      const path = shapeP(t.n, s);
      // soft drop shadow
      ctx.save(); ctx.translate(0, 6 * s); fillP(ctx, path, 'rgba(90,40,90,0.18)'); ctx.restore();
      const g = ctx.createRadialGradient(-14 * s, -18 * s, 4 * s, 0, 0, 56 * s); g.addColorStop(0, t.l); g.addColorStop(0.45, t.f); g.addColorStop(1, t.d);
      ctx.fillStyle = g; ctx.fill(path);
      ctx.save(); ctx.clip(path); const cres = new Path2D(); cres.addPath(path); cres.addPath(path, new DOMMatrix().translate(-6 * s, -7 * s)); ctx.fillStyle = 'rgba(255,255,255,0.42)'; ctx.fill(cres, 'evenodd'); ctx.restore();
      ctx.lineJoin = 'round'; ctx.lineWidth = 6 * s; ctx.strokeStyle = t.o; ctx.stroke(path);
      // shine
      fillP(ctx, ellP(-15 * s, -20 * s, 11 * s, 6.5 * s, -0.6), 'rgba(255,255,255,0.85)'); fillP(ctx, ellP(-3 * s, -27 * s, 3.4 * s, 3 * s), 'rgba(255,255,255,0.85)');
      if (opt.stripes) { ctx.save(); ctx.clip(path); for (let i = -3; i <= 3; i++) fillP(ctx, rrP(-60 * s, i * 16 * s - 3 * s, 120 * s, 6 * s, 3 * s), 'rgba(255,255,255,0.55)'); ctx.restore(); }
      face(s, opt.happy, t.n === 'drop' ? 10 : t.n === 'heart' ? -4 : 0);
      if (opt.glow) { ctx.globalCompositeOperation = 'lighter'; fillP(ctx, path, 'rgba(255,200,225,0.12)'); }
      ctx.restore();
    }

    // ---------- board ----------
    const N = 8, CS = 98, BX = 600, BY = 196;
    // board panel (soft, thick rounded)
    fillP(ctx, rrP(BX - 30, BY - 30 + 10, N * CS + 60, N * CS + 60, 50), 'rgba(140,80,150,0.22)');
    fillP(ctx, rrP(BX - 30, BY - 30, N * CS + 60, N * CS + 60, 50), '#fff7fb');
    strokeP(ctx, rrP(BX - 30, BY - 30, N * CS + 60, N * CS + 60, 50), '#e8a8cc', 10);
    strokeP(ctx, rrP(BX - 16, BY - 16, N * CS + 32, N * CS + 32, 38), '#ffe0ef', 5);
    fillP(ctx, rrP(BX + 40, BY - 24, N * CS - 80, 6, 3), 'rgba(255,255,255,0.9)');
    // grid build (no accidental 3s), with a match of 4 hearts on row 4
    const g = []; for (let y = 0; y < N; y++) { g.push([]); for (let x = 0; x < N; x++) g[y].push(-1); }
    for (let x = 2; x <= 5; x++) g[4][x] = 0;
    for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
      if (g[y][x] >= 0) continue;
      for (let tries = 0; tries < 40; tries++) {
        const k = (r() * 6) | 0; g[y][x] = k;
        const run = (dx, dy) => { let c = 1; for (const sg of [1, -1]) { let i = 1; while (true) { const xx = x + dx * i * sg, yy = y + dy * i * sg; if (xx < 0 || yy < 0 || xx >= N || yy >= N || g[yy][xx] !== k) break; c++; i++; } } return c; };
        if (run(1, 0) < 3 && run(0, 1) < 3) break;
      }
    }
    // jelly cells (goal) under some tiles + cell checker
    const jelly = new Set(['0,6', '1,6', '0,7', '1,7', '6,0', '7,0', '7,1', '6,7', '7,7', '7,6']);
    for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
      const cx = BX + x * CS, cy = BY + y * CS;
      fillP(ctx, rrP(cx + 4, cy + 4, CS - 8, CS - 8, 22), (x + y) & 1 ? '#fbe6f2' : '#f6dcef');
      ctx.save(); ctx.clip(rrP(cx + 4, cy + 4, CS - 8, CS - 8, 22)); strokeP(ctx, rrP(cx + 4, cy + 7, CS - 8, CS - 8, 22), 'rgba(170,90,150,0.16)', 5); ctx.restore();
      if (jelly.has(x + ',' + y)) { fillP(ctx, rrP(cx + 6, cy + 6, CS - 12, CS - 12, 22), 'rgba(120,210,255,0.45)'); strokeP(ctx, rrP(cx + 6, cy + 6, CS - 12, CS - 12, 22), 'rgba(80,160,230,0.7)', 4); fillP(ctx, ellP(cx + 26, cy + 22, 12, 6, -0.5), 'rgba(255,255,255,0.8)'); }
    }
    // the popping row: a soft glowing capsule behind the 4 hearts
    const py = BY + 4 * CS + CS / 2, px0 = BX + 2 * CS + CS / 2, px1 = BX + 5 * CS + CS / 2;
    const glow = ctx.createRadialGradient((px0 + px1) / 2, py, 20, (px0 + px1) / 2, py, 260); glow.addColorStop(0, 'rgba(255,255,255,0.8)'); glow.addColorStop(0.6, 'rgba(255,190,220,0.45)'); glow.addColorStop(1, 'rgba(255,190,220,0)');
    ctx.fillStyle = glow; ctx.fillRect(px0 - 200, py - 200, px1 - px0 + 400, 400);
    fillP(ctx, rrP(px0 - 58, py - 50, px1 - px0 + 116, 100, 50), 'rgba(255,240,248,0.85)');
    strokeP(ctx, rrP(px0 - 58, py - 50, px1 - px0 + 116, 100, 50), '#ff9cc4', 6);
    // tiles
    for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
      const cx = BX + x * CS + CS / 2, cy = BY + y * CS + CS / 2;
      if (y === 4 && x >= 2 && x <= 5) continue;
      const opt = {}; if (x === 6 && y === 2) opt.stripes = true;
      tile(g[y][x], cx, cy, 0.98, opt);
    }
    // soft veil over the rest of the board so the match is the brightest spot
    { const v = new Path2D(); v.addPath(rrP(BX - 4, BY - 4, N * CS + 8, N * CS + 8, 30)); v.addPath(rrP(px0 - 70, py - 64, px1 - px0 + 140, 128, 64)); ctx.fillStyle = 'rgba(120,60,130,0.08)'; ctx.fill(v, 'evenodd'); }
    // popping hearts: bigger, happy, tilted; ring bursts and sparkles
    for (let x = 2; x <= 5; x++) {
      const cx = BX + x * CS + CS / 2, k = x - 2;
      strokeP(ctx, ellP(cx, py, 54 + k * 2, 54 + k * 2), 'rgba(255,255,255,0.9)', 5);
      tile(0, cx, py - 10 - (k % 2) * 8, 1.18, { happy: true, glow: true, rot: (k - 1.5) * 0.12 });
    }
    for (let i = 0; i < 26; i++) {
      const a = r() * Math.PI * 2, d = 90 + r() * 200, x = (px0 + px1) / 2 + Math.cos(a) * d * 1.5, y = py + Math.sin(a) * d * 0.7;
      if (i % 3 === 0) { ctx.save(); ctx.translate(x, y); ctx.rotate(a); fillP(ctx, shapeP('heart', 0.22 + r() * 0.15), '#ff7aa8'); ctx.restore(); }
      else sparkle(x, y, 10 + r() * 16, i % 2 ? '#ffffff' : '#fff2a0');
    }
    sparkle(px0 - 40, py - 70, 34, '#ffffff'); sparkle(px1 + 50, py - 60, 28, '#fff2a0'); sparkle(px1 + 20, py + 70, 22, '#ffffff');
    // praise word + points
    const mcx = (px0 + px1) / 2, ry = py - 128;
    { // ribbon banner holding the praise word, sitting above the match
      const rib = [[mcx - 250, ry - 44], [mcx + 250, ry - 44], [mcx + 222, ry], [mcx + 250, ry + 44], [mcx - 250, ry + 44], [mcx - 222, ry]];
      for (const sg of [-1, 1]) { const tail = polyP([[mcx + sg * 230, ry - 20], [mcx + sg * 300, ry - 20], [mcx + sg * 278, ry + 10], [mcx + sg * 300, ry + 40], [mcx + sg * 230, ry + 40]]); fillP(ctx, tail, '#e0508a'); strokeP(ctx, tail, '#b8336c', 6); }
      ctx.save(); ctx.translate(0, 8); fillP(ctx, polyP(rib), 'rgba(140,60,120,0.25)'); ctx.restore();
      fillP(ctx, polyP(rib), '#ff8ab8'); fillP(ctx, rrP(mcx - 220, ry - 36, 440, 12, 6), 'rgba(255,255,255,0.45)'); strokeP(ctx, polyP(rib), '#d0508a', 7);
      htext(ctx, 'Sparkly!', mcx, ry + 26, { size: 70, weight: 900, fill: '#ffffff', stroke: '#c0407a', lw: 12, align: 'center', italic: true });
    }
    { // points pill under the match
      const ppx = mcx, ppy = py + 84;
      fillP(ctx, rrP(ppx - 92, ppy - 30 + 6, 184, 60, 30), 'rgba(140,60,120,0.25)');
      fillP(ctx, rrP(ppx - 92, ppy - 30, 184, 60, 30), '#fff8d8'); strokeP(ctx, rrP(ppx - 92, ppy - 30, 184, 60, 30), '#e0a020', 6);
      htext(ctx, '+240', ppx, ppy + 17, { size: 46, weight: 900, fill: '#e08a10', stroke: '#ffffff', lw: 6, align: 'center' });
    }

    // ---------- score bar above the board ----------
    const panel = (x, y, w, h, rad = 36, fill = '#ffffff', line = '#e8a8cc') => { fillP(ctx, rrP(x, y + 8, w, h, rad), 'rgba(140,80,150,0.2)'); fillP(ctx, rrP(x, y, w, h, rad), fill); strokeP(ctx, rrP(x, y, w, h, rad), line, 8); };
    panel(BX - 30, 40, N * CS + 60, 100, 50);
    htext(ctx, 'SCORE', BX + 10, 104, { size: 30, weight: 900, fill: '#c0508a' });
    htext(ctx, '12,480', BX + 130, 106, { size: 44, weight: 900, fill: INK });
    const sbx = BX + 330, sbw = 420;
    fillP(ctx, rrP(sbx, 76, sbw, 30, 15), '#f6dcef'); fillP(ctx, rrP(sbx, 76, sbw * 0.71, 30, 15), '#ff8ab8'); fillP(ctx, rrP(sbx + 8, 80, sbw * 0.71 - 16, 9, 5), 'rgba(255,255,255,0.6)');
    strokeP(ctx, rrP(sbx, 76, sbw, 30, 15), '#e070a8', 5);
    [[0.34, true], [0.66, true], [0.96, false]].forEach(([f, on]) => { const sx = sbx + sbw * f; fillP(ctx, blobP(star(sx, 90, 30, 14)), on ? '#ffd23f' : '#efe2ec'); strokeP(ctx, blobP(star(sx, 90, 30, 14)), on ? '#c27a10' : '#cdb6c8', 5); });

    // ---------- left panel: level, moves, goals ----------
    // level ribbon
    fillP(ctx, polyP([[60, 70], [520, 70], [490, 110], [520, 150], [60, 150], [90, 110]]), '#ff8ab8');
    strokeP(ctx, polyP([[60, 70], [520, 70], [490, 110], [520, 150], [60, 150], [90, 110]]), '#d0508a', 8);
    htext(ctx, 'LEVEL 27', 290, 128, { size: 50, weight: 900, fill: '#ffffff', stroke: '#c0407a', lw: 10, align: 'center' });
    // moves badge
    fillP(ctx, ellP(290, 352, 150, 150), 'rgba(140,80,150,0.2)');
    const mg = ctx.createRadialGradient(250, 290, 20, 290, 340, 160); mg.addColorStop(0, '#ffffff'); mg.addColorStop(1, '#ffe2f0');
    ctx.fillStyle = mg; ctx.beginPath(); ctx.arc(290, 340, 146, 0, 7); ctx.fill(); strokeP(ctx, ellP(290, 340, 146, 146), '#e8a8cc', 10);
    strokeP(ctx, P(p => p.arc(290, 340, 122, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * 12 / 30)), '#ffb0d0', 14);
    htext(ctx, 'MOVES', 290, 292, { size: 32, weight: 900, fill: '#c0508a', align: 'center' });
    htext(ctx, '12', 290, 404, { size: 120, weight: 900, fill: INK, align: 'center' });
    // goals
    panel(60, 530, 460, 420, 46);
    htext(ctx, 'GOALS', 290, 594, { size: 40, weight: 900, fill: '#c0508a', align: 'center' });
    const goals = [[0, '18 / 30', 0.6, false], [1, '20 / 20', 1, true], [-1, '10 left', 0.35, false]];
    goals.forEach(([k, txt, f, done], i) => {
      const gy = 680 + i * 94;
      if (k >= 0) tile(k, 130, gy, 0.66); else { fillP(ctx, rrP(98, gy - 32, 64, 64, 18), 'rgba(120,210,255,0.6)'); strokeP(ctx, rrP(98, gy - 32, 64, 64, 18), '#4aa0e0', 5); fillP(ctx, ellP(114, gy - 16, 9, 5, -0.5), '#fff'); }
      htext(ctx, txt, 186, gy - 4, { size: 34, weight: 900, fill: INK });
      fillP(ctx, rrP(186, gy + 12, 280, 18, 9), '#f6dcef'); fillP(ctx, rrP(186, gy + 12, 280 * f, 18, 9), done ? '#6ad879' : '#ff8ab8');
      if (done) { fillP(ctx, ellP(472, gy - 14, 26, 26), '#6ad879'); strokeP(ctx, ellP(472, gy - 14, 26, 26), '#2a7e3e', 5); strokeP(ctx, polyP([[460, gy - 14], [470, gy - 4], [486, gy - 26]], false), '#ffffff', 7); }
    });
    htext(ctx, 'Clear the jelly!', 290, 920, { size: 26, weight: 800, fill: '#a07aa0', align: 'center' });

    // ---------- right side: Momo the marshmallow cat, cheering ----------
    const mx = 1660, my = 640;
    fillP(ctx, ellP(mx, my + 178, 140, 26), 'rgba(140,80,150,0.22)');
    const ML = '#7a4a62';
    const soft = (path, a, b, lw = 8) => { const gg = ctx.createRadialGradient(mx - 50, my - 60, 10, mx, my, 220); gg.addColorStop(0, a); gg.addColorStop(1, b); ctx.fillStyle = gg; ctx.fill(path); strokeP(ctx, path, ML, lw); };
    // wings
    for (const sgn of [-1, 1]) soft(blobP([[mx + sgn * 120, my - 20], [mx + sgn * 220, my - 110], [mx + sgn * 230, my - 30], [mx + sgn * 200, my + 30], [mx + sgn * 130, my + 40]]), '#ffffff', '#d8e8ff', 7);
    // feet
    for (const sgn of [-1, 1]) soft(ellP(mx + sgn * 60, my + 160, 46, 30), '#ffffff', '#ffe0ec', 7);
    // body
    soft(blobP([[mx, my - 170], [mx + 120, my - 130], [mx + 160, my + 10], [mx + 120, my + 150], [mx, my + 175], [mx - 120, my + 150], [mx - 160, my + 10], [mx - 120, my - 130]]), '#ffffff', '#ffe0ec');
    // cool rim light on the shadow side
    ctx.save(); ctx.clip(blobP([[mx, my - 170], [mx + 120, my - 130], [mx + 160, my + 10], [mx + 120, my + 150], [mx, my + 175], [mx - 120, my + 150], [mx - 160, my + 10], [mx - 120, my - 130]]));
    ctx.filter = 'blur(6px)'; strokeP(ctx, P(p => p.arc(mx - 18, my + 6, 172, -0.9, 1.5)), 'rgba(150,190,255,0.6)', 26); ctx.filter = 'none'; ctx.restore();
    // ears
    for (const sgn of [-1, 1]) { soft(blobP([[mx + sgn * 60, my - 140], [mx + sgn * 120, my - 230], [mx + sgn * 140, my - 110]]), '#ffffff', '#ffe0ec', 7); fillP(ctx, blobP([[mx + sgn * 82, my - 142], [mx + sgn * 116, my - 196], [mx + sgn * 124, my - 128]]), '#ffb0cc'); }
    // arms up
    for (const sgn of [-1, 1]) { const arm = capP(mx + sgn * 118, my - 10, mx + sgn * 192, my - 112, 30, 26); soft(arm, '#ffffff', '#ffe0ec', 7); }
    // pom-poms
    for (const sgn of [-1, 1]) { const cx = mx + sgn * 200, cy = my - 132; for (let i = 0; i < 10; i++) { const a = i / 10 * Math.PI * 2; fillP(ctx, ellP(cx + Math.cos(a) * 26, cy + Math.sin(a) * 26, 20, 20), sgn < 0 ? '#ff8ab8' : '#ffd23f'); } fillP(ctx, ellP(cx, cy, 26, 26), sgn < 0 ? '#ffb0cc' : '#fff1a8'); strokeP(ctx, ellP(cx, cy, 46, 46), sgn < 0 ? '#d0508a' : '#c27a10', 4); }
    // face
    for (const sgn of [-1, 1]) { fillP(ctx, ellP(mx + sgn * 52, my - 40, 26, 32), INK); fillP(ctx, ellP(mx + sgn * 52 - 8, my - 52, 10, 12), '#ffffff'); fillP(ctx, ellP(mx + sgn * 52 + 8, my - 26, 5, 5), '#ffffff'); }
    fillP(ctx, ellP(mx - 96, my + 4, 26, 15), 'rgba(255,100,150,0.45)'); fillP(ctx, ellP(mx + 96, my + 4, 26, 15), 'rgba(255,100,150,0.45)');
    fillP(ctx, P(p => { p.moveTo(mx - 30, my + 2); p.quadraticCurveTo(mx, my + 64, mx + 30, my + 2); p.quadraticCurveTo(mx, my + 12, mx - 30, my + 2); }), '#c0305a');
    strokeP(ctx, P(p => { p.moveTo(mx - 30, my + 2); p.quadraticCurveTo(mx, my + 64, mx + 30, my + 2); p.quadraticCurveTo(mx, my + 12, mx - 30, my + 2); }), ML, 6);
    fillP(ctx, ellP(mx, my + 34, 13, 9), '#ff8aa8');
    // little heart on the belly
    ctx.save(); ctx.translate(mx, my + 100); fillP(ctx, shapeP('heart', 0.5), '#ffb0cc'); ctx.restore();
    // head tuft + wing feather lines
    soft(blobP([[mx - 20, my - 162], [mx - 6, my - 200], [mx + 4, my - 176], [mx + 22, my - 196], [mx + 24, my - 160]]), '#ffffff', '#ffe0ec', 6);
    for (const sgn of [-1, 1]) for (let k = 0; k < 3; k++) strokeP(ctx, P(p => { p.moveTo(mx + sgn * (140 + k * 22), my + 20 - k * 10); p.quadraticCurveTo(mx + sgn * (170 + k * 20), my - 30 - k * 20, mx + sgn * (190 + k * 12), my - 80 - k * 6); }), 'rgba(122,74,98,0.35)', 4);
    // speech bubble
    fillP(ctx, rrP(1490, 220 + 8, 330, 120, 60), 'rgba(140,80,150,0.2)');
    fillP(ctx, P(p => { p.roundRect(1490, 220, 330, 120, 60); p.moveTo(1620, 336); p.lineTo(1600, 384); p.lineTo(1670, 336); }), '#ffffff');
    strokeP(ctx, rrP(1490, 220, 330, 120, 60), '#e8a8cc', 8);
    htext(ctx, 'Yay! 4 in a row!', 1655, 296, { size: 38, weight: 900, fill: '#e0508a', align: 'center' });
    for (const [x, y, s] of [[1460, 520, 26], [1850, 470, 30], [1880, 700, 18], [1440, 760, 20], [1540, 420, 16]]) sparkle(x, y, s, '#fff2a0');
    // boosters
    const boost = [['#ff8ab8', 'hammer', 2], ['#5ab8ff', 'swap', 1], ['#ffd23f', 'wand', 0]];
    boost.forEach(([c, n, cnt], i) => {
      const bx = 1490 + i * 140, by = 960;
      fillP(ctx, ellP(bx, by + 8, 56, 56), 'rgba(140,80,150,0.2)');
      const bg = ctx.createRadialGradient(bx - 18, by - 20, 4, bx, by, 60); bg.addColorStop(0, '#ffffff'); bg.addColorStop(1, mix(c, '#ffffff', 0.4));
      ctx.fillStyle = bg; ctx.beginPath(); ctx.arc(bx, by, 56, 0, 7); ctx.fill(); strokeP(ctx, ellP(bx, by, 56, 56), mix(c, '#000000', 0.25), 7);
      if (n === 'hammer') { ctx.save(); ctx.translate(bx, by); ctx.rotate(-0.6); fillP(ctx, rrP(-6, -10, 12, 44, 6), '#c08a5a'); strokeP(ctx, rrP(-6, -10, 12, 44, 6), ML, 4); fillP(ctx, rrP(-28, -32, 56, 26, 10), '#ff7aa8'); strokeP(ctx, rrP(-28, -32, 56, 26, 10), ML, 5); ctx.restore(); }
      if (n === 'swap') { strokeP(ctx, P(p => p.arc(bx, by, 26, Math.PI * 1.1, Math.PI * 1.9)), '#2466b0', 9); strokeP(ctx, P(p => p.arc(bx, by, 26, Math.PI * 0.1, Math.PI * 0.9)), '#2466b0', 9); fillP(ctx, polyP([[bx + 18, by - 26], [bx + 34, by - 8], [bx + 10, by - 6]]), '#2466b0'); fillP(ctx, polyP([[bx - 18, by + 26], [bx - 34, by + 8], [bx - 10, by + 6]]), '#2466b0'); }
      if (n === 'wand') { ctx.save(); ctx.translate(bx, by); ctx.rotate(0.6); fillP(ctx, rrP(-5, -6, 10, 42, 5), '#b48aff'); strokeP(ctx, rrP(-5, -6, 10, 42, 5), ML, 4); ctx.restore(); fillP(ctx, blobP(star(bx - 8, by - 14, 24, 11)), '#ffd23f'); strokeP(ctx, blobP(star(bx - 8, by - 14, 24, 11)), '#c27a10', 4); }
      fillP(ctx, ellP(bx + 40, by + 40, 22, 22), cnt ? '#ff5a9a' : '#b8a8c0'); strokeP(ctx, ellP(bx + 40, by + 40, 22, 22), '#ffffff', 4);
      htext(ctx, cnt ? String(cnt) : '+', bx + 40, by + 52, { size: 28, weight: 900, fill: '#ffffff', align: 'center' });
    });
  }
};
