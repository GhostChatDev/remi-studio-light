// c01 Fantasy RPG cast sheet: 10 original classes, big pixel portrait + name ribbon + 4-direction chibi walk sprites.
// Honest pixel art: 480x270 base, x4 nearest neighbour. Character kit in ckit.js (mine).
function ckLoad() { return new Promise((res, rej) => { if (window.CKIT) return res(); const s = document.createElement('script'); s.src = 'ckit.js'; s.onload = res; s.onerror = () => rej(new Error('ckit.js missing')); document.head.appendChild(s); }); }

GENRES['01'] = {
  async draw(ctx) {
    await ckLoad();
    const w = 480, h = 270, pb = new PB(w, h);
    const R = ckRamp;
    const SK = { fair: R('#f2c4a0'), warm: R('#d89a70'), tan: R('#b87a52'), deep: R('#7a4a32'), pale: R('#f6dcc8') };
    const STEEL = ['#5a6478', '#9aa6ba', '#e0e8f4'], WOOD = R('#8a5a32'), GOLD = R('#d8a030'), LEATHER = R('#7a4a2e'), DLEATHER = R('#4e3024');
    // ---------------- items (portrait) ----------------
    const staff = (x, top, bot, orb) => (c, J) => {
      c.part(m => m.rect(x, top, 2, bot - top, '#fff'), WOOD, { sw: 1 });
      c.part(m => { m.ring(x + 1, top - 3, 4.2, '#fff', 2); m.rect(x, top - 2, 2, 3, '#fff'); }, WOOD, { sw: 1 });
      c.part(m => m.disc(x + 1, top - 3, 2.4, '#fff'), orb, { sw: 1, noLine: true });
      c.px(x, top - 4, '#ffffff');
    };
    const sword = (hx, hy, dx, dy, len, blade = STEEL, hilt = GOLD) => (c) => {
      const ex = hx + dx * len, ey = hy + dy * len;
      c.part(m => { ckThick(m, hx + dx * 3, hy + dy * 3, ex, ey, 3); }, blade, { sw: 1 });
      c.part(m => ckThick(m, hx + dx * 3, hy + dy * 3, ex - dx, ey - dy, 1), [blade[2], blade[2], blade[2]], { flat: true, noLine: true });
      c.part(m => ckThick(m, hx + dx * 3 - dy * 3, hy + dy * 3 + dx * 3, hx + dx * 3 + dy * 3, hy + dy * 3 - dx * 3, 2), hilt, { sw: 1 });
      c.part(m => ckThick(m, hx - dx * 2, hy - dy * 2, hx + dx * 2, hy + dy * 2, 2), LEATHER, { sw: 1 });
      c.part(m => m.disc(hx - dx * 3, hy - dy * 3, 1.3, '#fff'), hilt, { flat: true });
    };
    const bow = (hx, hy, span, col = WOOD) => (c) => {
      c.part(m => { for (let y = -span; y <= span; y++) { const x = hx - 2 - Math.round((1 - (y / span) ** 2) * 5); m.rect(x, hy + y, 2, 1, '#fff'); } }, col, { sw: 1 });
      c.part(m => m.line(hx - 1, hy - span, hx - 1, hy + span, '#fff'), ['#e8e0d0', '#e8e0d0', '#e8e0d0'], { flat: true, noLine: true });
    };
    // ---------------- the cast ----------------
    const cast = [
      { cls: 'MAGE', name: 'ORLA VEY', rib: '#3c58b8',
        f: { skin: SK.fair, hair: { ramp: R('#c8b8e8'), style: 'long', fringe: 'part', len: 24 }, iris: '#2a6ab0', head: { type: 'hood', ramp: R('#2e3c8a'), trim: R('#e0b040') },
          top: { ramp: R('#33449a'), chest: 'buttons' }, legs: { kind: 'robe', ramp: R('#2e3c8a'), trim: R('#e0b040') }, belt: LEATHER, buckle: '#e0b040', coat: { ramp: R('#3a2e7a'), len: 'ankle', gap: 2, trim: R('#e0b040') },
          boots: { ramp: DLEATHER, h: 4 }, hl: [0, -6], hr: [-1, -9], elR: [12, 12], mouth: 'smile', blush: '#e89a9a',
          front: (c, J) => { const [x, y] = J.handR.map(Math.round); for (const [a, b, col] of [[1, -4, '#e8ffff'], [0, -5, '#50e0f0'], [2, -5, '#50e0f0'], [1, -6, '#50e0f0'], [1, -3, '#50e0f0'], [4, -7, '#a0f0ff'], [-2, -8, '#a0f0ff']]) c.px(x + a, y + b, col); },
          item: (c, J) => staff(Math.round(J.handL[0]) - 1, J.hy - 14, J.foot, R('#50e0f0'))(c, J) },
        ch: { skin: SK.fair, hair: { ramp: R('#c8b8e8'), style: 'long' }, head: { type: 'hood', ramp: R('#2e3c8a') }, top: R('#33449a'), robe: true, accent: R('#e0b040'), item: { kind: 'staff', ramp: WOOD, orb: R('#50e0f0') } } },
      { cls: 'WARRIOR', name: 'BRANN HOLT', rib: '#b0383a',
        f: { skin: SK.warm, broad: true, hair: { ramp: R('#6a3a1e'), style: 'spiky', fringe: 'spiky' }, iris: '#4a2a1a', brow: 'angry', mouth: 'flat',
          top: { ramp: R('#7a4a2e'), chest: 'straps', strapR: R('#4a2e20') }, legs: { kind: 'pants', ramp: R('#3e3440') }, boots: { ramp: R('#5a3a26'), h: 10, cuff: R('#7a5236') }, belt: DLEATHER, buckle: '#c0c8d0',
          scarf: { ramp: R('#c83a32'), tail: true }, pauldrons: R('#8a5a36'), cuffs: R('#5a3a26'), gloves: R('#5a3a26'), cape: { ramp: R('#a02a2a'), len: 40, flare: 2 }, hr: [2, 4], hl: [5, -2], elL: [-14, 9],
          item: (c, J) => sword(Math.round(J.handR[0]), Math.round(J.handR[1]), 0.45, 0.9, 22)(c, J) },
        ch: { skin: SK.warm, hair: { ramp: R('#6a3a1e'), style: 'spiky' }, top: R('#7a4a2e'), bottom: R('#3e3440'), cape: R('#a02a2a'), accent: R('#c83a32'), item: { kind: 'sword', ramp: STEEL } } },
      { cls: 'ARCHER', name: 'FENNICK ASH', rib: '#3e8a3a',
        f: { skin: SK.fair, hair: { ramp: R('#e8c060'), style: 'short', fringe: 'side' }, iris: '#3a7a3a', head: { type: 'hood', ramp: R('#3e7a34') }, mouth: 'smile',
          top: { ramp: R('#6a8a3a'), chest: 'laces', under: R('#d8c8a0') }, legs: { kind: 'pants', ramp: R('#5a4632') }, boots: { ramp: R('#6a4228'), h: 11 }, belt: LEATHER, cape: { ramp: R('#2e6a2e'), len: 34, flare: 3 },
          coat: { ramp: R('#4a7a34'), len: 'hip', gap: 3 }, gloves: R('#6a4228'), hl: [-1, -4], hr: [-5, -2], elR: [13, 9], strap: LEATHER,
          back: (c, J) => { c.part(m => ckThick(m, J.cx + 5, J.sy + 14, J.cx + 12, J.sy - 6, 4), LEATHER, { sw: 1 }); for (let i = 0; i < 3; i++) c.part(m => m.poly([[J.cx + 10 + i * 2, J.sy - 7 - i], [J.cx + 13 + i * 2, J.sy - 9 - i], [J.cx + 12 + i * 2, J.sy - 4 - i]], '#fff'), R(i === 1 ? '#e8e0d0' : '#d84a3a'), { sw: 1 }); },
          item: (c, J) => bow(Math.round(J.handL[0]), Math.round(J.handL[1]), 20)(c, J) },
        ch: { skin: SK.fair, hair: { ramp: R('#e8c060'), style: 'short' }, head: { type: 'hood', ramp: R('#3e7a34') }, top: R('#4a7a34'), bottom: R('#5a4632'), cape: R('#2e6a2e'), item: { kind: 'bow', ramp: WOOD } } },
      { cls: 'ROGUE', name: 'SABLE NOX', rib: '#6a3e9a',
        f: { skin: SK.pale, hair: { ramp: R('#3a2e4a'), style: 'short', fringe: 'side' }, iris: '#b03a6a', brow: 'angry', head: { type: 'hood', ramp: R('#3a2c4e') }, mask: R('#2a2236'),
          top: { ramp: R('#3a3048'), chest: 'straps', strapR: R('#5a3a4a') }, legs: { kind: 'pants', ramp: R('#2e283a') }, boots: { ramp: R('#2a2030'), h: 12 }, belt: R('#5a3a4a'), buckle: '#a0a8b8', vest: R('#4a3a5e'), gloves: R('#2a2030'), cuffs: R('#5a4a6a'),
          hl: [-2, 3], hr: [2, 3], stance: 6, strap: R('#5a3a4a'),
          item: (c, J) => { sword(Math.round(J.handL[0]), Math.round(J.handL[1]), -0.5, 0.86, 10, STEEL, R('#8a6aa8'))(c, J); sword(Math.round(J.handR[0]), Math.round(J.handR[1]), 0.5, 0.86, 10, STEEL, R('#8a6aa8'))(c, J); } },
        ch: { skin: SK.pale, hair: { ramp: R('#3a2e4a'), style: 'short' }, head: { type: 'hood', ramp: R('#3a2c4e') }, top: R('#3a3048'), bottom: R('#2e283a'), mask: R('#2a2236'), item: { kind: 'dagger', ramp: STEEL } } },
      { cls: 'KNIGHT', name: 'SER ALDOWYN', rib: '#3a6ab0',
        f: { skin: SK.fair, broad: true, head: { type: 'helm', ramp: STEEL, plume: R('#2e6ad8') }, top: { ramp: STEEL, chest: 'plate' }, legs: { kind: 'pants', ramp: R('#7a8498') }, boots: { ramp: STEEL, h: 12 },
          belt: R('#3a4a7a'), buckle: '#e0b040', pauldrons: STEEL, gloves: STEEL, cuffs: R('#5a6478'), sleeveRamp: R('#8a94a8'), cape: { ramp: R('#2a4a9a'), len: 42, flare: 3 }, hl: [-1, 3], hr: [-3, -2],
          top2: true,
          item: (c, J) => {
            sword(Math.round(J.handL[0]), Math.round(J.handL[1]), -0.3, 0.95, 24)(c, J);
          },
          front: (c, J) => { // kite shield on the right arm
            const x = J.cx + 12, y = J.wy - 6;
            c.part(m => m.poly([[x - 8, y - 9], [x + 8, y - 9], [x + 8, y + 2], [x, y + 14], [x - 8, y + 2]], '#fff'), STEEL, { sw: 1 });
            c.part(m => m.poly([[x - 6, y - 7], [x + 6, y - 7], [x + 6, y + 1], [x, y + 11], [x - 6, y + 1]], '#fff'), R('#2e5ac0'), { sw: 1, noLine: true });
            c.part(m => { m.rect(x - 1, y - 6, 2, 15, '#fff'); m.rect(x - 5, y - 3, 10, 2, '#fff'); m.disc(x, y - 2, 2.2, '#fff'); }, R('#f0e8d0'), { sw: 1, noLine: true });
          } },
        ch: { skin: SK.fair, head: { type: 'helm', ramp: STEEL, plume: R('#2e6ad8') }, top: STEEL, bottom: R('#7a8498'), boots: STEEL, cape: R('#2a4a9a'), accent: R('#3a4a7a'), item: { kind: 'shield', ramp: R('#2e5ac0') } } },
      { cls: 'ELF RANGER', name: 'LYSARA', rib: '#2a8a6a',
        f: { skin: SK.pale, ears: 'elf', hair: { ramp: R('#f0dc98'), style: 'long', fringe: 'part', len: 30 }, iris: '#2aa080', head: { type: 'circlet', ramp: GOLD, gem: R('#40e0b0') }, mouth: 'smile',
          top: { ramp: R('#2e7a56'), chest: 'vneck', under: R('#e8dcb0') }, legs: { kind: 'skirt', ramp: R('#2a6a4a'), len: 22, trim: R('#d8b048') }, tights: R('#3a3a30'), boots: { ramp: R('#6a4a2a'), h: 14 }, belt: LEATHER, buckle: '#e0c060',
          cape: { ramp: R('#1e5a46'), len: 40, flare: 4 }, gloves: R('#6a4a2a'), hr: [0, -6], hl: [5, -2], elL: [-14, 9],
          item: (c, J) => { const x = Math.round(J.handR[0]); c.part(m => m.rect(x, J.hy - 12, 2, J.foot - J.hy + 12, '#fff'), WOOD, { sw: 1 }); c.part(m => m.poly([[x + 1, J.hy - 24], [x + 4, J.hy - 15], [x + 1, J.hy - 10], [x - 2, J.hy - 15]], '#fff'), R('#b8ecd8'), { sw: 1 }); c.part(m => m.rect(x - 1, J.hy - 11, 4, 2, '#fff'), GOLD, { sw: 1 }); } },
        ch: { skin: SK.pale, ears: 'elf', hair: { ramp: R('#f0dc98'), style: 'long' }, top: R('#2e7a56'), bottom: R('#3a3a30'), cape: R('#1e5a46'), accent: R('#d8b048'), item: { kind: 'staff', ramp: WOOD, orb: R('#b8ecd8') } } },
      { cls: 'VILLAGER', name: 'MIRA DELL', rib: '#8a6a3a',
        f: { skin: SK.warm, hair: { ramp: R('#8a4a2a'), style: 'bob', fringe: 'center' }, iris: '#5a3a1a', head: { type: 'kerchief', ramp: R('#d8c8a0') }, blush: '#e08a7a',
          top: { ramp: R('#e8dcc0'), sleeves: 'long', chest: 'laces' }, legs: { kind: 'dress', ramp: R('#3a5a9a'), len: 30 }, boots: { ramp: R('#5a3a26'), h: 4 }, apron: R('#f0ead8'), sleeveRamp: R('#e8dcc0'),
          hl: [8, -2], hr: [-8, -2],
          front: (c, J) => { const x = J.cx, y = J.wy + 4;
            c.part(m => m.ring(x, y - 1, 6, '#fff', 1), WOOD, { flat: true, keep: m => m.rect(0, 0, 64, y - 1, '#fff') });
            for (const [ax, ay, col] of [[-3, -1, '#d83a3a'], [0, -2, '#e8b030'], [3, -1, '#d83a3a'], [-1, 0, '#6aa83a']]) c.part(m => m.disc(x + ax, y + ay, 2, '#fff'), R(col), { sw: 1 });
            c.part(m => { m.poly([[x - 7, y], [x + 7, y], [x + 5, y + 6], [x - 5, y + 6]], '#fff'); }, R('#b8884a'), { sw: 1 });
            for (let i = -5; i <= 5; i += 2) c.px(x + i, y + 2, '#8a5a2a'); for (let i = -4; i <= 4; i += 2) c.px(x + i, y + 4, '#8a5a2a'); } },
        ch: { skin: SK.warm, hair: { ramp: R('#8a4a2a'), style: 'short' }, head: { type: 'kerchief', ramp: R('#d8c8a0') }, top: R('#3a5a9a'), robe: true, apron: R('#f0ead8'), sleeve: R('#e8dcc0'), item: { kind: 'basket', ramp: R('#b8884a') } } },
      { cls: 'HEALER', name: 'SISTER CAEL', rib: '#b03a5a',
        f: { skin: SK.fair, hair: { ramp: R('#e890a8'), style: 'long', fringe: 'center', len: 22 }, iris: '#b04a7a', head: { type: 'hood', ramp: R('#f0ece4'), trim: R('#c83a4a') }, blush: '#f0a0a0', mouth: 'smile',
          top: { ramp: R('#f0ece4') }, legs: { kind: 'robe', ramp: R('#ece6dc'), trim: R('#c83a4a') }, coat: { ramp: R('#c83a4a'), len: 'knee', gap: 4, flare: 4 }, belt: R('#c8a040'), buckle: '#fff0a0',
          boots: { ramp: R('#8a5a3a'), h: 4 }, hr: [0, -5], hl: [3, -9], elL: [-13, 12], cuffs: R('#c83a4a'),
          front: (c, J) => { const [x, y] = J.handL.map(Math.round); for (const [a, b, col] of [[0, -4, '#fff0f4'], [-1, -5, '#ff9ab0'], [1, -5, '#ff9ab0'], [0, -6, '#ff9ab0'], [0, -3, '#ff9ab0'], [-3, -7, '#ffd0dc'], [3, -8, '#ffd0dc']]) c.px(x + a, y + b, col); },
          item: (c, J) => { const x = Math.round(J.handR[0]); c.part(m => m.rect(x, J.hy - 10, 2, J.foot - J.hy + 10, '#fff'), GOLD, { sw: 1 });
            c.part(m => { m.ring(x + 1, J.hy - 14, 5, '#fff', 2); for (const [a, b] of [[0, -8], [6, -2], [-6, -2], [0, 4]]) m.rect(x + a, J.hy - 14 + b, 2, 2, '#fff'); }, GOLD, { sw: 1 });
            c.part(m => m.disc(x + 1, J.hy - 14, 2.5, '#fff'), R('#ff8a9a'), { sw: 1, noLine: true }); } },
        ch: { skin: SK.fair, hair: { ramp: R('#e890a8'), style: 'long' }, head: { type: 'hood', ramp: R('#f0ece4') }, top: R('#f0ece4'), robe: true, accent: R('#c83a4a'), item: { kind: 'staff', ramp: GOLD, orb: R('#ff8a9a') } } },
      { cls: 'BLACKSMITH', name: 'HAGEN STOUT', rib: '#5a6070',
        f: { skin: SK.tan, broad: true, hair: { ramp: R('#4a2a1a'), style: 'buzz', fringe: 'slick' }, beard: R('#5a3018'), iris: '#3a2210', brow: 'angry', mouth: 'flat',
          top: { ramp: R('#d8c8a8'), sleeves: 'short' }, legs: { kind: 'pants', ramp: R('#4a4048') }, boots: { ramp: R('#3a2a22'), h: 9 }, apron: R('#7a4a2a'), gloves: R('#5a3a26'), cuffs: R('#5a3a26'), hr: [2, 2], hl: [-1, 2], stance: 5,
          item: (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => ckThick(m, x - 1, y - 2, x + 3, y + 14, 2), WOOD, { sw: 1 }); c.part(m => { m.rect(x - 2, y + 12, 11, 7, '#fff'); m.rect(x - 3, y + 13, 2, 5, '#fff'); }, ['#3e4452', '#6a7282', '#a8b0c0'], { sw: 1 }); } },
        ch: { skin: SK.tan, hair: { ramp: R('#4a2a1a'), style: 'buzz' }, beard: R('#5a3018'), top: R('#d8c8a8'), bottom: R('#4a4048'), apron: R('#7a4a2a'), sleeve: SK.tan, item: { kind: 'hammer', ramp: ['#3e4452', '#6a7282', '#a8b0c0'] } } },
      { cls: 'BANDIT', name: 'ROOK MARLOW', rib: '#8a2a2a',
        f: { skin: SK.tan, hair: { ramp: R('#3a2a24'), style: 'wild', fringe: 'spiky', len: 12 }, iris: '#3a2a20', brow: 'angry', mask: R('#b8302e'), scar: true,
          top: { ramp: R('#5a4a40'), sleeves: 'none', chest: 'laces' }, legs: { kind: 'pants', ramp: R('#3a3030') }, boots: { ramp: R('#4a2e22'), h: 11 }, vest: R('#6a3e2a'), belt: R('#3a2620'), buckle: '#c0a060', gloves: R('#3a2620'), cuffs: R('#5a3a2a'),
          scarf: { ramp: R('#b8302e'), tail: true, low: true }, hl: [5, -2], elL: [-14, 9], hr: [3, -10], stance: 5,
          item: (c, J) => { const [x, y] = J.handR.map(Math.round);
            c.part(m => { for (let i = 0; i < 20; i++) { const t = i / 19; m.rect(Math.round(x + 1 + t * 10 + Math.sin(t * 2.6) * 2), Math.round(y - 3 - t * 16), 3, 2, '#fff'); } }, STEEL, { sw: 1 });
            c.part(m => ckThick(m, x - 3, y - 2, x + 4, y - 4, 2), GOLD, { sw: 1 }); } },
        ch: { skin: SK.tan, hair: { ramp: R('#3a2a24'), style: 'wild' }, top: R('#6a3e2a'), bottom: R('#3a3030'), sleeve: SK.tan, mask: R('#b8302e'), accent: R('#3a2620'), item: { kind: 'sword', ramp: STEEL } } },
    ];
    // ---------------- background ----------------
    pb.vgrad(0, 0, w, h, ['#232b3a', '#1d2431', '#181e2a']);
    for (let i = 0; i < 260; i++) { const r = RNG(77 + i); const x = r() * w | 0, y = r() * h | 0; pb.px(x, y, '#273042'); }
    // title band
    pb.rect(0, 0, w, 19, '#141a24'); pb.rect(0, 19, w, 1, '#2e3a50');
    const title = 'FANTASY RPG - 10 CLASS CAST';
    const diamond = (x, y, col) => { pb.px(x, y - 1, col); pb.rect(x - 1, y, 3, 1, col); pb.px(x, y + 1, col); };
    diamond(10, 9, '#d8b060'); ptext(pb, title, 16, 5, '#f0e6d0', 2, '#000000'); diamond(16 + ptextW(title, 2) + 6, 9, '#d8b060');
    const tags = 'HEROES - NPCS - WALK: DOWN LEFT RIGHT UP';
    ptext(pb, tags, w - 8 - ptextW(tags), 8, '#8a96ac');
    pb.rect(0, 145, w, 1, '#262f40');
    // ---------------- cells ----------------
    for (let i = 0; i < cast.length; i++) {
      const C = cast[i], col = i % 5, row = (i / 5) | 0;
      const cx = 48 + col * 96, ry = 21 + row * 125;
      const fig = ckFigure(C.f, 64, 84).finish();
      // shadow and soft back-glow
      ckShadow(pb, cx, ry + 78, 17, 3.2, '#10141c', '#141924');
      
      pb.draw(fig, cx - 32, ry - 5);
      // ribbon
      const rb = C.rib, rw = 66, rx = cx - rw / 2, rY = ry + 80;
      pb.rect(rx - 4, rY + 2, 5, 7, ckDark(rb, 0.3)); pb.rect(rx + rw - 1, rY + 2, 5, 7, ckDark(rb, 0.3));
      pb.rect(rx, rY, rw, 9, rb); pb.rect(rx, rY, rw, 1, mix(rb, '#ffffff', 0.35)); pb.rect(rx, rY + 8, rw, 1, ckDark(rb, 0.2));
      pb.rect(rx - 1, rY + 1, 1, 7, ckDark(rb, 0.5)); pb.rect(rx + rw, rY + 1, 1, 7, ckDark(rb, 0.5));
      // notched tails: cut a v into each tail
      for (const [tx, d] of [[rx - 4, 1], [rx + rw + 3, -1]]) { pb.px(tx, rY + 5, '#1b2230'); pb.px(tx + d, rY + 5, '#1b2230'); pb.px(tx, rY + 4, '#1b2230'); pb.px(tx, rY + 6, '#1b2230'); }
      ptext(pb, C.cls, cx - Math.floor(ptextW(C.cls) / 2), rY + 2, '#fff8ec', 1, ckDark(rb, 0.6));
      ptext(pb, C.name, cx - Math.floor(ptextW(C.name) / 2), rY + 11, '#7c8aa2');
      // chibi walk sprites: down, left, right, up
      const dirs = ['down', 'left', 'right', 'up'];
      for (let j = 0; j < 4; j++) {
        const sx = cx - 42 + j * 21, sy = ry + 96;
        ckShadow(pb, sx + 9, sy + 22, 6, 1.6, '#11151e', '#151a25');
        pb.draw(ckChibi(C.ch, dirs[j], 0), sx, sy);
      }
    }
    pb.present(ctx);
    this.info = 'colours ' + pb.countColours();
  },
};
