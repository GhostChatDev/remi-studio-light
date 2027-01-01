// 01 Precision platformer — 16-bit pixel, 320x180 base, x6 nearest-neighbour
// Key light: low warm sun on the left. Shadows shift to cool purple-blue.
GENRES['01'] = {
  draw(ctx) {
    const w = 320, h = 180, r = RNG(11);
    const OL = '#140f22';
    const C = {
      sky: ['#24194a', '#33215a', '#4a2d6e', '#6a3576', '#8a3f7a', '#b04f7c', '#d0607a', '#e87a70', '#f59a6a', '#ffc080'],
      sun: '#fff4e0', sun2: '#ffe0a8', sun3: '#ffc080',
      haze: '#b05a84', haze2: '#9a5088',
      far: '#7a4a88', farL: '#8e5690', far2: '#6a4282',
      mid: '#3e2c64', midL: '#4e3874', midD: '#32255a',
      near: '#221838', near2: '#2f2450', near3: '#3c2c5c',
      st0: '#232842', st1: '#363f62', st2: '#4e5c86', st3: '#7a8cb4', stD: '#1a1c34', stW: '#c89a90',
      g0: '#2a6a40', g1: '#4aa04a', g2: '#94d454', g3: '#e0f080',
      moss: '#3a7a44',
      sp0: '#6a1a3a', sp1: '#c8344a', sp2: '#ff7a5a', sp3: '#ffd8a0', spD: '#4a1838',
      skin: '#ffc8a0', skin2: '#d88a70', jk: '#2ec4b6', jk2: '#178080', jkL: '#8af0e0', sc: '#ff3c5a', sc2: '#a81e46', hat: '#ffb020', hat2: '#c86a1a', boot: '#3a2a3a', bootL: '#6a4a5a',
      gem: '#7af0ff', gem2: '#2aa0e0', gem3: '#ffffff', flag: '#ffe14a', flag2: '#e08a1a', pole: '#c8c0d8', pole2: '#8a80a0', white: '#fff4e0',
      bone: '#e8dcc8', bone2: '#a89aa0', fl1: '#ff8ab0', fl2: '#ffe14a',
      fg: '#0d0a18', fg2: '#1a1228',
    };
    const PAL = [...new Set([OL, ...C.sky, ...Object.values(C).filter(v => typeof v === 'string')])];
    const pb = new PB(w, h);
    // helper: replace colours inside a region through a dither mask (used for shade / light)
    const MAPS = {};
    function remap(buf, x0, y0, ww, hh, map, dens = 1, test) {
      for (let y = y0; y < y0 + hh; y++) for (let x = x0; x < x0 + ww; x++) {
        if (x < 0 || y < 0 || x >= buf.w || y >= buf.h) continue;
        if (test && !test(x, y)) continue;
        if ((BAYER[y & 3][x & 3] + 0.5) / 16 >= dens) continue;
        const v = buf.d[y * buf.w + x]; if (!v) continue;
        const to = map[hex32(v)]; if (to) buf.d[y * buf.w + x] = c32(to);
      }
    }
    const SHADE = { [C.st3]: C.st2, [C.st2]: C.st1, [C.st1]: C.st0, [C.st0]: C.stD, [C.g2]: C.g1, [C.g1]: C.g0, [C.g0]: C.st0, [C.moss]: C.g0, [C.sp1]: C.sp0, [C.sp2]: C.sp1, [C.sp3]: C.sp2, [C.sp0]: C.spD, [C.g3]: C.g2 };

    // ---------- sky ----------
    pb.vgrad(0, 0, w, 120, C.sky);
    // the sun, low on the left, with dithered halo rings
    pb.glowD(66, 82, 46, [C.sky[7], C.sky[8], C.sky[9]], 0.55);
    pb.disc(66, 82, 12, C.sun2); pb.disc(65, 81, 9, C.sun);
    // thin cloud streaks lit from below
    for (const [x, y, len] of [[150, 46, 60], [196, 52, 40], [10, 60, 34], [228, 30, 46], [120, 66, 30]]) {
      pb.rect(x, y, len, 1, C.sky[6]); pb.rect(x + 4, y + 1, len - 10, 1, C.sky[8]); pb.rect(x + 8, y - 1, len - 22, 1, C.sky[5]);
    }
    // ---------- far hazy peaks (palest, lowest contrast) ----------
    const fy2 = x => 92 + Math.sin(x * 0.045 + 1.3) * 9 + Math.sin(x * 0.13) * 3;
    pb.poly([[0, 180], ...Array.from({ length: 81 }, (_, i) => [i * 4, fy2(i * 4)]), [w, 180]], C.haze);
    // far mountains, lit on the sun side
    const fy = x => 98 + Math.sin(x * 0.03) * 13 + Math.sin(x * 0.11) * 5;
    pb.poly([[0, 180], ...Array.from({ length: 81 }, (_, i) => [i * 4, fy(i * 4)]), [w, 180]], C.far);
    for (let x = 0; x < w; x++) {
      const y = Math.round(fy(x)), slope = fy(x + 1) - fy(x);
      if (slope > 0) pb.rect(x, y, 1, 2 + (x % 3 === 0 ? 1 : 0), C.farL); // faces toward the sun
      else pb.dith(x, y + 2, 1, 10, C.far, C.far2, 0.5);
    }
    // haze band at the mountain foot
    pb.vgrad(0, 112, w, 14, [C.far, C.haze2]);
    // ---------- mid pines ----------
    for (let i = 0; i < 19; i++) {
      const x = i * 18 + (r() * 8 | 0), base = 134 + (r() * 8 | 0), th = 30 + (r() * 20 | 0);
      pb.poly([[x, base - th], [x - 9, base], [x + 9, base]], C.mid);
      pb.poly([[x, base - th], [x + 9, base], [x + 2, base]], C.midD);
      for (let k = 1; k < 4; k++) { const yy = base - th + k * th / 4; pb.line(x - k * 2 - 1, yy, x, yy - 2, C.midL); }
      pb.px(x, base - th, C.midL);
    }
    pb.rect(0, 138, w, 50, C.mid);
    for (let y = 120; y < 146; y++) remap(pb, 0, y, w, 1, { [C.mid]: C.far2, [C.midD]: C.mid, [C.midL]: C.far2 }, 0.45 * Math.sin((y - 120) / 26 * Math.PI));
    // ---------- near background: ruined columns ----------
    for (const [x, top] of [[18, 70], [112, 52], [196, 64], [292, 44]]) {
      pb.rect(x, top, 14, 140, C.near); pb.rect(x, top, 2, 140, C.near3); pb.rect(x + 2, top, 2, 140, C.near2);
      for (let y = top + 8; y < 180; y += 12) { pb.rect(x, y, 14, 1, '#1c1430'); pb.px(x + 4 + (y % 7), y + 3, '#1c1430'); }
      // broken capital with a chipped corner
      pb.rect(x - 2, top - 3, 18, 4, C.near2); pb.rect(x - 2, top - 3, 18, 1, C.near3); pb.rect(x + 12, top - 4, 4, 1, C.near2); pb.px(x - 2, top - 3, C.near);
      // moss and a crack
      for (let k = 0; k < 6; k++) pb.px(x + (r() * 14 | 0), top + 1 + (r() * 4 | 0), C.midD);
      pb.line(x + 9, top + 20, x + 7, top + 28, '#1c1430');
    }
    // warm light shafts from the sun through the gaps
    function shaft(x0, wd, dens) {
      for (let y = 0; y < 150; y++) {
        const xs = x0 + y * 1.1, xe = xs + wd + y * 0.35;
        for (let x = Math.floor(xs); x < xe; x++) {
          if (x < 0 || x >= w) continue; if ((BAYER[y & 3][x & 3] + 0.5) / 16 >= dens * (1 - y / 150)) continue;
          const v = pb.d[y * w + x]; const m = { [C.mid]: C.midL, [C.midD]: C.mid, [C.far]: C.farL, [C.far2]: C.far, [C.near]: C.near2, [C.near2]: C.near3, [C.haze2]: C.haze, [C.sky[4]]: C.sky[5], [C.sky[5]]: C.sky[6], [C.sky[6]]: C.sky[7] }[hex32(v)];
          if (m) pb.d[y * w + x] = c32(m);
        }
      }
    }
    shaft(70, 8, 0.4); shaft(98, 5, 0.35); shaft(132, 10, 0.3);

    // ---------- play layer ----------
    const play = new PB(w, h);
    function block(x, y) {
      play.rect(x, y, 16, 16, C.st1);
      play.rect(x, y, 16, 1, C.st2); play.rect(x, y, 1, 16, C.st2);
      play.rect(x + 15, y, 1, 16, C.st0); play.rect(x, y + 15, 16, 1, C.st0);
      const o = ((y / 16) & 1) * 8;
      play.rect(x, y + 7, 16, 1, C.st0); play.rect(x + ((4 + o) % 16), y + 1, 1, 6, C.st0); play.rect(x + ((12 + o) % 16), y + 8, 1, 7, C.st0);
      play.rect(x, y + 8, 16, 1, C.st2);
      play.px(x + 2, y + 2, C.st3); play.px(x + 3, y + 2, C.st2);
      // cracks and chips
      const q = (x * 7 + y * 13) % 5;
      if (q === 0) { play.line(x + 6, y + 9, x + 9, y + 13, C.st0); play.px(x + 10, y + 13, C.st0); }
      if (q === 2) { play.line(x + 10, y + 2, x + 12, y + 5, C.st0); play.px(x + 11, y + 2, C.st2); }
      if (q === 3) { play.px(x + 14, y + 14, C.stD); play.px(x + 13, y + 14, C.st0); }
    }
    function grid(x0, x1, y0, y1, grassTop = true) {
      for (let x = x0; x < x1; x += 16) for (let y = y0; y < y1; y += 16) block(x, y);
      // ambient occlusion: deeper rows get darker (cool shadow)
      for (let y = y0 + 24; y < Math.min(180, y1); y++) remap(play, x0, y, x1 - x0, 1, SHADE, Math.min(1, (y - y0 - 24) / 10));
      // sun-facing left edge
      play.rect(x0, y0, 1, y1 - y0, C.st3);
      if (!grassTop) return;
      play.rect(x0, y0, x1 - x0, 3, C.g1); play.rect(x0, y0, x1 - x0, 1, C.g2);
      for (let x = x0; x < x1; x++) {
        const hv = (x * 37 + y0 * 11) % 9;
        // blades above the edge
        if (hv < 3) play.rect(x, y0 - 1, 1, 1, C.g2);
        if (hv === 0) play.px(x, y0 - 2, C.g1);
        // moss dripping down the face
        const d = hv < 4 ? 1 + (hv % 3) : (hv === 7 ? 4 : 0);
        if (d) play.rect(x, y0 + 3, 1, d, hv === 7 ? C.moss : C.g0);
      }
      // warm sunlit lip on the leading edge
      play.rect(x0, y0, 4, 1, C.g3); play.px(x0, y0 + 1, C.g3);
      for (let x = x0 + 5; x < x1; x += 9) play.px(x, y0, C.g3);
    }
    grid(0, 96, 128, 192);        // start ledge
    grid(96, 192, 160, 192);      // pit floor
    grid(176, 224, 112, 128);     // floating step
    grid(224, 320, 96, 192);      // goal ledge
    grid(96, 176, 0, 32, false);  // ceiling overhang
    // the overhang's underside is in shadow, with a mossy lip
    remap(play, 96, 24, 80, 8, SHADE, 0.6);
    for (let x = 96; x < 176; x += 3) play.rect(x, 31, 1, 1 + ((x * 5) % 3), C.moss);
    // flowers, a mushroom and pebbles on the ledges
    for (const [x, y, c] of [[14, 126, C.fl1], [30, 126, C.fl2], [52, 126, C.fl1], [236, 94, C.fl2], [300, 94, C.fl1], [286, 94, C.fl2]]) { play.px(x, y, c); play.px(x, y + 1, C.g0); }
    play.rect(40, 124, 4, 2, C.sp1); play.px(41, 124, C.white); play.rect(41, 126, 2, 2, C.bone);
    // spikes
    function spikeUp(x, y) { play.poly([[x, y + 8], [x + 4, y], [x + 8, y + 8]], C.sp1); play.poly([[x + 4, y], [x + 4, y + 8], [x + 1, y + 8]], C.sp2); play.px(x + 4, y + 1, C.sp3); play.rect(x, y + 7, 8, 1, C.sp0); }
    function spikeDown(x, y) { play.poly([[x, y], [x + 4, y + 8], [x + 8, y]], C.sp1); play.poly([[x, y], [x + 4, y + 8], [x + 3, y]], C.sp2); play.px(x + 4, y + 6, C.sp3); play.rect(x, y, 8, 1, C.sp0); }
    for (let x = 96; x < 176; x += 8) spikeUp(x, 152);
    for (let x = 100; x < 172; x += 8) spikeDown(x, 32);
    // a little skull past the spikes (the death counter's story)
    play.disc(183, 156.5, 3, C.bone); play.rect(181, 158, 5, 2, C.bone); play.px(182, 156, OL); play.px(184, 156, OL); play.px(182, 159, C.bone2); play.px(184, 159, C.bone2);
    play.rect(187, 158, 4, 1, C.bone2);
    // crumbling block on the step
    play.rect(184, 112, 2, 3, C.st0); play.line(196, 113, 200, 120, C.st0); play.line(200, 120, 197, 126, C.st0); play.px(201, 122, C.st0);
    // checkpoint flag (lit)
    play.rect(262, 60, 2, 36, C.pole); play.rect(263, 60, 1, 36, C.pole2);
    play.poly([[264, 61], [284, 65], [270, 68], [284, 72], [264, 75]], C.flag); play.poly([[264, 69], [284, 72], [264, 75]], C.flag2); play.line(266, 66, 276, 66, C.flag2);
    play.disc(263, 59, 2.5, C.white);
    play.rect(256, 92, 14, 4, C.st2); play.rect(256, 92, 14, 1, C.st3); play.rect(268, 93, 2, 3, C.st0);
    // collectible: a winged star-shard
    function shard(x, y) {
      play.poly([[x, y - 6], [x + 4, y], [x, y + 6], [x - 4, y]], C.gem); play.poly([[x, y - 6], [x, y + 6], [x + 4, y]], C.gem2); play.px(x - 1, y - 2, C.gem3); play.px(x - 2, y - 1, C.gem3);
      play.poly([[x - 5, y - 1], [x - 12, y - 6], [x - 10, y - 2], [x - 12, y], [x - 8, y + 1]], C.white); play.poly([[x + 5, y - 1], [x + 12, y - 6], [x + 10, y - 2], [x + 12, y], [x + 8, y + 1]], C.white);
      play.px(x - 9, y - 1, C.bone2); play.px(x + 9, y - 1, C.bone2);
    }
    shard(204, 78);
    const playO = play.outline(OL);

    // ---------- light & shadow on the world ----------
    pb.draw(playO);
    // glow around the lit flag and the shard
    pb.glowD(263, 60, 22, [C.sky[6], C.sky[8], C.sun3], 0.35, v => !!{ [c32(C.near)]: 1, [c32(C.near2)]: 1, [c32(C.mid)]: 1, [c32(C.midD)]: 1, [c32(C.far)]: 1, [c32(C.haze)]: 1, [c32(C.sky[6])]: 1, [c32(C.sky[5])]: 1, [c32(C.sky[7])]: 1, [c32(C.farL)]: 1 }[v]);
    pb.glowD(204, 78, 18, [C.far, C.gem2, C.gem], 0.3, v => v === c32(C.near) || v === c32(C.mid) || v === c32(C.midD) || v === c32(C.far) || v === c32(C.haze2) || v === c32(C.farL));
    // cast shadows (sun on the left -> shadows fall right): flag base, skull, the hero's shadow on the spikes
    remap(pb, 270, 93, 14, 3, SHADE, 0.8, (x, y) => x - 270 < (y - 92) * 5);
    remap(pb, 186, 157, 8, 3, SHADE, 0.7);
    remap(pb, 148, 150, 26, 10, SHADE, 1, (x, y) => ((x - 161) / 13) ** 2 + ((y - 156) / 5) ** 2 < 1);
    remap(pb, 196, 108, 18, 4, SHADE, 0.5, (x, y) => ((x - 205) / 9) ** 2 + ((y - 112) / 2) ** 2 < 1);
    // the overhang casts a shadow onto the column behind it
    remap(pb, 112, 32, 14, 30, { [C.near]: C.fg2, [C.near2]: C.near, [C.near3]: C.near2 }, 0.8);

    // ---------- the hero (sprite map, facing right, mid-dash-jump) ----------
    const HERO = [
      '..........WW............',
      '.........WWWHHHH........',
      '........HHHHHHHHHH......',
      '.......HHHHHHHHHHHH.....',
      '.......hhhhhhhhhhhhh....',
      '.......RRKKKKKKKKKK.....',
      '.......RKKKKKKKKEKK.....',
      '.......RKKKKKKKKEKKK....',
      '.......RkKKKKKKKKKKK....',
      '........kKKKKKKKPPK.....',
      '.SS......kkKKKKKKK...KK.',
      'SSSSSS....SSSSkkk...KKK.',
      '.sSSSSSSSSSSSSSJJ..JJK..',
      '...ssSSSSSSSSSJJJJJJJ...',
      '.....sssSSjLJJJJJJJJ....',
      '.......KKjjLJJJJJJJj....',
      '.......KKjjLJJJJJJjj....',
      '.........jjLJJJJJJj.....',
      '.........jjjjjjjjjjB....',
      '........jjjjj..jjjBBB...',
      '......jjjjj.....jBBBBB..',
      '....BBjjj........BBBB...',
      '...bBBBB................',
      '...bBBB.................',
    ];
    const HC = { R: C.hat2, W: C.white, H: C.hat, h: C.hat2, K: C.skin, k: C.skin2, E: OL, P: C.fl1, S: C.sc, s: C.sc2, J: C.jk, j: C.jk2, L: C.jkL, B: C.boot, b: C.bootL };
    function sprite(buf, map, x, y, tint) {
      map.forEach((row, j) => { for (let i = 0; i < row.length; i++) { const ch = row[i]; if (ch !== '.') buf.px(x + i, y + j, tint || HC[ch]); } });
    }
    const act = new PB(w, h);
    sprite(act, HERO, 139, 56);
    // warm rim light on the sun side (left / top)
    act.rim(v => ({ [C.hat]: C.flag, [C.hat2]: C.hat, [C.jk]: C.jkL, [C.jk2]: C.jk, [C.sc]: C.sp2, [C.sc2]: C.sc, [C.boot]: C.bootL }[v] || v), -1, 0);
    act.rim(v => ({ [C.hat]: C.sun2, [C.sc]: C.sp2, [C.jk]: C.jkL }[v] || v), 0, -1);
    const actO = act.outline(OL);
    // dash afterimages along the arc
    const gh = new PB(w, h);
    sprite(gh, HERO, 107, 82, C.sky[6]); sprite(gh, HERO, 123, 68, C.sun3);
    pb.drawChecker(gh);
    // speed lines behind the hero
    for (const [x, y, l] of [[118, 74, 14], [112, 80, 10], [124, 88, 12], [104, 92, 8]]) pb.line(x, y, x + l, y - l * 0.75, C.sun2);
    pb.draw(actO);

    // ---------- particles ----------
    const fx = new PB(w, h);
    // dust puff where the hero jumped from (two tones)
    for (const [dx, dy, rr, c] of [[86, 124, 3.5, C.bone2], [79, 125, 2.5, C.bone2], [93, 125, 2.5, C.bone2], [85, 123, 2.5, C.white], [79, 124, 1.5, C.white], [92, 124, 1.5, C.white]]) fx.disc(dx, dy, rr, c);
    fx.px(72, 121, C.white); fx.px(98, 120, C.white); fx.px(76, 118, C.bone2);
    // sparkles around the shard
    for (const [x, y] of [[193, 70], [216, 86], [210, 66]]) { fx.px(x, y, C.white); fx.px(x - 1, y, C.gem); fx.px(x + 1, y, C.gem); fx.px(x, y - 1, C.gem); fx.px(x, y + 1, C.gem); }
    // a few warm motes drifting in the sun shafts
    for (let i = 0; i < 16; i++) { const y = 20 + r() * 110 | 0, x = (70 + y * 1.1 + r() * 40) | 0; fx.px(x, y, r() < 0.5 ? C.sun2 : C.sky[8]); }
    // ---------- dark foreground framing ----------
    for (let x = -4; x < w; x += 5) {
      if (x > 64 && x < 252) continue;
      const hh = 5 + (r() * 12 | 0) + (x < 20 || x > 300 ? 8 : 0);
      fx.poly([[x, 181], [x + 2 + (r() * 3 | 0), 180 - hh], [x + 6, 181]], C.fg);
    }
    // big dark leaves leaning in from the bottom corners
    function leaf(x0, y0, len, ang, wd) {
      const ca = Math.cos(ang), sa = Math.sin(ang), pts = [];
      for (let t = 0; t <= 1.001; t += 0.1) pts.push([x0 + ca * len * t - sa * wd * Math.sin(t * Math.PI), y0 + sa * len * t + ca * wd * Math.sin(t * Math.PI)]);
      for (let t = 1; t >= -0.001; t -= 0.1) pts.push([x0 + ca * len * t + sa * wd * Math.sin(t * Math.PI) * 0.6, y0 + sa * len * t - ca * wd * Math.sin(t * Math.PI) * 0.6]);
      fx.poly(pts, C.fg); fx.line(x0, y0, x0 + ca * len * 0.85, y0 + sa * len * 0.85, C.fg2);
    }
    leaf(-6, 184, 46, -1.05, 6); leaf(-4, 186, 52, -0.7, 7); leaf(0, 186, 40, -0.35, 5); leaf(-8, 170, 30, -1.4, 4);
    leaf(326, 186, 44, -2.2, 6); leaf(324, 188, 34, -2.6, 5);
    pb.draw(fx);

    // ---------- HUD (pixel font, bevelled panels) ----------
    const hud = new PB(w, h);
    function panel(x, y, ww, hh) {
      hud.rect(x, y, ww, hh, OL); hud.rect(x + 1, y + 1, ww - 2, hh - 2, '#2b2246');
      hud.rect(x + 1, y + 1, ww - 2, 1, '#4a3a70'); hud.rect(x + 1, y + hh - 2, ww - 2, 1, '#1e1834');
      hud.px(x, y, 0); hud.px(x + ww - 1, y, 0); hud.px(x, y + hh - 1, 0); hud.px(x + ww - 1, y + hh - 1, 0);
    }
    panel(4, 4, 62, 14);
    // skull badge
    hud.disc(12, 9.5, 4, C.white); hud.rect(10, 12, 5, 3, C.white); hud.px(10, 9, OL); hud.px(13, 9, OL); hud.px(11, 13, OL); hud.px(13, 13, OL); hud.rect(9, 7, 1, 2, C.bone2);
    ptext(hud, '37', 20, 7, C.white, 1, OL);
    // clock
    hud.ring(36.5, 10.5, 4, C.flag, 1); hud.px(36, 8, C.flag); hud.px(36, 9, C.flag); hud.px(37, 10, C.flag);
    ptext(hud, '1:42', 43, 7, C.white, 1, OL);
    panel(246, 4, 70, 14);
    hud.poly([[254, 6], [258, 10], [254, 15], [250, 10]], C.gem); hud.poly([[254, 6], [254, 15], [258, 10]], C.gem2); hud.px(253, 9, C.white);
    ptext(hud, '2/5', 262, 7, C.white, 1, OL); ptext(hud, 'ROOM', 280, 7, '#a89ac8', 1, OL); ptext(hud, '7', 300, 7, C.flag, 1, OL);
    hud.rect(298, 6, 1, 9, '#4a3a70');
    pb.draw(hud);
    pb.snap([...PAL, '#2b2246', '#4a3a70', '#1e1834', '#a89ac8', '#1c1430']);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
