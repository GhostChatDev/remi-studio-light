// usage: node render.js g 01 02 ...   or  node render.js s 01 ...
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const NAMES = {
  g: {'01':'01-precision-platformer','02':'02-metroidvania','03':'03-action-roguelite','04':'04-run-and-gun','05':'05-beat-em-up','06':'06-shmup','07':'07-endless-runner','08':'08-kart-racing','09':'09-puzzle-platformer','10':'10-horror-platformer','11':'11-top-down-adventure','12':'12-tower-defense','13':'13-farming-life-sim','14':'14-deckbuilder','15':'15-fighting-game','16':'16-physics-puzzle','17':'17-survivors-like','18':'18-twin-stick-shooter','19':'19-stealth','20':'20-tactics-rpg','21':'21-party-rpg','22':'22-rhythm-action','23':'23-tile-matching-puzzle','24':'24-city-builder','25':'25-visual-novel','26':'26-arcade-sports','27':'27-co-op-party','f2':'15-fighting-game-hd','29':'29-creature-collector-rpg','30':'30-studio-management-sim','31':'31-2d-soulslike','32':'32-survival-scavenger','33':'33-arena-bomber-2-5d','33b':'33-arena-bomber-retro-pixel','f3':'15-fighting-game-pixel-classic','f4':'15-fighting-game-mobile-cartoon','04b':'04-run-and-gun-arcade-pixel','11b':'11-top-down-adventure-temple','19b':'19-stealth-isometric-diorama','13b':'13-farming-life-sim-isometric-diorama','24b':'24-city-builder-isometric-diorama'},
  r: {'01':'01-gothic-castle-metroidvania','02':'02-roguevania-action','03':'03-painted-combo-action-rpg','04':'04-side-view-tactics-shooter'},
  c: {'01':'01-fantasy-rpg-cast','02':'02-survival-rpg-cast','03':'03-pixel-character-lineup','04':'04-attack-animation-smears'},
  s: {'01':'01-16-bit-pixel','02':'02-32-bit-pixel','03':'03-low-res-pixel-horror','04':'04-hand-drawn-cartoon-hd','05':'05-90s-cartoon-thick-outlines','06':'06-cut-out-vector-puppet','07':'07-silhouette','08':'08-neon-synthwave','09':'09-painterly-watercolor','10':'10-chibi-cute','11':'11-pre-rendered-3d-sprites','12':'12-ink-brush-and-paper','13':'13-4-colour-handheld-pixel','14':'14-isometric-pixel','15':'15-papercraft','16':'16-flat-geometric','17':'17-comic-halftone','18':'18-rubber-hose-1930s','19':'19-woodblock-print','20':'20-low-poly-flat','21':'21-retro-modern-arcade-hd','22':'22-3d-to-pixel','23':'23-painted-hd-action','24':'24-steampunk-cartoon-hd','25':'25-hi-bit-top-down-pixel','26':'26-cozy-chunky-pixel','27':'27-stylized-3d-top-down','04b':'04-hand-drawn-cartoon-biomes','28':'28-isometric-pixel-diorama'},
};
// These sets are kept as WebP, quality 88: a quarter of the size of a PNG. The character sheets stay PNG.
const WEBP = ['g', 's', 'r'];
const OUT = { g: path.join(__dirname, '..', 'genres'), s: path.join(__dirname, '..', 'styles'), r: path.join(__dirname, '..', 'recipes'), c: path.join(__dirname, '..', 'sheets') };
(async () => {
  const [set, ...ids] = process.argv.slice(2);
  const list = ids.length ? ids : Object.keys(NAMES[set]);
  fs.mkdirSync(OUT[set], { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1920, height: 1080 }, deviceScaleFactor: 1 });
  p.on('pageerror', e => console.log('PAGEERROR', e.message));
  p.on('console', m => { if (m.type() === 'error' || m.type() === 'log') console.log('console:', m.text()); });
  for (const id of list) {
    await p.goto('file://' + path.join(__dirname, 'index.html') + `?g=${id}&set=${set}`);
    await p.waitForFunction('window.DONE === true', null, { timeout: 120000 });
    const err = await p.evaluate('window.ERR'); if (err) { console.log(id, 'ERROR', err); continue; }
    const info = await p.evaluate('window.INFO');
    const file = path.join(OUT[set], NAMES[set][id] + (WEBP.includes(set) ? '.webp' : '.png'));
    if (WEBP.includes(set)) {
      const url = await p.evaluate(() => document.querySelector('canvas').toDataURL('image/webp', 0.88));
      if (!url.startsWith('data:image/webp;base64,')) { console.log(id, 'ERROR this browser saves no WebP'); continue; }
      fs.writeFileSync(file, Buffer.from(url.split(',')[1], 'base64'));
    } else await (await p.$('canvas')).screenshot({ path: file });
    console.log(id, file, (fs.statSync(file).size / 1024).toFixed(0) + ' KB', info || '');
  }
  await b.close();
})();
