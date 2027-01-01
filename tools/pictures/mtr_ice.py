"""Ice and stone: what is hard and hewn. (mtr_make.py)"""
import math

import numpy as np
from scipy import ndimage

from mtr_brush import LIGHT, cells, cloud, cracked, edges, hewn, mix, noise, ramp, smooth, threads


# --- ice -----------------------------------------------------------------------------------------------------------------------------------
def glassy(pic, high, face, normal, s, v, tones, seed, frost=0.0, foot=0.25):
    """Lays one crystal on the picture: every face a window into the same cloudy inside, seen at its own slant; the edges between them catch the light."""
    inside = high > 0
    if not inside.any():
        return
    lit = np.clip((normal * LIGHT).sum(-1), -0.3, 1)
    sx, sy = pic.x + normal[..., 0] * 46, pic.y + normal[..., 1] * 30                        # each face shows the inside from its own side
    veil = cloud(sx / 62, sy / 15, seed, 4)                                                 # long clouds that froze in it
    flaw = threads(sx / 34 + veil * 0.5, sy / 12, seed + 3, 2)
    own = np.random.default_rng(seed).uniform(-0.10, 0.10, face.max() + 1)[face]
    t = 0.16 + 0.62 * np.clip(lit, 0, 1) ** 1.15 + 0.22 * veil + own + 0.10 * smooth(0.5, 1.0, s)
    sweep = ((pic.x * (0.3 + normal[..., 0]) + pic.y * normal[..., 1] * 1.5) / 60 + own * 9) % 1.0
    t += 0.10 * (sweep - 0.5)
    t += 0.20 * smooth(foot, 0.0, s) * (0.5 + cloud(pic.x / 9, pic.y / 9, seed + 5, 3)) + frost
    col = ramp(tones, np.clip(t, 0.02, 0.97))
    pic.lay(ndimage.gaussian_filter(inside.astype(float), 0.35 * pic.more), col)
    pic.shine(inside * smooth(0.80, 0.97, flaw) * 0.55 * (0.4 + 0.6 * (lit > 0.25)), tones[4])          # cracks deep inside
    line = edges(face, inside)
    broken = smooth(-0.35, 0.35, noise(pic.x / 17, pic.y / 17, seed + 9))
    pic.dim(pic.blur(np.roll(line, int(pic.more * 1.2), 0), 0.9) * 1.1 * broken)            # one dark breath under each edge
    pic.shine(pic.blur(line, 0.55) * 2.3 * broken, tones[4])
    far = pic.deep(inside)
    gx, gy, _ = pic.slope(ndimage.gaussian_filter(inside.astype(float), 2.2 * pic.k), 0.4)
    up = smooth(0.1, 0.9, (gx * LIGHT[0] + gy * LIGHT[1]) / np.maximum(np.hypot(gx, gy), 1e-4))
    rim = smooth(2.6, 0.2, far) * inside
    pic.shine(rim * up * 0.95, tones[4])
    pic.lay(rim * (1 - up) * 0.62, tones[0])


def crystal(pic, base, tip, half, tones, seed, frost=0.0, sides=5, chips=4, steps=1, gleam=None):
    p = pic.round([base, tip], half * 1.5)
    high, face, normal, s, v = hewn(p.x, p.y, base, tip, half, np.random.default_rng(seed), sides, chips, steps=steps)
    glassy(p, high, face, normal, s, v, tones, seed + 1, frost)
    if gleam is not None:
        m = np.exp(-((s - gleam - v * 0.03) / 0.030) ** 2) + 0.6 * np.exp(-((s - gleam - 0.07 - v * 0.03) / 0.010) ** 2)
        p.shine((high > 0) * m * 0.75 * (normal[..., 1] < 0.35), tones[4])


