// The story in `help tool=game` is played again in a new game, word by word as a person types it, and must say the same.
import assert from 'node:assert/strict';
import { cpSync, existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { STUDIO, cli, folder, inStudio, running } from './helper.mjs';
import { KITS, copyIn, kitsOf, withNeeds } from '../lib/kits.mjs';
import { STORY, told } from '../lib/played.mjs';

const root = folder();
const game = (words) => cli(['--project', root, 'game', ...words]);

test('the example of the help is true: the new game is won by the tool alone', { skip: !inStudio && 'needs the starter of the studio' }, () => {
  const from = join(STUDIO, 'starters', 'side-action');                 // as `studio new` does it, without its long check
  cpSync(from, root, { recursive: true });
  for (const kit of withNeeds(kitsOf(STUDIO), JSON.parse(readFileSync(join(from, 'starter.json'), 'utf8')).kits)) copyIn(join(STUDIO, KITS, kit), join(root, 'kit', kit));
  const file = join(root, 'project.godot');
  writeFileSync(file, readFileSync(file, 'utf8').replaceAll('{{name}}', 'Moss'));
  try {
    for (const [words, seen] of STORY) {
      const { text, code } = game(words);
      assert.ok(text.includes(seen), `game ${words.join(' ')}\n${text}`);
      assert.equal(code, 0, text);
    }
  } finally { game(['stop']); }
  assert.ok(existsSync(join(root, 'tests/played/won.json')));
  assert.equal(running(root).length, 0);
  assert.ok(cli(['help', 'game']).text.includes(told()));
});
