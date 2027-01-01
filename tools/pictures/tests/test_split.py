"""Way B: the whole hero in one picture, cut along points that somebody read off with small mistakes."""
import json
import math
import os
import sys
import tempfile
import unittest

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
import ink_hero
import pic_check
import pic_doubt
import pic_key
import pic_split
import sample_hero
from test_hero import run

K = 0.8                                                          # px for a thousandth of the height, at 1000 px
WHOLE = sample_hero.standing(1000)


def points(miss=0, **more):
    """The true joints, each one wrong by up to so many px."""
    rng = np.random.default_rng(4)
    j = dict(WHOLE.joints)
    for n in ("tail", "scarf"):
        j[n + "_from"], j[n + "_to"] = ([float(v) for v in WHOLE.pieces[n][p]] for p in ("from", "to"))
    a, b = (np.array(WHOLE.pieces["weapon"][p]) for p in ("from", "to"))
    u = (b - a) / math.dist(a, b)
    j["guard"] = list(a + u * 60 * K + np.array([u[1], -u[0]]) * 48 * K)
    j = {n: [float(v) for v in np.array(p) + rng.uniform(-miss, miss, 2)] for n, p in j.items()}
    j.update(more)
    return j


def lies_on(pack, name, true, start):
    """How much of the true piece the cut one covers, and how much of it is his (both 0..1), laid on each other at the joint."""
    mine = pack["_pictures"][name][..., 3] > 127
    at = np.rint(np.array(pack["pieces"][name]["from"]) - start).astype(int)
    big = np.zeros((900, 900), bool), np.zeros((900, 900), bool)
    big[0][200:200 + mine.shape[0], 200:200 + mine.shape[1]] = mine
    big[1][200 + at[1]:200 + at[1] + true.shape[0], 200 + at[0]:200 + at[0] + true.shape[1]] = true[..., 3] > 127
    both = (big[0] & big[1]).sum()
    return both / big[1].sum(), both / big[0].sum()


