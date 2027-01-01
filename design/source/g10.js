// 10 Horror platformer — low-res pixel horror: 320x180 x6, 8 desaturated colours (one deep red, used once), ordered dithering, darkness + lantern light, vignette, grain.
// The grey ramp is hue-shifted: darks lean cold blue (moonlight, fog), the top two lean warm (the lantern, the window).
GENRES['10'] = {
  draw(ctx) {
    const w = 320, h = 180, r = RNG(1010);
    const G = ['#08090d', '#14161d', '#22242c', '#33363e', '#4c4c52', '#7a6c5e', '#b8a284']; const RED = '#8a1c1c';
    const pb = new PB(w, h);
    const idx = new Map(G.map((c, i) => [c32(c), i]));
    const th = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    // soft dithered band: lifts pixels toward `col` with a smooth falloff above and below (no hard rectangle edges)
    function fog(yc, half, col, maxT, x0 = 0, x1 = w) { const ci = idx.get(c32(col)); for (let y = Math.max(0, yc - half); y < Math.min(h, yc + half); y++) { const t = maxT * (1 - Math.abs(y - yc) / half); for (let x = x0; x < x1; x++) { const v = idx.get(pb.d[y * w + x]); if (v !== undefined && v < ci && th(x, y) < t * (0.75 + 0.25 * Math.sin(x * 0.07 + y * 0.3))) pb.d[y * w + x] = c32(col); } } }
    // ---------- sky: deep at the top, a pale fog glow at the horizon ----------
    pb.vgrad(0, 0, w, 150, [G[1], G[2], G[3], G[4], G[3]]);
    // moon with cloud wisps crossing it, and a dithered halo
    const mx = 66, my = 32;
    for (let rr = 30; rr > 14; rr -= 8) { const ci = rr > 22 ? 3 : 4; for (let y = my - rr; y <= my + rr; y++) for (let x = mx - rr; x <= mx + rr; x++) { const d = Math.hypot(x - mx, y - my); if (d <= rr && d > rr - 8) { const v = idx.get(pb.get(x, y)); if (v !== undefined && v < ci && th(x, y) < 0.5) pb.px(x, y, G[ci]); } } }
    pb.disc(mx, my, 12, G[6]); pb.disc(mx + 3, my - 2, 10, G[6]);
    for (const [cx, cy, cr] of [[mx + 4, my + 3, 3], [mx - 4, my - 4, 2], [mx + 2, my - 6, 1.5]]) pb.disc(cx, cy, cr, G[5]);
    for (let x = mx - 30; x < mx + 40; x++) { const y1 = my + 4 + Math.round(Math.sin(x * 0.15) * 1.5); pb.px(x, y1, G[3]); if (x % 3) pb.px(x, y1 + 1, G[3]); const y2 = my - 6 + Math.round(Math.sin(x * 0.2 + 1) * 1); if (x > mx - 18 && x < mx + 24 && x % 2) pb.px(x, y2, G[4]); }
    // ---------- far forest: thin, pale, low contrast ----------
    for (let i = 0; i < 46; i++) { const x = r() * w | 0, wd = 1 + (r() * 3 | 0), top = 26 + (r() * 30 | 0); if (x > mx - 16 && x < mx + 16) continue; pb.rect(x, top, wd, 140, G[3]); if (r() < 0.7) pb.line(x, top + 10 + (r() * 20 | 0), x + (r() < 0.5 ? -6 : 6 + wd), top + (r() * 8 | 0), G[3]); }
    fog(98, 26, G[4], 0.7);
    // ---------- the tall one: between the trees, no face, too-long arms ----------
    const fx = 196, fy = 40;
    // a pale patch of fog behind it so its outline reads
    for (let y = 0; y < 150; y++) for (let x = fx - 70; x < fx + 70; x++) { const d = Math.hypot((x - fx) / 60, (y - 62) / 64); if (d >= 1) continue; const v = idx.get(pb.get(x, y)); const ci = d < 0.55 ? 4 : 3; if (v !== undefined && v < ci && th(x, y) < (1 - d) * 1.3) pb.px(x, y, G[ci]); }
    pb.rect(fx - 4, fy + 10, 9, 44, G[0]); pb.ell(fx, fy + 4, 5, 7, G[0]);
    pb.line(fx - 4, fy + 14, fx - 14, fy + 40, G[0]); pb.line(fx - 14, fy + 40, fx - 16, fy + 76, G[0]); pb.line(fx - 5, fy + 14, fx - 15, fy + 40, G[0]); pb.line(fx - 15, fy + 40, fx - 17, fy + 76, G[0]);
    pb.line(fx + 4, fy + 14, fx + 13, fy + 42, G[0]); pb.line(fx + 13, fy + 42, fx + 14, fy + 78, G[0]); pb.line(fx + 5, fy + 14, fx + 14, fy + 42, G[0]); pb.line(fx + 14, fy + 42, fx + 15, fy + 78, G[0]);
    pb.line(fx - 2, fy - 2, fx - 8, fy - 14, G[0]); pb.line(fx - 6, fy - 10, fx - 13, fy - 13, G[0]); pb.line(fx - 8, fy - 14, fx - 7, fy - 20, G[0]);
    pb.line(fx + 2, fy - 2, fx + 9, fy - 12, G[0]); pb.line(fx + 7, fy - 9, fx + 14, fy - 10, G[0]); pb.line(fx + 9, fy - 12, fx + 11, fy - 19, G[0]);
    pb.ell(fx - 2, fy + 14, 8, 6, G[0]);
    for (const d of [-17, -16, 14, 15]) { pb.px(fx + d - 1, fy + 79, G[0]); pb.px(fx + d + 1, fy + 80, G[0]); pb.px(fx + d, fy + 80, G[0]); }
    pb.rect(fx - 3, fy + 54, 3, 60, G[0]); pb.rect(fx + 1, fy + 54, 3, 60, G[0]);
    // the fog swallows its legs
    fog(126, 16, G[3], 0.6, 150, 240);
    // ---------- mid forest: darker trunks, moonlit left edges, flared roots ----------
    for (let i = 0; i < 12; i++) {
      const x = i * 28 + (r() * 10 | 0); if (Math.abs(x - fx) < 20 || x > 222 || (x > mx - 18 && x < mx + 14)) continue; const wd = 4 + (r() * 4 | 0);
      pb.rect(x, 0, wd, 150, G[2]); pb.rect(x, 0, 1, 150, G[3]);
      for (let y = 6; y < 146; y += 9 + (r() * 6 | 0)) pb.px(x + 1 + (r() * (wd - 2) | 0), y, G[1]); // bark knots
      pb.poly([[x - 3, 150], [x, 138], [x + wd, 138], [x + wd + 3, 150]], G[2]);
      for (let k = 0; k < 3; k++) { const y = 16 + (r() * 60 | 0), d = r() < 0.5 ? -1 : 1, ex = x + (d > 0 ? wd : 0) + d * (10 + r() * 12), ey = y - 6 - r() * 8; pb.line(x + (d > 0 ? wd : 0), y, ex, ey, G[2]); pb.line(ex, ey, ex + d * 3, ey - 4, G[2]); }
    }
    fog(136, 16, G[4], 0.45, 0, 226);
    // ---------- house on the right: porch, sagging roof, one lit window ----------
    pb.poly([[224, 62], [262, 36], [302, 62]], G[2]); pb.line(224, 62, 262, 36, G[3]); for (let k = 0; k < 7; k++) pb.rect(236 + k * 8, 50 + (k % 3), 4, 1, G[1]);
    pb.rect(270, 40, 6, 12, G[2]); pb.rect(270, 40, 1, 12, G[3]); // chimney
    pb.rect(232, 62, 64, 80, G[2]);
    for (let y = 64; y < 142; y += 4) pb.rect(232, y, 64, 1, G[1]);
    pb.rect(232, 62, 1, 80, G[3]);
    pb.rect(245, 75, 16, 20, G[3]); pb.rect(246, 76, 14, 18, G[5]); pb.rect(247, 77, 12, 16, G[6]); pb.rect(253, 77, 1, 16, G[4]); pb.rect(247, 84, 12, 1, G[4]);
    pb.rect(248, 78, 3, 5, G[5]); // a curtain
    pb.rect(244, 95, 18, 2, G[3]); // sill
    pb.rect(268, 108, 16, 34, G[1]); pb.rect(268, 108, 2, 34, G[0]); pb.px(281, 125, G[4]); // door, slightly open
    pb.rect(224, 132, 80, 3, G[4]); pb.rect(224, 135, 80, 1, G[2]); for (let x = 226; x < 304; x += 12) pb.rect(x, 136, 2, 14, G[2]);
    pb.rect(228, 104, 2, 28, G[3]); pb.rect(298, 104, 2, 28, G[3]); pb.rect(226, 102, 76, 3, G[3]); // porch roof
    pb.rect(298, 0, 22, 180, G[1]);
    // ---------- ground: boardwalk with a broken gap, mud below ----------
    pb.rect(0, 146, w, 34, G[2]);
    for (let x = 0; x < 232; x += 9) { if (x >= 198 && x < 216) continue; pb.rect(x, 146, 8, 3, G[5]); pb.rect(x, 146, 8, 1, G[6]); pb.rect(x, 149, 8, 1, G[3]); pb.px(x + 1, 147, G[4]); }
    pb.rect(198, 146, 18, 12, G[0]); pb.line(197, 146, 202, 152, G[4]); pb.line(216, 146, 212, 151, G[4]); // the gap: jump it
    for (let x = 4; x < 232; x += 27) { if (x > 190 && x < 220) continue; pb.rect(x, 150, 2, 10, G[1]); }
    for (let x = 0; x < w; x += 2) { const hh = 1 + (r() * 4 | 0); if (x < 232 && r() < 0.6) continue; pb.rect(x, 146 - hh, 1, hh, G[3]); }
    pb.rect(0, 156, w, 24, G[1]);
    for (let i = 0; i < 40; i++) pb.px(r() * w | 0, 158 + (r() * 20 | 0), G[2]);
    // ---------- dead tree in front, left (closer: darker) ----------
    pb.rect(18, 20, 10, 140, G[1]); pb.rect(18, 20, 1, 140, G[2]);
    pb.line(22, 50, 4, 30, G[1]); pb.line(23, 50, 5, 30, G[1]); pb.line(26, 40, 52, 18, G[1]); pb.line(26, 41, 52, 19, G[1]); pb.line(40, 30, 46, 10, G[1]); pb.line(8, 34, 2, 22, G[1]);
    pb.poly([[13, 160], [18, 140], [28, 140], [33, 160]], G[1]);
    pb.line(48, 21, 48, 34, G[3]); pb.ell(48, 40, 3, 6, G[3]); pb.px(47, 37, G[4]); // a sack on a rope
    // broken fence
    for (let x = 100; x < 160; x += 8) { if (x === 132) continue; pb.rect(x, 128 + (x % 3), 2, 18, G[3]); pb.px(x, 128 + (x % 3), G[4]); }
    pb.line(100, 133, 128, 135, G[3]); pb.line(136, 132, 158, 130, G[3]); pb.line(128, 135, 131, 140, G[3]);
    // crate to hide behind
    pb.rect(60, 131, 17, 15, G[4]); pb.rect(60, 131, 17, 1, G[5]); pb.rect(60, 138, 17, 1, G[3]); pb.line(60, 131, 76, 145, G[3]); pb.rect(76, 131, 1, 15, G[3]); pb.rect(60, 131, 1, 15, G[5]);
    // ---------- hero: small child in a raincoat, lantern held out (22 px) ----------
    const hx = 150, hy = 146;
    const hero = new PB(w, h);
    hero.rect(hx - 3, hy - 4, 3, 4, G[2]); hero.rect(hx + 1, hy - 4, 3, 4, G[2]); hero.rect(hx + 1, hy - 4, 3, 1, G[4]); // boots
    hero.poly([[hx - 4, hy - 4], [hx - 3, hy - 14], [hx + 4, hy - 14], [hx + 6, hy - 4]], G[4]); // coat
    hero.rect(hx + 3, hy - 13, 2, 9, G[5]); hero.rect(hx - 4, hy - 13, 1, 9, G[3]); hero.px(hx, hy - 10, G[3]); hero.px(hx, hy - 7, G[3]);
    hero.ell(hx + 0.5, hy - 18, 5, 5, G[4]); hero.rect(hx - 4, hy - 22, 8, 2, G[4]); hero.px(hx, hy - 24, G[4]); hero.px(hx + 1, hy - 24, G[4]); hero.px(hx + 1, hy - 25, G[4]); // hood with a point
    hero.rect(hx, hy - 19, 4, 4, G[6]); hero.px(hx + 2, hy - 18, G[0]); hero.px(hx + 3, hy - 16, G[5]); // face, one eye, lit cheek
    hero.rect(hx + 4, hy - 21, 1, 6, G[5]); // lantern-lit hood edge
    hero.rect(hx + 5, hy - 12, 3, 1, G[4]); hero.rect(hx + 7, hy - 12, 1, 3, G[3]); // arm out
    hero.rect(hx + 6, hy - 9, 4, 1, G[3]); hero.rect(hx + 6, hy - 8, 4, 4, G[6]); hero.rect(hx + 6, hy - 4, 4, 1, G[3]); hero.px(hx + 7, hy - 7, G[5]); // lantern
    pb.draw(hero.outline(G[0]));
    // ---------- darkness pass: lower each pixel along the ramp by distance from the lights ----------
    const LX = hx + 8, LY = hy - 6;
    const lights = [[LX, LY, 76, 1], [253, 86, 44, 0.9], [256, 120, 34, 0.5], [mx, my, 96, 0.75], [fx, 74, 62, 0.62]];
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const v = pb.d[y * w + x]; const i0 = idx.get(v); if (i0 === undefined) continue;
      let light = 0; for (const [lx, ly, lr, s] of lights) { const d = Math.hypot(x - lx, (y - ly) * 1.15) / lr; light = Math.max(light, (1 - d) * s); }
      light = Math.max(light, 0.5 * Math.exp(-(((y - 120) / 30) ** 2)));
      let dark = 2.3 * (1 - Math.max(0, light));
      // only the lantern and the window may show the warm top tones
      const warm = Math.max(1 - Math.hypot(x - LX, y - LY) / 44, 1 - Math.hypot(x - 253, y - 86) / 14, 1 - Math.hypot(x - mx, y - my) / 14, 0);
      if (Math.hypot(x - mx, y - my) < 13) dark = Math.min(dark, 0.4);
      if (i0 >= 5 && warm <= 0) dark = Math.max(dark, 1.2);
      const steps = Math.floor(dark) + ((dark % 1) > th(x, y) ? 1 : 0);
      pb.d[y * w + x] = c32(G[Math.max(0, i0 - steps)]);
    }
    // lantern glow ring on the dark boardwalk and mud (warm falloff, dithered)
    for (let y = LY - 30; y < LY + 30; y++) for (let x = LX - 40; x < LX + 40; x++) { const d = Math.hypot(x - LX, (y - LY) * 1.2); if (d < 26 && d > 6) { const v = idx.get(pb.get(x, y)); if (v !== undefined && v <= 2 && th(x, y) < (1 - d / 26) * 0.5) pb.px(x, y, G[v + 1]); } }
    // moths around the lantern, ash drifting down
    for (const [ox, oy] of [[-6, -10], [7, -14], [12, -4]]) { pb.px(LX + ox, LY + oy, G[6]); pb.px(LX + ox + 1, LY + oy, G[5]); }
    for (let i = 0; i < 26; i++) pb.px(r() * w | 0, r() * 140 | 0, G[3]);
    // ---------- foreground silhouettes: tall grass and a branch, partly out of frame ----------
    for (let i = 0; i < 22; i++) { const bx = i < 11 ? (i * 5 + (r() * 4 | 0)) : (262 + (i - 11) * 5 + (r() * 4 | 0)), bh = 14 + (r() * 22 | 0), lean = (r() - 0.5) * 10; pb.line(bx, 180, bx + lean, 180 - bh, G[0]); pb.line(bx + 1, 180, bx + lean + 1, 180 - bh + 3, G[0]); }
    pb.line(320, 4, 270, 10, G[0]); pb.line(320, 5, 270, 11, G[0]); pb.line(320, 6, 280, 12, G[0]); pb.line(290, 9, 280, 20, G[0]); pb.line(300, 7, 296, 24, G[0]); pb.line(296, 24, 292, 30, G[0]);
    // vignette (dither to black at the edges)
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const dx = (x - w / 2) / (w / 2), dy = (y - h / 2) / (h / 2); const v = Math.max(0, Math.hypot(dx * 0.85, dy) - 0.8) * 2.0;
      if (th(x, y) < v) pb.px(x, y, G[0]);
    }
    // film grain: a few pixels one step lighter (never into the warm tones)
    for (let i = 0; i < 420; i++) { const x = r() * w | 0, y = r() * h | 0; const v = idx.get(pb.get(x, y)); if (v !== undefined && v < 4) pb.px(x, y, G[v + 1]); }
    // the one red accent: two eyes under the porch, in the dark
    pb.rect(257, 145, 2, 1, RED); pb.rect(262, 145, 2, 1, RED);
    // almost no UI: three tiny lantern-oil flames, bottom left
    for (let i = 0; i < 3; i++) { const x = 8 + i * 7, y = 166, c = i < 2 ? G[6] : G[3]; pb.rect(x, y + 2, 3, 3, c); pb.px(x + 1, y + 1, c); pb.px(x + 1, y, c); if (i < 2) pb.px(x + 1, y + 3, G[5]); }
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
