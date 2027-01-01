// 19 Stealth — 32-bit pixel art at night: 480x270 x4, long hue-shifted ramps (night blue -> warm lamp light), light done by
// shifting each colour up its own ramp, dithered vision cones blocked by cover, selective outlines, moon rim light from the top-right.
GENRES['19'] = {
  draw(ctx) {
    const w = 480, h = 270, r = RNG(1919);
    const R = {
      floor: ['#0e101c', '#161a2a', '#1f2540', '#2a3250', '#44465c', '#726660', '#a28a6e', '#ccb07c'],
      wall: ['#121220', '#1c1c2e', '#282842', '#363656', '#544c66', '#866e66', '#b49478'],
      roof: ['#0c0e1c', '#141830', '#1e243c', '#2a324e', '#44506a'],
      hedge: ['#08161a', '#0e2420', '#163428', '#224630', '#3a663c', '#648848'],
      wood: ['#18101a', '#281a22', '#3a2828', '#563a30', '#82603e', '#ac8852'],
      gtun: ['#24142a', '#421e30', '#6e2e36', '#9c4a3c'], metal: ['#262a3c', '#444a64', '#727e9c', '#b2bed6'],
      skin: ['#6a3e36', '#b0785a'],
      cloak: ['#0a0816', '#141028', '#201a3c', '#2e2652'], teal: ['#164454', '#26788a', '#4ab8c0'], moon: ['#7ea4dc', '#c4dcff'],
      lamp: ['#e0a040', '#ffe08a', '#fff8e0'], cone: ['#c8a850', '#f4dc80'],
      water: ['#0e1a30', '#16284a', '#24406a'],
      ui: ['#06060c', '#12121e', '#262638', '#4e4e70', '#a4a4c4', '#f0f0ff'], ok: ['#1e6a3a', '#3ac06a'], sus: ['#a07010', '#f0c030'], bad: ['#801a22', '#e0383a'],
    };
    const PAL = Object.values(R).flat();
    const RL = new Map(); for (const k in R) R[k].forEach((c, i) => { if (!RL.has(c32(c))) RL.set(c32(c), [R[k], i]); });
    const shift = (v, d) => { const e = RL.get(v); if (!e) return v; const [ramp, i] = e; return c32(ramp[Math.max(0, Math.min(ramp.length - 1, i + d))]); };
    const pb = new PB(w, h), occ = new PB(w, h); // occ = things that block sight
    const block = (x, y, ww, hh) => occ.rect(x, y, ww, hh, '#ffffff');

    // ---------- floor: flagstones ----------
    pb.fill(R.floor[2]);
    for (let y = 0; y < h; y += 12) for (let x = ((y / 12) % 2) * 8; x < w; x += 16) {
      pb.rect(x, y, 16, 1, R.floor[1]); pb.rect(x, y, 1, 12, R.floor[1]);
      if (r() < 0.35) pb.rect(x + 2, y + 2, 12, 8, R.floor[3]); if (r() < 0.15) pb.rect(x + 3 + (r() * 8 | 0), y + 4 + (r() * 5 | 0), 3, 1, R.floor[1]);
    }
    // moss in the grout, cracked stones, a few fallen leaves
    for (let i = 0; i < 120; i++) pb.px(r() * w, r() * h, R.hedge[2]);
    for (let i = 0; i < 40; i++) { let x = r() * w, y = 70 + r() * 186; for (let k = 0; k < 6; k++) { const nx = x + (r() - 0.3) * 4, ny = y + (r() - 0.5) * 3; pb.line(x, y, nx, ny, R.floor[1]); x = nx; y = ny; } }
    for (let i = 0; i < 26; i++) { const x = r() * 370, y = 72 + r() * 180, c = r() < 0.5 ? R.wood[3] : R.hedge[3]; pb.px(x, y, c); pb.px(x + 1, y, c); pb.px(x + 1, y - 1, c); }

    // ---------- manor (top): slate roof + front wall with windows and a door ----------
    pb.rect(0, 0, 310, 40, R.roof[2]);
    for (let y = 2; y < 40; y += 5) for (let x = (y % 10 ? 0 : 6); x < 310; x += 12) { pb.rect(x, y, 11, 4, R.roof[3]); pb.rect(x, y + 3, 11, 1, R.roof[1]); }
    pb.rect(0, 38, 310, 2, R.roof[4]);
    pb.rect(0, 40, 310, 26, R.wall[2]); block(0, 0, 310, 66);
    for (let y = 44; y < 66; y += 6) for (let x = (y % 12 ? 0 : 7); x < 310; x += 14) pb.rect(x, y, 1, 5, R.wall[1]);
    for (let y = 46; y < 66; y += 6) pb.rect(0, y, 310, 1, R.wall[1]);
    pb.rect(0, 64, 310, 2, R.wall[0]);
    const windows = [[44, 1], [110, 1], [246, 0]];
    for (const [x, lit] of windows) { pb.rect(x - 1, 45, 22, 14, R.wall[0]); pb.rect(x, 46, 20, 12, lit ? R.lamp[1] : R.roof[1]); pb.rect(x + 9, 46, 2, 12, R.wall[0]); pb.rect(x, 51, 20, 1, R.wall[0]); if (lit) { pb.rect(x + 1, 47, 4, 2, R.lamp[2]); } }
    pb.rect(170, 44, 26, 22, R.wood[1]); pb.rect(172, 46, 22, 20, R.wood[2]); pb.rect(182, 46, 2, 20, R.wood[1]); pb.px(186, 56, R.lamp[1]);
    pb.rect(166, 66, 34, 4, R.wall[3]);
    // ---------- right: hedge garden + small pond ----------
    const hedge = (x, y, ww, hh) => { pb.rect(x, y, ww, hh, R.hedge[2]); for (let i = 0; i < ww * hh / 10; i++) pb.px(x + r() * ww, y + r() * hh, r() < 0.5 ? R.hedge[3] : R.hedge[1]); pb.rect(x, y + hh - 4, ww, 4, R.hedge[1]); pb.rect(x, y + hh, ww, 2, R.floor[0]); block(x, y, ww, hh); };
    hedge(372, 0, 108, 34); hedge(372, 34, 24, 90); hedge(440, 70, 40, 96); 
    pb.ell(412, 196, 34, 16, R.wall[3]); pb.ell(412, 196, 30, 13, R.water[1]); pb.ell(406, 193, 18, 7, R.water[2]); pb.rect(396, 192, 6, 1, R.moon[0]); pb.rect(414, 199, 4, 1, R.moon[0]); for (const [lx, ly] of [[426, 200], [398, 202], [430, 191]]) { pb.ell(lx, ly, 3, 2, R.hedge[3]); pb.px(lx + 1, ly - 1, R.hedge[4]); pb.px(lx, ly, R.water[1]); } block(378, 180, 68, 32);
    // ---------- bottom: low wall with ivy ----------
    pb.rect(0, 256, 480, 4, R.wall[3]); pb.rect(0, 260, 480, 10, R.wall[2]); for (let x = 0; x < 480; x += 10) pb.rect(x, 260, 1, 10, R.wall[1]);
    for (let i = 0; i < 70; i++) { const x = r() * 480; pb.rect(x, 256 + r() * 8, 2 + r() * 4, 2, R.hedge[3]); }
    block(0, 256, 480, 14);

    // ---------- props layer ----------
    const props = new PB(w, h);
    // crate stack (hero's cover) + barrel
    for (const [x, y] of [[196, 140], [212, 140], [196, 156], [212, 156], [204, 124]]) {
      props.rect(x, y, 16, 16, R.wood[3]); props.rect(x, y, 16, 3, R.wood[4]); props.rect(x + 1, y + 4, 14, 1, R.wood[2]); props.rect(x + 1, y + 9, 14, 1, R.wood[2]); props.line(x + 2, y + 14, x + 13, y + 4, R.wood[2]); props.rect(x, y + 15, 16, 1, R.wood[1]);
      for (const [cx, cy] of [[x, y], [x + 14, y], [x, y + 13], [x + 14, y + 13]]) { props.rect(cx, cy, 2, 2, R.metal[1]); props.px(cx, cy, R.metal[2]); }
    }
    block(196, 124, 32, 48);
    props.ell(240, 160, 8, 9, R.wood[3]); props.ell(240, 157, 7, 5, R.wood[4]); props.rect(232, 162, 17, 1, R.metal[1]); props.rect(233, 155, 15, 1, R.metal[1]); block(232, 151, 17, 18);
    // lamp post + bench + statue
    props.rect(329, 74, 3, 30, R.metal[1]); props.rect(325, 70, 11, 6, R.metal[1]); props.rect(327, 71, 7, 4, R.lamp[1]); props.rect(328, 72, 3, 1, R.lamp[2]); props.rect(326, 102, 9, 3, R.metal[0]);
    props.rect(282, 92, 30, 5, R.wood[4]); props.rect(282, 97, 30, 2, R.wood[2]); props.rect(284, 99, 2, 4, R.wood[1]); props.rect(308, 99, 2, 4, R.wood[1]);
    props.rect(90, 196, 14, 6, R.wall[3]); props.rect(90, 196, 14, 1, R.wall[4]); props.ell(97, 188, 5, 8, R.wall[4]); props.disc(97, 178, 4, R.wall[4]); props.line(102, 196, 102, 180, R.metal[1]); props.rect(100, 184, 5, 1, R.metal[1]); props.px(95, 177, R.wall[2]); props.px(98, 177, R.wall[2]); props.rect(91, 199, 4, 2, R.hedge[3]); props.px(96, 192, R.hedge[3]); props.px(99, 186, R.hedge[3]); block(90, 178, 14, 24);
    // ---------- shadows (from the moon, top-right -> bottom-left) ----------
    const shadeRect = (pts) => { const t = new PB(w, h); t.poly(pts, '#ffffff'); for (let i = 0; i < t.d.length; i++) if (t.d[i] && !props.d[i]) pb.d[i] = shift(pb.d[i], -1); };
    shadeRect([[196, 172], [228, 172], [228, 124], [204, 124], [176, 140], [168, 186], [196, 188]]);
    shadeRect([[0, 66], [310, 66], [296, 80], [0, 80]]);
    shadeRect([[232, 168], [248, 168], [236, 178], [224, 176]]);

    // ---------- light: shift colours up their ramps (dithered edge) ----------
    const light = (cx, cy, rx, ry, steps, sides) => {
      for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
        if (x < 0 || y < 0 || x >= w || y >= h) continue; const d = Math.hypot((x - cx) / rx, (y - cy) / ry); if (d > 1) continue;
        if (sides && !sides(x, y)) continue;
        const f = (1 - d) * steps, k = Math.floor(f) + ((f % 1) > (BAYER[y & 3][x & 3] + 0.5) / 16 ? 1 : 0); if (k <= 0) continue;
        const i = y * w + x; pb.d[i] = shift(pb.d[i], k); if (props.d[i]) props.d[i] = shift(props.d[i], Math.min(2, k));
      }
    };
    light(330, 100, 70, 52, 4);
    for (const [x, lit] of windows) if (lit) light(x + 10, 74, 22, 14, 2, (px, py) => py >= 66);
    light(166 + 17, 74, 18, 8, 1, (px, py) => py >= 66);
    pb.draw(props.outline(c => { const e = RL.get(c); return e ? e[0][0] : R.ui[0]; }));
    // ---------- guards ----------
    const G1 = { x: 300, y: 158 }, G2 = { x: 70, y: 112 };
    light(G1.x - 8, G1.y + 2, 16, 12, 1); light(G2.x - 8, G2.y + 2, 14, 10, 1);
    const actors = new PB(w, h);
    function guard(g, face) {
      pb.ell(g.x, g.y + 6, 7, 3, R.floor[0]);
      actors.ell(g.x, g.y, 6, 6, R.gtun[2]); actors.ell(g.x - 1, g.y - 1, 4, 4, R.gtun[3]);
      actors.rect(g.x - 6, g.y + 4, 12, 3, R.gtun[1]);
      actors.disc(g.x + face * 1, g.y - 7, 4.5, R.metal[2]); actors.rect(g.x - 4, g.y - 6, 9, 2, R.metal[1]); actors.px(g.x + face * 4, g.y - 6, R.skin[1]);
      actors.rect(g.x - 1, g.y - 13, 2, 3, R.gtun[3]); // plume
      actors.line(g.x + 6, g.y - 16, g.x + 5, g.y + 8, R.wood[3]); actors.rect(g.x + 5, g.y - 19, 3, 3, R.metal[3]); // spear
      actors.rect(g.x - 9, g.y - 1, 3, 4, R.lamp[1]); actors.px(g.x - 8, g.y, R.lamp[2]); // lantern
    }
    guard(G1, -1); guard(G2, -1);
    // ---------- hero: crouched in the crates' shadow ----------
    const H0 = { x: 182, y: 162 };
    pb.ell(H0.x - 1, H0.y + 6, 10, 2, R.floor[0]);
    actors.poly([[H0.x - 13, H0.y + 5], [H0.x - 4, H0.y - 5], [H0.x + 2, H0.y + 6]], R.cloak[1]); // cloak tail
    actors.ell(H0.x, H0.y, 8, 6, R.cloak[2]); actors.ell(H0.x + 1, H0.y - 2, 6, 3, R.cloak[3]);
    actors.disc(H0.x + 4, H0.y - 6, 5, R.cloak[2]); actors.disc(H0.x + 5, H0.y - 8, 2.5, R.cloak[3]);
    actors.rect(H0.x + 6, H0.y - 6, 3, 1, R.teal[2]); // eye slit
    actors.rect(H0.x - 1, H0.y - 4, 7, 2, R.teal[1]); actors.line(H0.x - 2, H0.y - 3, H0.x - 9, H0.y - 7, R.teal[1]); actors.line(H0.x - 9, H0.y - 7, H0.x - 13, H0.y - 5, R.teal[1]);
    actors.disc(H0.x + 7, H0.y + 2, 2, R.cloak[3]); actors.line(H0.x + 8, H0.y + 2, H0.x + 12, H0.y - 1, R.metal[3]); // hand + dagger
    { const isCloak = v => v === c32(R.cloak[2]) || v === c32(R.cloak[3]) || v === c32(R.cloak[1]);
      actors.rim(c => R.moon[0], 1, -1, isCloak); actors.rim(c => R.moon[1], 1, -1, v => v === c32(R.moon[0])); actors.rim(c => R.moon[0], 1, 0, isCloak); }
    // scarf tail streaming behind (the only colour on the hero)
    actors.line(H0.x - 13, H0.y - 5, H0.x - 17, H0.y - 2, R.teal[2]); actors.line(H0.x - 9, H0.y - 6, H0.x - 13, H0.y - 4, R.teal[2]);
    pb.draw(actors.outline(c => { const e = RL.get(c); return e ? e[0][0] : R.ui[0]; }));

    // ---------- vision cones (dithered, blocked by cover) ----------
    function cone(g, ang, half, len) {
      const a0 = ang * Math.PI / 180, hw = half * Math.PI / 180;
      for (let y = Math.max(0, g.y - len); y < Math.min(h, g.y + len); y++) for (let x = Math.max(0, g.x - len); x < Math.min(w, g.x + len); x++) {
        const dx = x + 0.5 - g.x, dy = y + 0.5 - g.y, d = Math.hypot(dx, dy); if (d > len || d < 7) continue;
        let da = Math.atan2(dy, dx) - a0; while (da > Math.PI) da -= Math.PI * 2; while (da < -Math.PI) da += Math.PI * 2; if (Math.abs(da) > hw) continue;
        let seen = true; for (let s = 6; s < d; s += 1) { if (occ.get(Math.floor(g.x + dx / d * s), Math.floor(g.y + dy / d * s))) { seen = false; break; } }
        if (!seen) continue;
        const i = y * w + x, edge = Math.abs(da) > hw - 0.03 || d > len - 1.5, th = (BAYER[y & 3][x & 3] + 0.5) / 16;
        if (edge) { if ((x + y) & 1) pb.d[i] = c32(R.cone[1]); continue; }
        pb.d[i] = shift(pb.d[i], 1);
        if (th < 0.3 * (1 - d / len) + 0.08) pb.d[i] = c32(R.cone[0]);
      }
    }
    cone(G1, 140, 30, 122); cone(G2, 92, 24, 72);
    // re-draw actors on top so the cone tints only the ground
    pb.draw(actors.outline(c => { const e = RL.get(c); return e ? e[0][0] : R.ui[0]; }));

    // ---------- patrol route (dotted, with waypoints) ----------
    const route = [[300, 158], [344, 138], [352, 206], [300, 240], [150, 242], [124, 206]];
    for (let i = 0; i < route.length - 1; i++) {
      const [x0, y0] = route[i], [x1, y1] = route[i + 1], n = Math.hypot(x1 - x0, y1 - y0);
      for (let s = 10; s < n; s += 4) { const x = x0 + (x1 - x0) * s / n, y = y0 + (y1 - y0) * s / n; pb.px(x, y, R.ui[4]); }
      if (i) { pb.px(x0, y0 - 1, R.ui[5]); pb.px(x0 - 1, y0, R.ui[5]); pb.px(x0 + 1, y0, R.ui[5]); pb.px(x0, y0 + 1, R.ui[5]); }
    }
    { const [x, y] = route[route.length - 1]; pb.line(x, y, x + 4, y - 1, R.ui[4]); pb.line(x, y, x + 2, y + 3, R.ui[4]); }
    // ---------- thrown stone: arc + noise ring where it landed ----------
    const T0 = [190, 154], T1 = [238, 226];
    for (let k = 1; k < 16; k++) { const t = k / 16, x = T0[0] + (T1[0] - T0[0]) * t, y = T0[1] + (T1[1] - T0[1]) * t - Math.sin(t * Math.PI) * 24; if (k % 2) pb.px(x, y, R.moon[1]); }
    for (const [rr, col] of [[6, R.moon[1]], [12, R.moon[0]], [18, R.moon[0]], [24, R.teal[1]]]) for (let a = 0; a < 360; a += 3) { if ((a / 3 | 0) % (rr > 12 ? 3 : 2) === 0) continue; pb.px(T1[0] + Math.cos(a * Math.PI / 180) * rr, T1[1] + Math.sin(a * Math.PI / 180) * rr * 0.6, col); }
    pb.rect(T1[0] - 1, T1[1] - 1, 3, 2, R.metal[3]);
    // ---------- guard 1 heard it: suspicion bubble ----------
    const bx = G1.x - 5, by = G1.y - 40;
    pb.rect(bx - 1, by - 2, 13, 15, R.ui[0]); pb.rect(bx, by - 1, 11, 13, R.ui[5]); pb.poly([[bx + 3, by + 13], [bx + 8, by + 13], [bx + 4, by + 17]], R.ui[0]);
    ptext(pb, '?', bx + 2, by + 1, R.sus[0], 2);
    pb.rect(G1.x - 8, G1.y - 20, 16, 3, R.ui[0]); pb.rect(G1.x - 7, G1.y - 19, 9, 1, R.sus[1]);

    // ---------- life: moths circling the lamp ----------
    for (const [dx, dy] of [[-8, -6], [6, -10], [10, -2], [-4, -13], [13, -9]]) { pb.px(330 + dx, 72 + dy, R.lamp[2]); pb.px(330 + dx + 1, 72 + dy, R.lamp[1]); }
    // ---------- foreground: an old tree leaning in from the left edge, its dappled moon shadow on the stones ----------
    { const cr = RNG(1990), sh2 = new PB(w, h);
      for (let i = 0; i < 40; i++) { const a = cr() * Math.PI * 2, d = Math.sqrt(cr()) * 46; sh2.disc(30 + Math.cos(a) * d * 1.2, 214 + Math.sin(a) * d * 0.7, 3 + cr() * 6, '#ffffff'); }
      for (let i = 0; i < sh2.d.length; i++) if (sh2.d[i] && !actors.d[i] && !props.d[i] && (i / w | 0) < 256) pb.d[i] = shift(pb.d[i], -1);
      const fg = new PB(w, h);
      for (let i = 0; i < 46; i++) { const a = cr() * Math.PI * 2, d = Math.sqrt(cr()) * 34; fg.disc(-8 + Math.cos(a) * d * 1.1, 150 + Math.sin(a) * d * 1.3, 4 + cr() * 7, R.hedge[0]); }
      fg.rect(-2, 186, 9, 70, R.wood[0]); fg.rect(5, 186, 2, 70, R.wood[1]);
      const lv = new PB(w, h); for (let i = 0; i < 300; i++) { const x = cr() * 50 | 0, y = 100 + cr() * 100 | 0; if (fg.get(x, y) && fg.get(x + 2, y - 2)) lv.px(x, y, R.hedge[1]); }
      fg.draw(lv); fg.rim(() => R.hedge[2], 1, -1);
      pb.draw(fg); }
    // ---------- HUD ----------
    const panel = (x, y, ww, hh) => { pb.rect(x, y, ww, hh, R.ui[0]); pb.rect(x + 1, y + 1, ww - 2, hh - 2, R.ui[1]); pb.rect(x + 1, y + 1, ww - 2, 1, R.ui[2]); };
    // detection meter
    panel(6, 6, 176, 34);
    pb.ell(18, 17, 8, 5, R.ui[5]); pb.disc(18, 17, 3.5, R.sus[1]); pb.disc(18, 17, 1.5, R.ui[0]); pb.rect(10, 11, 16, 1, R.ui[1]);
    const segs = [[R.ok, 'UNSEEN'], [R.sus, 'SUSPICIOUS'], [R.bad, 'ALERT']];
    segs.forEach(([col, lab], i) => {
      const x = 32 + i * 48; pb.rect(x, 12, 46, 8, R.ui[2]);
      if (i === 0) { pb.rect(x, 12, 46, 8, col[0]); pb.rect(x, 12, 46, 1, col[1]); }
      if (i === 1) { pb.rect(x, 12, 30, 8, col[1]); pb.rect(x, 18, 30, 2, col[0]); pb.rect(x + 30, 11, 1, 10, R.ui[5]); }
      ptext(pb, lab, x + (46 - ptextW(lab)) / 2, 26, i === 1 ? col[1] : R.ui[3]);
    });
    // objective
    panel(w - 106, 6, 100, 30);
    ptext(pb, 'STEAL THE LEDGER', w - 101, 11, R.ui[5]);
    pb.rect(w - 101, 22, 7, 8, R.lamp[0]); pb.rect(w - 100, 23, 5, 6, R.lamp[1]); ptext(pb, 'LOOT 3/5', w - 90, 24, R.lamp[1]);
    // stance + noise
    panel(6, 228, 92, 26);
    pb.disc(16, 236, 3, R.cloak[3]); pb.ell(16, 242, 5, 3, R.cloak[3]); ptext(pb, 'CROUCH', 26, 233, R.ui[5]);
    ptext(pb, 'NOISE', 26, 243, R.ui[3]);
    for (let i = 0; i < 5; i++) pb.rect(50 + i * 7, 247 - i * 2, 5, 3 + i * 2, i < 1 ? R.teal[2] : R.ui[2]);
    // tools
    panel(w - 98, 228, 92, 26);
    pb.disc(w - 88, 237, 3, R.metal[2]); pb.px(w - 89, 236, R.metal[3]); ptext(pb, 'STONE X2', w - 80, 235, R.ui[5]);
    pb.disc(w - 88, 247, 3, R.ui[3]); pb.disc(w - 86, 245, 2, R.ui[4]); ptext(pb, 'SMOKE X1', w - 80, 245, R.ui[4]);

    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
