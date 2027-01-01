import os
import sys
import tempfile
import unittest

from PIL import Image, ImageDraw

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import pnt_blow as B          # noqa: E402


def draw(folder, name, box, size=(300, 400), back=(0, 0, 0, 0)):
    i = Image.new("RGBA", size, back)
    ImageDraw.Draw(i).rectangle(box, fill=(200, 60, 40, 255))
    i.save(os.path.join(folder, name))


class Blow(unittest.TestCase):
    def setUp(self):
        self.t = tempfile.TemporaryDirectory()
        self.src = os.path.join(self.t.name, "src")
        self.fig = os.path.join(self.t.name, "kesra")
        os.makedirs(self.src)
        self.out = os.path.join(self.fig, "blows", "reed_1")

    def tearDown(self):
        self.t.cleanup()

    def four(self):
        for n, x in enumerate((40, 60, 180, 200)):
            draw(self.src, "k%d.png" % n, (x, 100, x + 60, 379))

    def make(self, *more):
        return B.main([self.src, "--figure", self.fig, "--blow", "reed_1", "--startup", "2", "--active", "1", "--recovery", "1", "--tall", "280", *more])

    def test_makes_a_folder_that_has_no_fault(self):
        self.four()
        self.assertEqual(self.make(), 0)
        self.assertEqual(sorted(os.listdir(self.out)), ["01.png", "02.png", "03.png", "04.png", "timing.txt"])
        t, told = B.read_timing(self.out)
        self.assertEqual(told, [])
        self.assertEqual((t["startup"], t["active"], t["recovery"]), ([1, 2], [3], [4]))
        self.assertEqual(t["feet"][1], 280)          # what is empty is cut away, the feet stay where he stands
        self.assertEqual(Image.open(os.path.join(self.out, "01.png")).size, (221, 280))

    def test_large_drawings_get_smaller_with_their_numbers(self):
        for n, x in enumerate((100, 900, 1200, 1000)):
            draw(self.src, "k%d.png" % n, (x, 100, x + 300, 1379), (1800, 1500))
        self.assertEqual(B.main([self.src, "--figure", self.fig, "--blow", "reed_1", "--startup", "2", "--active", "1", "--recovery", "1", "--tall", "1280"]), 0)
        t, _ = B.read_timing(self.out)
        self.assertEqual(t["tall"], [640])
        self.assertEqual(Image.open(os.path.join(self.out, "01.png")).height, 640)

    def test_says_when_the_numbers_do_not_fit(self):
        self.four()
        self.assertEqual(self.make("--recovery", "3"), 1)
        self.assertFalse(os.path.exists(self.out))

    def test_says_that_the_background_is_not_see_through(self):
        self.four()
        draw(self.src, "k1.png", (60, 100, 120, 379), back=(255, 255, 255, 255))
        self.assertEqual(self.make(), 1)

    def test_check_finds_no_contact(self):
        self.four()
        self.make()
        with open(os.path.join(self.out, "timing.txt"), "w") as f:
            f.write("tall 280\nfeet 30 280\nstartup 1 2\nactive\nrecovery 4\n")
        self.assertTrue(any("no contact picture" in s for s in B.check(self.out)))

    def test_check_finds_a_foot_in_the_floor(self):
        self.four()
        self.make()
        with open(os.path.join(self.out, "timing.txt"), "w") as f:
            f.write("tall 280\nfeet 30 200\nstartup 1 2\nactive 3\nrecovery 4\n")
        self.assertTrue(any("through the floor" in s for s in B.check(self.out)))

    def test_check_finds_the_same_outline(self):
        for n in range(4):
            draw(self.src, "k%d.png" % n, (60 + n, 100, 160 + n, 379))
        self.assertEqual(self.make(), 1)
        self.assertTrue(any("same outline" in s for s in B.check(self.out)))


if __name__ == "__main__":
    unittest.main()
