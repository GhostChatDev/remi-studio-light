"""The things of a place: cut apart, each with its foot line, in sheets that fit any graphics card. And the four strips of the ground."""
import os
import sys
import unittest

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, ".."), os.path.join(HERE, "place")]
import faults  # noqa: E402
import pic_key  # noqa: E402
import plc_ground  # noqa: E402
import plc_props as pp  # noqa: E402
import quick  # noqa: E402

NAMES = {n: n for n in "abcdefgh"}


class Props(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.im = quick.made("props")
        cls.rgba = pic_key.clear_key(cls.im).rgba

    def test_each_thing_alone_and_nothing_told(self):
        found, told = pp.split(self.rgba, NAMES)
        self.assertEqual((list(found), told), (list(NAMES), []))
        whole = (self.rgba[..., 3] > 128).sum()
        self.assertAlmostEqual(sum((f[..., 3] > 128).sum() for f in found.values()) / whole, 1.0, delta=0.01)

    def test_things_that_touch_are_cut_and_told(self):
        found, told = pp.split(pic_key.clear_key(faults.touching(self.im)).rgba, NAMES)
        self.assertEqual(list(found), list(NAMES))
        self.assertTrue(any("a and b touch each other" in t for _, t in told), told)

    def test_a_missing_thing_is_grave(self):
        a = self.rgba.copy()
        a[270:, 240:480, 3] = 0
        found, told = pp.split(a, NAMES)
        self.assertNotIn("f", found)
        self.assertEqual([(g, "row 2, column 2" in t) for g, t in told], [(2, True)])

    def test_foot_line_of_a_stone_and_of_a_tree_with_low_leaves(self):
        a = np.zeros((300, 260, 4), np.uint8)
        a[100:281, 60:200] = 255
        x, y = pp.foot_of(a)
        self.assertAlmostEqual(x, 129.5, delta=1.5)
        self.assertAlmostEqual(y, 277, delta=3)
        a = np.zeros((300, 260, 4), np.uint8)
        a[40:292, 40:60] = a[20:60, 20:250] = 255                                   # a trunk on the left, a crown to the right
        a[60:250, 200:230] = 255                                                    # leaves that hang nearly down to the ground
        x, y = pp.foot_of(a)
        self.assertAlmostEqual(x, 49.5, delta=1.5)
        self.assertAlmostEqual(y, 288, delta=4)

    def test_the_foot_stays_right_on_the_sheet(self):
        found, _ = pp.split(self.rgba, NAMES)
        things = {n: (im, pp.foot_of(im), 0.0) for n, im in found.items()}
        sheets, entries = pp.packed(things, 330)
        self.assertGreater(len(sheets), 1)
        self.assertLessEqual(max(max(s.shape[:2]) for s in sheets), 330)
        for e in entries:
            x, y, w, h = e["box"]
            on = sheets[int(e["file"][6:-4])][y:y + h, x:x + w]
            np.testing.assert_array_equal(on, found[e["id"]])
            fx, fy = (int(v) for v in e["foot"])
            self.assertGreater(on[max(fy - 3, 0):fy + 1, max(fx - 4, 0):fx + 5, 3].max(), 128, e)
            self.assertLessEqual(h - fy, max(4, h * 0.12))

    def test_blown_up_only_a_little(self):
        im, short = pp.sized(np.full((100, 50, 4), 255, np.uint8), 2.0)
        self.assertLessEqual(im.shape[0], 134)
        self.assertGreater(short, 3)


class Ground(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.kept = plc_ground.TILE
        plc_ground.TILE = 384
        cls.rgba = pic_key.clear_key(quick.made("ground")).rgba
        cls.g = plc_ground.strips(cls.rgba)

    @classmethod
    def tearDownClass(cls):
        plc_ground.TILE = cls.kept

    def test_four_strips_with_one_line(self):
        g = self.g
        self.assertEqual((sorted(g.pictures), g.told), (["fill", "side", "steep", "top"], []))
        for n in ("top", "side", "steep"):
            a = g.pictures[n][..., 3]
            self.assertGreater((a[g.lip + 4] > 200).mean(), 0.97, n)                 # below the line: ground
            self.assertLess((a[0] > 128).mean(), 0.35, n)                            # at the top: at most single blades
            self.assertLess(a[-1].mean(), 12, n)                                      # at the bottom it has run out into the fill

    def test_strips_and_fill_go_on_for_ever(self):
        for n, im in self.g.pictures.items():
            px = im[..., :3].astype(float) * (im[..., 3:] / 255.0)
            for axis in ((1, 0) if n == "fill" else (1,)):
                usual = np.abs(np.diff(px, axis=axis)).mean()
                ends = np.abs(np.take(px, 0, axis) - np.take(px, -1, axis)).mean()
                self.assertLess(ends, usual * 3 + 1, (n, axis))

    def test_three_bands_are_told_but_used(self):
        a = self.rgba.copy()
        a[-150:, :, 3] = 0
        g = plc_ground.strips(a)
        self.assertEqual(sorted(g.pictures), ["fill", "side", "steep", "top"])
        self.assertTrue(any(grave == 2 and "3 bands" in t for grave, t in g.told), g.told)

    def test_no_band_at_all(self):
        g = plc_ground.strips(np.zeros((200, 300, 4), np.uint8))
        self.assertEqual((g.pictures, g.told[0][0]), ({}, 2))


if __name__ == "__main__":
    unittest.main()
