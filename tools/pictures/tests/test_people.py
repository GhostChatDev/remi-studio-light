"""People from a recipe (people.py) and the clay of the solid ones (figure/).   python3 -m unittest discover -s tools/pictures/tests -p 'test_people.py'"""
import json
import pathlib
import sys
import tempfile
import unittest

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[3]
sys.path[:0] = [str(ROOT / "tools/pictures"), str(ROOT / "tools/pictures/figure")]
import clay
import form
import motion
import people

ALL = {f.stem: {**people.FIRST, **json.loads(f.read_text(encoding="utf-8"))} for f in sorted((ROOT / "people").glob("*.json"))}


class People(unittest.TestCase):
    def test_every_recipe_makes_a_drawn_body_with_all_its_groups(self):
        for name, p in ALL.items():
            body = people.drawn(p)
            for one in body["order"]:
                self.assertTrue(one in body["groups"] or one[:-2] in body["groups"], f"{name}: {one}")
            self.assertTrue(all(len(r) == 5 for r in body["ramps"].values()), name)

    def test_what_nobody_knows_is_refused_in_plain_words(self):
        with tempfile.TemporaryDirectory() as desk:
            f = pathlib.Path(desk) / "x.json"
            for text in ('{"name": "X", "hair": "green"}', '{"name": "X", "wings": 2}', '{"name": "X", "coat": "blue"}', "{"):
                f.write_text(text, encoding="utf-8")
                self.assertEqual(people.main([str(f), "game=" + desk]), 1, text)

    def test_a_ball_of_clay_is_round_and_closed(self):
        axes, q = clay.grid([-0.12] * 3, [0.12] * 3, 0.01)
        spots, faces = clay.skin(clay.ball(q, [0, 0, 0], 0.1), axes)
        self.assertLess(np.abs(np.linalg.norm(spots, axis=1) - 0.1).max(), 0.002)
        edges = np.sort(np.concatenate([faces[:, [i, (i + 1) % 4]] for i in range(4)]), axis=1)
        self.assertTrue((np.unique(edges, axis=0, return_counts=True)[1] == 2).all())
        a, b, c = (spots[faces[:, i]] for i in (0, 1, 2))
        self.assertTrue((np.einsum("ij,ij->i", np.cross(b - a, c - a), a) > 0).all(), "every face looks out")

    def test_standing_still_moves_nothing_and_every_point_has_somebody_who_moves_it(self):
        j = form.frame(ALL["mira"])
        bones = motion.rest(j)
        spots = np.random.default_rng(1).uniform([-0.2, -0.3, 0], [0.2, 0.3, 1.6], (200, 3))
        w = motion.weights(spots, ["trunk", "upper_n", "head"], bones)
        self.assertTrue(np.allclose(w.sum(1), 1))
        self.assertTrue(np.allclose(motion.bend(spots, ["trunk", "upper_n", "head"], w, {b: np.eye(4) for b in bones}), spots))


if __name__ == "__main__":
    unittest.main()