class Split(unittest.TestCase):
    def check(self, pack, limbs=(0.92, 0.95), others=(0.87, 0.74)):
        true = sample_hero.pieces(K)
        for n in ("upper", "lower", "thigh", "shin", "trunk", "weapon", "scarf", "head"):
            cover, own = limbs if n in ("upper", "lower", "thigh", "shin") else others
            covered, his = lies_on(pack, n, true[n][0], true[n][1])
            self.assertGreater(covered, cover, "%s: a part of it is missing" % n)
            self.assertGreater(his, own, "%s: it took something of a neighbour" % n)

    def test_every_piece_is_whole(self):
        pack = pic_split.split(WHOLE.image, points())
        self.check(pack)
        self.assertEqual(pack["problems"] + pic_check.pack_problems(pack), [])
        self.assertEqual(pack["source"], "split")
        b = pack["bones"]
        for n, true in (("thigh", 242), ("shin", 238), ("upper", 150), ("lower", 142), ("trunk", 282)):
            self.assertAlmostEqual(b[n], true * K, delta=3, msg=n)

    def test_points_read_off_a_little_wrong(self):
        self.check(pic_split.split(WHOLE.image, points(7)), (0.88, 0.84), (0.82, 0.70))

    def test_what_was_hidden_has_his_own_colours(self):
        """The thigh behind the coat and the trunk behind the arm: near the true paint, and no hole."""
        pack, true = pic_split.split(WHOLE.image, points()), sample_hero.pieces(K)
        for n, places in (("thigh", [(0, 0), (-20, 10), (20, 20)]), ("trunk", [(-20, -170), (-30, -130), (-20, -60)])):
            for dx, dy in places:
                x, y = (int(v) for v in np.array(pack["pieces"][n]["from"]) + (dx, dy))
                tx, ty = (int(v) for v in np.array(true[n][1]) + (dx, dy))
                got, want = pack["_pictures"][n][y - 4:y + 5, x - 4:x + 5], true[n][0][ty - 4:ty + 5, tx - 4:tx + 5]
                self.assertTrue((got[..., 3] == 255).all(), (n, dx, dy))
                self.assertLess(np.abs(got[..., :3].mean((0, 1)) - want[..., :3].mean((0, 1))).max(), 60, (n, dx, dy))

    def test_far_pieces_only_when_asked_and_seen(self):
        self.assertFalse([n for n in pic_split.split(WHOLE.image, points())["pieces"] if n.endswith("_f")])
        self.assertIn("shin_f", pic_split.split(WHOLE.image, points(), far=True)["pieces"])

    def test_a_hero_that_looks_left(self):
        flipped = {n: [WHOLE.image.width - p[0], p[1]] for n, p in points().items()}
        pack = pic_split.split(WHOLE.image.transpose(Image.FLIP_LEFT_RIGHT), dict(flipped, faces="left"))
        self.check(pack)

    def test_a_stout_hero_keeps_his_limbs(self):
        """The usual shapes would cut slivers out of him: how stout he is comes off the picture."""
        s, true = ink_hero.standing(cloth=False), ink_hero.pieces()
        pack = pic_split.split(s.image, s.joints)
        for n, least in (("hand", 0.93), ("lower", 0.93), ("upper", 0.93), ("shin", 0.93), ("trunk", 0.85), ("head", 0.9)):
            self.assertGreater(lies_on(pack, n, true[n][0], true[n][1])[0], least, n)

    def test_what_it_had_to_guess_is_told(self):
        """A cape, a beard, an arm across a stout body: a wreck with clean edges is the worst answer."""
        for cloth, names in ((True, ("trunk", "cape", "beard")), (False, ("trunk", "thigh"))):
            s = ink_hero.standing(cloth=cloth)
            told = pic_split.split(s.image, s.joints)["problems"]
            self.assertTrue(told and told[0].startswith("picture:") and "way A" in told[0] and "--have" in told[0], told)
            for n in names:
                self.assertIn(n + " ", told[0])
            self.assertEqual(any(t.startswith("beard:") and "neighbours" in t for t in told), cloth, told)
        notes = pic_split.split(WHOLE.image, points())["notes"]      # the usual body: said, but no reason to stop
        self.assertTrue(any("trunk 4" in n and "LOOK" in n for n in notes), notes)

    def test_from_a_wreck_to_way_a(self):
        """The commands lead on: the picture way B could not cut becomes the reference of way A, in the same folder."""
        with tempfile.TemporaryDirectory() as d:
            raw, at, s = os.path.join(d, "whole.png"), os.path.join(d, "hero"), ink_hero.standing()
            s.image.save(raw)
            os.makedirs(os.path.join(at, "raw"))
            with open(os.path.join(at, "raw", "joints.json"), "w", encoding="utf-8") as f:
                json.dump(s.joints, f)
            code, text = run("split", raw, "--out", at)
            self.assertIn("take way A", text.splitlines()[-1])
            self.assertIn("--have", text.splitlines()[-1])
            code, text = run("order", "--who", "a stout bell smith", "--weapon", "long hammer", "--cloth", "beard, cape", "--have", raw, "--out", at)
            self.assertEqual((code, "PICTURE 1" in text, "PICTURE 2" in text), (0, False, True), text)
            self.assertTrue(os.path.isfile(os.path.join(at, "raw", "ref.png")))
            sheet = os.path.join(d, "pieces.png")
            ink_hero.sheet().image.save(sheet)
            code, text = run("cut", sheet, "--out", at)
            self.assertIn("no problem", text)
            with open(os.path.join(at, "pack.json"), encoding="utf-8") as f:
                pack = json.load(f)
            self.assertEqual((pack["source"], pack["pieces"]["beard"]["hangs"], sorted(pack["pieces"])), ("pieces", "head", sorted(ink_hero.ORDER)))

    def test_a_thin_strip_on_a_piece(self):
        clean = ink_hero.pieces()["lower"][0]
        torn = np.pad(clean, ((0, 0), (0, 60), (0, 0)))
        torn[60:65, clean.shape[1] // 2:] = (90, 60, 40, 255)
        self.assertLess(pic_doubt.sliver(clean), 0.01)
        for rgba, wrong in ((clean, False), (torn, True)):
            self.assertEqual(["strip" in t for t in pic_doubt.judge({}, {}, {"lower": pic_doubt.sliver(rgba)}, False)[0]], [True] * wrong)

    def test_the_commands(self):
        with tempfile.TemporaryDirectory() as d:
            raw, at = os.path.join(d, "whole.png"), os.path.join(d, "hero")
            WHOLE.image.save(raw)
            code, text = run("split", raw, "--out", at)
            self.assertEqual((code, "next: " in text and "grid" in text), (1, True))
            code, text = run("grid", raw, "--out", at)
            self.assertEqual(code, 0)
            self.assertIn("next: LOOK at", text)
            path = os.path.join(at, "raw", "joints.json")
            with open(path, encoding="utf-8") as f:
                self.assertLessEqual(set(pic_split.NEEDED), set(json.load(f)))
            with open(path, "w", encoding="utf-8") as f:
                json.dump(points(2), f)
            self.assertEqual(run("points", raw, "--out", at, "--zoom", "480,600")[0], 0)
            with Image.open(os.path.join(at, "raw", "grid.png")) as grid:
                self.assertGreater(max(grid.size), 1300)
            code, text = run("split", raw, "--out", at)
            self.assertEqual(code, 0, text)
            self.assertIn("11 pieces", text)
            self.assertIn("next: LOOK", text)


if __name__ == "__main__":
    unittest.main()
