// Style 13 4-colour handheld pixel. 160x144 screen, exactly 4 shades of one green-grey hue, 8x8 tiles, scaled 7x (nearest)
// and centred in a plain border of the darkest shade. The label card sits in the border and uses the same 4 shades.
GENRES['13'] = {
  draw(ctx) {
    const C = ['#1e2a22', '#4f6b52', '#8fa882', '#c9d8b5']; // 0 darkest .. 3 lightest
    const BW = 160, BH = 144, pb = new PB(BW, BH), r = RNG(1313);
    const idx = new Map(C.map((c, i) => [c32(c), i]));
    const shade = (x, y) => idx.get(pb.get(x, y));
    const th = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    // lighten pixels one shade inside a radius, dithered (the 4-colour way to draw light)
    const lighten = (cx, cy, rad, str = 1) => { for (let y = cy - rad; y <= cy + rad; y++) for (let x = cx - rad; x <= cx + rad; x++) { const d = Math.hypot(x + 0.5 - cx, y + 0.5 - cy) / rad; if (d > 1 || x < 0 || y < 0 || x >= BW || y >= BH) continue; const s = shade(x, y); if (s === undefined || s === 3) continue; if (th(x, y) < (1 - d) * str) pb.px(x, y, C[s + 1]); } };
    const sprite = (rows, ox, oy) => rows.forEach((row, j) => [...row].forEach((ch, i) => { if (ch !== '.') pb.px(ox + i, oy + j, C[+ch]); }));

    // ---------- sky: dark at the top, dithered to the light horizon band ----------
    for (let y = 0; y < BH; y++) for (let x = 0; x < BW; x++) {
      let c; if (y < 18) c = 0; else if (y < 44) c = th(x, y) < (y - 18) / 26 ? 1 : 0; else if (y < 58) c = 1; else if (y < 78) c = th(x, y) < (y - 58) / 20 ? 2 : 1; else c = 2;
      pb.px(x, y, C[c]);
    }
    // stars
    for (const [x, y, big] of [[60, 8, 1], [92, 14, 0], [120, 6, 1], [146, 20, 0], [74, 30, 0], [104, 36, 1], [8, 44, 0], [138, 42, 0], [52, 22, 0]]) { pb.px(x, y, C[3]); if (big) { pb.px(x - 1, y, C[2]); pb.px(x + 1, y, C[2]); pb.px(x, y - 1, C[2]); pb.px(x, y + 1, C[2]); } }
    // moon (top-left) with a dithered halo
    lighten(26, 26, 20, 0.6);
    pb.disc(26, 26, 10, C[3]);
    for (const [x, y] of [[22, 22], [23, 22], [22, 23], [29, 29], [30, 29], [28, 21], [24, 31]]) pb.px(x, y, C[2]);
    for (let y = 16; y < 37; y++) for (let x = 16; x < 37; x++) { const d = Math.hypot(x + 0.5 - 26, y + 0.5 - 26); if (d <= 10 && d > 8.6 && x + y > 54) pb.px(x, y, C[2]); }

    // ---------- distant hills: 3 layers (far = 50% dither, mid = solid, near = darkest dither) ----------
    const ridge = (base, amp, f1, ph) => x => Math.round(base - Math.abs(Math.sin(x * f1 + ph)) * amp - Math.sin(x * f1 * 3.1 + ph) * amp * 0.2);
    const layer = (f, fn) => { for (let x = 0; x < BW; x++) for (let y = f(x); y < BH; y++) pb.px(x, y, C[fn(x, y)]); };
    const far = ridge(76, 14, 0.035, 0.4), mid = ridge(86, 11, 0.05, 1.7), near = ridge(96, 8, 0.03, 2.9);
    layer(far, (x, y) => ((x + y) & 1) ? 1 : 2);
    layer(mid, () => 1);
    layer(near, (x, y) => (y === near(x) ? 2 : (y === near(x) + 1 && (x & 1)) ? 2 : 1));
    // tiny round trees on the mid ridge
    for (const tx of [18, 46, 98, 132]) { const ty = mid(tx); pb.disc(tx + 0.5, ty - 2, 2.6, C[0]); pb.px(tx, ty, C[0]); pb.px(tx - 1, ty - 4, C[1]); }

    // ---------- main hill: 8x8 tiles. column heights in 4 px steps -> flat, 2:1 and 1:1 slope tiles ----------
    const hRaw = c => { const x = c * 8; return x <= 128 ? 104 + 0.003 * (x - 64) ** 2 : 116.3 + 0.1 * (x - 128); };
    const hq = []; for (let c = 0; c <= 20; c++) hq.push(Math.round(hRaw(c) / 4) * 4);
    const top = x => { const c = Math.min(19, Math.floor(x / 8)), t = (x - c * 8) / 8; return Math.round(hq[c] + (hq[c + 1] - hq[c]) * t); };
    const DIRT = ['22222222', '22122222', '22222212', '21222222', '22222222', '22222122', '12222222', '22212222'];
    for (let x = 0; x < BW; x++) { const t = top(x); for (let y = t; y < BH; y++) { const d = y - t; let c; if (d === 0) c = 3; else if (d === 1) c = (x & 1) ? 3 : 2; else if (d < 4) c = 2; else c = +DIRT[y & 7][x & 7]; pb.px(x, y, C[c]); } }
    // grass tufts poking above the surface (on the 8 px grid rhythm)
    for (let x = 2; x < BW; x += 3 + ((x * 7) % 4)) { const t = top(x); pb.px(x, t - 1, C[3]); if ((x % 5) === 0) pb.px(x + 1, t - 2, C[3]); }
    // deeper ground: darker band of tiles near the bottom
    for (let y = 132; y < BH; y++) for (let x = 0; x < BW; x++) if (shade(x, y) === 2 && th(x, y) < (y - 131) / 10) pb.px(x, y, C[1]);

    // ---------- ruined tower: 4 tiles wide, brick tiles, lit left column ----------
    const TX = 112, TW = 32, TT = 40, TB = top(TX + 16) + 1;
    const BRICK = ['11101111', '11101111', '11101111', '00000000', '11111110', '11111110', '11111110', '00000000'];
    const topAt = x => { const c = Math.floor((x - TX) / 4); return TT + [10, 2, 2, 12, 8, 18, 24, 30][Math.min(7, c)] + 0; }; // broken top in half-tile steps
    for (let x = TX; x < TX + TW; x++) for (let y = topAt(x); y < TB; y++) {
      let c = +BRICK[(y - TT) & 7][(x - TX) & 7];
      if (x < TX + 8 && c === 1) c = 2;                // lit side
      if (x >= TX + TW - 4 && c === 1 && ((x + y) & 1)) c = 0; // shadow side, dithered
      pb.px(x, y, C[c]);
    }
    // outline
    for (let x = TX; x < TX + TW; x++) pb.px(x, topAt(x), C[0]);
    for (let y = TT; y < TB; y++) { if (y >= topAt(TX)) pb.px(TX, y, C[0]); if (y >= topAt(TX + TW - 1)) pb.px(TX + TW - 1, y, C[0]); }
    for (let x = TX + 1; x < TX + TW; x++) if (topAt(x) !== topAt(x - 1)) for (let y = Math.min(topAt(x), topAt(x - 1)); y <= Math.max(topAt(x), topAt(x - 1)); y++) pb.px(x - (topAt(x) > topAt(x - 1) ? 0 : 1), y, C[0]);
    // lit window (arched), dark small window, door
    const WIN = ['..00..', '.0330.', '033330', '033330', '033330', '033330', '033330', '000000'];
    lighten(TX + 16, TT + 25, 9, 0.6); sprite(WIN, TX + 13, TT + 21);
    sprite(['000', '000', '000'], TX + 6, TT + 44);
    sprite(['.0000.', '000000', '000000', '000000', '000000', '000000', '000000', '000000'], TX + 18, TB - 8);
    // cracks and moss (moss = mid shade dither on the lit side, the 4-colour way)
    for (const [x, y] of [[TX + 24, TT + 36], [TX + 25, TT + 37], [TX + 25, TT + 38], [TX + 24, TT + 39], [TX + 24, TT + 40], [TX + 9, TT + 60], [TX + 10, TT + 61], [TX + 10, TT + 62], [TX + 11, TT + 63]]) pb.px(x, y, C[0]);
    for (let y = TB - 7; y < TB; y++) for (let x = TX + 1; x < TX + 12; x++) if (((x + y) & 1) && (y - (TB - 7)) * 1.6 > (x - TX) * 0.5) pb.px(x, y, C[1]);
    for (let y = TT + 14; y < TT + 22; y++) for (let x = TX + 1; x < TX + 4; x++) if ((x + y) & 1) pb.px(x, y, C[1]);
    // fallen blocks
    sprite(['0000', '0220', '0000'], TX - 9, top(TX - 7) - 2); sprite(['000', '020', '000'], TX + TW + 2, top(TX + TW + 3) - 2); sprite(['000', '000'], TX - 16, top(TX - 15) - 1);

    // ---------- fireflies (few, away from the hero) ----------
    for (const [x, y] of [[40, 70], [92, 62], [100, 84], [150, 78], [154, 60], [28, 86], [86, 46]]) { lighten(x, y, 3, 0.9); pb.px(x, y, C[3]); }

    // ---------- wanderer (faces right, walking, lantern held forward); 24 px tall ----------
    // light: the lantern on the right is the key (lit right edge), the moon gives a thin rim on the top-left
    const WX = 56, WY = top(64) - 24; // feet on the ground at x ~ 64 (40% of the width)
    lighten(WX + 14, WY + 14, 22, 0.75); lighten(WX + 13, WY + 14, 11, 0.85); // lantern light: two dithered steps of falloff
    // contact shadow + a short cast shadow to the left (away from the lantern), dithered darkest shade on the ground
    for (let x = WX - 10; x < WX + 15; x++) { const t = top(x); for (let y = t; y < t + 2; y++) { const sh = shade(x, y); if (sh === undefined) continue; if (x >= WX + 2 || ((x + y) & 1)) pb.px(x, y, C[sh > 1 ? 1 : 0]); } }
    sprite([
      '....000.........',
      '....02100.......',
      '.....02110......',
      '.....021110.....',
      '....02111330....',
      '....02113030....',
      '....01111330....',
      '....00111330....',
      '..0220011100....',
      '.022220222220...',
      '0222002111112330',
      '.000.0211111200.',
      '.....021111120..',
      '....02111111220.',
      '....02110111220.',
      '...021101111220.',
      '...021101111220.',
      '...001111111200.',
      '....00000000....',
      '....010..010....',
      '....010...010...',
      '...010....010...',
      '...010.....010..',
      '..0000....00000.',
    ], WX, WY);
    // lantern hanging from the hand
    pb.px(WX + 14, WY + 11, C[0]);
    sprite(['.000.', '03330', '03330', '03330', '.000.'], WX + 12, WY + 12);

    // ---------- fox (just in front, facing right), lit on its left side by the lantern ----------
    const FXp = 76, FYp = top(84) - 10;
    for (let x = FXp + 2; x < FXp + 22; x++) { const t = top(x); for (let y = t; y < t + 2; y++) { const sh = shade(x, y); if (sh === undefined) continue; if (x < FXp + 17 || ((x + y) & 1)) pb.px(x, y, C[sh > 1 ? 1 : 0]); } }
    sprite([
      '............0.0...',
      '...........02020..',
      '.000.......022220.',
      '03330......0220220',
      '023330000002222220',
      '.0322222222223300.',
      '..03222222222330..',
      '...032222223330...',
      '....01.01..10.10..',
      '....00.00..00.00..',
    ], FXp, FYp);

    // ---------- foreground: dark grass and a bush partly out of the screen (nearest plane, frames the scene) ----------
    pb.ell(4, 148, 20, 15, C[0]); pb.ell(20, 150, 11, 10, C[0]); pb.ell(-2, 136, 9, 8, C[0]);
    for (const [x, y] of [[12, 134], [18, 139], [24, 142], [2, 128], [8, 131]]) pb.disc(x, y, 2.2, C[0]); // leafy bumps on the bush edge
    for (const [x, h, l] of [[131, 12, 2], [136, 20, 3], [140, 28, 2], [144, 22, 4], [148, 31, 1], [152, 24, 3], [156, 30, -2], [159, 18, -1], [34, 12, 2], [30, 16, -2]])
      pb.poly([[x - 1.6, BH], [x + l, BH - h], [x + 1.6, BH]], C[0]);
    for (const [x, y] of [[8, 136], [5, 140], [20, 141]]) pb.px(x, y, C[1]); // a few leaf glints so it is not a hole

    // ---------- present: 7x, centred, plain darkest border ----------
    const S = 7, OX = (W - BW * S) / 2, OY = (H - BH * S) / 2;
    ctx.imageSmoothingEnabled = false; ctx.fillStyle = C[0]; ctx.fillRect(0, 0, W, H);
    ctx.drawImage(pb.toCanvas(), OX, OY, BW * S, BH * S);

    // ---------- label card in the left border (pixel font, same 4 shades, 4x pixels) ----------
    const lb = new PB(92, 40);
    lb.fill(C[1]); lb.rect(1, 1, 90, 38, C[0]); lb.rect(2, 2, 88, 36, C[1]);
    let cx = ptext(lb, '13', 5, 5, C[3]); lb.px(cx + 1, 7, C[3]); ptext(lb, '4-COLOUR', cx + 4, 5, C[3]);
    ptext(lb, 'HANDHELD PIXEL', 5, 13, C[3]);
    // 6 swatches: the 4 shades + the two 50% dither mixes the art uses
    for (let i = 0; i < 6; i++) { const x = 5 + i * 14, y = 23; lb.rect(x - 1, y - 1, 14, 12, C[0]); if (i < 4) lb.rect(x, y, 12, 10, C[i]); else for (let yy = 0; yy < 10; yy++) for (let xx = 0; xx < 12; xx++) lb.px(x + xx, y + yy, C[((xx + yy) & 1) ? (i === 4 ? 1 : 2) : (i === 4 ? 0 : 3)]); }
    ctx.drawImage(lb.toCanvas(), 8, H - 8 - 40 * 4, 92 * 4, 40 * 4);
    this.info = 'colours in screen: ' + pb.countColours();
  },
};
