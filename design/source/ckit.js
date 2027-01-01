// ckit.js: character kit for the c01..c03 sheets (owned by the character-sheet artist; loaded at runtime by c01-c03).
// Honest pixel art: every character is drawn into its own PB with flat colours, auto cel-shading from part masks
// (light from the top-left), inner lines where parts overlap, and a selective dark outline.
window.CKIT = true;

// hue-shifted 3-step ramp: shadow toward purple-blue, light toward warm yellow
function ckRamp(base, sh = 0.45, li = 0.34) {
  return [mix(mix(base, '#2a1850', sh), '#000000', 0.14), base, mix(base, '#fff2c8', li)];
}
function ckDark(c, t = 0.62) { return mix(mix(c, '#1a0f2a', t), '#000000', 0.28); }
function ckCap(m, x1, y1, x2, y2, r1, r2 = r1, col = '#ffffff') {
  const n = Math.max(2, Math.ceil(Math.hypot(x2 - x1, y2 - y1) * 2));
  for (let i = 0; i <= n; i++) { const t = i / n, r = r1 + (r2 - r1) * t; m.ell(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t, r, r, col); }
}
function ckThick(m, x1, y1, x2, y2, th, col = '#ffffff') { // thick hard line (th pixels)
  const n = Math.max(1, Math.ceil(Math.hypot(x2 - x1, y2 - y1)));
  for (let i = 0; i <= n; i++) { const t = i / n; m.rect(Math.round(x1 + (x2 - x1) * t - (th - 1) / 2), Math.round(y1 + (y2 - y1) * t - (th - 1) / 2), th, th, col); }
}

class CKChar {
  constructor(w, h) { this.w = w; this.h = h; this.pb = new PB(w, h); }
  mask(draw) { const m = new PB(this.w, this.h); draw(m, '#ffffff'); return m; }
  // draw a shaded part. ramp = [shadow, base, light]. o.sw = shadow width on the right, o.noLine, o.line, o.flat
  part(draw, ramp, o = {}) {
    const m = typeof draw === 'function' ? this.mask(draw) : draw;
    if (o.cut) { const c = this.mask(o.cut); for (let i = 0; i < m.d.length; i++) if (c.d[i]) m.d[i] = 0; }
    if (o.keep) { const c = this.mask(o.keep); for (let i = 0; i < m.d.length; i++) if (!c.d[i]) m.d[i] = 0; }
    const Wd = this.w, Hd = this.h, d = m.d, pb = this.pb;
    const inn = (x, y) => x >= 0 && y >= 0 && x < Wd && y < Hd && d[y * Wd + x] !== 0;
    const sw = o.sw ?? 1, line = o.line === undefined ? ckDark(ramp[0]) : o.line;
    const out = [];
    for (let y = 0; y < Hd; y++) for (let x = 0; x < Wd; x++) {
      if (!d[y * Wd + x]) continue;
      let col = ramp[1];
      if (!o.flat) {
        let S = !o.noBottom && !inn(x, y + 1);
        for (let k = 1; k <= sw; k++) if (!inn(x + k, y)) S = true;
        const L = !inn(x - 1, y) || (!o.noTop && !inn(x, y - 1));
        if (S) col = ramp[0]; else if (L && ramp[2]) col = ramp[2];
      }
      if (line && !o.noLine) for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) if (!inn(x + dx, y + dy) && pb.get(x + dx, y + dy)) { col = line; break; }
      out.push(x, y, col);
    }
    for (let i = 0; i < out.length; i += 3) pb.px(out[i], out[i + 1], out[i + 2]);
    return m;
  }
  px(x, y, c) { this.pb.px(x, y, c); }
  finish(outlineFn) {
    const f = outlineFn || (v => ckDark(hex32(v), 0.7));
    return this.pb.outline(f);
  }
}

// ---------------------------------------------------------------------------------------------------------
// Full-body front character. spec fields (all optional except skin/top):
//  T (height, 76 default), skin, hair {ramp, style, fringe}, iris, brow, mouth, head {type,...}, mask, beard, ears,
//  top {ramp, sleeves}, coat {ramp, len}, legs {kind, ramp, len}, boots {ramp, h}, belt, buckle, cape, scarf,
//  gloves, pauldrons, apron, pack, hl/hr (hand offsets), stance, back(c,J), item(c,J), front(c,J)
function ckJoints(s, w, h) {
  const T = s.T || 76, k = T / 76, gy = h - 3, cx = Math.floor(w / 2);
  const Y = v => Math.round(gy - (80 - v) * k), R = v => Math.max(1, Math.round(v * k));
  const J = {
    k, T, gy, cx, w, h, R,
    hy: Y(17 + (s.headDy || 0)), hrx: R(7), hry: R(8),
    chin: Y(25), sy: Y(28), wy: Y(44), hipY: Y(48), knee: Y(61), ankle: Y(72), foot: gy - 1,
    shW: R(s.broad ? 11 : 9), waW: R(s.broad ? 8 : 6), hipW: R(s.broad ? 8 : 7),
  };
  J.hry = Math.max(J.hrx + 1, J.hry);
  const st = (s.stance ?? 4) * k;
  J.footL = cx - st - 1; J.footR = cx + st;
  const hl = s.hl || [0, 0], hr = s.hr || [0, 0];
  J.handL = [cx - J.shW - R(3) + hl[0] * k, J.wy + R(2) + hl[1] * k];
  J.handR = [cx + J.shW + R(2) + hr[0] * k, J.wy + R(2) + hr[1] * k];
  J.shL = [cx - J.shW + R(1), J.sy + R(2)]; J.shR = [cx + J.shW - R(1), J.sy + R(2)];
  const elbow = (sh, hd, side) => { const mx = (sh[0] + hd[0]) / 2, my = (sh[1] + hd[1]) / 2; return [mx + side * R(2), my]; };
  J.elL = s.elL ? [J.cx + s.elL[0] * k, J.sy + s.elL[1] * k] : elbow(J.shL, J.handL, -1);
  J.elR = s.elR ? [J.cx + s.elR[0] * k, J.sy + s.elR[1] * k] : elbow(J.shR, J.handR, 1);
  return J;
}

