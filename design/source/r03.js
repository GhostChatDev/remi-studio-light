// r03 Painted combo action RPG — hand-painted HD: misty forest road below a hill village, warm light shafts,
// soft painterly haze; crisp saturated characters with soft cel edges, thin coloured lines and painted highlights.
// Our own cast: Tamsin (young swordswoman, long crimson scarf) and Pim (a glowing sprout spirit), vs bramble imps,
// a mossback boar and a mask-bandit of the Hollow Road.

// ---------------- painter helpers (local to this file) ----------------
const R3L = [-0.72, -0.69];
let R3STEP = 8; // key light comes from the upper left
function r3Layer(ctx, fn, blur = 0, alpha = 1, mode = 'source-over') {
  const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d');
  fn(x);
  ctx.save(); if (blur) ctx.filter = `blur(${blur}px)`; ctx.globalAlpha = alpha; ctx.globalCompositeOperation = mode;
  ctx.drawImage(c, 0, 0); ctx.restore();
}
function r3Shift(path, sx, sy) { const p = new Path2D(); p.addPath(path); p.addPath(path, new DOMMatrix().translate(sx, sy)); return p; }
// soft-cel painted shape: base + soft shadow away from the light + warm light-side highlight + cool bounce + thin coloured line
function r3Paint(ctx, path, base, shade, o = {}) {
  const { d = 10, soft = 2.5, hi = null, hiW = 7, hiA = 0.75, bounce = null, bW = 5, bA = 0.55, line = null, lw = 2.2, L = R3L } = o;
  ctx.save();
  ctx.fillStyle = base; ctx.fill(path);
  ctx.save(); ctx.clip(path); ctx.filter = `blur(${soft}px)`;
  // shadow = the part of the shape that the shape shifted toward the light does not cover
  ctx.fillStyle = shade; ctx.fill(r3Shift(path, L[0] * d, L[1] * d), 'evenodd');
  if (hi) { ctx.globalAlpha = hiA; ctx.fillStyle = hi; ctx.fill(r3Shift(path, -L[0] * hiW, -L[1] * hiW), 'evenodd'); }
  if (bounce) { ctx.globalAlpha = bA; ctx.fillStyle = bounce; ctx.fill(r3Shift(path, L[0] * bW, L[1] * bW), 'evenodd'); }
  ctx.restore();
  if (line) { ctx.lineJoin = 'round'; ctx.lineCap = 'round'; ctx.lineWidth = lw; ctx.strokeStyle = line; ctx.stroke(path); }
  ctx.restore();
}
function r3Glow(ctx, x, y, rad, col, a = 1, mode = 'lighter') {
  ctx.save(); ctx.globalCompositeOperation = mode; const g = ctx.createRadialGradient(x, y, 0, x, y, rad);
  g.addColorStop(0, rgba(col, a)); g.addColorStop(0.35, rgba(col, a * 0.45)); g.addColorStop(1, rgba(col, 0));
  ctx.fillStyle = g; ctx.fillRect(x - rad, y - rad, rad * 2, rad * 2); ctx.restore();
}
// a painted dab (brush mark)
function r3Dab(ctx, x, y, rx, ry, rot, col, a) { ctx.globalAlpha = a; ctx.fillStyle = col; ctx.beginPath(); ctx.ellipse(x, y, rx, ry, rot, 0, 7); ctx.fill(); }
function r3Ridge(r, y0, amp, f1, f2) { const p1 = r() * 9, p2 = r() * 9, p3 = r() * 9; return x => y0 + Math.sin(x * f1 + p1) * amp + Math.sin(x * f2 + p2) * amp * 0.45 + Math.sin(x * f2 * 2.7 + p3) * amp * 0.12; }
function r3Stroke(ctx, pts, col, lw, a = 1) { ctx.save(); ctx.globalAlpha = a; ctx.strokeStyle = col; ctx.lineWidth = lw; ctx.lineCap = 'round'; ctx.lineJoin = 'round'; ctx.stroke(blobP(pts, false)); ctx.restore(); }
// tapered ribbon along a polyline: widths per point
function r3Ribbon(pts, wf) {
  const L = [], R = [];
  for (let i = 0; i < pts.length; i++) {
    const a = pts[Math.max(0, i - 1)], b = pts[Math.min(pts.length - 1, i + 1)];
    const dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy) || 1, nx = -dy / l, ny = dx / l, w = wf(i / (pts.length - 1));
    L.push([pts[i][0] + nx * w, pts[i][1] + ny * w]); R.push([pts[i][0] - nx * w, pts[i][1] - ny * w]);
  }
  return blobP(L.concat(R.reverse()));
}
function r3Arc(cx, cy, rx, ry, rot, a0, a1, n = 40) { const pts = []; for (let i = 0; i <= n; i++) { const a = a0 + (a1 - a0) * i / n, x = Math.cos(a) * rx, y = Math.sin(a) * ry; pts.push([cx + x * Math.cos(rot) - y * Math.sin(rot), cy + x * Math.sin(rot) + y * Math.cos(rot)]); } return pts; }

