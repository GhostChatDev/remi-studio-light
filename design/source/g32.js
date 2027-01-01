// 32 Survival scavenger — hi-res 3/4 top-down pixel art, 640x360 base x3. Muted dusty warehouse; key light = a high window
// (top-right) throwing a warm shaft and a window-shaped patch on the floor; cool teal ambient in the shadows.
GENRES['32'] = {
  draw(ctx) {
    const w = 640, h = 360, r = RNG(3232);
    const R = {
      wall: ['#18191a', '#212322', '#2d2f2c', '#3b3c37', '#4c4c44', '#626054', '#7c786a'],
      paint: ['#3e5a58', '#557670', '#6e9086'],
      floor: ['#151617', '#1d1e1f', '#272726', '#33322e', '#403d37', '#4e4a41', '#625c50'],
      lit: ['#4a4034', '#6a5a44', '#8c7656', '#b09468', '#d2b47e', '#ecd09a', '#fff0c8'],
      rust: ['#24130e', '#401f14', '#5e321c', '#824a26', '#a86834', '#cc9050'],
      metal: ['#1a1d1e', '#282d2d', '#3c4441', '#555e58', '#737b70', '#9ca08e'],
      wood: ['#24180f', '#382617', '#523821', '#70502e', '#906a3e', '#b48c58'],
      light: ['#e8cf96', '#f8e6b8', '#fff8e4'],
      jacket: ['#122226', '#1a383c', '#245054', '#346c6a', '#4e8e86', '#7ab2a2'],
      beanie: ['#4e320e', '#7e5418', '#b07e26', '#dcac44', '#f4d27a'],
      pants: ['#191a24', '#272838', '#383a4e', '#4e5266'],
      pack: ['#241f12', '#3a321c', '#544a2a', '#72663c', '#948656'],
      roll: ['#3a1a16', '#5e2a20', '#84402c'],
      skin: ['#4e2e22', '#8c5a40', '#c48e6a', '#e8bc94'],
      hair: ['#1a110c', '#302016'],
      red: ['#5e221c', '#94382a', '#c45a3c'], blue: ['#223a54', '#3a5e7c', '#5a86a0'], yel: ['#7a6018', '#b89430', '#e0c25a'],
      can: ['#3a3e40', '#62686a', '#9a9e98', '#d4d6cc'],
      weed: ['#1e2a16', '#2e4220', '#46602c', '#6a8638'],
      paper: ['#7a7464', '#a8a08a', '#d0c8b0'],
      ui: ['#0a0c0c', '#121616', '#1c2222', '#2c3432', '#4a5450', '#8a948a', '#e4e8d8'],
      heart: ['#3e0e12', '#801c20', '#c8382e', '#f8785a'],
      hun: ['#5a320e', '#a8661e', '#e8a23c', '#f8d07a'],
      thi: ['#12304e', '#24609a', '#4ea2d8', '#a2daf6'],
      glass: ['#2a3a3a', '#9ab8b0', '#d8eee4'],
    };
    const PAL = Object.values(R).flat();
    const pb = new PB(w, h);
    const inB = (b, x, y) => x >= 0 && y >= 0 && x < b.w && y < b.h;
    const th = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    const inPoly = (pts, x, y) => { let ins = false; for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) { const [xi, yi] = pts[i], [xj, yj] = pts[j]; if ((yi > y) !== (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) ins = !ins; } return ins; };
    function seg(buf, x1, y1, x2, y2, w1, w2, col) {
      const a = Math.atan2(y2 - y1, x2 - x1), nx = -Math.sin(a), ny = Math.cos(a);
      buf.poly([[x1 + nx * w1 / 2, y1 + ny * w1 / 2], [x2 + nx * w2 / 2, y2 + ny * w2 / 2], [x2 - nx * w2 / 2, y2 - ny * w2 / 2], [x1 - nx * w1 / 2, y1 - ny * w1 / 2]], col);
    }
    // darken (or tint) pixels inside an ellipse with a dithered edge
    function shade(buf, cx, cy, rx, ry, col, t) {
      for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
        if (!inB(buf, x, y)) continue; const d = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2; if (d > 1) continue;
        const v = buf.d[y * buf.w + x]; if (!v) continue; if (th(x, y) > 1.6 * (1 - d) + 0.2) continue;
        buf.d[y * buf.w + x] = c32(mix(hex32(v), col, t));
      }
    }
    function shadeRect(buf, x0, y0, ww, hh, col, t, soft = 3) {
      for (let y = y0; y < y0 + hh; y++) for (let x = x0; x < x0 + ww; x++) {
        if (!inB(buf, x, y)) continue; const e = Math.min(x - x0, x0 + ww - 1 - x, y - y0, y0 + hh - 1 - y) / soft;
        if (th(x, y) > e + 0.15) continue; const v = buf.d[y * buf.w + x]; if (v) buf.d[y * buf.w + x] = c32(mix(hex32(v), col, t));
      }
    }
    function light(buf, cx, cy, rad, col, str, steps = 4, sy = 1, pw = 1.6) {
      for (let y = Math.floor(cy - rad * sy); y <= cy + rad * sy; y++) for (let x = Math.floor(cx - rad); x <= cx + rad; x++) {
        if (!inB(buf, x, y)) continue; const v = buf.d[y * buf.w + x]; if (!v) continue;
        const d = Math.hypot(x + 0.5 - cx, (y + 0.5 - cy) / sy) / rad; if (d >= 1) continue;
        const t = str * Math.pow(1 - d, pw) * steps, k = Math.floor(t + th(x, y) - 0.5);
        if (k <= 0) continue; buf.d[y * buf.w + x] = c32(mix(hex32(v), col, Math.min(1, k / steps) * 0.85));
      }
    }
    const WALL = 118; // where the back wall meets the floor

    // ---------- back wall ----------
    pb.vgrad(0, 0, w, WALL, [R.wall[1], R.wall[2], R.wall[3], R.wall[3]]);
    // concrete panels, stains and peeling paint
    for (let x = 0; x < w; x += 64) { pb.rect(x, 14, 1, WALL - 14, R.wall[1]); pb.rect(x + 1, 14, 1, WALL - 14, R.wall[4]); }
    pb.rect(0, 64, w, WALL - 70, R.paint[0]); pb.rect(0, 64, w, 2, R.paint[2]); pb.rect(0, 66, w, 1, R.paint[1]);
    for (let i = 0; i < 26; i++) { // peeled patches show the concrete again, flakes curl at their edges
      let x = r() * w, y = 66 + r() * 40; const n = 10 + r() * 30;
      for (let k = 0; k < n; k++) { pb.rect(x, y, 3 + r() * 4, 2 + r() * 3, R.wall[4]); x += (r() - 0.5) * 5; y += (r() - 0.5) * 3; if (y < 66) y = 67; if (y > WALL - 10) y = WALL - 10; }
      pb.px(x + 2, y - 1, R.paint[2]); pb.px(x - 2, y + 3, R.paint[2]);
    }
    for (let i = 0; i < 12; i++) { const x = r() * w | 0; for (let y = 20 + r() * 20 | 0; y < WALL - 4; y++) if (r() < 0.7) pb.px(x + (y % 9 === 0 ? 1 : 0), y, R.wall[2]); } // water streaks
    // ceiling beam and pipes
    pb.rect(0, 0, w, 14, R.wall[0]); pb.rect(0, 10, w, 4, R.metal[1]); pb.rect(0, 10, w, 1, R.metal[3]);
    for (let x = 12; x < w; x += 40) { pb.poly([[x, 10], [x + 20, 0], [x + 24, 0], [x + 4, 10]], R.metal[0]); }
    pb.rect(0, 18, w, 4, R.rust[2]); pb.rect(0, 18, w, 1, R.rust[4]); pb.rect(0, 21, w, 1, R.rust[0]);
    for (let x = 30; x < w; x += 90) { pb.rect(x, 16, 4, 8, R.metal[2]); pb.rect(x, 16, 4, 1, R.metal[4]); }
    pb.rect(588, 18, 5, WALL - 18, R.rust[2]); pb.rect(588, 18, 1, WALL - 18, R.rust[4]); pb.rect(586, 60, 9, 3, R.rust[3]);
    // skirting / wall base
    pb.rect(0, WALL - 6, w, 6, R.wall[1]); pb.rect(0, WALL - 6, w, 1, R.wall[4]); pb.rect(0, WALL - 1, w, 1, R.wall[0]);

    // roller shutter door (left), half open at the bottom: darkness beyond
    const sdx = 36, sdw = 136;
    pb.rect(sdx - 6, 26, sdw + 12, WALL - 26, R.metal[0]); pb.rect(sdx - 6, 26, sdw + 12, 8, R.metal[2]); pb.rect(sdx - 6, 26, sdw + 12, 1, R.metal[4]);
    for (let y = 34; y < 98; y += 4) { pb.rect(sdx, y, sdw, 3, R.metal[2]); pb.rect(sdx, y, sdw, 1, R.metal[3]); pb.rect(sdx, y + 3, sdw, 1, R.metal[1]); }
    for (let i = 0; i < 70; i++) pb.px(sdx + r() * sdw, 34 + r() * 64, R.rust[2 + (r() * 3 | 0)]);
    pb.rect(sdx, 98, sdw, WALL - 98, R.wall[0]); pb.rect(sdx + 10, 98, sdw - 30, 2, R.metal[1]);
    pb.rect(sdx + 60, 92, 16, 3, R.metal[4]); // handle
    // dent in the shutter
    pb.ell(sdx + 100, 70, 10, 6, R.metal[1]); pb.ell(sdx + 98, 68, 6, 3, R.metal[3]);

    // pillar (concrete column, front face)
    const plx = 206, plw = 30;
    pb.rect(plx, 0, plw, WALL + 22, R.wall[3]); pb.rect(plx, 0, 4, WALL + 22, R.wall[5]); pb.rect(plx + plw - 5, 0, 5, WALL + 22, R.wall[2]);
    pb.rect(plx - 3, WALL + 14, plw + 6, 8, R.wall[4]); pb.rect(plx - 3, WALL + 14, plw + 6, 1, R.wall[6]);
    pb.rect(plx + 6, 50, 18, 12, R.yel[1]); pb.rect(plx + 6, 50, 18, 1, R.yel[2]); for (let k = 0; k < 4; k++) pb.line(plx + 6 + k * 5, 61, plx + 10 + k * 5, 50, R.wall[0]); // hazard stripe
    ptext(pb, 'B3', plx + 9, 70, R.wall[1]);
    pb.line(plx + 8, 90, plx + 14, 104, R.wall[1]); pb.line(plx + 14, 104, plx + 12, 116, R.wall[1]); // crack
    // fuse box and a faded notice board
    pb.rect(270, 40, 26, 34, R.metal[1]); pb.rect(271, 41, 24, 32, R.metal[3]); pb.rect(271, 41, 24, 1, R.metal[4]); pb.rect(283, 41, 1, 32, R.metal[2]);
    pb.rect(292, 72, 2, 46, R.metal[0]);
    pb.rect(318, 46, 40, 28, R.wood[2]); pb.rect(319, 47, 38, 26, R.wood[3]);
    for (const [x, y, c] of [[322, 50, 1], [334, 52, 2], [344, 49, 1], [326, 62, 2]]) { pb.rect(x, y, 10, 9, R.paper[c]); pb.rect(x + 1, y + 2, 7, 1, R.paper[0]); pb.rect(x + 1, y + 4, 5, 1, R.paper[0]); }

    // ---------- floor ----------
    pb.vgrad(0, WALL, w, h - WALL, [R.floor[4], R.floor[4], R.floor[3], R.floor[3], R.floor[2]]);
    for (let y = WALL + 40; y < h; y += 56) { pb.rect(0, y, w, 1, R.floor[1]); pb.rect(0, y + 1, w, 1, R.floor[4]); }
    for (let x = -20; x < w + 200; x += 96) pb.line(x, WALL, x - 60, h, R.floor[1]);
    // stains, oil, dust
    for (let i = 0; i < 16; i++) { const x = r() * w, y = WALL + 10 + r() * 230, rx = 8 + r() * 26; shade(pb, x, y, rx, rx * 0.4, R.floor[0], 0.5); shade(pb, x + rx * 0.3, y + 2, rx * 0.5, rx * 0.2, R.floor[0], 0.4); }
    for (let i = 0; i < 900; i++) pb.px(r() * w, WALL + r() * (h - WALL), R.floor[r() < 0.5 ? 4 : 1]);
    // cracks with weeds pushing through
    for (const [x0, y0] of [[120, 300], [470, 150], [560, 320], [40, 200]]) {
      let x = x0, y = y0; for (let k = 0; k < 40; k++) { pb.px(x, y, R.floor[0]); x += r() * 2 - 0.5; y += r() - 0.4; if (r() < 0.1) pb.px(x + 1, y + 1, R.floor[0]); }
      for (let k = 0; k < 5; k++) { const wx = x0 + k * 4 + r() * 3, wy = y0 + r() * 3; pb.line(wx, wy, wx - 1, wy - 3, R.weed[2]); pb.px(wx + 1, wy - 2, R.weed[3]); pb.px(wx, wy, R.weed[1]); }
    }
    // puddle (reflects the window a little)
    pb.ell(110, 222, 34, 9, R.floor[1]); pb.ell(108, 221, 30, 7, R.wall[2]); pb.rect(96, 219, 12, 1, R.glass[1]); pb.rect(116, 221, 8, 1, R.glass[1]); pb.rect(100, 223, 4, 1, R.paint[1]);

    // ---------- the high window (key light) ----------
    const wx0 = 392, wy0 = 22, ww0 = 135, wh0 = 76;
    light(pb, wx0 + ww0 / 2, wy0 + wh0 / 2 + 10, 150, R.lit[3], 0.6, 3, 0.7, 1.3);
    pb.rect(wx0 - 5, wy0 - 5, ww0 + 10, wh0 + 10, R.metal[0]); pb.rect(wx0 - 4, wy0 - 4, ww0 + 8, 1, R.metal[3]);
    pb.rect(wx0, wy0, ww0, wh0, R.light[1]);
    for (let y = wy0; y < wy0 + wh0; y++) for (let x = wx0; x < wx0 + ww0; x++) if (th(x, y) < (y - wy0) / wh0 * 0.5) pb.px(x, y, R.light[0]);
    for (let y = wy0; y < wy0 + 22; y++) for (let x = wx0; x < wx0 + ww0; x++) if (th(x, y) < 0.5 * (1 - (y - wy0) / 22)) pb.px(x, y, R.light[2]);
    const PW = ww0 / 5, PH = wh0 / 3;
    // dirty glass: dust settles low in every pane; two panes cloudy, two broken (the open air behind is brightest)
    for (let j = 0; j < 3; j++) for (let i = 0; i < 5; i++) for (let y = 0; y < PH; y++) for (let x = 0; x < PW; x++) {
      const X = wx0 + i * PW + x | 0, Y = wy0 + j * PH + y | 0; if (th(X, Y) < Math.pow(y / PH, 2) * 0.6) pb.px(X, Y, R.lit[4]);
    }
    for (const [i, j] of [[1, 0], [3, 2]]) for (let y = 0; y < PH; y++) for (let x = 0; x < PW; x++) { const X = wx0 + i * PW + x | 0, Y = wy0 + j * PH + y | 0; pb.px(X, Y, th(X, Y) < 0.5 ? R.glass[1] : R.glass[2]); }
    for (const [i, j] of [[2, 1], [0, 2]]) {
      const x = wx0 + i * PW, y = wy0 + j * PH; pb.rect(x, y, PW, PH, R.light[2]);
      pb.poly([[x, y], [x + 12, y], [x + 4, y + 9]], R.glass[2]); pb.poly([[x + PW, y + PH], [x + PW - 14, y + PH], [x + PW - 4, y + PH - 10]], R.glass[2]);
      pb.poly([[x + PW, y], [x + PW, y + 8], [x + PW - 7, y]], R.glass[1]); pb.line(x + 12, y, x + 4, y + 9, R.glass[1]);
    }
    for (let i = 0; i <= 5; i++) pb.rect(wx0 + i * PW - 1, wy0, 3, wh0, R.metal[1]);
    for (let j = 0; j <= 3; j++) pb.rect(wx0, wy0 + j * PH - 1, ww0, 3, R.metal[1]);
    for (let i = 0; i <= 5; i++) pb.rect(wx0 + i * PW - 1, wy0, 1, wh0, R.metal[3]);
    pb.rect(wx0 - 7, wy0 + wh0 + 4, ww0 + 14, 4, R.wall[4]); pb.rect(wx0 - 7, wy0 + wh0 + 4, ww0 + 14, 1, R.light[0]);
    // ---------- the window-shaped light patch on the floor ----------
    const LT = [250, 172], E1 = [140, 0], E2 = [-60, 118];
    const patch = (x, y) => { const v = (y - LT[1]) / E2[1], u = (x - LT[0] - E2[0] * v) / E1[0]; return [u, v]; };
    function lightPatch(buf, str) {
      for (let y = LT[1] - 2; y < LT[1] + E2[1] + 2; y++) for (let x = 180; x < 400; x++) {
        if (!inB(buf, x, y)) continue; const v0 = buf.d[y * buf.w + x]; if (!v0) continue;
        const [u, v] = patch(x + 0.5, y + 0.5); if (u < 0 || u > 1 || v < 0 || v > 1) continue;
        const edge = Math.min(u * 140, (1 - u) * 140, v * 118, (1 - v) * 118) / 4;
        const mu = Math.abs(u * 5 - Math.round(u * 5)) * 28, mv = Math.abs(v * 3 - Math.round(v * 3)) * 39;  // mullion shadows
        if (Math.min(mu, mv) < 1.6) continue;
        if (th(x, y) > edge + 0.1) continue;
        buf.d[y * buf.w + x] = c32(mix(hex32(v0), R.light[0], str));
      }
    }
    lightPatch(pb, 0.58);
    // ---------- props: 3/4 view, top faces lighter, light from the top-right window ----------
    const obj = new PB(w, h), sm = new PB(w, h);
    const cast = (x, b, wd, dp, L) => sm.poly([[x, b - dp], [x + wd, b - dp], [x + wd, b], [x + wd - L, b + L * 0.35], [x - L, b + L * 0.35], [x - L, b - dp + L * 0.35]], '#000000');
    function crate(x, y, wd, dp, ht, mark) {
      obj.rect(x, y, wd, dp, R.wood[4]);
      for (let k = 4; k < dp; k += 5) obj.rect(x, y + k, wd, 1, R.wood[3]);
      obj.rect(x, y, wd, 1, R.wood[5]); obj.rect(x + wd - 2, y, 2, dp, R.wood[5]);
      const fy = y + dp;
      obj.rect(x, fy, wd, ht, R.wood[2]);
      for (let k = 7; k < ht - 3; k += 7) obj.rect(x + 3, fy + k, wd - 6, 1, R.wood[1]);
      for (let i = 0; i < wd * ht / 24; i++) obj.px(x + 4 + r() * (wd - 8), fy + 4 + r() * (ht - 8), r() < 0.5 ? R.wood[1] : R.wood[3]);
      obj.line(x + 3, fy + ht - 4, x + wd - 4, fy + 3, R.wood[3]); obj.line(x + 4, fy + ht - 4, x + wd - 3, fy + 3, R.wood[4]);
      obj.rect(x, fy, wd, 3, R.wood[3]); obj.rect(x, fy + ht - 3, wd, 3, R.wood[3]); obj.rect(x, fy, 3, ht, R.wood[3]); obj.rect(x + wd - 3, fy, 3, ht, R.wood[4]);
      obj.rect(x, fy, wd, 1, R.wood[5]); obj.rect(x, fy + ht - 1, wd, 1, R.wood[1]);
      for (const [nx, ny] of [[x + 1, fy + 1], [x + wd - 2, fy + 1], [x + 1, fy + ht - 2], [x + wd - 2, fy + ht - 2]]) obj.px(nx, ny, R.metal[4]);
      if (mark) { ptext(obj, mark, x + 6, fy + 6, R.wood[1]); }
      cast(x, fy + ht, wd, dp, 10 + ht * 0.3);
    }
    function shelf(x, y, wd, dp, ht, levels) {
      const fy = y + dp;
      obj.rect(x, y, wd, dp + ht, R.metal[0]);
      for (let k = 0; k < 3; k++) obj.rect(x + 2, fy + 3 + k * 2, wd - 4, 1, R.wall[0]);
      for (let bx = x; bx < x + wd - 20; bx += 40) { obj.line(bx + 2, fy + 2, bx + 40, fy + ht - 2, R.metal[1]); obj.line(bx + 40, fy + 2, bx + 2, fy + ht - 2, R.metal[1]); }
      for (let k = 1; k <= levels; k++) {
        const ly = Math.round(fy + ht * k / levels);
        obj.rect(x + 2, ly - 6, wd - 4, 5, R.metal[1]); obj.rect(x + 2, ly - 6, wd - 4, 1, R.metal[0]);
        let cx = x + 5;
        while (cx < x + wd - 10) {
          if (r() < 0.3) { cx += 8; continue; } // gaps where tins were already taken
          const col = [R.red, R.blue, R.yel][r() * 3 | 0], ch = 7 + (r() * 3 | 0), cw = 6;
          if (r() < 0.12) { obj.rect(cx, ly - 7, 9, 5, col[1]); obj.rect(cx, ly - 7, 9, 1, R.can[2]); obj.rect(cx + 8, ly - 7, 2, 5, R.can[2]); obj.px(cx + 9, ly - 5, R.can[3]); cx += 12; continue; }
          obj.rect(cx, ly - 2 - ch, cw, ch, R.can[1]);
          obj.rect(cx, ly - ch, cw, ch - 3, col[1]); obj.rect(cx, ly - ch, 1, ch - 3, col[0]); obj.rect(cx + cw - 2, ly - ch, 1, ch - 3, col[2]);
          obj.rect(cx + 2, ly - ch + 2, 2, 2, R.paper[2]);
          obj.rect(cx, ly - 2 - ch, cw, 2, R.can[2]); obj.px(cx + 1, ly - 2 - ch, R.can[3]);
          cx += cw + 1 + (r() * 2 | 0);
        }
        obj.rect(x, ly - 1, wd, 3, R.metal[3]); obj.rect(x, ly - 1, wd, 1, R.metal[4]); obj.rect(x, ly + 1, wd, 1, R.metal[1]);
        for (let i = 0; i < wd / 5; i++) obj.px(x + r() * wd, ly - 1 + (r() * 3 | 0), R.rust[2 + (r() * 3 | 0)]);
      }
      obj.rect(x - 2, y, wd + 4, dp, R.metal[3]); obj.rect(x - 2, y, wd + 4, 1, R.metal[5]);
      for (let i = 0; i < wd / 10; i++) { // rust blotches eating the paint
        const bx = x + r() * wd, by = y + 2 + r() * (dp - 4), rx = 2 + r() * 7, ry = 1 + r() * 3;
        for (let yy = Math.floor(by - ry); yy <= by + ry; yy++) for (let xx = Math.floor(bx - rx); xx <= bx + rx; xx++) {
          if (yy <= y || yy >= y + dp - 1 || xx < x - 1 || xx > x + wd) continue; const d = ((xx - bx) / rx) ** 2 + ((yy - by) / ry) ** 2; if (d > 1 || r() < d * 0.6) continue;
          obj.px(xx, yy, d < 0.35 ? R.rust[2] : d < 0.7 ? R.rust[3] : R.rust[4]);
        }
      }
      for (let i = 0; i < wd / 3; i++) obj.px(x + r() * wd, y + 1 + r() * (dp - 2), R.metal[r() < 0.5 ? 2 : 4]);
      obj.rect(x - 2, fy - 2, wd + 4, 2, R.metal[2]); obj.rect(x - 2, fy, wd + 4, 3, R.metal[2]); obj.rect(x - 2, fy, wd + 4, 1, R.metal[4]);
      for (const px of [x - 2, x + wd - 1]) { obj.rect(px, y, 3, dp + ht + 2, R.metal[2]); obj.rect(px, y, 1, dp + ht + 2, R.metal[4]); obj.rect(px, fy + ht, 3, 2, R.metal[1]); for (let k = 0; k < 8; k++) obj.px(px + 1, fy + r() * ht, R.rust[3]); }
      cast(x, fy + ht + 2, wd, dp, 12 + ht * 0.25);
    }
    function barrel(cx, by, rw, bh) {
      obj.ell(cx, by, rw, rw * 0.4, R.blue[0]);
      obj.rect(cx - rw, by - bh, rw * 2, bh, R.blue[1]); obj.rect(cx - rw, by - bh, 3, bh, R.blue[0]); obj.rect(cx + rw - 5, by - bh, 3, bh, R.blue[2]); obj.rect(cx + rw - 2, by - bh, 1, bh, R.light[0]);
      for (const f of [0.3, 0.72]) { obj.rect(cx - rw, by - bh * f, rw * 2, 2, R.blue[0]); obj.rect(cx - rw, by - bh * f, rw * 2, 1, R.blue[2]); }
      for (let i = 0; i < 60; i++) { const a = r(); obj.px(cx - rw + r() * rw * 2, by - bh + a * a * bh, R.rust[2 + (r() * 3 | 0)]); }
      obj.ell(cx, by - bh, rw, rw * 0.4, R.blue[2]); obj.ell(cx, by - bh, rw - 2, rw * 0.4 - 1.2, R.blue[1]); obj.ell(cx + 3, by - bh, 2, 1, R.blue[0]);
      sm.ell(cx - 8, by + 2, rw + 8, rw * 0.5, '#000000');
    }
    function rubble(cx, cy, n, spread) {
      for (let i = 0; i < n; i++) {
        const x = cx + (r() - 0.5) * spread, y = cy + (r() - 0.5) * spread * 0.35, s2 = 1 + r() * 4;
        obj.poly([[x - s2, y], [x - s2 * 0.4, y - s2 * 0.8], [x + s2, y - s2 * 0.5], [x + s2 * 0.8, y + s2 * 0.4], [x, y + s2 * 0.5]], R.wall[3 + (r() * 2 | 0)]);
        obj.px(x, y - s2 * 0.6, R.wall[6]); obj.px(x + s2 * 0.5, y, R.wall[2]);
      }
    }
    // order: back to front
    // broken pallet leaning on the wall
    for (let k = 0; k < 5; k++) { obj.rect(334 + k * 9, 76, 6, 42, R.wood[3]); obj.rect(334 + k * 9, 76, 1, 42, R.wood[5]); obj.rect(339 + k * 9, 76, 1, 42, R.wood[1]); }
    obj.rect(330, 82, 50, 5, R.wood[2]); obj.rect(330, 106, 50, 5, R.wood[2]); obj.rect(330, 82, 50, 1, R.wood[4]); obj.rect(330, 106, 50, 1, R.wood[4]);
    obj.rect(370, 70, 6, 14, 0);
    rubble(222, WALL + 26, 16, 40); rubble(548, WALL + 8, 12, 50); rubble(110, WALL + 6, 10, 70);
    for (let i = 0; i < 26; i++) obj.px(400 + r() * 125, WALL + 2 + r() * 12, r() < 0.5 ? R.glass[2] : R.glass[1]);  // glass under the window
    function box(x, y, wd, dp, ht, open) {
      obj.rect(x, y + dp, wd, ht, R.lit[1]); obj.rect(x + wd - 3, y + dp, 3, ht, R.lit[2]); obj.rect(x, y + dp + ht - 1, wd, 1, R.lit[0]);
      obj.rect(x + wd / 2 - 2, y + dp, 4, ht / 2, R.paper[1]);
      if (open) { obj.rect(x, y, wd, dp, R.wood[1]); obj.poly([[x, y], [x - 6, y - 5], [x + wd / 2 - 4, y - 6], [x + wd / 2, y]], R.lit[2]); obj.poly([[x + wd, y], [x + wd + 5, y - 7], [x + wd / 2 + 4, y - 6], [x + wd / 2, y]], R.lit[3]); obj.rect(x + 3, y + 2, 7, 5, R.paper[2]); }
      else { obj.rect(x, y, wd, dp, R.lit[2]); obj.rect(x, y, wd, 1, R.lit[3]); obj.rect(x + wd / 2 - 2, y, 4, dp, R.paper[1]); obj.rect(x, y + dp / 2, wd, 1, R.lit[1]); }
      for (let i = 0; i < 6; i++) obj.px(x + 2 + r() * (wd - 4), y + dp + 2 + r() * (ht - 4), R.lit[0]);
      cast(x, y + dp + ht, wd, dp, 8 + ht * 0.3);
    }
    box(64, 146, 34, 14, 22, false); box(100, 156, 28, 12, 18, true); box(70, 128, 26, 10, 16, false);
    barrel(188, 168, 12, 30);
    crate(252, 126, 40, 14, 24);
    crate(516, 166, 76, 22, 40, 'SPR');
    crate(526, 136, 54, 18, 30);
    shelf(358, 128, 130, 26, 102, 3);
    // papers and dropped tins on the floor
    for (const [x, y] of [[140, 180], [470, 258], [212, 300], [600, 270], [420, 330]]) { obj.poly([[x, y], [x + 9, y - 2], [x + 11, y + 4], [x + 2, y + 6]], R.paper[1]); obj.line(x + 2, y + 1, x + 8, y, R.paper[0]); obj.line(x + 3, y + 3, x + 7, y + 2, R.paper[0]); }
    function tin(x, y, col, lying) {
      if (lying) { obj.rect(x, y - 5, 9, 5, col[1]); obj.rect(x, y - 5, 9, 1, col[2]); obj.rect(x + 8, y - 5, 2, 5, R.can[2]); obj.px(x + 9, y - 4, R.can[3]); obj.rect(x - 1, y - 5, 1, 5, R.can[1]); sm.ell(x + 2, y + 1, 7, 2, '#000'); return; }
      obj.rect(x, y - 8, 6, 8, R.can[1]); obj.rect(x, y - 6, 6, 5, col[1]); obj.rect(x + 4, y - 6, 1, 5, col[2]); obj.rect(x, y - 8, 6, 2, R.can[2]); obj.px(x + 4, y - 8, R.can[3]); obj.rect(x + 2, y - 5, 2, 2, R.paper[2]);
      sm.ell(x, y + 1, 6, 2, '#000');
    }
    // open sack beside the scavenger, a few tins already inside
    obj.poly([[238, 276], [242, 260], [250, 256], [264, 258], [270, 262], [270, 276]], R.pack[2]);
    obj.ell(256, 260, 12, 4, R.pack[0]); obj.ell(256, 259, 10, 3, R.pack[1]);
    obj.rect(251, 255, 6, 5, R.red[1]); obj.rect(251, 255, 6, 1, R.can[2]); obj.rect(258, 256, 6, 4, R.yel[1]); obj.rect(258, 256, 6, 1, R.can[2]);
    obj.line(242, 266, 268, 268, R.pack[1]); obj.line(240, 272, 269, 273, R.pack[1]); obj.rect(266, 260, 3, 14, R.pack[3]);
    sm.ell(246, 278, 16, 4, '#000');
    tin(384, 280, R.blue, true); tin(402, 272, R.red, false); tin(366, 288, R.yel, true);
    shelf(30, 266, 150, 24, 58, 3);
    crate(498, 284, 84, 22, 44, 'MED');
    // cast shadows: darker inside the light patch (strong light, hard shadow), soft elsewhere
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      if (!sm.d[y * w + x] || obj.d[y * w + x]) continue;
      const [u, v] = patch(x + 0.5, y + 0.5), inP = u > 0 && u < 1 && v > 0 && v < 1;
      if (!inP && th(x, y) > 0.7) continue;
      pb.d[y * w + x] = c32(mix(hex32(pb.d[y * w + x]), R.floor[0], inP ? 0.55 : 0.5));
    }
    // light on the props that stand in the patch, plus an edge outline
    const objO = obj.outline(c => mix(hex32(c), R.ui[0], 0.7));
    pb.draw(objO);
    // ---------- the scavenger: kneeling, looting the lowest shelf ----------
    const sc = new PB(w, h), kx = 318, ky = 272, f = 1.5;   // drawn at 1.5x on the same pixel grid (no mixed pixel sizes)
    const T = (x, y) => [kx + (x - kx) * f, ky + (y - ky) * f];
    const S = {
      rect(x, y, ww, hh, c) { const [X, Y] = T(x, y); sc.rect(Math.round(X), Math.round(Y), Math.max(1, Math.round(ww * f)), Math.max(1, Math.round(hh * f)), c); },
      px(x, y, c) { const [X, Y] = T(x, y); sc.rect(Math.round(X), Math.round(Y), 2, 2, c); },
      ell(x, y, rx, ry, c) { const [X, Y] = T(x, y); sc.ell(X, Y, rx * f, ry * f, c); },
      disc(x, y, rr, c) { this.ell(x, y, rr, rr, c); },
      poly(pts, c) { sc.poly(pts.map(([x, y]) => T(x, y)), c); },
      line(x1, y1, x2, y2, c) { const [a, b] = T(x1, y1), [cc, d] = T(x2, y2); seg(sc, a, b, cc, d, f, f, c); },
    };
    const segS = (x1, y1, x2, y2, w1, w2, c) => { const [a, b] = T(x1, y1), [cc, d] = T(x2, y2); seg(sc, a, b, cc, d, w1 * f, w2 * f, c); };
    // crowbar strapped to the pack, sticking up behind
    segS(kx - 12, ky - 30, kx - 26, ky - 62, 2.4, 2.4, R.red[1]); S.line(kx - 26, ky - 62, kx - 30, ky - 61, R.red[1]); S.line(kx - 25, ky - 60, kx - 15, ky - 32, R.red[2]);
    // kneeling leg: shin flat on the floor, toes down
    segS(kx - 1, ky - 3, kx - 16, ky - 3, 6, 5, R.pants[1]);
     S.rect(kx - 22, ky - 9, 6, 8, R.wood[1]);  S.rect(kx - 22, ky - 9, 6, 1, R.wood[3]);  S.rect(kx - 23, ky - 2, 7, 2, R.ui[1]);
    segS(kx - 1, ky - 4, kx - 7, ky - 18, 7, 8, R.pants[2]);
    // front leg: foot flat, knee up, a patched knee
     S.rect(kx + 8, ky - 5, 11, 5, R.wood[1]);  S.rect(kx + 8, ky - 5, 11, 1, R.wood[3]);  S.rect(kx + 8, ky - 1, 11, 1, R.ui[1]); S.px(kx + 17, ky - 3, R.wood[3]);
    segS(kx + 11, ky - 5, kx + 13, ky - 17, 6, 7, R.pants[2]);
    segS(kx + 13, ky - 18, kx - 6, ky - 20, 8, 9, R.pants[3]);
     S.rect(kx + 9, ky - 21, 5, 4, R.roll[1]); S.px(kx + 9, ky - 21, R.roll[2]); S.px(kx + 13, ky - 18, R.roll[0]);
    S.line(kx - 4, ky - 19, kx + 8, ky - 17, R.pants[2]);
    // torso, leaning in, jacket
    segS(kx - 6, ky - 20, kx + 2, ky - 36, 13, 12, R.jacket[2]);
    segS(kx + 2, ky - 22, kx + 7, ky - 35, 3, 3, R.jacket[4]);
     S.rect(kx - 12, ky - 23, 17, 3, R.jacket[1]);  S.rect(kx - 2, ky - 27, 4, 3, R.jacket[1]); S.px(kx - 1, ky - 26, R.jacket[3]);   // hem and pocket
    S.line(kx - 2, ky - 34, kx - 7, ky - 22, R.jacket[1]);
    // backpack: big, patched, a bedroll on top and a tin mug
    S.poly([[kx - 6, ky - 45], [kx - 20, ky - 43], [kx - 25, ky - 31], [kx - 24, ky - 18], [kx - 9, ky - 16], [kx - 4, ky - 27]], R.pack[2]);
    S.poly([[kx - 20, ky - 43], [kx - 25, ky - 31], [kx - 24, ky - 18], [kx - 17, ky - 17], [kx - 18, ky - 32]], R.pack[1]);
    S.poly([[kx - 6, ky - 45], [kx - 20, ky - 43], [kx - 21, ky - 36], [kx - 5, ky - 37]], R.pack[3]); S.line(kx - 20, ky - 36, kx - 5, ky - 37, R.pack[0]);
     S.rect(kx - 15, ky - 37, 2, 18, R.pack[0]);  S.rect(kx - 9, ky - 37, 2, 19, R.pack[0]); S.px(kx - 15, ky - 31, R.can[3]); S.px(kx - 9, ky - 31, R.can[3]);
     S.rect(kx - 22, ky - 28, 5, 6, R.blue[0]);  S.rect(kx - 22, ky - 28, 5, 1, R.blue[2]); // patch
     S.rect(kx - 25, ky - 51, 21, 8, R.roll[1]);  S.rect(kx - 25, ky - 51, 21, 2, R.roll[2]);  S.rect(kx - 25, ky - 45, 21, 2, R.roll[0]);
    S.ell(kx - 25, ky - 47, 2, 4, R.roll[2]); S.px(kx - 25, ky - 47, R.roll[0]);  S.rect(kx - 19, ky - 51, 2, 8, R.pack[0]);  S.rect(kx - 10, ky - 51, 2, 8, R.pack[0]);
     S.rect(kx - 28, ky - 22, 5, 6, R.can[2]);  S.rect(kx - 28, ky - 22, 5, 1, R.can[3]);  S.rect(kx - 30, ky - 21, 2, 3, R.can[1]);
    S.line(kx - 6, ky - 44, kx + 1, ky - 30, R.pack[0]);   // shoulder strap
    // head: mustard beanie with goggles, profile facing the shelf
    S.ell(kx + 2, ky - 38, 5, 3, R.jacket[3]);   // hood bunched at the neck
    S.ell(kx + 7, ky - 44, 6, 6.5, R.skin[2]); S.ell(kx + 9, ky - 43, 3.5, 4, R.skin[3]);
    S.ell(kx + 3, ky - 45, 4, 5, R.hair[1]); S.rect(kx + 1, ky - 44, 4, 6, R.hair[0]); S.rect(kx + 9, ky - 48, 4, 2, R.hair[1]);
    S.ell(kx + 6, ky - 50, 6.8, 3.6, R.beanie[2]); S.ell(kx + 5, ky - 52, 4, 1.6, R.beanie[3]); S.px(kx + 3, ky - 53, R.beanie[4]);
    S.rect(kx - 1, ky - 49, 14, 2, R.beanie[1]); for (let i = 0; i < 14; i += 2) S.px(kx - 1 + i, ky - 49, R.beanie[0]);
    S.rect(kx + 5, ky - 53, 7, 3, R.ui[2]); S.disc(kx + 10, ky - 52, 1.6, R.glass[1]); S.px(kx + 10, ky - 53, R.glass[2]);
    S.rect(kx + 9, ky - 46, 3, 1, R.hair[0]); S.px(kx + 10, ky - 45, R.ui[0]);                  // brow, eye
    S.px(kx + 13, ky - 43, R.skin[2]); S.px(kx + 11, ky - 40, R.skin[1]);                         // nose, mouth
    S.px(kx + 5, ky - 44, R.skin[1]); S.px(kx + 9, ky - 42, R.red[2]);                           // ear, cheek
    // gas mask hanging at the chest
    S.ell(kx + 5, ky - 33, 3.2, 2.6, R.metal[2]); S.disc(kx + 7, ky - 32, 1.6, R.metal[4]); S.px(kx + 7, ky - 32, R.ui[1]);
    // back arm: holding a found tin up to read the label
    segS(kx - 1, ky - 34, kx + 8, ky - 27, 4, 4, R.jacket[1]); segS(kx + 8, ky - 27, kx + 17, ky - 30, 4, 3, R.jacket[1]);
     S.rect(kx + 16, ky - 32, 4, 4, R.wood[2]);
     S.rect(kx + 19, ky - 36, 6, 8, R.can[1]);  S.rect(kx + 19, ky - 34, 6, 5, R.yel[1]);  S.rect(kx + 23, ky - 34, 1, 5, R.yel[2]);  S.rect(kx + 19, ky - 36, 6, 2, R.can[3]);  S.rect(kx + 21, ky - 33, 2, 2, R.paper[2]);
    // front arm reaching into the lowest shelf
    segS(kx + 3, ky - 33, kx + 14, ky - 24, 5, 4, R.jacket[3]); segS(kx + 14, ky - 24, kx + 27, ky - 14, 4, 4, R.jacket[3]);
    S.line(kx + 6, ky - 32, kx + 14, ky - 25, R.jacket[4]);
     S.rect(kx + 26, ky - 21, 5, 5, R.wood[3]); S.px(kx + 30, ky - 21, R.wood[4]);  S.rect(kx + 30, ky - 19, 2, 2, R.wood[2]);
    // rim light from the window (top-right), dark selective outline
    sc.rim(c => mix(c, R.light[1], 0.5), 1, -1);
    sc.rim(c => mix(c, R.light[0], 0.3), 1, 0);
    const scO = sc.outline(c => mix(hex32(c), R.ui[0], 0.7));
    shade(pb, kx - 16, ky + 1, 40, 6, R.floor[0], 0.65); shade(pb, kx - 2, ky, 24, 3, '#000000', 0.5);
    pb.draw(scO);

    // ---------- the light shaft through the air (dithered, streaked along the light direction) ----------
    const HULL = [[392, 22], [527, 22], [527, 98], [330, 290], [190, 290], [250, 172]];
    const LD = Math.hypot(200, 171);
    for (let y = 20; y < 292; y++) for (let x = 186; x < 562; x++) {
      if (!inPoly(HULL, x + 0.5, y + 0.5)) continue;
      const along = ((460 - x) * 200 + (y - 60) * 171) / LD / 260, across = (x * 171 + y * 200) / LD;
      if (along < 0.08) continue;
      const dens = 0.2 * (1 - along * 0.75) * (0.55 + 0.45 * Math.sin(across * 0.16)) * Math.min(1, along * 4);
      if (th(x, y) < dens) pb.px(x, y, mix(hex32(pb.get(x, y)), R.light[1], 0.35));
    }
    // dust motes floating in the light
    for (let i = 0; i < 70; i++) { const x = 200 + r() * 360, y = 30 + r() * 250; if (inPoly(HULL, x, y)) pb.px(x, y, r() < 0.4 ? R.light[2] : R.light[1]); }
    // ---------- foreground: a hanging chain, dark rubble out of frame, a soft vignette ----------
    const fg = R.ui[0];
    pb.ell(-6, h + 2, 60, 26, fg); pb.poly([[0, h - 30], [20, h - 36], [34, h - 26], [50, h - 16], [56, h]], fg); pb.px(20, h - 35, R.wall[2]); pb.px(34, h - 25, R.wall[2]);
    pb.ell(w + 10, h + 4, 70, 24, fg); pb.poly([[w, h - 30], [w - 24, h - 22], [w - 40, h - 10], [w - 50, h]], fg);
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const d = Math.hypot((x - w * 0.48) / (w * 0.6), (y - h * 0.55) / (h * 0.62)); if (d < 0.8) continue;
      const t = Math.min(1, (d - 0.8) / 0.45); if (th(x, y) < t * 0.75) pb.px(x, y, mix(hex32(pb.get(x, y)), R.ui[0], 0.4));
    }

    // ---------- HUD ----------
    const U = R.ui;
    function panel(x, y, ww, hh) { pb.rect(x, y, ww, hh, U[0]); pb.rect(x + 1, y + 1, ww - 2, hh - 2, U[2]); pb.rect(x + 1, y + 1, ww - 2, 1, U[4]); pb.rect(x + 1, y + hh - 2, ww - 2, 1, U[1]); for (const [cx, cy] of [[x + 2, y + 2], [x + ww - 3, y + 2], [x + 2, y + hh - 3], [x + ww - 3, y + hh - 3]]) pb.px(cx, cy, U[5]); }
    const HEART = ['01100110', '11111111', '11111111', '11111111', '01111110', '00111100', '00011000'];
    function heart(x, y, fill) { // fill 0, 0.5, 1
      HEART.forEach((row, j) => [...row].forEach((c, i) => { if (c !== '1') return; const on = fill >= 1 || (fill > 0 && i < 4);
        pb.px(x + i, y + j, on ? (j === 0 || (j === 1 && i < 3) ? R.heart[3] : j > 4 ? R.heart[1] : R.heart[2]) : U[3]); }));
      for (let j = -1; j <= 7; j++) for (let i = -1; i <= 8; i++) if (!(HEART[j] && HEART[j][i] === '1') && ((HEART[j] && HEART[j][i - 1] === '1') || (HEART[j] && HEART[j][i + 1] === '1') || (HEART[j - 1] && HEART[j - 1][i] === '1') || (HEART[j + 1] && HEART[j + 1][i] === '1'))) pb.px(x + i, y + j, U[0]);
    }
    function bar(x, y, ww, fill, ramp) { pb.rect(x - 1, y - 1, ww + 2, 6, U[0]); pb.rect(x, y, ww, 4, U[1]); pb.rect(x, y, fill, 4, ramp[2]); pb.rect(x, y, fill, 1, ramp[3]); pb.rect(x, y + 3, fill, 1, ramp[1]); for (let k = x + 12; k < x + ww; k += 12) pb.px(k, y + 3, U[0]); }
    // vitals, top-left
    panel(8, 8, 118, 48);
    [1, 1, 1, 0.5, 0].forEach((f2, i) => heart(15 + i * 12, 14, f2));
    // hunger: a little tin icon; thirst: a water drop
    pb.rect(14, 29, 7, 8, R.can[1]); pb.rect(14, 31, 7, 4, R.hun[2]); pb.rect(14, 29, 7, 1, R.can[3]); pb.rect(18, 31, 1, 4, R.hun[3]);
    bar(26, 31, 92, 52, R.hun);
    pb.poly([[17, 40], [21, 46], [20, 49], [14, 49], [13, 46]], R.thi[2]); pb.px(15, 46, R.thi[3]); pb.px(16, 45, R.thi[3]); pb.rect(14, 49, 7, 1, R.thi[1]);
    bar(26, 43, 92, 28, R.thi);
    ptext(pb, '!', 121 - 4, 43, R.hun[3], 1, U[0]);
    // minimap, top-right
    const mx = 548, my = 8, ms = 84;
    panel(mx, my, ms, ms + 14);
    pb.rect(mx + 4, my + 4, ms - 8, ms - 8, U[1]);
    for (let y = my + 6; y < my + ms - 4; y += 4) for (let x = mx + 6; x < mx + ms - 4; x += 4) pb.px(x, y, U[2]);
    const rooms = [[8, 10, 24, 18], [36, 10, 30, 14], [10, 34, 22, 26], [36, 30, 34, 20], [40, 54, 26, 16], [12, 64, 18, 10]];
    rooms.forEach(([x, y, rw, rh], i) => { pb.rect(mx + x, my + y, rw, rh, i === 3 ? R.lit[1] : U[3]); pb.rect(mx + x, my + y, rw, 1, i === 3 ? R.lit[3] : U[4]); pb.rect(mx + x, my + y + rh - 1, rw, 1, U[0]); });
    for (const [x, y, ww2, hh2] of [[32, 16, 4, 3], [20, 28, 3, 6], [32, 40, 4, 3], [50, 50, 3, 4], [20, 60, 3, 4]]) pb.rect(mx + x, my + y, ww2, hh2, U[3]);
    pb.rect(mx + 50, my + 38, 3, 3, R.beanie[4]); pb.px(mx + 51, my + 37, R.beanie[3]); pb.px(mx + 51, my + 41, U[6]);   // you
    for (const [x, y] of [[16, 16], [44, 60], [58, 34]]) { pb.rect(mx + x, my + y, 2, 2, R.hun[2]); }               // loot
    pb.rect(mx + 22, my + 44, 2, 2, R.heart[2]); pb.px(mx + 22, my + 43, R.heart[3]);                                   // danger
    ptext(pb, 'DAY 12', mx + 6, my + ms + 3, U[6], 1, U[0]); ptext(pb, '16:40', mx + ms - 6 - ptextW('16:40'), my + ms + 3, R.lit[4], 1, U[0]);
    // searching prompt over the scavenger
    const qx = 286, qy = 168;
    panel(qx, qy, 66, 17); ptext(pb, 'SEARCHING', qx + 5, qy + 3, U[6], 1, U[0]);
    pb.rect(qx + 5, qy + 11, 56, 3, U[0]); pb.rect(qx + 5, qy + 11, 34, 3, R.hun[2]); pb.rect(qx + 5, qy + 11, 34, 1, R.hun[3]);
    pb.poly([[qx + 30, qy + 17], [qx + 36, qy + 17], [qx + 33, qy + 20]], U[0]);
    // inventory row, bottom-centre
    const nS = 6, SW = 22, gap = 3, ix = Math.round(w / 2 - (nS * SW + (nS - 1) * gap) / 2), iy = h - 10 - SW;
    for (let i = 0; i < nS; i++) {
      const x = ix + i * (SW + gap), sel = i === 0;
      pb.rect(x, iy, SW, SW, U[0]); pb.rect(x + 1, iy + 1, SW - 2, SW - 2, sel ? U[3] : U[2]); pb.rect(x + 1, iy + 1, SW - 2, 1, sel ? R.beanie[3] : U[4]);
      if (sel) { pb.rect(x - 1, iy - 1, SW + 2, 1, R.beanie[3]); pb.rect(x - 1, iy + SW, SW + 2, 1, R.beanie[3]); pb.rect(x - 1, iy, 1, SW, R.beanie[3]); pb.rect(x + SW, iy, 1, SW, R.beanie[3]); }
      const cx = x + 11, cy = iy + 11;
      if (i === 0) { pb.rect(cx - 4, cy - 6, 8, 11, R.can[1]); pb.rect(cx - 4, cy - 3, 8, 6, R.red[1]); pb.rect(cx + 2, cy - 3, 1, 6, R.red[2]); pb.rect(cx - 4, cy - 6, 8, 2, R.can[3]); pb.rect(cx - 1, cy - 2, 3, 3, R.paper[2]); }
      if (i === 1) { pb.rect(cx - 3, cy - 4, 6, 10, R.thi[1]); pb.rect(cx - 3, cy - 1, 6, 7, R.thi[2]); pb.rect(cx - 2, cy - 4, 1, 9, R.thi[3]); pb.rect(cx - 1, cy - 7, 3, 3, R.blue[0]); }
      if (i === 2) { pb.rect(cx - 6, cy - 3, 12, 6, R.paper[2]); pb.rect(cx - 2, cy - 3, 4, 6, R.paper[1]); pb.rect(cx - 6, cy - 3, 12, 1, R.light[2]); pb.px(cx, cy, R.heart[2]); }
      if (i === 3) { pb.line(cx - 6, cy + 6, cx + 4, cy - 4, R.metal[5]); pb.line(cx - 5, cy + 6, cx + 5, cy - 4, R.metal[4]); pb.line(cx + 4, cy - 4, cx + 6, cy - 6, R.metal[5]); pb.rect(cx - 7, cy + 4, 4, 3, R.wood[3]); }
      if (i === 4) { pb.rect(cx - 3, cy - 5, 6, 11, R.yel[1]); pb.rect(cx - 3, cy - 5, 6, 3, R.ui[1]); pb.rect(cx - 1, cy - 7, 2, 2, R.can[2]); pb.rect(cx + 1, cy - 2, 1, 8, R.yel[2]); }
      const cnt = ['3', '1', '2', '', '4', ''][i]; if (cnt) ptext(pb, cnt, x + SW - 5, iy + SW - 7, U[6], 1, U[0]);
      ptext(pb, String(i + 1), x + 2, iy + 2, sel ? R.beanie[4] : U[5]);
    }
    // ---------- finish ----------
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
