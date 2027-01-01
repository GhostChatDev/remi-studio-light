// c03 Pixel character lineup: 15 original full-body pixel characters (about 60 px tall) on mid grey, soft shadows, names above.
// Honest pixel art: 480x270 base, x4 nearest neighbour. Character kit in ckit.js (mine).
function ckLoad() { return new Promise((res, rej) => { if (window.CKIT) return res(); const s = document.createElement('script'); s.src = 'ckit.js'; s.onload = res; s.onerror = () => rej(new Error('ckit.js missing')); document.head.appendChild(s); }); }

GENRES['03'] = {
  async draw(ctx) {
    await ckLoad();
    const w = 480, h = 270, pb = new PB(w, h);
    const R = ckRamp;
    const SK = { fair: R('#f0c4a0'), warm: R('#d89a70'), tan: R('#b87a52'), deep: R('#6e4430'), pale: R('#f6dccc'), olive: R('#c89a6a') };
    const STEEL = ['#4a5262', '#8a94a6', '#d8e0ec'], WOOD = R('#8a5a32'), DARK = ['#1e1e24', '#34343e', '#54545e'];
    const T = 60;
    // ---------------- items ----------------
    const flashlight = (side) => (c, J) => { const [x, y] = (side < 0 ? J.handL : J.handR).map(Math.round); c.part(m => ckThick(m, x, y, x + side * 6, y + 2, 2), DARK, { sw: 1 }); c.part(m => m.rect(x + side * 6 - (side < 0 ? 1 : 0), y, 2, 4, '#fff'), ['#e8c040', '#ffe070', '#fff8c0'], { flat: true, noLine: true }); };
    const camera = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => m.rect(x - 4, y - 2, 8, 5, '#fff'), DARK, { sw: 1 }); c.part(m => m.disc(x, y + 0.5, 1.6, '#fff'), ['#5a8ab8', '#8ac0e8', '#e0f4ff'], { flat: true, noLine: true }); c.px(x + 2, y - 3, '#e8e8e8'); };
    const cane = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => { m.rect(x, y, 1, J.foot - y, '#fff'); m.rect(x - 2, y - 1, 3, 1, '#fff'); }, R('#5a3420'), { flat: true }); };
    const wrench = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => { ckThick(m, x, y, x + 1, y + 9, 2); m.disc(x + 1.5, y + 11, 2.4, '#fff'); }, STEEL, { sw: 1, cut: m => m.rect(x + 1, y + 11, 1, 3, '#fff') }); };
    const book = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => m.rect(x - 3, y - 4, 6, 8, '#fff'), R('#7a2a3a'), { sw: 1 }); c.part(m => m.rect(x - 3, y - 4, 1, 8, '#fff'), R('#e0c060'), { flat: true, noLine: true }); };
    const lantern = (c, J) => { const [x, y] = J.handL.map(Math.round); c.part(m => m.rect(x - 1, y + 1, 2, 2, '#fff'), DARK, { flat: true }); c.part(m => m.rect(x - 2, y + 3, 5, 6, '#fff'), DARK, { sw: 1 }); c.part(m => m.rect(x - 1, y + 4, 3, 4, '#fff'), ['#f0a030', '#ffd060', '#fff4c0'], { flat: true, noLine: true }); };
    const umbrella = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => { m.rect(x, y - 2, 1, J.foot - y - 2, '#fff'); }, DARK, { flat: true }); c.part(m => m.poly([[x - 2, y - 2], [x + 3, y - 2], [x + 2, J.foot - 4], [x, J.foot - 2]], '#fff'), R('#4a2a5a'), { sw: 1 }); c.part(m => m.rect(x - 1, y - 4, 3, 2, '#fff'), DARK, { flat: true }); };
    const shovel = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => m.rect(x, y - 14, 2, J.foot - y + 6, '#fff'), WOOD, { sw: 1 }); c.part(m => m.rect(x - 1, y - 16, 4, 2, '#fff'), WOOD, { sw: 1 }); c.part(m => m.poly([[x - 3, J.foot - 9], [x + 4, J.foot - 9], [x + 4, J.foot - 3], [x + 0.5, J.foot], [x - 3, J.foot - 3]], '#fff'), STEEL, { sw: 1 }); };
    const mic = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => ckThick(m, x, y, x - 1, y - 5, 1), DARK, { flat: true }); c.part(m => m.disc(x - 1, y - 6, 1.6, '#fff'), STEEL, { flat: true }); };
    const satchel = (c, J) => { c.part(m => m.rect(J.cx + 5, J.hipY - 2, 7, 6, '#fff'), R('#8a5a32'), { sw: 1 }); };
    const phone = (c, J) => { const [x, y] = J.handR.map(Math.round); c.part(m => m.rect(x - 1, y - 4, 3, 5, '#fff'), DARK, { flat: true }); c.px(x, y - 3, '#8ad0ff'); c.px(x, y - 2, '#8ad0ff'); };
    // ---------------- the lineup (all original) ----------------
    const cast = [
      { n: ['IVY', 'MOREAU'], s: { skin: SK.pale, hair: { ramp: R('#2a2030'), style: 'long', fringe: 'blunt', len: 20 }, iris: '#4a3a6a', head: { type: 'headband', ramp: R('#c83a4a') }, blush: '#f0a8a8',
        top: { ramp: R('#2e3a6a'), chest: 'vneck', under: R('#f0ece4') }, legs: { kind: 'skirt', ramp: R('#a83a3a'), len: 15, pleats: true }, tights: SK.pale, socks: { ramp: R('#f0ece4'), h: 11 }, boots: { ramp: R('#3a2420'), h: 4 },
        scarf: { ramp: R('#c83a4a'), low: true }, hl: [2, 0], hr: [-1, 2], stance: 3, item: book } },
      { n: ['TOBIAS', 'KELL'], s: { skin: SK.fair, hair: { ramp: R('#8a5a2a'), style: 'short', fringe: 'side' }, iris: '#3a5a7a', head: { type: 'beanie', ramp: R('#3a7a6a'), pom: R('#e8e0d0') }, mouth: 'open',
        top: { ramp: R('#d8a030'), chest: 'stitch' }, legs: { kind: 'pants', ramp: R('#3a5a8a') }, boots: { ramp: R('#e8e4dc'), h: 4 }, hr: [2, -3], elR: [11, 10], stance: 4, item: flashlight(1) } },
      { n: ['NELL', 'ASHBY'], s: { skin: SK.fair, hair: { ramp: R('#e8c870'), style: 'bob', fringe: 'side' }, iris: '#3a6a4a', mouth: 'smile',
        top: { ramp: R('#3a3a44'), chest: 'vneck', under: R('#e0dcd8') }, coat: { ramp: R('#c8a870'), len: 'knee', gap: 2, flare: 4 }, belt: R('#a8885a'), legs: { kind: 'pants', ramp: R('#2e2e36') }, boots: { ramp: R('#5a2e24'), h: 7 },
        hr: [-2, -5], elR: [11, 10], hl: [4, -1], elL: [-11, 9], item: camera } },
      { n: ['RUFUS', 'GRAY'], s: { skin: SK.warm, hair: { ramp: R('#d8d4cc'), style: 'buzz', fringe: 'slick' }, beard: R('#e8e4dc'), iris: '#3a3a3a', eyes: 'closed', mouth: 'flat', glasses: '#3a2a20',
        top: { ramp: R('#6a5a7a'), chest: 'buttons', btn: '#e0d0b0' }, legs: { kind: 'pants', ramp: R('#5a4a3a') }, boots: { ramp: R('#2e2420'), h: 4 }, scarf: { ramp: R('#8a3a3a'), low: true }, hr: [0, 0], stance: 3, headDy: 1, item: cane } },
      { n: ['MAE', 'OKAFOR'], s: { skin: SK.deep, hair: { ramp: R('#2a1e1a'), style: 'curly', fringe: 'slick' }, iris: '#2a1a10', head: { type: 'headband', ramp: R('#e8b030') }, mouth: 'grin',
        top: { ramp: R('#f0ece4'), sleeves: 'short' }, apron: R('#3a6aa0'), legs: { kind: 'pants', ramp: R('#3a6aa0') }, boots: { ramp: R('#3a2a22'), h: 8 }, gloves: R('#e8b030'), hl: [5, -2], elL: [-12, 9], hr: [0, -1], item: wrench } },
      { n: ['SORA', 'VANCE'], s: { skin: SK.pale, hair: { ramp: R('#e85aa8'), style: 'mohawk', fringe: 'slick' }, iris: '#5a2a5a', brow: 'angry', mouth: 'flat',
        top: { ramp: R('#2e2a30'), chest: 'vneck', under: R('#c83a5a') }, coat: { ramp: R('#1e1e24'), len: 'hip', gap: 3, flare: 1, trim: ['#8a8a94', '#8a8a94', '#8a8a94'] }, legs: { kind: 'pants', ramp: R('#4a4a6a') }, boots: { ramp: R('#1e1e22'), h: 12, cuff: ['#6a6a74', '#8a8a94', '#c0c0c8'] },
        belt: R('#1e1e22'), buckle: '#c0c0c8', hl: [4, -1], elL: [-11, 9], hr: [4, -1], elR: [11, 9], stance: 5 } },
      { n: ['ELIAS', 'FENN'], s: { skin: SK.olive, hair: { ramp: R('#4a3a2e'), style: 'short', fringe: 'part' }, iris: '#3a3a2a', glasses: '#2a2020', mouth: 'smile',
        top: { ramp: R('#f0ece0'), chest: 'buttons', btn: '#8a8070' }, vest: R('#7a6a4a'), legs: { kind: 'pants', ramp: R('#5a5040') }, boots: { ramp: R('#3a2620'), h: 4 },
        front: (c, J) => { c.px(J.cx - 2, J.sy + 1, '#a83a3a'); c.px(J.cx + 1, J.sy + 1, '#a83a3a'); c.px(J.cx - 1, J.sy + 2, '#a83a3a'); c.px(J.cx, J.sy + 2, '#a83a3a'); }, hr: [-4, -3], elR: [10, 10], stance: 3, back: satchel, item: book } },
      { n: ['JUNIPER', ''], s: { T: 52, skin: SK.fair, hair: { ramp: R('#c86a2a'), style: 'short', fringe: 'center' }, iris: '#3a5a2a', head: { type: 'hood', ramp: R('#f0c030') }, blush: '#f0a090', mouth: 'open',
        top: { ramp: R('#f0c030') }, coat: { ramp: R('#e8b828'), len: 'knee', gap: 1, flare: 4, trim: R('#c89018') }, legs: { kind: 'pants', ramp: R('#4a5a7a') }, boots: { ramp: R('#d83a3a'), h: 8 }, hl: [0, 1], stance: 3, item: lantern } },
      { n: ['HAZEL', 'QUILL'], s: { skin: SK.pale, hair: { ramp: R('#e8e4f0'), style: 'long', fringe: 'part', len: 28 }, iris: '#8a3a8a', mouth: 'flat', lash: '#3a1a3a',
        top: { ramp: R('#2a2030') }, legs: { kind: 'dress', ramp: R('#2a2030'), len: 28, trim: R('#6a3a7a') }, tights: DARK, boots: { ramp: R('#1e1a22'), h: 9 }, cuffs: R('#6a3a7a'),
        hr: [1, -2], stance: 3, item: umbrella } },
      { n: ['OWEN', 'PARRISH'], s: { skin: SK.tan, hair: { ramp: R('#2a2420'), style: 'short', fringe: 'slick' }, iris: '#2a2020', head: { type: 'wide', ramp: R('#8a6a3a'), band: R('#4a3a22') }, mouth: 'flat',
        top: { ramp: R('#b8a070'), chest: 'buttons', btn: '#5a4a2a' }, legs: { kind: 'pants', ramp: R('#6a6040') }, boots: { ramp: R('#3a2a1e'), h: 9 }, belt: R('#3a2a1e'), buckle: '#d8b040',
        front: (c, J) => { c.part(m => m.rect(J.cx - J.shW + 3, J.sy + 4, 3, 3, '#fff'), R('#e0b030'), { flat: true, noLine: true }); }, hl: [2, -3], elL: [-11, 10], hr: [5, -2], elR: [12, 9], item: flashlight(-1) } },
      { n: ['LENA', 'SVOBODA'], s: { skin: SK.fair, hair: { ramp: R('#e0a040'), style: 'pony', fringe: 'side' }, iris: '#3a6aa0', mouth: 'grin', blush: '#f0a090',
        top: { ramp: R('#d83a3a'), chest: 'stitch' }, coat: { ramp: R('#c8302e'), len: 'hip', gap: 2, flare: 1, trim: ['#f0ece4', '#f0ece4', '#f0ece4'] }, legs: { kind: 'shorts', ramp: R('#2e3a5a') }, skinLegs: true, socks: { ramp: R('#f0ece4'), h: 6 }, boots: { ramp: R('#f0ece4'), h: 3 },
        hl: [3, -6], elL: [-11, 8], hr: [-1, 1], stance: 5 } },
      { n: ['PIP', 'HOLLOWAY'], s: { T: 52, skin: SK.warm, hair: { ramp: R('#3a2a1e'), style: 'short', fringe: 'spiky' }, iris: '#2a1a10', head: { type: 'cap', ramp: R('#2e7ad8'), visor: 2 }, mouth: 'grin',
        top: { ramp: R('#5aa84a'), sleeves: 'short' }, legs: { kind: 'shorts', ramp: R('#8a7a5a') }, socks: { ramp: R('#e8e4dc'), h: 5 }, boots: { ramp: R('#d83a3a'), h: 3 }, pack: R('#e8803a'), strap: R('#c86a2a'), hl: [0, 0], hr: [1, -1], stance: 3 } },
      { n: ['MARGOT', 'LACE'], s: { skin: SK.fair, hair: { ramp: R('#a83a2a'), style: 'wild', fringe: 'side', len: 22 }, iris: '#3a6a3a', mouth: 'open', lash: '#2a1010', blush: '#f09090',
        top: { ramp: R('#c8203a'), sleeves: 'none' }, legs: { kind: 'robe', ramp: R('#c8203a'), trim: R('#e8c040') }, boots: { ramp: R('#1e1a1a'), h: 3 }, gloves: R('#1e1a22'), cuffs: R('#1e1a22'),
        hr: [-2, -7], elR: [12, 9], hl: [3, -1], elL: [-11, 9], item: mic } },
      { n: ['KAITO', 'REN'], s: { skin: SK.fair, hair: { ramp: R('#1e2030'), style: 'short', fringe: 'center' }, iris: '#2a2a3a', glasses: '#2a2030', mouth: 'flat',
        top: { ramp: R('#5a6a8a'), chest: 'vneck', under: R('#f0ece4') }, sleeveRamp: R('#f0ece4'), legs: { kind: 'pants', ramp: R('#2e2e3a') }, boots: { ramp: R('#3a2a22'), h: 4 }, strap: R('#6a4a2a'),
        back: satchel, hr: [-3, -4], elR: [10, 10], item: phone } },
      { n: ['BRAM', 'OSTROV'], s: { skin: SK.warm, broad: true, hair: { ramp: R('#7a3a1e'), style: 'short', fringe: 'side' }, beard: R('#7a3a1e'), iris: '#2a2010', mouth: 'flat', brow: 'angry',
        top: { ramp: R('#b8302e'), chest: 'buttons', btn: '#3a2020',
          detail: (c, J) => { for (let y = J.sy; y < J.hipY + 1; y++) for (let x = J.cx - J.shW; x <= J.cx + J.shW; x++) { const v = c.pb.get(x, y); if (v && ((x + 64) % 4 === 0 || y % 4 === 0) && hex32(v) !== '#000000') c.px(x, y, (x + 64) % 4 === 0 && y % 4 === 0 ? '#3a1a1e' : '#7a1e24'); } } },
        legs: { kind: 'pants', ramp: R('#3a4a6a') }, boots: { ramp: R('#4a3020'), h: 10 }, belt: R('#3a2620'), buckle: '#c0a060', gloves: R('#8a5a32'), hr: [0, 2], hl: [5, -2], elL: [-14, 9], stance: 5, item: shovel } },
    ];
    // ---------------- background: mid grey with a soft vignette ----------------
    pb.fill('#707076');
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const dx = (x - w / 2) / (w / 2), dy = (y - h / 2) / (h / 2), d = dx * dx * 0.6 + dy * dy * 0.8;
      const t = (BAYER[y & 3][x & 3] + 0.5) / 16;
      if (d > 0.55 + t * 0.35) pb.px(x, y, '#68686e'); if (d > 1.0 + t * 0.4) pb.px(x, y, '#616167');
    }
    ptext(pb, 'PIXEL CAST LINEUP', 8, 4, '#f0eee8', 2, '#3e3e44');
    ptext(pb, '15 ORIGINAL CHARACTERS - ABOUT 60 PX TALL - ALL NAMES MADE UP', 8, 16, '#b8b8bc');
    ptext(pb, '2D GAME STUDIO', w - 8 - ptextW('2D GAME STUDIO'), h - 8, '#e8e6e0', 1, '#4a4a50');
    // ---------------- rows ----------------
    const rows = [cast.slice(0, 5), cast.slice(5, 10), cast.slice(10, 15)];
    for (let r = 0; r < 3; r++) {
      const ry = 30 + r * 80;
      rows[r].forEach((C, i) => {
        const cx = Math.round(240 + (i - 2) * 92);
        const S = Object.assign({ T }, C.s);
        const fig = ckFigure(S, 56, 72).finish();
        let top = 0; while (top < 72 && !fig.d.slice(top * 56, top * 56 + 56).some(v => v)) top++;
        ckShadow(pb, cx + 5, ry + 70, 18, 3.6, '#4e4e54', '#5a5a60');
        pb.draw(fig, cx - 28, ry + 1);
        // name above the head (two lines, pixel font)
        const ny = ry + 1 + top - 3 - (C.n[1] ? 12 : 6);
        ptext(pb, C.n[0], cx - Math.floor(ptextW(C.n[0]) / 2), ny, '#fbf8f0', 1, '#38383e');
        if (C.n[1]) ptext(pb, C.n[1], cx - Math.floor(ptextW(C.n[1]) / 2), ny + 6, '#fbf8f0', 1, '#38383e');
      });
    }
    pb.present(ctx);
    this.info = 'colours ' + pb.countColours();
  },
};
