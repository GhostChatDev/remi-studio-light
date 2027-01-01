// Style 07 — Silhouette (HD). 1920x1080. The play layer is near-black (#0a0a0f) shapes with no interior detail and a thin
// rim light on the side of the light (the moon, top-left). The sky is ONE colour (an amber dusk gradient); far layers
// fade into it. The only details that glow: the lantern, the fox's eye, the fireflies. Same scene as every style picture.
GENRES['07'] = {
  draw(ctx) {
    const r = RNG(707), K = '#0a0a0f', RIM = '#ffd49a';
    const GP = [[0, 0.84], [0.15, 0.80], [0.40, 0.755], [0.58, 0.745], [0.78, 0.725], [0.92, 0.75], [1.0, 0.78]];
    const gyN = u => { for (let i = 0; i < GP.length - 1; i++) { const [a, ya] = GP[i], [b, yb] = GP[i + 1]; if (u <= b) { const t = (u - a) / (b - a); return ya + (yb - ya) * (1 - Math.cos(t * Math.PI)) / 2; } } return GP[GP.length - 1][1]; };
    const gy = x => gyN(x / W) * H;
    const SKY = ['#4a1a14', '#8a3018', '#d0601e', '#f8a048', '#ffd890'];
    const LAY = { far: '#e07a34', mid: '#a8441e', near: '#5e2014' };
    // ---------- one-colour sky ----------
    vgradFill(ctx, 0, 0, W, H, [[0, SKY[0]], [0.3, SKY[1]], [0.55, SKY[2]], [0.68, SKY[3]], [0.74, SKY[4]], [1, SKY[4]]]);
    for (let i = 0; i < 40; i++) { const x = r() * W, y = r() * 360, rr = 1 + r() * 2.2; fillP(ctx, ellP(x, y, rr, rr), rgba('#ffe8c8', 0.4 + r() * 0.5)); }
    // moon: pale disc with a soft glow, same hue family
    const mx = 0.14 * W, my = 0.18 * H;
    let g = ctx.createRadialGradient(mx, my, 60, mx, my, 260); g.addColorStop(0, 'rgba(255,214,150,0.45)'); g.addColorStop(1, 'rgba(255,214,150,0)'); ctx.fillStyle = g; ctx.fillRect(mx - 260, my - 260, 520, 520);
    fillP(ctx, ellP(mx, my, 66, 66), '#ffe6c0');
    // ---------- distant hills fading into the sky (no rim, no detail) ----------
    const band = (base, a1, f1, p1, a2, f2, col) => { const pts = [[0, H]]; for (let x = 0; x <= W; x += 20) pts.push([x, (base + a1 * Math.sin(x / W * f1 + p1) + a2 * Math.sin(x / W * f2)) * H]); pts.push([W, H]); fillP(ctx, blobP(pts, false), col); ctx.fillStyle = col; ctx.fillRect(0, (base + 0.06) * H, W, H); };
    band(0.60, 0.035, 7, 1, 0.015, 19, LAY.far);
    // a soft mist line above the far hills
    vgradFill(ctx, 0, 0.55 * H, W, 0.12 * H, [[0, 'rgba(255,200,130,0)'], [0.5, 'rgba(255,200,130,0.3)'], [1, 'rgba(255,200,130,0)']]);
    for (let i = 0; i < 22; i++) { const x = r() * W, y = (0.665 + 0.035 * Math.sin(x / W * 5 + 2.5) + 0.012 * Math.sin(x / W * 23)) * H, hh = 50 + r() * 50; fillP(ctx, polyP([[x - 20, y + 10], [x - 4, y - hh * 0.6], [x, y - hh], [x + 4, y - hh * 0.6], [x + 20, y + 10]]), LAY.mid); }
    band(0.665, 0.035, 5, 2.5, 0.012, 23, LAY.mid);
    for (let i = 0; i < 10; i++) { const x = r() * W, y = (0.715 + 0.03 * Math.sin(x / W * 4 + 0.5)) * H; fillP(ctx, ellP(x, y - 20, 40 + r() * 30, 34 + r() * 16), LAY.near); }
    band(0.715, 0.03, 4, 0.5, 0.01, 17, LAY.near);
    // ---------- lantern glow behind the play layer ----------
    const x0 = 0.40 * W, y0 = gy(0.40 * W), s = 10.5;
    const U = (x, y) => [x0 + x * s, y0 + y * s];
    const [lx, ly] = U(9.8, -11.4);
    ctx.save(); ctx.globalCompositeOperation = 'screen';
    g = ctx.createRadialGradient(lx, ly, 8, lx, ly, 300); g.addColorStop(0, 'rgba(255,230,160,0.75)'); g.addColorStop(0.25, 'rgba(255,190,110,0.3)'); g.addColorStop(1, 'rgba(255,170,90,0)'); ctx.fillStyle = g; ctx.fillRect(lx - 300, ly - 300, 600, 600);
    ctx.restore();
    // ---------- the play layer: one black group with a rim light from the top-left ----------
    const tx = 0.78 * W - 95, tw = 190, tb = gy(0.78 * W) + 14, tt = 0.21 * H;
    // the group is drawn ONCE into a mask, then lit: black fill, moon rim (top-left), warm lantern rim (edges facing the lantern)
    const mkC = () => { const c = document.createElement('canvas'); c.width = W; c.height = H; return c; };
    const rimBand = (mask, dx, dy, col, clip) => { const c = mkC(), x = c.getContext('2d'); x.drawImage(mask, 0, 0); x.globalCompositeOperation = 'destination-out'; x.drawImage(mask, dx, dy);
      x.globalCompositeOperation = 'source-in'; x.fillStyle = col; x.fillRect(0, 0, W, H); if (clip) { x.globalCompositeOperation = 'destination-in'; x.fillStyle = clip; x.fillRect(0, 0, W, H); } return c; };
    const light = (mask, fill, rim, d, warm) => { const c = mkC(), x = c.getContext('2d'); x.drawImage(mask, 0, 0); x.globalCompositeOperation = 'source-in'; x.fillStyle = fill; x.fillRect(0, 0, W, H);
      x.globalCompositeOperation = 'source-atop'; x.drawImage(rimBand(mask, d, d, rim), 0, 0);
      if (warm) { const cl = (x1, r1) => { const g2 = ctx.createRadialGradient(lx, ly + 40, 0, lx, ly + 40, r1); g2.addColorStop(0, '#000'); g2.addColorStop(0.45, 'rgba(0,0,0,0.85)'); g2.addColorStop(1, 'rgba(0,0,0,0)'); return g2; };
        const L1 = mkC(), l1 = L1.getContext('2d'); l1.save(); l1.beginPath(); l1.rect(0, 0, lx, H); l1.clip(); l1.drawImage(rimBand(mask, -6, 0, warm, cl(0, 230)), 0, 0); l1.restore();
        l1.save(); l1.beginPath(); l1.rect(lx, 0, W, H); l1.clip(); l1.drawImage(rimBand(mask, 6, 0, warm, cl(0, 330)), 0, 0); l1.restore();
        l1.drawImage(rimBand(mask, 0, 6, warm, cl(0, 300)), 0, 0); x.drawImage(L1, 0, 0); }
      ctx.drawImage(c, 0, 0); };
    const MASK = mkC();
    (ax => { ax.fillStyle = '#000'; ax.strokeStyle = '#000';
      const F = p => ax.fill(p);
      // hill + grass blades along the crest
      F(P(p => { p.moveTo(-20, H + 10); for (let x = -20; x <= W + 20; x += 16) p.lineTo(x, gy(x)); p.lineTo(W + 20, H + 10); p.closePath(); }));
      for (let x = 0; x < W; x += 9) { const y = gy(x) + 3, hh = 8 + r() * 26, lean = (r() - 0.5) * 14; F(polyP([[x - 4, y], [x + lean, y - hh], [x + 4, y]])); }
      // flowers on long stems, a stone, rubble
      for (const fx2 of [180, 290, 640, 1120, 1250, 1700, 1840]) { const y = gy(fx2); ax.lineWidth = 3; ax.beginPath(); ax.moveTo(fx2, y); ax.quadraticCurveTo(fx2 + 6, y - 30, fx2 + 2, y - 52); ax.stroke(); F(ellP(fx2 + 2, y - 56, 7, 7)); }
      // tower with a jagged top
      F(polyP([[tx - 6, tb + 4], [tx + 4, tt + 30], [tx + 4, tt], [tx + 42, tt], [tx + 42, tt - 26], [tx + 76, tt - 26], [tx + 80, tt + 22], [tx + 104, tt + 52], [tx + 122, tt + 20], [tx + 150, tt + 80], [tx + 168, tt + 64], [tx + tw - 4, tt + 120], [tx + tw + 6, tb + 4]]));
      // a few stones jutting from its outline, ivy tufts
      for (const [x, y] of [[tx + 2, tt + 180], [tx + tw - 2, tt + 260], [tx - 2, tt + 340], [tx + tw + 2, tt + 420]]) F(rrP(x - 10, y, 20, 20, 3));
      for (let i = 0; i < 12; i++) { const y = tt + 150 + r() * (tb - tt - 170); F(ellP(tx + tw + 4, y, 10, 6, r() * 3)); }
      for (const [x, y, sc] of [[tx - 50, tb - 4, 1], [tx - 100, tb + 12, 0.7], [tx + tw + 50, tb + 2, 0.9], [tx + tw + 100, tb + 18, 0.6]]) F(blobP([[x - 30 * sc, y + 12 * sc], [x - 26 * sc, y - 14 * sc], [x + 4 * sc, y - 22 * sc], [x + 30 * sc, y - 6 * sc], [x + 28 * sc, y + 14 * sc]]));
      ax.save(); ax.translate(0.65 * W, gy(0.65 * W) + 8); ax.rotate(-0.12); F(rrP(-40, -54, 80, 56, 8)); ax.restore();
      // wanderer (same rig shapes as the other styles, filled black)
      const B = pts => blobP(pts.map(([x, y]) => U(x, y)));
      const cap = (a, b, r1, r2 = r1) => capP(...U(...a), ...U(...b), r1 * s, r2 * s);
      F(cap([-1.5, -11], [-4.6, -2.2], 1.3)); F(B([[-7.4, -0.2], [-7, -2.8], [-3.4, -3], [-2.6, -0.4]]));
      F(cap([1, -11], [4, -2.4], 1.35)); F(B([[2, -0.2], [2.2, -3], [5.4, -3.2], [7.6, -1.6], [7.4, 0]]));
      F(rrP(...U(-8.2, -16), 4.2 * s, 4.4 * s, 10));
      F(B([[-3.6, -23.4], [3.6, -23.4], [5.4, -15], [6.4, -8.6], [1, -7.6], [-5, -8], [-10.8, -9.2], [-7.4, -14], [-5.2, -20]]));
      F(B([[-2, -23.6], [-7, -24], [-11.6, -22.6], [-9.6, -21], [-6, -21.6], [-2.4, -20.8]]));
      F(B([[-2.6, -31], [-7.6, -34], [-12.4, -35], [-9.6, -31.4], [-4.6, -26.6]]));
      F(ellP(...U(1, -27.4), 6.2 * s, 5.9 * s));
      F(polyP([[6.4, -27.4], [7.9, -25.8], [6.6, -25.2], [6.8, -24.2], [5.6, -23.4]].map(([x, y]) => U(x, y)))); // nose and chin in profile at the hood opening
      F(cap([2.4, -20.8], [8.4, -16.6], 1.55, 1.35)); F(ellP(...U(9.3, -16.1), 1.45 * s, 1.3 * s));
      // lantern frame
      ax.lineWidth = 4; ax.beginPath(); const [ha, hb] = U(9.8, -14.8); ax.arc(ha, hb, 12, Math.PI, 0); ax.stroke();
      F(polyP([[7.2, -13.6], [12.4, -13.6], [11.6, -14.8], [8, -14.8]].map(([x, y]) => U(x, y)))); F(rrP(...U(7.1, -9.3), 5.4 * s, 1.2 * s, 5));
      F(rrP(...U(7.7, -13.8), 0.6 * s, 4.8 * s, 2)); F(rrP(...U(11.3, -13.8), 0.6 * s, 4.8 * s, 2));
      // fox
      const fx = 0.555 * W, fy = gy(0.555 * W), fs = 9;
      const Fp = (x, y) => [fx + x * fs, fy + y * fs]; const FB = pts => blobP(pts.map(([x, y]) => Fp(x, y)));
      const fcap = (a, b, r1) => capP(...Fp(...a), ...Fp(...b), r1 * fs, r1 * fs * 0.85);
      for (const [a, b] of [[[-5, -4], [-5.4, -0.4]], [[2, -4], [1.6, -0.4]], [[-3, -4], [-2.6, -0.4]], [[4, -4], [4.6, -0.4]]]) F(fcap(a, b, 0.8));
      F(FB([[-5, -7.4], [-9, -12], [-12.6, -15.4], [-16, -15], [-14.6, -11.4], [-10.6, -7.6], [-6, -4]]));
      F(ellP(...Fp(-0.6, -6.2), 6.4 * fs, 3.3 * fs));
      F(FB([[3, -8.8], [6.4, -8.6], [5.6, -4.8], [3.2, -5]]));
      F(FB([[3, -12.4], [3.6, -17], [6.6, -13]])); F(FB([[6.2, -13.2], [8.8, -17], [9.8, -12.2]]));
      F(ellP(...Fp(6, -10.4), 3.5 * fs, 3.2 * fs)); F(FB([[7.4, -10.4], [12, -9.4], [11.4, -8.2], [7.2, -7.6]]));
    })(MASK.getContext('2d'));
    light(MASK, K, RIM, 4, '#fff2cc');
    // cover the rim the offset leaves on the canvas's left edge
    ctx.save(); ctx.beginPath(); ctx.rect(0, 0, 6, H); ctx.clip(); fillP(ctx, P(p => { p.moveTo(-20, H + 10); for (let x = -20; x <= 40; x += 4) p.lineTo(x, gy(x) + 4); p.lineTo(40, H + 10); p.closePath(); }), K); ctx.restore();
    // tower window: the sky shows through the empty arch
    const arch = (x1, x2, yb, yt) => P(p => { const c = (x1 + x2) / 2, rr = (x2 - x1) / 2; p.moveTo(x1, yb); p.lineTo(x1, yt); p.arc(c, yt, rr, Math.PI, 0); p.lineTo(x2, yb); p.closePath(); });
    ctx.save(); ctx.clip(arch(tx + 74, tx + 116, tt + 220, tt + 162)); vgradFill(ctx, tx + 60, tt + 120, 80, 120, [SKY[2], SKY[3]]); ctx.restore();
    // ---------- the things that glow ----------
    // lantern glass
    const glass = rrP(...U(8.3, -13.6), 3.0 * s, 4.3 * s, 4);
    fillP(ctx, glass, '#ffe9a8'); fillP(ctx, ellP(...U(9.8, -11.3), 0.9 * s, 1.5 * s), '#fffbe8');
    // fox eye
    const fx = 0.555 * W, fy = gy(0.555 * W);
    fillP(ctx, ellP(fx + 7.4 * 9, fy - 11.2 * 9, 9, 9), 'rgba(255,220,120,0.35)'); fillP(ctx, ellP(fx + 7.4 * 9, fy - 11.2 * 9, 3.6, 4.2), '#ffe08a');
    // fireflies: tiny warm glows
    for (const [x, y] of [[560, 610], [1040, 600], [1190, 650], [900, 520], [1290, 560], [1360, 700], [470, 700], [1160, 470], [560, 430], [1500, 900], [760, 950]]) {
      const gg = ctx.createRadialGradient(x, y, 1, x, y, 18); gg.addColorStop(0, 'rgba(255,236,150,0.9)'); gg.addColorStop(1, 'rgba(255,236,150,0)'); ctx.fillStyle = gg; ctx.fillRect(x - 18, y - 18, 36, 36);
      fillP(ctx, ellP(x, y, 3.2, 3.2), '#fff6c8');
    }
    // dark foreground: broad leaves at the right edge, partly out of frame, rising above the hill line into the sky
    { const FGM = mkC(), fx2 = FGM.getContext('2d'); fx2.fillStyle = '#000';
      fx2.beginPath(); fx2.ellipse(1900, 1120, 190, 110, 0, 0, 7); fx2.fill();
      for (const [ang, len, wd] of [[-2.6, 230, 26], [-2.32, 320, 32], [-2.05, 400, 36], [-1.82, 470, 38], [-1.6, 420, 34], [-1.36, 330, 30], [-1.1, 240, 26], [-2.85, 160, 20]]) {
        const bx = 1860, by = 1130, ex = bx + Math.cos(ang) * len, ey = by + Math.sin(ang) * len, cx = bx + Math.cos(ang + 0.18) * len * 0.55, cy = by + Math.sin(ang + 0.18) * len * 0.55, nx = -Math.sin(ang) * wd, ny = Math.cos(ang) * wd;
        fx2.beginPath(); fx2.moveTo(bx - nx * 0.3, by - ny * 0.3); fx2.quadraticCurveTo(cx - nx * 1.4, cy - ny * 1.4, ex, ey); fx2.quadraticCurveTo(cx + nx * 1.4, cy + ny * 1.4, bx + nx * 0.3, by + ny * 0.3); fx2.closePath(); fx2.fill();
      }
      light(FGM, '#060608', '#7a3a1c', 3, null); }
    // ---------- label card: black card, rim line, clean text ----------
    const label = '07 · Silhouette'; const cx0 = 32, cy0 = 902, cw = 560, ch = 146;
    fillP(ctx, rrP(cx0, cy0, cw, ch, 18), K); strokeP(ctx, rrP(cx0 + 1, cy0 + 1, cw - 2, ch - 2, 17), rgba(RIM, 0.8), 2.5);
    htext(ctx, label, cx0 + 28, cy0 + 58, { size: 36, weight: 700, fill: '#ffe6c0' });
    [SKY[0], SKY[1], SKY[2], SKY[4], LAY.mid, '#ffe9a8'].forEach((c, i) => { fillP(ctx, rrP(cx0 + 28 + i * 84, cy0 + 80, 68, 42, 8), c); strokeP(ctx, rrP(cx0 + 28 + i * 84, cy0 + 80, 68, 42, 8), rgba(RIM, 0.6), 2); });
    this.info = 'HD';
  }
};
