// 17 Comic book / halftone — four printed inks (cyan, magenta, yellow, black) on cream paper. Every tone is a halftone
// dot screen; colour plates are printed slightly off-register; bold black ink lines, heavier on the shadow side.
GENRES['17'] = {
  draw(ctx) {
    const r = RNG(1717);
    const INK = { c: '#25a3dc', m: '#e33b86', y: '#f8d21c', k: '#1b1a1f' }, PAPER = '#f5ecd6';
    const ANG = { c: 15, m: 75, y: 0, k: 45 }, SP = { c: 12, m: 12, y: 12, k: 10 };
    const OFF = { c: [-3, 2], m: [3, -2], y: [2, 3] };
    const plates = {};
    for (const k of 'cmyk') { const c = document.createElement('canvas'); c.width = W; c.height = H; plates[k] = c.getContext('2d'); }
    const scratch = document.createElement('canvas'); scratch.width = W; scratch.height = H; const sx = scratch.getContext('2d');
    const K = plates.k;
    // ---------- print helpers ----------
    function screen(k, path, bb, t) { // halftone dots of tone t (number or fn(x,y)) inside path, on plate k
      const g = plates[k]; g.save(); g.clip(path); g.fillStyle = INK[k];
      if (typeof t === 'number' && t >= 0.97) { g.fill(path); g.restore(); return; }
      const s = SP[k], a = ANG[k] * Math.PI / 180, ux = Math.cos(a), uy = Math.sin(a);
      const [x0, y0, x1, y1] = bb; let i0 = 1e9, i1 = -1e9, j0 = 1e9, j1 = -1e9;
      for (const [x, y] of [[x0, y0], [x1, y0], [x0, y1], [x1, y1]]) { const i = (x * ux + y * uy) / s, j = (-x * uy + y * ux) / s; i0 = Math.min(i0, i); i1 = Math.max(i1, i); j0 = Math.min(j0, j); j1 = Math.max(j1, j); }
      g.beginPath();
      for (let i = Math.floor(i0) - 1; i <= i1 + 1; i++) for (let j = Math.floor(j0) - 1; j <= j1 + 1; j++) {
        const x = (i * ux - j * uy) * s, y = (i * uy + j * ux) * s;
        if (x < x0 - s || x > x1 + s || y < y0 - s || y > y1 + s) continue;
        const tv = typeof t === 'function' ? t(x, y) : t; if (tv <= 0.03) continue;
        const rr = s * Math.sqrt(Math.min(1.15, tv) / Math.PI); g.moveTo(x + rr, y); g.arc(x, y, rr, 0, Math.PI * 2);
      }
      g.fill(); g.restore();
    }
    function inkLine(path, lw, heavy) { // varying weight: thin stroke + a heavier crescent on the bottom-right
      if (heavy) {
        sx.clearRect(0, 0, W, H); sx.save(); sx.translate(heavy * 0.55, heavy * 0.6); sx.fillStyle = INK.k; sx.fill(path); sx.restore();
        sx.save(); sx.globalCompositeOperation = 'destination-out'; sx.fill(path); sx.restore(); K.drawImage(scratch, 0, 0);
      }
      K.save(); K.lineJoin = 'round'; K.lineCap = 'round'; K.lineWidth = lw; K.strokeStyle = INK.k; K.stroke(path); K.restore();
    }
    function shape(path, bb, sp) {
      for (const k of 'cmyk') { const g = plates[k]; g.save(); g.globalCompositeOperation = 'destination-out'; g.fill(path); g.restore(); if (sp[k]) screen(k, path, bb, sp[k]); }
      if (sp.lw) inkLine(path, sp.lw, sp.heavy);
    }
    const bbOf = (pts, m = 12) => { let a = 1e9, b = 1e9, c = -1e9, d = -1e9; for (const [x, y] of pts) { a = Math.min(a, x); b = Math.min(b, y); c = Math.max(c, x); d = Math.max(d, y); } return [a - m, b - m, c + m, d + m]; };
    const poly = (pts, sp, smooth) => shape(smooth ? blobP(pts) : polyP(pts), bbOf(pts), sp);
    const ell = (x, y, rx, ry, sp) => shape(ellP(x, y, rx, ry), [x - rx - 10, y - ry - 10, x + rx + 10, y + ry + 10], sp);
    const line = (pts, lw) => { K.save(); K.lineCap = 'round'; K.lineJoin = 'round'; K.lineWidth = lw; K.strokeStyle = INK.k; K.beginPath(); K.moveTo(pts[0][0], pts[0][1]); for (const p of pts.slice(1)) K.lineTo(p[0], p[1]); K.stroke(); K.restore(); };
    const limb = (x1, y1, x2, y2, w) => { const a = Math.atan2(y2 - y1, x2 - x1), s = Math.sin(a) * w / 2, c = Math.cos(a) * w / 2; return [[x1 + s, y1 - c], [x2 + s, y2 - c], [x2 - s, y2 + c], [x1 - s, y1 + c]]; };
    const gy = x => 830 - 80 * Math.exp(-(((x - 760) / 520) ** 2)) - 60 * Math.exp(-(((x - 1480) / 300) ** 2));
    const ridge = (f, step = 24) => { const p = [[-20, H + 20]]; for (let x = -20; x <= W + 20; x += step) p.push([x, f(x)]); p.push([W + 20, H + 20]); return p; };
    const cl = v => Math.max(0, Math.min(1, v));

    // ---------- sky (dusk made from three screens) ----------
    shape(rrP(0, 0, W, H, 0), [0, 0, W, H], { c: (x, y) => y < 250 ? 1.2 : cl(1 - (y - 250) / 420), m: (x, y) => cl(0.6 + y / 2400), y: (x, y) => cl((y - 360) / 300) * 0.9 });
    // moon + comic glow ticks + stars
    shape(ellP(300, 190, 112, 112), [180, 70, 420, 310], { c: 0.35, m: 0.35 });
    ell(300, 190, 86, 86, { y: 0.32, lw: 5, heavy: 8 });
    ell(270, 162, 16, 16, { y: 0.55, m: 0.08, lw: 2.5 }); ell(332, 224, 11, 11, { y: 0.55, m: 0.08, lw: 2.5 });
    [[520, 90], [700, 160], [860, 70], [1040, 140], [1230, 60], [1400, 130], [1600, 80], [1780, 170], [150, 330], [620, 300], [1150, 250], [1700, 300], [960, 220], [470, 220]].forEach(([x, y], i) => { const s = i % 3 === 0 ? 16 : 10; poly(star(x, y, s, s * 0.36, 4), { lw: 2 }); });

    // ---------- distant hills, three layers, lighter and thinner-lined further back ----------
    poly(ridge(x => 560 - 70 * Math.exp(-(((x - 1250) / 380) ** 2)) - 50 * Math.exp(-(((x - 300) / 300) ** 2)) + Math.sin(x * 0.01) * 10), { m: 1, c: 0.4, lw: 2.5 });
    poly(ridge(x => 640 - 60 * Math.exp(-(((x - 560) / 320) ** 2)) - 40 * Math.exp(-(((x - 1650) / 260) ** 2)) + Math.sin(x * 0.013 + 1) * 12), { c: 1, m: 0.5, lw: 3 });
    const nearF = x => 710 - 30 * Math.exp(-(((x - 1100) / 300) ** 2)) + Math.sin(x * 0.009 + 2) * 14;
    for (const [x, s] of [[170, 1], [230, 0.8], [1040, 0.9], [1110, 1.15], [1180, 0.85], [1760, 1]]) { const y = nearF(x) + 8; poly([[x, y - 92 * s], [x + 30 * s, y], [x - 30 * s, y]], { c: 1, m: 1, k: 0.6, lw: 2.5 }); }
    poly(ridge(nearF), { c: 1, m: 1, k: 0.2, lw: 3.5 });

    // ---------- main hill ----------
    const hillPts = ridge(gy, 20);
    poly(hillPts, { c: 0.6, y: 1, k: (x, y) => cl((y - gy(x) - 100) / 400) * 0.5, lw: 6, heavy: 0 });
    for (let x = 30; x < W; x += 34 + r() * 30) { const y = gy(x) + 4; if (x > 1340 && x < 1640) continue; line([[x, y + 10], [x + 4, y - 8]], 2.5); line([[x + 10, y + 12], [x + 18, y - 4]], 2.5); }

    // ---------- ruined tower ----------
    const tx = 1480, tb = gy(1480) + 20, tw = 200, th = 470;
    const towerPts = [[tx - tw / 2, tb], [tx - tw / 2 + 6, tb - th + 60], [tx - 70, tb - th + 30], [tx - 50, tb - th + 60], [tx - 30, tb - th], [tx - 6, tb - th + 40], [tx + 20, tb - th + 70], [tx + 44, tb - th + 110], [tx + 66, tb - th + 96], [tx + tw / 2 - 4, tb - th + 160], [tx + tw / 2, tb]];
    const towerP = polyP(towerPts), tbb = bbOf(towerPts);
    shape(towerP, tbb, { c: 0.3 });
    K.save(); K.clip(towerP); screen('k', rrP(tx + 30, tb - th, 120, th, 0), [tx + 30, tb - th, tx + 150, tb], (x, y) => 0.28 + (x - tx - 30) / 500); K.restore();
    // stone marks (comic shorthand: a few bricks, not all)
    K.save(); K.clip(towerP);
    for (let row = 0; row < 10; row++) for (let k = 0; k < 3; k++) {
      if ((row * 7 + k * 3) % 5 > 2) continue; const bx = tx - tw / 2 + 10 + k * 66 + (row % 2) * 30, by = tb - 30 - row * 44;
      line([[bx, by], [bx + 54, by]], 2); line([[bx + 54, by], [bx + 54, by - 40]], 2);
    }
    K.restore();
    inkLine(towerP, 6, 10);
    line([[tx + 30, tb - 4], [tx + 30, tb - th + 80]], 2.5);
    const arch = (x, y, w, h) => [[x - w, y], [x - w, y - h], ...Array.from({ length: 9 }, (_, i) => [x - Math.cos(i / 8 * Math.PI) * w, y - h - Math.sin(i / 8 * Math.PI) * w * 1.1]), [x + w, y - h], [x + w, y]];
    poly(arch(tx, tb - 250, 26, 48), { k: 1, lw: 4 }); poly(arch(tx, tb - 2, 34, 78), { k: 1, lw: 4 });
    for (let i = 0; i < 14; i++) { const y = tb - 30 - i * 24, x = tx - tw / 2 + 10 + Math.sin(i * 0.9) * 16; ell(x, y, 11, 7, { c: 0.85, y: 0.95, lw: 2 }); }
    poly([[tx + 120, tb], [tx + 126, tb - 36], [tx + 180, tb - 30], [tx + 176, tb + 4]], { c: 0.28, m: 0.22, k: 0.3, lw: 4, heavy: 6 });
    poly([[tx - 170, tb + 6], [tx - 160, tb - 22], [tx - 118, tb - 18], [tx - 124, tb + 8]], { c: 0.28, m: 0.22, k: 0.2, lw: 4, heavy: 6 });

    // ---------- characters ----------
    const WX = 768, WY = gy(768) + 8, FX = 1030, FY = gy(1030) + 10, S = 1.45, SF = 1.4; // wanderer about 336 px tall
    const LX = WX + 76 * S, LY = WY - 74 * S;
    // lantern light: an extra yellow screen + burst lines (printed light)
    screen('y', ellP(LX, LY, 230, 230), [LX - 240, LY - 240, LX + 240, LY + 240], (x, y) => 0.75 * cl(1 - Math.hypot(x - LX, y - LY) / 230));
    // ground shadows
    ell(WX + 10, WY + 4, 96, 13, { k: 0.6, c: 0.5 }); ell(FX + 12, FY + 4, 78, 11, { k: 0.6, c: 0.5 });
    // cast shadow from the lantern: a spot-black streak on the grass to the left of the wanderer
    poly([[WX - 30, WY + 2], [WX - 250, WY + 14], [WX - 260, WY + 24], [WX - 20, WY + 12]], { k: 0.75, c: 0.4 }, true);
    const Wp = pts => pts.map(([x, y]) => [WX + x * S, WY + y * S]);
    const Fp = pts => pts.map(([x, y]) => [FX + x * SF, FY + y * SF]);
    const RED = { m: 1, y: 0.92 }, LEG = { k: 1, lw: 4 };
    poly(Wp(limb(-8, -60, -26, -10, 20)), LEG);
    poly(Wp([[-40, -14], [-14, -16], [-12, 0], [-44, 0]]), { k: 1, lw: 4 });
    poly(Wp([[-14, -150], [-70, -140], [-92, -120], [-60, -126], [-20, -134]]), { y: 1, m: 0.12, lw: 4, heavy: 5 });
    const cloakPts = Wp([[-6, -162], [24, -150], [44, -110], [54, -54], [30, -48], [6, -56], [-22, -46], [-62, -42], [-48, -100], [-30, -146]]);
    poly(cloakPts, { ...RED });
    K.save(); K.clip(polyP(cloakPts)); screen('k', rrP(WX - 100, WY - 140, 200, 140, 0), [WX - 100, WY - 140, WX + 100, WY], (x, y) => cl((y - WY + 120) / 160) * 0.55); K.restore();
    inkLine(polyP(cloakPts), 6, 10);
    line(Wp([[-4, -150], [-12, -100], [-18, -50]]), 2.5); line(Wp([[20, -130], [30, -90], [34, -56]]), 2);
    poly(Wp(limb(12, -58, 28, -12, 20)), { k: 1, lw: 4 });
    poly(Wp([[16, -16], [42, -18], [52, -4], [50, 0], [16, 0]]), { k: 1, lw: 4 });
    poly(Wp(limb(18, -128, 64, -108, 20)), { ...RED, k: 0.25, lw: 4, heavy: 5 });
    ell(WX + 66 * S, WY - 108 * S, 10 * S, 10 * S, { m: 0.18, y: 0.32, lw: 3 });
    line([[WX + 66 * S, WY - 106 * S], [LX, LY - 26 * S]], 3);
    poly(Wp([[60, -92], [92, -92], [84, -102], [68, -102]]), { k: 1, lw: 3 });
    poly(Wp([[62, -92], [90, -92], [90, -56], [62, -56]]), { y: 1, lw: 4, heavy: 5 });
    ell(LX, LY, 7 * S, 10 * S, {});
    poly(Wp([[58, -56], [94, -56], [90, -48], [62, -48]]), { k: 1, lw: 3 });
    for (let i = 0; i < 14; i++) { const a = i / 14 * Math.PI * 2, r0 = 54 + (i % 2) * 14; line([[LX + Math.cos(a) * r0, LY + Math.sin(a) * r0], [LX + Math.cos(a) * (r0 + 26), LY + Math.sin(a) * (r0 + 26)]], 2.5); }
    const hoodPts = Wp([[-44, -232], [-10, -206], [18, -212], [40, -190], [44, -160], [30, -140], [-10, -138], [-36, -156], [-40, -196]]);
    poly(hoodPts, { ...RED });
    K.save(); K.clip(polyP(hoodPts)); screen('k', rrP(WX - 80, WY - 220 * S, 160, 120, 0), [WX - 80, WY - 220 * S, WX + 80, WY - 130 * S], (x, y) => cl((y - (WY - 200 * S)) / 90) * 0.45); K.restore();
    inkLine(polyP(hoodPts), 6, 9);
    // rim light, the comic way: paper-white slivers knocked out of the colour on the edges facing the moon
    const knock = pts => { const pp = polyP(pts); for (const k of 'cmyk') { const g = plates[k]; g.save(); g.globalCompositeOperation = 'destination-out'; g.fill(pp); g.restore(); } };
    knock(Wp([[-38, -224], [-30, -200], [-24, -166], [-33, -196]]));
    knock(Wp([[-30, -140], [-42, -104], [-54, -54], [-46, -104]]));
    knock(Wp([[-4, -208], [12, -206], [4, -201]]));
    ell(WX + 22 * S, WY - 170 * S, 18 * S, 22 * S, { m: 0.18, y: 0.32, lw: 3 });
    ell(WX + 30 * S, WY - 174 * S, 4, 5.5, { k: 1 }); ell(WX + 25 * S, WY - 160 * S, 7, 5, { m: 0.5 });
    poly(Wp([[-14, -150], [30, -146], [32, -134], [-16, -136]]), { y: 1, m: 0.12, lw: 3 });
    // fox
    const FOX = { m: 0.55, y: 1 };
    poly(Fp(limb(-24, -26, -32, 0, 9)), { ...FOX, k: 0.35, lw: 3 }); poly(Fp(limb(20, -26, 14, 0, 9)), { ...FOX, k: 0.35, lw: 3 });
    poly(Fp([[-34, -42], [-58, -58], [-66, -84], [-56, -108], [-40, -112], [-48, -92], [-44, -70], [-26, -54]]), { ...FOX, lw: 4, heavy: 6 });
    poly(Fp([[-56, -108], [-40, -112], [-44, -98], [-54, -96]]), { y: 0.08, lw: 2 });
    ell(FX - 4 * SF, FY - 36 * SF, 42 * SF, 18 * SF, { ...FOX });
    K.save(); K.clip(ellP(FX - 4 * SF, FY - 36 * SF, 42 * SF, 18 * SF)); screen('k', rrP(FX - 60 * SF, FY - 36 * SF, 120 * SF, 20 * SF, 0), [FX - 60 * SF, FY - 36 * SF, FX + 60 * SF, FY - 16 * SF], 0.4); K.restore();
    inkLine(ellP(FX - 4 * SF, FY - 36 * SF, 42 * SF, 18 * SF), 5, 7);
    poly(Fp(limb(-14, -26, -4, 0, 9)), { ...FOX, lw: 3 }); poly(Fp(limb(30, -26, 36, 0, 9)), { ...FOX, lw: 3 });
    poly(Fp([[38, -60], [42, -88], [54, -64]]), { ...FOX, k: 0.35, lw: 3 }); poly(Fp([[48, -62], [60, -86], [62, -60]]), { ...FOX, lw: 3 });
    poly(Fp([[26, -48], [44, -66], [60, -62], [84, -48], [70, -40], [48, -34], [32, -36]]), { ...FOX, lw: 4, heavy: 6 });
    poly(Fp([[50, -46], [84, -48], [70, -40], [52, -38]]), { y: 0.08, lw: 2 });
    ell(FX + 84 * SF, FY - 48 * SF, 4.5, 4.5, { k: 1 }); ell(FX + 58 * SF, FY - 54 * SF, 3.5, 4.5, { k: 1 });

    // ---------- fireflies + foreground grass strokes ----------
    // a paper-white disc with an ink ring and a yellow core: reads on the yellow sky, the magenta hills and the green grass
    for (const [x, y] of [[560, 470], [620, 590], [1200, 450], [1250, 560], [1320, 640], [1660, 600], [1760, 470], [420, 680], [1160, 690], [300, 560], [880, 430], [1840, 640]]) {
      ell(x, y, 10, 10, { lw: 2.5 }); ell(x, y, 4.5, 4.5, { y: 1, m: 0.25 });
      for (let k = 0; k < 4; k++) { const a = k * Math.PI / 2 + Math.PI / 4; line([[x + Math.cos(a) * 14, y + Math.sin(a) * 14], [x + Math.cos(a) * 21, y + Math.sin(a) * 21]], 2); }
    }
    for (let i = 0; i < 40; i++) { const x = 480 + r() * 1440, y = gy(x) + 130 + r() * 220; if (y > H - 40) continue; for (let k = -1; k <= 1; k++) line([[x + k * 9, y], [x + k * 13, y - 18 - (k === 0 ? 10 : 0)]], 3); }

    // ---------- foreground: spot-black grass and a rock cut by the panel border (nearest plane) ----------
    poly([[1640, H + 10], [1700, 1000], [1790, 972], [1900, 990], [1960, 1040], [1960, H + 10]], { k: 1, lw: 4 }, true);
    for (const [x, h, l] of [[1560, 120, -20], [1600, 170, 10], [1650, 140, 30], [1720, 230, -10], [1790, 200, 26], [1850, 260, -24], [1900, 210, 14], [600, 90, -12], [640, 120, 10], [690, 80, 18]])
      poly([[x - 20, H + 10], [x - 6 + l * 0.5, H - h * 0.55], [x + l, H - h], [x + 6 + l * 0.5, H - h * 0.5], [x + 20, H + 10]], { k: 1, lw: 3 });

    // ---------- caption box (label card) ----------
    const cx0 = 52, cy0 = 868, cw = 420, ch = 160;
    shape(rrP(cx0, cy0, cw, ch, 0), [cx0, cy0, cx0 + cw, cy0 + ch], { y: 0.92, lw: 5, heavy: 9 });
    htext(K, '17 · COMIC BOOK', cx0 + 24, cy0 + 54, { size: 40, weight: 900, italic: true, fill: INK.k });
    const sw = [{ c: 1, m: 0.6 }, { m: 0.4, y: 0.85 }, { c: 0.8, y: 0.88 }, { c: 0.3 }, { m: 1, y: 0.92 }, { m: 0.55, y: 1 }];
    sw.forEach((sp, i) => { const x = cx0 + 24 + i * 64; shape(rrP(x, cy0 + 80, 50, 50, 0), [x, cy0 + 80, x + 50, cy0 + 130], { ...sp, lw: 3, heavy: 4 }); });

    // ---------- print: paper, then the three colour plates off-register, then black ----------
    ctx.fillStyle = PAPER; ctx.fillRect(0, 0, W, H);
    // hard-edge every plate (ink is on or off: no soft edges, like a real print)
    for (const k of 'cmyk') { const g = plates[k], id = g.getImageData(0, 0, W, H), d = id.data, [R, G, B] = rgbOf(INK[k]);
      for (let i = 0; i < d.length; i += 4) { if (d[i + 3] >= 110) { d[i] = R; d[i + 1] = G; d[i + 2] = B; d[i + 3] = 255; } else d[i + 3] = 0; }
      g.putImageData(id, 0, 0); }
    ctx.save(); ctx.globalCompositeOperation = 'multiply';
    for (const k of 'ymc') ctx.drawImage(plates[k].canvas, OFF[k][0], OFF[k][1]);
    ctx.drawImage(K.canvas, 0, 0); ctx.restore();
    // panel border with a paper gutter
    ctx.fillStyle = PAPER; ctx.fillRect(0, 0, W, 22); ctx.fillRect(0, H - 22, W, 22); ctx.fillRect(0, 0, 22, H); ctx.fillRect(W - 22, 0, 22, H);
    ctx.lineWidth = 8; ctx.strokeStyle = INK.k; ctx.strokeRect(26, 26, W - 52, H - 52);
  },
};
