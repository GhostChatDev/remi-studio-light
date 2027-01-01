"""Faults of picture makers: what is mended, what is told, and that nothing is told of a good picture."""
import os
import sys
import tempfile
import unittest

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, ".."), os.path.join(HERE, "place")]
import faults  # noqa: E402
import pic_key  # noqa: E402
import plc_order  # noqa: E402
import plc_read  # noqa: E402
import quick  # noqa: E402

ORDER = {"key": "pink"}


class Read(unittest.TestCase):
    def setUp(self):
        box = tempfile.TemporaryDirectory()
        self.addCleanup(box.cleanup)
        self.at = box.name

    def read(self, name, spoil=lambda p: p, high=540):
        path = os.path.join(self.at, name + ".png")
        spoil(quick.made(name)).save(path)
        return plc_read.read(path, name, ORDER, high)

    def test_good_pictures_are_good(self):
        for name in plc_order.PICTURES:
            r = self.read(name)
            self.assertEqual(r.told, [], name)
            self.assertEqual(r.rgba.shape, (540, 960, 4), name)
            if name != "sky":
                self.assertEqual(r.rgba[2, 480, 3], 0, name)
                self.assertGreater((r.rgba[..., 3] > 250).mean(), 0.03, name)

    def test_a_frame_is_cut_off(self):
        for name in ("sky", "trees"):
            r = self.read(name, faults.framed)
            self.assertTrue(any("frame" in t for _, t in r.told), (name, r.told))
            self.assertEqual(r.rgba.shape[0], 540)
            if name == "trees":
                self.assertEqual(int((r.rgba[:200, :30, 3] > 40).sum()), 0)

    def test_letters_go_from_the_sky_and_from_the_ground_colour(self):
        clean = np.asarray(quick.made("sky"), int)
        r = self.read("sky", lambda p: faults.lettered(p, (0.62, 0.80), (40, 30, 60)))
        self.assertTrue(any("letters" in t for _, t in r.told), r.told)
        off = np.abs(r.rgba[..., :3].astype(int) - clean)[420:470, 560:900]
        self.assertLess(off.max(), 60)                                                    # written over with 200
        r = self.read("middle", lambda p: faults.lettered(p, (0.62, 0.10), (40, 30, 60)))
        self.assertTrue(any("letters" in t for _, t in r.told), r.told)
        self.assertEqual(int((r.rgba[40:100, 560:900, 3] > 40).sum()), 0)

    def test_ground_colour_that_is_not_even(self):
        r = self.read("trees", faults.uneven)
        self.assertLess((r.rgba[:120, :, 3] > 40).mean(), 0.01)
        good = self.read("trees").rgba[..., 3] > 128
        self.assertLess((good != (r.rgba[..., 3] > 128)).mean(), 0.02)

    def test_soft_edges_leave_no_pink_rim(self):
        def excess(r):                                                                       # how pink the outermost px are
            a = r[..., 3]
            rim = (a > 60) & pic_key.grow(a < 60, 2)
            return float(np.percentile((np.minimum(r[..., 0], r[..., 2]).astype(int) - r[..., 1])[rim], 95))

        r = self.read("trees", lambda p: faults.soft(p, 2.6))
        self.assertLess(excess(r.rgba), 12)
        self.assertEqual(r.told, [])

    def test_pink_in_the_gaps_goes_a_violet_thing_and_bark_stay(self):
        a = np.zeros((90, 310, 4), np.uint8)
        a[..., :3], a[10:80, 5:85], a[10:80, 115:195], a[10:80, 225:305] = 128, (60, 110, 70, 255), (100, 60, 140, 255), (74, 65, 87, 255)
        spoiled = a.copy()
        spoiled[20:70:7, 10:80:5, :3] = np.uint8(np.float32([60, 110, 70]) * 0.7 + np.float32([255, 0, 255]) * 0.3)
        out = plc_read.clean_rim(spoiled, "pink").astype(int)
        self.assertLess(np.abs(out - a).max(), 8)
        self.assertTrue((plc_read.clean_rim(a, "pink") == a).all())

    def test_another_size(self):
        r = self.read("far", lambda p: faults.small(p, (480, 300)))
        self.assertEqual(r.rgba.shape[0], 540)
        self.assertTrue(any("came small (300 px high)" in t for _, t in r.told), r.told)
        r = self.read("far", lambda p: faults.small(p, (640, 640)))
        self.assertTrue(any("not wide enough" in t for _, t in r.told), r.told)

    def test_no_ground_colour_at_all_is_grave(self):
        r = self.read("trees", lambda p: quick.made("sky"))
        self.assertEqual(max(g for g, _ in r.told), 2, r.told)
        self.assertTrue(any("#ff00ff" in t for _, t in r.told))

    def test_which_files_are_taken(self):
        os.makedirs(os.path.join(self.at, "raw"))
        for n in ("sky.jpg", "far_2.png", "far.png", "far_10.png", "far_cut.png", "faraway.png", "note.txt"):
            open(os.path.join(self.at, "raw", n), "w").close()
        got = plc_read.files(self.at)
        self.assertEqual(sorted(got), ["far", "sky"])
        self.assertEqual([os.path.basename(p) for p in got["far"]], ["far.png", "far_2.png", "far_10.png"])


if __name__ == "__main__":
    unittest.main()
