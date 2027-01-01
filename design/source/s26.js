// Style 26 Cozy chunky pixel. 384x216 base, x5 nearest neighbour. A bright side-view slice of a village stacked in
// 4 grassy layers: fruit-tree pillar, rope bridge, a middle ledge with a tinkerer's walker and a huge grumpy pumpkin,
// a top ledge with an archer and a waterfall, a teapot house that steams on the ground. Thick dark-brown 1 px outlines
// on everything in the play layers, saturated teal sky, leaf greens, hue-shifted ramps, no anti-aliasing.
GENRES['26'] = {
  draw(ctx) {
    const w = 384, h = 216, r = RNG(2626);
    const OL = '#2b1a14';
    const C = {
      sky: ['#1fb2c8', '#2cc0cc', '#3ccdd0', '#56dad2', '#7ae6d6', '#a4f0dc'],
      cl0: '#ffffff', cl1: '#dcfaf0', cl2: '#b4ece6', cl3: '#8edcd8',
      far0: '#6ac4cc', far1: '#86d4d4', far2: '#a4e2da', far3: '#56b0c0',
      g0: '#1e6a3c', g1: '#2f8e3e', g2: '#4cb84a', g3: '#8ade4e', g4: '#d0f474',
      d0: '#4a2a22', d1: '#6e3e2a', d2: '#97582f', d3: '#bf7a40', d4: '#e0a060',
      s0: '#4c5266', s1: '#6c7a8c', s2: '#94a6b0', s3: '#c4d2d4',
      wa0: '#1656c4', wa1: '#2a8ae8', wa2: '#5cc4fa', wa3: '#b4f0ff', wa4: '#ffffff',
      wd0: '#5a2c1a', wd1: '#8a4a24', wd2: '#bc7638', wd3: '#e4a85a', rope: '#e8c88a',
      fr0: '#a81e3a', fr1: '#e43c3c', fr2: '#ff8a4a', fr3: '#ffd25a',
      pk0: '#9a3a16', pk1: '#d4601c', pk2: '#f4902a', pk3: '#ffc04e', pk4: '#ffe89a',
      sk0: '#a85a48', sk1: '#e8a07a', sk2: '#ffd2aa',
      re0: '#8a1e3a', re1: '#d43a48', re2: '#ff7a6a',
      bl0: '#243a8a', bl1: '#3a68d8', bl2: '#6aa4ff',
      pu0: '#4a2470', pu1: '#7c46b4', pu2: '#b07ae0',
      ye0: '#b07a14', ye1: '#ffd030', ye2: '#fff28a',
      wh0: '#c8b4ae', wh1: '#f0e4d4', wh2: '#fffaf0',
      me0: '#4a4e5a', me1: '#7c8694', me2: '#c0cad0', br0: '#8a5414', br1: '#d0922c', br2: '#ffd070',
      po0: '#9a8070', po1: '#d8c0a4', po2: '#f6ead6', pat: '#2f62c8',
      fox0: '#a8461c', fox1: '#f08030', cloak0: '#24467a', cloak1: '#3a74b4', scarf: '#ff7a30',
      fg0: '#14301e', fg1: '#1e4a2a',
    };
    const PAL = [...new Set([OL, ...C.sky, ...Object.values(C).filter(v => typeof v === 'string')])];
    const pb = new PB(w, h);
    const NL = () => new PB(w, h);
    const put = (lay, ol = OL) => pb.draw(ol ? lay.outline(ol) : lay);

    // ---------- sky: saturated teal, dithered bands ----------
    pb.vgrad(0, 0, w, h, C.sky);
    // puffy flat clouds, each lobe a disc, shaded underneath, lit on top
    const cloud = (cx, cy, s, far) => {
      const t = NL();
      const lobes = [[-14, 2, 8], [-5, -4, 10], [6, -2, 9], [15, 3, 7], [0, 4, 9]];
      for (const [dx, dy, rr] of lobes) t.disc(cx + dx * s, cy + dy * s, rr * s, far ? C.cl2 : C.cl1);
      t.rect(cx - 20 * s, cy + 3 * s, 40 * s, 7 * s, far ? C.cl2 : C.cl1);
      for (const [dx, dy, rr] of lobes) t.disc(cx + dx * s - 1, cy + dy * s - 2, rr * s - 2, far ? C.cl1 : C.cl0);
      for (let x = Math.floor(cx - 22 * s); x < cx + 22 * s; x++) for (let y = Math.floor(cy + 4 * s); y < cy + 11 * s; y++) if (t.get(x, y) && !t.get(x, y + 2)) t.px(x, y, far ? C.cl3 : C.cl2);
      pb.draw(t);
    };
    cloud(140, 28, 1.3, false); cloud(222, 16, 0.8, false); cloud(36, 14, 0.9, true); cloud(330, 30, 0.7, true);
    // a long low cloud bank behind the village
    const bank = NL();
    for (let x = 90; x < 300; x += 9) bank.disc(x, 128 + Math.sin(x * 0.09) * 3, 9 + (x * 7 % 5), C.cl2);
    bank.rect(90, 128, 210, 60, C.cl2);
    for (let x = 90; x < 300; x += 9) bank.disc(x - 1, 126 + Math.sin(x * 0.09) * 3, 7 + (x * 7 % 5), C.cl1);
    pb.draw(bank);

    // ---------- far layer: pale flat-topped mesas and a floating island with a thread of a waterfall ----------
    const far = NL();
    const mesa = (x0, x1, top, col, lit) => { far.poly([[x0, h], [x0 + 4, top + 3], [x0 + 7, top], [x1 - 7, top], [x1 - 3, top + 4], [x1, h]], col); far.rect(x0 + 7, top, x1 - x0 - 14, 1, lit); };
    mesa(86, 150, 112, C.far1, C.far2); mesa(132, 196, 124, C.far0, C.far1); mesa(186, 240, 104, C.far1, C.far2); mesa(220, 300, 132, C.far0, C.far1);
    // stripes on the mesas (strata)
    for (let y = 116; y < h; y += 7) for (let x = 86; x < 300; x++) if (far.get(x, y) === c32(C.far1) && ((x + y) % 11) < 6) far.px(x, y, C.far0);
    // thin far waterfalls on the mesas (pale, low contrast)
    for (const [fx, fy] of [[205, 104], [120, 112]]) for (let y = fy; y < h; y++) { far.px(fx, y, (y % 7) < 3 ? C.cl1 : C.far2); far.px(fx + 1, y, (y % 7) === 4 ? C.cl1 : C.far2); }
    pb.draw(far);
    // far birds in a loose V
    for (const [bx, by] of [[250, 40], [256, 44], [244, 44], [262, 48], [238, 48]]) { pb.px(bx - 1, by, C.far3); pb.px(bx, by + 1, C.far3); pb.px(bx + 1, by, C.far3); }

    // ---------- terrain: 4 stacked layers of earth with grassy caps ----------
    const T = NL(), G = NL();
    T.poly([[0, 190], [384, 190], [384, h], [0, h]], C.d2);
    T.poly([[0, 96], [97, 96], [99, 106], [95, 120], [100, 134], [96, 152], [100, 172], [97, 192], [0, 192]], C.d2); // left pillar
    T.poly([[149, 100], [262, 100], [262, 192], [176, 192], [172, 166], [168, 156], [152, 112]], C.d2); // middle block
    T.poly([[103, 146], [174, 146], [176, 158], [162, 163], [142, 162], [124, 158], [108, 153]], C.d2); // low ledge
    T.poly([[255, 52], [384, 52], [384, 192], [258, 192], [258, 100], [260, 76]], C.d2); // upper right block
    // pond hollow in the ground (cut out, refilled with water later)
    for (let y = 190; y < 202; y++) for (let x = 268; x < 322; x++) { const e = Math.abs(x - 295) / 27; if (y - 190 < 12 * Math.sqrt(Math.max(0, 1 - e * e))) T.d[y * w + x] = 0; }
    // shading: lit band on faces turned to the top-left light, dark band on the far side, strata, embedded stones
    const isT = (x, y) => T.get(x, y) !== 0;
    const sh = new Uint32Array(T.d);
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      if (!sh[y * w + x]) continue;
      const L1 = !isT(x - 1, y), L3 = !isT(x - 3, y), R1 = !isT(x + 1, y), R3 = !isT(x + 4, y);
      let c = C.d2;
      if (L1) c = C.d4; else if (L3) c = C.d3;
      else if (R1 || R3) c = C.d1;
      if (!isT(x, y + 1) || !isT(x, y + 2)) c = C.d1;
      if (((y * 3 + (x >> 3) * 5) % 13 === 0) && (x % 9) < 5 && c === C.d2) c = C.d1; // strata dashes
      T.d[y * w + x] = c32(c);
    }
    const pebble = (x, y, rx, ry, stone) => {
      const a = stone ? C.s2 : C.d1, b = stone ? C.s1 : C.d0, l = stone ? C.s3 : C.d3;
      for (let j = -ry; j <= ry; j++) for (let i = -rx; i <= rx; i++) {
        if ((i * i) / (rx * rx + 0.5) + (j * j) / (ry * ry + 0.5) > 1) continue;
        if (!isT(x + i, y + j) || !isT(x + i - 2, y + j) || !isT(x + i + 2, y + j) || !isT(x + i, y + j + 2)) continue;
        const edge = (((i + 1) * (i + 1)) / (rx * rx + 0.5) + (j * j) / (ry * ry + 0.5) > 1) || (j === ry);
        T.px(x + i, y + j, j === ry || (edge && i > 0) ? b : (j === -ry && i < 1) ? l : a);
      }
      if (stone) { T.px(x - rx - 1, y, OL); T.px(x + rx + 1, y, OL); for (let i = -rx + 1; i < rx; i++) T.px(x + i, y + ry + 1, OL); }
    };
    for (let i = 0; i < 70; i++) { const x = r() * w | 0, y = 60 + r() * 150 | 0; if (isT(x, y)) pebble(x, y, 1 + (r() * 2 | 0), 1, false); }
    for (const [x, y, rx, ry] of [[14, 120, 4, 2], [70, 112, 3, 2], [40, 166, 5, 3], [82, 150, 3, 2], [188, 120, 4, 2], [236, 150, 5, 3], [204, 172, 3, 2], [340, 74, 4, 2], [372, 96, 5, 3], [276, 74, 3, 2], [130, 152, 3, 1], [30, 206, 4, 2], [150, 204, 3, 2], [226, 208, 5, 2], [354, 206, 4, 2]]) pebble(x, y, rx, ry, true);
    // grassy caps with hanging drips
    const cap = (x0, x1, y) => {
      for (let x = x0; x <= x1; x++) {
        const end = x === x0 || x === x1 ? 1 : 0;
        const drip = end ? 2 : [3, 4, 2, 5, 3, 2, 4, 6, 3, 2][(x * 7 + y) % 10] - ((x - x0) < 3 || (x1 - x) < 3 ? 2 : 0);
        for (let yy = y + end; yy < y + 3 + drip; yy++) G.px(x, yy, yy === y + end ? C.g3 : yy > y + 1 + drip ? C.g1 : C.g2);
        if (!end && (x * 13 + y) % 9 === 0) G.px(x, y, C.g4);
        if (!end && (x * 5 + y) % 7 === 0) { G.px(x, y - 1, C.g3); if ((x * 3) % 4 === 0) G.px(x, y - 2, C.g3); }
      }
      // small dark grass flecks inside the cap
      for (let x = x0 + 3; x < x1 - 2; x += 5 + ((x * 3) % 4)) { G.px(x, y + 2, C.g1); G.px(x + 1, y + 1, C.g1); }
    };
    cap(-2, 100, 96); cap(146, 264, 100); cap(252, 386, 52); cap(101, 176, 146);
    cap(-2, 268, 190); cap(321, 386, 190);
    T.draw(G);
    for (let y = 1; y < h; y++) for (let x = 0; x < w; x++) if (!G.get(x, y) && T.get(x, y) && G.get(x, y - 1)) T.px(x, y, OL);
    put(T);
    // pond water
    for (let y = 190; y < 203; y++) for (let x = 266; x < 324; x++) if (!pb.get(x, y) || pb.get(x, y) === 0 || true) {
      const e = Math.abs(x - 295) / 27; const d = y - 190;
      if (d < 12 * Math.sqrt(Math.max(0, 1 - e * e)) && d >= 0) pb.px(x, y, d < 1 ? C.wa3 : d < 4 ? C.wa2 : d < 8 ? C.wa1 : C.wa0);
    }
    for (let x = 270; x < 320; x += 6) pb.rect(x, 193 + (x % 3), 3, 1, C.wa3);
    // ---------- big rock slabs set into the cliff faces (flat light plates, the chunky look) ----------
    const slab = (pts) => {
      const t = NL(); t.poly(pts, C.s2);
      const s = new Uint32Array(t.d);
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (s[y * w + x]) {
        if (!s[(y - 1) * w + x] || !s[y * w + x - 1]) t.px(x, y, C.s3);
        else if (!s[(y + 1) * w + x] || !s[y * w + x + 1] || !s[(y + 2) * w + x]) t.px(x, y, C.s1);
      }
      put(t);
    };
    slab([[8, 112], [22, 108], [28, 116], [24, 128], [10, 128], [5, 120]]);
    slab([[60, 136], [78, 132], [86, 142], [80, 152], [64, 152]]);
    slab([[350, 64], [372, 60], [380, 72], [372, 84], [354, 82], [346, 72]]);
    slab([[318, 92], [334, 88], [340, 100], [330, 110], [316, 104]]);
    slab([[176, 114], [190, 110], [196, 120], [186, 128], [174, 124]]);
    // ---------- cave workshop in the middle block: dark arch, warm furnace light ----------
    const arch = NL();
    arch.rect(198, 150, 46, 40, C.d0); arch.ell(221, 150, 23, 14, C.d0);
    for (let y = 136; y < 190; y++) for (let x = 198; x < 245; x++) if (arch.get(x, y) && (x < 201 || y < 141 + Math.abs(x - 221) * 0.25)) arch.px(x, y, OL);
    pb.draw(arch);
    // furnace with a glow, shelves with jars, hanging gears
    pb.glowD(230, 178, 22, [C.d1, C.d2, C.d3], 0.6, v => v === c32(C.d0));
    const fur = NL();
    fur.rect(222, 168, 16, 22, C.s1); fur.rect(222, 168, 16, 2, C.s2); fur.ell(230, 182, 5, 5, C.fr2); fur.ell(230, 183, 3, 3, C.fr3); fur.rect(225, 186, 10, 4, C.s0);
    fur.rect(227, 150, 6, 18, C.s0); fur.rect(227, 150, 1, 18, C.s1);
    fur.rect(204, 160, 14, 2, C.wd1); for (const [jx, jc] of [[205, C.bl1], [209, C.ye1], [213, C.re1]]) { fur.rect(jx, 156, 3, 4, jc); fur.px(jx, 156, C.wh2); }
    fur.rect(204, 172, 14, 2, C.wd1); for (const [jx, jc] of [[206, C.g2], [211, C.pu1]]) { fur.rect(jx, 168, 4, 4, jc); fur.px(jx, 168, C.wh2); }
    fur.ring(212, 147, 3, C.br1, 2); fur.px(212, 147, C.br0); fur.line(212, 141, 212, 144, C.me1);
    put(fur);
    // hanging vines from the middle ledge and a flower box window on its face
    const VN = NL();
    for (const [vx, vl] of [[256, 30], [250, 18], [158, 22], [262, 12]]) for (let y = 103; y < 103 + vl; y++) { VN.px(vx + Math.round(Math.sin(y * 0.4) * 1), y, y % 4 ? C.g1 : C.g2); if (y % 5 === 0) VN.px(vx + 1 + Math.round(Math.sin(y * 0.4)), y, C.g3); }
    VN.rect(268 - 26, 120, 12, 9, C.wd1); VN.rect(243, 121, 10, 7, C.wa0); VN.rect(243, 121, 10, 1, C.bl2); VN.rect(247, 121, 1, 7, C.wd1); VN.rect(243, 124, 10, 1, C.wd1);
    VN.rect(241, 129, 14, 3, C.wd2); for (const [fx, fc] of [[243, C.re1], [247, C.ye1], [251, C.pu2]]) { VN.px(fx, 127, fc); VN.px(fx + 1, 128, C.g2); }
    put(VN);
    // anvil
    const anv = NL(); anv.rect(206, 183, 12, 3, C.me1); anv.rect(209, 186, 6, 4, C.me0); anv.rect(206, 183, 12, 1, C.me2); put(anv);
    // ---------- cliff home in the left pillar: round door, window, lantern ----------
    const home = NL();
    home.rect(28, 176, 18, 14, C.wd1); home.ell(37, 176, 9, 8, C.wd1);
    for (let x = 30; x < 45; x += 3) home.rect(x, 170, 1, 20, C.wd0);
    home.disc(42, 182, 1, C.br2);
    home.disc(62, 168, 5, C.ye1); home.disc(62, 168, 3, C.ye2); home.rect(57, 168, 11, 1, C.wd1); home.rect(62, 163, 1, 11, C.wd1);
    home.rect(20, 172, 3, 4, C.ye1); home.px(21, 171, C.me0); home.rect(20, 176, 3, 1, C.me0);
    put(home);
    pb.glowD(21, 174, 9, [C.d3, C.d4], 0.5, v => v === c32(C.d2) || v === c32(C.d3) || v === c32(C.d1));
    // ---------- the thin second waterfall from a crack in the left pillar ----------
    for (let y = 126; y < 191; y++) { pb.px(99, y, (y % 6) < 2 ? C.wa3 : C.wa2); pb.px(100, y, (y % 6) === 3 ? C.wa3 : C.wa1); pb.px(101, y, OL); pb.px(98, y, OL); }
    pb.rect(96, 124, 6, 3, OL); pb.rect(97, 125, 4, 1, C.wa2);
    // ---------- main waterfall: from the top ledge down to the pond ----------
    const WF = NL(); const wx = 294, ww = 13;
    for (let y = 50; y < 196; y++) for (let i = 0; i < ww; i++) {
      let c = i === 0 || i === ww - 1 ? C.wa0 : i < 3 || i > ww - 4 ? C.wa1 : C.wa2;
      const ph = [0, 7, 3, 11, 5, 9, 1, 13, 6, 2, 10, 4, 8][i], per = 14 + (i % 3) * 3;
      if (i > 0 && i < ww - 1 && ((y + ph) % per) < 4) c = (y + ph) % per < 2 ? C.wa4 : C.wa3;
      WF.px(wx + i, y, c);
    }
    for (let i = 0; i < ww; i++) WF.px(wx + i, 50, C.wa3);
    put(WF);
    // foam where the water leaves the top and where it hits the pond
    const foam = NL();
    for (const [fx, fy, fr] of [[292, 53, 2], [296, 52, 2], [302, 51, 2], [308, 53, 2], [286, 192, 4], [292, 189, 5], [300, 188, 6], [309, 189, 5], [315, 192, 4], [280, 195, 2], [320, 195, 2]]) foam.disc(fx, fy, fr, C.wa4);
    for (let x = 280; x < 322; x++) for (let y = 184; y < 198; y++) if (foam.get(x, y) && !foam.get(x, y + 2)) foam.px(x, y, C.wa3);
    put(foam, C.wa1);
    for (const [dx, dy] of [[282, 180], [318, 182], [288, 178], [313, 176], [276, 186], [324, 186]]) pb.rect(dx, dy, 1 + (dx % 2), 1 + (dx % 2), C.wa4);
    // ---------- rope bridge from the left pillar to the middle ledge ----------
    const BR = NL();
    const bx0 = 96, bx1 = 151, by0 = 98, by1 = 102, sag = 7;
    const deckY = x => { const t = (x - bx0) / (bx1 - bx0); return by0 + (by1 - by0) * t + Math.sin(t * Math.PI) * sag; };
    for (let x = bx0; x <= bx1; x += 4) { const y = Math.round(deckY(x + 1)); BR.rect(x, y, 3, 2, C.wd2); BR.rect(x, y + 1, 3, 1, C.wd1); }
    put(BR);
    for (const [px_, py_] of [[95, 87], [149, 91]]) { const p = NL(); p.rect(px_, py_, 3, 12, C.wd1); p.rect(px_, py_, 1, 12, C.wd2); p.rect(px_ - 1, py_ - 1, 5, 2, C.wd2); put(p); }
    for (let x = bx0 + 1; x <= bx1; x++) { const t = (x - bx0) / (bx1 - bx0); const ty = Math.round(88 + 4 * t + Math.sin(t * Math.PI) * (sag - 1)); pb.px(x, ty, C.rope); pb.px(x, ty + 1, C.wd0); if ((x - bx0) % 8 === 4) for (let y = ty + 2; y < deckY(x); y++) pb.px(x, y, C.rope); }
    // ---------- low ledge: ladder to the ground and a laundry line ----------
    const LD = NL();
    for (const lx of [106, 111]) LD.rect(lx, 141, 1, 50, C.wd2);
    for (let y = 144; y < 190; y += 4) LD.rect(106, y, 6, 1, C.wd1);
    put(LD);
    const LL = NL();
    LL.rect(118, 128, 1, 18, C.wd1); LL.rect(146, 128, 1, 18, C.wd1);
    put(LL);
    const lineY = x => 129 + Math.round(Math.sin((x - 118) / 28 * Math.PI) * 3);
    for (let x = 119; x < 146; x++) pb.px(x, lineY(x), C.wh1);
    const cloth = NL();
    const shirt = (x, c, c2) => { const y = lineY(x + 3) + 1; cloth.rect(x, y, 7, 6, c); cloth.rect(x - 1, y, 2, 3, c); cloth.rect(x + 6, y, 2, 3, c); cloth.rect(x + 5, y + 1, 2, 5, c2); cloth.px(x + 3, y, C.wh2); };
    shirt(121, C.re1, C.re0);
    cloth.rect(131, lineY(132) + 1, 3, 5, C.ye1); cloth.rect(131, lineY(132) + 5, 4, 2, C.ye1); cloth.rect(133, lineY(132) + 1, 1, 6, C.ye0);
    cloth.rect(137, lineY(139) + 1, 7, 8, C.wh2); cloth.rect(137, lineY(139) + 7, 7, 2, C.pat); cloth.rect(142, lineY(139) + 1, 2, 8, C.wh1);
    put(cloth);
    // ---------- carrot patch on the ground below the low ledge ----------
    for (let x = 122; x < 176; x++) { pb.px(x, 191, C.d1); if (x % 6 === 0) pb.px(x, 192, C.d0); }
    const veg = NL();
    for (let x = 126; x < 174; x += 7) { if (x === 147) continue; veg.rect(x, 188, 3, 2, C.pk2); veg.px(x, 187, C.g2); veg.px(x - 1, 185, C.g3); veg.px(x + 1, 184, C.g2); veg.px(x + 3, 185, C.g3); veg.px(x + 1, 186, C.g1); veg.px(x + 2, 186, C.g2); }
    put(veg);
    // ---------- fruit tree on the left pillar ----------
    const TR = NL();
    TR.rect(36, 62, 8, 34, C.wd1); TR.rect(36, 62, 2, 34, C.wd2); TR.rect(42, 62, 2, 34, C.wd0);
    TR.poly([[34, 96], [46, 96], [50, 98], [30, 98]], C.wd1);
    TR.line(40, 74, 56, 60, C.wd1); TR.line(40, 75, 56, 61, C.wd1); TR.line(38, 70, 22, 58, C.wd1); TR.line(38, 71, 22, 59, C.wd1);
    put(TR);
    const CAN = NL();
    const blobs = [[14, 50, 14], [34, 38, 17], [58, 44, 15], [80, 54, 12], [24, 62, 10], [50, 60, 12], [70, 64, 9], [8, 36, 9], [46, 26, 11]];
    for (const [x, y, rr] of blobs) CAN.disc(x, y, rr, C.g0);
    for (const [x, y, rr] of blobs) CAN.disc(x - 2, y - 2, rr - 2, C.g1);
    for (const [x, y, rr] of blobs) CAN.disc(x - 4, y - 4, rr - 6, C.g2);
    for (const [x, y, rr] of blobs) if (rr > 10) { CAN.disc(x - 6, y - 6, 2, C.g3); CAN.px(x - 7, y - 7, C.g4); }
    put(CAN);
    const fruit = (x, y) => { pb.rect(x - 1, y - 1, 3, 3, C.fr2); pb.px(x + 1, y + 1, C.fr1); pb.px(x - 1, y + 1, C.fr1); pb.px(x - 1, y - 1, C.fr3); pb.px(x, y - 2, C.g0); pb.px(x - 2, y, OL); pb.px(x + 2, y, OL); pb.px(x, y + 2, OL); pb.px(x, y - 3, OL); };
    for (const [x, y] of [[12, 44], [26, 56], [40, 30], [52, 46], [64, 38], [78, 58], [20, 34], [60, 64], [34, 50], [86, 48], [6, 58]]) fruit(x, y);
    // a ladder leaning on the tree and a basket
    const LA = NL(); LA.line(54, 96, 62, 64, C.wd2); LA.line(59, 96, 67, 64, C.wd2); for (let k = 0; k < 8; k++) { const t = k / 8; LA.line(54 + 8 * t + 1, 93 - 32 * t, 59 + 8 * t - 1, 93 - 32 * t, C.wd1); } put(LA);
    const BK = NL(); BK.rect(72, 90, 9, 6, C.wd2); BK.rect(72, 90, 9, 1, C.wd3); BK.rect(73, 93, 7, 1, C.wd1); BK.rect(73, 88, 2, 2, C.fr2); BK.rect(76, 87, 2, 3, C.fr1); BK.rect(78, 88, 2, 2, C.fr2); put(BK);
    // ---------- top ledge: straw target, stone hut with a red roof ----------
    const TG = NL();
    TG.line(266, 52, 271, 40, C.wd1); TG.line(278, 52, 273, 40, C.wd1);
    TG.disc(272, 38, 8, C.ye1); TG.disc(272, 38, 6, C.re1); TG.disc(272, 38, 4, C.wh2); TG.disc(272, 38, 2, C.re1);
    for (let a = 0; a < 6.28; a += 0.6) TG.px(272 + Math.round(Math.cos(a) * 8), 38 + Math.round(Math.sin(a) * 8), C.ye0);
    put(TG);
    for (const [ax, ay] of [[273, 37], [276, 41]]) { pb.rect(ax, ay, 5, 1, C.wd2); pb.px(ax + 5, ay - 1, C.wh2); pb.px(ax + 5, ay + 1, C.wh2); }
    const HUT = NL();
    HUT.rect(352, 28, 34, 24, C.s2); for (let y = 30; y < 52; y += 4) for (let x = 352 + ((y >> 2) % 2) * 3; x < 386; x += 6) { HUT.rect(x, y, 5, 3, C.s3); HUT.px(x + 4, y + 2, C.s1); }
    HUT.rect(352, 28, 2, 24, C.s3);
    HUT.poly([[346, 30], [369, 12], [392, 30]], C.re1); HUT.poly([[369, 12], [392, 30], [384, 30]], C.re0);
    for (let x = 350; x < 388; x += 4) HUT.px(x, 29, C.re0);
    HUT.rect(374, 8, 5, 10, C.s1); HUT.rect(373, 7, 7, 2, C.s2);
    HUT.rect(358, 38, 9, 14, C.wd1); HUT.rect(358, 38, 9, 1, C.wd2); HUT.px(365, 45, C.br2);
    HUT.rect(372, 36, 7, 6, C.ye1); HUT.rect(375, 36, 1, 6, C.wd1); HUT.rect(372, 39, 7, 1, C.wd1);
    put(HUT);
    // ---------- teapot house on the ground, its lid chimney puffing steam ----------
    const TP = NL(), tcx = 352, tcy = 166;
    TP.ell(tcx, tcy, 32, 26, C.po1);
    for (let y = 140; y < 193; y++) for (let x = 318; x < 386; x++) if (TP.get(x, y) && y > 190) TP.d[y * w + x] = 0;
    // spout on the left, handle on the right
    TP.poly([[324, 176], [312, 158], [308, 150], [313, 148], [318, 156], [328, 166]], C.po1);
    TP.ring(386, 166, 10, C.po1, 4);
    // ceramic shading: round lit area top-left, a darker rim bottom-right, the handle in shade
    const tsh = new Uint32Array(TP.d);
    for (let y = 130; y < 192; y++) for (let x = 300; x < 400; x++) if (tsh[y * w + x]) {
      const a = ((x - tcx + 7) / 30) ** 2 + ((y - tcy + 6) / 24) ** 2, b = ((x - tcx + 14) / 12) ** 2 + ((y - tcy + 12) / 7) ** 2;
      let c = a > 1 ? C.po0 : C.po1; if (b < 1) c = C.po2;
      if (x < 330 && y < 168) c = (x + y) % 2 && y > 160 ? C.po1 : C.po2; // spout catches the light
      if (x > 383) c = C.po0;
      TP.px(x, y, c);
    }
    // blue painted band and dots
    for (let x = 322; x < 384; x++) { if (TP.get(x, 160)) { TP.px(x, 158, C.pat); TP.px(x, 159, C.pat); if (x % 6 === 0) TP.px(x, 156, C.pat); if (x % 6 === 3) TP.px(x, 161, C.pat); } }
    // lid, knob chimney
    TP.ell(tcx, 141, 18, 5, C.re1); TP.rect(tcx - 18, 141, 37, 2, C.re0); TP.ell(tcx - 4, 139, 9, 2, C.re2);
    TP.rect(tcx + 2, 126, 6, 12, C.re1); TP.rect(tcx + 1, 125, 8, 2, C.re0); TP.rect(tcx + 2, 126, 1, 12, C.re2);
    // round window (warm), arched door
    TP.disc(341, 171, 8, C.ye1); TP.disc(341, 171, 6, C.ye2);
    TP.rect(362, 174, 12, 16, C.wd1); TP.ell(368, 174, 6, 5, C.wd1); TP.rect(363, 178, 1, 12, C.wd0); TP.rect(367, 172, 1, 18, C.wd0); TP.rect(371, 178, 1, 12, C.wd0); TP.px(372, 182, C.br2);
    put(TP);
    // window frame ring
    pb.ring(341, 171, 8, OL, 1);
    // a little wooden plate with a soup bowl over the door
    const SG = NL(); SG.rect(361, 147, 15, 9, C.wd2); SG.rect(361, 155, 15, 1, C.wd1);
    SG.rect(364, 151, 9, 2, C.wh2); SG.rect(365, 153, 7, 1, C.wh1); SG.px(366, 149, C.wh1); SG.px(369, 148, C.wh1); SG.px(371, 149, C.wh1); put(SG);
    // a little bench and a lantern post on the ground
    const BE = NL(); BE.rect(252, 184, 14, 2, C.wd2); BE.rect(253, 186, 2, 4, C.wd1); BE.rect(263, 186, 2, 4, C.wd1); put(BE);
    // ---------- villagers: chunky 16 px folk, big heads, drawn mirrored by facing, outlined as one layer ----------
    const CH = NL();
    const vill = (x, y, o) => {
      const f = o.f || 1;
      const R = (dx, dy, ww, hh, col) => CH.rect(f > 0 ? x + dx : x - dx - ww, y + dy, ww, hh, col);
      const X = (dx, dy, col) => R(dx, dy, 1, 1, col);
      const hy = -16 + (o.dy || 0);
      // legs and shoes
      if (o.pose === 'sit') { R(-2, -3, 7, 2, o.pants); R(4, -3, 2, 3, o.pants); R(4, -1, 3, 1, C.wd0); }
      else if (o.walk) { R(-3, -3, 2, 2, o.pants); R(1, -3, 2, 2, o.pants); R(-4, -1, 2, 1, C.wd0); R(2, -1, 3, 1, C.wd0); }
      else { R(-3, -3, 2, 3, o.pants); R(1, -3, 2, 3, o.pants); R(-3, -1, 2, 1, C.wd0); R(1, -1, 3, 1, C.wd0); }
      // body with a shaded back
      R(-3, -8 + (o.dy || 0), 6, 5, o.shirt); R(-3, -8 + (o.dy || 0), 1, 5, o.shirt2); R(-3, -4 + (o.dy || 0), 6, 1, o.shirt2);
      if (o.apron) { R(-1, -7, 4, 4, C.wh2); R(2, -7, 1, 4, C.wh1); }
      // arms
      const ay = -8 + (o.dy || 0);
      if (o.pose === 'up') { R(3, ay - 5, 1, 6, o.shirt); X(3, ay - 6, C.sk2); R(-4, ay, 1, 3, o.shirt2); X(-4, ay + 3, C.sk1); }
      else if (o.pose === 'both') { R(3, ay - 5, 1, 6, o.shirt); X(3, ay - 6, C.sk2); R(-4, ay - 5, 1, 6, o.shirt2); X(-4, ay - 6, C.sk1); }
      else if (o.pose === 'fwd' || o.pose === 'sit') { R(3, ay + 1, 3, 1, o.shirt); X(6, ay + 1, C.sk2); R(-4, ay, 1, 3, o.shirt2); }
      else if (o.pose === 'pull') { R(3, ay + 2, 4, 1, o.shirt); X(7, ay + 2, C.sk2); R(3, ay + 3, 4, 1, o.shirt2); X(7, ay + 3, C.sk1); }
      else { R(3, ay, 1, 3, o.shirt); X(3, ay + 3, C.sk2); R(-4, ay, 1, 3, o.shirt2); X(-4, ay + 3, C.sk1); }
      // head
      R(-4, hy + 1, 8, 6, C.sk2); R(-3, hy, 6, 8, C.sk2); R(-3, hy + 7, 6, 1, C.sk1);
      // hair
      const hc = o.hair;
      if (o.hat !== 'chef' && o.hat !== 'hood') { R(-3, hy - 1, 7, 2, hc); R(-4, hy, 2, 4, hc); X(-4, hy + 4, hc); X(1, hy + 1, hc); }
      if (o.hat === 'bun') { R(-5, hy - 2, 3, 3, hc); X(-5, hy - 2, C.wh0); }
      if (o.hat === 'tail') { R(-6, hy + 1, 2, 2, hc); R(-7, hy + 3, 2, 3, hc); }
      if (o.hat === 'cap') { R(-3, hy - 2, 7, 3, o.hatc); R(3, hy, 3, 1, o.hatc); X(0, hy - 2, C.wh2); }
      if (o.hat === 'chef') { R(-3, hy - 4, 7, 5, C.wh2); R(-4, hy - 5, 4, 3, C.wh2); R(0, hy - 6, 4, 3, C.wh2); R(-3, hy, 7, 1, C.wh1); }
      if (o.hat === 'hood') { R(-4, hy - 1, 7, 3, o.hatc); R(-5, hy + 1, 2, 6, o.hatc); R(-7, hy - 3, 4, 2, o.hatc); R(-8, hy - 4, 2, 1, o.hatc); X(-1, hy - 1, o.hatc2); R(-4, hy + 7, 8, 2, C.scarf); R(-6, hy + 8, 2, 3, C.scarf); }
      if (o.goggles) { R(-3, hy + 2, 7, 1, C.me0); R(0, hy + 2, 2, 2, C.me2); R(3, hy + 2, 1, 2, C.me2); }
      // face: two tall eyes, blush
      if (!o.goggles) { R(0, hy + 3, 1, 2, OL); R(3, hy + 3, 1, 2, OL); }
      X(-1, hy + 5, C.re2); if (o.smile) R(1, hy + 6, 2, 1, C.sk0);
    };
    // contact shadows on the grass under everyone who stands on it
    for (const [sx, sy, sw] of [[86, 96, 9], [203, 100, 10], [334, 52, 9], [158, 146, 9], [141, 190, 10], [258, 190, 12], [332, 190, 9], [180, 190, 10], [195, 190, 10], [238, 100, 34], [170, 100, 22], [72, 96, 11]]) {
      for (let x = Math.round(sx - sw / 2); x < sx + sw / 2; x++) { const v = pb.get(x, sy); if (v === c32(C.g3) || v === c32(C.g4) || v === c32(C.g2)) pb.px(x, sy, C.g1); const v2 = pb.get(x, sy + 1); if ((v2 === c32(C.g2) || v2 === c32(C.g3)) && Math.abs(x - sx) < sw / 2 - 2) pb.px(x, sy + 1, C.g1); }
    }
    // fruit picker on the ladder, reaching up; a kid below waiting with arms up, a fruit falling
    vill(61, 85, { f: -1, pose: 'up', shirt: C.ye1, shirt2: C.ye0, pants: C.bl0, hair: C.wd0, hat: 'cap', hatc: C.re1 });
    vill(86, 96, { f: -1, pose: 'both', shirt: C.pu1, shirt2: C.pu0, pants: C.wd1, hair: C.fr0, smile: true });
    // a courier crossing the rope bridge with a parcel on their head
    vill(124, Math.round(deckY(124)), { f: 1, pose: 'both', walk: true, shirt: C.bl1, shirt2: C.bl0, pants: C.wd0, hair: C.ye0 });
    // kid with a watering can, soaking the big pumpkin
    vill(203, 100, { f: 1, pose: 'fwd', shirt: C.re1, shirt2: C.re0, pants: C.bl0, hair: C.ye1, hat: 'tail', smile: true });
    // archer on the top ledge, aiming at the straw target
    vill(334, 52, { f: -1, pose: 'fwd', shirt: C.g1, shirt2: C.g0, pants: C.wd1, hair: C.re1, hat: 'tail' });
    // grandma on the low ledge with a laundry basket
    vill(158, 146, { f: -1, pose: 'fwd', shirt: C.pu1, shirt2: C.pu0, pants: C.pu0, hair: C.wh1, hat: 'bun', apron: true, smile: true });
    // a gardener heaving a giant carrot out of the patch
    vill(141, 190, { f: -1, pose: 'pull', shirt: C.g2, shirt2: C.g1, pants: C.wd1, hair: C.wd0, hat: 'cap', hatc: C.ye1 });
    // old fisher on the bench by the pond
    vill(258, 186, { f: 1, pose: 'sit', shirt: C.bl1, shirt2: C.bl0, pants: C.wd1, hair: C.wh1, hat: 'cap', hatc: C.wd2 });
    // a hungry customer at the teapot window with a bowl
    vill(332, 190, { f: 1, pose: 'fwd', shirt: C.ye1, shirt2: C.ye0, pants: C.re0, hair: C.pu0, smile: true });
    // our wanderer from every style picture, walking past with the lantern
    vill(180, 190, { f: 1, pose: 'fwd', walk: true, shirt: C.cloak1, shirt2: C.cloak0, pants: C.cloak0, hair: C.cloak1, hat: 'hood', hatc: C.cloak1, hatc2: C.bl2 });
    // props held by the villagers
    CH.rect(119, 81, 10, 7, C.wd2); CH.rect(119, 81, 10, 1, C.wd3); CH.rect(123, 81, 2, 7, C.re1); // parcel
    CH.rect(209, 91, 5, 4, C.me1); CH.rect(209, 91, 5, 1, C.me2); CH.line(213, 92, 216, 89, C.me1); CH.rect(208, 90, 2, 1, C.me0); // watering can
    CH.rect(327, 41, 1, 1, C.wd1); for (let k = -6; k <= 6; k++) CH.px(325 - Math.round(Math.cos(k / 6 * 1.2) * 3), 42 + k, C.wd2); // bow
    CH.rect(150, 139, 6, 4, C.wd2); CH.rect(150, 139, 6, 1, C.wd3); CH.rect(151, 138, 3, 1, C.bl1); // laundry basket
    CH.rect(126, 180, 4, 9, C.pk2); CH.rect(126, 180, 1, 9, C.pk3); CH.px(127, 189, C.pk1); CH.rect(125, 177, 2, 3, C.g2); CH.rect(128, 176, 2, 4, C.g3); CH.px(127, 175, C.g2); // giant carrot
    CH.rect(337, 182, 5, 2, C.wh2); CH.rect(338, 184, 3, 1, C.wh1); // bowl
    CH.rect(186, 182, 3, 4, C.ye1); CH.px(187, 181, C.me0); CH.rect(186, 186, 3, 1, C.me0); // lantern
    CH.line(264, 178, 271, 172, C.wd1); // fishing rod
    // the fox
    CH.rect(192, 185, 8, 3, C.fox1); CH.rect(192, 187, 8, 1, C.fox0); CH.rect(198, 181, 4, 4, C.fox1); CH.px(198, 180, C.fox1); CH.px(201, 180, C.fox1); CH.rect(202, 183, 2, 1, C.wh2);
    CH.rect(192, 188, 1, 2, C.fox0); CH.rect(198, 188, 1, 2, C.fox0); CH.rect(188, 183, 4, 2, C.fox1); CH.rect(186, 182, 2, 2, C.wh2);
    // ducks
    for (const dx of [274, 285]) { CH.rect(dx, 190, 6, 3, C.wh2); CH.rect(dx + 4, 187, 3, 3, C.wh2); CH.rect(dx + 7, 188, 2, 1, C.ye1); CH.rect(dx, 192, 6, 1, C.wh1); }
    // cat asleep on the low ledge
    CH.rect(166, 143, 7, 3, C.fr2); CH.rect(166, 145, 7, 1, C.pk1); CH.rect(171, 141, 3, 3, C.fr2); CH.px(171, 140, C.fr2); CH.px(173, 140, C.fr2); CH.rect(164, 144, 2, 1, C.fr2);
    put(CH);
    // fishing line, falling fruit with a motion line, water from the can, the arrow in flight
    for (let y = 172; y < 191; y++) pb.px(271 + Math.round((y - 172) * 0.15), y, C.wh1);
    pb.rect(75, 72, 3, 3, C.fr2); pb.px(75, 72, C.fr3); pb.px(76, 68, C.wh2); pb.px(76, 66, C.wh2);
    for (const [dx, dy] of [[218, 88], [221, 86], [220, 91], [224, 84], [223, 89]]) { pb.px(dx, dy, C.wa2); pb.px(dx, dy - 1, C.wa3); }
    pb.rect(288, 41, 18, 1, C.wd2); pb.rect(286, 40, 2, 3, C.wh2); pb.px(285, 41, C.me2); pb.rect(306, 40, 2, 1, C.re1); pb.rect(306, 42, 2, 1, C.re1);
    for (const [sx, sy, sl] of [[310, 39, 6], [312, 43, 5], [309, 41, 8]]) pb.rect(sx, sy, sl, 1, C.cl1);
    // cook in the teapot window, ladle up
    const CK = NL();
    CK.rect(338, 168, 7, 6, C.sk2); CK.rect(337, 164, 9, 4, C.wh2); CK.rect(339, 162, 5, 2, C.wh2); CK.px(342, 170, OL); CK.px(344, 170, OL); CK.px(341, 172, C.re2);
    CK.rect(336, 174, 11, 4, C.wh2); CK.line(347, 175, 350, 169, C.me1); CK.rect(349, 168, 3, 2, C.me2);
    for (let y = 160; y < 182; y++) for (let x = 330; x < 354; x++) if (Math.hypot(x + 0.5 - 341, y + 0.5 - 171) > 6.5) CK.d[y * w + x] = 0;
    pb.draw(CK);
    // ---------- the big grumpy pumpkin: lives on the middle ledge, does not enjoy being watered ----------
    const PK = NL(), px0 = 238, py0 = 83, prx = 22, pry = 17;
    PK.ell(px0, py0, prx, pry, C.pk2);
    for (let y = 96; y < 104; y++) for (let x = 210; x < 266; x++) if (y > 97) PK.d[y * w + x] = 0;
    const ps = new Uint32Array(PK.d);
    for (let y = 60; y < 100; y++) for (let x = 210; x < 266; x++) if (ps[y * w + x]) {
      const a = ((x - px0 + 5) / (prx + 1)) ** 2 + ((y - py0 + 4) / (pry + 1)) ** 2, b = ((x - px0 + 10) / 8) ** 2 + ((y - py0 + 9) / 5) ** 2;
      let c = a > 1 ? C.pk1 : C.pk2; if (b < 1) c = C.pk3;
      const k = Math.sqrt(Math.max(0.05, 1 - ((y - py0) / pry) ** 2));
      for (const m of [-15, -7, 7, 15]) if (Math.round(px0 + m * k) === x) c = a > 1 ? C.pk0 : C.pk1;
      PK.px(x, y, c);
    }
    PK.px(px0 - 11, py0 - 10, C.pk4); PK.px(px0 - 10, py0 - 10, C.pk4);
    // stubby feet, little vine arms crossed in front
    PK.rect(225, 96, 7, 4, C.pk0); PK.rect(246, 96, 7, 4, C.pk0); PK.rect(225, 96, 7, 1, C.pk1); PK.rect(246, 96, 7, 1, C.pk1);
    // stem and leaves
    PK.rect(236, 60, 4, 7, C.wd1); PK.rect(236, 60, 1, 7, C.wd2); PK.rect(237, 58, 4, 3, C.wd1);
    PK.ell(229, 63, 6, 3, C.g2); PK.ell(228, 62, 4, 2, C.g3); PK.ell(247, 62, 6, 3, C.g1); PK.ell(246, 61, 4, 2, C.g2);
    put(PK);
    // face: heavy lids, angry brows, a grumpy frown with one tooth, crossed vine arms
    const face = NL();
    for (const ex of [228, 240]) { face.rect(ex, 78, 5, 3, C.wh2); face.rect(ex, 78, 5, 1, C.pk0); face.rect(ex + (ex < 235 ? 0 : 1), 79, 2, 2, OL); }
    for (let i = 0; i < 6; i++) { face.px(226 + i, 74 + (i >> 1), OL); face.px(226 + i, 75 + (i >> 1), OL); face.px(246 - i, 74 + (i >> 1), OL); face.px(246 - i, 75 + (i >> 1), OL); }
    face.rect(230, 88, 12, 1, OL); face.px(229, 89, OL); face.px(242, 89, OL); face.px(228, 90, OL); face.rect(235, 89, 2, 2, C.wh2);
    face.line(218, 86, 236, 92, C.g1); face.line(218, 87, 236, 93, C.g0); face.line(258, 86, 240, 92, C.g1); face.line(258, 87, 240, 93, C.g0);
    pb.draw(face);
    // anger mark and drips
    for (const [ax, ay] of [[254, 66], [256, 68], [254, 68], [256, 66]]) pb.px(ax, ay, C.re1);
    pb.px(255, 67, C.re1); pb.rect(253, 65, 1, 1, C.re0);
    pb.px(222, 74, C.wa3); pb.px(222, 75, C.wa2); pb.px(221, 76, C.wa2);
    // ---------- the tinkerer's walker machine ----------
    const WK = NL(), kx = 170;
    for (const [hx, kx2, fx] of [[kx - 5, kx - 9, kx - 6], [kx + 5, kx + 9, kx + 6]]) { WK.line(hx, 88, kx2, 93, C.me1); WK.line(hx + 1, 88, kx2 + 1, 93, C.me1); WK.line(kx2, 93, fx, 98, C.me1); WK.line(kx2 + 1, 93, fx + 1, 98, C.me1); WK.disc(kx2 + 0.5, 93.5, 1.6, C.me2); WK.rect(fx - 2, 98, 6, 2, C.me0); }
    WK.rect(kx - 11, 74, 22, 14, C.br1); WK.rect(kx - 11, 74, 22, 2, C.br2); WK.rect(kx - 11, 86, 22, 2, C.br0); WK.rect(kx + 9, 76, 2, 10, C.br0);
    for (let x = kx - 9; x < kx + 10; x += 4) { WK.px(x, 77, C.br0); WK.px(x, 84, C.br0); }
    WK.disc(kx - 2, 81, 2.5, C.wa2); WK.px(kx - 3, 80, C.wa3);
    WK.rect(kx + 6, 62, 3, 12, C.me0); WK.rect(kx + 5, 61, 5, 2, C.me1);
    WK.line(kx + 11, 80, kx + 17, 78, C.me1); WK.line(kx + 11, 81, kx + 17, 79, C.me1); WK.rect(kx + 17, 75, 2, 6, C.me0); WK.px(kx + 19, 75, C.me0); WK.px(kx + 19, 80, C.me0);
    WK.rect(kx + 18, 70, 1, 6, C.me2); WK.rect(kx + 17, 69, 3, 2, C.me2); // wrench in the claw
    // tinkerer head over the rim, goggles up
    WK.rect(kx - 7, 70, 7, 4, C.pu1); WK.rect(kx - 8, 63, 8, 7, C.sk2); WK.rect(kx - 8, 61, 8, 3, C.wh1); WK.rect(kx - 9, 62, 2, 4, C.wh1);
    WK.rect(kx - 8, 64, 8, 1, C.me0); WK.rect(kx - 6, 63, 2, 2, C.me2); WK.rect(kx - 3, 63, 2, 2, C.me2); WK.px(kx - 4, 67, OL); WK.px(kx - 2, 67, OL); WK.px(kx - 5, 68, C.re2); WK.rect(kx - 9, 68, 1, 2, C.wh1);
    put(WK);
    // ---------- steam, smoke puffs and birds ----------
    const puff = (lay, x, y, rr) => { lay.disc(x, y, rr, C.cl1); lay.disc(x - 1, y - 1, Math.max(1, rr - 1.5), C.cl0); };
    const ST = NL();
    for (const [x, y, rr] of [[357, 120, 3], [355, 113, 4.5], [359, 104, 5.5], [353, 95, 6.5], [358, 84, 7], [350, 76, 6], [345, 69, 4.5], [kx + 8, 56, 2.5], [kx + 11, 50, 3.5], [kx + 15, 43, 4]]) puff(ST, x, y, rr);
    for (let y = 30; y < 150; y++) for (let x = 290; x < 380; x++) if (ST.get(x, y) && !ST.get(x, y + 2) && ST.get(x, y) !== 0) ST.px(x, y, C.cl2);
    put(ST, C.cl3);
    const bird = (x, y, col, sit) => { const t = NL(); t.rect(x, y, 4, 3, col); t.rect(x + 3, y - 1, 2, 2, col); t.px(x + 5, y, C.ye1); t.px(x + 3, y - 1, OL); t.px(x - 1, y + 1, col); if (sit) { t.px(x + 1, y + 3, C.ye0); t.px(x + 2, y + 3, C.ye0); } else { t.rect(x + 1, y - 2, 2, 2, col); } put(t); };
    bird(237, 55, C.bl2, true); bird(363, 9, C.bl2, true); bird(93, 83, C.re2, true); bird(270, 27, C.bl2, true);
    bird(118, 44, C.bl2, false); bird(132, 52, C.bl2, false); bird(296, 18, C.re2, false);
    // falling leaves near the tree
    for (const [lx, ly] of [[96, 70], [104, 82], [88, 60], [110, 64]]) { pb.px(lx, ly, C.g3); pb.px(lx + 1, ly + 1, C.g2); }
    // ---------- dark foreground: grass along the bottom, a bush in each bottom corner ----------
    const FG = NL();
    for (let x = 0; x < w; x += 2) { const hh = 2 + ((x * 7) % 5) + ((x % 23) < 6 ? 5 : 0); FG.poly([[x - 1, h], [x + 1 + ((x * 3) % 3) - 1, h - hh], [x + 3, h]], C.fg0); }
    // a big dark leafy bush in the bottom-right corner, partly out of frame
    const leaves = [[366, 214, 14], [384, 200, 14], [352, 218, 10], [378, 186, 8], [392, 176, 10]];
    for (const [bx2, by2, rr] of leaves) FG.disc(bx2, by2, rr, C.fg0);
    for (const [bx2, by2, rr] of leaves) { FG.disc(bx2 - 3, by2 - 3, rr - 5, C.fg1); FG.px(bx2 - 6, by2 - 7, C.g0); }
    for (const [lx, ly] of [[340, 210], [346, 204], [356, 198]]) { FG.poly([[lx, ly + 6], [lx + 6, ly], [lx + 9, ly + 3], [lx + 4, ly + 8]], C.fg0); FG.line(lx + 1, ly + 6, lx + 7, ly + 1, C.fg1); }
    pb.draw(FG);
    // ---------- label card (pixel font + 6 swatches) ----------
    const label = '26 - cozy chunky pixel';
    const lw = ptextW(label) + 10, cx0 = 4, cy0 = 192;
    pb.rect(cx0, cy0, lw, 22, OL); pb.rect(cx0 + 1, cy0 + 1, lw - 2, 20, C.d0); pb.rect(cx0 + 1, cy0 + 1, lw - 2, 1, C.d1);
    ptext(pb, label, cx0 + 5, cy0 + 3, C.wh2);
    [C.sky[2], C.g2, C.d2, C.wa1, C.pk2, C.re1].forEach((c, i) => { pb.rect(cx0 + 5 + i * 11, cy0 + 11, 9, 8, OL); pb.rect(cx0 + 6 + i * 11, cy0 + 12, 7, 6, c); });
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  },
};
