// 27 Co-op party game — papercraft: layered cut paper, soft drop shadows, slightly uneven cut edges, paper texture.
GENRES['27'] = { posterize: 6,
  draw(ctx) {
    const r = RNG(2727);
    // ---------- paper helpers ----------
    function jit(pts, amt = 1.6, step = 26) { const out = []; for (let i = 0; i < pts.length; i++) { const a = pts[i], b = pts[(i + 1) % pts.length]; const n = Math.max(1, Math.round(Math.hypot(b[0] - a[0], b[1] - a[1]) / step)); for (let k = 0; k < n; k++) { const t = k / n; out.push([a[0] + (b[0] - a[0]) * t + (r() - 0.5) * amt * 2, a[1] + (b[1] - a[1]) * t + (r() - 0.5) * amt * 2]); } } return polyP(out); }
    const box = (x, y, w, h) => jit([[x, y], [x + w, y], [x + w, y + h], [x, y + h]]);
    const circ = (x, y, rx, ry = rx, n = 0) => { const k = n || Math.max(16, Math.round(rx / 2.2)); const pts = []; for (let i = 0; i < k; i++) { const a = i / k * Math.PI * 2; pts.push([x + Math.cos(a) * rx * (1 + (r() - 0.5) * 0.03), y + Math.sin(a) * ry * (1 + (r() - 0.5) * 0.03)]); } return polyP(pts); };
    function paper(path, col, d = 1, edge = true) {
      ctx.save(); ctx.shadowColor = 'rgba(60,30,20,0.28)'; ctx.shadowBlur = 10 * d; ctx.shadowOffsetX = 2 * d; ctx.shadowOffsetY = 5 * d; ctx.fillStyle = col; ctx.fill(path); ctx.restore();
      if (edge) { ctx.save(); ctx.clip(path); ctx.strokeStyle = 'rgba(255,255,255,0.35)'; ctx.lineWidth = 4; ctx.translate(1.5, 1.5); ctx.stroke(path); ctx.restore(); }
    }
    const DK = '#3a2a2e';
    // ---------- table background (kraft paper) ----------
    ctx.fillStyle = '#c99e6e'; ctx.fillRect(0, 0, W, H);
    for (let i = 0; i < 260; i++) { ctx.strokeStyle = r() < 0.5 ? 'rgba(120,80,40,0.12)' : 'rgba(255,230,190,0.12)'; ctx.lineWidth = 1 + r() * 2; const x = r() * W, y = r() * H, a = r() * 6.28, l = 10 + r() * 40; ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + Math.cos(a) * l, y + Math.sin(a) * l); ctx.stroke(); }
    // ---------- the room (one sheet raised off the table) ----------
    const RX = 150, RY = 190, RW = 1620, RH = 860;
    paper(box(RX - 20, RY - 20, RW + 40, RH + 40), '#7a5a4a', 2.4);
    // floor checker
    ctx.save(); ctx.beginPath(); ctx.rect(RX, RY, RW, RH); ctx.clip();
    ctx.fillStyle = '#f4e6cc'; ctx.fillRect(RX, RY, RW, RH);
    for (let y = RY; y < RY + RH; y += 90) for (let x = RX; x < RX + RW; x += 90) if (((x - RX) / 90 + (y - RY) / 90) % 2 === 0) { ctx.fillStyle = '#e6cfa8'; ctx.fill(box(x + 2, y + 2, 86, 86)); }
    ctx.restore();
    // back wall strip with wallpaper stripes
    paper(box(RX, RY, RW, 110), '#8ec6b8', 1);
    ctx.save(); ctx.beginPath(); ctx.rect(RX, RY, RW, 110); ctx.clip(); for (let x = RX; x < RX + RW; x += 60) { ctx.fillStyle = 'rgba(255,255,255,0.28)'; ctx.fillRect(x, RY, 24, 110); } ctx.restore();
    // a little cool window (evening sky) and hanging pans on the back wall
    paper(box(1236, 196, 220, 96), '#f7f2ea', 1); paper(box(1248, 204, 196, 84), '#8ab8e8', 0.4, false); paper(box(1248, 248, 196, 40), '#a8cdf0', 0.2, false);
    paper(circ(1300, 236, 18, 12), '#ffffff', 0.3, false); paper(circ(1320, 230, 14, 10), '#ffffff', 0.3, false); paper(box(1342, 204, 8, 84), '#f7f2ea', 0.2, false);
    for (const [x, rr, c] of [[420, 30, '#5a5a6a'], [490, 24, '#c87a4a'], [610, 34, '#5a5a6a']]) { paper(box(x - 3, 196, 6, 30), '#8a6a50', 0.2, false); paper(circ(x, 226 + rr, rr, rr * 0.9), c, 0.9); paper(circ(x - rr * 0.3, 222 + rr, rr * 0.35, rr * 0.25), 'rgba(255,255,255,0.35)', 0.1, false); }
    // ---------- counters (raised paper blocks) ----------
    const counterTop = '#f7f2ea', counterSide = '#d06a4e';
    function counter(x, y, w, h) { paper(box(x, y + 18, w, h), counterSide, 1.4, false); paper(box(x, y, w, h), counterTop, 1.2); }
    counter(RX + 30, RY + 100, RW - 60, 120);          // back counter
    counter(RX + 20, RY + 240, 130, 560);              // left counter
    counter(RX + RW - 150, RY + 240, 130, 560);        // right counter
    counter(780, 600, 380, 150);                       // island
    // ---------- stations on the back counter ----------
    // flour bin
    paper(box(250, 300, 120, 100), '#e8e0d0', 1.2); paper(box(262, 312, 96, 30), '#ffffff', 0.6); htext(ctx, 'FLOUR', 310, 384, { size: 22, weight: 800, fill: '#8a6a50', align: 'center' });
    // mixing bowl
    paper(circ(520, 350, 70, 50), '#6aa8e0', 1.4); paper(circ(520, 342, 54, 34), '#fff6e4', 0.6, false);
    paper(box(540, 290, 12, 70), '#c8a070', 0.8);
    // sink
    paper(box(680, 300, 170, 100), '#b8c8d8', 1.1); paper(box(696, 314, 138, 72), '#7ab0d8', 0.4, false); paper(circ(820, 304, 12), '#8a9aaa', 0.6);
    for (const [x, y] of [[730, 340], [770, 360], [800, 334]]) paper(circ(x, y, 10), 'rgba(255,255,255,0.8)', 0.3, false);
    // OVEN (on fire!)
    paper(box(930, 280, 200, 160), '#5a5a6a', 1.6); paper(box(950, 320, 160, 100), '#2e2e3a', 0.6); paper(box(964, 334, 132, 72), '#e8602e', 0.3, false); paper(box(980, 360, 100, 40), '#ffb03a', 0.2, false); paper(box(950, 290, 160, 20), '#8a8a9a', 0.5);
    for (const x of [970, 1010, 1050]) paper(circ(x, 300, 7), '#e0c040', 0.3, false);
    // frosting station: piping bags + cream bowls
    paper(circ(1250, 350, 50, 36), '#ffb6c8', 1.2); paper(circ(1250, 344, 36, 24), '#ffffff', 0.5, false);
    paper(circ(1370, 350, 46, 34), '#f2d06a', 1.2); paper(circ(1370, 344, 32, 22), '#fff4cc', 0.5, false);
    paper(polyP([[1440, 300], [1500, 330], [1450, 390]]), '#a8d878', 1);
    // plates stack
    for (let k = 0; k < 4; k++) paper(circ(1580, 360 - k * 8, 52, 34), '#ffffff', 0.8);
    // ---------- left counter: strawberries crate + egg basket ----------
    paper(box(190, 480, 100, 110), '#b07a4a', 1.2);
    for (const [x, y] of [[214, 506], [252, 504], [232, 540], [270, 548], [212, 566]]) { paper(polyP([[x - 14, y - 6], [x + 14, y - 6], [x, y + 18]]), '#e8404a', 0.6, false); paper(polyP([[x - 10, y - 8], [x, y - 14], [x + 10, y - 8], [x, y - 2]]), '#4caa4a', 0.3, false); }
    paper(circ(240, 700, 60, 44), '#d8a868', 1.2); for (const [x, y] of [[218, 690], [246, 682], [262, 706], [232, 712]]) paper(circ(x, y, 14, 18), '#fff6e6', 0.5, false);
    // ---------- right counter: SERVE hatch with arrows ----------
    paper(box(1640, 520, 110, 220), '#3e7a6a', 1.4);
    for (let k = 0; k < 3; k++) paper(polyP([[1670, 560 + k * 56], [1720, 580 + k * 56], [1670, 600 + k * 56]]), '#f2d06a', 0.5, false);
    ctx.save(); ctx.translate(1700, 780); ctx.rotate(-Math.PI / 2 * 0); paper(box(-60, -4, 120, 40), '#f7f2ea', 0.6); htext(ctx, 'SERVE', 0, 26, { size: 26, weight: 900, fill: '#3e7a6a', align: 'center' }); ctx.restore();
    // ---------- island: cutting board with strawberries ----------
    paper(box(820, 620, 170, 110), '#e8c08a', 1); paper(box(1020, 625, 110, 100), '#ffffff', 0.8);
    for (const [x, y] of [[860, 650], [900, 680], [950, 660]]) { paper(polyP([[x - 14, y - 6], [x + 14, y - 6], [x, y + 18]]), '#e8404a', 0.5, false); }
    for (const [x, y] of [[1050, 660], [1090, 690], [1060, 700]]) paper(circ(x, y, 12, 8), '#e8404a', 0.3, false);
    // a finished cake on the island waiting
    // ---------- conveyor along the bottom wall (raw dough coming in) ----------
    paper(box(420, 960, 1080, 70), '#4a4a58', 1.4);
    for (let x = 440; x < 1490; x += 60) paper(box(x, 970, 30, 50), '#5e5e70', 0.2, false);
    for (const x of [520, 760, 1000, 1250]) { paper(circ(x, 994, 36, 26), '#f4e2c0', 1); paper(circ(x - 10, 986, 12, 7), 'rgba(255,255,255,0.6)', 0.1, false); }
    for (const x of [640, 880, 1130, 1380]) paper(polyP([[x - 12, 980], [x + 12, 995], [x - 12, 1010]]), '#f2d06a', 0.3, false);
    // left counter, lower part: rolling pin + butter
    paper(box(184, 830, 110, 130), '#e8c08a', 1); ctx.save(); ctx.translate(240, 880); ctx.rotate(-0.5); paper(box(-60, -10, 120, 22), '#c88a50', 0.8); paper(box(-80, -5, 22, 12), '#a06a3a', 0.5); paper(box(58, -5, 22, 12), '#a06a3a', 0.5); ctx.restore();
    paper(box(200, 920, 50, 30), '#ffe48a', 0.6);
    // right counter, lower part: dirty plates
    for (let k = 0; k < 3; k++) paper(circ(1700, 900 - k * 8, 48, 30), '#e8e8f0', 0.8);
    paper(circ(1688, 878, 14, 8), '#b04a7a', 0.2, false);
    // spilled milk puddle
    paper(blobP([[1200, 860], [1290, 840], [1360, 870], [1330, 910], [1240, 920], [1180, 900]]), 'rgba(235,245,255,0.9)', 0.3, false);
    paper(box(1340, 800, 40, 60), '#ffffff', 0.8); paper(box(1340, 790, 40, 14), '#4a8ae0', 0.4);
    // ---------- floor mess ----------
    paper(circ(560, 860, 70, 34), 'rgba(255,255,255,0.85)', 0.4, false); paper(circ(610, 840, 44, 26), 'rgba(255,255,255,0.8)', 0.4, false); paper(circ(500, 880, 34, 18), 'rgba(255,255,255,0.8)', 0.4, false);
    paper(polyP([[1240, 900], [1262, 900], [1251, 924]]), '#e8404a', 0.6, false);
    paper(circ(420, 600, 16, 20), '#fff6e6', 0.5, false); paper(circ(412, 610, 20, 9), '#ffd23a', 0.2, false);

    // ---------- FIRE on the oven ----------
    function flame(x, y, s, col, d) { paper(P(p => { p.moveTo(x - 60 * s, y); p.bezierCurveTo(x - 70 * s, y - 60 * s, x - 30 * s, y - 70 * s, x - 34 * s, y - 120 * s); p.bezierCurveTo(x - 10 * s, y - 90 * s, x, y - 100 * s, x + 4 * s, y - 150 * s); p.bezierCurveTo(x + 30 * s, y - 100 * s, x + 40 * s, y - 90 * s, x + 44 * s, y - 120 * s); p.bezierCurveTo(x + 70 * s, y - 70 * s, x + 70 * s, y - 30 * s, x + 60 * s, y); p.closePath(); }), col, d); }
    for (const [x, y, rr] of [[1000, 160, 40], [1060, 130, 52], [1130, 110, 44], [1180, 140, 34]]) paper(circ(x, y, rr), '#8a8a96', 1.4);
    flame(1030, 330, 1.25, '#e8402e', 1.6); flame(1030, 330, 0.95, '#ff8a2a', 1.0); flame(1030, 330, 0.6, '#ffd23a', 0.6);
    // alarm badge
    paper(circ(1170, 250, 34), '#ffd23a', 1.4); htext(ctx, '!', 1170, 266, { size: 46, weight: 900, fill: '#e8402e', align: 'center' });
    { ctx.save(); ctx.globalCompositeOperation = 'screen'; const fg = ctx.createRadialGradient(1030, 280, 30, 1030, 300, 460); fg.addColorStop(0, 'rgba(255,170,70,0.55)'); fg.addColorStop(0.45, 'rgba(255,140,60,0.18)'); fg.addColorStop(1, 'rgba(255,140,60,0)'); ctx.fillStyle = fg; ctx.fillRect(570, 0, 920, 760); ctx.restore(); }
    for (const [x, y, a, c] of [[960, 170, -0.4, '#ffd23a'], [1110, 190, 0.5, '#ff8a2a'], [930, 230, -0.9, '#ff8a2a'], [1100, 130, 0.2, '#ffd23a'], [1150, 200, 0.9, '#e8402e']]) { ctx.save(); ctx.translate(x, y); ctx.rotate(a); paper(polyP([[0, -12], [7, 6], [-7, 6]]), c, 0.5, false); ctx.restore(); }

    // ---------- the four players (paper beans with chef hats) ----------
    function player(x, y, col, opt = {}) {
      const s = opt.s || 1, lean = opt.lean || 0;
      paper(circ(x, y + 64 * s, 54 * s, 16 * s), 'rgba(60,30,20,0.18)', 0.2, false);
      ctx.save(); ctx.translate(x, y); ctx.rotate(lean);
      // feet
      for (const [fx, fy] of opt.feet || [[-22, 58], [22, 58]]) paper(circ(fx * s, fy * s, 16 * s, 11 * s), mix(col, '#000000', 0.35), 0.6);
      // body
      paper(circ(0, 0, 52 * s, 62 * s), col, 1.4);
      ctx.save(); ctx.rotate(-0.6); paper(circ(-6 * s, -48 * s, 22 * s, 9 * s), mix(col, '#ffffff', 0.35), 0, false); ctx.restore(); // sheen (key light top-left)
      paper(circ(0, 22 * s, 34 * s, 30 * s), mix(col, '#ffffff', 0.55), 0.4, false); // apron
      paper(box(-10 * s, 14 * s, 20 * s, 14 * s), mix(col, '#ffffff', 0.3), 0.2, false); // apron pocket
      // face
      for (const ex of [-16, 16]) { paper(circ(ex * s, -18 * s, 6 * s, 8 * s), DK, 0.2, false); paper(circ((ex - 2) * s, -21 * s, 2.2 * s, 2.6 * s), '#ffffff', 0, false); }
      if (opt.mouth === 'o') paper(circ(0, 2 * s, 8 * s, 9 * s), DK, 0.2, false);
      else { ctx.strokeStyle = DK; ctx.lineWidth = 4 * s; ctx.lineCap = 'round'; ctx.beginPath(); ctx.arc(0, -2 * s, 10 * s, 0.3, Math.PI - 0.3); ctx.stroke(); }
      paper(circ(-30 * s, -2 * s, 8 * s, 5 * s), 'rgba(255,120,120,0.55)', 0.1, false); paper(circ(30 * s, -2 * s, 8 * s, 5 * s), 'rgba(255,120,120,0.55)', 0.1, false);
      // chef hat
      paper(box(-30 * s, -68 * s, 60 * s, 18 * s), '#ffffff', 0.8);
      paper(P(p => { const q = [[-36, -70], [-44, -96], [-24, -118], [0, -112], [22, -122], [44, -98], [34, -70]]; p.moveTo(q[0][0] * s, q[0][1] * s); for (const [a, b] of q.slice(1)) p.lineTo(a * s, b * s); p.closePath(); }), '#ffffff', 1);
      paper(polyP([[-6 * s, -74 * s], [0, -108 * s], [6 * s, -74 * s]]), '#ece6dc', 0.1, false); paper(polyP([[16 * s, -74 * s], [24 * s, -104 * s], [26 * s, -74 * s]]), '#ece6dc', 0.1, false);
      // arms
      for (const [ax, ay] of opt.arms || [[-56, 6], [56, 6]]) paper(circ(ax * s, ay * s, 14 * s, 12 * s), col, 0.7);
      if (opt.hold) opt.hold(s);
      ctx.restore();
      // player ring tag
      const tagY = y - 150 * s;
      paper(P(p => { p.roundRect(x - 34, tagY - 26, 68, 44, 12); p.moveTo(x - 10, tagY + 16); p.lineTo(x, tagY + 30); p.lineTo(x + 10, tagY + 16); }), col, 0.8);
      htext(ctx, opt.tag, x, tagY + 8, { size: 28, weight: 900, fill: '#ffffff', align: 'center' });
    }
    // P1 red: carrying a finished strawberry cake to SERVE
    player(1500, 640, '#e8504a', { tag: 'P1', lean: 0.12, arms: [[34, -6], [62, -14]], feet: [[-30, 56], [26, 62]], hold: s => { paper(circ(60 * s, -34 * s, 56 * s, 22 * s), '#ffffff', 0.8); paper(box(22 * s, -86 * s, 78 * s, 46 * s), '#ffe0e8', 1); paper(box(22 * s, -96 * s, 78 * s, 14 * s), '#ffffff', 0.5); for (const k of [0, 1, 2]) paper(polyP([[(30 + k * 24) * s, -98 * s], [(46 + k * 24) * s, -98 * s], [(38 + k * 24) * s, -84 * s]]), '#e8404a', 0.3, false); } });
    // P2 blue: running to the oven with an extinguisher
    player(1180, 470, '#4a8ae0', { tag: 'P2', lean: -0.2, mouth: 'o', arms: [[-50, 0], [-30, -30]], feet: [[-36, 48], [30, 64]], hold: s => { paper(box(-90 * s, -70 * s, 34 * s, 70 * s), '#e8402e', 1); paper(box(-84 * s, -84 * s, 22 * s, 16 * s), '#3a3a44', 0.5); for (const [dx, dy, rr] of [[-120, -110, 18], [-150, -140, 24], [-176, -170, 16]]) paper(circ(dx * s, dy * s, rr * s), '#ffffff', 0.6); } });
    // P3 yellow: chopping at the island
    player(960, 830, '#f2c43a', { tag: 'P3', arms: [[-44, -24], [44, -30]], hold: s => { paper(box(30 * s, -70 * s, 12 * s, 44 * s), '#b8c0cc', 0.8); paper(box(28 * s, -30 * s, 16 * s, 20 * s), '#7a4a2a', 0.5); } });
    // P4 green: tripping with a flour sack (flour cloud)
    player(470, 760, '#5ab85a', { tag: 'P4', lean: 0.55, mouth: 'o', arms: [[-60, -20], [50, -40]], feet: [[-10, 60], [40, 40]], hold: s => { ctx.save(); ctx.rotate(-0.8); paper(box(-20 * s, -150 * s, 80 * s, 90 * s), '#efe4cc', 1.2); htext(ctx, 'FLOUR', 20 * s, -98 * s, { size: 18 * s, weight: 900, fill: '#8a6a50', align: 'center' }); ctx.restore(); } });
    // motion streaks (paper strips)
    for (const [x, y, w2] of [[1240, 420, 90], [1260, 470, 70], [1250, 520, 60], [1380, 610, 70], [1390, 660, 50]]) paper(box(x, y, w2, 10), 'rgba(255,255,255,0.8)', 0.3, false);
    { const fr = RNG(271); for (let i = 0; i < 16; i++) { const a = fr() * 6.28, d = 40 + fr() * 120, fx = 470 + Math.cos(a) * d * 1.3, fy = 690 + Math.sin(a) * d * 0.6, fs = 4 + fr() * 7; if (Math.hypot(fx - 475, fy - 740) < 80) continue; paper(circ(fx, fy, fs), 'rgba(255,255,255,0.9)', 0.3, false); } }

    // ---------- HUD: order tickets ----------
    function icon(kind, x, y, s = 1) {
      ctx.save(); ctx.translate(x, y); ctx.scale(s, s);
      if (kind === 'cake') { paper(box(-34, -16, 68, 40), '#ffd0dc', 0.6); paper(box(-34, -26, 68, 14), '#ffffff', 0.4); paper(polyP([[-8, -40], [8, -40], [0, -24]]), '#e8404a', 0.3, false); }
      if (kind === 'cupcake') { paper(polyP([[-24, 0], [24, 0], [16, 30], [-16, 30]]), '#6aa8e0', 0.6); paper(circ(0, -6, 28, 20), '#fff4cc', 0.5); paper(circ(0, -26, 8), '#e8404a', 0.3, false); }
      if (kind === 'pie') { paper(circ(0, 6, 36, 22), '#d8a050', 0.6); paper(circ(0, 2, 28, 15), '#b04a7a', 0.3, false); for (const k of [-14, 0, 14]) paper(box(k - 3, -10, 6, 24), '#e8c07a', 0.2, false); }
      if (kind === 'straw') { paper(polyP([[-12, -6], [12, -6], [0, 16]]), '#e8404a', 0.3, false); paper(polyP([[-8, -8], [0, -14], [8, -8], [0, -3]]), '#4caa4a', 0.2, false); }
      if (kind === 'egg') paper(circ(0, 0, 11, 14), '#fff6e6', 0.3, false);
      if (kind === 'flour') { paper(box(-11, -12, 22, 26), '#efe4cc', 0.3, false); }
      if (kind === 'cream') { paper(circ(0, 2, 12, 10), '#ffb6c8', 0.3, false); }
      if (kind === 'berry') paper(circ(0, 0, 10), '#7a5ac8', 0.3, false);
      ctx.restore();
    }
    const tickets = [['cake', ['flour', 'egg', 'straw'], 0.22, -0.04], ['cupcake', ['flour', 'cream'], 0.55, 0.03], ['pie', ['flour', 'berry'], 0.8, -0.02], ['cake', ['flour', 'egg', 'cream'], 0.95, 0.04]];
    tickets.forEach(([dish, ings, t, rot], i) => {
      const x = 30 + i * 196, y = 18;
      ctx.save(); ctx.translate(x + 90, y + 74); ctx.rotate(rot + (i === 0 ? -0.04 : 0));
      paper(box(-90, -70, 180, 150), '#fffaf0', 1.4);
      paper(box(-40, -84, 80, 24), 'rgba(140,200,190,0.8)', 0.3, false); // washi tape
      icon(dish, 0, -24, 1.05);
      ings.forEach((g, k) => { const ix = (k - (ings.length - 1) / 2) * 44; paper(box(ix - 18, 18, 36, 36), '#f0e6d4', 0.3, false); icon(g, ix, 36, 0.95); });
      const barC = t < 0.3 ? '#e8402e' : t < 0.6 ? '#f2c43a' : '#5ab85a';
      paper(box(-80, 62, 160, 10), '#e6d8c0', 0.2, false); paper(box(-80, 62, 160 * t, 10), barC, 0.2, false);
      ctx.restore();
    });
    // timer (paper clock) + coins
    paper(circ(1560, 98, 74), '#fffaf0', 1.6); paper(circ(1560, 98, 60), '#f2c43a', 0.6, false);
    ctx.save(); ctx.fillStyle = '#e8902a'; ctx.beginPath(); ctx.moveTo(1560, 98); ctx.arc(1560, 98, 60, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * 0.62); ctx.closePath(); ctx.fill(); ctx.restore();
    paper(circ(1560, 98, 40), '#fffaf0', 0.4, false);
    htext(ctx, '1:48', 1560, 110, { size: 32, weight: 900, fill: DK, align: 'center' });
    paper(box(1660, 46, 230, 104), '#fffaf0', 1.6);
    paper(circ(1706, 98, 32), '#f2b43a', 0.8); paper(circ(1706, 98, 20), '#ffd86a', 0.3, false); htext(ctx, '¢', 1706, 110, { size: 30, weight: 900, fill: '#b07a20', align: 'center' });
    htext(ctx, '248', 1872, 116, { size: 54, weight: 900, fill: DK, align: 'right' });
    // paper fibres over everything (light texture)
    for (let i = 0; i < 420; i++) { ctx.strokeStyle = r() < 0.5 ? 'rgba(90,60,30,0.07)' : 'rgba(255,255,255,0.12)'; ctx.lineWidth = 1 + r() * 1.5; const x = r() * W, y = r() * H, a = r() * 6.28, l = 6 + r() * 26; ctx.beginPath(); ctx.moveTo(x, y); ctx.quadraticCurveTo(x + Math.cos(a + 0.6) * l * 0.5, y + Math.sin(a + 0.6) * l * 0.5, x + Math.cos(a) * l, y + Math.sin(a) * l); ctx.stroke(); }
    // floating coin pop from the serve hatch
    paper(box(1580, 450, 110, 50), '#fffaf0', 1); htext(ctx, '+36', 1635, 486, { size: 32, weight: 900, fill: '#3e7a6a', align: 'center' });
    // foreground: a dark paper herb pot reaching in from the bottom-right corner (nearest layer, out of frame)
    { ctx.save(); const lv = (x, y, a, l, w2, c) => { ctx.save(); ctx.translate(x, y); ctx.rotate(a); paper(P(q => { q.moveTo(0, 0); q.quadraticCurveTo(l * 0.5, -w2, l, 0); q.quadraticCurveTo(l * 0.5, w2, 0, 0); }), c, 3); ctx.strokeStyle = 'rgba(255,255,255,0.18)'; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(6, 0); ctx.lineTo(l * 0.9, 0); ctx.stroke(); ctx.restore(); };
      [[1930, 1100, -2.2, 260, 56, '#2f5a3a'], [1930, 1080, -2.7, 230, 50, '#3a6a44'], [1900, 1120, -1.8, 220, 48, '#284e32'], [1940, 1040, -3.0, 200, 44, '#2f5a3a'], [1880, 1120, -2.45, 190, 42, '#3a6a44']].forEach(a => lv(...a));
      paper(box(1830, 1010, 140, 100), '#8a4a34', 3); paper(box(1822, 1000, 156, 24), '#a45a40', 2); ctx.restore(); }
    // light paper texture over everything: one small grain tile, repeated (cheap for PNG size)
    { const T2 = 160, gc = document.createElement('canvas'); gc.width = T2; gc.height = T2; const gx = gc.getContext('2d'); const gr = RNG(2777);
      // soft mottling (smooth, so it stays cheap) + sparse fibres and specks; neutral grey elsewhere = no change under 'overlay'
      const lo = document.createElement('canvas'); lo.width = 8; lo.height = 8; const lx = lo.getContext('2d'); const id = lx.createImageData(8, 8);
      for (let k = 0; k < 64; k++) { const v = 128 + (gr() - 0.5) * 60; id.data[k * 4] = id.data[k * 4 + 1] = id.data[k * 4 + 2] = v; id.data[k * 4 + 3] = 255; } lx.putImageData(id, 0, 0);
      gx.imageSmoothingEnabled = true; gx.drawImage(lo, -10, -10, T2 + 20, T2 + 20);
      for (let k = 0; k < 34; k++) { gx.strokeStyle = gr() < 0.5 ? 'rgba(70,50,30,0.55)' : 'rgba(255,255,255,0.7)'; gx.lineWidth = 1.2; const x = gr() * T2, y = gr() * T2, a = gr() * 6.28, l = 8 + gr() * 22; gx.beginPath(); gx.moveTo(x, y); gx.quadraticCurveTo(x + Math.cos(a + 0.5) * l * 0.5, y + Math.sin(a + 0.5) * l * 0.5, x + Math.cos(a) * l, y + Math.sin(a) * l); gx.stroke(); }
      for (let k = 0; k < 60; k++) { gx.fillStyle = gr() < 0.5 ? 'rgba(80,60,40,0.6)' : 'rgba(255,255,255,0.7)'; gx.fillRect(Math.floor(gr() * T2), Math.floor(gr() * T2), 2, 2); }
      ctx.save(); ctx.globalAlpha = 0.3; ctx.globalCompositeOperation = 'overlay'; ctx.fillStyle = ctx.createPattern(gc, 'repeat'); ctx.fillRect(0, 0, W, H); ctx.restore(); }
  }
};
