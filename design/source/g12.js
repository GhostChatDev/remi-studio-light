// 12 Tower defense — cut-out / vector: flat colours, one soft shadow, even 4 px outlines on everything you can touch.
GENRES['12'] = {
  posterize: 5,
  draw(ctx) {
    const r = RNG(1212), L = '#2a2838', LW = 4;
    const V = (path, fill, { sh = true, lw = LW, line = L } = {}) => {
      if (sh) { ctx.save(); ctx.translate(8, 10); ctx.filter = 'blur(6px)'; ctx.fillStyle = 'rgba(30,40,90,0.3)'; ctx.fill(path); ctx.restore(); }
      fillP(ctx, path, fill); if (lw) strokeP(ctx, path, line, lw);
    };
    // ground (no outlines: background)
    ctx.fillStyle = '#8fcf6a'; ctx.fillRect(0, 0, W, H);
    for (let i = 0; i < 70; i++) { ctx.fillStyle = r() < 0.5 ? '#84c460' : '#9bd878'; ctx.beginPath(); ctx.ellipse(r() * W, r() * H, 40 + r() * 80, 20 + r() * 30, 0, 0, 7); ctx.fill(); }
    // flat grass tufts and little flowers (background detail, no outlines)
    for (let i = 0; i < 160; i++) { const x = r() * W, y = 100 + r() * (H - 100); ctx.fillStyle = r() < 0.6 ? '#6fb450' : '#b0e48a'; ctx.beginPath(); ctx.moveTo(x - 10, y); ctx.lineTo(x - 6, y - 16); ctx.lineTo(x - 2, y - 4); ctx.lineTo(x + 2, y - 20); ctx.lineTo(x + 5, y - 4); ctx.lineTo(x + 9, y - 14); ctx.lineTo(x + 12, y); ctx.closePath(); ctx.fill(); }
    for (let i = 0; i < 50; i++) { const x = r() * W, y = 100 + r() * (H - 100), c = ['#ffffff', '#ffe46a', '#ff9ab8'][i % 3]; for (let k = 0; k < 4; k++) fillP(ctx, ellP(x + Math.cos(k * 1.57) * 6, y + Math.sin(k * 1.57) * 6, 5, 5), c); fillP(ctx, ellP(x, y, 4, 4), '#e8a03a'); }
    // the path (enemies walk it)
    const road = P(p => { p.moveTo(-60, 300); p.bezierCurveTo(400, 260, 420, 640, 760, 640); p.bezierCurveTo(1100, 640, 1000, 260, 1320, 280); p.bezierCurveTo(1600, 300, 1560, 760, 1980, 720); });
    ctx.save(); ctx.lineCap = 'round'; ctx.lineJoin = 'round';
    ctx.strokeStyle = '#c89a5a'; ctx.lineWidth = 150; ctx.stroke(road);
    ctx.strokeStyle = '#e8c486'; ctx.lineWidth = 124; ctx.stroke(road);
    ctx.save(); ctx.translate(-6, -6); ctx.strokeStyle = '#f2d49a'; ctx.lineWidth = 70; ctx.stroke(road); ctx.restore(); // sun-lit crown of the road
    ctx.setLineDash([2, 36]); ctx.strokeStyle = '#d4ac6c'; ctx.lineWidth = 14; ctx.stroke(road); ctx.setLineDash([]);
    ctx.restore();
    // pebbles and grass creeping over the road edge
    ctx.save(); ctx.lineWidth = 120;
    for (let i = 0; i < 260; i++) { const x = r() * W, y = r() * H; if (!ctx.isPointInStroke(road, x, y)) continue; fillP(ctx, ellP(x, y, 4 + r() * 5, 3 + r() * 3), r() < 0.5 ? '#d0a868' : '#f6dcaa'); }
    ctx.lineWidth = 156;
    for (let i = 0; i < 900; i++) { const x = r() * W, y = r() * H; ctx.lineWidth = 156; if (!ctx.isPointInStroke(road, x, y)) continue; ctx.lineWidth = 132; if (ctx.isPointInStroke(road, x, y)) continue; ctx.fillStyle = '#7cbf58'; ctx.beginPath(); ctx.moveTo(x - 7, y + 4); ctx.lineTo(x - 3, y - 10); ctx.lineTo(x, y + 1); ctx.lineTo(x + 4, y - 12); ctx.lineTo(x + 8, y + 4); ctx.closePath(); ctx.fill(); }
    ctx.restore();
    // scenery props (soft, flat)
    function tree(x, y, s = 1) { V(ellP(x, y + 30 * s, 16 * s, 12 * s), '#8a5a3a', { lw: 3 }); const cp = P(p => { p.moveTo(x - 22 * s + 30 * s, y); p.arc(x - 22 * s, y, 30 * s, 0, 7); p.moveTo(x + 20 * s + 34 * s, y - 6 * s); p.arc(x + 20 * s, y - 6 * s, 34 * s, 0, 7); p.moveTo(x + 32 * s, y - 30 * s); p.arc(x, y - 30 * s, 32 * s, 0, 7); });
      ctx.save(); ctx.translate(8, 10); ctx.filter = 'blur(6px)'; ctx.fillStyle = 'rgba(30,40,30,0.28)'; ctx.fill(cp); ctx.restore(); strokeP(ctx, cp, L, 8); fillP(ctx, cp, '#3a9050'); ctx.save(); ctx.clip(cp); ctx.translate(-10 * s, -12 * s); fillP(ctx, cp, '#4aa85a'); ctx.restore(); fillP(ctx, ellP(x - 10 * s, y - 40 * s, 14 * s, 9 * s), '#7ad08a'); fillP(ctx, ellP(x - 34 * s, y - 6 * s, 8 * s, 6 * s), '#7ad08a'); for (const [dx, dy] of [[14, -2], [-6, -18]]) fillP(ctx, ellP(x + dx * s, y + dy * s, 5 * s, 5 * s), '#e85a5a'); }
    function rock(x, y, s = 1) { V(polyP([[x - 40 * s, y + 20 * s], [x - 30 * s, y - 16 * s], [x + 6 * s, y - 28 * s], [x + 40 * s, y - 6 * s], [x + 36 * s, y + 22 * s]]), '#a8adb8', { lw: 3 }); fillP(ctx, polyP([[x - 26 * s, y - 12 * s], [x + 4 * s, y - 22 * s], [x - 4 * s, y - 4 * s]]), '#c8ccd6'); fillP(ctx, polyP([[x + 10 * s, y + 18 * s], [x + 34 * s, y - 2 * s], [x + 32 * s, y + 18 * s]]), '#8a8f9c'); strokeP(ctx, P(p => { p.moveTo(x - 8 * s, y + 4 * s); p.lineTo(x + 4 * s, y + 12 * s); p.lineTo(x + 2 * s, y + 18 * s); }), L, 2); fillP(ctx, ellP(x - 30 * s, y + 16 * s, 10 * s, 5 * s), '#6fb450'); }
    for (const [x, y, s] of [[80, 120, 1], [180, 520, 0.9], [90, 900, 1.1], [620, 140, 1], [980, 900, 1], [1220, 900, 0.8], [1780, 160, 1.1], [1460, 980, 0.9], [560, 960, 0.8]]) tree(x, y, s);
    rock(300, 820); rock(1700, 470, 0.8); rock(1000, 360, 0.6);
    // base to defend: a crystal shrine at the path end (right)
    { const g = ctx.createRadialGradient(1830, 650, 20, 1830, 650, 230); g.addColorStop(0, 'rgba(160,240,255,0.55)'); g.addColorStop(1, 'rgba(160,240,255,0)'); ctx.fillStyle = g; ctx.fillRect(1590, 420, 330, 460); }
    V(ellP(1830, 720, 90, 40), '#b8bcc8'); fillP(ctx, ellP(1820, 712, 70, 26), '#d0d4de'); strokeP(ctx, ellP(1830, 720, 90, 40), L, LW);
    for (const a of [0.4, 1.4, 2.4, 3.5, 4.6, 5.6]) fillP(ctx, ellP(1830 + Math.cos(a) * 70, 724 + Math.sin(a) * 28, 9, 6), '#9aa0ae');
    V(polyP([[1830, 560], [1870, 650], [1830, 720], [1790, 650]]), '#7ae0ff'); fillP(ctx, polyP([[1830, 560], [1830, 720], [1790, 650]]), '#b8f2ff'); fillP(ctx, polyP([[1830, 580], [1838, 640], [1830, 700], [1822, 640]]), '#ffffff');
    for (const [x, y] of [[1770, 600], [1890, 610], [1800, 540], [1880, 690]]) fillP(ctx, polyP(star(x, y, 10, 3, 4)), '#e8fbff');
    // ---------- towers ----------
    const hl = (path, col, dx = -6, dy = -6) => { ctx.save(); ctx.clip(path); ctx.translate(dx, dy); ctx.fillStyle = col; ctx.fill(path); ctx.restore(); }; // lit face
    const shadeR = (path, col, dx = 10, dy = 0) => { ctx.save(); ctx.clip(path); ctx.fillStyle = col; ctx.fill(path); ctx.translate(-dx, -dy); ctx.globalCompositeOperation = 'destination-out'; ctx.restore(); };
    function base(x, y) {
      V(rrP(x - 54, y - 20, 108, 60, 14), '#9a9fae');
      fillP(ctx, rrP(x - 46, y - 14, 92, 10, 5), '#b8bcc8');
      ctx.save(); ctx.clip(rrP(x - 54, y - 20, 108, 60, 14)); ctx.strokeStyle = '#7e8394'; ctx.lineWidth = 3;
      for (const yy of [y, y + 20]) { ctx.beginPath(); ctx.moveTo(x - 54, yy); ctx.lineTo(x + 54, yy); ctx.stroke(); }
      for (const [xx, y0] of [[x - 20, y], [x + 22, y], [x, y + 20], [x - 38, y + 20], [x + 40, y + 20]]) { ctx.beginPath(); ctx.moveTo(xx, y0); ctx.lineTo(xx, y0 + 20); ctx.stroke(); }
      fillP(ctx, rrP(x + 30, y - 20, 24, 60, 0), 'rgba(40,40,90,0.18)'); ctx.restore();
      strokeP(ctx, rrP(x - 54, y - 20, 108, 60, 14), L, LW);
      fillP(ctx, ellP(x - 44, y + 34, 12, 6), '#6fb450'); fillP(ctx, ellP(x + 46, y + 36, 9, 5), '#6fb450');
    }
    function archer(x, y) {
      base(x, y);
      const body = rrP(x - 36, y - 100, 72, 90, 8); V(body, '#c08a5a');
      ctx.save(); ctx.clip(body); ctx.strokeStyle = '#9a6a40'; ctx.lineWidth = 3; for (let yy = y - 82; yy < y - 10; yy += 18) { ctx.beginPath(); ctx.moveTo(x - 36, yy); ctx.lineTo(x + 36, yy); ctx.stroke(); } fillP(ctx, rrP(x + 16, y - 100, 20, 90, 0), 'rgba(60,30,60,0.22)'); fillP(ctx, rrP(x - 36, y - 100, 12, 90, 0), 'rgba(255,230,180,0.35)'); ctx.restore();
      strokeP(ctx, body, L, LW);
      const roof = polyP([[x - 50, y - 96], [x, y - 150], [x + 50, y - 96]]); V(roof, '#e05a4a'); fillP(ctx, polyP([[x, y - 150], [x + 50, y - 96], [x + 12, y - 96]]), '#b8443a'); strokeP(ctx, roof, L, LW);
      strokeP(ctx, P(p => { p.moveTo(x, y - 150); p.lineTo(x, y - 184); }), L, 4); V(polyP([[x + 2, y - 184], [x + 36, y - 174], [x + 2, y - 164]]), '#ffd23a', { sh: false, lw: 3 });
      V(rrP(x - 12, y - 70, 24, 30, 6), '#4a3a3a', { sh: false, lw: 3 }); fillP(ctx, rrP(x - 8, y - 66, 16, 10, 4), '#ffd88a'); // lit window, archer inside
      fillP(ctx, ellP(x, y - 60, 6, 6), '#ffcf9a');
    }
    function cannon(x, y) {
      base(x, y);
      const dome = ellP(x, y - 30, 50, 40); V(dome, '#7a8090'); hl(dome, '#9aa0ae', -8, -8); strokeP(ctx, dome, L, LW);
      for (let k = 0; k < 6; k++) { const a = Math.PI * 0.9 + k * 0.25; fillP(ctx, ellP(x + Math.cos(a) * 40, y - 30 + Math.sin(a) * 30, 3.5, 3.5), '#c8ccd6'); }
      ctx.save(); ctx.translate(x, y - 40); ctx.rotate(2.49); const br = rrP(0, -16, 80, 32, 10); V(br, '#4a4e5e'); fillP(ctx, rrP(6, -12, 66, 8, 4), '#6e7384'); strokeP(ctx, br, L, LW); V(rrP(70, -20, 18, 40, 6), '#3a3d4a'); fillP(ctx, rrP(30, -17, 6, 34, 2), '#ffd23a'); ctx.restore();
      fillP(ctx, ellP(x - 14, y - 46, 14, 8), '#c0c6d4');
      // muzzle smoke from the shot
      for (const [mx, my, mr, a] of [[668, 500, 16, 0.75], [650, 488, 11, 0.55], [638, 474, 7, 0.4]]) fillP(ctx, ellP(mx, my, mr, mr), `rgba(255,255,255,${a})`);
    }
    function frost(x, y) {
      base(x, y);
      const g = ctx.createRadialGradient(x, y - 80, 10, x, y - 80, 150); g.addColorStop(0, 'rgba(180,240,255,0.5)'); g.addColorStop(1, 'rgba(180,240,255,0)'); ctx.fillStyle = g; ctx.fillRect(x - 150, y - 230, 300, 300);
      V(polyP([[x, y - 140], [x + 30, y - 60], [x, y - 10], [x - 30, y - 60]]), '#8ae8ff'); fillP(ctx, polyP([[x, y - 140], [x, y - 10], [x - 30, y - 60]]), '#c8f6ff'); fillP(ctx, polyP([[x, y - 140], [x + 30, y - 60], [x + 8, y - 60]]), '#5ac8f0'); fillP(ctx, polyP([[x - 6, y - 110], [x, y - 70], [x - 16, y - 66]]), '#ffffff');
      strokeP(ctx, polyP([[x, y - 140], [x + 30, y - 60], [x, y - 10], [x - 30, y - 60]]), L, LW);
      V(polyP([[x + 36, y - 90], [x + 50, y - 50], [x + 30, y - 30]]), '#8ae8ff', { lw: 3 }); V(polyP([[x - 24, y - 28], [x - 54, y - 80], [x - 42, y - 26]]), '#b8f2ff', { lw: 3 });
      for (const [sx2, sy2] of [[x - 50, y - 120], [x + 56, y - 110], [x + 40, y - 150]]) fillP(ctx, polyP(star(sx2, sy2, 9, 3, 4)), '#ffffff');
    }
    function storm(x, y) {
      base(x, y);
      const g = ctx.createRadialGradient(x, y - 120, 10, x, y - 120, 140); g.addColorStop(0, 'rgba(200,160,255,0.6)'); g.addColorStop(1, 'rgba(200,160,255,0)'); ctx.fillStyle = g; ctx.fillRect(x - 140, y - 260, 280, 280);
      const col = rrP(x - 14, y - 110, 28, 100, 8); V(col, '#6a5aa0'); hl(col, '#8a7ac0', -6, 0); strokeP(ctx, col, L, LW);
      for (let yy = y - 96; yy < y - 20; yy += 16) V(rrP(x - 20, yy, 40, 8, 4), '#d0a040', { sh: false, lw: 3 }); // copper coils
      V(ellP(x, y - 120, 30, 30), '#b48aff'); fillP(ctx, ellP(x - 8, y - 128, 10, 8), '#f0e8ff'); strokeP(ctx, ellP(x, y - 120, 38, 38), 'rgba(230,210,255,0.8)', 3);
    }
    // selected tower range circle (drawn under towers)
    const sx = 760, sy = 470;
    ctx.save(); fillP(ctx, ellP(sx, sy, 300, 300), 'rgba(255,255,255,0.18)'); ctx.setLineDash([18, 12]); strokeP(ctx, ellP(sx, sy, 300, 300), 'rgba(255,255,255,0.9)', 5); ctx.restore();
    archer(470, 470); frost(1080, 470); storm(1300, 470); archer(1500, 560);
    strokeP(ctx, ellP(sx, sy + 12, 80, 46), '#ffffff', 8); strokeP(ctx, ellP(sx, sy + 12, 80, 46), '#ffd23a', 4);
    cannon(sx, sy);
    // ---------- enemies on the path ----------
    function hp(x, y, f) { fillP(ctx, rrP(x - 34, y, 68, 12, 6), L); fillP(ctx, rrP(x - 31, y + 3, 62 * f, 6, 3), f > 0.5 ? '#6aee5a' : '#ffb03a'); }
    function beetle(x, y, a, f, slow) {
      ctx.save(); ctx.translate(x, y); ctx.rotate(a);
      for (const k of [-1, 1]) for (const d of [-16, 0, 16]) strokeP(ctx, P(p => { p.moveTo(d, 0); p.lineTo(d + 6, k * 34); }), L, 5);
      const sh = ellP(0, 0, 36, 28); V(sh, slow ? '#6ac0f0' : '#5a40b0'); hl(sh, slow ? '#8ad8ff' : '#7a5ad0', -5, -6); fillP(ctx, ellP(-14, -12, 10, 5, -0.3), 'rgba(255,255,255,0.55)'); strokeP(ctx, sh, L, LW); fillP(ctx, P(p => { p.moveTo(-34, 0); p.lineTo(34, 0); }), '#000'); strokeP(ctx, P(p => { p.moveTo(-30, 0); p.lineTo(30, 0); }), L, 3);
      V(ellP(36, 0, 14, 14), '#3a3050', { sh: false }); fillP(ctx, ellP(40, -6, 4, 4), '#ffef6a'); fillP(ctx, ellP(40, 6, 4, 4), '#ffef6a');
      ctx.restore(); hp(x, y - 56, f);
      if (slow) for (let i = 0; i < 3; i++) fillP(ctx, polyP(star(x - 30 + i * 30, y - 30, 8, 3, 6)), '#e0faff');
    }
    function boar(x, y, a, f) {
      ctx.save(); ctx.translate(x, y); ctx.rotate(a);
      V(ellP(0, 0, 50, 34), '#8a8f9e'); V(rrP(-36, -26, 56, 52, 10), '#c0c4d0', { sh: false, lw: 3 });
      V(ellP(46, 0, 24, 22), '#7a5a4a', { sh: false }); V(polyP([[60, -16], [80, -26], [66, -6]]), '#fff6e0', { sh: false, lw: 3 }); V(polyP([[60, 16], [80, 26], [66, 6]]), '#fff6e0', { sh: false, lw: 3 });
      ctx.restore(); hp(x, y - 62, f);
    }
    function bat(x, y, f) {
      fillP(ctx, ellP(x + 20, y + 70, 30, 10), 'rgba(30,40,30,0.25)');
      V(P(p => { p.moveTo(x, y); p.quadraticCurveTo(x - 50, y - 40, x - 70, y - 4); p.quadraticCurveTo(x - 46, y - 6, x - 30, y + 10); p.closePath(); }), '#5a4a6a', { sh: false, lw: 3 });
      V(P(p => { p.moveTo(x, y); p.quadraticCurveTo(x + 50, y - 40, x + 70, y - 4); p.quadraticCurveTo(x + 46, y - 6, x + 30, y + 10); p.closePath(); }), '#5a4a6a', { sh: false, lw: 3 });
      V(ellP(x, y, 22, 20), '#7a6a8a', { sh: false }); fillP(ctx, ellP(x - 7, y - 3, 4, 5), '#ff5a5a'); fillP(ctx, ellP(x + 7, y - 3, 4, 5), '#ff5a5a');
      hp(x, y - 46, f);
    }
    // dust kicked up behind walkers
    for (const [x, y, a] of [[70, 300, 0], [270, 310, 0.5], [490, 570, 0.35], [800, 640, -0.2], [1110, 350, -0.6], [1360, 290, 0.3]]) for (let k = 0; k < 3; k++) fillP(ctx, ellP(x - Math.cos(a) * k * 22, y - Math.sin(a) * k * 22 + 16, 12 - k * 3, 9 - k * 2), `rgba(255,244,220,${0.75 - k * 0.2})`);
    beetle(120, 292, 0, 1); beetle(330, 340, 0.5, 0.8); boar(560, 600, 0.35, 0.6); beetle(860, 630, -0.2, 0.4, true); beetle(1000, 520, -1.2, 0.9, true);
    boar(1180, 320, -0.6, 0.9); beetle(1420, 310, 0.3, 1); bat(700, 300, 0.7); bat(1240, 180, 1);
    // projectiles: cannon ball arc + splash, arrows, lightning
    strokeP(ctx, P(p => { p.moveTo(690, 470); p.quadraticCurveTo(640, 420, 600, 545); }), 'rgba(255,255,255,0.6)', 4);
    V(ellP(600, 545, 14, 14), '#3a3d4a', { sh: false, lw: 3 });
    for (const [ex, ey, er] of [[520, 560, 34], [600, 560, 30], [530, 650, 28], [610, 650, 26]]) V(ellP(ex, ey, er, er), '#d8d4dc', { sh: false, lw: 3 });
    { const g = ctx.createRadialGradient(560, 610, 20, 560, 610, 170); g.addColorStop(0, 'rgba(255,220,120,0.6)'); g.addColorStop(1, 'rgba(255,220,120,0)'); ctx.fillStyle = g; ctx.fillRect(390, 440, 340, 340); }
    strokeP(ctx, ellP(560, 616, 104, 60), 'rgba(255,255,255,0.8)', 5);
    V(polyP(star(560, 610, 76, 42, 9, 0.2)), '#ff8a2a', { sh: false, lw: 3 }); fillP(ctx, polyP(star(560, 610, 56, 32, 9, 0.5)), '#ffc04a'); fillP(ctx, polyP(star(560, 610, 34, 18, 9, 0.6)), '#fff6c0');
    for (const [dx, dy, a] of [[-110, -40, 0.5], [100, -70, 1.2], [-90, 60, 2.2], [120, 40, 0.1], [20, -100, 0.8]]) { ctx.save(); ctx.translate(560 + dx, 610 + dy); ctx.rotate(a); V(rrP(-8, -5, 16, 10, 3), '#8a6a4a', { sh: false, lw: 3 }); ctx.restore(); }
    ctx.save(); ctx.translate(390, 380); ctx.rotate(-0.6); V(rrP(-30, -3, 60, 6, 3), '#8a5a3a', { sh: false, lw: 2 }); fillP(ctx, polyP([[30, -8], [44, 0], [30, 8]]), L); ctx.restore();
    strokeP(ctx, polyP([[1300, 360], [1340, 340], [1360, 380], [1400, 330], [1420, 312]], false), '#e8d8ff', 7); strokeP(ctx, polyP([[1300, 360], [1340, 340], [1360, 380], [1400, 330], [1420, 312]], false), '#9a6aff', 3);
    // ---------- foreground bushes, partly out of frame (darker, closer) ----------
    function fgBush(x, y, s) { const bp = P(p => { for (const [dx, dy, rr] of [[0, 0, 110], [-120, 40, 80], [110, 50, 90], [-40, -90, 70], [60, -80, 76]]) { p.moveTo(x + (dx + rr) * s, y + dy * s); p.arc(x + dx * s, y + dy * s, rr * s, 0, 7); } }); strokeP(ctx, bp, '#1e3a32', 12); fillP(ctx, bp, '#24503c'); ctx.save(); ctx.clip(bp); ctx.translate(-20 * s, -24 * s); fillP(ctx, bp, '#2e6446'); ctx.restore(); for (let k = 0; k < 8; k++) { const a = r() * 6.28, d = r() * 90 * s; fillP(ctx, ellP(x + Math.cos(a) * d - 20, y + Math.sin(a) * d - 30, 16 * s, 10 * s, a), '#3e7a52'); } }
    fgBush(-30, 1080, 1.1); fgBush(1960, 1090, 1.0);
    // ---------- light: warm sun top-left, cool shade bottom-right ----------
    ctx.save(); ctx.globalCompositeOperation = 'soft-light';
    { const g = ctx.createRadialGradient(150, 0, 40, 150, 0, 1500); g.addColorStop(0, 'rgba(255,214,140,0.8)'); g.addColorStop(1, 'rgba(255,214,140,0)'); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H); }
    { const g = ctx.createRadialGradient(1920, 1080, 40, 1920, 1080, 1100); g.addColorStop(0, 'rgba(70,90,200,0.7)'); g.addColorStop(1, 'rgba(70,90,200,0)'); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H); }
    ctx.restore();
    // ---------- selected tower popup ----------
    const panelSh = (x, y, w2, h2, rr) => fillP(ctx, rrP(x + 6, y + 8, w2, h2, rr), 'rgba(30,40,90,0.25)');
    panelSh(820, 120, 270, 150, 20); fillP(ctx, polyP([[880, 270], [800, 396], [930, 270]]), 'rgba(30,40,90,0.25)');
    V(polyP([[870, 262], [790, 388], [920, 262]]), '#ffffff', { sh: false });
    V(rrP(820, 120, 270, 150, 20), '#ffffff', { sh: false }); fillP(ctx, rrP(860, 258, 70, 14, 0), '#ffffff');
    htext(ctx, 'Boom Mortar  II', 840, 160, { size: 26, weight: 800, fill: L });
    V(rrP(840, 180, 110, 70, 14), '#6ad05a', { sh: false, lw: 3 }); htext(ctx, '▲ 150', 895, 226, { size: 26, weight: 900, fill: '#fff', align: 'center' });
    V(rrP(965, 180, 105, 70, 14), '#e86a5a', { sh: false, lw: 3 }); htext(ctx, 'SELL 90', 1017, 226, { size: 22, weight: 900, fill: '#fff', align: 'center' });
    // ---------- HUD ----------
    panelSh(30, 24, 760, 76, 22); panelSh(1290, 24, 330, 76, 22); for (let i = 0; i < 3; i++) panelSh(1650 + i * 84, 24, 72, 76, 20); panelSh(560, 960, 800, 100, 26);
    V(rrP(30, 24, 760, 76, 22), 'rgba(255,255,255,0.95)', { sh: false });
    V(P(p => { p.moveTo(76, 78); p.bezierCurveTo(40, 54, 48, 30, 76, 44); p.bezierCurveTo(104, 30, 112, 54, 76, 78); }), '#ff5a6a', { sh: false, lw: 3 });
    htext(ctx, '18', 112, 76, { size: 38, weight: 900, fill: L });
    V(ellP(220, 62, 20, 20), '#ffd23a', { sh: false, lw: 3 }); htext(ctx, '340', 252, 76, { size: 38, weight: 900, fill: L });
    htext(ctx, 'WAVE 12 / 30', 400, 76, { size: 38, weight: 900, fill: L });
    // next wave preview
    V(rrP(1290, 24, 330, 76, 22), 'rgba(255,255,255,0.92)', { sh: false });
    htext(ctx, 'NEXT', 1314, 74, { size: 26, weight: 900, fill: '#7a7a8a' });
    V(ellP(1420, 62, 20, 16), '#7a5ad0', { sh: false, lw: 3 }); htext(ctx, 'x14', 1446, 74, { size: 24, weight: 900, fill: L });
    V(ellP(1530, 62, 22, 16), '#8a8f9e', { sh: false, lw: 3 }); htext(ctx, 'x4', 1558, 74, { size: 24, weight: 900, fill: L });
    // speed buttons
    [['1x', false], ['2x', true], ['3x', false]].forEach(([t, on], i) => { V(rrP(1650 + i * 84, 24, 72, 76, 20), on ? '#ffd23a' : 'rgba(255,255,255,0.92)', { sh: false }); htext(ctx, t, 1686 + i * 84, 74, { size: 30, weight: 900, fill: L, align: 'center' }); });
    // build bar
    V(rrP(560, 960, 800, 100, 26), 'rgba(255,255,255,0.94)', { sh: false });
    const cards = [['#c08a5a', 70], ['#7a8090', 120], ['#8ae8ff', 100], ['#b48aff', 160], ['#6ad05a', 200]];
    cards.forEach(([c, cost], i) => {
      const x = 590 + i * 152; V(rrP(x, 972, 136, 76, 16), i === 1 ? '#fff2c0' : '#eef0f6', { sh: false, lw: 3 });
      const ix = x + 38, iy = 1010;
      if (i === 0) { V(rrP(ix - 14, iy - 10, 28, 30, 4), '#c08a5a', { sh: false, lw: 3 }); V(polyP([[ix - 20, iy - 8], [ix, iy - 30], [ix + 20, iy - 8]]), '#e05a4a', { sh: false, lw: 3 }); }
      else if (i === 1) { V(ellP(ix, iy + 6, 20, 16), '#7a8090', { sh: false, lw: 3 }); ctx.save(); ctx.translate(ix, iy); ctx.rotate(-0.7); V(rrP(0, -7, 28, 14, 4), '#4a4e5e', { sh: false, lw: 3 }); ctx.restore(); }
      else if (i === 2) { V(polyP([[ix, iy - 30], [ix + 14, iy], [ix, iy + 24], [ix - 14, iy]]), '#8ae8ff', { sh: false, lw: 3 }); fillP(ctx, polyP([[ix, iy - 26], [ix, iy + 20], [ix - 10, iy]]), '#c8f6ff'); }
      else if (i === 3) { V(rrP(ix - 6, iy - 6, 12, 30, 4), '#6a5aa0', { sh: false, lw: 3 }); V(ellP(ix, iy - 14, 14, 14), '#b48aff', { sh: false, lw: 3 }); }
      else { V(P(p => { p.moveTo(ix, iy + 22); p.quadraticCurveTo(ix - 30, iy - 4, ix, iy - 28); p.quadraticCurveTo(ix + 30, iy - 4, ix, iy + 22); }), '#6ad05a', { sh: false, lw: 3 }); strokeP(ctx, P(p => { p.moveTo(ix, iy + 20); p.lineTo(ix, iy - 18); }), L, 3); }
      V(ellP(x + 92, 1010, 14, 14), '#ffd23a', { sh: false, lw: 3 });
      htext(ctx, String(cost), x + 92, 1044, { size: 20, weight: 900, fill: L, align: 'center' });
    });
  }
};
