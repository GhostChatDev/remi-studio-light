"""Wind and light: what has hardly a body, and the puff in which all of them break. (mtr_make.py) Every picture of four goes on where the last one stopped, as in mtr_flow.py."""
import math

import numpy as np

from mtr_brush import LIGHT, TAU, along, cloud, mix, noise, ramp, rgb, smooth, stroke
from mtr_flow import burning


# --- wind ----------------------------------------------------------------------------------------------------------------------------------
def hairy(pic, line, wide, tones, seed, run=0.0, alpha=1.0, dry=0.4, light=0.0, thin=7.0):
    """One stroke of a dry brush: hairs that run along it, dark at the side away from the light; torn open where it runs dry (at both ends)."""
    p = pic.round(line, float(np.max(wide)) + 3)
    u, v = stroke(p, line, wide)
    on = np.abs(v) < 1
    if not on.any():
        return
    d = np.gradient(np.asarray(line, float), axis=0)
    down = np.interp(u, np.linspace(0, 1, len(line)), d[:, 0] / np.maximum(np.hypot(d[:, 0], d[:, 1]), 1e-6))     # which of its sides looks up
    long = np.hypot(d[:, 0], d[:, 1]).sum()
    hair = 0.6 * noise(u * long / 70 - run * 2, v * thin * 0.5 + 40, seed, 0, 0) + 0.4 * noise(u * long / 34 - run * 3, v * thin + 80, seed + 1)
    ends = smooth(0.0, 0.16, u) * smooth(1.0, 0.72, u)
    much = smooth(-0.20, 0.20, hair + 0.95 - dry - 1.15 * np.abs(v) ** 2.2 - 1.1 * (1 - ends))
    t = 0.56 + 0.30 * hair - 0.34 * v * down + light
    p.lay(much * on, ramp(tones, np.clip(t, 0, 1)), alpha)


def wind_blade(pic, tones, k, seed):
    """Strands of air wound round one line like a rope that is being laid: one sees through between them. At its back two of them peel off and curl away."""
    run = k / 4
    n = 70
    u = np.linspace(0, 1, n)
    x = 14 + 480 * u
    half = 33 * smooth(-0.04, 0.14, u) ** 0.7 * (1 - u) ** 0.62 + 0.6
    back, front = [], []
    for s, own in enumerate((0.0, 0.23, 0.43, 0.72)):
        a = (u ** 0.85 * 1.25 - run + own) * TAU
        y, z = 88 + half * np.sin(a) * 0.92, np.cos(a)
        w = ((17.0 - 3 * (s % 2)) * (1 - u) ** 0.5 + 2.0) * (0.55 + 0.45 * np.abs(z)) * smooth(0.0, 0.05, u + 0.02)
        for sign, to in ((-1, back), (1, front)):                            # the parts that go behind, and those before
            on = z * sign > -0.12
            i = 0
            while i < n:
                if on[i]:
                    j = i
                    while j + 1 < n and on[j + 1]:
                        j += 1
                    if j - i >= 4:
                        to.append((np.stack([x[i:j + 1], y[i:j + 1]], -1), w[i:j + 1] * np.sin(np.linspace(0.25, math.pi - 0.25, j - i + 1)) ** 0.5, s))
                    i = j + 1
                else:
                    i += 1
    for line, w, s in back:
        hairy(pic, line, w, tones[:4], seed + s, run, 0.72, 0.30, -0.32)
    core = np.stack([x, np.full(n, 88.0)], -1)
    hairy(pic, core, half * 0.50 + 1.5, tones[:4], seed + 20, run, 0.50, 0.45, 0.10, 9)
    for s, (at, side, size) in enumerate([(0.30, -1, 1.0), (0.47, 1, 0.86), (0.12, 1, 0.72)]):      # curls that peel off and roll up, backwards
        beat = math.sin((run + s * 0.37) * TAU)
        r = 23 * size * (1 + 0.05 * beat)
        cx, cy = 14 + 480 * at + 3 * beat, 88 + side * (22 * (1 - at) + 9 + r)
        pts = [(cx + 150 * size, 88 + side * 4), (cx + 92 * size, 88 + side * (4 + 10 * (1 - at))), (cx + 42 * size, cy - side * r * 1.06)]
        for i in range(17):                                                   # it comes back along the blade, turns outwards and rolls in
            a, q = i / 16 * TAU * 1.22, i / 16
            pts.append((cx - math.sin(a) * r * (1 - 0.66 * q) * 1.25, cy - side * math.cos(a) * r * (1 - 0.66 * q)))
        line = along(pts, 64)
        w = np.interp(np.linspace(0, 1, 64), [0, 0.25, 0.5, 0.8, 1], [3, 13, 12, 6, 1.5]) * size
        hairy(pic, line, w, tones, seed + 30 + s, run, 0.96, 0.10, 0.04)
    for line, w, s in front:
        hairy(pic, line, w, tones, seed + s + 9, run, 0.97, 0.16, 0.10)


