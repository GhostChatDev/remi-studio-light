// Shared helpers for the genre pictures. Everything is drawn with code.
const W = 1920, H = 1080;
const GENRES = {};

function RNG(seed) {
  let s = seed >>> 0;
  return () => {
    s = (s + 0x6D2B79F5) >>> 0;
    let t = s;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

// ---------- colour ----------
const _cc = {};
function c32(hex) { // '#rrggbb' -> 0xAABBGGRR (little endian ImageData)
  if (typeof hex === 'number') return hex;
  if (_cc[hex] !== undefined) return _cc[hex];
  const h = hex.replace('#', '');
  const r = parseInt(h.slice(0, 2), 16), g = parseInt(h.slice(2, 4), 16), b = parseInt(h.slice(4, 6), 16);
  return (_cc[hex] = ((255 << 24) | (b << 16) | (g << 8) | r) >>> 0);
}
function rgbOf(hex) { const h = hex.replace('#', ''); return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)]; }
function hexOf(r, g, b) { return '#' + [r, g, b].map(v => Math.max(0, Math.min(255, Math.round(v))).toString(16).padStart(2, '0')).join(''); }
function mix(a, b, t) { const A = rgbOf(a), B = rgbOf(b); return hexOf(A[0] + (B[0] - A[0]) * t, A[1] + (B[1] - A[1]) * t, A[2] + (B[2] - A[2]) * t); }
function rgba(hex, a) { const [r, g, b] = rgbOf(hex); return `rgba(${r},${g},${b},${a})`; }

