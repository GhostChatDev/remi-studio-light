// 08 Kart racing (top-down) — chibi / cute: pastels, one bright accent per character, outlines = darker shade of each fill (never black).
// Light: warm sun from the top-left; shadows fall down-right in cool lavender.
GENRES['08'] = {
  posterize: 4,
  draw(ctx) {
    const r = RNG(88);
    const dk = c => mix(c, '#3a2450', 0.5);
    const S = (path, fill, lw = 6) => { fillP(ctx, path, fill); strokeP(ctx, path, dk(fill), lw); };
    const SH = 'rgba(70,60,140,0.22)'; // cool shadow
    // shade crescent inside a path (away from the top-left light)
    const shade = (path, col, dx = 12, dy = 12) => { ctx.save(); ctx.clip(path); ctx.fillStyle = col; ctx.translate(dx, dy); ctx.fill(path, 'evenodd'); ctx.restore(); };
    const shadeIn = (path, fill, sh, dx = -10, dy = -12) => { ctx.save(); ctx.fillStyle = sh; ctx.fill(path); ctx.clip(path); ctx.translate(dx, dy); ctx.fillStyle = fill; ctx.fill(path); ctx.restore(); };
    // offscreen layer helper: draw something, then give it a sticker outline (separation from the busy ground)
    function layer(fn) { const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d'); fn(x); return c; }
    function sticker(src, col, rad) {
      const m = layer(x => { for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2; x.drawImage(src, Math.cos(a) * rad, Math.sin(a) * rad); } x.globalCompositeOperation = 'source-in'; x.fillStyle = col; x.fillRect(0, 0, W, H); });
      ctx.drawImage(m, 0, 0); ctx.drawImage(src, 0, 0);
    }
    // ---------- ground: lit from the top-left ----------
    const gg = ctx.createLinearGradient(0, 0, W, H); gg.addColorStop(0, '#c8f0a4'); gg.addColorStop(0.55, '#b2e69a'); gg.addColorStop(1, '#93d39a');
    ctx.fillStyle = gg; ctx.fillRect(0, 0, W, H);
    // mowing stripes (soft, diagonal)
    ctx.save(); ctx.globalAlpha = 0.09; ctx.fillStyle = '#ffffff'; ctx.translate(W / 2, H / 2); ctx.rotate(-0.5);
    for (let i = -14; i < 14; i += 2) ctx.fillRect(i * 110, -1400, 110, 2800); ctx.restore();
    for (let i = 0; i < 200; i++) { const x = r() * W, y = r() * H; ctx.fillStyle = r() < 0.5 ? 'rgba(110,180,110,0.25)' : 'rgba(240,255,220,0.35)'; ctx.beginPath(); ctx.ellipse(x, y, 10 + r() * 14, 5 + r() * 6, 0, 0, 7); ctx.fill(); }
    // grass tufts
    function tuft(x, y, s, c) { ctx.save(); ctx.strokeStyle = c; ctx.lineWidth = 3.5 * s; ctx.lineCap = 'round'; ctx.beginPath(); for (const a of [-0.5, 0, 0.45]) { ctx.moveTo(x, y); ctx.quadraticCurveTo(x + a * 10 * s, y - 8 * s, x + a * 18 * s, y - 16 * s); } ctx.stroke(); ctx.restore(); }
    for (let i = 0; i < 140; i++) { const x = r() * W, y = r() * H; tuft(x, y, 0.8 + r() * 0.6, r() < 0.7 ? '#7cc47e' : '#d8f8c0'); }
    // little flowers
    function flower(x, y, c) { for (let k = 0; k < 5; k++) { const a = k / 5 * Math.PI * 2; fillP(ctx, ellP(x + Math.cos(a) * 6, y + Math.sin(a) * 6, 5, 5), c); } fillP(ctx, ellP(x, y, 4, 4), '#ffd23a'); }
    for (let i = 0; i < 46; i++) { const x = r() * W, y = r() * H; flower(x, y, ['#ffffff', '#ffd0e6', '#fff3a0'][i % 3]); }
    // ---------- pond (with a cool, shaded bank) ----------
    const pond = blobP([[1400, 820], [1560, 780], [1720, 830], [1760, 950], [1620, 1030], [1440, 1000], [1360, 920]]);
    fillP(ctx, pond, '#7fb88a');
    ctx.save(); ctx.translate(0, 8); fillP(ctx, pond, '#7ec6f2'); ctx.restore();
    ctx.save(); ctx.clip(pond); const pg = ctx.createLinearGradient(1360, 780, 1760, 1030); pg.addColorStop(0, '#5aa8e8'); pg.addColorStop(1, '#a8e4ff'); ctx.fillStyle = pg; ctx.translate(10, 18); ctx.fill(pond); ctx.restore();
    strokeP(ctx, pond, '#5f8fc0', 7);
    strokeP(ctx, ellP(1560, 905, 90, 30), 'rgba(230,248,255,0.8)', 5); strokeP(ctx, ellP(1560, 905, 50, 16), 'rgba(230,248,255,0.8)', 4);
    fillP(ctx, ellP(1490, 868, 30, 18), 'rgba(40,80,120,0.25)');
    S(P(p => { p.ellipse(1480, 860, 28, 18, 0, 0.5, Math.PI * 2 + 0.1); p.lineTo(1480, 860); p.closePath(); }), '#9ade88', 4);
    fillP(ctx, ellP(1478, 856, 4, 4), '#ff9ac0');
    for (const [x, y] of [[1690, 880], [1450, 980], [1640, 1010]]) { strokeP(ctx, P(p => { p.moveTo(x, y); p.lineTo(x - 4, y - 40); }), '#5f9a5a', 5); fillP(ctx, ellP(x - 4, y - 46, 7, 14), '#8a6040'); }
    // ---------- track ----------
    const track = P(p => { p.moveTo(-200, 860); p.bezierCurveTo(400, 1000, 560, 470, 960, 430); p.bezierCurveTo(1340, 390, 1440, 660, 2120, 380); });
    ctx.save(); ctx.lineCap = 'butt';
    ctx.save(); ctx.translate(10, 16); ctx.strokeStyle = 'rgba(70,60,140,0.2)'; ctx.lineWidth = 410; ctx.stroke(track); ctx.restore(); // track casts a cool shadow on the grass
    ctx.strokeStyle = '#ffffff'; ctx.lineWidth = 400; ctx.stroke(track);
    ctx.setLineDash([46, 46]); ctx.strokeStyle = '#ff8aa8'; ctx.stroke(track); ctx.setLineDash([]);
    ctx.strokeStyle = '#a69cc4'; ctx.lineWidth = 362; ctx.stroke(track);
    ctx.strokeStyle = '#c4bcd8'; ctx.lineWidth = 352; ctx.stroke(track);
    ctx.strokeStyle = '#d4cde6'; ctx.lineWidth = 300; ctx.stroke(track);
    ctx.restore();
    // asphalt speckle, only on the road
    ctx.save(); ctx.lineWidth = 340;
    for (let i = 0; i < 700; i++) { const x = r() * W, y = r() * H; if (!ctx.isPointInStroke(track, x, y)) continue; ctx.fillStyle = r() < 0.5 ? 'rgba(150,140,190,0.35)' : 'rgba(255,255,255,0.45)'; ctx.fillRect(x, y, 3 + r() * 3, 3); }
    ctx.restore();
    ctx.save(); ctx.setLineDash([60, 50]); ctx.strokeStyle = '#ffffff'; ctx.lineWidth = 10; ctx.stroke(track); ctx.restore();
    // racing line hint (soft) and skid marks from earlier laps
    ctx.strokeStyle = 'rgba(120,100,150,0.28)'; ctx.lineWidth = 10; ctx.lineCap = 'round';
    for (const o of [-24, 24]) { ctx.beginPath(); ctx.moveTo(480 + o, 720 + o); ctx.quadraticCurveTo(600, 600 + o, 700, 590 + o); ctx.stroke(); }
    for (const o of [-22, 22]) { ctx.beginPath(); ctx.moveTo(1260, 600 + o); ctx.quadraticCurveTo(1350, 600 + o, 1420, 590 + o); ctx.stroke(); }
    // start/finish line across the track
    ctx.save(); ctx.translate(1650, 545); ctx.rotate(-0.55);
    fillP(ctx, rrP(-158, -26, 316, 52, 4), 'rgba(70,60,140,0.25)');
    for (let i = 0; i < 10; i++) for (let j = 0; j < 2; j++) { ctx.fillStyle = (i + j) % 2 ? '#5a4a7a' : '#ffffff'; ctx.fillRect(-150 + i * 30, -20 + j * 20, 30, 20); }
    ctx.restore();
    // boost pad (chevrons) on the straight, glowing
    ctx.save(); ctx.translate(1265, 500); ctx.rotate(0.2);
    const bpg = ctx.createRadialGradient(0, 0, 20, 0, 0, 150); bpg.addColorStop(0, 'rgba(255,240,120,0.55)'); bpg.addColorStop(1, 'rgba(255,240,120,0)'); ctx.fillStyle = bpg; ctx.fillRect(-160, -160, 320, 320);
    S(rrP(-90, -60, 180, 120, 22), '#fff07a', 6);
    shade(rrP(-90, -60, 180, 120, 22), 'rgba(255,170,60,0.3)', 10, 10);
    for (const x of [-40, 10]) { const ch = polyP([[x - 20, -36], [x + 10, 0], [x - 20, 36], [x - 4, 36], [x + 26, 0], [x - 4, -36]]); S(ch, '#ff9a3a', 4); }
    fillP(ctx, rrP(-78, -50, 60, 10, 5), 'rgba(255,255,255,0.8)');
    ctx.restore();
    // item boxes: a row across the road, spinning
    function itemBox(x, y, a) {
      fillP(ctx, ellP(x + 14, y + 40, 40, 12), SH);
      ctx.save(); ctx.translate(x, y); ctx.rotate(a);
      const g = ctx.createLinearGradient(-36, -36, 36, 36); g.addColorStop(0, '#ffe0f4'); g.addColorStop(0.5, '#c8d8ff'); g.addColorStop(1, '#a8f0d8');
      ctx.fillStyle = g; ctx.beginPath(); ctx.roundRect(-36, -36, 72, 72, 14); ctx.fill();
      shade(rrP(-36, -36, 72, 72, 14), 'rgba(110,90,190,0.25)', 8, 8);
      strokeP(ctx, rrP(-36, -36, 72, 72, 14), '#8a7ad0', 5);
      S(polyP(star(0, 2, 24, 11)), '#fff6a0', 4);
      fillP(ctx, rrP(-28, -30, 26, 10, 5), 'rgba(255,255,255,0.9)');
      ctx.restore();
      for (let k = 0; k < 3; k++) { const a2 = r() * 6.28; fillP(ctx, polyP(star(x + Math.cos(a2) * 54, y + Math.sin(a2) * 50, 8, 3, 4)), '#ffffff'); }
    }
    itemBox(1015, 335, 0.3); itemBox(1020, 440, 0.6); itemBox(1030, 545, 0.1);
    // ---------- scenery ----------
    function tree(x, y, s, dark = 0) {
      fillP(ctx, ellP(x + 22 * s, y + 30 * s, 60 * s, 34 * s), SH);
      const base = mix('#6cc483', '#3f7a6a', dark), mid = mix('#86d890', '#4d8a72', dark), hi = mix('#b8f0b4', '#6aa08a', dark);
      const crown = P(p => { for (const [dx, dy, rr] of [[0, 0, 52], [-34, 10, 34], [34, 12, 34], [-18, -30, 32], [22, -28, 32], [0, 26, 36]]) { p.moveTo(x + (dx + rr) * s, y + dy * s); p.ellipse(x + dx * s, y + dy * s, rr * s, rr * s, 0, 0, 7); } });
      strokeP(ctx, crown, dk(base), 12); fillP(ctx, crown, base);
      ctx.save(); ctx.clip(crown); ctx.translate(-12 * s, -14 * s); fillP(ctx, crown, mid); ctx.restore();
      for (const [dx, dy, a0] of [[-34, 10, 1.6], [34, 12, 0.4], [0, 26, 0.9]]) strokeP(ctx, P(p => p.arc(x + dx * s, y + dy * s, 24 * s, a0, a0 + 1.0)), mix(base, '#2f6a5a', 0.4), 4);
      fillP(ctx, ellP(x - 26 * s, y - 28 * s, 16 * s, 11 * s), hi); fillP(ctx, ellP(x + 8 * s, y - 38 * s, 10 * s, 7 * s), hi);
      if (!dark) for (const [dx, dy] of [[24, 8], [-10, 22]]) fillP(ctx, ellP(x + dx * s, y + dy * s, 6 * s, 6 * s), '#ff8ab0');
    }
    function mush(x, y, s, c) {
      fillP(ctx, ellP(x + 18 * s, y + 30 * s, 58 * s, 18 * s), SH);
      const stem = rrP(x - 18 * s, y - 10 * s, 36 * s, 40 * s, 10 * s); S(stem, '#fff4e0', 5); shade(stem, 'rgba(200,150,170,0.35)', 10 * s, 0);
      const cap = P(p => { p.ellipse(x, y - 10 * s, 60 * s, 44 * s, 0, Math.PI, 0); p.closePath(); });
      shadeIn(cap, c, mix(c, '#6a4aa0', 0.3), -14 * s, -10 * s); strokeP(ctx, cap, dk(c), 6);
      fillP(ctx, rrP(x - 50 * s, y - 14 * s, 100 * s, 8 * s, 4 * s), mix(c, '#3a2450', 0.25));
      for (const [dx, dy, rr] of [[-28, -24, 9], [10, -38, 8], [30, -18, 7]]) fillP(ctx, ellP(x + dx * s, y + dy * s, rr * s, rr * 0.8 * s), '#fff');
    }
    tree(380, 70, 0.9); tree(70, 640, 0.9); tree(1300, 150, 0.9); tree(1520, 120, 0.7); tree(560, 1000, 1.0); tree(980, 980, 1.2); tree(1250, 1040, 0.8);
    mush(470, 240, 1.1, '#ff9ac0'); mush(640, 175, 0.8, '#ffc46a'); mush(820, 215, 0.9, '#b49aff');
    // tiny cheering crowd flags by the finish
    for (const [x, y, c] of [[1530, 290, '#ff6aa0'], [1600, 280, '#3ad0ff'], [1670, 285, '#ffc46a']]) {
      fillP(ctx, ellP(x + 8, y + 50, 16, 6), SH); strokeP(ctx, P(p => { p.moveTo(x, y + 50); p.lineTo(x, y); }), '#8a6aa0', 5);
      S(polyP([[x, y], [x + 40, y + 10], [x, y + 22]]), c, 4);
    }
    // ---------- karts ----------
    function kartShadow(x, y, sc = 1) { ctx.save(); ctx.translate(x, y); ctx.scale(sc, sc); fillP(ctx, ellP(18, 46, 96, 36), SH); fillP(ctx, ellP(8, 36, 74, 22), 'rgba(60,40,110,0.18)'); ctx.restore(); }
    function kart(x, y, a, body, accent, driver, sc = 1, shadow = true) {
      if (shadow) kartShadow(x, y, sc);
      ctx.save(); ctx.translate(x, y); ctx.scale(sc, sc);
      ctx.save(); ctx.rotate(a);
      for (const [wx, wy] of [[-46, -44], [36, -46], [-46, 44], [36, 46]]) { S(rrP(wx - 19, wy - 15, 38, 30, 10), '#6a5a8a', 4); fillP(ctx, rrP(wx - 13, wy - 11, 12, 8, 4), '#a898c8'); for (let k = -12; k < 16; k += 9) fillP(ctx, rrP(wx + k, wy - 13, 3, 26, 1), 'rgba(40,30,60,0.35)'); }
      const bp = rrP(-70, -40, 140, 80, 34);
      shadeIn(bp, body, mix(body, '#7a6ab0', 0.3)); strokeP(ctx, bp, dk(body), 6);
      const ac = rrP(30, -30, 46, 60, 18); shadeIn(ac, accent, mix(accent, '#5a3a90', 0.3), -6, -8); strokeP(ctx, ac, dk(accent), 5);
      fillP(ctx, rrP(-56, -30, 60, 14, 7), 'rgba(255,255,255,0.7)');
      fillP(ctx, ellP(-74, -16, 7, 7), '#8a7a9a'); fillP(ctx, ellP(-74, 16, 7, 7), '#8a7a9a'); // exhausts
      ctx.restore();
      driver();
      ctx.restore();
    }
    // chibi heads (face the camera)
    const face = (y, eye = '#3a2450') => {
      fillP(ctx, ellP(-17, y, 9, 12), eye); fillP(ctx, ellP(17, y, 9, 12), eye);
      fillP(ctx, ellP(-20, y - 5, 4, 4), '#fff'); fillP(ctx, ellP(14, y - 5, 4, 4), '#fff'); fillP(ctx, ellP(-14, y + 4, 2, 2), '#fff'); fillP(ctx, ellP(20, y + 4, 2, 2), '#fff');
      fillP(ctx, ellP(-30, y + 16, 9, 5), 'rgba(255,120,150,0.55)'); fillP(ctx, ellP(30, y + 16, 9, 5), 'rgba(255,120,150,0.55)');
      strokeP(ctx, P(p => { p.moveTo(-7, y + 16); p.quadraticCurveTo(0, y + 22, 7, y + 16); }), eye, 4);
    };
    const head = (cy, rx, ry, col) => { const hp = ellP(0, cy, rx, ry); shadeIn(hp, col, mix(col, '#c8a0d0', 0.45), -8, -10); strokeP(ctx, hp, dk(col), 6); };
    const bunny = () => { for (const sx of [-1, 1]) { const e = ellP(sx * 22, -110, 14, 40, sx * 0.2); shadeIn(e, '#fff0f6', '#f0d0e4', -4, -4); strokeP(ctx, e, dk('#fff0f6'), 5); fillP(ctx, ellP(sx * 22, -108, 6, 26, sx * 0.2), '#ffb0cc'); } head(-50, 56, 50, '#fff0f6'); const hat = P(p => { p.ellipse(0, -62, 58, 40, 0, Math.PI, 0); p.closePath(); }); shadeIn(hat, '#ff6aa0', '#e0508a', -6, -6); strokeP(ctx, hat, dk('#ff6aa0'), 5); fillP(ctx, ellP(-24, -84, 12, 6, -0.4), 'rgba(255,255,255,0.6)'); face(-42); };
    const frog = () => { head(-50, 60, 48, '#a8f0a0'); for (const sx of [-1, 1]) { S(ellP(sx * 30, -92, 20, 18), '#a8f0a0', 5); fillP(ctx, ellP(sx * 30, -92, 9, 10), '#3a2450'); fillP(ctx, ellP(sx * 30 - 3, -96, 3.5, 3.5), '#fff'); } fillP(ctx, ellP(-36, -38, 8, 5), 'rgba(255,120,150,0.45)'); fillP(ctx, ellP(36, -38, 8, 5), 'rgba(255,120,150,0.45)'); strokeP(ctx, P(p => { p.moveTo(-16, -40); p.quadraticCurveTo(0, -28, 16, -40); }), '#3a6a3a', 4); S(rrP(-40, -12, 80, 16, 8), '#3ad0ff', 4); };
    const bear = () => { for (const sx of [-1, 1]) { S(ellP(sx * 40, -86, 18, 18), '#ffcf9a', 5); fillP(ctx, ellP(sx * 40, -86, 9, 9), '#f0a878'); } head(-50, 58, 50, '#ffcf9a'); S(ellP(0, -32, 22, 15), '#fff0dc', 4); fillP(ctx, ellP(0, -38, 7, 5), '#5a3040'); face(-56); const cap = polyP([[-60, -90], [0, -132], [60, -90], [0, -100]]); shadeIn(cap, '#ff8a3a', '#e0662a', -6, -6); strokeP(ctx, cap, dk('#ff8a3a'), 5); fillP(ctx, ellP(0, -112, 7, 7), '#fff6d0'); };
    const witch = () => { head(-50, 56, 50, '#fff0e4'); const hair = P(p => { p.ellipse(0, -66, 60, 34, 0, Math.PI, 0); p.closePath(); }); S(hair, '#a88aff', 5); const hat = polyP([[-70, -70], [70, -70], [10, -170], [-14, -96]]); shadeIn(hat, '#8a6aea', '#6a4ac8', -8, -6); strokeP(ctx, hat, dk('#8a6aea'), 5); S(rrP(-74, -78, 148, 18, 9), '#8a6aea', 5); fillP(ctx, polyP(star(16, -116, 12, 5)), '#ffe46a'); face(-42); };
    // speed lines behind every kart (motion cue)
    function speed(x, y, ang, n, len, col) { ctx.save(); ctx.strokeStyle = col; ctx.lineCap = 'round'; for (let i = 0; i < n; i++) { const o = (i - n / 2) * 22 + (r() - 0.5) * 10, l = len * (0.5 + r() * 0.6); const bx = x + Math.cos(ang + Math.PI / 2) * o, by = y + Math.sin(ang + Math.PI / 2) * o; ctx.lineWidth = 4 + r() * 3; ctx.beginPath(); ctx.moveTo(bx, by); ctx.lineTo(bx - Math.cos(ang) * l, by - Math.sin(ang) * l); ctx.stroke(); } ctx.restore(); }
    speed(1360, 560, 0.08, 5, 150, 'rgba(255,255,255,0.75)');
    // frog riding the boost pad: boost flames
    for (const [fx, fy] of [[1128, 402], [1132, 468]]) { fillP(ctx, ellP(fx - 6, fy, 34, 14, 0.05), 'rgba(255,170,60,0.8)'); fillP(ctx, ellP(fx + 4, fy, 18, 8, 0.05), '#fff3a0'); }
    speed(1140, 440, 0.12, 4, 170, 'rgba(255,255,255,0.7)');
    kart(1450, 545, 0.12, '#ffd2e4', '#ff6aa0', bunny); // leader, 1st
    kart(1210, 430, 0.12, '#d2f4cc', '#3ad0ff', frog);
    // ---------- the player: drifting through the corner ----------
    const px = 760, py = 560;
    // dust and tyre smoke trail
    for (let i = 0; i < 7; i++) { const t = i / 6; fillP(ctx, ellP(px - 150 - i * 40, py + 90 + i * 22 - t * t * 20, 26 - i * 2.5, 19 - i * 2), `rgba(255,255,255,${0.8 - i * 0.1})`); }
    speed(px - 40, py + 20, -0.55, 6, 210, 'rgba(255,255,255,0.8)');
    const hero = layer(x0 => {
      const saved = ctx; ctx = x0; // helpers close over ctx: point them at the layer for a moment
      kart(px, py, -0.55, '#fff2c4', '#ff9a3a', bear, 1.12, false); ctx = saved;
    });
    // light the drift sparks (tier 2: orange) under the rear wheels
    const sg = ctx.createRadialGradient(px - 70, py + 70, 10, px - 70, py + 70, 170); sg.addColorStop(0, 'rgba(255,190,90,0.55)'); sg.addColorStop(1, 'rgba(255,190,90,0)'); ctx.fillStyle = sg; ctx.fillRect(px - 260, py - 120, 380, 380);
    kartShadow(px, py, 1.12);
    sticker(hero, '#ffffff', 7);
    // warm rim light along the top-left edge of the hero
    const rim = layer(x => { x.drawImage(hero, 0, 0); x.globalCompositeOperation = 'destination-out'; x.drawImage(hero, 7, 8); x.globalCompositeOperation = 'source-in'; x.fillStyle = 'rgba(255,236,170,0.75)'; x.fillRect(0, 0, W, H); });
    ctx.drawImage(rim, 0, 0);
    for (let i = 0; i < 22; i++) {
      const wx = i % 2 ? px - 100 : px - 30, wy = i % 2 ? py + 20 : py + 110; // rear wheels after the -0.55 turn
      const a = Math.PI * 0.75 + (r() - 0.5) * 1.6, d = 20 + r() * 80; const x = wx + Math.cos(a) * d, y = wy + Math.sin(a) * d * 0.7;
      ctx.save(); ctx.shadowColor = '#ff9a3a'; ctx.shadowBlur = 16;
      fillP(ctx, polyP(star(x, y, 9 + r() * 9, 3.5, 4, r())), i % 3 === 0 ? '#ffffff' : i % 3 === 1 ? '#ffd24a' : '#ff9a3a'); ctx.restore();
    }
    kart(420, 790, -0.7, '#e8dcff', '#a88aff', witch);
    speed(400, 830, -0.7, 4, 120, 'rgba(255,255,255,0.6)');
    // a jelly bomb dropped on the track
    fillP(ctx, ellP(892, 420, 30, 9), SH);
    const jb = ellP(880, 396, 30, 26); shadeIn(jb, '#ff9ad0', '#e070b0', -6, -6); strokeP(ctx, jb, dk('#ff9ad0'), 5); fillP(ctx, ellP(870, 386, 10, 7), '#fff');
    fillP(ctx, ellP(872, 402, 4, 5), '#7a3a6a'); fillP(ctx, ellP(888, 402, 4, 5), '#7a3a6a');
    // ---------- foreground canopy, out of frame (darker, closer to the camera) ----------
    function canopy(x, y, s) {
      const cr = P(p => { for (const [dx, dy, rr] of [[0, 0, 120], [-110, 30, 80], [100, 40, 90], [-50, -80, 80], [70, -70, 76]]) { p.moveTo(x + (dx + rr) * s, y + dy * s); p.ellipse(x + dx * s, y + dy * s, rr * s, rr * s, 0, 0, 7); } });
      ctx.save(); ctx.translate(30, 40); fillP(ctx, cr, 'rgba(50,40,110,0.25)'); ctx.restore();
      strokeP(ctx, cr, '#2c5a54', 16); fillP(ctx, cr, '#3f8a6a'); ctx.save(); ctx.clip(cr); ctx.translate(-26 * s, -30 * s); fillP(ctx, cr, '#4f9c74'); ctx.restore();
      for (let k = 0; k < 14; k++) { const a = r() * 6.28, d = r() * 120 * s; fillP(ctx, ellP(x + Math.cos(a) * d - 20, y + Math.sin(a) * d - 20, 14 * s, 9 * s, a), 'rgba(140,210,150,0.35)'); }
    }
    canopy(1890, 1070, 1.15); canopy(1010, -30, 0.85);
    // ---------- light: warm sun top-left, cool air bottom-right ----------
    ctx.save(); ctx.globalCompositeOperation = 'soft-light';
    const lg = ctx.createRadialGradient(200, 0, 50, 200, 0, 1500); lg.addColorStop(0, 'rgba(255,220,140,0.75)'); lg.addColorStop(1, 'rgba(255,220,140,0)'); ctx.fillStyle = lg; ctx.fillRect(0, 0, W, H);
    const cg = ctx.createRadialGradient(1900, 1080, 50, 1900, 1080, 1100); cg.addColorStop(0, 'rgba(80,90,200,0.7)'); cg.addColorStop(1, 'rgba(80,90,200,0)'); ctx.fillStyle = cg; ctx.fillRect(0, 0, W, H);
    ctx.restore();
    // ---------- HUD ----------
    const T = (s, x, y, o) => { htext(ctx, s, x + 4, y + 6, Object.assign({ size: 48, weight: 900, fill: 'rgba(60,40,110,0.35)', stroke: 'rgba(60,40,110,0.35)', lw: 12 }, o)); htext(ctx, s, x, y, Object.assign({ size: 48, weight: 900, fill: '#ffffff', stroke: '#7a5ab0', lw: 12 }, o)); };
    const panel = (x, y, w, h, rad, fill, line = '#7a5ab0', lw = 6) => { fillP(ctx, rrP(x + 5, y + 7, w, h, rad), 'rgba(60,40,110,0.25)'); fillP(ctx, rrP(x, y, w, h, rad), fill); fillP(ctx, rrP(x + 8, y + 6, w - 16, Math.min(16, h / 4), 8), 'rgba(255,255,255,0.6)'); strokeP(ctx, rrP(x, y, w, h, rad), line, lw); };
    T('2', 52, 172, { size: 150 }); T('nd', 146, 118, { size: 60 });
    T('LAP 2/3', 52, 238, { size: 44 });
    panel(1606, 40, 274, 70, 35, 'rgba(255,255,255,0.85)');
    htext(ctx, '01:12.48', 1743, 92, { size: 46, weight: 900, fill: '#5a3a8a', align: 'center' });
    // item slot (spinning-box style frame with the held jelly bomb)
    panel(1720, 134, 160, 160, 40, '#fff6fb');
    ctx.save(); ctx.setLineDash([10, 12]); strokeP(ctx, ellP(1800, 216, 62, 62), '#d8c4f0', 5); ctx.restore();
    const hb = ellP(1800, 220, 46, 40); shadeIn(hb, '#ff9ad0', '#e070b0', -8, -8); strokeP(ctx, hb, dk('#ff9ad0'), 6);
    fillP(ctx, ellP(1784, 204, 14, 10), '#fff'); fillP(ctx, ellP(1788, 228, 6, 8), '#7a3a6a'); fillP(ctx, ellP(1814, 228, 6, 8), '#7a3a6a');
    S(rrP(1794, 166, 12, 16, 4), '#ffe46a', 3);
    // minimap
    panel(40, 790, 300, 250, 40, 'rgba(255,255,255,0.9)');
    ctx.save(); ctx.translate(40, 790);
    const mm = P(p => { p.moveTo(60, 190); p.bezierCurveTo(30, 90, 120, 50, 160, 70); p.bezierCurveTo(220, 100, 280, 60, 250, 150); p.bezierCurveTo(230, 210, 120, 220, 60, 190); });
    strokeP(ctx, mm, '#a69cc4', 26); strokeP(ctx, mm, '#d4cde6', 20); strokeP(ctx, mm, '#ffffff', 3);
    ctx.fillStyle = '#5a4a7a'; ctx.fillRect(236, 86, 6, 16);
    for (const [x, y, c] of [[220, 98, '#ff6aa0'], [184, 80, '#3ad0ff'], [70, 120, '#a88aff']]) S(ellP(x, y, 11, 11), c, 4);
    fillP(ctx, ellP(128, 62, 20, 20), 'rgba(255,154,58,0.35)'); S(ellP(128, 62, 13, 13), '#ff9a3a', 4); fillP(ctx, ellP(124, 58, 4, 4), '#fff');
    ctx.restore();
    // position list
    const names = [['1', 'POPPY', '#ff6aa0'], ['2', 'BRAMBLE', '#ff9a3a'], ['3', 'RIBBIT', '#3ad0ff'], ['4', 'HAZEL', '#a88aff']];
    names.forEach(([n, nm, c], i) => {
      const me = i === 1, yy = 290 + i * 64, ww = me ? 280 : 260;
      panel(40, yy, ww, 52, 26, me ? '#fff2c4' : 'rgba(255,255,255,0.85)', me ? '#ff9a3a' : '#a08ad0', me ? 6 : 4);
      S(ellP(70, yy + 26, 16, 16), c, 4); fillP(ctx, ellP(65, yy + 20, 5, 4), 'rgba(255,255,255,0.8)');
      htext(ctx, n + '  ' + nm, 100, yy + 38, { size: 30, weight: 900, fill: '#5a3a8a' });
    });
  }
};
