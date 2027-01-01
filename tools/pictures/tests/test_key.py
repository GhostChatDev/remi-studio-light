"""The key: clean edges, no pink, thin things stay. The truth is known, because the sample is painted by code."""
import os
import sys
import unittest

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
import ink_hero
import pic_key
import sample_hero


def edge_of(true):
    return pic_key.grow(true > 0.01, 3) & ~pic_key.grow(true > 0.99, -3)


def judge(sheet):
    """(mean difference of alpha on the edges, elsewhere, share of visible edge pixels with the key's tint)"""
    out = pic_key.clear_key(sheet.image)
    a = out.rgba[..., 3] / 255.0
    edge = edge_of(sheet.alpha)
    rgb = out.rgba[..., :3].astype(float)
    left = (pic_key.tint(rgb, out.key) > 40) & (a > 0.06) & edge
    gap = np.abs(a - sheet.alpha)
    return gap[edge].mean(), gap[~edge].mean(), left.sum() / max((edge & (a > 0.06)).sum(), 1), out


class Key(unittest.TestCase):
    def good(self, sheet, edge=0.05, pink=0.002):
        e, rest, left, out = judge(sheet)
        self.assertLess(e, edge)
        self.assertLess(rest, 0.002)
        self.assertLessEqual(left, pink)
        return out

    def test_the_usual_sheet(self):
        self.assertEqual(self.good(sample_hero.make(1024)).key, "pink")

    def test_thin_sword_and_strands(self):
        sheet = sample_hero.make(1024, strands=True, thin=True)
        out = self.good(sheet, 0.06)
        thin = sheet.alpha > 0.9
        self.assertGreater((out.rgba[..., 3][thin] > 128).mean(), 0.995)

    def test_dark_and_pale_hero(self):
        for cloth in ("coal", "chalk"):
            self.good(sample_hero.make(1024, cloth=cloth))

    def test_purple_hero_on_green(self):
        self.assertEqual(self.good(sample_hero.make(1024, key=sample_hero.GREEN, cloth="plum")).key, "green")

    def colours(self, image, true, off, most, tint):
        """The colour of the visible edge against the true one: the middle and the worst twentieth, and how far its hue slips to the ground or away from it."""
        out = pic_key.clear_key(image)
        seen = edge_of(true[..., 3] / 255.0) & (out.rgba[..., 3] > 60) & (true[..., 3] > 60)
        gap = out.rgba[seen][:, :3].astype(float) - true[seen][:, :3]
        self.assertLess(np.median(np.abs(gap).max(1)), off)
        self.assertLess(np.percentile(np.abs(gap).max(1), 95), most)
        hue = ((gap[:, 0] + gap[:, 2]) / 2 - gap[:, 1]) * (1 if out.key == "pink" else -1)
        self.assertGreater(np.percentile(hue, 5), -tint, "it turned to the opposite of the ground")
        self.assertLess(np.percentile(hue, 95), tint, "it turned to the ground")

    def test_an_ink_line_keeps_its_colour(self):
        """A dark line round cloth of the opposite hue: on pink, green cloth must not turn the black line green; on green, red cloth not pink."""
        for ink in ((0, 0, 0), (28, 16, 24), (60, 40, 48), (24, 16, 14)):
            for ground, cloth in (((255, 0, 255), (84, 118, 52)), ((0, 255, 0), (170, 60, 120))):
                for wide in (3, 5, 9):                              # 1.5, 2.5 and 4.5 px in the picture
                    a = Image.new("RGBA", (600, 600))
                    d = ImageDraw.Draw(a)
                    d.ellipse([90, 90, 510, 510], fill=ink)
                    d.ellipse([90 + wide, 90 + wide, 510 - wide, 510 - wide], fill=cloth)
                    a = a.resize((300, 300), Image.LANCZOS)
                    im = Image.new("RGBA", a.size, ground)
                    im.alpha_composite(a)
                    with self.subTest(ink=ink, ground=ground, wide=wide):
                        self.colours(im.convert("RGB"), np.asarray(a), 30, 46, 36)

    def test_colours_of_a_whole_sheet(self):
        """Ink lines and soft paint in one test: what helps the one must not spoil the other."""
        sheet = ink_hero.sheet()
        self.colours(sheet.image, sheet.rgba, 4, 22, 18)
        for cloth, key in (("teal", sample_hero.PINK), ("coal", sample_hero.PINK), ("plum", sample_hero.GREEN)):
            sheet = sample_hero.make(1024, cloth=cloth, key=key)
            with self.subTest(cloth=cloth):
                self.colours(sheet.image, sheet.rgba, 12, 36, 28)

    def test_strong_jpeg_and_halo(self):
        whole = sample_hero.standing(1024, halo=2.2, quality=70, noise=4)
        self.good(whole, 0.09, 0.004)

    def test_parts(self):
        m = np.zeros((9, 12), bool)
        m[1:4, 1:4] = m[4, 4] = m[6:8, 8:11] = True
        labels, boxes = pic_key.parts(m)
        self.assertEqual(boxes, [[1, 1, 5, 5, 10], [8, 6, 11, 8, 6]])
        self.assertEqual((labels == 2).sum(), 6)

    def test_turned_takes_the_points_along(self):
        a = np.zeros((40, 20, 4), np.uint8)
        a[5:8, 9:12] = 255
        out, (p,) = pic_key.turned(a, 90, [[10.5, 6.5]])
        ys, xs = np.nonzero(out[..., 3] > 128)
        self.assertAlmostEqual(xs.mean() + 0.5, p[0], delta=0.6)
        self.assertAlmostEqual(ys.mean() + 0.5, p[1], delta=0.6)


if __name__ == "__main__":
    unittest.main()
