// r04 Side-view tactics shooter — steampunk cartoon HD: a cross-section of the derelict sky-ship "Starling" at sunset.
// Clean shapes, warm brass and copper, chunky readable characters, soft shading, even dark-brown lines.
// Our own crew (Finch the goggled sniper, Odette with her wrench-cannon, Big Tuck the brawler) vs two of our own
// salvage bots (a crouching Boiler Bot and a floating Gyro Sentry). Finch aims by hand: the laser sight ricochets
// once off the steel bulkhead to reach the bot hiding behind full cover.

const R4L = [-0.7, -0.71]; // key light: warm lanterns from the upper left; cool sky bounce on the other side
const R4INK = '#2a1810';
function r4Shift(path, sx, sy) { const p = new Path2D(); p.addPath(path); p.addPath(path, new DOMMatrix().translate(sx, sy)); return p; }
// soft-shaded clean shape: base, soft shadow away from the light, warm highlight, cool bounce, even dark line
function r4Paint(ctx, path, base, shade, o = {}) {
  const { d = 10, soft = 2.2, hi = null, hiW = 6, hiA = 0.6, bounce = '#8ec8e8', bW = 4, bA = 0.35, line = R4INK, lw = 3.5, L = R4L } = o;
  ctx.save();
  ctx.fillStyle = base; ctx.fill(path);
  ctx.save(); ctx.clip(path); ctx.filter = `blur(${soft}px)`;
  ctx.fillStyle = shade; ctx.fill(r4Shift(path, L[0] * d, L[1] * d), 'evenodd');
  if (hi) { ctx.globalAlpha = hiA; ctx.fillStyle = hi; ctx.fill(r4Shift(path, -L[0] * hiW, -L[1] * hiW), 'evenodd'); }
  if (bounce) { ctx.globalAlpha = bA; ctx.fillStyle = bounce; ctx.fill(r4Shift(path, L[0] * bW, L[1] * bW), 'evenodd'); }
  ctx.restore();
  if (line && lw) { ctx.lineJoin = 'round'; ctx.lineCap = 'round'; ctx.lineWidth = lw; ctx.strokeStyle = line; ctx.stroke(path); }
  ctx.restore();
}
function r4Glow(ctx, x, y, rad, col, a = 1, mode = 'lighter') {
  ctx.save(); ctx.globalCompositeOperation = mode; const g = ctx.createRadialGradient(x, y, 0, x, y, rad);
  g.addColorStop(0, rgba(col, a)); g.addColorStop(0.4, rgba(col, a * 0.4)); g.addColorStop(1, rgba(col, 0));
  ctx.fillStyle = g; ctx.fillRect(x - rad, y - rad, rad * 2, rad * 2); ctx.restore();
}
function r4Layer(ctx, fn, blur = 0, alpha = 1, mode = 'source-over') {
  const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d'); fn(x);
  ctx.save(); if (blur) ctx.filter = `blur(${blur}px)`; ctx.globalAlpha = alpha; ctx.globalCompositeOperation = mode; ctx.drawImage(c, 0, 0); ctx.restore();
}
// smooth bent limb (3 joints) as one simple outline
function r4Limb(pts, w0, w1, wm) {
  const [A, B, C] = pts; if (wm === undefined) wm = (w0 + w1) / 2;
  const nrm = (x, y) => { const l = Math.hypot(x, y) || 1; return [x / l, y / l]; };
  const d1 = nrm(B[0] - A[0], B[1] - A[1]), d2 = nrm(C[0] - B[0], C[1] - B[1]);
  const n1 = [-d1[1], d1[0]], n2 = [-d2[1], d2[0]], nb = nrm(n1[0] + n2[0], n1[1] + n2[1]);
  const m = wm / Math.max(0.55, nb[0] * n1[0] + nb[1] * n1[1]);
  const t1 = Math.atan2(n1[1], n1[0]), t2 = Math.atan2(n2[1], n2[0]);
  return P(p => {
    p.moveTo(A[0] + n1[0] * w0, A[1] + n1[1] * w0);
    p.quadraticCurveTo(B[0] + nb[0] * m, B[1] + nb[1] * m, C[0] + n2[0] * w1, C[1] + n2[1] * w1);
    p.arc(C[0], C[1], w1, t2, t2 - Math.PI, true);
    p.quadraticCurveTo(B[0] - nb[0] * m, B[1] - nb[1] * m, A[0] - n1[0] * w0, A[1] - n1[1] * w0);
    p.arc(A[0], A[1], w0, t1 + Math.PI, t1, true);
    p.closePath();
  });
}
function r4Rivets(ctx, pts, r = 3.2) { for (const [x, y] of pts) { fillP(ctx, ellP(x + 0.8, y + 1, r, r), 'rgba(30,16,8,0.55)'); fillP(ctx, ellP(x, y, r, r), '#d8a860'); fillP(ctx, ellP(x - r * 0.3, y - r * 0.35, r * 0.4, r * 0.4), '#fff0c0'); } }
function r4Denoise(ctx, step) {
  const id = ctx.getImageData(0, 0, W, H), d = id.data, src = new Uint8ClampedArray(d);
  for (let y = 1; y < H - 1; y++) for (let x = 1; x < W - 1; x++) {
    const i = (y * W + x) * 4;
    for (let c = 0; c < 3; c++) {
      let s = 0, mn = 255, mx = 0;
      for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) { const v = src[i + (dy * W + dx) * 4 + c]; s += v; if (v < mn) mn = v; if (v > mx) mx = v; }
      const v = mx - mn <= 6 ? s / 9 : src[i + c];
      d[i + c] = Math.max(0, Math.min(255, Math.round(v / step) * step));
    }
  }
  ctx.putImageData(id, 0, 0);
}

// ---------------- geometry of the ship section ----------------
const R4 = { L: 60, R: 1860, TOP: 214, C1: 232, F1: 640, C2: 676, F2: 936, KEEL: 1000, BRIDGE: 468, BRX: 560, WALL: 1722 };

// ---------------- sky ----------------
function r4Sky(ctx, r) {
  vgradFill(ctx, 0, 0, W, H, [[0, '#2f5a84'], [0.35, '#6f8fb0'], [0.62, '#f2b483'], [0.8, '#f6cf98'], [1, '#e6987a']]);
  r4Glow(ctx, 260, 700, 700, '#ffe2a8', 0.55, 'source-over');
  // cloud banks: soft cel, warm lit tops, cool lavender undersides
  r4Layer(ctx, x => {
    const cloud = (cx, cy, w, h, lit, sh) => {
      const pts = []; const n = 9; for (let i = 0; i <= n; i++) pts.push([cx - w / 2 + w * i / n, cy - h * (0.5 + 0.5 * Math.sin(i / n * Math.PI)) * (0.7 + r() * 0.5)]);
      for (const [px, py] of pts) { x.fillStyle = sh; x.beginPath(); x.arc(px, py + h * 0.55, h * (0.35 + r() * 0.25), 0, 7); x.fill(); }
      x.fillStyle = sh; x.fillRect(cx - w / 2, cy - h * 0.1, w, h * 0.5);
      for (const [px, py] of pts) { x.fillStyle = lit; x.beginPath(); x.arc(px - 6, py + h * 0.4, h * (0.3 + r() * 0.2), 0, 7); x.fill(); }
    };
    cloud(300, 1000, 700, 160, '#ffd8b0', '#c89ab0'); cloud(1500, 1030, 900, 180, '#ffd2a8', '#c08aa8'); cloud(900, 1070, 800, 140, '#ffe0b8', '#d0a0b0');
    cloud(1650, 180, 500, 90, '#ffd8c0', '#9a9ac0'); cloud(200, 160, 420, 70, '#f8d0c0', '#9098c0');
  }, 2);
  // distant airships (soft, low contrast)
  r4Layer(ctx, x => {
    for (const [ax, ay, s] of [[1720, 120, 0.5], [120, 96, 0.35]]) {
      x.fillStyle = '#7a7aa0'; x.beginPath(); x.ellipse(ax, ay, 90 * s, 34 * s, 0, 0, 7); x.fill();
      x.fillRect(ax - 30 * s, ay + 30 * s, 60 * s, 16 * s);
      x.strokeStyle = '#7a7aa0'; x.lineWidth = 2; x.beginPath(); x.moveTo(ax - 20 * s, ay + 30 * s); x.lineTo(ax - 26 * s, ay + 20 * s); x.moveTo(ax + 20 * s, ay + 30 * s); x.lineTo(ax + 26 * s, ay + 20 * s); x.stroke();
    }
  }, 1.2, 0.7);
}

// ---------------- the balloon and top deck ----------------
function r4Balloon(ctx, r) {
  // the patched gas bag: only its belly shows under the HUD; ochre canvas panels, brass bands, ropes to the rail
  const env = P(p => { p.moveTo(120, -40); p.lineTo(1800, -40); p.bezierCurveTo(1820, 60, 1720, 150, 1560, 158); p.lineTo(360, 158); p.bezierCurveTo(200, 150, 100, 60, 120, -40); p.closePath(); });
  r4Paint(ctx, env, '#c8704a', '#8a3e34', { d: 26, soft: 10, hi: '#ffc890', hiW: 14, hiA: 0.5, lw: 4 });
  ctx.save(); ctx.clip(env);
  for (let k = 0; k < 14; k++) { const x = 150 + k * 125; strokeP(ctx, P(p => { p.moveTo(x, -40); p.quadraticCurveTo(x + (x - 960) * 0.06, 90, x + (x - 960) * 0.1, 170); }), rgba('#6a2a24', 0.45), 3); }
  for (const [px, py, pw, ph, col] of [[470, 40, 110, 60, '#d8a070'], [1330, 50, 100, 70, '#9a8a6a']]) { fillP(ctx, rrP(px, py, pw, ph, 4), col); strokeP(ctx, rrP(px, py, pw, ph, 4), R4INK, 2.5); for (let s = 6; s < pw; s += 12) { strokeP(ctx, P(p => { p.moveTo(px + s, py - 4); p.lineTo(px + s, py + 4); p.moveTo(px + s, py + ph - 4); p.lineTo(px + s, py + ph + 4); }), R4INK, 1.6); } }
  // roundness: darker toward the belly, a soft sheen band
  ctx.save(); const bg = ctx.createLinearGradient(0, 0, 0, 160); bg.addColorStop(0, 'rgba(255,220,170,0.25)'); bg.addColorStop(0.55, 'rgba(0,0,0,0)'); bg.addColorStop(1, 'rgba(60,10,20,0.35)'); ctx.fillStyle = bg; ctx.fillRect(100, -40, 1720, 210); ctx.restore();
  // a long tear with a cable patch
  strokeP(ctx, P(p => { p.moveTo(1460, 30); p.lineTo(1500, 70); p.lineTo(1480, 96); p.lineTo(1530, 130); }), '#3a1a14', 6);
  ctx.restore();
  // brass band at the bottom of the envelope
  r4Paint(ctx, rrP(330, 146, 1260, 18, 9), '#e0a850', '#9a6424', { d: 5, hi: '#fff0b0', hiW: 3, lw: 3 });
  r4Rivets(ctx, Array.from({ length: 30 }, (_, k) => [350 + k * 42, 155]), 2.6);
  // rigging ropes to the top-deck rail
  for (let k = 0; k < 9; k++) { const x0 = 380 + k * 145, x1 = 200 + k * 190; strokeP(ctx, P(p => { p.moveTo(x0, 160); p.quadraticCurveTo((x0 + x1) / 2, 196, x1, 178); }), '#4a2a18', 3.5); }
}
function r4TopDeck(ctx) {
  // railing on the open top deck
  for (let x = R4.L + 30; x < R4.R; x += 60) r4Paint(ctx, rrP(x - 5, 176, 10, 40, 3), '#9a6038', '#5a3420', { d: 3, hi: '#e8b080', hiW: 2, lw: 2.5 });
  r4Paint(ctx, rrP(R4.L, 170, R4.R - R4.L, 12, 6), '#b87a44', '#6a4024', { d: 4, hi: '#f0c890', hiW: 3, lw: 3 });
}

