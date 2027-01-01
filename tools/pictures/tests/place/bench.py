"""The bench of place.py: paints the sample order (ford_more.py), makes a place of it and shows what the tool is worth.

    python3 bench.py <folder>      <folder>/ford is the place; before_after.png, look.jpg and look_pixel.png are written beside this file

before_after.png, above: the pictures as they come, put beside themselves, as one would do without the tool. Below: joined, matched, hazed. Three screens wide.
look_pixel.png: the same place at 270 lines in 48 colours, each px twice as large.
"""
import os
import resource
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", ".."), HERE]
import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402

import ford_more as ford  # noqa: E402
import pic_key  # noqa: E402
import place  # noqa: E402
import plc_look  # noqa: E402
import plc_order  # noqa: E402
import plc_pack  # noqa: E402
import plc_pixel  # noqa: E402

WHAT = "a river ford between old willows, late summer evening, a broken bridge"
THINGS = "old willow, mossy boulder, two small rocks, tall reeds, fallen log, way stone, fern, broken jetty"


def main(folder):
    at, o = os.path.join(folder, "ford"), plc_order.order(WHAT, "left", props=THINGS)
    plc_order.more_things(o, ford.MORE)
    o["set"] = {"flowers.tall": 0.95}
    place.keep(o, at)
    for name in ford.ALL:
        path = os.path.join(at, "raw", name + ".png")
        if not os.path.isfile(path):
            ford.paint(name).save(path)
    start = time.process_time()
    pack = plc_pack.make(at, o)
    made = time.process_time()
    size = plc_pack.write(pack, at)
    im = plc_look.look(pack)
    im.save(os.path.join(at, "look.jpg"), quality=90)
    im.save(os.path.join(HERE, "look.jpg"), quality=86)
    print("make %.1f s, write and look %.1f s, %.1f MB, %d MB of memory" % (made - start, time.process_time() - made, size / 1e6, resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1024))
    for t in pack.told:
        print(" ", *t)
    raw = lambda n: Image.open(os.path.join(at, "raw", n + ".png"))
    old = plc_look.old_way([np.asarray(raw("sky").convert("RGBA"))] + [pic_key.clear_key(raw(n)).rgba for n in ("far", "middle", "trees", "near")], 0.42)
    small = plc_look.look(plc_pixel.shrunk(pack, 270, 48), 1)
    small.resize((small.width * 2, small.height * 2), Image.NEAREST).quantize(64, dither=Image.Dither.NONE).save(os.path.join(HERE, "look_pixel.png"), optimize=True)
    pack.json["ground"], pack.json["props"] = {}, []
    new = plc_look.look(pack, 0.42)
    both = Image.new("RGB", (old.width, old.height * 2 + 14), (24, 22, 30))
    both.paste(old, (0, 0))
    both.paste(new, (0, old.height + 14))
    both.quantize(256, dither=Image.Dither.FLOYDSTEINBERG).save(os.path.join(HERE, "before_after.png"), optimize=True)


if __name__ == "__main__":
    main(sys.argv[1])