function ckFigure(s, w = 64, h = 84) {
  const c = new CKChar(w, h), J = ckJoints(s, w, h), { cx, hy, hrx, hry, R } = J;
  c.J = J;
  const skin = s.skin, top = s.top.ramp;
  const hairR = s.hair ? s.hair.ramp : null;
  // 0. things behind the body
  if (s.cape) c.part(m => m.poly([[cx - J.shW + 1, J.sy], [cx + J.shW - 1, J.sy], [cx + J.shW + R(4) + (s.cape.flare || 0), J.sy + (s.cape.len || R(44))], [cx - J.shW - R(4) - (s.cape.flare || 0), J.sy + (s.cape.len || R(44)) - R(2)]], '#fff'), s.cape.ramp, { sw: 2 });
  if (s.pack) c.part(m => { m.rect(cx - J.shW - R(1), J.sy - R(2), J.shW * 2 + R(2), R(16), '#fff'); m.ell(cx, J.sy - R(3), J.shW, R(4), '#fff'); }, s.pack, { sw: 2 });
  if (s.hair && /long|braids|wild/.test(s.hair.style)) {
    const len = s.hair.len ?? R(26);
    c.part(m => { m.ell(cx, hy, hrx + R(2), hry, '#fff'); m.poly([[cx - hrx - R(2), hy], [cx + hrx + R(2), hy], [cx + hrx + R(3), hy + len], [cx - hrx - R(3), hy + len]], '#fff'); }, [ckDark(hairR[0], 0.25), hairR[0], hairR[1]], { sw: 2 });
  }
  if (s.hair && s.hair.style === 'pony') c.part(m => { ckCap(m, cx + hrx - 1, hy - R(3), cx + hrx + R(4), hy + R(10), R(3), R(1.5)); }, hairR, { sw: 1 });
  if (s.back) s.back(c, J);
  // 1. legs
  const L = s.legs || { kind: 'pants', ramp: ckRamp('#4a4a5a') };
  const bootR = (s.boots && s.boots.ramp) || ckRamp('#5a3a2a');
  const bootTop = J.foot - R((s.boots && s.boots.h) || 8);
  const legRamp = L.kind === 'pants' || L.kind === 'robe' || L.kind === 'dress' ? L.ramp : (L.skinLegs ? skin : (L.tights || skin));
  const legFill = (m, side) => { const hx = cx + side * R(3.5) - (side > 0 ? 0 : 1), fx = side < 0 ? J.footL : J.footR; ckCap(m, hx, J.hipY, (hx + fx) / 2 + side * 0.5, J.knee, R(3.6), R(3)); ckCap(m, (hx + fx) / 2 + side * 0.5, J.knee, fx, J.ankle, R(3), R(2.4)); };
  c.part(m => legFill(m, -1), legRamp, { sw: 1 });
  c.part(m => legFill(m, 1), legRamp, { sw: 1 });
  if (L.kind === 'shorts' || L.kind === 'pants' && L.cuff) {}
  if (s.socks) for (const side of [-1, 1]) { const fx = side < 0 ? J.footL : J.footR; c.part(m => m.rect(fx - R(2.5), J.foot - R(s.socks.h || 12), R(5), R(s.socks.h || 12), '#fff'), s.socks.ramp, { sw: 1 }); }
  // boots
  for (const side of [-1, 1]) {
    const fx = side < 0 ? J.footL : J.footR;
    c.part(m => { m.rect(fx - R(2.5), bootTop, R(5) + (side > 0 ? 0 : 0), J.foot - bootTop - R(1), '#fff'); m.ell(fx + side * R(1) + 0.5, J.foot - R(1.2), R(3.6), R(2), '#fff'); }, bootR, { sw: 1 });
    if (s.boots && s.boots.cuff) c.part(m => m.rect(fx - R(3), bootTop - 1, R(6), R(2), '#fff'), s.boots.cuff, { sw: 1 });
  }
  // 2. skirt / robe / shorts
  if (L.kind === 'skirt' || L.kind === 'shorts' || L.kind === 'robe' || L.kind === 'dress') {
    const len = L.kind === 'shorts' ? J.hipY + R(7) : L.kind === 'robe' ? J.foot - R(3) : (L.len ? J.wy + L.len * J.k : J.knee);
    const fl = L.flare ?? (L.kind === 'shorts' ? R(1) : R(4) + Math.round((len - J.wy) * 0.15));
    if (L.kind === 'shorts') { for (const side of [-1, 1]) c.part(m => m.poly([[cx, J.wy], [cx + side * (J.hipW + 1), J.wy], [cx + side * (J.hipW + fl + 1), len], [cx + side * 0.5, len]], '#fff'), L.ramp, { sw: 1 }); }
    else c.part(m => { m.poly([[cx - J.waW - 1, J.wy], [cx + J.waW + 1, J.wy], [cx + J.hipW + fl, len], [cx - J.hipW - fl - 1, len]], '#fff'); }, L.ramp, { sw: 2 });
    if (L.trim) c.part(m => m.poly([[cx - J.hipW - fl - 1, len - R(2)], [cx + J.hipW + fl, len - R(2)], [cx + J.hipW + fl, len], [cx - J.hipW - fl - 1, len]], '#fff'), L.trim, { sw: 1, noLine: true });
    if (L.pleats) for (let x = -J.hipW; x <= J.hipW; x += R(3)) c.part(m => m.line(cx + x, J.wy + R(4), cx + x * 1.3, len - 1, '#fff'), [L.ramp[0], L.ramp[0], L.ramp[0]], { flat: true, noLine: true });
  }
  // 3. torso
  const torsoPts = [[cx - J.shW, J.sy], [cx + J.shW, J.sy], [cx + J.waW + 1, J.wy + 1], [cx - J.waW - 1, J.wy + 1]];
  c.part(m => { m.poly(torsoPts, '#fff'); m.rect(cx - J.waW - 1, J.wy - 1, J.waW * 2 + 2, J.hipY - J.wy + 2, '#fff'); }, top, { sw: 2 });
  const ch = s.top.chest, tr = top;
  if (ch === 'vneck' || ch === 'laces') {
    c.part(m => m.poly([[cx - R(3), J.sy - 1], [cx + R(3), J.sy - 1], [cx, J.sy + R(7)]], '#fff'), s.top.under || skin, { sw: 1 });
    if (ch === 'laces') for (let i = 1; i < 4; i++) { c.px(cx - 2, J.sy + i * 2, '#3a2418'); c.px(cx + 1, J.sy + i * 2, '#3a2418'); c.px(cx - 1, J.sy + i * 2 + 1, '#5a3a28'); c.px(cx, J.sy + i * 2 + 1, '#5a3a28'); }
  }
  if (ch === 'plate') {
    for (let y = J.sy + R(3); y < J.wy - 1; y++) { c.px(cx - 1, y, tr[2]); c.px(cx, y, tr[1]); }
    for (const yy of [J.sy + R(9), J.wy - R(3)]) for (let x = cx - J.waW - 1; x <= cx + J.waW; x++) if (c.pb.get(x, yy)) c.px(x, yy, tr[0]);
    c.px(cx - R(4), J.sy + R(5), tr[2]); c.px(cx + R(3), J.sy + R(5), tr[2]);
  }
  if (ch === 'buttons') for (let y = J.sy + R(3); y < J.wy - 1; y += R(4)) c.px(cx - 1, y, s.top.btn || '#e0c060');
  if (ch === 'stitch') for (let y = J.sy + R(2); y < J.wy; y++) if (y % 2) c.px(cx - 1, y, tr[0]);
  if (ch === 'straps') for (const sd of [-1, 1]) c.part(m => ckThick(m, cx + sd * (J.shW - R(2)) - (sd < 0 ? 1 : 0), J.sy + 1, cx - sd * R(3), J.wy - 1, R(2)), s.top.strapR || ckRamp('#4a3022'), { sw: 1 });
  if (s.top.detail) s.top.detail(c, J);
  // 4. coat (open front panels)
  if (s.coat) {
    const len = s.coat.len === 'ankle' ? J.foot - R(4) : s.coat.len === 'knee' ? J.knee + R(2) : J.hipY + R(5);
    const gap = s.coat.gap ?? R(2.5), fl = s.coat.flare ?? R(5);
    for (const side of [-1, 1]) c.part(m => m.poly([[cx + side * gap, J.sy + R(1)], [cx + side * (J.shW + 0.5), J.sy], [cx + side * (J.hipW + fl), len], [cx + side * (gap + R(1)), len]].map(p => [side < 0 ? p[0] - 1 : p[0], p[1]]), '#fff'), s.coat.ramp, { sw: 2 });
    if (s.coat.trim) for (const side of [-1, 1]) c.part(m => m.line(cx + side * gap - (side < 0 ? 1 : 0), J.sy + R(2), cx + side * (gap + R(1)) - (side < 0 ? 1 : 0), len - 1, '#fff'), s.coat.trim, { flat: true, noLine: true });
  }
  if (s.apron) c.part(m => { m.rect(cx - R(5) - 1, J.sy + R(4), R(10) + 2, J.wy - J.sy, '#fff'); m.poly([[cx - R(6) - 1, J.wy], [cx + R(6) + 1, J.wy], [cx + R(7) + 1, J.knee + R(3)], [cx - R(7) - 1, J.knee + R(3)]], '#fff'); }, s.apron, { sw: 2 });
  if (s.vest) for (const side of [-1, 1]) c.part(m => m.poly([[cx + side * R(2), J.sy + R(1)], [cx + side * J.shW, J.sy], [cx + side * (J.waW + 1), J.wy + R(2)], [cx + side * R(2), J.wy + R(3)]].map(p => [side < 0 ? p[0] - 1 : p[0], p[1]]), '#fff'), s.vest, { sw: 1 });
  if (s.belt) {
    c.part(m => m.rect(cx - J.waW - 1, J.wy - 1, J.waW * 2 + 2, R(3), '#fff'), s.belt, { sw: 1 });
    c.part(m => m.rect(cx - R(1.5), J.wy - 1, R(3), R(3), '#fff'), ckRamp(s.buckle || '#e0b040'), { sw: 1, noLine: true });
  }
  if (s.strap) c.part(m => ckThick(m, cx - J.shW + 1, J.sy + 1, cx + J.waW, J.wy - 1, R(2)), s.strap, { flat: false, sw: 1 });
  // 5. arms (sleeves) then hands; item between so the fist grips it
  const sleeve = s.top.sleeves === 'none' ? skin : (s.coat && !s.coat.noSleeves ? s.coat.ramp : (s.sleeveRamp || top));
  const sleeveShort = s.top.sleeves === 'short';
  const arm = (sh, el, hd) => m => { ckCap(m, sh[0], sh[1], el[0], el[1], R(2.8), R(2.4)); ckCap(m, el[0], el[1], hd[0], hd[1], R(2.4), R(2.1)); };
  for (const [sh, el, hd] of [[J.shL, J.elL, J.handL], [J.shR, J.elR, J.handR]]) {
    if (sleeveShort) { c.part(arm(sh, el, hd), skin, { sw: 1 }); c.part(m => ckCap(m, sh[0], sh[1], (sh[0] + el[0]) / 2, (sh[1] + el[1]) / 2 + 1, R(3)), top, { sw: 1 }); }
    else c.part(arm(sh, el, hd), sleeve, { sw: 1 });
    if (s.cuffs) c.part(m => m.ell(hd[0] + (el[0] - hd[0]) * 0.3, hd[1] + (el[1] - hd[1]) * 0.3, R(2.6), R(1.6), '#fff'), s.cuffs, { sw: 1 });
  }
  if (s.pauldrons) for (const side of [-1, 1]) c.part(m => m.ell(cx + side * (J.shW - R(1)) - (side < 0 ? 1 : 0), J.sy + R(2), R(4.5), R(3.5), '#fff'), s.pauldrons, { sw: 2 });
  if (s.item) s.item(c, J);
  const handR = s.gloves || skin;
  for (const hd of [J.handL, J.handR]) c.part(m => m.ell(hd[0], hd[1] + 0.5, R(2.4), R(2.4), '#fff'), handR, { sw: 1 });
  if (s.scarf) c.part(m => { m.ell(cx, J.sy, R(6), R(3), '#fff'); if (s.scarf.tail) m.poly([[cx + R(2), J.sy], [cx + R(6), J.sy + R(2)], [cx + R(5), J.sy + R(12)], [cx + R(2), J.sy + R(11)]], '#fff'); }, s.scarf.ramp || s.scarf, { sw: 1 });
  // 6. head
  if (!s.scarf || s.scarf.low) c.part(m => m.rect(cx - R(2), J.chin - R(2), R(4), J.sy - J.chin + R(3), '#fff'), (s.head && s.head.type === 'helm') ? s.head.ramp : skin, { sw: 1 });
  const H = s.head || {};
  if (H.type === 'hood') {
    c.part(m => m.ell(cx, hy - R(0.5), hrx + R(3.5), hry + R(3), '#fff'), [ckDark(H.ramp[0], 0.45), ckDark(H.ramp[0], 0.25), H.ramp[0]], { sw: 1 });
    // the cowl: hood cloth that wraps under the chin and falls onto the shoulders
    c.part(m => { m.poly([[cx - hrx - R(3), hy + R(3)], [cx + hrx + R(3), hy + R(3)], [cx + J.shW + R(1), J.sy + R(4)], [cx - J.shW - R(1), J.sy + R(4)]], '#fff'); m.ell(cx, J.sy + R(1), J.shW, R(4.5), '#fff'); }, H.ramp, { sw: 2, cut: m => m.poly([[cx - R(3.5), J.chin - R(2)], [cx + R(3.5), J.chin - R(2)], [cx, J.sy + R(6)]], '#fff') });
    c.part(m => m.rect(cx - R(2), J.chin - R(2), R(4), J.sy - J.chin + R(2), '#fff'), skin, { sw: 1, keep: m => m.poly([[cx - R(3.5), J.chin - R(2)], [cx + R(3.5), J.chin - R(2)], [cx, J.sy + R(6)]], '#fff') });
    for (const sd of [-1, 1]) c.part(m => m.line(cx + sd * R(5) - (sd < 0 ? 1 : 0), J.chin + R(1), cx + sd * R(8) - (sd < 0 ? 1 : 0), J.sy + R(3), '#fff'), [H.ramp[0], H.ramp[0], H.ramp[0]], { flat: true, noLine: true });
  }
  const faceM = c.mask(m => { m.ell(cx, hy + 0.5, hrx, hry, '#fff'); });
  if (H.type !== 'helm') {
    if (s.ears !== false) for (const side of [-1, 1]) {
      if (s.ears === 'elf') c.part(m => m.poly([[cx + side * (hrx - 1) - (side < 0 ? 1 : 0), hy - R(1)], [cx + side * (hrx + R(7)), hy - R(5)], [cx + side * (hrx - 1) - (side < 0 ? 1 : 0), hy + R(3)]], '#fff'), skin, { sw: 1 });
      else c.part(m => m.ell(cx + side * hrx - (side < 0 ? 1 : 0) + 0.5, hy + R(1.5), R(1.6), R(2.2), '#fff'), skin, { sw: 1 });
    }
    c.part(faceM, skin, { sw: 1, noBottom: false });
    // face: eyes, brows, nose, mouth
    const ey = hy + R(1), iris = s.iris || '#3a2a5a', lash = s.lash || '#1a1020';
    for (const side of [-1, 1]) {
      const x0 = side < 0 ? cx - R(4) : cx + R(4) - 2; // 2px wide eye, mirrored about the face centre
      c.px(x0, ey, lash); c.px(x0 + 1, ey, lash);
      if (s.eyes !== 'closed') {
        c.px(x0, ey + 1, '#f6f2ff'); c.px(x0 + 1, ey + 1, iris); c.px(x0, ey + 2, iris); c.px(x0 + 1, ey + 2, ckDark(iris, 0.35));
        if (J.k >= 0.95 && s.lashes) c.px(side < 0 ? x0 - 1 : x0 + 2, ey, lash);
      } else { c.px(x0, ey + 1, skin[0]); c.px(x0 + 1, ey + 1, skin[0]); }
      const by = ey - R(2), bc = s.browCol || (hairR ? hairR[0] : '#3a2010');
      const tilt = s.brow === 'angry' ? 1 : s.brow === 'sad' ? -1 : 0;
      const xin = side < 0 ? x0 + 1 : x0, xout = side < 0 ? x0 : x0 + 1;
      c.px(xout, by + (tilt < 0 ? 1 : 0), bc); c.px(xin, by + (tilt > 0 ? 1 : 0), bc);
      if (s.blush) c.px(side < 0 ? x0 - 1 : x0 + 2, ey + 3, s.blush);
    }
    c.px(cx - 1 + (s.noseR ? 1 : 0), hy + R(4), skin[0]);
    const my = hy + R(6);
    if (s.mouth === 'grin') { c.px(cx - 2, my, '#7a2a2a'); c.px(cx - 1, my + 1, '#7a2a2a'); c.px(cx, my + 1, '#7a2a2a'); c.px(cx + 1, my, '#7a2a2a'); c.px(cx - 1, my, '#f4f0ff'); c.px(cx, my, '#f4f0ff'); }
    else if (s.mouth === 'open') { c.px(cx - 1, my, '#6a1e2a'); c.px(cx, my, '#6a1e2a'); c.px(cx - 1, my + 1, '#c04a4a'); c.px(cx, my + 1, '#c04a4a'); }
    else if (s.mouth === 'flat') { c.px(cx - 1, my, skin[0]); c.px(cx, my, skin[0]); }
    else { c.px(cx - 2, my, skin[0]); c.px(cx - 1, my + 1, '#a04a4a'); c.px(cx, my + 1, '#a04a4a'); c.px(cx + 1, my, skin[0]); }
    if (s.beard) {
      c.part(m => { m.ell(cx, hy + R(5), hrx + 0.5, R(6), '#fff'); }, s.beard, { sw: 1, keep: m => m.rect(0, hy + R(3), w, h, '#fff'), cut: m => { m.rect(cx - R(2), hy + R(5), R(4), R(2), '#fff'); } });
      c.px(cx - 1, my + 1, '#6a2a2a'); c.px(cx, my + 1, '#6a2a2a');
    }
    if (s.mask) c.part(m => { m.ell(cx, hy + 0.5, hrx + 0.5, hry + 0.5, '#fff'); m.rect(cx - R(4), J.chin - R(1), R(8), R(4), '#fff'); }, s.mask, { sw: 1, keep: m => m.rect(0, hy + R(3), w, h, '#fff') });
    if (s.scar) { c.px(cx + R(3), hy + R(3), '#a04040'); c.px(cx + R(4), hy + R(4), '#a04040'); }
    if (s.glasses) { const ey2 = hy + R(1), g = s.glasses; for (const side of [-1, 1]) { const x0 = side < 0 ? cx - R(4) : cx + R(4) - 2; for (let i = -1; i <= 2; i++) { c.px(x0 + i, ey2 - 1, g); c.px(x0 + i, ey2 + 3, mix(g, skin[1], 0.4)); } c.px(side < 0 ? x0 - 1 : x0 + 2, ey2 + 1, g); c.px(side < 0 ? x0 - 1 : x0 + 2, ey2 + 2, mix(g, skin[1], 0.4)); } }
    if (s.goggles) { const g = s.goggles; c.part(m => m.rect(cx - hrx - 1, hy - R(6), hrx * 2 + 2, R(2), '#fff'), [g[0], g[0], g[1]], { sw: 1 }); for (const side of [-1, 1]) c.part(m => m.ell(cx + side * R(3) - (side < 0 ? 1 : 0) + 0.5, hy - R(6), R(2.4), R(2.2), '#fff'), [g[2], g[3], '#ffffff'], { sw: 1 }); }
  }
  // 7. hair front, then headgear
  if (s.hair && s.hair.style !== 'bald') ckHairFront(c, s, J, faceM);
  if (H.type) ckHeadgear(c, s, J, faceM);
  if (s.front) s.front(c, J);
  return c;
}

