import json
import os
import sys
import tempfile
import unittest

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import mtr_brush as B         # noqa: E402
import mtr_make as M          # noqa: E402

PARTS = ("blade", "skin", "grown", "bit", "lump", "sprout")


class Brush(unittest.TestCase):
    def test_noise_closes_up(self):
        x = np.linspace(0, 4, 9)
        y = np.full(9, 1.3)
        self.assertTrue(np.allclose(B.noise(x, y, 5, 4), B.noise(x + 4, y, 5, 4)))
        self.assertFalse(np.allclose(B.noise(x, y, 5), B.noise(x + 4, y, 5)))

    def test_cracks_make_whole_pieces_of_unlike_size(self):
        p = B.Pic(120, 120, 1, 1)
        inside = (np.hypot(p.x - 60, p.y - 60) < 50).astype(float)
        part = B.cracked(p, inside, 9, np.random.default_rng(1), bow=6)
        size = np.bincount(part[part >= 0])
        self.assertTrue(((part >= 0) == (inside > 0.5)).all(), "all of it belongs to a piece, and nothing else")
        self.assertTrue(7 <= len(size) <= 13, len(size))
        self.assertGreater(size.max(), 1.8 * size.min(), "no tiles of one size")


class Make(unittest.TestCase):
    def test_every_matter_has_all_its_painters(self):
        for name in M.SIX:
            got = M.painters(name)
            for part in PARTS:
                self.assertIn(part, got, f"{name}: {part}")

    def test_a_small_one_of_ones_own(self):
        with tempfile.TemporaryDirectory() as t:
            code = M.main(["mist", "--like", "wind", "--size", "128", "--tones", "#202030 #505070 #9090b0 #d0d0e0 #ffffff", "--seed", "9", "--out", t, "--look", os.path.join(t, "look.png")])
            self.assertEqual(code, 0)
            row = json.load(open(os.path.join(t, "mist.json")))
            self.assertEqual((row["like"], row["seed"], row["tones"][0]), ("wind", 9, "#202030"))
            sheet = Image.open(os.path.join(t, "mist.webp"))
            self.assertEqual(list(sheet.size), row["sheet"])
            x, y, w, h = row["blade"][0]
            self.assertEqual((w, h), (128, 44))
            self.assertGreater(np.asarray(sheet.convert("RGBA").crop((x, y, x + w, y + h)))[..., 3].max(), 200)
            self.assertEqual(Image.open(os.path.join(t, "mist_skin.webp")).size, (64, 32))
            self.assertTrue(os.path.exists(os.path.join(t, "look.png")))

    def test_the_same_words_paint_the_same(self):
        t = [B.rgb(c) for c in M.SIX["ice"].split()]
        a, b = (B.Pic(512, 176, 0.25, 1) for _ in range(2))
        M.painters("ice")["blade"](a, t, 1, 4)
        M.painters("ice")["blade"](b, t, 1, 4)
        self.assertTrue((a.col == b.col).all())

    def test_own_painters(self):
        with tempfile.TemporaryDirectory() as t:
            file = os.path.join(t, "own.py")
            with open(file, "w") as f:
                f.write("def blade(pic, tones, k, seed):\n    pic.lay((abs(pic.y - 88) < 9).astype(float), tones[2])\n")
            got = M.painters("earth", file)
            self.assertEqual(got["blade"].__module__, "own_matter")
            self.assertEqual(got["skin"].__name__, "earth_skin")

    def test_wrong_words_are_told(self):
        for words in (["cheese"], ["Ice"], ["ice", "--tones", "#123"], ["ice", "--size", "100"]):
            self.assertEqual(M.main([*words, "--out", "/nonexistent"]), 2, words)


if __name__ == "__main__":
    unittest.main()
