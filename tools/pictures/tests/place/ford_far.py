"""The far half of the sample place (see ford_more.py): the sky, the rock that is the goal, the river with its broken bridge and the old mill; and what all pictures share."""
import math

import numpy as np
from PIL import Image

import brush as b

W, H = 1920, 1080
PINK = (255, 0, 255)
SKY = ["ffe2a4", "ffc684", "f6a57c", "dc8d8b", "a884a6", "7078a4", "4b6494", "34497a"]


# The clouds of three skies: [(middle, foot, half as wide, how tall, how many balls)], the far bank first; then the long bars before the glow: (middle, height, half as wide, half as thick).
BANKS = [([(0.60, 0.565, 0.34, 0.17, 100), (0.98, 0.56, 0.22, 0.13, 60)], [(0.80, 0.59, 0.19, 0.38, 190), (0.635, 0.60, 0.15, 0.18, 90), (1.0, 0.61, 0.13, 0.20, 80), (0.47, 0.605, 0.12, 0.07, 45)]),
         ([(0.18, 0.565, 0.30, 0.10, 90), (0.74, 0.565, 0.30, 0.08, 80)], [(0.52, 0.605, 0.17, 0.085, 70), (0.70, 0.61, 0.10, 0.13, 60), (0.93, 0.605, 0.15, 0.06, 50)]),
         ([(0.30, 0.565, 0.36, 0.13, 110), (0.92, 0.56, 0.20, 0.09, 60)], [(0.33, 0.60, 0.23, 0.215, 150), (0.52, 0.605, 0.12, 0.27, 100), (0.17, 0.605, 0.10, 0.10, 50), (0.84, 0.61, 0.09, 0.07, 40)])]
BARS = [((0.285, 0.330, 0.115, 0.034), (0.375, 0.352, 0.075, 0.020), (0.095, 0.395, 0.120, 0.036), (0.215, 0.425, 0.060, 0.016), (0.40, 0.452, 0.080, 0.018), (0.02, 0.500, 0.080, 0.022), (0.29, 0.505, 0.095, 0.012)),
        ((0.20, 0.200, 0.150, 0.026), (0.34, 0.226, 0.100, 0.016), (0.56, 0.300, 0.170, 0.030), (0.44, 0.345, 0.085, 0.015), (0.80, 0.375, 0.120, 0.022), (0.12, 0.400, 0.110, 0.020), (0.33, 0.455, 0.120, 0.014)),
        ((0.72, 0.250, 0.120, 0.024), (0.85, 0.285, 0.090, 0.018), (0.68, 0.410, 0.130, 0.020), (0.08, 0.360, 0.080, 0.022), (0.90, 0.470, 0.090, 0.014))]
SUNS = (0.15, 0.02, 0.06)


