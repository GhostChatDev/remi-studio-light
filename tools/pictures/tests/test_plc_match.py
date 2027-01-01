"""One light in all pictures: from which side it comes is seen and told; colours are drawn a little to the sky's; haze where a layer lacks it."""
import os
import sys
import unittest
from types import SimpleNamespace

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, ".."), os.path.join(HERE, "place")]
import faults  # noqa: E402
import pic_key  # noqa: E402
import plc_match as pm  # noqa: E402
import plc_seam  # noqa: E402
import quick  # noqa: E402


def read(im, name):
    return np.asarray(im.convert("RGBA")) if name == "sky" else pic_key.clear_key(im).rgba


class Match(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.all = {n: read(quick.made(n), n) for n in ("sky", "middle", "trees", "props")}
        cls.air = pm.air_of(cls.all["sky"], "left")

    def test_the_side_of_the_light_is_seen(self):
        for name in ("middle", "trees", "props"):
            self.assertLess(pm.side_of(self.all[name]), -pm.SURE, name)
            self.assertGreater(pm.side_of(self.all[name][:, ::-1]), pm.SURE, name)
        self.assertLess(pm.sun_of(self.all["sky"])[0], -0.35)
        self.assertGreater(pm.sun_of(self.all["sky"][:, ::-1])[0], 0.35)

    def test_wrong_light_is_told_and_not_mended(self):
        raw = SimpleNamespace(base="trees", name="trees", rgba=read(faults.other_side(quick.made("trees")), "trees"))
        (grave, text), = pm.lit(raw, "left")
        self.assertEqual(grave, 2)
        self.assertIn("lit on the right, but the light of this place comes from the left", text)
        self.assertIn('Ask: "light from the left', text)
        self.assertEqual(pm.lit(raw, "right"), [])

    def test_no_side_no_word(self):
        a = self.all["trees"].copy()
        a[..., :3] = 120
        self.assertEqual(pm.lit(SimpleNamespace(base="trees", name="trees", rgba=a), "right"), [])

    def test_the_light_points_to_the_sun(self):
        x, y = self.air.start
        self.assertLess(x, 0)
        self.assertLess(y, 0)
        self.assertGreater(pm.air_of(self.all["sky"], "right").start[0], 0)
        self.assertGreater(self.air.light[0], self.air.shade[0])

    def test_colours_of_another_light_come_nearer(self):
        blue = self.all["trees"].copy()
        blue[..., 0] //= 4
        blue[..., 2] = np.uint8(np.clip(blue[..., 2] * 1.0 + 110, 0, 255))
        out, told = pm.matched(blue, "trees", self.air)
        yellow = lambda p: float(pm._few(p).mean(0)[2])
        self.assertGreater(yellow(out), yellow(blue) + 0.002)
        light = lambda p: plc_seam.lab(p[p[..., 3] > 200][:, :3])[:, 0].mean()
        self.assertAlmostEqual(light(out), light(blue), delta=0.01)                       # only the hue, light and dark stay
        self.assertTrue(any("sky.png as the reference" in t for t in told), told)
        right, nothing = pm.matched(self.all["trees"], "trees", self.air)
        self.assertEqual(nothing, [])
        there = blue[..., 3] > 200
        much = lambda p, q: np.abs(p[there].astype(int) - q[there]).mean()
        self.assertLess(much(right, self.all["trees"]), 5)
        self.assertGreater(much(out, blue), 8)

    def test_a_dark_far_layer_gets_haze_a_pale_one_none(self):
        dark = np.zeros((60, 80, 4), np.uint8)
        dark[..., 3] = 255
        dark[:, :40, :3], dark[:, 40:, :3] = 20, 90
        pale = dark.copy()
        pale[..., :3] = np.uint8(np.rint(plc_seam.unlab(self.air.haze[None]))) - 6
        self.assertGreater(pm.haze_for(dark, "far", self.air), 0.4)
        self.assertGreater(pm.haze_for(dark, "far", self.air), pm.haze_for(dark, "trees", self.air))
        self.assertLess(pm.haze_for(pale, "far", self.air), 0.05)
        self.assertEqual(pm.haze_for(dark, "props", self.air), 0.0)


class SecondSky(unittest.TestCase):
    def test_a_second_sky_comes_to_the_hour_of_the_first_and_keeps_its_clouds(self):
        first, other = np.full((400, 600, 4), 255, np.uint8), np.full((400, 600, 4), 255, np.uint8)
        first[..., :3], other[..., :3] = (230, 150, 110), (110, 130, 190)
        other[100:140, 200:300, :3] = (170, 190, 240)
        out = pm.same_sky(other, first)
        self.assertLess(np.abs(out[300, 50, :3].astype(int) - [172, 142, 150]).max(), 16)
        self.assertGreater(int(out[120, 250, 1]) - int(out[120, 50, 1]), 40)


if __name__ == "__main__":
    unittest.main()