// ---------------- interior: back walls, rooms, props ----------------
function r4Planks(ctx, r, x0, y0, x1, y1, base, vary) {
  ctx.save(); ctx.beginPath(); ctx.rect(x0, y0, x1 - x0, y1 - y0); ctx.clip();
  ctx.fillStyle = base; ctx.fillRect(x0, y0, x1 - x0, y1 - y0);
  for (let y = y0; y < y1; y += 34) {
    let x = x0 - r() * 120;
    while (x < x1) { const w = 120 + r() * 160; ctx.fillStyle = mix(base, r() < 0.5 ? '#000000' : vary, r() * 0.14); ctx.fillRect(x + 2, y + 2, w - 4, 30); strokeP(ctx, P(p => { p.moveTo(x, y); p.lineTo(x, y + 34); }), rgba('#1a0e08', 0.55), 2.5); if (r() < 0.3) fillP(ctx, ellP(x + w * 0.6, y + 16, 6, 3), rgba('#1a0e08', 0.35)); for (const yy of [8, 26]) fillP(ctx, ellP(x + 8, y + yy, 2, 2), rgba('#1a0e08', 0.6)); x += w; }
    strokeP(ctx, P(p => { p.moveTo(x0, y); p.lineTo(x1, y); }), rgba('#1a0e08', 0.6), 3);
    // grain
    for (let k = 0; k < 8; k++) { const gx = x0 + r() * (x1 - x0), gw = 30 + r() * 80; strokeP(ctx, P(p => { p.moveTo(gx, y + 8 + r() * 18); p.lineTo(gx + gw, y + 8 + r() * 18); }), rgba('#1a0e08', 0.18), 1.5); }
  }
  ctx.restore();
}
function r4Interior(ctx, r) {
  // upper deck back wall + lower deck back wall (warm dark wood)
  r4Planks(ctx, r, R4.L, R4.C1, R4.R, R4.F1, '#6a3e28', '#a0683e');
  r4Planks(ctx, r, R4.L, R4.C2, R4.R, R4.F2, '#5e3624', '#94603a');
  // the steel bulkhead (the ricochet wall) and engine bay behind it
  const bw = P(p => p.rect(R4.WALL, R4.C1, R4.R - R4.WALL, R4.F1 - R4.C1));
  r4Paint(ctx, bw, '#7c8a90', '#4a565e', { d: 0.1, hi: null, bounce: null, lw: 0 });
  ctx.save(); ctx.clip(bw);
  for (let y = R4.C1; y < R4.F1; y += 102) for (let x = R4.WALL; x < R4.R; x += 70) {
    const pl = rrP(x + 2, y + 2, 66, 98, 4); const g = ctx.createLinearGradient(x, y, x + 70, y + 100); g.addColorStop(0, '#a6b4b8'); g.addColorStop(0.5, '#7a888e'); g.addColorStop(1, '#56626a'); ctx.fillStyle = g; ctx.fill(pl); strokeP(ctx, pl, '#2a3034', 2.5);
    r4Rivets(ctx, [[x + 9, y + 9], [x + 61, y + 9], [x + 9, y + 93], [x + 61, y + 93]], 2.6);
  }
  // shine streak on the steel
  ctx.globalAlpha = 0.35; fillP(ctx, polyP([[R4.WALL + 20, R4.C1], [R4.WALL + 60, R4.C1], [R4.WALL + 10, R4.F1], [R4.WALL - 30, R4.F1]]), '#ffffff'); ctx.globalAlpha = 1;
  ctx.restore();
  strokeP(ctx, P(p => { p.moveTo(R4.WALL, R4.C1); p.lineTo(R4.WALL, R4.F1); }), R4INK, 5);
  // warning stripes along the bulkhead base
  ctx.save(); ctx.beginPath(); ctx.rect(R4.WALL, R4.F1 - 26, R4.R - R4.WALL, 26); ctx.clip(); fillP(ctx, P(p => p.rect(R4.WALL, R4.F1 - 26, 200, 26)), '#e8b040'); for (let x = R4.WALL - 30; x < R4.R; x += 32) fillP(ctx, polyP([[x, R4.F1], [x + 16, R4.F1], [x + 42, R4.F1 - 26], [x + 26, R4.F1 - 26]]), '#2a1e14'); ctx.restore();
  // vertical brass-capped beams (ribs) on the back walls
  for (const bx of [R4.L + 10, 700, 1300]) for (const [y0, y1] of [[R4.C1, R4.F1], [R4.C2, R4.F2]]) {
    r4Paint(ctx, rrP(bx - 18, y0, 36, y1 - y0, 3), '#4e2c1a', '#2e1a10', { d: 8, hi: '#a06a40', hiW: 4, lw: 3 });
    r4Paint(ctx, rrP(bx - 22, y0, 44, 18, 3), '#d8a050', '#8a5a20', { d: 4, hi: '#fff0b0', hiW: 3, lw: 2.5 }); r4Paint(ctx, rrP(bx - 22, y1 - 18, 44, 18, 3), '#d8a050', '#8a5a20', { d: 4, hi: '#fff0b0', hiW: 3, lw: 2.5 });
  }
  // round porthole window on the bridge (sky through it) + ship's wheel + chart
  const pw = [300, 330, 64];
  ctx.save(); ctx.clip(ellP(pw[0], pw[1], pw[2], pw[2])); vgradFill(ctx, pw[0] - 70, pw[1] - 70, 140, 140, ['#7898b8', '#f6c090', '#f0a070']); fillP(ctx, ellP(pw[0] + 20, pw[1] + 50, 60, 24), '#ffe0c0'); ctx.restore();
  strokeP(ctx, ellP(pw[0], pw[1], pw[2] + 8, pw[2] + 8), R4INK, 4); r4Paint(ctx, P(p => { p.ellipse(pw[0], pw[1], pw[2] + 14, pw[2] + 14, 0, 0, 7); p.ellipse(pw[0], pw[1], pw[2], pw[2], 0, 0, 7, true); }), '#e0a850', '#9a6424', { d: 5, hi: '#fff0b0', hiW: 4, lw: 3 });
  r4Rivets(ctx, Array.from({ length: 12 }, (_, k) => [pw[0] + Math.cos(k / 12 * 6.283) * (pw[2] + 7), pw[1] + Math.sin(k / 12 * 6.283) * (pw[2] + 7)]), 2.4);
  ctx.globalAlpha = 0.5; strokeP(ctx, P(p => { p.moveTo(pw[0] - 30, pw[1] - 20); p.lineTo(pw[0] - 10, pw[1] - 44); }), '#ffffff', 5); ctx.globalAlpha = 1;
  // copper steam pipes along the ceilings, valves, a gauge by the bulkhead, a leak puff
  const pipe = (pts, w) => { r4Paint(ctx, polyP(pts.map(([x, y]) => [x, y - w / 2]).concat(pts.slice().reverse().map(([x, y]) => [x, y + w / 2]))), '#c8703a', '#7a3a1e', { d: 4, hi: '#ffc890', hiW: 3, lw: 3 }); };
  pipe([[1310, 262], [1722, 262]], 18); pipe([[1310, 290], [1722, 290]], 12);
  pipe([[700, 700], [1860, 700]], 16);
  for (const x of [1400, 1560, 1700]) r4Paint(ctx, rrP(x - 6, 250, 12, 24, 3), '#e0a850', '#946020', { d: 3, hi: '#fff0b0', hiW: 2, lw: 2.5 });
  for (const x of [820, 1100, 1340, 1620]) r4Paint(ctx, rrP(x - 7, 690, 14, 20, 3), '#e0a850', '#946020', { d: 3, hi: '#fff0b0', hiW: 2, lw: 2.5 });
  ctx.save(); ctx.translate(1600, 274); r4Paint(ctx, ellP(0, 34, 22, 22), '#e0a850', '#946020', { d: 4, hi: '#fff0b0', hiW: 3, lw: 3 }); fillP(ctx, ellP(0, 34, 16, 16), '#f6eedc'); for (let k = 0; k < 7; k++) { const a = Math.PI * (0.8 + k * 0.23); strokeP(ctx, P(p => { p.moveTo(Math.cos(a) * 12, 34 + Math.sin(a) * 12); p.lineTo(Math.cos(a) * 15, 34 + Math.sin(a) * 15); }), R4INK, 1.6); } strokeP(ctx, P(p => { p.moveTo(0, 34); p.lineTo(10, 26); }), '#c8322a', 2.5); strokeP(ctx, P(p => { p.moveTo(0, 0); p.lineTo(0, 12); }), '#7a3a1e', 6); ctx.restore();
  for (let k = 0; k < 4; k++) { ctx.globalAlpha = 0.5 - k * 0.1; fillP(ctx, ellP(1180 + k * 12, 716 + k * 14, 8 + k * 5, 6 + k * 4), '#f0ece6'); } ctx.globalAlpha = 1;
  // lifebuoy and a rope coil on the hold wall
  ctx.save(); ctx.translate(880, 340);
  r4Paint(ctx, P(p => { p.ellipse(0, 0, 40, 40, 0, 0, 7); p.ellipse(0, 0, 22, 22, 0, 0, 7, true); }), '#f2e6d4', '#b8aa98', { d: 6, hi: '#ffffff', hiW: 3, lw: 3.5 });
  for (let k = 0; k < 4; k++) { ctx.save(); ctx.rotate(k * Math.PI / 2 + 0.4); fillP(ctx, P(p => { p.arc(0, 0, 39, -0.28, 0.28); p.arc(0, 0, 23, 0.28, -0.28, true); p.closePath(); }), '#c8423a'); ctx.restore(); }
  strokeP(ctx, P(p => { p.ellipse(0, 0, 40, 40, 0, 0, 7); p.moveTo(22, 0); p.ellipse(0, 0, 22, 22, 0, 0, 7); }), R4INK, 3);
  htext(ctx, 'STARLING', 0, -46, { size: 14, weight: 900, fill: '#e8d8b8', align: 'center', stroke: R4INK, lw: 4 });
  ctx.restore();
  for (let k = 0; k < 4; k++) strokeP(ctx, ellP(980, 380 + k * 5, 30 - k * 2, 12), k % 2 ? '#c8a060' : '#a07a40', 6);
  strokeP(ctx, ellP(980, 388, 32, 22), R4INK, 2.5);
  // chart pinned to the wall
  ctx.save(); ctx.translate(140, 280); ctx.rotate(-0.05); r4Paint(ctx, rrP(0, 0, 90, 110, 3), '#e8d8b0', '#b8a07a', { d: 6, hi: null, lw: 2.5 }); strokeP(ctx, P(p => { p.moveTo(12, 80); p.bezierCurveTo(30, 40, 60, 90, 78, 30); }), '#b03a2a', 2.5); fillP(ctx, ellP(78, 30, 4, 4), '#b03a2a'); for (let k = 0; k < 4; k++) strokeP(ctx, P(p => { p.moveTo(10, 14 + k * 8); p.lineTo(50 + k * 5, 14 + k * 8); }), rgba('#5a4a3a', 0.6), 1.5); fillP(ctx, ellP(45, 6, 4, 4), '#c83a2a'); ctx.restore();
}