# --- light ---------------------------------------------------------------------------------------------------------------------------------
def light_blade(pic, tones, k, seed):
    """A lance of light, slim and quite straight, white inside; beside it, apart, rays that came out of the same wrist. No dark line, no thorn. What moves is a swelling that runs to the point."""
    run = k / 4
    u = (pic.x - 14) / 492
    v = pic.y - 88
    beat = 1 + 0.16 * np.cos((u * 2 - run) * TAU) * smooth(0.02, 0.2, u)
    half = (15.5 * np.clip(1 - u, 0, 1) ** 0.72 * smooth(-0.02, 0.05, u) ** 0.5 + 0.5) * beat
    on = smooth(0.0, 0.05, u) * (u < 1)
    far = np.maximum(np.abs(v) - half, 0)
    ends = smooth(0.0, 0.03, u) * smooth(1.0, 0.96, u)
    halo = np.exp(-(far / 9.0) ** 1.25) * ends * (0.30 + 0.70 * np.clip(1 - u, 0, 1) ** 0.4)
    pic.lay(halo * 0.42, tones[1])
    for n, (y, a, b, w) in enumerate([(-29, 0.10, 0.60, 4.4), (27, 0.16, 0.70, 4.0), (-43, 0.05, 0.30, 2.8), (42, 0.07, 0.36, 2.6)]):        # the rays beside it
        a += 0.03 * math.sin((run + n * 0.29) * TAU)
        b += 0.05 * math.sin((run + n * 0.29) * TAU)
        q = (u - a) / (b - a)
        wy = y * (1 - 0.30 * np.clip(q, 0, 1))
        h = w * np.clip(np.sin(np.clip(q, 0, 1) * math.pi), 0, 1) ** 0.7 * np.clip(1.25 - 0.6 * q, 0, 2)
        f = np.maximum(np.abs(v - wy) - h, 0)
        in_ = ((q > 0) & (q < 1)).astype(float)
        pic.lay(np.exp(-(f / 4.5) ** 1.3) * in_ * smooth(0, 0.1, q) * smooth(1, 0.9, q) * 0.34, tones[1])
        pic.lay(smooth(h + 0.4, h - 0.6, np.abs(v - wy)) * in_, ramp(tones, np.clip(0.95 - 0.80 * np.abs(v - wy) / np.maximum(h, 0.1), 0, 1)))
    w = np.abs(v) / np.maximum(half, 1e-3)
    fine = noise(pic.x / 120 - run * 4, pic.y / 3.0, seed, 16, 0) * 0.10
    t = 1.06 - 0.16 * smooth(0.25, 0.62, w) - 0.66 * smooth(0.55, 0.98, w) + fine * smooth(0.1, 0.5, w)      # deep gold at its edge, or a bright day swallows it
    pic.lay(smooth(half + 0.5, half - 0.5, np.abs(v)) * on, ramp(tones, np.clip(t, 0, 1)))
    for n in range(3):                                                       # grains that run ahead in it
        a = (n / 3 + run / 3) % 1.0
        x = 30 + 450 * a
        r = 2.6 * (1 - 0.5 * a)
        pic.lay(np.exp(-((pic.x - x) / (r * 7)) ** 2 - (v / (r * 1.1)) ** 2) * on, tones[4])
    mouth = np.exp(-(np.hypot((pic.x - 52) / 1.5, v) / 27) ** 2)
    pic.lay(mouth * 0.55 * smooth(4, 26, pic.x), tones[3])


def wind_skin(pic, tones, seed):
    """Streaks wound round the arm: they climb once round it on their way along it, or the sheet would not close up."""
    y = pic.y + pic.x * 0.5
    hair = 0.55 * noise(pic.x / 128, y / 10.6667, seed, 2, 12) + 0.45 * noise(pic.x / 64, y / 5.3333, seed + 1, 4, 24)
    wide = np.sin((y / 128 * 4 + 0.12 * noise(pic.x / 64, y / 32, seed + 2, 4, 4)) * TAU)
    t = 0.30 + 0.32 * wide + 0.34 * hair                                       # darker than the blade, for the light of its roundness comes on top: an arm as pale as paper looks bandaged
    return np.dstack([ramp(tones, np.clip(t, 0, 1)), np.clip(0.45 + 0.35 * wide + 0.35 * hair, 0, 1)])


