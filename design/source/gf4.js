// 15 Fighting game, mobile cartoon — clean HD vector, thick outlines, chibi fighters at sunset in a temple town.
// Key light = the low sun (back-left, warm); cool violet shadows; touch controls drawn as a real phone game HUD.
GENRES['f4'] = {
  draw(ctx) {
    const r = RNG(1504);
    const OL = '#2a1838', LW = 8;
    const C = {
      sky: ['#3a2a78', '#7a3a96', '#c2508e', '#f2805a', '#ffc46a', '#ffe7a0'],
      sun: ['#fff4c0', '#ffd870', '#ffb04a'],
      mount: '#9a5a9a', mount2: '#7c4488',
      town: '#5e3078', town2: '#4a2466', townLit: '#ffd27a',
      stone: ['#6e4a6e', '#9a6a7c', '#c88e88', '#e8b49a'],
      wood: ['#4a2430', '#7a3a3a', '#a85a44', '#d08a5a'],
      lantern: ['#a8202e', '#e8423a', '#ffb05a'],
      bamboo: ['#2e5a3a', '#4a8a4a', '#7ab85a', '#b8e07a'],
      cloth: ['#2a3a7a', '#3e5aa8', '#e8e4f4'],
    };
    const fillPath = (path, col) => { ctx.fillStyle = col; ctx.fill(path); };
    const out = (path, lw = LW, col = OL) => strokeP(ctx, path, col, lw);

    // ---------- sky ----------
    vgradFill(ctx, 0, 0, W, 700, [[0, C.sky[0]], [0.3, C.sky[1]], [0.55, C.sky[2]], [0.78, C.sky[3]], [0.92, C.sky[4]], [1, C.sky[5]]]);
    // sun with soft rings
    const SX = 700, SY = 560;
    for (let i = 5; i >= 1; i--) { ctx.fillStyle = rgba('#ffe6a0', 0.07 * (6 - i) / 2); ctx.beginPath(); ctx.arc(SX, SY, 230 + i * 70, 0, 7); ctx.fill(); }
    const sg = ctx.createRadialGradient(SX, SY - 40, 20, SX, SY, 230); sg.addColorStop(0, C.sun[0]); sg.addColorStop(0.7, C.sun[1]); sg.addColorStop(1, C.sun[2]);
    ctx.fillStyle = sg; ctx.beginPath(); ctx.arc(SX, SY, 230, 0, 7); ctx.fill();
    // sun stripes (retro bands near the bottom)
    ctx.save(); ctx.beginPath(); ctx.arc(SX, SY, 230, 0, 7); ctx.clip();
    for (let i = 0; i < 5; i++) { ctx.fillStyle = rgba(C.sky[3], 0.55); ctx.fillRect(SX - 240, SY + 40 + i * 34, 480, 6 + i * 3); }
    ctx.restore();
    // clouds: flat shapes, lit on the bottom by the sun, thin outlines
    function cloud(x, y, s, lit) {
      const p = blobP([[x - 160 * s, y + 20 * s], [x - 120 * s, y - 20 * s], [x - 60 * s, y - 30 * s], [x - 20 * s, y - 70 * s], [x + 50 * s, y - 60 * s], [x + 90 * s, y - 30 * s], [x + 150 * s, y - 20 * s], [x + 180 * s, y + 20 * s]]);
      fillPath(p, lit ? '#e87a8a' : '#9a4a9a');
      ctx.save(); ctx.clip(p); ctx.fillStyle = lit ? '#ffb07a' : '#c86a92'; ctx.fillRect(x - 200 * s, y + 2 * s, 400 * s, 40 * s); ctx.restore();
      strokeP(ctx, p, rgba(OL, 0.35), 4);
    }
    cloud(260, 200, 1.1, false); cloud(1500, 150, 1.3, false); cloud(1120, 330, 0.9, true); cloud(420, 400, 0.8, true); cloud(1780, 420, 0.7, true);
    // ---------- far mountains and a temple on the hill (no outline, hazy) ----------
    ctx.fillStyle = C.mount; ctx.fill(polyP([[0, 640], [0, 470], [160, 420], [330, 480], [520, 380], [700, 470], [880, 420], [1080, 500], [1300, 390], [1480, 330], [1640, 400], [1800, 360], [1920, 420], [1920, 640]]));
    ctx.fillStyle = C.mount2; ctx.fill(polyP([[0, 640], [0, 540], [240, 500], [420, 560], [640, 520], [900, 570], [1120, 520], [1360, 470], [1560, 520], [1760, 490], [1920, 530], [1920, 640]]));
    // castle-temple on the right peak
    function roofP(x, y, wd, ht) { return P(p => { p.moveTo(x - wd / 2 - 26, y + ht - 10); p.quadraticCurveTo(x - wd / 2 - 4, y + ht + 2, x - wd / 2 + 14, y + ht); p.lineTo(x + wd / 2 - 14, y + ht); p.quadraticCurveTo(x + wd / 2 + 4, y + ht + 2, x + wd / 2 + 26, y + ht - 10); p.quadraticCurveTo(x + wd * 0.3, y + ht * 0.55, x + wd * 0.22, y); p.lineTo(x - wd * 0.22, y); p.quadraticCurveTo(x - wd * 0.3, y + ht * 0.55, x - wd / 2 - 26, y + ht - 10); p.closePath(); }); }
    function roof(x, y, wd, ht, col) { ctx.fillStyle = col; ctx.fill(roofP(x, y, wd, ht)); }
    for (let k = 0; k < 3; k++) { const y = 330 + k * 36, wd = 70 + k * 30; ctx.fillStyle = '#6a3a80'; ctx.fillRect(1480 - wd / 2 + 10, y + 14, wd - 20, 26); roof(1480, y, wd, 18, '#5a2e72'); }
    // ---------- mid: temple town rooftops with lit windows ----------
    const tn = [];
    function house(x, base, wd, ht, roofH, col) {
      ctx.fillStyle = col; ctx.fillRect(x - wd / 2, base - ht, wd, ht);
      roof(x, base - ht - roofH, wd, roofH, col === C.town ? C.town2 : '#3a1a56');
      for (let i = 0; i < Math.floor(wd / 46); i++) { const wx = x - wd / 2 + 18 + i * 46; if (r() < 0.7) { ctx.fillStyle = C.townLit; ctx.fillRect(wx, base - ht + 22, 20, 18); ctx.fillStyle = rgba(C.townLit, 0.25); ctx.fillRect(wx - 6, base - ht + 16, 32, 30); } }
      tn.push([x, base - ht - roofH]);
    }
    house(120, 700, 220, 110, 40, C.town); house(360, 700, 180, 90, 36, C.town2); house(1040, 700, 200, 120, 44, C.town2); house(1260, 700, 230, 100, 40, C.town); house(1620, 700, 220, 120, 44, C.town2);
    // a tall five-tier pagoda behind the town (silhouette with warm rim)
    for (let k = 0; k < 5; k++) { const y = 280 + k * 66, wd = 110 + k * 22; ctx.fillStyle = '#4e2668'; ctx.fillRect(1840 - wd / 2 + 16, y + 26, wd - 32, 44); roof(1840, y, wd, 30, '#3c1c58'); ctx.fillStyle = rgba('#ffb070', 0.5); ctx.fillRect(1840 - wd / 2 - 20, y + 28, wd / 2, 3); }
    // bell tower on the left
    ctx.fillStyle = '#4e2668'; ctx.fillRect(560, 470, 90, 230); roof(605, 420, 140, 50, '#3c1c58'); ctx.fillStyle = '#ffcf6a'; ctx.beginPath(); ctx.arc(605, 520, 20, Math.PI, 0); ctx.lineTo(625, 545); ctx.lineTo(585, 545); ctx.fill();
    // haze over the town (air between us and it)
    vgradFill(ctx, 0, 560, W, 160, [[0, rgba('#ff9a7a', 0)], [1, rgba('#ff9a7a', 0.35)]]);

    // ---------- courtyard: flagstones in perspective ----------
    vgradFill(ctx, 0, 700, W, 380, [[0, C.stone[2]], [0.5, C.stone[1]], [1, C.stone[0]]]);
    const HZ = 640, VX = 960; // vanishing point for the joints
    ctx.save(); ctx.strokeStyle = rgba(OL, 0.55); ctx.lineWidth = 4;
    for (let i = -14; i <= 14; i++) { ctx.beginPath(); ctx.moveTo(VX + i * 70 * (700 - HZ) / 60, 700); ctx.lineTo(VX + i * 70 * (1080 - HZ) / 60, 1080); ctx.stroke(); }
    let yy = 700, rh = 22; while (yy < 1080) { ctx.beginPath(); ctx.moveTo(0, yy); ctx.lineTo(W, yy); ctx.stroke(); yy += rh; rh *= 1.32; }
    ctx.restore();
    // warm sunlit band near the horizon, then cracks and moss tufts
    vgradFill(ctx, 0, 700, W, 120, [[0, rgba('#ffd09a', 0.45)], [1, rgba('#ffd09a', 0)]]);
    ctx.fillStyle = C.stone[3]; ctx.fillRect(0, 700, W, 8); ctx.fillStyle = OL; ctx.fillRect(0, 696, W, 5);
    for (const [x, y] of [[300, 960], [1500, 880], [900, 1030], [1180, 760]]) strokeP(ctx, polyP([[x, y], [x + 30, y + 12], [x + 44, y + 6], [x + 70, y + 20]], false), rgba(OL, 0.6), 4);

    // ---------- courtyard wall with a tiled cap and a gate (stage boundary) ----------
    const wallP = polyP([[0, 618], [W, 618], [W, 702], [0, 702]]);
    fillP(ctx, wallP, '#b0707c'); ctx.fillStyle = '#8e5470'; ctx.fillRect(0, 668, W, 34);
    for (let x = 60; x < W; x += 180) { ctx.fillStyle = '#7a4466'; ctx.fillRect(x, 630, 14, 70); }
    ctx.fillStyle = rgba('#ffd09a', 0.5); ctx.fillRect(0, 630, W, 6);
    const wallCap = P(p => { p.moveTo(-10, 632); p.lineTo(W + 10, 632); p.lineTo(W + 10, 612); p.quadraticCurveTo(W / 2, 600, -10, 612); p.closePath(); });
    fillP(ctx, wallCap, '#4a2466'); for (let x = 0; x < W; x += 24) { ctx.fillStyle = '#5e3078'; ctx.fillRect(x, 614, 12, 16); }
    out(wallCap, 6); strokeP(ctx, polyP([[0, 702], [W, 702]], false), OL, 6);
    // gate in the wall, centre-right
    const gx = 1180;
    fillP(ctx, rrP(gx - 70, 560, 140, 142, 6), '#5e3078'); fillP(ctx, rrP(gx - 52, 590, 104, 112, 4), '#2e1446');
    ctx.fillStyle = rgba('#ffcf6a', 0.6); ctx.fillRect(gx - 52, 680, 104, 22);
    const groof = roofP(gx, 520, 160, 50); fillP(ctx, groof, '#3c1c58'); out(groof, 6); out(rrP(gx - 70, 560, 140, 142, 6), 6);
    // ---------- string of paper lanterns across the stage ----------
    const lantPts = []; for (let t = 0; t <= 1.0001; t += 0.02) { const x = -20 + t * 1960, y = 330 + Math.sin(t * Math.PI) * 110 - t * 30; lantPts.push([x, y]); }
    strokeP(ctx, polyP(lantPts, false), OL, 4);
    for (let i = 1; i < 12; i++) {
      const t = i / 12, x = -20 + t * 1960, y = 330 + Math.sin(t * Math.PI) * 110 - t * 30;
      ctx.fillStyle = rgba('#ffb05a', 0.22); ctx.beginPath(); ctx.arc(x, y + 34, 46, 0, 7); ctx.fill();
      ctx.fillStyle = OL; ctx.fillRect(x - 2, y, 4, 12);
      const lp = ellP(x, y + 34, 22, 26); cel(ctx, lp, C.lantern[1], C.lantern[0], OL, 5, 0, 8, -6);
      ctx.fillStyle = rgba('#ffd27a', 0.7); ctx.fillRect(x - 3, y + 14, 6, 40);
      ctx.fillStyle = OL; ctx.fillRect(x - 12, y + 8, 24, 6); ctx.fillRect(x - 10, y + 56, 20, 6);
    }
    // ---------- foreground left: a bamboo grove, partly out of frame ----------
    function bamboo(x, top, wd, col, lite) {
      const st = rrP(x - wd / 2, top, wd, 1100 - top, wd / 2); fillP(ctx, st, col); ctx.save(); ctx.clip(st); ctx.fillStyle = lite; ctx.fillRect(x - wd / 2 + 4, top, wd * 0.3, 1100); ctx.restore();
      for (let y = top + 60; y < 1080; y += 90) { strokeP(ctx, polyP([[x - wd / 2, y], [x + wd / 2, y]], false), OL, 5); ctx.fillStyle = lite; ctx.fillRect(x - wd / 2 + 2, y + 4, wd - 4, 5); }
      out(st, 6);
    }
    function leaf(x, y, a, len, col) { const p = P(q => { q.moveTo(x, y); q.quadraticCurveTo(x + Math.cos(a - 0.3) * len * 0.5, y + Math.sin(a - 0.3) * len * 0.5, x + Math.cos(a) * len, y + Math.sin(a) * len); q.quadraticCurveTo(x + Math.cos(a + 0.3) * len * 0.5, y + Math.sin(a + 0.3) * len * 0.5, x, y); }); fillP(ctx, p, col); out(p, 4); }
    bamboo(40, 120, 46, C.bamboo[1], C.bamboo[2]); bamboo(120, 250, 36, C.bamboo[0], C.bamboo[1]); bamboo(-10, 40, 40, C.bamboo[1], C.bamboo[3]);
    for (let i = 0; i < 22; i++) leaf(20 + r() * 150, 120 + r() * 420, (r() < 0.5 ? -0.4 : 0.6) + r() * 0.6 - (r() < 0.3 ? 2.6 : 0), 70 + r() * 50, r() < 0.5 ? C.bamboo[2] : C.bamboo[1]);
    // ---------- foreground right: a wooden snack stall with cloth curtains ----------
    const sx0 = 1690;
    const post1 = rrP(sx0, 360, 26, 420, 4), post2 = rrP(sx0 + 210, 360, 26, 420, 4);
    for (const p of [post1, post2]) { cel(ctx, p, C.wood[2], C.wood[1], OL, 6, 0, -8, 0); }
    const sroof = P(p => { p.moveTo(sx0 - 50, 390); p.lineTo(sx0 + 290, 390); p.lineTo(sx0 + 250, 330); p.lineTo(sx0 - 10, 330); p.closePath(); });
    cel(ctx, sroof, C.wood[1], C.wood[0], OL, 7, 0, 0, -16);
    for (let x = sx0 - 30; x < sx0 + 270; x += 30) strokeP(ctx, polyP([[x, 388], [x + 8, 334]], false), rgba(OL, 0.6), 3);
    for (let i = 0; i < 4; i++) { const cx = sx0 + 10 + i * 56, cp = P(p => { p.moveTo(cx, 392); p.lineTo(cx + 52, 392); p.lineTo(cx + 52, 500 - (i % 2) * 10); p.quadraticCurveTo(cx + 26, 512, cx, 500 - (i % 2) * 10); p.closePath(); });
      cel(ctx, cp, C.cloth[1], C.cloth[0], OL, 5, 0, -6, 0); ctx.strokeStyle = C.cloth[2]; ctx.lineWidth = 5; ctx.beginPath(); ctx.arc(cx + 26, 450, 13, 0, 7); ctx.stroke(); ctx.beginPath(); ctx.moveTo(cx + 14, 452); ctx.quadraticCurveTo(cx + 26, 440, cx + 38, 452); ctx.stroke(); }
    const counter = rrP(sx0 - 20, 640, 280, 70, 6); cel(ctx, counter, C.wood[3], C.wood[2], OL, 7, 0, 0, 10);
    const cfront = rrP(sx0 - 10, 706, 260, 90, 4); cel(ctx, cfront, C.wood[2], C.wood[1], OL, 7, 0, -10, 0);
    for (const [x, c] of [[sx0 + 20, '#ffe08a'], [sx0 + 80, '#ff9a6a'], [sx0 + 150, '#e8f0ff']]) { const b = ellP(x, 630, 24, 16); cel(ctx, b, c, mix(c, '#a05a6a', 0.35), OL, 5, 0, 6, 4); }
    const hl = ellP(sx0 + 120, 560, 30, 40); ctx.fillStyle = rgba('#ffb05a', 0.25); ctx.beginPath(); ctx.arc(sx0 + 120, 560, 70, 0, 7); ctx.fill(); cel(ctx, hl, '#ff6a3a', '#b02a2e', OL, 6, 0, 10, -6); ctx.fillStyle = OL; ctx.fillRect(sx0 + 106, 514, 28, 8); ctx.fillRect(sx0 + 108, 598, 24, 8);
    // ---------- fighters (chibi, cel shaded, thick outlines, warm sun rim on the left) ----------
    const RIM = '#ffb36a';
    function part(path, fill, shade, rim = true, dx = -14, dy = -12) {
      ctx.save(); ctx.fillStyle = shade; ctx.fill(path); ctx.clip(path);
      ctx.save(); ctx.translate(dx, dy); ctx.fillStyle = fill; ctx.fill(path); ctx.restore();
      if (rim) { ctx.save(); ctx.translate(7, 3); ctx.strokeStyle = RIM; ctx.globalAlpha = 0.85; ctx.lineWidth = 8; ctx.stroke(path); ctx.restore(); }
      ctx.restore(); out(path);
    }
    const line = (pts, lw = 5, col = OL) => strokeP(ctx, polyP(pts, false), col, lw);
    const curve = (fn, lw = 5, col = OL) => strokeP(ctx, P(fn), col, lw);
    function shadowAt(x, y, rx) { ctx.fillStyle = rgba(OL, 0.35); ctx.beginPath(); ctx.ellipse(x + 30, y, rx, 26, 0.04, 0, 7); ctx.fill(); }
    function sneaker(x, y, dir) {
      const p = P(q => { q.moveTo(x - 38 * dir, y + 18); q.lineTo(x - 40 * dir, y - 8); q.quadraticCurveTo(x - 30 * dir, y - 26, x - 4 * dir, y - 24); q.quadraticCurveTo(x + 30 * dir, y - 18, x + 44 * dir, y + 4); q.lineTo(x + 46 * dir, y + 18); q.closePath(); });
      part(p, '#f4f2fa', '#c8c0dc'); ctx.fillStyle = '#e8423a'; ctx.fill(polyP([[x - 20 * dir, y - 20], [x + 4 * dir, y - 22], [x - 6 * dir, y + 4], [x - 26 * dir, y + 4]])); ctx.fillStyle = OL; ctx.fillRect(x - 40, y + 12, 86, 8);
    }
    // --- MIKA (left, facing right): orange hair buns, teal hoodie, red gloves ---
    const mx = 650, my = 905;
    shadowAt(mx, my + 4, 160);
    // headband tails behind the head
    part(P(q => { q.moveTo(560, 470); q.quadraticCurveTo(500, 440, 440, 470); q.quadraticCurveTo(470, 480, 450, 510); q.quadraticCurveTo(510, 490, 568, 500); q.closePath(); }), '#e8423a', '#b02a3a');
    // back leg, back arm (further from us)
    part(capP(622, 782, 578, 872, 26, 24), '#2e3466', '#1e2248');
    sneaker(566, 884, 1);
    part(capP(612, 692, 638, 748, 22, 20), '#2a9a9a', '#1e6e7a'); part(capP(638, 748, 694, 700, 20, 18), '#2a9a9a', '#1e6e7a');
    part(ellP(704, 684, 30, 28), '#e8423a', '#b02a3a'); line([[690, 672], [716, 670]], 4); line([[688, 686], [718, 684]], 4);
    // front leg
    part(capP(680, 786, 724, 868, 27, 25), '#3a4280', '#262c5a'); line([[690, 790], [728, 864]], 5, '#e8e4f4');
    sneaker(744, 884, 1);
    // hoodie body
    const body = blobP([[596, 668], [662, 652], [706, 664], [726, 722], [716, 802], [656, 812], [600, 806], [584, 740]]);
    part(body, '#2ab0aa', '#1e7a82');
    curve(q => { q.moveTo(620, 760); q.quadraticCurveTo(660, 772, 700, 760); }, 5); line([[662, 668], [660, 800]], 4, rgba(OL, 0.7));
    ctx.fillStyle = '#e8e4f4'; ctx.fillRect(650, 694, 6, 26); ctx.fillRect(670, 694, 6, 30);   // hood strings
    // front arm: guard forward
    part(capP(694, 688, 760, 722, 24, 22), '#2ab0aa', '#1e7a82'); part(capP(760, 722, 796, 660, 22, 20), '#2ab0aa', '#1e7a82');
    part(ellP(804, 646, 34, 32), '#e8423a', '#b02a3a'); line([[786, 632], [818, 628]], 4); line([[784, 648], [820, 644]], 4); line([[786, 662], [814, 660]], 4);
    ctx.fillStyle = '#ffd2b0'; ctx.fillRect(782, 664, 26, 8);
    function mikaHead() {
    const head = ellP(652, 548, 118, 110);
    part(blobP([[548, 520], [560, 430], [640, 400], [730, 420], [770, 500], [740, 520], [652, 470], [560, 560]]), '#ff8a3a', '#d0562a');            // back hair mass
    part(ellP(578, 432, 40, 38), '#ff8a3a', '#d0562a'); part(ellP(712, 420, 40, 38), '#ff8a3a', '#d0562a');                                         // buns
    part(ellP(660, 560, 106, 96), '#ffd8b8', '#eaa888');                                                                                              // face
    part(P(q => { q.moveTo(548, 560); q.quadraticCurveTo(540, 450, 650, 440); q.quadraticCurveTo(760, 440, 772, 520); q.lineTo(744, 506); q.lineTo(726, 530); q.lineTo(702, 500); q.lineTo(676, 528); q.lineTo(652, 498); q.lineTo(620, 524); q.lineTo(600, 500); q.quadraticCurveTo(580, 540, 590, 600); q.closePath(); }), '#ff8a3a', '#d0562a'); // bangs
    part(P(q => { q.moveTo(552, 476); q.quadraticCurveTo(650, 450, 766, 486); q.lineTo(770, 510); q.quadraticCurveTo(650, 476, 550, 502); q.closePath(); }), '#e8423a', '#b02a3a', false); // headband
    ctx.fillStyle = '#ffffff'; ctx.beginPath(); ctx.arc(700, 486, 9, 0, 7); ctx.fill(); out(ellP(700, 486, 9, 9), 4);
    // eyes (near eye bigger), brows, smirk, blush
    for (const [ex, ey, sx2] of [[700, 566, 1], [628, 568, 0.82]]) {
      part(ellP(ex, ey, 22 * sx2, 30), '#ffffff', '#dcd8ec', false, 0, -8);
      ctx.fillStyle = '#3a2a5a'; ctx.beginPath(); ctx.ellipse(ex + 6 * sx2, ey + 4, 13 * sx2, 21, 0, 0, 7); ctx.fill();
      ctx.fillStyle = '#2aa0b0'; ctx.beginPath(); ctx.ellipse(ex + 6 * sx2, ey + 10, 9 * sx2, 11, 0, 0, 7); ctx.fill();
      ctx.fillStyle = '#ffffff'; ctx.beginPath(); ctx.arc(ex + 10 * sx2, ey - 6, 6, 0, 7); ctx.fill(); ctx.beginPath(); ctx.arc(ex + 2, ey + 14, 3, 0, 7); ctx.fill();
      line([[ex - 24 * sx2, ey - 46], [ex + 22 * sx2, ey - 36]], 9);
    }
    curve(q => { q.moveTo(676, 626); q.quadraticCurveTo(696, 636, 714, 620); }, 6);
    ctx.fillStyle = rgba('#ff7a8a', 0.55); ctx.beginPath(); ctx.ellipse(726, 604, 18, 9, 0, 0, 7); ctx.fill(); ctx.beginPath(); ctx.ellipse(610, 606, 14, 8, 0, 0, 7); ctx.fill();
    line([[748, 584], [756, 596], [746, 598]], 4);
    }
    mikaHead();
    // --- BUNTA (right, facing left): round, yellow sleeveless gi, green top-knot, round glasses ---
    const bx = 1290, by = 905;
    shadowAt(bx, by + 4, 170);
    // back arm (fist at the belly) and back leg
    part(capP(1352, 690, 1360, 760, 30, 28), '#f0b88a', '#d08a64'); part(ellP(1330, 772, 36, 34), '#f4f2fa', '#c8c0dc'); line([[1306, 764], [1352, 760]], 4); line([[1304, 780], [1354, 778]], 4);
    part(capP(1336, 806, 1366, 872, 32, 30), '#ffc83a', '#e0962a');
    function geta(x, y) { part(rrP(x - 46, y - 4, 92, 16, 6), '#a85a44', '#7a3a3a', false); ctx.fillStyle = OL; ctx.fillRect(x - 34, y + 12, 16, 14); ctx.fillRect(x + 18, y + 12, 16, 14); part(ellP(x, y - 14, 40, 16), '#f0b88a', '#d08a64'); line([[x - 10, y - 26], [x, y - 6], [x + 10, y - 26]], 5, '#2e2a5a'); }
    geta(1374, 888);
    // round body in the gi
    const belly = ellP(bx, 738, 112, 100);
    part(belly, '#ffc83a', '#e0962a');
    ctx.save(); ctx.clip(belly); ctx.fillStyle = '#f0b88a'; ctx.fill(polyP([[1250, 640], [1300, 640], [1278, 712]])); ctx.restore();
    line([[1236, 650], [1290, 740], [1330, 650]], 6); line([[1290, 740], [1300, 780]], 5, rgba(OL, 0.6));
    part(rrP(1180, 776, 222, 30, 12), '#2e2a3a', '#1a1626', false);                                                   // belt
    part(P(q => { q.moveTo(1262, 790); q.lineTo(1236, 846); q.lineTo(1256, 850); q.lineTo(1272, 800); q.closePath(); }), '#2e2a3a', '#1a1626', false);
    part(P(q => { q.moveTo(1272, 790); q.lineTo(1290, 850); q.lineTo(1308, 844); q.lineTo(1284, 790); q.closePath(); }), '#2e2a3a', '#1a1626', false);
    part(ellP(1272, 792, 16, 14), '#3e3a4a', '#2e2a3a', false);
    // front leg
    part(capP(1236, 812, 1204, 872, 33, 31), '#ffd45a', '#e0962a');
    geta(1196, 888);
    // front arm, fist forward (bandaged)
    part(capP(1222, 690, 1180, 676, 30, 26), '#f0b88a', '#d08a64');
    part(ellP(1150, 660, 42, 38), '#f4f2fa', '#c8c0dc'); line([[1118, 650], [1176, 640]], 4); line([[1114, 666], [1180, 660]], 4); line([[1122, 682], [1176, 680]], 4);
    function buntaHead() {
    part(ellP(1302, 420, 34, 30), '#3a8a5a', '#24603e'); part(rrP(1282, 440, 40, 14, 6), '#e8423a', '#b02a3a', false);
    part(ellP(1300, 548, 116, 108), '#f0b88a', '#d08a64');
    part(P(q => { q.moveTo(1186, 540); q.quadraticCurveTo(1190, 440, 1300, 438); q.quadraticCurveTo(1410, 440, 1416, 548); q.lineTo(1392, 520); q.lineTo(1372, 540); q.lineTo(1352, 496); q.lineTo(1320, 520); q.lineTo(1296, 486); q.lineTo(1264, 512); q.lineTo(1240, 482); q.lineTo(1214, 520); q.closePath(); }), '#3a8a5a', '#24603e');
    for (const [gx2, rr] of [[1246, 32], [1326, 28]]) {
      part(ellP(gx2, 566, rr, rr), '#cfe8ff', '#9ac0e8', false, -6, -6);
      line([[gx2 - rr * 0.5, 556], [gx2 - rr * 0.1, 544]], 5, '#ffffff');
      ctx.fillStyle = OL; ctx.beginPath(); ctx.ellipse(gx2 - 6, 572, 7, 9, 0, 0, 7); ctx.fill(); ctx.fillStyle = '#ffffff'; ctx.beginPath(); ctx.arc(gx2 - 8, 568, 3, 0, 7); ctx.fill();
      strokeP(ctx, ellP(gx2, 566, rr, rr), OL, 7);
    }
    line([[1278, 566], [1298, 566]], 6);
    line([[1218, 516], [1268, 528]], 10); line([[1306, 528], [1352, 514]], 10);
    const mouth = P(q => { q.moveTo(1228, 620); q.quadraticCurveTo(1256, 650, 1290, 622); q.closePath(); }); part(mouth, '#6a2a3a', '#4a1a2a', false);
    ctx.fillStyle = '#ffffff'; ctx.fillRect(1240, 621, 16, 9); ctx.fillRect(1262, 621, 16, 9); out(polyP([[1258, 621], [1258, 631]], false), 3);
    ctx.save(); ctx.translate(1366, 604); ctx.rotate(-0.4); part(rrP(-24, -9, 48, 18, 6), '#ffe0c0', '#e8b896', false); line([[-6, -9], [-6, 9]], 3, rgba(OL, 0.5)); line([[6, -9], [6, 9]], 3, rgba(OL, 0.5)); ctx.restore();
    ctx.fillStyle = rgba('#ff7a8a', 0.45); ctx.beginPath(); ctx.ellipse(1208, 604, 16, 8, 0, 0, 7); ctx.fill();
    }
    buntaHead();
    // impact puff between them (a feint hit), dust at the feet
    for (const [x, y, sc2, dir] of [[536, 892, 1, -1], [790, 896, 0.8, 1], [1152, 896, 0.8, -1], [1424, 892, 1, 1]]) {
      for (const [ox, oy, rr] of [[0, 0, 16], [dir * 20, -8, 12], [dir * 36, -2, 8]]) { const d = ellP(x + ox * sc2, y + oy * sc2, rr * sc2, rr * sc2 * 0.8); fillP(ctx, d, rgba('#fff0e0', 0.75)); strokeP(ctx, d, rgba(OL, 0.35), 3); }
    }
    for (const [x1, y1, x2, y2] of [[860, 600, 900, 590], [868, 640, 916, 640], [860, 680, 900, 690], [1080, 600, 1040, 590], [1074, 640, 1026, 640], [1080, 680, 1040, 690]]) line([[x1, y1], [x2, y2]], 7, '#fff2c8');
    // ---------- HUD (mobile) ----------
    const panelShadow = (path) => { ctx.save(); ctx.translate(0, 6); ctx.fillStyle = rgba(OL, 0.35); ctx.fill(path); ctx.restore(); };
    function portrait(x, y, drawHead, hx, hy, col) {
      const box = rrP(x, y, 150, 150, 26); panelShadow(box);
      ctx.save(); ctx.clip(box); vgradFill(ctx, x, y, 150, 150, [[0, col], [1, mix(col, '#2a1838', 0.5)]]);
      ctx.translate(x + 75 - hx * 0.6, y + 92 - hy * 0.6); ctx.scale(0.6, 0.6); drawHead(); ctx.restore();
      strokeP(ctx, box, OL, 8); strokeP(ctx, rrP(x + 6, y + 6, 138, 138, 20), rgba('#ffffff', 0.5), 3);
    }
    function hpBar(x0, x1, y, fill, dmg, flip) {
      const ww = x1 - x0, sl = 22, shape = flip ? polyP([[x0 + sl, y], [x1, y], [x1, y + 46], [x0, y + 46]]) : polyP([[x0, y], [x1, y], [x1 - sl, y + 46], [x0, y + 46]]);
      panelShadow(shape); fillP(ctx, shape, '#3a2050');
      ctx.save(); ctx.clip(shape);
      const fw = ww * fill, dw = ww * dmg;
      if (flip) { ctx.fillStyle = '#ff7a5a'; ctx.fillRect(x1 - fw - dw, y, dw, 46); vgradFill(ctx, x1 - fw, y, fw, 46, [[0, '#b8f070'], [0.5, '#5ad05a'], [1, '#2e9a4a']]); }
      else { ctx.fillStyle = '#ff7a5a'; ctx.fillRect(x0 + fw, y, dw, 46); vgradFill(ctx, x0, y, fw, 46, [[0, '#b8f070'], [0.5, '#5ad05a'], [1, '#2e9a4a']]); }
      ctx.fillStyle = rgba('#ffffff', 0.35); ctx.fillRect(x0, y + 6, ww, 7);
      ctx.restore(); strokeP(ctx, shape, OL, 7);
      htext(ctx, Math.round(fill * 100) + '%', flip ? x1 - 18 : x0 + 18, y + 35, { size: 28, weight: 800, fill: '#ffffff', stroke: OL, lw: 6, align: flip ? 'right' : 'left' });
    }
    portrait(36, 26, mikaHead, 652, 540, '#5ad0c8');
    portrait(1734, 26, buntaHead, 1300, 540, '#ffc86a');
    hpBar(204, 842, 52, 0.78, 0.08, false);
    hpBar(1078, 1716, 52, 0.62, 0.12, true);
    htext(ctx, 'MIKA', 206, 150, { size: 40, weight: 900, fill: '#ffffff', stroke: OL, lw: 8 });
    htext(ctx, 'BUNTA', 1714, 150, { size: 40, weight: 900, fill: '#ffffff', stroke: OL, lw: 8, align: 'right' });
    // super meter pips and round stars
    for (let i = 0; i < 3; i++) { for (const [x, on] of [[400 + i * 66, i < 2], [1440 - i * 66, i < 1]]) { const pp = rrP(x, 122, 58, 18, 9); fillP(ctx, pp, on ? '#ffd84a' : '#3a2050'); if (on) { ctx.fillStyle = rgba('#ffffff', 0.5); ctx.fillRect(x + 8, 125, 42, 4); } strokeP(ctx, pp, OL, 5); } }
    htext(ctx, 'SP', 390, 139, { size: 22, weight: 900, fill: '#ffd84a', stroke: OL, lw: 5, align: 'right' }); htext(ctx, 'SP', 1508, 139, { size: 22, weight: 900, fill: '#ffd84a', stroke: OL, lw: 5 });
    for (const [x, on] of [[782, true], [822, false], [1098, false], [1138, false]]) { const st = polyP(star(x, 134, 18, 8)); fillP(ctx, st, on ? '#ffd84a' : '#3a2050'); strokeP(ctx, st, OL, 5); }
    // big timer badge and a pause button under it
    const tb = ellP(960, 92, 74, 74); panelShadow(tb); fillP(ctx, tb, '#3e2a6a'); strokeP(ctx, ellP(960, 92, 62, 62), '#ffd84a', 6); strokeP(ctx, tb, OL, 8);
    htext(ctx, '45', 960, 122, { size: 86, weight: 900, fill: '#ffffff', stroke: OL, lw: 10, align: 'center' });
    const pz = rrP(920, 184, 80, 52, 26); panelShadow(pz); fillP(ctx, pz, '#f4f0fa'); strokeP(ctx, pz, OL, 6);
    fillP(ctx, rrP(944, 196, 10, 28, 4), OL); fillP(ctx, rrP(966, 196, 10, 28, 4), OL);
    // touch d-pad (bottom-left)
    const dcx = 214, dcy = 872, arm = 52, len = 132;
    const dpad = P(q => { q.roundRect(dcx - arm, dcy - len, arm * 2, len * 2, 18); q.roundRect(dcx - len, dcy - arm, len * 2, arm * 2, 18); });
    ctx.save(); ctx.translate(0, 8); ctx.fillStyle = rgba(OL, 0.3); ctx.fill(dpad, 'nonzero'); ctx.restore();
    ctx.fillStyle = rgba('#2a1838', 0.45); ctx.fill(dpad, 'nonzero'); ctx.fillStyle = rgba('#ffffff', 0.18); ctx.fill(dpad, 'nonzero');
    strokeP(ctx, P(q => { q.moveTo(dcx - arm, dcy - len + 18); q.lineTo(dcx - arm, dcy - arm); q.lineTo(dcx - len + 18, dcy - arm); }), rgba('#ffffff', 0.5), 4);
    const dout = P(q => { q.moveTo(dcx - arm, dcy - len); q.lineTo(dcx + arm, dcy - len); q.lineTo(dcx + arm, dcy - arm); q.lineTo(dcx + len, dcy - arm); q.lineTo(dcx + len, dcy + arm); q.lineTo(dcx + arm, dcy + arm); q.lineTo(dcx + arm, dcy + len); q.lineTo(dcx - arm, dcy + len); q.lineTo(dcx - arm, dcy + arm); q.lineTo(dcx - len, dcy + arm); q.lineTo(dcx - len, dcy - arm); q.lineTo(dcx - arm, dcy - arm); q.closePath(); });
    strokeP(ctx, dout, rgba(OL, 0.85), 6);
    for (const [ax2, ay2] of [[0, -1], [0, 1], [-1, 0], [1, 0]]) { const cx = dcx + ax2 * 92, cy = dcy + ay2 * 92, a = Math.atan2(ay2, ax2); const tri = polyP([[cx + Math.cos(a) * 20, cy + Math.sin(a) * 20], [cx + Math.cos(a + 2.3) * 18, cy + Math.sin(a + 2.3) * 18], [cx + Math.cos(a - 2.3) * 18, cy + Math.sin(a - 2.3) * 18]]); fillP(ctx, tri, '#ffffff'); strokeP(ctx, tri, OL, 4); }
    fillP(ctx, ellP(dcx, dcy, 26, 26), rgba('#ffffff', 0.35)); strokeP(ctx, ellP(dcx, dcy, 26, 26), rgba(OL, 0.6), 4);
    // action buttons: punch, kick, special (charged)
    function btn(x, y, rr, glow) {
      const c = ellP(x, y, rr, rr);
      ctx.save(); ctx.translate(0, 8); ctx.fillStyle = rgba(OL, 0.3); ctx.fill(c); ctx.restore();
      if (glow) { ctx.fillStyle = rgba('#ffb04a', 0.35); ctx.beginPath(); ctx.arc(x, y, rr + 22, 0, 7); ctx.fill(); const g = ctx.createRadialGradient(x - rr * 0.3, y - rr * 0.4, 6, x, y, rr); g.addColorStop(0, '#ffe68a'); g.addColorStop(1, '#ff7a3a'); ctx.fillStyle = g; ctx.fill(c); }
      else { ctx.fillStyle = rgba('#2a1838', 0.45); ctx.fill(c); ctx.fillStyle = rgba('#ffffff', 0.2); ctx.fill(c); }
      strokeP(ctx, ellP(x, y, rr - 9, rr - 9), rgba('#ffffff', 0.55), 4); strokeP(ctx, c, OL, 7);
    }
    btn(1622, 990, 62, false); btn(1692, 830, 62, false); btn(1800, 958, 78, true);
    // punch icon: a fist
    const fist = rrP(1596, 966, 52, 46, 14); fillP(ctx, fist, '#ffffff'); strokeP(ctx, fist, OL, 5);
    for (let i = 1; i < 4; i++) line([[1596 + i * 13, 966], [1596 + i * 13, 984]], 4);
    const thumb = rrP(1590, 988, 34, 16, 8); fillP(ctx, thumb, '#ffffff'); strokeP(ctx, thumb, OL, 5);
    // kick icon: a boot
    const boot = P(q => { q.moveTo(1676, 798); q.lineTo(1700, 798); q.lineTo(1700, 836); q.quadraticCurveTo(1728, 836, 1728, 852); q.lineTo(1670, 852); q.closePath(); }); fillP(ctx, boot, '#ffffff'); strokeP(ctx, boot, OL, 5); line([[1672, 842], [1726, 842]], 4);
    // special icon: a burst
    const burst = polyP(star(1800, 952, 40, 18, 8)); fillP(ctx, burst, '#ffffff'); strokeP(ctx, burst, OL, 5);
    htext(ctx, 'SP', 1800, 964, { size: 30, weight: 900, fill: '#ff6a3a', stroke: OL, lw: 0, align: 'center' });
    htext(ctx, 'P', 1622, 1044, { size: 22, weight: 900, fill: '#ffffff', stroke: OL, lw: 5, align: 'center' });
    htext(ctx, 'K', 1692, 884, { size: 22, weight: 900, fill: '#ffffff', stroke: OL, lw: 5, align: 'center' });
  }
};
