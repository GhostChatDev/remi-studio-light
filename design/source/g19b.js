// ===== Isometric pixel diorama kit (this block is the same in s28.js, g19b.js, g13b.js, g24b.js) =====
// A tiny ray-cast renderer for a 2:1 isometric pixel world: boxes, wedges, cylinders and spheres are cast per pixel
// (exact depth buffer), lit by sun/moon through window holes (real shadow rays) and by lamps, then each pixel is
// snapped to its material's fixed hue-shifted ramp with ordered dithering only at the band edges. Sprites (people,
// animals, small props) are hand-placed pixel maps standing on billboards with depth. World: x runs to the screen
// right-down, y to the left-down, z up. Screen: sx = x - y, sy = (x + y) / 2 - z. A pixel's depth is the z of its hit point.
const DK = (() => {
  const hash = (a, b, c = 0) => { let h = Math.imul(a | 0, 374761393) ^ Math.imul(b | 0, 668265263) ^ Math.imul(c | 0, 1442695041); h = Math.imul(h ^ (h >>> 13), 1274126177); h ^= h >>> 16; return (h >>> 0) / 4294967296; };
  // hue-shifted ramp: darks lean to `dark` (navy/purple), lights lean to `light` (warm cream or cool white)
  function ramp(base, n = 6, dark = '#1c1830', light = '#fff0c8', dk = 0.72, lt = 0.62) {
    const out = [], mid = Math.floor(n / 2);
    for (let i = 0; i < n; i++) {
      if (i < mid) out.push(mix(base, dark, dk * (mid - i) / mid));
      else if (i === mid) out.push(base);
      else out.push(mix(base, light, lt * (i - mid) / (n - 1 - mid)));
    }
    return out;
  }
  const BY = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
  // smooth value noise 0..1 (for dust patches, stains, grass)
  function vnoise(x, y, s = 1) {
    x /= s; y /= s; const xi = Math.floor(x), yi = Math.floor(y), fx = x - xi, fy = y - yi, u = fx * fx * (3 - 2 * fx), v = fy * fy * (3 - 2 * fy);
    const a = hash(xi, yi, 91), b = hash(xi + 1, yi, 91), c = hash(xi, yi + 1, 91), d = hash(xi + 1, yi + 1, 91);
    return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v;
  }
  const fbm = (x, y, s) => (vnoise(x, y, s) * 0.6 + vnoise(x + 17, y - 9, s / 2.3) * 0.3 + vnoise(x - 5, y + 31, s / 5) * 0.1);

  // ---------- 5x7 pixel font for HUD words and the label card ----------
  const G5 = {
    A: '01110100011000111111100011000110001', B: '11110100011111010001100011000111110', C: '01111100001000010000100001000001111',
    D: '11110100011000110001100011000111110', E: '11111100001111010000100001000011111', F: '11111100001111010000100001000010000',
    G: '01111100001000010011100011000101111', H: '10001100011111110001100011000110001', I: '11111001000010000100001000010011111',
    J: '00111000010000100001100011000101110', K: '10001100101011011000101001001010001', L: '10000100001000010000100001000011111',
    M: '10001110111010110001100011000110001', N: '10001110011010110011100011000110001', O: '01110100011000110001100011000101110',
    P: '11110100011000111110100001000010000', Q: '01110100011000110001101011001001101', R: '11110100011000111110101001001010001',
    S: '01111100001000001110000010000111110', T: '11111001000010000100001000010000100', U: '10001100011000110001100011000101110',
    V: '10001100011000110001100010101000100', W: '10001100011000110101101011101110001', X: '10001100010101000100010101000110001',
    Y: '10001100010101000100001000010000100', Z: '11111000010001000100010001000011111',
    0: '01110100011001110101110011000101110', 1: '00100011000010000100001000010001110', 2: '01110100010000100010001000100011111',
    3: '11110000010000101110000010000111110', 4: '00010001100101010010111110001000010', 5: '11111100001111000001000011000101110',
    6: '00110010001000011110100011000101110', 7: '11111000010001000100010000100001000', 8: '01110100011000101110100011000101110',
    9: '01110100011000101111000010001001100', ':': '00000001000010000000001000010000000', '.': '00000000000000000000000000110001100',
    '-': '00000000000000011111000000000000000', '/': '00001000010001000100010001000010000', '+': '00000001000010011111001000010000000',
    '%': '11001110010001000100010001001110011', '!': '00100001000010000100001000000000100', "'": '00100001000100000000000000000000000',
    'x': '00000000001000101010001000101010001', '·': '00000000000000001100011000000000000', ' ': '00000000000000000000000000000000000',
    '?': '01110100010000100010001000000000100', ',': '00000000000000000000001100010001000', '<': '00010001000100010000010000010000010',
    '>': '01000001000001000001000100010001000', '=': '00000000001111100000111110000000000', '#': '01010010101111101010111110101001010',
  };
  function text5(pb, str, x, y, col, sh) {
    let cx = x;
    for (const ch0 of str) {
      const ch = G5[ch0] ? ch0 : ch0.toUpperCase(); const g = G5[ch] || G5[' '];
      for (let k = 0; k < 35; k++) if (g[k] === '1') { const i = k % 5, j = (k / 5) | 0; if (sh) { pb.px(cx + i + 1, y + j + 1, sh); } pb.px(cx + i, y + j, col); }
      cx += 6;
    }
    return cx;
  }
  // outlined text (1 px dark ring) - reads on anything
  function text5o(pb, str, x, y, col, ol) {
    for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1], [1, 1], [-1, 1], [1, -1], [-1, -1]]) text5(pb, str, x + dx, y + dy, ol);
    return text5(pb, str, x, y, col);
  }
  const text5W = s => s.length * 6 - 1;

  // ---------- the scene ----------
  function Scene(BW, BH, OX, OY) {
    const S = { BW, BH, OX, OY, prims: [], suns: [], lamps: [], sprites: [], blobs: [], points: [], posts: [], amb: { base: 0.2, top: 0.4, y: 0.2, x: 0.0 }, dw: 0.14, ao: [[0, 0, 1, [0.1, 40]], [-0.7, 0, 0.7, [0.05, 18]], [0, -0.7, 0.7, [0.05, 18]]] };
    let gid = 1;
    S.group = () => gid++;
    const add = p => { p.i = S.prims.length; if (p.g === undefined) p.g = gid++; if (p.cast === undefined) p.cast = true; if (p.vis === undefined) p.vis = true; S.prims.push(p); return p; };
    // axis aligned box. o: {g, cast, vis, clip:[nx,ny,nz,c] (keep n.P <= c), glass}
    S.box = (x, y, z, w, d, h, mat, o = {}) => add(Object.assign({ t: 0, x1: x, y1: y, z1: z, x2: x + w, y2: y + d, z2: z + h, mat }, o));
    // cylinder along 'z' (cx,cy = centre, z..z+len), 'x' (a = y centre, b = z centre, from c..c+len along x), 'y' (a = x centre, b = z centre)
    S.cyl = (axis, a, b, c, r, len, mat, o = {}) => {
      let p;
      if (axis === 'z') p = { t: 1, ax: 2, cx: a, cy: b, r, x1: a - r, y1: b - r, z1: c, x2: a + r, y2: b + r, z2: c + len };
      else if (axis === 'x') p = { t: 1, ax: 0, cy: a, cz: b, r, x1: c, y1: a - r, z1: b - r, x2: c + len, y2: a + r, z2: b + r };
      else p = { t: 1, ax: 1, cx: a, cz: b, r, x1: a - r, y1: c, z1: b - r, x2: a + r, y2: c + len, z2: b + r };
      p.mat = mat; return add(Object.assign(p, o));
    };
    S.sph = (cx, cy, cz, r, mat, o = {}) => add(Object.assign({ t: 2, cx, cy, cz, r, x1: cx - r, y1: cy - r, z1: cz - r, x2: cx + r, y2: cy + r, z2: cz + r, mat }, o));
    S.sun = (dx, dy, dz, k, o = {}) => { const l = Math.hypot(dx, dy, dz); S.suns.push(Object.assign({ d: [dx / l, dy / l, dz / l], k }, o)); };
    S.lamp = (x, y, z, r, k, o = {}) => S.lamps.push(Object.assign({ p: [x, y, z], r, k }, o));
    S.blob = (x, y, z, rx, ry, k = 0.2) => S.blobs.push({ x, y, z, rx, ry, k });
    S.proj = (x, y, z) => [x - y + OX, (x + y) / 2 - z + OY];

    // ---- ray / primitive interval. o + t*d. returns hit or not; sets RL, RH (interval) and RF (face of the upper end)
    let RL = 0, RH = 0, RF = 0;
    function slab(o, d, lo, hi, fpos, fneg) {
      if (Math.abs(d) < 1e-9) return (o >= lo && o <= hi);
      let a = (lo - o) / d, b = (hi - o) / d, fb = fpos;
      if (a > b) { const t = a; a = b; b = t; fb = fneg; }
      if (a > RL) RL = a;
      if (b < RH) { RH = b; RF = fb; }
      return RL <= RH;
    }
    function quad(A, B, C) { // A t^2 + B t + C <= 0 interval
      const disc = B * B - 4 * A * C; if (disc < 0) return false;
      const s = Math.sqrt(disc), t1 = (-B - s) / (2 * A), t2 = (-B + s) / (2 * A);
      if (t1 > RL) RL = t1;
      if (t2 < RH) { RH = t2; RF = 3; }
      return RL <= RH;
    }
    function ival(p, ox, oy, oz, dx, dy, dz) {
      RL = -1e9; RH = 1e9; RF = 0;
      if (p.t === 0) {
        if (!slab(ox, dx, p.x1, p.x2, 1, 5)) return false;
        if (!slab(oy, dy, p.y1, p.y2, 2, 6)) return false;
        if (!slab(oz, dz, p.z1, p.z2, 0, 7)) return false;
        if (p.clip) {
          const [nx, ny, nz, c] = p.clip, s = nx * dx + ny * dy + nz * dz, v0 = nx * ox + ny * oy + nz * oz;
          if (Math.abs(s) < 1e-9) { if (v0 > c) return false; }
          else if (s > 0) { const t = (c - v0) / s; if (t < RH) { RH = t; RF = 4; } }
          else { const t = (c - v0) / s; if (t > RL) RL = t; }
          if (p.clip2) {
            const [mx, my, mz, c2] = p.clip2, s2 = mx * dx + my * dy + mz * dz, w0 = mx * ox + my * oy + mz * oz;
            if (Math.abs(s2) < 1e-9) { if (w0 > c2) return false; }
            else if (s2 > 0) { const t = (c2 - w0) / s2; if (t < RH) { RH = t; RF = 8; } }
            else { const t = (c2 - w0) / s2; if (t > RL) RL = t; }
          }
          return RL <= RH;
        }
        return true;
      }
      if (p.t === 1) {
        if (p.ax === 2) {
          const a = ox - p.cx, b = oy - p.cy, A = dx * dx + dy * dy;
          if (A < 1e-9) { if (a * a + b * b > p.r * p.r) return false; }
          else if (!quad(A, 2 * (a * dx + b * dy), a * a + b * b - p.r * p.r)) return false;
          return slab(oz, dz, p.z1, p.z2, 0, 7);
        }
        if (p.ax === 0) {
          const a = oy - p.cy, b = oz - p.cz, A = dy * dy + dz * dz;
          if (A < 1e-9) { if (a * a + b * b > p.r * p.r) return false; }
          else if (!quad(A, 2 * (a * dy + b * dz), a * a + b * b - p.r * p.r)) return false;
          return slab(ox, dx, p.x1, p.x2, 1, 5);
        }
        const a = ox - p.cx, b = oz - p.cz, A = dx * dx + dz * dz;
        if (A < 1e-9) { if (a * a + b * b > p.r * p.r) return false; }
        else if (!quad(A, 2 * (a * dx + b * dz), a * a + b * b - p.r * p.r)) return false;
        return slab(oy, dy, p.y1, p.y2, 2, 6);
      }
      const a = ox - p.cx, b = oy - p.cy, c = oz - p.cz;
      return quad(dx * dx + dy * dy + dz * dz, 2 * (a * dx + b * dy + c * dz), a * a + b * b + c * c - p.r * p.r);
    }
    S.ival = ival;
    function normal(p, f, X, Y, Z, out) {
      if (f === 0) { out[0] = 0; out[1] = 0; out[2] = 1; return; }
      if (f === 1) { out[0] = 1; out[1] = 0; out[2] = 0; return; }
      if (f === 2) { out[0] = 0; out[1] = 1; out[2] = 0; return; }
      if (f === 4 || f === 8) { const c = f === 4 ? p.clip : p.clip2, l = Math.hypot(c[0], c[1], c[2]); out[0] = c[0] / l; out[1] = c[1] / l; out[2] = c[2] / l; return; }
      if (p.t === 1) {
        if (p.ax === 2) { out[0] = (X - p.cx) / p.r; out[1] = (Y - p.cy) / p.r; out[2] = 0; }
        else if (p.ax === 0) { out[0] = 0; out[1] = (Y - p.cy) / p.r; out[2] = (Z - p.cz) / p.r; }
        else { out[0] = (X - p.cx) / p.r; out[1] = 0; out[2] = (Z - p.cz) / p.r; }
        return;
      }
      out[0] = (X - p.cx) / p.r; out[1] = (Y - p.cy) / p.r; out[2] = (Z - p.cz) / p.r;
    }
    // uniform grid over the casters (16-unit cells) walked with a 3D DDA; a stamp array avoids testing a primitive twice
    function buildGrid(list) {
      const C = 16; let x1 = 1e9, y1 = 1e9, z1 = 1e9, x2 = -1e9, y2 = -1e9, z2 = -1e9;
      for (const p of list) { x1 = Math.min(x1, p.x1); y1 = Math.min(y1, p.y1); z1 = Math.min(z1, p.z1); x2 = Math.max(x2, p.x2); y2 = Math.max(y2, p.y2); z2 = Math.max(z2, p.z2); }
      x1 -= 1; y1 -= 1; z1 -= 1; const nx = Math.ceil((x2 - x1) / C) + 1, ny = Math.ceil((y2 - y1) / C) + 1, nz = Math.ceil((z2 - z1) / C) + 1;
      const cells = new Array(nx * ny * nz);
      for (const p of list) {
        const a0 = Math.floor((p.x1 - x1) / C), a1 = Math.floor((p.x2 - x1) / C), b0 = Math.floor((p.y1 - y1) / C), b1 = Math.floor((p.y2 - y1) / C), c0 = Math.floor((p.z1 - z1) / C), c1 = Math.floor((p.z2 - z1) / C);
        for (let c = c0; c <= c1; c++) for (let b = b0; b <= b1; b++) for (let a = a0; a <= a1; a++) { const k = (c * ny + b) * nx + a; (cells[k] || (cells[k] = [])).push(p); }
      }
      return { C, x1, y1, z1, nx, ny, nz, cells, stamp: new Int32Array(S.prims.length), sid: 0 };
    }
    function occluded(G, X, Y, Z, dx, dy, dz, tmax, self) {
      if (Array.isArray(G)) { for (const p of G) { if (p === self && p.t !== 0) continue; if (ival(p, X, Y, Z, dx, dy, dz) && RH > 0.05 && RL < tmax) return true; } return false; }
      const C = G.C, sid = ++G.sid;
      let gx = (X - G.x1) / C, gy = (Y - G.y1) / C, gz = (Z - G.z1) / C;
      let ix = Math.floor(gx), iy = Math.floor(gy), iz = Math.floor(gz);
      if (ix < 0 || iy < 0 || iz < 0 || ix >= G.nx || iy >= G.ny || iz >= G.nz) return false;
      const sx = dx > 0 ? 1 : -1, sy = dy > 0 ? 1 : -1, sz = dz > 0 ? 1 : -1;
      const tdx = Math.abs(C / (dx || 1e-9)), tdy = Math.abs(C / (dy || 1e-9)), tdz = Math.abs(C / (dz || 1e-9));
      let tx = dx > 0 ? (ix + 1 - gx) * tdx : (gx - ix) * tdx, ty = dy > 0 ? (iy + 1 - gy) * tdy : (gy - iy) * tdy, tz = dz > 0 ? (iz + 1 - gz) * tdz : (gz - iz) * tdz;
      if (!dx) tx = 1e9; if (!dy) ty = 1e9; if (!dz) tz = 1e9;
      let tcur = 0;
      for (let guard = 0; guard < 200; guard++) {
        const cell = G.cells[(iz * G.ny + iy) * G.nx + ix];
        if (cell) for (let k = 0; k < cell.length; k++) {
          const p = cell[k]; if (G.stamp[p.i] === sid) continue; G.stamp[p.i] = sid;
          if (p === self && p.t !== 0) continue;
          if (ival(p, X, Y, Z, dx, dy, dz) && RH > 0.05 && RL < tmax) return true;
        }
        if (tx < ty && tx < tz) { ix += sx; tcur = tx; tx += tdx; } else if (ty < tz) { iy += sy; tcur = ty; ty += tdy; } else { iz += sz; tcur = tz; tz += tdz; }
        if (tcur > tmax || ix < 0 || iy < 0 || iz < 0 || ix >= G.nx || iy >= G.ny || iz >= G.nz) return false;
      }
      return false;
    }
    S.occluded = (...a) => occluded(...a);

    // ---- render ----
    S.render = (pb, bg) => {
      const N = BW * BH, zb = new Float32Array(N).fill(-1e9), id = new Int32Array(N).fill(-1), fc = new Uint8Array(N);
      S.zb = zb; S.id = id; S.fc = fc;
      const prims = S.prims;
      // 1. cast primary rays per primitive over its screen box
      for (const p of prims) {
        if (!p.vis) continue;
        let minx = 1e9, maxx = -1e9, miny = 1e9, maxy = -1e9;
        for (const X of [p.x1, p.x2]) for (const Y of [p.y1, p.y2]) for (const Z of [p.z1, p.z2]) { const sx = X - Y + OX, sy = (X + Y) / 2 - Z + OY; if (sx < minx) minx = sx; if (sx > maxx) maxx = sx; if (sy < miny) miny = sy; if (sy > maxy) maxy = sy; }
        const x0i = Math.max(0, Math.floor(minx) - 1), x1i = Math.min(BW - 1, Math.ceil(maxx) + 1), y0i = Math.max(0, Math.floor(miny) - 1), y1i = Math.min(BH - 1, Math.ceil(maxy) + 1);
        for (let py = y0i; py <= y1i; py++) {
          const sy = py + 0.5 - OY;
          for (let px = x0i; px <= x1i; px++) {
            if (p.glass && ((px + py) & 1)) continue;
            const sx = px + 0.5 - OX, bx = sy + sx / 2, by = sy - sx / 2;
            if (!ival(p, bx, by, 0, 1, 1, 1)) continue;
            const t = RH, i = py * BW + px;
            if (t > zb[i]) { zb[i] = t; id[i] = p.i; fc[i] = RF; }
          }
        }
      }
      // 2. light and colour
      const casters = buildGrid(prims.filter(p => p.cast)), aoCast = buildGrid(prims.filter(p => p.cast && p.vis && !p.noAO));
      S.casters = casters;
      const tintCache = new Map(), tinted = (m, R, tint, k) => { const key = m.i0 + '|' + tint + '|' + k + '|' + R.length + R[0]; let r = tintCache.get(key); if (!r) { r = R.map(c => mix(c, tint, k)); tintCache.set(key, r); } return r; };
      prims.forEach((p, j) => { if (p.mat.i0 === undefined) p.mat.i0 = j; });
      for (const L of S.lamps) if (L.shadow) { const [lx, ly, lz] = L.p; L.cs = prims.filter(p => p.cast).filter(p => p.x2 > lx - L.r && p.x1 < lx + L.r && p.y2 > ly - L.r && p.y1 < ly + L.r && p.z2 > lz - L.r && p.z1 < lz + L.r); }
      const nrm = [0, 0, 1], A = S.amb, out = pb.d;
      const tone = new Float32Array(N), kidx = new Int16Array(N).fill(-1);
      S.tone = tone; S.kidx = kidx;
      for (let py = 0; py < BH; py++) for (let px = 0; px < BW; px++) {
        const i = py * BW + px, pi = id[i];
        if (pi < 0) { out[i] = bg ? c32(bg(px, py)) : 0; continue; }
        const p = prims[pi], m = p.mat, f = fc[i], t = zb[i];
        const sx = px + 0.5 - OX, sy = py + 0.5 - OY, X = sy + sx / 2 + t, Y = sy - sx / 2 + t, Z = t;
        normal(p, f, X, Y, Z, nrm);
        const info = { p, m, f, X, Y, Z, n: nrm, px, py, lx: X - p.x1, ly: Y - p.y1, lz: Z - p.z1, h: hash(px, py, pi) };
        let tx = m.tex ? m.tex(info) : 0, R = m.ramp, fixed = null, emitT = null;
        if (tx && typeof tx === 'object') { if (tx.c) fixed = tx.c; if (tx.ramp) R = tx.ramp; if (tx.e !== undefined) emitT = tx.e; tx = tx.t || 0; }
        if (fixed) { out[i] = c32(fixed); kidx[i] = -2; continue; }
        let L, lampL = 0, sunL = 0;
        if (m.emit || emitT !== null) L = (emitT !== null ? emitT : m.emit) + tx;
        else {
          L = A.base + A.top * Math.max(0, nrm[2]) + A.y * Math.max(0, nrm[1]) + A.x * Math.max(0, nrm[0]) - 0.1 * Math.max(0, -nrm[2]);
          if (m.amb) L += m.amb;
          const ox = X + nrm[0] * 0.35, oy = Y + nrm[1] * 0.35, oz = Z + nrm[2] * 0.35;
          let best = 0, bestL = null;
          if (S.ao && !m.noAO) { for (const [ax, ay, az, k] of S.ao) { if (ax * nrm[0] + ay * nrm[1] + az * nrm[2] < -0.1) continue; if (occluded(aoCast, ox, oy, oz, ax, ay, az, k[1], p)) L -= k[0]; } }
          for (const s of S.suns) {
            const ld = -(nrm[0] * s.d[0] + nrm[1] * s.d[1] + nrm[2] * s.d[2]);
            if (ld <= 0.02) continue;
            if (s.zone && !s.zone(X, Y, Z)) continue;
            if (!occluded(casters, ox, oy, oz, -s.d[0], -s.d[1], -s.d[2], 1e4, p)) { const c = s.k * (0.35 + 0.65 * ld); sunL += c; if (c > best) { best = c; bestL = s; } }
          }
          for (const lp of S.lamps) {
            const vx = lp.p[0] - X, vy = lp.p[1] - Y, vz = lp.p[2] - Z, dd = Math.hypot(vx, vy, vz);
            if (dd >= lp.r) continue;
            let fall = 1 - dd / lp.r; fall = fall * fall * (lp.soft ? 1 : (3 - 2 * fall));
            const lam = (nrm[0] * vx + nrm[1] * vy + nrm[2] * vz) / (dd + 1e-6);
            if (lam < -0.2) continue;
            if (lp.cone) { const c = lp.cone; const dot = (-vx * c[0] - vy * c[1] - vz * c[2]) / (dd + 1e-6); if (dot < c[3]) continue; fall *= Math.min(1, (dot - c[3]) / 0.08); }
            if (lp.shadow && occluded(lp.cs, ox, oy, oz, vx, vy, vz, 1, p)) continue;
            const c = lp.k * fall * (0.45 + 0.55 * Math.max(0, lam)); lampL += c; if (c > best) { best = c; bestL = lp; }
          }
          L += sunL + lampL;
          for (const b of S.blobs) { if (f !== 0 || Math.abs(Z - b.z) > 1.5) continue; const q = ((X - b.x) / b.rx) ** 2 + ((Y - b.y) / b.ry) ** 2; if (q < 1) L -= b.k * (q < 0.55 ? 1 : 0.6); }
          if (m.warm && lampL > sunL && lampL > 0.12) R = m.warm;
          if (m.cool && sunL > lampL && sunL > 0.12) R = m.cool;
          if (bestL && bestL.tint && best > (bestL.tmin || 0.1) && !m.noTint) R = tinted(m, R, bestL.tint, bestL.tk || 0.3);
        }
        L += tx;
        tone[i] = L;
        const n1 = R.length - 1, fv = Math.max(0, Math.min(n1, L * n1 * (m.gain || 1) + (m.off || 0)));
        let k = Math.floor(fv); const fr = fv - k, w = m.dw !== undefined ? m.dw : S.dw;
        if (k < n1) { if (fr > 0.5 + w) k++; else if (fr > 0.5 - w && BY(px, py) < (fr - 0.5 + w) / (2 * w)) k++; }
        kidx[i] = k; S._R = R;
        out[i] = c32(R[k]);
        if (R !== m.ramp) S.rampOf = S.rampOf || new Map(), S.rampOf.set(i, R);
      }
      // 3. outlines, contact lines and lit top edges
      const olOut = c32(S.ol || '#120e1e'), src = new Uint32Array(out);
      for (let py = 0; py < BH; py++) for (let px = 0; px < BW; px++) {
        const i = py * BW + px, pi = id[i]; if (pi < 0) continue;
        const p = prims[pi], m = p.mat; if (m.noOl) continue;
        const t = zb[i];
        let edge = 0, contact = false;
        for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
          const nx = px + dx, ny = py + dy;
          if (nx < 0 || ny < 0 || nx >= BW || ny >= BH) continue;
          const j = ny * BW + nx, q = id[j];
          if (q < 0) { edge = 2; break; }
          const pq = prims[q];
          if (pq.g !== p.g && zb[j] < t - (m.olT || 2.2)) { edge = Math.max(edge, 1); }
        }
        if (edge === 2) { out[i] = m.olVoid ? c32(m.olVoid) : olOut; continue; }
        if (edge === 1) { out[i] = c32(m.ol || m.ramp[0]); continue; }
        // contact: floor/top pixel right under another group's side face that stands on it
        if (fc[i] === 0 && py > 0) {
          const j = i - BW, q = id[j];
          if (q >= 0 && prims[q].g !== p.g && fc[j] !== 0 && Math.abs(zb[j] - t) < 2.5 && !prims[q].mat.noContact) contact = true;
        }
        if (contact && !m.emit) { const R = (S.rampOf && S.rampOf.get(i)) || m.ramp; out[i] = c32(R[Math.max(0, kidx[i] - 2)]); continue; }
        // lit edge on top faces whose lower neighbour is a side of the same primitive
        if (fc[i] === 0 && py + 1 < BH && !m.noBevel) {
          const j = i + BW;
          if (id[j] === pi && fc[j] !== 0 && kidx[i] >= 0) { const R = (S.rampOf && S.rampOf.get(i)) || m.ramp; out[i] = c32(R[Math.min(R.length - 1, kidx[i] + 1)]); }
        }
      }
      // 4. post effects (zones), then sprites and points with depth
      for (const fn of S.posts) fn(pb, S);
      for (const s of S.sprites) drawSprite(pb, s);
      for (const q of S.points) { const [sx, sy] = S.proj(q.x, q.y, q.z), px = Math.floor(sx), py = Math.floor(sy); if (px < 0 || py < 0 || px >= BW || py >= BH) continue; const i = py * BW + px; if (q.z + (q.bias || 0) >= zb[i] - 0.8) { pb.d[i] = c32(q.c); } }
    };
    // pixel at world point -> screen pixel and info
    S.at = (x, y, z) => { const [sx, sy] = S.proj(x, y, z); return [Math.floor(sx), Math.floor(sy)]; };
    // sprite: PB with transparent background; (ax, ay) = foot pixel inside the sprite; stands at world (x,y,z).
    // depth of a sprite pixel = z + height above the foot + bias (billboard facing the camera)
    S.sprite = (spr, x, y, z, ax, ay, o = {}) => { S.sprites.push(Object.assign({ spr, x, y, z, ax, ay, bias: 3 }, o)); };
    function drawSprite(pb, s) {
      const [sx, sy] = S.proj(s.x, s.y, s.z), ox = Math.round(sx) - s.ax, oy = Math.round(sy) - s.ay, zb = S.zb;
      for (let j = 0; j < s.spr.h; j++) for (let i = 0; i < s.spr.w; i++) {
        const v = s.spr.d[j * s.spr.w + i]; if (!v) continue;
        const X = ox + i, Y = oy + j; if (X < 0 || Y < 0 || X >= BW || Y >= BH) continue;
        const k = Y * BW + X, depth = s.z + (s.ay - j) + s.bias;
        if (s.flat ? true : depth >= zb[k] - 0.5) { pb.d[k] = v; if (!s.flat) zb[k] = Math.max(zb[k], depth); }
      }
    }
    // 3D line (laser, cable, rope) with depth test
    S.line3 = (a, b, col, o = {}) => {
      const n = Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1], b[2] - a[2]) * 1.6) + 1;
      for (let k = 0; k <= n; k++) { const t = k / n; let z = a[2] + (b[2] - a[2]) * t; if (o.sag) z -= Math.sin(t * Math.PI) * o.sag; S.points.push({ x: a[0] + (b[0] - a[0]) * t, y: a[1] + (b[1] - a[1]) * t, z, c: col, bias: o.bias || 0.6 }); }
    };
    S.pt = (x, y, z, c, bias = 0.6) => S.points.push({ x, y, z, c, bias });
    // helpers: stairs (rising toward -x or -y), railing posts and rails
    S.stairs = (x, y, z, axis, n, run, rise, width, mat, o = {}) => {
      const g = o.g || S.group();
      for (let k = 0; k < n; k++) {
        if (axis === '-x') S.box(x - (k + 1) * run, y, z, run, width, (n - k) * rise, mat, { g });
        else if (axis === '+x') S.box(x + k * run, y, z, run, width, (k + 1) * rise, mat, { g });
        else if (axis === '-y') S.box(x, y - (k + 1) * run, z, width, run, (n - k) * rise, mat, { g });
        else S.box(x, y + k * run, z, width, run, (k + 1) * rise, mat, { g });
      }
    };
    S.rail = (x1, y1, x2, y2, z, h, mat, o = {}) => {
      const g = o.g || S.group(), len = Math.hypot(x2 - x1, y2 - y1), n = Math.max(1, Math.round(len / (o.step || 16))), th = o.th || 1.5;
      for (let k = 0; k <= n; k++) { const x = x1 + (x2 - x1) * k / n, y = y1 + (y2 - y1) * k / n; S.box(x - th / 2, y - th / 2, z, th, th, h, mat, { g, cast: o.cast !== false }); }
      const minx = Math.min(x1, x2), miny = Math.min(y1, y2);
      S.box(minx - th / 2, miny - th / 2, z + h - th, Math.abs(x2 - x1) + th, Math.abs(y2 - y1) + th, th, mat, { g, cast: o.cast !== false });
      if (o.mid) S.box(minx - th / 4, miny - th / 4, z + h / 2 - th / 2, Math.abs(x2 - x1) + th / 2, Math.abs(y2 - y1) + th / 2, th / 2 + 0.5, mat, { g, cast: false });
    };
    return S;
  }

  // ---------- characters: small pixel people drawn from parts ----------
  // o: { skin, hair, top, top2, legs, shoe, pose, flip, back, hat, hatC, hairStyle, prop, eye }
  // poses: stand, walk, crouch, sit, lift, carry, cook, point, type, sneak, rope, wave, bend
  function person(o) {
    const s = new PB(26, 32), cx = 12, base = 29;
    const sk = o.skin || ['#f2c19a', '#c88a68'], hr = o.hair || ['#5a3424', '#3a2018'], tp = o.top || ['#3e78b0', '#2a5486'];
    const lg = o.legs || ['#3a3a5a', '#262640'], sh = o.shoe || '#2a1c1c', pose = o.pose || 'stand';
    const R = (x, y, w, h, c) => s.rect(cx + x, base + y, w, h, c);
    let headY = -20, legH = 7, torsoY = -13;
    if (pose === 'crouch') { headY = -15; torsoY = -9; legH = 3; }
    if (pose === 'sit' || pose === 'type') { headY = -17; torsoY = -10; legH = 0; }
    if (pose === 'sneak') { headY = -17; torsoY = -11; legH = 5; }
    if (pose === 'bend') { headY = -16; torsoY = -11; }
    // legs
    if (pose === 'walk' || pose === 'sneak') {
      R(-3, -legH, 2, legH, lg[1]); R(-4, -1, 3, 1, sh); R(1, -legH, 2, legH - 1, lg[0]); R(2, -legH + 2, 2, legH - 3, lg[0]); R(2, -1, 3, 1, sh);
    } else if (pose === 'crouch') {
      R(-3, -3, 3, 2, lg[1]); R(-3, -1, 3, 1, sh); R(0, -4, 4, 2, lg[0]); R(2, -2, 2, 1, lg[0]); R(2, -1, 3, 1, sh);
    } else if (pose === 'sit' || pose === 'type') {
      R(-2, -1, 6, 2, lg[0]); R(-2, 0, 6, 1, lg[1]); R(3, 1, 2, 3, lg[0]); R(3, 4, 3, 1, sh);
    } else if (pose === 'rope') {
      R(-2, -legH, 2, legH - 1, lg[1]); R(1, -legH, 2, legH - 2, lg[0]); R(-3, -2, 3, 1, sh); R(1, -3, 3, 1, sh);
    } else {
      R(-3, -legH, 2, legH, lg[1]); R(1, -legH, 2, legH, lg[0]); R(-3, -1, 3, 1, sh); R(1, -1, 3, 1, sh);
    }
    // torso (light from the top-left: left column lighter, right darker)
    const tb = torsoY;
    R(-3, tb, 6, 7, tp[0]); R(2, tb, 1, 7, tp[1]); R(-3, tb + 6, 6, 1, tp[1]);
    if (o.top2) { R(-1, tb, 2, 7, o.top2); }
    if (o.belt) R(-3, tb + 5, 6, 1, o.belt);
    if (o.apron) { R(-2, tb + 2, 4, 6, o.apron); R(-1, tb, 2, 2, o.apron); }
    if (o.pack) { R(o.back ? -2 : -5, tb + 1, 3, 5, o.pack); }
    // arms
    const arm = (side, kind) => { // side -1 back arm, +1 front arm
      const x = side < 0 ? -5 : 3, c = side < 0 ? tp[1] : tp[0];
      if (kind === 'down') { R(x, tb + 1, 2, 5, c); R(x, tb + 6, 2, 1, sk[0]); }
      else if (kind === 'up') { R(x, tb - 6, 2, 7, c); R(x, tb - 7, 2, 1, sk[0]); }
      else if (kind === 'fwd') { R(x, tb + 2, 2, 2, c); R(x + 2, tb + 2, 3, 2, c); R(x + 5, tb + 2, 1, 2, sk[0]); }
      else if (kind === 'fwdlow') { R(x, tb + 2, 2, 3, c); R(x + 2, tb + 4, 3, 2, c); R(x + 5, tb + 4, 1, 2, sk[0]); }
      else if (kind === 'swingA') { R(x - 1, tb + 1, 2, 5, c); R(x - 2, tb + 5, 2, 1, sk[0]); }
      else if (kind === 'swingB') { R(x + 1, tb + 1, 2, 4, c); R(x + 2, tb + 5, 2, 1, sk[0]); }
    };
    let A = ['down', 'down'];
    if (pose === 'walk') A = ['swingB', 'swingA'];
    if (pose === 'lift' || pose === 'carry' || pose === 'rope') A = ['up', 'up'];
    if (pose === 'cook' || pose === 'type' || pose === 'crouch') A = ['fwd', 'fwd'];
    if (pose === 'point') A = ['down', 'up'];
    if (pose === 'wave') A = ['down', 'up'];
    if (pose === 'sneak') A = ['fwdlow', 'swingA'];
    if (pose === 'bend') A = ['fwdlow', 'fwdlow'];
    if (pose === 'sit') A = ['down', 'fwd'];
    if (o.arms) A = o.arms;
    arm(-1, A[0]);
    // head
    const hy = headY;
    R(-3, hy, 7, 7, sk[0]); R(3, hy + 1, 1, 6, sk[1]); R(-3, hy + 6, 7, 1, sk[1]);
    if (o.back) { R(-3, hy, 7, 6, hr[0]); R(-3, hy, 7, 1, hr[1]); R(3, hy, 1, 6, hr[1]); if (o.hairStyle === 'long') R(-3, hy + 6, 7, 3, hr[0]); }
    else {
      R(-3, hy, 7, 2, hr[0]); R(-3, hy, 3, 5, hr[0]); R(-4, hy + 1, 1, 4, hr[0]); R(-3, hy - 1, 6, 1, hr[1]);
      if (o.hairStyle === 'long') { R(-4, hy + 1, 3, 8, hr[0]); }
      if (o.hairStyle === 'bun') { R(-5, hy - 1, 3, 3, hr[0]); }
      if (o.hairStyle === 'spike') { R(-2, hy - 2, 1, 1, hr[0]); R(0, hy - 2, 1, 1, hr[0]); R(2, hy - 2, 1, 1, hr[0]); }
      s.px(cx + 1, base + hy + 3, o.eye || '#1a1420'); s.px(cx + 3, base + hy + 3, o.eye || '#1a1420');
      s.px(cx + 1, base + hy + 2, hr[0]);
      if (o.blush) s.px(cx + 2, base + hy + 5, o.blush);
      if (o.beard) { R(0, hy + 5, 4, 2, hr[0]); }
      if (o.goggles) { R(-2, hy + 2, 6, 2, o.goggles); s.px(cx + 1, base + hy + 2, '#bfe8ff'); s.px(cx + 3, base + hy + 2, '#bfe8ff'); }
      if (o.mask) { R(-2, hy + 2, 6, 5, o.mask); R(0, hy + 3, 4, 1, '#7ad8ff'); }
    }
    if (o.hat) { R(-4, hy - 1, 8, 2, o.hat); if (o.hatStyle === 'cap') R(1, hy + 1, 5, 1, o.hat); if (o.hatStyle === 'hood') { R(-4, hy - 1, 2, 8, o.hat); R(-4, hy - 2, 7, 1, o.hat); R(4, hy, 1, 3, o.hat); } if (o.hatStyle === 'tall') R(-3, hy - 5, 6, 4, o.hat); if (o.hatStyle === 'straw') { R(-6, hy, 12, 1, o.hat); R(-3, hy - 2, 6, 2, o.hat); } }
    if (o.scarf) { R(-3, tb, 6, 1, o.scarf); R(-5, tb + 1, 2, 2, o.scarf); }
    arm(1, A[1]);
    if (o.prop) o.prop(s, cx, base, tb, hy);
    let out = s.outline(v => { const r = v & 255, g = (v >> 8) & 255, b = (v >> 16) & 255; return hexOf(r * 0.28 + 8, g * 0.24 + 6, b * 0.3 + 16); }, false);
    if (o.flip) { const f = new PB(out.w, out.h); for (let j = 0; j < out.h; j++) for (let i = 0; i < out.w; i++) f.d[j * out.w + (out.w - 1 - i)] = out.d[j * out.w + i]; out = f; }
    return { spr: out, ax: o.flip ? out.w - 1 - cx : cx, ay: base };
  }
  // tiny pixel map sprite from strings and a key: '.' = empty
  function pmap(rows, key, outline) {
    const h = rows.length, w = Math.max(...rows.map(r => r.length)); const s = new PB(w + 2, h + 2);
    rows.forEach((r, j) => { for (let i = 0; i < r.length; i++) { const c = key[r[i]]; if (c) s.px(i + 1, j + 1, c); } });
    return outline ? s.outline(outline) : s;
  }
  function flipPB(p) { const f = new PB(p.w, p.h); for (let j = 0; j < p.h; j++) for (let i = 0; i < p.w; i++) f.d[j * p.w + (p.w - 1 - i)] = p.d[j * p.w + i]; return f; }
  // bevelled pixel HUD panel
  function panel(pb, x, y, w, h, C) {
    pb.rect(x, y, w, h, C.ol); pb.rect(x + 1, y + 1, w - 2, h - 2, C.rim); pb.rect(x + 2, y + 2, w - 4, h - 4, C.bg);
    pb.rect(x + 2, y + 2, w - 4, 1, C.hi); pb.rect(x + 2, y + h - 3, w - 4, 1, C.lo);
    pb.px(x + 1, y + 1, C.ol); pb.px(x + w - 2, y + 1, C.ol); pb.px(x + 1, y + h - 2, C.ol); pb.px(x + w - 2, y + h - 2, C.ol);
  }
  // keep the picture on a limited palette: the n most used colours (skipping near-duplicates) and snap the rest to them
  function limit(pb, n) {
    const cnt = new Map(); for (const v of pb.d) if (v) cnt.set(v, (cnt.get(v) || 0) + 1);
    const all = [...cnt.entries()].sort((a, b) => b[1] - a[1]).map(e => e[0]);
    const rgb = v => [v & 255, (v >> 8) & 255, (v >> 16) & 255], d2 = (a, b) => 2 * (a[0] - b[0]) ** 2 + 4 * (a[1] - b[1]) ** 2 + 3 * (a[2] - b[2]) ** 2;
    const keep = [];
    for (const v of all) { if (keep.length >= n) break; const c = rgb(v); if (keep.every(q => d2(q[1], c) > 160)) keep.push([v, c]); }
    // rare but vivid accents (emissive screens, lasers, sparks) survive: any colour far from everything kept is added
    for (const v of all) { const c = rgb(v); if (keep.every(q => d2(q[1], c) > 5000)) keep.push([v, c]); }
    const map = new Map();
    for (const v of all) { const c = rgb(v); let best = 1e12, bv = v; for (const [kv, kc] of keep) { const d = d2(kc, c); if (d < best) { best = d; bv = kv; } } map.set(v, bv); }
    for (let i = 0; i < pb.d.length; i++) if (pb.d[i]) pb.d[i] = map.get(pb.d[i]);
    return keep.length;
  }
  return { limit, hash, vnoise, fbm, ramp, Scene, person, pmap, flipPB, panel, text5, text5o, text5W, BY };
})();
// 19b Stealth as an isometric pixel diorama. 640x360 base, 3x nearest. Night heist in an invented museum
// ("Halloway Hall of Wonders"): a two-floor cutaway with a balcony gallery, cut roof girders and a skylight. A thief
// rappels from a girder toward the Dawn Opal case inside a red laser grid; two guards sweep yellow vision cones,
// a camera watches the door, a night guard dozes at the CCTV desk. Cool moonlight through the skylight, warm sconces.
GENRES['19b'] = {
  draw(ctx) {
    const BW = 640, BH = 360, S = DK.Scene(BW, BH, 260, 134), pb = new PB(BW, BH), r = RNG(1919);
    const { ramp, hash, fbm, vnoise } = DK;
    const NV = '#0c0e24', MOONC = '#d8e8ff';
    const R6 = (c, d = NV, l = MOONC, dk = 0.78, lt = 0.6) => ramp(c, 6, d, l, dk, lt);
    S.amb = { base: 0.06, top: 0.3, y: 0.2, x: 0 };
    S.ao = [[0, 0, 1, [0.08, 40]], [-0.7, 0, 0.7, [0.04, 18]], [0, -0.7, 0.7, [0.04, 18]]];
    S.ol = '#07081a';
    const M = {};
    M.marble = { ramp: R6('#a8a4bc'), tex: i => { if (i.f !== 0) return 0; const c = (Math.floor(i.X / 12) + Math.floor(i.Y / 12)) & 1, vein = Math.abs(fbm(i.X, i.Y, 9) - 0.5) < 0.03 ? 0.1 : 0; return c ? { ramp: M.marbleD.ramp, t: vein } : vein + (i.X % 12 < 0.7 || i.Y % 12 < 0.7 ? -0.1 : 0); } };
    M.marbleD = { ramp: R6('#56546e') };
    M.parquet = { ramp: R6('#8a5a3a'), tex: i => { if (i.f !== 0) return 0; const a = Math.floor(i.X / 6), b = Math.floor(i.Y / 6), h = (a + b) & 1; const u = h ? i.X % 6 : i.Y % 6; return (u < 0.7 ? -0.15 : 0) + (hash(a, b, 3) - 0.5) * 0.1; } };
    M.cut = { ramp: R6('#5a4a5a', '#08081a', '#c8b8c8'), tex: i => { if (i.f === 0) return 0; const d = -i.Z; if (d < 3) return 0.3; const u = i.f === 1 ? i.Y : i.X; if (d > 7 && d < 11 && u % 40 > 14 && u % 40 < 22) return -0.3; return (hash(u >> 2, d >> 1, 9) - 0.5) * 0.12; } };
    M.wall = { ramp: R6('#5a3a5e', '#0a0a1e', '#e0c8f0'), tex: i => {
      if (i.f === 0) return 0.1;
      const u = i.f === 1 ? i.Y : i.X, v = i.Z % 54;
      if (v < 13) return { ramp: M.wood.ramp, t: (u % 18 < 0.8 || v > 12 || v < 1) ? -0.15 : (v > 3 && v < 10 && (u % 18 < 2.4 || u % 18 > 15.6)) ? 0.08 : 0 };
      if (v > 50) return { ramp: M.cream.ramp, t: v > 52 ? 0.05 : -0.12 };
      return ((Math.floor(u / 4) + Math.floor(v / 4)) % 4 === 0 ? 0.06 : 0) + (u % 4 < 0.7 && v % 8 < 4 ? 0.04 : 0);
    } };
    M.wood = { ramp: R6('#7a4a32') };
    M.cream = { ramp: R6('#d8ccb4') };
    M.gold = { ramp: R6('#d8a040', '#1a1028', '#fff4c0'), dw: 0.2 };
    M.steel = { ramp: R6('#7a8498', '#0a0a1a', '#ffffff'), dw: 0.2 };
    M.girder = { ramp: R6('#5a5e78', '#08081a', '#c8d0e8'), tex: i => (i.f !== 0 && (i.f === 1 ? i.Y : i.X) % 8 < 1) ? -0.15 : 0 };
    M.dark = { ramp: R6('#2e3044', '#06060e', '#9aa4c0') };
    M.glass = { ramp: ['#141e44', '#22346a', '#3a5a9a', '#7a9ad8', '#d8e8ff'], emit: 0.3, tex: i => (hash(i.lx * 2 | 0, i.lz * 2 | 0, 5) > 0.97 ? 0.7 : 0) + (((i.lx + i.ly) * 0.5 - i.lz) % 11 < 2 ? 0.25 : 0) + i.lz * 0.006 };
    M.railGlass = { ramp: ['#a8c8f0', '#d8ecff', '#ffffff'], emit: 0.4, tex: i => ((i.lx + i.ly) * 0.5 - i.lz) % 11 < 2 ? 0.4 : 0 };
    M.case = { ramp: ['#283a5a', '#4a6a9a', '#9ac0e8', '#e0f0ff'], emit: 0.38, noOl: true, tex: i => (i.lz > i.p.z2 - i.p.z1 - 1 || ((i.f === 2 || i.f === 1) && ((i.f === 1 ? i.ly : i.lx) < 1 || (i.f === 1 ? i.p.y2 - i.p.y1 - i.ly : i.p.x2 - i.p.x1 - i.lx) < 1))) ? 0.45 : ((i.lx - i.lz) % 7 < 1.2 ? 0.3 : 0) };
    M.velvet = { ramp: R6('#a8283a', '#1a0818', '#ffb0b0') };
    M.stone = { ramp: R6('#8a8478', '#0e0e1c', '#f0ecdc'), tex: i => (hash(i.X | 0, i.Z | 0, 4) - 0.5) * 0.1 };
    M.painting = (seed) => ({ ramp: R6('#3a5a4a'), tex: i => { const u = i.f === 2 ? i.lx : i.ly, v = i.lz, W = i.f === 2 ? i.p.x2 - i.p.x1 : i.p.y2 - i.p.y1, Hh = i.p.z2 - i.p.z1; if (u < 1.6 || v < 1.6 || u > W - 1.6 || v > Hh - 1.6) return { ramp: M.gold.ramp, t: (u < 0.8 || v > Hh - 0.8) ? 0.15 : -0.05 }; const hz = Hh * 0.45 + Math.sin(u * 0.5 + seed) * 2 + vnoise(u, seed, 3) * 3; if (v > hz) return { ramp: seed % 2 ? M.sky.ramp : M.dusk.ramp, t: (v - hz) * 0.02 }; return { ramp: seed % 3 ? M.olive.ramp : M.velvet.ramp, t: (vnoise(u, v, 2) - 0.5) * 0.3 }; } });
    M.sky = { ramp: R6('#4a6aa0') }; M.dusk = { ramp: R6('#c87a5a') }; M.olive = { ramp: R6('#5a7a44') };
    M.bench = { ramp: R6('#6a3a2e') };
    M.duct = { ramp: R6('#8a92a6', '#0a0a1a', '#ffffff'), tex: i => (i.f !== 0 ? ((i.f === 1 ? i.Y : i.X) % 12 < 1 ? -0.16 : 0) : ((i.Y % 12 < 1) ? -0.16 : 0)) };
    M.grate = { ramp: R6('#3a3e52', '#06060e', '#9aa4c0'), tex: i => ((i.f === 1 ? i.ly : i.lx) % 2 < 1 ? -0.3 : 0.05) };
    M.screen = { ramp: ['#0e2a3a', '#1e5a7a', '#4ab0d0', '#bff0ff'], emit: 0.45, tex: i => (i.lz % 2 < 0.7 ? -0.2 : 0) + (hash(Math.floor(i.lx / 2), Math.floor(i.ly / 2), Math.floor(i.lz / 2)) - 0.5) * 0.3 };
    M.gem = { ramp: ['#8a1a6a', '#e04aa0', '#ff9ad8', '#ffffff'], emit: 0.55, dw: 0.25 };
    M.laserPost = { ramp: R6('#3a3e52', '#06060e', '#9aa4c0'), tex: i => (i.f !== 0 && i.lz % 5 > 3.6) ? { c: '#ff3a4a' } : 0 };
    M.bulb = { ramp: ['#ffe0a0', '#ffffff'], emit: 1 };
    M.exit = { ramp: ['#0a5a2a', '#3aff7a'], emit: 0.9, tex: i => (i.lx > 2 && i.lx < 8 && i.lz > 1 && i.lz < 4 && (i.lx | 0) % 2) ? { c: '#d8ffe0' } : 0 };
    M.armor = { ramp: R6('#9aa4b8', '#0a0a1a', '#ffffff'), dw: 0.22 };

    const box = S.box, cyl = S.cyl, sph = S.sph, G = () => S.group();
    const X = 270, Y = 144, H = 104, F2 = 50;
    // ---------- shell ----------
    const gF = G(), gW = G();
    box(-8, -8, -16, X + 8, Y + 8, 15.4, M.cut, { g: gF }); box(-8, -8, -0.6, X + 8, Y + 8, 0.6, M.marble, { g: gF });
    // left wall with a door + exit sign at ground level; back wall with ground windows and tall upper windows
    box(-8, -8, 0, 8, 96, H, M.wall, { g: gW }); box(-8, 88, 30, 8, 22, H - 30, M.wall, { g: gW }); box(-8, 110, 0, 8, Y - 102, H, M.wall, { g: gW });
    box(-9.5, 88, 0, 1.5, 22, 30, { ramp: ['#1a2a4a', '#3a5a8a'], emit: 0.3 }, { cast: false });
    box(0, 86, 0, 2, 2, 31, M.wood, { g: G() }); box(0, 110, 0, 2, 2, 31, M.wood, { g: G() }); box(0, 86, 30, 2, 26, 2, M.wood, { g: G() });
    box(0, 94, 36, 1, 10, 5, M.exit, { g: G() });
    const wins = [[24, 52, 14, 40], [104, 132, 14, 40], [196, 224, 14, 40], [30, 60, 62, 96], [104, 134, 62, 96], [178, 208, 62, 96]];
    // back wall assembled around the windows (per floor band)
    const band = (z1, z2, list) => { let wx = 0; for (const [a, b] of list) { box(wx, -8, z1, a - wx, 8, z2 - z1, M.wall, { g: gW }); wx = b; } box(wx, -8, z1, X - wx, 8, z2 - z1, M.wall, { g: gW }); };
    band(0, 14, []); band(14, 40, wins.slice(0, 3)); band(40, 62, []); band(62, 96, wins.slice(3)); band(96, H, []);
    for (const [a, b, z1, z2] of wins) {
      box(a, -5, z1, b - a, 1, z2 - z1, M.glass, { cast: false, noAO: true });
      box(a + (b - a) / 2 - 0.8, -4, z1, 1.6, 2, z2 - z1, M.dark, { g: G() }); for (let z = z1 + 8; z < z2; z += 9) box(a, -4, z, b - a, 2, 1.4, M.dark, { g: G() });
      box(a - 2, -2, z1 - 2, b - a + 4, 4, 2, M.cream, { g: G() });
    }
    // cut front stubs and cut roof girders
    const cutTop = { ramp: M.wall.ramp, tex: i => i.f === 0 ? ((Math.floor(i.X / 4) + Math.floor(i.Y / 4)) % 2 ? 0.02 : -0.12) : M.wall.tex(i) };
    for (const [x1, x2, h] of [[-8, 10, 36], [10, 22, 20], [22, 34, 10], [34, 48, 4]]) box(x1, Y, 0, x2 - x1, 8, h, cutTop, { g: gW });
    for (const [y1, y2, h] of [[-8, 14, 70], [14, 28, 42], [28, 42, 20], [42, 58, 8]]) box(X, y1, 0, 8, y2 - y1, h, cutTop, { g: gW });
    for (const gx of [44, 136, 228]) { const gg = G(); box(gx - 2, -8, H, 4, 116, 5, M.girder, { g: gg }); box(gx - 3.5, -8, H, 7, 116, 1.2, M.girder, { g: gg }); box(gx - 3.5, -8, H + 4, 7, 116, 1.2, M.girder, { g: gg }); }
    box(-8, 104, H, X + 8, 4, 5, M.girder, { g: G() });
    // invisible roof with a skylight hole over the opal
    box(0, 0, H, X, 74, 4, M.dark, { vis: false, noAO: true }); box(0, 118, H, X, Y - 118, 4, M.dark, { vis: false, noAO: true });
    box(0, 74, H, 94, 44, 4, M.dark, { vis: false, noAO: true }); box(150, 74, H, X - 150, 44, 4, M.dark, { vis: false, noAO: true });
    // ---------- balcony floor (upper gallery) ----------
    const gB = G();
    box(0, 0, F2, X, 62, 4, M.parquet, { g: gB }); box(0, 61, F2 - 3, X, 1.5, 3, M.cream, { g: gB });
    for (const x of [30, 96, 162, 228]) { const gc = G(); cyl('z', x, 61, 0, 3.4, F2 - 3, M.cream, { g: gc, mat: undefined }); S.prims[S.prims.length - 1].mat = { ramp: M.cream.ramp, tex: i => (Math.floor(Math.atan2(i.n[1], i.n[0]) * 4) & 1) ? -0.08 : 0 }; box(x - 4.5, 56.5, 0, 9, 9, 3, M.cream, { g: gc }); box(x - 4.5, 56.5, F2 - 6, 9, 9, 3, M.cream, { g: gc }); }
    // glass railing with a brass top rail
    box(0, 61, F2 + 4, X - 40, 1, 10, M.railGlass, { glass: true, cast: false, noAO: true });
    box(0, 60.5, F2 + 14, X - 40, 2, 1.4, M.gold, { g: G() });
    for (let x = 0; x <= X - 40; x += 23) box(x - 0.7, 60.6, F2 + 4, 1.4, 1.8, 10, M.gold, { g: G() });
    // stairs up to the balcony (right side), rising toward -y
    const gS = G();
    for (let k = 0; k < 11; k++) box(X - 36, 62 + k * 6, 0, 30, 6, (11 - k) * (F2 + 4) / 11, { ramp: M.marble.ramp, tex: i => i.f === 0 ? ((i.Y % 6) > 5 ? 0.1 : 0) : -0.05 }, { g: gS });
    for (const yy of [62, 127]) box(X - 37, yy, 0, 2, 2, 12 + (127 - yy) * 0.82, M.gold, { g: G() });
    S.line3([X - 36, 128, 12], [X - 36, 63, F2 + 16], '#ffe08a'); S.line3([X - 35.4, 128, 11.5], [X - 35.4, 63, F2 + 15.5], '#8a5a20');

    this.part2(S, M, pb, r, { X, Y, H, F2, box, cyl, sph, G, R6 });
    S.render(pb, (x, y) => { const t = y / BH; return (BAYER[y & 3][x & 3] + 0.5) / 16 < (t - 0.3) * 1.4 ? '#080a1c' : '#10132c'; });
    const nPal = DK.limit(pb, 90);
    this.hud(pb);
    pb.present(ctx);
    this.info = 'pal ' + nPal + ' prims ' + S.prims.length + ' colours ' + pb.countColours();
  },
  part2(S, M, pb, r, E) {
    const { X, Y, H, F2, box, cyl, sph, G, R6 } = E;
    // ---------- ground floor under the balcony: paintings, ropes, armour, cases, security desk ----------
    box(62, 0, 14, 30, 1, 24, M.painting(1), { g: G() }); box(140, 0, 14, 28, 1, 24, M.painting(4), { g: G() });
    for (const x of [77, 154]) { box(x - 3, 0, 39, 6, 3, 1.5, M.gold, { g: G() }); }
    for (const [x1, x2] of [[58, 96], [136, 172]]) { for (const x of [x1, x2]) { const g = G(); cyl('z', x, 14, 0, 0.9, 9, M.gold, { g }); sph(x, 14, 9.5, 1.4, M.gold, { g }); } S.line3([x1, 14, 8.5], [x2, 14, 8.5], '#c8283a', { sag: 3 }); S.line3([x1, 14.6, 8], [x2, 14.6, 8], '#7a1a2a', { sag: 3 }); }
    // suit of armour on a stand
    { const g = G(); box(8, 22, 0, 12, 12, 3, M.stone, { g }); box(11, 25, 3, 6, 6, 8, M.armor, { g }); box(10, 24, 11, 8, 8, 9, M.armor, { g }); sph(14, 28, 23, 3.4, M.armor, { g }); box(8.5, 26, 11, 1.5, 4, 8, M.armor, { g }); box(18, 26, 11, 1.5, 4, 8, M.armor, { g }); box(20, 27, 4, 1, 1, 26, M.steel, { g }); box(19, 25, 28, 3, 5, 3, M.steel, { g }); }
    // a golden mask and an old vase in glass cases
    const caseAt = (x, y, w, art) => { const g = G(); box(x, y, 0, w, w, 11, M.stone, { g }); box(x - 0.5, y - 0.5, 11, w + 1, w + 1, 1, M.gold, { g }); art(x + w / 2, y + w / 2, 12); box(x + 0.5, y + 0.5, 12, w - 1, w - 1, 11, M.case, { glass: true, cast: false, noAO: true }); };
    caseAt(30, 38, 12, (cx, cy, z) => { sph(cx, cy, z + 4, 3.2, M.gold, { g: G() }); box(cx - 1, cy - 1, z, 2, 2, 1.5, M.dark, { g: G() }); });
    caseAt(112, 24, 12, (cx, cy, z) => { const g = G(); cyl('z', cx, cy, z, 2.4, 2, M.wood, { g }); sph(cx, cy, z + 4.5, 3.4, { ramp: R6('#3a7a8a'), tex: i => Math.abs(i.Z - 16.5) < 0.7 ? { ramp: M.gold.ramp } : 0 }, { g }); cyl('z', cx, cy, z + 7, 1.6, 3, { ramp: R6('#3a7a8a') }, { g }); });
    // security desk with CCTV monitors and a dozing night guard
    { const g = G(); box(172, 30, 0, 28, 10, 11, M.wood, { g }); box(171, 29, 11, 30, 12, 1.5, M.wood, { g }); }
    for (let k = 0; k < 3; k++) { const g = G(); box(173 + k * 9, 30.5, 12.5, 8, 5, 7, M.dark, { g }); box(173.5 + k * 9, 35.5, 13, 7, 0.4, 6, M.screen, { g }); }
    cyl('z', 199, 38, 12.5, 1.3, 3, M.cream, { g: G() });
    cyl('z', 186, 47, 0, 3.4, 6, M.dark, { g: G() });
    // ---------- atrium: the Dawn Opal inside a laser grid, a stone guardian statue, a crown case ----------
    { const g = G(); box(128, 98, 0, 16, 16, 12, M.stone, { g }); box(127, 97, 12, 18, 18, 1.2, M.gold, { g }); box(127, 97, 0, 18, 18, 2, M.stone, { g }); }
    { const g = G(); cyl('z', 136, 106, 13.2, 3, 1.4, M.velvet, { g }); sph(136, 106, 17.5, 3.2, M.gem, { g, cast: false }); }
    box(128.5, 98.5, 13.2, 15, 15, 11, M.case, { glass: true, cast: false, noAO: true });
    for (const [x, y] of [[116, 86], [156, 86], [116, 126], [156, 126]]) box(x - 1.2, y - 1.2, 0, 2.4, 2.4, 20, M.laserPost, { g: G() });
    S.statue = ((ox, oy) => { const g = G(); box(36 + ox, 104 + oy, 0, 22, 22, 8, M.stone, { g }); box(39 + ox, 107 + oy, 8, 16, 16, 2, M.stone, { g }); cyl('z', 47 + ox, 115 + oy, 10, 5, 16, M.stone, { g }); sph(47 + ox, 115 + oy, 30, 4.2, M.stone, { g }); box(41 + ox, 113 + oy, 18, 3, 4, 12, M.stone, { g }); box(50 + ox, 113 + oy, 24, 3, 4, 10, M.stone, { g }); box(50.5 + ox, 113.5 + oy, 33, 2, 3, 6, M.stone, { g }); sph(47 + ox, 115 + oy, 26.5, 5.4, M.stone, { g }); })(-20, -40);
    caseAt(180, 96, 12, (cx, cy, z) => { const g = G(); cyl('z', cx, cy, z, 3.2, 3, M.gold, { g }); for (let k = 0; k < 5; k++) { const a = k / 5 * 6.283; box(cx + Math.cos(a) * 2.6 - 0.6, cy + Math.sin(a) * 2.6 - 0.6, z + 3, 1.2, 1.2, 1.6, M.gold, { g }); } sph(cx + 0.5, cy + 2.6, z + 1.6, 0.9, M.gem, { g }); });
    { const g = G(); box(70, 74, 0, 26, 6, 6, M.bench, { g }); }
    cyl('z', 22, 132, 0, 3.4, 4, M.stone, { g: G() }); sph(22, 132, 8, 4.5, { ramp: R6('#3a6a44'), dw: 0.25, tex: i => (i.h - 0.5) * 0.3 }, { g: G() });
    // front exhibits: a sword on a stand, a big urn, a patrol route painted as a dashed game path
    caseAt(80, 112, 12, (cx, cy, z) => { const g = G(); box(cx - 3, cy - 0.5, z, 6, 1, 1, M.wood, { g }); box(cx - 0.4, cy - 0.4, z + 1, 0.8, 0.8, 9, M.steel, { g }); box(cx - 2, cy - 0.5, z + 3, 4, 1, 0.8, M.gold, { g }); });
    { const g = G(); box(196, 124, 0, 14, 14, 6, M.stone, { g }); cyl('z', 203, 131, 6, 4, 3, M.velvet, { g }); sph(203, 131, 13, 5.5, M.velvet, { g }); cyl('z', 203, 131, 17, 2.4, 4, M.velvet, { g }); cyl('z', 203, 131, 20.6, 3.4, 0.8, M.gold, { g }); }
    // ---------- balcony gallery: paintings, sconces, bench, bust, the vent the thief came through ----------
    box(66, 0, F2 + 10, 30, 1, 28, M.painting(2), { g: G() }); box(142, 0, F2 + 10, 28, 1, 28, M.painting(5), { g: G() }); box(216, 0, F2 + 12, 34, 1, 24, M.painting(3), { g: G() }); box(6, 0, F2 + 14, 18, 1, 22, M.painting(6), { g: G() });
    for (const x of [28, 100, 174, 212]) { const g = G(); box(x - 1, 0, F2 + 30, 2, 3, 2, M.gold, { g }); sph(x, 3, F2 + 33, 1.6, M.bulb, { g, cast: false }); }
    { const g = G(); box(100, 30, F2 + 4, 34, 8, 4, M.bench, { g }); box(101, 31, F2 + 4, 2, 6, 0, M.dark, { g }); }
    { const g = G(); box(36, 34, F2 + 4, 10, 10, 12, M.cream, { g }); sph(41, 39, F2 + 20, 3.4, M.stone, { g }); box(37.5, 36.5, F2 + 16, 7, 5, 2.5, M.stone, { g }); }
    // ventilation duct along the left wall, its grate hanging open
    { const g = G(); box(0, 64, 84, 11, 76, 10, M.duct, { g }); box(0, 58, 84, 11, 6, 10, M.duct, { g }); }
    box(11, 92, 85, 0.6, 12, 8, M.dark, { g: G() });
    box(11.5, 104, 79, 1, 12, 8, M.grate, { g: G() });
    // ---------- lights ----------
    S.sun(0.15, 0.1, -1, 0.95, { tint: '#9ab8ff', tk: 0.32 });
    for (const x of [28, 100, 174, 212]) S.lamp(x, 5, F2 + 32, 32, 0.45, { tint: '#ffb060', tk: 0.25 });
    for (const x of [77, 154]) S.lamp(x, 6, 37, 30, 0.5, { tint: '#ffc070', tk: 0.22 });
    S.lamp(186, 40, 18, 32, 0.5, { tint: '#5ad8ff', tk: 0.3 });
    S.lamp(4, 99, 38, 20, 0.35, { tint: '#3aff7a', tk: 0.3 });
    S.lamp(136, 106, 19, 26, 0.5, { tint: '#ff6ac8', tk: 0.3 });
    for (const [x, y] of [[136, 86], [136, 126], [116, 106], [156, 106]]) S.lamp(x, y, 3, 13, 0.3, { tint: '#ff2a3a', tk: 0.4 });
    // guards' flashlights (real cone lights with shadows)
    const GR = { x: 52, y: 130, a: Math.atan2(-0.35, -1) }, GU = { x: 206, y: 44, a: Math.atan2(-0.1, -1) };
    const fl = (g, z) => { const dx = Math.cos(g.a), dy = Math.sin(g.a), d = [dx * 0.88, dy * 0.88, -0.42], l = Math.hypot(...d); S.lamp(g.x + dx * 4, g.y + dy * 4, z, 72, 0.75, { cone: [d[0] / l, d[1] / l, d[2] / l, 0.9], tint: '#fff2b0', tk: 0.3, shadow: true, soft: true }); };
    fl(GR, 13); fl(GU, F2 + 4 + 13);
    S.cones = [{ x: GR.x, y: GR.y, z: 0, a: GR.a, half: 0.42, len: 62, col: '#ffe060' }, { x: GU.x, y: GU.y, z: F2 + 4, a: GU.a, half: 0.42, len: 58, col: '#ffe060' }, { x: 4, y: 78, z: 0, a: Math.atan2(-0.2, 1), half: 0.3, len: 46, col: '#5ae0ff', cam: true }];
    // security camera on the left wall
    { const g = G(); box(0, 77, 44, 3, 2, 2, M.dark, { g }); box(2, 76, 41, 5, 4, 3.5, M.cream, { g }); } S.pt(7.5, 78, 42.5, '#ff3a4a', 1.5);
    // ---------- people ----------
    const P = (o, x, y, z, ex = {}) => { const p = DK.person(o); p.spr.rim(c => mix(c, '#b8d0ff', 0.4), -1, -1); S.sprite(p.spr, x, y, z, p.ax, p.ay, ex); if (!ex.noBlob) S.blob(x - 1, y - 1, z, 4.5, 4.5, 0.18); };
    const guard = { top: ['#2e4a7a', '#1e3256'], legs: ['#22304e', '#141c34'], hat: '#1a2848', hatStyle: 'cap', belt: '#d8a040', skin: ['#e8b48a', '#b07a58'] };
    P(Object.assign({}, guard, { pose: 'walk', flip: true, arms: ['swingB', 'fwd'], prop: (s, cx, b, tb) => { s.rect(cx + 6, b + tb + 2, 2, 2, '#ffe880'); s.rect(cx + 5, b + tb + 2, 1, 2, '#3a3a4a'); } }), GR.x, GR.y, 0);
    P(Object.assign({}, guard, { pose: 'walk', flip: true, arms: ['swingB', 'fwd'], hair: ['#2a1a14', '#140c0a'], skin: ['#9a6040', '#6a4028'], prop: (s, cx, b, tb) => { s.rect(cx + 6, b + tb + 2, 2, 2, '#ffe880'); s.rect(cx + 5, b + tb + 2, 1, 2, '#3a3a4a'); } }), GU.x, GU.y, F2 + 4);
    P(Object.assign({}, guard, { pose: 'type', back: true, hat: '#1a2848', arms: ['fwd', 'fwd'] }), 186, 49, 6, { noBlob: true });
    const zz = DK.pmap(['1111.....', '..1......', '.1...111.', '1111..1..', '.....111.'], { 1: '#c8e0ff' }, '#0a0a1e');
    S.sprite(zz, 188, 46, 31, 0, 6, { flat: true });
    // the thief on a rope above the opal (goggles glow, loot bag)
    // the thief hangs upside down from a girder rope, reaching down for the opal case (goggles glow, loot bag)
    const th0 = DK.person({ pose: 'stand', arms: ['up', 'up'], top: ['#2e3448', '#1c2030'], legs: ['#2e3448', '#1c2030'], hat: '#22263a', goggles: '#1a1c28', skin: ['#d8a888', '#a87858'], pack: '#7a5a3a', shoe: '#14141e',
      prop: (s, cx, b, tb, hy) => { s.px(cx + 1, b + hy + 2, '#5aff9a'); s.px(cx + 3, b + hy + 2, '#5aff9a'); s.rect(cx - 5, b + tb - 9, 2, 2, '#c8d2dc'); } });
    const tv = new PB(th0.spr.w, th0.spr.h); for (let j = 0; j < tv.h; j++) for (let i = 0; i < tv.w; i++) tv.d[(tv.h - 1 - j) * tv.w + i] = th0.spr.d[j * tv.w + i];
    tv.rim(c => mix(c, '#b8d0ff', 0.55), -1, -1);
    let lowRow = 0; for (let j = 0; j < tv.h; j++) for (let i = 0; i < tv.w; i++) if (tv.d[j * tv.w + i]) lowRow = j;
    let topRow = tv.h; for (let j = tv.h - 1; j >= 0; j--) for (let i = 0; i < tv.w; i++) if (tv.d[j * tv.w + i]) topRow = j;
    const zLow = 28, zTop = zLow + (lowRow - topRow);
    S.sprite(tv, 136.5, 106.5, zLow, th0.ax, lowRow, { bias: 4 });
    S.line3([136, 106, H], [136, 106, zTop - 1], '#f0e4c0', { bias: 6 }); S.line3([135.4, 105.4, H], [135.4, 105.4, zTop - 1], '#8a7a5a', { bias: 5 }); S.blob(136, 106, 24.2, 4, 4, 0.2);
    // ---------- lasers ----------
    const LP = [[116, 86], [156, 86], [156, 126], [116, 126]];
    for (let k = 0; k < 4; k++) { const a = LP[k], b = LP[(k + 1) % 4]; for (const z of [5, 11, 17]) S.line3([a[0], a[1], z], [b[0], b[1], z], '#ff3a4a', { bias: 0.3 }); S.line3([a[0], a[1], 3], [b[0], b[1], 19], '#ff6a6a', { bias: 0.3 }); }
    // moon dust in the skylight beam
    for (let k = 0; k < 50; k++) { const z = 30 + r() * 72; S.pt(94 + r() * 54 + 0.15 * (H - z), 76 + r() * 40 + 0.1 * (H - z), z, r() < 0.5 ? '#d8e8ff' : '#9ab8ff', 0.2); }
    // ---------- vision cones (game overlay): checkered tint on the floor they cover, solid rim ----------
    S.posts.push((pb, S) => {
      for (let i = 0; i < pb.d.length; i++) {
        if (S.id[i] < 0 || S.fc[i] !== 0) continue;
        const px = i % S.BW, py = (i / S.BW) | 0, t = S.zb[i], sx = px + 0.5 - S.OX, sy = py + 0.5 - S.OY, Xw = sy + sx / 2 + t, Yw = sy - sx / 2 + t;
        for (const c of S.cones) {
          if (Math.abs(t - c.z) > 1.3) continue;
          const dx = Xw - c.x, dy = Yw - c.y, d = Math.hypot(dx, dy); if (d > c.len || d < 3) continue;
          let da = Math.atan2(dy, dx) - c.a; da = Math.atan2(Math.sin(da), Math.cos(da)); if (Math.abs(da) > c.half) continue;
          const rim = (c.half - Math.abs(da)) * d < 1.1 || d > c.len - 1.1;
          const v = hex32(pb.d[i]);
          if (rim) pb.d[i] = c32(mix(v, c.col, 0.7));
          else if ((px + py) & 1) pb.d[i] = c32(mix(v, c.col, c.cam ? 0.3 : 0.32));
        }
      }
    });
  },
  hud(pb) {
    const C = { ol: '#06061a', rim: '#4a5a8a', bg: '#141a3a', hi: '#26305a', lo: '#0c1028' };
    const T = DK.text5, To = DK.text5o, OL = '#06061a';
    // top-left: alert meter + loot + status
    DK.panel(pb, 10, 10, 168, 44, C);
    const eye = DK.pmap(['..111..', '.12221.', '1223221', '.12221.', '..111..'], { 1: '#ffe060', 2: '#fff8d0', 3: '#141a3a' });
    pb.draw(eye, 15, 15);
    T(pb, 'ALERT', 26, 17, '#ffe060', OL);
    for (let k = 0; k < 10; k++) { const x = 60 + k * 11, c = k < 3 ? '#ffd040' : k < 4 ? '#ff8a3a' : '#2a3258'; pb.rect(x, 16, 9, 9, OL); pb.rect(x + 1, 17, 7, 7, c); if (k < 4) pb.rect(x + 1, 17, 7, 1, '#fff2a0'); }
    const gem = DK.pmap(['.111.', '12221', '.121.', '..1..'], { 1: '#e04aa0', 2: '#ffb0e0' }, OL);
    pb.draw(gem, 14, 33);
    T(pb, 'LOOT 2/5', 26, 35, '#fff2cc', OL);
    pb.rect(84, 32, 1, 13, '#2a3258');
    pb.rect(92, 37, 5, 1, '#5aff9a'); pb.rect(91, 36, 1, 1, '#5aff9a'); pb.rect(97, 36, 1, 1, '#5aff9a');
    T(pb, 'HIDDEN', 102, 35, '#5aff9a', OL);
    // top-right: objective
    const ow = 172; DK.panel(pb, 640 - 10 - ow, 10, ow, 34, C);
    T(pb, 'OBJECTIVE', 640 - 10 - ow + 7, 16, '#8a9ac8', OL);
    T(pb, 'TAKE THE DAWN OPAL', 640 - 10 - ow + 7, 28, '#fff2cc', OL);
    pb.rect(640 - 10 - 12, 28, 5, 5, '#e04aa0'); pb.rect(640 - 10 - 11, 29, 3, 3, '#ffb0e0');
    // bottom-right: key hints
    const kw = 150; DK.panel(pb, 640 - 10 - kw, 360 - 10 - 32, kw, 32, C);
    const key = (x, y, k) => { const w = DK.text5W(k) + 6; pb.rect(x, y, w, 11, OL); pb.rect(x + 1, y + 1, w - 2, 9, '#d8dcf0'); pb.rect(x + 1, y + 9, w - 2, 1, '#8a90b0'); T(pb, k, x + 3, y + 2, '#141a3a'); return x + w + 5; };
    let x = key(640 - 10 - kw + 7, 360 - 10 - 28, 'E'); T(pb, 'CUT GLASS', x, 360 - 10 - 26, '#fff2cc', OL);
    x = key(640 - 10 - kw + 7, 360 - 10 - 15, 'SHIFT'); T(pb, 'SNEAK', x, 360 - 10 - 13, '#fff2cc', OL);
  },
};
