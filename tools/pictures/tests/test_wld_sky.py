"""Heaped clouds: one closed body at every hour. No sky shines through inside the outline, and no bright line hangs where the body beside it has the colour of the sky."""
import os
import sys
import unittest

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import wld_brush as b  # noqa: E402
import wld_check  # noqa: E402
import wld_heap  # noqa: E402
import wld_sky  # noqa: E402

ROOT = os.path.join(HERE, "..", "..", "..")
HOURS = (12, 19, 20.4, 22)
SUN = 0.27


def painted():
    """The skies that are in the game now, large as the painter made them."""
    out = []
    for place in ("proof/arcade/kit/world/places/meadow", "proof/arcade/kit/world/places/village", "tools/pictures/tests/data/skies/landing", "tools/pictures/tests/data/skies/lantern_meadow"):
        folder = os.path.join(ROOT, place)
        for f in sorted(os.listdir(folder) if os.path.isdir(folder) else []):
            if f.startswith("sky") and f.endswith(".webp"):
                im = Image.open(os.path.join(folder, f)).convert("L")
                out.append((place.split("/")[-1] + " " + f, np.asarray(im, np.float32) / 255))
    return out


def bodies(three):
    """[(what is well inside, what is on the outline, what is close outside)] of the clouds that are closed and large."""
    high = three.shape[0] // 3
    cover = three[high:2 * high]
    k = high / 640
    solid = ndimage.binary_closing(cover > 0.80, iterations=max(1, int(3 * k)))
    lab, many = ndimage.label(solid)
    out = []
    for i, box in enumerate(ndimage.find_objects(lab)):
        one = lab == i + 1
        if one.sum() > 9000 * k * k and box[0].stop - box[0].start > 90 * k:
            out.append(one)
    return cover, out


class Sky(unittest.TestCase):
    def measure(self, name, three):
        cover, all_ = bodies(three)
        high = three.shape[0] // 3
        bare = three.copy()
        bare[high:2 * high] = 0
        for hour in HOURS:
            now = wld_check.hour_at(hour)
            sun = (SUN, 0.8 - 0.6 * now["high"])
            with_, sky = (wld_sky.coloured(t, now, sun) @ wld_sky.GRAY for t in (three, bare))
            more = with_ - sky
            for one in all_:
                whole = ndimage.binary_fill_holes(one)
                self.assertLess((whole & ~one & (cover < 0.6)).sum() / whole.sum(), 0.001, "%s: a hole in a cloud" % name)
                inner = ndimage.binary_erosion(whole, iterations=3, border_value=1)
                self.assertGreater(np.percentile(more[inner], 0.5), 0.05, "%s at %s: a part of the body has the colour of the sky" % (name, hour))
                rim = whole & ~inner
                deep = ndimage.binary_erosion(whole, iterations=9, border_value=1)
                beside = ndimage.maximum_filter(np.where(deep, more, 0), 41)
                self.assertGreater(np.percentile((beside - more)[rim & (beside > 0)], 1), -0.06, "%s at %s: a line runs round it, brighter than the body" % (name, hour))
        return len(all_)

    def test_a_fresh_great_cloud_is_one_closed_body_at_every_hour(self):
        for seed in (3, 11):
            self.assertGreater(self.measure("seed %d" % seed, wld_sky.sky(np.random.default_rng(seed), ["towers@0.6", "veil"], SUN)), 0)

    def test_the_skies_of_the_game_too(self):
        found = sum(self.measure(name, three) for name, three in painted())
        self.assertGreater(found, 5)

    def test_one_cloud_has_no_loose_crumb_and_a_light_side(self):
        for seed in range(6):
            for side in (1.0, -1.0):
                light, cover, _ = wld_heap.one(np.random.default_rng(seed), 235, 400, side)
                lab, many = ndimage.label(cover > 0.5)
                self.assertEqual(many, 1)
                self.assertFalse((ndimage.binary_fill_holes(cover > 0.5) & (cover <= 0.5)).any())
                half = cover.shape[1] // 2
                left, right = (float(light[:, s][cover[:, s] > 0.8].mean()) for s in (np.s_[:half], np.s_[half:]))
                self.assertGreater((left - right) * side, 0.05)

    def test_the_game_and_the_painter_use_the_same_step(self):
        with open(os.path.join(ROOT, "proof/arcade/kit/world/wld_sky.gdshader"), encoding="utf-8") as f:
            self.assertIn("const float STEP = %.2f;" % wld_sky.STEP, f.read())

    def test_the_light_goes_on_beyond_the_outline(self):
        cover = np.zeros((60, 120), np.float32)
        cover[20:40, 30:80] = 1
        light = np.where(cover > 0, 0.1, 0.5).astype(np.float32)
        self.assertLess(wld_heap.spread(light, b.blur(cover, 2))[30, 26:29].max(), 0.2)


if __name__ == "__main__":
    unittest.main()