// smooth bent limb through 3 joints as ONE simple outline (curved sides + round ends): no seams, no self-overlap
function r3Limb(pts, w0, w1, wm) {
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
function blobPts(pts, n) {
  const out = []; const m = pts.length - 1;
  for (let i = 0; i <= n; i++) {
    const f = i / n * m, k = Math.min(m - 1, Math.floor(f)), t = f - k;
    const p0 = pts[Math.max(0, k - 1)], p1 = pts[k], p2 = pts[k + 1], p3 = pts[Math.min(m, k + 2)];
    const q = j => 0.5 * ((2 * p1[j]) + (-p0[j] + p2[j]) * t + (2 * p0[j] - 5 * p1[j] + 4 * p2[j] - p3[j]) * t * t + (-p0[j] + 3 * p1[j] - 3 * p2[j] + p3[j]) * t * t * t);
    out.push([q(0), q(1)]);
  }
  return out;
}
// final pass: smooth only near-flat areas (removes the canvas' gradient dither noise, keeps edges crisp), then colour steps.
// Keeps the painterly PNG under the size budget without visible banding.
function r3Posterize(ctx, step) {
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
// ---------------- background ----------------
function r3Background(ctx, r) {
  // sky: warm cream near the sun (upper left), cool mint-teal away from it
  vgradFill(ctx, 0, 0, W, H, [[0, '#f7e6bb'], [0.28, '#cfe0c6'], [0.55, '#8fb9b0'], [1, '#4f7a76']]);
  r3Glow(ctx, 330, 40, 900, '#fff1c4', 0.85, 'source-over');
  // soft clouds
  r3Layer(ctx, x => { for (let i = 0; i < 16; i++) r3Dab(x, 600 + r() * 1300, 90 + r() * 170, 120 + r() * 160, 22 + r() * 22, 0, i % 3 ? '#fbf3dc' : '#e2ece0', 0.5); }, 14);
  // farthest peaks: pale, cool, almost sky
  const peak = r3Ridge(r, 390, 70, 0.0021, 0.0063);
  r3Layer(ctx, x => {
    x.fillStyle = '#a9c7c4'; x.beginPath(); x.moveTo(0, H); for (let i = 0; i <= W; i += 8) x.lineTo(i, peak(i) - Math.max(0, 140 - Math.abs(i - 1460) * 0.5)); x.lineTo(W, H); x.fill();
    // sunlit slopes: warm dabs on the left faces
    for (let i = 0; i < 260; i++) { const px = r() * W, py = peak(px) + 10 + r() * 120; r3Dab(x, px, py, 18 + r() * 30, 4 + r() * 5, -0.5, r() < 0.6 ? '#d6dcc4' : '#93b4b6', 0.35); }
    // snow caps on the tall peak
    x.globalAlpha = 0.7; x.fillStyle = '#f4f2e6'; x.beginPath(); x.moveTo(1380, peak(1380) - 100); x.lineTo(1460, peak(1460) - 140); x.lineTo(1530, peak(1530) - 106); x.lineTo(1500, peak(1500) - 80); x.lineTo(1460, peak(1460) - 112); x.lineTo(1420, peak(1420) - 84); x.fill();
  }, 3);
  vgradFill(ctx, 0, 300, W, 400, [rgba('#e6eedd', 0), rgba('#e6eedd', 0.55), rgba('#e6eedd', 0)]);
  // the hill village on a far ridge (right): lit walls, slate roofs, warm windows, chimney smoke, all hazy
  const hill = r3Ridge(r, 545, 34, 0.003, 0.009);
  r3Layer(ctx, x => {
    x.fillStyle = '#86aaa6'; x.beginPath(); x.moveTo(0, H); for (let i = 0; i <= W; i += 8) x.lineTo(i, hill(i) - Math.max(0, 120 - Math.abs(i - 1500) * 0.32)); x.lineTo(W, H); x.fill();
    for (let i = 0; i < 300; i++) { const px = r() * W, py = hill(px) - Math.max(0, 120 - Math.abs(px - 1500) * 0.32) + 8 + r() * 110; r3Dab(x, px, py, 14 + r() * 24, 5 + r() * 6, 0, r() < 0.5 ? '#9cbcae' : '#6f9592', 0.4); }
    const top = i => hill(i) - Math.max(0, 120 - Math.abs(i - 1500) * 0.32);
    const houses = [[1290, 30, 34], [1340, 26, 28], [1392, 36, 40], [1450, 28, 30], [1505, 40, 46], [1560, 30, 34], [1612, 34, 30], [1665, 26, 26], [1420, 22, 22], [1540, 24, 24]];
    houses.forEach(([hx, hw, hh], k) => {
      const by = top(hx) + 8 + (k > 7 ? 26 : 0);
      x.globalAlpha = 1; x.fillStyle = '#e7dcc0'; x.fillRect(hx - hw / 2, by - hh, hw, hh); // sunlit wall
      x.fillStyle = '#b9b6a6'; x.fillRect(hx + hw * 0.15, by - hh, hw * 0.35, hh); // side wall in shade
      x.fillStyle = '#4f6a74'; x.beginPath(); x.moveTo(hx - hw / 2 - 6, by - hh); x.lineTo(hx - hw * 0.05, by - hh - hw * 0.62); x.lineTo(hx + hw / 2 + 6, by - hh); x.fill();
      x.fillStyle = '#ffd27a'; x.fillRect(hx - hw * 0.3, by - hh * 0.6, 5, 7); if (hw > 28) x.fillRect(hx + hw * 0.22, by - hh * 0.55, 5, 7);
    });
    // watchtower
    const tx = 1478, ty = top(1478) - 10; x.fillStyle = '#ddd2b6'; x.fillRect(tx - 12, ty - 120, 24, 120); x.fillStyle = '#ada99a'; x.fillRect(tx + 2, ty - 120, 10, 120);
    x.fillStyle = '#4a6470'; x.beginPath(); x.moveTo(tx - 22, ty - 118); x.lineTo(tx, ty - 166); x.lineTo(tx + 22, ty - 118); x.fill(); x.fillStyle = '#ffd27a'; x.fillRect(tx - 4, ty - 104, 8, 10);
    // smoke from chimneys
    for (const [sx, sy] of [[1392, top(1392) - 60], [1560, top(1560) - 52]]) for (let k = 0; k < 9; k++) r3Dab(x, sx + k * 9 + Math.sin(k) * 6, sy - k * 16, 8 + k * 2.2, 6 + k * 1.5, 0, '#eef0e6', 0.28);
    // path of lanterns down the hill
    for (let k = 0; k < 7; k++) { const lx = 1240 - k * 46, ly = top(lx) + 30 + k * 10; r3Glow(x, lx, ly, 10, '#ffd27a', 0.9, 'source-over'); }
  }, 1.6);
  // haze over the village
  vgradFill(ctx, 0, 380, W, 340, [rgba('#d8e6d6', 0), rgba('#d8e6d6', 0.42), rgba('#c4d8cc', 0.25)]);
  // distant forest line (cool teal, soft)
  r3Layer(ctx, x => {
    for (let i = 0; i < 70; i++) {
      const px = -40 + i * 30 + r() * 20, h = 120 + r() * 120, py = 650 + r() * 30;
      x.fillStyle = r() < 0.5 ? '#5c8a84' : '#6a978e';
      x.beginPath(); x.moveTo(px - 26 - r() * 10, py); x.lineTo(px, py - h); x.lineTo(px + 26 + r() * 10, py); x.fill();
    }
    x.fillStyle = '#5c8a84'; x.fillRect(0, 640, W, 120);
    for (let i = 0; i < 200; i++) r3Dab(x, r() * W, 560 + r() * 160, 10 + r() * 20, 4 + r() * 6, 0, r() < 0.5 ? '#86ad9a' : '#4f7d7a', 0.35);
  }, 3.5);
  vgradFill(ctx, 0, 520, W, 300, [rgba('#cfe0d2', 0), rgba('#cfe0d2', 0.5), rgba('#b9d2c6', 0.15)]);
}

// ---------------- mid layer: big trunks, canopy, light shafts, the forest road ----------------
function r3Trunk(x, r, x0, w, lean, top, bot, cols) {
  // trunk path with flared roots
  const pts = [[x0 - w * 0.5 + lean, top], [x0 - w * 0.46 + lean * 0.6, (top + bot) * 0.5], [x0 - w * 0.6, bot - 50], [x0 - w * 1.25, bot + 8], [x0 - w * 0.4, bot - 8], [x0, bot + 4], [x0 + w * 0.45, bot - 6], [x0 + w * 1.15, bot + 10], [x0 + w * 0.62, bot - 50], [x0 + w * 0.5 + lean * 0.6, (top + bot) * 0.5], [x0 + w * 0.5 + lean, top]];
  const path = polyP(pts);
  x.save(); x.fillStyle = cols[0]; x.fill(path); x.clip(path);
  // bark: long vertical strokes, lit on the left (warm), cool on the right
  for (let i = 0; i < 90; i++) {
    const t = r(), px = x0 - w * 0.55 + t * w * 1.1 + lean * 0.5, py = top + r() * (bot - top);
    x.globalAlpha = 0.5; x.strokeStyle = t < 0.3 ? cols[2] : t > 0.7 ? cols[3] : cols[1]; x.lineWidth = 2 + r() * 5; x.lineCap = 'round';
    x.beginPath(); x.moveTo(px, py); x.quadraticCurveTo(px + (r() - 0.5) * 8, py + 60, px + (r() - 0.5) * 6, py + 90 + r() * 120); x.stroke();
  }
  // warm sun edge
  x.globalAlpha = 0.8; const g = x.createLinearGradient(x0 - w * 0.6, 0, x0 - w * 0.1, 0); g.addColorStop(0, cols[4]); g.addColorStop(1, rgba(cols[4], 0)); x.fillStyle = g; x.fillRect(x0 - w * 1.3, top, w * 1.2, bot - top + 20);
  // moss at the roots
  for (let i = 0; i < 40; i++) r3Dab(x, x0 + (r() - 0.5) * w * 2.2, bot - r() * 70, 8 + r() * 14, 4 + r() * 6, 0, r() < 0.5 ? '#6f9a52' : '#4d7a48', 0.7);
  x.restore();
}
function r3Mid(ctx, r) {
  // second forest plane: medium trunks, a bit hazy
  r3Layer(ctx, x => {
    for (const [x0, w, lean] of [[330, 46, -10], [610, 30, 6], [1240, 34, -4], [1420, 40, 8]]) r3Trunk(x, r, x0, w, lean, -20, 800, ['#4f6f62', '#5d7d6d', '#7f977c', '#3f5f5a', '#b4b88a']);
    // ferns and bushes along the far edge of the road
    x.fillStyle = '#4c7a5c'; x.fillRect(0, 770, W, 60);
    for (let i = 0; i < 140; i++) { const bx = r() * W, by = 760 + r() * 50; r3Dab(x, bx, by, 30 + r() * 50, 16 + r() * 22, 0, r() < 0.4 ? '#4c7a5c' : r() < 0.7 ? '#5f8a5e' : '#7e9e6a', 0.85); }
  }, 1.8);
  vgradFill(ctx, 0, 300, W, 560, [rgba('#d8e4cc', 0), rgba('#d8e4cc', 0.28), rgba('#c8dcc4', 0.12)]);
  // near trunks, crisp: left edge (partly out of frame) and right
  r3Layer(ctx, x => {
    r3Trunk(x, r, 70, 150, -18, -40, 860, ['#3a4a3e', '#4a5a48', '#8a8a5e', '#2c3a3a', '#d6b880']);
    r3Trunk(x, r, 1700, 120, 14, -40, 850, ['#3c4a40', '#4c5c4a', '#8a8c60', '#2e3c3c', '#d6b880']);
    // a hanging rope bridge sign: a little shrine lantern nailed to the right trunk
  }, 0.6);
  // canopy: big leaf masses at the top, sunlit edges, a gap at upper left where the sun comes through
  r3Layer(ctx, x => {
    const blobs = [[0, -40, 420, 200], [1080, -90, 520, 190], [1540, -60, 520, 230], [1900, 40, 260, 260], [760, -140, 300, 170]];
    for (const [bx, by, rx, ry] of blobs) {
      r3Dab(x, bx, by, rx * 0.92, ry * 0.9, 0, '#26402f', 1);
      for (let i = 0; i < 520; i++) { const a = r() * Math.PI * 2, d = Math.sqrt(r()); const px = bx + Math.cos(a) * rx * d, py = by + Math.sin(a) * ry * d; const lit = Math.max(0, -Math.cos(a) * 0.6 + Math.sin(a) * 0.5) * d; const c = r() < lit ? (r() < 0.5 ? '#6f9a52' : '#a2b868') : r() < 0.5 ? '#2c4a36' : '#3a5c42'; r3Dab(x, px, py, 6 + r() * 12, 3 + r() * 6, r() * 3, c, 0.85); }
      for (let i = 0; i < 60; i++) { const a = Math.PI * (0.55 + r() * 0.7), d = 0.85 + r() * 0.2; const px = bx + Math.cos(a) * rx * d, py = by + Math.sin(a) * ry * d; r3Dab(x, px, py, 5 + r() * 8, 3 + r() * 4, r() * 3, r() < 0.6 ? '#c8d080' : '#f0e0a0', 0.8); }
    }
    // hanging vines
    for (const vx of [1150, 1230, 1600, 1780]) { const len = 160 + r() * 200; for (let k = 0; k < len; k += 7) r3Dab(x, vx + Math.sin(k * 0.04) * 8 + (k % 14 ? 5 : -5), 80 + k, 7 - k / len * 3, 4, k % 14 ? 0.6 : -0.6, k % 21 ? '#34583e' : '#7aa05a', 0.9); }
  }, 1.6);
}
function r3Shafts(ctx, r) {
  // warm light shafts from the canopy gap, falling down to the right, crossing behind the hero
  r3Layer(ctx, x => {
    for (const [sx, sw, len, a] of [[300, 90, 1300, 0.55], [470, 150, 1350, 0.75], [690, 70, 1250, 0.45], [820, 120, 1350, 0.6], [1010, 50, 1100, 0.35]]) {
      const ang = 0.42, ex = sx + Math.sin(ang) * len, ey = Math.cos(ang) * len;
      const g = x.createLinearGradient(sx, 0, ex, ey); g.addColorStop(0, rgba('#fff2c0', a)); g.addColorStop(0.6, rgba('#ffe2a0', a * 0.45)); g.addColorStop(1, rgba('#ffe2a0', 0));
      x.fillStyle = g; x.beginPath(); x.moveTo(sx - sw * 0.35, -10); x.lineTo(sx + sw * 0.35, -10); x.lineTo(ex + sw * 0.9, ey); x.lineTo(ex - sw * 0.9, ey); x.fill();
    }
  }, 22, 0.9, 'screen');
  // dust motes in the light
  ctx.save();
  for (let i = 0; i < 70; i++) { const t = r(), px = 330 + t * 700 + r() * 300, py = r() * 900; const s = 1 + r() * 2.4; ctx.globalAlpha = 0.35 + r() * 0.5; ctx.fillStyle = '#fff4cc'; ctx.beginPath(); ctx.arc(px, py, s, 0, 7); ctx.fill(); }
  ctx.restore();
}

function r3Ground(ctx, r) {
  r3Layer(ctx, x => {
    // forest floor: cool teal-green sides, warm worn road in the middle
    vgradFill(x, 0, 780, W, 300, ['#557a5a', '#3a5c48', '#243e36']);
    for (let i = 0; i < 900; i++) { const py = 790 + r() * 290, px = r() * W, k = (py - 780) / 300; r3Dab(x, px, py, 6 + r() * 22 * (0.5 + k), 1.5 + r() * 4 * (0.5 + k), (r() - 0.5) * 0.3, r() < 0.5 ? '#618a5c' : r() < 0.6 ? '#2f5040' : '#86a868', 0.4); }
    const road = P(p => { p.moveTo(-20, 1080); p.bezierCurveTo(260, 960, 520, 880, 860, 845); p.bezierCurveTo(1180, 820, 1480, 850, 1940, 905); p.lineTo(1940, 1000); p.bezierCurveTo(1500, 960, 1100, 950, 900, 990); p.bezierCurveTo(780, 1020, 700, 1060, 680, 1080); p.closePath(); });
    x.save(); x.clip(road); vgradFill(x, 0, 820, W, 260, ['#b8a57a', '#9a8862', '#6e6248']); x.restore();
    // road texture: packed earth strokes, ruts, pebbles
    x.save(); x.clip(road);
    for (let i = 0; i < 420; i++) { const px = r() * W, py = 830 + r() * 250; const c = r(); r3Dab(x, px, py, 8 + r() * 26, 1.5 + r() * 2.5, (r() - 0.5) * 0.2, c < 0.4 ? '#c2b086' : c < 0.75 ? '#8e7f5e' : '#7a8a66', 0.35); }
    r3Stroke(x, [[100, 1080], [500, 920], [900, 860], [1400, 870], [1940, 940]], '#7e6f50', 6, 0.45);
    r3Stroke(x, [[300, 1080], [640, 950], [980, 900], [1500, 910], [1940, 990]], '#7e6f50', 6, 0.35);
    x.restore();
    for (let i = 0; i < 70; i++) { const px = r() * W, py = 860 + r() * 220; x.globalAlpha = 0.9; x.fillStyle = '#6e6450'; x.beginPath(); x.ellipse(px, py, 4 + r() * 6, 3 + r() * 3, 0, 0, 7); x.fill(); x.fillStyle = '#d8c8a0'; x.beginPath(); x.ellipse(px - 1.5, py - 1.5, 2, 1.4, 0, 0, 7); x.fill(); }
    // grass tufts on the road edge
    for (let i = 0; i < 160; i++) {
      const px = r() * W, py = 800 + r() * 60 + (px < 700 ? (700 - px) * 0.25 : 0); const n = 4 + (r() * 4 | 0);
      for (let k = 0; k < n; k++) { x.globalAlpha = 0.9; x.strokeStyle = r() < 0.4 ? '#9ab868' : '#4f7a4c'; x.lineWidth = 2.5; x.beginPath(); x.moveTo(px + k * 3, py); x.quadraticCurveTo(px + k * 3 + (r() - 0.5) * 10, py - 12, px + k * 4 + (r() - 0.5) * 18, py - 18 - r() * 16); x.stroke(); }
    }
    // sunlit patches where shafts land
    x.globalCompositeOperation = 'screen';
    for (const [px, py, rx] of [[820, 880, 260], [1080, 920, 170], [560, 950, 170], [1280, 870, 140]]) { x.save(); x.translate(px, py); x.scale(1, 0.3); const g = x.createRadialGradient(0, 0, 0, 0, 0, rx); g.addColorStop(0, 'rgba(255,226,150,0.6)'); g.addColorStop(1, 'rgba(255,226,150,0)'); x.globalAlpha = 1; x.fillStyle = g; x.fillRect(-rx, -rx, rx * 2, rx * 2); x.restore(); }
    x.globalCompositeOperation = 'source-over';
  }, 0.8);
  // roots crossing the road from the right trunk, stones, fallen leaves
  for (const pts of [[[1660, 846], [1560, 872], [1460, 866], [1360, 890]], [[1720, 856], [1660, 900], [1580, 930], [1500, 962]]]) { fillP(ctx, r3Ribbon(pts, u => 14 * (1 - u) + 4), '#2e2a20'); fillP(ctx, r3Ribbon(pts.map(([a, b]) => [a - 1, b - 5]), u => 4 * (1 - u) + 1.5), 'rgba(170,150,100,0.7)'); }
  for (const [sx, sy, sr] of [[700, 990, 26], [1180, 1010, 20], [980, 1050, 30], [610, 900, 14]]) { fillP(ctx, ellP(sx + 6, sy + sr * 0.5, sr * 1.2, sr * 0.35), 'rgba(10,20,20,0.35)'); r3Paint(ctx, ellP(sx, sy, sr, sr * 0.7), '#8a9088', '#4e5a5e', { d: sr * 0.4, soft: 3, hi: '#e8dcb0', hiW: 4, hiA: 0.6, line: '#2e3a3e', lw: 1.5 }); }
  for (let i = 0; i < 60; i++) { const lx = 380 + r() * 1200, ly = 880 + r() * 190; ctx.save(); ctx.translate(lx, ly); ctx.rotate(r() * 6); ctx.scale(1, 0.55); fillP(ctx, P(p => { p.moveTo(-9, 0); p.quadraticCurveTo(0, -6, 9, 0); p.quadraticCurveTo(0, 6, -9, 0); }), ['#c89a48', '#a87a3a', '#8aa04a', '#d8b860'][i % 4]); ctx.restore(); }
  // props: a mossy waystone with a carved spiral (left), a stone lantern glowing (right), a broken cart wheel
  // waystone
  const ws = blobP([[300, 870], [292, 760], [318, 712], [362, 704], [392, 730], [398, 870]]);
  fillP(ctx, ellP(350, 872, 80, 14), 'rgba(20,40,40,0.35)');
  r3Paint(ctx, ws, '#9aa294', '#5f6e70', { d: 16, soft: 4, hi: '#e8dcb0', hiW: 8, hiA: 0.6, line: '#3e4c50', lw: 2 });
  strokeP(ctx, P(p => { p.moveTo(346, 780); p.arc(346, 780, 6, 0, 5); p.arc(346, 780, 14, 5, 10.5); p.arc(346, 780, 22, 10.5, 15.5); }), rgba('#3e4c50', 0.8), 3);
  for (let i = 0; i < 26; i++) r3Dab(ctx, 300 + r() * 96, 700 + r() * 40 + (i > 18 ? 130 : 0), 6 + r() * 10, 4 + r() * 5, 0, r() < 0.5 ? '#7ea85a' : '#5b8a4a', 0.85);
  ctx.globalAlpha = 1;
  strokeP(ctx, P(p => { p.moveTo(304, 752); p.lineTo(318, 760); p.lineTo(314, 790); }), rgba('#3e4c50', 0.7), 2);
  // stone lantern by the right trunk, glowing warm
  const lx = 1530, ly = 860;
  fillP(ctx, ellP(lx, ly + 4, 70, 12), 'rgba(20,40,40,0.4)');
  r3Paint(ctx, rrP(lx - 16, ly - 90, 32, 90, 4), '#8e9488', '#596468', { d: 8, hi: '#e2d4a8', hiW: 5, line: '#3a4648', lw: 2 });
  r3Paint(ctx, rrP(lx - 34, ly - 150, 68, 60, 6), '#8e9488', '#596468', { d: 8, hi: '#e2d4a8', hiW: 5, line: '#3a4648', lw: 2 });
  fillP(ctx, rrP(lx - 18, ly - 140, 36, 40, 4), '#ffd88a'); fillP(ctx, rrP(lx - 10, ly - 132, 20, 24, 3), '#fff4d0');
  r3Paint(ctx, polyP([[lx - 60, ly - 146], [lx, ly - 196], [lx + 60, ly - 146]]), '#7e8678', '#4e5a5e', { d: 8, hi: '#e2d4a8', hiW: 5, line: '#3a4648', lw: 2 });
  r3Glow(ctx, lx, ly - 120, 190, '#ffc060', 0.55);
  // broken cart wheel leaning on the waystone
  ctx.save(); ctx.translate(430, 846); ctx.rotate(-0.2);
  strokeP(ctx, ellP(0, 0, 40, 40), '#4a3424', 11); strokeP(ctx, ellP(0, 0, 40, 40), '#9a6e44', 6);
  for (let k = 0; k < 5; k++) { const a = k * 1.25 + 0.3; strokeP(ctx, P(p => { p.moveTo(0, 0); p.lineTo(Math.cos(a) * 38, Math.sin(a) * 38); }), '#7a5434', 5); }
  fillP(ctx, ellP(0, 0, 9, 9), '#5a3e28'); ctx.restore();
}

// ---------------- the hero: Tamsin, mid-air spinning slash ----------------
// drawn in local coordinates (origin at the hips, upright), then rotated into the spin
function r3Hero(x, rot) {
  const c = Math.cos(-rot), sn = Math.sin(-rot), L = [R3L[0] * c - R3L[1] * sn, R3L[0] * sn + R3L[1] * c];
  const K = { L, soft: 2 };
  const SK = ['#f6d2b4', '#dc9a88', '#a8545a'], HA = ['#2e2c52', '#1b1934', '#14112a'], TU = ['#f6f2e8', '#a8bcd2', '#4a5a7c'];
  const VE = ['#25958e', '#155a68', '#0e3a48'], SC = ['#ea3f3a', '#9a1f36', '#5c0e26'], PA = ['#3a4668', '#232c48', '#151a30'], BO = ['#94603c', '#5a3626', '#33200f'];
  const pp = (path, C, o = {}) => r3Paint(x, path, C[0], C[1], Object.assign({ line: C[2], lw: 2.2, d: 9, hi: '#fff3d0', hiW: 4, hiA: 0.55, bounce: '#7ff4ff', bW: 3.5, bA: 0.45 }, K, o));
  // --- scarf tails (behind everything): long crimson ribbon wrapping the spin ---
  const tail1 = [[-8, -128], [-58, -152], [-120, -154], [-178, -128], [-218, -82], [-230, -22], [-212, 34], [-176, 66]];
  const tail2 = [[-8, -122], [-50, -110], [-94, -82], [-122, -42], [-128, -2]];
  for (const [t, w0, w1, tw] of [[tail2, 15, 10, 1.6], [tail1, 22, 14, 2.4]]) {
    const wf = u => (w0 + (w1 - w0) * u) * (0.42 + 0.58 * Math.abs(Math.cos(u * Math.PI * tw + 0.4)));
    const rib = r3Ribbon(t, wf);
    pp(rib, SC, { hi: '#ff9a6a', hiW: 6, hiA: 0.75, d: 9 });
    // twists: darker underside where the ribbon turns over
    const n = 40; const pts = blobPts(t, n);
    for (let k = 1; k < n; k++) { const u = k / n; if (Math.abs(Math.cos(u * Math.PI * tw + 0.4)) < 0.3) { const [ax, ay] = pts[k]; r3Dab(x, ax, ay, wf(u) + 3, wf(u) * 0.7 + 2, 0, SC[1], 0.5); } }
    x.globalAlpha = 1;
    // fringe at the end
    const [ex, ey] = t[t.length - 1], [px, py] = t[t.length - 2], a = Math.atan2(ey - py, ex - px);
    for (let k = -2; k <= 2; k++) strokeP(x, P(p => { const ox = Math.cos(a + Math.PI / 2) * k * w1 * 0.35, oy = Math.sin(a + Math.PI / 2) * k * w1 * 0.35; p.moveTo(ex + ox, ey + oy); p.lineTo(ex + ox + Math.cos(a + k * 0.12) * 16, ey + oy + Math.sin(a + k * 0.12) * 16); }), SC[1], 3);
  }
  // --- ponytail streaming back with the spin ---
  const pony = r3Ribbon([[-26, -198], [-64, -222], [-118, -224], [-168, -202], [-206, -168], [-222, -132]], u => 20 * (1 - u) + 3 + Math.sin(u * 9) * 3);
  pp(pony, HA, { hi: '#6a7cc0', hiW: 6, hiA: 0.8, bounce: '#5ad6e6', d: 7 });
  for (const t of [[[-40, -206], [-96, -220], [-150, -206]], [[-50, -200], [-110, -212], [-170, -190], [-200, -160]]]) r3Stroke(x, t, '#8a9ce0', 2, 0.6);
  // --- back arm (raised for balance) ---
  pp(r3Limb([[-20, -116], [-62, -96], [-100, -80]], 12.5, 8.5, 10), SK);
  pp(capP(-74, -88, -96, -79, 11, 10), BO, { hi: '#e0a070', hiW: 3 });
  pp(blobP([[-100, -88], [-118, -86], [-124, -74], [-112, -66], [-98, -70]]), SK, { d: 4 });
  for (const [fx, fy] of [[-124, -82], [-126, -74]]) pp(capP(-116, fy + 2, fx, fy, 3.4, 3), SK, { d: 2, hi: null });
  pp(blobP([[-30, -126], [-12, -128], [-10, -108], [-36, -100], [-44, -112]]), TU); // puffed sleeve
  // --- back leg (extended back) ---
  pp(r3Limb([[-12, 4], [-50, 56], [-92, 88]], 19, 10, 13.5), PA, { d: 11 });
  pp(blobP([[-74, 70], [-92, 66], [-112, 92], [-128, 104], [-120, 114], [-96, 108], [-78, 96]]), BO, { hi: '#e0a070' });
  strokeP(x, P(p => { p.moveTo(-80, 74); p.lineTo(-92, 100); }), rgba(BO[2], 0.6), 2);
  // --- torso ---
  pp(capP(4, -140, 6, -120, 8.5), SK);
  pp(blobP([[-22, -124], [22, -128], [34, -110], [30, -80], [22, -48], [-18, -46], [-28, -80], [-32, -110]]), TU);
  pp(blobP([[-24, -116], [-4, -102], [18, -118], [30, -104], [24, -56], [-20, -54], [-28, -90]]), VE, { hi: '#9ff0d8' });
  strokeP(x, P(p => { p.moveTo(-4, -102); p.lineTo(-2, -56); }), '#f0c860', 2.4);
  for (const [bx, by] of [[-2, -92], [-2, -78], [-1, -64]]) fillP(x, ellP(bx, by, 2.4, 2.4), '#ffe08a');
  // --- skirt / tunic hem fluttering ---
  const skirt = blobP([[-24, -54], [26, -56], [46, -18], [64, 14], [34, 8], [12, 26], [-12, 14], [-42, 28], [-66, 6], [-38, -22]]);
  pp(skirt, TU, { d: 12 });
  strokeP(x, P(p => { p.moveTo(-66, 6); p.quadraticCurveTo(-52, 24, -42, 28); p.quadraticCurveTo(-24, 12, -12, 14); p.quadraticCurveTo(0, 26, 12, 26); p.quadraticCurveTo(26, 8, 34, 8); p.quadraticCurveTo(52, 18, 64, 14); }), VE[0], 5);
  for (const f of [[[-8, -40], [-14, 0]], [[14, -42], [22, -4]], [[30, -30], [44, 4]]]) r3Stroke(x, f, rgba(TU[1], 1), 2.5, 0.8);
  // belt + buckle
  x.save(); x.translate(0, -52); x.rotate(-0.06); pp(rrP(-28, -6, 58, 12, 4), BO, { hi: '#e0a070', hiW: 3 }); pp(rrP(-6, -8, 14, 16, 3), ['#f6c858', '#b07a2a', '#6a4410'], { hi: '#fff6c0' }); x.restore();
  // --- front leg (knee tucked) ---
  pp(r3Limb([[14, 0], [64, 36], [48, 78]], 19, 11, 14), PA, { d: 11 });
  strokeP(x, P(p => { p.moveTo(46, 22); p.quadraticCurveTo(58, 30, 62, 46); }), rgba(PA[2], 0.5), 2);
  pp(blobP([[38, 70], [62, 66], [60, 96], [72, 104], [80, 116], [50, 118], [40, 104]]), BO, { hi: '#e0a070' });
  strokeP(x, P(p => { p.moveTo(40, 76); p.quadraticCurveTo(52, 80, 62, 74); }), '#c88a5a', 2.5);
  // --- head ---
  pp(capP(-4, -186, 10, -196, 8), HA); // back hair mass under
  const face = blobP([[-22, -190], [10, -206], [40, -190], [46, -162], [38, -144], [20, -134], [0, -138], [-22, -158]]);
  pp(face, SK, { d: 8, bounce: '#ffc4a0', bA: 0.35, hiW: 3 });
  // cheek blush + ear
  r3Glow(x, 30, -150, 12, '#ff7a7a', 0.35, 'source-over');
  pp(ellP(-10, -160, 7, 9), SK, { d: 4 });
  // eyes: near eye big, far eye narrow; determined brows
  for (const [ex, ey, rx, ry] of [[18, -166, 8, 10], [38, -166, 5.5, 9.5]]) {
    fillP(x, ellP(ex, ey, rx, ry), '#fffaf0');
    fillP(x, ellP(ex + rx * 0.25, ey + 1, rx * 0.72, ry * 0.85), '#1c6a78');
    fillP(x, ellP(ex + rx * 0.3, ey + 3, rx * 0.5, ry * 0.5), '#0e2a38');
    fillP(x, ellP(ex + rx * 0.05, ey - ry * 0.35, rx * 0.35, ry * 0.28), '#ffffff');
    fillP(x, ellP(ex + rx * 0.55, ey + ry * 0.45, rx * 0.18, ry * 0.15), '#7ff4ff');
    strokeP(x, P(p => { p.moveTo(ex - rx - 1, ey - ry * 0.55); p.quadraticCurveTo(ex, ey - ry - 3, ex + rx + 1, ey - ry * 0.4); }), HA[2], 3);
  }
  strokeP(x, P(p => { p.moveTo(8, -184); p.lineTo(27, -178); }), HA[2], 3.4);
  strokeP(x, P(p => { p.moveTo(33, -178); p.lineTo(46, -182); }), HA[2], 3);
  // shouting mouth
  pp(blobP([[28, -148], [40, -150], [38, -141], [31, -140]]), ['#8a2a3a', '#5a1424', '#5a1424'], { hi: null, bounce: null, lw: 1.5 });
  fillP(x, ellP(34, -143, 3.6, 2), '#ff8a8a');
  // hair: crown, bangs falling forward, side lock
  const crown = blobP([[-30, -168], [-30, -198], [-8, -214], [24, -212], [46, -196], [50, -182], [36, -190], [10, -194], [-12, -186], [-18, -160], [-26, -146]]);
  pp(crown, HA, { hi: '#7084c8', hiW: 5, hiA: 0.8, bounce: '#5ad6e6', d: 7 });
  for (const b of [[[2, -204], [10, -176], [16, -196]], [[14, -206], [26, -172], [30, -198]], [[28, -204], [44, -174], [42, -196]], [[40, -200], [54, -180], [50, -192]]]) pp(polyP(b), HA, { hi: '#7084c8', hiW: 3, d: 4, bounce: null });
  pp(blobP([[-16, -190], [-6, -150], [-2, -128], [-12, -132], [-22, -160]]), HA, { hi: '#7084c8', hiW: 3, d: 4 });
  // sheen band on the hair
  r3Stroke(x, [[-20, -196], [0, -206], [24, -204]], '#a8b8ff', 3, 0.7);
  // gold hair tie + small charm
  pp(ellP(-26, -198, 7, 8), ['#f6c858', '#b07a2a', '#6a4410'], { hi: '#fff6c0' });
  // scarf collar wrapped round the neck
  pp(blobP([[-14, -138], [6, -130], [24, -136], [26, -122], [6, -114], [-16, -120]]), SC, { hi: '#ff9a6a', hiW: 4, hiA: 0.8 });
  // --- front arm + sword ---
  x.save(); x.translate(132, -74); x.rotate(0.34);
  // blade with a glowing edge
  const blade = polyP([[22, -7], [236, -5], [268, 0], [236, 6], [22, 7]]);
  x.save(); x.shadowColor = '#9ff8ff'; x.shadowBlur = 22; fillP(x, blade, '#eaf8ff'); x.restore();
  fillP(x, polyP([[22, 0], [236, 0], [268, 0], [236, 6], [22, 7]]), '#a9c4dc');
  strokeP(x, P(p => { p.moveTo(26, -3); p.lineTo(232, -2); }), '#ffffff', 2);
  strokeP(x, blade, '#3a5a7a', 1.6);
  // guard + grip + pommel
  pp(rrP(14, -20, 10, 40, 4), ['#f6c858', '#b07a2a', '#6a4410'], { hi: '#fff6c0', d: 4 });
  pp(rrP(-26, -6, 40, 12, 4), ['#b8323a', '#701626', '#3e0a16'], { hi: '#ff9a6a', d: 4 });
  for (let k = -22; k < 12; k += 7) strokeP(x, P(p => { p.moveTo(k, -6); p.lineTo(k + 5, 6); }), rgba('#3e0a16', 0.6), 1.6);
  pp(ellP(-30, 0, 7, 7), ['#f6c858', '#b07a2a', '#6a4410'], { hi: '#fff6c0', d: 3 });
  x.restore();
  pp(r3Limb([[26, -116], [76, -100], [124, -76]], 13, 9, 10.5), SK); pp(blobP([[14, -130], [38, -130], [46, -110], [24, -98], [10, -110]]), TU);
  pp(capP(90, -91, 120, -78, 12, 11), BO, { hi: '#e0a070', hiW: 3 }); // bracer
  strokeP(x, P(p => { p.moveTo(96, -100); p.lineTo(102, -84); }), '#f0c860', 2); strokeP(x, P(p => { p.moveTo(110, -94); p.lineTo(114, -80); }), '#f0c860', 2);
  pp(ellP(132, -73, 12, 11), SK, { d: 5 }); // fist on the grip
  strokeP(x, P(p => { p.moveTo(128, -82); p.quadraticCurveTo(138, -76, 134, -64); }), rgba(SK[2], 0.6), 1.6);
}


// ---------------- the cast around her ----------------
const R3E = { skin: ['#9a6a9a', '#5e3a6a', '#3a1e46'], bark: ['#9a6a3e', '#5e3a22', '#3a2210'], fur: ['#7a5260', '#4a2e40', '#2a1626'], moss: ['#8ab050', '#4e7a3a', '#2e4a22'], cloak: ['#5a4a86', '#33285a', '#1e1638'], mask: ['#efdcb4', '#b89a78', '#6a4a30'] };
function r3Ep(x, path, C, o = {}) { r3Paint(x, path, C[0], C[1], Object.assign({ line: C[2], lw: 2, d: 8, hi: '#ffeccc', hiW: 3.5, hiA: 0.45, bounce: '#9ff0ff', bW: 3, bA: 0.35, soft: 1.8 }, o)); }
// a white hit-flash over a shape group: re-draws the group's silhouette in white at low alpha
function r3HitFlash(ctx, fn, a = 0.35) { r3Layer(ctx, x => { fn(x); x.globalCompositeOperation = 'source-in'; x.fillStyle = '#ffffff'; x.fillRect(0, 0, W, H); }, 0, a); }
// bramble imp: plum skin, acorn-cap helmet, leafy cape, eyes squeezed shut, spear flying off
function r3Imp(x, cx, cy, rot, s, seed) {
  x.save(); x.translate(cx, cy); x.rotate(rot); x.scale(s, s);
  const E = R3E;
  x.save(); x.translate(-20, -80); x.rotate(0.9); r3Ep(x, rrP(-70, -3, 140, 6, 3), E.bark, { hi: null }); r3Ep(x, polyP([[70, -9], [96, 0], [70, 9]]), ['#c8d0d8', '#7a8a98', '#3a4450'], { hi: '#ffffff' }); x.restore();
  for (const [lx, ly, a] of [[-36, -6, 2.6], [-48, 14, 2.9], [-40, 32, 3.3], [-22, 38, 3.7]]) r3Ep(x, P(p => { p.moveTo(lx, ly); p.quadraticCurveTo(lx + Math.cos(a - 0.4) * 22, ly + Math.sin(a - 0.4) * 22, lx + Math.cos(a) * 34, ly + Math.sin(a) * 34); p.quadraticCurveTo(lx + Math.cos(a + 0.4) * 22, ly + Math.sin(a + 0.4) * 22, lx, ly); }), E.moss, { hi: '#e0f0a0' }); // leafy cape
  r3Ep(x, r3Limb([[-16, 28], [-30, 44], [-36, 60]], 11, 7, 9), E.skin); r3Ep(x, r3Limb([[16, 28], [32, 40], [36, 56]], 11, 7, 9), E.skin); // legs kicking
  r3Ep(x, ellP(-36, 62, 10, 7, 0.6), E.bark); r3Ep(x, ellP(36, 58, 10, 7, -0.6), E.bark);
  r3Ep(x, blobP([[-30, -20], [0, -34], [30, -20], [36, 14], [20, 36], [-20, 36], [-36, 14]]), E.skin); // body
  r3Ep(x, ellP(0, 14, 18, 14), ['#c8a0b8', '#9a6a8a', '#5e3a6a'], { hi: null, bounce: null, line: null }); // belly
  r3Ep(x, r3Limb([[-28, -6], [-50, -10], [-62, -32]], 9.5, 7, 8), E.skin); r3Ep(x, r3Limb([[28, -6], [52, -14], [60, -38]], 9.5, 7, 8), E.skin); // arms flailing
  for (const [hx, hy, a] of [[-62, -34, -2.2], [60, -40, -1.0]]) for (let f = -1; f <= 1; f++) r3Ep(x, capP(hx, hy, hx + Math.cos(a + f * 0.5) * 12, hy + Math.sin(a + f * 0.5) * 12, 4, 2.6), E.skin, { hi: null, bounce: null });
  // ears
  r3Ep(x, polyP([[-30, -36], [-58, -52], [-34, -22]]), E.skin); r3Ep(x, polyP([[30, -36], [58, -52], [34, -22]]), E.skin);
  // acorn cap helmet with cross-hatch
  const cap = blobP([[-34, -30], [-30, -50], [0, -62], [30, -50], [34, -30], [0, -36]]);
  r3Ep(x, cap, E.bark, { hi: '#f0c890' });
  x.save(); x.clip(cap); for (let k = -40; k < 40; k += 9) { strokeP(x, P(p => { p.moveTo(k, -64); p.lineTo(k + 18, -28); }), rgba(E.bark[2], 0.45), 1.5); strokeP(x, P(p => { p.moveTo(k + 18, -64); p.lineTo(k, -28); }), rgba(E.bark[2], 0.45), 1.5); } x.restore();
  strokeP(x, P(p => { p.moveTo(0, -62); p.quadraticCurveTo(4, -74, 12, -76); }), E.bark[2], 4);
  // hurt face: >< eyes, open mouth
  for (const sx of [-1, 1]) strokeP(x, P(p => { p.moveTo(sx * 6, -22); p.lineTo(sx * 18, -16); p.lineTo(sx * 6, -10); }), '#2a1030', 3.2);
  r3Ep(x, ellP(0, -2, 8, 6), ['#5a1424', '#3a0a18', '#2a0610'], { hi: null, bounce: null, lw: 1.2 });
  fillP(x, polyP([[-4, -7], [-1, -2], [2, -7]]), '#fff6e0');
  x.restore();
}
// mossback boar: tumbling upside down, moss on the back, tusks, X eyes
function r3Boar(x, cx, cy, rot, s) {
  x.save(); x.translate(cx, cy); x.rotate(rot); x.scale(s, s);
  const E = R3E;
  for (const [lx, ly, a] of [[-50, 40, 0.5], [-14, 48, 0.2], [30, 46, -0.2], [62, 36, -0.5]]) { r3Ep(x, capP(lx, ly - 10, lx + Math.sin(a) * 20, ly + 22, 11, 8), E.fur); r3Ep(x, ellP(lx + Math.sin(a) * 22, ly + 28, 9, 6, a), ['#3a2a2a', '#1e1418', '#120a0e']); }
  const body = blobP([[-96, -6], [-70, -54], [-10, -70], [56, -58], [96, -20], [100, 22], [66, 50], [-20, 56], [-80, 40]]);
  r3Ep(x, body, E.fur, { d: 12 });
  // bristles
  for (let k = 0; k < 14; k++) { const a = Math.PI * (1.05 + k * 0.065), bx = Math.cos(a) * 92, by = Math.sin(a) * 60 - 6; strokeP(x, P(p => { p.moveTo(bx, by); p.lineTo(bx * 1.12, by * 1.18 - 4); }), E.fur[2], 3); }
  // moss saddle with tiny mushrooms
  r3Ep(x, blobP([[-60, -50], [-20, -72], [30, -66], [64, -44], [30, -36], [-10, -40], [-50, -30]]), E.moss, { hi: '#e0f0a0' });
  for (const [mx, my] of [[-24, -74], [14, -72]]) { r3Ep(x, capP(mx, my, mx, my - 10, 2.5), ['#f0e6d0', '#b8a890', '#6a5a4a'], { hi: null }); r3Ep(x, ellP(mx, my - 12, 8, 5), ['#e85a4a', '#a02a2a', '#5a1010'], { hi: '#ffc0a0' }); }
  // head + snout
  r3Ep(x, blobP([[70, -50], [118, -36], [140, -4], [132, 26], [96, 34], [74, 10]]), E.fur, { d: 10 });
  r3Ep(x, ellP(140, 6, 18, 20, 0.2), ['#d88a8a', '#a0545a', '#5a2a30'], { hi: '#ffd0c0' });
  fillP(x, ellP(142, 0, 3, 4), '#4a1a20'); fillP(x, ellP(146, 12, 3, 4), '#4a1a20');
  r3Ep(x, P(p => { p.moveTo(122, 24); p.quadraticCurveTo(140, 44, 130, 62); p.quadraticCurveTo(126, 42, 114, 30); p.closePath(); }), ['#fff4dc', '#c8b898', '#6a5a40'], { hi: null });
  r3Ep(x, polyP([[90, -48], [80, -80], [104, -56]]), E.fur); // ear
  // X eyes
  for (const [ex, ey] of [[108, -16]]) { strokeP(x, P(p => { p.moveTo(ex - 7, ey - 7); p.lineTo(ex + 7, ey + 7); p.moveTo(ex + 7, ey - 7); p.lineTo(ex - 7, ey + 7); }), '#1a0a14', 3.4); }
  // tail curl
  strokeP(x, P(p => { p.moveTo(-94, 0); p.bezierCurveTo(-118, -10, -120, 14, -106, 12); }), E.fur[1], 5);
  x.restore();
}
// mask bandit: hooded cloak, carved wooden mask with red marks, knocked backwards, knife spinning away
function r3Bandit(x, cx, cy, rot, s) {
  x.save(); x.translate(cx, cy); x.rotate(rot); x.scale(s, s);
  const E = R3E;
  // cloak flaring
  r3Ep(x, blobP([[-30, -70], [30, -74], [56, -10], [84, 40], [40, 30], [10, 56], [-24, 34], [-70, 48], [-50, -10]]), E.cloak, { d: 12, hi: '#b0a0e0' });
  for (const f of [[[-10, -40], [-30, 30]], [[14, -42], [30, 24]], [[34, -20], [60, 30]]]) r3Stroke(x, f, E.cloak[1], 3, 0.8);
  // legs + boots
  r3Ep(x, r3Limb([[-12, 30], [-18, 56], [-30, 80]], 12, 8, 10), ['#4a4048', '#2a2230', '#14101a']); r3Ep(x, r3Limb([[12, 30], [30, 50], [40, 74]], 12, 8, 10), ['#4a4048', '#2a2230', '#14101a']);
  r3Ep(x, ellP(-34, 88, 14, 9, 0.4), E.bark); r3Ep(x, ellP(46, 80, 14, 9, -0.4), E.bark);
  // arms thrown out
  r3Ep(x, r3Limb([[-24, -56], [-48, -66], [-64, -86]], 11, 8, 9), E.cloak); r3Ep(x, r3Limb([[24, -60], [50, -70], [66, -92]], 11, 8, 9), E.cloak);
  r3Ep(x, ellP(-68, -90, 8, 8), E.mask); r3Ep(x, ellP(70, -96, 8, 8), E.mask);
  // hood + mask
  r3Ep(x, blobP([[-34, -80], [-30, -120], [0, -140], [34, -122], [38, -82], [0, -70]]), E.cloak, { hi: '#b0a0e0' });
  const mask = blobP([[-20, -118], [20, -120], [24, -96], [12, -78], [-12, -78], [-24, -96]]);
  r3Ep(x, mask, E.mask, { hi: '#fffaf0' });
  for (const sx of [-1, 1]) { fillP(x, P(p => { p.ellipse(sx * 10, -104, 6, 3.4, sx * 0.3, 0, 7); }), '#1a1020'); strokeP(x, P(p => { p.moveTo(sx * 8, -96); p.lineTo(sx * 10, -82); }), '#c83a3a', 3); }
  strokeP(x, P(p => { p.moveTo(-16, -112); p.lineTo(16, -112); }), '#c83a3a', 2.4);
  // crack in the mask from the hit
  strokeP(x, P(p => { p.moveTo(4, -120); p.lineTo(0, -108); p.lineTo(6, -98); p.lineTo(2, -88); }), '#3a2010', 2);
  x.restore();
}
// Pim: a small glowing sprout spirit (our own design) — round light body, two leaf sprouts, tiny paws, comet tail
function r3Pim(x, cx, cy) {
  x.save(); x.translate(cx, cy);
  r3Glow(x, 0, 0, 120, '#7ff4e0', 0.55);
  // comet tail
  x.save(); x.globalCompositeOperation = 'lighter';
  const tail = r3Ribbon([[-6, 18], [-34, 40], [-70, 46], [-104, 34], [-130, 12]], u => 16 * (1 - u) + 1);
  const g = x.createLinearGradient(0, 20, -130, 20); g.addColorStop(0, 'rgba(160,255,240,0.8)'); g.addColorStop(1, 'rgba(160,255,240,0)'); x.fillStyle = g; x.fill(tail); x.restore();
  // leaf sprouts
  r3Paint(x, blobP([[-4, -30], [-30, -62], [-8, -58]]), '#7ad070', '#3a8a5a', { line: '#1e5a44', lw: 2, d: 6, hi: '#e0ffb0', hiW: 3 });
  r3Paint(x, blobP([[4, -30], [36, -56], [14, -64]]), '#8ae080', '#3a8a5a', { line: '#1e5a44', lw: 2, d: 6, hi: '#e0ffb0', hiW: 3 });
  // body
  r3Paint(x, ellP(0, 0, 34, 31), '#d6fff6', '#6ad8d0', { line: '#2a8a96', lw: 2.2, d: 10, soft: 3, hi: '#ffffff', hiW: 6, hiA: 0.9 });
  r3Glow(x, -8, -8, 26, '#ffffff', 0.6);
  // face
  for (const ex of [-11, 11]) { fillP(x, ellP(ex + 4, 0, 6, 8), '#173a52'); fillP(x, ellP(ex + 2, -3, 2.4, 3), '#ffffff'); }
  strokeP(x, P(p => { p.moveTo(0, 10); p.quadraticCurveTo(4, 14, 9, 10); }), '#173a52', 2);
  r3Glow(x, -14, 9, 7, '#ff9ab0', 0.5, 'source-over'); r3Glow(x, 20, 9, 7, '#ff9ab0', 0.5, 'source-over');
  // tiny paw thrust forward casting
  r3Paint(x, ellP(34, 10, 8, 7), '#d6fff6', '#6ad8d0', { line: '#2a8a96', lw: 2, d: 3 });
  x.restore();
}


// ---------------- effects ----------------
// one slash crescent along an ellipse; draws only the angles inside [lo, hi] (to split front/back of the hero)
function r3Crescent(ctx, cx, cy, rx, ry, rot, a0, a1, wmax, lo, hi, cols) {
  const n = 120, outer = [], inner = [];
  for (let i = 0; i <= n; i++) {
    const u = i / n, a = a0 + (a1 - a0) * u; if (a < lo || a > hi) continue;
    let w = wmax * Math.pow(u, 1.6); if (u > 0.94) w *= (1 - u) / 0.06 * 0.8 + 0.2;
    const pt = (rr) => { const x = Math.cos(a) * rr * rx / ry, y = Math.sin(a) * rr; return [cx + x * Math.cos(rot) - y * Math.sin(rot), cy + x * Math.sin(rot) + y * Math.cos(rot)]; };
    outer.push(pt(ry + w * 0.35)); inner.push(pt(ry - w * 0.65));
  }
  if (outer.length < 2) return;
  const path = polyP(outer.concat(inner.reverse()));
  ctx.save(); ctx.globalCompositeOperation = 'lighter';
  ctx.filter = 'blur(16px)'; ctx.globalAlpha = 0.6; ctx.fillStyle = cols[0]; ctx.fill(path);
  ctx.filter = 'blur(1.5px)'; ctx.globalAlpha = 0.7; ctx.fillStyle = cols[1]; ctx.fill(path);
  ctx.filter = 'none'; ctx.globalAlpha = 1;
  // white-hot core: thinner crescent
  const core = []; const ci = [];
  for (let i = 0; i <= n; i++) { const u = i / n, a = a0 + (a1 - a0) * u; if (a < lo || a > hi || u < 0.25) continue; let w = wmax * 0.35 * Math.pow(u, 2); if (u > 0.94) w *= (1 - u) / 0.06; const pt = (rr) => { const x = Math.cos(a) * rr * rx / ry, y = Math.sin(a) * rr; return [cx + x * Math.cos(rot) - y * Math.sin(rot), cy + x * Math.sin(rot) + y * Math.cos(rot)]; }; core.push(pt(ry + w * 0.2)); ci.push(pt(ry - w * 0.8)); }
  if (core.length > 1) { ctx.fillStyle = cols[2]; ctx.fill(polyP(core.concat(ci.reverse()))); }
  ctx.restore();
}
function r3SpiralPts(cx, cy, rot, a0, turns, r0, r1, squash, n = 160) {
  const pts = []; for (let i = 0; i <= n; i++) { const u = i / n, a = a0 + turns * Math.PI * 2 * u, rr = r0 + (r1 - r0) * u + Math.sin(a * 3 + a0 * 2) * 18 + Math.sin(a * 7 + a0) * 6; const x = Math.cos(a) * rr, y = Math.sin(a) * rr * squash; pts.push([cx + x * Math.cos(rot) - y * Math.sin(rot), cy + x * Math.sin(rot) + y * Math.cos(rot), a]); } return pts;
}
function r3Storm(ctx, r, cx, cy, front) {
  // swirling arms of light: the spin pulls Pim's bolts into a storm; front = only the lower half (in front of the hero)
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.lineCap = 'round';
  for (let k = 0; k < 5; k++) {
    const pts = r3SpiralPts(cx, cy, -0.22, k * 1.3, 0.45 + (k % 3) * 0.18, 170 + k * 16, 380 + k * 24, 0.5);
    const col = k % 2 ? '#a98aff' : '#5ff0ff';
    for (let i = 1; i < pts.length; i++) {
      const [x0, y0, a] = pts[i - 1], [x1, y1] = pts[i]; const isFront = Math.sin(a) > 0; if (isFront !== front) continue;
      const u = i / pts.length, al = Math.sin(u * Math.PI) * 0.8;
      ctx.strokeStyle = rgba(col, al * 0.24); ctx.lineWidth = 20 * Math.sin(u * Math.PI) + 4; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke();
      ctx.strokeStyle = rgba(k % 2 ? '#e0d0ff' : '#c8ffff', al * 0.7); ctx.lineWidth = 2.4 * Math.sin(u * Math.PI) + 0.6; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke();
    }
  }
  // lightning crackles riding the storm
  for (let k = 0; k < 3; k++) {
    const pts = r3SpiralPts(cx, cy, -0.22, k * 1.6 + 0.6, 0.35, 260 + k * 30, 330 + k * 30, 0.5, 18).filter(p => (Math.sin(p[2]) > 0) === front);
    if (pts.length < 3) continue;
    const jag = pts.map(([x, y]) => [x + (r() - 0.5) * 26, y + (r() - 0.5) * 26]);
    ctx.strokeStyle = rgba('#c8b0ff', 0.5); ctx.lineWidth = 8; ctx.filter = 'blur(4px)'; ctx.stroke(polyP(jag, false)); ctx.filter = 'none';
    ctx.strokeStyle = '#ffffff'; ctx.lineWidth = 2; ctx.stroke(polyP(jag, false));
  }
  ctx.restore();
  // leaves and sparks caught in the storm
  for (let i = 0; i < 46; i++) {
    const a = r() * Math.PI * 2; if ((Math.sin(a) > 0) !== front) { r(); r(); continue; }
    const rr = 170 + r() * 300, x = cx + Math.cos(a) * rr, y = cy + Math.sin(a) * rr * 0.5 - Math.cos(a) * rr * 0.1;
    if (r() < 0.55) { ctx.save(); ctx.translate(x, y); ctx.rotate(a + 1.6); const lc = r() < 0.5 ? '#9ac860' : '#e8c060'; fillP(ctx, P(p => { p.moveTo(-9, 0); p.quadraticCurveTo(0, -6, 9, 0); p.quadraticCurveTo(0, 6, -9, 0); }), lc); strokeP(ctx, P(p => { p.moveTo(-8, 0); p.lineTo(8, 0); }), rgba('#3a5a2a', 0.6), 1); ctx.restore(); }
    else { const tl = 14 + r() * 26, ta = a + Math.PI / 2; ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = rgba('#ffe7a0', 0.9); ctx.lineWidth = 2.4; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x - Math.cos(ta) * tl, y - Math.sin(ta) * tl * 0.5); ctx.stroke(); ctx.restore(); }
  }
}
// Pim's magic bolts: rune circle + three crackling comets curving into the storm
function r3Bolts(ctx, r, sx, sy, targets) {
  ctx.save(); ctx.translate(sx, sy);
  ctx.globalCompositeOperation = 'lighter';
  for (const [rr, a, lw] of [[56, 0.55, 3], [44, 0.4, 2]]) { ctx.strokeStyle = rgba('#7ff4ff', a); ctx.lineWidth = lw; ctx.beginPath(); ctx.ellipse(0, 0, rr * 0.36, rr, 0, 0, 7); ctx.stroke(); }
  for (let k = 0; k < 12; k++) { const a = k / 12 * Math.PI * 2; ctx.save(); ctx.translate(Math.cos(a) * 18, Math.sin(a) * 50); ctx.rotate(a); ctx.fillStyle = rgba('#d8ffff', 0.85); ctx.fillRect(-1.5, -4, 3, 8); ctx.restore(); }
  r3Glow(ctx, 0, 0, 70, '#7ff4ff', 0.6);
  ctx.restore();
  for (const [tx, ty, bend] of targets) {
    const mx = (sx + tx) / 2 + bend[0], my = (sy + ty) / 2 + bend[1];
    const pts = []; for (let i = 0; i <= 22; i++) { const u = i / 22, x = (1 - u) * (1 - u) * sx + 2 * (1 - u) * u * mx + u * u * tx, y = (1 - u) * (1 - u) * sy + 2 * (1 - u) * u * my + u * u * ty; pts.push([x + (i && i < 22 ? (r() - 0.5) * 14 : 0), y + (i && i < 22 ? (r() - 0.5) * 14 : 0)]); }
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.lineJoin = 'round'; ctx.lineCap = 'round';
    ctx.filter = 'blur(6px)'; ctx.strokeStyle = rgba('#5ff0ff', 0.75); ctx.lineWidth = 16; ctx.stroke(polyP(pts, false));
    ctx.filter = 'none'; ctx.strokeStyle = '#c8ffff'; ctx.lineWidth = 4; ctx.stroke(polyP(pts, false)); ctx.strokeStyle = '#ffffff'; ctx.lineWidth = 1.6; ctx.stroke(polyP(pts, false));
    ctx.restore();
    r3Glow(ctx, tx, ty, 46, '#9ff8ff', 0.9);
    fillP(ctx, ellP(tx, ty, 7, 7), '#ffffff');
  }
}
function r3Impact(ctx, r, x, y, s, rot = 0) {
  r3Glow(ctx, x, y, 110 * s, '#ffd27a', 0.8);
  ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.globalCompositeOperation = 'lighter';
  const pts = []; for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2, rr = (i % 2 ? 16 : 52 + r() * 40) * s; pts.push([Math.cos(a) * rr, Math.sin(a) * rr * 0.75]); }
  fillP(ctx, polyP(pts), rgba('#ffe6a0', 0.9));
  const p2 = pts.map(([a, b]) => [a * 0.55, b * 0.55]); fillP(ctx, polyP(p2), '#ffffff');
  for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2 + r() * 0.5, r0 = 34 * s, r1 = (70 + r() * 40) * s, w = (3 + r() * 3) * s, ca = Math.cos(a), sa = Math.sin(a); fillP(ctx, polyP([[ca * r0 - sa * w, sa * r0 + ca * w], [ca * r1, sa * r1], [ca * r0 + sa * w, sa * r0 - ca * w]]), rgba('#fff4c8', 0.95)); }
  ctx.restore();
}
function r3Dmg(ctx, x, y, n, size, crit) {
  ctx.save(); ctx.translate(x, y); ctx.rotate(-0.08);
  if (crit) htext(ctx, 'CRITICAL', 0, -size * 0.82, { size: size * 0.36, weight: 900, fill: '#fff6d0', stroke: '#6a1a10', lw: 6, align: 'center', italic: true });
  htext(ctx, n, 0, 0, { size, weight: 900, fill: crit ? '#ffcf4a' : '#ffffff', stroke: crit ? '#7a1a10' : '#2a2440', lw: size * 0.16, align: 'center', italic: true });
  ctx.save(); ctx.globalAlpha = 0.5; htext(ctx, n, -1, -size * 0.06, { size, weight: 900, fill: crit ? '#fff4c0' : '#ffffff', align: 'center', italic: true }); ctx.restore();
  ctx.restore();
}


