"""The richer painter: tree families, houses with a trade, layers in between, clouds of many shapes, the earth, what hangs and what lives, rooms."""
import os
import sys
import tempfile
import unittest

import numpy as np

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import wld_bits  # noqa: E402
import wld_brush as b  # noqa: E402
import wld_check  # noqa: E402
import wld_clouds  # noqa: E402
import wld_deep  # noqa: E402
import wld_ground  # noqa: E402
import wld_homes  # noqa: E402
import wld_more  # noqa: E402
import wld_pack  # noqa: E402
import wld_read  # noqa: E402
import wld_sky  # noqa: E402
import wld_things  # noqa: E402
import wld_trees  # noqa: E402

TREES = ("poplar", "pine", "oak", "pollard", "alder", "apple", "thorn")


def rng(n=1):
    return np.random.default_rng(n)


class Trees(unittest.TestCase):
    def test_each_family_has_its_own_outline_and_none_is_a_ball(self):
        forms = {}
        for kind in TREES:
            a = wld_things.paint(kind, {}, rng(3)).pic[..., 4]
            rows, cols = np.nonzero(a.max(1) > 0.4)[0], np.nonzero(a.max(0) > 0.4)[0]
            a = a[rows[0]:rows[-1] + 1, cols[0]:cols[-1] + 1]
            crown = a[:int(len(a) * 0.62)]
            wide = np.array([(row > 0.4).sum() for row in crown], float) / a.shape[1]
            forms[kind] = (a.shape[1] / a.shape[0], [float(v) for v in np.interp(np.linspace(0, 1, 6), np.linspace(0, 1, len(wide)), wide)])
            box = crown[:, np.nonzero(crown.max(0) > 0.4)[0]]
            y, x = np.mgrid[-1:1:box.shape[0] * 1j, -1:1:box.shape[1] * 1j]
            ball = (x * x + y * y) < 1
            same = ((box > 0.4) == ball).mean()
            self.assertLess(same, 0.90, "%s is a ball" % kind)
        names = list(forms)
        for i, one in enumerate(names):
            for two in names[i + 1:]:
                far = abs(np.log(forms[one][0] / forms[two][0])) + np.abs(np.array(forms[one][1]) - forms[two][1]).mean()
                self.assertGreater(far, 0.12, "%s and %s have the same outline" % (one, two))

    def test_the_painter_knows_them_by_name(self):
        self.assertGreaterEqual(len(set(wld_trees.KINDS)), 7)
        for kind in TREES:
            self.assertIn(kind, wld_things.WORDS)


class Homes(unittest.TestCase):
    def test_a_door_is_high_enough_for_the_hero_and_there_is_light_to_put_out(self):
        for kind in wld_homes.KINDS:
            t = wld_things.paint(kind, {}, rng(2))
            self.assertTrue(t.lamps, "%s has no lamp" % kind)
            self.assertEqual(t.cut, [], "%s is cut off" % kind)
            x, y, *_ = t.lamps[0]
            glass = t.pic[int(y) - 3:int(y) + 4, int(x) - 3:int(x) + 4, :3].mean()
            self.assertLess(glass, 0.86, "%s: the lamp is painted lit, the game could not put it out" % kind)

    def test_the_fires_say_that_they_are_fires(self):
        for kind in ("bakery", "smithy"):
            t = wld_things.paint(kind, {}, rng(2))
            self.assertTrue(any(g[-1] == "fire" for g in t.glows if isinstance(g[-1], str)), kind)


class Deep(unittest.TestCase):
    def test_the_layers_in_between_go_on_at_their_own_start(self):
        for name, (how, _) in wld_deep.NAMES.items():
            got = how(rng(4), {})
            pic = got[0] if isinstance(got, tuple) else got
            self.assertEqual(pic.shape[1], 2048)
            self.assertLess(wld_check.seam(np.dstack([pic[..., :3], pic[..., 4:]])), 3.0, name)
            self.assertIn(name, wld_read.LAYERS)

    def test_a_picture_made_small_keeps_its_colour(self):
        pic = np.zeros((40, 40, 5), np.float32)
        pic[10:30, 10:30] = (0.8, 0.4, 0.2, 0.6, 1)
        small = wld_deep.shrunk(pic, 0.5)
        rim = (small[..., 4] > 0.05)
        self.assertLess(np.abs(small[rim][:, :3] - (0.8, 0.4, 0.2)).max(), 0.02)

    def test_there_are_at_least_five_speeds(self):
        self.assertGreaterEqual(len({v["depth"] for v in wld_read.LAYERS.values()}), 8)


