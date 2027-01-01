// 07 Endless runner — silhouette: near-black play layer (#0a0a0f) on a sunset gradient, far layers fade into the sky, thin rim light toward the sun (top-left).
GENRES['07'] = {
  draw(ctx) {
    const r = RNG(77), K = '#0a0a0f', RIM = '#ffb070';
    const sil = (path, rim = RIM, d = 4) => cel(ctx, path, K, rim, null, 0, 0, d, d);
    // sky
    vgradFill(ctx, 0, 0, W, H, [[0, '#2a1450'], [0.35, '#8a2a6a'], [0.6, '#ff6a4a'], [0.78, '#ffb85a'], [1, '#ffe0a0']]);
    // sun upper-left (the one light)
    const sg = ctx.createRadialGradient(430, 470, 40, 430, 470, 420); sg.addColorStop(0, 'rgba(255,240,200,0.9)'); sg.addColorStop(0.25, 'rgba(255,200,120,0.5)'); sg.addColorStop(1, 'rgba(255,160,90,0)');
    ctx.fillStyle = sg; ctx.fillRect(0, 0, 1000, 1000);
    fillP(ctx, ellP(430, 470, 110, 110), '#fff3d0');
    // clouds (soft bands)
    ctx.fillStyle = 'rgba(255,190,150,0.35)'; for (const [x, y, w] of [[900, 300, 500], [1300, 380, 420], [200, 250, 380]]) { ctx.beginPath(); ctx.roundRect(x, y, w, 16, 8); ctx.fill(); ctx.beginPath(); ctx.roundRect(x + 60, y + 24, w * 0.7, 10, 5); ctx.fill(); }
    // far skyline (palest, fades into the sky)
    function skyline(y0, hmin, hmax, wmin, wmax, col, seed, spires) {
      const rr = RNG(seed); ctx.fillStyle = col; ctx.beginPath(); ctx.moveTo(0, H);
      let x = 0; while (x < W + 50) { const w = wmin + rr() * (wmax - wmin), h = hmin + rr() * (hmax - hmin); ctx.lineTo(x, y0 - h); if (spires && rr() < 0.25) { ctx.lineTo(x + w / 2 - 4, y0 - h); ctx.lineTo(x + w / 2, y0 - h - 60); ctx.lineTo(x + w / 2 + 4, y0 - h); } ctx.lineTo(x + w, y0 - h); x += w; }
      ctx.lineTo(W, H); ctx.fill();
    }
    skyline(760, 60, 220, 50, 120, '#d07a7a', 1, true);
    skyline(800, 40, 180, 70, 150, '#9a4a6a', 2, true);
    skyline(860, 20, 160, 90, 180, '#5a2a52', 3, false);
    // sun rays through the skyline (warm, soft, starting outside the disc)
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.filter = 'blur(14px)';
    for (const [a, wd, al] of [[0.12, 0.07, 0.22], [0.42, 0.06, 0.18], [-0.2, 0.05, 0.15], [0.75, 0.05, 0.14], [1.05, 0.06, 0.12]]) {
      const g = ctx.createRadialGradient(430, 470, 120, 430, 470, 1400); g.addColorStop(0, `rgba(255,205,150,${al})`); g.addColorStop(1, 'rgba(255,205,150,0)'); ctx.fillStyle = g;
      const p0 = 125; ctx.beginPath(); ctx.moveTo(430 + Math.cos(a - wd * 0.3) * p0, 470 + Math.sin(a - wd * 0.3) * p0); ctx.lineTo(430 + Math.cos(a - wd) * 1600, 470 + Math.sin(a - wd) * 1600); ctx.lineTo(430 + Math.cos(a + wd) * 1600, 470 + Math.sin(a + wd) * 1600); ctx.lineTo(430 + Math.cos(a + wd * 0.3) * p0, 470 + Math.sin(a + wd * 0.3) * p0); ctx.closePath(); ctx.fill();
    }
    ctx.restore();
    // birds
    ctx.strokeStyle = '#3a1a3a'; ctx.lineWidth = 4; ctx.lineCap = 'round';
    for (let i = 0; i < 9; i++) { const x = 1100 + r() * 500, y = 160 + r() * 200, s = 10 + r() * 10; ctx.beginPath(); ctx.moveTo(x - s, y - s * 0.5); ctx.quadraticCurveTo(x - s * 0.4, y - s * 0.6, x, y); ctx.quadraticCurveTo(x + s * 0.4, y - s * 0.6, x + s, y - s * 0.5); ctx.stroke(); }
    // near background: water tower + crane (dark purple, low detail)
    ctx.fillStyle = '#2a1230';
    ctx.fillRect(1500, 520, 14, 400); ctx.fillRect(1500, 520, 380, 14); ctx.fillRect(1840, 534, 4, 120); ctx.fillRect(1820, 650, 44, 30);
    for (let x = 1514; x < 1880; x += 30) { ctx.beginPath(); ctx.moveTo(x, 520); ctx.lineTo(x + 15, 534); ctx.lineTo(x + 30, 520); ctx.lineWidth = 3; ctx.strokeStyle = '#2a1230'; ctx.stroke(); }
    ctx.beginPath(); ctx.roundRect(160, 600, 150, 120, 20); ctx.fill(); ctx.fillRect(170, 720, 10, 160); ctx.fillRect(290, 720, 10, 160); ctx.beginPath(); ctx.moveTo(150, 600); ctx.lineTo(235, 550); ctx.lineTo(320, 600); ctx.fill();
    // ---------- play layer: rooftops ----------
    // roof A (left), gap, roof B (right) with obstacles
    sil(polyP([[-20, 820], [700, 820], [700, 1100], [-20, 1100]]));
    sil(polyP([[980, 860], [1940, 860], [1940, 1100], [980, 1100]]));
    // the building faces below the roofs are not dead black: a faint warm bounce at the top, a few lit windows
    for (const [x0, x1, y0] of [[-20, 700, 820], [980, 1940, 860]]) {
      const g = ctx.createLinearGradient(0, y0, 0, y0 + 120); g.addColorStop(0, 'rgba(120,50,70,0.35)'); g.addColorStop(1, 'rgba(120,50,70,0)'); ctx.fillStyle = g; ctx.fillRect(x0 + 6, y0 + 8, x1 - x0 - 6, 120);
      ctx.fillStyle = 'rgba(255,170,110,0.05)'; for (let y = y0 + 40; y < H; y += 22) ctx.fillRect(x0, y, x1 - x0, 2);
      ctx.fillStyle = '#16101a'; ctx.fillRect(x0, y0 + 22, x1 - x0, 6); // cornice line
    }
    for (const [x, y, lit] of [[90, 940, 0], [250, 940, 1], [410, 940, 0], [570, 940, 0], [410, 1040, 0], [1060, 970, 0], [1220, 970, 1], [1380, 970, 0], [1540, 970, 0], [1700, 970, 1], [1860, 970, 0], [1380, 1060, 0]]) {
      ctx.fillStyle = lit ? 'rgba(255,160,90,0.55)' : 'rgba(50,24,50,0.5)'; ctx.fillRect(x, y, 54, 60); ctx.fillStyle = K; ctx.fillRect(x + 25, y, 4, 60); ctx.fillRect(x, y + 28, 54, 4);
      if (lit) { const g = ctx.createRadialGradient(x + 27, y + 30, 10, x + 27, y + 30, 90); g.addColorStop(0, 'rgba(255,150,80,0.12)'); g.addColorStop(1, 'rgba(255,150,80,0)'); ctx.fillStyle = g; ctx.fillRect(x - 70, y - 60, 194, 180); }
    }
    // roof details: vents, antenna, ledges
    sil(rrP(120, 760, 90, 60, 4)); sil(rrP(100, 748, 130, 16, 4));
    sil(polyP([[460, 820], [460, 640], [466, 640], [466, 820]]), RIM, 3); sil(polyP([[430, 690], [500, 690], [500, 696], [430, 696]]), RIM, 3);
    sil(rrP(1650, 780, 160, 80, 4)); sil(polyP([[1670, 780], [1730, 730], [1790, 780]]));
    ctx.fillStyle = 'rgba(255,190,110,0.9)'; ctx.fillRect(1760, 800, 10, 60); ctx.fillRect(1690, 800, 30, 20);
    { const g = ctx.createRadialGradient(1765, 850, 4, 1765, 850, 80); g.addColorStop(0, 'rgba(255,170,90,0.35)'); g.addColorStop(1, 'rgba(255,170,90,0)'); ctx.fillStyle = g; ctx.fillRect(1690, 780, 160, 100); }
    // pipes and a satellite dish on roof A
    sil(rrP(260, 800, 120, 10, 4), RIM, 3); sil(rrP(370, 780, 10, 40, 3), RIM, 3); sil(P(p => { p.ellipse(600, 770, 34, 14, -0.6, 0, Math.PI * 2); }), RIM, 3); sil(rrP(596, 774, 8, 46, 2), RIM, 2);
    sil(rrP(690, 812, 20, 14, 2)); sil(rrP(970, 852, 20, 14, 2));
    // hazard on roof B: a row of glowing-tipped spikes (shape + glow = danger)
    for (let i = 0; i < 6; i++) {
      const x = 1240 + i * 34;
      sil(polyP([[x, 860], [x + 16, 800], [x + 32, 860]]), RIM, 3);
      ctx.save(); ctx.shadowColor = '#ff3a3a'; ctx.shadowBlur = 16; fillP(ctx, ellP(x + 16, 806, 4, 4), '#ff5a4a'); ctx.restore();
    }
    // hanging sign bar to slide under
    sil(polyP([[1500, 600], [1506, 600], [1506, 740], [1500, 740]]), RIM, 2); sil(polyP([[1600, 600], [1606, 600], [1606, 740], [1600, 740]]), RIM, 2);
    sil(rrP(1480, 730, 150, 40, 4));
    // ---------- glowing orbs (the collectibles) along the jump arc ----------
    for (let i = 0; i < 9; i++) {
      const t = i / 8, x = 640 + t * 520, y = 700 - Math.sin(t * Math.PI) * 230;
      ctx.save(); ctx.shadowColor = '#fff2a0'; ctx.shadowBlur = 24; fillP(ctx, ellP(x, y, 14, 14), '#fff4c0'); ctx.restore();
      fillP(ctx, ellP(x, y, 7, 7), '#ffffff');
    }
    // ---------- hero mid-jump over the gap ----------
    const hx = 860, hy = 450;
    silGroup(ctx, g => { const f = p => g.fill(p);
    g.save(); g.translate(hx, hy); g.rotate(0.12);
    // scarf streaming back
    f(blobP([[-10, -96], [-90, -110], [-170, -86], [-230, -110], [-190, -70], [-110, -76], [-20, -80]]));
    // back leg tucked, front leg stretched forward
    f(capP(-14, 20, -70, 60, 16, 13)); f(capP(-70, 60, -110, 30, 13, 11)); f(ellP(-118, 28, 20, 10, -0.5));
    f(capP(14, 20, 70, 50, 16, 13)); f(capP(70, 50, 120, 70, 13, 11)); f(ellP(132, 70, 22, 10, 0.2));
    // torso
    f(blobP([[-30, -80], [30, -84], [42, -20], [30, 30], [-28, 30], [-40, -20]]));
    // arms: one forward, one back
    f(capP(24, -60, 80, -100, 12, 10)); f(capP(80, -100, 120, -130, 10, 9));
    f(capP(-24, -60, -80, -20, 12, 10)); f(capP(-80, -20, -120, -4, 10, 9));
    // head with a pointed hood
    f(ellP(6, -122, 38, 40)); f(polyP([[-20, -150], [-60, -180], [-30, -130]]));
    g.restore();
    }, K, RIM, 4);
    // glowing eye (the only detail)
    ctx.save(); ctx.shadowColor = '#9affff'; ctx.shadowBlur = 18; fillP(ctx, ellP(hx + 40, hy - 120, 7, 5), '#c8ffff'); ctx.restore();
    // speed streaks
    ctx.strokeStyle = 'rgba(255,230,190,0.55)'; ctx.lineWidth = 3; for (const [x, y, l] of [[640, 300, 130], [600, 350, 90], [720, 480, 120], [700, 540, 160], [680, 420, 70]]) { ctx.beginPath(); ctx.moveTo(x - l, y + l * 0.12); ctx.lineTo(x, y); ctx.stroke(); }
    // dust kicked off the roof edge, motes in the sunlight
    for (const [x, y, rr] of [[684, 804, 26], [650, 798, 18], [712, 794, 15], [626, 806, 12]]) { fillP(ctx, ellP(x, y, rr, rr * 0.7), 'rgba(200,120,120,0.35)'); fillP(ctx, ellP(x - rr * 0.3, y - rr * 0.3, rr * 0.6, rr * 0.4), 'rgba(255,190,140,0.35)'); }
    for (let i = 0; i < 26; i++) { const x = 300 + r() * 900, y = 300 + r() * 450; fillP(ctx, ellP(x, y, 2 + r() * 2, 2 + r() * 2), `rgba(255,220,170,${0.3 + r() * 0.4})`); }
    // ---------- foreground: power lines (dark, blurry) ----------
    ctx.save(); ctx.filter = 'blur(3px)'; ctx.strokeStyle = K; ctx.lineWidth = 8;
    ctx.beginPath(); ctx.moveTo(-20, 80); ctx.quadraticCurveTo(700, 210, 1940, 60); ctx.stroke();
    ctx.lineWidth = 5; ctx.beginPath(); ctx.moveTo(-20, 120); ctx.quadraticCurveTo(800, 250, 1940, 110); ctx.stroke();
    ctx.restore();
    ctx.save(); ctx.filter = 'blur(5px)'; ctx.fillStyle = '#050508';
    ctx.fillRect(-20, 960, 420, 14); for (let x = 20; x < 400; x += 70) ctx.fillRect(x, 960, 12, 140); ctx.fillRect(-20, 1030, 420, 10);
    ctx.fillRect(1840, 900, 26, 200); ctx.fillRect(1800, 940, 140, 12);
    ctx.restore();
    // ---------- HUD (minimal, white) ----------
    const T = (s, x, y, o) => { ctx.save(); ctx.shadowColor = 'rgba(30,8,40,0.7)'; ctx.shadowBlur = 10; ctx.shadowOffsetY = 3; htext(ctx, s, x, y, Object.assign({ size: 54, weight: 800, fill: '#fff8f0' }, o)); ctx.restore(); };
    T('1 284 m', 60, 100); T('BEST 2 030 m', 60, 150, { size: 26, weight: 600, fill: 'rgba(255,248,240,0.75)' });
    ctx.save(); ctx.shadowColor = '#fff2a0'; ctx.shadowBlur = 16; fillP(ctx, ellP(1640, 82, 18, 18), '#fff4c0'); ctx.restore();
    T('362', 1672, 100, { size: 48 });
    // pause button
    ctx.fillStyle = 'rgba(30,8,40,0.5)'; ctx.fillRect(1823, 64, 12, 44); ctx.fillRect(1847, 64, 12, 44);
    ctx.fillStyle = 'rgba(255,248,240,0.95)'; ctx.fillRect(1820, 60, 12, 44); ctx.fillRect(1844, 60, 12, 44);
    ctx.fillStyle = 'rgba(30,8,40,0.45)'; ctx.beginPath(); ctx.roundRect(52, 184, 84, 50, 25); ctx.fill(); ctx.strokeStyle = 'rgba(255,224,138,0.8)'; ctx.lineWidth = 3; ctx.stroke();
    T('x3', 94, 222, { size: 36, fill: '#ffe08a', align: 'center' });
  }
};
