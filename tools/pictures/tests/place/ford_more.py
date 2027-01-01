"""The sample place, painted by code: a river ford between willows on a late summer evening. The seven pictures of an
order, as a picture maker would deliver them, and more for what is to be long: three skies, two of far, middle and near, four of trees, sixteen things.

    python3 tools/pictures/tests/place/ford_more.py <folder>            all of them (about two minutes), or only some: ford_more.py <folder> sky trees

The light comes from the left, low and warm. Far things are pale and rose, near things dark and cool. Big shapes: one high rock, one broken bridge, few trees.
Here: the second eight things, and the table of all pictures. The far half is in ford_far.py, the near one in ford.py.
"""
import math
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import brush as b  # noqa: E402
import ford as f  # noqa: E402
import ford_far as far_  # noqa: E402
from ford_far import BARK, H, LEAF, W, crown, keyed, strokes, trunk  # noqa: E402

ROCK = ["333a5a", "4d5274", "71697f", "9c8080", "cfa282", "f3cf9c"]
MORE = "blooming bush, mossy tree stump, broken cart, broken column, tall flowers, old lantern on a post, some mushrooms, ruined arch"


def _bush(s, rng, x, y):
    for u, v, r, d in ((-0.55, 0.42, 0.55, -0.16), (0.55, 0.40, 0.52, -0.20), (0.0, 0.62, 0.66, -0.10)):
        crown(s, rng, x + u * 130, y - v * 170, r * 170, r * 130, LEAF, 9, 1300, 1.0, d + 0.06)
    for _ in range(74):                                                                    # its blooms, in families, most on the lit side
        a, d = rng.uniform(0, 2 * math.pi), rng.random() ** 0.7
        px, py = x - 18 + math.cos(a) * d * 150, y - 104 + math.sin(a) * d * 82
        lit = 0.62 - 0.30 * math.cos(a) * d - 0.25 * math.sin(a) * d
        for k in range(7):
            s.leaf(px + rng.normal(0, 7), py + rng.normal(0, 6), rng.uniform(0, 3), 10, 7, b.ramp(f.ROSE, np.float32(lit + rng.normal(0, 0.12))))


def _stump(s, rng, x, y):
    for side in (-1.0, -0.55, 0.5, 1.0):
        trunk(s, rng, [(x + side * 38, y - 52), (x + side * 82, y - 10), (x + side * 142, y + 10)], [44, 30, 7])
    trunk(s, rng, [(x, y + 4), (x - 4, y - 70), (x + 4, y - 142)], [156, 122, 116])
    s.shape([(x + 78 * math.cos(t), y + 3 + 10 * math.sin(t)) for t in np.linspace(0, math.pi, 20)], b.ramp(BARK, np.float32(0.14)))
    s.shape([(x + 4 + 62 * math.cos(t), y - 142 + 17 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 40)], b.ramp(BARK, np.float32(0.92)))
    for r, c in ((48, 0.70), (35, 0.86), (22, 0.66), (10, 0.84)):
        s.shape([(x + 2 + r * math.cos(t), y - 142 + 0.27 * r * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 30)], b.ramp(BARK, np.float32(c)))
    s.shape([(x + 40, y - 150), (x + 66, y - 186), (x + 72, y - 140), (x + 62, y - 118)], b.ramp(BARK, np.float32(0.45)))        # where it broke
    for _ in range(420):
        q = min(0.95, abs(rng.normal(0, 0.42)))
        s.leaf(x - 54 + 60 * q + rng.normal(0, 10), y - 138 + q * 150, rng.uniform(1, 2.2), 11, 6.5, b.ramp(LEAF[:-1], np.float32(0.74 - 0.45 * q + rng.normal(0, 0.12))))


