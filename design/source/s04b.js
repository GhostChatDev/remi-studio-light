// Style 04, second picture: "one hero, four biomes". Four 1920x270 strips stacked: dungeon, red-grass hill, green valley
// farm, dark twisted forest. Clean even ink lines, flat colour + one shade tone per surface (cel), a new colour family per
// biome. The same small wanderer from the style-4 picture (blue hood, orange scarf, lantern) stands in each strip.
GENRES['04b'] = {
  draw(ctx) {
    const r = RNG(4042), SH = 270;
    // flat fill + one shade crescent (bottom-right) + ink outline
    const C = (path, fill, shade, ink, lw = 4, d = 10) => cel(ctx, path, fill, shade, ink, lw, 0, -d, -d);
    const ell = (x, y, rx, ry, col) => fillP(ctx, ellP(x, y, rx, ry), col);
    // the same for a union of overlapping shapes (clouds, leaf clumps): one outer ink line only
    const U = (path, fill, shade, ink, lw = 4, d = 10) => { strokeP(ctx, path, ink, lw * 2); ctx.fillStyle = shade; ctx.fill(path); ctx.save(); ctx.clip(path); ctx.translate(-d, -d); ctx.fillStyle = fill; ctx.fill(path); ctx.restore(); };
    const line = (pts, col, lw) => strokeP(ctx, polyP(pts, false), col, lw);
    const strip = (i, fn) => { ctx.save(); ctx.beginPath(); ctx.rect(0, i * SH, W, SH); ctx.clip(); ctx.translate(0, i * SH); fn(); ctx.restore(); };
    const tag = (txt) => { ctx.font = '800 22px "Inter"'; const tw = ctx.measureText(txt).width; ctx.fillStyle = 'rgba(16,14,26,0.62)'; ctx.beginPath(); ctx.roundRect(W - tw - 52, 14, tw + 32, 36, 18); ctx.fill(); htext(ctx, txt, W - 36, 40, { size: 22, weight: 800, fill: '#fff4e4', align: 'right' }); };
    // ---------- the hero: small hooded wanderer with a lantern (same as the style-4 picture) ----------
    const hero = (x, gy, s = 0.85, dir = 1, tilt = 0, lampGlow = 0.25) => {
      const INK = '#1e1c34', LW = 4.5 / s;
      ctx.save(); ctx.translate(x, gy); ctx.rotate(tilt); ctx.scale(s * dir, s);
      ell(0, 0, 30, 6, 'rgba(10,8,20,0.28)');
      // lantern glow (flat rings, no blur)
      if (lampGlow) for (const [rr, a] of [[70, lampGlow * 0.35], [48, lampGlow * 0.5], [30, lampGlow * 0.7]]) ell(34, -34, rr, rr, `rgba(255,226,140,${a})`);
      const H2 = (p, f, sh) => cel(ctx, p, f, sh, INK, LW, 0, -7, -7);
      // back leg and boot, front leg and boot (mid-step)
      H2(capP(-6, -24, -12, -6, 6, 5), '#2a5688', '#1f4270'); H2(ellP(-14, -4, 9, 5), '#7a4a3a', '#5a3430');
      H2(capP(6, -24, 12, -6, 6, 5), '#3a78b0', '#2a5688'); H2(ellP(14, -4, 9, 5), '#7a4a3a', '#5a3430');
      // cloak
      H2(P(p => { p.moveTo(-6, -66); p.quadraticCurveTo(-28, -34, -26, -18); p.quadraticCurveTo(0, -12, 22, -18); p.quadraticCurveTo(22, -44, 10, -66); p.closePath(); }), '#3a78b0', '#2a5688');
      strokeP(ctx, P(p => { p.moveTo(-4, -50); p.quadraticCurveTo(-10, -34, -12, -20); }), INK, LW * 0.6);
      // satchel strap and bag
      H2(rrP(-30, -42, 14, 13, 3), '#a8743e', '#7e5230');
      // scarf
      H2(P(p => { p.moveTo(-12, -66); p.quadraticCurveTo(2, -60, 14, -66); p.quadraticCurveTo(-4, -56, -14, -62); p.quadraticCurveTo(-30, -60, -40, -52); p.quadraticCurveTo(-30, -66, -12, -66); p.closePath(); }), '#f07a3a', '#c85a30');
      // arm and the lantern
      H2(capP(6, -56, 26, -40, 6, 5), '#3a78b0', '#2a5688'); H2(ellP(28, -38, 5, 5), '#ffd2b0', '#e8a890');
      strokeP(ctx, polyP([[28, -36], [32, -28]], false), INK, LW * 0.7);
      H2(rrP(25, -28, 15, 18, 3), '#ffd860', '#e8b040'); ctx.fillStyle = '#fff4c0'; ctx.fillRect(29, -24, 7, 10);
      // head: hood with a point, face looking ahead
      H2(polyP([[-8, -88], [-34, -100], [-16, -74]]), '#3a78b0', '#2a5688');
      H2(ellP(2, -80, 17, 17), '#3a78b0', '#2a5688');
      H2(ellP(8, -78, 10, 11), '#ffd2b0', '#e8a890');
      ell(12, -79, 2, 3, INK); ell(9, -72, 3, 2, 'rgba(240,120,120,0.55)');
      ctx.restore();
    };
    // =============== 1. DUNGEON: teal-grey stone, chains, a light shaft ===============
    strip(0, () => {
      const INK = '#16242a', ST = '#4c7476', STs = '#3b5f64', BG = '#365a5e';
      ctx.fillStyle = BG; ctx.fillRect(0, 0, W, SH);
      // big wall blocks in staggered rows
      const rows = [[-20, 62], [42, 70], [112, 84]];
      rows.forEach(([y, hh], ri) => { let x = -40 - ri * 70; while (x < W) { const ww = 150 + r() * 120; const blk = rrP(x + 3, y + 3, ww - 6, hh - 6, 6); C(blk, ST, STs, INK, 3, 8);
        if (r() < 0.45) line([[x + ww * 0.3, y + 6], [x + ww * 0.36, y + hh * 0.4], [x + ww * 0.3, y + hh * 0.6], [x + ww * 0.42, y + hh - 6]], INK, 2.5);
        if (r() < 0.35) { ctx.fillStyle = '#5e8a58'; ctx.beginPath(); ctx.ellipse(x + ww * 0.6, y + 6, ww * 0.18, 6, 0, 0, Math.PI); ctx.fill(); for (let k = 0; k < 3; k++) { ctx.fillRect(x + ww * 0.5 + k * 12, y + 6, 4, 8 + r() * 14); } }
        x += ww; } });
      // light shaft from a ceiling grate
      ctx.fillStyle = 'rgba(200,240,230,0.13)'; ctx.fill(polyP([[1060, 0], [1180, 0], [1060, 196], [860, 196]]));
      ctx.fillStyle = 'rgba(200,240,230,0.10)'; ctx.fill(polyP([[1085, 0], [1155, 0], [1030, 196], [910, 196]]));
      C(rrP(1050, -10, 140, 22, 4), '#2a3e44', '#1e2e34', INK, 3); for (let x = 1066; x < 1180; x += 18) line([[x, -6], [x, 10]], '#8ab0aa', 3);
      for (let i = 0; i < 14; i++) ell(900 + r() * 260, 30 + r() * 160, 2, 2, 'rgba(230,255,240,0.7)');
      // torch on the wall with flat glow rings
      for (const [rr, a] of [[90, 0.08], [60, 0.1], [36, 0.14]]) ell(470, 70, rr, rr, `rgba(255,190,90,${a})`);
      C(rrP(462, 78, 16, 34, 3), '#7a5236', '#5a3a26', INK, 3); C(rrP(452, 70, 36, 12, 3), '#5a6a70', '#43525a', INK, 3);
      C(P(p => { p.moveTo(470, 30); p.quadraticCurveTo(488, 52, 482, 68); p.lineTo(458, 68); p.quadraticCurveTo(452, 52, 470, 30); }), '#ffb040', '#f07a30', INK, 3, 6);
      fillP(ctx, P(p => { p.moveTo(470, 46); p.quadraticCurveTo(478, 58, 476, 66); p.lineTo(464, 66); p.quadraticCurveTo(462, 58, 470, 46); }), '#ffe890');
      // wall rings with hanging chains and a shackle
      const chain = (x0, y0, x1, y1, n, sag = 0) => { for (let k = 0; k <= n; k++) { const t = k / n; const x = x0 + (x1 - x0) * t, y = y0 + (y1 - y0) * t + Math.sin(t * Math.PI) * sag; const lk = ellP(x, y, k % 2 ? 4 : 7, k % 2 ? 7 : 5); strokeP(ctx, lk, INK, 6); strokeP(ctx, lk, '#8a9aa0', 3); } };
      for (const [x, len] of [[250, 9], [700, 6], [1640, 8]]) { C(ellP(x, 34, 10, 10), '#5a6a70', '#43525a', INK, 3); chain(x, 46, x + 4, 46 + len * 10, len); strokeP(ctx, P(p => p.arc(x + 4, 56 + len * 10, 12, 0.2, Math.PI - 0.2)), INK, 7); strokeP(ctx, P(p => p.arc(x + 4, 56 + len * 10, 12, 0.2, Math.PI - 0.2)), '#8a9aa0', 3); }
      // hanging stone slab on two chains, one chain slack to the wall
      chain(1260, 0, 1262, 92, 9); chain(1460, 0, 1458, 92, 9); chain(1480, 104, 1700, 64, 14, 28);
      C(rrP(1220, 92, 290, 34, 6), '#5c8486', STs, INK, 4); for (const x of [1316, 1412]) line([[x, 94], [x, 124]], INK, 3);
      for (let k = 0; k < 5; k++) { ctx.fillStyle = '#5e8a58'; ctx.fillRect(1240 + k * 56, 124, 5, 6 + r() * 16); }
      // floor ledges with a spike pit between them
      const floor = (x0, x1) => { C(rrP(x0, 196, x1 - x0, 90, 4), '#3a5a5c', '#2c4a4e', INK, 4); C(rrP(x0, 190, x1 - x0, 14, 4), '#6a8c86', '#557670', INK, 4);
        for (let x = x0 + 40 + r() * 40; x < x1 - 30; x += 110 + r() * 60) line([[x, 204], [x, 270]], INK, 3); line([[x0, 236], [x1, 236]], INK, 3); };
      floor(-10, 760); floor(905, 1930);
      ctx.fillStyle = '#16242a'; ctx.fillRect(760, 204, 145, 70);
      for (let x = 768; x < 900; x += 22) { C(polyP([[x, 270], [x + 11, 222], [x + 22, 270]]), '#8a9aa0', '#5e6c74', INK, 3, 5); }
      // cobweb in the top-left corner
      for (let k = 1; k <= 4; k++) strokeP(ctx, P(p => { p.moveTo(0, k * 22); p.quadraticCurveTo(k * 14, k * 14, k * 22, 0); }), 'rgba(220,240,240,0.55)', 2);
      for (const a of [0.2, 0.6, 1.0, 1.35]) line([[0, 0], [Math.cos(a) * 100, Math.sin(a) * 100]], 'rgba(220,240,240,0.55)', 2);
      // dark broken pillar framing the right edge (foreground)
      C(polyP([[1800, 270], [1812, 60], [1850, 40], [1870, 70], [1900, 50], [1930, 60], [1930, 270]]), '#1c3034', '#14242a', '#0c1418', 4);
      hero(640, 192, 0.85, 1, 0, 0.3);
      tag('1 · Dungeon');
    });
    // =============== 2. RED-GRASS HILL: pink clouds, a lavender sky, a standing stone ===============
    strip(1, () => {
      const INK = '#2e1a30';
      ctx.fillStyle = '#7c84c4'; ctx.fillRect(0, 0, W, SH); ctx.fillStyle = '#9098d0'; ctx.fillRect(0, 120, W, SH);
      // thin streak clouds and big pink cumulus with one shade
      for (const [x, y, ww] of [[220, 50, 220], [700, 30, 160], [1240, 64, 200]]) C(P(p => { p.moveTo(x, y); p.quadraticCurveTo(x + ww * 0.5, y - 16, x + ww, y - 6); p.quadraticCurveTo(x + ww * 0.5, y + 6, x, y); }), '#f2cce2', '#d8a8cc', INK, 2.5, 4);
      const cumulus = (x, y, s) => { const pth = new Path2D(); for (const [dx, dy, rr] of [[-120, 40, 70], [-50, -10, 95], [60, -30, 110], [160, 20, 80], [230, 60, 60], [0, 60, 90]]) { pth.moveTo(x + (dx + rr) * s, y + dy * s); pth.arc(x + dx * s, y + dy * s, rr * s, 0, 7); } U(pth, '#efc4dc', '#d49cc4', INK, 3, 16); };
      cumulus(160, 200, 0.9); cumulus(980, 190, 1.05); cumulus(1760, 150, 1.0);
      // the slope: red grass rising to the right, shade band, many blade strokes
      const gy = x => 250 - x * 0.085;
      const hill = P(p => { p.moveTo(-10, gy(-10)); p.lineTo(1930, gy(1930)); p.lineTo(1930, 280); p.lineTo(-10, 280); p.closePath(); });
      C(hill, '#d0482e', '#a03026', INK, 4, 0);
      ctx.save(); ctx.clip(hill); ctx.fillStyle = '#a03026'; ctx.beginPath(); ctx.moveTo(-10, gy(-10) + 40); for (let x = 0; x <= 1940; x += 40) ctx.lineTo(x, gy(x) + 34 + Math.sin(x * 0.02) * 8); ctx.lineTo(1940, 290); ctx.lineTo(-10, 290); ctx.fill();
      for (let i = 0; i < 520; i++) { const x = r() * W, y = gy(x) + r() * 200; const hh = 8 + r() * 14, lean = 4 + r() * 6; ctx.strokeStyle = r() < 0.55 ? '#6a1a20' : '#f07050'; ctx.lineWidth = 2.5; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(x, y); ctx.quadraticCurveTo(x + lean * 0.3, y - hh * 0.6, x + lean, y - hh); ctx.stroke(); }
      ctx.restore();
      // tufts along the ridge
      for (let x = 0; x < W; x += 26) { const y = gy(x); fillP(ctx, polyP([[x - 6, y + 2], [x - 2, y - 10 - (x % 3) * 3], [x + 2, y + 1], [x + 6, y - 8], [x + 9, y + 2]]), '#d0482e'); strokeP(ctx, polyP([[x - 6, y + 2], [x - 2, y - 10 - (x % 3) * 3], [x + 2, y + 1], [x + 6, y - 8], [x + 9, y + 2]], false), INK, 2.5); }
      // standing stone with facets, a carved ring and moss; a small boulder on the left
      const sx = 1300; const base = gy(sx), k = 0.68;
      C(polyP([[sx - 66, base + 14], [sx - 62, base - 120 * k], [sx - 30, base - 186 * k], [sx + 34, base - 196 * k], [sx + 66, base - 140 * k], [sx + 72, base + 8]]), '#5a6a72', '#3e4c56', INK, 4, 18);
      line([[sx - 30, base - 186 * k], [sx - 8, base - 120 * k], [sx - 12, base - 30]], INK, 3); line([[sx + 34, base - 196 * k], [sx + 20, base - 130 * k], [sx + 40, base - 50 * k]], INK, 3);
      strokeP(ctx, ellP(sx + 6, base - 72, 14, 17), '#2e3a44', 4); strokeP(ctx, ellP(sx + 6, base - 72, 5, 7), '#2e3a44', 4);
      fillP(ctx, P(p => { p.ellipse(sx - 18, base - 118, 22, 7, -0.3, 0, 7); }), '#6a9a5a');
      C(polyP([[260, gy(260) + 10], [270, gy(260) - 40], [310, gy(260) - 64], [360, gy(260) - 50], [380, gy(260) + 6]]), '#5a6a72', '#3e4c56', INK, 4, 14);
      // dark purple rock in the bottom-right foreground
      C(blobP([[1560, 290], [1600, 230], [1720, 214], [1860, 222], [1950, 250], [1950, 300]]), '#3e2c4e', '#2e2040', '#160e20', 4, 14);
      hero(820, gy(820) + 2, 0.85, 1, -0.085, 0);
      tag('2 · Red hill');
    });
    // =============== 3. GREEN VALLEY FARM: blue sky, far cliffs, patchwork fields, a fence and a signpost ===============
    strip(2, () => {
      const INK = '#22341e';
      ctx.fillStyle = '#86c0ea'; ctx.fillRect(0, 0, W, SH); ctx.fillStyle = '#a4d2f2'; ctx.fillRect(0, 90, W, SH);
      // a row of white clouds along the horizon
      for (const [cx, cy, s2] of [[420, 118, 0.7], [880, 112, 0.95], [1380, 118, 0.75], [1780, 108, 0.9]]) { const cl = new Path2D(); for (const [dx, dy, rr] of [[-110, 20, 46], [-50, -14, 64], [30, -34, 78], [110, -6, 60], [170, 22, 40], [10, 22, 60]]) { cl.moveTo(cx + (dx + rr) * s2, cy + dy * s2); cl.arc(cx + dx * s2, cy + dy * s2, rr * s2, 0, 7); } cl.rect(cx - 120 * s2, cy + 20 * s2, 300 * s2, 40); U(cl, '#fafcff', '#cfe0f2', '#4a6a8a', 2.5, 12); }
      // far sandy cliffs with a green top
      const cf = P(p => { p.moveTo(200, 150); p.lineTo(260, 118); for (let x = 260; x <= 1940; x += 60) p.lineTo(x, 112 + Math.sin(x * 0.013) * 6); p.lineTo(1940, 160); p.lineTo(200, 160); p.closePath(); });
      C(cf, '#ead6a8', '#ccb486', '#6a5a3a', 2.5, 8);
      for (let x = 290; x < 1920; x += 26) line([[x, 122 + Math.sin(x * 0.013) * 6], [x - 4, 148]], 'rgba(120,96,60,0.5)', 2);
      fillP(ctx, P(p => { p.moveTo(250, 120); for (let x = 260; x <= 1940; x += 60) p.lineTo(x, 112 + Math.sin(x * 0.013) * 6); p.lineTo(1940, 124); for (let x = 1940; x >= 260; x -= 60) p.lineTo(x, 122 + Math.sin(x * 0.013) * 6 + (x % 120 ? 4 : 10)); p.closePath(); }), '#a8cc78');
      // rolling fields with patchwork plots
      const fl = P(p => { p.moveTo(-10, 170); for (let x = 0; x <= 1940; x += 40) p.lineTo(x, 150 + Math.sin(x * 0.004 + 1) * 12); p.lineTo(1940, 280); p.lineTo(-10, 280); p.closePath(); });
      C(fl, '#a2d276', '#84b85e', INK, 3, 0);
      ctx.save(); ctx.clip(fl);
      for (const [x, y, ww, col] of [[520, 168, 260, '#e6d672'], [800, 170, 200, '#c8e48a'], [1040, 166, 240, '#e6d672'], [1300, 162, 180, '#8cc466'], [1500, 158, 260, '#d8e07a']]) {
        const q = polyP([[x, y], [x + ww, y - 4], [x + ww - 40, y + 30], [x - 60, y + 34]]); C(q, col, mix(col, '#6a8a40', 0.25), 'rgba(40,60,30,0.6)', 2, 4);
        ctx.save(); ctx.clip(q); for (let k = -10; k < ww + 60; k += 16) line([[x + k, y - 4], [x + k - 50, y + 36]], 'rgba(60,90,40,0.35)', 2); ctx.restore();
      }
      ctx.restore();
      // tiny farmhouse with a red roof, round trees and a little windmill
      C(rrP(1000, 136, 44, 26, 2), '#f4ead6', '#d8c8b0', INK, 2.5, 6); C(polyP([[994, 140], [1022, 120], [1050, 140]]), '#d8503a', '#a83a2c', INK, 2.5, 5); ctx.fillStyle = INK; ctx.fillRect(1016, 148, 8, 14);
      for (const [x, y, rr] of [[700, 160, 12], [724, 164, 9], [1260, 150, 11], [1420, 150, 13], [1090, 166, 10]]) { ctx.fillStyle = '#6a4a30'; ctx.fillRect(x - 2, y, 4, 10); U(ellP(x, y - 4, rr, rr), '#6aa858', '#4e8a46', INK, 2, 4); }
      C(polyP([[1610, 160], [1618, 116], [1630, 116], [1638, 160]]), '#f4ead6', '#d8c8b0', INK, 2.5, 5);
      for (const a of [0.5, 2.07, 3.64, 5.21]) { const x2 = 1624 + Math.cos(a) * 30, y2 = 116 + Math.sin(a) * 30; line([[1624, 116], [x2, y2]], INK, 5); line([[1624, 116], [x2, y2]], '#c8a070', 2.5); }
      // foreground meadow
      const gm = P(p => { p.moveTo(-10, 214); for (let x = 0; x <= 1940; x += 30) p.lineTo(x, 210 + Math.sin(x * 0.01) * 4); p.lineTo(1940, 280); p.lineTo(-10, 280); p.closePath(); });
      C(gm, '#7cba4a', '#5e9a3c', INK, 4, 0);
      ctx.save(); ctx.clip(gm); ctx.fillStyle = '#5e9a3c'; ctx.fillRect(0, 246, W, 40);
      for (let i = 0; i < 260; i++) { const x = r() * W, y = 214 + r() * 60; ctx.strokeStyle = r() < 0.5 ? '#3e6a2c' : '#a8d870'; ctx.lineWidth = 2.5; ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + 3, y - 8 - r() * 8); ctx.stroke(); }
      for (const [x, y, rr] of [[420, 252, 22], [880, 258, 16], [1520, 254, 20], [1780, 260, 14]]) C(ellP(x, y, rr, rr * 0.5), '#a8a8a0', '#86867e', INK, 3, 5);
      ctx.restore();
      // a big tree framing the left edge, its crown out of the strip
      C(P(p => { p.moveTo(40, 280); p.quadraticCurveTo(70, 160, 52, 40); p.lineTo(100, 40); p.quadraticCurveTo(110, 170, 150, 280); p.closePath(); }), '#8a5a3a', '#6a4028', INK, 4, 12);
      const crown = new Path2D(); for (const [x, y, rr] of [[30, 10, 80], [130, -10, 90], [210, 30, 60], [-30, 70, 60], [100, 60, 50]]) { crown.moveTo(x + rr, y); crown.arc(x, y, rr, 0, 7); }
      U(crown, '#5e9a4a', '#447a3c', INK, 4, 16);
      // wooden fence
      for (let x = 180; x < 640; x += 110) C(rrP(x, 168, 16, 58, 3), '#b0804e', '#8a5e38', INK, 3.5, 5);
      for (const y of [180, 202]) C(polyP([[160, y + 2], [650, y - 6], [650, y + 6], [160, y + 14]]), '#c8935a', '#a07040', INK, 3.5, 4);
      // signpost, leaning, an arrow board with a carved arrow (no words)
      ctx.save(); ctx.translate(1180, 226); ctx.rotate(0.06);
      C(rrP(-7, -110, 14, 112, 3), '#9a6a40', '#7a4e2e', INK, 4, 5);
      C(polyP([[-10, -108], [70, -108], [92, -92], [70, -76], [-10, -76]]), '#c8935a', '#a07040', INK, 4, 5);
      line([[8, -92], [62, -92]], '#6a4428', 5); line([[50, -100], [64, -92], [50, -84]], '#6a4428', 5);
      ctx.restore();
      hero(1360, 222, 0.85, 1, 0, 0);
      tag('3 · Valley');
    });
    // =============== 4. DARK TWISTED FOREST: deep teal air, twisted trunks, light shafts, fireflies ===============
    strip(3, () => {
      const INK = '#0c1818';
      ctx.fillStyle = '#21423f'; ctx.fillRect(0, 0, W, SH);
      // far trunks: lighter, flat, no shade (fog between us and them)
      for (let x = 60; x < W; x += 150 + r() * 80) { const ww = 26 + r() * 30; fillP(ctx, P(p => { p.moveTo(x, 280); p.quadraticCurveTo(x + 20, 140, x - 10, -10); p.lineTo(x + ww, -10); p.quadraticCurveTo(x + ww + 30, 140, x + ww + 10, 280); p.closePath(); }), '#2f5a56'); }
      // far canopy blobs
      const fc = new Path2D(); for (let x = -40; x < 2000; x += 110) { const rr = 70 + (x * 13 % 30); fc.moveTo(x + rr, 0); fc.arc(x, -10 + (x % 3) * 10, rr, 0, 7); } fillP(ctx, fc, '#1a3634');
      // light shafts from the top right, hard-edged and see-through
      for (const [x, ww, a] of [[1180, 90, 0.22], [1330, 50, 0.16], [1520, 120, 0.18], [760, 40, 0.12]]) { ctx.fillStyle = `rgba(200,240,190,${a})`; ctx.fill(polyP([[x, -10], [x + ww, -10], [x + ww - 300, 270], [x - 340, 270]])); }
      // ground
      const gd = P(p => { p.moveTo(-10, 232); for (let x = 0; x <= 1940; x += 30) p.lineTo(x, 228 + Math.sin(x * 0.012) * 5); p.lineTo(1940, 280); p.lineTo(-10, 280); p.closePath(); });
      C(gd, '#2e6a3a', '#1e4a2c', INK, 4, 0);
      ctx.save(); ctx.clip(gd); for (let i = 0; i < 240; i++) { const x = r() * W, y = 230 + r() * 50; ctx.strokeStyle = r() < 0.5 ? '#16301e' : '#4a8a4a'; ctx.lineWidth = 2.5; ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + 3, y - 8 - r() * 8); ctx.stroke(); } ctx.restore();
      // twisted trunk: a ribbon that winds upward, with roots and vines
      const twist = (x, s, sway) => {
        const pts = []; for (let k = 0; k <= 12; k++) { const t = k / 12, y = 240 - t * 290; pts.push([x + Math.sin(t * 5 + sway) * 40 * s, y, (36 - t * 14) * s]); }
        const L = pts.map(([px, py, ww]) => [px - ww, py]), R = pts.map(([px, py, ww]) => [px + ww, py]).reverse();
        const trunk = P(p => { p.moveTo(L[0][0] - 50 * s, 246); p.quadraticCurveTo(L[0][0] - 10 * s, 236, L[0][0], L[0][1]); for (const q of L.slice(1)) p.lineTo(q[0], q[1]); for (const q of R) p.lineTo(q[0], q[1]); p.quadraticCurveTo(R[R.length - 1][0] + 10 * s, 236, R[R.length - 1][0] + 60 * s, 248); p.closePath(); });
        C(trunk, '#4a3448', '#33223a', INK, 4, 18);
        // bark grooves that spiral
        for (let k = 0; k < 5; k++) strokeP(ctx, P(p => { for (let j = 0; j <= 12; j++) { const t = j / 12, y = 240 - t * 290; const px = x + Math.sin(t * 5 + sway) * 40 * s + Math.sin(t * 9 + k * 1.3) * (20 - t * 8) * s; if (j) p.lineTo(px, y); else p.moveTo(px, y); } }), 'rgba(20,10,24,0.6)', 2.5);
        // a hanging vine loop
        strokeP(ctx, P(p => { p.moveTo(x - 30 * s, 40); p.quadraticCurveTo(x + 60 * s, 150, x + 160 * s, 30); }), INK, 7); strokeP(ctx, P(p => { p.moveTo(x - 30 * s, 40); p.quadraticCurveTo(x + 60 * s, 150, x + 160 * s, 30); }), '#3a6a4a', 3.5);
      };
      twist(300, 1.0, 0.4); twist(1460, 1.5, 2.2); twist(1020, 0.7, 4.0);
      // hanging moss strands from the canopy
      for (let x = 20; x < W; x += 34 + r() * 30) { const len = 30 + r() * 70; fillP(ctx, P(p => { p.moveTo(x - 6, -2); p.quadraticCurveTo(x - 4, len * 0.6, x, len); p.quadraticCurveTo(x + 4, len * 0.6, x + 6, -2); p.closePath(); }), '#102624'); }
      // ferns at the foot of the trees and a cluster of glowing mushrooms near the path
      const fern = (x, y, s2) => { for (let k = 0; k < 7; k++) { const a = -2.9 + k * 0.4, len = 50 * s2 * (1 - Math.abs(k - 3) * 0.12); const ex = x + Math.cos(a) * len, ey = y + Math.sin(a) * len * 0.8; const lf = P(p => { p.moveTo(x, y); p.quadraticCurveTo((x + ex) / 2 - 8, (y + ey) / 2 - 10, ex, ey); p.quadraticCurveTo((x + ex) / 2 + 8, (y + ey) / 2 + 6, x, y); }); C(lf, '#3e7a4a', '#2c5a3a', INK, 3, 4); } };
      fern(200, 236, 1.1); fern(860, 238, 0.9); fern(1260, 236, 1.2); fern(1700, 238, 1.0);
      for (const [x, y, s2] of [[600, 236, 1], [626, 238, 0.7], [648, 236, 0.85], [1840, 236, 0.9]]) { ell(x, y - 18 * s2, 26 * s2, 22 * s2, 'rgba(120,240,230,0.16)'); C(rrP(x - 3 * s2, y - 16 * s2, 6 * s2, 16 * s2, 2), '#e8f4e0', '#c0d4c0', INK, 2.5, 3); C(P(p => p.ellipse(x, y - 16 * s2, 13 * s2, 9 * s2, 0, Math.PI, 0)), '#6ae8e0', '#3ab0b8', INK, 2.5, 4); }
      // fireflies with flat glow rings
      for (let i = 0; i < 26; i++) { const x = r() * W, y = 40 + r() * 180; ell(x, y, 10, 10, 'rgba(220,255,140,0.14)'); ell(x, y, 3, 3, '#e8ff9a'); }
      // dark leaf silhouettes in the bottom corners (foreground)
      for (const [x0, flip] of [[0, 1], [W, -1]]) for (let k = 0; k < 6; k++) { const a = -0.3 - k * 0.22, len = 120 + k * 16; const bx = x0, by = 290, ex = bx + flip * Math.cos(a) * len, ey = by + Math.sin(a) * len; fillP(ctx, P(p => { p.moveTo(bx, by); p.quadraticCurveTo((bx + ex) / 2 + flip * 20, (by + ey) / 2 - 30, ex, ey); p.quadraticCurveTo((bx + ex) / 2 - flip * 10, (by + ey) / 2 + 10, bx, by); }), '#0a1614'); }
      hero(470, 232, 0.85, 1, 0, 0.45);
      tag('4 · Deep wood');
      // label card for the picture
      const label = '04 · Hand-drawn cartoon: one hero, four biomes';
      ctx.font = '800 26px "Inter"'; const tw = ctx.measureText(label).width;
      ctx.fillStyle = 'rgba(20,18,34,0.85)'; ctx.beginPath(); ctx.roundRect(24, 14, tw + 52, 44, 14); ctx.fill(); ctx.strokeStyle = 'rgba(255,255,255,0.15)'; ctx.lineWidth = 2; ctx.stroke();
      htext(ctx, label, 50, 45, { size: 26, weight: 800, fill: '#fff4e4' });
    });
    // ink lines between the strips
    for (let i = 1; i < 4; i++) { ctx.fillStyle = '#14121e'; ctx.fillRect(0, i * SH - 3, W, 6); }
  },
};
