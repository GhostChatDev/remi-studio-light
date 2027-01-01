// Style 10 Chibi / cute. 2.5 heads tall, big low-set sparkly eyes, mitten hands, round soft shapes, pastels with ONE saturated
// accent per character, outlines in a darker version of each fill (never black). Background: no outlines, softer colours.
GENRES['10'] = {
  draw(ctx) {
    const r = RNG(1010);
    const LAV = '#b8a6e0', PINK = '#f6b8c8', PEACH = '#ffd8b0', MINT = '#9ee0b0', SKY = '#a8c8f0', FOXC = '#ffb88a', RED = '#ff4d6d', TEAL = '#16b6d8', CREAM = '#fff4dc', PLUM = '#4a2f5e';
    const dk = (c, t = 0.45) => mix(c, PLUM, t);
    // cute shape: fill, soft shade crescent away from the top-left light, outline in a darker shade of the same fill
    let SC = 1; // scale of the figure being drawn: outlines keep one weight across the picture
    const K = (path, fill, lw = 5, shade = true) => cel(ctx, path, fill, shade ? mix(fill, '#8a6ab8', 0.22) : null, dk(fill), lw * (SC !== 1 ? 1.1 / SC : 1), 0, -10 / SC, -10 / SC);
    // soft rim band on the side facing the light (inside the shape), outline redrawn on top
    const RIM = (path, fill, col, dx, dy, lw = 5, clip = null) => { const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d'); x.setTransform(ctx.getTransform());
      x.fillStyle = col; x.fill(path); x.globalCompositeOperation = 'destination-out'; x.translate(dx, dy); x.fill(path);
      if (clip) { x.globalCompositeOperation = 'destination-in'; x.setTransform(1, 0, 0, 1, 0, 0); x.fillStyle = clip; x.fillRect(0, 0, W, H); }
      ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.drawImage(c, 0, 0); ctx.restore(); strokeP(ctx, path, dk(fill), lw * (SC !== 1 ? 1.1 / SC : 1)); };
    const soft = (x, y, rad, col, a) => { const g = ctx.createRadialGradient(x, y, 0, x, y, rad); g.addColorStop(0, rgba(col, a)); g.addColorStop(1, rgba(col, 0)); ctx.fillStyle = g; ctx.fillRect(x - rad, y - rad, rad * 2, rad * 2); };
    const sparkle = (x, y, s, col = '#fff') => fillP(ctx, P(p => { p.moveTo(x, y - s); p.quadraticCurveTo(x, y, x + s, y); p.quadraticCurveTo(x, y, x, y + s); p.quadraticCurveTo(x, y, x - s, y); p.quadraticCurveTo(x, y, x, y - s); }), col);

    // ---------- sky: pastel dusk ----------
    vgradFill(ctx, 0, 0, W, H, [[0, '#9f8fd8'], [0.35, LAV], [0.6, PINK], [0.78, PEACH], [1, PEACH]]);
    // puffy clouds
    for (const [x, y, s] of [[760, 170, 1], [1260, 260, 0.8], [1700, 140, 0.9], [120, 470, 0.7]]) {
      const cp = new Path2D(); for (const [dx, dy, rr] of [[-60, 10, 40], [-20, -12, 52], [34, -4, 44], [76, 12, 32]]) { cp.moveTo(x + dx * s + rr * s, y + dy * s); cp.arc(x + dx * s, y + dy * s, rr * s, 0, 7); }
      cp.rect(x - 60 * s, y + 10 * s, 136 * s, 32 * s); ctx.fillStyle = 'rgba(255,240,250,0.55)'; ctx.fill(cp, 'nonzero');
    }
    // stars: round 5-point stars and sparkles
    for (const [x, y, s] of [[620, 110, 14], [980, 70, 10], [1220, 150, 12], [1560, 90, 10], [520, 300, 9], [1420, 330, 9], [1860, 260, 11], [90, 140, 9]]) { fillP(ctx, blobP(star(x, y, s, s * 0.5)), '#fff6b0'); }
    for (const [x, y, s] of [[840, 260, 8], [1100, 330, 6], [1700, 330, 7], [380, 420, 6], [1980 - 300, 40, 6]]) sparkle(x, y, s, '#ffffff');
    // moon with a sleepy face
    const mx = 320, my = 210;
    soft(mx, my, 220, '#fff4c0', 0.45);
    fillP(ctx, ellP(mx, my, 96, 96), '#fff3c4');
    fillP(ctx, ellP(mx + 8, my + 8, 90, 90), '#ffe9a8'); fillP(ctx, ellP(mx - 6, my - 6, 84, 84), '#fff3c4');
    strokeP(ctx, P(p => { p.arc(mx - 30, my + 4, 12, 0.2, Math.PI - 0.2); }), '#d8b070', 5);
    strokeP(ctx, P(p => { p.arc(mx + 30, my + 4, 12, 0.2, Math.PI - 0.2); }), '#d8b070', 5);
    strokeP(ctx, P(p => { p.arc(mx, my + 26, 9, 0.3, Math.PI - 0.3); }), '#d8b070', 4);
    fillP(ctx, ellP(mx - 52, my + 28, 14, 8), 'rgba(255,170,170,0.6)'); fillP(ctx, ellP(mx + 52, my + 28, 14, 8), 'rgba(255,170,170,0.6)');

    // ---------- distant hills: round pastel bumps, 3 layers, no outlines ----------
    const bumps = (base, list, col) => { ctx.fillStyle = col; ctx.beginPath(); ctx.moveTo(0, H); ctx.lineTo(0, base); for (const [x, rr, h] of list) ctx.ellipse(x, base, rr, h, 0, Math.PI, 0); ctx.lineTo(W, base); ctx.lineTo(W, H); ctx.fill(); for (const [x, rr, h] of list) { ctx.beginPath(); ctx.ellipse(x, base, rr, h, 0, Math.PI, 0); ctx.fill(); } };
    bumps(620, [[80, 220, 120], [460, 260, 150], [900, 240, 110], [1300, 280, 140], [1720, 260, 130], [2050, 200, 100]], '#d8b8e8');
    bumps(690, [[240, 260, 110], [680, 220, 90], [1080, 260, 120], [1500, 240, 100], [1900, 260, 110]], '#c4c0ea');
    bumps(750, [[0, 240, 80], [420, 280, 90], [860, 220, 70], [1260, 260, 90], [1700, 280, 80]], '#b0d8d0');
    // round trees on the near bumps
    for (const [x, y, s] of [[300, 690, 1], [380, 700, 0.8], [1265, 700, 0.9], [1560, 690, 1], [1620, 700, 0.7]]) { ctx.fillStyle = '#c69aa0'; ctx.fillRect(x - 4 * s, y - 10 * s, 8 * s, 30 * s); fillP(ctx, ellP(x, y - 26 * s, 24 * s, 28 * s), '#8fcab8'); fillP(ctx, ellP(x - 7 * s, y - 34 * s, 9 * s, 10 * s), '#b4e2d2'); }

    // ---------- main hill (play layer) ----------
    const g = x => 812 + 0.00011 * (x - 720) ** 2 - (x > 1300 ? 0.00025 * (x - 1300) ** 2 * Math.max(0, 1 - (x - 1300) / 900) : 0);
    const hill = P(p => { p.moveTo(-10, H + 10); for (let x = -10; x <= W + 10; x += 8) p.lineTo(x, g(x)); p.lineTo(W + 10, H + 10); p.closePath(); });
    fillP(ctx, hill, MINT);
    ctx.save(); ctx.clip(hill); ctx.fillStyle = '#86d0a0'; ctx.beginPath(); ctx.moveTo(0, H); for (let x = 0; x <= W; x += 10) ctx.lineTo(x, g(x) + 110 + Math.sin(x * 0.008) * 18); ctx.lineTo(W, H); ctx.fill(); ctx.restore();
    strokeP(ctx, P(p => { p.moveTo(-10, g(-10)); for (let x = -10; x <= W + 10; x += 8) p.lineTo(x, g(x)); }), dk(MINT, 0.35), 5);
    // round grass tufts + flowers
    for (let x = 30; x < W; x += 70 + r() * 60) { const y = g(x) + 4; fillP(ctx, P(p => { p.moveTo(x - 14, y); p.quadraticCurveTo(x - 12, y - 18, x - 4, y - 22); p.quadraticCurveTo(x - 2, y - 10, x, y - 8); p.quadraticCurveTo(x + 4, y - 26, x + 12, y - 20); p.quadraticCurveTo(x + 12, y - 6, x + 14, y); p.closePath(); }), '#7ccc98'); }
    for (let i = 0; i < 34; i++) { const x = r() * W, y = g(x) + 26 + r() * 180, c = [PINK, '#fff', '#ffe08a', LAV][i % 4]; for (let k = 0; k < 5; k++) { const a = k / 5 * Math.PI * 2; fillP(ctx, ellP(x + Math.cos(a) * 6, y + Math.sin(a) * 6, 5, 5), c); } fillP(ctx, ellP(x, y, 4, 4), '#ffc060'); }

    // ---------- ruined tower: rounded pastel stones ----------
    const tx = 1440, tw = 190, tb = g(tx + tw / 2) + 10, tt = 380;
    const top = [[tx, tt + 70], [tx + 28, tt + 40], [tx + 28, tt + 10], [tx + 62, tt + 10], [tx + 62, tt + 46], [tx + 92, tt + 46], [tx + 110, tt + 90], [tx + 128, tt + 64], [tx + 150, tt + 120], [tx + tw, tt + 150]];
    const towerP = blobP([[tx - 6, tb], [tx - 2, tt + 200], ...top, [tx + tw + 2, tt + 260], [tx + tw + 6, tb]]);
    const STONE = '#d6c8e8';
    ctx.save(); ctx.beginPath(); ctx.rect(0, 0, W, tb + 1); ctx.clip();
    K(towerP, STONE, 5);
    ctx.save(); ctx.clip(towerP);
    for (let y = tb - 36, row = 0; y > tt; y -= 36, row++) for (let x = tx + (row % 2 ? -20 : 14); x < tx + tw; x += 68) { if (r() < 0.75) fillP(ctx, rrP(x + 4, y + 4, 60, 28, 12), r() < 0.5 ? '#e4d8f2' : '#cbbadf'); }
    ctx.restore();
    strokeP(ctx, towerP, dk(STONE), 5);
    ctx.restore();
    for (let x = tx - 4; x < tx + tw + 10; x += 22) { const y = tb + 2; fillP(ctx, P(p => { p.moveTo(x - 12, y); p.quadraticCurveTo(x - 8, y - 16, x - 2, y - 18); p.quadraticCurveTo(x, y - 8, x + 2, y - 6); p.quadraticCurveTo(x + 6, y - 20, x + 12, y - 14); p.quadraticCurveTo(x + 12, y - 4, x + 14, y); p.closePath(); }), '#7ccc98'); }
    // ivy
    for (const [x, y] of [[tx + 6, tb - 60], [tx + 18, tb - 120], [tx + 10, tb - 170], [tx + tw - 10, tb - 220], [tx + tw - 22, tb - 270]]) { fillP(ctx, ellP(x, y, 14, 10, -0.5), '#86d0a0'); strokeP(ctx, ellP(x, y, 14, 10, -0.5), dk('#86d0a0', 0.3), 3); }
    // round lit window, a small dark one, a door
    soft(tx + 95, tt + 250, 90, '#fff0a0', 0.6);
    K(ellP(tx + 95, tt + 250, 30, 30), '#ffe680', 5, false); strokeP(ctx, P(p => { p.moveTo(tx + 65, tt + 250); p.lineTo(tx + 125, tt + 250); p.moveTo(tx + 95, tt + 220); p.lineTo(tx + 95, tt + 280); }), dk('#ffe680'), 4);
    K(ellP(tx + 52, tt + 420, 18, 20), '#8a7ab0', 4, false);
    K(P(p => { p.moveTo(tx + 108, tb - 2); p.lineTo(tx + 108, tb - 70); p.arc(tx + 136, tb - 70, 28, Math.PI, 0); p.lineTo(tx + 164, tb - 2); p.closePath(); }), '#a88a9a', 5, false);
    for (const [x, y, w, h] of [[tx - 62, tb - 20, 44, 26], [tx + tw + 14, tb - 16, 38, 22], [tx - 110, tb - 4, 28, 18]]) K(rrP(x, y, w, h, 10), STONE, 4);

    // tower cast shadow on the grass (moon top-left: it falls to the right), soft and lavender
    ctx.save(); ctx.clip(hill); fillP(ctx, P(p => { p.moveTo(tx + tw, tb - 4); p.lineTo(tx + tw + 270, tb + 6); p.quadraticCurveTo(tx + tw + 300, tb + 26, tx + tw + 240, tb + 32); p.lineTo(tx - 20, tb + 22); p.quadraticCurveTo(tx - 40, tb + 8, tx, tb - 4); p.closePath(); }), 'rgba(110,90,170,0.22)'); ctx.restore();
    // ---------- fireflies ----------
    for (const [x, y, s] of [[560, 610, 1], [1040, 600, 0.9], [1190, 650, 0.8], [960, 470, 1], [1290, 560, 0.8], [1360, 700, 0.8], [470, 700, 0.9], [1160, 470, 0.8], [560, 430, 0.8]]) {
      soft(x, y, 26 * s, '#fff59a', 0.8); fillP(ctx, ellP(x, y, 7 * s, 7 * s), '#fffbd8'); sparkle(x + 12 * s, y - 12 * s, 5 * s, '#ffffff');
    }

    // ---------- wanderer (chibi, 2.5 heads, faces right, a happy walking step) ----------
    const wx = 768, wy = g(wx) - 2, WK = 1.4;
    soft(wx + 102 * WK, wy - 70 * WK, 260, '#fff0a0', 0.55);
    fillP(ctx, ellP(wx + 14, wy + 4, 130, 18), 'rgba(80,120,110,0.28)'); fillP(ctx, ellP(wx + 14, wy + 4, 76, 10), 'rgba(80,120,110,0.22)');
    const RIMC = '#f4fbff', WARMC = '#fff0a0';
    const lampClip = (() => { const g2 = ctx.createRadialGradient(wx + 102 * WK, wy - 66 * WK, 0, wx + 102 * WK, wy - 66 * WK, 190); g2.addColorStop(0, '#000'); g2.addColorStop(0.6, '#000'); g2.addColorStop(1, 'rgba(0,0,0,0)'); return g2; })();
    ctx.save(); ctx.translate(wx, wy); ctx.scale(WK, WK); ctx.translate(-wx, -wy); SC = WK;
    const CLOAK = SKY, HOOD = '#b8d4f6', SKIN = '#ffe2cc', BOOT = '#c69aa0';
    // feet (back foot behind, front foot stepping forward)
    K(ellP(wx - 26, wy - 10, 20, 13, -0.2), BOOT, 4);
    K(capP(wx - 14, wy - 50, wx - 24, wy - 18, 12, 11), '#9aa8d8', 4);
    // body: little bell cloak
    { const bd = blobP([[wx - 6, wy - 104], [wx + 34, wy - 92], [wx + 46, wy - 50], [wx + 40, wy - 30], [wx, wy - 26], [wx - 42, wy - 30], [wx - 50, wy - 54], [wx - 40, wy - 94]]); K(bd, CLOAK, 5); RIM(bd, CLOAK, RIMC, 5, 5); RIM(bd, CLOAK, WARMC, -6, 0, 5, lampClip); }
    K(capP(wx + 14, wy - 46, wx + 26, wy - 16, 12, 11), '#9aa8d8', 4);
    K(ellP(wx + 32, wy - 10, 21, 13, 0.1), BOOT, 4);
    // back mitten
    K(ellP(wx - 44, wy - 62, 14, 14), HOOD, 4);
    // scarf: the one saturated accent
    K(rrP(wx - 36, wy - 112, 74, 22, 11), RED, 5);
    K(blobP([[wx - 30, wy - 102], [wx - 70, wy - 96], [wx - 80, wy - 74], [wx - 56, wy - 84], [wx - 22, wy - 92]]), RED, 5);
    // head: big hood with a little pointed tip, face low and big
    const hx = wx + 2, hy = wy - 172;
    { const hd = blobP([[hx - 70, hy + 20], [hx - 84, hy - 40], [hx - 104, hy - 78], [hx - 40, hy - 70], [hx + 10, hy - 72], [hx + 60, hy - 50], [hx + 74, hy + 4], [hx + 58, hy + 52], [hx, hy + 70], [hx - 56, hy + 56]]); K(hd, HOOD, 6); RIM(hd, HOOD, RIMC, 6, 6, 6); }
    K(blobP([[hx - 10, hy - 34], [hx + 38, hy - 34], [hx + 58, hy + 4], [hx + 48, hy + 42], [hx + 6, hy + 52], [hx - 22, hy + 30], [hx - 26, hy - 6]]), SKIN, 5);
    // hair fringe
    fillP(ctx, blobP([[hx - 14, hy - 30], [hx + 44, hy - 34], [hx + 50, hy - 16], [hx + 34, hy - 20], [hx + 22, hy - 8], [hx + 8, hy - 18], [hx - 12, hy - 4]]), '#9a6a7a');
    // eyes: big, set low, sparkly
    for (const ex of [hx + 4, hx + 42]) {
      fillP(ctx, ellP(ex, hy + 14, 11, 15), PLUM); fillP(ctx, ellP(ex, hy + 20, 8, 7), '#7a5ab0');
      fillP(ctx, ellP(ex - 3, hy + 7, 5, 6), '#fff'); fillP(ctx, ellP(ex + 4, hy + 22, 2.5, 2.5), '#fff');
    }
    fillP(ctx, ellP(hx - 8, hy + 36, 10, 6), 'rgba(255,140,160,0.6)'); fillP(ctx, ellP(hx + 54, hy + 36, 9, 6), 'rgba(255,140,160,0.6)');
    strokeP(ctx, P(p => { p.moveTo(hx + 18, hy + 36); p.quadraticCurveTo(hx + 24, hy + 42, hx + 30, hy + 36); }), dk(SKIN, 0.6), 3.5);
    // front arm + mitten holding the lantern pole
    K(capP(wx + 22, wy - 84, wx + 54, wy - 74, 11, 11), CLOAK, 4);
    strokeP(ctx, P(p => { p.moveTo(wx + 56, wy - 76); p.quadraticCurveTo(wx + 80, wy - 104, wx + 100, wy - 96); }), '#a07a60', 6);
    const lx = wx + 102, ly = wy - 66;
    strokeP(ctx, P(p => { p.moveTo(wx + 100, wy - 96); p.lineTo(lx, ly - 20); }), '#a07a60', 3);
    soft(lx, ly, 70, '#fff3a0', 0.9);
    K(rrP(lx - 16, ly - 20, 32, 38, 12), '#fff2a8', 4, false);
    fillP(ctx, ellP(lx, ly, 8, 11), '#ffffff'); fillP(ctx, ellP(lx, ly + 2, 5, 6), '#ffd060');
    K(rrP(lx - 19, ly - 26, 38, 10, 5), '#e0a0b0', 4, false); K(rrP(lx - 17, ly + 14, 34, 9, 4), '#e0a0b0', 4, false);
    K(ellP(wx + 56, wy - 76, 14, 14), HOOD, 4);
    for (const [dx, dy, rr] of [[10, -30, 3], [-8, -50, 2.4], [14, -70, 2], [2, -88, 1.6]]) { soft(lx + dx, ly + dy, rr * 5, '#fff3a0', 0.8); sparkle(lx + dx, ly + dy, rr * 1.6, '#ffffff'); }
    ctx.restore(); SC = 1;

    // ---------- fox (chibi: big head, tiny body, saturated teal bandana is its accent) ----------
    const fx = 1090, fy = g(fx) - 2, FK = 1.3;
    fillP(ctx, ellP(fx + 10, fy + 3, 96, 13), 'rgba(80,120,110,0.28)');
    ctx.save(); ctx.translate(fx, fy); ctx.scale(FK, FK); ctx.translate(-fx, -fy); SC = FK;
    K(blobP([[fx - 30, fy - 30], [fx - 74, fy - 64], [fx - 92, fy - 46], [fx - 76, fy - 20], [fx - 36, fy - 14]]), FOXC, 5);
    fillP(ctx, blobP([[fx - 76, fy - 62], [fx - 92, fy - 48], [fx - 86, fy - 34], [fx - 72, fy - 48]]), CREAM);
    for (const dx of [-22, 8]) K(rrP(fx + dx - 7, fy - 20, 14, 20, 7), '#f09a70', 4);
    K(ellP(fx - 8, fy - 26, 32, 20), FOXC, 5);
    for (const dx of [-12, 18]) K(rrP(fx + dx - 7, fy - 16, 14, 16, 7), FOXC, 4);
    K(polyP([[fx + 2, fy - 44], [fx + 46, fy - 44], [fx + 24, fy - 22]]), TEAL, 4, false);
    // head
    const hfx = fx + 34, hfy = fy - 60;
    K(blobP([[hfx - 22, hfy - 22], [hfx - 22, hfy - 52], [hfx - 2, hfy - 32]]), FOXC, 4);
    K(blobP([[hfx + 8, hfy - 30], [hfx + 22, hfy - 56], [hfx + 30, hfy - 24]]), FOXC, 4);
    K(ellP(hfx, hfy, 32, 28), FOXC, 5);
    fillP(ctx, blobP([[hfx + 2, hfy + 6], [hfx + 30, hfy - 4], [hfx + 40, hfy + 6], [hfx + 22, hfy + 24], [hfx - 4, hfy + 22]]), CREAM);
    fillP(ctx, ellP(hfx + 40, hfy + 4, 5, 4.5), PLUM);
    fillP(ctx, ellP(hfx + 12, hfy - 4, 6.5, 9), PLUM); fillP(ctx, ellP(hfx + 10, hfy - 8, 2.6, 3), '#fff');
    fillP(ctx, ellP(hfx + 4, hfy + 10, 7, 4), 'rgba(255,120,140,0.55)');
    ctx.restore(); SC = 1;

    // foreground: a deeper-mint leafy plant in the bottom-right corner, partly out of frame (darker than the hill, soft outline)
    { const FGC = '#5fae92';
      for (const [ang, len, wd] of [[-2.6, 190, 28], [-2.3, 250, 34], [-2.0, 290, 38], [-1.75, 320, 40], [-1.5, 280, 36], [-1.25, 230, 32], [-1.0, 180, 28], [-2.85, 130, 22]]) {
        const bx = 1850, by = 1130, ex = bx + Math.cos(ang) * len, ey = by + Math.sin(ang) * len, cx = bx + Math.cos(ang + 0.2) * len * 0.55, cy = by + Math.sin(ang + 0.2) * len * 0.55, nx = -Math.sin(ang) * wd, ny = Math.cos(ang) * wd;
        const leaf = P(p => { p.moveTo(bx - nx * 0.3, by - ny * 0.3); p.quadraticCurveTo(cx - nx * 1.4, cy - ny * 1.4, ex, ey); p.quadraticCurveTo(cx + nx * 1.4, cy + ny * 1.4, bx + nx * 0.3, by + ny * 0.3); p.closePath(); });
        K(leaf, FGC, 5); strokeP(ctx, P(p => { p.moveTo(bx, by); p.quadraticCurveTo(cx, cy, ex, ey); }), dk(FGC, 0.25), 3);
      }
      fillP(ctx, ellP(1900, 1130, 170, 80), FGC); }
    // ---------- label card ----------
    const LX = 32, LY = 902, LWd = 560, LH = 146;
    K(rrP(LX, LY, LWd, LH, 26), '#fff6fa', 5, false);
    htext(ctx, '10 · Chibi / cute', LX + 28, LY + 56, { size: 36, weight: 800, fill: PLUM });
    sparkle(LX + LWd - 40, LY + 32, 12, '#ffcc4d');
    [LAV, PINK, MINT, SKY, FOXC, RED].forEach((c, i) => { const x = LX + 28 + i * 84, y = LY + 78; fillP(ctx, rrP(x, y, 68, 44, 22), c); strokeP(ctx, rrP(x, y, 68, 44, 22), dk(c), 4); });
  },
};
