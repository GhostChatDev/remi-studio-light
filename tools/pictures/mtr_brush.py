"""What mtr_make.py paints with: noise that closes up, a picture in layers, hewn lumps, strokes of a dry brush, cracks that run as cracks run.
All places and lengths are in units: one picture of a blade is 512 units long, however many pixels it gets."""
import math

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

TAU = 2 * math.pi
LIGHT = np.array([-0.42, -0.72, 0.55])                 # where the light comes from: left, above, before (y runs down)
LIGHT = LIGHT / np.linalg.norm(LIGHT)


def rgb(c):
    """#rrggbb as three numbers from 0 to 1."""
    return np.frombuffer(bytes.fromhex(c.lstrip("#")), np.uint8) / 255.0


def smooth(a, b, x):
    d = np.where(np.abs(np.subtract(b, a)) < 1e-9, 1e-9, np.subtract(b, a))
    t = np.clip((x - a) / d, 0, 1)
    return t * t * (3 - 2 * t)


def mix(a, b, t):
    return a * (1 - t) + b * t


def ramp(tones, t):
    """A colour for each t from 0 (the darkest tone) to 1 (the lightest)."""
    at = np.linspace(0, 1, len(tones))
    return np.stack([np.interp(t, at, [c[i] for c in tones]) for i in range(3)], -1)


def _hash(ix, iy, seed):
    n = (ix.astype(np.int64) * 374761393 + iy.astype(np.int64) * 668265263 + seed * 974711) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def noise(x, y, seed=0, round_x=0, round_y=0):
    """Soft noise from -1 to 1, one wave in a unit. round_x, round_y: after so many units it comes back to where it began."""
    ix, iy = np.floor(x), np.floor(y)
    fx, fy = x - ix, y - iy
    out = 0.0
    wx, wy = fx ** 3 * (fx * (fx * 6 - 15) + 10), fy ** 3 * (fy * (fy * 6 - 15) + 10)
    for dx in (0, 1):
        for dy in (0, 1):
            jx, jy = ix + dx, iy + dy
            if round_x:
                jx = np.mod(jx, round_x)
            if round_y:
                jy = np.mod(jy, round_y)
            a = _hash(jx, jy, seed) * TAU
            g = np.cos(a) * (fx - dx) + np.sin(a) * (fy - dy)
            out = out + g * (wx if dx else 1 - wx) * (wy if dy else 1 - wy)
    return np.clip(out * 1.5, -1, 1)


def cloud(x, y, seed=0, layers=4, round_x=0, round_y=0):
    out, much, all_ = 0.0, 1.0, 0.0
    for k in range(layers):
        f = 2 ** k
        out = out + noise(x * f, y * f, seed + k * 17, round_x * f, round_y * f) * much
        all_ += much
        much *= 0.5
    return out / all_


def threads(x, y, seed=0, layers=3, round_x=0, round_y=0):
    """Thin bright lines where the noise goes through nothing: veins, currents, the net of light in water. 0 to 1."""
    out, much, all_ = 0.0, 1.0, 0.0
    for k in range(layers):
        f = 2 ** k
        out = out + (1 - np.abs(noise(x * f, y * f, seed + k * 31, round_x * f, round_y * f))) ** 3 * much
        all_ += much
        much *= 0.5
    return out / all_


