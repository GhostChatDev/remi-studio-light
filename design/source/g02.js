// 02 Metroidvania — 32-bit pixel, 480x270 base, x4. Selective outline, rim light, pixel light falloff.
// Key light: the warm save-shrine crystal (left) + the hero's ember blade; fill: cool teal shafts and the sealed door.
GENRES['02'] = {
  draw(ctx) {
    const w = 480, h = 270, r = RNG(22);
    const R = {
      cave: ['#05070f', '#0a1120', '#101c30', '#172840', '#203854', '#2c4a66'],
      ruin: ['#16242f', '#1f3440', '#2a4650', '#3a5c62', '#527a7a'],
      stone: ['#0e1220', '#1a2234', '#28354a', '#3a4c62', '#56707e', '#8aa4aa'],
      wst: ['#24181c', '#3c2826', '#5a3c30', '#80583c', '#b07e4c'],        // stone in warm light
      tst: ['#0c2430', '#123844', '#1c5258', '#2c7270'],                   // stone in teal light
      moss: ['#16301f', '#22502e', '#367238', '#58983e', '#94c450'],
      cloak: ['#100f26', '#1c2048', '#2a3870', '#40589a', '#6c8ac0', '#a8c4e8'],
      skin: ['#5a2e30', '#a8664e', '#e0a882', '#f8d8b4'],
      amber: ['#4a1a0e', '#8a3616', '#d0661c', '#ff9e30', '#ffd070', '#fff6d0'],
      teal: ['#082e3c', '#0c5a68', '#16969e', '#40d8d0', '#b0fff0'],
      bug: ['#220a1c', '#40142c', '#6a223c', '#9c3a4c', '#d06a5e', '#f0a080'],
      jelly: ['#161f4a', '#2e3c8a', '#5e58c8', '#9c8af0', '#d8ccff'],
      hp: ['#4a0e24', '#a01e3c', '#ff3c64', '#ff9aaa'],
      ui: ['#04050a', '#0c101e', '#182038', '#2e3c5e', '#6a80a8', '#e8f0ff'],
      bone: ['#5a5048', '#a09482', '#ddd2bc'],
    };
    const PAL = Object.values(R).flat();
    const pb = new PB(w, h);
    const inB = (b, x, y) => x >= 0 && y >= 0 && x < b.w && y < b.h;
    // light falloff: mix toward a colour, quantised in dithered steps (snapped to the palette at the end)
    function light(buf, cx, cy, rad, col, str, steps = 4, sy = 1) {
      for (let y = Math.floor(cy - rad * sy); y <= cy + rad * sy; y++) for (let x = Math.floor(cx - rad); x <= cx + rad; x++) {
        if (!inB(buf, x, y)) continue; const v = buf.d[y * buf.w + x]; if (!v) continue;
        const d = Math.hypot(x + 0.5 - cx, (y + 0.5 - cy) / sy) / rad; if (d >= 1) continue;
        const t = str * Math.pow(1 - d, 1.7) * steps, k = Math.floor(t + (BAYER[y & 3][x & 3] + 0.5) / 16 - 0.5);
        if (k <= 0) continue; buf.d[y * buf.w + x] = c32(mix(hex32(v), col, Math.min(1, k / steps) * 0.85));
      }
    }
    function remap(buf, x0, y0, ww, hh, map, dens = 1, test) {
      for (let y = y0; y < y0 + hh; y++) for (let x = x0; x < x0 + ww; x++) {
        if (!inB(buf, x, y) || (test && !test(x, y))) continue;
        if ((BAYER[y & 3][x & 3] + 0.5) / 16 >= dens) continue;
        const v = buf.d[y * buf.w + x]; if (!v) continue; const to = map[hex32(v)]; if (to) buf.d[y * buf.w + x] = c32(to);
      }
    }
    const DARK = {}; for (const k of ['cave', 'ruin', 'stone', 'moss', 'wst', 'tst', 'bug', 'cloak', 'bone']) R[k].forEach((c, i) => { if (i > 0) DARK[c] = R[k][i - 1]; });

    // ---------- far cave wall ----------
    pb.vgrad(0, 0, w, h, [R.cave[2], R.cave[1], R.cave[1], R.cave[0]]);
    for (let i = 0; i < 10; i++) { // big rock masses, lit from the shafts above-left
      const x = i * 56 - 20 + r() * 20, y = 18 + r() * 120, rx = 38 + r() * 30, ry = 48 + r() * 40;
      pb.ell(x, y, rx, ry, R.cave[2]); pb.ell(x - 6, y - 8, rx * 0.8, ry * 0.75, R.cave[3]); pb.ell(x - 12, y - 16, rx * 0.45, ry * 0.4, R.cave[4]);
      // cracks
      let cx = x + rx * 0.2, cy = y - ry * 0.5; for (let k = 0; k < 14; k++) { pb.px(cx, cy, R.cave[1]); cx += r() - 0.4; cy += 1; }
    }
    // distant collapsed ruin silhouettes (hazy, low contrast)
    for (const [x, tw, th] of [[96, 22, 120], [236, 16, 150], [300, 26, 96], [410, 18, 130]]) {
      pb.rect(x, 230 - th, tw, th + 40, R.cave[3]); pb.rect(x - 3, 230 - th, tw + 6, 4, R.cave[4]);
      for (let k = 0; k < 4; k++) pb.rect(x + (r() * tw | 0), 230 - th - 2 - (r() * 4 | 0), 3, 3, R.cave[3]);
    }
    // teal light shafts from cracks in the ceiling
    for (const [x0, wd] of [[56, 30], [150, 18], [246, 36], [366, 16]]) {
      for (let y = 0; y < 236; y++) {
        const x = x0 + y * 0.42, fade = 0.42 * (1 - y / 236);
        for (let i = 0; i < wd; i++) { const xx = Math.round(x + i); const v = pb.get(xx, y); const edge = Math.min(i, wd - 1 - i) / 4; if (v && (BAYER[y & 3][xx & 3] + 0.5) / 16 < fade * Math.min(1, edge + 0.3)) pb.px(xx, y, mix(hex32(v), R.teal[3], 0.3)); }
      }
    }
    // ---------- mid ruins: arches and columns ----------
    const mid = new PB(w, h);
    for (const ax of [20, 170, 320]) {
      for (const cx of [ax, ax + 110]) {
        mid.rect(cx, 70, 18, 200, R.ruin[1]); mid.rect(cx, 70, 3, 200, R.ruin[3]); mid.rect(cx + 3, 70, 3, 200, R.ruin[2]); mid.rect(cx + 15, 70, 3, 200, R.ruin[0]);
        for (let y = 80; y < 270; y += 14) { mid.rect(cx, y, 18, 1, R.ruin[0]); mid.px(cx + 7 + (y % 5), y + 5, R.ruin[0]); }
        mid.rect(cx - 3, 66, 24, 6, R.ruin[2]); mid.rect(cx - 3, 66, 24, 1, R.ruin[3]); mid.rect(cx - 3, 71, 24, 1, R.ruin[0]);
        for (let k = 0; k < 10; k++) mid.px(cx + (r() * 18 | 0), 72 + (r() * 30 | 0), R.moss[0]);
      }
      // arch made of wedge stones
      for (let t = 0; t <= 1.0001; t += 0.005) { const a = Math.PI * (1 - t); for (let rr = 49; rr <= 60; rr++) { const x = ax + 64 + Math.cos(a) * rr, y = 72 - Math.sin(a) * rr * 0.78; mid.px(x, y, rr > 58 ? R.ruin[3] : (rr < 51 ? R.ruin[0] : R.ruin[1])); } }
      for (let k = 0; k <= 10; k++) { const a = Math.PI * k / 10; for (let rr = 49; rr <= 60; rr++) mid.px(ax + 64 + Math.cos(a) * rr, 72 - Math.sin(a) * rr * 0.78, R.ruin[0]); }
    }
    // break one arch
    mid.rect(200, 14, 60, 36, 0); for (let i = 0; i < 50; i++) mid.px(200 + r() * 60, 26 + r() * 28, 0);
    // haze: mid plane a little lighter toward the bottom (air)
    pb.draw(mid);
    // hanging roots and vines (near background)
    for (let i = 0; i < 22; i++) {
      let x = r() * w, len = 30 + r() * 80; const col = r() < 0.5 ? R.moss[0] : R.cave[0];
      for (let y = 0; y < len; y++) { x += Math.sin(y * 0.15 + i) * 0.4; pb.px(x, y, col); if (r() < 0.07) { pb.px(x + 1, y, R.moss[1]); pb.px(x - 1, y + 1, R.moss[1]); pb.px(x + 2, y + 1, R.moss[0]); } }
    }
    // hanging chains with a broken cage
    for (const cx of [146, 292]) for (let y = 0; y < 58; y += 3) { pb.rect(cx, y, 2, 2, R.stone[2]); pb.px(cx, y, R.stone[3]); }
    pb.rect(140, 58, 14, 2, R.stone[2]); for (let k = 0; k < 4; k++) pb.rect(140 + k * 4, 60, 1, 14, R.stone[2]); pb.rect(140, 74, 14, 2, R.stone[1]);
    // warm & cool light on the background
    light(pb, 63, 150, 92, R.amber[2], 0.75);
    light(pb, 238, 176, 70, R.amber[2], 0.45);
    light(pb, 456, 186, 70, R.teal[2], 0.7);
    light(pb, 352, 74, 46, R.jelly[2], 0.5);

    // ---------- play layer (16 px tiles) ----------
    const play = new PB(w, h);
    function brick(x, y, top) {
      const q = ((x * 7 + y * 13) >> 4) % 5;
      play.rect(x, y, 16, 16, q === 1 ? R.stone[3] : R.stone[2]);
      play.rect(x, y, 16, 1, R.stone[4]); play.rect(x, y, 1, 16, R.stone[3]); play.rect(x + 15, y + 1, 1, 15, R.stone[1]); play.rect(x + 1, y + 15, 15, 1, R.stone[1]);
      play.px(x + 1, y + 1, R.stone[5]); play.px(x + 2, y + 1, R.stone[4]);
      if (q === 0) { play.line(x + 4, y + 5, x + 7, y + 9, R.stone[1]); play.line(x + 7, y + 9, x + 6, y + 12, R.stone[1]); play.px(x + 5, y + 5, R.stone[4]); }
      if (q === 2) { play.rect(x + 9, y + 3, 4, 3, R.stone[1]); play.rect(x + 9, y + 3, 4, 1, R.stone[3]); }       // chipped hole
      if (q === 3) { play.px(x + 14, y + 14, R.stone[0]); play.px(x + 13, y + 14, R.stone[0]); play.px(x + 14, y + 13, R.stone[0]); } // chipped corner
      if (q === 4) { for (let k = 0; k < 5; k++) play.px(x + 3 + k * 2, y + 11 + (k & 1), R.stone[1]); }
      if (top) {
        play.rect(x, y - 1, 16, 4, R.moss[2]); play.rect(x, y - 1, 16, 1, R.moss[4]); play.rect(x, y, 16, 1, R.moss[3]);
        for (let i = 0; i < 16; i += 2) play.rect(x + i, y + 3, 1, 1 + ((x + i) * 13 % 5), R.moss[1]);
        play.px(x + 3, y - 2, R.moss[3]); play.px(x + 11, y - 3, R.moss[3]); play.px(x + 11, y - 2, R.moss[3]); play.px(x + 7, y - 2, R.moss[4]);
      }
    }
    for (let x = 0; x < 128; x += 16) for (let y = 190; y < 270; y += 16) brick(x, y, y === 190);
    for (let x = 128; x < 480; x += 16) for (let y = 222; y < 270; y += 16) brick(x, y, y === 222);
    for (let x = 270; x < 398; x += 16) brick(x, 120, true);
    for (let y = 72; y < 120; y += 16) { brick(398, y, false); brick(414, y, false); }
    for (let x = 398; x < 480; x += 16) brick(x, 120, true);
    // ambient occlusion: deeper rows darker
    for (const [x0, x1, y0] of [[0, 128, 190], [128, 480, 222], [270, 480, 120]]) {
      const depth = y0 === 120 ? 16 : 80;
      for (let y = y0 + 8; y < y0 + depth; y++) { const t = (y - y0 - 8) / 22; remap(play, x0, y, x1 - x0, 1, DARK, Math.min(1, t)); if (t > 1.6) remap(play, x0, y, x1 - x0, 1, DARK, Math.min(0.6, t - 1.6)); }
    }
    // the breakable wall: cracked blocks with dust spilling
    play.line(402, 76, 410, 92, R.stone[0]); play.line(410, 92, 404, 104, R.stone[0]); play.line(410, 92, 424, 98, R.stone[0]); play.line(424, 98, 428, 114, R.stone[0]);
    play.line(403, 76, 411, 92, R.stone[4]); play.rect(425, 112, 3, 2, R.stone[1]);
    // ledge underside brackets + drips
    for (let x = 278; x < 398; x += 32) { play.poly([[x, 136], [x + 10, 136], [x + 4, 146]], R.stone[1]); play.px(x + 2, 137, R.stone[3]); }
    // sealed ability door (needs the dash): frame + glowing chevrons
    play.rect(432, 150, 48, 72, R.stone[1]); play.rect(436, 154, 40, 68, R.stone[0]);
    play.rect(440, 158, 32, 64, R.teal[0]); play.dith(440, 158, 32, 64, R.teal[0], R.teal[1], 0.25);
    for (const yy of [170, 190]) { for (let k = 0; k < 2; k++) { const x0 = 446 + k * 10; play.line(x0, yy, x0 + 6, yy + 6, R.teal[4]); play.line(x0 + 6, yy + 6, x0, yy + 12, R.teal[4]); play.line(x0 + 1, yy, x0 + 7, yy + 6, R.teal[3]); play.line(x0 + 7, yy + 6, x0 + 1, yy + 12, R.teal[3]); } }
    play.rect(432, 146, 48, 6, R.stone[3]); play.rect(432, 146, 48, 1, R.stone[4]);
    for (const rx of [434, 476]) for (let y = 156; y < 220; y += 10) play.px(rx, y, R.teal[2]);
    // glowing mushrooms by the door
    for (const [mx, mh] of [[420, 5], [425, 3], [414, 4]]) { play.rect(mx, 222 - mh, 1, mh, R.bone[1]); play.rect(mx - 2, 221 - mh, 5, 2, R.teal[3]); play.px(mx - 1, 221 - mh, R.teal[4]); }
    // save shrine: altar + floating crystal
    play.rect(46, 172, 34, 18, R.stone[3]); play.rect(46, 172, 34, 2, R.stone[5]); play.rect(50, 176, 26, 14, R.stone[2]); play.rect(42, 186, 42, 4, R.stone[3]); play.rect(42, 186, 42, 1, R.stone[4]);
    play.rect(54, 179, 18, 1, R.amber[1]); play.rect(54, 183, 18, 1, R.amber[1]); play.px(62, 181, R.amber[3]); play.px(63, 181, R.amber[3]);
    play.poly([[63, 138], [71, 152], [63, 167], [55, 152]], R.amber[3]); play.poly([[63, 138], [63, 167], [71, 152]], R.amber[2]); play.poly([[63, 152], [71, 152], [63, 167]], R.amber[1]);
    play.line(59, 146, 61, 142, R.amber[5]); play.px(60, 150, R.amber[5]); play.px(58, 149, R.amber[4]);
    // story props: a lost adventurer's skull and broken blade by the altar
    play.ell(98, 187, 4, 3.5, R.bone[2]); play.rect(96, 188, 5, 2, R.bone[1]); play.px(97, 186, R.ui[0]); play.px(100, 186, R.ui[0]);
    play.line(108, 189, 113, 175, R.stone[4]); play.line(109, 189, 114, 175, R.stone[5]); play.rect(106, 183, 7, 1, R.amber[1]);
    // pebbles and a cracked pot on the floor
    play.ell(372, 218, 5, 5, R.wst[2]); play.rect(367, 218, 11, 4, R.wst[2]); play.rect(369, 213, 7, 1, R.wst[3]); play.line(373, 215, 376, 221, R.wst[0]); play.px(368, 216, R.wst[3]);
    for (const [px, py] of [[150, 221], [196, 221], [262, 221], [395, 221], [26, 189]]) { play.rect(px, py, 2, 1, R.stone[4]); play.px(px + 2, py, R.stone[2]); }
    // warm light from the shrine and the blade on the stone; teal from the door
    const WM = {}; R.stone.forEach((c, i) => WM[c] = R.wst[Math.max(0, Math.min(4, i - 1))]);
    const TM = {}; R.stone.forEach((c, i) => TM[c] = R.tst[Math.max(0, Math.min(3, i - 1))]);
    remap(play, 0, 120, 160, 150, WM, 1, (x, y) => { const d = Math.hypot(x - 63, (y - 160) * 1.3) / 80; return (BAYER[y & 3][x & 3] + 0.5) / 16 < 1.4 * (1 - d); });
    remap(play, 170, 200, 130, 70, WM, 1, (x, y) => { const d = Math.hypot(x - 238, (y - 210) * 1.6) / 62; return (BAYER[y & 3][x & 3] + 0.5) / 16 < 1.1 * (1 - d); });
    remap(play, 380, 120, 100, 150, TM, 1, (x, y) => { const d = Math.hypot(x - 456, (y - 196) * 1.4) / 64; return (BAYER[y & 3][x & 3] + 0.5) / 16 < 1.2 * (1 - d); });
    const playO = play.outline(c => mix(hex32(c), '#04050a', 0.65));
    pb.draw(playO);
    // contact shadows on the floor
    const shadow = (cx, cy, rx, ry) => remap(pb, Math.floor(cx - rx), Math.floor(cy - ry), Math.ceil(rx * 2) + 1, Math.ceil(ry * 2) + 1, DARK, 1, (x, y) => ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 < 1);
    const hx = 214, hy = 222, bx = 322, by = 222, jx = 352, jy = 72;
    shadow(hx - 4, hy, 20, 2.5); shadow(hx + 2, hy, 12, 1.5);
    shadow(bx - 2, by, 26, 2.5);
    shadow(352, 121, 10, 1.5);
    shadow(88, 190, 8, 1.5); // altar cast shadow to the right

    // ---------- actors ----------
    const act = new PB(w, h);
    // hero (feet at hx,hy), ~56 px tall, ready stance swinging an ember blade
    // cape (billowing back), with fold lines
    act.poly([[hx - 6, hy - 42], [hx - 24, hy - 38], [hx - 36, hy - 24], [hx - 38, hy - 10], [hx - 30, hy - 14], [hx - 26, hy - 4], [hx - 18, hy - 10], [hx - 12, hy - 4], [hx - 6, hy - 14]], R.cloak[1]);
    act.poly([[hx - 24, hy - 38], [hx - 36, hy - 24], [hx - 30, hy - 28], [hx - 20, hy - 34]], R.cloak[2]);
    act.line(hx - 14, hy - 36, hx - 26, hy - 8, R.cloak[0]); act.line(hx - 10, hy - 34, hx - 16, hy - 12, R.cloak[0]); act.line(hx - 22, hy - 34, hx - 34, hy - 14, R.cloak[0]);
    // legs in a wide stance
    act.poly([[hx - 7, hy - 18], [hx - 1, hy - 18], [hx - 9, hy - 4], [hx - 15, hy - 4]], R.cloak[0]); act.rect(hx - 17, hy - 4, 10, 4, R.stone[0]); act.rect(hx - 17, hy - 4, 10, 1, R.stone[2]);
    act.poly([[hx + 1, hy - 18], [hx + 7, hy - 18], [hx + 11, hy - 4], [hx + 5, hy - 4]], R.cloak[1]); act.rect(hx + 4, hy - 4, 11, 4, R.stone[1]); act.rect(hx + 4, hy - 4, 11, 1, R.stone[3]);
    act.rect(hx + 3, hy - 12, 6, 2, R.cloak[0]);
    // tunic with a belt and buckle
    act.poly([[hx - 8, hy - 35], [hx + 7, hy - 35], [hx + 9, hy - 16], [hx - 10, hy - 16]], R.cloak[2]);
    act.poly([[hx + 3, hy - 35], [hx + 7, hy - 35], [hx + 9, hy - 16], [hx + 4, hy - 16]], R.cloak[1]);
    act.line(hx - 4, hy - 30, hx - 6, hy - 17, R.cloak[1]);
    act.rect(hx - 9, hy - 22, 18, 3, R.amber[1]); act.rect(hx - 1, hy - 22, 3, 3, R.amber[3]); act.px(hx, hy - 21, R.amber[5]);
    act.rect(hx - 9, hy - 19, 4, 5, R.wst[2]); act.rect(hx - 9, hy - 19, 4, 1, R.wst[3]); // pouch
    // shoulder mantle
    act.poly([[hx - 12, hy - 39], [hx + 9, hy - 39], [hx + 12, hy - 29], [hx - 14, hy - 28]], R.cloak[3]);
    act.rect(hx - 12, hy - 39, 21, 1, R.cloak[4]); act.line(hx - 4, hy - 38, hx - 6, hy - 29, R.cloak[2]); act.line(hx + 3, hy - 38, hx + 4, hy - 29, R.cloak[2]);
    // hood with a long tip, shadowed face inside, bright eyes
    act.ell(hx, hy - 46, 10, 9.5, R.cloak[3]); act.poly([[hx - 6, hy - 52], [hx - 18, hy - 60], [hx - 12, hy - 50], [hx - 9, hy - 44]], R.cloak[3]);
    act.poly([[hx - 18, hy - 60], [hx - 12, hy - 50], [hx - 13, hy - 55]], R.cloak[4]);
    act.ell(hx + 4, hy - 45, 5.5, 6.5, R.skin[2]); act.rect(hx + 1, hy - 52, 9, 3, R.cloak[1]); act.rect(hx - 1, hy - 50, 3, 9, R.cloak[1]);
    act.rect(hx + 1, hy - 49, 9, 1, R.skin[1]);
    act.rect(hx + 5, hy - 47, 2, 3, R.ui[0]); act.px(hx + 5, hy - 47, R.ui[5]); // eye with a glint
    act.rect(hx + 8, hy - 47, 1, 2, R.ui[0]);
    act.px(hx + 7, hy - 42, R.skin[1]); act.px(hx + 8, hy - 42, R.skin[1]);
    // arm + blade raised forward
    act.poly([[hx + 4, hy - 37], [hx + 10, hy - 37], [hx + 18, hy - 29], [hx + 13, hy - 25]], R.cloak[2]);
    act.line(hx + 7, hy - 35, hx + 14, hy - 27, R.cloak[3]);
    act.rect(hx + 14, hy - 31, 5, 5, R.skin[2]); act.px(hx + 14, hy - 31, R.skin[3]);
    act.rect(hx + 11, hy - 32, 10, 3, R.amber[1]); act.rect(hx + 11, hy - 32, 10, 1, R.amber[2]);
    for (let i = 0; i < 28; i++) { const y = hy - 32 - i * 0.9; act.px(hx + 19 + i, y + 1, R.amber[2]); act.px(hx + 19 + i, y, R.amber[4]); act.px(hx + 20 + i, y, R.amber[3]); act.px(hx + 19 + i, y - 1, R.amber[5]); }
    // crawler beetle enemy: plated shell, glowing eye
    for (let i = 0; i < 3; i++) { act.line(bx - 12 + i * 10, by - 8, bx - 16 + i * 10, by - 1, R.bug[0]); act.line(bx - 16 + i * 10, by - 1, bx - 19 + i * 10, by, R.bug[1]); act.line(bx - 10 + i * 10, by - 8, bx - 8 + i * 10, by - 1, R.bug[0]); }
    act.ell(bx, by - 12, 21, 11, R.bug[2]); act.ell(bx - 3, by - 14, 16, 8, R.bug[3]); act.ell(bx - 7, by - 17, 9, 4, R.bug[4]); act.rect(bx - 10, by - 20, 6, 1, R.bug[5]);
    act.rect(bx - 21, by - 11, 42, 4, R.bug[1]); act.rect(bx - 21, by - 11, 42, 1, R.bug[2]);
    for (const sx of [-6, 4, 13]) act.line(bx + sx, by - 22, bx + sx + 2, by - 11, R.bug[1]);
    for (let i = 0; i < 4; i++) { act.poly([[bx - 14 + i * 8, by - 20], [bx - 10 + i * 8, by - 30], [bx - 6 + i * 8, by - 20]], R.bug[3]); act.line(bx - 13 + i * 8, by - 21, bx - 10 + i * 8, by - 29, R.bug[5]); }
    act.ell(bx - 22, by - 9, 7, 6, R.bug[1]); act.ell(bx - 23, by - 11, 4, 3, R.bug[2]);
    act.rect(bx - 27, by - 12, 4, 3, R.amber[4]); act.px(bx - 26, by - 12, R.amber[5]);
    act.line(bx - 27, by - 6, bx - 32, by - 2, R.bug[0]); act.line(bx - 24, by - 15, bx - 30, by - 21, R.bug[1]); act.px(bx - 31, by - 22, R.bug[4]);
    // floating lantern-jelly enemy
    for (let i = 0; i < 5; i++) { for (let y = 0; y < 24; y++) act.px(jx - 9 + i * 4.5 + Math.sin(y * 0.4 + i) * 1.5, jy + 6 + y, y % 5 === 0 ? R.jelly[3] : R.jelly[1]); }
    act.ell(jx, jy, 14, 11, R.jelly[1]); act.ell(jx - 1, jy - 1, 13, 10, R.jelly[2]); act.rect(jx - 14, jy, 29, 6, R.jelly[2]); act.ell(jx - 4, jy - 4, 7, 4, R.jelly[3]); act.rect(jx - 7, jy - 7, 4, 1, R.jelly[4]);
    act.ell(jx, jy + 2, 4.5, 4.5, R.teal[3]); act.ell(jx - 0.5, jy + 1.5, 2, 2, R.teal[4]);
    for (let i = 0; i < 6; i++) act.poly([[jx - 14 + i * 5, jy + 6], [jx - 12 + i * 5, jy + 10], [jx - 10 + i * 5, jy + 6]], R.jelly[2]);
    // rim lights: cool teal from the shafts above, warm from the blade/shrine on the left
    act.rim(c => mix(c, R.teal[4], 0.4), 0, -1);
    act.rim(c => mix(c, R.amber[4], 0.45), -1, 0);
    const actO = act.outline(c => mix(hex32(c), '#04050a', 0.72));
    // swing arc trail behind the blade
    for (let a = -2.5; a < -0.74; a += 0.006) {
      const t = (a + 2.5) / 1.76, th = 1 + t * t * 6; // crescent: thin tail, thick near the blade
      for (let k = 0; k < th; k++) { const rr = 41 - k; const x = hx + 16 + Math.cos(a) * rr, y = hy - 30 + Math.sin(a) * rr; pb.px(x, y, k === 0 ? R.amber[5] : (k < th * 0.5 ? R.amber[4] : R.amber[3])); }
    }
    pb.draw(actO);
    // ---------- particles ----------
    light(pb, hx + 30, hy - 44, 22, R.amber[4], 0.35);
    for (let i = 0; i < 26; i++) { const x = r() * w, y = 20 + r() * 190; if (Math.abs(x - hx) < 60 && Math.abs(y - 190) < 50) continue; pb.px(x, y, r() < 0.6 ? R.teal[3] : R.amber[4]); }
    for (let i = 0; i < 12; i++) { const a = r() * 6.28, d = 6 + r() * 26; pb.px(63 + Math.cos(a) * d, 152 + Math.sin(a) * d * 1.2, r() < 0.5 ? R.amber[4] : R.amber[5]); }
    for (let i = 0; i < 9; i++) pb.px(hx + 34 + r() * 26, hy - 66 + r() * 30, r() < 0.5 ? R.amber[5] : R.amber[3]); // sparks off the blade
    for (const [dx, dy] of [[-22, -2], [-19, -4], [16, -2], [19, -3], [-25, -1]]) pb.px(hx + dx, hy + dy, R.bone[1]);                  // dust at the feet
    for (let i = 0; i < 8; i++) pb.px(400 + r() * 30, 78 + r() * 44, R.stone[4]); // grit falling from the cracked wall
    // ---------- foreground silhouettes ----------
    const fg = '#04050a', fg2 = R.cave[1];
    pb.poly([[0, 270], [0, 214], [10, 220], [20, 232], [34, 246], [46, 262], [52, 270]], fg);
    pb.poly([[480, 270], [480, 226], [468, 234], [456, 248], [444, 262], [438, 270]], fg);
    for (let i = 0; i < 9; i++) { const x = i * 9; pb.poly([[x, 0], [x + 6, 0], [x + 3, 12 + (i * 37 % 16)]], fg); pb.px(x + 2, 2, fg2); }
    for (let i = 0; i < 7; i++) { const x = 420 + i * 9; pb.poly([[x, 0], [x + 7, 0], [x + 3, 6 + (i * 23 % 10)]], fg); }
    // dark grass and rubble along the bottom edge (closest plane)
    for (let x = 40; x < 446; x += 4) { const hh = 2 + ((x * 29) % 7); if (x > 150 && x < 300 && hh > 4) continue; pb.poly([[x, 271], [x + 2, 270 - hh], [x + 4, 271]], fg); }
    pb.ell(120, 272, 26, 8, fg); pb.ell(380, 273, 34, 9, fg); pb.ell(372, 266, 6, 3, fg2);
    // ---------- HUD ----------
    // backing plate (bevelled, matching the stone)
    pb.rect(6, 6, 86, 46, R.ui[0]); pb.rect(7, 7, 84, 44, R.ui[1]); pb.rect(7, 7, 84, 1, R.ui[3]); pb.rect(7, 50, 84, 1, R.ui[0]);
    for (const [cx, cy] of [[9, 9], [88, 9], [9, 48], [88, 48]]) pb.px(cx, cy, R.ui[4]);
    // health cells (hexagons), 4 of 5 full
    for (let i = 0; i < 5; i++) {
      const x = 12 + i * 15, y = 11; const full = i < 4;
      const hex = [[x, y + 3], [x + 5, y], [x + 10, y + 3], [x + 10, y + 9], [x + 5, y + 12], [x, y + 9]];
      pb.poly(hex.map(([a, b]) => [a - 1, b - 1]), R.ui[0]); pb.poly(hex.map(([a, b]) => [a + 1, b + 1]), R.ui[0]);
      pb.poly(hex, full ? R.hp[2] : R.ui[2]); if (full) { pb.poly([[x + 1, y + 4], [x + 5, y + 1], [x + 5, y + 5]], R.hp[3]); pb.rect(x + 2, y + 9, 7, 2, R.hp[1]); } else pb.rect(x + 3, y + 5, 5, 3, R.ui[1]);
    }
    // soul / magic bar
    pb.rect(12, 29, 74, 6, R.ui[0]); pb.rect(13, 30, 52, 4, R.teal[2]); pb.rect(13, 30, 52, 1, R.teal[4]); pb.rect(13, 33, 52, 1, R.teal[1]); pb.rect(65, 30, 20, 4, R.ui[2]);
    for (let x = 25; x < 85; x += 12) pb.px(x, 33, R.ui[0]);
    pb.poly([[14, 42], [18, 38], [22, 42], [18, 46]], R.amber[3]); pb.px(17, 40, R.amber[5]); ptext(pb, '1284', 26, 40, R.ui[5], 1, R.ui[0]);
    // minimap with frame, rivets and area name
    const mx = 376, my = 6;
    pb.rect(mx, my, 98, 64, R.ui[0]); pb.rect(mx + 1, my + 1, 96, 62, R.stone[1]); pb.rect(mx + 1, my + 1, 96, 1, R.stone[3]); pb.rect(mx + 3, my + 3, 92, 50, R.ui[1]);
    for (const [cx, cy] of [[mx + 2, my + 2], [mx + 95, my + 2], [mx + 2, my + 61], [mx + 95, my + 61]]) pb.px(cx, cy, R.stone[4]);
    const rooms = ['..##.#..', '.####.#.', '##@###..', '.#..###.', '.#...#..'];
    rooms.forEach((row, j) => [...row].forEach((ch, i) => {
      if (ch === '.') return; const x = mx + 8 + i * 10, y = my + 6 + j * 9;
      pb.rect(x, y, 9, 8, ch === '@' ? R.amber[3] : R.ui[3]); pb.rect(x, y, 9, 1, ch === '@' ? R.amber[4] : R.ui[4]);
      if (ch === '@') { pb.rect(x + 3, y + 3, 3, 3, R.ui[5]); }
    }));
    pb.rect(mx + 8 + 5 * 10 + 9, my + 6 + 3 * 9 + 3, 1, 3, R.teal[3]); // gated door marker
    pb.rect(mx + 68, my + 6 + 1 * 9 + 2, 3, 3, R.amber[4]);             // save marker
    ptext(pb, 'SUNKEN NAVE', mx + 49 - ptextW('SUNKEN NAVE') / 2, my + 55, R.ui[4], 1, R.ui[0]);
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
