"""Water and fire: what runs, and is nowhere quite still. (mtr_make.py) Every picture of four goes on where the last one stopped, and the fourth ends where the first begins."""
import math

import numpy as np
from scipy import ndimage

from mtr_brush import LIGHT, TAU, along, cloud, cracked, mix, noise, ramp, smooth, stroke, threads
from mtr_ice import HIT, broken, plate


# --- water ---------------------------------------------------------------------------------------------------------------------------------
def wet(pic, high, tones, seed, run=0.0, clear=0.84):
    """Lays water on the picture, as thick as `high`: dark at its rim, where one looks through most of it, a net of light in it, one hard glint above. run: 0 to 1, how far it has run."""
    inside = high > 0
    if not inside.any():
        return
    far = pic.deep(inside)
    most = max(far.max(), 1e-3)
    gx, gy, gz = pic.slope(high, 1.0)
    bend = cloud(pic.x / 40 - run * 4, pic.y / 30, seed, 3, 4 * 4, 0)
    side = np.hypot(gx, gy)
    net = threads((pic.x + gx * 24) / 32 - run * 4, (pic.y + gy * 16) / 13 + bend * 0.7, seed + 2, 2, 16, 0)
    t = 0.62 - 0.62 * smooth(0.35, 0.95, side) + 0.16 * bend + 0.16 * smooth(0.0, 1.0, gy * 1.0) + 0.05
    t = np.where(far < 1.6, t * 0.55, t)
    col = ramp(tones, np.clip(t, 0.03, 0.9))
    alpha = np.clip(mix(1.0, clear, smooth(1.5, 0.55 * most, far)), 0, 1)
    pic.lay(ndimage.gaussian_filter(inside.astype(float), 0.4 * pic.more), col, alpha)
    pic.shine(inside * smooth(0.74, 0.96, net) * 0.60 * smooth(1.0, 0.25 * most, far), mix(tones[3], tones[4], 0.5))
    low = smooth(0.25, 0.75, gy) * smooth(0.9, 3.0, far) * smooth(7.0, 3.0, far)                 # light that came through gathers below
    pic.shine(low * 0.75, tones[3])
    half = LIGHT + np.array([0, 0, 1.0])
    half = half / np.linalg.norm(half)
    spec = np.clip(gx * half[0] + gy * half[1] + gz * half[2], 0, 1)
    pic.shine(smooth(0.955, 0.985, spec + 0.02 * bend) * smooth(0.8, 2.0, far) * inside, tones[4])


def drop(pic, x, y, r, tones, seed, long=1.0, turn=0.0):
    """One drop, r units large; long: drawn out along its way."""
    p = pic.part(x - r * long * 2, y - r * long * 2, x + r * long * 2, y + r * long * 2)
    u = (p.x - x) * math.cos(turn) + (p.y - y) * math.sin(turn)
    v = -(p.x - x) * math.sin(turn) + (p.y - y) * math.cos(turn)
    u = np.where(u < 0, u / long, u)
    z = 1 - (u ** 2 + (v * (1 + np.clip(-u / r, 0, 1) * 0.6)) ** 2) / r ** 2
    wet(p, np.sqrt(np.clip(z, 0, 1)) * r, tones, seed)


