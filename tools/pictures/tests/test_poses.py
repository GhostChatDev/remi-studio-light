"""Way C: pose pictures -> a sheet as SprSheet reads it; and a real pixel hero."""
import json
import os
import sys
import tempfile
import unittest

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
import ink_hero
import pic_key
import pic_poses
import sample_hero
from test_hero import run

SHOTS = {"idle": sample_hero.pose(900, "stand"), "slash_1_anticipation": sample_hero.pose(900, "wind", 1.3), "slash_2_strike": sample_hero.pose(900, "strike"), "crouch": sample_hero.pose(900, "crouch")}


class Poses(unittest.TestCase):
    def setUp(self):
        self.box = tempfile.TemporaryDirectory()
        self.addCleanup(self.box.cleanup)
        self.poses, self.out = os.path.join(self.box.name, "poses"), os.path.join(self.box.name, "hero")
        os.makedirs(self.poses)
        for n, s in SHOTS.items():
            s.image.save(os.path.join(self.poses, n + ".png"))

    def sheet(self):
        with open(os.path.join(self.out, "poses.json"), encoding="utf-8") as f:
            js = json.load(f)
        with Image.open(os.path.join(self.out, "poses.png")) as im:
            return np.array(im.convert("RGBA")), js

    def frames(self):
        a, js = self.sheet()
        return {(c, p, i): (a[f[1]:f[1] + f[3], f[0]:f[0] + f[2]], f) for c, ps in js["clips"].items() for p, fs in ps.items() for i, f in enumerate(fs)}

    def test_names_of_poses(self):
        for name, want in (("slash_1_anticipation", ("sword_1", "startup")), ("slash_2_strike", ("sword_1", "active")), ("walk_b", ("walk", "loop")), ("sword_2_recovery", ("sword_2", "recovery")),
                           ("hit", ("hurt", "stun")), ("idle", ("idle", "loop")), ("dash", ("dash", "active")), ("spin_strike", ("spin", "active"))):
            self.assertEqual(pic_poses.named(name), want)

    def test_a_painted_sheet(self):
        code, text = run("poses", self.poses, "--out", self.out, "--height", 300)
        self.assertEqual(code, 0, text)
        self.assertIn("next: LOOK", text)
        told = [line for line in text.split("\n") if "slash_1_anticipation: he is drawn" in line][0]
        self.assertAlmostEqual(float(told.split("drawn ")[1].split()[0]), 1.3, delta=0.1)            # and that is what it came: 1.3 times too big
        _, js = self.sheet()
        self.assertEqual(list(js["clips"])[0], "idle")
        self.assertEqual((js["begins"], js["steps"]["sword_1"]), (True, {"startup": 4, "active": 3}))
        got = self.frames()
        size = [np.sqrt((a[..., 3] > 127).sum()) for a, _ in got.values()]
        self.assertLess(max(size) / min(size), 1.15)
        for key, (a, f) in got.items():
            soles = np.nonzero((a[..., 3] > 127).any(1))[0][-1] + 1
            self.assertAlmostEqual(f[5], soles, delta=1, msg=key)   # the soles stand on the line
            self.assertTrue(0 < f[4] < f[2], key)
        self.assertAlmostEqual((got["idle", "loop", 0][0][..., 3] > 127).any(1).sum(), 300, delta=2)

    def test_a_pixel_hero(self):
        code, text = run("poses", self.poses, "--out", self.out, "--pixel", 72)
        self.assertEqual(code, 0, text)
        sheet, js = self.sheet()
        self.assertEqual(js["height_px"], 72)
        self.assertEqual(self.frames()["idle", "loop", 0][0].shape[0], 72)
        seen = sheet[sheet[..., 3] > 0]
        self.assertEqual(set(np.unique(sheet[..., 3])), {0, 255})
        colours = {"%02x%02x%02x" % tuple(c) for c in np.unique(seen[:, :3], axis=0)}
        self.assertLessEqual(len(js["palette"]), 24)
        self.assertLessEqual(colours, set(js["palette"]))
        self.assertGreater(len(colours), 12)
        dark = [int(js["palette"][0][i:i + 2], 16) for i in (0, 2, 4)]
        for key, (a, _) in self.frames().items():
            mask = np.pad(a[..., 3] > 0, 1)
            self.assertEqual([b[4] for b in pic_key.parts(mask)[1] if b[4] < 5], [], key)
            rim = np.pad(a, ((1, 1), (1, 1), (0, 0)))[mask & ~(np.roll(mask, 1, 0) & np.roll(mask, -1, 0) & np.roll(mask, 1, 1) & np.roll(mask, -1, 1))]
            self.assertGreater((rim[:, :3] == dark).all(1).mean(), 0.97, key)          # a closed dark outline
            black = mask & (np.pad(a, ((1, 1), (1, 1), (0, 0)))[..., :3] == dark).all(2)
            inside = np.all([np.roll(mask, (y, x), (0, 1)) for y in (-1, 0, 1) for x in (-1, 0, 1)], 0) & black
            alone = inside & (sum(np.roll(black, (y, x), (0, 1)).astype(int) for y in (-1, 0, 1) for x in (-1, 0, 1)) == 1)
            self.assertEqual(alone.sum(), 1, (key, np.argwhere(alone).tolist()))                   # he has an eye, and no such dot elsewhere
        self.assertEqual(run("check", os.path.join(self.out, "poses.json"))[0], 0)
        self.assertNotIn("  - ", run("check", os.path.join(self.out, "poses.json"))[1])

    def test_ink_lines_leave_no_dots(self):
        """Lines thinner than a pixel break into dots: one dark pixel alone is the eye, in the face, and nothing else."""
        shots = {"idle": ink_hero.standing(), "slash_2_strike": ink_hero.standing(armn=70, armf=40, legn=34, legf=-30, hammer=88)}
        frames = [dict(image=s.image, name=n, clip=pic_poses.named(n)[0], phase=pic_poses.named(n)[1], steps=4) for n, s in shots.items()]
        beside = [(y, x) for y in (-1, 0, 1) for x in (-1, 0, 1) if x or y]
        for pixel, clip, phase, high in ((72, "idle", "loop", 58), (72, "sword_1", "active", 51), (90, "idle", "loop", 73)):         # so high over the ground is his eye, read off the big pictures
            sheet, js, told = pic_poses.make(frames[:1] if pixel == 90 else frames, pixel=pixel)
            self.assertFalse([t for t in told if "eye" in t], told)
            x, y, w, h, feet, ground = js["clips"][clip][phase][0]
            a = np.pad(sheet[y:y + h, x:x + w], ((1, 1), (1, 1), (0, 0)))
            mask, light = a[..., 3] > 0, a[..., :3] @ np.array([0.3, 0.59, 0.11])
            inside = mask & np.all([np.roll(mask, o, (0, 1)) for o in beside], 0)
            dots = np.argwhere(inside & (np.stack([np.roll(light, o, (0, 1)) for o in beside]) - light > 22).all(0))
            self.assertEqual(len(dots), 1, (pixel, clip, dots.tolist()))
            self.assertTrue(dots[0][1] > feet and abs(ground - dots[0][0] - high) < 2, (pixel, clip, dots.tolist(), ground))

    def test_a_frame_without_an_eye_is_told(self):
        rgb = np.array(SHOTS["crouch"].image.convert("RGB"))
        rgb[524:547, 502:527] = np.median(rgb[548:556, 495:510], (0, 1))      # skin over his eye and brow
        plain = Image.fromarray(rgb)
        for first, second, word in ((SHOTS["idle"].image, plain, "crouch: I found no eye"), (plain, SHOTS["idle"].image, "picture: I found no eye")):
            frames = [dict(image=im, name=n, clip=n, phase="loop", steps=4) for n, im in (("idle", first), ("crouch", second))]
            self.assertTrue([t for t in pic_poses.make(frames, pixel=72)[2] if t.startswith(word)], word)

    def test_steps_height_and_lift_of_the_list(self):
        with open(os.path.join(self.poses, "poses.json"), "w", encoding="utf-8") as f:
            json.dump({"frames": [{"file": "idle.png", "clip": "idle", "phase": "loop", "ms": 200}, {"file": "crouch.png", "clip": "idle", "phase": "loop", "steps": 24, "height": 0.7},
                                  {"file": "slash_2_strike.png", "clip": "jump", "phase": "active", "steps": 5, "lift": 90, "x": 500}]}, f)
        self.assertEqual(run("poses", self.poses, "--out", self.out, "--height", 300)[0], 0)
        _, js = self.sheet()
        self.assertEqual((js["times"]["idle"]["loop"], js["steps"]["idle"]["loop"]), ([0.0, round(12 / 36, 4)], 36))
        got = self.frames()
        self.assertAlmostEqual(got["idle", "loop", 1][0].shape[0], 210, delta=5)
        self.assertGreater(got["jump", "active", 0][1][5], got["jump", "active", 0][0].shape[0] + 40)       # it hangs in the air

    def test_the_atlas_of_the_ghost_sprite_kit(self):
        """The kit's own output: image, frames with x, y, w, h, pivot, ms."""
        folder = os.path.join(self.box.name, "atlas")
        os.makedirs(folder)
        sheet, rows = Image.new("RGBA", (800, 400)), []
        for i, n in enumerate(("idle", "slash_1_anticipation")):
            rgba = pic_key.clear_key(SHOTS[n].image).rgba
            small = Image.fromarray(pic_key.resized(rgba, 400 / 900))
            sheet.paste(small, (i * 400, 0))
            rows.append({"name": n, "x": i * 400, "y": 0, "w": 400, "h": 400, "pivot": {"x": 184, "y": 372}, "ms": 100})
        sheet.save(os.path.join(folder, "sheet.png"))
        with open(os.path.join(folder, "atlas.json"), "w", encoding="utf-8") as f:
            json.dump({"image": "sheet.png", "frames": rows}, f)
        code, text = run("poses", os.path.join(folder, "atlas.json"), "--out", self.out)
        self.assertEqual(code, 0, text)
        _, js = self.sheet()
        self.assertEqual(js["steps"], {"idle": {"loop": 6}, "sword_1": {"startup": 6}})
        self.assertNotIn("see-through", text)

    def test_help_when_there_is_nothing(self):
        self.assertIn("next: ", run("poses", os.path.join(self.box.name, "none"))[1])
        os.makedirs(os.path.join(self.box.name, "empty"))
        code, text = run("poses", os.path.join(self.box.name, "empty"))
        self.assertEqual((code, "next: " in text), (1, True))


if __name__ == "__main__":
    unittest.main()
