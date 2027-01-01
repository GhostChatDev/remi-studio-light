// 18 Twin-stick shooter — neon / synthwave: dark navy, four neons (cyan, magenta, yellow, green), glow.
// Top-down arena; the ship flies down-right while its turret fires up-right into an incoming wave. Grid bends around a blast.
const QSTEP = +(new URLSearchParams(location.search).get('q') || 8);
function ditherQuant(ctx, step) {
  const id = ctx.getImageData(0, 0, W, H), d = id.data;
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const i = (y * W + x) * 4, t = (BAYER[y & 3][x & 3] + 0.5) / 16;
    for (let c = 0; c < 3; c++) d[i + c] = Math.min(255, Math.floor(d[i + c] / step + t) * step);
  }
  ctx.putImageData(id, 0, 0);
}
GENRES['18'] = {
  draw(ctx) {
    const r = RNG(1818), CY = '#00f0ff', MG = '#ff2bd6', YE = '#ffe600', GR = '#39ff88', N0 = '#080820', N1 = '#0e1440', N2 = '#1a2366';
    const neon = (fn, col, blur = 18, lw = 4, core = 0.7) => { ctx.save(); ctx.strokeStyle = col; ctx.lineWidth = lw; ctx.shadowColor = col; ctx.shadowBlur = blur; ctx.lineJoin = 'round'; ctx.lineCap = 'round'; ctx.beginPath(); fn(ctx); ctx.stroke(); if (core) { ctx.lineWidth = lw * 0.4; ctx.strokeStyle = '#ffffff'; ctx.shadowBlur = 0; ctx.globalAlpha = core; ctx.stroke(); } ctx.restore(); };
    const glowDot = (x, y, rr, col, blur = 14) => { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.shadowColor = col; ctx.shadowBlur = blur; fillP(ctx, ellP(x, y, rr, rr), col); ctx.restore(); };
    const ntext = (s, x, y, col, size = 34, align = 'left', w = 800) => { ctx.save(); ctx.shadowColor = col; ctx.shadowBlur = 16; htext(ctx, s, x, y, { size, font: 'JetBrains Mono', weight: w, fill: col, align }); ctx.restore(); };
    const polyPath = (c, pts) => { c.moveTo(pts[0][0], pts[0][1]); for (let i = 1; i < pts.length; i++) c.lineTo(pts[i][0], pts[i][1]); c.closePath(); };
    const rot = (pts, x, y, a, s = 1) => pts.map(([px, py]) => [x + (px * Math.cos(a) - py * Math.sin(a)) * s, y + (px * Math.sin(a) + py * Math.cos(a)) * s]);

    // ---------- background + arena ----------
    ctx.fillStyle = N0; ctx.fillRect(0, 0, W, H);
    const AX = 60, AY = 120, AW = 1800, AH = 900;
    ctx.save(); ctx.beginPath(); ctx.roundRect(AX, AY, AW, AH, 24); ctx.clip();
    const bg = ctx.createRadialGradient(960, 560, 100, 960, 560, 1100); bg.addColorStop(0, N1); bg.addColorStop(1, N0); ctx.fillStyle = bg; ctx.fillRect(AX, AY, AW, AH);
    // warped grid: lines pushed away from the blast centre
    const BX = 1610, BY = 270;
    const warp = (x, y) => { const dx = x - BX, dy = y - BY, d = Math.hypot(dx, dy) + 1e-3, k = 90 * Math.exp(-(((d - 40) / 170) ** 2)); return [x + dx / d * k, y + dy / d * k]; };
    // grid: a crisp line over one wide faint line (no blur: big soft blurs cost PNG size and band)
    const gridLine = (pts, col, a, lw) => { ctx.save(); ctx.lineJoin = 'round'; ctx.beginPath(); const p0 = warp(...pts[0]); ctx.moveTo(p0[0], p0[1]); for (const p of pts) { const q = warp(...p); ctx.lineTo(q[0], q[1]); }
      ctx.strokeStyle = col; ctx.globalAlpha = a * 0.25; ctx.lineWidth = lw * 4; ctx.stroke(); ctx.globalAlpha = a; ctx.lineWidth = lw; ctx.stroke(); ctx.restore(); };
    for (let x = AX; x <= AX + AW; x += 60) { const pts = []; for (let y = AY; y <= AY + AH; y += 15) pts.push([x, y]); gridLine(pts, (x / 60) % 4 === 0 ? MG : '#3a4cc8', (x / 60) % 4 === 0 ? 0.45 : 0.35, (x / 60) % 4 === 0 ? 2 : 1.5); }
    for (let y = AY; y <= AY + AH; y += 60) { const pts = []; for (let x = AX; x <= AX + AW; x += 15) pts.push([x, y]); gridLine(pts, (y / 60) % 4 === 0 ? MG : '#3a4cc8', (y / 60) % 4 === 0 ? 0.45 : 0.35, (y / 60) % 4 === 0 ? 2 : 1.5); }
    // faint dust stars
    for (let i = 0; i < 120; i++) { ctx.fillStyle = `rgba(160,200,255,${0.1 + r() * 0.3})`; ctx.fillRect(AX + r() * AW, AY + r() * AH, 2, 2); }

    // ---------- the blast (an enemy cluster just popped) ----------
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    const bgl = ctx.createRadialGradient(BX, BY, 0, BX, BY, 220); bgl.addColorStop(0, 'rgba(255,230,0,0.55)'); bgl.addColorStop(0.35, 'rgba(255,43,214,0.25)'); bgl.addColorStop(1, 'rgba(255,43,214,0)'); ctx.fillStyle = bgl; ctx.fillRect(BX - 240, BY - 240, 480, 480);
    ctx.restore();
    neon(c => c.arc(BX, BY, 124, 0, 7), MG, 24, 3, 0.4);
    neon(c => c.arc(BX, BY, 78, 0, 7), YE, 20, 2, 0.5);
    for (let i = 0; i < 46; i++) { const a = r() * Math.PI * 2, d1 = 24 + r() * 50, d2 = d1 + 16 + r() * 56, col = [YE, MG, '#ffffff'][i % 3]; neon(c => { c.moveTo(BX + Math.cos(a) * d1, BY + Math.sin(a) * d1); c.lineTo(BX + Math.cos(a) * d2, BY + Math.sin(a) * d2); }, col, 10, 3, 0.5); }
    glowDot(BX, BY, 18, '#ffffff', 40);

    // ---------- enemies ----------
    const S = { x: 820, y: 620 }; // ship
    const dart = (x, y, s = 1) => { const a = Math.atan2(S.y - y, S.x - x); const p = rot([[26, 0], [-16, -16], [-8, 0], [-16, 16]], x, y, a, s); ctx.save(); ctx.fillStyle = 'rgba(255,43,214,0.12)'; ctx.beginPath(); polyPath(ctx, p); ctx.fill(); ctx.restore(); neon(c => polyPath(c, p), MG, 16, 3.5); };
    const hexd = (x, y, s = 1, a0 = 0) => { const p = []; for (let i = 0; i < 6; i++) { const a = a0 + i * Math.PI / 3; p.push([x + Math.cos(a) * 24 * s, y + Math.sin(a) * 24 * s]); } neon(c => polyPath(c, p), YE, 16, 3.5); neon(c => c.arc(x, y, 8 * s, 0, 7), YE, 10, 2.5); };
    const boxe = (x, y, s = 1, a0 = 0) => { const p = rot([[-18, -18], [18, -18], [18, 18], [-18, 18]], x, y, a0, s); const q = rot([[0, -18], [18, 0], [0, 18], [-18, 0]], x, y, a0, s); neon(c => polyPath(c, p), MG, 14, 3); neon(c => polyPath(c, q), CY, 8, 2, 0.4); };
    // wave A: darts in a chevron from the top right
    // the V opens wide around the aim line so both arms sit clear of the shot stream; only the leader is in the line of fire
    { const lx = 1150, ly = 400, ax = -0.62; for (const [arm, n] of [[ax - 0.98, 3], [ax + 0.98, 5]]) for (let k = 1; k <= n; k++) dart(lx + Math.cos(arm) * k * 68, ly + Math.sin(arm) * k * 68); }
    // wave B: hex drones drifting from the right edge
    for (const [x, y, a] of [[1640, 520, 0.2], [1720, 640, 0.6], [1590, 720, 0.1], [1820, 560, 0.4], [1540, 860, 0.9], [1520, 600, 0.3], [1780, 440, 0.7]]) hexd(x, y, 1, a);
    // wave C: spinning boxes closing in from the lower left
    for (let i = 0; i < 9; i++) { const a = 2.0 + i * 0.16, d = 420 + (i % 2) * 50; boxe(S.x + Math.cos(a) * d * 1.2, S.y + Math.sin(a) * d * 0.7, 1, i * 0.4); }
    // a few strays up-left
    dart(300, 260, 0.9); dart(380, 220, 0.9); hexd(600, 210, 0.9, 0.4);

    // ---------- multiplier chips (green) flowing to the ship ----------
    for (let i = 0; i < 34; i++) {
      const a = r() * Math.PI * 2, d = 60 + r() * 260, x = BX - 260 + Math.cos(a) * d * 0.9, y = BY + 150 + Math.sin(a) * d * 0.6;
      const t = 0.3 + r() * 0.5, px = x + (S.x - x) * t, py = y + (S.y - y) * t;
      ctx.save(); ctx.translate(px, py); ctx.rotate(Math.PI / 4); ctx.shadowColor = GR; ctx.shadowBlur = 12; ctx.fillStyle = GR; ctx.fillRect(-5, -5, 10, 10); ctx.restore();
    }

    // ---------- player shots (up-right) ----------
    const aim = -0.62, ca = Math.cos(aim), sa = Math.sin(aim);
    for (let k = 0; k < 7; k++) for (const sp of [-0.045, 0, 0.045]) {
      const d = 90 + k * 46; a = aim + sp, x = S.x + Math.cos(a) * d, y = S.y + Math.sin(a) * d;
      neon(c => { c.moveTo(x, y); c.lineTo(x - Math.cos(a) * 26, y - Math.sin(a) * 26); }, CY, 14, 6, 0.9);
    }
    // dotted aim laser
    ctx.save(); ctx.strokeStyle = 'rgba(0,240,255,0.35)'; ctx.setLineDash([4, 14]); ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(S.x + ca * 60, S.y + sa * 60); ctx.lineTo(S.x + ca * 1180, S.y + sa * 1180); ctx.stroke(); ctx.restore();
    // hit sparks on the leading darts
    // the leader is torn apart where the stream ends: shards fly on along the shot direction
    { const lx = 1150, ly = 400, rr = RNG(55); for (let i = 0; i < 10; i++) { const a = aim + (rr() - 0.5) * 1.6, d1 = 30 + rr() * 30, d2 = d1 + 14 + rr() * 22; neon(c => { c.moveTo(lx + Math.cos(a) * d1, ly + Math.sin(a) * d1); c.lineTo(lx + Math.cos(a) * d2, ly + Math.sin(a) * d2); }, i % 3 ? MG : '#ffffff', 10, 3, 0.5); }
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createRadialGradient(lx, ly, 0, lx, ly, 70); g.addColorStop(0, 'rgba(0,240,255,0.45)'); g.addColorStop(1, 'rgba(0,240,255,0)'); ctx.fillStyle = g; ctx.fillRect(lx - 70, ly - 70, 140, 140); ctx.restore(); }
    for (const [x, y] of [[1150, 400]]) { for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2 + 0.2; neon(c => { c.moveTo(x + Math.cos(a) * 8, y + Math.sin(a) * 8); c.lineTo(x + Math.cos(a) * 22, y + Math.sin(a) * 22); }, i % 2 ? CY : '#ffffff', 10, 2.5, 0.6); } glowDot(x, y, 6, '#ffffff', 20); }

    // ---------- the ship: hull points where it flies (down-right), turret aims up-right ----------
    const mv = 0.72;
    // engine ribbon behind (up-left), cyan fading into magenta
    for (let k = 0; k < 26; k++) {
      const t = k / 26, d = 52 + k * 16, wob = Math.sin(k * 0.6) * 10 * t;
      const x = S.x - Math.cos(mv) * d + Math.sin(mv) * wob, y = S.y - Math.sin(mv) * d - Math.cos(mv) * wob;
      ctx.save(); ctx.globalAlpha = 1 - t; glowDot(x, y, 9 * (1 - t) + 2, k < 9 ? CY : MG, 18); ctx.restore();
    }
    // the ship lights the grid under it (light falloff around the hero)
    { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createRadialGradient(S.x, S.y, 0, S.x, S.y, 170); g.addColorStop(0, 'rgba(0,240,255,0.22)'); g.addColorStop(0.5, 'rgba(0,160,255,0.08)'); g.addColorStop(1, 'rgba(0,120,255,0)'); ctx.fillStyle = g; ctx.fillRect(S.x - 170, S.y - 170, 340, 340); ctx.restore(); }
    const hull = rot([[48, 0], [6, -16], [-20, -36], [-30, -30], [-16, 0], [-30, 30], [-20, 36], [6, 16]], S.x, S.y, mv, 1.35);
    ctx.save(); ctx.fillStyle = N0; ctx.beginPath(); polyPath(ctx, hull); ctx.fill(); ctx.restore();
    neon(c => polyPath(c, hull), CY, 26, 5);
    neon(c => c.arc(S.x, S.y, 17, 0, 7), YE, 16, 4);
    neon(c => { c.moveTo(S.x + ca * 17, S.y + sa * 17); c.lineTo(S.x + ca * 58, S.y + sa * 58); }, YE, 16, 8, 0.9);
    glowDot(S.x, S.y, 5, '#ffffff', 12);
    // shield ring
    ctx.save(); ctx.globalAlpha = 0.5; neon(c => c.arc(S.x, S.y, 80, 0, 7), CY, 20, 2, 0); ctx.restore();
    ctx.restore(); // end arena clip
    // arena frame
    neon(c => { c.roundRect(AX, AY, AW, AH, 24); }, CY, 24, 4);

    // ---------- HUD ----------
    ntext('SCORE', 80, 44, CY, 24); ntext('04 812 330', 80, 96, '#ffffff', 46);
    ntext('HI 09 120 000', 420, 96, MG, 22, 'left', 700);
    ntext('MULTIPLIER', 960, 30, MG, 20, 'center');
    ntext('x12', 960, 90, MG, 66, 'center', 800);
    ctx.fillStyle = 'rgba(57,255,136,0.15)'; ctx.fillRect(840, 100, 240, 8); ctx.save(); ctx.shadowColor = GR; ctx.shadowBlur = 12; ctx.fillStyle = GR; ctx.fillRect(840, 100, 240 * 0.64, 8); ctx.restore();
    ntext('LIVES', 1380, 44, CY, 24);
    for (let i = 0; i < 4; i++) { const x = 1396 + i * 46, y = 80; const p = rot([[18, 0], [-10, -12], [-4, 0], [-10, 12]], x, y, -Math.PI / 2); neon(c => polyPath(c, p), CY, 12, 3); }
    ntext('BOMBS', 1630, 44, YE, 24);
    for (let i = 0; i < 3; i++) { const x = 1650 + i * 56, y = 80; neon(c => c.arc(x, y, 16, 0, 7), YE, 14, 3.5); neon(c => { c.moveTo(x + 10, y - 12); c.lineTo(x + 18, y - 22); }, YE, 10, 3); glowDot(x, y, 4, YE, 10); }
    // wave banner (bottom centre, inside the arena)
    ntext('WAVE 07', 960, 990, YE, 30, 'center');
    ntext('INCOMING  >>', 960, 1016, MG, 18, 'center', 700);
    // virtual sticks: MOVE (down-right) and AIM (up-right)
    function stick(x, y, a, label, col) {
      ctx.save(); ctx.globalAlpha = 0.6; neon(c => c.arc(x, y, 70, 0, 7), col, 14, 3, 0.3); ctx.restore();
      const kx = x + Math.cos(a) * 34, ky = y + Math.sin(a) * 34;
      ctx.save(); ctx.fillStyle = 'rgba(7,10,32,0.7)'; ctx.beginPath(); ctx.arc(kx, ky, 28, 0, 7); ctx.fill(); ctx.restore();
      neon(c => c.arc(kx, ky, 28, 0, 7), col, 16, 4);
      neon(c => { c.moveTo(x + Math.cos(a) * 80, y + Math.sin(a) * 80); c.lineTo(x + Math.cos(a) * 100, y + Math.sin(a) * 100); }, col, 10, 4);
      ntext(label, x, y + 104, col, 22, 'center');
    }
    stick(190, 880, mv, 'MOVE', CY); stick(1730, 880, aim, 'AIM', YE);
    // size budget without banding: quantize with an ordered (Bayer) dither instead of a hard posterize
    ditherQuant(ctx, QSTEP);
  }
};
