// 11b Top-down adventure, temple puzzle — 16-bit pixel, 384x216 base, x5 nearest-neighbour.
// Key light: a warm shaft of sun through a broken ceiling + warm torches; cool green ambient shadow.
GENRES['11b'] = {
  draw(ctx) {
    const w = 384, h = 216, r = RNG(1111), PH = 184; // play area height (HUD below)
    const OL = '#0c120e';
    const C = {
      st: ['#1a221c', '#29342a', '#3c4a3a', '#53624c', '#6e7c5e', '#909a72', '#b8b88c', '#dcd6a8'],
      stw: ['#2a2418', '#40382a', '#5c503a', '#7c6c4c', '#9e8c5e', '#c2ac76', '#e2cc96', '#fff0c4'],
      moss: ['#173018', '#245020', '#3a7428', '#5e9a34', '#94c444', '#c8e46a'],
      jade: ['#0e3430', '#1a5446', '#26805c', '#46aa72', '#8adc96', '#d0f8c0'],
      gold: ['#4a2e08', '#7e5212', '#b8821c', '#e8b434', '#fde27a', '#fffbd0'],
      fire: ['#7a220a', '#d0521a', '#ff9420', '#ffd448', '#fff8d4'],
      root: ['#21180f', '#3c2c1c', '#5c4428', '#7e6038', '#a4844e'],
      void: ['#060a08', '#0e1612'],
      skin: ['#5a2c1c', '#a85e3a', '#e09a68', '#ffd0a0'],
      helm: ['#5e4e2a', '#9a8650', '#d0bc80', '#f6e8b4'],
      khaki: ['#4a4826', '#76723e', '#a8a25a', '#d4cc86'],
      scarf: ['#6a1416', '#b82e26', '#f05a3a'],
      pants: ['#2e1e14', '#4e3420', '#70502e'],
      boot: ['#1e140c', '#3a2616', '#5a3c22'],
      red: ['#5a0a18', '#b01e36', '#f04a5e', '#ffb8c0'],
      blue: ['#0e2260', '#2450c8', '#5e9cff', '#cce4ff'],
      purp: ['#300a50', '#6e24a8', '#ae62ec', '#eed0ff'],
      hud: ['#0a0e0c', '#151c18', '#222c24', '#344234', '#4c5e48'],
      white: '#fffbe8',
    };
    const PAL = [OL];
    for (const v of Object.values(C)) { if (typeof v === 'string') PAL.push(v); else PAL.push(...v); }
    const pb = new PB(w, h);
    const dth = (x, y, t) => (BAYER[y & 3][x & 3] + 0.5) / 16 < t;
    function rampMap(dir) { const m = {}; for (const v of Object.values(C)) if (Array.isArray(v)) for (let i = 0; i < v.length; i++) { const j = i + dir; m[v[i]] = j < 0 ? OL : v[Math.min(v.length - 1, j)]; } return m; }
    const DARK = rampMap(-1), LIGHT = rampMap(1);
    function remap(buf, x0, y0, ww, hh, map, dens = 1, test) {
      for (let y = y0; y < y0 + hh; y++) for (let x = x0; x < x0 + ww; x++) {
        if (x < 0 || y < 0 || x >= buf.w || y >= buf.h) continue;
        if (test && !test(x, y)) continue; if (!dth(x, y, dens)) continue;
        const v = buf.d[y * buf.w + x]; if (!v) continue; const to = map[hex32(v)]; if (to) buf.d[y * buf.w + x] = c32(to);
      }
    }
    function shadeInto(buf, m, ramp, o = {}) {
      const mid = o.mid ?? 1, n = ramp.length, L = ramp[Math.min(n - 1, mid + 1)], M = ramp[mid], D = ramp[Math.max(0, mid - 1)], hi = o.hi ? ramp[Math.min(n - 1, mid + 2)] : null;
      const E = (x, y) => !m.get(x, y);
      for (let y = 0; y < m.h; y++) for (let x = 0; x < m.w; x++) {
        if (!m.get(x, y)) continue; let col = M;
        const lit = E(x - 1, y) || E(x, y - 1), sh = E(x + 1, y) || E(x, y + 1), sh2 = (o.dw ?? 1) > 1 && (E(x + 2, y) || E(x, y + 2) || E(x + 1, y + 1));
        if (sh) col = D; else if (sh2) col = dth(x, y, 0.5) ? D : M; else if (lit) col = (hi && E(x - 1, y) && E(x, y - 1)) ? hi : L;
        buf.px(x, y, col);
      }
    }
    const part = (buf, ramp, fn, o) => { const m = new PB(buf.w, buf.h); fn(m, '#fff'); shadeInto(buf, m, ramp, o); return m; };
    this._c = { pb, w, h, r, PH, OL, C, PAL, dth, DARK, LIGHT, remap, shadeInto, part };

    // =====================================================================
    // FLOOR: worn 16 px temple tiles, carved glyph tiles, moss in the seams
    // =====================================================================
    const FY = 56, WL = 22, WR = w - 22, S = C.st;
    for (let y = FY; y < PH; y++) for (let x = WL; x < WR; x++) {
      const tx = Math.floor((x - WL) / 16), ty = Math.floor((y - FY) / 16), ix = (x - WL) % 16, iy = (y - FY) % 16;
      const var_ = (tx * 7 + ty * 13) % 5;
      let c = var_ === 4 ? S[4] : S[3];
      if (iy === 0 || ix === 0) c = var_ === 4 ? S[5] : S[4];
      if (iy === 15 || ix === 15) c = S[1]; else if ((iy === 14 || ix === 14) && var_ !== 1) c = S[2];
      if (var_ === 1 && ((ix === 4 && iy > 3 && iy < 7) || (iy === 10 && ix > 8 && ix < 12))) c = S[2];
      pb.px(x, y, c);
    }
    // glyph tiles (our own spiral-eye mark) and cracked tiles
    for (const [tx, ty] of [[3, 2], [8, 5], [14, 1], [18, 6], [11, 3]]) {
      const x = WL + tx * 16, y = FY + ty * 16;
      pb.ring(x + 8, y + 8, 5, S[2]); pb.ring(x + 8, y + 8, 2.5, S[2]); pb.px(x + 8, y + 8, S[1]); pb.px(x + 6, y + 6, S[5]);
      for (const [dx, dy] of [[8, 1], [8, 14], [1, 8], [14, 8]]) pb.px(x + dx, y + dy, S[2]);
    }
    for (let i = 0; i < 26; i++) {
      const x = WL + 4 + r() * (WR - WL - 8) | 0, y = FY + 4 + r() * (PH - FY - 8) | 0;
      let px0 = x, py0 = y; for (let k = 0; k < 3; k++) { const nx = px0 + (r() * 6 - 2 | 0), ny = py0 + (r() * 4 | 0) + 1; pb.line(px0, py0, nx, ny, S[1]); px0 = nx; py0 = ny; }
    }
    // missing tile: a dark pit with a broken edge
    {
      const x = WL + 16 * 16, y = FY + 16 * 5;
      pb.rect(x - 1, y - 1, 18, 18, S[1]);
      pb.rect(x, y, 16, 16, C.void[0]);
      for (let j = 0; j < 7; j++) for (let i = 0; i < 16; i++) { const row = Math.floor(j / 3.5); let c = j < 2 ? S[2] : j < 4 ? S[1] : C.void[1]; if ((i + row * 4) % 8 === 0 && j < 5) c = S[0]; pb.px(x + i, y + j, c); }
      pb.px(x + 3, y + 9, C.void[1]); pb.px(x + 11, y + 12, C.void[1]);
      // broken lip
      pb.rect(x + 15, y + 6, 2, 3, S[3]); pb.px(x - 1, y + 10, S[3]); pb.px(x + 6, y - 1, S[4]);
    }
    // moss creeping through the seams and over whole patches (noise-shaped, dither only at the edges)
    const MB = [[30, 70, 26], [24, 130, 30], [40, 178, 34], [100, 182, 22], [150, 178, 18], [360, 72, 24], [356, 140, 30], [330, 182, 30], [260, 184, 20], [210, 60, 12], [120, 62, 14], [300, 60, 16], [250, 156, 9], [70, 110, 10]];
    const mossAt = (x, y) => { let v = 0; for (const [mx, my, mr] of MB) v += (mr * mr) / ((x - mx) ** 2 + (y - my) ** 2 + 1); return v * 0.9 - 0.75 + Math.sin(x * 0.31 + y * 0.23) * 0.12 + Math.sin(x * 0.13 - y * 0.19) * 0.12; };
    for (let y = FY; y < PH; y++) for (let x = WL; x < WR; x++) {
      const v = hex32(pb.get(x, y)), m = mossAt(x, y);
      const tex = Math.sin(x * 1.3 + Math.sin(y * 0.9) * 2) + Math.sin(y * 1.1 + x * 0.4);
      if (v === S[1] || v === S[2]) { if (m > 0.1) pb.px(x, y, m > 0.6 ? C.moss[1] : C.moss[0]); }
      else if (m > 0.85 || (m > 0.6 && dth(x, y, (m - 0.6) * 4))) {
        let c = C.moss[1]; if (tex > 0.9) c = C.moss[2]; if (tex < -1.2) c = C.moss[0];
        if (m < 0.95 && mossAt(x, y - 1) < m) c = C.moss[2]; // lit upper rim of each patch
        if (m > 1.6 && tex > 1.4) c = C.moss[3];
        pb.px(x, y, c);
      }
    }
    // grass tufts in the moss
    for (let i = 0; i < 120; i++) { const x = WL + r() * (WR - WL) | 0, y = FY + 6 + r() * (PH - FY - 6) | 0; if (mossAt(x, y) > 0.75) { pb.px(x, y, C.moss[4]); pb.px(x - 1, y + 1, C.moss[3]); pb.px(x + 1, y + 1, C.moss[3]); } }

    // =====================================================================
    // WALLS: top wall face with alcoves, the locked door, side wall tops
    // =====================================================================
    // side walls seen from above (thick, mossy tops, with an inner face shadow)
    for (const [x0, x1, face] of [[0, WL, WL - 3], [WR, w, WR]]) {
      for (let y = 0; y < PH; y++) for (let x = x0; x < x1; x++) {
        const bx = (x + (Math.floor(y / 8) & 1) * 6) % 12, by = y % 8;
        let c = S[2]; if (by === 0 || bx === 0) c = S[3]; if (by === 7 || bx === 11) c = S[1];
        pb.px(x, y, c);
      }
      pb.rect(face, 0, 3, PH, S[1]); pb.rect(x0 === 0 ? face : face, 0, 1, PH, x0 === 0 ? S[0] : S[4]);
    }
    // top wall: dark top surface, then the front face of big blocks
    pb.rect(0, 0, w, 8, S[1]);
    for (let x = 0; x < w; x++) { if ((x * 7) % 5 < 3) pb.px(x, 7, S[2]); }
    for (let y = 8; y < FY; y++) for (let x = WL - 3; x < WR + 3; x++) {
      const row = Math.floor((y - 8) / 8), bx = (x + (row & 1) * 10) % 20, by = (y - 8) % 8;
      let c = S[3]; if (by === 0) c = S[5]; else if (by === 1 || bx === 0) c = S[4]; if (by === 7 || bx === 19) c = S[1]; else if (by === 6) c = S[2];
      pb.px(x, y, c);
    }
    // the wall foot casts a soft shadow onto the floor; corners darker (ambient occlusion)
    remap(pb, WL, FY, WR - WL, 6, DARK, 1, (x, y) => y < FY + 3 || dth(x, y, 0.5));
    remap(pb, WL, FY, 8, PH - FY, DARK, 0.5); remap(pb, WR - 8, FY, 8, PH - FY, DARK, 0.5);
    // alcoves with idols, torches between
    this._c.FY = FY; this._c.WL = WL; this._c.WR = WR;
    this.wallDecor();
    this.room();
    this.actors();
    this.hud();
    pb.snap(PAL);
    pb.present(ctx);
    this.info = 'colours=' + pb.countColours();
  },
  wallDecor() {
    const { pb, w, h, r, PH, OL, C, dth, DARK, LIGHT, remap, shadeInto, part, FY, WL, WR } = this._c;
    const S = C.st;
    // ---- alcoves ----
    const alc = [52, 112, 272, 332];
    for (const ax of alc) {
      // arched niche
      pb.rect(ax - 13, 14, 26, FY - 16, S[1]); pb.disc(ax, 15, 13, S[1]);
      pb.rect(ax - 11, 15, 22, FY - 17, C.void[1]); pb.disc(ax, 16, 11, C.void[1]);
      pb.rect(ax - 11, FY - 6, 22, 4, S[2]); pb.rect(ax - 11, FY - 6, 22, 1, S[4]);
      // gold trim on the arch
      for (let a = Math.PI; a <= Math.PI * 2 + 0.01; a += 0.06) pb.px(Math.round(ax + Math.cos(a) * 13), Math.round(15 + Math.sin(a) * 13), C.gold[2]);
      pb.rect(ax - 14, 15, 1, FY - 18, C.gold[2]); pb.rect(ax + 13, 15, 1, FY - 18, C.gold[1]);
    }
    // ---- idols (our own): owl-toad with gem eyes, and a coiled serpent totem ----
    const I = new PB(w, h);
    function owlToad(x, base) {
      part(I, C.jade, (m, c) => { m.rect(x - 8, base - 4, 16, 4, c); }, { mid: 1 });            // plinth
      part(I, C.jade, (m, c) => { m.ell(x, base - 13, 8, 9, c); }, { mid: 2, hi: true, dw: 2 }); // round belly-body
      part(I, C.jade, (m, c) => { m.ell(x, base - 24, 7, 5.5, c); m.poly([[x - 7, base - 27], [x - 9, base - 34], [x - 3, base - 29]], c); m.poly([[x + 7, base - 27], [x + 9, base - 34], [x + 3, base - 29]], c); }, { mid: 2, hi: true });
      // gem eyes in gold rings, wide flat mouth, little arms on the belly
      for (const ex of [x - 3, x + 3]) { I.disc(ex, base - 25, 2.2, C.gold[3]); I.px(ex, base - 25, C.red[2]); I.px(ex - 1, base - 26, C.gold[5]); }
      I.rect(x - 4, base - 21, 9, 1, C.jade[0]); I.px(x - 5, base - 22, C.jade[0]); I.px(x + 5, base - 22, C.jade[0]);
      I.line(x - 6, base - 14, x - 2, base - 11, C.jade[1]); I.line(x + 6, base - 14, x + 2, base - 11, C.jade[1]);
      I.rect(x - 7, base - 7, 14, 1, C.gold[2]); I.px(x, base - 7, C.gold[4]);
      I.ring(x, base - 13, 2.5, C.jade[1]);
    }
    function serpent(x, base) {
      part(I, C.jade, (m, c) => { m.rect(x - 8, base - 4, 16, 4, c); }, { mid: 1 });
      for (const [dy, rx] of [[-7, 8], [-13, 7], [-19, 6]]) part(I, C.jade, (m, c) => m.ell(x, base + dy, rx, 3.5, c), { mid: 2, hi: true });
      part(I, C.jade, (m, c) => { m.ell(x + 1, base - 27, 5, 4.5, c); m.poly([[x - 3, base - 30], [x + 1, base - 37], [x + 4, base - 30]], c); }, { mid: 2, hi: true });
      I.px(x + 3, base - 28, C.gold[4]); I.px(x - 1, base - 28, C.gold[4]); I.rect(x - 1, base - 25, 5, 1, C.jade[0]);
      I.line(x + 2, base - 24, x + 3, base - 22, C.red[2]);
      for (const dy of [-7, -13, -19]) { I.px(x - 3, base + dy, C.gold[3]); I.px(x + 3, base + dy, C.gold[3]); }
      I.rect(x - 7, base - 4, 14, 1, C.gold[2]);
    }
    owlToad(52, FY - 5); serpent(112, FY - 5); serpent(272, FY - 5); owlToad(332, FY - 5);
    pb.draw(I.outline(OL));
    // ---- torches between the alcoves, with warm light falloff on the wall and floor ----
    const torches = [[82, 26], [142, 26], [242, 26], [302, 26]];
    const WARM = {}; for (const k of ['jade', 'moss', 'gold', 'root']) { const rr = C[k]; for (let i = 0; i < rr.length - 1; i++) WARM[rr[i]] = rr[i + 1]; }
    for (let i = 0; i < C.st.length; i++) WARM[C.st[i]] = C.stw[Math.min(7, i + 1)];
    for (let i = 0; i < 7; i++) WARM[C.stw[i]] = C.stw[i + 1];
    for (const [tx, ty] of torches) {
      const W0 = {}; for (let i = 0; i < C.st.length; i++) W0[C.st[i]] = C.stw[i];
      remap(pb, tx - 32, ty - 24, 64, 76, W0, 1, (x, y) => { const d = Math.hypot(x - tx, (y - ty) * 1.1) / 32; return d < 1 && dth(x, y, (1 - d) * 1.7); });
      remap(pb, tx - 14, ty - 12, 28, 34, WARM, 1, (x, y) => { const d = Math.hypot(x - tx, (y - ty) * 1.1) / 14; return d < 1 && dth(x, y, (1 - d) * 1.4); });
    }
    this._c.WARM = WARM;
    for (const [tx, ty] of torches) {
      pb.rect(tx - 2, ty + 2, 5, 3, C.gold[2]); pb.rect(tx - 2, ty + 2, 5, 1, C.gold[4]); pb.rect(tx - 1, ty + 5, 3, 6, C.gold[1]); pb.px(tx, ty + 11, C.gold[1]);
      pb.rect(tx - 3, ty, 7, 2, C.gold[3]);
      // flame: tall, layered, flickering tongues
      pb.poly([[tx - 4, ty], [tx - 2, ty - 7], [tx, ty - 12], [tx + 2, ty - 6], [tx + 4, ty]], C.fire[1]);
      pb.poly([[tx - 3, ty], [tx - 1, ty - 6], [tx, ty - 9], [tx + 2, ty - 4], [tx + 3, ty]], C.fire[2]);
      pb.poly([[tx - 2, ty], [tx, ty - 6], [tx + 2, ty]], C.fire[3]); pb.rect(tx - 1, ty - 2, 2, 2, C.fire[4]);
      pb.px(tx + 2, ty - 14, C.fire[2]); pb.px(tx - 2, ty - 11, C.fire[3]);
    }
    this._c.torches = torches;
    // ---- the locked door in the middle of the top wall ----
    const dx = 192, D = new PB(w, h);
    part(D, C.st, (m, c) => { m.rect(dx - 24, 8, 48, FY - 8, c); }, { mid: 4, hi: true });
    part(D, C.gold, (m, c) => { m.rect(dx - 20, 18, 40, FY - 18, c); m.disc(dx, 19, 20, c); }, { mid: 2, hi: true });
    part(D, C.st, (m, c) => { m.rect(dx - 17, 20, 34, FY - 20, c); m.disc(dx, 21, 17, c); }, { mid: 3 });
    // two door leaves with a seam and carved idol face
    D.rect(dx, 6, 1, FY - 6, S[1]);
    for (let y = 12; y < FY; y += 9) { D.rect(dx - 16, y, 32, 1, S[2]); }
    D.ring(dx, 32, 7, C.gold[2]); D.ring(dx, 32, 4, C.gold[1]); D.disc(dx - 2, 31, 1.4, C.jade[3]); D.disc(dx + 2, 31, 1.4, C.jade[3]); D.rect(dx - 2, 35, 5, 1, C.gold[1]);
    // the lock plate: three keyholes, one already filled (lit gold), the counters of the door
    part(D, C.gold, (m, c) => m.rect(dx - 14, 42, 28, 9, c), { mid: 2, hi: true });
    for (let i = 0; i < 3; i++) {
      const kx = dx - 9 + i * 9; D.rect(kx - 3, 44, 6, 5, OL);
      if (i === 0) { D.rect(kx - 2, 45, 4, 3, C.gold[4]); D.px(kx, 45, C.gold[5]); }
      else { D.rect(kx - 2, 45, 4, 3, C.void[1]); D.px(kx, 45, C.gold[1]); D.px(kx, 46, C.gold[1]); }
    }
    // padlock chains across the door
    for (let x = dx - 18; x <= dx + 18; x += 3) { const y = 26 + Math.round(Math.abs(x - dx) * 0.25); D.px(x, y, C.st[6]); D.px(x + 1, y, C.st[4]); }
    pb.draw(D.outline(OL));
    // steps up to the door
    for (let i = 0; i < 2; i++) { pb.rect(dx - 22 + i * 3, FY + i * 3, 44 - i * 6, 3, i ? S[4] : S[5]); pb.rect(dx - 22 + i * 3, FY + i * 3 + 2, 44 - i * 6, 1, S[2]); }
    // vines hanging over the top wall, roots over the wall top
    for (const [vx, len] of [[30, 30], [70, 18], [96, 36], [160, 22], [226, 28], [258, 16], [316, 34], [352, 24]]) {
      for (let i = 0; i < len; i++) { const x = Math.round(vx + Math.sin(i * 0.25) * 1.5); pb.px(x, 4 + i, C.moss[1]); if (i % 3 === 1) { pb.px(x + 1, 4 + i, C.moss[3]); pb.px(x + 2, 3 + i, C.moss[4]); } if (i % 5 === 3) pb.px(x - 1, 4 + i, C.moss[2]); }
    }
    for (let x = 0; x < w; x++) { const k = (x * 13) % 9; if (k < 4) pb.px(x, 8 + (k === 0 ? 1 : 0), C.moss[2]); if (k < 2) pb.px(x, 7, C.moss[3]); }
  },
  room() {
    const { pb, w, h, r, PH, OL, C, dth, DARK, LIGHT, remap, shadeInto, part, FY, WL, WR } = this._c;
    const S = C.st;
    const thick = (b, x0, y0, x1, y1, r0, r1, col) => { const n = Math.ceil(Math.hypot(x1 - x0, y1 - y0) * 2) + 1; for (let i = 0; i <= n; i++) { const t = i / n; b.disc(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, r0 + (r1 - r0) * t, col); } };
    this._c.thick = thick;
    // ---- the shaft of sunlight through the broken ceiling (warm patch on the floor) ----
    const SUN = {}; for (let i = 0; i < 7; i++) SUN[C.st[i]] = C.stw[i + 1]; for (let i = 0; i < 5; i++) SUN[C.moss[i]] = C.moss[i + 1];
    const sx = 162, sy = 126;
    remap(pb, sx - 40, sy - 30, 80, 60, SUN, 1, (x, y) => { const d = Math.hypot((x - sx) / 34, (y - sy) / 24 + (x - sx) * 0.004); return d < 1 && dth(x, y, (1 - d) * 2.2); });
    remap(pb, sx - 20, sy - 14, 40, 28, SUN, 1, (x, y) => { const d = Math.hypot((x - sx) / 18, (y - sy) / 12); return d < 1 && dth(x, y, (1 - d) * 1.6); });
    this._c.SUN = SUN; this._c.sun = [sx, sy];
    // ---- pressure plates (gold-rimmed) ----
    const plate = (x, y, on) => {
      pb.rect(x + 1, y + 1, 14, 14, S[1]); pb.rect(x + 2, y + 2, 12, 12, on ? C.gold[3] : C.gold[1]); pb.rect(x + 3, y + 3, 10, 10, on ? C.gold[4] : S[2]);
      pb.rect(x + 2, y + 2, 12, 1, on ? C.gold[5] : C.gold[2]); pb.rect(x + 2, y + 13, 12, 1, C.gold[0]);
      pb.ring(x + 8, y + 8, 3.5, on ? C.gold[2] : C.gold[1]); pb.px(x + 8, y + 8, on ? C.gold[5] : C.gold[2]);
    };
    const T = (tx, ty) => [WL + tx * 16, FY + ty * 16];
    this._c.T = T;
    plate(...T(14, 4), false); plate(...T(17, 1), true); plate(...T(5, 1), false);
    // a glowing hint: dotted line of light from the empty plate toward the door
    const [p1x, p1y] = T(14, 4);
    // spike trap tiles: a row of holes with spikes half up
    for (let k = 0; k < 3; k++) {
      const [tx0, ty0] = T(8 + k, 6);
      pb.rect(tx0 + 1, ty0 + 1, 14, 14, S[2]); pb.rect(tx0 + 1, ty0 + 1, 14, 1, S[1]);
      for (let j = 0; j < 3; j++) for (let i = 0; i < 3; i++) {
        const x = tx0 + 3 + i * 5, y = ty0 + 4 + j * 4;
        pb.rect(x - 1, y, 3, 2, C.void[0]);
        if ((k + i + j) % 2 === 0) { pb.px(x, y - 2, C.st[6]); pb.px(x, y - 1, C.st[5]); pb.px(x - 1, y, C.st[3]); pb.px(x + 1, y, C.st[2]); pb.px(x, y, C.st[4]); }
      }
    }
    // ---- scrape marks on the floor behind the pushed block ----
    const [bx, by] = T(12, 4);
    for (const yy of [by + 13, by + 15]) for (let x = bx - 30; x < bx; x++) { if ((x * 3) % 7 < 5) { pb.px(x, yy, S[1]); pb.px(x, yy - 1, S[5]); } }
    // ---- big roots crawling in from the walls ----
    const RT = new PB(w, h);
    const root = (pts, r0, r1) => { for (let i = 0; i < pts.length - 1; i++) { const t0 = i / (pts.length - 1), t1 = (i + 1) / (pts.length - 1); thick(RT, pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1], r0 + (r1 - r0) * t0, r0 + (r1 - r0) * t1, '#fff'); } };
    root([[6, 10], [16, 30], [30, 52], [36, 70], [52, 82], [70, 86]], 5, 1.2);
    root([[30, 52], [22, 80], [30, 104], [26, 124]], 3, 1);
    root([[36, 70], [44, 96], [64, 110]], 2.4, 0.8);
    root([[w - 4, 120], [w - 26, 128], [w - 40, 142], [w - 62, 146], [w - 76, 160]], 4.6, 1);
    root([[w - 40, 142], [w - 46, 166], [w - 40, 182]], 2.6, 1);
    root([[w - 8, 6], [w - 18, 24], [w - 30, 44], [w - 30, 60]], 3.6, 1.2);
    root([[80, 182], [96, 170], [118, 172], [132, 164]], 3.2, 1);
    const RP = new PB(w, h);
    shadeInto(RP, RT, C.root, { mid: 2, hi: true, dw: 2 });
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (RT.get(x, y) && (x * 7 + y * 3) % 11 === 0 && RT.get(x, y - 1) && RT.get(x, y + 1)) RP.px(x, y, C.root[1]);
    // moss on the roots' tops
    for (let y = 1; y < h; y++) for (let x = 0; x < w; x++) if (RT.get(x, y) && !RT.get(x, y - 1) && (x * 11) % 5 < 2) RP.px(x, y, C.moss[2]);
    pb.draw(RP.outline(OL));
    // roots cast a short cool shadow down-right
    for (let y = 0; y < PH - 2; y++) for (let x = 0; x < w - 2; x++) if (!RT.get(x, y) && RT.get(x - 1, y - 2)) { const v = pb.get(x, y); const to = DARK[hex32(v)]; if (to && to !== OL && y > FY) pb.px(x, y, to); }
    // ---- urns in the corners (one broken) ----
    const U = new PB(w, h);
    const urn = (x, y) => {
      part(U, C.stw.slice(1, 6), (m, c) => { m.ell(x, y, 6, 7, c); m.rect(x - 3, y - 10, 6, 4, c); }, { mid: 2, hi: true, dw: 2 });
      U.rect(x - 4, y - 11, 8, 2, C.stw[5]); U.rect(x - 3, y - 10, 6, 1, C.stw[1]);
      U.rect(x - 6, y - 2, 12, 2, C.gold[2]); U.rect(x - 6, y - 2, 12, 1, C.gold[3]);
      U.px(x - 3, y + 2, C.stw[1]); U.px(x + 2, y - 4, C.stw[1]);
    };
    urn(36, FY + 12); urn(50, FY + 18); urn(w - 36, FY + 14);
    // broken urn: shards + spilled coins
    for (const [x, y] of [[w - 52, 174], [w - 46, 177], [w - 56, 178]]) { U.poly([[x, y], [x + 4, y - 2], [x + 5, y + 2]], C.stw[3]); U.px(x + 1, y, C.stw[5]); }
    for (const [x, y] of [[w - 60, 172], [w - 50, 170]]) { U.rect(x, y, 2, 2, C.gold[3]); U.px(x, y, C.gold[5]); }
    pb.draw(U.outline(OL));
    // contact shadows under the urns
    for (const [x, y] of [[36, FY + 20], [50, FY + 26], [w - 36, FY + 22]]) remap(pb, x - 7, y - 1, 14, 3, DARK, 1, (xx, yy) => ((xx - x - 1) / 7) ** 2 + (yy - y) ** 2 / 2.5 < 1);
  },
  actors() {
    const { pb, w, h, r, PH, OL, C, dth, DARK, LIGHT, remap, shadeInto, part, FY, WL, WR, T, thick } = this._c;
    const S = C.st;
    const A = new PB(w, h);
    // ---- pushable blocks (3/4 view: top + front face), carved sun glyph, gold studs ----
    const block = (tx, ty, lit) => {
      const [x, y] = T(tx, ty);
      // cast shadow to the lower right
      remap(pb, x + 2, y + 10, 17, 8, DARK, 1); remap(pb, x + 16, y + 2, 3, 10, DARK, 0.5);
      part(A, [S[2], S[4], S[5], S[6]], (m, c) => m.rect(x, y - 6, 16, 16, c), { mid: 1, hi: true });
      part(A, [S[0], S[1], S[2], S[3]], (m, c) => m.rect(x, y + 10, 16, 6, c), { mid: 2 });
      A.rect(x, y + 10, 16, 1, S[3]);
      A.ring(x + 8, y + 2, 4.5, S[2]); A.ring(x + 8, y + 2, 2, lit ? C.jade[4] : S[2]); A.px(x + 8, y + 2, lit ? C.jade[5] : S[3]);
      for (const [dx, dy] of [[8, -4], [8, 8], [1, 2], [15, 2]]) A.px(x + dx - (dx === 15 ? 1 : 0), y + dy - (dy === 8 ? 1 : 0), S[2]);
      for (const [dx, dy] of [[1, -5], [14, -5], [1, 8], [14, 8]]) { A.px(x + dx, y + dy, C.gold[3]); }
      A.rect(x + 3, y + 12, 10, 2, S[1]); A.px(x + 3, y + 12, S[3]);
      if (lit) for (let i = 0; i < 16; i += 2) A.px(x + i, y + 15, C.jade[3]);
      // moss on the top edge
      for (let i = 0; i < 16; i += 3) A.px(x + i + ((tx + ty) % 2), y - 6, C.moss[2]);
    };
    block(4, 3); block(6, 6); block(17, 1, true); block(12, 4);
    // dust where the pushed block grinds forward
    const [bx, by] = T(12, 4);
    // ---- gems (pickups): emerald, ruby, sapphire, amethyst on a pedestal in the sunbeam ----
    const gem = (x, y, ramp) => {
      remap(pb, x - 3, y + 4, 9, 3, DARK, 1, (xx, yy) => ((xx - x - 1) / 4) ** 2 + (yy - y - 5) ** 2 / 2 < 1);
      A.poly([[x - 4, y - 1], [x - 2, y - 4], [x + 2, y - 4], [x + 4, y - 1], [x, y + 4]], ramp[1]);
      A.poly([[x - 4, y - 1], [x - 2, y - 4], [x, y - 4], [x - 1, y - 1]], ramp[2]); A.poly([[x - 4, y - 1], [x - 1, y - 1], [x, y + 4]], ramp[2]);
      A.poly([[x + 1, y - 1], [x + 4, y - 1], [x, y + 4]], ramp[0]);
      A.rect(x - 3, y - 2, 7, 1, ramp[3]); A.px(x - 2, y - 3, C.white);
      // sparkle
      A.px(x + 4, y - 6, C.white); A.px(x + 3, y - 6, ramp[3]); A.px(x + 5, y - 6, ramp[3]); A.px(x + 4, y - 7, ramp[3]); A.px(x + 4, y - 5, ramp[3]);
    };
    gem(52, 152, [C.jade[1], C.jade[3], C.jade[4], C.jade[5]]);
    gem(334, 104, C.red); gem(150, 74, C.blue);
    // amethyst on a little gold pedestal in the sunbeam
    const [sx, sy] = [148, 122];
    part(A, C.gold, (m, c) => { m.rect(sx - 5, sy + 2, 10, 4, c); m.rect(sx - 3, sy - 1, 6, 3, c); }, { mid: 2, hi: true });
    A.rect(sx - 5, sy + 5, 10, 1, C.gold[0]);
    gem(sx, sy - 5, C.purp);
    // ---- the golden key, lying in the moss ----
    { const kx = 318, ky = 160;
      remap(pb, kx - 2, ky + 3, 14, 3, DARK, 1);
      A.ring(kx + 2, ky, 3, C.gold[3]); A.px(kx + 1, ky - 1, C.gold[5]); A.rect(kx + 5, ky, 8, 2, C.gold[3]); A.rect(kx + 5, ky, 8, 1, C.gold[4]); A.rect(kx + 10, ky + 2, 1, 2, C.gold[2]); A.rect(kx + 12, ky + 2, 1, 3, C.gold[2]);
      A.px(kx + 14, ky - 4, C.white); A.px(kx + 13, ky - 4, C.gold[4]); A.px(kx + 15, ky - 4, C.gold[4]); A.px(kx + 14, ky - 5, C.gold[4]); A.px(kx + 14, ky - 3, C.gold[4]); }
    // ---- a jade snake peeking out of the pit ----
    { const [px0, py0] = T(16, 5);
      thick(A, px0 + 6, py0 + 12, px0 + 8, py0 + 4, 2, 2, C.jade[2]);
      part(A, C.jade, (m, c) => { m.ell(px0 + 9, py0 + 2, 4, 3, c); }, { mid: 2, hi: true });
      A.px(px0 + 10, py0 + 1, C.gold[4]); A.px(px0 + 7, py0 + 1, C.gold[4]);
      A.line(px0 + 13, py0 + 3, px0 + 15, py0 + 3, C.red[2]); A.px(px0 + 16, py0 + 2, C.red[2]); A.px(px0 + 16, py0 + 4, C.red[2]);
      for (let i = 0; i < 3; i++) A.px(px0 + 6, py0 + 6 + i * 2, C.jade[4]);
    }
    // ---- a jade scarab scuttling along the right side ----
    { const ex = 258, ey = 92;
      part(A, C.jade, (m, c) => m.ell(ex, ey, 4, 5, c), { mid: 2, hi: true });
      A.line(ex, ey - 4, ex, ey + 4, C.jade[0]); A.px(ex - 2, ey - 2, C.jade[5]);
      part(A, C.gold, (m, c) => m.ell(ex, ey - 6, 2.5, 1.8, c), { mid: 2 });
      for (const d of [-1, 1]) { A.line(ex + d * 4, ey - 2, ex + d * 6, ey - 4, C.jade[0]); A.line(ex + d * 4, ey + 1, ex + d * 6, ey + 1, C.jade[0]); A.line(ex + d * 4, ey + 3, ex + d * 6, ey + 6, C.jade[0]); }
      A.px(ex - 1, ey - 8, C.gold[3]); A.px(ex + 1, ey - 8, C.gold[3]); A.px(ex - 2, ey - 9, C.gold[3]); A.px(ex + 2, ey - 9, C.gold[3]);
      remap(pb, ex - 4, ey + 4, 10, 3, DARK, 1); }
    pb.draw(A.outline(OL));

    // ---- the explorer: pith helmet, khaki shirt, red scarf, pushing the block (sprite map, facing right) ----
    const HERO = [
      '......dddddd.......',
      '....dHHHHHHhd......',
      '...dHHHHHHhhhd.....',
      '...dbbbbbbbbbd.....',
      '.dddhHhhhhhhhhdd...',
      'dhhhhhhhhhhhhhhhd..',
      '.ddddSSSSSSSsddd...',
      '....dSSSSSeSSs.....',
      '....dSSSSSSSSSs....',
      '....ddSSSSSsss.....',
      '.....RRRRRRrr......',
      '...KKKKKKKkkkSSSS..',
      '..KKKKKKkkkkkSSSSs.',
      '..KKKKKKkkkqq.sss..',
      '..qKKKkkkkqq.......',
      '...qqqqqqqq........',
      '...PPPPPpppP.......',
      '..PPPpp.PPPP.......',
      '.PPPp....PPPP......',
      'BBBB......BBBB.....',
      'BBBBB.....BBBBB....',
    ];
    const HC = { d: C.helm[0], H: C.helm[3], h: C.helm[2], b: C.scarf[1], S: C.skin[2], s: C.skin[1], e: OL, R: C.scarf[2], r: C.scarf[1], K: C.khaki[3], k: C.khaki[2], q: C.khaki[1], P: C.pants[2], p: C.pants[1], B: C.boot[1] };
    const X = new PB(w, h), hx = bx - 16, hy = by - 9;
    HERO.forEach((row, j) => { for (let i = 0; i < row.length; i++) { const ch = row[i]; if (ch !== '.') X.px(hx + i, hy + j, HC[ch]); } });
    // backpack and a coiled rope on the back
    part(X, C.khaki, (m, c) => m.rect(hx - 1, hy + 11, 4, 5, c), { mid: 1 });
    X.ring(hx + 1, hy + 13, 2, C.helm[1]);
    // boots' soles, helmet highlight, rim light from the sunbeam on the left
    X.rect(hx, hy + 20, 5, 1, C.boot[0]); X.rect(hx + 10, hy + 20, 5, 1, C.boot[0]);
    X.rim(v => ({ [C.khaki[3]]: C.khaki[3], [C.khaki[2]]: C.khaki[3], [C.helm[2]]: C.helm[3], [C.pants[2]]: C.pants[2], [C.pants[1]]: C.pants[2], [C.skin[2]]: C.skin[3] }[v] || v), -1, 0);
    // contact shadow under the explorer
    remap(pb, hx - 1, hy + 19, 18, 4, DARK, 1, (x, y) => ((x - hx - 8) / 9) ** 2 + ((y - hy - 21) / 1.6) ** 2 < 1);
    pb.draw(X.outline(OL));
    // dust where the pushed block grinds forward (soft puffs, checker-dithered)
    { const DU = new PB(w, h); for (const [dx, dy, rr, c] of [[18, 14, 2.5, C.stw[5]], [21, 11, 2, C.stw[6]], [20, 16, 1.8, C.stw[6]], [23, 14, 1.4, C.stw[5]]]) DU.disc(bx + dx, by + dy, rr, c); pb.drawChecker(DU); pb.px(bx + 24, by + 9, C.stw[7]); pb.px(bx + 25, by + 15, C.stw[6]); }
    // effort sweat drops
    pb.px(hx + 16, hy + 4, C.white); pb.px(hx + 17, hy + 3, C.blue[3]); pb.px(hx + 15, hy + 1, C.blue[3]);
    // dust motes in the sunbeam
    for (let i = 0; i < 16; i++) { const x = sx - 22 + r() * 60 | 0, y = sy - 26 + r() * 40 | 0; pb.px(x, y, i % 3 ? C.stw[7] : C.gold[4]); }
    // ---- dark foreground: the low bottom wall top and leaves hanging over it ----
    const FG = new PB(w, h), fg = '#0a1a10', fg2 = '#123020';
    FG.rect(0, PH - 6, w, 6, fg2); for (let x = 0; x < w; x += 12) FG.rect(x, PH - 6, 1, 6, fg);
    const leaf = (x0, y0, len, ang, wd, col = fg) => { const ca = Math.cos(ang), sa = Math.sin(ang), pts = []; for (let t = 0; t <= 1.001; t += 0.1) pts.push([x0 + ca * len * t - sa * wd * Math.sin(t * Math.PI), y0 + sa * len * t + ca * wd * Math.sin(t * Math.PI)]); for (let t = 1; t >= -0.001; t -= 0.1) pts.push([x0 + ca * len * t + sa * wd * Math.sin(t * Math.PI) * 0.7, y0 + sa * len * t - ca * wd * Math.sin(t * Math.PI) * 0.7]); FG.poly(pts, col); FG.line(x0, y0, x0 + ca * len * 0.85, y0 + sa * len * 0.85, fg2); };
    leaf(-4, PH, 34, -0.7, 6); leaf(-2, PH, 26, -1.2, 5); leaf(8, PH, 22, -0.3, 4, fg2);
    leaf(w + 4, PH, 36, -2.4, 6); leaf(w + 2, PH, 26, -1.9, 5); leaf(w - 10, PH, 20, -2.9, 4, fg2);
    leaf(-4, 0, 30, 0.8, 5); leaf(w + 4, 0, 30, 2.3, 5);
    pb.draw(FG);
  },
  hud() {
    const { pb, w, h, PH, OL, C, part, dth } = this._c;
    const U = new PB(w, h), Hc = C.hud, G = C.gold;
    // carved stone bar with a gold trim and a vine pattern
    U.rect(0, PH, w, h - PH, Hc[1]);
    for (let x = 0; x < w; x++) for (let y = PH + 3; y < h - 2; y++) if (dth(x, y, 0.15) && (x + y) % 3 === 0) U.px(x, y, Hc[2]);
    U.rect(0, PH, w, 1, G[1]); U.rect(0, PH + 1, w, 1, G[3]); U.rect(0, PH + 2, w, 1, G[1]); U.rect(0, h - 2, w, 1, Hc[0]); U.rect(0, h - 1, w, 1, OL);
    for (let x = 4; x < w; x += 16) { U.px(x, PH + 1, G[4]); }
    function slot(x, y, ww, hh) {
      U.rect(x, y, ww, hh, OL); U.rect(x + 1, y + 1, ww - 2, hh - 2, Hc[0]);
      U.rect(x + 1, y + 1, ww - 2, 1, G[1]); U.rect(x + 1, y + hh - 2, ww - 2, 1, G[2]); U.rect(x + 1, y + 1, 1, hh - 2, G[1]); U.rect(x + ww - 2, y + 1, 1, hh - 2, G[2]);
      U.rect(x + 2, y + 2, ww - 4, hh - 4, Hc[2]); U.rect(x + 2, y + 2, ww - 4, 1, Hc[3]);
    }
    // ---- compass (left) ----
    const cx = 22, cy = PH + 16;
    U.disc(cx, cy, 13, OL); U.disc(cx, cy, 12, G[2]); U.disc(cx, cy, 11, G[1]); U.disc(cx - 0.5, cy - 0.5, 10, G[3]); U.disc(cx, cy, 9, Hc[0]); U.disc(cx, cy, 8, C.stw[1]);
    U.ring(cx, cy, 6, C.stw[2]);
    ptext(U, 'N', cx - 1, cy - 8, C.white); ptext(U, 'S', cx - 1, cy + 4, C.stw[5]); ptext(U, 'W', cx - 8, cy - 2, C.stw[5]); ptext(U, 'E', cx + 6, cy - 2, C.stw[5]);
    // needle pointing north-east (toward the door's key)
    U.line(cx, cy, cx + 4, cy - 4, C.red[2]); U.line(cx + 1, cy, cx + 4, cy - 3, C.red[1]); U.line(cx, cy, cx - 3, cy + 3, C.white); U.px(cx, cy, G[4]);
    U.px(cx - 6, cy - 7, G[5]); U.px(cx - 7, cy - 6, G[4]);
    // ---- portrait + health cells ----
    slot(40, PH + 6, 18, 20);
    const hx = 43, hy = PH + 10;
    U.rect(hx + 2, hy + 6, 8, 6, C.skin[2]); U.rect(hx + 2, hy + 11, 8, 1, C.skin[1]); U.px(hx + 7, hy + 8, OL); U.px(hx + 4, hy + 8, OL); U.rect(hx + 4, hy + 10, 4, 1, C.skin[1]);
    U.rect(hx + 1, hy, 10, 5, C.helm[2]); U.rect(hx + 2, hy - 1, 8, 1, C.helm[3]); U.rect(hx - 1, hy + 4, 14, 2, C.helm[1]); U.rect(hx + 1, hy + 3, 10, 1, C.scarf[1]); U.px(hx + 3, hy, C.helm[3]);
    U.rect(hx + 3, hy + 12, 6, 2, C.scarf[2]);
    for (let i = 0; i < 5; i++) {
      const x = 62 + i * 11, y = PH + 9;
      U.rect(x, y, 10, 14, OL); U.rect(x + 1, y + 1, 8, 12, Hc[0]);
      if (i < 4) { U.rect(x + 1, y + 1, 8, 12, C.jade[2]); U.rect(x + 1, y + 1, 8, 3, C.jade[4]); U.rect(x + 1, y + 1, 2, 12, C.jade[3]); U.rect(x + 1, y + 11, 8, 2, C.jade[1]); U.px(x + 2, y + 2, C.jade[5]); }
      else { U.rect(x + 1, y + 1, 8, 1, Hc[2]); U.px(x + 4, y + 6, Hc[3]); U.px(x + 5, y + 7, Hc[3]); }
      U.rect(x + 3, y - 2, 4, 2, OL); U.rect(x + 4, y - 1, 2, 1, G[2]);
    }
    // ---- keys ----
    const kx = 128, ky = PH + 12;
    U.ring(kx + 3, ky + 4, 3.5, OL); U.ring(kx + 3, ky + 4, 2.6, G[3]); U.px(kx + 2, ky + 2, G[5]);
    U.rect(kx + 6, ky + 3, 9, 3, OL); U.rect(kx + 6, ky + 4, 8, 1, G[3]); U.rect(kx + 11, ky + 5, 1, 3, G[2]); U.rect(kx + 13, ky + 5, 1, 2, G[2]);
    ptext(U, 'x1', kx + 18, ky + 1, C.white, 2, OL);
    // ---- gem counter: 3 of 10 ----
    const gx = 176, gy = PH + 16;
    U.poly([[gx - 7, gy - 2], [gx - 4, gy - 7], [gx + 4, gy - 7], [gx + 7, gy - 2], [gx, gy + 7]], OL);
    U.poly([[gx - 5, gy - 2], [gx - 3, gy - 5], [gx + 3, gy - 5], [gx + 5, gy - 2], [gx, gy + 5]], C.purp[1]);
    U.poly([[gx - 5, gy - 2], [gx - 3, gy - 5], [gx, gy - 5], [gx - 1, gy - 2]], C.purp[2]); U.poly([[gx + 1, gy - 2], [gx + 5, gy - 2], [gx, gy + 5]], C.purp[0]);
    U.rect(gx - 4, gy - 3, 8, 1, C.purp[3]); U.px(gx - 3, gy - 4, C.white);
    ptext(U, '3/10', gx + 11, gy - 5, C.white, 2, OL);
    // ---- room name plaque and the tool slot (right) ----
    const name = 'JADE HALL', nw = ptextW(name, 1);
    slot(w - 112, PH + 5, nw + 12, 24);
    ptext(U, name, w - 106, PH + 10, G[4], 1, OL);
    ptext(U, 'ROOM 4', w - 106, PH + 19, C.stw[5], 1, OL);
    slot(w - 64, PH + 5, 26, 24);
    // tool: a machete
    { const x0 = w - 58, y0 = PH + 24;
      for (let i = 0; i < 5; i++) { U.px(x0 + i, y0 - i, C.root[2]); U.px(x0 + i + 1, y0 - i, C.root[3]); }
      U.rect(x0 + 4, y0 - 6, 3, 2, G[2]);
      for (let i = 0; i < 10; i++) { const x = x0 + 6 + i, y = y0 - 6 - i; U.px(x, y, C.st[6]); U.px(x + 1, y, C.st[7]); U.px(x, y + 1, C.st[4]); U.px(x + 1, y + 1, C.st[5]); U.px(x + 2, y + 1, C.st[3]); } }
    slot(w - 34, PH + 5, 26, 24);
    // second slot: a bomb-free "lantern"
    U.rect(w - 25, PH + 11, 8, 2, G[2]); U.rect(w - 26, PH + 13, 10, 10, OL); U.rect(w - 25, PH + 14, 8, 8, C.fire[2]); U.rect(w - 23, PH + 15, 4, 5, C.fire[3]); U.px(w - 22, PH + 16, C.fire[4]); U.rect(w - 26, PH + 23, 10, 2, G[1]);
    pb.draw(U);
  },
};
