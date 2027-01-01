// r02 Roguevania action (recipe showpiece) — "3D-to-pixel": crisp 480x270 x4 pixel art whose shapes read like 3D models
// rendered to pixels: hard 3-4 band form shading, no black lines (only selective dark edges), strong coloured rim lights,
// glowing VFX. Biome: the Rotwater Cells, an overgrown prison sewer lit by toxic green water and amber lanterns.
// Our own hero: a hooded prisoner with a glowing cyan head-gem, mid dodge-roll. Our own foes: the Sludge Jailer and a Grate Ghoul.
GENRES['02'] = {
  draw(ctx) {
    const w = 480, h = 270, r = RNG(2202);
    const R = {
      void: ['#05080a', '#0a1014', '#0f181c'],
      teal: ['#132226', '#1b3034', '#254044', '#305450', '#3f6a62'],
      brick: ['#161c1e', '#222a2c', '#30393a', '#41504c', '#566a60', '#72887a'],
      tox: ['#0c3418', '#156222', '#26a032', '#5ee048', '#b8ff74', '#efffd0'],
      iron: ['#191616', '#2e2624', '#463a34', '#64564a', '#8a7a66'],
      rust: ['#3a1c12', '#64301a', '#8e4a22', '#b86a30'],
      amber: ['#4e2206', '#8c420a', '#cc6e10', '#ffa422', '#ffd660', '#fff2c0'],
      red: ['#360810', '#66101a', '#a41c22', '#e43428', '#ff785a', '#ffd2c4'],
      vio: ['#160f26', '#281c48', '#40306e', '#5e4a9a', '#8a72c8', '#b8a4ee'],
      cyan: ['#0a3e4c', '#14889c', '#46e0f4', '#c8fcff'],
      mauve: ['#24161e', '#40263a', '#64405a', '#8c6478', '#b8909c'],
      pale: ['#2a2a2c', '#4a4c48', '#767a6c', '#a8ac96', '#d8dcc2'],
      leather: ['#1c1210', '#33221a', '#4e3424', '#6e4a30'],
      steel: ['#22282e', '#3c4650', '#62707a', '#98a8b0', '#dce8ec'],
      gold: ['#6a4a0a', '#b88a14', '#f0c830', '#fff07a'],
      wlit: ['#3a3026', '#5a4834', '#82663e', '#b08a50'],
      glit: ['#1c3a2a', '#2a5a3a', '#3e7c4a'],
    };
    const PAL = Object.values(R).flat();
    const pb = new PB(w, h);
    const WHITE = '#ffffff';

    // ---------- helpers ----------
    const M = new PB(w, h); let bb = [0, 0, 0, 0];
    M.rect = (x, y, ww, hh, col = WHITE) => PB.prototype.rect.call(M, x, y, ww, hh, col);
    function mask(fn) {
      M.d.fill(0); fn(M);
      let x0 = w, y0 = h, x1 = -1, y1 = -1;
      for (let y = 0; y < h; y++) { const o = y * w; for (let x = 0; x < w; x++) if (M.d[o + x]) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; y1 = y; } }
      bb = [x0, y0, x1, y1]; return M;
    }
    // hard-band form shading (the "rendered 3D model" look): band = where the pixel sits between the lit and the shadow edge
    function sh(dst, ramp, fn, o = {}) {
      const m = mask(fn); const lx = o.lx ?? -0.55, ly = o.ly ?? -0.84, max = o.max ?? 30, n = ramp.length, bias = o.bias ?? 0, span = o.span ?? 1.15;
      const [x0, y0, x1, y1] = bb;
      for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) {
        if (!m.d[y * w + x]) continue;
        let a = 0; while (a < max && m.get(Math.round(x + lx * (a + 1)), Math.round(y + ly * (a + 1)))) a++;
        let b = 0; while (b < max && m.get(Math.round(x - lx * (b + 1)), Math.round(y - ly * (b + 1)))) b++;
        let t = (b + 0.5) / (a + b + 1); t = Math.max(0, Math.min(0.999, 0.5 + (t - 0.5) * span + bias));
        const k = Math.min(n - 1, Math.floor(t * n));
        dst.px(x, y, ramp[k]);
      }
      if (o.spec) { const [sx, sy, col] = o.spec; dst.px(sx, sy, col); }
      return m;
    }
    function limb(m, x1, y1, x2, y2, r1, r2 = r1) {
      const n = Math.ceil(Math.hypot(x2 - x1, y2 - y1) * 2) + 1;
      for (let i = 0; i <= n; i++) { const t = i / n; m.disc(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t, r1 + (r2 - r1) * t, WHITE); }
    }
    const bay = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    function lightPass(fn, col, amt, layer = pb) {
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const s = fn(x, y); if (s <= 0) continue;
        const v = layer.d[y * w + x]; if (!v) continue;
        if (bay(x, y) < s) layer.d[y * w + x] = c32(mix(hex32(v), col, amt));
      }
    }
    // banded light pool: 3 hard rings (no speckle), 1 px dithered seam between rings
    const glowPool = (cx, cy, rad, col, str, amt = 0.32, sy = 1, layer = pb) => {
      for (let y = Math.max(0, Math.floor(cy - rad * sy)); y < Math.min(h, cy + rad * sy + 1); y++) for (let x = Math.max(0, Math.floor(cx - rad)); x < Math.min(w, cx + rad + 1); x++) {
        const d = Math.hypot(x + 0.5 - cx, (y + 0.5 - cy) / sy) / rad; if (d >= 1) continue;
        const f = (1 - d) * 3; let k = Math.floor(f); if (f - k < 0.12 && ((x + y) & 1)) k--; if (k < 0) continue;
        const v = layer.d[y * w + x]; if (!v) continue;
        const hx = hex32(v), [rr, gg, b2] = rgbOf(hx), lum = (rr * 0.3 + gg * 0.55 + b2 * 0.15) / 255;
        layer.d[y * w + x] = c32(mix(hx, col, amt * str * (k + 1) / 3 * Math.min(1, Math.max(0.15, (lum - 0.06) * 4))));
      }
    };
    function otext(dst, s, x, y, col, out, sc = 1) {
      for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [1, 1], [-1, 1], [1, -1]]) ptext(dst, s, x + dx, y + dy, out, sc);
      ptext(dst, s, x, y, col, sc);
    }
    // bevelled block: light top/left edge, dark bottom/right edge (reads as a lit 3D brick)
    function block(dst, x, y, bw, bh, ramp, k = 2) {
      dst.rect(x, y, bw, bh, ramp[k]);
      dst.rect(x, y, bw, 1, ramp[k + 1]); dst.rect(x, y, 1, bh, ramp[k + 1]);
      dst.rect(x, y + bh - 1, bw, 1, ramp[k - 1]); dst.rect(x + bw - 1, y, 1, bh, ramp[k - 1]);
      dst.px(x, y, ramp[Math.min(ramp.length - 1, k + 2)]);
    }

    const GY = 208;          // where feet stand
    const FT = 203, FF = 213, CH = 226; // walkway top, walkway front face, channel top

    // ---------- 1. the far tunnel (deep, cool, low contrast) ----------
    pb.vgrad(0, 0, w, CH, [R.void[0], R.void[1], R.teal[0], R.teal[1]]);
    // receding arches toward a vanishing point
    const VX = 282, VY = 150;
    for (let k = 4; k >= 1; k--) {
      const s = 0.22 + k * 0.17, cols = [R.void[2], R.teal[0], R.teal[1], R.teal[2]];
      const hw = 124 * s, ax = VX, ay = VY - (VY - 40) * s, rise = 34 * s, bot = VY + (GY - VY) * s;
      for (let y = Math.floor(ay - rise - 8 * s); y < bot; y++) for (let x = Math.floor(ax - hw - 10 * s); x <= ax + hw + 10 * s; x++) {
        const dx = (x + 0.5 - ax) / hw; const inner = y > ay - Math.sqrt(Math.max(0, 1 - dx * dx)) * rise && Math.abs(dx) <= 1;
        const dxo = (x + 0.5 - ax) / (hw + 8 * s); const outer = y > ay - 8 * s - Math.sqrt(Math.max(0, 1 - dxo * dxo)) * (rise + 6 * s) && Math.abs(dxo) <= 1;
        if (outer && !inner) pb.px(x, y, ((x * 3 + y) % 7 === 0) ? cols[Math.max(0, 4 - k - 1)] : cols[Math.min(3, 4 - k)]);
      }
    }
    // far channel glow + haze
    for (let y = 150; y < CH; y++) for (let x = 150; x < 420; x++) {
      const t = (y - 150) / 70; const near = Math.abs(x - VX) < 30 + (y - 150) * 1.6;
      if (near && y > 165 && bay(x, y) < t * 0.5) pb.px(x, y, t > 0.7 ? R.tox[1] : R.tox[0]);
    }
    // toxic outflow pipe in the far wall, pouring a glowing fall
    const PX = 374, PY = 108;
    for (let y = PY; y < CH; y++) for (let x = PX - 10; x <= PX + 10; x++) {
      const u = (x - PX) / 10, wob = Math.sin(y * 0.35 + x * 0.9) > 0.55;
      let col = Math.abs(u) > 0.8 ? R.tox[2] : Math.abs(u) > 0.45 ? R.tox[3] : R.tox[4];
      if (wob && Math.abs(u) < 0.6) col = R.tox[5]; if (wob && Math.abs(u) > 0.8) col = R.tox[3];
      pb.px(x, y, col);
    }
    sh(pb, [R.iron[0], R.rust[0], R.rust[1], R.rust[2], R.rust[3]], m => m.rect(PX - 11, 20, 22, PY - 26), { lx: -1, ly: 0, span: 1.3 });
    for (const by of [34, 62, 88]) sh(pb, [R.iron[1], R.iron[2], R.iron[3], R.iron[4]], m => m.rect(PX - 13, by, 26, 4), { lx: -1, ly: -0.5 });
    for (const by of [34, 62, 88]) for (const bx of [PX - 9, PX - 1, PX + 7]) pb.px(bx, by + 1, R.iron[4]);
    sh(pb, [R.iron[0], R.rust[1], R.rust[2], R.rust[3]], m => m.ell(PX, PY - 6, 14, 7, WHITE), { lx: -0.5, ly: -0.9 });
    pb.ell(PX, PY - 5, 10.5, 4.5, R.void[0]); pb.ell(PX, PY - 3, 10, 2.5, R.tox[2]); pb.rect(PX - 9, PY - 2, 18, 1, R.tox[4]);
    glowPool(PX, 160, 56, R.tox[3], 1, 0.3, 1.5);

    // ---------- 2. the big vault: brick arch + walls + pillars (mid plane) ----------
    const AX = 280, AHW = 124, AY = 46, ARISE = 34, ATH = 12;
    const archIn = (x, y) => { const dx = (x + 0.5 - AX) / AHW; return Math.abs(dx) <= 1 && y >= AY - Math.sqrt(Math.max(0, 1 - dx * dx)) * ARISE; };
    const archOut = (x, y) => { const dx = (x + 0.5 - AX) / (AHW + ATH); return Math.abs(dx) <= 1 && y >= AY - ATH - Math.sqrt(Math.max(0, 1 - dx * dx)) * (ARISE + 2); };
    const wall = new PB(w, h);
    for (let y = 0; y < GY - 4; y++) for (let x = 0; x < w; x++) {
      if (archIn(x, y) && x > 156 && x < 404) continue;
      if (archOut(x, y) && x > 144 && x < 416 && y < AY + 2) {
        // voussoirs: radial bricks
        const ang = Math.atan2((y + 0.5 - AY) / ARISE, (x + 0.5 - AX) / AHW); const seg = Math.floor(ang / (Math.PI / 26));
        const dx = (x + 0.5 - AX) / AHW, inEdge = y - (AY - Math.sqrt(Math.max(0, 1 - dx * dx)) * ARISE);
        const edge = Math.abs(Math.sin(ang * 26 / 2 * 2)) < 0.12;
        let col = seg & 1 ? R.brick[3] : R.brick[2];
        if (inEdge > -2) col = R.brick[4];
        if (edge) col = R.brick[1];
        wall.px(x, y, col);
        continue;
      }
      wall.px(x, y, R.brick[0]);
    }
    // bevelled bricks on the walls (left and right of the vault, and above it)
    for (let y = 0; y < GY - 4; y += 8) {
      const off = ((y / 8) & 1) * 9;
      for (let x = -off; x < w; x += 18) {
        const cx = x + 9, cy = y + 4;
        if (wall.get(cx, cy) !== c32(R.brick[0])) continue;
        const far = cx > 160 && cx < 400;
        const rv = r(); if (rv < 0.05) { wall.rect(x + 1, y + 1, 17, 7, R.void[1]); continue; }
        block(wall, x + 1, y + 1, 17, 7, rv < 0.2 ? [R.brick[0], R.teal[0], R.teal[1], R.teal[2], R.teal[3]] : R.brick, far ? 1 : (y < 30 || cx < 30 || cx > 450 ? 1 : 2));
        if (rv > 0.85) { wall.px(x + 4, y + 3, R.brick[0]); wall.px(x + 5, y + 4, R.brick[0]); wall.px(x + 6, y + 4, R.brick[0]); }
        if (r() < 0.25) wall.px(x + 3 + r() * 12, y + 2 + r() * 4, R.brick[1]);
      }
    }
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const v = wall.d[y * w + x]; if (!v) continue; const e = Math.min(1, Math.max(0, 1 - y / 80) + Math.max(0, (Math.abs(x - 240) - 160) / 80)); const k = Math.floor(e * 3 + (bay(x, y) - 0.5) * 0.3); if (k > 0) wall.d[y * w + x] = c32(mix(hex32(v), R.void[0], k * 0.2)); }
    pb.draw(wall);
    // pillars that carry the vault: 3D shaded with iron bands
    const PIL = [[128, 156], [404, 432]];
    for (const [x0, x1] of PIL) {
      sh(pb, [R.brick[1], R.brick[2], R.brick[3], R.brick[4], R.brick[5]], m => m.rect(x0, 30, x1 - x0, GY - 30), { lx: -1, ly: 0, span: 1.3 });
      for (let y = 34; y < GY; y += 9) for (let x = x0; x < x1; x++) pb.px(x, y, mix(hex32(pb.get(x, y)), R.void[0], 0.45));
      for (const by of [70, 150]) sh(pb, [R.iron[1], R.iron[2], R.iron[3], R.iron[4]], m => m.rect(x0 - 2, by, x1 - x0 + 4, 5), { lx: -1, ly: -0.6 });
      for (const by of [70, 150]) for (let x = x0; x < x1; x += 6) pb.px(x + 2, by + 2, R.iron[4]);
      // capital ledge
      sh(pb, [R.brick[2], R.brick[3], R.brick[4], R.brick[5]], m => m.rect(x0 - 5, 30, x1 - x0 + 10, 7), { lx: -0.8, ly: -0.6 });
    }
    // prison cell door in the left wall (glowing toxic interior, bars)
    const DX0 = 46, DX1 = 100, DY0 = 150;
    for (let y = DY0 - 6; y < GY - 4; y++) for (let x = DX0 - 5; x < DX1 + 5; x++) pb.px(x, y, (x < DX0 - 3 || y < DY0 - 4) ? R.brick[4] : R.brick[0]);
    for (let y = DY0; y < GY - 4; y++) for (let x = DX0; x < DX1; x++) { const t = (y - DY0) / 54; pb.px(x, y, bay(x, y) < t * 0.8 ? R.tox[1] : R.tox[0]); }
    glowPool(73, 190, 34, R.tox[3], 1, 0.3, 0.9);
    for (let x = DX0 + 3; x < DX1; x += 7) sh(pb, [R.iron[0], R.iron[2], R.iron[3], R.iron[4]], m => m.rect(x, DY0, 3, GY - 4 - DY0), { lx: -1, ly: 0 });
    sh(pb, [R.iron[1], R.iron[2], R.iron[3], R.iron[4]], m => { m.rect(DX0 - 1, DY0, DX1 - DX0 + 2, 3); m.rect(DX0 - 1, 180, DX1 - DX0 + 2, 3); }, { lx: -0.4, ly: -1 });
    // a skeletal arm through the bars
    pb.line(79, 186, 86, 194, R.pale[3]); pb.line(80, 186, 87, 194, R.pale[2]); pb.rect(86, 194, 3, 2, R.pale[3]); pb.px(89, 196, R.pale[3]); pb.px(87, 197, R.pale[3]);
    // ledge above the cell for the ghoul (broken stone outcrop on a rusty bracket)
    const LX0 = 34, LX1 = 116, LY = 132;
    sh(pb, [R.brick[1], R.brick[2], R.brick[3], R.brick[4], R.brick[5]], m => m.poly([[LX0, LY], [LX1, LY], [LX1 + 3, LY + 4], [LX1 - 4, LY + 9], [LX0 + 30, LY + 10], [LX0 + 14, LY + 7], [LX0, LY + 6]], WHITE), { lx: -0.3, ly: -1, span: 1.4 });
    sh(pb, [R.rust[0], R.rust[1], R.rust[2], R.rust[3]], m => { limb(m, 104, LY + 9, 112, LY + 24, 1.6); limb(m, 112, LY + 24, 126, LY + 26, 1.6); });
    for (let i = 0; i < 6; i++) { pb.px(LX0 + 8 + i * 13, LY + 8 + (i % 2), R.tox[2]); pb.px(LX0 + 8 + i * 13, LY + 10 + (i % 3), R.tox[3]); }

    // hanging cage with a skeleton (mid-far), chains
    sh(pb, [R.iron[0], R.iron[1], R.iron[2]], m => { for (let y = 0; y < 30; y += 3) { m.rect(306, y, 2, 2); m.rect(307, y + 1, 1, 2); } });
    const cageCx = 307, cageY = 30;
    for (let y = cageY; y < cageY + 30; y++) for (let x = cageCx - 12; x <= cageCx + 12; x++) {
      const u = (x - cageCx) / 12, top = cageY + 6 - Math.sqrt(Math.max(0, 1 - u * u)) * 6;
      if (y < top) continue;
      if (((x - cageCx + 12) % 5 === 0) || y === cageY + 29 || y === cageY + 14 || Math.abs(y - top) < 0.8) pb.px(x, y, Math.abs(u) > 0.6 ? R.iron[1] : u < 0 ? R.iron[3] : R.iron[2]);
    }
    pb.disc(cageCx - 2, cageY + 18, 3, R.pale[1]); pb.px(cageCx - 3, cageY + 18, R.void[0]); pb.px(cageCx - 1, cageY + 18, R.void[0]); pb.line(cageCx - 2, cageY + 21, cageCx + 3, cageY + 28, R.pale[1]);

    // moss and vines hanging from the vault
    const vine = (x, y0, len, sway) => { for (let i = 0; i < len; i++) { const x1 = x + Math.sin(i * 0.25 + sway) * 2; pb.px(x1, y0 + i, i % 5 === 0 ? R.tox[1] : R.teal[2]); if (i % 4 === 1) { pb.px(x1 + 1, y0 + i, R.tox[2]); pb.px(x1 - 1, y0 + i + 1, R.teal[3]); } } };
    for (const [x, y, l] of [[150, 30, 40], [163, 26, 24], [176, 18, 52], [198, 14, 18], [338, 12, 30], [352, 16, 46], [366, 20, 20], [392, 28, 56], [412, 32, 34], [118, 0, 60], [440, 0, 44]]) vine(x, y, l, x * 0.1);
    for (let i = 0; i < 220; i++) { const x = 144 + r() * 272, dx = (x + 0.5 - AX) / AHW; if (Math.abs(dx) > 1) continue; const y = AY - Math.sqrt(1 - dx * dx) * ARISE - ATH + r() * 6; pb.px(x, y, r() < 0.4 ? R.tox[2] : r() < 0.5 ? R.tox[1] : R.teal[3]); }

    // ---------- 3. walkway: perspective slab, mossy front face, toxic channel ----------
    for (let y = FT; y < FF; y++) for (let x = 0; x < w; x++) {
      const X = VX + (x + 0.5 - VX) * ((FF - VY) / (y + 0.5 - VY));
      const ix = Math.floor(X / 26), row = y < FT + 4 ? 0 : 1;
      let col = ((ix + row) & 1) ? R.brick[2] : R.brick[3];
      if (Math.abs(X - ix * 26) < 0.9 || y === FT + 4) col = R.brick[1];
      if (y === FT) col = R.brick[1];
      pb.px(x, y, col);
    }
    for (let y = FF; y < CH; y++) for (let x = 0; x < w; x++) {
      const row = Math.floor((y - FF) / 7), off = (row & 1) * 12, lx = (x + off) % 24, ly = (y - FF) % 7;
      let col = R.brick[2];
      if (ly === 0 || lx === 0) col = R.brick[0]; else if (ly === 1 || lx === 1) col = R.brick[3]; else if (ly === 6 || lx === 23) col = R.brick[1];
      if (y === FF) col = R.brick[4];
      pb.px(x, y, col);
    }
    // moss tufts on the lip and slime drips down the face
    for (let x = 0; x < w; x++) { if (Math.sin(x * 0.13) + Math.sin(x * 0.37) > 0.6) { pb.px(x, FF, R.tox[2]); pb.px(x, FF + 1, R.tox[1]); if (r() < 0.3) pb.px(x, FT + 9, R.tox[1]); } }
    for (let i = 0; i < 22; i++) { const x = r() * w | 0, l = 3 + r() * 8 | 0; for (let k = 0; k < l; k++) pb.px(x, FF + 1 + k, k === l - 1 ? R.tox[4] : R.tox[2]); }
    // toxic channel: glowing water with ripples and reflections
    for (let y = CH; y < h; y++) for (let x = 0; x < w; x++) {
      const t = (y - CH) / (h - CH);
      let col = bay(x, y) < 0.55 + t * 0.6 ? R.tox[0] : R.tox[1];
      if (y === CH) col = R.tox[3]; if (y === CH + 1) col = R.tox[2];
      const rip = Math.sin(x * 0.11 + y * 1.7) + Math.sin(x * 0.033 - y * 0.6) * 0.9;
      if (rip > 1.45) col = R.tox[2]; if (rip > 1.75) col = R.tox[3]; if (rip > 1.92) col = R.tox[4];
      if (t > 0.3 && bay(x, y) < (t - 0.3) * 1.5) col = rip > 1.6 ? R.tox[1] : R.void[2];
      pb.px(x, y, col);
    }
    // waterfall reflection + foam where the far fall meets the channel
    for (let y = CH; y < h; y += 2) { const len = 10 - (y - CH) / 6; for (let x = PX - len; x < PX + len; x++) if (Math.sin(x * 0.7 + y) > 0) pb.px(x, y, R.tox[4]); }
    // dark floating debris
    for (const [x, y, l] of [[60, 240, 7], [250, 256, 5], [430, 234, 9], [170, 262, 4]]) { pb.rect(x, y, l, 1, R.void[2]); pb.rect(x + 1, y - 1, l - 2, 1, R.iron[2]); }

    // ---------- 4. lanterns (amber key lights) and their glow pools ----------
    const LAN = [[180, 66, 1], [142, 122, 0], [418, 122, 0]];
    for (const [x, y, hang] of LAN) {
      if (hang) for (let yy = 0; yy < y - 8; yy += 3) { pb.rect(x, yy, 1, 2, R.iron[2]); pb.px(x, yy + 2, R.iron[1]); }
      else { pb.rect(x - (x < 280 ? -6 : 8), y - 8, 9, 2, R.iron[2]); }
    }
    for (const [x, y] of LAN) glowPool(x, y + 2, 46, R.amber[3], 1, 0.42);
    glowPool(180, FT + 5, 80, R.amber[3], 1, 0.35, 0.12);
    glowPool(142, FT + 5, 44, R.amber[3], 1, 0.3, 0.14);
    glowPool(418, FT + 5, 44, R.amber[3], 1, 0.3, 0.14);
    for (const [x, y] of LAN) {
      sh(pb, [R.iron[1], R.iron[2], R.iron[3], R.iron[4]], m => { m.poly([[x - 5, y - 7], [x + 5, y - 7], [x + 3, y - 10], [x - 3, y - 10]], WHITE); m.rect(x - 5, y + 6, 11, 2); });
      for (let yy = y - 6; yy < y + 6; yy++) for (let xx = x - 4; xx <= x + 4; xx++) { const e = Math.abs(xx - x); pb.px(xx, yy, e === 4 ? R.iron[2] : e > 2 ? R.amber[3] : e > 0 ? R.amber[4] : R.amber[5]); }
      pb.rect(x, y - 4, 1, 6, R.amber[5]); pb.px(x, y - 1, WHITE);
      pb.glowD(x, y, 10, [R.amber[3], R.amber[4]], 0.35);
    }

    // ---------- 5. fighters ----------
    // contact shadows on the walkway
    const shadowE = (cx, rx) => { for (let y = GY - 2; y <= GY + 2; y++) for (let x = cx - rx; x <= cx + rx; x++) { const d = Math.hypot((x - cx) / rx, (y - GY) / 2.5); if (d < 1) pb.px(x, y, d < 0.6 ? R.void[0] : ((x + y) & 1 ? R.void[1] : R.void[0])); } };
    shadowE(190, 16); shadowE(340, 30);

    // ===== SLUDGE JAILER (big brute, faces left): its overhead cleaver slam just hit the floor where the hero was =====
    const brute = new PB(w, h);
    const SK = [R.mauve[0], R.mauve[1], R.mauve[2], R.mauve[3], R.mauve[4]];
    const IR = [R.iron[0], R.iron[1], R.iron[2], R.iron[3], R.iron[4]];
    const LE = [R.leather[0], R.leather[1], R.leather[2], R.leather[3]];
    sh(brute, SK, m => { limb(m, 354, 158, 366, 176, 6.5, 5.5); limb(m, 366, 176, 364, 191, 5.5, 5); m.disc(364, 194, 5.5, WHITE); }, { span: 1.5 });
    sh(brute, IR, m => m.ell(365, 186, 6, 2.5, WHITE));
    for (let i = 0; i < 6; i++) { const y = 190 + i * 3; brute.rect(367 + (i & 1), y, 2, 2, i & 1 ? R.iron[3] : R.iron[2]); }
    sh(brute, SK, m => { limb(m, 350, 190, 354, 204, 7.5, 6); m.ell(357, 206, 9, 3.2, WHITE); }, { span: 1.5 });
    sh(brute, SK, m => { m.ell(340, 178, 23, 21, WHITE); m.ell(336, 156, 21, 15, WHITE); }, { span: 1.5 });
    for (const [x, y] of [[352, 166], [354, 172], [356, 178]]) { brute.px(x, y, R.mauve[0]); brute.px(x - 1, y - 1, R.mauve[3]); brute.px(x + 1, y + 1, R.mauve[3]); }
    sh(brute, SK, m => { limb(m, 328, 192, 324, 204, 7.5, 6); m.ell(320, 206, 9, 3.2, WHITE); }, { span: 1.5 });
    sh(brute, LE, m => m.poly([[318, 166], [343, 169], [349, 201], [314, 198]], WHITE), { span: 1.4 });
    for (let y = 172; y < 198; y += 4) brute.px(318 + (y - 166) * 0.1, y, R.leather[3]);
    sh(brute, IR, m => m.rect(320, 182, 30, 4));
    brute.rect(332, 181, 5, 6, R.iron[4]); brute.rect(333, 182, 3, 4, R.iron[1]);
    sh(brute, IR, m => m.ell(327, 157, 11, 4.5, WHITE));
    for (let i = 0; i < 5; i++) brute.rect(336 + i * 4, 154 - i * 2 + (i & 1), 3, 2, i & 1 ? R.iron[2] : R.iron[3]);
    // head: bald, low, with a riveted iron mask
    sh(brute, SK, m => m.ell(318, 145, 10, 9.5, WHITE), { span: 1.5 });
    sh(brute, IR, m => m.poly([[306, 140], [314, 137], [318, 141], [318, 154], [311, 157], [306, 152]], WHITE), { span: 1.4 });
    for (const [x, y] of [[308, 142], [316, 141], [308, 152], [315, 154]]) brute.px(x, y, R.iron[4]);
    // front arm driven down: the cleaver is buried in the floor
    sh(brute, SK, m => { limb(m, 322, 158, 304, 171, 7.5, 6); limb(m, 304, 171, 290, 184, 6, 5.2); m.disc(288, 186, 5.6, WHITE); }, { span: 1.5 });
    sh(brute, IR, m => m.ell(298, 178, 4, 6, WHITE));
    sh(brute, LE, m => limb(m, 286, 182, 282, 191, 2));
    const cleaverPts = [[266, 188], [293, 187], [294, 208], [264, 208]];
    sh(brute, [R.iron[1], R.steel[1], R.steel[2], R.steel[3]], m => m.poly(cleaverPts, WHITE), { lx: -0.9, ly: -0.4 });
    brute.disc(287, 194, 1.6, R.iron[0]); brute.px(286, 193, R.steel[4]);
    for (let y = 189; y < 208; y++) { brute.px(265 + (y - 189) * -0.1, y, R.red[4]); brute.px(266 + (y - 189) * -0.1, y, R.red[5]); }
    for (let x = 267; x < 293; x++) { brute.px(x, 188, R.steel[4]); if (x % 6 === 0) brute.px(x, 189, R.rust[2]); }
    for (const [x, y] of [[278, 198], [283, 202], [276, 204]]) brute.px(x, y, R.rust[2]);
    brute.rim(c => mix(c, R.amber[4], 0.45), -1, -1);
    brute.rim(c => mix(c, R.tox[3], 0.6), 1, 0);
    brute.rim(c => mix(c, R.tox[3], 0.4), 0, 1);
    // slash arc of the slam (hot red-white), from over the head down into the cleaver
    {
      const A0 = [352, 118], A1 = [296, 70], A2 = [280, 196];
      const qa = (t, a, b, c) => [(1 - t) ** 2 * a[0] + 2 * (1 - t) * t * b[0] + t * t * c[0], (1 - t) ** 2 * a[1] + 2 * (1 - t) * t * b[1] + t * t * c[1]];
      const B0 = [348, 108], B1 = [262, 44], B2 = [258, 200];
      for (let i = 0; i <= 700; i++) {
        const t = i / 700, A = qa(t, A0, A1, A2), B = qa(t, B0, B1, B2);
        const thick = Math.sin(Math.PI * Math.min(1, t * 1.05)) ** 0.5 * (0.35 + 0.65 * t);
        const L = Math.ceil(Math.hypot(B[0] - A[0], B[1] - A[1]) + 1);
        for (let k = 0; k <= L; k++) {
          const u = k / L; if (u > thick) continue;
          const x = Math.round(A[0] + (B[0] - A[0]) * u), y = Math.round(A[1] + (B[1] - A[1]) * u);
          if (t < 0.55 && bay(x, y) > t / 0.55) continue;
          const uu = u / Math.max(0.01, thick);
          if (uu < 0.55 && bay(x, y) > uu * 1.3) continue;
          pb.px(x, y, uu > 0.9 ? R.red[5] : uu > 0.72 ? R.red[4] : uu > 0.4 ? R.red[3] : R.red[2]);
        }
      }
    }
    pb.draw(brute.outline(c => mix(hex32(c), R.void[0], 0.75)));
    for (const [x, y] of [[308, 146], [313, 146]]) { pb.rect(x, y, 3, 1, R.red[5]); pb.px(x + 1, y + 1, R.red[3]); }
    glowPool(311, 146, 9, R.red[4], 1, 0.45);
    for (const [x, y] of [[308, 146], [313, 146]]) { pb.rect(x, y, 3, 1, R.red[5]); pb.px(x + 1, y, WHITE); }
    // impact: floor cracks, shock lines, sparks, chips
    for (const [dx, dy, l] of [[-1, 0, 16], [1, 0, 14], [-1, 0.3, 9], [1, 0.25, 8]]) { let x = 281, y = GY; for (let i = 0; i < l; i++) { x += dx * (1 + (i & 1)); y += dy * ((i % 3) === 0 ? 1 : 0); pb.px(x, Math.min(FF - 1, y), R.void[0]); } }
    for (let i = 0; i < 9; i++) { const a = Math.PI * (1.08 + i * 0.105), L = 9 + (i % 3) * 5; for (let k = 6; k < L + 6; k++) if (k % 3) pb.px(281 + Math.cos(a) * k * 1.4, GY + Math.sin(a) * k * 0.8, k < 9 ? R.amber[5] : R.amber[3]); }
    for (const [x, y] of [[262, 194], [300, 192], [256, 200], [305, 199], [268, 186], [296, 184]]) { pb.rect(x, y, 2, 2, R.brick[4]); pb.px(x, y, R.brick[5]); }
    glowPool(281, GY - 2, 22, R.amber[4], 1, 0.4, 0.6);
    pb.rect(268, GY - 1, 26, 1, R.amber[5]); pb.rect(272, GY - 2, 18, 1, R.amber[4]);

    // ===== HERO: hooded prisoner with a glowing head-gem, mid dodge-roll (rolling left, out of the slam) =====
    const hero = new PB(w, h);
    const HXc = 190, HYc = 193;
    const P = (dx, dy) => [HXc + dx, HYc + dy];
    const VI = [R.vio[1], R.vio[2], R.vio[3], R.vio[4]];
    // short cloak tail, sword tucked flat along the back
    sh(hero, [R.vio[0], R.vio[1], R.vio[2], R.vio[3]], m => m.poly([P(4, -12), P(13, -17), P(21, -16), P(16, -11), P(22, -7), P(12, -5)], WHITE), { span: 1.3 });
    sh(hero, [R.steel[1], R.steel[2], R.steel[3], R.steel[4]], m => m.poly([P(2, 9), P(3, 11), P(22, 5), P(21, 3)], WHITE), { lx: 0, ly: -1 });
    hero.line(...P(4, 9), ...P(21, 3), R.steel[4]); hero.rect(...P(0, 8), 3, 4, R.amber[2]); hero.px(...P(1, 8), R.amber[4]);
    sh(hero, [R.vio[0], R.vio[1], R.vio[2], R.vio[3], R.vio[4]], m => m.disc(HXc, HYc, 13, WHITE), { span: 1.5 });
    for (const [a0, a1, rr] of [[-0.6, 0.4, 9], [0.9, 1.6, 8.5]]) for (let a = a0; a < a1; a += 0.04) hero.px(HXc + Math.cos(a) * rr, HYc + Math.sin(a) * rr, R.vio[1]);
    sh(hero, LE, m => limb(m, ...P(10, -8), ...P(-8, 9), 1.5));
    hero.rect(...P(0, 0), 3, 3, R.amber[3]); hero.px(...P(0, 0), R.amber[5]);
    // tucked legs and boots
    sh(hero, [R.void[2], R.teal[1], R.teal[2], R.teal[3]], m => { limb(m, ...P(-9, 2), ...P(-5, 10), 3.8, 3.2); limb(m, ...P(0, 5), ...P(5, 10), 3.4, 3); });
    sh(hero, LE, m => { m.ell(...P(-5, 12), 5.5, 3, WHITE); m.ell(...P(6, 11.5), 4.5, 2.8, WHITE); });
    hero.rect(...P(-10, 12), 3, 1, R.steel[3]);
    // bandaged arm hugging the knees
    sh(hero, [R.pale[0], R.pale[1], R.pale[2], R.pale[3]], m => { limb(m, ...P(5, 1), ...P(-10, 5), 3, 2.6); m.disc(...P(-11, 5), 2.8, WHITE); });
    for (const dx of [-7, -3, 1]) hero.line(...P(dx, 1.5), ...P(dx - 1, 7), R.pale[0]);
    // hood + shadowed face at the front (left)
    sh(hero, [R.vio[0], R.vio[1], R.vio[2], R.vio[3], R.vio[4]], m => { m.ell(...P(-7, -7), 8.5, 8, WHITE); m.poly([P(-3, -13), P(6, -19), P(1, -10)], WHITE); }, { span: 1.3 });
    hero.ell(...P(-12, -4), 3.8, 3.4, R.void[0]); hero.rect(...P(-14, -1), 4, 2, R.pale[2]); hero.px(...P(-14, -1), R.pale[3]);
    hero.px(...P(-13, -5), R.cyan[3]); hero.px(...P(-14, -5), R.cyan[2]);
    hero.rim(c => mix(c, R.amber[4], 0.45), -1, -1);
    hero.rim(c => mix(c, R.tox[3], 0.5), 0, 1);
    hero.rim(c => mix(c, R.cyan[2], 0.5), -1, 0);
    // afterimages (i-frames): two ghost balls trailing to the right
    for (const [ox, oy, far] of [[48, 3, true], [25, 1, false]]) {
      const gx = HXc + ox, gy = HYc + oy, rr = 13;
      for (let y = gy - rr - 1; y <= gy + rr + 1; y++) for (let x = gx - rr - 1; x <= gx + rr + 1; x++) {
        const d = Math.hypot(x + 0.5 - gx, y + 0.5 - gy); if (d > rr || brute.get(x, y)) continue;
        if (d > rr - 1.2) { if (!far || ((x + y) & 1)) pb.px(x, y, far ? R.cyan[1] : R.cyan[2]); }
        else if (far ? ((x + y) % 4 === 0) : ((x + y) & 1)) pb.px(x, y, far ? R.vio[1] : R.vio[2]);
      }
    }
    // rotation smear arcs around the back of the ball
    for (const [rr, a0, a1, col] of [[16, -2.6, -0.2, R.cyan[3]], [18.5, -2.3, -0.5, R.cyan[2]], [21, -2.0, -0.8, R.cyan[1]]]) for (let a = a0; a < a1; a += 0.02) { const x = HXc + 2 + Math.cos(a) * rr, y = HYc + Math.sin(a) * rr; if (!(a < a0 + 0.4 && bay(x | 0, y | 0) > (a - a0) / 0.4)) pb.px(x, y, col); }
    // the gem's light trail: a looping cycloid left by the roll
    for (let i = 0; i <= 220; i++) {
      const sv = i / 220, cx = HXc + 56 * (1 - sv), cy = HYc + 2 * (1 - sv), ang = -2.1 + (1 - sv) * 5.6;
      const x = Math.round(cx + Math.cos(ang) * 14), y = Math.round(cy + Math.sin(ang) * 14);
      if (sv < 0.6 && bay(x, y) > sv / 0.6) continue;
      pb.px(x, y, sv > 0.8 ? R.cyan[3] : sv > 0.45 ? R.cyan[2] : R.cyan[1]);
      if (sv > 0.5) pb.px(x, y + 1, R.cyan[1]);
    }
    pb.draw(hero.outline(c => mix(hex32(c), R.void[0], 0.7)));
    // the head-gem + its light pool
    const [GX, GYm] = P(-10, -13);
    glowPool(GX, GYm, 34, R.cyan[2], 1, 0.38);
    for (let j = -3; j <= 3; j++) { const wd = 3 - Math.abs(j); for (let i = -wd; i <= wd; i++) pb.px(GX + i, GYm + j, (i <= 0 && j <= 0) ? R.cyan[3] : (i + j > 1 ? R.cyan[1] : R.cyan[2])); }
    pb.px(GX - 4, GYm, R.void[0]); pb.px(GX + 4, GYm, R.void[0]); pb.px(GX, GYm + 4, R.void[0]);
    pb.px(GX, GYm, WHITE); pb.px(GX - 1, GYm - 1, WHITE);
    for (const [dx, dy] of [[0, -6], [-6, 0], [0, -7], [-7, 0], [-8, 0], [0, -8]]) pb.px(GX + dx, GYm + dy, Math.abs(dx + dy) > 7 ? R.cyan[1] : R.cyan[3]);
    // roll dust and grit
    for (const [x, y, rr] of [[208, 206, 3.4], [216, 205, 2.6], [200, 207, 2.2], [224, 206, 1.8]]) for (let yy = -rr; yy <= 0; yy++) for (let xx = -rr; xx <= rr; xx++) if (xx * xx + yy * yy <= rr * rr && ((x + xx + y + yy) & 1)) pb.px(x + xx, y + yy, yy < -1 ? R.brick[4] : R.brick[3]);
    for (const [x, y] of [[212, 200], [220, 202], [205, 199], [228, 203]]) pb.px(x, y, R.brick[5]);

    // ===== GRATE GHOUL on the ledge (faces right): telegraphing a spear throw — red flash =====
    const gh = new PB(w, h);
    const PA = [R.pale[0], R.pale[1], R.pale[2], R.pale[3]];
    const RAG = [R.teal[0], R.teal[1], R.teal[2], R.teal[3]];
    sh(gh, PA, m => { limb(m, 80, 122, 73, 128, 2.4, 2); limb(m, 73, 128, 79, 131, 2); limb(m, 86, 122, 93, 128, 2.4, 2); limb(m, 93, 128, 98, 131, 2); });
    sh(gh, RAG, m => { m.ell(83, 116, 7, 9, WHITE); m.poly([[76, 118], [72, 128], [80, 124], [84, 129], [88, 123], [92, 126], [90, 116]], WHITE); });
    sh(gh, PA, m => { limb(m, 86, 112, 78, 104, 2.2, 1.8); limb(m, 78, 104, 74, 96, 1.8, 1.6); m.disc(74, 95, 2.2, WHITE); });
    sh(gh, RAG, m => { m.ell(90, 108, 5.5, 5.5, WHITE); m.poly([[86, 105], [82, 101], [88, 103]], WHITE); });
    gh.ell(93, 109, 2.6, 2.6, R.void[0]);
    // bone spear held overhead
    sh(gh, [R.pale[1], R.pale[2], R.pale[3], R.pale[4]], m => limb(m, 58, 92, 100, 106, 1.1), { lx: 0, ly: -1 });
    sh(gh, [R.pale[2], R.pale[3], R.pale[4]], m => m.poly([[99, 103], [108, 109], [98, 108]], WHITE));
    sh(gh, PA, m => { limb(m, 88, 112, 92, 102, 1.8); });
    gh.rim(c => mix(c, R.tox[3], 0.5), 0, 1);
    // red flash: the whole sprite flares (white-hot core edge, red outline)
    gh.rim(c => mix(c, R.red[4], 0.7), -1, 0); gh.rim(c => mix(c, R.red[4], 0.7), 1, 0); gh.rim(c => mix(c, R.red[5], 0.6), 0, -1);
    glowPool(86, 112, 26, R.red[3], 1, 0.4);
    pb.draw(gh.outline(R.red[3]).outline(c => R.red[1]));
    pb.px(93, 109, R.red[5]); pb.px(94, 109, R.red[3]);
    // the telegraph: an aim line toward the hero + a "!" flare
    { const ax = 108, ay = 109, bx = 172, by = 178; const L = Math.hypot(bx - ax, by - ay); for (let i = 0; i < L; i++) { if ((i % 7) > 3) continue; const x = ax + (bx - ax) * i / L, y = ay + (by - ay) * i / L; pb.px(x, y, i % 7 === 0 ? R.red[4] : R.red[3]); } }
    const exc = (x, y) => { pb.rect(x - 2, y - 9, 5, 14, R.red[1]); pb.rect(x - 1, y - 8, 3, 8, R.red[4]); pb.rect(x - 1, y + 1, 3, 3, R.red[4]); pb.rect(x, y - 8, 1, 7, R.red[5]); pb.px(x, y + 2, R.red[5]); };
    exc(90, 92);

    // ===== BILE WASP (small flyer): also telegraphing — a dive at the hero, red flash =====
    const wsp = new PB(w, h);
    const WX = 236, WY = 118;
    // wings (thin membrane, veins)
    for (const [cx, cy, rx, ry] of [[WX + 2, WY - 8, 6, 4], [WX + 9, WY - 7, 5, 3.4]]) { for (let y = -ry; y <= ry; y++) for (let x = -rx; x <= rx; x++) if ((x * x) / (rx * rx) + (y * y) / (ry * ry) <= 1) wsp.px(cx + x, cy + y, (x + y) & 1 ? R.cyan[3] : R.teal[4]); wsp.line(cx - rx + 1, cy + 1, cx + rx - 1, cy - 1, R.teal[2]); }
    sh(wsp, [R.amber[0], R.amber[1], R.amber[2], R.amber[3]], m => { m.ell(WX + 9, WY + 1, 7, 4.5, WHITE); m.poly([[WX + 13, WY + 3], [WX + 19, WY + 11], [WX + 11, WY + 5]], WHITE); }, { span: 1.4 });
    for (const x of [WX + 6, WX + 10]) for (let y = WY - 3; y < WY + 6; y++) wsp.px(x, y, R.void[1]);
    sh(wsp, [R.void[1], R.teal[1], R.teal[2], R.teal[3]], m => { m.ell(WX + 1, WY + 1, 4, 3.6, WHITE); m.ell(WX - 3, WY + 2, 3, 3, WHITE); });
    for (const [x0, y0] of [[WX, WY + 4], [WX + 3, WY + 4]]) wsp.line(x0, y0, x0 - 2, y0 + 4, R.void[1]);
    wsp.rim(c => mix(c, R.red[4], 0.6), -1, -1); wsp.rim(c => mix(c, R.red[4], 0.5), 0, 1);
    glowPool(WX + 6, WY, 20, R.red[3], 1, 0.4);
    pb.draw(wsp.outline(R.red[3]));
    pb.px(WX - 4, WY + 1, R.red[5]); pb.px(WX - 5, WY + 2, R.red[4]);
    exc(WX + 4, WY - 18);

    // ---------- 6. currency: a defeated foe bursts into gold nuggets and amber shards that home on the hero ----------
    { const pf = new PB(w, h); sh(pf, [R.teal[1], R.teal[2], R.teal[3], R.teal[4]], m => { for (const [x, y, rr] of [[150, 202, 6], [143, 198, 4], [157, 196, 4.5], [151, 191, 3.5], [161, 203, 3]]) m.disc(x, y, rr, WHITE); }); pb.draw(pf.outline(R.void[1])); }
    for (const [x, y] of [[146, 207], [154, 206], [141, 206]]) { pb.rect(x, y, 4, 1, R.pale[3]); pb.px(x + 4, y - 1, R.pale[2]); }
    const nugget = (x, y) => { pb.ell(x, y, 2.2, 1.6, R.gold[1]); pb.px(x - 1, y - 1, R.gold[2]); pb.px(x, y - 1, R.gold[3]); pb.px(x + 1, y, R.gold[0]); };
    nugget(132, 207); nugget(166, 207); nugget(171, 206); nugget(124, 206);
    const shard = (x, y, big) => {
      glowPool(x, y, big ? 11 : 8, R.amber[4], 1, 0.35);
      const s2 = big ? 4 : 3;
      for (let j = -s2; j <= s2; j++) { const wd = s2 - Math.abs(j); for (let i = -wd; i <= wd; i++) pb.px(x + i, y + j, i < 0 ? (j < 0 ? R.amber[5] : R.amber[3]) : (j < 0 ? R.amber[4] : R.amber[2])); }
      pb.px(x, y, WHITE); pb.px(x - 1, y - 1, R.amber[5]);
    };
    const shardsAt = [[136, 178, 1], [150, 168, 0], [160, 184, 1], [168, 172, 0], [124, 188, 0]];
    for (const [x, y] of shardsAt) { for (let k = 1; k < 12; k++) { const tx = x - k * 1.6, ty = y + k * 0.9 + Math.sin(k * 0.6) * 1.5; if (k % 2 === 0) pb.px(tx, ty, k < 6 ? R.amber[3] : R.amber[2]); } }
    for (const [x, y, b] of shardsAt) shard(x, y, b);

    // ---------- 7. particles: toxic bubbles, motes, drips, sparks ----------
    for (let i = 0; i < 14; i++) { const x = r() * w | 0, y = CH + 4 + r() * 20 | 0; pb.ring(x, y, 1.6, R.tox[3]); pb.px(x - 1, y - 1, R.tox[5]); }
    for (let i = 0; i < 60; i++) { const x = r() * w, y = 40 + r() * 170; if (pb.get(x | 0, y | 0) && !brute.get(x | 0, y | 0) && !hero.get(x | 0, y | 0)) pb.px(x, y, r() < 0.7 ? R.tox[3] : R.tox[4]); }
    for (let i = 0; i < 10; i++) { const x = 250 + r() * 30, y = 168 + r() * 26; pb.px(x, y, r() < 0.5 ? R.amber[5] : R.red[5]); }
    for (const x of [40, 98, 122, 160, 392, 446]) for (let k = 0; k < 3; k++) pb.px(x, 214 + k * 4 + (x % 3), R.tox[3]);

    // ---------- 8. foreground: hanging chains + reeds, darkest plane ----------
    const fgChain = (x, len) => { for (let y = 0; y < len; y += 5) { pb.rect(x - 1, y, 3, 4, R.void[0]); pb.px(x, y + 1, R.void[2]); pb.px(x - 1, y, R.teal[1]); } pb.rect(x - 3, len, 2, 6, R.void[0]); pb.rect(x - 3, len + 5, 6, 2, R.void[0]); pb.rect(x + 2, len + 2, 2, 4, R.void[0]); pb.px(x - 3, len, R.tox[1]); };
    fgChain(24, 92); fgChain(34, 54); fgChain(462, 76);
    for (const [bx, n] of [[4, 7], [470, 6]]) for (let i = 0; i < n; i++) { const x0 = bx + i * 2 - (bx > 240 ? 4 : 0), hh = 18 + (i * 7) % 16; for (let k = 0; k < hh; k++) { const x = x0 + Math.round(Math.sin(k * 0.12 + i) * (k / 10)); pb.px(x, h - k, k > hh - 3 ? R.tox[2] : R.void[0]); if (k % 3 === 0) pb.px(x + 1, h - k, R.void[1]); } }

    // ---------- 9. HUD ----------
    const frame = (x, y, fw, fh, fill = R.void[0]) => { pb.rect(x - 1, y - 1, fw + 2, fh + 2, R.void[0]); pb.rect(x, y, fw, fh, fill); pb.rect(x, y, fw, 1, R.teal[3]); pb.rect(x, y, 1, fh, R.teal[2]); pb.rect(x, y + fh - 1, fw, 1, R.teal[1]); pb.rect(x + fw - 1, y, 1, fh, R.teal[1]); };
    // flask + HP bar (top left)
    frame(8, 8, 20, 22, R.void[1]);
    sh(pb, [R.red[1], R.red[2], R.red[3], R.red[4]], m => { m.disc(18, 22, 6, WHITE); m.rect(16, 13, 5, 6); }, { span: 1.4 });
    pb.rect(15, 11, 7, 2, R.leather[2]); pb.rect(15, 11, 7, 1, R.leather[3]); pb.rect(14, 18, 9, 1, R.steel[3]);
    pb.rect(14, 20, 1, 3, R.red[5]); pb.px(15, 19, WHITE);
    otext(pb, 'x3', 30, 25, R.pale[4], R.void[0]);
    frame(32, 10, 128, 11);
    const hpw = Math.round(124 * 186 / 240);
    pb.rect(34, 12, hpw, 7, R.red[3]); pb.rect(34, 12, hpw, 2, R.red[4]); pb.rect(34, 17, hpw, 2, R.red[2]); pb.rect(34, 12, hpw, 1, R.red[5]);
    pb.rect(34 + hpw, 12, 10, 7, R.amber[2]); pb.rect(34 + hpw, 12, 10, 1, R.amber[3]);
    for (let i = 24; i < 124; i += 24) pb.rect(34 + i, 12, 1, 7, R.void[0]);
    otext(pb, '186/240', 96 - ptextW('186/240') / 2, 13, R.pale[4], R.void[0]);
    // biome name + depth (top centre)
    const BN = 'ROTWATER CELLS', bw2 = ptextW(BN, 1);
    otext(pb, BN, 240 - bw2 / 2, 9, R.tox[4], R.void[0]);
    for (const sx of [-1, 1]) { const x0 = 240 + sx * (bw2 / 2 + 5); for (let i = 0; i < 22; i++) pb.px(x0 + sx * i, 11, i % 4 === 3 ? R.void[0] : R.tox[2]); pb.px(x0 + sx * 24, 11, R.tox[4]); pb.px(x0 + sx * 24, 10, R.tox[3]); pb.px(x0 + sx * 24, 12, R.tox[3]); }
    otext(pb, 'DEPTH 3', 240 - ptextW('DEPTH 3') / 2, 18, R.teal[4], R.void[0]);
    // currencies + kill streak (top right)
    frame(398, 8, 74, 22, R.void[1]);
    nugget(406, 15); otext(pb, '1284', 412, 13, R.gold[3], R.void[0]);
    { const x = 440, y = 15; for (let j = -3; j <= 3; j++) { const wd = 3 - Math.abs(j); for (let i = -wd; i <= wd; i++) pb.px(x + i, y + j, i < 0 ? R.amber[4] : R.amber[2]); } pb.px(x, y, WHITE); }
    otext(pb, '47', 446, 13, R.amber[4], R.void[0]);
    otext(pb, 'STREAK', 404, 22, R.pale[3], R.void[0]); otext(pb, 'x7', 432, 22, R.amber[4], R.void[0]);
    pb.rect(444, 23, 24, 3, R.void[0]); pb.rect(444, 23, 15, 3, R.amber[3]); pb.rect(444, 23, 15, 1, R.amber[5]);
    // weapon + skill slots with cooldown rings (bottom centre)
    const SLY = 238;
    const slot = (cx, sz, cd, label) => {
      const x = cx - sz / 2, y = SLY - sz / 2;
      // ring
      const R0 = sz * 0.72 + 1; if (cd !== null) for (let yy = -sz; yy <= sz; yy++) for (let xx = -sz; xx <= sz; xx++) { const d = Math.hypot(xx + 0.5, yy + 0.5); if (d > R0 && d <= R0 + 2.2) { const a = (Math.atan2(xx + 0.5, -(yy + 0.5)) + Math.PI * 2) % (Math.PI * 2) / (Math.PI * 2); pb.px(cx + xx, SLY + yy, a <= cd ? (d > R0 + 1.2 ? R.cyan[1] : (cd >= 1 ? R.cyan[3] : R.cyan[2])) : R.void[0]); } }
      frame(x, y, sz, sz, R.void[1]);
      return [x, y, label];
    };
    // panel behind the slots
    pb.rect(170, 222, 136, 36, R.void[0]); pb.rect(171, 223, 134, 34, R.void[1]); pb.rect(171, 223, 134, 1, R.teal[2]); pb.rect(170, 258, 136, 1, R.void[0]);
    for (const x of [171, 304]) pb.rect(x, 223, 1, 34, R.teal[1]);
    pb.rect(238, 226, 1, 26, R.teal[1]);
    const s1 = slot(190, 26, null), s2 = slot(222, 26, null), s3 = slot(254, 16, 0.62), s4 = slot(287, 16, 1);
    // icons: sabre, spiked flail, snap-trap (on cooldown), toxic bomb (ready)
    sh(pb, [R.steel[1], R.steel[2], R.steel[3], R.steel[4]], m => m.poly([[182, 248], [184, 250], [198, 232], [197, 229]], WHITE));
    pb.rect(181, 247, 5, 2, R.amber[2]); pb.line(180, 251, 183, 248, R.leather[3]);
    sh(pb, [R.iron[1], R.iron[2], R.iron[3], R.iron[4]], m => { m.disc(226, 232, 5, WHITE); for (const [dx, dy] of [[0, -7], [6, -3], [6, 3], [0, 7], [-6, 3], [-6, -3]]) m.poly([[226 + dx * 0.6 - 1, 232 + dy * 0.6], [226 + dx, 232 + dy], [226 + dx * 0.6 + 1, 232 + dy * 0.6 + 1]], WHITE); });
    pb.line(214, 249, 221, 237, R.leather[3]); pb.line(215, 249, 222, 237, R.leather[2]);
    sh(pb, [R.iron[1], R.iron[2], R.iron[3], R.iron[4]], m => { m.ell(254, 243, 6, 2.2, WHITE); for (let i = -5; i <= 5; i += 2.5) m.poly([[254 + i - 1.2, 242], [254 + i, 232 + Math.abs(i) * 0.5], [254 + i + 1.2, 242]], WHITE); }, { span: 1.4 });
    for (let i = -5; i <= 5; i += 2.5) pb.px(254 + i, 233 + Math.abs(i) * 0.5, R.steel[4]);
    for (let yy = SLY - 8; yy < SLY + 8; yy++) for (let xx = 246; xx < 262; xx++) { const a = (Math.atan2(xx + 0.5 - 254, -(yy + 0.5 - SLY)) + Math.PI * 2) % (Math.PI * 2) / (Math.PI * 2); if (a > 0.62 && ((xx + yy) & 1)) pb.px(xx, yy, R.void[0]); }
    otext(pb, '4', 253, 236, WHITE, R.void[0]);
    sh(pb, [R.tox[0], R.tox[1], R.tox[2], R.tox[3]], m => m.disc(287, 240, 5, WHITE), { span: 1.4 }); pb.rect(285, 233, 5, 3, R.iron[3]); pb.px(289, 232, R.amber[4]); pb.px(290, 231, R.amber[5]); pb.px(284, 237, R.tox[5]);
    

    pb.snap(PAL.concat([WHITE]));
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  },
};