def light_skin(pic, tones, seed):
    """Light has hardly a skin: threads of it that run to the fingers, and here and there a whiter breath."""
    fine = 0.6 * noise(pic.x / 128, pic.y / 8, seed, 2, 16) + 0.4 * cloud(pic.x / 64, pic.y / 32, seed + 1, 3, 4, 4)
    return np.dstack([ramp(tones, np.clip(0.50 + 0.62 * fine, 0.04, 1)), np.clip(0.5 + 0.5 * fine, 0, 1)])


def wind_grown(pic, tones, seed):
    """What draws in: torn arcs round an empty middle, no whole ring."""
    for s, (r, a0, a1, w) in enumerate([(122, 0.3, 2.3, 13), (112, 2.7, 4.5, 10), (128, 4.3, 5.9, 11), (98, 5.3, 7.6, 7), (88, 1.9, 3.3, 6)]):
        a = np.linspace(a0, a1, 50)
        q = np.linspace(0, 1, 50)
        line = np.stack([150 + np.cos(a) * r * (1 - 0.16 * q) * 1.02, 150 + np.sin(a) * r * (1 - 0.16 * q) * 1.06], -1)
        hairy(pic, line, w * np.sin(np.linspace(0.1, math.pi * 0.96, 50)) ** 0.7 + 0.8, tones, seed + s, 0.0, 0.95, 0.14, 0.10)


def wind_burst(pic, tones, n, seed):
    """The whirl that lets go: arms of unlike length that leave it one after the other and roll up at their ends."""
    k = n / 3
    for s, (a0, far, turns, w) in enumerate([(0.2, 138, 0.52, 19), (1.9, 112, 0.66, 15), (3.1, 130, 0.46, 16), (4.5, 96, 0.72, 13), (5.5, 122, 0.40, 11)]):
        q = np.linspace(0, 1, 56)
        r = 16 + (far - 16) * q ** 0.8 * (0.80 + 0.20 * k)
        a = a0 + turns * TAU * q * (1 - 0.15 * k)
        line = np.stack([150 + np.cos(a) * r, 150 + np.sin(a) * r * 0.90], -1)
        wide = w * (1 - 0.5 * k) * np.sin(np.linspace(0.12, math.pi * 0.98, 56)) ** 0.8 + 0.8
        hairy(pic, line, wide, tones, seed + s, 0.0, 0.96, 0.10 + 0.5 * k, 0.10)


LEAVES = [("#2f4a22", "#6d8a3a", "#a9bd62"), ("#5a3a18", "#a8742c", "#dcb45a"), ("#3b5226", "#87983e", "#c6c873"), ("#5c2c16", "#a2522a", "#d98c4c")]


def wind_bit(pic, tones, n, seed):
    """Leaves: wind itself has nothing that falls."""
    dark, mid, pale = (rgb(c) for c in LEAVES[n])
    a = (0.3, -0.6, 0.9, -0.2)[n]
    u = ((pic.x - 20) * math.cos(a) + (pic.y - 20) * math.sin(a)) / 16
    v = (-(pic.x - 20) * math.sin(a) + (pic.y - 20) * math.cos(a)) / (6.4 - 0.5 * n) + 0.28 * (u ** 2 - 0.4)
    half = np.sqrt(np.clip(1 - np.abs(u) ** 1.7, 0, 1)) * (1 - 0.18 * u) * (1 + 0.05 * np.sin(u * 30))
    on = smooth(half + 0.06, half - 0.06, np.abs(v)) * (np.abs(u) < 1)
    vein = np.abs(((u * 4 - np.abs(v) * 1.5) % 1) - 0.5)
    pic.lay(on, mix(mid, pale, smooth(0.25, -0.5, v)[..., None]))
    pic.dim(on * smooth(0.10, 0.0, vein) * 0.25)
    pic.lay(smooth(0.10, 0.03, np.abs(v)) * (np.abs(u) < 1.12), dark, 0.9)
    pic.lay(on * smooth(half - 0.28, half, np.abs(v)) * 0.55, dark)


def light_bit(pic, tones, n, seed):
    """Motes: round and soft; they have no rays."""
    r = np.hypot(pic.x - 20, pic.y - 20) / (5.5, 4.2, 3.2, 6.5)[n]
    pic.lay(np.exp(-(r / 1.9) ** 2) * 0.55, tones[1])
    pic.lay(smooth(1.0, 0.45, r), tones[4])


