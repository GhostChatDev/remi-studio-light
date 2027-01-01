"""Paint by code: noise, colour ramps, a round body in light, leaves, and at the end thousands of strokes of a bristle brush over everything.
Only for the sample place (ford_more.py). All colours are float 0..1, all pictures arrays [y, x, ...]. Light always comes from the left and from above.

    rng = np.random.default_rng(3)
    t = noise((1080, 1920), 200, rng)                   soft clouds of numbers 0..1; stretch=(4, 1): four times as wide as high
    rgb = ramp(["2b3350", "d99a6b", "ffe3a6"], t)       colours along t, mixed in OKLab so that no gray mud comes between two hues
    rgb = brushed(rgb, flow, rng)                       paints it again with strokes, large ones first; flow: the way of the strokes in radians
"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
import pic_key

M1 = np.array([[0.4122214708, 0.5363325363, 0.0514459929], [0.2119034982, 0.6806995451, 0.1073969566], [0.0883024619, 0.2817188376, 0.6299787005]], np.float32)
M2 = np.array([[0.2104542553, 0.7936177850, -0.0040720468], [1.9779984951, -2.4285922050, 0.4505937099], [0.0259040371, 0.7827717662, -0.8086757660]], np.float32)
N1, N2 = np.linalg.inv(M1).astype(np.float32), np.linalg.inv(M2).astype(np.float32)


# --- numbers and colours ------------------------------------------------------------------------------------------------------------------
def hexa(c):
    return np.array([int(c[i:i + 2], 16) / 255 for i in (0, 2, 4)], np.float32)


def lab(rgb):
    a = np.where(rgb <= 0.04045, rgb / 12.92, ((np.maximum(rgb, 0) + 0.055) / 1.055) ** 2.4)
    return np.cbrt(np.maximum(a @ M1.T, 0)) @ M2.T


def rgb_of(oklab):
    a = np.clip((oklab @ N2.T) ** 3 @ N1.T, 0, 1)
    return np.where(a <= 0.0031308, a * 12.92, 1.055 * a ** (1 / 2.4) - 0.055).astype(np.float32)


def ramp(colours, t, stops=None):
    """The colours laid along 0..1 and read at t."""
    knots = lab(np.array([hexa(c) for c in colours]))
    at = np.linspace(0, 1, len(colours)) if stops is None else np.array(stops, float)
    table = rgb_of(np.stack([np.interp(np.linspace(0, 1, 512), at, knots[:, i]) for i in range(3)], 1).astype(np.float32))
    return table[np.uint16(np.clip(np.nan_to_num(t), 0, 1) * 511)]


def mix(a, b, t):
    t = np.asarray(t, np.float32)
    return a + (b - a) * (t[..., None] if t.ndim == 2 else t)


def smooth(t, a=0.0, b=1.0):
    t = np.clip((t - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def grid(shape):
    y, x = np.mgrid[0:shape[0], 0:shape[1]].astype(np.float32)
    return x, y


def noise(shape, cell, rng, octaves=4, stretch=(1, 1), keep=0.5):
    """Soft noise 0..1 (about, mean 0.5). cell: px of the largest blots."""
    out, weight, total = np.zeros(shape, np.float32), 1.0, 0.0
    for o in range(octaves):
        c = cell / 2 ** o
        if c < 1.5:
            break
        small = rng.random((int(shape[0] / (c * stretch[1])) + 4, int(shape[1] / (c * stretch[0])) + 4)).astype(np.float32)
        h, w = shape[0] / (c * stretch[1]), shape[1] / (c * stretch[0])
        out += weight * np.asarray(Image.fromarray(small).resize((shape[1], shape[0]), Image.BICUBIC, (1, 1, 1 + w, 1 + h)))
        total += weight
        weight *= keep
    return np.clip((out / total - 0.5) * 1.5 + 0.5, 0, 1)


def line_noise(n, cell, rng, octaves=4, keep=0.5):
    """The same along one line."""
    return noise((4, n), cell, rng, octaves, keep=keep)[1] if cell >= 1.5 else rng.random(n).astype(np.float32)


def warped(a, dx, dy):
    """The picture read at places that lie dx, dy away (nearest px)."""
    x, y = grid(a.shape[:2])
    return a[np.clip(np.rint(y + dy), 0, a.shape[0] - 1).astype(int), np.clip(np.rint(x + dx), 0, a.shape[1] - 1).astype(int)]


# --- a canvas for things that lie over each other ------------------------------------------------------------------------------------------
class Sheet:
    """A see-through canvas, drawn twice as large, for leaves, blades, stones and trunks."""

    def __init__(self, wide, high, k=2):
        self.k, self.size = k, (wide, high)
        self.im = Image.new("RGBA", (wide * k, high * k))
        self.d = ImageDraw.Draw(self.im)

    def shape(self, points, colour, alpha=255):
        c = tuple(int(v) for v in np.clip(np.asarray(colour) * 255 + 0.5, 0, 255)) + (alpha,)
        self.d.polygon([(x * self.k, y * self.k) for x, y in points], fill=c)

    def leaf(self, x, y, angle, long_, wide, colour):
        """One dab of a small pointed brush."""
        c, s, k = math.cos(angle) * self.k, math.sin(angle) * self.k, self.k
        at = lambda u, v: (x * k + u * c - v * s, y * k + u * s + v * c)
        f = tuple(int(v) for v in np.clip(np.asarray(colour) * 255 + 0.5, 0, 255)) + (255,)
        self.d.polygon([at(-long_ * .5, 0), at(-long_ * .2, wide * .5), at(long_ * .2, wide * .42), at(long_ * .5, 0), at(long_ * .15, -wide * .5), at(-long_ * .25, -wide * .4)], fill=f)

    def blade(self, x, y, high, lean, wide, colour):
        """A blade of grass, bent over by lean px at its tip."""
        k, f = self.k, tuple(int(v) for v in np.clip(np.asarray(colour) * 255 + 0.5, 0, 255)) + (255,)
        way = [(x + lean * u * u, y - high * u * (1 - 0.12 * u * abs(lean) / max(high, 1)), wide * (1 - u) ** 0.8 / 2) for u in (0, 0.35, 0.7, 1)]
        self.d.polygon([((a - w) * k, b * k) for a, b, w in way] + [((a + w) * k, b * k) for a, b, w in reversed(way)], fill=f)

    def limb(self, points, widths, colour):
        """A trunk or branch along points; widths at each of them."""
        p, w = np.array(points, float), np.array(widths, float)
        way = np.gradient(p, axis=0)
        n = np.stack([-way[:, 1], way[:, 0]], 1) / np.maximum(np.linalg.norm(way, axis=1), 1e-6)[:, None] * w[:, None] / 2
        self.shape(np.concatenate([p + n, (p - n)[::-1]]).tolist(), colour)

    def rgba(self):
        """(colour, alpha), small again; under the clear parts the colour goes on."""
        a = np.asarray(self.im, np.float32) / 255
        k, (w, h) = self.k, self.size
        a[..., :3] *= a[..., 3:]
        a = a.reshape(h, k, w, k, 4).mean((1, 3))
        alpha = a[..., 3]
        rgb = pic_key.fill(a[..., :3] / np.maximum(alpha, 1e-4)[..., None], alpha > 0.02)
        return rgb.astype(np.float32), alpha


def over(low, high):
    """high laid on low, both (rgb, alpha)."""
    (a, b), (c, d) = low, high
    out = d + b * (1 - d)
    return (c * d[..., None] + a * (b * (1 - d))[..., None]) / np.maximum(out, 1e-5)[..., None], out


def curve(points, n=24):
    """A soft line through points."""
    p = np.array([points[0]] + list(points) + [points[-1]], float)
    out = []
    for i in range(1, len(p) - 2):
        t = np.linspace(0, 1, n, endpoint=i == len(p) - 3)[:, None]
        a, b, c, d = p[i - 1], p[i], p[i + 1], p[i + 2]
        out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.concatenate(out)


# --- round bodies in light -------------------------------------------------------------------------------------------------------------
class Puffs:
    """Clouds and crowns: many soft balls lie over each other in a sheet of light (0 in the shade, 1 in the sun) and a sheet of cover."""

    def __init__(self, shape, rng, light=(-0.62, -0.66), rough=0.16):
        self.t, self.a = np.zeros(shape, np.float32), np.zeros(shape, np.float32)
        self.rng, self.kinds = rng, []
        x, y = grid((160, 160))
        x, y = (x - 79.5) / 64, (y - 79.5) / 64
        for _ in range(12):
            r = np.hypot(x, y) * (1 + rough * (noise((160, 160), 60, rng, 4) - 0.5) * 2)
            z = np.sqrt(np.clip(1 - r * r, 0, 1))
            lit = 0.5 + 0.5 * (x * light[0] + y * light[1] + z * 0.35) / 1.0
            edge = 0.05 + 0.33 * smooth(0.55 - lit, -0.1, 0.35)                 # hard rim to the sun, soft one in the shade
            self.kinds.append((np.clip(lit + (noise((160, 160), 26, rng, 3) - 0.5) * 0.25, 0, 1), np.clip((1 - r) / edge, 0, 1)))

    def put(self, x, y, r, light=0.0, strong=0.95, flat=1.0, gain=1.0):
        """light is added to the light of this ball: more for those near the sun, less for those below and behind."""
        t, a = self.kinds[self.rng.integers(12)]
        w, h = max(3, int(r * 2.5)), max(3, int(r * 2.5 * flat))
        t, a = (np.asarray(Image.fromarray(v).resize((w, h), Image.BILINEAR)) for v in (t, a))
        x0, y0 = int(x - w / 2), int(y - h / 2)
        u0, v0, u1, v1 = max(0, -x0), max(0, -y0), min(w, self.t.shape[1] - x0), min(h, self.t.shape[0] - y0)
        if u1 <= u0 or v1 <= v0:
            return
        a = a[v0:v1, u0:u1] * strong
        s = np.s_[y0 + v0:y0 + v1, x0 + u0:x0 + u1]
        self.t[s] += (np.clip((t[v0:v1, u0:u1] - 0.5) * gain + 0.5 + light, 0, 1) - self.t[s]) * a
        self.a[s] += (1 - self.a[s]) * a


# --- the brush ----------------------------------------------------------------------------------------------------------------------------
ANGLES = 24
_stamps = {}


def _stamp(r, rng):
    """Strokes of a bristle brush, r px half wide, in all directions: (cover, thickness of the paint)."""
    if r in _stamps:
        return _stamps[r]
    n = int(r * 3.4) * 2 + 1
    x, y = grid((n, n))
    x, y = (x - n // 2) / r, (y - n // 2) / r
    out = []
    for i in range(ANGLES):
        row = []
        for _ in range(4):
            a = math.pi * i / ANGLES
            bend = rng.normal(0, 0.10)
            u, v = x * math.cos(a) + y * math.sin(a), -x * math.sin(a) + y * math.cos(a)
            v = v + bend * u * u
            hair = rng.random(64).astype(np.float32)
            hair = np.convolve(np.pad(hair, 1, mode="wrap"), [0.25, 0.5, 0.25], "valid")
            bristle = np.interp(v * 16 + 32, np.arange(64), hair)                 # one height for each hair
            start, end = -2.1 + 0.5 * bristle, 2.0 - 1.1 * np.interp(v * 16 + 32, np.arange(64), hair[::-1])
            cover = np.clip((1.02 - np.abs(v)) * r * 0.55, 0, 1) * np.clip((u - start) * r * 0.5, 0, 1) * np.clip((end - u) * r * 0.3 + 0.2, 0, 1)
            row.append(((cover * (0.62 + 0.38 * bristle)).astype(np.float32), ((bristle - 0.5) * cover).astype(np.float32)))
        out.append(row)
    _stamps[r] = out
    return out


def brushed(rgb, flow, rng, sizes=(26, 13, 7), strong=0.9, jitter=0.012, relief=0.05, where=None, fine=0.035, dense=1.0):
    """The picture painted again. Large strokes everywhere, smaller ones only where the picture needs them: that is what makes calm places calm.
    where: a mask, strokes are set only there. fine: how far off (0..1) the paint may be before a smaller stroke mends it."""
    high, wide = rgb.shape[:2]
    out = pic_key.blur(rgb, sizes[0] * 0.8).astype(np.float32)
    for level, r in enumerate(sizes):
        aim = pic_key.blur(rgb, max(1, r * 0.35)).astype(np.float32)
        step = r * (1.05 if level else 0.9) / dense
        gx, gy = np.meshgrid(np.arange(step / 2, wide, step), np.arange(step / 2, high, step))
        px, py = (np.clip(g.ravel() + rng.uniform(-0.6, 0.6, g.size) * step, 0, m - 1).astype(int) for g, m in ((gx, wide), (gy, high)))
        if where is not None:
            keep = where[py, px]
            px, py = px[keep], py[keep]
        if level:
            off = pic_key.blur(np.abs(out - aim).max(2), max(1, r // 2))
            keep = off[py, px] > fine * rng.uniform(0.6, 1.4, len(px))
            px, py = px[keep], py[keep]
        order = rng.permutation(len(px))
        px, py = px[order], py[order]
        colour = aim[py, px] + rng.normal(0, jitter, (len(px), 1)).astype(np.float32) + rng.normal(0, jitter * 0.5, (len(px), 3)).astype(np.float32)
        way = np.asarray(flow, np.float32)
        way = (way[py, px] if way.ndim else np.full(len(px), way)) + rng.normal(0, 0.16, len(px))
        turn = np.rint(way / math.pi * ANGLES).astype(int) % ANGLES
        kind = rng.integers(0, 4, len(px))
        stamps, half = _stamp(r, rng), int(r * 3.4)
        for x, y, c, t, k in zip(px.tolist(), py.tolist(), colour, turn.tolist(), kind.tolist()):
            cover, thick = stamps[t][k]
            x0, y0, x1, y1 = max(x - half, 0), max(y - half, 0), min(x + half + 1, wide), min(y + half + 1, high)
            s = np.s_[y0 - y + half:y1 - y + half, x0 - x + half:x1 - x + half]
            here = out[y0:y1, x0:x1]
            here += (c + relief * thick[s][..., None] - here) * (cover[s] * strong)[..., None]
    return np.clip(out, 0, 1)


def flow_of(gray, r=8, rest=0.0):
    """The way strokes should run: along the edges of the picture, not across them; where nothing is, in the direction `rest`."""
    g = pic_key.blur(gray, r)
    gy, gx = np.gradient(g)
    xx, yy, xy = (pic_key.blur(v, r * 2) for v in (gx * gx, gy * gy, gx * gy))
    base = float(np.percentile(xx + yy, 60)) + 1e-9
    xx, yy, xy = xx - base * 0.6 * math.cos(2 * rest) / 2, yy + base * 0.6 * math.cos(2 * rest) / 2, xy - base * 0.6 * math.sin(2 * rest) / 2
    return 0.5 * np.arctan2(2 * xy, xx - yy) + math.pi / 2