def water_blade(pic, tones, k, seed):
    """A tongue of water that runs out of the wrist: smooth, swollen in two or three places that travel to the point, and there it lets go of drops."""
    run = k / 4
    x0, x1 = 16, 448
    u = (pic.x - x0) / (x1 - x0)
    swell = lambda s: np.sin((u * 2.5 - run + s) * TAU)
    body = smooth(-0.01, 0.10, u) ** 0.5 * np.clip(1 - u, 0, 1) ** 0.62
    env = smooth(0.0, 0.3, u)
    top = 34 * body * (1 + 0.17 * env * swell(0.0)) + 2.4 * smooth(1, 0.9, u) * (u > 0)
    low = 34 * body * (1 + 0.17 * env * swell(0.42)) + 2.4 * smooth(1, 0.9, u) * (u > 0)
    mid = 88 + 4.5 * env * np.sin((u * 1.25 - run + 0.1) * TAU) * (1 - 0.3 * u)
    v = np.where(pic.y < mid, (pic.y - mid) / np.maximum(top, 1e-3), (pic.y - mid) / np.maximum(low, 1e-3))
    thick = np.sqrt(np.clip(1 - v ** 2, 0, 1)) * (top + low) * 0.5 * ((u > 0) & (u < 1))
    thick = thick + np.where(thick > 0, 0.9 * np.sin((u * 7 + v * 0.35 - run * 2) * TAU) * body, 0)
    for s, (at, side, far) in enumerate([(0.06, -1, 52), (0.30, 1, 44)]):                      # two arms of it leave it in a bow and come back
        pts = []
        for i in range(26):
            a = i / 25
            pts.append((x0 + (x1 - x0) * (at + 0.46 * a), 88 + side * (14 + far * math.sin(math.pi * a) ** 1.15 * (1 + 0.10 * math.sin((run + s * 0.4) * TAU))) * (1 - 0.35 * a) + 2.5 * math.sin((a * 2 - run + s * 0.5) * TAU)))
        w = (13 + 2 * np.sin((np.linspace(0, 2, 26) - run + s * 0.3) * TAU)) * np.linspace(1.15, 0.55, 26)
        uu, vv = stroke(pic, pts, w)
        arm = np.sqrt(np.clip(1 - vv ** 2, 0, 1)) * np.interp(uu, np.linspace(0, 1, 26), w) * 0.5
        wet(pic, arm, tones, seed + 30 + s, run, 0.92)
    wet(pic, thick, tones, seed, run)
    for n in range(7):                                                                         # bubbles that run with it
        at = (n * 0.137 + run * 0.25) % 0.86 + 0.05
        bx, r = x0 + (x1 - x0) * at, 2.0 + 2.6 * ((n * 0.37) % 1)
        by = 88 + 17 * math.sin(n * 2.4) * (1 - at) ** 0.7
        d = np.hypot(pic.x - bx, pic.y - by)
        pic.shine(np.exp(-((d - r) / 0.8) ** 2) * (thick > 3) * np.where(pic.y < by, 0.9, 0.45), tones[4])
    for n in range(3):                                                                         # it lets go of drops at the point
        a = (n + run) / 3
        drop(pic, 452 + 50 * a, 88 + 3 * math.sin(n * 2.1 + a * 3), 6.5 * (1 - 0.62 * a), tones, seed + n, 1.6)
    for n in range(3):
        a = (n / 3 + run) % 1.0
        drop(pic, 150 + 90 * n + 40 * a, (30 if n % 2 == 0 else 148) + (6 * a - 3) * (1 if n % 2 else -1), 4.2 * math.sin(math.pi * (0.1 + 0.8 * a)), tones, seed + 9 + n, 1.5)


# --- fire ----------------------------------------------------------------------------------------------------------------------------------
def burning(pic, heat, tones, seed, run=0.0, hard=1.0):
    """Lays fire on the picture. heat: 0 nothing, 1 the heart of it. Its bands are torn by its own draught, and dark smoke hides in the gaps."""
    edge = 0.10
    body = smooth(edge - 0.05 / hard, edge + 0.05 / hard, heat)
    t = np.clip((heat - edge) / (1 - edge), 0, 1)
    band = np.interp(t, [0, 0.10, 0.17, 0.36, 0.46, 0.72, 0.88, 1], [0.02, 0.18, 0.34, 0.44, 0.60, 0.72, 0.90, 1.0])      # soft steps, as a brush lays them
    pic.lay(body, ramp(tones, band), 0.97)


def tongue(pic, heat, line, wide, much=1.0, power=1.0):
    """One tongue of flame: hot along its middle, cold at its point. It melts into the ones that are there."""
    u, v = stroke(pic, line, wide)
    f = np.clip(1 - np.abs(v) ** 1.5, 0, 1) * (1 - 0.72 * smooth(0.25, 1.0, u)) * much * (u > 0)
    return 1 - (1 - heat) * (1 - np.clip(f, 0, 1) ** power)


