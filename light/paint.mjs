// The tools paint_place and paint_figure: words become painted layers of a place, or a painted figure, ready for Godot, with a picture to look at.
// The painting is done by tools/pictures/place.py and pnt_make.py. Here their text is written from the words, and the result is put into the game.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { run } from '../tools/godot/lib/run.mjs';
import { Refusal } from '../tools/godot/lib/words.mjs';

const PYTHON = process.env.PYTHON || (process.platform === 'win32' ? 'python' : 'python3');
const FILLER = new Set('a an the of in on at to for with and or some very my your painted paint place game scene world background looks like who has wears wearing is are by near deep dense big small old little hour light time'.split(' '));

const plain = (words) => words.toLowerCase().replace(/['’]/g, '').replace(/[^a-z0-9#]+/g, ' ').trim().split(' ').filter(Boolean);
export const nameOf = (words, otherwise) => (plain(words).filter((w) => !FILLER.has(w) && /^[a-z]/.test(w)).slice(0, 2).join('_') || otherwise);
const seedOf = (words) => 1 + [...words].reduce((n, c) => (n * 31 + c.charCodeAt(0)) % 9973, 7);

/** The first entry whose word stands in the words; all words of the table count as understood. */
function pick(words, table, used) {
  const found = words.filter((w) => Object.hasOwn(table, w));
  for (const w of found) used.add(w);
  return found.length ? table[found[0]] : undefined;
}

const SCENES = { forest: 'forest', wood: 'forest', woods: 'forest', trees: 'forest', jungle: 'forest', grove: 'forest', meadow: 'meadow', field: 'meadow', marsh: 'meadow', swamp: 'meadow', river: 'meadow', lake: 'meadow', pond: 'meadow',
  village: 'village', town: 'village', harbour: 'village', harbor: 'village', ferry: 'village', houses: 'village', ruins: 'tower', ruin: 'tower', ruined: 'tower', tower: 'tower', castle: 'tower', temple: 'tower' };
const HOURS = { night: 'night', midnight: 'night', moonlit: 'night', dawn: 'dawn', sunrise: 'dawn', morning: 'morning', noon: 'noon', day: 'day', afternoon: 'afternoon', evening: 'evening', golden: 'golden', sunset: 'dusk', dusk: 'dusk', twilight: 'dusk' };
const WEATHERS = { rain: 'rain', rainy: 'rain', storm: 'storm', stormy: 'storm', snow: 'snow', snowy: 'snow', winter: 'snow', fog: 'fog', foggy: 'fog', mist: 'fog', misty: 'fog', fireflies: 'fireflies', firefly: 'fireflies', autumn: 'leaves', fall: 'leaves', leaves: 'leaves', pollen: 'pollen', haze: 'haze', hazy: 'haze', clear: 'clear' };
const LEAVES = { autumn: 'gold', fall: 'gold', red: 'red', dark: 'dark', spooky: 'dark', haunted: 'dark', magic: 'blue', magical: 'blue', enchanted: 'blue', blue: 'blue', willow: 'willow' };

/** The text of a place from words, out of one of the ready texts, and what of the words was not understood. */
export function placeText(words, presets) {
  const list = plain(words), used = new Set();
  const scene = pick(list, SCENES, used) ?? 'forest';
  const hour = pick(list, HOURS, used), weather = pick(list, WEATHERS, used), leaf = pick(list, LEAVES, used);
  let { place, level } = presets(scene);
  const set = (key, value) => { const line = new RegExp(`^${key}:.*$`, 'm'); place = line.test(place) ? place.replace(line, `${key}: ${value}`) : `${key}: ${value}\n${place}`; };
  set('name', nameOf(words, scene).replaceAll('_', ' '));
  set('seed', seedOf(words));
  if (hour) set('hour', hour);
  if (weather) set('weather', weather);
  if (weather === 'fog') set('veil', 1.8);
  if (leaf) place = place.replace(/\bleaf=(?!\d)\w+/g, `leaf=${leaf}`);
  const lost = list.filter((w) => !used.has(w) && !FILLER.has(w));
  return { place, level, scene, lost };
}

const COLOURS = { red: '#a83428', crimson: '#8e1f2f', orange: '#d8782c', yellow: '#e0b83c', gold: '#d9a43a', golden: '#d9a43a', green: '#4f7a3a', teal: '#2c7c80', blue: '#3b5fa0', navy: '#2b3a67', purple: '#6a3f8f', violet: '#6a3f8f', pink: '#d46a8c',
  brown: '#6e4326', black: '#24202a', white: '#e8e2d4', grey: '#8a8a92', gray: '#8a8a92', silver: '#b9bcc4', cream: '#e6d9ba', tan: '#c9a06a', blond: '#d9b56a', blonde: '#d9b56a', ginger: '#b5562b' };
const WEAR = { coat: 'coat', jacket: 'coat', cloak: 'cape', cape: 'cape', shirt: 'shirt', tunic: 'shirt', trousers: 'trousers', pants: 'trousers', boots: 'boots', shoes: 'boots', hat: 'hat', cap: 'hat', hood: 'hat', scarf: 'scarf', skirt: 'skirt', dress: 'skirt',
  belt: 'belt', sash: 'sash', bag: 'bag', backpack: 'bag', gloves: 'gloves', mask: 'mask', hair: 'hair', beard: 'beard', eyes: 'eyes', skin: 'skin' };
const HAIR = ['braid', 'bun', 'short', 'long', 'bald', 'topknot', 'curls'];
const BUILDS = { slim: 'slim', thin: 'thin', strong: 'strong', big: 'stout', lean: 'lean', stout: 'stout', fat: 'stout', heavy: 'heavy', soft: 'soft', small: 'slim' };
const WHO = { woman: 'woman', girl: 'woman', lady: 'woman', queen: 'woman', witch: 'woman', man: 'man', boy: 'man', king: 'man', knight: 'man', ranger: 'man', wizard: 'man', hunter: 'man', frog: 'frog', toad: 'frog', moth: 'moth' };
const WEAPONS = { oar: 'oar', spear: 'spear', staff: 'spear', maul: 'maul', hammer: 'maul', pencil: 'pencil' };
const AGES = { child: 11, kid: 11, boy: 14, girl: 14, young: 20, old: 68, elderly: 74, grandma: 72, grandpa: 72 };

/** The text of a figure from words: "a young woman ranger with a green coat and a red braid". */
export function figureText(words) {
  const list = plain(words), used = new Set(), parts = {};
  let pending = [], hairStyle;
  for (const w of list) {
    if (Object.hasOwn(COLOURS, w) || /^#[0-9a-f]{6}$/.test(w)) { pending.push(COLOURS[w] ?? w); used.add(w); continue; }
    if (HAIR.includes(w)) { hairStyle = w; used.add(w); if (w === 'braid' || w === 'bun' || w === 'curls') { if (pending.length) parts.hair = pending.pop(); pending = []; } continue; }
    const part = WEAR[w];
    if (part) {
      used.add(w);
      const colour = pending.pop();
      if (part === 'hat') parts.hat = [w === 'hood' ? 'hood' : w === 'cap' ? 'cap' : 'reed', colour ?? '#5e4a2a'];
      else parts[part] = colour ?? parts[part] ?? '';
      pending = [];
    }
  }
  const who = pick(list, WHO, used) ?? 'woman', build = pick(list, BUILDS, used), weapon = pick(list, WEAPONS, used);
  const age = list.map((w) => (/^\d{1,2}$/.test(w) ? (used.add(w), Number(w)) : undefined)).find((n) => n >= 10) ?? pick(list, AGES, used);
  const frog = who === 'frog' || who === 'moth';
  const col = (key, usual) => parts[key] || usual;
  const lines = [`name: ${who}`, `body: ${who}${!frog && build ? `, ${build}` : ''}`, ...(age ? [`age: ${age}`] : [])];
  if (frog) lines.push(`skin: ${col('skin', '#5a9a46')}`, `eyes: ${col('eyes', '#d9a43a')}`, ...(parts.scarf !== undefined ? [`scarf: ${col('scarf', '#a83428')}`] : []));
  else {
    lines.push(`skin: ${col('skin', '#c48a62')}`, `eyes: ${col('eyes', '#3f5f7d')}`, `hair: ${hairStyle ?? (who === 'woman' ? 'braid' : 'short')}, ${col('hair', '#4a2a22')}`,
      `shirt: ${col('shirt', '#e6d9ba')}`, `trousers: ${col('trousers', '#3e4766')}`, `boots: ${col('boots', '#5e3a26')}`);
    for (const key of ['coat', 'cape', 'skirt', 'belt', 'sash', 'scarf', 'bag', 'gloves', 'mask', 'beard']) {
      if (parts[key] === undefined) continue;
      lines.push(`${key}: ${col(key, { coat: '#7a4a34', cape: '#4f7a3a', skirt: '#6a3f8f', belt: '#5e3a26', sash: '#2c7c80', scarf: '#a83428', bag: '#6e4326', gloves: '#5e3a26', mask: '#cbb98e', beard: '#8a8078' }[key])}`);
    }
    if (parts.hat) lines.push(`hat: ${parts.hat.join(', ')}`);
  }
  if (weapon) lines.push(`weapon: ${frog ? 'pencil' : weapon === 'pencil' ? 'spear' : weapon}, #b88650`);
  lines.push(`seed: ${seedOf(words) % 97 + 1}`);
  return { text: `${lines.join('\n')}\n`, lost: list.filter((w) => !used.has(w) && !FILLER.has(w)) };
}

/** Python with the three libraries the painting needs, or a sentence that says how to get them. */
export async function python(ctx, home, script, words, limit = 60_000) {
  const ask = await run(PYTHON, ['-c', 'import numpy, scipy, PIL'], { limit: 60_000, signal: ctx.signal });
  if (ask.code !== 0) throw new Refusal(`Painting needs Python 3.9 or newer with Pillow, numpy and scipy:  ${PYTHON} -m pip install pillow numpy scipy`);
  const got = await run(PYTHON, ['-B', join(home, 'tools', 'pictures', script), ...words], { limit, signal: ctx.signal, onText: (t) => { const line = t.trim().split('\n').pop(); if (line) ctx.progress?.(line.slice(0, 120)); } });
  if (got.code !== 0 || got.late) throw new Refusal(`${got.late ? 'It took too long.' : 'The painting failed.'}\n${got.text.trim().split('\n').slice(-8).join('\n')}`);
  return got.text;
}

/** The ready texts of a scene: our own forest, and the painted places that kit world brings. */
export function presets(home) {
  return (scene) => {
    const from = scene === 'forest' ? join(home, 'light', 'places', 'forest') : join(home, 'proof', 'arcade', 'kit', 'world', 'places', scene);
    return { place: readFileSync(join(from, 'place.txt'), 'utf8'), level: readFileSync(join(from, 'level.txt'), 'utf8') };
  };
}

/** The walk scene, once: a game's own is never written over. */
export function walkScene(home, project, place) {
  const folder = existsSync(join(project, 'game')) ? 'game' : '.';
  const script = join(project, folder, 'painted_walk.gd'), scene = join(project, folder, 'painted_walk.tscn');
  const res = `res://${folder === '.' ? '' : 'game/'}painted_walk`;
  if (!existsSync(script)) {
    mkdirSync(join(project, folder), { recursive: true });
    writeFileSync(script, readFileSync(join(home, 'light', 'walk.gd'), 'utf8').replace('{{PLACE}}', place));
    writeFileSync(scene, `[gd_scene load_steps=2 format=3]\n\n[ext_resource type="Script" path="${res}.gd" id="1"]\n\n[node name="PaintedWalk" type="Node"]\nscript = ExtResource("1")\n`);
  }
  return `${res}.tscn`;
}
