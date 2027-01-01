"""A painted body (tools/painted): bones, moves, a skin with the face on it, and nothing torn off."""
import json, os, struct, sys, tempfile, unittest
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'painted'))
import bones, frog, glb


class Painted(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.dir = tempfile.TemporaryDirectory(); cls.skin = os.path.join(cls.dir.name, 'frog.png'); path = os.path.join(cls.dir.name, 'frog.glb')
        cls.body = frog.build(); frog.painted(cls.body, cls.skin); cls.moves = frog.moves(cls.body); glb.save(path, cls.body, cls.skin, cls.moves)
        with open(path, 'rb') as f: data = f.read()
        size = struct.unpack('<I', data[12:16])[0]; cls.data = data; cls.doc = json.loads(data[20:20 + size])

    @classmethod
    def tearDownClass(cls): cls.dir.cleanup()

    def part(self, name, how='RGB'):
        im = np.asarray(Image.open(self.skin).convert(how)).astype(int); high, wide = im.shape[:2]; x, y, w, h = self.body.cells[name]
        return im[int(y * high):int((y + h) * high), int(x * wide):int((x + w) * wide)]

    def test_file(self):
        self.assertEqual(struct.unpack('<I', self.data[8:12])[0], len(self.data))
        self.assertEqual({a['name'] for a in self.doc['animations']}, {'idle', 'walk', 'run', 'strike', 'jump', 'dash', 'hurt', 'win'})
        self.assertEqual(len(self.doc['skins'][0]['joints']), 20); self.assertLess(len(self.data), 2_000_000)

    def test_face_is_on_the_skin(self):
        for side in ('eye_l', 'eye_r'):
            part = self.part(side)
            self.assertTrue((part.sum(2) > 660).any(), side + ' has white'); self.assertTrue((part.sum(2) < 150).any(), side + ' has a pupil')

    def test_strokes_are_seen(self):
        self.assertGreater(self.part('belly', 'L').std(), 5)

    def toe(self, pose, s):
        at, how = bones.world(self.body, pose); return at['foot_' + s] + how['foot_' + s] @ bones.BALL

    def test_a_foot_is_where_the_pose_says(self):
        for name, (_, poses) in self.moves.items():
            for p in poses:
                for s in 'lr':
                    z, high, _heel = p['toe_' + s]; off = self.toe(p, s) - (self.body.at['foot_' + s] + bones.BALL + (0, high, z)); self.assertLess(np.abs(off).max(), .004, name)

    def test_the_standing_foot_does_not_slide(self):
        first, *more = [self.toe(p, 'r') for p in self.moves['strike'][1]]
        for q in more: self.assertLess(np.abs(q - first).max(), .004)
        way = [self.toe(p, 'l') for p in self.moves['walk'][1]][:13]; steps = np.diff([q[2] for q in way])      # under him it goes back as evenly as the ground
        self.assertLess(np.ptp(steps), .004); self.assertLess(np.ptp([q[1] for q in way]), .004)

    def test_knees_bend_ahead(self):
        for name, (_, poses) in self.moves.items():
            for p in poses:
                at, how = bones.world(self.body, p)
                for s in 'lr':
                    knee = how['hips'].T @ (at['shin_' + s] - (at['leg_' + s] + at['foot_' + s]) / 2); self.assertGreater(knee[2], 0, name)

    def test_the_scarf_comes_later_and_a_loop_closes(self):
        end = lambda p: (lambda w: w[0]['tail4'] + w[1]['tail4'] @ (np.array(frog.TAIL) - self.body.at['tail4']))(bones.world(self.body, p)); chest = lambda p: bones.world(self.body, p)[1]['chest'][:, 2]
        # after the blow he holds still for a moment, and the scarf is not yet at rest
        a, b = self.moves['strike'][1][11:13]; self.assertLess(np.linalg.norm(chest(b) - chest(a)), .01); self.assertGreater(np.linalg.norm(end(b) - end(a)), .05)
        for name in ('idle', 'walk', 'run'):
            a, b = self.moves[name][1][0], self.moves[name][1][-1]; self.assertLess(np.linalg.norm(end(a) - end(b)), .02, name)


if __name__ == '__main__':
    unittest.main()
