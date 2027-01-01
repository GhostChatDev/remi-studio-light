"""The commands, as an agent that knows nothing calls them: each answer ends with "next: ...", every refusal says what to do, and the place is right."""
import contextlib
import io
import json
import os
import shutil
import sys
import tempfile
import unittest

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, ".."), os.path.join(HERE, "place")]
import faults  # noqa: E402
import place  # noqa: E402
import plc_ground  # noqa: E402
import plc_order  # noqa: E402
import quick  # noqa: E402

SIZES = [(plc_order, "VIEW", (960, 540)), (plc_ground, "TILE", 512), (plc_ground, "DEEP", 100), (plc_ground, "LIP", 28)]      # half as large, a fourth of the time
USUAL = [getattr(m, name) for m, name, _ in SIZES]


def setUpModule():
    for m, name, half in SIZES:
        setattr(m, name, half)


def tearDownModule():
    for (m, name, _), full in zip(SIZES, USUAL):
        setattr(m, name, full)


def run(*words):
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        try:
            code = place.main([str(w) for w in words])
        except SystemExit as e:
            code = e.code
    return code, out.getvalue()


def size(*path):
    with Image.open(os.path.join(*path)) as im:
        return im.size


class Place(unittest.TestCase):
    def setUp(self):
        box = tempfile.TemporaryDirectory()
        self.addCleanup(box.cleanup)
        self.at = os.path.join(box.name, "ford")

    def led(self, *words, code=0):
        got, text = run(*words)
        self.assertEqual(got, code, text)
        self.assertTrue(text.strip().split("\n")[-1].startswith("next: "), text)
        if code:
            self.assertIn("cannot do it: ", text)
        return text

    def order(self, *more):
        return self.led("order", "--what", "a river ford", "--props", ", ".join("%s rock" % n for n in "abcdefgh"), "--out", self.at, *more)

    def test_order_prints_all_seven_and_keeps_them(self):
        t = self.order()
        self.assertEqual([t.count("=== PICTURE %d: %s ===" % (i + 1, n)) for i, n in enumerate(plc_order.PICTURES)], [1] * 7)
        self.assertIn("make %s/raw/sky.png" % self.at, t)
        self.assertTrue(os.path.isfile(os.path.join(self.at, "raw", ".gdignore")))
        self.assertIn("far_2.png", self.led("order", "--more", "far", "--out", self.at))
        self.assertIn("Important: no gradient.", self.led("order", "--again", "trees", "--why", "no gradient", "--out", self.at))

    def test_every_refusal_says_what_to_do(self):
        self.led("order", code=1)
        self.led("check", self.at, code=1)
        self.led("cut", self.at, code=1)
        self.led("order", "--again", "trees", "--out", self.at, code=1)
        self.order()
        self.led("check", self.at, code=1)
        self.assertIn("order --again sky", self.led("cut", self.at, code=1))
        self.led("order", "--more", "ground", "--out", self.at, code=1)
        self.led("order", "--again", "props_2", "--out", self.at, code=1)
        self.led("order", "--again", "tress", "--out", self.at, code=1)
        self.led("set", self.at, "rock.tall=big", code=1)
        self.led("set", self.at, "rick.tall=1", code=1)
        quick.write(self.at, ["sky", "far"])
        self.led("cut", self.at, "--pixel", "5000", code=1)
        self.led("cut", self.at, "--colours", "3", code=1)
        with open(os.path.join(self.at, "raw", "far.png"), "wb") as f:
            f.write(b"no picture")
        self.assertIn("order --again far", self.led("cut", self.at, code=1))
        self.assertIn("order --again far", self.led("check", self.at, code=1))
        self.led()

    def test_check_tells_the_grave_thing_first(self):
        self.order()
        quick.write(self.at, ["sky", "trees", "middle"], spoil={"trees": faults.other_side, "middle": faults.framed})
        t = self.led("check", self.at)
        self.assertIn("sky: good", t)
        self.assertIn("MAKE AGAIN: trees: it is lit on the right", t)
        self.assertIn("order --again far", t.replace("order --again trees --why", "order --again far"))
        self.assertLess(t.index("MAKE AGAIN"), t.index("to know: middle"))

    def test_the_light_may_come_from_the_right(self):
        self.order("--light", "right")
        quick.write(self.at, ["sky", "middle", "trees"], "right")
        t = self.led("check", self.at)
        self.assertEqual([n for n in ("sky", "middle", "trees") if n + ": good" in t], ["sky", "middle", "trees"], t)

    def test_check_looks_at_things_and_bands_too(self):
        self.order()
        quick.write(self.at, ["sky", "props", "ground"], spoil={"props": faults.touching, "ground": lambda p: p.crop((0, 0, 960, 395))})
        t = self.led("check", self.at)
        self.assertIn("touch each other", t)
        self.assertIn("MAKE AGAIN: ground: I find 3 bands", t)

    def test_eight_more_things_and_a_sky_that_changes(self):
        self.order()
        t = self.led("order", "--more", "props", "--props", ", ".join("%s stump" % n for n in "abcdefgh"), "--out", self.at)
        self.assertIn("props_2.png", t)
        self.assertIn("order --again props_2", self.led("order", "--more", "props", "--out", self.at, code=1))       # one after the other
        quick.write(self.at, ["sky", "far", "props"])
        for n in ("sky", "props"):
            shutil.copy(os.path.join(self.at, "raw", n + ".png"), os.path.join(self.at, "raw", n + "_2.png"))
        self.led("set", self.at, "stump.tall=0.7")
        self.assertIn("props_2: good", self.led("check", self.at))
        self.led("cut", self.at)
        with open(os.path.join(self.at, "place.json"), encoding="utf-8") as f:
            js = json.load(f)
        self.assertEqual([p["id"] for p in js["props"]][7:10], ["rock_8", "stump", "stump_2"])
        self.assertEqual(len(js["props"]), 16)
        self.assertTrue(0 < js["layers"][0]["depth"] < 0.1)                                  # a long sky goes by, very slowly
        self.assertGreater(sum(size(self.at, f)[0] for f in js["layers"][0]["files"]), 1300)
        for p in js["props"]:
            wide, high = size(self.at, p["file"])
            self.assertTrue(p["box"][0] + p["box"][2] <= wide and p["box"][1] + p["box"][3] <= high)

    def test_the_whole_place(self):
        self.order()
        quick.write(self.at, plc_order.PICTURES, spoil={"far": faults.wrong_end, "trees": faults.wrong_end})
        self.led("set", self.at, "rock.tall=1.5", "rock.sway=0.4")
        t = self.led("cut", self.at, "--name", "The ford")
        self.assertNotIn("MAKE AGAIN", t)
        with open(os.path.join(self.at, "place.json"), encoding="utf-8") as f:
            js = json.load(f)
        self.assertEqual(set(js), {"format", "name", "view", "size", "horizon", "light", "haze", "layers", "ground", "props", "told"})
        self.assertEqual((js["format"], js["name"], js["view"], js["size"]), (1, "The ford", [960, 540], [2880, 540]))
        self.assertEqual([(e["id"], e["depth"], e["loop"]) for e in js["layers"]], [("sky", 0.0, True), ("far", 0.15, True), ("middle", 0.35, True), ("trees", 0.6, True), ("near", 1.35, True)])
        self.assertLess(js["light"]["from"][0], 0)
        self.assertRegex(js["light"]["colour"] + js["light"]["shade"] + js["haze"], "^[0-9a-f]{18}$")
        self.assertTrue(200 < js["horizon"] < 330, js["horizon"])
        for e in js["layers"]:
            sizes = [size(self.at, f) for f in e["files"]]
            self.assertEqual({h for _, h in sizes}, {sizes[0][1]})
            self.assertEqual(e["y"] + sizes[0][1], 540, e["id"])                              # every layer goes down to the lower border
        self.assertEqual(js["layers"][0]["y"], 0)
        self.assertGreaterEqual(size(self.at, "sky_0.png")[0], 960)
        self.assertEqual(sorted(js["ground"]), ["fill", "lip_px", "side", "steep", "top"])
        self.assertEqual(len(js["props"]), 8)
        rock = next(p for p in js["props"] if p["id"] == "rock")
        self.assertEqual(rock["sway"], 0.4)
        for f in os.listdir(self.at):
            if f.endswith(".png"):
                self.assertLessEqual(max(size(self.at, f)), 2048, f)
        self.assertEqual(size(self.at, "look.jpg"), (1440, 270))
        # And small, in few colours.
        self.led("cut", self.at, "--pixel", "135", "--colours", "40")
        small = os.path.join(self.at, "pixel_135")
        with open(os.path.join(small, "place.json"), encoding="utf-8") as f:
            px = json.load(f)
        self.assertEqual((px["view"], px["size"]), ([240, 135], [720, 135]))
        colours = set()
        for f in os.listdir(small):
            if f.endswith(".png") and f != "look.png":
                with Image.open(os.path.join(small, f)) as im:
                    a = np.asarray(im.convert("RGBA"))
                self.assertTrue(set(np.unique(a[..., 3])) <= {0, 255}, f)
                colours |= {tuple(c) for c in a[a[..., 3] > 0][:, :3]}
        self.assertLessEqual(len(colours), 40)
        with open(os.path.join(small, "place.gd"), encoding="utf-8") as f:
            script = f.read()
        self.assertIn('"picture": [240, 135]', script)
        self.assertIn('"actors": true', script)


if __name__ == "__main__":
    unittest.main()