function r4Crate(ctx, x, y, w, h, label) {
  const c = rrP(x, y, w, h, 4);
  r4Paint(ctx, c, '#b07a48', '#6e4426', { d: 12, hi: '#f0c890', hiW: 5, lw: 3.5 });
  ctx.save(); ctx.clip(c);
  for (let yy = y + h / 3; yy < y + h - 4; yy += h / 3) strokeP(ctx, P(p => { p.moveTo(x, yy); p.lineTo(x + w, yy); }), rgba('#3a2010', 0.5), 2);
  strokeP(ctx, P(p => { p.moveTo(x + 8, y + 8); p.lineTo(x + w - 8, y + h - 8); }), '#8a5a32', 9); strokeP(ctx, P(p => { p.moveTo(x + 8, y + 8); p.lineTo(x + w - 8, y + h - 8); }), rgba('#2a1810', 0.6), 2);
  ctx.restore();
  for (const [cx, cy] of [[x, y], [x + w, y], [x, y + h], [x + w, y + h]]) { const q = rrP(cx - 9, cy - 9, 18, 18, 3); r4Paint(ctx, q, '#e0a850', '#946020', { d: 4, hi: '#fff0b0', hiW: 2, lw: 2.5 }); }
  if (label) { ctx.save(); ctx.globalAlpha = 0.75; htext(ctx, label, x + w * 0.5, y + h * 0.62, { size: Math.min(26, h * 0.32), weight: 900, fill: '#3a2010', align: 'center' }); ctx.restore(); }
}
function r4Barrel(ctx, x, y, w, h) {
  const b = P(p => { p.moveTo(x + 6, y); p.lineTo(x + w - 6, y); p.quadraticCurveTo(x + w + 6, y + h / 2, x + w - 6, y + h); p.lineTo(x + 6, y + h); p.quadraticCurveTo(x - 6, y + h / 2, x + 6, y); p.closePath(); });
  r4Paint(ctx, b, '#9a5a34', '#5a3020', { d: 12, hi: '#e8a870', hiW: 5, lw: 3.5 });
  for (const t of [0.18, 0.82]) r4Paint(ctx, rrP(x - 2, y + h * t - 6, w + 4, 12, 4), '#8a8a8a', '#4a4e52', { d: 3, hi: '#e8eef0', hiW: 2, lw: 2.5 });
  for (let k = 1; k < 4; k++) strokeP(ctx, P(p => { p.moveTo(x + w * k / 4, y + 4); p.quadraticCurveTo(x + w * k / 4 + (k - 2) * 4, y + h / 2, x + w * k / 4, y + h - 4); }), rgba('#2a1408', 0.4), 2);
}
function r4Structure(ctx, r) {
  // --- bridge platform (raised, left) with stairs down into the hold ---
  r4Planks(ctx, r, R4.L, R4.BRIDGE + 22, R4.BRX, R4.F1, '#4a2a1c', '#7a4a2e'); // shadowed space under the platform
  r4Barrel(ctx, 110, 540, 70, 100); r4Barrel(ctx, 190, 556, 64, 84); r4Crate(ctx, 270, 566, 110, 74, 'TEA');
  fillP(ctx, rrP(R4.L, R4.BRIDGE + 22, R4.BRX - R4.L, 40), 'rgba(20,10,6,0.45)');
  r4Paint(ctx, rrP(R4.L, R4.BRIDGE, R4.BRX - R4.L, 24, 3), '#a26a3c', '#5e3a22', { d: 8, hi: '#f0c088', hiW: 4, lw: 3.5 });
  r4Paint(ctx, rrP(R4.L, R4.BRIDGE + 20, R4.BRX - R4.L, 8, 2), '#d8a050', '#8a5a20', { d: 3, hi: null, lw: 2.5 });
  for (const sx of [180, 420]) r4Paint(ctx, rrP(sx - 10, R4.BRIDGE + 26, 20, R4.F1 - R4.BRIDGE - 26, 3), '#5e3822', '#3a2214', { d: 5, hi: '#9a6a44', hiW: 3, lw: 3 });
  // railing at the platform edge (low, the rifle clears it)
  for (let x = R4.BRX - 140; x <= R4.BRX - 8; x += 33) r4Paint(ctx, rrP(x - 4, R4.BRIDGE - 52, 8, 52, 3), '#d8a050', '#8a5a20', { d: 3, hi: '#fff0b0', hiW: 2, lw: 2.5 });
  r4Paint(ctx, rrP(R4.BRX - 150, R4.BRIDGE - 60, 150, 12, 6), '#e0a850', '#946020', { d: 4, hi: '#fff0b0', hiW: 3, lw: 3 });
  // ship's wheel on its pedestal
  r4Paint(ctx, rrP(222, R4.BRIDGE - 90, 24, 90, 4), '#7a4a2a', '#4a2a18', { d: 5, hi: '#c08a5a', hiW: 3, lw: 3 });
  ctx.save(); ctx.translate(234, R4.BRIDGE - 100);
  for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; r4Paint(ctx, capP(Math.cos(a) * 14, Math.sin(a) * 14, Math.cos(a) * 56, Math.sin(a) * 56, 4, 6), '#a0683c', '#5e3a22', { d: 3, hi: null, lw: 2.5 }); }
  r4Paint(ctx, P(p => { p.ellipse(0, 0, 44, 44, 0, 0, 7); p.ellipse(0, 0, 34, 34, 0, 0, 7, true); }), '#b07a48', '#6e4426', { d: 5, hi: '#f0c890', hiW: 3, lw: 3 });
  r4Paint(ctx, ellP(0, 0, 12, 12), '#e0a850', '#946020', { d: 3, hi: '#fff0b0', hiW: 2, lw: 2.5 });
  ctx.restore();
  // stairs
  for (let k = 0; k < 6; k++) { const sx = R4.BRX + k * 24, sy = R4.BRIDGE + k * 29; r4Paint(ctx, rrP(sx, sy, 34, 14, 3), '#a26a3c', '#5e3a22', { d: 4, hi: '#f0c088', hiW: 2, lw: 2.5 }); }
  strokeP(ctx, P(p => { p.moveTo(R4.BRX + 4, R4.BRIDGE + 10); p.lineTo(R4.BRX + 150, R4.F1); }), R4INK, 9); strokeP(ctx, P(p => { p.moveTo(R4.BRX + 4, R4.BRIDGE + 10); p.lineTo(R4.BRX + 150, R4.F1); }), '#7a4a2a', 4);
  // --- hold props: cargo net, sacks, back crates, a closed riveted door ---
  r4Crate(ctx, 1066, 528, 104, 112, 'S-7'); r4Crate(ctx, 1080, 452, 80, 76, null);
  for (const [sx, sy] of [[1150, 896], [1112, 908]]) r4Paint(ctx, blobP([[sx - 30, sy + 40], [sx - 34, sy + 6], [sx - 14, sy - 14], [sx + 14, sy - 12], [sx + 30, sy + 8], [sx + 28, sy + 40]]), '#c8a878', '#8a6a48', { d: 10, hi: '#fff0c8', hiW: 4, lw: 3 });
  // riveted door to the engine room (closed)
  const dr = P(p => { p.moveTo(1186, R4.F1); p.lineTo(1186, 400); p.arc(1236, 400, 50, Math.PI, 0); p.lineTo(1286, R4.F1); p.closePath(); });
  r4Paint(ctx, dr, '#8a6040', '#4e3220', { d: 10, hi: '#d0a070', hiW: 4, lw: 4 });
  strokeP(ctx, P(p => { p.moveTo(1186, 400); p.arc(1236, 400, 42, Math.PI, 0); }), '#d8a050', 6);
  for (const y of [470, 580]) r4Paint(ctx, rrP(1190, y, 92, 14, 3), '#9a9ea0', '#5a6064', { d: 3, hi: '#ffffff', hiW: 2, lw: 2.5 });
  r4Paint(ctx, ellP(1268, 520, 9, 9), '#e0a850', '#946020', { d: 3, hi: '#fff0b0', hiW: 2, lw: 2.5 });
  r4Paint(ctx, ellP(1236, 400, 20, 20), '#9fd8e8', '#5a8aa0', { d: 5, hi: '#ffffff', hiW: 3, lw: 3 });
  // --- lower deck rooms ---
  // galley: stove with a glowing fire door, hanging pots, bunk
  r4Paint(ctx, rrP(150, 800, 140, 136, 8), '#3e3a3c', '#222024', { d: 10, hi: '#8a8690', hiW: 4, lw: 3.5 });
  fillP(ctx, rrP(184, 842, 72, 48, 6), '#ffb040'); fillP(ctx, rrP(194, 852, 52, 30, 4), '#fff0a0'); strokeP(ctx, rrP(184, 842, 72, 48, 6), R4INK, 3);
  r4Paint(ctx, rrP(196, 700, 40, 104, 3), '#3e3a3c', '#222024', { d: 6, hi: '#8a8690', hiW: 3, lw: 3 });
  for (const [px, py, pr] of [[340, 740, 22], [392, 752, 16]]) { strokeP(ctx, P(p => { p.moveTo(px, R4.C2); p.lineTo(px, py - pr); }), R4INK, 2.5); r4Paint(ctx, P(p => { p.arc(px, py, pr, 0, Math.PI); p.closePath(); }), '#c8763a', '#7a3e1e', { d: 5, hi: '#ffc080', hiW: 3, lw: 3 }); }
  r4Paint(ctx, rrP(420, 760, 150, 22, 4), '#8a5a34', '#4e3220', { d: 5, hi: '#d0a070', hiW: 3, lw: 3 });
  r4Paint(ctx, rrP(430, 744, 130, 18, 8), '#b8c4c8', '#7a868e', { d: 5, hi: '#ffffff', hiW: 3, lw: 2.5 }); // bunk mattress
  // open round doorway between galley and corridor
  const od = P(p => { p.moveTo(600, R4.F2); p.lineTo(600, 760); p.arc(650, 760, 50, Math.PI, 0); p.lineTo(700, R4.F2); p.closePath(); });
  fillP(ctx, od, '#1e120c'); strokeP(ctx, od, '#d8a050', 10); strokeP(ctx, od, R4INK, 3);
  // big breach in the hull at lower right: sky and clouds through broken planks
  const br = polyP([[1380, 760], [1420, 712], [1470, 730], [1520, 694], [1580, 716], [1640, 700], [1700, 742], [1730, 800], [1712, 860], [1660, 890], [1600, 872], [1530, 900], [1460, 880], [1400, 850]]);
  ctx.save(); ctx.clip(br); vgradFill(ctx, 1370, 690, 380, 220, ['#88a0c0', '#f0b890', '#f6d0a0']);
  fillP(ctx, ellP(1520, 880, 120, 40), '#ffe6c8'); fillP(ctx, ellP(1650, 860, 90, 30), '#f8d8c0'); fillP(ctx, ellP(1460, 800, 60, 10), rgba('#ffffff', 0.5)); ctx.restore();
  strokeP(ctx, br, R4INK, 4);
  for (const [x, y, a, l] of [[1420, 712, -0.9, 40], [1520, 694, -1.3, 34], [1640, 700, -1.9, 44], [1730, 800, 0.2, 36], [1600, 872, 1.6, 30], [1460, 880, 1.9, 40]]) { ctx.save(); ctx.translate(x, y); ctx.rotate(a); r4Paint(ctx, polyP([[0, -8], [l, -4], [l + 10, 2], [l - 4, 8], [0, 8]]), '#7a4a2e', '#4a2a1a', { d: 4, hi: '#c08a5a', hiW: 2, lw: 2.5 }); ctx.restore(); }
  // ladder through the hatch between decks
  for (const lx of [972, 1028]) r4Paint(ctx, rrP(lx - 6, R4.F1 - 70, 12, R4.F2 - R4.F1 + 70, 4), '#b07a48', '#6e4426', { d: 4, hi: '#f0c890', hiW: 2, lw: 2.5 });
  for (let y = R4.F1 - 50; y < R4.F2 - 10; y += 34) r4Paint(ctx, rrP(972, y, 56, 9, 3), '#d8a050', '#8a5a20', { d: 3, hi: '#fff0b0', hiW: 2, lw: 2 });
}
// floors as cross-sections, hull side cuts and keel (drawn after the props so they read as the "cut" edge)
function r4Section(ctx, r) {
  const sec = (x, y, w, h) => {
    r4Paint(ctx, rrP(x, y, w, h, 3), '#5a3420', '#3a2014', { d: 6, hi: null, lw: 4 });
    ctx.save(); ctx.clip(rrP(x, y, w, h, 3)); for (let k = x - h; k < x + w; k += 14) strokeP(ctx, P(p => { p.moveTo(k, y + h); p.lineTo(k + h, y); }), rgba('#1a0c06', 0.35), 3); ctx.restore();
    r4Paint(ctx, rrP(x, y, w, 10, 3), '#c08a50', '#7a5028', { d: 3, hi: '#ffe0a0', hiW: 2, lw: 3 }); // floor boards edge (lit)
  };
  // upper floor with the hatch gap at the ladder
  sec(R4.L, R4.F1, 940 - R4.L, R4.C2 - R4.F1); sec(1060, R4.F1, R4.R - 1060, R4.C2 - R4.F1);
  fillP(ctx, rrP(940, R4.F1 + 4, 120, R4.C2 - R4.F1 - 4, 2), '#1a0e08');
  for (const lx of [972, 1028]) r4Paint(ctx, rrP(lx - 6, R4.F1 - 10, 12, R4.C2 - R4.F1 + 20, 4), '#b07a48', '#6e4426', { d: 4, hi: '#f0c890', hiW: 2, lw: 2.5 });
  r4Rivets(ctx, Array.from({ length: 30 }, (_, k) => [R4.L + 40 + k * 62, R4.F1 + 24]).filter(([x]) => x < 930 || x > 1070), 3);
  // roof (top deck) section
  sec(R4.L, R4.TOP, R4.R - R4.L, R4.C1 - R4.TOP);
  // lower floor + keel
  sec(R4.L, R4.F2, R4.R - R4.L, 26);
  const keel = P(p => { p.moveTo(R4.L, R4.F2 + 26); p.lineTo(R4.R, R4.F2 + 26); p.quadraticCurveTo(R4.R - 40, R4.KEEL + 20, R4.R - 200, R4.KEEL + 30); p.lineTo(R4.L + 160, R4.KEEL + 30); p.quadraticCurveTo(R4.L + 20, R4.KEEL + 20, R4.L, R4.F2 + 26); p.closePath(); });
  r4Paint(ctx, keel, '#6a3e26', '#3a2014', { d: 10, hi: '#b07a48', hiW: 4, lw: 4 });
  ctx.save(); ctx.clip(keel); for (let y = R4.F2 + 40; y < R4.KEEL + 40; y += 22) strokeP(ctx, P(p => { p.moveTo(R4.L, y); p.lineTo(R4.R, y); }), rgba('#1a0c06', 0.4), 2.5); ctx.restore();
  r4Paint(ctx, rrP(R4.L + 150, R4.KEEL + 22, R4.R - R4.L - 340, 14, 7), '#e0a850', '#946020', { d: 4, hi: '#fff0b0', hiW: 3, lw: 3 });
  // hull side cuts (left = stern, right = bow side), thick planked section with brass ribs
  for (const [x0, w] of [[R4.L - 34, 34], [R4.R, 34]]) {
    r4Paint(ctx, rrP(x0, R4.TOP - 6, w, R4.F2 + 30 - R4.TOP, 4), '#5a3420', '#3a2014', { d: 6, hi: '#9a6a44', hiW: 3, lw: 4 });
    for (let y = R4.TOP + 40; y < R4.F2; y += 110) r4Paint(ctx, rrP(x0 - 4, y, w + 8, 16, 4), '#e0a850', '#946020', { d: 3, hi: '#fff0b0', hiW: 2, lw: 2.5 });
  }
  // a stern propeller peeking in at the far left
  ctx.save(); ctx.translate(14, 820); r4Paint(ctx, ellP(0, 0, 16, 16), '#e0a850', '#946020', { d: 4, hi: '#fff0b0', hiW: 3, lw: 3 });
  for (const a of [-1.2, 0.9, 2.9]) { ctx.save(); ctx.rotate(a); r4Paint(ctx, P(p => { p.moveTo(0, -6); p.quadraticCurveTo(60, -20, 90, 0); p.quadraticCurveTo(60, 14, 0, 6); p.closePath(); }), '#b0b8bc', '#6a747a', { d: 5, hi: '#ffffff', hiW: 3, lw: 3 }); ctx.restore(); }
  ctx.restore();
}