def sky(rng, part=1, wide=W, high=H):
    """The sky of the place, and two more of the same hour: a calm one with long bars, one with a low broad heap. The sun stands on the left of each."""
    x, y = b.grid((high, wide))
    sun = (wide * SUNS[part - 1], high * 0.52)
    far = np.hypot((x - sun[0]) / wide * 0.95, (y - sun[1]) / high * 0.80)
    up = np.clip((high * 0.62 - y) / (high * 0.62), 0, 1)
    t = 1.02 * up ** 0.72 + 0.16 * (x / wide) + (b.noise((high, wide), 520, rng, 3, (3, 1)) - 0.5) * 0.22 + 0.05
    t = np.clip(t, 0, 1) * (0.35 + 0.65 * b.smooth(far + (b.noise((high, wide), 700, rng, 3, (2, 1)) - 0.5) * 0.22, 0.0, 0.50))
    rgb = b.ramp(SKY, t)
    # High thin clouds, drawn out by the wind and lit from below.
    veil = b.noise((high, wide), 420, rng, 6, (4.5, 1), 0.62)
    veil = b.warped(veil, 0, (x - wide / 2) * 0.10 + 40 * np.sin(x / 330))
    v = b.smooth(veil, *np.percentile(veil, (52, 97))) * b.smooth(y, 0, 160) * b.smooth(high * 0.56 - y, 0, 260)
    rgb = b.mix(rgb, b.ramp(["b97f9b", "ee9f8c", "ffd29b"], 1.05 - far * 1.2), v * 0.8)
    # Towers of cloud, the far bank first: each is a heap of balls, the higher the smaller, lit on the side of the sun.
    for near, bank in enumerate(BANKS[part - 1]):
        p = b.Puffs((high, wide), rng, (-0.80, -0.50))
        for cx, base, half, tall, n in bank:
            seat = []
            for _ in range(n):
                u = rng.normal(0, 0.42)
                top = tall * max(0.05, math.exp(-(u * 1.35) ** 2)) * rng.uniform(0.72, 1.0)
                seat.append((rng.random() ** 0.75 * top, u))
            for h_, u in sorted(seat, reverse=True):
                k = h_ / max(tall, 0.01)
                r = high * (0.026 + 0.060 * tall / 0.38 * (1 - 0.62 * k)) * rng.uniform(0.55, 1.3)
                p.put(cx * wide + u * half * wide, (base - h_) * high, r, 0.10 * k - 0.14 - 0.24 * u, 0.94, rng.uniform(0.74, 0.95), 1.7)
        edge = b.noise((high, wide), 46, rng, 4) - 0.5
        t, a = (b.warped(v_, edge * 26, np.roll(edge, 400, 1) * 20) for v_ in (p.t, p.a))
        a = a * b.smooth((bank[0][1] + 0.035) * high - y + edge * 60, 0, high * 0.10)
        cloud = b.ramp(["5f6296", "7c78a6", "ab8aa6", "e6a596", "ffcf98", "fff0cb"], t + 0.06 - 0.10 * far + (b.noise((high, wide), 120, rng, 3) - 0.5) * 0.14)
        cloud = b.mix(cloud, rgb, (0.06 if near else 0.42) + 0.40 * b.smooth(y, high * 0.42, high * 0.61))
        rgb = b.mix(rgb, cloud, a)
    # Long bars of cloud before the glow, violet, with a burning lower rim.
    k, rim, rag = np.zeros((high, wide), np.float32), np.zeros((high, wide), np.float32), b.noise((high, wide), 150, rng, 5, (5, 1), 0.6)
    curl = (b.noise((high, wide), 90, rng, 5, (2.4, 1), 0.62) - 0.5)
    for cx, cy, half, thick in BARS[part - 1]:
        u = (x / wide - cx) / half + curl * 0.5
        body = np.clip(1 - u * u, 0, 1) ** 0.8 * (rag * 1.6 - 0.10)
        v = (y / high - cy) / thick + curl * 1.6
        m = b.smooth(body - np.where(v > 0, v * 1.7, -v * 0.60), -0.10, 0.45)            # flat below, torn above
        k, rim = np.maximum(k, m), np.maximum(rim, m * b.smooth(v, -0.30, 0.45))
    rgb = b.mix(rgb, b.ramp(["b9808f", "9a7c9f", "8580a8"], far * 2.2), k * 0.78)
    glow = np.exp(-(far / 0.075) ** 2) * 0.85 + np.exp(-(far / 0.26) ** 2) * 0.34
    rgb = 1 - (1 - rgb) * (1 - np.clip(glow, 0, 1)[..., None] * b.hexa("ffcf86") * 0.85)
    rgb = b.mix(rgb, b.hexa("fff0bd"), rim * 0.8 * b.smooth(0.50 - far, 0, 0.35))
    flow = b.flow_of(b.lab(rgb)[..., 0], 7, 0.0)
    return b.brushed(rgb, flow, rng, (30, 15, 8, 5), 0.85, 0.008, 0.03, None, 0.02)


def strokes(rgb, a, rng, sizes, fine=0.022, rest=0.15, jitter=0.010, r=4, strong=0.86):
    """The brush goes over a cut-out thing; its colours go on under the clear edge first, so that no dark rim comes."""
    rgb = b.pic_key.fill(rgb, a > 0.5).astype(np.float32)
    return b.brushed(rgb, b.flow_of(b.lab(rgb)[..., 0], r, rest), rng, sizes, strong, jitter, 0.035, b.pic_key.grow(a > 0.02, sizes[0]), fine)


