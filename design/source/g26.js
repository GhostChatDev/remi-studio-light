// 26 Arcade sports — 90s cartoon: thick black outlines, bright flat colours, one hard shadow tone. Original sport: Rooftop Ringball (2 vs 2).
GENRES['26'] = {
  posterize: 3,
  draw(ctx) {
    const r = RNG(2626);
    const K = '#111018', LW = 8;
    const T = (p, f, s, lw = LW) => cel(ctx, p, f, s, K, lw, 0, -14, -12);
    // ---------- sky + city ----------
    vgradFill(ctx, 0, 0, W, 520, ['#3ec8ff', '#8ae4ff']);
    for (const [x, y, s] of [[200, 120, 1], [820, 80, 0.8], [1500, 150, 1.1]]) { const c = P(p => { p.arc(x, y, 50 * s, Math.PI * 0.5, Math.PI * 1.5); p.arc(x + 60 * s, y - 40 * s, 60 * s, Math.PI, 0); p.arc(x + 140 * s, y - 10 * s, 50 * s, Math.PI * 1.4, Math.PI * 0.5); p.closePath(); }); T(c, '#ffffff', '#cdeefc', 6); }
    { const sg = ctx.createRadialGradient(80, 40, 10, 80, 40, 700); sg.addColorStop(0, 'rgba(255,250,210,0.95)'); sg.addColorStop(0.3, 'rgba(255,240,180,0.4)'); sg.addColorStop(1, 'rgba(255,240,180,0)'); ctx.fillStyle = sg; ctx.fillRect(0, 0, W, 520); }
    { const fr = RNG(77); let fx = -40; while (fx < W) { const fw = 70 + fr() * 110, fh = 220 + fr() * 160; fillP(ctx, rrP(fx, 470 - fh, fw, fh + 20, 6), '#a8e2fa'); for (let wy = 470 - fh + 20; wy < 420; wy += 36) for (let wx = fx + 14; wx < fx + fw - 20; wx += 30) fillP(ctx, rrP(wx, wy, 14, 18, 3), '#c8efff'); fx += fw + 6; } }
    // cartoon skyline with wobbly outlines
    const blds = []; let bx = -20; while (bx < W) { const bw = 90 + r() * 120, bh = 120 + r() * 200; blds.push([bx, bw, bh]); bx += bw + 10; }
    const bcol = ['#ff8ad0', '#ffd23a', '#9a7aff', '#ff9a4a', '#5ae0a0'];
    blds.forEach(([x, w2, h2], i) => { const y = 470 - h2; T(rrP(x, y, w2, h2 + 60, 10), bcol[i % 5], mix(bcol[i % 5], '#000000', 0.18), 6); for (let wy = y + 24; wy < 440; wy += 44) for (let wx = x + 18; wx < x + w2 - 30; wx += 40) fillP(ctx, rrP(wx, wy, 22, 26, 4), '#fff6c0'); });
    vgradFill(ctx, 0, 0, W, 470, ['rgba(170,225,255,0.38)', 'rgba(170,225,255,0.12)']);
    // far fence + banners (invented)
    fillP(ctx, rrP(0, 400, W, 70, 0), '#2a2a50');
    for (let x = 0; x < W; x += 36) strokeP(ctx, polyP([[x, 400], [x + 36, 470]], false), '#4a4a80', 3);
    strokeP(ctx, polyP([[0, 400], [W, 400]], false), K, 6);
    function banner(x, y, w2, txt, f, tc, fs = 40) { ctx.save(); ctx.translate(x, y); ctx.rotate(-0.02); T(rrP(0, 0, w2, 66, 12), f, mix(f, '#000000', 0.15), 7); fillP(ctx, rrP(10, 8, w2 - 20, 6, 3), 'rgba(255,255,255,0.45)'); htext(ctx, txt, w2 / 2, 47, { size: fs, weight: 900, fill: tc, stroke: K, lw: 8, align: 'center', italic: true }); ctx.restore(); }
    banner(70, 362, 330, 'GO TOADS!', '#ff7a1a', '#ffe23a', 38); banner(1066, 356, 280, 'RINGBALL!!', '#ffe23a', '#ff3a8a', 34); banner(1362, 362, 226, 'SHARK BITE', '#2a7aff', '#ffffff', 30);
    // ---------- court ----------
    const court = polyP([[-200, 1080], [260, 470], [1660, 470], [2120, 1080]]);
    fillP(ctx, court, '#1ec8b0');
    ctx.save(); ctx.clip(court);
    for (let i = 0; i < 9; i++) { const t0 = i / 9, t1 = (i + 0.5) / 9; const y0 = 470 + 610 * t0 * t0, y1 = 470 + 610 * t1 * t1; fillP(ctx, rrP(-300, y0, W + 600, y1 - y0, 0), '#18b8a2'); }
    ctx.restore();
    strokeP(ctx, court, K, LW);
    { ctx.save(); ctx.clip(court); const sr = RNG(31); for (let i = 0; i < 40; i++) { const y = 520 + sr() * 540, x = 200 + sr() * 1500, l = 20 + sr() * 50; strokeP(ctx, polyP([[x, y], [x + l, y + (sr() - 0.5) * 6]], false), 'rgba(10,90,90,0.25)', 3); }
      const rg = ctx.createRadialGradient(960, 640, 10, 960, 640, 420); rg.addColorStop(0, 'rgba(255,200,90,0.35)'); rg.addColorStop(1, 'rgba(255,200,90,0)'); ctx.fillStyle = rg; ctx.fillRect(500, 470, 900, 600); ctx.restore(); }
    // court lines (white, outlined)
    const lineW = (pts) => { strokeP(ctx, polyP(pts, false), K, 18); strokeP(ctx, polyP(pts, false), '#ffffff', 9); };
    lineW([[300, 500], [1620, 500]]); lineW([[960, 470], [960, 1080]]);
    ctx.save(); ctx.lineWidth = 18; ctx.strokeStyle = K; ctx.beginPath(); ctx.ellipse(960, 720, 220, 90, 0, 0, 7); ctx.stroke(); ctx.lineWidth = 9; ctx.strokeStyle = '#ffffff'; ctx.stroke(); ctx.restore();
    // ring zone (right) painted
    fillP(ctx, ellP(1640, 800, 260, 110), 'rgba(255,58,138,0.35)'); ctx.save(); ctx.setLineDash([26, 18]); strokeP(ctx, ellP(1640, 800, 260, 110), '#ffffff', 8); ctx.restore();

    // ---------- ring goal (right) ----------
    const gx = 1700, gy = 470;
    T(rrP(gx + 30, gy, 28, 380, 10), '#d0d4e0', '#9aa0b4');
    T(ellP(gx + 44, 860, 70, 22), '#4a4a60', null, 6);
    // net
    ctx.save(); ctx.lineWidth = 3; ctx.strokeStyle = '#ffffff'; for (let i = 0; i < 7; i++) { ctx.beginPath(); ctx.moveTo(gx - 40 + i * 4, gy - 110 + i * 36); ctx.quadraticCurveTo(gx + 40, gy - 60 + i * 20, gx + 40, gy - 20 + i * 8); ctx.stroke(); } ctx.restore();
    ctx.save(); ctx.lineWidth = 22; ctx.strokeStyle = K; ctx.beginPath(); ctx.ellipse(gx - 20, gy - 10, 54, 130, 0.08, 0, 7); ctx.stroke(); ctx.lineWidth = 12; ctx.strokeStyle = '#ff3a8a'; ctx.stroke(); ctx.restore();
    for (const a of [0.5, 1.6, 2.7, 3.8, 4.9]) fillP(ctx, ellP(gx - 20 + Math.cos(a) * 54, gy - 10 + Math.sin(a) * 130, 9, 9), '#ffe23a');

    // ---------- characters ----------
    const shadowAt = (x, y, rx) => fillP(ctx, ellP(x, y, rx, rx * 0.28), 'rgba(10,40,50,0.35)');
    function limb(a, b, c, col, sh, r1 = 20, r2 = 17) { T(capP(a[0], a[1], b[0], b[1], r1, r1 - 2), col, sh); T(capP(b[0], b[1], c[0], c[1], r2, r2 - 2), col, sh); }
    function glove(x, y, col, s = 1) { T(ellP(x, y, 28 * s, 24 * s), col, mix(col, '#000000', 0.2)); }
    function shoe(x, y, rot, col) { ctx.save(); ctx.translate(x, y); ctx.rotate(rot); T(P(p => { p.roundRect(-30, -20, 70, 36, 16); }), col, mix(col, '#000000', 0.2)); fillP(ctx, rrP(-30, 8, 70, 8, 4), '#ffffff'); strokeP(ctx, rrP(-30, -20, 70, 36, 16), K, 6); ctx.restore(); }
    function frogHead(x, y, s, mood, band) {
      for (const dx of [-38, 38]) { T(ellP(x + dx * s, y - 46 * s, 32 * s, 32 * s), '#6ade3a', '#46b028'); fillP(ctx, ellP(x + dx * s, y - 46 * s, 20 * s, 20 * s), '#ffffff'); strokeP(ctx, ellP(x + dx * s, y - 46 * s, 20 * s, 20 * s), K, 5); fillP(ctx, ellP(x + dx * s + 6 * s, y - 44 * s, 9 * s, 11 * s), K); fillP(ctx, ellP(x + dx * s + 3 * s, y - 49 * s, 3 * s, 3 * s), '#ffffff'); }
      T(ellP(x, y, 80 * s, 54 * s), '#6ade3a', '#46b028');
      T(rrP(x - 78 * s, y - 30 * s, 156 * s, 22 * s, 10 * s), band, mix(band, '#000000', 0.2), 6);
      if (mood === 'yell') { T(P(p => { p.moveTo(x - 46 * s, y + 6 * s); p.quadraticCurveTo(x, y + 14 * s, x + 50 * s, y + 4 * s); p.quadraticCurveTo(x + 10 * s, y + 70 * s, x - 46 * s, y + 6 * s); }), '#8a1a2a', null, 6); fillP(ctx, ellP(x, y + 32 * s, 18 * s, 10 * s), '#ff6a8a'); }
      else strokeP(ctx, P(p => { p.moveTo(x - 50 * s, y + 8 * s); p.quadraticCurveTo(x, y + 40 * s, x + 54 * s, y + 4 * s); }), K, 7);
      fillP(ctx, ellP(x - 56 * s, y + 18 * s, 12 * s, 7 * s), 'rgba(255,90,120,0.6)');
    }
    function sharkHead(x, y, s, flip, mood) {
      ctx.save(); ctx.translate(x, y); ctx.scale(flip ? -s : s, s);
      T(polyP([[-10, -40], [20, -110], [40, -40]]), '#5a8ad8', '#3e6ab8');
      T(blobP([[-90, 10], [-70, -40], [0, -60], [60, -40], [80, 0], [60, 40], [-20, 50], [-80, 36]]), '#6a9ae8', '#4a78c8');
      T(P(p => { p.moveTo(-84, 14); p.quadraticCurveTo(-20, 40, 60, 14); p.quadraticCurveTo(-10, 56, -84, 14); }), '#f4f4f8', null, 6);
      ctx.fillStyle = '#ffffff'; ctx.beginPath(); for (let i = 0; i < 8; i++) { const tx = -76 + i * 17; ctx.moveTo(tx, 18 + i * 0.5); ctx.lineTo(tx + 8, 32); ctx.lineTo(tx + 16, 18 + i * 0.5); } ctx.fill(); strokeP(ctx, P(p => { p.moveTo(-80, 18); p.quadraticCurveTo(-20, 30, 58, 16); }), K, 5);
      fillP(ctx, ellP(-30, -18, 15, 17), '#ffffff'); strokeP(ctx, ellP(-30, -18, 15, 17), K, 5); fillP(ctx, ellP(-36, -16, 7, 9), K);
      strokeP(ctx, polyP([[-52, -42], [-12, -32]], false), K, 7);
      if (mood === 'sweat') for (const [dx, dy] of [[60, -60], [80, -30]]) T(P(p => { p.moveTo(dx, dy - 18); p.quadraticCurveTo(dx + 12, dy, dx, dy + 8); p.quadraticCurveTo(dx - 12, dy, dx, dy - 18); }), '#aef0ff', null, 4);
      ctx.restore();
    }
    function jersey(path, col, num, nx, ny, rot = 0) { T(path, col, mix(col, '#000000', 0.2)); ctx.save(); ctx.translate(nx, ny); ctx.rotate(rot); htext(ctx, num, 0, 0, { size: 52, weight: 900, fill: '#ffffff', stroke: K, lw: 8, align: 'center' }); ctx.restore(); }
    const TO = '#ff7a1a', TS = '#2a7aff';

    // P2 teammate frog (left, on the floor, pointing at the ring and cheering)
    shadowAt(470, 900, 110);
    limb([440, 760], [400, 830], [380, 890], '#6ade3a', '#46b028'); limb([500, 760], [550, 830], [570, 890], '#6ade3a', '#46b028');
    shoe(370, 892, 0, '#ffe23a'); shoe(580, 892, 0.1, '#ffe23a');
    limb([430, 640], [370, 600], [330, 520], '#6ade3a', '#46b028', 18, 16); glove(326, 506, '#ffffff');
    jersey(blobP([[400, 630], [540, 620], [560, 700], [530, 780], [420, 784], [390, 700]]), TO, '7', 470, 730, 0.05);
    limb([540, 650], [610, 620], [680, 580], '#6ade3a', '#46b028', 18, 16); glove(694, 572, '#ffffff', 0.9);
    frogHead(470, 560, 0.9, 'yell', TO);
    // P2 tag
    T(rrP(430, 410, 80, 46, 14), '#5ae0ff', '#3ab0d0', 6); htext(ctx, 'P2', 470, 446, { size: 32, weight: 900, fill: K, align: 'center' }); fillP(ctx, polyP([[458, 456], [482, 456], [470, 470]]), K);

    // diving shark (blocker)
    shadowAt(1230, 900, 150);
    for (const [x, y, l] of [[1420, 600, 120], [1440, 650, 160], [1430, 700, 110], [1400, 760, 90]]) { strokeP(ctx, polyP([[x, y], [x + l, y - 40]], false), K, 12); strokeP(ctx, polyP([[x, y], [x + l, y - 40]], false), '#ffffff', 5); }
    ctx.save(); ctx.translate(1230, 690); ctx.rotate(-0.35);
    limb([60, 20], [130, 40], [190, 30], '#6a9ae8', '#4a78c8'); shoe(200, 30, 0.2, '#ffffff');
    limb([40, 40], [110, 80], [170, 100], '#6a9ae8', '#4a78c8'); shoe(180, 100, 0.4, '#ffffff');
    jersey(blobP([[-70, -30], [70, -40], [90, 30], [60, 70], [-60, 60], [-90, 10]]), TS, '3', 0, 30, 0);
    limb([-60, -10], [-130, -40], [-190, -60], '#6a9ae8', '#4a78c8', 18, 16); glove(-204, -66, '#ffe23a');
    ctx.restore();
    sharkHead(1080, 660, 0.85, false, 'grit');
    // goalie shark in front of the ring, arms wide, sweating
    shadowAt(1560, 920, 120);
    limb([1530, 790], [1490, 850], [1480, 905], '#6a9ae8', '#4a78c8'); limb([1590, 790], [1630, 850], [1650, 905], '#6a9ae8', '#4a78c8');
    shoe(1470, 906, 0, '#ffffff'); shoe(1660, 906, 0, '#ffffff');
    jersey(blobP([[1480, 640], [1640, 640], [1660, 720], [1620, 800], [1500, 800], [1460, 720]]), TS, '1', 1560, 740);
    limb([1490, 660], [1420, 600], [1390, 520], '#6a9ae8', '#4a78c8', 18, 16); glove(1384, 502, '#ffe23a');
    limb([1630, 660], [1700, 620], [1740, 560], '#6a9ae8', '#4a78c8', 18, 16); glove(1748, 544, '#ffe23a');
    sharkHead(1560, 570, 0.9, false, 'sweat');

    // ---------- the power shot: P1 frog leaping, winding up a spike ----------
    const sx = 800, sy = 470;
    shadowAt(820, 930, 120);
    ctx.save(); ctx.lineWidth = 16; ctx.strokeStyle = K; ctx.beginPath(); ctx.ellipse(820, 930, 140, 42, 0, 0, 7); ctx.stroke(); ctx.lineWidth = 8; ctx.strokeStyle = '#ffe23a'; ctx.stroke(); ctx.restore();
    T(rrP(950, 900, 84, 48, 14), '#ffe23a', '#e0b820', 6); htext(ctx, 'P1', 992, 936, { size: 34, weight: 900, fill: K, align: 'center' });
    // speed lines behind the jump
    for (let i = 0; i < 4; i++) { const lx = sx - 90 + i * 50; strokeP(ctx, polyP([[lx, sy + 330 + (i % 2) * 16], [lx - 6, sy + 384 + (i % 2) * 16]], false), K, 12); strokeP(ctx, polyP([[lx, sy + 330 + (i % 2) * 16], [lx - 6, sy + 384 + (i % 2) * 16]], false), '#ffffff', 6); }
    // takeoff dust puffs
    for (const [x, y, sc] of [[715, 892, 0.9], [912, 884, 0.8]]) { const puffs = [[-26, 6, 18], [0, -8, 24], [26, 4, 18], [6, 12, 16]]; for (const [dx, dy, rr] of puffs) strokeP(ctx, ellP(x + dx * sc, y + dy * sc, rr * sc, rr * sc), K, 10); for (const [dx, dy, rr] of puffs) fillP(ctx, ellP(x + dx * sc, y + dy * sc, rr * sc, rr * sc), '#d8d0c4'); for (const [dx, dy, rr] of puffs) fillP(ctx, ellP(x + (dx - 4) * sc, y + (dy - 4) * sc, rr * sc * 0.8, rr * sc * 0.8), '#f8f4ec'); }
    const MAIN = ctx; const heroC = document.createElement('canvas'); heroC.width = W; heroC.height = H; ctx = heroC.getContext('2d');
    limb([sx - 30, sy + 130], [sx - 120, sy + 160], [sx - 110, sy + 250], '#6ade3a', '#46b028'); shoe(sx - 110, sy + 262, -0.3, '#ffe23a');
    limb([sx + 30, sy + 130], [sx + 90, sy + 200], [sx + 40, sy + 270], '#6ade3a', '#46b028'); shoe(sx + 40, sy + 282, 0.2, '#ffe23a');
    limb([sx + 50, sy + 10], [sx + 120, sy + 40], [sx + 170, sy + 10], '#6ade3a', '#46b028', 18, 16); glove(sx + 180, sy + 4, '#ffffff');
    jersey(blobP([[sx - 80, sy], [sx + 70, sy - 14], [sx + 90, sy + 70], [sx + 60, sy + 150], [sx - 60, sy + 150], [sx - 90, sy + 70]]), TO, '10', sx, sy + 96, -0.1);
    // winding arm: raised back, fist glowing
    limb([sx - 60, sy + 10], [sx - 120, sy - 70], [sx - 70, sy - 160], '#6ade3a', '#46b028', 20, 18);
    fillP(ctx, ellP(sx - 66, sy - 176, 60, 60), 'rgba(255,240,120,0.55)');
    glove(sx - 66, sy - 176, '#ffffff', 1.25);
    for (let i = 0; i < 6; i++) { const a = -Math.PI / 2 + (i - 2.5) * 0.4; strokeP(ctx, polyP([[sx - 66 + Math.cos(a) * 50, sy - 176 + Math.sin(a) * 50], [sx - 66 + Math.cos(a) * 80, sy - 176 + Math.sin(a) * 80]], false), K, 7); }
    frogHead(sx + 10, sy - 50, 1, 'yell', TO);
    // composite the hero with a hot rim light from the fireball (upper right) and a white pop outline
    ctx = MAIN;
    { const mk = (fn) => { const c = document.createElement('canvas'); c.width = W; c.height = H; fn(c.getContext('2d')); return c; };
      const pop = mk(x => { x.drawImage(heroC, 0, 0); x.globalCompositeOperation = 'source-in'; x.fillStyle = '#ffffff'; x.fillRect(0, 0, W, H); });
      for (let a = 0; a < 16; a++) ctx.drawImage(pop, Math.cos(a / 16 * 6.283) * 7, Math.sin(a / 16 * 6.283) * 7);
      ctx.drawImage(heroC, 0, 0);
      const rim = mk(x => { x.drawImage(heroC, -9, 9); x.globalCompositeOperation = 'destination-out'; x.drawImage(heroC, -19, 19); x.globalCompositeOperation = 'destination-in'; x.drawImage(heroC, 0, 0); x.globalCompositeOperation = 'source-in'; x.fillStyle = '#ffe86a'; x.fillRect(0, 0, W, H); });
      ctx.save(); ctx.globalAlpha = 0.75; ctx.drawImage(rim, 0, 0); ctx.restore(); }
    // P1 tag


    // ---------- fire ball (charged, hovering above the fist) ----------
    const bxx = 965, byy = 300;
    const flame = (sc) => { const pts = []; const n = 9; for (let k = 0; k < n; k++) { const a = Math.PI * 0.15 + k / (n - 1) * Math.PI * 0.7; pts.push([bxx + Math.cos(a) * 56 * sc, byy + Math.sin(a) * 56 * sc]); }
      const tips = [[-1.0, 1.9], [-0.6, 2.6], [-0.15, 3.1], [0.3, 2.4], [0.7, 1.8]];
      const out = [...pts]; tips.forEach(([dx, h], k) => { out.push([bxx + (dx * 60 - 6) * sc, byy - h * 40 * sc - 20]); out.push([bxx + (dx * 60 + 18) * sc, byy - 40 * sc]); });
      return out; };
    const fpath = (sc) => P(p => { const q = flame(sc); p.moveTo(bxx + 56 * sc, byy); p.arc(bxx, byy, 56 * sc, 0, Math.PI); const tips = [[-1.0, 1.6], [-0.6, 2.1], [-0.15, 2.4], [0.3, 2.0], [0.7, 1.5], [1.0, 1.1]];
      let px = bxx - 56 * sc, py = byy; tips.forEach(([dx, h]) => { const tx = bxx + dx * 64 * sc - 20, ty = byy - h * 46 * sc; p.quadraticCurveTo(px - 10 * sc, (py + ty) / 2, tx, ty); px = tx + 14 * sc; py = byy - 46 * sc; p.quadraticCurveTo(tx + 4 * sc, (ty + py) / 2 + 10 * sc, px, py); }); p.quadraticCurveTo(bxx + 70 * sc, byy - 20 * sc, bxx + 56 * sc, byy); p.closePath(); void q; });
    { ctx.save(); ctx.globalCompositeOperation = 'screen'; const fg = ctx.createRadialGradient(bxx, byy, 20, bxx, byy, 300); fg.addColorStop(0, 'rgba(255,200,80,0.8)'); fg.addColorStop(0.5, 'rgba(255,140,40,0.25)'); fg.addColorStop(1, 'rgba(255,140,40,0)'); ctx.fillStyle = fg; ctx.fillRect(bxx - 300, byy - 300, 600, 600); ctx.restore(); }
    for (let i = 0; i < 8; i++) { const a = Math.PI * (1.15 + i * 0.1), d = 150 + (i % 3) * 26; T(ellP(bxx + 10 + Math.cos(a) * d * 0.8, byy - 20 + Math.sin(a) * d * 0.7, 6, 6), i % 2 ? '#ffe23a' : '#ff9a1a', null, 3); }
    T(fpath(1.35), '#ff3a3a', null, LW); fillP(ctx, fpath(1.05), '#ff9a1a'); fillP(ctx, fpath(0.8), '#ffe23a');
    T(ellP(bxx, byy, 46, 46), '#ffffff', '#ffd0a0');
    strokeP(ctx, P(p => { p.moveTo(bxx - 46, byy); p.quadraticCurveTo(bxx, byy - 24, bxx + 46, byy); }), K, 6);
    strokeP(ctx, P(p => { p.moveTo(bxx - 10, byy - 46); p.quadraticCurveTo(bxx + 20, byy, bxx - 10, byy + 46); }), K, 6);
    for (const [dx, dy, sz] of [[100, -40, 20], [110, 60, 14], [-110, -60, 14], [70, 100, 10]]) T(polyP(star(bxx + dx, byy + dy, sz, sz * 0.45, 4)), '#ffe23a', null, 4);
    // aim trail to the ring
    ctx.save(); ctx.setLineDash([4, 26]); ctx.lineCap = 'round'; strokeP(ctx, P(p => { p.moveTo(bxx + 60, byy + 10); p.quadraticCurveTo(1400, 110, gx - 30, gy - 20); }), '#ffffff', 14); ctx.restore();
    // shout
    ctx.save(); ctx.translate(400, 250); ctx.rotate(-0.08);
    T(polyP(star(0, 0, 230, 150, 14).map(([x, y]) => [x, y * 0.45])), '#ff3a8a', '#d01a6a', 8);
    htext(ctx, 'MEGA SPIKE!', 6, 28, { size: 76, weight: 900, fill: '#ffe23a', stroke: K, lw: 14, align: 'center', italic: true });
    ctx.restore();

    // ---------- floodlight towers at the frame edges (near, dark, partly out of frame) ----------
    for (const [x, flip] of [[-6, 1], [W + 6, -1]]) {
      ctx.save(); ctx.translate(x, 0); ctx.scale(flip, 1);
      T(rrP(-30, 170, 64, 1000, 8), '#2a2050', '#1a1438', 7);
      for (let y = 220; y < 1080; y += 70) strokeP(ctx, polyP([[-24, y], [28, y + 50]], false), '#4a4080', 5);
      T(rrP(-40, 120, 150, 70, 14), '#2a2050', null, 7);
      for (let k = 0; k < 3; k++) { fillP(ctx, ellP(-4 + k * 44, 155, 18, 18), '#fff6c0'); strokeP(ctx, ellP(-4 + k * 44, 155, 18, 18), K, 5); }
      ctx.restore();
      ctx.save(); ctx.globalCompositeOperation = 'screen'; const lg = ctx.createRadialGradient(x + flip * 40, 155, 10, x + flip * 40, 155, 220); lg.addColorStop(0, 'rgba(255,250,200,0.7)'); lg.addColorStop(1, 'rgba(255,250,200,0)'); ctx.fillStyle = lg; ctx.fillRect(x + flip * 40 - 220, 0, 440, 380); ctx.restore();
    }
    // ---------- HUD ----------
    // scoreboard
    const sb = 960;
    T(rrP(sb - 470, 18, 380, 84, 20), TO, mix(TO, '#000000', 0.2)); T(rrP(sb + 90, 18, 380, 84, 20), TS, mix(TS, '#000000', 0.2));
    htext(ctx, 'HOT TOADS', sb - 440, 76, { size: 40, weight: 900, fill: '#ffffff', stroke: K, lw: 9, italic: true });
    htext(ctx, 'SKY SHARKS', sb + 440, 76, { size: 40, weight: 900, fill: '#ffffff', stroke: K, lw: 9, italic: true, align: 'right' });
    T(rrP(sb - 160, 8, 320, 132, 26), '#2a2050', null);
    htext(ctx, '3', sb - 100, 104, { size: 84, weight: 900, fill: TO, stroke: K, lw: 10, align: 'center' });
    htext(ctx, '2', sb + 100, 104, { size: 84, weight: 900, fill: '#5aa8ff', stroke: K, lw: 10, align: 'center' });
    htext(ctx, '0:47', sb, 70, { size: 42, weight: 900, fill: '#ffe23a', align: 'center' });
    htext(ctx, '2ND', sb, 116, { size: 26, weight: 900, fill: '#ffffff', align: 'center' });
    // power meter (bottom left): chunky slanted segments
    T(rrP(40, 940, 640, 110, 24), '#2a2050', null); fillP(ctx, rrP(60, 950, 600, 6, 3), 'rgba(255,255,255,0.18)');
    htext(ctx, 'POWER', 70, 1010, { size: 40, weight: 900, fill: '#ffffff', stroke: K, lw: 8, italic: true });
    const segc = ['#5ae05a', '#5ae05a', '#a0e83a', '#ffe23a', '#ffe23a', '#ff9a1a', '#ff5a1a', '#ff2a4a'];
    segc.forEach((c, i) => { const x = 236 + i * 46; T(polyP([[x + 10, 962 - i * 2], [x + 46, 962 - i * 2], [x + 36, 1030], [x, 1030]]), c, mix(c, '#000000', 0.2), 5); });
    ctx.save(); ctx.translate(640, 960); ctx.rotate(0.15);
    T(polyP(star(0, 0, 58, 34, 10)), '#ffe23a', '#e0b820', 7);
    htext(ctx, 'MAX!', 0, 11, { size: 30, weight: 900, fill: '#ff2a4a', stroke: K, lw: 8, align: 'center', italic: true });
    ctx.restore();
    // turbo pips + controls hint (bottom right)
    T(rrP(1440, 960, 440, 90, 24), '#2a2050', null); fillP(ctx, rrP(1460, 970, 400, 6, 3), 'rgba(255,255,255,0.18)');
    htext(ctx, 'TURBO', 1470, 1020, { size: 34, weight: 900, fill: '#5ae0ff', stroke: K, lw: 7, italic: true });
    for (let i = 0; i < 5; i++) T(ellP(1640 + i * 46, 1005, 16, 16), i < 3 ? '#5ae0ff' : '#4a4070', null, 5);
  }
};
