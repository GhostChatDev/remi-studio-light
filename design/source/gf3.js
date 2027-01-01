// 15 Fighting game, classic arcade pixel — 384x216 base x5 (arcade-style low res, hard dark outlines, limited palette).
// Night under blossom trees; key light = the moon (top-right, cool); warm accents = stone lanterns. Two original duellists clash.
GENRES['f3'] = {
  draw(ctx) {
    const w = 384, h = 216, r = RNG(1503);
    const R = {
      sky: ['#07061a', '#0d0b26', '#151236', '#1e1a48', '#2a2358', '#382e6a'],
      moon: ['#6a64a8', '#a8a0d8', '#e4dcff'],
      far: ['#221d4c', '#2c2660', '#383072', '#463c86'],
      bark: ['#0c0712', '#1a0f20', '#2a1a30', '#3c2840', '#523852'],
      bl: ['#3a1a5a', '#5a2a7a', '#7e3a9a', '#a650b8', '#cc78d4', '#eaa8ec', '#ffd8fa'],   // blossoms
      blf: ['#3a2a6a', '#4a3880', '#5c4894'],                                                 // far blossoms
      ground: ['#0c0e1c', '#141828', '#1c2236', '#262e46', '#323c58', '#44507a'],
      grass: ['#10241e', '#18342a', '#245038'],
      stone: ['#1a1a2a', '#2a2a3e', '#3e3e56', '#56566e', '#76768a', '#a0a0b0'],
      fire: ['#6a1a08', '#b0400c', '#f07a1a', '#ffb43a', '#ffe88a', '#fffbe0'],
      gold: ['#4a2a06', '#7e4a0c', '#b47a14', '#e0aa2a', '#ffd860', '#fff4b0'],
      white: ['#4a4a6a', '#7a7a9a', '#b0b0c8', '#e0e0ee', '#ffffff'],
      teal: ['#0a2a34', '#10485a', '#1a6e82', '#2aa0b0', '#6ad8d8'],
      skinA: ['#3a1a10', '#6a3420', '#9a5a3a', '#c48058', '#e4a87e'],    // the blade dancer
      skinB: ['#4a2418', '#82482e', '#c07e58', '#e8ac84', '#ffd2ac'],    // the ronin
      hair: ['#06040a', '#16101e', '#2a2034', '#4a3a58'],
      indigo: ['#0c0e2a', '#161c48', '#22306c', '#344a94', '#5470bc'],
      grey: ['#141418', '#24242c', '#383844', '#50505e', '#6c6c7c'],
      straw: ['#3a2a10', '#6a501e', '#9a7a34', '#c8a654', '#ecd284'],
      red: ['#3a0610', '#7a0e1a', '#c41c24', '#ff4a3a', '#ff9a7a'],
      steel: ['#2a2e3e', '#5a6278', '#9aa4bc', '#d4dcf0', '#ffffff'],
      hp: ['#3a1000', '#a02a0a', '#e06a10', '#f8c020', '#fff070', '#fffcd0'],
      ui: ['#000000', '#0a0a14', '#1c1c30', '#34344e', '#6a6a8c', '#c8c8dc', '#ffffff'],
      blue: ['#0a1e5a', '#1a46b0', '#3a7cf0', '#8ac0ff'],
      ink: ['#05030a'],
      wg: ['#2e2232', '#4a3030', '#6e4228'],
    };
    const PAL = Object.values(R).flat();
    const pb = new PB(w, h);
    const inB = (b, x, y) => x >= 0 && y >= 0 && x < b.w && y < b.h;
    const th = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    function light(buf, cx, cy, rad, col, str, steps = 3, sy = 1, pw = 1.5) {
      for (let y = Math.floor(cy - rad * sy); y <= cy + rad * sy; y++) for (let x = Math.floor(cx - rad); x <= cx + rad; x++) {
        if (!inB(buf, x, y)) continue; const v = buf.d[y * buf.w + x]; if (!v) continue;
        const d = Math.hypot(x + 0.5 - cx, (y + 0.5 - cy) / sy) / rad; if (d >= 1) continue;
        const t = str * Math.pow(1 - d, pw) * steps, k = Math.floor(t + th(x, y) - 0.5);
        if (k <= 0) continue; buf.d[y * buf.w + x] = c32(mix(hex32(v), col, Math.min(1, k / steps) * 0.8));
      }
    }
    function seg(buf, x1, y1, x2, y2, w1, w2, col) {
      const a = Math.atan2(y2 - y1, x2 - x1), nx = -Math.sin(a), ny = Math.cos(a);
      buf.poly([[x1 + nx * w1 / 2, y1 + ny * w1 / 2], [x2 + nx * w2 / 2, y2 + ny * w2 / 2], [x2 - nx * w2 / 2, y2 - ny * w2 / 2], [x1 - nx * w1 / 2, y1 - ny * w1 / 2]], col);
    }
    function limb(buf, x, y, ang, len, thick, depth, col, hi, tips) {
      for (let i = 0; i < len; i++) {
        ang += (r() - 0.5) * 0.2; x += Math.cos(ang); y += Math.sin(ang);
        const t = thick * (1 - (i / len) * 0.45);
        if (t >= 2) { buf.disc(x, y, t / 2, col); if (hi) buf.px(x + 0.3 * t, y - t / 2 + 0.5, hi); } else buf.px(x, y, col);
      }
      if (depth > 0) {
        limb(buf, x, y, ang - 0.4 - r() * 0.4, len * 0.7, thick * 0.6, depth - 1, col, hi, tips);
        limb(buf, x, y, ang + 0.35 + r() * 0.4, len * 0.62, thick * 0.55, depth - 1, col, hi, tips);
      } else if (tips) tips.push([x, y]);
    }
    // blossom cloud: clustered dots with a lit top-right edge (moonlight)
    function bloom(buf, cx, cy, rx, ry, ramp, dens = 1) {
      for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
        const d = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2; if (d > 1) continue;
        if (r() > dens * (1.15 - d * 0.6)) continue;
        const lit = ((x - cx) / rx * 0.6 - (y - cy) / ry) * 0.5 + 0.5; // light from the top-right
        let k = Math.floor(lit * (ramp.length - 1) + (r() - 0.5) * 1.4); k = Math.max(0, Math.min(ramp.length - 1, k));
        buf.px(x, y, ramp[k]);
      }
    }
    const GY = 200; // feet line

    // ---------- sky, moon ----------
    pb.vgrad(0, 0, w, 150, [R.sky[0], R.sky[1], R.sky[2], R.sky[3], R.sky[4], R.sky[5]]);
    light(pb, 252, 46, 70, R.sky[5], 0.8, 3, 1, 2);
    pb.disc(252, 46, 15, R.moon[1]); pb.disc(251, 45, 13, R.moon[2]); pb.disc(256, 50, 3, R.moon[1]); pb.disc(247, 52, 2, R.moon[1]); pb.disc(258, 40, 2, R.moon[1]);
    for (let i = 0; i < 40; i++) pb.px(r() * w, r() * 90, r() < 0.3 ? R.moon[1] : R.sky[5]);
    // ---------- far: hills, a pagoda, far blossom trees ----------
    for (let x = 0; x < w; x++) { const y = 128 + Math.sin(x * 0.02) * 6 + Math.sin(x * 0.07) * 2; pb.rect(x, y, 1, 60, R.far[0]); }
    const pgx = 92; // pagoda silhouette, five roofs
    for (let k = 0; k < 5; k++) { const y = 70 + k * 12, hw = 12 + k * 3; pb.rect(pgx - hw + 6, y + 3, (hw - 6) * 2, 10, R.far[1]); pb.poly([[pgx - hw - 3, y + 4], [pgx - hw + 2, y], [pgx + hw - 2, y], [pgx + hw + 3, y + 4]], R.far[2]); pb.rect(pgx - 2, y + 6, 4, 3, R.fire[1]); }
    pb.rect(pgx, 58, 1, 12, R.far[2]); for (let k = 0; k < 4; k++) pb.rect(pgx - 2, 60 + k * 3, 5, 1, R.far[2]);
    for (const [x, y, rx, ry] of [[20, 112, 30, 16], [160, 118, 34, 14], [230, 116, 28, 14], [350, 112, 40, 18]]) { pb.rect(x - 2, y, 4, 30, R.far[1]); bloom(pb, x, y, rx, ry, R.blf, 0.9); }
    // mist band
    for (let y = 120; y < 160; y++) { const t = 0.5 - Math.abs(y - 140) / 40; for (let x = 0; x < w; x++) if (th(x, y) < t * 0.3) pb.px(x, y, R.far[2]); }

    // ---------- ground: packed earth and flagstones, moonlit ----------
    pb.vgrad(0, 150, w, h - 150, [R.ground[3], R.ground[2], R.ground[2], R.ground[1]]);
    // stone path in perspective (rows get taller toward the viewer)
    let yy = 152;
    for (let row = 0; yy < h; row++) {
      const rh = 3 + row * 1.6, sw = 14 + row * 5;
      let x = -(row % 2) * sw / 2 + (row * 7) % 5;
      while (x < w) { pb.rect(x + 1, yy, sw - 2, rh - 1, R.ground[3 + (((x * 3 + row) | 0) % 2)]); pb.rect(x + 1, yy, sw - 2, 1, R.ground[4]); pb.rect(x + 1, yy + rh - 1, sw - 2, 1, R.ground[1]); x += sw; }
      yy += rh;
    }
    // moonlight on the path (top-right), then darker toward the viewer
    light(pb, 290, 160, 160, R.ground[5], 0.5, 3, 0.35);
    for (let y = 196; y < h; y++) for (let x = 0; x < w; x++) if (th(x, y) < (y - 196) / 30) pb.px(x, y, mix(hex32(pb.get(x, y)), R.ground[0], 0.5));
    // grass at the path edge, petals on the ground
    for (let x = 0; x < w; x += 2) { const hh = 1 + ((x * 31) % 4); if (r() < 0.5) for (let k = 0; k < hh; k++) pb.px(x, 152 - k, R.grass[k < 1 ? 1 : 2]); }
    for (let i = 0; i < 160; i++) { const x = r() * w, y = 154 + r() * 60; pb.px(x, y, R.bl[r() < 0.4 ? 5 : 4]); if (r() < 0.3) pb.px(x + 1, y, R.bl[3]); }

    // ---------- blossom trees framing the stage (mid plane) ----------
    const tr = new PB(w, h), tips = [];
    for (const [bx0, dir] of [[22, 1], [364, -1]]) {
      for (let y = 0; y < 172; y++) { const cx = bx0 + Math.sin(y * 0.045) * 5 * dir + (172 - y) * 0.06 * dir, hw = 7 + (y > 150 ? (y - 150) * 0.35 : 0) + (y < 60 ? (60 - y) * 0.05 : 0); tr.rect(cx - hw, y, hw * 2, 1, R.bark[2]); tr.rect(cx - hw, y, 2, 1, R.bark[1]); tr.rect(cx + hw - 3, y, 3, 1, R.bark[3]); }
      for (let k = 0; k < 5; k++) { let x = bx0 - 4 + k * 2, y0 = 20 + k * 30; for (let y = y0; y < y0 + 20; y++) { x += (r() - 0.5) * 0.8; tr.px(x, y, R.bark[1]); } }
      limb(tr, bx0 + 4 * dir, 40, dir > 0 ? -0.5 : -2.64, 60, 9, 3, R.bark[2], R.bark[4], tips);
      limb(tr, bx0 + 4 * dir, 70, dir > 0 ? -0.15 : -3.0, 54, 7, 3, R.bark[2], R.bark[4], tips);
      limb(tr, bx0, 16, dir > 0 ? -1.0 : -2.1, 40, 7, 2, R.bark[2], R.bark[4], tips);
      limb(tr, bx0 - 2 * dir, 100, dir > 0 ? -2.8 : -0.3, 26, 5, 1, R.bark[2], R.bark[4], tips);
    }
    // canopy: big moonlit blossom clouds across the top, kept open around the moon
    const cloud = [[10, 12, 46, 26], [70, 8, 44, 22], [130, 4, 40, 18], [36, 46, 34, 18], [100, 34, 30, 14], [372, 14, 48, 28], [320, 4, 40, 16], [250, 0, 46, 14], [356, 52, 34, 18], [196, 0, 34, 10]];
    for (const [x, y, rx, ry] of cloud) bloom(tr, x, y, rx, ry, R.bl, 1.05);
    for (const [x, y] of tips) bloom(tr, x, y, 8 + r() * 8, 5 + r() * 5, R.bl, 1.1);
    // hanging sprays of blossoms
    for (let i = 0; i < 40; i++) { const x = r() * w, y0 = 10 + r() * 50; if (!tr.get(x | 0, y0 | 0)) continue; for (let k = 0; k < 4 + r() * 8; k++) tr.px(x + Math.sin(k) * 0.6, y0 + k, R.bl[k % 3 === 0 ? 5 : 3]); }
    tr.rim(c => mix(c, R.moon[2], 0.3), 1, -1);
    pb.draw(tr.outline(c => mix(hex32(c), R.ink[0], 0.6)));
    // fallen petal carpet at the tree roots
    for (const bx0 of [22, 364]) for (let i = 0; i < 90; i++) { const x = bx0 + (r() - 0.5) * 70, y = 168 + r() * 10; pb.px(x, y, R.bl[3 + (r() * 3 | 0)]); }
    // ---------- stone lanterns (warm accents) ----------
    const lan = new PB(w, h);
    function lantern(x, base, s) {
      const S = v => Math.round(v * s);
      lan.rect(x - S(7), base - S(4), S(14), S(4), R.stone[2]); lan.rect(x - S(7), base - S(4), S(14), 1, R.stone[4]);
      lan.rect(x - S(3), base - S(22), S(6), S(18), R.stone[3]); lan.rect(x - S(3), base - S(22), 1, S(18), R.stone[4]); lan.rect(x + S(2), base - S(22), 1, S(18), R.stone[1]);
      lan.rect(x - S(8), base - S(25), S(16), S(3), R.stone[3]);
      lan.rect(x - S(6), base - S(35), S(12), S(10), R.stone[2]); lan.rect(x - S(4), base - S(33), S(8), S(6), R.fire[3]); lan.rect(x - S(2), base - S(32), S(4), S(4), R.fire[5]); lan.rect(x - 0.5, base - S(33), 1, S(6), R.stone[2]);
      lan.poly([[x - S(12), base - S(35)], [x - S(4), base - S(42)], [x + S(4), base - S(42)], [x + S(12), base - S(35)]], R.stone[3]); lan.rect(x - S(12), base - S(36), S(24), S(2), R.stone[4]);
      lan.rect(x - S(2), base - S(46), S(4), S(4), R.stone[3]); lan.px(x, base - S(47), R.stone[5]);
      for (let k = 0; k < 6 * s; k++) lan.px(x - S(6) + r() * S(12), base - S(4) - r() * S(30), R.grass[1]); // moss
    }
    lantern(46, 168, 1.0); lantern(334, 166, 1.0); lantern(178, 150, 0.6);
    for (const [x, y, s] of [[46, 135, 1], [334, 133, 1], [178, 130, 0.6]]) { light(pb, x, y + 4, 34 * s, R.fire[2], 0.5, 3, 1); light(pb, x, y + 32 * s, 32 * s, R.fire[2], 0.55, 3, 0.35); }
    lan.rim(c => mix(c, R.moon[1], 0.4), 1, -1);
    pb.draw(lan.outline(R.ink[0]));

    // ---------- fighters ----------
    // curved blade helper: from (x0,y0) along angle a, length L, bowed by k
    function blade(buf, x0, y0, a, L, k, wd, cols) {
      const dx = Math.cos(a), dy = Math.sin(a), nx = -dy, ny = dx;
      for (let i = 0; i <= L; i += 0.5) {
        const t = i / L, bow = Math.sin(t * Math.PI * 0.9) * k, ww = t > 0.88 ? wd * (1 - t) / 0.12 : wd;
        const x = x0 + dx * i + nx * bow, y = y0 + dy * i + ny * bow;
        for (let q = 0; q <= ww; q += 0.5) buf.px(x - nx * q, y - ny * q, q < 0.6 ? cols[2] : q > ww - 0.6 ? cols[0] : cols[1]);
      }
    }
    // --- RENKA, the golden-armoured blade dancer (left, facing right), rising slash ---
    const A = new PB(w, h), ax = 122;
    for (const [dy, amp, len, col] of [[0, 3, 40, R.teal[3]], [3, 4, 32, R.teal[2]]]) for (let i = 0; i < len; i++) { const x = ax - 2 - i, y = 103 + dy + Math.sin(i * 0.22) * amp - i * 0.12; A.rect(x, y, 1, 3 - (i > len - 8 ? 1 : 0), col); A.px(x, y, R.teal[4]); } // hair ribbons
    // back arm + reverse-grip blade (behind the body)
    seg(A, ax - 3, 130, ax - 14, 138, 5, 5, R.white[1]); seg(A, ax - 14, 138, ax - 23, 131, 4, 4, R.gold[2]); A.disc(ax - 24, 131, 2.5, R.skinA[2]);
    blade(A, ax - 25, 130, Math.PI + 0.12, 28, -2, 2, [R.steel[1], R.steel[2], R.steel[4]]);
    A.disc(ax - 24, 131, 1.6, R.gold[3]);
    // back leg, extended
    seg(A, ax - 4, 158, ax - 18, 179, 13, 14, R.white[1]); seg(A, ax - 18, 179, ax - 31, 195, 14, 16, R.white[1]);
    A.line(ax - 10, 166, ax - 27, 193, R.white[0]); A.line(ax - 16, 176, ax - 22, 190, R.white[0]);
    A.rect(ax - 39, 195, 12, 5, R.hair[2]); A.rect(ax - 39, 195, 12, 1, R.hair[3]); A.rect(ax - 32, 193, 5, 3, R.gold[3]);
    // front leg, bent forward
    seg(A, ax + 2, 158, ax + 17, 173, 14, 14, R.white[2]); seg(A, ax + 17, 173, ax + 22, 195, 14, 16, R.white[2]);
    A.line(ax + 6, 162, ax + 20, 175, R.white[3]); A.line(ax + 22, 176, ax + 27, 194, R.white[3]); A.line(ax + 12, 172, ax + 16, 193, R.white[1]);
    A.disc(ax + 18, 172, 3.5, R.gold[3]); A.px(ax + 19, 170, R.gold[5]);
    A.rect(ax + 17, 195, 13, 5, R.hair[2]); A.rect(ax + 17, 195, 13, 1, R.hair[3]); A.rect(ax + 17, 193, 6, 3, R.gold[3]);
    // sash with tails
    A.poly([[ax - 8, 157], [ax - 20, 168], [ax - 26, 176], [ax - 18, 172], [ax - 12, 166], [ax - 6, 161]], R.teal[2]);
    A.rect(ax - 9, 154, 20, 6, R.teal[2]); A.rect(ax - 9, 154, 20, 1, R.teal[4]); A.rect(ax - 9, 159, 20, 1, R.teal[1]); A.disc(ax - 8, 157, 2.5, R.teal[3]);
    // torso: white robe under lamellar gold armour
    A.poly([[ax - 7, 155], [ax + 9, 155], [ax + 12, 140], [ax + 11, 125], [ax - 7, 125], [ax - 9, 140]], R.white[2]);
    A.poly([[ax - 5, 147], [ax + 10, 147], [ax + 11, 134], [ax + 7, 127], [ax - 3, 127], [ax - 6, 134]], R.gold[3]);
    A.poly([[ax - 5, 147], [ax + 1, 147], [ax, 128], [ax - 3, 127], [ax - 6, 134]], R.gold[2]);
    for (let y = 130; y < 147; y += 3) A.line(ax - 5, y, ax + 10, y, R.gold[1]);
    A.line(ax + 9, 133, ax + 10, 146, R.gold[4]); A.px(ax + 7, 130, R.gold[5]); A.px(ax + 8, 131, R.gold[5]);
    // shoulder guard
    A.ell(ax - 4, 128, 5, 4, R.gold[2]); A.ell(ax + 4, 127, 8, 5, R.gold[3]); A.ell(ax + 6, 126, 5, 2.5, R.gold[4]); A.px(ax + 6, 126, R.gold[5]); A.line(ax - 4, 130, ax + 10, 130, R.gold[1]);
    // head
    A.rect(ax + 3, 120, 5, 6, R.skinA[2]);
    A.ell(ax + 6, 114, 7, 8, R.skinA[3]); A.ell(ax + 9, 115, 3.5, 5, R.skinA[4]); A.ell(ax + 2, 117, 2, 3, R.skinA[2]);
    A.ell(ax + 4, 109, 8, 5.5, R.hair[1]); A.poly([[ax - 3, 108], [ax + 13, 106], [ax + 12, 111], [ax + 8, 109], [ax + 3, 113], [ax + 1, 121], [ax - 3, 120]], R.hair[1]); A.line(ax + 2, 106, ax + 10, 105, R.hair[3]);
    A.disc(ax + 1, 101, 5, R.hair[1]); A.px(ax + 3, 99, R.hair[3]); A.px(ax + 4, 100, R.hair[3]); A.line(ax - 6, 104, ax + 8, 97, R.gold[4]); A.px(ax + 8, 97, R.red[3]);
    A.rect(ax + 9, 114, 2, 2, R.ink[0]); A.px(ax + 10, 114, R.white[4]); A.line(ax + 8, 112, ax + 11, 112, R.hair[0]);   // eye, brow
    A.px(ax + 12, 117, R.skinA[2]); A.rect(ax + 9, 119, 3, 1, R.red[2]);                                             // nose, mouth
    // front arm forward-up with the gold bracer, rising sabre
    seg(A, ax + 6, 130, ax + 19, 124, 6, 5, R.white[2]); seg(A, ax + 19, 124, ax + 30, 118, 5, 5, R.gold[3]); A.line(ax + 19, 122, ax + 30, 116, R.gold[4]);
    A.disc(ax + 32, 117, 2.6, R.skinA[3]);
    blade(A, ax + 33, 115, -0.62, 38, -3, 2, [R.steel[1], R.steel[2], R.steel[4]]);
    A.disc(ax + 33, 116, 1.8, R.gold[4]);
    // --- TOGAKU, the wandering ronin (right, facing left), long blade cutting down ---
    const B = new PB(w, h), bx = 272;
    B.poly([[bx + 2, 124], [bx + 16, 117], [bx + 30, 121], [bx + 46, 112], [bx + 40, 123], [bx + 50, 126], [bx + 30, 128], [bx + 14, 131]], R.white[3]);  // scarf
    B.line(bx + 14, 122, bx + 40, 118, R.white[2]); B.line(bx + 18, 128, bx + 38, 125, R.white[2]);
    B.poly([[bx + 2, 112], [bx + 14, 109], [bx + 26, 114], [bx + 30, 120], [bx + 20, 118], [bx + 8, 118]], R.hair[1]); B.line(bx + 10, 112, bx + 24, 116, R.hair[3]);  // ponytail
    // far arm (behind)
    seg(B, bx + 4, 128, bx - 6, 120, 7, 6, R.indigo[1]); seg(B, bx - 6, 120, bx - 16, 113, 4, 4, R.skinB[2]);
    // back leg
    seg(B, bx + 6, 158, bx + 20, 179, 14, 14, R.grey[2]); seg(B, bx + 20, 179, bx + 30, 195, 14, 16, R.grey[2]);
    B.line(bx + 12, 164, bx + 28, 192, R.grey[1]); B.line(bx + 22, 182, bx + 34, 194, R.grey[3]);
    B.rect(bx + 26, 196, 12, 4, R.straw[2]); B.rect(bx + 27, 194, 8, 2, R.skinB[2]); B.rect(bx + 26, 199, 12, 1, R.straw[0]);
    // front leg bent
    seg(B, bx - 4, 158, bx - 18, 175, 14, 14, R.grey[3]); seg(B, bx - 18, 175, bx - 24, 195, 14, 16, R.grey[3]);
    B.line(bx - 8, 162, bx - 22, 192, R.grey[2]); B.line(bx - 14, 168, bx - 16, 192, R.grey[4]);
    B.rect(bx - 34, 196, 12, 4, R.straw[2]); B.rect(bx - 32, 194, 8, 2, R.skinB[3]); B.rect(bx - 34, 199, 12, 1, R.straw[0]);
    // torso: indigo kimono, white collar, wine obi
    B.poly([[bx - 11, 157], [bx + 10, 157], [bx + 12, 140], [bx + 12, 124], [bx - 13, 124], [bx - 13, 140]], R.indigo[2]);
    B.poly([[bx + 3, 157], [bx + 10, 157], [bx + 12, 140], [bx + 12, 124], [bx + 3, 124]], R.indigo[3]); B.ell(bx + 7, 126, 7, 4, R.indigo[3]); B.ell(bx - 8, 126, 6, 4, R.indigo[2]);
    B.line(bx + 10, 140, bx + 8, 126, R.indigo[4]);
    B.poly([[bx - 6, 124], [bx - 1, 138], [bx + 4, 124]], R.white[3]); B.poly([[bx - 4, 124], [bx - 1, 133], [bx + 2, 124]], R.skinB[2]);
    B.rect(bx - 12, 150, 23, 6, R.red[1]); B.rect(bx - 12, 150, 23, 1, R.red[2]); B.line(bx - 4, 150, bx - 6, 156, R.red[0]);
    B.line(bx - 8, 140, bx - 10, 155, R.indigo[1]); B.line(bx - 2, 140, bx - 3, 150, R.indigo[1]);
    // head under a straw hat, eyes glinting from the shadow
    B.rect(bx - 6, 118, 5, 7, R.skinB[2]);
    B.ell(bx - 4, 115, 6.5, 7.5, R.skinB[3]); B.ell(bx, 117, 3, 5, R.skinB[2]); B.rect(bx - 10, 108, 13, 4, R.skinB[1]);
    B.px(bx - 9, 114, R.white[4]); B.px(bx - 5, 114, R.white[3]); B.line(bx - 10, 112, bx - 4, 113, R.skinB[0]);
    B.px(bx - 11, 117, R.skinB[2]); B.rect(bx - 9, 120, 3, 1, R.skinB[0]); for (const [x, y] of [[bx - 8, 121], [bx - 5, 122], [bx - 3, 121], [bx - 6, 120]]) B.px(x, y, R.skinB[1]);
    B.poly([[bx - 25, 109], [bx - 4, 95], [bx + 17, 109], [bx + 13, 111], [bx - 21, 111]], R.straw[2]);
    B.poly([[bx - 4, 95], [bx + 17, 109], [bx + 13, 111], [bx - 2, 102]], R.straw[3]); B.line(bx - 4, 95, bx + 17, 109, R.straw[4]);
    for (let k = 1; k < 5; k++) { B.line(bx - 4, 96, bx - 25 + k * 8, 110, R.straw[1]); }
    B.rect(bx - 22, 110, 36, 1, R.straw[0]); B.line(bx - 13, 111, bx - 7, 122, R.hair[2]);
    // near arm and the long blade
    seg(B, bx - 4, 128, bx - 15, 125, 8, 7, R.indigo[2]); seg(B, bx - 15, 125, bx - 24, 113, 4, 4, R.skinB[3]);
    B.disc(bx - 25, 112, 2.6, R.skinB[3]); B.disc(bx - 17, 113, 2.4, R.skinB[2]);
    for (let i = 0; i < 14; i++) B.px(bx - 13 - i, 113 - i * 0.2, i % 3 === 0 ? R.white[2] : R.hair[1]);  // wrapped grip
    for (let i = 0; i < 14; i++) B.px(bx - 13 - i, 112 - i * 0.2, i % 3 === 1 ? R.white[3] : R.hair[2]);
    B.ell(bx - 28, 110, 1.6, 3, R.gold[2]);
    blade(B, bx - 30, 110, Math.PI + 0.06, 68, -3, 2, [R.steel[3], R.steel[2], R.steel[4]]);
    // rim light from the moon (top-right) and bold dark outlines
    for (const F of [A, B]) { F.rim(c => mix(c, R.ink[0], 0.35), -1, 1); F.rim(c => mix(c, R.moon[2], 0.35), 1, -1); }
    // ground shadows
    for (const [x, rx] of [[ax - 4, 32], [bx - 2, 34]]) for (let y = GY - 3; y <= GY + 3; y++) for (let x2 = x - rx; x2 <= x + rx; x2++) { const d = ((x2 - x) / rx) ** 2 + ((y - GY) / 3.5) ** 2; if (d < 1 && th(x2, y) < 1.4 - d) pb.px(x2, y, R.ground[0]); }
    // slash trails (behind the bodies): the ronin's cut comes down from above, the dancer's rises from below
    // motion smears: a dithered fan right behind each blade (the ronin cuts down from above, the dancer rises from below)
    function smear(cx, cy, a0, a1, r0, r1, cols) {
      const n = Math.ceil(Math.abs(a1 - a0) * r1 * 2);
      for (let i = 0; i <= n; i++) { const t = i / n, a = a0 + (a1 - a0) * t;
        for (let rr = r0; rr <= r1; rr += 0.5) { const x = Math.round(cx + Math.cos(a) * rr), y = Math.round(cy + Math.sin(a) * rr), q = (rr - r0) / (r1 - r0);
          const dens = (1 - t) * (0.35 + 0.65 * q); if (th(x, y) > dens) continue; pb.px(x, y, t < 0.12 ? cols[2] : t < 0.45 ? cols[1] : cols[0]); } }
    }
    smear(bx - 24, 112, Math.PI + 0.12, Math.PI + 0.62, 24, 76, [R.blue[2], R.blue[3], R.white[4]]);
    smear(ax + 32, 117, -0.6, 0.15, 10, 40, [R.gold[3], R.gold[4], R.gold[5]]);
    pb.draw(A.outline(R.ink[0]));
    pb.draw(B.outline(R.ink[0]));
    // ---------- the slash spark where the blades meet ----------
    const kx0 = 170, ky0 = 105;
    pb.glowD(kx0, ky0, 15, [R.fire[2], R.fire[3]], 0.4);
    for (let i = 0; i < 10; i++) { const a = i / 10 * Math.PI * 2 + 0.2, L = i % 2 ? 9 : 17; for (let k = 2; k < L; k++) { const x = kx0 + Math.cos(a) * k, y = ky0 + Math.sin(a) * k * 0.8; pb.px(x, y, k < L * 0.4 ? R.white[4] : k < L * 0.75 ? R.fire[4] : R.fire[3]); if (k < L * 0.5) pb.px(x + 1, y, R.fire[4]); } }
    pb.disc(kx0, ky0, 4, R.fire[4]); pb.disc(kx0, ky0, 2.5, R.white[4]);
    for (let i = 0; i < 18; i++) { const a = r() * Math.PI * 2, d = 18 + r() * 16; pb.px(kx0 + Math.cos(a) * d, ky0 + Math.sin(a) * d * 0.8, r() < 0.5 ? R.fire[4] : R.fire[5]); }
    // falling petals
    for (let i = 0; i < 60; i++) { const x = r() * w, y = 20 + r() * 170; pb.px(x, y, R.bl[5]); if (r() < 0.5) pb.px(x + 1, y + 1, R.bl[4]); }

    // ---------- HUD (arcade) ----------
    const U = R.ui;
    function big(str, x, y, s) { // chunky outlined digits with a two-tone fill
      const tmp = new PB(w, h); ptext(tmp, str, x, y, R.hp[4], s);
      for (let j = y + Math.round(2.5 * s); j < y + 5 * s; j++) for (let i = x; i < x + ptextW(str, s); i++) if (tmp.get(i, j)) tmp.px(i, j, R.hp[3]);
      for (let i = x; i < x + ptextW(str, s); i++) if (tmp.get(i, y)) tmp.px(i, y, R.hp[5]);
      const o = tmp.outline(U[0], true); pb.draw(o.outline(R.red[1]));
    }
    function hpbar(x, y, ww, fill, dmg, flip) {
      pb.rect(x - 2, y - 2, ww + 4, 12, U[0]); pb.rect(x - 1, y - 1, ww + 2, 10, U[4]); pb.rect(x, y, ww, 8, R.red[1]);
      const f0 = flip ? x + ww - fill : x;
      if (dmg) pb.rect(flip ? f0 - dmg : x + fill, y, dmg, 8, R.red[3]);
      pb.rect(f0, y, fill, 8, R.hp[3]); pb.rect(f0, y, fill, 2, R.hp[4]); pb.rect(f0, y + 6, fill, 2, R.hp[2]); pb.rect(f0, y + 1, fill, 1, R.hp[5]);
      for (let k = x + 16; k < x + ww; k += 16) pb.rect(k, y, 1, 8, mix(R.hp[2], U[0], 0.3));
    }
    hpbar(12, 10, 154, 118, 14, false);
    hpbar(218, 10, 154, 84, 22, true);
    // timer in a crest
    pb.poly([[176, 6], [208, 6], [214, 18], [208, 36], [176, 36], [170, 18]], U[0]); pb.poly([[177, 8], [207, 8], [212, 18], [207, 34], [177, 34], [172, 18]], R.indigo[1]); pb.poly([[177, 8], [207, 8], [212, 18], [172, 18]], R.indigo[2]);
    big('58', 192 - ptextW('58', 3) / 2, 13, 3);
    // names, round pips, player tags
    ptext(pb, 'RENKA', 12, 25, U[6], 1, U[0]); ptext(pb, 'TOGAKU', 372 - ptextW('TOGAKU'), 25, U[6], 1, U[0]);
    ptext(pb, '1P', 12, 32, R.blue[3], 1, U[0]); ptext(pb, '2P', 372 - ptextW('2P'), 32, R.red[3], 1, U[0]);
    for (const [x, won] of [[150, true], [158, false], [226, false], [234, false]]) { pb.poly([[x, 28], [x + 3, 25], [x + 6, 28], [x + 3, 31]], U[0]); pb.poly([[x + 1, 28], [x + 3, 26], [x + 5, 28], [x + 3, 30]], won ? R.red[3] : U[3]); if (won) pb.px(x + 3, 27, R.red[4]); }
    // power gauges and the difficulty line along the bottom
    for (const [x, fill, flip] of [[12, 40, false], [308, 62, true]]) {
      pb.rect(x - 1, 203, 66, 7, U[0]); pb.rect(x, 204, 64, 5, U[2]);
      const f0 = flip ? x + 64 - fill : x; pb.rect(f0, 204, fill, 5, R.blue[2]); pb.rect(f0, 204, fill, 1, R.blue[3]); pb.rect(f0, 208, fill, 1, R.blue[1]);
      ptext(pb, 'POW', flip ? x - 14 : x + 68, 204, R.blue[3], 1, U[0]);
    }
    ptext(pb, 'LEVEL-4', 192 - ptextW('LEVEL-4') / 2, 204, U[6], 1, U[0]);
    // ---------- finish ----------
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