def ice_blade(pic, tones, k, seed):
    """One long crystal, hewn flat, with shorter ones beside it that all look forward; it is broken off at the wrist. What moves in it is a gleam."""
    for i, (a, b, half) in enumerate([((44, 78), (232, 28), 15), ((60, 100), (268, 144), 16), ((150, 78), (330, 52), 12)]):
        crystal(pic, a, b, half, tones, seed * 7 + 10 * i, -0.05)
    crystal(pic, (18, 90), (507, 86), 33, tones, seed, 0.02, 6, 6, 3, 0.12 + 0.25 * k)
    for i, (a, b, half) in enumerate([((34, 76), (126, 20), 14), ((30, 104), (150, 156), 15)]):
        crystal(pic, a, b, half, tones, seed * 9 + 10 * i, 0.03)


# --- earth ---------------------------------------------------------------------------------------------------------------------------------
MOSS = [np.array(c) / 255.0 for c in ((44, 62, 26), (92, 116, 44), (158, 176, 84))]


def rocky(pic, high, face, normal, tones, seed, moss=0.5):
    """Lays one stone on the picture: flat hewn faces, a coarse grain, layers in it, a chipped bright edge above and deep shade below; moss where rain stands."""
    inside = high > 0
    if not inside.any():
        return
    n1 = noise(pic.x / 7.5, pic.y / 7.5, seed + 1)
    bump = cloud(pic.x / 13, pic.y / 11, seed, 4) * 3.0 + threads(pic.x / 30 + n1 * 0.2, pic.y / 22, seed + 2, 2) * 1.6
    bx, by, _ = pic.slope(bump, 0.35)
    rough = normal + np.dstack([bx * 0.55, by * 0.55, np.zeros_like(bx)])
    lit = np.clip((rough * LIGHT).sum(-1), -0.25, 1.1)
    own = np.random.default_rng(seed).uniform(-0.07, 0.07, face.max() + 1)[face]
    layers = noise(pic.x / 90 + 0.2 * n1, pic.y / 6.5 + 0.5 * noise(pic.x / 60, pic.y / 40, seed + 4), seed + 3)
    t = 0.06 + 0.86 * np.clip(lit, 0, 1) ** 1.25 + own * 1.4 + 0.07 * layers + 0.07 * cloud(pic.x / 4, pic.y / 4, seed + 5, 2)
    pic.lay(ndimage.gaussian_filter(inside.astype(float), 0.35 * pic.more), ramp(tones, np.clip(t, 0, 1)))
    line = edges(face, inside)
    broken = smooth(-0.45, 0.25, noise(pic.x / 14, pic.y / 14, seed + 9))
    pic.dim(pic.blur(np.roll(line, int(pic.more * 1.6), 0), 1.1) * 1.3 * broken)
    pic.shine(pic.blur(line, 0.7) * 1.5 * broken * (lit > 0.15), tones[4])
    vein = threads(pic.x / 52 + 0.35 * n1, pic.y / 40 + 0.2 * n1, seed + 12, 1)            # thin cracks, dark, each with a lit lip below
    crack = smooth(0.965, 0.992, vein) * smooth(0.0, 0.35, noise(pic.x / 50, pic.y / 50, seed + 13)) * inside
    pic.dim(crack * 0.85)
    pic.shine(np.roll(crack, int(1.3 * pic.k), 0) * 0.35, tones[4])
    far = pic.deep(inside)
    gx, gy, _ = pic.slope(ndimage.gaussian_filter(inside.astype(float), 2.2 * pic.k), 0.4)
    up = smooth(0.0, 0.9, (gx * LIGHT[0] + gy * LIGHT[1]) / np.maximum(np.hypot(gx, gy), 1e-4))
    pic.shine(smooth(2.6, 0.5, far) * inside * up * 0.7 * broken, tones[4])
    pic.dim(smooth(5.0, 0.0, far) * inside * (1 - up) * 0.55)
    if moss > 0:
        patch = cloud(pic.x / 24, pic.y / 16, seed + 21, 4) + 0.55 * np.clip(-normal[..., 1], 0, 1) + 0.25 * smooth(14, 2, far) * up
        m = smooth(0.0, 0.10, patch - (1.02 - moss * 0.75)) * inside
        tuft = cloud(pic.x / 2.6, pic.y / 3.4, seed + 22, 2)
        edge = np.roll(m, int(1.6 * pic.k), 0) * (1 - m)
        pic.dim(edge * 0.5 * inside)
        pic.lay(m * 0.95, ramp(MOSS, np.clip(0.34 + 0.50 * tuft + 0.45 * np.clip(lit, 0, 1) - 0.12, 0, 1)))


