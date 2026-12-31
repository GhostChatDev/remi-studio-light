"""Paints the flat skin: strokes of many hairs, warm above and cool below, soft shadows where shapes meet. Colours are (r, g, b) 0 to 255."""
import colorsys, math, random
from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024
FINE = 2                                                     # painted twice as large and made smaller, for soft hairs


class Skin:
    def __init__(self, seed=3):
        self.im = Image.new('RGB', (SIZE * FINE, SIZE * FINE), (120, 110, 100)); self.rnd = random.Random(seed)

    def box(self, cell): return [round(v * SIZE * FINE) for v in (cell[0], cell[1], cell[0] + cell[2], cell[1] + cell[3])]

    def lay(self, cell, colour, under=None, strokes=420, long=0.16, lean=0.25, dark=0.42, belly=None):
        """One part of him: colour above, `under` below (else darker and cooler), then strokes that follow the form."""
        x0, y0, x1, y1 = self.box(cell); w, h = x1 - x0, y1 - y0; part = Image.new('RGB', (w, h)); d = ImageDraw.Draw(part)
        low = under or cool(colour, dark)
        tone = lambda u, v: mix(warm(colour, 0.12), low, smooth(0.12, 1.0, v)) if not (belly and belly[1] < u < belly[2] and belly[3] < v < belly[4]) else mix(belly[0], cool(belly[0], 0.2), smooth(0.3, 1.0, v))
        for v in range(0, h, 4): d.rectangle([0, v, w, v + 4], fill=tone(0, v / h))
        for k in range(strokes):
            u, v = self.rnd.random(), self.rnd.random(); c = tone(u, v); r = self.rnd
            c = warm(c, r.uniform(0, 0.16)) if r.random() < 0.5 else cool(c, r.uniform(0, 0.16))
            self.stroke(d, u * w, v * h, r.uniform(0.5, 1.2) * long * min(w, h * 1.5), r.gauss(math.pi / 2 if h > w else 0, lean), r.uniform(0.02, 0.05) * min(w, h), c, w)
        self.im.paste(part, (x0, y0))

    def stroke(self, d, x, y, long, turn, wide, colour, wrap):
        """A stroke: hairs side by side, each a little lighter or darker, thinner to its end. It goes on at the other side of the seam."""
        hairs = max(3, int(wide / 3)); bend = self.rnd.uniform(-0.25, 0.25)
        for i in range(hairs):
            off = (i / (hairs - 1) - 0.5) * wide; c = tuple(max(0, min(255, int(q * self.rnd.uniform(0.93, 1.07)))) for q in colour); start, end = self.rnd.uniform(0, 0.15), self.rnd.uniform(0.75, 1)
            pts = []
            for k in range(6):
                t = start + (end - start) * k / 5; a = turn + bend * t
                pts.append((x + math.cos(a) * long * (t - 0.5) - math.sin(a) * off, y + math.sin(a) * long * (t - 0.5) + math.cos(a) * off))
            for shift in ((0,) if long < x < wrap - long else (-wrap, 0, wrap)): d.line([(p[0] + shift, p[1]) for p in pts], fill=c, width=max(2, int(wide / hairs * 1.3)), joint='curve')

    def patch(self, cell, colour, u, v, ru, rv, strokes=260, long=0.09):
        """A field of another colour with a painted edge: a belly, a chin. The strokes lie along its round."""
        x0, y0, x1, y1 = self.box(cell); w, h = x1 - x0, y1 - y0; part = self.im.crop((x0, y0, x1, y1)); d = ImageDraw.Draw(part); r = self.rnd
        d.ellipse([(u - ru * .96) * w, (v - rv * .96) * h, (u + ru * .96) * w, (v + rv * .96) * h], fill=colour)
        for _ in range(strokes):
            a, k = r.uniform(0, 2 * math.pi), math.sqrt(r.random()); x, y = u + ru * k * math.cos(a), v + rv * k * math.sin(a)
            if not (0 < x < 1 and 0 < y < 1): continue
            c = mix(colour, cool(colour, .25), smooth(-.2, 1, (y - v) / rv)); c = warm(c, r.uniform(0, .15)) if r.random() < .6 else cool(c, r.uniform(0, .08))
            self.stroke(d, x * w, y * h, long * w, math.atan2(math.cos(a) * rv * h, -math.sin(a) * ru * w) if k > .5 else r.gauss(0, .3), .022 * w, c, w)
        self.im.paste(part, (x0, y0))

    def shade(self, cell, u, v, ru, rv, colour, strength):
        """A soft spot: a shadow, a cheek."""
        x0, y0, x1, y1 = self.box(cell); w, h = x1 - x0, y1 - y0; m = Image.new('L', (w, h)); ImageDraw.Draw(m).ellipse([(u - ru) * w, (v - rv) * h, (u + ru) * w, (v + rv) * h], fill=int(255 * strength))
        self.im.paste(Image.new('RGB', (w, h), colour), (x0, y0), m.filter(ImageFilter.GaussianBlur(min(ru * w, rv * h) * 0.45)))

    def spot(self, cell, u, v, ru, rv, colour):
        x0, y0, x1, y1 = self.box(cell); w, h = x1 - x0, y1 - y0; ImageDraw.Draw(self.im).ellipse([x0 + (u - ru) * w, y0 + (v - rv) * h, x0 + (u + ru) * w, y0 + (v + rv) * h], fill=colour)

    def line(self, cell, points, colour, wide):
        """A drawn line: a mouth, a seam. wide: dots of the finished skin; thin at both ends."""
        x0, y0, x1, y1 = self.box(cell); w, h = x1 - x0, y1 - y0; d = ImageDraw.Draw(self.im); n = 60; pts = curve(points, n)
        for i, (u, v) in enumerate(pts):
            r = wide * FINE * 0.5 * (0.35 + 0.65 * math.sin(math.pi * i / (n - 1))); d.ellipse([x0 + u * w - r, y0 + v * h - r, x0 + u * w + r, y0 + v * h + r], fill=colour)

    def save(self, path): self.im.resize((SIZE, SIZE), Image.LANCZOS).save(path)


def smooth(a, b, x): t = max(0, min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def mix(a, b, t): return tuple(int(p + (q - p) * t) for p, q in zip(a, b))
def warm(c, k): return mix(mix(c, (255, 226, 150), k), (255, 255, 235), k * 0.4)
def cool(c, k):
    h, s, v = colorsys.rgb_to_hsv(*[q / 255 for q in c]); away = (0.70 - h + 0.5) % 1 - 0.5
    return tuple(int(255 * q) for q in colorsys.hsv_to_rgb((h + max(-0.09, min(0.09, away)) * k * 2) % 1, min(1, s * (1 + 0.2 * k)), v * (1 - 0.75 * k)))
def curve(p, n):
    out = []
    for i in range(n):
        t = i / (n - 1); q = list(p)
        while len(q) > 1: q = [(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t) for a, b in zip(q, q[1:])]
        out.append(q[0])
    return out
