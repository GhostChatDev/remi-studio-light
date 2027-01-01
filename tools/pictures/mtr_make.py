#!/usr/bin/env python3
"""Paints the sheets of a matter a hand can turn into: ice, water, fire, earth, wind, light, or one of your own. Natural and painted, no outline round it. Needs Pillow, numpy and scipy.

    python3 tools/pictures/mtr_make.py ice --out <game>/art/matter                                the ice of the studio anew
    python3 tools/pictures/mtr_make.py all --out proof/arcade/kit/matter/sheets                   the six the kit has
    python3 tools/pictures/mtr_make.py lava --like fire --out <game>/art/matter --tones "#2a0a08 #a81c10 #ff5a1e #ffb04a #fff0c0" --seed 12
Words: --tones five colours from the darkest to white; --seed another one of the same kind; --size px of one picture of the blade (512; 256 for small heroes);
       --like which of the six it is painted and moves like, when the name is a new one; --brush a file with your own painters (blade, skin ... as in mtr_ice.py), what it lacks comes from --like;
       --look a picture to look at: day, night, black shapes.   `list` names the six.

Made are <name>.webp (the blade in four pictures, what grows over a foe, its pieces, what falls), <name>.json (where each is) and <name>_skin.webp (the arm; its fourth number is height, not cover)."""
import argparse
import importlib.util
import json
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mtr_air as A                                      # noqa: E402
import mtr_flow as F                                     # noqa: E402
import mtr_ice as I                                      # noqa: E402
from mtr_brush import Pic, image, rgb, smooth            # noqa: E402

VERSION = 1
BLADE = (512, 176)
GROWN = 300
SIX = {
    "ice": "#123a6b #2f7fbe #7cc4ea #c9ecfa #ffffff",
    "water": "#0a3163 #1766ad #3fa4dc #a5e2f7 #ffffff",
    "fire": "#6b1206 #d23a0c #ff8a1e #ffd257 #fff6d2",
    "earth": "#2a1c16 #6b4a33 #a67c52 #d6b284 #f4dfb8",
    "wind": "#245c58 #4fa493 #a3dbc6 #e0f6ea #ffffff",
    "light": "#e08a12 #ffc02e #ffe27a #fff6cf #ffffff",
}
SEEDS = {"ice": 3, "water": 3, "fire": 3, "earth": 3, "wind": 3, "light": 3}


def painters(like, brush=None):
    """What paints each part of a matter."""
    out = {}
    for m in (I, F, A):
        for part in ("blade", "skin", "grown", "bed", "burst", "bit", "spot", "lump", "sprout"):
            if hasattr(m, f"{like}_{part}"):
                out[part] = getattr(m, f"{like}_{part}")
    if brush:
        spec = importlib.util.spec_from_file_location("own_matter", brush)
        own = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(own)
        out.update({p: getattr(own, p) for p in ("blade", "skin", "grown", "bed", "burst", "bit", "spot", "lump", "sprout") if hasattr(own, p)})
    return out


