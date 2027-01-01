"""Weapons from one drawing each (arms.py).   python3 -m unittest discover -s tools/pictures/tests -p 'test_arms.py'"""
import json
import pathlib
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools/pictures"))
import arms

BOOK = json.loads((ROOT / "starters/side-action/game/arms.json").read_text(encoding="utf-8"))


class Arms(unittest.TestCase):
    def test_a_curve_ends_where_it_is_told(self):
        p = arms.points("M0 0 C10 0 20 10 20 20 L30 20 Z")
        self.assertEqual((p[0], p[10], p[-1], len(p)), ((0, 0), (20, 20), (30, 20), 12))

    def test_every_weapon_is_painted_whole_and_twice_the_same(self):
        for name, arm in BOOK["arms"].items():
            self.assertTrue(all(q["ramp"] in BOOK["ramps"] or q["ramp"] == "" for q in arm["parts"]), name)
            for degrees in (0, 97.5):
                im = arms.paint(arm, BOOK["ramps"], degrees)
                self.assertEqual(im.tobytes(), arms.paint(arm, BOOK["ramps"], degrees).tobytes(), name)
                box = im.getbbox()
                self.assertTrue(min(box[0], box[1], im.width - box[2], im.height - box[3]) >= 1, f"{name} is cut off")

    def test_the_sheet_of_the_start_is_that_of_its_drawings(self):
        there = json.loads((ROOT / "starters/side-action/art/arms.json").read_text(encoding="utf-8"))
        self.assertEqual(set(there["arms"]), set(BOOK["arms"]))
        for name, arm in BOOK["arms"].items():
            self.assertEqual((there["arms"][name]["reach"], there["arms"][name]["pace"]), (round(arms.reach(arm)[1] * arms.PX, 1), arm["pace"]), name + ": bake again")

    def test_the_line_drawing_shows_each_of_them(self):
        svg = arms.drawing(BOOK)
        self.assertEqual(svg.count("<g "), len(BOOK["arms"]))


if __name__ == "__main__":
    unittest.main()
