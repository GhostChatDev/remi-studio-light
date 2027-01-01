"""Spoils good pictures in the ways picture makers do. For the tests, and to see what is left of a place made from bad pictures.

    faults.wrong_end(im)  other_side(im)  small(im)  soft(im)  framed(im)  lettered(im)  touching(props)  uneven(im)
"""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

import brush as b


def _a(im):
    return np.asarray(im.convert("RGB"), np.float32)


def _im(a):
    return Image.fromarray(np.uint8(np.clip(a + 0.5, 0, 255)))


def wrong_end(im, down=46, light=26):
    """The right end stands lower than the left one, and is darker: the land does not go on."""
    a = _a(im)
    h, w = a.shape[:2]
    by = np.rint(np.linspace(0, 1, w) ** 2 * down).astype(int)
    out = a[np.clip(np.arange(h)[:, None] - by[None], 0, h - 1), np.arange(w)[None]]
    key = (out[..., 0] > 200) & (out[..., 1] < 60) & (out[..., 2] > 200)
    return _im(np.where(key[..., None], out, out - np.linspace(0, light, w)[None, :, None]))


def other_side(im):
    return im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)


def small(im, size=(1344, 768)):
    return im.resize(size, Image.LANCZOS)


def soft(im, r=1.6):
    """Edges that melt into the ground colour, and the dirt of a JPEG."""
    import io
    out = io.BytesIO()
    im.convert("RGB").filter(ImageFilter.GaussianBlur(r)).save(out, "JPEG", quality=72)
    return Image.open(out).convert("RGB")


def framed(im, wide=14, colour=(238, 232, 220)):
    out = im.convert("RGB").copy()
    d = ImageDraw.Draw(out)
    d.rectangle([0, 0, out.width - 1, out.height - 1], outline=colour, width=wide)
    d.rectangle([wide, wide, out.width - 1 - wide, out.height - 1 - wide], outline=(40, 34, 38), width=3)
    return out


def lettered(im, at=(0.74, 0.90), colour=(250, 244, 230), words="M. Halden 26"):
    out = im.convert("RGB").copy()
    d = ImageDraw.Draw(out)
    x = out.width * at[0]
    for c in words:                                                       # with gaps, as a hand writes
        box = d.textbbox((0, 0), c, font_size=out.height // 26)
        d.text((x, out.height * at[1]), c, fill=colour, font_size=out.height // 26)
        x += box[2] + (4 if c != " " else 14)
    return out


def touching(props):
    """The first and the second thing stand so near that they hang on each other."""
    a = _a(props)
    h, w = a.shape[0] // 2, a.shape[1] // 4
    key = lambda p: (p[..., 0] > 200) & (p[..., 1] < 60) & (p[..., 2] > 200)
    one, two = a[:h, :w].copy(), a[:h, w:2 * w].copy()
    right, left = np.nonzero(~key(one).all(0))[0].max(), np.nonzero(~key(two).all(0))[0].min()
    a[:h, :2 * w] = (255, 0, 255)
    for part, x in ((one, w - right + 6), (two, w - left - 6)):                    # both to the middle, 12 px into each other
        x0, x1 = max(x, 0), min(x + w, 2 * w)
        part = part[:, x0 - x:x1 - x]
        a[:h, x0:x1] = np.where(key(part)[..., None], a[:h, x0:x1], part)
    return _im(a)


def uneven(im, seed=2):
    """The ground colour is no flat one: brighter here, darker there, a little noise in it."""
    a, rng = _a(im), np.random.default_rng(seed)
    h, w = a.shape[:2]
    much = (b.noise((h, w), 700, rng, 2) - 0.5) * 70 + rng.normal(0, 3, (h, w))
    share = np.clip((np.minimum(a[..., 0], a[..., 2]) - a[..., 1]) / 255, 0, 1)
    return _im(a + (much * share)[..., None] * np.array([1.0, 0.25, 0.9]))
