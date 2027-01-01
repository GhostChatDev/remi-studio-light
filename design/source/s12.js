// Style 12 Ink (brush and paper). Warm paper, black ink with brush strokes that swell and taper, diluted grey washes,
// lots of empty paper, ONE red accent (the wanderer's scarf; the seal on the card uses the same red).
GENRES['12'] = {
  posterize: 3,
  draw(ctx) {
    const r = RNG(1212);
    const PAPER = '#efe6d2', INK = '#1a1714', G1 = '#4a4640', G2 = '#8a857c', G3 = '#c4bdb0', RED = '#c0281e';
    // Catmull-Rom sampling of a polyline
    const sample = (pts, n = 12) => { const out = []; for (let i = 0; i < pts.length - 1; i++) { const p0 = pts[Math.max(0, i - 1)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[Math.min(pts.length - 1, i + 2)]; for (let k = 0; k < n; k++) { const t = k / n, t2 = t * t, t3 = t2 * t; out.push([0.5 * ((2 * p1[0]) + (-p0[0] + p2[0]) * t + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3), 0.5 * ((2 * p1[1]) + (-p0[1] + p2[1]) * t + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3)]); } } out.push(pts[pts.length - 1]); return out; };
    // one brush stroke: presses in fast, swells, lifts off thin; dry-brush streaks near the tail
    function brush(pts, w, col = INK, { press = 0.15, dry = 0.4, alpha = 1, wfn } = {}) {
      const s = sample(pts), n = s.length, L = [], R = [];
      for (let i = 0; i < n; i++) {
        const a = s[Math.max(0, i - 1)], b = s[Math.min(n - 1, i + 1)], dx = b[0] - a[0], dy = b[1] - a[1], d = Math.hypot(dx, dy) || 1;
        const t = i / (n - 1), ww = wfn ? wfn(t) : w * (t < press ? 0.35 + 0.65 * t / press : 1 - 0.85 * Math.pow((t - press) / (1 - press), 1.6)) * (0.9 + 0.2 * Math.sin(t * 9));
        L.push([s[i][0] - dy / d * ww / 2, s[i][1] + dx / d * ww / 2]); R.push([s[i][0] + dy / d * ww / 2, s[i][1] - dx / d * ww / 2]);
      }
      const path = polyP([...L, ...R.reverse()]);
      ctx.save(); ctx.globalAlpha = alpha; ctx.fillStyle = col; ctx.fill(path);
      if (dry) { ctx.clip(path); ctx.strokeStyle = PAPER; for (let k = 0; k < Math.round(w / 3); k++) { const off = (r() - 0.5) * w, st = Math.floor(n * (1 - dry) + r() * n * dry * 0.6); ctx.lineWidth = 0.8 + r() * 1.6; ctx.beginPath(); for (let i = st; i < n; i++) { const a = s[Math.max(0, i - 1)], b = s[Math.min(n - 1, i + 1)], dx = b[0] - a[0], dy = b[1] - a[1], d = Math.hypot(dx, dy) || 1; const x = s[i][0] - dy / d * off, y = s[i][1] + dx / d * off; i === st ? ctx.moveTo(x, y) : ctx.lineTo(x, y); } ctx.stroke(); } }
      ctx.restore();
      return path;
    }
    // diluted ink wash with a slightly darker dried edge
    function wash(path, col, a, blur = 2, edge = 0.25) { ctx.save(); ctx.filter = `blur(${blur}px)`; ctx.fillStyle = rgba(col, a); ctx.fill(path); if (edge) { ctx.strokeStyle = rgba(col, Math.min(1, a + edge)); ctx.lineWidth = 2; ctx.stroke(path); } ctx.restore(); }
    // rim light, the ink way: a thin paper gap just inside the edge that faces the light (top-left)
    function paperRim(src, dx, dy) { const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d'); x.drawImage(src, 0, 0); x.globalCompositeOperation = 'destination-out'; x.drawImage(src, dx, dy); x.globalCompositeOperation = 'source-in'; x.fillStyle = PAPER; x.fillRect(0, 0, W, H); ctx.save(); ctx.globalAlpha = 0.9; ctx.drawImage(c, 0, 0); ctx.restore(); }
    const lift = (x, y, rad, a = 1) => { const g = ctx.createRadialGradient(x, y, 0, x, y, rad); g.addColorStop(0, rgba(PAPER, a)); g.addColorStop(0.5, rgba(PAPER, a * 0.6)); g.addColorStop(1, rgba(PAPER, 0)); ctx.fillStyle = g; ctx.fillRect(x - rad, y - rad, rad * 2, rad * 2); };

    // ---------- paper ----------
    ctx.fillStyle = PAPER; ctx.fillRect(0, 0, W, H);
    // dusk: a grey wash, darkest at the top, fading into empty paper above the hills
    const sky = ctx.createLinearGradient(0, 0, 0, 560); sky.addColorStop(0, rgba(G1, 0.42)); sky.addColorStop(0.55, rgba(G2, 0.2)); sky.addColorStop(1, rgba(G3, 0)); ctx.fillStyle = sky; ctx.fillRect(0, 0, W, 560);
    // wash pooling: a few soft blotches in the sky
    for (let i = 0; i < 9; i++) { const x = r() * W, y = r() * 240; ctx.save(); ctx.filter = 'blur(30px)'; fillP(ctx, ellP(x, y, 160 + r() * 200, 40 + r() * 50), rgba(G1, 0.12)); ctx.restore(); }
    // moon: left as bare paper, lifted out of the wash, a thin grey brush ring
    const mx = 320, my = 210, mr = 92;
    lift(mx, my, 200, 0.7); fillP(ctx, ellP(mx, my, mr, mr), PAPER);
    brush(sample([[mx - mr, my + 6], [mx - mr + 10, my - 52], [mx - 30, my - mr + 2], [mx + 30, my - mr + 4]], 4), 5, G2, { dry: 0.6, alpha: 0.8 });
    brush(sample([[mx + mr - 4, my - 20], [mx + mr - 6, my + 40], [mx + 40, my + mr - 6]], 4), 4, G2, { dry: 0.6, alpha: 0.6 });
    ctx.save(); ctx.filter = 'blur(6px)'; fillP(ctx, ellP(mx + 18, my + 14, 34, 20, 0.4), rgba(G3, 0.5)); fillP(ctx, ellP(mx - 30, my - 20, 18, 12), rgba(G3, 0.4)); ctx.restore();
    // stars: tiny paper flecks in the wash
    for (const [x, y, s] of [[620, 110, 3], [980, 70, 2.5], [1220, 160, 3], [1700, 90, 2.5], [520, 290, 2], [1400, 280, 2], [1560, 200, 2], [840, 220, 2]]) { fillP(ctx, ellP(x, y, s * 2.2, s * 2.2), rgba(PAPER, 0.5)); fillP(ctx, ellP(x, y, s, s), PAPER); }

    // ---------- distant hills: 3 grey washes in mist (far = palest), bottoms fade to paper ----------
    const ridge = (base, amp, f1, f2, ph) => x => base - Math.abs(Math.sin(x * f1 + ph)) * amp - Math.sin(x * f2 + ph * 2) * amp * 0.25;
    for (const [f, col, a, fade] of [[ridge(600, 120, 0.0042, 0.013, 0.4), G3, 0.8, 80], [ridge(665, 95, 0.0058, 0.017, 1.7), G2, 0.6, 70], [ridge(735, 70, 0.0035, 0.021, 2.9), G1, 0.55, 60]]) {
      const c = document.createElement('canvas'); c.width = W; c.height = H; const x2 = c.getContext('2d');
      x2.fillStyle = rgba(col, a); x2.beginPath(); x2.moveTo(0, H); for (let x = 0; x <= W; x += 10) x2.lineTo(x, f(x)); x2.lineTo(W, H); x2.fill();
      // mist: erase toward the bottom
      x2.globalCompositeOperation = 'destination-out';
      for (let x = 0; x < W; x += 10) { const y = f(x) + 20, gg = x2.createLinearGradient(0, y, 0, y + fade); gg.addColorStop(0, 'rgba(0,0,0,0)'); gg.addColorStop(1, 'rgba(0,0,0,1)'); x2.fillStyle = gg; x2.fillRect(x, y, 10, H - y); }
      ctx.save(); ctx.filter = 'blur(2.5px)'; ctx.drawImage(c, 0, 0); ctx.restore();
      // dried edge line along the ridge
      ctx.save(); ctx.strokeStyle = rgba(col === G3 ? G2 : G1, 0.35); ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(0, f(0)); for (let x = 10; x <= W; x += 10) ctx.lineTo(x, f(x)); ctx.stroke(); ctx.restore();
    }
    // a lone pine on the near ridge (quick brush dabs)
    { const px = 1180, py = ridge(735, 70, 0.0035, 0.021, 2.9)(1180) + 4; brush([[px, py], [px + 2, py - 60], [px - 2, py - 110]], 5, G1, { dry: 0 }); for (let k = 0; k < 5; k++) { const y = py - 30 - k * 18, w = 50 - k * 8; brush([[px - w / 2, y + 4], [px, y - 4], [px + w / 2, y + 6]], 9 - k, G1, { press: 0.3, dry: 0.5, alpha: 0.85 }); } }

    // ---------- main hill: one big dry-brush crest stroke, grass flicks, pale wash ----------
    const g = x => 812 + 0.00011 * (x - 720) ** 2 - (x > 1300 ? 0.00025 * (x - 1300) ** 2 * Math.max(0, 1 - (x - 1300) / 900) : 0);
    const hillP = P(p => { p.moveTo(-10, H + 10); for (let x = -10; x <= W + 10; x += 10) p.lineTo(x, g(x)); p.lineTo(W + 10, H + 10); p.closePath(); });
    fillP(ctx, hillP, PAPER);
    ctx.save(); ctx.clip(hillP); const hg = ctx.createLinearGradient(0, 800, 0, H); hg.addColorStop(0, rgba(G3, 0.45)); hg.addColorStop(0.3, rgba(G3, 0.1)); hg.addColorStop(1, rgba(G2, 0.35)); ctx.fillStyle = hg; ctx.fillRect(0, 780, W, 300); ctx.restore();
    const crest = []; for (let x = -20; x <= W + 20; x += 120) crest.push([x, g(x) + 2]);
    brush(crest, 26, INK, { press: 0.04, dry: 0.3, wfn: t => 26 * (0.25 + 0.75 * Math.pow(Math.sin(Math.PI * Math.min(1, t * 1.05)), 0.7)) * (0.85 + 0.2 * Math.sin(t * 11)) });
    for (let x = 40; x < W; x += 90 + r() * 140) { if (x > 1380 && x < 1660) continue; const n = 2 + Math.floor(r() * 3); for (let k = 0; k < n; k++) { const xx = x + k * 7, y = g(xx) + 6, h = 12 + r() * 30, l = (r() - 0.35) * 26; brush([[xx, y], [xx + l * 0.3, y - h * 0.55], [xx + l, y - h]], 2 + r() * 2.5, INK, { press: 0.08, dry: 0 }); } }
    // a couple of loose lower strokes for the slope
    brush([[60, 1000], [400, 960], [760, 950]], 9, G2, { dry: 0.7, alpha: 0.7 });
    brush([[1100, 1010], [1500, 990], [1880, 1030]], 8, G2, { dry: 0.7, alpha: 0.6 });

    // ---------- ruined tower: brushed outline, grey wash on the shadow side, few stones ----------
    const tx = 1440, tw = 190, tb = g(tx + tw / 2) + 8, tt = 380;
    const top = [[tx, tt + 70], [tx + 28, tt + 40], [tx + 28, tt + 10], [tx + 62, tt + 10], [tx + 62, tt + 46], [tx + 92, tt + 46], [tx + 110, tt + 90], [tx + 128, tt + 64], [tx + 150, tt + 120], [tx + tw, tt + 150]];
    const tPath = polyP([[tx, tb], ...top, [tx + tw, tb]]);
    fillP(ctx, tPath, PAPER);
    ctx.save(); ctx.clip(tPath);
    wash(polyP([[tx + 118, tt], [tx + tw + 10, tt], [tx + tw + 10, tb + 10], [tx + 104, tb + 10]]), G2, 0.55, 6, 0);
    wash(polyP([[tx - 10, tb - 140], [tx + tw + 10, tb - 170], [tx + tw + 10, tb + 10], [tx - 10, tb + 10]]), G3, 0.5, 14, 0);
    for (let y = tb - 40, row = 0; y > tt + 40; y -= 38, row++) for (let x = tx + (row % 2 ? 6 : 36); x < tx + tw - 20; x += 64) if (r() < 0.45) brush([[x, y], [x + 22, y - 1], [x + 44, y + 1]], 3.5, G1, { press: 0.2, dry: 0.5, alpha: 0.8 });
    // cracks: thin dry strokes
    for (const ck of [[[tx + 126, tt + 150], [tx + 114, tt + 190], [tx + 126, tt + 216], [tx + 116, tt + 252]], [[tx + 24, tb - 210], [tx + 40, tb - 176], [tx + 30, tb - 140]], [[tx + 166, tt + 330], [tx + 156, tt + 364], [tx + 170, tt + 394]]]) brush(ck, 3, INK, { press: 0.2, dry: 0.2, wfn: t => 3.2 * (1 - t * 0.8) });
    ctx.restore();
    // grass flicks at the foot of the tower
    for (const x of [tx - 20, tx + 20, tx + 70, tx + 170, tx + 205]) for (let k = 0; k < 3; k++) { const xx = x + k * 6, y = tb + 2, h = 14 + r() * 22, l = (r() - 0.4) * 20; brush([[xx, y], [xx + l * 0.3, y - h * 0.5], [xx + l, y - h]], 2.5, INK, { press: 0.08, dry: 0 }); }
    brush([[tx + 2, tb + 4], [tx - 2, tt + 300], [tx + 2, tt + 160], [tx, tt + 70]], 12, INK, { press: 0.05, dry: 0.5 });
    brush([[tx, tt + 70], [tx + 28, tt + 40], [tx + 28, tt + 10], [tx + 62, tt + 10], [tx + 62, tt + 46], [tx + 92, tt + 46]].flatMap((p, i, a) => i ? [[(p[0] + a[i - 1][0]) / 2, (p[1] + a[i - 1][1]) / 2], p] : [p]), 7, INK, { press: 0.1, dry: 0.3 });
    brush([[tx + 92, tt + 46], [tx + 110, tt + 90], [tx + 128, tt + 64], [tx + 150, tt + 120], [tx + tw, tt + 150]], 6, INK, { press: 0.1, dry: 0.4 });
    brush([[tx + tw, tt + 150], [tx + tw + 2, tt + 330], [tx + tw - 1, tb + 6]], 14, INK, { press: 0.05, dry: 0.45 });
    // windows: solid ink; the lit one is bare paper with a halo lifted out of the wash
    const win = (x, y, w, h) => P(p => { p.moveTo(x, y + h); p.lineTo(x, y + w / 2); p.arc(x + w / 2, y + w / 2, w / 2, Math.PI, 0); p.lineTo(x + w, y + h); p.closePath(); });
    strokeP(ctx, win(tx + 75, tt + 220, 40, 70), INK, 6); fillP(ctx, win(tx + 75, tt + 220, 40, 70), PAPER);
    fillP(ctx, win(tx + 40, tt + 400, 30, 52), INK);
    fillP(ctx, win(tx + 108, tb - 108, 54, 108), INK);
    for (const [x, y, w] of [[tx - 70, tb - 6, 40], [tx + tw + 14, tb - 2, 34], [tx - 120, tb + 4, 24]]) brush([[x, y], [x + w * 0.5, y - w * 0.25], [x + w, y]], w * 0.45, INK, { press: 0.3, dry: 0.3 });

    // ---------- fireflies: a few paper flecks lifted out of the darker washes (none on bare paper) ----------
    for (const [x, y, s] of [[560, 640, 1], [1110, 690, 0.9], [1250, 640, 0.8], [1700, 650, 0.9], [420, 600, 0.7], [1180, 560, 0.7]]) {
      ctx.save(); ctx.filter = 'blur(4px)'; fillP(ctx, ellP(x, y, 16 * s, 16 * s), rgba(G1, 0.3)); ctx.restore();
      fillP(ctx, ellP(x, y, 5 * s, 5 * s), '#fbf6ea');
    }

    // ---------- wanderer: solid ink, paper gaps for detail, the red scarf ----------
    const wx = 768, wy = g(wx) - 2, K = 1.4, fx = 1010, fy = g(fx) - 2, KF = 1.35;
    // lantern light = paper lifted out of the washes around it
    lift(wx + 72 * K, wy - 100 * K, 260, 0.85);
    // cast shadows: diluted grey strokes on the ground, away from the lantern (wanderer to the left, fox to the right)
    brush([[wx - 260, wy + 6], [wx - 130, wy + 3], [wx + 10, wy + 4]], 12, G2, { press: 0.6, dry: 0.6, alpha: 0.45 });
    brush([[fx - 40, fy + 4], [fx + 80, fy + 4], [fx + 200, fy + 6]], 9, G2, { press: 0.15, dry: 0.6, alpha: 0.4 });
    const main = ctx, wl = document.createElement('canvas'); wl.width = W; wl.height = H; ctx = wl.getContext('2d');
    ctx.translate(wx, wy); ctx.scale(K, K); ctx.translate(-wx, -wy);
    // walking stick: one quick thin stroke
    brush([[wx - 36, wy - 152], [wx - 52, wy - 76], [wx - 70, wy + 2]], 5, INK, { press: 0.1, dry: 0.3 });
    // legs: two tapering strokes
    brush([[wx - 6, wy - 74], [wx - 22, wy - 36], [wx - 36, wy - 4], [wx - 52, wy - 2]], 16, INK, { press: 0.05, dry: 0 });
    brush([[wx + 6, wy - 74], [wx + 20, wy - 38], [wx + 30, wy - 6], [wx + 54, wy - 4]], 16, INK, { press: 0.05, dry: 0 });
    // cloak: solid ink mass, dry-brush hem
    const cloak = blobP([[wx - 6, wy - 178], [wx + 30, wy - 160], [wx + 40, wy - 110], [wx + 42, wy - 66], [wx + 10, wy - 58], [wx - 40, wy - 54], [wx - 62, wy - 66], [wx - 52, wy - 120], [wx - 34, wy - 168]]);
    fillP(ctx, cloak, INK);
    brush([[wx - 66, wy - 62], [wx - 20, wy - 52], [wx + 46, wy - 62]], 10, INK, { press: 0.1, dry: 0.8 });
    // paper gaps: fold line and the arm edge
    brush([[wx - 14, wy - 140], [wx - 22, wy - 104], [wx - 30, wy - 66]], 3, PAPER, { press: 0.2, dry: 0 });
    // back arm (ink) holding the stick
    brush([[wx - 12, wy - 152], [wx - 26, wy - 136], [wx - 38, wy - 122]], 18, INK, { press: 0.05, dry: 0 });
    // hood: one confident pointed stroke mass
    const hood = blobP([[wx - 34, wy - 170], [wx - 46, wy - 200], [wx - 62, wy - 238], [wx - 22, wy - 240], [wx + 14, wy - 232], [wx + 32, wy - 206], [wx + 28, wy - 176], [wx - 2, wy - 166]]);
    fillP(ctx, hood, INK);
    // face: a paper gap with a single eye dot
    // hood opening: a thin paper gap; the face stays ink, one paper glint for the eye
    brush([[wx + 12, wy - 224], [wx + 6, wy - 204], [wx + 10, wy - 184], [wx + 22, wy - 174]], 4, PAPER, { press: 0.15, dry: 0 });
    fillP(ctx, ellP(wx + 23, wy - 203, 2.4, 3), PAPER);
    brush([[wx - 30, wy - 172], [wx - 4, wy - 166], [wx + 22, wy - 172]], 3, PAPER, { press: 0.2, dry: 0 });
    // the red accent: scarf tails streaming back
    brush([[wx - 18, wy - 168], [wx - 48, wy - 166], [wx - 74, wy - 156], [wx - 96, wy - 150]], 15, RED, { press: 0.08, dry: 0.5 });
    brush([[wx - 22, wy - 162], [wx - 46, wy - 152], [wx - 70, wy - 138]], 10, RED, { press: 0.1, dry: 0.6 });
    // front arm reaching to the lantern
    brush([[wx + 8, wy - 152], [wx + 36, wy - 142], [wx + 62, wy - 130]], 18, INK, { press: 0.05, dry: 0, wfn: t => 18 - t * 4 });
    const lx = wx + 72, ly = wy - 100;
    brush([[wx + 64, wy - 132], [lx, ly - 24]], 2.5, INK, { press: 0.1, dry: 0, wfn: () => 2.5 });
    // lantern: ink frame, bare paper glass
    brush([[lx - 18, ly - 24], [lx, ly - 27], [lx + 18, ly - 23]], 7, INK, { press: 0.2, dry: 0 });
    brush([[lx - 16, ly + 18], [lx, ly + 20], [lx + 16, ly + 17]], 7, INK, { press: 0.2, dry: 0 });
    brush([[lx - 13, ly - 22], [lx - 14, ly + 16]], 3.5, INK, { dry: 0, wfn: () => 3.5 }); brush([[lx + 13, ly - 22], [lx + 13, ly + 16]], 3.5, INK, { dry: 0, wfn: () => 3.5 });
    fillP(ctx, ellP(lx, ly - 2, 4, 7), rgba(G2, 0.7));
    ctx = main; ctx.drawImage(wl, 0, 0); paperRim(wl, 3, 3);

    // ---------- fox: solid ink, paper tail tip and cheek ----------
    const fl = document.createElement('canvas'); fl.width = W; fl.height = H; ctx = fl.getContext('2d');
    ctx.translate(fx, fy); ctx.scale(KF, KF); ctx.translate(-fx, -fy);
    const tail = blobP([[fx - 38, fy - 30], [fx - 74, fy - 56], [fx - 92, fy - 44], [fx - 70, fy - 22], [fx - 42, fy - 16]]); fillP(ctx, tail, INK);
    ctx.save(); ctx.clip(tail); fillP(ctx, polyP([[fx - 82, fy - 60], [fx - 100, fy - 46], [fx - 86, fy - 30], [fx - 78, fy - 46]]), PAPER); ctx.restore();
    for (const [dx, l] of [[-28, -4], [-14, 4], [14, -3], [26, 5]]) brush([[fx + dx, fy - 20], [fx + dx + l * 0.5, fy - 8], [fx + dx + l, fy]], 6, INK, { press: 0.1, dry: 0 });
    fillP(ctx, blobP([[fx - 40, fy - 32], [fx + 20, fy - 40], [fx + 36, fy - 26], [fx + 20, fy - 14], [fx - 36, fy - 14]]), INK);
    fillP(ctx, polyP([[fx + 22, fy - 40], [fx + 30, fy - 70], [fx + 40, fy - 52], [fx + 52, fy - 70], [fx + 56, fy - 44], [fx + 76, fy - 36], [fx + 54, fy - 24], [fx + 30, fy - 26]]), INK);
    fillP(ctx, polyP([[fx + 42, fy - 33], [fx + 66, fy - 35], [fx + 52, fy - 28]]), PAPER);
    fillP(ctx, ellP(fx + 48, fy - 44, 2.4, 2), PAPER);
    ctx = main; ctx.drawImage(fl, 0, 0); paperRim(fl, 2, 3);

    // ---------- foreground: a big ink pine branch from the top-right and reeds at the bottom-right (frame, nearest plane) ----------
    brush([[W + 30, 40], [1840, 70], [1760, 118], [1690, 140]], 22, INK, { press: 0.05, dry: 0.45 });
    brush([[1800, 92], [1770, 40], [1756, -10]], 9, INK, { press: 0.1, dry: 0.4 });
    for (const [cx, cy, n, rad] of [[1700, 140, 13, 70], [1770, 60, 11, 60], [1860, 70, 9, 55], [1740, 16, 8, 46]]) {
      for (let k = 0; k < n; k++) { const a = Math.PI * (0.15 + 0.85 * k / (n - 1)) + (r() - 0.5) * 0.15, l = rad * (0.7 + r() * 0.4); brush([[cx, cy], [cx + Math.cos(a) * l * 0.5, cy + Math.sin(a) * l * 0.5 - 4], [cx + Math.cos(a) * l, cy + Math.sin(a) * l]], 4.5, INK, { press: 0.1, dry: 0 }); }
    }
    // reeds: long blades that bend over at the tip, thick at the root
    for (let i = 0; i < 11; i++) { const x = 1640 + r() * 300, h = 170 + r() * 230, l = (r() - 0.7) * 160, w = 12 + r() * 9;
      brush([[x, H + 20], [x + l * 0.15, H - h * 0.45], [x + l * 0.55, H - h * 0.85], [x + l, H - h * 0.8]], w, i % 4 ? INK : G1, { press: 0.03, dry: 0.35, wfn: t => w * (1 - 0.92 * t) }); }
    for (let i = 0; i < 6; i++) { const x = 580 + r() * 220, h = 50 + r() * 70, l = (r() - 0.5) * 70, w = 7 + r() * 4;
      brush([[x, H + 10], [x + l * 0.3, H - h * 0.55], [x + l, H - h]], w, G1, { press: 0.03, dry: 0.3, alpha: 0.8, wfn: t => w * (1 - 0.9 * t) }); }

    // ---------- paper grain + fibres over everything ----------
    for (let i = 0; i < 2500; i++) { const x = r() * W, y = r() * H; ctx.fillStyle = rgba(r() < 0.7 ? G3 : G2, 0.25 + r() * 0.3); ctx.fillRect(x, y, 1 + (r() < 0.3 ? 1 : 0), 1); }
    ctx.save(); ctx.strokeStyle = rgba(G2, 0.12); ctx.lineWidth = 1; for (let i = 0; i < 160; i++) { const x = r() * W, y = r() * H, a = r() * Math.PI, l = 8 + r() * 22; ctx.beginPath(); ctx.moveTo(x, y); ctx.quadraticCurveTo(x + Math.cos(a) * l * 0.5 + 3, y + Math.sin(a) * l * 0.5, x + Math.cos(a) * l, y + Math.sin(a) * l); ctx.stroke(); } ctx.restore();

    // ---------- label card: a paper slip, brushed border, red seal ----------
    const LX = 40, LY = 928, LWd = 480, LH = 116;
    fillP(ctx, rrP(LX, LY, LWd, LH, 4), '#f6efdf');
    brush([[LX + 4, LY + 2], [LX + LWd / 2, LY], [LX + LWd - 4, LY + 3]], 4, INK, { press: 0.1, dry: 0.5 });
    brush([[LX + 4, LY + LH], [LX + LWd / 2, LY + LH + 1], [LX + LWd - 6, LY + LH - 1]], 5, INK, { press: 0.1, dry: 0.6 });
    htext(ctx, '12 · Ink (brush and paper)', LX + 22, LY + 46, { size: 29, weight: 700, fill: INK });
    [INK, G1, G2, G3, PAPER, RED].forEach((c, i) => { const x = LX + 22 + i * 64, y = LY + 62; brush([[x, y + 17], [x + 26, y + 15], [x + 52, y + 18]], 30, c, { press: 0.12, dry: 0.25, wfn: t => 30 * (0.75 + 0.25 * Math.sin(Math.PI * t)) }); if (c === PAPER) strokeP(ctx, rrP(x + 2, y + 3, 48, 28, 4), rgba(G2, 0.6), 1.5); });
    // seal: red square with an abstract paper-coloured mark
    fillP(ctx, rrP(LX + LWd - 70, LY + 58, 46, 46, 4), RED);
    brush([[LX + LWd - 60, LY + 70], [LX + LWd - 46, LY + 66], [LX + LWd - 34, LY + 72]], 5, '#f6efdf', { dry: 0 });
    brush([[LX + LWd - 48, LY + 74], [LX + LWd - 50, LY + 86], [LX + LWd - 58, LY + 96]], 5, '#f6efdf', { dry: 0 });
    brush([[LX + LWd - 44, LY + 84], [LX + LWd - 34, LY + 96]], 5, '#f6efdf', { dry: 0 });
  },

};