class Sheet:
    """Lays pictures side by side on shelves, the tall ones first."""

    def __init__(self, wide):
        self.wide, self.list = wide, []

    def add(self, a):
        self.list.append(a)
        return len(self.list) - 1

    def done(self, room=8):
        at, x, y, high = [None] * len(self.list), 0, 0, 0
        for i in sorted(range(len(self.list)), key=lambda i: -self.list[i].shape[0]):
            h, w = self.list[i].shape[:2]
            if x + w > self.wide:
                x, y, high = 0, y + high, 0
            at[i] = [x, y, w, h]
            x, high = x + w + room, max(high, h + room)
        sheet = np.zeros((-(-(y + high) // 8) * 8, self.wide, 4))
        for i, (x, y, w, h) in enumerate(at):
            sheet[y:y + h, x:x + w] = self.list[i]
        return sheet, at


def trimmed(a, room=2):
    """Only what is there, and where its left upper corner was."""
    ys, xs = np.where(a[..., 3] > 0.02)
    if not len(ys):
        return a[:4, :4], (0, 0)
    y0, y1, x0, x1 = max(ys.min() - room, 0), min(ys.max() + room + 1, a.shape[0]), max(xs.min() - room, 0), min(xs.max() + room + 1, a.shape[1])
    b = a[y0:y1, x0:x1].copy()
    b[:1], b[-1:], b[:, :1], b[:, -1:] = 0, 0, 0, 0
    return b, (x0, y0)


def lies(a):
    """Radians its long way is turned, from the picture itself: so that what comes down can lie flat."""
    m = a[..., 3]
    y, x = np.mgrid[0:m.shape[0], 0:m.shape[1]].astype(float)
    y, x = y - (y * m).sum() / m.sum(), x - (x * m).sum() / m.sum()
    return 0.5 * np.arctan2(2 * (x * y * m).sum(), ((x * x - y * y) * m).sum())


def make(name, like, tones, seed, size=512, brush=None, say=lambda t: None, more=3):
    px = size / BLADE[0]
    t = [rgb(c) for c in tones]
    paint = painters(like, brush)
    s = Sheet(size * 2 + 8)
    row = {"kind": "matter", "version": VERSION, "name": name, "like": like, "tones": list(tones), "seed": seed, "px": px}
    use = {}

    def one(w, h, f, *more_, lay=None):
        p = Pic(w, h, px, lay or more)
        f(p, t, *more_)
        return p.done()

    say(f"{name}: the blade")
    use["blade"] = [s.add(one(*BLADE, paint["blade"], k, seed)) for k in range(4)]
    say(f"{name}: what grows and breaks")
    pieces = []
    if "burst" in paint:                                  # it has no pieces: water and wind
        use["grown"] = s.add(one(GROWN, GROWN, paint["grown"], seed, lay=2))
        use["burst"] = [s.add(one(GROWN, GROWN, paint["burst"], n, seed, lay=2)) for n in range(4)]
    else:
        whole, parts = paint["grown"](GROWN, GROWN, px, 2, t, seed, Pic)
        use["grown"] = s.add(whole.done())
        for p, _, of in parts:
            a, (x, y) = trimmed(p.done(0))
            mid = ((x + a.shape[1] / 2) / px - I.HIT[0], (y + a.shape[0] / 2) / px - I.HIT[1])
            pieces.append({"n": s.add(a), "home": [round(mid[0] / GROWN, 4), round(mid[1] / GROWN, 4)], "axis": round(float(lies(a)), 3), "of": int(of)})
    if "bed" in paint:
        use["bed"] = s.add(one(GROWN, GROWN, paint["bed"], seed, lay=1))
    say(f"{name}: the small things")
    use["bits"] = [s.add(one(40, 40, paint["bit"], n, seed)) for n in range(4)]
    if "spot" in paint:
        use["spot"] = s.add(one(80, 40, paint["spot"], seed))
    use["sprout"] = [s.add(one(100, 64, paint["sprout"], n, seed)) for n in range(3)]
    use["lump"] = s.add(one(96, 96, paint["lump"], seed))
    use["puff"] = s.add(one(200, 200, lambda p, t_: A.puff(p, t_, seed + 2, 1.0 if like == "fire" else 0.0, {"light": 0.7, "wind": 0.35}.get(like, 0.92)), lay=2))

    def glow(p, t_):
        r = np.hypot(p.x - 32, p.y - 32) / 30
        p.lay(smooth(1, 0, r) ** 1.6, t_[{"fire": 2, "light": 1}.get(like, 3)] * 0.5 + t_[{"fire": 3, "light": 2}.get(like, 3)] * 0.5)
    use["glow"] = s.add(one(64, 64, glow))
    sheet, at = s.done()
    row["sheet"] = [sheet.shape[1], sheet.shape[0]]
    for k, v in use.items():
        row[k] = [at[i] for i in v] if isinstance(v, list) else at[v]
    row["pieces"] = [{"at": at[p.pop("n")], **p} for p in pieces]
    say(f"{name}: the arm")
    p = Pic(256, 128, px, 2)
    a = paint["skin"](p, t, seed)
    return image(sheet), image(a.reshape(a.shape[0] // 2, 2, a.shape[1] // 2, 2, 4).mean((1, 3))), row


def look(made, file):
    """Each of them by day, by night and as a black shape, the skin and the pieces."""
    rows = []
    for name, (sheet, skin, row) in made.items():
        cell = [sheet.crop((x, y, x + w, y + h)).resize((384, 132), Image.LANCZOS) for x, y, w, h in row["blade"][:1]][0]
        line = Image.new("RGB", (384 * 3 + 256, 150), "#8fa09a")
        for i, back in enumerate(("#a9c3cf", "#23283f", "#f0ece2")):
            line.paste(back, (i * 384, 0, i * 384 + 384, 150))
            line.paste(cell if i < 2 else Image.new("RGB", cell.size, "#15151c"), (i * 384, 9), cell)
        line.paste(skin.convert("RGB").resize((256, 128)), (384 * 3, 11))
        rows.append(line)
    out = Image.new("RGB", (rows[0].width, 150 * len(rows)))
    for i, r in enumerate(rows):
        out.paste(r, (0, i * 150))
    out.save(file)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("name", help="ice, water, fire, earth, wind, light, all, list, or a new one")
    ap.add_argument("--out", default=".")
    ap.add_argument("--like", choices=list(SIX))
    ap.add_argument("--tones", default="")
    ap.add_argument("--seed", type=int)
    ap.add_argument("--size", type=int, default=512)
    ap.add_argument("--brush")
    ap.add_argument("--look")
    a = ap.parse_args(argv)
    if a.name == "list":
        print("\n".join(f"{n}: {t}" for n, t in SIX.items()))
        return 0
    names = list(SIX) if a.name == "all" else a.name.split(",")
    tones = a.tones.replace(",", " ").split()
    wrong = ("a name is small letters, numbers and _" if any(not n.replace("_", "").isalnum() or n != n.lower() for n in names) else
             f"{a.name} is none of the six: say --like, one of {', '.join(SIX)}" if not a.like and any(n not in SIX for n in names) else
             "--tones wants five colours from dark to white, as #123a6b" if tones and (len(tones) != 5 or any(len(c) != 7 or c[0] != "#" or any(x not in "0123456789abcdefABCDEF" for x in c[1:]) for c in tones)) else
             "--size is 128 to 1024, a number that 32 goes into" if not 128 <= a.size <= 1024 or a.size % 32 else "")
    if wrong:
        print(wrong, file=sys.stderr)
        return 2
    os.makedirs(a.out, exist_ok=True)
    made = {}
    for n in names:
        like = a.like or n
        sheet, skin, row = make(n, like, tones or SIX[like].split(), a.seed if a.seed is not None else SEEDS[like], a.size, a.brush, lambda t: print(t, flush=True))
        sheet.save(os.path.join(a.out, f"{n}.webp"), quality=90, method=6, exact=False)
        skin.save(os.path.join(a.out, f"{n}_skin.webp"), lossless=True, method=4, exact=True)      # or its two ends would not meet
        with open(os.path.join(a.out, f"{n}.json"), "w") as f:
            json.dump(row, f, indent=None, separators=(",", ":"))
            f.write("\n")
        made[n] = (sheet, skin, row)
    if a.look:
        look(made, a.look)
    print("MADE " + " ".join(names))
    return 0


if __name__ == "__main__":
    sys.exit(main())