def keyed(rgb, alpha):
    """On the flat ground colour, as it is ordered."""
    return b.mix(np.broadcast_to(np.array(PINK, np.float32) / 255, rgb.shape), rgb, alpha)


HAZE = "f3bd95"


def crest_line(wide, rng, mid, tall, cell, knots=(), keep=0.5):
    """The line of a ridge in px: soft noise, and big shapes set by hand as (x, how much higher) in shares of the picture."""
    line = mid - (b.line_noise(wide, cell, rng, 7, keep) - 0.5) * 2 * tall
    if knots:
        xs, ys = zip(*knots)
        line = line - np.interp(np.arange(wide) / wide, xs, ys) * H
    return line


def ridge(rng, crest, high, colours, cell=150, steep=2.2, cliff=0.0, mist=(0.35, 1.0), planes=1.0):
    """A range of hills: folds run down from the crest, their left sides lie in the sun. cliff: px under the crest that are bare upright rock."""
    wide = len(crest)
    x, y = b.grid((high, wide))
    down = y - crest[None]
    lean = (b.noise((high, wide), cell * 2, rng, 3) - 0.5) * cell * 1.4
    fold = b.noise((high, wide), cell, rng, 6, (1, steep), 0.56)
    fold = b.warped(fold, lean + down * 0.30 * np.sin(x / cell * 0.8), -crest[None] * 0.0 + 0 * down)
    gy, gx = np.gradient(b.pic_key.blur(fold, 2))
    light = (gx * 0.86 + gy * 0.36) * cell
    slope = np.gradient(b.pic_key.blur(np.tile(crest.astype(np.float32), (3, 1)), 9)[1])            # the ridge itself: what falls to the left looks at the sun
    light = light * 1.1 - slope[None] * 1.1 * np.exp(-np.maximum(down, 0) / (cell * 1.2))
    if cliff:
        flute = b.noise((high, wide), 60, rng, 5, (1, 5), 0.6)
        flute = b.warped(flute, (b.noise((high, wide), 90, rng, 3) - 0.5) * 30, 0)
        bands = b.noise((high, wide), 26, rng, 3, (14, 1), 0.6)
        up = b.smooth(cliff * (0.8 + 0.5 * b.noise((high, wide), 170, rng, 3)) - down, -10, 26)
        rock = np.gradient(b.pic_key.blur(flute, 2), axis=1) * 34 + (bands - 0.5) * 0.7 - b.pic_key.blur(np.broadcast_to(slope, (high, wide)).copy(), 12) * 0.35
        light = light * (1 - up) + rock * up
    t = 0.46 + 0.42 * np.tanh(light * planes) + (b.noise((high, wide), 90, rng, 3) - 0.5) * 0.12
    rgb = b.ramp(colours, t)
    m = b.smooth(down / (high * mist[0]) + (b.noise((high, wide), 260, rng, 4, (3, 1)) - 0.5) * 0.5, 0.05, 1.0) * mist[1]
    rgb = b.mix(rgb, b.hexa(HAZE), m)
    torn = (b.noise((high, wide), 9, rng, 2) - 0.5) * 5
    return rgb, b.smooth(down + torn, -0.8, 0.8)


def woods(sheet, rng, crest, count, size, colours, deep=30, clump=130):
    """Tiny round trees along a ridge, in groups, never one beside the other like a fence."""
    wide = len(crest)
    where = b.line_noise(wide, clump, rng, 3) ** 3
    for x in np.sort(rng.choice(wide, count, p=where / where.sum())):
        r = size * rng.uniform(0.5, 1.25)
        y = crest[x] + rng.uniform(-0.2, 1) * deep * where[x] / where.max()
        for _ in range(int(9 + r)):
            a, d = rng.uniform(0, 2 * math.pi), rng.random() ** 0.6
            u, v = math.cos(a) * d, math.sin(a) * d
            lit = 0.45 - 0.42 * u - 0.36 * v + rng.normal(0, 0.10)
            sheet.leaf(x + u * r * 0.72, y - r * 0.8 + v * r, rng.uniform(0, 3), r * 0.9, r * 0.55, b.ramp(colours, np.float32(lit)))


