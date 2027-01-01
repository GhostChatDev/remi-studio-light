"""A sample hero for the tests: Quay, a courier of the salt marsh. Painted by code, no picture from outside.

    import sample_hero
    sheet = sample_hero.make(1024)              the 12 pieces on pink as a picture maker gives them, with the usual small faults
    sheet = sample_hero.make(1024, missing="foot")      ... and one real fault; see FAULTS
    whole = sample_hero.standing(1024)          the same hero in one picture, side view, limbs apart (way B)
    pose = sample_hero.pose(900, "strike")      one pose picture (way C): "stand", "wind", "strike", "crouch"
    python3 tests/sample_hero.py <folder>       writes them all

Each answer: .image (PIL, RGB), .alpha (the true alpha of the whole picture), .rgba (the true colours with it), .pieces {name: {from, to, alpha, box}} in px of the picture.
"""
import io
import math
import os
import sys
import zlib
from types import SimpleNamespace

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import pic_key

ORDER = ["head", "trunk", "upper", "lower", "hand", "thigh", "shin", "foot", "weapon", "tail", "coat", "scarf"]
FAULTS = ["missing", "doubled", "cut_off", "hole", "flipped", "tinted", "rough", "shadow", "gradient", "pinkish", "swapped", "scaled", "touching"]
PINK, GREEN = (255, 0, 255), (0, 255, 0)

# --- the paints: dark, middle, light -------------------------------------------------------------------------------------------------
PAINT = {
    "teal": ["#0f2b36", "#2b6b70", "#86c4aa"], "slate": ["#1c2233", "#404a63", "#8b97a6"], "boot": ["#24140f", "#6b4027", "#c08a55"],
    "ochre": ["#6e3a14", "#d8932c", "#ffe08a"], "hair": ["#6d6670", "#cfc3b4", "#fff8e6"], "skin": ["#7a3f30", "#c98a63", "#ffd6a6"],
    "steel": ["#3b4a58", "#a9b9c1", "#f7ffff"], "bronze": ["#4a2b16", "#a8743a", "#f3cf86"], "ink": ["#0d0a12", "#1c1722", "#3a3344"],
    "plum": ["#301c46", "#7a4b9c", "#c9a2dc"], "coal": ["#07070b", "#17171f", "#3c3d49"], "chalk": ["#a9a39c", "#ece6da", "#ffffff"]}


def rgb(text):
    return np.array([int(text[i:i + 2], 16) for i in (1, 3, 5)], np.float32)


# --- shapes, in thousandths of the hero's height ---------------------------------------------------------------------------------------
def smooth(points, n=10):
    """A closed soft line through the points."""
    p = np.array(points, float)
    a, b, c, d = np.roll(p, 1, 0), p, np.roll(p, -1, 0), np.roll(p, -2, 0)
    out = [0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for t in np.arange(n) / n]
    return np.stack(out, 1).reshape(-1, 2)


def limb(x, top, bottom, widths):
    """A limb that hangs from (x, top) to (x, bottom) with round ends. widths: [[place 0..1, back, front], ...]"""
    first, last = widths[0], widths[-1]
    cap = lambda y, w, turn: [(x + math.cos(a + turn) * (w[2] if math.cos(a + turn) > 0 else w[1]), y + math.sin(a + turn) * (w[1] + w[2]) / 2)
                              for a in np.linspace(0, math.pi, 9)]
    front = [(x + f, top + (bottom - top) * t) for t, _, f in widths[1:-1]]
    back = [(x - b, top + (bottom - top) * t) for t, b, _ in reversed(widths[1:-1])]
    return smooth(cap(top, first, math.pi) + front + cap(bottom, last, 0) + back, 6)


