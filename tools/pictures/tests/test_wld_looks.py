"""What a judge saw on the first pictures and shall never see again: stones in the air, smears before the eye, stilts on nothing, kinds of ground that are missing, the same tree twice."""
import json
import os
import sys
import tempfile
import unittest

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import place  # noqa: E402
import wld_stone  # noqa: E402
import wld_check  # noqa: E402
import wld_ground  # noqa: E402
import wld_land  # noqa: E402
import wld_pack  # noqa: E402
import wld_read  # noqa: E402
import wld_things  # noqa: E402

LITTLE = """
name: A yard
seed: 5
stone: blue
ground: grass
grass: none
thing hut: kind=house high=300 wide=300 stilts=0.24
thing bush: kind=bush high=90 wide=150
thing reeds: kind=reeds high=120 wide=100
thing keg: kind=barrel high=80
"""

LEVEL = """
wide: 3000
ground: 0 0 stone, 900 0 grass, 3000 0
thing: reeds 300
thing: reeds 700
thing: keg 900
thing: keg 1200
"""


def rng(n=1):
    return np.random.default_rng(n)


def loose(cover, least=60):
    """Pieces of a picture that hang in the air: how many px each has that is not joined to the row of the feet."""
    im = Image.fromarray(np.where(cover > 0.5, 255, 0).astype(np.uint8)).convert("L").filter(ImageFilter.MaxFilter(5))          # a joint between two stones is no air
    low = np.nonzero(np.asarray(im).any(1))[0][-1]
    for x in range(im.width):
        for y in range(low - 60, low + 1):
            if im.getpixel((x, y)) == 255:
                ImageDraw.floodfill(im, (x, y), 100)
    out = []
    while True:
        ys, xs = np.nonzero(np.asarray(im) == 255)
        if not len(ys):
            return [n for n in out if n > least]
        ImageDraw.floodfill(im, (int(xs[0]), int(ys[0])), 50)
        n = int((np.asarray(im) == 50).sum())
        ImageDraw.floodfill(im, (int(xs[0]), int(ys[0])), 0)
        out.append(n)


class Built(unittest.TestCase):
    def test_no_stone_of_a_gate_hangs_in_the_air(self):
        bad = np.zeros((200, 200), np.float32)
        bad[150:, 20:180] = 1
        bad[40:60, 80:120] = 1
        self.assertEqual(loose(bad), [24 * 44], "the rule can be red")
        for seed in (1, 2, 3, 4):
            pic, _ = wld_stone.arch(rng(seed), 300, 320, "blue", 0.0)
            self.assertEqual(loose(pic[..., 4]), [], "seed %d" % seed)

    def test_the_stilts_of_a_house_go_deeper_than_its_foot(self):
        t = wld_things.paint("house", {"high": 300, "wide": 300, "stilts": 0.24}, rng())
        self.assertGreater(len(t.posts), 3)
        for x, y in t.posts:
            self.assertGreater(y, 60)
            self.assertIsInstance(x, int)
            col = t.pic[t.foot[1] + 20:t.foot[1] + 50, max(0, t.foot[0] + x - 8):t.foot[0] + x + 9, 4]
            self.assertGreater(col.max(), 0.6, "there is wood where the list says so: %d" % x)

    def test_a_stone_that_is_too_colourful_is_told(self):
        with tempfile.TemporaryDirectory() as d:
            page = np.zeros((100, 400, 4), np.uint8)
            page[..., 3] = 255
            page[:, :300, :3] = (90, 110, 110)
            page[:, 300:, :3] = (60, 160, 70)
            Image.fromarray(page).save(os.path.join(d, "t.webp"), lossless=True)
            props = [{"id": n, "kind": k, "file": "t.webp", "box": [i * 100, 0, 100, 100]} for i, (n, k) in enumerate([("bush", "bush"), ("tree", "tree"), ("lamp", "lamp"), ("stone", "rock")])]
            self.assertEqual([i for i, _ in wld_check.loud(d, props)], ["stone"])
            props[3]["box"] = [200, 0, 100, 100]
            self.assertEqual(wld_check.loud(d, props), [])