def stone(pic, base, tip, half, tones, seed, moss=0.0, sides=5, chips=5, steps=1, blunt=0.6):
    p = pic.round([base, tip], half * 1.5)
    high, face, normal, s, v = hewn(p.x, p.y, base, tip, half, np.random.default_rng(seed), sides, chips, blunt, steps)
    rocky(p, high, face, normal, tones, seed + 1, moss)


def crumb(pic, x, y, r, turn, tones, seed):
    d = np.array([math.cos(turn), math.sin(turn)]) * r
    stone(pic, (x - d[0], y - d[1]), (x + d[0], y + d[1]), r * 0.85, tones, seed, 0, 4, 3, 0, 0.7)


def earth_blade(pic, tones, k, seed):
    """One heavy blade of hewn rock, broad and blunt, bound to the fist by lumps; it moves like a stone: not at all. Only two pebbles ride beside it."""
    for i, (x, y, r, way) in enumerate([(214, 24, 7, 1), (352, 158, 6, -1), (402, 26, 4.5, 1)]):
        a = TAU_ * (k / 4 + i * 0.37)
        crumb(pic, x + 3 * math.cos(a), y + 4 * math.sin(a), r, 0.5 * i + TAU_ * k / 4 * 0.12 * way, tones, seed * 3 + i)
    for i, (a, b, half, blunt) in enumerate([((66, 62), (170, 40), 25, 0.8), ((60, 116), (176, 138), 24, 0.8)]):
        stone(pic, a, b, half, tones, seed * 5 + i * 11, 0.35, 5, 4, 1, blunt)
    stone(pic, (34, 90), (504, 88), 55, tones, seed, 0.36, 6, 14, 4, 0.58)
    for i, (a, b, half, blunt) in enumerate([((16, 66), (92, 56), 27, 0.85), ((18, 116), (98, 122), 25, 0.85), ((30, 92), (118, 92), 23, 0.75)]):
        stone(pic, a, b, half, tones, seed * 9 + i * 7, 0.5 if i == 0 else 0.0, 5, 4, 0, blunt)


TAU_ = 2 * math.pi


# --- the skin of an arm --------------------------------------------------------------------------------------------------------------------
# 256 along the arm, 128 once round it; it closes up both ways. The fourth number is no cover but how high it stands: the border creeps along it, and the arm gets thicker by it.

def strewn(pic, seed, many, long, paint):
    """Lumps laid on the sheet one over the other like shingles, those nearer the fingers below; what goes over an edge comes in at the other side. -> how high each place stands."""
    rng = np.random.default_rng(seed)
    high = np.zeros(pic.n)
    places = []
    for i in range(many):                                       # in rows, or there would be holes and heaps
        places.append(((i + rng.uniform(-0.3, 0.3)) / many * 256, (i * 0.382 + rng.uniform(-0.06, 0.06)) % 1.0 * 128))
    for i, (x, y) in sorted(enumerate(places), key=lambda p: -p[1][0] + rng.uniform(-50, 50)):
        size, turn, own = rng.uniform(*long), rng.normal(0, 0.16), rng.uniform(0.35, 1.0)
        one = pic.__class__(256, 128, pic.px, pic.more)         # each is painted alone in the middle of a sheet and then pushed round to its place
        a = (128 - size / 2 * math.cos(turn), 64 - size / 2 * math.sin(turn))
        paint(one, a, (a[0] + size * math.cos(turn), a[1] + size * math.sin(turn)), size, seed + i * 7)
        to = (int(round((y - a[1]) * pic.k)), int(round((x - a[0]) * pic.k)))
        m, col = np.roll(one.a, to, (0, 1)), np.roll(one.col, to, (0, 1))
        high[...] = high * (1 - m) + own * m
        pic.col[...] = pic.col * (1 - m[..., None]) + col
        pic.a[...] = pic.a * (1 - m) + m
    return high


