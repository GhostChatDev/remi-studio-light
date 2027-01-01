#!/usr/bin/env python3
"""Packs a web template once more, tighter: the same files, letter for letter, about 4 percent less. A few minutes; needs `pip install zopfli`.
     python3 tools/engine/repack.py tools/web/web_2d.zip tools/web/web_3d.zip
Every file is read back and compared before the old zip goes; size and sum in the .json beside it are written anew."""
import hashlib, os, re, struct, sys, zipfile

import zopfli.zlib


def tighter(path):
    old, was = open(path, "rb").read(), zipfile.ZipFile(path)
    out, index, count = bytearray(), bytearray(), 0
    for i in was.infolist():
        data, at = was.read(i), i.header_offset
        name_long, extra = struct.unpack("<HH", old[at + 26:at + 30])
        body, how = old[at + 30 + name_long + extra:][:i.compress_size], i.compress_type
        small = zopfli.zlib.compress(data, numiterations=15 if len(data) > 1e6 else 50)[2:-4] if data else b""      # without the head and the sum of zlib
        if data and len(small) < len(body):
            body, how = small, 8
        d, name = i.date_time, i.filename.encode()
        head = struct.pack("<HHHHIIIHH", 0, how, d[3] << 11 | d[4] << 5 | d[5] // 2, d[0] - 1980 << 9 | d[1] << 5 | d[2], i.CRC, len(body), len(data), len(name), 0)
        index += struct.pack("<IHH", 0x02014B50, i.create_system << 8 | i.create_version, 20) + head + struct.pack("<HHHII", 0, 0, i.internal_attr, i.external_attr, len(out)) + name
        out += struct.pack("<IH", 0x04034B50, 20) + head + name + body
        count += 1
    out += index + struct.pack("<IHHHHIIH", 0x06054B50, 0, 0, count, count, len(index), len(out), 0)
    with open(path + ".new", "wb") as f:
        f.write(out)
    now = zipfile.ZipFile(path + ".new")
    assert now.testzip() is None and now.namelist() == was.namelist() and all(now.read(n) == was.read(n) for n in was.namelist())
    os.replace(path + ".new", path)
    about = os.path.splitext(path)[0] + ".json"
    if os.path.exists(about):
        text = open(about).read()
        text = re.sub(r'("zip": \{\s*"file": "[^"]*",\s*"bytes": )\d+', lambda m: m[1] + str(len(out)), text)
        open(about, "w").write(re.sub(r'"sha256": "[0-9a-f]{64}"', '"sha256": "%s"' % hashlib.sha256(out).hexdigest(), text))
    print("%s  %.2f -> %.2f MB" % (path, len(old) / 1e6, len(out) / 1e6))


for zip_ in sys.argv[1:]:
    tighter(zip_)
