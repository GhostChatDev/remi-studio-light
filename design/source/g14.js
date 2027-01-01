// 14 Deckbuilder roguelike — hand-drawn cartoon HD: even 5 px navy lines, flat colours + 1 shadow tone; softer, unlined world.
GENRES['14'] = {
  posterize: 5,
  draw(ctx) {
    const r = RNG(1414), L = '#22203a', LW = 5;
    const C = (p, f, s, lw = LW) => cel(ctx, p, f, s, L, lw);
    // ---------- world: dusk mushroom clearing (soft, no outlines). Key light: the low sun behind the hills, between the fighters ----------
    const SUNX = 900, SUNY = 470;
    vgradFill(ctx, 0, 0, W, H, ['#2a2a66', '#5a4a8e', '#b0709a', '#f0a888']);
    // stars and a thin moon in the dark upper sky
    for (let i = 0; i < 70; i++) { const x = r() * W, y = 80 + r() * 260; ctx.fillStyle = `rgba(255,245,230,${0.25 + r() * 0.5})`; ctx.fillRect(x, y, r() < 0.15 ? 3 : 2, r() < 0.15 ? 3 : 2); }
    ctx.save(); ctx.beginPath(); ctx.rect(0, 0, W, H); ctx.arc(1576, 160, 32, 0, 7); ctx.clip('evenodd'); ctx.fillStyle = '#fff1d8'; ctx.shadowColor = 'rgba(255,240,200,0.8)'; ctx.shadowBlur = 24; ctx.beginPath(); ctx.arc(1560, 170, 34, 0, 7); ctx.fill(); ctx.restore();
    // sun glow on the horizon
    { const g = ctx.createRadialGradient(SUNX, SUNY, 10, SUNX, SUNY, 700); g.addColorStop(0, 'rgba(255,226,160,0.95)'); g.addColorStop(0.18, 'rgba(255,190,140,0.55)'); g.addColorStop(1, 'rgba(255,160,140,0)'); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H); }
    fillP(ctx, ellP(SUNX, SUNY + 10, 70, 70), '#fff0c8');
    // soft cloud bands lit from below
    for (const [x, y, w2] of [[300, 300, 380], [1200, 260, 460], [700, 380, 300], [1650, 360, 340]]) { fillP(ctx, ellP(x, y, w2, 22), 'rgba(120,80,150,0.45)'); fillP(ctx, ellP(x + 10, y + 10, w2 * 0.85, 9), 'rgba(255,190,160,0.45)'); }
    // farthest hills (hazy, light)
    ctx.fillStyle = '#9a7aa8'; ctx.beginPath(); ctx.moveTo(0, 560); for (let x = 0; x <= W; x += 40) ctx.lineTo(x, 470 + Math.sin(x * 0.004 + 1) * 40 + Math.sin(x * 0.013) * 12); ctx.lineTo(W, 560); ctx.fill();
    // far hills
    ctx.fillStyle = '#6a5290'; ctx.beginPath(); ctx.moveTo(0, 570); for (let x = 0; x <= W; x += 40) ctx.lineTo(x, 500 + Math.sin(x * 0.006) * 46 + Math.sin(x * 0.02) * 14); ctx.lineTo(W, 570); ctx.fill();
    // distant tree line (silhouette, lit rim toward the sun)
    for (let x = -20; x < W + 40; x += 34) { const hh = 40 + Math.abs(Math.sin(x * 0.07)) * 50, yb = 548 + Math.sin(x * 0.01) * 8; ctx.fillStyle = '#4e3e78'; ctx.beginPath(); ctx.moveTo(x - 22, yb); ctx.lineTo(x, yb - hh); ctx.lineTo(x + 22, yb); ctx.fill(); }
    // giant mushrooms in the back: stems with shading, caps with gills, glowing spots
    function bigShroom(x, y, s, c, far) {
      const stem = P(p => { p.moveTo(x - 22 * s, y + 200 * s); p.quadraticCurveTo(x - 30 * s, y + 80 * s, x - 18 * s, y - 20 * s); p.lineTo(x + 18 * s, y - 20 * s); p.quadraticCurveTo(x + 30 * s, y + 80 * s, x + 26 * s, y + 200 * s); p.closePath(); });
      fillP(ctx, stem, far ? '#c8b0c0' : '#e8d6c8');
      ctx.save(); ctx.clip(stem); fillP(ctx, rrP(x + (x < SUNX ? 2 : -30) * s, y - 20 * s, 28 * s, 240 * s, 0), far ? 'rgba(90,60,130,0.3)' : 'rgba(90,60,130,0.35)'); for (let k = 0; k < 5; k++) fillP(ctx, ellP(x - 10 * s + k * 6 * s, y + 40 * s + k * 30 * s, 2 * s, 12 * s), 'rgba(120,90,130,0.25)'); ctx.restore();
      fillP(ctx, ellP(x, y - 20 * s, 150 * s, 26 * s), mix(c, '#3a2a5a', 0.45)); // gills
      ctx.save(); ctx.strokeStyle = mix(c, '#3a2a5a', 0.6); ctx.lineWidth = 2 * s; for (let k = -6; k <= 6; k++) { ctx.beginPath(); ctx.moveTo(x, y - 14 * s); ctx.lineTo(x + k * 22 * s, y - 20 * s + 14 * s); ctx.stroke(); } ctx.restore();
      const cap = P(p => { p.ellipse(x, y - 20 * s, 150 * s, 80 * s, 0, Math.PI, 0); p.closePath(); });
      fillP(ctx, cap, c);
      ctx.save(); ctx.clip(cap); fillP(ctx, ellP(x + (x < SUNX ? -60 : 60) * s, y - 70 * s, 130 * s, 70 * s), mix(c, '#3a2a6a', 0.3)); fillP(ctx, ellP(x + (x < SUNX ? 70 : -70) * s, y - 60 * s, 90 * s, 50 * s), mix(c, '#ffd0a0', 0.25)); ctx.restore();
      for (const [dx, dy, rr] of [[-70, -50, 16], [10, -80, 14], [70, -40, 15], [-20, -36, 9], [104, -24, 8], [-110, -24, 8]]) { const g = ctx.createRadialGradient(x + dx * s, y + dy * s, 1, x + dx * s, y + dy * s, rr * 2.4 * s); g.addColorStop(0, 'rgba(255,240,200,0.5)'); g.addColorStop(1, 'rgba(255,240,200,0)'); ctx.fillStyle = g; ctx.fillRect(x + (dx - rr * 2.4) * s, y + (dy - rr * 2.4) * s, rr * 4.8 * s, rr * 4.8 * s); fillP(ctx, ellP(x + dx * s, y + dy * s, rr * s, rr * 0.62 * s), 'rgba(255,244,230,0.85)'); }
    }
    bigShroom(1450, 520, 0.9, '#b06aa0', true); bigShroom(420, 540, 0.8, '#d08aa0', true);
    bigShroom(180, 470, 1.4, '#c86a8a'); bigShroom(1720, 450, 1.6, '#d07a6a');
    // atmosphere: haze over the back layers
    { const g = ctx.createLinearGradient(0, 380, 0, 600); g.addColorStop(0, 'rgba(240,170,170,0)'); g.addColorStop(1, 'rgba(240,170,170,0.3)'); ctx.fillStyle = g; ctx.fillRect(0, 380, W, 220); }
    // ground: a mossy clearing, warm light pooling in the middle, cool toward the edges
    vgradFill(ctx, 0, 560, W, 520, ['#5a7a6a', '#46645a', '#34484a']);
    { const g = ctx.createRadialGradient(SUNX, 600, 40, SUNX, 640, 900); g.addColorStop(0, 'rgba(255,200,150,0.45)'); g.addColorStop(1, 'rgba(255,200,150,0)'); ctx.fillStyle = g; ctx.fillRect(0, 560, W, 520); }
    fillP(ctx, ellP(960, 700, 900, 140), 'rgba(120,150,120,0.35)');
    fillP(ctx, ellP(940, 690, 700, 90), 'rgba(170,190,150,0.25)');
    // stones, tufts and small glowing mushrooms on the ground
    for (let i = 0; i < 26; i++) { const x = r() * W, y = 590 + r() * 220; const sz = 6 + r() * 10; fillP(ctx, ellP(x + 3, y + 3, sz, sz * 0.5), 'rgba(30,30,50,0.3)'); fillP(ctx, ellP(x, y, sz, sz * 0.55), '#7a8a8a'); fillP(ctx, ellP(x - sz * 0.3, y - sz * 0.2, sz * 0.5, sz * 0.25), x < SUNX + 300 && x > SUNX - 300 ? '#d8c8b0' : '#a0aaaa'); }
    for (let i = 0; i < 90; i++) { const x = r() * W, y = 580 + r() * 260; ctx.fillStyle = r() < 0.5 ? '#6a8a6a' : '#3e5a4e'; ctx.beginPath(); ctx.moveTo(x - 8, y); ctx.lineTo(x - 4, y - 14); ctx.lineTo(x - 1, y - 3); ctx.lineTo(x + 3, y - 18); ctx.lineTo(x + 5, y - 3); ctx.lineTo(x + 9, y - 12); ctx.lineTo(x + 10, y); ctx.closePath(); ctx.fill(); }
    for (const [x, y, c] of [[150, 640, '#7ae0ff'], [190, 655, '#7ae0ff'], [760, 600, '#ffb0d0'], [1080, 610, '#7ae0ff'], [1880, 660, '#ffb0d0'], [1840, 640, '#ffb0d0'], [640, 760, '#7ae0ff']]) { const g = ctx.createRadialGradient(x, y - 8, 1, x, y - 8, 34); g.addColorStop(0, rgba(c, 0.55)); g.addColorStop(1, rgba(c, 0)); ctx.fillStyle = g; ctx.fillRect(x - 34, y - 42, 68, 68); fillP(ctx, rrP(x - 2, y - 8, 4, 10, 2), '#e8e0f0'); fillP(ctx, P(p => { p.ellipse(x, y - 8, 9, 7, 0, Math.PI, 0); p.closePath(); }), c); }
    // fireflies: fewer, varied, clustered near the wisp and the light
    for (let i = 0; i < 28; i++) { const near = i < 10, x = near ? 1700 + (r() - 0.5) * 360 : r() * W, y = near ? 420 + (r() - 0.5) * 300 : 120 + r() * 500, rr = 6 + r() * 12; const g = ctx.createRadialGradient(x, y, 1, x, y, rr); g.addColorStop(0, 'rgba(255,240,150,0.95)'); g.addColorStop(1, 'rgba(255,240,150,0)'); ctx.fillStyle = g; ctx.fillRect(x - rr, y - rr, rr * 2, rr * 2); ctx.fillStyle = '#fffbe0'; ctx.fillRect(x - 1, y - 1, 3, 3); }
    // foreground ferns in the bottom corners, partly out of frame (darker, closer; the piles sit on top)
    function fern(bx, by, ang, len, dir) { ctx.save(); ctx.translate(bx, by); ctx.rotate(ang); ctx.strokeStyle = '#1a2230'; ctx.lineWidth = 8; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(0, 0); ctx.quadraticCurveTo(len * 0.5, -dir * len * 0.15, len, dir * len * 0.05); ctx.stroke(); for (let k = 1; k < 18; k++) { const t = k / 18, x = len * t, y = -dir * len * 0.15 * 4 * t * (1 - t) * 0.5 + dir * len * 0.05 * t * t, l = (1 - t) * 70 + 14; for (const sd of [-1, 1]) { ctx.save(); ctx.translate(x, y); ctx.rotate(sd * 1.0); fillP(ctx, ellP(l * 0.5, 0, l * 0.55, 11), sd < 0 ? '#23303e' : '#1a2430'); ctx.restore(); } } ctx.restore(); }
    for (let i = 0; i < 5; i++) fern(-30, 1110, -1.45 + i * 0.26, 340 - i * 20, i % 2 ? 1 : -1);
    for (let i = 0; i < 5; i++) fern(1950, 1110, -Math.PI + 1.45 - i * 0.26, 340 - i * 20, i % 2 ? 1 : -1);
    // rim light: a band just inside the outline on the side facing the sun
    const realCtx = ctx;
    const layer = () => { const c = document.createElement('canvas'); c.width = W; c.height = H; return c; };
    function rimOn(src, dx, col) {
      const m = layer(), mx = m.getContext('2d');
      mx.drawImage(src, dx * 7, -4); mx.globalCompositeOperation = 'destination-out'; mx.drawImage(src, dx * 15, -1);
      mx.globalCompositeOperation = 'source-in'; mx.fillStyle = col; mx.fillRect(0, 0, W, H);
      const sx = src.getContext('2d'); sx.save(); sx.globalCompositeOperation = 'source-atop'; sx.drawImage(m, 0, 0); sx.restore();
      realCtx.drawImage(src, 0, 0);
    }
    // ---------- player: raccoon tinkerer ----------
    const px = 470, py = 690;
    fillP(ctx, ellP(px + 10, py, 130, 26), 'rgba(20,20,40,0.35)');
    const heroL = layer(); ctx = heroL.getContext('2d');
    C(blobP([[px - 120, py - 80], [px - 170, py - 140], [px - 150, py - 190], [px - 110, py - 150], [px - 70, py - 100]]), '#8a8aa0', '#6a6a82'); // tail
    for (let i = 0; i < 2; i++) fillP(ctx, ellP(px - 140 + i * 18, py - 160 + i * 30, 16, 9, -0.8), '#3a3a52');
    C(rrP(px - 56, py - 70, 40, 70, 16), '#4a4a6a', '#36364e'); C(rrP(px + 14, py - 70, 40, 70, 16), '#4a4a6a', '#36364e');
    C(blobP([[px - 80, py - 220], [px + 80, py - 220], [px + 90, py - 90], [px + 60, py - 50], [px - 60, py - 50], [px - 90, py - 90]]), '#e08a3a', '#b0652a');
    C(rrP(px - 50, py - 170, 100, 80, 18), '#6a8ab0', '#4e6a8e'); fillP(ctx, rrP(px - 20, py - 150, 40, 24, 6), '#4e6a8e');
    C(polyP([[px - 70, py - 330], [px - 100, py - 400], [px - 30, py - 360]]), '#9a9ab0', '#7a7a92'); C(polyP([[px + 70, py - 330], [px + 100, py - 400], [px + 30, py - 360]]), '#9a9ab0', '#7a7a92');
    C(ellP(px, py - 290, 100, 84), '#9a9ab0', '#7a7a92');
    fillP(ctx, P(p => { p.moveTo(px - 96, py - 300); p.quadraticCurveTo(px, py - 250, px + 96, py - 300); p.quadraticCurveTo(px + 70, py - 330, px, py - 316); p.quadraticCurveTo(px - 70, py - 330, px - 96, py - 300); }), '#3a3a52');
    C(ellP(px, py - 240, 50, 34), '#eeeaf4', '#c8c4d8'); fillP(ctx, ellP(px, py - 256, 14, 10), L);
    // goggles on forehead
    C(rrP(px - 76, py - 360, 152, 26, 12), '#5a4a3a', null); C(ellP(px - 38, py - 348, 26, 24), '#7ae0ff', '#4ab0d0'); C(ellP(px + 38, py - 348, 26, 24), '#7ae0ff', '#4ab0d0');
    fillP(ctx, ellP(px - 34, py - 300, 12, 15), '#fff'); fillP(ctx, ellP(px + 34, py - 300, 12, 15), '#fff'); fillP(ctx, ellP(px - 30, py - 298, 7, 9), L); fillP(ctx, ellP(px + 38, py - 298, 7, 9), L);
    strokeP(ctx, P(p => { p.moveTo(px - 14, py - 226); p.quadraticCurveTo(px, py - 214, px + 14, py - 226); }), L, 5);
    // wrench in hand
    ctx.save(); ctx.translate(px + 100, py - 140); ctx.rotate(-0.6);
    C(rrP(-10, -130, 20, 140, 8), '#c8d0e0', '#98a0b8'); C(P(p => { p.arc(0, -140, 34, 0.9, Math.PI * 2 + 0.25); p.lineTo(10, -150); p.lineTo(10, -128); p.closePath(); }), '#c8d0e0', '#98a0b8');
    ctx.restore();
    C(ellP(px + 96, py - 128, 24, 22), '#9a9ab0', '#7a7a92');
    ctx = realCtx; rimOn(heroL, -1, 'rgba(255,214,160,0.85)');
    // block shield badge + hp bar
    function hpBar(x, y, w, f, txt, block) {
      C(rrP(x, y, w, 34, 17), '#2a2840', null, 4); fillP(ctx, rrP(x + 6, y + 6, (w - 12) * f, 22, 11), '#ff5a6a'); fillP(ctx, rrP(x + 6, y + 6, (w - 12) * f, 8, 6), '#ffa0a8');
      htext(ctx, txt, x + w / 2, y + 27, { size: 24, weight: 900, fill: '#fff', stroke: L, lw: 6, align: 'center' });
      if (block) { C(P(p => { p.moveTo(x - 30, y - 14); p.lineTo(x + 18, y - 14); p.lineTo(x + 18, y + 22); p.quadraticCurveTo(x + 10, y + 46, x - 6, y + 54); p.quadraticCurveTo(x - 22, y + 46, x - 30, y + 22); p.closePath(); }), '#6aa8ff', '#4a80d0', 4); htext(ctx, String(block), x - 6, y + 28, { size: 30, weight: 900, fill: '#fff', stroke: L, lw: 6, align: 'center' }); }
    }
    hpBar(px - 120, py + 30, 260, 54 / 70, '54 / 70', 5);
    // ---------- enemy: thornback toad with a mushroom crown ----------
    const ex = 1360, ey = 690;
    fillP(ctx, ellP(ex, ey, 230, 40), 'rgba(20,20,40,0.35)');
    const toadL = layer(); ctx = toadL.getContext('2d');
    C(blobP([[ex - 220, ey - 30], [ex - 230, ey - 160], [ex - 120, ey - 300], [ex + 60, ey - 320], [ex + 200, ey - 220], [ex + 230, ey - 60], [ex + 160, ey], [ex - 160, ey]]), '#6aa04a', '#4a7a36', LW);
    for (let i = 0; i < 7; i++) { const a = -2.6 + i * 0.32, x = ex + Math.cos(a) * 210, y = ey - 150 + Math.sin(a) * 170; C(polyP([[x - 18, y + 10], [x + Math.cos(a) * 50, y + Math.sin(a) * 50], [x + 18, y - 4]]), '#e8d6a0', '#c0aa78', 4); }
    C(ellP(ex - 40, ey - 90, 150, 70), '#d8e8a0', '#b0c47a');
    // mouth
    C(P(p => { p.moveTo(ex - 190, ey - 130); p.quadraticCurveTo(ex - 60, ey - 60, ex + 60, ey - 120); p.quadraticCurveTo(ex - 60, ey - 90, ex - 190, ey - 130); }), '#7a2a3a', null, 4);
    // eyes
    for (const dx of [-140, -20]) { C(ellP(ex + dx, ey - 250, 46, 44), '#6aa04a', '#4a7a36'); C(ellP(ex + dx, ey - 252, 30, 30), '#ffe06a', '#e0b03a', 4); fillP(ctx, rrP(ex + dx - 4, ey - 274, 10, 42, 5), L); }
    // mushroom crown
    for (const [dx, s, c] of [[-60, 1, '#e85a5a'], [30, 0.8, '#ff9a5a'], [100, 0.7, '#e85a5a']]) { C(rrP(ex + dx - 10 * s, ey - 330 - 20 * s, 20 * s, 40 * s, 6), '#f4e8d8', '#d0c0b0', 4); C(P(p => { p.ellipse(ex + dx, ey - 340 - 20 * s, 40 * s, 30 * s, 0, Math.PI, 0); p.closePath(); }), c, mix(c, '#000', 0.25), 4); fillP(ctx, ellP(ex + dx - 10 * s, ey - 360 - 20 * s, 7 * s, 5 * s), '#fff'); }
    ctx = realCtx; rimOn(toadL, 1, 'rgba(255,214,160,0.8)');
    // INTENT: attack 12 (sword icon + number) floating above
    const ix = ex - 60, iy = 230;
    C(ellP(ix, iy, 54, 54), '#fff4e0', null, 4);
    ctx.save(); ctx.translate(ix, iy); ctx.rotate(0.78); C(rrP(-8, -40, 16, 60, 4), '#d0d8e8', '#a0a8c0', 4); C(rrP(-24, 18, 48, 12, 5), '#e0a02a', '#b07a1a', 4); C(rrP(-6, 28, 12, 18, 4), '#7a4a2a', null, 4); ctx.restore();
    htext(ctx, '12', ix + 60, iy + 40, { size: 56, weight: 900, fill: '#ff5a6a', stroke: L, lw: 10 });
    hpBar(ex - 150, ey + 30, 300, 48 / 60, '48 / 60', 0);
    // second enemy: a lantern wisp with a buff intent (up arrow)
    const wx = 1700, wy = 420;
    const wg = ctx.createRadialGradient(wx, wy, 10, wx, wy, 130); wg.addColorStop(0, 'rgba(255,220,120,0.55)'); wg.addColorStop(1, 'rgba(255,220,120,0)'); ctx.fillStyle = wg; ctx.fillRect(wx - 140, wy - 140, 280, 280);
    C(blobP([[wx, wy - 80], [wx + 50, wy - 20], [wx + 40, wy + 40], [wx + 10, wy + 70], [wx - 10, wy + 50], [wx - 30, wy + 76], [wx - 46, wy + 30], [wx - 50, wy - 20]]), '#ffd86a', '#f0a83a');
    fillP(ctx, ellP(wx - 16, wy - 6, 8, 12), L); fillP(ctx, ellP(wx + 16, wy - 6, 8, 12), L);
    C(ellP(wx, wy - 150, 34, 34), '#fff4e0', null, 4); C(polyP([[wx, wy - 176], [wx + 20, wy - 150], [wx + 8, wy - 150], [wx + 8, wy - 126], [wx - 8, wy - 126], [wx - 8, wy - 150], [wx - 20, wy - 150]]), '#7ad05a', '#4aa03a', 3);
    hpBar(wx - 80, wy + 100, 160, 1, '14 / 14', 0);
    // ---------- cards (own frame: banner on top, cost hexagon top-right, round art window) ----------
    const cards = [
      { name: 'Wrench Whack', cost: 1, col: '#e86a5a', txt: ['Deal 7', 'damage.'], icon: 'wrench' },
      { name: 'Patch Up', cost: 1, col: '#5a9ae8', txt: ['Gain 6', 'Block.'], icon: 'shield' },
      { name: 'Spark Bomb', cost: 2, col: '#e86a5a', txt: ['Deal 4 to ALL.', 'Apply 2 Burn.'], icon: 'bomb' },
      { name: 'Overclock', cost: 0, col: '#e8b83a', txt: ['Gain 1', 'Energy.'], icon: 'bolt' },
      { name: 'Tinker', cost: 1, col: '#5ac07a', txt: ['Draw 2', 'cards.'], icon: 'gear' },
    ];
    function hexP(x, y, rr) { const p = []; for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2 + Math.PI / 6; p.push([x + Math.cos(a) * rr, y + Math.sin(a) * rr]); } return polyP(p); }
    function card(c, x, y, rot, lift) {
      ctx.save(); ctx.translate(x, y - lift); ctx.rotate(rot);
      const cw = 220, ch = 310;
      ctx.save(); ctx.translate(10, 14); ctx.filter = 'blur(8px)'; fillP(ctx, rrP(-cw / 2, -ch / 2, cw, ch, 22), 'rgba(10,10,30,0.45)'); ctx.restore();
      C(rrP(-cw / 2, -ch / 2, cw, ch, 22), '#fdf3e2', '#e8d8c0');
      C(rrP(-cw / 2 + 12, -ch / 2 + 12, cw - 24, 46, 14), c.col, mix(c.col, '#000', 0.2), 4);
      htext(ctx, c.name, -cw / 2 + 24, -ch / 2 + 44, { size: c.name.length > 11 ? 21 : 24, weight: 900, fill: '#fff', stroke: L, lw: 5 });
      C(ellP(0, -20, 70, 70), mix(c.col, '#ffffff', 0.55), mix(c.col, '#ffffff', 0.3), 4);
      // icons
      if (c.icon === 'wrench') { ctx.save(); ctx.translate(0, -20); ctx.rotate(-0.7); C(rrP(-8, -10, 16, 60, 6), '#c8d0e0', '#98a0b8', 4); C(P(p => { p.arc(0, -20, 24, 0.9, Math.PI * 2 + 0.25); p.closePath(); }), '#c8d0e0', '#98a0b8', 4); ctx.restore(); }
      if (c.icon === 'shield') C(P(p => { p.moveTo(-34, -56); p.lineTo(34, -56); p.lineTo(34, -16); p.quadraticCurveTo(24, 20, 0, 30); p.quadraticCurveTo(-24, 20, -34, -16); p.closePath(); }), '#6aa8ff', '#4a80d0', 4);
      if (c.icon === 'bomb') { C(ellP(-6, -10, 36, 36), '#3a3a52', '#26263a', 4); strokeP(ctx, P(p => { p.moveTo(14, -40); p.quadraticCurveTo(30, -60, 40, -50); }), '#a8743a', 6); fillP(ctx, polyP(star(42, -52, 16, 7)), '#ffd23a'); }
      if (c.icon === 'bolt') C(polyP([[10, -70], [-28, -10], [0, -10], [-12, 34], [30, -30], [4, -30]]), '#ffe06a', '#e0a83a', 4);
      if (c.icon === 'gear') { const g = []; for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2, rr = i % 2 ? 30 : 42; g.push([Math.cos(a) * rr, -20 + Math.sin(a) * rr]); } C(polyP(g), '#a0a8c0', '#7a82a0', 4); fillP(ctx, ellP(0, -20, 12, 12), mix(c.col, '#ffffff', 0.55)); strokeP(ctx, ellP(0, -20, 12, 12), L, 4); }
      c.txt.forEach((t, i) => htext(ctx, t, 0, 92 + i * 30, { size: 25, weight: 800, fill: L, align: 'center' }));
      C(hexP(cw / 2 - 12, -ch / 2 + 6, 34), '#ffd23a', '#e0a02a');
      htext(ctx, String(c.cost), cw / 2 - 12, -ch / 2 + 22, { size: 42, weight: 900, fill: L, align: 'center' });
      ctx.restore();
    }
    const cx = 960, cy = 990;
    cards.forEach((c, i) => { const k = i - 2; if (i === 2) { const g = ctx.createRadialGradient(cx, cy - 90, 40, cx, cy - 90, 260); g.addColorStop(0, 'rgba(255,220,130,0.55)'); g.addColorStop(1, 'rgba(255,220,130,0)'); ctx.fillStyle = g; ctx.fillRect(cx - 270, cy - 360, 540, 540); } card(c, cx + k * 190, cy + Math.abs(k) * 18, k * 0.07, i === 2 ? 70 : 0); });
    for (const [sx2, sy2, sr] of [[cx - 130, 780, 12], [cx + 128, 800, 9], [cx - 118, 860, 7], [cx + 70, 742, 8], [cx - 40, 730, 6]]) { fillP(ctx, polyP(star(sx2, sy2, sr, sr * 0.35, 4)), '#fff4c0'); }
    // ---------- HUD ----------
    // energy (gear badge) left of the hand
    const g = []; for (let i = 0; i < 20; i++) { const a = i / 20 * Math.PI * 2, rr = i % 2 ? 78 : 92; g.push([400 + Math.cos(a) * rr, 930 + Math.sin(a) * rr]); }
    C(polyP(g), '#ffb03a', '#e0802a'); C(ellP(400, 930, 60, 60), '#fff2c0', '#f0d890');
    htext(ctx, '3/3', 400, 948, { size: 50, weight: 900, fill: L, align: 'center' });
    // draw / discard piles
    function pile(x, y, n, col, label) { for (let i = 2; i >= 0; i--) C(rrP(x - 50 + i * 6, y - 66 - i * 6, 100, 132, 14), i ? '#d8c8b0' : col, null, 4); C(ellP(x + 46, y + 50, 30, 30), '#2a2840', null, 4); htext(ctx, String(n), x + 46, y + 61, { size: 30, weight: 900, fill: '#fff', align: 'center' }); htext(ctx, label, x, y + 104, { size: 22, weight: 900, fill: '#fff', stroke: L, lw: 6, align: 'center' }); }
    pile(130, 920, 7, '#7a6ab0', 'DRAW'); pile(1790, 920, 3, '#6a6a7a', 'DISCARD');
    // end turn button
    C(rrP(1570, 760, 260, 84, 42), '#7ad05a', '#5aa83a'); htext(ctx, 'END TURN', 1700, 815, { size: 34, weight: 900, fill: '#fff', stroke: L, lw: 8, align: 'center' });
    // top bar: hp, gold, relics, floor
    fillP(ctx, rrP(0, 0, W, 76, 0), 'rgba(20,18,40,0.75)');
    htext(ctx, 'Pip  ·  54/70', 40, 50, { size: 32, weight: 900, fill: '#ff8a96' });
    C(ellP(330, 38, 18, 18), '#ffd23a', '#e0a02a', 4); htext(ctx, '132', 360, 50, { size: 32, weight: 900, fill: '#ffe06a' });
    const relics = ['#7ae0ff', '#ff9a5a', '#c08aff', '#7ad05a'];
    relics.forEach((c, i) => { C(ellP(520 + i * 64, 38, 24, 24), c, mix(c, '#000', 0.25), 4); fillP(ctx, polyP(star(520 + i * 64, 38, 12, 5, 4 + i)), '#fff'); });
    htext(ctx, 'ACT 1  ·  ROOM 6', W / 2 + 300, 50, { size: 30, weight: 900, fill: '#fff', align: 'center' });
    // tiny map + deck icons (right)
    C(rrP(1740, 14, 48, 48, 10), '#e8d8c0', null, 4); strokeP(ctx, P(p => { p.moveTo(1752, 50); p.lineTo(1764, 30); p.lineTo(1776, 44); }), L, 4);
    C(rrP(1810, 12, 40, 52, 8), '#7a6ab0', null, 4); htext(ctx, '15', 1866, 50, { size: 24, weight: 900, fill: '#fff' });
  }
};
