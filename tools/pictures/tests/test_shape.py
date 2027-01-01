"""The joints of a piece are found by its shape, also when it lies slanted, on its head or looks left."""
import math
import os
import sys
import unittest

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
import pic_body
import sample_hero
from pic_shape import Shape

K = 0.5
NEAR = 0.03 * 1000 * K            # 3 % of the height
ALL = sample_hero.pieces(K)


class Joints(unittest.TestCase):
    def test_every_joint_within_3_percent(self):
        for name, (rgba, start, end) in ALL.items():
            s = Shape(np.uint8(rgba), name)
            self.assertLess(math.dist(s.start, start), NEAR, name)
            if end is not None:
                self.assertLess(math.dist(s.end, end), NEAR, name)
            self.assertEqual((s.turned, s.mirrored, s.upside), (0.0, False, False), name)

    def test_slanted_pieces_come_upright(self):
        for name in pic_body.LIMBS + ["trunk", "weapon", "tail", "scarf", "foot"]:
            rgba, start, end = ALL[name]
            for degrees in (14, -23):
                s = Shape(np.uint8(sample_hero.turned(rgba, (start, end), degrees)[0]), name)
                self.assertAlmostEqual(s.turned, degrees, delta=3, msg=name)
                if end is not None:
                    self.assertAlmostEqual(s.length(), math.dist(start, end), delta=NEAR, msg=name)

    def test_a_limb_that_lies_flat_hangs_from_its_thick_end(self):
        for degrees in (80, -95):
            rgba, start, end = ALL["thigh"]
            s = Shape(np.uint8(sample_hero.turned(rgba, (start, end), degrees)[0]), "thigh")
            self.assertGreater(s.widths[0], s.widths[1] * 1.2)
            self.assertAlmostEqual(s.length(), math.dist(start, end), delta=NEAR)

    def test_a_foot_that_looks_left_is_turned_round(self):
        rgba, start, _ = ALL["foot"]
        s = Shape(np.uint8(rgba[:, ::-1]), "foot")
        self.assertTrue(s.mirrored)
        self.assertLess(math.dist(s.start, start), NEAR)

    def test_a_sword_on_its_head_is_turned(self):
        rgba, start, end = ALL["weapon"]
        s = Shape(np.uint8(rgba[::-1]), "weapon")
        self.assertTrue(s.upside)
        self.assertLess(s.end[1], s.start[1])
        self.assertAlmostEqual(s.length(), math.dist(start, end), delta=NEAR)

    def test_trim_and_scale_take_the_joints_along(self):
        s = Shape(np.uint8(np.pad(ALL["shin"][0], ((30, 5), (40, 7), (0, 0)))), "shin")
        long = s.length()
        s.scale(0.5)
        s.trim()
        self.assertAlmostEqual(s.length(), long / 2, delta=0.1)
        self.assertEqual(s.rgba[0, 0, 3], 0)
        self.assertTrue(s.mask()[int(s.start[1]), int(s.start[0])] and s.mask()[int(s.end[1]), int(s.end[0])])
        self.assertGreater(int(s.rgba[0, 0, :3].sum()), 0)          # the colour goes on under the clear border


if __name__ == "__main__":
    unittest.main()
