import json
import os
import sys
import tempfile
import unittest

import numpy as np

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import pnt_frog as F          # noqa: E402
import pnt_frog_form as FORM          # noqa: E402
import pnt_make as K          # noqa: E402
from pnt_read import Told          # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
REMI = os.path.join(HERE, "data", "frog_figure.txt")


class Frog(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.told = Told()
        with open(REMI) as f:
            text = f.read()
        cls.f = K.build(text.replace("picture: 1024", "picture: 256"), cls.told)

    def group(self, name, stuff=None):
        return [p for p in self.f.pieces if p.group == name and (stuff is None or p.stuff == stuff)]

    def test_a_ball_becomes_a_closed_skin(self):
        pos, tri = FORM.mould(FORM.Lump().add("a", FORM.egg((0, 0, 0), (1, 1, 1))), (-1.3,) * 3, (1.3,) * 3, 0.2)
        edges = np.sort(np.vstack([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]]), 1)
        _, n = np.unique(edges, axis=0, return_counts=True)
        self.assertTrue((n == 2).all())
        self.assertLess(np.abs(np.linalg.norm(pos, axis=1) - 1).max(), 0.02)
        out = np.cross(pos[tri[:, 1]] - pos[tri[:, 0]], pos[tri[:, 2]] - pos[tri[:, 0]])
        self.assertGreater((out * pos[tri[:, 0]]).sum(1).min(), 0)

    def test_the_words_of_his_file_are_understood(self):
        self.assertEqual(self.told, [])
        self.assertEqual(self.f.kind, "frog")

    def test_every_point_hangs_on_bones(self):
        for p in self.f.pieces:
            w = p.weight
            self.assertTrue(np.isfinite(p.pos).all() and np.isfinite(w).all(), p.stuff)
            self.assertLess(np.abs(w.sum(1) - 1).max(), 0.02, p.stuff)

    def test_he_stands_on_the_floor_and_is_one_high(self):
        low = min(p.pos[:, 1].min() for p in self.f.pieces if p.group not in ("weapon", "tails"))
        high = max(p.pos[:, 1].max() for p in self.f.pieces if p.group != "weapon")
        self.assertAlmostEqual(low, 0, delta=0.012)
        self.assertAlmostEqual(high, 1, delta=0.04)

    def test_he_is_the_remi_of_the_page(self):
        self.assertEqual(len(self.group("face", "freckle")), 6)
        self.assertEqual(len([n for n in self.f.bones.names if n.startswith("f") and n[1].isdigit()]), 16)          # four fingers a hand, two bones each
        for group, stuff in (("eye", "eye"), ("dungarees", "pocket"), ("dungarees", "button"), ("scarf", "scarf"), ("tails", "scarf"), ("foot", "web"), ("mouth", "tongue"), ("weapon", "ring"), ("weapon", "rubber"), ("weapon", "graphite")):
            self.assertTrue(self.group(group, stuff), stuff)
        head = self.group("head")[0].pos
        body = self.group("body")[0]
        self.assertGreater(np.ptp(head[:, 0]), 1.4 * np.ptp(body.pos[(body.pos[:, 1] > 0.38) & (body.pos[:, 1] < 0.52) & (np.abs(body.pos[:, 0]) < 0.14)][:, 0]))
        long = self.f.marks["ends"]
        self.assertTrue(1.6 < long[1] - long[0] < 2.0)

    def test_his_mouth_opens_from_cheek_to_cheek(self):
        lip = [p for p in self.group("mouth", "ink") if np.ptp(p.pos[:, 0]) > 0.2]          # not the dimples
        upper, lower = (p.pos + p.shapes["open"] for p in lip)
        gap = upper[:, 1] - lower[:, 1]
        self.assertGreater(gap.max(), 0.10)
        self.assertGreater((gap > 0.03).mean(), 0.6)
        self.assertLess(abs(gap[:6]).max(), 0.02)          # its corners hold together

    def test_he_smiles_at_rest_and_sorrow_does_not(self):
        lip = [p for p in self.group("mouth", "ink")][0]
        def rise(d):                                         # how much higher the corners are than the middle
            q = lip.pos + d
            far = np.abs(q[:, 0] - q[:, 0].mean())
            return q[far > 0.85 * far.max(), 1].mean() - q[far < 0.15 * far.max(), 1].mean()
        rest = rise(0)
        self.assertGreater(rest, 0.030)
        self.assertGreater(rise(lip.shapes["smile"]), rest)
        self.assertLess(rise(lip.shapes["frown"]), 0.0)

    def test_the_pencil_can_bend(self):
        names = self.f.bones.names
        self.assertEqual([n for n in names if n.startswith("bend")], ["bend0", "bend1", "bend2"])
        point = [p for p in self.group("weapon", "graphite")][0]
        self.assertGreater(point.weight[:, names.index("bend2")].min(), 0.9)

    def test_a_shut_lid_covers_all_of_the_eye(self):
        for n, x in (("l", 1), ("r", -1)):
            at = np.array(self.f.bones.at[self.f.bones.id("eye_" + n)])
            far = lambda ps: np.concatenate([np.linalg.norm(p.pos - at, axis=1) for p in ps])
            mine = lambda group, bone: [p for p in self.group(group) if (group, p.stuff) != ("lid", "ink") and p.weight[:, self.f.bones.id(bone + n)].min() > 0.9]
            self.assertLess(far(mine("eye", "eye_") + mine("eye", "glint_")).max(), far(mine("lid", "lid_") + mine("lid", "low_")).min())

    def test_no_face_tears(self):
        head = self.group("head")[0]
        for name, d in head.shapes.items():
            self.assertLess(np.abs(d).max(), 0.20, name)
            a = head.pos[head.tri]
            b = (head.pos + d)[head.tri]
            long = lambda q: np.linalg.norm(q - np.roll(q, 1, 1), axis=2).max(1)
            self.assertLess((long(b) / np.maximum(long(a), 0.004)).max(), 9, name)

    def test_the_file_knows_his_own_faces(self):
        with tempfile.TemporaryDirectory() as d:
            text = os.path.join(d, "figure.txt")
            with open(REMI) as a, open(text, "w") as b:
                b.write(a.read().replace("picture: 1024", "picture: 256"))
            old = sys.argv
            sys.argv = ["pnt_make.py", text]
            try:
                self.assertFalse(K.main())
            finally:
                sys.argv = old
            with open(os.path.join(d, "figure.json")) as f:
                j = json.load(f)
        self.assertEqual(j["is"], "frog")
        self.assertEqual(j["shapes"], F.SHAPES)
        self.assertEqual(j["marks"]["holds"], "pencil")
        self.assertEqual(len(j["marks"]["grip"]["l"]["ways"]), 8)


if __name__ == "__main__":
    unittest.main()
