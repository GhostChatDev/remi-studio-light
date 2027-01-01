// Style 01 — 16-bit pixel art. 320x180 base, x6 nearest neighbour, ~30 colours, ramps of 3-4,
// 1 px dark outline on everything you can touch (none on the background), light from the moon top-left.
// Shared scene for all style pictures: wanderer + lantern + fox on a dusk hill, ruined tower right, moon top-left.
GENRES['01'] = {
  draw(ctx) {
    const w = 320, h = 180, r = RNG(101);
    if (!F3['·']) F3['·'] = '000000010000000';
    // ---------- palette (every pixel is snapped to this) ----------
    const OL = '#141024';
    const C = {
      sky: ['#1a1636', '#2e2450', '#56346c', '#9a4a74', '#e88270'],
      moon: ['#fff2d0', '#d8c0a8'],
      hill: ['#6a4078', '#4a3264', '#33264e'],
      grass: ['#1e3a3e', '#2e5e48', '#4a8a4e', '#8cc060'], warm: '#d0c060',
      stone: ['#3a3450', '#5e5874', '#8e86a0'],
      cloak: ['#1e3a5a', '#2e6088', '#5a9ac0'],
      skin: '#f0b890', boot: '#4a2a2a',
      fox: ['#a8441e', '#e8762a', '#ffc070'],
      lamp: ['#a86a2a', '#ffe080'], fly: '#d8ff70',
    };
    const PAL = [OL, ...Object.values(C).flat()];
    // ---------- shared layout (normalised) ----------
    const GP = [[0, 0.84], [0.15, 0.80], [0.40, 0.755], [0.58, 0.745], [0.78, 0.725], [0.92, 0.75], [1.0, 0.78]];
    const gyN = u => { for (let i = 0; i < GP.length - 1; i++) { const [a, ya] = GP[i], [b, yb] = GP[i + 1]; if (u <= b) { const t = (u - a) / (b - a); return ya + (yb - ya) * (1 - Math.cos(t * Math.PI)) / 2; } } return GP[GP.length - 1][1]; };
    const gy = x => Math.round(gyN(x / w) * h);
    const pb = new PB(w, h);
    // ---------- sky ----------
    pb.vgrad(0, 0, w, 122, C.sky);
    // stars (upper sky only)
    for (let i = 0; i < 34; i++) { const x = r() * w | 0, y = r() * 60 | 0; pb.px(x, y, r() < 0.3 ? C.moon[0] : C.moon[1]); }
    for (const [x, y] of [[96, 14], [176, 22], [214, 9], [290, 30]]) { pb.px(x, y, C.moon[0]); pb.px(x - 1, y, C.moon[1]); pb.px(x + 1, y, C.moon[1]); pb.px(x, y - 1, C.moon[1]); pb.px(x, y + 1, C.moon[1]); }
    // moon (top-left), crescent shading on the lower right
    const mx = 45, my = 32;
    // moon halo: sky pixels step one shade lighter, dithered falloff (light falloff, the pixel way)
    { const SUP = new Map(C.sky.slice(0, -1).map((c, i) => [c32(c), c32(C.sky[i + 1])]));
      for (let y = my - 30; y <= my + 30; y++) for (let x = mx - 30; x <= mx + 30; x++) {
        if (x < 0 || y < 0) continue; const d = Math.hypot(x + 0.5 - mx, y + 0.5 - my) / 30; if (d > 1) continue;
        const th = (BAYER[y & 3][x & 3] + 0.5) / 16; if ((1 - d) * 1.15 > th) { const n = SUP.get(pb.get(x, y)); if (n) pb.d[y * w + x] = n; }
      } }
    pb.disc(mx, my, 11, C.moon[1]); pb.disc(mx - 1.5, my - 1.5, 9.5, C.moon[0]);
    pb.px(mx + 2, my + 3, C.moon[1]); pb.px(mx + 3, my + 3, C.moon[1]); pb.px(mx - 4, my + 1, C.moon[1]); pb.px(mx + 1, my - 5, C.moon[1]);
    // ---------- distant hills, three layers (lighter + bluer = further) ----------
    const layer = (base, a1, f1, p1, a2, f2, col) => { for (let x = 0; x < w; x++) { const u = x / w; const y = Math.round((base + a1 * Math.sin(u * f1 + p1) + a2 * Math.sin(u * f2)) * h); pb.rect(x, y, 1, h - y, col); } };
    layer(0.60, 0.035, 7, 1, 0.015, 19, C.hill[0]);
    layer(0.665, 0.035, 5, 2.5, 0.012, 23, C.hill[1]);
    // far tree line on the middle layer
    for (let i = 0; i < 26; i++) { const x = r() * w | 0; const y = Math.round((0.665 + 0.035 * Math.sin(x / w * 5 + 2.5) + 0.012 * Math.sin(x / w * 23)) * h); pb.poly([[x - 3, y + 1], [x, y - 6 - (r() * 4 | 0)], [x + 3, y + 1]], C.hill[1]); }
    layer(0.715, 0.03, 4, 0.5, 0.01, 17, C.hill[2]);
    // ---------- main hill (play layer) ----------
    const hill = new PB(w, h);
    for (let x = 0; x < w; x++) { const y = gy(x); hill.rect(x, y, 1, h - y, C.grass[1]); hill.rect(x, y, 1, 2, C.grass[2]); hill.px(x, y, C.grass[3]); }
    // grass texture: darker tufts lower down, light blades on the rim
    for (let i = 0; i < 260; i++) { const x = r() * w | 0, y0 = gy(x), y = y0 + 4 + (r() * (h - y0) | 0); hill.px(x, y, C.grass[0]); hill.px(x + 1, y - 1, C.grass[0]); }
    for (let x = 0; x < w; x += 2) { if (r() < 0.55) { const y = gy(x); hill.px(x, y - 1, C.grass[2]); if (r() < 0.3) hill.px(x, y - 2, C.grass[3]); } }
    // small flowers
    for (let i = 0; i < 14; i++) { const x = r() * w | 0, y = gy(x) + 3 + (r() * 12 | 0); hill.px(x, y, r() < 0.5 ? C.fox[2] : C.moon[0]); }
    // bushes and stones on the hill
    for (const [bx, s0] of [[34, 7], [44, 5], [292, 6], [304, 8]]) { const by = gy(bx) + 1; hill.ell(bx, by - s0 * 0.6, s0, s0 * 0.75, C.grass[1]); hill.ell(bx - s0 * 0.3, by - s0 * 0.85, s0 * 0.55, s0 * 0.4, C.grass[2]); hill.px(bx - s0 * 0.5, by - s0 * 1.1, C.grass[3]); }
    for (let i = 0; i < 10; i++) { const x = 20 + r() * 280 | 0, y = gy(x) + 8 + (r() * 30 | 0); if (x < 100 && y > 146) continue; hill.rect(x, y, 3, 2, C.stone[0]); hill.px(x, y, C.stone[1]); }
    // ---------- ruined tower (right third), lit from the top-left ----------
    const obj = new PB(w, h);
    const tx = 238, tw = 26, tb = gy(251) + 2, tt = 56;
    obj.rect(tx, tt + 10, tw, tb - tt - 10, C.stone[1]);
    // broken top: jagged crown
    const crown = [[tx, tt + 10], [tx, tt + 2], [tx + 4, tt + 2], [tx + 4, tt - 2], [tx + 8, tt - 2], [tx + 8, tt + 4], [tx + 12, tt + 8], [tx + 15, tt + 4], [tx + 18, tt + 12], [tx + 21, tt + 10], [tx + 23, tt + 16], [tx + tw, tt + 18], [tx + tw, tt + 24]];
    obj.poly([...crown, [tx + tw, tt + 30], [tx, tt + 30]], C.stone[1]);
    // light side (left) and shade side (right)
    for (let y = tt - 2; y < tb; y++) for (let x = tx; x < tx + tw; x++) { if (!obj.get(x, y)) continue; if (x < tx + 4) obj.px(x, y, C.stone[2]); else if (x > tx + tw - 7) obj.px(x, y, C.stone[0]); }
    // brick courses
    for (let y = tt + 6, k = 0; y < tb; y += 6, k++) for (let x = tx; x < tx + tw; x++) { if (!obj.get(x, y)) continue; obj.px(x, y, x > tx + tw - 7 ? OL : C.stone[0]); }
    for (let y = tt + 6, k = 0; y < tb; y += 6, k++) for (let x = tx + (k & 1 ? 3 : 7); x < tx + tw - 2; x += 9) for (let j = 1; j < 6; j++) if (obj.get(x, y + j)) obj.px(x, y + j, C.stone[0]);
    // missing stones and a crack
    obj.rect(tx + 14, tt + 30, 5, 4, C.stone[0]); obj.rect(tx + 3, tt + 52, 4, 3, C.stone[0]); obj.line(tx + 18, tt + 36, tx + 15, tt + 46, OL); obj.line(tx + 15, tt + 46, tx + 17, tt + 52, OL);
    // arched window (dark) and a low door
    obj.rect(tx + 9, tt + 20, 7, 10, OL); obj.rect(tx + 10, tt + 19, 5, 1, OL); obj.px(tx + 9, tt + 21, C.stone[0]);
    obj.rect(tx + 8, tb - 16, 9, 16, OL); obj.rect(tx + 9, tb - 17, 7, 1, OL);
    // ivy on the shade side
    for (let i = 0; i < 26; i++) { const y = tt + 20 + (r() * (tb - tt - 24) | 0), x = tx + tw - 2 - (r() * 7 | 0); obj.px(x, y, i % 3 ? C.grass[1] : C.grass[2]); }
    // moss on every top-facing ledge of the broken crown, chips knocked out of the lit edge
    { const top = []; for (let y = tt - 3; y < tt + 26; y++) for (let x = tx; x < tx + tw; x++) if (obj.get(x, y) && !obj.get(x, y - 1)) top.push([x, y]);
      for (const [x, y] of top) { obj.px(x, y, (x * 7 + y) % 3 ? C.grass[2] : C.grass[3]); if ((x * 5) % 4 === 0) obj.px(x, y + 1, C.grass[1]); } }
    for (const yy of [tt + 40, tt + 63, tt + 77]) { obj.d[yy * w + tx] = 0; obj.d[(yy + 1) * w + tx] = 0; obj.px(tx + 1, yy + 1, C.stone[0]); }
    // rubble at the foot
    for (const [x, y, s] of [[tx - 6, tb - 2, 3], [tx - 11, tb + 1, 2], [tx + tw + 4, tb - 1, 3], [tx + tw + 10, tb + 2, 2]]) { obj.ell(x, y, s + 1, s, C.stone[1]); obj.px(x - 1, y - s + 1, C.stone[2]); }
    // a tumbled block on the hill
    obj.rect(196, gy(198) - 5, 7, 5, C.stone[1]); obj.rect(196, gy(198) - 5, 7, 1, C.stone[2]); obj.rect(202, gy(198) - 5, 1, 5, C.stone[0]);
    // ---------- wanderer (30 px, facing right, mid-stride) ----------
    const act = new PB(w, h);
    const x0 = 128, y0 = gy(128);
    // legs + boots
    act.poly([[x0 - 3, y0 - 11], [x0 + 1, y0 - 11], [x0 - 4, y0 - 2], [x0 - 8, y0 - 2]], C.cloak[0]); act.rect(x0 - 9, y0 - 2, 5, 2, C.boot);
    act.poly([[x0 - 1, y0 - 11], [x0 + 3, y0 - 11], [x0 + 7, y0 - 2], [x0 + 3, y0 - 2]], C.cloak[0]); act.rect(x0 + 3, y0 - 2, 6, 2, C.boot); act.px(x0 + 3, y0 - 2, C.fox[0]);
    // cloak, hem flaring back
    act.poly([[x0 - 4, y0 - 24], [x0 + 4, y0 - 24], [x0 + 6, y0 - 9], [x0 + 2, y0 - 8], [x0 - 6, y0 - 8], [x0 - 11, y0 - 10]], C.cloak[1]);
    act.poly([[x0 - 4, y0 - 24], [x0 - 2, y0 - 24], [x0 - 4, y0 - 9], [x0 - 11, y0 - 10]], C.cloak[0]);
    act.line(x0 + 1, y0 - 21, x0 + 3, y0 - 10, C.cloak[0]);
    act.line(x0 - 3, y0 - 19, x0 - 6, y0 - 10, C.cloak[0]); act.px(x0 + 4, y0 - 12, C.cloak[0]);
    act.rect(x0 - 5, y0 - 15, 10, 1, C.boot); act.px(x0 + 2, y0 - 15, C.lamp[0]);
    // satchel on the back hip
    act.rect(x0 - 7, y0 - 15, 4, 4, C.boot); act.px(x0 - 7, y0 - 15, C.fox[0]);
    // hood with a pointed tip trailing back
    act.disc(x0 + 1, y0 - 27, 5.5, C.cloak[1]);
    act.poly([[x0 - 3, y0 - 29], [x0 - 11, y0 - 33], [x0 - 1, y0 - 32]], C.cloak[1]);
    for (const [dx, dy] of [[-8, -33], [-6, -33], [-4, -32], [-2, -32], [-1, -32], [0, -32], [1, -32], [-3, -31]]) act.px(x0 + dx, y0 + dy, C.cloak[2]); // moonlit top edge
    act.px(x0 - 3, y0 - 26, C.cloak[0]); act.px(x0 - 4, y0 - 25, C.cloak[0]);
    // face in the hood opening
    act.rect(x0 + 3, y0 - 29, 3, 4, C.skin); act.px(x0 + 5, y0 - 28, OL); act.px(x0 + 3, y0 - 29, C.cloak[0]); act.px(x0 + 6, y0 - 27, C.skin);
    // scarf (fox-orange) with a tail in the wind
    act.rect(x0 - 2, y0 - 23, 7, 2, C.fox[1]); act.rect(x0 - 2, y0 - 22, 7, 1, C.fox[0]);
    act.poly([[x0 - 2, y0 - 23], [x0 - 9, y0 - 22], [x0 - 7, y0 - 20], [x0 - 2, y0 - 21]], C.fox[1]); act.px(x0 - 8, y0 - 21, C.fox[0]);
    // arm reaching forward with the lantern
    act.rect(x0 + 3, y0 - 21, 3, 3, C.cloak[1]); act.rect(x0 + 5, y0 - 19, 3, 3, C.cloak[1]); act.rect(x0 + 6, y0 - 17, 3, 2, C.cloak[2]); act.rect(x0 + 9, y0 - 17, 2, 2, C.skin);
    // lantern
    act.px(x0 + 10, y0 - 15, C.lamp[0]);
    act.rect(x0 + 8, y0 - 14, 5, 1, C.lamp[0]); act.rect(x0 + 8, y0 - 13, 5, 4, C.lamp[1]); act.rect(x0 + 9, y0 - 12, 3, 2, C.moon[0]); act.rect(x0 + 8, y0 - 9, 5, 1, C.lamp[0]);
    act.px(x0 + 8, y0 - 13, C.lamp[0]); act.px(x0 + 12, y0 - 13, C.lamp[0]);
    // ---------- fox (just in front, trotting toward the tower) ----------
    const fx = 167, fy = gy(167);
    act.poly([[fx - 5, fy - 7], [fx - 11, fy - 11], [fx - 17, fy - 11], [fx - 14, fy - 8], [fx - 6, fy - 4]], C.fox[1]);
    act.poly([[fx - 11, fy - 11], [fx - 17, fy - 11], [fx - 14, fy - 8], [fx - 11, fy - 8]], C.fox[0]);
    act.rect(fx - 17, fy - 11, 3, 2, C.moon[0]); act.px(fx - 16, fy - 9, C.moon[0]);
    act.ell(fx - 1, fy - 6, 6, 3, C.fox[1]); act.rect(fx - 5, fy - 4, 8, 1, C.fox[0]); act.rect(fx - 4, fy - 9, 6, 1, C.fox[2]);
    for (const [lx, dl] of [[-5, 0], [-3, 1], [2, 1], [4, 0]]) { act.rect(fx + lx, fy - 3, 1, 3 - dl, C.fox[0]); act.px(fx + lx + (dl ? 1 : -1) * 0, fy - 1 + (dl ? -1 : 0) + 1, OL); }
    act.disc(fx + 6, fy - 10, 3.2, C.fox[1]);
    act.rect(fx + 7, fy - 9, 4, 2, C.moon[0]); act.px(fx + 11, fy - 9, OL);
    act.poly([[fx + 3, fy - 12], [fx + 4, fy - 16], [fx + 6, fy - 13]], C.fox[1]); act.poly([[fx + 6, fy - 13], [fx + 8, fy - 16], [fx + 9, fy - 12]], C.fox[1]);
    act.px(fx + 4, fy - 14, C.fox[0]); act.px(fx + 8, fy - 14, C.fox[0]);
    act.px(fx + 7, fy - 11, OL); act.rect(fx + 3, fy - 8, 3, 3, C.moon[0]);
    // ---------- compose: outlines on the play layer and actors, none on the sky ----------
    pb.draw(hill);
    // lantern light on the ground and far layers: step pixels up their ramp (warm), dithered
    const UP = new Map([[C.grass[0], C.grass[1]], [C.grass[1], C.grass[2]], [C.grass[2], C.grass[3]], [C.grass[3], C.warm]].map(([a, b]) => [c32(a), c32(b)]));
    const lx = x0 + 10, ly = y0 - 11;
    for (let y = ly - 34; y < ly + 34; y++) for (let x = lx - 44; x < lx + 44; x++) {
      if (x < 0 || y < 0 || x >= w || y >= h) continue;
      const d = Math.hypot((x - lx) / 44, (y - ly) / 30); if (d >= 1) continue;
      const lv = (1 - d) * 2.4, th = (BAYER[y & 3][x & 3] + 0.5) / 16; const k = Math.floor(lv) + ((lv % 1) > th ? 1 : 0);
      let v = pb.get(x, y); for (let i = 0; i < k; i++) { const n = UP.get(v); if (n) v = n; } pb.d[y * w + x] = v;
    }
    // halo around the flame (dithered rings, the pixel way)
    for (let y = ly - 9; y <= ly + 9; y++) for (let x = lx - 9; x <= lx + 9; x++) {
      const d = Math.hypot(x + 0.5 - lx, y + 0.5 - ly), th = (BAYER[y & 3][x & 3] + 0.5) / 16;
      if (d < 5.5 && th < 0.55) pb.px(x, y, C.lamp[1]); else if (d < 8 && th < 0.3) pb.px(x, y, C.warm); else if (d < 11 && th < 0.08) pb.px(x, y, C.warm);
    }
    // contact + cast shadows (moon top-left -> shadows fall to the right): grass steps down its ramp, dithered
    const DN = new Map([[C.grass[3], C.grass[2]], [C.grass[2], C.grass[1]], [C.grass[1], C.grass[0]], [C.warm, C.grass[2]], [C.lamp[1], C.grass[3]]].map(([a, b]) => [c32(a), c32(b)]));
    const shade = (cx, cy, rx, ry, dens = 1) => { for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
      if (x < 0 || y < 0 || x >= w || y >= h || y < gy(x)) continue; const d = Math.hypot((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry); if (d > 1) continue;
      const lv = (1 - d) * 2.6 * dens, th = (BAYER[y & 3][x & 3] + 0.5) / 16, k = Math.floor(lv) + ((lv % 1) > th ? 1 : 0);
      let v = pb.get(x, y); for (let i = 0; i < k; i++) { const n = DN.get(v); if (n) v = n; } pb.d[y * w + x] = v; } };
    shade(x0 + 1, y0 + 1, 12, 3.5, 1.8); shade(167, gy(167) + 1, 10, 3, 1.8);
    shade(251 + 4, tb + 1, 22, 6, 2.0); shade(251 + 30, tb + 2, 26, 4, 1.4);   // tower: contact + long cast shadow to the right
    shade(200, gy(198) + 1, 6, 1.6); shade(tx - 8, tb, 6, 1.5); shade(tx + tw + 8, tb + 1, 6, 1.5);
    pb.draw(obj.outline(OL));
    // warm rim on the lantern side of the actors (light comes from the lantern at their front)
    // cool moon rim on the top-left edges (separates the hero from the sky), before the outline
    { const RIM = new Map([[C.cloak[1], C.cloak[2]], [C.cloak[0], C.cloak[1]], [C.fox[1], C.fox[2]]].map(([a, b]) => [c32(a), b]));
      act.rim(v => RIM.get(c32(v)) || v, -1, -1, v => RIM.has(v) && true); }
    const actO = act.outline(OL);
    for (let y = ly - 16; y < ly + 14; y++) for (let x = lx - 14; x < lx + 22; x++) {
      const v = act.get(x, y); if (!v) continue; const fwd = act.get(x + 1, y);
      if (!fwd && Math.hypot(x - lx, y - ly) < 14) { const n = new Map([[c32(C.cloak[1]), C.cloak[2]], [c32(C.cloak[0]), C.cloak[1]], [c32(C.fox[1]), C.fox[2]], [c32(C.fox[0]), C.fox[1]], [c32(C.boot), C.fox[0]]]).get(v); if (n) actO.px(x, y, n); }
    }
    pb.draw(actO);
    // fireflies: fewer, gathered around the lantern and the path to the tower (calmer, leads the eye)
    for (const [x, y] of [[112, 100], [152, 92], [176, 106], [96, 118], [196, 96], [222, 112], [262, 98], [134, 84]]) {
      pb.px(x, y, C.fly); for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) pb.px(x + dx, y + dy, C.grass[3]);
    }
    for (const [x, y] of [[150, 128], [124, 134], [184, 140]]) pb.px(x, y, C.fly); // tiny ones low in the grass
    // dark foreground: low grass along the bottom, and a big dark fern clump in the bottom-right corner (out of frame)
    for (let x = 0; x < w; x += 3) { const hh = 3 + (r() * 6 | 0); pb.poly([[x, h], [x + 1 + (r() * 2 | 0), h - hh], [x + 3, h]], C.grass[0]); }
    const fg = new PB(w, h);
    fg.ell(314, 186, 30, 14, OL);
    // broad leaves fanning out from a root below the frame (a dark foreground plant, partly out of frame)
    for (const [ang, len, wd] of [[-2.55, 30, 4], [-2.25, 40, 5], [-1.95, 46, 5], [-1.7, 50, 6], [-1.45, 44, 5], [-1.2, 38, 5], [-0.95, 30, 4], [-2.8, 22, 3], [-1.58, 34, 4]]) {
      const bx = 304, by = h + 6, ex = bx + Math.cos(ang) * len, ey = by + Math.sin(ang) * len, cx = bx + Math.cos(ang + 0.25) * len * 0.55, cy = by + Math.sin(ang + 0.25) * len * 0.55;
      const nx = -Math.sin(ang) * wd, ny = Math.cos(ang) * wd;
      fg.poly([[bx - nx * 0.4, by - ny * 0.4], [cx - nx, cy - ny], [ex, ey], [cx + nx, cy + ny], [bx + nx * 0.4, by + ny * 0.4]], OL);
      fg.line(bx, by, cx, cy, C.grass[0]); fg.line(cx, cy, ex - Math.cos(ang) * 4, ey - Math.sin(ang) * 4, C.grass[0]);
    }
    // rim of moonlight on the tops facing the moon (top-left), drawn inside the shape
    const fgR = new PB(w, h); fgR.d.set(fg.d);
    for (let y = 1; y < h; y++) for (let x = 1; x < w; x++) if (fg.get(x, y) && !fg.get(x, y - 1) && !fg.get(x - 1, y - 1)) fgR.px(x, y, C.grass[0]);
    pb.draw(fgR);
    // ---------- label card (pixel font + 6 swatches from this palette) ----------
    const label = '01 · 16-bit pixel art';
    const lw = ptextW(label) + 10, cx0 = 5, cy0 = 150;
    pb.rect(cx0, cy0, lw, 26, OL); pb.rect(cx0 + 1, cy0 + 1, lw - 2, 24, C.sky[1]); pb.rect(cx0 + 1, cy0 + 1, lw - 2, 1, C.sky[2]);
    ptext(pb, label, cx0 + 5, cy0 + 4, C.moon[0]);
    const sw = [C.sky[3], C.hill[1], C.grass[2], C.cloak[1], C.fox[1], C.lamp[1]];
    sw.forEach((c, i) => { pb.rect(cx0 + 5 + i * 13, cy0 + 13, 11, 9, OL); pb.rect(cx0 + 6 + i * 13, cy0 + 14, 9, 7, c); });
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
