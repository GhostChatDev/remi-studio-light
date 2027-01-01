"""The grain of kit/art: no edge is seen where a tile goes on into the next one, every brightness is there, and the same number gives the same picture."""
import os
import sys
import unittest

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import art_grain as ag  # noqa: E402

KIT = os.path.join(HERE, "..", "..", "..", "proof", "arcade", "kit", "art")


class Grain(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.all = ag.grains()

    def test_all_eight_are_there(self):
        self.assertEqual(set(self.all), set(ag.A + ag.B))
        for name, x in self.all.items():
            self.assertEqual(x.shape, (ag.SIZE, ag.SIZE), name)

    def test_no_edge_is_seen(self):
        for name, x in self.all.items():
            self.assertLess(ag.seam(x), 1.45, name)

    def test_the_rule_can_be_red(self):
        ramp = np.tile(np.linspace(0, 1, ag.SIZE), (ag.SIZE, 1))
        self.assertGreater(ag.seam(ramp), 3.0)

    def test_dark_and_light_are_both_there(self):
        for name, x in self.all.items():
            self.assertLess(np.percentile(x, 5), 0.25, name)
            self.assertGreater(np.percentile(x, 95), 0.70, name)

    def test_the_files_of_the_kit_are_these(self):
        for file, names in (("grain_a.png", ag.A), ("grain_b.png", ag.B)):
            got = np.asarray(Image.open(os.path.join(KIT, file)).convert("RGBA")).astype(float) / 255
            for i, name in enumerate(names):
                self.assertLess(np.abs(got[..., i] - self.all[name]).max(), 0.02, name)


if __name__ == "__main__":
    unittest.main()
