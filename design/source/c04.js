// c04 Attack animation with smears: one original small pixel fighter ("Runa"), a 3-hit light combo in 15 frames,
// pale smear arcs, a teal blade trail, dust puffs, frame numbers and a timing strip. Honest pixel art: 480x270 x4.
function ckLoad() { return new Promise((res, rej) => { if (window.CKIT) return res(); const s = document.createElement('script'); s.src = 'ckit.js'; s.onload = res; s.onerror = () => rej(new Error('ckit.js missing')); document.head.appendChild(s); }); }

GENRES['04'] = {
  async draw(ctx) {
    await ckLoad();
    const w = 480, h = 270, pb = new PB(w, h);
    const R = ckRamp;
    const CW = 88, CH = 60, GY = 50, OX = 30;           // cell size, ground row and fighter origin inside a cell
    const COL = {
      bg: '#1c1a20', head: '#141218', cell: '#8c877f', cell2: '#958f86', floor: '#77716a', floor2: '#6a645e',
      smear: '#ece6d6', smear2: '#d6cfbe', trail: '#2ee0c8', trail2: '#a8fff0', dust: ['#8a7e70', '#b8ac98', '#ddd2bc'],
      skin: R('#f0c4a0'), hair: R('#2a2a40'), scarf: R('#ec7a2a'), coat: R('#2e3a64'), coatB: R('#232c4c'), pants: R('#b8b4c0'), pantsB: R('#8e8a98'),
      boot: R('#3a2a2a'), steel: ['#6a7488', '#c8d0dc', '#ffffff'], hilt: R('#c8a040'),
      ant: '#e8a83a', sm: '#2ec8b8', imp: '#e04a4a', rec: '#7a8494', idle: '#5a6a9a',
    };
    // ---------------- poses (x right, y up = negative; ground at 0) ----------------
    // hip, chest, head, front leg [knee, foot], back leg [knee, foot], front arm [elbow, hand], back arm [elbow, hand], sword angle, scarf angle
    const P = (o) => o;
    const poses = [
      P({ ph: 'idle', d: 4, hip: [0, -12], ch: [1, -21], hd: [2, -27], fl: [[4, -6], [6, 0]], bl: [[-3, -6], [-5, 0]], fa: [[5, -16], [8, -14]], ba: [[-2, -16], [-1, -12]], sw: -0.85, sc: 2.7 }),
      P({ ph: 'ant', d: 3, hip: [-2, -10], ch: [-4, -18], hd: [-4, -24], fl: [[4, -5], [8, 0]], bl: [[-6, -5], [-8, 0]], fa: [[-3, -14], [-8, -16]], ba: [[1, -15], [4, -13]], sw: Math.PI - 0.15, sc: 0.4 }),
      P({ ph: 'sm', d: 1, hip: [5, -10], ch: [9, -17], hd: [11, -23], fl: [[12, -5], [15, 0]], bl: [[0, -4], [-6, 0]], fa: [[13, -16], [17, -15]], ba: [[4, -15], [0, -12]], sw: 0.12, sc: 3.0,
        smear: { c: [8, -18], rx: 33, ry: 15, a0: -2.9, a1: 0.3, th: 0.72 }, dustAt: [[-6, 0, 1]] }),
      P({ ph: 'imp', d: 3, hip: [6, -10], ch: [10, -17], hd: [12, -23], fl: [[13, -5], [16, 0]], bl: [[1, -4], [-6, 0]], fa: [[15, -16], [20, -15]], ba: [[5, -15], [0, -13]], sw: 0.08, sc: 3.1,
        smear: { c: [9, -18], rx: 33, ry: 15, a0: -0.9, a1: 0.25, th: 0.4 }, spark: 1, dustAt: [[15, 0, 2]] }),
      P({ ph: 'rec', d: 4, hip: [4, -11], ch: [6, -20], hd: [7, -26], fl: [[10, -6], [13, 0]], bl: [[0, -5], [-4, 0]], fa: [[10, -15], [13, -12]], ba: [[2, -16], [0, -12]], sw: 0.65, sc: 2.5 }),
      P({ ph: 'ant', d: 3, hip: [2, -9], ch: [0, -16], hd: [1, -22], fl: [[8, -5], [11, 0]], bl: [[-3, -4], [-6, 0]], fa: [[-2, -11], [-5, -7]], ba: [[3, -13], [6, -11]], sw: Math.PI - 0.55, sc: 0.6 }),
      P({ ph: 'sm', d: 1, hip: [5, -12], ch: [7, -22], hd: [8, -28], fl: [[10, -6], [12, 0]], bl: [[1, -6], [-3, -1]], fa: [[10, -25], [12, -30]], ba: [[3, -20], [0, -17]], sw: -1.3, sc: 1.9,
        smear: { c: [8, -19], rx: 25, ry: 24, a0: 1.3, a1: -1.8, th: 0.68 }, lines: 'up' }),
      P({ ph: 'imp', d: 3, hip: [6, -15], ch: [8, -25], hd: [9, -31], fl: [[10, -9], [11, -3]], bl: [[3, -8], [0, -3]], fa: [[10, -29], [11, -34]], ba: [[4, -23], [1, -21]], sw: -1.62, sc: 1.7,
        smear: { c: [8, -20], rx: 25, ry: 24, a0: -0.5, a1: -1.8, th: 0.36 }, spark: 1 }),
      P({ ph: 'rec', d: 4, hip: [4, -11], ch: [5, -20], hd: [6, -26], fl: [[9, -6], [11, 0]], bl: [[-1, -5], [-4, 0]], fa: [[9, -21], [10, -24]], ba: [[2, -16], [0, -12]], sw: -0.8, sc: 2.4, dustAt: [[11, 0, 1], [-4, 0, 1]] }),
      P({ ph: 'ant', d: 6, hip: [0, -13], ch: [-2, -22], hd: [0, -28], fl: [[5, -7], [8, 0]], bl: [[-4, -6], [-7, 0]], fa: [[-2, -28], [-5, -32]], ba: [[1, -27], [-3, -31]], sw: -2.45, sc: 0.2, glint: 1 }),
      P({ ph: 'sm', d: 2, hip: [6, -14], ch: [10, -21], hd: [13, -25], fl: [[12, -9], [15, -3]], bl: [[2, -10], [-3, -6]], fa: [[15, -17], [19, -12]], ba: [[9, -18], [14, -13]], sw: 1.0, sc: 3.6,
        smear: { c: [9, -17], rx: 30, ry: 28, a0: -2.7, a1: 1.15, th: 0.75 }, lines: 'down' }),
      P({ ph: 'imp', d: 3, hip: [7, -8], ch: [12, -14], hd: [15, -18], fl: [[14, -5], [16, 0]], bl: [[1, -3], [-4, 0]], fa: [[16, -9], [20, -6]], ba: [[10, -11], [16, -7]], sw: 0.5, sc: 3.8,
        smear: { c: [10, -15], rx: 30, ry: 26, a0: 0.15, a1: 1.1, th: 0.42 }, burst: [35, 0], dustAt: [[30, 0, 3], [40, 0, 2], [-4, 0, 1]], crack: 1 }),
      P({ ph: 'imp', d: 4, hip: [7, -8], ch: [12, -14], hd: [15, -18], fl: [[14, -5], [16, 0]], bl: [[1, -3], [-4, 0]], fa: [[16, -9], [20, -6]], ba: [[10, -11], [16, -7]], sw: 0.5, sc: 3.2,
        dustAt: [[26, 0, 3], [44, -1, 3], [35, -4, 2]], crack: 1, pebbles: 1 }),
      P({ ph: 'rec', d: 5, hip: [4, -11], ch: [6, -19], hd: [7, -25], fl: [[10, -6], [12, 0]], bl: [[0, -5], [-4, 0]], fa: [[9, -14], [12, -11]], ba: [[2, -15], [0, -12]], sw: 0.95, sc: 2.6, dustAt: [[40, 0, 1]] }),
      P({ ph: 'idle', d: 4, hip: [0, -12], ch: [1, -21], hd: [2, -27], fl: [[4, -6], [6, 0]], bl: [[-3, -6], [-5, 0]], fa: [[5, -16], [8, -14]], ba: [[-2, -16], [-1, -12]], sw: -0.85, sc: 2.9 }),
    ];
    // ---------------- drawing helpers ----------------
    const smearPx = (cp, S, ox, oy) => { // crescent smear along an ellipse arc from a0 to a1 (thick near the leading end)
      const cx = ox + S.c[0], cy = oy + S.c[1], span = S.a1 - S.a0;
      for (let y = Math.floor(cy - S.ry - 2); y <= cy + S.ry + 2; y++) for (let x = Math.floor(cx - S.rx - 2); x <= cx + S.rx + 2; x++) {
        const dx = (x + 0.5 - cx) / S.rx, dy = (y + 0.5 - cy) / S.ry, rho = Math.hypot(dx, dy); if (rho > 1 || rho < 0.2) continue;
        let a = Math.atan2(dy, dx), t = null;
        for (const k of [-2, -1, 0, 1, 2]) { const tt = (a + k * Math.PI * 2 - S.a0) / span; if (tt >= 0 && tt <= 1) { t = tt; break; } }
        if (t === null) continue;
        const shape = Math.pow(Math.sin(Math.PI * Math.min(1, t * 0.95 + 0.02)), 0.6) * (0.35 + 0.65 * t);
        const inner = 1 - S.th * shape; if (rho < inner) continue;
        const u = (rho - inner) / (1 - inner + 1e-6);
        let col = u > 0.55 ? COL.smear : COL.smear2;
        if (u < 0.12 && (BAYER[y & 3][x & 3] + 0.5) / 16 > 0.5) continue;      // dithered soft inner edge
        if (rho > 0.93 && t > 0.25) col = t > 0.8 ? COL.trail2 : COL.trail;     // the blade trail on the outer rim
        cp.px(x, y, col);
      }
    };
    const dust = (cp, x, y, size, seed) => { // little round puffs with a dark underside
      const r = RNG(seed), n = 2 + size * 2;
      const m = new PB(CW, CH);
      for (let i = 0; i < n; i++) { const px = x + (r() - 0.5) * size * 7, py = y - r() * size * 2.5 - 1, rr = 1.6 + r() * size * 0.9; m.disc(px, py, rr, '#ffffff'); }
      for (let j = 0; j < CH; j++) for (let i = 0; i < CW; i++) if (m.d[j * CW + i]) {
        const top = !m.get(i, j - 1) || !m.get(i - 1, j), bot = !m.get(i, j + 1) || !m.get(i + 1, j + 1);
        cp.px(i, j, bot ? COL.dust[0] : top ? COL.dust[2] : COL.dust[1]);
      }
    };
    const burst = (cp, x, y) => { const pts = star(x, y, 9, 3.2, 7, -Math.PI / 2 + 0.2); cp.poly(pts, '#fff6c8'); cp.poly(star(x, y, 5, 2, 7, -Math.PI / 2 + 0.2), '#ffffff'); };
    const fighter = (p) => {
      const c = new CKChar(CW, CH), o = q => [OX + q[0], GY + q[1]];
      const hip = o(p.hip), ch = o(p.ch), hd = o(p.hd);
      const limb = (a, b, cc, r1, r2) => m => { ckCap(m, a[0], a[1], b[0], b[1], r1, r2); ckCap(m, b[0], b[1], cc[0], cc[1], r2, r2 * 0.85); };
      // scarf tails trail behind (follow-through): angle sc points where the tails fly
      const nk = [ch[0] - 0.5, ch[1] - 1.5];
      for (const [len, off] of [[11, 0], [8, 0.35]]) { const a = p.sc + off; c.part(m => ckCap(m, nk[0], nk[1], nk[0] + Math.cos(a) * len, nk[1] + Math.sin(a) * len * 0.6 + 2, 1.8, 1.1), COL.scarf, { sw: 1 }); }
      c.part(limb(o([p.ch[0] - 1, p.ch[1] + 1]), o(p.ba[0]), o(p.ba[1]), 1.8, 1.6), COL.coatB, { sw: 1 });
      c.part(m => m.disc(o(p.ba[1])[0], o(p.ba[1])[1], 1.6, '#fff'), COL.skin, { flat: true });
      c.part(limb(o([p.hip[0] - 1, p.hip[1]]), o(p.bl[0]), o(p.bl[1]), 2.2, 1.9), COL.pantsB, { sw: 1 });
      c.part(m => { const f = o(p.bl[1]); m.rect(f[0] - 2, f[1] - 2, 5, 2, '#fff'); }, COL.boot, { sw: 1 });
      // torso (a short jacket) and belt
      c.part(m => { ckCap(m, hip[0], hip[1], ch[0], ch[1], 3.6, 3.4); m.poly([[hip[0] - 4, hip[1] - 1], [hip[0] + 4, hip[1] - 1], [hip[0] + 5, hip[1] + 3], [hip[0] - 4, hip[1] + 3]], '#fff'); }, COL.coat, { sw: 2 });
      c.part(m => ckThick(m, hip[0] - 3, hip[1] - 1, hip[0] + 3, hip[1] - 1, 2), R('#c83a3a'), { flat: true, noLine: true });
      c.part(limb(o([p.hip[0] + 1, p.hip[1]]), o(p.fl[0]), o(p.fl[1]), 2.4, 2.0), COL.pants, { sw: 1 });
      c.part(m => { const f = o(p.fl[1]); m.rect(f[0] - 2, f[1] - 2, 5, 2, '#fff'); }, COL.boot, { sw: 1 });
      // head: round, hair tuft, headband, one eye looking right
      c.part(m => m.disc(hd[0], hd[1], 4.6, '#fff'), COL.skin, { sw: 1 });
      c.part(m => { m.disc(hd[0] - 1, hd[1] - 1.5, 4.8, '#fff'); m.poly([[hd[0] - 4, hd[1] - 4], [hd[0] - 9, hd[1] - 6], [hd[0] - 5, hd[1] - 1]], '#fff'); }, COL.hair, { sw: 1, cut: m => m.rect(hd[0] + 1, hd[1] - 1, 6, 6, '#fff') });
      c.part(m => m.rect(hd[0] - 4, hd[1] - 3, 8, 1, '#fff'), COL.scarf, { flat: true, noLine: true });
      c.px(hd[0] + 2, hd[1], '#1a1020'); c.px(hd[0] + 2, hd[1] + 1, '#1a1020'); c.px(hd[0] + 3, hd[1] + 2, COL.skin[0]);
      // scarf wrap around the neck
      c.part(m => m.ell(nk[0], nk[1], 3.4, 1.8, '#fff'), COL.scarf, { sw: 1 });
      // sword from the front hand
      const hn = o(p.fa[1]), ca = Math.cos(p.sw), sa = Math.sin(p.sw);
      c.part(m => ckThick(m, hn[0] + ca * 2, hn[1] + sa * 2, hn[0] + ca * 15, hn[1] + sa * 15, 2), COL.steel, { sw: 1 });
      c.part(m => ckThick(m, hn[0] + ca * 3, hn[1] + sa * 3, hn[0] + ca * 14, hn[1] + sa * 14, 1), [COL.steel[2], COL.steel[2], COL.steel[2]], { flat: true, noLine: true });
      c.part(m => ckThick(m, hn[0] + ca * 2 - sa * 2, hn[1] + sa * 2 + ca * 2, hn[0] + ca * 2 + sa * 2, hn[1] + sa * 2 - ca * 2, 1), COL.hilt, { flat: true });
      c.part(m => ckThick(m, hn[0] - ca * 3, hn[1] - sa * 3, hn[0], hn[1], 2), R('#5a2e2a'), { flat: true });
      // front arm over everything
      c.part(limb(o([p.ch[0] + 1, p.ch[1] + 1]), o(p.fa[0]), hn, 2.0, 1.7), COL.coat, { sw: 1 });
      c.part(m => m.disc(hn[0], hn[1], 1.7, '#fff'), COL.skin, { sw: 1 });
      if (p.glint) { const tx = hn[0] + ca * 15, ty = hn[1] + sa * 15; for (const [a, b] of [[0, -2], [0, 2], [-2, 0], [2, 0], [0, 0]]) c.px(tx + a, ty + b, '#ffffff'); }
      return c.finish(v => '#1a1420');
    };
    // ---------------- layout ----------------
    pb.fill(COL.bg);
    pb.rect(0, 0, w, 22, COL.head); pb.rect(0, 22, w, 1, '#2e2a36');
    ptext(pb, 'LIGHT ATTACK 1-2-3', 12, 6, '#ec7a2a', 2, '#3a1e10');
    pb.rect(12, 18, ptextW('LIGHT ATTACK 1-2-3', 2), 1, '#ec7a2a');
    const sub = 'RUNA - 15 FRAMES - 60 FPS - 50 TICKS';
    ptext(pb, sub, w - 12 - ptextW(sub), 9, '#9a94a8');
    const gx = 12, gy0 = 27, sx = 92, sy = 63;
    const cut = new Set([4, 8]);           // a thicker rule after each hit
    poses.forEach((p, i) => {
      const col = i % 5, row = (i / 5) | 0, x = gx + col * sx, y = gy0 + row * sy;
      const cp = new PB(CW, CH);
      cp.fill(COL.cell); cp.vgrad(0, 0, CW, 20, [COL.cell2, COL.cell]);
      cp.rect(0, GY + 1, CW, CH - GY - 1, COL.floor); cp.rect(0, GY + 1, CW, 1, COL.floor2);
      for (let k = 0; k < CW; k += 7) cp.px(k + (row * 3) % 7, GY + 4, COL.floor2);
      ckShadow(cp, OX + p.hip[0] + 4, GY + 1, 11, 1.6, '#5e5852', '#68625c');
      if (p.smear) smearPx(cp, p.smear, OX, GY);
      if (p.lines) { const r = RNG(40 + i); for (let k = 0; k < 4; k++) { const ly = GY - 8 - k * 7 + (r() * 3 | 0), lx = p.lines === 'back' ? 52 + r() * 10 : 54; if (p.lines === 'back') cp.rect(lx, ly, 10 + (r() * 8 | 0), 1, COL.smear2); else if (p.lines === 'up') cp.rect(58 + k * 4, GY - 14 - (r() * 6 | 0), 1, 8, COL.smear2); else cp.rect(58 + k * 5, GY - 30 + k * 2, 1, 9, COL.smear2); } }
      if (p.crack) { const bx = OX + 33; for (const [a, b, c2, d2] of [[0, 1, -6, 3], [0, 1, 7, 4], [0, 1, 2, 6], [-6, 3, -11, 5], [7, 4, 12, 7]]) cp.line(bx + a, GY + b, bx + c2, GY + d2, '#4a4440'); }
      const fig = fighter(p);
      cp.draw(fig, 0, 0);
      if (p.spark) { const hn = [OX + p.fa[1][0], GY + p.fa[1][1]], tx = hn[0] + Math.cos(p.sw) * 16, ty = hn[1] + Math.sin(p.sw) * 16; cp.poly(star(tx, ty, 5, 1.5, 4, 0.3), '#fff6c8'); cp.px(tx, ty, '#ffffff'); }
      if (p.burst) burst(cp, OX + p.burst[0], GY + p.burst[1] - 3);
      if (p.dustAt) p.dustAt.forEach(([dx, dy, s], k) => dust(cp, OX + dx, GY + dy + 1, s, 900 + i * 7 + k));
      if (p.pebbles) for (const [a, b] of [[24, -10], [30, -16], [44, -13], [50, -7], [38, -20]]) { cp.rect(OX + a, GY + b, 2, 2, '#5a524a'); cp.px(OX + a, GY + b, '#9a9086'); }
      // hitbox (dashed) on the active frames: the same frames the smear is drawn on
      const HB = { 2: [11, -27, 26, 16], 3: [12, -27, 26, 16], 6: [6, -46, 22, 32], 7: [6, -48, 22, 32], 10: [14, -33, 30, 33], 11: [16, -20, 28, 20] }[i];
      if (HB) { const [bx, by, bw, bh] = HB, X0 = OX + bx, Y0 = GY + by; for (let k = 0; k < bw; k++) if (k % 3 < 2) { cp.px(X0 + k, Y0, '#ff3a6a'); cp.px(X0 + k, Y0 + bh - 1, '#ff3a6a'); } for (let k = 0; k < bh; k++) if (k % 3 < 2) { cp.px(X0, Y0 + k, '#ff3a6a'); cp.px(X0 + bw - 1, Y0 + k, '#ff3a6a'); } }
      // frame number tag and phase pip
      const ph = COL[p.ph];
      cp.rect(0, 0, 13, 8, '#26222c'); ptext(cp, String(i + 1).padStart(2, '0'), 2, 2, '#f0ece4');
      cp.rect(CW - 9, 2, 7, 4, ph); cp.rect(CW - 9, 2, 7, 1, mix(ph, '#ffffff', 0.35));
      ptext(cp, 'X' + p.d, CW - 21, 2, '#3a3640');
      pb.draw(cp, x, y);
      // outer frame
      pb.rect(x - 1, y - 1, CW + 2, 1, '#2a2632'); pb.rect(x - 1, y + CH, CW + 2, 1, '#0e0c12');
      if (cut.has(i) && col < 4) pb.rect(x + CW + 1, y - 1, 2, CH + 2, '#3a3444');
    });
    // ---------------- timing strip ----------------
    const total = poses.reduce((a, p) => a + p.d, 0), sx0 = 12, sw0 = 456, ty0 = 222, unit = Math.floor(sw0 / total);
    let tx = sx0 + Math.floor((sw0 - unit * total) / 2);
    const hits = [[0, 4, 'HIT 1'], [5, 8, 'HIT 2'], [9, 14, 'HIT 3']];
    const xs = [];
    poses.forEach((p, i) => {
      const bw = p.d * unit - 1, ph = COL[p.ph];
      xs.push([tx, tx + bw]);
      pb.rect(tx, ty0 + 6, bw, 12, ph); pb.rect(tx, ty0 + 6, bw, 1, mix(ph, '#ffffff', 0.35)); pb.rect(tx, ty0 + 17, bw, 1, ckDark(ph, 0.3));
      const lab = String(i + 1); if (bw >= ptextW(lab) + 2) ptext(pb, lab, tx + Math.floor((bw - ptextW(lab)) / 2), ty0 + 9, '#1a1420');
      const dl = String(p.d); ptext(pb, dl, tx + Math.floor((bw - ptextW(dl)) / 2), ty0 + 20, '#d8d2e0');
      tx += p.d * unit;
    });
    for (const [a, b, lab] of hits) { const x0 = xs[a][0], x1 = xs[b][1]; pb.rect(x0, ty0 + 2, x1 - x0, 1, '#5a5468'); pb.rect(x0, ty0 + 2, 1, 3, '#5a5468'); pb.rect(x1 - 1, ty0 + 2, 1, 3, '#5a5468'); ptext(pb, lab, x0 + Math.floor((x1 - x0 - ptextW(lab)) / 2), ty0 - 4, '#cfc8dc'); }
    // legend
    let lx = sx0, ly = ty0 + 30;
    for (const [k, lab] of [['idle', 'READY'], ['ant', 'ANTICIPATION'], ['sm', 'SMEAR'], ['imp', 'IMPACT + HIT-STOP'], ['rec', 'RECOVERY']]) {
      pb.rect(lx, ly, 6, 5, COL[k]); lx = ptext(pb, lab, lx + 9, ly, '#b8b2c4') + 10;
    }
    for (let k = 0; k < 7; k++) if (k % 3 < 2) { pb.px(lx + k, ly, '#ff3a6a'); pb.px(lx + k, ly + 4, '#ff3a6a'); } pb.px(lx, ly + 2, '#ff3a6a'); pb.px(lx + 6, ly + 2, '#ff3a6a'); ptext(pb, 'HITBOX ON', lx + 10, ly, '#b8b2c4');
    ptext(pb, 'NUMBER UNDER BOX = TICKS', w - 12 - ptextW('NUMBER UNDER BOX = TICKS'), ly, '#8a849a');
    pb.present(ctx);
    this.info = 'colours ' + pb.countColours();
  },
};