// ---------- pixel buffer (for pixel-art styles: no anti-aliasing anywhere) ----------
const BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]];
class PB {
  constructor(w, h) { this.w = w; this.h = h; this.d = new Uint32Array(w * h); }
  px(x, y, col) { x = Math.floor(x); y = Math.floor(y); if (x < 0 || y < 0 || x >= this.w || y >= this.h) return; this.d[y * this.w + x] = c32(col); }
  get(x, y) { if (x < 0 || y < 0 || x >= this.w || y >= this.h) return 0; return this.d[y * this.w + x]; }
  rect(x, y, w, h, col) { x = Math.round(x); y = Math.round(y); const c = c32(col); for (let j = Math.max(0, y); j < Math.min(this.h, y + h); j++) for (let i = Math.max(0, x); i < Math.min(this.w, x + w); i++) this.d[j * this.w + i] = c; }
  fill(col) { this.d.fill(c32(col)); }
  disc(cx, cy, r, col) { this.ell(cx, cy, r, r, col); }
  ell(cx, cy, rx, ry, col) {
    const c = c32(col);
    for (let y = Math.floor(cy - ry); y <= Math.ceil(cy + ry); y++) for (let x = Math.floor(cx - rx); x <= Math.ceil(cx + rx); x++) {
      const dx = (x + 0.5 - cx) / rx, dy = (y + 0.5 - cy) / ry;
      if (dx * dx + dy * dy <= 1) { if (x >= 0 && y >= 0 && x < this.w && y < this.h) this.d[y * this.w + x] = c; }
    }
  }
  ring(cx, cy, r, col, th = 1) {
    const c = c32(col);
    for (let y = Math.floor(cy - r - 1); y <= Math.ceil(cy + r + 1); y++) for (let x = Math.floor(cx - r - 1); x <= Math.ceil(cx + r + 1); x++) {
      const d = Math.hypot(x + 0.5 - cx, y + 0.5 - cy);
      if (d <= r && d > r - th) this.px(x, y, c);
    }
  }
  poly(pts, col) {
    const c = c32(col);
    let minX = 1e9, maxX = -1e9, minY = 1e9, maxY = -1e9;
    for (const [x, y] of pts) { minX = Math.min(minX, x); maxX = Math.max(maxX, x); minY = Math.min(minY, y); maxY = Math.max(maxY, y); }
    for (let y = Math.floor(minY); y <= Math.ceil(maxY); y++) for (let x = Math.floor(minX); x <= Math.ceil(maxX); x++) {
      const px = x + 0.5, py = y + 0.5; let ins = false;
      for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) {
        const [xi, yi] = pts[i], [xj, yj] = pts[j];
        if ((yi > py) !== (yj > py) && px < (xj - xi) * (py - yi) / (yj - yi) + xi) ins = !ins;
      }
      if (ins) this.px(x, y, c);
    }
  }
  line(x0, y0, x1, y1, col) {
    x0 = Math.round(x0); y0 = Math.round(y0); x1 = Math.round(x1); y1 = Math.round(y1);
    const dx = Math.abs(x1 - x0), sx = x0 < x1 ? 1 : -1, dy = -Math.abs(y1 - y0), sy = y0 < y1 ? 1 : -1;
    let err = dx + dy;
    for (;;) { this.px(x0, y0, col); if (x0 === x1 && y0 === y1) break; const e2 = 2 * err; if (e2 >= dy) { err += dy; x0 += sx; } if (e2 <= dx) { err += dx; y0 += sy; } }
  }
  // ordered dither between two colours. t in 0..1 = share of col2
  dith(x, y, w, h, col1, col2, t) {
    const a = c32(col1), b = c32(col2);
    for (let j = y; j < y + h; j++) for (let i = x; i < x + w; i++) {
      if (i < 0 || j < 0 || i >= this.w || j >= this.h) continue;
      this.d[j * this.w + i] = (BAYER[j & 3][i & 3] + 0.5) / 16 < t ? b : a;
    }
  }
  // vertical gradient through a list of colours, dithered between bands
  vgrad(x, y, w, h, cols) {
    const n = cols.length - 1;
    for (let j = 0; j < h; j++) {
      const f = j / Math.max(1, h - 1) * n, k = Math.min(n - 1, Math.floor(f)), t = f - k;
      const a = c32(cols[k]), b = c32(cols[k + 1]);
      for (let i = x; i < x + w; i++) { const yy = y + j; if (i < 0 || yy < 0 || i >= this.w || yy >= this.h) continue; this.d[yy * this.w + i] = (BAYER[yy & 3][i & 3] + 0.5) / 16 < t ? b : a; }
    }
  }
  draw(o, ox = 0, oy = 0) {
    for (let j = 0; j < o.h; j++) for (let i = 0; i < o.w; i++) { const v = o.d[j * o.w + i]; if (v) { const x = i + ox, y = j + oy; if (x >= 0 && y >= 0 && x < this.w && y < this.h) this.d[y * this.w + x] = v; } }
  }
  // 1 px outline around opaque pixels. colFn(neighbourColour32) -> colour (selective outline) or a fixed colour
  outline(col, diag = false) {
    const out = new PB(this.w, this.h); out.d.set(this.d);
    const fn = typeof col === 'function' ? col : () => c32(col);
    const N = diag ? [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [-1, -1], [1, -1], [-1, 1]] : [[1, 0], [-1, 0], [0, 1], [0, -1]];
    for (let y = 0; y < this.h; y++) for (let x = 0; x < this.w; x++) {
      if (this.d[y * this.w + x]) continue;
      for (const [dx, dy] of N) { const v = this.get(x + dx, y + dy); if (v) { out.d[y * this.w + x] = c32(fn(v)); break; } }
    }
    return out;
  }
  toCanvas() {
    const c = document.createElement('canvas'); c.width = this.w; c.height = this.h;
    const x = c.getContext('2d'); const id = x.createImageData(this.w, this.h);
    new Uint32Array(id.data.buffer).set(this.d); x.putImageData(id, 0, 0); return c;
  }
  // put on the 1920x1080 screen with nearest-neighbour scaling
  present(ctx) {
    const s = Math.floor(Math.min(W / this.w, H / this.h));
    ctx.imageSmoothingEnabled = false;
    ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, H);
    ctx.drawImage(this.toCanvas(), (W - this.w * s) / 2, (H - this.h * s) / 2, this.w * s, this.h * s);
  }
  countColours() { const s = new Set(); for (const v of this.d) if (v) s.add(v); return s.size; }
}
// colour32 -> hex
function hex32(v) { return hexOf(v & 255, (v >> 8) & 255, (v >> 16) & 255); }

