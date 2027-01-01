// The words for the hands: what is understood, how long it takes, and what a wrong one is told.
import assert from 'node:assert/strict';
import test from 'node:test';
import { EXAMPLES, lengthOf, moves } from '../lib/moves.mjs';

test('the moves of the hands are read, and a wrong one says how it is written', () => {
  assert.deepEqual(moves(['hold right for 60', 'Tap jump at 20', 'press a']), [{ at: 0, len: 60, do: 'press', what: 'right' }, { at: 20, len: 3, do: 'press', what: 'jump' }, { at: 0, len: 0, do: 'press', what: 'a' }]);
  assert.deepEqual(moves(['mouse to 10 20 for 5', 'mouse by -3 0', 'click 5 6 right at 2']), [{ at: 0, len: 5, do: 'mouse', x: 10, y: 20 }, { at: 0, len: 0, do: 'mouse_by', x: -3, y: 0 }, { at: 2, len: 0, do: 'click', x: 5, y: 6, what: 'mouse_right' }]);
  assert.deepEqual(moves(['drag 1 2 to 3 4 for 9', 'touch 1 2 to 3 4 finger 1 for 9'])[1], { at: 0, len: 9, do: 'touch', x: 1, y: 2, x2: 3, y2: 4, finger: 1 });
  assert.deepEqual(moves(['text Hello for you at 3']), [{ do: 'text', text: 'Hello for you', at: 3, len: 0 }]);
  assert.deepEqual([['click 1 1'], ['tap a at 4'], ['press a'], ['drag 1 1 to 2 2 for 5', 'wheel up 3'], []].map((l) => lengthOf(moves(l))), [2, 8, 1, 7, 1]);
  assert.throws(() => moves(['hld right']), /Did you mean "hold"/);
  assert.throws(() => moves(['click there']), /click 640 360/);
});