def far(rng, second=False):
    """A pale range, the high rock that is the goal of the way, and wooded hills in the mist. The second picture: the valley opens, a pointed pair of rocks far off."""
    back = ridge(rng, crest_line(W, rng, 560, 60, 420, ((0, 0.03), (0.16, 0.09), (0.30, 0.01), (0.80, 0.02), (0.90, 0.10), (1, 0.05)) if not second else ((0, 0.05), (0.25, -0.02), (0.55, 0.0), (0.85, 0.06), (1, 0.03))), H,
                 ["b48fa3", "c79ba0", "eeb48f", "fcd09c"], 170, 1.8, 0, (0.20, 0.95), 0.9)
    if second:
        knots = ((0, -0.12), (0.52, -0.12), (0.60, -0.03), (0.655, 0.06), (0.672, 0.155), (0.694, 0.176), (0.712, 0.10), (0.735, 0.055), (0.757, 0.09), (0.768, 0.105), (0.788, 0.03), (0.85, -0.06), (1, -0.12))
    else:
        knots = ((0, -0.12), (0.30, -0.12), (0.375, -0.02), (0.41, 0.06), (0.425, 0.215), (0.452, 0.262), (0.53, 0.272), (0.60, 0.250), (0.618, 0.17), (0.655, 0.155), (0.668, 0.05), (0.74, -0.03), (0.86, -0.12), (1, -0.12))
    rock = ridge(rng, crest_line(W, rng, 640, 26, 120, knots, 0.6), H, ["7a719b", "8d7fa3", "c0929a", "f2b88d", "ffd9a0"], 130, 1.6, 150 if not second else 70, (0.36, 0.95), 1.25)
    line = crest_line(W, rng, 700, 44, 380, ((0, 0.06), (0.2, 0.02), (0.45, -0.01), (0.7, 0.03), (0.86, 0.075), (1, 0.04)) if not second else ((0, 0.04), (0.18, 0.08), (0.42, 0.02), (0.7, -0.01), (1, 0.05)))
    hills = ridge(rng, line, H, ["6d6f94", "847d9b", "b89492", "e8b684"], 150, 1.3, 0, (0.17, 0.92), 1.0)
    out = b.over(back, rock)
    if not second:
        s = b.Sheet(W, H)
        woods(s, rng, np.where(np.abs(np.arange(W) / W - 0.53) < 0.085, crest_line(W, np.random.default_rng(1), 640, 1, 120, knots), 2000), 46, 9, ["7a7399", "a58d95", "f0c088"], 5, 60)
        out = b.over(out, s.rgba())
    out = b.over(out, hills)
    s = b.Sheet(W, H)
    woods(s, rng, line, 520, 15, ["5f6a8c", "7d7c93", "b79a8a", "f0c287"], 60)
    rgb, a = b.over(out, s.rgba())
    x, y = b.grid((H, W))
    rgb = b.mix(rgb, b.hexa(HAZE), b.smooth(y, 740, 860) * 0.92)
    return keyed(strokes(rgb, a, rng, (13, 7, 4)), a)


def sky_2(rng):
    return sky(rng, 2)


def sky_3(rng):
    return sky(rng, 3)


def far_2(rng):
    return far(rng, True)


def middle_2(rng):
    return middle(rng, True)


def crown(s, rng, x, y, rx, ry, colours, size=7.0, dabs=900, gain=1.0, shift=0.0):
    """A leafy crown: some large clumps, back and low ones first; each dab is a leaf bunch with the light of its place on its clump and on the whole crown."""
    clumps = [(math.cos(t) * r, math.sin(t) * r, rng.uniform(0.62, 0.98) - r * 0.55) for t, r in zip(rng.uniform(0, 2 * math.pi, 12), np.linspace(0.05, 0.74, 12))]
    for cu, cv, cr in sorted(clumps, key=lambda c: -c[1] * 0.4 + c[2] * 0.3 - c[0] * 0.1, reverse=False):
        n = int(dabs * cr * cr / 2.2)
        a, d = rng.uniform(0, 2 * math.pi, n), rng.random(n) ** 0.62
        u, v = np.cos(a) * d, np.sin(a) * d
        z = np.sqrt(np.clip(1 - d * d, 0, 1))
        lit = 0.46 + gain * (-0.36 * u - 0.36 * v + 0.10 * z - 0.20 * (cu + u * cr) - 0.16 * (cv + v * cr)) + rng.normal(0, 0.09, n) + shift
        order = np.argsort(lit + rng.normal(0, 0.15, n))
        cols = b.ramp(colours, lit)
        for i in order:
            s.leaf(x + (cu + u[i] * cr) * rx, y + (cv + v[i] * cr) * ry, rng.normal(0.5, 0.8), size * rng.uniform(0.8, 1.7), size * rng.uniform(0.45, 0.8), cols[i])


