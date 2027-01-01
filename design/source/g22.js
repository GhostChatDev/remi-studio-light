// 22 Rhythm action — comic book / halftone: bold black ink, halftone dots, 3 punchy flat colours (yellow, red, cyan) on paper.
GENRES['22'] = {
  draw(ctx) {
    const r = RNG(2222);
    const INK = '#141414', PAP = '#fff3d6', Y = '#ffd21f', R = '#f2364a', B = '#1ea6e0';
    const LW = 9;
    // ---------- helpers ----------
    function dotTile(col, s, rad) { const c = document.createElement('canvas'); c.width = s; c.height = s; const x = c.getContext('2d'); x.fillStyle = col; for (const [a, b] of [[s / 4, s / 4], [s * 3 / 4, s * 3 / 4]]) { x.beginPath(); x.arc(a, b, rad, 0, 7); x.fill(); } return ctx.createPattern(c, 'repeat'); }
    const dotsInk = dotTile(INK, 16, 3.2), dotsR = dotTile(R, 18, 4), dotsB = dotTile('#0d6f9e', 14, 3), dotsY = dotTile('#e0a000', 14, 3);
    // ink-lined flat shape with a halftone shadow crescent (away from a top-left light)
    function inked(path, fill, dots, lw = LW, dx = 16, dy = 14) {
      ctx.save(); ctx.fillStyle = fill; ctx.fill(path);
      if (dots) { ctx.save(); ctx.clip(path); const p2 = new Path2D(); p2.rect(-10, -10, W + 20, H + 20); p2.addPath(path, new DOMMatrix().translate(-dx, -dy)); ctx.fillStyle = dots; ctx.fill(p2, 'evenodd'); ctx.restore(); }
      if (lw) { ctx.lineJoin = 'round'; ctx.lineCap = 'round'; ctx.lineWidth = lw; ctx.strokeStyle = INK; ctx.stroke(path); }
      ctx.restore();
    }
    // halftone gradient: dot radius grows with f(x,y) in 0..1
    function halftone(x0, y0, w, h, sp, col, f, clip) {
      ctx.save(); if (clip) ctx.clip(clip); ctx.fillStyle = col;
      for (let j = 0, y = y0; y < y0 + h + sp; j++, y += sp * 0.866) for (let x = x0 + (j & 1) * sp / 2; x < x0 + w + sp; x += sp) { const v = f(x, y); if (v <= 0.03) continue; ctx.beginPath(); ctx.arc(x, y, Math.min(1, v) * sp * 0.62, 0, 7); ctx.fill(); }
      ctx.restore();
    }
    function word(str, x, y, size, fill, rot = 0, shadowCol = INK, lw = 14) {
      ctx.save(); ctx.translate(x, y); ctx.rotate(rot);
      htext(ctx, str, 8, 9, { size, weight: 900, fill: shadowCol, stroke: shadowCol, lw, align: 'center', italic: true });
      htext(ctx, str, 0, 0, { size, weight: 900, fill, stroke: INK, lw, align: 'center', italic: true });
      ctx.restore();
    }
    function burstP(cx, cy, r1, r2, n, seed) { const q = RNG(seed), pts = []; for (let i = 0; i < n * 2; i++) { const a = i / (n * 2) * Math.PI * 2, rr = (i % 2 ? r2 : r1) * (0.85 + q() * 0.3); pts.push([cx + Math.cos(a) * rr, cy + Math.sin(a) * rr * 0.8]); } return polyP(pts); }

    // ---------- background: sunburst behind the performer ----------
    ctx.fillStyle = Y; ctx.fillRect(0, 0, W, H);
    const SX = 520, SY = 470;
    for (let i = 0; i < 36; i += 2) { const a1 = i / 36 * Math.PI * 2, a2 = (i + 1) / 36 * Math.PI * 2; fillP(ctx, polyP([[SX, SY], [SX + Math.cos(a1) * 2600, SY + Math.sin(a1) * 2600], [SX + Math.cos(a2) * 2600, SY + Math.sin(a2) * 2600]]), R); }
    // halftone fade toward the corners (red dots on the yellow rays, ink dots far out)
    halftone(0, 0, W, H, 22, '#ffb000', (x, y) => Math.hypot(x - SX, y - SY) / 900 - 0.35);
    halftone(0, 0, W, 300, 26, INK, (x, y) => (1 - y / 300) * 0.55 - 0.05);
    // ---------- stage ----------
    fillP(ctx, rrP(0, 860, W, 230, 0), B);
    ctx.save(); ctx.beginPath(); ctx.rect(0, 860, W, 230); ctx.clip(); ctx.fillStyle = dotsB; ctx.fillRect(0, 960, W, 140); ctx.restore();
    for (let x = -200; x < W; x += 150) strokeP(ctx, polyP([[x + 120, 860], [x - 60, 1080]], false), INK, 4);
    strokeP(ctx, polyP([[0, 860], [W, 860]], false), INK, LW);
    // speakers stacked on the left
    for (const [x, y, s] of [[40, 620, 1], [40, 380, 0.9]]) {
      inked(rrP(x, y, 200 * s, 240 * s, 14), '#222226', null, 6);
      ctx.save(); ctx.clip(rrP(x + 10, y + 10, 180 * s, 220 * s, 8)); ctx.fillStyle = dotTile('#3a3a42', 10, 2.2); ctx.fillRect(x, y, 200, 240); ctx.restore();
      fillP(ctx, rrP(x + 8, y + 6, 200 * s - 16, 6, 3), '#4a4a55');
      for (const [cx2, cy2] of [[x + 12, y + 12], [x + 200 * s - 12, y + 12], [x + 12, y + 240 * s - 12], [x + 200 * s - 12, y + 240 * s - 12]]) { fillP(ctx, ellP(cx2, cy2, 9, 9), '#8a8a96'); fillP(ctx, ellP(cx2 - 2, cy2 - 3, 3, 3), PAP); }
      for (const [cy, rr] of [[y + 70 * s, 52 * s], [y + 175 * s, 38 * s]]) {
        inked(ellP(x + 100 * s, cy, rr, rr), '#3a3a3a', null, 6);
        strokeP(ctx, ellP(x + 100 * s, cy, rr * 0.75, rr * 0.75), '#55555f', 3);
        strokeP(ctx, P(p => p.arc(x + 100 * s, cy, rr * 0.88, Math.PI * 1.1, Math.PI * 1.55)), '#9a9aa8', 4);
        inked(ellP(x + 100 * s, cy, rr * 0.45, rr * 0.45), PAP, null, 5);
        fillP(ctx, ellP(x + 100 * s - rr * 0.14, cy - rr * 0.16, rr * 0.12, rr * 0.08), '#ffffff');
      }
      inked(rrP(x + 100 * s - 30, y + 240 * s - 34, 60, 18, 4), Y, null, 3); htext(ctx, 'VOLTA', x + 100 * s, y + 240 * s - 20, { size: 13, weight: 900, fill: INK, align: 'center' });
    }
    // motion "boom" rings off the speakers
    for (const k of [1, 2, 3]) strokeP(ctx, P(p => p.arc(140, 690, 90 + k * 40, -0.7, 0.7)), INK, 7 - k);

    // stage lip with footlights
    fillP(ctx, rrP(0, 856, 1010, 16, 0), INK);
    for (let x = 30; x < 1000; x += 80) { fillP(ctx, ellP(x, 864, 12, 6), Y); fillP(ctx, ellP(x - 3, 862, 4, 2), '#ffffff'); }
    // two spotlight beams crossing on the performer (pale halftone light)
    for (const [tx, w1] of [[250, 60], [880, 60]]) {
      const beam = polyP([[tx - w1, -20], [tx + w1, -20], [770, 900], [350, 900]]);
      ctx.save(); ctx.globalAlpha = 0.22; fillP(ctx, beam, PAP); ctx.restore();
      halftone(200, 0, 760, 900, 14, rgba('#ffffff', 0.55), (x, y) => 0.25 + y / 2400, beam);
    }
    // light pool + halftone contact shadow under the leap
    ctx.save(); ctx.globalAlpha = 0.35; fillP(ctx, ellP(565, 905, 300, 44), PAP); ctx.restore();
    halftone(300, 870, 540, 70, 10, INK, (x, y) => 1.15 - Math.hypot((x - 570) / 230, (y - 900) / 28), ellP(570, 900, 240, 30));
    // ---------- performer: Juno Volt, mid-leap with a bolt guitar ----------
    const MAIN = ctx; const heroC = document.createElement('canvas'); heroC.width = W; heroC.height = H; ctx = heroC.getContext('2d');
    // spiky hair behind the head
    const hx = 540, hy = 360;
    const hair = []; for (let i = 0; i < 18; i++) { const a = -Math.PI * 1.05 + i / 17 * Math.PI * 1.25, rr = i % 2 ? 78 : 150; hair.push([hx + 10 + Math.cos(a) * rr, hy - 10 + Math.sin(a) * rr * 0.9]); }
    inked(polyP(hair), R, dotsR === null ? null : dotTile('#a8142a', 16, 3.6));
    // back leg (bent, kicking back)
    inked(capP(510, 650, 420, 735, 38, 32), INK, null);
    inked(capP(420, 735, 455, 840, 32, 26), INK, null);
    inked(P(p => { p.roundRect(410, 820, 110, 54, 22); }), PAP, null);
    fillP(ctx, rrP(410, 856, 110, 18, 8), R); strokeP(ctx, rrP(410, 820, 110, 54, 22), INK, LW);
    // front leg (knee up)
    inked(capP(560, 650, 650, 700, 40, 34), '#2a2a2a', null);
    inked(capP(650, 700, 630, 810, 34, 28), '#2a2a2a', null);
    inked(P(p => { p.roundRect(600, 792, 120, 56, 22); }), PAP, null);
    fillP(ctx, rrP(600, 830, 120, 18, 8), R); strokeP(ctx, rrP(600, 792, 120, 56, 22), INK, LW);
    // torso: cyan jacket, yellow tee with a bolt
    const torso = blobP([[455, 440], [540, 420], [625, 445], [612, 560], [590, 668], [500, 672], [470, 560]]);
    inked(torso, B, dotsB);
    inked(polyP([[515, 440], [565, 438], [580, 600], [505, 604]]), Y, dotsY, 6);
    inked(polyP([[548, 470], [526, 520], [546, 520], [532, 566], [566, 506], [546, 506], [560, 470]]), R, null, 4);
    // head
    inked(ellP(hx, hy, 70, 76), '#ffd9b8', dotTile('#e89a7a', 12, 2.6));
    // bangs
    inked(polyP([[hx - 70, hy - 20], [hx - 40, hy - 90], [hx + 20, hy - 96], [hx + 72, hy - 40], [hx + 30, hy - 50], [hx + 10, hy - 30], [hx - 20, hy - 52], [hx - 40, hy - 20]]), R, null, 7);
    // closed happy eyes, shouting mouth
    strokeP(ctx, P(p => { p.arc(hx - 4, hy + 2, 14, Math.PI * 1.1, Math.PI * 1.9); }), INK, 7);
    strokeP(ctx, P(p => { p.arc(hx + 44, hy + 2, 13, Math.PI * 1.1, Math.PI * 1.9); }), INK, 7);
    inked(P(p => { p.moveTo(hx + 4, hy + 30); p.quadraticCurveTo(hx + 26, hy + 26, hx + 46, hy + 30); p.quadraticCurveTo(hx + 30, hy + 78, hx + 10, hy + 54); p.closePath(); }), '#8a1022', null, 6);
    fillP(ctx, ellP(hx + 24, hy + 56, 10, 6), '#ff8a9a');
    fillP(ctx, ellP(hx - 30, hy + 26, 14, 8), rgba(R, 0.55)); fillP(ctx, ellP(hx + 62, hy + 24, 10, 7), rgba(R, 0.55));
    // headphones band
    strokeP(ctx, P(p => p.arc(hx + 4, hy - 4, 80, Math.PI * 1.08, Math.PI * 1.98)), INK, 14);
    inked(rrP(hx - 96, hy - 30, 34, 62, 14), Y, null, 7);
    fillP(ctx, rrP(hx - 88, hy - 22, 8, 30, 4), '#ffffff');
    // raised eyebrows, hair shine, cheek sweat
    strokeP(ctx, P(p => { p.moveTo(hx - 22, hy - 26); p.quadraticCurveTo(hx - 6, hy - 36, hx + 10, hy - 28); }), INK, 6);
    strokeP(ctx, P(p => { p.moveTo(hx + 32, hy - 28); p.quadraticCurveTo(hx + 46, hy - 36, hx + 60, hy - 26); }), INK, 6);
    for (const [a, b2, c2, d2] of [[hx - 30, hy - 70, hx + 6, hy - 84], [hx + 30, hy - 74, hx + 50, hy - 58]]) strokeP(ctx, polyP([[a, b2], [c2, d2]], false), '#ff9aa8', 5);
    // jacket collar + zip + cuffs
    inked(polyP([[470, 446], [515, 438], [508, 492]]), '#1688bd', null, 5);
    inked(polyP([[612, 448], [566, 436], [580, 492]]), '#1688bd', null, 5);
    strokeP(ctx, P(p => { p.moveTo(482, 560); p.quadraticCurveTo(492, 600, 486, 640); }), INK, 4);
    strokeP(ctx, P(p => { p.moveTo(598, 520); p.quadraticCurveTo(590, 556, 600, 590); }), INK, 4);
    // guitar: a lightning-bolt body, neck reaching up-left
    ctx.save(); ctx.translate(540, 610); ctx.rotate(0.5);
    inked(rrP(-330, -18, 300, 36, 8), '#8a5a2a', null, 7);
    for (let i = 0; i < 6; i++) fillP(ctx, rrP(-310 + i * 46, -18, 5, 36, 1), '#d0c0a0');
    inked(polyP([[-360, -34], [-320, -34], [-320, 34], [-372, 30]]), INK, null, 6);
    inked(polyP([[-60, -80], [60, -96], [20, -20], [110, -30], [-10, 100], [20, 20], [-80, 34]]), Y, dotsY, LW);
    fillP(ctx, rrP(-40, -12, 70, 22, 6), INK);
    for (let i = 0; i < 4; i++) strokeP(ctx, polyP([[-330, -12 + i * 8], [20, -12 + i * 8]], false), PAP, 2);
    ctx.restore();
    // fretting arm (to the neck)
    inked(capP(470, 470, 400, 560, 30, 26), B, dotsB);
    inked(capP(400, 560, 330, 470, 26, 22), '#ffd9b8', null);
    inked(ellP(322, 462, 30, 26), '#ffd9b8', null, 7);
    // windmill arm, raised high
    inked(capP(610, 470, 690, 370, 30, 26), B, dotsB);
    inked(capP(690, 370, 720, 250, 26, 22), '#ffd9b8', null);
    inked(ellP(724, 228, 34, 32), '#ffd9b8', null, 7);
    // cuffs, wristband, shoelaces, trouser folds
    inked(capP(674, 392, 686, 376, 14, 14), '#1688bd', null, 5);
    inked(rrP(700, 262, 46, 22, 6), R, null, 5);
    inked(capP(392, 548, 406, 566, 13, 13), '#1688bd', null, 5);
    for (const [x0, y0] of [[436, 826], [628, 798]]) for (let k = 0; k < 3; k++) strokeP(ctx, polyP([[x0 + k * 18, y0], [x0 + k * 18 + 12, y0 + 10]], false), INK, 4);
    strokeP(ctx, P(p => { p.moveTo(600, 690); p.quadraticCurveTo(620, 700, 640, 690); }), '#555', 4);
    strokeP(ctx, P(p => { p.moveTo(440, 720); p.quadraticCurveTo(452, 735, 470, 732); }), '#444', 4);
    // ---- composite the hero: halftone drop shadow, ink + paper "pop" outline ----
    ctx = MAIN;
    function tintC(src, fill) { const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d'); x.drawImage(src, 0, 0); x.globalCompositeOperation = 'source-in'; x.fillStyle = fill; x.fillRect(0, 0, W, H); return c; }
    const hInk = tintC(heroC, INK), hPap = tintC(heroC, PAP), hDot = tintC(heroC, dotTile('#b0122a', 12, 3.4));
    ctx.drawImage(hDot, 30, 18);
    for (let a = 0; a < 20; a++) ctx.drawImage(hInk, Math.cos(a / 20 * 6.283) * 19, Math.sin(a / 20 * 6.283) * 19);
    for (let a = 0; a < 16; a++) ctx.drawImage(hPap, Math.cos(a / 16 * 6.283) * 12, Math.sin(a / 16 * 6.283) * 12);
    ctx.drawImage(heroC, 0, 0);
    // flying sweat drops
    for (const [x, y, rot] of [[430, 270, -0.6], [400, 320, -0.9], [650, 290, 0.5]]) { ctx.save(); ctx.translate(x, y); ctx.rotate(rot); inked(P(p => { p.moveTo(0, -18); p.quadraticCurveTo(12, 2, 0, 10); p.quadraticCurveTo(-12, 2, 0, -18); }), B, null, 4); ctx.restore(); }
    for (const [a, l] of [[-0.6, 70], [-1.1, 80], [-1.6, 70], [0.1, 60]]) strokeP(ctx, polyP([[724 + Math.cos(a) * 52, 228 + Math.sin(a) * 52], [724 + Math.cos(a) * (52 + l), 228 + Math.sin(a) * (52 + l)]], false), INK, 7);
    // string vibration + flying notes
    for (const k of [0, 1, 2]) strokeP(ctx, P(p => { p.moveTo(660 + k * 26, 560); p.quadraticCurveTo(680 + k * 26, 590, 660 + k * 26, 620); }), INK, 6);
    function eighth(x, y, s, col, rot) { ctx.save(); ctx.translate(x, y); ctx.rotate(rot); inked(ellP(0, 0, 22 * s, 16 * s, -0.4), col, null, 6); inked(rrP(16 * s, -80 * s, 10 * s, 80 * s, 3), INK, null, 0); inked(polyP([[16 * s, -80 * s], [52 * s, -56 * s], [44 * s, -40 * s], [24 * s, -54 * s]]), INK, null, 0); ctx.restore(); }
    eighth(800, 470, 0.9, PAP, -0.2); eighth(780, 690, 0.8, R, 0.3);

    // confetti in the air
    const cf = RNG(909);
    for (let i = 0; i < 26; i++) {
      const x = 300 + cf() * 760, y = 150 + cf() * 640;
      if (x > 760 && y < 450) continue;
      ctx.save(); ctx.translate(x, y); ctx.rotate(cf() * 6);
      inked(rrP(-9, -5, 18, 10, 2), [R, B, PAP, Y][i % 4], null, 3); ctx.restore();
    }
    // ---------- crowd silhouettes at the stage front ----------
    const tips = [];
    const crowd = P(p => { p.moveTo(0, H); for (let x = -20; x < 1100; x += 70) { const y = 975 + (r() * 30); p.lineTo(x, y + 40); p.arc(x + 35, y, 30, Math.PI, 0); if (r() < 0.62 && (x < 340 || x > 720)) { const ty = y - 62 - r() * 26; p.lineTo(x + 54, y - 26); p.lineTo(x + 66, ty); p.lineTo(x + 88, ty + 4); p.lineTo(x + 78, y - 18); tips.push([x + 77, ty + 2]); } p.lineTo(x + 70, y + 40); } p.lineTo(1100, H); p.closePath(); });
    fillP(ctx, crowd, Y);
    ctx.save(); ctx.translate(0, 7); fillP(ctx, crowd, INK); ctx.restore();
    const cr = RNG(77);
    tips.forEach(([x, y], i) => {
      const col = [B, R, PAP][i % 3], a = -0.5 + cr() * 1.0;
      ctx.save(); ctx.translate(x, y); ctx.rotate(a);
      ctx.globalAlpha = 0.35; fillP(ctx, ellP(0, -30, 20, 48), col); ctx.globalAlpha = 1;
      inked(rrP(-6, -62, 12, 64, 6), col, null, 4); fillP(ctx, rrP(-2, -56, 3, 40, 2), '#ffffff');
      fillP(ctx, ellP(0, 0, 13, 11), INK);
      ctx.restore();
    });

    // ---------- note highway ----------
    const T = 150, BOT = 1080, HL = 860;
    const L = y => 1270 + (1000 - 1270) * (y - T) / (BOT - T), Rr = y => 1610 + (1880 - 1610) * (y - T) / (BOT - T);
    const laneX = (lane, y) => L(y) + (Rr(y) - L(y)) * (lane + 0.5) / 4, laneW = y => (Rr(y) - L(y)) / 4;
    const hw = polyP([[L(T), T], [Rr(T), T], [Rr(BOT), BOT], [L(BOT), BOT]]);
    inked(hw, '#1c1c24', null, 12);
    halftone(1000, T, 900, BOT - T, 18, '#2c3a50', (x, y) => (y - T) / (BOT - T) * 0.9, hw);
    for (let i = 1; i < 4; i++) strokeP(ctx, polyP([[L(T) + (Rr(T) - L(T)) * i / 4, T], [L(BOT) + (Rr(BOT) - L(BOT)) * i / 4, BOT]], false), '#4a5a70', 4);
    // beat lines across the highway
    for (const y of [250, 380, 530, 700]) strokeP(ctx, polyP([[L(y), y], [Rr(y), y]], false), '#3a4458', 3);
    // track top cap
    inked(rrP(L(T) - 20, T - 30, Rr(T) - L(T) + 40, 40, 10), INK, null, 0);
    const LC = [R, Y, B, PAP];
    // hold note in lane 2 (being held)
    const hx2 = y => laneX(2, y), hwid = y => laneW(y) * 0.32;
    inked(polyP([[hx2(500) - hwid(500), 500], [hx2(500) + hwid(500), 500], [hx2(HL) + hwid(HL), HL], [hx2(HL) - hwid(HL), HL]]), B, dotsB, 7, -8, 0);
    function note(lane, y, glow) {
      const x = laneX(lane, y), lw = laneW(y), nw = lw * 0.8, nh = lw * 0.34, s = lw / 190;
      inked(rrP(x - nw / 2, y - nh / 2, nw, nh, nh / 2), LC[lane], lane === 1 ? dotsY : lane === 0 ? dotTile('#a8142a', 14, 3) : lane === 2 ? dotsB : dotsInk, Math.max(5, 9 * s), 0, -nh * 0.45);
      fillP(ctx, rrP(x - nw * 0.32, y - nh * 0.32, nw * 0.4, nh * 0.18, nh * 0.09), '#ffffff');
    }
    for (const [lane, y] of [[3, 245], [0, 300], [1, 400], [2, 500], [3, 610], [3, 790], [1, 560], [0, 205], [2, 265]]) note(lane, y);
    // receptors on the hit line
    inked(polyP([[L(HL) - 10, HL - 16], [Rr(HL) + 10, HL - 16], [Rr(HL) + 10, HL + 16], [L(HL) - 10, HL + 16]]), Y, null, 8);
    for (let i = 0; i < 4; i++) {
      const x = laneX(i, HL), lw = laneW(HL), pressed = i === 1 || i === 2;
      inked(ellP(x, HL, lw * 0.4 * (pressed ? 1.08 : 1), lw * 0.2 * (pressed ? 1.08 : 1)), pressed ? LC[i] : '#2a2a34', null, 9);
      inked(ellP(x, HL, lw * 0.22, lw * 0.1), pressed ? PAP : LC[i], null, 6);
    }
    // key labels under the receptors
    // hit burst on lane 1 + hold sparks on lane 2
    const bx = laneX(1, HL), by = HL - 20;
    inked(burstP(bx, by, 150, 70, 12, 7), PAP, null, 8);
    inked(burstP(bx, by, 96, 50, 10, 9), Y, null, 7);
    fillP(ctx, ellP(bx, by, 34, 24), '#ffffff');
    for (let i = 0; i < 9; i++) { const a = -Math.PI * 0.1 - i / 8 * Math.PI * 0.8, x = laneX(2, HL); strokeP(ctx, polyP([[x + Math.cos(a) * 60, HL - 10 + Math.sin(a) * 40], [x + Math.cos(a) * 110, HL - 10 + Math.sin(a) * 80]], false), PAP, 7); }

    ['D', 'F', 'J', 'K'].forEach((k, i) => { const x = laneX(i, 960), lw = laneW(960); inked(rrP(x - 34, 932, 68, 60, 12), PAP, null, 6); htext(ctx, k, x, 978, { size: 40, weight: 900, fill: INK, align: 'center' }); void lw; });
    // ---------- judgement word + combo ----------
    // jagged balloon behind the judgement
    inked(burstP(1010, 640, 240, 170, 14, 31), PAP, null, 10);
    halftone(760, 480, 500, 320, 16, rgba(B, 0.9), (x, y) => (Math.hypot(x - 1010, (y - 640) * 1.3) / 240) - 0.45, burstP(1010, 640, 240, 170, 14, 31));
    word('SPOT ON!', 1010, 668, 112, Y, -0.1, R, 16);
    word('+300', 1120, 740, 46, PAP, -0.1, INK, 10);
    // combo
    word('128', 975, 330, 190, PAP, -0.08, B, 18);
    word('COMBO', 965, 410, 64, Y, -0.08, R, 12);
    inked(ellP(1196, 196, 48, 48), R, null, 9);
    htext(ctx, 'x4', 1196, 213, { size: 50, weight: 900, fill: PAP, stroke: INK, lw: 8, align: 'center', italic: true });

    // ---------- HUD: song progress, score, hype meter ----------
    // song caption box (comic caption)
    inked(rrP(40, 30, 860, 104, 6), PAP, null, 8);
    htext(ctx, 'NEON ALLEY STOMP', 70, 76, { size: 34, weight: 900, fill: INK, italic: true });
    htext(ctx, 'JUNO VOLT  ·  HARD', 440, 76, { size: 26, weight: 800, fill: R, italic: true });
    inked(rrP(70, 92, 800, 26, 13), '#2a2a34', null, 6);
    fillP(ctx, rrP(74, 96, 792 * 0.62, 18, 9), Y); ctx.save(); ctx.clip(rrP(74, 96, 792 * 0.62, 18, 9)); ctx.fillStyle = dotsY; ctx.fillRect(74, 106, 600, 12); ctx.restore();
    for (const f of [0.25, 0.5, 0.75]) fillP(ctx, rrP(70 + 800 * f - 2, 92, 4, 26, 1), INK);
    inked(polyP(star(70 + 800 * 0.62, 105, 26, 12)), R, null, 6);
    htext(ctx, '2:04 / 3:20', 880, 76, { size: 26, weight: 900, fill: INK, align: 'right' });
    // score box
    inked(rrP(1480, 30, 400, 104, 6), INK, null, 0);
    htext(ctx, 'SCORE', 1510, 70, { size: 26, weight: 900, fill: Y, italic: true });
    htext(ctx, '482,930', 1856, 118, { size: 60, weight: 900, fill: PAP, align: 'right', italic: true });
    htext(ctx, '98.4%', 1856, 70, { size: 28, weight: 900, fill: B, align: 'right' });
    // hype meter (left, vertical in a caption)
    inked(rrP(40, 312, 300, 54, 6), PAP, null, 7);
    htext(ctx, 'HYPE', 54, 350, { size: 26, weight: 900, fill: INK, italic: true });
    for (let i = 0; i < 8; i++) { const on = i < 6; inked(rrP(141 + i * 24, 324, 18, 30, 4), on ? (i > 4 ? R : i > 2 ? Y : B) : '#d8ccb0', null, 4); }
    // tally of judgements (small)
    inked(rrP(40, 160, 220, 140, 6), Y, null, 7);
    [['SPOT ON', '412', R], ['NICE', '37', INK], ['LATE', '4', B]].forEach(([a, b, c], i) => { htext(ctx, a, 58, 200 + i * 38, { size: 24, weight: 900, fill: c, italic: true }); htext(ctx, b, 242, 200 + i * 38, { size: 24, weight: 900, fill: INK, align: 'right' }); });
    // light paper grain
  }
};