class Pic:
    """A picture painted in layers; w and h in units, `px` pixels for each unit, drawn `more` times larger and made smaller at the end."""

    def __init__(self, w, h, px=1.0, more=2):
        self.w, self.h, self.px, self.more = w, h, px, more
        self.k = px * more
        self.n = (int(round(h * px)) * more, int(round(w * px)) * more)
        y, x = np.mgrid[0:self.n[0], 0:self.n[1]].astype(float)
        self.x, self.y = (x + 0.5) / self.k, (y + 0.5) / self.k
        self.at = (0, 0)
        self.col = np.zeros(self.n + (3,))
        self.a = np.zeros(self.n)

    def part(self, x0, y0, x1, y1):
        """A window into the same picture: what is painted in it is painted here. Small things are quicker so."""
        p = object.__new__(Pic)
        a, b = int(max(y0 * self.k, 0)), int(max(x0 * self.k, 0))
        box = np.s_[a:max(int(min(y1 * self.k, self.n[0])), a + 2), b:max(int(min(x1 * self.k, self.n[1])), b + 2)]
        p.w, p.h, p.px, p.more, p.k = self.w, self.h, self.px, self.more, self.k
        p.x, p.y, p.col, p.a = self.x[box], self.y[box], self.col[box], self.a[box]
        p.n = p.a.shape
        p.at = (self.at[0] + a, self.at[1] + b)
        return p

    def round(self, points, room):
        q = np.array(points)
        return self.part(q[:, 0].min() - room, q[:, 1].min() - room, q[:, 0].max() + room, q[:, 1].max() + room)

    def lay(self, where, colour, alpha=1.0):
        """Paint over what is there: where it covers, 0 to 1; one colour or one for each pixel."""
        covers = np.minimum(np.maximum(where * alpha, 0), 1)
        keeps = 1 - covers
        self.col[...] = self.col * keeps[..., None] + np.asarray(colour) * covers[..., None]
        self.a[...] = self.a * keeps + covers

    def shine(self, where, colour):
        """Light on what is there already: nothing gets darker, nothing gets more solid."""
        seen = np.clip(where, 0, 1)[..., None]
        self.col[...] = self.col + (self.a[..., None] * np.asarray(colour) - self.col).clip(0) * seen

    def dim(self, where):
        self.col *= (1 - np.clip(where, 0, 1))[..., None]

    def mask(self, *shapes, soft=0.0):
        """Where the shapes are (lists of corners), 0 or 1, or with a soft rim of so many units."""
        paper = Image.new("L", self.n[::-1], 0)
        pen = ImageDraw.Draw(paper)
        down, right = self.at
        for corners in (s for s in shapes if len(s) > 2):
            pen.polygon([(float(x) * self.k - right, float(y) * self.k - down) for x, y in corners], fill=255)
        full = np.asarray(paper) / 255.0
        return full if soft <= 0 else ndimage.gaussian_filter(full, soft * self.k)

    def blur(self, m, units):
        return ndimage.gaussian_filter(m, units * self.k)

    def deep(self, m):
        """How far inside, in units."""
        return ndimage.distance_transform_edt(m > 0.5) / self.k

    def slope(self, z, units=0.6):
        """Which way a relief looks at each pixel: right, down, to us."""
        down, right = np.gradient(self.blur(z, units) * self.k)
        up = 1 / np.sqrt(1 + right ** 2 + down ** 2)
        return -right * up, -down * up, up

    def done(self, edge=1.5):
        """The finished picture, made smaller: red, green, blue, cover. Its rim is clear for `edge` units, so that no picture bleeds into the next, and always the last pixel round it."""
        cover, colour = self.a, self.col
        if edge > 0:
            rim = np.minimum.reduce([self.x, self.w - self.x, self.y, self.h - self.y])
            fades = np.clip((rim - edge) / 1.5, 0, 1)
            cover, colour = cover * fades, colour * fades[..., None]
        m = self.more
        high, wide = self.n[0] // m, self.n[1] // m
        smaller = [np.stack([ch[i::m, j::m] for i in range(m) for j in range(m)]).mean(0) for ch in (*np.moveaxis(colour, -1, 0), cover)]
        solid = np.maximum(smaller[3], 1e-4)
        out = np.stack([c / solid for c in smaller[:3]] + [smaller[3]], -1).clip(0, 1)
        if edge > 0 and min(high, wide) > 8:
            out[[0, -1], :, 3] = 0
            out[:, [0, -1], 3] = 0
        return out


def image(a):
    return Image.fromarray(np.uint8(np.rint(255 * np.clip(a, 0, 1))), "RGBA")


