"""The painter of places: its text, its strips, its things, its folder. Small seeds, so that the whole file stays under a minute."""
import json
import os
import sys
import tempfile
import unittest

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import place  # noqa: E402
import wld_brush as b  # noqa: E402
import wld_check  # noqa: E402
import wld_ground  # noqa: E402
import wld_land  # noqa: E402
import wld_pack  # noqa: E402
import wld_read  # noqa: E402
import wld_sky  # noqa: E402
import wld_things  # noqa: E402

SMALL = """
name: A corner
seed: 3
hour: dusk
light: right
sky: veil
ground: grass wood
grass: green
layer reeds: reed=gold beds=6
thing fern: kind=fern high=90
thing lamp: kind=lamp high=200
"""


def rng(n=1):
    return np.random.default_rng(n)


def size(folder, name):
    with Image.open(os.path.join(folder, name)) as im:
        return im.size


def raw(folder, name):
    with open(os.path.join(folder, name), "rb") as f:
        return f.read()


class Text(unittest.TestCase):
    def test_words_become_a_place(self):
        t = wld_read.read("", SMALL)
        self.assertEqual((t.name, t.seed, t.hour, t.light, t.told), ("A corner", 3, 20.0, "right", []))
        self.assertEqual([n for n, _ in t.layers], ["reeds"])
        self.assertEqual(t.things["lamp"], ("lamp", {"high": "200"}))

    def test_every_slip_is_told_with_its_line_and_nothing_stops(self):
        slips = [("huor: 12", 'nobody knows the word "huor". Did you mean "hour"?'), ("hour: soon", "is no number"), ("hour: 31", "goes from 0 to 24"), ("sky: towres", 'Did you mean "towers"?'), ("no colon here", "has no colon"),
                 ("layer hils: tone=blue", 'Did you mean "hills"?'), ("layer hills: tone=purple", "tone=purple is not known"), ("layer hills: depth=far", "is no number"), ("layer hills: hight=3", "knows no"),
                 ("thing x: kind=wilow", 'Did you mean "willow"?'), ("thing x: kind=willow higt=700", 'Did you mean "high"?'), ("thing x: kind=willow high=tall", "is no number"), ("thing x: kind=house roof=gold", "is not known"),
                 ("thing x: kind=bush bloom=pinkish", "is no colour"), ("weather: sunny", "It knows: clear")]
        for text, says in slips:
            with self.subTest(text):
                t = wld_read.read("", "# first line\n%s\nlayer reeds: beds=3" % text)
                self.assertEqual(len(t.told), 1, t.told)
                self.assertIn("line 2: ", t.told[0])
                self.assertIn(says, t.told[0])

    def test_each_part_may_have_its_own_luck(self):
        t = wld_read.read("", "layer hills: seed=4 tone=blue\nthing x: kind=rock seed=3")
        self.assertEqual((t.told, t.layers[0][1]["seed"], t.things["x"][1]["seed"]), ([], 4.0, "3"))

    def test_the_three_examples_have_no_slip(self):
        for name in ("meadow", "village", "tower"):
            self.assertEqual(wld_read.read(os.path.join(place.EXAMPLES, name, "place.txt")).told, [], name)

    def test_the_list_of_words_names_everything(self):
        words = wld_read.words()
        for w in list(wld_things.WORDS) + list(wld_land.NAMES) + list(wld_ground.KINDS) + list(wld_sky.KINDS) + list(wld_read.HEAD):
            self.assertIn(w, words)


