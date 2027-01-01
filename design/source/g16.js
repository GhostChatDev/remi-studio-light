// 16 Physics puzzle — flat geometric vector: clean flat shapes, no outlines, one soft shadow per object (down-right).
// An invented spring-paddle launcher, a wood/stone/ice fort with grumpy targets, dotted aim arc, ghost of the last try, 3-star UI.
GENRES['16'] = {
  draw(ctx) {
    const r = RNG(1616);
    const C = {
      sky: '#cfe8ef', sky2: '#e4f3f5', sun: '#fff1c9', cloud: '#ffffff',
      hill1: '#b4dccf', hill2: '#93c9b4', hill3: '#79b89c',
      grass: '#6fb36b', grass2: '#5c9f5d', soil: '#4f8a55',
      wood: '#e3a35a', woodD: '#c8843c', woodL: '#f2c07e',
      stone: '#8e9aaf', stoneD: '#6f7c93', stoneL: '#b3bdcd',
      ice: '#bfe9fb', iceD: '#8fd0ee', iceL: '#ffffff',
      metal: '#355070', metalD: '#26405c', metalL: '#4f6d8f',
      hero: '#ffb703', heroD: '#f28c0f', heroL: '#ffd35a',
      foe: '#8a6bd1', foeD: '#6c4fb3', foeL: '#a98ce6',
      ink: '#22304a', white: '#ffffff', gold: '#ffc23d', goldD: '#e6a21f', pale: '#dbe4ea',
    };
    const fill = (path, col) => { ctx.fillStyle = col; ctx.fill(path); };
    // ---------- background (flat) ----------
    ctx.fillStyle = C.sky; ctx.fillRect(0, 0, W, H);
    ctx.fillStyle = C.sky2; ctx.fillRect(0, 0, W, 300);
    // the sun sits low on the right, clear of the title and the HUD; flat rays fan out from it (key light from the upper right)
    const SUNX = 1800, SUNY = 370;
    ctx.save(); ctx.globalAlpha = 0.16; ctx.fillStyle = '#fff6dc';
    for (let i = 0; i < 9; i++) { const a0 = Math.PI * (0.62 + i * 0.075), a1 = a0 + 0.035; ctx.beginPath(); ctx.moveTo(SUNX, SUNY); ctx.lineTo(SUNX + Math.cos(a0) * 2200, SUNY + Math.sin(a0) * 2200); ctx.lineTo(SUNX + Math.cos(a1) * 2200, SUNY + Math.sin(a1) * 2200); ctx.closePath(); ctx.fill(); }
    ctx.restore();
    fill(ellP(SUNX, SUNY, 150, 150), 'rgba(255,241,201,0.35)'); fill(ellP(SUNX, SUNY, 112, 112), 'rgba(255,241,201,0.6)'); fill(ellP(SUNX, SUNY, 80, 80), C.sun);
    for (const [x, y, s] of [[260, 170, 1], [820, 120, 0.8], [1250, 150, 0.5], [1820, 140, 0.9]]) {
      ctx.fillStyle = C.cloud; ctx.beginPath(); ctx.roundRect(x - 120 * s, y, 240 * s, 52 * s, 26 * s); ctx.fill();
      fill(ellP(x - 30 * s, y + 4 * s, 56 * s, 50 * s), C.cloud); fill(ellP(x + 46 * s, y + 14 * s, 40 * s, 36 * s), C.cloud);
    }
    // far, pale ridge (air between us and it)
    fill(polyP([[0, 760], [140, 640], [260, 700], [420, 560], [600, 690], [760, 610], [940, 700], [1100, 590], [1300, 690], [1460, 600], [1640, 700], [1920, 620], [1920, 900], [0, 900]]), '#c6e3e3');
    fill(polyP([[420, 560], [470, 600], [440, 610], [400, 580]]), '#d9eeee'); fill(polyP([[1100, 590], [1150, 630], [1120, 640], [1080, 612]]), '#d9eeee');
    // three hill layers (big circles)
    for (const [x, y, rr] of [[200, 1050, 520], [900, 1120, 560], [1500, 1080, 480], [2050, 1060, 420]]) fill(ellP(x, y, rr, rr * 0.82), C.hill1);
    for (const [x, y, rr] of [[-60, 1080, 420], [620, 1100, 380], [1180, 1110, 420], [1900, 1110, 380]]) fill(ellP(x, y, rr, rr * 0.7), C.hill2);
    // little flat trees on the hills
    for (const [x, y, s] of [[560, 760, 1], [610, 780, 0.7], [1040, 790, 0.9], [1880, 770, 1]]) { ctx.fillStyle = C.hill3; ctx.fillRect(x - 5 * s, y, 10 * s, 60 * s); fill(polyP([[x - 40 * s, y + 20 * s], [x, y - 80 * s], [x + 40 * s, y + 20 * s]]), C.hill3); }
    // ground
    const GY = 880;
    ctx.fillStyle = C.grass; ctx.fillRect(0, GY, W, H - GY);
    ctx.fillStyle = C.grass2; ctx.fillRect(0, GY + 34, W, H - GY);
    ctx.fillStyle = C.soil; ctx.fillRect(0, GY + 120, W, H);
    for (let i = 0; i < 26; i++) { const x = r() * W, y = GY + 50 + r() * 50; fill(rrP(x, y, 30 + r() * 60, 8, 4), C.grass); }
    for (let i = 0; i < 14; i++) { const x = 60 + r() * 1800, y = GY + 140 + r() * 60; fill(ellP(x, y, 18 + r() * 16, 9 + r() * 5), C.grass2); }
    for (let i = 0; i < 18; i++) { const x = 40 + r() * 1840, y = GY + 52 + r() * 70; ctx.fillStyle = C.grass2; ctx.fillRect(x - 2, y - 14, 4, 16); fill(ellP(x, y - 18, 8, 8), i % 3 ? C.white : C.gold); fill(ellP(x, y - 18, 3, 3), C.goldD); }

    // ---------- all solid objects (drawn twice: soft shadow pass, then colour) ----------
    const objs = [];
    const block = (kind, x, y, w, h, rot = 0, crack = false) => objs.push({ kind, x, y, w, h, rot, crack });
    const ball = (kind, x, y, rr, extra) => objs.push({ kind, x, y, rr, extra });
    // fort
    block('stone', 1250, 820, 500, 60);
    block('stone', 1290, 640, 64, 180); block('stone', 1646, 640, 64, 180);
    block('wood', 1270, 608, 460, 32, 0, true);
    block('ice', 1316, 516, 92, 92); block('ice', 1592, 516, 92, 92);
    block('wood', 1296, 484, 408, 32);
    block('wood', 1390, 382, 30, 102); block('wood', 1580, 382, 30, 102);
    block('stone', 1366, 352, 268, 30);
    block('icetri', 1150, 820, 100, 60); // ice ramp
    block('wood', 1772, 800, 80, 80); // crate
    ball('foe', 1500, 780, 40, 'big'); ball('foe', 1500, 446, 36); ball('foe', 1812, 762, 30, 'small');
    block('stone', 1468, 300, 64, 52); // stone cap
    // launcher
    const LX = 330, LY = GY; // base centre on ground
    objs.push({ kind: 'launcher' });
    // waiting shots
    ball('hero', 120, GY - 30, 30, 'wait'); ball('hero', 186, GY - 30, 30, 'wait');
    ball('hero', 414, 598, 36, 'live');

    function drawBlock(o, sh) {
      ctx.save(); ctx.translate(o.x + o.w / 2, o.y + o.h / 2); ctx.rotate(o.rot); ctx.translate(-o.w / 2, -o.h / 2);
      const { w, h } = o;
      if (o.kind === 'icetri') { const p = polyP([[0, h], [w, h], [w, 0]]); if (sh) { fill(p, sh); ctx.restore(); return; } fill(p, C.ice); fill(polyP([[w * 0.55, h * 0.45], [w, 0], [w, h * 0.3], [w * 0.7, h * 0.6]]), C.iceL); fill(polyP([[0, h], [w, h], [w, h - 10]]), C.iceD); ctx.restore(); return; }
      const p = rrP(0, 0, w, h, Math.min(8, h / 4));
      if (sh) { fill(p, sh); ctx.restore(); return; }
      ctx.save(); ctx.clip(p);
      if (o.kind === 'wood') {
        fill(p, C.wood);
        ctx.fillStyle = C.woodD; ctx.fillRect(0, h - Math.max(6, h * 0.16), w, h);
        ctx.fillStyle = C.woodL; ctx.fillRect(0, 0, w, Math.max(5, h * 0.14));
        // grain: long flat strips + knots
        const g = RNG(Math.round(o.x + o.y));
        if (w > h) { for (let i = 0; i < 3; i++) { const y = h * (0.3 + i * 0.18); ctx.fillStyle = C.woodD; ctx.fillRect(10 + g() * 40, y, w * (0.3 + g() * 0.4), 3); } fill(ellP(w * 0.72, h * 0.5, 9, 5), C.woodD); }
        else { for (let i = 0; i < 3; i++) { const x = w * (0.25 + i * 0.25); ctx.fillStyle = C.woodD; ctx.fillRect(x, 10 + g() * 20, 3, h * (0.4 + g() * 0.3)); } }
        if (w === h) { ctx.fillStyle = C.woodD; ctx.save(); ctx.translate(w / 2, h / 2); ctx.rotate(Math.PI / 4); ctx.fillRect(-w * 0.7, -5, w * 1.4, 10); ctx.rotate(Math.PI / 2); ctx.fillRect(-w * 0.7, -5, w * 1.4, 10); ctx.restore(); }
        if (o.crack) fill(polyP([[w * 0.46, 0], [w * 0.5, h * 0.42], [w * 0.47, h * 0.62], [w * 0.52, h], [w * 0.55, h], [w * 0.51, h * 0.6], [w * 0.54, h * 0.4], [w * 0.5, 0]]), C.ink);
      } else if (o.kind === 'stone') {
        fill(p, C.stone);
        // flat facets
        fill(polyP([[w, 0], [w * 0.58, 0], [w * 0.7, h * 0.55], [w, h * 0.4]]), C.stoneL);
        fill(polyP([[0, h], [w * 0.45, h], [w * 0.3, h * 0.45], [0, h * 0.6]]), C.stoneD);
        // cracks and chips
        ctx.fillStyle = C.stoneD; const gc = RNG(Math.round(o.x + o.w));
        for (let i = 0; i < Math.max(1, w / 160); i++) { const cx0 = 12 + gc() * (w - 24); fill(polyP([[cx0, 0], [cx0 + 6, h * 0.3], [cx0 + 1, h * 0.5], [cx0 + 5, h * 0.75], [cx0 + 2, h * 0.75], [cx0 - 2, h * 0.5], [cx0 + 2, h * 0.3], [cx0 - 3, 0]]), C.stoneD); }
        const g = RNG(Math.round(o.x * 3 + o.y));
        for (let i = 0; i < Math.max(2, w / 90); i++) { const x = g() * w, y = h * (0.3 + g() * 0.5); fill(ellP(x, y, 6 + g() * 6, 4 + g() * 3), C.stoneD); }
      } else if (o.kind === 'ice') {
        ctx.globalAlpha = 0.92; fill(p, C.ice); ctx.globalAlpha = 1;
        fill(polyP([[w * 0.15, h], [w * 0.55, 0], [w * 0.75, 0], [w * 0.35, h]]), 'rgba(255,255,255,0.7)');
        fill(polyP([[w * 0.62, h], [w * 0.88, 0], [w * 0.95, 0], [w * 0.69, h]]), 'rgba(255,255,255,0.55)');
        ctx.fillStyle = C.iceD; ctx.fillRect(0, h - 10, w, 10); ctx.fillRect(0, 0, 10, h); ctx.fillStyle = C.iceL; ctx.fillRect(w - 6, 0, 6, h);
      }
      ctx.restore(); ctx.restore();
    }
    function drawBall(o, sh) {
      const { x, y, rr } = o;
      if (sh) { fill(ellP(x, y, rr, rr), sh); return; }
      if (o.kind === 'hero') {
        fill(ellP(x, y, rr, rr), C.hero);
        ctx.save(); ctx.clip(ellP(x, y, rr, rr)); fill(ellP(x - rr * 0.45, y + rr * 0.45, rr, rr), C.heroD); ctx.restore();
        fill(ellP(x + rr * 0.42, y - rr * 0.48, rr * 0.26, rr * 0.16, 0.6), C.heroL);
        // face + a little antenna sprout
        fill(ellP(x + rr * 0.15, y - rr * 0.05, rr * 0.18, rr * 0.22), C.white); fill(ellP(x + rr * 0.5, y - rr * 0.05, rr * 0.16, rr * 0.2), C.white);
        fill(ellP(x + rr * 0.2, y - rr * 0.02, rr * 0.09, rr * 0.11), C.ink); fill(ellP(x + rr * 0.54, y - rr * 0.02, rr * 0.08, rr * 0.1), C.ink);
        fill(rrP(x + rr * 0.1, y - rr * 0.42, rr * 0.5, rr * 0.1, 3), C.heroD);
        if (o.extra === 'live') fill(P(p => { p.moveTo(x + rr * 0.15, y + rr * 0.35); p.quadraticCurveTo(x + rr * 0.35, y + rr * 0.55, x + rr * 0.6, y + rr * 0.32); p.lineTo(x + rr * 0.15, y + rr * 0.35); }), C.ink);
        ctx.fillStyle = C.grass2; ctx.fillRect(x - 3, y - rr - 16, 6, 18); fill(ellP(x + 9, y - rr - 16, 11, 6, -0.4), C.grass);
      } else {
        // grumpy target blob: flat dome with belly + frown
        const p = P(q => { q.moveTo(x - rr, y + rr * 0.95); q.bezierCurveTo(x - rr * 1.1, y - rr * 1.1, x + rr * 1.1, y - rr * 1.1, x + rr, y + rr * 0.95); q.closePath(); });
        fill(p, C.foe); ctx.save(); ctx.clip(p); fill(ellP(x - rr * 0.6, y + rr * 0.5, rr * 0.9, rr), C.foeD); ctx.restore();
        ctx.save(); ctx.clip(p); ctx.globalAlpha = 0.7; fill(ellP(x + rr * 1.05, y - rr * 0.1, rr * 0.3, rr * 0.9), '#c9b6f2'); ctx.restore();
        fill(ellP(x - rr * 0.1, y + rr * 0.45, rr * 0.5, rr * 0.35), C.foeL);
        fill(ellP(x - rr * 0.38, y - rr * 0.15, rr * 0.2, rr * 0.2), C.white); fill(ellP(x + rr * 0.22, y - rr * 0.15, rr * 0.2, rr * 0.2), C.white);
        fill(ellP(x - rr * 0.45, y - rr * 0.1, rr * 0.1, rr * 0.1), C.ink); fill(ellP(x + rr * 0.15, y - rr * 0.1, rr * 0.1, rr * 0.1), C.ink);
        fill(polyP([[x - rr * 0.65, y - rr * 0.48], [x - rr * 0.15, y - rr * 0.3], [x - rr * 0.15, y - rr * 0.38], [x - rr * 0.6, y - rr * 0.58]]), C.ink);
        fill(polyP([[x + rr * 0.45, y - rr * 0.48], [x - rr * 0.0, y - rr * 0.3], [x - rr * 0.0, y - rr * 0.38], [x + rr * 0.4, y - rr * 0.58]]), C.ink);
        fill(rrP(x - rr * 0.32, y + rr * 0.12, rr * 0.5, rr * 0.09, 3), C.ink);
        if (false) fill(polyP([[x - rr * 0.5, y - rr * 0.78], [x - rr * 0.3, y - rr * 1.15], [x - rr * 0.05, y - rr * 0.82]]), C.foeD);
      }
    }
    function drawLauncher(sh) {
      const col = c => sh || c;
      // power arc (behind)
      if (!sh) {
        ctx.save(); ctx.lineCap = 'round'; ctx.lineWidth = 14; ctx.strokeStyle = 'rgba(34,48,74,0.12)'; ctx.beginPath(); ctx.arc(LX, LY - 120, 150, -Math.PI * 0.92, -Math.PI * 0.08); ctx.stroke();
        ctx.strokeStyle = C.heroD; ctx.beginPath(); ctx.arc(LX, LY - 120, 150, -Math.PI * 0.92, -Math.PI * 0.92 + Math.PI * 0.84 * 0.82); ctx.stroke(); ctx.restore();
      }
      // cart base with two wheels
      fill(rrP(LX - 110, LY - 86, 220, 60, 14), col(C.metal));
      if (!sh) { ctx.fillStyle = C.metalL; ctx.fillRect(LX - 96, LY - 86, 192, 12); }
      for (const dx of [-70, 70]) { fill(ellP(LX + dx, LY - 26, 30, 30), col(C.metalD)); if (!sh) fill(ellP(LX + dx, LY - 26, 11, 11), C.pale); }
      // pivot block + coil spring
      fill(polyP([[LX - 40, LY - 86], [LX + 40, LY - 86], [LX + 14, LY - 150], [LX - 14, LY - 150]]), col(C.metalL));
      if (!sh) {
        ctx.save(); ctx.lineWidth = 9; ctx.lineCap = 'round'; ctx.lineJoin = 'round'; ctx.strokeStyle = C.gold; ctx.beginPath();
        for (let i = 0; i <= 9; i++) { const t = i / 9, y = LY - 88 - t * 96, x = LX + 72 + (i === 0 || i === 9 ? 0 : (i % 2 ? -16 : 16)); i ? ctx.lineTo(x, y) : ctx.moveTo(x, y); } ctx.stroke(); ctx.restore();
      }
      // paddle arm tilted ~38 deg, with a cup at the end
      ctx.save(); ctx.translate(LX, LY - 146); ctx.rotate(-0.66);
      fill(rrP(-30, -14, 170, 28, 10), col(C.wood)); if (!sh) { ctx.fillStyle = C.woodD; ctx.fillRect(-20, 6, 150, 8); }
      fill(P(p => { p.moveTo(192, -40); p.arc(150, -40, 42, 0, Math.PI); p.closePath(); }), col(C.woodD));
      ctx.restore();
      fill(ellP(LX, LY - 146, 16, 16), col(C.metalD)); if (!sh) fill(ellP(LX, LY - 146, 6, 6), C.pale);
    }
    function drawAll(sh) {
      for (const o of objs) {
        if (o.kind === 'launcher') drawLauncher(sh);
        else if (o.rr) drawBall(o, sh); else drawBlock(o, sh);
      }
    }
    // soft single shadow: one blurred, offset copy of everything
    ctx.save(); ctx.filter = 'blur(10px)'; ctx.globalAlpha = 0.24; ctx.translate(-18, 12); drawAll('#1d3050'); ctx.restore();
    // contact shadows on the ground
    for (const [x, rx] of [[1500, 280], [1812, 60], [330, 130], [120, 32], [186, 32], [1200, 60]]) { ctx.save(); ctx.filter = 'blur(6px)'; fill(ellP(x - 14, GY + 4, rx, 10), 'rgba(29,48,80,0.22)'); ctx.restore(); }

    // ---------- ghost of the last try (dashed, faded) ----------
    const SX0 = 414, SY0 = 598;
    const gy = x => 0.0011947 * (x - 800) ** 2 + 420;
    ctx.save(); ctx.globalAlpha = 0.55;
    for (let x = SX0 + 50; x < 1250; x += 34) fill(rrP(x - 9, gy(x) - 3, 18, 6, 3), C.white);
    for (let k = 1; k < 6; k++) { const t = k / 6, x = 1252 - t * 150, y = 700 - Math.sin(t * Math.PI) * 60 + t * 146; fill(rrP(x - 7, y - 3, 14, 6, 3), C.white); }
    ctx.globalAlpha = 0.4; fill(ellP(1096, 846, 34, 34), C.white);
    ctx.globalAlpha = 0.5; for (const a of [2.4, 3.1, 3.8]) fill(capP(1252 + Math.cos(a) * 22, 700 + Math.sin(a) * 22, 1252 + Math.cos(a) * 40, 700 + Math.sin(a) * 40, 4), C.white);
    ctx.restore();
    fill(rrP(1030, 756, 132, 38, 19), 'rgba(34,48,74,0.55)');
    htext(ctx, 'LAST TRY', 1096, 783, { size: 20, weight: 800, fill: C.white, align: 'center' });

    // ---------- objects ----------
    drawAll(null);

    // ---------- dotted aim arc (this shot) ----------
    const ay = x => 0.000888 * (x - 1040) ** 2 + 250;
    let k = 0;
    for (let x = SX0 + 62; x < 1330; x += 46, k++) { const rr = Math.max(5, 12 - k * 0.36); fill(ellP(x, ay(x), rr, rr), C.white); }

    // ---------- life: tufts at the fort base, chips knocked off, drifting leaves, two birds ----------
    for (const [x0, n] of [[1258, 7], [1700, 4], [1780, 3], [250, 5], [1150, 3]]) for (let i = 0; i < n; i++) { const x = x0 + i * 13 + (i % 2) * 4, hh = 14 + (i % 3) * 7; fill(polyP([[x - 5, GY + 2], [x + 2 - (i % 2) * 6, GY - hh], [x + 5, GY + 2]]), i % 2 ? C.grass : C.grass2); }
    fill(rrP(1252, 816, 120, 8, 4), '#7fb77a'); fill(ellP(1280, 816, 18, 6), '#7fb77a'); // moss on the stone base
    for (const [x, y, s2] of [[1236, 864, 10], [1222, 872, 7], [1760, 872, 8], [1740, 868, 6]]) fill(polyP([[x - s2, y + s2 * 0.5], [x - s2 * 0.2, y - s2 * 0.7], [x + s2, y - s2 * 0.2], [x + s2 * 0.6, y + s2 * 0.6]]), C.stoneD);
    for (const [x, y, a, col] of [[1010, 640, 0.6, C.grass], [1140, 560, -0.8, C.hill3], [880, 720, 1.4, C.grass2], [1720, 280, 0.3, C.grass]]) { ctx.save(); ctx.translate(x, y); ctx.rotate(a); fill(ellP(0, 0, 14, 6), col); ctx.fillStyle = C.grass2; ctx.fillRect(-12, -1, 24, 2); ctx.restore(); }
    for (const [x, y, s2] of [[1130, 200, 1], [1180, 230, 0.75]]) { ctx.save(); ctx.strokeStyle = 'rgba(34,48,74,0.55)'; ctx.lineWidth = 4 * s2; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(x - 18 * s2, y - 4 * s2); ctx.quadraticCurveTo(x - 8 * s2, y - 12 * s2, x, y); ctx.quadraticCurveTo(x + 8 * s2, y - 12 * s2, x + 18 * s2, y - 4 * s2); ctx.stroke(); ctx.restore(); }
    // ---------- foreground: dark leafy bushes partly out of frame (frame the scene) ----------
    const fg = '#3f7a4f', fg2 = '#346b44';
    for (const [x, y, rr] of [[-20, 1060, 110], [70, 1090, 90], [160, 1110, 70], [1960, 1050, 120], [1850, 1090, 90], [1760, 1120, 60]]) fill(ellP(x, y, rr, rr * 0.8), fg);
    for (const [x, y, rr] of [[30, 1010, 46], [1890, 1000, 52], [-10, 980, 40]]) fill(ellP(x, y, rr, rr * 0.85), fg2);
    for (let i = 0; i < 12; i++) { const left = i < 6, x = left ? 20 + i * 34 : 1900 - (i - 6) * 34, hh = 50 + (i % 3) * 26; fill(polyP([[x - 9, 1080], [x + (left ? 14 : -14), 1080 - hh], [x + 9, 1080]]), i % 2 ? fg : fg2); }
    // ---------- HUD ----------
    // pause + retry buttons
    for (const bx of [92, 196]) { fill(ellP(bx + 4, 96, 46, 46), 'rgba(29,43,69,0.15)'); fill(ellP(bx, 90, 46, 46), C.white); }
    fill(rrP(76, 68, 12, 44, 5), C.ink); fill(rrP(96, 68, 12, 44, 5), C.ink);
    ctx.save(); ctx.strokeStyle = C.ink; ctx.lineWidth = 11; ctx.lineCap = 'round'; ctx.beginPath(); ctx.arc(196, 92, 21, -0.4, Math.PI * 1.45); ctx.stroke(); ctx.restore();
    fill(polyP([[212, 58], [226, 84], [198, 82]]), C.ink);
    htext(ctx, 'LEVEL 3-7', 270, 76, { size: 24, weight: 800, fill: 'rgba(34,48,74,0.6)' });
    htext(ctx, 'Tumble Ridge', 270, 122, { size: 46, weight: 800, fill: C.ink });
    // targets left
    fill(rrP(820, 52, 280, 76, 38), C.white);
    for (let i = 0; i < 3; i++) { const x = 872 + i * 50, y = 96; fill(P(q => { q.moveTo(x - 20, y + 16); q.bezierCurveTo(x - 22, y - 24, x + 22, y - 24, x + 20, y + 16); q.closePath(); }), C.foe); fill(ellP(x - 7, y - 2, 4, 4), C.white); fill(ellP(x + 6, y - 2, 4, 4), C.white); }
    htext(ctx, 'x3', 1040, 106, { size: 36, weight: 800, fill: C.ink });
    // score + stars card
    fill(rrP(1346, 44, 540, 166, 28), 'rgba(29,43,69,0.12)'); fill(rrP(1340, 36, 540, 166, 28), C.white);
    const stars = [[1424, 104, 38, C.gold], [1514, 94, 44, C.gold], [1604, 104, 38, C.pale]];
    for (const [x, y, rr, col] of stars) { fill(polyP(star(x, y, rr, rr * 0.48)), col); if (col === C.gold) fill(polyP([[x, y - rr], [x + rr * 0.28, y - rr * 0.15], [x, y]]), '#ffd56e'); }
    htext(ctx, 'SCORE', 1852, 84, { size: 22, weight: 800, fill: 'rgba(34,48,74,0.6)', align: 'right' });
    htext(ctx, '12 400', 1852, 140, { size: 52, weight: 800, fill: C.ink, align: 'right' });
    fill(rrP(1380, 166, 460, 14, 7), C.pale); fill(rrP(1380, 166, 460 * 0.71, 14, 7), C.goldD);
    for (const t of [0.33, 0.66, 0.96]) fill(ellP(1380 + 460 * t, 173, 9, 9), t < 0.71 ? C.goldD : C.stone);
    // shots left
    fill(rrP(86, 776, 136, 44, 22), C.white); htext(ctx, '3 LEFT', 154, 807, { size: 24, weight: 800, fill: C.ink, align: 'center' });
    // angle / power readout
    fill(rrP(176, 470, 220, 50, 25), C.ink);
    htext(ctx, '38°', 222, 505, { size: 28, weight: 800, fill: C.white, align: 'center' });
    fill(ellP(268, 495, 4, 4), 'rgba(255,255,255,0.5)');
    htext(ctx, '82%', 330, 505, { size: 28, weight: 800, fill: C.hero, align: 'center' });
  }
};