def ice_skin(pic, tones, seed):
    """Long hewn shards that lie along the arm, one over the other, their points to the fingers."""
    pic.lay(np.ones(pic.n), mix(tones[0], tones[1], 0.5))
    high = strewn(pic, seed, 30, (58, 104), lambda one, a, b, size, s: crystal(one, a, b, size * 0.20 + 4, tones, s, 0.02, 5, 3, 1))
    return np.dstack([pic.col / np.maximum(pic.a, 1e-4)[..., None], np.clip(0.15 + 0.75 * high, 0, 1)])


def earth_skin(pic, tones, seed):
    """Lumps of rock pressed into each other, dark between them, moss on some."""
    pic.lay(np.ones(pic.n), tones[0] * 0.6)
    high = strewn(pic, seed, 24, (38, 66), lambda one, a, b, size, s: stone(one, a, b, size * 0.30 + 5, tones, s, 0.45 if s % 3 == 0 else 0.0, 5, 4, 0, 0.8))
    return np.dstack([pic.col / np.maximum(pic.a, 1e-4)[..., None], np.clip(0.10 + 0.80 * high, 0, 1)])


# --- what grows over the foe and breaks ------------------------------------------------------------------------------------------------------
# 300 x 300, struck at (110, 158), the blow runs to the right. Each piece: a picture of its own as large, clear where it is not.

HIT = (110.0, 158.0)


def plate(pic, seed, wide=80, torn=0.34, runs=1.0):
    """The outline of a crust that grew over somebody: tall and slim as a body, broad at the shoulders; its rim creeps on in rags, and below it runs down in tongues of unlike length. No ball and no shield."""
    wander = cloud(pic.y / 60 + 3, pic.y * 0 + 1.5, seed + 5, 2)
    mid = 150 - (pic.y - 150) * 0.10 + 18 * wander
    half = wide * np.interp(pic.y, [0, 60, 110, 170, 235, 300], [0.50, 0.86, 1.0, 0.90, 0.66, 0.46])
    d = (pic.x - mid) / half
    top = 30 + 62 * np.abs(d) ** 1.9 - 24 * cloud(pic.x / 40, pic.x * 0 + 7.5, seed + 6, 2)
    low = 246 - 58 * np.abs(d) ** 1.8 + runs * (52 * noise(pic.x / 21, pic.x * 0 + 2.5, seed + 7) + 14 * noise(pic.x / 9, pic.x * 0 + 4.5, seed + 8))
    f = np.minimum(1 - np.abs(d), np.minimum(pic.y - top, low - pic.y) / 60)
    rag = cloud(pic.x / 42, pic.y / 42, seed, 4)
    m = f + torn * rag * smooth(0.55, 0.0, f) > 0.03
    lab, n = ndimage.label(m)                                   # the whole of it, and no more than a few islands
    if n > 1:
        size = ndimage.sum(m, lab, range(1, n + 1))
        m = np.isin(lab, 1 + np.where(size > 0.002 * m.sum())[0])
    m = ndimage.binary_fill_holes(m)
    return ndimage.gaussian_filter(m.astype(float), 0.6 * pic.more)


