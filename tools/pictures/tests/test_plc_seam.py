"""The join. Six pictures whose right end does not go on into their left end: after the join no line is seen, without the search it is."""
import os
import sys
import unittest
from unittest import mock

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, ".."), os.path.join(HERE, "place")]
import faults  # noqa: E402
import pic_key  # noqa: E402
import plc_seam as ps  # noqa: E402
import quick  # noqa: E402

SIZE = (640, 360)


def pictures():
    for name in ("sky", "far", "middle", "trees", "far_2", "middle_2"):
        im = faults.wrong_end(quick.made(name, size=SIZE), down=24, light=30)
        yield name, np.asarray(im.convert("RGBA")) if name == "sky" else pic_key.clear_key(im).rgba


def straight(cost):
    """What a tool without the search does: it cuts in the middle."""
    return np.full(len(cost), cost.shape[1] // 2), float(cost[:, cost.shape[1] // 2].mean())


class Join(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.all = list(pictures())

    def test_no_line_is_left_on_any_of_the_six(self):
        for name, a in self.all:
            with self.subTest(name):
                self.assertGreater(ps.fits(a, a), 3.0, "the picture for the test is too good")
                c = ps.endless(a)
                self.assertLess(c.step, 1.5)
                self.assertLess(ps.step(c.rgba, c.rgba.shape[1] // 2), 4)
                self.assertGreaterEqual(c.rgba.shape[1], SIZE[0] * 2 // 3)
                self.assertEqual(c.rgba.shape[0], SIZE[1])

    def test_without_the_search_the_lines_are_there(self):
        seen = 0
        with mock.patch.object(ps, "cheapest", straight), mock.patch.object(ps, "meet", lambda a, b, lap: 0), mock.patch.object(ps, "LAPS", (1 / 6,)):
            for name, a in self.all:
                seen += ps.endless(a, (1 / 6,)).step > 1.5
        self.assertGreaterEqual(seen, 3)

    def test_two_pictures_side_by_side(self):
        by = dict(self.all)
        for one, two in (("far", "far_2"), ("middle_2", "middle")):
            c = ps.join(by[one], by[two])
            self.assertLess(c.step, 1.5, one)
            self.assertEqual(c.rgba.shape[1], 2 * SIZE[0] - c.lap)
            far = SIZE[0] // 5
            np.testing.assert_array_equal(c.rgba[:, :far, 3], by[one][:, :far, 3])            # far from the join nothing moves

    def test_the_higher_end_comes_down(self):
        a = np.zeros((200, 300, 4), np.uint8)
        a[90:, :, :] = (90, 120, 80, 255)
        b = np.zeros((200, 300, 4), np.uint8)
        b[102:, :, :] = (90, 120, 80, 255)
        self.assertAlmostEqual(ps.join(a, b).shift, -12, delta=2)
        crest = (ps.join(a, b).rgba[..., 3] > 128).argmax(0)
        self.assertLessEqual(np.abs(np.diff(crest)).max(), 1)

    def test_the_way_goes_through_the_gap(self):
        cost = np.ones((60, 50), np.float32)
        cost[np.arange(60), 10 + np.arange(60) // 3] = 0
        line, much = ps.cheapest(cost)
        self.assertLess(much, 0.01)
        np.testing.assert_array_equal(line, 10 + np.arange(60) // 3)

    def test_a_tree_beside_a_tree_is_no_other_light(self):
        a, b = (np.zeros((200, 240, 4), np.uint8) for _ in range(2))
        a[40:120, 200:] = (40, 70, 60, 255)                                                      # a dark crown at the end of one
        b[40:120, :40] = (240, 230, 160, 255)                                                    # a bright one at the end of the other
        p, q = ps.levelled(a, b, 60)
        np.testing.assert_array_equal(p, a)
        np.testing.assert_array_equal(q, b)

    def test_colours_come_back(self):
        px = np.random.default_rng(1).integers(0, 256, (500, 3)).astype(np.uint8)
        np.testing.assert_allclose(ps.unlab(ps.lab(px)), px, atol=0.6)


if __name__ == "__main__":
    unittest.main()