def fire_blade(pic, tones, k, seed):
    """A hot straight heart and tongues that lick away from it and back, past one another; they wander to the point, and it ends in one long tongue."""
    run = k / 4
    rng = np.random.default_rng(seed)
    wx = pic.x + 7 * noise(pic.x / 30 - run * 4, pic.y / 20, seed, 16, 0) + 3 * noise(pic.x / 12 - run * 8, pic.y / 10, seed + 1, 32, 0)
    wy = pic.y + 6 * noise(pic.x / 34 - run * 4, pic.y / 24, seed + 2, 16, 0) + 2.6 * noise(pic.x / 11 - run * 8, pic.y / 9, seed + 3, 32, 0)
    q = object.__new__(type(pic))
    q.__dict__.update(pic.__dict__)
    q.x, q.y = wx, wy
    u = (wx - 12) / 430
    half = 25 * smooth(-0.02, 0.10, u) ** 0.6 * np.clip(1 - u, 0, 1) ** 0.72
    heat = np.clip(1.02 - (np.abs(wy - 88) / np.maximum(half, 1e-3)) ** 1.15, 0, 1) * ((u > 0) & (u < 1))
    for side in (-1, 1):
        for n in range(6):
            at = (n + run + (0.38 if side > 0 else 0.0) + 0.24 * math.sin(n * 2.6 + side)) / 6.0                # where it stands now: it wanders by one place in four pictures
            own = (n * 2.39 + side) % 1.0
            life = math.sin(math.pi * min(max(at, 0.02), 0.98)) ** 0.55
            x = 40 + 372 * at
            high = (62 - 30 * at) * life * (0.72 + 0.5 * abs(math.sin(n * 1.7 + side)))
            back = 34 + 22 * own
            pts = [(x + 46, 88 + side * 4), (x + 24, 88 + side * (12 - 5 * at)), (x - 4, 88 + side * (12 + high * 0.42)), (x - back * 0.55, 88 + side * (10 + high * 0.78)), (x - back * 0.62 + 12 * math.sin(n * 2 + run * TAU), 88 + side * (12 + high))]
            w = np.array([26, 30, 21, 11, 1.5]) * (0.55 + 0.45 * life) * (1 - 0.35 * at)
            heat = tongue(q, heat, along(pts, 24), np.interp(np.linspace(0, 1, 24), np.linspace(0, 1, 5), w), 0.86)
    tip = [(400, 88), (440, 88 + 5 * math.sin(run * TAU)), (474, 88 + 7 * math.sin(run * TAU + 1.3)), (507, 88 + 9 * math.sin(run * TAU + 2.4))]
    heat = tongue(q, heat, along(tip, 24), np.linspace(17, 1.5, 24), 0.9)
    gaps = threads(wx / 60 - run * 4, wy / 17, seed + 6, 2, 8 * 2, 0)
    heat = heat * (1 - 0.34 * smooth(0.80, 0.98, gaps) * smooth(1.0, 0.45, heat))
    burning(pic, heat, tones, seed, run)
    for n in range(6):                                                       # sparks that leave it
        a = (n / 6 + run) % 1.0
        x, y = 90 + 62 * n - 24 * a, 88 + (1 if n % 2 else -1) * (34 + 42 * a)
        d = np.hypot((pic.x - x) / 1.7, pic.y - y)
        pic.lay(smooth(2.6, 1.0, d) * math.sin(math.pi * a), mix(tones[3], tones[4], 0.3))


# --- the skins (see mtr_ice.py) --------------------------------------------------------------------------------------------------------------
def water_skin(pic, tones, seed):
    bend = cloud(pic.x / 64, pic.y / 32, seed, 3, 4, 4)
    net = threads(pic.x / 64 + bend * 0.25, pic.y / 32 + bend * 0.45, seed + 1, 2, 4, 4)
    t = 0.40 + 0.26 * bend + 0.10 * np.sin((pic.x / 128 + pic.y / 128) * TAU)
    col = mix(ramp(tones, np.clip(t, 0, 1)), mix(tones[3], tones[4], 0.6), (smooth(0.72, 0.97, net) * 0.85)[..., None])
    return np.dstack([col, np.clip(0.5 + 0.45 * bend, 0, 1)])


def fire_skin(pic, tones, seed):
    wx = pic.x + 10 * noise(pic.x / 32, pic.y / 32, seed, 8, 4)
    wy = pic.y + 7 * noise(pic.x / 32, pic.y / 32, seed + 1, 8, 4)
    heat = 0.55 + 0.60 * cloud(wx / 64, wy / 16, seed + 2, 4, 4, 8) + 0.25 * (threads(wx / 64, wy / 21.333, seed + 3, 2, 4, 6) - 0.5)
    band = np.interp(np.clip(heat, 0, 1), [0, 0.22, 0.30, 0.48, 0.58, 0.80, 0.92, 1], [0.0, 0.10, 0.30, 0.42, 0.62, 0.74, 0.96, 1.0])
    return np.dstack([ramp(tones, band), np.clip(heat, 0, 1)])


