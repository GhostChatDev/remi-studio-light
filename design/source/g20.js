// 20 Tactics RPG (grid, turn-based) — isometric pixel art: 480x270 x4, 2:1 diamond tiles (32x16), 8 px per height level,
// clean stair-step tile edges, three-tone faces from a top-left light, dithered blue move / red attack overlays.
GENRES['20'] = {
  draw(ctx) {
    const w = 480, h = 270, r = RNG(2020);
    const R = {
      sky: ['#18223e', '#24365a', '#344e7a', '#4a6a98', '#6a8ab4'],
      grass: ['#1e3a24', '#2e5a2e', '#4a8a3a', '#72b246', '#a8d866'],
      dirt: ['#24161a', '#422a22', '#664230', '#8c5e3e', '#b08054'],
      stone: ['#262636', '#404258', '#62667e', '#8e92a8', '#c0c4d2'],
      water: ['#10264a', '#1a4478', '#286ca6', '#52a2d6', '#b4e6ff'],
      wood: ['#341e16', '#583620', '#84562e', '#b28048'],
      leaf: ['#10261c', '#1a4028', '#2a6034', '#428a40'],
      mv: ['#1e48b8', '#4a8cff', '#a8d0ff'], at: ['#a82234', '#ff4a50', '#ffb4a8'],
      blue: ['#18245e', '#2844a8', '#4a76e4', '#8ab2ff'], red: ['#461216', '#842028', '#c43838', '#ee7656'],
      metal: ['#363a4c', '#666c86', '#a4acc2', '#e6eaf4'], skin: ['#8a4a3a', '#d08a6a', '#f6c09a'],
      hood: ['#1c4628', '#2c763a', '#56ac4a'], robe: ['#281a48', '#482a78', '#7848ae', '#ae88de'],
      bone: ['#847e74', '#c4bcac', '#eee8dc'], gold: ['#9c6c18', '#dcac30', '#ffe07c'],
      ui: ['#08081a', '#141430', '#222248', '#36366a', '#8888b8', '#f0f0ff'], hpG: ['#1e7a3a', '#5ad06a'],
    };
    const PAL = Object.values(R).flat();
    const pb = new PB(w, h);
    const RL20 = { isSky: v => R.sky.some(c => c32(c) === v) };
    // ---------- sky backdrop (dithered) + clouds ----------
    pb.vgrad(0, 0, w, h, [R.sky[0], R.sky[1], R.sky[2], R.sky[3]]);
    for (const [x, y, l] of [[20, 120, 90], [360, 70, 110], [400, 210, 70], [30, 230, 80], [180, 252, 120]]) { pb.rect(x, y, l, 4, R.sky[4]); pb.rect(x + 8, y - 3, l - 30, 3, R.sky[4]); pb.rect(x + 4, y + 4, l - 10, 2, R.sky[3]); }

    // far floating islands (air between: light, cool, low contrast)
    for (const [x, y, s2] of [[54, 150, 1], [446, 140, 0.8]]) {
      pb.poly([[x - 22 * s2, y], [x + 22 * s2, y], [x + 14 * s2, y + 8 * s2], [x + 4 * s2, y + 20 * s2], [x - 6 * s2, y + 12 * s2], [x - 16 * s2, y + 7 * s2]], R.sky[3]);
      pb.rect(x - 22 * s2, y - 2, 44 * s2, 3, R.sky[4]);
      for (let k = 0; k < 3; k++) pb.poly([[x - 12 * s2 + k * 9 * s2, y - 1], [x - 8 * s2 + k * 9 * s2, y - 10 * s2], [x - 4 * s2 + k * 9 * s2, y - 1]], R.sky[4]);
    }
    // ---------- map ----------
    const HM = ['3332211100', '3322111001', '3221110011', '2211100111', '2111001112', '1110011122', '1100111222', '1001112233', '0011122233', '0011122333'];
    const N = 10, OX = 236, OY = 46, TH = 8;
    const hgt = (i, j) => +HM[j][i];
    const type = (i, j) => { const v = hgt(i, j); if (v === 0) return (j === 5 && (i === 3 || i === 4)) ? 'bridge' : 'water'; if (v === 3) return 'stone'; if ((i === 1 && j >= 4 && j <= 6) || (i === 2 && j === 6)) return 'dirt'; return 'grass'; };
    const H2 = (i, j) => { const t = type(i, j); return t === 'bridge' || t === 'water' ? 1 : hgt(i, j); };
    const pos = (i, j) => [OX + (i - j) * 16, OY + (i + j) * 8 - H2(i, j) * TH];
    // diamond with clean 2:1 steps; fn(x, y, edge) chooses the colour per pixel
    const diamond = (sx, sy, fn) => { for (let k = 0; k < 16; k++) { const hw = k < 8 ? 2 * (k + 1) : 2 * (16 - k); for (let x = sx - hw; x < sx + hw; x++) { const edge = x < sx - hw + 2 || x >= sx + hw - 2 || k === 0 || k === 15; const c = fn(x, sy + k, edge, k); if (c) pb.px(x, sy + k, c); } } };
    const faces = (sx, sy, depth, left, right, lines) => {
      for (let x = sx - 16; x < sx; x++) { const ty = sy + 8 + Math.floor((x - (sx - 16)) / 2); for (let y = ty; y < ty + depth; y++) pb.px(x, y, lines && (y - ty) % 8 === 7 ? lines : left); }
      for (let x = sx; x < sx + 16; x++) { const ty = sy + 15 - Math.floor((x - sx) / 2); for (let y = ty; y < ty + depth; y++) pb.px(x, y, lines && (y - ty) % 8 === 7 ? lines : right); }
    };
    // movement (blue) + attack (red) ranges from the selected unit (BFS, jump 2, no water)
    const units = [
      { i: 4, j: 2, kind: 'knight', team: 0, sel: 1 }, { i: 1, j: 1, kind: 'archer', team: 0 }, { i: 2, j: 4, kind: 'mage', team: 0 },
      { i: 5, j: 5, kind: 'brute', team: 1 }, { i: 7, j: 4, kind: 'lancer', team: 1 }, { i: 8, j: 8, kind: 'archerE', team: 1 },
    ];
    const occupied = (i, j) => units.find(u => u.i === i && u.j === j);
    const land = (i, j) => i >= 0 && j >= 0 && i < N && j < N && type(i, j) !== 'water';
    const dist = {}, key = (i, j) => i + ',' + j; const sel = units[0];
    const q = [[sel.i, sel.j]]; dist[key(sel.i, sel.j)] = 0;
    while (q.length) { const [i, j] = q.shift(); const d = dist[key(i, j)]; if (d >= 4) continue; for (const [di, dj] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const a = i + di, b = j + dj; if (!land(a, b) || dist[key(a, b)] !== undefined || Math.abs(H2(a, b) - H2(i, j)) > 2) continue; const o = occupied(a, b); if (o && o.team !== 0) continue; dist[key(a, b)] = d + 1; q.push([a, b]); } }
    const blue = new Set(Object.keys(dist).filter(k => dist[k] > 0 && !occupied(...k.split(',').map(Number))));
    const red = new Set();
    for (const k of Object.keys(dist)) { const [i, j] = k.split(',').map(Number); for (const [di, dj] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const a = i + di, b = j + dj; if (land(a, b) && dist[key(a, b)] === undefined) red.add(key(a, b)); } }
    const CUR = { i: 5, j: 5 };
    const TOP = { grass: [R.grass[3], R.grass[2], R.grass[4]], stone: [R.stone[3], R.stone[2], R.stone[4]], dirt: [R.dirt[3], R.dirt[2], R.dirt[4]], water: [R.water[2], R.water[1], R.water[3]], bridge: [R.wood[2], R.wood[1], R.wood[3]] };
    for (let s = 0; s <= 2 * (N - 1); s++) for (let i = 0; i < N; i++) {
      const j = s - i; if (j < 0 || j >= N) continue;
      const t = type(i, j), hh = H2(i, j), [sx, sy] = pos(i, j), [cTop, cDark, cLight] = TOP[t];
      const depth = (hh + 1) * TH + (t === 'water' ? 4 : 0);
      // side faces: grass/dirt over soil strata; stone blocks; water shows the river bed
      if (t === 'stone') faces(sx, sy, depth, R.stone[2], R.stone[1], R.stone[0]);
      else if (t === 'water') faces(sx, sy + 3, depth - 3, R.water[1], R.water[0]);
      else if (t === 'bridge') { faces(sx, sy, 3, R.wood[1], R.wood[0]); for (const px of [sx - 12, sx + 10]) pb.rect(px, sy + 12, 2, 10, R.wood[0]); }
      else { faces(sx, sy, depth, R.dirt[3], R.dirt[2], R.dirt[1]); faces(sx, sy, 3, R.grass[2], R.grass[1]); }
      const oy = t === 'water' ? 3 : 0, g = RNG(i * 31 + j * 7);
      diamond(sx, sy + oy, (x, y, edge, k) => {
        if (t === 'bridge') return ((x - sx + 64) >> 2) % 2 ? cTop : cLight;
        if (edge && k < 8 && x < sx) return cLight; // lit back edge
        if (edge && (k >= 8)) return cDark;
        if (t === 'water') { const fl = (x * 7 + y * 13 + ((y * 5) % 7) * 3) % 23; return fl < 3 && (y & 1) ? R.water[3] : fl === 11 ? R.water[4] : cTop; }
        const v = g(); return v < 0.06 ? cDark : v < 0.11 ? cLight : cTop;
      });
      if (t === 'water') {
        // foam along the banks: light pixels on the water edge next to land
        for (const [di, dj, side] of [[-1, 0, 'ul'], [0, -1, 'ur'], [1, 0, 'dr'], [0, 1, 'dl']]) {
          const a = i + di, b = j + dj; if (a < 0 || b < 0 || a >= N || b >= N) continue; const tt = type(a, b); if (tt === 'water' || tt === 'bridge') continue;
          for (let k = 0; k < 8; k++) { const fx = side === 'ul' ? sx - 16 + k * 2 : side === 'ur' ? sx + k * 2 : side === 'dr' ? sx + 14 - k * 2 : sx - 2 - k * 2, fy = sy + 3 + (side === 'ul' ? 7 - k : side === 'ur' ? k : side === 'dr' ? 8 + k : 15 - k);
            if ((k + i + j) % 3 !== 2) { pb.px(fx, fy + (side === 'ul' || side === 'ur' ? 1 : -1), R.water[4]); pb.px(fx + 1, fy + (side === 'ul' || side === 'ur' ? 1 : -1), R.water[3]); } }
        }
      }
      if (t === 'grass') for (let n = 0; n < 3; n++) { const x = sx - 8 + (g() * 16 | 0), y = sy + 5 + (g() * 6 | 0); pb.px(x, y, R.grass[4]); pb.px(x + 1, y - 1, R.grass[4]); }
      if (t === 'stone') { pb.line(sx - 6, sy + 6, sx - 1, sy + 9, R.stone[2]); pb.px(sx + 5, sy + 10, R.stone[2]); }
      // range overlays (dithered fill + solid rim) and the cursor
      const k2 = key(i, j), isB = blue.has(k2), isR = red.has(k2);
      if (isB || isR) { const C = isB ? R.mv : R.at; diamond(sx, sy, (x, y, edge, k) => edge ? (k === 0 || k === 15 ? C[2] : C[1]) : ((x + y) % 2 === 0 && k % 2 === 0 ? C[0] : ((x + y) % 4 === 1 && k % 4 === 1 ? C[1] : null))); }
      if (i === CUR.i && j === CUR.j) diamond(sx, sy - 2, (x, y, edge) => edge ? R.ui[5] : null);
      // scenery
      if ((i === 0 && j === 3) || (i === 9 && j === 2) || (i === 6 && j === 8) || (i === 0 && j === 6)) tree(sx, sy + 8);
      if (i === 9 && j === 1) pillar(sx, sy + 8);
      const u = occupied(i, j); if (u) unitDraw(u, sx, sy + 8);
    }
    function tree(x, y) { const t = new PB(w, h); t.rect(x - 1, y - 8, 3, 8, R.wood[1]); for (let k = 0; k < 3; k++) t.poly([[x - 9 + k * 2, y - 6 - k * 7], [x + 1, y - 18 - k * 7], [x + 11 - k * 2, y - 6 - k * 7]], R.leaf[2 + (k % 2)]); t.rim(c => R.leaf[3], -1, -1); pb.ell(x + 1, y, 8, 3, R.grass[1]); pb.draw(t.outline(R.leaf[0])); }
    function pillar(x, y) { const t = new PB(w, h); t.rect(x - 4, y - 22, 9, 22, R.stone[3]); t.rect(x + 2, y - 22, 3, 22, R.stone[2]); t.rect(x - 5, y - 24, 11, 3, R.stone[4]); t.rect(x - 5, y - 2, 11, 3, R.stone[2]); t.px(x - 1, y - 14, R.stone[1]); t.px(x, y - 13, R.stone[1]); pb.draw(t.outline(R.stone[0])); }
    function unitDraw(u, x, y) {
      const T = u.team ? R.red : R.blue, t = new PB(w, h);
      // team ring on the tile
      for (let a = 0; a < 360; a += 6) pb.px(x + Math.cos(a * Math.PI / 180) * 8, y + Math.sin(a * Math.PI / 180) * 3.5, T[2]);
      pb.ell(x, y, 6, 2.5, R.ui[1]);
      if (u.kind === 'knight') {
        t.poly([[x - 5, y - 15], [x + 5, y - 15], [x + 6, y - 4], [x - 7, y - 3]], T[1]);
        t.rect(x - 3, y - 6, 2, 6, R.metal[1]); t.rect(x + 1, y - 6, 2, 6, R.metal[1]);
        t.rect(x - 4, y - 14, 8, 8, R.metal[2]); t.rect(x - 2, y - 13, 4, 7, T[2]); t.px(x - 1, y - 11, R.gold[2]); t.px(x, y - 11, R.gold[2]);
        t.disc(x, y - 17, 3.5, R.metal[2]); t.rect(x - 2, y - 17, 5, 1, R.ui[0]); t.rect(x - 1, y - 23, 2, 3, R.gold[2]);
        t.line(x + 6, y - 26, x + 5, y - 1, R.wood[3]); t.poly([[x + 4.5, y - 26], [x + 6.5, y - 31], [x + 8, y - 26]], R.metal[3]);
        t.rect(x - 8, y - 13, 4, 7, T[3]); t.rect(x - 7, y - 11, 2, 2, R.gold[1]);
      } else if (u.kind === 'archer' || u.kind === 'archerE') {
        const C = u.team ? R.red : R.hood;
        t.rect(x - 2, y - 5, 2, 5, R.dirt[1]); t.rect(x + 1, y - 5, 2, 5, R.dirt[1]);
        t.rect(x - 3, y - 12, 7, 7, C[1]); t.rect(x - 2, y - 11, 5, 2, R.dirt[2]);
        t.disc(x, y - 15, 3.5, C[2]); t.rect(x - 1, y - 15, 3, 2, R.skin[2]); t.px(x, y - 15, R.ui[0]);
        for (let a = -70; a <= 70; a += 10) t.px(x + 6 + Math.cos(a * Math.PI / 180) * 2, y - 10 + Math.sin(a * Math.PI / 180) * 7, R.wood[3]);
        t.line(x + 6, y - 17, x + 6, y - 3, R.bone[2]);
        t.rect(x - 5, y - 14, 2, 7, R.wood[1]); t.px(x - 5, y - 15, R.bone[2]); t.px(x - 4, y - 15, R.bone[2]);
      } else if (u.kind === 'mage') {
        t.poly([[x - 5, y], [x + 5, y], [x + 3, y - 12], [x - 3, y - 12]], R.robe[2]); t.poly([[x + 1, y], [x + 5, y], [x + 3, y - 12], [x + 1, y - 12]], R.robe[1]);
        t.rect(x - 1, y - 11, 2, 9, R.gold[1]);
        t.disc(x, y - 14, 3, R.skin[2]); t.px(x + 1, y - 14, R.ui[0]); t.rect(x - 2, y - 12, 5, 2, R.bone[2]);
        t.ell(x, y - 17, 6, 1.5, R.robe[1]); t.poly([[x - 3, y - 17], [x + 3, y - 17], [x + 4, y - 26]], R.robe[2]);
        t.line(x - 7, y - 22, x - 6, y, R.wood[2]); t.disc(x - 7, y - 23, 2, R.gold[2]); t.px(x - 7, y - 23, R.ui[5]);
      } else if (u.kind === 'brute') {
        t.rect(x - 5, y - 6, 4, 6, R.dirt[1]); t.rect(x + 1, y - 6, 4, 6, R.dirt[1]);
        t.ell(x, y - 11, 7, 6, T[2]); t.ell(x - 1, y - 12, 5, 4, T[3]); t.rect(x - 6, y - 8, 12, 2, R.dirt[2]);
        t.disc(x, y - 18, 3.5, R.metal[2]); t.rect(x - 2, y - 18, 4, 1, R.gold[2]);
        t.line(x - 3, y - 20, x - 6, y - 24, R.bone[2]); t.line(x + 3, y - 20, x + 6, y - 24, R.bone[2]);
        t.line(x - 8, y - 22, x - 7, y - 2, R.wood[2]); t.poly([[x - 8, y - 23], [x - 14, y - 26], [x - 14, y - 16], [x - 8, y - 18]], R.metal[2]); t.line(x - 14, y - 25, x - 14, y - 17, R.metal[3]);
      } else if (u.kind === 'lancer') {
        t.poly([[x - 5, y - 2], [x + 5, y - 2], [x + 3, y - 13], [x - 3, y - 13]], T[1]);
        t.rect(x - 2, y - 2, 1, 2, R.bone[1]); t.rect(x + 2, y - 2, 1, 2, R.bone[1]);
        t.rect(x - 3, y - 12, 6, 3, R.bone[1]); t.disc(x, y - 16, 3.5, R.bone[2]); t.rect(x - 2, y - 16, 2, 2, R.ui[0]); t.rect(x + 1, y - 16, 2, 2, R.ui[0]); t.rect(x - 1, y - 13, 3, 1, R.bone[0]);
        t.line(x - 7, y - 28, x - 5, y, R.wood[2]); t.poly([[x - 9, y - 28], [x - 7, y - 33], [x - 5, y - 28]], R.metal[3]);
        t.rect(x + 3, y - 12, 5, 8, T[2]); t.rect(x + 4, y - 10, 3, 4, R.bone[1]);
      }
      t.rim(c => { const m = { [c32(T[1])]: T[2], [c32(T[2])]: T[3] }; return m[c32(c)] || c; }, -1, -1);
      pb.draw(t.outline(R.ui[0]));
      // hp bar
      const hp = { knight: 0.8, archer: 1, mage: 0.55, brute: 0.65, lancer: 0.9, archerE: 1 }[u.kind];
      pb.rect(x - 6, y - 30, 12, 3, R.ui[0]); pb.rect(x - 5, y - 29, Math.round(10 * hp), 1, u.team ? R.red[3] : R.hpG[1]);
      if (u.sel) { pb.poly([[x - 4, y - 37], [x + 5, y - 37], [x + 0.5, y - 32]], R.gold[2]); pb.rect(x - 4, y - 38, 9, 1, R.gold[1]); }
    }

    // ---------- under the island: a tapering rock root, drawn behind the island faces ----------
    { const under = new PB(w, h);
      under.poly([[76, 133], [236, 213], [396, 133], [380, 146], [350, 160], [322, 178], [300, 196], [276, 222], [252, 244], [238, 256], [222, 240], [196, 214], [160, 186], [128, 166], [100, 150]], R.dirt[1]);
      under.poly([[236, 213], [396, 133], [380, 146], [350, 160], [322, 178], [300, 196], [276, 222], [252, 244], [238, 256]], R.dirt[0]);
      for (let k = 0; k < 9; k++) { const x = 120 + k * 28, y = 150 + Math.abs(k - 4) * -10 + 60; under.line(x, y - 20, x + (k % 2 ? 2 : -2), y + 6 + (k % 3) * 4, R.wood[0]); }
      for (let i = 0; i < under.d.length; i++) if (under.d[i] && pb.d[i] && RL20.isSky(pb.d[i])) pb.d[i] = under.d[i];
      // stone chunks and a dithered fade into the sky at the tip
      // strata lines and a dithered fade into the sky toward the tip
      for (let y = 140; y < 258; y += 9) for (let x = 60; x < 400; x++) { const v = pb.get(x, y); if ((v === c32(R.dirt[1]) || v === c32(R.dirt[0])) && (x + y) % 5) pb.px(x, y, v === c32(R.dirt[1]) ? R.dirt[0] : R.wood[0]); }
      for (let y = 200; y < 258; y++) for (let x = 180; x < 300; x++) { const v = pb.get(x, y); if ((v === c32(R.dirt[1]) || v === c32(R.dirt[0]) || v === c32(R.wood[0])) && (BAYER[y & 3][x & 3] + 0.5) / 16 < (y - 200) / 70) pb.px(x, y, R.sky[1]); }
    }
    // ---------- waterfalls where the river spills off both edges ----------
    for (const [i, j, side] of [[0, 9, 'L'], [1, 9, 'L'], [9, 0, 'R']]) {
      const [sx, sy] = pos(i, j);
      for (let x = (side === 'L' ? sx - 16 : sx); x < (side === 'L' ? sx : sx + 16); x++) {
        const top = side === 'L' ? sy + 3 + 8 + Math.floor((x - (sx - 16)) / 2) : sy + 3 + 15 - Math.floor((x - sx) / 2), len = 46 + ((x * 7) % 9);
        for (let y = top; y < top + len; y++) {
          const f = (y - top) / len, th = (BAYER[y & 3][x & 3] + 0.5) / 16; if (f > 0.55 && th < (f - 0.55) * 2.2) continue;
          const st = (x * 5 + Math.floor(y / 3)) % 7; pb.px(x, y, st === 0 ? R.water[4] : st < 3 ? R.water[3] : R.water[2]);
        }
      }
      const mx = side === 'L' ? sx - 8 : sx + 8, my = (side === 'L' ? sy + 15 : sy + 15) + 50;
      for (let k = 0; k < 14; k++) { const a = k / 14 * Math.PI * 2; pb.px(mx + Math.cos(a) * (8 + (k % 3) * 3), my + Math.sin(a) * 3, R.water[4]); }
    }
    // ---------- foreground: dark mist drifting across the bottom, partly out of frame ----------
    { const mist = new PB(w, h); for (const [x, y, rx, ry] of [[200, 270, 26, 9], [232, 266, 20, 9], [262, 272, 30, 10], [300, 268, 22, 8], [336, 274, 34, 10], [380, 270, 20, 8]]) mist.ell(x, y, rx, ry, R.sky[0]);
      mist.rim(() => R.sky[1], 0, -1); pb.draw(mist); }
    // ---------- HUD ----------
    const win = (x, y, ww, hh) => { pb.rect(x, y, ww, hh, R.ui[0]); pb.rect(x + 1, y + 1, ww - 2, hh - 2, R.ui[4]); pb.rect(x + 2, y + 2, ww - 4, hh - 4, R.ui[1]); pb.dith(x + 2, y + 2, ww - 4, (hh - 4) >> 1, R.ui[2], R.ui[1], 0.5); pb.rect(x + 2, y + 2, ww - 4, 1, R.ui[3]); };
    const face = (x, y, kind, team, sz = 14) => {
      const T = team ? R.red : R.blue; pb.rect(x, y, sz, sz, R.ui[0]); pb.rect(x + 1, y + 1, sz - 2, sz - 2, T[1]); pb.rect(x + 1, y + 1, sz - 2, 2, T[2]);
      const cx = x + sz / 2, cy = y + sz / 2 + 1, s = sz / 14;
      if (kind === 'knight') { pb.disc(cx, cy, 4 * s, R.metal[2]); pb.rect(cx - 3 * s, cy - s, 6 * s, s, R.ui[0]); pb.rect(cx - s, cy - 6 * s, 2 * s, 2 * s, R.gold[2]); }
      if (kind === 'archer' || kind === 'archerE') { pb.disc(cx, cy, 4 * s, team ? R.red[2] : R.hood[2]); pb.rect(cx - 2 * s, cy - s, 4 * s, 3 * s, R.skin[2]); }
      if (kind === 'mage') { pb.poly([[cx - 4 * s, cy - s], [cx + 4 * s, cy - s], [cx + 2 * s, cy - 7 * s]], R.robe[2]); pb.disc(cx, cy + s, 3 * s, R.skin[2]); }
      if (kind === 'brute') { pb.disc(cx, cy, 4 * s, R.metal[2]); pb.line(cx - 3 * s, cy - 3 * s, cx - 5 * s, cy - 6 * s, R.bone[2]); pb.line(cx + 3 * s, cy - 3 * s, cx + 5 * s, cy - 6 * s, R.bone[2]); pb.rect(cx - 2 * s, cy, 4 * s, s, R.gold[2]); }
      if (kind === 'lancer') { pb.disc(cx, cy, 4 * s, R.bone[2]); pb.rect(cx - 2 * s, cy - s, s * 1.5, s * 1.5, R.ui[0]); pb.rect(cx + s, cy - s, s * 1.5, s * 1.5, R.ui[0]); }
    };
    // turn order
    win(4, 4, 176, 30);
    ptext(pb, 'TURN', 9, 9, R.ui[4]); ptext(pb, '5', 13, 18, R.gold[2], 2);
    const order = [['knight', 0], ['brute', 1], ['mage', 0], ['lancer', 1], ['archer', 0], ['archerE', 1]];
    order.forEach(([k, t], n) => { if (n === 0) { pb.rect(28, 7, 22, 24, R.gold[2]); face(30, 9, k, t, 18); } else face(36 + n * 22, 12, k, t, 16); });
    pb.poly([[52, 17], [56, 20], [52, 23]], R.gold[2]);
    // target forecast (cursor on the brute)
    win(334, 4, 142, 46);
    face(339, 9, 'brute', 1, 18);
    ptext(pb, 'VORG', 361, 9, R.ui[5]); ptext(pb, 'BRUTE', 381 + 1, 9, R.red[3]);
    ptext(pb, 'HP', 361, 18, R.ui[4]); pb.rect(372, 18, 60, 5, R.ui[0]); pb.rect(373, 19, 38, 3, R.red[3]); pb.rect(397, 19, 14, 3, R.ui[5]); ptext(pb, '20/30', 436, 18, R.ui[5]);
    ptext(pb, 'HIT', 339, 32, R.ui[4]); ptext(pb, '82%', 355, 32, R.gold[2]); ptext(pb, 'DMG', 375, 32, R.ui[4]); ptext(pb, '14', 391, 32, R.gold[2]); ptext(pb, 'BACK +20%', 405, 32, R.mv[2]);
    ptext(pb, 'TILE H1 GRASS', 339, 41, R.ui[4]);
    // unit info panel (selected unit)
    win(4, 196, 178, 70);
    pb.rect(8, 201, 34, 34, R.gold[1]); face(9, 202, 'knight', 0, 32);
    ptext(pb, 'SERA', 47, 202, R.ui[5], 2); ptext(pb, 'LV 7', 150, 202, R.gold[2]);
    ptext(pb, 'LANCE KNIGHT', 47, 215, R.mv[2]);
    ptext(pb, 'HP', 47, 225, R.ui[4]); pb.rect(58, 225, 70, 5, R.ui[0]); pb.rect(59, 226, 54, 3, R.hpG[1]); ptext(pb, '32/40', 132, 225, R.ui[5]);
    ptext(pb, 'MP', 47, 233, R.ui[4]); pb.rect(58, 233, 70, 5, R.ui[0]); pb.rect(59, 234, 41, 3, R.mv[1]); ptext(pb, '12/20', 132, 233, R.ui[5]);
    pb.rect(8, 242, 170, 1, R.ui[3]);
    const st = [['MOV', '4'], ['JMP', '2'], ['ATK', '18'], ['DEF', '12'], ['SPD', '9']];
    st.forEach(([a, b], n) => { ptext(pb, a, 9 + n * 34, 247, R.ui[4]); ptext(pb, b, 9 + n * 34, 255, R.ui[5]); });
    // command menu
    win(398, 192, 78, 74);
    ['MOVE', 'ATTACK', 'SKILL', 'ITEM', 'WAIT'].forEach((c, n) => { const y = 199 + n * 13; if (n === 1) { pb.rect(402, y - 3, 70, 11, R.ui[3]); pb.poly([[404, y - 1], [408, y + 2], [404, y + 5]], R.gold[2]); } ptext(pb, c, 412, y, n === 1 ? R.gold[2] : R.ui[5]); });

    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
