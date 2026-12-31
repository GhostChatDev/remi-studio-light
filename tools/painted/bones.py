"""Bones for tools/painted: a pose says where a foot stands and the knee follows, and loose things swing a moment behind the body.
A pose is {joint: (x, y, z) degrees, 'hips+': (x, y, z) metres, 'toe_l' and 'toe_r': (z, height, heel)}: where the ball of that foot is (metres) and how far
the heel is up (degrees). bake() works out the turns of the legs and of the loose chains for every step of a move."""
import math
import numpy as np
from glb import turn

STEP = 1 / 30
BALL = np.array([0, -.065, .17])                             # from the ankle to the ball of the foot, on which he turns


def mat(q):
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def quat(m):
    """A turn as a matrix -> quaternion."""
    k = np.array([[m[0, 0] - m[1, 1] - m[2, 2], 0, 0, 0], [m[0, 1] + m[1, 0], m[1, 1] - m[0, 0] - m[2, 2], 0, 0], [m[0, 2] + m[2, 0], m[1, 2] + m[2, 1], m[2, 2] - m[0, 0] - m[1, 1], 0], [m[2, 1] - m[1, 2], m[0, 2] - m[2, 0], m[1, 0] - m[0, 1], np.trace(m)]])
    return np.linalg.eigh(k)[1][:, -1]


def unit(v): return v / (np.linalg.norm(v) + 1e-12)


def frame(along, side):
    """Three axes: along a bone, and as near to `side` as can be."""
    a = unit(along); s = unit(side - a * (side @ a)); return np.stack([a, s, np.cross(a, s)], 1)


def between(a, b):
    """The shortest turn from direction a to direction b."""
    a, b = unit(a), unit(b); return unit(np.append(np.cross(a, b), 1 + a @ b))


def world(body, pose):
    """Where every joint is and how it is turned: the hips first, everything hangs from them."""
    at, how = {}, {}
    for n in body.names:                                     # a parent always stands before its children
        up = body.parent[n]; r = pose.get(n, (0, 0, 0)); r = mat(r if len(r) == 4 else turn(*r)); move = np.array(pose.get(n + '+', (0, 0, 0)), float)
        at[n] = (at[up] + how[up] @ (body.at[n] - body.at[up] + move)) if up else body.at[n] + move; how[n] = how[up] @ r if up else r
    return at, how


def stand(body, pose):
    """The foot is placed first; how far hip and knee bend follows from it."""
    at, how = world(body, pose); out = dict(pose); hips = how['hips']
    for s in 'lr':
        if 'toe_' + s not in pose: continue
        z, high, heel = pose['toe_' + s]; leg, shin, foot = (n + s for n in ('leg_', 'shin_', 'foot_')); flat = mat(turn(heel, 0, 0))
        ankle = body.at[foot] + BALL + (0, high, z) - flat @ BALL; one, two = body.at[shin] - body.at[leg], body.at[foot] - body.at[shin]; a, b = np.linalg.norm(one), np.linalg.norm(two)
        way = ankle - at[leg]; far = min(np.linalg.norm(way), (a + b) * .998); way = unit(way); ahead = hips[:, 2] - way * (hips[:, 2] @ way); ahead = unit(ahead)
        up = (a * a - b * b + far * far) / (2 * far); knee = way * up + ahead * math.sqrt(max(a * a - up * up, 0)); side = np.cross(way, ahead) * -1; side = side if side @ hips[:, 0] > 0 else -side; x = np.array([1.0, 0, 0])
        thigh = frame(knee, side) @ frame(one, x).T; calf = frame(way * far - knee, side) @ frame(two, x).T
        out[leg], out[shin], out[foot] = quat(hips.T @ thigh), quat(thigh.T @ calf), quat(calf.T @ flat)
    return out


def swing(body, poses, chain, end, loop, wind, stiff=(190, 120, 80, 60), slow=11.0, keep_out=()):
    """A chain of small bones. Each point is pulled to its place behind the one before it, but it is heavy and comes later; wind pushes it (metres a second, twice)."""
    rest = [body.at[n] for n in chain] + [np.array(end, float)]; long = [np.linalg.norm(rest[i + 1] - rest[i]) for i in range(len(chain))]; up = body.parent[chain[0]]
    where = [world(body, p) for p in poses]; n = len(poses); start = lambda i: (where[i][0][up], where[i][1][up])
    o, r = start(0); at = [o + r @ (q - body.at[up]) for q in rest]; speed = [np.zeros(3) for _ in at]; out = [dict(p) for p in poses]
    rounds = [i for _ in range(4) for i in range(n - 1)] + [n - 1] if loop else [0] * 45 + list(range(n)); old = start(rounds[0])
    for i in rounds:
        new = start(i)
        for k in range(1, 7):
            o = old[0] + (new[0] - old[0]) * k / 6; r = new[1] if k > 3 else old[1]; at[0] = o + r @ (rest[0] - body.at[up]); dt = STEP / 6; turned = r
            for j in range(len(chain)):
                aim = at[j] + r @ (rest[j + 1] - rest[j]); speed[j + 1] += ((aim - at[j + 1]) * stiff[j] - speed[j + 1] * slow + np.array([0, -2.2, 0]) + wind) * dt; p = at[j + 1] + speed[j + 1] * dt
                for ball, wide in keep_out:                  # he has a back and a head: the cloth lies on them, not in them
                    c = o + r @ (np.array(ball) - body.at[up]); d = p - c; p = c + unit(d) * max(np.linalg.norm(d), wide)
                p[1] = min(p[1], at[0][1] + .05)             # a scarf streams out behind, it does not stand up over his collar
                p = at[j] + unit(p - at[j]) * long[j]; speed[j + 1] = (p - at[j + 1]) / dt; at[j + 1] = p; turned = mat(between(turned @ (rest[j + 1] - rest[j]), p - at[j])) @ turned
        r = new[1]
        for j, name in enumerate(chain):
            q = between(r @ (rest[j + 1] - rest[j]), at[j + 1] - at[j]); m = mat(q) @ r; out[i][name] = quat(r.T @ m); r = m
        old = new
    if loop:                                                 # the end flows into the start
        for name in chain: out[0][name] = out[-1][name]
    return out


def bake(body, long, pose, loop=False, wind=(0, 0, 0), chains=()):
    """A move, 30 times a second: poses by numbers -> poses with the legs and the loose things worked out. chains: [(joints, end, [(ball, how wide) to keep out of])]."""
    n = max(2, round(long / STEP)); poses = [stand(body, pose(i / n)) for i in range(n + 1)]
    for joints, end, keep in chains: poses = swing(body, poses, joints, end, loop, np.array(wind, float), keep_out=keep)
    return poses
