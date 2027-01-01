// 03 Action roguelite — hand-drawn cartoon HD. 1920x1080, even 5 px navy lines, flat colour + 1 shadow tone.
GENRES['03'] = {
  posterize: 6,
  draw(ctx) {
    const r = RNG(33), L = '#1e1a33', LW = 5;
    // ---------- world (softer, no outlines) ----------
    // floor: cool stone flags with bevels, chips and moss in the joints
    vgradFill(ctx, 0, 0, W, H, ['#3a3150', '#4a4060']);
    vgradFill(ctx, 0, 300, W, 780, ['#3e3a5c', '#4c4870', '#423e64']);
    for (let y = 300; y < H; y += 90) for (let x = ((y / 90) % 2) * 70 - 70; x < W; x += 140) {
      const t = r(), base = mix('#5a5680', '#4e4a74', t);
      ctx.fillStyle = '#34304e'; ctx.beginPath(); ctx.roundRect(x + 4, y + 8, 132, 82, 10); ctx.fill();          // bevel shadow
      ctx.fillStyle = base; ctx.beginPath(); ctx.roundRect(x + 4, y + 4, 132, 78, 10); ctx.fill();
      ctx.fillStyle = mix(base, '#8a86b0', 0.35); ctx.beginPath(); ctx.roundRect(x + 10, y + 6, 120, 6, 3); ctx.fill(); // top lip
      if (t < 0.35) { ctx.fillStyle = '#3e3a5e'; ctx.beginPath(); ctx.moveTo(x + 136, y + 4); ctx.lineTo(x + 112, y + 4); ctx.lineTo(x + 136, y + 26); ctx.fill(); } // chipped corner
      if (t > 0.7) { ctx.fillStyle = mix(base, '#2e2a48', 0.4); ctx.beginPath(); ctx.ellipse(x + 40 + t * 50, y + 50, 14, 6, 0, 0, 7); ctx.fill(); }      // worn dip
    }
    // moss tufts in the joints
    for (let i = 0; i < 22; i++) {
      const y = 300 + (1 + (r() * 8 | 0)) * 90, x = r() * W, sz = 0.6 + r() * 0.9;
      ctx.fillStyle = '#3a5e4a'; ctx.beginPath(); ctx.ellipse(x, y + 2, 20 * sz, 5 * sz, 0, 0, 7); ctx.fill();
      ctx.fillStyle = '#5a8458'; ctx.beginPath(); ctx.ellipse(x - 6 * sz, y, 9 * sz, 4 * sz, -0.2, 0, 7); ctx.fill(); ctx.beginPath(); ctx.ellipse(x + 7 * sz, y + 1, 6 * sz, 3 * sz, 0.3, 0, 7); ctx.fill();
    }
    // cracks
    ctx.strokeStyle = '#34304e'; ctx.lineWidth = 3; ctx.lineCap = 'round';
    for (let i = 0; i < 9; i++) { let x = r() * W, y = 340 + r() * 700; ctx.beginPath(); ctx.moveTo(x, y); for (let k = 0; k < 4; k++) { x += (r() - 0.5) * 60; y += r() * 30; ctx.lineTo(x, y); } ctx.stroke(); }
    // rune circle on the floor (faint)
    ctx.save(); ctx.translate(960, 700); ctx.scale(1, 0.45); ctx.strokeStyle = 'rgba(140,240,220,0.3)'; ctx.lineWidth = 8;
    ctx.beginPath(); ctx.arc(0, 0, 420, 0, 7); ctx.stroke(); ctx.lineWidth = 4; ctx.beginPath(); ctx.arc(0, 0, 360, 0, 7); ctx.stroke();
    for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; ctx.beginPath(); ctx.moveTo(Math.cos(a) * 365, Math.sin(a) * 365); ctx.lineTo(Math.cos(a) * 415, Math.sin(a) * 415); ctx.stroke(); }
    ctx.restore();
    // back wall
    ctx.fillStyle = '#2c2440'; ctx.fillRect(0, 0, W, 320);
    for (let y = 0; y < 300; y += 48) for (let x = ((y / 48) % 2) * 60 - 60; x < W; x += 120) { ctx.fillStyle = r() < 0.5 ? '#342b4c' : '#30284a'; ctx.fillRect(x + 3, y + 3, 114, 42); }
    ctx.fillStyle = '#231c36'; ctx.fillRect(0, 290, W, 40);
    ctx.fillStyle = '#3e3458'; ctx.fillRect(0, 286, W, 8);
    // arches on the wall
    for (const ax of [260, 1660]) {
      const arch = (k) => { ctx.beginPath(); ctx.moveTo(ax - 110 + k, 300); ctx.lineTo(ax - 110 + k, 120); ctx.arc(ax, 120, 110 - k, Math.PI, 0); ctx.lineTo(ax + 110 - k, 300); };
      ctx.fillStyle = '#4a4066'; arch(-14); ctx.fill(); ctx.fillStyle = '#3a3256'; arch(-6); ctx.fill();
      const ag = ctx.createLinearGradient(0, 20, 0, 300); ag.addColorStop(0, '#0e0a1a'); ag.addColorStop(1, '#1e1830'); ctx.fillStyle = ag; arch(0); ctx.fill();
      ctx.fillStyle = 'rgba(255,190,110,0.08)'; ctx.fillRect(ax - 110, 250, 220, 50); // stairs going down, faintly lit
      for (let k = 0; k < 4; k++) { ctx.fillStyle = mix('#2a2240', '#4a3e62', k / 4); ctx.fillRect(ax - 96 + k * 8, 228 + k * 18, 192 - k * 16, 14); }
    }
    // big gate (next room), glowing rune
    ctx.fillStyle = '#3e3458'; ctx.beginPath(); ctx.moveTo(800, 312); ctx.lineTo(800, 120); ctx.arc(960, 120, 160, Math.PI, 0); ctx.lineTo(1120, 312); ctx.fill();
    ctx.fillStyle = '#16301f'; ctx.beginPath(); ctx.moveTo(830, 312); ctx.lineTo(830, 128); ctx.arc(960, 128, 130, Math.PI, 0); ctx.lineTo(1090, 312); ctx.fill();
    const gg = ctx.createRadialGradient(960, 200, 10, 960, 200, 170); gg.addColorStop(0, 'rgba(120,255,200,0.55)'); gg.addColorStop(1, 'rgba(120,255,200,0)'); ctx.fillStyle = gg; ctx.fillRect(780, 0, 360, 320);
    ctx.strokeStyle = '#9affd8'; ctx.lineWidth = 8; ctx.beginPath(); ctx.arc(960, 190, 44, 0, 7); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(960, 140); ctx.lineTo(960, 240); ctx.moveTo(918, 190); ctx.lineTo(1002, 190); ctx.stroke();
    ctx.fillStyle = '#2a2240'; for (let x = 846; x < 1080; x += 36) ctx.fillRect(x, 120, 10, 192);
    // banners with an invented emblem
    for (const bx of [520, 1400]) {
      ctx.fillStyle = '#7a2a4a'; ctx.beginPath(); ctx.moveTo(bx - 50, 30); ctx.lineTo(bx + 50, 30); ctx.lineTo(bx + 50, 230); ctx.lineTo(bx, 200); ctx.lineTo(bx - 50, 230); ctx.fill();
      ctx.fillStyle = '#5c1e3a'; ctx.fillRect(bx + 20, 30, 30, 190);
      ctx.fillStyle = '#e8b85a'; ctx.beginPath(); ctx.arc(bx, 110, 26, 0, 7); ctx.fill(); ctx.fillStyle = '#7a2a4a'; ctx.beginPath(); ctx.arc(bx + 10, 104, 22, 0, 7); ctx.fill();
      ctx.fillStyle = '#4a3a2a'; ctx.fillRect(bx - 60, 22, 120, 12);
    }
    ctx.fillStyle = 'rgba(40,46,110,0.2)'; ctx.fillRect(0, 0, W, 320); // air: the far wall sits back, cooler
    // torches with flames + warm glow
    for (const tx of [690, 1230]) {
      const g = ctx.createRadialGradient(tx, 150, 10, tx, 150, 240); g.addColorStop(0, 'rgba(255,190,90,0.55)'); g.addColorStop(0.4, 'rgba(255,150,70,0.2)'); g.addColorStop(1, 'rgba(255,150,70,0)'); ctx.fillStyle = g; ctx.fillRect(tx - 260, 0, 520, 420);
      cel(ctx, rrP(tx - 14, 170, 28, 60, 6), '#6a4a3a', '#4a3028', L, LW);
      cel(ctx, blobP([[tx, 80], [tx + 26, 140], [tx + 20, 170], [tx - 20, 170], [tx - 26, 140]]), '#ffb84a', '#ff7a2a', L, LW, 0, -6, 8);
      fillP(ctx, blobP([[tx, 120], [tx + 12, 150], [tx, 165], [tx - 12, 150]]), '#fff0a0');
    }
    // ---------- light on the world: cool falloff to the edges, warm pools under the torches, green spill from the gate ----------
    ctx.save();
    ctx.globalCompositeOperation = 'lighter';
    for (const tx of [690, 1230]) { const g = ctx.createRadialGradient(tx, 380, 10, tx, 380, 360); g.addColorStop(0, 'rgba(120,70,20,0.35)'); g.addColorStop(1, 'rgba(120,70,20,0)'); ctx.fillStyle = g; ctx.save(); ctx.translate(tx, 380); ctx.scale(1, 0.55); ctx.translate(-tx, -380); ctx.fillRect(tx - 380, 0, 760, 800); ctx.restore(); }
    { const g = ctx.createRadialGradient(960, 340, 10, 960, 340, 300); g.addColorStop(0, 'rgba(40,140,90,0.35)'); g.addColorStop(1, 'rgba(40,140,90,0)'); ctx.fillStyle = g; ctx.save(); ctx.translate(960, 340); ctx.scale(1, 0.45); ctx.translate(-960, -340); ctx.fillRect(600, -100, 720, 900); ctx.restore(); }
    { const g = ctx.createRadialGradient(960, 760, 20, 960, 760, 430); g.addColorStop(0, 'rgba(150,110,60,0.55)'); g.addColorStop(0.5, 'rgba(110,80,40,0.25)'); g.addColorStop(1, 'rgba(110,80,40,0)'); ctx.fillStyle = g; ctx.save(); ctx.translate(960, 760); ctx.scale(1, 0.6); ctx.translate(-960, -760); ctx.fillRect(400, 0, 1120, 1600); ctx.restore(); }
    ctx.restore();
    // cool vignette (multiply)
    ctx.save(); ctx.globalCompositeOperation = 'multiply';
    { const g = ctx.createRadialGradient(960, 680, 260, 960, 640, 1150); g.addColorStop(0, 'rgba(255,255,255,1)'); g.addColorStop(1, 'rgba(84,92,165,1)'); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H); }
    ctx.restore();
    // light sources stay bright (drawn again over the falloff)
    for (const tx of [690, 1230]) {
      cel(ctx, blobP([[tx, 80], [tx + 26, 140], [tx + 20, 170], [tx - 20, 170], [tx - 26, 140]]), '#ffb84a', '#ff7a2a', L, LW, 0, -6, 8);
      fillP(ctx, blobP([[tx, 120], [tx + 12, 150], [tx, 165], [tx - 12, 150]]), '#fff0a0');
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createRadialGradient(tx, 140, 5, tx, 140, 90); g.addColorStop(0, 'rgba(255,170,80,0.35)'); g.addColorStop(1, 'rgba(255,170,80,0)'); ctx.fillStyle = g; ctx.fillRect(tx - 90, 50, 180, 180); ctx.restore();
    }
    ctx.save(); ctx.strokeStyle = '#9affd8'; ctx.lineWidth = 8; ctx.beginPath(); ctx.arc(960, 190, 44, 0, 7); ctx.stroke(); ctx.restore();
    // rim-light helper: draws a group on its own layer with a light edge just inside the outline (light from top-left)
    function rimLayer(fn, col, dx = 6, dy = 10, inset = 6, alpha = 0.9) {
      const A = document.createElement('canvas'); A.width = W; A.height = H; fn(A.getContext('2d'));
      const Rc = document.createElement('canvas'); Rc.width = W; Rc.height = H; const rx = Rc.getContext('2d');
      rx.drawImage(A, 0, 0); rx.globalCompositeOperation = 'source-in'; rx.fillStyle = col; rx.fillRect(0, 0, W, H);
      rx.globalCompositeOperation = 'destination-out'; rx.drawImage(A, dx, dy);
      rx.globalCompositeOperation = 'destination-in'; for (const [a, b] of [[inset, 0], [-inset, 0], [0, inset], [0, -inset]]) rx.drawImage(A, a, b);
      ctx.drawImage(A, 0, 0); ctx.save(); ctx.globalAlpha = alpha; ctx.drawImage(Rc, 0, 0); ctx.restore();
    }
    const mainCtx = ctx;
    // ---------- props on the floor (outlined like characters, they can be touched) ----------
    function pot(x, y, broken) {
      fillP(ctx, ellP(x + 8, y + 50, 52, 16), 'rgba(20,14,40,0.35)');
      if (broken) {
        cel(ctx, polyP([[x - 50, y + 50], [x - 30, y + 10], [x - 6, y + 30], [x + 10, y + 4], [x + 40, y + 46]]), '#c87a4a', '#94503a', L, LW);
        cel(ctx, polyP([[x + 50, y + 54], [x + 70, y + 36], [x + 84, y + 56]]), '#c87a4a', '#94503a', L, LW);
        return;
      }
      cel(ctx, blobP([[x, y - 60], [x + 30, y - 52], [x + 46, y - 10], [x + 34, y + 40], [x - 34, y + 40], [x - 46, y - 10], [x - 30, y - 52]]), '#d88a52', '#a85a3a', L, LW);
      cel(ctx, rrP(x - 24, y - 78, 48, 22, 6), '#d88a52', '#a85a3a', L, LW);
      strokeP(ctx, P(p => { p.moveTo(x - 40, y - 8); p.quadraticCurveTo(x, y + 6, x + 40, y - 8); }), '#7a3a2a', 4);
    }
    pot(330, 520); pot(420, 600); pot(1570, 900, true); pot(1640, 480);
    function coin(x, y, s = 1) { cel(ctx, ellP(x, y, 18 * s, 18 * s), '#ffd23a', '#e09a1a', L, 4); fillP(ctx, rrP(x - 3 * s, y - 9 * s, 6 * s, 18 * s, 3), '#fff2a0'); }
    coin(1500, 870); coin(1545, 925); coin(1480, 950, 0.9); coin(1610, 960, 0.8);
    // gem
    cel(ctx, polyP([[1690, 880], [1720, 905], [1690, 950], [1660, 905]]), '#5af0ff', '#2a9ad0', L, 4);
    // ---------- enemies ----------
    function goo(x, y, s, flip) {
      ctx.save(); ctx.translate(x, y); ctx.scale(s * (flip ? -1 : 1), s);
      const body = blobP([[0, -110], [60, -90], [100, -30], [115, 50], [70, 75], [0, 70], [-70, 75], [-112, 45], [-96, -30], [-60, -92]]);
      cel(ctx, body, '#b04ad0', '#7a2aa0', L, LW / s, 0, -18, -18);
      // horns
      cel(ctx, polyP([[-50, -86], [-80, -150], [-24, -100]]), '#f0e0c0', '#c0a888', L, LW / s);
      cel(ctx, polyP([[40, -94], [70, -158], [70, -80]]), '#f0e0c0', '#c0a888', L, LW / s);
      // eye + mouth
      cel(ctx, ellP(-6, -24, 34, 30), '#fff8e8', '#e0d0c8', L, LW / s, 0, -6, -6);
      fillP(ctx, ellP(-14, -20, 14, 16), L); fillP(ctx, ellP(-18, -26, 5, 5), '#fff');
      cel(ctx, P(p => { p.moveTo(-52, 22); p.quadraticCurveTo(0, 60, 56, 20); p.quadraticCurveTo(0, 34, -52, 22); }), '#4a1048', null, L, LW / s);
      for (const tx of [-30, -6, 20]) fillP(ctx, polyP([[tx, 26], [tx + 14, 28], [tx + 7, 42]]), '#fff');
      fillP(ctx, ellP(-50, -64, 18, 10, -0.6), 'rgba(255,255,255,0.45)');
      ctx.restore();
    }
    for (const [x, y, rx, ry] of [[1345, 712, 128, 28], [1525, 815, 92, 20], [575, 565, 74, 18]]) { fillP(ctx, ellP(x, y, rx, ry), 'rgba(16,12,40,0.5)'); fillP(ctx, ellP(x - 10, y - 3, rx * 0.6, ry * 0.55), 'rgba(16,12,40,0.25)'); }
    rimLayer(c => { ctx = c; goo(1330, 640, 1.0, false); goo(1520, 760, 0.75, true); ctx = mainCtx; }, '#ffd9a0', 6, 10, 6, 0.75);
    // masked imp archer, top-left
    function imp(x, y) {
      ctx.save(); ctx.translate(x, y);
      cel(ctx, polyP([[-60, -10], [-120, -60], [-90, 0], [-120, 20], [-60, 20]]), '#5a2a3a', '#3e1a2a', L, LW); // wing
      cel(ctx, rrP(-26, 40, 18, 52, 8), '#8a2a3a', '#5e1a2a', L, LW); cel(ctx, rrP(8, 40, 18, 52, 8), '#8a2a3a', '#5e1a2a', L, LW);
      cel(ctx, blobP([[0, -40], [44, -20], [50, 30], [30, 56], [-30, 56], [-50, 30], [-44, -20]]), '#c23a4a', '#8a2a3a', L, LW);
      cel(ctx, blobP([[0, -110], [48, -88], [54, -40], [30, -14], [-30, -14], [-54, -40], [-48, -88]]), '#efe6d2', '#c4b8a0', L, LW); // bone mask
      fillP(ctx, ellP(-20, -60, 11, 14), L); fillP(ctx, ellP(20, -60, 11, 14), L); fillP(ctx, ellP(-20, -60, 4, 5), '#ff9a3a'); fillP(ctx, ellP(20, -60, 4, 5), '#ff9a3a');
      strokeP(ctx, P(p => { p.moveTo(-14, -30); p.lineTo(14, -30); }), L, 4);
      cel(ctx, polyP([[-30, -100], [-56, -150], [-10, -108]]), '#efe6d2', '#c4b8a0', L, LW);
      cel(ctx, polyP([[30, -100], [56, -150], [10, -108]]), '#efe6d2', '#c4b8a0', L, LW);
      // bow aimed right-down
      strokeP(ctx, P(p => { p.arc(70, 10, 70, -1.2, 1.2); }), L, 14); strokeP(ctx, P(p => { p.arc(70, 10, 70, -1.2, 1.2); }), '#a8743a', 7);
      strokeP(ctx, P(p => { p.moveTo(70 + Math.cos(-1.2) * 70, 10 + Math.sin(-1.2) * 70); p.lineTo(70 + Math.cos(1.2) * 70, 10 + Math.sin(1.2) * 70); }), '#f0e6d0', 3);
      cel(ctx, ellP(40, 10, 16, 14), '#c23a4a', '#8a2a3a', L, LW);
      ctx.restore();
    }
    rimLayer(c => { ctx = c; imp(560, 470); ctx = mainCtx; }, '#ffd9a0', 6, 10, 6, 0.75);
    // enemy shots: bright, round, outlined
    for (const [x, y, s] of [[700, 540, 1], [770, 585, 0.8], [830, 622, 0.65]]) {
      const g = ctx.createRadialGradient(x, y, 4, x, y, 50 * s); g.addColorStop(0, 'rgba(255,120,60,0.6)'); g.addColorStop(1, 'rgba(255,120,60,0)'); ctx.fillStyle = g; ctx.fillRect(x - 60, y - 60, 120, 120);
      cel(ctx, ellP(x, y, 22 * s, 22 * s), '#ffb03a', '#ff5a2a', L, 4); fillP(ctx, ellP(x - 5 * s, y - 6 * s, 7 * s, 7 * s), '#fff4c0');
    }
    // ---------- hero ----------
    const hx = 960, hy = 820;
    fillP(ctx, ellP(hx + 18, hy + 2, 120, 30), 'rgba(16,12,40,0.5)'); fillP(ctx, ellP(hx + 4, hy, 70, 16), 'rgba(16,12,40,0.35)');
    // slash smear (behind the blade)
    ctx.save(); ctx.translate(hx + 40, hy - 150);
    fillP(ctx, P(p => { p.arc(0, 0, 250, -1.35, 0.55); p.arc(30, -10, 190, 0.5, -1.3, true); p.closePath(); }), 'rgba(255,250,220,0.95)');
    fillP(ctx, P(p => { p.arc(0, 0, 250, -0.9, 0.55); p.arc(16, -4, 220, 0.52, -0.88, true); p.closePath(); }), '#ffe07a');
    ctx.restore();
    rimLayer(c => { ctx = c;
    // cape
    cel(ctx, blobP([[hx - 60, hy - 200], [hx + 50, hy - 200], [hx + 80, hy - 60], [hx + 30, hy - 30], [hx - 20, hy - 50], [hx - 90, hy - 40], [hx - 100, hy - 120]]), '#d2384a', '#9a2238', L, LW);
    // legs + boots
    cel(ctx, rrP(hx - 46, hy - 80, 36, 70, 14), '#3a3a5e', '#2a2a46', L, LW); cel(ctx, rrP(hx + 8, hy - 80, 36, 70, 14), '#3a3a5e', '#2a2a46', L, LW);
    cel(ctx, rrP(hx - 56, hy - 30, 52, 32, 14), '#7a4a32', '#5a3424', L, LW); cel(ctx, rrP(hx + 4, hy - 30, 52, 32, 14), '#7a4a32', '#5a3424', L, LW);
    // body
    cel(ctx, blobP([[hx - 50, hy - 170], [hx + 50, hy - 170], [hx + 62, hy - 90], [hx + 40, hy - 64], [hx - 40, hy - 64], [hx - 62, hy - 90]]), '#2ab0a0', '#1a7a7a', L, LW);
    cel(ctx, rrP(hx - 58, hy - 104, 116, 20, 8), '#6a3a2a', '#4a2a1e', L, LW); cel(ctx, rrP(hx - 12, hy - 108, 24, 28, 5), '#ffd23a', '#e09a1a', L, 4);
    // back arm
    cel(ctx, rrP(hx - 86, hy - 160, 34, 74, 16), '#2ab0a0', '#1a7a7a', L, LW); cel(ctx, ellP(hx - 70, hy - 84, 20, 20), '#ffd0a8', '#e8a080', L, LW);
    // head + hood
    cel(ctx, blobP([[hx, hy - 330], [hx + 84, hy - 300], [hx + 100, hy - 220], [hx + 70, hy - 160], [hx - 70, hy - 160], [hx - 100, hy - 220], [hx - 84, hy - 300]]), '#2ab0a0', '#1a7a7a', L, LW);
    cel(ctx, polyP([[hx - 70, hy - 300], [hx - 120, hy - 370], [hx - 34, hy - 324]]), '#2ab0a0', '#1a7a7a', L, LW);
    cel(ctx, polyP([[hx + 70, hy - 300], [hx + 118, hy - 372], [hx + 34, hy - 324]]), '#2ab0a0', '#1a7a7a', L, LW);
    cel(ctx, ellP(hx + 4, hy - 228, 66, 58), '#ffd0a8', '#e8a080', L, LW, 0, -10, -10);
    fillP(ctx, P(p => { p.moveTo(hx - 64, hy - 250); p.quadraticCurveTo(hx - 20, hy - 300, hx + 30, hy - 286); p.quadraticCurveTo(hx + 66, hy - 272, hx + 70, hy - 240); p.quadraticCurveTo(hx + 20, hy - 272, hx - 64, hy - 250); }), '#3a2a2a');
    // face
    fillP(ctx, ellP(hx - 18, hy - 222, 11, 16), L); fillP(ctx, ellP(hx + 32, hy - 222, 11, 16), L);
    fillP(ctx, ellP(hx - 21, hy - 228, 4, 5), '#fff'); fillP(ctx, ellP(hx + 29, hy - 228, 4, 5), '#fff');
    strokeP(ctx, P(p => { p.moveTo(hx - 34, hy - 252); p.lineTo(hx - 4, hy - 244); p.moveTo(hx + 48, hy - 252); p.lineTo(hx + 18, hy - 244); }), L, 6);
    strokeP(ctx, P(p => { p.moveTo(hx - 4, hy - 192); p.quadraticCurveTo(hx + 8, hy - 184, hx + 20, hy - 194); }), L, 5);
    fillP(ctx, ellP(hx - 40, hy - 200, 12, 7), 'rgba(255,120,120,0.5)'); fillP(ctx, ellP(hx + 52, hy - 200, 12, 7), 'rgba(255,120,120,0.5)');
    // scarf
    cel(ctx, rrP(hx - 56, hy - 182, 112, 26, 12), '#ffd23a', '#e09a1a', L, LW);
    // front arm + sword swung up-right
    ctx.save(); ctx.translate(hx + 84, hy - 118); ctx.rotate(0.95);
    cel(ctx, rrP(-14, -150, 28, 150, 8), '#e8eef8', '#a8b4cc', L, LW);
    cel(ctx, polyP([[-14, -150], [0, -186], [14, -150]]), '#e8eef8', '#a8b4cc', L, LW);
    fillP(ctx, rrP(-4, -140, 6, 120, 3), '#ffffff');
    cel(ctx, rrP(-38, -6, 76, 16, 6), '#ffd23a', '#e09a1a', L, LW);
    cel(ctx, rrP(-9, 8, 18, 40, 6), '#6a3a2a', '#4a2a1e', L, LW);
    ctx.restore();
    cel(ctx, rrP(hx + 40, hy - 166, 34, 64, 16), '#2ab0a0', '#1a7a7a', L, LW);
    cel(ctx, ellP(hx + 74, hy - 120, 22, 22), '#ffd0a8', '#e8a080', L, LW);
    ctx = mainCtx; }, '#fff0c8', 7, 11, 6, 0.95);
    // dash dust at the hero's feet
    for (const [x, y, rr] of [[hx - 90, hy - 6, 22], [hx - 120, hy - 14, 15], [hx - 146, hy - 4, 10], [hx + 80, hy - 4, 14]]) { fillP(ctx, ellP(x, y, rr, rr * 0.8), 'rgba(200,190,230,0.5)'); fillP(ctx, ellP(x - rr * 0.3, y - rr * 0.3, rr * 0.5, rr * 0.4), 'rgba(240,235,255,0.6)'); }
    // impact lines on the big goo
    for (let i = 0; i < 7; i++) { const a = -2.6 + i * 0.32, r0 = 150, r1 = 200 + (i % 2) * 30; strokeP(ctx, P(p => { p.moveTo(1300 + Math.cos(a) * r0, 560 + Math.sin(a) * r0 * 0.9); p.lineTo(1300 + Math.cos(a) * r1, 560 + Math.sin(a) * r1 * 0.9); }), '#fff6c0', 6); }
    // hit sparks on the big goo
    for (const [x, y, s] of [[1250, 560, 1], [1290, 520, 0.6]]) { cel(ctx, polyP(star(x, y, 46 * s, 16 * s, 4, 0.3)), '#fff6c0', null, L, 4); }
    htext(ctx, '24', 1290, 470, { size: 64, weight: 900, fill: '#fff2a0', stroke: L, lw: 10, align: 'center' });
    // foreground pillars (closest plane: dark, cool, a faint warm rim facing the room)
    for (const [x, wd, side] of [[-40, 150, 1], [1830, 150, -1]]) {
      ctx.fillStyle = '#140f22'; ctx.fillRect(x, 0, wd, H);
      ctx.fillStyle = '#1e1830'; for (let y = 20; y < H; y += 96) ctx.fillRect(x, y, wd, 6);
      ctx.fillStyle = 'rgba(255,170,90,0.28)'; ctx.fillRect(side > 0 ? x + wd - 8 : x, 0, 8, H);
      ctx.fillStyle = '#0c0816'; for (let y = 60; y < H; y += 96) ctx.fillRect(x + (side > 0 ? 30 : 60), y, 50, 4);
    }
    // hanging chain on the left, out of focus (no outline, dark)
    // rubble leaning in from the bottom corners
    for (const [x, y, rr] of [[150, 1090, 70], [230, 1100, 46], [1770, 1092, 80], [1680, 1105, 44]]) { fillP(ctx, blobP([[x - rr, y], [x - rr * 0.7, y - rr * 0.7], [x, y - rr], [x + rr * 0.8, y - rr * 0.5], [x + rr, y]]), '#140f22'); }
    // embers
    for (let i = 0; i < 40; i++) { fillP(ctx, ellP(200 + r() * 1500, r() * 1000, 3 + r() * 3, 3 + r() * 3), rgba('#ffcf6a', 0.4 + r() * 0.5)); }
    // ---------- HUD ----------
    cel(ctx, rrP(40, 36, 470, 64, 20), '#2a2240', null, L, LW); fillP(ctx, rrP(50, 42, 450, 6, 3), 'rgba(255,255,255,0.10)');
    cel(ctx, rrP(56, 50, 330, 36, 14), '#ff4a5a', null, null, 0); fillP(ctx, rrP(56, 50, 330, 12, 8), '#ff9aa0');
    strokeP(ctx, rrP(56, 50, 438, 36, 14), L, 4);
    htext(ctx, '64 / 80', 275, 79, { size: 28, weight: 900, fill: '#fff', stroke: L, lw: 7, align: 'center' });
    coin(70, 140, 0.9); htext(ctx, '312', 100, 152, { size: 36, weight: 900, fill: '#fff', stroke: L, lw: 8 });
    cel(ctx, polyP([[230, 120], [252, 140], [230, 166], [208, 140]]), '#5af0ff', '#2a9ad0', L, 4); htext(ctx, '7', 266, 154, { size: 36, weight: 900, fill: '#fff', stroke: L, lw: 8 });
    // upgrades held (round icons)
    const boons = [['#ffb03a', 'flame'], ['#5af0ff', 'bolt'], ['#9aff6a', 'leaf']];
    boons.forEach(([c], i) => { cel(ctx, ellP(70 + i * 62, 214, 26, 26), c, mix(c, '#000', 0.3), L, 4); fillP(ctx, polyP(star(70 + i * 62, 214, 14, 6, 4)), '#fff'); });
    // top-right: floor and rooms
    cel(ctx, rrP(1500, 36, 380, 64, 20), '#2a2240', null, L, LW); fillP(ctx, rrP(1510, 42, 360, 6, 3), 'rgba(255,255,255,0.10)');
    htext(ctx, 'DEPTH 2  ·  ROOM 5', 1690, 80, { size: 30, weight: 900, fill: '#fff', stroke: L, lw: 6, align: 'center' });
    for (let i = 0; i < 7; i++) { const x = 1560 + i * 44; cel(ctx, rrP(x, 120, 30, 30, 8), i < 4 ? '#6a5a90' : i === 4 ? '#ffd23a' : '#2a2240', null, L, 4); }
    // abilities bottom centre
    const ab = [['DASH', '#5af0ff', 1], ['SPECIAL', '#ff7a3a', 0.4], ['CAST', '#c07aff', 1]];
    ab.forEach(([n, c, cd], i) => {
      const x = 780 + i * 180, y = 960;
      cel(ctx, ellP(x, y, 54, 54), '#2a2240', null, L, LW);
      cel(ctx, ellP(x, y, 40, 40), c, null, L, 4);
      ctx.save(); ctx.translate(x, y); ctx.lineWidth = 8; ctx.strokeStyle = '#fff'; ctx.lineCap = 'round'; ctx.lineJoin = 'round'; ctx.beginPath();
      if (i === 0) { ctx.moveTo(-18, -16); ctx.lineTo(-2, 0); ctx.lineTo(-18, 16); ctx.moveTo(2, -16); ctx.lineTo(18, 0); ctx.lineTo(2, 16); ctx.stroke(); }
      else if (i === 1) { ctx.restore(); fillP(ctx, polyP(star(x, y, 24, 10)), '#fff'); ctx.save(); }
      else { ctx.arc(0, 0, 16, 0.3, 5.2); ctx.stroke(); }
      ctx.restore();
      if (cd < 1) fillP(ctx, P(p => { p.moveTo(x, y); p.arc(x, y, 40, -Math.PI / 2, -Math.PI / 2 + (1 - cd) * Math.PI * 2); p.closePath(); }), 'rgba(20,14,40,0.65)');
      htext(ctx, n, x, y + 86, { size: 22, weight: 900, fill: '#fff', stroke: L, lw: 6, align: 'center' });
    });
  }
};