def hewn(x, y, base, tip, half, rng, sides=5, chips=5, blunt=0.0, steps=2):
    """A pointed lump cut by flat planes, as a crystal or a flint is: height above the paper, the number of the face, its normal, how far along (0 its foot, 1 its point), and across (-1 to 1).
    half: half its breadth. blunt: 0 a point, 1 a broad end. chips: long flat pieces that broke off; steps: ledges, from where on it is slimmer."""
    foot = np.asarray(base, float)
    axis = np.asarray(tip, float) - foot
    long = np.linalg.norm(axis)
    d = axis / long                                             # along it, and across it
    o = np.array([-d[1], d[0]])
    rx, ry = x - foot[0], y - foot[1]
    s, across = (rx * d[0] + ry * d[1]) / half, (rx * o[0] + ry * o[1]) / half
    end = long / half
    v = across.copy()
    ledge = np.zeros(x.shape, int)
    for i in range(steps):
        at = end * (0.20 + 0.56 * (i + rng.uniform(0.1, 0.9)) / max(steps, 1))
        side = 1 if rng.random() < 0.5 else -1
        past = s + across * side * rng.uniform(0.5, 1.3) > at                   # the ledge runs slantwise
        v = np.where(past, v * rng.uniform(1.05, 1.13) + 0.02 * side, v)
        ledge += past
    planes = []                                                 # [normal along, across, up; how far from the foot of the axis]
    turn = rng.uniform(-0.16, 0.16)
    for i in range(sides):                                      # the long faces, slimmer towards the point
        wobble = rng.uniform(-0.10, 0.10)
        a = np.clip((i + 0.5) / sides * math.pi + turn + wobble, 0.05, math.pi - 0.05)
        planes.append((rng.uniform(0.66, 0.96) * (1 - blunt) / end, math.cos(a), math.sin(a) * 0.92, 1.0))
    for a in (0.03, math.pi - 0.03):                            # two that close it
        planes.append((0.80 * (1 - blunt) / end, math.cos(a), math.sin(a), 1.0))
    for i in range(3):                                          # the point: three faces that meet beside the middle
        a = math.pi * (i + 0.5) / 3 + rng.uniform(-0.3, 0.3)
        lean = rng.uniform(0.28, 0.5) if blunt < 0.5 else rng.uniform(1.0, 1.8)
        planes.append((lean, math.cos(a), max(math.sin(a), 0.1) * 0.8, lean * end * rng.uniform(0.985, 1.0) + 0.01))
    for i in range(chips):                                      # where long pieces broke off
        a = rng.uniform(0.15, math.pi - 0.15)
        lean = ((1 - blunt) * 0.8 + rng.uniform(-0.75, 0.75)) / end
        where = rng.uniform(0.2, 0.8) * end
        planes.append((lean, math.cos(a), math.sin(a), lean * where + (1.0 - (1 - blunt) * 0.8 * where / end) * rng.uniform(0.80, 0.95)))
    heights = np.stack([(far - s * ns - v * nv) / nz for ns, nv, nz, far in planes])      # the lump is what lies under all planes; the lowest one is its face there
    face = heights.argmin(0)
    high = np.minimum(heights.min(0), 1e9)
    normals = [np.array([*(d * ns + o * nv), nz]) for ns, nv, nz, _ in planes]
    list_ = [n / np.linalg.norm(n) for n in normals]
    high = np.minimum(high, (s + 0.10 * np.sin(across * 5 + turn * 20) + 0.05) / 0.25)      # its foot is broken off
    return high * half, face + ledge * len(planes), np.array(list_)[face], s / end, across


def edges(face, inside):
    """Where one face ends and the next begins: 1 on the pixel below or to the right of the border."""
    above = np.zeros(face.shape, bool)
    left = np.zeros(face.shape, bool)
    above[1:] = np.diff(face, axis=0) != 0
    left[:, 1:] = np.diff(face, axis=1) != 0
    return ((above | left) & inside).astype(float)


def along(points, n=60):
    """Evenly spaced points on a soft line through the given ones."""
    p = np.array(points, float)
    t = np.linspace(0, 1, len(p))
    u = np.linspace(0, 1, n)
    from scipy.interpolate import CubicSpline, interp1d
    line = np.stack([(CubicSpline if len(p) > 3 else interp1d)(t, p[:, i])(u) for i in (0, 1)], -1)
    step = np.r_[0, np.cumsum(np.hypot(*np.diff(line, axis=0).T))]
    even = np.linspace(0, step[-1], n)
    return np.stack([np.interp(even, step, line[:, i]) for i in (0, 1)], -1)


def ribbon(line, wide):
    """The outline of a stroke: its breadth at each point."""
    d = np.gradient(line, axis=0)
    d /= np.maximum(np.hypot(d[:, 0], d[:, 1]), 1e-6)[:, None]
    o = np.stack([-d[:, 1], d[:, 0]], -1) * (np.asarray(wide) / 2)[:, None]
    return np.concatenate([line + o, (line - o)[::-1]])


def stroke(pic, line, wide):
    """Where each pixel lies on a stroke: u along it, v from -1 to 1 across it, and whether it is on it at all. Slow for long lines: give it few points."""
    line = np.asarray(line, float)
    wide = np.asarray(wide, float)
    lo = (np.floor((line.min(0) - wide.max()) * pic.k).astype(int) - pic.at[::-1]).clip(0)
    hi = np.ceil((line.max(0) + wide.max()) * pic.k).astype(int) - pic.at[::-1]
    hi = np.minimum(hi, [pic.n[1], pic.n[0]])
    u = np.zeros(pic.n)
    v = np.full(pic.n, 9.0)
    if (hi <= lo).any():
        return u, v
    box = np.s_[lo[1]:hi[1], lo[0]:hi[0]]
    x, y = pic.x[box], pic.y[box]
    from scipy.spatial import cKDTree
    fine = np.linspace(0, 1, max(int(len(line) * 6), 120))
    t = np.linspace(0, 1, len(line))
    at = np.stack([np.interp(fine, t, line[:, i]) for i in (0, 1)], -1)
    w = np.interp(fine, t, wide)
    d = np.gradient(at, axis=0)
    d /= np.maximum(np.hypot(d[:, 0], d[:, 1]), 1e-6)[:, None]
    far, i = cKDTree(at).query(np.stack([x.ravel(), y.ravel()], -1), distance_upper_bound=float(wide.max()))
    ok = np.isfinite(far)
    i = np.where(ok, i, 0)
    off = np.stack([x.ravel(), y.ravel()], -1) - at[i]
    side = (off[:, 0] * -d[i, 1] + off[:, 1] * d[i, 0]) / np.maximum(w[i] / 2, 1e-3)
    past = np.abs(off[:, 0] * d[i, 0] + off[:, 1] * d[i, 1]) > 1.5
    u[box] = fine[i].reshape(x.shape)
    v[box] = np.where(ok & ~past, side, 9.0).reshape(x.shape)
    return u, v