def wind_lump(pic, tones, seed):
    for s, (r0, turn) in enumerate([(36, 0.0), (34, 2.1), (35, 4.2)]):
        a = np.linspace(0, 1.25 * TAU, 60) + turn
        r = np.linspace(r0, 5, 60)
        hairy(pic, np.stack([48 + np.cos(a) * r, 48 + np.sin(a) * r], -1), 15 * np.sin(np.linspace(0.2, math.pi * 0.95, 60)) ** 0.6 + 1, tones, seed + s, 0.0, 0.96, 0.12, 0.05)


def light_lump(pic, tones, seed):
    r = np.hypot(pic.x - 48, pic.y - 48) / 26
    pic.lay(np.exp(-(r / 1.25) ** 2.4) * 0.5, tones[1])
    pic.lay(smooth(1.06, 0.95, r), ramp(tones, np.clip(1.25 - 0.62 * r ** 2.2, 0, 1)))


# --- the puff in the step in which it breaks ---------------------------------------------------------------------------------------------------
def puff(pic, tones, seed, hot=0.0, thin=0.9):
    """Torn clumps, thick in the middle and in rags at the rim, farther the way of the blow: no ring, no rays, no flower. 200 x 200."""
    x, y = (pic.x - 92) / 92, (pic.y - 100) / 74
    wx, wy = pic.x + 14 * noise(pic.x / 40, pic.y / 40, seed + 5), pic.y + 14 * noise(pic.x / 40, pic.y / 40, seed + 6)
    lumps = cloud(wx / 46, wy / 34, seed, 5)
    f = 0.60 - np.hypot(np.where(x < 0, x * 1.25, x), y) + 0.95 * lumps
    f = np.minimum(f, smooth(0.99, 0.80, np.hypot((pic.x - 100) / 100, (pic.y - 100) / 100)) * 1.2 - 0.1)
    if hot > 0:
        burning(pic, np.clip(f * 1.15, 0, 1), tones, seed)
        return
    gx, gy, gz = pic.slope(lumps * 30 + np.clip(f, 0, 0.6) * 30, 1.2)
    lit = np.clip(gx * LIGHT[0] + gy * LIGHT[1] + gz * LIGHT[2], 0, 1)
    pic.lay(smooth(0.0, 0.30, f) * (0.35 + 0.65 * smooth(0.1, 0.7, f)) * thin, ramp(tones, np.clip(0.42 + 0.58 * lit, 0, 1)))


def wind_sprout(pic, tones, n, seed):
    """A strand that peels off and rolls up."""
    r = (15, 12, 10)[n]
    cx, cy = (62, 54, 70)[n], (26, 24, 30)[n]
    pts = [(10, 50), (cx - 28, 50 - 2 * n), (cx, cy + r)]
    for i in range(14):
        k = i / 13
        a = k * TAU * 1.1
        pts.append((cx + math.sin(a) * r * (1 - 0.6 * k) * 1.2, cy + math.cos(a) * r * (1 - 0.6 * k)))
    line = along(pts, 50)
    hairy(pic, line, np.interp(np.linspace(0, 1, 50), [0, 0.3, 0.7, 1], [5, 9, 6, 1.2]), tones, seed + n, 0.0, 0.96, 0.10, 0.06)


def light_sprout(pic, tones, n, seed):
    """One slim ray that leaves it, and a shorter one."""
    for (x, y), w in [[((96, 22), 4.2), ((62, 24), 2.6)], [((88, 14), 3.8)], [((94, 30), 4.0), ((58, 12), 2.4)]][n]:
        q = np.linspace(0, 1, 16)
        u, v = stroke(pic, np.stack([12 + (x - 12) * q, 46 + (y - 46) * q], -1), np.full(16, 22.0))
        h = w * np.clip(np.sin(np.clip(u, 0, 1) * math.pi), 0, 1) ** 0.7
        d = np.maximum(np.abs(v) * 11 - h, 0)
        on = (np.abs(v) < 1) * (u > 0)
        pic.lay(np.exp(-(d / 3.2) ** 1.3) * on * 0.35 * smooth(0, 0.15, u) * smooth(1, 0.85, u), tones[1])
        pic.lay(smooth(0.9, 0.0, d) * (h > 0.4) * on, ramp(tones, np.clip(1.0 - 0.4 * np.abs(v) * 11 / np.maximum(h, 0.2), 0, 1)))
