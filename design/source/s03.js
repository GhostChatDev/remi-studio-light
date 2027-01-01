// Style 03 — Low-res pixel horror. 256x144 base shown at 7x (whole-pixel scale, black border), 9 desaturated colours
// + one deep red accent used once, ordered dithering for every gradient, darkness lit only by the lantern
// (and a weak moon behind cloud), vignette and grain. Same scene as every style picture, but eerie.
GENRES['03'] = {
  draw(ctx) {
    const w = 256, h = 144, r = RNG(303);
    if (!F3['·']) F3['·'] = '000000010000000';
    const G = ['#0a0a0c', '#16151a', '#24212a', '#353039', '#4b4448', '#6a5f5c', '#8f8274', '#bdb09a', '#e2d6b4'];
    const RED = '#8a1c1c';
    const GP = [[0, 0.84], [0.15, 0.80], [0.40, 0.755], [0.58, 0.745], [0.78, 0.725], [0.92, 0.75], [1.0, 0.78]];
    const gyN = u => { for (let i = 0; i < GP.length - 1; i++) { const [a, ya] = GP[i], [b, yb] = GP[i + 1]; if (u <= b) { const t = (u - a) / (b - a); return ya + (yb - ya) * (1 - Math.cos(t * Math.PI)) / 2; } } return GP[GP.length - 1][1]; };
    const gy = x => Math.round(gyN(x / w) * h);
    const pb = new PB(w, h);
    // ---------- sky (lit values; the darkness pass comes later) ----------
    // flat sky bands (no dither here: the darkness pass below dithers once, so no moire)
    pb.rect(0, 0, w, 40, G[4]); pb.rect(0, 40, w, 34, G[5]); pb.rect(0, 74, w, 26, G[6]);
    for (let i = 0; i < 14; i++) pb.px(r() * w | 0, r() * 40 | 0, G[6]);
    // moon behind a band of cloud
    const mx = 36, my = 26;
    // (the moon itself is drawn after the darkness pass so it stays a clean shape)
    // ---------- distant hills, three layers ----------
    const lyr = (base, a1, f1, p1, a2, f2) => x => Math.round((base + a1 * Math.sin(x / w * f1 + p1) + a2 * Math.sin(x / w * f2)) * h);
    const L1 = lyr(0.60, 0.035, 7, 1, 0.015, 19), L2 = lyr(0.665, 0.035, 5, 2.5, 0.012, 23), L3 = lyr(0.715, 0.03, 4, 0.5, 0.01, 17);
    for (let x = 0; x < w; x++) { let y = L1(x); pb.dith(x, y, 1, h - y, G[4], G[3], 0.35); }
    for (let i = 0; i < 30; i++) { const x = r() * w | 0, y = L2(x); pb.line(x, y, x, y - 5 - (r() * 7 | 0), G[2]); pb.line(x, y - 4, x + (r() < 0.5 ? -2 : 2), y - 7, G[2]); } // dead trees
    for (let x = 0; x < w; x++) { const y = L2(x); pb.rect(x, y, 1, h - y, G[3]); }
    pb.dith(0, 92, w, 12, G[3], G[4], 0.4); // fog in the valley
    for (let x = 0; x < w; x++) { const y = L3(x); pb.rect(x, y, 1, h - y, G[2]); }
    // ---------- main hill ----------
    for (let x = 0; x < w; x++) { const y = gy(x); pb.rect(x, y, 1, h - y, G[4]); pb.px(x, y, G[5]); if (r() < 0.5) pb.px(x, y - 1, G[4]); }
    for (let i = 0; i < 200; i++) { const x = r() * w | 0, y = gy(x) + 2 + (r() * 40 | 0); pb.px(x, y, G[3]); }
    for (let x = 0; x < w; x += 2) if (r() < 0.4) { const y = gy(x); pb.line(x, y, x + 1, y - 2 - (r() * 2 | 0), G[5]); }
    // ---------- ruined tower: tall, black against the sky ----------
    const tx = 190, tw = 20, tb = gy(200) + 2, tt = 36;
    pb.poly([[tx, tb], [tx, tt + 2], [tx + 4, tt + 2], [tx + 4, tt - 2], [tx + 7, tt - 2], [tx + 7, tt + 4], [tx + 11, tt + 8], [tx + 13, tt + 3], [tx + 16, tt + 12], [tx + tw, tt + 14], [tx + tw, tb]], G[1]);
    pb.rect(tx, tt + 2, 2, tb - tt - 2, G[3]); pb.rect(tx + 4, tt - 2, 3, 1, G[3]); pb.rect(tx + 2, tt + 2, 2, 1, G[3]);
    for (let y = tt + 6, k = 0; y < tb; y += 5, k++) { pb.rect(tx + 2, y, tw - 2, 1, G[0]); for (let x = tx + (k & 1 ? 4 : 8); x < tx + tw; x += 8) pb.rect(x, y + 1, 1, 4, G[0]); }
    pb.rect(tx + 8, tt + 18, 5, 8, G[0]); pb.rect(tx + 9, tt + 17, 3, 1, G[0]);
    pb.rect(tx + 7, tb - 12, 6, 12, G[0]); pb.rect(tx + 8, tb - 13, 4, 1, G[0]);
    pb.line(tx + 15, tt + 28, tx + 13, tt + 40, G[0]);
    for (const [x, y] of [[tx - 4, tb - 1], [tx - 8, tb + 1], [tx + tw + 3, tb], [tx + tw + 8, tb + 1]]) { pb.rect(x, y - 1, 3, 2, G[3]); pb.px(x, y - 1, G[4]); }
    // a crow on the broken top
    pb.rect(tx + 5, tt - 4, 3, 2, G[0]); pb.px(tx + 8, tt - 4, G[0]); pb.px(tx + 4, tt - 3, G[0]); pb.px(tx + 6, tt - 5, G[0]);
    // tumbled block
    pb.rect(158, gy(160) - 4, 6, 4, G[3]); pb.rect(158, gy(160) - 4, 6, 1, G[4]);
    // ---------- wanderer (22 px) + fox: drawn small, outlined in the darkest colour ----------
    const act = new PB(w, h);
    const x0 = 102, y0 = gy(102);
    act.rect(x0 - 6, y0 - 1, 3, 1, G[2]); act.rect(x0 + 2, y0 - 1, 4, 1, G[3]);
    act.line(x0 - 2, y0 - 7, x0 - 5, y0 - 2, G[3]); act.line(x0 - 1, y0 - 7, x0 - 4, y0 - 2, G[3]);
    act.line(x0, y0 - 7, x0 + 3, y0 - 2, G[4]); act.line(x0 + 1, y0 - 7, x0 + 4, y0 - 2, G[4]);
    act.poly([[x0 - 3, y0 - 16], [x0 + 3, y0 - 16], [x0 + 4.5, y0 - 5], [x0 - 4, y0 - 5], [x0 - 8, y0 - 6]], G[5]);
    act.poly([[x0 - 3, y0 - 16], [x0 - 1, y0 - 16], [x0 - 3, y0 - 5], [x0 - 8, y0 - 6]], G[4]);
    act.disc(x0 + 0.5, y0 - 18.5, 3.6, G[5]);
    act.poly([[x0 - 2, y0 - 22], [x0 - 7.5, y0 - 24.5], [x0 - 3, y0 - 18.5]], G[5]); act.px(x0 - 4, y0 - 22, G[6]); act.px(x0 - 3, y0 - 22, G[6]);
    act.rect(x0 + 2, y0 - 20, 2, 3, G[7]); act.px(x0 + 3, y0 - 19, G[1]);
    act.line(x0 + 2, y0 - 14, x0 + 5, y0 - 11, G[6]); act.line(x0 + 2, y0 - 13, x0 + 5, y0 - 10, G[5]);
    act.px(x0 + 6, y0 - 10, G[7]);
    act.px(x0 + 6, y0 - 9, G[5]); act.rect(x0 + 5, y0 - 8, 3, 1, G[5]); act.rect(x0 + 5, y0 - 7, 3, 3, G[8]); act.rect(x0 + 5, y0 - 4, 3, 1, G[5]);
    // fox: low, wary, ears up, tail down
    const fx = 128, fy = gy(128);
    act.poly([[fx - 5, fy - 5], [fx - 12, fy - 3], [fx - 13, fy - 1], [fx - 6, fy - 3]], G[4]);
    act.rect(fx - 13, fy - 2, 2, 1, G[6]);
    act.ell(fx - 1, fy - 4, 4.5, 2, G[5]); act.rect(fx - 5, fy - 2, 1, 2, G[4]); act.rect(fx - 2, fy - 2, 1, 2, G[4]); act.rect(fx + 1, fy - 2, 1, 2, G[4]); act.rect(fx + 3, fy - 2, 1, 2, G[4]);
    act.disc(fx + 4.5, fy - 6, 2.2, G[5]); act.rect(fx + 6, fy - 6, 2, 1, G[6]); act.px(fx + 3, fy - 9, G[5]); act.px(fx + 5, fy - 9, G[5]);
    act.px(fx + 5, fy - 6, G[8]); // eye catches the lantern
    // ---------- darkness: lower every pixel down the ramp by distance from the lights ----------
    const lx = x0 + 6.5, ly = y0 - 5.5;
    const lights = [[lx, ly, 54], [mx, my, 40]];
    const idx = new Map(G.map((c, i) => [c32(c), i]));
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const v = pb.d[y * w + x]; const i0 = idx.get(v); if (i0 === undefined) continue;
      let light = 0; for (const [Lx, Ly, Lr] of lights) { const bg = Lr > 50 && y < gy(x) - 1; light = Math.max(light, (bg ? 0.75 : 1) - Math.hypot(x - Lx, (y - Ly) * 1.2) / (bg ? 30 : Lr)); } // lantern light falls on the ground, little on the far hills (hero stands out)
      light = Math.max(light, 0.42 * Math.exp(-(((y - 94) / 20) ** 2)), 0.5 * (1 - Math.hypot(x - tx - 10, y - tt - 6) / 44)); // faint glow of fog on the horizon
      const dark = 3.3 * (1 - Math.max(0, light)) ** 1.15 - 1.6 * Math.max(0, light - 0.55) / 0.45;
      const th = (BAYER[y & 3][x & 3] + 0.5) / 16; const st = Math.floor(dark) + (((dark % 1) + 1) % 1 > th ? 1 : 0);
      pb.d[y * w + x] = c32(G[Math.max(0, Math.min(7, i0 - st))]);
    }
    // lantern halo: two dithered rings, then the flame
    for (let y = ly - 14; y <= ly + 14; y++) for (let x = lx - 14; x <= lx + 14; x++) {
      const d = Math.hypot(x + 0.5 - lx, y + 0.5 - ly), th = (BAYER[y & 3][x & 3] + 0.5) / 16; const v = idx.get(pb.get(x, y)); if (v === undefined) continue;
      if (d < 4) pb.px(x, y, G[Math.min(8, v + 2)]); else if (d < 8 && th < 0.55) pb.px(x, y, G[Math.min(8, v + 2)]); else if (d < 14 && th < 0.3) pb.px(x, y, G[Math.min(8, v + 1)]);
    }
    // shadows: contact pools under the feet, and long shadows thrown AWAY from the lantern (behind the wanderer, ahead of the fox)
    const shadeG = (cx, cy, rx, ry, dens) => { for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
      if (x < 0 || y < 0 || x >= w || y >= h || y < gy(x)) continue; const v = idx.get(pb.get(x, y)); if (v === undefined) continue;
      const d = Math.hypot((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry); if (d > 1) continue;
      const lv = (1 - d) * dens, th = (BAYER[y & 3][x & 3] + 0.5) / 16, k = Math.floor(lv) + ((lv % 1) > th ? 1 : 0); pb.px(x, y, G[Math.max(0, v - k)]); } };
    shadeG(x0 - 14, y0 + 1, 18, 2.2, 2.6); shadeG(x0, y0 + 1, 7, 2, 3);
    shadeG(fx + 10, fy + 1, 12, 1.8, 2.2); shadeG(fx, fy + 1, 6, 1.5, 3);
    // actors on top, lit by their own lantern (far side one step darker, no dither)
    const actO = act.outline(G[0]); const idxA = new Map(G.map((c, i) => [c32(c), i]));
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const v = actO.d[y * w + x]; if (!v) continue; let i = idxA.get(v); const d = Math.hypot(x - lx, y - ly);
      if (act.get(x, y)) { const towardL = x < lx ? !act.get(x + 1, y) : !act.get(x - 1, y); const back = !act.get(x - 1, y) || !act.get(x, y - 1);
        if (towardL && d < 12 && i >= 3) i = Math.min(8, i + 2); else if (back && i >= 3) i = Math.min(7, i + 1); else if (d > 16) i = Math.max(0, i - 1); }
      pb.d[y * w + x] = c32(G[Math.max(0, i)]); }
    // fireflies: few, pale, slow — they could be anything
    for (const [x, y] of [[70, 92], [86, 80], [140, 86], [156, 98], [60, 104], [176, 74], [230, 92]]) { pb.px(x, y, G[7]); pb.px(x + 1, y, G[5]); }
    // dark foreground: dead grass tufts and a thorn branch in the bottom-right corner (frames the scene)
    for (let i = 0; i < 26; i++) { const bx = 196 + i * 2.4 + (r() * 2 | 0), hh = 6 + (r() * 16 | 0), lean = (i - 13) * 0.4 + (r() - 0.5) * 3; pb.poly([[bx - 1.2, h], [bx + lean, h - hh], [bx + 1.2, h]], G[0]); }
    pb.ell(236, h + 4, 30, 12, G[0]);
    { let x = 256, y = 104; for (let t = 0; t < 46; t++) { x -= 1; y += (t % 3 === 0 ? 1 : 0) - (t > 30 && t % 4 === 0 ? 1 : 0); pb.px(x, y, G[0]); pb.px(x, y + 1, G[0]); if (t % 7 === 3) { pb.line(x, y, x - 2, y - 3, G[0]); pb.line(x, y + 1, x - 1, y + 4, G[0]); } } }
    // vignette (dither to black at the edges)
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const dx = (x - w * 0.45) / (w / 2), dy = (y - h * 0.55) / (h / 2); const v = Math.max(0, Math.hypot(dx * 0.85, dy) - 0.7) * 2.0;
      if ((BAYER[y & 3][x & 3] + 0.5) / 16 < v) pb.px(x, y, G[0]);
    }
    // grain: a few pixels one step lighter
    for (let i = 0; i < 110; i++) { const x = r() * w | 0, y = r() * h | 0; const v = idx.get(pb.get(x, y)); if (v !== undefined && v < 5) pb.px(x, y, G[v + 1]); }
    // the moon: a thin, sick crescent with a cloud band across it, and a faint ring of light
    for (let y = my - 16; y <= my + 16; y++) for (let x = mx - 16; x <= mx + 16; x++) { const d = Math.hypot(x + 0.5 - mx, y + 0.5 - my); const v = idx.get(pb.get(x, y)); if (v !== undefined && d < 15 && d > 9 && (BAYER[y & 3][x & 3] + 0.5) / 16 < 0.5 * (15 - d) / 6) pb.px(x, y, G[Math.min(5, v + 1)]); }
    { const moon = new PB(w, h); moon.disc(mx, my, 8.5, G[7]); moon.disc(mx - 0.8, my - 0.6, 7.6, G[8]);
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (Math.hypot(x + 0.5 - mx - 3.6, y + 0.5 - my + 2.2) < 7.6) moon.d[y * w + x] = 0;
      pb.draw(moon); }
    for (let x = mx - 13; x < mx + 22; x++) { pb.px(x, my + 3, G[3]); if (x > mx - 6 && x < mx + 14) pb.px(x, my + 4, G[2]); }
    for (let x = mx - 2; x < mx + 26; x++) if (x % 5) pb.px(x, my - 4, G[3]);
    // dark foreground: a dead tree at the right edge, partly out of frame, black against the fog band and sky, moon rim on its left
    { const fg = new PB(w, h);
      fg.poly([[247, h], [244, 110], [246, 80], [243, 56], [246, 36], [252, 20], [256, 14], [256, h]], G[0]);
      const br = (x, y, pts) => { let px = x, py = y; for (const [dx, dy, t] of pts) { const nx = px + dx, ny = py + dy; for (let k = 0; k <= 1; k++) fg.line(px, py + k * (t > 1 ? 1 : 0), nx, ny + k * (t > 1 ? 1 : 0), G[0]); px = nx; py = ny; } };
      br(245, 62, [[-8, -6, 2], [-6, -2, 2], [-5, -5, 1], [-3, -1, 1]]); br(237, 56, [[-2, 5, 1], [-3, 2, 1]]);
      br(246, 40, [[-6, -8, 2], [-4, -6, 1], [-4, -1, 1]]); br(240, 32, [[-6, 2, 1], [-3, 4, 1]]);
      br(245, 96, [[-7, -3, 2], [-5, 1, 1]]); br(250, 24, [[-2, -8, 1], [-3, -4, 1]]);
      fg.ell(238, h + 2, 22, 8, G[0]);
      for (let i = 0; i < 14; i++) { const bx = 218 + i * 2.6 + (r() * 2 | 0), hh = 5 + (r() * 10 | 0); fg.poly([[bx - 1.2, h], [bx + (r() - 0.5) * 4, h - hh], [bx + 1.2, h]], G[0]); }
      const o = new PB(w, h); o.d.set(fg.d);
      for (let yy = 1; yy < h; yy++) for (let xx = 1; xx < w; xx++) if (fg.get(xx, yy) && !fg.get(xx - 1, yy) && yy < 120 && ((xx + yy) & 1 || yy < 70)) o.px(xx, yy, G[2]);
      pb.draw(o); }
    // the one red accent: something watching from the tower window
    pb.px(tx + 9, tt + 21, RED); pb.px(tx + 11, tt + 21, RED);
    // ---------- label card ----------
    const label = '03 · low-res pixel horror';
    const cw = ptextW(label) + 8, cx0 = 3, cy0 = 118;
    pb.rect(cx0, cy0, cw, 23, G[0]); pb.rect(cx0 + 1, cy0 + 1, cw - 2, 21, G[1]);
    ptext(pb, label, cx0 + 4, cy0 + 3, G[7]);
    [G[1], G[3], G[5], G[7], G[8], RED].forEach((c, i) => { pb.rect(cx0 + 4 + i * 10, cy0 + 11, 9, 8, G[0]); pb.rect(cx0 + 5 + i * 10, cy0 + 12, 7, 6, c); });
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