class Sky(unittest.TestCase):
    def test_every_kind_of_cloud_goes_round_and_is_another(self):
        seen = {}
        for kind in list(wld_clouds.KINDS) + ["heaps"]:
            three = wld_sky.sky(rng(5), [kind], 0.3, 1024, 320)
            cover = three[320:640]
            self.assertLess(np.abs(cover[:, 0] - cover[:, -1]).mean(), 0.06, kind)
            self.assertGreater(cover.max(), 0.5, kind)
            seen[kind] = cover
        names = list(seen)
        for i, one in enumerate(names):
            for two in names[i + 1:]:
                self.assertGreater(np.abs(seen[one] - seen[two]).mean(), 0.03, (one, two))


class Earth(unittest.TestCase):
    def test_the_first_hand_of_earth_is_never_plain_dark(self):
        for kind in ("brown", "clay", "blue"):
            pic = wld_ground.depth(kind, rng(3))
            seen = pic[60:200, :, :3].mean(2)
            self.assertGreater(seen.std(), 0.045, kind)
            self.assertGreater(seen.mean(), 0.24, kind)
            self.assertGreater(pic[60:200, :, 3].mean(), 0.24, kind)

    def test_there_are_seven_finds_and_no_two_alike(self):
        got = wld_ground.finds("brown", rng(3))
        self.assertGreaterEqual(len(got), 7)
        for i, one in enumerate(got):
            self.assertGreater(one[..., 4].max(), 0.6)
            for two in got[i + 1:]:
                self.assertGreater(np.abs(one - two).mean(), 0.01)


class Bits(unittest.TestCase):
    def test_every_box_holds_something_by_the_point_it_hangs_from(self):
        pic, parts = wld_bits.page(rng(1))
        for name, (x, y, wide, high, hx, hy) in parts.items():
            a = pic[y:y + high, x:x + wide, 4]
            self.assertGreater((a > 0.5).sum(), 60, name)
            self.assertLess(a[:, [0, -1]].max(), 0.01, "%s runs over into the next box" % name)
            near = a[max(hy - 9, 0):hy + 10, max(hx - 34, 0):hx + 35]
            self.assertGreater(near.max(), 0.3, "%s hangs from the air" % name)


class Rooms(unittest.TestCase):
    def test_what_the_rooms_set_down_is_painted_for_the_place(self):
        with tempfile.TemporaryDirectory() as folder:
            for room, text in (("one", "ground: 0 0 grass, 900 0 stone\nthing: keg 10\nthing: keg 20"), ("two", "thing: keg 10\nthing: tree 30")):
                os.mkdir(os.path.join(folder, room))
                with open(os.path.join(folder, room, "level.txt"), "w", encoding="utf-8") as f:
                    f.write(text)
            wants = wld_read.level_wants(folder)
            self.assertEqual(set(wants["wears"]), {"grass", "stone"})
            self.assertEqual(wants["things"], {"keg": 2, "tree": 1})

    def test_new_words_and_their_slips(self):
        t = wld_read.read("", "evening_sky: sheeep bank\nmist: moonlit\nhangs: yes\nlayer grove: trees=oak popler\nlayer fields: trees=4")
        self.assertEqual((t.evening_sky, t.mist, t.hangs), ("bank", "moonlit", "yes"))
        self.assertTrue(any('Did you mean "sheep"?' in s for s in t.told))
        self.assertTrue(any('Did you mean "poplar"?' in s for s in t.told))

    def test_boxes_lie_close_and_never_on_each_other(self):
        r = rng(8)
        sizes = [(int(r.integers(30, 900)), int(r.integers(30, 900))) for _ in range(22)]
        at, tops = wld_pack.shelves(sizes)
        full = sum(w * h for w, h in sizes) / (2048.0 * sum(tops))
        self.assertGreater(full, 0.70)


