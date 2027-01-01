"""The words for the picture maker: whole, in the fixed order, with nothing forgotten that a cut needs."""
import os
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
import pic_body
import pic_order

QUAY = pic_order.order("a courier of the salt marsh", weapon="broad short sword", cloth=["long tail of white hair", "coat skirt", "ochre scarf"])


class Order(unittest.TestCase):
    def test_the_twelve_places(self):
        self.assertEqual(QUAY["cells"], ["head", "trunk", "upper", "lower", "hand", "thigh", "shin", "foot", "weapon", "tail", "coat", "scarf"])
        text = pic_order.pieces(QUAY)
        for i in range(12):
            self.assertIn("\n%d. row %d, column %d: " % (i + 1, i // 4 + 1, i % 4 + 1), text)
        for must in ("exactly 12", "faces RIGHT", "STRAIGHT DOWN", "ROUND at both joints", "#ff00ff", "No floor, no shadow", "upper left", "The same scale", "broad short sword", "drawn whole, also where"):
            self.assertIn(must, text)

    def test_less_cloth_and_no_weapon(self):
        o = pic_order.order("a monk", weapon="none", cloth=["torn red cape"])
        self.assertEqual(o["cells"][8:], ["cape", "hand_f", None, None])
        self.assertIn("exactly 10", pic_order.pieces(o))
        self.assertIn("EMPTY", pic_order.pieces(o))
        self.assertNotIn("weapon", pic_order.whole(o).lower())

    def test_green_ground_for_a_pink_hero(self):
        o = pic_order.order("a rose knight", key="green")
        for text in (pic_order.whole(o), pic_order.pieces(o), pic_order.again(o, "shin"), pic_order.pose(o, "running")):
            self.assertIn("#00ff00", text)
            self.assertNotIn("ff00ff", text)

    def test_cloth_words(self):
        for words, name in (("a torn red cape", "cape"), ("Braid", "tail"), ("quilted coat-skirt", "coat"), ("two antennae", "antennae")):
            self.assertEqual(pic_body.cloth_name(words), name)
        self.assertEqual(pic_body.kind("antennae")["on"], "cloth")
        self.assertEqual(pic_body.kind("thigh_f")["on"], "thigh")

    def test_things_of_the_head_hang_on_the_head(self):
        for words, name in (("a long straw beard", "beard"), ("goatee", "beard"), ("red plume", "plume"), ("two curled horns", "plume"), ("long rabbit ears", "ears")):
            self.assertEqual(pic_body.cloth_name(words), name)
            fact = pic_body.kind(name)
            self.assertEqual((fact["on"], fact["hangs"]), ("head", "head"), words)      # on it: what hangs as a cloth is drawn behind him
            self.assertIn(name.upper(), fact["ask"])
        self.assertEqual(pic_body.cloth_name("heart shaped shawl"), "scarf")

    def test_what_cannot_be_a_piece_is_told(self):
        o = pic_order.order("a clown", weapon="club", cloth=["cape", "scarf", "sash", "long tail of hair"])
        self.assertNotIn("tail", o["cells"])
        self.assertTrue([t for t in o["told"] if "long tail of hair" in t and "order --again tail" in t], o["told"])
        self.assertIn("LONG HAIR", pic_order.again(o, "tail"))
        o = pic_order.order("a clown", cloth=["wide yellow trousers", "bat wings", "red scarf", "blue scarf"])
        self.assertEqual([n for n in o["cells"][8:] if n], ["wings", "scarf", "hand_f"])
        self.assertIn("wide yellow trousers", pic_order.pieces(o) + pic_order.whole(o))
        self.assertEqual(o["cloth"], {"wings": "bat wings", "scarf": "red scarf"})
        for word in ("thigh and shin", "wings.hangs=head", "blue scarf: a second scarf"):
            self.assertTrue([t for t in o["told"] if word in t], (word, o["told"]))
        self.assertEqual(pic_order.order("a clown", cloth=["cape", "scarf"])["told"], [])

    def test_one_piece_again_says_what_was_wrong(self):
        text = pic_order.again(QUAY, "shin", "it was too short")
        self.assertIn("LOWER LEG", text)
        self.assertIn("Important: it was too short.", text)


if __name__ == "__main__":
    unittest.main()
