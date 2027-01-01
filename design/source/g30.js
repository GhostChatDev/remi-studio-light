// 30 Studio / business management sim — isometric pixel cutaway, 480x270 x4, 2:1 diamond tiles (32x16).
// A tiny game studio ("Tiny Teapot") seen from above: desks, screens, staff with plain-English speech bubbles,
// a fish tank, plants, a lounge corner and a bottom stats bar (Hype, Fans, Bugs, Coins, project progress).
// Light from the top-left: every block shows a light top, a mid left face and a dark right face.
GENRES['30'] = {
  draw(ctx) {
    const w = 480, h = 270, r = RNG(3030);
    const R = {
      grass: ['#24443a', '#2e6040', '#3e8046', '#5aa04c', '#86c45a'],
      path: ['#5a5a74', '#8a8aa0', '#b4b6c6', '#dcdee6'],
      brick: ['#4a2234', '#7a3438', '#a84c42', '#d0704e'],
      wood: ['#4a2e36', '#74463e', '#9c664a', '#c08a5a', '#e2b070', '#f6d494'],
      wall: ['#4a4a72', '#6e7498', '#98a4c0', '#c4d2e0', '#e6f0f2', '#ffffff'],
      cap: ['#2a2442', '#463e62', '#6a6088'],
      desk: ['#3e2a3a', '#6a4a4a', '#a07a62', '#cca480', '#ecd4a8'],
      chair: ['#1e2038', '#30365a', '#46507e', '#6474a4'],
      mon: ['#141422', '#262a3e', '#3e4460', '#5e6688'],
      scr: ['#1a2c5a', '#2a56a0', '#4a94e0', '#8ad4ff', '#d8f8ff'],
      code: ['#3ac46a', '#f0d040', '#f070a0', '#a080ff'],
      leaf: ['#16382e', '#22603a', '#3a8a3e', '#62b448', '#a0dc62'],
      pot: ['#5a2a36', '#94443e', '#c86a4a', '#ec9a62'],
      water: ['#164a7a', '#2a7ab8', '#52b0e0', '#9ae0f4', '#e0fcff'],
      fish: ['#c0441e', '#f07a2a', '#ffc04a'],
      skinA: ['#9a5a4a', '#e0a07e', '#ffd2b0'],
      skinB: ['#6e3e2a', '#b0703e', '#dca068'],
      skinC: ['#3a2020', '#6a3e2e', '#9a6448'],
      hairK: ['#120e1e', '#2a2238', '#443a56'],
      hairB: ['#3a1e1a', '#6a3a24', '#9a5a32'],
      hairP: ['#7a2a5a', '#c04e8a', '#f08cbc'],
      hairY: ['#8a5a1e', '#d0a03a', '#f6d870'],
      red: ['#6a1e32', '#b8303e', '#ec5a4e', '#ff9a7a'],
      yel: ['#8a5a14', '#d8a02a', '#f6d24a', '#fff2a0'],
      grn: ['#1e5a3a', '#2e8a48', '#5ac458', '#a6ec7a'],
      pur: ['#3a225a', '#62409a', '#8e6ad0', '#c0a4f4'],
      blu: ['#1a2e6a', '#2e56b0', '#4a86e0', '#8abcff'],
      org: ['#7a3a1a', '#c4642a', '#f0943a', '#ffc070'],
      pant: ['#1a1a2e', '#2e3048', '#464a6a'],
      ui: ['#100e1e', '#1c1a32', '#2a2848', '#3c3a62', '#56548a', '#8a88b8'],
      paper: ['#b8b4c4', '#e8e6ee', '#ffffff'],
      gold: ['#7a4a14', '#c88a24', '#f6c640', '#fff0a0'],
      cat: ['#3a2a2a', '#5a4040', '#8a6a5a', '#b8988a'],
      ink: ['#0a0812'],
    };
    const PAL = Object.values(R).flat();
    const DK = new Map(), LT = new Map();
    for (const ramp of Object.values(R)) ramp.forEach((c, i) => { DK.set(c32(c), c32(ramp[Math.max(0, i - 1)])); LT.set(c32(c), c32(ramp[Math.min(ramp.length - 1, i + 1)])); });
    const dk = (v, n = 1) => { for (let i = 0; i < n; i++) v = DK.get(v) ?? v; return v; };
    const lt = (v, n = 1) => { for (let i = 0; i < n; i++) v = LT.get(v) ?? v; return v; };
    const pb = new PB(w, h);
    const bay = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    function shadePoly(pts, n = 1, dens = 1, map = dk) {
      let minX = 1e9, maxX = -1e9, minY = 1e9, maxY = -1e9;
      for (const [x, y] of pts) { minX = Math.min(minX, x); maxX = Math.max(maxX, x); minY = Math.min(minY, y); maxY = Math.max(maxY, y); }
      for (let y = Math.max(0, Math.floor(minY)); y <= Math.min(h - 1, maxY); y++) for (let x = Math.max(0, Math.floor(minX)); x <= Math.min(w - 1, maxX); x++) {
        const px = x + 0.5, py = y + 0.5; let ins = false;
        for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) { const [xi, yi] = pts[i], [xj, yj] = pts[j]; if ((yi > py) !== (yj > py) && px < (xj - xi) * (py - yi) / (yj - yi) + xi) ins = !ins; }
        if (!ins || (dens < 1 && bay(x, y) >= dens)) continue; const v = pb.get(x, y); if (v) pb.d[y * w + x] = map(v, n);
      }
    }
    function shadeEll(cx, cy, rx, ry, n = 1, dens = 1, map = dk) {
      for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
        const dx = (x + 0.5 - cx) / rx, dy = (y + 0.5 - cy) / ry; if (dx * dx + dy * dy > 1) continue;
        if (dens < 1 && bay(x, y) >= dens) continue; const v = pb.get(x, y); if (v) pb.d[y * w + x] = map(v, n);
      }
    }
    function sprite(sw, sh, fn, ox, oy, rim = true) {
      const s = new PB(sw, sh); fn(s);
      if (rim) s.rim(hx => hex32(lt(c32(hx))), -1, -1);
      pb.draw(s.outline(v => dk(v, 3)), ox, oy);
    }
    // ---------- iso helpers ----------
    const OX = 208, OY = 46, GX = 15, GY = 11;
    const P = (gx, gy, z = 0) => [Math.round(OX + (gx - gy) * 16), Math.round(OY + (gx + gy) * 8 - z)];
    // a block: light top, mid left face, dark right face, crisp edge lines
    function box(gx, gy, sx, sy, z0, hgt, ramp, opt = {}) {
      const n = ramp.length, top = opt.top || ramp[n - 2], left = opt.left || ramp[n - 3], right = opt.right || ramp[Math.max(0, n - 4)];
      const a = P(gx, gy, z0 + hgt), b = P(gx + sx, gy, z0 + hgt), c = P(gx + sx, gy + sy, z0 + hgt), d = P(gx, gy + sy, z0 + hgt);
      const b0 = P(gx + sx, gy, z0), c0 = P(gx + sx, gy + sy, z0), d0 = P(gx, gy + sy, z0);
      pb.poly([d, c, c0, d0], left); pb.poly([c, b, b0, c0], right); pb.poly([a, b, c, d], top);
      const hi = opt.hi || ramp[n - 1], ed = opt.edge || ramp[0];
      pb.line(d[0], d[1], c[0], c[1], hi); pb.line(c[0], c[1], b[0], b[1], hi);
      pb.line(a[0], a[1], b[0], b[1], ed); pb.line(a[0], a[1], d[0], d[1], ed); pb.line(d[0], d[1], d0[0], d0[1], ed); pb.line(b[0], b[1], b0[0], b0[1], ed);
      pb.line(d0[0], d0[1], c0[0], c0[1], ed); pb.line(c0[0], c0[1], b0[0], b0[1], ed);
      return { a, b, c, d, b0, c0, d0 };
    }
    // a flat quad on a wall. wall 'R' = the back-right wall (gy=0), 'L' = back-left wall (gx=0). u along the wall, z up.
    const WP = (wall, u, z) => wall === 'R' ? P(u, 0, z) : P(0, u, z);
    const wquad = (wall, u0, u1, z0, z1, col) => pb.poly([WP(wall, u0, z1), WP(wall, u1, z1), WP(wall, u1, z0), WP(wall, u0, z0)], col);
    const isoShadow = (gx, gy, sx, sy, grow = 0.25) => { shadePoly([P(gx - grow * 0.4, gy - grow * 0.4), P(gx + sx + grow, gy - grow * 0.4), P(gx + sx + grow, gy + sy + grow), P(gx - grow * 0.4, gy + sy + grow)], 1, 1); };
    this._c = { R, pb, r, dk, lt, shadePoly, shadeEll, sprite, P, box, wquad, WP, isoShadow, OX, OY, GX, GY, w, h, bay };
    this.ground(); this.room(); this.furniture(); this.people(); this.hud();
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  },
  ground() {
    const { R, pb, r, P, GX, GY, w, h, shadePoly } = this._c;
    // grass all round, dithered patches, a paved path
    pb.fill(R.grass[2]);
    for (let i = 0; i < 2600; i++) { const x = r() * w | 0, y = r() * h | 0; pb.px(x, y, r() < 0.5 ? R.grass[3] : R.grass[1]); if (r() < 0.15) pb.px(x, y - 1, R.grass[4]); }
    // paved path along the bottom-left of the building
    const pa = P(-2.5, GY + 0.6), pb2 = P(GX + 2, GY + 0.6), pc = P(GX + 2, GY + 3), pd = P(-2.5, GY + 3);
    pb.poly([pa, pb2, pc, pd], R.path[2]);
    for (let k = 0; k < 24; k++) { const a = P(-2.5 + k, GY + 0.6), b = P(-2.5 + k, GY + 3); pb.line(a[0], a[1], b[0], b[1], R.path[1]); }
    const m1 = P(-2.5, GY + 1.8), m2 = P(GX + 2, GY + 1.8); pb.line(m1[0], m1[1], m2[0], m2[1], R.path[1]);
    // round trees and bushes behind / beside the building
    const tree = (x, y, rad) => { pb.ell(x + 4, y + rad * 0.8, rad, rad * 0.45, R.grass[0]); pb.disc(x, y, rad, R.leaf[2]); pb.disc(x - rad * 0.25, y - rad * 0.25, rad * 0.7, R.leaf[3]); pb.disc(x - rad * 0.4, y - rad * 0.45, rad * 0.35, R.leaf[4]); for (let i = 0; i < 10; i++) { const a = r() * 6.28; pb.px(x + Math.cos(a) * rad * 0.8, y + Math.sin(a) * rad * 0.8, R.leaf[1]); } };
    shadePoly([P(GX, -0.3), P(GX + 2.2, 0.6), P(GX + 2.2, GY + 0.8), P(GX, GY + 0.2)], 1); // building shadow (light from top-left)
    // lawn sign with the studio's teapot logo, and flower beds
    { const x = 52, y = 196; pb.ell(x + 3, y + 1, 14, 3, R.grass[1]); pb.rect(x - 1, y - 12, 2, 13, R.wood[1]); pb.rect(x + 9, y - 12, 2, 13, R.wood[1]);
      pb.rect(x - 8, y - 28, 26, 17, R.wood[1]); pb.rect(x - 7, y - 27, 24, 15, R.wood[4]); pb.rect(x - 7, y - 27, 24, 1, R.wood[5]);
      pb.ell(x + 4, y - 19, 6, 4.5, R.red[2]); pb.rect(x - 1, y - 24, 10, 2, R.red[1]); pb.rect(x + 3, y - 26, 2, 2, R.red[1]); pb.line(x + 10, y - 20, x + 13, y - 23, R.red[2]); pb.rect(x - 4, y - 19, 3, 2, R.red[1]); pb.px(x + 1, y - 20, R.red[3]); pb.px(x + 2, y - 21, R.red[3]); }
    pb.ell(25, 207, 17, 6, R.grass[0]); pb.ell(24, 205, 16, 5.5, R.leaf[2]); pb.ell(22, 204, 11, 3, R.leaf[3]); for (let i = 0; i < 40; i++) { const a = r() * 6.28, d = Math.sqrt(r()); const x = 24 + Math.cos(a) * d * 13, y = 205 + Math.sin(a) * d * 4; pb.px(x, y, R.leaf[3]); pb.px(x, y - 1, [R.yel[2], R.red[3], R.paper[2], R.pur[3]][i % 4]); }
    tree(30, 30, 18); tree(56, 14, 12); tree(452, 26, 17); tree(430, 8, 11); tree(16, 120, 14); tree(466, 120, 13);
    for (const [x, y] of [[90, 26], [380, 22], [24, 76], [456, 80]]) { pb.ell(x, y, 9, 6, R.leaf[2]); pb.ell(x - 2, y - 2, 6, 3, R.leaf[3]); }
  },
  room() {
    const { R, pb, r, P, box, wquad, WP, GX, GY, shadePoly, lt, dk } = this._c;
    const SLAB = 7, WH = 42;
    // building slab (brick edge on the two front sides)
    pb.poly([P(0, GY), P(GX, GY), P(GX, GY, -SLAB), P(0, GY, -SLAB)], R.brick[2]);
    pb.poly([P(GX, GY), P(GX, 0), P(GX, 0, -SLAB), P(GX, GY, -SLAB)], R.brick[1]);
    for (let k = 0; k < 3; k++) { const z = -2 - k * 2; let a = P(0, GY, z), b = P(GX, GY, z); pb.line(a[0], a[1], b[0], b[1], R.brick[1]); a = P(GX, GY, z); b = P(GX, 0, z); pb.line(a[0], a[1], b[0], b[1], R.brick[0]); }
    // floor: warm planks running along gx, every tile row a slightly different tone
    pb.poly([P(0, 0), P(GX, 0), P(GX, GY), P(0, GY)], R.wood[3]);
    for (let st = 0; st < GY * 2; st++) { // half-tile plank strips, planks of random length
      let gx = -(r() * 2); const v0 = st / 2, v1 = v0 + 0.5;
      while (gx < GX) { const len = 1.5 + r() * 2.5, a = Math.max(0, gx), b = Math.min(GX, gx + len); const k = r(); const tone = k < 0.18 ? R.wood[2] : k < 0.3 ? R.wood[4] : R.wood[3];
        if (b > a) { pb.poly([P(a, v0), P(b, v0), P(b, v1), P(a, v1)], tone); const s0 = P(b, v0), s1 = P(b, v1); if (b < GX) pb.line(s0[0], s0[1], s1[0], s1[1], R.wood[1]); }
        gx += len; }
    }
    for (let gy = 0; gy <= GY; gy += 0.5) { const a = P(0, gy), b = P(GX, gy); pb.line(a[0], a[1], b[0], b[1], R.wood[1]); }
    for (let i = 0; i < 200; i++) { const gx = r() * GX, gy = r() * GY, [x, y] = P(gx, gy); const v = pb.get(x, y); if (v === c32(R.wood[3])) pb.rect(x, y, 3, 1, R.wood[2]); }
    // kitchen floor: checker tiles (top-right part)
    for (let gy = 0; gy < 3; gy++) for (let gx = 11; gx < GX; gx++) for (let k = 0; k < 4; k++) {
      const u = gx + (k % 2) * 0.5, v = gy + (k >> 1) * 0.5;
      pb.poly([P(u, v), P(u + 0.5, v), P(u + 0.5, v + 0.5), P(u, v + 0.5)], ((k % 2) ^ (k >> 1)) ? R.wall[4] : R.path[1]);
    }
    // lounge rug (round-ish in iso: an ellipse twice as wide as tall)
    { const [x, y] = P(12.6, 7.2); pb.ell(x, y, 52, 26, R.pur[1]); pb.ell(x, y, 49, 24.5, R.pur[2]); pb.ell(x, y, 40, 20, R.pur[1]); pb.ell(x, y, 37, 18.5, R.pur[3]); pb.ell(x, y, 22, 11, R.pur[2]); }
    // light patches from the windows on the floor (warm sun from the top-left)
    const patch = (wall, u0, u1) => { if (wall === 'R') shadePoly([P(u0 + 0.6, 0.4), P(u1 + 0.6, 0.4), P(u1 + 1.6, 2.6), P(u0 + 1.6, 2.6)], 1, 1, lt); else shadePoly([P(0.4, u0 + 0.3), P(0.4, u1 + 0.3), P(2.8, u1 + 0.9), P(2.8, u0 + 0.9)], 1, 1, lt); };
    patch('L', 1.4, 3.4); patch('L', 8.8, 10.4);
    // ---- walls (back-left wall is darker, back-right wall is lit) ----
    pb.poly([WP('L', 0, WH), WP('L', GY, WH), WP('L', GY, 0), WP('L', 0, 0)], R.wall[2]);
    pb.poly([WP('R', 0, WH), WP('R', GX, WH), WP('R', GX, 0), WP('R', 0, 0)], R.wall[3]);
    wquad('L', 0, GY, 0, 6, R.wall[1]); wquad('R', 0, GX, 0, 6, R.wall[2]); // skirting
    wquad('L', 0, GY, 6, 7, R.wall[3]); wquad('R', 0, GX, 6, 7, R.wall[4]);
    // wall caps (thickness), seen from above
    pb.poly([P(-0.35, -0.35, WH), P(GX, -0.35, WH), P(GX, 0, WH), P(0, 0, WH), P(0, GY, WH), P(-0.35, GY, WH)], R.cap[2]);
    pb.poly([P(GX, -0.35, WH), P(GX, 0, WH), P(GX, 0, 0), P(GX, -0.35, 0)], R.cap[1]);
    pb.poly([P(-0.35, GY, WH), P(0, GY, WH), P(0, GY, 0), P(-0.35, GY, 0)], R.cap[1]);
    for (const [a, b] of [[P(-0.35, -0.35, WH), P(GX, -0.35, WH)], [P(-0.35, -0.35, WH), P(-0.35, GY, WH)], [P(0, 0, WH), P(GX, 0, WH)], [P(0, 0, WH), P(0, GY, WH)]]) pb.line(a[0], a[1], b[0], b[1], R.cap[0]);
    // corner shading where the walls meet
    shadePoly([P(0, 0, WH), P(0.6, 0, WH), P(0.6, 0, 0), P(0, 0, 0)], 1, 0.5);
    // ---- windows ----
    const win = (wall, u0, u1) => {
      wquad(wall, u0 - 0.1, u1 + 0.1, 12, 37, R.cap[1]);
      wquad(wall, u0, u1, 13, 36, R.water[3]);
      wquad(wall, u0, u1, 13, 22, R.water[2]);
      for (let k = 0; k < 3; k++) { const u = u0 + 0.2 + k * 0.5; wquad(wall, u, u + 0.15, 26 - k * 3, 34 - k * 3, R.water[4]); }
      wquad(wall, u0, u1, 13, 17, R.leaf[3]);
      wquad(wall, (u0 + u1) / 2 - 0.05, (u0 + u1) / 2 + 0.05, 13, 36, R.cap[1]); wquad(wall, u0, u1, 24, 25, R.cap[1]);
      wquad(wall, u0 - 0.15, u1 + 0.15, 11, 13, R.wall[5]);
    };
    win('L', 1.4, 3.4); win('L', 8.8, 10.4); win('R', 11.4, 13.6);
    // whiteboard with sticky notes and a burndown chart
    wquad('R', 3.9, 8.3, 11, 37, R.cap[1]); wquad('R', 4.0, 8.2, 12, 36, R.paper[2]);
    const noteCols = [R.yel[2], R.red[3], R.grn[3], R.blu[3], R.yel[2], R.org[3], R.pur[3], R.grn[3]];
    for (let i = 0; i < 8; i++) { const u = 4.2 + (i % 4) * 0.42, z = 31 - Math.floor(i / 4) * 8; wquad('R', u, u + 0.32, z - 5, z, noteCols[i]); }
    for (let k = 0; k < 6; k++) { const a = WP('R', 6.1 + k * 0.32, 18 + (k * k) % 7 + k * 2), b = WP('R', 6.43 + k * 0.32, 18 + ((k + 1) * (k + 1)) % 7 + (k + 1) * 2); pb.line(a[0], a[1], b[0], b[1], R.red[2]); }
    { const a = WP('R', 6.0, 16), b = WP('R', 8.1, 16); pb.line(a[0], a[1], b[0], b[1], R.ink[0]); const c = WP('R', 6.0, 34); pb.line(a[0], a[1], c[0], c[1], R.ink[0]); }
    wquad('R', 4.1, 8.1, 10, 12, R.cap[2]); for (let i = 0; i < 3; i++) wquad('R', 4.6 + i * 0.4, 4.85 + i * 0.4, 11, 12, [R.red[2], R.blu[2], R.grn[2]][i]);
    // poster of the studio's game (a knight made of moss)
    wquad('R', 9.0, 10.6, 14, 36, R.cap[0]); wquad('R', 9.1, 10.5, 15, 35, R.grn[1]); wquad('R', 9.1, 10.5, 15, 22, R.leaf[1]);
    { const [x, y] = WP('R', 9.8, 27); pb.disc(x, y, 4, R.leaf[3]); pb.rect(x - 2, y - 1, 4, 2, R.ink[0]); pb.px(x - 1, y - 1, R.yel[3]); pb.px(x + 1, y - 1, R.yel[3]); pb.rect(x - 1, y + 4, 2, 4, R.path[3]); }
    // framed award + clock on the left wall
    wquad('L', 4.6, 5.4, 26, 39, R.gold[1]); wquad('L', 4.7, 5.3, 27, 38, R.gold[2]); { const [x, y] = WP('L', 5.0, 33); pb.disc(x, y, 3, R.gold[3]); pb.px(x, y, R.gold[1]); }
    { const [x, y] = WP('L', 7.65, 36); pb.disc(x, y, 5, R.cap[1]); pb.disc(x, y, 4, R.paper[2]); pb.line(x, y, x, y - 3, R.ink[0]); pb.line(x, y, x + 2, y + 1, R.red[2]); }
    // door (left wall, near the front)
    wquad('L', 7.0, 8.3, 0, 30, R.cap[1]); wquad('L', 7.1, 8.2, 0, 29, R.wood[2]); wquad('L', 7.2, 8.1, 2, 27, R.wood[3]); { const [x, y] = WP('L', 7.95, 14); pb.rect(x, y, 2, 1, R.gold[3]); }
  },
  furniture() {
    const { R, pb, r, dk, lt, shadePoly, shadeEll, sprite, P, box } = this._c;
    const items = []; const add = (k, f) => items.push({ k, f });
    const bubbles = this._bubbles = [];
    // ---------- a person (16x26 sprite). o: skin, hair, style, shirt, seated, back, arm ----------
    const person = o => s => {
      const sk = o.skin, hr = o.hair, sh = o.shirt;
      if (!o.seated) { s.rect(5, 19, 3, 5, R.pant[2]); s.rect(8, 19, 3, 5, R.pant[1]); s.rect(4, 23, 4, 2, R.ink[0]); s.rect(8, 23, 4, 2, R.ink[0]); }
      s.rect(4, 11, 8, o.seated ? 10 : 9, sh[2]); s.rect(10, 11, 2, o.seated ? 10 : 9, sh[1]); s.rect(4, 11, 8, 1, sh[3]);
      if (o.arm === 'up') { s.rect(12, 5, 2, 7, sh[1]); s.rect(12, 3, 2, 2, sk[2]); } else if (o.arm === 'mug') { s.rect(11, 13, 3, 3, sh[1]); s.rect(11, 15, 4, 4, R.paper[2]); s.px(15, 16, R.paper[1]); s.rect(11, 15, 4, 1, R.wood[1]); } else { s.rect(12, 12, 2, 6, sh[1]); s.rect(12, 18, 2, 1, sk[1]); }
      s.rect(2, 12, 2, 6, sh[2]); s.rect(2, 18, 2, 1, sk[2]);
      s.ell(8, 6, 4.5, 4.5, sk[2]); s.rect(10, 4, 2, 5, sk[1]);
      if (o.back) { s.ell(8, 5.5, 5, 5, hr[1]); s.ell(7, 4, 3, 2.5, hr[2]); if (o.style === 'long') s.rect(3, 6, 10, 6, hr[1]); if (o.style === 'bun') { s.disc(8, 0.5, 2.5, hr[1]); s.px(7, 0, hr[2]); } }
      else {
        s.ell(8, 3.5, 5, 3, hr[1]); s.ell(7, 2.5, 3, 1.5, hr[2]); s.rect(3, 3, 2, 5, hr[1]);
        if (o.style === 'long') { s.rect(3, 3, 2, 9, hr[1]); s.rect(12, 3, 2, 9, hr[0]); }
        if (o.style === 'bun') { s.disc(8, 0, 2.5, hr[1]); s.px(7, -0, hr[2]); }
        if (o.style === 'spiky') { s.px(4, 0, hr[1]); s.px(7, -0, hr[1]); s.px(10, 0, hr[1]); s.rect(5, 0, 6, 1, hr[1]); }
        if (o.style === 'cap') { s.ell(8, 2.5, 5, 2.5, o.capCol[2]); s.rect(8, 3, 6, 2, o.capCol[1]); }
        s.rect(6, 6, 1, 2, R.ink[0]); s.rect(9, 6, 1, 2, R.ink[0]); s.px(5, 8, R.red[3]); s.px(10, 8, R.red[3]); s.px(7, 9, sk[0]); s.px(8, 9, sk[0]);
        if (o.glasses) { s.rect(5, 6, 3, 2, o.glasses); s.rect(8, 6, 3, 2, o.glasses); s.px(6, 6, R.ink[0]); s.px(9, 6, R.ink[0]); }
      }
    };
    const putPerson = (gx, gy, z, o, bubble) => {
      const [x, y] = P(gx, gy, z);
      if (!o.seated) shadeEll(x + 1, y, 7, 3, 1);
      sprite(16, 26, person(o), x - 8, y - (o.seated ? 22 : 25));
      if (bubble) bubbles.push([x, y - (o.seated ? 26 : 30), bubble]);
    };
    // ---------- props ----------
    const plant = (gx, gy, big) => add(gx + gy + 0.5, () => {
      shadePoly([P(gx, gy), P(gx + 0.9, gy), P(gx + 0.9, gy + 0.9), P(gx, gy + 0.9)], 1);
      box(gx + 0.15, gy + 0.15, 0.6, 0.6, 0, 7, R.pot);
      const [x, y] = P(gx + 0.45, gy + 0.45, big ? 16 : 13);
      const t = new PB(40, 40);
      const n = big ? 9 : 6;
      for (let i = 0; i < n; i++) { const a = -Math.PI / 2 + (i - (n - 1) / 2) * 0.42, d = big ? 9 : 6; t.ell(20 + Math.cos(a) * d, 22 + Math.sin(a) * d * 0.9, 4, 3, i % 2 ? R.leaf[2] : R.leaf[3]); t.px(20 + Math.cos(a) * d - 1, 21 + Math.sin(a) * d * 0.9, R.leaf[4]); }
      t.ell(20, 23, big ? 6 : 4, 4, R.leaf[2]); t.px(19, 21, R.leaf[4]);
      pb.draw(t.outline(R.leaf[0]), x - 20, y - 22);
    });
    const monitorBack = (gx, gy) => { box(gx, gy, 0.8, 0.12, 10, 10, R.mon); box(gx + 0.3, gy + 0.05, 0.2, 0.2, 10, 2, R.mon); };
    const screenRight = (gx, gy, look) => { // monitor whose screen faces +gx (visible on the right face)
      box(gx, gy, 0.12, 0.85, 10, 11, R.mon);
      const q = (u0, u1, z0, z1, col) => pb.poly([P(gx + 0.12, gy + u0, z1), P(gx + 0.12, gy + u1, z1), P(gx + 0.12, gy + u1, z0), P(gx + 0.12, gy + u0, z0)], col);
      q(0.08, 0.77, 12, 20, R.scr[1]);
      if (look === 'code') for (let k = 0; k < 4; k++) q(0.14, 0.14 + 0.15 + ((k * 7) % 4) * 0.1, 18 - k * 2, 19 - k * 2, [R.code[0], R.code[1], R.code[2], R.code[3]][k]);
      if (look === 'art') { q(0.1, 0.75, 12, 15, R.grn[2]); const [x, y] = P(gx + 0.12, gy + 0.45, 17); pb.disc(x, y, 2, R.org[2]); pb.px(x - 1, y - 1, R.org[3]); }
      if (look === 'level') { q(0.1, 0.75, 12, 14, R.wood[2]); q(0.2, 0.35, 14, 17, R.wood[3]); q(0.5, 0.65, 16, 18, R.wood[3]); const [x, y] = P(gx + 0.12, gy + 0.6, 19); pb.px(x, y, R.red[2]); }
    };
    const keyboard = (gx, gy, sx, sy) => box(gx, gy, sx, sy, 10, 1, R.mon, { top: R.mon[3], left: R.mon[2], right: R.mon[1], hi: R.paper[1] });
    // ---------- back row: desks along gx, staff behind them facing us ----------
    const rowA = [
      [2, 3, { skin: R.skinA, hair: R.hairB, style: 'short', shirt: R.red }, 'BUG FIXED!'],
      [5, 3, { skin: R.skinC, hair: R.hairK, style: 'bun', shirt: R.yel, glasses: R.mon[2] }, '*IDEA'],
      [8, 3, { skin: R.skinB, hair: R.hairP, style: 'long', shirt: R.blu }, null],
    ];
    for (const [gx, gy, o, b] of rowA) {
      add(gx + 1 + 2.07, () => { box(gx + 0.2, gy - 0.95, 0.5, 0.12, 6, 14, R.chair); });
      add(gx + 1 + 2.55, () => putPerson(gx + 1.0, gy - 0.4, 8, { ...o, seated: true }, b));
      add(gx + 1 + gy + 0.5, () => {
        shadePoly([P(gx - 0.1, gy + 0.2), P(gx + 2.3, gy + 0.2), P(gx + 2.3, gy + 1.3), P(gx - 0.1, gy + 1.3)], 1);
        box(gx, gy, 2, 1, 0, 10, R.desk);
        const d0 = P(gx + 0.25, gy + 1, 3), d1 = P(gx + 0.85, gy + 1, 3); pb.line(d0[0], d0[1], d1[0], d1[1], R.desk[1]); pb.line(d0[0], d0[1] - 4, d1[0], d1[1] - 4, R.desk[1]);
        monitorBack(gx + 0.6, gy + 0.15); keyboard(gx + 0.6, gy + 0.45, 0.8, 0.2);
        // a mug or a tiny figure on each desk
        const [mx, my] = P(gx + 1.7, gy + 0.6, 10); pb.rect(mx - 1, my - 4, 3, 4, gx === 5 ? R.red[2] : R.paper[2]); pb.px(mx - 1, my - 4, R.wood[1]);
        const [fx, fy] = P(gx + 0.25, gy + 0.5, 10); pb.rect(fx - 1, fy - 5, 3, 5, R.grn[2]); pb.px(fx, fy - 6, R.grn[3]);
      });
    }
    // ---------- front row: desks along gy, staff on their right (seen from behind), screens visible ----------
    const rowB = [
      [2, 6, { skin: R.skinB, hair: R.hairK, style: 'short', shirt: R.grn }, 'ART DONE!', 'art'],
      [5, 6, { skin: R.skinA, hair: R.hairY, style: 'bun', shirt: R.pur }, null, 'code'],
    ];
    for (const [gx, gy, o, b, look] of rowB) {
      add(gx + 0.5 + gy + 1, () => {
        shadePoly([P(gx + 0.2, gy - 0.1), P(gx + 1.3, gy - 0.1), P(gx + 1.3, gy + 2.3), P(gx + 0.2, gy + 2.3)], 1);
        box(gx, gy, 1, 2, 0, 10, R.desk);
        screenRight(gx + 0.15, gy + 0.55, look); keyboard(gx + 0.45, gy + 0.6, 0.2, 0.75);
        const [mx, my] = P(gx + 0.6, gy + 1.7, 10); pb.rect(mx - 1, my - 4, 3, 4, R.blu[2]); pb.px(mx - 1, my - 4, R.wood[1]);
      });
      add(gx + 1.45 + gy + 1.0, () => putPerson(gx + 1.45, gy + 1.0, 8, { ...o, seated: true, back: true }, b));
      add(gx + 1.9 + gy + 1.0, () => { box(gx + 1.85, gy + 0.75, 0.12, 0.5, 6, 12, R.chair); });
    }
    // third front desk: the boss desk with the studio cat asleep on it
    add(8.5 + 7, () => {
      shadePoly([P(8.2, 5.9), P(9.3, 5.9), P(9.3, 8.3), P(8.2, 8.3)], 1);
      box(8, 6, 1, 2, 0, 10, R.desk); screenRight(8.15, 6.2, 'level');
      const [x, y] = P(8.55, 7.35, 10);
      sprite(18, 11, t => { t.ell(10, 7, 6.5, 3.5, R.cat[2]); t.ell(9, 6, 4, 2, R.cat[3]); for (let k = 0; k < 3; k++) t.rect(8 + k * 3, 4, 1, 3, R.cat[1]); t.disc(4, 6, 3.2, R.cat[2]); t.poly([[1, 5], [1.5, 1], [4, 3.5]], R.cat[2]); t.poly([[4, 3.5], [6.5, 1], [7, 5]], R.cat[2]); t.px(2, 3, R.red[3]); t.px(6, 3, R.red[3]); t.rect(2, 6, 2, 1, R.ink[0]); t.rect(5, 6, 2, 1, R.ink[0]); t.px(4, 7, R.red[3]); t.rect(13, 9, 4, 1, R.cat[1]); t.px(16, 8, R.cat[1]); t.rect(3, 9, 3, 1, R.cat[3]); }, x - 9, y - 10);
      bubbles.push([x + 4, y - 12, 'ZZZ']);
    });
    // ---------- fish tank on a stand (left wall) ----------
    add(0.55 + 5.2, () => {
      shadePoly([P(0.1, 4.2), P(1.2, 4.2), P(1.2, 6.4), P(0.1, 6.4)], 1);
      box(0.1, 4.2, 0.9, 2.0, 0, 10, R.cap);
      const t = box(0.15, 4.25, 0.8, 1.9, 10, 15, R.water, { top: R.water[3], left: R.water[2], right: R.water[1], hi: R.water[4], edge: R.cap[0] });
      // gravel, weed, fish, bubbles on the room-facing sides
      pb.poly([P(0.15, 6.15, 10), P(0.95, 6.15, 10), P(0.95, 6.15, 13), P(0.15, 6.15, 13)], R.yel[1]);
      pb.poly([P(0.95, 4.25, 10), P(0.95, 6.15, 10), P(0.95, 6.15, 13), P(0.95, 4.25, 13)], R.yel[0]);
      for (const u of [4.6, 5.3, 5.9]) { const [x, y] = P(0.95, u, 12); pb.line(x, y, x, y - 8, R.leaf[3]); pb.px(x + 1, y - 4, R.leaf[4]); pb.px(x - 1, y - 6, R.leaf[4]); }
      for (const [u, z, flip] of [[4.9, 19, 1], [5.6, 16, -1]]) { const [x, y] = P(0.95, u, z); pb.rect(x - 2, y, 4, 2, R.fish[1]); pb.px(x + 2 * flip, y, R.fish[2]); pb.px(x - 3 * flip, y - 1, R.fish[0]); pb.px(x - 3 * flip, y + 2, R.fish[0]); pb.px(x + flip, y, R.ink[0]); }
      { const [x, y] = P(0.55, 6.15, 18); pb.rect(x - 2, y, 4, 2, R.fish[1]); pb.px(x - 2, y, R.fish[2]); pb.px(x + 2, y - 1, R.fish[0]); }
      for (let k = 0; k < 4; k++) { const [x, y] = P(0.95, 5.1 + k * 0.05, 14 + k * 3); pb.px(x, y, R.water[4]); }
    });
    // ---------- kitchen: counter, coffee machine, fridge, cabinets ----------
    add(13.05, () => {
      shadePoly([P(11, 0), P(14.3, 0), P(14.3, 1.2), P(11, 1.2)], 1);
      box(11, 0, 3.2, 0.9, 0, 12, R.paper, { top: R.path[3], left: R.paper[1], right: R.paper[0], hi: R.paper[2], edge: R.cap[1] });
      for (let k = 0; k < 4; k++) { const a = P(11.1 + k * 0.8, 0.9, 2), b = P(11.1 + k * 0.8, 0.9, 10); pb.line(a[0], a[1], b[0], b[1], R.path[1]); const hdl = P(11.5 + k * 0.8, 0.9, 8); pb.rect(hdl[0], hdl[1], 2, 1, R.mon[2]); }
      box(11.3, 0.15, 0.5, 0.45, 12, 9, R.red); { const [x, y] = P(11.55, 0.6, 18); pb.rect(x - 1, y, 3, 2, R.mon[0]); pb.px(x, y + 4, R.yel[3]); }
      { const [x, y] = P(12.4, 0.4, 12); pb.rect(x - 1, y - 3, 3, 3, R.org[2]); pb.rect(x + 3, y - 2, 3, 2, R.paper[2]); }
      box(14.2, 0, 0.8, 0.9, 0, 30, R.wall, { top: R.wall[4], left: R.wall[3], right: R.wall[2], hi: R.wall[5], edge: R.cap[1] });
      { const a = P(14.2, 0.9, 20), b = P(15, 0.9, 20); pb.line(a[0], a[1], b[0], b[1], R.wall[1]); const hh = P(14.35, 0.9, 24); pb.rect(hh[0], hh[1], 1, 4, R.mon[2]); }
      for (let i = 0; i < 3; i++) { const sx0 = P(11.6 + i * 0.6, 0.9, 24); pb.rect(sx0[0] - 2, sx0[1] - 3, 4, 3, [R.yel[2], R.red[2], R.blu[2]][i]); }
    });
    // ---------- lounge: TV on a low stand, bean bags ----------
    add(17, () => {
      shadePoly([P(11, 4.6), P(13.4, 4.6), P(13.4, 5.5), P(11, 5.5)], 1);
      box(11, 4.6, 2.2, 0.6, 0, 7, R.wood);
      box(11.3, 4.75, 1.6, 0.12, 7, 13, R.mon);
      pb.poly([P(11.38, 4.87, 18.5), P(12.82, 4.87, 18.5), P(12.82, 4.87, 8.5), P(11.38, 4.87, 8.5)], R.scr[2]);
      pb.poly([P(11.38, 4.87, 12), P(12.82, 4.87, 12), P(12.82, 4.87, 8.5), P(11.38, 4.87, 8.5)], R.grn[2]);
      { const [x, y] = P(11.8, 4.87, 14); pb.rect(x - 1, y - 2, 3, 3, R.red[2]); const [x2, y2] = P(12.4, 4.87, 16); pb.disc(x2, y2, 1.5, R.yel[3]); }
    });
    const beanbag = (gx, gy, col) => { const [x, y] = P(gx, gy, 0); shadeEll(x + 2, y + 1, 11, 5, 1); sprite(24, 16, t => { t.ell(12, 9, 11, 6.5, col[2]); t.ell(10, 7, 7, 4, col[3]); t.ell(15, 12, 7, 3, col[1]); }, x - 12, y - 12); };
    add(19.6, () => beanbag(12.0, 7.6, R.org));
    add(19.9, () => putPerson(12.0, 7.55, 5, { skin: R.skinC, hair: R.hairB, style: 'short', shirt: R.blu, seated: true, back: true, arm: null }, 'SO FUN!'));
    add(22.0, () => beanbag(13.6, 8.4, R.red));
    // ---------- standing staff ----------
    add(9.6, () => putPerson(8.6, 1.0, 0, { skin: R.skinA, hair: R.hairK, style: 'cap', capCol: R.org, shirt: R.grn, arm: 'up' }, 'LOOKS GREAT!'));
    add(13.9, () => putPerson(12.4, 1.55, 0, { skin: R.skinB, hair: R.hairP, style: 'long', shirt: R.org, arm: 'mug' }, 'COFFEE?'));
    // plants
    plant(0.1, 0.1, true); plant(13.7, 2.6, false); plant(0.15, 9.9, true); plant(14.1, 9.6, true); plant(9.9, 0.05, false);
    items.sort((a, b) => a.k - b.k).forEach(it => it.f());
  },
  people() {
    const { R, pb } = this._c;
    // speech bubbles in plain English (5x7 font), drawn last so they stay on top
    const F5 = {
      A: '.###.#...##...#######...##...##...#', B: '####.#...##...#####.#...##...#####.', C: '.###.#...##....#....#....#...#.###.', D: '####.#...##...##...##...##...#####.',
      E: '######....#....####.#....#....#####', F: '######....#....####.#....#....#....', G: '.###.#...##....#.####...##...#.####', H: '#...##...##...#######...##...##...#',
      I: '.###...#....#....#....#....#...###.', K: '#...##..#.#.#..##...#.#..#..#.#...#', L: '#....#....#....#....#....#....#####', M: '#...###.###.#.##.#.##...##...##...#',
      N: '#...##...###..##.#.##..###...##...#', O: '.###.#...##...##...##...##...#.###.', P: '####.#...##...#####.#....#....#....', R: '####.#...##...#####.#.#..#..#.#...#',
      S: '.#####....#.....###.....#....#####.', T: '#####..#....#....#....#....#....#..', U: '#...##...##...##...##...##...#.###.', V: '#...##...##...##...##...#.#.#...#..',
      W: '#...##...##...##.#.##.#.##.#.#.#.#.', X: '#...##...#.#.#...#...#.#.#...##...#', Y: '#...##...#.#.#...#....#....#....#..', Z: '#####....#...#...#...#...#....#####',
      0: '.###.#...##..###.#.###..##...#.###.', 1: '..#...##....#....#....#....#...###.', 2: '.###.#...#....#...#...#...#...#####', 3: '####.....#....#.###.....#....#####.',
      4: '...#...##..#.#.#..#.#####...#....#.', 5: '######....####.....#....##...#.###.', 6: '.###.#....#....####.#...##...#.###.', 7: '#####....#...#...#...#....#....#...',
      8: '.###.#...##...#.###.#...##...#.###.', 9: '.###.#...##...#.####....#....#.###.',
      '!': '..#....#....#....#....#.........#..', '?': '.###.#...#....#...#...#.........#..', '.': '................................#..', ',': '......................#....#...#...',
      ':': '.......#..............#............', '-': '...............###.................', '/': '....#....#...#...#...#...#....#....', '%': '##..###..#...#...#...#...#..###..##', ' ': '',
    };
    const narrowSet = '.:!,I1';
    const t5 = (str, x, y, col, sh) => { let cx = x; for (const ch of str.toUpperCase()) { const g = F5[ch] || ''; const nr = narrowSet.includes(ch); for (let k = 0; k < g.length; k++) if (g[k] === '#') { const i = k % 5 - (nr ? 1 : 0), j = k / 5 | 0; if (sh) pb.px(cx + i + 1, y + j + 1, sh); pb.px(cx + i, y + j, col); } cx += ch === ' ' ? 4 : nr ? 4 : 6; } return cx; };
    const t5w = str => { let n = 0; for (const ch of str.toUpperCase()) n += ch === ' ' ? 4 : narrowSet.includes(ch) ? 4 : 6; return n - 1; };
    this._t5 = t5; this._t5w = t5w;
    for (const [x, y, text] of this._bubbles) {
      if (text === '*IDEA') { // thought bubble with a light bulb
        const bx = x - 7, by = y - 16;
        pb.rect(bx + 1, by, 13, 13, R.ink[0]); pb.rect(bx, by + 1, 15, 11, R.ink[0]); pb.rect(bx + 1, by + 1, 13, 11, R.paper[2]); pb.rect(bx + 2, by + 1, 11, 1, R.paper[2]);
        pb.disc(x, by + 5, 3, R.yel[2]); pb.px(x - 1, by + 4, R.yel[3]); pb.rect(x - 1, by + 8, 3, 2, R.mon[2]);
        pb.rect(x - 3, y - 2, 3, 3, R.ink[0]); pb.px(x - 2, y - 1, R.paper[2]); pb.px(x - 4, y + 2, R.ink[0]);
        continue;
      }
      const tw = t5w(text), bw = tw + 8, bh = 13, bx = Math.round(x - bw / 2), by = y - bh - 3;
      pb.rect(bx + 1, by, bw - 2, bh, R.ink[0]); pb.rect(bx, by + 1, bw, bh - 2, R.ink[0]);
      pb.rect(bx + 1, by + 1, bw - 2, bh - 2, R.paper[2]); pb.rect(bx + 1, by + bh - 3, bw - 2, 1, R.paper[1]);
      pb.poly([[x - 3, by + bh - 1], [x + 3, by + bh - 1], [x - 1, by + bh + 3]], R.ink[0]); pb.poly([[x - 2, by + bh - 2], [x + 2, by + bh - 2], [x - 1, by + bh + 1.5]], R.paper[2]);
      t5(text, bx + 4, by + 3, text === 'ZZZ' ? R.blu[2] : R.ui[1]);
    }
  },
  hud() {
    const { R, pb } = this._c; const t5 = this._t5, t5w = this._t5w;
    const BX = 6, BY = 228, BW = 468, BH = 36;
    // bar: navy panel, light bevel on top, dark base, rounded corners
    pb.rect(BX + 1, BY + 2, BW, BH, R.ink[0]);
    pb.rect(BX + 1, BY, BW - 2, BH, R.ui[0]); pb.rect(BX, BY + 1, BW, BH - 2, R.ui[0]);
    pb.rect(BX + 1, BY + 1, BW - 2, BH - 2, R.ui[2]); pb.rect(BX + 2, BY + 1, BW - 4, 1, R.ui[4]); pb.rect(BX + 2, BY + BH - 3, BW - 4, 1, R.ui[1]);
    // studio name + date
    const lx = BX + 8, ly = BY + 7;
    pb.ell(lx + 6, ly + 6, 6, 5, R.red[2]); pb.ell(lx + 5, ly + 5, 3, 2, R.red[3]); pb.rect(lx + 1, ly, 10, 2, R.red[1]); pb.rect(lx + 5, ly - 2, 2, 2, R.red[1]); pb.line(lx + 12, ly + 5, lx + 15, ly + 2, R.red[2]); pb.rect(lx - 2, ly + 5, 3, 3, R.red[1]);
    t5('TINY TEAPOT', lx + 19, ly, R.paper[2], R.ink[0]);
    ptext(pb, 'YEAR 2 - MONTH 4', lx + 19, ly + 12, R.ui[5]);
    let x = lx + 19 + t5w('TINY TEAPOT') + 10;
    const sep = () => { pb.rect(x, BY + 6, 1, BH - 12, R.ui[1]); pb.rect(x + 1, BY + 6, 1, BH - 12, R.ui[3]); x += 8; };
    sep();
    // stat cells: icon, big number, small label
    const icons = {
      HYPE: (ix, iy) => { pb.poly([[ix + 4.5, iy - 1], [ix + 9, iy + 6], [ix + 4.5, iy + 10], [ix, iy + 6]], R.org[2]); pb.poly([[ix + 4.5, iy + 3], [ix + 7, iy + 7], [ix + 4.5, iy + 10], [ix + 2, iy + 7]], R.yel[2]); pb.px(ix + 4, iy + 8, R.yel[3]); },
      FANS: (ix, iy) => { pb.disc(ix + 2.5, iy + 3, 2.6, R.red[2]); pb.disc(ix + 6.5, iy + 3, 2.6, R.red[2]); pb.poly([[ix - 0.2, iy + 4], [ix + 9.2, iy + 4], [ix + 4.5, iy + 9]], R.red[2]); pb.px(ix + 2, iy + 2, R.red[3]); },
      BUGS: (ix, iy) => { pb.ell(ix + 4.5, iy + 5, 3, 4, R.grn[2]); pb.disc(ix + 4.5, iy + 1.5, 2, R.grn[1]); pb.line(ix + 4.5, iy + 2, ix + 4.5, iy + 9, R.grn[0]); for (const dy of [3, 5, 7]) { pb.px(ix, iy + dy, R.grn[1]); pb.px(ix + 8, iy + dy, R.grn[1]); } pb.px(ix + 3, iy + 4, R.grn[3]); },
      COINS: (ix, iy) => { pb.disc(ix + 4.5, iy + 4.5, 4.6, R.gold[1]); pb.disc(ix + 4.5, iy + 4.5, 3.6, R.gold[2]); pb.rect(ix + 4, iy + 2, 1, 5, R.gold[1]); pb.px(ix + 3, iy + 2, R.gold[3]); },
    };
    const cell = (label, val, col, trend) => {
      icons[label](x, BY + 8);
      t5(val, x + 13, BY + 8, col, R.ink[0]);
      ptext(pb, label, x + 13, BY + 19, R.ui[5]);
      if (trend) { const tx = x + 13 + t5w(val) + 3; if (trend > 0) pb.poly([[tx, BY + 13], [tx + 4, BY + 13], [tx + 2, BY + 9]], R.grn[2]); else pb.poly([[tx, BY + 9], [tx + 4, BY + 9], [tx + 2, BY + 13]], R.red[2]); }
      x += Math.max(13 + t5w(val) + 9, 13 + label.length * 4 + 4) + 6;
    };
    cell('HYPE', '72', R.paper[2], 1); cell('FANS', '1,240', R.paper[2], 1); cell('BUGS', '9', R.paper[2], -1); cell('COINS', '4,830', R.yel[3], 0);
    sep();
    // current project: name, phase chip, segmented progress bar
    t5('MOSS KNIGHT', x, BY + 7, R.paper[2], R.ink[0]);
    const cx = x + t5w('MOSS KNIGHT') + 5; pb.rect(cx, BY + 6, 30, 10, R.pur[0]); pb.rect(cx + 1, BY + 7, 28, 8, R.pur[2]); ptext(pb, 'POLISH', cx + 3, BY + 9, R.paper[2]);
    const pw = BX + BW - 10 - x, py = BY + 20;
    pb.rect(x - 1, py - 1, pw + 2, 9, R.ink[0]); pb.rect(x, py, pw, 7, R.ui[1]);
    const fill = Math.round((pw - 22) * 0.64);
    for (let i = 0; i < fill; i++) { const seg = i % 6 === 5; pb.rect(x + i, py, 1, 7, seg ? R.grn[1] : R.grn[2]); pb.px(x + i, py, seg ? R.grn[1] : R.grn[3]); pb.px(x + i, py + 6, R.grn[1]); }
    t5('64%', x + pw - 20, py, R.paper[2], R.ink[0]);
    // speed buttons (top-right)
    const sx = 416, sy = 6;
    pb.rect(sx + 1, sy + 2, 58, 16, R.ink[0]); pb.rect(sx, sy, 58, 16, R.ui[0]); pb.rect(sx + 1, sy + 1, 56, 14, R.ui[2]); pb.rect(sx + 2, sy + 1, 54, 1, R.ui[4]);
    const btn = (bx, on, draw) => { pb.rect(bx, sy + 3, 16, 10, on ? R.yel[1] : R.ui[1]); pb.rect(bx + 1, sy + 4, 14, 8, on ? R.yel[2] : R.ui[3]); draw(bx + 8, sy + 8, on ? R.ui[0] : R.paper[1]); };
    btn(sx + 3, false, (cx2, cy, c) => { pb.rect(cx2 - 3, cy - 3, 2, 6, c); pb.rect(cx2 + 1, cy - 3, 2, 6, c); });
    btn(sx + 21, true, (cx2, cy, c) => pb.poly([[cx2 - 2, cy - 3.5], [cx2 + 3, cy], [cx2 - 2, cy + 3.5]], c));
    btn(sx + 39, false, (cx2, cy, c) => { pb.poly([[cx2 - 5, cy - 3.5], [cx2, cy], [cx2 - 5, cy + 3.5]], c); pb.poly([[cx2, cy - 3.5], [cx2 + 5, cy], [cx2, cy + 3.5]], c); });
  },
};
