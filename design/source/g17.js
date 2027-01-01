// 17 Survivors-like (bullet heaven) — 16-bit pixel art: 320x180 x6, ~30-colour palette, dark field, 1 px dark outlines on sprites.
// A tiny lantern-bearer in the middle of a ring of hundreds of small monsters; orbiting blades, star bolts, a chain spark, XP gems.
GENRES['17'] = {
  draw(ctx) {
    const w = 320, h = 180, r = RNG(1717);
    const K = {
      bg: ['#0c0d16', '#121522', '#181d2c', '#1f2638', '#283246'],
      moss: ['#1c2a2a', '#26393a', '#34504a'],
      stone: ['#2a2c3c', '#3e4256', '#5a5e78'],
      bat: ['#2e1840', '#5a2a72', '#9a48b0'],
      bone: ['#5e5a6c', '#a8a2b4', '#e6e2ec'],
      slime: ['#1a4228', '#2e7e3a', '#76cc4a'],
      eye: ['#6e1a2a', '#c8343a', '#ffd8d0'],
      hood: ['#8a7a64', '#d8ccb0', '#fff6e0'], skin: ['#c08060', '#f2c09a'], scarf: ['#a82a3a', '#e8483e'], robe: ['#1e4a6a', '#2e78a0', '#4ab0d0'],
      lamp: ['#c87a1a', '#ffc040', '#fff2a0'], lit: ['#2e2a2e', '#42382e', '#5e4c36'],
      gem: ['#1e4ab0', '#3a8ae8', '#8ad8ff', '#e8fcff'], gemG: ['#2a9a5a', '#6ae08a'], gemR: ['#b02a3a', '#ff6a6a'],
      bolt: ['#e0a020', '#ffe060', '#fffbe0'], blade: ['#7a8aa8', '#c8d4ec', '#ffffff'], arc: ['#2a6ab0', '#5ab8f0', '#c8f4ff'],
      ui: ['#07070c', '#1a1a2a', '#34344c', '#6a6a8a', '#c0c0d8', '#f6f6ff'], gold: ['#a06a10', '#f0b828', '#ffe878'], hp: ['#5a1a22', '#e0343a'],
    };
    const PAL = Object.values(K).flat();
    const pb = new PB(w, h);
    const DN = new Map(); for (const k in K) K[k].forEach((c, i) => { if (!DN.has(c32(c))) DN.set(c32(c), K[k][Math.max(0, i - 1)]); });
    const down = col => DN.get(c32(col)) || col;
    const HX = 160, HY = 96; // hero feet centre

    // ---------- dark field ----------
    pb.fill(K.bg[2]);
    // big soft patches (dithered) so the ground is not flat
    for (let i = 0; i < 26; i++) {
      const cx = r() * w, cy = r() * h, rx = 14 + r() * 30, ry = 8 + r() * 16, c = r() < 0.5 ? K.bg[1] : K.bg[3];
      for (let y = Math.floor(cy - ry); y < cy + ry; y++) for (let x = Math.floor(cx - rx); x < cx + rx; x++) { const d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2; if (d < 1 && (BAYER[(y & 3 + 4) & 3][(x + 8) & 3] + 0.5) / 16 < (1 - d) * 1.3) pb.px(x, y, c); }
    }
    // an old ring of flagstones around the centre (the arena of this run)
    for (let a = 0; a < Math.PI * 2; a += 0.11) { const rr = 70 + Math.sin(a * 5) * 3, x = HX + Math.cos(a) * rr * 1.4, y = HY - 4 + Math.sin(a) * rr * 0.8; if (r() < 0.75) { pb.rect(x - 2, y - 1, 5, 3, K.stone[0]); pb.rect(x - 2, y - 1, 4, 1, K.stone[1]); } }
    // moss tufts + pebbles + bones
    for (let i = 0; i < 160; i++) { const x = r() * w | 0, y = r() * h | 0; const c = K.moss[(r() * 3) | 0]; pb.px(x, y, c); pb.px(x - 1, y + 1, c); pb.px(x + 1, y + 1, c); }
    for (let i = 0; i < 40; i++) { const x = r() * w | 0, y = r() * h | 0; pb.rect(x, y, 2, 1, K.stone[1]); pb.px(x, y + 1, K.stone[0]); }
    // a few broken pillars / graves for scale
    for (const [x, y] of [[40, 40], [282, 132], [250, 34], [64, 148]]) { pb.rect(x, y - 10, 8, 12, K.stone[1]); pb.rect(x, y - 10, 8, 2, K.stone[2]); pb.rect(x + 6, y - 8, 2, 10, K.stone[0]); pb.rect(x - 2, y + 2, 12, 2, K.bg[0]); }

    // light of the hero's lantern + the holy aura (only on the ground)
    const isGround = v => K.bg.some(c => c32(c) === v) || K.moss.some(c => c32(c) === v);
    pb.glowD(HX + 4, HY - 6, 52, [K.bg[3], K.bg[4]], 0.6, isGround);
    pb.glowD(HX + 9, HY - 8, 30, [K.lit[0], K.lit[1], K.lit[2]], 0.55, isGround); // warm lantern pool against the cool night
    pb.glowD(HX, HY - 4, 26, [K.robe[0], K.arc[0]], 0.32, isGround);
    for (let a = 0; a < Math.PI * 2; a += 0.05) { if (Math.sin(a * 9) > 0.2) pb.px(HX + Math.cos(a) * 28, HY - 4 + Math.sin(a) * 18, K.arc[1]); }

    // ---------- sprites ----------
    const SPR = {
      bat: { pal: K.bat, rows: ['a.....a', 'aa...aa', 'abbcbba', '.abbba.', '..b.b..'] },
      bat2: { pal: K.bat, rows: ['.......', 'a.....a', 'aabcbaa', '.abbba.', '..b.b..'] },
      skull: { pal: [K.ui[1], K.bone[0], K.bone[1]], rows: ['.bbb.', 'bcccb', 'cacac', 'bcccb', '.bcb.', 'b.b.b'] },
      slime: { pal: [K.ui[1], K.slime[0], K.slime[1]], rows: ['..bb..', '.bccb.', 'bcbbcb', 'bbbbbb', 'aaaaaa'] },
      eye: { pal: [K.ui[0], K.eye[0], K.eye[1]], rows: ['.bbb.', 'bcccb', 'bcacb', 'bcccb', '.bbb.', '.a.a.'] },
    };
    const MAP = { a: 0, b: 1, c: 2 };
    const stamp = (b, s, x, y, flip) => { const rows = s.rows, wd = rows[0].length; for (let j = 0; j < rows.length; j++) for (let i = 0; i < wd; i++) { const ch = rows[j][flip ? wd - 1 - i : i]; if (ch !== '.') b.px(x + i, y + j, s.pal[MAP[ch]]); } };
    // the horde, grown like a real swarm: packs of one kind, waves rolling in, density falling off toward the hero.
    const foes = new PB(w, h), spots = [];
    // smooth value noise for organic edges
    const NG = 12, nv = []; for (let i = 0; i < (Math.ceil(w / NG) + 2) * (Math.ceil(h / NG) + 2); i++) nv.push(r());
    const noise = (x, y) => { const gx = x / NG + 1, gy = y / NG + 1, ix = Math.floor(gx), iy = Math.floor(gy), fx = gx - ix, fy = gy - iy, cw = Math.ceil(w / NG) + 2; const at = (i, j) => nv[Math.max(0, Math.min(nv.length - 1, j * cw + i))]; const sx = fx * fx * (3 - 2 * fx), sy = fy * fy * (3 - 2 * fy); return (at(ix, iy) * (1 - sx) + at(ix + 1, iy) * sx) * (1 - sy) + (at(ix, iy + 1) * (1 - sx) + at(ix + 1, iy + 1) * sx) * sy; };
    // packs: [x, y, radius, kind, strength]. Each region of the field belongs to one kind; mixes only at the borders.
    const packs = [
      [30, 60, 34, 'skull', 1], [70, 150, 40, 'slime', 1], [20, 120, 26, 'slime', 0.9], [120, 165, 30, 'skull', 1], [200, 168, 34, 'slime', 1],
      [262, 150, 34, 'skull', 1], [300, 60, 30, 'skull', 0.9], [250, 74, 22, 'eye', 0.9], [96, 30, 30, 'skull', 0.8], [120, 52, 18, 'eye', 0.7],
      [300, 115, 26, 'slime', 0.9], [44, 96, 18, 'eye', 0.8], [180, 30, 22, 'eye', 0.6],
    ];
    // a bat stream sweeping in from the top-right corner and curling round the top of the clearing
    const batPath = []; for (let t = 0; t <= 1; t += 0.02) batPath.push([330 - t * 210 + Math.sin(t * 5) * 8, 10 + t * 30 + Math.sin(t * Math.PI) * 6]);
    const nearBat = (x, y) => { let m = 1e9; for (const [bx, by] of batPath) m = Math.min(m, Math.hypot(x - bx, (y - by) * 1.4)); return m; };
    const kindAt = (x, y) => {
      if (nearBat(x, y) < 11 + noise(x, y) * 6) return r() < 0.5 ? 'bat' : 'bat2';
      let best = null, bs = 0; for (const [px, py, pr, k, st] of packs) { const v = st * Math.exp(-((x - px) ** 2 + (y - py) ** 2) / (pr * pr)) + noise(x + px, y) * 0.15; if (v > bs) { bs = v; best = k; } }
      if (r() < 0.07) return ['skull', 'slime', 'eye', 'bat'][(r() * 4) | 0]; // stragglers from other packs
      return best || 'skull';
    };
    const densAt = (x, y) => {
      const dx = (x - HX) / 1.4, dy = y - HY + 4, d = Math.hypot(dx, dy), ang = Math.atan2(dy, dx);
      // clearing edge wobbles with angle (the weapons cut it unevenly)
      const edge = 34 + Math.sin(ang * 3 + 1) * 5 + noise(x, y) * 12;
      let v = Math.min(1, Math.max(0, (d - edge) / 34));
      // waves: fronts of monsters rolling in, with thinner troughs between them
      v *= 0.42 + 0.58 * Math.max(0, Math.sin(d * 0.2 - ang * 1.5 + noise(x * 2, y * 2) * 3)) ** 0.7;
      v *= 0.55 + noise(x * 1.7, y * 1.7) * 0.75; // clumps and holes
      if (nearBat(x, y) < 12) v = Math.max(v, 0.85 - (d < edge ? 1 : 0));
      return Math.min(1, v);
    };
    for (let tries = 0; tries < 26000 && spots.length < 820; tries++) {
      const x = r() * (w + 8) - 4, y = 10 + r() * (h - 6), dv = densAt(x, y);
      if (r() > dv) continue;
      const k = kindAt(x, y), minD = (k === 'bat' || k === 'bat2' ? 5.2 : 4.6) + (1 - dv) * 4;
      let ok = true; for (const q of spots) { if (Math.abs(q[0] - x) < minD && Math.hypot(q[0] - x, (q[1] - y) * 1.15) < minD) { ok = false; break; } }
      if (ok) spots.push([x, y, k]);
    }
    // the three monsters the chain spark is jumping through
    const struck = [[HX + 58, HY - 30], [HX + 78, HY - 12], [HX + 96, HY - 34]];
    for (const [x, y] of struck) { for (let i = spots.length - 1; i >= 0; i--) if (Math.hypot(spots[i][0] - x, spots[i][1] - y) < 6) spots.splice(i, 1); spots.push([x - 2.5, y - 3, 'eye', 1]); }
    spots.sort((a, b) => a[1] - b[1]);
    const flash = { pal: [K.ui[5], K.arc[2], K.ui[5]] };
    const farT = (x, y) => Math.min(1, Math.max(0, (Math.hypot((x - HX) / 1.5, (y - HY + 4) * 1.1) - 62) / 50));
    for (const [x, y, k, hit] of spots) {
      // far monsters sit in the dark: the whole sprite steps one shade down its ramp (no per-pixel noise)
      const dim = !hit && r() < farT(x, y) * 0.9;
      stamp(foes, hit ? { rows: SPR[k].rows, pal: flash.pal } : dim ? { rows: SPR[k].rows, pal: SPR[k].pal.map(down) } : SPR[k], x | 0, y | 0, x > HX);
    }
    // an elite: a big horned brute pushing in from the lower left
    const EX = 52, EY = 118;
    foes.ell(EX, EY, 9, 8, K.bat[1]); foes.ell(EX - 1, EY - 1, 7, 6, K.bat[2]); foes.rect(EX - 9, EY + 6, 18, 4, K.bat[0]);
    foes.line(EX - 6, EY - 6, EX - 10, EY - 13, K.bone[2]); foes.line(EX + 6, EY - 6, EX + 10, EY - 13, K.bone[2]);
    foes.rect(EX + 2, EY - 3, 2, 2, K.lamp[2]); foes.rect(EX + 6, EY - 3, 2, 2, K.lamp[2]); foes.rect(EX + 1, EY + 2, 8, 1, K.bat[0]);
    const foesO = foes.outline(K.ui[0]);
    // shadows under the horde
    for (const [x, y, k] of spots) if (k !== 'bat' && k !== 'bat2') pb.rect((x | 0) + 1, (y | 0) + 6, 4, 1, K.bg[0]); else pb.rect((x | 0) + 2, (y | 0) + 8, 3, 1, K.bg[1]);
    pb.draw(foesO);
    // elite health pip
    pb.rect(EX - 8, EY - 17, 16, 2, K.ui[0]); pb.rect(EX - 7, EY - 17, 10, 1, K.hp[1]);

    // ---------- XP gems (with a few being pulled in) ----------
    const gem = (x, y, pal) => { x |= 0; y |= 0; pb.px(x, y - 2, K.ui[0]); pb.rect(x - 1, y - 1, 3, 1, pal[1]); pb.rect(x - 1, y, 3, 1, pal[0]); pb.px(x, y + 1, pal[0]); pb.px(x, y - 1, pal[2] || pal[1]); pb.px(x, y - 2, pal[1]); };
    const gr = RNG(91);
    for (let i = 0; i < 70; i++) { const a = gr() * Math.PI * 2, d = 26 + gr() * 60; const x = HX + Math.cos(a) * d * 1.4, y = HY - 4 + Math.sin(a) * d * 0.8; if (y < 16) continue; gem(x, y, gr() < 0.82 ? K.gem : gr() < 0.85 ? K.gemG : K.gemR); }
    for (const [a, d] of [[0.4, 22], [1.9, 20], [3.6, 24], [5.0, 19], [2.7, 26]]) {
      const x = HX + Math.cos(a) * d * 1.4, y = HY - 4 + Math.sin(a) * d * 0.8;
      for (let k = 1; k < 6; k++) if (k % 2) pb.px(x + Math.cos(a) * k * 1.6, y + Math.sin(a) * k, K.gem[2]);
      gem(x, y, K.gem);
    }

    // ---------- the hero ----------
    const hero = new PB(w, h);
    const HB = { o: null, h: K.hood[1], H: K.hood[2], d: K.hood[0], s: K.skin[1], e: K.ui[0], r: K.scarf[1], R: K.scarf[0], b: K.robe[1], B: K.robe[0], l: K.robe[2], k: K.ui[1] };
    const heroRows = [
      '....hhh.....',
      '...hHHhh....',
      '..hHhhhhh...',
      '..hhssssh...',
      '..hssesesh..',
      '..dhsssss...',
      '..ddrrrrr...',
      '.RRrrbbrr...',
      '..Rlbbbbb...',
      '..llbbbbbB..',
      '..lbbbbbbB..',
      '.lbbbbbbbBB.',
      '.bbbbbbbbBB.',
      '...kk..kk...',
    ];
    heroRows.forEach((row, j) => [...row].forEach((ch, i) => { if (ch !== '.' && HB[ch]) hero.px(HX - 6 + i, HY - 14 + j, HB[ch]); }));
    // lantern on a short pole in the right hand
    hero.line(HX + 3, HY - 6, HX + 7, HY - 10, K.hood[0]); hero.rect(HX + 7, HY - 10, 3, 5, K.lamp[1]); hero.rect(HX + 8, HY - 9, 1, 3, K.lamp[2]); hero.rect(HX + 7, HY - 11, 3, 1, K.ui[3]);
    pb.rect(HX - 4, HY - 1, 9, 2, K.bg[0]);
    pb.draw(hero.outline(K.ui[0]));
    // hero hp bar
    pb.rect(HX - 7, HY + 2, 14, 3, K.ui[0]); pb.rect(HX - 6, HY + 3, 9, 1, K.hp[1]); pb.rect(HX + 3, HY + 3, 3, 1, K.hp[0]);

    // ---------- weapons ----------
    // 1) three orbiting blades with arc trails
    for (const a0 of [0.5, 2.6, 4.7]) {
      for (let k = 0; k < 14; k++) { const a = a0 - k * 0.06; if (k > 7 && (k & 1)) continue; pb.px(HX + Math.cos(a) * 30, HY - 5 + Math.sin(a) * 19, k < 5 ? K.arc[2] : K.arc[1]); }
      const x = HX + Math.cos(a0) * 30, y = HY - 5 + Math.sin(a0) * 19, ta = a0 + Math.PI / 2;
      const bl = new PB(w, h); const cx = Math.cos(ta), sy = Math.sin(ta); bl.line(x - cx * 2, y - sy * 2, x + cx * 4, y + sy * 4, K.blade[1]); bl.line(x - cx * 1 + 1, y - sy * 1, x + cx * 3 + 1, y + sy * 3, K.blade[2]); bl.line(x - cx * 4, y - sy * 4, x - cx * 2, y - sy * 2, K.gold[1]); bl.px(x - cx * 2 - sy * 2, y - sy * 2 + cx * 2, K.gold[1]); bl.px(x - cx * 2 + sy * 2, y - sy * 2 - cx * 2, K.gold[1]);
      pb.draw(bl.outline(K.ui[0])); pb.draw(bl);
    }
    // 2) star bolts flying out with trails
    for (const [a, d] of [[-0.5, 52], [0.9, 60], [2.2, 48], [3.3, 66], [4.4, 46], [5.6, 58]]) {
      const x = HX + Math.cos(a) * d * 1.3, y = HY - 6 + Math.sin(a) * d * 0.8;
      for (let k = 1; k < 9; k++) { const tx = x - Math.cos(a) * k * 1.3, ty = y - Math.sin(a) * k * 0.8; if (k < 4 || (k & 1)) pb.px(tx, ty, k < 3 ? K.bolt[1] : K.bolt[0]); }
      pb.rect(x - 1, y, 3, 1, K.bolt[1]); pb.rect(x, y - 1, 1, 3, K.bolt[1]); pb.px(x, y, K.bolt[2]);
    }
    // 3) chain spark jumping between three monsters on the right
    const chain = [[HX + 6, HY - 10], [HX + 58, HY - 30], [HX + 78, HY - 12], [HX + 96, HY - 34]];
    for (let i = 0; i < chain.length - 1; i++) {
      const [x0, y0] = chain[i], [x1, y1] = chain[i + 1]; let px = x0, py = y0;
      for (let k = 1; k <= 6; k++) { const t = k / 6, nx = x0 + (x1 - x0) * t + (k < 6 ? (r() - 0.5) * 6 : 0), ny = y0 + (y1 - y0) * t + (k < 6 ? (r() - 0.5) * 6 : 0); pb.line(px, py + 1, nx, ny + 1, K.arc[0]); pb.line(px, py, nx, ny, K.arc[2]); px = nx; py = ny; }
      if (i) { pb.disc(x0, y0, 3, K.arc[1]); pb.px(x0, y0, K.ui[5]); }
    }
    pb.disc(chain[3][0], chain[3][1], 3, K.arc[1]); pb.px(chain[3][0], chain[3][1], K.ui[5]);
    // kill puffs + damage numbers at the edge of the clear ring
    for (const [x, y] of [[HX - 44, HY - 30], [HX + 50, HY + 18], [HX - 30, HY + 30], [HX + 40, HY - 40], [HX - 60, HY + 6]]) { for (const [dx, dy] of [[-2, 0], [2, 0], [0, -2], [0, 2], [-1, -1], [1, 1], [1, -1], [-1, 1]]) pb.px(x + dx * 1.5, y + dy * 1.5, K.ui[5]); pb.px(x, y, K.bolt[2]); }
    for (const [s, x, y, c] of [['24', HX - 50, HY - 40, K.ui[5]], ['18', HX + 46, HY + 8, K.ui[5]], ['31', HX - 36, HY + 20, K.gold[2]], ['12', HX + 60, HY - 44, K.ui[5]], ['9', HX + 82, HY - 22, K.arc[2]]]) ptext(pb, s, x, y, c, 1, K.ui[0]);

    // ---------- focus: the far edge of the field sinks into the dark (every colour steps down its own ramp) ----------
    { const RL = new Map(); for (const k in K) K[k].forEach((c, i) => { if (!RL.has(c32(c))) RL.set(c32(c), K[k][Math.max(0, i - 1)]); });
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const d = Math.hypot((x - HX) / 1.5, (y - HY + 4) * 1.1), t = Math.min(1, Math.max(0, (d - 70) / 50));
        if ((BAYER[y & 3][x & 3] + 0.5) / 16 < t * 0.75) { const v = pb.get(x, y); if (!isGround(v) && !K.stone.some(c => c32(c) === v)) continue; const n = RL.get(v); if (n) pb.px(x, y, n); }
      } }
    // ---------- foreground: dark tree canopy hanging into the corners (partly out of frame) ----------
    { const fg = new PB(w, h), cr = RNG(4040);
      for (const [cx, cy, R0, n] of [[4, 186, 34, 46], [318, 190, 32, 42]]) for (let i = 0; i < n; i++) { const a = cr() * Math.PI * 2, d = Math.sqrt(cr()) * R0; fg.disc(cx + Math.cos(a) * d * 1.3, cy + Math.sin(a) * d, 4 + cr() * 6, K.bg[0]); }
      const leaf = new PB(w, h); for (let i = 0; i < 260; i++) { const x = cr() * w | 0, y = 140 + cr() * 40 | 0; if (fg.get(x, y) && fg.get(x - 2, y - 2)) { leaf.px(x, y, K.moss[0]); leaf.px(x + 1, y, K.moss[0]); } }
      fg.draw(leaf); fg.rim(() => K.moss[1], -1, -1); fg.rim(() => K.moss[0], 0, -1);
      pb.draw(fg); }
    // ---------- HUD ----------
    // XP bar across the top, almost full and flashing
    pb.rect(0, 0, w, 8, K.ui[0]); pb.rect(2, 2, w - 4, 4, K.ui[2]);
    const xpw = Math.round((w - 4) * 0.97); pb.rect(2, 2, xpw, 4, K.gem[1]); pb.rect(2, 2, xpw, 1, K.gem[3]); pb.rect(2, 5, xpw, 1, K.gem[0]);
    for (let x = 6; x < xpw; x += 12) pb.px(x, 3, K.gem[2]);
    // level badge + timer + kills + gold
    pb.rect(w - 34, 8, 34, 9, K.ui[0]); ptext(pb, 'LV 14', w - 31, 10, K.gold[2]);
    pb.rect(139, 8, 42, 15, K.ui[0]); ptext(pb, '12:47', 142, 10, K.ui[5], 2);
    pb.rect(w - 52, 18, 52, 17, K.ui[0]);
    pb.rect(w - 49, 20, 5, 4, K.bone[2]); pb.px(w - 48, 21, K.ui[0]); pb.px(w - 46, 21, K.ui[0]); pb.rect(w - 48, 24, 3, 1, K.bone[1]); ptext(pb, '1 284', w - 41, 20, K.ui[5]);
    pb.disc(w - 46.5, 30.5, 2.5, K.gold[1]); pb.px(w - 47, 29, K.gold[2]); ptext(pb, '312', w - 41, 28, K.gold[2]);
    // weapon + passive slots (top-left)
    pb.rect(0, 8, 70, 26, K.ui[0]);
    for (let i = 0; i < 5; i++) {
      const x = 2 + i * 13, y = 10; pb.rect(x, y, 12, 12, K.ui[2]); pb.rect(x, y, 12, 1, K.ui[3]);
      if (i === 0) { pb.line(x + 3, y + 8, x + 8, y + 3, K.blade[2]); pb.px(x + 3, y + 9, K.gold[1]); pb.px(x + 2, y + 8, K.gold[1]); }
      if (i === 1) { pb.rect(x + 4, y + 6, 5, 1, K.bolt[1]); pb.rect(x + 6, y + 4, 1, 5, K.bolt[1]); pb.px(x + 6, y + 6, K.bolt[2]); pb.px(x + 3, y + 8, K.bolt[0]); }
      if (i === 2) { pb.line(x + 3, y + 3, x + 6, y + 6, K.arc[2]); pb.line(x + 6, y + 6, x + 5, y + 7, K.arc[2]); pb.line(x + 5, y + 7, x + 9, y + 10, K.arc[2]); }
      if (i === 3) { pb.ring(x + 6, y + 6, 4, K.arc[1]); pb.px(x + 6, y + 6, K.arc[2]); }
      if (i === 4) { pb.rect(x + 3, y + 3, 6, 6, K.ui[1]); ptext(pb, '+', x + 4, y + 4, K.ui[3]); }
      // level pips
      for (let k = 0; k < 4; k++) pb.px(x + 2 + k * 2, y + 13, i < 3 && k < [4, 3, 2][i] ? K.gold[2] : K.ui[2]);
    }
    for (let i = 0; i < 5; i++) { const x = 2 + i * 13, y = 25; pb.rect(x, y, 8, 7, K.ui[1]); pb.px(x + 3, y + 3, [K.hp[1], K.gem[2], K.gold[2], K.slime[2], K.ui[3]][i]); pb.px(x + 4, y + 3, [K.hp[1], K.gem[2], K.gold[2], K.slime[2], K.ui[3]][i]); pb.px(x + 3, y + 2, [K.hp[1], K.gem[2], K.gold[2], K.slime[2], K.ui[3]][i]); }
    // level-up hint over the hero
    const lt = 'LEVEL UP!', lw = ptextW(lt);
    for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1], [1, 1]]) ptext(pb, lt, HX - lw / 2 + dx, HY - 36 + dy, K.ui[0]);
    ptext(pb, lt, HX - lw / 2, HY - 36, K.gold[2]);
    for (const [x, y] of [[HX - lw / 2 - 4, HY - 35], [HX + lw / 2 + 3, HY - 33], [HX + lw / 2 + 1, HY - 39]]) { pb.px(x, y, K.gold[2]); pb.px(x - 1, y, K.gold[1]); pb.px(x + 1, y, K.gold[1]); pb.px(x, y - 1, K.gold[1]); pb.px(x, y + 1, K.gold[1]); }
    // swarm warning on the right edge
    pb.poly([[w - 2, 92], [w - 10, 86], [w - 10, 98]], K.hp[1]); pb.rect(w - 8, 89, 1, 5, K.ui[5]); pb.px(w - 8, 95, K.ui[5]);
    pb.rect(w - 50, 100, 50, 9, K.ui[0]); ptext(pb, 'SWARM 13:00', w - 47, 102, K.hp[1]);

    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours() + ' foes=' + spots.length;
  }
};
