// 18 Rubber-hose 1930s cartoon — black and white with a few greys. Bendy noodle limbs with no elbows, pie-cut eyes,
// white gloves, round shapes. Old film: grain, scratches, dust, flicker and a vignette. Our own characters only.
GENRES['18'] = {
  posterize: 6,
  draw(ctx) {
    const r = RNG(1818);
    const G = { ink: '#141312', g1: '#3c3b39', g2: '#6a6966', g3: '#9a9894', g4: '#c6c3bd', paper: '#ece8de' };
    const LW = 5;
    const fillS = (path, col, lw = LW, line = G.ink) => { ctx.fillStyle = col; ctx.fill(path); if (lw) strokeP(ctx, path, line, lw); };
    const noodle = (pts, w, col = G.ink) => { // a bendy limb: one smooth curve, no elbow
      ctx.save(); ctx.lineCap = 'round'; ctx.lineJoin = 'round'; ctx.strokeStyle = col; ctx.lineWidth = w; ctx.beginPath(); ctx.moveTo(pts[0][0], pts[0][1]);
      if (pts.length === 3) ctx.quadraticCurveTo(pts[1][0], pts[1][1], pts[2][0], pts[2][1]); else ctx.bezierCurveTo(pts[1][0], pts[1][1], pts[2][0], pts[2][1], pts[3][0], pts[3][1]);
      ctx.stroke(); ctx.restore();
    };
    // a pie-cut eye: tall black oval with a wedge of white cut out of the top-right
    const pieEye = (x, y, rx, ry, a = -0.9) => {
      fillS(ellP(x, y, rx + 3, ry + 3), G.paper, 2.5);
      fillP(ctx, ellP(x + rx * 0.15, y + ry * 0.12, rx * 0.72, ry * 0.78), G.ink);
      ctx.fillStyle = G.paper; ctx.beginPath(); ctx.moveTo(x + rx * 0.15, y + ry * 0.12); ctx.arc(x + rx * 0.15, y + ry * 0.12, rx * 0.8, a - 0.32, a + 0.32); ctx.closePath(); ctx.fill();
    };
    // a white cartoon glove (round palm, thumb, rolled cuff)
    const glove = (x, y, rot = 0, s = 1) => {
      ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s);
      fillS(rrP(-12, -9, 12, 18, 5), G.paper, 3);                                    // cuff
      fillS(blobP([[0, -12], [14, -14], [22, -6], [22, 6], [12, 13], [0, 11]]), G.paper, 3); // palm + fingers
      fillS(ellP(6, -15, 6, 5, -0.4), G.paper, 3);                                  // thumb
      strokeP(ctx, P(p => { p.moveTo(-6, -8); p.lineTo(-6, 8); }), G.ink, 2);
      strokeP(ctx, P(p => { p.moveTo(14, -3); p.lineTo(20, -3); p.moveTo(14, 4); p.lineTo(20, 4); }), G.ink, 2);
      ctx.restore();
    };
    const gy = x => 830 - 80 * Math.exp(-(((x - 760) / 520) ** 2)) - 60 * Math.exp(-(((x - 1480) / 300) ** 2));
    const ridgeP = (f, step = 20) => P(p => { p.moveTo(-20, H + 20); for (let x = -20; x <= W + 20; x += step) p.lineTo(x, f(x)); p.lineTo(W + 20, H + 20); p.closePath(); });

    // ---------- painted background (soft greys, thin lines) ----------
    vgradFill(ctx, 0, 0, W, H, [[0, '#2c2b29'], [0.4, '#6e6c68'], [0.6, '#bdbab3'], [1, '#bdbab3']]);
    // moon with a sleepy face
    const mg = ctx.createRadialGradient(300, 190, 80, 300, 190, 220); mg.addColorStop(0, 'rgba(240,236,226,0.35)'); mg.addColorStop(1, 'rgba(240,236,226,0)'); ctx.fillStyle = mg; ctx.fillRect(60, -40, 480, 480);
    fillS(ellP(300, 190, 86, 86), G.paper, 5);
    strokeP(ctx, P(p => { p.moveTo(258, 176); p.quadraticCurveTo(272, 188, 286, 176); p.moveTo(312, 176); p.quadraticCurveTo(326, 188, 340, 176); }), G.ink, 4);
    strokeP(ctx, P(p => { p.moveTo(278, 222); p.quadraticCurveTo(300, 240, 322, 222); }), G.ink, 4);
    fillP(ctx, ellP(250, 206, 12, 7), G.g4); fillP(ctx, ellP(350, 206, 12, 7), G.g4);
    fillP(ctx, ellP(330, 140, 10, 8), G.g4); fillP(ctx, ellP(262, 240, 7, 5), G.g4);
    // classic five-point stars with twinkle ticks
    [[520, 90], [700, 160], [860, 70], [1040, 140], [1230, 60], [1400, 130], [1600, 80], [1780, 170], [150, 340], [620, 300], [1150, 250], [1700, 300], [960, 220], [470, 220]].forEach(([x, y], i) => {
      const s = i % 3 === 0 ? 20 : 12; fillS(blobP(star(x, y, s, s * 0.45, 5)), G.paper, 2.5);
      if (i % 3 === 0) strokeP(ctx, P(p => { for (let k = 0; k < 4; k++) { const a = k * Math.PI / 2 + 0.4; p.moveTo(x + Math.cos(a) * (s + 6), y + Math.sin(a) * (s + 6)); p.lineTo(x + Math.cos(a) * (s + 16), y + Math.sin(a) * (s + 16)); } }), G.paper, 3);
    });
    // distant bumpy hills (three layers) and bendy trees
    const far = ridgeP(x => 560 - 60 * Math.exp(-(((x - 1250) / 380) ** 2)) - 44 * Math.exp(-(((x - 300) / 300) ** 2)) + Math.sin(x * 0.012) * 14);
    fillS(far, '#b3b0a9', 2.5, G.g2);
    const mid = ridgeP(x => 640 - 54 * Math.exp(-(((x - 560) / 320) ** 2)) - 40 * Math.exp(-(((x - 1650) / 260) ** 2)) + Math.abs(Math.sin(x * 0.008 + 1)) * -26);
    fillS(mid, G.g3, 3, G.g1);
    const nearF = x => 712 - 30 * Math.exp(-(((x - 1100) / 300) ** 2)) + Math.sin(x * 0.009 + 2) * 14;
    for (const [x, s, lean] of [[170, 1, 0.15], [240, 0.8, -0.1], [1050, 0.9, 0.12], [1120, 1.15, -0.08], [1190, 0.85, 0.15], [1760, 1, -0.12]]) {
      const y = nearF(x) + 8;
      ctx.save(); ctx.translate(x, y); ctx.rotate(lean);
      strokeP(ctx, P(p => { p.moveTo(0, 0); p.quadraticCurveTo(14 * s, -40 * s, 0, -70 * s); }), G.g1, 10 * s);
      fillS(blobP([[-36 * s, -80 * s], [-30 * s, -120 * s], [0, -138 * s], [30 * s, -122 * s], [38 * s, -84 * s], [0, -64 * s]]), G.g2, 3, G.g1);
      ctx.restore();
    }
    fillS(ridgeP(nearF), G.g2, 3, G.g1);

    // ---------- main hill ----------
    const hill = ridgeP(gy, 16); fillS(hill, '#a9a7a1', 6);
    ctx.save(); ctx.clip(hill); fillP(ctx, ridgeP(x => gy(x) + 150 + Math.sin(x * 0.01) * 20), '#8b8984'); ctx.restore();
    for (let x = 40; x < W; x += 50 + r() * 40) { const y = gy(x) + 3; if (x > 1340 && x < 1640) continue; strokeP(ctx, P(p => { p.moveTo(x - 8, y + 6); p.quadraticCurveTo(x - 6, y - 10, x - 14, y - 16); p.moveTo(x, y + 6); p.quadraticCurveTo(x + 2, y - 14, x + 8, y - 18); }), G.ink, 3); }
    // daisies on the hill
    for (let i = 0; i < 18; i++) {
      const x = 470 + r() * 1440, y = gy(x) + 120 + r() * 200; if (y > H - 50) continue;
      strokeP(ctx, P(p => { p.moveTo(x, y + 26); p.quadraticCurveTo(x - 6, y + 12, x, y); }), G.ink, 3);
      for (let k = 0; k < 6; k++) { const a = k / 6 * Math.PI * 2; fillS(ellP(x + Math.cos(a) * 9, y + Math.sin(a) * 9, 7, 5, a), G.paper, 2); }
      fillS(ellP(x, y, 5, 5), G.ink, 0);
    }

    // ---------- the bendy ruined tower ----------
    const tx = 1480, tb = gy(1480) + 22, th = 470;
    const tPts = [[tx - 100, tb], [tx - 108, tb - 160], [tx - 92, tb - 320], [tx - 98, tb - th + 50], [tx - 70, tb - th + 20], [tx - 52, tb - th + 50], [tx - 30, tb - th - 6], [tx - 8, tb - th + 40], [tx + 18, tb - th + 70], [tx + 40, tb - th + 108], [tx + 64, tb - th + 92], [tx + 92, tb - th + 160], [tx + 104, tb - 160], [tx + 100, tb]];
    const tower = polyP(tPts);
    fillS(tower, G.g4, 6);
    ctx.save(); ctx.clip(tower);
    fillP(ctx, P(p => { p.moveTo(tx + 40, tb + 10); p.quadraticCurveTo(tx + 60, tb - 240, tx + 40, tb - th); p.lineTo(tx + 200, tb - th); p.lineTo(tx + 200, tb + 10); p.closePath(); }), G.g3);
    for (let row = 0; row < 10; row++) for (let k = 0; k < 4; k++) {
      if ((row * 5 + k * 3) % 4 === 0) continue; const bx = tx - 96 + k * 54 + (row % 2) * 26, by = tb - 40 - row * 44;
      strokeP(ctx, rrP(bx, by, 44, 30, 12), G.g1, 2.5);
    }
    ctx.restore(); strokeP(ctx, tower, G.ink, 6);
    // window with a pair of shy pie-eyes peeking out, and the door
    const arch = (x, y, w, h) => P(p => { p.moveTo(x - w, y); p.lineTo(x - w, y - h); p.arc(x, y - h, w, Math.PI, 0); p.lineTo(x + w, y); p.closePath(); });
    fillS(arch(tx, tb - 250, 30, 50), G.ink, 4); pieEye(tx - 10, tb - 296, 7, 11, -0.7); pieEye(tx + 12, tb - 296, 7, 11, -0.7);
    fillS(arch(tx, tb - 2, 36, 80), G.ink, 4);
    fillS(rrP(tx + 120, tb - 34, 56, 36, 12), G.g4, 4); fillS(rrP(tx - 172, tb - 26, 50, 30, 12), G.g4, 4);
    // ivy curls
    for (let i = 0; i < 6; i++) { const y = tb - 40 - i * 60; strokeP(ctx, P(p => { p.moveTo(tx - 100, y); p.bezierCurveTo(tx - 130, y - 10, tx - 120, y - 40, tx - 100, y - 36); }), G.ink, 3); fillS(ellP(tx - 116, y - 18, 10, 7, 0.6), G.g2, 2.5); }

    // ---------- characters ----------
    const WX = 768, WY = gy(768) + 8, FX = 1034, FY = gy(1034) + 10, S = 1.47, SF = 1.4; // wanderer about 336 px tall
    const LX = WX + 76 * S, LY = WY - 70 * S;
    // lantern light (behind)
    const lg = ctx.createRadialGradient(LX, LY, 10, LX, LY, 240); lg.addColorStop(0, 'rgba(248,244,232,0.6)'); lg.addColorStop(1, 'rgba(248,244,232,0)'); ctx.fillStyle = lg; ctx.fillRect(LX - 250, LY - 250, 500, 500);
    // cast shadows: the lantern is on the right, so the shadows lean left; a dark contact patch under the feet
    fillP(ctx, ellP(WX - 90, WY + 6, 150, 13), 'rgba(20,19,18,0.22)'); fillP(ctx, ellP(FX - 40, FY + 5, 110, 10), 'rgba(20,19,18,0.2)');
    fillP(ctx, ellP(WX + 8, WY + 4, 96, 13), 'rgba(20,19,18,0.4)'); fillP(ctx, ellP(FX + 8, FY + 4, 80, 11), 'rgba(20,19,18,0.4)');
    // walk dust: three little cartoon puffs kicked up behind the back shoe
    for (const [dx, dy, rr] of [[-96, -8, 12], [-118, -18, 9], [-134, -6, 7]]) fillS(ellP(WX + dx, WY + dy, rr, rr * 0.8), G.g4, 3);
    ctx.save(); ctx.translate(WX, WY); ctx.scale(S, S);
    // back arm (swinging) + glove
    noodle([[-14, -126], [-46, -122], [-50, -96]], 10); glove(-52, -92, 1.9, 0.9);
    // legs: smooth curves, big round shoes
    noodle([[-8, -60], [-30, -42], [-30, -10]], 11); noodle([[12, -60], [38, -40], [30, -12]], 11);
    fillS(ellP(-36, -8, 18, 10, 0.1), G.ink, 3); fillP(ctx, ellP(-42, -12, 6, 3, 0.1), G.g3);
    fillS(ellP(42, -10, 20, 11, -0.2), G.ink, 3); fillP(ctx, ellP(36, -15, 7, 3, -0.2), G.g3);
    // scarf tail
    fillS(P(p => { p.moveTo(-10, -148); p.bezierCurveTo(-50, -150, -60, -128, -96, -134); p.bezierCurveTo(-80, -120, -60, -116, -14, -132); p.closePath(); }), G.paper, 3.5);
    // round cloak body (black, with a grey shine)
    const body = blobP([[0, -162], [30, -142], [46, -96], [56, -54], [10, -46], [-40, -46], [-60, -52], [-46, -102], [-28, -146]]);
    fillS(body, G.ink, 4); strokeP(ctx, P(p => { p.moveTo(-30, -126); p.quadraticCurveTo(-42, -100, -44, -70); }), G.g2, 5);
    // hood: round, with a floppy tip and a white pompom
    fillS(blobP([[-40, -196], [-20, -214], [10, -214], [38, -196], [44, -164], [28, -140], [-10, -138], [-36, -156]]), G.ink, 4);
    noodle([[-30, -206], [-60, -220], [-64, -186]], 16); fillS(ellP(-66, -180, 11, 11), G.paper, 3);
    // shine on the black hood and body (the classic white highlight on the light side)
    strokeP(ctx, P(p => { p.moveTo(-26, -200); p.quadraticCurveTo(-12, -210, 6, -208); }), G.paper, 4);
    strokeP(ctx, P(p => { p.moveTo(-20, -142); p.quadraticCurveTo(-30, -128, -34, -112); }), G.g4, 4);
    // face
    fillS(ellP(20, -170, 22, 24), G.paper, 3.5);
    pieEye(18, -178, 6, 10); pieEye(32, -177, 6, 10);
    fillP(ctx, ellP(44, -166, 6, 4.5), G.ink);
    strokeP(ctx, P(p => { p.moveTo(18, -158); p.quadraticCurveTo(28, -150, 38, -158); }), G.ink, 3);
    fillS(rrP(-14, -150, 48, 14, 7), G.paper, 3.5); // scarf band
    // front arm: noodle out to a gloved hand holding the lantern
    noodle([[14, -128], [44, -144], [62, -112]], 16, G.g3); noodle([[14, -128], [44, -144], [62, -112]], 10);
    strokeP(ctx, P(p => { p.moveTo(66, -106); p.lineTo(76, -96); }), G.ink, 3);
    fillS(rrP(62, -96, 28, 8, 3), G.ink, 2); fillS(rrP(64, -88, 24, 34, 6), '#fbf9f2', 3.5); fillS(rrP(60, -56, 32, 8, 3), G.ink, 2);
    strokeP(ctx, P(p => { p.moveTo(76, -88); p.lineTo(76, -56); }), G.ink, 2.5);
    glove(66, -110, 1.2, 0.9);
    ctx.restore();
    // glow rays round the lantern (cartoon light)
    strokeP(ctx, P(p => { for (let k = 0; k < 7; k++) { const a = -1.3 + k * 0.45; p.moveTo(LX + Math.cos(a) * 50, LY + Math.sin(a) * 50); p.lineTo(LX + Math.cos(a) * 70, LY + Math.sin(a) * 70); } }), G.paper, 4);

    // fox: round body, noodle legs with white socks, bushy tail, pie eyes
    ctx.save(); ctx.translate(FX, FY); ctx.scale(SF, SF);
    for (const [x0, x1] of [[-24, -34], [18, 10]]) { noodle([[x0, -30], [x0 - 12, -14], [x1, -4]], 7); fillS(ellP(x1 + 2, -3, 8, 5), G.paper, 2.5); }
    fillS(blobP([[-34, -42], [-62, -54], [-74, -86], [-60, -114], [-36, -116], [-46, -96], [-42, -70], [-24, -54]]), G.g2, 4);
    fillS(blobP([[-60, -114], [-36, -116], [-44, -100], [-58, -98]]), G.paper, 3);
    fillS(ellP(-4, -36, 40, 20), G.g2, 4); fillS(ellP(4, -28, 24, 9), G.paper, 0);
    for (const [x0, x1] of [[-12, -4], [30, 40]]) { noodle([[x0, -30], [x0 + 10, -16], [x1, -4]], 7); fillS(ellP(x1 + 3, -3, 8, 5), G.paper, 2.5); }
    fillS(polyP([[36, -60], [40, -92], [54, -64]]), G.ink, 3); fillS(polyP([[48, -62], [62, -90], [64, -60]]), G.ink, 3);
    fillS(blobP([[24, -50], [42, -70], [62, -66], [90, -50], [72, -38], [46, -34], [30, -38]]), G.g2, 4);
    fillS(blobP([[52, -46], [90, -50], [72, -38], [52, -38]]), G.paper, 2.5);
    fillS(ellP(91, -50, 5, 4.5), G.ink, 0);
    pieEye(52, -56, 4.5, 7.5); pieEye(62, -56, 4.5, 7.5);
    ctx.restore();

    // ---------- fireflies: white dots with tiny ticks ----------
    for (let i = 0; i < 12; i++) {
      const x = 360 + r() * 1340, y = 380 + r() * 420; if (Math.abs(x - 1480) < 120 && y < 780) continue; if (x > 640 && x < 1100 && y > 440) continue;
      const g = ctx.createRadialGradient(x, y, 1, x, y, 20); g.addColorStop(0, 'rgba(250,248,240,0.6)'); g.addColorStop(1, 'rgba(250,248,240,0)'); ctx.fillStyle = g; ctx.fillRect(x - 20, y - 20, 40, 40);
      fillS(ellP(x, y, 5, 5), '#faf8f0', 2);
    }

    // ---------- foreground: a round black bush with a shine and a bendy grass clump, cut by the frame ----------
    fillS(blobP([[1600, H + 30], [1620, 990], [1700, 940], [1800, 930], [1890, 960], [1950, 1010], [1960, H + 30]]), G.ink, 5);
    strokeP(ctx, P(p => { p.moveTo(1660, 990); p.quadraticCurveTo(1700, 956, 1760, 950); }), G.g3, 5);
    for (const [x, h, l] of [[1560, 120, -30], [1590, 160, 20], [1622, 130, 40]]) noodle([[x, H + 10], [x + l * 0.2, H - h * 0.5], [x + l, H - h]], 9);
    for (const [x, y] of [[1720, 1000], [1840, 980]]) { for (let k = 0; k < 6; k++) { const a = k / 6 * Math.PI * 2; fillS(ellP(x + Math.cos(a) * 9, y + Math.sin(a) * 9, 7, 5, a), G.paper, 2); } fillS(ellP(x, y, 5, 5), G.g2, 0); }

    // ---------- label card: an intertitle ----------
    const cx0 = 48, cy0 = 872, cw = 410, ch = 160;
    fillS(rrP(cx0, cy0, cw, ch, 18), G.ink, 0); strokeP(ctx, rrP(cx0 + 8, cy0 + 8, cw - 16, ch - 16, 12), G.paper, 3); strokeP(ctx, rrP(cx0 + 15, cy0 + 15, cw - 30, ch - 30, 8), G.paper, 1.5);
    htext(ctx, '18 · Rubber hose', cx0 + cw / 2, cy0 + 64, { size: 38, weight: 800, fill: G.paper, align: 'center', italic: true });
    [G.ink, G.g1, G.g2, G.g3, G.g4, G.paper].forEach((col, i) => fillS(ellP(cx0 + 60 + i * 58, cy0 + 110, 20, 20), col, 3, G.paper));

    // ---------- old film: flicker blotches, grain, scratches, dust, vignette, rounded gate ----------
    ctx.save(); ctx.globalCompositeOperation = 'soft-light';
    for (let i = 0; i < 6; i++) { const x = r() * W, y = r() * H, rr = 300 + r() * 400; const g = ctx.createRadialGradient(x, y, 0, x, y, rr); const v = r() < 0.5 ? '255,255,255' : '0,0,0'; g.addColorStop(0, `rgba(${v},0.09)`); g.addColorStop(1, `rgba(${v},0)`); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H); }
    ctx.restore();
    overlayGrain(ctx, 1818, 0.16, 'overlay', 640, 360);
    ctx.save();
    for (let i = 0; i < 4; i++) { const x = r() * W, a = 0.2 + r() * 0.35, light = r() < 0.6; ctx.strokeStyle = light ? `rgba(250,248,240,${a})` : `rgba(10,10,10,${a})`; ctx.lineWidth = 1 + r() * 1.5; ctx.beginPath(); const y0 = r() * 300, y1 = H - r() * 300; ctx.moveTo(x, y0); ctx.bezierCurveTo(x + (r() - 0.5) * 8, y0 + 200, x + (r() - 0.5) * 8, y1 - 200, x + (r() - 0.5) * 6, y1); ctx.stroke(); }
    for (let i = 0; i < 40; i++) { const x = r() * W, y = r() * H; ctx.fillStyle = r() < 0.5 ? 'rgba(10,10,10,0.6)' : 'rgba(250,248,240,0.6)'; ctx.beginPath(); ctx.ellipse(x, y, 1 + r() * 2.5, 1 + r() * 2, r() * 3, 0, 7); ctx.fill(); }
    for (let i = 0; i < 3; i++) { const x = r() * W, y = r() * H; ctx.strokeStyle = 'rgba(10,10,10,0.55)'; ctx.lineWidth = 1.2; ctx.beginPath(); ctx.moveTo(x, y); ctx.bezierCurveTo(x + 20, y - 18, x + 30, y + 14, x + 46, y + 4); ctx.stroke(); }
    ctx.restore();
    const vg = ctx.createRadialGradient(W / 2, H / 2, H * 0.42, W / 2, H / 2, H * 1.05); vg.addColorStop(0, 'rgba(0,0,0,0)'); vg.addColorStop(1, 'rgba(0,0,0,0.75)'); ctx.fillStyle = vg; ctx.fillRect(0, 0, W, H);
    ctx.save(); ctx.fillStyle = '#060606'; ctx.beginPath(); ctx.rect(0, 0, W, H); ctx.roundRect(14, 12, W - 28, H - 24, 60); ctx.fill('evenodd'); ctx.restore();
    // true black-and-white film: every pixel to one grey value
    const id = ctx.getImageData(0, 0, W, H), d = id.data;
    for (let i = 0; i < d.length; i += 4) { const v = 0.3 * d[i] + 0.59 * d[i + 1] + 0.11 * d[i + 2]; d[i] = d[i + 1] = d[i + 2] = v; }
    ctx.putImageData(id, 0, 0);
  },
};