// ---------- tiny pixel font (3x5, plus a 5x7 for bigger HUD words) ----------
const F3 = {
  'A': '010101111101101', 'B': '110101110101110', 'C': '011100100100011', 'D': '110101101101110', 'E': '111100110100111',
  'F': '111100110100100', 'G': '011100101101011', 'H': '101101111101101', 'I': '111010010010111', 'J': '001001001101010',
  'K': '101101110101101', 'L': '100100100100111', 'M': '101111111101101', 'N': '110101101101101', 'O': '010101101101010',
  'P': '110101110100100', 'Q': '010101101110011', 'R': '110101110101101', 'S': '011100010001110', 'T': '111010010010010',
  'U': '101101101101111', 'V': '101101101101010', 'W': '101101111111101', 'X': '101101010101101', 'Y': '101101010010010',
  'Z': '111001010100111', '0': '111101101101111', '1': '010110010010111', '2': '110001010100111', '3': '110001010001110',
  '4': '101101111001001', '5': '111100110001110', '6': '011100111101111', '7': '111001010010010', '8': '111101111101111',
  '9': '111101111001110', ':': '000010000010000', '/': '001001010100100', '-': '000000111000000', '.': '000000000000010',
  'x': '000101010101000', '+': '000010111010000', '!': '010010010000010', ' ': '000000000000000', '%': '101001010100101',
  '\'': '010010000000000', '?': '110001010000010', '<': '001010100010001', '>': '100010001010100', '=': '000111000111000',
};
function ptext(pb, str, x, y, col, scale = 1, shadow) {
  let cx = x;
  for (const ch of str.toUpperCase()) {
    const g = F3[ch] || F3[' '];
    for (let j = 0; j < 5; j++) for (let i = 0; i < 3; i++) if (g[j * 3 + i] === '1') {
      if (shadow) pb.rect(cx + i * scale + scale, y + j * scale + scale, scale, scale, shadow);
      pb.rect(cx + i * scale, y + j * scale, scale, scale, col);
    }
    cx += 4 * scale;
  }
  return cx;
}
function ptextW(str, scale = 1) { return str.length * 4 * scale - scale; }