def cracked(pic, inside, many, rng, at=(0.5, 0.5), slant=None, wild=1.0, bow=10.0):
    """Cuts a shape as it would crack: the longest piece breaks across first, and each later crack ends at an earlier one. -> for each pixel the number of its piece, -1 outside.
    at: where it was struck (parts of the picture): there the pieces are smaller. slant: radians most cracks run along (glass); bow: units a crack wanders."""
    part = np.where(inside > 0.5, 0, -1)
    X = pic.x + noise(pic.x / 46, pic.y / 46, int(rng.integers(9999))) * bow * wild + noise(pic.x / 15, pic.y / 15, int(rng.integers(9999))) * bow * 0.35 * wild
    Y = pic.y + noise(pic.x / 46, pic.y / 46, int(rng.integers(9999))) * bow * wild + noise(pic.x / 15, pic.y / 15, int(rng.integers(9999))) * bow * 0.35 * wild
    hit = np.array([at[0] * pic.w, at[1] * pic.h])
    for n in range(1, many):
        best, which = -1, 0
        for p in range(n):
            m = part == p
            if not m.any():
                continue
            c = np.array([pic.x[m].mean(), pic.y[m].mean()])
            much = m.sum() * (1.6 if np.linalg.norm(c - hit) < 0.26 * pic.w else 1.0)
            if much > best:
                best, which, mid = much, p, c
        m = part == which
        dx, dy = pic.x[m] - mid[0], pic.y[m] - mid[1]
        a = 0.5 * math.atan2(2 * (dx * dy).mean(), (dx * dx).mean() - (dy * dy).mean()) + math.pi / 2       # across its long way
        a += rng.normal(0, 0.34)
        if slant is not None and rng.random() < 0.72:
            a = slant + rng.normal(0, 0.16)
        r = math.sqrt(m.sum()) / pic.k
        p0 = mid + rng.normal(0, 0.10, 2) * r
        cut = (X - p0[0]) * -math.sin(a) + (Y - p0[1]) * math.cos(a)
        part = np.where(m & (cut > 0), n, part)
    lab = np.full(part.shape, -1)                               # what hangs together is one piece, crumbs go to their neighbour
    n = 0
    for p in range(many):
        got, k = ndimage.label(part == p)
        if k == 0:
            continue
        size = ndimage.sum(np.ones_like(got), got, range(1, k + 1))
        for j in np.argsort(-size):
            if size[j] > 0.004 * (part >= 0).sum():
                lab = np.where(got == j + 1, n, lab)
                n += 1
    miss = (lab < 0) & (part >= 0)
    if miss.any():
        i = ndimage.distance_transform_edt(lab < 0, return_distances=False, return_indices=True)
        lab = np.where(miss, lab[tuple(i)], lab)
    return lab


def cells(x, y, many, seed, round_x, round_y, stretch=(1.0, 1.0)):
    """Strewn points on a sheet that closes up: the number of the nearest for each pixel, how far it is, and how far the edge to the next one is."""
    from scipy.spatial import cKDTree
    rng = np.random.default_rng(seed)
    pts = []
    for _ in range(many * 30):                                  # not too near each other
        p = rng.random(2) * [round_x, round_y]
        if all(math.hypot(*(((p - q + [round_x / 2, round_y / 2]) % [round_x, round_y] - [round_x / 2, round_y / 2]) * stretch)) > 0.62 * math.sqrt(round_x * round_y * stretch[0] * stretch[1] / many) for q in pts):
            pts.append(p)
        if len(pts) == many:
            break
    pts = np.array(pts)
    all_ = np.concatenate([pts + [a * round_x, b * round_y] for a in (-1, 0, 1) for b in (-1, 0, 1)]) * stretch
    far, i = cKDTree(all_).query(np.stack([x.ravel() * stretch[0], y.ravel() * stretch[1]], -1), k=2)
    a, b = all_[i[:, 0]], all_[i[:, 1]]
    q = np.stack([x.ravel() * stretch[0], y.ravel() * stretch[1]], -1)
    edge = ((q - (a + b) / 2) * (a - b)).sum(-1) / np.maximum(np.hypot(*(a - b).T), 1e-6)
    off = (q - a)
    return (i[:, 0] % len(pts)).reshape(x.shape), off.reshape(x.shape + (2,)), edge.reshape(x.shape)
