// 20 Low-poly flat — everything is built from flat-shaded triangles. Each facet is one flat colour, lit from the
// top-left by its own (fake 3D) normal. Low triangle count, crisp edges, no outlines, no textures.
GENRES['20'] = {
  draw(ctx) {
    const r = RNG(2020);
    const C = {
      sky0: '#1c2050', sky1: '#4a3f7c', sky2: '#a05e86', sky3: '#f09a78', moon: '#f4e2a8', star: '#fff2c8',
      far: '#7d669e', mid: '#56508c', near: '#38406e', pine: '#2f4a5c',
      grass: '#4f8a62', stone: '#a8a2bc', dark: '#24203e',
      cloak: '#d24a3a', leg: '#38335a', boot: '#2a2238', scarf: '#f2c14e', skin: '#f2c49a',
      fox: '#ee8636', cream: '#f8ecd6', lamp: '#ffd45e', ink: '#1d1a30',
    };
    const DARK = '#191630', LIGHT = '#fff3d6';
    const L = (() => { const v = [-1, -1.1, 1.25], m = Math.hypot(...v); return v.map(a => a / m); })();
    function shadeOf(base, a, b, c, gain = 1) {
      const u = [b[0] - a[0], b[1] - a[1], (b[2] || 0) - (a[2] || 0)], v = [c[0] - a[0], c[1] - a[1], (c[2] || 0) - (a[2] || 0)];
      let n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]; const m = Math.hypot(...n) || 1; n = n.map(x => x / m); if (n[2] < 0) n = n.map(x => -x);
      const t = Math.max(0, Math.min(1, 0.65 + (n[0] * L[0] + n[1] * L[1] + n[2] * L[2] - 0.65) * gain));
      return t < 0.65 ? mix(DARK, base, 0.35 + 0.65 * t / 0.65) : mix(base, LIGHT, (t - 0.65) / 0.35 * 0.55);
    }
    function tri(a, b, c, col) { ctx.fillStyle = col; ctx.strokeStyle = col; ctx.lineWidth = 1; ctx.lineJoin = 'round'; ctx.beginPath(); ctx.moveTo(a[0], a[1]); ctx.lineTo(b[0], b[1]); ctx.lineTo(c[0], c[1]); ctx.closePath(); ctx.fill(); if (col[0] === '#') ctx.stroke(); } // stroke seals seams; never on see-through facets
    let HAZE = null; // [colour, amount]: far layers are pulled toward the sky colour (air between us and them)
    const facet = (a, b, c, base, gain) => tri(a, b, c, HAZE ? mix(shadeOf(base, a, b, c, gain), HAZE[0], HAZE[1]) : shadeOf(base, a, b, c, gain));
    const fan = (ctr, ring, base, gain, close = true) => { for (let i = 0; i < ring.length - (close ? 0 : 1); i++) facet(ctr, ring[i], ring[(i + 1) % ring.length], base, gain); };
    function loft(rings, base, gain) { // triangulate between consecutive rings of equal length
      for (let k = 0; k < rings.length - 1; k++) { const A = rings[k], B = rings[k + 1];
        for (let i = 0; i < A.length - 1; i++) { if ((i + k) % 2) { facet(A[i], B[i], B[i + 1], base, gain); facet(A[i], B[i + 1], A[i + 1], base, gain); } else { facet(A[i], B[i], A[i + 1], base, gain); facet(A[i + 1], B[i], B[i + 1], base, gain); } } }
    }
    // a jittered grid mesh under a ridge line; z rises below the crest so the upper facets face the light
    function terrain(top, bottom, cols, rows, base, zAmp, gain = 1, x0 = -40, x1 = W + 40) {
      const G = [];
      for (let i = 0; i <= cols; i++) { const col = []; const xb = x0 + (x1 - x0) * i / cols, jx = i && i < cols ? (r() - 0.5) * (x1 - x0) / cols * 0.6 : 0;
        for (let j = 0; j <= rows; j++) { const f = j / rows, x = xb + (j ? jx * (0.4 + r() * 0.6) : jx), yt = top(x), y = yt + (bottom - yt) * Math.pow(f, 1.2) + (j && j < rows ? (r() - 0.5) * 14 : 0);
          col.push([x, y, zAmp * (1 - (1 - f) ** 2) + (j ? (r() - 0.5) * zAmp * 0.5 : 0)]); }
        G.push(col); }
      const rings = []; for (let j = 0; j <= rows; j++) rings.push(G.map(c => c[j])); loft(rings, base, gain);
    }
    const ring = (cx, cy, rx, ry, n, z = 0, a0 = 0) => Array.from({ length: n }, (_, i) => { const a = a0 + i / n * Math.PI * 2; return [cx + Math.cos(a) * rx, cy + Math.sin(a) * ry, z]; });
    const gy = x => 830 - 80 * Math.exp(-(((x - 760) / 520) ** 2)) - 60 * Math.exp(-(((x - 1480) / 300) ** 2));

    // ---------- sky: a coarse triangle grid, each facet one colour from the dusk ramp ----------
    const ramp = [C.sky0, C.sky1, C.sky2, C.sky3];
    const skyCol = y => { const f = Math.max(0, Math.min(0.999, y / 640)) * 3, k = Math.floor(f); return mix(ramp[k], ramp[k + 1], f - k); };
    { const cols = 12, rows = 6, V = [];
      for (let i = 0; i <= cols; i++) { V.push([]); for (let j = 0; j <= rows; j++) { const ex = i === 0 || i === cols, ey = j === 0 || j === rows; V[i].push([W * i / cols + (ex ? 0 : (r() - 0.5) * 90), 700 * j / rows + (ey ? 0 : (r() - 0.5) * 60)]); } }
      for (let i = 0; i < cols; i++) for (let j = 0; j < rows; j++) { const a = V[i][j], b = V[i + 1][j], c = V[i][j + 1], d = V[i + 1][j + 1];
        for (const t of ((i + j) % 2 ? [[a, b, d], [a, d, c]] : [[a, b, c], [b, d, c]])) { const cy = (t[0][1] + t[1][1] + t[2][1]) / 3; tri(t[0], t[1], t[2], mix(skyCol(cy), r() < 0.5 ? DARK : LIGHT, r() * 0.06)); } }
    }
    // moon: a faceted dome (centre vertex raised) + a big soft hexagon halo
    fan([300, 190, 0], ring(300, 190, 150, 150, 6, 0, 0.3), mix(C.sky1, C.moon, 0.18), 0);
    fan([300, 190, 0], ring(300, 190, 112, 112, 6, 0, 0.3), mix(C.sky1, C.moon, 0.3), 0);
    fan([290, 182, 70], ring(300, 190, 86, 86, 10, 0, 0.2), C.moon, 0.8);
    // stars: tiny diamonds (4 facets)
    [[520, 90], [700, 160], [860, 70], [1040, 140], [1230, 60], [1400, 130], [1600, 80], [1780, 170], [150, 330], [620, 300], [1150, 250], [1700, 300], [960, 220], [470, 220]].forEach(([x, y], i) => {
      const s = i % 3 === 0 ? 12 : 7; fan([x, y, s], [[x, y - s * 1.4, 0], [x + s, y, 0], [x, y + s * 1.4, 0], [x - s, y, 0]], C.star, 1.2);
    });

    // ---------- distant hills (three meshes, fewer and flatter facets further back) ----------
    // far layers are faceted like the near hill (same mesh, more relief), then hazed toward the sky so they stay calm and far
    HAZE = ['#b07a98', 0.32];
    terrain(x => 560 - 70 * Math.exp(-(((x - 1250) / 380) ** 2)) - 50 * Math.exp(-(((x - 300) / 300) ** 2)) + Math.sin(x * 0.01) * 10, 760, 12, 3, C.far, 150, 1.0);
    HAZE = ['#8a6a98', 0.18];
    terrain(x => 640 - 60 * Math.exp(-(((x - 560) / 320) ** 2)) - 40 * Math.exp(-(((x - 1650) / 260) ** 2)) + Math.sin(x * 0.013 + 1) * 12, 800, 14, 3, C.mid, 150, 1.0);
    HAZE = null;
    const nearF = x => 712 - 30 * Math.exp(-(((x - 1100) / 300) ** 2)) + Math.sin(x * 0.009 + 2) * 14;
    for (const [x, s] of [[170, 1], [230, 0.8], [1040, 0.9], [1110, 1.15], [1180, 0.85], [1760, 1]]) { // low-poly pines: 2 facets each tier
      const y = nearF(x) + 10; for (let k = 0; k < 2; k++) { const yy = y - k * 40 * s, w = (32 - k * 9) * s, top = [x, yy - 66 * s, 0];
        facet(top, [x - w, yy, 0], [x, yy + 4, 30 * s], C.pine, 1.2); facet(top, [x, yy + 4, 30 * s], [x + w, yy, 0], C.pine, 1.2); }
    }
    terrain(nearF, 860, 15, 3, C.near, 140, 1.0);

    // ---------- main hill ----------
    terrain(gy, H + 40, 16, 4, C.grass, 160, 1);
    for (let i = 0; i < 22; i++) { // low-poly grass blades and flowers
      const x = 470 + r() * 1440, y = gy(x) + 130 + r() * 200; if (y > H - 30) continue; const s = 0.8 + r() * 0.5;
      facet([x, y - 28 * s, 0], [x - 8 * s, y, 0], [x, y, 10], C.grass, 1.4); facet([x, y - 28 * s, 0], [x, y, 10], [x + 8 * s, y, 0], C.grass, 1.4);
      facet([x + 10, y - 18 * s, 0], [x + 6, y, 0], [x + 12, y, 6], C.grass, 1.4);
      if (i % 3 === 0) fan([x - 2, y - 36 * s, 6], ring(x - 2, y - 36 * s, 7, 7, 5, 0, -1.57), i % 2 ? C.scarf : C.cream, 1);
    }

    // ---------- ruined tower: a faceted cylinder, broken top ----------
    const tx = 1480, tb = gy(1480) + 24, tw = 200, th = 470;
    const tops = [60, 30, 0, 40, 70, 110, 96, 160]; const n = tops.length - 1;
    const TC = []; for (let i = 0; i <= n; i++) { const u = i / n * 2 - 1, x = tx + u * tw / 2, z = Math.sqrt(1 - u * u) * 90; const col = [];
      for (let j = 0; j <= 5; j++) { const yTop = tb - th + tops[i]; const y = yTop + (tb - yTop) * j / 5 + (j && j < 5 ? (r() - 0.5) * 16 : 0); col.push([x + (j && j < 5 ? (r() - 0.5) * 6 : 0), y, z]); }
      TC.push(col); }
    loft(Array.from({ length: 6 }, (_, j) => TC.map(c => c[j])), C.stone, 1.3);
    // broken-top rubble facets
    for (let i = 0; i < n; i++) { const a = TC[i][0], b = TC[i + 1][0]; facet(a, b, [(a[0] + b[0]) / 2, Math.min(a[1], b[1]) - 14, a[2] + 20], C.stone, 1.4); }
    // window + door: dark inset gems (facets inside lit, so the stone looks thick)
    const inset = (cx, cy, w, h) => { const pts = [[cx - w, cy + h, 0], [cx - w, cy - h * 0.4, 0], [cx - w * 0.6, cy - h, 0], [cx + w * 0.6, cy - h, 0], [cx + w, cy - h * 0.4, 0], [cx + w, cy + h, 0]]; fan([cx + 4, cy + 4, -30], pts, C.dark, 0.9, true); };
    inset(tx - 6, tb - 276, 26, 32); inset(tx - 6, tb - 44, 34, 44);
    // ivy facets + fallen blocks
    for (let i = 0; i < 9; i++) { const y = tb - 40 - i * 34, x = tx - tw / 2 + 6 + Math.sin(i * 0.9) * 14; fan([x, y, 14], ring(x, y, 13, 9, 4, 0, i * 0.4), C.grass, 1.3); }
    const blockP = (x, y, w, h) => { fan([x + w * 0.4, y - h * 0.6, 26], [[x, y, 0], [x, y - h, 0], [x + w, y - h - 4, 0], [x + w, y, 0]], C.stone, 1.3); };
    blockP(tx + 124, tb, 54, 34); blockP(tx - 172, tb + 6, 48, 28);

    // ---------- characters ----------
    const WX = 768, WY = gy(768) + 8, FX = 1026, FY = gy(1026) + 10, S = 1.42, SF = 1.38; // wanderer about 335 px tall
    const LX = WX + 76 * S, LY = WY - 74 * S;
    // lantern light: low-poly halo rings (flat translucent facets)
    for (const [rr, a] of [[200, 0.07], [130, 0.09], [70, 0.12]]) { const pts = ring(LX, LY, rr, rr, 8, 0, 0.2); for (let i = 0; i < 8; i++) tri([LX, LY], pts[i], pts[(i + 1) % 8], `rgba(255,212,94,${a * (i % 2 ? 0.8 : 1)})`); }
    const wp = (x, y, z = 0) => [WX + x * S, WY + y * S, z * S];
    const fp = (x, y, z = 0) => [FX + x * SF, FY + y * SF, z * SF];
    const limbL = (p, x1, y1, x2, y2, w, base, z = 8) => { const a = Math.atan2(y2 - y1, x2 - x1), s = Math.sin(a) * w / 2, c = Math.cos(a) * w / 2;
      loft([[p(x1 + s, y1 - c), p(x1, y1, z), p(x1 - s, y1 + c)], [p(x2 + s, y2 - c), p(x2, y2, z), p(x2 - s, y2 + c)]], base, 1.4); };
    // shadows: flat dark facets on the grass, a hexagon under the feet and a long one away from the lantern
    const shadowPoly = (cx, cy, rx, ry, a) => { const pts = ring(cx, cy, rx, ry, 6, 0, 0.3); for (let i = 0; i < 6; i++) tri([cx, cy], pts[i], pts[(i + 1) % 6], `rgba(20,30,40,${a})`); };
    shadowPoly(WX - 110, WY + 6, 150, 13, 0.22); shadowPoly(WX + 6, WY + 3, 92, 13, 0.4);
    shadowPoly(FX + 70, FY + 5, 110, 10, 0.2); shadowPoly(FX + 8, FY + 3, 78, 11, 0.4);
    // wanderer
    limbL(wp, -8, -60, -26, -10, 20, C.leg);
    fan(wp(-28, -10, 8), [wp(-42, -14), wp(-14, -16), wp(-12, 0), wp(-44, 0)], C.boot, 1.2);
    facet(wp(-14, -150), wp(-92, -122), wp(-40, -132, 10), C.scarf, 1.2); facet(wp(-40, -132, 10), wp(-92, -122), wp(-62, -124), C.scarf, 1.2);
    loft([[wp(-6, -162, 10), wp(-6, -162, 10), wp(-6, -162, 10), wp(-6, -162, 10), wp(-6, -162, 10)],
          [wp(-34, -138), wp(-20, -132, 24), wp(-2, -130, 30), wp(14, -132, 24), wp(28, -142)],
          [wp(-50, -96), wp(-26, -100, 34), wp(4, -100, 40), wp(26, -102, 30), wp(44, -104)],
          [wp(-64, -42), wp(-30, -46, 30), wp(2, -50, 40), wp(30, -48, 26), wp(56, -54)]], C.cloak, 1.3);
    limbL(wp, 12, -58, 28, -12, 20, C.leg);
    fan(wp(32, -9, 8), [wp(16, -16), wp(42, -18), wp(52, -4), wp(50, 0), wp(16, 0)], C.boot, 1.2);
    limbL(wp, 18, -128, 62, -108, 20, C.cloak, 10);
    fan(wp(66, -108, 8), ring(WX + 66 * S, WY - 108 * S, 10 * S, 10 * S, 5, 0, 0.3), C.skin, 1.2);
    facet(wp(68, -106), wp(78, -96), wp(74, -96), C.ink, 0);
    fan(wp(76, -98, 6), [wp(66, -96), wp(86, -96), wp(80, -103), wp(72, -103)], C.ink, 0.6);
    fan([LX - 3, LY - 4, 30], ring(LX, LY, 15 * S, 20 * S, 6, 0, Math.PI / 6), C.lamp, 1.1);
    fan([LX, LY, 6], ring(LX, LY, 6 * S, 9 * S, 4, 0, 0), '#fffbe6', 0.3);
    fan(wp(76, -50, 6), [wp(62, -54), wp(90, -54), wp(86, -46), wp(66, -46)], C.ink, 0.6);
    // hood: faceted dome + back point; face: small fan
    fan(wp(4, -180, 40), [wp(-36, -200), wp(-12, -214), wp(16, -212), wp(38, -194), wp(44, -164), wp(30, -142), wp(-8, -138), wp(-34, -156)], C.cloak, 1.2);
    facet(wp(-36, -200), wp(-48, -236), wp(-12, -214, 10), C.cloak, 1.2);
    fan(wp(18, -174, 14), ring(WX + 22 * S, WY - 170 * S, 18 * S, 22 * S, 7, 0, 0.2), C.skin, 0.45);
    facet(wp(27, -177), wp(33, -177), wp(30, -171), C.ink, 0);
    facet(wp(22, -162), wp(30, -162), wp(26, -157), mix(C.skin, C.cloak, 0.45), 0);
    loft([[wp(-14, -150), wp(8, -148, 10), wp(30, -146)], [wp(-16, -136), wp(8, -134, 10), wp(32, -134)]], C.scarf, 1.2);
    // fox
    limbL(fp, -24, -26, -32, 0, 9, mix(C.fox, DARK, 0.25), 4); limbL(fp, 20, -26, 14, 0, 9, mix(C.fox, DARK, 0.25), 4);
    loft([[fp(-30, -46), fp(-34, -42, 8), fp(-26, -54)], [fp(-58, -62), fp(-56, -66, 14), fp(-46, -66)], [fp(-66, -88), fp(-58, -88, 14), fp(-48, -88)], [fp(-56, -100), fp(-50, -100, 10), fp(-44, -102)]], C.fox, 1.3);
    fan(fp(-48, -106, 6), [fp(-56, -100), fp(-60, -110), fp(-44, -116), fp(-40, -104)], C.cream, 1);
    loft([[fp(-44, -48), fp(-46, -36, 20), fp(-38, -22)], [fp(-6, -54), fp(-4, -36, 26), fp(-2, -20)], [fp(30, -52), fp(34, -36, 22), fp(30, -22)]], C.fox, 1.2);
    facet(fp(-30, -24), fp(26, -24), fp(0, -18, 10), C.cream, 0.8);
    limbL(fp, -14, -26, -4, 0, 9, C.fox, 4); limbL(fp, 30, -26, 36, 0, 9, C.fox, 4);
    facet(fp(38, -60), fp(42, -88), fp(48, -62, 6), mix(C.fox, DARK, 0.3), 1); facet(fp(48, -64), fp(60, -88), fp(62, -60, 6), C.fox, 1.2);
    fan(fp(46, -50, 22), [fp(26, -48), fp(40, -64), fp(58, -64), fp(64, -52), fp(56, -38), fp(36, -36)], C.fox, 1.2);
    facet(fp(58, -64), fp(86, -48), fp(64, -52, 6), C.fox, 1.3); facet(fp(64, -52, 6), fp(86, -48), fp(56, -40), C.cream, 1.2);
    facet(fp(83, -51), fp(89, -48), fp(84, -45), C.ink, 0); facet(fp(52, -57), fp(58, -57), fp(55, -52), C.ink, 0);

    // ---------- fireflies: tiny glowing diamonds + a faint hexagon ----------
    for (let i = 0; i < 12; i++) {
      const x = 360 + r() * 1340, y = 380 + r() * 420; if (Math.abs(x - 1480) < 120 && y < 780) continue; if (x > 640 && x < 1100 && y > 440) continue;
      const hp = ring(x, y, 16, 16, 6, 0, 0); for (let k = 0; k < 6; k++) tri([x, y], hp[k], hp[(k + 1) % 6], `rgba(255,236,150,${k % 2 ? 0.1 : 0.15})`);
      fan([x, y, 5], [[x, y - 7, 0], [x + 5, y, 0], [x, y + 7, 0], [x - 5, y, 0]], '#fff0a0', 1);
    }

    // ---------- foreground: a dark faceted boulder and low-poly blades cut by the frame (nearest plane) ----------
    HAZE = ['#141826', 0.5]; // the nearest plane is darker
    fan([1800, 1010, 60], [[1640, H + 20, 0], [1680, 1010, 0], [1760, 960, 0], [1870, 950, 0], [1950, 1000, 0], [1960, H + 20, 0]], '#2a3a40', 1.1);
    for (const [x, h, l] of [[1560, 150, -24], [1600, 210, 16], [1650, 170, 34], [1720, 250, -16], [1800, 220, 26], [1870, 280, -24], [620, 110, -12], [660, 140, 12]]) {
      facet([x + l, H - h, 0], [x - 26, H + 10, 0], [x, H + 10, 18], '#2c5040', 1.3); facet([x + l, H - h, 0], [x, H + 10, 18], [x + 26, H + 10, 0], '#2c5040', 1.3); }
    HAZE = null;

    // ---------- label card: a faceted slab with gem swatches ----------
    const cx0 = 40, cy0 = 880, cw = 410, ch = 160;
    const cv = [[cx0, cy0, 0], [cx0 + cw * 0.55, cy0 - 4, 0], [cx0 + cw, cy0, 0], [cx0 + cw, cy0 + ch, 0], [cx0 + cw * 0.4, cy0 + ch + 3, 0], [cx0, cy0 + ch, 0]];
    fan([cx0 + cw * 0.42, cy0 + ch * 0.45, 8], cv, '#ece4d6', 0.5);
    htext(ctx, '20 · Low-poly flat', cx0 + 26, cy0 + 56, { size: 38, weight: 800, fill: C.ink });
    [C.sky0, C.sky3, C.grass, C.stone, C.cloak, C.fox].forEach((col, i) => { const x = cx0 + 50 + i * 62, y = cy0 + 108; fan([x - 3, y - 3, 22], [[x - 24, y - 22, 0], [x + 24, y - 22, 0], [x + 24, y + 22, 0], [x - 24, y + 22, 0]], col, 1); });
  },
};