def ice_grown(w, h, px, more, tones, seed, Pic):
    """Crystals in a row, all looking the way of the blow, as they grow out of a rock: with one point in common they would be a star. Each long one is two pieces, for it will snap."""
    rng = np.random.default_rng(seed)
    out = []
    row = [(-0.30, 168, 25, 2), (0.30, 150, 23, 2), (-0.86, 138, 20, 2), (-1.42, 96, 17, 1), (0.02, 104, 22, 1), (0.74, 92, 17, 1), (-0.58, 92, 17, 1)]
    for i, (a, long, half, parts) in enumerate(row):
        a += rng.normal(0, 0.05)
        foot = (HIT[0] - 2 + 30 * a * 0.25 - 10 * math.cos(a), HIT[1] + 34 * a)
        tip = (foot[0] + long * math.cos(a), foot[1] + long * math.sin(a))
        whole = Pic(w, h, px, more)
        crystal(whole, foot, tip, half, tones, seed * 11 + i * 13, 0.02, 5, 4, 1)
        if parts == 1:
            out.append((whole, a, i))
            continue
        s = ((whole.x - foot[0]) * math.cos(a) + (whole.y - foot[1]) * math.sin(a)) / long
        v = (-(whole.x - foot[0]) * math.sin(a) + (whole.y - foot[1]) * math.cos(a)) / half
        cut = s - (0.50 + 0.10 * rng.random() + 0.10 * v * rng.choice([-1, 1]) + 0.05 * np.abs(((v * 1.6 + rng.random()) % 1) - 0.5))
        for side in (-1, 1):
            p = Pic(w, h, px, more)
            m = smooth(-0.004, 0.004, cut * side)
            p.col[...], p.a[...] = whole.col * m[..., None], whole.a * m
            fresh = smooth(0.075, 0.0, cut * side) * m
            p.shine(fresh * (0.55 + 0.45 * noise(p.x / 5, p.y / 5, seed + i)), tones[4])
            out.append((p, a, i))
    all_ = Pic(w, h, px, more)
    for p, _, _ in out:
        all_.col[...], all_.a[...] = all_.col * (1 - p.a[..., None]) + p.col, all_.a * (1 - p.a) + p.a
    return all_, out


def broken(whole, inside, part, edge_paint, Pic, px, more, w, h):
    """The pieces of a crust: the same paint, and each its own broken rim."""
    out = []
    for i in range(part.max() + 1):
        m = part == i
        p = Pic(w, h, px, more)
        soft = ndimage.gaussian_filter(m.astype(float), 0.45 * more)
        p.col[...], p.a[...] = whole.col / np.maximum(whole.a, 1e-4)[..., None] * (soft * np.minimum(whole.a * 1.0, 1))[..., None], soft * whole.a
        edge_paint(p, m, p.deep(m), i)
        out.append((p, 0.0, i))
    return out


def earth_grown(w, h, px, more, tones, seed, Pic):
    """A crust of dry clay and stones; it breaks as dried ground does, the long way first, and every later crack ends at an earlier one."""
    whole = Pic(w, h, px, more)
    inside = plate(whole, seed + 31, 90, 0.24, 0.30)          # blunt: clay does not run
    far = whole.deep(inside)
    bump = smooth(0, 46, far) * 30 + 7 * cloud(whole.x / 44, whole.y / 44, seed + 1, 3)
    which, off, edge = cells(whole.x, whole.y, 9, seed + 2, 300, 300)
    tilt = np.random.default_rng(seed).normal(0, 0.20, (which.max() + 1, 2))[which]
    bump = bump + (off * tilt).sum(-1) * 0.9
    gx, gy, gz = whole.slope(bump, 1.2)
    rocky(whole, np.where(inside > 0.5, 5.0, 0.0), which, np.dstack([gx, gy, gz]), tones, seed + 3, 0.30)
    part = cracked(whole, inside, 11, np.random.default_rng(seed + 4), (HIT[0] / w, HIT[1] / h), None, 1.0, 11)

    def rim(p, m, deep, i):
        sx, sy, _ = p.slope(ndimage.gaussian_filter(m.astype(float), 2.0 * p.k), 0.4)
        up = smooth(-0.2, 0.8, (sx * LIGHT[0] + sy * LIGHT[1]) / np.maximum(np.hypot(sx, sy), 1e-4))
        p.shine(smooth(3.6, 0.8, deep) * m * up * 0.65, tones[4])
        p.dim(smooth(8.0, 0.0, deep) * m * (1 - up) * 0.75)
    return whole, broken(whole, inside, part, rim, Pic, px, more, w, h)


def earth_bed(pic, tones, seed):
    """What is seen in its cracks."""
    pic.lay(plate(pic, seed + 31, 86, 0.24, 0.28), tones[0] * 0.55)


