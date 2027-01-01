"""What becomes of the pictures: PNGs that are not too large, layers down to the lower border, and the sample picture to judge by."""
import io
import os
import sys
import unittest
from types import SimpleNamespace

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..")]
import plc_look  # noqa: E402
import plc_pack  # noqa: E402
import plc_pixel  # noqa: E402
import plc_seam  # noqa: E402


class Pack(unittest.TestCase):
    def test_too_large_a_pack_gets_fewer_levels_not_a_new_size(self):
        noise = np.random.default_rng(1).integers(0, 256, (200, 300, 4)).astype(np.uint8)
        noise[..., 3] = 255
        self.assertLess(len(plc_pack.png(noise, 6)), len(plc_pack.png(noise)) * 0.8)
        a = np.asarray(Image.open(io.BytesIO(plc_pack.png(noise, 6))), int)
        self.assertLessEqual(np.abs(a[..., :3] - noise[..., :3]).max(), 3)

    def test_a_layer_that_hangs_in_the_air_goes_down(self):
        a = np.zeros((200, 100, 4), np.uint8)
        a[80:120] = (200, 150, 100, 255)
        out = plc_pack._to_the_floor(a, "far")
        self.assertTrue((out[85:, :, 3] == 255).all())
        self.assertTrue((np.abs(out[190, :, :3].astype(int) - (200, 150, 100)) < 4).all())
        near = plc_pack._to_the_floor(a, "near")
        self.assertTrue((near[-1, :, 3] == 255).all())


    def test_wide_gaps_in_the_near_layer_are_right(self):
        a, told = np.zeros((1080, 1200, 4), np.uint8), []
        a[820:, 100:400] = 255
        air = SimpleNamespace(light=np.float32([0.9, 0, 0.05]), shade=np.float32([0.4, 0, -0.05]), haze=np.float32([0.8, 0.02, 0.05]))
        entry = plc_pack._layer("near", a, air, lambda name, some: told.extend(some), {}, {})
        self.assertFalse([t for _, t in told if "too low" in t], told)
        self.assertLess(entry["y"], 830)

    def test_crest_is_the_land_not_a_twig(self):
        a = np.zeros((100, 40, 4), np.uint8)
        a[60:, :, 3] = 255
        a[20:26, 10:14, 3] = 255
        self.assertEqual(set(plc_pack.crest_of(a)), {60})


class Look(unittest.TestCase):
    """The ways of the ground are whole, and haze and bodies are where they belong."""

    def test_the_way_is_whole_and_turns_softly(self):
        way = plc_look.edge_line(2880, 450, 0.5)
        step = np.diff(way, axis=0)
        self.assertLess(np.abs(np.hypot(*step.T) - 1).max(), 0.1)
        self.assertLessEqual(way[0, 0], 0)
        self.assertGreaterEqual(way[-1, 0], 2879)
        angle = np.degrees(np.unwrap(np.arctan2(step[:, 1], step[:, 0])))
        self.assertGreater(angle.max(), 65)                                                  # an upright edge, and no corner in it
        self.assertLess(np.abs(angle[8:] - angle[:-8]).max(), 45)
        wall = way[1:][(angle > 65)]
        self.assertGreater(np.abs(np.interp(wall[:, 1], wall[[0, -1], 1], wall[[0, -1], 0]) - wall[:, 0]).max(), 1.5)     # not drawn with a ruler

    def test_a_strip_ends_before_it_meets_itself(self):
        flat = np.stack([np.arange(400.0), np.full(400, 50.0)], 1)
        self.assertGreater(plc_look.room(flat, 100).min(), 95)
        corner = np.concatenate([flat[:200], np.stack([np.full(200, 200.0), 50 + np.arange(200.0)], 1)])     # 40 px before the corner one can go in by 40
        self.assertTrue(12 < plc_look.room(corner, 100)[160] < 45)
        hollow = np.stack([np.concatenate([np.full(200, 0.0), np.arange(200.0)]), np.concatenate([np.arange(200.0), np.full(200, 200.0)])], 1)
        self.assertLess(plc_look.room(hollow, 100)[200], 25)                                 # round the foot of a wall it would be pulled out like a fan

    def test_a_face_turned_away_from_the_light_is_darker(self):
        light = {"from": [-0.9, -0.4], "shade": "415584"}
        flat, away, to = plc_look.lit(np.array([[0, -1.0], [1, 0], [-0.7, -0.7]]), light)
        self.assertLess(away.max(), 0.85)
        self.assertGreater(away[2], away[0])                                                 # and cooler
        self.assertTrue(np.allclose(flat, 1, atol=0.03) and to.min() >= 1)

    def test_haze_is_laid_on_and_the_far_things_lie_behind(self):
        flat = lambda c: np.full((1080, 640, 4), c + (255,), np.uint8)
        front = flat((0, 0, 0))
        front[:540, :, 3] = 0
        js = {"size": [5760, 1080], "haze": "c80000", "ground": {}, "props": [], "light": {"from": [-1, 0], "colour": "ffffff"},
              "layers": [{"id": "sky", "files": ["s"], "depth": 0, "y": 0}, {"id": "far", "files": ["f"], "depth": 0.15, "y": 0, "haze": 0.5}]}
        out = np.asarray(plc_look.look(SimpleNamespace(json=js, pictures={"s": flat((10, 200, 30)), "f": front}), 0.1))
        self.assertEqual(out.shape, (108, 576, 3))
        self.assertEqual(tuple(out[20, 300]), (10, 200, 30))
        self.assertEqual(tuple(out[100, 300]), (100, 0, 0))

    def test_the_same_thing_never_comes_back_soon(self):
        for many in (5, 8, 16):
            props = [{"id": str(i), "box": [0, 0, 100, 90 + 40 * i]} for i in range(many)]
            seats = plc_look.seats(props, 5760, 1.0)
            where = {}
            for x, p, size in seats:
                where.setdefault(p["id"], []).append((x, size))
            self.assertEqual(len(where), many)
            self.assertEqual(len(where[str(many - 1)]), 1)                                   # the largest thing is there once
            for two in where.values():
                self.assertTrue(len(two) == 1 or abs(two[0][0] - two[1][0]) > 1920 * 1.2 and two[0][1] != two[1][1], two)


class Pixel(unittest.TestCase):
    def test_leaves_and_bark_get_a_ramp_each(self):
        light = np.random.default_rng(1).uniform(0.2, 0.9, 4000)[:, None]
        green, brown = (plc_seam.lab(np.float32(np.uint8(np.array([c]) * light))) for c in ([120, 220, 90], [220, 130, 80]))
        two = plc_pixel.ramps_of(np.concatenate([green, brown[:600]]), 9)
        self.assertEqual([len(r) for r in two][0] + len(two[1]), 9)
        self.assertLess(two[0][:, 1].max(), 0)                                      # the green one, the larger one, is first
        self.assertGreater(two[1][:, 1].min(), 0)
        self.assertEqual(len(plc_pixel.ramps_of(green, 9)), 1)
        for r in two:
            self.assertGreater(np.diff(r[:, 0]).min(), 0)                           # dark to light

    def test_a_single_px_is_dirt_a_line_is_not(self):
        a = np.zeros((9, 9), int)
        a[4, 4], a[:, 7] = 3, 2
        out = plc_pixel._calm(a, np.ones((9, 9), bool))
        self.assertEqual(out[4, 4], 0)
        self.assertTrue((out[:, 7] == 2).all())


if __name__ == "__main__":
    unittest.main()
