"""The near half of the sample place (see ford_more.py): trees, things, the ground, what stands before the eye."""
import math
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import brush as b  # noqa: E402
from ford_far import BARK, H, LEAF, W, crest_line, crown, keyed, strokes, trunk  # noqa: E402


def cascade(s, rng, cx, cy, rx, drop, shift=0.0, strands=70, wind=0.0, colours=None):
    """What makes a willow: twigs that spring out of one place and then hang straight down, thin and long, with light between them."""
    colours = colours or LEAF
    us = np.sort(np.clip(rng.normal(0, 0.55, strands), -1.15, 1.15))
    for u in us[np.argsort(-np.abs(us) + rng.normal(0, 0.5, strands))]:
        long_ = drop * rng.uniform(0.45, 1.05) * (1 - 0.22 * abs(u)) * (1 + 0.22 * math.sin(u * 9 + cx))
        own = rng.normal(0, 0.085)
        n = max(6, int(long_ / 10))
        q = np.linspace(0, 1, n)
        out = np.sin(np.minimum(q * 2.4, 1) * math.pi / 2)
        xs = cx + u * rx * out + wind * q ** 2 * long_ * 0.25 + rng.normal(0, 1.5)
        ys = cy + u * u * rx * 0.42 * out + long_ * np.maximum(q - 0.10, 0) ** 1.15
        way = np.arctan2(np.gradient(ys), np.gradient(xs))
        lit = 0.40 + shift + own - 0.40 * u + 0.30 * (1 - q) ** 1.6 - 0.12 * q
        s.limb(np.stack([xs, ys], 1), np.linspace(2.2, 0.9, n), b.ramp(colours, np.float32(0.16 + shift * 0.4 + 0.3 * max(0, lit[n // 2] - 0.4))))
        for i in range(n):
            big = (1 - 0.52 * q[i]) * rng.uniform(0.7, 1.25)
            for side in ((-1, 1) if q[i] < 0.75 else (rng.choice((-1, 1)),)):
                s.leaf(xs[i] + side * 2.6 * big, ys[i] + rng.normal(0, 2.5), way[i] - side * 0.30 + rng.normal(0, 0.16), 15 * big, 5.0 * big, b.ramp(colours, np.float32(lit[i] - 0.05 * side + rng.normal(0, 0.05))))


def willow(s, rng, x, y, high, wide, lean=0.0):
    """x, y: the foot. lean: how far the trunk bends to the side, in shares of its height."""
    fork = (x + lean * high * 0.45, y - high * 0.40)
    top = (x + lean * high * 0.8, y - high * 0.93)
    seats = [(top[0], top[1], 0.34, 0.50)]
    for side in (-1, 1):
        for k, (out, up, r, drop) in enumerate(((0.26, 0.86, 0.27, 0.50), (0.44, 0.72, 0.25, 0.50), (0.60, 0.56, 0.20, 0.44))):
            seats.append((top[0] * 0.5 + fork[0] * 0.5 + side * out * wide * rng.uniform(0.85, 1.12), y - high * (up + rng.uniform(-0.05, 0.05)), r * rng.uniform(0.85, 1.2), drop * rng.uniform(0.75, 1.15)))
    for sx, sy, r, drop in seats:                                                          # behind the trunk: dark, cool
        cascade(s, rng, sx + rng.normal(0, 20), sy + high * 0.05, r * wide * 1.1, drop * high * 1.05, -0.27, 60)
    foot = high * 0.095
    for sx, sy, r, drop in seats[1:]:
        mid = ((fork[0] * 0.55 + sx * 0.45), (fork[1] * 0.40 + sy * 0.60) - high * 0.03)
        trunk(s, rng, [fork, mid, (sx, sy + 8)], [foot * 0.50, foot * 0.26, 3])
    trunk(s, rng, [fork, (fork[0] * 0.5 + top[0] * 0.5 + 6, fork[1] * 0.5 + top[1] * 0.5), top], [foot * 0.5, foot * 0.28, 3])
    trunk(s, rng, [(x, y + 14), (x + lean * high * 0.05 - foot * 0.12, y - high * 0.14), (x + lean * high * 0.24, y - high * 0.27), (fork[0], fork[1] - 6)], [foot * 1.45, foot * 0.92, foot * 0.80, foot * 0.74])
    for side in (-1.0, -0.5, 0.45, 1.0):                                                   # roots
        trunk(s, rng, [(x + side * foot * 0.40, y - foot * 0.55), (x + side * foot * 0.85, y - foot * 0.02), (x + side * foot * 1.7, y + 12)], [foot * 0.42, foot * 0.30, foot * 0.08])
    for sx, sy, r, drop in sorted(seats, key=lambda q: -q[1] * 0 - abs(q[0] - top[0])):
        cascade(s, rng, sx, sy, r * wide, drop * high, 0.02 - 0.16 * (sx - x) / wide, 64)


def alder(s, rng, x, y, high, wide, lean=0.0):
    """A tall tree: some leafy masses of different size climb round one trunk, with sky between them."""
    seats = []
    for i, up in enumerate(np.linspace(0.44, 0.93, 8)):
        side = (-1, 1)[i % 2] * rng.uniform(0.55, 1.0) * (0.52 if i < 6 else 0.16) * math.sin(math.pi * min(1, (up - 0.16) / 0.95))
        seats.append((side, up + rng.uniform(-0.03, 0.03), rng.uniform(0.24, 0.36) * (1.12 - 0.42 * up)))
    foot = high * 0.05
    for sx, up, r in seats[::2]:                                                           # the shady side behind
        crown(s, rng, x + sx * wide * 0.5 + lean * high * up + 24, y - high * up + 26, r * wide * 1.3, r * wide * 0.95, LEAF, 9, 700, 0.6, -0.26)
    for sx, up, r in seats:
        trunk(s, rng, [(x + lean * high * 0.3, y - high * max(0.30, up - 0.26)), (x + sx * wide * 0.5 + lean * high * up * 0.9, y - high * (up - 0.07)), (x + sx * wide + lean * high * up, y - high * up)], [foot * 0.5, foot * 0.3, 3])
    trunk(s, rng, [(x, y + 12), (x + lean * high * 0.1, y - high * 0.2), (x + lean * high * 0.5, y - high * 0.55), (x + lean * high, y - high * 0.86)], [foot * 1.5, foot, foot * 0.7, 4])
    for sx, up, r in seats:
        crown(s, rng, x + sx * wide + lean * high * up, y - high * up, r * wide * rng.uniform(1.0, 1.35), r * wide * rng.uniform(0.62, 0.85), LEAF, 10, 1300, 1.0, 0.05 - 0.22 * sx)


def birch(s, rng, x, y, high, lean=0.0):
    """Slender and light: a white trunk with dark scars, thin twigs that hang, and between small bunches of leaves the sky."""
    white, leaf = ["66668a", "a79fb6", "e6d0c2", "ffeed2", "fffaea"], ["3b5a50", "6d7f4c", "b5ab52", "eccd6c", "fff3b4"]
    way = [(x, y + 10), (x + lean * high * 0.12, y - high * 0.30), (x + lean * high * 0.55, y - high * 0.64), (x + lean * high, y - high * 0.97)]
    at = b.curve(way, 32)
    seats = []
    for i, v in enumerate(np.linspace(0.34, 0.96, 15)):
        px, py = at[int(v * (len(at) - 1))]
        out = (-1, 1)[i % 2] * high * 0.25 * math.sin(math.pi * min(1, 0.16 + (1 - v) * 1.15)) * rng.uniform(0.6, 1.1)
        seats.append((px, py, px + out, py - high * rng.uniform(0.02, 0.07), high * rng.uniform(0.040, 0.068)))
    for px, py, qx, qy, r in seats[::2]:                                                   # the shady side behind
        crown(s, rng, qx * 0.7 + px * 0.3 + 14, qy + r * 0.8, r * 1.5, r * 1.2, leaf, 7, 420, 0.6, -0.30)
    for px, py, qx, qy, r in seats:
        trunk(s, rng, [(px, py + high * 0.05), (px * 0.45 + qx * 0.55, py * 0.4 + qy * 0.6), (qx, qy)], [high * 0.012, high * 0.007, 2], white)
    trunk(s, rng, way, [high * 0.052, high * 0.036, high * 0.024, 3], white)
    for _ in range(int(high / 12)):                                                        # the scars: short, across the trunk, more of them near the foot
        v = rng.beta(1.0, 2.2) * 0.8
        px, py = at[int(v * (len(at) - 1))]
        w = high * 0.040 * (1 - 0.7 * v)
        s.leaf(px + rng.uniform(-0.3, 0.3) * w, py, rng.normal(0, 0.12), w * rng.uniform(0.35, 1.0), rng.uniform(4, 9) * high / 700, b.hexa("4a4364"))
    for px, py, qx, qy, r in seats:
        crown(s, rng, qx, qy, r * rng.uniform(1.2, 1.7), r * rng.uniform(0.9, 1.2), leaf, 7, 520, 1.0, 0.04 - 0.3 * (qx - x) / high)
        for _ in range(9):                                                                 # what hangs down from the bunch
            hx, hy, long_ = qx + rng.normal(0, 0.8) * r, qy + r * 0.4, r * rng.uniform(0.9, 2.3)
            lit = 0.56 - 0.35 * (hx - x) / (high * 0.25) + rng.normal(0, 0.10)
            for q in np.arange(0, 1, 9 / long_):
                s.leaf(hx + 6 * q * q, hy + q * long_, 1.4 + rng.normal(0, 0.5), 11 * (1 - 0.4 * q), 5, b.ramp(leaf, np.float32(lit - 0.2 * q + rng.normal(0, 0.07))))


ROSE = ["6a5a78", "a3778a", "dc9c90", "f8c6a6", "fff0d6"]


def blossom(s, rng, x, y, high, wide):
    """An old thorn in late bloom: a bent dark trunk, a low broad crown the colour of the evening, some green in it."""
    trunk(s, rng, [(x, y + 12), (x - high * 0.05, y - high * 0.18), (x + high * 0.06, y - high * 0.36), (x + high * 0.02, y - high * 0.52)], [high * 0.12, high * 0.075, high * 0.06, high * 0.03])
    seats = [(-0.62, 0.55, 0.30), (-0.30, 0.74, 0.34), (0.10, 0.84, 0.34), (0.48, 0.70, 0.32), (0.80, 0.52, 0.25), (-0.92, 0.42, 0.20), (0.20, 0.58, 0.30)]
    for u, v, r in seats:
        trunk(s, rng, [(x + high * 0.03, y - high * 0.34), (x + u * wide * 0.5, y - high * (v * 0.5 + 0.2)), (x + u * wide, y - high * v)], [high * 0.045, high * 0.025, 3])
        crown(s, rng, x + u * wide + 14, y - high * v + 20, r * wide * 1.15, r * wide * 0.85, LEAF, 8, 700, 0.7, -0.16)
    for u, v, r in seats:
        crown(s, rng, x + u * wide, y - high * v, r * wide * 1.15, r * wide * 0.85, ROSE, 7.5, 1100, 0.95, 0.04 - 0.14 * u)
    for _ in range(60):                                                                    # what fell already lies in the grass
        s.leaf(x + rng.normal(0, wide * 0.7), y + rng.uniform(-4, 14), rng.normal(0, 0.4), rng.uniform(5, 9), 3.4, b.ramp(ROSE, np.float32(rng.uniform(0.5, 0.95))))


def old_oak(s, rng, x, y):
    """A broken giant: a hollow stump with one arm that still bears leaves."""
    trunk(s, rng, [(x, y + 14), (x - 6, y - 120), (x + 8, y - 225), (x - 6, y - 300), (x - 22, y - 392)], [150, 98, 92, 58, 6])
    trunk(s, rng, [(x + 14, y - 210), (x + 30, y - 270), (x + 26, y - 322)], [46, 26, 3])
    for side in (-1.0, -0.6, 0.5, 1.0):
        trunk(s, rng, [(x + side * 34, y - 50), (x + side * 80, y - 6), (x + side * 150, y + 12)], [40, 28, 7])
    trunk(s, rng, [(x + 14, y - 220), (x + 120, y - 330), (x + 225, y - 350)], [52, 36, 14])
    trunk(s, rng, [(x + 120, y - 328), (x + 150, y - 400), (x + 190, y - 440)], [24, 16, 5])
    trunk(s, rng, [(x - 26, y - 250), (x - 110, y - 330), (x - 150, y - 320)], [34, 18, 5])
    s.shape([(x + 8, y - 150), (x + 22, y - 186), (x + 34, y - 150), (x + 28, y - 104), (x + 12, y - 100)], b.hexa("1f1d33"))
    for dx, dy, rx, ry, d in ((235, -352, 88, 58, 0.0), (180, -438, 74, 52, 0.06), (120, -372, 60, 44, -0.05), (-152, -330, 46, 34, 0.08), (300, -318, 52, 36, -0.12)):
        crown(s, rng, x + dx, y + dy, rx, ry, LEAF, 9, 1100, 1.0, d)
    for _ in range(190):                                                                  # moss on the lit side, in islands
        v = (int(rng.integers(0, 5)) + rng.normal(0.5, 0.20)) / 5
        s.leaf(x - 50 + 26 * v + abs(rng.normal(0, 11)), y - 10 - v * 230, rng.uniform(1, 2.2), 11, 6, b.ramp(LEAF[:-1], np.float32(0.66 + rng.normal(0, 0.12))))


def bank(rng, line, colours=("16282f", "25444a", "48684f", "a39a50", "f3d277"), tall=34, n=3600, feet=()):
    """The near rim of a layer: grass over a dark bank, so that a tree stands on something."""
    x, y = b.grid((H, W))
    rgb = b.ramp(["3f5f55", "24414a", "172a35"], (y - line[None]) / 150 + (b.noise((H, W), 80, rng, 4, (2, 1)) - 0.5) * 0.7)
    s = b.Sheet(W, H)
    many = np.clip(b.line_noise(W, 210, rng, 4, 0.6) * 1.7 - 0.45, 0.06, 1.2) ** 1.5
    many = many + sum(np.exp(-((np.arange(W) - u * W) / 70) ** 2) * 0.8 for u in feet) if feet else many
    xs = rng.choice(W, n, p=many / many.sum())
    deep = rng.random(n) ** 1.4
    for i in np.argsort(deep):
        px, h = xs[i], tall * rng.uniform(0.45, 1.35) * (0.30 + 1.15 * many[xs[i]] / many.max())
        s.blade(px, line[px] + 6 + deep[i] * 60, h, rng.normal(0.16, 0.28) * h, rng.uniform(2.6, 5.2), b.ramp(colours, np.float32(rng.beta(2, 3.2) + 0.26 - 0.5 * deep[i])))
    return b.over((rgb, b.smooth(y - line[None], -1, 2)), s.rgba())


def trees(rng, part=1):
    """The wood before the river: few trees, each another one, wide gaps for the view."""
    line = crest_line(W, rng, 872, 12, 420)
    s = b.Sheet(W, H)
    at = lambda u: (u * W, line[int(u * W)] + 6)
    if part == 1:
        willow(s, rng, *at(0.325), 800, 680, 0.10)
        alder(s, rng, *at(0.835), 560, 330, -0.03)
    elif part == 2:
        alder(s, rng, *at(0.235), 690, 400, 0.05)
        alder(s, rng, *at(0.335), 430, 270, -0.07)
        old_oak(s, rng, *at(0.79))
    elif part == 3:
        alder(s, rng, *at(0.17), 470, 300, 0.10)
        for u, high, lean in ((0.60, 760, 0.05), (0.655, 640, 0.13), (0.565, 520, -0.12)):
            birch(s, rng, *at(u), high, lean)
    else:
        willow(s, rng, *at(0.33), 690, 560, -0.24)
        blossom(s, rng, *at(0.80), 430, 270)
    out = s.rgba()
    s = b.Sheet(W, H)
    for u, r in (((0.44, 40), (0.50, 26), (0.945, 44), (0.02, 34)), ((0.05, 46), (0.40, 30), (0.56, 38)), ((0.06, 30), (0.31, 44), (0.88, 50), (0.93, 28)), ((0.08, 40), (0.56, 48), (0.62, 30)))[part - 1]:
        crown(s, rng, u * W, line[int(u * W)] - r * 0.4, r * 1.5, r, LEAF, 9, 1100, 1.0, -0.06)
    out = b.over(b.over(out, s.rgba()), bank(rng, line, feet=((0.325, 0.835), (0.235, 0.335, 0.79), (0.17, 0.60), (0.33, 0.80))[part - 1]))
    return keyed(strokes(*out, rng, (11, 6, 3), 0.020, 0.0, 0.012, 3, 0.8), out[1])


def trees_2(rng):
    return trees(rng, 2)


def trees_3(rng):
    return trees(rng, 3)


def trees_4(rng):
    return trees(rng, 4)


def facets(u, v, planes, rough):
    """A body cut out of flat planes, seen from the front: for each pixel (the way its face looks, how deep it stands, distance to the next face)."""
    d = np.stack([(p[3] - p[0] * (u + rough[0]) - p[1] * (v + rough[1])) / p[2] for p in planes])
    first = d.argmin(0)
    z = np.take_along_axis(d, first[None], 0)[0]
    np.put_along_axis(d, first[None], 99, 0)
    return np.array([p[:3] for p in planes], np.float32)[first], z, d.min(0) - z


def stone(rng, wide, high, moss=0.5):
    """A boulder with flat faces and broken edges, each face with the light it gets, moss where rain stays. (colour, alpha) of its own small picture."""
    h, w = int(high * 1.25), int(wide * 1.25)
    x, y = b.grid((h, w))
    u, v = (x - w / 2) / (wide / 2), (y - h * 0.5) / (high / 2)
    planes = [(0.05, -0.10, 0.99, 0.62)]
    for i in range(9):                                                                     # the outline
        a = 2 * math.pi * (i + rng.uniform(-0.28, 0.28)) / 9
        planes.append((math.cos(a) * 0.985, math.sin(a) * 0.985, 0.17, rng.uniform(0.80, 0.98) if math.sin(a) < 0.15 else rng.uniform(1.06, 1.2)))
    planes.append((0.0, 0.985, 0.17, 0.80))                                                # flat where it stands
    for i in range(8):                                                                     # the faces inside it
        a, t = 2 * math.pi * (i + rng.uniform(-0.4, 0.4)) / 8, rng.uniform(0.45, 0.85)
        planes.append((math.cos(a) * t, math.sin(a) * t, math.sqrt(1 - t * t), rng.uniform(0.70, 0.86)))
    rough = [(b.noise((h, w), wide * 0.30, rng, 6, keep=0.6) - 0.5) * 0.26 for _ in range(2)]
    n, z, gap = facets(u, v, planes, rough)
    lit = 0.27 - 0.44 * n[..., 0] - 0.40 * n[..., 1] + 0.10 * n[..., 2]
    lit = lit + (b.noise((h, w), wide * 0.18, rng, 5) - 0.5) * 0.30 - 0.10 * v
    lit = lit + 0.20 * b.smooth(0.07 - gap, 0, 0.07) * (n[..., 0] + n[..., 1] < 0.1)
    crack = np.abs(b.noise((h, w), wide * 0.55, rng, 5) - 0.5)
    lit = lit - 0.30 * b.smooth(0.012 - crack, 0, 0.012)
    rgb = b.ramp(["333a5a", "4d5274", "71697f", "9c8080", "cfa282", "f3cf9c"], 0.10 + lit * 0.86)
    a = b.smooth(z, 0.0, 6.0 / wide)
    if moss:
        wet = b.smooth(-n[..., 1] * 0.8 - v * 0.35 + (b.noise((h, w), wide * 0.25, rng, 5) - 0.5) * 1.6 - 0.75 + moss * 0.75, 0, 0.14)
        rgb = b.mix(rgb, b.ramp(LEAF[:-1], lit * 0.80 + 0.10 + (b.noise((h, w), 9, rng, 2) - 0.5) * 0.5), wet * 0.92)
    return rgb, a


def tuft(s, rng, x, y, half, n=70, tall=26):
    for _ in range(n):
        q = np.clip(rng.normal(0, 0.45), -0.95, 0.95)
        h = tall * rng.uniform(0.6, 1.5) * (1.05 - q * q * 0.6)
        s.blade(x + q * half, y + rng.uniform(-3, 7), h, rng.normal(0.1, 0.3) * h, rng.uniform(2.6, 4.6), b.ramp(LEAF[:-1], np.float32(rng.beta(2, 2.4) - 0.10 * q)))


def props(rng):
    """Eight things on the ground colour, four across and two down: willow, two boulders, reeds, log, waystone, fern, jetty. Each stands on a foot of grass of its own."""
    s, cw, ch = b.Sheet(W, H), W / 4, H / 2
    pics = []

    def put(pic, x, foot):
        rgb, a = pic
        pics.append((rgb, a, int(x - a.shape[1] / 2), int(foot - a.shape[0] * 0.815)))

    foot = lambda i: ((i % 4 + 0.5) * cw, (i // 4) * ch + ch * 0.90)

    x, y = foot(0)
    willow(s, rng, x, y, 420, 250, 0.06)
    tuft(s, rng, x, y, 60)
    x, y = foot(3)                                                                         # reeds
    for i in range(64):
        q, h = rng.normal(0, 0.5), rng.uniform(150, 370)
        s.blade(x + q * 70, y + rng.uniform(-4, 6), h * math.exp(-q * q * 0.5), rng.normal(q * 0.35, 0.10) * h * 0.6, rng.uniform(5, 9), b.ramp(LEAF[:-1], np.float32(0.42 - 0.25 * q + rng.normal(0, 0.16))))
    for i in range(7):
        q, h = rng.normal(0, 0.45), rng.uniform(270, 400)
        tip = (x + q * 70 + q * 60, y - h)
        s.limb(b.curve([(x + q * 50, y), (x + q * 58, y - h * 0.5), tip]), np.linspace(4, 2.5, 48), b.ramp(LEAF, np.float32(0.55)))
        way = b.curve([(tip[0] - q * 3, tip[1] + 34), (tip[0], tip[1] - 26)])
        s.limb(way, 13 * np.sin(np.linspace(0.5, math.pi - 0.5, 24)), b.hexa("4b3140"))
        s.limb(way - [3.2, 0], 5 * np.sin(np.linspace(0.4, math.pi - 0.4, 24)), b.hexa("c98a5e"))
        s.limb([(tip[0], tip[1] - 24), (tip[0] + 1, tip[1] - 46)], [2.4, 1], b.ramp(LEAF, np.float32(0.7)))
    tuft(s, rng, x, y, 60, 60, 40)
    x, y = foot(4)                                                                         # a fallen log with a stump of a branch
    trunk(s, rng, [(x - 190, y - 26), (x - 60, y - 40), (x + 80, y - 34), (x + 185, y - 46)], [66, 76, 70, 58])
    trunk(s, rng, [(x + 40, y - 60), (x + 66, y - 104), (x + 104, y - 128)], [26, 20, 12])
    for r, c in ((31, 0.62), (24, 0.86), (17, 0.70), (9, 0.92)):
        s.shape([(x - 190 + 0.55 * r * math.cos(t), y - 26 + 1.05 * r * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 24)], b.ramp(BARK, np.float32(c)))
    for _ in range(420):
        q = rng.uniform(-0.75, 0.9)
        s.leaf(x + q * 185, y - 72 + abs(rng.normal(0, 13)) - q * 4, rng.uniform(0, 3), 9, 6, b.ramp(LEAF[:-1], np.float32(0.62 - 0.12 * q + rng.normal(0, 0.14))))
    tuft(s, rng, x - 120, y + 2, 60, 46), tuft(s, rng, x + 130, y + 2, 70, 50)
    x, y = foot(6)                                                                         # fern
    for k, t in enumerate(sorted(np.linspace(-1.35, 1.35, 11) + rng.normal(0, 0.05, 11), key=lambda t: (abs(t) < 0.75, abs(t) if abs(t) < 0.75 else -abs(t)))):
        long_ = 235 * rng.uniform(0.85, 1.1)
        way = b.curve([(x + t * 10, y), (x + math.sin(t) * long_ * 0.50, y - math.cos(t * 0.75) * long_ * 0.80), (x + math.sin(t) * long_ * 1.12, y - math.cos(t * 1.1) * long_ * 0.66)], 16)
        d, shift = np.gradient(way, axis=0), -0.20 + 0.026 * k
        for i in range(5, len(way)):
            size, a = 44 * math.sin(math.pi * min(1, (i + 4) / (len(way) + 4))) + 4, math.atan2(d[i, 1], d[i, 0])
            for side in (-1, 1):
                w = a + side * 1.0
                s.leaf(way[i, 0] + math.cos(w) * size * 0.5, way[i, 1] + math.sin(w) * size * 0.5, w, size, 7.5, b.ramp(LEAF, np.float32(0.46 + shift - 0.16 * t - 0.17 * math.sin(w) + rng.normal(0, 0.04))))
        s.limb(way, np.linspace(5, 1.4, len(way)), b.ramp(LEAF, np.float32(0.62 + shift)))
    tuft(s, rng, x, y, 40, 40)
    x, y = foot(7)                                                                         # a jetty that has seen better days
    for px, h, lean in ((-150, 190, -6), (-40, 170, 4), (72, 205, -3), (160, 128, 12)):
        trunk(s, rng, [(x + px, y + 4), (x + px + lean * 0.5, y - h * 0.5), (x + px + lean, y - h)], [24, 22, 20])
        s.shape([(x + px + lean + 11 * math.cos(t), y - h + 4 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 16)], b.ramp(BARK, np.float32(0.95)))
    for x0, x1, dy, c in ((-190, 175, 0, 0.72), (-178, 110, 16, 0.30)):
        trunk(s, rng, [(x + x0, y - 112 + dy), (x, y - 108 + dy + 4), (x + x1, y - 116 + dy)], [15, 17, 15])
    tuft(s, rng, x - 150, y + 2, 40, 34, 34), tuft(s, rng, x + 75, y + 2, 44, 34, 40)
    put(stone(rng, 330, 235, 0.55), *foot(1))
    put(stone(rng, 215, 140, 0.3), foot(2)[0] - 65, foot(2)[1])
    put(stone(rng, 150, 96, 0.7), foot(2)[0] + 95, foot(2)[1] + 2)
    put(stone(rng, 158, 345, 0.26), *foot(5))
    low = s.rgba()
    tufts = b.Sheet(W, H)
    s = tufts
    for i, half in ((1, 150), (2, 170), (5, 78)):
        tuft(s, rng, *foot(i), half, 90 if i != 5 else 60)
    out = (np.zeros((H, W, 3), np.float32), np.zeros((H, W), np.float32))
    for rgb, a, x0, y0 in pics:
        rgb, a = rgb[:H - y0], a[:H - y0]
        full = np.zeros((H, W, 3), np.float32), np.zeros((H, W), np.float32)
        full[0][y0:y0 + a.shape[0], x0:x0 + a.shape[1]], full[1][y0:y0 + a.shape[0], x0:x0 + a.shape[1]] = rgb, a
        out = b.over(out, full)
    # The waystone bears a sign: a ring that glows a little, our own.
    x, y = foot(5)
    gx, gy = b.grid((H, W))
    ring = np.abs(np.hypot(gx - x + 4, (gy - y + 205) * 1.02) - 30)
    out = b.mix(out[0], b.hexa("2b3050"), b.smooth(5.5 - ring, 0, 2.5) * 0.8), out[1]
    out = b.mix(out[0], b.hexa("ffd994"), b.smooth(3.6 - ring, 0, 1.6)), out[1]
    out = b.over(b.over(out, low), tufts.rgba())
    return keyed(strokes(*out, rng, (8, 5, 3), 0.018, 0.0, 0.012, 3, 0.75), out[1])


EARTH = ["1d2136", "332d45", "573f4c", "865d52", "c08c64", "f2c68c"]
CLAY = ["2b2a45", "4d4058", "80625f", "b08a6c", "dcb381", "ffe2ac"]                       # a paler layer in it


def buried(rng, base, n, size, down):
    """Boulders that sit in the earth, each with its lit head and the dark it lies in; whole all the way round the picture."""
    rgb, a = base
    for i in range(n):
        wide = size * rng.uniform(0.55, 1.35)
        pic, cover = stone(rng, wide, wide * rng.uniform(0.55, 0.8), 0)
        h, w = cover.shape
        x0, y0 = int((i + rng.uniform(0.1, 0.9)) * W / n), int(rng.uniform(*down))
        h = min(h, len(a) - y0)
        cols = np.arange(x0 - 9, x0 + w + 9) % W
        cover = np.pad(cover[:h], ((0, 0), (9, 9)))
        pic = np.pad(pic[:h], ((0, 0), (9, 9), (0, 0)), mode="edge")
        dark = b.smooth(b.pic_key.blur(cover, 6), 0.04, 0.8)[..., None]
        here = rgb[y0:y0 + h][:, cols]
        here = here * (1 - 0.55 * dark)
        rgb[y0:y0 + h, cols] = here + (b.mix(pic, here, 0.22) * 0.94 - here) * cover[..., None]
    return rgb, a


def pebbles(rng, w, h, n, size, deep=(0.2, 1.0)):
    """Stones that sit in the earth: a sheet of light and one of cover."""
    p = b.Puffs((h, w), rng, (-0.55, -0.72), 0.34)
    for _ in range(n):
        r = size * rng.uniform(0.35, 1.0) ** 1.5 * 2
        p.put(rng.uniform(0, w), h * rng.uniform(*deep), r, -0.06, 0.95, rng.uniform(0.55, 0.8), 1.2)
    return p.t, b.smooth(p.a, 0.35, 0.75)


def strip(rng, kind, h=205):
    """One band of the ground picture, W wide: its edge stands about 45 px under the upper rim. (colour, alpha)"""
    x, y = b.grid((h, W))
    edge = 45 + (b.line_noise(W, 260, rng, 5, 0.5) - 0.5) * (6 if kind == "top" else 14)
    down = y - edge[None]
    lump = b.noise((h, W), 95, rng, 5, (1.7, 1), 0.55)
    gy, gx = np.gradient(b.pic_key.blur(lump, 2))
    lit = 0.27 + (gx * 0.8 + gy * 1.0) * 17 + (b.noise((h, W), 300, rng, 3) - 0.5) * 0.12
    if kind == "steep":
        n, _, gap = facets(np.zeros((h, W)), np.zeros((h, W)), [(0, 0, 1, 1), (0, 0, 1, 2)], (0, 0))
        cells = np.stack([rng.uniform(0, W, 130), rng.uniform(20, h, 130)], 1)
        bx, by = x + (b.noise((h, W), 60, rng, 5) - 0.5) * 60, y + (b.noise((h, W), 60, rng, 5) - 0.5) * 46
        d = np.stack([np.abs(bx - cx) * 0.62 + np.abs(by - cy) * 1.0 + 0.35 * np.abs((bx - cx) + (by - cy)) for cx, cy in cells])
        first = d.argmin(0)
        two = np.partition(d, 1, axis=0)
        gap = two[1] - two[0]
        face = rng.normal(0, 0.17, 130)[first] - (bx - cells[first, 0]) * 0.0030 - (by - cells[first, 1]) * 0.0075
        lit = 0.40 - 0.26 * b.smooth(down, 25, 165) + face * (1 - 0.45 * b.smooth(down, 25, 165)) + (lump - 0.5) * 0.35 - 0.26 * b.smooth(7 - gap, 0, 7) + 0.10 * b.smooth(6 - np.abs(gap - 11), 0, 6)
        colours = ["262b48", "3d4263", "655f77", "917979", "c59a7e", "efc995"]
    else:
        colours = EARTH
    if kind != "steep":
        t, a = pebbles(rng, W, h, {"top": 46, "side": 90, "fill": 34}[kind], {"top": 13, "side": 21, "fill": 13}[kind], (0.42, 1.0) if kind != "fill" else (0, 1))
        lit = lit * (1 - a) + (0.14 + 0.62 * t) * a * (1.0 if kind != "fill" else 0.8)
        lit = lit - 0.16 * b.smooth(np.roll(a, (5, 4), (0, 1)) - a, 0, 0.8)                # the small shadow beside a stone
    # Layers of the earth: they wave, break off, and none is as thick as the other.
    wave = down + (b.line_noise(W, 420, rng, 4, 0.5)[None] - 0.5) * 70 + (b.noise((h, W), 70, rng, 4, (3, 1)) - 0.5) * 26
    clay = b.smooth(wave, 74, 82) * b.smooth(108 - wave, 0, 7) * b.smooth(b.noise((h, W), 380, rng, 3, (2.5, 1)), 0.24, 0.42)
    deep = b.smooth(wave, 138, 150)
    if kind == "fill":
        soft = b.noise((h, W), 230, rng, 4, (2, 1))                                      # large quiet patches, some paler and dryer
        rgb = b.mix(b.ramp(colours, 0.13 + lit * 0.62), b.ramp(CLAY, 0.08 + lit * 0.55), b.smooth(soft, 0.5, 0.75) * 0.7)
        return rgb, np.ones((h, W), np.float32)
    lit = lit + 0.42 * np.exp(-np.maximum(down, 0) / 13) + 0.13 * np.exp(-((down - 46) / 34) ** 2) - 0.12 * b.smooth(down, 90, 180)
    rgb = b.ramp(colours, lit)
    if kind != "steep":
        rgb = b.mix(rgb, b.ramp(CLAY, lit + 0.10 + 0.14 * np.exp(-((wave - 80) / 5) ** 2)), clay * 0.85)
        rgb = rgb * (1 - 0.18 * deep[..., None] - 0.22 * (np.exp(-((wave - 112) / 6) ** 2) * b.smooth(clay.max(0)[None], 0.3, 0.8))[..., None])
    a = b.smooth(down + (b.noise((h, W), 12, rng, 3) - 0.5) * 9, -1, 1.5)
    if kind != "steep":
        rgb, a = buried(rng, (rgb, a), 9 if kind == "top" else 7, 62, (62, 150))
    if kind == "side":
        return rgb, a
    s = b.Sheet(W, h)
    if kind == "steep":                                                                    # a little green in the cracks of the rim
        for cx in rng.uniform(0, W, 13):
            for _ in range(34):
                q = rng.normal(0, 26)
                px = (cx + q) % W
                s.leaf(px, edge[int(px)] + abs(rng.normal(0, 9)) - 2, rng.uniform(0, 3), 9, 6, b.ramp(LEAF[:-1], np.float32(0.55 + rng.normal(0, 0.16) - q * 0.004)))
        return b.over((rgb, a), s.rgba())
    # Roots, then the turf: it hangs over the rim, dark below, and its tips stand in the sun.
    for _ in range(15):
        px, long_ = rng.uniform(0, W), rng.uniform(45, 135)
        s.limb(b.curve([(px, edge[int(px)] + 12), (px + rng.normal(0, 14), edge[int(px)] + long_ * 0.5), (px + rng.normal(0, 30), edge[int(px)] + long_)]), np.linspace(rng.uniform(6, 12), 1.5, 48), b.ramp(BARK, np.float32(rng.uniform(0.22, 0.42))))
    hang, patch = b.line_noise(W, 90, rng, 5, 0.65), b.line_noise(W, 130, rng, 4, 0.6)
    high = np.clip(b.line_noise(W, 170, rng, 5, 0.6) * 2.2 - 0.65, 0.05, 1.4)
    deep = 8 + 46 * np.clip(hang * 1.7 - 0.45, 0, 1.2) ** 1.6                              # how far the turf hangs over the rim: here a lot, there hardly
    for lane, n in enumerate((2400, 1100, 1500, 1300)):                                    # from the back to the front, from dark to light
        for px in rng.uniform(0, W, n):
            i = int(px)
            if lane == 0:
                q = rng.random()
                s.leaf(px, edge[i] + q * deep[i], rng.normal(1.45, 0.40), rng.uniform(12, 24), rng.uniform(4, 6.5), b.ramp(LEAF, np.float32(0.46 - 0.40 * q + 0.24 * (patch[i] - 0.5) + rng.normal(0, 0.08))))
            else:
                h_ = (13 + 40 * high[i]) * rng.uniform(0.45, 1.2)
                s.blade(px, edge[i] + 3 + (lane - 1) * 6 + rng.uniform(0, 5), h_, rng.normal(0.22, 0.38) * h_, rng.uniform(2.8, 5.2), b.ramp(LEAF, np.float32(0.14 + 0.15 * lane + 0.55 * (patch[i] - 0.5) + rng.normal(0, 0.13))))
    for _ in range(21):                                                                    # flowers, in families
        cx = rng.uniform(0, W)
        for _ in range(int(rng.integers(1, 5))):
            px = (cx + rng.normal(0, 16)) % W
            y0, c = edge[int(px)] - rng.uniform(8, 30), b.hexa(("ffe9b8", "f7b08c", "fff4da")[int(rng.integers(0, 3))])
            s.limb([(px, y0), (px + 1, edge[int(px)] + 4)], [1.6, 2], b.ramp(LEAF, np.float32(0.5)))
            for a_ in (0.2, 1.3, 2.4):
                s.leaf(px, y0, a_, 7.5, 3.4, c)
    return b.over((rgb, a), s.rgba())


def ground(rng):
    """Four bands on the ground colour, each from the left end to the right end: turf, earth edge, plain earth, rock."""
    out, cover = np.zeros((H, W, 3), np.float32), np.zeros((H, W), np.float32)
    for i, kind in enumerate(("top", "side", "fill", "steep")):
        rgb, a = strip(rng, kind)
        rgb = strokes(rgb, a, rng, (9, 5, 3) if kind != "fill" else (15, 8, 5), 0.020 if kind != "fill" else 0.03, 0.2)
        y = i * 270 + 34
        out[y:y + 205], cover[y:y + 205] = rgb, a
    return keyed(b.pic_key.fill(out, cover > 0), cover)


def near(rng, part=1):
    """What stands between the player and the actors: reeds and long leaves that bow over, dark, in two large groups and two small ones. The second picture: broad leaves, and more of the view."""
    s = b.Sheet(W, H)
    dark = ["0e1828", "14263a", "1d3c46", "35594f", "8f8f57", "e0bd74"]
    broad = 0.22 if part == 1 else 0.62
    for cx, half, tall, n in ((0.055, 200, 330, 120), (0.585, 120, 170, 60), (0.90, 230, 290, 130), (0.34, 80, 110, 34)) if part == 1 else ((0.31, 130, 170, 40), (0.70, 90, 330, 34)):
        for i in range(n):
            q, kind = rng.normal(0, 0.45), rng.random()
            long_ = tall * rng.uniform(0.55, 1.3) * math.exp(-q * q * 0.7) * (0.70 if kind < broad else 1.0)
            u = np.linspace(0, 1, 16)
            turn = 0.42 * q + rng.normal(0.02, 0.10) + (1 if q + rng.normal(0, 0.3) > 0 else -1) * rng.uniform(0.15, 1.5) * u ** 2.2        # it bows under its own weight
            way = np.stack([cx * W + q * half + np.cumsum(np.sin(turn)) * long_ / 16, H + 16 - np.cumsum(np.cos(turn)) * long_ / 16], 1)
            w = 30 * np.sin(np.pi * np.clip(u * 0.88 + 0.11, 0, 1)) ** 0.9 if kind < broad else rng.uniform(7, 13) * (1 - u ** 1.6) + 0.8
            c = 0.05 + 0.30 * i / n + rng.normal(0, 0.05) - 0.08 * q
            s.limb(way, w, b.ramp(dark, np.float32(c)))
            s.limb(way[6:] - np.stack([w[6:] * 0.2, w[6:] * 0], 1), w[6:] * 0.30, b.ramp(dark, np.float32(c + 0.34 * rng.random())))       # the side that looks at the sun
    out = s.rgba()
    return keyed(strokes(*out, rng, (9, 5), 0.03, 0.0), out[1])


def near_2(rng):
    return near(rng, 2)
