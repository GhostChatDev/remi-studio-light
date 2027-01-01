// 06 Shoot-'em-up — neon / synthwave. Dark navy/purple, neons only cyan #00f0ff, magenta #ff2bd6, yellow #ffe600. Vertical 3:4 play area centred.
GENRES['06'] = {
  posterize: 4,
  draw(ctx) {
    const r = RNG(66), CY = '#00f0ff', MG = '#ff2bd6', YE = '#ffe600', N0 = '#0d0221', N1 = '#1b0f3b';
    const PX = 555, PW = 810; // play area 810x1080 (3:4)
    const neon = (fn, col, blur = 18, lw = 4) => { ctx.save(); ctx.strokeStyle = col; ctx.lineWidth = lw; ctx.shadowColor = col; ctx.shadowBlur = blur; ctx.lineJoin = 'round'; ctx.lineCap = 'round'; ctx.beginPath(); fn(ctx); ctx.stroke(); ctx.lineWidth = lw * 0.4; ctx.strokeStyle = '#ffffff'; ctx.shadowBlur = 0; ctx.globalAlpha = 0.7; ctx.stroke(); ctx.restore(); };
    const ntext = (s, x, y, col, size = 34, align = 'left', w = 800) => { ctx.save(); ctx.shadowColor = col; ctx.shadowBlur = 16; htext(ctx, s, x, y, { size, font: 'JetBrains Mono', weight: w, fill: col, align }); ctx.restore(); };
    // ---------- side panels ----------
    ctx.fillStyle = N0; ctx.fillRect(0, 0, W, H);
    for (let y = 0; y < H; y += 6) { ctx.fillStyle = 'rgba(27,15,59,0.6)'; ctx.fillRect(0, y, W, 2); }
    // ---------- play area ----------
    ctx.save(); ctx.beginPath(); ctx.rect(PX, 0, PW, H); ctx.clip();
    vgradFill(ctx, PX, 0, PW, H, ['#05010f', N0, N1, '#2a0f4a']);
    // stars
    for (let i = 0; i < 120; i++) { ctx.fillStyle = `rgba(255,255,255,${0.2 + r() * 0.6})`; ctx.fillRect(PX + r() * PW, r() * 600, 2, 2); }
    // the sun's glow (key light, warm) and a farther, paler mountain range
    { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createRadialGradient(960, 300, 120, 960, 300, 520); g.addColorStop(0, 'rgba(255,60,180,0.35)'); g.addColorStop(0.5, 'rgba(160,30,140,0.12)'); g.addColorStop(1, 'rgba(120,20,120,0)'); ctx.fillStyle = g; ctx.fillRect(PX, 0, PW, 700); ctx.restore(); }
    // striped sun at the far top (horizon)
    ctx.save(); ctx.beginPath(); ctx.arc(960, 330, 230, Math.PI, 0); ctx.closePath(); ctx.clip();
    const sg = ctx.createLinearGradient(0, 100, 0, 330); sg.addColorStop(0, YE); sg.addColorStop(1, MG); ctx.fillStyle = sg; ctx.fillRect(700, 90, 520, 260);
    ctx.fillStyle = '#05010f'; for (let i = 0; i < 7; i++) { const y = 210 + i * 18; ctx.fillRect(700, y, 520, 4 + i * 2.2); }
    ctx.restore();
    ctx.fillStyle = '#2a0c4e'; ctx.beginPath(); ctx.moveTo(PX, 340); for (let x = 0; x <= PW; x += 20) ctx.lineTo(PX + x, 312 - Math.abs(Math.sin(x * 0.02 + 1) * 46) - Math.abs(Math.sin(x * 0.07) * 10)); ctx.lineTo(PX + PW, 340); ctx.fill();
    // dark mountain shapes on the horizon
    ctx.fillStyle = '#12052a'; ctx.beginPath(); ctx.moveTo(PX, 340); for (let x = 0; x <= PW; x += 30) ctx.lineTo(PX + x, 330 - Math.abs(Math.sin(x * 0.013) * 70) - (x % 90 === 0 ? 20 : 0)); ctx.lineTo(PX + PW, 340); ctx.fill();
    neon(c => { c.moveTo(PX, 335); for (let x = 0; x <= PW; x += 30) c.lineTo(PX + x, 330 - Math.abs(Math.sin(x * 0.013) * 70) - (x % 90 === 0 ? 20 : 0)); }, MG, 10, 2);
    // perspective grid floor scrolling toward the player
    ctx.fillStyle = '#0a0220'; ctx.fillRect(PX, 340, PW, H - 340);
    ctx.save(); ctx.globalAlpha = 0.32;
    for (let i = -12; i <= 12; i++) neon(c => { c.moveTo(960 + i * 24, 340); c.lineTo(960 + i * 150, H); }, MG, 8, 2);
    for (let k = 0; k < 14; k++) { const t = k / 13, y = 340 + (H - 340) * Math.pow(t, 2.1); neon(c => { c.moveTo(PX, y); c.lineTo(PX + PW, y); }, MG, 8, 1.5 + t * 2); }
    ctx.restore();
    // the sun reflects down the grid; haze where the floor meets the sky
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    { const g = ctx.createRadialGradient(960, 342, 10, 960, 342, 420); g.addColorStop(0, 'rgba(255,170,90,0.4)'); g.addColorStop(0.5, 'rgba(255,60,160,0.12)'); g.addColorStop(1, 'rgba(255,60,160,0)'); ctx.save(); ctx.translate(960, 342); ctx.scale(0.5, 1); ctx.translate(-960, -342); ctx.fillStyle = g; ctx.fillRect(540, 342, 840, 420); ctx.restore(); }
    { const g = ctx.createLinearGradient(0, 290, 0, 420); g.addColorStop(0, 'rgba(255,43,214,0)'); g.addColorStop(0.45, 'rgba(255,43,214,0.28)'); g.addColorStop(1, 'rgba(255,43,214,0)'); ctx.fillStyle = g; ctx.fillRect(PX, 290, PW, 130); }
    { const g = ctx.createRadialGradient(980, 960, 10, 980, 960, 220); g.addColorStop(0, 'rgba(0,240,255,0.35)'); g.addColorStop(1, 'rgba(0,240,255,0)'); ctx.save(); ctx.translate(980, 960); ctx.scale(1.4, 0.5); ctx.translate(-980, -960); ctx.fillStyle = g; ctx.fillRect(700, 700, 560, 520); ctx.restore(); }
    ctx.restore();
    // ---------- boss: a neon manta core ----------
    const bx = 960, by = 250;
    ctx.save(); { const g = ctx.createLinearGradient(0, by - 110, 0, by + 90); g.addColorStop(0, '#3a0c5a'); g.addColorStop(1, '#0d0221'); ctx.fillStyle = g; } ctx.beginPath(); ctx.moveTo(bx, by - 110); ctx.lineTo(bx + 230, by - 10); ctx.lineTo(bx + 140, by + 40); ctx.lineTo(bx + 60, by + 20); ctx.lineTo(bx, by + 90); ctx.lineTo(bx - 60, by + 20); ctx.lineTo(bx - 140, by + 40); ctx.lineTo(bx - 230, by - 10); ctx.closePath(); ctx.fill(); ctx.restore();
    neon(c => { c.moveTo(bx, by - 110); c.lineTo(bx + 230, by - 10); c.lineTo(bx + 140, by + 40); c.lineTo(bx + 60, by + 20); c.lineTo(bx, by + 90); c.lineTo(bx - 60, by + 20); c.lineTo(bx - 140, by + 40); c.lineTo(bx - 230, by - 10); c.closePath(); }, MG, 24, 5);
    neon(c => { c.moveTo(bx - 120, by - 20); c.lineTo(bx, by - 70); c.lineTo(bx + 120, by - 20); }, CY, 14, 3);
    ctx.save(); ctx.globalAlpha = 0.35; for (const [a, b2, c2, d] of [[-200, -6, -70, 40], [200, -6, 70, 40], [-90, -40, -40, 10], [90, -40, 40, 10], [-160, 10, -110, 30], [160, 10, 110, 30]]) neon(c => { c.moveTo(bx + a, by + b2); c.lineTo(bx + c2, by + d); }, MG, 6, 2); ctx.restore();
    for (const tx of [-150, 150]) { neon(c => { c.arc(bx + tx, by + 4, 14, 0, 7); }, CY, 14, 3); ctx.save(); ctx.shadowColor = YE; ctx.shadowBlur = 16; fillP(ctx, ellP(bx + tx, by + 4, 5, 5), YE); ctx.restore(); }
    { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createRadialGradient(bx, by + 6, 10, bx, by + 6, 120); g.addColorStop(0, 'rgba(255,230,0,0.5)'); g.addColorStop(1, 'rgba(255,230,0,0)'); ctx.fillStyle = g; ctx.fillRect(bx - 120, by - 114, 240, 240); ctx.restore(); }
    neon(c => { c.arc(bx, by + 6, 34, 0, 7); }, YE, 24, 5);
    ctx.save(); ctx.shadowColor = YE; ctx.shadowBlur = 30; fillP(ctx, ellP(bx, by + 6, 16, 16), '#fffbd0'); ctx.restore();
    // boss bar inside play area
    ctx.fillStyle = 'rgba(255,43,214,0.25)'; ctx.fillRect(PX + 30, 24, PW - 60, 10); ctx.save(); ctx.shadowColor = MG; ctx.shadowBlur = 12; ctx.fillStyle = MG; ctx.fillRect(PX + 30, 24, (PW - 60) * 0.62, 10); ctx.restore();
    // ---------- bullet patterns (fixed, learnable) ----------
    function bullet(x, y, col, rr = 9) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.shadowColor = col; ctx.shadowBlur = 16; fillP(ctx, ellP(x, y, rr, rr), col); ctx.restore(); fillP(ctx, ellP(x, y, rr * 0.55, rr * 0.55), '#ffffff'); }
    // two interleaved spiral arms (magenta)
    for (let arm = 0; arm < 6; arm++) for (let k = 0; k < 16; k++) { const a = arm / 6 * Math.PI * 2 + k * 0.17, d = 80 + k * 30; const x = bx + Math.cos(a) * d, y = by + 6 + Math.sin(a) * d * 0.95; if (y > 30 && y < 1040) bullet(x, y, MG, 9); }
    // a ring (cyan, rice-shaped)
    for (let i = 0; i < 28; i++) { const a = i / 28 * Math.PI * 2, d = 330; const x = bx + Math.cos(a) * d, y = by + 60 + Math.sin(a) * d; if (y < 40) continue; ctx.save(); ctx.translate(x, y); ctx.rotate(a); ctx.globalCompositeOperation = 'lighter'; ctx.shadowColor = CY; ctx.shadowBlur = 14; fillP(ctx, ellP(0, 0, 14, 6), CY); ctx.restore(); fillP(ctx, ellP(x, y, 5, 3), '#fff'); }
    // aimed stream (yellow) toward the player
    for (let k = 0; k < 7; k++) bullet(1110 - k * 22, 430 + k * 64, YE, 7);
    // ---------- small enemies ----------
    function fighter(x, y, s) { neon(c => { c.moveTo(x, y + 30 * s); c.lineTo(x + 34 * s, y - 20 * s); c.lineTo(x, y - 6 * s); c.lineTo(x - 34 * s, y - 20 * s); c.closePath(); }, MG, 14, 3); }
    fighter(690, 520, 1); fighter(760, 470, 0.9); fighter(1230, 560, 1);
    { const ex = 1170, ey = 495; ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createRadialGradient(ex, ey, 4, ex, ey, 70); g.addColorStop(0, 'rgba(255,240,180,0.8)'); g.addColorStop(0.4, 'rgba(255,43,214,0.35)'); g.addColorStop(1, 'rgba(255,43,214,0)'); ctx.fillStyle = g; ctx.fillRect(ex - 70, ey - 70, 140, 140); ctx.restore();
      neon(c => { c.arc(ex, ey, 40, 0, 7); }, MG, 16, 2);
      for (let i = 0; i < 8; i++) { const a = i / 8 * 6.283 + 0.3, d0 = 18, d1 = 34 + (i % 3) * 10; neon(c => { c.moveTo(ex + Math.cos(a) * d0, ey + Math.sin(a) * d0); c.lineTo(ex + Math.cos(a) * d1, ey + Math.sin(a) * d1); }, i % 2 ? YE : MG, 10, 3); } }
    // ---------- player ship ----------
    const sx = 980, sy = 900;
    // player shots
    for (let k = 0; k < 9; k++) for (const ox of [-26, 0, 26]) { const y = sy - 70 - k * 70; if (y - 34 < by + 40 + Math.abs(ox) * 0.4) continue; neon(c => { c.moveTo(sx + ox + (ox * k * 0.12), y); c.lineTo(sx + ox + (ox * k * 0.12), y - 34); }, CY, 12, 6); }
    // hits sparking on the boss's belly
    for (const [x, y, s2] of [[955, 300, 1], [1004, 296, 0.8], [928, 292, 0.7]]) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.shadowColor = CY; ctx.shadowBlur = 20; fillP(ctx, polyP(star(x, y, 26 * s2, 6 * s2, 4, 0.3)), '#ffffff'); ctx.restore(); }
    for (let i = 0; i < 10; i++) { const a = -Math.PI / 2 + (r() - 0.5) * 2.6, d = 20 + r() * 30; neon(c => { c.moveTo(960 + Math.cos(a) * d, 300 - Math.sin(a) * d * -1); c.lineTo(960 + Math.cos(a) * (d + 12), 300 - Math.sin(a) * (d + 12) * -1); }, CY, 8, 2); }
    // option drones
    for (const ox of [-80, 80]) { neon(c => { c.arc(sx + ox, sy + 20, 14, 0, 7); }, CY, 14, 3); neon(c => { c.moveTo(sx + ox, sy); c.lineTo(sx + ox, sy - 60); }, CY, 10, 3); }
    ctx.save(); { const g = ctx.createLinearGradient(0, sy - 70, 0, sy + 50); g.addColorStop(0, '#0a4a6a'); g.addColorStop(1, '#0d0221'); ctx.fillStyle = g; } ctx.beginPath(); ctx.moveTo(sx, sy - 70); ctx.lineTo(sx + 52, sy + 40); ctx.lineTo(sx + 16, sy + 26); ctx.lineTo(sx, sy + 50); ctx.lineTo(sx - 16, sy + 26); ctx.lineTo(sx - 52, sy + 40); ctx.closePath(); ctx.fill(); ctx.restore();
    neon(c => { c.moveTo(sx, sy - 70); c.lineTo(sx + 52, sy + 40); c.lineTo(sx + 16, sy + 26); c.lineTo(sx, sy + 50); c.lineTo(sx - 16, sy + 26); c.lineTo(sx - 52, sy + 40); c.closePath(); }, CY, 22, 5);
    neon(c => { c.moveTo(sx - 10, sy + 54); c.lineTo(sx, sy + 96); c.lineTo(sx + 10, sy + 54); }, YE, 18, 4);
    ctx.save(); ctx.globalAlpha = 0.6; neon(c => { c.moveTo(sx - 30, sy + 28); c.lineTo(sx - 8, sy - 20); c.moveTo(sx + 30, sy + 28); c.lineTo(sx + 8, sy - 20); }, CY, 6, 2); ctx.restore();
    fillP(ctx, P(p => { p.moveTo(sx, sy - 44); p.lineTo(sx + 9, sy - 18); p.lineTo(sx, sy - 10); p.lineTo(sx - 9, sy - 18); p.closePath(); }), 'rgba(180,250,255,0.85)');
    // graze sparks where bullets skim the ship
    for (const [x, y] of [[1030, 860], [935, 880], [1040, 905]]) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.shadowColor = '#fff'; ctx.shadowBlur = 10; fillP(ctx, polyP(star(x, y, 10, 2.5, 4, 0.2)), '#ffffff'); ctx.restore(); }
    // focus mode: hitbox dot + ring
    ctx.save(); ctx.strokeStyle = 'rgba(255,255,255,0.6)'; ctx.setLineDash([6, 6]); ctx.lineWidth = 2; ctx.beginPath(); ctx.arc(sx, sy + 2, 40, 0, 7); ctx.stroke(); ctx.restore();
    ctx.save(); ctx.shadowColor = '#fff'; ctx.shadowBlur = 12; fillP(ctx, ellP(sx, sy + 2, 7, 7), '#ffffff'); ctx.restore(); fillP(ctx, ellP(sx, sy + 2, 3.5, 3.5), MG);
    // power item
    ctx.save(); ctx.translate(800, 760); ctx.rotate(Math.PI / 4); neon(c => { c.rect(-16, -16, 32, 32); }, YE, 18, 4); ctx.restore();
    ntext('P', 800, 772, YE, 24, 'center');
    // foreground: dark towers rushing past at the edges (closest plane, out of frame)
    for (const [x0, dir] of [[PX, 1], [PX + PW, -1]]) {
      ctx.fillStyle = '#05010c'; ctx.beginPath(); ctx.moveTo(x0, H); ctx.lineTo(x0, 830); ctx.lineTo(x0 + dir * 34, 800); ctx.lineTo(x0 + dir * 40, 900); ctx.lineTo(x0 + dir * 66, 916); ctx.lineTo(x0 + dir * 72, H); ctx.fill();
      ctx.save(); ctx.globalAlpha = 0.7; neon(c => { c.moveTo(x0 + dir * 34, 802); c.lineTo(x0 + dir * 40, 900); c.lineTo(x0 + dir * 66, 918); c.lineTo(x0 + dir * 72, H); }, dir > 0 ? MG : CY, 10, 2); ctx.restore();
      for (let y = 860; y < H; y += 40) { ctx.fillStyle = 'rgba(255,230,0,0.5)'; ctx.fillRect(x0 + dir * 18 - 3, y, 6, 12); }
    }
    ctx.restore(); // end clip
    // play-area frame
    neon(c => { c.rect(PX, -10, PW, H + 20); }, CY, 20, 4);
    // panel frames (thin neon, low glow) so the side HUD sits in boxes
    ctx.save(); ctx.globalAlpha = 0.45;
    for (const [x, y, w2, h2, col] of [[90, 90, 380, 510, CY], [90, 700, 380, 280, MG], [1410, 90, 440, 280, MG], [1410, 400, 440, 440, CY]]) neon(c => { c.roundRect(x, y, w2, h2, 16); }, col, 10, 2);
    ctx.restore();
    // ---------- left panel ----------
    ntext('STAGE', 120, 140, CY, 34); ntext('03', 120, 200, '#ffffff', 64);
    ntext('CHAIN', 120, 320, CY, 34); ntext('x128', 120, 384, YE, 64);
    ntext('GRAZE', 120, 500, CY, 34); ntext('0412', 120, 560, '#ffffff', 52);
    // chain gauge
    ctx.fillStyle = 'rgba(255,230,0,0.15)'; ctx.fillRect(120, 410, 300, 14); ctx.save(); ctx.shadowColor = YE; ctx.shadowBlur = 12; ctx.fillStyle = YE; ctx.fillRect(120, 410, 210, 14); ctx.restore();
    // decorative neon sun mark in the corner (invented title glyph)
    neon(c => { c.arc(270, 860, 110, Math.PI, 0); c.closePath(); }, MG, 22, 4);
    for (let i = 0; i < 4; i++) neon(c => { c.moveTo(270 - 100 + i * 8, 820 + i * 12); c.lineTo(270 + 100 - i * 8, 820 + i * 12); }, MG, 10, 3);
    ntext('VOLTWING', 270, 930, CY, 44, 'center', 800);
    // ---------- right panel ----------
    ntext('HI-SCORE', 1440, 140, MG, 30); ntext('02 000 000', 1440, 190, '#ffffff', 44);
    ntext('SCORE', 1440, 280, CY, 30); ntext('01 284 560', 1440, 330, '#ffffff', 44);
    ntext('POWER', 1440, 440, CY, 30);
    for (let i = 0; i < 8; i++) { ctx.save(); ctx.shadowColor = i < 6 ? CY : 'transparent'; ctx.shadowBlur = 12; ctx.fillStyle = i < 6 ? CY : 'rgba(0,240,255,0.15)'; ctx.fillRect(1440 + i * 48, 466, 38, 26); ctx.restore(); }
    ntext('LIVES', 1440, 580, CY, 30);
    for (let i = 0; i < 3; i++) { const x = 1470 + i * 70, y = 640; neon(c => { c.moveTo(x, y - 26); c.lineTo(x + 22, y + 18); c.lineTo(x, y + 10); c.lineTo(x - 22, y + 18); c.closePath(); }, CY, 14, 3); }
    ntext('BOMBS', 1440, 740, CY, 30);
    for (let i = 0; i < 2; i++) { const x = 1470 + i * 70, y = 798; neon(c => { const p = star(x, y, 24, 10); c.moveTo(p[0][0], p[0][1]); p.forEach(q => c.lineTo(q[0], q[1])); c.closePath(); }, YE, 16, 3); }
  }
};
