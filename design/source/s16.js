// 16 Flat geometric — flat vector shapes built only from circles, triangles and rectangles. No outlines.
// One gradient only (the sky). Long flat shadows cast to the right from a low top-left light. Shared dusk-hill scene.
GENRES['16'] = {
  draw(ctx) {
    const r = RNG(1616);
    const C = {
      skyT: '#1d2552', skyB: '#ee8a6c', moon: '#ffe8ae', star: '#fff3d0',
      far: '#7a5f9e', mid: '#56508e', near: '#3a4274', tree: '#2c3462',
      hill: '#3e7d68', hillD: '#2d5f52', hillL: '#5c9e7c',
      stone: '#bdb4cc', stoneD: '#8b83a8', dark: '#2a2548',
      cloak: '#e2523c', cloakD: '#b73c31', scarf: '#ffc94a', skin: '#f6caa0', leg: '#2e2950', boot: '#1d1b33',
      fox: '#f38a35', foxD: '#cf6a26', cream: '#fff1dc', lamp: '#ffd65a', ink: '#1d1b33',
    };
    const circle = (x, y, rr, col) => { ctx.fillStyle = col; ctx.beginPath(); ctx.arc(x, y, rr, 0, Math.PI * 2); ctx.fill(); };
    const tri = (pts, col) => { ctx.fillStyle = col; ctx.beginPath(); ctx.moveTo(pts[0][0], pts[0][1]); ctx.lineTo(pts[1][0], pts[1][1]); ctx.lineTo(pts[2][0], pts[2][1]); ctx.closePath(); ctx.fill(); };
    const rect = (x, y, w, h, col) => { ctx.fillStyle = col; ctx.fillRect(x, y, w, h); };
    const half = (x, y, rr, col, a0 = Math.PI, a1 = Math.PI * 2, c2 = ctx) => { c2.fillStyle = col; c2.beginPath(); c2.arc(x, y, rr, a0, a1); c2.closePath(); c2.fill(); };
    // a solid copy of a drawing, sheared flat along the ground to the right (long flat shadow), clipped to the hill
    function longShadow(drawFn, bx, by, len = 2.6, alpha = 0.32, clip, squash = 0.3) {
      const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d');
      x.translate(bx, by); x.transform(1, 0, -len, -squash, 0, 0); drawFn(x, '#000');
      ctx.save(); if (clip) ctx.clip(clip); ctx.globalAlpha = alpha; ctx.drawImage(c, 0, 0); ctx.restore();
    }
    // the hill = one huge circle; the tower stands on a second one
    const HC = [760, 2480, 1730], TC = [1500, 1760, 1000];
    const hillPath = P(p => { p.arc(HC[0], HC[1], HC[2], 0, Math.PI * 2); p.moveTo(TC[0] + TC[2], TC[1]); p.arc(TC[0], TC[1], TC[2], 0, Math.PI * 2); });
    const gy = x => Math.min(HC[1] - Math.sqrt(Math.max(0, HC[2] ** 2 - (x - HC[0]) ** 2)), TC[1] - Math.sqrt(Math.max(0, TC[2] ** 2 - (x - TC[0]) ** 2)));

    // ---------- sky: the one gradient ----------
    vgradFill(ctx, 0, 0, W, H, [[0, C.skyT], [0.62, '#7a5a96'], [0.8, C.skyB], [1, C.skyB]]);
    // moon: two circles make a crescent-lit full moon; flat halo rings
    circle(300, 190, 150, 'rgba(255,232,174,0.06)'); circle(300, 190, 118, 'rgba(255,232,174,0.08)');
    circle(300, 190, 86, C.moon); circle(270, 165, 16, '#f2d896'); circle(332, 222, 11, '#f2d896'); circle(318, 150, 7, '#f2d896');
    // stars: small circles and rotated squares
    [[520, 90], [700, 160], [860, 70], [1040, 140], [1230, 60], [1400, 130], [1600, 80], [1780, 170], [150, 330], [620, 300], [1150, 250], [1700, 300], [960, 220], [430, 200]].forEach(([x, y], i) => {
      if (i % 3 === 0) { ctx.save(); ctx.translate(x, y); ctx.rotate(Math.PI / 4); rect(-6, -6, 12, 12, C.star); ctx.restore(); } else circle(x, y, i % 2 ? 3.5 : 5, C.star);
    });
    // ---------- far: big triangles (mountains) ----------
    for (const [x, h, w] of [[120, 230, 520], [520, 170, 460], [900, 250, 560], [1300, 300, 600], [1720, 210, 520], [2000, 260, 500]]) {
      tri([[x - w / 2, 640], [x, 640 - h], [x + w / 2, 640]], C.far);
      tri([[x, 640 - h], [x + w / 2, 640], [x + w * 0.12, 640]], 'rgba(30,20,60,0.18)'); // flat shaded right face
    }
    // ---------- mid: overlapping circles ----------
    for (const [x, rr] of [[60, 260], [420, 300], [820, 240], [1180, 320], [1560, 280], [1900, 300]]) circle(x, 690 + rr * 0.55, rr, C.mid);
    rect(0, 690, W, 400, C.mid);
    // ---------- near: smaller circles + geometric trees ----------
    for (const [x, rr] of [[0, 180], [300, 160], [620, 200], [980, 170], [1300, 190], [1640, 170], [1940, 190]]) circle(x, 760 + rr * 0.5, rr, C.near);
    rect(0, 760, W, 330, C.near);
    for (const [x, s, round] of [[170, 1, 0], [240, 0.8, 1], [1060, 0.9, 0], [1120, 1.2, 0], [1190, 0.85, 1], [1760, 1, 0], [1830, 0.8, 1]]) {
      const y = 700 - (x > 1000 && x < 1300 ? 30 : 0);
      rect(x - 5 * s, y - 20 * s, 10 * s, 40 * s, C.tree);
      if (round) circle(x, y - 46 * s, 34 * s, C.tree); else { tri([[x - 34 * s, y - 14 * s], [x, y - 110 * s], [x + 34 * s, y - 14 * s]], C.tree); }
    }

    // ---------- main hill ----------
    ctx.fillStyle = C.hill; ctx.fill(hillPath);
    // flat darker band lower down (a second, bigger circle) and light grass dots
    ctx.save(); ctx.clip(hillPath); circle(HC[0] + 200, HC[1] + 260, HC[2], C.hillD); ctx.restore();
    // ---------- ruined tower (rectangles + triangles) ----------
    const tx = 1480, tb = gy(1480) + 24, tw = 200, th = 470;
    const tower = (x, col) => {
      const f = c => col || c;
      x.fillStyle = f(C.stone); x.fillRect(tx - tw / 2, tb - th + 120, tw, th - 120);
      // broken top: uneven rectangular battlements
      [[0, 30, 44], [44, 0, 30], [74, 64, 30], [104, 110, 36], [140, 150, 30], [170, 196, 30]].forEach(([dx, dy, w]) => { x.fillRect(tx - tw / 2 + dx, tb - th + dy, w, 140); });
      if (!col) {
        // flat shaded right half (light from top-left)
        x.fillStyle = C.stoneD; x.fillRect(tx + 20, tb - th + 120, tw / 2 - 20, th - 120); x.fillRect(tx + 20, tb - th + 64, 50, 60); x.fillRect(tx + 70, tb - th + 196, 30, 60);
        // a crack (triangle) and stone blocks (rectangles)
        tri([[tx - 56, tb - th + 30], [tx - 36, tb - th + 30], [tx - 48, tb - th + 110]], C.near);
        for (let row = 0; row < 8; row++) for (let k = 0; k < 3; k++) { const bx = tx - tw / 2 + 14 + k * 64 + (row % 2) * 26, by = tb - 60 - row * 46; if (bx + 34 < tx + tw / 2) rect(bx, by, 34, 8, row % 2 ? 'rgba(42,37,72,0.18)' : 'rgba(255,255,255,0.12)'); }
        // arched window and door: rectangle + half circle
        rect(tx - 26, tb - 300, 52, 54, C.dark); half(tx, tb - 300, 26, C.dark);
        rect(tx - 36, tb - 84, 72, 84, C.dark); half(tx, tb - 84, 36, C.dark);
        // fallen blocks
        rect(tx + 124, tb - 30, 50, 30, C.stone); rect(tx + 124 + 30, tb - 30, 20, 30, C.stoneD);
        ctx.save(); ctx.translate(tx - 150, tb - 10); ctx.rotate(-0.25); rect(-24, -14, 48, 28, C.stone); ctx.restore();
      }
    };
    longShadow((x, col) => { const s = x.getTransform(); x.translate(-tx, -tb); tower(x, col); x.setTransform(s); }, tx, tb, 1.0, 0.3, hillPath, 0.5);
    tower(ctx);

    // ---------- characters ----------
    const WX = 768, WY = gy(768) + 6, FX = 1022, FY = gy(1022) + 6, S = 1.42, SF = 1.38; // wanderer about 336 px tall
    const LX = WX + 76 * S, LY = WY - 70 * S;
    function wanderer(x, col) {
      const f = c => col || c; const T = (p, c) => { x.fillStyle = f(c); x.beginPath(); x.moveTo(p[0][0], p[0][1]); x.lineTo(p[1][0], p[1][1]); x.lineTo(p[2][0], p[2][1]); x.closePath(); x.fill(); };
      const Cc = (cx, cy, rr, c) => { x.fillStyle = f(c); x.beginPath(); x.arc(cx, cy, rr, 0, Math.PI * 2); x.fill(); };
      const R = (rx, ry, w, h, c, rot = 0) => { x.save(); x.translate(rx, ry); x.rotate(rot); x.fillStyle = f(c); x.fillRect(-w / 2, 0, w, h); x.restore(); };
      R(-6, -64, 18, 56, C.leg, 0.36); R(-30, -12, 30, 12, C.boot); // back leg
      T([[-6, -140], [-86, -128], [-30, -118]], C.scarf);                        // scarf tail
      T([[0, -170], [-64, -42], [56, -50]], C.cloak); T([[0, -170], [16, -48], [56, -50]], C.cloakD); // cloak (two flat tones: shade on the right)
      R(14, -62, 18, 54, C.leg, -0.32); R(32, -12, 34, 12, C.boot);              // front leg
      R(22, -132, 18, 52, C.cloakD, -1.15);                                      // arm forward
      Cc(68, -108, 10, C.skin);
      if (!col) { x.fillStyle = C.ink; x.fillRect(66, -100, 4, 12); }
      R(76, -100, 24, 6, C.ink); x.fillStyle = f(C.lamp); x.fillRect(64, -94, 24, 36); R(76, -58, 30, 6, C.ink); // lantern
      Cc(6, -172, 38, C.cloak); if (!col) half(6, -172, 38, C.cloakD, -Math.PI * 0.35, Math.PI * 0.65, x); T([[-30, -186], [-56, -236], [8, -206]], C.cloak); // hood + point (right half in shade)
      Cc(20, -170, 22, C.skin);
      if (!col) { Cc(30, -174, 3.8, C.ink); Cc(24, -160, 5, 'rgba(230,100,90,0.5)'); }
      x.fillStyle = f(C.scarf); x.fillRect(-16, -150, 48, 14);
    }
    function fox(x, col) {
      const f = c => col || c; const T = (p, c) => { x.fillStyle = f(c); x.beginPath(); x.moveTo(p[0][0], p[0][1]); x.lineTo(p[1][0], p[1][1]); x.lineTo(p[2][0], p[2][1]); x.closePath(); x.fill(); };
      const Cc = (cx, cy, rr, c) => { x.fillStyle = f(c); x.beginPath(); x.arc(cx, cy, rr, 0, Math.PI * 2); x.fill(); };
      const R = (rx, ry, w, h, c, rot = 0) => { x.save(); x.translate(rx, ry); x.rotate(rot); x.fillStyle = f(c); x.fillRect(-w / 2, 0, w, h); x.restore(); };
      R(-26, -28, 9, 28, C.foxD, 0.2); R(20, -28, 9, 28, C.foxD, -0.2);
      T([[-30, -44], [-64, -116], [-48, -40]], C.fox); T([[-64, -116], [-56, -96], [-46, -110]], C.cream); // tail: tall triangle, cream tip
      Cc(-26, -36, 16, C.fox); Cc(24, -38, 18, C.fox); x.fillStyle = f(C.fox); x.fillRect(-26, -54, 50, 34); // body: capsule from circles + rect
      x.fillStyle = f(C.cream); x.fillRect(-14, -26, 40, 6);
      R(-12, -28, 9, 28, C.fox, -0.2); R(32, -28, 9, 28, C.fox, 0.25);
      Cc(48, -54, 17, C.fox); T([[54, -64], [88, -48], [52, -42]], C.fox); T([[60, -50], [88, -48], [56, -42]], C.cream); // head + snout
      T([[36, -62], [42, -90], [52, -66]], C.foxD); T([[48, -66], [60, -92], [64, -62]], C.fox); // ears
      if (!col) { Cc(88, -48, 3.5, C.ink); Cc(54, -56, 3.2, C.ink); }
    }
    const atW = (x, col) => { const s = x.getTransform(); x.scale(S, S); wanderer(x, col); x.setTransform(s); };
    const atF = (x, col) => { const s = x.getTransform(); x.scale(SF, SF); fox(x, col); x.setTransform(s); };
    // long flat shadows: the same circles/triangles/rectangles, merged into simple solid shapes (legs as one block),
    // projected toward the bottom-right along the slope, so they read as shapes, not streaks
    const poly = (x, pts) => { x.beginPath(); x.moveTo(pts[0][0], pts[0][1]); for (const p of pts.slice(1)) x.lineTo(p[0], p[1]); x.closePath(); x.fill(); };
    const wShadow = (x) => { const s = x.getTransform(); x.scale(S, S); x.fillStyle = '#000';
      poly(x, [[-36, 0], [40, 0], [40, -50], [-36, -50]]); poly(x, [[4, -186], [-62, -40], [60, -46]]); x.beginPath(); x.arc(6, -176, 40, 0, 7); x.fill(); x.setTransform(s); };
    const fShadow = (x) => { const s = x.getTransform(); x.scale(SF, SF); x.fillStyle = '#000';
      poly(x, [[-30, 0], [34, 0], [40, -40], [-36, -40]]); x.fillRect(-36, -56, 82, 30); x.beginPath(); x.arc(48, -52, 18, 0, 7); x.fill();
      poly(x, [[-34, -44], [-60, -108], [-46, -40]]); x.setTransform(s); };
    longShadow(wShadow, WX, WY, 1.0, 0.3, hillPath, 0.5); longShadow(fShadow, FX, FY, 1.0, 0.3, hillPath, 0.5);
    // lantern light: flat translucent rings (no gradient)
    for (const [rr, a] of [[190, 0.06], [120, 0.08], [60, 0.12]]) circle(LX, LY, rr, `rgba(255,214,90,${a})`);
    ctx.save(); ctx.translate(WX, WY); atW(ctx); ctx.restore();
    ctx.save(); ctx.translate(FX, FY); atF(ctx); ctx.restore();
    circle(LX, LY, 9, '#fff6d6');

    // ---------- fireflies: dot + flat halo ----------
    for (let i = 0; i < 14; i++) {
      const x = 360 + r() * 1340, y = 380 + r() * 420; if (Math.abs(x - 1480) < 110 && y < 760) continue; if (x > 640 && x < 1100 && y > 440) continue;
      circle(x, y, 16, 'rgba(255,236,140,0.12)'); circle(x, y, 4.5, '#fff1a0');
    }
    // grass tufts: little triangle clusters on the hill
    for (let i = 0; i < 26; i++) {
      const x = 470 + r() * 1440, y = gy(x) + 120 + r() * 200; if (y > H - 20) continue;
      const s = 0.7 + r() * 0.6; for (let k = 0; k < 3; k++) tri([[x + (k - 1) * 12 * s - 7 * s, y], [x + (k - 1) * 14 * s, y - (22 + (k % 2) * 12) * s], [x + (k - 1) * 12 * s + 7 * s, y]], C.hillL);
      if (i % 4 === 0) circle(x + 3, y - 38 * s, 7 * s, i % 8 ? C.cream : C.scarf);
    }

    // ---------- foreground: big dark flat shapes cut by the frame (a circle bush and triangle blades) ----------
    circle(1890, 1110, 150, '#22463c'); circle(1720, 1150, 110, '#22463c');
    for (const [x, h, w] of [[1680, 150, 40], [1730, 210, 46], [1790, 170, 44], [1846, 250, 52], [1900, 200, 50]]) tri([[x - w / 2, H + 2], [x + w * 0.25, H - h], [x + w / 2, H + 2]], '#1b3a32');
    tri([[-10, H + 2], [40, H - 150], [80, H + 2]], '#1b3a32');

    // ---------- label card: flat rectangle with a long flat shadow, circle swatches ----------
    const cx0 = 40, cy0 = 880, cw = 410, ch = 160;
    ctx.save(); ctx.fillStyle = 'rgba(20,20,40,0.3)'; ctx.beginPath(); ctx.moveTo(cx0 + cw, cy0); ctx.lineTo(cx0 + cw + 70, cy0 + 50); ctx.lineTo(cx0 + cw + 70, cy0 + ch + 50); ctx.lineTo(cx0 + 70, cy0 + ch + 50); ctx.lineTo(cx0, cy0 + ch); ctx.closePath(); ctx.fill(); ctx.restore();
    rect(cx0, cy0, cw, ch, '#fbf3e4'); rect(cx0, cy0, 12, ch, C.cloak);
    htext(ctx, '16 · Flat geometric', cx0 + 32, cy0 + 56, { size: 38, weight: 800, fill: C.ink });
    [C.skyT, C.skyB, C.hill, C.stone, C.cloak, C.fox].forEach((col, i) => {
      const x = cx0 + 58 + i * 60, y = cy0 + 108;
      if (i % 3 === 0) circle(x, y, 23, col); else if (i % 3 === 1) rect(x - 22, y - 22, 44, 44, col); else tri([[x - 25, y + 22], [x, y - 24], [x + 25, y + 22]], col);
    });
  },
};