class Piece:
    """A small canvas: layers of paint on one see-through sheet."""

    def __init__(self, w, h, k):
        self.k, self.size = k, (int(round(w * k)), int(round(h * k)))
        self.rgb = np.zeros(self.size[::-1] + (3,), np.float32)
        self.a = np.zeros(self.size[::-1], np.float32)

    def mask(self, points):
        big = Image.new("L", (self.size[0] * 3, self.size[1] * 3))
        ImageDraw.Draw(big).polygon([(x * self.k * 3, y * self.k * 3) for x, y in points], fill=255)
        return np.asarray(big.resize(self.size, Image.BOX), np.float32) / 255

    def blur(self, a, r):
        return pic_key.blur(a, max(r * self.k, 0.6))

    def paint(self, points, colour, puff=16, inside=True, light=0.0, brush=1.0, edge=0.5):
        """One shape: soft light from the upper left, strokes of a brush, a darker edge. inside: it does not leave what is there already."""
        m = self.mask(points)
        shade = np.zeros_like(m)
        for r in (puff, puff * 0.45):
            h = self.blur(m, r)
            gy, gx = np.gradient(h)
            shade += (gx * 0.55 + gy * 0.85) * r * self.k * 1.6
        shade = 0.5 + shade * 0.62 + light
        shade += (self.strokes(points) - 0.5) * 0.30 * brush
        shade -= edge * (1 - np.clip(self.blur(m, 3.0) * 2 - 1, 0, 1)) * 0.75
        s = np.clip(shade, 0, 1)[..., None]
        dark, mid, high = (rgb(c) for c in PAINT[colour])
        col = np.where(s < 0.5, dark + (mid - dark) * s * 2, mid + (high - mid) * (s * 2 - 1))
        self.lay(col, m * (self.a if inside else 1), inside)

    def strokes(self, points):
        """Brush noise: many short slanted strokes, other ones for each shape."""
        rng = np.random.default_rng(zlib.crc32(np.round(np.array(points[:4]), 1).tobytes()))
        im = Image.new("L", self.size, 128)
        d = ImageDraw.Draw(im)
        for _ in range(int(self.size[0] * self.size[1] / (90 * self.k * self.k + 30))):
            x, y = rng.uniform(0, self.size[0]), rng.uniform(0, self.size[1])
            a, n = rng.normal(1.15, 0.35), rng.uniform(8, 30) * self.k
            d.line([x, y, x + math.cos(a) * n, y + math.sin(a) * n], fill=int(rng.uniform(40, 215)), width=max(1, int(rng.uniform(2, 6) * self.k)))
        return np.asarray(im.filter(ImageFilter.GaussianBlur(max(1.1 * self.k, 0.4))), np.float32) / 255

    def lay(self, col, m, inside):
        out = m + self.a * (1 - m) if not inside else self.a
        with np.errstate(divide="ignore", invalid="ignore"):
            keep = np.where(out > 0, (self.a * (1 - m) if not inside else out - m) / np.maximum(out, 1e-6), 0)[..., None]
        self.rgb = col * (1 - keep) + self.rgb * keep
        self.a = out

    def rgba(self):
        return np.dstack([np.clip(self.rgb, 0, 255), self.a * 255])


