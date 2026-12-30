"""Clay to GLB: solid pieces with one colour each, in groups that turn round a pivot. x right, y ahead, z up, metres. Alpha 0 = lights by itself."""
import sys, json, struct, math, os
HERE = os.path.dirname(os.path.abspath(__file__)); ART = os.path.join(HERE, '../../art/')
sys.path.insert(0, os.path.join(HERE, '../pictures/figure'))      # clay.py of the studio, copied into every game
import numpy as np
from clay import ball, bone, box, melt, carve, way, grid, skin
V = np.array
def lin(h): c = V([int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]); return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
def noise(q, f, seed=0):
    r = np.random.default_rng(seed); o = 0
    for i in range(5): k = r.normal(size=3); k = k / np.linalg.norm(k) * f * (.7 + .25 * i); o = o + np.sin(q @ k + r.uniform(0, 6.28)) / (1 + .3 * i)
    return o / 3
def rot(q, axis, deg, at=(0, 0, 0)):
    a = math.radians(deg); c, s = math.cos(a), math.sin(a); M = {'x': [[1, 0, 0], [0, c, -s], [0, s, c]], 'y': [[c, 0, s], [0, 1, 0], [-s, 0, c]], 'z': [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[axis]; return (q - V(at, float)) @ V(M) + V(at, float)
class Doll:
    def __init__(s): s.groups = {}; s.order = []
    def group(s, name, pivot=(0, 0, 0)): s.now = name; s.groups[name] = [V(pivot, float), []]; s.order.append(name); return s
    def add(s, colour, low, high, f, step=.024, glow=False, paint=None):
        """paint(points) -> list of (mask, colour): a pattern on the piece"""
        s.groups[s.now][1].append((colour, V(low, float), V(high, float), f, step, glow, paint)); return s
    def ball(s, colour, c, r, step=.024, glow=False, paint=None): c = V(c, float); r = np.broadcast_to(V(r, float), 3); return s.add(colour, c - r - .05, c + r + .05, lambda q: ball(q, c, r), step, glow, paint)
    def limb(s, colour, a, b, ra, rb, step=.024, glow=False, paint=None): a, b = V(a, float), V(b, float); m = max(ra, rb) + .05; return s.add(colour, np.minimum(a, b) - m, np.maximum(a, b) + m, lambda q: bone(q, a, b, ra, rb), step, glow, paint)
    def box(s, colour, c, half, r=.02, step=.024, glow=False, turn=None, paint=None):
        c, half = V(c, float), V(half, float); m = (np.linalg.norm(half) if turn else half) + .05; return s.add(colour, c - m, c + m, lambda q: box(rot(q, turn[0], turn[1], c) if turn else q, c, half, r), step, glow, paint)
    def save(s, path, shade=1.0, reach=(.06, .14, .30)):
        every = [p[3] for g in s.order for p in s.groups[g][1]]; bounds = [(p[1], p[2]) for g in s.order for p in s.groups[g][1]]
        meshes = []; blob = b''; acc = []; views = []; nodes = []
        def put(a, kind, typ, target):
            nonlocal blob
            blob += b'\0' * (-len(blob) % 4); views.append(dict(buffer=0, byteOffset=len(blob), byteLength=a.nbytes, target=target, **({'byteStride': 4} if kind == 5120 else {}))); x = dict(bufferView=len(views) - 1, componentType=kind, count=len(a), type=typ, **({'normalized': True} if kind in (5120, 5123) and typ != 'SCALAR' else {}))
            if kind == 5126: x.update(min=a.min(0).tolist(), max=a.max(0).tolist())
            blob += a.tobytes(); acc.append(x); return len(acc) - 1
        total = 0
        for g in s.order:
            piv, pieces = s.groups[g]; P, N, C, F = [], [], [], []; n0 = 0
            for colour, lo, hi, f, step, glow, paint in pieces:
                axes, q = grid(lo, hi, step); d = f(q)
                if not (d < 0).any(): print('empty', g, colour); continue
                p, fc = skin(d, axes); fc = V(fc); e = step * .5
                def slope(p): return np.stack([f(p + V(u) * e) - f(p - V(u) * e) for u in ((1, 0, 0), (0, 1, 0), (0, 0, 1))], -1) / (2 * e)
                for _ in range(3): k = slope(p); p = p - np.clip(f(p), -step, step)[:, None] * k / np.maximum((k * k).sum(-1, keepdims=True), .25)
                n = slope(p); n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)
                ao = np.zeros(len(p))
                for h, w in zip(reach, (.45, .35, .30)):
                    t = p + n * h; m = np.full(len(p), 9.0)
                    for o, (l, u) in zip(every, bounds):
                        near = ((t > l - h) & (t < u + h)).all(-1)
                        if near.any(): m[near] = np.minimum(m[near], o(t[near]))
                    ao += w * np.clip(1 - m / h, 0, 1.2)
                ao = np.clip(1 - .85 * shade * ao, .18, 1); c = np.tile(lin(colour), (len(p), 1)); lit = np.full(len(p), 0.0 if glow else 1.0)
                if paint:
                    for mask, col in paint(p): c[mask] = lin(col)
                if not glow: c = c * ao[:, None] * (.94 + .06 * np.clip(noise(p, 9, 3), -1, 1))[:, None]
                tri = np.concatenate([fc[:, [0, 1, 2]], fc[:, [0, 2, 3]]]); cr = np.cross(p[tri[:, 1]] - p[tri[:, 0]], p[tri[:, 2]] - p[tri[:, 0]])
                if (cr * n[tri[:, 0]]).sum() < 0: tri = tri[:, ::-1]
                P.append(p - piv); N.append(n); C.append(np.concatenate([c, lit[:, None]], 1)); F.append(tri + n0); n0 += len(p)
            go = lambda a: np.stack([a[:, 0], a[:, 2], -a[:, 1]], -1).astype(np.float32); P, N, C, F = (np.concatenate(k) for k in (P, N, C, F)); total += len(P)
            at = dict(POSITION=put(go(P), 5126, 'VEC3', 34962), NORMAL=put(np.pad(np.round(go(N) * 127).astype(np.int8), ((0, 0), (0, 1))), 5120, 'VEC3', 34962), COLOR_0=put(np.clip(C * 65535, 0, 65535).astype(np.uint16), 5123, 'VEC4', 34962))
            meshes.append(dict(name=g, primitives=[dict(attributes=at, indices=put(F.ravel().astype(np.uint16), 5123, 'SCALAR', 34963) if len(P) < 65536 else put(F.ravel().astype(np.uint32), 5125, 'SCALAR', 34963))])); nodes.append(dict(name=g, mesh=len(meshes) - 1, translation=[float(piv[0]), float(piv[2]), float(-piv[1])]))
        blob += b'\0' * (-len(blob) % 4); j = json.dumps(dict(asset=dict(version='2.0'), extensionsUsed=['KHR_mesh_quantization'], scene=0, scenes=[dict(nodes=list(range(len(nodes))))], nodes=nodes, meshes=meshes, accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(blob))])).encode(); j += b' ' * (-len(j) % 4)
        open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(j) + len(blob)) + struct.pack('<II', len(j), 0x4E4F534A) + j + struct.pack('<II', len(blob), 0x004E4942) + blob); print(path, total, 'points')
