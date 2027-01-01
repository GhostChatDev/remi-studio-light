// Genre 33b Arena bomber, retro pixel. The same game and cast as g33 (Rusk the fox, Pebble the frog, Dugg the mole,
// Mimi the cat, and our own "spark-bulb" bomb), drawn as honest 16-bit pixel art: base 384x216, shown x5 with no smoothing.
// Stage mode on "Lantern Wharf": two kinds of our own enemies (drip slimes, cog beetles) and an exit hatch found under a crate.
GENRES['33b'] = {
  async draw(ctx) {
    const r = RNG(3334);
    const pb = new PB(384, 216);
    const INK = '#1a1424';
    const PC = {
      fox: { c: '#ff4a3d', d: '#b82a2a', name: 'RUSK' },
      frog: { c: '#2f8cff', d: '#1d56b0', name: 'PEBBLE' },
      mole: { c: '#ffc928', d: '#c48a10', name: 'DUGG' },
      cat: { c: '#b45cff', d: '#7a32c0', name: 'MIMI' },
    };
    const COLS = 21, ROWS = 11, TS = 16, OX = 24, OY = 30;
    const cx = c => OX + c * TS, cy = rr => OY + rr * TS;
    const spr = (w, h, fn) => { const s = new PB(w, h); fn(s); return s.outline(INK); };

    // ---------- water around the pier ----------
    pb.vgrad(0, 0, 384, 216, ['#14243a', '#1c3450', '#14243a']);
    for (let i = 0; i < 90; i++) { const x = Math.floor(r() * 384), y = 24 + Math.floor(r() * 192); pb.rect(x, y, 3 + Math.floor(r() * 4), 1, '#2c4a6a'); }

    // ---------- the board ----------
    const key = (c, rr) => c + ',' + rr;
    const solid = (c, rr) => c % 2 === 1 && rr % 2 === 1;
    const BLAST = { c: 8, r: 4, len: 3 };
    const fire = new Map(); // cells on fire -> 'c' centre, 'h' / 'v' arm, 'L','R','U','D' ends
    fire.set(key(8, 4), 'c');
    for (const [dx, dy, arm, end] of [[1, 0, 'h', 'R'], [-1, 0, 'h', 'L'], [0, 1, 'v', 'D'], [0, -1, 'v', 'U']]) {
      for (let k = 1; k <= BLAST.len; k++) {
        const c = BLAST.c + dx * k, rr = BLAST.r + dy * k;
        if (c < 0 || rr < 0 || c >= COLS || rr >= ROWS || solid(c, rr)) break;
        fire.set(key(c, rr), k === BLAST.len ? end : arm);
      }
    }
    // power-ups popping where the blast broke crates, one already lying on the floor
    // the blast ends where it broke a crate: those end cells (inside its + reach) hold the pops
    const POPS = [{ c: 8, r: 1, t: 'bomb' }, { c: 8, r: 7, t: 'fire' }, { c: 11, r: 4, t: 'speed' }, { c: 14, r: 6, t: 'kick', lying: true }];
    const DEBRIS = [[8, 1], [8, 7], [11, 4]];
    const ENEMIES = [[2, 8], [18, 4], [10, 10], [20, 1]];
    const inBlast = (c, rr) => fire.has(key(c, rr));
    for (const [c, rr] of DEBRIS) if (!inBlast(c, rr)) throw new Error(`debris at ${c},${rr} is outside the blast`);
    const keep = new Set([...fire.keys(), ...POPS.map(p => key(p.c, p.r)), ...DEBRIS.map(([c, rr]) => key(c, rr))]);
    // cells kept clear: start corners, the actors, the kicked bomb's lane, the exit
    for (const [c, rr] of [[0, 0], [1, 0], [0, 1], [2, 0], [3, 0], [2, 1], [12, 5], [12, 6], [13, 6], [14, 8], [15, 8], [16, 8], [17, 8], [18, 8], [19, 8], [20, 8],
      [5, 8], [4, 8], [6, 8], [14, 2], [15, 2], [13, 2], [19, 6], [20, 6], [18, 10], [17, 10], [19, 10], [20, 10], [20, 9], [0, 10], [1, 10], [0, 9], [2, 2], ...ENEMIES]) keep.add(key(c, rr));
    const crate = new Set();
    for (let rr = 0; rr < ROWS; rr++) for (let c = 0; c < COLS; c++) if (!solid(c, rr) && !keep.has(key(c, rr)) && r() < 0.55) crate.add(key(c, rr));

    // rim wall (top and bottom bands, side columns) with harbour lanterns
    const RIM = '#4a5468', RIMT = '#7a869a', RIMD = '#2e3446';
    pb.rect(OX - 8, OY - 8, COLS * TS + 16, 8, RIMT); pb.rect(OX - 8, OY - 2, COLS * TS + 16, 2, RIM);
    pb.rect(OX - 8, OY, 8, ROWS * TS, RIM); pb.rect(OX + COLS * TS, OY, 8, ROWS * TS, RIM);
    pb.rect(OX - 8, OY, 3, ROWS * TS, RIMT); pb.rect(OX + COLS * TS + 5, OY, 3, ROWS * TS, RIMD);
    pb.rect(OX - 8, OY + ROWS * TS, COLS * TS + 16, 6, RIM); pb.rect(OX - 8, OY + ROWS * TS + 6, COLS * TS + 16, 2, RIMD);
    for (let i = 0; i <= COLS; i += 4) { const x = OX - 8 + i * TS + 4; pb.rect(x, OY - 7, 6, 4, '#ffd36a'); pb.rect(x + 1, OY - 6, 4, 2, '#fff6dc'); pb.rect(x + 2, OY - 9, 2, 2, RIMD); }
    for (let i = 0; i < COLS * TS + 16; i += 8) pb.rect(OX - 8 + i, OY + ROWS * TS + 2, 1, 4, RIMD);

    // floor: weathered pier boards in a soft checker so the grid reads
    for (let rr = 0; rr < ROWS; rr++) for (let c = 0; c < COLS; c++) {
      const x = cx(c), y = cy(rr), a = (c + rr) % 2 ? '#7d8f68' : '#738660';
      pb.rect(x, y, TS, TS, a);
      pb.rect(x, y + 7, TS, 1, '#66784f'); pb.rect(x, y + 15, TS, 1, '#5d6f49');
      if (r() < 0.5) pb.px(x + 3 + Math.floor(r() * 10), y + 2 + Math.floor(r() * 4), '#8a9c74');
      if (r() < 0.3) pb.px(x + 2 + Math.floor(r() * 12), y + 10 + Math.floor(r() * 4), '#5d6f49');
    }
    // contact shadow under every block and crate (on the cell below and to the right)
    for (let rr = 0; rr < ROWS; rr++) for (let c = 0; c < COLS; c++) if (solid(c, rr) || crate.has(key(c, rr))) {
      if (rr + 1 < ROWS) pb.dith(cx(c), cy(rr + 1), TS, 3, '#5d6f49', '#4a5a3a', 0.6);
    }
    // the dropped bomb's pre-glow and scorch marks of old blasts
    for (const [c, rr] of [[6, 2], [16, 4], [10, 10]]) pb.dith(cx(c) + 3, cy(rr) + 5, 10, 7, '#5d6f49', '#3a3a32', 0.5);

    // ---------- the blast (on the floor, under everything that stands) ----------
    const FC = ['#c8281e', '#ff7a1a', '#ffd23a', '#fff6dc'];
    for (const [k, t] of fire) {
      const [c, rr] = k.split(',').map(Number), x = cx(c), y = cy(rr);
      const band = (w, i) => {
        const o = (16 - w) / 2;
        if (t === 'h' || t === 'c') pb.rect(x, y + o, TS, w, FC[i]);
        if (t === 'v' || t === 'c') pb.rect(x + o, y, w, TS, FC[i]);
        if (t === 'L') { pb.rect(x + 4, y + o, 12, w, FC[i]); pb.ell(x + 5, y + 8, w / 2, w / 2, FC[i]); }
        if (t === 'R') { pb.rect(x, y + o, 12, w, FC[i]); pb.ell(x + 11, y + 8, w / 2, w / 2, FC[i]); }
        if (t === 'U') { pb.rect(x + o, y + 4, w, 12, FC[i]); pb.ell(x + 8, y + 5, w / 2, w / 2, FC[i]); }
        if (t === 'D') { pb.rect(x + o, y, w, 12, FC[i]); pb.ell(x + 8, y + 11, w / 2, w / 2, FC[i]); }
      };
      band(14, 0); band(11, 1); band(7, 2); band(3, 3);
      if (t === 'c') { pb.ell(x + 8, y + 8, 9, 9, FC[0]); pb.ell(x + 8, y + 8, 7, 7, FC[1]); pb.ell(x + 8, y + 8, 5, 5, FC[2]); pb.ell(x + 8, y + 8, 3, 3, FC[3]); }
      for (let i = 0; i < 3; i++) pb.px(x + 2 + Math.floor(r() * 12), y + 2 + Math.floor(r() * 12), '#fff6dc');
    }
    // splinters of the crates the blast broke
    for (const [c, rr] of DEBRIS) for (let i = 0; i < 6; i++) {
      const x = cx(c) + 1 + Math.floor(r() * 14), y = cy(rr) + 6 + Math.floor(r() * 9);
      pb.rect(x, y, 2 + Math.floor(r() * 2), 1, i % 2 ? '#a8642c' : '#6a3a1a');
    }

    // ---------- sprites ----------
    const bulb = (col) => spr(12, 15, s => {
      s.ell(6, 9, 5, 5, '#a9c6d8'); s.ell(6, 9, 4, 4, '#cfe6f2'); s.ell(6, 10, 2.6, 2.6, col); s.px(5, 9, '#fff6dc'); s.px(6, 10, '#fff6dc');
      s.px(3, 7, '#ffffff'); s.px(4, 6, '#ffffff');
      s.rect(4, 2, 4, 3, '#c87a3a'); s.rect(4, 3, 4, 1, '#8a4a22'); s.rect(5, 1, 2, 1, '#8a4a22');
    });
    const spark = (x, y) => { pb.px(x, y, '#fff6dc'); pb.px(x - 1, y, '#ffd23a'); pb.px(x + 1, y, '#ffd23a'); pb.px(x, y - 1, '#ffd23a'); pb.px(x, y + 1, '#ff7a1a'); pb.px(x - 2, y - 2, '#ffd23a'); pb.px(x + 2, y - 2, '#ff7a1a'); };
    const shadow = (x, y, w) => pb.ell(x, y, w, 2, '#4f6040');

    // ---------- blocks and crates (3/4 view: lit top face, darker front face) ----------
    const pillar = (c, rr) => {
      const x = cx(c), y = cy(rr);
      pb.rect(x, y - 4, TS, 12, '#9aa6b8'); pb.rect(x, y - 4, TS, 1, '#c8d2de'); pb.rect(x, y - 4, 1, 12, '#b4bfcc');
      pb.rect(x + 2, y - 2, 5, 3, '#aab6c6'); pb.rect(x + 9, y + 2, 4, 3, '#8a96a8');
      pb.rect(x, y + 8, TS, 8, '#5a6478'); pb.rect(x, y + 8, TS, 1, '#46506a'); pb.rect(x + 7, y + 9, 1, 7, '#46506a');
      pb.px(x + 3, y + 12, '#6a7488'); pb.px(x + 12, y + 11, '#6a7488');
    };
    const box = (c, rr) => {
      const x = cx(c), y = cy(rr);
      pb.rect(x + 1, y - 3, 14, 10, '#d08a42'); pb.rect(x + 1, y - 3, 14, 1, '#f0b46a');
      for (const yy of [y, y + 3]) pb.rect(x + 1, yy, 14, 1, '#a8642c');
      pb.rect(x + 1, y + 7, 14, 8, '#9a5626');
      pb.line(x + 2, y + 8, x + 13, y + 14, '#7a3e1a'); pb.line(x + 13, y + 8, x + 2, y + 14, '#7a3e1a');
      pb.rect(x + 1, y + 7, 14, 1, '#6a3a1a'); pb.rect(x + 1, y + 14, 14, 1, '#6a3a1a');
      pb.rect(x, y - 3, 1, 18, INK); pb.rect(x + 15, y - 3, 1, 18, INK); pb.rect(x, y - 4, 16, 1, INK); pb.rect(x, y + 15, 16, 1, INK);
    };

    // ---------- the cast ----------
    const FUR = { fox: '#e8823a', frog: '#6cc04a', mole: '#8a6a5a', cat: '#f2e6d8' };
    function critter(kind, o = {}) {
      const p = PC[kind], fur = FUR[kind];
      return spr(18, 22, s => {
        const lean = o.run ? 1 : 0;
        // legs and boots
        if (o.run) { s.rect(3, 17, 4, 2, '#3a2a22'); s.rect(11, 16, 4, 2, '#3a2a22'); s.rect(5, 15, 3, 2, p.d); s.rect(10, 15, 3, 2, p.d); }
        else if (o.kick) { s.rect(4, 18, 4, 2, '#3a2a22'); s.rect(12, 15, 5, 2, '#3a2a22'); s.rect(5, 16, 3, 2, p.d); s.rect(11, 15, 2, 2, p.d); }
        else { s.rect(4, 18, 4, 2, '#3a2a22'); s.rect(10, 18, 4, 2, '#3a2a22'); s.rect(5, 16, 3, 2, p.d); s.rect(10, 16, 3, 2, p.d); }
        // overalls in the player colour, shaded on the right
        s.rect(4 + lean, 11, 10, 6, p.c); s.rect(12 + lean, 11, 2, 6, p.d); s.rect(6 + lean, 12, 3, 2, mix(p.c, '#fff6dc', 0.4));
        // arms
        if (o.drop) { s.rect(14, 12, 3, 2, fur); s.rect(1, 12, 3, 2, fur); }
        else if (o.run) { s.rect(14 + lean, 10, 3, 2, fur); s.rect(1, 13, 3, 2, fur); }
        else if (o.daze) { s.rect(1, 9, 3, 2, fur); s.rect(14, 9, 3, 2, fur); }
        else { s.rect(2, 12, 2, 3, fur); s.rect(14, 12, 2, 3, fur); }
        const hx = 9 + lean;
        if (kind === 'fox') {
          s.poly([[3, 3], [5, 0], [7, 4]], fur); s.poly([[11, 4], [13, 0], [15, 3]], fur);
          s.ell(hx, 7, 5.5, 4.5, fur); s.ell(hx, 9, 3, 2, '#fff0dc'); s.px(hx, 8, INK);
          s.px(hx - 2, 6, INK); s.px(hx + 2, 6, INK);
          s.rect(hx - 5, 1, 10, 3, p.c); s.rect(hx - 6, 4, 12, 1, p.d); s.rect(hx - 1, 1, 2, 1, '#ffd23a');
        } else if (kind === 'frog') {
          s.ell(hx, 8, 6.5, 4, fur); s.ell(hx, 10, 4, 1.5, '#a8e08a');
          s.disc(hx - 3, 4, 2.6, fur); s.disc(hx + 3, 4, 2.6, fur);
          s.rect(hx - 7, 4, 14, 1, '#5a3a22');
          s.disc(hx - 3, 4, 2, '#3a3a46'); s.disc(hx + 3, 4, 2, '#3a3a46'); s.px(hx - 3, 4, '#bfe8ff'); s.px(hx + 3, 4, '#bfe8ff'); s.px(hx - 4, 3, '#ffffff'); s.px(hx + 2, 3, '#ffffff');
          s.line(hx - 3, 9, hx + 3, 9, '#2e6a24');
          s.rect(12, 13, 2, 3, '#c0c8d0');
        } else if (kind === 'mole') {
          s.ell(hx, 8, 6.5, 6, fur); s.ell(hx, 10, 4, 3, '#a88a78');
          s.poly([[hx - 2, 10], [hx + 2, 10], [hx, 15]], '#c0c8d0'); s.px(hx - 1, 11, '#7a8490'); s.px(hx, 13, '#7a8490');
          s.rect(hx - 6, 3, 12, 2, p.c);
          if (o.daze) { for (const ex of [hx - 3, hx + 2]) { s.px(ex, 7, INK); s.px(ex + 1, 8, INK); s.px(ex + 1, 7, INK); s.px(ex, 8, INK); } s.rect(hx - 1, 4, 1, 1, '#3a3a32'); s.px(hx + 4, 6, '#3a3a32'); }
          else { s.px(hx - 3, 7, INK); s.px(hx + 3, 7, INK); }
        } else {
          s.poly([[3, 4], [4, 0], [7, 3]], fur); s.poly([[11, 3], [14, 0], [15, 4]], fur); s.px(4, 2, '#f0a0b0'); s.px(13, 2, '#f0a0b0');
          s.ell(hx, 7, 5.5, 4.5, fur); s.rect(hx - 5, 3, 3, 1, '#c89a6a'); s.rect(hx + 2, 3, 3, 1, '#c89a6a');
          s.px(hx - 2, 6, INK); s.px(hx + 2, 6, INK); s.px(hx, 8, '#e07a8a');
          s.rect(hx - 5, 10, 11, 2, p.c); s.rect(hx + 4, 12, 2, 3, p.c); s.rect(hx + 6, 13, 2, 2, p.d);
          s.line(4, 11, 13, 16, '#6a4a2a');
        }
      });
    }

    // ---------- the enemies (ours): drip slime and cog beetle ----------
    const slime = spr(14, 12, s => {
      s.ell(7, 7, 6.5, 4.5, '#2aa89a'); s.rect(1, 7, 13, 4, '#2aa89a'); s.rect(1, 10, 13, 1, '#1a7a70');
      s.px(3, 11, '#1a7a70'); s.px(9, 11, '#1a7a70'); s.ell(4, 5, 1.5, 1, '#7ae8d8');
      s.rect(4, 6, 2, 3, '#ffffff'); s.rect(8, 6, 2, 3, '#ffffff'); s.px(5, 7, INK); s.px(9, 7, INK);
    });
    const beetle = spr(16, 14, s => {
      for (let a = 0; a < 8; a++) { const t = a * Math.PI / 4; s.rect(Math.round(8 + Math.cos(t) * 6) - 1, Math.round(7 + Math.sin(t) * 5) - 1, 2, 2, '#6a7488'); }
      s.ell(8, 7, 5.5, 4.5, '#9aa6b8'); s.ell(8, 7, 3, 2.5, '#6a7488'); s.ell(7, 6, 1.5, 1, '#c8d2de');
      s.rect(5, 12, 1, 2, INK); s.rect(10, 12, 1, 2, INK); s.rect(6, 4, 4, 2, '#ff3a3a'); s.px(7, 4, '#ffd0d0');
    });

    // power-up tiles (each a framed icon)
    function powerTile(t) {
      return spr(12, 12, s => {
        const bg = { bomb: '#3a5adf', fire: '#d8401e', speed: '#1fae5a', kick: '#8a3ad8' }[t];
        s.rect(0, 0, 12, 12, bg); s.rect(0, 0, 12, 1, mix(bg, '#ffffff', 0.5)); s.rect(0, 11, 12, 1, mix(bg, '#000000', 0.4));
        if (t === 'bomb') { s.ell(6, 7, 3.5, 3.5, '#cfe6f2'); s.ell(6, 7, 1.6, 1.6, '#ffd23a'); s.rect(5, 2, 2, 2, '#c87a3a'); s.px(9, 3, '#ffffff'); s.px(9, 4, '#ffffff'); s.px(8, 4, '#ffffff'); s.px(10, 4, '#ffffff'); s.px(9, 5, '#ffffff'); }
        if (t === 'fire') { s.poly([[3, 10], [6, 1], [9, 10]], '#ffd23a'); s.poly([[4.5, 10], [6, 5], [7.5, 10]], '#fff6dc'); }
        if (t === 'speed') { s.rect(3, 6, 6, 3, '#fff6dc'); s.rect(7, 4, 3, 3, '#fff6dc'); s.rect(1, 5, 2, 1, '#b8f0c8'); s.rect(1, 8, 2, 1, '#b8f0c8'); }
        if (t === 'kick') { s.rect(3, 3, 3, 5, '#fff6dc'); s.rect(3, 7, 6, 2, '#fff6dc'); s.rect(9, 6, 2, 1, '#e8c8ff'); s.rect(9, 9, 2, 1, '#e8c8ff'); }
      });
    }

    // ---------- what stands on each row (drawn row by row so lower rows overlap upper ones) ----------
    const ents = [];
    const at = (c, rr, fn) => ents.push({ rr, fn: () => fn(cx(c), cy(rr)) });
    const star = (x, y, col) => { pb.rect(x - 1, y, 3, 1, col); pb.px(x, y - 1, col); pb.px(x, y + 1, col); pb.px(x - 1, y + 1, col); pb.px(x + 1, y + 1, col); };
    const marker = (x, y, col) => { pb.rect(x - 3, y - 2, 7, 5, INK); star(x, y, col); pb.px(x, y + 3, INK); };
    // 1. Rusk (fox) has just dropped a spark-bulb and turns away
    at(13, 2, (x, y) => { pb.dith(x + 2, y + 10, 12, 5, '#738660', '#ffd23a', 0.35); pb.draw(bulb(PC.fox.c), x + 2, y); spark(x + 8, y - 1); });
    at(14, 2, (x, y) => { shadow(x + 8, y + 14, 6); pb.draw(critter('fox', { drop: true }), x - 1, y - 8); marker(x + 8, y - 13, PC.fox.c); });
    // 2. Pebble (frog) runs from the blast, sweat drops and speed lines
    at(12, 5, (x, y) => {
      shadow(x + 9, y + 14, 6); for (const [dy, w] of [[-2, 6], [2, 9], [6, 5]]) pb.rect(x - 4 - w, y + dy, w, 1, '#c8d8b0');
      pb.draw(critter('frog', { run: true }), x, y - 8); pb.px(x + 2, y - 7, '#bfe8ff'); pb.px(x + 1, y - 6, '#bfe8ff'); marker(x + 9, y - 13, PC.frog.c);
    });
    // 3. Mimi (cat) kicks a bomb: it slides right along the row, with a trail
    at(14, 8, (x, y) => { shadow(x + 8, y + 14, 6); pb.draw(critter('cat', { kick: true }), x - 2, y - 8); marker(x + 7, y - 13, PC.cat.c); });
    at(16, 8, (x, y) => { for (let i = 0; i < 4; i++) pb.rect(x - 14 + i * 3, y + 6 + (i % 2) * 3, 8 - i, 1, i % 2 ? '#c8d8b0' : '#fff6dc'); shadow(x + 8, y + 14, 5); pb.draw(bulb(PC.cat.c), x + 2, y); spark(x + 8, y - 1); pb.rect(x + 16, y + 7, 3, 1, '#fff6dc'); });
    // 4. Dugg (mole) is just caught: dazed, a ring of little stars, smoke, no harm shown
    at(6, 4, (x, y) => {
      pb.draw(critter('mole', { daze: true }), x - 1, y - 9);
      for (let i = 0; i < 5; i++) { const t = i / 5 * Math.PI * 2; star(Math.round(x + 8 + Math.cos(t) * 8), Math.round(y - 11 + Math.sin(t) * 2.5), i % 2 ? '#fff6dc' : '#ffd23a'); }
      pb.ell(x + 2, y - 5, 2, 1.5, '#c8c0c8'); pb.ell(x + 15, y - 2, 2, 1.5, '#a8a0a8');
    });
    // a ticking bulb of Pebble's in the blast centre is gone; one of Dugg's sits waiting far left
    at(2, 2, (x, y) => { shadow(x + 8, y + 14, 5); pb.draw(bulb(PC.mole.c), x + 2, y); spark(x + 8, y - 1); });
    // power-ups popping out of broken crates (with a little burst), and one lying on the floor
    for (const p of POPS) at(p.c, p.r, (x, y) => {
      const lift = p.lying ? 0 : 6;
      if (!p.lying) { for (const [dx, dy] of [[-2, -3], [14, -3], [-2, 10], [14, 10], [6, -6]]) pb.px(x + 2 + dx, y + dy - lift + 4, '#fff6dc'); shadow(x + 8, y + 14, 4); }
      pb.draw(powerTile(p.t), x + 1, y + 1 - lift);
    });
    // enemies of the stage
    for (const [[c, rr], e] of ENEMIES.map((p, i) => [p, i % 2 ? beetle : slime])) at(c, rr, (x, y) => { shadow(x + 8, y + 14, 6); pb.draw(e, x, y + 2); });
    // the exit hatch, uncovered, glowing
    at(19, 10, (x, y) => {
      pb.rect(x + 1, y + 1, 14, 14, '#2e3446'); pb.rect(x + 2, y + 2, 12, 12, '#3a5a8a'); pb.dith(x + 3, y + 3, 10, 10, '#3a5a8a', '#7ac8ff', 0.5);
      pb.rect(x + 7, y + 2, 2, 12, '#2e3446'); pb.rect(x + 2, y + 7, 12, 2, '#2e3446'); pb.ring(x + 8, y + 8, 7, '#ffd36a');
      for (const [dx, dy] of [[0, -4], [-3, -2], [3, -3], [16, 2], [-2, 8]]) pb.px(x + 8 + dx, y + dy, '#bfe8ff');
    });
    at(17, 10, (x, y) => { pb.rect(x + 2, y + 3, 19, 9, INK); ptext(pb, 'EXIT', x + 3, y + 5, '#ffd36a'); pb.poly([[x + 25, y + 4], [x + 29, y + 7.5], [x + 25, y + 11]], '#ffd36a'); });

    for (let rr = 0; rr < ROWS; rr++) {
      for (let c = 0; c < COLS; c++) { if (solid(c, rr)) pillar(c, rr); else if (crate.has(key(c, rr))) box(c, rr); }
      for (const e of ents) if (e.rr === rr) e.fn();
    }

    // ---------- HUD ----------
    pb.rect(0, 0, 384, 20, '#241c34'); pb.rect(0, 19, 384, 1, INK); pb.rect(0, 18, 384, 1, '#3a3050');
    const faces = { fox: FUR.fox, frog: FUR.frog, mole: FUR.mole, cat: FUR.cat };
    const kinds = ['fox', 'frog', 'mole', 'cat'], scores = ['2400', '1850', '900', '3100'], lives = [3, 2, 1, 3];
    const slots = [4, 70, 248, 314];
    kinds.forEach((k, i) => {
      const x = slots[i], p = PC[k];
      pb.rect(x, 2, 16, 15, p.d); pb.rect(x + 1, 3, 14, 13, p.c); pb.ell(x + 8, 10, 5, 4.5, faces[k]);
      pb.px(x + 6, 9, INK); pb.px(x + 10, 9, INK); if (k === 'frog') { pb.disc(x + 5, 6, 2, faces[k]); pb.disc(x + 11, 6, 2, faces[k]); pb.px(x + 5, 6, INK); pb.px(x + 11, 6, INK); }
      if (k === 'fox' || k === 'cat') { pb.poly([[x + 3, 8], [x + 4, 3], [x + 7, 6]], faces[k]); pb.poly([[x + 9, 6], [x + 12, 3], [x + 13, 8]], faces[k]); }
      if (k === 'mole') pb.rect(x + 7, 11, 2, 3, '#c0c8d0');
      ptext(pb, p.name, x + 19, 3, p.c);
      ptext(pb, scores[i], x + 19, 11, '#fff6dc');
      for (let h = 0; h < 3; h++) { const hx = x + 40 + h * 6; pb.rect(hx, 12, 4, 3, h < lives[i] ? '#ff5a6a' : '#4a3e5a'); pb.rect(hx + 1, 11, 1, 1, h < lives[i] ? '#ff5a6a' : '#4a3e5a'); pb.rect(hx + 3, 11, 1, 1, h < lives[i] ? '#ff5a6a' : '#4a3e5a'); }
    });
    // centre: stage, timer, enemies left (stage mode has no sudden death: that is battle mode)
    pb.rect(140, 1, 104, 17, '#1a1424'); pb.rect(141, 2, 102, 15, '#30264a');
    ptext(pb, 'STAGE 2-3', 145, 4, '#bfe8ff');
    ptext(pb, '1:58', 206, 3, '#ffd23a', 2, INK);
    ptext(pb, 'FOES 4', 145, 11, '#ff8a70');
    // stage-mode goal strip under the HUD
    pb.rect(118, 21, 148, 7, '#14243a'); pb.rect(118, 21, 148, 1, '#7ac8ff');
    ptext(pb, 'EXIT OPENS AT 0 FOES', 152, 22, '#bfe8ff');
    pb.rect(122, 22, 6, 5, '#ffd36a'); pb.rect(124, 23, 2, 4, '#3a5a8a');
    // stage-mode check: nothing stands on a crate
    for (const [c, rr] of [[2, 2], ...ENEMIES]) if (crate.has(key(c, rr))) throw new Error(`something stands on a crate at ${c},${rr}`);

    pb.present(ctx);
    this.info = `colours: ${pb.countColours()}`;
  },
};
