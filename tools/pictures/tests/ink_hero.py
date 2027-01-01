"""A second sample hero for the tests: Bram, a stout bell smith with ink outlines, flat colours, short legs, big hands and feet, a beard and a cape.
What Quay (sample_hero.py) is not: a body off the usual measures, a dark line round everything, cloth nobody ordered before. Drawn by code.

    import ink_hero
    s = ink_hero.sheet()                    12 pieces on pink, 1536 x 2048, all in ONE scale: a good sheet, nothing may be told and nothing changed
    s = ink_hero.sheet(labels=True)         ... with one fault: labels ("numbers": 1 to 12), lines (a painted grid; "frames": a box round each place), bent (a crooked shin), touch (both arm pieces in one)
    s = ink_hero.standing()                 the whole hero, .joints true; standing(armn=75, legn=30) other angles in degrees
    ink_hero.pieces()                       {name: (rgba, from, to or None)} the truth
Each picture: .image (PIL, RGB) and .rgba (the hero alone, the truth for colours and edges).
    python3 tests/ink_hero.py <folder>      writes them all
"""
import math
import os
import sys
from functools import lru_cache
from types import SimpleNamespace

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
from sample_hero import smooth

INK = (28, 16, 24)
PAINT = {"skin": ((120, 70, 48), (166, 104, 70), (206, 146, 100)), "moss": ((44, 66, 34), (84, 118, 52), (140, 170, 80)), "plate": ((70, 76, 92), (128, 138, 152), (206, 214, 220)),
         "rust": ((92, 34, 20), (168, 66, 34), (226, 120, 60)), "leather": ((58, 34, 24), (104, 64, 40), (150, 104, 66)), "straw": ((150, 74, 20), (222, 130, 40), (250, 186, 90)),
         "bone": ((150, 136, 110), (214, 200, 170), (246, 238, 214)), "night": ((26, 30, 60), (48, 58, 104), (86, 104, 160))}
ORDER = ["head", "trunk", "upper", "lower", "hand", "thigh", "shin", "foot", "weapon", "beard", "cape", "hand_f"]
ORDERED = {"cells": ORDER, "heads": 4.0, "cloth": {"beard": "a straw beard", "cape": "a torn cape"}, "weapon": "a bell hammer", "who": "a stout bell smith", "style": "painted", "colours": "", "key": "pink"}