class Paint(unittest.TestCase):
    def test_a_strip_goes_on_at_its_own_start(self):
        pic, _ = wld_land.strip("reeds", rng(), {"beds": "6"})
        self.assertEqual((pic.shape[1], pic.shape[2]), (2048, 5))
        self.assertLess(wld_check.seam(pic[..., [0, 1, 2, 4]]), 3.0)
        self.assertGreater(wld_check.seam(np.dstack([pic[:, 300:1500, :3], pic[:, 300:1500, 4]])), 3.0)         # the check can be red

    def test_the_line_on_which_feet_stand_is_covered_everywhere(self):
        for kind in wld_ground.KINDS:
            with self.subTest(kind):
                pic = wld_ground.edge(kind, rng())
                self.assertEqual(pic.shape, (wld_ground.HIGH, wld_ground.W, 5))
                self.assertGreater(pic[wld_ground.LINE + 6, :, 4].min(), 0.9)
                self.assertLess(pic[-1, :, 4].max(), 0.05)

    def test_the_earth_has_no_end(self):
        a = wld_ground.fill("brown", rng())
        rgba = np.dstack([a[..., :3], a[..., 4]])
        self.assertGreater(a[..., 4].min(), 0.99)
        self.assertLess(wld_check.seam(rgba), 3.0)
        self.assertLess(wld_check.seam(rgba.transpose(1, 0, 2)), 3.0)

    def test_the_sky_is_the_same_for_the_same_seed_and_another_for_another(self):
        one, two, three = (wld_sky.sky(rng(n), ["towers"], 0.3) for n in (4, 4, 5))
        self.assertTrue(np.array_equal(one, two))
        self.assertGreater(np.abs(one - three).mean(), 0.01)

    def test_every_thing_can_be_painted_stands_on_its_foot_and_is_lit_from_the_left(self):
        for kind in wld_things.WORDS:
            if kind in ("willow", "tree", "tower", "house"):                                                     # slow ones: smaller here
                given = {"high": "300", "wide": "300"}
            else:
                given = {}
            with self.subTest(kind):
                t = wld_things.paint(kind, given, rng(2))
                h, w = t.pic.shape[:2]
                self.assertTrue(0 < t.foot[0] < w and 0 < t.foot[1] <= h + 2, (t.foot, h, w))
                self.assertGreater((t.pic[..., 4] > 0.5).sum(), 800)
                self.assertTrue(0.05 < t.pic[..., 3][t.pic[..., 4] > 0.5].mean() < 0.95)

    def test_one_picture_serves_every_hour(self):
        pic = wld_things.paint("rock", {}, rng())
        day, night = (b.lit(pic.pic, wld_check.hour_at(h)) for h in (12, 0))
        on = pic.pic[..., 4] > 0.9
        self.assertGreater(day[on].mean(), night[on].mean() * 1.6)
        self.assertGreater(night[on][:, 2].mean(), night[on][:, 0].mean())                                        # the night is blue