# --- the hero --------------------------------------------------------------------------------------------------------------------------
def pieces(k, cloth="teal", strands=False, thin=False):
    """{name: (RGBA float, from, to)}; k = px for a thousandth of the height."""
    out = {}

    def done(name, p, a, b=None):
        out[name] = (p.rgba(), np.array(a, float) * k, None if b is None else np.array(b, float) * k)

    p = Piece(240, 260, k)                                  # head: a neck, a sharp chin, short swept hair, a brow band
    p.paint([(92, 170), (132, 176), (134, 246), (118, 254), (100, 254), (86, 244)], "skin", 12, False, -0.12)
    p.paint(smooth([(70, 70), (130, 44), (182, 74), (188, 112), (199, 138), (187, 146), (186, 166), (166, 194), (130, 192), (96, 170), (76, 120)]), "skin", 26, False, 0.05)
    p.paint(smooth([(146, 108), (170, 104), (184, 109), (170, 113)]), "ink", 4, True, -0.1, 0.2, 0)     # brow
    p.paint(smooth([(160, 122), (170, 117), (180, 123), (177, 133), (164, 133)]), "chalk", 4, True, 0.2, 0.1, 0)
    p.paint(smooth([(171, 119), (179, 120), (179, 133), (172, 133)]), "ink", 3, True, 0, 0, 0)
    p.paint([(166, 171), (187, 166), (184, 172), (170, 175)], "boot", 3, True, -0.2, 0, 0)               # mouth
    p.paint(smooth([(104, 124), (116, 118), (122, 132), (114, 148), (104, 142)]), "skin", 6, True, 0.0)  # ear
    locks = [(60, 176), (74, 168), (92, 150), (104, 112), (128, 100), (150, 88), (190, 96), (208, 84), (196, 62), (214, 48), (176, 38), (160, 16), (134, 30),
             (100, 12), (92, 32), (54, 32), (58, 54), (24, 70), (40, 88), (18, 118), (40, 122), (28, 154), (48, 150)]
    p.paint(smooth(locks, 5), "hair", 20, False, 0.06)
    for a, b in (((60, 52), (150, 34)), ((44, 84), (128, 58)), ((40, 116), (104, 84)), ((52, 146), (92, 116))):
        p.paint([(a[0], a[1]), ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - 9), b, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - 1)], "hair", 3, True, -0.3, 0.2, 0)
    p.paint([(62, 98), (190, 84), (193, 98), (66, 116)], "ochre", 8, True, -0.05)
    done("head", p, (110, 232))

    p = Piece(270, 390, k)                                  # trunk: a quilted coat with a belt, chest to the right
    p.paint(smooth([(108, 22), (150, 18), (178, 44), (206, 96), (204, 150), (178, 214), (182, 262), (190, 318), (164, 360), (116, 366), (76, 340), (70, 284), (84, 214), (66, 150), (62, 88), (80, 42)]), cloth, 38, False)
    p.paint(smooth([(118, 14), (150, 14), (158, 40), (134, 52), (112, 40)]), "slate", 8, False, -0.1)
    for y in (96, 134, 172):
        p.paint([(66, y + 8), (134, y + 20), (206, y - 2), (206, y + 3), (134, y + 26), (66, y + 13)], cloth, 3, True, -0.28, 0.1, 0)
    p.paint([(150, 40), (166, 40), (172, 236), (160, 236)], "bronze", 5, True, 0.0)                          # the row of clasps
    p.paint([(72, 232), (186, 222), (188, 256), (70, 268)], "boot", 10, True)
    p.paint([(146, 222), (176, 220), (178, 260), (148, 264)], "bronze", 6, True, 0.1)
    done("trunk", p, (128, 318), (132, 36))

    p = Piece(150, 280, k)
    p.paint(limb(72, 52, 202, [[0, 46, 44], [0.3, 44, 42], [0.7, 34, 36], [1, 33, 33]]), cloth, 26, False)
    p.paint(smooth([(24, 44), (72, 0), (120, 44), (118, 96), (74, 112), (28, 96)]), "slate", 18, True, 0.05)         # shoulder cap
    p.paint(limb(72, 88, 96, [[0, 50, 50], [0.5, 50, 50], [1, 50, 50]])[:0].tolist() or [(26, 92), (118, 92), (118, 100), (26, 100)], "bronze", 4, True)
    done("upper", p, (72, 52), (72, 202))

    p = Piece(150, 240, k)
    p.paint(limb(74, 42, 184, [[0, 34, 34], [0.25, 40, 36], [0.7, 32, 30], [1, 26, 26]]), "boot", 22, False)
    p.paint(limb(76, 72, 164, [[0, 40, 36], [0.5, 36, 34], [1, 30, 28]]), "bronze", 20, True, 0.02)
    for y in (84, 118, 150):
        p.paint([(30, y), (120, y - 6), (120, y + 2), (30, y + 8)], "boot", 3, True, -0.1, 0.2, 0)
    done("lower", p, (74, 42), (74, 184))

    p = Piece(120, 140, k)                                  # a closed hand, thumb in front
    p.paint(smooth([(36, 14), (60, 6), (82, 16), (90, 50), (96, 82), (84, 116), (54, 122), (30, 104), (26, 66), (30, 36)]), "skin", 18, False)
    p.paint(smooth([(70, 44), (92, 56), (94, 82), (76, 92), (66, 70)]), "skin", 8, True, 0.12)
    for y in (78, 92, 105):
        p.paint([(34, y), (70, y + 5), (70, y + 8), (34, y + 4)], "skin", 2, True, -0.4, 0, 0)
    done("hand", p, (59, 32))

    p = Piece(190, 420, k)
    p.paint(limb(94, 70, 312, [[0, 62, 60], [0.2, 64, 62], [0.6, 50, 56], [1, 44, 44]]), "slate", 34, False)
    p.paint([(34, 150), (156, 138), (156, 156), (34, 168)], "boot", 7, True)
    done("thigh", p, (94, 70), (94, 312))

    p = Piece(170, 380, k)
    p.paint(limb(86, 54, 292, [[0, 44, 44], [0.28, 56, 42], [0.7, 42, 34], [1, 34, 34]]), "boot", 30, False)
    p.paint(smooth([(44, 30), (86, 8), (130, 34), (128, 84), (90, 108), (48, 78)]), "bronze", 18, True, 0.05)
    for y in (150, 206, 262):
        p.paint([(24, y + 6), (140, y - 4), (140, y + 6), (24, y + 16)], "ochre", 4, True, -0.18)
    done("shin", p, (86, 54), (86, 292))

    p = Piece(230, 130, k)
    p.paint(smooth([(40, 22), (70, 8), (102, 20), (116, 52), (164, 66), (206, 86), (212, 108), (160, 113), (90, 113), (40, 112), (28, 96), (34, 56)]), "boot", 20, False)
    p.paint([(24, 101), (216, 100), (214, 118), (28, 118)], "ink", 4, True, 0.05)
    done("foot", p, (70, 44))

    w = 0.4 if thin else 1.0
    p = Piece(150, 640, k)                                  # the marsh blade: a broad leaf, tip up
    x = lambda v: 75 + (v - 75) * w
    p.paint([(67, 500), (83, 500), (83, 606), (67, 606)], "boot", 6, False)
    p.paint(smooth([(64, 604), (86, 604), (90, 622), (75, 632), (60, 622)]), "bronze", 6, False)
    p.paint([(x(56), 500), (x(48), 300), (x(44), 160), (x(58), 70), (75, 8), (x(94), 70), (x(104), 160), (x(98), 300), (x(92), 500)], "steel", 16, False)
    p.paint([(75, 12), (x(92), 74), (x(102), 160), (x(96), 300), (x(90), 498), (75, 498)], "steel", 8, True, -0.22)
    p.paint(smooth([(26, 494), (74, 486), (124, 494), (118, 512), (76, 516), (32, 512)]), "bronze", 8, False)
    done("weapon", p, (75, 560), (75, 8))

    p = Piece(130, 400, k)                                  # a long tail of hair that hangs down
    p.paint(smooth([(46, 10), (76, 8), (92, 60), (106, 140), (100, 220), (84, 300), (60, 388), (56, 310), (34, 240), (24, 150), (34, 60)]), "hair", 24, False)
    for x0 in (48, 62, 78):
        p.paint([(x0, 30), (x0 + 6, 30), (x0 + 4, 180), (62, 340), (x0 - 6, 190)], "hair", 4, True, -0.26, 0.3, 0)
    p.paint([(38, 34), (90, 30), (92, 52), (36, 56)], "ochre", 6, True)
    if strands:
        for i in range(9):
            x0, x1 = 34 + i * 7, 14 + i * 13
            p.paint([(x0, 200), (x0 + 5, 200), (x1 + 2, 392 - abs(i - 4) * 9), (x1, 392 - abs(i - 4) * 9)], "hair", 3, False, 0.0, 0.3, 0.2)
    done("tail", p, (60, 26), (60, 372))

    p = Piece(260, 400, k)                                  # the skirt of the coat
    p.paint(smooth([(70, 14), (128, 8), (188, 16), (208, 120), (232, 250), (240, 366), (196, 352), (170, 384), (128, 360), (90, 388), (58, 356), (14, 370), (26, 250), (50, 120)], 8), cloth, 26, False)
    for x0, x1 in ((90, 52), (118, 98), (146, 158), (168, 206)):
        p.paint([(x0, 40), (x0 + 6, 40), (x1 + 12, 350), (x1, 350)], cloth, 6, True, -0.30, 0.3, 0)
    p.paint([(10, 350), (242, 338), (242, 350), (10, 364)], "ochre", 4, True, -0.05)
    done("coat", p, (128, 30), (128, 366))

    p = Piece(120, 460, k)
    p.paint(smooth([(34, 14), (72, 8), (88, 80), (78, 170), (94, 270), (86, 360), (100, 440), (66, 430), (40, 446), (30, 350), (42, 260), (26, 170), (28, 80)], 8), "ochre", 18, False)
    p.paint([(52, 30), (58, 30), (56, 200), (66, 420), (58, 420), (48, 200)], "ochre", 4, True, -0.3, 0.3, 0)
    done("scarf", p, (54, 24), (66, 430))
    return out


