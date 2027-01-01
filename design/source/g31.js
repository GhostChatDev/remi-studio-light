// 31 2D soulslike — HD pixel art, 480x270 base x4. Deep blue night forest; key light = the ember tree (right, warm),
// cool fill = the moon (top-left). Hero knight with a greatsword faces a pale spirit by a slain beast's ribcage.
GENRES['31'] = {
  draw(ctx) {
    const w = 480, h = 270, r = RNG(3131);
    const R = {
      sky: ['#04060f', '#070c1c', '#0b1428', '#101c36', '#162644', '#1e3254', '#2a4266', '#3a5680'],
      moon: ['#4a6290', '#7890b8', '#b0c4e0', '#e4eef8'],
      far: ['#1a2a4a', '#213454', '#2a4060', '#36506e'],
      mid: ['#070d1c', '#0b1528', '#111f38', '#1a2c4a'],
      bark: ['#08070a', '#140e10', '#221614', '#34201a', '#4a2c20', '#6a3e28'],
      ember: ['#3a0a06', '#6e1a08', '#b0360c', '#e8641a', '#ff9a2e', '#ffd060', '#fff4c0'],
      bone: ['#14141e', '#26242e', '#3e3a44', '#5e5860', '#8a8080', '#b8ac9c', '#e6dcc6'],
      wbone: ['#3a1e16', '#62341e', '#965432', '#cc8a52', '#f2c47e'],
      earth: ['#05070c', '#0a0e16', '#111722', '#19212e', '#232d3e'],
      moss: ['#0a181a', '#102626', '#183834', '#244c42', '#386248'],
      steel: ['#0a0c14', '#161a26', '#262c3a', '#3e4656', '#606a7c', '#929eb0', '#d4dee8'],
      cloth: ['#16060c', '#2e0c16', '#4e1620', '#76242a'],
      leather: ['#140c0c', '#2a1a14', '#46301e'],
      spirit: ['#0a2440', '#13406a', '#1f6e9e', '#3ea6d2', '#84daf0', '#d2fbff'],
      ui: ['#020308', '#070a12', '#101528', '#222a44', '#4e5a7a', '#b8c2d6', '#fff6e4'],
      hp: ['#3a0610', '#7a0e1c', '#c42828', '#ff6a4e'],
      st: ['#1a3010', '#3a6a1a', '#7aaa2a', '#c8e070'],
      gold: ['#5a3a0e', '#a0701a', '#e0b040', '#fff0a0'],
    };
    const PAL = Object.values(R).flat();
    const pb = new PB(w, h);
    const inB = (b, x, y) => x >= 0 && y >= 0 && x < b.w && y < b.h;
    const th = (x, y) => (BAYER[y & 3][x & 3] + 0.5) / 16;
    // light falloff in dithered steps (snapped to the palette at the end)
    function light(buf, cx, cy, rad, col, str, steps = 4, sy = 1, pw = 1.6) {
      for (let y = Math.floor(cy - rad * sy); y <= cy + rad * sy; y++) for (let x = Math.floor(cx - rad); x <= cx + rad; x++) {
        if (!inB(buf, x, y)) continue; const v = buf.d[y * buf.w + x]; if (!v) continue;
        const d = Math.hypot(x + 0.5 - cx, (y + 0.5 - cy) / sy) / rad; if (d >= 1) continue;
        const t = str * Math.pow(1 - d, pw) * steps, k = Math.floor(t + th(x, y) - 0.5);
        if (k <= 0) continue; buf.d[y * buf.w + x] = c32(mix(hex32(v), col, Math.min(1, k / steps) * 0.85));
      }
    }
    // darken toward a colour inside an ellipse (contact / cast shadows)
    function shade(buf, cx, cy, rx, ry, col, t) {
      for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
        if (!inB(buf, x, y)) continue; const d = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2; if (d > 1) continue;
        const v = buf.d[y * buf.w + x]; if (!v) continue; if (th(x, y) > 1.6 * (1 - d) + 0.2) continue;
        buf.d[y * buf.w + x] = c32(mix(hex32(v), col, t));
      }
    }
    const TX = 438, GY = 226; // ember tree x, ground line

    function limb(buf, x, y, ang, len, thick, depth, col, hi, tips) {
      for (let i = 0; i < len; i++) {
        ang += (r() - 0.5) * 0.14; x += Math.cos(ang); y += Math.sin(ang);
        const t = thick * (1 - (i / len) * 0.45);
        if (t >= 2) { buf.disc(x, y, t / 2, col); if (hi) buf.px(x - 0.3 * t, y - t / 2 + 0.5, hi); } else buf.px(x, y, col);
      }
      if (depth > 0) {
        limb(buf, x, y, ang - 0.35 - r() * 0.4, len * 0.68, thick * 0.62, depth - 1, col, hi, tips);
        limb(buf, x, y, ang + 0.3 + r() * 0.4, len * 0.6, thick * 0.55, depth - 1, col, hi, tips);
      } else if (tips) tips.push([x, y]);
    }
    // ---------- sky and moon ----------
    pb.vgrad(0, 0, w, 210, [R.sky[0], R.sky[1], R.sky[2], R.sky[3], R.sky[4], R.sky[5]]);
    pb.vgrad(0, 210, w, 60, [R.sky[5], R.sky[4]]);
    light(pb, 118, 44, 120, R.sky[6], 0.7, 4, 1, 2.2);
    pb.disc(118, 44, 19, R.moon[1]); pb.disc(116, 42, 17, R.moon[2]); pb.disc(113, 39, 10, R.moon[3]);
    for (const [x, y, rr] of [[124, 50, 4], [110, 50, 2.5], [126, 38, 2], [119, 56, 2]]) pb.disc(x, y, rr, R.moon[1]);
    // thin cloud bands across the moon
    for (const [y, x0, x1] of [[50, 70, 190], [56, 90, 230], [30, 150, 260]]) for (let x = x0; x < x1; x++) { pb.px(x, y, R.sky[4]); if ((x & 3) === 0) pb.px(x + 2, y + 1, R.sky[3]); }
    for (let i = 0; i < 40; i++) { const x = r() * w | 0, y = r() * 110 | 0; if (Math.hypot(x - 118, y - 44) > 34) pb.px(x, y, r() < 0.3 ? R.moon[2] : R.sky[6]); }

    // ---------- far gothic cathedral (lightest, low contrast) ----------
    const far = new PB(w, h), fc = R.far[2];
    far.rect(196, 118, 92, 112, fc);
    for (const [x, tw, top] of [[198, 16, 84], [270, 16, 84], [236, 14, 70]]) {
      far.rect(x, top, tw, 150, fc); far.poly([[x - 1, top], [x + tw / 2, top - 36 - (x === 236 ? 18 : 0)], [x + tw + 1, top]], fc);
      far.rect(x + tw / 2, top - 44 - (x === 236 ? 18 : 0), 1, 10, fc);
      for (let k = 0; k < 3; k++) far.poly([[x + 4, top + 14 + k * 22], [x + tw / 2, top + 7 + k * 22], [x + tw - 4, top + 14 + k * 22], [x + tw - 4, top + 22 + k * 22], [x + 4, top + 22 + k * 22]], R.far[1]);
    }
    for (let x = 218; x < 268; x += 10) far.poly([[x, 140], [x + 4, 132], [x + 8, 140], [x + 8, 160], [x, 160]], R.far[1]);
    far.disc(244, 104, 6, R.far[1]); far.px(244, 104, R.far[3]); far.px(243, 103, R.far[3]); // rose window, a faint glint
    for (let x = 196; x < 290; x += 6) far.poly([[x, 118], [x + 3, 112], [x + 6, 118]], fc);
    pb.draw(far);
    // far forest: tapered trunks with a few bare branches (drawn after limb() is defined, see below)
    const ff = new PB(w, h);
    for (const [x, tw, lean] of [[8, 6, 0.02], [62, 4, -0.03], [96, 7, 0.01], [168, 5, 0.04], [214, 4, -0.02], [300, 6, 0.03], [312, 3, -0.04], [372, 5, 0.0], [252, 3, 0.05]]) {
      for (let y = 0; y < 232; y++) { const cx = x + (y - 232) * lean, ww = tw + (y > 210 ? (y - 210) * 0.3 : 0); ff.rect(cx - ww / 2, y, ww, 1, R.far[1]); ff.px(cx - ww / 2, y, R.far[2]); }
      for (let k = 0; k < 3; k++) limb(ff, x + (60 + k * 50 - 232) * lean, 60 + k * 50, r() < 0.5 ? -2.4 : -0.7, 22 + r() * 14, 2.4, 1, R.far[1]);
    }
    pb.draw(ff);
    // mist: thicker toward the ground
    for (let y = 120; y < 232; y++) { const t = Math.pow((y - 120) / 112, 1.4) * 0.5; for (let x = 0; x < w; x++) if (th(x, y) < t) { const v = pb.get(x, y); pb.px(x, y, mix(hex32(v), R.sky[7], 0.35)); } }
    // moon shafts falling down-right
    for (const [x0, wd] of [[96, 22], [150, 12], [186, 30]]) for (let y = 40; y < 232; y++) {
      const x = x0 + (y - 40) * 0.55, fade = 0.34 * (1 - (y - 40) / 200);
      for (let i = 0; i < wd; i++) { const xx = Math.round(x + i), v = pb.get(xx, y); const edge = Math.min(i, wd - 1 - i) / 5; if (v && th(xx, y) < fade * Math.min(1, edge + 0.25)) pb.px(xx, y, mix(hex32(v), R.moon[1], 0.4)); }
    }

    // ---------- mid forest: gnarled dark trunks ----------
    const mid = new PB(w, h);
    for (const [x, tw, ba] of [[34, 18, -1], [128, 11, 1], [336, 9, -1]]) {
      for (let y = 0; y < 236; y++) { const cx = x + Math.sin(y * 0.05 + x) * 2, ww = tw + (y > 200 ? (y - 200) * 0.5 : 0); mid.rect(cx - ww / 2, y, ww, 1, R.mid[1]); mid.px(cx - ww / 2, y, R.mid[2]); mid.px(cx - ww / 2 + 1, y, R.mid[2]); }
      for (let k = 0; k < 3; k++) limb(mid, x, 40 + k * 46, ba < 0 ? -2.6 + k * 0.2 : -0.5 - k * 0.2, 34, tw * 0.45, 2, R.mid[1], R.mid[2]);
      for (let k = 0; k < 6; k++) { const yy = 60 + k * 26; mid.px(x - 1, yy, R.mid[0]); mid.px(x, yy + 1, R.mid[0]); mid.px(x, yy + 2, R.mid[0]); }
    }
    // hanging moss strands from the mid branches
    for (let i = 0; i < 18; i++) { const x = 10 + r() * 360 | 0, y0 = 20 + r() * 80 | 0; if (!mid.get(x, y0)) continue; for (let y = 0; y < 8 + r() * 14; y++) mid.px(x + Math.sin(y * 0.4) * 0.7, y0 + y, R.moss[1]); }
    pb.draw(mid);

    // ---------- the ember tree (key light) ----------
    const tree = new PB(w, h), tips = [];
    for (let y = 20; y < GY + 2; y++) {
      const cx = TX + Math.sin(y * 0.035) * 5, hw = 15 + (y > 176 ? Math.pow(y - 176, 1.5) * 0.11 : 0) + Math.sin(y * 0.3) * 0.6;
      tree.rect(cx - hw, y, hw * 2, 1, R.bark[2]);
      tree.rect(cx - hw, y, 3, 1, R.bark[1]); tree.rect(cx + hw - 6, y, 6, 1, R.bark[3]); tree.rect(cx + hw - 2, y, 2, 1, R.bark[4]);
    }
    // bark ridges
    for (let k = 0; k < 9; k++) { let x = TX - 12 + k * 3 + r() * 2; for (let y = 30; y < GY; y++) { x += (r() - 0.5) * 0.6; if (r() < 0.85) tree.px(x, y, k % 3 === 0 ? R.bark[1] : R.bark[3]); } }
    // flaring roots
    for (const [dx, ang, len] of [[-18, 2.7, 46], [-10, 2.3, 30], [16, 0.5, 36], [6, 1.3, 16]]) limb(tree, TX + dx, GY - 10, ang, len, 8, 1, R.bark[2], R.bark[3]);
    // branches spreading left over the scene and right off-screen
    limb(tree, TX - 6, 64, -2.85, 80, 15, 3, R.bark[2], R.bark[4], tips);
    limb(tree, TX - 4, 44, -2.35, 62, 12, 3, R.bark[2], R.bark[4], tips);
    limb(tree, TX, 30, -1.7, 40, 12, 2, R.bark[2], R.bark[4], tips);
    limb(tree, TX + 6, 40, -0.7, 44, 11, 2, R.bark[2], R.bark[4], tips);
    limb(tree, TX + 8, 96, -0.25, 40, 9, 2, R.bark[2], R.bark[4], tips);
    limb(tree, TX - 8, 104, -3.0, 50, 9, 2, R.bark[2], R.bark[4], tips);
    // glowing cracks in the trunk
    for (const [x0, y0, len] of [[TX - 6, 150, 40], [TX + 4, 110, 30], [TX - 2, 70, 26], [TX + 8, 186, 30]]) {
      let x = x0; for (let y = y0; y < y0 + len; y++) { x += (r() - 0.5) * 1.6; tree.px(x, y, R.ember[3]); if (r() < 0.4) tree.px(x + 1, y, R.ember[4]); if (r() < 0.12) tree.px(x, y, R.ember[5]); }
    }
    tree.ell(TX - 2, 168, 4, 7, R.bark[0]); tree.ell(TX - 2, 169, 2, 4, R.ember[2]); tree.px(TX - 2, 170, R.ember[4]); // glowing hollow
    pb.draw(tree);
    // ember foliage: dense glowing leaf masses on every branch tip (they give off the light, so the core is brightest)
    function foliage(x, y, rad) {
      for (let yy = Math.floor(y - rad); yy <= y + rad; yy++) for (let xx = Math.floor(x - rad * 1.2); xx <= x + rad * 1.2; xx++) {
        const d = Math.hypot((xx + 0.5 - x) / 1.2, yy + 0.5 - y) / rad; if (d > 1) continue;
        if (r() < Math.pow(d, 2.2) * 0.9) continue;
        let k = Math.floor((1 - d) * 3.4 + r() * 1.6 + (y - yy) / rad * 0.6); k = Math.max(1, Math.min(5, k));
        pb.px(xx, yy, R.ember[k]);
      }
      for (let s = 0; s < (rad > 9 ? 2 : 1); s++) { const sx = x + (r() - 0.5) * rad * 1.6; for (let y2 = 0; y2 < 2 + r() * 5; y2++) pb.px(sx, y + rad * 0.6 + y2, y2 % 3 === 0 ? R.ember[4] : R.ember[2]); }
    }
    for (const [x, y] of tips) pb.glowD(x, y, 26, [R.ember[0], R.ember[1]], 0.3, v => v !== c32(R.ember[3]) && v !== c32(R.ember[4]));
    for (const [x, y] of tips) { const rr = 6 + r() * 6; foliage(x, y, rr); foliage(x + (r() - 0.5) * rr * 1.6, y + (r() - 0.3) * rr, rr * 0.65); foliage(x + (r() - 0.5) * rr * 2, y - r() * rr * 0.6, rr * 0.5); }
    for (const [x, y, rr] of [[TX - 20, 30, 20], [TX + 26, 22, 18], [TX - 60, 18, 14], [TX + 10, 56, 12]]) foliage(x, y, rr);
    // ---------- ground ----------
    pb.vgrad(0, GY, w, h - GY, [R.earth[3], R.earth[3], R.earth[2], R.earth[1]]);
    for (let x = 0; x < w; x++) { const y = GY + Math.round(Math.sin(x * 0.07) * 0.8); pb.px(x, y, R.moss[3]); pb.px(x, y + 1, R.moss[2]); if ((x * 7) % 5 === 0) pb.px(x, y + 2, R.moss[1]); }
    // flat stones and pebbles in the soil
    for (let i = 0; i < 30; i++) { const x = r() * w | 0, y = GY + 6 + (r() * 36 | 0), sw = 4 + (r() * 10 | 0); pb.rect(x, y, sw, 2, R.earth[3]); pb.rect(x, y, sw, 1, R.earth[4]); pb.rect(x + 1, y + 2, sw - 1, 1, R.earth[0]); }
    for (let i = 0; i < 6; i++) { let x = r() * 300, y = GY + 4; for (let s = 0; s < 40; s++) { x += 1; y += (r() - 0.4) * 0.8; pb.px(x, y, R.bark[1]); } } // roots in the soil
    // grass tufts along the top
    for (let x = 0; x < w; x += 2) { const hh = 1 + ((x * 37) % 5); if (r() < 0.6) for (let k = 0; k < hh; k++) pb.px(x + (k > 2 ? 1 : 0), GY - k, k < 2 ? R.moss[2] : R.moss[3]); }
    // ember carpet of fallen leaves around the tree
    for (let i = 0; i < 520; i++) {
      const x = TX + (r() - 0.5) * 230, y = GY - 2 + r() * 8, d = Math.abs(x - TX) / 115;
      if (r() > 1 - d) continue; pb.px(x, y, R.ember[d < 0.3 ? (r() < 0.5 ? 5 : 4) : d < 0.6 ? 3 : 2]);
    }
    for (let i = 0; i < 140; i++) { const x = TX + (r() - 0.35) * 100, y = GY - 3 - r() * 10 * (1 - Math.abs(x - TX) / 70); pb.px(x, y, R.ember[r() < 0.4 ? 5 : 4]); } // the glowing heap at the roots

    // old flagstone road along the top of the ground
    for (const [row, y0, hh] of [[0, GY + 2, 5], [1, GY + 8, 6]]) {
      let x = row * -7;
      while (x < w) {
        const sw = 10 + (r() * 10 | 0);
        pb.rect(x + 1, y0, sw - 1, hh, R.earth[3]); pb.rect(x + 1, y0, sw - 1, 1, R.earth[4]); pb.rect(x + 1, y0 + hh - 1, sw - 1, 1, R.earth[1]);
        if (r() < 0.4) pb.line(x + 3 + r() * 6, y0 + 1, x + 5 + r() * 6, y0 + hh - 1, R.earth[1]);
        if (r() < 0.5) for (let k = 0; k < 4; k++) pb.px(x + 1 + r() * sw, y0, R.moss[2 + (r() < 0.3 ? 1 : 0)]);
        x += sw;
      }
    }
    // weathered gravestones and a broken pillar behind the hero (story: others fell here)
    const gs = new PB(w, h);
    for (const [x, gw, gh, tilt] of [[108, 10, 18, -0.12], [134, 8, 13, 0.18], [232, 9, 15, 0.1]]) {
      const pts = []; for (let k = 0; k <= 8; k++) { const a = Math.PI * k / 8; pts.push([x + gw / 2 - Math.cos(a) * gw / 2, GY - gh - Math.sin(a) * gw / 2]); }
      pts.push([x + gw, GY + 1], [x, GY + 1]);
      gs.poly(pts.map(([px, py]) => [px + (GY - py) * tilt, py]), R.mid[3]);
      gs.rect(x + 2 + gh * tilt * 0.5, GY - gh + 3, gw - 4, 1, R.mid[1]); gs.rect(x + gw / 2 - 0.5 + gh * tilt * 0.4, GY - gh + 1, 1, 7, R.mid[1]);
    }
    gs.rect(20, GY - 40, 14, 41, R.mid[2]); gs.rect(18, GY - 44, 18, 5, R.mid[3]); gs.poly([[20, GY - 44], [24, GY - 52], [28, GY - 46], [34, GY - 50], [36, GY - 44]], R.mid[3]);
    for (let y = GY - 38; y < GY; y += 6) gs.rect(20, y, 14, 1, R.mid[1]);
    gs.rim(c => mix(c, R.moon[1], 0.45), 0, -1); gs.rim(c => mix(c, R.moon[0], 0.3), -1, 0);
    pb.draw(gs.outline(R.mid[0]));
    // ---------- warm and cool light on the world ----------
    light(pb, TX - 30, 60, 220, R.ember[2], 0.4, 4, 0.8);
    light(pb, TX - 10, 214, 150, R.ember[3], 0.75, 4, 0.5);

    // ---------- the slain colossus: ribcage, spine, horned skull under the tree ----------
    const bst = new PB(w, h);
    const sp = t => [300 + t * 110, 204 - Math.sin(Math.min(1, t * 1.04) * Math.PI * 0.88 + 0.16) * 62];
    function seg(buf, x1, y1, x2, y2, w1, w2, col) {
      const a = Math.atan2(y2 - y1, x2 - x1), nx = -Math.sin(a), ny = Math.cos(a);
      buf.poly([[x1 + nx * w1 / 2, y1 + ny * w1 / 2], [x2 + nx * w2 / 2, y2 + ny * w2 / 2], [x2 - nx * w2 / 2, y2 - ny * w2 / 2], [x1 - nx * w1 / 2, y1 - ny * w1 / 2]], col);
    }
    // ribs: big arches that bow outward and fan toward the head; far side first (darker), then the near side
    const RIBS = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8];
    for (const side of [1, 0]) RIBS.forEach((t, i) => {
      const [sx0, sy0] = sp(t), len = GY - sy0, bulge = 10 + Math.sin(t * Math.PI) * 12, lean = (t - 0.42) * 26;
      const cut = side ? 1 : (i === 2 ? 0.55 : i === 6 ? 0.72 : 1);
      const pt = u => [sx0 + Math.sin(u * Math.PI * 0.95) * bulge * (side ? 0.7 : 1) + u * lean + side * 7, sy0 + u * len - side * 3];
      let [px0, py0] = pt(0);
      for (let u = 0.04; u <= cut + 0.001; u += 0.04) {
        const [x1, y1] = pt(u), tw = 4.4 - u * 2.2;
        if (side) seg(bst, px0, py0, x1, y1, tw, tw, R.bone[2]);
        else { seg(bst, px0, py0, x1, y1, tw, tw, R.bone[4]); seg(bst, px0 + 1, py0, x1 + 1, y1, 1.2, 1.2, R.bone[5]); seg(bst, px0 - tw / 2 + 0.6, py0, x1 - tw / 2 + 0.6, y1, 1, 1, R.bone[3]); }
        px0 = x1; py0 = y1;
      }
      if (!side && cut < 1) { bst.px(px0 + 1, py0 + 1, R.bone[5]); bst.px(px0 - 1, py0 + 2, R.bone[4]); bst.rect(px0 + 3, GY - 2, 4, 2, R.bone[3]); bst.px(px0 + 4, GY - 2, R.bone[5]); } // snapped rib end + the broken piece on the ground
    });
    // spine: vertebrae with dorsal spikes
    for (let t = -0.02; t <= 1.02; t += 0.03) { const [x, y] = sp(t); bst.disc(x, y, 3.8, R.bone[4]); bst.px(x - 1, y - 3, R.bone[5]); bst.px(x, y - 3, R.bone[5]); bst.px(x + 1, y + 3, R.bone[2]); }
    for (let t = 0.04; t <= 0.96; t += 0.075) { const [x, y] = sp(t), L = 8 + Math.sin(t * Math.PI) * 7; seg(bst, x, y - 2, x - 5, y - L, 3, 1, R.bone[4]); bst.line(x - 1, y - 3, x - 5, y - L + 1, R.bone[5]); }
    // tail trailing to the ground
    for (let k = 0; k < 14; k++) { const x = 298 - k * 4, y = 204 + k * 1.4 + Math.sin(k * 0.5) * 1.5, rr = 3 - k * 0.15; bst.disc(x, y, Math.max(1, rr), R.bone[4]); bst.px(x - 1, y - 1, R.bone[5]); }
    // neck down to the skull
    for (let k = 0; k < 6; k++) { const x = 410 + k * 1.6, y = 192 + k * 2.6; bst.disc(x, y, 3.4, R.bone[4]); bst.px(x, y - 2, R.bone[5]); }
    // horned skull, snout to the right, jaw fallen open on the ground
    const kx = 420, ky = 210;
    seg(bst, kx - 6, ky - 8, kx - 18, ky - 30, 6, 4, R.bone[3]); seg(bst, kx - 18, ky - 30, kx - 30, ky - 46, 4, 2, R.bone[3]); seg(bst, kx - 30, ky - 46, kx - 36, ky - 50, 2, 1, R.bone[3]); // far horn
    bst.ell(kx, ky, 15, 11, R.bone[4]); bst.ell(kx - 2, ky - 3, 11, 7, R.bone[5]);
    bst.poly([[kx + 8, ky - 8], [kx + 34, ky - 1], [kx + 36, ky + 5], [kx + 32, ky + 8], [kx + 6, ky + 8]], R.bone[4]);
    bst.poly([[kx + 8, ky - 8], [kx + 34, ky - 1], [kx + 30, ky + 1], [kx + 8, ky - 4]], R.bone[5]);
    bst.ell(kx + 4, ky - 2, 4.5, 4, R.bone[0]); bst.px(kx + 4, ky - 2, R.ember[3]); bst.px(kx + 5, ky - 2, R.ember[4]); // socket with a spark of light
    bst.ell(kx + 31, ky + 1, 2, 1.5, R.bone[0]);
    for (let x = kx + 8; x < kx + 32; x += 3) bst.poly([[x, ky + 8], [x + 2, ky + 8], [x + 1, ky + 12]], R.bone[5]);       // upper teeth
    bst.poly([[kx - 2, ky + 10], [kx + 34, ky + 14], [kx + 36, ky + 16], [kx - 2, ky + 16]], R.bone[3]);                    // fallen jaw
    for (let x = kx + 6; x < kx + 32; x += 3) bst.poly([[x, ky + 13], [x + 2, ky + 13], [x + 1, ky + 10]], R.bone[5]);
    bst.line(kx - 8, ky + 2, kx + 2, ky + 6, R.bone[2]); bst.line(kx + 14, ky - 5, kx + 20, ky + 2, R.bone[2]);          // cracks
    seg(bst, kx - 4, ky - 9, kx - 14, ky - 32, 7, 5, R.bone[4]); seg(bst, kx - 14, ky - 32, kx - 26, ky - 50, 5, 3, R.bone[4]); seg(bst, kx - 26, ky - 50, kx - 34, ky - 56, 3, 1, R.bone[4]); // near horn
    for (let k = 0; k < 6; k++) { const t = k / 6, x = kx - 5 - t * 26, y = ky - 12 - t * 40; bst.rect(x - 2, y, 4, 1, R.bone[3]); bst.px(x + 1, y - 1, R.bone[5]); }
    // light: warm from the tree (right), cool moon on the top edges
    light(bst, TX - 6, 200, 150, R.ember[4], 0.85, 4, 0.7, 1.2);
    bst.rim(c => mix(c, R.moon[2], 0.35), 0, -1);
    const bstO = bst.outline(c => mix(hex32(c), R.earth[0], 0.75));
    shade(pb, 360, GY + 1, 80, 4, R.earth[0], 0.6);
    pb.draw(bstO);
    // fallen embers resting on the bones and in the ribcage
    for (let i = 0; i < 70; i++) { const t = r(), [x, y] = sp(t); pb.px(x + (r() - 0.5) * 6, y - 3 - r() * 2, R.ember[r() < 0.5 ? 4 : 3]); }
    for (let i = 0; i < 50; i++) pb.px(kx - 14 + r() * 50, ky - 6 - r() * 6 * (1 - r()), R.ember[r() < 0.3 ? 5 : 4]);

    // ---------- rest point: a sword in an ash mound with a small flame (the checkpoint) ----------
    const cpx = 72;
    pb.ell(cpx, GY + 1, 15, 4, R.bone[2]); pb.ell(cpx, GY - 1, 10, 3, R.bone[3]); pb.ell(cpx - 2, GY - 2, 5, 1.5, R.bone[4]);
    for (const dx of [-16, -10, 9, 15]) { pb.ell(cpx + dx, GY + 1, 2.5, 2, R.earth[4]); pb.px(cpx + dx - 1, GY, R.bone[4]); }
    pb.rect(cpx - 1, GY - 28, 3, 26, R.steel[3]); pb.rect(cpx - 1, GY - 28, 1, 26, R.steel[5]); pb.px(cpx, GY - 3, R.steel[2]);
    pb.rect(cpx - 6, GY - 30, 13, 2, R.gold[1]); pb.rect(cpx - 6, GY - 30, 13, 1, R.gold[2]);
    pb.rect(cpx, GY - 37, 2, 7, R.leather[2]); pb.disc(cpx + 1, GY - 38, 1.6, R.gold[2]);
    pb.poly([[cpx - 6, GY - 1], [cpx - 4, GY - 12], [cpx - 1, GY - 7], [cpx + 1, GY - 18], [cpx + 3, GY - 9], [cpx + 6, GY - 13], [cpx + 7, GY - 1]], R.ember[3]);
    pb.poly([[cpx - 3, GY - 1], [cpx - 1, GY - 8], [cpx + 1, GY - 12], [cpx + 3, GY - 6], [cpx + 4, GY - 1]], R.ember[5]);
    pb.rect(cpx - 1, GY - 4, 3, 3, R.ember[6]);
    light(pb, cpx, GY - 10, 48, R.ember[3], 0.75, 4, 0.8);

    // ---------- actors ----------
    const hx = 180, hy = GY, sx = 286;
    const act = new PB(w, h);
    // cape, tattered, blowing back
    act.poly([[hx - 3, hy - 53], [hx - 14, hy - 49], [hx - 26, hy - 38], [hx - 35, hy - 24], [hx - 31, hy - 25], [hx - 30, hy - 15], [hx - 24, hy - 21], [hx - 20, hy - 11], [hx - 15, hy - 19], [hx - 10, hy - 14], [hx - 6, hy - 26]], R.cloth[2]);
    act.poly([[hx - 14, hy - 49], [hx - 26, hy - 38], [hx - 22, hy - 39], [hx - 12, hy - 46]], R.cloth[3]);
    act.line(hx - 12, hy - 44, hx - 24, hy - 22, R.cloth[1]); act.line(hx - 8, hy - 42, hx - 14, hy - 20, R.cloth[1]); act.line(hx - 18, hy - 44, hx - 30, hy - 26, R.cloth[1]);
    // back leg
    seg(act, hx - 3, hy - 30, hx - 10, hy - 16, 7, 6, R.steel[2]); seg(act, hx - 10, hy - 16, hx - 16, hy - 4, 6, 5, R.steel[2]);
    act.rect(hx - 22, hy - 4, 10, 4, R.steel[1]); act.rect(hx - 22, hy - 4, 10, 1, R.steel[3]);
    // front leg
    seg(act, hx + 3, hy - 30, hx + 10, hy - 17, 7, 6, R.steel[3]); seg(act, hx + 10, hy - 17, hx + 12, hy - 4, 6, 5, R.steel[3]);
    act.line(hx + 12, hy - 14, hx + 13, hy - 5, R.steel[4]);
    act.disc(hx + 10, hy - 17, 3, R.steel[4]); act.px(hx + 9, hy - 18, R.steel[6]);
    act.rect(hx + 9, hy - 4, 11, 4, R.steel[2]); act.rect(hx + 9, hy - 4, 11, 1, R.steel[4]); act.px(hx + 19, hy - 2, R.steel[1]);
    // mail skirt and tabard
    act.poly([[hx - 9, hy - 39], [hx + 9, hy - 39], [hx + 12, hy - 25], [hx - 12, hy - 25]], R.steel[2]);
    for (let y = hy - 37; y < hy - 25; y += 2) for (let x = hx - 10; x < hx + 11; x += 2) act.px(x + ((y >> 1) & 1), y, R.steel[1]);
    act.poly([[hx - 3, hy - 39], [hx + 4, hy - 39], [hx + 6, hy - 23], [hx + 4, hy - 25], [hx + 2, hy - 22], [hx, hy - 25], [hx - 2, hy - 23]], R.cloth[2]);
    act.line(hx + 4, hy - 38, hx + 6, hy - 24, R.cloth[3]);
    // breastplate
    act.poly([[hx - 9, hy - 53], [hx + 7, hy - 53], [hx + 11, hy - 47], [hx + 9, hy - 39], [hx - 9, hy - 39]], R.steel[3]);
    act.poly([[hx + 2, hy - 53], [hx + 7, hy - 53], [hx + 11, hy - 47], [hx + 9, hy - 39], [hx + 4, hy - 39]], R.steel[4]);
    act.line(hx + 2, hy - 52, hx + 3, hy - 40, R.steel[2]); act.px(hx + 6, hy - 50, R.steel[6]); act.px(hx + 7, hy - 49, R.steel[5]);
    act.rect(hx - 9, hy - 40, 19, 2, R.leather[1]); act.rect(hx + 1, hy - 40, 3, 2, R.gold[2]);
    act.rect(hx - 4, hy - 56, 9, 4, R.steel[2]);
    // back pauldron and back arm
    act.ell(hx - 6, hy - 50, 6, 5, R.steel[2]); act.ell(hx - 7, hy - 51, 4, 2.5, R.steel[3]);
    seg(act, hx - 3, hy - 48, hx + 6, hy - 39, 4, 4, R.steel[2]); seg(act, hx + 6, hy - 39, hx + 14, hy - 36, 4, 4, R.steel[2]);
    // helmet: rounded great helm, visor slit, crest, a dark red plume trailing back
    act.poly([[hx - 4, hy - 67], [hx - 12, hy - 66], [hx - 22, hy - 60], [hx - 18, hy - 60], [hx - 24, hy - 54], [hx - 14, hy - 58], [hx - 6, hy - 62]], R.cloth[2]);
    act.line(hx - 6, hy - 66, hx - 20, hy - 60, R.cloth[3]);
    act.ell(hx + 1, hy - 61, 6.5, 7, R.steel[3]); act.ell(hx + 3, hy - 62, 4, 5, R.steel[4]); act.ell(hx - 1, hy - 64, 2, 2, R.steel[5]);
    act.rect(hx - 1, hy - 69, 5, 2, R.steel[5]); act.px(hx + 1, hy - 70, R.steel[6]);
    act.rect(hx + 2, hy - 62, 6, 2, R.steel[0]); act.px(hx + 6, hy - 62, R.ember[4]);   // visor slit, an eye's glint
    for (let k = 0; k < 3; k++) act.px(hx + 5, hy - 58 + k, R.steel[1]);
    act.rect(hx - 5, hy - 55, 11, 2, R.steel[2]);
    // front pauldron and arm to the hilt
    act.ell(hx + 7, hy - 50, 7, 6, R.steel[3]); act.ell(hx + 8, hy - 52, 5, 3, R.steel[4]); act.px(hx + 9, hy - 54, R.steel[6]);
    act.ell(hx + 8, hy - 45, 6, 2.5, R.steel[3]); act.line(hx + 3, hy - 45, hx + 13, hy - 45, R.steel[2]);
    seg(act, hx + 8, hy - 46, hx + 13, hy - 39, 5, 5, R.steel[3]); seg(act, hx + 13, hy - 39, hx + 18, hy - 37, 5, 4, R.steel[4]);
    // greatsword in a forward guard
    const ba = -0.62, bdx = Math.cos(ba), bdy = Math.sin(ba), gx = hx + 21, gy = hy - 43, BL = 58;
    seg(act, hx + 11, hy - 32, gx, gy, 2.4, 2.4, R.leather[2]); act.disc(hx + 10, hy - 31, 1.8, R.gold[2]);
    act.rect(hx + 14, hy - 39, 5, 4, R.leather[1]); act.px(hx + 15, hy - 39, R.steel[4]);                  // gauntlets on the grip
    seg(act, gx - bdy * -7, gy + bdx * -7, gx + bdy * -7 * -1, gy - bdx * -7 * -1, 2.4, 2.4, R.gold[1]);
    seg(act, gx + bdy * 7, gy - bdx * 7, gx - bdy * 7, gy + bdx * 7, 2.6, 2.6, R.gold[1]); act.px(gx + bdy * 6, gy - bdx * 6, R.gold[3]);
    for (let i = 1; i < BL; i++) {
      const x = gx + bdx * i, y = gy + bdy * i, wd = i < BL - 8 ? 2.6 : 2.6 * (BL - i) / 8;
      for (let k = -wd; k <= wd; k += 0.5) { const px = x - bdy * k, py = y + bdx * k; act.px(px, py, k < -wd + 1 ? R.steel[6] : k > wd - 1 ? R.steel[3] : R.steel[4]); }
      if (i < BL - 14) act.px(x, y, R.steel[2]);
    }
    // ---- pale spirit enemy ----
    const spb = new PB(w, h);
    // spectral glaive raised behind
    spb.line(sx + 6, 206, sx + 20, 126, R.spirit[3]); spb.line(sx + 7, 206, sx + 21, 126, R.spirit[2]);
    spb.poly([[sx + 22, 124], [sx + 12, 119], [sx, 120], [sx - 10, 127], [sx - 15, 136], [sx - 6, 130], [sx + 4, 127], [sx + 13, 128], [sx + 21, 132]], R.spirit[3]);
    spb.poly([[sx + 22, 124], [sx + 12, 119], [sx, 120], [sx - 10, 127], [sx - 15, 136], [sx - 9, 128], [sx + 1, 123], [sx + 12, 122]], R.spirit[5]);
    spb.disc(sx + 21, 126, 2, R.spirit[4]);
    // robe
    spb.poly([[sx - 9, 162], [sx + 9, 162], [sx + 13, 180], [sx + 11, 196], [sx + 5, 206], [sx + 12, 214], [sx + 3, 211], [sx - 1, 220], [sx - 4, 208], [sx - 10, 214], [sx - 8, 200], [sx - 13, 182]], R.spirit[2]);
    spb.poly([[sx - 9, 162], [sx - 2, 162], [sx - 5, 186], [sx - 8, 200], [sx - 13, 182]], R.spirit[3]);
    spb.line(sx, 168, sx - 2, 204, R.spirit[1]); spb.line(sx + 5, 168, sx + 6, 200, R.spirit[1]); spb.line(sx - 6, 172, sx - 7, 196, R.spirit[4]);
    // hood with a dark hollow and two cold eyes, facing the hero
    spb.ell(sx, 155, 9, 10, R.spirit[3]); spb.ell(sx + 2, 151, 6, 5, R.spirit[4]); spb.poly([[sx + 4, 146], [sx + 14, 140], [sx + 8, 152]], R.spirit[3]);
    spb.ell(sx - 3, 158, 5, 6, R.spirit[0]); spb.rect(sx - 6, 157, 2, 1, R.spirit[5]); spb.rect(sx - 2, 157, 2, 1, R.spirit[5]);
    // reaching arm with long claws
    seg(spb, sx - 7, 166, sx - 18, 173, 4, 3, R.spirit[3]); seg(spb, sx - 18, 173, sx - 26, 168, 3, 2, R.spirit[4]);
    for (const [ex, ey] of [[-35, 162], [-36, 167], [-34, 172]]) spb.line(sx - 26, 168, sx + ex, ey, R.spirit[5]);
    seg(spb, sx + 8, 166, sx + 16, 172, 4, 3, R.spirit[2]); seg(spb, sx + 16, 172, sx + 15, 160, 3, 2, R.spirit[3]);
    const spO = spb.outline(R.spirit[1]);
    // soft dithered halo first, then the body; the hem fades through a checkerboard
    pb.glowD(sx - 2, 176, 46, [R.spirit[0], R.spirit[1], R.spirit[2]], 0.45);
    light(pb, sx, GY, 40, R.spirit[2], 0.6, 3, 0.25);
    for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { const v = spO.d[j * w + i]; if (!v) continue; if (j > 204 && ((i + j) & 1)) continue; if (j > 214 && ((i + j) & 3)) continue; pb.d[j * w + i] = v; }
    // trailing wisps
    for (let k = 0; k < 4; k++) for (let i = 0; i < 26; i++) { const x = sx + 6 + i, y = 196 + k * 5 + Math.sin(i * 0.35 + k) * 2; if ((i + k) % 2 === 0) pb.px(x, y, i < 12 ? R.spirit[4] : R.spirit[2]); }
    // hero rim lights: warm from the tree (right), cool moon from above, then a dark outline
    act.rim(c => mix(c, R.ember[4], 0.55), 1, 0);
    act.rim(c => mix(c, R.moon[2], 0.35), 0, -1);
    const actO = act.outline(c => mix(hex32(c), '#020308', 0.75));
    shade(pb, hx - 2, hy + 1, 26, 3, R.earth[0], 0.7); shade(pb, hx - 2, hy, 14, 1.5, '#000000', 0.6);
    pb.draw(actO);
    // a cold blue sheen on the blade facing the spirit
    for (let i = BL - 20; i < BL - 2; i += 2) pb.px(gx + bdx * i, gy + bdy * i - 2, R.spirit[4]);
    // ---------- particles: embers drifting left on the wind, spirit motes ----------
    const emb = [];
    for (let i = 0; i < 150; i++) {
      const x = 120 + Math.pow(r(), 0.7) * 360, y = 10 + r() * 230;
      if (x > hx - 30 && x < hx + 30 && y > hy - 75 && y < hy) continue;
      if (x > sx - 46 && x < sx + 26 && y > 112 && y < 222) continue;
      emb.push([x, y]);
    }
    for (const [x, y] of emb.slice(0, 14)) pb.glowD(x, y, 5, [R.ember[1], R.ember[2]], 0.5);
    emb.forEach(([x, y], i) => {
      if (i < 14) { pb.rect(x, y, 2, 2, R.ember[4]); pb.px(x, y, R.ember[6]); pb.px(x + 2, y + 1, R.ember[2]); pb.px(x + 3, y + 1, R.ember[1]); } // big ones with a short trail
      else pb.px(x, y, i % 3 ? R.ember[4] : R.ember[5]);
    });
    for (let i = 0; i < 26; i++) { const a = r() * 6.28, d = 14 + r() * 30; pb.px(sx + Math.cos(a) * d, 180 + Math.sin(a) * d * 1.2, r() < 0.5 ? R.spirit[4] : R.spirit[5]); }
    // sparks where the blade tip points
    for (let i = 0; i < 6; i++) pb.px(gx + bdx * (BL + 2 + r() * 6), gy + bdy * (BL + 2) + (r() - 0.5) * 8, R.spirit[5]);

    // ---------- foreground (darkest plane, partly out of frame) ----------
    const fg = '#020308', fg2 = R.mid[0];
    // drooping branch, top-left
    limb(pb, -4, 4, 0.12, 40, 7, 1, fg, null);
    for (let i = 0; i < 30; i++) { const x = r() * 70, y = 4 + x * 0.16 + r() * 14; pb.poly([[x, y], [x + 2, y + 4 + r() * 3], [x - 1, y + 3]], r() < 0.2 ? fg2 : fg); }
    // ferns and tall grass along the bottom
    for (let x = -4; x < w; x += 3) {
      const hh = 6 + ((x * 53) % 13) + (x < 110 || x > 380 ? 8 : 0);
      if (x > 140 && x < 360 && hh < 16) continue;
      const lean = ((x * 17) % 7 - 3) * 0.6;
      for (let k = 0; k < hh; k++) { pb.px(x + lean * k / hh * 3, h - 1 - k, fg); pb.px(x + 1 + lean * k / hh * 3, h - 1 - k, k < hh - 2 ? fg : fg2); }
    }
    pb.ell(20, h + 4, 40, 16, fg); pb.ell(450, h + 6, 50, 18, fg); pb.ell(440, h - 8, 4, 2, fg2);

    // ---------- HUD (minimal, iron and bone) ----------
    const U = R.ui;
    function frame(x, y, ww, hh) { pb.rect(x, y, ww, hh, U[0]); pb.rect(x + 1, y + 1, ww - 2, hh - 2, U[2]); pb.rect(x + 1, y + 1, ww - 2, 1, U[3]); pb.rect(x + 1, y + hh - 2, ww - 2, 1, U[1]); }
    function bar(x, y, ww, hh, fill, ramp, lost) {
      pb.rect(x - 1, y - 1, ww + 2, hh + 2, U[0]); pb.rect(x, y, ww, hh, U[1]);
      if (lost) pb.rect(x + fill, y, lost, hh, R.gold[1]);
      pb.rect(x, y, fill, hh, ramp[2]); pb.rect(x, y, fill, 1, ramp[3]); pb.rect(x, y + hh - 1, fill, 1, ramp[1]);
      pb.rect(x + ww + 1, y - 1, 1, hh + 2, U[4]);
    }
    // emblem + health + stamina, top-left
    const ex = 10, ey = 10;
    pb.poly([[ex, ey + 7], [ex + 7, ey], [ex + 14, ey + 7], [ex + 7, ey + 14]], U[0]);
    pb.poly([[ex + 1, ey + 7], [ex + 7, ey + 1], [ex + 13, ey + 7], [ex + 7, ey + 13]], U[4]);
    pb.poly([[ex + 3, ey + 7], [ex + 7, ey + 3], [ex + 11, ey + 7], [ex + 7, ey + 11]], R.ember[3]); pb.px(ex + 6, ey + 6, R.ember[6]); pb.px(ex + 7, ey + 5, R.ember[5]);
    bar(28, 10, 132, 5, 98, R.hp, 12);
    bar(28, 19, 96, 3, 64, R.st);
    // healing flasks + equipped weapon, bottom-left
    frame(10, 232, 26, 28);
    pb.rect(21, 237, 4, 3, R.leather[2]); pb.rect(20, 240, 6, 2, R.bone[4]);
    pb.ell(23, 249, 7, 7, U[0]); pb.ell(23, 249, 6, 6, R.bone[3]); pb.ell(23, 250, 5, 4.5, R.ember[3]); pb.rect(18, 248, 10, 1, R.ember[4]); pb.px(20, 246, R.bone[6]); pb.px(21, 251, R.ember[5]);
    ptext(pb, '3', 30, 253, U[6], 1, U[0]);
    frame(38, 238, 20, 22);
    pb.line(42, 256, 54, 242, R.steel[5]); pb.line(43, 256, 55, 242, R.steel[4]); pb.line(42, 250, 47, 255, R.gold[2]); pb.px(41, 257, R.gold[2]);
    // boss bar, bottom-centre
    ptext(pb, 'THE PALE WARDEN', 130, 241, U[5], 1, U[0]);
    bar(130, 250, 220, 4, 188, R.hp);
    pb.px(129, 252, U[4]);
    // soul-currency counter, bottom-right
    frame(380, 240, 84, 20);
    pb.poly([[389, 256], [385, 250], [389, 243], [390, 247], [393, 245], [393, 251]], R.ember[3]); pb.poly([[389, 255], [387, 251], [389, 247], [391, 251]], R.ember[5]); pb.px(389, 253, R.ember[6]);
    ptext(pb, '18260', 400, 245, U[6], 2, U[0]);

    // ---------- finish ----------
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  }
};
