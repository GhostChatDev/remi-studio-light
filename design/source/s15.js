// 15 Papercraft — layered cut paper: every layer casts a soft drop shadow (light top-left), slightly rough cut edges,
// paper fibre texture, a few folds. Shared scene: wanderer + lantern + fox on a dusk hill, ruined tower right, moon top-left.
GENRES['15'] = {
  draw(ctx) {
    const MAIN = ctx;
    const r = RNG(1515);
    // ---------- palette (each material a small ramp; label swatches come from here) ----------
    const C = {
      sky0: '#2b2d5c', sky1: '#45407a', sky2: '#7a5a92', sky3: '#c87f8e', sky4: '#f0b38c',
      far: '#8a6f9e', mid: '#5f5a8e', near: '#3f4a74',
      grass: '#4f7a5a', grassD: '#3c6249', grassL: '#6f9a64',
      stone: '#8e8aa6', stoneD: '#6c6888', stoneL: '#aeaac2',
      cloak: '#c9483e', cloakD: '#9e3434', scarf: '#e8c25a', skin: '#f2c9a0', boot: '#4a3a3a',
      fox: '#e8833a', foxD: '#c0642a', cream: '#f6ecd8', lamp: '#ffd36a', moon: '#f6e6b8', ink: '#2a2440',
    };
    // ---------- helpers (own) ----------
    // jittered cut edge: subdivide every edge and nudge points sideways
    function rough(pts, amp = 1.8, seg = 12, close = true) {
      const out = []; const n = pts.length; const last = close ? n : n - 1;
      for (let i = 0; i < last; i++) {
        const [x1, y1] = pts[i], [x2, y2] = pts[(i + 1) % n];
        const len = Math.hypot(x2 - x1, y2 - y1), k = Math.max(1, Math.round(len / seg));
        const nx = -(y2 - y1) / (len || 1), ny = (x2 - x1) / (len || 1);
        for (let j = 0; j < k; j++) { const t = j / k, a = j === 0 ? 0 : (r() - 0.5) * 2 * amp; out.push([x1 + (x2 - x1) * t + nx * a, y1 + (y2 - y1) * t + ny * a]); }
      }
      if (!close) out.push(pts[n - 1]);
      return polyP(out, close);
    }
    const circ = (cx, cy, rx, ry = rx, n = 40, a0 = 0, a1 = Math.PI * 2) => { const p = []; for (let i = 0; i < n; i++) { const a = a0 + (a1 - a0) * i / n; p.push([cx + Math.cos(a) * rx, cy + Math.sin(a) * ry]); } return p; };
    // a paper layer: soft drop shadow down-right, then the flat fill
    function layer(path, col, d = 6) {
      ctx.save();
      ctx.shadowColor = 'rgba(22,14,40,0.5)'; ctx.shadowBlur = d * 2.2; ctx.shadowOffsetX = d * 0.7; ctx.shadowOffsetY = d;
      ctx.fillStyle = col; ctx.fill(path); ctx.restore();
    }
    // a fold: darken the part of the shape on one side of the line (x1,y1)-(x2,y2), with a light crease
    function fold(path, x1, y1, x2, y2, side = 1, dark = 0.12) {
      const dx = x2 - x1, dy = y2 - y1, nx = -dy * side, ny = dx * side, L = 3000 / Math.hypot(dx, dy);
      ctx.save(); ctx.clip(path);
      ctx.fillStyle = `rgba(20,10,40,${dark})`;
      ctx.beginPath(); ctx.moveTo(x1 - dx * L, y1 - dy * L); ctx.lineTo(x2 + dx * L, y2 + dy * L); ctx.lineTo(x2 + dx * L + nx * L, y2 + dy * L + ny * L); ctx.lineTo(x1 - dx * L + nx * L, y1 - dy * L + ny * L); ctx.fill();
      ctx.strokeStyle = 'rgba(255,250,235,0.35)'; ctx.lineWidth = 1.5; ctx.beginPath(); ctx.moveTo(x1 - dx * L, y1 - dy * L); ctx.lineTo(x2 + dx * L, y2 + dy * L); ctx.stroke();
      ctx.restore();
    }
    const gy = x => 830 - 80 * Math.exp(-(((x - 760) / 520) ** 2)) - 60 * Math.exp(-(((x - 1480) / 300) ** 2));
    const ridge = (f, step = 30, bottom = H + 20) => { const p = [[-20, bottom]]; for (let x = -20; x <= W + 20; x += step) p.push([x, f(x)]); p.push([W + 20, bottom]); return p; };

    // ---------- sky: horizontal paper strips, darkest on top ----------
    ctx.fillStyle = C.sky0; ctx.fillRect(0, 0, W, H);
    const bands = [[C.sky1, 250, 0.004], [C.sky2, 390, 0.005], [C.sky3, 480, 0.0035], [C.sky4, 560, 0.006]];
    bands.forEach(([col, y, f], i) => layer(rough(ridge(x => y + Math.sin(x * f + i * 2) * 16 + Math.sin(x * f * 3.1) * 6, 40), 1.6, 14), col, 5));
    // stars: tiny 4-point paper cut-outs
    const stars = [[520, 90], [700, 160], [860, 70], [1040, 140], [1230, 60], [1400, 130], [1600, 80], [1780, 170], [150, 330], [620, 300], [1150, 250], [1700, 300], [960, 220], [430, 200]];
    stars.forEach(([x, y], i) => { const s = i % 3 === 0 ? 14 : 9; layer(rough(star(x, y, s, s * 0.38, 4), 0.6, 4), '#fbeec8', 3); });
    // moon (top-left): a paper disc folded down the middle, with two small crater discs
    const moonP = rough(circ(300, 190, 84, 84, 48), 1.4, 10);
    // moonlight: a soft glow (dithered at the end so it does not band into rings)
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; const mg = ctx.createRadialGradient(300, 190, 70, 300, 190, 240); mg.addColorStop(0, 'rgba(255,230,170,0.24)'); mg.addColorStop(0.5, 'rgba(255,230,170,0.08)'); mg.addColorStop(1, 'rgba(255,230,170,0)'); ctx.fillStyle = mg; ctx.fillRect(40, -60, 520, 500); ctx.restore();
    layer(moonP, C.moon, 8); fold(moonP, 300, 100, 316, 280, 1, 0.10);
    layer(rough(circ(268, 160, 16, 16, 18), 0.8, 6), '#ead6a2', 3); layer(rough(circ(330, 226, 11, 11, 14), 0.8, 6), '#ead6a2', 3);

    // ---------- distant hills: three paper layers ----------
    const far = rough(ridge(x => 560 - 70 * Math.exp(-(((x - 1250) / 380) ** 2)) - 50 * Math.exp(-(((x - 300) / 300) ** 2)) + Math.sin(x * 0.01) * 10, 30), 1.8);
    layer(far, C.far, 6);
    const mid = rough(ridge(x => 640 - 60 * Math.exp(-(((x - 560) / 320) ** 2)) - 40 * Math.exp(-(((x - 1650) / 260) ** 2)) + Math.sin(x * 0.013 + 1) * 12, 30), 1.8);
    layer(mid, C.mid, 7);
    // a few paper pine trees on the near hill
    const nearF = x => 710 - 30 * Math.exp(-(((x - 1100) / 300) ** 2)) + Math.sin(x * 0.009 + 2) * 14;
    for (const [x, s] of [[170, 1], [230, 0.8], [1040, 0.9], [1110, 1.15], [1180, 0.85], [1760, 1]]) {
      const y = nearF(x) + 6; layer(rough([[x, y - 90 * s], [x + 30 * s, y], [x - 30 * s, y]], 1, 8), '#34406a', 5);
    }
    const near = rough(ridge(nearF, 30), 1.8); layer(near, C.near, 8);

    // ---------- main hill (play layer) with a cut grass fringe ----------
    const hillPts = ridge(gy, 24); const hill = rough(hillPts, 1.4, 10);
    layer(hill, C.grass, 10);
    // grass fringe: zigzag strip just below the crest, a lighter green layer
    const fr = [];
    for (let x = -20; x <= W + 20; x += 14) fr.push([x, gy(x) + 10 + ((x / 14) % 2 ? -12 : 0) + (r() - 0.5) * 4]);
    for (let x = W + 20; x >= -20; x -= 40) fr.push([x, gy(x) + 50]);
    layer(rough(fr, 0.8, 8), C.grassL, 4);
    const lower = rough(ridge(x => gy(x) + 120 + Math.sin(x * 0.01) * 18, 30), 1.6); layer(lower, C.grassD, 9);
    // foreground: paper flowers and grass tufts on the lower hill
    for (let i = 0; i < 26; i++) {
      const x = 480 + r() * 1440, y = gy(x) + 150 + r() * 160; if (x > 1300 && x < 1700 && y < 900) continue;
      const s = 0.7 + r() * 0.6; const tuft = [];
      for (let k = 0; k < 5; k++) { tuft.push([x - 22 * s + k * 11 * s, y]); tuft.push([x - 16 * s + k * 11 * s + (k - 2) * 3, y - (22 + (k % 2) * 14) * s]); }
      tuft.push([x + 34 * s, y]); layer(rough(tuft, 0.5, 6), i % 3 ? C.grass : C.grassL, 4);
      if (i % 3 === 0) { layer(rough(circ(x + 4, y - 40 * s, 9 * s, 9 * s, 10), 0.6, 4), i % 2 ? C.cream : C.scarf, 3); }
    }
    const front = rough(ridge(x => 1010 + Math.sin(x * 0.006 + 1) * 24, 30), 1.6); layer(front, '#2f5240', 10);

    // ---------- ruined tower (right third) ----------
    const tx = 1480, tb = gy(1480) + 20, tw = 200, th = 470;
    const towerPts = [[tx - tw / 2, tb], [tx - tw / 2 + 6, tb - th + 60], [tx - 70, tb - th + 30], [tx - 50, tb - th + 60], [tx - 30, tb - th], [tx - 6, tb - th + 40], [tx + 20, tb - th + 70], [tx + 44, tb - th + 110], [tx + 66, tb - th + 96], [tx + tw / 2 - 4, tb - th + 160], [tx + tw / 2, tb]];
    const tower = rough(towerPts, 1.6, 12);
    layer(tower, C.stone, 12);
    // stone blocks: smaller paper pieces, staggered rows
    ctx.save(); ctx.clip(tower);
    for (let row = 0, y = tb - 40; y > tb - th; row++, y -= 44) {
      for (let x = tx - tw / 2 - (row % 2) * 34; x < tx + tw / 2; x += 70) {
        const col = [C.stone, C.stoneL, C.stoneD][(row * 3 + Math.floor(x / 70)) % 3 === 0 ? 1 : ((row + Math.floor(x / 70)) % 4 === 0 ? 2 : 0)];
        layer(rough([[x + 3, y + 3], [x + 66, y + 3], [x + 66, y + 40], [x + 3, y + 40]], 1.2, 10), col, 3);
      }
    }
    ctx.restore();
    fold(tower, tx + 30, tb, tx + 30, tb - th, 1, 0.14); // the tower is folded into a half-cylinder
    // arched window + door
    const win = rough([[tx - 26, tb - 250], [tx - 26, tb - 300], ...circ(tx, tb - 300, 26, 30, 12, Math.PI, Math.PI * 2), [tx + 26, tb - 300], [tx + 26, tb - 250]], 1, 6);
    layer(win, '#2a2648', 4);
    layer(rough([[tx - 34, tb - 2], [tx - 34, tb - 80], ...circ(tx, tb - 80, 34, 36, 12, Math.PI, Math.PI * 2), [tx + 34, tb - 80], [tx + 34, tb - 2]], 1, 6), '#2a2648', 4);
    // ivy: little leaf cut-outs climbing the left side
    for (let i = 0; i < 16; i++) { const y = tb - 30 - i * 22, x = tx - tw / 2 + 10 + Math.sin(i * 0.9) * 16; layer(rough(circ(x, y, 11, 7, 8, 0, Math.PI * 2), 0.6, 5), i % 2 ? C.grass : C.grassL, 3); }
    // fallen blocks at the base
    layer(rough([[tx + 120, tb], [tx + 126, tb - 36], [tx + 180, tb - 30], [tx + 176, tb + 4]], 1.2, 8), C.stoneL, 5);
    layer(rough([[tx - 170, tb + 6], [tx - 160, tb - 22], [tx - 118, tb - 18], [tx - 124, tb + 8]], 1.2, 8), C.stone, 5);

    // ---------- lantern glow (behind the characters) ----------
    const WX = 768, WY = gy(768) + 8, FX = 1030, FY = gy(1030) + 10, S = 1.45, SF = 1.4; // wanderer about 336 px tall
    const LX = WX + 76 * S, LY = WY - 74 * S;
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; const lg = ctx.createRadialGradient(LX, LY, 10, LX, LY, 260); lg.addColorStop(0, 'rgba(255,200,110,0.45)'); lg.addColorStop(0.5, 'rgba(255,170,90,0.14)'); lg.addColorStop(1, 'rgba(255,160,80,0)'); ctx.fillStyle = lg; ctx.fillRect(LX - 270, LY - 270, 540, 540); ctx.restore();

    // contact shadows on the grass (soft, the paper way: a dark blurred cut-out)
    for (const [x, y, rx] of [[WX + 6, WY + 2, 74 * S], [FX + 4, FY + 2, 60 * SF]]) { ctx.save(); ctx.filter = 'blur(6px)'; ctx.fillStyle = 'rgba(20,16,40,0.45)'; ctx.fill(ellP(x, y, rx, 9)); ctx.restore(); }
    // ---------- wanderer (feet at WX,WY, faces right, calm walk), on its own sheet so it can get a paper-core rim ----------
    const sheet = () => { const c = document.createElement('canvas'); c.width = W; c.height = H; return c; };
    const rimEdge = (src, dx, dy, col, a) => { const c = sheet(), x = c.getContext('2d'); x.drawImage(src, 0, 0); x.globalCompositeOperation = 'destination-out'; x.drawImage(src, dx, dy); x.globalCompositeOperation = 'source-in'; x.fillStyle = col; x.fillRect(0, 0, W, H); MAIN.save(); MAIN.globalAlpha = a; MAIN.drawImage(c, 0, 0); MAIN.restore(); };
    const wsheet = sheet(); ctx = wsheet.getContext('2d');
    ctx.save(); ctx.translate(WX, WY); ctx.scale(S, S);
    const limb = (x1, y1, x2, y2, w) => { const a = Math.atan2(y2 - y1, x2 - x1), s = Math.sin(a) * w / 2, c = Math.cos(a) * w / 2; return [[x1 + s, y1 - c], [x2 + s, y2 - c], [x2 - s, y2 + c], [x1 - s, y1 + c]]; };
    // back leg + boot
    layer(rough(limb(-8, -60, -26, -10, 20), 0.8, 8), '#3a3050', 4);
    layer(rough([[-40, -14], [-14, -16], [-12, 0], [-44, 0]], 0.8, 8), C.boot, 4);
    // scarf tail behind
    layer(rough([[-14, -150], [-70, -140], [-92, -120], [-60, -126], [-20, -134]], 1, 8), C.scarf, 5);
    // cloak: bell shape, hem trailing back
    const cloak = rough([[-6, -160], [24, -150], [44, -110], [54, -54], [30, -48], [6, -56], [-22, -46], [-62, -42], [-48, -100], [-30, -146]], 1.4, 10);
    layer(cloak, C.cloak, 7); fold(cloak, 0, -160, -6, -40, -1, 0.16);
    // front leg + boot
    layer(rough(limb(12, -58, 28, -12, 20), 0.8, 8), '#3a3050', 4);
    layer(rough([[16, -16], [42, -18], [52, -4], [50, 0], [16, 0]], 0.8, 8), C.boot, 4);
    // arm holding the lantern forward
    layer(rough(limb(18, -128, 64, -108, 20), 0.8, 8), C.cloakD, 5);
    layer(rough(circ(66, -108, 10, 10, 10), 0.6, 5), C.skin, 3);
    // lantern: handle, cap, glass, base
    ctx.save(); ctx.strokeStyle = C.ink; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(66, -106); ctx.lineTo(76, -100); ctx.stroke(); ctx.restore();
    const lx = 76, ly = -74;
    layer(rough([[lx - 16, ly - 18], [lx + 16, ly - 18], [lx + 8, ly - 28], [lx - 8, ly - 28]], 0.6, 6), C.ink, 3);
    layer(rough([[lx - 14, ly - 18], [lx + 14, ly - 18], [lx + 14, ly + 18], [lx - 14, ly + 18]], 0.8, 6), C.lamp, 4);
    layer(rough(circ(lx, ly, 6, 9, 10), 0.4, 4), '#fff6d8', 0);
    layer(rough([[lx - 18, ly + 18], [lx + 18, ly + 18], [lx + 14, ly + 26], [lx - 14, ly + 26]], 0.6, 6), C.ink, 3);
    // hood + face
    const hood = rough([[-44, -232], [-10, -206], [18, -212], [40, -190], [44, -160], [30, -140], [-10, -138], [-36, -156], [-40, -196]], 1.2, 10);
    layer(hood, C.cloak, 7); fold(hood, -44, -232, 10, -140, -1, 0.14);
    layer(rough(circ(22, -170, 18, 22, 20), 0.8, 6), C.skin, 3);
    ctx.fillStyle = C.ink; ctx.beginPath(); ctx.ellipse(30, -174, 3.2, 4.2, 0, 0, 7); ctx.fill();
    ctx.fillStyle = 'rgba(230,110,100,0.55)'; ctx.beginPath(); ctx.ellipse(26, -160, 6, 4, 0, 0, 7); ctx.fill();
    layer(rough([[-14, -150], [30, -146], [32, -134], [-16, -136]], 0.8, 8), C.scarf, 4);
    // cloth details: a patch with stitches and a satchel strap
    layer(rough([[2, -100], [22, -102], [24, -84], [4, -82]], 0.6, 6), '#b23c36', 2);
    ctx.save(); ctx.setLineDash([3, 3]); ctx.strokeStyle = C.cream; ctx.lineWidth = 1.2; ctx.strokeRect(5, -99, 16, 14); ctx.restore();
    layer(rough(limb(26, -146, -34, -88, 7), 0.5, 8), '#6a4a3a', 2);
    layer(rough([[-50, -98], [-22, -96], [-20, -70], [-48, -72]], 0.8, 8), '#8a5e44', 4);
    layer(rough([[-50, -98], [-22, -96], [-22, -88], [-50, -88]], 0.6, 8), '#6a4a3a', 2);
    ctx.restore();
    ctx = MAIN; ctx.drawImage(wsheet, 0, 0);
    rimEdge(wsheet, 3, 3, '#fff3dc', 0.75); // the paper's white core shows on the cut edges facing the light
    rimEdge(wsheet, -3, 0, '#ffd08a', 0.5);  // warm lantern bounce on the front edges

    // ---------- fox companion (just in front of the wanderer) ----------
    const fsheet = sheet(); ctx = fsheet.getContext('2d');
    ctx.save(); ctx.translate(FX, FY); ctx.scale(SF, SF);
    layer(rough(limb(-24, -26, -32, 0, 9), 0.5, 6), C.foxD, 3); layer(rough(limb(20, -26, 14, 0, 9), 0.5, 6), C.foxD, 3);
    // tail: big curve up and back, cream tip
    const tail = rough([[-34, -42], [-58, -58], [-66, -84], [-56, -108], [-40, -112], [-48, -92], [-44, -70], [-26, -54]], 1, 8);
    layer(tail, C.fox, 5); layer(rough([[-56, -108], [-40, -112], [-44, -98], [-54, -96]], 0.6, 6), C.cream, 3);
    layer(rough(circ(-4, -36, 42, 18, 24), 1, 8), C.fox, 5);
    layer(rough(circ(0, -27, 28, 8, 16), 0.6, 6), C.cream, 2);
    layer(rough(limb(-14, -26, -4, 0, 9), 0.5, 6), C.fox, 3); layer(rough(limb(30, -26, 36, 0, 9), 0.5, 6), C.fox, 3);
    // head
    const head = rough([[26, -48], [44, -66], [60, -62], [84, -48], [70, -40], [48, -34], [32, -36]], 0.8, 6);
    layer(rough([[38, -60], [42, -88], [54, -64]], 0.6, 6), C.foxD, 3); layer(rough([[48, -62], [60, -86], [62, -60]], 0.6, 6), C.fox, 3);
    layer(head, C.fox, 4); layer(rough([[50, -46], [84, -48], [70, -40], [52, -38]], 0.5, 5), C.cream, 2);
    ctx.fillStyle = C.ink; ctx.beginPath(); ctx.arc(84, -48, 3.5, 0, 7); ctx.fill(); ctx.beginPath(); ctx.ellipse(58, -54, 3, 3.5, 0, 0, 7); ctx.fill();
    ctx.fillStyle = '#fff'; ctx.beginPath(); ctx.arc(59, -55.5, 1.1, 0, 7); ctx.fill();
    ctx.restore();
    ctx = MAIN; ctx.drawImage(fsheet, 0, 0);
    rimEdge(fsheet, 3, 3, '#fff3dc', 0.7); rimEdge(fsheet, 3, 0, '#ffd08a', 0.45);

    // ---------- fireflies: tiny paper dots with a glow ----------
    for (let i = 0; i < 18; i++) {
      const x = 360 + r() * 1340, y = 380 + r() * 420; if (Math.abs(x - 1480) < 110 && y < 760) continue; if (x > 640 && x < 1100 && y > 440) continue;
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createRadialGradient(x, y, 1, x, y, 22); g.addColorStop(0, 'rgba(255,230,140,0.55)'); g.addColorStop(1, 'rgba(255,230,140,0)'); ctx.fillStyle = g; ctx.fillRect(x - 22, y - 22, 44, 44); ctx.restore();
      layer(rough(circ(x, y, 4.5, 4.5, 8), 0.4, 3), '#fff0a8', 2);
    }

    // ---------- foreground: big dark paper fern leaves cut off by the frame (nearest layer, biggest shadow) ----------
    // long curved blades: wide at the cut base, pointed tip, one fold down the middle
    const blade = (x0, y0, len, ang, wid, bend) => { const L = [], R = []; for (let k = 0; k <= 12; k++) { const t = k / 12, a = ang + bend * t * t, x = x0 + Math.cos(ang) * len * t + Math.cos(a) * 0, y = y0 + Math.sin(ang) * len * t; const cx = x + (Math.cos(a) - Math.cos(ang)) * len * t * 0.5, cy = y + (Math.sin(a) - Math.sin(ang)) * len * t * 0.5, w = wid * (1 - t) ** 0.8; L.push([cx - Math.sin(a) * w, cy + Math.cos(a) * w]); R.unshift([cx + Math.sin(a) * w, cy - Math.cos(a) * w]); } return { path: rough([...L, ...R], 0.8, 10), mid: [x0, y0, L[8][0] / 2 + R[R.length - 9][0] / 2, L[8][1] / 2 + R[R.length - 9][1] / 2] }; };
    for (const [x0, y0, len, ang, wid, bend, col] of [[1900, 1100, 340, -1.85, 24, -0.45, '#24443a'], [1846, 1110, 290, -1.62, 22, -0.55, '#1f3a30'], [1950, 1090, 380, -2.1, 26, -0.35, '#2a4c40'], [1790, 1110, 210, -1.45, 18, -0.6, '#24443a'], [1980, 1010, 280, -2.45, 22, -0.3, '#1f3a30']]) {
      const b = blade(x0, y0, len, ang, wid, bend); layer(b.path, col, 14); fold(b.path, b.mid[0], b.mid[1], b.mid[2], b.mid[3], 1, 0.16);
    }

    // ---------- paper fibre texture over everything ----------
    const fc = document.createElement('canvas'); fc.width = 960; fc.height = 540; const fx = fc.getContext('2d');
    fx.fillStyle = '#808080'; fx.fillRect(0, 0, 960, 540);
    for (let i = 0; i < 2600; i++) {
      const x = r() * 960, y = r() * 540, a = r() * Math.PI, l = 4 + r() * 14;
      fx.strokeStyle = r() < 0.5 ? 'rgba(255,255,255,0.5)' : 'rgba(0,0,0,0.35)'; fx.lineWidth = 0.6;
      fx.beginPath(); fx.moveTo(x, y); fx.quadraticCurveTo(x + Math.cos(a) * l * 0.5 + 2, y + Math.sin(a) * l * 0.5 - 2, x + Math.cos(a) * l, y + Math.sin(a) * l); fx.stroke();
    }
    ctx.save(); ctx.globalCompositeOperation = 'overlay'; ctx.globalAlpha = 0.35; ctx.drawImage(fc, 0, 0, W, H); ctx.restore();

    // reduce colour precision a little for file size, with an ordered dither so the soft glows do not band into rings
    { const id = ctx.getImageData(0, 0, W, H), d = id.data, st = 5;
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const o = (BAYER[y & 3][x & 3] + 0.5) / 16 - 0.5, i = (y * W + x) * 4; for (let c = 0; c < 3; c++) d[i + c] = Math.max(0, Math.min(255, Math.round(d[i + c] / st + o) * st)); }
      ctx.putImageData(id, 0, 0); }

    // ---------- label card (bottom-left): a paper card with paper swatches ----------
    const cx0 = 40, cy0 = 880;
    const card = rough([[cx0, cy0], [cx0 + 410, cy0 + 2], [cx0 + 408, cy0 + 160], [cx0 + 2, cy0 + 158]], 1.2, 12);
    layer(card, '#f4ead6', 10); fold(card, cx0 + 300, cy0, cx0 + 330, cy0 + 160, 1, 0.06);
    htext(ctx, '15 · Papercraft', cx0 + 26, cy0 + 56, { size: 40, weight: 800, fill: C.ink });
    [C.sky1, C.sky4, C.grass, C.stone, C.cloak, C.fox].forEach((col, i) => {
      const x = cx0 + 26 + i * 62, y = cy0 + 82; ctx.save(); ctx.translate(x + 24, y + 26); ctx.rotate((r() - 0.5) * 0.12);
      layer(rough([[-24, -24], [24, -24], [24, 24], [-24, 24]], 0.8, 8), col, 4); ctx.restore();
    });
  },
};