// ---------------- the crew ----------------
const R4C = { skin: ['#f2c49a', '#c88466'], skin2: ['#c8875a', '#8a5236'], brass: ['#e8b456', '#9a6424', '#fff0b0'], copper: ['#d8804a', '#8a4024', '#ffc890'],
  teal: ['#3a8a86', '#215a5c'], leather: ['#8a5634', '#54321e'], denim: ['#4a78b0', '#2c4a78'], boot: ['#5a3a2a', '#33201a'], iron: ['#5e6a70', '#363e44', '#a8b4b8'] };
function r4P(ctx, path, C, o) { r4Paint(ctx, path, C[0], C[1], Object.assign({ hi: C[2] || mix(C[0], '#fff4d8', 0.55), hiW: 5, hiA: 0.55, d: 9 }, o || {})); }
// Finch: lanky sniper, leather flight cap with brass goggles, long teal coat, long rifle with a laser sight
function r4Finch(ctx, fx, fy, s) {
  ctx.save(); ctx.translate(fx, fy); ctx.scale(s, s);
  const C = R4C;
  // coat tails (behind)
  r4P(ctx, blobP([[-20, -120], [-42, -60], [-62, -16], [-30, -24], [-6, -40], [10, -70]]), C.teal, { d: 12 });
  // back leg + boot
  r4P(ctx, r4Limb([[-6, -66], [-22, -36], [-34, -6]], 12, 9, 10), ['#4a4048', '#2a2430']);
  r4P(ctx, blobP([[-50, 0], [-48, -18], [-26, -20], [-20, -4], [-18, 2]]), C.boot);
  // front leg + boot
  r4P(ctx, r4Limb([[8, -66], [32, -40], [34, -6]], 12, 9, 10.5), ['#4a4048', '#2a2430']);
  r4P(ctx, blobP([[20, 2], [22, -18], [42, -18], [58, -6], [60, 2]]), C.boot);
  // coat body
  r4P(ctx, blobP([[-22, -142], [20, -146], [30, -100], [28, -60], [14, -48], [-20, -52], [-30, -96]]), C.teal, { d: 12 });
  strokeP(ctx, P(p => { p.moveTo(10, -140); p.lineTo(4, -54); }), rgba('#1a3a3a', 0.6), 2.5);
  for (const y of [-124, -104, -84]) r4P(ctx, ellP(12, y, 3.6, 3.6), C.brass, { d: 2, lw: 2, hi: null });
  r4P(ctx, rrP(-26, -84, 56, 12, 4), C.leather, { d: 4, lw: 2.5 }); // belt
  r4P(ctx, rrP(-4, -86, 14, 16, 3), C.brass, { d: 3, lw: 2.5 });
  // back arm (trigger hand)
  r4P(ctx, r4Limb([[-8, -132], [-18, -106], [18, -100]], 10, 8, 9), C.teal);
  // the rifle: walnut stock, brass receiver, long blued barrel, brass scope, laser emitter under the muzzle
  ctx.save(); ctx.translate(-14, -118); ctx.rotate(0.131);
  r4P(ctx, P(p => { p.moveTo(-6, -8); p.lineTo(60, -6); p.lineTo(60, 8); p.lineTo(26, 10); p.quadraticCurveTo(10, 22, -8, 18); p.closePath(); }), ['#8a4e2a', '#4e2a16'], { d: 6, lw: 3 });
  r4P(ctx, rrP(56, -9, 52, 18, 4), C.brass, { d: 5, lw: 3 });
  r4P(ctx, rrP(104, -5, 112, 10, 3), ['#3e4a56', '#222a32', '#9ab0c0'], { d: 3, lw: 3 });
  r4P(ctx, rrP(196, -8, 22, 16, 3), C.brass, { d: 3, lw: 2.5 });
  r4P(ctx, rrP(64, -30, 70, 14, 7), C.brass, { d: 4, lw: 3 }); // scope
  r4P(ctx, rrP(126, -34, 12, 22, 4), C.brass, { d: 3, lw: 2.5 }); fillP(ctx, ellP(138, -23, 3, 6), '#9ff8ff');
  r4P(ctx, rrP(78, -18, 8, 12, 2), C.brass, { d: 2, lw: 2 }); r4P(ctx, rrP(112, -18, 8, 12, 2), C.brass, { d: 2, lw: 2 });
  r4P(ctx, rrP(170, 5, 34, 12, 3), C.iron, { d: 3, lw: 2.5 }); // laser emitter
  fillP(ctx, ellP(204, 11, 3.5, 5), '#e8ffff');
  ctx.restore();
  // head: tilted to the stock, one eye shut, cheek on the wood
  ctx.save(); ctx.translate(6, -166); ctx.rotate(0.12);
  r4P(ctx, P(p => { p.ellipse(0, 0, 30, 32, 0, 0, 7); }), C.skin, { d: 8, bounce: '#9ac8e0' });
  r4P(ctx, ellP(28, 4, 9, 8), C.skin, { d: 3, hi: null }); // nose
  fillP(ctx, ellP(12, 16, 3, 2), rgba('#c06a50', 0.5)); for (const [a, b] of [[-4, 6], [2, 10], [-8, 12]]) fillP(ctx, ellP(a, b, 1.6, 1.6), '#c88a6a');
  strokeP(ctx, P(p => { p.moveTo(8, -4); p.quadraticCurveTo(16, -1, 22, -5); }), R4INK, 3.4); // shut eye (squint)
  strokeP(ctx, P(p => { p.moveTo(6, -14); p.lineTo(22, -12); }), R4INK, 3);
  strokeP(ctx, P(p => { p.moveTo(10, 20); p.quadraticCurveTo(16, 22, 22, 18); }), R4INK, 2.5);
  // leather cap + ear flap + goggles pushed up
  r4P(ctx, P(p => { p.moveTo(-32, 4); p.quadraticCurveTo(-36, -36, 0, -38); p.quadraticCurveTo(30, -36, 32, -10); p.lineTo(-10, -12); p.lineTo(-14, 10); p.closePath(); }), C.leather, { d: 8 });
  r4P(ctx, blobP([[-28, -4], [-12, -6], [-10, 22], [-22, 30], [-30, 16]]), C.leather, { d: 5 });
  r4P(ctx, rrP(-24, -30, 56, 10, 5), ['#5a3a2a', '#33201a'], { d: 3, lw: 2.5, hi: null });
  for (const gx of [-4, 20]) { r4P(ctx, ellP(gx, -30, 12, 12), C.brass, { d: 4, lw: 3 }); r4P(ctx, ellP(gx, -30, 7.5, 7.5), ['#7ae8f0', '#2a8a9a', '#ffffff'], { d: 3, lw: 2 }); }
  ctx.restore();
  // front arm supporting the barrel
  r4P(ctx, r4Limb([[12, -134], [44, -116], [76, -104]], 10.5, 8, 9.5), C.teal);
  r4P(ctx, ellP(78, -103, 9, 8), C.skin, { d: 3 });
  r4P(ctx, ellP(18, -100, 8.5, 8), C.skin, { d: 3 });
  ctx.restore();
}
// Odette: mechanic with a big wrench-cannon on her shoulder, red head-wrap, blue overalls, crouched behind a barrel
function r4Odette(ctx, fx, fy, s) {
  ctx.save(); ctx.translate(fx, fy); ctx.scale(s, s);
  const C = R4C;
  // legs in a crouch
  r4P(ctx, r4Limb([[-10, -50], [-38, -40], [-30, -6]], 14, 11, 13), C.denim);
  r4P(ctx, blobP([[-48, 2], [-46, -18], [-22, -18], [-14, -2], [-12, 4]]), C.boot);
  r4P(ctx, r4Limb([[12, -52], [34, -60], [44, -8]], 14, 11, 13), C.denim);
  r4P(ctx, blobP([[28, 4], [30, -18], [52, -18], [66, -6], [68, 4]]), C.boot);
  // torso: white shirt under overalls bib
  r4P(ctx, blobP([[-26, -118], [24, -120], [32, -80], [26, -44], [-24, -42], [-32, -80]]), ['#f4ece0', '#b8b0a8'], { d: 10 });
  r4P(ctx, blobP([[-22, -100], [22, -100], [26, -44], [-22, -42]]), C.denim, { d: 10 });
  for (const sx of [-14, 14]) { strokeP(ctx, P(p => { p.moveTo(sx, -100); p.lineTo(sx * 1.4, -120); }), C.denim[1], 6); r4P(ctx, ellP(sx, -98, 4, 4), C.brass, { d: 2, lw: 2, hi: null }); }
  r4P(ctx, rrP(-10, -82, 20, 16, 3), ['#3e68a0', '#2a4878'], { d: 3, lw: 2 }); // bib pocket
  r4P(ctx, rrP(-4, -88, 3, 14, 1), ['#d03a2a', '#8a1a10'], { d: 1, lw: 1.5, hi: null }); // pencil
  // back arm resting on the cannon
  r4P(ctx, r4Limb([[-20, -110], [-30, -86], [-6, -84]], 10, 8.5, 9.5), C.skin);
  // head: round, freckled, determined grin; copper hair bun + red head-wrap; goggles round her neck
  ctx.save(); ctx.translate(2, -146);
  r4P(ctx, ellP(-24, -22, 13, 12), C.copper, { d: 4 }); // bun
  r4P(ctx, ellP(0, 0, 31, 30), C.skin, { d: 8, bounce: '#9ac8e0' });
  r4P(ctx, P(p => { p.moveTo(-32, -2); p.quadraticCurveTo(-30, -36, 2, -34); p.quadraticCurveTo(32, -32, 32, -6); p.quadraticCurveTo(10, -18, -32, -2); p.closePath(); }), ['#d83a34', '#8a1a20', '#ffa08a'], { d: 6 });
  for (const [dx, dy] of [[-16, -20], [0, -26], [16, -20], [-6, -12]]) fillP(ctx, ellP(dx, dy, 3, 2.4), '#fff0e0');
  r4P(ctx, polyP([[-30, -10], [-48, -18], [-40, 0]]), ['#d83a34', '#8a1a20'], { d: 3 }); // knot tail
  r4P(ctx, P(p => { p.moveTo(14, -24); p.quadraticCurveTo(28, -26, 30, -12); p.lineTo(20, -16); p.closePath(); }), C.copper, { d: 3 }); // fringe
  for (const ex of [6, 20]) { fillP(ctx, ellP(ex, 2, 4, 5.5), R4INK); fillP(ctx, ellP(ex + 1.4, 0, 1.4, 1.8), '#ffffff'); }
  strokeP(ctx, P(p => { p.moveTo(0, -10); p.lineTo(10, -8); p.moveTo(16, -8); p.lineTo(26, -10); }), R4INK, 3);
  strokeP(ctx, P(p => { p.moveTo(6, 16); p.quadraticCurveTo(16, 22, 26, 14); }), R4INK, 3);
  for (const [a, b] of [[0, 8], [26, 8], [4, 12], [22, 12]]) fillP(ctx, ellP(a, b, 1.5, 1.5), '#c87a5a');
  ctx.restore();
  for (const gx of [-10, 12]) { r4P(ctx, ellP(gx, -116, 9, 8), C.brass, { d: 3, lw: 2.5 }); fillP(ctx, ellP(gx, -116, 5, 4.5), '#7ae8f0'); }
  // the wrench-cannon: brass barrel through a giant wrench, gauge, open jaw at the front
  ctx.save(); ctx.translate(-30, -110); ctx.rotate(-0.08);
  r4P(ctx, rrP(-20, -12, 150, 26, 8), C.iron, { d: 6, lw: 3.5 });
  r4P(ctx, P(p => { p.moveTo(120, -30); p.lineTo(170, -34); p.lineTo(188, -20); p.lineTo(158, -14); p.lineTo(158, 18); p.lineTo(188, 24); p.lineTo(170, 38); p.lineTo(120, 34); p.closePath(); }), C.iron, { d: 6, lw: 3.5 });
  r4P(ctx, rrP(124, -10, 66, 22, 6), C.brass, { d: 5, lw: 3 }); fillP(ctx, ellP(190, 1, 6, 9), '#2a1810');
  r4P(ctx, rrP(92, -26, 8, 14, 2), C.brass, { d: 2, lw: 2 }); r4P(ctx, ellP(96, -30, 13, 13), C.brass, { d: 4, lw: 3 }); fillP(ctx, ellP(96, -30, 8.5, 8.5), '#f8f0dc'); strokeP(ctx, P(p => { p.moveTo(96, -30); p.lineTo(101, -36); }), '#c03020', 2.5);
  for (const k of [10, 40, 70]) r4P(ctx, rrP(k, -14, 8, 30, 2), C.copper, { d: 2, lw: 2 });
  ctx.restore();
  // front arm gripping the handle
  r4P(ctx, r4Limb([[16, -112], [34, -96], [52, -110]], 10.5, 8.5, 10), C.skin);
  r4P(ctx, ellP(54, -110, 10, 9), C.skin, { d: 3 });
  ctx.restore();
}
// Big Tuck: stout brawler, bald with a huge ginger moustache, striped shirt, braces, giant copper gauntlets
function r4Tuck(ctx, fx, fy, s) {
  ctx.save(); ctx.translate(fx, fy); ctx.scale(s, s);
  const C = R4C;
  r4P(ctx, r4Limb([[-18, -46], [-40, -30], [-34, -4]], 16, 12, 15), ['#5a4a3a', '#3a2c22']);
  r4P(ctx, blobP([[-54, 2], [-52, -18], [-28, -18], [-18, -2], [-16, 4]]), C.boot);
  r4P(ctx, r4Limb([[16, -48], [40, -50], [46, -6]], 16, 12, 15), ['#5a4a3a', '#3a2c22']);
  r4P(ctx, blobP([[30, 4], [32, -18], [56, -18], [70, -6], [72, 4]]), C.boot);
  // barrel chest with stripes
  const body = blobP([[-40, -120], [36, -124], [52, -80], [44, -40], [-44, -38], [-54, -80]]);
  r4P(ctx, body, ['#f2e6d4', '#b8aa98'], { d: 12 });
  ctx.save(); ctx.clip(body); for (let x = -60; x < 60; x += 18) fillP(ctx, rrP(x, -130, 8, 100, 2), rgba('#c8423a', 0.85)); ctx.restore();
  strokeP(ctx, body, R4INK, 3.5);
  for (const sx of [-22, 22]) strokeP(ctx, P(p => { p.moveTo(sx, -122); p.lineTo(sx * 0.9, -40); }), '#6a3a1e', 7);
  r4P(ctx, rrP(-44, -50, 90, 14, 5), C.leather, { d: 4, lw: 3 });
  // head
  ctx.save(); ctx.translate(4, -148);
  r4P(ctx, ellP(0, 0, 32, 30), C.skin2, { d: 8, bounce: '#9ac8e0' });
  fillP(ctx, ellP(-8, -16, 10, 5), rgba('#ffffff', 0.35)); // shiny scalp
  r4P(ctx, ellP(30, 2, 8, 9), C.skin2, { d: 3, hi: null }); // nose
  for (const ex of [10, 24]) { fillP(ctx, ellP(ex, -6, 3.6, 4.6), R4INK); fillP(ctx, ellP(ex + 1, -8, 1.2, 1.4), '#ffffff'); }
  strokeP(ctx, P(p => { p.moveTo(2, -16); p.lineTo(14, -12); p.moveTo(20, -12); p.lineTo(30, -16); }), R4INK, 3.6);
  // moustache: big ginger handlebar
  r4P(ctx, P(p => { p.moveTo(18, 8); p.quadraticCurveTo(0, 2, -14, 16); p.quadraticCurveTo(-6, 10, 2, 14); p.quadraticCurveTo(14, 18, 24, 12); p.quadraticCurveTo(36, 18, 46, 10); p.quadraticCurveTo(40, 20, 30, 18); p.closePath(); }), C.copper, { d: 3 });
  r4P(ctx, ellP(-28, 2, 7, 9), C.skin2, { d: 3 }); // ear
  ctx.restore();
  // gauntlets up, ready
  for (const [sx, sy, hx, hy] of [[-34, -110, 20, -96], [34, -112, 58, -100]]) {
    r4P(ctx, r4Limb([[sx, sy], [sx + (hx - sx) * 0.4 - 10, sy + 26], [hx, hy]], 13, 11, 12.5), C.skin2);
    r4P(ctx, rrP(hx - 20, hy - 22, 40, 40, 12), C.copper, { d: 7, lw: 3.5 });
    for (let k = 0; k < 3; k++) strokeP(ctx, P(p => { p.moveTo(hx + 8, hy - 16 + k * 11); p.lineTo(hx + 18, hy - 16 + k * 11); }), rgba(R4INK, 0.7), 2.5);
    r4Rivets(ctx, [[hx - 12, hy + 12], [hx - 12, hy - 14]], 2.4);
  }
  ctx.restore();
}