function ckHairFront(c, s, J, faceM) {
  const { cx, hy, hrx, hry, R } = J, hr = s.hair, ramp = hr.ramp, w = c.w, st = hr.style;
  const fringe = hr.fringe || 'center';
  const inFace = (x, y) => faceM.get(x, y) !== 0;
  const fy = x => { // lowest hair row over the face at column x (bangs)
    const dx = (x + 0.5 - cx) / hrx; // -1..1
    switch (fringe) {
      case 'side': return hy - R(3) + Math.round((1 - dx) * R(1.6)) + ((x & 1) ? 0 : -1);
      case 'part': return hy - R(5) + Math.round(Math.abs(dx) * R(5));
      case 'spiky': return hy - R(1) + [0, -2, -3, -1, 0, -2, -1, -3][((x - cx + 64) % 8)];
      case 'slick': return hy - R(5) - (Math.abs(dx) < 0.6 ? 1 : 0);
      case 'blunt': return hy - R(1);
      default: return hy - R(1) + [0, 1, 0, -1, 1, 0, 1, -1][((x - cx + 64) % 8)];
    }
  };
  const longish = /long|braids|wild|bob/.test(st);
  const side = longish ? (st === 'bob' ? hy + R(7) : hy + R(12)) : (st === 'buzz' ? hy - R(2) : hy + R(3));
  const locks = !/buzz|mohawk/.test(st) && fringe !== 'slick';
  const m = c.mask(mm => {
    const top = st === 'buzz' ? R(0.5) : /big|wild|curly/.test(st) ? R(3) : R(1.8);
    mm.ell(cx, hy - R(1.5), hrx + top, hry + top - R(1), '#fff');
    if (longish) { mm.rect(cx - hrx - R(2), hy - R(1), R(3), side - hy, '#fff'); mm.rect(cx + hrx - R(1), hy - R(1), R(3), side - hy, '#fff'); }
    if (st === 'spiky') for (let i = 0; i < 7; i++) { // spikes fanned along the top of the head
      const a = Math.PI * (1.08 + i * 0.14), bx = cx + Math.cos(a) * (hrx - R(1)), by = hy - R(1.5) + Math.sin(a) * (hry - R(1));
      const tx = cx + Math.cos(a - 0.12) * (hrx + R(6)), ty = hy - R(1.5) + Math.sin(a - 0.12) * (hry + R(5));
      const nx = -Math.sin(a) * R(2.6), ny = Math.cos(a) * R(2.6);
      mm.poly([[bx - nx, by - ny], [bx + nx, by + ny], [tx, ty]], '#fff');
    }
    if (st === 'short' || st === 'bob') for (const [a, l] of [[1.12, 3], [1.3, 4], [1.62, 3], [1.85, 4]]) { // small tufts break the helmet look
      const A = Math.PI * a, bx = cx + Math.cos(A) * (hrx), by = hy - R(1.5) + Math.sin(A) * (hry), tx = cx + Math.cos(A + 0.1) * (hrx + R(l)), ty = hy - R(1.5) + Math.sin(A + 0.1) * (hry + R(l) - R(1));
      mm.poly([[bx - R(2), by + R(1)], [bx + R(2), by + R(1)], [tx, ty]], '#fff');
    }
    if (st === 'curly' || st === 'wild') for (let i = 0; i < 9; i++) { const a = Math.PI * (0.95 + i * 0.14); mm.disc(cx + Math.cos(a) * (hrx + R(2)), hy - R(1) + Math.sin(a) * (hry + R(1)), R(2.6), '#fff'); }
    if (st === 'bun') mm.disc(cx + (hr.bunX || 0), hy - hry - R(2), R(3.6), '#fff');
    if (st === 'mohawk') mm.rect(cx - R(2), hy - hry - R(6), R(4), R(10), '#fff');
    if (st === 'pony' || st === 'pigtails') mm.disc(cx + hrx, hy - R(3), R(2.5), '#fff');
    if (st === 'braids') for (const sd of [-1, 1]) ckCap(mm, cx + sd * (hrx - R(1)) - (sd < 0 ? 1 : 0), hy + R(2), cx + sd * (hrx - R(2)), hy + R(18), R(2), R(1.6));
    if (locks) for (const sd of [-1, 1]) mm.poly([[cx + sd * (hrx + 1) - (sd < 0 ? 1 : 0), hy - R(3)], [cx + sd * (hrx - R(3)) - (sd < 0 ? 1 : 0), hy - R(2)], [cx + sd * (hrx - R(1)) - (sd < 0 ? 1 : 0), hy + R(longish ? 6 : 4)], [cx + sd * (hrx + 1) - (sd < 0 ? 1 : 0), hy + R(longish ? 7 : 4)]], '#fff');
  });
  const lockM = locks ? c.mask(mm => { for (const sd of [-1, 1]) mm.poly([[cx + sd * (hrx + 1) - (sd < 0 ? 1 : 0), hy - R(3)], [cx + sd * (hrx - R(3)) - (sd < 0 ? 1 : 0), hy - R(2)], [cx + sd * (hrx - R(1)) - (sd < 0 ? 1 : 0), hy + R(longish ? 6 : 4)], [cx + sd * (hrx + 1) - (sd < 0 ? 1 : 0), hy + R(longish ? 7 : 4)]], '#fff'); }) : null;
  for (let y = 0; y < c.h; y++) for (let x = 0; x < w; x++) {
    const i = y * w + x; if (!m.d[i]) continue;
    const isLock = lockM && lockM.d[i];
    if (inFace(x, y) && y > fy(x) && !isLock) m.d[i] = 0;
    if (!longish && y > side && Math.abs(x + 0.5 - cx) > hrx - R(2) && !isLock) m.d[i] = 0;
    if (st === 'mohawk' && Math.abs(x + 0.5 - cx) > R(2.2) && y < hy - R(1)) m.d[i] = (y > hy - R(4) && Math.abs(x + 0.5 - cx) > hrx - R(1)) ? m.d[i] : 0;
  }
  c.part(m, ramp, { sw: 1 });
  if (st === 'pigtails') { // tails tied high at the sides, drawn after the hair cap so they stay whole
    for (const sd of [-1, 1]) {
      const bx = cx + sd * (hrx + R(1)) - (sd < 0 ? 1 : 0);
      c.part(mm => { ckCap(mm, bx, hy - R(3), bx + sd * R(4), hy + R(4), R(2.8), R(2.6)); ckCap(mm, bx + sd * R(4), hy + R(4), bx + sd * R(3), hy + R(12), R(2.6), R(1.2)); }, ramp, { sw: 1 });
      c.part(mm => mm.rect(bx - R(1), hy - R(4), R(3), R(2), '#fff'), hr.tie || ckRamp('#d84a5a'), { sw: 1, noLine: true });
    }
  }
  // sheen: a short bright arc on the top-left of the hair
  if (st !== 'buzz' && st !== 'mohawk') for (let i = -R(5); i <= R(1); i++) { const x = cx + i, y = hy - hry + R(1) + Math.round(Math.abs(i + R(2)) * 0.35); if (m.get(x, y) && m.get(x, y + 1)) c.px(x, y, mix(ramp[2], '#ffffff', 0.3)); }
  // strand lines in the shadow tone, falling from the crown into the bangs
  for (let i = -2; i <= 2; i++) { const x0 = cx + i * R(3); for (let y = hy - R(5); y <= fy(x0); y++) { const x = x0 + Math.round((y - hy) * i * 0.15); if (m.get(x, y) && m.get(x, y + 1) && (y + i) % 4 !== 0) c.px(x, y, ramp[0]); } }
}