def _wheel(s, rng, x, y, r, tilt=1.0):
    at = lambda q, k: (x + r * k * tilt * math.cos(q), y + r * k * math.sin(q))
    for i in range(10):
        q = 2 * math.pi * (i + 0.3) / 10
        if i != 3:                                                                         # one spoke is gone
            s.limb([at(q, 0.1), at(q, 0.9)], [r * 0.10, r * 0.085], b.ramp(BARK, np.float32(0.44 - 0.30 * math.cos(q) * math.sin(q))))
    ring = np.linspace(0, 2 * math.pi, 80)
    for k, w, c in ((0.93, 0.17, 0.20), (0.95, 0.10, 0.46)):
        for u, v in zip(ring, ring[1:]):
            s.limb([at(u, k), at(v + 0.02, k)], [r * w, r * w], b.ramp(BARK, np.float32(c + 0.34 * max(0, -math.cos(u) * 0.8 - math.sin(u) * 0.6))))
    s.shape([at(q, 0.17) for q in ring], b.ramp(BARK, np.float32(0.30)))
    s.shape([(px - 3, py - 3) for px, py in (at(q, 0.11) for q in ring)], b.ramp(BARK, np.float32(0.86)))


def _cart(s, rng, x, y):
    lean = lambda u, v: (x + u + 0.16 * v * 0.2, y - v + u * 0.20)                          # it sank on one side
    _wheel(s, rng, x + 92, y - 74, 72, 0.96)
    trunk(s, rng, [lean(-150, 66), lean(10, 74), lean(172, 84)], [17, 19, 16])
    trunk(s, rng, [lean(-150, 66), lean(-196, 40), lean(-236, 6)], [15, 12, 9])              # the pole lies in the grass
    for row in range(4):
        for u0, u1 in ((-140, -40), (-42, 62), (60, 166)):
            if (row, u0) in ((3, 60), (2, 60)):
                continue
            c = 0.70 - 0.0016 * (u0 + 140) + rng.normal(0, 0.06) + 0.05 * row
            p = [lean(u0, 92 + row * 23), lean(u1, 92 + row * 23 + rng.normal(0, 2)), lean(u1 + rng.normal(0, 5), 113 + row * 23), lean(u0 + rng.normal(0, 3), 113 + row * 23)]
            s.shape(p, b.ramp(BARK, np.float32(c)))
            s.limb([p[3], p[2]], [3.5, 2.5], b.ramp(BARK, np.float32(c + 0.22)))
            s.limb([p[0], p[1]], [3.5, 2.5], b.ramp(BARK, np.float32(0.12)))
    for u, top in ((-136, 204), (-38, 198), (62, 160), (160, 122)):
        trunk(s, rng, [lean(u, 74), lean(u + 2, top * 0.6 + 30), lean(u + 4, top)], [15, 14, 12])
    for _ in range(300):                                                                   # hay is left on it, and it grows green
        u = rng.uniform(-130, 30)
        s.leaf(*lean(u, 186 + 26 * math.exp(-((u + 60) / 60) ** 2) * rng.random()), rng.normal(0.1, 0.5), rng.uniform(14, 30), 3.2, b.ramp(["6b5560", "b98a62", "f0c47c", "fff0b8"], np.float32(rng.uniform(0.2, 1.0) - u / 400)))
    _wheel(s, rng, x - 74, y - 70, 78, 0.98)


