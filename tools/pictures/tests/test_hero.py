"""The commands, as an agent that knows nothing calls them: each one ends with "next: ..." and leads to a finished pack."""
import contextlib
import io
import json
import os
import sys
import tempfile
import time
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
import hero
import sample_hero


def run(*words):
    """(code, what was printed)"""
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        try:
            code = hero.main([str(w) for w in words])
        except SystemExit as e:
            code = e.code
    return code, out.getvalue()


class Hero(unittest.TestCase):
    def setUp(self):
        self.box = tempfile.TemporaryDirectory()
        self.at = os.path.join(self.box.name, "hero")
        self.addCleanup(self.box.cleanup)

    def led(self, *words, code=0):
        got, text = run(*words)
        self.assertEqual(got, code, text)
        self.assertTrue(text.strip().split("\n")[-1].startswith("next: "), text)
        return text

    def pack(self):
        with open(os.path.join(self.at, "pack.json"), encoding="utf-8") as f:
            return json.load(f)

    def test_the_whole_way(self):
        text = self.led("order", "--who", "a courier of the salt marsh", "--weapon", "broad short sword", "--cloth", "tail of hair, coat skirt, scarf", "--out", self.at)
        self.assertIn('reference "%s/raw/ref.png"' % self.at, text)
        self.assertIn('aspect "3:4"', text)
        self.assertTrue(os.path.isfile(os.path.join(self.at, "raw", ".gdignore")))
        raw = os.path.join(self.at, "raw", "pieces.png")
        sample_hero.make(1024).image.save(raw)
        sample_hero.standing(1024).image.save(os.path.join(self.at, "raw", "ref.png"))
        self.assertIn("order --again upper", self.led("cut", raw, "--out", self.at))
        self.assertEqual(len(self.pack()["problems"]), 1)
        # the upper arm alone, in the scale of a single picture
        self.assertIn("UPPER ARM", self.led("order", "--again", "upper", "--why", "it was too big", "--out", self.at))
        paper = sample_hero.Paper(700, 700)
        rgba, a, b = sample_hero.pieces(1.9)["upper"]
        paper.put("upper", rgba, (a, b), 200, 90)
        paper.photo().image.save(os.path.join(self.at, "raw", "upper.png"))
        self.led("cut", os.path.join(self.at, "raw", "upper.png"), "--only", "upper", "--out", self.at)
        self.assertEqual(self.pack()["problems"], [])
        self.assertAlmostEqual(self.pack()["bones"]["upper"], 75, delta=6)

    def test_ok_takes_a_piece_as_it_is(self):
        raw = os.path.join(self.box.name, "raw.png")
        sample_hero.make(1024).image.save(raw)
        self.led("cut", raw, "--out", self.at)
        self.led("check", self.at)
        self.assertEqual(len(self.pack()["problems"]), 1)
        self.led("check", self.at, "--ok", "upper")
        self.assertEqual(self.pack()["problems"], [])
        self.assertIn("too big", self.pack()["accepted"]["upper"][0])
        self.led("joint", self.at, "trunk.from=36,150", "tail.at=-31,-60")
        pack = self.pack()
        self.assertEqual((pack["pieces"]["trunk"]["from"], pack["pieces"]["tail"]["at"], pack["problems"]), ([36.0, 150.0], [-31.0, -60.0], []))

    def test_words_set_by_hand_stay(self):
        """The game reads more words than this tool writes (eye, stiff, weight, side ...). No later command may lose one."""
        raw = os.path.join(self.box.name, "raw.png")
        sample_hero.make(1024, usual=False).image.save(raw)
        self.led("cut", raw, "--out", self.at)
        path = os.path.join(self.at, "pack.json")
        pack = self.pack()
        pack["lines"] = "soft"
        pack["pieces"]["head"]["eye"] = [70, 60]
        pack["pieces"]["scarf"].update(hangs="head", at=[-5, 9], stiff=0.5, weight=2, side="f")
        with open(path, "w", encoding="utf-8") as f:
            json.dump(pack, f)
        head = os.path.join(self.box.name, "head.png")
        paper = sample_hero.Paper(700, 700)
        rgba, a, b = sample_hero.pieces(1.0)["head"]
        paper.put("head", rgba, (a, b), 150, 100)
        paper.photo().image.save(head)
        for words in (("check", self.at), ("joint", self.at, "shin.from=26,20", "weapon.size=0.9"), ("cut", head, "--only", "head", "--out", self.at)):
            text = self.led(*words)
            new = self.pack()
            scarf = new["pieces"]["scarf"]
            self.assertEqual((new.get("lines"), scarf["hangs"], scarf["at"], scarf["stiff"], scarf["weight"], scarf["side"]), ("soft", "head", [-5, 9], 0.5, 2, "f"), words)
            for i in (0, 1):
                self.assertAlmostEqual(new["pieces"]["head"]["eye"][i], (70, 60)[i], delta=4)
        self.assertIn("head: I put its eye", text)
        self.led("joint", self.at, "scarf.hangs=trunk", "head.eye=71,61")
        new = self.pack()["pieces"]
        self.assertEqual((new["scarf"]["hangs"], new["head"]["eye"]), ("trunk", [71, 61]))
        self.assertLess(new["scarf"]["at"][1], -100)                # at the neck again

    def test_wrong_words_get_help(self):
        self.led("cut", "nothing.png", code=1)
        self.led("order", code=1)
        self.led("check", self.box.name, code=1)
        self.led("order", "--again", "shin", "--out", self.at, code=1)

    def test_a_big_picture_in_time(self):
        raw = os.path.join(self.box.name, "raw.jpg")
        sample_hero.make(2048).image.save(raw, quality=92)
        start = time.process_time()
        self.led("cut", raw, "--out", self.at)
        self.assertLess(time.process_time() - start, 15)


if __name__ == "__main__":
    unittest.main()