// ---------------- the salvage bots (our own designs) ----------------
// Boiler Bot: squat riveted boiler on piston legs, single red lens, smokestack, furnace grate, blunderbuss arm
function r4BoilerBot(ctx, fx, fy, s, r) {
  ctx.save(); ctx.translate(fx, fy); ctx.scale(s, s);
  const C = R4C, IR = ['#6a7268', '#3a423c', '#b8c4b0'];
  // smoke from the stack (behind), drifting up and away
  for (let k = 0; k < 7; k++) r4Paint(ctx, ellP(74 + k * 14 + Math.sin(k) * 5, -104 - k * 20, 9 + k * 3, 8 + k * 2.5), '#c8c0b8', '#8a8288', { d: 4, soft: 3, lw: 2.5, line: rgba(R4INK, 0.45), hi: '#ffffff', hiW: 3, bounce: null });
  // piston legs folded in a crouch
  for (const [hx, kx, fx2] of [[-26, -52, -36], [24, 50, 38]]) {
    r4P(ctx, r4Limb([[hx, -28], [kx, -16], [fx2, -6]], 10, 8, 9), IR);
    r4P(ctx, rrP(fx2 - 24, -10, 48, 12, 5), IR, { d: 4, lw: 3 });
    r4P(ctx, ellP(kx, -16, 8, 8), C.brass, { d: 3, lw: 2.5 });
  }
  // boiler body
  r4P(ctx, rrP(-52, -98, 104, 76, 22), IR, { d: 14, lw: 4 });
  for (const y of [-84, -40]) { r4P(ctx, rrP(-54, y - 5, 108, 10, 4), C.copper, { d: 3, lw: 2.5 }); r4Rivets(ctx, [[-40, y], [-20, y], [0, y], [20, y], [40, y]], 2.2); }
  // furnace grate glowing (faces the crew)
  fillP(ctx, rrP(-46, -74, 30, 26, 6), '#ff8a2a'); fillP(ctx, rrP(-42, -70, 22, 18, 4), '#ffe08a');
  for (let k = 0; k < 3; k++) strokeP(ctx, P(p => { p.moveTo(-44, -68 + k * 7); p.lineTo(-18, -68 + k * 7); }), R4INK, 2.5);
  strokeP(ctx, rrP(-46, -74, 30, 26, 6), R4INK, 3);
  // smokestack + low head dome + red lens
  r4P(ctx, P(p => { p.moveTo(46, -70); p.lineTo(64, -78); p.lineTo(70, -100); p.lineTo(82, -100); p.lineTo(78, -70); p.lineTo(50, -56); p.closePath(); }), IR, { d: 4, lw: 3 }); r4P(ctx, rrP(66, -106, 20, 9, 3), C.copper, { d: 2, lw: 2.5 });
  r4P(ctx, P(p => { p.moveTo(-40, -98); p.quadraticCurveTo(-40, -134, 0, -136); p.quadraticCurveTo(40, -134, 40, -98); p.closePath(); }), IR, { d: 10, lw: 4 });
  r4P(ctx, ellP(-22, -112, 14, 14), C.brass, { d: 4, lw: 3 });
  fillP(ctx, ellP(-22, -112, 9, 9), '#ff3a2a'); fillP(ctx, ellP(-24, -114, 3.6, 3.6), '#ffd0b0');
  r4Glow(ctx, -22, -112, 34, '#ff4a2a', 0.6);
  // blunderbuss held low behind the crate, pincer arm braced on it
  r4P(ctx, r4Limb([[-36, -74], [-60, -60], [-78, -72]], 9, 8, 8.5), IR);
  r4P(ctx, P(p => { p.moveTo(-78, -82); p.lineTo(-124, -88); p.lineTo(-132, -74); p.lineTo(-82, -66); p.closePath(); }), C.brass, { d: 4, lw: 3 });
  r4P(ctx, r4Limb([[36, -76], [58, -52], [44, -36]], 9, 8, 8.5), IR);
  ctx.restore();
}
// Gyro Sentry: floating sphere in brass gyro rings, red lens, small rotary gun, top propeller, thruster glow
function r4Gyro(ctx, cx, cy, s) {
  ctx.save(); ctx.translate(cx, cy); ctx.scale(s, s);
  const C = R4C;
  r4Glow(ctx, 0, 62, 50, '#ffb060', 0.7);
  fillP(ctx, polyP([[-10, 40], [10, 40], [4, 72], [-4, 72]]), rgba('#ffd890', 0.7));
  // back half of rings
  ctx.save(); ctx.lineWidth = 9; ctx.strokeStyle = C.brass[1]; ctx.beginPath(); ctx.ellipse(0, 0, 62, 18, -0.35, Math.PI, Math.PI * 2); ctx.stroke(); ctx.restore();
  // propeller
  r4P(ctx, rrP(-4, -60, 8, 22, 3), ['#5e6a70', '#363e44'], { d: 2, lw: 2.5 });
  r4P(ctx, ellP(0, -62, 46, 7), ['#b0b8bc', '#6a747a', '#ffffff'], { d: 2, lw: 2.5 });
  // body sphere
  r4P(ctx, ellP(0, 0, 40, 40), ['#4e5860', '#2a3036', '#a0aab0'], { d: 14, lw: 4 });
  r4P(ctx, P(p => { p.arc(0, 0, 40, 0.2, Math.PI - 0.2); p.closePath(); }), C.copper, { d: 6, lw: 3 });
  // lens facing left
  r4P(ctx, ellP(-18, -6, 16, 16), C.brass, { d: 4, lw: 3 }); fillP(ctx, ellP(-19, -6, 10, 10), '#ff3a2a'); fillP(ctx, ellP(-22, -9, 3.6, 3.6), '#ffd0b0');
  r4Glow(ctx, -19, -6, 34, '#ff4a2a', 0.55);
  // rotary gun
  r4P(ctx, rrP(-70, 24, 56, 16, 6), ['#5e6a70', '#363e44', '#c0ccd0'], { d: 3, lw: 3 });
  for (const y of [28, 36]) strokeP(ctx, P(p => { p.moveTo(-70, y); p.lineTo(-30, y); }), R4INK, 2);
  // front half of the gyro ring
  ctx.save(); ctx.lineWidth = 9; ctx.strokeStyle = C.brass[0]; ctx.beginPath(); ctx.ellipse(0, 0, 62, 18, -0.35, 0, Math.PI); ctx.stroke(); ctx.lineWidth = 2.5; ctx.strokeStyle = R4INK; ctx.beginPath(); ctx.ellipse(0, 0, 66, 22, -0.35, 0, Math.PI); ctx.stroke(); ctx.restore();
  ctx.restore();
}
// ---------------- tactical overlays ----------------
function r4Shield(ctx, x, y, kind, col, sz = 22) {
  const sh = P(p => { p.moveTo(x, y - sz); p.lineTo(x + sz * 0.85, y - sz * 0.62); p.quadraticCurveTo(x + sz * 0.8, y + sz * 0.6, x, y + sz); p.quadraticCurveTo(x - sz * 0.8, y + sz * 0.6, x - sz * 0.85, y - sz * 0.62); p.closePath(); });
  ctx.save(); ctx.shadowColor = 'rgba(0,0,0,0.5)'; ctx.shadowBlur = 8; fillP(ctx, sh, '#1a1410'); ctx.restore();
  ctx.save(); ctx.clip(sh); fillP(ctx, P(p => p.rect(x - sz, y - sz, kind === 'full' ? sz * 2 : sz, sz * 2)), col); ctx.globalAlpha = 0.35; fillP(ctx, P(p => p.rect(x - sz, y - sz, sz * 2, sz * 0.7)), '#ffffff'); ctx.restore();
  strokeP(ctx, sh, '#fff4dc', 3);
}
function r4Pip(ctx, x, y, on, col = '#5ff0ff', sz = 9) {
  const d = polyP([[x, y - sz], [x + sz, y], [x, y + sz], [x - sz, y]]);
  if (on) r4Glow(ctx, x, y, sz * 2.6, col, 0.6);
  fillP(ctx, d, on ? col : '#1a2228'); strokeP(ctx, d, on ? '#ffffff' : '#7a8a90', 2.2);
}
function r4Tag(ctx, x, y, txt, fill, ink = '#ffffff', size = 22, align = 'left') {
  ctx.save(); ctx.font = `900 ${size}px "Inter", sans-serif`; const w = ctx.measureText(txt).width + size * 1.1, h = size * 1.55; ctx.restore();
  const x0 = align === 'center' ? x - w / 2 : align === 'right' ? x - w : x;
  ctx.save(); ctx.shadowColor = 'rgba(0,0,0,0.45)'; ctx.shadowBlur = 8; ctx.shadowOffsetY = 3; fillP(ctx, rrP(x0, y - h / 2, w, h, h / 2), fill); ctx.restore();
  strokeP(ctx, rrP(x0, y - h / 2, w, h, h / 2), '#fff4dc', 2.5);
  htext(ctx, txt, x0 + w / 2, y + size * 0.36, { size, weight: 900, fill: ink, align: 'center', stroke: 'rgba(0,0,0,0.35)', lw: 3 });
  return [x0, w];
}
function r4Laser(ctx, pts) {
  ctx.save(); ctx.lineJoin = 'round'; ctx.lineCap = 'round'; ctx.globalCompositeOperation = 'lighter';
  const path = polyP(pts, false);
  ctx.filter = 'blur(8px)'; ctx.strokeStyle = 'rgba(70,230,255,0.75)'; ctx.lineWidth = 18; ctx.stroke(path);
  ctx.filter = 'blur(2px)'; ctx.strokeStyle = 'rgba(120,245,255,0.9)'; ctx.lineWidth = 7; ctx.stroke(path);
  ctx.filter = 'none'; ctx.strokeStyle = '#f0ffff'; ctx.lineWidth = 2.6; ctx.stroke(path);
  // travelling dashes to show direction
  ctx.setLineDash([4, 26]); ctx.lineDashOffset = 0; ctx.strokeStyle = '#ffffff'; ctx.lineWidth = 6; ctx.stroke(path);
  ctx.restore();
}


