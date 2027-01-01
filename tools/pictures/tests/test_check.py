"""The strict eyes: every single fault is found and named, and a good hero is left in peace."""
import os
import sys
import unittest

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
import pic_check
import pic_cut
import pic_key
import sample_hero

REF = pic_key.clear_key(sample_hero.standing(1024).image).rgba


def found(ref=None, order=None, **kw):
    kw.setdefault("usual", False)
    pack = pic_cut.cut(sample_hero.make(kw.pop("tall", 1024), **kw).image, order)
    return pack["problems"] + pic_check.pack_problems(pack, ref)


class Check(unittest.TestCase):
    def test_no_false_alarm(self):
        for kw in ({}, {"ref": REF}, dict(thin=True, strands=True), dict(cloth="coal"), dict(cloth="chalk"), dict(cloth="plum", key=sample_hero.GREEN, order={"key": "green"})):
            self.assertEqual(found(**kw), [], [k for k in kw if k != "ref"])

    def test_each_fault_is_named(self):
        """fault, piece, a word that must stand in the answer"""
        for fault, piece, word in (("missing", "lower", "missing"), ("doubled", "foot", "twice"), ("cut_off", "scarf", "cut off"), ("hole", "trunk", "hole"), ("hole", "coat", "hole"),
                                   ("tinted", "thigh", "colours"), ("tinted", "trunk", "colours"), ("rough", "shin", "ragged"), ("rough", "trunk", "ragged"), ("pinkish", "shin", "pink"),
                                   ("flipped", "foot", "faces left"), ("flipped", "head", "faces left"), ("shadow", "ground", "shadows"), ("gradient", "ground", "not flat")):
            told = found(**{fault: piece})
            self.assertTrue([p for p in told if p.startswith(piece + ":") and word in p], (fault, piece, told))
            self.assertTrue(all("Ask" in p or "ask" in p or "hero.py joint" in p for p in told), told)

    def test_a_small_difference_of_colour_needs_the_reference(self):
        self.assertTrue([p for p in found(ref=REF, tinted="foot") if p.startswith("foot: its colours")])

    def test_the_whole_hero_looks_left(self):
        told = found(flipped=[n for n in sample_hero.ORDER])
        self.assertEqual([p[:28] for p in told], ["picture: the hero faces left"], told)

    def test_too_small(self):
        self.assertTrue([p for p in found(tall=512) if p.startswith("picture: too small")])

    def test_wrong_ground_colour(self):
        told = found(key=(210, 205, 190))
        self.assertTrue([p for p in told if p.startswith("ground: it is not one flat")], told)

    def test_a_purple_hero_on_pink_is_sent_to_the_green_ground(self):
        pack = pic_cut.cut(sample_hero.make(1024, usual=False).image)
        pack["_pictures"]["trunk"][50:120, 20:50, :3] = (190, 60, 200)
        told = pic_check.pack_problems(pack)
        self.assertTrue([p for p in told if p.startswith("trunk:") and "--key green" in p], told)

    def test_a_joint_beside_the_piece(self):
        pack = pic_cut.cut(sample_hero.make(1024, usual=False).image)
        pack["pieces"]["shin"]["from"] = [2, 2]
        self.assertTrue([p for p in pic_check.pack_problems(pack) if p.startswith("shin: its joint `from`")])

    def test_a_sheet(self):
        a = np.zeros((60, 120, 4), np.uint8)
        a[10:58, 10:30] = a[10:58, 50:70] = (30, 60, 90, 255)
        sheet = {"clips": {"idle": {"loop": [[0, 0, 40, 60, 20, 58], [40, 0, 40, 60, 20, 58]]}}, "palette": ["1e3c5a"]}
        self.assertEqual(pic_check.sheet_problems(a, sheet), [])
        a[2, 45] = (30, 60, 90, 255)
        a[20:30, 12:18] = (250, 10, 250, 255)
        sheet["clips"]["run"] = {"loop": [[80, 0, 40, 60, 20, 58]]}
        told = " ".join(pic_check.sheet_problems(a, sheet))
        for word in ("idle loop 1: 6.2 % of it is still pink", "idle loop 2: 1 stray", "run loop 1: this frame is empty"):
            self.assertIn(word, told)


if __name__ == "__main__":
    unittest.main()
