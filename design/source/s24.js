// Style 24 — Steampunk cartoon HD. 1920x1080. Clean chunky cartoon shapes with even dark-brown ink lines, soft two-tone
// shading (one shade tone, its edge blurred a little), a warm brass / copper / teal palette. Rivets, gears and pipes are
// worked into the tower and the lantern; the fox has a riveted copper back plate, a wind-up key and one brass leg.
// Light: the moon top-left is the key (shade falls bottom-right); the lantern adds a warm edge. Same scene as every style picture.
GENRES['24'] = {
  posterize: 4,
  draw(ctx) {
    const r = RNG(2424), L = '#2a1810', LW = 5;
    const GP = [[0, 0.84], [0.15, 0.80], [0.40, 0.755], [0.58, 0.745], [0.78, 0.725], [0.92, 0.75], [1.0, 0.78]];
    const gyN = u => { for (let i = 0; i < GP.length - 1; i++) { const [a, ya] = GP[i], [b, yb] = GP[i + 1]; if (u <= b) { const t = (u - a) / (b - a); return ya + (yb - ya) * (1 - Math.cos(t * Math.PI)) / 2; } } return GP[GP.length - 1][1]; };
    const gy = x => gyN(x / W) * H;
    const C = {
      brass: '#e6ae44', brassS: '#a8722c', brassH: '#fff0a8', copper: '#d8703c', copperS: '#9a4426', copperH: '#ffb48a', patina: '#5ab0a0',
      teal: '#2e8c8c', tealS: '#1d5e66', tealH: '#7ad0c8', leather: '#8a5432', leatherS: '#5a321e', trous: '#5e4034', trousS: '#3e2822',
      skin: '#ffd4ae', skinS: '#e8a084', scarf: '#e8743a', scarfS: '#b04a2a', stone: '#b0a08a', stoneS: '#7e705e', stoneL: '#d0c2a8',
      fox: '#f0843a', foxS: '#b85428', cream: '#fff2dc', creamS: '#e0c8b0', grass: '#5e8448', grassS: '#3e6040', grassL: '#86a85a',
      glow: '#ffd070', glass: '#ffe7a0', iron: '#4a3e3a', ironS: '#2e2624', wood: '#7a4a2a', woodS: '#55301c',
    };
    // ---------- helpers ----------
    const cres = (path, dx, dy, col, blur = 0, alpha = 1) => { ctx.save(); ctx.clip(path); if (blur) ctx.filter = `blur(${blur}px)`; ctx.globalAlpha = alpha;
      const q = new Path2D(); q.addPath(path, new DOMMatrix().translate(dx, dy)); q.rect(-4000, -4000, 12000, 12000); ctx.fillStyle = col; ctx.fill(q, 'evenodd'); ctx.restore(); };
    // two-tone part: base, one soft shade on the bottom-right, optional shine (metal), optional warm lantern edge, ink line
    const T = (path, base, shade, o = {}) => {
      ctx.fillStyle = base; ctx.fill(path);
      if (shade) cres(path, -(o.sd ?? 13), -(o.sd ?? 13), shade, 1.6);
      if (o.shine) cres(path, o.shine, o.shine, o.shineC || C.brassH, 1, 0.9);
      if (o.warm) cres(path, -o.warm, o.wy ?? -2, rgba('#ffc070', 0.8), 2);
      if (o.lw !== 0) { ctx.save(); ctx.lineJoin = 'round'; ctx.lineCap = 'round'; ctx.lineWidth = o.lw ?? LW; ctx.strokeStyle = o.line || L; ctx.stroke(path); ctx.restore(); }
    };
    const line = (pts, col, lw, smooth = true) => { ctx.save(); ctx.lineCap = 'round'; ctx.lineJoin = 'round'; ctx.strokeStyle = col; ctx.lineWidth = lw; ctx.stroke(smooth ? blobP(pts, false) : polyP(pts, false)); ctx.restore(); };
    const rivet = (x, y, rr = 4.5, base = C.brass) => { fillP(ctx, ellP(x, y, rr + 1.5, rr + 1.5), L); fillP(ctx, ellP(x, y, rr, rr), base); fillP(ctx, ellP(x - rr * 0.35, y - rr * 0.35, rr * 0.4, rr * 0.4), C.brassH); };
    const gearP = (cx, cy, ro, n, th, rot = 0) => { const pts = []; for (let i = 0; i < n; i++) { const a = rot + i * Math.PI * 2 / n, s = Math.PI / n; for (const [da, rr] of [[-s * 0.95, ro - th], [-s * 0.5, ro], [s * 0.5, ro], [s * 0.95, ro - th]]) pts.push([cx + Math.cos(a + da) * rr, cy + Math.sin(a + da) * rr]); } return polyP(pts); };
    const gear = (cx, cy, ro, n, rot, base = C.brass, shade = C.brassS, spokes = true) => {
      T(gearP(cx, cy, ro, n, ro * 0.18, rot), base, shade, { shine: 5 });
      const inner = ellP(cx, cy, ro * 0.62, ro * 0.62); ctx.save(); ctx.lineWidth = 3.5; ctx.strokeStyle = rgba(L, 0.7); ctx.stroke(inner); ctx.restore();
      if (spokes) for (let k = 0; k < 4; k++) { const a = rot + k * Math.PI / 2 + 0.4; ctx.save(); ctx.fillStyle = rgba(L, 0.85); ctx.fill(ellP(cx + Math.cos(a) * ro * 0.38, cy + Math.sin(a) * ro * 0.38, ro * 0.13, ro * 0.13)); ctx.restore(); }
      T(ellP(cx, cy, ro * 0.2, ro * 0.2), shade, null, { lw: 3.5 }); fillP(ctx, ellP(cx, cy, ro * 0.08, ro * 0.08), L);
    };
    const puff = (x, y, s, a = 0.85) => { for (const [dx, dy, rr] of [[0, 0, 1], [-0.8, 0.3, 0.75], [0.8, 0.25, 0.8], [0.2, -0.6, 0.8], [-0.3, -0.25, 0.7]]) fillP(ctx, ellP(x + dx * s, y + dy * s, rr * s, rr * s * 0.9), rgba('#e8f0e8', a * 0.6)); for (const [dx, dy, rr] of [[-0.3, -0.5, 0.5], [0.4, -0.3, 0.45]]) fillP(ctx, ellP(x + dx * s, y + dy * s, rr * s, rr * s * 0.9), rgba('#ffffff', a * 0.5)); };

    // ---------- sky: teal to amber, soft rings round the moon ----------
    vgradFill(ctx, 0, 0, W, H, [[0, '#122830'], [0.3, '#1c4650'], [0.5, '#3a6460'], [0.6, '#9a7a52'], [0.7, '#e2a462'], [1, '#f0c47c']]);
    for (let i = 0; i < 44; i++) { const x = r() * W, y = r() * 420, s = 2 + r() * 4; ctx.fillStyle = rgba('#fff0c8', 0.5 + r() * 0.5); ctx.fill(polyP(star(x, y, s * 1.6, s * 0.45, 4, 0))); }
    const MX = 0.14 * W, MY = 0.18 * H;
    for (const [rr, a] of [[156, 0.05], [120, 0.07], [92, 0.09]]) fillP(ctx, ellP(MX, MY, rr, rr), rgba('#fff0c8', a));
    { const mp = ellP(MX, MY, 66, 66); T(mp, '#fff2d4', '#ecd2a8', { sd: 18, lw: 0 }); for (const [dx, dy, cr] of [[18, 14, 12], [-22, 20, 8], [10, -26, 7], [-18, -10, 5]]) fillP(ctx, ellP(MX + dx, MY + dy, cr, cr * 0.9), '#e6c89a'); }
    // a small airship far away (our own design): balloon, gondola, a lit porthole row
    { const ax = 1130, ay = 250, sil = '#2a4a50', sl = '#3e6266';
      fillP(ctx, ellP(ax, ay, 92, 34), sil); fillP(ctx, ellP(ax - 8, ay - 10, 76, 18), sl);
      for (const k of [-40, 0, 40]) line([[ax + k, ay - 32], [ax + k * 1.06, ay + 33]], rgba('#1c363c', 0.8), 3, false);
      fillP(ctx, polyP([[ax + 84, ay], [ax + 120, ay - 26], [ax + 116, ay + 22]]), sil);
      line([[ax - 30, ay + 32], [ax - 20, ay + 54]], sil, 3, false); line([[ax + 30, ay + 32], [ax + 20, ay + 54]], sil, 3, false);
      fillP(ctx, rrP(ax - 36, ay + 52, 72, 18, 7), sil);
      for (const k of [-22, -6, 10, 26]) fillP(ctx, ellP(ax + k, ay + 61, 3.2, 3.2), '#ffcc70');
      for (let i = 0; i < 3; i++) fillP(ctx, ellP(ax - 120 - i * 26, ay + 4 - i * 6, 10 + i * 5, 7 + i * 3), rgba('#c8d8d0', 0.22 - i * 0.05)); }

    // ---------- distant hills: teal layers, chunky round trees, distant chimneys ----------
    const band = (base, a1, f1, p1, a2, f2, col) => { const pts = [[0, H]]; for (let x = 0; x <= W; x += 20) pts.push([x, (base + a1 * Math.sin(x / W * f1 + p1) + a2 * Math.sin(x / W * f2)) * H]); pts.push([W, H]); fillP(ctx, blobP(pts, false), col); ctx.fillStyle = col; ctx.fillRect(0, (base + 0.06) * H, W, H); };
    band(0.60, 0.035, 7, 1, 0.015, 19, '#4e7a70');
    // two little factory chimneys on the far ridge, with soft smoke
    for (const [cx, hh] of [[300, 70], [336, 50]]) { const by = (0.60 + 0.035 * Math.sin(cx / W * 7 + 1) + 0.015 * Math.sin(cx / W * 19)) * H + 8; fillP(ctx, rrP(cx - 9, by - hh, 18, hh, 3), '#3e6660'); fillP(ctx, rrP(cx - 12, by - hh - 6, 24, 8, 3), '#3e6660'); }
    for (let i = 0; i < 5; i++) fillP(ctx, ellP(300 + i * 18, 0.6 * H - 90 - i * 22, 14 + i * 5, 10 + i * 3), rgba('#a8c0b0', 0.25 - i * 0.04));
    for (let i = 0; i < 18; i++) { const x = r() * W, y = (0.665 + 0.035 * Math.sin(x / W * 5 + 2.5)) * H; const rr = 28 + r() * 14; fillP(ctx, ellP(x, y - 22, rr, rr * 1.15), '#3a6662'); fillP(ctx, ellP(x - rr * 0.3, y - 22 - rr * 0.35, rr * 0.45, rr * 0.4), '#4a7a70'); }
    band(0.665, 0.035, 5, 2.5, 0.012, 23, '#3a6662');
    band(0.715, 0.03, 4, 0.5, 0.01, 17, '#2c5458');

    // ---------- main hill ----------
    const hillPts = []; for (let x = -20; x <= W + 20; x += 20) hillPts.push([x, gy(x)]);
    const hill = P(p => { p.moveTo(-20, H + 10); for (const [x, y] of hillPts) p.lineTo(x, y); p.lineTo(W + 20, H + 10); p.closePath(); });
    fillP(ctx, hill, C.grass);
    ctx.save(); ctx.clip(hill);
    line(hillPts.map(([x, y]) => [x, y + 6]), C.grassL, 14);
    { const g = ctx.createLinearGradient(0, 0.8 * H, 0, H); g.addColorStop(0, rgba(C.grassS, 0)); g.addColorStop(1, rgba('#2a4434', 0.9)); ctx.fillStyle = g; ctx.fillRect(0, 0.78 * H, W, H); }
    for (let i = 0; i < 14; i++) { const x = r() * W, y = gy(x) + 80 + r() * 240; fillP(ctx, ellP(x, y, 50 + r() * 70, 9 + r() * 6), rgba(C.grassS, 0.5)); }
    ctx.restore();
    const tuft = (x, y, s, col) => fillP(ctx, P(p => { p.moveTo(x - 14 * s, y); p.quadraticCurveTo(x - 10 * s, y - 16 * s, x - 14 * s, y - 26 * s); p.quadraticCurveTo(x - 2 * s, y - 14 * s, x, y - 32 * s); p.quadraticCurveTo(x + 4 * s, y - 14 * s, x + 16 * s, y - 24 * s); p.quadraticCurveTo(x + 10 * s, y - 10 * s, x + 14 * s, y); p.closePath(); }), col);
    for (let i = 0; i < 40; i++) { const x = r() * W; tuft(x, gy(x) + 4, 0.6 + r() * 0.5, C.grassL); }
    for (let i = 0; i < 22; i++) { const x = r() * W, y = gy(x) + 80 + r() * 200; tuft(x, y, 0.7 + r() * 0.6, C.grassS); }
    for (let i = 0; i < 24; i++) { const x = r() * W, y = gy(x) + 20 + r() * 220; const c = ['#ffd890', '#fff2dc', '#f0a070'][i % 3]; for (let k = 0; k < 5; k++) { const a = k * 1.256; fillP(ctx, ellP(x + Math.cos(a) * 6, y + Math.sin(a) * 6, 5, 5), c); } fillP(ctx, ellP(x, y, 4, 4), C.copper); }

    // ---------- the ruined tower: chunky stones, copper bands, gears in the broken top, a steam pipe, a porthole ----------
    const TX = 0.78 * W - 95, TW = 190, TT = 0.21 * H, TB = gy(0.78 * W) + 14;
    // tower cast shadow (moon top-left -> falls right)
    fillP(ctx, P(p => { p.moveTo(TX + TW - 10, TB - 6); p.lineTo(TX + TW + 270, TB + 6); p.quadraticCurveTo(TX + TW + 300, TB + 26, TX + TW + 240, TB + 34); p.lineTo(TX - 10, TB + 22); p.quadraticCurveTo(TX - 30, TB + 8, TX, TB - 6); p.closePath(); }), 'rgba(30,40,30,0.3)');
    // gears behind the broken top (the stone covers their lower half)
    gear(TX + 70, TT - 14, 34, 9, 0.2);
    gear(TX + 146, TT + 62, 66, 13, 0.05, C.copper, C.copperS);
    const towerP = polyP([[TX - 6, TB], [TX + 4, TT + 30], [TX + 4, TT], [TX + 46, TT], [TX + 46, TT - 24], [TX + 80, TT - 24], [TX + 84, TT + 18], [TX + 110, TT + 44], [TX + 128, TT + 16], [TX + 152, TT + 74], [TX + 172, TT + 60], [TX + TW - 4, TT + 116], [TX + TW + 6, TB]]);
    T(towerP, C.stone, null, { lw: 0 });
    ctx.save(); ctx.clip(towerP);
    fillP(ctx, polyP([[TX + 128, TT - 40], [TX + TW + 20, TT - 40], [TX + TW + 20, TB + 10], [TX + 136, TB + 10]]), C.stoneS);
    for (let row = 0, y = TT - 30; y < TB; row++, y += 50) for (let x = TX - (row & 1 ? 44 : 0); x < TX + TW; x += 88) {
      const blk = rrP(x + 5, y + 5, 78, 40, 12), shaded = x + 44 > TX + 132;
      if (!shaded) { ctx.save(); ctx.clip(blk); fillP(ctx, rrP(x + 10, y + 8, 60, 8, 4), rgba(C.stoneL, 0.8)); ctx.restore(); }
      strokeP(ctx, blk, rgba(L, 0.75), 3.5);
    }
    ctx.restore();
    T(towerP, 'rgba(0,0,0,0)', null, { lw: 4.5 });
    // copper bands (bulging a little: the tower is round) with rivets
    for (const by of [TT + 132, TB - 150]) {
      const bp = P(p => { p.moveTo(TX + 1, by - 14); p.quadraticCurveTo(TX + TW / 2, by - 2, TX + TW + 3, by - 14); p.lineTo(TX + TW + 4, by + 14); p.quadraticCurveTo(TX + TW / 2, by + 26, TX, by + 14); p.closePath(); });
      T(bp, C.copper, C.copperS, { sd: 0, lw: 4 }); ctx.save(); ctx.clip(bp); fillP(ctx, polyP([[TX + 130, by - 30], [TX + TW + 10, by - 30], [TX + TW + 10, by + 40], [TX + 136, by + 40]]), C.copperS); line([[TX + 6, by - 7], [TX + TW / 2, by + 4], [TX + 120, by]], C.copperH, 4); ctx.restore();
      for (let k = 0; k < 7; k++) { const x = TX + 18 + k * 26, t2 = (x - TX) / TW; rivet(x, by + 24 * t2 * (1 - t2), 4); }
    }
    // porthole window: brass ring, rivets, warm glass
    { const px = TX + 92, py = TT + 220;
      T(ellP(px, py, 38, 38), C.brass, C.brassS, { shine: 5, sd: 10 });
      const gl = ellP(px, py, 25, 25); const g = ctx.createRadialGradient(px - 6, py - 6, 2, px, py, 26); g.addColorStop(0, '#fff2b0'); g.addColorStop(0.6, '#ffc060'); g.addColorStop(1, '#d07a30'); ctx.fillStyle = g; ctx.fill(gl); strokeP(ctx, gl, L, 4);
      line([[px - 24, py], [px + 24, py]], rgba(L, 0.8), 3, false); line([[px, py - 24], [px, py + 24]], rgba(L, 0.8), 3, false);
      ctx.save(); ctx.clip(gl); line([[px - 18, py - 8], [px - 8, py - 18]], rgba('#ffffff', 0.8), 5, false); ctx.restore();
      for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4 + 0.39; rivet(px + Math.cos(a) * 32, py + Math.sin(a) * 32, 3); } }
    // door: planks, iron straps, rivets, ring handle
    { const dx = TX + 95, dp = P(p => { p.moveTo(dx - 36, TB); p.lineTo(dx - 36, TB - 92); p.arc(dx, TB - 92, 36, Math.PI, 0); p.lineTo(dx + 36, TB); p.closePath(); });
      T(dp, C.wood, C.woodS, { sd: 12 }); ctx.save(); ctx.clip(dp); for (const k of [-12, 12]) line([[dx + k, TB - 130], [dx + k, TB]], rgba(L, 0.6), 3, false);
      for (const sy of [TB - 100, TB - 40]) { fillP(ctx, rrP(dx - 40, sy - 7, 80, 14, 3), C.iron); for (const k of [-26, 0, 26]) rivet(dx + k, sy, 3, '#8a7a70'); } ctx.restore();
      strokeP(ctx, dp, L, 4.5); strokeP(ctx, ellP(dx + 22, TB - 66, 7, 7), C.brass, 3.5); }
    // copper steam pipe up the right side, a valve wheel, flanges, steam out of the top
    { const px = TX + TW + 26;
      const pipe = (pts) => { line(pts, L, 28, false); line(pts, C.copper, 19, false); line(pts.map(([x, y]) => [x - 4, y]), C.copperH, 5, false); };
      pipe([[px, TB + 4], [px, TB - 150 + 14]]);
      pipe([[TX + TW - 30, TT + 70], [TX + TW - 30, TT + 12]]);
      for (const fy of [TB - 20, TB - 128]) { T(rrP(px - 17, fy - 6, 34, 12, 3), C.brass, C.brassS, { lw: 3.5 }); rivet(px - 9, fy, 2.5); rivet(px + 9, fy, 2.5); }
      T(rrP(TX + TW - 48, TT + 4, 36, 14, 4), C.brass, C.brassS, { lw: 3.5 });
      const vx = px + 30, vy = TB - 76; line([[px, vy], [vx, vy]], L, 8, false); line([[px, vy], [vx, vy]], C.iron, 4, false);
      strokeP(ctx, ellP(vx, vy, 17, 17), L, 9); strokeP(ctx, ellP(vx, vy, 17, 17), C.copper, 5); for (let k = 0; k < 3; k++) { const a = k * Math.PI / 3; line([[vx - Math.cos(a) * 16, vy - Math.sin(a) * 16], [vx + Math.cos(a) * 16, vy + Math.sin(a) * 16]], C.copperS, 3.5, false); } rivet(vx, vy, 4);
      puff(TX + TW - 34, TT - 22, 22); puff(TX + TW - 52, TT - 64, 30, 0.6); puff(TX + TW - 80, TT - 116, 36, 0.35); }
    // moss on the broken ledges
    for (const [x, y, w2] of [[TX + 26, TT, 17], [TX + 63, TT - 24, 14]]) { T(P(p => { p.moveTo(x - w2, y + 3); p.quadraticCurveTo(x - w2, y - 9, x, y - 9); p.quadraticCurveTo(x + w2, y - 9, x + w2, y + 3); p.closePath(); }), C.grassL, C.grassS, { lw: 3, sd: 4 }); }
    // rubble: rocks, a half-buried gear, a bolt
    for (const [x, y, s] of [[TX - 50, TB - 4, 1], [TX + TW + 66, TB + 4, 0.8], [TX + TW + 120, TB + 20, 0.55]]) T(blobP([[x - 30 * s, y + 12 * s], [x - 26 * s, y - 14 * s], [x + 4 * s, y - 22 * s], [x + 30 * s, y - 6 * s], [x + 28 * s, y + 14 * s]]), C.stone, C.stoneS, { lw: 4 });
    ctx.save(); ctx.clip(P(p => p.rect(0, 0, W, TB + 14))); gear(TX - 112, TB + 18, 30, 10, 0.3, C.brass, C.brassS, false); ctx.restore();
    // tumbled block with a copper corner plate
    { const bx = 0.65 * W, by = gy(0.65 * W) + 8; fillP(ctx, ellP(bx + 30, by + 2, 80, 12), 'rgba(30,40,30,0.32)'); ctx.save(); ctx.translate(bx, by); ctx.rotate(-0.12);
      T(rrP(-42, -56, 84, 58, 10), C.stone, C.stoneS, { lw: 4.5 }); T(polyP([[18, -56], [42, -56], [42, -32]]), C.copper, C.copperS, { lw: 3.5, sd: 4 }); rivet(34, -48, 3); ctx.restore(); }

    // ---------- lantern light on the ground, contact shadows ----------
    const OX = 0.40 * W, OY = gy(0.40 * W), S = 10;
    const U = (x, y) => [OX + x * S, OY + y * S];
    const B = pts => blobP(pts.map(([x, y]) => U(x, y)));
    const [LX, LY] = U(9.8, -11.3);
    ctx.save(); ctx.globalCompositeOperation = 'screen';
    { const g = ctx.createRadialGradient(LX, OY, 10, LX, OY, 340); g.addColorStop(0, 'rgba(255,200,110,0.5)'); g.addColorStop(1, 'rgba(255,200,110,0)'); ctx.fillStyle = g; ctx.beginPath(); ctx.ellipse(LX, OY, 340, 90, 0, 0, 7); ctx.fill();
      const g2 = ctx.createRadialGradient(LX, LY, 10, LX, LY, 250); g2.addColorStop(0, 'rgba(255,214,120,0.5)'); g2.addColorStop(0.4, 'rgba(255,190,110,0.16)'); g2.addColorStop(1, 'rgba(255,190,110,0)'); ctx.fillStyle = g2; ctx.fillRect(LX - 250, LY - 250, 500, 500); }
    ctx.restore();
    fillP(ctx, ellP(OX + 2, OY + 2, 124, 16), 'rgba(30,36,30,0.35)'); fillP(ctx, ellP(OX + 2, OY + 2, 72, 9), 'rgba(30,36,30,0.25)');
    const FX = 1070, FY = gy(1070);
    fillP(ctx, ellP(FX - 4, FY + 2, 118, 12), 'rgba(30,36,30,0.35)');

    // ---------- the fox: orange fur, a riveted copper back plate, a wind-up key, one brass foreleg ----------
    {
      const F = (x, y) => [FX + x * S, FY + y * S], FB = pts => blobP(pts.map(([x, y]) => F(x, y)));
      const fo = { sd: 10, lw: 4.5 };
      for (const [a, b, c2, d] of [[3.2, -4.4, 2.8, -0.2], [-2.6, -4.4, -1.8, -0.2]]) T(capP(...F(a, b), ...F(c2, d), 0.85 * S, 0.65 * S), C.foxS, null, fo);
      for (const [x] of [[2.8], [-1.8]]) T(ellP(...F(x, -0.4), 0.9 * S, 0.5 * S), '#3a2228', null, { lw: 3.5 });
      const tail = FB([[-5.2, -6.8], [-8.6, -10.2], [-13.2, -11], [-16.2, -8.8], [-13.6, -6], [-9.4, -4.6], [-6.2, -4.4]]);
      T(tail, C.fox, C.foxS, { ...fo, lw: 0 });
      ctx.save(); ctx.clip(tail); fillP(ctx, FB([[-13.6, -12], [-18, -11], [-18, -4], [-14.4, -4.6], [-14.6, -8]]), C.cream); T(FB([[-12.2, -11.6], [-13.6, -11.6], [-14.4, -4.4], [-13, -4.6]]), C.copper, C.copperS, { lw: 3.5, sd: 4 }); ctx.restore();
      strokeP(ctx, tail, L, 4.5);
      rivet(...F(-12.9, -9.4), 2.8); rivet(...F(-13.5, -6.2), 2.8);
      const body = FB([[-6.6, -5.4], [-4, -8.4], [3, -8.8], [6.8, -7.4], [7.2, -3.8], [3, -2.6], [-4, -2.8]]);
      T(body, C.fox, C.foxS, { ...fo, warm: 6 });
      const chest = FB([[5, -7.2], [7.8, -7.8], [8.6, -5], [7, -2.8], [5, -3.6]]); T(chest, C.cream, C.creamS, { ...fo, lw: 3.5 });
      // copper saddle plate + rivets, wind-up key
      const plate = FB([[-4.6, -7.6], [-2, -9.3], [2.6, -9.5], [4.8, -8.4], [4, -6.6], [-3.6, -6.4]]);
      T(plate, C.copper, C.copperS, { shine: 4, shineC: C.copperH, lw: 4, sd: 6 });
      for (const [x, y] of [[-3.4, -7.2], [-1.6, -8.5], [0.6, -8.8], [2.8, -8.6], [3.6, -7.2]]) rivet(...F(x, y), 2.6);
      T(rrP(...F(-0.35, -11.4), 0.7 * S, 2.2 * S, 2), C.brassS, null, { lw: 3.5 });
      for (const dx of [-1.1, 1.1]) { T(ellP(...F(dx, -12.2), 1.1 * S, 0.8 * S), C.brass, C.brassS, { shine: 3, lw: 4, sd: 4 }); fillP(ctx, ellP(...F(dx * 1.1, -12.2), 0.35 * S, 0.25 * S), L); }
      // near legs: one fur leg, one brass leg with bolted joints
      T(capP(...F(-4, -4.6), ...F(-5.2, -0.2), 0.95 * S, 0.7 * S), C.fox, C.foxS, fo); T(ellP(...F(-5.3, -0.4), 0.95 * S, 0.5 * S), '#3a2228', null, { lw: 3.5 });
      T(capP(...F(5.6, -4.8), ...F(6, -2.4), 0.8 * S, 0.65 * S), C.brass, C.brassS, { shine: 3, lw: 4, sd: 5 });
      T(capP(...F(6, -2.4), ...F(6.6, -0.3), 0.6 * S, 0.55 * S), C.brass, C.brassS, { shine: 3, lw: 4, sd: 5 });
      rivet(...F(6, -2.4), 4.5, C.copper); T(rrP(...F(5.6, -0.6), 2 * S, 0.7 * S, 4), C.iron, C.ironS, { lw: 3.5 });
      // head
      const ear1 = FB([[6.6, -10.6], [6.8, -14.6], [8.6, -11.6]]), ear2 = FB([[8.4, -11.4], [9.8, -14.8], [10.4, -10.8]]);
      T(ear1, C.foxS, null, fo);
      const head = FB([[5.8, -9.6], [7, -11.8], [9.6, -12], [11, -10], [13.8, -8.8], [13.4, -7.8], [10, -7.2], [7, -7.4]]);
      T(head, C.fox, C.foxS, { ...fo, warm: 5 });
      T(FB([[9.4, -8.6], [13.6, -8.6], [13.2, -7.7], [10, -7.1], [8.6, -7.6]]), C.cream, C.creamS, { lw: 3.5, sd: 4 });
      T(ear2, C.fox, C.foxS, fo); fillP(ctx, FB([[8.9, -11.4], [9.8, -13.8], [10, -11.2]]), '#5a2a24');
      fillP(ctx, ellP(...F(13.8, -8.7), 4.5, 3.8), L);
      fillP(ctx, ellP(...F(9.9, -10.1), 0.45 * S, 0.6 * S), L); fillP(ctx, ellP(...F(10.05, -10.35), 0.16 * S, 0.2 * S), '#fff');
    }

    // ---------- the wanderer: teal coat, goggles on the hood, brass gear lantern ----------
    // scarf tail behind
    T(B([[-2, -23.6], [-7, -24.2], [-12, -22.8], [-13.4, -20.8], [-10, -21.2], [-6, -21.4], [-2.4, -20.8]]), C.scarf, C.scarfS, { sd: 8 });
    // legs + chunky boots with buckles
    T(capP(...U(-1.5, -11), ...U(-4.6, -2.6), 1.45 * S), C.trousS, null);
    T(B([[-8.2, -0.1], [-8, -3.4], [-3.6, -3.6], [-2.4, -0.3]]), C.leatherS, null); fillP(ctx, rrP(...U(-6.6, -3.2), 14, 10, 2), C.brassS);
    T(capP(...U(1, -11), ...U(4.2, -2.8), 1.5 * S), C.trous, C.trousS);
    const boot = B([[2, -0.1], [2.2, -3.8], [5.8, -4], [8.6, -1.8], [8.4, 0.1]]);
    T(boot, C.leather, C.leatherS, { warm: 5 }); line([U(2.2, -0.6), U(8.4, -0.6)], L, 4, false); T(rrP(...U(3.4, -3.6), 16, 12, 3), C.brass, C.brassS, { lw: 3, shine: 2 });
    // satchel strap (behind the body)
    line([U(3, -22), U(-5, -14)], L, 13, false); line([U(3, -22), U(-5, -14)], C.leather, 7, false);
    // coat with brass buttons and a back vent
    const coat = B([[-4, -23.6], [4, -23.4], [5.8, -15], [7, -8.2], [1, -7.4], [-5.2, -7.8], [-11.2, -9], [-8, -14.6], [-5.6, -20.4]]);
    T(coat, C.teal, C.tealS, { sd: 16, warm: 7 });
    line([U(0.6, -19), U(1.8, -13), U(1.8, -8)], L, 4); line([U(-3.8, -16), U(-5.4, -12), U(-6.8, -8.6)], L, 4);
    line([U(-5.2, -21.2), U(-8.6, -14.2)], C.tealH, 4);
    for (const y of [-20, -17.4, -12.6]) rivet(...U(4.6 + (y + 20) * 0.08, y), 5.5);
    // belt + gear buckle
    T(B([[-4.6, -16.2], [5.4, -16.4], [5.6, -14.8], [-4.4, -14.6]]), C.leatherS, null, { lw: 4 });
    gear(...U(1.6, -15.5), 11, 8, 0.2, C.brass, C.brassS, false);
    // satchel with a gear emblem and a buckle strap
    T(rrP(...U(-8.4, -16.4), 4.4 * S, 4.6 * S, 10), C.leather, C.leatherS, { sd: 10 });
    T(rrP(...U(-8.4, -16.4), 4.4 * S, 1.7 * S, 8), '#a06640', null, { lw: 4 });
    gear(...U(-6.2, -13.2), 9, 7, 0, C.copper, C.copperS, false);
    // hood tip (with a little brass bead), head
    const tip = B([[-2.6, -31], [-7.6, -34], [-12.4, -35], [-9.6, -31.4], [-4.6, -26.6]]);
    T(tip, C.teal, C.tealS); rivet(...U(-12.2, -34.9), 6);
    const head = ellP(...U(1, -27.4), 6.2 * S, 5.9 * S);
    T(head, C.teal, C.tealS, { sd: 16, warm: 5, wy: -5 });
    // face
    T(ellP(...U(3.8, -26.8), 3.2 * S, 3.4 * S), C.skin, C.skinS, { lw: 4, sd: 10, warm: 4 });
    fillP(ctx, ellP(...U(5, -27.4), 0.55 * S, 0.75 * S), L); fillP(ctx, ellP(...U(5.25, -27.75), 0.18 * S, 0.22 * S), '#fff');
    fillP(ctx, ellP(...U(4.4, -25.3), 0.8 * S, 0.45 * S), '#f4a090');
    line([U(5.2, -24.5), U(5.9, -24), U(6.4, -24.7)], L, 3.5);
    // goggles pushed up on the hood: strap, two brass-rimmed lenses
    line([U(-4.6, -30.6), U(-1, -32.4), U(2, -32.6)], L, 11); line([U(-4.6, -30.6), U(-1, -32.4), U(2, -32.6)], C.leather, 6);
    for (const [gx, gy2] of [[2.6, -32.2], [5.6, -31.4]]) { T(ellP(...U(gx, gy2), 1.55 * S, 1.45 * S), C.brass, C.brassS, { shine: 3, lw: 4, sd: 5 }); const ln = ellP(...U(gx, gy2), 0.95 * S, 0.9 * S); T(ln, C.patina, '#3a8078', { lw: 3, sd: 4 }); ctx.save(); ctx.clip(ln); line([U(gx - 0.6, gy2 - 0.2), U(gx - 0.1, gy2 - 0.7)], '#e8fff8', 4, false); ctx.restore(); }
    // scarf band
    T(rrP(...U(-2.8, -24.2), 8.2 * S, 3 * S, 14), C.scarf, C.scarfS, { sd: 8, warm: 4 });
    // arm reaching forward with a brass cuff, hand
    const arm = capP(...U(2.4, -20.8), ...U(8.4, -16.6), 1.6 * S, 1.4 * S);
    T(arm, C.teal, C.tealS, { sd: 10, warm: 6, wy: -6 });
    T(capP(...U(7.4, -17.2), ...U(8.2, -16.7), 1.55 * S, 1.45 * S), C.brass, C.brassS, { lw: 4, shine: 2 });
    T(ellP(...U(9.8, -16.1), 1.25 * S, 1.2 * S), C.skin, C.skinS, { lw: 4, sd: 5 });
    // ---------- the lantern: gear on top, riveted copper bands, a little side pipe ----------
    line([U(9, -15.4), U(9.8, -14.6), U(10.6, -15.4)], L, 4);
    gear(...U(9.8, -14.8), 9, 8, 0.3, C.brass, C.brassS, false);
    T(polyP([U(8, -13.6), U(8.6, -14.5), U(11, -14.5), U(11.6, -13.6)]), C.copper, C.copperS, { lw: 4, sd: 4, shine: 2, shineC: C.copperH });
    const glass = rrP(...U(8.1, -13.6), 3.4 * S, 4.4 * S, 8);
    { const g = ctx.createRadialGradient(LX, LY, 2, LX, LY, 30); g.addColorStop(0, '#fffbe0'); g.addColorStop(0.5, C.glass); g.addColorStop(1, '#f0a848'); ctx.fillStyle = g; ctx.fill(glass); }
    fillP(ctx, P(p => { const [a, b] = U(9.8, -13); p.moveTo(a, b); p.quadraticCurveTo(a + 9, b + 13, a, b + 21); p.quadraticCurveTo(a - 9, b + 13, a, b); }), '#ff9a3a');
    fillP(ctx, ellP(...U(9.8, -10.9), 3.6, 5.4), '#fff6d0');
    strokeP(ctx, glass, L, 4);
    for (const xx of [8.9, 10.7]) line([U(xx, -13.6), U(xx, -9.2)], C.brassS, 3.5, false);
    for (const yy of [-12.8, -10]) { T(rrP(...U(7.9, yy - 0.35), 3.8 * S, 0.7 * S, 3), C.copper, C.copperS, { lw: 3, sd: 3 }); rivet(...U(9.8, yy), 2.4); }
    line([U(11.5, -10), U(12.6, -10), U(12.6, -13), U(11.4, -13.8)], L, 8, false); line([U(11.5, -10), U(12.6, -10), U(12.6, -13), U(11.4, -13.8)], C.copper, 4, false);
    rivet(...U(12.6, -11.6), 3.5, C.brass);
    T(rrP(...U(7.6, -9.2), 4.4 * S, 1.1 * S, 4), C.brass, C.brassS, { lw: 4, shine: 2 }); for (const xx of [8.4, 9.8, 11.2]) rivet(...U(xx, -8.65), 2.2, C.copper);
    puff(...U(13.4, -14.6), 9, 0.7);

    // ---------- fireflies: amber dots with soft halos ----------
    for (const [x, y] of [[480, 700], [560, 610], [1040, 640], [1196, 652], [380, 780], [1250, 560], [900, 540], [1690, 640], [1360, 700], [300, 640], [1820, 720], [1160, 470], [1500, 880], [1720, 940], [1260, 980], [760, 960]]) {
      fillP(ctx, ellP(x, y, 22, 22), 'rgba(255,214,120,0.16)'); fillP(ctx, ellP(x, y, 12, 12), 'rgba(255,214,120,0.32)'); fillP(ctx, ellP(x, y, 5.5, 5.5), '#fff2b0');
    }
    // ---------- foreground: a big dark gear and grass out of frame (bottom right) ----------
    { const fg = '#132a2c', fgL = '#1e3c3c';
      fillP(ctx, gearP(1890, 1100, 190, 16, 32, 0.1), fg); fillP(ctx, ellP(1890, 1100, 70, 70), fgL); fillP(ctx, ellP(1890, 1100, 30, 30), fg);
      ctx.save(); ctx.clip(gearP(1890, 1100, 190, 16, 32, 0.1)); strokeP(ctx, ellP(1890, 1100, 196, 196), fgL, 14); ctx.restore();
      for (let i = 0; i < 18; i++) { const x = 1560 + r() * 200; tuft(x, H + 6, 1.6 + r() * 1.4, i % 2 ? fg : '#0e2224'); }
      for (let i = 0; i < 10; i++) { const x = r() * 260; tuft(x, H + 6, 1.1 + r(), '#16302c'); } }

    // ---------- label card: a riveted brass plate ----------
    const cx0 = 32, cy0 = 900, ch = 148, label = '24 · Steampunk cartoon HD';
    ctx.font = '800 36px "Inter"'; const cw = Math.max(560, ctx.measureText(label).width + 64);
    fillP(ctx, rrP(cx0 + 6, cy0 + 8, cw, ch, 20), 'rgba(10,14,12,0.35)');
    const card = rrP(cx0, cy0, cw, ch, 20);
    T(card, '#3a2418', null, { lw: 5 });
    ctx.save(); ctx.lineWidth = 6; ctx.strokeStyle = C.brass; ctx.stroke(rrP(cx0 + 8, cy0 + 8, cw - 16, ch - 16, 14)); ctx.lineWidth = 2; ctx.strokeStyle = C.brassH; ctx.stroke(rrP(cx0 + 7, cy0 + 6, cw - 16, ch - 16, 14)); ctx.restore();
    for (const [x, y] of [[cx0 + 18, cy0 + 18], [cx0 + cw - 18, cy0 + 18], [cx0 + 18, cy0 + ch - 18], [cx0 + cw - 18, cy0 + ch - 18]]) rivet(x, y, 5);
    htext(ctx, label, cx0 + 34, cy0 + 60, { size: 36, weight: 800, fill: '#fff0d0', stroke: L, lw: 5 });
    [C.teal, C.brass, C.copper, C.patina, '#3a6662', C.glow].forEach((c, i) => { const p = rrP(cx0 + 34 + i * 84, cy0 + 80, 68, 44, 10); T(p, c, mix(c, '#000000', 0.3), { lw: 4, sd: 8, shine: 3, shineC: mix(c, '#ffffff', 0.5) }); rivet(cx0 + 34 + i * 84 + 58, cy0 + 90, 3); });
    this.info = 'HD steampunk';
  }
};