function ckHeadgear(c, s, J, faceM) {
  const { cx, hy, hrx, hry, R } = J, H = s.head;
  if (H.type === 'hood') {
    c.part(m => m.ell(cx, hy - R(0.5), hrx + R(3.5), hry + R(3), '#fff'), H.ramp, { sw: 2, cut: m => m.ell(cx, hy + R(1.5), hrx + R(0.5), hry + R(0.5), '#fff'), keep: m => m.rect(0, 0, c.w, hy + R(7), '#fff') });
    if (H.trim) c.part(m => m.ring(cx, hy + R(1.5), hrx + R(1.5), '#fff', 1), H.trim, { flat: true, noLine: true, keep: m => m.rect(0, 0, c.w, hy + R(6), '#fff') });
  } else if (H.type === 'helm') {
    c.part(m => { m.ell(cx, hy - R(0.5), hrx + R(1.5), hry + R(1), '#fff'); m.rect(cx - hrx - R(1), hy, hrx * 2 + R(2), R(7), '#fff'); }, H.ramp, { sw: 2 });
    c.part(m => m.rect(cx - hrx + R(0.5), hy + R(1), hrx * 2 - R(1), R(2), '#fff'), [ckDark(H.ramp[0], 0.8), ckDark(H.ramp[0], 0.8), ckDark(H.ramp[0], 0.8)], { flat: true, noLine: true });
    for (let i = -2; i <= 1; i++) c.px(cx + i * R(2) + 1, hy + R(5), ckDark(H.ramp[0], 0.6));
    c.part(m => m.rect(cx - R(1), hy - hry, R(2), R(9), '#fff'), [H.ramp[1], H.ramp[2], mix(H.ramp[2], '#ffffff', 0.5)], { sw: 1, noLine: true });
    if (H.plume) c.part(m => { ckCap(m, cx, hy - hry - R(1), cx + R(7), hy - hry - R(5), R(2.5), R(2)); ckCap(m, cx + R(7), hy - hry - R(5), cx + R(13), hy - R(4), R(2), R(1)); }, H.plume, { sw: 1 });
  } else if (H.type === 'wide' || H.type === 'witch') {
    c.part(m => m.ell(cx, hy - R(5), hrx + R(H.type === 'witch' ? 8 : 7), R(2.6), '#fff'), H.ramp, { sw: 1 });
    if (H.type === 'witch') c.part(m => m.poly([[cx - R(6), hy - R(6)], [cx + R(6), hy - R(6)], [cx + R(4), hy - R(14)], [cx + R(11), hy - R(19)], [cx - R(1), hy - R(15)]], '#fff'), H.ramp, { sw: 2 });
    else c.part(m => { m.ell(cx, hy - R(8), R(6), R(4.5), '#fff'); m.rect(cx - R(6), hy - R(8), R(12), R(3), '#fff'); }, H.ramp, { sw: 2 });
    if (H.band) c.part(m => m.rect(cx - R(6), hy - R(7), R(12), R(2), '#fff'), H.band, { sw: 1, noLine: true });
  } else if (H.type === 'cap') {
    c.part(m => { m.ell(cx, hy - R(3), hrx + R(1.5), hry - R(1), '#fff'); }, H.ramp, { sw: 2, keep: m => m.rect(0, 0, c.w, hy - R(3), '#fff') });
    c.part(m => m.ell(cx + (H.visor || 0) * J.k, hy - R(3), hrx + R(3), R(1.8), '#fff'), [ckDark(H.ramp[0], 0.2), H.ramp[0], H.ramp[1]], { sw: 1 });
    if (H.badge) c.px(cx - 1, hy - R(6), H.badge), c.px(cx, hy - R(6), H.badge);
  } else if (H.type === 'bandana' || H.type === 'kerchief') {
    if (H.type === 'kerchief') c.part(m => { m.ell(cx, hy - R(2), hrx + R(2), hry, '#fff'); m.rect(cx - hrx - R(2), hy - R(2), R(3), R(5), '#fff'); m.rect(cx + hrx - R(1), hy - R(2), R(3), R(5), '#fff'); }, H.ramp, { sw: 1, keep: m => m.rect(0, 0, c.w, hy + R(3), '#fff'), cut: m => { m.ell(cx, hy + R(2), hrx, hry - R(1), '#fff'); } });
    else c.part(m => m.rect(cx - hrx - 1, hy - R(5), hrx * 2 + 2, R(3), '#fff'), H.ramp, { sw: 1 });
    c.part(m => { m.poly([[cx + hrx - R(1), hy - R(4)], [cx + hrx + R(5), hy - R(1)], [cx + hrx + R(3), hy + R(2)]], '#fff'); m.poly([[cx + hrx - R(1), hy - R(4)], [cx + hrx + R(6), hy - R(5)], [cx + hrx + R(5), hy - R(2)]], '#fff'); }, H.ramp, { sw: 1 });
  } else if (H.type === 'beanie') {
    c.part(m => m.ell(cx, hy - R(3), hrx + R(1.5), hry, '#fff'), H.ramp, { sw: 2, keep: m => m.rect(0, 0, c.w, hy - R(3), '#fff') });
    c.part(m => m.rect(cx - hrx - R(1), hy - R(4), hrx * 2 + R(2), R(3), '#fff'), [H.ramp[0], H.ramp[0], H.ramp[1]], { sw: 1 });
    if (H.pom) c.part(m => m.disc(cx, hy - hry - R(3), R(2.5), '#fff'), H.pom, { sw: 1 });
  } else if (H.type === 'circlet') {
    c.part(m => m.rect(cx - hrx, hy - R(5), hrx * 2, R(1), '#fff'), H.ramp, { flat: true, noLine: true });
    c.part(m => m.rect(cx - 1, hy - R(6), 2, 2, '#fff'), H.gem || ckRamp('#40d0c0'), { flat: true, noLine: true });
  } else if (H.type === 'chef') {
    c.part(m => { m.rect(cx - hrx, hy - R(9), hrx * 2, R(5), '#fff'); m.disc(cx - R(4), hy - R(11), R(4), '#fff'); m.disc(cx + R(3), hy - R(12), R(4.5), '#fff'); m.disc(cx, hy - R(13), R(4), '#fff'); }, H.ramp, { sw: 2 });
  } else if (H.type === 'headband') {
    c.part(m => m.rect(cx - hrx, hy - R(4), hrx * 2, R(2), '#fff'), H.ramp, { sw: 1, noLine: true });
  }
}

