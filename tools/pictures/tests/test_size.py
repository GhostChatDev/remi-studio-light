"""Sizes: a hero keeps the body he was drawn with. Only one lone piece in another scale is brought back, and it is told how to undo that."""
import json
import os
import sys
import tempfile
import unittest

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
import ink_hero
import pic_body
import pic_cut
import pic_key
import pic_order
import sample_hero
from test_hero import run

BRAM = ink_hero.sheet()
TRUE = ink_hero.pieces()


def filled():
    """The usual mistake of picture makers: every piece fills its place, a hand is as large as a leg."""
    im = Image.new("RGB", (1536, 2048), (255, 0, 255))
    for i, n in enumerate(ink_hero.ORDER):
        ys, xs = np.nonzero(TRUE[n][0][..., 3] > 0)
        p = Image.fromarray(TRUE[n][0]).crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
        k = 330 / max(p.size)
        p = p.resize((round(p.width * k), round(p.height * k)), Image.LANCZOS)
        im.paste(p, (i % 4 * 384 + 192 - p.width // 2, i // 4 * 682 + 341 - p.height // 2), p)
    return im


class Size(unittest.TestCase):
    def setUp(self):
        self.box = tempfile.TemporaryDirectory()
        self.addCleanup(self.box.cleanup)
        self.at = os.path.join(self.box.name, "bram")
        os.makedirs(os.path.join(self.at, "raw"))
        with open(os.path.join(self.at, "raw", "order.json"), "w", encoding="utf-8") as f:
            json.dump(ink_hero.ORDERED, f)

    def as_drawn(self, pack, names):
        for n in names:
            want = np.ptp(np.nonzero(TRUE[n][0][..., 3] > 127), axis=1)[::-1] + 1
            got = np.ptp(np.nonzero(pack["_pictures"][n][..., 3] > 127), axis=1)[::-1] + 1
            self.assertLessEqual(np.abs(want - got).max(), 3, "%s: drawn %s px, in the pack %s" % (n, want, got))

    def test_a_stout_hero_stays_stout(self):
        """Also when nobody said that he is stout, or how many heads tall he is."""
        for order in (ink_hero.ORDERED, {"cells": ink_hero.ORDER, "heads": 6.0}):
            pack = pic_cut.cut(BRAM.image, order)
            self.as_drawn(pack, ink_hero.ORDER)
            self.assertEqual(pack["problems"], [])
            for n, true in (("thigh", 106), ("shin", 116), ("upper", 110), ("lower", 116), ("trunk", 210)):
                self.assertAlmostEqual(pack["bones"][n], true, delta=16, msg=n)              # 2 % of the height
        self.assertTrue([n for n in pack["notes"] if "sizes" in n and "thigh" in n], pack["notes"])      # but it is said, for a hero who was meant otherwise

    def test_one_lone_piece_is_brought_back_unless_told_not_to(self):
        image = sample_hero.make(1024).image                       # the upper arm is 1.45 times too big
        one, kept = pic_cut.cut(image), pic_cut.cut(image, as_drawn=True)
        self.assertEqual([p.split(":")[0] for p in one["problems"]], ["upper"])
        self.assertIn("--as-drawn", one["problems"][0])
        self.assertAlmostEqual(kept["bones"]["upper"] / one["bones"]["upper"], 1.42, delta=0.08)
        self.assertEqual(kept["problems"], [])

    def test_every_piece_as_large_as_its_place(self):
        pack = pic_cut.cut(filled(), ink_hero.ORDERED)
        self.assertEqual([p for p in pack["problems"] if p.startswith("picture: ") and "same scale" in p], pack["problems"])
        self.assertEqual(len(pack["problems"]), 1)
        b = pack["bones"]
        self.assertLess(pack["pieces"]["hand"]["size"][1], b["thigh"] * 1.5)
        self.assertLess(b["thigh"] + b["shin"], pack["height"] * 0.5)          # a stout body, as the words say

    def test_a_piece_made_again_gets_the_size_it_had(self):
        raw, foot = os.path.join(self.box.name, "raw.png"), os.path.join(self.box.name, "foot.png")
        BRAM.image.save(raw)
        self.assertEqual(run("cut", raw, "--out", self.at)[0], 0)
        ink_hero.sheet(only="foot").image.crop((1152, 690, 1536, 1360)).resize((768, 1340), Image.LANCZOS).save(foot)      # twice as large
        code, text = run("cut", foot, "--only", "foot", "--out", self.at)
        self.assertEqual(code, 0, text)
        self.assertAlmostEqual(self.pack()["pieces"]["foot"]["size"][0], 217, delta=5)
        self.assertAlmostEqual(self.pack()["bones"]["ankle"], 55, delta=8)

    def pack(self):
        with open(os.path.join(self.at, "pack.json"), encoding="utf-8") as f:
            return json.load(f)

    def test_a_size_set_by_hand(self):
        raw = os.path.join(self.box.name, "raw.png")
        BRAM.image.save(raw)
        run("cut", raw, "--out", self.at)
        old = self.pack()
        code, text = run("joint", self.at, "foot.size=1.5", "head.size=0.8")
        self.assertEqual(code, 0, text)
        new = self.pack()
        for n, k in (("foot", 1.5), ("head", 0.8), ("hand", 1.0)):
            for i in (0, 1):
                self.assertAlmostEqual(new["pieces"][n]["size"][i], old["pieces"][n]["size"][i] * k, delta=4)
        for i in (0, 1):                                            # the beard still sits on the smaller chin
            self.assertAlmostEqual(new["pieces"]["beard"]["at"][i], old["pieces"]["beard"]["at"][i] * 0.8, delta=1)


class Words(unittest.TestCase):
    def test_the_body_comes_from_the_words(self):
        for who, build in (("a stout bell smith", "stout"), ("a burly dwarf with a hammer", "stout"), ("a tall thin clock maker", "lanky"), ("a young courier", "usual"), ("she stands behind the thinking stone", "usual")):
            self.assertEqual(pic_body.build_of(who), build, who)
        for heads in (3, 4.5, 6, 7.5):
            for build in pic_body.BUILDS:
                s = pic_body.shares(heads, build)
                self.assertAlmostEqual(s["head"] + s["trunk"] + s["thigh"] + s["shin"] + pic_body.ANKLE * s["foot"], 1, delta=0.02, msg=(heads, build))

    def test_the_order_fits_the_body(self):
        stout, usual = pic_order.order("a stout bell smith", heads=4), pic_order.order("a courier")
        self.assertIn("legs (half of the height)", pic_order.whole(usual))
        self.assertIn("a leg piece is about a quarter of his height", pic_order.pieces(usual))
        for text in (pic_order.whole(stout), pic_order.pieces(stout)):
            for never in ("long legs", "half of the height", "a quarter of his height"):
                self.assertNotIn(never, text)
        self.assertIn("short sturdy legs", pic_order.whole(stout))
        self.assertIn("NOT all pieces as large as their place", pic_order.pieces(stout))


if __name__ == "__main__":
    unittest.main()