class Sheet:
    """A drawing at twice its size; part() lays a flat shape with its ink line, its shadow side and its light."""

    def __init__(self, w, h):
        self.w, self.h, self.a = w * 2, h * 2, np.zeros((h * 2, w * 2, 4), np.float32)

    def lay(self, mask, colour):
        m = np.asarray(mask, np.float32)[..., None] / 255
        self.a[..., :3] = self.a[..., :3] * (1 - m) + np.array(colour, np.float32) * m
        self.a[..., 3:] = np.maximum(self.a[..., 3:], m * 255)

    def part(self, points, paint, line=5, soft=True):
        im = Image.new("L", (self.w, self.h))
        ImageDraw.Draw(im).polygon([tuple(v * 2) for v in (smooth(points, 12) if soft else np.array(points, float))], fill=255)
        self.lay(im.filter(ImageFilter.MaxFilter(2 * line - 1)), INK)
        m = np.asarray(im)
        moved = lambda x, y: np.roll(np.roll(m, y * 2, 0), x * 2, 1)
        for colour, shape in zip(PAINT[paint], (m, np.minimum(m, moved(-9, -7)), np.minimum(np.minimum(m, moved(-9, -7)), 255 - moved(9, 8)))):
            self.lay(shape, colour)
        return self

    def line(self, points, colour=INK, wide=4):
        im = Image.new("L", (self.w, self.h))
        ImageDraw.Draw(im).line([(x * 2, y * 2) for x, y in points], fill=255, width=wide * 2, joint="curve")
        self.lay(im, colour)
        return self

    def done(self):
        return np.array(Image.fromarray(np.uint8(self.a)).resize((self.w // 2, self.h // 2), Image.LANCZOS))


def limb(x, top, bottom, widths, bend=0):
    """Straight down from (x, top) to (x, bottom); widths: half, from joint to joint; bend: px its middle goes aside."""
    rows = [(x + bend * math.sin(math.pi * i / (len(widths) - 1)), top + (bottom - top) * i / (len(widths) - 1), w) for i, w in enumerate(widths)]
    a, b = widths[0], widths[-1]
    return ([(x - a * 0.6, top - a * 0.8), (x + a * 0.6, top - a * 0.8)] + [(m + w, y) for m, y, w in rows]
            + [(x + b * 0.6, bottom + b * 0.8), (x - b * 0.6, bottom + b * 0.8)] + [(m - w, y) for m, y, w in rows[::-1]])


@lru_cache(4)
def pieces(bend=0):
    head = Sheet(310, 310).part(limb(135, 205, 260, [46, 46, 44]), "skin")
    head.part([(50, 125), (70, 65), (140, 35), (215, 65), (232, 115), (246, 141), (272, 165), (268, 187), (242, 191), (236, 220), (200, 241), (140, 241), (80, 205)], "skin")
    head.part([(34, 135), (44, 65), (110, 17), (190, 19), (242, 67), (246, 109), (160, 117), (130, 155), (94, 201), (50, 191)], "plate")
    head.part([(70, 47), (44, 32), (28, 12), (62, 12), (106, 31)], "bone").line([(160, 115), (246, 109)], INK, 8).line([(206, 139), (234, 135)], INK, 9)
    head.line([(215, 145), (222, 163)], (250, 240, 220), 13).line([(223, 145), (225, 163)], INK, 8).line([(200, 213), (232, 209)], INK, 5)
    trunk = Sheet(310, 330).part([(90, 40), (150, 18), (210, 44), (258, 110), (270, 190), (240, 262), (190, 304), (110, 304), (60, 258), (38, 170), (50, 90)], "moss")
    trunk.part([(44, 196), (150, 214), (268, 196), (262, 236), (150, 254), (52, 236)], "leather", 4).part([(180, 200), (226, 198), (228, 248), (182, 252)], "plate", 4, False)
    trunk.line([(150, 40), (170, 120), (168, 206)])
    upper = Sheet(150, 230).part(limb(75, 60, 170, [40, 46, 42, 38]), "moss").part([(22, 96), (26, 40), (75, 14), (126, 42), (130, 98), (76, 112)], "plate")
    lower = Sheet(140, 210).part(limb(70, 48, 164, [38, 44, 40, 32]), "leather").part([(30, 80), (110, 80), (104, 140), (36, 140)], "plate", 4)
    hand = Sheet(130, 140).part([(38, 30), (66, 16), (94, 30), (112, 66), (108, 108), (70, 126), (30, 110), (22, 66)], "skin").line([(40, 76), (84, 72)]).line([(40, 94), (84, 92)])
    hand.part([(78, 44), (108, 54), (112, 84), (88, 86)], "skin", 4)
    thigh = Sheet(190, 230).part(limb(95, 64, 170, [60, 64, 54, 44]), "night").line([(50, 130), (140, 130)])
    shin = Sheet(200, 210).part(limb(80, 48, 164, [42, 46, 40, 34], bend), "leather").part([(34, 56), (56, 18), (108, 16), (128, 56), (112, 92), (52, 94)], "plate", 4)
    foot = Sheet(230, 120).part([(30, 34), (60, 14), (100, 20), (116, 48), (170, 56), (212, 80), (214, 104), (120, 106), (24, 104), (22, 66)], "rust").line([(24, 100), (212, 100)], INK, 9)
    weapon = Sheet(250, 580).part(limb(125, 120, 530, [13, 13, 13, 14]), "leather", 4).part([(26, 30), (224, 30), (232, 60), (224, 140), (26, 140), (18, 60)], "plate", 6)
    weapon.line([(70, 34), (70, 136)], INK, 5).line([(180, 34), (180, 136)], INK, 5)
    beard = Sheet(170, 260).part([(40, 22), (90, 12), (140, 26), (150, 90), (130, 170), (84, 244), (52, 170), (24, 90)], "straw").line([(70, 60), (76, 190)]).line([(110, 60), (96, 190)])
    cape = Sheet(260, 420).part([(80, 18), (130, 10), (180, 20), (214, 150), (246, 380), (206, 350), (170, 400), (130, 356), (88, 404), (56, 352), (16, 384), (40, 150)], "rust")
    cape.line([(110, 60), (90, 330)], PAINT["rust"][0], 6).line([(150, 60), (168, 330)], PAINT["rust"][0], 6)
    far = Sheet(130, 140).part([(42, 28), (66, 16), (92, 28), (102, 60), (100, 92), (90, 128), (60, 130), (38, 96), (30, 60)], "skin").line([(60, 90), (60, 124)]).line([(76, 90), (78, 124)])
    true = {"head": (head, (135, 262), None), "trunk": (trunk, (150, 250), (150, 40)), "upper": (upper, (75, 60), (75, 170)), "lower": (lower, (70, 48), (70, 164)), "hand": (hand, (66, 40), (66, 84)),
            "thigh": (thigh, (95, 64), (95, 170)), "shin": (shin, (80, 48), (80, 164)), "foot": (foot, (68, 48), None), "weapon": (weapon, (125, 440), (125, 30)),
            "beard": (beard, (88, 26), (84, 236)), "cape": (cape, (130, 26), (130, 392)), "hand_f": (far, (66, 38), (66, 84))}
    return {n: (p.done(), a, b) for n, (p, a, b) in true.items()}


def _photo(hero, extra=lambda im: None):
    im = Image.new("RGBA", hero.size, (255, 0, 255, 255))
    im.alpha_composite(hero)
    extra(im)
    return im.convert("RGB")


def _word(im, text, x, y, high=30):
    """Letters of the plain font of Pillow, made larger: no font file is needed."""
    font = ImageFont.load_default()
    box = [int(v) for v in ImageDraw.Draw(Image.new("L", (1, 1))).textbbox((0, 0), text, font=font)]
    small = Image.new("L", (box[2], box[3]))
    ImageDraw.Draw(small).text((0, 0), text, fill=255, font=font)
    small = small.crop((box[0], box[1], box[2], box[3]))
    size = (round(small.width * high / small.height), high)
    big = small.resize((size[0] * 4, size[1] * 4), Image.BICUBIC).point(lambda v: 255 * (v > 90)).resize(size, Image.LANCZOS)      # clean strokes, as in a real picture
    im.paste((20, 10, 20, 255), (int(x - big.width / 2), int(y)), big)


def sheet(wide=1536, high=2048, labels=False, lines=False, bent=0, touch=False, only=None):
    hero, words = Image.new("RGBA", (wide, high)), []
    for i, n in enumerate(ORDER):
        p = Image.fromarray(pieces(bent)[n][0])
        cx, cy = (i % 4 + 0.5) * wide / 4, (i // 4 + 0.5) * high / 3
        cx += {"upper": 148, "lower": -138}.get(n, 0) if touch else 0
        if only in (None, n):
            hero.alpha_composite(p, (int(cx - p.width / 2), int(cy - p.height / 2)))
            words.append(("%d." % (i + 1) if labels == "numbers" else n.upper(), cx, cy + p.height / 2 + 12))

    def extra(im):
        d = ImageDraw.Draw(im)
        for word in words if labels else ():
            _word(im, *word)
        for i in range(12) if lines == "frames" else ():
            d.rectangle([i % 4 * wide / 4 + 12, i // 4 * high / 3 + 12, (i % 4 + 1) * wide / 4 - 12, (i // 4 + 1) * high / 3 - 12], outline=(250, 250, 250), width=4)
        for i in range(1, 4) if lines is True else ():
            d.line([(wide * i / 4, 0), (wide * i / 4, high)], fill=(30, 10, 30), width=3)
            d.line([(0, high * i / 3), (wide, high * i / 3)], fill=(30, 10, 30), width=3)
    return SimpleNamespace(image=_photo(hero, extra), rgba=np.asarray(hero))


def standing(armn=25, armf=-28, legn=14, legf=-16, hammer=60, cloth=True, size=(1400, 1000)):
    hero, true, joints = Image.new("RGBA", size), pieces(), {}
    down = lambda at, deg, n: (at[0] + math.sin(math.radians(deg)) * n, at[1] + math.cos(math.radians(deg)) * n)

    def put(name, at, deg, dim=1.0):
        rgba, start, _ = true[name]
        big = Image.new("RGBA", (1200, 1200))
        dark = rgba.copy()
        dark[..., :3] = dark[..., :3] * dim
        big.paste(Image.fromarray(dark), (600 - start[0], 600 - start[1]))
        big = big.rotate(deg, Image.BICUBIC)
        x, y = int(at[0]) - 600, int(at[1]) - 600
        hero.alpha_composite(big.crop((max(-x, 0), max(-y, 0), 1200, 1200)), (max(x, 0), max(y, 0)))
    hip, neck = (560, 630), (562, 410)
    for s, arm, leg, dim in (("_f", armf, legf, 0.7), ("_n", armn, legn, 1)):
        hips = (hip[0] + (20 if dim < 1 else -14), hip[1] + 20)
        knee = down(hips, leg, 106)
        ankle = down(knee, leg - 10, 116)
        for n, at, deg in (("thigh", hips, leg), ("foot", ankle, 0), ("shin", knee, leg - 10)):
            put(n, at, deg, dim)
        shoulder = (neck[0] + (30 if dim < 1 else -20), neck[1] + 50)
        elbow = down(shoulder, arm, 110)
        wrist = down(elbow, arm + 13, 116)
        joints.update({k + s: [float(c) for c in v] for k, v in (("hip", hips), ("knee", knee), ("ankle", ankle), ("shoulder", shoulder), ("elbow", elbow), ("wrist", wrist))})
        arm_of = lambda: [put(n, at, deg, dim) for n, at, deg in (("upper", shoulder, arm), ("lower", elbow, arm + 13), ("hand" if dim == 1 else "hand_f", wrist, arm + 13))]
        if dim < 1:
            arm_of()
    if cloth:
        put("cape", (neck[0] - 60, neck[1] + 20), -14)
    put("trunk", hip, 0)
    put("head", (neck[0], neck[1] + 16), 0)
    if cloth:
        put("beard", (neck[0] + 70, neck[1] - 46), 6)
        joints.update(cape_from=[neck[0] - 60, neck[1] + 30], cape_to=list(down((neck[0] - 60, neck[1] + 20), -14, 370)), beard_from=[neck[0] + 70, neck[1] - 46],
                      beard_to=list(down((neck[0] + 70, neck[1] - 46), 6, 206)))
    fist = down(wrist, armn + 13, 44)
    put("weapon", fist, hammer - 180)
    arm_of()
    joints.update(hip=list(hip), neck=[neck[0], neck[1] + 10], crown=[neck[0] - 4, neck[1] - 232], grip=list(fist), tip=list(down(fist, hammer, 410)), faces="right")
    return SimpleNamespace(image=_photo(hero), rgba=np.asarray(hero), joints=joints)


if __name__ == "__main__":
    for name, s in (("clean", sheet()), ("labels", sheet(labels=True)), ("lines", sheet(lines=True)), ("bent", sheet(bent=34)), ("touch", sheet(touch=True)), ("whole", standing())):
        s.image.save(os.path.join(sys.argv[1], name + ".png"))