# --- what grows over the foe and breaks ------------------------------------------------------------------------------------------------------
def fire_grown(w, h, px, more, tones, seed, Pic):
    """A crust that burnt black. Under it the fire lives on, and eats at every edge that opens."""
    whole = Pic(w, h, px, more)
    inside = plate(whole, seed, 84, 0.50, 1.1)
    coal = [tones[0] * 0.14, tones[0] * 0.34 + 0.05, tones[0] * 0.55 + 0.12, tones[0] * 0.55 + 0.28, tones[0] * 0.4 + 0.52]
    far = whole.deep(inside)
    bump = smooth(0, 40, far) * 24 + 6 * cloud(whole.x / 30, whole.y / 30, seed + 1, 4) + 2.2 * np.abs(noise(whole.x / 9, whole.y / 9, seed + 2))
    gx, gy, gz = whole.slope(bump, 0.6)
    lit = np.clip(gx * LIGHT[0] + gy * LIGHT[1] + gz * LIGHT[2], 0, 1)
    whole.lay(inside, ramp(coal, np.clip(0.02 + 0.80 * lit ** 1.6 + 0.10 * noise(whole.x / 4, whole.y / 4, seed + 3), 0, 1)))
    glow = threads(whole.x / 60 + 0.3 * noise(whole.x / 20, whole.y / 20, seed + 21), whole.y / 52, seed + 20, 2)        # here and there it is not quite out
    whole.lay(smooth(0.80, 0.97, glow) * inside * smooth(-0.1, 0.5, noise(whole.x / 40, whole.y / 40, seed + 22)) * 0.85, mix(tones[1], tones[2], 0.35))
    rng = np.random.default_rng(seed + 4)
    part = cracked(whole, inside, 12, rng, (HIT[0] / w, HIT[1] / h), None, 1.25, 13)

    def rim(p, m, deep, i):
        eat = deep + 3.5 * noise(p.x / 7, p.y / 7, seed + 9) + 2.2 * noise(p.x / 20, p.y / 20, seed + 10)
        hot = smooth(10.5, -1.0, eat) * m
        p.lay(smooth(14.0, 7.0, eat) * m * 0.55, tones[0])
        p.lay(smooth(0.05, 0.30, hot), ramp(tones, np.clip(hot * 0.95, 0, 0.9)))
    return whole, broken(whole, inside, part, rim, Pic, px, more, w, h)


def fire_bed(pic, tones, seed):
    """What is seen in the cracks."""
    inside = plate(pic, seed, 81, 0.50, 1.05)
    heat = 0.62 + 0.5 * cloud(pic.x / 34, pic.y / 34, seed + 5, 3)
    pic.lay(inside, ramp(tones, np.clip(heat, 0.2, 1)))


def water_grown(pic, tones, seed):
    """A tight skin of water that runs down over him, in folds: one sees him through it, and it bulges where it is thickest."""
    inside = plate(pic, seed, 88, 0.10, 0.45)
    far = pic.deep(inside)
    fold = noise(pic.x / 26 + 0.5 * noise(pic.x / 50, pic.y / 50, seed + 1), pic.y / 90, seed + 2)
    high = np.sqrt(np.clip(1 - (1 - np.clip(far / 30, 0, 1)) ** 2, 0, 1)) * 20 + (11 * fold + 4 * cloud(pic.x / 18, pic.y / 34, seed + 3, 2)) * smooth(2, 26, far) + 12 * smooth(90, 230, pic.y) * smooth(4, 40, far)
    light = [mix(tones[0], tones[1], 0.7), tones[1], mix(tones[1], tones[2], 0.8), tones[3], tones[4]]
    wet(pic, np.maximum(high, 0.5) * (inside > 0.5), light, seed, 0.0, 0.52)


