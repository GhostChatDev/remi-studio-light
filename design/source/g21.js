// 21 Party RPG (turn-based party battle) — 16-bit pixel, 320x180 base, x6 nearest-neighbour
GENRES['21'] = {
  draw(ctx) {
    const w = 320, h = 180, r = RNG(2121);
    const OL = '#120e20';
    const C = {
      s0: '#1c1838', s1: '#2c2858', s2: '#4a3a78', s3: '#7a4a86', s4: '#c0607a', s5: '#f0946a',
      m0: '#2a2a50', m1: '#38386a', t0: '#16202c', t1: '#1e3038', t2: '#28443e',
      g0: '#24402e', g1: '#33583a', g2: '#4a7a44', g3: '#6aa050', path0: '#5a5a6a', path1: '#7a7686', path2: '#a09aa8',
      st0: '#3e3a56', st1: '#5a5676', st2: '#8480a0', st3: '#b6b0c8', rune: '#6ae8ff', rune2: '#2ab0d8',
      // heroes
      skin: '#ffcfa6', skin2: '#d8906e', steel: '#c8d0e0', steel2: '#8890a8', steel3: '#5a6078', red: '#e0484a', red2: '#a02838',
      teal: '#2ec4b6', teal2: '#178078', gold: '#ffd040', gold2: '#c88a20', brown: '#8a5a36', brown2: '#5a3a26',
      pur: '#7a4ac8', pur2: '#4e2e8a', blue: '#3a6ad8', blue2: '#2a46a0', orb: '#ff9a3a', orb2: '#ffe08a',
      grn: '#4ab05a', grn2: '#2a7a3e', cream: '#fff0d8', cream2: '#d8c4a8', pink: '#ff8aa8', hair: '#f0a040', hair2: '#6a3a2a',
      // monsters
      rock0: '#4a4458', rock1: '#6a6478', rock2: '#8e889c', moss0: '#2a6a34', moss1: '#4aa040', moss2: '#8ad050', eye: '#ffe84a',
      bog0: '#5a2a6a', bog1: '#8a3e9a', bog2: '#c06ad0', horn: '#f0e0c0',
      jel0: '#2a8aa0', jel1: '#4ad0d8', jel2: '#b0fff0',
      // ui
      ui0: '#141a3e', ui1: '#1e2a5e', ui2: '#2a3a7a', uiL: '#e8e0c8', uiHi: '#3a5ab0', hp: '#5ae070', hp2: '#2a9a4a', mp: '#5ab0ff', mp2: '#2a62c0', low: '#ff5a4a',
      white: '#ffffff', yel: '#ffe84a', fire: '#ff6a2a', grey: '#9aa0b8',
    };
    const pb = new PB(w, h);
    // ---------- background: forest shrine at dusk ----------
    pb.vgrad(0, 0, w, 64, [C.s0, C.s1, C.s2, C.s3, C.s4, C.s5]);
    // moon + stars
    pb.disc(262, 16, 7, C.cream); pb.disc(265, 14, 6, C.s1);
    for (let i = 0; i < 40; i++) pb.px(r() * w, r() * 34, r() < 0.5 ? C.cream : C.s3);
    // far hills
    const hill = []; for (let x = 0; x <= w; x += 4) hill.push([x, 50 + Math.sin(x * 0.025 + 1) * 7 + Math.sin(x * 0.09) * 2]);
    pb.poly([[0, 90], ...hill, [w, 90]], C.m1);
    const hill2 = []; for (let x = 0; x <= w; x += 4) hill2.push([x, 58 + Math.sin(x * 0.04) * 5]);
    pb.poly([[0, 90], ...hill2, [w, 90]], C.m0);
    // tree line (back)
    for (let i = 0; i < 26; i++) {
      const x = i * 13 + (r() * 6 | 0), base = 70, th = 14 + (r() * 14 | 0);
      pb.poly([[x, base - th], [x - 7, base], [x + 7, base]], C.t1);
    }
    pb.rect(0, 66, w, 6, C.t1);
    for (let y = 58; y < 72; y++) for (let x = 0; x < w; x++) { const t = 1 - Math.abs(y - 66) / 8; if ((BAYER[y & 3][x & 3] + 0.5) / 16 < t * 0.35 && pb.get(x, y) === c32(C.t1)) pb.px(x, y, C.m1); }
    // ruined shrine arch in the middle back
    function pillar(x, top, bot) { pb.rect(x, top, 10, bot - top, C.st1); pb.rect(x, top, 2, bot - top, C.st2); pb.rect(x + 8, top, 2, bot - top, C.st0); for (let y = top + 6; y < bot; y += 7) pb.rect(x, y, 10, 1, C.st0); pb.rect(x - 2, top - 3, 14, 3, C.st2); pb.rect(x - 2, top - 3, 14, 1, C.st3); }
    pillar(136, 30, 74); pillar(178, 34, 74);
    pb.rect(132, 24, 38, 5, C.st1); pb.rect(132, 24, 38, 1, C.st3); pb.rect(132, 28, 38, 1, C.st0); // broken lintel
    pb.poly([[170, 24], [176, 26], [172, 29], [170, 29]], C.st1);
    for (const [x, y] of [[141, 40], [141, 50], [141, 60], [183, 44], [183, 54], [183, 64]]) { pb.rect(x - 1, y, 3, 1, C.rune); pb.rect(x, y - 1, 1, 3, C.rune); }
    pb.glowD(161, 52, 18, [C.s2, C.rune2], 0.22);
    // ground
    pb.vgrad(0, 72, w, 60, [C.g0, C.g1, C.g2]);
    // stone path, perspective
    pb.poly([[146, 72], [176, 72], [214, 132], [104, 132]], C.path0);
    for (let j = 0; j < 7; j++) { const y = 74 + j * 8 + j * j * 0.4; const half = 15 + (y - 72) * 0.9; for (let i = -3; i <= 3; i++) { const x = 160 + i * half / 3.2; pb.rect(x - half / 8, y, Math.max(2, half / 4.4), 2 + j * 0.4, (i + j) & 1 ? C.path1 : C.path2); } }
    // grass tufts
    for (let i = 0; i < 90; i++) { const x = r() * w | 0, y = 74 + (r() * 58 | 0); if (x > 100 && x < 218 && y > 80) continue; pb.px(x, y, C.g3); pb.px(x + 1, y - 1, C.g3); }
    // big framing trees (left/right edges)
    function bigTree(x, flip) {
      pb.rect(x - 5, 0, 10, 80, C.t0); pb.rect(x - 5 + (flip ? 7 : 0), 0, 3, 80, C.t1);
      pb.poly([[x - 5, 80], [x - 14, 84], [x + 14, 84], [x + 5, 80]], C.t0);
      for (let i = 0; i < 6; i++) pb.ell(x + (r() * 30 - 15), i * 7 - 4, 18, 9, i & 1 ? C.t1 : C.t2);
    }
    bigTree(6, false); bigTree(314, true);
    // fireflies
    for (let i = 0; i < 18; i++) { const x = 20 + r() * 280 | 0, y = 20 + r() * 90 | 0; pb.px(x, y, C.yel); }

    // ---------- actors (each group outlined) ----------
    const act = new PB(w, h);
    const shadow = (x, y, rx) => { pb.dith(Math.round(x - rx), y - 1, rx * 2, 3, C.g1, C.t0, 0.6); };

    // Mossback: a stone golem with a mossy back
    function golem(x, y) {
      act.ell(x - 24, y - 26, 9, 12, C.rock1); act.ell(x - 25, y - 14, 7, 6, C.rock0); // back arm
      act.rect(x - 16, y - 12, 10, 12, C.rock0); act.rect(x + 6, y - 12, 10, 12, C.rock0); // legs
      act.rect(x - 18, y - 3, 13, 3, C.rock0); act.rect(x + 5, y - 3, 13, 3, C.rock0);
      act.ell(x, y - 30, 27, 23, C.rock1);
      act.ell(x - 4, y - 34, 22, 17, C.rock2);
      act.ell(x + 6, y - 22, 18, 12, C.rock1);
      // moss cap with drips
      act.ell(x + 2, y - 46, 26, 11, C.moss1); act.ell(x - 4, y - 50, 16, 6, C.moss2);
      for (const [dx, l] of [[-20, 6], [-12, 9], [-2, 5], [8, 10], [18, 7], [24, 4]]) act.rect(x + dx, y - 44, 3, l, C.moss1);
      for (const dx of [-12, 8]) act.px(x + dx + 1, y - 44 + 8, C.moss0);
      // flowers on the moss
      for (const [dx, dy, c] of [[-10, -54, C.pink], [6, -55, C.yel], [16, -50, C.pink]]) { act.px(x + dx, y + dy, c); act.px(x + dx - 1, y + dy, c); act.px(x + dx + 1, y + dy, c); act.px(x + dx, y + dy - 1, c); act.px(x + dx, y + dy + 1, c); act.px(x + dx, y + dy, C.cream); }
      // face: glowing eyes + crack mouth
      act.rect(x + 7, y - 39, 7, 6, OL); act.rect(x + 17, y - 38, 6, 6, OL);
      act.rect(x + 8, y - 38, 5, 4, C.eye); act.rect(x + 18, y - 37, 4, 4, C.eye); act.rect(x + 8, y - 38, 2, 2, C.white); act.rect(x + 18, y - 37, 2, 2, C.white);
      act.rect(x + 6, y - 41, 8, 1, C.rock0); act.rect(x + 17, y - 40, 7, 1, C.rock0);
      act.rect(x + 9, y - 29, 13, 3, OL); act.px(x + 11, y - 29, C.rock2); act.px(x + 15, y - 27, C.rock2); act.px(x + 19, y - 29, C.rock2);
      // cracks
      act.line(x - 14, y - 30, x - 8, y - 22, C.rock0); act.line(x - 8, y - 22, x - 10, y - 15, C.rock0);
      // front arm (big fist)
      act.ell(x + 26, y - 16, 9, 10, C.rock1); act.ell(x + 24, y - 20, 5, 5, C.rock2); act.ell(x + 29, y - 6, 9, 7, C.rock0); act.rect(x + 23, y - 8, 10, 2, C.rock1);
    }
    // Bogling: horned purple slime
    function bogling(x, y) {
      act.ell(x, y - 8, 12, 9, C.bog1); act.ell(x - 3, y - 11, 7, 5, C.bog2); act.rect(x - 12, y - 3, 24, 3, C.bog0);
      act.poly([[x - 8, y - 14], [x - 11, y - 23], [x - 4, y - 16]], C.horn); act.poly([[x + 4, y - 16], [x + 9, y - 24], [x + 8, y - 14]], C.horn);
      act.disc(x + 3, y - 10, 4, C.white); act.rect(x + 4, y - 11, 2, 3, OL);
      act.rect(x - 2, y - 4, 7, 1, OL); act.px(x, y - 3, C.white); act.px(x + 3, y - 3, C.white);
    }
    // Glimmerjelly: floating lantern jellyfish
    function jelly(x, y) {
      for (let i = 0; i < 5; i++) { const tx = x - 8 + i * 4; for (let j = 0; j < 12; j++) act.px(tx + Math.round(Math.sin(j * 0.7 + i) * 1.2), y + 2 + j, j % 3 ? C.jel1 : C.jel0); }
      act.ell(x, y - 2, 12, 9, C.jel1); act.rect(x - 12, y - 2, 24, 4, C.jel1); act.ell(x - 3, y - 5, 6, 4, C.jel2);
      act.rect(x - 12, y + 2, 24, 1, C.jel0);
      act.disc(x + 1, y - 1, 3, C.orb2); act.px(x - 4, y, OL); act.px(x + 6, y, OL); act.px(x - 4, y - 1, OL); act.px(x + 6, y - 1, OL);
    }
    shadow(64, 112, 30); shadow(108, 128, 13); shadow(126, 92, 8);
    golem(64, 112); bogling(108, 128); jelly(126, 54);

    // ---- heroes (face left) ----
    // Bram the knight, lunging at the golem with his sword
    function knight(x, y) {
      act.poly([[x + 3, y - 15], [x + 11, y - 5], [x + 9, y - 2], [x + 3, y - 6]], C.red2); // cape
      act.rect(x - 7, y - 6, 3, 5, C.steel2); act.rect(x - 10, y - 2, 6, 2, C.steel3); // front leg forward
      act.rect(x + 2, y - 6, 3, 5, C.steel2); act.rect(x + 2, y - 2, 6, 2, C.steel3);
      act.rect(x - 5, y - 15, 10, 9, C.steel); act.rect(x - 5, y - 15, 10, 1, C.white); act.rect(x + 3, y - 15, 2, 9, C.steel2);
      act.rect(x - 3, y - 14, 5, 7, C.red); act.px(x - 1, y - 12, C.gold); act.px(x - 2, y - 11, C.gold); act.px(x, y - 11, C.gold);
      act.rect(x - 5, y - 7, 10, 1, C.brown);
      act.disc(x, y - 19, 4.5, C.steel); act.rect(x - 4, y - 19, 4, 1, OL); act.rect(x + 1, y - 22, 3, 2, C.white);
      act.poly([[x, y - 24], [x + 7, y - 27], [x + 4, y - 22]], C.red);
      // shield on the back arm
      act.rect(x + 4, y - 15, 5, 8, C.teal); act.rect(x + 4, y - 15, 5, 1, C.gold); act.rect(x + 8, y - 15, 1, 8, C.teal2); act.px(x + 6, y - 12, C.gold);
      // sword arm swung down-left
      act.rect(x - 8, y - 14, 4, 3, C.steel2); act.rect(x - 10, y - 13, 2, 2, C.skin);
      for (let i = 0; i < 13; i++) { act.px(x - 11 - i, y - 14 - Math.round(i * 0.55), C.white); act.px(x - 11 - i, y - 13 - Math.round(i * 0.55), C.steel2); }
      act.rect(x - 11, y - 16, 2, 5, C.gold);
    }
    // Wren the mage, charging an orb (active hero)
    function mage(x, y) {
      act.poly([[x - 5, y], [x - 3, y - 13], [x + 4, y - 13], [x + 6, y]], C.blue);
      act.poly([[x + 2, y - 13], [x + 4, y - 13], [x + 6, y], [x + 2, y]], C.blue2);
      act.rect(x - 5, y - 2, 11, 2, C.gold);
      act.disc(x, y - 16, 4, C.skin); act.rect(x + 1, y - 18, 4, 5, C.hair); act.px(x - 2, y - 16, OL);
      act.rect(x - 8, y - 20, 16, 2, C.pur); act.poly([[x - 4, y - 20], [x + 6, y - 31], [x + 9, y - 28], [x + 4, y - 20]], C.pur); act.px(x + 9, y - 28, C.gold);
      act.rect(x - 8, y - 19, 16, 1, C.pur2); act.rect(x - 3, y - 21, 7, 1, C.gold);
      // staff + orb held forward
      act.rect(x - 8, y - 18, 1, 18, C.brown); act.rect(x - 6, y - 10, 3, 2, C.skin);
      act.disc(x - 8, y - 21, 2.6, C.orb); act.px(x - 9, y - 22, C.orb2);
    }
    // Kit the rogue, hooded, twin daggers
    function rogue(x, y) {
      act.rect(x - 5, y - 6, 3, 6, C.brown2); act.rect(x + 2, y - 6, 3, 6, C.brown2); act.rect(x - 6, y - 2, 4, 2, OL); act.rect(x + 2, y - 2, 4, 2, OL);
      act.rect(x - 5, y - 14, 10, 8, C.grn); act.rect(x + 2, y - 14, 3, 8, C.grn2); act.rect(x - 5, y - 8, 10, 1, C.brown);
      act.disc(x, y - 18, 4.5, C.grn); act.rect(x - 4, y - 18, 4, 3, C.skin); act.px(x - 3, y - 17, OL);
      act.poly([[x + 3, y - 21], [x + 9, y - 19], [x + 4, y - 16]], C.grn2);
      act.rect(x - 6, y - 14, 6, 2, C.red); act.poly([[x + 2, y - 14], [x + 10, y - 11], [x + 9, y - 9], [x + 3, y - 12]], C.red); // scarf
      act.rect(x - 8, y - 11, 3, 2, C.skin); act.line(x - 9, y - 12, x - 12, y - 15, C.steel); act.line(x - 8, y - 9, x - 12, y - 7, C.steel);
    }
    // Oona the cleric, bell staff
    function cleric(x, y) {
      act.poly([[x - 5, y], [x - 4, y - 13], [x + 4, y - 13], [x + 6, y]], C.cream);
      act.poly([[x + 2, y - 13], [x + 4, y - 13], [x + 6, y], [x + 3, y]], C.cream2);
      act.rect(x - 1, y - 13, 2, 13, C.gold); act.rect(x - 5, y - 1, 11, 1, C.gold);
      act.disc(x, y - 17, 4, C.skin); act.px(x - 2, y - 17, OL); act.px(x - 3, y - 15, C.pink);
      act.ell(x + 1, y - 20, 5.5, 3.5, C.white); act.rect(x + 2, y - 19, 4, 6, C.white); act.rect(x - 3, y - 22, 7, 1, C.gold);
      act.rect(x + 7, y - 24, 1, 24, C.brown); act.disc(x + 7, y - 25, 2, C.gold); act.px(x + 7, y - 22, C.gold2);
      act.rect(x + 3, y - 10, 4, 2, C.skin);
    }
    // party slots (Bram's slot is empty: he ran up to strike)
    const slots = [[226, 88], [240, 100], [254, 112], [268, 124]];
    shadow(slots[1][0], slots[1][1], 7); shadow(slots[2][0], slots[2][1], 7); shadow(slots[3][0], slots[3][1], 7); shadow(128, 100, 9);
    knight(128, 100);
    mage(slots[1][0] - 6, slots[1][1]); // stepped forward: active
    rogue(slots[2][0], slots[2][1]);
    cleric(slots[3][0], slots[3][1]);
    { const src = new Uint32Array(act.d), no = new Set([c32(OL), c32(C.eye), c32(C.white), c32(C.yel), c32(C.orb2), c32(C.orb)]);
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const v = src[y * w + x]; if (!v || no.has(v)) continue; const nx = x < 160 ? x + 1 : x - 1, bx = x < 160 ? x - 1 : x + 1; if (!src[y * w + nx] && src[y * w + bx] && y < 126) act.px(x, y, C.s5); } }
    const actO = act.outline(OL);
    // dust footsteps where Bram left his slot
    const fx = new PB(w, h);
    for (const [x, y] of [[214, 90], [200, 93], [184, 96], [166, 99], [150, 100]]) { fx.rect(x, y, 2, 1, C.g3); fx.px(x + 1, y - 1, C.cream2); }
    // slash on the golem: crescent of white/yellow
    for (let a = -1.3; a < 1.1; a += 0.03) {
      const R = 30, x = 70 + Math.cos(a + 3.6) * R * 0.6 + a * 6, y = 74 + Math.sin(a + 3.6) * R;
      fx.px(x, y, C.white); fx.px(x + 1, y, C.white); if (Math.abs(a) < 0.8) { fx.px(x + 2, y, C.yel); fx.px(x - 1, y, C.yel); }
    }
    for (const [x, y] of [[60, 60], [86, 84], [74, 96], [92, 66]]) { fx.px(x, y, C.yel); fx.px(x - 1, y, C.white); fx.px(x + 1, y, C.white); fx.px(x, y - 1, C.white); fx.px(x, y + 1, C.white); }
    // orb charging glow around Wren
    pb.draw(actO); pb.draw(fx);
    pb.glowD(226, 79, 9, [C.orb, C.orb2], 0.45);
    for (const [dx, dy] of [[-6, -4], [5, -6], [-3, 6], [7, 3]]) pb.px(226 + dx, 79 + dy, C.orb2);
    // active hero marker: bouncing gold arrow
    pb.poly([[231, 64], [239, 64], [235, 69]], OL); pb.poly([[232, 64], [238, 64], [235, 68]], C.gold); pb.rect(232, 64, 7, 1, C.yel);

    // ---------- damage number (big, outlined) ----------
    const dmg = new PB(w, h);
    const D5 = { '2': ['01110', '10001', '00001', '00110', '01000', '10000', '11111'], '4': ['00010', '00110', '01010', '10010', '11111', '00010', '00010'], '8': ['01110', '10001', '10001', '01110', '10001', '10001', '01110'] };
    let dx0 = 58; // above Mossback's head, clear of the slash arc (its tip ends at y 44)
    for (const ch of '248') { const g = D5[ch]; for (let j = 0; j < 7; j++) for (let i = 0; i < 5; i++) if (g[j][i] === '1') { dmg.rect(dx0 + i * 2, 26 + j * 2, 2, 2, j < 2 ? C.white : C.yel); } dx0 += 12; }
    const dmgO = dmg.outline(OL, true);
    pb.draw(dmgO);
    const weak = new PB(w, h); ptext(weak, 'WEAK!', 96, 31, C.low, 1); pb.draw(weak.outline(OL, true));

    // ---------- foreground: dark grass tufts at the edges of the field, partly out of frame ----------
    for (const [x0, x1] of [[0, 46], [282, 320]]) for (let x = x0; x < x1; x += 2) { const hh = 4 + ((x * 7) % 9); pb.line(x, 132, x + ((x % 4) - 1), 132 - hh, C.t0); if (x % 6 === 0) pb.px(x + 1, 131 - hh, C.t2); }
    pb.rect(0, 132, w, h - 132, OL);
    // ---------- HUD ----------
    const hud = new PB(w, h);
    function win(x, y, ww, hh) {
      hud.rect(x, y, ww, hh, OL);
      hud.vgrad(x + 1, y + 1, ww - 2, hh - 2, [C.ui2, C.ui1, C.ui0]);
      hud.rect(x + 1, y + 1, ww - 2, 1, C.uiL); hud.rect(x + 1, y + hh - 2, ww - 2, 1, C.uiL);
      hud.rect(x + 1, y + 1, 1, hh - 2, C.uiL); hud.rect(x + ww - 2, y + 1, 1, hh - 2, C.uiL);
      for (const [cx, cy] of [[x + 1, y + 1], [x + ww - 3, y + 1], [x + 1, y + hh - 3], [x + ww - 3, y + hh - 3]]) hud.rect(cx, cy, 2, 2, C.gold);
    }
    // top: skill help line
    win(66, 4, 188, 13);
    ptext(hud, 'EMBER LANCE: A SPEAR OF FIRE. 1 FOE', 72, 8, C.white);
    // command menu
    win(4, 130, 58, 46);
    const cmds = ['ATTACK', 'SKILL', 'ITEM', 'GUARD'];
    cmds.forEach((s, i) => ptext(hud, s, 17, 136 + i * 10, i === 1 ? C.yel : C.white));
    // pointing glove cursor at SKILL
    hud.poly([[7, 144], [14, 148.5], [7, 153]], OL); hud.poly([[8, 145], [13, 148.5], [8, 152]], C.white); hud.rect(8, 148, 3, 1, C.gold);
    ptext(hud, 'WREN', 9, 124, C.gold, 1, OL);
    // skill sub-menu
    win(64, 130, 86, 46);
    const skills = [['EMBER LANCE', '12'], ['FROST BLOOM', '8'], ['STATIC VEIL', '6'], ['STAR SHARD', '20']];
    hud.rect(67, 134, 80, 8, C.uiHi);
    skills.forEach(([n, mp], i) => { const col = i === 3 ? C.grey : (i === 0 ? C.yel : C.white); ptext(hud, n, 70, 136 + i * 10, col); ptext(hud, mp, 146 - ptextW(mp), 136 + i * 10, i === 3 ? C.grey : C.mp); });
    // party status
    win(152, 130, 164, 46);
    const party = [['BRAM', 312, 340, 18, 40], ['WREN', 188, 210, 61, 96], ['KIT', 204, 260, 30, 44], ['OONA', 61, 230, 88, 120]];
    ptext(hud, 'HP', 195, 124, C.hp, 1, OL); ptext(hud, 'MP', 267, 124, C.mp, 1, OL);
    party.forEach(([n, hp, hpm, mp, mpm], i) => {
      const y = 135 + i * 10;
      if (i === 1) hud.rect(155, y - 2, 158, 9, C.uiHi);
      ptext(hud, n, 158, y, i === 1 ? C.yel : C.white);
      const bw = 36, f = hp / hpm, low = f < 0.3;
      hud.rect(176, y + 1, bw + 2, 4, OL); hud.rect(177, y + 2, Math.round(bw * f), 2, low ? C.low : C.hp); hud.rect(177, y + 3, Math.round(bw * f), 1, low ? '#a02828' : C.hp2);
      const hs = String(hp); ptext(hud, hs, 229 - ptextW(hs), y, low ? C.low : C.white); ptext(hud, '/' + hpm, 230, y, C.grey);
      const mw = 22, g = mp / mpm;
      hud.rect(257, y + 1, mw + 2, 4, OL); hud.rect(258, y + 2, Math.round(mw * g), 2, C.mp); hud.rect(258, y + 3, Math.round(mw * g), 1, C.mp2);
      const ms = String(mp); ptext(hud, ms, 311 - ptextW(ms), y, C.white);
    });
    // enemy names (top-left tag)
    win(4, 20, 44, 25);
    ptext(hud, 'MOSSBACK', 8, 24, C.white); ptext(hud, 'BOGLING', 8, 31, C.white); ptext(hud, 'GLIMJELLY', 8, 38, C.white);
    // turn order strip (top-right): small portrait chips
    win(258, 20, 58, 13);
    const order = [C.pur, C.red2, C.bog1, C.grn, C.rock1, C.cream];
    order.forEach((c, i) => { hud.rect(261 + i * 9, 23, 7, 7, OL); hud.rect(262 + i * 9, 24, 5, 5, c); if (i === 0) hud.rect(261, 30, 7, 1, C.yel); });
    pb.draw(hud);
    pb.snap([...new Set(Object.values(C).concat([OL, '#a02828']))]);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
