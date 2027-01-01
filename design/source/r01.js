// r01 Gothic castle metroidvania (recipe showpiece) — detailed 32-bit gothic pixel art, 480x270 x4.
// Moonlight through stained glass is the cool key light (upper left); candles and the chandelier are the warm accents.
// Our own hero: a crimson-hooded hunter with a chain-blade. Our own foe: the Bone Warden, an armoured skeleton knight.
GENRES['01'] = {
  draw(ctx) {
    const w = 480, h = 270, r = RNG(4101);
    const R = {
      night: ['#07060e', '#0c0a16'],
      stone: ['#120e20', '#1a1530', '#241d40', '#30274f', '#3f3462', '#524578', '#695b91', '#8676ad'],
      moon: ['#1d2b52', '#2c4578', '#456aa4', '#6d94c8', '#a3c4e8', '#e0eeff'],
      mlit: ['#3a4068', '#535c8a', '#7480ae', '#9eaad0'],
      blood: ['#24060f', '#420b1b', '#6a1024', '#981b2e', '#c42c38', '#ea5243', '#ff8f6a'],
      gold: ['#301709', '#5c2d0d', '#904c14', '#c47c20', '#eaaa34', '#ffd968', '#fff6c4'],
      warm: ['#4a2a3a', '#6e3e42', '#9a5a46'],
      bone: ['#3c3244', '#655b6c', '#99909a', '#cac2bd', '#f2eadf'],
      steel: ['#1b1b2b', '#2f3148', '#4b506d', '#737b9a', '#a6b0ca', '#dfe6f6'],
      skin: ['#5c2e32', '#9c5c50', '#d6967c', '#f4c6a4'],
      leath: ['#1e1016', '#3a2026', '#5c3632', '#845440'],
      coat: ['#111520', '#1c2333', '#2b3549', '#3f4d64'],
      glassP: ['#341450', '#5c2888', '#9452c2'],
      glassG: ['#123c38', '#1f6c56', '#3ea676'],
      eye: ['#ff3c2c', '#ffb0a0'],
    };
    const PAL = Object.values(R).flat();
    const pb = new PB(w, h);
    const WHITE = '#ffffff';

    // ---------- helpers ----------
    const M = new PB(w, h); let bb = [0, 0, 0, 0];
    M.rect = (x, y, ww, hh, col = WHITE) => PB.prototype.rect.call(M, x, y, ww, hh, col);
    function mask(fn) {
      M.d.fill(0); fn(M);
      let x0 = w, y0 = h, x1 = -1, y1 = -1;
      for (let y = 0; y < h; y++) { const o = y * w; for (let x = 0; x < w; x++) if (M.d[o + x]) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; y1 = y; } }
      bb = [x0, y0, x1, y1]; return M;
    }
    // form shading: distance to the edge toward the light vs away from it picks a band of the ramp (hard bands, checker at the seams)
    function sh(dst, ramp, fn, o = {}) {
      const m = mask(fn); const lx = o.lx ?? -0.55, ly = o.ly ?? -0.84, max = o.max ?? 28, n = ramp.length, bias = o.bias ?? 0, span = o.span ?? 1;
      const [x0, y0, x1, y1] = bb;
      for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) {
        if (!m.d[y * w + x]) continue;
        let a = 0; while (a < max && m.get(Math.round(x + lx * (a + 1)), Math.round(y + ly * (a + 1)))) a++;
        let b = 0; while (b < max && m.get(Math.round(x - lx * (b + 1)), Math.round(y - ly * (b + 1)))) b++;
        let t = (b + 0.5) / (a + b + 1); t = Math.max(0, Math.min(0.999, 0.5 + (t - 0.5) * span + bias));
        const f = t * n; let k = Math.floor(f);
        if (f - k < 0.22 && ((x + y) & 1) && k > 0) k--;
        dst.px(x, y, ramp[Math.min(n - 1, k)]);
      }
      return m;
    }
    function limb(m, x1, y1, x2, y2, r1, r2 = r1) {
      const n = Math.ceil(Math.hypot(x2 - x1, y2 - y1) * 2) + 1;
      for (let i = 0; i <= n; i++) { const t = i / n; m.disc(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t, r1 + (r2 - r1) * t, WHITE); }
    }
    const bay = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    // lighten (or tint) existing pixels toward a colour with a dithered strength field
    function lightPass(fn, col, amt) {
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const s = fn(x, y); if (s <= 0) continue;
        if (bay(x, y) < s) { const v = pb.d[y * w + x]; pb.d[y * w + x] = c32(mix(hex32(v), col, amt)); }
      }
    }
    function otext(dst, s, x, y, col, out, sc = 1) {
      for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [1, 1], [-1, 1], [1, -1]]) ptext(dst, s, x + dx, y + dy, out, sc);
      ptext(dst, s, x, y, col, sc);
    }
    // pointed (gothic) arch: half-span a, arc radius rr, springing line ys, bottom yb
    function inArch(x, y, cx, ys, a, rr, yb = 999) {
      if (y > yb) return false;
      const px = x + 0.5, py = y + 0.5;
      if (py >= ys) return Math.abs(px - cx) <= a;
      const d = rr - a;
      return Math.hypot(px - (cx + d), py - ys) <= rr && Math.hypot(px - (cx - d), py - ys) <= rr;
    }

    // ---------- 1. far wall (cool, low contrast: the air between us and it) ----------
    const FLOOR = 200;
    pb.vgrad(0, 0, w, FLOOR, [R.night[1], R.stone[1], R.stone[1], R.stone[2]]);
    for (let y = 0; y < FLOOR; y += 7) {
      const off = ((y / 7) & 1) * 9;
      for (let x = -off; x < w; x += 18) {
        pb.rect(x, y, 18, 1, R.stone[0]); pb.rect(x, y, 1, 7, R.stone[0]);
        if (r() < 0.5) pb.rect(x + 1, y + 1, 4 + (r() * 10 | 0), 1, R.stone[2]);
        if (r() < 0.12) pb.px(x + 3 + r() * 12, y + 3 + r() * 3, R.stone[0]);
      }
    }
    // ---------- 2. stained-glass windows ----------
    const WIN = [110, 238, 366], WYS = 72, WYB = 166, WA = 19, WR = 33;
    const glassCols = [R.moon[2], R.moon[1], R.moon[2], R.glassP[0], R.moon[1], R.moon[2], R.moon[1], R.blood[3], R.moon[2], R.moon[1], R.glassP[1], R.moon[2], R.moon[1], R.moon[3], R.moon[1], R.moon[2], R.glassG[1], R.moon[1]];
    for (const cx of WIN) {
      // moonlight spill on the wall around the window
      lightPass((x, y) => { const d = Math.hypot((x - cx) / 1.0, (y - 110) / 1.6) / 70; return d < 0.55 ? (0.55 - d) * 0.5 : 0; }, R.moon[3], 0.22);
      for (let y = WYS - WR - 8; y <= WYB + 4; y++) for (let x = cx - WA - 8; x <= cx + WA + 8; x++) {
        if (inArch(x, y, cx, WYS, WA + 6, WR + 6, WYB + 3)) pb.px(x, y, x < cx - WA - 3 || y < WYS - 30 ? R.stone[5] : R.stone[4]);
        if (inArch(x, y, cx, WYS, WA + 4, WR + 4, WYB + 2)) pb.px(x, y, x < cx ? R.stone[0] : R.stone[1]);
        if (!inArch(x, y, cx, WYS, WA, WR, WYB)) continue;
        // glass: diamond lattice, red/gold borders, medallions, a rose at the top
        const u = x - cx, lead = R.stone[0];
        let col;
        const pi = Math.floor((x + y) / 8), pj = Math.floor((x - y + 600) / 8);
        col = glassCols[(pi * 7 + pj * 3 + (cx >> 3)) % glassCols.length];
        if (y < WYS - 6) col = (pi + pj) % 3 === 0 ? R.moon[3] : (pi + pj) % 3 === 1 ? R.moon[2] : R.glassP[1];
        const edge = !inArch(x, y, cx, WYS, WA - 3, WR - 3, WYB - 3);
        if (edge) col = (Math.floor(y / 6) % 3) ? R.blood[3] : R.gold[3];
        if (!edge && ((x + y) % 8 === 0 || (x - y + 600) % 8 === 0)) col = lead;
        if (!edge && col !== lead && y < 96 && ((x * 3 + y) % 11) === 0) col = R.moon[4];
        // medallions in each light
        for (const mx of [cx - 9, cx + 9]) { const d = Math.hypot(x + 0.5 - mx, y + 0.5 - 126); if (d < 6.5) col = d > 5 ? R.gold[4] : d > 3.2 ? R.glassP[1] : (d > 1.5 ? R.blood[4] : R.gold[5]); if (d >= 6.5 && d < 7.5) col = lead; }
        // rose window in the head
        const rd = Math.hypot(x + 0.5 - cx, y + 0.5 - (WYS - 10)), ra = Math.atan2(y + 0.5 - (WYS - 10), x + 0.5 - cx);
        if (rd < 11) { col = rd < 3 ? R.gold[5] : (Math.floor((ra + Math.PI) / (Math.PI / 4)) % 2 ? R.blood[3] : R.moon[4]); if (rd > 9.6 || (rd > 3 && rd < 4) || Math.abs(Math.sin(ra * 4)) < 0.12) col = lead; }
        if (Math.abs(u + 0.5) < 1 && y > WYS - 1) col = lead; // mullion
        if (y === 100 || y === 150) col = lead; // transoms
        if (y > 150 && !edge && col !== lead) col = (x + y) & 1 ? R.moon[1] : R.glassP[0]; // lower panes darker
        pb.px(x, y, col);
      }
      pb.rect(cx - WA - 9, WYB + 2, WA * 2 + 18, 2, R.stone[6]); pb.rect(cx - WA - 9, WYB + 4, WA * 2 + 18, 2, R.stone[2]);
    }

    // ---------- 3. near arcade: spandrels, pointed arches, columns (warmer purple, more contrast) ----------
    const COLS = [46, 174, 302, 430], CAP = 44, AA = 48, AR = 72, ATH = 9;
    for (let y = 0; y < CAP + 2; y++) for (let x = 0; x < w; x++) {
      // which bay is x in?
      const bayi = Math.floor((x + 18) / 128), cx = bayi * 128 - 18 + 64 + 0; // bay centres 110, 238, 366 (and -18, 494)
      const inner = inArch(x, y, cx, CAP, AA, AR), outer = inArch(x, y, cx, CAP, AA + ATH, AR + ATH);
      if (inner) continue;
      if (outer) {
        // voussoirs: radial joints
        const d = AR - AA, side = x < cx ? 1 : -1, ang = Math.atan2(y + 0.5 - CAP, x + 0.5 - (cx + side * d));
        const joint = Math.abs(Math.sin(ang * 34)) < 0.16;
        const rIn = Math.hypot(x + 0.5 - (cx + side * d), y + 0.5 - CAP) - AR;
        let col = rIn < 1.5 ? R.stone[6] : rIn < 4 ? R.stone[5] : rIn < 7 ? R.stone[4] : R.stone[2];
        if (joint && rIn > 1) col = R.stone[1];
        pb.px(x, y, col);
      } else {
        // spandrel wall: darker brickwork
        const yy = y, row = Math.floor(yy / 6), off = (row & 1) * 7;
        let col = R.stone[1];
        if (yy % 6 === 0 || (x + off) % 14 === 0) col = R.stone[0];
        else if (yy % 6 === 1 && ((x * 7 + row * 3) % 5) < 2) col = R.stone[2];
        pb.px(x, y, col);
      }
    }
    // columns: shaded cylinders with fluting, capitals and bases
    const colLayer = new PB(w, h);
    for (const cx of COLS) {
      sh(colLayer, [R.stone[1], R.stone[2], R.stone[3], R.stone[4], R.stone[5], R.stone[6]], m => m.rect(cx - 10, CAP + 10, 20, FLOOR - CAP - 4), { lx: -1, ly: 0, max: 24 });
      for (const fx of [-6, -2, 2, 6]) for (let y = CAP + 12; y < FLOOR - 8; y++) if ((y & 7) !== 0) colLayer.px(cx + fx, y, fx < 0 ? R.stone[3] : R.stone[1]);
      // capital: abacus + bell with leaf carving
      sh(colLayer, [R.stone[2], R.stone[3], R.stone[5], R.stone[6], R.stone[7]], m => { m.rect(cx - 17, CAP - 2, 34, 5); m.poly([[cx - 15, CAP + 3], [cx + 15, CAP + 3], [cx + 10, CAP + 11], [cx - 10, CAP + 11]], WHITE); }, { lx: -1, ly: -0.4 });
      for (let i = -12; i <= 12; i += 6) { colLayer.px(cx + i, CAP + 5, R.stone[1]); colLayer.px(cx + i + 1, CAP + 6, R.stone[1]); colLayer.px(cx + i, CAP + 8, R.stone[7]); }
      colLayer.rect(cx - 17, CAP + 3, 34, 1, R.stone[1]);
      // base: torus + plinth
      sh(colLayer, [R.stone[1], R.stone[2], R.stone[4], R.stone[5], R.stone[6]], m => { m.rect(cx - 13, FLOOR - 10, 26, 4); m.rect(cx - 15, FLOOR - 6, 30, 7); }, { lx: -1, ly: -0.5 });
      colLayer.rect(cx - 15, FLOOR - 7, 30, 1, R.stone[1]);
      // cracks and chips
      let yy = CAP + 30 + (cx % 40), xx = cx - 3 + (cx % 5);
      for (let i = 0; i < 14; i++) { colLayer.px(xx, yy, R.stone[0]); yy++; if (r() < 0.4) xx += r() < 0.5 ? -1 : 1; }
      colLayer.px(cx + 9, CAP + 70, R.stone[0]); colLayer.px(cx + 9, CAP + 71, R.stone[0]); colLayer.px(cx + 8, CAP + 71, R.stone[1]);
      // moss at the foot
      for (let i = 0; i < 9; i++) colLayer.px(cx - 14 + r() * 28, FLOOR - 8 - r() * 4, r() < 0.5 ? R.glassG[0] : R.glassG[1]);
    }
    pb.draw(colLayer);
    // wall sconces on the columns (warm pools)
    const SCONCE = [];
    for (const cx of COLS) {
      const sy = 116;
      pb.rect(cx - 2, sy, 5, 2, R.leath[1]); pb.rect(cx - 1, sy + 2, 3, 3, R.leath[0]); pb.px(cx, sy + 5, R.leath[1]);
      pb.rect(cx - 1, sy - 5, 3, 5, R.bone[3]); pb.px(cx - 1, sy - 5, R.bone[4]);
      SCONCE.push([cx, sy - 8]);
    }

    // ---------- 4. chandelier (hangs in the middle bay, silhouetted against the glass) ----------
    const CH = 238, CY = 44, FLAMES = [];
    for (let y = 0; y < CY - 10; y++) pb.px(CH + (y % 4 < 2 ? 0 : 1), y, y % 4 === 1 ? R.steel[2] : R.steel[0]);
    pb.rect(CH - 2, CY - 12, 5, 16, R.steel[1]); pb.rect(CH - 2, CY - 12, 1, 16, R.gold[3]);
    pb.disc(CH, CY + 7, 3, R.steel[1]); pb.px(CH - 1, CY + 6, R.gold[4]); pb.rect(CH, CY + 10, 1, 4, R.steel[1]); pb.px(CH, CY + 14, R.moon[5]);
    for (let x = -26; x <= 26; x++) { const yy = CY + Math.round(Math.sqrt(Math.max(0, 1 - (x / 26) ** 2)) * 3); pb.px(CH + x, yy, R.steel[1]); pb.px(CH + x, yy - 1, x < 0 ? R.gold[3] : R.gold[2]); }
    for (let x = -26; x <= 26; x++) { const yy = CY - Math.round(Math.sqrt(Math.max(0, 1 - (x / 26) ** 2)) * 3); pb.px(CH + x, yy, R.steel[0]); }
    for (const dx of [-26, -13, 0, 13, 26]) {
      const by = CY - (dx === 0 ? 8 : Math.abs(dx) === 13 ? 5 : 3);
      pb.rect(CH + dx - 2, by, 5, 2, R.gold[3]); pb.px(CH + dx - 2, by, R.gold[5]);
      pb.rect(CH + dx - 1, by - 6, 2, 6, R.bone[3]); pb.px(CH + dx - 1, by - 6, R.bone[4]);
      FLAMES.push([CH + dx, by - 8, 1]);
    }
    for (let x = -24; x <= 24; x += 4) { const yy = CY + 3 + Math.round(Math.sqrt(Math.max(0, 1 - (x / 26) ** 2)) * 2); pb.px(CH + x, yy, R.steel[2]); pb.px(CH + x, yy + 1, (x / 4) & 1 ? R.moon[5] : R.glassP[2]); }

    // ---------- 5. grand staircase (right) with a balustrade ----------
    const STX = 372, STEP_W = 10, STEP_H = 6, FL = 214;
    const treadY = x => FL - STEP_H * (1 + Math.floor((x - STX) / STEP_W));
    for (let y = FLOOR; y < 226; y++) for (let x = STX - 4; x < w; x++) pb.px(x, y, (y % 7 === 0 || (x + ((y / 7 | 0) & 1) * 9) % 18 === 0) ? R.stone[0] : R.stone[2]);
    // masonry under the stair (stringer) with a dark arch opening
    for (let x = STX; x < w; x++) {
      const ty = treadY(x);
      for (let y = ty; y < FL + 12; y++) {
        let col = R.stone[2];
        if ((y - ty) < 6) col = (y - ty) === 0 ? R.stone[6] : (y - ty) < 2 ? R.stone[5] : R.stone[3];
        else { const row = Math.floor(y / 6), off = (row & 1) * 6; if (y % 6 === 0 || (x + off) % 12 === 0) col = R.stone[1]; }
        pb.px(x, y, col);
      }
    }
    // carpet runner on the stair treads
    for (let x = STX; x < w; x++) { const ty = treadY(x); pb.px(x, ty, R.blood[4]); pb.px(x, ty + 1, R.blood[3]); if ((x - STX) % STEP_W < 2) { pb.rect(x, ty, 1, STEP_H, R.blood[2]); } }
    for (let x = STX; x < w; x += STEP_W) { const ty = treadY(x); pb.rect(x, ty + 2, STEP_W, 1, R.gold[3]); }
    // dark arch under the stair
    for (let y = 168; y < FL + 12; y++) for (let x = 410; x < 470; x++) if (inArch(x, y, 446, 196, 14, 22) && y > treadY(x) + 10) pb.px(x, y, y < 194 ? R.night[1] : R.night[0]);
    // balustrade: rail + turned balusters + newel post
    const railY = x => treadY(x) - 20;
    for (let x = STX - 2; x < w; x++) {
      const ry = Math.round(FL - 26 - (x - STX) * 0.6);
      pb.rect(x, ry, 1, 3, R.stone[5]); pb.px(x, ry, R.stone[7]); pb.px(x, ry + 3, R.stone[1]);
      if ((x - STX) % 6 === 2) {
        const ty = treadY(x);
        for (let y = ry + 4; y < ty; y++) { const k = (y - ry) % 9; pb.rect(x, y, 2, 1, k < 2 ? R.stone[5] : R.stone[3]); pb.px(x + 2, y, R.stone[1]); if (k === 4) pb.rect(x - 1, y, 4, 1, R.stone[5]); }
      }
    }
    // newel post with a little stone gargoyle statue
    sh(pb, [R.stone[1], R.stone[3], R.stone[4], R.stone[5], R.stone[6]], m => { m.rect(STX - 9, FL - 34, 9, 34); m.rect(STX - 11, FL - 37, 13, 4); }, { lx: -1, ly: -0.3 });
    sh(pb, [R.stone[2], R.stone[4], R.stone[5], R.stone[6]], m => { m.ell(STX - 5, FL - 42, 5, 5, WHITE); m.poly([[STX - 10, FL - 46], [STX - 8, FL - 52], [STX - 6, FL - 46]], WHITE); m.poly([[STX - 4, FL - 46], [STX - 2, FL - 52], [STX, FL - 46]], WHITE); m.poly([[STX - 11, FL - 44], [STX - 16, FL - 50], [STX - 9, FL - 40]], WHITE); });
    pb.px(STX - 7, FL - 43, R.blood[3]); pb.px(STX - 3, FL - 43, R.blood[3]);
    void railY;

    // ---------- 6. floor: perspective marble checker, red carpet, carved front face ----------
    const VX = 240, VY = 60, FB = 226;
    for (let y = FLOOR; y < FB; y++) for (let x = 0; x < STX; x++) {
      const X = VX + (x + 0.5 - VX) * ((FB - VY) / (y + 0.5 - VY));
      const ix = Math.floor(X / 22), iy = y < 204 ? 0 : y < 208 ? 1 : 2;
      let col = (ix + iy) & 1 ? R.stone[2] : R.stone[4];
      if (y === FLOOR) col = R.stone[1];
      if (Math.abs(X - ix * 22) < 0.8) col = R.stone[1];
      if (((ix * 13 + iy * 7 + Math.floor(x / 3)) % 17) === 0 && col === R.stone[4]) col = R.stone[5];
      pb.px(x, y, col);
    }
    // carpet runner (feet stand on it)
    const CT = 208, CB = 221;
    for (let x = 0; x < STX + 2; x++) for (let y = CT; y < CB; y++) {
      let col = R.blood[2];
      if (y === CT) col = R.blood[4]; else if (y === CT + 1) col = R.gold[4]; else if (y === CB - 2) col = R.gold[3]; else if (y === CB - 1) col = R.blood[1];
      else { const dx = Math.abs(((x + 6) % 12) - 6), dy = Math.abs(y - 214); if (dx + dy === 3) col = R.blood[3]; if (dx + dy === 0) col = R.gold[3]; if (y === CT + 2) col = R.blood[3]; }
      pb.px(x, y, col);
    }
    // front ledge: molding + big blocks, darkening downward
    for (let x = 0; x < w; x++) { pb.px(x, FB, R.stone[6]); pb.px(x, FB + 1, R.stone[5]); pb.px(x, FB + 2, R.stone[4]); pb.px(x, FB + 3, R.stone[4]); pb.px(x, FB + 4, R.stone[1]); }
    for (let y = FB + 5; y < h; y++) {
      const row = Math.floor((y - FB - 5) / 13), off = (row & 1) * 16;
      for (let x = 0; x < w; x++) {
        const ly = (y - FB - 5) % 13, lx = (x + off) % 32;
        let col = R.stone[2];
        if (ly === 0 || lx === 0) col = R.stone[0]; else if (ly === 1 || lx === 1) col = R.stone[3];
        if (y > 246 && bay(x, y) < (y - 246) / 30) col = col === R.stone[3] ? R.stone[2] : R.stone[1];
        if (y > 258 && bay(x, y) < (y - 258) / 14) col = R.night[1];
        pb.px(x, y, col);
      }
    }
    for (let i = 0; i < 40; i++) { const x = r() * w | 0, y = FB + 7 + r() * 30 | 0; pb.px(x, y, R.stone[0]); pb.px(x + 1, y + 1, R.stone[0]); }
    // carved frieze: quatrefoil panels
    for (let px0 = 4; px0 < w; px0 += 32) {
      const cx = px0 + 12, cy = FB + 12;
      pb.rect(px0 + 2, FB + 7, 20, 11, R.stone[1]); pb.rect(px0 + 2, FB + 7, 20, 1, R.stone[0]); pb.rect(px0 + 2, FB + 7, 1, 11, R.stone[0]); pb.rect(px0 + 2, FB + 17, 20, 1, R.stone[4]); pb.rect(px0 + 21, FB + 7, 1, 11, R.stone[4]);
      for (const [dx, dy] of [[-3, 0], [3, 0], [0, -2.5], [0, 2.5]]) pb.disc(cx + dx, cy + dy, 2.6, R.stone[3]);
      for (const [dx, dy] of [[-3, 0], [3, 0], [0, -2.5], [0, 2.5]]) pb.disc(cx + dx + 0.5, cy + dy + 0.5, 1.6, R.stone[0]);
      pb.px(cx, cy, R.stone[5]); pb.px(cx - 5, cy - 1, R.stone[5]); pb.px(cx - 1, cy - 4, R.stone[5]);
    }

    // ---------- 7. moonbeams through the glass (dithered shafts, slanting down-right) ----------
    const SL = 0.44;
    const beam = (x, y) => {
      let s = 0;
      for (const cx of WIN) {
        if (y < WYS - 20) continue;
        const x0 = x - (y - (WYS - 20)) * SL; const d = Math.abs(x0 - cx);
        if (d < WA + 2) { const edge = Math.min(1, (WA + 2 - d) / 9); s = Math.max(s, edge * (0.3 + 0.5 * Math.min(1, Math.max(0, y - WYS) / 90))); }
      }
      return s;
    };
    lightPass((x, y) => (y < FB && !WIN.some(cx => inArch(x, y, cx, WYS, WA + 6, WR + 6, WYB + 5))) ? beam(x, y) : 0, R.moon[4], 0.5);
    // brighter pools where the beams land on the floor
    lightPass((x, y) => (y >= FLOOR && y < FB) ? beam(x, y) * 1.2 : 0, R.moon[4], 0.3);

    // ---------- 8. warm light: sconces, chandelier, candelabras ----------
    const warmGlow = (cx, cy, rad, str) => lightPass((x, y) => { const d = Math.hypot(x - cx, (y - cy) * 1.1) / rad; return d < 1 ? (1 - d) ** 1.4 * str : 0; }, R.gold[4], 0.3);
    for (const [x, y] of SCONCE) warmGlow(x, y, 20, 0.45);
    warmGlow(CH, CY - 8, 46, 0.45);
    // candelabra (breakable). lit=false draws a broken one
    const candelabra = (x, base, lit) => {
      sh(pb, [R.steel[0], R.steel[1], R.steel[2], R.gold[3]], m => { m.poly([[x - 7, base], [x + 7, base], [x + 2, base - 4], [x - 2, base - 4]], WHITE); m.rect(x - 1, base - 34, 2, 31); m.ell(x, base - 18, 2, 2, WHITE); }, { lx: -1, ly: -0.3 });
      if (lit) {
        sh(pb, [R.steel[1], R.gold[2], R.gold[3]], m => { m.rect(x - 8, base - 36, 17, 2); m.rect(x - 8, base - 39, 2, 4); m.rect(x + 7, base - 39, 2, 4); m.rect(x - 2, base - 41, 4, 4); });
        for (const [dx, hh] of [[-7, 7], [0, 10], [7, 6]]) {
          const top = base - (dx === 0 ? 41 : 39) - hh;
          pb.rect(x + dx - 1, top, 2, hh, R.bone[3]); pb.px(x + dx - 1, top, R.bone[4]); pb.px(x + dx, top + 2, R.bone[2]);
          FLAMES.push([x + dx, top - 2, 1]);
        }
        warmGlow(x, base - 48, 30, 0.7);
      } else {
        pb.rect(x - 6, base - 37, 9, 2, R.steel[1]); pb.px(x + 3, base - 38, R.steel[2]); pb.line(x - 6, base - 37, x - 9, base - 41, R.steel[1]);
      }
    };
    candelabra(64, 206, true);
    candelabra(350, 206, true);
    candelabra(122, 206, false);

    // ---------- 9. gargoyle swooping in (midground: less contrast than the fighters) ----------
    const mid = new PB(w, h);
    const GX = 394, GY = 100;
    const gR = [R.stone[2], R.stone[3], R.stone[4], R.stone[5], R.stone[6]];
    sh(mid, gR, m => { m.poly([[GX - 3, GY - 4], [GX - 14, GY - 20], [GX - 22, GY - 18], [GX - 26, GY - 24], [GX - 32, GY - 14], [GX - 28, GY - 12], [GX - 34, GY - 4], [GX - 22, GY - 4], [GX - 12, GY + 2]], WHITE); });
    for (const [a, b] of [[[GX - 14, GY - 20], [GX - 20, GY - 5]], [[GX - 26, GY - 24], [GX - 26, GY - 5]]]) mid.line(a[0], a[1], b[0], b[1], R.stone[1]);
    sh(mid, gR, m => { m.poly([[GX + 4, GY - 5], [GX + 14, GY - 22], [GX + 22, GY - 19], [GX + 28, GY - 26], [GX + 33, GY - 15], [GX + 30, GY - 12], [GX + 36, GY - 5], [GX + 24, GY - 3], [GX + 12, GY + 2]], WHITE); });
    for (const [a, b] of [[[GX + 14, GY - 22], [GX + 20, GY - 4]], [[GX + 28, GY - 26], [GX + 28, GY - 4]]]) mid.line(a[0], a[1], b[0], b[1], R.stone[1]);
    sh(mid, gR, m => { m.ell(GX + 1, GY + 1, 8, 7, WHITE); limb(m, GX + 6, GY + 6, GX + 14, GY + 12, 2, 1); limb(m, GX + 14, GY + 12, GX + 18, GY + 9, 1); limb(m, GX - 4, GY + 6, GX - 6, GY + 13, 2, 1.5); limb(m, GX + 3, GY + 7, GX + 3, GY + 14, 2, 1.5); });
    sh(mid, gR, m => { m.ell(GX - 7, GY - 2, 5, 5, WHITE); m.poly([[GX - 13, GY - 1], [GX - 17, GY + 2], [GX - 10, GY + 3]], WHITE); m.poly([[GX - 9, GY - 6], [GX - 12, GY - 13], [GX - 6, GY - 7]], WHITE); m.poly([[GX - 5, GY - 6], [GX - 3, GY - 13], [GX - 2, GY - 6]], WHITE); });
    for (const [cx, cy] of [[GX - 7, GY + 13], [GX + 2, GY + 14]]) { mid.px(cx - 1, cy + 1, R.bone[3]); mid.px(cx + 1, cy + 1, R.bone[3]); }
    mid.px(GX - 15, GY + 2, R.bone[4]); mid.px(GX - 13, GY + 2, R.bone[4]);
    mid.rim(c => mix(c, R.moon[4], 0.45), -1, -1);
    pb.draw(mid.outline(c => mix(hex32(c), R.night[0], 0.6)));
    pb.px(GX - 10, GY - 3, R.eye[0]); pb.px(GX - 8, GY - 3, R.eye[0]); pb.px(GX - 10, GY - 4, R.eye[1]);

    // ---------- 10. the fighters ----------
    const act = new PB(w, h);
    // contact + cast shadows on the carpet (moon from the upper left casts them to the right)
    const shadow = (cx, rx, len) => { for (let y = 214; y <= 219; y++) for (let x = cx - rx; x <= cx + rx + len; x++) { const d = Math.abs(y - 216.5) / 3 + Math.max(0, (Math.abs(x - cx - len / 2) - (rx + len / 2) + 6)) / 6; if (d < 1 && pb.get(x, y)) pb.px(x, y, d < 0.6 ? R.blood[0] : (x + y) & 1 ? R.blood[1] : R.blood[0]); } };
    shadow(186, 14, 16); shadow(306, 16, 18);
    // ===== HERO: crimson-hooded hunter, lunging with a chain-blade (faces right) =====
    const BLD = [R.blood[1], R.blood[2], R.blood[3], R.blood[4], R.blood[5]];
    const COAT = [R.coat[0], R.coat[1], R.coat[2], R.coat[3], R.mlit[1]];
    const LEA = [R.leath[0], R.leath[1], R.leath[2], R.leath[3]];
    // cloak flowing back
    sh(act, BLD, m => m.poly([[188, 168], [182, 167], [172, 170], [160, 173], [148, 176], [140, 182], [146, 184], [138, 191], [147, 193], [142, 201], [153, 199], [151, 207], [161, 203], [167, 208], [172, 200], [180, 196], [186, 184]], WHITE));
    for (const [x, y] of [[146, 184], [147, 193], [153, 199], [161, 203]]) { act.px(x, y - 1, R.blood[0]); act.px(x + 1, y - 2, R.blood[0]); }
    act.line(176, 172, 158, 186, R.blood[2]); act.line(180, 176, 166, 196, R.blood[2]); act.line(170, 172, 150, 180, R.blood[2]);
    // back arm swung back
    sh(act, COAT, m => { limb(m, 184, 175, 176, 183, 2.5, 2); limb(m, 176, 183, 170, 181, 2); });
    sh(act, [R.leath[1], R.leath[2], R.leath[3]], m => m.disc(169, 180, 2.2, WHITE));
    // back leg extended
    sh(act, COAT, m => { limb(m, 183, 194, 174, 203, 3.2, 2.6); limb(m, 174, 203, 168, 211, 2.6, 2.2); });
    sh(act, LEA, m => m.poly([[163, 209], [171, 209], [172, 216], [159, 216], [160, 213]], WHITE));
    // coat body + tails
    sh(act, COAT, m => { m.poly([[179, 172], [192, 170], [197, 182], [195, 195], [178, 197], [176, 186]], WHITE); m.poly([[178, 192], [195, 193], [196, 201], [186, 203], [168, 206], [172, 199]], WHITE); });
    act.line(186, 196, 174, 204, R.coat[0]); act.line(190, 197, 184, 202, R.coat[0]);
    // belt, bandolier with studs, buckle
    act.rect(177, 190, 19, 2, R.leath[2]); act.rect(177, 192, 19, 1, R.leath[0]); act.rect(185, 189, 3, 4, R.gold[4]); act.px(185, 189, R.gold[6]);
    act.line(193, 172, 180, 189, R.leath[2]); act.line(194, 172, 181, 189, R.leath[1]);
    for (let i = 0; i < 4; i++) act.px(191 - i * 3, 175 + i * 4, R.gold[5]);
    // front leg, bent
    sh(act, COAT, m => { limb(m, 190, 194, 199, 202, 3.4, 2.8); limb(m, 199, 202, 201, 211, 2.6, 2.2); });
    sh(act, LEA, m => m.poly([[197, 209], [204, 209], [209, 213], [209, 216], [196, 216]], WHITE));
    act.rect(196, 209, 9, 1, R.leath[3]); act.px(208, 214, R.steel[4]);
    // capelet over the shoulders
    sh(act, BLD, m => m.poly([[180, 168], [196, 167], [201, 173], [194, 178], [184, 178], [178, 174]], WHITE));
    // hood with a shadowed face; one eye catches the light
    sh(act, BLD, m => { m.poly([[186, 160], [189, 155], [195, 153], [200, 156], [203, 162], [201, 168], [195, 171], [187, 169]], WHITE); m.poly([[188, 157], [181, 155], [184, 163]], WHITE); });
    act.ell(199, 163, 3, 4, R.night[0]); act.rect(199, 166, 3, 2, R.skin[1]); act.px(201, 166, R.skin[2]); act.px(200, 167, R.skin[2]);
    act.px(200, 162, R.moon[5]); act.px(201, 162, R.moon[4]);
    act.line(190, 156, 195, 154, R.blood[5]);
    // front arm thrust forward
    sh(act, COAT, m => { limb(m, 193, 173, 202, 176, 2.8, 2.4); limb(m, 202, 176, 209, 175, 2.2); });
    act.rect(205, 173, 2, 5, R.blood[4]);
    sh(act, LEA, m => m.ell(211, 175, 2.6, 2.4, WHITE));
    // chain-blade hilt
    act.rect(213, 170, 2, 10, R.steel[3]); act.px(213, 170, R.steel[5]); act.px(213, 179, R.gold[4]); act.px(214, 170, R.gold[4]);

    // ===== BONE WARDEN: armoured skeleton knight (faces left), reeling from the hit =====
    const ST = [R.steel[0], R.steel[1], R.steel[2], R.steel[3], R.steel[4]];
    const STD = [R.night[1], R.steel[0], R.steel[1], R.steel[2], R.steel[3]];
    sh(act, [R.stone[0], R.stone[1], R.stone[2], R.stone[3], R.stone[4]], m => m.poly([[310, 166], [322, 165], [331, 180], [334, 200], [328, 197], [324, 208], [318, 199], [312, 207], [306, 190]], WHITE));
    act.line(318, 172, 324, 196, R.stone[1]); act.line(314, 176, 316, 200, R.stone[1]);
    // greatsword raised overhead (back arm)
    sh(act, ST, m => { limb(m, 314, 168, 322, 158, 3, 2.6); limb(m, 322, 158, 321, 148, 2.4); });
    sh(act, [R.steel[2], R.steel[3], R.steel[4], R.steel[5], R.bone[4]], m => m.poly([[318, 143], [323, 144], [339, 107], [337, 103], [334, 106]], WHITE), { lx: -0.9, ly: -0.3 });
    act.line(320, 140, 335, 107, R.steel[5]);
    for (let i = 0; i < 4; i++) act.px(326 + i * 3, 128 - i * 6, R.blood[5]);
    act.line(314, 143, 327, 147, R.gold[3]); act.line(314, 144, 327, 148, R.gold[1]);
    act.rect(319, 147, 3, 5, R.leath[1]); act.disc(320, 153, 1.6, R.gold[4]);
    sh(act, ST, m => m.disc(321, 147, 2.6, WHITE));
    // legs in greaves, bony shins showing
    sh(act, STD, m => { limb(m, 312, 192, 316, 204, 3.6, 3); limb(m, 316, 204, 317, 212, 2.6); m.poly([[311, 211], [321, 211], [323, 216], [309, 216]], WHITE); });
    sh(act, STD, m => { limb(m, 300, 192, 295, 203, 3.8, 3.2); m.poly([[286, 211], [297, 211], [298, 216], [283, 216]], WHITE); });
    act.rect(293, 204, 2, 7, R.bone[3]); act.rect(295, 204, 1, 7, R.bone[1]); act.px(293, 207, R.bone[1]);
    sh(act, [R.steel[2], R.steel[3], R.steel[4], R.steel[5]], m => { m.disc(295, 203, 3, WHITE); m.disc(316, 204, 2.6, WHITE); });
    // fauld + breastplate with a broken side showing ribs
    sh(act, STD, m => m.poly([[295, 185], [317, 184], [320, 195], [293, 196]], WHITE));
    for (const y of [188, 191]) act.line(294, y, 318, y - 1, R.steel[0]);
    sh(act, ST, m => m.poly([[296, 167], [315, 165], [318, 176], [316, 186], [297, 187], [294, 177]], WHITE));
    act.ell(305, 178, 4, 5, R.night[0]);
    for (const y of [175, 177, 179, 181]) { act.line(302, y, 308, y - 1, R.bone[3]); act.px(302, y, R.bone[4]); }
    act.line(305, 168, 305, 172, R.steel[5]);
    // pauldrons with spikes
    sh(act, ST, m => { m.ell(316, 167, 6, 4, WHITE); m.poly([[318, 164], [324, 158], [320, 166]], WHITE); });
    // helmet with an open visor: skull face, ember-red eye
    sh(act, ST, m => m.poly([[298, 147], [304, 144], [311, 146], [313, 152], [312, 160], [300, 161], [297, 156]], WHITE));
    act.ell(301, 155, 5, 5.5, R.night[0]);
    sh(act, [R.bone[1], R.bone[2], R.bone[3], R.bone[4]], m => { m.ell(300.5, 154.5, 4, 4, WHITE); m.rect(298, 157, 5, 3); });
    act.rect(297, 153, 2, 2, R.night[0]); act.rect(301, 153, 2, 2, R.night[0]); act.px(297, 153, R.eye[0]); act.px(301, 153, R.eye[0]); act.px(298, 154, R.eye[1]);
    act.px(299, 156, R.night[0]); for (let x = 297; x <= 302; x++) act.px(x, 159, x & 1 ? R.bone[4] : R.night[0]);
    act.line(304, 145, 311, 147, R.steel[5]);
    // plume
    sh(act, BLD, m => m.poly([[305, 145], [310, 140], [318, 139], [328, 142], [335, 150], [327, 148], [331, 154], [321, 148], [312, 147]], WHITE));
    // front pauldron + kite shield with a bone-wing sigil (our own)
    sh(act, ST, m => { m.ell(299, 168, 7, 5, WHITE); m.poly([[295, 165], [290, 159], [298, 164]], WHITE); });
    const shieldPts = [[280, 165], [294, 162], [297, 177], [294, 190], [288, 201], [282, 191], [279, 177]];
    const sm = sh(act, [R.steel[1], R.steel[2], R.steel[3], R.steel[4]], m => m.poly(shieldPts, WHITE));
    { const ed = []; const [x0, y0, x1, y1] = bb; for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) if (sm.get(x, y) && (!sm.get(x - 1, y) || !sm.get(x + 1, y) || !sm.get(x, y - 1) || !sm.get(x, y + 1))) ed.push([x, y]); for (const [x, y] of ed) act.px(x, y, (x < 289 && y < 185) || y < 166 ? R.gold[5] : R.gold[2]); }
    act.line(287, 170, 289, 194, R.steel[1]);
    act.line(282, 176, 286, 180, R.blood[4]); act.line(281, 174, 285, 178, R.blood[5]); act.line(294, 176, 290, 180, R.blood[4]); act.line(295, 174, 291, 178, R.blood[3]);
    act.disc(288, 181, 2, R.bone[3]); act.px(287, 181, R.night[0]); act.px(289, 181, R.night[0]);
    // rim light: cool moon from the upper left, warm hit-flash on the hero's front
    act.rim(c => mix(c, R.moon[5], 0.5), -1, -1);
    act.rim(c => mix(c, R.gold[5], 0.35), 1, 0, v => true);
    pb.draw(act.outline(c => mix(hex32(c), R.night[0], 0.72)));

    // ---------- 11. VFX: smear arc, chain-blade, hit spark, numbers, item drop ----------
    const P0 = [215, 172], P1 = [240, 112], P2 = [294, 165];
    const q = (t, a = P0, b = P1, c = P2) => [(1 - t) * (1 - t) * a[0] + 2 * (1 - t) * t * b[0] + t * t * c[0], (1 - t) * (1 - t) * a[1] + 2 * (1 - t) * t * b[1] + t * t * c[1]];
    const P1o = [232, 90];
    for (let i = 0; i <= 500; i++) {
      const t = 0.1 + 0.88 * i / 500; const A = q(t), B = q(t, [P0[0] - 2, P0[1] - 4], P1o, [P2[0] + 1, P2[1] - 8]);
      const thick = Math.sin(Math.PI * Math.min(1, (t - 0.1) / 0.9)) ** 0.6;
      const L = Math.ceil(Math.hypot(B[0] - A[0], B[1] - A[1]));
      for (let k = 0; k <= L; k++) {
        const u = k / Math.max(1, L); const x = Math.round(A[0] + (B[0] - A[0]) * u), y = Math.round(A[1] + (B[1] - A[1]) * u);
        if (u > thick) continue;
        const uu = u / Math.max(0.01, thick), fade = (t - 0.1) / 0.45;
        if (fade < 1 && bay(x, y) > fade) continue;
        pb.px(x, y, uu > 0.86 ? R.gold[6] : uu > 0.62 ? R.gold[5] : uu > 0.36 ? R.gold[4] : ((x + y) & 1 ? R.gold[3] : R.blood[4]));
      }
    }
    // the chain-blade: hooked blade segments joined by links, own layer with a dark outline
    const cb = new PB(w, h), NSEG = 10;
    for (let i = 0; i < NSEG; i++) {
      const t0 = 0.02 + i / NSEG * 0.98, t1 = Math.min(1, t0 + 0.72 / NSEG);
      const A = q(t0), B = q(t1); const ang = Math.atan2(B[1] - A[1], B[0] - A[0]); const nx = -Math.sin(ang), ny = Math.cos(ang);
      const last = i === NSEG - 1, len = Math.hypot(B[0] - A[0], B[1] - A[1]) * (last ? 1.7 : 1.05);
      const Bx = A[0] + Math.cos(ang) * len, By = A[1] + Math.sin(ang) * len, wd = last ? 4 : 3;
      // outer (cutting) edge faces away from the arc centre: -n side
      cb.poly([[A[0] + nx * 1.2, A[1] + ny * 1.2], [A[0] - nx * wd, A[1] - ny * wd], [Bx, By]], R.steel[4]);
      cb.line(A[0] - nx * wd, A[1] - ny * wd, Bx, By, R.steel[5]);
      cb.line(A[0] - nx * (wd - 1), A[1] - ny * (wd - 1), Bx, By, R.steel[4]);
      cb.line(A[0] + nx, A[1] + ny, Bx - Math.cos(ang), By - Math.sin(ang), R.steel[2]);
      const L2 = q(Math.min(1, t1 + 0.014)); cb.rect(L2[0] - 1, L2[1] - 1, 2, 2, R.steel[3]); cb.px(L2[0] - 1, L2[1] - 1, R.steel[5]);
    }
    pb.draw(cb.outline(R.night[0]));
    // hit spark on the pauldron (keeps the skull readable)
    const HX = 295, HY = 166;
    pb.glowD(HX, HY, 8, [R.gold[5], R.gold[6]], 0.45);
    for (let i = 0; i < 10; i++) { const a = i / 10 * Math.PI * 2 + 0.31, L = i % 2 ? 6 : 12; if (Math.cos(a) < -0.6 && Math.sin(a) < 0) continue; for (let k = 2; k < L; k++) pb.px(HX + Math.cos(a) * k, HY + Math.sin(a) * k, k < L * 0.55 ? R.gold[6] : R.gold[4]); }
    pb.disc(HX, HY, 2.8, R.gold[6]); pb.disc(HX, HY, 1.4, WHITE);
    for (let i = 0; i < 16; i++) { const a = -0.9 + r() * 2.4, d = 9 + r() * 15; const x = HX + Math.cos(a) * d, y = HY + Math.sin(a) * d; pb.px(x, y, r() < 0.5 ? R.gold[5] : R.gold[6]); if (r() < 0.4) pb.px(x + 1, y + 1, R.gold[3]); }
    // bone shards knocked loose
    for (const [x, y] of [[314, 160], [320, 172], [311, 182]]) { pb.rect(x, y, 2, 1, R.bone[4]); pb.px(x + 1, y + 1, R.bone[2]); }
    // damage number (two-tone, outlined)
    const DX = 279, DY = 124;
    otext(pb, '37', DX, DY, R.gold[6], R.blood[0], 2);
    for (let x = DX; x < DX + ptextW('37', 2); x++) for (let y = DY + 5; y < DY + 10; y++) if (pb.get(x, y) === c32(R.gold[6])) pb.px(x, y, R.gold[4]);
    // the broken candle: puff, wax shards, a candle tumbling, and the dropped heart-gem
    { const puff = new PB(w, h);
      sh(puff, [R.stone[4], R.stone[5], R.stone[6], R.stone[7]], m => { for (const [x, y, rr] of [[121, 166, 5], [115, 162, 3.6], [127, 160, 4], [122, 156, 3], [131, 154, 2], [112, 155, 1.8]]) m.disc(x, y, rr, WHITE); });
      pb.draw(puff.outline(R.stone[1]));
      pb.disc(121, 169, 2, R.gold[5]); pb.px(121, 169, R.gold[6]); pb.px(120, 171, R.blood[5]);
      for (let i = 0; i < 8; i++) { const a = -Math.PI * (0.1 + 0.8 * i / 7), d = 8 + (i % 3) * 3; pb.px(121 + Math.cos(a) * d, 168 + Math.sin(a) * d, i & 1 ? R.gold[5] : R.blood[5]); } }
    for (const [x, y] of [[110, 166], [134, 160], [130, 172], [112, 176], [139, 168]]) { pb.rect(x, y, 2, 2, R.bone[3]); pb.px(x, y, R.bone[4]); }
    pb.line(133, 180, 137, 185, R.bone[3]); pb.line(134, 180, 138, 185, R.bone[4]); pb.px(132, 179, R.gold[5]);
    const IX = 121, IY = 192;
    pb.glowD(IX, IY + 1, 10, [R.blood[2], R.blood[3]], 0.3);
    for (let y = IY - 13; y < IY - 5; y += 2) pb.px(IX, y, R.blood[5]);
    pb.disc(IX - 2.5, IY - 1, 3, R.blood[1]); pb.disc(IX + 2.5, IY - 1, 3, R.blood[1]); pb.poly([[IX - 6, IY], [IX + 6, IY], [IX, IY + 7]], R.blood[1]);
    pb.disc(IX - 2.5, IY - 1, 2.2, R.blood[4]); pb.disc(IX + 2.5, IY - 1, 2.2, R.blood[4]); pb.poly([[IX - 5, IY - 0.5], [IX + 5, IY - 0.5], [IX, IY + 5.5]], R.blood[4]);
    pb.poly([[IX, IY - 1], [IX + 5, IY - 0.5], [IX, IY + 5.5]], R.blood[3]); pb.px(IX - 3, IY - 2, R.blood[6]); pb.px(IX - 2, IY - 3, WHITE);
    for (const [x, y] of [[IX + 7, IY - 7], [IX - 8, IY + 3]]) { pb.px(x, y, WHITE); pb.px(x - 1, y, R.gold[5]); pb.px(x + 1, y, R.gold[5]); pb.px(x, y - 1, R.gold[5]); pb.px(x, y + 1, R.gold[5]); }

    // ---------- 12. flames (drawn last in the scene so they stay bright) + motes ----------
    for (const [x, y] of FLAMES.concat(SCONCE.map(([a, b]) => [a, b, 1]))) {
      pb.px(x - 1, y + 1, R.gold[3]); pb.px(x, y + 1, R.gold[4]); pb.px(x - 1, y, R.gold[4]); pb.px(x, y, R.gold[5]); pb.px(x, y - 1, R.gold[5]); pb.px(x - 1, y - 1, R.gold[6]); pb.px(x - 1, y - 2, R.gold[5]); pb.px(x, y + 2, R.blood[5]);
    }
    for (let i = 0; i < 110; i++) { const x = r() * w | 0, y = 40 + r() * 170 | 0; if (beam(x, y) > 0.1 && !act.get(x, y)) pb.px(x, y, r() < 0.3 ? R.moon[5] : R.moon[4]); }
    for (let i = 0; i < 18; i++) { const x = 40 + r() * 330, y = 120 + r() * 80; if (!act.get(x | 0, y | 0)) pb.px(x, y, R.gold[5]); }

    // ---------- 13. foreground framing (darkest plane, partly out of frame) ----------
    // a near column, left edge
    sh(pb, [R.night[0], R.night[1], R.stone[0], R.stone[1], R.stone[2]], m => { m.rect(0, 0, 26, h); m.rect(0, 36, 31, 9); m.rect(0, 30, 29, 6); }, { lx: 1, ly: 0, max: 30 });
    for (let y = 0; y < h; y++) { if (y < 30 || y > 44) pb.px(26, y, R.mlit[1]); if ((y & 1) === 0 && (y < 30 || y > 44)) pb.px(25, y, R.mlit[0]); }
    for (let x = 0; x < 31; x++) { pb.px(x, 30, R.mlit[1]); pb.px(x, 36, R.mlit[0]); }
    for (const fx of [8, 16, 22]) for (let y = 46; y < h; y++) if (y % 9) pb.px(fx, y, R.night[0]);
    // ivy creeping down the near column
    for (let i = 0; i < 46; i++) { const y = 46 + i * 2.6 + r() * 2, x = 21 + Math.sin(i * 0.7) * 4; pb.px(x, y, R.glassG[0]); if (i % 3 === 0) { pb.px(x + 1, y, R.glassG[1]); pb.px(x + 1, y - 1, R.glassG[0]); pb.px(x + 2, y, R.night[0]); } }
    // a foreground balustrade across the bottom (darkest plane)
    const BR = 246;
    for (let x = 18; x < w; x++) {
      pb.px(x, BR, R.mlit[1]); pb.px(x, BR + 1, R.mlit[0]); for (let y = BR + 2; y < BR + 6; y++) pb.px(x, y, y === BR + 5 ? R.night[0] : R.night[1]);
      pb.px(x, BR + 6, R.stone[0]);
    }
    for (let bx = 30; bx < w; bx += 15) {
      for (let y = BR + 7; y < h; y++) {
        const k = y - BR - 7, prof = k < 2 ? 3 : k < 5 ? 2 : k < 11 ? 2 + Math.round(Math.sin((k - 5) / 6 * Math.PI) * 2.4) : 3;
        for (let x = bx - prof; x <= bx + prof; x++) pb.px(x, y, x === bx - prof ? R.mlit[0] : x < bx - prof + 2 ? R.stone[0] : R.night[0]);
      }
    }
    // corner vignette
    lightPass((x, y) => { const d = Math.hypot((x - 240) / 240, (y - 135) / 160); return d > 0.85 ? (d - 0.85) * 1.6 : 0; }, R.night[0], 0.55);

    // ---------- 14. HUD (ornate gothic frame, gold filigree) ----------
    // medallion with the hunter's portrait
    const MX = 26, MY = 25;
    pb.disc(MX, MY, 17, R.night[0]); pb.disc(MX, MY, 16, R.gold[1]); pb.disc(MX, MY, 15, R.gold[3]);
    for (let a = 0; a < 360; a += 4) { const rad = a * Math.PI / 180; if (Math.cos(rad + 0.8) < -0.3) pb.px(MX + Math.cos(rad) * 14.5, MY + Math.sin(rad) * 14.5, R.gold[5]); }
    pb.disc(MX, MY, 12.5, R.gold[1]); pb.disc(MX, MY, 12, R.stone[1]);
    pb.vgrad(MX - 11, MY - 11, 22, 22, [R.stone[3], R.stone[1]]); for (let y = MY - 13; y <= MY + 13; y++) for (let x = MX - 13; x <= MX + 13; x++) { const d = Math.hypot(x + 0.5 - MX, y + 0.5 - MY); if (d > 12 && d < 13.2) pb.px(x, y, R.gold[1]); }
    for (let y = MY - 13; y <= MY + 13; y++) for (let x = MX - 13; x <= MX + 13; x++) { const d = Math.hypot(x + 0.5 - MX, y + 0.5 - MY); if (d >= 12 && d < 12.5) pb.px(x, y, R.gold[1]); }
    sh(pb, BLD, m => { m.poly([[MX - 8, MY + 11], [MX - 7, MY - 2], [MX - 2, MY - 9], [MX + 4, MY - 8], [MX + 8, MY - 1], [MX + 9, MY + 11]], WHITE); });
    pb.ell(MX + 3, MY + 1, 4, 5, R.night[0]); pb.rect(MX + 3, MY + 4, 4, 2, R.skin[1]); pb.px(MX + 5, MY - 1, R.moon[5]); pb.px(MX + 6, MY - 1, R.moon[4]);
    for (let y = MY - 12; y <= MY + 12; y++) for (let x = MX - 12; x <= MX + 12; x++) { const d = Math.hypot(x + 0.5 - MX, y + 0.5 - MY); if (d > 11.6 && d < 12.6) pb.px(x, y, R.gold[2]); }
    for (const [dx, dy] of [[0, -17], [0, 17], [-17, 0]]) { pb.poly([[MX + dx - 2, MY + dy], [MX + dx, MY + dy - 3 * Math.sign(dy || 0) - (dx ? 0 : 0)], [MX + dx + 2, MY + dy]], R.gold[4]); pb.px(MX + dx, MY + dy, R.gold[6]); }
    // plate behind the bars
    const PX0 = 40, PX1 = 154, PY0 = 13, PY1 = 37;
    pb.poly([[PX0, PY0], [PX1, PY0], [PX1 + 6, (PY0 + PY1) / 2], [PX1, PY1], [PX0, PY1]], R.night[0]);
    pb.poly([[PX0, PY0 + 1], [PX1 - 1, PY0 + 1], [PX1 + 4, (PY0 + PY1) / 2], [PX1 - 1, PY1 - 1], [PX0, PY1 - 1]], R.stone[0]);
    for (let x = PX0; x < PX1; x++) { pb.px(x, PY0, R.gold[3]); pb.px(x, PY1, R.gold[2]); if (x % 8 === 0) { pb.px(x, PY0 - 1, R.gold[4]); pb.px(x, PY1 + 1, R.gold[2]); } }
    pb.line(PX1, PY0, PX1 + 6, (PY0 + PY1) / 2, R.gold[4]); pb.line(PX1 + 6, (PY0 + PY1) / 2, PX1, PY1, R.gold[2]); pb.px(PX1 + 7, (PY0 + PY1) / 2, R.gold[6]);
    // HP bar
    const bar = (x, y, wd, hh, frac, ramp, back) => {
      pb.rect(x - 1, y - 1, wd + 2, hh + 2, R.gold[1]); pb.rect(x, y, wd, hh, back);
      const fw = Math.round(wd * frac); pb.rect(x, y, fw, hh, ramp[1]); pb.rect(x, y, fw, 1, ramp[2]); pb.rect(x, y + hh - 1, fw, 1, ramp[0]);
      pb.px(x + fw - 1, y, ramp[3]);
      for (let i = 10; i < fw; i += 10) pb.rect(x + i, y + 1, 1, hh - 2, ramp[0]);
    };
    ptext(pb, 'HP', 44, 17, R.gold[5], 1, R.night[0]);
    bar(56, 16, 92, 7, 0.78, [R.blood[2], R.blood[4], R.blood[5], R.blood[6]], R.blood[0]);
    ptext(pb, '312', 132, 17, R.bone[4], 1, R.night[0]);
    ptext(pb, 'MP', 44, 27, R.gold[5], 1, R.night[0]);
    bar(56, 27, 70, 5, 0.6, [R.moon[1], R.moon[3], R.moon[4], R.moon[5]], R.moon[0]);
    ptext(pb, '58', 132, 27, R.moon[4], 1, R.night[0]);
    // level + EXP
    otext(pb, 'LV 14', 44, 42, R.gold[5], R.night[0]);
    pb.rect(66, 43, 82, 4, R.night[0]); pb.rect(67, 44, 80, 2, R.stone[1]); pb.rect(67, 44, 52, 2, R.gold[4]); pb.rect(67, 44, 52, 1, R.gold[5]);
    otext(pb, 'EXP', 150, 42, R.gold[3], R.night[0]);
    // sub-weapon slot: gothic arch frame with a crescent dagger, hearts counter
    const SX = 178, SYS = 22;
    for (let y = 6; y < 42; y++) for (let x = SX - 14; x <= SX + 14; x++) {
      if (inArch(x, y, SX, SYS, 13, 20, 40)) pb.px(x, y, R.night[0]);
      if (inArch(x, y, SX, SYS, 12, 19, 39)) pb.px(x, y, x < SX ? R.gold[4] : R.gold[2]);
      if (inArch(x, y, SX, SYS, 10, 17, 37)) pb.px(x, y, R.gold[1]);
      if (inArch(x, y, SX, SYS, 9, 16, 36)) pb.px(x, y, y < 24 ? R.stone[2] : R.stone[1]);
    }
    for (let a = -1.1; a <= 1.3; a += 0.02) { const x = SX + 1 + Math.cos(a + Math.PI) * 6, y = 25 + Math.sin(a + Math.PI) * 9; pb.px(x, y, R.steel[5]); pb.px(x + 1, y, R.steel[3]); pb.px(x + 2, y, R.steel[2]); }
    pb.rect(SX + 1, 31, 4, 1, R.gold[4]); pb.rect(SX + 2, 32, 2, 3, R.leath[2]); pb.px(SX + 2, 35, R.gold[5]);
    pb.px(SX - 5, 16, R.moon[5]);
    // hearts
    const hx = 196, hy = 27;
    pb.poly([[hx - 4, hy - 4], [hx + 30, hy - 4], [hx + 35, hy + 2], [hx + 30, hy + 9], [hx - 4, hy + 9]], R.night[0]); pb.poly([[hx - 4, hy - 3], [hx + 29, hy - 3], [hx + 33, hy + 2], [hx + 29, hy + 8], [hx - 4, hy + 8]], R.stone[0]);
    for (let x = hx - 4; x < hx + 30; x++) { pb.px(x, hy - 4, R.gold[3]); pb.px(x, hy + 9, R.gold[2]); } pb.line(hx + 30, hy - 4, hx + 35, hy + 2, R.gold[4]); pb.line(hx + 35, hy + 2, hx + 30, hy + 9, R.gold[2]);
    pb.disc(hx + 2.5, hy + 1, 2, R.blood[4]); pb.disc(hx + 5.5, hy + 1, 2, R.blood[4]); pb.poly([[hx, hy + 1.5], [hx + 8, hy + 1.5], [hx + 4, hy + 6]], R.blood[4]); pb.px(hx + 2, hy, R.blood[6]);
    otext(pb, 'x32', hx + 11, hy, R.bone[4], R.night[0]);
    // map corner: explored rooms
    const MAPX = 398, MAPY = 8, MW = 74, MH = 46;
    pb.rect(MAPX - 2, MAPY - 2, MW + 4, MH + 4, R.night[0]); pb.rect(MAPX - 1, MAPY - 1, MW + 2, MH + 2, R.gold[3]); pb.rect(MAPX, MAPY, MW, MH, R.gold[1]);
    pb.rect(MAPX + 1, MAPY + 1, MW - 2, MH - 2, R.night[0]); pb.dith(MAPX + 1, MAPY + 1, MW - 2, MH - 2, R.night[0], R.night[1], 0.5);
    for (const [cx, cy] of [[MAPX - 1, MAPY - 1], [MAPX + MW, MAPY - 1], [MAPX - 1, MAPY + MH], [MAPX + MW, MAPY + MH]]) { pb.rect(cx - 1, cy - 1, 3, 3, R.gold[4]); pb.px(cx, cy, R.gold[6]); }
    const MAP = [
      '...ee.....',
      '..eeeeG...',
      'eeee.e....',
      '.e.eeHee..',
      '.S..e..ee.',
      '.eeeee..o.',
      '.....e.oo.',
      '..........',
    ];
    const CW = 7, CHh = 5, ox = MAPX + 2, oy = MAPY + 3;
    for (let j = 0; j < MAP.length; j++) for (let i = 0; i < MAP[j].length; i++) {
      const c = MAP[j][i]; if (c === '.') continue;
      const x = ox + i * CW, y = oy + j * CHh;
      const fill = c === 'H' ? R.blood[4] : c === 'S' ? R.blood[2] : c === 'G' ? R.gold[3] : c === 'o' ? R.stone[1] : R.moon[1];
      const edgec = c === 'o' ? R.stone[3] : c === 'H' ? R.blood[6] : R.moon[3];
      pb.rect(x, y, CW, CHh, edgec); pb.rect(x + 1, y + 1, CW - 2, CHh - 2, fill);
      // doors to neighbours
      if (i + 1 < MAP[j].length && MAP[j][i + 1] !== '.') pb.rect(x + CW - 1, y + 2, 2, 1, fill);
      if (j + 1 < MAP.length && MAP[j + 1][i] !== '.') pb.rect(x + 3, y + CHh - 1, 1, 2, fill);
    }
    { const x = ox + 5 * CW, y = oy + 3 * CHh; pb.rect(x + 3, y + 2, 1, 1, WHITE); }
    otext(pb, 'VESPER HALL', MAPX + MW / 2 - ptextW('VESPER HALL') / 2, MAPY + MH + 6, R.gold[5], R.night[0]);
    // gold counter, bottom left
    pb.disc(16, 255, 4, R.gold[2]); pb.disc(16, 255, 3, R.gold[4]); pb.px(15, 253, R.gold[6]); pb.rect(16, 253, 1, 4, R.gold[2]);
    otext(pb, '2140', 24, 253, R.gold[5], R.night[0]);

    pb.snap(PAL.concat([WHITE]));
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
