"""The people of the arcade look: every piece of their clothes has bones that carry it, a pose moves them without breaking, and the sheet keeps its numbers in px of the game."""
import importlib.util
import json
import pathlib
import pickle
import sys
import tempfile
import unittest

HERE = pathlib.Path(__file__).resolve().parents[1] / "arcade"
sys.path.insert(0, str(HERE))
MISSING = [m for m in ("numpy", "PIL") if importlib.util.find_spec(m) is None]


def step(**more):
    """A drawn figure that stands, as kit/draw/tools/bones.gd writes it."""
    s = {"trunk": [0, 37, 0], "head": [2, 62, 0], "weapon": [6, 36, 0], "foot_n": [-10, 3.6, 0], "foot_f": [9, 3.6, 0], "upper_n": [-2, 50, 10], "lower_n": [0, 42, -40], "upper_f": [3, 50, 10], "lower_f": [4, 42, -20],
         "thigh_n": [0, 37, 8], "shin_n": [-4, 20, 14], "thigh_f": [0, 37, -14], "shin_f": [5, 20, -4]}
    return {**s, **more}


@unittest.skipIf(MISSING, f"needs {MISSING}")
class Arcade(unittest.TestCase):
    def test_every_piece_is_carried_and_moves(self):
        import numpy as np
        import cast
        from move import Moved
        cast.Figure.moving, cast.Figure.coarse = True, 3.0
        try:
            for who in ("mira", "hollow"):
                figure, _, face, _ = cast.CAST[who]()
                moved = Moved(figure)
                self.assertIn(face, cast.FACES)
                for name, _, _, _, bones, _ in moved.parts:
                    self.assertTrue(set(bones) <= set(moved.b), f"{who}: {name} hangs on {bones}")
                    if name.startswith(("hardblade", "hardguard", "hardknob", "stick")):
                        self.assertEqual(bones, ["weapon"], f"{who}: {name} goes with the weapon")
                at = {n: p for n, p, _, _ in moved.at(step(trunk=[0, 37, 40]))}
                everything = np.concatenate(list(at.values()))
                self.assertTrue(np.isfinite(everything).all())
                self.assertLess(np.abs(everything).max(), 2.6, f"{who}: nothing flies away")
                self.assertGreater(at["face"][:, 0].mean(), 0.25, f"{who}: who leans forward has the face before the feet")
        finally:
            cast.Figure.moving, cast.Figure.coarse = False, 1.0

    def test_the_sheet_keeps_px_of_the_game(self):
        import numpy as np
        import sheet
        with tempfile.TemporaryDirectory() as desk:
            desk = pathlib.Path(desk)
            im = np.zeros((40, 40, 4), np.uint8)
            im[10:30, 15:25] = (200, 60, 60, 255)
            spots = dict(hand=(24, 20), hand_l=(16, 20), head=(20, 12), neck=(20, 14), hip=(20, 22), foot_r=(17, 29), foot_l=(23, 29), sash=(18, 14), sash_end=(12, 18))
            (desk / "a.pkl").write_bytes(pickle.dumps({("idle", "loop", 0): dict(im=im, feet=(20, 30), **spots)}))
            old = {"hand": [1.0, -4.0], "tip": [11.0, -4.0], "base": [2.0, -4.0], "head": [0.0, -8.0]}
            book = {"clips": {"idle": {"loop": [step()]}}, "sheet": {"height_px": 9, "begins": True, "times": {"idle": {"loop": [0.0]}}, "points": {"idle": {"loop": [old]}}, "ways": {}, "steps": {"idle": {"loop": 9}}, "strides": {}, "body": "abc"}}
            (desk / "b.json").write_text(json.dumps(book))
            self.assertEqual(sheet.main(str(desk), str(desk / "b.json"), str(desk / "hero")), 0)
            made = json.loads((desk / "hero.json").read_text())
        self.assertEqual((made["grain"], made["height_px"], made["body"]), (2, 17, "abc"))
        self.assertEqual(made["clips"]["idle"]["loop"][0][2:], [10, 20, 5, 20])
        now = made["points"]["idle"]["loop"][0]
        self.assertEqual(now["hand"], [2.0, -5.0])
        self.assertEqual([now["tip"][0] - now["hand"][0], now["tip"][1] - now["hand"][1]], [10.0, 0.0], "the weapon reaches as far as before")


@unittest.skipIf(MISSING, f"needs {MISSING}")
class Join(unittest.TestCase):
    """A move goes from one sheet to another, dot for dot, and what was there stays."""

    def test_a_move_goes_over(self):
        import numpy as np
        from PIL import Image
        import join
        with tempfile.TemporaryDirectory() as box:
            for name, clip, c in (("one", "run", 40), ("two", "kick", 200)):
                a = np.zeros((30, 50, 4), np.uint8); a[2:12, 3:23] = [c, 254, 1, 255]; a[4, 5] = [c, 9, 9, 255]
                Image.fromarray(a).save(f"{box}/{name}.png")
                pathlib.Path(f"{box}/{name}.json").write_text(json.dumps({"grain": 2, "height_px": 80, "body": name, "clips": {clip: {"active": [[3, 2, 20, 10, 8, 9]]}}, "points": {clip: {"active": [{"hand": [1, 2]}]}}, "steps": {clip: 4}}))
            self.assertIn("has no", join.join(f"{box}/one", f"{box}/two", ["fly"]))
            self.assertEqual(join.join(f"{box}/one", f"{box}/two", ["kick"], "new"), "")
            now = json.loads(pathlib.Path(f"{box}/one.json").read_text()); im = np.array(Image.open(f"{box}/one.png").convert("RGBA"))
            self.assertEqual([now["body"], sorted(now["clips"]), now["clips"]["run"]["active"], now["steps"]["kick"], now["points"]["kick"]["active"][0]["hand"]], ["new", ["kick", "run"], [[3, 2, 20, 10, 8, 9]], 4, [1, 2]])
            x, y, w, h, fx, fy = now["clips"]["kick"]["active"][0]; self.assertEqual((w, h, fx, fy), (20, 10, 8, 9))
            self.assertTrue((im[y:y + h, x:x + w, 0] == 200).all() and tuple(im[y + 2, x + 2]) == (200, 9, 9, 255) and tuple(im[2, 3]) == (40, 254, 1, 255) and im[0, 0, 3] == 0)


if __name__ == "__main__":
    unittest.main()
