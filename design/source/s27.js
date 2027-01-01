// Style 27 Stylized 3D, top-down. The soft "mobile 3D" look drawn in HD vector: a 3/4 top-down camera, chunky toy-like
// shapes, 2-3 cel bands per surface, soft ambient occlusion where things meet the ground, long cool cast shadows from a
// warm low sun at the top-left. Scene: a horde-survival fight on an overgrown city road under a timber footbridge.
GENRES['27'] = {
  posterize: 6,
  draw(ctx) {
    const r = RNG(2727);
    const K = 0.78; // ground foreshortening of the 3/4 camera
    const INK = '#2a2438';
    const PAL = {
      asph: '#7d7584', asphL: '#8f8794', asphD: '#655e6e', curb: '#c9c2bc', curbD: '#9a928e', line: '#efe6c8',
      grass: '#8fb06a', grassL: '#a8c47a', grassD: '#6f9258', dirt: '#b89a74', dirtD: '#97795c',
      bldg: '#8aa6bc', bldgL: '#a8c2d4', bldgD: '#647e98', roof: '#b4c6cc', roofD: '#90a4ac',
      wood: '#a8683e', woodL: '#c8864e', woodD: '#7a4a30', woodDD: '#5a3426',
      van: '#f2b632', vanL: '#ffd25c', vanD: '#c98a22', vanDD: '#9a6418', glass: '#3d5470', glassL: '#7aa0c0',
      leaf: '#5f9a4e', leafL: '#86bc5a', leafD: '#3f7444', pine: '#4a7c5a', pineL: '#68a06a', trunk: '#7a5236',
      shadow: 'rgba(52,44,96,0.34)', ao: 'rgba(30,24,60,0.5)',
    };
    const dk = (c, t = 0.55) => mix(c, '#1e1830', t);
    // ---------- helpers ----------
    const soft = (draw, blur, col) => { ctx.save(); ctx.filter = `blur(${blur}px)`; ctx.fillStyle = col; draw(); ctx.restore(); };
    const ell = (x, y, rx, ry, col) => { ctx.fillStyle = col; ctx.beginPath(); ctx.ellipse(x, y, Math.max(0.1, rx), Math.max(0.1, ry), 0, 0, 7); ctx.fill(); };
    const contact = (x, y, rx, a = 0.5) => soft(() => { ctx.beginPath(); ctx.ellipse(x, y, rx, rx * 0.42, 0, 0, 7); ctx.fill(); }, 4, `rgba(30,24,60,${a})`);
    const cast = (x, y, rx, ry, len, a = 0.3) => soft(() => { ctx.beginPath(); ctx.ellipse(x + len * 0.55, y + len * 0.18, rx + len * 0.35, ry + len * 0.08, 0.32, 0, 7); ctx.fill(); }, 7, `rgba(52,44,110,${a})`);
    // a box on the ground plane, rotated, seen from the 3/4 camera: visible walls shaded by which way they face, then the roof
    const prism = (cx, cy, w, d, hh, ang, top, side, opts = {}) => {
      const ca = Math.cos(ang), sa = Math.sin(ang);
      const loc = [[-w / 2, -d / 2], [w / 2, -d / 2], [w / 2, d / 2], [-w / 2, d / 2]];
      const g = loc.map(([u, v]) => [cx + u * ca - v * sa, cy + (u * sa + v * ca) * K - (opts.z || 0)]);
      const t = g.map(([x, y]) => [x, y - hh]);
      const walls = [];
      for (let i = 0; i < 4; i++) {
        const j = (i + 1) % 4; const ex = loc[j][0] - loc[i][0], ey = loc[j][1] - loc[i][1];
        const nx = ey, ny = -ex; const wnx = nx * ca - ny * sa, wny = nx * sa + ny * ca; const L = Math.hypot(wnx, wny);
        if (wny / L > 0.02) walls.push({ i, j, nx: wnx / L, ny: wny / L });
      }
      for (const wl of walls) {
        const shade = wl.nx < -0.3 ? 0.0 : wl.nx > 0.3 ? 0.36 : 0.18;
        const col = mix(side, '#2a2050', shade);
        const quad = polyP([g[wl.i], g[wl.j], t[wl.j], t[wl.i]]);
        ctx.fillStyle = col; ctx.fill(quad);
        // soft occlusion at the foot of every wall
        ctx.save(); ctx.clip(quad); const gr = ctx.createLinearGradient(0, Math.max(g[wl.i][1], g[wl.j][1]), 0, Math.max(g[wl.i][1], g[wl.j][1]) - hh * 0.6);
        gr.addColorStop(0, 'rgba(30,24,60,0.35)'); gr.addColorStop(1, 'rgba(30,24,60,0)'); ctx.fillStyle = gr; ctx.fill(quad); ctx.restore();
        if (opts.wall) opts.wall(g[wl.i], g[wl.j], t[wl.j], t[wl.i], wl);
        strokeP(ctx, quad, dk(col, 0.5), 2);
      }
      const roof = polyP(t); ctx.fillStyle = top; ctx.fill(roof);
      if (opts.roof) opts.roof(t);
      // bevel: light edge on the top-left edges of the roof
      ctx.save(); ctx.lineCap = 'round'; ctx.strokeStyle = rgba('#fffbe8', 0.55); ctx.lineWidth = 3;
      for (let i = 0; i < 4; i++) { const a = t[i], b = t[(i + 1) % 4]; const mx = (a[0] + b[0]) / 2 - cx, my = (a[1] + b[1]) / 2 - (cy - hh); if (mx + my * 1.4 < 0) { ctx.beginPath(); ctx.moveTo(a[0], a[1]); ctx.lineTo(b[0], b[1]); ctx.stroke(); } }
      ctx.restore();
      strokeP(ctx, roof, dk(top, 0.5), 2);
      return { g, t };
    };
    const prismShadow = (cx, cy, w, d, hh, ang, a = 0.32) => {
      const ca = Math.cos(ang), sa = Math.sin(ang);
      const g = [[-w / 2, -d / 2], [w / 2, -d / 2], [w / 2, d / 2], [-w / 2, d / 2]].map(([u, v]) => [cx + u * ca - v * sa, cy + (u * sa + v * ca) * K]);
      const sx = hh * 0.62, sy = hh * 0.2;
      soft(() => { ctx.beginPath(); for (const [x, y] of g) { ctx.moveTo(x, y); } ctx.beginPath(); const pts = [...g, ...g.map(([x, y]) => [x + sx, y + sy])];
        // convex hull of the footprint and its shifted copy
        pts.sort((p, q) => p[0] - q[0] || p[1] - q[1]); const cr = (o, a2, b) => (a2[0] - o[0]) * (b[1] - o[1]) - (a2[1] - o[1]) * (b[0] - o[0]);
        const lo = [], up = []; for (const p of pts) { while (lo.length >= 2 && cr(lo[lo.length - 2], lo[lo.length - 1], p) <= 0) lo.pop(); lo.push(p); }
        for (const p of pts.slice().reverse()) { while (up.length >= 2 && cr(up[up.length - 2], up[up.length - 1], p) <= 0) up.pop(); up.push(p); }
        const hull = lo.slice(0, -1).concat(up.slice(0, -1)); ctx.moveTo(hull[0][0], hull[0][1]); for (const p of hull) ctx.lineTo(p[0], p[1]); ctx.closePath(); ctx.fill(); }, 6, `rgba(52,44,110,${a})`);
    };

    // ---------- ground: grass verges, dirt patches ----------
    vgradFill(ctx, 0, 0, W, H, [[0, '#86a866'], [1, '#93b36c']]);
    for (let i = 0; i < 70; i++) { const x = r() * W, y = r() * H, s = 30 + r() * 90; ell(x, y, s, s * K * 0.6, rgba(r() < 0.5 ? PAL.grassL : PAL.grassD, 0.35)); }
    for (let i = 0; i < 16; i++) { const x = r() * W, y = r() * H, s = 40 + r() * 70; ell(x, y, s, s * K * 0.5, rgba(PAL.dirt, 0.55)); ell(x + 6, y + 4, s * 0.6, s * K * 0.3, rgba(PAL.dirtD, 0.3)); }
    // ---------- the road: a wide cracked asphalt band running up the screen, curbs and sidewalks ----------
    const RL = y => 520 + (1080 - y) * 0.36, RR = y => 1330 + (1080 - y) * 0.36; // road edges (screen x) at screen y
    const band = (off0, off1, col) => { ctx.fillStyle = col; ctx.beginPath(); ctx.moveTo(RL(-20) + off0, -20); ctx.lineTo(RR(-20) + off1, -20); ctx.lineTo(RR(1100) + off1, 1100); ctx.lineTo(RL(1100) + off0, 1100); ctx.closePath(); ctx.fill(); };
    band(-70, 70, PAL.curbD); band(-62, 62, PAL.curb);
    for (let y = -40; y < 1100; y += 46) { for (const side of [-1, 1]) { const x = side < 0 ? RL(y) - 62 : RR(y) + 4; ctx.strokeStyle = rgba(PAL.curbD, 0.8); ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + 58, y); ctx.stroke(); } }
    band(-6, 6, '#58515f'); band(0, 0, PAL.asph);
    // asphalt mottling and patches
    ctx.save(); ctx.beginPath(); ctx.moveTo(RL(-20), -20); ctx.lineTo(RR(-20), -20); ctx.lineTo(RR(1100), 1100); ctx.lineTo(RL(1100), 1100); ctx.closePath(); ctx.clip();
    for (let i = 0; i < 60; i++) { const y = r() * H, x = RL(y) + r() * (RR(y) - RL(y)), s = 20 + r() * 60; ell(x, y, s, s * K * 0.5, rgba(r() < 0.5 ? PAL.asphL : PAL.asphD, 0.4)); }
    // patched squares
    for (const [x, y, ww, hh2] of [[1060, 820, 120, 60], [900, 360, 90, 50], [1280, 520, 70, 90]]) { ctx.fillStyle = rgba(PAL.asphD, 0.7); ctx.fillRect(x, y, ww, hh2); ctx.strokeStyle = rgba('#4e4856', 0.6); ctx.lineWidth = 2; ctx.strokeRect(x, y, ww, hh2); }
    // centre dashes (faded), following the road's lean
    for (let y = -30; y < 1100; y += 110) { const xc = (RL(y) + RR(y)) / 2; ctx.fillStyle = rgba(PAL.line, 0.85); ctx.beginPath(); ctx.moveTo(xc - 7, y); ctx.lineTo(xc + 7, y); ctx.lineTo(xc + 7 - 22, y + 60); ctx.lineTo(xc - 7 - 22, y + 60); ctx.closePath(); ctx.fill(); }
    // edge lines
    for (const off of [26, -26]) { ctx.strokeStyle = rgba(PAL.line, 0.55); ctx.lineWidth = 6; ctx.setLineDash([80, 40]); ctx.beginPath(); const f = off > 0 ? RL : RR; ctx.moveTo(f(-20) + off, -20); ctx.lineTo(f(1100) + off, 1100); ctx.stroke(); }
    ctx.setLineDash([]);
    // cracks with grass growing out of them
    const crack = (x, y, n) => { ctx.strokeStyle = '#4a4352'; ctx.lineWidth = 3; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(x, y); let cx = x, cy = y; for (let i = 0; i < n; i++) { cx += (r() - 0.3) * 50; cy += (r() - 0.5) * 34; ctx.lineTo(cx, cy); if (r() < 0.5) { ctx.moveTo(cx, cy); ctx.lineTo(cx + (r() - 0.5) * 40, cy + (r() - 0.5) * 30); ctx.moveTo(cx, cy); } } ctx.stroke();
      for (let i = 0; i < n; i++) { const gx = x + (r() - 0.2) * 40 * i * 0.6, gy = y + (r() - 0.5) * 30; for (let k = 0; k < 4; k++) { ctx.strokeStyle = k % 2 ? PAL.grassL : PAL.grass; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(gx, gy); ctx.lineTo(gx + (k - 1.5) * 4, gy - 10 - r() * 6); ctx.stroke(); } } };
    crack(760, 980, 6); crack(1180, 300, 5); crack(860, 560, 4); crack(1380, 860, 5); crack(1040, 140, 4);
    ctx.restore();
    // ---------- ground litter: grass tufts, pebbles, little flowers on the verges ----------
    const onRoad = (x, y) => x > RL(y) - 70 && x < RR(y) + 70;
    for (let i = 0; i < 220; i++) {
      const x = r() * W, y = r() * H; if (onRoad(x, y)) continue;
      if (r() < 0.6) { for (let k = 0; k < 5; k++) { ctx.strokeStyle = k % 2 ? PAL.grassL : PAL.grassD; ctx.lineWidth = 3; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(x + k * 3 - 6, y); ctx.lineTo(x + (k - 2) * 5, y - 10 - r() * 8); ctx.stroke(); } }
      else if (r() < 0.6) { ell(x + 2, y + 2, 6, 4, rgba(INK, 0.25)); ell(x, y, 6, 4, '#b8b0a8'); ell(x - 1, y - 1, 3, 2, '#d8d2c8'); }
      else { for (let k = 0; k < 5; k++) { const a = k / 5 * 6.28; ell(x + Math.cos(a) * 4, y + Math.sin(a) * 3, 3, 2.5, r() < 0.5 ? '#fff4e0' : '#ffd0e0'); } ell(x, y, 2, 2, '#ffc040'); }
    }
    // a few litter props on the road: a traffic cone on its side, a tyre, rubble
    const drawables = [];
    const add = (y, fn) => drawables.push({ y, fn });
    // ---------- buildings at the top edge (behind everything) ----------
    const windows = (rowY0, rowY1, cols) => (a, b, c, d, wl) => {
      if (wl.ny < 0.5) return;
      for (let rr = 0; rr < 3; rr++) for (let k = 0; k < cols; k++) {
        const u0 = (k + 0.25) / cols, u1 = (k + 0.75) / cols, v0 = rowY0 + rr * (rowY1 - rowY0) / 3, v1 = v0 + (rowY1 - rowY0) / 3 * 0.6;
        const P2 = (u, v) => [a[0] + (b[0] - a[0]) * u + (d[0] - a[0]) * v, a[1] + (b[1] - a[1]) * u + (d[1] - a[1]) * v];
        const q = polyP([P2(u0, v0), P2(u1, v0), P2(u1, v1), P2(u0, v1)]);
        const broken = r() < 0.3;
        ctx.fillStyle = broken ? '#2c3448' : '#4a6480'; ctx.fill(q); strokeP(ctx, q, '#3a4a60', 2);
        if (!broken) { const [x1, y1] = P2(u0 + 0.05, v1 - 0.02), [x2, y2] = P2(u1 - 0.3, v0 + 0.02); ctx.strokeStyle = rgba('#cfe4f0', 0.6); ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(x1, y1); ctx.lineTo(x2, y2); ctx.stroke(); }
      }
    };
    prismShadow(200, 150, 400, 210, 210, 0, 0.3);
    prism(200, 150, 400, 210, 210, 0, PAL.roof, PAL.bldg, { wall: windows(0.15, 0.85, 5), roof: t => { prism(120, 60 - 210, 60, 40, 26, 0, '#d0dade', '#9aaab4'); ell(300, -100, 22, 16, '#7a8a94'); } });
    prismShadow(1760, 130, 420, 230, 170, 0, 0.3);
    prism(1760, 130, 420, 230, 170, 0, PAL.roof, PAL.bldgD, { wall: windows(0.2, 0.85, 5), roof: t => { prism(1700, 70 - 170, 70, 46, 24, 0, '#d0dade', '#9aaab4'); } });
    // ---------- the timber footbridge crossing the road ----------
    const BZ = 140, BY = 360, BD = 96; // deck height, ground y of the bridge centre, depth
    const posts = [120, 520, 900, 1300, 1700];
    for (const px_ of posts) for (const side of [-1, 1]) prismShadow(px_, BY + side * BD * 0.42, 20, 20, BZ, 0, 0.22);
    // long shadow of the deck itself
    soft(() => { ctx.beginPath(); ctx.moveTo(-40, BY - 30 + 40); ctx.lineTo(1980, BY - 30 + 40); ctx.lineTo(1980, BY + 60 + 40); ctx.lineTo(-40, BY + 60 + 40); ctx.closePath(); ctx.fill(); }, 10, 'rgba(52,44,110,0.26)');
    const backPosts = () => { for (const px_ of posts) prism(px_, BY - BD * 0.42, 20, 20, BZ, 0, PAL.woodL, PAL.wood); };
    const frontPosts = () => {
      for (let i = 0; i < posts.length; i++) {
        const px_ = posts[i]; prism(px_, BY + BD * 0.42, 22, 22, BZ, 0, PAL.woodL, PAL.wood);
        if (i < posts.length - 1) { // X braces between front posts
          const x0 = px_ + 10, x1 = posts[i + 1] - 10, yb = BY + BD * 0.42 * K + 8, yt = yb - BZ + 10;
          for (const [a1, b1, a2, b2] of [[x0, yb - 6, x1, yt], [x0, yt, x1, yb - 6]]) { ctx.strokeStyle = PAL.woodDD; ctx.lineWidth = 12; ctx.beginPath(); ctx.moveTo(a1, b1); ctx.lineTo(a2, b2); ctx.stroke(); ctx.strokeStyle = PAL.wood; ctx.lineWidth = 8; ctx.stroke(); ctx.strokeStyle = PAL.woodL; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(a1, b1 - 3); ctx.lineTo(a2, b2 - 3); ctx.stroke(); }
        }
      }
    };
    const deck = () => {
      const { t } = prism(910, BY, 2000, BD, 26, 0, PAL.woodL, PAL.woodD, { z: BZ });
      // planks across the deck
      ctx.save(); ctx.clip(polyP(t));
      for (let x = -100; x < 2000; x += 26) { ctx.strokeStyle = rgba(PAL.woodD, 0.7); ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(x, t[0][1]); ctx.lineTo(x, t[2][1]); ctx.stroke(); if (r() < 0.25) { ctx.fillStyle = rgba(PAL.woodD, 0.35); ctx.fillRect(x, t[0][1], 26, t[2][1] - t[0][1]); } }
      ctx.fillStyle = rgba('#fff2d0', 0.12); ctx.fillRect(-100, t[0][1], 2100, 10);
      // a broken gap in the planks with a sign of ruin
      ctx.fillStyle = '#3a2a30'; ctx.beginPath(); ctx.moveTo(660, t[0][1] + 14); ctx.lineTo(730, t[0][1] + 8); ctx.lineTo(742, t[2][1] - 18); ctx.lineTo(676, t[2][1] - 10); ctx.closePath(); ctx.fill();
      ctx.restore();
      // railings: a back rail and a front rail with posts
      for (const [ry, front] of [[t[0][1] + 4, false], [t[2][1] - 2, true]]) {
        for (let x = -20; x < 1960; x += 70) { ctx.fillStyle = front ? PAL.woodD : PAL.wood; ctx.fillRect(x - 4, ry - 40, 8, 40); }
        ctx.fillStyle = front ? PAL.wood : PAL.woodD; ctx.fillRect(-20, ry - 44, 1980, 9); ctx.fillStyle = PAL.woodL; ctx.fillRect(-20, ry - 44, 1980, 3);
        if (front) { ctx.fillStyle = PAL.woodD; ctx.fillRect(-20, ry - 22, 1980, 6); }
      }
    };
    // stairs from the deck down to the right-hand verge
    const stairs = () => {
      const x0 = 1540, yg0 = BY + BD * 0.42 * K + 10, ybot = 590, n = 10;
      for (let i = n - 1; i >= 0; i--) {
        const t0 = (i + 0.5) / n, yg = yg0 + (ybot - yg0) * t0, x = x0 + 40 * t0;
        prism(x + 50, yg, 100, 26, 10, 0, PAL.woodL, PAL.wood, { z: BZ * (1 - t0) });
      }
      for (const dx of [0, 100]) { ctx.strokeStyle = PAL.woodDD; ctx.lineWidth = 12; ctx.beginPath(); ctx.moveTo(x0 + dx, yg0 - BZ - 4); ctx.lineTo(x0 + 40 + dx, ybot + 10); ctx.stroke(); ctx.strokeStyle = PAL.wood; ctx.lineWidth = 7; ctx.stroke(); }
      for (const dx of [0, 100]) prism(x0 + 40 + dx, ybot + 6, 14, 14, 30, 0, PAL.woodL, PAL.wood);
    };
    // ---------- trees ----------
    const tree = (x, y, s) => {
      cast(x, y, 40 * s, 16 * s, 80 * s, 0.28); contact(x, y, 20 * s, 0.45);
      ctx.fillStyle = PAL.trunk; ctx.fillRect(x - 7 * s, y - 50 * s, 14 * s, 50 * s); ctx.fillStyle = dk(PAL.trunk, 0.3); ctx.fillRect(x + 1 * s, y - 50 * s, 6 * s, 50 * s);
      const balls = [[0, -96, 46], [-34, -72, 34], [34, -70, 36], [-10, -128, 32], [22, -116, 30]];
      for (const [dx, dy, rr] of balls) ell(x + dx * s, y + dy * s, rr * s, rr * s * 0.92, PAL.leafD);
      for (const [dx, dy, rr] of balls) ell(x + dx * s - rr * s * 0.16, y + dy * s - rr * s * 0.18, rr * s * 0.8, rr * s * 0.74, PAL.leaf);
      for (const [dx, dy, rr] of balls) ell(x + dx * s - rr * s * 0.34, y + dy * s - rr * s * 0.38, rr * s * 0.38, rr * s * 0.32, PAL.leafL);
    };
    const pine = (x, y, s) => {
      cast(x, y, 30 * s, 12 * s, 110 * s, 0.26); contact(x, y, 16 * s, 0.45);
      ctx.fillStyle = PAL.trunk; ctx.fillRect(x - 5 * s, y - 24 * s, 10 * s, 24 * s);
      for (let k = 0; k < 4; k++) { const yy = y - 24 * s - k * 34 * s, ww = (52 - k * 11) * s; fillP(ctx, polyP([[x - ww, yy], [x, yy - 62 * s], [x + ww, yy]]), PAL.pine); fillP(ctx, polyP([[x - ww, yy], [x, yy - 62 * s], [x - ww * 0.1, yy]]), PAL.pineL); }
    };
    for (const [x, y, s] of [[110, 560, 1.1], [330, 790, 0.95], [70, 950, 1.2], [1800, 520, 1.05], [1540, 1060, 0.95], [1890, 760, 0.9], [440, 1040, 0.9]]) add(y, () => tree(x, y, s));
    for (const [x, y, s] of [[260, 470, 1.0], [1880, 400, 0.9], [560, 600, 0.75]]) add(y, () => pine(x, y, s));
    // ---------- abandoned yellow vans ----------
    const van = (cx, cy, ang) => {
      prismShadow(cx, cy, 180, 82, 70, ang, 0.36); contact(cx, cy + 6, 100, 0.35);
      const ca = Math.cos(ang), sa = Math.sin(ang);
      for (const [u, v] of [[-58, -42], [58, -42], [-58, 42], [58, 42]]) { const x = cx + u * ca - v * sa, y = cy + (u * sa + v * ca) * K; ell(x, y + 2, 18, 13, '#25202c'); ell(x - 3, y, 8, 6, '#5a5462'); }
      prism(cx, cy, 180, 82, 70, ang, PAL.vanL, PAL.van, {
        wall: (a, b, c, d, wl) => {
          const P2 = (u, v) => [a[0] + (b[0] - a[0]) * u + (d[0] - a[0]) * v, a[1] + (b[1] - a[1]) * u + (d[1] - a[1]) * v];
          const long = Math.hypot(b[0] - a[0], b[1] - a[1]) > 120;
          const segs = long ? [[0.08, 0.3], [0.36, 0.6], [0.66, 0.92]] : [[0.12, 0.88]];
          for (const [u0, u1] of segs) { const q = polyP([P2(u0, 0.88), P2(u1, 0.88), P2(u1, 0.55), P2(u0, 0.55)]); ctx.fillStyle = PAL.glass; ctx.fill(q); strokeP(ctx, q, '#2a3448', 2); const [x1, y1] = P2(u0 + 0.04, 0.6), [x2, y2] = P2(u0 + (u1 - u0) * 0.5, 0.84); ctx.strokeStyle = rgba(PAL.glassL, 0.7); ctx.lineWidth = 4; ctx.beginPath(); ctx.moveTo(x1, y1); ctx.lineTo(x2, y2); ctx.stroke(); }
          // a dark stripe and rust spots
          const st = polyP([P2(0, 0.38), P2(1, 0.38), P2(1, 0.3), P2(0, 0.3)]); ctx.fillStyle = rgba(PAL.vanDD, 0.75); ctx.fill(st);
          for (let k = 0; k < 3; k++) { const [x, y] = P2(0.15 + r() * 0.7, 0.1 + r() * 0.15); ell(x, y, 6 + r() * 6, 4, rgba('#8a4a20', 0.55)); }
        },
        roof: t => {
          const P2 = (u, v) => [t[0][0] + (t[1][0] - t[0][0]) * u + (t[3][0] - t[0][0]) * v, t[0][1] + (t[1][1] - t[0][1]) * u + (t[3][1] - t[0][1]) * v];
          const ws = polyP([P2(0.82, 0.1), P2(0.97, 0.1), P2(0.97, 0.9), P2(0.82, 0.9)]); ctx.fillStyle = PAL.glass; ctx.fill(ws); strokeP(ctx, ws, '#2a3448', 2);
          // roof rack with a crate and a rolled tarp
          const rk = polyP([P2(0.15, 0.15), P2(0.7, 0.15), P2(0.7, 0.85), P2(0.15, 0.85)]); strokeP(ctx, rk, PAL.vanDD, 4);
        },
      });
      const top = (u, v) => [cx + u * ca - v * sa, cy + (u * sa + v * ca) * K - 70];
      const [kx, ky] = top(-20, -4); prism(kx, ky + 70, 44, 38, 22, ang, '#c8a070', '#a07850', { z: 70 });
      const [tx, ty] = top(30, 8); ctx.save(); ctx.translate(tx, ty - 8); ctx.rotate(ang); ell(0, 0, 26, 11, '#5f8a5a'); ell(-4, -3, 20, 6, '#7aa870'); ctx.restore();
    };
    add(870, () => van(640, 870, -0.42));
    add(640, () => van(1440, 640, 0.32));
    // road litter
    add(760, () => { contact(1180, 760, 18, 0.4); ell(1180, 752, 20, 14, '#2a2630'); ell(1180, 750, 9, 6, '#7d7584'); });
    add(470, () => { contact(830, 470, 30, 0.4); for (const [dx, dy, s] of [[-14, 0, 12], [8, -4, 14], [20, 6, 9], [0, 10, 10]]) { ell(830 + dx, 470 + dy - s * 0.4, s, s * 0.7, '#a89e98'); ell(830 + dx - 3, 470 + dy - s * 0.6, s * 0.5, s * 0.3, '#cac2ba'); } });
    // ---------- the horde ----------
    const HX = 1000, HY = 700; // hero
    const hpBar = (x, y, wdt, f) => {
      ctx.fillStyle = '#231c2c'; ctx.beginPath(); ctx.roundRect(x - wdt / 2 - 2, y - 2, wdt + 4, 10, 3); ctx.fill();
      ctx.fillStyle = '#e0483a'; ctx.fillRect(x - wdt / 2, y, wdt, 6);
      ctx.fillStyle = '#74e05a'; ctx.fillRect(x - wdt / 2, y, wdt * f, 6); ctx.fillStyle = rgba('#ffffff', 0.35); ctx.fillRect(x - wdt / 2, y, wdt * f, 2);
    };
    // a shambling mushroom-zombie: stubby legs, a hunched sage body, arms out toward the hero, a big spotted cap
    const shroom = (x, y, s, hp, opt = {}) => {
      const dir = Math.sign(HX - x) || 1, lean = Math.max(-1, Math.min(1, (HX - x) / 400));
      if (!opt.noShadow) { cast(x, y, 16 * s, 7 * s, 36 * s, 0.26); contact(x, y, 16 * s, 0.5); }
      const step = (opt.step || 0) * 5 * s;
      // legs
      for (const k of [-1, 1]) { ctx.fillStyle = '#4e4458'; ctx.beginPath(); ctx.roundRect(x + k * 7 * s - 4 * s + (k > 0 ? step : -step) * 0.5, y - 18 * s, 8 * s, 18 * s, 3 * s); ctx.fill(); ell(x + k * 7 * s + (k > 0 ? step : -step) * 0.5, y - 1 * s, 6 * s, 3.5 * s, '#352c3c'); }
      // body
      const bx = x + lean * 6 * s, by = y - 30 * s;
      const body = ellP(bx, by, 15 * s, 17 * s, lean * 0.2);
      ctx.fillStyle = '#7e9470'; ctx.fill(body); ctx.save(); ctx.clip(body); ell(bx - 4 * s, by - 4 * s, 13 * s, 15 * s, '#a9bd8c'); ell(bx - 7 * s, by - 8 * s, 5 * s, 6 * s, '#c4d6a4'); ctx.restore();
      // ragged vest
      ctx.save(); ctx.clip(body); ctx.fillStyle = opt.vest || '#6a5a7a'; ctx.fillRect(bx - 16 * s, by + 3 * s, 32 * s, 14 * s); ctx.fillStyle = rgba('#000', 0.15); ctx.fillRect(bx + 4 * s, by + 3 * s, 12 * s, 14 * s); ctx.restore();
      strokeP(ctx, body, '#4e5e48', 2);
      // arms reaching toward the hero, drooping, with stubby 3-finger hands
      for (const k of [1, 0]) {
        const sx = bx + dir * (k ? -4 : 7) * s, sy = by - 5 * s + k * 2 * s, ex = sx + dir * (k ? 19 : 21) * s, ey = sy + (k ? 10 : 5) * s;
        const col = k ? '#7e9470' : '#a9bd8c';
        fillP(ctx, capP(sx, sy, ex, ey, 4.2 * s, 3.4 * s), col); strokeP(ctx, capP(sx, sy, ex, ey, 4.2 * s, 3.4 * s), '#4e5e48', 1.5);
        for (const f of [-1, 0, 1]) { const fx = ex + dir * 5 * s, fy = ey + f * 2.6 * s + 1 * s; fillP(ctx, capP(ex, ey, fx, fy, 2.2 * s, 1.6 * s), col); }
      }
      // cap: dome with gills underneath, cream spots, glowing eyes in the shade
      const cx = bx + lean * 3 * s, cy = by - 16 * s, cw = 26 * s, ch = 18 * s;
      ell(cx, cy + 2 * s, cw * 0.9, 7 * s, '#7a4a3c');
      const cap = P(p => { p.ellipse(cx, cy, cw, ch, 0, Math.PI, 0); p.ellipse(cx, cy, cw, 6 * s, 0, 0, Math.PI); });
      ctx.fillStyle = opt.cap || '#c4703e'; ctx.fill(cap); ctx.save(); ctx.clip(cap);
      ell(cx - 5 * s, cy - 5 * s, cw * 0.85, ch * 0.9, opt.capL || '#e0904e'); ell(cx - 10 * s, cy - 10 * s, cw * 0.35, ch * 0.3, '#f2b070');
      for (const [dx, dy, rr] of [[-12, -6, 4.5], [6, -11, 3.5], [14, -2, 4], [-2, -2, 3], [-18, 0, 2.5]]) ell(cx + dx * s, cy + dy * s, rr * s, rr * s * 0.8, '#f6e6c8');
      ctx.restore(); strokeP(ctx, cap, '#6a3a2a', 2);
      ell(cx + dir * 4 * s - 5 * s, cy + 6 * s, 2.6 * s, 2.2 * s, '#ffe86a'); ell(cx + dir * 4 * s + 5 * s, cy + 6 * s, 2.6 * s, 2.2 * s, '#ffe86a');
      if (hp !== null) hpBar(cx, cy - ch - 14 * s, 40 * s, hp);
      if (opt.hit) { const hx = bx + dir * 10 * s, hy = by - 6 * s; fillP(ctx, polyP(star(hx, hy, 18 * s, 6 * s, 6, r())), rgba('#fffbe0', 0.95)); fillP(ctx, polyP(star(hx, hy, 9 * s, 3 * s, 6, 0.3)), '#ffd04a'); }
    };
    // a brute: a mossy boulder golem with mushrooms on its shoulders, standing on a red ring
    const brute = (x, y, s, hp, dirX) => {
      const ring = ellP(x, y, 78 * s, 34 * s);
      ctx.fillStyle = rgba('#1e1424', 0.45); ctx.fill(ring); strokeP(ctx, ring, '#ff4a36', 7 * s); strokeP(ctx, ellP(x, y, 84 * s, 38 * s), rgba('#ff4a36', 0.35), 3);
      cast(x, y, 50 * s, 20 * s, 90 * s, 0.3); contact(x, y, 46 * s, 0.55);
      // legs
      for (const k of [-1, 1]) { const lp = rrP(x + k * 22 * s - 14 * s, y - 40 * s, 28 * s, 40 * s, 10 * s); ctx.fillStyle = '#6c6f80'; ctx.fill(lp); strokeP(ctx, lp, '#3e3e50', 2.5); }
      // body boulder
      const bpts = [[-58, -60], [-40, -110], [0, -128], [44, -112], [62, -66], [40, -34], [-36, -32]].map(([a, b]) => [x + a * s, y + b * s]);
      const body = blobP(bpts);
      ctx.fillStyle = '#5e6274'; ctx.fill(body); ctx.save(); ctx.clip(body);
      fillP(ctx, blobP(bpts.map(([a, b]) => [a - 12 * s, b - 12 * s])), '#868aa0'); fillP(ctx, blobP(bpts.map(([a, b]) => [a - 30 * s, b - 30 * s])), '#a2a6ba');
      // moss cap on top and cracks
      fillP(ctx, P(p => { p.ellipse(x - 4 * s, y - 118 * s, 60 * s, 26 * s, -0.1, 0, 7); }), '#5f9a4e'); fillP(ctx, P(p => { p.ellipse(x - 14 * s, y - 124 * s, 36 * s, 12 * s, -0.1, 0, 7); }), '#86bc5a');
      for (let k = 0; k < 5; k++) { const dx = (-40 + k * 20) * s; ell(x + dx, y - 98 * s + Math.sin(k * 2) * 4 * s, 7 * s, 9 * s, '#5f9a4e'); }
      ctx.strokeStyle = '#3e3e50'; ctx.lineWidth = 2.5; ctx.beginPath(); ctx.moveTo(x + 20 * s, y - 80 * s); ctx.lineTo(x + 30 * s, y - 64 * s); ctx.lineTo(x + 24 * s, y - 50 * s); ctx.moveTo(x - 30 * s, y - 70 * s); ctx.lineTo(x - 18 * s, y - 60 * s); ctx.stroke();
      ctx.restore(); strokeP(ctx, body, '#3a3a4c', 3);
      // face: sunken brow, glowing eyes, a stubborn jaw
      fillP(ctx, rrP(x - 26 * s + dirX * 8 * s, y - 92 * s, 52 * s, 30 * s, 10 * s), '#4a4c5e');
      ell(x - 11 * s + dirX * 8 * s, y - 80 * s, 6 * s, 5 * s, '#ffb03a'); ell(x + 11 * s + dirX * 8 * s, y - 80 * s, 6 * s, 5 * s, '#ffb03a');
      ell(x - 11 * s + dirX * 8 * s, y - 81 * s, 2.5 * s, 2 * s, '#fff2c0'); ell(x + 11 * s + dirX * 8 * s, y - 81 * s, 2.5 * s, 2 * s, '#fff2c0');
      ctx.fillStyle = '#3a3a4c'; ctx.fillRect(x - 14 * s + dirX * 8 * s, y - 70 * s, 28 * s, 4 * s);
      // huge fists
      for (const k of [-1, 1]) {
        const fx = x + k * 66 * s, fy = y - 30 * s;
        fillP(ctx, capP(x + k * 44 * s, y - 92 * s, fx, fy - 10 * s, 15 * s, 13 * s), '#6c6f80'); strokeP(ctx, capP(x + k * 44 * s, y - 92 * s, fx, fy - 10 * s, 15 * s, 13 * s), '#3e3e50', 2.5);
        const fist = ellP(fx, fy, 22 * s, 19 * s); ctx.fillStyle = '#5e6274'; ctx.fill(fist); ctx.save(); ctx.clip(fist); ell(fx - 6 * s, fy - 6 * s, 18 * s, 15 * s, '#8a8ea4'); ctx.restore(); strokeP(ctx, fist, '#3a3a4c', 2.5);
      }
      // shoulder mushrooms
      for (const [dx, dy, rr, col] of [[-44, -112, 13, '#e05a4a'], [-30, -124, 9, '#f2c06a'], [40, -116, 11, '#e05a4a']]) { ctx.fillStyle = '#efe2c8'; ctx.fillRect(x + dx * s - 3 * s, y + dy * s, 6 * s, 10 * s); fillP(ctx, P(p => p.ellipse(x + dx * s, y + dy * s, rr * s, rr * s * 0.7, 0, Math.PI, 0)), col); ell(x + dx * s - rr * s * 0.3, y + dy * s - rr * s * 0.35, rr * s * 0.25, rr * s * 0.18, '#fff4e0'); }
      hpBar(x, y - 152 * s, 96 * s, hp);
    };
    // placement: a crowd pressing in from the left and from under the bridge, fewer from the right
    const placed = [];
    const free = (x, y, d) => placed.every(([a, b, c]) => Math.hypot(a - x, (b - y) * 1.4) > d + c);
    for (const [vx, vy, vr] of [[640, 860, 115], [1440, 630, 115], [HX, HY, 150], [700, 640, 95], [1180, 470, 95]]) placed.push([vx, vy, vr]);
    let tries = 0;
    const horde = [];
    while (horde.length < 42 && tries++ < 4000) {
      const a = r() * Math.PI * 2, d = 190 + r() * 620; let x = HX + Math.cos(a) * d * 1.25, y = HY + Math.sin(a) * d * 0.7;
      if (Math.cos(a) > 0.3 && r() < 0.55) continue; // fewer on the right
      if (x < 210 || x > 1880 || y < 300 || y > 1050) continue;
      if (x < 520 && y > 900) continue; // label card
      if (x > 1530 && y > 760) continue; // joystick
      if (!free(x, y, 30)) continue;
      placed.push([x, y, 30]); horde.push([x, y]);
    }
    const vests = ['#6a5a7a', '#5a6a8a', '#7a5a5a', '#5a7a6a', '#8a7a5a'];
    horde.forEach(([x, y], i) => { const near = Math.hypot(x - HX, y - HY) < 300; add(y, () => shroom(x, y, 0.95 + r() * 0.2, 0.25 + r() * 0.75, { step: r() * 2 - 1, vest: vests[i % 5], hit: near && r() < 0.6 })); });
    add(640, () => brute(700, 640, 1.0, 0.72, 1));
    add(470, () => brute(1180, 470, 0.92, 0.9, -1));
    // ---------- hero: our hooded wanderer in a green ring, staff with a glowing lantern head ----------
    const hero = () => {
      const x = HX, y = HY;
      // soft warm light pool from the lantern
      const lg = ctx.createRadialGradient(x - 30, y - 20, 10, x - 30, y - 20, 210); lg.addColorStop(0, 'rgba(255,230,150,0.32)'); lg.addColorStop(1, 'rgba(255,230,150,0)'); ctx.fillStyle = lg; ctx.fillRect(x - 260, y - 240, 520, 440);
      const ring = ellP(x, y, 62, 28); ctx.fillStyle = rgba('#103a1c', 0.35); ctx.fill(ring); strokeP(ctx, ring, '#163a1a', 11); strokeP(ctx, ring, '#62f04c', 7); strokeP(ctx, ellP(x, y, 62, 28), rgba('#d0ffb0', 0.8), 2);
      cast(x, y, 18, 8, 44, 0.3); contact(x, y, 22, 0.55);
      ctx.save(); ctx.translate(x, y); ctx.scale(1.18, 1.18); ctx.translate(-x, -y);
      // boots
      ell(x - 9, y - 4, 7, 5, '#5a3a2a'); ell(x + 9, y - 2, 7, 5, '#5a3a2a');
      // cloak: a cone, cel shaded, rim light on the left
      const cl = P(p => { p.moveTo(x - 30, y - 8); p.quadraticCurveTo(x - 26, y - 46, x - 12, y - 62); p.lineTo(x + 14, y - 62); p.quadraticCurveTo(x + 28, y - 40, x + 30, y - 6); p.quadraticCurveTo(x, y + 2, x - 30, y - 8); });
      ctx.fillStyle = '#28508a'; ctx.fill(cl); ctx.save(); ctx.clip(cl); fillP(ctx, P(p => p.ellipse(x - 10, y - 40, 28, 40, 0, 0, 7)), '#3a74b4'); fillP(ctx, P(p => p.ellipse(x - 22, y - 44, 8, 26, 0.1, 0, 7)), '#6aa4e0'); ctx.restore(); strokeP(ctx, cl, '#1a2e50', 2.5);
      // scarf, flowing back
      fillP(ctx, P(p => { p.moveTo(x - 16, y - 64); p.quadraticCurveTo(x, y - 56, x + 18, y - 64); p.quadraticCurveTo(x + 40, y - 60, x + 50, y - 44); p.quadraticCurveTo(x + 34, y - 50, x + 16, y - 52); p.quadraticCurveTo(x, y - 48, x - 16, y - 56); p.closePath(); }), '#ff7a30');
      strokeP(ctx, P(p => { p.moveTo(x - 16, y - 64); p.quadraticCurveTo(x, y - 56, x + 18, y - 64); p.quadraticCurveTo(x + 40, y - 60, x + 50, y - 44); }), '#a8401c', 2);
      // hood and face (looking toward the crowd, down-left)
      const hd = P(p => { p.ellipse(x - 2, y - 80, 21, 20, 0, 0, 7); });
      ctx.fillStyle = '#28508a'; ctx.fill(hd); ctx.save(); ctx.clip(hd); ell(x - 7, y - 85, 18, 17, '#3a74b4'); ell(x - 13, y - 90, 6, 6, '#6aa4e0'); ctx.restore();
      fillP(ctx, polyP([[x + 10, y - 94], [x + 34, y - 104], [x + 16, y - 82]]), '#28508a');
      strokeP(ctx, hd, '#1a2e50', 2.5);
      const fc = ellP(x - 9, y - 77, 10, 9); fillP(ctx, fc, '#ffd2b0'); ell(x - 6, y - 74, 6, 5, '#f0b090'); ell(x - 13, y - 78, 1.8, 2.4, '#2a2438'); ell(x - 5, y - 78, 1.8, 2.4, '#2a2438');
      // staff with the lantern head, held out to the left
      ctx.strokeStyle = '#5a3a2a'; ctx.lineWidth = 6; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(x - 20, y - 10); ctx.lineTo(x - 42, y - 96); ctx.stroke(); ctx.strokeStyle = '#8a5a3a'; ctx.lineWidth = 2; ctx.stroke();
      ell(x - 26, y - 46, 7, 6, '#ffd2b0');
      const lx = x - 44, ly = y - 104;
      const glow = ctx.createRadialGradient(lx, ly, 2, lx, ly, 60); glow.addColorStop(0, 'rgba(255,245,190,0.95)'); glow.addColorStop(0.3, 'rgba(255,210,100,0.45)'); glow.addColorStop(1, 'rgba(255,200,90,0)'); ctx.fillStyle = glow; ctx.fillRect(lx - 60, ly - 60, 120, 120);
      fillP(ctx, rrP(lx - 9, ly - 12, 18, 22, 4), '#ffe890'); strokeP(ctx, rrP(lx - 9, ly - 12, 18, 22, 4), '#a06a2a', 3); ctx.fillStyle = '#a06a2a'; ctx.fillRect(lx - 11, ly - 15, 22, 4);
      // rim light along the left edge of hood and cloak, toward the sun
      ctx.save(); ctx.strokeStyle = rgba('#fff4d0', 0.85); ctx.lineWidth = 3; ctx.lineCap = 'round';
      ctx.beginPath(); ctx.ellipse(x - 2, y - 80, 21, 20, 0, 2.6, 4.3); ctx.stroke();
      ctx.beginPath(); ctx.moveTo(x - 29, y - 12); ctx.quadraticCurveTo(x - 25, y - 46, x - 12, y - 61); ctx.stroke(); ctx.restore();
      ctx.restore();
      hpBar(x, y + 22, 60, 0.82);
    };
    add(HY, hero);
    // ---------- XP gems on the road, some streaking toward the hero ----------
    const gem = (x, y, col, colL) => { contact(x, y + 6, 7, 0.35); fillP(ctx, polyP([[x, y - 12], [x + 7, y - 3], [x, y + 4], [x - 7, y - 3]]), col); fillP(ctx, polyP([[x, y - 12], [x - 7, y - 3], [x, y - 3]]), colL); strokeP(ctx, polyP([[x, y - 12], [x + 7, y - 3], [x, y + 4], [x - 7, y - 3]]), dk(col, 0.4), 1.5); };
    const gems = [];
    for (let i = 0; i < 26; i++) { const a = r() * 6.28, d = 120 + r() * 360; const x = HX + Math.cos(a) * d * 1.2, y = HY + Math.sin(a) * d * 0.7; if (!free(x, y, -6)) continue; gems.push([x, y, r() < 0.7]); }
    gems.forEach(([x, y, g]) => add(y - 1, () => gem(x, y, g ? '#3ad0a0' : '#4aa0ff', g ? '#a8ffe0' : '#b8e0ff')));
    // ---------- combat effects (drawn over the world) ----------
    const effects = () => {
      // gems pulled toward the hero
      for (const [x, y] of [[1120, 620], [890, 760], [1080, 800]]) { const g2 = ctx.createLinearGradient(x, y, HX, HY - 30); g2.addColorStop(0, 'rgba(160,255,220,0.0)'); g2.addColorStop(1, 'rgba(160,255,220,0.7)'); ctx.strokeStyle = g2; ctx.lineWidth = 5; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + (HX - x) * 0.45, y + (HY - 30 - y) * 0.45); ctx.stroke(); gem(x + (HX - x) * 0.45, y + (HY - 30 - y) * 0.45, '#3ad0a0', '#a8ffe0'); }
      // a wide crescent slash on the left side
      const sx = HX - 10, sy = HY - 40;
      for (let k = 0; k < 3; k++) { const a0 = 2.2 + k * 0.08, a1 = 4.2; ctx.fillStyle = rgba(['#ffffff', '#d8fff0', '#9af0ff'][k], [0.85, 0.45, 0.25][k]); ctx.beginPath(); ctx.ellipse(sx, sy, 150 - k * 10, 90 - k * 8, 0, a0, a1); ctx.ellipse(sx + 18, sy - 4, 128 - k * 6, 70 - k * 6, 0, a1, a0, true); ctx.closePath(); ctx.fill(); }
      // three orbiting wisps around the ring
      for (const a of [0.3, 2.4, 4.5]) { const ox = HX + Math.cos(a) * 96, oy = HY - 26 + Math.sin(a) * 44; const og = ctx.createRadialGradient(ox, oy, 1, ox, oy, 30); og.addColorStop(0, 'rgba(255,255,230,1)'); og.addColorStop(0.35, 'rgba(255,220,110,0.6)'); og.addColorStop(1, 'rgba(255,200,90,0)'); ctx.fillStyle = og; ctx.fillRect(ox - 30, oy - 30, 60, 60); ell(ox, oy, 7, 7, '#fffbe0');
        ctx.strokeStyle = rgba('#ffe08a', 0.45); ctx.lineWidth = 5; ctx.beginPath(); ctx.ellipse(HX, HY - 26, 96, 44, 0, a - 0.5, a - 0.05); ctx.stroke(); }
      // magic bolts from the lantern toward the brutes, with trails
      for (const [tx, ty, f] of [[760, 560, 0.55], [1150, 400, 0.62], [1260, 560, 0.7]]) { const lx = HX - 44, ly = HY - 104; const bx = lx + (tx - lx) * f, by = ly + (ty - ly) * f;
        const tg = ctx.createLinearGradient(lx + (tx - lx) * (f - 0.25), ly + (ty - ly) * (f - 0.25), bx, by); tg.addColorStop(0, 'rgba(255,220,120,0)'); tg.addColorStop(1, 'rgba(255,230,140,0.9)'); ctx.strokeStyle = tg; ctx.lineWidth = 9; ctx.beginPath(); ctx.moveTo(lx + (tx - lx) * (f - 0.25), ly + (ty - ly) * (f - 0.25)); ctx.lineTo(bx, by); ctx.stroke();
        const bg = ctx.createRadialGradient(bx, by, 1, bx, by, 26); bg.addColorStop(0, 'rgba(255,255,235,1)'); bg.addColorStop(0.4, 'rgba(255,210,100,0.7)'); bg.addColorStop(1, 'rgba(255,190,80,0)'); ctx.fillStyle = bg; ctx.fillRect(bx - 26, by - 26, 52, 52); }
      // damage numbers
      for (const [x, y, t, big] of [[880, 600, '24', false], [770, 470, '57', true], [1250, 500, '31', false], [990, 790, '18', false], [1110, 380, '62', true], [800, 760, '27', false]]) htext(ctx, t, x, y, { size: big ? 46 : 34, weight: 900, fill: big ? '#ffd23a' : '#ffffff', stroke: '#2a1a2a', lw: 7, align: 'center' });
      // dust kicked up around the brutes
      for (let i = 0; i < 14; i++) { const [bx, by] = i < 7 ? [700, 640] : [1180, 470]; const a = r() * 6.28; ell(bx + Math.cos(a) * 80, by + Math.sin(a) * 30, 8 + r() * 10, 5 + r() * 5, rgba('#e8dcc8', 0.35)); }
    };
    // ---------- zombies walking on the footbridge (feet on the deck) ----------
    const onDeck = () => { for (const [x, f] of [[300, 0.6], [380, 0.9], [1380, 0.4]]) { const y = BY - BZ + 4; ell(x + 14, y + 2, 20, 7, 'rgba(60,30,40,0.35)'); shroom(x, y, 0.9, f, { noShadow: true, step: 0.5 }); } };
    backPosts();
    drawables.filter(d => d.y < BY + 30).sort((a, b) => a.y - b.y).forEach(d => d.fn());
    frontPosts(); deck(); onDeck(); stairs();
    drawables.filter(d => d.y >= BY + 30).sort((a, b) => a.y - b.y).forEach(d => d.fn());
    effects();
    // warm low sun from the top-left, cooler air toward the bottom-right
    ctx.save(); ctx.globalCompositeOperation = 'soft-light';
    const sun = ctx.createLinearGradient(0, 0, W, H); sun.addColorStop(0, 'rgba(255,200,120,0.55)'); sun.addColorStop(0.55, 'rgba(255,220,170,0.1)'); sun.addColorStop(1, 'rgba(90,110,200,0.4)');
    ctx.fillStyle = sun; ctx.fillRect(0, 0, W, H); ctx.restore();
    // ---------- HUD: soft rounded mobile panels, outlined text ----------
    const panel = (x, y, w2, h2, rr = 18, a = 0.62) => { soft(() => { ctx.beginPath(); ctx.roundRect(x + 4, y + 6, w2, h2, rr); ctx.fill(); }, 6, 'rgba(20,14,30,0.35)'); ctx.fillStyle = rgba('#1e1a2c', a); ctx.beginPath(); ctx.roundRect(x, y, w2, h2, rr); ctx.fill(); ctx.strokeStyle = rgba('#ffffff', 0.18); ctx.lineWidth = 2; ctx.stroke(); };
    // top centre: run timer and the XP bar with the level
    panel(640, 24, 640, 30, 15);
    const xg = ctx.createLinearGradient(0, 30, 0, 48); xg.addColorStop(0, '#8af0ff'); xg.addColorStop(1, '#2aa0e0'); ctx.fillStyle = xg; ctx.beginPath(); ctx.roundRect(646, 30, 628 * 0.64, 18, 9); ctx.fill();
    ctx.fillStyle = rgba('#ffffff', 0.4); ctx.beginPath(); ctx.roundRect(652, 32, 628 * 0.64 - 12, 5, 3); ctx.fill();
    ctx.fillStyle = '#ffd23a'; ctx.beginPath(); ctx.arc(640, 39, 30, 0, 7); ctx.fill(); ctx.strokeStyle = '#7a4a10'; ctx.lineWidth = 4; ctx.stroke();
    htext(ctx, '12', 640, 50, { size: 30, weight: 900, fill: '#4a2a08', align: 'center' });
    htext(ctx, '07:42', 960, 116, { size: 52, weight: 900, fill: '#ffffff', stroke: '#2a1a2a', lw: 9, align: 'center' });
    // top right: the wave counter
    panel(1630, 24, 262, 92, 20);
    // little mushroom icon
    ell(1680, 82, 9, 12, '#a9bd8c'); fillP(ctx, P(p => p.ellipse(1680, 72, 26, 20, 0, Math.PI, 0)), '#e0904e'); ell(1672, 62, 5, 4, '#f6e6c8'); ell(1688, 66, 4, 3, '#f6e6c8'); ctx.fillStyle = '#7a4a3c'; ctx.fillRect(1654, 70, 52, 4);
    htext(ctx, 'WAVE', 1722, 56, { size: 22, weight: 800, fill: '#cfe8ff' });
    htext(ctx, '35/50', 1720, 100, { size: 44, weight: 900, fill: '#ffffff', stroke: '#1e1a2c', lw: 6 });
    // left: boss timers, round red badges with a horned stone-head icon
    const bossIcon = (x, y, s2) => {
      fillP(ctx, P(p => { p.moveTo(x - 20 * s2, y - 8 * s2); p.quadraticCurveTo(x - 30 * s2, y - 26 * s2, x - 18 * s2, y - 30 * s2); p.quadraticCurveTo(x - 20 * s2, y - 20 * s2, x - 12 * s2, y - 14 * s2); p.closePath(); }), '#fff0e4');
      fillP(ctx, P(p => { p.moveTo(x + 20 * s2, y - 8 * s2); p.quadraticCurveTo(x + 30 * s2, y - 26 * s2, x + 18 * s2, y - 30 * s2); p.quadraticCurveTo(x + 20 * s2, y - 20 * s2, x + 12 * s2, y - 14 * s2); p.closePath(); }), '#fff0e4');
      fillP(ctx, rrP(x - 18 * s2, y - 18 * s2, 36 * s2, 34 * s2, 10 * s2), '#fff0e4');
      ell(x - 8 * s2, y - 4 * s2, 5 * s2, 4 * s2, '#b02a24'); ell(x + 8 * s2, y - 4 * s2, 5 * s2, 4 * s2, '#b02a24'); ctx.fillStyle = '#b02a24'; ctx.fillRect(x - 9 * s2, y + 7 * s2, 18 * s2, 4 * s2);
    };
    [['2m', 300], ['6m', 420], ['11m', 540], ['17m', 660]].forEach(([t, y], i) => {
      const x = 92, rr = 48;
      soft(() => { ctx.beginPath(); ctx.arc(x + 4, y + 6, rr, 0, 7); ctx.fill(); }, 6, 'rgba(20,14,30,0.35)');
      const bg = ctx.createRadialGradient(x - 14, y - 16, 6, x, y, rr); bg.addColorStop(0, i === 0 ? '#ff8a6a' : '#e86a58'); bg.addColorStop(1, i === 0 ? '#b8281e' : '#8a2a2a'); ctx.fillStyle = bg; ctx.beginPath(); ctx.arc(x, y, rr, 0, 7); ctx.fill();
      ctx.strokeStyle = i === 0 ? '#ffe0a0' : '#4a1418'; ctx.lineWidth = i === 0 ? 5 : 4; ctx.stroke();
      if (i > 0) { ctx.fillStyle = 'rgba(30,14,20,0.25)'; ctx.beginPath(); ctx.arc(x, y, rr - 2, 0, 7); ctx.fill(); }
      bossIcon(x, y + 2, 1);
      htext(ctx, t, x + 2, y + rr + 12, { size: 28, weight: 900, fill: '#ffffff', stroke: '#2a1a2a', lw: 6, align: 'center' });
    });
    // bottom right: virtual joystick
    const jx = 1720, jy = 900;
    ctx.fillStyle = 'rgba(255,255,255,0.16)'; ctx.beginPath(); ctx.arc(jx, jy, 118, 0, 7); ctx.fill(); ctx.strokeStyle = 'rgba(255,255,255,0.55)'; ctx.lineWidth = 5; ctx.stroke();
    for (const a of [0, 1.57, 3.14, 4.71]) fillP(ctx, polyP([[jx + Math.cos(a) * 100, jy + Math.sin(a) * 100], [jx + Math.cos(a + 0.1) * 86, jy + Math.sin(a + 0.1) * 86], [jx + Math.cos(a - 0.1) * 86, jy + Math.sin(a - 0.1) * 86]]), 'rgba(255,255,255,0.5)');
    soft(() => { ctx.beginPath(); ctx.arc(jx - 36, jy - 22, 56, 0, 7); ctx.fill(); }, 8, 'rgba(20,14,30,0.35)');
    const kg = ctx.createRadialGradient(jx - 58, jy - 50, 6, jx - 42, jy - 32, 56); kg.addColorStop(0, '#ffffff'); kg.addColorStop(1, '#d0d4e0'); ctx.fillStyle = kg; ctx.beginPath(); ctx.arc(jx - 42, jy - 32, 54, 0, 7); ctx.fill(); ctx.strokeStyle = 'rgba(120,120,150,0.6)'; ctx.lineWidth = 3; ctx.stroke();
    // label card (same family as every style picture)
    const label = '27 · Stylized 3D, top-down';
    ctx.font = '800 36px "Inter"'; const tw = ctx.measureText(label).width;
    panel(30, 900, tw + 56, 148, 22, 0.86);
    htext(ctx, label, 58, 956, { size: 36, weight: 800, fill: '#fff4e4' });
    [PAL.van, '#62f04c', '#ff4a36', PAL.bldg, '#e0904e', PAL.asph].forEach((c, i) => { const x = 58 + i * 84, y = 982; ctx.fillStyle = dk(c, 0.45); ctx.beginPath(); ctx.roundRect(x, y + 4, 66, 44, 10); ctx.fill(); ctx.fillStyle = c; ctx.beginPath(); ctx.roundRect(x, y, 66, 42, 10); ctx.fill(); ctx.fillStyle = rgba('#ffffff', 0.3); ctx.beginPath(); ctx.roundRect(x + 6, y + 5, 54, 10, 5); ctx.fill(); });
    // soft vignette to focus the middle
    const vg = ctx.createRadialGradient(W / 2, H / 2 + 60, 500, W / 2, H / 2, 1150); vg.addColorStop(0, 'rgba(30,20,50,0)'); vg.addColorStop(1, 'rgba(30,20,50,0.28)'); ctx.save(); ctx.globalCompositeOperation = 'multiply'; ctx.fillStyle = vg; ctx.fillRect(0, 0, W, H); ctx.restore();
  },
};
