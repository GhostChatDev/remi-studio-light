import base64
import json
import os
import sys
import tempfile
import unittest
import zlib

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import pnt_make as K          # noqa: E402
from pnt_read import Told, read          # noqa: E402

SMALL = """name: Tilly
body: woman, slim
age: 20
skin: #c98a62
hair: short, #403030
shirt: #d0d0c0, sleeve 1.2
trousers: #405060
boots: #503020, high 0.3
weapon: oar, #8a5a34, metal #a0a0a0
picture: 256
"""


def raw(e):
    b = zlib.decompress(base64.b64decode(e["data"]))
    return np.frombuffer(b, {"f": "<f4", "h": "<f2", "b": np.uint8, "i": "<i4"}[e["as"]])


class Make(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.t = tempfile.TemporaryDirectory()
        text = os.path.join(cls.t.name, "figure.txt")
        with open(text, "w") as f:
            f.write(SMALL)
        assert K.main([text]) == 0
        cls.j = json.load(open(os.path.join(cls.t.name, "figure.json")))

    @classmethod
    def tearDownClass(cls):
        cls.t.cleanup()

    def test_lies_beside_its_text(self):
        self.assertEqual(sorted(os.listdir(self.t.name)), ["figure.json", "figure.txt", "paint.webp"])
        self.assertEqual(Image.open(os.path.join(self.t.name, "paint.webp")).size, (256, 256))
        self.assertEqual((self.j["kind"], self.j["is"], self.j["name"]), (K.KIND, "person", "Tilly"))

    def test_stands_on_the_floor_and_is_one_high(self):
        oar = [b["name"] for b in self.j["bones"]].index("weapon")          # it hangs from the hand, past the floor
        y = np.concatenate([raw(p["pos"]).reshape(-1, 3)[raw(p["bones"]).reshape(-1, 4)[:, 0] != oar, 1] for p in self.j["parts"].values()])
        self.assertAlmostEqual(float(y.min()), 0.0, delta=0.02)
        self.assertLess(float(y.max()), 1.1)
        self.assertAlmostEqual(self.j["marks"]["crown"], 1.0, delta=0.09)

    def test_says_how_far_the_weapon_goes_and_what_the_drawn_face_needs(self):
        behind, before = self.j["marks"]["ends"]
        self.assertLess(behind, -0.05)
        self.assertGreater(before, 0.3)
        face = self.j["marks"]["face"]
        self.assertTrue(0.008 < face["wide"] < 0.04, face)
        for k in ("iris", "lips", "skin", "hair"):
            self.assertRegex(face[k], "^#?[0-9a-f]{6}$")
        self.assertTrue(0.3 < face["open"] <= 1.2, face)

    def test_every_point_hangs_on_bones_and_every_triangle_on_points(self):
        for p in self.j["parts"].values():
            n = p["points"]
            w = raw(p["weights"])[:n * 4].reshape(-1, 4).astype(int)
            self.assertTrue((w.sum(1) == 255).all())
            b = raw(p["bones"])
            self.assertEqual(len(b), n * 4)
            self.assertTrue(b.min() >= 0 and b.max() < len(self.j["bones"]))
            t = raw(p["tri"])
            self.assertTrue(len(t) % 3 == 0 and t.min() >= 0 and t.max() < n)

    def test_has_hands_with_fingers_a_face_and_a_blade(self):
        names = [b["name"] for b in self.j["bones"]]
        for b in ("hand_r", "hand_l", "weapon", "head", "toes_l", "eye_l"):
            self.assertIn(b, names)
        self.assertTrue(any(b.startswith("fingers_") for b in names) and any(b.startswith("thumb") for b in names))
        self.assertEqual(set(self.j["shapes"]), set(K.FACES))
        face = self.j["parts"]["face"]
        for s in ("blink", "talk", "smile"):
            self.assertGreater(np.abs(raw(face["shapes"][s])).max(), 0.002, s)
        self.assertEqual(self.j["marks"]["holds"], "oar")
        self.assertGreater(self.j["marks"]["blade"]["to"], self.j["marks"]["blade"]["from"])

    def test_the_paint_has_strokes_and_is_no_flat_colour(self):
        a = np.asarray(Image.open(os.path.join(self.t.name, "paint.webp")).convert("RGBA")).astype(float)
        self.assertGreater(a[..., 3].std(), 8)          # the height of the strokes
        self.assertGreater(a[..., :3].std(), 20)

    def test_the_same_text_gives_the_same_figure(self):
        with tempfile.TemporaryDirectory() as t:
            self.assertEqual(K.main([os.path.join(self.t.name, "figure.txt"), "--out", t]), 0)
            for f in ("figure.json", "paint.webp"):
                self.assertEqual(open(os.path.join(t, f), "rb").read(), open(os.path.join(self.t.name, f), "rb").read(), f)


class Words(unittest.TestCase):
    def test_a_wrong_word_is_named(self):
        told = Told()
        read("name: X\nbody: man\nhatt: reed\n", told)
        self.assertTrue(any("hatt" in s for s in told), list(told))

    def test_each_beast_can_be_made(self):
        for kind in ("moth", "nibbler", "flitter"):
            told = Told()
            f = K.build("name: B\nbody: %s\n" % kind, told)
            self.assertEqual(list(told), [], kind)
            self.assertEqual(f.kind, kind)
            for p in f.pieces:
                self.assertEqual(p.weight.shape, (len(p.pos), len(f.bones.names)))
                self.assertTrue(np.isfinite(p.pos).all())


COAT = """name: Sail
body: woman, strong
face: high cheeks 0.4
hair: braid, #4a2a22, long 0.3
coat: #a83428, lining #d88c3c, low 0.2, gap 24%s
picture: 256
"""


def made(more):
    told = Told()
    f = K.build(COAT % more, told)
    assert not list(told), list(told)
    return f


class Third(unittest.TestCase):
    """The coat that folds, the hair without a gap, the eyes that belong to the face."""

    def test_a_coat_hangs_from_as_many_chains_as_its_text_says(self):
        def chains(f):
            return [c for c in f.loose if c["kind"] == "coat"]
        plain, fine = chains(made("")), chains(made(", strands 12, links 4, waves 9"))
        self.assertEqual((len(plain), len(fine)), (8, 12))
        self.assertEqual({len(c["bones"]) for c in plain}, {3})
        self.assertEqual({len(c["bones"]) for c in fine}, {4})
        self.assertEqual({c["ring"] for c in fine}, {"coat"})          # neighbours know each other, so that the cloth holds together

    def test_a_number_that_is_too_large_is_named(self):
        told = Told()
        K.build(COAT % ", strands 90", told)
        self.assertTrue(any("strands" in t for t in told), list(told))

    def test_the_eyes_are_in_the_part_that_has_the_shapes(self):
        f = made("")
        eyes = [p for p in f.pieces if p.stuff == "eye"]
        self.assertGreaterEqual(len(eyes), 2)
        pic, parts = K.flat(f, 256, 1)
        shaped = sum(len(p.pos) for p in f.pieces if p.shapes)
        self.assertGreaterEqual(len(parts["face"]["pos"]), shaped + sum(len(p.pos) for p in eyes))

    def test_no_line_is_drawn_round_the_folds_of_the_lids(self):
        f = made("")
        for e in ("eye_l.mid", "eye_r.mid"):
            far = np.linalg.norm((f.head.pos - f.body.mark[e]) / f.body.eye_size, axis=1)
            self.assertEqual(float(f.head.line[far < 1.2].max()), 0.0)
        self.assertGreater(float(f.head.line.max()), 0.5)          # the face still has its outline

    def test_the_parting_has_hair_under_it(self):
        f = made("")
        up = np.concatenate([p.pos for p in f.pieces if p.stuff == "hair"])
        mid = up[(np.abs(up[:, 0]) < 0.006)]
        top = f.body.mark["head.head"][1]
        for z in np.linspace(-0.03, 0.03, 5):          # from the forehead to the crown there is no place without
            near = mid[(np.abs(mid[:, 2] - f.body.mark["head.head"][2] - z) < 0.012) & (mid[:, 1] > top + 0.04)]
            self.assertGreater(len(near), 0, z)


if __name__ == "__main__":
    unittest.main()