GREEN = ["34505f", "4a6a68", "768566", "c2ad60", "f7d886"]


def bridge(rng, x0, y0, wide):
    """An old bridge that lost an arch. Its left faces glow, its arches are full of cool shade."""
    from PIL import ImageDraw
    k, m, cut = 2, Image.new("L", (W * 2, H * 2)), Image.new("L", (W * 2, H * 2))
    d, e = ImageDraw.Draw(m), ImageDraw.Draw(cut)
    span, deck = wide / 4.0, 46
    top = lambda u: y0 - 34 * math.sin(max(0, min(1, u)) * math.pi)                     # a hump over the river
    p = lambda pts: [(a * k, c * k) for a, c in pts]
    way = [(x0 + wide * u, top(u) + rng.uniform(-3, 3)) for u in np.linspace(0, 0.60, 30)]
    d.polygon(p(way + [(x0 + wide * 0.615, y0 + 22), (x0 + wide * 0.59, y0 + 48), (x0 + wide * 0.575, y0 + 190), (x0 - 30, y0 + 190)]), fill=255)
    way = [(x0 + wide * u, top(u) + rng.uniform(-3, 3)) for u in np.linspace(0.80, 1.0, 12)]
    d.polygon(p([(x0 + wide * 0.77, y0 + 60), (x0 + wide * 0.785, y0 + 14)] + way + [(x0 + wide * 1.05, y0 + 12), (x0 + wide * 1.05, y0 + 190), (x0 + wide * 0.765, y0 + 190)]), fill=255)
    piers = [x0 + span * i + span * 0.46 for i in range(4)]
    for i, cx in enumerate(piers):
        r, spring = span * 0.37, y0 + 96
        crown_ = top((cx - x0) / wide) + deck
        ring = [(cx + r * math.cos(a), spring + (crown_ - spring) * -math.sin(a) * -1) for a in np.linspace(math.pi, 2 * math.pi, 28)]
        ring = [(cx + r * math.cos(a), spring - (spring - crown_) * abs(math.sin(a))) for a in np.linspace(math.pi, 2 * math.pi, 28)]
        e.polygon(p(ring + [(cx + r, y0 + 200), (cx - r, y0 + 200)]), fill=255)
    m, cut = (np.asarray(i.resize((W, H), Image.BOX), np.float32) / 255 for i in (m, cut))
    x, y = b.grid((H, W))
    body = m * (1 - cut)
    lit = 0.42 + np.gradient(b.pic_key.blur(body, 8), axis=1) * 9.5
    lit = lit + np.clip(b.pic_key.blur(body, 3) - b.pic_key.blur(np.roll(body, 8, 0), 4), 0, 1) * 0.50       # the upper edge
    # Stones in rows; round the arches they stand like the rays of a fan.
    u, v = x + (b.noise((H, W), 70, rng, 3) - 0.5) * 14, y - y0 + 34 * np.sin(np.clip((x - x0) / wide, 0, 1) * math.pi) + (b.noise((H, W), 50, rng, 3) - 0.5) * 7
    for cx in piers:
        dx, dy = x - cx, (y - y0 - 96) * 1.35
        r, w = np.hypot(dx, dy), np.arctan2(dy, dx)
        fan = (r < span * 0.37 + 17) & (dy < 0)
        u, v = np.where(fan, w * 95 + 4000, u), np.where(fan, 15 * 40 + 8, v)
    row = np.floor(v / 15)
    u = u + np.mod(row * 17.3, 31)
    stone = np.mod((np.sin(np.floor(u / 27) * 127.1 + row * 311.7) * 43758.5453), 1.0)
    gap = np.minimum(np.mod(u, 27), 27 - np.mod(u, 27)) < 1.3
    gap = gap | (np.minimum(np.mod(v, 15), 15 - np.mod(v, 15)) < 1.2)
    lit = lit + (stone - 0.5) * 0.24 + (b.noise((H, W), 50, rng, 4) - 0.5) * 0.45 - gap * 0.17 * b.smooth(b.noise((H, W), 80, rng, 3), 0.3, 0.6)
    rgb = b.ramp(["4a5077", "6d678c", "a38789", "e2b487", "ffe6ae"], lit)
    under = b.smooth(np.roll(cut, -10, 1) - cut, 0.1, 0.9) * m                               # the inside of the arch, seen on its right
    # Ivy and grass on the deck.
    s = b.Sheet(W, H)
    for _ in range(26):
        q = rng.uniform(0, 0.60) if rng.random() < 0.7 else rng.uniform(0.80, 1.0)
        px, py, n = x0 + wide * q, top(q), int(rng.integers(14, 60))
        for _ in range(n):
            f, w = rng.random() ** 1.6 * n * 0.9, rng.normal(0, 7)
            s.leaf(px + w, py + f - 3, rng.normal(1.5, 0.7), 6.5, 4, b.ramp(GREEN, np.float32(0.62 - f / 110 - w / 40 + rng.normal(0, 0.1))))
    ivy, green = s.rgba()
    rgb, body = b.over((rgb, np.clip(body, 0, 1)), (ivy, green))
    return rgb, body, under


