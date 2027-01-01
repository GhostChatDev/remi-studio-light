// Style 22 — 3D-to-pixel. 480x270 base, x4 nearest neighbour. The wanderer, the fox, the tower and the rocks are real 3D
// shapes (signed distance fields) ray-marched at pixel resolution: one sample per pixel, so no anti-aliasing at all.
// Light: the moon (top-left, cool) is the one key light, quantised into 4 hard bands; the lantern is a warm point light that
// only catches the edges that face it (the "normal-mapped" look). Bricks and cloak folds bend the normals a little.
// Outlines only where depth jumps or on the shadow side. Same scene as every style picture.
GENRES['22'] = {
  draw(ctx) {
    const w = 480, h = 270, r = RNG(2222);
    // ---------- ramps (dark -> light; shadows cooler, warm lantern versions separate) ----------
    const R = {
      sky: ['#12122c', '#1c1a40', '#2a2456', '#422e68', '#623878', '#8e467e', '#ba5a80', '#e07e80', '#f4aa88'],
      moon: ['#8a7ea0', '#bfaab0', '#ecd8c0', '#fff4e0'],
      far: ['#6e4a82', '#7e5a8c', '#966a96'], mid: ['#4a386c', '#564278', '#685086'], near: ['#30265a', '#3a2e64', '#483a70'],
      grass: ['#0e2230', '#16343a', '#204c3e', '#2e6646', '#46864e', '#72aa5a', '#b0cc6c'],
      grassW: ['#5a7a48', '#869a4e', '#bcb460'],
      stone: ['#1a1830', '#2a2842', '#433e5c', '#5f5878', '#857c98', '#b0a6ba'], stoneW: ['#8a6a5c', '#b88c66'],
      moss: ['#1a3634', '#2a5440', '#468048', '#80b05a'],
      cloak: ['#0e1a34', '#16304e', '#20486c', '#2e648c', '#4a8ab0', '#8ac0d8'], cloakW: ['#3e6e94', '#d09a6c'],
      pants: ['#121828', '#1c263c', '#283650', '#384a66'], pantsW: ['#3a4a66', '#8a6a5a'],
      skin: ['#6a3a3a', '#a8645a', '#dc9a7e', '#f8c8a4'], skinW: ['#f4a878', '#ffd6a6'],
      lea: ['#1e1018', '#3a2024', '#5a3428', '#7e4e32', '#a06a40'], leaW: ['#b06c3a', '#dc9a50'],
      scarf: ['#4a1420', '#7e2424', '#b4402a', '#e0663a', '#f8965a'], scarfW: ['#f48444', '#ffb466'],
      fox: ['#4a1a1c', '#842e20', '#bc4e26', '#e47a34', '#f8a858'], foxW: ['#f8963e', '#ffc878'],
      cream: ['#857890', '#bcaeb4', '#e8dcd0', '#fff6ea'], creamW: ['#ffd8a8', '#fff0c8'],
      dark: ['#120c14', '#22161c', '#34222a', '#4c3238'], darkW: ['#6a4232', '#94603e'],
      brass: ['#3a2414', '#6a4420', '#a07030', '#d0a048', '#f4d47a'], brassW: ['#e8ac4a', '#ffe08a'],
      lamp: ['#a86a2a', '#f0b040', '#ffe070', '#fff8c0'],
      fly: ['#6aa040', '#c0ec5c', '#f0ffa8'],
    };
    const PAL = Object.values(R).flat();
    const RI = new Map(); for (const k in R) R[k].forEach((c, i) => { if (!RI.has(c32(c))) RI.set(c32(c), [R[k], i]); });
    const step = (v, n) => { const e = RI.get(v); if (!e) return v; const [ramp, i] = e; return c32(ramp[Math.max(0, Math.min(ramp.length - 1, i + n))]); };
    const BT = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    // ---------- shared layout ----------
    const GP = [[0, 0.84], [0.15, 0.80], [0.40, 0.755], [0.58, 0.745], [0.78, 0.725], [0.92, 0.75], [1.0, 0.78]];
    const gyN = u => { for (let i = 0; i < GP.length - 1; i++) { const [a, ya] = GP[i], [b, yb] = GP[i + 1]; if (u <= b) { const t = (u - a) / (b - a); return ya + (yb - ya) * (1 - Math.cos(t * Math.PI)) / 2; } } return GP[GP.length - 1][1]; };
    const gy = x => Math.round(gyN(x / w) * h);
    const pb = new PB(w, h);

    // ---------- sky, stars, moon (moon is a banded sphere too) ----------
    pb.vgrad(0, 0, w, 190, R.sky.slice(0, 8));
    for (let i = 0; i < 60; i++) { const x = r() * w | 0, y = r() * 100 | 0; pb.px(x, y, r() < 0.3 ? R.moon[3] : R.moon[1]); }
    for (const [x, y] of [[150, 22], [262, 36], [326, 14], [440, 48], [210, 70], [100, 98]]) { pb.px(x, y, R.moon[3]); for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) pb.px(x + dx, y + dy, R.moon[2]); }
    const mx = 67, my = 48, mr = 17;
    for (let y = my - 40; y < my + 40; y++) for (let x = mx - 40; x < mx + 40; x++) { const d = Math.hypot(x + 0.5 - mx, y + 0.5 - my); if (d < 40 && d > mr && BT(x, y) < 0.8 * (1 - (d - mr) / 23)) pb.px(x, y, step(pb.get(x, y), 1)); }
    for (let y = my - mr; y <= my + mr; y++) for (let x = mx - mr; x <= mx + mr; x++) {
      const nx = (x + 0.5 - mx) / mr, ny = (y + 0.5 - my) / mr, q = nx * nx + ny * ny; if (q > 1) continue;
      const nz = Math.sqrt(1 - q), l = -0.55 * nx - 0.5 * ny + 0.67 * nz;
      pb.px(x, y, R.moon[l > 0.75 ? 3 : l > 0.42 ? 2 : l > 0.12 ? 1 : 0]);
    }
    for (const [cx, cy, cr] of [[mx + 5, my + 4, 3.2], [mx - 6, my + 6, 2.2], [mx + 3, my - 7, 2], [mx + 9, my - 2, 1.5]]) { pb.disc(cx, cy, cr, R.moon[1]); pb.disc(cx - 0.7, cy - 0.7, cr * 0.55, R.moon[2]); }

    // ---------- distant hills: each layer banded by its slope (faces toward the moon lighter) ----------
    const ly = (base, a1, f1, p1, a2, f2) => x => Math.round((base + a1 * Math.sin(x / w * f1 + p1) + a2 * Math.sin(x / w * f2)) * h);
    const L1 = ly(0.60, 0.035, 7, 1, 0.015, 19), L2 = ly(0.665, 0.035, 5, 2.5, 0.012, 23), L3 = ly(0.715, 0.03, 4, 0.5, 0.01, 17);
    const layer = (L, ramp, depth) => { for (let x = 0; x < w; x++) { const y = L(x), sl = L(x + 3) - L(x - 3); pb.rect(x, y, 1, h - y, ramp[0]); const lit = sl > 0 ? 2 : sl > -2 ? 1 : 0; for (let j = 0; j < depth; j++) pb.px(x, y + j, ramp[Math.max(0, lit - (j > depth / 2 ? 1 : 0))]); } };
    layer(L1, R.far, 5);
    // cone trees on the middle layer: two bands, lit on the left
    for (let i = 0; i < 26; i++) { const x = r() * w | 0, y = L2(x), th = 9 + (r() * 8 | 0); pb.poly([[x - 4, y + 2], [x, y - th], [x + 4, y + 2]], R.mid[0]); pb.poly([[x - 4, y + 2], [x, y - th], [x, y + 2]], R.mid[1]); }
    layer(L2, R.mid, 6);
    layer(L3, R.near, 4);
    for (let i = 0; i < 12; i++) { const x = r() * w | 0, y = L3(x); pb.ell(x, y - 2, 5 + r() * 4, 4, R.near[0]); pb.ell(x - 1.5, y - 3.5, 3, 2, R.near[1]); }

    // ---------- main hill (bands, ground faces up: lighter near the crest) ----------
    const LPX = 192 + 17.5, LPY = gy(192) - 30.5; // lantern on screen
    for (let x = 0; x < w; x++) {
      const y0 = gy(x);
      for (let y = y0; y < h; y++) { const t = (y - y0) / 64; let k = t < 0.06 ? 4 : t < 0.32 ? 3 : t < 0.8 ? 2 : 1; const e = [0.06, 0.32, 0.8][4 - k]; if (e !== undefined && Math.abs(t - e) < 0.03 && BT(x, y) < 0.5) k--; pb.px(x, y, R.grass[k]); }
      pb.px(x, y0, R.grass[5]);
    }
    // lantern light pool on the ground: hard warm bands
    for (let y = LPY; y < h; y++) for (let x = LPX - 90; x < LPX + 90; x++) {
      if (x < 0 || x >= w || y < gy(x)) continue;
      const d = Math.hypot((x + 0.5 - LPX) / 62, (y + 0.5 - (gy(LPX) + 3)) / 12);
      const k = d < 0.38 ? 2 : d < 0.68 ? 1 : d < 1 ? 0 : -1; if (k < 0) continue;
      if (k === 0 && BT(x, y) > 0.55) continue; pb.px(x, y, R.grassW[k]);
    }
    // grass tufts: two tones, lit on the moon side
    for (let i = 0; i < 260; i++) { const x = r() * w | 0, y = gy(x) + 3 + (r() * (h - gy(x)) | 0); const v = pb.get(x, y); pb.px(x, y, step(v, 1)); pb.px(x, y - 1, step(v, 1)); pb.px(x + 1, y, step(v, -1)); }
    for (let x = 0; x < w; x++) if (r() < 0.5) { const y = gy(x), hh = 1 + (r() * 3 | 0); for (let j = 1; j <= hh; j++) pb.px(x, y - j, j === hh ? R.grass[5] : R.grass[4]); }
    for (let i = 0; i < 22; i++) { const x = r() * w | 0, y = gy(x) + 4 + (r() * 30 | 0); pb.px(x, y, [R.fox[3], R.cream[3], R.sky[6]][i % 3]); pb.px(x, y + 1, R.grass[2]); }

    // ---------- tiny 3D renderer: signed distance fields, one ray per pixel, orthographic ----------
    const capT = (ax, ay, az, bx, by, bz, r1, r2 = r1) => { const ux = bx - ax, uy = by - ay, uz = bz - az, bb = ux * ux + uy * uy + uz * uz;
      return (x, y, z) => { const px = x - ax, py = y - ay, pz = z - az; let t = (px * ux + py * uy + pz * uz) / bb; t = t < 0 ? 0 : t > 1 ? 1 : t; const dx = px - ux * t, dy = py - uy * t, dz = pz - uz * t; return Math.sqrt(dx * dx + dy * dy + dz * dz) - (r1 + (r2 - r1) * t); }; };
    const ell = (cx, cy, cz, rx, ry, rz) => (x, y, z) => { const px = x - cx, py = y - cy, pz = z - cz; const k0 = Math.sqrt((px / rx) ** 2 + (py / ry) ** 2 + (pz / rz) ** 2), k1 = Math.sqrt((px / (rx * rx)) ** 2 + (py / (ry * ry)) ** 2 + (pz / (rz * rz)) ** 2); return k1 < 1e-9 ? -Math.min(rx, ry, rz) : k0 * (k0 - 1) / k1; };
    const box = (cx, cy, cz, hx, hy, hz, rr = 0, rot = 0) => { const c = Math.cos(rot), s = Math.sin(rot);
      return (x, y, z) => { let px = x - cx, py = y - cy; const tx = px * c + py * s; py = -px * s + py * c; px = tx; const qx = Math.abs(px) - hx + rr, qy = Math.abs(py) - hy + rr, qz = Math.abs(z - cz) - hz + rr; return Math.hypot(Math.max(qx, 0), Math.max(qy, 0), Math.max(qz, 0)) + Math.min(Math.max(qx, qy, qz), 0) - rr; }; };
    const smin = (a, b, k) => { const hh = Math.max(k - Math.abs(a - b), 0) / k; return Math.min(a, b) - hh * hh * k * 0.25; };
    // a group of parts -> {d, m}
    const group = (parts, bb, id) => {
      let lastPart = null;
      const d = (x, y, z) => { let dd = 1e9, best = 1e9; for (const p of parts) { const v = p.f(x, y, z); if (v < best) { best = v; lastPart = p; } dd = p.s ? smin(dd, v, p.s) : Math.min(dd, v); } return dd; };
      return { d, bb, id, mat: (x, y, z) => { d(x, y, z); const m = lastPart.m; return typeof m === 'function' ? m(x, y, z) : m; }, bend: (x, y, z, n) => { d(x, y, z); if (lastPart.bend) lastPart.bend(x, y, z, n); } };
    };
    const ZB = new Float32Array(w * h).fill(-1e9), MB = new Array(w * h).fill(null), NB = new Float32Array(w * h * 3), IB = new Int8Array(w * h).fill(-1), PZ = new Float32Array(w * h);
    const render = (G, k = 0.7) => {
      const [x0, y0, x1, y1] = G.bb;
      for (let y = Math.max(0, y0); y < Math.min(h, y1); y++) for (let x = Math.max(0, x0); x < Math.min(w, x1); x++) {
        const X = x + 0.5, Y = y + 0.5; let z = 40, hit = false;
        for (let i = 0; i < 120 && z > -40; i++) { const dd = G.d(X, Y, z); if (dd < 0.2) { hit = true; break; } z -= Math.max(dd * k, 0.12); }
        if (!hit || z <= ZB[y * w + x]) continue;
        const e = 0.35; let nx = G.d(X + e, Y, z) - G.d(X - e, Y, z), ny = G.d(X, Y + e, z) - G.d(X, Y - e, z), nz = G.d(X, Y, z + e) - G.d(X, Y, z - e);
        const n = [nx, ny, nz]; G.bend(X, Y, z, n); const l = Math.hypot(n[0], n[1], n[2]) || 1;
        const i = y * w + x; ZB[i] = z; PZ[i] = z; MB[i] = G.mat(X, Y, z); IB[i] = G.id; NB[i * 3] = n[0] / l; NB[i * 3 + 1] = n[1] / l; NB[i * 3 + 2] = n[2] / l;
      }
    };
    const M = k => ({ c: R[k], w: R[k + 'W'] });
    const MAT = { cloak: M('cloak'), pants: M('pants'), skin: M('skin'), lea: M('lea'), scarf: M('scarf'), fox: M('fox'), cream: M('cream'), dark: M('dark'), brass: M('brass'), stone: M('stone'),
      stoneIn: { c: [R.stone[0], R.stone[0], R.stone[1], R.stone[1]], w: R.stoneW, dim: 1 }, mortar: { c: R.stone, w: R.stoneW, dim: 1 }, moss: { c: R.moss, w: R.grassW }, glass: { glow: 1 } };

    // ---------- the wanderer (faces right) ----------
    const X0 = 192, Y0 = gy(192);
    const A = (f, ...a) => { const o = [...a]; for (let i = 0; i < 6 && i < o.length; i += 3) { o[i] += X0; o[i + 1] += Y0; } return f(...o); };
    const AE = (cx, cy, cz, rx, ry, rz) => ell(cx + X0, cy + Y0, cz, rx, ry, rz);
    const AB = (cx, cy, cz, hx, hy, hz, rr, rot) => box(cx + X0, cy + Y0, cz, hx, hy, hz, rr, rot);
    const fold = (x, y, z, n) => { const ly = y - Y0; if (ly > -40) n[0] += 0.26 * Math.sin((x - X0) * 0.7 + ly * 0.18) * Math.min(1, (ly + 40) / 12); };
    const CL1 = A(capT, 0, -47, 0, -1, -20, 0, 6.5, 12.5), CL2 = A(capT, -2, -36, 0, -10, -20, 0, 8, 10);
    const hero = group([
      { f: A(capT, -1, -20, -3, -6, -4, -3, 3), m: MAT.pants },
      { f: A(capT, 2, -20, 3, 8, -4, 3, 3.2), m: MAT.pants },
      { f: AE(-7, -2.5, -3, 4.6, 2.8, 3), m: MAT.lea }, { f: AE(9, -2.6, 3, 5, 2.9, 3.2), m: MAT.lea },
      { f: (x, y, z) => Math.max(CL1(x, y, z * 1.2) / 1.2, (y - Y0) + 15.5), m: MAT.cloak, s: 2.5, bend: fold },
      { f: (x, y, z) => Math.max(CL2(x, y, z * 1.3) / 1.3, (y - Y0) + 16.5), m: MAT.cloak, s: 2.5, bend: fold },
      { f: AE(0, -32.5, 0, 10.2, 1.5, 8.8), m: MAT.lea },
      { f: AB(-9.5, -27.5, 4.5, 3.4, 3.8, 2.4, 1.2), m: MAT.lea }, { f: A(capT, 5, -45, 5, -8, -31, 6.5, 0.9), m: MAT.lea },
      { f: AE(1, -48.5, 0, 7.6, 3, 7.4), m: MAT.scarf },
      { f: A(capT, -5, -48, -2, -16, -44, -3, 2.8, 2.1), m: MAT.scarf, s: 1.5 }, { f: A(capT, -16, -44, -3, -23, -47, -3, 2.1, 1.4), m: MAT.scarf, s: 1.5 },
      { f: AE(2, -58, 0, 9.5, 9.5, 9), m: MAT.cloak, s: 2 },
      { f: A(capT, -3, -63, 0, -16, -70, -1, 6, 1.2), m: MAT.cloak, s: 3 },
      { f: AE(8, -56.2, 1, 5.2, 5.8, 5.6), m: MAT.skin },
      { f: A(capT, 3, -66.5, 3.5, 11.6, -63.2, 2.5, 2.1, 1.6), m: MAT.cloak, s: 1 },
      { f: A(capT, -3, -44, -5, -6, -33, -6, 2.6), m: MAT.cloak },
      { f: A(capT, 3, -44, 5, 10, -41, 7, 3), m: MAT.cloak, s: 1.5 }, { f: A(capT, 10, -41, 7, 16, -40, 7, 2.6, 2.2), m: MAT.cloak },
      { f: AE(17.5, -39.5, 7, 2.3, 2.2, 2.2), m: MAT.skin },
      { f: A(capT, 16.2, -38, 7, 15.6, -36, 7, 0.7), m: MAT.brass }, { f: A(capT, 18.8, -38, 7, 19.4, -36, 7, 0.7), m: MAT.brass },
      { f: A(capT, 17.5, -36, 7, 17.5, -34.4, 7, 2.6, 3.8), m: MAT.brass },
      { f: AB(17.5, -30.5, 7, 3, 3.3, 3, 0.5), m: MAT.glass },
      { f: A(capT, 14.4, -34, 10, 14.4, -27, 10, 0.75), m: MAT.brass }, { f: A(capT, 20.6, -34, 10, 20.6, -27, 10, 0.75), m: MAT.brass },
      { f: AB(17.5, -26.4, 7, 3.9, 0.9, 3.9, 0.4), m: MAT.brass },
    ], [X0 - 32, Y0 - 76, X0 + 26, Y0 + 3], 1);
    render(hero, 0.6);
    const LP = [X0 + 17.5, Y0 - 30.5, 12];

    // ---------- the fox (faces right) ----------
    const FX = 268, FY = gy(268);
    const F = (f, ...a) => { const o = [...a]; for (let i = 0; i < 6 && i < o.length; i += 3) { o[i] += FX; o[i + 1] += FY; } return f(...o); };
    const FE = (cx, cy, cz, rx, ry, rz) => ell(cx + FX, cy + FY, cz, rx, ry, rz);
    const sock = (x, y) => (y - FY > -3.2 ? MAT.dark : MAT.fox);
    const fox = group([
      { f: FE(0, -11, 0, 11, 5.4, 5), m: MAT.fox, s: 3 },
      { f: FE(8, -12.5, 0, 5, 5.6, 4.6), m: MAT.fox, s: 3 },
      { f: FE(10.3, -10.6, 1.8, 3.4, 4.2, 3.2), m: MAT.cream, s: 1 },
      { f: FE(13, -18.5, 0, 4.8, 4.4, 4.2), m: MAT.fox, s: 2.5 },
      { f: F(capT, 15, -18, 0, 21.2, -16.6, 0, 2.6, 0.9), m: (x, y) => (y - FY > -17 ? MAT.cream : MAT.fox), s: 1.5 },
      { f: FE(21.4, -16.8, 0, 1.1, 1, 1), m: MAT.dark },
      { f: F(capT, 11, -21.5, -1.6, 10, -27.5, -1.6, 2.1, 0.4), m: MAT.fox }, { f: F(capT, 14.6, -21.8, 1.6, 14.8, -28, 1.6, 2.1, 0.4), m: MAT.fox },
      { f: F(capT, 7, -10, 2.2, 9, 0, 2.2, 1.6, 1.3), m: sock, s: 1 }, { f: F(capT, 5, -10, -2.2, 3.5, 0, -2.2, 1.6, 1.3), m: sock, s: 1 },
      { f: F(capT, -7, -10, 2.2, -9.5, 0, 2.2, 1.7, 1.3), m: sock, s: 1 }, { f: F(capT, -4.5, -10, -2.2, -3, 0, -2.2, 1.7, 1.3), m: sock, s: 1 },
      { f: F(capT, -10, -12, 0, -18, -17, 0, 2.8, 4.6), m: MAT.fox, s: 2 },
      { f: F(capT, -18, -17, 0, -25.5, -14.5, 0, 4.6, 1.6), m: (x) => (x - FX < -21.5 ? MAT.cream : MAT.fox), s: 2 },
    ], [FX - 32, FY - 32, FX + 25, FY + 3], 2);
    render(fox, 0.6);

    // ---------- the ruined round tower (hollow cylinder, broken top, bricks bend the normals) ----------
    const TCX = 372, TR = 21, TTH = 4, TB = gy(372) + 3, TT = 70;
    const hsh = (a, b) => { let t = Math.imul(a * 374761393 + b * 668265263, 1274126177); t ^= t >>> 13; return ((t >>> 0) % 1000) / 1000; };
    const topY = (a, back) => { const c = Math.cos(a); let y = TT + 30 * Math.max(0, Math.min(1, (c + 0.1) / 1.0)) + Math.round((4 * Math.sin(5 * a + 1) + 3 * Math.sin(11 * a)) / 3) * 3; if (c < -0.5 && c > -0.82) y -= 6; return back ? y - 6 : y; };
    const arch = (x, y, cx, top, hw, bot) => (y < top ? Math.hypot(x - cx, y - top) - hw : Math.max(Math.abs(x - cx) - hw, y - bot));
    const towerD = (x, y, z) => {
      const dx = x - TCX, rr = Math.hypot(dx, z), a = Math.atan2(z, dx);
      let d = Math.abs(rr - (TR - TTH / 2)) - TTH / 2;
      d = Math.max(d, topY(a, z < 0) - y, y - TB);
      if (z > 0) { d = Math.max(d, -arch(x, y, TCX - 3, 106, 4.5, 121)); d = Math.max(d, -arch(x, y, TCX + 1, TB - 20, 6.5, TB + 6)); d = Math.max(d, -arch(x, y, TCX - 15, 150, 1.6, 157)); }
      return d;
    };
    const tower = {
      d: towerD, bb: [TCX - TR - 2, TT - 14, TCX + TR + 2, TB + 1], id: 3,
      mat: (x, y, z) => { const dx = x - TCX, rr = Math.hypot(dx, z), a = Math.atan2(z, dx);
        if (y < topY(a, z < 0) + 2.2 && rr > TR - TTH + 0.6) return MAT.moss;
        if (rr < TR - TTH + 0.6) return MAT.stoneIn;
        const u = (a + Math.PI) * TR, v = y - TB + 600, row = Math.floor(v / 6), off = row & 1 ? 5 : 0, fu = ((u + off) % 10 + 10) % 10, fv = v % 6;
        if (fu < 1 || fv < 1) return MAT.mortar;
        const hb = hsh(row, Math.floor((u + off) / 10));
        return hb < 0.07 ? MAT.mortar : MAT.stone; },
      bend: (x, y, z, n) => { const dx = x - TCX, rr = Math.hypot(dx, z); if (rr < TR - 1) return; const a = Math.atan2(z, dx), u = (a + Math.PI) * TR, v = y - TB + 600, row = Math.floor(v / 6), off = row & 1 ? 5 : 0, fu = ((u + off) % 10 + 10) % 10, fv = v % 6;
        const tx = -Math.sin(a), tz = Math.cos(a); // direction of increasing angle
        if (fv >= 1 && fv < 2) n[1] -= 0.4; else if (fv >= 5) n[1] += 0.2;
        if (fu >= 1 && fu < 2) { n[0] -= tx * 0.3; n[2] -= tz * 0.3; } },
    };
    render(tower, 0.55);

    // ---------- rocks and a tumbled block (lumpy SDFs read as facets once banded) ----------
    // faceted rock: intersection of a few tilted planes (a low-poly model), flattened a little
    const lump = (cx, cy, rr, sd) => { const rn = RNG(900 + sd), PL = [[0, -1, 0, 0.75]];
      for (let k = 0; k < 9; k++) { const a = (k + rn() * 0.6) / 9 * Math.PI * 2, el = k % 2 ? -0.1 - rn() * 0.3 : -0.55 - rn() * 0.4; PL.push([Math.cos(a) * Math.cos(el), Math.sin(el), Math.sin(a) * Math.cos(el), 0.85 + rn() * 0.2]); }
      PL.push([0, 1, 0, 0.6]);
      return (x, y, z) => { const px = (x - cx) / rr, py = (y - cy) / (rr * 0.8), pz = z / rr; let d = -1e9; for (const [a, b, c, o] of PL) d = Math.max(d, a * px + b * py + c * pz - o); d = Math.max(d, Math.hypot(px, py, pz) - 1.25); return d * rr * 0.8; }; };
    const rocks = group([
      { f: lump(TCX - 29, TB - 1, 4.6, 1), m: MAT.stone }, { f: lump(TCX - 37, TB + 3, 3.2, 2), m: MAT.stone }, { f: lump(TCX + 28, TB - 1, 4.4, 3), m: MAT.stone },
      { f: lump(TCX + 38, TB + 4, 3, 4), m: MAT.stone }, { f: box(302, gy(302) - 3.6, 0, 5.4, 3.8, 4.4, 0.9, -0.18), m: MAT.stone }, { f: lump(120, gy(120) + 1, 2.8, 5), m: MAT.stone },
    ], [0, 120, w, h], 4);
    render(rocks, 0.5);

    // ---------- contact shadows (moon top-left -> shadows fall right), drawn before the shapes go on ----------
    const shade = (cx, cy, rx, ry, dens = 1) => { for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
      if (x < 0 || y < 0 || x >= w || y >= h || y < gy(x)) continue; const v = pb.get(x, y), e = RI.get(v); if (!e) continue;
      const d = Math.hypot((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry); if (d > 1) continue;
      const lv = (1 - d) * 2.4 * dens, k = Math.floor(lv) + ((lv % 1) > BT(x, y) ? 1 : 0);
      pb.d[y * w + x] = e[0] === R.grassW ? c32(R.grass[Math.max(1, 4 - k)]) : step(v, -k); } };
    shade(X0 + 2, Y0 + 1, 22, 4.5, 1.6); shade(FX - 1, FY + 1, 20, 3.5, 1.4); shade(TCX + 14, TB + 1, 40, 7, 1.6); shade(TCX + 46, TB + 3, 18, 4, 1);
    shade(305, gy(305) + 1, 11, 2.5, 1.2); shade(TCX - 26, TB + 2, 12, 2.5, 1);

    // ---------- shading: 4 moon bands, warm lantern catch-light on the edges facing it ----------
    const LM = (() => { const v = [-0.62, -0.62, 0.48], l = Math.hypot(...v); return v.map(c => c / l); })();
    for (let i = 0; i < w * h; i++) {
      const m = MB[i]; if (!m) continue;
      const x = i % w, y = i / w | 0, nx = NB[i * 3], ny = NB[i * 3 + 1], nz = NB[i * 3 + 2];
      if (m.glow) { pb.d[i] = c32(R.lamp[nz > 0.85 ? 3 : nz > 0.4 ? 2 : 1]); continue; }
      const dm = Math.max(0, nx * LM[0] + ny * LM[1] + nz * LM[2]);
      const v = 0.14 + 0.86 * dm - (m.dim ? 0.2 : 0);
      let k = v > 0.8 ? 3 : v > 0.56 ? 2 : v > 0.34 ? 1 : 0;
      const off = m.c.length > 4 ? 1 : 0; let col = m.c[Math.min(m.c.length - 1, k + off)];
      if (off && v > 0.93 && nz < 0.55) col = m.c[m.c.length - 1];
      if (m === MAT.mortar) col = m.c[Math.max(0, k)];
      const lx = LP[0] - (x + 0.5), lyy = LP[1] - (y + 0.5), lz = LP[2] - PZ[i], ld = Math.hypot(lx, lyy, lz);
      const ll = Math.max(0, (nx * lx + ny * lyy + nz * lz) / ld) * Math.max(0, 1 - ld / 78) ** 1.2 * 1.7 * (0.4 + 0.6 * (1 - Math.max(0, nz)));
      if (m.w && ll > 0.62) col = m.w[1]; else if (m.w && ll > 0.3) col = m.w[0];
      pb.d[i] = c32(col);
    }
    // eyes
    pb.rect(X0 + 10, Y0 - 58, 1, 2, R.dark[0]); pb.px(X0 + 12, Y0 - 54, R.skin[1]);
    pb.px(FX + 15, FY - 19, R.dark[0]); pb.px(FX + 14, FY - 19, R.dark[0]);
    // selective outline: depth jumps inside a shape (the farther pixel darkens), silhouette only on the shadow side (right / below)
    { const src = new Uint32Array(pb.d);
      for (let y = 1; y < h - 1; y++) for (let x = 1; x < w - 1; x++) {
        const i = y * w + x;
        if (MB[i]) { if (MB[i].glow || IB[i] === 4) continue; const sl = (k, ax) => { const nz = Math.max(0.12, NB[k * 3 + 2]); return Math.max(-8, Math.min(8, -NB[k * 3 + ax] / nz)); };
          for (const [j, ax, sg] of [[i + 1, 0, 1], [i - 1, 0, -1], [i + w, 1, 1], [i - w, 1, -1]]) { if (!MB[j] || IB[j] !== IB[i]) continue; const pred = ZB[i] + sg * 0.5 * (sl(i, ax) + sl(j, ax)); if (ZB[j] - pred > 2.5) { pb.d[i] = step(src[i], -2); break; } }
          continue; }
        for (const [j, side] of [[i - 1, 1], [i - w, 1], [i + 1, 0]]) { const m = MB[j]; if (m && !m.glow && m.c && (side || IB[j] === 3)) { pb.d[i] = c32(m.c[0]); break; } }
      } }
    // ivy hanging on the shadow side of the tower
    for (let s = 0; s < 3; s++) { let x = TCX + 13 + s * 3; for (let y = TT + 40 + s * 8; y < TB - 4 - s * 10; y++) { if (y % 7 === s) x += (r() < 0.5 ? -1 : 1); if (MB[y * w + x] === MAT.stone || MB[y * w + x] === MAT.mortar) { pb.px(x, y, R.moss[1]); if (y % 3 === 0) { pb.px(x - 1, y, R.moss[2]); pb.px(x + 1, y + 1, R.moss[0]); } } } }

    // ---------- glow drawn in pixels: lantern bands on the world around it, fireflies ----------
    for (let y = LPY - 24; y < LPY + 24; y++) for (let x = LPX - 24; x < LPX + 24; x++) {
      if (x < 0 || y < 0 || x >= w || y >= h) continue; const i = y * w + x; if (MB[i] && IB[i] !== 4) continue;
      const d = Math.hypot(x + 0.5 - LPX, (y + 0.5 - LPY) * 1.05), t = BT(x, y);
      if (d < 7 && t < 0.4) pb.px(x, y, R.lamp[2]); else if (d < 12 && t < 0.22) pb.px(x, y, R.lamp[1]); else if (d < 18 && t < 0.09) pb.px(x, y, R.lamp[0]); else if (d < 24 && t < 0.03) pb.px(x, y, R.lamp[0]);
    }
    for (const [x, y] of [[164, 152], [236, 134], [298, 150], [146, 178], [330, 168], [212, 118], [414, 150], [118, 140], [446, 188], [262, 170], [96, 196]]) {
      if (MB[y * w + x]) continue;
      for (let j = -3; j <= 3; j++) for (let i = -3; i <= 3; i++) { const d = Math.hypot(i, j); if (d < 3.3 && d > 1.2 && !((x + i + y + j) & 1) && !MB[(y + j) * w + x + i]) pb.px(x + i, y + j, step(pb.get(x + i, y + j), 1)); }
      pb.px(x, y, R.fly[2]); pb.px(x + 1, y, R.fly[1]); pb.px(x - 1, y, R.fly[1]); pb.px(x, y - 1, R.fly[1]); pb.px(x, y + 1, R.fly[0]);
    }

    // ---------- foreground: dark blades and a big banded boulder out of frame (bottom right) ----------
    for (let x = 0; x < w; x += 3) { const hh = 3 + (r() * 8 | 0); pb.poly([[x, h], [x + 1 + (r() * 3 | 0), h - hh], [x + 3, h]], R.grass[0]); if (r() < 0.4) pb.px(x + 1, h - hh + 1, R.grass[1]); }
    { const cx = 470, cy = 292, rr = 52;
      for (let y = cy - rr; y < h; y++) for (let x = cx - rr - 10; x < w; x++) {
        const dx = (x + 0.5 - cx) / (rr + 10), dy = (y + 0.5 - cy) / rr, q = dx * dx + dy * dy; if (q > 1 || x < 0 || y < 0) continue;
        const nz = Math.sqrt(1 - q) + 0.25 * Math.sin(x * 0.4) * Math.sin(y * 0.5), l = -0.62 * dx - 0.62 * dy + 0.48 * nz;
        pb.px(x, y, ['#0a0e1c', '#141c2e', '#222e44'][l > 0.6 ? 2 : l > 0.2 ? 1 : 0]);
      } }

    // ---------- label card: a bevelled plate, swatches as tiny banded cubes ----------
    if (!F3['·']) F3['·'] = '000000010000000';
    const label = '22 · 3D-to-pixel';
    const F5 = { '2': '.###.#...#....#...#...#...#...#####', '3': '####.....#....#.###.....#....#####.', 'D': '####.#...##...##...##...##...#####.',
      'T': '#####..#....#....#....#....#....#..', 'O': '.###.#...##...##...##...##...#.###.', 'P': '####.#...##...#####.#....#....#....',
      'I': '.###...#....#....#....#....#...###.', 'X': '#...##...#.#.#...#...#.#.#...##...#', 'E': '######....#....####.#....#....#####',
      'L': '#....#....#....#....#....#....#####', '-': '...............###...............', '·': '.................#.................', ' ': '' };
    const p5 = (str, x, y, col, sh) => { let cx = x; for (const ch of str.toUpperCase()) { const g = F5[ch] || ''; for (let k = 0; k < g.length; k++) if (g[k] === '#') { const i = k % 5, j = k / 5 | 0; if (sh) pb.px(cx + i + 1, y + j + 1, sh); pb.px(cx + i, y + j, col); } cx += 6; } return cx; };
    const cw = Math.max(label.length * 6 + 15, 6 * 16 + 16), cx0 = 8, cy0 = 224, chh = 40;
    pb.rect(cx0, cy0, cw, chh, R.sky[0]); pb.rect(cx0 + 1, cy0 + 1, cw - 2, chh - 2, R.sky[2]);
    pb.rect(cx0 + 1, cy0 + 1, cw - 2, 1, R.sky[4]); pb.rect(cx0 + 1, cy0 + 1, 1, chh - 2, R.sky[3]);
    pb.rect(cx0 + 1, cy0 + chh - 2, cw - 2, 1, R.sky[1]); pb.rect(cx0 + cw - 2, cy0 + 1, 1, chh - 2, R.sky[1]);
    p5(label, cx0 + 8, cy0 + 7, R.moon[3], R.sky[0]);
    [R.sky, R.grass, R.stone, R.cloak, R.fox, R.lamp].forEach((ramp, i) => {
      const n = ramp.length, sx = cx0 + 8 + i * 16, sy = cy0 + 21;
      const top = ramp === R.sky ? ramp[7] : ramp[n - 1], front = ramp === R.sky ? ramp[6] : ramp[Math.max(0, n - 3)], side = ramp === R.sky ? ramp[4] : ramp[Math.max(0, n - 4)];
      pb.rect(sx, sy, 14, 13, R.sky[0]);
      pb.poly([[sx + 1, sy + 4], [sx + 4, sy + 1], [sx + 14, sy + 1], [sx + 11, sy + 4]], top);
      pb.rect(sx + 1, sy + 4, 10, 8, front); pb.poly([[sx + 11, sy + 4], [sx + 14, sy + 1], [sx + 14, sy + 9], [sx + 11, sy + 12]], side);
      pb.rect(sx + 1, sy + 4, 10, 1, top);
    });
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
