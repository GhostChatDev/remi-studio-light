// 15 Fighting game (2D, 1 vs 1) — 32-bit pixel art: 480x270 x4, hue-shifted ramps, per-part shading, selective outline,
// rim light from the low sun. Stage: an invented lantern pier at dusk. Moment: a kick lands, hit-stop (victim flashes, shakes).
GENRES['15'] = {
  draw(ctx) {
    const w = 480, h = 270, r = RNG(1515);
    const R = {
      sky: ['#24123a', '#3e1a4e', '#6a2456', '#a8384e', '#e0604a', '#f8964a', '#ffc878'],
      sun: ['#ffe6a8', '#fff6d8'],
      sea: ['#1e1838', '#2e2450', '#46306a', '#7a4a7a'],
      far: ['#2c1a44', '#3e2454', '#56305e'],
      wood: ['#2a1418', '#4a2420', '#6e3a28', '#965432', '#bc7440', '#e09c5a'],
      crowd: ['#1a1028', '#2a1a3a', '#3e2648', '#5a3456'],
      lant: ['#8a1a24', '#d0302e', '#ff6a3a', '#ffb050', '#fff0a0'],
      cloth: ['#2a1a5a', '#3e2a8a', '#6a4ac0'],
      skin: ['#5a2c26', '#9a5440', '#d08a62', '#f4bc8c'],
      skin2: ['#3a1e1c', '#6a3a2c', '#9a5a3c', '#c4825a'],
      gi: ['#0e2a34', '#16485a', '#1e6e7e', '#3aa0a8', '#8ad8d0'],
      sash: ['#8a2a14', '#d05a1a', '#ff9a2a', '#ffd06a'],
      hair: ['#10102a', '#1e1e48', '#34347a'],
      beard: ['#140a10', '#24141a', '#3e2426', '#5e3a32'],
      red: ['#3a0e1a', '#6a1424', '#a0202e', '#d83a3a', '#ff7a5a'],
      metal: ['#2a2e3e', '#4a5266', '#7a849a', '#b8c2d4', '#f0f6ff'],
      ui: ['#0a0812', '#1a1626', '#2e2a40', '#4a4560', '#8a84a8', '#f4f0ff'],
      hp: ['#a04a10', '#f0a020', '#ffe050', '#fff8b0'],
      dmg: ['#c02030', '#ff5050'],
      meter: ['#1a3a8a', '#2a6ae0', '#5ac0ff', '#c0f0ff'],
      spark: ['#ff8a20', '#ffd040', '#fff8c0', '#ffffff'],
    };
    const PAL = Object.values(R).flat();
    // ramp lookup: colour -> [ramp, index]  (shading never leaves the ramp)
    const RL = new Map(); for (const k in R) R[k].forEach((c, i) => { if (!RL.has(c32(c))) RL.set(c32(c), [R[k], i]); });
    const sh = (hex, d) => { const e = RL.get(c32(hex)); if (!e) return hex; const [ramp, i] = e; return ramp[Math.max(0, Math.min(ramp.length - 1, i + d))]; };
    const darkest = v => { const e = RL.get(v); return e ? e[0][0] : '#0a0812'; };
    // thick limb made of discs
    const seg = (b, x1, y1, x2, y2, r1, r2, col) => { const n = Math.ceil(Math.hypot(x2 - x1, y2 - y1) * 2); for (let i = 0; i <= n; i++) { const t = i / Math.max(1, n); b.disc(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t, r1 + (r2 - r1) * t, col); } };
    // one body part on its own layer: flat colour, then a 2 px shadow band (bottom-right) and a 1 px light edge (top-left)
    const part = (layer, fn, light = 1) => { const t = new PB(w, h); fn(t); t.rim(c => sh(c, -1), 2, 2); t.rim(c => sh(c, -1), 1, 1); if (light) t.rim(c => sh(c, light), -1, -1); layer.draw(t); };
    const pb = new PB(w, h);

    // ---------- sky, sun, sea ----------
    pb.vgrad(0, 0, w, 156, R.sky);
    for (let i = 0; i < 30; i++) pb.px(r() * w, r() * 50, R.sky[3]);
    // long thin clouds
    for (const [x, y, l] of [[40, 70, 120], [300, 58, 150], [160, 96, 90], [360, 104, 80]]) { pb.rect(x, y, l, 2, R.sky[4]); pb.rect(x + 10, y - 1, l - 30, 1, R.sky[5]); pb.rect(x + 6, y + 2, l - 12, 1, R.sky[3]); }
    pb.disc(392, 152, 28, R.sky[6]); pb.disc(392, 152, 23, R.sun[0]); pb.disc(392, 152, 16, R.sun[1]);
    // far islands
    pb.poly([[0, 156], [0, 128], [30, 120], [64, 132], [96, 126], [140, 156]], R.far[1]);
    pb.poly([[0, 156], [0, 138], [40, 134], [80, 156]], R.far[0]);
    pb.poly([[420, 156], [440, 134], [462, 124], [480, 128], [480, 156]], R.far[1]); pb.poly([[150, 156], [196, 136], [232, 142], [270, 156]], R.far[0]);
    pb.poly([[464, 125], [466, 108], [468, 108], [470, 125]], R.far[0]); pb.rect(465, 105, 4, 3, R.lant[4]); pb.rect(464, 104, 6, 1, R.far[0]); // a lighthouse
    pb.rect(0, 156, w, 30, R.sea[1]);
    pb.dith(0, 156, w, 6, R.sea[2], R.sea[1], 0.5);
    for (let i = 0; i < 70; i++) { const y = 157 + (r() * 28 | 0), l = 3 + r() * 10 | 0; pb.rect(r() * w, y, l, 1, R.sea[2]); }
    // sun road on the water
    for (let y = 157; y < 186; y += 2) { const ww = 14 + (y - 157) * 1.2; for (let k = 0; k < 4; k++) pb.rect(392 - ww / 2 + r() * ww, y, 3 + r() * 6 | 0, 1, k % 2 ? R.sun[0] : R.sky[5]); }
    // two small boats with sails
    for (const [bx, by, s] of [[96, 166, 1], [320, 170, -1]]) { pb.poly([[bx - 10, by], [bx + 10, by], [bx + 7, by + 3], [bx - 7, by + 3]], R.far[0]); pb.rect(bx, by - 14, 1, 14, R.far[0]); pb.poly([[bx + s, by - 13], [bx + s * 9, by - 2], [bx + s, by - 2]], R.far[2]); }

    // ---------- back of the pier: crowd behind a rail ----------
    const crowd = new PB(w, h);
    for (let i = 0; i < 70; i++) {
      const x = 4 + i * 6.8 + r() * 3, y = 172 + r() * 6, c = R.crowd[(r() * 3) | 0];
      crowd.ell(x, y + 10, 5, 9, c); crowd.disc(x, y - 2, 3.5, c);
      if (r() < 0.4) { const d = r() < 0.5 ? -1 : 1; crowd.line(x + d * 3, y + 4, x + d * 6, y - 8, c); crowd.line(x + d * 4, y + 4, x + d * 7, y - 8, c); }
      if (r() < 0.12) crowd.rect(x - 4, y - 14, 9, 5, R.lant[(r() * 2 | 0) + 1]); // little banners
    }
    crowd.rim(c => R.crowd[3], -1, -1);
    pb.draw(crowd);
    // rail
    pb.rect(0, 186, w, 3, R.wood[3]); pb.rect(0, 186, w, 1, R.wood[5]); pb.rect(0, 189, w, 1, R.wood[1]);
    for (let x = 6; x < w; x += 24) { pb.rect(x, 186, 3, 14, R.wood[2]); pb.px(x, 186, R.wood[4]); }
    pb.rect(0, 194, w, 2, R.wood[2]);

    // ---------- floor: planks in perspective ----------
    pb.rect(0, 198, w, 72, R.wood[3]);
    for (let i = -30; i <= 30; i++) pb.line(240 + i * 14, 198, 240 + i * 40, 270, R.wood[2]);
    for (const y of [202, 207, 213, 220, 228, 238, 250, 264]) { pb.rect(0, y, w, 1, R.wood[2]); pb.rect(0, y + 1, w, 1, R.wood[4]); }
    for (let i = 0; i < 260; i++) { const x = r() * w | 0, y = 199 + (r() * 70 | 0); pb.px(x, y, r() < 0.5 ? R.wood[4] : R.wood[2]); }
    pb.rect(0, 198, w, 1, R.wood[5]);
    // warm sun glints on the floor centre
    pb.glowD(240, 206, 90, [R.wood[4], R.wood[5]], 0.45, v => v === c32(R.wood[3]));

    // ---------- lantern poles + string of lanterns ----------
    const poles = new PB(w, h);
    for (const px0 of [26, 448]) {
      poles.rect(px0, 30, 6, 170, R.wood[2]); poles.rect(px0 - 4, 30, 14, 4, R.wood[3]);
      // banner with an invented wave mark
      poles.rect(px0 + (px0 < 240 ? 6 : -18), 100, 18, 46, R.cloth[1]); poles.rect(px0 + (px0 < 240 ? 6 : -18), 100, 18, 2, R.cloth[2]);
      const bx = px0 + (px0 < 240 ? 15 : -9);
      poles.ring(bx, 118, 5, R.sash[2], 2); poles.rect(bx - 6, 126, 12, 2, R.sash[2]); poles.rect(bx - 4, 132, 8, 2, R.sash[2]);
      poles.poly([[bx - 9, 146], [bx, 140], [bx + 9, 146]], R.sky[1]);
    }
    poles.rim(c => sh(c, 1), -1, -1);
    pb.draw(poles.outline(c => darkest(c)));
    const lanterns = [];
    for (let i = 0; i <= 14; i++) { const t = i / 14, x = 32 + t * 416, y = 34 + Math.sin(t * Math.PI) * 30; lanterns.push([x, y]); }
    for (let i = 0; i < lanterns.length - 1; i++) pb.line(lanterns[i][0], lanterns[i][1], lanterns[i + 1][0], lanterns[i + 1][1], R.wood[0]);
    for (const [x, y] of lanterns.slice(1, -1)) pb.glowD(x, y + 6, 12, [R.sky[4], R.sky[5]], 0.5, v => R.sky.some(c => c32(c) === v));
    for (const [x, y] of lanterns.slice(1, -1)) { pb.rect(x, y, 1, 2, R.wood[0]); pb.ell(x + 0.5, y + 7, 4, 5, R.lant[1]); pb.ell(x - 0.5, y + 6, 2, 4, R.lant[2]); pb.px(x - 1, y + 5, R.lant[4]); pb.rect(x - 2, y + 2, 5, 1, R.wood[0]); pb.rect(x - 2, y + 12, 5, 1, R.wood[0]); }

    // ---------- fighters ----------
    pb.glowD(266, 152, 50, [R.spark[0], R.spark[1]], 0.3); // light of the hit on the stage behind
    // shadows on the planks
    pb.dith(150, 236, 70, 8, R.wood[3], R.wood[2], 0); pb.ell(184, 240, 26, 4, R.wood[2]); pb.ell(286, 240, 36, 4, R.wood[2]); pb.ell(184, 240, 18, 2.5, R.wood[1]); pb.ell(286, 240, 28, 2.5, R.wood[1]); pb.ell(178, 239, 6, 1.5, R.wood[0]); pb.ell(262, 239, 7, 1.5, R.wood[0]); pb.ell(312, 239, 7, 1.5, R.wood[0]);
    // kick smear: a roundhouse sweeps the foot around and over, so the crescent comes from above-behind and lands on the instep
    {
      const KX = 202, KY = 168;
      for (let a = -112; a <= -6; a += 0.4) {
        const f = (a + 112) / 106; // 0 at the tail, 1 at the foot
        const rx = 62, ry = 46, th = 1 + f * 7; // the crescent thickens toward the foot
        for (let k = 0; k < th; k += 0.5) {
          const x = KX + Math.cos(a * Math.PI / 180) * (rx - k), y = KY + Math.sin(a * Math.PI / 180) * (ry - k * 0.8);
          if (f < 0.35 && ((x | 0) + (y | 0)) & 1) continue; // the tail breaks up
          const col = k < 1.2 ? R.spark[3] : (k < th * 0.55 ? R.spark[2] : R.gi[4]);
          pb.px(x, y, col);
        }
      }
      // two thin speed lines inside the crescent
      for (const [rr, a0] of [[44, -92], [36, -70]]) for (let a = a0; a <= -14; a += 0.6) { const x = KX + Math.cos(a * Math.PI / 180) * rr, y = KY + Math.sin(a * Math.PI / 180) * rr * 0.74; if (a < a0 + 12 && ((x | 0) + (y | 0)) & 1) continue; pb.px(x, y, R.gi[4]); }
    }
    // P1 "TOVA": light, fast, teal gi, orange sash, facing right, mid roundhouse
    const F1 = new PB(w, h);
    part(F1, t => { seg(t, 176, 158, 165, 168, 3.5, 3, R.gi[3]); seg(t, 165, 168, 155, 165, 3, 2.5, R.skin[2]); t.disc(153, 165, 3, R.skin[2]); });
    part(F1, t => { seg(t, 180, 188, 176, 212, 6, 5, R.gi[2]); seg(t, 176, 212, 174, 232, 5, 4, R.gi[2]); });
    part(F1, t => { t.rect(171, 231, 7, 3, R.sash[2]); seg(t, 171, 237, 183, 238, 2.5, 2.5, R.skin[2]); });
    // sash tail flying back
    part(F1, t => { seg(t, 176, 184, 162, 190, 2, 1.5, R.sash[2]); seg(t, 162, 190, 150, 186, 1.5, 1, R.sash[2]); seg(t, 175, 186, 160, 196, 1.5, 1, R.sash[1]); });
    part(F1, t => { t.poly([[171, 151], [194, 151], [198, 168], [193, 187], [176, 187], [172, 168]], R.gi[3]); t.poly([[180, 151], [188, 151], [184, 162]], R.skin[2]); });
    part(F1, t => { t.rect(174, 181, 20, 5, R.sash[2]); });
    part(F1, t => { seg(t, 190, 186, 214, 172, 7, 6, R.gi[2]); seg(t, 214, 172, 247, 160, 5.5, 4, R.gi[2]); });
    part(F1, t => { t.rect(244, 157, 4, 7, R.sash[2]); seg(t, 248, 160, 262, 155, 3, 2.5, R.skin[2]); t.rect(259, 152, 3, 3, R.skin[2]); });
    // head: hair, ponytail, headband
    part(F1, t => { seg(t, 172, 134, 158, 129, 3.5, 3, R.hair[1]); seg(t, 158, 129, 146, 136, 3, 2, R.hair[1]); seg(t, 146, 136, 140, 146, 2, 1, R.hair[1]); });
    part(F1, t => { t.disc(181, 141, 9, R.skin[2]); });
    part(F1, t => { t.ell(178, 135, 9.5, 5.5, R.hair[1]); t.poly([[171, 134], [178, 136], [176, 150], [171, 148]], R.hair[1]); t.rect(183, 131, 6, 4, R.hair[1]); }, 2);
    part(F1, t => { t.rect(172, 135, 18, 2, R.sash[2]); seg(t, 171, 136, 160, 143, 1.2, 1, R.sash[2]); seg(t, 171, 137, 162, 147, 1, 1, R.sash[1]); });
    F1.rect(185, 140, 2, 2, R.ui[0]); F1.rect(184, 139, 4, 1, R.hair[0]); F1.rect(186, 146, 3, 1, R.skin[0]); F1.px(189, 143, R.skin[1]);
    // front arm in guard
    part(F1, t => { seg(t, 190, 158, 198, 170, 3.5, 3, R.gi[3]); seg(t, 198, 170, 201, 158, 3, 3, R.skin[2]); t.disc(201, 155, 3.5, R.skin[2]); t.rect(198, 159, 6, 2, R.sash[2]); });
    F1.rim(c => sh(c, 1), -1, -1, v => v !== c32(R.ui[0]));
    F1.rim(c => sh(c, 2), 1, 0, v => v !== c32(R.ui[0])); // warm low sun from the right
    pb.draw(F1.outline(c => darkest(c)));

    // P2 "OKRAN": heavy brawler, red trousers, iron gauntlets, facing left, knocked back (hit-stun)
    const F2 = new PB(w, h);
    part(F2, t => { seg(t, 300, 134, 318, 146, 6, 5, R.skin2[2]); seg(t, 318, 146, 329, 136, 5, 4.5, R.skin2[2]); });
    part(F2, t => { t.disc(332, 133, 6.5, R.metal[2]); t.rect(328, 124, 2, 3, R.metal[3]); t.rect(334, 124, 2, 3, R.metal[3]); });
    part(F2, t => { seg(t, 292, 184, 304, 210, 9, 8, R.red[3]); seg(t, 304, 210, 310, 232, 7.5, 6, R.red[3]); });
    part(F2, t => { seg(t, 303, 236, 319, 238, 3.5, 3, R.wood[2]); t.rect(304, 229, 12, 5, R.wood[2]); });
    part(F2, t => { seg(t, 277, 184, 267, 210, 9, 8, R.red[3]); seg(t, 267, 210, 262, 232, 7.5, 6, R.red[3]); });
    part(F2, t => { seg(t, 254, 237, 268, 238, 3.5, 3, R.wood[2]); t.rect(257, 229, 12, 5, R.wood[2]); });
    // torso leaning back, vest + wide iron belt
    part(F2, t => { t.poly([[261, 141], [298, 127], [309, 147], [303, 179], [273, 189], [264, 167]], R.skin2[2]); });
    part(F2, t => { t.poly([[288, 131], [298, 127], [309, 147], [304, 176], [294, 176], [296, 150]], R.red[1]); t.line(288, 131, 296, 150, R.sash[3]); t.line(296, 150, 294, 176, R.sash[3]); t.poly([[261, 141], [270, 138], [272, 158], [267, 170], [264, 167]], R.red[1]); t.line(270, 138, 272, 158, R.sash[3]); });
    part(F2, t => { t.poly([[266, 175], [303, 167], [305, 179], [270, 190]], R.wood[2]); t.rect(281, 173, 9, 9, R.sash[2]); t.rect(284, 176, 3, 3, R.wood[2]); });
    // chest marks
    F2.line(278, 150, 286, 160, R.skin2[1]); F2.line(280, 168, 290, 166, R.skin2[1]);
    // head snapped back: shaved, topknot, beard, eyes shut
    part(F2, t => { t.disc(299, 115, 11, R.skin2[2]); });
    part(F2, t => { t.disc(309, 104, 4.5, R.beard[1]); t.disc(312, 100, 3, R.beard[1]); t.rect(305, 106, 5, 2, R.sash[2]); }, 2);
    part(F2, t => { t.poly([[286, 117], [292, 119], [298, 120], [303, 127], [297, 134], [289, 133], [285, 127]], R.beard[1]); t.poly([[289, 116], [294, 117], [292, 119]], R.beard[1]); }, 2);
    // face: heavy brow, squeezed eye, ear, open grimace with teeth inside the beard
    F2.rect(287, 107, 8, 2, R.beard[0]); F2.line(289, 111, 294, 112, R.beard[0]); F2.px(293, 113, R.skin2[1]);
    F2.rect(286, 120, 5, 4, R.red[0]); F2.rect(287, 120, 3, 1, R.metal[4]); F2.px(285, 115, R.skin2[1]); F2.px(286, 114, R.skin2[1]);
    F2.ell(302, 114, 2, 3, R.skin2[1]); F2.px(302, 114, R.skin2[0]);
    part(F2, t => { t.ell(305, 132, 8, 6, R.metal[2]); t.rect(300, 128, 10, 1, R.metal[3]); });
    // front arm flung up and back
    part(F2, t => { seg(t, 268, 142, 257, 131, 6, 5, R.skin2[2]); seg(t, 257, 131, 252, 117, 5, 4.5, R.skin2[2]); });
    part(F2, t => { t.disc(251, 113, 6.5, R.metal[2]); t.rect(244, 108, 3, 2, R.metal[3]); t.rect(245, 115, 3, 2, R.metal[3]); });
    F2.rim(c => sh(c, 1), -1, -1, v => v !== c32(R.ui[0]) && v !== c32(R.red[0]));
    F2.rim(c => sh(c, 2), 1, 0, v => v !== c32(R.ui[0]) && v !== c32(R.red[0]));
    // hit-stop: one shaken after-image (checker) + the victim's white hit-flash outline
    { const gh = new PB(w, h); for (let i = 0; i < F2.d.length; i++) if (F2.d[i]) gh.d[i] = c32(R.sky[5]); pb.drawChecker(gh, 5, -1); }
    pb.draw(F2.outline(R.spark[2]));
    // dust where Okran's heels slide back
    for (const [x, y, rr] of [[318, 236, 3], [324, 233, 2.5], [329, 236, 2], [270, 237, 2], [274, 234, 1.5]]) { pb.disc(x, y, rr, R.wood[5]); pb.px(x - 1, y - 1, R.sun[1]); }
    // sweat drops
    for (const [x, y] of [[316, 108], [321, 104], [325, 112], [318, 118]]) { pb.rect(x, y, 2, 2, R.metal[4]); pb.px(x + 2, y - 1, R.metal[3]); }

    // ---------- hit spark at the instep ----------
    const SX = 266, SY = 152;
    const rr2 = RNG(77);
    for (let i = 0; i < 14; i++) {
      const a = i / 14 * Math.PI * 2 + rr2() * 0.2, L = 26 + rr2() * 22, thick = i % 3 === 0;
      const x2 = SX + Math.cos(a) * L, y2 = SY + Math.sin(a) * L * 0.8;
      if (thick) seg(pb, SX + Math.cos(a) * 10, SY + Math.sin(a) * 8, x2, y2, 1.6, 0.6, R.spark[2]); else pb.line(SX + Math.cos(a) * 12, SY + Math.sin(a) * 9, x2, y2, R.spark[3]);
    }
    for (let a = 0; a < 360; a += 4) if ((a / 4) % 3 !== 0) { const x = SX + Math.cos(a * Math.PI / 180) * 34, y = SY + Math.sin(a * Math.PI / 180) * 27; pb.px(x, y, R.spark[1]); }
    pb.poly(star(SX, SY, 24, 9, 9, -0.3), R.spark[0]);
    pb.poly(star(SX, SY, 18, 7, 9, -0.3), R.spark[1]);
    pb.poly(star(SX, SY, 12, 5, 7, 0.2), R.spark[2]);
    pb.disc(SX, SY, 5, R.spark[3]);
    for (let i = 0; i < 12; i++) { const a = rr2() * Math.PI * 2, d = 20 + rr2() * 26; pb.rect(SX + Math.cos(a) * d, SY + Math.sin(a) * d * 0.8, 2, 2, i % 2 ? R.spark[2] : R.spark[1]); }

    // ---------- foreground: plank edge in shadow + a rope barrier, partly out of frame ----------
    { const fg = new PB(w, h);
      for (let y = 250; y < 270; y++) for (let x = 0; x < w; x++) { const t = (y - 250) / 20; if ((BAYER[y & 3][x & 3] + 0.5) / 16 < t * 0.9 && pb.get(x, y) !== c32(R.wood[0])) pb.px(x, y, sh(hex32(pb.get(x, y)), -1)); }
      for (const [px0, dir] of [[-6, 1], [470, -1]]) { fg.rect(px0, 226, 16, 44, R.wood[1]); fg.rect(px0, 226, 16, 3, R.wood[2]); fg.rect(px0 + (dir > 0 ? 12 : 0), 229, 4, 41, R.wood[0]); fg.rect(px0 - 1, 238, 18, 3, R.wood[0]); }
      for (let x = 10; x < 470; x++) { const t = (x - 10) / 460, y = 236 + Math.sin(t * Math.PI) * 28; fg.rect(x, y, 1, 3, R.wood[1]); if ((x & 3) === 0) fg.px(x, y, R.wood[2]); }
      pb.draw(fg.outline(R.wood[0])); }
    // ---------- HUD ----------
    const otext = (s, x, y, col, sc = 1, oc = R.ui[0]) => { for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1], [1, 1], [-1, 1], [1, -1], [-1, -1]]) ptext(pb, s, x + dx * Math.max(1, sc >> 1), y + dy * Math.max(1, sc >> 1), oc, sc); ptext(pb, s, x + Math.max(1, sc >> 1), y + Math.max(1, sc >> 1), oc, sc); return ptext(pb, s, x, y, col, sc); };
    // portraits
    function portrait(x, y, who) {
      pb.rect(x, y, 26, 26, R.ui[0]); pb.rect(x + 1, y + 1, 24, 24, who === 1 ? R.gi[1] : R.red[1]); pb.rect(x + 1, y + 1, 24, 1, who === 1 ? R.gi[3] : R.red[3]);
      if (who === 1) { pb.disc(x + 13, y + 15, 8, R.skin[2]); pb.ell(x + 11, y + 10, 8, 5, R.hair[1]); pb.rect(x + 4, y + 10, 4, 12, R.hair[1]); pb.rect(x + 5, y + 10, 16, 2, R.sash[2]); pb.rect(x + 16, y + 14, 2, 2, R.ui[0]); pb.rect(x + 15, y + 20, 3, 1, R.skin[0]); pb.rect(x + 1, y + 23, 24, 2, R.gi[3]); }
      else { pb.disc(x + 12, y + 14, 9, R.skin2[2]); pb.disc(x + 18, y + 6, 3, R.beard[1]); pb.poly([[x + 4, y + 17], [x + 13, y + 19], [x + 15, y + 25], [x + 5, y + 25]], R.beard[1]); pb.rect(x + 5, y + 18, 6, 1, R.beard[3]); pb.rect(x + 6, y + 12, 3, 2, R.ui[0]); pb.rect(x + 5, y + 10, 5, 1, R.hair[1]); pb.rect(x + 1, y + 23, 24, 2, R.metal[2]); }
    }
    portrait(6, 5, 1); portrait(448, 5, 2);
    // health bars (full end at the portrait, damage eats in from the timer side)
    function bar(x, wd, frac, lag, right) {
      pb.rect(x - 1, 8, wd + 2, 12, R.ui[0]); pb.rect(x, 9, wd, 10, R.ui[2]); pb.dith(x, 9, wd, 10, R.ui[2], R.ui[1], 0.5);
      const fw = Math.round(wd * frac), lw = Math.round(wd * lag);
      const fx = right ? x + wd - fw : x, lx = right ? fx - lw : fx + fw;
      if (lw) { pb.rect(lx, 9, lw, 10, R.dmg[0]); pb.rect(lx, 9, lw, 1, R.dmg[1]); }
      pb.rect(fx, 9, fw, 10, R.hp[2]); pb.rect(fx, 9, fw, 1, R.hp[3]); pb.rect(fx, 15, fw, 3, R.hp[1]); pb.rect(fx, 18, fw, 1, R.hp[0]);
      for (let i = x + 8; i < x + wd; i += 9) pb.rect(i, 15, 1, 3, R.hp[0]);
    }
    bar(36, 180, 0.74, 0, false); bar(264, 180, 0.36, 0.22, true);
    // timer
    pb.rect(220, 3, 40, 30, R.ui[0]); pb.rect(221, 4, 38, 28, R.ui[1]); pb.rect(222, 5, 36, 26, R.ui[2]); pb.rect(222, 5, 36, 1, R.ui[3]);
    ptext(pb, '47', 230, 10, R.ui[0], 4); ptext(pb, '47', 229, 9, R.hp[2], 4);
    pb.rect(229, 13, 7, 1, R.hp[3]); pb.rect(245, 13, 7, 1, R.hp[3]);
    otext('ROUND 2', 240 - ptextW('ROUND 2') / 2, 37, R.ui[5]);
    // names + round wins
    otext('TOVA', 37, 24, R.ui[5]); otext('OKRAN', 443 - ptextW('OKRAN'), 24, R.ui[5]);
    for (const [x, won] of [[198, 1], [207, 0], [267, 0], [276, 0]]) { pb.rect(x, 23, 7, 7, R.ui[0]); pb.rect(x + 1, 24, 5, 5, won ? R.hp[2] : R.ui[3]); if (won) pb.px(x + 2, 25, R.hp[3]); }
    // combo counter (P1 side)
    otext('9', 12, 46, R.hp[2], 6); pb.rect(14, 46 + 12, 14, 2, R.hp[1]);
    otext('HITS', 36, 52, R.ui[5], 2);
    otext('COUNTER!', 37, 68, R.red[4]);
    otext('1 284 DMG', 12, 82, R.hp[3]);
    // super meters
    function meter(x, segs, lit, right, label) {
      pb.rect(x - 1, 253, segs * 34 + 1, 11, R.ui[0]);
      for (let i = 0; i < segs; i++) {
        const sx = x + i * 34, on = right ? (segs - 1 - i) < lit : i < lit, part = right ? (segs - 1 - i) === lit : i === lit;
        pb.rect(sx, 254, 33, 9, R.ui[2]);
        if (on) { pb.rect(sx, 254, 33, 9, R.meter[1]); pb.rect(sx, 254, 33, 2, R.meter[2]); pb.rect(sx, 261, 33, 2, R.meter[0]); pb.rect(sx + 2, 255, 6, 1, R.meter[3]); }
        else if (part) { const pw = 14, px0 = right ? sx + 33 - pw : sx; pb.rect(px0, 254, pw, 9, R.meter[0]); pb.rect(px0, 254, pw, 1, R.meter[1]); }
      }
      otext(label, right ? x - 4 - ptextW(label, 2) : x + segs * 34 + 4, 254, R.meter[3], 2);
    }
    meter(8, 3, 2, false, 'LV2'); meter(472 - 3 * 34, 3, 0, true, 'LV0');

    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
