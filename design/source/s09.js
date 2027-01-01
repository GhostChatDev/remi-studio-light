// Style 09 Painterly / watercolor. Soft washes with colour bleeding and pooled edges, paper grain over everything,
// a limited dusk palette (8 colours), and a play layer with harder edges, more contrast and a thin ink line.
GENRES['09'] = {
  draw(ctx) {
    const r = RNG(909);
    const PAPER = '#f3ead8', INK = '#2b2230', INDIGO = '#3d3a6b', VIOLET = '#7a6a9a', ROSE = '#d99a8a', PEACH = '#f0c89a', SAGE = '#6f8a6a', DEEP = '#3f5a4f', RUST = '#b4553a', GOLD = '#f2c75c';
    const wob = (pts, a) => pts.map(([x, y]) => [x + (r() - 0.5) * a, y + (r() - 0.5) * a]);
    // one watercolour wash: several wobbly translucent layers (colour bleeding) + a darker pooled edge
    function wash(pts, col, alpha = 0.5, blur = 3, layers = 3, wobA = 14, edge = 0.35, closeIt = true) {
      for (let k = 0; k < layers; k++) {
        const path = blobP(wob(pts, wobA), closeIt);
        ctx.save(); ctx.filter = `blur(${blur}px)`; ctx.fillStyle = rgba(col, alpha / layers * 1.6); ctx.fill(path); ctx.restore();
        if (edge && k === 0) { ctx.save(); ctx.filter = 'blur(1px)'; ctx.strokeStyle = rgba(mix(col, INK, 0.35), edge); ctx.lineWidth = 2.5; ctx.stroke(path); ctx.restore(); }
      }
    }
    const blot = (x, y, rad, col, a) => { const g = ctx.createRadialGradient(x, y, 0, x, y, rad); g.addColorStop(0, rgba(col, a)); g.addColorStop(0.7, rgba(col, a * 0.5)); g.addColorStop(1, rgba(col, 0)); ctx.fillStyle = g; ctx.beginPath(); ctx.arc(x, y, rad, 0, 7); ctx.fill(); };
    let SC = 1; // scale of the figure being drawn: ink lines stay the same thin weight everywhere
    const ink = (path, lw = 3, col = INK) => strokeP(ctx, path, col, lw * (SC !== 1 ? 1.1 / SC : 1));
    // lifted-paint rim: the part of a shape whose neighbour toward the light is outside it
    const rimLift = (path, col, a, dx, dy, clip) => { const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d'); x.setTransform(ctx.getTransform());
      x.fillStyle = col; x.fill(path); x.globalCompositeOperation = 'destination-out'; x.translate(dx, dy); x.fill(path);
      if (clip) { x.globalCompositeOperation = 'destination-in'; x.setTransform(1, 0, 0, 1, 0, 0); x.fillStyle = clip; x.fillRect(0, 0, W, H); }
      ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalAlpha = a; ctx.filter = 'blur(1px)'; ctx.drawImage(c, 0, 0); ctx.restore(); };

    // ---------- paper ----------
    ctx.fillStyle = PAPER; ctx.fillRect(0, 0, W, H);
    // ---------- sky: wet-in-wet bands, indigo at the top to rose and peach at the horizon ----------
    const bands = [[0, INDIGO, 0.85], [150, INDIGO, 0.6], [290, VIOLET, 0.55], [420, ROSE, 0.5], [530, PEACH, 0.55]];
    for (const [y, c, a] of bands) {
      const pts = []; for (let x = -60; x <= W + 60; x += 120) pts.push([x, y + 150 + Math.sin(x * 0.004 + y) * 30]);
      for (let x = W + 60; x >= -60; x -= 120) pts.push([x, y - 60 + Math.sin(x * 0.006 + y) * 30]);
      wash(pts, c, a, 18, 3, 40, 0);
    }
    // moon: left as paper, lifted out of the wash, with a soft halo and a few blooms
    blot(310, 210, 300, PEACH, 0.22); blot(310, 210, 160, PEACH, 0.25);
    ctx.save(); ctx.filter = 'blur(2px)'; fillP(ctx, ellP(310, 210, 92, 92), '#fbf4e4'); ctx.restore();
    ctx.save(); ctx.filter = 'blur(3px)'; for (const [dx, dy, rr] of [[-26, -18, 20], [22, 18, 14], [-6, 34, 10], [30, -30, 9]]) fillP(ctx, ellP(310 + dx, 210 + dy, rr, rr * 0.8), rgba(VIOLET, 0.18)); ctx.restore();
    ctx.save(); ctx.filter = 'blur(1px)'; ctx.strokeStyle = rgba(VIOLET, 0.35); ctx.lineWidth = 2; ctx.beginPath(); ctx.arc(310, 210, 93, 0, 7); ctx.stroke(); ctx.restore();
    // stars: white gouache dots
    for (const [x, y, s] of [[620, 110, 4], [980, 70, 3], [1220, 180, 4], [1700, 90, 3], [520, 300, 3], [1400, 290, 3], [140, 420, 3], [1580, 210, 2.5], [820, 230, 2.5], [1860, 260, 2.5]]) {
      fillP(ctx, ellP(x, y, s, s), 'rgba(255,250,235,0.95)'); fillP(ctx, ellP(x, y, s * 2.5, s * 0.6), 'rgba(255,250,235,0.35)'); fillP(ctx, ellP(x, y, s * 0.6, s * 2.5), 'rgba(255,250,235,0.35)');
    }

    // ---------- distant hills (3 layers, far = paler, bluer, softer) ----------
    const ridgePts = (base, amp, f1, f2, ph) => { const pts = [[-80, H]]; for (let x = -80; x <= W + 80; x += 80) pts.push([x, base - Math.abs(Math.sin(x * f1 + ph)) * amp - Math.sin(x * f2 + ph * 2) * amp * 0.25]); pts.push([W + 80, H]); return pts; };
    wash(ridgePts(600, 110, 0.0042, 0.013, 0.4), mix(VIOLET, PEACH, 0.35), 0.55, 6, 3, 18, 0.25);
    wash(ridgePts(665, 90, 0.0058, 0.017, 1.7), mix(VIOLET, SAGE, 0.5), 0.6, 4, 3, 14, 0.3);
    wash(ridgePts(735, 70, 0.0035, 0.021, 2.9), mix(SAGE, INDIGO, 0.45), 0.7, 3, 3, 12, 0.35);
    // tiny far trees on the mid ridge (dry brush dabs)
    for (let i = 0; i < 26; i++) { const x = 60 + r() * 1800, y = 640 + r() * 70; ctx.save(); ctx.filter = 'blur(1.5px)'; fillP(ctx, ellP(x, y, 6 + r() * 5, 14 + r() * 8), rgba(mix(SAGE, INDIGO, 0.6), 0.45)); ctx.restore(); }

    // ---------- main hill: sage wash, darker granulated bottom, grass strokes ----------
    const g = x => 812 + 0.00011 * (x - 720) ** 2 - (x > 1300 ? 0.00025 * (x - 1300) ** 2 * Math.max(0, 1 - (x - 1300) / 900) : 0);
    const hillPts = [[-80, H + 40]]; for (let x = -80; x <= W + 80; x += 60) hillPts.push([x, g(x)]); hillPts.push([W + 80, H + 40]);
    wash(hillPts, SAGE, 0.95, 2, 3, 6, 0.5);
    const lowPts = [[-80, H + 40]]; for (let x = -80; x <= W + 80; x += 80) lowPts.push([x, g(x) + 90 + Math.sin(x * 0.01) * 20]); lowPts.push([W + 80, H + 40]);
    wash(lowPts, DEEP, 0.7, 8, 3, 30, 0);
    // granulation speckles
    for (let i = 0; i < 900; i++) { const x = r() * W, y = g(x) + 20 + r() * 300; fillP(ctx, ellP(x, y, 1 + r() * 1.5, 1 + r()), rgba(DEEP, 0.25 + r() * 0.25)); }
    // grass: thin ink-and-pigment strokes along the crest
    for (let x = 10; x < W; x += 9 + r() * 14) { const y = g(x) + 2, h = 10 + r() * 22, lean = 4 + r() * 8; ctx.save(); ctx.strokeStyle = rgba(r() < 0.5 ? DEEP : INK, 0.55); ctx.lineWidth = 1.6; ctx.beginPath(); ctx.moveTo(x, y + 4); ctx.quadraticCurveTo(x + lean * 0.3, y - h * 0.5, x + lean, y - h); ctx.stroke(); ctx.restore(); }
    // small flowers
    for (let i = 0; i < 40; i++) { const x = r() * W, y = g(x) + 10 + r() * 140; fillP(ctx, ellP(x, y, 3, 3), rgba(r() < 0.5 ? ROSE : '#fbf4e4', 0.8)); }

    // ---------- ruined tower (background-ish: soft washes, thin broken ink line) ----------
    const tx = 1440, tw = 190, tb = g(tx + tw / 2) + 10, tt = 380;
    const top = [[tx, tt + 70], [tx + 28, tt + 40], [tx + 28, tt + 10], [tx + 62, tt + 10], [tx + 62, tt + 46], [tx + 92, tt + 46], [tx + 110, tt + 90], [tx + 128, tt + 64], [tx + 150, tt + 120], [tx + tw, tt + 150]];
    const tPts = [[tx - 6, tb], ...top, [tx + tw + 6, tb]];
    const tPath = polyP(tPts);
    ctx.save(); ctx.fillStyle = mix(mix(VIOLET, PEACH, 0.3), PAPER, 0.08); ctx.fill(tPath); ctx.restore();
    ctx.save(); ctx.clip(tPath);
    // shadow side (right) and pooled base
    wash([[tx + 120, tt], [tx + tw + 20, tt], [tx + tw + 20, tb + 20], [tx + 130, tb + 20]], VIOLET, 0.55, 8, 2, 16, 0);
    wash([[tx - 20, tb - 120], [tx + tw + 20, tb - 150], [tx + tw + 20, tb + 20], [tx - 20, tb + 20]], DEEP, 0.4, 14, 2, 30, 0);
    // stone blocks: loose dabs
    for (let y = tb - 30, row = 0; y > tt; y -= 32, row++) for (let x = tx + (row % 2 ? 0 : 30); x < tx + tw; x += 62) { ctx.save(); ctx.filter = 'blur(1px)'; fillP(ctx, rrP(x + 4, y + 4, 52, 24, 6), rgba(r() < 0.5 ? VIOLET : ROSE, 0.12 + r() * 0.2)); ctx.restore(); ctx.save(); ctx.strokeStyle = rgba(INK, 0.22); ctx.lineWidth = 1.5; ctx.beginPath(); ctx.moveTo(x + 4, y + 30); ctx.lineTo(x + 56, y + 30 + (r() - 0.5) * 3); ctx.stroke(); ctx.restore(); }
    // moss
    for (let i = 0; i < 6; i++) blot(tx + r() * tw, tb - 20 - r() * 200, 22 + r() * 18, SAGE, 0.35);
    ctx.restore();
    ink(polyP(wob(tPts, 3), false), 2, rgba(INK, 0.6));
    // windows and door
    const win = (x, y, w, h) => P(p => { p.moveTo(x, y + h); p.lineTo(x, y + w / 2); p.arc(x + w / 2, y + w / 2, w / 2, Math.PI, 0); p.lineTo(x + w, y + h); p.closePath(); });
    blot(tx + 95, tt + 255, 70, GOLD, 0.35);
    fillP(ctx, win(tx + 75, tt + 220, 40, 70), rgba(GOLD, 0.9)); ink(win(tx + 75, tt + 220, 40, 70), 2);
    fillP(ctx, win(tx + 40, tt + 400, 30, 52), rgba(INDIGO, 0.8)); ink(win(tx + 40, tt + 400, 30, 52), 2);
    fillP(ctx, win(tx + 110, tb - 110, 54, 110), rgba(INDIGO, 0.85)); ink(win(tx + 110, tb - 110, 54, 110), 2);
    for (const [x, y, w, h, a] of [[tx - 60, tb - 16, 46, 24, -0.2], [tx + tw + 14, tb - 12, 40, 20, 0.25], [tx - 110, tb, 30, 16, 0.1]]) { ctx.save(); ctx.translate(x, y); ctx.rotate(a); fillP(ctx, rrP(0, 0, w, h, 5), rgba(VIOLET, 0.8)); ink(rrP(0, 0, w, h, 5), 2, rgba(INK, 0.7)); ctx.restore(); }

    // tower cast shadow (moon top-left): a cool violet wash falling to the right along the hill
    wash([[tx + tw - 10, tb - 4], [tx + tw + 260, tb + 2], [tx + tw + 280, tb + 24], [tx + tw + 200, tb + 34], [tx - 20, tb + 26], [tx - 30, tb + 8]], INDIGO, 0.45, 6, 2, 8, 0);
    // ---------- fireflies: warm blooms ----------
    for (const [x, y, s] of [[560, 610, 1], [1040, 600, 0.9], [1190, 650, 0.8], [960, 470, 1], [1290, 560, 0.8], [1360, 700, 0.8], [470, 700, 0.9], [1160, 470, 0.8], [560, 430, 0.8]]) {
      blot(x, y, 22 * s, GOLD, 0.55); fillP(ctx, ellP(x, y, 3.5 * s, 3.5 * s), '#fffaf0');
    }

    // ---------- wanderer: harder edges, stronger contrast, thin ink outline ----------
    const wx = 768, wy = g(wx) - 2, WK = 1.43;
    blot(wx + 72 * WK, wy - 100 * WK, 300, GOLD, 0.35); // lantern light bleeding into the paper
    ctx.save(); ctx.filter = 'blur(6px)'; fillP(ctx, ellP(wx + 40, wy + 4, 170, 15), rgba(DEEP, 0.55)); ctx.restore();
    ctx.save(); ctx.translate(wx, wy); ctx.scale(WK, WK); ctx.translate(-wx, -wy); SC = WK;
    const C = (path, fill, shade, lw = 3) => { fillP(ctx, path, fill); if (shade) { ctx.save(); ctx.clip(path); ctx.filter = 'blur(5px)'; ctx.fillStyle = rgba(shade, 0.55); ctx.translate(14, 8); ctx.fill(path); ctx.restore(); } ink(path, lw); };
    // walking stick
    strokeP(ctx, P(p => { p.moveTo(wx - 36, wy - 150); p.lineTo(wx - 70, wy); }), INK, 6); strokeP(ctx, P(p => { p.moveTo(wx - 36, wy - 150); p.lineTo(wx - 70, wy); }), '#8a5a3a', 3);
    C(capP(wx - 8, wy - 70, wx - 34, wy - 6, 11, 9), '#4a4058', null); C(rrP(wx - 52, wy - 10, 32, 12, 6), '#3a2a2a', null);
    C(capP(wx + 8, wy - 70, wx + 30, wy - 8, 11, 9), '#5a5068', null); C(rrP(wx + 22, wy - 12, 36, 12, 6), '#3a2a2a', null);
    const cloak = blobP([[wx - 6, wy - 178], [wx + 30, wy - 160], [wx + 40, wy - 110], [wx + 42, wy - 66], [wx + 10, wy - 58], [wx - 40, wy - 54], [wx - 62, wy - 66], [wx - 52, wy - 120], [wx - 34, wy - 168]]);
    C(cloak, RUST, '#5a1f2a');
    const lampClipW = (() => { const g2 = ctx.createRadialGradient(wx + 72 * WK, wy - 100 * WK, 0, wx + 72 * WK, wy - 100 * WK, 200); g2.addColorStop(0, '#000'); g2.addColorStop(0.6, '#000'); g2.addColorStop(1, 'rgba(0,0,0,0)'); return g2; })();
    rimLift(cloak, '#fbf0e0', 0.5, 4, 4); rimLift(cloak, GOLD, 0.85, -6, 0, lampClipW); ink(cloak, 3);
    ink(P(p => { p.moveTo(wx - 20, wy - 140); p.quadraticCurveTo(wx - 30, wy - 100, wx - 36, wy - 62); }), 2, rgba(INK, 0.7));
    C(capP(wx - 14, wy - 150, wx - 38, wy - 118, 10, 9), '#9a4430', null);
    const hood = blobP([[wx - 34, wy - 170], [wx - 46, wy - 200], [wx - 62, wy - 238], [wx - 22, wy - 240], [wx + 14, wy - 232], [wx + 32, wy - 206], [wx + 28, wy - 176], [wx - 2, wy - 166]]);
    C(hood, '#c4623e', '#5a1f2a'); rimLift(hood, '#fbf0e0', 0.5, 4, 4); ink(hood, 3);
    const face = blobP([[wx + 6, wy - 222], [wx + 26, wy - 214], [wx + 31, wy - 192], [wx + 22, wy - 178], [wx + 6, wy - 188]]);
    C(face, '#f2d2b0', ROSE, 2);
    fillP(ctx, ellP(wx + 22, wy - 202, 2.5, 3.5), INK); fillP(ctx, ellP(wx + 18, wy - 190, 4, 2.5), rgba(ROSE, 0.8));
    C(polyP([[wx - 26, wy - 176], [wx - 70, wy - 168], [wx - 86, wy - 150], [wx - 58, wy - 154], [wx - 22, wy - 160]]), GOLD, '#b88a2a', 2.5);
    C(capP(wx + 10, wy - 150, wx + 62, wy - 128, 10, 9), '#c4623e', null);
    const lx = wx + 72, ly = wy - 100;
    ink(P(p => { p.moveTo(wx + 64, wy - 130); p.lineTo(lx, ly - 22); }), 2);
    blot(lx, ly, 70, GOLD, 0.7); blot(lx, ly, 30, '#fff6d8', 0.9);
    C(rrP(lx - 14, ly - 22, 28, 40, 6), 'rgba(255,240,190,0.85)', null, 2.5);
    fillP(ctx, ellP(lx, ly, 7, 10), '#fffaf0');
    ink(P(p => { p.moveTo(lx - 18, ly - 22); p.lineTo(lx + 18, ly - 22); p.moveTo(lx - 16, ly + 18); p.lineTo(lx + 16, ly + 18); }), 4, '#5a3a2a');
    for (const [dx, dy, rr] of [[10, -34, 3], [-8, -56, 2.4], [16, -76, 2], [2, -96, 1.6]]) { blot(lx + dx, ly + dy, rr * 5, GOLD, 0.5); fillP(ctx, ellP(lx + dx, ly + dy, rr, rr), '#fffaf0'); }
    ctx.restore(); SC = 1;

    // ---------- fox ----------
    const fx = 1110, fy = g(fx) - 2, FOX = '#d9733a', FK = 1.8;
    ctx.save(); ctx.filter = 'blur(5px)'; fillP(ctx, ellP(fx, fy + 4, 130, 13), rgba(DEEP, 0.55)); ctx.restore();
    ctx.save(); ctx.translate(fx, fy); ctx.scale(FK, FK); ctx.translate(-fx, -fy); SC = FK;
    C(blobP([[fx - 38, fy - 30], [fx - 74, fy - 56], [fx - 92, fy - 44], [fx - 70, fy - 22], [fx - 42, fy - 16]]), FOX, '#8a3a2a', 2.5);
    C(polyP([[fx - 82, fy - 52], [fx - 96, fy - 46], [fx - 84, fy - 36]]), '#fbf4e4', null, 2);
    for (const dx of [-28, -14, 14, 26]) C(rrP(fx + dx - 4, fy - 18, 8, 18, 3), dx < 0 ? '#a24a2a' : '#7a3424', null, 2);
    C(blobP([[fx - 40, fy - 32], [fx + 20, fy - 40], [fx + 36, fy - 26], [fx + 20, fy - 14], [fx - 36, fy - 14]]), FOX, '#8a3a2a', 2.5);
    C(polyP([[fx + 22, fy - 40], [fx + 30, fy - 70], [fx + 40, fy - 52], [fx + 52, fy - 70], [fx + 56, fy - 44], [fx + 76, fy - 36], [fx + 54, fy - 24], [fx + 30, fy - 26]]), FOX, '#8a3a2a', 2.5);
    C(polyP([[fx + 40, fy - 32], [fx + 72, fy - 36], [fx + 54, fy - 25], [fx + 34, fy - 26]]), '#fbf4e4', null, 0.01);
    fillP(ctx, ellP(fx + 50, fy - 43, 2.6, 3), INK); fillP(ctx, ellP(fx + 76, fy - 36, 3, 3), INK);
    ctx.restore(); SC = 1;

    // dark foreground plant in the bottom-right corner, partly out of frame: deep indigo washes with a pooled edge
    for (const [ang, len, wd] of [[-2.6, 190, 28], [-2.3, 250, 34], [-2.0, 290, 38], [-1.75, 320, 40], [-1.5, 280, 36], [-1.25, 230, 32], [-1.0, 180, 28], [-2.85, 130, 22]]) {
      const bx = 1850, by = 1130, ex = bx + Math.cos(ang) * len, ey = by + Math.sin(ang) * len, cx = bx + Math.cos(ang + 0.2) * len * 0.55, cy = by + Math.sin(ang + 0.2) * len * 0.55, nx = -Math.sin(ang) * wd, ny = Math.cos(ang) * wd;
      wash([[bx - nx * 0.3, by - ny * 0.3], [cx - nx * 1.1, cy - ny * 1.1], [ex, ey], [cx + nx * 1.1, cy + ny * 1.1], [bx + nx * 0.3, by + ny * 0.3]], mix(INDIGO, DEEP, 0.4), 0.95, 1.5, 2, 4, 0.6);
    }
    wash([[1700, 1100], [1780, 1010], [1920, 980], [1960, 1100]], mix(INDIGO, DEEP, 0.4), 0.95, 2, 2, 6, 0);
    // ---------- paper grain over everything (about 10%) ----------
    overlayGrain(ctx, 99, 0.10, 'multiply', 480, 270);
    overlayGrain(ctx, 98, 0.10, 'overlay', 240, 135);

    // ---------- label card: a torn paper slip with a wash swatch strip ----------
    const LX = 32, LY = 902, LWd = 560, LH = 146;
    ctx.save(); ctx.shadowColor = 'rgba(40,30,50,0.35)'; ctx.shadowBlur = 10; ctx.shadowOffsetY = 3;
    fillP(ctx, blobP(wob([[LX, LY], [LX + LWd / 2, LY - 3], [LX + LWd, LY], [LX + LWd + 3, LY + LH / 2], [LX + LWd, LY + LH], [LX + LWd / 2, LY + LH + 3], [LX, LY + LH], [LX - 3, LY + LH / 2]], 4)), '#f8f1e2'); ctx.restore();
    htext(ctx, '09 · Painterly / watercolor', LX + 28, LY + 56, { size: 36, weight: 700, fill: INK });
    [INDIGO, VIOLET, ROSE, SAGE, RUST, GOLD].forEach((c, i) => { const x = LX + 28 + i * 84, y = LY + 78; wash([[x, y], [x + 68, y + 2], [x + 66, y + 44], [x + 2, y + 42]], c, 0.95, 1, 2, 4, 0.5); });
  },
  posterize: 12,
};
