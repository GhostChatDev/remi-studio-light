"""Made pictures for the tests: a whole order painted in a second or two, with one light. Plain, but with real forms: round crowns, land, strips. Not for looking at.

    made(name, light, size, seed) -> PIL picture on the ground colour        write(folder, names, light, size)
"""
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import brush as b  # noqa: E402

KEY = np.array([255, 0, 255], np.float32)
GREEN, STONE, EARTH = ["1f3a40", "4a6b4c", "a8a354", "f4e2a0"], ["2f3554", "7a7288", "f0d0a4"], ["241f33", "4a3a45", "8d6a55"]


def _ball(rgb, a, x, y, rx, ry, ramp, side, rough):
    """A round form lit from one side."""
    h, w = a.shape
    x0, x1, y0, y1 = max(0, int(x - rx * 1.2)), min(w, int(x + rx * 1.2)), max(0, int(y - ry * 1.2)), min(h, int(y + ry * 1.2))
    if x1 <= x0 or y1 <= y0:
        return
    gy, gx = np.mgrid[y0:y1, x0:x1]
    u, v, n = (gx - x) / rx, (gy - y) / ry, rough[y0:y1, x0:x1]
    r = u * u + v * v + (n - 0.5) * 0.7
    m = (r < 0.85).astype(np.float32)[..., None]
    light = 0.5 + (-0.5 if side == "left" else 0.5) * u - 0.35 * v + (n - 0.5) * 0.3
    rgb[y0:y1, x0:x1] += (b.ramp(ramp, light) - rgb[y0:y1, x0:x1]) * m
    a[y0:y1, x0:x1] = np.maximum(a[y0:y1, x0:x1], m[..., 0])


def _land(rgb, a, crest, ramp, fine):
    h, w = a.shape
    y = np.arange(h)[:, None] - crest[None]
    m = (y >= 0)[..., None]
    rgb[:] = np.where(m, b.ramp(ramp[::-1], np.clip(y / (h * 0.3), 0, 1) * 0.8 + (fine - 0.5) * 0.35), rgb)
    a[:] = np.maximum(a, m[..., 0])


def made(name, light="left", size=(960, 540), seed=1):
    base = name.split("_")[0]
    w, h = size
    rng = np.random.default_rng([seed, sum(map(ord, name))])
    fine, x = b.noise((h, w), max(12, h // 14), rng, 3), np.arange(w) / w
    rgb, a = np.zeros((h, w, 3), np.float32), np.zeros((h, w), np.float32)
    wave = lambda much: (b.line_noise(w, w // 5, rng, 3) - 0.5) * much * h
    if base == "sky":
        y = np.arange(h)[:, None] / h + (fine - 0.5) * 0.03
        glow = np.exp(-(((x if light == "left" else 1 - x)[None] - 0.1) / 0.35) ** 2)
        rgb = b.ramp(["3d5488", "8f86a8", "f0bf96", "f6cda0"], np.clip(y * 1.35, 0, 1) + 0.28 * glow * b.smooth(y, 0.1, 0.5)) + 0.10 * glow[..., None]
        a[:] = 1
        for cx, cy, r in ((0.62, 0.30, 0.11), (0.68, 0.34, 0.09), (0.56, 0.35, 0.08)):
            _ball(rgb, a, cx * w, cy * h, r * w, r * h * 0.9, ["b98fa0", "f6d2ae", "fff2d2"], light, fine)
    elif base in ("far", "middle", "trees"):
        top = {"far": 0.52, "middle": 0.64, "trees": 0.80}[base]
        crest = top * h + wave(0.05)
        if base == "far":
            crest -= 0.24 * h * b.smooth(0.10 - np.abs(x - 0.6), 0, 0.05)
        for i, u in enumerate({"far": (), "middle": (0.2, 0.3, 0.72), "trees": (0.3, 0.66)}[base]):
            r = (0.05 if base == "middle" else 0.11) * w * (1.2 if i % 2 else 0.9)
            cy = crest[int(u * w)] - r * (0.5 if base == "middle" else 1.5)
            if base == "trees":
                x0 = int(u * w)
                rgb[int(cy):int(crest[x0]) + 4, x0 - 8:x0 + 8], a[int(cy):int(crest[x0]) + 4, x0 - 8:x0 + 8] = b.hexa("5d4a50"), 1
            _ball(rgb, a, u * w, cy, r, r * 0.85, GREEN, light, fine)
        _land(rgb, a, crest, {"far": ["c9a0a0", "d6b09c", "e6c09c"], "middle": ["8c8a80", "9aa070", "c8bb80"], "trees": ["22383c", "3c5a48", "8a9450"]}[base], fine)
        if base == "far":
            rgb = np.where(a[..., None] > 0, b.mix(rgb, b.hexa("f3c69e"), 0.45), rgb)
    elif base == "ground":
        for i, ramp in enumerate((GREEN, EARTH, EARTH, STONE)):
            y0 = h * (0.08 + i * 0.235)
            crest = y0 + wave(0.012) - (rng.random(w) ** 4 * h * 0.02 if i == 0 else 0)
            y = np.arange(h)[:, None] - crest[None]
            m = (y >= 0) & (np.arange(h)[:, None] < y0 + h * 0.15)
            deep = np.clip(y / (h * 0.15), 0, 1)
            shade = 0.9 - 0.8 * deep if i != 2 else 0.35 + 0 * deep
            colour = b.ramp(ramp, shade + (fine - 0.5) * (0.5 if i != 2 else 0.25))
            if i == 0:
                colour = b.mix(colour, b.ramp(EARTH, 0.7 - 0.6 * deep + (fine - 0.5) * 0.4), b.smooth(deep, 0.25, 0.4))
            rgb, a = np.where(m[..., None], colour, rgb), np.maximum(a, m)
    elif base == "near":
        for u in (0.12, 0.70):
            for k in range(26):
                t = np.linspace(0, 1, 90)
                px = u * w + (k - 13) * w * 0.006 + t * t * rng.normal(0, 0.05) * w
                py = h - 1 - t * h * rng.uniform(0.12, 0.33)
                for q in range(-3, 4):
                    xs, ys = np.clip(px + q * (1 - t), 0, w - 1).astype(int), py.astype(int)
                    rgb[ys, xs], a[ys, xs] = b.hexa("1f3b40"), 1
    else:                                                                          # eight things: round, with a foot
        for i in range(8):
            cx, foot = (i % 4 + 0.5) * w / 4, (i // 4 + 0.88) * h / 2
            r = h * (0.05 + 0.012 * (i % 4))
            tall = r * (1.0 + 0.45 * (i % 3))
            _ball(rgb, a, cx, foot - tall, r, tall * 1.12, STONE if i % 2 else GREEN, light, fine)
    a = a[..., None]
    return Image.fromarray(np.uint8(np.clip(rgb * 255 * a + KEY * (1 - a) + 0.5, 0, 255)))


def write(folder, names, light="left", size=(960, 540), spoil=None):
    """The pictures of an order into <folder>/raw. spoil: {name: function that makes the picture worse}"""
    raw = os.path.join(folder, "raw")
    os.makedirs(raw, exist_ok=True)
    for n in names:
        im = made(n, light, size)
        (spoil or {}).get(n, lambda p: p)(im).save(os.path.join(raw, n + ".png"))
