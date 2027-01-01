// 04b Run-and-gun, arcade pixel — late-90s arcade look, 384x216 base, x5 nearest-neighbour.
// Key light: warm sun from the upper left through the canopy; cool green mist in the shadows;
// a second hot light from the explosion on the right (orange rim on the enemies).
GENRES['04b'] = {
  draw(ctx) {
    const w = 384, h = 216, GY = 178, r = RNG(404);
    const OL = '#1b1220';
    const C = {
      mist: ['#dfe9cf', '#cbdcbd', '#b4cdab', '#9dbb9c'],
      far: ['#a9c3a6', '#97b498', '#86a68c'], farD: '#78987f',
      fol: ['#122a26', '#1c3a30', '#28503a', '#3a6a40', '#558a44', '#7aa84c', '#a6c85a'],
      trk: ['#2a2a2a', '#3e3a30', '#575040', '#746a50', '#948a64'],
      st: ['#2b2620', '#453b2c', '#64553c', '#857250', '#a8935f', '#c9b47c', '#e6d8a4'],
      stc: ['#3e4a40', '#56624f', '#707a62', '#8c9478', '#a8ae90', '#c4c8a8'],
      moss: ['#3c5a24', '#5a7a2c', '#86a23a', '#b4c850'],
      bag: ['#4a3a26', '#6e5636', '#93784a', '#b89c64', '#dcc68c'],
      skin: ['#4a2418', '#8a4630', '#c87850', '#f0a878', '#ffd6a8'],
      fire: ['#a02a12', '#e0561a', '#ff9a24', '#ffd84a', '#fff8d0'],
      smk: ['#2a2226', '#43383a', '#625450', '#857868', '#ab9e88', '#cfc4aa'],
      gun: ['#1c1c26', '#33344a', '#55586e', '#8a90a8', '#cdd2e2'],
      gold: ['#6a4210', '#b07a1c', '#e8b030', '#fff070'],
      // heroes
      p1v: ['#16244e', '#24408c', '#3a68c4', '#7aa8ec'],     // P1 blue tank top
      p1b: ['#8a3a08', '#d8780c', '#ffb428', '#ffe878'],     // P1 bandana
      hair: ['#1a1418', '#33262a', '#4e3a3a'],
      pant: ['#26242e', '#3c3a4a', '#585670', '#7a7894'],
      boot: ['#24160e', '#43291a', '#64402a', '#8a5e3c'],
      p2v: ['#5a1414', '#a8261e', '#e04a2a', '#ff8a5a'],     // P2 red vest
      p2h: ['#6a2a10', '#b85a18', '#ec9a2a', '#ffd660'],     // P2 hair
      // walker
      wk: ['#4a3010', '#8a5a18', '#c88a26', '#f0b83c', '#ffe680'],
      teal: ['#0e3a40', '#1a6a6a', '#2aa29a', '#7ae0c8'],
      // enemies
      en: ['#24163a', '#3e2660', '#5e3a8a', '#8660b0', '#b294d4'],
      helm: ['#2a3420', '#46552e', '#66783e', '#8ea054'],
      glass: ['#1a4a6a', '#2a8ab8', '#7ad8f0', '#e0fbff'],
      // hostage
      rag: ['#6a6050', '#9a8e74', '#c8bea0', '#efe8d0'],
      rope: ['#6a4a1c', '#a8803c', '#d8b468'],
      white: '#fff8ea', red: ['#6a1020', '#c02030', '#ff4a4a', '#ff9a8a'],
      hud: ['#0c1020', '#18203a', '#26345a', '#3a4e80', '#5a74b0'],
      cyan: ['#1a6a9a', '#3ab8e8', '#9af0ff'], lime: ['#2a7a2a', '#5ad04a', '#b8ff7a'],
    };
    const PAL = [OL];
    (function collect(o) { for (const v of Object.values(o)) { if (typeof v === 'string') PAL.push(v); else if (Array.isArray(v)) PAL.push(...v); } })(C);

    // ---------- helpers ----------
    const pb = new PB(w, h);
    const dth = (x, y, t) => (BAYER[y & 3][x & 3] + 0.5) / 16 < t;
    function remap(buf, x0, y0, ww, hh, map, dens = 1, test) {
      for (let y = y0; y < y0 + hh; y++) for (let x = x0; x < x0 + ww; x++) {
        if (x < 0 || y < 0 || x >= buf.w || y >= buf.h) continue;
        if (test && !test(x, y)) continue;
        if (!dth(x, y, dens)) continue;
        const v = buf.d[y * buf.w + x]; if (!v) continue;
        const to = map[hex32(v)]; if (to) buf.d[y * buf.w + x] = c32(to);
      }
    }
    // a map that shifts every ramp one step darker (cool shadow) or lighter
    function rampMap(dir) {
      const m = {};
      for (const v of Object.values(C)) if (Array.isArray(v)) for (let i = 0; i < v.length; i++) { const j = i + dir; if (j >= 0 && j < v.length) m[v[i]] = v[j]; else if (j < 0) m[v[i]] = OL; }
      return m;
    }
    const DARK = rampMap(-1), LIGHT = rampMap(1);
    // shade a mask with a ramp, light from the upper left: lit edge, mid, shadow band on the lower right
    function shadeInto(buf, m, ramp, ox = 0, oy = 0, o = {}) {
      const lw = o.lw ?? 1, dw = o.dw ?? 2, n = ramp.length;
      const L = ramp[Math.min(n - 1, (o.mid ?? 1) + 1)], M = ramp[o.mid ?? 1], D = ramp[Math.max(0, (o.mid ?? 1) - 1)], DD = ramp[0];
      const hi = o.hi ? ramp[n - 1] : null;
      const E = (x, y) => !m.get(x, y);
      for (let y = 0; y < m.h; y++) for (let x = 0; x < m.w; x++) {
        if (!m.get(x, y)) continue;
        let col = M;
        const litE = E(x - 1, y) || E(x, y - 1) || (lw > 1 && (E(x - 2, y) || E(x, y - 2)));
        const shE1 = E(x + 1, y) || E(x, y + 1);
        const shE2 = dw > 1 && (E(x + 2, y) || E(x, y + 2) || E(x + 1, y + 1));
        if (shE1) col = (o.deep && (E(x + 1, y) && E(x, y + 1))) ? DD : D;
        else if (shE2) col = dth(x, y, 0.5) ? D : M;
        else if (litE) col = (hi && E(x - 1, y) && E(x, y - 1)) ? hi : L;
        if (litE && !shE1) col = (hi && E(x - 1, y) && E(x, y - 1)) ? hi : L;
        if (o.sep) { const under = buf.get(x + ox, y + oy); if (under && (E(x + 1, y) || E(x, y + 1) || E(x - 1, y) || E(x, y - 1)) && !litE) col = o.sep; }
        buf.px(x + ox, y + oy, col);
      }
    }
    // draw a shape into a fresh mask, then shade it
    function part(buf, ramp, fn, o = {}) { const m = new PB(buf.w, buf.h); fn(m, '#ffffff'); shadeInto(buf, m, ramp, 0, 0, o); return m; }
    // thick line (limbs)
    function thick(b, x0, y0, x1, y1, r0, r1, col) {
      const n = Math.ceil(Math.hypot(x1 - x0, y1 - y0) * 2) + 1;
      for (let i = 0; i <= n; i++) { const t = i / n; b.disc(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, r0 + (r1 - r0) * t, col); }
    }
    // bigger 5x7 HUD font (our own glyphs)
    const F5 = {
      '0': ['01110', '10001', '10011', '10101', '11001', '10001', '01110'], '1': ['00100', '01100', '00100', '00100', '00100', '00100', '01110'],
      '2': ['01110', '10001', '00001', '00110', '01000', '10000', '11111'], '3': ['11110', '00001', '00001', '01110', '00001', '00001', '11110'],
      '4': ['00010', '00110', '01010', '10010', '11111', '00010', '00010'], '5': ['11111', '10000', '11110', '00001', '00001', '10001', '01110'],
      '6': ['00110', '01000', '10000', '11110', '10001', '10001', '01110'], '7': ['11111', '00001', '00010', '00100', '01000', '01000', '01000'],
      '8': ['01110', '10001', '10001', '01110', '10001', '10001', '01110'], '9': ['01110', '10001', '10001', '01111', '00001', '00010', '01100'],
      'A': ['01110', '10001', '10001', '11111', '10001', '10001', '10001'], 'C': ['01111', '10000', '10000', '10000', '10000', '10000', '01111'],
      'D': ['11110', '10001', '10001', '10001', '10001', '10001', '11110'], 'E': ['11111', '10000', '10000', '11110', '10000', '10000', '11111'],
      'G': ['01111', '10000', '10000', '10111', '10001', '10001', '01111'], 'I': ['11111', '00100', '00100', '00100', '00100', '00100', '11111'],
      'N': ['10001', '11001', '10101', '10011', '10001', '10001', '10001'], 'O': ['01110', '10001', '10001', '10001', '10001', '10001', '01110'],
      'P': ['11110', '10001', '10001', '11110', '10000', '10000', '10000'], 'R': ['11110', '10001', '10001', '11110', '10100', '10010', '10001'],
      'S': ['01111', '10000', '10000', '01110', '00001', '00001', '11110'], 'U': ['10001', '10001', '10001', '10001', '10001', '10001', '01110'],
      'T': ['11111', '00100', '00100', '00100', '00100', '00100', '00100'], 'L': ['10000', '10000', '10000', '10000', '10000', '10000', '11111'],
      'Y': ['10001', '10001', '01010', '00100', '00100', '00100', '00100'], 'H': ['10001', '10001', '10001', '11111', '10001', '10001', '10001'],
      'K': ['10001', '10010', '10100', '11000', '10100', '10010', '10001'], 'M': ['10001', '11011', '10101', '10101', '10001', '10001', '10001'],
      'W': ['10001', '10001', '10001', '10101', '10101', '11011', '10001'], 'B': ['11110', '10001', '10001', '11110', '10001', '10001', '11110'],
      '!': ['00100', '00100', '00100', '00100', '00100', '00000', '00100'], 'x': ['00000', '00000', '10001', '01010', '00100', '01010', '10001'],
      ' ': ['00000', '00000', '00000', '00000', '00000', '00000', '00000'], ':': ['00000', '00100', '00100', '00000', '00100', '00100', '00000'],
    };
    // text with a 1 px dark outline all round (reads on anything); top rows can use a second colour (two-tone arcade letters)
    function btext(b, str, x, y, col, col2, outline = OL) {
      const tw = str.length * 6 - 1, tmp = new PB(tw + 2, 9);
      let cx = 1;
      for (const ch of str) { const g = F5[ch] || F5[' ']; for (let j = 0; j < 7; j++) for (let i = 0; i < 5; i++) if (g[j][i] === '1') tmp.px(cx + i, 1 + j, j >= 4 && col2 ? col2 : col); cx += 6; }
      b.draw(tmp.outline(outline, true), x - 1, y - 1);
      return x + tw;
    }
    const btextW = s => s.length * 6 - 1;

    // =====================================================================
    // 1. SKY AND MIST (palest, coolest, lowest contrast)
    // =====================================================================
    pb.vgrad(0, 0, w, 150, [C.mist[0], C.mist[1], C.mist[2], C.mist[3]]);
    // far temple towers in the haze
    function tower(x, base, tw, th, col, colL) {
      let y = base, ww = tw;
      for (let k = 0; k < 5 && ww > 6; k++) { const sh = Math.round(th / 5); pb.rect(x - ww / 2, y - sh, ww, sh, col); pb.rect(x - ww / 2, y - sh, 2, sh, colL); y -= sh; ww -= 6; }
      pb.rect(x - 2, y - 6, 4, 6, col); pb.px(x, y - 7, col);
    }
    tower(250, 128, 54, 70, C.far[0], C.mist[2]);
    tower(330, 124, 40, 52, C.far[0], C.mist[2]);
    tower(196, 130, 30, 36, C.far[0], C.mist[2]);
    // far tree line: soft lumpy crowns
    for (let x = -10; x < w + 10; x += 9) { const y = 112 + Math.sin(x * 0.07) * 6 + (r() * 6 | 0); pb.disc(x, y, 9 + r() * 5, C.far[1]); }
    pb.rect(0, 116, w, 40, C.far[1]);
    for (let x = -10; x < w + 10; x += 7) { const y = 128 + Math.sin(x * 0.11 + 2) * 4 + (r() * 4 | 0); pb.disc(x, y, 7 + r() * 4, C.far[2]); }
    pb.rect(0, 130, w, 30, C.far[2]);
    // thin far trunks
    for (const x of [176, 214, 288, 312, 364]) { pb.rect(x, 60, 2, 80, C.far[1]); pb.px(x - 1, 90, C.far[1]); }
    // a far enemy gyrocopter patrolling in the haze (cool, low contrast)
    { const gx = 296, gy = 52, c = C.farD, c2 = C.far[2];
      pb.ell(gx, gy, 7, 3.5, c); pb.rect(gx - 16, gy - 1, 10, 2, c); pb.rect(gx - 18, gy - 4, 2, 5, c); pb.px(gx + 4, gy - 1, C.far[0]); pb.px(gx + 5, gy - 1, C.far[0]);
      pb.rect(gx - 1, gy - 6, 2, 3, c); pb.rect(gx - 12, gy - 7, 24, 1, c2); pb.rect(gx - 8, gy - 7, 16, 1, c);
      pb.line(gx - 3, gy + 3, gx - 5, gy + 6, c); pb.line(gx + 3, gy + 3, gx + 5, gy + 6, c); pb.rect(gx - 7, gy + 6, 14, 1, c); }
    // mist band at the foot of the far trees
    for (let y = 120; y < 150; y++) remap(pb, 0, y, w, 1, { [C.far[2]]: C.far[1], [C.far[1]]: C.far[0] }, 0.6 * Math.sin((y - 120) / 30 * Math.PI));

    // =====================================================================
    // 2. MID JUNGLE: big trunks, canopy, vines
    // =====================================================================
    function trunk(x, wd, top, base, ramp) {
      // slightly bent trunk with buttress roots
      for (let y = top; y < base; y++) {
        const bend = Math.sin(y * 0.03 + x) * 2, ww = wd + (y > base - 24 ? (y - (base - 24)) * 0.9 : 0);
        const x0 = Math.round(x + bend - ww / 2);
        for (let i = 0; i < ww; i++) {
          const t = i / ww; let c = ramp[2];
          if (t < 0.18) c = ramp[3]; else if (t > 0.72) c = ramp[1]; else if (t > 0.55 && dth(x0 + i, y, 0.5)) c = ramp[1];
          if (((x0 + i) * 3 + (y >> 2) * 7) % 11 === 0) c = ramp[1]; // bark streaks
          pb.px(x0 + i, y, c);
        }
      }
    }
    const trkFar = [C.far[2], C.farD, C.trk[2], C.trk[3]];
    trunk(206, 9, 0, 150, trkFar);
    trunk(300, 12, 0, 152, trkFar);
    trunk(150, 7, 0, 150, trkFar);
    // mid canopy: dark leaf masses across the top (under the HUD), lit on the upper left
    const can = new PB(w, h);
    for (let x = -10; x < w + 20; x += 6) {
      const y = 10 + Math.sin(x * 0.05) * 8 + Math.sin(x * 0.17) * 4 + (r() * 6 | 0);
      can.disc(x, y, 9 + r() * 6, '#ffffff');
    }
    can.rect(0, 0, w, 12, '#ffffff');
    shadeInto(pb, can, [C.fol[1], C.fol[2], C.fol[3], C.fol[4]], 0, 0, { dw: 3 });
    // leaf texture on the canopy
    for (let i = 0; i < 260; i++) { const x = r() * w | 0, y = r() * 26 | 0; if (can.get(x, y) && can.get(x, y + 2)) { pb.px(x, y, C.fol[3]); pb.px(x + 1, y + 1, C.fol[1]); } }
    // hanging vines with leaves, swinging in loops
    function vine(x0, y0, len, sway, col, leaf) {
      let px0 = x0, py0 = y0;
      for (let i = 0; i < len; i++) {
        const x = Math.round(x0 + Math.sin(i * 0.12) * sway), y = y0 + i;
        pb.px(x, y, col);
        if (i % 5 === 2) { pb.px(x + 1, y, leaf); pb.px(x + 2, y - 1, leaf); }
        if (i % 7 === 4) { pb.px(x - 1, y, leaf); pb.px(x - 2, y + 1, leaf); }
        px0 = x; py0 = y;
      }
      pb.px(px0, py0 + 1, leaf); pb.px(px0 - 1, py0 + 2, leaf);
    }
    // swooping vine loops between trunks (cool, far)
    function loop(x0, x1, y0, sag, col) { for (let x = x0; x <= x1; x++) { const t = (x - x0) / (x1 - x0); pb.px(x, Math.round(y0 + Math.sin(t * Math.PI) * sag), col); } }
    loop(152, 206, 30, 26, C.farD); loop(206, 300, 24, 34, C.farD); loop(210, 296, 28, 22, C.far[2]); loop(300, 384, 30, 20, C.farD);
    for (const [x, y, l, s] of [[170, 20, 60, 3], [236, 18, 76, 4], [262, 22, 44, 2], [322, 20, 68, 3], [352, 20, 40, 2]]) vine(x, y, l, s, C.fol[2], C.fol[3]);

    // light shafts from the upper left (lighten whatever they cross, dithered)
    function shaft(x0, wd, dens, len = 170) {
      for (let y = 10; y < len; y++) {
        const xs = x0 + (y - 10) * 0.55, xe = xs + wd + y * 0.08, f = dens * (1 - (y - 10) / len);
        for (let x = Math.floor(xs); x < xe; x++) {
          if (x < 0 || x >= w || !dth(x, y, f)) continue;
          const v = pb.d[y * w + x]; const m = { [C.far[2]]: C.far[1], [C.far[1]]: C.far[0], [C.far[0]]: C.mist[1], [C.mist[3]]: C.mist[2], [C.mist[2]]: C.mist[1], [C.mist[1]]: C.mist[0], [C.farD]: C.far[2], [C.trk[2]]: C.trk[3], [C.trk[3]]: C.trk[4], [C.fol[2]]: C.fol[3], [C.fol[1]]: C.fol[2] }[hex32(v)];
          if (m) pb.d[y * w + x] = c32(m);
        }
      }
    }
    shaft(150, 10, 0.55); shaft(196, 6, 0.45); shaft(250, 14, 0.4); shaft(320, 8, 0.35);

    // =====================================================================
    // 3. RUINS: a carved back wall across the middle, broken in places
    // =====================================================================
    const ruin = new PB(w, h);
    const wallTop = x => (x < 158 ? 146 : x < 238 ? 136 : x < 270 ? 150 : x < 316 ? 140 : 146) + ((x * 7) % 3 === 0 && (x < 158 || x >= 238) ? 1 : 0);
    for (let x = 96; x < w; x++) ruin.rect(x, wallTop(x), 1, GY - wallTop(x), '#ffffff');
    // shade the wall blocks: each block its own lit top and dark right/bottom seam
    for (let y = 128; y < GY; y++) for (let x = 96; x < w; x++) {
      if (!ruin.get(x, y)) continue;
      const row = Math.floor((y - 128) / 9), off = (row & 1) * 7, bx = (x - 96 + off) % 14, by = (y - 128) % 9;
      let c = C.st[3];
      if (by === 0 || bx === 0) c = C.st[4];
      if (by === 8 || bx === 13) c = C.st[1];
      else if (by === 7 || bx === 12) c = C.st[2];
      if (!ruin.get(x, y - 1)) c = C.st[5];
      // carved band with spirals on the tall section
      if (x >= 238 && x < 270 && y >= 150 && y < 158) c = (x + y) % 4 === 0 ? C.st[1] : C.st[2];
      ruin.px(x, y, c);
    }
    // carved glyph panels (our own simple sun-eye motif)
    for (const gx of [178, 214, 276, 290]) {
      const gy = gx < 260 ? 148 : 150;
      ruin.rect(gx, gy, 10, 10, C.st[2]); ruin.rect(gx + 1, gy + 1, 8, 8, C.st[3]);
      ruin.ring(gx + 5, gy + 5, 3.5, C.st[1]); ruin.px(gx + 5, gy + 5, C.st[1]); ruin.px(gx + 4, gy + 4, C.st[4]);
    }
    // the wall is further back: push it a step toward the mist (cooler, lower contrast)
    { const SC = {}; for (let i = 0; i < 6; i++) SC[C.st[i]] = C.stc[i]; remap(ruin, 0, 0, w, h, SC, 1); }
    pb.draw(ruin);
    // moss and ferns along the wall top
    for (let x = 96; x < w; x++) {
      const t = wallTop(x);
      if ((x * 13) % 5 < 3) pb.px(x, t, C.moss[2]);
      if ((x * 7) % 9 < 4) pb.rect(x, t + 1, 1, 1 + (x % 3), C.moss[1]);
      if ((x * 11) % 17 === 0) { pb.line(x, t, x - 3, t - 5, C.fol[4]); pb.line(x, t, x + 3, t - 4, C.fol[4]); pb.px(x, t - 3, C.fol[5]); }
    }
    // roots creeping down the wall
    for (const [x, y, l] of [[150, 140, 30], [238, 132, 40], [316, 138, 34]]) {
      for (let i = 0; i < l; i++) { const xx = Math.round(x + Math.sin(i * 0.25) * 2); pb.px(xx, y + i, C.trk[1]); pb.px(xx + 1, y + i, C.trk[2]); }
    }
    // cool shade at the foot of the wall
    for (let y = GY - 10; y < GY; y++) remap(pb, 96, y, w - 96, 1, DARK, (y - (GY - 10)) / 12);

    this._ctx = { pb, w, h, GY, r, OL, C, PAL, dth, remap, DARK, LIGHT, shadeInto, part, thick, btext, btextW, wallTop };
    this.drawFront(ctx);
  },
  drawFront(ctx) {
    const { pb, w, h, GY, r, OL, C, PAL, dth, remap, DARK, LIGHT, shadeInto, part, thick, btext, btextW } = this._ctx;
    // bushes and big leaves behind the ruin wall (mid plane, a little cooler than the play layer)
    const bush = new PB(w, h);
    for (let x = 90; x < w + 10; x += 11) { const y = this._ctx.wallTop(x) - 2 + (r() * 4 | 0); bush.disc(x, y, 6 + r() * 5, '#fff'); }
    const bushPB = new PB(w, h); shadeInto(bushPB, bush, [C.fol[1], C.fol[2], C.fol[3], C.fol[4]], 0, 0, { dw: 2 });
    for (let i = 0; i < 160; i++) { const x = 90 + r() * (w - 90) | 0, y = 110 + r() * 50 | 0; if (bush.get(x, y) && bush.get(x + 1, y + 2)) { bushPB.px(x, y, C.fol[4]); bushPB.px(x + 1, y + 1, C.fol[2]); } }
    // draw the bushes behind the wall: only where the wall isn't
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const v = bushPB.d[y * w + x]; if (v && y < this._ctx.wallTop(x) + 2) pb.d[y * w + x] = v; }

    this.head(); this.ground(); this.actors();
    const L = this._ctx.layers;
    // contact shadows on the floor / ledge (cool, dithered)
    const shadow = (cx, cy, rx, d = 0.9) => remap(pb, cx - rx, cy - 2, rx * 2, 4, DARK, d, (x, y) => ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / 2) ** 2 < 1);
    shadow(120, GY + 1, 16); shadow(196, 137, 22); shadow(220, GY + 1, 10); shadow(266, GY + 1, 9); shadow(304, GY + 1, 8, 0.5);
    this.fxBack();
    pb.draw(L.V.outline(OL)); pb.draw(L.HS.outline(OL)); pb.draw(L.E.outline(OL)); pb.draw(L.A.outline(OL));
    this.fxFront(); this.hud();
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  },
  // =====================================================================
  // THE GIANT STONE HEAD (our own idol: frog-jaguar face, ring eyes, crown discs, toothy mouth)
  // =====================================================================
  head() {
    const { pb, w, h, GY, r, OL, C, dth, remap, DARK, LIGHT, shadeInto, part, thick } = this._ctx;
    const hd = new PB(w, h), S = C.st;
    const ramp = [S[1], S[3], S[4], S[5], S[6]];
    // pedestal steps under the chin
    part(hd, [S[1], S[2], S[3], S[4]], (m, c) => { m.rect(-4, 150, 104, 30, c); m.rect(2, 140, 92, 12, c); }, { dw: 3 });
    for (let x = -4; x < 100; x++) { if (hd.get(x, 150)) hd.px(x, 150, S[1]); if (hd.get(x, 164)) hd.px(x, 164, S[2]); }
    for (const [x, y0, y1] of [[20, 151, 164], [52, 151, 164], [84, 151, 164], [36, 165, 180], [70, 165, 180], [30, 141, 150], [66, 141, 150]]) for (let y = y0; y < y1; y++) if (hd.get(x, y)) hd.px(x, y, S[1]);
    // ear spools (behind the face)
    part(hd, ramp, (m, c) => { m.disc(2, 86, 11, c); m.disc(96, 86, 11, c); });
    // the face block
    part(hd, ramp, (m, c) => { m.poly([[6, 52], [92, 52], [97, 70], [97, 96], [91, 126], [84, 140], [14, 140], [7, 126], [1, 96], [1, 70]], c); }, { dw: 3 });
    // stepped crown
    part(hd, ramp, (m, c) => { m.rect(0, 40, 98, 14, c); }, { dw: 2 });
    part(hd, ramp, (m, c) => { m.rect(8, 28, 82, 13, c); }, { dw: 2 });
    part(hd, ramp, (m, c) => { m.rect(20, 16, 58, 13, c); m.rect(38, 6, 22, 11, c); }, { dw: 2 });
    // heavy brow ridge
    part(hd, ramp, (m, c) => { m.poly([[4, 54], [94, 54], [92, 62], [52, 60], [46, 60], [6, 62]], c); }, { dw: 1, hi: true });
    // the bulging ring eyes
    for (const ex of [27, 71]) {
      part(hd, ramp, (m, c) => m.disc(ex, 74, 12, c), { dw: 3, hi: true });
      hd.ring(ex, 74, 12, S[1]); hd.ring(ex, 74, 8, S[2]); hd.ring(ex - 0.5, 73.5, 7, S[5]);
      hd.disc(ex + 1, 75, 4, S[0]); hd.disc(ex + 1, 75, 2.5, S[1]); hd.px(ex - 1, 73, S[3]);
    }
    // flat wide nose with spiral nostrils
    part(hd, ramp, (m, c) => { m.poly([[44, 64], [54, 64], [60, 98], [38, 98]], c); }, { dw: 2, hi: true });
    for (const nx of [42, 55]) { hd.ring(nx, 96, 3, S[1]); hd.px(nx, 96, S[0]); hd.px(nx + 1, 95, S[0]); }
    // the open grin: dark mouth, square teeth, a stone tongue that sticks out like a ledge
    hd.poly([[14, 108], [84, 108], [80, 132], [18, 132]], OL);
    hd.poly([[18, 112], [80, 112], [77, 129], [21, 129]], S[0]);
    for (let x = 18; x < 80; x += 8) { part(hd, [S[2], S[4], S[5], S[6]], (m, c) => m.rect(x, 108, 7, 7, c), { dw: 1 }); }
    for (let x = 24; x < 76; x += 9) { part(hd, [S[2], S[3], S[4], S[5]], (m, c) => m.rect(x, 125, 7, 6, c), { dw: 1 }); }
    // lip band around the mouth
    hd.line(13, 107, 85, 107, S[5]); hd.line(13, 107, 18, 133, S[2]); hd.line(85, 107, 80, 133, S[1]); hd.line(18, 133, 80, 133, S[1]);
    // cheek swirls (carved)
    for (const [cx, dir] of [[12, 1], [86, -1]]) { hd.ring(cx, 100, 5, S[2]); hd.ring(cx, 100, 2, S[2]); hd.px(cx + dir * 3, 96, S[5]); }
    // crown discs and a central sun plate
    for (const dx of [18, 49, 80]) { part(hd, ramp, (m, c) => m.disc(dx, 47, 5, c), { hi: true }); hd.ring(dx, 47, 5, S[1]); hd.px(dx, 47, S[1]); }
    for (const dx of [28, 49, 70]) { hd.ring(dx, 34, 3.5, S[2]); }
    hd.ring(49, 14, 6, S[2]); for (let a = 0; a < 8; a++) hd.px(49 + Math.cos(a * 0.785) * 8, 14 + Math.sin(a * 0.785) * 8, S[2]);
    // masonry seams: the head is built from blocks
    for (let y = 62; y < 150; y += 11) for (let x = 4; x < 94; x++) {
      const v = hd.get(x, y); if (!v) continue; const hx = hex32(v);
      if (hx === S[3] || hx === S[4]) { hd.px(x, y, S[2]); if (hd.get(x, y + 1) && hex32(hd.get(x, y + 1)) === S[3]) hd.px(x, y + 1, S[4]); }
    }
    for (let y = 62; y < 150; y += 11) for (const x of [16 + (y % 2) * 9, 44 + (y % 3) * 5, 70 + (y % 2) * 8]) for (let j = 1; j < 11; j++) {
      const v = hd.get(x, y + j); if (v && hex32(v) === S[3]) hd.px(x, y + j, S[2]);
    }
    // cracks and chips
    for (const [x0, y0, pts] of [[22, 56, [[4, 6], [2, 12], [6, 16]]], [80, 118, [[-3, 8], [1, 14]]], [60, 142, [[3, 5], [0, 8], [4, 12]]], [6, 70, [[3, 4], [2, 9]]]]) {
      let px0 = x0, py0 = y0; for (const [dx, dy] of pts) { hd.line(px0, py0, x0 + dx, y0 + dy, S[0]); px0 = x0 + dx; py0 = y0 + dy; }
    }
    hd.rect(92, 40, 6, 3, 0); hd.px(91, 41, 0); hd.rect(0, 150, 5, 4, 0); // chipped corners
    // cast shadows: under the crown tiers, under the brow, beside the nose, under the chin
    const sh = (x0, y0, ww, hh, d, test) => remap(hd, x0, y0, ww, hh, DARK, d, test);
    sh(8, 41, 84, 2, 1); sh(20, 29, 60, 2, 1); sh(38, 17, 22, 1, 1);
    sh(6, 62, 88, 3, 1);
    sh(54, 64, 14, 36, 1, (x, y) => x - 54 < (y - 62) * 0.3 + 2);
    sh(36, 98, 26, 2, 1);
    sh(0, 140, 100, 4, 1);
    for (const ex of [27, 71]) sh(ex - 12, 74, 26, 14, 0.55, (x, y) => Math.hypot(x - ex - 3, y - 76) < 12 && Math.hypot(x - ex, y - 74) < 12.5 && Math.hypot(x - ex + 2, y - 72) > 11);
    // broad light on the left half of the face (key light upper left)
    for (let y = 50; y < 140; y++) for (let x = 2; x < 30; x++) {
      const v = hd.get(x, y); if (!v || hex32(v) !== S[3]) continue;
      if (x < 22 || dth(x, y, (30 - x) / 9)) hd.px(x, y, S[4]);
    }
    // nose: lit left plane, darker right plane, a bright ridge
    hd.poly([[44, 64], [49, 64], [48, 98], [38, 98]], S[4]); hd.poly([[49, 64], [54, 64], [60, 98], [48, 98]], S[2]);
    hd.line(48, 65, 48, 97, S[5]); hd.line(44, 64, 38, 97, S[5]); hd.rect(38, 97, 22, 2, S[1]);
    for (const nx of [42, 55]) { hd.ring(nx, 95, 2.5, S[1]); hd.px(nx, 95, S[0]); }
    // brow ridge: bright top lip
    hd.line(6, 54, 94, 54, S[6]); hd.line(6, 55, 94, 55, S[5]);
    // cool shade on the right of the head (the key light is upper left)
    for (let y = 0; y < h; y++) for (let x = 60; x < 108; x++) {
      const v = hd.get(x, y); if (!v) continue;
      if (x > 82 || (x > 74 && dth(x, y, (x - 74) / 9))) { const to = DARK[hex32(v)]; if (to && to !== OL) hd.px(x, y, to); }
    }
    // moss on every top surface
    for (let x = 0; x < 100; x++) for (let y = 4; y < 150; y++) {
      const v = hd.get(x, y); if (!v || hd.get(x, y - 1)) continue;
      const k = (x * 17 + y * 5) % 7;
      if (k < 5) hd.px(x, y, C.moss[2]); if (k < 3) hd.px(x, y + 1, C.moss[1]); if (k === 0) { hd.px(x, y + 2, C.moss[1]); hd.px(x, y + 3, C.moss[0]); }
      if (k === 1) hd.px(x, y - 1, C.moss[3]);
    }
    // moss patches creeping down the cheeks and crown (dithered)
    for (const [mx, my, mr] of [[10, 44, 9], [34, 30, 7], [6, 84, 8], [86, 140, 10], [20, 140, 7], [64, 20, 6]]) {
      for (let y = my - mr; y < my + mr; y++) for (let x = mx - mr; x < mx + mr; x++) {
        const d = Math.min(Math.hypot(x - mx, y - my) / mr, Math.hypot(x - mx - mr * 0.6, y - my + mr * 0.4) / (mr * 0.6), Math.hypot(x - mx + mr * 0.5, y - my - mr * 0.5) / (mr * 0.55)) * (1 + 0.25 * Math.sin(x * 1.7 + y * 2.3)); if (d > 1 || !hd.get(x, y)) continue;
        if (d < 0.6 || dth(x, y, (1 - d) * 2)) hd.px(x, y, d < 0.35 && y < my ? C.moss[2] : C.moss[1]);
      }
    }
    // a sapling growing out of the crown
    hd.line(58, 6, 62, -4, C.trk[2]);
    for (const [lx, ly, d] of [[60, 0, -1], [63, -2, 1], [61, 3, 1]]) { hd.rect(lx + (d > 0 ? 1 : -3), ly, 3, 2, C.fol[4]); hd.px(lx + (d > 0 ? 1 : -3), ly, C.fol[5]); }
    pb.draw(hd.outline(OL));
    // thick roots crawling over the crown and down the right cheek
    const rt = new PB(w, h);
    function root(pts, r0, r1) { for (let i = 0; i < pts.length - 1; i++) { const t0 = i / (pts.length - 1), t1 = (i + 1) / (pts.length - 1); thick(rt, pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1], r0 + (r1 - r0) * t0, r0 + (r1 - r0) * t1, '#fff'); } }
    root([[-6, 12], [10, 22], [22, 26], [30, 40], [26, 58], [30, 66]], 3.4, 1);
    root([[104, 20], [94, 34], [98, 58], [100, 80], [94, 104], [98, 124], [92, 146]], 3.6, 1.2);
    root([[84, 2], [76, 18], [82, 40]], 2.4, 1);
    root([[-4, 120], [4, 132], [2, 152]], 2.6, 1.4);
    const rtP = new PB(w, h); shadeInto(rtP, rt, [C.trk[1], C.trk[2], C.trk[3], C.trk[4]], 0, 0, { dw: 1, hi: true });
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (rt.get(x, y) && (x * 5 + y * 3) % 13 === 0) rtP.px(x, y, C.trk[1]);
    pb.draw(rtP.outline(OL));
    // hanging vines over the face
    for (const [vx, vy, len] of [[34, 40, 30], [90, 40, 44], [14, 52, 22]]) {
      for (let i = 0; i < len; i++) { const x = Math.round(vx + Math.sin(i * 0.2) * 1.5); pb.px(x, vy + i, C.fol[2]); if (i % 4 === 1) { pb.px(x + 1, vy + i, C.fol[4]); pb.px(x + 2, vy + i - 1, C.fol[5]); } if (i % 6 === 3) pb.px(x - 1, vy + i, C.fol[3]); }
    }
  },
  // =====================================================================
  // ACTORS: P1 on foot, P2 riding the walker, the hostage, three grunts
  // =====================================================================
  actors() {
    const { pb, w, h, GY, r, OL, C, dth, remap, DARK, LIGHT, shadeInto, part, thick } = this._ctx;
    const limb = (b, pts, r0, r1, ramp, o) => part(b, ramp, (m, c) => { for (let i = 0; i < pts.length - 1; i++) { const t0 = i / (pts.length - 1), t1 = (i + 1) / (pts.length - 1); thick(m, pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1], r0 + (r1 - r0) * t0, r0 + (r1 - r0) * t1, c); } }, o);
    const poly = (b, pts, ramp, o) => part(b, ramp, (m, c) => m.poly(pts, c), o);
    const disc = (b, x, y, rr, ramp, o) => part(b, ramp, (m, c) => m.disc(x, y, rr, c), o);
    const rect = (b, x, y, ww, hh, ramp, o) => part(b, ramp, (m, c) => m.rect(x, y, ww, hh, c), o);
    const ell = (b, x, y, rx, ry, ramp, o) => part(b, ramp, (m, c) => m.ell(x, y, rx, ry, c), o);
    const FR = { mid: 2, hi: true }, BK = { mid: 1 };
    this._ctx.parts = { limb, poly, disc, rect, ell };

    // ---------------- P1: chunky commando, heavy gun at the hip ----------------
    const A = new PB(w, h);
    {
      const ox = 108, by = GY;
      limb(A, [[ox + 7, by - 18], [ox + 2, by - 11], [ox, by - 5]], 3.4, 2.8, C.pant, BK);
      poly(A, [[ox - 5, by - 6], [ox + 3, by - 6], [ox + 4, by], [ox - 6, by]], C.boot, BK);
      limb(A, [[ox + 12, by - 18], [ox + 18, by - 11], [ox + 20, by - 5]], 3.6, 3, C.pant, FR);
      poly(A, [[ox + 16, by - 7], [ox + 23, by - 7], [ox + 27, by - 2], [ox + 27, by], [ox + 15, by]], C.boot, FR);
      A.rect(ox + 15, by - 1, 13, 1, C.boot[0]); A.rect(ox - 6, by - 1, 10, 1, C.boot[0]);
      A.px(ox + 19, by - 5, C.boot[3]); A.px(ox + 21, by - 4, C.boot[3]);
      disc(A, ox + 18, by - 11, 2, C.pant, { mid: 3 });
      // back arm on the grip
      limb(A, [[ox + 5, by - 31], [ox + 4, by - 24], [ox + 11, by - 22]], 2.8, 2.4, C.skin, BK);
      // torso, bandolier, belt
      poly(A, [[ox + 2, by - 33], [ox + 9, by - 35], [ox + 17, by - 33], [ox + 19, by - 26], [ox + 16, by - 19], [ox + 4, by - 19], [ox + 1, by - 26]], C.p1v, { mid: 2, deep: true });
      for (let i = 0; i <= 12; i++) { const x = ox + 4 + i * 0.95, y = by - 33 + i * 1.1; A.px(x, y, C.boot[1]); A.px(x + 1, y, i % 2 ? C.gold[2] : C.gold[1]); if (i % 2) A.px(x + 1, y - 1, C.gold[3]); }
      rect(A, ox + 3, by - 21, 15, 3, C.boot, FR); A.rect(ox + 10, by - 21, 3, 3, C.gold[2]); A.px(ox + 11, by - 20, C.gold[0]);
      rect(A, ox + 4, by - 19, 4, 3, C.boot, BK);
      // neck and head
      rect(A, ox + 9, by - 37, 6, 3, C.skin, BK);
      poly(A, [[ox + 7, by - 46], [ox + 17, by - 47], [ox + 21, by - 42], [ox + 21, by - 37], [ox + 18, by - 34], [ox + 10, by - 34], [ox + 7, by - 38]], C.skin, { mid: 3, hi: true });
      poly(A, [[ox + 6, by - 45], [ox + 7, by - 50], [ox + 10, by - 48], [ox + 12, by - 53], [ox + 14, by - 49], [ox + 18, by - 51], [ox + 18, by - 47], [ox + 21, by - 45], [ox + 7, by - 44]], C.hair, { mid: 1 });
      // bandana with tails flapping back
      poly(A, [[ox + 5, by - 46], [ox - 4, by - 49], [ox - 1, by - 46], [ox - 6, by - 43], [ox + 5, by - 43]], C.p1b, { mid: 1 });
      rect(A, ox + 6, by - 47, 16, 3, C.p1b, FR);
      // face: determined brow, eye, nose, shouting mouth, stubble
      A.rect(ox + 15, by - 44, 4, 1, C.hair[0]); A.px(ox + 19, by - 43, C.hair[0]);
      A.px(ox + 16, by - 42, C.white); A.px(ox + 17, by - 42, C.white); A.px(ox + 18, by - 42, OL); A.px(ox + 18, by - 41, C.skin[1]);
      A.px(ox + 21, by - 41, C.skin[3]); A.px(ox + 22, by - 40, C.skin[2]); A.px(ox + 21, by - 39, C.skin[1]);
      A.rect(ox + 16, by - 38, 5, 3, OL); A.rect(ox + 17, by - 38, 4, 1, C.white); A.px(ox + 18, by - 36, C.red[1]);
      for (const [x, y] of [[ox + 11, by - 37], [ox + 13, by - 36], [ox + 15, by - 35], [ox + 12, by - 35], [ox + 20, by - 35]]) A.px(x, y, C.skin[2]);
      A.px(ox + 10, by - 41, C.skin[1]); A.px(ox + 10, by - 40, C.skin[2]);
      // the heavy gun: wooden stock, receiver, drum, shroud with holes, barrel
      poly(A, [[ox + 2, by - 28], [ox + 10, by - 28], [ox + 10, by - 23], [ox + 3, by - 22]], C.bag, { mid: 2 });
      rect(A, ox + 9, by - 30, 17, 7, C.gun, FR);
      rect(A, ox + 13, by - 33, 8, 2, C.gun, FR); A.px(ox + 13, by - 31, C.gun[1]); A.px(ox + 20, by - 31, C.gun[1]);
      disc(A, ox + 17, by - 20, 4.4, C.gun, { mid: 1 }); A.ring(ox + 17, by - 20, 2.5, C.gun[0]); A.px(ox + 16, by - 22, C.gun[3]);
      rect(A, ox + 26, by - 29, 12, 5, C.gun, FR); for (let x = ox + 27; x < ox + 37; x += 2) A.px(x, by - 27, C.gun[0]);
      rect(A, ox + 38, by - 28, 6, 3, C.gun, BK); rect(A, ox + 44, by - 29, 2, 5, C.gun, FR);
      A.rect(ox + 10, by - 30, 15, 1, C.gun[4]);
      // front arm with a big bicep and wristband
      limb(A, [[ox + 15, by - 32], [ox + 19, by - 26], [ox + 28, by - 27]], 3.2, 2.5, C.skin, { mid: 3, hi: true });
      disc(A, ox + 16, by - 30, 3.6, C.skin, { mid: 3, hi: true });
      rect(A, ox + 23, by - 29, 2, 4, C.p1b, FR);
      disc(A, ox + 28, by - 26, 2.3, C.skin, { mid: 3 });
      A.px(ox + 17, by - 31, C.skin[1]); A.px(ox + 18, by - 30, C.skin[2]); // muscle line
    }
    this._ctx.P1 = { mx: 154, my: GY - 27 };

    // ---------------- the walker (ride-able), P2 in the hatch ----------------
    const V = new PB(w, h);
    {
      const wx = 196, wy = 136;
      // back leg (darker), front leg
      for (const [hx, kx, ax, o] of [[wx - 10, wx - 3, wx - 10, BK], [wx + 8, wx + 16, wx + 9, FR]]) {
        limb(V, [[hx, wy - 15], [kx, wy - 9], [ax, wy - 3]], 3, 2.2, C.gun, o);
        disc(V, kx, wy - 9, 2.4, C.wk, o);
        poly(V, [[ax - 6, wy], [ax - 3, wy - 4], [ax + 3, wy - 4], [ax + 8, wy], [ax + 2, wy - 1], [ax, wy]], C.gun, o);
        V.line(hx + 1, wy - 14, kx, wy - 9, C.gun[3]);
      }
      // exhaust pipes with puffs
      rect(V, wx - 26, wy - 36, 3, 9, C.gun, FR); rect(V, wx - 22, wy - 39, 3, 10, C.gun, FR);
      // hull: a squat egg with a flat belly
      part(V, C.wk, (m, c) => { m.ell(wx, wy - 24, 24, 13, c); m.rect(wx - 20, wy - 24, 40, 9, c); }, { mid: 2, hi: true, deep: true, dw: 3 });
      // teal stripe, rivets, number plate, belly plate
      for (let x = wx - 24; x <= wx + 24; x++) for (let y = wy - 27; y < wy - 23; y++) { const v = V.get(x, y); if (!v) continue; const hx = hex32(v); const k = C.wk.indexOf(hx); if (k >= 0) V.px(x, y, C.teal[Math.max(0, Math.min(3, k - 1))]); }
      for (let x = wx - 18; x <= wx + 18; x += 6) { V.px(x, wy - 30, C.wk[4]); V.px(x + 1, wy - 29, C.wk[1]); V.px(x, wy - 19, C.wk[4]); }
      V.rect(wx - 16, wy - 22, 11, 7, C.wk[1]); V.rect(wx - 15, wy - 21, 9, 5, C.wk[3]);
      ptext(V, '07', wx - 14, wy - 21, C.teal[0]);
      V.rect(wx - 18, wy - 14, 36, 2, C.gun[1]); for (let x = wx - 16; x < wx + 18; x += 4) V.px(x, wy - 14, C.gun[3]);
      // glass viewport and the stubby mortar
      disc(V, wx + 17, wy - 27, 5, C.glass, { mid: 1, hi: true }); V.px(wx + 15, wy - 29, C.glass[3]); V.px(wx + 16, wy - 30, C.glass[3]); V.ring(wx + 17, wy - 27, 5, C.gun[1]);
      // stubby twin cannon under the viewport
      rect(V, wx + 14, wy - 20, 14, 3, C.gun, FR); rect(V, wx + 14, wy - 16, 12, 3, C.gun, BK);
      rect(V, wx + 27, wy - 21, 3, 5, C.gun, FR);
      disc(V, wx + 14, wy - 17, 4, C.wk, FR);
      // open hatch lid
      poly(V, [[wx - 16, wy - 38], [wx - 11, wy - 46], [wx - 8, wy - 45], [wx - 12, wy - 36]], C.wk, { mid: 1 });
      V.rect(wx - 10, wy - 38, 14, 3, C.gun[1]); V.rect(wx - 10, wy - 38, 14, 1, C.gun[3]);
      // P2: red vest, orange ponytail, goggles up, big grin, rifle at the shoulder
      const px0 = wx - 4, py0 = wy - 38;
      poly(V, [[px0 - 5, py0], [px0 - 4, py0 - 12], [px0 + 5, py0 - 13], [px0 + 7, py0], ], C.p2v, { mid: 2, deep: true });
      V.line(px0 - 3, py0 - 11, px0 + 4, py0 - 2, C.gold[2]);
      rect(V, px0 - 1, py0 - 15, 4, 3, C.skin, BK);
      poly(V, [[px0 - 5, py0 - 21], [px0 + 3, py0 - 23], [px0 + 7, py0 - 19], [px0 + 7, py0 - 15], [px0 + 4, py0 - 13], [px0 - 2, py0 - 13], [px0 - 5, py0 - 16]], C.skin, { mid: 3, hi: true });
      // hair: fringe + long ponytail streaming back
      poly(V, [[px0 - 6, py0 - 18], [px0 - 6, py0 - 23], [px0 - 2, py0 - 26], [px0 + 4, py0 - 26], [px0 + 8, py0 - 22], [px0 + 5, py0 - 22], [px0 + 1, py0 - 21], [px0 - 3, py0 - 18]], C.p2h, { mid: 2, hi: true });
      poly(V, [[px0 - 5, py0 - 23], [px0 - 12, py0 - 25], [px0 - 19, py0 - 21], [px0 - 15, py0 - 20], [px0 - 20, py0 - 16], [px0 - 12, py0 - 18], [px0 - 5, py0 - 18]], C.p2h, { mid: 1 });
      // goggles on the forehead
      V.rect(px0 - 2, py0 - 24, 9, 2, C.gun[1]); V.px(px0 + 1, py0 - 24, C.glass[2]); V.px(px0 + 4, py0 - 24, C.glass[2]); V.px(px0 + 1, py0 - 23, C.glass[1]); V.px(px0 + 4, py0 - 23, C.glass[1]);
      // eye (squinting, aiming), grin
      V.rect(px0 + 3, py0 - 19, 3, 1, C.p2h[0]); V.px(px0 + 4, py0 - 18, OL); V.px(px0 + 5, py0 - 18, OL);
      V.px(px0 + 8, py0 - 17, C.skin[3]);
      V.rect(px0 + 2, py0 - 15, 5, 2, OL); V.rect(px0 + 3, py0 - 15, 4, 1, C.white);
      V.px(px0 - 2, py0 - 17, C.skin[1]);
      // rifle: long and chunky, braced on the hatch rim
      rect(V, px0 - 4, py0 - 12, 8, 4, C.bag, { mid: 2 });
      rect(V, px0 + 2, py0 - 13, 16, 5, C.gun, FR); rect(V, px0 + 18, py0 - 12, 9, 3, C.gun, FR); rect(V, px0 + 27, py0 - 13, 2, 5, C.gun, FR);
      rect(V, px0 + 7, py0 - 16, 6, 2, C.gun, BK); V.px(px0 + 8, py0 - 16, C.glass[2]);
      rect(V, px0 + 9, py0 - 8, 3, 5, C.gun, BK);
      V.rect(px0 + 3, py0 - 13, 14, 1, C.gun[4]);
      limb(V, [[px0 + 4, py0 - 11], [px0 + 9, py0 - 7], [px0 + 15, py0 - 9]], 2.4, 2, C.skin, { mid: 3, hi: true });
      disc(V, px0 + 15, py0 - 9, 1.8, C.skin, { mid: 3 });
      this._ctx.P2 = { mx: px0 + 29, my: py0 - 11, cannon: [wx + 30, wy - 19] };
      this._ctx.WK = { wx, wy };
    }

    // ---------------- the hostage: tied up, waving, very happy ----------------
    const HS = new PB(w, h);
    {
      const hx = 222, by = GY;
      // kneeling legs
      limb(HS, [[hx - 2, by - 8], [hx + 4, by - 3], [hx - 4, by - 2]], 2.6, 2.2, C.rag, BK);
      poly(HS, [[hx - 9, by - 3], [hx - 3, by - 3], [hx - 3, by], [hx - 10, by]], C.skin, BK);
      // body in rags, with rope coils
      poly(HS, [[hx - 5, by - 19], [hx + 4, by - 19], [hx + 5, by - 7], [hx - 5, by - 6]], C.rag, { mid: 2, hi: true });
      for (const yy of [by - 16, by - 12, by - 9]) { HS.line(hx - 6, yy, hx + 5, yy - 1, C.rope[1]); HS.px(hx - 2, yy, C.rope[2]); HS.px(hx + 2, yy - 1, C.rope[0]); }
      // the snapped end of the rope, flicking away
      HS.line(hx + 5, by - 13, hx + 10, by - 16, C.rope[1]); HS.px(hx + 11, by - 17, C.rope[2]);
      // head: bald top, huge grey beard, joyful face
      disc(HS, hx, by - 23, 4.6, C.skin, { mid: 3, hi: true });
      poly(HS, [[hx - 4, by - 22], [hx + 5, by - 22], [hx + 4, by - 15], [hx, by - 13], [hx - 4, by - 16]], C.rag, { mid: 2, hi: true });
      HS.px(hx + 1, by - 25, OL); HS.px(hx + 3, by - 25, OL); HS.px(hx + 1, by - 26, C.rag[3]); HS.px(hx + 3, by - 26, C.rag[3]);
      HS.rect(hx + 1, by - 21, 3, 2, OL); HS.px(hx + 2, by - 20, C.red[2]);
      HS.px(hx + 5, by - 23, C.skin[2]);
      // waving arm, high up, with motion ticks
      limb(HS, [[hx - 4, by - 18], [hx - 8, by - 24], [hx - 7, by - 31]], 2, 1.8, C.skin, { mid: 3, hi: true });
      disc(HS, hx - 7, by - 32, 2.2, C.skin, { mid: 3 });
      this._ctx.HS = { hx, by };
    }

    // ---------------- grunts (our own: purple fatigues, pot helmets, round goggles) ----------------
    const E = new PB(w, h);
    const helmet = (b, x, y, flip = 1) => { part(b, C.helm, (m, c) => { m.ell(x, y, 6, 4, c); m.rect(x - 7, y, 14, 2, c); }, { mid: 2, hi: true }); b.px(x - 2 * flip, y - 3, C.helm[3]); b.rect(x - 7, y + 1, 14, 1, C.helm[0]); };
    // E1: panicking, flinging his arms up, helmet popping off
    {
      const ex = 268, by = GY;
      limb(E, [[ex + 2, by - 14], [ex + 7, by - 10], [ex + 12, by - 12]], 2.6, 2.2, C.en, BK);
      poly(E, [[ex + 11, by - 15], [ex + 16, by - 13], [ex + 14, by - 10], [ex + 10, by - 10]], C.boot, BK);
      limb(E, [[ex - 1, by - 14], [ex - 4, by - 8], [ex - 2, by - 4]], 2.8, 2.4, C.en, FR);
      poly(E, [[ex - 7, by - 4], [ex + 1, by - 4], [ex + 1, by], [ex - 8, by]], C.boot, FR);
      limb(E, [[ex + 4, by - 25], [ex + 10, by - 30], [ex + 9, by - 37]], 2.2, 1.8, C.en, BK);
      poly(E, [[ex - 5, by - 26], [ex + 5, by - 27], [ex + 6, by - 15], [ex - 3, by - 13]], C.en, { mid: 2, deep: true });
      rect(E, ex - 4, by - 16, 10, 2, C.helm, BK);
      limb(E, [[ex - 4, by - 25], [ex - 9, by - 30], [ex - 10, by - 37]], 2.3, 1.9, C.en, FR);
      disc(E, ex - 10, by - 38, 2, C.skin, { mid: 3 }); disc(E, ex + 9, by - 38, 1.9, C.skin, { mid: 2 });
      // head: huge eyes, tiny pupils, mouth a big O
      disc(E, ex, by - 31, 5.2, C.skin, { mid: 3, hi: true });
      E.rect(ex - 5, by - 34, 3, 3, C.white); E.rect(ex - 1, by - 34, 3, 3, C.white); E.px(ex - 4, by - 33, OL); E.px(ex, by - 33, OL);
      E.ell(ex - 2, by - 28.5, 2, 2.2, OL); E.px(ex - 2, by - 27, C.red[2]);
      E.px(ex + 4, by - 31, C.skin[2]);
      helmet(E, ex + 3, by - 45);
      // goggles dangling, sweat drops, shock ticks
      E.rect(ex + 1, by - 36, 6, 1, C.gun[1]);
      for (const [x, y] of [[ex - 7, by - 41], [ex + 7, by - 35], [ex - 8, by - 33], [ex + 5, by - 41]]) { E.px(x, y, C.glass[3]); E.px(x, y + 1, C.glass[2]); }
      // his dropped rifle, tumbling
      limb(E, [[ex - 15, by - 26], [ex - 21, by - 18]], 1.4, 1.4, C.gun, FR); E.rect(ex - 18, by - 23, 4, 2, C.bag[2]);
    }
    // E2: leaping at the heroes, knife up, all teeth
    {
      const ex = 300, by = 152;
      limb(E, [[ex + 3, by - 2], [ex + 9, by + 1], [ex + 13, by + 6]], 2.6, 2.2, C.en, BK);
      poly(E, [[ex + 11, by + 5], [ex + 16, by + 4], [ex + 17, by + 8], [ex + 12, by + 9]], C.boot, BK);
      limb(E, [[ex, by - 1], [ex - 2, by + 6], [ex + 4, by + 9]], 2.8, 2.3, C.en, FR);
      poly(E, [[ex + 2, by + 8], [ex + 8, by + 7], [ex + 9, by + 11], [ex + 1, by + 11]], C.boot, FR);
      limb(E, [[ex + 5, by - 11], [ex + 10, by - 9], [ex + 12, by - 4]], 2.2, 1.8, C.en, BK);
      poly(E, [[ex - 4, by - 13], [ex + 6, by - 14], [ex + 6, by - 1], [ex - 3, by]], C.en, { mid: 2, deep: true });
      rect(E, ex - 3, by - 3, 9, 2, C.helm, BK);
      limb(E, [[ex - 3, by - 12], [ex - 8, by - 17], [ex - 11, by - 23]], 2.3, 1.9, C.en, FR);
      disc(E, ex - 11, by - 24, 2.1, C.skin, { mid: 3 });
      // knife
      E.line(ex - 11, by - 26, ex - 13, by - 32, C.gun[4]); E.line(ex - 10, by - 26, ex - 12, by - 32, C.gun[3]); E.px(ex - 13, by - 33, C.white); E.rect(ex - 13, by - 26, 4, 1, C.boot[1]);
      disc(E, ex - 1, by - 19, 5.2, C.skin, { mid: 3, hi: true });
      helmet(E, ex - 1, by - 24);
      // goggles on, angry brows, wide toothy yell
      E.rect(ex - 7, by - 22, 5, 3, C.gun[0]); E.rect(ex - 6, by - 21, 3, 1, C.glass[2]); E.px(ex - 6, by - 21, C.glass[3]);
      E.rect(ex - 6, by - 16, 5, 3, OL); E.rect(ex - 6, by - 16, 5, 1, C.white); E.rect(ex - 6, by - 14, 5, 1, C.white);
      E.px(ex + 2, by - 19, C.skin[1]);
    }
    // E3: blown sky-high by the blast, upside down
    {
      const ex = 350, ey = 92;
      limb(E, [[ex, ey - 2], [ex - 5, ey - 9], [ex - 3, ey - 14]], 2.4, 2, C.en, BK);
      limb(E, [[ex + 3, ey - 2], [ex + 8, ey - 8], [ex + 13, ey - 10]], 2.6, 2.2, C.en, FR);
      poly(E, [[ex - 6, ey - 17], [ex - 1, ey - 16], [ex - 1, ey - 13], [ex - 6, ey - 13]], C.boot, BK);
      poly(E, [[ex + 12, ey - 13], [ex + 17, ey - 12], [ex + 16, ey - 8], [ex + 12, ey - 9]], C.boot, FR);
      poly(E, [[ex - 3, ey - 2], [ex + 6, ey - 3], [ex + 6, ey + 10], [ex - 4, ey + 10]], C.en, { mid: 2, deep: true });
      limb(E, [[ex - 3, ey + 8], [ex - 9, ey + 6], [ex - 12, ey + 1]], 2, 1.7, C.en, FR);
      limb(E, [[ex + 6, ey + 8], [ex + 11, ey + 12], [ex + 15, ey + 9]], 2, 1.7, C.en, BK);
      disc(E, ex - 12, ey, 1.8, C.skin, { mid: 3 }); disc(E, ex + 15, ey + 9, 1.8, C.skin, { mid: 2 });
      disc(E, ex + 1, ey + 15, 5, C.skin, { mid: 3, hi: true });
      // dizzy face (upside down): X eyes, tongue out
      for (const [x, y] of [[ex - 2, ey + 16], [ex + 2, ey + 16]]) { E.px(x - 1, y - 1, OL); E.px(x + 1, y + 1, OL); E.px(x, y, OL); E.px(x + 1, y - 1, OL); E.px(x - 1, y + 1, OL); }
      E.rect(ex - 1, ey + 12, 4, 1, OL); E.px(ex + 1, ey + 11, C.red[2]);
      helmet(E, ex + 10, ey + 26);
    }
    { const RIM = {}; for (const k of ['en', 'skin', 'helm', 'boot']) { const rr = C[k]; for (let i = 0; i < rr.length; i++) RIM[rr[i]] = k === 'en' ? (i < 2 ? C.en[3] : C.p2v[3]) : rr[Math.min(rr.length - 1, i + 2)]; }
      const src = new Uint32Array(E.d);
      for (let y = 0; y < h; y++) for (let x = 285; x < w; x++) { const v = src[y * w + x]; if (!v || src[y * w + x + 1]) continue; const to = RIM[hex32(v)]; if (to) { E.px(x, y, to); } } }
    this._ctx.layers = { A, V, HS, E };
  },
  // =====================================================================
  // FX behind the actors: the blown-up enemy sandbag nest, fireball, chunky smoke
  // =====================================================================
  fxBack() {
    const { pb, w, h, GY, r, OL, C, dth, remap, DARK, LIGHT, shadeInto, part, thick } = this._ctx;
    // chunky smoke column: big round puffs, lit on the upper left, darker as they rise
    const puff = (b, x, y, rr, ramp, mid = 2) => { const m = new PB(w, h); m.disc(x, y, rr, '#fff'); shadeInto(b, m, ramp, 0, 0, { mid, dw: 3, hi: true }); };
    const S = new PB(w, h);
    for (const [x, y, rr, k] of [[356, 74, 9, 1], [344, 82, 8, 1], [368, 86, 10, 1], [352, 96, 11, 2], [372, 104, 10, 2], [338, 104, 9, 2], [358, 118, 12, 3], [376, 126, 10, 3], [340, 128, 10, 3], [384, 112, 8, 2]])
      puff(S, x, y, rr, C.smk, k);
    pb.draw(S.outline(c => DARK[hex32(c)] || OL));
    // the nest: a broken sandbag wall
    const N = new PB(w, h);
    for (const [bx, by] of [[318, GY - 5], [331, GY - 5], [370, GY - 5], [376, GY - 12], [326, GY - 12]]) { const m = new PB(w, h); m.ell(bx + 6, by, 7, 4.5, '#fff'); shadeInto(N, m, [C.bag[1], C.bag[2], C.bag[3], C.bag[4]], 0, 0, { dw: 2, hi: true }); N.line(bx + 4, by - 3, bx + 4, by + 3, C.bag[2]); }
    pb.draw(N.outline(OL));
    // fireball: layered blobs, hottest in the middle, dithered edges between bands
    const F = new PB(w, h);
    const blobs = [[352, 160, 17], [338, 166, 11], [366, 164, 13], [350, 146, 11], [362, 150, 9], [344, 152, 8]];
    for (const [x, y, rr] of blobs) F.disc(x, y, rr, C.fire[0]);
    for (const [x, y, rr] of blobs) for (let yy = y - rr; yy < y + rr; yy++) for (let xx = x - rr; xx < x + rr; xx++) {
      const d = Math.hypot(xx - x, yy - y) / rr; if (d > 1) continue;
      const k = d < 0.35 ? 4 : d < 0.55 ? 3 : d < 0.78 ? 2 : 1;
      const cur = C.fire.indexOf(hex32(F.get(xx, yy)));
      const kk = (d > 0.3 && dth(xx, yy, 0.5)) ? Math.max(1, k - 1) : k;
      if (kk > cur) F.px(xx, yy, C.fire[kk]);
    }
    pb.draw(F.outline(C.fire[0]));
    // the blast lights the wall and floor around it (warm falloff)
    { const WM = {}; for (let i = 0; i < 6; i++) { WM[C.stc[i]] = C.st[Math.min(6, i + 1)]; WM[C.st[i]] = C.st[i + 1]; } for (let i = 0; i < 6; i++) WM[C.fol[i]] = C.fol[i + 1];
      remap(pb, 290, 110, 94, 106, WM, 1, (x, y) => { const d = Math.hypot(x - 352, (y - 160) * 1.3) / 60; return d < 1 && dth(x, y, (1 - d) * 1.3); }); }
    // flying sandbags and stone chunks
    const D = new PB(w, h);
    for (const [x, y, a] of [[322, 128, 0.4], [384 - 10, 140, -0.5], [334, 112, 1.2]]) { const m = new PB(w, h); m.ell(x, y, 5, 3, '#fff'); shadeInto(D, m, C.bag, 0, 0, { mid: 2 }); }
    for (const [x, y] of [[316, 146], [330, 138], [375, 132], [360, 128], [312, 160], [383, 150]]) { D.rect(x, y, 3, 2, C.st[4]); D.px(x, y, C.st[5]); D.px(x + 2, y + 1, C.st[2]); }
    pb.draw(D.outline(OL));
    // P1's bullet stream (drawn behind the actors so it passes behind the hostage)
    const { P1 } = this._ctx; const B = new PB(w, h);
    for (let i = 0; i < 8; i++) { const x = P1.mx + 16 + i * 13, y = P1.my + (i % 3 === 1 ? -1 : i % 3 === 2 ? 1 : 0); B.rect(x, y, 6, 1, C.fire[4]); B.rect(x - 3, y, 3, 1, C.fire[3]); B.px(x + 6, y, C.white); }
    pb.draw(B.outline(OL));
  },
  // =====================================================================
  // FX in front: muzzle flashes, bullets, shell casings, power-up, sparks, foreground framing
  // =====================================================================
  fxFront() {
    const { pb, w, h, GY, r, OL, C, dth, remap, DARK, LIGHT, shadeInto, part, thick, P1, P2, HS } = this._ctx;
    const X = new PB(w, h);
    // muzzle flash: a hot star with a white core
    function flash(x, y, s, dir = 1) {
      const st = (r1, r2, n, rot) => { const pts = []; for (let i = 0; i < n * 2; i++) { const a = rot + i * Math.PI / n, rr = i % 2 ? r2 : r1; pts.push([x + Math.cos(a) * rr * (Math.cos(a) * dir > 0 ? 1.5 : 0.8), y + Math.sin(a) * rr * 0.9]); } return pts; };
      X.poly(st(9 * s, 3.5 * s, 7, 0.2), C.fire[1]); X.poly(st(7 * s, 3 * s, 7, 0.2), C.fire[2]); X.poly(st(4.5 * s, 2.2 * s, 6, 0.5), C.fire[3]); X.disc(x + dir, y, 2.2 * s, C.fire[4]);
    }
    flash(P1.mx + 4, P1.my, 1.15); flash(P2.mx + 3, P2.my, 0.9);
    // P1's stream of bullets (bright, long, fast) and P2's
    for (let i = 0; i < 6; i++) { const x = P2.mx + 13 + i * 15, y = P2.my + (i % 2); X.rect(x, y, 6, 1, C.fire[4]); X.rect(x - 3, y, 3, 1, C.fire[3]); }
    // ricochets and dust where P1's bullets hit the floor near the panicking grunt
    for (const [x, y] of [[258, GY - 2], [276, GY - 3]]) { X.px(x, y - 3, C.fire[4]); X.px(x - 2, y - 2, C.fire[3]); X.px(x + 2, y - 2, C.fire[3]); X.px(x - 1, y - 5, C.fire[3]); X.px(x + 1, y - 5, C.fire[2]); }
    // smoke ring from the walker's cannon
    const [cx, cy] = P2.cannon;
    for (const [dx, dy, rr, c] of [[4, -1, 3.5, C.smk[4]], [9, -3, 3, C.smk[5]], [6, 2, 2.5, C.smk[4]]]) X.disc(cx + dx, cy + dy, rr, c);
    X.disc(cx + 3, cy - 2, 1.5, C.smk[5]);
    // shell casings spinning out of P1's gun and lying on the floor
    for (const [x, y, v] of [[128, 140, 0], [123, 133, 1], [116, 130, 0], [109, 132, 1], [104, 138, 0], [118, 177, 1], [134, 176, 0], [146, 177, 1], [96, 177, 0], [140, 177, 0]]) {
      if (v) { X.rect(x, y, 1, 2, C.gold[2]); X.px(x, y, C.gold[3]); } else { X.rect(x, y, 2, 1, C.gold[2]); X.px(x + 1, y, C.gold[3]); }
    }
    // dust kicked up by the panicking grunt and under the walker's feet
    for (const [x, y, rr] of [[282, GY - 3, 2.5], [287, GY - 5, 2], [277, GY - 2, 2], [292, GY - 7, 1.5]]) X.disc(x, y, rr, C.bag[4]);
    // power-up from the hostage: a capsule with our weapon letter R (rail gun), sparkling
    const ux = HS.hx + 14, uy = GY - 13;
    part(X, C.red, (m, c) => { m.rect(ux, uy, 11, 11, c); }, { mid: 1, hi: true });
    X.rect(ux + 2, uy + 2, 7, 7, C.white);
    ptext(X, 'R', ux + 4, uy + 3, C.red[1]);
    X.px(ux, uy, 0); X.px(ux + 10, uy, 0); X.px(ux, uy + 10, 0); X.px(ux + 10, uy + 10, 0);
    for (const [x, y] of [[ux - 3, uy - 2], [ux + 13, uy + 1], [ux + 6, uy - 5]]) { X.px(x, y, C.white); X.px(x - 1, y, C.fire[3]); X.px(x + 1, y, C.fire[3]); X.px(x, y - 1, C.fire[3]); X.px(x, y + 1, C.fire[3]); }
    // bounce ticks
    X.px(ux - 1, GY - 1, C.white); X.px(ux + 11, GY - 1, C.white); X.px(ux - 2, GY, C.white); X.px(ux + 12, GY, C.white);
    // hostage's happy sparkle and waving ticks
    X.line(HS.hx - 12, HS.by - 33, HS.hx - 14, HS.by - 35, C.white); X.line(HS.hx - 3, HS.by - 35, HS.hx - 1, HS.by - 37, C.white);
    // score pop over the flying grunt
    ptext(X, '500', 330, 66, C.fire[3], 1, OL);
    pb.draw(X.outline(c => (c === c32(C.fire[1]) || c === c32(C.fire[2])) ? C.fire[0] : OL));
    // rim light from the blast on the right side of the grunts (warm)
    // (done by lightening ramp colours whose right neighbour is empty)
    // falling leaves
    for (const [x, y, k] of [[180, 60, 0], [262, 96, 1], [318, 54, 0], [140, 100, 1], [236, 40, 0]]) { pb.px(x, y, C.fol[5]); pb.px(x + 1, y + (k ? 1 : -1), C.fol[4]); }

    // ---------- dark foreground framing: rubble, ferns, a hanging leaf mass ----------
    const FG = new PB(w, h), fg = '#0f1e1a', fg2 = '#1b2e26';
    function leaf(x0, y0, len, ang, wd, col = fg) {
      const ca = Math.cos(ang), sa = Math.sin(ang), pts = [];
      for (let t = 0; t <= 1.001; t += 0.1) pts.push([x0 + ca * len * t - sa * wd * Math.sin(t * Math.PI), y0 + sa * len * t + ca * wd * Math.sin(t * Math.PI)]);
      for (let t = 1; t >= -0.001; t -= 0.1) pts.push([x0 + ca * len * t + sa * wd * Math.sin(t * Math.PI) * 0.7, y0 + sa * len * t - ca * wd * Math.sin(t * Math.PI) * 0.7]);
      FG.poly(pts, col); FG.line(x0, y0, x0 + ca * len * 0.85, y0 + sa * len * 0.85, fg2);
    }
    leaf(-6, 222, 58, -1.0, 8); leaf(-4, 224, 70, -0.6, 9); leaf(0, 222, 50, -0.28, 7); leaf(-8, 212, 38, -1.4, 6); leaf(10, 224, 40, -0.9, 6, fg2);
    leaf(390, 224, 60, -2.25, 8); leaf(388, 226, 48, -2.75, 7); leaf(394, 216, 40, -1.85, 6); leaf(370, 226, 36, -2.5, 5, fg2);
    // rubble chunks on the floor (mid-dark, in front of the play line)
    for (const [x, y, ww, hh] of [[60, 203, 14, 9], [150, 206, 9, 7], [206, 202, 16, 10], [292, 205, 11, 8], [104, 209, 7, 5]]) {
      part(FG, [C.st[0], C.st[1], C.st[2], C.st[3]], (m, c) => m.poly([[x + 2, y], [x + ww - 3, y + 1], [x + ww, y + hh * 0.5], [x + ww - 1, y + hh], [x, y + hh], [x - 1, y + hh * 0.4]], c), { mid: 2, hi: true });
      FG.px(x + 3, y + 2, C.st[1]); FG.line(x + ww - 5, y + 2, x + ww - 3, y + 5, C.st[0]);
      for (let i = 0; i < ww - 3; i += 2) FG.px(x + 2 + i, y + (i % 4 === 0 ? 0 : 1), C.moss[1]);
    }
    pb.draw(FG.outline(OL));
  },
  // =====================================================================
  // HUD: our own words. P1 / P2 panels, GUN with infinity or ammo, NADE count, big timer, COINS
  // =====================================================================
  hud() {
    const { pb, w, h, GY, OL, C, btext, btextW, part } = this._ctx;
    const U = new PB(w, h), H = C.hud;
    function panel(x, y, ww, hh) {
      U.rect(x, y, ww, hh, OL); U.rect(x + 1, y + 1, ww - 2, hh - 2, H[1]);
      U.rect(x + 1, y + 1, ww - 2, 1, H[3]); U.rect(x + 1, y + 1, 1, hh - 2, H[2]); U.rect(x + 1, y + hh - 2, ww - 2, 1, H[0]); U.rect(x + ww - 2, y + 2, 1, hh - 3, H[0]);
      U.px(x, y, 0); U.px(x + ww - 1, y, 0); U.px(x, y + hh - 1, 0); U.px(x + ww - 1, y + hh - 1, 0);
    }
    function inf(x, y, col, col2) { U.ring(x + 2.5, y + 2.5, 2.6, col); U.ring(x + 7.5, y + 2.5, 2.6, col); U.px(x + 5, y + 2, col2); U.px(x + 5, y + 3, col2); }
    function head(x, y, band, hair) { U.rect(x + 1, y + 1, 5, 5, C.skin[3]); U.rect(x + 1, y, 5, 2, hair); U.rect(x, y + 2, 7, 1, band); U.px(x + 4, y + 3, OL); U.px(x + 1, y + 5, C.skin[2]); U.rect(x, y, 7, 7, 0); }
    // ---- P1 (left) ----
    panel(6, 5, 66, 22);
    U.rect(8, 7, 15, 9, C.p1b[1]); U.rect(8, 7, 15, 1, C.p1b[3]); U.rect(8, 15, 15, 1, C.p1b[0]);
    btext(U, 'P1', 10, 8, C.white, C.p1b[3]);
    btext(U, '0012450', 27, 8, C.white, '#d8e0f0');
    for (let i = 0; i < 3; i++) { const x = 10 + i * 9, y = 18; U.rect(x + 1, y + 1, 5, 5, C.skin[3]); U.rect(x + 1, y, 5, 2, C.hair[1]); U.rect(x, y + 2, 7, 1, C.p1b[2]); U.px(x + 4, y + 3, OL); }
    ptext(U, 'x3', 38, 19, C.p1b[3], 1, OL);
    panel(74, 5, 52, 22);
    btext(U, 'GUN', 77, 8, C.fire[3], C.fire[2]);
    inf(80, 19, C.white, C.white);
    btext(U, 'NADE', 100, 8, C.fire[3], C.fire[2]);
    // grenade icon + count
    U.disc(103, 21, 2.6, C.helm[2]); U.px(102, 20, C.helm[3]); U.rect(103, 17, 2, 2, C.gun[3]);
    ptext(U, '08', 108, 19, C.white, 1, OL);
    // ---- the big centre timer ----
    const T = '47', big = new PB(w, h);
    let tx = Math.floor(w / 2) - 12;
    for (const ch of T) {
      const g = this._ctx.F5 ? null : null;
      tx += 0;
      const G = { '4': ['00010', '00110', '01010', '10010', '11111', '00010', '00010'], '7': ['11111', '00001', '00010', '00100', '01000', '01000', '01000'] }[ch];
      for (let j = 0; j < 7; j++) for (let i = 0; i < 5; i++) if (G[j][i] === '1') {
        for (let yy = 0; yy < 2; yy++) for (let xx = 0; xx < 2; xx++) {
          const py = 6 + j * 2 + yy, col = py < 9 ? C.fire[4] : py < 12 ? C.fire[3] : py < 16 ? C.fire[2] : C.fire[1];
          big.px(tx + i * 2 + xx, py, col);
        }
      }
      tx += 12;
    }
    const bigO = big.outline(OL, true).outline(OL);
    U.draw(bigO);
    // ---- P2 (right) ----
    panel(w - 72, 5, 66, 22);
    U.rect(w - 22, 7, 15, 9, C.p2v[1]); U.rect(w - 22, 7, 15, 1, C.p2v[3]); U.rect(w - 22, 15, 15, 1, C.p2v[0]);
    btext(U, 'P2', w - 20, 8, C.white, C.p2v[3]);
    btext(U, '0009870', w - 68, 8, C.white, '#d8e0f0');
    for (let i = 0; i < 2; i++) { const x = w - 69 + i * 9, y = 18; U.rect(x + 1, y + 1, 5, 5, C.skin[3]); U.rect(x, y, 7, 2, C.p2h[2]); U.px(x + 2, y + 3, OL); U.px(x, y + 2, C.p2h[1]); }
    ptext(U, 'x2', w - 50, 19, C.p2h[3], 1, OL);
    // RIDE bar: the walker's own health (4 of 5 pips left)
    ptext(U, 'RIDE', w - 40, 19, C.teal[3], 1, OL);
    for (let i = 0; i < 5; i++) { const x = w - 24 + i * 3; U.rect(x, 18, 2, 6, OL); if (i < 4) { U.rect(x, 19, 2, 4, C.teal[2]); U.px(x, 19, C.teal[3]); } else U.rect(x, 19, 2, 4, C.hud[0]); }
    panel(w - 126, 5, 52, 22);
    btext(U, 'GUN', w - 123, 8, C.fire[3], C.fire[2]);
    U.rect(w - 123, 17, 7, 8, C.red[1]); U.rect(w - 122, 18, 5, 6, C.white); ptext(U, 'R', w - 121, 19, C.red[1]);
    ptext(U, '36', w - 114, 19, C.white, 1, OL);
    btext(U, 'NADE', w - 100, 8, C.fire[3], C.fire[2]);
    U.disc(w - 97, 21, 2.6, C.helm[2]); U.px(w - 98, 20, C.helm[3]); U.rect(w - 97, 17, 2, 2, C.gun[3]);
    ptext(U, '05', w - 92, 19, C.white, 1, OL);
    // walker health pips (inside the P2 panel, after RIDE)
    // ---- coins (bottom right) ----
    const cw = btextW('COINS 03');
    btext(U, 'COINS', w - 8 - cw, h - 13, C.white, '#d8e0f0');
    btext(U, '03', w - 8 - btextW('03'), h - 13, C.fire[3], C.fire[2]);
    pb.draw(U);
  },
  // =====================================================================
  // GROUND: stone slab floor with straw, sandbags at the head's foot
  // =====================================================================
  ground() {
    const { pb, w, h, GY, r, OL, C, dth, remap, DARK, shadeInto, part } = this._ctx;
    const S = C.st, g = new PB(w, h);
    // slab floor: lit top surface, then the front face in big blocks
    for (let y = GY; y < h; y++) for (let x = 0; x < w; x++) {
      let c;
      if (y < GY + 6) {
        const sx = (x + (y > GY + 2 ? 9 : 0)) % 31;
        c = y === GY ? S[6] : y < GY + 3 ? S[5] : S[4];
        if (sx === 0) c = S[2];
        if (y === GY + 5) c = S[2];
      } else {
        const row = Math.floor((y - GY - 6) / 10), off = (row & 1) * 14, bx = (x + off) % 28, by = (y - GY - 6) % 10;
        c = S[3];
        if (by === 0 || bx === 0) c = S[4];
        if (by === 9 || bx === 27) c = S[1]; else if (by === 8 || bx === 26) c = S[2];
        if (by > 1 && by < 8 && bx > 1 && bx < 25 && dth(x, y, 0.12)) c = S[2];
      }
      g.px(x, y, c);
    }
    // cracks and chipped corners in the slabs
    for (let i = 0; i < 18; i++) { const x = r() * w | 0, y = GY + 8 + (r() * 26 | 0); g.line(x, y, x + 2 + (r() * 3 | 0), y + 3, S[1]); g.px(x + 3, y + 4, S[1]); }
    // falloff: the floor gets darker and cooler toward the bottom (and the dark foreground)
    for (let y = GY + 14; y < h; y++) remap(g, 0, y, w, 1, DARK, Math.min(0.85, (y - GY - 14) / 26));
    pb.draw(g);
    // dry straw and grass tufts along the floor edge
    for (let x = 0; x < w; x++) {
      const k = (x * 29) % 11;
      if (k < 4) pb.px(x, GY - 1, k < 2 ? C.bag[4] : C.moss[2]);
      if (k === 0) { pb.line(x, GY, x - 2, GY - 4, C.bag[3]); pb.px(x - 2, GY - 4, C.bag[4]); }
      if (k === 5) { pb.line(x, GY, x + 1, GY - 3, C.moss[2]); pb.px(x + 2, GY - 4, C.moss[3]); }
      if (k === 7 && (x % 3 === 0)) { pb.rect(x, GY + 1, 4, 1, C.bag[3]); pb.px(x + 1, GY + 2, C.bag[2]); }
    }
    // sandbag wall at the foot of the head
    const sb = new PB(w, h);
    const bags = [];
    for (let row = 0; row < 3; row++) for (let i = 0; i < 7 - row; i++) bags.push([-6 + i * 13 + row * 6, GY - 5 - row * 7]);
    for (const [bx, by] of bags) {
      const m = new PB(w, h); m.ell(bx + 6, by, 7, 4.5, '#fff');
      shadeInto(sb, m, [C.bag[1], C.bag[2], C.bag[3], C.bag[4]], 0, 0, { dw: 2, hi: true });
      sb.px(bx + 2, by - 1, C.bag[1]); sb.px(bx + 10, by + 1, C.bag[1]); // tied ends
      sb.line(bx + 4, by - 3, bx + 4, by + 3, C.bag[2]);
    }
    pb.draw(sb.outline(c => DARK[DARK[hex32(c)]] || OL));
    // contact shadow under the sandbags and the head's pedestal
    remap(pb, 0, GY, 100, 3, DARK, 0.6);
  }
};