// ---------------- foreground + HUD ----------------
function r3Foreground(ctx, r) {
  // dark, soft fern fronds and grass partly out of frame (bottom corners) to frame the scene
  r3Layer(ctx, x => {
    const frond = (bx, by, len, a, side) => {
      const pts = []; for (let k = 0; k <= 14; k++) { const u = k / 14; pts.push([bx + Math.cos(a + u * 0.6 * side) * len * u, by + Math.sin(a + u * 0.6 * side) * len * u]); }
      r3Stroke(x, pts, '#08120f', 7, 1);
      for (let k = 1; k < 14; k++) { const u = k / 14, [px, py] = pts[k], aa = a + u * 0.6 * side; for (const sd of [-1, 1]) { const ll = Math.sin(u * Math.PI * 0.9 + 0.3) * 120 + 20, la = aa + sd * 1.0 + 0.25 * side; x.globalAlpha = 1; x.fillStyle = k % 3 ? '#0a1812' : '#0e2018'; x.beginPath(); x.ellipse(px + Math.cos(la) * ll * 0.5, py + Math.sin(la) * ll * 0.5, ll * 0.55, 11 + (1 - u) * 6, la, 0, 7); x.fill(); x.strokeStyle = 'rgba(150,170,100,0.35)'; x.lineWidth = 2; x.beginPath(); x.ellipse(px + Math.cos(la) * ll * 0.5, py + Math.sin(la) * ll * 0.5, ll * 0.55, 11 + (1 - u) * 6, la, Math.PI * 1.05, Math.PI * 1.85); x.stroke(); } }
    };
    frond(-40, 1120, 520, -0.7, 1); frond(-60, 990, 420, -0.22, 1);
    frond(1960, 1120, 520, Math.PI + 0.7, -1); frond(1990, 990, 420, Math.PI + 0.22, -1);
    // warm rim on the fronds from the sun
    x.globalCompositeOperation = 'source-atop'; const g = x.createLinearGradient(0, 700, 0, 1080); g.addColorStop(0, 'rgba(90,120,70,0.55)'); g.addColorStop(0.5, 'rgba(30,50,36,0.25)'); g.addColorStop(1, 'rgba(0,0,0,0)'); x.fillStyle = g; x.fillRect(0, 0, W, H);
  }, 1.5);
}
function r3Panel(ctx, x, y, w, h, rr = 14) {
  ctx.save();
  ctx.shadowColor = 'rgba(0,0,0,0.45)'; ctx.shadowBlur = 16; ctx.shadowOffsetY = 4;
  const g = ctx.createLinearGradient(0, y, 0, y + h); g.addColorStop(0, 'rgba(22,44,52,0.86)'); g.addColorStop(1, 'rgba(12,26,34,0.9)');
  ctx.fillStyle = g; ctx.fill(rrP(x, y, w, h, rr)); ctx.restore();
  strokeP(ctx, rrP(x, y, w, h, rr), '#c99a4a', 3); strokeP(ctx, rrP(x + 5, y + 5, w - 10, h - 10, rr - 4), rgba('#f6dc9a', 0.25), 1.5);
}
function r3Bar(ctx, x, y, w, h, frac, c0, c1, ghost) {
  // painted brush-stroke bar: dark socket, ragged painted fill, glossy streak, gold frame
  fillP(ctx, rrP(x, y, w, h, h / 2), '#0e1a20');
  if (ghost) fillP(ctx, rrP(x + 3, y + 3, (w - 6) * ghost, h - 6, (h - 6) / 2), '#f6e0b0');
  ctx.save(); ctx.clip(rrP(x + 3, y + 3, (w - 6) * frac, h - 6, (h - 6) / 2));
  const g = ctx.createLinearGradient(0, y, 0, y + h); g.addColorStop(0, c1); g.addColorStop(0.55, c0); g.addColorStop(1, mix(c0, '#000000', 0.35)); ctx.fillStyle = g; ctx.fillRect(x, y, w, h);
  const rb = RNG(Math.round(x + y)); for (let k = 0; k < 26; k++) r3Dab(ctx, x + rb() * w, y + 3 + rb() * (h - 6), 10 + rb() * 24, 1.2, 0, rb() < 0.5 ? c1 : mix(c0, '#000', 0.2), 0.45);
  ctx.globalAlpha = 0.65; fillP(ctx, rrP(x + 8, y + 4, w * frac - 20, Math.max(2, h * 0.22), 2), '#ffffff');
  ctx.restore(); ctx.globalAlpha = 1;
  // ragged painted end of the fill
  strokeP(ctx, rrP(x, y, w, h, h / 2), '#c99a4a', 2.5);
}
function r3Hud(ctx, r, HR) {
  const M = 32;
  const T = (str, x, y, o) => htext(ctx, str, x, y, Object.assign({ stroke: '#0a161c', lw: 6 }, o));
  // ---- player block: portrait + name + HP + spirit ----
  r3Panel(ctx, M + 50, M + 14, 560, 128, 20);
  // portrait: the real hero, zoomed onto her face
  const pc = [M + 70, M + 78];
  ctx.save(); ctx.shadowColor = 'rgba(0,0,0,0.5)'; ctx.shadowBlur = 14; fillP(ctx, ellP(pc[0], pc[1], 70, 70), '#13262e'); ctx.restore();
  ctx.save(); ctx.clip(ellP(pc[0], pc[1], 62, 62));
  const pg = ctx.createRadialGradient(pc[0] - 20, pc[1] - 30, 0, pc[0], pc[1], 80); pg.addColorStop(0, '#fff0c0'); pg.addColorStop(1, '#4a8a86'); ctx.fillStyle = pg; ctx.fillRect(pc[0] - 70, pc[1] - 70, 140, 140);
  ctx.translate(pc[0] - 18, pc[1] + 225); ctx.scale(1.35, 1.35); r3Hero(ctx, 0);
  ctx.restore();
  strokeP(ctx, ellP(pc[0], pc[1], 64, 64), '#7a5420', 8); strokeP(ctx, ellP(pc[0], pc[1], 64, 64), '#f0c460', 4); strokeP(ctx, ellP(pc[0], pc[1], 58, 58), rgba('#fff4c8', 0.5), 1.5);
  // little leaf ornaments on the frame
  for (const [a, s] of [[-2.3, 1], [-0.85, -1]]) { const lx = pc[0] + Math.cos(a) * 66, ly = pc[1] + Math.sin(a) * 66; r3Paint(ctx, P(p => { p.moveTo(lx, ly); p.quadraticCurveTo(lx + 14 * s, ly - 16, lx + 26 * s, ly - 6); p.quadraticCurveTo(lx + 12 * s, ly + 4, lx, ly); }), '#8ad070', '#3a7a4a', { line: '#1e4a34', lw: 1.5, d: 4 }); }
  // level badge on the portrait
  r3Paint(ctx, ellP(pc[0] + 48, pc[1] + 48, 22, 22), '#c8322e', '#7a1424', { line: '#f0c460', lw: 3, d: 6, hi: '#ff9a7a', hiW: 4 });
  T('23', pc[0] + 48, pc[1] + 57, { size: 24, weight: 900, align: 'center', lw: 4 });
  T('TAMSIN', M + 156, M + 54, { size: 30, weight: 900, fill: '#fff4dc' });
  T('of the Hollow Road', M + 290, M + 53, { size: 18, weight: 600, fill: '#cfe0d8', lw: 4 });
  r3Bar(ctx, M + 156, M + 66, 440, 32, 0.68, '#d8343a', '#ff8a6a', 0.77);
  T('HP', M + 170, M + 91, { size: 20, weight: 900, fill: '#ffe8d0', lw: 4 });
  T('1,306 / 1,920', M + 586, M + 92, { size: 21, weight: 800, fill: '#ffffff', align: 'right', lw: 5 });
  r3Bar(ctx, M + 156, M + 106, 340, 20, 0.82, '#24b6c0', '#9ff8ff');
  T('SP', M + 170, M + 122, { size: 15, weight: 900, fill: '#e0ffff', lw: 4 });
  // Pim's charge pips
  for (let k = 0; k < 3; k++) { const px = M + 518 + k * 26, py = M + 116; r3Glow(ctx, px, py, k < 2 ? 18 : 0.1, '#7ff4e0', 0.7); r3Paint(ctx, ellP(px, py, 9, 9), k < 2 ? '#d6fff6' : '#2a4a50', k < 2 ? '#6ad8d0' : '#18303a', { line: '#2a8a96', lw: 2, d: 4 }); }
  // ---- quest note: a pinned parchment scrap ----
  ctx.save(); ctx.translate(M + 8, 196); ctx.rotate(-0.02);
  ctx.save(); ctx.shadowColor = 'rgba(0,0,0,0.4)'; ctx.shadowBlur = 12; ctx.shadowOffsetY = 4;
  const note = polyP([[0, 4], [150, 0], [300, 6], [372, 2], [368, 96], [210, 100], [60, 96], [4, 100]]); fillP(ctx, note, '#efe0bc'); ctx.restore();
  ctx.save(); ctx.clip(note); const rn = RNG(77); for (let k = 0; k < 60; k++) r3Dab(ctx, rn() * 372, rn() * 100, 20 + rn() * 40, 3 + rn() * 5, 0, rn() < 0.5 ? '#e2cfa4' : '#f8ecd0', 0.5); ctx.globalAlpha = 1;
  const ng = ctx.createRadialGradient(186, 50, 60, 186, 50, 220); ng.addColorStop(0, 'rgba(0,0,0,0)'); ng.addColorStop(1, 'rgba(120,80,30,0.35)'); ctx.fillStyle = ng; ctx.fillRect(0, 0, 372, 100); ctx.restore();
  fillP(ctx, ellP(186, 8, 7, 7), '#b8322e'); fillP(ctx, ellP(184, 6, 2.5, 2.5), '#ffb0a0');
  htext(ctx, 'QUEST', 18, 32, { size: 17, weight: 900, fill: '#a8322a' });
  htext(ctx, 'Clear the Hollow Road', 86, 32, { size: 20, weight: 800, fill: '#3a2a1a' });
  r3Paint(ctx, rrP(18, 50, 22, 22, 4), '#f8ecd0', '#d8c49a', { line: '#6a4a2a', lw: 2, d: 3 });
  htext(ctx, 'Rout the bramble imps', 52, 68, { size: 18, weight: 600, fill: '#4a3a2a' });
  htext(ctx, '6 / 8', 352, 68, { size: 19, weight: 900, fill: '#2a6a5a', align: 'right' });
  strokeP(ctx, P(p => { p.moveTo(18, 84); p.lineTo(352, 82); }), rgba('#8a6a40', 0.35), 1.5);
  ctx.restore();
  // ---- combo counter + bonus meter (top right) ----
  const CX = W - M;
  ctx.save(); ctx.translate(CX - 10, 182); ctx.rotate(-0.05);
  r3Glow(ctx, -150, -50, 200, '#ff9a3a', 0.35);
  T('COMBO', -350, -128, { size: 24, weight: 900, fill: '#ffe2a0', italic: true, lw: 5 });
  ctx.save(); ctx.font = 'italic 900 156px "Inter", sans-serif';
  const g = ctx.createLinearGradient(0, -130, 0, 0); g.addColorStop(0, '#fff8d8'); g.addColorStop(0.45, '#ffd04a'); g.addColorStop(1, '#ff7a2a');
  ctx.textAlign = 'right'; ctx.lineJoin = 'round'; ctx.lineWidth = 16; ctx.strokeStyle = '#4a0e10'; ctx.strokeText('47', -150, 0); ctx.lineWidth = 6; ctx.strokeStyle = '#a02a1a'; ctx.strokeText('47', -150, 0); ctx.fillStyle = g; ctx.fillText('47', -150, 0); ctx.restore();
  T('HITS', -6, -6, { size: 64, weight: 900, fill: '#ffffff', italic: true, align: 'right', stroke: '#4a0e10', lw: 10 });
  // speed streaks behind the number
  for (let k = 0; k < 5; k++) strokeP(ctx, P(p => { p.moveTo(-430 - k * 10, -100 + k * 22); p.lineTo(-330 - k * 4, -100 + k * 22); }), rgba('#ffe2a0', 0.5 - k * 0.07), 4);
  ctx.restore();
  // bonus meter
  const bx = CX - 380, by = 214;
  r3Panel(ctx, bx, by, 380, 64, 14);
  T('STORM WALTZ', bx + 18, by + 28, { size: 20, weight: 900, fill: '#9ff8ff', italic: true, lw: 4 });
  T('BONUS x1.8', bx + 362, by + 28, { size: 20, weight: 900, fill: '#ffd04a', align: 'right', italic: true, lw: 4 });
  for (let k = 0; k < 6; k++) {
    const sx = bx + 18 + k * 58, f = Math.max(0, Math.min(1, 3.6 - k));
    fillP(ctx, polyP([[sx + 6, by + 38], [sx + 54, by + 38], [sx + 48, by + 52], [sx, by + 52]]), '#0a1418');
    if (f > 0) { ctx.save(); ctx.clip(polyP([[sx + 6, by + 38], [sx + 6 + 48 * f, by + 38], [sx + 48 * f, by + 52], [sx, by + 52]])); const sg = ctx.createLinearGradient(0, by + 38, 0, by + 52); sg.addColorStop(0, '#fff2a0'); sg.addColorStop(1, '#ff8a2a'); ctx.fillStyle = sg; ctx.fillRect(sx, by + 36, 60, 18); ctx.restore(); if (f < 1) r3Glow(ctx, sx + 4 + 48 * f, by + 45, 22, '#ffd04a', 0.9); }
    strokeP(ctx, polyP([[sx + 6, by + 38], [sx + 54, by + 38], [sx + 48, by + 52], [sx, by + 52]]), '#c99a4a', 1.5);
  }
  // ---- skill bar (bottom left) ----
  const icons = [['J', '#ffd04a', 'spin'], ['K', '#9ff8ff', 'bolt'], ['L', '#ff9a6a', 'dash'], ['1', '#ff6a7a', 'potion']];
  icons.forEach(([key, col, kind], k) => {
    const ix = M + 52 + k * 92, iy = H - M - 58;
    ctx.save(); ctx.shadowColor = 'rgba(0,0,0,0.5)'; ctx.shadowBlur = 10; fillP(ctx, ellP(ix, iy, 40, 40), '#13262e'); ctx.restore();
    const ig = ctx.createRadialGradient(ix - 10, iy - 14, 2, ix, iy, 40); ig.addColorStop(0, mix(col, '#ffffff', 0.4)); ig.addColorStop(1, mix(col, '#10242a', 0.7)); fillP(ctx, ellP(ix, iy, 34, 34), ig);
    ctx.save(); ctx.translate(ix, iy);
    if (kind === 'spin') { strokeP(ctx, P(p => p.arc(0, 0, 18, -2.6, 1.6)), '#fff8e0', 5); fillP(ctx, polyP([[14, 14], [24, 4], [4, 4]]), '#fff8e0'); strokeP(ctx, P(p => { p.moveTo(-10, 12); p.lineTo(12, -14); }), '#ffffff', 4); }
    if (kind === 'bolt') { fillP(ctx, polyP([[4, -22], [-12, 2], [0, 2], [-6, 22], [12, -4], [0, -4]]), '#ffffff'); }
    if (kind === 'dash') { for (let j = 0; j < 3; j++) strokeP(ctx, P(p => { p.moveTo(-20 + j * 6, -10 + j * 10); p.lineTo(4 + j * 6, -10 + j * 10); }), '#fff4e0', 4); fillP(ctx, polyP([[8, -18], [22, 0], [8, 18]]), '#fff4e0'); }
    if (kind === 'potion') { r3Paint(ctx, P(p => { p.moveTo(-6, -18); p.lineTo(6, -18); p.lineTo(6, -8); p.quadraticCurveTo(18, -2, 16, 8); p.quadraticCurveTo(14, 20, 0, 20); p.quadraticCurveTo(-14, 20, -16, 8); p.quadraticCurveTo(-18, -2, -6, -8); p.closePath(); }), '#ff5a6a', '#a0203a', { line: '#fff0e0', lw: 2, d: 5, hi: '#ffc0c0' }); }
    ctx.restore();
    if (k === 2) { ctx.save(); ctx.globalAlpha = 0.6; fillP(ctx, P(p => { p.moveTo(ix, iy); p.arc(ix, iy, 34, -Math.PI / 2, -Math.PI / 2 + Math.PI * 1.3); p.closePath(); }), '#0a1418'); ctx.restore(); T('2.1', ix, iy + 9, { size: 24, weight: 900, align: 'center', lw: 5 }); }
    strokeP(ctx, ellP(ix, iy, 36, 36), '#f0c460', 3.5);
    fillP(ctx, ellP(ix + 26, iy + 28, 14, 14), '#0e1a20'); strokeP(ctx, ellP(ix + 26, iy + 28, 14, 14), '#c99a4a', 2);
    T(key, ix + 26, iy + 35, { size: 17, weight: 900, align: 'center', lw: 3 });
    if (k === 3) T('x3', ix - 30, iy + 34, { size: 18, weight: 900, fill: '#ffe2c0', lw: 4 });
  });
  // ---- EXP bar (bottom centre) with level ----
  const ex = 520, ey = H - M - 26, ew = 880;
  T('LV 23', ex - 12, ey + 20, { size: 26, weight: 900, fill: '#ffe2a0', align: 'right', lw: 5 });
  fillP(ctx, rrP(ex, ey, ew, 16, 8), '#0e1a20');
  ctx.save(); ctx.clip(rrP(ex + 2, ey + 2, (ew - 4) * 0.74, 12, 6)); const xg = ctx.createLinearGradient(ex, 0, ex + ew, 0); xg.addColorStop(0, '#6ad070'); xg.addColorStop(1, '#e8f070'); ctx.fillStyle = xg; ctx.fillRect(ex, ey, ew, 16); ctx.globalAlpha = 0.6; fillP(ctx, rrP(ex + 6, ey + 3, ew * 0.74, 3, 1.5), '#ffffff'); ctx.restore();
  r3Glow(ctx, ex + ew * 0.74, ey + 8, 26, '#e8f070', 0.9);
  for (let k = 1; k < 10; k++) strokeP(ctx, P(p => { p.moveTo(ex + ew * k / 10, ey + 3); p.lineTo(ex + ew * k / 10, ey + 13); }), rgba('#0e1a20', 0.6), 2);
  strokeP(ctx, rrP(ex, ey, ew, 16, 8), '#c99a4a', 2.5);
  T('EXP  6,662 / 9,000', ex + ew, ey - 10, { size: 18, weight: 800, fill: '#e8f4d8', align: 'right', lw: 4 });
  T('+940', ex + ew * 0.74 - 6, ey - 10, { size: 18, weight: 900, fill: '#e8f070', align: 'right', lw: 4, italic: true });
  // ---- gold (bottom right) ----
  const gx = W - M, gy = H - M - 10;
  r3Panel(ctx, gx - 250, gy - 50, 250, 62, 16);
  for (let k = 0; k < 3; k++) { const cx = gx - 214 + k * 8, cy = gy - 18 - k * 6; r3Paint(ctx, ellP(cx, cy, 20, 20), '#ffd04a', '#c07a1a', { line: '#6a3a0a', lw: 2, d: 6, hi: '#fff6c0', hiW: 4 }); strokeP(ctx, ellP(cx, cy, 12, 12), rgba('#a06010', 0.7), 2); }
  T('2,486', gx - 20, gy - 4, { size: 34, weight: 900, fill: '#ffe08a', align: 'right', lw: 6 });
  T('+120', gx - 20, gy - 66, { size: 22, weight: 900, fill: '#ffe08a', align: 'right', lw: 5, italic: true });
}

