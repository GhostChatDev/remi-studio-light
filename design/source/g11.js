// 11 Top-down action-adventure — 16-bit pixel, 320x180 x6, 16 px tiles, 1 px dark outline on things you can touch, light from top-left.
// Warm sun from the top-left, cool blue-green shadows to the bottom-right; torches at the dungeon mouth add a warm pool.
GENRES['11'] = {
  draw(ctx) {
    const w = 320, h = 180, r = RNG(1111), OL = '#1b1426';
    const C = {
      g0: '#2f6a3a', g1: '#4a9a44', g2: '#76c050', g3: '#b0e070', gs: '#24504a', gs2: '#1c3c3c',
      d0: '#7a4a32', d1: '#b07a48', d2: '#d8aa6a', w0: '#1e4a8a', w1: '#2e78c0', w2: '#5ab0e8', w3: '#c8f0ff',
      c0: '#3a3446', c1: '#5a5468', c2: '#8a84a0', c3: '#bcb6cc', moss: '#5a8a3a',
      t0: '#1e4a2e', t1: '#2f6a3a', tr: '#5a3a2a',
      hero: '#2e5ab8', hero2: '#1e3a80', hero3: '#5a8ae8', hair: '#ff8a3a', hair2: '#c05a20', hair3: '#ffc080', skin: '#ffcfa0', skin2: '#d89a78', steel: '#e8f0ff', gold: '#ffd23a', gold2: '#c88a1a',
      sl: '#b04ad0', sl2: '#7a2aa0', sl3: '#e0a0ff', red: '#e83a4a', red2: '#a01e3a', wood: '#a06a3a', wood2: '#6a4028', white: '#fff8e8', dark: '#120c1a',
      fire: '#ff9a3a', fire2: '#ffe08a', lily: '#3a8a5a',
    };
    const pb = new PB(w, h);
    const th = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    // ---------- grass: light patches toward the sun, cooler patches away from it ----------
    pb.fill(C.g1);
    for (let i = 0; i < 26; i++) { const x = r() * w, y = 30 + r() * 140, rx = 10 + r() * 18, ry = 6 + r() * 10, light = x + y * 1.4 < 260; for (let yy = y - ry | 0; yy < y + ry; yy++) for (let xx = x - rx | 0; xx < x + rx; xx++) { const d = ((xx - x) / rx) ** 2 + ((yy - y) / ry) ** 2; if (d < 1 && th(xx & 1023, yy & 1023) < (1 - d) * 0.6) pb.px(xx, yy, light ? C.g2 : C.g0); } }
    for (let i = 0; i < 420; i++) { const x = r() * w | 0, y = r() * h | 0; pb.px(x, y, r() < 0.5 ? C.g2 : C.g0); if (r() < 0.35) { pb.px(x + 1, y - 1, C.g2); pb.px(x - 1, y - 1, C.g2); } }
    // tall-grass clumps (V tufts)
    function tuft(x, y) { pb.px(x, y, C.g0); pb.px(x - 1, y - 1, C.g2); pb.px(x + 1, y - 1, C.g2); pb.px(x - 2, y - 2, C.g3); pb.px(x + 2, y - 2, C.g2); pb.px(x, y - 2, C.g3); }
    for (let i = 0; i < 70; i++) tuft(r() * w | 0, 40 + r() * 124 | 0);
    // ---------- dirt path (bridge -> cave) with a darker rim and pebbles ----------
    const path = [[0, 120], [60, 112], [100, 106], [150, 100], [190, 80], [214, 46]];
    const along = (fn, step) => { for (let i = 0; i < path.length - 1; i++) { const [x0, y0] = path[i], [x1, y1] = path[i + 1]; for (let t = 0; t <= 1; t += step) fn(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t); } };
    along((x, y) => pb.disc(x + 1, y + 1, 10, C.d0), 0.02);
    along((x, y) => pb.disc(x, y, 9, C.d1), 0.02);
    along((x, y) => pb.disc(x - 2, y - 2, 4, C.d2), 0.03);
    along((x, y) => pb.disc(x - 1, y - 1, 6, C.d1), 0.03);
    along((x, y) => { pb.px(x + (r() * 12 - 6), y + (r() * 12 - 6), C.d2); pb.px(x + (r() * 12 - 6), y + (r() * 12 - 6), C.d0); if (r() < 0.3) { const px = x + (r() * 10 - 5) | 0, py = y + (r() * 10 - 5) | 0; pb.px(px, py, C.c3); pb.px(px + 1, py + 1, C.d0); } }, 0.04);
    along((x, y) => { if (r() < 0.5) tuft(x + (r() < 0.5 ? -10 : 10) | 0, y + 6 | 0); }, 0.08); // grass creeping over the rim
    // ---------- river with depth, foam, ripples and lily pads ----------
    for (let y = 0; y < h; y++) {
      const cx = 74 + Math.sin(y * 0.05) * 8;
      pb.rect(cx - 16, y, 32, 1, C.w1);
      for (let x = cx - 9 | 0; x < cx + 9; x++) if (th(x, y) < 0.5) pb.px(x, y, C.w0); // deeper middle
      pb.rect(cx - 17, y, 2, 1, C.w2); if (y % 3) pb.px(cx - 15, y, C.w3); // foam on the lit bank
      pb.rect(cx + 15, y, 3, 1, C.w0);
      if (y % 7 === 0) pb.rect(cx - 8 + (y * 13 % 12), y, 5, 1, C.w2); if (y % 23 === 0) pb.rect(cx - 4, y + 1, 3, 1, C.w3);
    }
    for (let y = 0; y < h; y++) { const cx = 74 + Math.sin(y * 0.05) * 8; pb.rect(cx - 19, y, 2, 1, C.d0); pb.rect(cx + 18, y, 2, 1, C.d0); pb.px(cx + 20, y, y % 2 ? C.gs : C.g0); }
    for (const [lx, ly] of [[66, 46], [80, 70], [62, 148]]) { pb.ell(lx, ly, 4, 3, C.lily); pb.px(lx + 1, ly, C.w1); pb.px(lx + 2, ly - 1, C.w1); pb.px(lx - 2, ly - 1, C.g2); }
    pb.px(65, 46, '#ff9ac0'); // a flower on a lily pad
    for (const [rx, ry] of [[86, 90], [60, 132]]) { pb.ell(rx, ry, 3, 2, C.c2); pb.px(rx - 1, ry - 1, C.c3); pb.rect(rx - 4, ry + 2, 8, 1, C.w3); }
    const bridge = new PB(w, h);
    for (let x = 52; x < 100; x += 4) { bridge.rect(x, 104, 3, 18, C.wood); bridge.rect(x, 104, 3, 1, C.d2); bridge.rect(x + 3, 104, 1, 18, C.wood2); bridge.px(x + 1, 110 + (x % 5), C.wood2); }
    bridge.rect(50, 102, 52, 2, C.wood2); bridge.rect(50, 122, 52, 2, C.wood2); bridge.rect(50, 102, 52, 1, C.wood);
    for (const x of [49, 100]) for (const y of [100, 120]) { bridge.rect(x, y, 3, 5, C.wood2); bridge.px(x, y, C.d2); }
    for (let y = 124; y < 127; y++) for (let x = 52; x < 102; x++) if (th(x, y) < 0.5) pb.px(x, y, C.w0); // shadow on the water
    pb.draw(bridge.outline(OL));
    // ---------- cliff wall with blocks, cracks, moss and a cast shadow ----------
    const cliff = new PB(w, h);
    const cb = x => 34 + Math.round(Math.sin(x * 0.08) * 2 + Math.sin(x * 0.21));
    for (let x = 0; x < w; x++) { const bot = cb(x); cliff.rect(x, 0, 1, bot, C.c1); cliff.rect(x, bot - 5, 1, 5, C.c0); }
    // irregular rock chunks, lit from the top-left
    for (let i = 0; i < 70; i++) { const x = r() * w | 0, y = 3 + (r() * 24 | 0), rx = 4 + (r() * 6 | 0), ry = 2 + (r() * 3 | 0); cliff.ell(x + 1, y + 1, rx, ry, C.c0); cliff.ell(x, y, rx, ry, C.c1); cliff.ell(x - 1, y - 1, rx - 2, Math.max(1, ry - 1), C.c2); cliff.px(x - rx + 2, y - ry + 1, C.c3); if (r() < 0.3) { cliff.px(x + 1, y, C.c0); cliff.px(x + 2, y + 1, C.c0); } }
    for (let x = 0; x < w; x++) { const bot = cb(x); cliff.rect(x, bot - 5, 1, 5, C.c0); if (x % 9 < 4) cliff.px(x, bot - 6, C.c0); if ((x * 7) % 13 === 0) cliff.rect(x, bot - 9, 1, 4, C.c0); }
    for (let x = 0; x < w; x += 1) { if (r() < 0.6) cliff.px(x, 0, C.g2); if (r() < 0.4) cliff.px(x, 1, C.moss); }
    for (let i = 0; i < 18; i++) { const x = r() * w | 0, len = 3 + (r() * 8 | 0); for (let k = 0; k < len; k++) cliff.px(x + (k % 3 === 2 ? 1 : 0), k, k < 2 ? C.g2 : C.moss); } // hanging vines
    // dungeon mouth: arch, pillars, carved eye, inner darkness
    cliff.rect(198, 10, 34, 28, C.c2); cliff.rect(198, 10, 34, 1, C.c3);
    for (let k = 0; k < 4; k++) cliff.rect(200 + k * 8, 12, 7, 3, k % 2 ? C.c3 : C.c2);
    cliff.ell(215, 28, 11, 14, C.dark); cliff.rect(204, 28, 22, 12, C.dark);
    cliff.ell(215, 30, 7, 10, OL);
    cliff.rect(194, 14, 6, 26, C.c3); cliff.rect(230, 14, 6, 26, C.c3); cliff.rect(199, 14, 1, 26, C.c1); cliff.rect(235, 14, 1, 26, C.c1);
    for (const x of [194, 230]) for (let y = 20; y < 40; y += 6) cliff.rect(x, y, 5, 1, C.c2);
    cliff.ell(215, 9, 5, 3, C.c3); cliff.disc(215, 9, 1.5, C.red);
    // torches by the door
    for (const tx of [190, 240]) { cliff.rect(tx - 1, 24, 3, 6, C.wood2); cliff.rect(tx - 2, 22, 5, 2, C.c0); cliff.rect(tx - 1, 19, 3, 3, C.fire); cliff.px(tx, 18, C.fire); cliff.px(tx, 20, C.fire2); cliff.px(tx, 17, C.fire2); }
    // cliff casts a cool dithered shadow onto the grass below it
    for (let x = 0; x < w; x++) { const b = cb(x); for (let y = b; y < b + 5; y++) if (th(x, y) < (1 - (y - b) / 5) * 0.8) { const v = pb.get(x, y); if (v === c32(C.g1) || v === c32(C.g2) || v === c32(C.g3)) pb.px(x, y, C.g0); else if (v === c32(C.g0)) pb.px(x, y, C.gs); else if (v === c32(C.w1) || v === c32(C.w2)) pb.px(x, y, C.w0); else if (v === c32(C.d1) || v === c32(C.d2)) pb.px(x, y, C.d0); } }
    pb.draw(cliff.outline(OL));
    // warm torch light falloff on the ground (dithered, two steps)
    for (const tx of [190, 240]) for (let y = 30; y < 62; y++) for (let x = tx - 22; x < tx + 22; x++) { const d = Math.hypot(x - tx, (y - 32) * 1.3) / 22; if (d > 1) continue; const v = pb.get(x, y); if (th(x, y) > (1 - d) * 0.7) continue; if (v === c32(C.g1)) pb.px(x, y, C.g2); else if (v === c32(C.g2)) pb.px(x, y, C.g3); else if (v === c32(C.d1)) pb.px(x, y, C.d2); else if (v === c32(C.g0)) pb.px(x, y, C.g1); }
    // light falloff: grass gets cooler and darker away from the sun (bottom-right)
    for (let y = 40; y < 163; y++) for (let x = 0; x < w; x++) { const t = (x * 0.6 + y * 1.4 - 260) / 260; if (t <= 0 || th(x, y) > t * 0.45) continue; const v = pb.get(x, y); if (v === c32(C.g2)) pb.px(x, y, C.g1); else if (v === c32(C.g1) && t > 0.5) pb.px(x, y, C.g0); }
    // ---------- props ----------
    const obj = new PB(w, h);
    const shadow = (x, y, rx, ry) => { for (let yy = y - ry | 0; yy <= y + ry; yy++) for (let xx = x - rx | 0; xx <= x + rx; xx++) { const d = ((xx - x) / rx) ** 2 + ((yy - y) / ry) ** 2; if (d > 1) continue; const v = pb.get(xx, yy); const core = d < 0.55 || th(xx, yy) < 0.5; if (!core) continue; if (v === c32(C.g1) || v === c32(C.g2) || v === c32(C.g3)) pb.px(xx, yy, C.g0); else if (v === c32(C.g0)) pb.px(xx, yy, C.gs); else if (v === c32(C.d1) || v === c32(C.d2)) pb.px(xx, yy, C.d0); } };
    function tree(x, y) {
      shadow(x + 5, y + 9, 14, 5);
      obj.rect(x - 2, y + 2, 5, 8, C.tr); obj.rect(x + 2, y + 2, 1, 8, C.wood2); obj.px(x - 1, y + 5, C.wood); obj.px(x - 3, y + 9, C.tr); obj.px(x + 3, y + 9, C.tr);
      obj.disc(x, y - 6, 12, C.t1); obj.disc(x + 4, y - 2, 8, C.t0); obj.disc(x - 3, y - 9, 8, C.g1); obj.disc(x - 5, y - 11, 4, C.g2); obj.px(x - 6, y - 13, C.g3); obj.px(x - 7, y - 12, C.g3);
      for (let k = 0; k < 7; k++) { const a = r() * 6.28, d = 4 + r() * 6; obj.px(x + Math.cos(a) * d, y - 6 + Math.sin(a) * d, r() < 0.5 ? C.g2 : C.t0); }
      obj.px(x + 9, y - 6, C.t0); obj.px(x + 5, y + 2, C.gs);
    }
    for (const [x, y] of [[14, 54], [28, 80], [12, 150], [118, 160], [268, 66], [300, 90], [286, 150], [250, 165], [136, 52]]) tree(x, y);
    function bush(x, y) { shadow(x + 3, y + 5, 7, 3); obj.disc(x, y, 6, C.g1); obj.disc(x + 2, y + 2, 4, C.g0); obj.disc(x - 2, y - 2, 3, C.g2); obj.px(x - 3, y - 3, C.g3); obj.px(x + 4, y - 2, C.g2); obj.px(x - 4, y + 2, C.g0); obj.px(x + 1, y - 4, C.red); }
    for (const [x, y] of [[118, 74], [130, 78], [236, 120], [178, 140]]) bush(x, y);
    function rock(x, y) { shadow(x + 3, y + 3, 7, 3); obj.ell(x, y, 6, 4, C.c2); obj.ell(x + 1, y + 1, 5, 3, C.c1); obj.ell(x - 1, y - 1, 4, 2, C.c2); obj.px(x - 3, y - 2, C.c3); obj.px(x - 2, y - 2, C.c3); obj.px(x + 2, y, C.c0); obj.px(x + 3, y + 1, C.c0); obj.px(x - 4, y + 1, C.moss); obj.px(x - 3, y + 2, C.moss); }
    rock(258, 102); rock(190, 152);
    for (let i = 0; i < 30; i++) { const x = 110 + r() * 200 | 0, y = 50 + r() * 110 | 0; const c = [C.white, C.gold, '#ff9ac0'][i % 3]; pb.px(x, y, c); pb.px(x - 1, y, c); pb.px(x + 1, y, c); pb.px(x, y - 1, c); pb.px(x, y, C.gold); pb.px(x, y + 2, C.g0); }
    // treasure chest by the cave (glinting)
    shadow(249, 54, 9, 2);
    obj.rect(240, 44, 14, 10, C.wood); obj.rect(240, 44, 14, 4, C.wood2); obj.rect(240, 44, 14, 1, C.d2); obj.rect(246, 48, 2, 3, C.gold); obj.rect(240, 48, 14, 1, C.gold2); obj.rect(240, 44, 1, 10, C.gold2); obj.rect(253, 44, 1, 10, C.gold2);
    // NPC fisherman by the river with a hint bubble
    shadow(103, 139, 6, 2);
    obj.rect(98, 132, 6, 7, '#8a6a4a'); obj.rect(98, 132, 1, 7, '#a88a5a'); obj.disc(101, 129, 3, C.skin); obj.px(102, 129, OL); obj.rect(97, 125, 9, 2, '#d8c070'); obj.rect(99, 123, 5, 2, '#d8c070'); obj.rect(97, 126, 9, 1, '#a89040');
    obj.line(104, 133, 94, 120, C.wood2); obj.line(94, 120, 88, 136, C.w3);
    obj.rect(104, 112, 14, 9, C.white); obj.px(106, 121, C.white); obj.rect(107, 116, 1, 1, OL); obj.rect(110, 116, 1, 1, OL); obj.rect(113, 116, 1, 1, OL);
    pb.ring(88, 137, 3, C.w3); // ripple where the line meets the water
    // enemies: slimes and a spear-crab
    function slime(x, y, hit) { shadow(x + 2, y + 5, 8, 2); obj.ell(x, y, 7, 6, C.sl); obj.rect(x - 7, y, 15, 4, C.sl); obj.rect(x - 6, y + 2, 13, 2, C.sl2); obj.ell(x - 2, y - 3, 3, 2, C.sl3); obj.px(x - 3, y - 4, C.white); if (hit) { obj.px(x - 3, y, OL); obj.px(x - 1, y - 1, OL); obj.px(x + 2, y - 1, OL); obj.px(x + 4, y, OL); } else { obj.rect(x - 2, y - 1, 1, 2, OL); obj.rect(x + 2, y - 1, 1, 2, OL); } obj.rect(x - 6, y + 3, 13, 1, C.sl2); }
    slime(216, 108, true); slime(232, 94); slime(196, 132);
    function crab(x, y) { shadow(x + 2, y + 5, 10, 3); obj.ell(x, y, 8, 5, C.red); obj.ell(x + 1, y + 1, 7, 4, C.red2); obj.ell(x - 1, y - 1, 7, 4, C.red); obj.ell(x - 2, y - 2, 4, 2, '#ff7a7a'); obj.rect(x - 10, y - 2, 3, 3, C.red2); obj.rect(x + 8, y - 2, 3, 3, C.red2); for (const d of [-6, -2, 2, 6]) obj.px(x + d, y + 5, C.red2); obj.px(x - 2, y - 4, OL); obj.px(x + 2, y - 4, OL); obj.line(x + 10, y - 2, x + 18, y - 12, C.steel); obj.px(x + 18, y - 13, C.white); }
    crab(270, 124);
    // ---------- hero (16x20) facing right, sword swinging ----------
    const hx = 176, hy = 106;
    shadow(hx + 2, hy + 10, 7, 2);
    obj.rect(hx - 6, hy - 3, 4, 8, C.wood); obj.rect(hx - 6, hy - 3, 4, 1, C.d2); obj.px(hx - 5, hy, C.gold); // shield on the back
    obj.rect(hx - 4, hy - 2, 9, 9, C.hero); obj.rect(hx + 3, hy - 2, 2, 9, C.hero2); obj.rect(hx - 4, hy - 2, 2, 6, C.hero3);
    obj.rect(hx - 4, hy + 3, 9, 1, C.wood2); obj.px(hx, hy + 3, C.gold); // belt
    obj.rect(hx - 3, hy + 7, 3, 3, C.wood2); obj.rect(hx + 2, hy + 7, 3, 3, C.wood2); obj.px(hx - 3, hy + 7, C.wood); obj.px(hx + 2, hy + 7, C.wood);
    obj.disc(hx, hy - 6, 5, C.skin); obj.rect(hx + 2, hy - 4, 3, 2, C.skin2);
    obj.rect(hx - 5, hy - 11, 10, 4, C.hair); obj.rect(hx - 6, hy - 8, 3, 5, C.hair); obj.rect(hx - 8, hy - 5, 3, 7, C.hair2); obj.px(hx - 8, hy + 2, C.gold);
    obj.rect(hx - 4, hy - 11, 6, 1, C.hair3); obj.px(hx - 5, hy - 10, C.hair3); obj.px(hx - 6, hy - 7, C.hair3);
    obj.rect(hx + 3, hy - 7, 1, 2, OL); obj.px(hx + 1, hy - 4, '#ff9a9a');
    obj.rect(hx + 5, hy - 1, 3, 3, C.skin);
    pb.draw(obj.outline(OL));
    // sword + swing arc (white smear fading to cyan, no outline)
    for (let a = -1.1; a <= 0.6; a += 0.03) { for (let d = 9; d <= 22; d++) { const x = hx + 6 + Math.cos(a) * d, y = hy + Math.sin(a) * d; const fade = (a + 1.1) / 1.7; if (d > 15 + (1 - fade) * 4 || a > 0.4) { if (fade < 0.35 && th(x | 0, y | 0) > fade * 2.4) continue; pb.px(x, y, d > 19 ? C.w3 : d > 17 ? C.white : C.w2); } } }
    pb.line(hx + 7, hy, hx + 22, hy + 8, OL); pb.line(hx + 7, hy - 1, hx + 21, hy + 6, C.steel); pb.px(hx + 21, hy + 6, C.white); pb.rect(hx + 6, hy - 2, 2, 4, C.gold);
    // hit spark on the slime + flying grass clippings from the swing
    for (const [dx, dy] of [[0, 0], [-1, -1], [1, -1], [-1, 1], [1, 1], [-2, 0], [2, 0], [0, -2], [0, 2], [-3, -3], [3, -3], [3, 3]]) pb.px(208 + dx, 104 + dy, Math.abs(dx) + Math.abs(dy) > 3 ? C.gold : C.white);
    for (const [gx, gy] of [[200, 92], [204, 88], [196, 120], [202, 124], [210, 118]]) { pb.px(gx, gy, C.g3); pb.px(gx + 1, gy, C.g2); }
    for (const [dx, dy] of [[224, 112], [226, 110], [228, 113]]) pb.px(dx, dy, C.sl3); // slime goo knocked back
    // butterflies
    for (const [bx, by] of [[150, 64], [282, 112]]) { pb.px(bx, by, C.white); pb.px(bx + 2, by, C.white); pb.px(bx + 1, by + 1, OL); pb.px(bx, by - 1, '#ffb0d0'); pb.px(bx + 2, by - 1, '#ffb0d0'); }
    // ---------- foreground canopy overhang, top-right, partly out of frame (darker = closer) ----------
    const cc = [[322, 30, 20], [300, 10, 18], [276, -4, 16], [318, 56, 12], [262, -8, 10]];
    for (const [x, y, rr] of cc) pb.disc(x, y, rr + 1, C.gs2);
    for (const [x, y, rr] of cc) for (let yy = y - rr; yy < y + rr; yy++) for (let xx = x - rr; xx < x + rr; xx++) { const d = Math.hypot(xx - x, yy - y) / rr; if (d < 1) pb.px(xx, yy, d < 0.6 && th(xx, yy) < 0.45 ? C.t0 : C.gs); }
    for (let k = 0; k < 30; k++) { const [x, y, rr] = cc[k % 5]; const a = r() * 6.28, d = r() * rr * 0.8; pb.px(x + Math.cos(a) * d, y + Math.sin(a) * d, k % 2 ? C.t0 : C.gs2); }
    // ---------- HUD (own layout: bottom bar with a bevel) ----------
    pb.rect(0, 163, w, 17, C.dark); pb.rect(0, 163, w, 1, C.c2); pb.rect(0, 164, w, 1, C.c0);
    function heart(x, y, fill) { const shape = ['.##.##.', '#######', '#######', '.#####.', '..###..', '...#...']; shape.forEach((row, j) => [...row].forEach((ch, i) => { if (ch !== '#') return; const full = fill === 1 || (fill === 0.5 && i < 4); pb.px(x + i, y + j, full ? (j > 3 || i > 4 ? C.red2 : C.red) : C.c0); })); if (fill) { pb.px(x + 1, y + 1, '#ffb0b0'); pb.px(x + 2, y + 1, '#ffb0b0'); } }
    for (let i = 0; i < 6; i++) heart(6 + i * 9, 169, i < 4 ? 1 : i === 4 ? 0.5 : 0);
    pb.disc(72, 172, 3, C.gold); pb.rect(73, 171, 2, 3, C.gold2); pb.px(71, 171, C.white); ptext(pb, '023', 78, 170, C.white, 1, C.c0);
    // key count
    pb.ring(99, 170, 2.5, C.gold, 1); pb.rect(99, 172, 1, 4, C.gold); pb.px(100, 175, C.gold); pb.px(100, 173, C.gold); ptext(pb, 'x1', 103, 170, C.white, 1, C.c0);
    for (const [x, k] of [[262, 'A'], [290, 'B']]) { pb.rect(x, 166, 24, 12, C.c0); pb.rect(x + 1, 167, 22, 10, C.c1); pb.rect(x + 1, 167, 22, 1, C.c2); pb.rect(x + 1, 176, 22, 1, C.c0); ptext(pb, k, x + 2, 169, C.c3); }
    pb.line(272, 168, 276, 172, C.wood); pb.line(276, 172, 272, 176, C.wood); pb.line(272, 168, 272, 176, C.white); pb.line(270, 172, 280, 172, C.c3);
    pb.disc(302, 173, 3, C.c0); pb.px(301, 172, C.c2); pb.line(304, 170, 306, 168, C.gold); pb.px(307, 167, C.fire);
    // area name + mini compass (top), framed
    pb.rect(4, 4, 41, 13, C.c2); pb.rect(5, 5, 39, 11, C.dark); pb.rect(5, 5, 39, 1, C.c0); ptext(pb, 'MOSSFORD', 9, 8, C.steel, 1, C.c0);
    pb.rect(297, 4, 20, 20, C.c2); pb.rect(298, 5, 18, 18, C.dark); pb.ring(307, 14, 7, C.c2); pb.line(307, 9, 307, 14, C.red); pb.line(307, 14, 307, 18, C.c3); pb.px(307, 14, C.white);
    pb.snap([OL, C.dark, C.g0, C.g1, C.g2, C.g3, C.gs, C.gs2, C.d0, C.d1, C.d2, C.w0, C.w1, C.w2, C.w3, C.c0, C.c1, C.c2, C.c3, C.moss, C.t0, C.tr, C.wood, C.hero, C.hero2, C.hero3, C.hair, C.hair2, C.hair3, C.skin, C.skin2, C.steel, C.gold, C.gold2, C.sl, C.sl2, C.sl3, C.red, C.red2, C.fire, C.fire2, C.lily, '#ff9ac0', '#ffb0b0', '#d8c070', '#8a6a4a', C.white]);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