// ---------------- light + life ----------------
function r4Lamp(ctx, x, y0, y) {
  strokeP(ctx, P(p => { p.moveTo(x, y0); p.lineTo(x, y - 22); }), R4INK, 3);
  for (let k = y0 + 6; k < y - 24; k += 10) strokeP(ctx, ellP(x, k, 2.5, 4.5), '#8a6a3a', 2);
  r4Paint(ctx, rrP(x - 14, y - 26, 28, 8, 3), R4C.brass[0], R4C.brass[1], { d: 3, hi: '#fff0b0', hiW: 2, lw: 2.5 });
  fillP(ctx, ellP(x, y, 13, 16), '#ffe8a0'); fillP(ctx, ellP(x, y + 2, 6, 9), '#fffbe8');
  strokeP(ctx, ellP(x, y, 13, 16), R4INK, 2.5); for (const dx of [-7, 0, 7]) strokeP(ctx, P(p => { p.moveTo(x + dx, y - 16); p.lineTo(x + dx * 1.2, y + 16); }), rgba('#8a5a20', 0.8), 2);
  r4Paint(ctx, rrP(x - 12, y + 14, 24, 8, 3), R4C.brass[0], R4C.brass[1], { d: 3, hi: '#fff0b0', hiW: 2, lw: 2.5 });
}
function r4Lighting(ctx, r) {
  // interior shade: darker toward the corners of each deck (multiply), then warm lamp pools (screen)
  ctx.save(); ctx.globalCompositeOperation = 'multiply';
  for (const [y0, y1] of [[R4.C1, R4.F1], [R4.C2, R4.F2]]) {
    const g = ctx.createLinearGradient(0, y0, 0, y1); g.addColorStop(0, '#7a6a78'); g.addColorStop(0.35, '#c8b4a8'); g.addColorStop(1, '#a89088');
    ctx.fillStyle = g; ctx.fillRect(R4.L, y0, R4.R - R4.L, y1 - y0);
  }
  ctx.restore();
  for (const [x, y, rad, a] of [[650, 300, 360, 0.5], [1120, 300, 330, 0.45], [520, 712, 300, 0.5], [1180, 712, 260, 0.4]]) r4Glow(ctx, x, y, rad, '#ffb860', a, 'screen');
  r4Glow(ctx, 220, 870, 220, '#ff9a3a', 0.55, 'screen'); // the galley stove
  r4Glow(ctx, 1550, 800, 300, '#ffd6b0', 0.4, 'screen'); // sunset through the breach
  r4Glow(ctx, 300, 330, 180, '#ffd0a0', 0.35, 'screen'); // porthole
  for (const [x, y0, y] of [[650, R4.C1, 300], [1120, R4.C1, 300], [520, R4.C2, 712], [1180, R4.C2, 712]]) r4Lamp(ctx, x, y0, y);
  // dust motes in the lamp light
  for (let i = 0; i < 60; i++) { const x = 300 + r() * 1300, y = 250 + r() * 650; ctx.globalAlpha = 0.25 + r() * 0.4; fillP(ctx, ellP(x, y, 1.4 + r() * 1.6, 1.4 + r() * 1.6), '#fff0c8'); }
  ctx.globalAlpha = 1;
  // a severed cable sparking from the ceiling (derelict)
  strokeP(ctx, P(p => { p.moveTo(1470, R4.C2); p.bezierCurveTo(1460, 720, 1420, 730, 1412, 770); }), R4INK, 7); strokeP(ctx, P(p => { p.moveTo(1470, R4.C2); p.bezierCurveTo(1460, 720, 1420, 730, 1412, 770); }), '#3a3e44', 4);
  r4Glow(ctx, 1410, 774, 40, '#fff2a0', 0.9);
  ctx.save(); ctx.strokeStyle = '#fff6c0'; ctx.lineWidth = 2.5; ctx.lineCap = 'round'; for (let k = 0; k < 7; k++) { const a = 0.6 + r() * 2.2, l = 12 + r() * 22; ctx.beginPath(); ctx.moveTo(1410, 774); ctx.lineTo(1410 + Math.cos(a) * l, 774 + Math.sin(a) * l); ctx.stroke(); } ctx.restore();
  // cobweb in the upper-left corner of the hold
  ctx.save(); ctx.globalAlpha = 0.45; ctx.strokeStyle = '#f0e6d8'; ctx.lineWidth = 1.5; for (let k = 0; k < 5; k++) { ctx.beginPath(); ctx.moveTo(718, R4.C1 + 2); ctx.lineTo(718 + Math.cos(k * 0.38) * 90, R4.C1 + 2 + Math.sin(k * 0.38) * 90); ctx.stroke(); } for (let rr = 20; rr < 90; rr += 18) { ctx.beginPath(); ctx.arc(718, R4.C1 + 2, rr, 0.02, 1.52); ctx.stroke(); } ctx.restore();
  // scattered gears and bolts on the floors
  for (const [gx, gy, gr] of [[700, 632, 10], [1270, 928, 12], [480, 928, 8], [1620, 632, 9]]) { ctx.save(); ctx.translate(gx, gy); r4Paint(ctx, polyP(star(0, 0, gr, gr * 0.72, 8)), R4C.brass[0], R4C.brass[1], { d: 3, hi: '#fff0b0', hiW: 2, lw: 2 }); fillP(ctx, ellP(0, 0, gr * 0.3, gr * 0.3), R4INK); ctx.restore(); }
}


