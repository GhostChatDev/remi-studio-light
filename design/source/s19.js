// 19 Woodblock print — flat colour blocks with carved-looking key lines, wood grain pressed into the flat areas,
// a printed bokashi gradient only at the top of the sky, limited traditional palette on cream paper.
GENRES['19'] = {
  posterize: 4,
  draw(ctx) {
    const r = RNG(1919);
    const C = {
      paper: '#efe3c8', ind0: '#1f2f52', ind1: '#3f5a80', ind2: '#7f97b0', ind3: '#aebfcb',
      rust: '#b0503a', rustD: '#7e3527', ochre: '#d6a043', ochreL: '#ebcd8a', green: '#8aa577', greenD: '#5d7a56', greenL: '#a9bf8e',
      sumi: '#2a2522', stone: '#c9bfa6', stoneD: '#9a917e',
    };
    // ---------- helpers ----------
    function jit(pts, amp, seg, close) {
      const out = []; const n = pts.length, last = close ? n : n - 1;
      for (let i = 0; i < last; i++) {
        const [x1, y1] = pts[i], [x2, y2] = pts[(i + 1) % n]; const len = Math.hypot(x2 - x1, y2 - y1), k = Math.max(1, Math.round(len / seg));
        const nx = -(y2 - y1) / (len || 1), ny = (x2 - x1) / (len || 1);
        for (let j = 0; j < k; j++) { const t = j / k, a = (r() - 0.5) * 2 * amp; out.push([x1 + (x2 - x1) * t + nx * a, y1 + (y2 - y1) * t + ny * a]); }
      }
      if (!close) out.push(pts[n - 1]);
      return out;
    }
    // carved key line: two slightly different cuts printed on top of each other = uneven, chiselled width
    function carve(pts, lw = 4, close = true, col = C.sumi) {
      for (const [w, a] of [[lw, 1.2], [lw * 0.55, 1.8]]) { const p = polyP(jit(pts, a, 9, close), close); strokeP(ctx, p, col, w); }
    }
    function block(pts, fill, lw = 4, line = C.sumi) { fillP(ctx, polyP(pts), fill); if (lw) carve(pts, lw, true, line); }
    const circ = (cx, cy, rx, ry = rx, n = 44, a0 = 0, a1 = Math.PI * 2) => { const p = []; for (let i = 0; i < n; i++) { const a = a0 + (a1 - a0) * i / n; p.push([cx + Math.cos(a) * rx, cy + Math.sin(a) * ry]); } return p; };
    const limb = (x1, y1, x2, y2, w) => { const a = Math.atan2(y2 - y1, x2 - x1), s = Math.sin(a) * w / 2, c = Math.cos(a) * w / 2; return [[x1 + s, y1 - c], [x2 + s, y2 - c], [x2 - s, y2 + c], [x1 - s, y1 + c]]; };
    const gy = x => 830 - 80 * Math.exp(-(((x - 760) / 520) ** 2)) - 60 * Math.exp(-(((x - 1480) / 300) ** 2));
    const ridge = (f, step = 24) => { const p = [[-30, H + 30]]; for (let x = -30; x <= W + 30; x += step) p.push([x, f(x)]); p.push([W + 30, H + 30]); return p; };

    // ---------- sky: flat light indigo, flat ochre glow low down, printed bokashi at the very top ----------
    ctx.fillStyle = C.ind3; ctx.fillRect(0, 0, W, H);
    fillP(ctx, polyP(ridge(x => 400 + Math.sin(x * 0.004) * 20)), C.ochreL);
    fillP(ctx, polyP(ridge(x => 500 + Math.sin(x * 0.005 + 1) * 16)), '#e3b874');
    const bk = ctx.createLinearGradient(0, 0, 0, 330); bk.addColorStop(0, C.ind0); bk.addColorStop(0.35, C.ind0); bk.addColorStop(0.75, rgba(C.ind1, 0.75)); bk.addColorStop(1, rgba(C.ind1, 0));
    ctx.fillStyle = bk; ctx.fillRect(0, 0, W, 330);
    // moon: the paper left bare, a carved ring; stars as small paper dots
    block(circ(300, 190, 86), C.paper, 3.5);
    fillP(ctx, polyP(circ(272, 166, 14)), '#e2d4b2'); fillP(ctx, polyP(circ(330, 222, 10)), '#e2d4b2');
    [[520, 90], [700, 160], [860, 70], [1040, 140], [1230, 60], [1400, 130], [1600, 80], [1780, 170], [150, 330], [620, 270], [1150, 230], [1700, 280], [960, 220], [470, 220]].forEach(([x, y], i) => {
      const s = i % 3 === 0 ? 7 : 4.5; fillP(ctx, polyP(circ(x, y, s, s, 12)), C.paper);
      if (i % 3 === 0) strokeP(ctx, P(p => { p.moveTo(x - 14, y); p.lineTo(x + 14, y); p.moveTo(x, y - 14); p.lineTo(x, y + 14); }), C.paper, 2);
    });

    // ---------- distant hills (flat indigo layers, lighter lines) + mist bands ----------
    const farPts = ridge(x => 560 - 70 * Math.exp(-(((x - 1250) / 380) ** 2)) - 50 * Math.exp(-(((x - 300) / 300) ** 2)) + Math.sin(x * 0.01) * 10);
    block(farPts, C.ind2, 2.5, C.ind1);
    // kasumi mist band (flat paper-coloured, rounded ends, carved edge)
    const mist = (x, y, w, h) => { const p = [...circ(x, y + h / 2, h / 2, h / 2, 12, Math.PI / 2, Math.PI * 1.5), ...circ(x + w, y + h / 2, h / 2, h / 2, 12, -Math.PI / 2, Math.PI / 2)]; block(p, '#e6dcc4', 2.5, C.ind1); };
    mist(120, 590, 520, 34); mist(1180, 572, 460, 30);
    const midPts = ridge(x => 645 - 60 * Math.exp(-(((x - 560) / 320) ** 2)) - 40 * Math.exp(-(((x - 1650) / 260) ** 2)) + Math.sin(x * 0.013 + 1) * 12);
    block(midPts, C.ind1, 3, C.ind0);
    const nearF = x => 712 - 30 * Math.exp(-(((x - 1100) / 300) ** 2)) + Math.sin(x * 0.009 + 2) * 14;
    for (const [x, s] of [[170, 1], [230, 0.8], [1040, 0.9], [1110, 1.15], [1180, 0.85], [1760, 1]]) {
      const y = nearF(x) + 8; // layered pine: three stacked flat tiers
      for (let k = 0; k < 3; k++) { const yy = y - k * 30 * s, w = (34 - k * 8) * s; block([[x - w, yy], [x, yy - 46 * s], [x + w, yy]], C.greenD, 2.5, C.ind0); }
    }
    block(ridge(nearF), '#344a6c', 3, C.ind0);
    mist(-60, 704, 380, 26);

    // ---------- main hill: soft green, carved grass strokes ----------
    const hillPts = ridge(gy, 18);
    block(hillPts, C.green, 5);
    fillP(ctx, polyP(ridge(x => gy(x) + 140 + Math.sin(x * 0.008) * 22)), C.greenD);
    carve(ridge(x => gy(x) + 140 + Math.sin(x * 0.008) * 22).slice(1, -1), 3, false);
    for (let i = 0; i < 70; i++) { // grass: short chisel cuts
      const x = r() * W, y = gy(x) + 20 + r() * 110; if (x > 640 && x < 1110 && y < gy(x) + 60) continue; if (x < 470 && y > 860) continue;
      strokeP(ctx, P(p => { p.moveTo(x, y); p.quadraticCurveTo(x + 3, y - 8, x + 1, y - 16); p.moveTo(x + 7, y + 1); p.quadraticCurveTo(x + 11, y - 6, x + 14, y - 12); }), C.greenD, 2.5);
    }
    for (let i = 0; i < 16; i++) { const x = 480 + r() * 1440, y = gy(x) + 170 + r() * 160; if (y > H - 40) continue; block(circ(x, y, 9, 9, 10), i % 2 ? C.ochreL : C.paper, 2); fillP(ctx, polyP(circ(x, y, 3, 3, 8)), C.rust); }

    // ---------- ruined tower ----------
    const tx = 1480, tb = gy(1480) + 20, tw = 200, th = 470;
    const towerPts = [[tx - tw / 2, tb], [tx - tw / 2 + 6, tb - th + 60], [tx - 70, tb - th + 30], [tx - 50, tb - th + 60], [tx - 30, tb - th], [tx - 6, tb - th + 40], [tx + 20, tb - th + 70], [tx + 44, tb - th + 110], [tx + 66, tb - th + 96], [tx + tw / 2 - 4, tb - th + 160], [tx + tw / 2, tb]];
    fillP(ctx, polyP(towerPts), C.stone);
    ctx.save(); ctx.clip(polyP(towerPts));
    fillP(ctx, polyP([[tx + 34, tb + 10], [tx + 34, tb - th], [tx + 200, tb - th], [tx + 200, tb + 10]]), C.stoneD); // shade block (light from top-left)
    for (let row = 0; row < 11; row++) { // stone courses: carved horizontal + vertical cuts
      const y = tb - 42 - row * 42; carve([[tx - 110, y], [tx + 110, y]], 2.2, false);
      for (let k = 0; k < 4; k++) { const x = tx - 100 + k * 60 + (row % 2) * 30; carve([[x, y], [x, y + 42]], 2, false); }
    }
    ctx.restore();
    carve(towerPts, 5);
    const arch = (x, y, w, h) => [[x - w, y], [x - w, y - h], ...circ(x, y - h, w, w * 1.1, 10, Math.PI, Math.PI * 2), [x + w, y - h], [x + w, y]];
    block(arch(tx, tb - 250, 26, 48), C.ind0, 3); block(arch(tx, tb - 2, 34, 78), C.ind0, 3);
    for (let i = 0; i < 14; i++) { const y = tb - 30 - i * 24, x = tx - tw / 2 + 10 + Math.sin(i * 0.9) * 16; block(circ(x, y, 11, 7, 10), i % 2 ? C.greenD : C.green, 1.8); }
    block([[tx + 120, tb], [tx + 126, tb - 36], [tx + 180, tb - 30], [tx + 176, tb + 4]], C.stone, 3.5);
    block([[tx - 170, tb + 6], [tx - 160, tb - 22], [tx - 118, tb - 18], [tx - 124, tb + 8]], C.stoneD, 3.5);

    // ---------- characters ----------
    const WX = 768, WY = gy(768) + 8, FX = 1032, FY = gy(1032) + 10, S = 1.45, SF = 1.4; // wanderer about 336 px tall
    const LX = WX + 76 * S, LY = WY - 74 * S;
    // lantern light: two flat printed rings (no gradient)
    fillP(ctx, polyP(circ(LX, LY, 150, 150, 60)), rgba(C.ochreL, 0.35)); fillP(ctx, polyP(circ(LX, LY, 88, 88, 48)), rgba(C.ochreL, 0.45));
    const Wp = pts => pts.map(([x, y]) => [WX + x * S, WY + y * S]);
    // shadows: flat printed shapes in the dark green (no blur): a contact patch and a long one away from the lantern
    fillP(ctx, polyP(circ(WX - 100, WY + 5, 160, 12, 30)), rgba(C.greenD, 0.7)); fillP(ctx, polyP(circ(WX + 6, WY + 3, 96, 13, 30)), C.greenD);
    fillP(ctx, polyP(circ(FX + 70, FY + 5, 120, 10, 30)), rgba(C.greenD, 0.7)); fillP(ctx, polyP(circ(FX + 8, FY + 3, 80, 11, 30)), C.greenD);
    const Fp = pts => pts.map(([x, y]) => [FX + x * SF, FY + y * SF]);
    block(Wp(limb(-8, -60, -26, -10, 20)), C.ind1, 3.5);
    block(Wp([[-40, -14], [-14, -16], [-12, 0], [-44, 0]]), C.sumi, 3);
    block(Wp([[-14, -150], [-70, -140], [-92, -120], [-60, -126], [-20, -134]]), C.ochre, 3.5);
    const cloak = Wp([[-6, -162], [24, -150], [44, -110], [54, -54], [30, -48], [6, -56], [-22, -46], [-62, -42], [-48, -100], [-30, -146]]);
    fillP(ctx, polyP(cloak), C.rust);
    ctx.save(); ctx.clip(polyP(cloak)); fillP(ctx, polyP(Wp([[10, -170], [70, -170], [70, -40], [8, -40]])), C.rustD); ctx.restore();
    // cloak pattern: small printed rings (a textile motif)
    for (const [x, y] of [[-30, -70], [-10, -90], [-40, -110], [-14, -126], [12, -72], [-50, -58]]) { const [px, py] = Wp([[x, y]])[0]; strokeP(ctx, polyP(circ(px, py, 6, 6, 10)), C.ochreL, 2.5); }
    carve(cloak, 5); carve(Wp([[-4, -150], [-12, -100], [-18, -50]]), 2.5, false);
    block(Wp(limb(12, -58, 28, -12, 20)), C.ind1, 3.5);
    block(Wp([[16, -16], [42, -18], [52, -4], [50, 0], [16, 0]]), C.sumi, 3);
    block(Wp(limb(18, -128, 64, -108, 20)), C.rustD, 3.5);
    block(circ(WX + 66 * S, WY - 108 * S, 10 * S), C.paper, 3);
    carve([[WX + 66 * S, WY - 106 * S], [LX, LY - 26 * S]], 3, false);
    block(Wp([[60, -92], [92, -92], [84, -102], [68, -102]]), C.sumi, 2.5);
    block(Wp([[62, -92], [90, -92], [90, -56], [62, -56]]), C.ochre, 3.5);
    fillP(ctx, polyP(circ(LX, LY, 7 * S, 10 * S, 16)), C.paper);
    block(Wp([[58, -56], [94, -56], [90, -48], [62, -48]]), C.sumi, 2.5);
    const hood = Wp([[-44, -232], [-10, -206], [18, -212], [40, -190], [44, -160], [30, -140], [-10, -138], [-36, -156], [-40, -196]]);
    fillP(ctx, polyP(hood), C.rust); ctx.save(); ctx.clip(polyP(hood)); fillP(ctx, polyP(Wp([[-50, -180], [60, -160], [60, -130], [-50, -130]])), C.rustD); ctx.restore(); carve(hood, 5);
    carve(Wp([[-36, -218], [-30, -196], [-26, -170]]), 3, false, C.ochreL); carve(Wp([[-28, -140], [-40, -104], [-50, -60]]), 3, false, C.ochreL);
    block(circ(WX + 22 * S, WY - 170 * S, 18 * S, 22 * S, 28), C.paper, 3);
    strokeP(ctx, P(p => { p.moveTo(WX + 26 * S, WY - 176 * S); p.quadraticCurveTo(WX + 30 * S, WY - 180 * S, WX + 35 * S, WY - 176 * S); }), C.sumi, 3); // calm, half-closed eye
    fillP(ctx, ellP(WX + 26 * S, WY - 160 * S, 7, 4), rgba(C.rust, 0.6));
    block(Wp([[-14, -150], [30, -146], [32, -134], [-16, -136]]), C.ochre, 3);
    // fox
    block(Fp(limb(-24, -26, -32, 0, 9)), C.rustD, 2.5); block(Fp(limb(20, -26, 14, 0, 9)), C.rustD, 2.5);
    block(Fp([[-34, -42], [-58, -58], [-66, -84], [-56, -108], [-40, -112], [-48, -92], [-44, -70], [-26, -54]]), C.ochre, 3.5);
    block(Fp([[-56, -108], [-40, -112], [-44, -98], [-54, -96]]), C.paper, 2.5);
    const body = circ(FX - 4 * SF, FY - 36 * SF, 42 * SF, 18 * SF, 36); fillP(ctx, polyP(body), C.ochre);
    ctx.save(); ctx.clip(polyP(body)); fillP(ctx, ellP(FX + 2 * SF, FY - 22 * SF, 34 * SF, 10 * SF), C.paper); ctx.restore(); carve(body, 4);
    block(Fp(limb(-14, -26, -4, 0, 9)), C.ochre, 2.5); block(Fp(limb(30, -26, 36, 0, 9)), C.ochre, 2.5);
    block(Fp([[38, -60], [42, -88], [54, -64]]), C.rustD, 2.5); block(Fp([[48, -62], [60, -86], [62, -60]]), C.ochre, 2.5);
    block(Fp([[26, -48], [44, -66], [60, -62], [84, -48], [70, -40], [48, -34], [32, -36]]), C.ochre, 3.5);
    block(Fp([[50, -46], [84, -48], [70, -40], [52, -38]]), C.paper, 2.5);
    fillP(ctx, polyP(circ(FX + 84 * SF, FY - 48 * SF, 4.5, 4.5, 10)), C.sumi); strokeP(ctx, P(p => { p.moveTo(FX + 54 * SF, FY - 55 * SF); p.lineTo(FX + 62 * SF, FY - 55 * SF); }), C.sumi, 3);

    // ---------- fireflies: ochre dots with a paper core, a flat light ring ----------
    // a paper disc with a carved key-line ring and an ochre core reads on the ochre band, the indigo hills and the grass
    for (const [x, y] of [[560, 470], [620, 590], [1200, 440], [1250, 560], [1320, 650], [1660, 600], [1760, 470], [420, 680], [1160, 690], [300, 560], [880, 430], [1840, 640]]) {
      block(circ(x, y, 9, 9, 14), C.paper, 2.5); fillP(ctx, polyP(circ(x, y, 4, 4, 10)), C.ochre);
    }

    // ---------- foreground: tall carved grass blades and a dark rock at the bottom-right, cut by the frame ----------
    block([[1660, H + 30], [1700, 1004], [1790, 978], [1890, 990], [1950, 1030], [1950, H + 30]], '#2f4430', 5);
    carve([[1720, 1010], [1790, 992], [1850, 996]], 3, false, C.greenD);
    for (const [x, h, l] of [[1560, 150, -26], [1600, 220, 14], [1640, 180, 34], [1700, 270, -18], [1760, 240, 30], [1830, 300, -30], [1890, 250, 18], [610, 110, -14], [650, 150, 12], [700, 100, 22]])
      block([[x - 16, H + 20], [x - 4 + l * 0.5, H - h * 0.55], [x + l, H - h], [x + 6 + l * 0.5, H - h * 0.5], [x + 16, H + 20]], x % 3 ? '#2c4430' : '#243a29', 3.5);

    // ---------- wood grain pressed into the colour + paper fibre ----------
    const gc = document.createElement('canvas'); gc.width = 960; gc.height = 540; const gx = gc.getContext('2d');
    gx.fillStyle = '#808080'; gx.fillRect(0, 0, 960, 540);
    for (let i = 0; i < 260; i++) {
      const y0 = r() * 560 - 10, amp = 2 + r() * 6, f = 0.004 + r() * 0.01, ph = r() * 7, light = r() < 0.5;
      gx.strokeStyle = light ? `rgba(255,255,255,${0.25 + r() * 0.3})` : `rgba(0,0,0,${0.2 + r() * 0.3})`; gx.lineWidth = 0.5 + r() * 1.4;
      gx.beginPath(); for (let x = 0; x <= 960; x += 8) { const y = y0 + Math.sin(x * f + ph) * amp + Math.sin(x * f * 3.3 + ph) * amp * 0.3; x ? gx.lineTo(x, y) : gx.moveTo(x, y); } gx.stroke();
    }
    for (let i = 0; i < 18; i++) { const x = r() * 960, y = r() * 540; gx.strokeStyle = 'rgba(0,0,0,0.3)'; gx.lineWidth = 1; gx.beginPath(); gx.ellipse(x, y, 10 + r() * 20, 3 + r() * 4, 0, 0, 7); gx.stroke(); } // knots
    ctx.save(); ctx.globalCompositeOperation = 'overlay'; ctx.globalAlpha = 0.35; ctx.drawImage(gc, 0, 0, W, H); ctx.restore();

    // ---------- title cartouche (label card) ----------
    const cx0 = 44, cy0 = 878, cw = 420, ch = 158;
    block([[cx0, cy0], [cx0 + cw, cy0], [cx0 + cw, cy0 + ch], [cx0, cy0 + ch]], C.paper, 4);
    carve([[cx0 + 9, cy0 + 9], [cx0 + cw - 9, cy0 + 9], [cx0 + cw - 9, cy0 + ch - 9], [cx0 + 9, cy0 + ch - 9]], 2);
    fillP(ctx, polyP([[cx0 + 9, cy0 + 9], [cx0 + 26, cy0 + 9], [cx0 + 26, cy0 + ch - 9], [cx0 + 9, cy0 + ch - 9]]), C.rust);
    htext(ctx, '19 · Woodblock print', cx0 + 44, cy0 + 54, { size: 31, weight: 800, fill: C.sumi });
    [C.ind0, C.ind2, C.rust, C.ochre, C.green, C.paper].forEach((col, i) => { const x = cx0 + 44 + i * 60; block([[x, cy0 + 80], [x + 46, cy0 + 80], [x + 46, cy0 + 126], [x, cy0 + 126]], col, 2.5); });
    // a small seal stamp
    const sx0 = cx0 + cw - 50, sy0 = cy0 + 24; block([[sx0, sy0], [sx0 + 30, sy0], [sx0 + 30, sy0 + 30], [sx0, sy0 + 30]], C.rust, 0);
    strokeP(ctx, P(p => { p.moveTo(sx0 + 7, sy0 + 8); p.lineTo(sx0 + 23, sy0 + 8); p.moveTo(sx0 + 15, sy0 + 5); p.lineTo(sx0 + 15, sy0 + 25); p.moveTo(sx0 + 7, sy0 + 20); p.lineTo(sx0 + 23, sy0 + 20); }), C.paper, 2.5);
  },
};
