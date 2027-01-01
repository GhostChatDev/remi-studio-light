// 09 Puzzle-platformer — painterly / watercolor: soft washes, colour bleeding, paper grain; play layer and characters get harder edges + thin ink line.
GENRES['09'] = { posterize: 10,
  draw(ctx) {
    const r = RNG(99);
    const INK = '#4a3a30';
    const C = { paper: '#f3ead6', sky: '#a9c6d4', mist: '#c9d6d2', hill: '#8fb0b4', sage: '#93ad7e', moss: '#6e8f5c', ochre: '#c9a066', rose: '#d99a8c', teal: '#3f6f74', earth: '#9a7452', cream: '#fff6e4' };
    // a watercolour wash: several jittered, blurred, translucent fills + darker pooled edge
    function wash(pts, col, { a = 0.22, j = 10, n = 4, blur = 3, edge = 0.22 } = {}) {
      for (let k = 0; k < n; k++) {
        const q = pts.map(([x, y]) => [x + (r() - 0.5) * j, y + (r() - 0.5) * j]);
        ctx.save(); ctx.filter = `blur(${blur}px)`; ctx.globalAlpha = a; ctx.fillStyle = col; ctx.fill(blobP(q)); ctx.restore();
        if (k === 0 && edge) { ctx.save(); ctx.filter = 'blur(1px)'; ctx.globalAlpha = edge; ctx.strokeStyle = mix(col, '#3a2a40', 0.35); ctx.lineWidth = 3; ctx.stroke(blobP(q)); ctx.restore(); }
      }
    }
    const ring = (cx, cy, rx, ry, n = 14, jit = 0.15) => { const p = []; for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2, k = 1 + (r() - 0.5) * jit; p.push([cx + Math.cos(a) * rx * k, cy + Math.sin(a) * ry * k]); } return p; };
    // paper
    ctx.fillStyle = C.paper; ctx.fillRect(0, 0, W, H);
    // sky washes (bleeding toward warm at the horizon)
    ctx.save(); ctx.filter = 'blur(30px)';
    vgradFill(ctx, -50, -50, W + 100, 700, [rgba(C.sky, 0.85), rgba(C.mist, 0.6), rgba(C.rose, 0.35)]);
    ctx.restore();
    for (let i = 0; i < 6; i++) wash(ring(200 + i * 320, 140 + r() * 80, 180, 50, 12, 0.4), '#ffffff', { a: 0.25, j: 30, blur: 10, edge: 0 });
    // warm sun glow, top-left (the key light)
    ctx.save(); const sun = ctx.createRadialGradient(330, 60, 20, 330, 60, 900); sun.addColorStop(0, 'rgba(255,236,190,0.95)'); sun.addColorStop(0.4, 'rgba(255,226,180,0.35)'); sun.addColorStop(1, 'rgba(255,226,180,0)'); ctx.fillStyle = sun; ctx.fillRect(0, 0, W, H); ctx.restore();
    // farthest hills (cool, pale, low contrast)
    wash([[-60, 520], [260, 440], [560, 480], [900, 410], [1240, 460], [1560, 400], [1990, 450], [1990, 700], [-60, 700]], '#b4c8d4', { a: 0.28, j: 14, blur: 5, edge: 0.1 });
    // far hills
    wash([[-60, 560], [200, 470], [480, 510], [760, 440], [1100, 500], [1400, 430], [1700, 480], [1990, 450], [1990, 700], [-60, 700]], C.hill, { a: 0.3, j: 16, blur: 4 });
    // windmill on the far hill: soft, pale, thin ink
    const wx = 770, wy = 470;
    ctx.save(); ctx.globalAlpha = 0.45;
    wash([[wx - 24, wy + 10], [wx - 14, wy - 80], [wx + 14, wy - 80], [wx + 24, wy + 10]], C.cream, { a: 0.6, j: 2, n: 2, blur: 0.5, edge: 0.4 });
    wash([[wx - 20, wy - 78], [wx, wy - 104], [wx + 20, wy - 78]], C.rose, { a: 0.6, j: 2, n: 2, blur: 0.5, edge: 0.4 });
    fillP(ctx, rrP(wx - 5, wy - 30, 10, 16, 4), rgba(INK, 0.5));
    for (let i = 0; i < 4; i++) {
      const a = i * Math.PI / 2 + 0.5, cx = wx, cy = wy - 84, ca = Math.cos(a), sa = Math.sin(a), nx = -sa, ny = ca;
      const q = [[cx + ca * 10 + nx * 2, cy + sa * 10 + ny * 2], [cx + ca * 78 + nx * 2, cy + sa * 78 + ny * 2], [cx + ca * 78 + nx * 14, cy + sa * 78 + ny * 14], [cx + ca * 18 + nx * 12, cy + sa * 18 + ny * 12]];
      ctx.fillStyle = rgba('#e8e4d8', 0.6); ctx.fill(polyP(q)); ctx.strokeStyle = rgba(INK, 0.45); ctx.lineWidth = 1.5; ctx.stroke(polyP(q));
      ctx.beginPath(); ctx.moveTo(cx, cy); ctx.lineTo(cx + ca * 80, cy + sa * 80); ctx.lineWidth = 2; ctx.stroke();
    }
    fillP(ctx, ellP(wx, wy - 84, 4, 4), rgba(INK, 0.6));
    ctx.restore();
    // birds far away
    ctx.save(); ctx.strokeStyle = rgba(INK, 0.4); ctx.lineWidth = 2;
    for (const [bx, by, s] of [[980, 250, 1], [1020, 230, 0.8], [1060, 262, 0.7]]) { ctx.beginPath(); ctx.moveTo(bx - 10 * s, by); ctx.quadraticCurveTo(bx - 4 * s, by - 6 * s, bx, by); ctx.quadraticCurveTo(bx + 4 * s, by - 6 * s, bx + 10 * s, by); ctx.stroke(); }
    ctx.restore();
    // mid: rounded tree line with a few readable trunks
    for (let i = 0; i < 14; i++) {
      const x = i * 150 - 40 + r() * 40, y = 580 + r() * 40, rx = 100 + r() * 40, ry = 80 + r() * 40;
      if (i % 2) { ctx.save(); ctx.globalAlpha = 0.35; fillP(ctx, rrP(x - 6, y + 20, 12, 120, 4), '#7a6a5a'); ctx.restore(); }
      wash(ring(x, y, rx, ry, 12, 0.3), i % 3 ? C.sage : C.moss, { a: 0.2, j: 18, blur: 4 });
      wash(ring(x - rx * 0.3, y - ry * 0.35, rx * 0.45, ry * 0.4, 10, 0.3), '#d8e2a8', { a: 0.18, j: 8, n: 2, blur: 4, edge: 0 }); // sun-lit side
    }
    wash([[-60, 620], [1990, 610], [1990, 780], [-60, 780]], C.sage, { a: 0.3, j: 20, blur: 6 });
    // near trees: inked trunks, warm lit left side, leafy crowns partly out of frame
    for (const [x, s] of [[250, 1], [1665, 0.95]]) {
      const tr = [[x - 46 * s, 790], [x - 30 * s, 520], [x - 26 * s, 200], [x + 26 * s, 200], [x + 34 * s, 520], [x + 56 * s, 790]];
      wash(tr, '#8a6a52', { a: 0.5, j: 4, n: 3, blur: 1.5, edge: 0.4 });
      wash([[x - 40 * s, 780], [x - 26 * s, 210], [x - 6 * s, 210], [x - 10 * s, 780]], '#d8b088', { a: 0.35, j: 4, n: 2, blur: 3, edge: 0 }); // lit side
      wash([[x + 14 * s, 780], [x + 16 * s, 210], [x + 26 * s, 210], [x + 52 * s, 780]], '#5a4a5a', { a: 0.3, j: 4, n: 2, blur: 3, edge: 0 }); // cool shade side
      ctx.save(); ctx.strokeStyle = rgba(INK, 0.35); ctx.lineWidth = 2; for (let k = 0; k < 9; k++) { const yy = 260 + k * 58 + r() * 20, xx = x + (r() - 0.5) * 30 * s; ctx.beginPath(); ctx.moveTo(xx, yy); ctx.quadraticCurveTo(xx + 4, yy + 20, xx - 2, yy + 40); ctx.stroke(); } ctx.restore();
      // roots
      for (const d of [-1, 1]) wash([[x + d * 30 * s, 760], [x + d * 90 * s, 806], [x + d * 40 * s, 800]], '#7a5a44', { a: 0.4, j: 3, n: 2, blur: 1, edge: 0.3 });
      // crown: layered washes, dark under, lit top-left
      for (let k = 0; k < 7; k++) wash(ring(x + (r() - 0.5) * 300 * s, 120 + (r() - 0.5) * 160, 150 * s, 110, 12, 0.35), k % 2 ? C.moss : '#5f8456', { a: 0.22, j: 22, blur: 4 });
      for (let k = 0; k < 4; k++) wash(ring(x - 80 * s + (r() - 0.5) * 140, 70 + r() * 80, 70, 50, 10, 0.4), '#c8d890', { a: 0.22, j: 12, n: 2, blur: 4, edge: 0 });
      for (let k = 0; k < 30; k++) { const a = r() * 6.28, d = r() * 200; ctx.save(); ctx.globalAlpha = 0.35; fillP(ctx, ellP(x + Math.cos(a) * d * 1.2 * s, 140 + Math.sin(a) * d * 0.6, 12, 7, a), k % 2 ? '#4f7048' : '#a8c07a'); ctx.restore(); }
    }
    // light shafts from top-left
    ctx.save(); ctx.globalAlpha = 0.2; ctx.filter = 'blur(16px)'; ctx.fillStyle = '#fff4d0';
    for (const x of [380, 760, 1120]) { ctx.beginPath(); ctx.moveTo(x, -20); ctx.lineTo(x + 120, -20); ctx.lineTo(x + 520, 900); ctx.lineTo(x + 340, 900); ctx.fill(); }
    ctx.restore();
    // dust motes in the light
    for (let i = 0; i < 40; i++) { const t = r(), x = 450 + t * 600 + r() * 260, y = 120 + t * 640; ctx.save(); ctx.globalAlpha = 0.5 + r() * 0.4; fillP(ctx, ellP(x, y, 2 + r() * 2, 2 + r() * 2), '#fff8e0'); ctx.restore(); }
    // ---------- play layer: harder edges, ink line ----------
    const inked = (path, col, shade, lw = 3) => { cel(ctx, path, col, shade, null, 0, 0, -10, -10); ctx.save(); ctx.globalAlpha = 0.85; strokeP(ctx, path, INK, lw); ctx.restore(); };
    function grainLines(x, y, w, h, col, n, vertical) { ctx.save(); ctx.strokeStyle = col; ctx.lineWidth = 1.5; ctx.beginPath(); ctx.rect(x, y, w, h); ctx.clip(); for (let i = 0; i < n; i++) { ctx.beginPath(); if (vertical) { const xx = x + (i + 0.5) * w / n + (r() - 0.5) * 3; ctx.moveTo(xx, y); ctx.bezierCurveTo(xx + 3, y + h * 0.3, xx - 3, y + h * 0.6, xx + 1, y + h); } else { const yy = y + (i + 0.5) * h / n + (r() - 0.5) * 3; ctx.moveTo(x, yy); ctx.bezierCurveTo(x + w * 0.3, yy + 3, x + w * 0.6, yy - 3, x + w, yy + 1); } ctx.stroke(); } ctx.restore(); }
    function ground(x0, x1, y) {
      const top = []; for (let x = x0; x <= x1; x += 40) top.push([x, y + Math.sin(x * 0.05) * 3]);
      const path = polyP([...top, [x1, 1100], [x0, 1100]]);
      inked(path, C.earth, mix(C.earth, '#4a3040', 0.3));
      ctx.save(); ctx.clip(path);
      // strata bands and a cool shadow deepening downward
      for (let k = 0; k < 4; k++) { const yy = y + 70 + k * 70 + r() * 20; wash([[x0 - 20, yy], [x1 + 20, yy - 8], [x1 + 20, yy + 18], [x0 - 20, yy + 26]], k % 2 ? '#b08a60' : '#7a5a48', { a: 0.22, j: 10, n: 2, blur: 3, edge: 0 }); }
      const sg = ctx.createLinearGradient(0, y, 0, 1080); sg.addColorStop(0, 'rgba(70,60,110,0)'); sg.addColorStop(1, 'rgba(60,50,100,0.45)'); ctx.fillStyle = sg; ctx.fillRect(x0, y, x1 - x0, 1100 - y);
      // shadow under the grass lip
      ctx.save(); ctx.filter = 'blur(6px)'; ctx.fillStyle = 'rgba(60,40,60,0.35)'; ctx.fillRect(x0, y + 12, x1 - x0, 22); ctx.restore();
      // roots hanging into the soil
      ctx.strokeStyle = rgba('#5a3e30', 0.6); ctx.lineCap = 'round';
      for (let k = 0; k < 7; k++) { const rx = x0 + 60 + r() * (x1 - x0 - 120); ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(rx, y + 16); ctx.bezierCurveTo(rx + 10, y + 50, rx - 14, y + 70, rx + 6, y + 100 + r() * 50); ctx.stroke(); ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(rx + 3, y + 50); ctx.quadraticCurveTo(rx + 20, y + 60, rx + 26, y + 80); ctx.stroke(); }
      ctx.restore();
      // painted stones in the soil, lit from the top-left
      for (let i = 0; i < 7; i++) { const sx = x0 + 40 + r() * (x1 - x0 - 80), sy = y + 90 + r() * 170; const st = ring(sx, sy, 26 + r() * 10, 16 + r() * 4, 8, 0.3); wash(st, '#8c96a0', { a: 0.4, j: 3, n: 2, blur: 1, edge: 0.4 }); wash(ring(sx - 7, sy - 5, 12, 6, 6, 0.3), '#c8d0d4', { a: 0.35, j: 2, n: 1, blur: 1, edge: 0 }); }
      // grass cap with a warm lit top
      const g = []; for (let x = x0; x <= x1; x += 20) g.push([x, y - 6 + Math.sin(x * 0.3) * 4]); for (let x = x1; x >= x0; x -= 40) g.push([x, y + 18]);
      inked(polyP(g), C.moss, mix(C.moss, '#2a4040', 0.3), 2.5);
      ctx.save(); ctx.strokeStyle = rgba('#d8e8a0', 0.8); ctx.lineWidth = 3; ctx.beginPath(); for (let x = x0 + 4; x <= x1 - 4; x += 20) { const yy = y - 3 + Math.sin(x * 0.3) * 4; x === x0 + 4 ? ctx.moveTo(x, yy) : ctx.lineTo(x, yy); } ctx.stroke(); ctx.restore();
      // tufts and tiny flowers
      for (let k = 0; k < (x1 - x0) / 34; k++) { const tx = x0 + 10 + r() * (x1 - x0 - 20), ty = y - 4 + Math.sin(tx * 0.3) * 4; ctx.save(); ctx.strokeStyle = r() < 0.5 ? '#4f7048' : '#86a868'; ctx.lineWidth = 2.5; ctx.lineCap = 'round'; ctx.beginPath(); for (const d of [-6, 0, 6]) { ctx.moveTo(tx, ty); ctx.quadraticCurveTo(tx + d * 0.5, ty - 10, tx + d, ty - 16 - r() * 6); } ctx.stroke(); ctx.restore(); if (r() < 0.25) fillP(ctx, ellP(tx + 6, ty - 18, 4, 4), r() < 0.5 ? '#fff6e4' : '#e8a0a0'); }
    }
    ground(-20, 1180, 820); ground(1260, 1940, 690);
    // step block between levels: stacked stones
    inked(rrP(1180, 760, 80, 340, 6), mix(C.earth, '#8c9aa4', 0.4), mix(C.earth, '#4a3040', 0.35));
    for (let k = 0; k < 5; k++) { const yy = 770 + k * 62; strokeP(ctx, P(p => { p.moveTo(1186, yy + 56); p.lineTo(1254, yy + 54); p.moveTo(1220 + (k % 2 ? -14 : 12), yy); p.lineTo(1220 + (k % 2 ? -14 : 12), yy + 54); }), rgba(INK, 0.5), 2); }
    fillP(ctx, ellP(1200, 772, 16, 6), rgba('#86a868', 0.8));
    // gate (wooden portcullis), raised because the plate is held
    fillP(ctx, ellP(1260, 694, 90, 8), 'rgba(60,40,60,0.25)');
    inked(rrP(1196, 380, 18, 310, 4), C.earth, null); inked(rrP(1292, 380, 18, 310, 4), C.earth, null);
    grainLines(1196, 380, 18, 310, rgba(INK, 0.3), 2, true); grainLines(1292, 380, 18, 310, rgba(INK, 0.3), 2, true);
    inked(rrP(1180, 360, 146, 30, 6), C.teal, mix(C.teal, '#1a2a3a', 0.4));
    fillP(ctx, rrP(1186, 364, 60, 6, 3), 'rgba(255,255,255,0.35)');
    for (let x = 1216; x < 1296; x += 22) { inked(rrP(x, 390, 12, 170, 3), C.ochre, mix(C.ochre, '#5a3a2a', 0.3), 2); grainLines(x, 392, 12, 166, rgba(INK, 0.25), 1, true); inked(polyP([[x, 560], [x + 6, 574], [x + 12, 560]]), C.ochre, null, 2); }
    inked(rrP(1210, 470, 90, 12, 3), C.ochre, null, 2);
    for (const x of [1205, 1301]) fillP(ctx, ellP(x, 375, 4, 4), INK);
    // pressure plate (held by the echo), glowing softly
    ctx.save(); const pgl = ctx.createRadialGradient(895, 812, 10, 895, 812, 140); pgl.addColorStop(0, 'rgba(150,210,240,0.5)'); pgl.addColorStop(1, 'rgba(150,210,240,0)'); ctx.fillStyle = pgl; ctx.fillRect(740, 680, 320, 260); ctx.restore();
    inked(rrP(820, 806, 150, 18, 6), C.teal, mix(C.teal, '#1a2a3a', 0.4));
    fillP(ctx, rrP(830, 808, 60, 4, 2), 'rgba(200,240,255,0.7)');
    // linked dots plate -> gate (shows the rule)
    for (let i = 0; i < 12; i++) { const t = i / 11, x = 970 + t * 240, y = 800 - Math.sin(t * Math.PI) * 160 - t * 230; ctx.save(); ctx.globalAlpha = 0.9; fillP(ctx, ellP(x, y, 9, 9), 'rgba(255,230,140,0.35)'); fillP(ctx, ellP(x, y, 5.5, 5.5), '#e8b84a'); ctx.restore(); }
    // pushable crate: planks, grain, nails, contact shadow
    fillP(ctx, ellP(570, 822, 80, 9), 'rgba(60,40,60,0.3)');
    inked(rrP(500, 700, 120, 120, 8), C.ochre, mix(C.ochre, '#5a3a2a', 0.35));
    grainLines(504, 704, 112, 112, rgba('#7a5030', 0.35), 6, false);
    strokeP(ctx, rrP(512, 712, 96, 96, 4), rgba(INK, 0.6), 2.5);
    strokeP(ctx, P(p => { p.moveTo(516, 716); p.lineTo(604, 804); p.moveTo(604, 716); p.lineTo(516, 804); }), INK, 3);
    for (const [nx, ny] of [[508, 708], [612, 708], [508, 812], [612, 812]]) fillP(ctx, ellP(nx, ny, 3, 3), INK);
    fillP(ctx, rrP(506, 704, 50, 5, 2), 'rgba(255,240,200,0.5)');
    // exit: round door in a stone arch, with a lantern
    for (let k = 0; k < 11; k++) { const a0 = Math.PI + k * Math.PI / 11 - 0.12, a1 = a0 + Math.PI / 11 + 0.24 - 0.12; const sp = P(p => { p.arc(1760, 600, 104, a0 - 0.04, a1 - 0.08); p.arc(1760, 600, 76, a1 - 0.08, a0 - 0.04, true); p.closePath(); }); inked(sp, k % 2 ? '#c8b8a8' : '#b8a898', '#8a7a78', 2); }
    inked(rrP(1656, 600, 26, 90, 3), '#b8a898', '#8a7a78', 2); inked(rrP(1838, 600, 26, 90, 3), '#c8b8a8', '#8a7a78', 2);
    inked(P(p => { p.moveTo(1690, 690); p.lineTo(1690, 600); p.arc(1760, 600, 70, Math.PI, 0); p.lineTo(1830, 690); p.closePath(); }), C.teal, mix(C.teal, '#1a2a3a', 0.4));
    grainLines(1692, 540, 136, 150, rgba('#1a2a3a', 0.35), 5, true);
    fillP(ctx, ellP(1810, 640, 7, 7), '#e8c35a');
    // ivy on the arch
    for (let k = 0; k < 9; k++) { const a = Math.PI * 1.05 + k * 0.12; fillP(ctx, ellP(1760 + Math.cos(a) * 92, 600 + Math.sin(a) * 92, 9, 6, a), k % 2 ? '#6e8f5c' : '#93ad7e'); }
    // lantern by the door: warm falloff
    ctx.save(); const lg = ctx.createRadialGradient(1885, 560, 6, 1885, 560, 190); lg.addColorStop(0, 'rgba(255,214,130,0.75)'); lg.addColorStop(0.4, 'rgba(255,200,120,0.25)'); lg.addColorStop(1, 'rgba(255,200,120,0)'); ctx.fillStyle = lg; ctx.fillRect(1690, 370, 230, 380); ctx.restore();
    strokeP(ctx, P(p => { p.moveTo(1864, 520); p.lineTo(1896, 520); p.lineTo(1896, 536); }), INK, 3);
    inked(rrP(1876, 540, 20, 30, 4), '#ffe6a0', '#f0c060', 2.5); fillP(ctx, rrP(1872, 536, 28, 6, 2), INK);
    // collectible: a paper star on the high ledge
    ctx.save(); const stg = ctx.createRadialGradient(1450, 560, 10, 1450, 560, 110); stg.addColorStop(0, 'rgba(255,236,160,0.7)'); stg.addColorStop(1, 'rgba(255,236,160,0)'); ctx.fillStyle = stg; ctx.fillRect(1330, 440, 240, 240); ctx.restore();
    inked(polyP(star(1450, 560, 34, 15)), '#f3d27a', '#e0a850', 2.5);
    for (let k = 0; k < 6; k++) { const a = k / 6 * 6.28 + 0.3; fillP(ctx, polyP(star(1450 + Math.cos(a) * 58, 560 + Math.sin(a) * 52, 6, 2, 4)), '#fff6d0'); }
    fillP(ctx, ellP(1456, 676, 30, 5), 'rgba(60,40,60,0.2)');
    // ---------- characters ----------
    function traveler(x, y, ghost) {
      if (!ghost) { fillP(ctx, ellP(x + 10, y + 2, 50, 9), 'rgba(60,40,70,0.3)'); fillP(ctx, ellP(x + 4, y + 1, 30, 5), 'rgba(50,30,60,0.35)'); }
      ctx.save(); if (ghost) ctx.globalAlpha = 0.55;
      const body = ghost ? '#8fc4e0' : '#e07a52', dark = ghost ? '#5a8ab0' : '#a84e3a', skin = ghost ? '#b8dcef' : '#f6dcc0', hair = ghost ? '#7ab0d0' : '#c86a3a';
      const ln = ghost ? '#3a6a90' : INK;
      const I = (p, c, sh) => { cel(ctx, p, c, sh, null, 0, 0, -7, -6); strokeP(ctx, p, ln, 2.5); };
      I(rrP(x - 18, y - 46, 14, 46, 6), ghost ? '#6a9ac0' : '#5a4a6a', null); I(rrP(x + 4, y - 46, 14, 46, 6), ghost ? '#6a9ac0' : '#5a4a6a', null);
      I(rrP(x - 22, y - 10, 20, 10, 4), ghost ? '#5a8ab0' : '#3a2a3a', null); I(rrP(x + 2, y - 10, 22, 10, 4), ghost ? '#5a8ab0' : '#3a2a3a', null);
      // cloak with folds
      const cloak = blobP([[x - 28, y - 120], [x + 28, y - 120], [x + 42, y - 38], [x + 14, y - 34], [x - 14, y - 38], [x - 42, y - 36]]);
      I(cloak, body, dark);
      ctx.save(); ctx.clip(cloak); ctx.strokeStyle = rgba(ghost ? '#3a6a90' : '#7a3428', 0.55); ctx.lineWidth = 2.5; for (const fx of [-14, 4, 20]) { ctx.beginPath(); ctx.moveTo(x + fx * 0.5, y - 100); ctx.quadraticCurveTo(x + fx, y - 70, x + fx * 1.3, y - 40); ctx.stroke(); } ctx.restore();
      // scarf
      I(rrP(x - 30, y - 124, 60, 16, 8), ghost ? '#b0e0f0' : '#e8c35a', ghost ? '#8ac0e0' : '#c89a3a');
      I(blobP([[x - 22, y - 112], [x - 40, y - 96], [x - 50, y - 70], [x - 36, y - 74], [x - 14, y - 106]]), ghost ? '#b0e0f0' : '#e8c35a', ghost ? '#8ac0e0' : '#c89a3a');
      // satchel with strap
      strokeP(ctx, P(p => { p.moveTo(x + 22, y - 116); p.lineTo(x - 30, y - 78); }), ghost ? '#5a8ab0' : '#7a5030', 4);
      I(rrP(x - 46, y - 90, 30, 30, 6), ghost ? '#a0d0ea' : C.ochre, ghost ? null : '#a87a40');
      // head + ears
      I(polyP([[x - 34, y - 160], [x - 30, y - 202], [x - 8, y - 172]]), hair, null);
      I(polyP([[x + 34, y - 160], [x + 30, y - 202], [x + 8, y - 172]]), hair, null);
      fillP(ctx, polyP([[x - 29, y - 170], [x - 28, y - 192], [x - 16, y - 174]]), ghost ? '#d8f0fa' : '#f6c0a8'); fillP(ctx, polyP([[x + 29, y - 170], [x + 28, y - 192], [x + 16, y - 174]]), ghost ? '#d8f0fa' : '#f6c0a8');
      I(ellP(x, y - 148, 36, 34), skin, mix(skin, '#c08070', 0.3));
      I(P(p => { p.moveTo(x - 36, y - 150); p.quadraticCurveTo(x - 30, y - 190, x, y - 184); p.quadraticCurveTo(x + 32, y - 190, x + 36, y - 150); p.quadraticCurveTo(x + 18, y - 160, x + 8, y - 170); p.quadraticCurveTo(x - 6, y - 158, x - 36, y - 150); }), hair, null);
      // face: looking right, toward the gate
      fillP(ctx, ellP(x + 8, y - 146, 4.5, 6.5), ln); fillP(ctx, ellP(x + 24, y - 146, 4.5, 6.5), ln);
      fillP(ctx, ellP(x + 9.5, y - 148.5, 1.6, 1.6), '#fff'); fillP(ctx, ellP(x + 25.5, y - 148.5, 1.6, 1.6), '#fff');
      strokeP(ctx, P(p => { p.moveTo(x + 10, y - 130); p.quadraticCurveTo(x + 16, y - 126, x + 22, y - 131); }), ln, 2);
      fillP(ctx, ellP(x - 4, y - 134, 7, 4), 'rgba(220,120,110,0.5)'); fillP(ctx, ellP(x + 30, y - 134, 5, 3), 'rgba(220,120,110,0.5)');
      ctx.restore();
      if (ghost) {
        ctx.save(); ctx.setLineDash([8, 8]); ctx.strokeStyle = '#5a8ab0'; ctx.lineWidth = 3; ctx.stroke(ellP(x, y - 100, 70, 120)); ctx.restore();
        for (let k = 0; k < 16; k++) { const a = r() * 6.28, d = 60 + r() * 30; ctx.save(); ctx.globalAlpha = 0.7; fillP(ctx, polyP(star(x + Math.cos(a) * d, y - 100 + Math.sin(a) * d * 1.6, 5, 2, 4)), '#d8f0ff'); ctx.restore(); }
      } else {
        // warm rim light from the sun (top-left)
        ctx.save(); ctx.strokeStyle = 'rgba(255,236,170,0.9)'; ctx.lineWidth = 3; ctx.lineCap = 'round';
        ctx.beginPath(); ctx.arc(x, y - 148, 33, Math.PI * 1.05, Math.PI * 1.45); ctx.stroke();
        ctx.beginPath(); ctx.moveTo(x - 31, y - 112); ctx.quadraticCurveTo(x - 38, y - 80, x - 40, y - 44); ctx.stroke();
        ctx.restore();
      }
    }
    traveler(895, 806, true);
    traveler(1060, 820, false);
    // drifting leaves
    for (const [lx, ly, a] of [[640, 420, 0.6], [1380, 300, -0.4], [980, 560, 1.2], [420, 600, -0.9]]) { fillP(ctx, ellP(lx, ly, 10, 5, a), '#c9a066'); strokeP(ctx, P(p => { p.moveTo(lx - Math.cos(a) * 9, ly - Math.sin(a) * 9); p.lineTo(lx + Math.cos(a) * 9, ly + Math.sin(a) * 9); }), rgba(INK, 0.5), 1.5); }
    // ---------- foreground ferns: darker, cooler, partly out of frame ----------
    function frond(bx, by, ang, len, dir) {
      ctx.save(); ctx.translate(bx, by); ctx.rotate(ang);
      ctx.strokeStyle = '#2a4038'; ctx.lineWidth = 7; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(0, 0); ctx.quadraticCurveTo(len * 0.5, -dir * len * 0.12, len, dir * len * 0.08); ctx.stroke();
      for (let k = 1; k < 22; k++) { const t = k / 22, px2 = len * t, py2 = -dir * len * 0.12 * 4 * t * (1 - t) + dir * len * 0.08 * t * t, l = (1 - t) * 80 + 16; for (const sd of [-1, 1]) { ctx.save(); ctx.translate(px2, py2); ctx.rotate(sd * 1.05); fillP(ctx, ellP(l * 0.5, 0, l * 0.55, 10), sd < 0 ? '#3a5c4e' : '#2a463c'); ctx.restore(); } }
      ctx.restore();
    }
    ctx.save(); ctx.filter = 'blur(2px)';
    for (let i = 0; i < 6; i++) frond(-30, 1130, -1.5 + i * 0.24, 380 - i * 14, i % 2 ? 1 : -1);
    for (let i = 0; i < 6; i++) frond(1950, 1130, -Math.PI + 1.5 - i * 0.24, 380 - i * 14, i % 2 ? 1 : -1);
    ctx.restore();
    // vignette (cool corners) keeps the eye on the middle
    ctx.save(); const vg = ctx.createRadialGradient(1000, 560, 500, 1000, 560, 1250); vg.addColorStop(0, 'rgba(60,60,110,0)'); vg.addColorStop(1, 'rgba(60,60,110,0.3)'); ctx.fillStyle = vg; ctx.fillRect(0, 0, W, H); ctx.restore();
    // ---------- paper grain over everything (fine, gentle) ----------
    overlayGrain(ctx, 9, 0.07, 'multiply', 480, 270);
    overlayGrain(ctx, 19, 0.05, 'overlay', 192, 108);
    // ---------- HUD (ink on paper, minimal, on a torn paper label) ----------
    const label = (x, y, w, h) => { const q = []; for (let i = 0; i <= 10; i++) q.push([x + i * w / 10, y + (r() - 0.5) * 6]); for (let i = 0; i <= 4; i++) q.push([x + w + (r() - 0.5) * 6, y + i * h / 4]); for (let i = 10; i >= 0; i--) q.push([x + i * w / 10, y + h + (r() - 0.5) * 6]); for (let i = 4; i >= 0; i--) q.push([x + (r() - 0.5) * 6, y + i * h / 4]); ctx.save(); ctx.shadowColor = 'rgba(60,40,40,0.25)'; ctx.shadowOffsetX = 4; ctx.shadowOffsetY = 6; ctx.shadowBlur = 8; fillP(ctx, polyP(q), rgba('#fbf4e4', 0.9)); ctx.restore(); };
    label(48, 40, 300, 128); label(1560, 40, 316, 128);
    htext(ctx, 'II · 4', 70, 100, { size: 52, font: 'DejaVu Serif', weight: 400, italic: true, fill: INK });
    htext(ctx, 'The Echo Gate', 70, 146, { size: 28, font: 'DejaVu Serif', weight: 400, italic: true, fill: rgba(INK, 0.8) });
    // echo charges + undo / reset hints
    for (let i = 0; i < 3; i++) { ctx.save(); ctx.globalAlpha = i < 2 ? 0.95 : 0.3; fillP(ctx, ellP(1600 + i * 44, 86, 14, 14), '#8fc4e0'); strokeP(ctx, ellP(1600 + i * 44, 86, 14, 14), '#3a6a90', 2.5); if (i < 2) fillP(ctx, ellP(1595 + i * 44, 81, 4, 4), '#fff'); ctx.restore(); }
    strokeP(ctx, P(p => { p.arc(1800, 86, 20, 0.6, Math.PI * 2 - 0.2); }), INK, 4); fillP(ctx, polyP([[1816, 60], [1826, 78], [1806, 80]]), INK);
    htext(ctx, 'undo  ·  reset', 1846, 146, { size: 24, font: 'DejaVu Serif', weight: 400, italic: true, fill: rgba(INK, 0.8), align: 'right' });
  }
};
