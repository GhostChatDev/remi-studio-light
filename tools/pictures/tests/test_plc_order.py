"""The words of an order: every picture says its size, its ground colour, its light, and what must not be on it."""
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import plc_order as po  # noqa: E402


class Order(unittest.TestCase):
    def test_every_picture_says_size_ground_and_light(self):
        for light, here, there in (("left", "LEFT", "right"), ("right", "RIGHT", "left")):
            o = po.order("a river ford", light)
            for name in po.PICTURES + ["far_2", "trees_3"]:
                call = po.call(o, "art/ford", name)
                self.assertIn('aspect "16:9"', call)
                self.assertIn("the largest size", call)
                self.assertIn('path "art/ford/raw/%s.png"' % name, call)
                self.assertIn("ONE light, from the %s" % here, call)
                self.assertIn("in cool shade on its %s side" % there, call)
                self.assertIn("no signature", call)
                self.assertIn("a river ford", call)
                self.assertEqual("#ff00ff" in call, name != "sky", name)
                self.assertEqual("raw/sky.png\" (the light" in call, name != "sky", name)
                for bad in ("%s", "\u2014", "\u2013", "  "):
                    self.assertNotIn(bad, call, name)

    def test_other_ground_colour(self):
        t = po.text(po.order("a rose garden", key="green"), "trees")
        self.assertIn("#00ff00", t)
        self.assertNotIn("#ff00ff", t)

    def test_things_have_a_place_and_a_size(self):
        o = po.order("x", props="old willow, mossy boulder, two small rocks, brass teapot")
        self.assertEqual(list(o["props"]), ["willow", "boulder", "rocks", "teapot"])
        t = po.text(o, "props")
        self.assertIn("EXACTLY 4 SEPARATE THINGS", t)
        self.assertIn("3. row 1, column 3: two small rocks", t)
        self.assertEqual([p for p in o["told"] if "teapot" in p and "teapot.tall=" in p], o["told"])
        self.assertGreater(po.kind("old willow")[0], po.kind("mossy boulder")[0])
        self.assertEqual(po.kind("mossy boulder")[1], 0)
        self.assertGreater(po.kind("tall reeds")[1], 0.5)

    def test_two_of_a_kind_and_more_than_eight(self):
        o = po.order("x", props=", ".join(["red bush", "green bush"] + ["thing%d" % i for i in range(8)]))
        self.assertEqual(list(o["props"])[:2], ["bush", "bush_2"])
        self.assertEqual(len(o["props"]), 8)
        self.assertTrue(any("only eight" in t for t in o["told"]))

    def test_eight_more_things_and_a_longer_sky(self):
        o = po.order("x", props="old willow, red bush")
        self.assertEqual(po.more_things(o, "blooming bush, tree stump"), "props_2")
        self.assertEqual(list(o["props_2"]), ["bush_2", "stump"])                            # no name twice in one place
        self.assertEqual(list(po.things(o)), ["willow", "bush", "bush_2", "stump"])
        t = po.text(o, "props_2")
        self.assertIn("EXACTLY 2 SEPARATE THINGS", t)
        self.assertIn("blooming bush", t)
        self.assertNotIn("goes on where", t)
        self.assertEqual(po.more_things(o, ""), "props_3")                                   # nothing named: things most places can bear
        self.assertEqual(len(o["props_3"]), 8)
        sky = po.call(o, "art/x", "sky_2")
        self.assertIn("with OTHER things", sky)
        self.assertIn("raw/sky.png\" (the light", sky)
        self.assertNotIn("#ff00ff", sky)

    def test_a_second_picture_goes_on_and_a_wish_is_kept(self):
        o = po.order("x")
        self.assertIn("with OTHER things", po.text(o, "far_2"))
        self.assertIn("Important: both ends at the same height.", po.text(o, "far", "both ends at the same height."))


if __name__ == "__main__":
    unittest.main()