def water_burst(pic, tones, n, seed):
    """The crown: a wall of water is thrown up, highest the way of the blow, tears into arms of unlike strength, and these into drops. n: 0 to 3, one after the other."""
    t = (0.40, 0.70, 0.90, 1.0)[n]
    rng = np.random.default_rng(seed)
    high = np.zeros(pic.n)
    fx, fy = 126.0, 216.0
    arms = [(-2.72, 0.46, 0.7), (-2.34, 0.74, 1.1), (-2.02, 0.60, 0.8), (-1.70, 0.98, 1.3), (-1.36, 0.72, 0.9), (-1.04, 1.06, 1.5), (-0.74, 0.78, 1.0), (-0.44, 0.84, 1.2), (-0.14, 0.50, 0.7)]
    tips = []
    for i, (a, much, fat) in enumerate(arms):
        a += rng.normal(0, 0.07)
        long = 172 * t * much * rng.uniform(0.94, 1.06)
        bow = 0.34 * (a + math.pi / 2 + 0.25) * t
        q = np.linspace(0, 1, 22)
        b = a + bow * q ** 2
        pts = np.stack([fx + 46 * math.cos(a) * (1 - q) + long * q * np.cos(b), fy + 12 * math.sin(a) + long * q * np.sin(b) + 30 * t * t * q ** 2], -1)
        thin = (1.0, 1.0, 0.74, 0.46)[n] * fat
        w = np.interp(q, [0, 0.25, 0.60, 0.84, 0.94, 1], [44 * thin, 32 * thin, 15 * thin, 9 * thin, 12 * thin, 4])
        w = w * (1 + 0.14 * np.sin(q * 19 + i * 2.1))
        start = (0.0, 0.0, 0.10, 0.42)[n]                                        # later on they tear off their foot
        uu, vv = stroke(pic, pts, w)
        arm = np.sqrt(np.clip(1 - vv ** 2, 0, 1)) * np.interp(uu, q, w) * 0.5
        gap = smooth(start, start + 0.08, uu + 0.07 * noise(pic.x / 12, pic.y / 12, seed + i))
        if n == 3:                                                              # drawn out, and then only drops on the same ways
            for c in range(3 + int(fat > 1)):
                k = min(int((0.40 + 0.17 * c + rng.uniform(-0.05, 0.05)) * 21), 20)
                drop(pic, pts[k][0], pts[k][1], rng.uniform(4.0, 8.0) * min(fat, 1.2), tones, seed + i * 5 + c, rng.uniform(1.2, 2.2), math.atan2(pts[k + 1][1] - pts[k][1], pts[k + 1][0] - pts[k][0]))
            arm = arm * 0
        high = np.maximum(high, arm * gap)
        tips.append((pts[-1], a + bow, fat))
    a = np.arctan2(pic.y - fy, (pic.x - fx - 8) / 1.2)
    r = np.hypot((pic.x - fx - 8) / 1.2, pic.y - fy)
    rim = 96 * t * (1 + 0.20 * noise(np.cos(a) * 3.1 + 4, np.sin(a) * 3.1 + 4, seed + 3) + 0.22 * np.cos(a)) * (1.0, 1.0, 0.80, 0.0)[n] * smooth(0.16, -0.30, np.sin(a))      # the wall between them
    if n < 3:
        sheet = smooth(rim + 0.5, rim - 12, r) * (9 + 3 * np.sin(a * 17 + r / 14) * smooth(40, 80, r))
        high = np.maximum(high, sheet * smooth(-0.50, 0.0, cloud(pic.x / 22, pic.y / 30, seed + 40, 3) + (0.9, 0.55, 0.05)[n] + 0.5 * smooth(0.6, 0.0, r / np.maximum(rim, 1))))
    wet(pic, high, tones, seed + n, 0.0, 0.62)
    for i, (at, way, fat) in enumerate(tips):
        for j in range(1 + (n > 0) + (n > 1)):
            x, y = at[0] + math.cos(way) * (9 + 14 * j) + rng.uniform(-5, 5), at[1] + math.sin(way) * (9 + 14 * j) + rng.uniform(-5, 5)
            if 12 < x < 288 and 12 < y < 288:
                drop(pic, x, y, rng.uniform(3.4, 6.2) * (1 - 0.15 * j) * min(fat, 1.2), tones, seed + i * 3 + j, 1.4, way)


# --- small things --------------------------------------------------------------------------------------------------------------------------
def water_bit(pic, tones, n, seed):
    drop(pic, 22, 20, (8, 6.5, 5, 9.5)[n], tones, seed + n, (1.5, 1.8, 1.2, 1.0)[n])


def water_spot(pic, tones, seed):
    """Where a drop came down: a low wet ring."""
    r = np.hypot((pic.x - 40) / 32, (pic.y - 20) / 9) + 0.10 * noise(pic.x / 9, pic.y / 5, seed)
    pic.lay(smooth(1.0, 0.9, r) * 0.42, tones[1])
    pic.lay(np.exp(-((r - 0.86) / 0.07) ** 2) * 0.9, tones[3])