class Land(unittest.TestCase):
    def test_what_stands_before_the_eye_is_a_clear_dark_shape(self):
        for kind in ("reeds", "fern"):
            pic, more = wld_land.strip("near", rng(), {"kind": kind})
            a = pic[..., 4]
            solid = np.asarray(Image.fromarray(((a > 0.9) * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(17))) > 0
            self.assertLess(((a > 0.1) & ~solid).sum() / (a > 0.05).sum(), 0.05, "%s: no veils, all belongs to a whole leaf (the first pictures had 0.13 to 0.16)" % kind)
            self.assertEqual(len(more["clumps"]), 2)
            free = np.ones(a.shape[1], bool)
            for x, half, _ in more["clumps"]:
                free[(np.arange(int(x - half), int(x + half))) % a.shape[1]] = False
            self.assertGreater(free.mean(), 0.4)
            self.assertLess(a[:, free].max(), 0.1, "%s: between the clumps there is nothing" % kind)
            self.assertLess(float(pic[..., 3][a > 0.8].mean()), 0.15, "and it is dark")

    def test_the_reeds_sink_into_the_mist(self):
        pic, _ = wld_land.strip("reeds", rng(), {"beds": 4})
        rows = pic[..., 4].max(1)
        self.assertLess(rows[-4:].max(), 0.05)
        self.assertLess(np.abs(np.diff(rows[-44:])).max(), 0.10, "without an edge")


class Ground(unittest.TestCase):
    def test_the_earth_ends_calm_and_goes_on_at_its_own_start(self):
        pic = wld_ground.depth("brown", rng())
        self.assertEqual(pic.shape[0], wld_ground.DEEP)
        self.assertLess(float(pic[-4:, :, :3].std(1).max()), 0.01, "its last row is one colour: the game goes on with it")
        self.assertLess(wld_check.seam(pic[..., [0, 1, 2, 4]]), 3.0)
        self.assertGreater(float(pic[8:40, :, 3].mean()), float(pic[300:, :, 3].mean()) + 0.1, "light above, dark below")

    def test_every_kind_has_two_ends(self):
        kinds = ["grass", "wood", "stone"]
        strips = [wld_ground.edge(k, rng(), "brown", ("daisy",), "gray") for k in kinds]
        parts = wld_ground.ends(kinds, strips, "brown", lambda *w: rng(len(w[0])), "gray")
        for k in kinds:
            for side in ("left", "right"):
                a = parts["cap_%s_%s" % (k, side)][..., 4]
                out = a[wld_ground.LINE - 4:wld_ground.LINE + 40, :8] if side == "left" else a[wld_ground.LINE - 4:wld_ground.LINE + 40, -8:]
                self.assertLess(out.mean(), 0.5, "%s %s: outside there is air" % (k, side))
        self.assertIn("face_earth_left", parts)


class Text(unittest.TestCase):
    def test_the_colour_of_stone_is_a_word(self):
        with tempfile.TemporaryDirectory() as d:
            path = os.path.join(d, "place.txt")
            for line, want, told in (("stone: warm\n", "warm", 0), ("stone: pink\n", None, 1), ("", "gray", 0), ("hour: night\n", "blue", 0)):
                with open(path, "w") as f:
                    f.write("name: x\nlayer hills: tone=blue\nground: stone\n" + line)
                t = wld_read.read(path)
                self.assertEqual(len(t.told), told, line)
                if want:
                    self.assertEqual(t.stone, want, line)


    def test_a_number_that_does_not_go_is_told_and_held(self):
        with tempfile.TemporaryDirectory() as d:
            path = os.path.join(d, "place.txt")
            with open(path, "w") as f:
                f.write("name: x\nlayer hills: tone=blue\nthing hut: kind=house stilts=70 high=9000\n")
            t = wld_read.read(path)
            self.assertEqual(len(t.told), 2)
            self.assertIn("line 3: stilts=70", t.told[0])
            self.assertEqual((t.things["hut"][1]["stilts"], t.things["hut"][1]["high"]), (0.4, 2000))


class Whole(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.dir = tempfile.TemporaryDirectory()
        cls.at = os.path.join(cls.dir.name, "yard")
        os.makedirs(cls.at)
        for name, text in (("place.txt", LITTLE), ("level.txt", LEVEL)):
            with open(os.path.join(cls.at, name), "w") as f:
                f.write(text)
        cls.got = wld_pack.make(os.path.join(cls.at, "place.txt"), None, lambda t: None)
        with open(os.path.join(cls.at, "place.json")) as f:
            cls.js = json.load(f)

    @classmethod
    def tearDownClass(cls):
        cls.dir.cleanup()

    def test_a_ground_that_only_the_level_names_is_painted_too(self):
        self.assertEqual(self.js["ground"]["strips"], ["grass", "stone"])
        told = [t for t in self.got["told"] if "stone" in t]
        self.assertEqual(len(told), 1)
        self.assertIn("ground: grass stone", told[0])

    def test_what_stands_twice_has_a_second_shape(self):
        by = {p["id"]: p for p in self.js["props"]}
        self.assertIn("reeds~2", by)
        self.assertNotIn("keg~2", by, "a barrel looks like a barrel")
        self.assertNotEqual(by["reeds"]["box"][2:], by["reeds~2"]["box"][2:])
        self.assertTrue(by["hut"]["posts"])

    def test_the_ends_are_on_their_page(self):
        ends = self.js["ground"]["ends"]
        with Image.open(os.path.join(self.at, ends["file"])) as im:
            for name, (x, y, w, h) in ends["parts"].items():
                self.assertTrue(0 <= x and x + w <= im.width and 0 <= y and y + h <= im.height, name)
        for name in ("cap_grass_left", "cap_stone_right", "face_stone_left", "find_0"):
            self.assertIn(name, ends["parts"])


class Doors(unittest.TestCase):
    def test_outside_of_a_game_it_says_to_copy_the_folder(self):
        with tempfile.TemporaryDirectory() as d:
            self.assertIn("copy the folder", place._open_it(os.path.join(d, "yard")))
            with open(os.path.join(d, "project.godot"), "w") as f:
                f.write("")
            os.makedirs(os.path.join(d, "art", "yard"))
            said = place._open_it(os.path.join(d, "art", "yard"))
            self.assertIn('res://art/yard', said)
            self.assertNotIn("copy the folder", said)


if __name__ == "__main__":
    unittest.main()