def _column(s, rng, x, y):
    """Two pieces of what held a roof once: one stands, one lies."""
    def drum(px, py, r, high, shift=0.0):
        for i in range(9):                                                                 # flutes, each its own light
            u0, u1 = -math.cos(math.pi * i / 9), -math.cos(math.pi * (i + 1) / 9)
            lit = 0.60 - 0.42 * (u0 + u1) / 2 + shift + rng.normal(0, 0.03)
            s.shape([(px + u0 * r, py), (px + u1 * r, py), (px + u1 * r, py - high), (px + u0 * r, py - high)], b.ramp(ROCK, np.float32(lit)))
            s.limb([(px + u1 * r, py), (px + u1 * r, py - high)], [2.4, 2.4], b.ramp(ROCK, np.float32(lit - 0.26)))
    for k, (w, h) in enumerate(((84, 26), (72, 20))):
        y0 = y - (0, 26)[k]
        s.shape([(x - w, y0), (x + w, y0), (x + w, y0 - h), (x - w, y0 - h)], b.ramp(ROCK, np.float32(0.50)))
        s.shape([(x + w * 0.2, y0), (x + w, y0), (x + w, y0 - h), (x + w * 0.4, y0 - h)], b.ramp(ROCK, np.float32(0.26)))
        s.limb([(x - w, y0 - h), (x + w, y0 - h)], [6, 4], b.ramp(ROCK, np.float32(0.92)))
    for i, (r, h) in enumerate(((56, 96), (55, 104), (53, 92))):
        drum(x + (0, 5, -2)[i], y - 46 - (0, 98, 204)[i], r, h)
        s.limb([(x - r, y - 46 - (0, 98, 204)[i]), (x + r, y - 46 - (0, 98, 204)[i])], [4, 4], b.ramp(ROCK, np.float32(0.10)))
    top = y - 342                                                                          # the broken head
    s.shape([(x - 55, top + 8), (x - 48, top - 30), (x - 26, top - 12), (x - 8, top - 44), (x + 12, top - 18), (x + 30, top - 26), (x + 51, top + 8)], b.ramp(ROCK, np.float32(0.74)))
    s.shape([(x + 4, top + 8), (x + 12, top - 18), (x + 30, top - 26), (x + 51, top + 8)], b.ramp(ROCK, np.float32(0.34)))
    for _ in range(480):                                                                   # ivy climbs round it
        v = rng.random()
        u = math.sin(v * 5.2 + 0.6) * 46 + rng.normal(0, 11 - 5 * v)
        s.leaf(x + u, y - 30 - v * 320, rng.uniform(0.8, 2.4), 13, 8, b.ramp(LEAF, np.float32(0.62 - u / 110 + rng.normal(0, 0.13))))


def _flowers(s, rng, x, y):
    for i in range(60):
        q = rng.normal(0, 0.5)
        h = rng.uniform(60, 190)
        s.blade(x + q * 90, y + rng.uniform(-4, 6), h, rng.normal(q * 0.5, 0.2) * h, rng.uniform(6, 13), b.ramp(LEAF[:-1], np.float32(0.44 - 0.22 * q + rng.normal(0, 0.14))))
    for q, h in sorted(((rng.normal(0, 0.42), rng.uniform(190, 400)) for _ in range(9)), key=lambda t: -t[1]):
        way = b.curve([(x + q * 60, y), (x + q * 120, y - h * 0.5), (x + q * 190 + rng.normal(0, 8), y - h)])
        s.limb(way, np.linspace(5, 2.4, len(way)), b.ramp(LEAF, np.float32(0.52)))
        for j in range(24):                                                                # bells round the stalk, large below, buds on top
            v = 0.42 + 0.58 * j / 26
            px, py = way[int(v * (len(way) - 1))]
            for side in (-1, 1):
                w = 13 * (1.22 - v)
                s.leaf(px + side * w * 0.8, py + rng.normal(0, 2), 1.57 - side * 0.7, 19 * (1.35 - v), 11 * (1.3 - v), b.ramp(["474f86", "6670b0", "9490cc", "cfb0c4", "ffe3c4"], np.float32(0.36 - side * 0.24 - q * 0.12 + 0.22 * v + rng.normal(0, 0.10))))


