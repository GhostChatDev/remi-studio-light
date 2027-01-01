// c02 Survival RPG cast sheet: 10 original survivors, big pixel portrait + class ribbon with icon + 4-direction chibi walk sprites.
// Honest pixel art: 480x270 base, x4 nearest neighbour, light paper background. Character kit in ckit.js (mine).
function ckLoad() { return new Promise((res, rej) => { if (window.CKIT) return res(); const s = document.createElement('script'); s.src = 'ckit.js'; s.onload = res; s.onerror = () => rej(new Error('ckit.js missing')); document.head.appendChild(s); }); }

GENRES['02'] = {
  async draw(ctx) {
    await ckLoad();
    const w = 480, h = 270, pb = new PB(w, h);
    const R = ckRamp;
    const SK = { fair: R('#f0c4a0'), warm: R('#d89a70'), tan: R('#b87a52'), deep: R('#7a4a32'), pale: R('#f4d8c4') };
    const STEEL = ['#4a5262', '#8a94a6', '#d8e0ec'], WOOD = R('#8a5a32'), GOLD = R('#d8a030'), LEATHER = R('#7a4a2e'), DLEATHER = R('#4e3024');
    const GUN = ['#2a2a30', '#4a4a54', '#7a7a88'];
    // ---------------- items ----------------
    const hatchet = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => ckThick(m, x - 1, y - 4, x + 2, y + 12, 2), WOOD, { sw: 1 }); c.part(m => m.poly([[x + 1, y + 7], [x + 8, y + 5], [x + 9, y + 12], [x + 2, y + 12]], '#fff'), STEEL, { sw: 1 }); c.part(m => m.line(x + 8, y + 6, x + 9, y + 11, '#fff'), [STEEL[2], STEEL[2], STEEL[2]], { flat: true, noLine: true }); };
    const bowItem = (c, J) => { const [hx, hy] = J.handL.map(Math.round); c.part(m => { for (let y = -18; y <= 18; y++) { const x = hx - 2 - Math.round((1 - (y / 18) ** 2) * 5); m.rect(x, hy + y, 2, 1, '#fff'); } }, R('#5a3a24'), { sw: 1 }); c.part(m => m.line(hx - 1, hy - 18, hx - 1, hy + 18, '#fff'), ['#e8e0d0', '#e8e0d0', '#e8e0d0'], { flat: true, noLine: true }); };
    const medkit = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => m.rect(x - 4, y + 1, 10, 8, '#fff'), R('#f0ece4'), { sw: 1 }); c.part(m => { m.rect(x, y + 2, 2, 6, '#fff'); m.rect(x - 2, y + 4, 6, 2, '#fff'); }, R('#d83a3a'), { flat: true, noLine: true }); c.part(m => m.rect(x - 1, y - 1, 4, 2, '#fff'), STEEL, { sw: 1 }); };
    const wrench = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => { ckThick(m, x, y + 2, x + 4, y - 12, 2); m.disc(x + 4.5, y - 13, 3, '#fff'); }, STEEL, { sw: 1, cut: m => m.rect(x + 4, y - 17, 2, 4, '#fff') }); };
    const rifle = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => { ckThick(m, x - 12, y - 10, x + 8, y + 6, 2); m.poly([[x + 4, y + 2], [x + 10, y + 5], [x + 9, y + 10], [x + 4, y + 6]], '#fff'); }, GUN, { sw: 1 }); c.part(m => m.poly([[x + 4, y + 3], [x + 11, y + 6], [x + 10, y + 11], [x + 5, y + 7]], '#fff'), R('#6a4228'), { sw: 1 }); c.part(m => m.rect(x - 5, y - 7, 4, 2, '#fff'), GUN, { flat: true }); };
    const basketVeg = (c, J) => { const x = J.cx, y = J.wy + 4;
      c.part(m => { m.disc(x - 3, y - 1, 2.6, '#fff'); m.disc(x + 3, y - 1, 2.4, '#fff'); }, R('#e86a2a'), { sw: 1 });
      c.part(m => { m.poly([[x, y - 2], [x - 1, y - 7], [x + 1, y - 7]], '#fff'); m.poly([[x + 3, y - 3], [x + 4, y - 8], [x + 6, y - 6]], '#fff'); m.poly([[x - 3, y - 3], [x - 5, y - 7], [x - 2, y - 6]], '#fff'); }, R('#5aa83a'), { sw: 1 });
      c.part(m => m.poly([[x - 7, y], [x + 7, y], [x + 5, y + 6], [x - 5, y + 6]], '#fff'), R('#c09050'), { sw: 1 });
      for (let i = -5; i <= 5; i += 2) c.px(x + i, y + 2, '#8a5a2a'); for (let i = -4; i <= 4; i += 2) c.px(x + i, y + 4, '#8a5a2a'); };
    const pan = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => ckThick(m, x, y, x + 3, y - 7, 2), DLEATHER, { sw: 1 }); c.part(m => m.ell(x + 6, y - 12, 5.5, 4.5, '#fff'), GUN, { sw: 1 }); c.part(m => m.ell(x + 6, y - 12, 3.5, 2.5, '#fff'), ['#1e1e24', '#2a2a32', '#3a3a44'], { flat: true, noLine: true }); };
    const tablet = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => m.rect(x - 3, y - 7, 9, 12, '#fff'), GUN, { sw: 1 }); c.part(m => m.rect(x - 2, y - 6, 7, 9, '#fff'), ['#3a8ac8', '#5ab0e8', '#a8e0ff'], { sw: 1, noLine: true }); c.px(x, y - 4, '#e8ffff'); c.px(x + 1, y - 4, '#e8ffff'); c.px(x, y - 2, '#e8ffff'); };
    const baton = (c, J) => { const [x, y] = J.handL.map(Math.round); c.part(m => ckThick(m, x, y, x - 3, y + 12, 2), GUN, { sw: 1 }); };
    const riot = (c, J) => { const x = J.cx + 13, y = J.wy - 2; c.part(m => m.rect(x - 6, y - 12, 12, 24, '#fff'), ['#3a4250', '#5a6474', '#8a94a6'], { sw: 1 }); c.part(m => m.rect(x - 4, y - 9, 8, 5, '#fff'), ['#6a9ab8', '#8ab8d0', '#c8e4f0'], { sw: 1, noLine: true }); c.part(m => m.rect(x - 4, y + 2, 8, 2, '#fff'), R('#e8c040'), { flat: true, noLine: true }); };
    const nomadStaff = (c, J) => { const x = Math.round(J.handR[0]); c.part(m => m.rect(x, J.hy - 8, 2, J.foot - J.hy + 8, '#fff'), R('#6a4a2a'), { sw: 1 }); c.part(m => { m.rect(x - 1, J.hy - 10, 4, 3, '#fff'); }, R('#8a6a3a'), { sw: 1 }); for (let i = 0; i < 3; i++) c.part(m => m.rect(x + 2, J.hy - 7 + i * 3, 3, 1, '#fff'), R(['#d84a3a', '#e8c040', '#3a8ac8'][i]), { flat: true, noLine: true }); };
    const binoc = (c, J) => { c.part(m => { m.rect(J.cx - 4, J.sy + 8, 3, 4, '#fff'); m.rect(J.cx + 1, J.sy + 8, 3, 4, '#fff'); m.rect(J.cx - 2, J.sy + 9, 4, 2, '#fff'); }, GUN, { sw: 1 }); };
    // ---------------- the cast ----------------
    const cast = [
      { cls: 'SURVIVOR', name: 'KADE MERCER', rib: '#4e8a3e', icon: 'peak',
        f: { skin: SK.warm, hair: { ramp: R('#6a3e22'), style: 'curly', fringe: 'side' }, iris: '#4a2a1a', mouth: 'flat',
          top: { ramp: R('#5a7a3a'), chest: 'vneck', under: R('#c8b890') }, coat: { ramp: R('#4e6e34'), len: 'hip', gap: 3, trim: R('#3a5228') }, legs: { kind: 'pants', ramp: R('#9a845a') },
          boots: { ramp: R('#5a3a24'), h: 10, cuff: R('#7a5a3a') }, pack: R('#6a5a3a'), belt: LEATHER, gloves: R('#4a3a2a'), hl: [5, -2], elL: [-14, 9], hr: [1, 2], item: hatchet },
        ch: { skin: SK.warm, hair: { ramp: R('#6a3e22'), style: 'curly' }, top: R('#4e6e34'), bottom: R('#9a845a'), pack: R('#6a5a3a'), item: { kind: 'axe', ramp: STEEL } } },
      { cls: 'HUNTER', name: 'WREN CALLOWAY', rib: '#9a5a32', icon: 'cross',
        f: { skin: SK.fair, hair: { ramp: R('#8a4a24'), style: 'pony', fringe: 'side' }, iris: '#3a5a2a', head: { type: 'cap', ramp: R('#6a6a3a'), visor: 0 }, mouth: 'smile',
          top: { ramp: R('#8a7a5a'), chest: 'laces' }, vest: R('#6a4a2e'), legs: { kind: 'pants', ramp: R('#5a4a3a') }, boots: { ramp: R('#4a3022'), h: 11 }, scarf: { ramp: R('#c03a2e'), tail: true, low: true },
          belt: DLEATHER, gloves: R('#5a3a24'), hr: [-5, -2], elR: [13, 9],
          back: (c, J) => { c.part(m => ckThick(m, J.cx - 5, J.sy + 14, J.cx - 11, J.sy - 6, 4), LEATHER, { sw: 1 }); for (let i = 0; i < 3; i++) c.part(m => m.poly([[J.cx - 10 - i * 2, J.sy - 7 - i], [J.cx - 13 - i * 2, J.sy - 9 - i], [J.cx - 12 - i * 2, J.sy - 4 - i]], '#fff'), R(i === 1 ? '#f0e8d8' : '#3a6a8a'), { sw: 1 }); },
          item: bowItem },
        ch: { skin: SK.fair, hair: { ramp: R('#8a4a24'), style: 'pony' }, head: { type: 'cap', ramp: R('#6a6a3a') }, top: R('#6a4a2e'), bottom: R('#5a4a3a'), accent: R('#c03a2e'), item: { kind: 'bow', ramp: R('#5a3a24') } } },
      { cls: 'MEDIC', name: 'JUNO PARK', rib: '#c83a42', icon: 'plus',
        f: { skin: SK.pale, hair: { ramp: R('#2e2838'), style: 'pigtails', fringe: 'center' }, iris: '#3a2a20', mouth: 'smile', blush: '#f0a8a0',
          top: { ramp: R('#d8d4cc'), chest: 'buttons', btn: '#8a8a90' }, legs: { kind: 'pants', ramp: R('#3a4250') }, boots: { ramp: R('#3a3a40'), h: 8 }, belt: R('#4a4a50'), buckle: '#c0c8d0',
          pack: R('#5a6a5a'), gloves: R('#e8e8f0'), hr: [0, 1], hl: [5, -2], elL: [-14, 9],
          top2: 1, front: (c, J) => { const x = J.cx - J.shW + 1, y = J.sy + 6; c.part(m => m.rect(x - 2, y, 4, 4, '#fff'), R('#f0f0f0'), { sw: 1 }); c.px(x - 1, y + 1, '#d83a3a'); c.px(x - 1, y + 2, '#d83a3a'); c.px(x - 2 + 0, y + 2, '#d83a3a'); c.px(x, y + 2, '#d83a3a'); c.px(x - 1, y + 3, '#d83a3a'); },
          item: medkit },
        ch: { skin: SK.pale, hair: { ramp: R('#2e2838'), style: 'pigtails' }, top: R('#d8d4cc'), bottom: R('#3a4250'), accent: R('#c83a42'), item: { kind: 'box', ramp: R('#f0ece4') } } },
      { cls: 'ENGINEER', name: 'OTTO BRANDT', rib: '#3a74b0', icon: 'gear',
        f: { skin: SK.fair, hair: { ramp: R('#3a2a22'), style: 'spiky', fringe: 'spiky' }, iris: '#3a4a6a', goggles: ['#3a2a22', '#5a4030', '#4ac0d8', '#a8f0ff'], mouth: 'grin',
          top: { ramp: R('#e07a2a'), chest: 'stitch' }, legs: { kind: 'pants', ramp: R('#4a4a52') }, boots: { ramp: R('#3a3a40'), h: 10 }, belt: R('#5a3a24'), buckle: '#c0c8d0', pack: R('#5a5a62'),
          gloves: R('#3a3a40'), cuffs: R('#b85a1a'), hl: [5, -2], elL: [-14, 9], hr: [0, -2],
          front: (c, J) => { for (const dx of [-5, 3]) c.part(m => m.rect(J.cx + dx, J.wy + 1, 3, 4, '#fff'), R('#6a4a2e'), { sw: 1 }); },
          item: wrench },
        ch: { skin: SK.fair, hair: { ramp: R('#3a2a22'), style: 'spiky' }, goggles: R('#4ac0d8'), top: R('#e07a2a'), bottom: R('#4a4a52'), pack: R('#5a5a62'), item: { kind: 'wrench', ramp: STEEL } } },
      { cls: 'SCOUT', name: 'ASH VARGA', rib: '#3e7a4e', icon: 'eye',
        f: { skin: SK.tan, hair: { ramp: R('#2a2a22'), style: 'short', fringe: 'side' }, iris: '#3a5a3a', head: { type: 'hood', ramp: R('#4a6a3a') }, mask: R('#2e3a2a'), brow: 'angry',
          top: { ramp: R('#5a6a44') }, coat: { ramp: R('#4a6638'), len: 'knee', gap: 3, flare: 5 }, legs: { kind: 'pants', ramp: R('#3a3e34') }, boots: { ramp: R('#2e2a24'), h: 11 }, belt: DLEATHER,
          gloves: R('#2e2a24'), hr: [-4, -6], hl: [3, -4], stance: 5, item: rifle, front: binoc },
        ch: { skin: SK.tan, hair: { ramp: R('#2a2a22'), style: 'short' }, head: { type: 'hood', ramp: R('#4a6a3a') }, mask: R('#2e3a2a'), top: R('#4a6638'), bottom: R('#3a3e34'), robe: false, item: { kind: 'rifle', ramp: GUN } } },
      { cls: 'FARMER', name: 'DELLA ROWE', rib: '#b0942a', icon: 'leaf',
        f: { skin: SK.warm, hair: { ramp: R('#a85a2a'), style: 'braids', fringe: 'center' }, iris: '#4a3a1a', head: { type: 'wide', ramp: R('#e0c070'), band: R('#c04a3a') }, blush: '#e88a7a', mouth: 'grin',
          top: { ramp: R('#c84a3a'), chest: 'buttons', btn: '#f0e0c0' }, apron: R('#4a6aa8'), legs: { kind: 'pants', ramp: R('#4a6aa8') }, boots: { ramp: R('#5a3a24'), h: 9 },
          hl: [8, -2], hr: [-8, -2], front: basketVeg,
          top2: 1 },
        ch: { skin: SK.warm, hair: { ramp: R('#a85a2a'), style: 'braids' }, head: { type: 'wide', ramp: R('#e0c070'), band: R('#c04a3a') }, top: R('#c84a3a'), bottom: R('#4a6aa8'), apron: R('#4a6aa8'), item: { kind: 'basket', ramp: R('#c09050') } } },
      { cls: 'COOK', name: 'BIG SAL', rib: '#d0702a', icon: 'fork',
        f: { skin: SK.warm, broad: true, hair: { ramp: R('#4a2e1e'), style: 'short', fringe: 'slick' }, beard: R('#4a2e1e'), iris: '#3a2210', head: { type: 'bandana', ramp: R('#f0ece4') }, mouth: 'grin',
          top: { ramp: R('#8a6a4a'), sleeves: 'short' }, apron: R('#f0ece4'), legs: { kind: 'pants', ramp: R('#4a4048') }, boots: { ramp: R('#3a2a22'), h: 8 }, pack: R('#7a5a3a'),
          hl: [5, -2], elL: [-15, 9], hr: [1, -2], item: pan,
          front: (c, J) => { const x = J.cx - 4, y = J.wy + 3; c.part(m => m.rect(x, y, 8, 5, '#fff'), R('#e0dcd0'), { sw: 1 }); c.part(m => { m.rect(x + 2, y - 4, 1, 6, '#fff'); m.rect(x + 5, y - 3, 1, 5, '#fff'); }, STEEL, { flat: true, noLine: true }); } },
        ch: { skin: SK.warm, hair: { ramp: R('#4a2e1e'), style: 'short' }, beard: R('#4a2e1e'), head: { type: 'bandana', ramp: R('#f0ece4') }, top: R('#8a6a4a'), sleeve: SK.warm, bottom: R('#4a4048'), apron: R('#f0ece4'), pack: R('#7a5a3a'), item: { kind: 'pan', ramp: GUN } } },
      { cls: 'SCIENTIST', name: 'DR IMRE LUX', rib: '#7a52b0', icon: 'flask',
        f: { skin: SK.fair, hair: { ramp: R('#3a3040'), style: 'bob', fringe: 'blunt' }, iris: '#4a3a6a', glasses: '#2a2030', mouth: 'flat',
          top: { ramp: R('#4a4a5a'), chest: 'vneck', under: R('#e0dce0') }, coat: { ramp: R('#ece8e4'), len: 'knee', gap: 3, flare: 4 }, legs: { kind: 'pants', ramp: R('#3a3a48') }, boots: { ramp: R('#2a2a30'), h: 6 },
          hl: [2, 0], hr: [-3, -6], elR: [12, 10], item: tablet },
        ch: { skin: SK.fair, hair: { ramp: R('#3a3040'), style: 'short' }, glasses: '#2a2030', top: R('#ece8e4'), bottom: R('#3a3a48'), item: { kind: 'tablet', ramp: GUN } } },
      { cls: 'GUARD', name: 'VANCE HOLT', rib: '#5a6474', icon: 'shield',
        f: { skin: SK.tan, broad: true, hair: { ramp: R('#2a2420'), style: 'buzz', fringe: 'slick' }, beard: R('#4a3a30'), iris: '#2a2020', brow: 'angry', mouth: 'flat', head: { type: 'cap', ramp: R('#3a4250'), badge: '#e8c040' },
          top: { ramp: R('#3e4654') }, vest: R('#2e343e'), legs: { kind: 'pants', ramp: R('#2e343e') }, boots: { ramp: R('#1e2026'), h: 12 }, belt: R('#1e2026'), buckle: '#a0a8b8', gloves: R('#1e2026'),
          pauldrons: ['#2a3038', '#3e4654', '#5a6474'], hl: [-1, 2], stance: 5, item: baton, front: riot },
        ch: { skin: SK.tan, hair: { ramp: R('#2a2420'), style: 'buzz' }, beard: R('#4a3a30'), head: { type: 'cap', ramp: R('#3a4250') }, top: R('#2e343e'), bottom: R('#2e343e'), item: { kind: 'shield', ramp: ['#3a4250', '#5a6474', '#8a94a6'] } } },
      { cls: 'NOMAD', name: 'SELA DUNE', rib: '#b84a5a', icon: 'tent',
        f: { skin: SK.tan, hair: { ramp: R('#7a4ab0'), style: 'long', fringe: 'side', len: 18 }, iris: '#8a3a6a', goggles: ['#4a3022', '#6a4a30', '#e8a040', '#fff0a0'], mouth: 'smile',
          top: { ramp: R('#c8a878'), chest: 'laces' }, coat: { ramp: R('#8a5a3a'), len: 'knee', gap: 4, flare: 6 }, legs: { kind: 'pants', ramp: R('#5a4a3a') }, boots: { ramp: R('#5a3a24'), h: 12, cuff: R('#7a5a3a') },
          scarf: { ramp: R('#c83a4a'), tail: true }, cape: { ramp: R('#a83040'), len: 34, flare: 5 }, belt: DLEATHER, gloves: R('#5a3a24'), hr: [0, -4], hl: [5, -2], elL: [-14, 9], item: nomadStaff },
        ch: { skin: SK.tan, hair: { ramp: R('#7a4ab0'), style: 'long' }, goggles: R('#e8a040'), top: R('#8a5a3a'), bottom: R('#5a4a3a'), cape: R('#a83040'), accent: R('#c83a4a'), item: { kind: 'staff', ramp: R('#6a4a2a') } } },
    ];
    // ---------------- icons (7x7) ----------------
    const ICON = {
      peak: ['0001000', '0011100', '0011100', '0111010', '0110110', '1111111', '0000000'],
      cross: ['0011100', '0100010', '1101011', '1011101', '1101011', '0100010', '0011100'],
      plus: ['0011100', '0011100', '1111111', '1111111', '1111111', '0011100', '0011100'],
      gear: ['0101010', '1111111', '0110110', '1100011', '0110110', '1111111', '0101010'],
      eye: ['0000000', '0011100', '0100010', '1101011', '0100010', '0011100', '0000000'],
      leaf: ['0000111', '0011111', '0111110', '0111110', '0111100', '0100000', '1000000'],
      fork: ['1010010', '1010110', '1110110', '0100110', '0100010', '0100010', '0100010'],
      flask: ['0011100', '0001000', '0001000', '0010100', '0101110', '1011111', '1111111'],
      shield: ['1111111', '1111111', '1111111', '1111111', '0111110', '0011100', '0001000'],
      tent: ['0001000', '0010100', '0010100', '0101010', '0101010', '1011101', '1111111'],
    };
    const icon = (name, x, y, col) => { const g = ICON[name]; for (let j = 0; j < 7; j++) for (let i = 0; i < 7; i++) if (g[j][i] === '1') pb.px(x + i, y + j, col); };
    // ---------------- background: warm paper ----------------
    pb.vgrad(0, 0, w, h, ['#f6f2e8', '#f1ece0', '#ebe5d6']);
    { const r = RNG(202); for (let i = 0; i < 1600; i++) { const x = r() * w | 0, y = r() * h | 0; pb.px(x, y, r() < 0.5 ? '#e6dfcf' : '#f9f6ee'); } }
    // title
    const title = '2D SURVIVAL RPG';
    const tx = Math.floor((w - ptextW(title, 2)) / 2);
    ptext(pb, title, tx, 3, '#2e3a4a', 2, '#ddd6c6');
    const sub = '10 SURVIVORS - CHARACTER ASSETS';
    
    const sx0 = Math.floor((w - ptextW(sub)) / 2); ptext(pb, sub, sx0, 15, '#7a7468'); pb.rect(sx0 - 40, 17, 34, 1, '#b8b0a0'); pb.rect(sx0 + ptextW(sub) + 6, 17, 34, 1, '#b8b0a0');
    const tags = 'SURVIVE - CRAFT - BUILD';
    ptext(pb, tags, w - 8 - ptextW(tags), 7, '#8a8474');
    ptext(pb, 'WALK: DOWN LEFT RIGHT UP', 8, 7, '#8a8474');
    // ---------------- cells ----------------
    for (let i = 0; i < cast.length; i++) {
      const C = cast[i], col = i % 5, row = (i / 5) | 0;
      const cx = 48 + col * 96, ry = 24 + row * 123;
      const fig = ckFigure(C.f, 64, 84).finish();
      ckShadow(pb, cx, ry + 78, 18, 3.2, '#cfc6b2', '#ddd5c3');
      pb.draw(fig, cx - 32, ry - 5);
      // class ribbon with icon box
      const rb = C.rib, rw = 72, rx = cx - rw / 2, rY = ry + 80;
      pb.rect(rx + 1, rY + 1, rw, 10, '#cfc6b2');
      pb.rect(rx, rY, rw, 10, rb); pb.rect(rx, rY, rw, 1, mix(rb, '#ffffff', 0.3)); pb.rect(rx, rY + 9, rw, 1, ckDark(rb, 0.15));
      pb.rect(rx, rY, 11, 10, ckDark(rb, 0.2)); icon(C.icon, rx + 2, rY + 2, '#fff8ec');
      ptext(pb, C.cls, rx + 11 + Math.floor((rw - 11 - ptextW(C.cls)) / 2), rY + 3, '#fff8ec', 1, ckDark(rb, 0.5));
      ptext(pb, C.name, cx - Math.floor(ptextW(C.name) / 2), rY + 11, '#8a8272');
      const dirs = ['down', 'left', 'right', 'up'];
      for (let j = 0; j < 4; j++) {
        const sx = cx - 42 + j * 21, sy = ry + 97;
        ckShadow(pb, sx + 9, sy + 22, 6, 1.6, '#d2c9b6', '#ddd6c5');
        pb.draw(ckChibi(C.ch, dirs[j], 0), sx, sy);
      }
    }
    pb.present(ctx);
    this.info = 'colours ' + pb.countColours();
  },
};