// ---------------- world overlays: move range, cover, AP, HP, the shot markers ----------------
function r4MiniBar(ctx, x, y, w, hp, max, col) {
  fillP(ctx, rrP(x - 2, y - 2, w + 4, 14, 5), '#1a1410');
  for (let k = 0; k < max; k++) { const sx = x + k * (w / max); fillP(ctx, rrP(sx + 1, y + 1, w / max - 2, 8, 2), k < hp ? col : '#3a3430'); }
  strokeP(ctx, rrP(x - 2, y - 2, w + 4, 14, 5), '#fff4dc', 2);
}
function r4Overlays(ctx, r, shot) {
  const { em, B, E } = shot;
  // blue move range on the bridge, down the stairs and onto the hold floor
  const tiles = [];
  for (let x = 80; x < 556; x += 56) tiles.push([x, R4.BRIDGE, 52]);
  for (let x = 712; x < 820; x += 56) tiles.push([x, R4.F1, 52]);
  for (const [x, y, w] of tiles) {
    ctx.save(); const g = ctx.createLinearGradient(0, y - 60, 0, y); g.addColorStop(0, 'rgba(80,170,255,0)'); g.addColorStop(1, 'rgba(80,170,255,0.32)'); ctx.fillStyle = g; ctx.fillRect(x, y - 60, w, 60); ctx.restore();
    fillP(ctx, rrP(x, y - 6, w, 10, 3), 'rgba(90,180,255,0.85)'); strokeP(ctx, rrP(x, y - 6, w, 10, 3), '#d8f0ff', 2);
  }
  // stair path dots
  for (let k = 0; k < 6; k++) { const sx = R4.BRX + 20 + k * 24, sy = R4.BRIDGE - 6 + k * 29; fillP(ctx, ellP(sx, sy, 5, 5), 'rgba(150,210,255,0.95)'); }
  // AP pips + HP over the active unit (Finch)
  r4MiniBar(ctx, 340, 240, 84, 5, 6, '#7ad070');
  for (let k = 0; k < 3; k++) r4Pip(ctx, 444 + k * 22, 246, k < 2, '#5ff0ff', 8);
  // HP bars over the others
  r4MiniBar(ctx, 728, 444, 84, 7, 8, '#7ad070'); r4MiniBar(ctx, 792, 736, 70, 4, 6, '#e8c040');
  r4MiniBar(ctx, 1478, 470, 84, 4, 5, '#e84a3a'); r4MiniBar(ctx, 1458, 690, 84, 3, 4, '#e84a3a');
  // cover icons: half for the crew, full for the hidden bot (bypassed by the bounce: cracked)
  r4Shield(ctx, 888, 528, 'half', '#5ab0ff'); r4Shield(ctx, 929, 892, 'half', '#5ab0ff');
  r4Shield(ctx, 1306, 528, 'full', '#e86a4a');
  strokeP(ctx, P(p => { p.moveTo(1298, 508); p.lineTo(1310, 524); p.lineTo(1302, 534); p.lineTo(1314, 550); }), '#fff4dc', 3);
  // bounce point: sparks + impact ring + label
  r4Glow(ctx, B[0], B[1], 70, '#9ff8ff', 0.9);
  ctx.save(); ctx.strokeStyle = '#e8ffff'; ctx.lineWidth = 3; ctx.lineCap = 'round';
  for (let k = 0; k < 9; k++) { const a = Math.PI * 0.55 + k / 8 * Math.PI * 0.9, l = 18 + r() * 22; ctx.beginPath(); ctx.moveTo(B[0] - 6 + Math.cos(a) * 8, B[1] + Math.sin(a) * 8); ctx.lineTo(B[0] - 6 + Math.cos(a) * l, B[1] + Math.sin(a) * l); ctx.stroke(); }
  ctx.restore();
  strokeP(ctx, ellP(B[0], B[1], 9, 22), '#ffffff', 3);
  r4Tag(ctx, B[0] + 50, B[1] - 70, 'RICOCHET x1', '#1e6a8a', '#e8ffff', 19, 'center');
  strokeP(ctx, P(p => { p.moveTo(B[0] + 30, B[1] - 52); p.lineTo(B[0] + 6, B[1] - 10); }), '#e8ffff', 2.5);
  // target reticle on the bot's head + HEADSHOT chance marker
  ctx.save(); ctx.translate(E[0], E[1]);
  ctx.strokeStyle = '#ff5a3a'; ctx.lineWidth = 4; ctx.beginPath(); ctx.arc(0, 0, 30, 0, 7); ctx.stroke();
  ctx.strokeStyle = '#fff4dc'; ctx.lineWidth = 2; ctx.beginPath(); ctx.arc(0, 0, 36, 0, 7); ctx.stroke();
  for (let k = 0; k < 4; k++) { const a = k * Math.PI / 2; ctx.strokeStyle = '#ff5a3a'; ctx.lineWidth = 4; ctx.beginPath(); ctx.moveTo(Math.cos(a) * 22, Math.sin(a) * 22); ctx.lineTo(Math.cos(a) * 44, Math.sin(a) * 44); ctx.stroke(); }
  fillP(ctx, ellP(0, 0, 4, 4), '#ffffff');
  ctx.restore();
  const [tx] = r4Tag(ctx, E[0] - 10, E[1] - 128, 'HEADSHOT  78%', '#c8322a', '#ffffff', 24, 'center');
  htext(ctx, 'DMG 9-12  ·  CRIT x2', E[0] - 10, E[1] - 88, { size: 17, weight: 800, fill: '#ffe8c8', align: 'center', stroke: '#2a1810', lw: 5 });
  // a skull pip on the marker
  ctx.save(); ctx.translate(tx - 14, E[1] - 128); fillP(ctx, ellP(0, -2, 14, 13), '#fff4dc'); fillP(ctx, rrP(-8, 6, 16, 9, 2), '#fff4dc'); fillP(ctx, ellP(-5, -2, 4, 4.5), '#c8322a'); fillP(ctx, ellP(5, -2, 4, 4.5), '#c8322a'); strokeP(ctx, ellP(0, -2, 14, 13), '#2a1810', 2.5); ctx.restore();
  // Gyro Sentry overwatch: dashed red sight toward Odette
  ctx.save(); ctx.setLineDash([10, 10]); ctx.strokeStyle = 'rgba(255,80,60,0.75)'; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(1428, 818); ctx.lineTo(990, 830); ctx.stroke(); ctx.restore();
  r4Tag(ctx, 1240, 848, 'OVERWATCH', '#8a2a24', '#ffe0d8', 15, 'center');
}


