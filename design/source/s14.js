// Style 14 Isometric pixel art. 480x270 base, 4x nearest. 2:1 diamond tiles (32x16), cube blocks 16 px tall, painter's order,
// light from the top-left (top face lightest, left face mid, right face darkest), 1 px dark outlines, 32-colour palette.
// Outlines come from a depth buffer: a line goes only where a nearer surface ends in front of a farther one (silhouettes),
// so terrace edges join into clean blocks; inside a block the faces are told apart by value only.
GENRES['14'] = {
  draw(ctx) {
    const BW = 480, BH = 270, pb = new PB(BW, BH), r = RNG(1414);
    const OL = '#1e1428';
    const SKY = ['#181838', '#262456', '#3e2e6c', '#6a3c78', '#a8507a', '#e0866a'];
    const HILLS = ['#4a3a72', '#3a3062', '#2a2650'];
    const GRASS = { top: '#68ac54', top2: '#58984a', hi: '#92cc68', dark: '#3e7a3a' };
    const DIRT = { left: '#a8703e', right: '#74482e', hi: '#c88a52' };
    const STONE = { top: '#cfc6be', hi: '#ece4da', left: '#988e94', right: '#62596c' };
    const MOON = ['#f6f0d8', '#d8ccb0'], GLOW = '#fff6c8', GOLD = '#ffe27a', AMBER = '#e0a030';
    const BLUE = ['#2e5e86', '#3e7eaa', '#5aa2c8'], SKIN = '#f2c8a0', RED = '#d8402e', FOX = '#e8742a';
    const PAL = [OL, ...SKY, ...HILLS, ...Object.values(GRASS), ...Object.values(DIRT), ...Object.values(STONE), ...MOON, GLOW, GOLD, AMBER, ...BLUE, SKIN, RED, FOX];
    if (PAL.length > 32) throw new Error('palette too big: ' + PAL.length);

    // ---------- sky: dithered bands (no smooth gradients) ----------
    pb.vgrad(0, 0, BW, 150, SKY);
    for (let i = 0; i < 60; i++) { const x = Math.floor(r() * BW), y = Math.floor(r() * 110); pb.px(x, y, r() < 0.3 ? GLOW : MOON[1]); }
    for (const [x, y] of [[150, 22], [244, 14], [306, 40], [420, 18], [130, 70], [360, 70]]) { pb.px(x, y, GLOW); for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) pb.px(x + dx, y + dy, MOON[1]); }
    // moon (top-left), lit from the top-left like everything else
    pb.glowD(64, 50, 34, [SKY[2], SKY[3]], 0.45);
    pb.disc(64, 50, 20, MOON[1]); pb.disc(61, 47, 18, MOON[0]); pb.disc(58, 44, 9, GLOW);
    for (const [x, y, rr] of [[70, 56, 3], [56, 58, 2], [72, 42, 2]]) pb.disc(x, y, rr, MOON[1]);
    pb.ring(64, 50, 21, OL);

    // ---------- distant hills behind the island (3 layers, parallax) ----------
    const ridge = (base, amp, f1, ph) => x => Math.round(base - Math.abs(Math.sin(x * f1 + ph)) * amp - Math.sin(x * f1 * 2.7 + ph) * amp * 0.25);
    [[ridge(120, 26, 0.012, 0.5), HILLS[0]], [ridge(140, 22, 0.017, 1.9), HILLS[1]], [ridge(158, 18, 0.011, 3.1), HILLS[2]]].forEach(([f, c]) => { for (let x = 0; x < BW; x++) pb.rect(x, f(x), 1, BH, c); });

    // ---------- the iso world: height map ----------
    const N = 16, OX = 240, OY = 104;
    const Hm = []; for (let i = 0; i < N; i++) { Hm.push([]); for (let j = 0; j < N; j++) Hm[i].push(1); }
    // the hill: a clean stepped mound (square terraces) around a 3x2 plateau where the wanderer and the fox stand
    const CI = 7, CJ = 10, P0 = [CI - 1, CI + 1], P1 = [CJ - 1, CJ];
    for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) {
      const di = Math.max(0, P0[0] - i, i - P0[1]), dj = Math.max(0, P1[0] - j, j - P1[1]), d = Math.max(di, dj);
      Hm[i][j] = 1 + Math.max(0, 3 - d);
    }
    for (const [i, j] of [[0, 0], [1, 0], [0, 1], [0, 2], [2, 0], [3, 0], [0, 3]]) Hm[i][j] = 0; // ragged far corner
    const TOWER = { '10,3': 9, '11,3': 7, '10,4': 8, '11,4': 6 };
    for (const k in TOWER) { const [i, j] = k.split(',').map(Number); Hm[i][j] = TOWER[k]; }
    const isStone = (i, j, h) => TOWER[i + ',' + j] !== undefined && h >= 1;
    const H = (i, j) => (i < 0 || j < 0 || i >= N || j >= N) ? 0 : Hm[i][j];
    const sx = (i, j) => OX + (i - j) * 16, sy = (i, j, h) => OY + (i + j) * 8 - h * 16;

    // depth (nearness to the camera, D = u + v + height) and face type per pixel
    const DB = new Float32Array(BW * BH).fill(-1e9), TY = new Uint8Array(BW * BH); // TY: 1 grass top, 2 wall, 3 stone top
    function face(pts, col, dfn, type) {
      const c = c32(col); let minX = 1e9, maxX = -1e9, minY = 1e9, maxY = -1e9;
      for (const [x, y] of pts) { minX = Math.min(minX, x); maxX = Math.max(maxX, x); minY = Math.min(minY, y); maxY = Math.max(maxY, y); }
      for (let y = Math.max(0, Math.floor(minY)); y <= Math.min(BH - 1, Math.ceil(maxY)); y++) for (let x = Math.max(0, Math.floor(minX)); x <= Math.min(BW - 1, Math.ceil(maxX)); x++) {
        const px = x + 0.5, py = y + 0.5; let ins = false;
        for (let a = 0, b = pts.length - 1; a < pts.length; b = a++) { const [xi, yi] = pts[a], [xj, yj] = pts[b]; if ((yi > py) !== (yj > py) && px < (xj - xi) * (py - yi) / (yj - yi) + xi) ins = !ins; }
        if (ins) { const k = y * BW + x; pb.d[k] = c; DB[k] = dfn(px, py); TY[k] = type; }
      }
    }
    // paint inside a face only (keeps texture marks from spilling onto other surfaces)
    const mark = (x, y, col, type) => { x = Math.round(x); y = Math.round(y); if (x < 0 || y < 0 || x >= BW || y >= BH) return; const k = y * BW + x; if (TY[k] === type) pb.d[k] = c32(col); };

    function block(i, j, h) {
      const st = isStone(i, j, h), x = sx(i, j), y = sy(i, j, h + 1); // y = top vertex of the block's top face
      const topFace = h === H(i, j) - 1, left = H(i, j + 1) <= h, right = H(i + 1, j) <= h;
      const sL = X => (X - OX) / 16 + 2 * j + 2, sR = X => 2 * i + 2 - (X - OX) / 16;
      if (left) {
        face([[x - 16, y + 8], [x, y + 16], [x, y + 32], [x - 16, y + 24]], st ? STONE.left : DIRT.left, (X, Y) => 1.5 * sL(X) - (Y - OY) / 16, 2);
        // block seams: a darker line along the bottom of the course and at the block's left side (inside the face)
        for (let k = 1; k < 16; k++) pb.px(x - 16 + k, y + 23 + Math.round(k / 2), st ? STONE.right : DIRT.right);
        if (!st) for (let k = 0; k < 4; k++) { const rr = RNG(i * 13 + j * 7 + h * 3 + k); pb.px(x - 13 + Math.floor(rr() * 11), y + 15 + Math.floor(rr() * 9) + Math.round(k), DIRT.right); }
        if (st) { pb.line(x - 9, y + 12, x - 9, y + 19, STONE.right); pb.line(x - 4, y + 22, x - 4, y + 28, STONE.right); pb.line(x - 15, y + 15, x - 1, y + 22, STONE.right); }
      }
      if (right) {
        face([[x, y + 16], [x + 16, y + 8], [x + 16, y + 24], [x, y + 32]], st ? STONE.right : DIRT.right, (X, Y) => 1.5 * sR(X) - (Y - OY) / 16, 2);
        for (let k = 0; k < 15; k++) pb.px(x + k, y + 31 - Math.round(k / 2), st ? HILLS[1] : HILLS[1]);
        if (st) { pb.line(x + 8, y + 12, x + 8, y + 19, HILLS[1]); pb.line(x + 4, y + 22, x + 4, y + 28, HILLS[1]); pb.line(x + 1, y + 22, x + 15, y + 15, HILLS[1]); }
      }
      if (left && right) pb.line(x, y + 17, x, y + 30, st ? STONE.hi : DIRT.hi); // the lit vertical corner
      if (topFace) {
        const T = st ? 3 : 1;
        face([[x, y], [x + 16, y + 8], [x, y + 16], [x - 16, y + 8]], st ? STONE.top : GRASS.top, (X, Y) => (Y - OY) / 8 + 3 * (h + 1), T);
        const rr = RNG(i * 97 + j * 31 + h);
        for (let k = 0; k < 5; k++) { const u = rr(), v = rr(); mark(x + (u - v) * 13, y + 8 + (u + v - 1) * 6.5, st ? STONE.left : GRASS.top2, T); }
        if (!st) for (let k = 0; k < 2; k++) { const u = rr(), v = rr(); mark(x + (u - v) * 12, y + 7 + (u + v - 1) * 6, GRASS.hi, T); }
        // the front edges catch the light
        if (left) pb.line(x - 15, y + 8, x - 1, y + 15, st ? STONE.hi : GRASS.hi);
        if (right) pb.line(x + 1, y + 15, x + 15, y + 8, st ? STONE.hi : GRASS.top2);
        // grass overhang: the top 2-3 px of a grass block's walls stay green (ragged)
        if (!st && left) for (let k = 0; k < 16; k++) pb.rect(x - 16 + k, y + 9 + Math.round(k / 2), 1, 2 + ((k * 7 + i) % 3 === 0 ? 1 : 0), GRASS.top2);
        if (!st && right) for (let k = 0; k < 16; k++) pb.rect(x + k, y + 17 - Math.round(k / 2), 1, 2 + ((k * 5 + j) % 3 === 0 ? 1 : 0), GRASS.dark);
      }
    }
    // painter's order: back diagonal to front, low to high
    for (let s = 0; s <= 2 * (N - 1); s++) for (let i = Math.max(0, s - N + 1); i <= Math.min(N - 1, s); i++) { const j = s - i; for (let h = 0; h < H(i, j); h++) block(i, j, h); }

    // ---------- shading passes on the finished terrain ----------
    // ambient occlusion: grass right below a wall (the concave crease) gets one darker step
    const T0 = new Uint8Array(TY);
    for (let y = 1; y < BH; y++) for (let x = 0; x < BW; x++) { const k = y * BW + x; if (T0[k] !== 1) continue; if (T0[k - BW] === 2 || (y > 1 && T0[k - 2 * BW] === 2 && (x & 1))) pb.d[k] = c32(GRASS.top2); }
    // the tower's cast shadow (light from the top-left -> shadow to the bottom-right on the grass), dithered
    { const bx = sx(11, 4), by = sy(11, 4, 1) + 16; const sh = [[bx - 16, by - 8], [bx + 6, by - 20], [bx + 70, by + 10], [bx + 40, by + 26]];
      for (let y = 0; y < BH; y++) for (let x = 0; x < BW; x++) { const k = y * BW + x; if (TY[k] !== 1) continue; let ins = false; for (let a = 0, b = 3; a < 4; b = a++) { const [xi, yi] = sh[a], [xj, yj] = sh[b]; if ((yi > y + 0.5) !== (yj > y + 0.5) && x + 0.5 < (xj - xi) * (y + 0.5 - yi) / (yj - yi) + xi) ins = !ins; } if (ins && ((x + y) & 1 || pb.d[k] === c32(GRASS.top2))) pb.d[k] = c32(GRASS.dark); } }
    // outlines: a pixel that ends a nearer surface in front of a farther one (or the sky) becomes the outline colour
    const ol = [];
    for (let y = 0; y < BH; y++) for (let x = 0; x < BW; x++) { const k = y * BW + x, d = DB[k]; if (d < -1e8) continue;
      if ((x > 0 && DB[k - 1] < d - 0.7) || (x < BW - 1 && DB[k + 1] < d - 0.7) || (y > 0 && DB[k - BW] < d - 0.7) || (y < BH - 1 && DB[k + BW] < d - 0.7)) ol.push(k); }
    for (const k of ol) pb.d[k] = c32(OL);

    // ---------- tower windows and door, drawn on the front walls ----------
    { const x = sx(10, 4), y = sy(10, 4, 6); // lit window, left wall of (10,4)
      pb.poly([[x - 11, y + 12], [x - 6, y + 14], [x - 6, y + 22], [x - 11, y + 20]], GOLD); pb.line(x - 11, y + 12, x - 6, y + 14, OL); pb.line(x - 12, y + 12, x - 12, y + 21, OL); pb.line(x - 5, y + 14, x - 5, y + 23, OL); pb.px(x - 9, y + 16, GLOW); pb.line(x - 11, y + 21, x - 6, y + 23, STONE.hi);
      const x2 = sx(11, 4), y2 = sy(11, 4, 2); // door on the right wall base
      pb.poly([[x2 + 4, y2 + 12], [x2 + 11, y2 + 9], [x2 + 11, y2 + 24], [x2 + 4, y2 + 28]], SKY[0]); pb.line(x2 + 4, y2 + 12, x2 + 11, y2 + 9, OL); pb.line(x2 + 3, y2 + 12, x2 + 3, y2 + 28, OL);
      const x3 = sx(11, 3), y3 = sy(11, 3, 4); // small dark window, right wall
      pb.poly([[x3 + 6, y3 + 13], [x3 + 10, y3 + 11], [x3 + 10, y3 + 18], [x3 + 6, y3 + 20]], SKY[0]);
      // cracks and moss on the tower
      for (const [a, b] of [[[x - 4, y + 30], [x - 2, y + 36]], [[x - 2, y + 36], [x - 5, y + 42]], [[x3 + 12, y3 + 24], [x3 + 10, y3 + 30]]]) pb.line(a[0], a[1], b[0], b[1], HILLS[1]);
      for (let k = 0; k < 14; k++) { const xx = x - 15 + (k % 7) * 2 + (k > 6 ? 1 : 0), yy = sy(10, 4, 2) + 24 + Math.floor(k / 7) * 2 + Math.round((k % 7)); pb.px(xx, yy, GRASS.top2); }
    }

    // ---------- sprites: drawn small as text, then scaled 2x and cleaned so every pixel stays one pixel ----------
    // scale2x (EPX) keeps diagonals stepping 1 px, then the doubled outline is thinned back to 1 px.
    function up2(rows) {
      const w = rows[0].length, h = rows.length, at = (x, y) => (x < 0 || y < 0 || x >= w || y >= h) ? '.' : rows[y][x];
      const G = []; for (let y = 0; y < h * 2; y++) G.push(new Array(w * 2).fill('.'));
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const P = at(x, y), A = at(x, y - 1), B = at(x + 1, y), C = at(x - 1, y), D = at(x, y + 1);
        G[2 * y][2 * x] = (C === A && C !== D && A !== B) ? A : P; G[2 * y][2 * x + 1] = (A === B && A !== C && B !== D) ? B : P;
        G[2 * y + 1][2 * x] = (D === C && D !== B && C !== A) ? C : P; G[2 * y + 1][2 * x + 1] = (B === D && B !== A && D !== C) ? D : P;
      }
      const g = (x, y) => (x < 0 || y < 0 || x >= w * 2 || y >= h * 2) ? '.' : G[y][x];
      const touchT = (x, y) => { for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) if ((dx || dy) && g(x + dx, y + dy) === '.') return true; return false; };
      const out = G.map(row => row.slice());
      for (let y = 0; y < h * 2; y++) for (let x = 0; x < w * 2; x++) {
        if (G[y][x] !== '0' || touchT(x, y)) continue;
        let done = false;
        for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const n = g(x + dx, y + dy), o = g(x - dx, y - dy); if (n !== '0' && n !== '.' && o === '0' && touchT(x - dx, y - dy)) { out[y][x] = n; done = true; break; } }
        if (done) continue;
        const L = g(x - 1, y), T = g(x, y - 1), R = g(x + 1, y), Bm = g(x, y + 1);
        if ((L !== '0' && L !== '.') || (T !== '0' && T !== '.')) continue; // internal line: keep its left/top half
        if (R !== '0' && R !== '.') out[y][x] = R; else if (Bm !== '0' && Bm !== '.') out[y][x] = Bm;
      }
      return out.map(row => row.join(''));
    }
    const sprite = (rows, map, ox, oy) => rows.forEach((row, jj) => [...row].forEach((ch, ii) => { if (ch !== '.') pb.px(ox + ii, oy + jj, map[ch]); }));
    const WMAP = { '0': OL, '1': BLUE[0], '2': BLUE[1], '6': BLUE[2], '3': SKIN, '4': RED, '7': HILLS[1] };
    const WROWS = up2([
      '....000.........',
      '....06200.......',
      '.....06220......',
      '.....062220.....',
      '....06222330....',
      '....06223030....',
      '....06222330....',
      '....00222330....',
      '..0440022200....',
      '.044440622220...',
      '0444006222222330',
      '.000.0622222100.',
      '.....06222210...',
      '....0622222110..',
      '....0622122110..',
      '...06221222110..',
      '...06221222110..',
      '...00222222100..',
      '....00000000....',
      '....070..070....',
      '...070....070...',
      '..0000....0000..',
    ]);
    const FMAP = { '0': OL, '2': FOX, '3': MOON[0], '1': DIRT.right };
    const FROWS = up2([
      '............0.0...',
      '...........02020..',
      '.000.......022220.',
      '03330......0220220',
      '023330000002222220',
      '.0222222222223300.',
      '..02222222222330..',
      '...022222223330...',
      '....01.01..10.10..',
      '....00.00..00.00..',
    ]);
    const shadowD = (cx, cy, rx, ry) => { for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) { const dx = (x + 0.5 - cx) / rx, dy = (y + 0.5 - cy) / ry; if (dx * dx + dy * dy <= 1 && ((x + y) & 1 || dx * dx + dy * dy < 0.45)) pb.px(x, y, GRASS.dark); } };
    const tileTop = (i, j) => [sx(i, j), sy(i, j, H(i, j)) + 8]; // centre of a tile's top face

    // small things on tiles (behind the characters in painter's order)
    for (let k = 0; k < 22; k++) { const i = Math.floor(r() * N), j = Math.floor(r() * N); if (TOWER[i + ',' + j] !== undefined || (i >= P0[0] && i <= P0[1] && j >= P1[0] && j <= P1[1]) || H(i, j) === 0) continue; const c = r() < 0.5 ? MOON[0] : GOLD, ou = Math.round((r() - 0.5) * 12), ov = Math.round((r() - 0.5) * 4); const [x, y] = tileTop(i, j); pb.px(x + ou, y + ov - 1, c); pb.px(x + ou, y + ov, GRASS.dark); }
    for (const [i, j] of [[13, 4], [12, 6], [9, 5]]) { const [x, y] = tileTop(i, j); pb.rect(x - 3, y - 2, 6, 3, STONE.top); pb.rect(x - 3, y + 1, 6, 1, STONE.right); pb.px(x - 3, y - 2, STONE.hi); pb.rect(x - 4, y - 2, 1, 3, OL); pb.rect(x + 3, y - 2, 1, 3, OL); pb.rect(x - 3, y - 3, 6, 1, OL); pb.rect(x - 3, y + 2, 6, 1, OL); pb.px(x + 4, y + 2, GRASS.dark); pb.px(x + 5, y + 2, GRASS.dark); }

    // lantern light on the plateau grass (dithered falloff), before the characters
    const [hx, hy] = tileTop(CI, CJ - 0);
    const onGrass = v => v === c32(GRASS.top) || v === c32(GRASS.top2);
    pb.glowD(hx + 16, hy - 6, 44, [GRASS.top, GRASS.hi], 0.55, onGrass);
    // wanderer on the plateau (feet on the tile centre), lantern forward; short shadow to the bottom-right
    { const ox = hx - 14, oy = hy - 43;
      shadowD(hx + 4, hy + 1, 15, 3.2);
      sprite(WROWS, WMAP, ox, oy);
      // 1-px details on top of the 2x sprite: eye with a glint, cheek, hood rim light, scarf edge
      pb.rect(ox + 20, oy + 10, 1, 3, OL); pb.px(ox + 22, oy + 15, RED); // cheek
      for (const [x, y] of [[9, 2], [10, 4], [11, 6], [12, 8]]) pb.px(ox + x, oy + y, BLUE[2]);
      // lantern (drawn at the native size), hanging from the hand
      pb.line(ox + 29, oy + 22, ox + 29, oy + 24, OL);
      sprite(['.00000.', '0aaaaa0', '0gwwwg0', '0gwwwg0', '0gwwwg0', '0gwwwg0', '0aaaaa0', '.00000.'], { '0': OL, 'a': AMBER, 'g': GOLD, 'w': GLOW }, ox + 26, oy + 25);
    }
    // fox beside the wanderer on the plateau, lit on its back by the moon, cream chest toward the lantern
    { const [x, y] = tileTop(CI + 1, CJ - 1); const ox = x - 6, oy = y - 19;
      shadowD(x + 14, y + 1, 18, 2.6);
      sprite(FROWS, FMAP, ox, oy);
      pb.rect(ox + 28, oy + 8, 1, 2, OL); // eye
    }
    // fireflies (few, away from the hero)
    for (const [x, y] of [[150, 150], [250, 120], [318, 160], [130, 186], [420, 170], [440, 140], [100, 140], [380, 108]]) { for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) pb.px(x + dx, y + dy, AMBER); pb.px(x, y, GLOW); }

    // ---------- foreground: tall dark grass on the nearest blocks, partly out of frame (bottom-right) ----------
    for (const [x, h, l] of [[404, 26, -3], [411, 38, 3], [419, 30, 5], [427, 46, -2], [436, 36, 4], [444, 52, 1], [453, 40, -4], [461, 48, 3], [470, 56, -2], [477, 42, 2]]) {
      pb.poly([[x - 3, BH + 1], [x + l, BH - h], [x + 3, BH + 1]], OL);
      pb.poly([[x - 1.5, BH + 1], [x + l, BH - h + 4], [x + 1.5, BH + 1]], GRASS.dark);
    }
    pb.snap(PAL);

    // ---------- label card (pixel font, 16-bit panel) ----------
    const LX = 4, LY = BH - 36, LW = 98, LH = 32;
    pb.rect(LX, LY, LW, LH, OL); pb.rect(LX + 1, LY + 1, LW - 2, LH - 2, MOON[1]); pb.rect(LX + 2, LY + 2, LW - 4, LH - 4, SKY[1]);
    pb.rect(LX + 2, LY + 2, LW - 4, 1, SKY[2]);
    let cx = ptext(pb, '14', LX + 5, LY + 5, MOON[0], 1, OL); pb.px(cx + 1, LY + 7, MOON[0]);
    ptext(pb, 'ISOMETRIC PIXEL', cx + 4, LY + 5, MOON[0], 1, OL);
    [GRASS.top, DIRT.left, STONE.top, BLUE[1], FOX, SKY[4]].forEach((c, k) => { const x = LX + 5 + k * 15, y = LY + 16; pb.rect(x - 1, y - 1, 14, 11, OL); pb.rect(x, y, 12, 9, c); });
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours: ' + pb.countColours();
  },
};