class Folder(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.dir = tempfile.TemporaryDirectory()
        cls.at = os.path.join(cls.dir.name, "corner")
        os.makedirs(cls.at)
        with open(os.path.join(cls.at, "place.txt"), "w") as f:
            f.write(SMALL)
        cls.got = wld_pack.make(os.path.join(cls.at, "place.txt"), None, lambda t: None)

    @classmethod
    def tearDownClass(cls):
        cls.dir.cleanup()

    def js(self):
        with open(os.path.join(self.at, "place.json")) as f:
            return json.load(f)

    def test_all_that_place_json_names_is_there(self):
        js = self.js()
        files = [js["sky"]["file"], js["ground"]["file"], js["ground"]["fill"], js["grass"]["file"]] + [f for l in js["layers"] for f in l["files"]] + [p["file"] for p in js["props"]]
        for f in files:
            self.assertTrue(os.path.isfile(os.path.join(self.at, f)), f)
            self.assertTrue(os.path.isfile(os.path.join(self.at, f + ".import")), f)
            if f != "sky.webp":
                self.assertEqual(size(self.at, f.replace(".webp", "_light.webp")), size(self.at, f))
        self.assertEqual(js["light"]["side"], "right")
        self.assertEqual(js["memory_mb"], wld_pack.memory(self.at))
        self.assertTrue(next(p for p in js["props"] if p["id"] == "lamp")["lamps"])

    def test_no_two_things_lie_on_each_other(self):
        for sizes in ([(300, 200)] * 60, [(2000, 900), (1200, 700), (900, 700), (40, 40)]):
            at, tops = wld_pack.shelves(sizes)
            boxes = [(p, x, y, x + w, y + h) for (p, x, y), (w, h) in zip(at, sizes)]
            for i, a in enumerate(boxes):
                self.assertLessEqual(max(a[3], a[4]), wld_pack.SIDE)
                self.assertLessEqual(a[4], tops[a[0]])
                for c in boxes[:i]:
                    self.assertTrue(a[0] != c[0] or a[3] <= c[1] or c[3] <= a[1] or a[4] <= c[2] or c[4] <= a[2])

    def test_one_part_anew_leaves_the_others(self):
        before = {f: raw(self.at, f) for f in ("reeds.webp", "things_0.webp")}
        with open(os.path.join(self.at, "place.txt"), "w") as f:
            f.write(SMALL.replace("beds=6", "beds=9"))
        wld_pack.make(os.path.join(self.at, "place.txt"), "reeds", lambda t: None)
        self.assertNotEqual(raw(self.at, "reeds.webp"), before["reeds.webp"])
        self.assertEqual(raw(self.at, "things_0.webp"), before["things_0.webp"])
        self.assertEqual(len(self.js()["props"]), 2)

    def test_the_check_finds_what_was_spoiled(self):
        self.assertEqual(wld_check.look(self.at), [])
        self.assertEqual(wld_check.sheet(self.at).size[0], 2048)
        path = os.path.join(self.at, "earth.webp")
        whole = raw(self.at, "earth.webp")
        with Image.open(path) as im:
            a = np.asarray(im.convert("RGB")).copy()
        a[400:440, 400:440] = 255
        Image.fromarray(np.roll(a, 1, 0)[:, :900]).save(path, quality=95)
        told = " ".join(wld_check.look(self.at))
        self.assertIn("one spot in the earth", told)
        os.remove(path)
        with open(path, "wb") as f:
            f.write(whole)


class Own(unittest.TestCase):
    """Own pictures: after `cut` the folder has all that kit world wants."""

    def test_cut_writes_a_world(self):
        import contextlib
        import io
        sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "place"))
        import quick
        with tempfile.TemporaryDirectory() as d, contextlib.redirect_stdout(io.StringIO()):
            at = os.path.join(d, "ford")
            self.assertEqual(place.main(["order", "--what", "a ford", "--out", at]), 0)
            quick.write(at, ["sky", "far", "middle", "trees", "near", "ground", "props"])
            self.assertEqual(place.main(["cut", at]), 0)
            with open(os.path.join(at, "world.json")) as f:
                js = json.load(f)
            self.assertEqual(js["ground"]["strips"], ["grass", "path", "stone", "wood"])
            self.assertEqual(size(at, js["ground"]["file"]), (wld_ground.W, wld_ground.HIGH * 4))
            for f in ("brush.webp", "level.txt", "sky_0.png.import"):
                self.assertTrue(os.path.isfile(os.path.join(at, f)), f)


class Doors(unittest.TestCase):
    def test_new_then_no_overwriting_then_words(self):
        with tempfile.TemporaryDirectory() as d:
            at = os.path.join(d, "mine")
            self.assertEqual(place.main(["new", at, "--like", "village"]), 0)
            self.assertTrue(os.path.isfile(os.path.join(at, "level.txt")))
            for args in (["new", at], ["paint", os.path.join(d, "none")], ["sheet", at], ["paint", at, "--only", "moon"], ["new", os.path.join(d, "x"), "--like", "city"]):
                with self.assertRaises(SystemExit):
                    place.main(args)
        self.assertEqual(place.main(["words"]), 0)


if __name__ == "__main__":
    unittest.main()
