// Style 11 Pre-rendered 3D sprites (Blender bake look). One fixed orthographic camera, one fixed key light from the top-left,
// every volume shaded in 3 flat bands with softened band edges, a small specular, soft contact shadows, no outlines.
GENRES['11'] = {
  draw(main) {
    let ctx = main; // drawing target; characters are drawn on their own layer so they can get rim light
    const layer = () => { const c = document.createElement('canvas'); c.width = W; c.height = H; return c; };
    // rim light from a layer: the edge facing (-dx,-dy) gets colour col
    const rimOf = (src, dx, dy, col, a, blur = 0.8) => { const c = layer(), x = c.getContext('2d'); x.drawImage(src, 0, 0); x.globalCompositeOperation = 'destination-out'; x.drawImage(src, dx, dy); x.globalCompositeOperation = 'source-in'; x.fillStyle = col; x.fillRect(0, 0, W, H); main.save(); main.globalAlpha = a; main.filter = `blur(${blur}px)`; main.drawImage(c, 0, 0); main.restore(); };
    const r = RNG(1111);
    const LN = Math.hypot(0.45, 0.89), LX = -0.45 / LN, LY = -0.89 / LN; // key light direction (toward the light)
    const B = (path, ramp, d1, d2, spec) => band3(ctx, path, ramp[0], ramp[1], ramp[2], d1, d2, spec ? [ramp[3] || '#ffffff', ...spec] : null, 1.4);
    const shadow = (x, y, rx, ry, a = 0.45) => { ctx.save(); ctx.filter = 'blur(7px)'; fillP(ctx, ellP(x, y, rx, ry), `rgba(15,12,30,${a})`); ctx.restore(); };
    const bloom = (x, y, rad, col, a) => { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createRadialGradient(x, y, 0, x, y, rad); g.addColorStop(0, rgba(col, a)); g.addColorStop(1, rgba(col, 0)); ctx.fillStyle = g; ctx.fillRect(x - rad, y - rad, rad * 2, rad * 2); ctx.restore(); };
    // terrain rendered from a height function: 3 bands from the surface normal against the key light (+ a depth band), soft edges
    // terrain rendered from a height function: bands run parallel to the surface (a rounded volume); the lit band is thicker
    // where the slope faces the key light, so the 3 bands read as 3D shading, with softened edges
    function terrain(f, ramp, lightK = 260, midT = 50, darkFrom = 0) {
      const c = document.createElement('canvas'); c.width = W; c.height = H; const x2 = c.getContext('2d');
      let sm = null;
      for (let x = -2; x < W + 2; x += 2) {
        const y = f(x), s = (f(x + 6) - f(x - 6)) / 12, n = Math.hypot(s, 1), dot = (s * LX - LY) / n; // normal (s,-1)/n . light
        sm = sm === null ? dot : sm * 0.8 + dot * 0.2;
        const lt = Math.max(4, (sm - 0.62) * lightK), mt = lt + midT;
        x2.fillStyle = ramp[0]; x2.fillRect(x, y, 2, H - y);
        x2.fillStyle = ramp[1]; x2.fillRect(x, y, 2, darkFrom ? Math.max(mt, darkFrom) : mt);
        x2.fillStyle = ramp[2]; x2.fillRect(x, y, 2, lt);
      }
      ctx.save(); ctx.filter = 'blur(1.6px)'; ctx.drawImage(c, 0, 0); ctx.restore();
    }

    // ---------- sky (rendered world background: smooth gradient) ----------
    vgradFill(ctx, 0, 0, W, H, [[0, '#151b44'], [0.3, '#2c2a62'], [0.5, '#5a3f7c'], [0.62, '#b8707c'], [0.72, '#eaa07a'], [1, '#eaa07a']]);
    for (let i = 0; i < 110; i++) { const x = r() * W, y = r() * 460, a = 0.25 + r() * 0.6; ctx.fillStyle = `rgba(255,250,240,${a})`; ctx.fillRect(x, y, 2, 2); }
    for (const [x, y] of [[620, 110], [980, 70], [1220, 180], [1700, 90], [520, 300], [1400, 290], [140, 420]]) { bloom(x, y, 14, '#ffffff', 0.6); fillP(ctx, ellP(x, y, 2.5, 2.5), '#fff'); }
    // moon: a rendered sphere in 3 bands, craters as small inverted bands
    const mx = 320, my = 210, mr = 92;
    bloom(mx, my, 240, '#ffe6c0', 0.18);
    B(ellP(mx, my, mr, mr), ['#9a8e9c', '#d8cfc8', '#fff6e6'], 26, 70);
    for (const [dx, dy, cr] of [[-30, -22, 16], [24, 14, 12], [-8, 40, 10], [40, -36, 8], [-48, 22, 7]]) {
      ctx.save(); ctx.globalAlpha = 0.8; band3(ctx, ellP(mx + dx, my + dy, cr, cr), '#f4ead8', '#c8bcb8', '#a89ca4', cr * 0.3, cr * 0.8, null, 0.8); ctx.restore();
    }

    // ---------- distant hills: 3 layers, flatter bands and bluer with distance (atmospheric perspective) ----------
    const ridge = (base, amp, f1, f2, ph) => x => base - Math.abs(Math.sin(x * f1 + ph)) * amp * 0.9 - (1 - Math.cos(x * f1 * 2 + ph)) * amp * 0.12 - Math.sin(x * f2 + ph * 2) * amp * 0.25;
    terrain(ridge(600, 110, 0.0042, 0.013, 0.4), ['#6a5a8a', '#80689a', '#9a7aa8'], 160, 40);
    terrain(ridge(665, 90, 0.0058, 0.017, 1.7), ['#3e4a6e', '#52607e', '#6c7890'], 160, 40);
    terrain(ridge(735, 70, 0.0035, 0.021, 2.9), ['#24384a', '#33505a', '#4a6a66'], 160, 40);
    // baked low trees on the near ridge
    const nr = ridge(735, 70, 0.0035, 0.021, 2.9);
    for (const x of [150, 210, 520, 1080, 1140, 1700, 1760, 1810]) { const y = nr(x) + 8, s = 0.8 + r() * 0.5; B(ellP(x, y - 22 * s, 18 * s, 26 * s), ['#1c2e3a', '#2a4a4a', '#3e6458'], 6 * s, 14 * s); }

    // ---------- main hill ----------
    const g = x => 812 + 0.00011 * (x - 720) ** 2 - (x > 1300 ? 0.00025 * (x - 1300) ** 2 * Math.max(0, 1 - (x - 1300) / 900) : 0);
    terrain(g, ['#26473e', '#3f714c', '#76a868'], 420, 90, 150);
    // grass clumps: tiny rendered blobs along the crest (3 bands each)
    for (let x = 30; x < W; x += 70 + r() * 90) { for (let k = 0; k < 3; k++) { const xx = x + (k - 1) * 12 + (r() - 0.5) * 6, y = g(xx) + 6 + r() * 6, s = 0.5 + r() * 0.5 + (k === 1 ? 0.3 : 0); B(ellP(xx, y - 6 * s, 12 * s, 10 * s), ['#2a5030', '#4a8444', '#9ccc78'], 3 * s, 8 * s); } }
    for (let i = 0; i < 26; i++) { const x = r() * W, y = g(x) + 40 + r() * 200, s = 0.6 + r() * 0.6; B(ellP(x, y, 16 * s, 7 * s), ['#284a30', '#3e7240', '#6aa458'], 3 * s, 7 * s); }

    // ---------- ruined tower: a rendered cylinder of stone courses ----------
    const tx = 1440, tw = 190, tb = g(tx + tw / 2) + 10, tt = 380;
    const top = [[tx, tt + 70], [tx + 28, tt + 40], [tx + 28, tt + 10], [tx + 62, tt + 10], [tx + 62, tt + 46], [tx + 92, tt + 46], [tx + 110, tt + 90], [tx + 128, tt + 64], [tx + 150, tt + 120], [tx + tw, tt + 150]];
    const tPath = polyP([[tx, tb], ...top, [tx + tw, tb]]);
    shadow(tx + tw / 2 + 30, tb + 2, 170, 18, 0.5);
    const SD = '#5a5362', SM = '#8e8590', SL = '#cbc2c0';
    ctx.save(); ctx.clip(tPath);
    // cylinder bands: lit left, mid centre, dark right
    const cyl = document.createElement('canvas'); cyl.width = W; cyl.height = H; const cx2 = cyl.getContext('2d');
    cx2.fillStyle = SL; cx2.fillRect(tx, tt, tw * 0.42, tb - tt); cx2.fillStyle = SM; cx2.fillRect(tx + tw * 0.42, tt, tw * 0.36, tb - tt); cx2.fillStyle = SD; cx2.fillRect(tx + tw * 0.78, tt, tw * 0.22 + 4, tb - tt);
    ctx.filter = 'blur(2px)'; ctx.drawImage(cyl, 0, 0); ctx.filter = 'none';
    // stone courses: each block bevelled (light top edge, dark bottom edge), staggered
    for (let y = tb - 30, row = 0; y > tt - 30; y -= 30, row++) {
      ctx.fillStyle = 'rgba(30,24,40,0.55)'; ctx.fillRect(tx, y + 27, tw, 3);
      ctx.fillStyle = 'rgba(255,248,235,0.25)'; ctx.fillRect(tx, y, tw, 2);
      for (let x = tx + (row % 2 ? 22 : 52); x < tx + tw; x += 60) { ctx.fillStyle = 'rgba(30,24,40,0.45)'; ctx.fillRect(x, y, 3, 27); ctx.fillStyle = 'rgba(255,248,235,0.18)'; ctx.fillRect(x + 3, y, 2, 27); }
    }
    // cracks (dark cut with a lit lip) and chipped corners
    for (const ck of [[[tx + 124, tt + 150], [tx + 114, tt + 188], [tx + 126, tt + 214], [tx + 116, tt + 252], [tx + 122, tt + 270]], [[tx + 26, tb - 210], [tx + 40, tb - 176], [tx + 32, tb - 142], [tx + 44, tb - 120]], [[tx + 168, tt + 330], [tx + 158, tt + 362], [tx + 170, tt + 392]]]) {
      strokeP(ctx, polyP(ck, false), 'rgba(25,20,35,0.75)', 3); ctx.save(); ctx.translate(-2, -1); strokeP(ctx, polyP(ck, false), 'rgba(255,248,235,0.3)', 1.5); ctx.restore(); }
    for (const [x, y] of [[tx, tt + 240], [tx, tb - 300], [tx + tw - 10, tt + 300]]) fillP(ctx, polyP([[x, y], [x + 12, y + 4], [x + 6, y + 18], [x, y + 22]]), 'rgba(30,24,40,0.5)');
    // ambient occlusion at the base and moss
    const ao = ctx.createLinearGradient(0, tb - 90, 0, tb); ao.addColorStop(0, 'rgba(20,30,20,0)'); ao.addColorStop(1, 'rgba(20,30,20,0.55)'); ctx.fillStyle = ao; ctx.fillRect(tx, tb - 90, tw, 90);
    for (const [x, y, s] of [[tx + 20, tb - 30, 1], [tx + 60, tb - 14, 0.8], [tx + 150, tb - 40, 0.9], [tx + 14, tt + 120, 0.7]]) B(ellP(x, y, 26 * s, 14 * s), ['#2f4a2e', '#4c7040', '#7ea060'], 5 * s, 12 * s);
    ctx.restore();
    // broken top: upward faces catch the key light
    for (let i = 0; i < top.length - 1; i++) { const [x1, y1] = top[i], [x2, y2] = top[i + 1]; if (Math.abs(y2 - y1) < 12 || (x2 - x1) > Math.abs(y2 - y1)) { ctx.save(); ctx.filter = 'blur(0.8px)'; ctx.strokeStyle = '#f2ebe2'; ctx.lineWidth = 4; ctx.beginPath(); ctx.moveTo(x1, y1 + 2); ctx.lineTo(x2, y2 + 2); ctx.stroke(); ctx.restore(); } }
    // recessed windows (inner wall shaded, sill lit), one with warm light inside
    const win = (x, y, w, h) => P(p => { p.moveTo(x, y + h); p.lineTo(x, y + w / 2); p.arc(x + w / 2, y + w / 2, w / 2, Math.PI, 0); p.lineTo(x + w, y + h); p.closePath(); });
    const recess = (x, y, w, h, inner) => { fillP(ctx, win(x, y, w, h), '#2a2230'); ctx.save(); ctx.clip(win(x, y, w, h)); fillP(ctx, win(x + 7, y + 6, w - 7, h - 6), inner); ctx.restore(); fillP(ctx, rrP(x - 4, y + h - 2, w + 8, 7, 2), SL); fillP(ctx, rrP(x - 4, y + h + 4, w + 8, 3, 1), SD); };
    recess(tx + 74, tt + 220, 42, 72, '#ffcf6a'); bloom(tx + 98, tt + 262, 110, '#ffb050', 0.35);
    recess(tx + 40, tt + 400, 30, 52, '#3a3042');
    recess(tx + 108, tb - 112, 56, 112, '#3a3042');
    // fallen blocks: little rendered cubes
    const cube = (x, y, s, a) => { ctx.save(); ctx.translate(x, y); ctx.rotate(a); fillP(ctx, polyP([[0, 0], [s, 0], [s + s * 0.35, -s * 0.3], [s * 0.35, -s * 0.3]]), SL); fillP(ctx, polyP([[0, 0], [s, 0], [s, s * 0.7], [0, s * 0.7]]), SM); fillP(ctx, polyP([[s, 0], [s + s * 0.35, -s * 0.3], [s + s * 0.35, s * 0.4], [s, s * 0.7]]), SD); ctx.restore(); };
    for (const [x, y, s, a] of [[tx - 64, tb - 18, 34, -0.1], [tx + tw + 16, tb - 14, 30, 0.12], [tx - 112, tb - 6, 22, 0.05]]) { shadow(x + s * 0.7, y + s * 0.75, s * 0.9, 6, 0.5); cube(x, y, s, a); }

    // ---------- key light = the lantern (warm), fill = the moon (cool) ----------
    const wx = 768, wy = g(wx) - 2, K = 1.4;            // wanderer feet and scale (about 336 px tall)
    const LAX = wx + 72 * K, LAY = wy - 100 * K;          // lantern centre on screen
    const fx = 1010, fy = g(fx) - 2, KF = 1.35;         // fox feet and scale
    // warm pool of lantern light on the grass (falls off with distance)
    ctx.save(); ctx.translate(LAX, wy + 6); ctx.scale(1, 0.3); ctx.globalCompositeOperation = 'lighter';
    let pg = ctx.createRadialGradient(0, 0, 0, 0, 0, 480); pg.addColorStop(0, 'rgba(255,180,90,0.40)'); pg.addColorStop(0.35, 'rgba(255,150,70,0.17)'); pg.addColorStop(1, 'rgba(255,140,60,0)');
    ctx.fillStyle = pg; ctx.fillRect(-480, -480, 960, 960); ctx.restore();

    // ---------- fireflies: small emissive spheres with bloom (fewer, dimmer away from the hero) ----------
    for (const [x, y, s, a] of [[560, 600, 0.9, 0.5], [1150, 520, 1, 0.55], [1230, 660, 0.8, 0.45], [1660, 620, 0.9, 0.5], [1780, 520, 0.7, 0.35], [400, 560, 0.7, 0.35], [1100, 400, 0.6, 0.3], [600, 440, 0.6, 0.3], [960, 560, 0.8, 0.5]]) {
      bloom(x, y, 22 * s, '#ffe080', a); B(ellP(x, y, 4.5 * s, 4.5 * s), ['#e0a020', '#ffe070', '#fffbe0'], 1.5 * s, 3 * s);
    }

    // ---------- wanderer (baked: every part a 3-band volume), drawn on its own layer ----------
    const CL = ['#173a4a', '#2a6878', '#5eaab4', '#e6fbff'], HD = ['#1b4252', '#32788a', '#6cbcc4', '#e6fbff'], PANTS = ['#2a2436', '#463c56', '#6a5e7a'], BOOT = ['#2e1c16', '#5a3828', '#8a5a40', '#f0d8c0'];
    const SKIN = ['#a8705a', '#d8a080', '#f4cfae', '#fff2e0'], SCARF = ['#7a2a1a', '#c0482a', '#f08a52', '#fff0e0'], LEATHER = ['#3a2416', '#6a4228', '#a06a40', '#f0d8b8'];
    // cast shadows: the lantern sits on the right, so the long shadow falls to the left; a tight contact shadow under the feet
    shadow(wx - 120, wy + 6, 150, 12, 0.32);
    shadow(wx + 6, wy + 2, 92 * K * 0.85, 12, 0.6);
    const wl = layer(); ctx = wl.getContext('2d');
    ctx.translate(wx, wy); ctx.scale(K, K); ctx.translate(-wx, -wy);
    // walking stick (wood: dark core, lit edge, grain marks)
    ctx.save(); ctx.lineCap = 'round'; ctx.strokeStyle = '#3a2418'; ctx.lineWidth = 8; ctx.beginPath(); ctx.moveTo(wx - 36, wy - 150); ctx.lineTo(wx - 70, wy); ctx.stroke(); ctx.strokeStyle = '#9a6a44'; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(wx - 38, wy - 150); ctx.lineTo(wx - 72, wy - 4); ctx.stroke();
    ctx.strokeStyle = '#2a180e'; ctx.lineWidth = 1.5; for (const t of [0.25, 0.5, 0.72]) { const x = wx - 36 - 34 * t, y = wy - 150 + 150 * t; ctx.beginPath(); ctx.moveTo(x - 3, y); ctx.lineTo(x + 3, y + 2); ctx.stroke(); } ctx.restore();
    B(capP(wx - 8, wy - 70, wx - 34, wy - 6, 11, 9), PANTS, 4, 10); B(rrP(wx - 54, wy - 12, 34, 14, 7), BOOT, 3, 7, [wx - 46, wy - 9, 5, 2]);
    B(capP(wx + 8, wy - 70, wx + 30, wy - 8, 11, 9), PANTS, 4, 10); B(rrP(wx + 22, wy - 14, 38, 14, 7), BOOT, 3, 7, [wx + 32, wy - 11, 5, 2]);
    const cloak = blobP([[wx - 6, wy - 178], [wx + 30, wy - 160], [wx + 40, wy - 110], [wx + 42, wy - 66], [wx + 10, wy - 58], [wx - 40, wy - 54], [wx - 62, wy - 66], [wx - 52, wy - 120], [wx - 34, wy - 168]]);
    B(cloak, CL, 14, 40);
    // cloth folds: soft creases from the shoulder down to the hem, a patch, a stitched hem
    ctx.save(); ctx.clip(cloak); ctx.filter = 'blur(2.5px)';
    for (const [x1, y1, x2, y2, x3, y3, w] of [[-12, -140, -20, -100, -26, -58, 6], [10, -150, 18, -110, 14, -60, 4], [-34, -120, -42, -90, -46, -58, 4]]) strokeP(ctx, P(p => { p.moveTo(wx + x1, wy + y1); p.quadraticCurveTo(wx + x2, wy + y2, wx + x3, wy + y3); }), 'rgba(10,30,40,0.5)', w);
    ctx.filter = 'none';
    B(rrP(wx + 4, wy - 96, 18, 16, 3), ['#3a3050', '#5a4c74', '#8a7aa0'], 2, 5);
    ctx.strokeStyle = 'rgba(230,250,255,0.55)'; ctx.lineWidth = 1.2; ctx.setLineDash([3, 3]); ctx.strokeRect(wx + 6, wy - 94, 14, 12); ctx.setLineDash([]);
    ctx.strokeStyle = 'rgba(10,30,40,0.55)'; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(wx - 62, wy - 64); ctx.quadraticCurveTo(wx - 10, wy - 52, wx + 42, wy - 66); ctx.stroke();
    ctx.restore();
    // satchel strap over the shoulder and the bag on the back hip (leather, brass buckle)
    strokeP(ctx, P(p => { p.moveTo(wx + 22, wy - 162); p.quadraticCurveTo(wx - 8, wy - 130, wx - 46, wy - 98); }), LEATHER[0], 7);
    strokeP(ctx, P(p => { p.moveTo(wx + 21, wy - 164); p.quadraticCurveTo(wx - 9, wy - 132, wx - 47, wy - 100); }), LEATHER[2], 2.5);
    B(rrP(wx - 72, wy - 104, 38, 32, 8), LEATHER, 4, 10, [wx - 62, wy - 98, 6, 2]);
    B(rrP(wx - 72, wy - 104, 38, 13, 6), ['#2e1c10', '#553420', '#8a5a36'], 2, 5);
    B(rrP(wx - 57, wy - 96, 8, 8, 2), ['#5a3a10', '#a87a2a', '#f0cc70', '#ffffff'], 1, 3, [wx - 55, wy - 94, 1.5, 1]);
    B(capP(wx - 14, wy - 150, wx - 38, wy - 118, 10, 9), CL, 4, 10);
    B(ellP(wx - 38, wy - 118, 9, 9), SKIN, 3, 6);
    const hood = blobP([[wx - 34, wy - 170], [wx - 46, wy - 200], [wx - 62, wy - 238], [wx - 22, wy - 240], [wx + 14, wy - 232], [wx + 32, wy - 206], [wx + 28, wy - 176], [wx - 2, wy - 166]]);
    B(hood, HD, 12, 34, [wx - 22, wy - 226, 9, 4, -0.3]);
    // hood seam
    ctx.save(); ctx.clip(hood); ctx.filter = 'blur(1.5px)'; strokeP(ctx, P(p => { p.moveTo(wx - 58, wy - 234); p.quadraticCurveTo(wx - 20, wy - 222, wx + 4, wy - 176); }), 'rgba(10,40,50,0.45)', 3); ctx.restore();
    const face = blobP([[wx + 6, wy - 222], [wx + 26, wy - 214], [wx + 31, wy - 192], [wx + 22, wy - 178], [wx + 6, wy - 188]]);
    fillP(ctx, P(p => { p.addPath(face); }), '#0e2630');
    ctx.save(); ctx.translate(3, 0); B(face, SKIN, 4, 12, [wx + 16, wy - 210, 3, 2]); ctx.restore();
    fillP(ctx, ellP(wx + 25, wy - 202, 2.4, 3.2), '#1a1418'); fillP(ctx, ellP(wx + 25.6, wy - 203.2, 0.8, 0.8), '#ffffff');
    strokeP(ctx, P(p => { p.moveTo(wx + 21, wy - 209); p.lineTo(wx + 28, wy - 208); }), '#4a2a20', 1.4);
    fillP(ctx, ellP(wx + 20, wy - 193, 4, 2.4), 'rgba(235,110,100,0.45)');
    strokeP(ctx, P(p => { p.moveTo(wx + 26, wy - 187); p.quadraticCurveTo(wx + 28.5, wy - 185.5, wx + 30, wy - 188); }), '#6a3028', 1.2);
    B(polyP([[wx - 26, wy - 178], [wx - 70, wy - 168], [wx - 86, wy - 150], [wx - 58, wy - 154], [wx - 22, wy - 160]]), SCARF, 4, 10);
    B(polyP([[wx - 30, wy - 176], [wx + 24, wy - 178], [wx + 28, wy - 166], [wx - 24, wy - 162]]), SCARF, 3, 7);
    B(capP(wx + 10, wy - 150, wx + 62, wy - 128, 10, 9), CL, 4, 10);
    B(ellP(wx + 62, wy - 128, 9, 9), SKIN, 3, 6);
    // lantern: brass frame (3 bands + spec), emissive glass
    const lx = wx + 72, ly = wy - 100;
    ctx.save(); ctx.strokeStyle = '#3a2a18'; ctx.lineWidth = 2.5; ctx.beginPath(); ctx.moveTo(wx + 64, wy - 130); ctx.lineTo(lx, ly - 24); ctx.stroke(); ctx.restore();
    fillP(ctx, rrP(lx - 13, ly - 20, 26, 38, 5), '#ffe6a0');
    ctx.save(); ctx.filter = 'blur(3px)'; fillP(ctx, ellP(lx, ly, 8, 12), '#ffffff'); ctx.restore();
    const BR = ['#5a3a10', '#a87a2a', '#f0cc70', '#ffffff'];
    B(rrP(lx - 18, ly - 28, 36, 10, 4), BR, 3, 6, [lx - 8, ly - 25, 5, 1.6]); B(rrP(lx - 16, ly + 16, 32, 9, 4), BR, 3, 6, [lx - 7, ly + 18, 4, 1.4]);
    for (const dx of [-14, 11]) B(rrP(lx + dx, ly - 20, 3, 37, 1), BR, 1, 2);
    ctx = main;
    main.drawImage(wl, 0, 0);
    rimOf(wl, 4, 4, '#cfe0ff', 0.7);        // cool moon rim on the top-left edges
    rimOf(wl, -3, 1, '#ffc070', 0.55, 1.2);  // warm lantern rim on the edges facing the lantern
    bloom(LAX, LAY, 300, '#ffb050', 0.2);
    bloom(LAX, LAY, 150, '#ffc060', 0.5);
    bloom(LAX, LAY, 46, '#fff0c0', 0.55);

    // ---------- fox (baked), lit from the left by the lantern ----------
    const FX = ['#7a3010', '#c8601e', '#f4a050', '#fff2e0'], FW = ['#b8a89a', '#e8dccc', '#ffffff'];
    shadow(fx + 70, fy + 5, 110, 9, 0.28);
    shadow(fx - 10 * KF, fy + 2, 74 * KF, 10, 0.55);
    const fl = layer(); ctx = fl.getContext('2d');
    ctx.translate(fx, fy); ctx.scale(KF, KF); ctx.translate(-fx, -fy);
    B(blobP([[fx - 38, fy - 30], [fx - 74, fy - 56], [fx - 92, fy - 44], [fx - 70, fy - 22], [fx - 42, fy - 16]]), FX, 6, 16);
    B(polyP([[fx - 82, fy - 52], [fx - 96, fy - 46], [fx - 86, fy - 36]]), FW, 2, 6);
    for (const dx of [-28, 14]) B(rrP(fx + dx - 4, fy - 18, 8, 18, 3), ['#3a1a0c', '#6a3016', '#9a5022'], 2, 4);
    B(blobP([[fx - 40, fy - 32], [fx + 20, fy - 40], [fx + 36, fy - 26], [fx + 20, fy - 14], [fx - 36, fy - 14]]), FX, 6, 16);
    for (const dx of [-14, 26]) B(rrP(fx + dx - 4, fy - 18, 8, 18, 3), ['#4a2010', '#8a4018', '#c06a2a'], 2, 4);
    for (const dx of [-14, 26, -28, 14]) fillP(ctx, rrP(fx + dx - 4.5, fy - 5, 9, 5, 2), '#2a140a');
    B(polyP([[fx + 22, fy - 40], [fx + 30, fy - 70], [fx + 40, fy - 52], [fx + 52, fy - 70], [fx + 56, fy - 44], [fx + 76, fy - 36], [fx + 54, fy - 24], [fx + 30, fy - 26]]), FX, 6, 16, [fx + 36, fy - 50, 4, 2]);
    fillP(ctx, polyP([[fx + 33, fy - 62], [fx + 37, fy - 54], [fx + 31, fy - 52]]), '#4a1a0a'); fillP(ctx, polyP([[fx + 50, fy - 63], [fx + 52, fy - 52], [fx + 46, fy - 53]]), '#4a1a0a');
    B(polyP([[fx + 40, fy - 32], [fx + 72, fy - 36], [fx + 54, fy - 25], [fx + 34, fy - 27]]), FW, 2, 5);
    fillP(ctx, ellP(fx + 50, fy - 43, 2.6, 3), '#1a1010'); fillP(ctx, ellP(fx + 49, fy - 44, 1, 1), '#fff');
    fillP(ctx, ellP(fx + 75, fy - 36, 3, 3), '#1a1010');
    ctx = main;
    main.drawImage(fl, 0, 0);
    rimOf(fl, 3, 4, '#cfe0ff', 0.55);
    rimOf(fl, 4, 0, '#ffc070', 0.6, 1.2);   // warm rim on the edges facing the lantern (left)

    // ---------- foreground: out-of-focus dark grass and a stone at the bottom right (frames the scene) ----------
    ctx.save(); ctx.filter = 'blur(3px)';
    fillP(ctx, blobP([[1640, 1090], [1700, 1010], [1790, 985], [1880, 1000], [1940, 1050], [1940, 1090]]), '#1a2a2c');
    fillP(ctx, blobP([[1700, 1020], [1770, 995], [1840, 1000], [1790, 1012]]), '#34484a');
    const fr = RNG(77);
    for (let i = 0; i < 46; i++) { const x = 1480 + fr() * 460, h = 60 + fr() * 170, lean = (fr() - 0.35) * 70, w = 6 + fr() * 8;
      fillP(ctx, polyP([[x - w, 1090], [x + lean, 1080 - h], [x + w, 1090]]), fr() < 0.5 ? '#13241c' : '#1c3226'); }
    for (let i = 0; i < 18; i++) { const x = 560 + fr() * 420, h = 30 + fr() * 70, lean = (fr() - 0.4) * 40, w = 5 + fr() * 5;
      fillP(ctx, polyP([[x - w, 1090], [x + lean, 1080 - h], [x + w, 1090]]), '#1a3024'); }
    ctx.restore();

    // ---------- label card: a bevelled, rendered plate ----------
    const PX = 40, PY = 928, PW = 480, PH = 116;
    shadow(PX + PW / 2 + 8, PY + PH + 2, PW / 2, 10, 0.5);
    band3(ctx, rrP(PX, PY, PW, PH, 14), '#1c1a30', '#2c2a48', '#3e3c62', 4, 9, null, 1.2);
    fillP(ctx, rrP(PX + 8, PY + 8, PW - 16, PH - 16, 10), '#24223c');
    htext(ctx, '11 · Pre-rendered 3D sprites', PX + 24, PY + 46, { size: 28, weight: 800, fill: '#f2ede6' });
    [['#2c2a62', '#151b44', '#5a3f7c'], [SM, SD, SL], ['#4f8a4a', '#2f5a3a', '#8cc070'], [CL[1], CL[0], CL[2]], [FX[1], FX[0], FX[2]], ['#ffcf6a', '#a87a2a', '#fff0c0']].forEach(([m, d, l], i) => {
      const x = PX + 24 + i * 72, y = PY + 60; band3(ctx, rrP(x, y, 60, 36, 6), d, m, l, 5, 18, null, 1);
    });
  },
};
