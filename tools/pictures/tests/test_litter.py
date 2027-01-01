"""What picture makers add though nobody asked: names and numbers under the pieces, lines and frames between them; and pieces that touch or are drawn bent."""
import os
import sys
import unittest

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
import ink_hero
import pic_check
import pic_cut
import pic_key
import pic_litter
import sample_hero
from pic_shape import Shape

CLEAN = pic_cut.cut(ink_hero.sheet().image, ink_hero.ORDERED)


class Litter(unittest.TestCase):
    def same(self, pack, names=ink_hero.ORDER):
        """The pieces are those of the clean sheet: nothing hangs on them, nothing was cut from them."""
        for n in names:
            for a, b in zip(pack["pieces"][n]["size"] + pack["pieces"][n]["from"], CLEAN["pieces"][n]["size"] + CLEAN["pieces"][n]["from"]):
                self.assertAlmostEqual(a, b, delta=3, msg=n)

    def test_letters_and_numbers_go_and_are_named(self):
        for labels in (True, "numbers"):
            pack = pic_cut.cut(ink_hero.sheet(labels=labels).image, ink_hero.ORDERED)
            self.assertTrue([n for n in pack["notes"] if "letters" in n and "no text" in n], (labels, pack["notes"]))
            self.assertEqual(pack["problems"] + pic_check.pack_problems(pack), [], labels)
            self.same(pack)

    def test_lines_and_frames_go_and_are_named(self):
        for lines in (True, "frames"):
            pack = pic_cut.cut(ink_hero.sheet(lines=lines).image, ink_hero.ORDERED)
            self.assertTrue([n for n in pack["notes"] if "lines" in n and "no frames" in n], (lines, pack["notes"]))
            self.assertEqual(pack["problems"] + pic_check.pack_problems(pack), [], lines)
            self.same(pack)

    def test_small_parts_of_a_hero_are_no_letters(self):
        self.assertFalse([n for n in CLEAN["notes"] if "letters" in n or "lines" in n])
        for kw in (dict(strands=True, thin=True), dict(cloth="chalk"), dict(cloth="coal")):
            keyed = pic_key.clear_key(sample_hero.make(1024, **kw).image)
            self.assertFalse(pic_litter.drop_lines(keyed.rgba), kw)
            self.assertEqual(pic_litter.letters(keyed.rgba, *pic_key.parts(keyed.rgba[..., 3] >= 90)), set(), kw)

    def test_two_pieces_that_touch(self):
        """One arm of two pieces is worse than none: both are asked for, and the sizes of the others stay."""
        pack = pic_cut.cut(ink_hero.sheet(touch=True).image, ink_hero.ORDERED)
        told = [p for p in pack["problems"] if "touches" in p]
        self.assertEqual(len(told), 1, pack["problems"])
        self.assertTrue("upper" in told[0] and "lower" in told[0] and "wide gap" in told[0], told)
        self.assertNotIn("upper", pack["pieces"])
        self.assertEqual({p.split(":")[0] for p in pack["problems"]}, {"upper", "lower"})
        self.same(pack, [n for n in ink_hero.ORDER if n not in ("upper", "lower")])

    def test_a_bent_limb(self):
        for bent, wrong in ((34, True), (20, True), (5, False)):
            pack = pic_cut.cut(ink_hero.sheet(bent=bent).image, ink_hero.ORDERED)
            self.assertEqual([p.split(":")[0] for p in pack["problems"]], ["shin"] if wrong else [], (bent, pack["problems"]))
            self.assertTrue(not wrong or "bent" in pack["problems"][0] and "straight" in pack["problems"][0])

    def test_a_stray_row_on_a_shoe_is_no_ankle(self):
        foot = np.pad(ink_hero.pieces()["foot"][0], ((8, 0), (0, 0), (0, 0)))
        clean = Shape(foot.copy(), "foot").start
        top = np.nonzero((foot[..., 3] > 127).any(1))[0][0]
        foot[top - 4:top, 72:74] = (30, 20, 20, 255)                # a lace loop, a scratch
        got = Shape(foot, "foot").start
        self.assertAlmostEqual(got[0], clean[0], delta=2)
        self.assertAlmostEqual(got[1], clean[1], delta=2)


if __name__ == "__main__":
    unittest.main()