// ---------- HD helpers ----------
function P(fn) { const p = new Path2D(); fn(p); return p; }
function ellP(x, y, rx, ry, rot = 0) { return P(p => p.ellipse(x, y, rx, ry, rot, 0, Math.PI * 2)); }
function rrP(x, y, w, h, r) { return P(p => p.roundRect(x, y, w, h, r)); }
function polyP(pts, close = true) { return P(p => { p.moveTo(pts[0][0], pts[0][1]); for (let i = 1; i < pts.length; i++) p.lineTo(pts[i][0], pts[i][1]); if (close) p.closePath(); }); }
// smooth closed blob through points (Catmull-Rom -> bezier)
function blobP(pts, close = true) {
  return P(p => {
    const n = pts.length; const g = i => pts[(i + n) % n];
    p.moveTo(pts[0][0], pts[0][1]);
    const last = close ? n : n - 1;
    for (let i = 0; i < last; i++) {
      const p0 = close ? g(i - 1) : pts[Math.max(0, i - 1)], p1 = g(i), p2 = close ? g(i + 1) : pts[Math.min(n - 1, i + 1)], p3 = close ? g(i + 2) : pts[Math.min(n - 1, i + 2)];
      p.bezierCurveTo(p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6, p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6, p2[0], p2[1]);
    }
    if (close) p.closePath();
  });
}
// Cel-shaded shape: fill, a shadow crescent on the side away from a top-left light, outline.
function cel(ctx, path, fill, shade, line, lw, off = 0.0, dx = -14, dy = -14) {
  ctx.save();
  ctx.fillStyle = shade || fill; ctx.fill(path);
  if (shade) {
    ctx.save(); ctx.clip(path); ctx.translate(dx, dy); ctx.fillStyle = fill; ctx.fill(path); ctx.restore();
  }
  if (line && lw) { ctx.lineJoin = 'round'; ctx.lineCap = 'round'; ctx.lineWidth = lw; ctx.strokeStyle = line; ctx.stroke(path); }
  ctx.restore();
}
function strokeP(ctx, path, col, lw) { ctx.save(); ctx.lineJoin = 'round'; ctx.lineCap = 'round'; ctx.strokeStyle = col; ctx.lineWidth = lw; ctx.stroke(path); ctx.restore(); }
function fillP(ctx, path, col) { ctx.fillStyle = col; ctx.fill(path); }
function vgradFill(ctx, x, y, w, h, stops) {
  const g = ctx.createLinearGradient(0, y, 0, y + h);
  stops.forEach((s, i) => g.addColorStop(Array.isArray(s) ? s[0] : i / (stops.length - 1), Array.isArray(s) ? s[1] : s));
  ctx.fillStyle = g; ctx.fillRect(x, y, w, h);
}
// paper / grain texture: low-frequency noise, cheap for PNG size
function grainCanvas(seed, w = 480, h = 270, amp = 1) {
  const r = RNG(seed); const c = document.createElement('canvas'); c.width = w; c.height = h;
  const x = c.getContext('2d'); const id = x.createImageData(w, h);
  for (let i = 0; i < w * h; i++) { const v = 128 + (r() - 0.5) * 255 * amp; id.data[i * 4] = id.data[i * 4 + 1] = id.data[i * 4 + 2] = v; id.data[i * 4 + 3] = 255; }
  x.putImageData(id, 0, 0); return c;
}
function overlayGrain(ctx, seed, alpha, mode = 'overlay', w = 480, h = 270) {
  ctx.save(); ctx.globalAlpha = alpha; ctx.globalCompositeOperation = mode; ctx.imageSmoothingEnabled = true;
  ctx.drawImage(grainCanvas(seed, w, h), 0, 0, W, H); ctx.restore();
}
// HD text with outline
function htext(ctx, str, x, y, { size = 40, font = 'Inter', weight = 800, fill = '#fff', stroke = null, lw = 0, align = 'left', base = 'alphabetic', italic = false } = {}) {
  ctx.save(); ctx.font = `${italic ? 'italic ' : ''}${weight} ${size}px "${font}", sans-serif`; ctx.textAlign = align; ctx.textBaseline = base;
  if (stroke) { ctx.lineJoin = 'round'; ctx.lineWidth = lw; ctx.strokeStyle = stroke; ctx.strokeText(str, x, y); }
  ctx.fillStyle = fill; ctx.fillText(str, x, y); ctx.restore();
}
function star(cx, cy, r1, r2, n = 5, rot = -Math.PI / 2) { const pts = []; for (let i = 0; i < n * 2; i++) { const a = rot + i * Math.PI / n, r = i % 2 ? r2 : r1; pts.push([cx + Math.cos(a) * r, cy + Math.sin(a) * r]); } return pts; }
// snap every opaque pixel to the nearest colour of a fixed palette (keeps pixel art honest)
PB.prototype.snap = function (pal) {
  const P = pal.map(h => [c32(h), ...rgbOf(h)]); const cache = new Map();
  for (let i = 0; i < this.d.length; i++) {
    const v = this.d[i]; if (!v) continue;
    let o = cache.get(v);
    if (o === undefined) {
      const r = v & 255, g = (v >> 8) & 255, b = (v >> 16) & 255; let best = 1e12;
      for (const [cv, R, G, B] of P) { const d = 2 * (r - R) ** 2 + 4 * (g - G) ** 2 + 3 * (b - B) ** 2; if (d < best) { best = d; o = cv; } }
      cache.set(v, o);
    }
    this.d[i] = o;
  }
  return this;
};
// draw another buffer through a checkerboard (fake 50% transparency, the pixel way)
PB.prototype.drawChecker = function (o, ox = 0, oy = 0, phase = 0) {
  for (let j = 0; j < o.h; j++) for (let i = 0; i < o.w; i++) { const v = o.d[j * o.w + i]; if (v && ((i + j + phase) & 1)) this.px(i + ox, j + oy, v); }
};
// rim light: lighten opaque pixels whose neighbour toward the light (dx,dy) is empty
PB.prototype.rim = function (fn, dx = -1, dy = -1, onlyIf) {
  const src = new Uint32Array(this.d);
  for (let y = 0; y < this.h; y++) for (let x = 0; x < this.w; x++) {
    const v = src[y * this.w + x]; if (!v) continue;
    const nx = x + dx, ny = y + dy;
    const e = (nx < 0 || ny < 0 || nx >= this.w || ny >= this.h) ? 0 : src[ny * this.w + nx];
    if (!e && (!onlyIf || onlyIf(v))) this.d[y * this.w + x] = c32(fn(hex32(v)));
  }
  return this;
};
// pixel glow: blend toward a colour in up to 3 hard steps inside radius (snap afterwards)
PB.prototype.glow = function (cx, cy, r, col, str = 0.6, steps = 3) {
  for (let y = Math.floor(cy - r); y <= cy + r; y++) for (let x = Math.floor(cx - r); x <= cx + r; x++) {
    if (x < 0 || y < 0 || x >= this.w || y >= this.h) continue;
    const d = Math.hypot(x + 0.5 - cx, y + 0.5 - cy) / r; if (d > 1) continue;
    let t = (1 - d) * str; t = Math.ceil(t * steps) / steps * str;
    // dither the step edge a little
    const th = (BAYER[y & 3][x & 3] + 0.5) / 16; const raw = (1 - d) * steps; const k = Math.floor(raw) + (raw - Math.floor(raw) > th ? 1 : 0);
    const tt = Math.min(1, k / steps) * str; if (tt <= 0) continue;
    const v = this.d[y * this.w + x]; if (!v) continue;
    this.d[y * this.w + x] = c32(mix(hex32(v), col, tt));
  }
  return this;
};
// dithered pixel glow using fixed ramp colours (no colour mixing): ramp[0] outer band ... ramp[n-1] inner band
PB.prototype.glowD = function (cx, cy, r, ramp, dens = 0.5, onlyOn) {
  const n = ramp.length;
  for (let y = Math.floor(cy - r); y <= cy + r; y++) for (let x = Math.floor(cx - r); x <= cx + r; x++) {
    if (x < 0 || y < 0 || x >= this.w || y >= this.h) continue;
    const d = Math.hypot(x + 0.5 - cx, y + 0.5 - cy) / r; if (d > 1) continue;
    const v = this.d[y * this.w + x]; if (!v) continue; if (onlyOn && !onlyOn(v)) continue;
    const k = Math.min(n - 1, Math.floor((1 - d) * n));
    const den = dens * (0.35 + 0.65 * ((1 - d) * n - k));
    if ((BAYER[y & 3][x & 3] + 0.5) / 16 < Math.max(den, dens * 0.4)) this.d[y * this.w + x] = c32(ramp[k]);
  }
  return this;
};
// capsule path (limb) between two points
function capP(x1, y1, x2, y2, r1, r2 = r1) {
  const a = Math.atan2(y2 - y1, x2 - x1);
  return P(p => { p.arc(x1, y1, r1, a + Math.PI / 2, a - Math.PI / 2); p.arc(x2, y2, r2, a - Math.PI / 2, a + Math.PI / 2); p.closePath(); });
}
// "pre-rendered 3D" look: 3 flat bands from a fixed top-left light + small specular, edges softened a touch
function band3(ctx, path, dark, mid, light, d1 = 10, d2 = 28, spec = null, soft = 1.2) {
  ctx.save(); ctx.clip(path);
  ctx.fillStyle = dark; ctx.fill(path);
  if (soft) ctx.filter = `blur(${soft}px)`;
  ctx.save(); ctx.translate(-d1, -d1 * 1.1); ctx.fillStyle = mid; ctx.fill(path); ctx.restore();
  ctx.save(); ctx.translate(-d2, -d2 * 1.1); ctx.fillStyle = light; ctx.fill(path); ctx.restore();
  ctx.filter = 'none';
  if (spec) { ctx.fillStyle = spec[0]; ctx.beginPath(); ctx.ellipse(spec[1], spec[2], spec[3], spec[4] || spec[3], spec[5] || 0, 0, 7); ctx.fill(); }
  ctx.restore();
}
// draw a group of shapes as ONE silhouette with a rim light on the light side (top-left by default)
function silGroup(ctx, drawFn, fill = '#0a0a0f', rim = '#ffb070', d = 4, dy = d) {
  const a = document.createElement('canvas'); a.width = W; a.height = H; const ax = a.getContext('2d');
  ax.fillStyle = '#000'; ax.strokeStyle = '#000'; drawFn(ax);
  const b = document.createElement('canvas'); b.width = W; b.height = H; const bx = b.getContext('2d');
  bx.drawImage(a, 0, 0); bx.globalCompositeOperation = 'source-in'; bx.fillStyle = rim; bx.fillRect(0, 0, W, H);
  const c = document.createElement('canvas'); c.width = W; c.height = H; const cx = c.getContext('2d');
  cx.drawImage(a, d, dy); cx.globalCompositeOperation = 'source-in'; cx.fillStyle = fill; cx.fillRect(0, 0, W, H);
  bx.globalCompositeOperation = 'source-atop'; bx.drawImage(c, 0, 0);
  ctx.drawImage(b, 0, 0);
}
// reduce colour precision a little (keeps big painterly PNGs under the size budget); ordered dither hides banding
function posterize(ctx, step) {
  const id = ctx.getImageData(0, 0, W, H), d = id.data;
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const i = (y * W + x) * 4, t = 0;
    for (let c = 0; c < 3; c++) d[i + c] = Math.max(0, Math.min(255, Math.round((d[i + c] + t) / step) * step));
  }
  ctx.putImageData(id, 0, 0);
}