# --- the picture as a picture maker gives it -------------------------------------------------------------------------------------------
def turned(rgba, points, degrees, scale=1.0):
    """The piece turned (+ = against the clock) and scaled; the points go with it."""
    pre = rgba.copy()
    pre[..., :3] *= pre[..., 3:] / 255
    h, w = rgba.shape[:2]
    a = math.radians(degrees)
    c, s = math.cos(a), math.sin(a)
    side = int(math.ceil(math.hypot(w, h) * scale)) + 4
    m = lambda p: np.array([(p[0] - w / 2) * c + (p[1] - h / 2) * s, -(p[0] - w / 2) * s + (p[1] - h / 2) * c]) * scale + side / 2
    back = (c / scale, -s / scale, w / 2 - (c - s) * side / 2 / scale, s / scale, c / scale, h / 2 - (s + c) * side / 2 / scale)
    ch = [np.asarray(Image.fromarray(pre[..., i]).transform((side, side), Image.AFFINE, back, Image.BICUBIC)) for i in range(4)]
    out = np.clip(np.dstack(ch), 0, 255)
    out[..., :3] = np.where(out[..., 3:] > 0, out[..., :3] / np.maximum(out[..., 3:], 1) * 255, 0)
    return np.clip(out, 0, 255), [None if p is None else m(p) for p in points]


