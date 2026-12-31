"""Round shapes with a skin that is unfolded flat, and bones in them: what tools/painted/make.py builds a body of. Metres, y up, he looks to +z."""
import numpy as np


class Body:
    """Gathers corners, skin places (uv) and the bones that move each corner."""

    def __init__(self, joints):
        self.names = [j[0] for j in joints]
        self.parent = {j[0]: j[1] for j in joints}
        self.at = {j[0]: np.array(j[2], float) for j in joints}
        self.p, self.n, self.uv, self.j, self.w, self.f = [], [], [], [], [], []
        self.cells = {}
        self.count = 0

    def tube(self, name, path, radii, bones, cell, round_=20, along=14, flat=1.0, open_=False):
        """A soft tube through `path`, so thick as `radii`; bones: [(name, from, to)], the share of the way each one holds, blended where they meet.
        cell: x, y, w, h of its flat skin in the picture, 0 to 1. The seam is at his back; u 0.5 is what he shows to the front."""
        path, radii = np.array(path, float), np.array(radii, float)
        t = np.linspace(0, 1, along + 1)
        if not open_: t = 0.5 - 0.5 * np.cos(np.pi * t)                                    # closer together at the round ends
        k = np.linspace(0, 1, len(path))
        mid = np.stack([np.interp(t, k, path[:, i]) for i in range(3)], 1)
        for _ in range(2): mid[1:-1] = (mid[:-2] + 2 * mid[1:-1] + mid[2:]) / 4
        thick = np.interp(t, k, radii)
        way = np.gradient(mid, axis=0); way /= np.linalg.norm(way, axis=1)[:, None] + 1e-9
        rows = []
        for i in range(along + 1):
            front = np.array([0, 0, 1.0]) - way[i] * way[i][2]
            if np.linalg.norm(front) < 0.2: front = np.array([0, 1.0, 0]) - way[i] * way[i][1]
            front /= np.linalg.norm(front); side = np.cross(front, way[i])
            a = np.linspace(-np.pi, np.pi, round_ + 1)
            rows.append(mid[i] + thick[i] * (np.cos(a)[:, None] * front * flat + np.sin(a)[:, None] * side))
        self._grid(name, np.array(rows), t, bones, cell)

    def ball(self, name, at, size, bone, cell, round_=28, along=18):
        """A ball or an egg; its poles are above and below."""
        v = np.linspace(0, np.pi, along + 1); a = np.linspace(-np.pi, np.pi, round_ + 1); at, size = np.array(at, float), np.array(size, float)
        rows = np.array([[at + size * np.array([np.sin(b) * np.sin(q), np.cos(b), np.cos(q) * np.sin(b)]) for q in a] for b in v])
        self._grid(name, rows, np.linspace(0, 1, along + 1), [(bone, 0, 1)], cell)

    def _grid(self, name, rows, t, bones, cell):
        h, w = rows.shape[:2]
        du = np.roll(rows[:, :-1], -1, 1) - np.roll(rows[:, :-1], 1, 1); du = np.concatenate([du, du[:, :1]], 1)
        dv = np.gradient(rows, axis=0); n = np.cross(dv, du); long = np.linalg.norm(n, axis=2)
        for i in range(h):                                                                  # at a pole it looks along the way
            if long[i].max() < 1e-7: n[i] = n[1 if i == 0 else h - 2].mean(0)
        n /= np.linalg.norm(n, axis=2)[..., None] + 1e-12
        if ((rows - rows.mean((0, 1))) * n).sum() < 0: n = -n
        x, y, cw, ch = cell; self.cells[name] = cell; pad = 0.004
        for i in range(h):
            held = {}
            for bone, a, b in bones:
                soft = 0.14; held[bone] = np.clip((t[i] - a) / soft + 0.5, 0, 1) * np.clip((b - t[i]) / soft + 0.5, 0, 1) if len(bones) > 1 else 1.0
                if a <= 0 and t[i] < (b - soft): held[bone] = 1.0
                if b >= 1 and t[i] > (a + soft): held[bone] = 1.0
            best = sorted(held.items(), key=lambda q: -q[1])[:4]; s = sum(q[1] for q in best) or 1
            for q in range(w):
                self.p.append(rows[i, q]); self.n.append(n[i, q]); self.uv.append((x + pad + (cw - 2 * pad) * q / (w - 1), y + pad + (ch - 2 * pad) * i / (h - 1)))
                self.j.append([self.names.index(b[0]) for b in best] + [0] * (4 - len(best))); self.w.append([b[1] / s for b in best] + [0] * (4 - len(best)))
        c = self.count
        for i in range(h - 1):
            for q in range(w - 1):
                a, b, d, e = c + i * w + q, c + i * w + q + 1, c + (i + 1) * w + q, c + (i + 1) * w + q + 1
                for tri in ((a, d, b), (b, d, e)):
                    P = [self.p[k] for k in tri]; out = np.cross(P[1] - P[0], P[2] - P[0])
                    if np.linalg.norm(out) > 1e-12: self.f.append(tri if out @ (self.n[tri[0]] + self.n[tri[1]] + self.n[tri[2]]) > 0 else (tri[0], tri[2], tri[1]))
        self.count += h * w