// ---------------------------------------------------------------------------------------------------------
// Chibi walk sprite, 16x24 box, feet on row 22. dir: 'down' | 'left' | 'right' | 'up'. ch = chibi spec:
//  skin, hair {ramp, style}, head {type, ramp}, top, bottom, boots, cape, robe, item {kind, ramp}, accent (belt/scarf), mask, beard
function ckChibi(ch, dir, frame = 0) {
  const w = 18, h = 25; const c = new CKChar(w, h); const cx = 9;
  const flip = dir === 'right'; const d = flip ? 'left' : dir;
  const skin = ch.skin, top = ch.top, bot = ch.bottom || top, boots = ch.boots || ckRamp('#4a2e22');
  const hair = ch.hair ? ch.hair.ramp : null, hs = ch.hair ? ch.hair.style : 'short', H = ch.head || {};
  const legOff = frame ? 1 : 0;
  // cape behind
  if (ch.cape && d !== 'up') c.part(m => d === 'left' ? m.poly([[cx, 12], [cx + 4, 12], [cx + 6, 21], [cx + 1, 21]], '#fff') : m.rect(cx - 5, 12, 10, 8, '#fff'), ch.cape, { sw: 1 });
  if (ch.pack && d !== 'down') c.part(m => d === 'left' ? m.rect(cx + 2, 11, 5, 8, '#fff') : m.rect(cx - 4, 11, 8, 8, '#fff'), ch.pack, { sw: 1 });
  if (ch.item && ch.item.back && d !== 'up') ckChibiItem(c, ch, d, cx);
  // legs
  if (d === 'left') {
    c.part(m => { m.rect(cx - 2 - legOff, 18, 3, 3, '#fff'); }, bot, { sw: 1 }); c.part(m => m.rect(cx + 1 + legOff, 18, 3, 3, '#fff'), [bot[0], bot[0], bot[1]], { sw: 1 });
    c.part(m => m.rect(cx - 3 - legOff, 20, 4, 2, '#fff'), boots, { sw: 1 }); c.part(m => m.rect(cx + 1 + legOff, 20, 4, 2, '#fff'), boots, { sw: 1 });
  } else {
    c.part(m => m.rect(cx - 4, 18, 3, 3, '#fff'), bot, { sw: 1 }); c.part(m => m.rect(cx + 1, 18, 3, 3, '#fff'), bot, { sw: 1 });
    c.part(m => m.rect(cx - 4, 20, 3, 2, '#fff'), boots, { sw: 1 }); c.part(m => m.rect(cx + 1, 20, 3, 2, '#fff'), boots, { sw: 1 });
  }
  // body
  const robe = ch.robe;
  if (d === 'left') c.part(m => { m.rect(cx - 3, 12, 7, robe ? 9 : 7, '#fff'); if (robe) m.rect(cx - 4, 18, 9, 3, '#fff'); }, top, { sw: 1 });
  else c.part(m => { m.rect(cx - 4, 12, 8, robe ? 9 : 7, '#fff'); if (robe) m.rect(cx - 5, 18, 10, 3, '#fff'); }, top, { sw: 1 });
  if (ch.accent && d !== 'up') c.part(m => d === 'left' ? m.rect(cx - 3, 16, 7, 1, '#fff') : m.rect(cx - 4, 16, 8, 1, '#fff'), ch.accent, { flat: true, noLine: true });
  if (ch.apron && d !== 'up') c.part(m => d === 'left' ? m.rect(cx - 3, 14, 3, 6, '#fff') : m.rect(cx - 2, 13, 4, 7, '#fff'), ch.apron, { sw: 1, noLine: true });
  if (ch.cape && d === 'up') c.part(m => m.poly([[cx - 4, 12], [cx + 4, 12], [cx + 5, 21], [cx - 5, 21]], '#fff'), ch.cape, { sw: 1 });
  if (ch.pack && d === 'down') c.part(m => { m.rect(cx - 5, 12, 1, 4, '#fff'); m.rect(cx + 4, 12, 1, 4, '#fff'); }, ch.pack, { flat: true, noLine: true });
  // arms
  const sl = ch.sleeve || top;
  if (d === 'left') { c.part(m => m.rect(cx - 1, 13, 2, 4, '#fff'), sl, { sw: 1 }); c.part(m => m.rect(cx - 1, 17, 2, 1, '#fff'), ch.gloves || skin, { flat: true }); }
  else { for (const x of [cx - 6, cx + 4]) { c.part(m => m.rect(x, 13, 2, 4, '#fff'), sl, { sw: 1 }); c.part(m => m.rect(x, 17, 2, 1, '#fff'), ch.gloves || skin, { flat: true }); } }
  if (ch.item && !ch.item.back) ckChibiItem(c, ch, d, cx);
  // head
  const hx = d === 'left' ? cx - 0.5 : cx;
  if (H.type === 'helm') {
    c.part(m => m.ell(hx, 7, 6, 6, '#fff'), H.ramp, { sw: 1 });
    if (d === 'down') { c.part(m => m.rect(cx - 4, 7, 8, 1, '#fff'), [ckDark(H.ramp[0]), ckDark(H.ramp[0]), ckDark(H.ramp[0])], { flat: true, noLine: true }); }
    if (d === 'left') c.part(m => m.rect(cx - 6, 7, 4, 1, '#fff'), [ckDark(H.ramp[0]), ckDark(H.ramp[0]), ckDark(H.ramp[0])], { flat: true, noLine: true });
    if (H.plume) c.part(m => d === 'left' ? m.rect(cx, 0, 5, 2, '#fff') : m.rect(cx - 1, 0, 2, 3, '#fff'), H.plume, { flat: true });
  } else {
    if (hair && /long|braids|wild|pigtails/.test(hs) && d !== 'down') c.part(m => d === 'left' ? m.rect(cx, 7, 5, 8, '#fff') : m.rect(cx - 5, 7, 10, 8, '#fff'), hair, { sw: 1 });
    if (hair && /long|braids|wild|pigtails/.test(hs) && d === 'down') { c.part(m => { m.rect(cx - 7, 6, 2, 9, '#fff'); m.rect(cx + 5, 6, 2, 9, '#fff'); }, hair, { sw: 1 }); }
    if (H.type === 'hood') c.part(m => { m.ell(hx, 7, 6.5, 6.5, '#fff'); if (d !== 'down') m.poly([[cx - 2, 10], [cx + 6, 9], [cx + 3, 15]], '#fff'); }, H.ramp, { sw: 1 });
    // face block
    if (d === 'down') c.part(m => m.ell(cx, 8, 5, 4.5, '#fff'), skin, { sw: 1 });
    else if (d === 'left') c.part(m => { m.ell(cx - 1, 8, 5, 4.5, '#fff'); m.px(cx - 6, 9, '#fff'); }, skin, { sw: 1 });
    else c.part(m => m.ell(cx, 8, 5, 4.5, '#fff'), skin, { sw: 1 });
    if (d === 'down') { const e = ch.iris || '#2a1a3a'; c.px(cx - 3, 8, e); c.px(cx - 3, 9, e); c.px(cx + 2, 8, e); c.px(cx + 2, 9, e); if (ch.blush) { c.px(cx - 4, 10, ch.blush); c.px(cx + 3, 10, ch.blush); } }
    if (d === 'left') { const e = ch.iris || '#2a1a3a'; c.px(cx - 4, 8, e); c.px(cx - 4, 9, e); }
    if (ch.mask && d !== 'up') c.part(m => d === 'left' ? m.rect(cx - 6, 10, 7, 3, '#fff') : m.rect(cx - 4, 10, 8, 3, '#fff'), ch.mask, { sw: 1 });
    if (ch.beard && d !== 'up') c.part(m => d === 'left' ? m.rect(cx - 5, 10, 5, 3, '#fff') : m.rect(cx - 4, 10, 8, 3, '#fff'), ch.beard, { sw: 1, cut: m => d === 'down' ? m.rect(cx - 1, 10, 2, 1, '#fff') : null });
    if (ch.glasses && d !== 'up') { if (d === 'down') { c.px(cx - 4, 8, ch.glasses); c.px(cx - 2, 8, ch.glasses); c.px(cx + 1, 8, ch.glasses); c.px(cx + 3, 8, ch.glasses); c.px(cx - 1, 8, ch.glasses); c.px(cx, 8, ch.glasses); } else { c.px(cx - 5, 8, ch.glasses); c.px(cx - 3, 8, ch.glasses); } }
    // hair
    if (hair && hs !== 'bald') c.part(m => {
      if (d === 'up') { m.ell(cx, 7, 6, 5.8, '#fff'); m.rect(cx - 6, 7, 12, 5, '#fff'); }
      else if (d === 'left') { m.rect(cx - 3, 1, 6, 1, '#fff'); m.rect(cx - 5, 2, 10, 1, '#fff'); m.rect(cx - 6, 3, 12, 4, '#fff'); m.rect(cx, 7, 6, 4, '#fff'); m.rect(cx + 1, 11, 4, 1, '#fff'); m.px(cx - 5, 7, '#fff'); m.px(cx - 2, 7, '#fff'); m.px(cx - 1, 7, '#fff'); m.px(cx - 1, 8, '#fff'); }
      else { m.rect(cx - 3, 1, 6, 1, '#fff'); m.rect(cx - 5, 2, 10, 1, '#fff'); m.rect(cx - 6, 3, 12, 4, '#fff'); m.rect(cx - 6, 7, 2, 4, '#fff'); m.rect(cx + 4, 7, 2, 4, '#fff'); m.px(cx - 3, 7, '#fff'); m.px(cx, 7, '#fff'); m.px(cx + 1, 7, '#fff'); m.px(cx + 3, 7, '#fff'); }
      if (hs === 'spiky') { m.px(cx - 4, 0, '#fff'); m.px(cx - 1, 0, '#fff'); m.px(cx + 3, 0, '#fff'); m.rect(cx - 5, 1, 11, 1, '#fff'); m.px(cx - 7, 3, '#fff'); m.px(cx + 6, 3, '#fff'); }
      if (hs === 'bun') m.disc(d === 'left' ? cx + 2 : cx, 1, 2.5, '#fff');
      if (hs === 'pony' && d !== 'down') m.rect(d === 'left' ? cx + 5 : cx - 1, 6, 2, 6, '#fff');
      if (hs === 'mohawk') { m.rect(cx - 1, -1, 2, 3, '#fff'); }
      if (hs === 'curly' || hs === 'wild') { m.disc(cx - 6, 7, 2, '#fff'); m.disc(cx + 6, 7, 2, '#fff'); }
    }, hair, { sw: 1, cut: hs === 'buzz' || hs === 'mohawk' ? m => { if (d !== 'up') m.rect(cx - 7, 5, 15, 8, '#fff'); } : null });
    if (H.type === 'hood') c.part(m => { m.ell(hx, 6.5, 6.5, 6, '#fff'); }, H.ramp, { sw: 1, cut: m => { if (d === 'down') m.ell(cx, 9, 4.5, 4.2, '#fff'); else if (d === 'left') m.ell(cx - 2.5, 9, 3.6, 4, '#fff'); }, keep: m => m.rect(0, 0, w, 12, '#fff') });
    if (H.type === 'wide' || H.type === 'witch') { c.part(m => { m.rect(cx - 8, 4, 16, 2, '#fff'); m.rect(cx - 4, 0, 8, 4, '#fff'); if (H.type === 'witch') m.poly([[cx - 3, 0], [cx + 3, 0], [cx + 6, -4]], '#fff'); }, H.ramp, { sw: 1 }); if (H.band) c.part(m => m.rect(cx - 4, 3, 8, 1, '#fff'), H.band, { flat: true, noLine: true }); }
    if (H.type === 'cap') c.part(m => { m.ell(cx, 4, 5.5, 3.5, '#fff'); if (d === 'down') m.rect(cx - 5, 4, 10, 2, '#fff'); else if (d === 'left') m.rect(cx - 8, 4, 6, 1, '#fff'); }, H.ramp, { sw: 1, keep: m => m.rect(0, 0, w, 6, '#fff') });
    if (H.type === 'bandana' || H.type === 'kerchief' || H.type === 'headband') c.part(m => { m.rect(cx - 6, 3, 12, 2, '#fff'); if (d !== 'down' && H.type !== 'headband') m.rect(d === 'left' ? cx + 4 : cx - 1, 4, 2, 3, '#fff'); }, H.ramp, { sw: 1 });
    if (H.type === 'beanie') c.part(m => { m.ell(cx, 4, 6, 4, '#fff'); if (H.pom) m.disc(cx, 0, 1.6, '#fff'); }, H.ramp, { sw: 1, keep: m => m.rect(0, -2, w, 7, '#fff') });
    if (H.type === 'chef') c.part(m => { m.rect(cx - 5, 0, 10, 4, '#fff'); m.disc(cx - 3, 0, 2.5, '#fff'); m.disc(cx + 2, 0, 2.5, '#fff'); }, H.ramp, { sw: 1 });
    if (ch.goggles && d !== 'up') c.part(m => d === 'left' ? m.rect(cx - 6, 3, 4, 2, '#fff') : (m.rect(cx - 4, 3, 3, 2, '#fff'), m.rect(cx + 1, 3, 3, 2, '#fff')), ch.goggles, { sw: 1 });
    if (ch.ears === 'elf' && d !== 'up') c.part(m => d === 'left' ? m.poly([[cx + 1, 8], [cx + 5, 5], [cx + 3, 10]], '#fff') : (m.poly([[cx - 5, 8], [cx - 9, 5], [cx - 5, 10]], '#fff'), m.poly([[cx + 4, 8], [cx + 8, 5], [cx + 4, 10]], '#fff')), skin, { sw: 1, noLine: true });
  }
  let out = c.finish();
  if (flip) { const f = new PB(w, h); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) f.d[y * w + (w - 1 - x)] = out.d[y * w + x]; out = f; }
  return out;
}
function ckChibiItem(c, ch, d, cx) {
  const it = ch.item, r = it.ramp || ckRamp('#c0c8d8');
  const k = it.kind;
  if (k === 'staff') { if (d === 'left') c.part(m => { m.rect(cx - 3, 5, 1, 17, '#fff'); m.disc(cx - 2.5, 4, 1.6, '#fff'); }, r, { flat: true }); else if (d === 'up') c.part(m => m.rect(cx - 7, 4, 1, 18, '#fff'), r, { flat: true }); else c.part(m => { m.rect(cx - 7, 5, 1, 17, '#fff'); m.disc(cx - 6.5, 4, 1.6, '#fff'); }, r, { flat: true }); if (it.orb && d !== 'up') c.part(m => m.rect(d === 'left' ? cx - 3 : cx - 7, 3, 1, 2, '#fff'), it.orb, { flat: true, noLine: true }); }
  else if (k === 'sword') { if (d === 'left') c.part(m => ckThick(m, cx - 2, 17, cx - 7, 12, 1), r, { flat: true }); else if (d === 'down') c.part(m => ckThick(m, cx + 6, 18, cx + 8, 11, 1), r, { flat: true }); }
  else if (k === 'bow') { if (d === 'up') c.part(m => { m.rect(cx - 3, 11, 1, 9, '#fff'); m.px(cx - 2, 10, '#fff'); m.px(cx - 2, 20, '#fff'); }, r, { flat: true }); else if (d === 'left') c.part(m => { m.rect(cx - 5, 11, 1, 9, '#fff'); m.px(cx - 4, 10, '#fff'); m.px(cx - 4, 20, '#fff'); }, r, { flat: true }); else c.part(m => { m.rect(cx - 8, 12, 1, 8, '#fff'); m.px(cx - 7, 11, '#fff'); m.px(cx - 7, 20, '#fff'); }, r, { flat: true }); }
  else if (k === 'dagger') { if (d !== 'up') c.part(m => { if (d === 'left') ckThick(m, cx - 2, 17, cx - 5, 15, 1); else { m.rect(cx - 7, 18, 1, 3, '#fff'); m.rect(cx + 5, 18, 1, 3, '#fff'); } }, r, { flat: true }); }
  else if (k === 'shield') { if (d === 'down') c.part(m => { m.rect(cx + 3, 13, 5, 5, '#fff'); m.rect(cx + 4, 18, 3, 1, '#fff'); }, r, { sw: 1 }); else if (d === 'left') c.part(m => m.rect(cx - 5, 13, 3, 6, '#fff'), r, { sw: 1 }); else c.part(m => m.rect(cx - 5, 12, 10, 7, '#fff'), r, { sw: 1, noLine: true }); }
  else if (k === 'basket') { if (d !== 'up') c.part(m => d === 'left' ? m.rect(cx - 5, 16, 4, 3, '#fff') : m.rect(cx + 3, 16, 5, 3, '#fff'), r, { sw: 1 }); }
  else if (k === 'hammer') { if (d !== 'up') c.part(m => { const x = d === 'left' ? cx - 3 : cx + 5; m.rect(x, 14, 1, 7, '#fff'); m.rect(x - 1, 12, 3, 3, '#fff'); }, r, { sw: 1 }); }
  else if (k === 'axe') { if (d !== 'up') c.part(m => { const x = d === 'left' ? cx - 3 : cx + 5; m.rect(x, 13, 1, 7, '#fff'); m.rect(x + (d === 'left' ? -2 : 1), 13, 2, 3, '#fff'); }, r, { sw: 1 }); }
  else if (k === 'box') { if (d !== 'up') c.part(m => d === 'left' ? m.rect(cx - 5, 15, 4, 4, '#fff') : m.rect(cx + 3, 15, 5, 4, '#fff'), r, { sw: 1 }); }
  else if (k === 'rifle') { if (d === 'left') c.part(m => ckThick(m, cx + 3, 13, cx - 7, 15, 1), r, { flat: true }); else if (d === 'down') c.part(m => ckThick(m, cx - 6, 18, cx + 5, 12, 1), r, { flat: true }); else c.part(m => ckThick(m, cx - 5, 11, cx + 4, 18, 1), r, { flat: true }); }
  else if (k === 'pan') { if (d !== 'up') c.part(m => { const x = d === 'left' ? cx - 5 : cx + 6; m.disc(x, 15, 2, '#fff'); m.rect(x, 17, 1, 3, '#fff'); }, r, { sw: 1 }); }
  else if (k === 'wrench') { if (d !== 'up') c.part(m => { const x = d === 'left' ? cx - 3 : cx + 5; m.rect(x, 14, 1, 6, '#fff'); m.rect(x - 1, 12, 3, 2, '#fff'); }, r, { flat: true }); }
  else if (k === 'tablet') { if (d !== 'up') c.part(m => d === 'left' ? m.rect(cx - 5, 14, 3, 4, '#fff') : m.rect(cx + 3, 14, 4, 5, '#fff'), r, { sw: 1 }); }
}

// soft pixel shadow ellipse (two dithered bands) on a background buffer
function ckShadow(pb, cx, cy, rx, ry, col, col2) {
  for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
    const dx = (x + 0.5 - cx) / rx, dy = (y + 0.5 - cy) / ry, d = dx * dx + dy * dy; if (d > 1) continue;
    if (d < 0.45) pb.px(x, y, col); else if ((BAYER[y & 3][x & 3] + 0.5) / 16 < (1 - d) * 1.6) pb.px(x, y, col2 || col);
  }
}