def house(s, rng, x, y, wide, high):
    """A mill nobody lives in any more: a lit gable, a sunk roof, a wheel. Drawn in planes, the brush does the rest."""
    wall, roof = ["5b5674", "8f7785", "d6a98a", "ffe0a8"], ["463f5c", "6b5667", "a87562", "e8a878"]
    q = lambda pts, c: s.shape([(x + u * wide, y - v * high) for u, v in pts], c)
    q([(0.0, 0.0), (0.0, 0.52), (0.17, 0.86), (0.36, 0.50), (0.36, 0.0)], b.ramp(wall, np.float32(0.80)))
    q([(0.36, 0.0), (0.36, 0.50), (1.0, 0.48), (1.0, 0.0)], b.ramp(wall, np.float32(0.18)))
    q([(0.17, 0.92), (0.40, 0.46), (1.06, 0.44), (0.90, 0.84), (0.62, 0.86), (0.50, 0.90)], b.ramp(roof, np.float32(0.36)))
    q([(-0.05, 0.47), (0.16, 0.93), (0.20, 0.93), (0.0, 0.47)], b.ramp(roof, np.float32(0.95)))
    for _ in range(150):                                                                  # shingles and stones
        u, v = rng.uniform(0.24, 1.0), rng.uniform(0.47, 0.84)
        if u > 0.17 + (0.92 - v) * 0.5 and u < 1.05 - (v - 0.44) * 0.38:
            s.leaf(x + u * wide, y - v * high, -0.02, 15, 5, b.ramp(roof, np.float32(0.36 + rng.normal(0, 0.16))))
        u, v = rng.uniform(0.02, 0.98), rng.uniform(0.02, 0.45)
        s.leaf(x + u * wide, y - v * high, 0.0, 14, 6, b.ramp(wall, np.float32((0.80 if u < 0.35 else 0.18) + rng.normal(0, 0.09))))
    for u, v in ((0.14, 0.40), (0.55, 0.26), (0.78, 0.25)):
        q([(u, v), (u + 0.08, v), (u + 0.08, v - 0.15), (u, v - 0.15)], b.hexa("332f4c"))
    cx, cy, r = x + wide * 1.02, y - high * 0.10, high * 0.36
    for a in np.linspace(0, math.pi, 7)[:-1] + 0.2:
        s.limb([(cx - r * math.cos(a), cy - r * math.sin(a)), (cx + r * math.cos(a), cy + r * math.sin(a))], [5, 5], b.hexa("6b5561"))
    for k, c in ((1.0, "4a4059"), (0.86, "8a6b66")):
        s.limb([(cx + r * k * math.cos(a), cy + r * k * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 40)], [6] * 40, b.hexa(c))


