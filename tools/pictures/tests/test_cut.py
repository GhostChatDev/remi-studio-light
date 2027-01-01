"""Way A from end to end: the sheet as a picture maker gives it -> a pack whose joints, sizes and names are the true ones."""
import json
import math
import os
import sys
import tempfile
import unittest

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
import ink_hero
import pic_cut
import pic_pack
import sample_hero

TRUE = sample_hero.pieces(0.5)


def edges(rgba):
    ys, xs = np.nonzero(rgba[..., 3] > 127)
    return xs.min(), ys.min()


class Cut(unittest.TestCase):
    def compare(self, pack, names=sample_hero.ORDER):
        """Each piece is the one it is called: its joints lie where they were painted, within 3 % of the height."""
        for n in names:
            e, (rgba, start, end) = pack["pieces"][n], TRUE[n]
            shift = np.subtract(edges(pack["_pictures"][n]), edges(rgba))
            for point, true in (("from", start), ("to", end)):
                if true is not None and point in e:
                    self.assertLess(math.dist(e[point], true + shift), 0.03 * 530, "%s %s" % (n, point))

    def test_the_usual_sheet(self):
        pack = pic_cut.cut(sample_hero.make(1024).image)
        self.assertEqual(list(pack["pieces"]), sample_hero.ORDER)
        self.compare(pack)
        self.assertEqual([p.split(":")[0] for p in pack["problems"]], ["upper"])        # it came 1.45 times too big, and is told
        self.assertIn("too big", pack["problems"][0])
        b = pack["bones"]
        for n, true in (("thigh", 121), ("shin", 119), ("upper", 75), ("lower", 71), ("trunk", 141), ("reach", 276)):
            self.assertAlmostEqual(b[n], true, delta=true * 0.06, msg=n)
        self.assertAlmostEqual(pack["height"], 530, delta=16)

    def test_harder_sheets(self):
        for kw in (dict(thin=True, strands=True), dict(cloth="coal"), dict(cloth="chalk"), dict(cloth="plum", key=sample_hero.GREEN)):
            order = {"key": "green"} if "key" in kw else {}
            pack = pic_cut.cut(sample_hero.make(1024, scaled={"none": 1}, **kw).image, order)
            self.compare(pack)
            self.assertEqual(pack["problems"], [], kw)

    def test_pieces_that_changed_places_are_found_by_shape(self):
        for pair in (("thigh", "foot"), ("head", "trunk"), ("weapon", "coat")):
            self.compare(pic_cut.cut(sample_hero.make(1024, usual=False, swapped=pair).image))

    def test_faults_of_the_sheet_are_told(self):
        for fault, name in (("missing", "shin"), ("doubled", "hand"), ("cut_off", "coat"), ("cut_off", "head"), ("touching", "trunk"), ("flipped", "foot")):
            pack = pic_cut.cut(sample_hero.make(1024, usual=False, **{fault: name}).image)
            self.assertTrue([p for p in pack["problems"] if name in p.split(".")[0]], (fault, name, pack["problems"]))

    def test_other_scales_come_right(self):
        for name, k in (("shin", 0.6), ("thigh", 1.5), ("hand", 2.0), ("head", 1.75)):
            pack = pic_cut.cut(sample_hero.make(1024, usual=False, scaled={name: k}).image)
            self.assertEqual([p.split(":")[0] for p in pack["problems"]], [name], pack["problems"])
            if name in ("shin", "thigh"):
                self.compare(pack)

    def test_a_clean_sheet_has_no_problem(self):
        self.assertEqual(pic_cut.cut(sample_hero.make(1024, usual=False).image)["problems"], [])

    def test_cloth_hangs_where_it_belongs(self):
        """Px from the joint of the piece it hangs on: the beard on the chin, the cape behind the shoulders."""
        pack = pic_cut.cut(ink_hero.sheet().image, ink_hero.ORDERED)
        beard, cape = pack["pieces"]["beard"], pack["pieces"]["cape"]
        self.assertEqual((beard["on"], beard["hangs"], cape["hangs"]), ("head", "head", "trunk"))
        self.assertAlmostEqual(beard["at"][0], 70, delta=14)
        self.assertAlmostEqual(beard["at"][1], -62, delta=14)
        neck = pack["bones"]["neck"]
        self.assertLess(cape["at"][0], neck[0] - 20)
        self.assertAlmostEqual(cape["at"][1], neck[1], delta=30)
        scarf = pic_cut.cut(sample_hero.make(1024, usual=False).image)
        self.assertAlmostEqual(scarf["pieces"]["scarf"]["at"][1], scarf["bones"]["neck"][1], delta=10)

    def test_the_picture_to_look_at_shows_everything(self):
        """12 high pieces need more rows than one: none is cut off, and the hero stands there whole."""
        a = np.zeros((420, 300, 4), np.uint8)
        a[2:-2, 2:-2] = (200, 60, 40, 255)
        pack = pic_cut.cut(ink_hero.sheet().image, ink_hero.ORDERED)
        for n, e in pack["pieces"].items():
            pack["_pictures"][n], e["size"] = a, [300, 420]
        seen = np.asarray(pic_pack.look(pack)).astype(int)
        red = (np.abs(seen[:, :900] - (200, 60, 40)).max(2) < 12).sum()
        self.assertGreater(red, 12 * 296 * 416 * 0.97)
        self.assertTrue((seen[-8:] == 128).all())
        usual, pack["pieces"]["lantern"], pack["_pictures"]["lantern"] = list(pic_pack.STAND), dict(pack["pieces"]["cape"]), a
        pic_pack.together(pack, 0.3)
        self.assertEqual(pic_pack.STAND, usual)                     # a name of his own does not stay for the next hero

    def test_the_folder(self):
        with tempfile.TemporaryDirectory() as d:
            pack = pic_cut.cut(sample_hero.make(1024).image, name="quay")
            pic_pack.save(pack, d)
            with open(os.path.join(d, "pack.json"), encoding="utf-8") as f:
                read = json.load(f)
            self.assertEqual((read["kind"], read["version"], read["faces"], read["source"], read["name"]), ("studio picture pack", 1, "right", "pieces", "quay"))
            again = pic_pack.load(d)
            for n, e in read["pieces"].items():
                self.assertEqual(again["_pictures"][n].shape[1::-1], tuple(e["size"]))
                self.assertFalse(again["_pictures"][n][[0, 1, -1, -2]][..., 3].any(), n)
            self.assertEqual((read["pieces"]["tail"]["on"], read["pieces"]["tail"]["hangs"]), ("cloth", "head"))
            self.assertTrue(os.path.getsize(os.path.join(d, "raw", "sheet.png")) > 10000)


if __name__ == "__main__":
    unittest.main()
