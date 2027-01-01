"""paint_to_pixel.py: one palette for all pictures, hard pixels, a line round the figure, small bright things stay. Run: python3 -m unittest discover -s tools/pictures/tests"""
import os
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
try:
    import numpy as np
    import scipy  # noqa: F401
    from PIL import Image, ImageDraw
except ImportError:
    np = None


@unittest.skipIf(np is None, "NOT CHECKED: needs numpy, scipy and Pillow")
class PaintToPixel(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.files = []
        for i in range(2):
            img = Image.new("RGBA", (300, 400), (0, 0, 0, 0))
            draw = ImageDraw.Draw(img)
            draw.ellipse((60 + i * 10, 40, 240, 360), fill=(60, 150, 90, 255))
            draw.ellipse((60 + i * 10, 200, 240, 360), fill=(200, 90, 40, 255))
            draw.ellipse((130, 100, 150, 120), fill=(255, 230, 40, 255))        # an eye: 0.7 % of him
            self.files.append(os.path.join(self.folder.name, "%d.png" % i))
            img.save(self.files[-1])
        self.out = os.path.join(self.folder.name, "out.png")

    def tearDown(self):
        self.folder.cleanup()

    def run_it(self, *more):
        return subprocess.run([sys.executable, os.path.join(HERE, "..", "paint_to_pixel.py"), self.out] + self.files + list(more), capture_output=True, text=True)

    def test_it(self):
        done = self.run_it("--tall", "40", "--colours", "4")
        self.assertEqual(done.returncode, 0, done.stderr)
        a = np.asarray(Image.open(self.out))
        self.assertEqual(set(np.unique(a[..., 3])), {0, 255}, "nothing half see-through")
        rows = np.where(a[..., 3].any(1))[0]
        self.assertAlmostEqual(rows[-1] - rows[0] + 1, 42, delta=1, msg="as high as asked, and the line round it")
        colours = {tuple(c) for c in a[a[..., 3] > 0][:, :3]}
        self.assertLessEqual(len(colours), 8, "four colours and their dark lines, over both pictures")
        yellow = [c for c in colours if c[0] > 200 and c[1] > 180 and c[2] < 120]
        self.assertTrue(yellow, "the eye is still there: %s" % colours)

    def test_empty(self):
        Image.new("RGBA", (50, 50), (0, 0, 0, 0)).save(self.files[0])
        self.assertNotEqual(self.run_it().returncode, 0, "an empty picture is told, not painted")


if __name__ == "__main__":
    unittest.main()