def middle(rng, second=False):
    """Meadows, the river with the evening in it, a broken bridge, trees in groups. The second picture: an old mill, poplars, a bend of the river."""
    x, y = b.grid((H, W))
    crest = crest_line(W, rng, 742, 22, 460, ((0, 0.055), (0.18, 0.03), (0.33, -0.005), (0.62, 0.0), (0.80, 0.04), (1, 0.06)) if not second else ((0, 0.05), (0.2, 0.075), (0.45, 0.02), (0.7, 0.0), (0.85, 0.03), (1, 0.055)))
    rgb, a = ridge(rng, crest, H, ["4d6a70", "74826f", "b3a266", "f0cf80"], 330, 0.45, 0, (0.8, 0.0), 0.9)
    beam = b.noise((H, W), 260, rng, 4, (4.0, 1), 0.55)                                    # low sun lies in long bands over the grass
    rgb = b.mix(rgb, b.hexa("f6d485"), b.smooth(beam, *np.percentile(beam, (55, 92))) * 0.55)
    rgb = b.mix(rgb, b.hexa(HAZE), 0.50 * b.smooth(crest[None] + 60 - y, 0, 60))
    low = b.Sheet(W, H)
    for n, (cx, half, size) in enumerate(((0.10, 0.09, 40), (0.79, 0.11, 46), (0.93, 0.07, 56), (0.30, 0.035, 26)) if not second else ((0.13, 0.07, 50), (0.60, 0.10, 34), (0.97, 0.05, 40))):
        for _ in range(7):
            px = int(np.clip((cx + rng.normal(0, half * 0.5)) * W, 5, W - 5))
            r = size * rng.uniform(0.6, 1.25)
            low.limb([(px, crest[px] + 26), (px - 2, crest[px] - r * 0.4)], [r * 0.16, r * 0.10], b.hexa("5b5870"))
            crown(low, rng, px, crest[px] + 14 - r * 1.05, r * rng.uniform(0.75, 1.0), r * rng.uniform(0.9, 1.25), GREEN, 7, 1100)
    if second:
        for px, tall in ((640, 190), (690, 235), (748, 205), (1440, 170), (1484, 205)):    # poplars: tall flames, no two alike
            foot = crest[px] + 18
            low.limb([(px, foot), (px + 2, foot - tall * 0.4)], [9, 5], b.hexa("5b5870"))
            for v in np.linspace(0.25, 0.95, 6):
                crown(low, rng, px + rng.normal(0, 4), foot - tall * v, tall * 0.13 * (1.35 - v), tall * 0.15, GREEN, 7, 620)
        house(low, rng, 905, crest[980] + 52, 236, 190)
    rgb, a = b.over((rgb, a), low.rgba())
    body = low.rgba()[1] * 0.0
    if not second:
        stone, body, under = bridge(rng, 650, 668, 640)
        rgb, a = b.over((rgb, a), (np.broadcast_to(b.hexa("565a80"), rgb.shape), under * 0.96))
        rgb, a = b.over((rgb, a), (stone, body))
    else:
        body[540:800, 880:1190] = 1.0
    # The river: a band that swings, brightest towards the sun, dark under the far bank.
    far_ = 806 + (b.line_noise(W, 300, rng, 5) - 0.5) * 34
    near_ = 872 + (b.line_noise(W, 260, rng, 5) - 0.5) * 44
    wet = b.smooth(y - far_[None], -1, 1.5) * b.smooth(near_[None] - y, -1, 1.5)
    streak = b.noise((H, W), 170, rng, 5, (9, 0.35), 0.62)
    glow = np.exp(-((x / W - (0.20 if not second else 0.62)) / 0.30) ** 2)
    t = 0.24 + 0.46 * glow + (streak - 0.5) * 0.62 + 0.18 * b.smooth(y - far_[None], 0, 50)
    water = b.ramp(["566189", "8f86a6", "d9a598", "ffce93", "fff2cc"], t)
    shade = b.smooth(17 + (b.noise((H, W), 60, rng, 4, (1, 3)) - 0.5) * 34 - (y - far_[None]), 0, 14)
    water = b.mix(water, b.hexa("4b5f70"), shade * 0.78)
    rgb = b.mix(rgb, water, wet)
    s = b.Sheet(W, H)
    for _ in range(260):                                                                  # glints, more of them towards the sun
        px = int(np.clip(rng.normal(0.26, 0.26), 0.002, 0.998) * W)
        py = rng.uniform(far_[px] + 12, near_[px] - 3)
        s.leaf(px, py, rng.normal(0, 0.03), rng.uniform(14, 60), rng.uniform(1.2, 2.4), b.hexa("fff4d2"))
    for line, n, tall in ((far_, 900, 9), (near_, 2300, 20)):                              # both banks: grass and reeds
        many = b.line_noise(W, 110, rng, 3) ** 2
        for px in rng.choice(W, n, p=many / many.sum()):
            h = tall * rng.uniform(0.5, 1.6) * (0.5 + many[px] / many.max())
            s.blade(px, line[px] + 4 + rng.uniform(0, 0.3) * tall, h, rng.normal(0.12, 0.25) * h, 2.6 + tall * 0.06, b.ramp(["3c5660", "5b7264", "a89a5c", "f3d17c"], np.float32(rng.beta(1.6, 2.6))))
    rgb, a = b.over((rgb, a), s.rgba())
    rgb = b.mix(rgb, b.hexa("3f5a5e"), b.smooth(y - near_[None], 0, 130) * 0.75)
    out = strokes(rgb, a, rng, (13, 7, 4), 0.026, 0.0)
    return keyed(b.mix(out, strokes(rgb, a, rng, (7, 4, 3), 0.012, 0.0), b.pic_key.blur(body, 3)), a)


