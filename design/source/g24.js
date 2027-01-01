// 24 City builder / management — flat geometric vector, isometric (2:1). Flat faces: top light, left mid, right dark. No outlines.
GENRES['24'] = {
  posterize: 3,
  draw(ctx) {
    const r = RNG(2424);
    const N = 12, OX = 960, OY = 150, HW = 64, HH = 32;
    const p = (i, j, z = 0) => [OX + (i - j) * HW, OY + (i + j) * HH - z];
    const quad = (pts, col) => { ctx.fillStyle = col; ctx.beginPath(); ctx.moveTo(pts[0][0], pts[0][1]); for (let k = 1; k < pts.length; k++) ctx.lineTo(pts[k][0], pts[k][1]); ctx.closePath(); ctx.fill(); };
    const diamond = (i, j, w, d, z, col) => quad([p(i, j, z), p(i + w, j, z), p(i + w, j + d, z), p(i, j + d, z)], col);
    function box(i, j, w, d, h, top, left, right, z0 = 0) {
      quad([p(i, j + d, z0), p(i + w, j + d, z0), p(i + w, j + d, z0 + h), p(i, j + d, z0 + h)], left);
      quad([p(i + w, j, z0), p(i + w, j + d, z0), p(i + w, j + d, z0 + h), p(i + w, j, z0 + h)], right);
      if (top) diamond(i, j, w, d, z0 + h, top);
    }
    // windows/doors on the visible faces: u along the face (0..1), v height (px)
    const winL = (i, j, w, d, u0, u1, v0, v1, col) => quad([p(i + w * u0, j + d, v0), p(i + w * u1, j + d, v0), p(i + w * u1, j + d, v1), p(i + w * u0, j + d, v1)], col);
    const winR = (i, j, w, d, u0, u1, v0, v1, col) => quad([p(i + w, j + d * u0, v0), p(i + w, j + d * u1, v0), p(i + w, j + d * u1, v1), p(i + w, j + d * u0, v1)], col);
    // gable roof with the ridge along i (axis 'i') or along j
    function gable(i, j, w, d, h, rh, c1, c2, cg, axis = 'i') {
      if (axis === 'i') {
        const m = j + d / 2;
        quad([p(i, j, h), p(i + w, j, h), p(i + w, m, h + rh), p(i, m, h + rh)], c1);
        quad([p(i, j + d, h), p(i + w, j + d, h), p(i + w, m, h + rh), p(i, m, h + rh)], c2);
        quad([p(i + w, j, h), p(i + w, j + d, h), p(i + w, m, h + rh)], cg);
      } else {
        const m = i + w / 2;
        quad([p(i, j, h), p(i, j + d, h), p(m, j + d, h + rh), p(m, j, h + rh)], c1);
        quad([p(i + w, j, h), p(i + w, j + d, h), p(m, j + d, h + rh), p(m, j, h + rh)], c2);
        quad([p(i, j + d, h), p(i + w, j + d, h), p(m, j + d, h + rh)], cg);
      }
    }
    const items = []; const add = (depth, fn) => items.push({ depth, fn });

    // ---------- backdrop ----------
    vgradFill(ctx, 0, 0, W, H, ['#a8dcea', '#cdebf2']);
    // a few flat geometric clouds
    { const sg = ctx.createRadialGradient(120, 120, 10, 120, 120, 900); sg.addColorStop(0, 'rgba(255,240,200,0.85)'); sg.addColorStop(0.35, 'rgba(255,228,180,0.35)'); sg.addColorStop(1, 'rgba(255,228,180,0)'); ctx.fillStyle = sg; ctx.fillRect(0, 0, W, H); }
    // far hills (pale, cool, low contrast) on the horizon behind the island
    ctx.fillStyle = '#bfe0ec'; ctx.beginPath(); ctx.moveTo(0, 560); for (let x = 0; x <= W; x += 60) ctx.lineTo(x, 470 - Math.abs(Math.sin(x * 0.0021 + 1)) * 150 - Math.sin(x * 0.007) * 20); ctx.lineTo(W, 560); ctx.lineTo(W, H); ctx.lineTo(0, H); ctx.fill();
    ctx.fillStyle = '#b3dbe2'; ctx.beginPath(); ctx.moveTo(0, H); for (let x = 0; x <= W; x += 40) ctx.lineTo(x, 560 - Math.abs(Math.sin(x * 0.0035 + 2)) * 70); ctx.lineTo(W, H); ctx.fill();
    for (let x = 10; x < W; x += 34) { const y = 556 - Math.abs(Math.sin(x * 0.0035 + 2)) * 70; ctx.fillStyle = '#a2d0cf'; ctx.beginPath(); ctx.moveTo(x, y - 34 - (x * 7 % 13)); ctx.lineTo(x - 12, y + 4); ctx.lineTo(x + 12, y + 4); ctx.fill(); }
    vgradFill(ctx, 0, 560, W, 520, ['rgba(205,235,242,0)', 'rgba(205,235,242,0.9)']);
    for (const [x, y, s] of [[180, 220, 1], [1700, 260, 0.8], [1560, 820, 0.7]]) { ctx.fillStyle = 'rgba(255,255,255,0.7)'; ctx.beginPath(); ctx.arc(x, y, 40 * s, Math.PI, 0); ctx.arc(x + 60 * s, y - 10 * s, 50 * s, Math.PI, 0); ctx.arc(x + 120 * s, y, 36 * s, Math.PI, 0); ctx.closePath(); ctx.fill(); }

    // ---------- map tiles ----------
    const T = []; for (let i = 0; i < N; i++) { T.push([]); for (let j = 0; j < N; j++) T[i].push('g'); }
    const set = (i0, i1, j0, j1, t) => { for (let i = i0; i <= i1; i++) for (let j = j0; j <= j1; j++) T[i][j] = t; };
    set(0, 11, 5, 5, 'rh'); set(6, 6, 0, 11, 'rv'); set(6, 11, 9, 9, 'rh'); set(6, 6, 5, 5, 'x'); set(6, 6, 9, 9, 'x');
    set(0, 3, 8, 11, 'f'); set(7, 11, 6, 8, 'p'); set(0, 2, 0, 2, 'w'); T[2][2] = 'g'; T[0][3] = 'w';
    set(7, 11, 0, 4, 'c'); // factory yard
    // slab sides (earth)
    quad([p(0, N), p(N, N), p(N, N, -46), p(0, N, -46)], '#a8784e');
    quad([p(N, 0), p(N, N), p(N, N, -46), p(N, 0, -46)], '#8a5e3c');
    quad([p(0, N, -10), p(N, N, -10), p(N, N, -18), p(0, N, -18)], '#bd8c5e');
    quad([p(N, 0, -10), p(N, N, -10), p(N, N, -18), p(N, 0, -18)], '#9c6c46');
    quad([p(0, N, -30), p(N, N, -30), p(N, N, -34), p(0, N, -34)], '#946640'); quad([p(N, 0, -30), p(N, N, -30), p(N, N, -34), p(N, 0, -34)], '#76502f');
    quad([p(0, N, 0), p(N, N, 0), p(N, N, -6), p(0, N, -6)], '#6fb04e'); quad([p(N, 0, 0), p(N, N, 0), p(N, N, -6), p(N, 0, -6)], '#5a963e');
    { const rr = RNG(55); for (let k = 0; k < 26; k++) { const t = rr() * N, z = -20 - rr() * 22, left = k % 2; const [x, y] = left ? p(t, N, z) : p(N, t, z); fillP(ctx, ellP(x, y, 6 + rr() * 6, 3 + rr() * 2), left ? '#c89a6a' : '#a0764e'); } }
    for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) {
      const t = T[i][j];
      let col = (i + j) & 1 ? '#8fd16a' : '#86c962';
      if (t === 'rh' || t === 'rv' || t === 'x') col = '#6b7385';
      if (t === 'p') col = (i + j) & 1 ? '#a6e07c' : '#9cd872';
      if (t === 'w') col = (i + j) & 1 ? '#4fb3e0' : '#48aad8';
      if (t === 'c') col = (i + j) & 1 ? '#b9bcc6' : '#b1b4bf';
      if (t === 'f') col = '#c79a5a';
      diamond(i, j, 1, 1, 0, col);
      if (t === 'rh') for (let k = 0; k < 2; k++) quad([p(i + 0.1 + k * 0.5, j + 0.47), p(i + 0.35 + k * 0.5, j + 0.47), p(i + 0.35 + k * 0.5, j + 0.53), p(i + 0.1 + k * 0.5, j + 0.53)], '#f4f1e6');
      if (t === 'rv') for (let k = 0; k < 2; k++) quad([p(i + 0.47, j + 0.1 + k * 0.5), p(i + 0.53, j + 0.1 + k * 0.5), p(i + 0.53, j + 0.35 + k * 0.5), p(i + 0.47, j + 0.35 + k * 0.5)], '#f4f1e6');
      if (t === 'rh' || t === 'rv' || t === 'x') { // sidewalk edges
        if (t !== 'rv') { quad([p(i, j), p(i + 1, j), p(i + 1, j + 0.08), p(i, j + 0.08)], '#c9ccd6'); quad([p(i, j + 0.92), p(i + 1, j + 0.92), p(i + 1, j + 1), p(i, j + 1)], '#c9ccd6'); }
        if (t !== 'rh') { quad([p(i, j), p(i + 0.08, j), p(i + 0.08, j + 1), p(i, j + 1)], '#c9ccd6'); quad([p(i + 0.92, j), p(i + 1, j), p(i + 1, j + 1), p(i + 0.92, j + 1)], '#c9ccd6'); }
      }
      if (t === 'f') for (let k = 0; k < 4; k++) quad([p(i + 0.06 + k * 0.24, j + 0.06), p(i + 0.2 + k * 0.24, j + 0.06), p(i + 0.2 + k * 0.24, j + 0.94), p(i + 0.06 + k * 0.24, j + 0.94)], j > 9 ? '#9ccc4a' : '#f0cf4e');
      if (t === 'w' && r() < 0.6) quad([p(i + 0.3, j + 0.4), p(i + 0.6, j + 0.4), p(i + 0.6, j + 0.46), p(i + 0.3, j + 0.46)], '#9adcf4');
    }
    // park paths (cross) + pond
    quad([p(7, 7.4), p(12, 7.4), p(12, 7.6), p(7, 7.6)], '#e8ddc0'); quad([p(9.4, 6), p(9.6, 6), p(9.6, 9), p(9.4, 9)], '#e8ddc0');
    quad([p(10.2, 6.2), p(11.8, 6.2), p(11.8, 7.2), p(10.2, 7.2)], '#5cc0e8');

    // ---------- cast shadows (sun from the upper left: shadows fall toward +i), drawn once on their own layer ----------
    const shC = document.createElement('canvas'); shC.width = W; shC.height = H; const shX = shC.getContext('2d'); shX.fillStyle = '#000';
    const shQuad = pts => { shX.beginPath(); shX.moveTo(pts[0][0], pts[0][1]); for (let k = 1; k < pts.length; k++) shX.lineTo(pts[k][0], pts[k][1]); shX.closePath(); shX.fill(); };
    const castBox = (i, j, w, d, h) => { const s2 = h / 64 * 0.85; shQuad([p(i, j), p(i + w + s2, j), p(i + w + s2, j + d), p(i, j + d)]); };
    const castTree = (i, j, s3 = 1) => { const [x, y] = p(i + 0.45 * s3, j); shX.beginPath(); shX.ellipse(x, y + 4, 30 * s3, 14 * s3, 0.46, 0, 7); shX.fill(); };
    // ---------- buildings & props (depth sorted) ----------
    const wallT = '#f6e9d4', wallL = '#ecd8b8', wallR = '#d2b88f';
    const roofs = [['#f07a5a', '#d85e44', '#e86c4e'], ['#4cb8b0', '#3a9890', '#43aaa2'], ['#f5b544', '#de9a2c', '#ecaa38'], ['#8a7ae0', '#6e5ec8', '#7c6cd6']];
    function house(i, j, k, tall) {
      const w = 0.72, d = 0.72, ii = i + 0.14, jj = j + 0.14, h = tall ? 74 : 46, rf = roofs[k % 4];
      castBox(ii, jj, w, d, h + 18);
      add(i + j + 1, () => {
        diamond(ii - 0.06, jj - 0.06, w + 0.12, d + 0.12, 0, 'rgba(40,60,40,0.18)');
        box(ii, jj, w, d, h, null, wallL, wallR);
        winL(ii, jj, w, d, 0.15, 0.38, h * 0.18, h * 0.55, '#5a6a8a'); winL(ii, jj, w, d, 0.6, 0.84, h * 0.4, h * 0.72, '#7ec8f0');
        winR(ii, jj, w, d, 0.3, 0.7, h * 0.4, h * 0.72, '#6ab4dc'); if (tall) winR(ii, jj, w, d, 0.3, 0.7, h * 0.1, h * 0.3, '#6ab4dc');
        // door, warm lit window, chimney, ridge highlight
        winL(ii, jj, w, d, 0.42, 0.56, 0, h * 0.34, '#8a5a3a'); winL(ii, jj, w, d, 0.45, 0.53, h * 0.2, h * 0.24, '#f5b544');
        if ((i + j) % 3 === 0) winR(ii, jj, w, d, 0.3, 0.7, h * 0.4, h * 0.72, '#ffe08a');
        if (k % 2 === 0) box(ii + w * 0.62, jj + d * 0.18, 0.1, 0.1, 26, '#8a8f9e', '#b8b0a8', '#948c84', h + 8);
        gable(ii, jj, w, d, h, 30, rf[0], rf[1], wallT, k % 2 ? 'j' : 'i');
        const [r1, r2] = k % 2 ? [p(ii + w / 2, jj, h + 30), p(ii + w / 2, jj + d, h + 30)] : [p(ii, jj + d / 2, h + 30), p(ii + w, jj + d / 2, h + 30)];
        ctx.save(); ctx.strokeStyle = 'rgba(255,255,255,0.55)'; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(...r1); ctx.lineTo(...r2); ctx.stroke(); ctx.restore();
      });
    }
    // homes north of the main road and south of it
    [[0, 3, 0], [1, 3, 1, true], [2, 4, 2], [3, 3, 3], [4, 4, 0, true], [5, 3, 1], [0, 6, 2], [1, 7, 3], [2, 6, 0, true], [3, 6, 1], [4, 7, 2], [5, 6, 3]].forEach(([i, j, k, t]) => house(i, j, k, t));
    house(3, 1, 2); house(4, 0, 1, true); house(5, 1, 0); house(2, 0, 3);
    // farm: barn + silo
    castBox(4.12, 8.15, 0.8, 0.75, 80); castBox(4.33, 10.3, 0.4, 0.4, 110);
    add(4 + 8 + 2, () => {
      box(4.12, 8.15, 0.8, 0.75, 54, null, '#d8574a', '#b84438');
      winL(4.12, 8.15, 0.8, 0.75, 0.3, 0.7, 0, 34, '#f6e9d4'); winL(4.12, 8.15, 0.8, 0.75, 0.36, 0.64, 0, 30, '#8a3a30');
      gable(4.12, 8.15, 0.8, 0.75, 54, 34, '#5a4a52', '#463a40', '#c84a3e', 'j');
    });
    add(4 + 10 + 1.5, () => {
      const [x, y] = p(4.55, 10.5); ctx.fillStyle = '#c0c6d2'; ctx.fillRect(x - 22, y - 90, 44, 90); ctx.fillStyle = '#a2a9b8'; ctx.fillRect(x, y - 90, 22, 90);
      ctx.fillStyle = '#c0c6d2'; ctx.beginPath(); ctx.ellipse(x, y, 22, 11, 0, 0, Math.PI); ctx.fill(); ctx.fillStyle = '#a2a9b8'; ctx.beginPath(); ctx.ellipse(x, y, 22, 11, 0, 0, Math.PI / 2); ctx.fill();
      ctx.fillStyle = '#e8604c'; ctx.beginPath(); ctx.moveTo(x - 26, y - 90); ctx.lineTo(x, y - 122); ctx.lineTo(x + 26, y - 90); ctx.fill(); ctx.fillStyle = '#c84a3a'; ctx.beginPath(); ctx.moveTo(x, y - 122); ctx.lineTo(x + 26, y - 90); ctx.lineTo(x, y - 90); ctx.fill();
    });
    // factory with sawtooth roof + striped chimney
    castBox(8, 1, 3.2, 2.2, 90); castBox(7.3, 0.2, 0.36, 0.36, 210); castBox(9.2, 3.5, 1.6, 0.9, 40);
    add(11 + 3 + 0.5, () => {
      diamond(7.9, 0.9, 3.4, 2.4, 0, 'rgba(40,40,60,0.15)');
      box(8, 1, 3.2, 2.2, 70, null, '#9aa3b5', '#7c8599');
      for (let k = 0; k < 5; k++) winL(8, 1, 3.2, 2.2, 0.05 + k * 0.19, 0.15 + k * 0.19, 26, 54, '#ffd66a');
      winR(8, 1, 3.2, 2.2, 0.3, 0.7, 0, 46, '#5a6278');
      for (let k = 0; k < 4; k++) gable(8 + k * 0.8, 1, 0.8, 2.2, 70, 28, '#c4cad8', '#5a8ad0', '#aab2c4', 'j');
    });
    add(7 + 0 + 1.2, () => { box(7.3, 0.2, 0.36, 0.36, 210, '#5a5a66', '#e8604c', '#c84a3a'); for (const z of [60, 140]) box(7.3, 0.2, 0.36, 0.36, 22, null, '#f6f1e6', '#d8d2c4', z); });
    // smoke puffs
    add(99, () => { const [x, y] = p(7.48, 0.38, 220); [[0, 0, 22], [26, -30, 28], [62, -54, 34], [104, -70, 30]].forEach(([dx, dy, rr], k) => { ctx.fillStyle = k % 2 ? '#e2e6ee' : '#f4f6fa'; ctx.beginPath(); ctx.arc(x + dx, y + dy, rr, 0, 7); ctx.fill(); }); });
    // warehouse + crates
    add(10 + 4 + 0.5, () => { box(9.2, 3.5, 1.6, 0.9, 40, '#d2a85a', '#c08c3c', '#a0702a'); winL(9.2, 3.5, 1.6, 0.9, 0.2, 0.5, 0, 28, '#7a5426'); });
    // trees
    function tree(i, j, kind = 0, s = 1) {
      castTree(i, j, s);
      add(i + j + 0.6, () => {
        const [x, y] = p(i, j);
        ctx.fillStyle = 'rgba(40,70,40,0.2)'; ctx.beginPath(); ctx.ellipse(x, y, 22 * s, 11 * s, 0, 0, 7); ctx.fill();
        ctx.fillStyle = '#8a5a3a'; ctx.fillRect(x - 4 * s, y - 22 * s, 8 * s, 22 * s);
        if (kind === 0) { ctx.fillStyle = '#4caf5a'; ctx.beginPath(); ctx.moveTo(x, y - 92 * s); ctx.lineTo(x - 26 * s, y - 16 * s); ctx.lineTo(x + 26 * s, y - 16 * s); ctx.fill(); ctx.fillStyle = '#388f48'; ctx.beginPath(); ctx.moveTo(x, y - 92 * s); ctx.lineTo(x + 26 * s, y - 16 * s); ctx.lineTo(x, y - 16 * s); ctx.fill(); }
        else { ctx.fillStyle = '#5cc05a'; ctx.beginPath(); ctx.arc(x, y - 44 * s, 28 * s, 0, 7); ctx.fill(); ctx.fillStyle = '#44a048'; ctx.beginPath(); ctx.arc(x, y - 44 * s, 28 * s, -Math.PI / 2, Math.PI / 2); ctx.fill(); ctx.fillStyle = '#86d870'; ctx.beginPath(); ctx.arc(x - 10 * s, y - 56 * s, 9 * s, 0, 7); ctx.fill(); }
        if (kind === 0) { ctx.fillStyle = '#6cc872'; ctx.beginPath(); ctx.moveTo(x, y - 92 * s); ctx.lineTo(x - 12 * s, y - 56 * s); ctx.lineTo(x, y - 60 * s); ctx.fill(); }
      });
    }
    for (const [i, j, k] of [[7.5, 6.5, 1], [8.5, 6.3, 0], [7.3, 8.5, 0], [8.4, 8.6, 1], [10.6, 8.5, 1], [11.5, 8.3, 0], [11.4, 7.9, 1], [0.4, 4.4, 0], [1.6, 4.5, 1], [3.5, 2.5, 1], [5.5, 4.5, 0], [11.5, 11.3, 0], [11.5, 10.4, 1], [6.6, 11.6, 1], [5.5, 10.3, 1], [5.4, 11.4, 0], [3.0, 0.5, 0], [1.5, 2.6, 1], [0.6, 2.6, 0], [11.6, 5.6, 1]]) tree(i, j, k);
    // fountain in the park
    add(9.5 + 7.5 + 0.1, () => {
      const [x, y] = p(9.5, 7.5); ctx.fillStyle = '#d8dce6'; ctx.beginPath(); ctx.ellipse(x, y, 46, 23, 0, 0, 7); ctx.fill(); ctx.fillStyle = '#5cc0e8'; ctx.beginPath(); ctx.ellipse(x, y - 4, 38, 18, 0, 0, 7); ctx.fill();
      ctx.fillStyle = '#c4c9d6'; ctx.fillRect(x - 6, y - 34, 12, 30); ctx.fillStyle = '#9adcf4'; ctx.beginPath(); ctx.ellipse(x, y - 36, 20, 8, 0, 0, 7); ctx.fill(); ctx.fillStyle = '#ffffff'; ctx.beginPath(); ctx.ellipse(x, y - 46, 6, 12, 0, 0, 7); ctx.fill();
    });
    // benches + people + cars
    const person = (i, j, col) => add(i + j + 0.3, () => { const [x, y] = p(i, j); ctx.fillStyle = col; ctx.beginPath(); ctx.roundRect(x - 5, y - 22, 10, 18, 5); ctx.fill(); ctx.fillStyle = '#f2c8a0'; ctx.beginPath(); ctx.arc(x, y - 27, 5.5, 0, 7); ctx.fill(); });
    [[9.2, 7.1, '#e8604c'], [9.9, 7.8, '#4cb8b0'], [8.3, 7.5, '#f5b544'], [9.5, 6.4, '#8a7ae0'], [2.4, 5.1, '#e8604c'], [6.1, 3.2, '#4cb8b0'], [10.2, 4.8, '#f5b544']].forEach(a => person(...a));
    const car = (i, j, axis, col, col2) => add(i + j + 0.5, () => { const w = axis === 'i' ? 0.5 : 0.26, d = axis === 'i' ? 0.26 : 0.5; box(i, j, w, d, 14, col, col2, mix(col2, '#000000', 0.2)); box(i + (axis === 'i' ? 0.12 : 0.03), j + (axis === 'i' ? 0.03 : 0.12), axis === 'i' ? 0.26 : 0.2, axis === 'i' ? 0.2 : 0.26, 10, '#cfe8f6', '#9ad0ec', '#7ab4d6', 14); });
    car(2.2, 5.1, 'i', '#f0d040', '#d8b42c'); car(6.55, 2.3, 'j', '#e8604c', '#c84a3a'); car(8.6, 9.6, 'i', '#4c8ae0', '#3a6ec4'); car(9.8, 5.6, 'i', '#f6f6f6', '#d8d8e0');
    // ---------- placement ghost (green) ----------
    const gi = 8, gj = 10, gw = 2, gd = 1.6;
    add(gi + gj + 2.2, () => {
      // grid hint
      ctx.save(); ctx.strokeStyle = 'rgba(255,255,255,0.55)'; ctx.lineWidth = 2;
      for (let i = 6; i <= 12; i++) { ctx.beginPath(); const a = p(i, 9.5), b = p(i, 12); ctx.moveTo(...a); ctx.lineTo(...b); ctx.stroke(); }
      for (let j = 10; j <= 12; j++) { ctx.beginPath(); const a = p(6, j), b = p(12, j); ctx.moveTo(...a); ctx.lineTo(...b); ctx.stroke(); }
      ctx.restore();
      diamond(gi, gj, gw, 2, 0, 'rgba(80,230,120,0.45)');
      ctx.save(); ctx.strokeStyle = '#3ee07a'; ctx.lineWidth = 5; ctx.beginPath(); ctx.moveTo(...p(gi, gj)); ctx.lineTo(...p(gi + gw, gj)); ctx.lineTo(...p(gi + gw, gj + 2)); ctx.lineTo(...p(gi, gj + 2)); ctx.closePath(); ctx.stroke(); ctx.restore();
      ctx.save(); ctx.globalAlpha = 0.72;
      box(gi + 0.2, gj + 0.2, gw - 0.4, gd, 64, null, '#5ee08a', '#3cc46c');
      winL(gi + 0.2, gj + 0.2, gw - 0.4, gd, 0.12, 0.42, 0, 40, '#c8ffd8'); winL(gi + 0.2, gj + 0.2, gw - 0.4, gd, 0.58, 0.88, 22, 46, '#c8ffd8');
      gable(gi + 0.2, gj + 0.2, gw - 0.4, gd, 64, 36, '#8af0ac', '#2fae5e', '#6ee89a', 'i');
      box(gi + 1.2, gj + 0.4, 0.22, 0.22, 46, '#8af0ac', '#5ee08a', '#3cc46c', 84);
      ctx.restore();
      // bright pulse ring + bobbing arrow + sparkles: the focal point
      ctx.save(); ctx.strokeStyle = 'rgba(255,255,255,0.9)'; ctx.lineWidth = 3; ctx.setLineDash([14, 10]); ctx.beginPath(); ctx.moveTo(...p(gi - 0.15, gj - 0.15)); ctx.lineTo(...p(gi + gw + 0.15, gj - 0.15)); ctx.lineTo(...p(gi + gw + 0.15, gj + 2.15)); ctx.lineTo(...p(gi - 0.15, gj + 2.15)); ctx.closePath(); ctx.stroke(); ctx.restore();
      const [ax, ay] = p(gi + 1, gj + 1, 165);
      fillP(ctx, polyP([[ax - 22, ay - 30], [ax + 22, ay - 30], [ax + 22, ay - 4], [ax + 38, ay - 4], [ax, ay + 32], [ax - 38, ay - 4], [ax - 22, ay - 4]]), '#ffffff');
      fillP(ctx, polyP([[ax - 16, ay - 24], [ax + 16, ay - 24], [ax + 16, ay + 2], [ax + 26, ay + 2], [ax, ay + 24], [ax - 26, ay + 2], [ax - 16, ay + 2]]), '#3ee07a');
      for (const [dx, dy, ss] of [[-90, -40, 10], [80, -70, 8], [110, 10, 12], [-60, 40, 7]]) fillP(ctx, polyP(star(ax + dx, ay + 60 + dy, ss, ss * 0.35, 4)), '#ffffff');
    });
    // street lamps along the main road (warm light pools)
    for (const i of [1, 3, 5, 8, 10]) { const li = i + 0.5, lj = 4.86; add(li + lj + 0.2, () => { const [x, y] = p(li, lj); const lg = ctx.createRadialGradient(x, y, 2, x, y, 40); lg.addColorStop(0, 'rgba(255,220,140,0.55)'); lg.addColorStop(1, 'rgba(255,220,140,0)'); ctx.fillStyle = lg; ctx.beginPath(); ctx.ellipse(x, y + 6, 40, 20, 0, 0, 7); ctx.fill(); ctx.fillStyle = '#4a5468'; ctx.fillRect(x - 2, y - 44, 4, 44); ctx.fillStyle = '#ffe08a'; ctx.beginPath(); ctx.arc(x, y - 46, 6, 0, 7); ctx.fill(); }); }
    // fence along the field edge
    add(4 + 8, () => { ctx.save(); ctx.strokeStyle = '#f6e9d4'; ctx.lineWidth = 3; for (const z of [8, 15]) { ctx.beginPath(); ctx.moveTo(...p(0, 8, z)); ctx.lineTo(...p(4, 8, z)); ctx.stroke(); } ctx.fillStyle = '#d2b88f'; for (let i = 0; i <= 4; i += 0.25) { const [x, y] = p(i, 8); ctx.fillRect(x - 2, y - 20, 4, 20); } ctx.restore(); });
    // ducks in the park pond, a rowing boat on the lake
    add(11 + 6.7, () => { for (const [i, j] of [[10.8, 6.6], [11.2, 6.9]]) { const [x, y] = p(i, j); fillP(ctx, ellP(x, y, 9, 5), '#ffffff'); fillP(ctx, ellP(x - 7, y - 6, 4.5, 4.5), '#ffffff'); fillP(ctx, polyP([[x - 12, y - 6], [x - 17, y - 4], [x - 11, y - 3]]), '#f5b544'); strokeP(ctx, ellP(x, y + 2, 16, 6), 'rgba(255,255,255,0.6)', 2); } });
    add(1 + 1, () => { const [x, y] = p(1.2, 1.1); fillP(ctx, polyP([[x - 34, y - 6], [x + 30, y - 6], [x + 22, y + 8], [x - 26, y + 8]]), '#c07a48'); fillP(ctx, polyP([[x - 34, y - 6], [x + 30, y - 6], [x + 28, y - 2], [x - 32, y - 2]]), '#e0a070'); fillP(ctx, ellP(x, y - 16, 6, 6), '#f2c8a0'); fillP(ctx, rrP(x - 6, y - 12, 12, 10, 4), '#e8604c'); strokeP(ctx, P(q => { q.moveTo(x - 50, y + 10); q.quadraticCurveTo(x, y + 22, x + 46, y + 10); }), 'rgba(255,255,255,0.6)', 3); });
    // shadow layer: cool blue-grey, one alpha so overlaps don't stack
    ctx.save(); ctx.globalAlpha = 0.27; const shT = document.createElement('canvas'); shT.width = W; shT.height = H; const stx = shT.getContext('2d'); stx.drawImage(shC, 0, 0); stx.globalCompositeOperation = 'source-in'; stx.fillStyle = '#28386e'; stx.fillRect(0, 0, W, H);
    ctx.save(); ctx.beginPath(); ctx.moveTo(...p(0, 0)); ctx.lineTo(...p(N, 0)); ctx.lineTo(...p(N, N)); ctx.lineTo(...p(0, N)); ctx.closePath(); ctx.clip(); ctx.drawImage(shT, 0, 0); ctx.restore(); ctx.restore();
    items.sort((a, b) => a.depth - b.depth).forEach(o => o.fn());
    // warm sunlight from the upper left, cool air toward the lower right
    ctx.save(); ctx.globalCompositeOperation = 'soft-light'; const wl = ctx.createLinearGradient(200, 100, 1700, 1000); wl.addColorStop(0, 'rgba(255,190,110,0.55)'); wl.addColorStop(0.55, 'rgba(255,220,170,0.0)'); wl.addColorStop(1, 'rgba(70,110,200,0.45)'); ctx.fillStyle = wl; ctx.fillRect(0, 0, W, H); ctx.restore();
    // birds
    for (const [x, y, s2] of [[300, 330, 1], [350, 300, 0.8], [1240, 170, 0.9], [1290, 200, 0.7]]) strokeP(ctx, P(q => { q.moveTo(x - 14 * s2, y - 6 * s2); q.quadraticCurveTo(x - 6 * s2, y - 10 * s2, x, y); q.quadraticCurveTo(x + 6 * s2, y - 10 * s2, x + 14 * s2, y - 6 * s2); }), '#4a5a72', 3);
    // foreground: a dark leafy branch reaching in from the bottom-left corner (out of frame)
    { ctx.save(); ctx.fillStyle = '#1f5a4a'; strokeP(ctx, P(q => { q.moveTo(-20, 1100); q.quadraticCurveTo(140, 980, 330, 960); }), '#2a3f3a', 16);
      const leaf = (x, y, a, l, c) => { ctx.save(); ctx.translate(x, y); ctx.rotate(a); fillP(ctx, polyP([[0, 0], [l * 0.5, -l * 0.22], [l, 0], [l * 0.5, l * 0.22]]), c); fillP(ctx, polyP([[0, 0], [l * 0.5, -l * 0.22], [l, 0]]), mix(c, '#ffffff', 0.12)); ctx.restore(); };
      [[40, 1050, -1.2, 120], [90, 1010, -0.5, 130], [150, 990, -1.6, 110], [200, 975, -0.2, 120], [250, 965, -1.1, 100], [300, 960, 0.2, 90], [120, 1040, 0.4, 120], [10, 980, -0.9, 110], [330, 960, -0.6, 80]].forEach(([x, y, a, l], k) => leaf(x, y, a, l, k % 2 ? '#1f5a4a' : '#256a54'));
      ctx.restore(); }

    // tooltip for the ghost
    const tx = 520, ty = 880;
    const card = (x, y, w, h, col = '#ffffff', rad = 18) => { ctx.fillStyle = 'rgba(30,50,70,0.18)'; ctx.beginPath(); ctx.roundRect(x + 6, y + 8, w, h, rad); ctx.fill(); ctx.fillStyle = col; ctx.beginPath(); ctx.roundRect(x, y, w, h, rad); ctx.fill(); };
    card(tx - 170, ty - 150, 340, 132);
    ctx.fillStyle = '#ffffff'; ctx.beginPath(); ctx.moveTo(tx + 168, ty - 110); ctx.lineTo(tx + 200, ty - 84); ctx.lineTo(tx + 168, ty - 60); ctx.fill();
    htext(ctx, 'Bakery', tx - 146, ty - 104, { size: 34, weight: 800, fill: '#2a3a4e' });
    fillP(ctx, rrP(tx + 54, ty - 132, 96, 36, 18), '#3ee07a'); htext(ctx, 'OK', tx + 102, ty - 104, { size: 24, weight: 800, fill: '#ffffff', align: 'center' });
    // icons (flat)
    function icon(kind, x, y, s = 1) {
      ctx.save(); ctx.translate(x, y); ctx.scale(s, s);
      if (kind === 'people') { fillP(ctx, ellP(0, -9, 8, 8), '#4c8ae0'); fillP(ctx, P(q => { q.moveTo(-14, 16); q.quadraticCurveTo(-14, 0, 0, 0); q.quadraticCurveTo(14, 0, 14, 16); q.closePath(); }), '#4c8ae0'); }
      if (kind === 'food') { fillP(ctx, ellP(0, 2, 14, 13), '#e8604c'); fillP(ctx, P(q => { q.moveTo(0, -10); q.quadraticCurveTo(8, -20, 14, -16); q.quadraticCurveTo(8, -8, 0, -10); }), '#4caf5a'); fillP(ctx, ellP(-5, -2, 4, 3), 'rgba(255,255,255,0.6)'); }
      if (kind === 'wood') { fillP(ctx, rrP(-16, -8, 28, 16, 8), '#b07a4a'); fillP(ctx, ellP(12, 0, 7, 8), '#e2b98a'); fillP(ctx, ellP(12, 0, 3, 3.5), '#b07a4a'); }
      if (kind === 'coins') { fillP(ctx, ellP(0, 0, 14, 14), '#f5b544'); fillP(ctx, ellP(0, 0, 9, 9), '#ffd36a'); fillP(ctx, rrP(-2, -6, 4, 12, 2), '#de9a2c'); }
      if (kind === 'happy') { fillP(ctx, ellP(0, 0, 14, 14), '#ffd23f'); fillP(ctx, ellP(-5, -3, 2.4, 3), '#2a3a4e'); fillP(ctx, ellP(5, -3, 2.4, 3), '#2a3a4e'); strokeP(ctx, P(q => q.arc(0, 1, 7, 0.3, Math.PI - 0.3)), '#2a3a4e', 2.6); }
      ctx.restore();
    }
    icon('wood', tx - 132, ty - 56); htext(ctx, '40', tx - 108, ty - 46, { size: 26, weight: 800, fill: '#2a3a4e' });
    icon('coins', tx - 50, ty - 56); htext(ctx, '120', tx - 28, ty - 46, { size: 26, weight: 800, fill: '#2a3a4e' });
    htext(ctx, '+8', tx + 44, ty - 46, { size: 26, weight: 800, fill: '#2fae5e' }); icon('food', tx + 92, ty - 56, 0.9);
    htext(ctx, '+2', tx + 112, ty - 46, { size: 26, weight: 800, fill: '#2fae5e' }); void 0;

    // ---------- resource bar (top) ----------
    card(24, 20, 1260, 76, '#2a3a4e', 24);
    const res = [['people', '1,284', '+12'], ['food', '3,410', '+46'], ['wood', '862', '-8'], ['coins', '12,950', '+210'], ['happy', '84%', '']];
    res.forEach(([k, v, d], n) => {
      const x = 70 + n * 246;
      fillP(ctx, ellP(x, 58, 26, 26), '#3c4e66'); icon(k, x, 58, 1.05);
      htext(ctx, v, x + 38, 70, { size: 32, weight: 800, fill: '#ffffff' });
      if (d) htext(ctx, d, x + 38 + (v.length * 19) + 10, 70, { size: 22, weight: 800, fill: d[0] === '-' ? '#ff8a7a' : '#7ae09a' });
    });
    // town name + date + speed
    card(1310, 20, 586, 76, '#ffffff', 24);
    htext(ctx, 'Maplebrook', 1338, 70, { size: 32, weight: 800, fill: '#2a3a4e' });
    htext(ctx, 'Spring · Year 2', 1540, 68, { size: 24, weight: 700, fill: '#6a7a8e' });
    [['pause', '#dfe4ec'], ['play', '#3ee07a'], ['fast', '#dfe4ec']].forEach(([k, c], n) => { const x = 1752 + n * 46; fillP(ctx, rrP(x - 20, 38, 40, 40, 12), c); const ic = k === 'play' ? '#ffffff' : '#2a3a4e';
      if (k === 'pause') { fillP(ctx, rrP(x - 8, 48, 6, 20, 2), ic); fillP(ctx, rrP(x + 2, 48, 6, 20, 2), ic); }
      if (k === 'play') fillP(ctx, polyP([[x - 6, 47], [x + 9, 58], [x - 6, 69]]), ic);
      if (k === 'fast') { fillP(ctx, polyP([[x - 11, 48], [x, 58], [x - 11, 68]]), ic); fillP(ctx, polyP([[x, 48], [x + 11, 58], [x, 68]]), ic); } });

    // ---------- build menu (bottom) ----------
    card(470, 900, 980, 160, '#ffffff', 28);
    const tabs = ['Homes', 'Food', 'Industry', 'Parks', 'Roads'];
    tabs.forEach((t, n) => { const x = 500 + n * 150; const on = n === 1; fillP(ctx, rrP(x, 870, 136, 44, 14), on ? '#3ee07a' : '#2a3a4e'); htext(ctx, t, x + 68, 900, { size: 22, weight: 800, fill: '#ffffff', align: 'center' }); });
    const slots = [['Bakery', 'bakery', true], ['Farm', 'farm'], ['Orchard', 'orchard'], ['Fish Hut', 'fish'], ['Market', 'market'], ['Mill', 'mill']];
    slots.forEach(([name, kind, sel], n) => {
      const x = 500 + n * 156, y = 932;
      fillP(ctx, rrP(x, y, 140, 112, 18), sel ? '#e2fbe9' : '#eef2f7');
      if (sel) strokeP(ctx, rrP(x, y, 140, 112, 18), '#3ee07a', 5);
      // mini iso icon
      const mx = x + 70, my = y + 66, s = 0.42;
      const q = (i, j, z = 0) => [mx + (i - j) * HW * s, my + (i + j) * HH * s - z * s];
      const qq = (pts, c) => quad(pts, c);
      const mbox = (i, j, w, d, h, t, l, rr2) => { qq([q(i, j + d), q(i + w, j + d), q(i + w, j + d, h), q(i, j + d, h)], l); qq([q(i + w, j), q(i + w, j + d), q(i + w, j + d, h), q(i + w, j, h)], rr2); if (t) qq([q(i, j, h), q(i + w, j, h), q(i + w, j + d, h), q(i, j + d, h)], t); };
      qq([q(-0.9, -0.9), q(0.9, -0.9), q(0.9, 0.9), q(-0.9, 0.9)], sel ? '#a6e8b8' : '#cfd8e2');
      const pal = { bakery: ['#f6e9d4', '#ecd8b8', '#d2b88f', '#f07a5a'], farm: ['#f0cf4e', '#d8574a', '#b84438', '#5a4a52'], orchard: ['#5cc05a', '#8a5a3a', '#6a4028', '#44a048'], fish: ['#9adcf4', '#c8a070', '#a07a4a', '#4cb8b0'], market: ['#f5b544', '#f6e9d4', '#d2b88f', '#e8604c'], mill: ['#f6e9d4', '#ecd8b8', '#d2b88f', '#8a7ae0'] }[kind];
      mbox(-0.6, -0.6, 1.2, 1.2, 70, pal[0], pal[1], pal[2]);
      qq([q(-0.6, -0.6, 70), q(0.6, -0.6, 70), q(0, 0, 120)], pal[3]); qq([q(0.6, -0.6, 70), q(0.6, 0.6, 70), q(0, 0, 120)], mix(pal[3], '#000000', 0.2)); qq([q(-0.6, 0.6, 70), q(0.6, 0.6, 70), q(0, 0, 120)], mix(pal[3], '#ffffff', 0.1));
      htext(ctx, name, x + 70, y + 102, { size: 20, weight: 800, fill: '#2a3a4e', align: 'center' });
    });
    // mini-map (bottom-right)
    card(1600, 860, 290, 190, '#2a3a4e', 24);
    for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) {
      const t = T[i][j]; const c = { g: '#8fd16a', rh: '#c9ccd6', rv: '#c9ccd6', x: '#c9ccd6', f: '#f0cf4e', p: '#a6e07c', w: '#4fb3e0', c: '#9aa3b5' }[t];
      const x = 1745 + (i - j) * 10, y = 880 + (i + j) * 5 + 14;
      quad([[x, y], [x + 10, y + 5], [x, y + 10], [x - 10, y + 5]], c);
    }
    strokeP(ctx, polyP([[1745, 896], [1865, 956], [1745, 1016], [1625, 956]]), 'rgba(255,255,255,0.8)', 3);
  }
};