// ---------------- HUD (brass + dark leather, matches the ship) ----------------
function r4Panel(ctx, x, y, w, h, rr = 12) {
  ctx.save(); ctx.shadowColor = 'rgba(20,8,0,0.5)'; ctx.shadowBlur = 14; ctx.shadowOffsetY = 5;
  const g = ctx.createLinearGradient(0, y, 0, y + h); g.addColorStop(0, '#4a2e22'); g.addColorStop(1, '#2a1812'); ctx.fillStyle = g; ctx.fill(rrP(x, y, w, h, rr)); ctx.restore();
  strokeP(ctx, rrP(x + 5, y + 5, w - 10, h - 10, rr - 4), rgba('#f0c878', 0.35), 1.5);
  strokeP(ctx, rrP(x, y, w, h, rr), R4INK, 7); strokeP(ctx, rrP(x, y, w, h, rr), '#d8a050', 3.5);
  r4Rivets(ctx, [[x + 12, y + 12], [x + w - 12, y + 12], [x + 12, y + h - 12], [x + w - 12, y + h - 12]], 3.2);
}
function r4Gear(ctx, x, y, rad, col = R4C.brass) {
  r4Paint(ctx, polyP(star(x, y, rad, rad * 0.78, 10)), col[0], col[1], { d: rad * 0.2, hi: '#fff0b0', hiW: 3, lw: 3 });
  r4Paint(ctx, ellP(x, y, rad * 0.55, rad * 0.55), col[0], col[1], { d: 3, hi: null, lw: 2.5 }); fillP(ctx, ellP(x, y, rad * 0.22, rad * 0.22), R4INK);
}
function r4Hud(ctx, r) {
  const M = 32, T = (t, x, y, o) => htext(ctx, t, x, y, Object.assign({ stroke: '#1a0c06', lw: 6, fill: '#fff4dc' }, o));
  // ---- turn banner (top centre) ----
  const bx = W / 2, by = 72;
  for (const sd of [-1, 1]) r4Paint(ctx, polyP([[bx + sd * 250, by - 26], [bx + sd * 330, by - 26], [bx + sd * 306, by + 2], [bx + sd * 330, by + 30], [bx + sd * 250, by + 30]]), '#a8302a', '#6a1a18', { d: 6, hi: '#ff9a7a', hiW: 3, lw: 4 });
  const ban = P(p => { p.moveTo(bx - 270, by - 40); p.lineTo(bx + 270, by - 40); p.quadraticCurveTo(bx + 284, by, bx + 270, by + 40); p.lineTo(bx - 270, by + 40); p.quadraticCurveTo(bx - 284, by, bx - 270, by - 40); p.closePath(); });
  ctx.save(); ctx.shadowColor = 'rgba(20,8,0,0.5)'; ctx.shadowBlur = 16; ctx.shadowOffsetY = 6; fillP(ctx, ban, '#d8463a'); ctx.restore();
  r4Paint(ctx, ban, '#d8463a', '#8a2420', { d: 10, hi: '#ffb08a', hiW: 5, lw: 5 });
  strokeP(ctx, P(p => { p.moveTo(bx - 250, by - 30); p.lineTo(bx + 250, by - 30); p.moveTo(bx - 250, by + 30); p.lineTo(bx + 250, by + 30); }), rgba('#ffd890', 0.7), 2.5);
  r4Gear(ctx, bx - 268, by, 34); r4Gear(ctx, bx + 268, by, 34);
  T('YOUR TURN', bx, by + 18, { size: 50, weight: 900, align: 'center', lw: 9, fill: '#fff6e0' });
  r4Paint(ctx, rrP(bx - 80, by + 44, 160, 30, 15), '#3a2418', '#22140c', { d: 4, hi: null, lw: 3, line: '#d8a050' });
  T('ROUND 3', bx, by + 66, { size: 19, weight: 900, align: 'center', lw: 4, fill: '#ffd890' });
  // ---- mission goal (top left) ----
  r4Panel(ctx, M, M, 420, 150, 14);
  T('MISSION', M + 22, M + 36, { size: 16, weight: 900, fill: '#ffb060', lw: 4 });
  T('Salvage the Starling', M + 22, M + 66, { size: 25, weight: 900, lw: 5 });
  const goals = [['Crack the captain\'s vault', '0 / 1', false], ['Grab the loot bags', '7 / 12', false], ['Keep the crew standing', '3 / 3', true]];
  goals.forEach(([g, n, ok], k) => {
    const gy = M + 92 + k * 24;
    r4Paint(ctx, rrP(M + 22, gy - 13, 16, 16, 3), ok ? '#7ad070' : '#4a3a30', ok ? '#3a8a40' : '#2a1e18', { d: 2, hi: null, lw: 2, line: '#f0c878' });
    if (ok) strokeP(ctx, P(p => { p.moveTo(M + 25, gy - 5); p.lineTo(M + 30, gy); p.lineTo(M + 37, gy - 11); }), '#ffffff', 2.5);
    T(g, M + 48, gy + 1, { size: 17, weight: 700, lw: 4, fill: '#f0e2c8' }); T(n, M + 398, gy + 1, { size: 17, weight: 900, lw: 4, fill: ok ? '#9ae890' : '#ffd890', align: 'right' });
  });
  // ---- loot bags + reinforcements (top right) ----
  r4Panel(ctx, W - M - 290, M, 290, 96, 14);
  const lx = W - M - 240, ly = M + 54;
  r4Paint(ctx, P(p => { p.moveTo(lx - 16, ly - 18); p.quadraticCurveTo(lx, ly - 30, lx + 16, ly - 18); p.lineTo(lx + 8, ly - 12); p.quadraticCurveTo(lx + 34, ly + 4, lx + 26, ly + 24); p.quadraticCurveTo(lx, ly + 34, lx - 26, ly + 24); p.quadraticCurveTo(lx - 34, ly + 4, lx - 8, ly - 12); p.closePath(); }), '#c8a060', '#7a5a30', { d: 8, hi: '#fff0c0', hiW: 4, lw: 3.5 });
  strokeP(ctx, P(p => { p.moveTo(lx - 10, ly - 12); p.lineTo(lx + 10, ly - 12); }), '#c8322a', 4);
  T('$', lx, ly + 16, { size: 22, weight: 900, align: 'center', fill: '#5a3a18', stroke: null });
  T('x 7', lx + 40, ly + 14, { size: 38, weight: 900, lw: 7, fill: '#ffd890' });
  T('LOOT', lx + 40, ly - 22, { size: 14, weight: 900, lw: 4, fill: '#ffb060' });
  r4Paint(ctx, rrP(W - M - 110, M + 22, 90, 54, 10), '#5a2a22', '#3a1814', { d: 4, hi: null, lw: 2.5, line: '#e86a4a' });
  T('2', W - M - 65, M + 60, { size: 30, weight: 900, align: 'center', lw: 6, fill: '#ff8a6a' });
  T('BOTS IN', W - M - 65, M + 36, { size: 11, weight: 900, align: 'center', lw: 3, fill: '#ffd0c0' });
  T('TURNS', W - M - 65, M + 74, { size: 11, weight: 900, align: 'center', lw: 3, fill: '#ffd0c0' });
  // ---- crew cards (bottom left) ----
  const crew = [['FINCH', 'Sniper', 5, 6, 2, true, '#3a8a86'], ['ODETTE', 'Mechanic', 4, 6, 3, false, '#4a78b0'], ['BIG TUCK', 'Brawler', 7, 8, 3, false, '#c8423a']];
  crew.forEach(([nm, role, hp, mx, ap, act, col], k) => {
    const cx = M + k * 222, cy = H - M - 108, cw = 210, ch = 108;
    r4Panel(ctx, cx, cy, cw, ch, 14);
    if (act) { strokeP(ctx, rrP(cx - 6, cy - 6, cw + 12, ch + 12, 18), '#5ff0ff', 4); r4Glow(ctx, cx + cw / 2, cy - 4, 90, '#5ff0ff', 0.35); T('ACTIVE', cx + cw / 2, cy - 12, { size: 15, weight: 900, align: 'center', lw: 4, fill: '#9ff8ff' }); }
    // portrait medallion with the character's face drawn small
    const px = cx + 50, py = cy + 54;
    fillP(ctx, ellP(px, py, 36, 36), col);
    ctx.save(); ctx.clip(ellP(px, py, 34, 34));
    const pg = ctx.createRadialGradient(px - 10, py - 14, 2, px, py, 40); pg.addColorStop(0, mix(col, '#ffffff', 0.45)); pg.addColorStop(1, col); ctx.fillStyle = pg; ctx.fillRect(px - 40, py - 40, 80, 80);
    if (k === 0) r4Finch(ctx, px - 8, py + 176, 0.95); if (k === 1) r4Odette(ctx, px - 2, py + 152, 0.95); if (k === 2) r4Tuck(ctx, px - 4, py + 150, 0.92);
    ctx.restore();
    strokeP(ctx, ellP(px, py, 36, 36), R4INK, 6); strokeP(ctx, ellP(px, py, 36, 36), '#e0a850', 3);
    T(nm, cx + 96, cy + 34, { size: 19, weight: 900, lw: 5 });
    T(role, cx + 96, cy + 52, { size: 13, weight: 700, lw: 3, fill: '#d8c8b0' });
    // HP pips + AP pips
    for (let j = 0; j < mx; j++) { const hx = cx + 96 + j * (100 / mx); fillP(ctx, rrP(hx, cy + 62, 100 / mx - 3, 12, 3), j < hp ? (hp / mx < 0.5 ? '#e8c040' : '#7ad070') : '#3a2a22'); strokeP(ctx, rrP(hx, cy + 62, 100 / mx - 3, 12, 3), R4INK, 2); }
    for (let j = 0; j < 3; j++) r4Pip(ctx, cx + 104 + j * 22, cy + 90, j < ap, '#5ff0ff', 7);
    T('AP', cx + 172, cy + 96, { size: 13, weight: 900, lw: 3, fill: '#9ff8ff' });
  });
  // ---- weapon + ammo (bottom right) ----
  const wx = W - M - 420, wy = H - M - 108;
  r4Panel(ctx, wx, wy, 420, 108, 14);
  ctx.save(); ctx.translate(wx + 26, wy + 40); ctx.scale(0.62, 0.62);
  r4Paint(ctx, P(p => { p.moveTo(0, 0); p.lineTo(70, 2); p.lineTo(70, 16); p.lineTo(34, 18); p.quadraticCurveTo(14, 32, -4, 26); p.closePath(); }), '#8a4e2a', '#4e2a16', { d: 5, hi: '#d09060', hiW: 3, lw: 3 });
  r4Paint(ctx, rrP(66, -2, 52, 18, 4), R4C.brass[0], R4C.brass[1], { d: 4, hi: '#fff0b0', hiW: 2, lw: 3 }); r4Paint(ctx, rrP(114, 2, 150, 10, 3), '#3e4a56', '#222a32', { d: 3, hi: '#9ab0c0', hiW: 2, lw: 3 });
  r4Paint(ctx, rrP(74, -22, 70, 14, 7), R4C.brass[0], R4C.brass[1], { d: 3, hi: '#fff0b0', hiW: 2, lw: 3 });
  ctx.restore();
  T('LONGNECK RIFLE', wx + 24, wy + 82, { size: 16, weight: 900, lw: 4, fill: '#ffd890' });
  T('MANUAL AIM', wx + 24, wy + 100, { size: 12, weight: 800, lw: 3, fill: '#9ff8ff' });
  // ammo: 3 of 5 rounds
  for (let j = 0; j < 5; j++) { const ax = wx + 226 + j * 22, ay = wy + 22; const full = j < 3; r4Paint(ctx, P(p => { p.moveTo(ax, ay + 10); p.quadraticCurveTo(ax + 7, ay - 6, ax + 14, ay + 10); p.lineTo(ax + 14, ay + 44); p.lineTo(ax, ay + 44); p.closePath(); }), full ? '#e8b456' : '#3a2a22', full ? '#9a6424' : '#22160e', { d: 3, hi: full ? '#fff0b0' : null, hiW: 2, lw: 2.5 }); }
  T('3', wx + 352, wy + 60, { size: 40, weight: 900, lw: 7, fill: '#ffffff' }); T('/5', wx + 377, wy + 60, { size: 22, weight: 900, lw: 5, fill: '#d8c8b0' });
  // buttons
  for (const [t, bx2, col] of [['FIRE', wx + 226, '#c8322a'], ['END TURN', wx + 312, '#4a3a30']]) {
    r4Paint(ctx, rrP(bx2, wy + 72, t === 'FIRE' ? 76 : 92, 26, 8), col, mix(col, '#000000', 0.4), { d: 4, hi: mix(col, '#ffffff', 0.4), hiW: 2, lw: 2.5, line: '#f0c878' });
    T(t, bx2 + (t === 'FIRE' ? 38 : 46), wy + 91, { size: 14, weight: 900, align: 'center', lw: 3 });
  }
}


function r4Shadow(ctx, x, y, rx, a = 0.45) { ctx.save(); ctx.translate(x, y); ctx.scale(1, 0.22); const g = ctx.createRadialGradient(0, 0, 0, 0, 0, rx); g.addColorStop(0, `rgba(20,8,2,${a})`); g.addColorStop(1, 'rgba(20,8,2,0)'); ctx.fillStyle = g; ctx.fillRect(-rx, -rx, rx * 2, rx * 2); ctx.restore(); }
// draw a character with a selection glow (active unit) and a rim light, via an offscreen silhouette
function r4WithRim(ctx, fn, rimCol, glowCol) {
  const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d'); fn(x);
  const tint = (col) => { const t = document.createElement('canvas'); t.width = W; t.height = H; const tx = t.getContext('2d'); tx.drawImage(c, 0, 0); tx.globalCompositeOperation = 'source-in'; tx.fillStyle = col; tx.fillRect(0, 0, W, H); return t; };
  if (glowCol) { const g = tint(glowCol); ctx.save(); ctx.filter = 'blur(6px)'; for (let k = 0; k < 3; k++) ctx.drawImage(g, 0, 0); ctx.restore(); }
  ctx.drawImage(c, 0, 0);
  if (rimCol) { const rc = tint(rimCol); const rx = rc.getContext('2d'); rx.globalCompositeOperation = 'destination-out'; rx.drawImage(c, 4, 4); ctx.save(); ctx.globalAlpha = 0.75; ctx.drawImage(rc, 0, 0); ctx.restore(); }
}
// soft cloud wisps drifting in front of the keel (nearest depth plane)
function r4FrontClouds(ctx, r) {
  r4Layer(ctx, x => {
    for (const [cx, cy, w] of [[820, 1080, 300], [1180, 1070, 260], [1460, 1090, 220], [600, 1095, 200]]) for (let k = 0; k < 7; k++) { x.fillStyle = k % 2 ? '#ffe6d0' : '#f6cfc0'; x.beginPath(); x.arc(cx - w / 2 + k * w / 6, cy - Math.sin(k / 6 * Math.PI) * 40, 34 + r() * 26, 0, 7); x.fill(); }
  }, 5, 0.9);
}

GENRES['04'] = {
  draw(ctx) {
    const r = RNG(40404);
    r4Sky(ctx, r); r4Balloon(ctx, r); r4TopDeck(ctx); r4Interior(ctx, r); r4Structure(ctx, r); r4Section(ctx, r);
    r4Lighting(ctx, r);
    for (const [x, y, rx] of [[400, R4.BRIDGE, 80], [776, R4.F1, 80], [888, R4.F1, 70], [832, R4.F2, 80], [929, R4.F2, 50], [1520, R4.F1, 90], [1392, R4.F1, 80]]) r4Shadow(ctx, x, y + 2, rx);
    r4Shadow(ctx, 1500, R4.F2, 70, 0.3); // the sentry's faint shadow below it
    r4WithRim(ctx, x => r4Finch(x, 400, R4.BRIDGE, 1), '#ffe2a8', '#5ff0ff');
    r4WithRim(ctx, x => r4Tuck(x, 770, R4.F1, 0.95), '#ffd8a0'); r4Crate(ctx, 836, 566, 104, 74, null);
    r4WithRim(ctx, x => r4Odette(x, 830, R4.F2, 1), '#ffd8a0'); r4Barrel(ctx, 896, 846, 66, 90);
    r4BoilerBot(ctx, 1520, R4.F1, 1.05, r);
    r4Crate(ctx, 1330, 566, 124, 74, null); r4Crate(ctx, 1338, 494, 108, 72, 'FRAGILE');
    r4Gyro(ctx, 1500, 786, 1);
    // ---- the shot: laser sight from Finch's emitter, one bounce off the steel bulkhead, into the bot's head ----
    const FS = 1, FX = 400, FY = R4.BRIDGE;
    const em = (() => { const a = 0.131, lx = 204, ly = 11; return [FX + FS * (-14 + lx * Math.cos(a) - ly * Math.sin(a)), FY + FS * (-118 + lx * Math.sin(a) + ly * Math.cos(a))]; })();
    const E = [1532, 532]; const Em = [2 * R4.WALL - E[0], E[1]];
    const tB = (R4.WALL - em[0]) / (Em[0] - em[0]), B = [R4.WALL, em[1] + (Em[1] - em[1]) * tB];
    r4Laser(ctx, [em, B, E]);
    r4Overlays(ctx, r, { em, B, E });
    r4FrontClouds(ctx, r);
    r4Hud(ctx, r);
    r4Denoise(ctx, 6);
  },
};