LEAF = ["1c3140", "27494d", "456a50", "92994e", "e6c568", "fff0ae"]
BARK = ["2a2c42", "4a4157", "7d5f62", "c08f6c", "f6cf92"]


def trunk(s, rng, way, widths, colours=None):
    """A trunk painted in long strokes across its width: light on the left rim, shade to the right, a little light thrown back on the far rim."""
    colours = colours or BARK
    p, w = b.curve(way), np.interp(np.linspace(0, 1, 24 * (len(way) - 1)), np.linspace(0, 1, len(widths)), widths)
    w = w * (1 + 0.10 * (b.line_noise(len(w), 14, rng, 3) - 0.5) * 2)
    d = np.gradient(p, axis=0)
    n = np.stack([-d[:, 1], d[:, 0]], 1) / np.maximum(np.linalg.norm(d, axis=1), 1e-6)[:, None]
    n = n * np.where(n[:, :1] * 0.7 + n[:, 1:] > 0, -1, 1)                                 # points to the light: left and up
    s.limb(p, w, b.ramp(colours, np.float32(0.10)))
    for v in np.linspace(-0.92, 0.92, 9 if w.max() > 14 else 4):
        lit = 0.38 + 0.46 * v + 0.42 * max(0, v - 0.45) - (0.10 if -0.85 < v < -0.3 else 0)
        for _ in range(3):
            i = int(rng.integers(0, max(1, len(p) - 6)))
            j = min(len(p), i + int(rng.integers(8, 26)))
            s.limb(p[i:j] + n[i:j] * (w[i:j] * (v * 0.5 + rng.normal(0, 0.03)))[:, None], np.maximum(w[i:j] * rng.uniform(0.05, 0.14) * np.sin(np.linspace(0.2, math.pi - 0.2, j - i)), 0.8), b.ramp(colours, np.float32(lit + rng.normal(0, 0.10))))
    for v, lit in ((0.90, 1.0), (0.80, 0.86)):                                             # the rim that looks at the sun
        s.limb(p + n * (w * v * 0.5)[:, None], np.maximum(w * 0.055, 0.8), b.ramp(colours, np.float32(lit)))
    return p
