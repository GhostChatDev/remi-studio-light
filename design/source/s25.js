// Style 25 — Hi-bit top-down pixel. 640x360 base, x3 nearest neighbour. Modern 3/4 top-down pixel art with painterly light:
// about 55 colours in hue-shifted ramps (warm gold lights, teal-violet shadows), no black outlines (edges use the darkest
// shade of their own ramp), big detailed world with SMALL characters on soft dithered drop shadows, leaf shadows on the
// ground, dithered light shafts, glowing windows and lantern. Shared scene: the wanderer with a lantern, the fox and the
// ruined tower, here at golden hour at the edge of a thatched village by the forest.
GENRES['25'] = {
  draw(ctx) {
    const w = 640, h = 360, r = RNG(2525);
    const R = {
      grass: ['#1e3a3a', '#28533e', '#3a7040', '#5a8e3e', '#90ae46', '#cec85e'],
      forest: ['#121e2c', '#1a3236', '#22483a'],
      stone: ['#2e2840', '#4a3e52', '#6e6070', '#988a8a', '#c4b4a0', '#e8dab8'],
      dirt: ['#5a3a3a', '#8a5a44', '#b4804e'],
      thatch: ['#6a3e2a', '#9a6430', '#c8903a', '#e8b850', '#fbe08a'],
      wall: ['#5a4a5a', '#8a7a7e', '#bcae9e', '#e6dcc0'],
      wood: ['#3a2430', '#5e3a36', '#8a5a40'],
      water: ['#1a3050', '#1e4c6a', '#2a7088', '#4aa0a8', '#8cd0c4', '#d8f4e0'],
      pink: ['#a03a6a', '#e06a8a', '#ffb0b0'],
      cloak: ['#16224a', '#22406e', '#305e8e', '#4a86aa'],
      fox: ['#7a2a1e', '#c04a26', '#ec7a30', '#ffb050'],
      skin: ['#c07a5e', '#f2b48c'],
      cream: ['#fff4dc'],
      lamp: ['#ffd25a', '#fff2a8'],
      ink: ['#100c1a'],
      ui: ['#1e1830', '#2e2648'],
    };
    const PAL = Object.values(R).flat();
    const DK = new Map(), LT = new Map();
    for (const ramp of Object.values(R)) ramp.forEach((c, i) => { if (!DK.has(c32(c))) { DK.set(c32(c), c32(ramp[Math.max(0, i - 1)])); LT.set(c32(c), c32(ramp[Math.min(ramp.length - 1, i + 1)])); } });
    // a few cross-ramp links so light and shadow shift hue (shadows go teal/violet, lights go gold)
    DK.set(c32(R.grass[0]), c32(R.forest[1])); DK.set(c32(R.forest[2]), c32(R.forest[1])); DK.set(c32(R.forest[1]), c32(R.forest[0]));
    LT.set(c32(R.grass[5]), c32(R.thatch[4])); LT.set(c32(R.dirt[2]), c32(R.thatch[3])); LT.set(c32(R.stone[5]), c32(R.cream[0])); LT.set(c32(R.forest[2]), c32(R.grass[2]));
    DK.set(c32(R.dirt[0]), c32(R.stone[1])); DK.set(c32(R.thatch[0]), c32(R.wood[1])); DK.set(c32(R.wall[0]), c32(R.stone[1]));
    const dk = (v, n = 1) => { for (let i = 0; i < n; i++) v = DK.get(v) ?? v; return v; };
    const lt = (v, n = 1) => { for (let i = 0; i < n; i++) v = LT.get(v) ?? v; return v; };
    const pb = new PB(w, h);
    const bay = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    function shadeEll(cx, cy, rx, ry, n = 1, dens = 1, map = dk) {
      for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
        const dx = (x + 0.5 - cx) / rx, dy = (y + 0.5 - cy) / ry; if (dx * dx + dy * dy > 1) continue;
        if (dens < 1 && bay(x, y) >= dens) continue; const v = pb.get(x, y); if (v) pb.d[y * w + x] = map(v, n);
      }
    }
    function shadePoly(pts, n = 1, dens = 1, map = dk) {
      let minX = 1e9, maxX = -1e9, minY = 1e9, maxY = -1e9;
      for (const [x, y] of pts) { minX = Math.min(minX, x); maxX = Math.max(maxX, x); minY = Math.min(minY, y); maxY = Math.max(maxY, y); }
      for (let y = Math.max(0, Math.floor(minY)); y <= Math.min(h - 1, maxY); y++) for (let x = Math.max(0, Math.floor(minX)); x <= Math.min(w - 1, maxX); x++) {
        const px = x + 0.5, py = y + 0.5; let ins = false;
        for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) { const [xi, yi] = pts[i], [xj, yj] = pts[j]; if ((yi > py) !== (yj > py) && px < (xj - xi) * (py - yi) / (yj - yi) + xi) ins = !ins; }
        if (!ins || (dens < 1 && bay(x, y) >= dens)) continue; const v = pb.get(x, y); if (v) pb.d[y * w + x] = map(v, n);
      }
    }
    // soft drop shadow: dithered outer ring, solid core
    const dropShadow = (cx, cy, rx, ry) => { shadeEll(cx, cy, rx + 2, ry + 1, 1, 0.5); shadeEll(cx, cy, rx, ry, 1); };
    // sprite on its own layer: selective outline (darkest shade of its own ramp, never black) + warm rim from the sun (top-left)
    function sprite(sw, sh, fn, ox, oy, rim = true) {
      const s = new PB(sw, sh); fn(s);
      if (rim) s.rim(hx => hex32(lt(c32(hx))), -1, -1);
      pb.draw(s.outline(v => dk(v, 2)), ox, oy);
    }
    // blob cluster (leaves): many small discs with a lit top-left and a shaded bottom-right
    function cluster(cx, cy, rad, ramp, n, seed, target = pb) {
      const rr = RNG(seed);
      for (let i = 0; i < n; i++) { const a = rr() * 6.283, d = Math.sqrt(rr()) * rad, x = cx + Math.cos(a) * d, y = cy + Math.sin(a) * d * 0.8, s = 3 + rr() * 4; target.disc(x + 1, y + 1, s, ramp[0]); }
      for (let i = 0; i < n; i++) { const a = rr() * 6.283, d = Math.sqrt(rr()) * rad, x = cx + Math.cos(a) * d, y = cy + Math.sin(a) * d * 0.8, s = 3 + rr() * 4; const lit = (x - cx) + (y - cy) < -rad * 0.3; target.disc(x, y, s, lit ? ramp[3] : ramp[2]); if (lit) target.disc(x - 1, y - 1, s * 0.5, ramp[4] || ramp[3]); else target.disc(x - 1, y - 1, s * 0.4, ramp[3]); }
    }
    this._c = { R, pb, r, dk, lt, shadeEll, shadePoly, dropShadow, sprite, cluster, w, h, bay, PAL };
    this.ground(); this.water(); this.canopy(); this.tower(); this.village(); this.forest(); this.lightPass(); this.actors(); this.frame(); this.label();
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  },
  ground() {
    const { R, pb, r, dk, lt, shadeEll, shadePoly, w, h, bay } = this._c;
    // painterly grass: flat base, a few big soft patches (dithered rims), then hand-placed tufts
    pb.fill(R.grass[3]);
    const patch = (x, y, rx, ry, col) => { for (let yy = Math.floor(y - ry); yy <= y + ry; yy++) for (let xx = Math.floor(x - rx); xx <= x + rx; xx++) { const dx = (xx + 0.5 - x) / rx, dy = (yy + 0.5 - y) / ry, d = dx * dx + dy * dy + Math.sin(xx * 0.3 + yy * 0.2) * 0.08; if (d > 1) continue; if (d > 0.7 && bay(xx, yy) > (1 - d) / 0.3) continue; pb.px(xx, yy, col); } };
    for (let i = 0; i < 26; i++) patch(r() * w, r() * h, 30 + r() * 50, 14 + r() * 22, R.grass[2]);
    for (let i = 0; i < 12; i++) patch(r() * w, r() * h, 16 + r() * 24, 8 + r() * 10, R.grass[4]);
    for (let i = 0; i < 1500; i++) {
      const x = r() * w | 0, y = r() * h | 0, v = pb.get(x, y);
      const base = v === c32(R.grass[2]) ? 2 : v === c32(R.grass[4]) ? 4 : 3;
      const hi = R.grass[Math.min(5, base + 1)], lo = R.grass[base - 1];
      pb.px(x - 2, y, hi); pb.px(x, y - 1, hi); pb.px(x + 2, y, hi); pb.px(x - 1, y + 1, lo); pb.px(x, y + 1, lo); pb.px(x + 1, y + 1, lo);
    }
    // paths: soft dirt band, then flagstones
    const paths = this._paths = [
      [[300, 370], [316, 330], [330, 290], [326, 250], [310, 212], [302, 176]],
      [[326, 250], [370, 232], [420, 214], [470, 192], [512, 172]],
      [[310, 212], [260, 202], [205, 194], [150, 186], [116, 176]],
    ];
    const along = (pts, stepLen, fn) => { for (let i = 0; i < pts.length - 1; i++) { const [x0, y0] = pts[i], [x1, y1] = pts[i + 1], L = Math.hypot(x1 - x0, y1 - y0); for (let t = 0; t < L; t += stepLen) fn(x0 + (x1 - x0) * t / L, y0 + (y1 - y0) * t / L, (x1 - x0) / L, (y1 - y0) / L); } };
    for (const pts of paths) along(pts, 2, (x, y) => { pb.ell(x + 1, y + 1, 18, 9, R.grass[2]); });
    for (const pts of paths) along(pts, 2, (x, y) => { pb.ell(x, y, 17, 8, R.dirt[1]); });
    for (const pts of paths) along(pts, 3, (x, y) => { for (let k = 0; k < 3; k++) { const a = r() * 6.283; pb.px(x + Math.cos(a) * 14, y + Math.sin(a) * 7, k ? R.grass[3] : R.grass[4]); } pb.px(x + (r() - 0.5) * 18, y + (r() - 0.5) * 8, R.dirt[2]); });
    // flagstones: irregular rounded stones, lit top-left edge, dark bottom-right edge
    const stones = [];
    for (const pts of paths) { let flip = 0; along(pts, 8, (x, y, dx, dy) => { const nx = -dy, ny = dx; flip ^= 1; const offs = flip ? [-6, 5.5] : [-1.5, 8.5 * (r() < 0.5 ? 1 : -1)]; for (const o of offs) stones.push([x + nx * o + (r() - 0.5) * 2, y + ny * o * 0.6 + (r() - 0.5) * 1.5, (flip ? 4.5 : 7) + r() * 1.5, 3 + r() * 1]); }); }
    for (const [x, y, rx, ry] of stones) pb.ell(x + 1, y + 1, rx, ry, R.stone[1]);
    for (const [x, y, rx, ry] of stones) { pb.ell(x, y, rx, ry, r() < 0.2 ? R.stone[2] : R.stone[3]); pb.ell(x - 1, y - 0.8, rx * 0.7, ry * 0.55, R.stone[4]); pb.px(x - rx * 0.5, y - 1, R.stone[5]); if (r() < 0.3) pb.px(x + rx * 0.3, y + ry * 0.5, R.stone[2]); if (r() < 0.2) { pb.px(x + rx - 1, y, R.grass[2]); pb.px(x + rx - 2, y - 1, R.grass[3]); } }
    // flowers and tufts along the paths and walls
    const flower = (x, y, col) => { pb.px(x, y, col); pb.px(x - 1, y, col); pb.px(x + 1, y, col); pb.px(x, y - 1, col); pb.px(x, y, R.lamp[0]); pb.px(x, y + 1, R.grass[1]); };
    for (let i = 0; i < 70; i++) { const x = r() * w, y = 170 + r() * 180; const v = pb.get(x | 0, y | 0); if (v === c32(R.grass[3]) || v === c32(R.grass[2]) || v === c32(R.grass[4])) flower(x | 0, y | 0, [R.cream[0], R.pink[1], R.thatch[4], R.pink[2]][i % 4]); }
  },
  water() {
    const { R, pb, r, dk, lt, shadeEll, w, h, bay } = this._c;
    const E = [[548, 304, 108, 50], [466, 334, 66, 30], [612, 252, 54, 34], [520, 268, 40, 18]];
    const inside = (x, y, k) => E.some(([cx, cy, rx, ry]) => { const dx = (x + 0.5 - cx) / Math.max(1, rx - k), dy = (y + 0.5 - cy) / Math.max(1, ry - k * 0.6); const a = Math.atan2(dy, dx); return dx * dx + dy * dy <= 1 + 0.07 * Math.sin(a * 5 + cx) + 0.05 * Math.sin(a * 11 + cy); });
    this._inPond = (x, y) => inside(x, y, 0);
    for (let y = 180; y < h; y++) for (let x = 380; x < w; x++) {
      if (inside(x, y, -5)) pb.px(x, y, inside(x, y - 2, -5) ? R.dirt[1] : R.grass[4]); // muddy bank, grass lip lit on top
      if (inside(x, y, -2)) pb.px(x, y, R.stone[2]);
      if (inside(x, y, 0)) {
        let c = R.water[3]; const th = bay(x, y);
        if (inside(x, y, 6 + th * 6)) c = R.water[2];
        if (inside(x, y, 20 + th * 10)) c = R.water[1];
        if (!inside(x, y - 5, 0)) c = R.water[1]; // the bank shades the far edge of the water
        pb.px(x, y, c);
      }
    }
    // bank pebbles
    for (let i = 0; i < 90; i++) { const [cx, cy, rx, ry] = E[i % 3], a = r() * 6.283; const x = cx + Math.cos(a) * (rx + 2), y = cy + Math.sin(a) * (ry + 1.5); if (inside(x, y, -1) && !inside(x, y, 1)) { pb.ell(x, y, 2 + r() * 1.5, 1.5, R.stone[3]); pb.px(x - 1, y - 1, R.stone[4]); } }
    // sky reflections and ripples
    for (let i = 0; i < 46; i++) { const x = 400 + r() * 240, y = 220 + r() * 140; if (!inside(x, y, 6) || !inside(x + 14, y, 6)) continue; const L = 4 + r() * 12; pb.rect(x, y, L, 1, r() < 0.3 ? R.water[5] : R.water[4]); if (r() < 0.5) pb.rect(x + 3, y + 2, L * 0.5, 1, R.water[3]); }
    // lily pads with pink flowers
    const pad = (x, y, s, bloom) => {
      pb.ell(x + 1, y + 1, s + 0.5, s * 0.6 + 0.5, R.water[0]);
      pb.ell(x, y, s, s * 0.6, R.grass[3]); pb.ell(x - 1, y - 0.5, s * 0.65, s * 0.38, R.grass[4]); pb.px(x - s * 0.5, y - 1, R.grass[5]);
      pb.poly([[x, y], [x + s + 1, y - 2], [x + s + 1, y + 1]], R.water[2]); // the notch
      if (bloom) { pb.disc(x - 1, y - 2, 2.2, R.pink[1]); pb.px(x - 2, y - 3, R.pink[2]); pb.px(x - 1, y - 4, R.pink[2]); pb.px(x - 1, y - 2, R.lamp[0]); }
    };
    for (const [x, y, s, b] of [[452, 318, 7, true], [470, 334, 5, false], [500, 300, 6, false], [528, 322, 8, true], [560, 286, 5, true], [590, 306, 7, false], [612, 262, 6, true], [580, 334, 6, false], [624, 290, 5, false], [544, 344, 6, true], [604, 346, 7, false], [486, 346, 6, true]]) pad(x, y, s, b);
    // reeds at the bank
    for (const [x, y] of [[420, 300], [426, 296], [640 - 6, 222], [630, 220], [478, 268]]) { for (let k = 0; k < 4; k++) { pb.line(x + k * 2, y, x + k * 2 + (k - 1.5), y - 10 - k * 2, R.grass[2]); pb.px(x + k * 2 + (k - 1.5), y - 10 - k * 2, R.grass[4]); } pb.rect(x + 2, y - 12, 2, 4, R.wood[2]); }
  },
  village() {
    const { R, pb, r, dk, lt, shadeEll, shadePoly, dropShadow, sprite, cluster } = this._c;
    // ---- a thatched cottage, 3/4 top-down: big front roof slope, sliver of back slope, wall + door + glowing windows ----
    const cottage = (x0, x1, by, wallH, roofH, door, wins, chimney) => {
      const top = by - wallH, ridge = top - roofH, eave = top + 5;
      // cast shadow to the bottom-right (sun top-left) and contact shadow
      shadePoly([[x1 + 6, eave - 4], [x1 + 22, eave + 6], [x1 + 24, by + 9], [x0 + 16, by + 9], [x0 + 8, by + 3], [x1, by]], 1); shadePoly([[x1 + 22, eave + 6], [x1 + 28, eave + 9], [x1 + 30, by + 12], [x0 + 16, by + 12], [x0 + 16, by + 9], [x1 + 24, by + 9]], 1, 0.5);
      shadePoly([[x0 - 2, by - 1], [x1 + 2, by - 1], [x1 + 6, by + 4], [x0 + 2, by + 4]], 1, 0.5);
      // wall: stone footing, plaster, timber frame
      pb.rect(x0, top, x1 - x0, wallH, R.wall[3]); pb.rect(x0, by - 6, x1 - x0, 6, R.stone[2]);
      for (let x = x0; x < x1; x += 7) { pb.rect(x, by - 6, 6, 2, R.stone[3]); pb.rect(x + 3, by - 3, 6, 2, R.stone[3]); pb.px(x, by - 6, R.stone[4]); }
      pb.rect(x1 - 10, top, 10, wallH - 6, R.wall[2]); // right side falls into shade
      for (const bx of [x0, x0 + Math.round((x1 - x0) / 3), x0 + Math.round(2 * (x1 - x0) / 3), x1 - 3]) pb.rect(bx, top, 3, wallH - 6, R.wood[1]);
      pb.rect(x0, top + 2, x1 - x0, 2, R.wood[1]);
      // windows with warm light and flower boxes
      for (const wx of wins) {
        pb.rect(wx - 1, top + 6, 12, 11, R.wood[0]); pb.rect(wx, top + 7, 10, 9, R.lamp[0]); pb.rect(wx, top + 7, 4, 4, R.lamp[1]); pb.rect(wx + 4, top + 7, 1, 9, R.wood[1]); pb.rect(wx, top + 11, 10, 1, R.wood[1]);
        pb.rect(wx - 2, top + 16, 14, 3, R.wood[2]); for (let k = 0; k < 5; k++) { pb.px(wx - 1 + k * 3, top + 15, k % 2 ? R.pink[1] : R.cream[0]); pb.px(wx + k * 3, top + 15, R.grass[3]); }
        shadeEll(wx + 5, by + 6, 14, 5, 1, 0.5, lt); // light spilling onto the ground
      }
      // door with a step
      pb.rect(door - 7, by - 19, 14, 19, R.wood[0]); pb.rect(door - 6, by - 18, 12, 18, R.wood[2]); for (let k = 0; k < 3; k++) pb.rect(door - 6 + k * 4, by - 18, 1, 18, R.wood[1]); pb.px(door + 3, by - 9, R.lamp[0]);
      pb.rect(door - 9, by, 18, 3, R.stone[3]); pb.rect(door - 9, by, 18, 1, R.stone[4]);
      // roof: rounded back slope, then a puffy front slope of straw in rows
      const mid = (x0 + x1) / 2, inRoof = (x, y) => { const t = (y - ridge) / (eave - ridge); if (t < 0 || t > 1) return false; const xl = x0 + 18 - t * 26, xr = x1 - 18 + t * 26; if (x >= xl && x <= xr) return true; const ex = Math.min(Math.abs(x - (x0 - 2)), Math.abs(x - (x1 + 2))); return y > eave - 9 && ex < 7 && (x < xl + 6 || x > xr - 6) && false; };
      for (let y = ridge - 10; y <= ridge + 2; y++) for (let x = Math.floor(x0 + 6); x < x1 - 6; x++) { const dx = (x + 0.5 - mid) / ((x1 - x0) / 2 - 10), dy = (y + 0.5 - ridge - 1) / 11; if (dx * dx + dy * dy > 1) continue; pb.px(x, y, (y - ridge + 10) % 4 === 0 ? R.thatch[2] : (x < mid ? R.thatch[4] : R.thatch[3])); }
      for (let y = ridge; y <= eave + 1; y++) for (let x = x0 - 10; x <= x1 + 10; x++) {
        if (!inRoof(x, y)) continue;
        const row = Math.floor((y - ridge) / 6), wave = Math.round(Math.sin(x * 0.55 + row * 2) * 0.8), p = (y - ridge + wave + 60) % 6;
        let k = p === 0 ? 1 : p === 1 ? 3 : 2;
        if (p >= 2 && p <= 4 && ((x * 5 + row * 3) % 7) === 0) k = p === 2 ? 3 : 1;
        const u = (x - x0) / (x1 - x0); if (u < 0.42 && k < 4) k += (p === 0 ? 0 : 1); if (u > 0.78) k = Math.max(0, k - 1);
        pb.px(x, y, R.thatch[Math.min(4, k)]);
      }
      // puffy rounded corners at the eave
      for (const ex of [x0 - 4, x1 + 4]) { pb.ell(ex, eave - 3, 7, 5, ex < mid ? R.thatch[3] : R.thatch[1]); pb.ell(ex - 1, eave - 4, 4, 2, ex < mid ? R.thatch[4] : R.thatch[2]); }
      pb.rect(x0 + 16, ridge - 1, x1 - x0 - 32, 3, R.thatch[1]); pb.rect(x0 + 16, ridge - 1, (x1 - x0 - 32) / 2, 1, R.thatch[4]); pb.rect(mid, ridge - 1, (x1 - x0 - 32) / 2, 1, R.thatch[3]);
      for (let x = x0 - 10; x < x1 + 10; x += 2) { const d = (x * 7) % 3; pb.rect(x, eave, 2, 2 + d, R.thatch[1]); pb.px(x, eave, R.thatch[2]); }
      pb.rect(x0 - 6, eave + 3, x1 - x0 + 12, 1, R.thatch[0]);
      shadePoly([[x0, top], [x1, top], [x1, eave + 7], [x0, eave + 7]], 1, 0.5); // roof shadow on the wall
      // chimney + smoke
      if (chimney) {
        const [cx, cy] = chimney; pb.rect(cx, cy - 16, 10, 18, R.stone[2]); pb.rect(cx, cy - 16, 4, 18, R.stone[3]); pb.rect(cx - 1, cy - 18, 12, 3, R.stone[4]); pb.rect(cx + 1, cy - 17, 8, 1, R.stone[0]);
        for (let k = 0; k < 5; k++) { const sx = cx + 5 + k * 5, sy = cy - 22 - k * 7, sr = 2 + k * 0.8; shadeEll(sx, sy, sr + 1, sr, 1, 0.5, lt); pb.disc(sx, sy, sr * 0.6, k < 2 ? R.stone[5] : R.stone[4]); }
      }
    };
    cottage(54, 184, 170, 28, 46, 116, [70, 150], [146, 110]);
    cottage(256, 352, 158, 26, 40, 302, [272, 326], null);
    // ---- garden: fence and cabbage rows in front of the first cottage ----
    for (let x = 40; x < 200; x += 10) { pb.rect(x, 206, 3, 12, R.wood[1]); pb.px(x, 206, R.wood[2]); shadePoly([[x + 3, 214], [x + 7, 216], [x + 7, 219], [x + 3, 218]], 1); }
    pb.rect(40, 209, 160, 2, R.wood[2]); pb.rect(40, 214, 160, 2, R.wood[1]);
    for (let j = 0; j < 2; j++) { pb.rect(46, 224 + j * 14, 140, 7, R.dirt[0]); pb.rect(46, 224 + j * 14, 140, 2, R.dirt[1]); for (let i = 0; i < 12; i++) { const x = 52 + i * 12, y = 226 + j * 14; pb.ell(x + 1, y + 1, 4, 3, R.grass[1]); pb.ell(x, y, 4, 3, R.grass[3]); pb.ell(x - 1, y - 1, 2, 1.5, R.grass[5]); } }
    // ---- barrels, crates and a bench by the second cottage ----
    const barrel = (x, y) => { dropShadow(x + 3, y + 1, 7, 2.5); pb.rect(x - 6, y - 12, 12, 12, R.wood[2]); pb.rect(x + 2, y - 12, 4, 12, R.wood[1]); pb.rect(x - 6, y - 9, 12, 1, R.stone[1]); pb.rect(x - 6, y - 4, 12, 1, R.stone[1]); pb.ell(x, y - 12, 6, 2.5, R.wood[1]); pb.ell(x, y - 12, 5, 1.8, R.dirt[2]); };
    barrel(366, 160); barrel(378, 166);
    dropShadow(388, 150, 8, 3); pb.rect(380, 136, 14, 13, R.wood[2]); pb.rect(380, 136, 14, 3, R.dirt[2]); pb.line(380, 139, 394, 149, R.wood[1]); pb.line(394, 139, 380, 149, R.wood[1]);
    // a stone well with a little thatched roof
    { const x = 214, y = 292; shadePoly([[x + 8, y - 30], [x + 34, y - 18], [x + 30, y + 10], [x + 4, y + 8]], 1); dropShadow(x + 3, y + 3, 15, 5);
      pb.ell(x, y, 14, 7, R.stone[2]); pb.ell(x, y - 3, 14, 7, R.stone[3]); for (let a = 0; a < 6.28; a += 0.7) pb.rect(x + Math.cos(a) * 12 - 1, y - 3 + Math.sin(a) * 6, 3, 2, R.stone[4]); pb.ell(x, y - 4, 9, 4, R.stone[0]); pb.ell(x + 1, y - 3, 6, 2.5, R.water[1]); pb.px(x - 2, y - 4, R.water[4]);
      pb.rect(x - 13, y - 26, 3, 22, R.wood[1]); pb.rect(x + 11, y - 26, 3, 22, R.wood[1]); pb.rect(x - 13, y - 22, 27, 2, R.wood[2]);
      pb.poly([[x - 17, y - 26], [x + 18, y - 26], [x + 14, y - 38], [x - 13, y - 38]], R.thatch[2]); for (let k = 0; k < 3; k++) pb.rect(x - 15 + k, y - 34 + k * 3, 30 - k * 2, 1, R.thatch[1]); pb.rect(x - 13, y - 38, 13, 2, R.thatch[4]); pb.rect(x - 17, y - 26, 35, 2, R.thatch[1]);
      pb.rect(x - 2, y - 20, 5, 5, R.wood[2]); pb.rect(x - 2, y - 20, 5, 1, R.dirt[2]); pb.line(x, y - 22, x, y - 20, R.wood[0]); }
    const bush = (x, y, rad, seed, berries) => { shadeEll(x + 5, y + rad * 0.6, rad + 2, rad * 0.45, 1); cluster(x, y, rad, [R.grass[0], R.grass[1], R.grass[2], R.grass[3], R.grass[4]], Math.round(rad * 1.6), seed); if (berries) for (let k = 0; k < 6; k++) { const a = k * 1.1; pb.px(x + Math.cos(a) * rad * 0.6, y + Math.sin(a) * rad * 0.45, R.pink[1]); } };
    bush(150, 300, 12, 61, true); bush(178, 314, 8, 62, false); bush(262, 334, 10, 63, false); bush(404, 300, 9, 64, true); bush(36, 196, 11, 65, false); bush(612, 178, 12, 66, true);
    // lantern post at the fork of the path (warm pool of light)
    { const x = 352, y = 232; shadeEll(x + 4, y + 4, 22, 9, 1, 0.5, lt); shadeEll(x + 2, y + 3, 12, 5, 1, 1, lt); dropShadow(x + 2, y + 1, 4, 1.5);
      pb.rect(x - 1, y - 26, 3, 27, R.wood[1]); pb.rect(x - 1, y - 26, 1, 27, R.wood[2]); pb.rect(x - 4, y - 32, 9, 7, R.wood[0]); pb.rect(x - 3, y - 31, 7, 5, R.lamp[0]); pb.rect(x - 2, y - 31, 3, 3, R.lamp[1]); pb.rect(x - 5, y - 34, 11, 2, R.wood[1]); this._lamps = [[x, y - 28]]; }
  },
  tower() {
    const { R, pb, r, dk, lt, shadeEll, shadePoly, cluster } = this._c;
    const cx = 532, topC = 64, botC = 146, rx = 36, ry = 13;
    const bg = new Uint32Array(pb.d);
    // long cast shadow to the bottom-right
    shadePoly([[cx + 10, botC + ry - 2], [cx + 34, botC - 4], [cx + 96, botC + 20], [cx + 70, botC + ry + 22], [cx - 10, botC + ry + 6]], 1);
    for (let x = cx - rx; x <= cx + rx; x++) {
      const t = (x + 0.5 - cx) / rx, e = Math.sqrt(Math.max(0, 1 - t * t));
      const yTop = topC + ry * e, yBot = botC + ry * e;
      for (let y = Math.floor(yTop); y < yBot; y++) {
        const row = Math.floor((y - yTop) / 6), yy = (y - yTop) % 6;
        let c = t < -0.55 ? R.stone[4] : t < 0.05 ? R.stone[3] : t < 0.6 ? R.stone[2] : R.stone[1];
        if (yy < 1) c = hex32(dk(c32(c)));
        const joint = Math.floor((t * 7 + (row % 2) * 0.5 + 7) % 1 * 10) === 0;
        if (joint) c = hex32(dk(c32(c)));
        pb.px(x, y, c);
      }
    }
    // a few lighter chipped stones and cracks
    for (let i = 0; i < 30; i++) { const t = -0.9 + r() * 1.4, x = cx + t * rx, y = topC + 20 + r() * 70; pb.rect(x, y, 3, 2, R.stone[t < -0.4 ? 5 : 4]); }
    for (const [x0, y0] of [[cx - 6, topC + 40], [cx + 14, topC + 30]]) { let x = x0, y = y0; for (let k = 0; k < 10; k++) { pb.px(x, y, R.stone[0]); x += (k % 3) - 1; y += 1; } }
    // the top: broken rim with a dark inside
    pb.ell(cx, topC, rx, ry, R.stone[4]); pb.ell(cx, topC + 1, rx - 5, ry - 3, R.stone[0]); pb.ell(cx, topC + 4, rx - 7, ry - 6, R.stone[1]);
    // broken notch on the right: bring back what was behind
    const notch = [[cx + 2, topC - 20], [cx + rx + 4, topC - 20], [cx + rx + 4, topC + 26], [cx + 30, topC + 22], [cx + 24, topC + 12], [cx + 16, topC + 16], [cx + 11, topC + 6], [cx + 5, topC + 4]];
    let minX = 1e9, maxX = -1e9, minY = 1e9, maxY = -1e9; for (const [x, y] of notch) { minX = Math.min(minX, x); maxX = Math.max(maxX, x); minY = Math.min(minY, y); maxY = Math.max(maxY, y); }
    for (let y = Math.floor(minY); y <= maxY; y++) for (let x = Math.floor(minX); x <= maxX; x++) { let ins = false; for (let i = 0, j = notch.length - 1; i < notch.length; j = i++) { const [xi, yi] = notch[i], [xj, yj] = notch[j]; if ((yi > y + 0.5) !== (yj > y + 0.5) && x + 0.5 < (xj - xi) * (y + 0.5 - yi) / (yj - yi) + xi) ins = !ins; } if (ins && x >= 0 && y >= 0) pb.d[y * 640 + x] = bg[y * 640 + x]; }
    for (let i = 0; i < notch.length - 1; i++) { if (i === 0 || i === 1) continue; const [x0, y0] = notch[i], [x1, y1] = notch[i + 1]; pb.line(x0, y0, x1, y1, R.stone[4]); pb.line(x0, y0 + 1, x1, y1 + 1, R.stone[5]); }
    // fallen stones around the base
    for (const [x, y] of [[cx + 44, botC + 10], [cx + 52, botC + 16], [cx - 46, botC + 12], [cx + 30, botC + 22], [cx + 58, botC + 4]]) { shadeEll(x + 2, y + 2, 5, 2, 1); pb.ell(x, y, 4, 2.5, R.stone[3]); pb.ell(x - 1, y - 1, 2, 1.2, R.stone[4]); }
    // arched doorway at the front
    pb.rect(cx - 9, botC + ry - 24, 18, 24, R.stone[1]); pb.disc(cx, botC + ry - 24, 9, R.stone[1]); pb.rect(cx - 7, botC + ry - 22, 14, 22, R.stone[0]); pb.disc(cx, botC + ry - 22, 7, R.stone[0]);
    pb.rect(cx - 11, botC + ry - 1, 22, 3, R.stone[3]); pb.rect(cx - 11, botC + ry - 1, 22, 1, R.stone[4]);
    // ivy climbing the lit side, a small tree growing from the broken top
    for (let k = 0; k < 4; k++) { const x0 = cx - 30 + k * 7; for (let y = topC + 10 + k * 6; y < botC + 4; y += 3) { const x = x0 + Math.sin(y * 0.3 + k) * 2; pb.ell(x, y, 2.5, 1.8, (y + k) % 2 ? R.grass[2] : R.grass[3]); pb.px(x - 1, y - 1, R.grass[4]); } }
    cluster(cx - 8, topC - 10, 12, R.grass, 16, 77);
    this._tower = { cx, botC, ry };
  },
  forest() {
    const { R, pb, r, dk, lt, shadeEll, shadePoly, cluster, w } = this._c;
    // dappled leaf shadows under the canopy edge (on grass, paths and roofs alike)
    for (let i = 0; i < 46; i++) { const x = r() * w, y = 44 + r() * 46; const rx = 5 + r() * 11, ry = 2.5 + r() * 4; shadeEll(x, y, rx + 2, ry + 1, 1, 0.5); shadeEll(x, y, rx, ry, 1); }
    for (let i = 0; i < 14; i++) { const x = 420 + r() * 70, y = 128 + r() * 34; shadeEll(x, y, 4 + r() * 7, 2 + r() * 3, 1); } // under the big tree
  },
  canopy() {
    const { R, pb, r, shadeEll, shadePoly, cluster, w } = this._c;
    // the forest edge along the top: trunks with shadows, then layered crowns (dark behind, lit in front)
    for (let x = 0; x < w; x++) { const yb = 22 + Math.sin(x * 0.05) * 6 + Math.sin(x * 0.13) * 3; pb.rect(x, 0, 1, yb, R.forest[1]); }
    const crowns = [[50, -14, 40], [180, -16, 42], [320, -14, 40], [450, -18, 42], [610, -20, 44], [20, 10, 40], [84, 2, 38], [150, 8, 36], [216, -2, 40], [284, 10, 36], [352, 0, 40], [420, 6, 38], [486, -4, 40], [562, -2, 38], [628, 22, 34], [-6, 52, 28]];
    for (const [x, y, rad] of crowns) { shadeEll(x + 16, y + rad * 0.9 + 8, rad * 0.9, rad * 0.35, 1); pb.rect(x - 4, y + rad * 0.5, 8, rad * 0.55, R.wood[1]); pb.rect(x - 4, y + rad * 0.5, 3, rad * 0.55, R.wood[2]); pb.ell(x, y + rad * 1.05, 8, 2.5, R.forest[1]); }
    const forestRamp = [R.forest[0], R.forest[1], R.forest[2], R.grass[2], R.grass[3]];
    const litRamp = [R.forest[1], R.forest[2], R.grass[2], R.grass[3], R.grass[4]];
    crowns.forEach(([x, y, rad], i) => cluster(x, y, rad * 0.85, i % 2 ? forestRamp : litRamp, 34, 500 + i));
    // a big tree between the cottages and the tower
    shadeEll(452, 150, 30, 10, 1); pb.rect(426, 108, 10, 36, R.wood[1]); pb.rect(426, 108, 4, 36, R.wood[2]); pb.ell(431, 144, 10, 3, R.forest[1]);
    cluster(430, 92, 30, litRamp, 40, 909);
  },
  actors() {
    const { R, pb, r, dk, lt, shadeEll, dropShadow, sprite } = this._c;
    // the wanderer: blue hood with a floppy point, orange scarf, lantern held out; walking toward the tower
    const wx = 336, wy = 262;
    dropShadow(wx + 3, wy, 8, 3);
    sprite(26, 34, s => {
      // boots and cloak
      s.rect(9, 29, 3, 4, R.wood[1]); s.rect(14, 28, 3, 4, R.wood[1]); s.px(9, 32, R.wood[0]); s.px(16, 31, R.wood[0]);
      s.poly([[8, 15], [17, 15], [20, 30], [5, 30]], R.cloak[2]); s.poly([[8, 15], [11, 15], [9, 30], [5, 30]], R.cloak[3]); s.poly([[16, 15], [17, 15], [20, 30], [17, 30]], R.cloak[1]);
      s.rect(7, 29, 13, 1, R.cloak[1]); s.rect(7, 22, 12, 2, R.wood[1]); s.rect(9, 23, 4, 4, R.wood[2]); // belt + pouch
      // scarf with a tail blowing back
      s.rect(7, 13, 11, 3, R.fox[2]); s.rect(7, 13, 11, 1, R.fox[3]); s.poly([[7, 14], [1, 19], [3, 20], [8, 16]], R.fox[2]); s.px(2, 19, R.fox[1]);
      // hood with the point flopping back
      s.ell(12, 8, 6.5, 6.5, R.cloak[2]); s.ell(10, 6, 4, 3.5, R.cloak[3]); s.poly([[8, 4], [1, 2], [3, 6], [7, 8]], R.cloak[2]); s.px(2, 3, R.cloak[3]);
      s.ell(15, 9, 3.5, 4, R.skin[1]); s.rect(17, 7, 1, 5, R.skin[0]); s.px(16, 8, R.ink[0]); s.px(16, 9, R.ink[0]); s.px(18, 11, R.fox[1]);
      s.rect(12, 4, 6, 1, R.cloak[1]);
      // arm and lantern
      s.rect(18, 16, 3, 6, R.cloak[1]); s.rect(19, 21, 2, 2, R.skin[1]);
      s.px(20, 23, R.wood[0]); s.rect(18, 24, 6, 7, R.wood[0]); s.rect(19, 25, 4, 5, R.lamp[0]); s.rect(19, 25, 2, 2, R.lamp[1]); s.rect(18, 31, 6, 1, R.wood[1]);
    }, wx - 13, wy - 32);
    this._lamps.push([wx + 8, wy - 4]);
    // the fox: trotting ahead, head turned back to the wanderer
    const fx = 372, fy = 252;
    dropShadow(fx + 3, fy, 10, 2.5);
    sprite(30, 18, s => {
      s.poly([[6, 9], [1, 3], [0, 7], [3, 12], [8, 12]], R.fox[2]); s.poly([[1, 3], [0, 7], [2, 6]], R.cream[0]); s.px(1, 4, R.cream[0]); // tail with a pale tip
      s.ell(13, 10, 7.5, 3.5, R.fox[2]); s.ell(12, 9, 5, 2, R.fox[3]); s.ell(14, 12, 5, 1.5, R.cream[0]);
      s.rect(8, 12, 2, 4, R.fox[1]); s.rect(12, 12, 2, 4, R.fox[1]); s.rect(16, 12, 2, 4, R.fox[1]); s.rect(19, 12, 2, 4, R.fox[1]);
      s.px(8, 15, R.ink[0]); s.px(12, 15, R.ink[0]); s.px(16, 15, R.ink[0]); s.px(19, 15, R.ink[0]);
      s.ell(21, 6, 4, 3.5, R.fox[2]); s.poly([[18, 4], [19, 0], [21, 3]], R.fox[2]); s.poly([[22, 3], [24, 0], [25, 4]], R.fox[1]); s.px(19, 2, R.fox[0]);
      s.poly([[22, 6], [27, 7], [22, 9]], R.cream[0]); s.px(27, 7, R.ink[0]); s.px(21, 5, R.ink[0]); s.ell(20, 8, 2, 1.2, R.cream[0]);
    }, fx - 13, fy - 15);
  },
  lightPass() {
    const { R, pb, r, dk, lt, shadeEll, shadePoly, cluster, w, h } = this._c;
    // dithered light shafts from the low sun at the top-left
    for (const [x0, wd] of [[40, 34], [250, 46], [470, 28]]) {
      const sh = [[x0, -10], [x0 + wd, -10], [x0 + wd + 300, h + 10], [x0 + 300, h + 10]];
      shadePoly(sh, 1, 0.2, lt);
      shadePoly([[x0 + wd * 0.35, -10], [x0 + wd * 0.65, -10], [x0 + wd * 0.65 + 300, h + 10], [x0 + wd * 0.35 + 300, h + 10]], 1, 0.3, lt);
      shadePoly([[x0 + wd * 0.45, -10], [x0 + wd * 0.55, -10], [x0 + wd * 0.55 + 300, h + 10], [x0 + wd * 0.45 + 300, h + 10]], 1, 0.25, lt);
      for (let i = 0; i < 20; i++) { const t = r(), x = x0 + r() * wd + t * 300, y = -10 + t * (h + 20); pb.px(x, y, i % 3 ? R.lamp[1] : R.cream[0]); }
    }
    // lantern pools: warm dithered rings
    for (const [x, y] of this._lamps) { shadeEll(x, y + 8, 30, 14, 1, 0.35, lt); shadeEll(x, y + 4, 16, 8, 1, 0.75, lt); }
    // fireflies
    for (const [x, y] of [[300, 220], [392, 236], [360, 206], [270, 248], [410, 262], [180, 260], [470, 230]]) { pb.px(x, y, R.lamp[1]); pb.px(x + 1, y, R.lamp[0]); pb.px(x - 1, y, R.lamp[0]); pb.px(x, y - 1, R.lamp[0]); pb.px(x, y + 1, R.lamp[0]); }
  },
  frame() {
    const { R, pb, cluster, w, h } = this._c;
    // dark foreground frame: a branch with leaves across the top-left, ferns at the bottom-right
    const fg = new PB(w, h);
    const dark = [R.ink[0], R.forest[0], R.forest[0], R.forest[1], R.forest[1]];
    for (const [x, y, rad, sd] of [[-10, -6, 34, 1], [40, -14, 26, 2], [-20, 40, 22, 3]]) cluster(x, y, rad, dark, 30, 8000 + sd, fg);
    for (let k = 0; k < 9; k++) { const a = -2.75 + k * 0.2, len = 60 + (k % 3) * 14; for (let t = 0; t < len; t += 2) { const x = w + 6 + Math.cos(a) * t, y = h + 6 + Math.sin(a) * t * 0.9; const sz = 4 - t / len * 2.5; fg.ell(x, y, sz, sz * 0.7, (t / 2 + k) % 3 ? R.forest[1] : R.forest[2]); } }
    pb.draw(fg, 0, 0);
  },
  label() {
    const { R, pb } = this._c;
    const F5 = {
      A: '.###.#...##...#######...##...##...#', B: '####.#...##...#####.#...##...#####.', D: '####.#...##...##...##...##...#####.', E: '######....#....####.#....#....#####',
      H: '#...##...##...#######...##...##...#', I: '.###...#....#....#....#....#...###.', L: '#....#....#....#....#....#....#####', N: '#...##...###..##.#.##..###...##...#',
      O: '.###.#...##...##...##...##...#.###.', P: '####.#...##...#####.#....#....#....', T: '#####..#....#....#....#....#....#..', W: '#...##...##...##.#.##.#.##.#.#.#.#.',
      X: '#...##...#.#.#...#...#.#.#...##...#', 2: '.###.#...#....#...#...#...#...#####', 5: '######....####.....#....##...#.###.', '-': '...............###.................',
      '·': '.................#.................', ' ': '',
    };
    const t5 = (str, x, y, col, sh) => { let cx = x; for (const ch of str.toUpperCase()) { const g = F5[ch] || ''; for (let k = 0; k < g.length; k++) if (g[k] === '#') { const i = k % 5, j = k / 5 | 0; if (sh) pb.px(cx + i + 1, y + j + 1, sh); pb.px(cx + i, y + j, col); } cx += ch === ' ' ? 4 : ch === 'I' ? 5 : 6; } return cx; };
    const label = '25 · HI-BIT TOP-DOWN PIXEL';
    let tw = 0; for (const ch of label) tw += ch === ' ' ? 4 : ch === 'I' ? 5 : 6;
    const cw = tw + 16, ch = 40, cx = 10, cy = 360 - ch - 10;
    pb.rect(cx + 2, cy + 2, cw, ch, R.ink[0]);
    pb.rect(cx, cy, cw, ch, R.ui[0]); pb.rect(cx + 1, cy + 1, cw - 2, ch - 2, R.ui[1]); pb.rect(cx + 1, cy + 1, cw - 2, 1, R.stone[2]); pb.rect(cx + 1, cy + ch - 2, cw - 2, 1, R.ui[0]);
    t5(label, cx + 8, cy + 7, R.cream[0], R.ui[0]);
    [R.thatch[3], R.grass[3], R.water[3], R.cloak[2], R.fox[2], R.pink[1]].forEach((c, i) => { pb.rect(cx + 8 + i * 17, cy + 20, 15, 13, R.ui[0]); pb.rect(cx + 9 + i * 17, cy + 21, 13, 11, c); pb.rect(cx + 9 + i * 17, cy + 21, 13, 1, hex32(this._c.lt(c32(c)))); });
  },

};