def light_grown(w, h, px, more, tones, seed, Pic):
    """A pane of light, its corners straight; it breaks into long slivers that lie nearly along the blow."""
    whole = Pic(w, h, px, more)
    rng = np.random.default_rng(seed)
    corners = [(78, 92), (128, 22), (204, 40), (232, 128), (214, 214), (168, 282), (104, 244), (70, 168)]
    corners = [(x + rng.uniform(-9, 9), y + rng.uniform(-9, 9)) for x, y in corners]
    inside = whole.mask(corners)
    d = (whole.x * 0.83 + whole.y * 0.55) / 60
    gleam = smooth(0.10, 0.34, noise(d, d * 0 + 3.3, seed)) * 0.8 + 0.4 * smooth(0.28, 0.5, noise(d * 3.1, d * 0 + 9.3, seed + 1))
    whole.lay(inside, ramp(tones, np.clip(0.36 + 0.64 * gleam, 0, 1)), 1.0)
    whole.a[...] *= np.clip(0.38 + 0.48 * gleam, 0, 1)
    whole.col[...] *= np.clip(0.38 + 0.48 * gleam, 0, 1)[..., None]
    part = cracked(whole, inside, 11, rng, (HIT[0] / w, HIT[1] / h), -0.22, 1.0, 1.6)

    def rim(p, m, deep, i):
        p.lay(smooth(11, 2, deep) * m * 0.55, tones[1])                          # gold towards its edge, a white line, and a deep golden one outside: so it is seen by day too
        p.lay(smooth(4.4, 2.4, deep) * m * 0.95, tones[4])
        p.lay(smooth(2.0, 0.6, deep) * m * 0.90, tones[0])
    return whole, broken(whole, inside, part, rim, Pic, px, more, w, h)


# --- small things --------------------------------------------------------------------------------------------------------------------------
def ice_bit(pic, tones, n, seed):
    c, r = 20, (13, 10, 8, 11)[n]
    a = (-0.5, 0.4, 1.0, -1.1)[n]
    d = (math.cos(a) * r, math.sin(a) * r)
    crystal(pic, (c - d[0], c - d[1]), (c + d[0], c + d[1]), (5.5, 6.5, 5, 3.4)[n], tones, seed + n * 7, 0.12, 5, 2, 0)


def earth_bit(pic, tones, n, seed):
    crumb(pic, 20, 20, (12, 10, 8, 6)[n], 0.4 + n, tones, seed + n * 5)


def ice_lump(pic, tones, seed):
    """A fist of ice that looks at us: a hewn lump."""
    crystal(pic, (12, 62), (70, 22), 33, tones, seed + 5, 0.06, 6, 7, 0)
    crystal(pic, (28, 78), (84, 46), 24, tones, seed + 6, 0.06, 5, 5, 0)
    crystal(pic, (18, 30), (60, 62), 22, tones, seed + 8, 0.10, 5, 4, 0)


def earth_lump(pic, tones, seed):
    stone(pic, (14, 50), (82, 46), 34, tones, seed + 5, 0.35, 7, 9, 1, 0.9)
    stone(pic, (40, 74), (82, 62), 17, tones, seed + 6, 0.0, 5, 4, 0, 0.9)


# --- what stands out of the arm itself: 100 x 64, rooted at (14, 44), it leans forward and up. Three unlike ones ----------------------------------
def ice_sprout(pic, tones, n, seed):
    for i, (b, half) in enumerate([[((88, 14), 9), ((58, 8), 7), ((70, 36), 7)], [((72, 8), 8), ((92, 28), 8)], [((94, 20), 9), ((48, 12), 6)]][n]):
        crystal(pic, (12 + 5 * i, 46 - 2 * i), b, half, tones, seed + n * 17 + i * 5, 0.04, 5, 3, 1)


def earth_sprout(pic, tones, n, seed):
    for i, (a, b, half) in enumerate([[((14, 42), (62, 26), 15), ((34, 50), (78, 44), 11)], [((12, 46), (54, 34), 17)], [((16, 46), (48, 22), 13), ((36, 50), (84, 38), 12)]][n]):
        stone(pic, a, b, half, tones, seed + n * 13 + i * 5, 0.5 if (n + i) % 2 == 0 else 0.0, 5, 4, 0, 0.8)
