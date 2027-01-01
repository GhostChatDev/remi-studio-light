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
// 28 Isometric pixel diorama. 640x360 base, 3x nearest. A floating cutaway hideout of an invented crew of
// adventurer-mechanics ("the Tinder Larks"): workshop with a half-built rover, a mezzanine radar desk, kitchen corner,
// gym corner, crates, a sleeping fox on the rug. Warm window light (real shadow rays through the window holes) and
// lamp pools against a cool navy void. Everything is cast per pixel by the kit above and snapped to fixed ramps.
GENRES['28'] = {
  draw(ctx) {
    const BW = 640, BH = 360, S = DK.Scene(BW, BH, 292, 104), pb = new PB(BW, BH), r = RNG(2828);
    const { ramp, hash, fbm, vnoise } = DK;
    const NAVY = '#1c1a34', CREAM = '#fff2cc';
    const R6 = (c, d = NAVY, l = CREAM, dk, lt) => ramp(c, 6, d, l, dk, lt);
    // ---------- materials ----------
    const M = {};
    M.floor = { ramp: R6('#c4a070'), tex: i => {
      if (i.f !== 0) return 0;
      const n = fbm(i.X, i.Y, 26) - 0.5, seam = ((i.X % 48 < 0.8 && hash(Math.floor(i.Y / 6), Math.floor(i.X / 48), 2) > 0.25) || (i.Y % 48 < 0.8 && hash(Math.floor(i.X / 6), Math.floor(i.Y / 48), 3) > 0.25)) ? -0.15 : 0;
      const oil = Math.hypot((i.X - 92) / 1.3, i.Y - 116) < 13 + vnoise(i.X, i.Y, 4) * 6 ? -0.24 : 0;
      const tyre = (Math.abs(i.Y - 89) < 2 || Math.abs(i.Y - 104) < 2) && i.X < 60 && i.X > 2 && hash(i.X | 0, 3) > 0.35 ? -0.1 : 0;
      return n * 0.22 + seam + oil + tyre + (i.h < 0.03 ? -0.12 : 0) + (i.h > 0.985 ? 0.1 : 0);
    } };
    M.cut = { ramp: R6('#7a5a48', '#16122a', '#e8c8a0'), tex: i => { if (i.f === 0) return 0; const d = -i.Z; if (d < 4) return 0.32; if (d < 5) return -0.1; const u = i.f === 1 ? i.Y : i.X; if (hash(u | 0, d | 0, 5) > 0.93) return 0.15; if ((u % 46 > 20 && u % 46 < 26) && d > 8 && d < 14) return -0.3; return (hash(u >> 2, d >> 1, 9) - 0.5) * 0.12 - d * 0.004; } };
    M.brick = { ramp: R6('#a8603f', '#22182e', '#ffd8a8'), tex: i => {
      if (i.f === 0) return 0.06;
      const u = i.f === 1 ? i.Y : i.X, v = i.Z;
      if (v < 9) return (v > 8 ? -0.16 : 0.12) + (hash(u >> 1, v >> 1, 3) - 0.5) * 0.06; // concrete plinth
      const row = Math.floor((v - 9) / 4), uu = u + (row & 1) * 4, bi = Math.floor(uu / 8);
      if ((v - 9) % 4 < 0.9 || uu % 8 < 0.9) return -0.17;
      const hv = hash(bi, row, 7);
      return (hv - 0.5) * 0.14 + (hv > 0.94 ? -0.2 : 0) + (fbm(u, v, 20) - 0.5) * 0.18;
    } };
    M.wood = { ramp: R6('#9a643c'), tex: i => (i.f === 0 ? ((i.lx + i.ly) % 6 < 0.8 ? -0.14 : 0) : 0) + (hash(i.X | 0, i.Z | 0, 2) - 0.5) * 0.06 };
    M.plank = { ramp: R6('#a8744a'), tex: i => i.f === 0 ? ((i.Y % 6 < 0.8) ? -0.15 : (hash(Math.floor(i.Y / 6), Math.floor((i.X + Math.floor(i.Y / 6) * 13) / 24), 4) - 0.5) * 0.12) : 0 };
    M.crate = { ramp: R6('#b88a52'), tex: i => { const a = i.f === 1 ? i.ly : i.lx, h = i.p.z2 - i.p.z1, w = i.f === 1 ? i.p.y2 - i.p.y1 : i.p.x2 - i.p.x1; if (i.f === 0) return ((i.lx | 0) % 4 === 0 ? -0.12 : 0); if (a < 1.5 || a > w - 1.5 || i.lz < 1.5 || i.lz > h - 1.5) return 0.1; if (Math.abs(a / w - i.lz / h) < 0.09) return 0.06; return (i.lz % 4 < 0.7) ? -0.14 : 0; } };
    M.olive = { ramp: R6('#6a7244', '#16182a', '#eef0b0'), tex: i => { const a = i.f === 1 ? i.ly : i.lx; if (i.f !== 0 && Math.abs(i.lz - (i.p.z2 - i.p.z1) / 2) < 1.2) return { c: '#e0b040' }; return (i.f === 0 && (a % 5 < 0.8)) ? -0.1 : 0; } };
    M.metal = { ramp: R6('#6c7a8c', '#141628', '#e8f4ff') };
    M.dark = { ramp: R6('#3c3e52', '#0e0e1c', '#b8c4dc') };
    M.steel = { ramp: R6('#8a96a6', '#18182c', '#ffffff'), dw: 0.2 };
    M.rubber = { ramp: R6('#34303c', '#0c0a14', '#8a8494'), tex: i => i.f === 3 ? ((Math.atan2(i.n[2], i.n[0] + i.n[1]) * 8 / Math.PI + 8) % 2 < 0.6 ? -0.12 : 0) : 0 };
    M.teal = { ramp: R6('#3a8a8a', '#141a30', '#d8fff0'), tex: i => i.f === 2 && Math.abs(i.lz - 4) < 1 ? { c: '#f08a3a' } : (i.h > 0.97 ? -0.15 : 0) };
    M.orange = { ramp: R6('#e07a3a', '#2a1428', '#fff0c0') };
    M.red = { ramp: R6('#c8402e', '#24102a', '#ffd0a0') };
    M.yellow = { ramp: R6('#e8b040', '#2a1a28', '#fff8d0') };
    M.hazard = { ramp: R6('#e8b040', '#2a1a28', '#fff8d0'), tex: i => (Math.floor((i.Z + (i.f === 1 ? i.Y : i.X)) / 4) & 1) ? { ramp: M.dark.ramp } : 0 };
    M.leather = { ramp: R6('#8a4a34', '#1e1226', '#ffc8a0') };
    M.sofa = { ramp: R6('#5a7a5a', '#16182a', '#e8f8c8'), tex: i => (i.f === 0 && i.ly % 14 < 0.8) ? -0.12 : 0 };
    M.rug = { ramp: R6('#9a3a46', '#1e1028', '#ffd0b0'), tex: i => { if (i.f !== 0) return 0; const a = Math.min(i.lx, i.p.x2 - i.p.x1 - i.lx), b = Math.min(i.ly, i.p.y2 - i.p.y1 - i.ly), e = Math.min(a, b); if (e < 2) return { ramp: M.yellow.ramp, t: -0.1 }; if (e < 4) return 0.05; if (e > 7 && e < 9) return { ramp: M.yellow.ramp, t: -0.15 }; const d = Math.abs(i.lx - (i.p.x2 - i.p.x1) / 2) / 2 + Math.abs(i.ly - (i.p.y2 - i.p.y1) / 2); return (d % 12 < 2) ? { ramp: M.cream.ramp, t: -0.12 } : 0; } };
    M.cream = { ramp: R6('#e8dcc0', '#2a2438', '#ffffff') };
    M.mat = { ramp: R6('#3a4a6a', '#10122a', '#c0d8f0'), tex: i => i.f === 0 && (Math.floor(i.lx / 8) + Math.floor(i.ly / 8)) % 2 ? -0.08 : 0 };
    M.copper = { ramp: R6('#c07040', '#2a1424', '#ffe0b0'), dw: 0.2 };
    M.glass = { ramp: ['#9ad0e8', '#cfeefa', '#fff8e0'], emit: 0.55, noOl: false, tex: i => ((i.lx + i.ly) * 0.5 - i.lz) % 9 < 2 ? 0.4 : 0 };
    M.screen = { ramp: ['#0e2a1e', '#1a5a3a', '#3ab070', '#9af0a0', '#e8fff0'], emit: 0.25 };
    M.white = { ramp: R6('#d8d4cc', '#22203a', '#ffffff') };
    M.fridge = { ramp: R6('#a8c8c0', '#1a2032', '#ffffff'), tex: i => (i.f !== 0 && Math.abs(i.lz - 16) < 0.7) ? -0.2 : 0 };
    M.black = { ramp: R6('#2a2834', '#0a0812', '#7a7890') };
    M.blueprint = { ramp: ['#1c3a6a', '#2a5a9a', '#3a74b8'], emit: 0.5, tex: i => { const u = i.ly, v = i.lz; if (u < 1 || v < 1 || u > 25 || v > 21) return { c: '#e8f0ff' }; const cx = 13, cy = 9; const ring = Math.abs(Math.hypot((u - 7) * 1, v - 6) - 3) < 0.6 || Math.abs(Math.hypot(u - 19, v - 6) - 3) < 0.6; const body = (v > 7 && v < 14 && u > 4 && u < 22 && (Math.abs(v - 7.5) < 0.6 || Math.abs(v - 13.5) < 0.6 || Math.abs(u - 4.5) < 0.6 || Math.abs(u - 21.5) < 0.6)); const grid = (u % 4 < 0.5 || v % 4 < 0.5); if (ring || body) return { c: '#e8f0ff' }; if (v > 16 && v < 18 && u > 4 && u < 16) return { c: '#9ac0f0' }; return grid ? 0.35 : 0; } };
    M.map = { ramp: R6('#d8c08a', '#2a2030', '#fff8e0'), tex: i => { const u = i.lx, v = i.lz; if (u < 1 || v < 1 || u > 27 || v > 19) return { ramp: M.wood.ramp, t: -0.1 }; const land = vnoise(u, v, 5) > 0.55; if (Math.abs(u - 18) < 1 && Math.abs(v - 11) < 1) return { c: '#d8402e' }; if (land) return { ramp: M.olive.ramp, t: 0.15 }; return ((u + v) % 6 < 0.6) ? -0.1 : { ramp: M.water.ramp, t: 0.2 }; } };
    M.water = { ramp: R6('#4a8ab8', '#141a34', '#e0f8ff') };
    M.pegboard = { ramp: R6('#a07a52'), tex: i => { const u = i.lx, v = i.lz; if ((u % 3 < 0.8) && (v % 3 < 0.8)) return -0.22; const tool = (Math.abs(u - 6) < 1 && v > 3 && v < 12) || (Math.abs(u - 13) < 0.8 && v > 4 && v < 13) || (u > 11 && u < 15 && v > 11 && v < 13) || (Math.abs(u - 21) < 1 && v > 2 && v < 10) || (Math.hypot(u - 21, v - 11) < 2) || (u > 27 && u < 36 && Math.abs(v - 9) < 0.8) || (Math.abs(u - 31) < 0.8 && v > 4 && v < 9); return tool ? { ramp: M.steel.ramp, t: 0.05 } : 0; } };
    M.rack = { ramp: R6('#2c2e40', '#0a0a16', '#9aa4c0'), tex: i => { if (i.f === 0) return 0; const v = i.lz; if (v % 5 < 0.8) return -0.15; if (i.f === 2 && v % 5 > 2 && v % 5 < 3 && (i.lx | 0) % 3 === 0) return { c: hash(i.lx | 0, v | 0, 4) > 0.5 ? '#7aff8a' : '#ffb03a' }; return 0; } };
    M.radar = { ramp: R6('#4a5a5a', '#10141e', '#d0e8e0'), tex: i => {
      if (i.f !== 2) return 0; const u = i.lx - 12, v = i.lz - 6, d = Math.hypot(u, v * 1.15);
      if (d < 5.6) { const a = Math.atan2(v, u); if (d > 5) return { c: '#9af0a0' }; if (Math.abs(((a + 0.6) % 6.283 + 6.283) % 6.283) < 0.5) return { c: '#9af0a0' }; if ((u + 1.5) ** 2 + (v + 2) ** 2 < 1 || (u - 2.5) ** 2 + (v - 1) ** 2 < 0.8) return { c: '#e8fff0' }; if (Math.abs(d - 2.6) < 0.4) return { c: '#3ab070' }; return { c: '#123a26' }; }
      if (i.lz < 2.5 && (i.lx | 0) % 3 === 0) return { c: ['#ff6a4a', '#ffd04a', '#7aff8a'][(i.lx / 3 | 0) % 3] }; return 0; } };
    M.bag = { ramp: R6('#a8402e', '#22102a', '#ffc8a0'), dw: 0.22 };
    M.pot = { ramp: R6('#7a8494', '#141626', '#ffffff'), dw: 0.2 };
    M.counter = { ramp: R6('#d8ccb0', '#28203a', '#ffffff'), tex: i => i.f !== 0 && i.lz < 10 ? { ramp: M.wood.ramp, t: (i.f === 2 ? ((i.lx % 12 < 0.8) ? -0.2 : 0) : ((i.ly % 12 < 0.8) ? -0.2 : 0)) } : 0 };
    M.stove = { ramp: R6('#3a3c4c', '#0e0e1a', '#b0b8d0'), tex: i => i.f === 0 && (Math.hypot(i.lx - 5, i.ly - 5) % 3.2 < 0.8 || Math.hypot(i.lx - 5, i.ly - 15) % 3.2 < 0.8) ? { c: '#ff7a3a' } : 0 };
    M.plant = { ramp: R6('#4a8a3e', '#12201e', '#e8ffb0'), dw: 0.25, tex: i => (i.h - 0.5) * 0.3 };
    M.lampshade = { ramp: ['#c88a3a', '#f0c060', '#fff0b0', '#ffffff'], emit: 0.6, tex: i => i.f === 3 && i.n[2] < 0 ? 0.3 : 0 };
    M.bulb = { ramp: ['#ffe8a0', '#ffffff'], emit: 1 };
    M.headlight = { ramp: ['#fff0a0', '#ffffff'], emit: 1 };
    M.books = { ramp: R6('#7a4a3a'), tex: i => { if (i.f === 0) return 0; const b = Math.floor((i.f === 2 ? i.lx : i.ly) / 2); return { ramp: [M.red, M.water, M.olive, M.yellow, M.cream][(hash(b, i.p.i, 2) * 5) | 0].ramp, t: -0.05 }; } };
    const lamp = M.lampshade;

    const box = S.box, cyl = S.cyl;
    // ---------- shell: floor slab with a notch, two brick walls with windows and a garage door, invisible ceiling ----------
    const gF = S.group(), gW = S.group();
    // the walkable floor is a thin skin on top of the slab, so the slab sides keep their own cut-earth material
    box(-8, -8, -18, 288, 178, 17.4, M.cut, { g: gF }); box(-8, 170, -18, 208, 62, 17.4, M.cut, { g: gF });
    box(-8, -8, -0.6, 288, 178, 0.6, M.floor, { g: gF }); box(-8, 170, -0.6, 208, 62, 0.6, M.floor, { g: gF });
    const H = 84;
    box(-8, -8, 0, 8, 80, H, M.brick, { g: gW }); box(-8, 132, 0, 8, 100, H, M.brick, { g: gW }); box(-8, 72, 36, 8, 60, H - 36, M.brick, { g: gW });
    // windows: [x1, x2, z1, z2] in the back wall
    const wins = [[22, 52, 30, 64], [68, 98, 30, 64], [200, 228, 60, 80]]; S.wins = wins;
    let wx = 0;
    for (const [a, b, z1, z2] of wins) { box(wx, -8, 0, a - wx, 8, H, M.brick, { g: gW }); box(a, -8, 0, b - a, 8, z1, M.brick, { g: gW }); box(a, -8, z2, b - a, 8, H - z2, M.brick, { g: gW }); wx = b; }
    box(wx, -8, 0, 280 - wx, 8, H, M.brick, { g: gW });
    for (const [a, b, z1, z2] of wins) {
      box(a, -5, z1, b - a, 1, z2 - z1, M.glass, { cast: false, noAO: true });
      box(a + (b - a) / 2 - 1, -4, z1, 2, 2, z2 - z1, M.wood, { g: S.group() }); box(a, -4, (z1 + z2) / 2 - 1, b - a, 2, 2, M.wood, { g: S.group() });
      box(a - 2, -2, z1 - 2, b - a + 4, 4, 2, M.cream, { g: S.group() });
    }
    // garage door: roller shutter half open, hazard posts, housing
    const gD = S.group();
    box(-6, 72, 18, 2, 60, 18, M.metal, { g: gD, tex: undefined });
    S.prims[S.prims.length - 1].mat = { ramp: M.metal.ramp, tex: i => (i.Z % 3 < 0.8 ? -0.18 : 0.04) };
    box(0, 70, 0, 3, 3, 36, M.hazard, { g: S.group() }); box(0, 131, 0, 3, 3, 36, M.hazard, { g: S.group() });
    box(0, 70, 36, 6, 64, 5, M.dark, { g: S.group() });
    box(-60, 72, -0.6, 52, 60, 0.6, M.floor, { vis: false });
    box(-10, 72, 0, 1.5, 60, 18, { ramp: ['#e8c890', '#ffe8b8', '#fff8e0'], emit: 0.5, noOl: true, tex: i => (i.lz < 5 ? -0.25 : i.lz < 6 ? -0.5 : 0) + ((i.ly % 17 < 2 && i.lz > 6) ? -0.25 : 0) }, { cast: false, noAO: true });
    // jagged cut walls at the front ends: the cross-section shows this is a cutaway
    const cutTop = { ramp: M.brick.ramp, tex: i => i.f === 0 ? ((Math.floor(i.X / 4) + Math.floor(i.Y / 4)) % 2 ? 0.02 : -0.12) + (i.h > 0.9 ? -0.15 : 0) : M.brick.tex(i) };
    for (const [x1, x2, h] of [[-8, 8, 34], [8, 20, 22], [20, 32, 12], [32, 46, 6]]) box(x1, 232, 0, x2 - x1, 8, h, cutTop, { g: gW });
    for (const [y1, y2, h] of [[-8, 12, 64], [12, 26, 40], [26, 40, 22], [40, 56, 10], [56, 72, 4]]) box(280, y1, 0, 8, y2 - y1, h, cutTop, { g: gW });
    box(0, 0, H, 280, 232, 4, M.floor, { vis: false, noAO: true });
    // pipes along the back wall and a down pipe
    cyl('x', 3, 76, 0, 2, 280, M.copper, { g: S.group() }); cyl('z', 150, 3, 0, 2, 76, M.copper, { g: S.group() });
    cyl('y', 3, 70, 0, 1.5, 232, M.dark, { g: S.group() });

    this._S = S; this._M = M;
    this.part2(S, M, pb, r);
    // ---------- render ----------
    const t0 = Date.now();
    S.render(pb, (x, y) => { const t = y / BH + (hash(x >> 3, y >> 3, 1) - 0.5) * 0.04; return (BAYER[y & 3][x & 3] + 0.5) / 16 < (t - 0.35) * 1.6 ? '#121530' : '#1a1f3e'; });
    const nPal = DK.limit(pb, 88);
    this.part3(S, M, pb, r);
    pb.present(ctx);
    this.info = 'pal ' + nPal + ' ms ' + (Date.now() - t0) + ' prims ' + S.prims.length + ' colours ' + pb.countColours();
  },
  part2(S, M, pb, r) {
    const box = S.box, cyl = S.cyl, sph = S.sph, G = () => S.group(); let P2; const SUN = [0.65, 1, -0.72];
    const R6 = (c, d = '#1c1a34', l = '#fff2cc') => DK.ramp(c, 6, d, l);
    const STEEL = '#c8d2dc', DARKM = '#3c3e52';
    // ---------- gym corner (back-left, under window 1) ----------
    box(4, 6, 0, 50, 54, 0.8, M.mat, { noContact: true });
    let g = G(); box(1, 40, 0, 7, 20, 8, M.dark, { g }); for (let k = 0; k < 3; k++) { cyl('y', 4.5, 9.5, 42 + k * 6, 1.8, 4, M.black, { g }); }
    g = G(); box(22, 28, 6, 24, 6, 2, M.leather, { g }); box(23, 29, 0, 2, 4, 6, M.dark, { g }); box(43, 29, 0, 2, 4, 6, M.dark, { g });
    g = G(); box(0, 29, 56, 14, 2, 2, M.dark, { g }); S.line3([12, 30, 56], [12, 30, 41], '#5a5a6a');
    cyl('z', 12, 30, 17, 5.5, 24, M.bag, { g: G() }); cyl('z', 12, 30, 40, 3, 1.5, M.dark, { g: G() });
    // crew banner: an invented lark emblem
    box(0, 14, 44, 1, 20, 26, { ramp: R6('#e07a3a', '#2a1428', '#fff0c0'), tex: i => { const u = i.ly - 10, v = i.lz - 14; if (i.ly < 1.2 || i.ly > 18.8 || i.lz < 1.2 || i.lz > 24.8) return { c: '#fff2cc' }; const bird = (Math.abs(v - Math.abs(u) * 0.6) < 1.2 && Math.abs(u) < 7) || (u * u + (v + 1.5) ** 2 < 3); return bird ? { c: '#fff2cc' } : (i.lz < 4 ? -0.2 : 0); } }, { g: G() });
    sph(22, 54, 2.6, 2.6, M.black); sph(14, 50, 2.2, 2.2, M.black); cyl('z', 48, 52, 0.8, 1.5, 5, M.water);
    box(1, 40, 28, 1, 26, 22, M.blueprint, { g: G(), tex: undefined }); S.prims[S.prims.length - 1].mat = M.blueprint;
    // ---------- workbench with pegboard under window 2 ----------
    g = G(); box(60, 1, 14, 46, 12, 2, M.wood, { g }); box(61, 2, 0, 2, 2, 14, M.dark, { g }); box(103, 2, 0, 2, 2, 14, M.dark, { g }); box(61, 9, 0, 2, 2, 14, M.dark, { g }); box(103, 9, 0, 2, 2, 14, M.dark, { g });
    box(61, 2, 4, 44, 10, 1.5, M.wood, { g });
    box(60, 0, 17, 40, 0.8, 15, M.pegboard, { g: G() });
    box(64, 3, 16, 6, 5, 4, M.dark, { g: G() }); box(88, 3, 16, 11, 7, 5, M.red, { g: G() }); box(89, 3.5, 21, 9, 6, 1, M.dark, { g: G() });
    box(76, 4, 16, 6, 4, 2, M.yellow, { g: G() }); cyl('z', 102, 7, 16, 1.4, 3, M.white, { g: G() });
    box(66, 4, 5.5, 14, 7, 6, M.crate, { g: G() }); box(84, 4, 5.5, 10, 7, 5, M.olive, { g: G() });
    // ---------- the half-built rover (focal point, in the window light) ----------
    const gV = G();
    box(58, 84, 5, 56, 20, 5, M.dark, { g: gV });
    box(76, 83, 10, 38, 22, 9, M.teal, { g: gV });
    box(58, 84, 10, 18, 20, 2, M.dark, { g: gV });
    box(56, 82, 10, 20, 2.5, 9, M.teal, { g: gV }); box(56, 103.5, 10, 20, 2.5, 9, M.teal, { g: gV });
    box(104, 83, 19, 10, 22, 2, M.teal, { g: gV });
    box(54, 83, 8, 3, 22, 3, M.steel, { g: gV }); box(112, 83, 8, 3, 22, 3, M.steel, { g: gV });
    cyl('x', 87, 15, 54, 2.4, 2, M.headlight, { g: gV }); cyl('x', 100, 15, 54, 2.4, 2, M.headlight, { g: gV });
    // seats, wheel, roll cage
    const gS = G(); box(82, 86, 19, 7, 7, 3, M.leather, { g: gS }); box(89, 86, 19, 2.5, 7, 10, M.leather, { g: gS }); box(82, 96, 19, 7, 7, 3, M.leather, { g: gS }); box(89, 96, 19, 2.5, 7, 10, M.leather, { g: gS });
    cyl('x', 89.5, 25, 77, 2.8, 1, M.black, { g: G() });
    const gC = G(), th = 1.6;
    for (const [x, y] of [[77, 83.5], [77, 103], [97, 83.5], [97, 103]]) box(x, y, 19, th, th, 20, M.orange, { g: gC });
    box(77, 83.5, 38.4, 21.6, th, th, M.orange, { g: gC }); box(77, 103, 38.4, 21.6, th, th, M.orange, { g: gC });
    box(77, 83.5, 38.4, th, 21.1, th, M.orange, { g: gC }); box(97, 83.5, 38.4, th, 21.1, th, M.orange, { g: gC });
    cyl('x', 94, 23, 114, 7, 4, M.rubber, { g: G() }); cyl('x', 94, 23, 118, 3, 0.8, M.steel, { g: G() });
    // wheels: front-near one is off (it lies on the floor), brake disc on a jack stand
    for (const [x, y, hub] of [[66, 77, 0], [104, 77, 0], [104, 105, 1]]) { cyl('y', x, 9, y, 9, 6, M.rubber, { g: G() }); if (hub) cyl('y', x, 9, y + 6, 4, 1.2, M.steel, { g: G() }); }
    cyl('y', 66, 9, 104, 5, 2, M.steel, { g: G() }); box(63, 103, 0, 5, 4, 5, M.red, { g: G() });
    cyl('z', 77, 124, 0, 9, 6, M.rubber, { g: G() }); cyl('z', 77, 124, 6, 5.5, 0.4, M.black, { g: G() }); cyl('z', 77, 124, 6, 3.5, 0.9, M.steel, { g: G() });
    // engine hoist with the engine block hanging over the open bay
    const gH = G();
    box(38, 92, 0, 3, 3, 46, M.red, { g: gH }); box(38, 92, 44, 30, 3, 3, M.red, { g: gH }); box(30, 84, 0, 3, 20, 2.5, M.red, { g: gH }); box(30, 92, 0, 20, 3, 2.5, M.red, { g: gH });
    S.line3([66, 93.5, 44], [66, 93.5, 34], '#4a4a5a');
    const gE = G(); box(60, 88, 24, 12, 12, 10, M.dark, { g: gE }); for (let k = 0; k < 3; k++) cyl('z', 63 + k * 3, 94, 34, 1.3, 1.5, M.steel, { g: gE }); cyl('x', 90, 28, 72, 2, 3, M.copper, { g: gE });
    // tool cart, tyre stack, work lamp, oil drum
    g = G(); box(40, 120, 3, 14, 9, 10, M.red, { g }); box(39.5, 119.5, 13, 15, 10, 1.5, M.red, { g }); for (const [x, y] of [[41, 121], [52, 121], [41, 127], [52, 127]]) cyl('z', x, y, 0, 1.2, 3, M.black, { g });
    box(42, 121, 14.5, 4, 3, 2, M.steel, { g: G() }); box(48, 122, 14.5, 4, 6, 1, M.yellow, { g: G() });
    { const gT = G(), tyre = { ramp: M.rubber.ramp, tex: i => i.f === 3 ? ((i.lz % 5 < 1 || i.lz % 5 > 4.2) ? -0.2 : (Math.floor(Math.atan2(i.n[1], i.n[0]) * 6) & 1 ? 0.06 : 0)) : 0 }; for (let k = 0; k < 3; k++) cyl('z', 128, 136, k * 5, 8, 5, tyre, { g: gT }); cyl('z', 128, 136, 15, 4.2, 0.2, M.black, { g: gT, mat: undefined }); S.prims[S.prims.length - 1].mat = { ramp: ['#0c0a12', '#1a1622'], emit: 0, noOl: true }; }
    sph(97.8, 104, 41.6, 1.6, M.bulb, { cast: false });
    cyl('z', 134, 112, 0, 6, 15, M.water, { g: G() }); cyl('z', 134, 112, 15, 6, 0.8, M.dark, { g: G() });
    // ---------- stairs and the mezzanine ----------
    S.stairs(160, 0, 0, '-x', 8, 6, 4.5, 20, M.plank);
    for (let k = 0; k < 8; k += 2) { const x = 160 - (k + 0.5) * 6, z = (8 - k) * 4.5; box(x - 0.8, 19, z, 1.6, 1.6, 12, M.steel, { g: G() }); }
    S.line3([113, 19.8, 21], [157, 19.8, 48], '#e8eef4'); S.line3([113, 20.8, 20.5], [157, 20.8, 47.5], '#5a6070');
    const gM = G(); box(160, 0, 32, 120, 64, 4, M.plank, { g: gM }); box(160, 62, 28, 120, 2, 4, M.dark, { g: gM });
    for (const x of [160, 218, 277]) box(x, 61, 0, 3, 3, 28, M.dark, { g: G() });
    S.rail(162, 63.5, 279, 63.5, 36, 11, M.steel, { step: 13, mid: true }); S.rail(161.5, 24, 161.5, 63.5, 36, 11, M.steel, { step: 13, mid: true });
    g = G(); box(196, 3, 36, 40, 15, 9, M.metal, { g }); box(204, 3, 45, 24, 8, 13, M.radar, { g: G() }); M.radar.ramp = R6('#3a4250', '#0c0e1a', '#c8d8e0');
    cyl('z', 216, 27, 36, 3, 6, M.dark, { g: G() });
    box(250, 2, 36, 14, 12, 30, M.rack, { g: G() });
    box(166, 0, 48, 28, 1, 20, M.map, { g: G() });
    cyl('z', 238, 9, 45, 0.8, 8, M.dark, { g: G() }); sph(238, 10, 53.5, 2, M.bulb, { cast: false });
    box(166, 40, 36, 12, 12, 10, M.crate, { g: G() }); box(264, 34, 36, 13, 14, 12, M.olive, { g: G() }); box(196, 6, 45, 5, 4, 2, M.cream, { g: G() }); cyl('z', 232, 12, 45, 1.3, 2.5, M.white, { g: G() });
    // antenna dish on top of the back wall
    cyl('z', 236, -4, 84, 1, 14, M.steel, { g: G() }); cyl('y', 236, 100, -7, 7, 2, M.white, { g: G() }); S.line3([236, -2, 100], [236, 4, 100], '#c8d2dc');
    // under the mezzanine: shelves of parts, a second bench, a tube light, barrels
    g = G(); for (const x of [166, 196, 226]) box(x, 1, 0, 2, 12, 30, M.wood, { g }); for (const z of [9, 19, 29]) box(166, 1, z, 62, 12, 1.5, M.wood, { g });
    const items = [M.red, M.olive, M.water, M.yellow, M.crate, M.steel, M.cream];
    for (const z of [0.8, 10.5, 20.5]) for (let x = 169; x < 224;) { const w = 4 + (r() * 7 | 0), h = 3 + (r() * 5 | 0); if (r() < 0.82) box(x, 2 + r() * 3, z, w, 6 + r() * 3, h, items[(r() * items.length) | 0], { g: G() }); x += w + 1 + (r() * 3 | 0); }
    g = G(); box(236, 1, 13, 40, 12, 2, M.wood, { g }); box(237, 2, 0, 2, 2, 13, M.dark, { g }); box(273, 2, 0, 2, 2, 13, M.dark, { g }); box(244, 3, 15, 7, 6, 4, M.steel, { g: G() }); box(258, 2, 15, 12, 8, 3, M.water, { g: G() });
    box(200, 28, 30.4, 32, 2, 1.4, M.bulb, { cast: false, g: G() });
    cyl('z', 266, 50, 0, 6, 17, M.red, { g: G() }); cyl('z', 252, 52, 0, 6, 17, M.water, { g: G() });
    // ---------- cargo corner (right) ----------
    box(212, 118, 0, 18, 18, 16, M.crate, { g: G() }); box(230, 118, 0, 18, 18, 16, M.crate, { g: G() }); box(217, 120, 16, 16, 14, 14, M.crate, { g: G() });
    box(250, 96, 0, 26, 15, 10, M.olive, { g: G() }); box(253, 98, 10, 20, 11, 8, M.olive, { g: G() }); box(214, 84, 0, 24, 14, 10, M.olive, { g: G() });
    cyl('z', 262, 150, 0, 7, 18, M.water, { g: G() }); cyl('z', 247, 160, 0, 7, 18, M.red, { g: G() }); cyl('z', 262, 150, 18, 7, 0.8, M.dark, { g: G() }); cyl('z', 247, 160, 18, 7, 0.8, M.dark, { g: G() });
    g = G(); box(206, 144, 0, 28, 20, 3, M.wood, { g }); for (const [y, z] of [[148, 6], [156, 6], [152, 11]]) cyl('x', y, z, 208, 3.5, 22, M.cream, { g: G() });
    // ---------- lounge: rug, sofa, low table, floor lamp, radio ----------
    box(118, 172, 0, 70, 52, 0.7, M.rug, { noContact: true, g: G() });
    const gSo = G(); box(126, 160, 0, 48, 12, 7, M.sofa, { g: gSo }); box(126, 155, 0, 48, 5, 16, M.sofa, { g: gSo }); box(121, 155, 0, 5, 17, 11, M.sofa, { g: gSo }); box(174, 155, 0, 5, 17, 11, M.sofa, { g: gSo });
    g = G(); box(140, 186, 4, 26, 14, 2, M.wood, { g }); for (const [x, y] of [[141, 187], [163, 187], [141, 197], [163, 197]]) box(x, y, 0, 2, 2, 4, M.dark, { g });
    box(144, 189, 6, 10, 7, 0.6, M.map, { g: G() }); cyl('z', 159, 190, 6, 1.4, 2.5, M.red, { g: G() }); cyl('z', 160, 196, 6, 1.4, 2.5, M.white, { g: G() });
    cyl('z', 186, 160, 0, 0.8, 26, M.dark, { g: G() }); cyl('z', 186, 160, 25, 4.8, 6, M.lampshade, { g: G(), cast: false });
    box(106, 160, 0, 12, 12, 10, M.crate, { g: G() }); box(108, 162, 10, 8, 6, 5, M.red, { g: G() }); S.line3([115, 163, 15], [119, 160, 26], '#c8d2dc');
    cyl('z', 192, 222, 0, 4, 5, M.leather, { g: G() }); sph(192, 222, 10, 6, M.plant, { g: G() }); sph(190, 220, 15, 4, M.plant, { g: G() });
    // ---------- kitchen corner (front-left) ----------
    box(0, 136, 0, 14, 13, 28, M.fridge, { g: G() });
    g = G(); box(0, 150, 0, 14, 82, 12, M.wood, { g, mat: undefined }); S.prims[S.prims.length - 1].mat = { ramp: M.wood.ramp, tex: i => (i.f === 1 && (i.ly % 13 < 0.8 || Math.abs(i.lz - 9) < 0.6)) ? -0.2 : 0 };
    box(0, 149, 12, 15, 83, 1.5, M.counter, { g });
    box(3, 200, 12.4, 9, 12, 1.3, M.steel, { g: G() }); box(1, 205, 13.5, 1.5, 1.5, 5, M.steel, { g: G() });
    g = G(); box(0, 156, 32, 7, 64, 1.5, M.wood, { g }); for (let y = 158; y < 218; y += 5) { const k = (y / 5) % 3 | 0; cyl('z', 3.5, y + 1.5, 33.5, 1.8, 3 + k, [M.copper, M.cream, M.red][k], { g: G() }); }
    box(0, 156, 44, 7, 64, 1.5, M.wood, { g }); for (let y = 158; y < 216; y += 7) box(1, y, 45.5, 5, 5, 6, M.books, { g: G() });
    g = G(); box(26, 176, 0, 12, 26, 12, M.counter, { g }); box(26.5, 177, 12, 11, 20, 1, M.stove, { g });
    cyl('z', 32, 182, 13, 3.4, 4, M.pot, { g: G() });
    cyl('z', 38, 218, 9, 8, 1.5, M.wood, { g: G() }); cyl('z', 38, 218, 0, 1.2, 9, M.dark, { g: G() });
    cyl('z', 26, 224, 0, 3, 6, M.wood, { g: G() }); cyl('z', 52, 212, 0, 3, 6, M.wood, { g: G() });
    cyl('z', 35, 216, 10.5, 2, 0.6, M.white, { g: G() }); cyl('z', 41, 221, 10.5, 1.3, 2.5, M.cream, { g: G() }); sph(40, 214, 11.5, 1.6, M.orange, { g: G() });
    S.line3([38, 218, 84], [38, 218, 51], '#2a2834'); cyl('z', 38, 218, 47, 4.2, 4, M.lampshade, { g: G(), cast: false });

    // ---------- more story props: a dirt bike on a stand, a generator feeding the rover, a sweeper bot, floor clutter ----------
    const gB = G();
    cyl('y', 152, 6, 120, 6, 3, M.rubber, { g: gB }); cyl('y', 176, 6, 120, 6, 3, M.rubber, { g: gB }); cyl('y', 152, 6, 123, 2.5, 0.8, M.steel, { g: gB }); cyl('y', 176, 6, 123, 2.5, 0.8, M.steel, { g: gB });
    box(153, 120.8, 8, 22, 1.6, 2.5, M.red, { g: gB }); box(158, 120, 11, 9, 3.2, 4, M.red, { g: gB }); box(167, 120.5, 12, 9, 2.4, 2, M.leather, { g: gB });
    box(158, 120.5, 4, 8, 2.2, 5, M.dark, { g: gB }); box(151, 121, 6, 1.6, 1.6, 12, M.steel, { g: gB }); box(150, 117, 17, 2, 9, 1.2, M.steel, { g: gB }); cyl('x', 124.5, 6, 162, 1.1, 16, M.steel, { g: gB });
    box(170, 121, 0, 2, 2, 4, M.dark, { g: G() });
    P2 = { x: 164, y: 134 };
    g = G(); box(170, 70, 0, 16, 11, 11, M.yellow, { g }); box(171, 71, 11, 14, 9, 1, M.dark, { g }); cyl('z', 182, 73, 12, 1.2, 5, M.steel, { g });
    S.line3([170, 76, 6], [116, 95, 12], '#2a2834', { sag: 5 });
    sph(96, 170, 3.6, 3.6, M.white, { g: G() }); cyl('z', 96, 170, 0, 4, 2.2, M.dark, { g: G() });
    box(118, 196, 0.7, 4, 3, 0.4, M.cream, { g: G() });

    for (let k = 0; k < 9; k++) S.line3([162 + k * 13, 65, 46], [175 + k * 13, 65, 46], '#3a2a2a', { sag: 2.2, bias: 1 });
    for (let k = 0; k <= 26; k++) { const x = 162 + k * 4.5, t = ((x - 162) % 13) / 13, z = 46 - Math.sin(t * Math.PI) * 2.2 - 1, c = k % 3 === 0 ? '#ffe880' : k % 3 === 1 ? '#ff9a4a' : '#ffd860'; S.pt(x, 65.2, z, c, 1.6); S.pt(x, 65.2, z - 0.7, c, 1.6); }
    // ---------- lights ----------
    S.sun(SUN[0], SUN[1], SUN[2], 0.85, { tint: '#ffc860', tk: 0.3 });
    S.sun(1, 0.25, -0.5, 0.5, { tint: '#ffc070', tk: 0.22, zone: (X, Y) => X < 70 && Y > 60 && Y < 150 });
    S.lamp(38, 218, 44, 54, 0.55, { tint: '#ffb050', tk: 0.26 });
    S.lamp(186, 162, 24, 66, 0.55, { tint: '#ffb050', tk: 0.26 });
    S.lamp(238, 13, 52, 40, 0.4, { tint: '#ffc060', tk: 0.2 });
    S.lamp(216, 15, 50, 22, 0.25, { tint: '#6aff9a', tk: 0.22 });
    S.lamp(215, 31, 27, 52, 0.4, { tint: '#fff0c0', tk: 0.1 });
    S.lamp(99, 107, 40, 46, 0.3, { tint: '#ffd890', tk: 0.15 });
    S.lamp(32, 182, 15, 12, 0.3, { tint: '#ff7a3a', tk: 0.35 });

    // ---------- people and the pet ----------
    const steel = (s, x, y, w, h) => s.rect(x, y, w, h, STEEL);
    const P = (o, x, y, z, ex = {}) => { const p = DK.person(o); S.sprite(p.spr, x, y, z, p.ax, p.ay, ex); if (!ex.noBlob) S.blob(x - 1, y - 1, z, 4.5, 4.5, 0.18); };
    // lifter with a barbell overhead (gym, in the window light)
    P({ pose: 'lift', top: ['#d8463a', '#a02e2e'], legs: ['#2e3450', '#1e2238'], skin: ['#c88a5e', '#9a6040'], hair: ['#1e1a24', '#0e0c14'], hairStyle: 'spike',
      prop: (s, cx, b, tb) => { s.rect(cx - 9, b + tb - 8, 20, 1, STEEL); for (const x of [cx - 10, cx - 8, cx + 8, cx + 10]) s.rect(x, b + tb - 11, 1.5 | 0 + 1, 7, '#2a2834'); } }, 30, 46, 0.8);
    // mechanic crouching at the missing wheel with a wrench
    P({ pose: 'crouch', top: ['#3a5a8a', '#28406a'], legs: ['#3a5a8a', '#28406a'], belt: '#e07a3a', hat: '#e07a3a', hatStyle: 'cap', hair: ['#7a3e24', '#4a2414'],
      prop: (s, cx, b, tb) => { s.rect(cx + 7, b + tb + 1, 1, 4, STEEL); s.rect(cx + 6, b + tb + 1, 3, 1, STEEL); } }, 60, 116, 0);
    // welder with a mask at the rover's rear
    P({ pose: 'cook', flip: true, top: ['#7a6a4a', '#5a4a34'], legs: ['#4a3e30', '#30281e'], mask: '#3a3c4c', hair: ['#2a2a34', '#14141c'],
      prop: (s, cx, b, tb) => { s.rect(cx + 6, b + tb + 2, 3, 1, '#ffe08a'); } }, 124, 96, 0);
    // radar operator on the mezzanine (seen from behind) with a headset
    P({ pose: 'type', back: true, top: ['#4a7a4a', '#305a34'], legs: ['#3a3a5a', '#262640'], hair: ['#c8783a', '#9a5428'], hairStyle: 'long',
      prop: (s, cx, b, tb, hy) => { s.rect(cx - 4, b + hy + 2, 1, 3, '#2a2834'); s.rect(cx + 4, b + hy + 2, 1, 3, '#2a2834'); s.rect(cx - 3, b + hy - 1, 7, 1, '#2a2834'); } }, 216, 29, 42, { noBlob: true });
    // cook at the island stove with a pan
    P({ pose: 'cook', flip: true, top: ['#e8dcc0', '#bfae90'], apron: '#d8463a', legs: ['#3a3a5a', '#262640'], hair: ['#2a1a14', '#140c0a'], hairStyle: 'bun', skin: ['#a86a48', '#7a4a30'],
      prop: (s, cx, b, tb) => { s.rect(cx + 5, b + tb + 2, 5, 1, '#2a2834'); s.rect(cx + 6, b + tb + 1, 4, 1, '#4a4c5c'); } }, 46, 189, 0);
    // carrier hauling a crate toward the stairs
    P({ pose: 'walk', arms: ['fwd', 'fwd'], flip: true, top: ['#e0a63a', '#b07a28'], legs: ['#4a4a6a', '#30304a'], hair: ['#5a3424', '#3a2018'], beard: true,
      prop: (s, cx, b, tb) => { s.rect(cx + 1, b + tb - 1, 10, 8, '#6a4224'); s.rect(cx + 2, b + tb, 8, 6, '#c8925a'); s.rect(cx + 2, b + tb + 2, 8, 1, '#9a6a3c'); s.rect(cx + 2, b + tb, 1, 6, '#e0b07a'); } }, 200, 98, 0);
    // a hooded crewmate on the sofa, reading a map, next to the sleeping fox
    P({ pose: 'sit', flip: true, top: ['#3e7eaa', '#2e5e86'], legs: ['#2e5e86', '#204466'], hat: '#3e7eaa', hatStyle: 'hood', scarf: '#d8402e',
      prop: (s, cx, b, tb) => { s.rect(cx + 3, b + tb + 2, 5, 4, '#f0e2b8'); s.rect(cx + 4, b + tb + 3, 2, 1, '#6a7244'); } }, 152, 167, 7, { noBlob: true });
    const fox = DK.pmap([
      '......dd....',
      '...ddoooodd.',
      '.ddoooooooodd',
      'dooookoooowwd',
      'doooooooowwwd',
      '.dwwwoooooddd',
      '..dwwwwdddd..'], { o: '#e8742a', d: '#b04a22', w: '#fff0dc', k: '#2a1a1a' }, '#2a1420');
    S.sprite(fox, 162, 208, 0.7, 7, 7, { bias: 2 }); S.blob(161, 207, 0.7, 7, 4, 0.15);
    P({ pose: 'crouch', flip: true, top: ['#8a4a9a', '#64326e'], legs: ['#2e3450', '#1e2238'], hair: ['#e8d0a0', '#b89a70'], goggles: '#3a3c4c', hairStyle: 'bun', skin: ['#f0c8a8', '#c89878'],
      prop: (s, cx, b, tb) => { s.rect(cx + 6, b + tb + 2, 1, 3, '#e8b040'); } }, P2.x, P2.y, 0);
    S.pt(96 + 2.5, 170 + 2.5, 4.6, '#7affe0', 2); S.pt(96 + 2.5, 170 + 1.2, 4.9, '#7affe0', 2);
    const clutter = [[88, 140, '#c8d2dc'], [89, 140, '#c8d2dc'], [90, 141, '#c8d2dc'], [102, 136, '#e8b040'], [140, 104, '#c8d2dc'], [141, 104, '#8a96a6'], [44, 140, '#d8402e'], [45, 140, '#d8402e'], [45, 141, '#a02e2e'], [180, 104, '#fff2cc'], [181, 104, '#fff2cc'], [181, 105, '#d8ccb0'], [120, 64, '#c8d2dc'], [86, 66, '#e8b040']];
    for (const [x, y, c] of clutter) S.pt(x, y, 0.1, c, 0.5);
    // zzz above the fox
    // ---------- particles: welding sparks, steam, dust in the window light ----------
    for (let k = 0; k < 26; k++) { const a = r() * 6.28, d = r() * 8, z = 14 + r() * 6 - d * 0.3; S.pt(116 + Math.cos(a) * d * 0.6, 96 + Math.sin(a) * d, z, r() < 0.4 ? '#ffffff' : r() < 0.6 ? '#ffe08a' : '#ff9a3a', 2); }
    for (let k = 0; k < 14; k++) { const z = 18 + k * 1.6; S.pt(32 + Math.sin(k * 0.9) * 1.6, 182 + Math.cos(k * 0.7), z, k % 3 ? '#f4f0e8' : '#ffffff', 1); }
    for (let k = 0; k < 70; k++) { const w = S.wins[k % 2], t = r(), zw = w[2] + r() * (w[3] - w[2]), xw = w[0] + r() * (w[1] - w[0]), z = zw * (1 - t); S.pt(xw + SUN[0] * (zw - z) / -SUN[2], -3 + (zw - z) / -SUN[2], z, r() < 0.5 ? '#fff6d8' : '#ffe8a8', 0.2); }
    // ---------- light shafts: a sparse dithered haze inside each window's light prism (before sprites) ----------
    S.posts.push((pb, S) => {
      const hull = pts => { pts.sort((a, b) => a[0] - b[0] || a[1] - b[1]); const cr = (o, a, b) => (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]); const lo = [], up = []; for (const p of pts) { while (lo.length >= 2 && cr(lo[lo.length - 2], lo[lo.length - 1], p) <= 0) lo.pop(); lo.push(p); } for (const p of pts.slice().reverse()) { while (up.length >= 2 && cr(up[up.length - 2], up[up.length - 1], p) <= 0) up.pop(); up.push(p); } return lo.slice(0, -1).concat(up.slice(0, -1)); };
      for (const [a, b, z1, z2] of S.wins) { const fz = a > 150 ? 36 : 0;
        const pts = [];
        for (const x of [a, b]) for (const z of [z1, z2]) { pts.push(S.proj(x, -4, z)); pts.push(S.proj(x + SUN[0] * (z - fz) / -SUN[2], -4 + (z - fz) / -SUN[2], fz)); }
        const hp = hull(pts), tmp = new PB(S.BW, S.BH); tmp.poly(hp, '#ffffff');
        for (let i = 0; i < tmp.d.length; i++) {
          if (!tmp.d[i] || S.id[i] < 0) continue; const px = i % S.BW, py = (i / S.BW) | 0;
          if (BAYER[py & 3][px & 3] > 2) continue;
          const k = S.kidx[i]; if (k < 0) continue; const R = (S.rampOf && S.rampOf.get(i)) || S.prims[S.id[i]].mat.ramp;
          pb.d[i] = c32(R[Math.min(R.length - 1, k + 1)]);
        }
      }
    });
  },
  part3(S, M, pb, r) {
    // ---------- label card ----------
    const C = { ol: '#120e1e', rim: '#e8d8b0', bg: '#262a50', hi: '#383c6c', lo: '#1c1e3c' };
    const LX = 8, LY = 316, LW = 186, LH = 36;
    DK.panel(pb, LX, LY, LW, LH, C);
    DK.text5(pb, '28 · ISOMETRIC PIXEL DIORAMA', LX + 6, LY + 6, '#fff2cc', '#120e1e');
    [M.floor.ramp[3], M.brick.ramp[3], M.teal.ramp[3], M.orange.ramp[3], '#ffe8a8', '#1a1f3e'].forEach((c, k) => { const x = LX + 7 + k * 15, y = LY + 19; pb.rect(x - 1, y - 1, 14, 11, C.ol); pb.rect(x, y, 12, 9, c); });
  },
};