def fire_bit(pic, tones, n, seed):
    if n == 3:                                                                # a flake of ash, its rim still red
        r = np.hypot((pic.x - 20) / 10, (pic.y - 20) / 7) + 0.45 * cloud(pic.x / 8, pic.y / 8, seed, 3)
        pic.lay(smooth(1.0, 0.9, r), np.array([0.20, 0.17, 0.17]))
        pic.lay(smooth(0.70, 0.95, r) * smooth(1.0, 0.92, r), tones[1])
        return
    long, wide = ((12, 3.4), (8, 3.8), (5, 4.2))[n]
    r = np.hypot((pic.x - 20) / long, (pic.y - 20) / wide)
    pic.lay(np.exp(-(r / 1.25) ** 2) * 0.45, tones[1])
    pic.lay(smooth(1.0, 0.7, r), ramp(tones, np.clip(1.05 - 0.55 * r, 0, 1)))


def water_lump(pic, tones, seed):
    drop(pic, 48, 48, 33, tones, seed)


def fire_lump(pic, tones, seed):
    x = pic.x + 5 * noise(pic.x / 14, pic.y / 18, seed)
    y = pic.y + 4 * noise(pic.x / 16, pic.y / 16, seed + 1)
    r = np.hypot(x - 48, (y - 55) * np.where(y > 55, 1.0, 0.86)) / 32
    heat = np.clip(1.05 - r ** 1.6, 0, 1)
    q = object.__new__(type(pic))
    q.__dict__.update(pic.__dict__)
    q.x, q.y = x, y
    for a, b, c, w in [((36, 50), (26, 24), (30, 5), 20), ((52, 48), (56, 20), (50, 3), 22), ((64, 52), (78, 32), (74, 14), 17)]:
        heat = tongue(q, heat, along([a, b, c], 16), np.linspace(w, 1.5, 16), 0.9)
    burning(pic, heat, tones, seed)


# --- what stands out of the arm itself (see mtr_ice.py) ------------------------------------------------------------------------------------------
def water_sprout(pic, tones, n, seed):
    """A bow of it that leaves the arm and falls back into it, or a bead that lets go."""
    if n == 1:
        drop(pic, 40, 36, 11, tones, seed, 1.3, math.pi - 0.3)
        drop(pic, 66, 20, 5.5, tones, seed + 1, 1.4, -0.6)
        return
    q = np.linspace(0, 1, 28)
    pts = np.stack([12 + 74 * q, 52 - (38 if n == 0 else 26) * np.sin(math.pi * q) ** 0.85], -1)
    w = np.interp(q, [0, 0.10, 0.35, 0.70, 0.90, 1], [17, 12, 9, 6.5, 8, 13])                       # it is thick where it leaves the arm, and where it falls back into it
    u, v = stroke(pic, pts, w)
    wet(pic, np.sqrt(np.clip(1 - v ** 2, 0, 1)) * np.interp(u, q, w) * 0.5, tones, seed + n, 0.0, 0.9)
    melts = smooth(56, 40, pic.y)[..., None]                                                         # both ends go over into the arm
    pic.col[...] *= melts
    pic.a[...] *= melts[..., 0]


def fire_sprout(pic, tones, n, seed):
    """Tongues that lick off the arm and back: the picture is turned round when it is laid, for flames trail."""
    heat = np.zeros(pic.n)
    q = object.__new__(type(pic))
    q.__dict__.update(pic.__dict__)
    q.x, q.y = pic.x + 4 * noise(pic.x / 14, pic.y / 12, seed + n), pic.y + 4 * noise(pic.x / 14, pic.y / 12, seed + n + 9)
    for line, w in [[([(16, 48), (40, 38), (62, 26), (94, 20)], 22), ([(24, 50), (40, 30), (44, 16), (62, 5)], 15)], [([(14, 48), (36, 34), (56, 14), (80, 6)], 22), ([(30, 50), (58, 42), (74, 30), (90, 32)], 14)],
                    [([(16, 48), (38, 42), (58, 30), (70, 10)], 20), ([(28, 48), (52, 44), (74, 38), (96, 26)], 16), ([(18, 44), (26, 28), (40, 14), (42, 4)], 11)]][n]:
        heat = tongue(q, heat, along(line, 20), np.linspace(w, 1.5, 20), 0.88)
    burning(pic, heat, tones, seed)