def _lantern(s, rng, x, y):
    trunk(s, rng, [(x, y + 6), (x + 3, y - 170), (x - 4, y - 372)], [30, 23, 20])
    trunk(s, rng, [(x - 8, y - 344), (x + 44, y - 356), (x + 92, y - 348)], [15, 13, 10])
    trunk(s, rng, [(x + 2, y - 290), (x + 30, y - 322), (x + 52, y - 350)], [10, 9, 8])
    lx, ly = x + 78, y - 318
    s.limb([(lx, y - 350), (lx, ly - 14)], [3, 3], b.hexa("2c2a40"))
    s.shape([(lx - 8, ly - 26), (lx + 8, ly - 26), (lx + 32, ly - 4), (lx - 32, ly - 4)], b.hexa("4a4157"))
    s.limb([(lx - 32, ly - 4), (lx - 8, ly - 26)], [4, 4], b.hexa("d9a274"))
    s.shape([(lx - 24, ly - 4), (lx + 24, ly - 4), (lx + 19, ly + 54), (lx - 19, ly + 54)], b.hexa("ffd27e"))
    s.shape([(lx - 14, ly + 6), (lx + 14, ly + 6), (lx + 10, ly + 48), (lx - 10, ly + 48)], b.hexa("fff3c8"))
    for u in (-24, 0, 24):
        s.limb([(lx + u, ly - 4), (lx + u * 0.8, ly + 54)], [4.5, 4.5], b.hexa("33304a"))
    s.shape([(lx - 25, ly + 52), (lx + 25, ly + 52), (lx + 18, ly + 64), (lx - 18, ly + 64)], b.hexa("4a4157"))
    for _ in range(170):
        v = rng.beta(1.2, 2.2)
        s.leaf(x + math.sin(v * 11) * 13 + rng.normal(0, 5), y - 6 - v * 270, rng.uniform(0.8, 2.4), 11, 7, b.ramp(LEAF, np.float32(0.58 - 0.2 * math.sin(v * 11) + rng.normal(0, 0.13))))


def _mushrooms(s, rng, x, y):
    for px, h, r in ((-62, 74, 36), (74, 62, 32), (-6, 132, 62), (34, 44, 24), (-98, 38, 20)):
        way = b.curve([(x + px, y + 4), (x + px + 4, y - h * 0.5), (x + px, y - h)])
        s.limb(way, np.linspace(r * 0.52, r * 0.34, len(way)), b.hexa("a58f98"))
        s.limb(way - [r * 0.09, 0], np.linspace(r * 0.24, r * 0.15, len(way)), b.hexa("f6dfbd"))
        cy = y - h
        s.shape([(x + px + r * math.cos(t), cy + r * 0.20 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 40)], b.hexa("5c4658"))
        for k in np.linspace(0, 1, 9):                                                     # the hat, from its shade to its light
            c = b.ramp(["5b3448", "94474a", "c96d50", "f0a468", "ffd99a"], np.float32(0.16 + 0.80 * k))
            w = r * (1 - 0.68 * k)
            s.shape([(x + px - r * 0.34 * k + w * math.cos(t), cy - r * 0.24 * k - (r * 0.80 * (1 - 0.55 * k)) * max(0, math.sin(t)) + r * 0.10 * max(0, -math.sin(t)) * (1 - k)) for t in np.linspace(0, 2 * math.pi, 40)], c)
        for _ in range(int(r / 5)):
            t, d = rng.uniform(0.5, 2.7), rng.uniform(0.35, 0.8)
            s.leaf(x + px + math.cos(t) * d * r, cy - math.sin(t) * d * r * 0.72, 0, r * 0.22, r * 0.14, b.hexa("ffeccb"))


