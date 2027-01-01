// 29 Creature-collecting RPG — modern 3/4 top-down pixel ("hi-bit"), 480x270 x4.
// A keeper's sun-lit greenhouse lab: the hero, Keeper Rowan, three original starter creatures on a table,
// each beside a glowing Bloom Pod (our capture device), a party bar, a dialogue box and a creature card.
// Light: warm sun from the windows (top-left), cool violet shadows. Fixed palette of hue-shifted ramps;
// shadows/light are done by stepping each pixel down/up its own ramp (no colour mixing).
GENRES['29'] = {
  draw(ctx) {
    const w = 480, h = 270, r = RNG(2929);
    const R = {
      floor: ['#3a2430', '#5a3434', '#7e4c3c', '#a26a46', '#c48a52', '#e2ae6a', '#f6d48e'],
      wall: ['#4e4258', '#7a6c7a', '#a89a92', '#d2c4a8', '#ece2c2', '#fff6dc'],
      pan: ['#1c2a36', '#24404a', '#2e5a56', '#3e7a62', '#5e9c6e', '#8cc07a'],
      glass: ['#2e4a6a', '#4a7a9a', '#78b0c4', '#b4e0d4', '#eefce4'],
      leaf: ['#142420', '#1c3a30', '#245636', '#357a3a', '#56a03e', '#8cc448', '#c8e46a'],
      pot: ['#4a2230', '#7a3634', '#ac543e', '#d6804e', '#f0aa6a'],
      metal: ['#22223a', '#3c3e58', '#62688a', '#9098b0', '#c4cad6', '#f0f2f4'],
      rug: ['#3a1e3a', '#5e2a46', '#8a3c4e', '#b85a52', '#dc8a5e', '#f4bc78'],
      tab: ['#2a2840', '#46506a', '#6c7e94', '#98aeb8', '#c4d8d4', '#eaf6ec'],
      skin: ['#5e2c38', '#9a5048', '#d08466', '#f2b88c', '#ffdcb6'],
      hair: ['#2e1424', '#5a2228', '#8e3a2c', '#c4602e', '#ea8c3a'],
      jak: ['#1a1e3a', '#22385e', '#2a5a7e', '#3a8a9a', '#62bcb0', '#9ce6c8'],
      pant: ['#1e1a2e', '#34304a', '#4e4a68', '#706c8a'],
      cardi: ['#2a1630', '#462448', '#6c3a62', '#985a80', '#c4849e'],
      apron: ['#1e2e26', '#2e4a34', '#46683c', '#6c8e48', '#9cb85c'],
      grey: ['#3a3a4e', '#62667c', '#9094a6', '#c4c6d0', '#f0f0f2'],
      hog: ['#3a2228', '#643e36', '#946448', '#c49464', '#e8c48e', '#fff0c8'],
      wing: ['#3a2e5a', '#5e508a', '#8c7cb8', '#bcaede', '#e6dcf6', '#fffaff'],
      glow: ['#7a4a1a', '#c47e22', '#f0b434', '#ffe068', '#fff8b8'],
      blob: ['#14204a', '#1e3e7a', '#2a68a8', '#3e9cd0', '#78d0e6', '#c4f4f0'],
      shell: ['#2e2232', '#544250', '#806a70', '#ae9888', '#d8c6a8', '#f4ead0'],
      pod: ['#1c3a2a', '#2e6a34', '#4a9a3a', '#86cc48', '#cef07a', '#fcffd0'],
      pink: ['#6a2a4a', '#b0466a', '#e87a8a', '#ffb4b0'],
      ui: ['#120c1a', '#1e1628', '#2c2238', '#3e3250', '#5a4a6e', '#8a7aa0'],
      txt: ['#d8ccb4', '#fff4dc'],
      gold: ['#6a3e1a', '#a8682a', '#e0a23a', '#ffd660', '#fff4b0'],
      hp: ['#1a4a32', '#2a8a44', '#5cc450', '#b0ec6a'],
      red: ['#6a1a2a', '#b8303a', '#f05a4a'],
      ink: ['#0c0812'],
    };
    const PAL = Object.values(R).flat();
    // ramp maps: one step darker / lighter inside the same ramp
    const DK = new Map(), LT = new Map();
    for (const ramp of Object.values(R)) ramp.forEach((c, i) => { DK.set(c32(c), c32(ramp[Math.max(0, i - 1)])); LT.set(c32(c), c32(ramp[Math.min(ramp.length - 1, i + 1)])); });
    const dk = (v, n = 1) => { for (let i = 0; i < n; i++) v = DK.get(v) ?? v; return v; };
    const lt = (v, n = 1) => { for (let i = 0; i < n; i++) v = LT.get(v) ?? v; return v; };
    const pb = new PB(w, h);
    const bay = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    // darken / lighten what is already drawn inside an ellipse or polygon (dens < 1 = dithered)
    function shadeEll(cx, cy, rx, ry, n = 1, dens = 1, map = dk) {
      for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
        const dx = (x + 0.5 - cx) / rx, dy = (y + 0.5 - cy) / ry; if (dx * dx + dy * dy > 1) continue;
        if (dens < 1 && bay(x, y) >= dens) continue; const v = pb.get(x, y); if (v) pb.d[y * w + x] = map(v, n);
      }
    }
    // soft drop shadow: solid core, dithered rim
    function dropShadow(cx, cy, rx, ry) { shadeEll(cx, cy, rx + 2, ry + 1, 1, 0.5); shadeEll(cx, cy, rx, ry, 1); shadeEll(cx, cy, rx * 0.6, ry * 0.6, 1, 0.5); }
    function shadePoly(pts, n = 1, dens = 1, map = dk) {
      let minX = 1e9, maxX = -1e9, minY = 1e9, maxY = -1e9;
      for (const [x, y] of pts) { minX = Math.min(minX, x); maxX = Math.max(maxX, x); minY = Math.min(minY, y); maxY = Math.max(maxY, y); }
      for (let y = Math.max(0, Math.floor(minY)); y <= Math.min(h - 1, maxY); y++) for (let x = Math.max(0, Math.floor(minX)); x <= Math.min(w - 1, maxX); x++) {
        const px = x + 0.5, py = y + 0.5; let ins = false;
        for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) { const [xi, yi] = pts[i], [xj, yj] = pts[j]; if ((yi > py) !== (yj > py) && px < (xj - xi) * (py - yi) / (yj - yi) + xi) ins = !ins; }
        if (!ins || (dens < 1 && bay(x, y) >= dens)) continue; const v = pb.get(x, y); if (v) pb.d[y * w + x] = map(v, n);
      }
    }
    // a sprite drawn on its own layer, then outlined with a darker shade of its own edge colour, rim-lit from the top-left
    function sprite(sw, sh, fn, ox, oy, rimDir = [-1, -1]) {
      const s = new PB(sw, sh); fn(s);
      if (rimDir) s.rim(hx => hex32(lt(c32(hx))), rimDir[0], rimDir[1]);
      const o = s.outline(v => dk(v, 3));
      pb.draw(o, ox, oy);
    }
    // 5x7 pixel font for the HUD
    const F5 = {
      A: '.###.#...##...#######...##...##...#', B: '####.#...##...#####.#...##...#####.', C: '.###.#...##....#....#....#...#.###.', D: '####.#...##...##...##...##...#####.',
      E: '######....#....####.#....#....#####', F: '######....#....####.#....#....#....', G: '.###.#...##....#.####...##...#.####', H: '#...##...##...#######...##...##...#',
      I: '.###...#....#....#....#....#...###.', J: '..###...#....#....#....##..#..##..', K: '#...##..#.#.#..##...#.#..#..#.#...#', L: '#....#....#....#....#....#....#####',
      M: '#...###.###.#.##.#.##...##...##...#', N: '#...##...###..##.#.##..###...##...#', O: '.###.#...##...##...##...##...#.###.', P: '####.#...##...#####.#....#....#....',
      Q: '.###.#...##...##...##.#.##..#..##.#', R: '####.#...##...#####.#.#..#..#.#...#', S: '.#####....#.....###.....#....#####.', T: '#####..#....#....#....#....#....#..',
      U: '#...##...##...##...##...##...#.###.', V: '#...##...##...##...##...#.#.#...#..', W: '#...##...##...##.#.##.#.##.#.#.#.#.', X: '#...##...#.#.#...#...#.#.#...##...#',
      Y: '#...##...#.#.#...#....#....#....#..', Z: '#####....#...#...#...#...#....#####',
      0: '.###.#...##..###.#.###..##...#.###.', 1: '..#...##....#....#....#....#...###.', 2: '.###.#...#....#...#...#...#...#####', 3: '####.....#....#.###.....#....#####.',
      4: '...#...##..#.#.#..#.#####...#....#.', 5: '######....####.....#....##...#.###.', 6: '.###.#....#....####.#...##...#.###.', 7: '#####....#...#...#...#....#....#...',
      8: '.###.#...##...#.###.#...##...#.###.', 9: '.###.#...##...#.####....#....#.###.',
      '!': '..#....#....#....#....#.........#..', '?': '.###.#...#....#...#...#.........#..', '.': '................................#..', ',': '......................#....#...#...',
      ':': '.......#..............#............', '-': '...............###.................', '/': '....#....#...#...#...#...#....#....', "'": '..#....#...........................',
      '+': '.......#....#..#####..#....#.......', '>': '.#.....#.....#.....#...#...#...#...', ' ': '',
    };
    function t5(str, x, y, col, sh) {
      let cx = x;
      for (const ch of str.toUpperCase()) {
        const g = F5[ch] || ''; const narrow = '.:!\',I1'.includes(ch);
        for (let k = 0; k < g.length; k++) if (g[k] === '#') { const i = k % 5 - (narrow ? 1 : 0), j = k / 5 | 0; if (sh) pb.px(cx + i + 1, y + j + 1, sh); pb.px(cx + i, y + j, col); }
        cx += ch === ' ' ? 4 : narrow ? 4 : 6;
      }
      return cx;
    }
    const t5w = str => { let n = 0; for (const ch of str.toUpperCase()) n += ch === ' ' ? 4 : '.:!\',I1'.includes(ch) ? 4 : 6; return n - 1; };

    // ================= ROOM =================
    const WALL_B = 64; // floor starts here
    // floor: warm honey planks, horizontal boards 9 px tall, staggered seams, grain flecks
    for (let y = WALL_B; y < h; y++) {
      const row = Math.floor((y - WALL_B) / 9), yy = (y - WALL_B) % 9;
      for (let x = 0; x < w; x++) {
        const off = (row * 37) % 60, seam = (x + off) % 60 === 0, board = Math.floor((x + off) / 60);
        let c = (board * 5 + row * 3) % 7 === 0 ? R.floor[3] : R.floor[4];
        if (yy === 0) c = R.floor[2]; else if (yy === 1) c = R.floor[5]; else if (seam) c = R.floor[2];
        pb.px(x, y, c);
      }
    }
    // wood grain: short horizontal streaks, and a knot here and there
    for (let i = 0; i < 520; i++) { const x = r() * w | 0, row = r() * 23 | 0, y = WALL_B + row * 9 + 3 + (r() * 5 | 0); const v = pb.get(x, y); pb.rect(x, y, 3 + (r() * 9 | 0), 1, v === c32(R.floor[3]) ? R.floor[2] : R.floor[3]); }
    for (let i = 0; i < 18; i++) { const x = r() * w | 0, y = WALL_B + (r() * 23 | 0) * 9 + 4; pb.rect(x, y, 3, 2, R.floor[2]); pb.px(x + 1, y, R.floor[1]); }
    // cool falloff toward the bottom and the right (away from the windows): narrow dither band, then solid
    shadePoly([[0, 240], [w, 206], [w, 212], [0, 246]], 1, 0.5); shadePoly([[0, 246], [w, 212], [w, h], [0, h]], 1);
    shadePoly([[420, WALL_B], [426, WALL_B], [406, 212], [400, 212]], 1, 0.5); shadePoly([[426, WALL_B], [w, WALL_B], [w, 206], [406, 212]], 1);
    // ceiling beam and back wall
    pb.rect(0, 0, w, 6, R.floor[1]); pb.rect(0, 5, w, 1, R.floor[0]); for (let x = 0; x < w; x += 40) pb.rect(x, 0, 1, 5, R.floor[0]);
    pb.rect(0, 6, w, 38, R.wall[3]);
    for (let i = 0; i < 260; i++) pb.px(r() * w, 6 + r() * 38, r() < 0.5 ? R.wall[2] : R.wall[4]);
    pb.rect(0, 6, w, 2, R.wall[1]); // shadow under the beam
    // green wainscot panels
    pb.rect(0, 44, w, 18, R.pan[2]); pb.rect(0, 44, w, 2, R.pan[4]); pb.rect(0, 46, w, 1, R.pan[1]);
    for (let x = 4; x < w; x += 26) { pb.rect(x, 49, 22, 11, R.pan[1]); pb.rect(x + 1, 50, 20, 9, R.pan[3]); pb.rect(x + 1, 50, 20, 1, R.pan[4]); }
    pb.rect(0, 62, w, 2, R.floor[1]);

    // windows (two tall ones) with garden leaves outside
    const WIN = [[150, 196], [214, 260]];
    for (const [a, b] of WIN) {
      pb.rect(a - 3, 8, b - a + 6, 36, R.floor[1]); pb.rect(a - 2, 9, b - a + 4, 34, R.floor[3]);
      pb.vgrad(a, 11, b - a, 30, [R.glass[4], R.glass[3], R.glass[2]]);
      { const g = new PB(w, h); for (let i = 0; i < 9; i++) { const lx = a + r() * (b - a), ly = 30 + r() * 12; g.ell(lx, ly, 6 + r() * 5, 4 + r() * 3, R.leaf[4]); g.ell(lx - 1, ly - 1, 4, 2, R.leaf[5]); } for (let y = 11; y < 41; y++) for (let x = a; x < b; x++) { const v = g.get(x, y); if (v) pb.d[y * w + x] = v; } }
      pb.rect(a, 39, b - a, 2, R.leaf[3]);
      pb.rect(Math.round((a + b) / 2) - 1, 11, 2, 30, R.floor[3]); pb.rect(a, 24, b - a, 2, R.floor[3]);
      pb.rect(a - 4, 42, b - a + 8, 3, R.floor[5]); pb.rect(a - 4, 45, b - a + 8, 1, R.floor[2]);
    }
    // little pots on the window sills
    for (const x of [160, 246]) { pb.rect(x, 37, 7, 6, R.pot[3]); pb.rect(x, 37, 7, 1, R.pot[4]); pb.rect(x + 5, 38, 2, 5, R.pot[2]); pb.ell(x + 3.5, 34, 5, 4, R.leaf[4]); pb.ell(x + 2, 33, 3, 2, R.leaf[5]); }

    this._ctx = { R, pb, r, dk, lt, shadeEll, dropShadow, shadePoly, sprite, t5, t5w, WIN, WALL_B, PAL, w, h, bay };
    this.sunFloor(); this.props(); this.actors(); this.light(); this.hud();
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  },

  props() {
    const { R, pb, r, dk, lt, shadeEll, dropShadow, shadePoly, sprite, t5, w, h } = this._ctx;
    const c = n => c32(n);
    // ---- tall specimen shelf (left, against the wall) ----
    const SX = 6, SW = 66;
    shadePoly([[SX + SW, 70], [SX + SW + 10, 70], [SX + SW + 4, 64], [SX + SW, 64]], 1); // contact shadow on the floor/wall
    pb.rect(SX, 70, SW + 2, 3, R.floor[2]); shadeEll(SX + SW / 2, 72, SW / 2 + 4, 3, 1);
    pb.rect(SX, 4, SW, 67, R.floor[1]); pb.rect(SX + 2, 8, SW - 4, 60, R.floor[0]);
    pb.rect(SX, 3, SW, 3, R.floor[4]); pb.rect(SX, 6, SW, 1, R.floor[2]); pb.rect(SX, 4, 2, 66, R.floor[3]);
    for (const sy of [24, 42, 60]) { pb.rect(SX + 2, sy, SW - 4, 3, R.floor[3]); pb.rect(SX + 2, sy, SW - 4, 1, R.floor[5]); pb.rect(SX + 2, sy + 3, SW - 4, 1, R.floor[0]); }
    // top row: jars with glowing seeds / leaves
    const jar = (x, y, hgt, inner) => { pb.rect(x, y - hgt, 8, hgt, R.glass[1]); pb.rect(x + 1, y - hgt + 3, 6, hgt - 4, inner[0]); pb.rect(x + 2, y - hgt + 5, 3, hgt - 7, inner[1]); pb.rect(x + 1, y - hgt + 1, 1, hgt - 2, R.glass[4]); pb.rect(x - 1, y - hgt - 2, 10, 3, R.pot[2]); pb.rect(x - 1, y - hgt - 2, 10, 1, R.pot[4]); };
    jar(SX + 5, 24, 12, [R.pod[2], R.pod[4]]); jar(SX + 17, 24, 9, [R.glow[2], R.glow[4]]); jar(SX + 29, 24, 13, [R.blob[3], R.blob[5]]); jar(SX + 41, 24, 10, [R.pink[1], R.pink[3]]);
    pb.ell(SX + 57, 19, 5, 5, R.leaf[4]); pb.ell(SX + 56, 18, 3, 2, R.leaf[6]); pb.rect(SX + 54, 20, 7, 4, R.pot[3]);
    // middle: books
    let bx = SX + 4; const bc = [R.red[1], R.jak[3], R.gold[2], R.apron[3], R.cardi[3], R.jak[2], R.pot[3], R.red[1], R.pan[4]];
    for (let i = 0; i < 9; i++) { const bw = 3 + (i % 3 === 0 ? 2 : 1), bh = 10 + (i * 5 % 5); const col = bc[i]; pb.rect(bx, 42 - bh, bw, bh, col); pb.rect(bx, 42 - bh, 1, bh, hex32(lt(c(col)))); pb.rect(bx, 42 - bh + 2, bw, 1, hex32(dk(c(col), 2))); bx += bw + 1; }
    pb.rect(bx + 2, 34, 12, 8, R.metal[2]); pb.rect(bx + 2, 34, 12, 1, R.metal[4]); pb.rect(bx + 4, 36, 8, 4, R.glass[2]); // a small box radio / scope
    // bottom: plush toy + seed boxes
    pb.ell(SX + 12, 55, 6, 5, R.hog[3]); pb.ell(SX + 11, 53, 4, 3, R.hog[4]); for (let i = 0; i < 5; i++) pb.px(SX + 8 + i * 2, 50 - (i % 2), R.leaf[4]); pb.px(SX + 10, 54, R.ink[0]); pb.px(SX + 14, 54, R.ink[0]);
    for (let i = 0; i < 3; i++) { const x = SX + 24 + i * 14; pb.rect(x, 50, 12, 10, R.floor[3]); pb.rect(x, 50, 12, 2, R.floor[5]); pb.rect(x + 3, 54, 6, 3, R.wall[4]); }

    // ---- pinboard with creature sketches ----
    pb.rect(82, 12, 54, 28, R.floor[2]); pb.rect(84, 14, 50, 24, R.pot[3]);
    for (let i = 0; i < 90; i++) pb.px(84 + r() * 50, 14 + r() * 24, R.pot[2]);
    const note = (x, y, nw, nh, col, sk) => { pb.rect(x + 1, y + 1, nw, nh, R.pot[1]); pb.rect(x, y, nw, nh, col); pb.px(x + nw / 2, y + 1, R.red[2]); sk(x, y); };
    note(87, 16, 14, 11, R.wall[5], (x, y) => { pb.ell(x + 7, y + 7, 4, 3, R.pan[3]); pb.px(x + 5, y + 6, R.ink[0]); pb.px(x + 8, y + 6, R.ink[0]); });
    note(104, 18, 12, 14, R.wall[4], (x, y) => { for (let k = 0; k < 4; k++) pb.rect(x + 2, y + 4 + k * 2, 8 - (k % 2) * 3, 1, R.wall[1]); });
    note(119, 15, 13, 10, R.glow[4], (x, y) => { pb.ell(x + 6, y + 6, 4, 3, R.wing[2]); pb.px(x + 6, y + 6, R.ink[0]); });
    note(90, 29, 10, 7, R.pod[4], (x, y) => { pb.rect(x + 2, y + 3, 6, 1, R.pod[1]); });
    note(120, 27, 12, 9, R.wall[5], (x, y) => { pb.ell(x + 6, y + 5, 3, 2, R.blob[3]); });

    // ---- region map poster (between window and tank) ----
    pb.rect(278, 11, 58, 31, R.floor[2]); pb.rect(280, 13, 54, 27, R.glass[2]);
    for (let y = 13; y < 40; y++) for (let x = 280; x < 334; x++) if (((x * 3 + y * 5) % 11) === 0) pb.px(x, y, R.glass[3]);
    pb.ell(296, 25, 12, 8, R.apron[4]); pb.ell(293, 23, 6, 4, R.leaf[5]); pb.ell(320, 30, 9, 6, R.apron[4]); pb.ell(322, 29, 4, 3, R.hog[4]); pb.ell(318, 17, 5, 3, R.apron[4]);
    for (const [x, y] of [[292, 26], [300, 22], [318, 30], [317, 17]]) { pb.px(x, y, R.red[1]); }
    pb.line(292, 26, 300, 22, R.red[2]); pb.line(301, 23, 317, 29, R.wall[5]);
    pb.rect(282, 36, 18, 3, R.wall[5]);

    // ---- incubator tank (right, against the wall) with a pod and bubbles ----
    const TX = 352, TW = 52;
    shadeEll(TX + TW / 2 + 6, 82, TW / 2 + 6, 6, 1);
    pb.rect(TX, 64, TW, 16, R.metal[1]); pb.rect(TX, 64, TW, 3, R.metal[3]); pb.rect(TX, 64, 2, 16, R.metal[3]); pb.rect(TX + 6, 70, 12, 4, R.metal[0]); pb.rect(TX + 7, 71, 3, 2, R.pod[4]); pb.rect(TX + 12, 71, 3, 2, R.glow[3]);
    pb.rect(TX + 2, 10, TW - 4, 54, R.blob[2]);
    pb.vgrad(TX + 2, 10, TW - 4, 54, [R.blob[4], R.blob[3], R.blob[2]]);
    pb.rect(TX + 4, 12, 3, 50, R.blob[5]); pb.rect(TX + 9, 14, 1, 40, R.blob[4]); pb.rect(TX + TW - 8, 12, 3, 50, R.blob[1]);
    // pod floating inside
    pb.ell(TX + TW / 2, 40, 9, 11, R.pod[2]); pb.ell(TX + TW / 2 - 2, 37, 6, 7, R.pod[3]); pb.ell(TX + TW / 2 - 3, 35, 3, 3, R.pod[5]);
    pb.poly([[TX + 26, 29], [TX + 20, 22], [TX + 27, 25]], R.leaf[4]); pb.poly([[TX + 27, 29], [TX + 34, 21], [TX + 29, 26]], R.leaf[5]);
    for (let i = 0; i < 9; i++) { const bx = TX + 8 + r() * (TW - 16), by = 14 + r() * 44; pb.px(bx, by, R.blob[5]); if (i % 2) pb.ring(bx, by, 2, R.blob[5]); }
    pb.rect(TX - 2, 4, TW + 4, 7, R.metal[2]); pb.rect(TX - 2, 4, TW + 4, 2, R.metal[4]); pb.rect(TX - 2, 10, TW + 4, 1, R.metal[0]);
    // pipes to the wall
    pb.rect(TX + TW + 2, 20, 10, 3, R.metal[2]); pb.rect(TX + TW + 2, 20, 10, 1, R.metal[4]); pb.rect(TX + TW + 10, 0, 3, 23, R.metal[2]); pb.rect(TX + TW + 10, 0, 1, 23, R.metal[4]); pb.rect(TX + TW + 8, 30, 6, 6, R.metal[1]); pb.rect(TX + TW + 9, 31, 4, 3, R.red[1]); pb.px(TX + TW + 10, 31, R.red[2]);

    // ---- big fern in a pot (right corner, on the floor) ----
    const fx = 446, fy = 84;
    dropShadow(fx + 4, fy + 2, 16, 4);
    pb.rect(fx - 11, fy - 16, 22, 18, R.pot[2]); pb.rect(fx - 11, fy - 16, 22, 3, R.pot[4]); pb.rect(fx - 11, fy - 13, 4, 15, R.pot[3]); pb.rect(fx + 6, fy - 13, 5, 15, R.pot[1]);
    for (let i = 0; i < 11; i++) { const a = -Math.PI + 0.15 + i * (Math.PI - 0.3) / 10, len = 16 + (i % 3) * 5; for (let t = 4; t < len; t += 2) { const x = fx + Math.cos(a) * t * 1.15, y = fy - 18 + Math.sin(a) * t * 0.85 + (t * t) / 60; const sz = 3.2 - t / len * 1.6; pb.ell(x, y, sz, sz * 0.7, (i + t) % 4 < 2 ? R.leaf[3] : R.leaf[4]); pb.px(x - 1, y - 1, R.leaf[5]); } }
    pb.ell(fx, fy - 20, 6, 4, R.leaf[2]); pb.ell(fx - 2, fy - 22, 3, 2, R.leaf[5]);

    // ---- workbench (left) with microscope, seed tray, papers ----
    const BX = 8, BY = 98, BW = 104, BT = 26, BF = 12;
    dropShadow(BX + BW / 2 + 8, BY + BT + BF + 10, BW / 2 + 6, 6);
    for (const lx of [BX + 3, BX + BW - 7]) { pb.rect(lx, BY + BT + BF - 2, 4, 12, R.floor[1]); pb.rect(lx, BY + BT + BF - 2, 1, 12, R.floor[3]); }
    pb.rect(BX, BY, BW, BT, R.floor[4]); for (let y = BY + 3; y < BY + BT; y += 6) pb.rect(BX, y, BW, 1, R.floor[3]); pb.rect(BX, BY, BW, 1, R.floor[6]);
    pb.rect(BX, BY + BT, BW, BF, R.floor[2]); pb.rect(BX, BY + BT, BW, 1, R.floor[5]); pb.rect(BX, BY + BT + BF - 1, BW, 1, R.floor[0]);
    for (const dx of [6, 40, 74]) { pb.rect(BX + dx, BY + BT + 3, 24, 6, R.floor[1]); pb.rect(BX + dx + 10, BY + BT + 5, 4, 2, R.gold[2]); }
    // papers
    pb.rect(BX + 6, BY + 5, 18, 13, R.wall[4]); pb.rect(BX + 9, BY + 3, 16, 12, R.wall[5]); for (let k = 0; k < 4; k++) pb.rect(BX + 11, BY + 6 + k * 2, 11 - (k % 2) * 4, 1, R.wall[2]);
    // seed tray with sprouts
    pb.rect(BX + 30, BY + 8, 28, 12, R.pot[1]); pb.rect(BX + 31, BY + 9, 26, 10, R.floor[1]);
    for (let i = 0; i < 6; i++) for (let j = 0; j < 2; j++) { const x = BX + 33 + i * 4, y = BY + 13 + j * 4; pb.px(x, y, R.leaf[4]); pb.px(x - 1, y - 1, R.leaf[5]); pb.px(x + 1, y - 1, R.leaf[5]); }
    // microscope
    pb.rect(BX + 70, BY + 18, 16, 4, R.metal[1]); pb.rect(BX + 76, BY + 4, 4, 15, R.metal[2]); pb.rect(BX + 76, BY + 4, 1, 15, R.metal[4]);
    pb.rect(BX + 73, BY - 4, 8, 10, R.metal[3]); pb.rect(BX + 73, BY - 4, 2, 10, R.metal[5]); pb.rect(BX + 74, BY - 7, 5, 4, R.metal[1]); pb.rect(BX + 72, BY + 11, 12, 2, R.metal[2]);
    // mug + a pod on its stand (spare)
    pb.rect(BX + 92, BY + 8, 7, 8, R.wall[4]); pb.rect(BX + 92, BY + 8, 7, 2, R.floor[1]); pb.rect(BX + 99, BY + 10, 2, 4, R.wall[4]);

    // ---- the keeper's old pet asleep on a cushion (zzz) ----
    { const px0 = 62, py0 = 186;
      dropShadow(px0 + 3, py0 + 3, 18, 4);
      pb.ell(px0, py0, 18, 7, R.cardi[2]); pb.ell(px0 - 1, py0 - 1, 16, 5, R.cardi[3]); pb.ell(px0 - 3, py0 - 2, 9, 2, R.cardi[4]);
      for (const [dx, dy] of [[-17, -1], [17, -1], [0, 6]]) pb.px(px0 + dx, py0 + dy, R.gold[3]);
      sprite(26, 18, sp => {
        sp.ell(13, 10, 10, 7, R.grey[3]); sp.ell(11, 8, 7, 4, R.grey[4]); sp.ell(20, 12, 5, 4, R.grey[2]); // round fluffy body + tail tuft
        sp.ell(5, 9, 4, 3, R.grey[3]); sp.poly([[2, 6], [4, 1], [7, 6]], R.grey[3]); sp.px(4, 3, R.pink[2]); // ear
        sp.rect(6, 10, 3, 1, R.ink[0]); sp.rect(11, 10, 3, 1, R.ink[0]); sp.px(9, 12, R.pink[2]); sp.px(4, 12, R.pink[3]);
      }, px0 - 14, py0 - 15);
      t5('Z', px0 + 10, py0 - 26, R.wall[5]); pb.rect(px0 + 18, py0 - 31, 3, 1, R.wall[5]); pb.px(px0 + 19, py0 - 30, R.wall[5]); pb.rect(px0 + 18, py0 - 29, 3, 1, R.wall[5]);
    }
    // ---- woven round rug where the hero stands ----
    const RX = 168, RY = 196;
    pb.ell(RX, RY, 78, 28, R.rug[0]); pb.ell(RX, RY, 76, 27, R.rug[2]); pb.ell(RX, RY, 70, 24, R.rug[1]); pb.ell(RX, RY, 67, 23, R.rug[3]);
    pb.ell(RX, RY, 50, 16, R.rug[2]); pb.ell(RX, RY, 47, 15, R.rug[3]); pb.ell(RX, RY, 30, 9, R.rug[2]); pb.ell(RX, RY, 27, 8, R.rug[4]);
    for (let a = 0; a < Math.PI * 2; a += Math.PI / 12) { pb.px(RX + Math.cos(a) * 73, RY + Math.sin(a) * 25.5, R.rug[4]); pb.px(RX + Math.cos(a) * 58, RY + Math.sin(a) * 19, R.rug[4]); }
    for (let i = 0; i < 300; i++) { const a = r() * 6.283, d = r(); const x = RX + Math.cos(a) * d * 74, y = RY + Math.sin(a) * d * 25; const v = pb.get(x | 0, y | 0); if (v && (x + y) % 3 < 1) pb.px(x, y, hex32(dk(v))); }

    // ---- the starter table (light stone top, metal legs) ----
    const T = { x: 230, y: 118, w: 232, d: 34, f: 10 }; this._T = T;
    dropShadow(T.x + T.w / 2 + 10, T.y + T.d + T.f + 14, T.w / 2 + 6, 8);
    for (const lx of [T.x + 6, T.x + T.w - 10]) { pb.rect(lx, T.y + T.d + T.f - 2, 4, 16, R.metal[1]); pb.rect(lx, T.y + T.d + T.f - 2, 1, 16, R.metal[3]); }
    pb.rect(T.x + 10, T.y + T.d + T.f + 8, T.w - 20, 2, R.metal[1]);
    pb.rect(T.x, T.y, T.w, T.d, R.tab[4]); pb.rect(T.x, T.y, T.w, 1, R.tab[5]); pb.rect(T.x, T.y, 1, T.d, R.tab[5]);
    for (let i = 0; i < 70; i++) pb.px(T.x + r() * T.w, T.y + 2 + r() * (T.d - 3), r() < 0.5 ? R.tab[3] : R.tab[5]);
    pb.rect(T.x, T.y + T.d, T.w, T.f, R.tab[2]); pb.rect(T.x, T.y + T.d, T.w, 1, R.tab[5]); pb.rect(T.x, T.y + T.d + T.f - 1, T.w, 1, R.tab[0]);
    // three soft name mats on the table
    for (let i = 0; i < 3; i++) { const cx = T.x + 40 + i * 76; pb.ell(cx + 6, T.y + 20, 30, 10, R.tab[3]); pb.ell(cx + 6, T.y + 19, 28, 9, i === 1 ? R.glow[4] : R.tab[5]); }
  },

  actors() {
    const { R, pb, r, dk, lt, shadeEll, dropShadow, sprite } = this._ctx;
    const T = this._T;
    const slots = [0, 1, 2].map(i => T.x + 46 + i * 76); // mat centres
    const lightEll = (cx, cy, rx, ry, dens) => shadeEll(cx, cy, rx, ry, 1, dens, lt);
    // ---------- Bloom Pod: our capture device (seed husk + glowing core + two leaves) ----------
    const pod = (cx, by, lit) => {
      lightEll(cx, by - 4, 16, 8, 0.5); lightEll(cx, by - 3, 9, 5, 1);
      dropShadow(cx + 2, by, 6, 2);
      sprite(16, 20, s => {
        s.ell(8, 17, 6, 2, R.metal[2]); s.rect(3, 16, 10, 1, R.metal[3]);         // little stand
        s.ell(8, 10, 5.5, 6.5, lit ? R.pod[3] : R.pod[2]); s.ell(7, 8, 3.5, 4, lit ? R.pod[4] : R.pod[3]); s.ell(6, 7, 1.5, 1.5, R.pod[5]); // core
        for (let y = 11; y < 17; y++) s.rect(8 - (6 - (y - 11) * 0.6), y, Math.round(2 * (6 - (y - 11) * 0.6)), 1, y % 2 ? R.hog[2] : R.hog[3]); // woody husk cup
        s.rect(3, 11, 11, 1, R.hog[4]);
        s.poly([[8, 4], [3, 0], [7, 1]], R.leaf[4]); s.poly([[8, 4], [13, 0], [10, 3]], R.leaf[5]); s.px(8, 3, R.leaf[3]);
      }, cx - 8, by - 18);
      if (lit) { for (const [dx, dy] of [[-9, -16], [8, -20], [11, -9]]) { pb.px(cx + dx, by + dy, R.pod[5]); pb.px(cx + dx + 1, by + dy, R.pod[4]); pb.px(cx + dx - 1, by + dy, R.pod[4]); pb.px(cx + dx, by + dy - 1, R.pod[4]); pb.px(cx + dx, by + dy + 1, R.pod[4]); } }
    };
    // ---------- creature 1: MOSSLING (round hedgehog with a back of leaves) ----------
    const mossling = (fx, fy) => {
      dropShadow(fx + 2, fy, 10, 3);
      sprite(30, 26, s => {
        s.ell(14, 17, 10, 7, R.hog[3]); s.ell(12, 15, 7, 5, R.hog[4]);
        // leafy back: overlapping leaves from left to the crown
        for (let i = 0; i < 9; i++) { const a = Math.PI * (1.05 + i * 0.1), x = 13 + Math.cos(a) * 9, y = 15 + Math.sin(a) * 8; s.ell(x, y, 3.5, 2.5, i % 2 ? R.leaf[3] : R.leaf[4]); s.px(x - 1, y - 1, R.leaf[5]); }
        s.ell(9, 13, 5, 4, R.leaf[4]); s.ell(8, 12, 3, 2, R.leaf[5]); s.px(7, 11, R.leaf[6]);
        s.line(17, 5, 17, 9, R.leaf[2]); s.ell(15, 4, 2.5, 1.5, R.leaf[5]); s.ell(19.5, 4.5, 2.5, 1.5, R.leaf[4]); // sprout
        // face (facing right/down)
        s.ell(19, 17, 6, 5, R.hog[4]); s.ell(20, 16, 4, 3, R.hog[5]);
        s.rect(17, 15, 2, 3, R.ink[0]); s.px(17, 15, R.wall[5]); s.rect(22, 15, 2, 3, R.ink[0]); s.px(22, 15, R.wall[5]);
        s.px(25, 18, R.pink[2]); s.px(24, 18, R.pink[1]); s.px(19, 20, R.pink[2]); s.px(16, 19, R.pink[2]); s.px(23, 19, R.pink[2]);
        s.rect(10, 23, 4, 2, R.hog[2]); s.rect(18, 23, 4, 2, R.hog[2]);
      }, fx - 14, fy - 25);
    };
    // ---------- creature 2: GLIMMOTH (fluffy lantern moth, hovers) ----------
    const glimmoth = (fx, fy) => {
      dropShadow(fx + 1, fy, 8, 2);
      sprite(34, 30, s => {
        // wings
        s.ell(7, 12, 7, 8, R.wing[2]); s.ell(27, 12, 7, 8, R.wing[2]); s.ell(9, 21, 5, 5, R.wing[1]); s.ell(25, 21, 5, 5, R.wing[1]);
        s.ell(6, 11, 5, 6, R.wing[3]); s.ell(28, 11, 5, 6, R.wing[3]);
        s.disc(7, 11, 2.5, R.glow[3]); s.disc(27, 11, 2.5, R.glow[3]); s.px(7, 10, R.glow[4]); s.px(27, 10, R.glow[4]);
        s.px(9, 21, R.glow[2]); s.px(25, 21, R.glow[2]);
        // fluffy body
        s.ell(17, 17, 7, 8, R.wing[4]); s.ell(16, 15, 5, 5, R.wing[5]);
        for (let i = 0; i < 7; i++) s.px(11 + i * 2, 9 + (i % 2), R.wing[5]);
        s.ell(17, 23, 5, 3, R.glow[3]); s.ell(17, 24, 3, 2, R.glow[4]); // glowing belly
        // antennae
        s.line(14, 9, 11, 3, R.wing[1]); s.line(20, 9, 23, 3, R.wing[1]); s.px(10, 2, R.glow[4]); s.px(24, 2, R.glow[4]); s.px(10, 3, R.glow[3]); s.px(24, 3, R.glow[3]);
        // big eyes
        s.rect(13, 15, 3, 4, R.ink[0]); s.rect(19, 15, 3, 4, R.ink[0]); s.px(13, 15, R.wall[5]); s.px(19, 15, R.wall[5]); s.px(14, 18, R.wing[2]); s.px(20, 18, R.wing[2]);
        s.px(16, 20, R.pink[1]); s.px(17, 20, R.pink[1]); s.px(12, 19, R.pink[2]); s.px(22, 19, R.pink[2]);
      }, fx - 17, fy - 36);
    };
    // ---------- creature 3: PEBBLOO (water blob with a spiral stone shell) ----------
    const pebbloo = (fx, fy) => {
      dropShadow(fx + 2, fy, 11, 3);
      sprite(30, 26, s => {
        s.ell(15, 18, 11, 6.5, R.blob[3]); s.ell(17, 15, 8, 7, R.blob[3]); s.ell(16, 13, 5, 4, R.blob[4]); s.px(14, 11, R.blob[5]); s.px(15, 11, R.blob[5]);
        s.rect(5, 23, 20, 1, R.blob[2]);
        // shell on the back (left)
        s.disc(8, 14, 7, R.shell[3]); s.disc(7, 13, 5, R.shell[4]); s.ring(8, 14, 4, R.shell[2]); s.ring(8, 14, 2, R.shell[2]); s.px(8, 14, R.shell[1]); s.px(5, 10, R.shell[5]);
        // drop on the head
        s.poly([[19, 2], [16, 7], [22, 7]], R.blob[4]); s.disc(19, 8, 3, R.blob[4]); s.px(18, 7, R.blob[5]);
        // face
        s.rect(16, 15, 2, 3, R.ink[0]); s.px(16, 15, R.wall[5]); s.rect(22, 15, 2, 3, R.ink[0]); s.px(22, 15, R.wall[5]);
        s.line(18, 19, 21, 19, R.ink[0]); s.px(18, 18, R.ink[0]); s.px(21, 18, R.ink[0]); s.px(19, 20, R.pink[2]); s.px(20, 20, R.pink[2]);
        s.px(14, 18, R.pink[3]); s.px(25, 18, R.pink[3]);
      }, fx - 15, fy - 25);
    };
    mossling(slots[0] - 8, T.y + 24); pod(slots[0] + 20, T.y + 28, false);
    glimmoth(slots[1] - 8, T.y + 24); pod(slots[1] + 20, T.y + 28, true);
    pebbloo(slots[2] - 8, T.y + 24); pod(slots[2] + 20, T.y + 28, false);
    this._sel = [slots[1] - 8, T.y - 14];

    // ---------- Keeper Rowan (mentor): grey bun, round glasses, plum cardigan, moss apron, clipboard ----------
    const mx = 206, my = 172;
    dropShadow(mx + 3, my, 12, 3);
    sprite(34, 52, s => {
      // skirt + shoes
      s.poly([[9, 32], [24, 32], [27, 47], [6, 47]], R.cardi[1]); s.poly([[9, 32], [15, 32], [13, 47], [6, 47]], R.cardi[2]);
      s.rect(9, 47, 6, 3, R.floor[1]); s.rect(18, 47, 6, 3, R.floor[1]); s.rect(9, 47, 3, 1, R.floor[3]);
      // cardigan body
      s.rect(8, 20, 18, 14, R.cardi[3]); s.rect(20, 20, 6, 14, R.cardi[2]);
      // apron
      s.rect(11, 22, 12, 22, R.apron[3]); s.rect(19, 22, 4, 22, R.apron[2]); s.rect(11, 22, 12, 1, R.apron[4]); s.rect(13, 30, 7, 5, R.apron[2]); s.rect(13, 30, 7, 1, R.apron[4]); s.px(15, 31, R.gold[3]);
      // arm pointing right toward the table
      s.rect(25, 21, 7, 4, R.cardi[3]); s.rect(25, 24, 7, 1, R.cardi[1]); s.rect(31, 20, 3, 4, R.skin[3]); s.px(33, 19, R.skin[3]);
      // other arm holding a clipboard
      s.rect(4, 22, 5, 9, R.cardi[3]); s.rect(1, 26, 9, 11, R.floor[2]); s.rect(2, 27, 7, 9, R.wall[5]); s.rect(4, 25, 3, 2, R.metal[3]); for (let k = 0; k < 3; k++) s.rect(3, 29 + k * 2, 5, 1, R.wall[2]); s.rect(6, 30, 3, 3, R.skin[3]);
      // head (facing down-left toward the hero)
      s.ell(16, 12, 7, 7, R.skin[3]); s.ell(15, 13, 5, 5, R.skin[4]);
      s.ell(17, 7, 8, 4, R.grey[3]); s.rect(9, 6, 3, 9, R.grey[3]); s.rect(22, 7, 3, 7, R.grey[2]); s.disc(20, 2, 3.5, R.grey[3]); s.px(19, 1, R.grey[4]); s.px(14, 5, R.grey[4]); s.px(16, 4, R.grey[4]);
      s.ring(13, 12, 2.5, R.metal[1]); s.ring(18, 12, 2.5, R.metal[1]); s.px(13, 12, R.ink[0]); s.px(18, 12, R.ink[0]); s.px(15, 11, R.metal[1]);
      s.rect(14, 16, 3, 1, R.skin[1]); s.px(11, 14, R.pink[2]); s.px(20, 14, R.pink[2]);
      s.rect(12, 19, 9, 2, R.wall[4]); // collar
    }, mx - 17, my - 50);

    // ---------- the hero: bucket hat with a leaf pin, teal rain jacket, yellow backpack ----------
    const hx = 160, hy = 210;
    dropShadow(hx + 2, hy, 10, 3);
    sprite(26, 42, s => {
      // backpack (behind, on the left)
      s.rect(1, 18, 8, 13, R.gold[2]); s.rect(1, 18, 8, 2, R.gold[3]); s.rect(1, 26, 8, 1, R.gold[1]); s.rect(2, 27, 5, 3, R.gold[1]); s.rect(1, 18, 2, 13, R.gold[3]);
      // legs + boots
      s.rect(8, 32, 4, 5, R.skin[3]); s.rect(14, 32, 4, 5, R.skin[2]);
      s.rect(7, 36, 6, 4, R.floor[1]); s.rect(14, 36, 6, 4, R.floor[1]); s.rect(7, 36, 6, 1, R.floor[3]); s.rect(14, 36, 6, 1, R.floor[2]);
      // shorts
      s.rect(7, 29, 12, 4, R.pant[2]); s.rect(15, 29, 4, 4, R.pant[1]);
      // jacket
      s.rect(6, 18, 15, 12, R.jak[3]); s.rect(17, 18, 4, 12, R.jak[2]); s.rect(13, 19, 1, 10, R.jak[1]); s.rect(6, 18, 15, 1, R.jak[4]); s.rect(6, 28, 15, 2, R.jak[2]);
      s.rect(9, 18, 2, 7, R.gold[1]); // strap
      // front arm reaching toward the table
      s.rect(19, 20, 5, 4, R.jak[3]); s.rect(19, 23, 5, 1, R.jak[1]); s.rect(23, 19, 3, 4, R.skin[3]);
      // head
      s.ell(13, 12, 7.5, 7, R.skin[3]); s.ell(14, 13, 5.5, 5, R.skin[4]);
      s.ell(10, 9, 6, 4, R.hair[3]); s.rect(5, 9, 4, 7, R.hair[3]); s.rect(5, 13, 3, 3, R.hair[2]); s.px(19, 10, R.hair[3]); s.px(18, 9, R.hair[4]);
      // bucket hat
      s.ell(13, 6, 11, 3, R.hog[3]); s.ell(13, 6, 11, 1.5, R.hog[4]); s.ell(13, 3, 7, 4, R.hog[4]); s.rect(6, 4, 14, 2, R.hog[2]); s.px(10, 1, R.hog[5]);
      s.ell(19, 4, 2.5, 1.5, R.leaf[4]); s.px(18, 3, R.leaf[5]);
      // face (looking right)
      s.rect(14, 11, 2, 3, R.ink[0]); s.px(14, 11, R.wall[5]); s.rect(18, 11, 2, 3, R.ink[0]); s.px(18, 11, R.wall[5]);
      s.px(16, 16, R.skin[1]); s.px(17, 16, R.skin[1]); s.px(12, 14, R.pink[2]); s.px(20, 14, R.pink[2]);
    }, hx - 13, hy - 40);
  },
  sunFloor() {
    const { pb, shadePoly, lt, WIN } = this._ctx;
    for (const [a, b] of WIN) {
      const m = (a + b) / 2, sh = 38, y0 = 78, y1 = 150;
      const quad = (xa, xb, ya, yb) => { const f = t => (t - y0) / (y1 - y0) * sh; return [[xa + 14 + f(ya), ya], [xb + 14 + f(ya), ya], [xb + 14 + f(yb), yb], [xa + 14 + f(yb), yb]]; };
      // four panes of light (the mullion cross stays in shadow), dithered rim
      for (const [xa, xb] of [[a, m - 1], [m + 2, b]]) for (const [ya, yb] of [[y0, 112], [115, y1]]) {
        shadePoly(quad(xa - 2, xb + 2, ya - 1, yb + 1), 1, 0.5, lt); shadePoly(quad(xa, xb, ya, yb), 1, 1, lt); shadePoly(quad(xa + 4, xb - 4, ya + 3, yb - 3), 1, 0.3, lt);
      }
    }
  },
  light() {
    const { R, pb, r, shadePoly, lt, WIN, sprite } = this._ctx;
    // dusty light shafts in the air from the windows, sparse dither
    for (const [a, b] of WIN) {
      shadePoly([[a + 2, 12], [b - 2, 12], [b + 54, 150], [a + 54, 150]], 1, 0.13, lt);
      for (let i = 0; i < 14; i++) { const t = r(), x = a + 6 + (b - a - 12) * r() + t * 50, y = 16 + t * 128; pb.px(x, y, i % 3 ? R.glow[4] : R.wall[5]); }
    }
    // dark foreground: ivy hanging from the beam (top-right) and a tall leaf plant cut by the left edge
    const ivy = new PB(480, 270);
    for (let k = 0; k < 6; k++) { const x0 = 432 + k * 9, len = 18 + ((k * 13) % 5) * 7; for (let t = 0; t < len; t += 3) { const x = x0 + Math.sin(t * 0.3 + k) * 3, y = 2 + t; ivy.ell(x, y, 3.5, 2.5, (t / 3 + k) % 2 ? R.leaf[1] : R.leaf[2]); ivy.px(x - 1, y - 1, R.leaf[3]); } }
    ivy.rect(424, 0, 56, 4, R.leaf[1]);
    pb.draw(ivy.outline(R.leaf[0]), 0, 0);
    const fg = new PB(480, 270);
    for (let k = 0; k < 7; k++) { const a = -1.9 + k * 0.32, len = 34 + (k % 3) * 8; for (let t = 0; t < len; t += 2) { const x = -6 + Math.cos(a) * t * 0.7 + t * 0.15, y = 226 + Math.sin(a) * t; const sz = 4.5 - t / len * 2.5; fg.ell(x, y, sz, sz * 0.8, (t / 2 + k) % 3 ? R.leaf[1] : R.leaf[2]); } }
    pb.draw(fg.outline(R.leaf[0]), 0, 0);
    // selection cursor over the chosen creature (bobbing arrow + sparkle)
    const [sx, sy] = this._sel;
    sprite(11, 8, s => { s.poly([[0, 0], [11, 0], [5.5, 7]], R.gold[3]); s.poly([[0, 0], [11, 0], [11, 2], [0, 2]], R.gold[4]); s.px(5, 6, R.gold[1]); }, sx - 5, sy - 9, null);
  },
  hud() {
    const { R, pb, t5, t5w, sprite } = this._ctx;
    // panel: dark plum, gold double frame with corner studs
    const panel = (x, y, pw, ph) => {
      pb.rect(x + 2, y + 2, pw, ph, R.ink[0]); // drop shadow
      pb.rect(x, y, pw, ph, R.gold[1]); pb.rect(x + 1, y + 1, pw - 2, ph - 2, R.gold[3]); pb.rect(x + 2, y + 2, pw - 4, ph - 4, R.ui[0]);
      pb.rect(x + 3, y + 3, pw - 6, ph - 6, R.ui[2]); pb.rect(x + 3, y + 3, pw - 6, 1, R.ui[3]);
      for (const [cx, cy] of [[x, y], [x + pw - 3, y], [x, y + ph - 3], [x + pw - 3, y + ph - 3]]) { pb.rect(cx, cy, 3, 3, R.gold[4]); pb.px(cx + 1, cy + 1, R.gold[2]); }
    };
    // --- party bar (top-left): six empty pod slots
    panel(6, 6, 102, 21);
    t5('PARTY', 11, 13, R.txt[1], R.ink[0]);
    for (let i = 0; i < 6; i++) { const x = 46 + i * 10, y = 16; pb.disc(x, y, 3.5, R.ui[1]); pb.ring(x, y, 3.5, R.ui[4]); if (i === 0) { pb.ring(x, y, 3.5, R.gold[3]); pb.px(x, y - 1, R.gold[3]); } }

    // --- dialogue box (bottom-left) with a name tab
    const DX = 6, DY = 222, DW = 296, DH = 42;
    panel(DX, DY, DW, DH);
    const name = 'KEEPER ROWAN', nw = t5w(name) + 10;
    pb.rect(DX + 8, DY - 9, nw + 2, 12, R.ink[0]); pb.rect(DX + 7, DY - 10, nw, 12, R.gold[1]); pb.rect(DX + 8, DY - 9, nw - 2, 10, R.gold[3]); pb.rect(DX + 8, DY - 9, nw - 2, 1, R.gold[4]);
    t5(name, DX + 12, DY - 7, R.ui[0]);
    t5('THREE FRIENDS, THREE BLOOM PODS.', DX + 10, DY + 9, R.txt[1], R.ink[0]);
    t5('WHO WILL WALK WITH YOU, TAM?', DX + 10, DY + 21, R.txt[0], R.ink[0]);
    pb.poly([[DX + DW - 14, DY + 31], [DX + DW - 7, DY + 31], [DX + DW - 10.5, DY + 35]], R.gold[3]);

    // --- creature card (bottom-right)
    const CX = 310, CY = 188, CW = 164, CH = 76;
    panel(CX, CY, CW, CH);
    // portrait frame with a mini Glimmoth on glow
    pb.rect(CX + 7, CY + 8, 34, 34, R.gold[1]); pb.rect(CX + 8, CY + 9, 32, 32, R.glow[2]); pb.disc(CX + 24, CY + 25, 13, R.glow[3]); pb.disc(CX + 24, CY + 25, 8, R.glow[4]);
    sprite(26, 24, s => {
      s.ell(5, 9, 5, 6, R.wing[3]); s.ell(21, 9, 5, 6, R.wing[3]); s.disc(5, 8, 2, R.glow[3]); s.disc(21, 8, 2, R.glow[3]);
      s.ell(7, 16, 4, 4, R.wing[2]); s.ell(19, 16, 4, 4, R.wing[2]);
      s.ell(13, 13, 6, 7, R.wing[4]); s.ell(12, 11, 4, 4, R.wing[5]); s.ell(13, 18, 4, 2.5, R.glow[3]);
      s.line(11, 6, 9, 1, R.wing[1]); s.line(15, 6, 17, 1, R.wing[1]); s.px(9, 0, R.glow[4]); s.px(17, 0, R.glow[4]);
      s.rect(10, 11, 2, 3, R.ink[0]); s.rect(15, 11, 2, 3, R.ink[0]); s.px(10, 11, R.wall[5]); s.px(15, 11, R.wall[5]);
    }, CX + 11, CY + 13, null);
    t5('GLIMMOTH', CX + 48, CY + 9, R.txt[1], R.ink[0]);
    t5('LV 5', CX + 48 + t5w('GLIMMOTH') + 8, CY + 9, R.gold[3], R.ink[0]);
    // type chip
    pb.rect(CX + 48, CY + 20, 30, 10, R.gold[1]); pb.rect(CX + 49, CY + 21, 28, 8, R.glow[2]); t5('GLOW', CX + 51, CY + 22, R.ui[0]);
    pb.rect(CX + 82, CY + 20, 26, 10, R.ui[1]); pb.rect(CX + 83, CY + 21, 24, 8, R.ui[3]); t5('BUG', CX + 86, CY + 22, R.txt[1]);
    // HP bar
    t5('HP', CX + 48, CY + 35, R.gold[3], R.ink[0]);
    const bx = CX + 62, by = CY + 35, bw = 92;
    pb.rect(bx - 1, by - 1, bw + 2, 9, R.ink[0]); pb.rect(bx, by, bw, 7, R.ui[1]); pb.rect(bx, by, bw, 7, R.hp[2]); pb.rect(bx, by, bw, 2, R.hp[3]); pb.rect(bx, by + 5, bw, 2, R.hp[1]);
    t5('22/22', CX + CW - 8 - t5w('22/22'), CY + 46, R.txt[1], R.ink[0]);
    // XP pips
    for (let i = 0; i < 10; i++) pb.rect(CX + 48 + i * 4, CY + 48, 3, 3, i < 3 ? R.blob[4] : R.ui[1]);
    // choices
    pb.rect(CX + 7, CY + 56, CW - 14, 1, R.ui[4]);
    t5('>', CX + 10, CY + 61, R.gold[3], R.ink[0]); t5('CHOOSE', CX + 18, CY + 61, R.txt[1], R.ink[0]); t5('LOOK', CX + 70, CY + 61, R.txt[0], R.ink[0]); t5('BACK', CX + 114, CY + 61, R.txt[0], R.ink[0]);
  },
};