class Mended(unittest.TestCase):
    """What a judge has found once."""

    def test_the_great_cloud_stands_where_the_text_says(self):
        for part in (0.3, 0.7):
            three = wld_sky.sky(rng(3), ["towers@%.1f" % part], 0.3)
            high = three.shape[0] // 3
            cover = three[high:2 * high]
            tall = (cover[: int(high * 0.62)] > 0.6).sum(0).astype(float)
            at = (np.arange(len(tall)) * tall).sum() / max(tall.sum(), 1) / len(tall)
            self.assertAlmostEqual(at, part, delta=0.12)

    def test_a_room_may_have_an_evening_of_its_own(self):
        t = wld_read.read("", "sky: towers@0.45 veil\nevening_sky ditch: sheep bank\nevening_sky field: towers@0.6 veil\nevening_sky yard: towers@7")
        self.assertEqual(t.room_skies["ditch"], "sheep bank")
        self.assertEqual(t.room_skies["field"], "towers@0.6 veil")
        self.assertTrue(any("towers@7" in s for s in t.told))

    def test_small_lives_have_a_shadow_side_a_brush_and_a_soft_edge(self):
        pic, parts = wld_bits.page(rng(5))
        for name in ("cat", "duck", "frog", "hen", "heron", "lampion_red"):
            x, y, w, h = parts[name][:4]
            one = pic[y:y + h, x:x + w]
            a = one[..., 4]
            soft = ((a > 0.05) & (a < 0.95)).sum() / max(1, (np.abs(np.diff((a > 0.5).astype(int), axis=1)) > 0).sum())
            self.assertGreater(soft, 1.0, name)                                               # so many px between nothing and all, at each edge
            inside = a > 0.98
            down = np.arange(h)[:, None] + np.arange(w)[None] * 0.8
            cut = np.median(down[inside])
            self.assertGreater(one[..., 3][inside & (down < cut)].mean(), one[..., 3][inside & (down > cut)].mean() + 0.02, name)
            self.assertGreater(len(np.unique((one[..., :3][inside] * 255).astype(int), axis=0)), 120, name)       # strokes, no flat colour

    def test_a_sheaf_far_out_has_a_waist_and_two_sides(self):
        a = wld_deep._sheaf(rng(2))
        wide = lambda y: (a[y, :, 4] > 0.5).sum()
        ys = np.where((a[..., 4] > 0.5).any(1))[0]
        waist = min(wide(y) for y in range(ys[0] + 60, ys[-1] - 40))
        self.assertLess(waist, 0.62 * wide(ys[-1] - 12))
        mid = a.shape[1] // 2
        have = a[..., 4] > 0.9
        self.assertGreater(a[:, :mid, 3][have[:, :mid]].mean(), a[:, mid:, 3][have[:, mid:]].mean() + 0.3)

    def test_the_broken_bridge_and_the_lamp(self):
        one = wld_things.paint("bridge", {"high": "230", "wide": "560"}, rng(4))
        self.assertFalse(one.cut)
        lamp = wld_things.paint("broken_lamp", {"high": "490"}, rng(4))
        self.assertEqual([l[3] for l in lamp.lamps], ["ember"])
        self.assertEqual(lamp.glows[0][-1], "ember")

    def test_joints_of_the_planks_are_known(self):
        x = wld_ground.joints()
        self.assertGreater(len(x), 4)
        self.assertTrue(all(q < n for q, n in zip(x, x[1:])))


class Modules(unittest.TestCase):
    def test_none_is_too_long_to_read(self):
        here = os.path.dirname(os.path.abspath(b.__file__))
        for f in os.listdir(here):
            if f.startswith("wld_") and f.endswith(".py"):
                with open(os.path.join(here, f), encoding="utf-8") as text:
                    self.assertLessEqual(len(text.readlines()), 400, f)
        self.assertTrue(wld_more.WORDS)


if __name__ == "__main__":
    unittest.main()