GENRES['03'] = {
  draw(ctx) {
    const r = RNG(30303);
    r3Background(ctx, r); r3Mid(ctx, r); r3Ground(ctx, r);
    // grade: deepen everything away from the sun (cool teal shadows), so glows and the hero pop
    ctx.save(); ctx.globalCompositeOperation = 'multiply';
    const gr = ctx.createRadialGradient(380, -60, 80, 380, -60, 1900); gr.addColorStop(0, '#ffffff'); gr.addColorStop(0.35, '#d8e4dc'); gr.addColorStop(0.7, '#86a4a4'); gr.addColorStop(1, '#4e6a72');
    ctx.fillStyle = gr; ctx.fillRect(0, 0, W, H);
    const gb = ctx.createLinearGradient(0, 760, 0, H); gb.addColorStop(0, '#ffffff'); gb.addColorStop(1, '#7a8e98'); ctx.fillStyle = gb; ctx.fillRect(0, 760, W, H - 760);
    ctx.restore();
    r3Shafts(ctx, r);
    r3Glow(ctx, 1530, 740, 200, '#ffb850', 0.6); fillP(ctx, rrP(1512, 720, 36, 40, 4), '#ffe2a0'); fillP(ctx, rrP(1520, 728, 20, 24, 3), '#fffbe8');
    ctx.save(); ctx.translate(870, 900); ctx.scale(1, 0.22); r3Glow(ctx, 0, 0, 520, '#8ff0e0', 0.35); r3Glow(ctx, 0, 0, 300, '#ffd890', 0.3); ctx.restore();
    // the spin's wind whips a ring of dust and leaves off the road
    ctx.save();
    ctx.restore();
    r3Layer(ctx, x => { x.lineCap = 'round'; for (let i = 0; i < 70; i++) { const a = r() * Math.PI * 2, rr = 190 + r() * 180, len = 0.25 + r() * 0.4, lift = r() * 50; x.strokeStyle = rgba(r() < 0.6 ? '#f0e2bc' : '#c8b890', 0.08 + r() * 0.12); x.lineWidth = 6 + r() * 14; x.beginPath(); for (let k = 0; k <= 10; k++) { const aa = a + len * k / 10; const px = 870 + Math.cos(aa) * rr, py = 905 + Math.sin(aa) * rr * 0.13 - lift * (k / 10); k ? x.lineTo(px, py) : x.moveTo(px, py); } x.stroke(); } }, 6);
    for (let i = 0; i < 22; i++) { const a = r() * Math.PI * 2, rr = 220 + r() * 160, x = 870 + Math.cos(a) * rr, y = 890 + Math.sin(a) * rr * 0.14 - r() * 90; ctx.save(); ctx.translate(x, y); ctx.rotate(r() * 6); fillP(ctx, P(p => { p.moveTo(-8, 0); p.quadraticCurveTo(0, -5, 8, 0); p.quadraticCurveTo(0, 5, -8, 0); }), r() < 0.5 ? '#c8a050' : '#8aa850'); ctx.restore(); }
    const HX = 900, HY = 540, HR = -0.5, HS = 1.3;
    const SX = 850, SY = 449, SRX = 515, SRY = 200, SROT = -0.26; // spin centre + slash ellipse (head meets the sword tip)
    // contact shadows on the road (soft; airborne bodies cast small faint shadows)
    for (const [x, y, rx, a] of [[880, 900, 170, 0.35], [1270, 880, 80, 0.2], [1380, 900, 120, 0.22], [1080, 930, 70, 0.3], [560, 940, 90, 0.25]]) { ctx.save(); ctx.translate(x, y); ctx.scale(1, 0.18); const g = ctx.createRadialGradient(0, 0, 0, 0, 0, rx); g.addColorStop(0, rgba('#14302c', a)); g.addColorStop(1, rgba('#14302c', 0)); ctx.fillStyle = g; ctx.fillRect(-rx, -rx, rx * 2, rx * 2); ctx.restore(); }
    // storm + slash behind her
    r3Storm(ctx, r, SX, SY, false);
    const SL = ['#ff6a10', '#ffbe30', '#fff8e0'];
    r3Crescent(ctx, SX, SY, SRX, SRY, SROT, -1.72 * Math.PI, 0, 74, -Math.PI, 0, SL); // back half = top of the ring (sin < 0)
    // enemies behind the spin
    r3Imp(ctx, 1235, 245, 2.2, 1.15);
    r3Boar(ctx, 1400, 560, 0.55, 1.0);
    // afterimages of the spin (cool tint)
    const hl = document.createElement('canvas'); hl.width = W; hl.height = H; const hx = hl.getContext('2d');
    hx.translate(HX, HY); hx.rotate(HR); hx.scale(HS, HS); r3Hero(hx, HR); hx.setTransform(1, 0, 0, 1, 0, 0);
    hx.globalCompositeOperation = 'source-atop';
    const tint = document.createElement('canvas'); tint.width = W; tint.height = H; const tx = tint.getContext('2d'); tx.drawImage(hl, 0, 0); tx.globalCompositeOperation = 'source-in'; tx.fillStyle = '#7ff4ff'; tx.fillRect(0, 0, W, H);
    for (const [da, al] of [[-0.75, 0.12], [-0.42, 0.22]]) { ctx.save(); ctx.globalAlpha = al; ctx.globalCompositeOperation = 'lighter'; ctx.translate(SX, SY); ctx.rotate(da); ctx.translate(-SX, -SY); ctx.drawImage(tint, 0, 0); ctx.restore(); }
    ctx.drawImage(hl, 0, 0);
    // rim lights on her silhouette: warm sun from the upper left, cool storm light from the lower right
    for (const [dx, dy, col, al] of [[5, 5, '#fff0b8', 0.85], [-4, -4, '#7ff4ff', 0.6]]) {
      const rc = document.createElement('canvas'); rc.width = W; rc.height = H; const rx = rc.getContext('2d');
      rx.drawImage(hl, 0, 0); rx.globalCompositeOperation = 'source-in'; rx.fillStyle = col; rx.fillRect(0, 0, W, H);
      rx.globalCompositeOperation = 'destination-out'; rx.drawImage(hl, dx, dy);
      ctx.save(); ctx.globalAlpha = al; ctx.drawImage(rc, 0, 0); ctx.restore();
    }
    // slash + storm in front of her
    r3Crescent(ctx, SX, SY, SRX, SRY, SROT, -1.72 * Math.PI, 0, 74, -1.72 * Math.PI, -Math.PI, SL);
    r3Storm(ctx, r, SX, SY, true);
    r3Imp(ctx, 1090, 770, -0.7, 1.05);
    r3Bandit(ctx, 520, 640, -0.95, 1.05);
    r3Bolts(ctx, r, 640, 300, [[760, 330, [0, -80]], [700, 470, [-30, 40]], [820, 260, [20, -90]]]);
    r3Pim(ctx, 580, 300);
    r3Impact(ctx, r, 1335, 330, 0.7, 0.3); r3Impact(ctx, r, 1330, 520, 1.1, -0.2); r3Impact(ctx, r, 1060, 720, 0.8, 0.5); r3Impact(ctx, r, 590, 600, 0.8, 0.1);
    r3Dmg(ctx, 1150, 150, '128', 56); r3Dmg(ctx, 1500, 450, '412', 84, true); r3Dmg(ctx, 1150, 660, '96', 50); r3Dmg(ctx, 470, 520, '133', 54);
    r3Foreground(ctx, r);
    // vignette
    ctx.save(); const vg = ctx.createRadialGradient(W / 2, H / 2, 500, W / 2, H / 2, 1150); vg.addColorStop(0, 'rgba(10,24,30,0)'); vg.addColorStop(1, 'rgba(10,24,30,0.45)'); ctx.fillStyle = vg; ctx.fillRect(0, 0, W, H); ctx.restore();
    r3Hud(ctx, r, HR);
    r3Posterize(ctx, R3STEP);
  },
};