def _arch(s, rng, x, y):
    """A gate that leads nowhere any more, one shoulder is gone. Each stone has its own light."""
    def block(p, lit):
        p = [(a + rng.normal(0, 1.6), c + rng.normal(0, 1.6)) for a, c in p]
        s.shape(p, b.ramp(ROCK, np.float32(lit + rng.normal(0, 0.07))))
        s.limb([p[3], p[2]], [4, 3], b.ramp(ROCK, np.float32(lit + 0.26)))
        s.limb([p[1], p[2]], [3.5, 3.5], b.ramp(ROCK, np.float32(0.08)))
        s.limb([p[0], p[1]], [3.5, 3.5], b.ramp(ROCK, np.float32(0.06)))
    for side, rows in ((-1, 7), (1, 7)):
        for i in range(rows):
            y1, w = y - i * 33, 36 + (10 if i == 0 else 0)
            cx = x + side * 112
            cut = rng.uniform(-0.3, 0.3) * w
            block([(cx - w, y1), (cx + cut, y1), (cx + cut, y1 - 32), (cx - w, y1 - 32)], 0.72 - 0.10 * (side > 0))
            block([(cx + cut, y1), (cx + w, y1), (cx + w, y1 - 32), (cx + cut, y1 - 32)], 0.42)
    cy = y - 231
    for i in range(11):
        t0, t1 = math.pi * (1 - i / 11), math.pi * (1 - (i + 1) / 11)
        if i in (7,):
            continue
        r0, r1 = 77, 150 + (8 if i % 2 else 0)
        block([(x + r0 * math.cos(t0), cy - r0 * math.sin(t0)), (x + r0 * math.cos(t1), cy - r0 * math.sin(t1)), (x + r1 * math.cos(t1), cy - r1 * math.sin(t1)), (x + r1 * math.cos(t0), cy - r1 * math.sin(t0))], 0.50 - 0.30 * math.cos((t0 + t1) / 2) * -1)
    for cx, half, drop in ((-60, 60, 90), (10, 50, 46), (-130, 24, 150)):                  # what grows on it, and hangs
        for _ in range(230):
            u = rng.normal(0, 0.5) * half
            q = rng.random() ** 1.7 * drop * math.exp(-(u / half) ** 2)
            top = cy - math.sqrt(max(0, 152 ** 2 - min(150, abs(cx + u)) ** 2)) if abs(cx + u) < 150 else cy
            s.leaf(x + cx + u, top + q - 4, rng.uniform(0.8, 2.3), 13, 8, b.ramp(LEAF, np.float32(0.68 - q / 200 - u / 200 + rng.normal(0, 0.13))))


def props_2(rng):
    """Eight things that nobody has seen before the first eight come back."""
    s, foot = b.Sheet(W, H), lambda i: ((i % 4 + 0.5) * W / 4, (i // 4) * H / 2 + H / 2 * 0.90)
    for i, (thing, half) in enumerate(((_bush, 130), (_stump, 100), (_cart, 0), (_column, 90), (_flowers, 70), (_lantern, 34), (_mushrooms, 90), (_arch, 0))):
        thing(s, rng, *foot(i))
        for dx in ((-112, 112) if i == 7 else (-150, 60) if i == 2 else (0,)):
            f.tuft(s, rng, foot(i)[0] + dx, foot(i)[1], half or 52, 66 if half else 44, 28)
    rgb, a = s.rgba()
    rgb = np.clip(rgb + (b.noise((H, W), 60, rng, 4)[..., None] - 0.5) * 0.10, 0, 1)
    return keyed(strokes(rgb, a, rng, (8, 5, 3), 0.018, 0.0, 0.012, 3, 0.75), a)


ALL = {"sky": far_.sky, "sky_2": far_.sky_2, "sky_3": far_.sky_3, "far": far_.far, "far_2": far_.far_2, "middle": far_.middle, "middle_2": far_.middle_2,
       "trees": f.trees, "trees_2": f.trees_2, "trees_3": f.trees_3, "trees_4": f.trees_4, "props": f.props, "props_2": props_2, "ground": f.ground, "near": f.near, "near_2": f.near_2}


def paint(name, seed=7):
    out = ALL[name](np.random.default_rng([seed, sum(map(ord, name))]))
    return Image.fromarray(np.uint8(np.clip(out, 0, 1) * 255 + 0.5))


if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    for n in sys.argv[2:] or list(ALL):
        paint(n).save(os.path.join(sys.argv[1], n + ".png"))
        print(n)