class Paper:
    """The flat ground with its true alpha."""

    def __init__(self, w, h):
        self.rgb, self.alpha, self.pieces = np.zeros((h, w, 3), np.float32), np.zeros((h, w), np.float32), {}

    def put(self, name, rgba, points, x, y):
        x, y = int(round(x)), int(round(y))
        h, w = self.alpha.shape
        x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + rgba.shape[1], w), min(y + rgba.shape[0], h)
        cut = rgba[y0 - y:y1 - y, x0 - x:x1 - x]
        a = cut[..., 3] / 255
        at = np.s_[y0:y1, x0:x1]
        self.rgb[at] = cut[..., :3] * a[..., None] + self.rgb[at] * (1 - a[..., None])
        self.alpha[at] = a + self.alpha[at] * (1 - a)
        ys, xs = np.nonzero(cut[..., 3] > 127)
        box = (x0 + xs.min(), y0 + ys.min(), x0 + xs.max() + 1, y0 + ys.max() + 1)
        self.pieces.setdefault(name, {"from": points[0] + (x, y), "to": None if points[1] is None else points[1] + (x, y), "box": tuple(int(v) for v in box)})

    def photo(self, key=PINK, uneven=7, halo=1.0, noise=2.0, quality=90, gradient=0, shadow=False):
        """On the key colour, with uneven pink, a soft halo and the noise of a JPEG."""
        h, w = self.alpha.shape
        rng = np.random.default_rng(5)
        wave = np.asarray(Image.fromarray(rng.normal(0, 1, (5, 4, 3)).astype(np.float32).reshape(5, 12)).resize((w * 3, h), Image.BICUBIC)).reshape(h, w, 3)
        ground = np.array(key, np.float32) + wave * uneven
        if gradient:
            ground *= (1 - gradient * np.linspace(0, 1, h)[:, None, None])
        if shadow:
            s = np.asarray(Image.fromarray(np.uint8(self.alpha * 255)).filter(ImageFilter.GaussianBlur(w / 90)), np.float32) / 255
            ground *= 1 - 0.55 * np.roll(s, (w // 45, w // 60), (0, 1))[..., None]
        out = ground * (1 - self.alpha[..., None]) + self.rgb
        im = Image.fromarray(np.uint8(np.clip(out + rng.normal(0, noise, out.shape), 0, 255)))
        soft = im.filter(ImageFilter.GaussianBlur(halo)) if halo else im
        im = Image.blend(im, soft, 0.6)
        data = io.BytesIO()
        im.save(data, "JPEG", quality=quality)
        return SimpleNamespace(image=Image.open(io.BytesIO(data.getvalue())).convert("RGB"), alpha=self.alpha, pieces=self.pieces,
                               rgba=np.dstack([self.rgb / np.maximum(self.alpha, 1e-3)[..., None], self.alpha * 255]))


def make(height=1024, key=PINK, usual=True, cloth="teal", strands=False, thin=False, size=1.0, **fault):
    """The sheet of 12 pieces, 3 wide to 4 high. The usual faults: pieces off their cells, two turned, one of them in another scale."""
    w, h = int(height * 0.75), height
    k = height / 2048 * 1.0 * size
    paper, rng = Paper(w, h), np.random.default_rng(11)
    turns = {"thigh": 14, "lower": -19} if usual else {}
    scales = dict(fault.get("scaled") or ({"upper": 1.45} if usual else {}))
    order = list(ORDER)
    if "swapped" in fault:
        i, j = (order.index(n) for n in fault["swapped"])
        order[i], order[j] = order[j], order[i]
    all_ = pieces(k, cloth, strands, thin)
    for i, name in enumerate(order):
        if name == fault.get("missing"):
            continue
        rgba, a, b = all_[name]
        if name == fault.get("tinted"):
            rgba = rgba.copy()
            rgba[..., :3] = np.clip(rgba[..., :3] * (0.62, 1.12, 1.55) + (0, 40, 70), 0, 255)
        if name == fault.get("pinkish"):
            rgba = rgba.copy()
            rgba[..., :3] = rgba[..., :3] * 0.35 + np.array(key) * 0.65
        if name == fault.get("hole"):
            rgba = rgba.copy()
            hh, ww = rgba.shape[:2]
            yy, xx = np.mgrid[:hh, :ww]
            rgba[..., 3] *= np.hypot(xx - ww * 0.48, yy - hh * 0.5) > 17 * k
        if name == fault.get("rough"):
            rgba = rgba.copy()
            grain = np.asarray(Image.fromarray(np.uint8(np.random.default_rng(3).uniform(0, 255, (rgba.shape[0] // 5 + 1, rgba.shape[1] // 5 + 1)))).resize(rgba.shape[1::-1], Image.NEAREST), np.float32) / 255
            near = np.asarray(Image.fromarray(np.uint8(rgba[..., 3])).filter(ImageFilter.GaussianBlur(9 * k)), np.float32) / 255
            rgba[..., 3] *= (near > 0.4 + grain * 0.55)
        if name in np.atleast_1d(fault.get("flipped", "")):
            rgba = rgba[:, ::-1].copy()
            a, b = [None if p is None else np.array([rgba.shape[1] - p[0], p[1]]) for p in (a, b)]
        if name in turns or name in scales:
            rgba, (a, b) = turned(rgba, (a, b), turns.get(name, 0), scales.get(name, 1.0))
        hh, ww = rgba.shape[:2]
        off = rng.uniform(-0.06, 0.06, 2) * (w / 4, h / 3) if usual else (0, 0)
        x, y = (i % 4 + 0.5) * w / 4 - ww / 2 + off[0], (i // 4 + 0.5) * h / 3 - hh / 2 + off[1]
        if name == fault.get("cut_off"):
            y = h - hh * 0.72 if i >= 8 else y
            x = x if i >= 8 else -ww * 0.3
        if name == fault.get("touching"):
            x += w / 4 - ww * 0.48
        paper.put(name, rgba, (a, b), x, y)
        if name == fault.get("doubled"):
            paper.put(name + "2", rgba, (a, b), x, y + h * 0.10)
    return paper.photo(key, gradient=0.55 if fault.get("gradient") else 0, shadow=bool(fault.get("shadow")))


# --- the whole hero: angles of the bones, 0 = hangs down, + = to the front -------------------------------------------------------------
POSES = {
    "split": {"hip": (0, 0), "lean": 2, "head": 0, "upper_n": -34, "lower_n": -10, "upper_f": 40, "lower_f": 66, "thigh_n": -17, "shin_n": -24, "thigh_f": 25, "shin_f": 6, "blade": 118, "tail": -35, "scarf": -52, "coat": -8},
    "stand": {"hip": (0, 0), "lean": 4, "head": 0, "upper_n": -14, "lower_n": 24, "upper_f": 18, "lower_f": 60, "thigh_n": -8, "shin_n": -16, "thigh_f": 16, "shin_f": 2, "blade": 62, "tail": -14, "scarf": -20, "coat": -4},
    "wind": {"hip": (-40, 60), "lean": -14, "head": -8, "upper_n": -120, "lower_n": -150, "upper_f": 60, "lower_f": 90, "thigh_n": -20, "shin_n": -52, "thigh_f": 52, "shin_f": 4, "blade": 200, "tail": -20, "scarf": -30, "coat": -10},
    "strike": {"hip": (110, 110), "lean": 26, "head": 4, "upper_n": 86, "lower_n": 88, "upper_f": -50, "lower_f": -40, "thigh_n": -50, "shin_n": -64, "thigh_f": 66, "shin_f": -4, "blade": 92, "tail": -66, "scarf": -80, "coat": -30},
    "crouch": {"hip": (0, 210), "lean": 34, "head": 8, "upper_n": -40, "lower_n": 20, "upper_f": 50, "lower_f": 80, "thigh_n": 40, "shin_n": -66, "thigh_f": 78, "shin_f": -20, "blade": 58, "tail": -30, "scarf": -40, "coat": -20}}


def _figure(height, pose, tall, key, cloth="teal", weapon=True, **photo):
    k, h, w = tall / 1000, height, height
    all_, paper, p = pieces(k, cloth), Paper(w, h), dict(POSES[pose])
    down = lambda deg, n: np.array([math.sin(math.radians(deg)), math.cos(math.radians(deg))]) * n * k
    joints = {"hip": np.array([w * 0.46 + p["hip"][0] * k, h * 0.93 - 550 * k + p["hip"][1] * k])}
    joints["neck"] = joints["hip"] + down(180 - p["lean"], 282)
    jobs = []

    def lay(piece, name, at, deg, dim=1.0):
        rgba, a, b = all_[piece]
        rgba = rgba.copy()
        rgba[..., :3] *= dim
        rgba, (a, b) = turned(rgba, (a, b), deg)
        jobs.append((name, rgba, (a, b), at - a))
        return None if b is None else at - a + b

    for side, dim in (("_f", 0.66), ("_n", 1.0)):
        dx = 12 if side == "_f" else -8
        s = joints["shoulder" + side] = joints["hip"] + (joints["neck"] - joints["hip"]) * 0.86 + (dx * k, 0)
        i = joints["hip" + side] = joints["hip"] + (dx * k, 0)
        for one, two, root in (("upper", "lower", s), ("thigh", "shin", i)):
            joint = "elbow" if one == "upper" else "knee"
            end = "wrist" if one == "upper" else "ankle"
            joints[joint + side] = root + down(p[one + side], 150 if one == "upper" else 242)
            joints[end + side] = joints[joint + side] + down(p[two + side], 142 if one == "upper" else 238)
    if weapon:
        joints["tip"] = lay("weapon", "weapon", joints["wrist_n"] + down(p["lower_n"], 52), p["blade"] - 180)
        joints["grip"] = joints["wrist_n"] + down(p["lower_n"], 52)
    held = jobs[:]
    jobs.clear()
    lay("tail", "tail", joints["neck"] + (-62 * k, -120 * k), p["tail"])
    lay("scarf", "scarf", joints["neck"] + (-20 * k, -4 * k), p["scarf"])
    for side, dim in (("_f", 0.66), ("_n", 1.0)):
        if side == "_n":
            lay("head", "head", joints["neck"] + (0, 4 * k), -p["head"])
            lay("trunk", "trunk", joints["hip"], -p["lean"])
        leg, arm = [], []
        for group, names in ((leg, (("foot", "ankle", None), ("shin", "knee", "shin"), ("thigh", "hip", "thigh"))), (arm, (("hand", "wrist", "lower"), ("lower", "elbow", "lower"), ("upper", "shoulder", "upper")))):
            before = len(jobs)
            for piece, joint, turn in names:
                lay(piece, piece + side, joints[joint + side], p[turn + side] if turn else 0, dim)
            group += jobs[before:]
            del jobs[before:]
        if side == "_f":
            jobs += arm + leg
        else:
            trunk = jobs.pop()
            jobs += leg + [trunk]
            lay("coat", "coat", joints["hip"] + (0, -40 * k), p["coat"]) if pose != "split" else None
            jobs += held + arm
    for name, rgba, points, at in jobs:
        paper.put(name, rgba, points, *at)
    out = paper.photo(key, **photo)
    out.joints = {n: [round(float(v), 1) for v in q] for n, q in joints.items()}
    crown = out.pieces["head"]["box"]
    out.joints["crown"] = [round((crown[0] + crown[2]) / 2, 1), float(crown[1])]
    return out


def standing(height=1024, key=PINK, **photo):
    return _figure(height, "split", height * 0.80, key, **photo)


def pose(height=900, which="stand", scale=1.0, key=PINK, **photo):
    return _figure(height, which, height * 0.50 * scale, key, **photo)


def main(folder):
    make(2048).image.save(folder + "/sheet_raw.jpg", quality=95)
    whole = standing(1536)
    whole.image.save(folder + "/standing.png")
    for name in ("stand", "wind", "strike", "crouch"):
        pose(900, name).image.save(folder + "/pose_%s.png" % name)


if __name__ == "__main__":
    main(sys.argv[1])
