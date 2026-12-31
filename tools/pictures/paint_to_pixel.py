#!/usr/bin/env python3
"""Painted pictures -> pixel art, all in one scale and one palette (chapter 47).
    python3 tools/pictures/paint_to_pixel.py out.png --tall 96 --colours 24 idle.png run_1.png run_2.png
The pictures are PNG with a see-through ground, taken by the same camera (tall is measured on the first). Writes them side by side, small, one px is one px;
--show 6 blows it up by a whole number, to look at. Needs numpy, scipy, Pillow."""
import argparse
import numpy as np
from PIL import Image
from scipy import ndimage

# Oklab: a space of colours that fits the eye
TO_CONES = np.array([[.4122214708, .5363325363, .0514459929], [.2119034982, .6806995451, .1073969566], [.0883024619, .2817188376, .6299787005]])
TO_LAB = np.array([[.2104542553, .7936177850, -.0040720468], [1.9779984951, -2.4285922050, .4505937099], [.0259040371, .7827717662, -.8086757660]])
COLOUR_COUNTS = np.array([1.0, 1.9, 1.9])     # a wrong colour is worse than a wrong lightness
RARE = 0.22                                    # how much more a rare colour counts (eyes, buckles): 0 not at all, 1 fully
FULL = 0.45                                    # a pixel is there when so much of its place is covered
LONELY = 2                                     # specks smaller than this go


def lab(rgb):
    c = np.where(rgb <= .04045, rgb / 12.92, ((rgb + .055) / 1.055) ** 2.4)
    return np.cbrt(c @ TO_CONES.T) @ TO_LAB.T


def rgb(l):
    c = np.clip(((l @ np.linalg.inv(TO_LAB).T) ** 3) @ np.linalg.inv(TO_CONES).T, 0, 1)
    return np.where(c <= .0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - .055)


def palette(points, n, seed=3):
    """The n colours that stand for all points best (k-means; the first ones far from each other)."""
    dice = np.random.default_rng(seed)
    out = [points[dice.integers(len(points))]]
    for _ in range(n - 1):
        far = np.min([((points - p) ** 2).sum(1) for p in out], 0)
        if far.sum() <= 0:                      # the pictures have fewer colours than that
            break
        out.append(points[dice.choice(len(points), p=far / far.sum())])
    out = np.array(out)
    for _ in range(25):
        near = ((points[:, None] - out[None]) ** 2).sum(2).argmin(1)
        for i in range(len(out)):
            if (near == i).any():
                out[i] = points[near == i].mean(0)
    return out


def small(pic, step, colours):
    n = len(colours)
    high, wide = int(pic.shape[0] / step), int(pic.shape[1] / step)
    points = lab(pic[..., :3]) * COLOUR_COUNTS
    which = np.zeros(pic.shape[:2], int)
    for y in range(0, pic.shape[0], 100):
        which[y:y + 100] = ((points[y:y + 100, :, None] - colours) ** 2).sum(3).argmin(2)
    counts = 1 / np.maximum(np.bincount(which[pic[..., 3] > .9], minlength=n), 1) ** RARE
    out = np.full((high, wide), -1)
    for y in range(high):                       # one pixel, one vote: the colour that covers most of its place, never a mixture
        for x in range(wide):
            at = np.s_[int(y * step):int((y + 1) * step), int(x * step):int((x + 1) * step)]
            there = pic[..., 3][at] > .5
            if there.mean() > FULL:
                out[y, x] = (np.bincount(which[at][there], minlength=n) * counts).argmax()
    for i in range(n):                          # lonely specks take the colour round them
        marks, many = ndimage.label(out == i)
        for j, size in enumerate(ndimage.sum(out == i, marks, range(1, many + 1)), 1):
            if size < LONELY:
                y, x = np.argwhere(marks == j)[0]
                near = out[max(y - 1, 0):y + 2, max(x - 1, 0):x + 2].ravel()
                near = near[(near >= 0) & (near != i)]
                if len(near) > 4:
                    out[y, x] = np.bincount(near).argmax()
    own = colours / COLOUR_COUNTS
    full = np.zeros((high, wide, 4))
    on = out >= 0
    full[on, :3], full[on, 3] = rgb(own)[out[on]], 1
    edge = ndimage.binary_dilation(on) & ~on    # the line round it: the colour beside it, very dark
    place = ndimage.distance_transform_edt(~on, return_indices=True)[1]
    line = own[np.maximum(out, 0)][place[0], place[1]] * [0, .55, .55] + [.24, 0, 0]
    full[edge, :3], full[edge, 3] = rgb(line[edge]), 1
    return full


def main():
    words = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    words.add_argument("out")
    words.add_argument("pictures", nargs="+")
    words.add_argument("--tall", type=int, default=96, help="px the figure on the first picture is high")
    words.add_argument("--colours", type=int, default=24)
    words.add_argument("--show", type=int, default=1, help="blow up by this whole number")
    w = words.parse_args()
    pics = [np.asarray(Image.open(f).convert("RGBA")).astype(float) / 255 for f in w.pictures]
    rows = np.where((pics[0][..., 3] > .5).any(1))[0]
    if not len(rows):
        raise SystemExit("the first picture is empty")
    step = (rows[-1] - rows[0] + 1) / w.tall
    every = np.concatenate([lab(p[..., :3][p[..., 3] > .9])[::37] for p in pics]) * COLOUR_COUNTS
    colours = palette(every, w.colours)         # one palette for all pictures, or the colours flicker
    done = [small(p, step, colours) for p in pics]
    sheet = np.zeros((max(d.shape[0] for d in done), sum(d.shape[1] for d in done), 4))
    x = 0
    for d in done:
        sheet[:d.shape[0], x:x + d.shape[1]] = d
        x += d.shape[1]
    img = Image.fromarray((sheet * 255).round().astype(np.uint8), "RGBA")
    img.resize((img.width * w.show, img.height * w.show), Image.NEAREST).save(w.out)
    print("%s: %d pictures of %d x %d px, %d colours" % (w.out, len(done), done[0].shape[1], done[0].shape[0], w.colours))


if __name__ == "__main__":
    main()
