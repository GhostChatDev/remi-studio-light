// Genre 33 Arena bomber, 2.5D. Flat grid play, everything drawn as chunky toy 3D models seen by a fixed camera at ~57 degrees:
// lit top faces, darker front faces, thin side faces toward the middle (true perspective), soft AO at block bases, toon bands,
// warm key light from the top-left. Our own world: "Lantern Wharf", a harbour-festival pier arena. Our own cast of four tinker
// critters (fox, frog, mole, cat) and our own bomb: the "spark-bulb" (glass bulb, copper cap, a core glowing in the owner's colour).
GENRES['33'] = {
  posterize: 4,
  async draw(ctx) {
    const r = RNG(3333);
    const COLS = 13, ROWS = 11; // play cells; the rim wall sits around them (cells -1 and 13 / 11)
    const INK = '#2a2236';
    const PC = { // player colours
      fox: { c: '#ff4a3d', l: '#ff8a70', d: '#b82a2a', name: 'RUSK' },
      frog: { c: '#2f8cff', l: '#7ab8ff', d: '#1d56b0', name: 'PEBBLE' },
      mole: { c: '#ffc928', l: '#ffe27a', d: '#c48a10', name: 'DUGG' },
      cat: { c: '#b45cff', l: '#d49aff', d: '#7a32c0', name: 'MIMI' },
    };
    const dk = (c, t = 0.5) => mix(c, '#1c1630', t);
    const lt = (c, t = 0.4) => mix(c, '#fff6dc', t);
    // ---------- camera: a real perspective projection (world x = columns, z = rows toward the viewer, y = up) ----------
    const TH = 60 * Math.PI / 180, DIST = 30;
    const tgt = [6, 0, 5.2];
    const cam = [tgt[0], DIST * Math.sin(TH), tgt[2] + DIST * Math.cos(TH)];
    const fw = [0, -Math.sin(TH), -Math.cos(TH)], up = [0, Math.cos(TH), -Math.sin(TH)];
    const raw = (x, y, z) => { const d = [x - cam[0], y - cam[1], z - cam[2]]; const zc = d[0] * fw[0] + d[1] * fw[1] + d[2] * fw[2]; return [d[0] / zc, -(d[0] * up[0] + d[1] * up[1] + d[2] * up[2]) / zc]; };
    // fit the arena (with its rim) into the screen below the HUD
    let F = 1, OX = 0, OY = 0;
    { const top = raw(-1, 0.8, -1), bot = raw(COLS + 1, -0.35, ROWS + 1);
      F = (1060 - 112) / (bot[1] - top[1]);
      OX = W / 2 - F * raw(COLS / 2, 0, 0)[0]; OY = 112 - F * top[1]; }
    const pj = (x, y, z) => { const p = raw(x, y, z); return [OX + F * p[0], OY + F * p[1]]; };
    const scaleAt = z => { const a = pj(0, 0, z), b = pj(1, 0, z); return b[0] - a[0]; }; // px per tile at row z
    // cell centre on the floor (c, rw are cell indices; centre = +0.5)
    const cellP = (c, rw, y = 0) => pj(c + 0.5, y, rw + 0.5);
    // ---------- small drawing helpers ----------
    const roundPoly = (pts, rad) => P(p => {
      const n = pts.length;
      const mid = (a, b) => [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2];
      const s = mid(pts[n - 1], pts[0]); p.moveTo(s[0], s[1]);
      for (let i = 0; i < n; i++) { const a = pts[i], b = pts[(i + 1) % n]; const m = mid(a, b); const L = Math.min(Math.hypot(b[0] - a[0], b[1] - a[1]), Math.hypot(a[0] - pts[(i - 1 + n) % n][0], a[1] - pts[(i - 1 + n) % n][1])); p.arcTo(a[0], a[1], m[0], m[1], Math.min(rad, L * 0.45)); }
      p.closePath();
    });
    const soft = (blur, fn) => { ctx.save(); ctx.filter = `blur(${blur}px)`; fn(); ctx.restore(); };
    const ell = (x, y, rx, ry, col, rot = 0) => { ctx.fillStyle = col; ctx.beginPath(); ctx.ellipse(x, y, Math.max(0.1, rx), Math.max(0.1, ry), rot, 0, 7); ctx.fill(); };
    const line = (pts, col, lw, cap = 'round') => { ctx.save(); ctx.strokeStyle = col; ctx.lineWidth = lw; ctx.lineCap = cap; ctx.lineJoin = 'round'; ctx.beginPath(); ctx.moveTo(pts[0][0], pts[0][1]); for (let i = 1; i < pts.length; i++) ctx.lineTo(pts[i][0], pts[i][1]); ctx.stroke(); ctx.restore(); };
    const lerp2 = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t];
    // a point inside a quad (a b c d) at (u, v)
    const quadAt = (q, u, v) => lerp2(lerp2(q[0], q[1], u), lerp2(q[3], q[2], u), v);
    // ---------- the map ----------
    // P pillar (auto at odd/odd), C crate, B barrel-crate (lantern crate), x rubble (a crate destroyed earlier), o crate bursting now
    const MAP = [
      '..CC.CC.C.C..',
      '.PCP.PCPCP.P.',
      'CCx..x....oC.',
      'CP.P.PxP.PCPC',
      'C..C......x.C',
      '.PCP.P.P.PCPC',
      'Co.........CC',
      'CP.P.PCP.P.PC',
      '.C........xC.',
      '.PCP.P.P.PCP.',
      '......C.C..C.',
    ];
    const cellAt = (c, rw) => (c % 2 === 1 && rw % 2 === 1) ? 'P' : MAP[rw][c];
    const PAL = {
      deck: '#e9cf98', deckB: '#dcbc80', deckL: '#f6e2b4', deckD: '#bf9a62', grout: '#a88458',
      pil: '#6d84ad', pilL: '#9db4d6', pilD: '#4a5a80', pilDD: '#36405e', brass: '#e2b04a', brassD: '#a8762a',
      crate: '#d08a44', crateL: '#eeb26a', crateD: '#9a5a2c', crateDD: '#6e3c1e',
      rim: '#8c95a8', rimL: '#b8c0cc', rimD: '#5e667c', rimDD: '#454a60',
      water: '#3f8fa8', waterL: '#6fc0cc', waterD: '#2a6a88',
    };

    // ---------- 1. the world around the pier: harbour water, far quay with festival stalls ----------
    vgradFill(ctx, 0, 0, W, H, [[0, '#7cc4cf'], [0.35, '#4f9fb4'], [1, '#2f7c9c']]);
    // ripples and sparkles (calm, low contrast)
    for (let i = 0; i < 260; i++) {
      const x = r() * W, y = 120 + r() * (H - 120), s = 10 + r() * 40 * (0.5 + y / H);
      ctx.strokeStyle = rgba(r() < 0.6 ? '#bfe8ea' : '#2a6a88', 0.22 + r() * 0.2); ctx.lineWidth = 2 + y / H * 2; ctx.lineCap = 'round';
      ctx.beginPath(); ctx.ellipse(x, y, s, s * 0.22, 0, Math.PI * 1.1, Math.PI * 1.9); ctx.stroke();
    }

    // background quay drawn later (needs the arena corners); collect drawables per row for painter's order
    const rows = []; for (let i = -2; i <= ROWS + 2; i++) rows.push([]);
    const addR = (rw, key, fn) => { rows[Math.max(0, Math.min(rows.length - 1, Math.floor(rw) + 2))].push({ key, fn }); };

    // ---------- 2. the pier deck (floor) ----------
    const floorQuad = (x0, z0, x1, z1, y = 0) => [pj(x0, y, z0), pj(x1, y, z0), pj(x1, y, z1), pj(x0, y, z1)];
    // pier posts under the deck edge, seen above the water at the front
    const deckOutline = floorQuad(-1, -1, COLS + 1, ROWS + 1);
    // a dark base slab under the whole arena (the pier's thickness)
    { const q = floorQuad(-1.05, -1.05, COLS + 1.05, ROWS + 1.05); const qb = [q[3], q[2], pj(COLS + 1.05, -0.55, ROWS + 1.05), pj(-1.05, -0.55, ROWS + 1.05)];
      soft(18, () => { ctx.fillStyle = 'rgba(16,40,70,0.45)'; ctx.fill(polyP([[q[0][0] + 30, q[0][1] + 30], [q[1][0] + 50, q[1][1] + 30], [q[2][0] + 60, q[2][1] + 70], [q[3][0] + 40, q[3][1] + 70]])); });
      ctx.fillStyle = '#5a4030'; ctx.fill(polyP(qb));
      // wooden piles in the water along the front
      for (let i = 0; i <= 14; i++) { const x = -1 + i * (COLS + 2) / 14; const a = pj(x - 0.18, -0.4, ROWS + 1.1), b = pj(x + 0.18, -1.6, ROWS + 1.1);
        ctx.fillStyle = '#4a3226'; ctx.fillRect(a[0], a[1], b[0] - a[0], b[1] - a[1] > 0 ? b[1] - a[1] : 60); ctx.fillStyle = '#6a4a34'; ctx.fillRect(a[0], a[1], (b[0] - a[0]) * 0.4, 60); }
      ctx.fillStyle = '#6e5038'; ctx.fill(polyP(qb.map(([x, y], i) => i < 2 ? [x, y] : [x, y - (qb[2][1] - qb[1][1]) * 0.5])));
      line([qb[0], qb[1]], '#8a6a4a', 3);
    }
    // floor tiles: warm deck planks in a soft checker
    for (let rw = -1; rw <= ROWS; rw++) for (let c = -1; c <= COLS; c++) {
      const q = floorQuad(c, rw, c + 1, rw + 1);
      const base = ((c + rw) & 1) ? PAL.deck : PAL.deckB;
      ctx.fillStyle = base; ctx.fill(polyP(q));
      // planks across each tile
      for (let k = 1; k < 3; k++) { const a = quadAt(q, 0.02, k / 3), b = quadAt(q, 0.98, k / 3); line([a, b], rgba(PAL.grout, 0.35), 1.5); }
      // grain flecks
      for (let k = 0; k < 2; k++) { const u = 0.15 + r() * 0.6, v = 0.1 + r() * 0.8; const a = quadAt(q, u, v), b = quadAt(q, u + 0.18, v); line([a, b], rgba(PAL.deckD, 0.25), 1.5); }
      // a lighter cel band on the top-left of each tile
      ctx.fillStyle = rgba(PAL.deckL, 0.35); ctx.fill(polyP([quadAt(q, 0.04, 0.06), quadAt(q, 0.96, 0.06), quadAt(q, 0.96, 0.16), quadAt(q, 0.04, 0.16)]));
      strokeP(ctx, polyP(q), rgba(PAL.grout, 0.55), 2);
      // nail heads
      for (const [u, v] of [[0.08, 0.1], [0.92, 0.1], [0.08, 0.9], [0.92, 0.9]]) { const p = quadAt(q, u, v); ell(p[0], p[1], 1.8, 1.3, rgba('#7a5a3a', 0.6)); }
    }
    // scorch marks where earlier blasts went off, and rubble cells
    const scorch = (c, rw, s = 1) => { const p = cellP(c, rw); const k = scaleAt(rw + 0.5); soft(6, () => { ell(p[0], p[1], k * 0.42 * s, k * 0.28 * s, 'rgba(60,40,40,0.35)'); }); };
    for (const [c, rw] of [[2, 2], [5, 2], [6, 3], [10, 4], [10, 8], [7, 4], [8, 10], [3, 8]]) scorch(c, rw, 0.9);
    // conveyor tiles (row 10, cols 1-3) with chevrons pushing right
    const conveyor = [[1, 10], [2, 10], [3, 10]];
    for (const [c, rw] of conveyor) {
      const q = floorQuad(c + 0.04, rw + 0.12, c + 0.96, rw + 0.88, 0.02);
      ctx.fillStyle = '#4a4a5e'; ctx.fill(roundPoly(q, 6));
      ctx.save(); ctx.clip(roundPoly(q, 6));
      for (let k = 0; k < 6; k++) { const u = k / 4 - 0.25; const a = quadAt(q, u, 0.15), b = quadAt(q, u + 0.16, 0.5), d = quadAt(q, u, 0.85), e = quadAt(q, u + 0.08, 0.5);
        ctx.fillStyle = k % 2 ? '#ffd23a' : '#f0a020'; ctx.fill(polyP([a, quadAt(q, u + 0.08, 0.15), quadAt(q, u + 0.24, 0.5), quadAt(q, u + 0.08, 0.85), d, b])); }
      ctx.restore();
      const rl = [quadAt(q, 0, 0), quadAt(q, 1, 0)], rr2 = [quadAt(q, 0, 1), quadAt(q, 1, 1)];
      line(rl, '#8a8aa0', 4); line(rr2, '#2e2e40', 5); line([rr2[0], rr2[1]].map(([x, y]) => [x, y - 2]), '#9a9ab0', 2);
    }

    this._ctx = { r, pj, cellP, scaleAt, roundPoly, soft, ell, line, lerp2, quadAt, floorQuad, cellAt, PAL, PC, INK, dk, lt, rows, addR, COLS, ROWS, MAP };
    await this.part2(ctx);
  },
};
// ===== part 2: blocks, shadows, rim =====
GENRES['33'].part2 = async function (ctx) {
  const { r, pj, cellP, scaleAt, roundPoly, soft, ell, line, lerp2, quadAt, floorQuad, cellAt, PAL, INK, dk, lt, rows, addR, COLS, ROWS } = this._ctx;
  const CAMX = COLS / 2;
  // ---- shadow + AO layers (drawn flat, then composited once so overlaps never double up) ----
  const mk = () => { const c = document.createElement('canvas'); c.width = W; c.height = H; return c; };
  const shL = mk(), shX = shL.getContext('2d'); const aoL = mk(), aoX = aoL.getContext('2d');
  const LX = 0.5, LZ = 0.32; // shadow direction on the floor per unit of height (key light from the top-left, behind)
  const hull = pts => { pts = pts.slice().sort((p, q) => p[0] - q[0] || p[1] - q[1]); const cr = (o, a, b) => (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
    const lo = [], upp = []; for (const p of pts) { while (lo.length >= 2 && cr(lo[lo.length - 2], lo[lo.length - 1], p) <= 0) lo.pop(); lo.push(p); }
    for (const p of pts.slice().reverse()) { while (upp.length >= 2 && cr(upp[upp.length - 2], upp[upp.length - 1], p) <= 0) upp.pop(); upp.push(p); } return lo.slice(0, -1).concat(upp.slice(0, -1)); };
  const boxShadow = (x0, z0, x1, z1, h) => {
    const f = [[x0, z0], [x1, z0], [x1, z1], [x0, z1]]; const all = f.concat(f.map(([x, z]) => [x + h * LX, z + h * LZ]));
    shX.fillStyle = '#000'; shX.fill(polyP(hull(all).map(([x, z]) => pj(x, 0, z))));
    aoX.fillStyle = '#000'; aoX.fill(polyP(floorQuad(x0 - 0.06, z0 - 0.06, x1 + 0.06, z1 + 0.08).map(p => p)));
  };
  const blobShadow = (x, z, rad, h) => { // round things (characters, bombs)
    const n = 18, pts = []; for (let i = 0; i < n; i++) { const a = i / n * 6.283; pts.push([x + Math.cos(a) * rad, z + Math.sin(a) * rad]); }
    const all = pts.concat(pts.map(([a, b]) => [a + h * LX, b + h * LZ]));
    shX.fillStyle = '#000'; shX.fill(polyP(hull(all).map(([a, b]) => pj(a, 0, b))));
    aoX.fillStyle = '#000'; aoX.fill(polyP(pts.map(([a, b]) => pj(a, 0, b))));
  };
  this._ctx.blobShadow = blobShadow;
  // ---- a rounded toy box in world space ----
  const box = (x0, z0, x1, z1, h, C, opt = {}) => {
    const y0 = opt.y0 || 0;
    const g = [pj(x0, y0, z0), pj(x1, y0, z0), pj(x1, y0, z1), pj(x0, y0, z1)];
    const t = [pj(x0, y0 + h, z0), pj(x1, y0 + h, z0), pj(x1, y0 + h, z1), pj(x0, y0 + h, z1)];
    const k = scaleAt((z0 + z1) / 2), rad = (opt.round || 0.09) * k;
    // side faces toward the camera's middle
    if (x0 > CAMX) { const q = [t[0], t[3], g[3], g[0]]; ctx.fillStyle = C.side; ctx.fill(polyP(q)); if (opt.sideFn) opt.sideFn(q); strokeP(ctx, polyP(q), dk(C.side, 0.45), 2); }
    if (x1 < CAMX) { const q = [t[2], t[1], g[1], g[2]]; ctx.fillStyle = C.side; ctx.fill(polyP(q)); if (opt.sideFn) opt.sideFn(q); strokeP(ctx, polyP(q), dk(C.side, 0.45), 2); }
    // front face, with ambient occlusion at the foot and a soft lit band under the top edge
    const fq = [t[3], t[2], g[2], g[3]]; const fp = roundPoly(fq, rad);
    ctx.fillStyle = C.front; ctx.fill(fp);
    ctx.save(); ctx.clip(fp);
    const gr = ctx.createLinearGradient(0, g[3][1], 0, t[3][1]); gr.addColorStop(0, 'rgba(28,20,50,0.38)'); gr.addColorStop(0.45, 'rgba(28,20,50,0)'); ctx.fillStyle = gr; ctx.fill(fp);
    ctx.fillStyle = rgba(C.top, 0.35); ctx.fill(polyP([t[3], t[2], lerp2(t[2], g[2], 0.14), lerp2(t[3], g[3], 0.14)]));
    if (opt.frontFn) opt.frontFn(fq);
    ctx.restore();
    strokeP(ctx, fp, dk(C.front, 0.5), 2.2);
    // top face: base, a lighter cel band toward the light, a hot specular corner
    const tp = roundPoly(t, rad);
    ctx.fillStyle = C.top; ctx.fill(tp);
    ctx.save(); ctx.clip(tp);
    ctx.fillStyle = C.topL; ctx.fill(roundPoly([quadAt(t, 0.04, 0.05), quadAt(t, 0.72, 0.05), quadAt(t, 0.6, 0.55), quadAt(t, 0.04, 0.7)], rad));
    if (opt.topFn) opt.topFn(t);
    ctx.restore();
    // bevel: light edge on the near and left rims of the top
    line([lerp2(t[3], t[2], 0.06), lerp2(t[3], t[2], 0.94)], rgba('#fff8e0', 0.75), 2.5);
    line([lerp2(t[0], t[3], 0.12), lerp2(t[0], t[3], 0.88)], rgba('#fff8e0', 0.45), 2);
    strokeP(ctx, tp, dk(C.top, 0.55), 2.2);
    return { g, t, fq };
  };
  this._ctx.box = box;
  // ---- block kinds ----
  const crateC = { top: PAL.crateL, topL: lt(PAL.crateL, 0.3), front: PAL.crate, side: PAL.crateD };
  const crate = (c, rw, variant) => {
    const x0 = c + 0.07, x1 = c + 0.93, z0 = rw + 0.08, z1 = rw + 0.9, h = 0.58;
    box(x0, z0, x1, z1, h, crateC, {
      round: 0.08,
      frontFn: q => {
        // frame boards and a diagonal brace
        const fr = (u0, v0, u1, v1, col) => { ctx.fillStyle = col; ctx.fill(polyP([quadAt(q, u0, v0), quadAt(q, u1, v0), quadAt(q, u1, v1), quadAt(q, u0, v1)])); };
        for (let k = 1; k < 3; k++) line([quadAt(q, 0.1, k / 3), quadAt(q, 0.9, k / 3)], rgba(PAL.crateDD, 0.45), 1.5);
        fr(0, 0, 0.12, 1, PAL.crateD); fr(0.88, 0, 1, 1, PAL.crateD); fr(0, 0.0, 1, 0.13, rgba(PAL.crateL, 0.6)); fr(0, 0.86, 1, 1, PAL.crateD);
        ctx.fillStyle = PAL.crateD; ctx.fill(polyP([quadAt(q, 0.12, 0.78), quadAt(q, 0.24, 0.86), quadAt(q, 0.88, 0.22), quadAt(q, 0.76, 0.13)]));
        line([quadAt(q, 0.14, 0.76), quadAt(q, 0.76, 0.15)], rgba(PAL.crateL, 0.7), 1.5);
        if (variant) { const p = quadAt(q, 0.5, 0.52), k = Math.hypot(q[1][0] - q[0][0], q[1][1] - q[0][1]); // painted festival star stencil
          ctx.fillStyle = rgba('#fff0c8', 0.85); ctx.fill(polyP(star(p[0], p[1], k * 0.16, k * 0.07))); }
        for (const [u, v] of [[0.06, 0.07], [0.94, 0.07], [0.06, 0.93], [0.94, 0.93]]) { const p = quadAt(q, u, v); ell(p[0], p[1], 2.2, 2.2, '#5a3a20'); }
      },
      topFn: t => {
        for (let k = 1; k < 4; k++) line([quadAt(t, 0.1, k / 4), quadAt(t, 0.9, k / 4)], rgba(PAL.crateD, 0.5), 1.8);
        strokeP(ctx, roundPoly([quadAt(t, 0.08, 0.1), quadAt(t, 0.92, 0.1), quadAt(t, 0.92, 0.9), quadAt(t, 0.08, 0.9)], 4), rgba(PAL.crateD, 0.7), 2);
        // rope tie
        line([quadAt(t, 0.55, 0), quadAt(t, 0.55, 1)], '#c8b07a', 3); line([quadAt(t, 0.55, 0), quadAt(t, 0.55, 1)], rgba('#fff2c8', 0.6), 1);
      },
      sideFn: q => { for (let k = 1; k < 3; k++) line([lerp2(q[0], q[1], 0.1).map((v, i) => v), lerp2(q[3], q[2], 0.1)], rgba(PAL.crateDD, 0)); },
    });
  };
  const pilC = { top: PAL.pilL, topL: lt(PAL.pilL, 0.3), front: PAL.pil, side: PAL.pilD };
  const pillar = (c, rw) => {
    const x0 = c + 0.04, x1 = c + 0.96, z0 = rw + 0.04, z1 = rw + 0.96, h = 0.7;
    const { t } = box(x0, z0, x1, z1, h, pilC, {
      round: 0.14,
      frontFn: q => {
        // stone courses and a brass band near the top
        line([quadAt(q, 0, 0.55), quadAt(q, 1, 0.55)], rgba(PAL.pilDD, 0.5), 2);
        line([quadAt(q, 0.45, 0.55), quadAt(q, 0.45, 1)], rgba(PAL.pilDD, 0.45), 2);
        ctx.fillStyle = PAL.brassD; ctx.fill(polyP([quadAt(q, 0, 0.18), quadAt(q, 1, 0.18), quadAt(q, 1, 0.32), quadAt(q, 0, 0.32)]));
        ctx.fillStyle = PAL.brass; ctx.fill(polyP([quadAt(q, 0, 0.18), quadAt(q, 1, 0.18), quadAt(q, 1, 0.23), quadAt(q, 0, 0.23)]));
        for (const u of [0.2, 0.5, 0.8]) { const p = quadAt(q, u, 0.25); ell(p[0], p[1], 2.4, 2.4, '#fff0b0'); }
        // a chip in the stone
        ctx.fillStyle = rgba(PAL.pilDD, 0.6); ctx.fill(polyP([quadAt(q, 0.72, 0.6), quadAt(q, 0.86, 0.66), quadAt(q, 0.8, 0.78)]));
      },
      topFn: t => { strokeP(ctx, roundPoly([quadAt(t, 0.12, 0.12), quadAt(t, 0.88, 0.12), quadAt(t, 0.88, 0.88), quadAt(t, 0.12, 0.88)], 6), rgba(PAL.pilD, 0.5), 2); },
    });
    // a little iron mooring bollard sitting on top (makes pillars read different from crates at a glance)
    const cx = c + 0.5, cz = rw + 0.5, y = 0.7, k = scaleAt(cz);
    const b = pj(cx, y, cz), tp = pj(cx, y + 0.2, cz);
    ell(b[0] + 3, b[1] + 3, k * 0.2, k * 0.11, rgba('#1c1630', 0.35));
    ctx.fillStyle = '#3a3e56'; ctx.fillRect(b[0] - k * 0.13, tp[1], k * 0.26, b[1] - tp[1]);
    ell(b[0], b[1], k * 0.13, k * 0.07, '#3a3e56');
    ctx.fillStyle = '#5a6080'; ctx.fillRect(b[0] - k * 0.13, tp[1], k * 0.09, b[1] - tp[1]);
    ell(tp[0], tp[1], k * 0.17, k * 0.09, '#2e3248'); ell(tp[0], tp[1] - 2, k * 0.17, k * 0.09, '#6a7092'); ell(tp[0] - k * 0.05, tp[1] - 4, k * 0.07, k * 0.035, '#a8b0d0');
  };
  const rimC = { top: PAL.rimL, topL: lt(PAL.rimL, 0.3), front: PAL.rim, side: PAL.rimD };
  const rimCell = (c, rw) => {
    const far = rw < 0, near = rw >= ROWS;
    const h = near ? 0.3 : far ? 0.8 : 0.5;
    const bx0 = c < 0 ? c + 0.4 : c + 0.01, bx1 = c >= COLS ? c + 0.6 : c + 0.99, bz1 = near ? rw + 0.55 : rw + 0.99;
    box(bx0, rw + 0.01, bx1, bz1, h, rimC, {
      round: 0.06,
      frontFn: q => { line([quadAt(q, 0, 0.5), quadAt(q, 1, 0.5)], rgba(PAL.rimDD, 0.45), 2); line([quadAt(q, (c & 1) ? 0.3 : 0.7, 0), quadAt(q, (c & 1) ? 0.3 : 0.7, 0.5)], rgba(PAL.rimDD, 0.45), 2); line([quadAt(q, (c & 1) ? 0.75 : 0.25, 0.5), quadAt(q, (c & 1) ? 0.75 : 0.25, 1)], rgba(PAL.rimDD, 0.45), 2);
        if (far && (c % 3 === 1)) { // a painted festival plaque on the far wall
          const a = quadAt(q, 0.2, 0.22), b = quadAt(q, 0.8, 0.78); ctx.fillStyle = ['#e85a4a', '#3a8ae0', '#f2c040', '#a060e0'][(c + 3) % 4]; ctx.beginPath(); ctx.roundRect(a[0], a[1], b[0] - a[0], b[1] - a[1], 6); ctx.fill();
          ctx.fillStyle = rgba('#fff6e0', 0.85); const m = quadAt(q, 0.5, 0.5); ctx.fill(polyP(star(m[0], m[1], (b[0] - a[0]) * 0.28, (b[0] - a[0]) * 0.12))); }
      },
      topFn: t => { if (!near) { ctx.fillStyle = rgba('#7aa860', 0.5); const p = quadAt(t, 0.2 + ((c * 7 + rw) % 5) * 0.12, 0.7); ell(p[0], p[1], 6, 3, rgba('#7aa860', 0.6)); } },
    });
  };
  // ---- queue everything by row ----
  const blocks = [];
  for (let rw = -1; rw <= ROWS; rw++) for (let c = -1; c <= COLS; c++) {
    const rim = rw < 0 || rw >= ROWS || c < 0 || c >= COLS;
    const k = rim ? 'R' : cellAt(c, rw);
    if (k === 'R') { const h = rw >= ROWS ? 0.3 : rw < 0 ? 0.8 : 0.5; boxShadow(c < 0 ? c + 0.4 : c, rw, c >= COLS ? c + 0.6 : c + 1, rw >= ROWS ? rw + 0.55 : rw + 1, h); addR(rw, Math.abs(c + 0.5 - CAMX) * -1 - 100, () => rimCell(c, rw)); }
    else if (k === 'P') { boxShadow(c + 0.04, rw + 0.04, c + 0.96, rw + 0.96, 0.85); addR(rw, -Math.abs(c + 0.5 - CAMX) - 100, () => pillar(c, rw)); }
    else if (k === 'C') { boxShadow(c + 0.07, rw + 0.08, c + 0.93, rw + 0.9, 0.58); const v = r() < 0.25; addR(rw, -Math.abs(c + 0.5 - CAMX) - 100, () => crate(c, rw, v)); }
  }
  this._ctx.shL = shL; this._ctx.aoL = aoL; this._ctx.CAMX = CAMX;
  await this.part3(ctx);
};
// ===== part 3: bombs, blasts, power-ups, debris =====
GENRES['33'].part3 = async function (ctx) {
  const X = this._ctx; const { r, pj, cellP, scaleAt, roundPoly, soft, ell, line, lerp2, quadAt, floorQuad, cellAt, PAL, PC, INK, dk, lt, addR, blobShadow, box, CAMX } = X;
  // local drawing frame: origin on the floor at world (x, z), 100 units = one tile at that depth
  const at = (x, z, fn, lift = 0) => { const p = pj(x, lift, z), k = scaleAt(z) / 100; ctx.save(); ctx.translate(p[0], p[1]); ctx.scale(k, k); fn(); ctx.restore(); };
  const sh = (path, dark, mid, light, d1 = 4, d2 = 10) => band3(ctx, path, dark, mid, light, d1, d2, null, 0);
  const glowDot = (x, y, rad, col, a = 1) => { const g = ctx.createRadialGradient(x, y, 0, x, y, rad); g.addColorStop(0, rgba(col, a)); g.addColorStop(1, rgba(col, 0)); ctx.fillStyle = g; ctx.fillRect(x - rad, y - rad, rad * 2, rad * 2); };
  X.at = at; X.sh = sh; X.glowDot = glowDot;
  const glowList = []; X.glowList = glowList; // additive light added at the very end (blasts are the brightest thing)

  // ---------- the spark-bulb bomb ----------
  // a smoky glass sphere on three little copper feet, a copper screw cap with a coiled fuse, a core glowing in the owner's colour
  const bomb = (x, z, owner, o = {}) => {
    const col = PC[owner];
    blobShadow(x, z, 0.32, 0.7);
    addR(z, 40 + (z % 1) * 20 + (o.key || 0), () => {
      const p = pj(x, 0, z);
      if (o.ring !== false) { // timer ring on the floor: segments left of the fuse
        at(x, z, () => {
          const segs = 8, left = o.time ?? 6;
          for (let i = 0; i < segs; i++) { const a0 = -Math.PI / 2 + i / segs * 6.283 + 0.06, a1 = a0 + 6.283 / segs - 0.12;
            ctx.beginPath(); ctx.ellipse(0, 0, 46, 33, 0, a0, a1); ctx.strokeStyle = i < left ? (o.hot ? '#fff4c0' : col.c) : rgba('#1c1630', 0.25); ctx.lineWidth = 6; ctx.lineCap = 'round'; ctx.stroke(); }
        });
      }
      at(x, z, () => {
        const sw = o.hot ? 1.6 : 1.35, y0 = -(o.lift || 0);
        ctx.save(); ctx.translate(0, y0); ctx.scale(sw, sw);
        // feet
        for (const fx of [-14, 14, 0]) { ell(fx, fx === 0 ? 3 : -1, 6, 4, '#8a4a22'); }
        // glass body
        const gl = ellP(0, -30, 27, 27);
        ctx.fillStyle = o.hot ? '#fff2d0' : '#2c2a4a'; ctx.fill(gl);
        ctx.save(); ctx.clip(gl);
        const core = ctx.createRadialGradient(-2, -28, 2, 0, -28, o.hot ? 34 : 24);
        core.addColorStop(0, o.hot ? '#ffffff' : lt(col.l, 0.5)); core.addColorStop(0.35, o.hot ? '#fff6b0' : col.c); core.addColorStop(1, rgba(o.hot ? '#ff9a40' : col.d, o.hot ? 0.9 : 0));
        ctx.fillStyle = core; ctx.fillRect(-30, -60, 60, 60);
        if (!o.hot) { // the filament: a little zig-zag spring inside
          line([[-9, -22], [-5, -32], [-1, -24], [3, -34], [7, -24], [10, -32]], lt(col.l, 0.6), 2.5); }
        // glass shading: dark rim lower-right, highlight top-left
        ctx.strokeStyle = rgba('#120e24', o.hot ? 0.15 : 0.55); ctx.lineWidth = 8; ctx.beginPath(); ctx.arc(3, -27, 27, -0.3, 2.2); ctx.stroke();
        ctx.restore();
        strokeP(ctx, gl, o.hot ? '#ff7a2a' : '#141024', 2.5);
        ell(-10, -42, 7, 4.5, rgba('#ffffff', 0.85), -0.6); ell(-16, -32, 2.5, 4, rgba('#ffffff', 0.5), -0.3);
        // copper cap with ridges
        ctx.fillStyle = '#9a4e1e'; ctx.beginPath(); ctx.roundRect(-11, -66, 22, 14, 3); ctx.fill();
        ctx.fillStyle = '#d98a46'; ctx.fillRect(-11, -66, 9, 14);
        for (const yy of [-62, -58]) line([[-11, yy], [11, yy]], '#7a3a14', 1.5);
        ell(0, -66, 11, 4, '#f0b070'); ell(0, -66, 5, 2, '#9a4e1e');
        // coiled fuse and its spark
        ctx.strokeStyle = '#4a3a30'; ctx.lineWidth = 2.5; ctx.beginPath(); ctx.moveTo(0, -67); ctx.bezierCurveTo(8, -76, -6, -80, 4, -88); ctx.stroke();
        const sx = 4, sy = -89;
        ctx.restore();
        glowList.push(() => { at(x, z, () => { glowDot(sx * sw, sy * sw + y0, o.hot ? 50 : 30, o.hot ? '#fff0b0' : '#ffd070', o.hot ? 0.7 : 0.6); if (o.hot) glowDot(0, -40 + y0, 80, '#ffb050', 0.4); }); });
        ctx.save(); ctx.translate(0, y0); ctx.scale(sw, sw);
        fillP(ctx, polyP(star(sx, sy, 10, 3.5, 6, 0.3)), '#fff6c0'); fillP(ctx, polyP(star(sx, sy, 5, 2, 6, 0)), '#ffffff');
        if (o.hot) { // flashing white, about to blow: cracks of light and alert ticks
          for (let i = 0; i < 8; i++) { const a = i / 8 * 6.283 + 0.2; line([[Math.cos(a) * 36, -30 + Math.sin(a) * 36], [Math.cos(a) * 50, -30 + Math.sin(a) * 50]], '#fff4c0', 4); }
        }
        ctx.restore();
      });
      if (o.after) o.after();
    });
  };
  X.bomb = bomb;

  // ---------- blasts: a bright + along the corridors ----------
  // arms: list of [dx, dz, length, endType] endType: 'cap' free end, 'wall' stopped flat against a pillar/crate, 'bomb'
  const blast = (cx, cz, arms) => {
    const k0 = scaleAt(cz + 0.5);
    const W1 = 0.78, LAY = [['#ff5a2a', 1.0], ['#ff9a30', 0.8], ['#ffd84a', 0.58], ['#fff6d0', 0.34]];
    const pts = (x, z) => pj(x, 0.2, z);
    // scorch glow on the floor under the arms
    const floorGlow = (x0, z0, x1, z1) => { ctx.save(); ctx.globalCompositeOperation = 'lighter'; soft(10, () => { ctx.fillStyle = 'rgba(255,140,40,0.35)'; ctx.fill(polyP(floorQuad(x0, z0, x1, z1))); }); ctx.restore(); };
    // vertical arms are cut per row (painter's order); horizontal arms and the centre are drawn with the centre row
    const segPath = (a, b, wpx, layer, capA, capB) => { ctx.save(); ctx.strokeStyle = layer; ctx.lineWidth = wpx; ctx.lineCap = 'butt'; ctx.beginPath(); ctx.moveTo(a[0], a[1]); ctx.lineTo(b[0], b[1]); ctx.stroke();
      if (capA) { ctx.fillStyle = layer; ctx.beginPath(); ctx.arc(a[0], a[1], wpx / 2, 0, 7); ctx.fill(); }
      if (capB) { ctx.fillStyle = layer; ctx.beginPath(); ctx.arc(b[0], b[1], wpx / 2, 0, 7); ctx.fill(); }
      ctx.restore(); };
    const puffs = (a, b, wpx, n, seed) => { const rr = RNG(seed); for (let i = 0; i < n; i++) { const t = (i + rr()) / n; const p = lerp2(a, b, t); const side = i % 2 ? 1 : -1; const dx = b[1] - a[1], dy = -(b[0] - a[0]); const L = Math.hypot(dx, dy) || 1;
      const q = [p[0] + dx / L * side * wpx * 0.36, p[1] + dy / L * side * wpx * 0.36 - wpx * 0.1]; ell(q[0], q[1], wpx * (0.22 + rr() * 0.12), wpx * (0.2 + rr() * 0.1), rr() < 0.5 ? '#ff6a2a' : '#ff8a30'); ell(q[0] - wpx * 0.06, q[1] - wpx * 0.08, wpx * 0.12, wpx * 0.1, '#ffb850'); } };
    const capEnd = (p, wpx, dir) => { // a round, licking flame tip
      for (const [col, f] of LAY) ell(p[0], p[1] - wpx * 0.05, wpx * f * 0.62, wpx * f * 0.55, col);
      for (let i = 0; i < 5; i++) { const a = -Math.PI / 2 + (i - 2) * 0.5; fillP(ctx, polyP([[p[0] + Math.cos(a - 0.2) * wpx * 0.4, p[1] + Math.sin(a - 0.2) * wpx * 0.35], [p[0] + Math.cos(a) * wpx * 0.85, p[1] + Math.sin(a) * wpx * 0.75 - 6], [p[0] + Math.cos(a + 0.2) * wpx * 0.4, p[1] + Math.sin(a + 0.2) * wpx * 0.35]]), i % 2 ? '#ffd84a' : '#ff9a30'); }
    };
    const wallEnd = (p, wpx, dir) => { // flattened against a block, sparks splashing sideways
      for (const [col, f] of LAY) ell(p[0], p[1], wpx * f * (dir[0] ? 0.35 : 0.7), wpx * f * (dir[0] ? 0.62 : 0.3), col);
      for (let i = 0; i < 7; i++) { const a = (dir[0] ? Math.PI / 2 : 0) + (i - 3) * 0.32 + (i % 2) * Math.PI; const L = wpx * (0.5 + (i % 3) * 0.2); line([[p[0], p[1]], [p[0] + Math.cos(a) * L, p[1] + Math.sin(a) * L * 0.7]], '#fff2b0', 3); }
    };
    const C = [cx + 0.5, cz + 0.5];
    // horizontal arms + centre (drawn in the centre row, after its blocks)
    addR(cz, 80, () => {
      const left = arms.find(a => a[0] < 0), right = arms.find(a => a[0] > 0);
      const xa = left ? C[0] - left[2] + (left[3] === 'cap' ? 0.2 : 0.02) : C[0], xb = right ? C[0] + right[2] - (right[3] === 'cap' ? 0.2 : 0.02) : C[0];
      floorGlow(xa - 0.3, cz + 0.1, xb + 0.3, cz + 0.9);
      const a = pts(xa, C[1]), b = pts(xb, C[1]); const wpx = W1 * k0;
      puffs(a, b, wpx, Math.round((xb - xa) * 3), cx * 31 + cz);
      for (const [col, f] of LAY) segPath(a, b, wpx * f, col, false, false);
      // tongues of flame rising off the arm
      const rr = RNG(cx * 7 + cz);
      for (let i = 0; i < (xb - xa) * 4; i++) { const p = lerp2(a, b, rr()); const hgt = wpx * (0.4 + rr() * 0.5); fillP(ctx, polyP([[p[0] - wpx * 0.12, p[1] - wpx * 0.1], [p[0] + (rr() - 0.5) * 10, p[1] - hgt], [p[0] + wpx * 0.12, p[1] - wpx * 0.1]]), rr() < 0.5 ? '#ffe070' : '#fff6d0'); }
      for (const st of arms.filter(q => q[1] !== 0 && q[2] < 1)) { const e = pts(C[0], C[1] + st[1] * 0.46); for (const [col, f] of LAY) segPath(pts(C[0], C[1]), e, wpx * f * 0.9, col, false, false); wallEnd(e, wpx, [0, st[1]]); }
      if (left) (left[3] === 'cap' ? capEnd : wallEnd)(a, wpx, [-1, 0]);
      if (right) (right[3] === 'cap' ? capEnd : wallEnd)(b, wpx, [1, 0]);
      // the burst flower in the middle
      const m = pts(C[0], C[1]);
      for (const [col, f] of LAY) { fillP(ctx, polyP(star(m[0], m[1] - wpx * 0.25, wpx * f * 0.95, wpx * f * 0.6, 8, 0.2)), col); }
      ell(m[0], m[1] - wpx * 0.3, wpx * 0.3, wpx * 0.26, '#ffffff');
      glowList.push(() => { glowDot(m[0], m[1] - wpx * 0.2, wpx * 2.4, '#ff9030', 0.4); glowDot(m[0], m[1] - wpx * 0.2, wpx * 0.9, '#fff0c0', 0.45);
        const n = Math.ceil(xb - xa) + 1; for (let i = 0; i <= n; i++) { const p = lerp2(a, b, i / n); glowDot(p[0], p[1], wpx * 1.1, '#ff8a20', 0.2); } });
    });
    // vertical arms, row by row
    for (const arm of arms.filter(a => a[1] !== 0)) {
      const [, dz, len, end] = arm;
      for (let i = 1; i <= len; i++) {
        const rw = cz + dz * i, last = i === len;
        addR(rw, 80, () => {
          const k = scaleAt(rw + 0.5), wpx = W1 * k;
          const zFrom = dz > 0 ? rw : rw + 1, zTo = last ? (dz > 0 ? rw + (end === 'cap' ? 0.75 : 0.98) : rw + (end === 'cap' ? 0.25 : 0.02)) : (dz > 0 ? rw + 1 : rw);
          const zA = i === 1 ? C[1] : zFrom;
          floorGlow(cx + 0.1, Math.min(zA, zTo), cx + 0.9, Math.max(zA, zTo));
          const a = pts(C[0], zA), b = pts(C[0], zTo);
          puffs(a, b, wpx, 3, rw * 13 + cx);
          for (const [col, f] of LAY) segPath(a, b, wpx * f, col, false, false);
          const rr = RNG(rw * 5 + cx);
          for (let j = 0; j < 4; j++) { const p = lerp2(a, b, rr()); const hgt = wpx * (0.4 + rr() * 0.5); fillP(ctx, polyP([[p[0] - wpx * 0.12, p[1] - wpx * 0.08], [p[0] + (rr() - 0.5) * 10, p[1] - hgt], [p[0] + wpx * 0.12, p[1] - wpx * 0.08]]), rr() < 0.5 ? '#ffe070' : '#fff6d0'); }
          if (last) (end === 'cap' ? capEnd : wallEnd)(b, wpx, [0, dz]);
          glowList.push(() => glowDot((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, wpx * 1.1, '#ff8a20', 0.2));
        });
      }
    }
  };
  X.blast = blast;

  // ---------- breaking crates and debris ----------
  const chunk = (x, y, w, h, rot, col) => { ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.fillStyle = dk(col, 0.35); ctx.fillRect(-w / 2, -h / 2 + 2, w, h); ctx.fillStyle = col; ctx.fillRect(-w / 2, -h / 2, w, h - 2); ctx.fillStyle = rgba('#fff0c8', 0.5); ctx.fillRect(-w / 2, -h / 2, w, 2); ctx.restore(); };
  const rubble = (c, rw, seed) => { addR(rw, 10, () => at(c + 0.5, rw + 0.5, () => { const rr = RNG(seed);
    for (let i = 0; i < 7; i++) { const x = (rr() - 0.5) * 70, y = (rr() - 0.5) * 50; ell(x + 3, y + 3, 9, 4, rgba('#1c1630', 0.25)); chunk(x, y, 10 + rr() * 16, 6 + rr() * 5, rr() * 3, rr() < 0.5 ? PAL.crate : PAL.crateD); } })); };
  const bursting = (c, rw, seed) => { // the crate is breaking right now: a low broken stump and planks flying out
    blobShadow(c + 0.5, rw + 0.5, 0.35, 0.15);
    addR(rw, 60, () => {
      box(c + 0.12, rw + 0.14, c + 0.88, rw + 0.86, 0.16, { top: '#5a3a24', topL: '#6a4630', front: PAL.crateD, side: PAL.crateDD }, { round: 0.05 });
      at(c + 0.5, rw + 0.5, () => { const rr = RNG(seed);
        for (let i = 0; i < 14; i++) { const a = rr() * 6.283, d = 30 + rr() * 70; const x = Math.cos(a) * d, y = -40 + Math.sin(a) * d * 0.7 - rr() * 40;
          chunk(x, y, 12 + rr() * 22, 7 + rr() * 6, rr() * 6, rr() < 0.4 ? PAL.crateL : rr() < 0.5 ? PAL.crate : PAL.crateD);
          if (rr() < 0.5) line([[x * 0.6, y * 0.6 - 10], [x * 0.85, y * 0.85 - 5]], rgba('#fff0c0', 0.6), 2); }
        for (let i = 0; i < 6; i++) { const a = rr() * 6.283; ell(Math.cos(a) * 34, -24 + Math.sin(a) * 18, 16 + rr() * 8, 13, rgba('#d8c8b8', 0.65)); }
      });
    });
  };
  X.rubble = rubble; X.bursting = bursting;
  await this.part4(ctx);
};
// ===== part 4 =====
GENRES['33'].part4 = async function (ctx) {
  const X = this._ctx; const { MAP, ROWS, COLS, bomb, blast, rubble, bursting } = X;
  // rubble left by earlier blasts and crates bursting now
  let sd = 1; for (let rw = 0; rw < ROWS; rw++) for (let c = 0; c < COLS; c++) { if (MAP[rw][c] === 'x') rubble(c, rw, sd++ * 17); if (MAP[rw][c] === 'o') bursting(c, rw, sd++ * 23); }
  // blast A: a full + from (4,6): left breaks a crate, right hits a bomb (chain), up/down end free
  blast(4, 6, [[-1, 0, 3, 'wall'], [1, 0, 3, 'bomb'], [0, -1, 3, 'cap'], [0, 1, 3, 'cap']]);
  // blast B: (9,2) in an open row, the column arms are stopped at once by the pillars above and below
  blast(9, 2, [[-1, 0, 2, 'cap'], [1, 0, 1, 'wall'], [0, -1, 0.3, 'wall'], [0, 1, 0.3, 'wall']]);
  // the chain: the mole's bomb at (7,6) is flashing white, about to go
  bomb(7.5, 6.5, 'mole', { hot: true, time: 0 });
  // a freshly dropped bomb, a kicked bomb sliding, a bomb riding the conveyor
  bomb(7.5, 8.5, 'fox', { time: 8, lift: 0 });
  bomb(7.2, 4.5, 'frog', { time: 4 });
  bomb(2.3, 10.5, 'cat', { time: 5 });
  await this.part5(ctx);
};
// ===== part 5: our cast of four, power-ups, then the HUD on top =====
GENRES['33'].part5 = async function (ctx) {
  const X = this._ctx; const { at, sh, ell, line, addR, blobShadow, PC, INK, glowDot, glowList } = X;
  const T = (path, c, lw = 3) => { sh(path, mix(c, '#1c1630', 0.45), c, mix(c, '#ffffff', 0.32), 4, 12); strokeP(ctx, path, INK, lw); };
  const eye = (x, y, r = 5) => { ell(x, y, r, r * 1.3, INK); ell(x - r * 0.35, y - r * 0.5, r * 0.4, r * 0.4, '#ffffff'); };
  const tri = (pts, c) => T(polyP(pts), c);
  // ---- heads, centred on (0, 0), about 64 units wide; used by the bodies and the HUD portraits ----
  const HEAD = {
    fox(o = {}) {
      tri([[-30, -4], [-36, -44], [-8, -22]], '#ff7a2e'); tri([[30, -4], [36, -44], [8, -22]], '#ff7a2e');
      ell(-27, -24, 5, 9, '#5a2a20', -0.3); ell(27, -24, 5, 9, '#5a2a20', 0.3);
      T(ellP(0, 0, 32, 27), '#ff7a2e');
      fillP(ctx, P(p => { p.moveTo(-26, 6); p.quadraticCurveTo(0, -4, 26, 6); p.quadraticCurveTo(14, 26, 0, 26); p.quadraticCurveTo(-14, 26, -26, 6); }), '#fff0dc');
      eye(-11, -2); eye(11, -2); ell(0, 8, 5, 3.5, INK); line([[-6, 16], [0, 14], [6, 16]], INK, 2);
      // hard hat in her player colour, white stripe, a little lamp
      const hat = P(p => { p.ellipse(0, -16, 29, 22, 0, Math.PI, 0); p.closePath(); });
      T(hat, PC.fox.c); line([[0, -37], [0, -17]], '#fff4e8', 5);
      T(ellP(0, -16, 38, 7), PC.fox.d, 2.5); T(ellP(0, -30, 6, 5), '#ffe27a', 2);
    },
    frog() {
      T(ellP(-17, -20, 14, 13), '#5cc45a'); T(ellP(17, -20, 14, 13), '#5cc45a');
      T(ellP(0, 0, 37, 24), '#5cc45a');
      ell(0, 10, 26, 10, '#b8ea8a');
      line([[-16, 8], [0, 14], [16, 8]], INK, 2.5);
      // goggles worn over the eyes: blue strap, brass rims, tinted glass
      line([[-36, -18], [36, -18]], PC.frog.d, 6);
      for (const s of [-1, 1]) { ell(s * 17, -20, 10, 10, rgba('#cfe8ff', 0.95)); eye(s * 17, -19, 4.5);
        ell(s * 17 - 4, -24, 3, 2, rgba('#ffffff', 0.9)); strokeP(ctx, ellP(s * 17, -20, 11, 11), '#c88a3a', 5); strokeP(ctx, ellP(s * 17, -20, 13.5, 13.5), INK, 2); }
      ell(-26, 2, 5, 3, rgba('#ff8fa0', 0.6)); ell(26, 2, 5, 3, rgba('#ff8fa0', 0.6));
    },
    mole(o = {}) {
      T(ellP(0, 0, 32, 29), '#8a6a5a');
      ell(-24, -20, 6, 5, '#6a4e42'); ell(24, -20, 6, 5, '#6a4e42');
      if (o.dazed) { for (const s of [-1, 1]) { ctx.save(); ctx.strokeStyle = INK; ctx.lineWidth = 2.2; ctx.beginPath();
        for (let t = 0; t < 12; t++) { const a = t * 0.9, rr = 0.6 * t; ctx.lineTo(s * 12 + Math.cos(a) * rr, -6 + Math.sin(a) * rr); } ctx.stroke(); ctx.restore(); } }
      else { line([[-16, -6], [-8, -6]], INK, 3); line([[8, -6], [16, -6]], INK, 3); }
      ell(-20, 6, 5, 3, rgba('#ff9fb0', 0.55)); ell(20, 6, 5, 3, rgba('#ff9fb0', 0.55));
      // the drill nose: a yellow collar and a silver cone with a spiral groove
      T(ellP(0, 4, 12, 7), PC.mole.c, 2.5);
      const cone = polyP([[-10, 6], [10, 6], [0, 34]]); T(cone, '#c8ccd8', 2.5);
      for (const y of [12, 19, 26]) { const w = (34 - y) / 28 * 10; line([[-w, y - 2], [w, y + 2]], '#6a6e80', 2); }
    },
    cat() {
      tri([[-28, -6], [-28, -44], [-6, -24]], '#d8d2e6'); tri([[28, -6], [28, -44], [6, -24]], '#d8d2e6');
      ell(-24, -22, 4, 8, '#ff9fb8'); ell(24, -22, 4, 8, '#ff9fb8');
      T(ellP(0, 0, 31, 26), '#d8d2e6');
      for (const x of [-7, 0, 7]) line([[x, -25], [x * 0.8, -16]], '#8a80a0', 3);
      eye(-11, -1); eye(11, -1); fillP(ctx, polyP([[-4, 7], [4, 7], [0, 11]]), '#ff7aa0');
      line([[0, 11], [-5, 15]], INK, 1.8); line([[0, 11], [5, 15]], INK, 1.8);
      for (const s of [-1, 1]) { line([[s * 14, 9], [s * 34, 5]], INK, 1.4); line([[s * 14, 12], [s * 34, 14]], INK, 1.4); }
      // courier cap in her player colour
      const cap = P(p => { p.ellipse(0, -18, 24, 13, 0, Math.PI, 0); p.closePath(); }); T(cap, PC.cat.c); T(ellP(14, -18, 16, 5, 0.1), PC.cat.d, 2);
    },
  };
  X.HEAD = HEAD;
  // ---- a toy body: legs, torso, arms, head. Coordinates in local units, feet on y = 0 ----
  const body = (o) => {
    const c = o.col, tr = o.trousers || mix(c.d, '#2a2236', 0.35);
    ctx.save(); ctx.rotate(o.lean || 0);
    if (o.back) o.back();
    for (const [hx, fx, fy] of o.legs) { T(capP(hx, -40, fx, fy - 6, 9, 8), tr, 2.5); T(ellP(fx + (o.toe || 4) * Math.sign(fx - hx || 1), fy - 4, 12, 7), '#3a3048', 2.5); }
    const torso = rrP(-24, -80, 48, 46, 18); T(torso, c.c);
    line([[-14, -44], [14, -44]], c.d, 4);
    if (o.chest) o.chest();
    for (const [sx, ex, ey] of o.arms) { T(capP(sx, -70, ex, ey, 7.5, 7), c.c, 2.5); T(ellP(ex, ey, 9, 9), o.skin, 2.5); }
    ctx.save(); ctx.translate(o.headX || 0, -104); ctx.rotate(o.headTilt || 0); HEAD[o.who](o); ctx.restore();
    if (o.front) o.front();
    ctx.restore();
  };
  const SC = 1.25; // characters are chunky: about 1.6 tiles tall from feet to hat
  // row: the paint-order row (default: where he stands); a later row draws him over a blast that runs past him
  const place = (x, z, fn, flip = false, row = z) => { blobShadow(x, z, 0.28, 1.2); addR(row, 50 + (z % 1) * 20, () => at(x, z, () => { ctx.scale(flip ? -SC : SC, SC); fn(); })); };

  // RUSK the fox (red) just dropped her bomb: arm still out over it, little "plop" arcs
  place(8.32, 8.4, () => body({ who: 'fox', col: PC.fox, skin: '#ff7a2e', legs: [[-9, -14, 0], [9, 12, 0]], arms: [[-20, -34, -46], [20, 38, -58]], headTilt: -0.08,
    chest: () => { ctx.fillStyle = '#ffe27a'; ctx.fillRect(-20, -62, 40, 6); },
    back: () => { T(P(p => { p.moveTo(-18, -44); p.quadraticCurveTo(-60, -40, -58, -78); p.quadraticCurveTo(-40, -56, -16, -60); p.closePath(); }), '#ff7a2e', 2.5); ell(-56, -74, 6, 6, '#fff0dc'); } }), true);
  // PEBBLE the frog (blue) kicks his bomb: one leg straight out, speed streaks in front of the sliding bomb
  place(6.05, 4.42, () => body({ who: 'frog', col: PC.frog, skin: '#5cc45a', legs: [[-8, -16, 0], [10, 44, -22]], toe: 8, lean: -0.12, arms: [[-20, -46, -82], [20, 30, -88]],
    chest: () => { for (const s of [-1, 1]) T(rrP(s * 12 - 4, -80, 8, 22, 3), PC.frog.d, 2); ell(-8, -50, 3, 3, '#ffe27a'); ell(8, -50, 3, 3, '#ffe27a'); } }));
  addR(4.5, 45, () => at(6.7, 4.5, () => { for (const [y, w] of [[-30, 60], [-46, 44], [-14, 36]]) line([[10, y], [10 + w, y]], rgba('#ffffff', 0.8), 4); }));
  // MIMI the cat (purple) runs from the blast, looking back, scarf flying
  addR(2.5, 45, () => at(4.5, 2.5, () => { for (const [y, w] of [[-60, 50], [-90, 36], [-30, 40]]) line([[30, y], [30 + w, y]], rgba('#ffffff', 0.75), 4); }));
  place(3.75, 2.5, () => body({ who: 'cat', col: PC.cat, skin: '#d8d2e6', legs: [[-8, -34, -8], [8, 22, 0]], lean: 0.2, headTilt: 0.15, headX: 4, arms: [[-20, 6, -40], [20, -26, -96]],
    back: () => { T(P(p => { p.moveTo(10, -80); p.bezierCurveTo(40, -96, 50, -70, 84, -84); p.lineTo(80, -66); p.bezierCurveTo(54, -58, 36, -76, 14, -66); p.closePath(); }), PC.cat.c, 2.5);
      T(rrP(16, -70, 26, 24, 6), '#c89a5a', 2.5); },
    front: () => { T(rrP(-22, -86, 44, 12, 6), PC.cat.l, 2.5); ell(-38, -132, 4, 7, rgba('#9ad8ff', 0.95)); } }), true);
  // DUGG the mole (yellow) is caught: sooty, wobbling, stars circling his head. No hurt, just dazed.
  place(4.5, 4.55, () => {
    ctx.save(); ctx.rotate(0.12);
    for (const s of [-1, 1]) T(ellP(s * 16, -4, 13, 7), '#3a3048', 2.5);
    const ball = ellP(0, -52, 38, 46); T(ball, '#8a6a5a');
    ctx.save(); ctx.clip(ball); T(rrP(-40, -46, 80, 50, 0), PC.mole.c, 0); line([[-40, -46], [40, -46]], INK, 3); ctx.restore(); strokeP(ctx, ball, INK, 3);
    for (const s of [-1, 1]) { T(rrP(s * 14 - 4, -60, 8, 18, 3), PC.mole.d, 2); }
    for (const s of [-1, 1]) T(ellP(s * 40, -70, 10, 8, s * 0.6), '#c8a090', 2.5);
    ctx.save(); ctx.translate(0, -78); HEAD.mole({ dazed: true }); ctx.restore();
    for (const [x, y, r] of [[-20, -30, 9], [18, -86, 7], [-26, -96, 6], [24, -40, 8]]) ell(x, y, r, r * 0.7, rgba('#2a2236', 0.35));
    // a ring of three stars over his head
    strokeP(ctx, ellP(0, -122, 34, 9), rgba('#fff4c0', 0.7), 2.5);
    for (const [a, s] of [[0.4, 11], [2.5, 9], [4.4, 10]]) { const sx = Math.cos(a) * 34, sy = -122 + Math.sin(a) * 9; fillP(ctx, polyP(star(sx, sy, s, s * 0.45)), '#ffe25a'); strokeP(ctx, polyP(star(sx, sy, s, s * 0.45)), INK, 2); }
    ctx.restore();
  }, false, 6.9);
  // ---- power-ups popping out of broken crates ----
  const ICON = {
    bomb: () => { T(ellP(0, 4, 13, 13), '#2c2a4a', 2); T(rrP(-5, -14, 10, 7, 2), '#c8743a', 2); line([[-1, 10], [3, 0], [6, 8]], '#ffe27a', 2.5); },
    blast: () => { for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) line([[0, 0], [dx * 17, dy * 17]], '#fff6d0', 8); fillP(ctx, polyP(star(0, 0, 11, 6, 8)), '#ff9a30'); },
    speed: () => { fillP(ctx, polyP([[4, -18], [-10, 3], [0, 3], [-4, 18], [11, -4], [1, -4]]), '#fff6d0'); strokeP(ctx, polyP([[4, -18], [-10, 3], [0, 3], [-4, 18], [11, -4], [1, -4]]), INK, 2); },
    kick: () => { T(P(p => { p.moveTo(-10, -16); p.lineTo(2, -16); p.lineTo(2, 2); p.quadraticCurveTo(16, 2, 16, 12); p.lineTo(-10, 12); p.closePath(); }), '#ff8a3a', 2); line([[-18, 4], [-26, 4]], '#ffffff', 3); },
  };
  const pick = (x, z, kind, bg, lift) => { blobShadow(x, z, 0.2, 0.2);
    addR(z, 70, () => at(x, z, () => {
      ctx.save(); ctx.translate(0, -lift); ctx.scale(1.25, 1.25);
      T(rrP(-24, -58, 48, 48, 12), bg); ctx.fillStyle = rgba('#ffffff', 0.25); ctx.fillRect(-18, -54, 36, 6);
      ctx.save(); ctx.translate(0, -34); ICON[kind](); ctx.restore();
      for (const [sx, sy, s] of [[-32, -62, 6], [30, -24, 5], [26, -70, 4]]) fillP(ctx, polyP(star(sx, sy, s, s * 0.4)), '#fff6c0');
      ctx.restore(); }));
    glowList.push(() => at(x, z, () => glowDot(0, -lift * 1.25 - 42, 70, '#ffe0a0', 0.35))); };
  pick(10.5, 2.5, 'bomb', '#3f6fd8', 70);   // the crate bursting top-right: +1 bomb jumps out
  pick(1.5, 6.5, 'blast', '#e04a2a', 60);   // the crate bursting on the left: a longer blast
  pick(10.5, 8.5, 'speed', '#2fae6a', 8);   // resting on the rubble of an older crate
  pick(2.5, 4.5, 'kick', '#8a5ad8', 8);
  await this.finish(ctx);
  this.hud(ctx);
};
// ===== the top HUD: four portraits with wins, the round timer and the sudden-death hint =====
GENRES['33'].hud = function (ctx) {
  const { PC, INK, HEAD } = this._ctx;
  const bar = rrP(24, 10, W - 48, 92, 22); ctx.save(); ctx.shadowColor = rgba('#000000', 0.35); ctx.shadowBlur = 14; ctx.shadowOffsetY = 4; fillP(ctx, bar, rgba('#1c1630', 0.88)); ctx.restore(); strokeP(ctx, bar, rgba('#ffffff', 0.18), 2);
  const players = [['fox', 2, false], ['frog', 1, false], ['mole', 0, true], ['cat', 1, false]];
  const slotX = [60, 430, W - 750, W - 380];
  players.forEach(([who, wins, out], i) => {
    const col = PC[who], x = slotX[i], y = 18;
    const fr = rrP(x, y, 76, 76, 16); fillP(ctx, fr, out ? '#4a4458' : col.c); strokeP(ctx, fr, INK, 3);
    ctx.save(); ctx.beginPath(); ctx.roundRect(x + 3, y + 3, 70, 70, 13); ctx.clip(); fillP(ctx, rrP(x, y + 40, 76, 40, 0), rgba('#000000', 0.18));
    ctx.translate(x + 38, y + 48); ctx.scale(0.95, 0.95); HEAD[who](out ? { dazed: true } : {}); ctx.restore();
    fillP(ctx, polyP(star(x + 70, y + 8, 14, 6)), col.c); strokeP(ctx, polyP(star(x + 70, y + 8, 14, 6)), INK, 2.5);
    htext(ctx, col.name, x + 92, y + 34, { size: 28, fill: '#ffffff' });
    htext(ctx, out ? 'DAZED' : 'P' + (i + 1), x + 92, y + 66, { size: 18, weight: 700, fill: out ? '#ffb0a0' : '#c9c0e0' });
    for (let k = 0; k < 3; k++) { const p = ellP(x + 170 + k * 34, y + 60, 12, 12); fillP(ctx, p, k < wins ? '#ffd23a' : rgba('#ffffff', 0.12)); strokeP(ctx, p, k < wins ? INK : rgba('#ffffff', 0.35), 2.5);
      if (k < wins) fillP(ctx, polyP(star(x + 170 + k * 34, y + 60, 7, 3)), '#fff8d8'); }
  });
  // round timer in the middle with a little clock, then the sudden-death hint
  const cx = W / 2; const tb = rrP(cx - 120, 16, 240, 56, 16); fillP(ctx, tb, '#2e2648'); strokeP(ctx, tb, rgba('#ffffff', 0.25), 2);
  const clk = ellP(cx - 78, 44, 16, 16); fillP(ctx, clk, '#fff4d8'); strokeP(ctx, clk, INK, 3); ctx.save(); ctx.strokeStyle = INK; ctx.lineWidth = 3; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(cx - 78, 44); ctx.lineTo(cx - 78, 34); ctx.moveTo(cx - 78, 44); ctx.lineTo(cx - 70, 48); ctx.stroke(); ctx.restore();
  htext(ctx, '0:47', cx + 20, 58, { size: 42, fill: '#ffffff', align: 'center' });
  const hint = rrP(cx - 200, 76, 400, 24, 12); fillP(ctx, hint, '#ff5a3a');
  htext(ctx, 'SUDDEN DEATH IN 0:17  -  WALLS CLOSE IN', cx, 94, { size: 15, weight: 800, fill: '#ffffff', align: 'center' });
};
GENRES['33'].finish = async function (ctx) {
  const { rows, shL, aoL, glowList } = this._ctx;
  ctx.save(); ctx.globalAlpha = 0.5; ctx.filter = 'blur(10px)'; ctx.globalCompositeOperation = 'multiply'; ctx.drawImage(aoL, 0, 0); ctx.restore();
  ctx.save(); ctx.globalAlpha = 0.3; ctx.filter = 'blur(3px)'; ctx.drawImage((() => { const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d'); x.drawImage(shL, 0, 0); x.globalCompositeOperation = 'source-in'; x.fillStyle = '#2a2060'; x.fillRect(0, 0, W, H); return c; })(), 0, 0); ctx.restore();
  for (const row of rows) { row.sort((a, b) => a.key - b.key); for (const d of row) d.fn(); }
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (const g of glowList) g(); ctx.restore();
};
