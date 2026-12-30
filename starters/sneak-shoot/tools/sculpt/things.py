from clayglb import *
OUT = ART
K = dict(house=1.7, tank=1.5, crate=1.5, barrel=1.5, ship=1.25, pump=1.3, fire=1.2)
def one(name):
    d = Doll(); add = d.add; k = K.get(name, 1.0); d.add = lambda c, lo, hi, f, step=.024, *a, **b: add(c, lo, hi, f, step * k, *a, **b); d.group('all'); d.file = name; return d
def rock(name, s, w, h):
    """A piece of cliff: straight broken sides in layers, a flat top with a pale crust."""
    d = one(name); r = np.random.default_rng(s); parts = [(V([r.uniform(-.40, .40) * w, r.uniform(-.40, .40) * w]), r.uniform(.45, .68) * w, r.uniform(.62, 1.0) * h, r.uniform(0, 1.2)) for _ in range(5)]
    def f(q):
        o = 9.0; ledge = .055 * w * np.sign(np.sin(q[..., 2] * 4.4 + s)) * np.abs(np.sin(q[..., 2] * 4.4 + s)) ** .5; side = .05 * noise(q * [1, 1, .35], 4.5, s)
        for c, a, t, turn in parts:
            x, y = q[..., 0] - c[0], q[..., 1] - c[1]; m = np.full(x.shape, -9.0)
            for k in range(6): u = turn + k * 1.0472 + .25 * math.sin(k * 5 + s); m = np.maximum(m, x * math.cos(u) + y * math.sin(u) - a * (.86 + .14 * math.sin(k * 3.1 + s)))
            o = np.minimum(o, np.maximum(m + .09 * q[..., 2] + ledge + side, q[..., 2] - t - .03 * noise(q, 3, s)))
        return o * .8
    top = lambda p: min((0, ))
    def paint(p):
        z = p[:, 2]; g = [(f(p + V([0, 0, .16])) > .06, '#eeb07a')]; return [(np.sin(z * 5.2 + .5 * noise(p, 1.2, s)) > .35, '#c06a44'), (np.sin(z * 9 + noise(p, 1.2, s)) > .90, '#dc9468')] + g
    d.add('#9a4c3c', [-w * 1.25, -w * 1.25, -.15], [w * 1.25, w * 1.25, h + .2], f, .105 if w > 1 else .05, False, paint); return d
def crate():
    d = one('crate'); d.box('#a8703c', (0, 0, .46), (.42, .42, .43), .03, .04, paint=lambda p: [(np.abs((p[:, 2] * 4.6) % 1 - .5) > .44, '#5a3420')])
    for x in (-.43, .43):
        for y in (-.43, .43): d.box('#5c6478', (x, y, .46), (.055, .055, .47), .015, .03)
    for z in (.05, .90):
        for s in (-.43, .43): d.box('#5c6478', (0, s, z), (.46, .045, .045), .012, .03); d.box('#5c6478', (s, 0, z), (.045, .46, .045), .012, .03)
    d.box('#58f0e0', (0, .455, .50), (.07, .02, .07), .01, .02, True, ('y', 45)); return d
def barrel():
    d = one('barrel'); d.add('#c8382c', [-.5, -.5, -.05], [.5, .5, 1.1], lambda q: np.maximum(np.hypot(q[..., 0], q[..., 1]) - .34 - .03 * np.sin(q[..., 2] * 3.1), np.abs(q[..., 2] - .48) - .47), .03, False, lambda p: [((p[:, 2] > .40) & (p[:, 2] < .60) & (np.sin(np.arctan2(p[:, 0], p[:, 1]) * 9 + p[:, 2] * 14) > 0), '#f4c848')])
    for z in (.06, .33, .66, .92): d.add('#5a2a2c', [-.5, -.5, z - .1], [.5, .5, z + .1], lambda q, z=z: np.maximum(np.hypot(q[..., 0], q[..., 1]) - .385, np.abs(q[..., 2] - z) - .028), .03)
    d.limb('#ff8a2c', (.12, 0, .95), (.12, 0, 1.0), .06, .05, .02, True); return d
def sacks():
    d = one('sacks')
    for i, (x, y, z, t) in enumerate([(-.24, .06, .15, 8), (.24, -.04, .15, -10), (0, .02, .42, 5), (-.20, .0, .66, -8), (.20, .02, .66, 12)]): d.add(['#c8a878', '#b89464', '#d4b688'][i % 3], [x - .45, y - .45, z - .3], [x + .45, y + .45, z + .3], lambda q, x=x, y=y, z=z, t=t, i=i: ball(rot(q, 'z', t, (x, y, z)), [x, y, z], [.30, .34, .17]) + .012 * noise(q, 16, i), .036, False, lambda p, x=x: [(np.abs(np.abs(p[:, 0] - x) - .19) < .018, '#7a5438')])
    return d
def cactus():
    d = one('cactus'); g = lambda p: [(np.sin(np.arctan2(p[:, 0], p[:, 1]) * 8) > .5, '#2c7a6c')]
    d.limb('#46a88c', (0, 0, .1), (0, 0, 1.55), .20, .17, .036, paint=g)
    for k, z, t in ((-1, .70, 1.25), (1, .95, 1.60)): d.add('#46a88c', [-.8, -.25, .3], [.8, .25, 1.9], lambda q, k=k, z=z, t=t: way(q, [V([k * .1, 0, z]), V([k * .42, 0, z + .05]), V([k * .46, 0, t])], [.11, .12, .10]), .034)
    d.ball('#ff7ab8', (0, 0, 1.76), (.12, .12, .07), .024); d.ball('#ffd23c', (.46, 0, 1.72), (.07, .07, .05), .02); return d
def lamp():
    d = one('lamp'); d.limb('#5a3a30', (0, 0, 0), (0, 0, 2.3), .07, .055, .03); d.limb('#46506a', (0, 0, 0), (0, 0, .12), .17, .12, .03); d.limb('#5a3a30', (0, 0, 2.25), (.55, 0, 2.35), .045, .04, .026); d.limb('#46506a', (.52, 0, 2.18), (.52, 0, 2.26), .17, .05, .026); d.ball('#ffc860', (.52, 0, 2.06), (.11, .11, .13), .024, True); return d
def skull():
    d = one('skull'); d.add('#f0e0c4', [-.4, -.4, -.1], [.4, .7, .5], lambda q: carve(carve(melt(ball(q, [0, 0, .20], [.22, .24, .19]), ball(q, [0, .30, .11], [.12, .24, .10]), .06), ball(q, [-.13, .16, .24], .07), .02), ball(q, [.13, .16, .24], .07), .02), .026)
    for k in (-1, 1): d.add('#d8c0a0', [-.8, -.4, 0], [.8, .4, .8], lambda q, k=k: way(q, [V([k * .18, 0, .28]), V([k * .48, .03, .36]), V([k * .58, .10, .62])], [.06, .05, .012]), .024)
    return d
def fire():
    d = one('fire')
    for i in range(7): a = i / 7 * 6.283; d.ball('#5c4c50', (math.cos(a) * .42, math.sin(a) * .42, .06), (.13, .12, .10), .03)
    for a in (20, 80, 140): c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); d.limb('#4a2c20', (-c * .3, -s * .3, .08), (c * .3, s * .3, .14), .06, .05, .026)
    d.add('#ff8a2c', [-.3, -.3, 0], [.3, .3, .8], lambda q: ball(q, [0, 0, .22], [.17, .17, .26]) + .04 * noise(q, 9, 2), .028, True); d.ball('#ffe08c', (.02, .06, .20), (.12, .13, .18), .026, True); return d
def med():
    d = one('med'); d.box('#f4ece0', (0, 0, .18), (.26, .17, .16), .04, .024); d.box('#e0483c', (0, .175, .19), (.10, .015, .03), .006, .014); d.box('#e0483c', (0, .175, .19), (.03, .015, .10), .006, .014); d.box('#e0483c', (0, 0, .345), (.12, .035, .012), .005, .014); d.box('#e0483c', (0, 0, .345), (.035, .12, .012), .005, .014); d.limb('#5c6478', (-.09, 0, .38), (.09, 0, .38), .025, .025, .016); return d
def core():
    d = one('core'); d.limb('#c98a4a', (0, 0, .06), (0, 0, .12), .22, .22, .026); d.limb('#c98a4a', (0, 0, .62), (0, 0, .68), .20, .14, .026); d.limb('#6cf4ff', (0, 0, .18), (0, 0, .54), .17, .17, .026, True)
    for i in range(4): a = i / 4 * 6.283 + .4; x, y = math.cos(a) * .20, math.sin(a) * .20; d.limb('#5a4038', (x, y, .10), (x, y, .62), .032, .032, .02)
    return d
def pump():
    d = one('pump'); d.limb('#46506a', (0, 0, .02), (0, 0, .12), .78, .72, .05); d.limb('#6c4a48', (0, 0, .2), (0, 0, .50), .46, .40, .045); d.limb('#c98a4a', (0, 0, .52), (0, 0, .56), .48, .48, .04)
    for i in range(3): a = i / 3 * 6.283; x, y = math.cos(a), math.sin(a); d.add('#c98a4a', [-1, -1, 0], [1, 1, 1.9], lambda q, x=x, y=y: way(q, [V([x * .70, y * .70, .05]), V([x * .74, y * .74, 1.0]), V([x * .40, y * .40, 1.62]), V([0, 0, 1.70])], [.07, .07, .07, .08]), .04)
    d.ball('#c98a4a', (0, 0, 1.72), .15, .034); return d
def house():
    """6 wide, 4 deep, open side to -y (to the camera): planks, a tin roof, a porch, a sign with a drop on it."""
    d = one('house'); W, D = 3.0, 2.0
    d.box('#8c4c34', (0, 0, 1.35), (W, D, 1.35), .04, .085, paint=lambda p: [(np.abs((p[:, 0] * 2.2 + p[:, 1] * 2.2) % 1 - .5) > .43, '#5a2c24'), (p[:, 2] < .25, '#5a2c24')])
    d.add('#4f7a80', [-W - .5, -D - .6, 2.3], [W + .5, D + .5, 3.9], lambda q: np.maximum(np.abs(q[..., 2] - 3.45 + .42 * np.abs(q[..., 1]) - .03 * np.sin(q[..., 0] * 15)) * .85 - .07, np.maximum(np.abs(q[..., 0]) - W - .3, np.abs(q[..., 1]) - D - .4)), .075, False, lambda p: [(noise(p, 2.2, 4) > .55, '#b06a44')])
    d.box('#8c4c34', (0, 0, 2.95), (W - .05, .9, .35), .02, .085); d.box('#3a1c20', (0, -D - .02, .95), (.55, .06, .95), .02, .05); d.box('#5a4038', (0, -D - .7, .06), (W, .7, .06), .02, .07)
    for x in (-2.0, 2.0): d.box('#ffc860', (x, -D - .02, 1.45), (.42, .05, .36), .02, .045, True); d.box('#5a2c24', (x, -D - .06, 1.45), (.03, .05, .38), .01, .035); d.box('#5a2c24', (x, -D - .06, 1.45), (.44, .05, .03), .01, .035); d.box('#c98a4a', (x, -D - .08, 1.02), (.54, .10, .05), .01, .04)
    for x in (-2.8, 2.8): d.limb('#c98a4a', (x, -D - 1.25, 0), (x, -D - 1.25, 2.15), .08, .08, .045)
    d.add('#b8543c', [-W - .4, -D - 1.6, 1.9], [W + .4, -D + .2, 2.7], lambda q: np.maximum(np.abs(q[..., 2] - 2.26 - .20 * (q[..., 1] + D + .7) - .02 * np.sin(q[..., 0] * 9)) - .055, np.maximum(np.abs(q[..., 0]) - W - .15, np.abs(q[..., 1] + D + .72) - .76)), .06, False, lambda p: [(np.sin(p[:, 0] * 5.24) > 0, '#f0dcb0')])
    d.box('#f0dcb0', (0, -D - .35, 2.95), (.85, .07, .34), .04, .045); d.add('#2c8c9c', [-.3, -D - .6, 2.6], [.3, -D - .2, 3.3], lambda q: np.maximum(np.minimum(np.hypot(q[..., 0], q[..., 2] - 2.88) - .13, np.maximum(np.abs(q[..., 0]) * .9 + (q[..., 2] - 3.16) * .42, 2.9 - q[..., 2])), np.abs(q[..., 1] + D + .43) - .04), .03)
    d.limb('#5c6478', (2.1, 1.0, 2.7), (2.1, 1.0, 4.2), .16, .15, .05); d.limb('#c98a4a', (2.1, 1.0, 4.2), (2.1, 1.0, 4.3), .22, .22, .05); return d
def tank():
    d = one('tank'); d.add('#4f7a80', [-1.3, -1.3, .7], [1.3, 1.3, 3.6], lambda q: np.maximum(np.maximum(np.hypot(q[..., 0], q[..., 1]) - 1.05, q[..., 2] + .55 * np.hypot(q[..., 0], q[..., 1]) - 3.3), 1.0 - q[..., 2]), .07, False, lambda p: [(noise(p, 2.6, 8) > .6, '#b06a44'), ((p[:, 2] > 1.6) & (p[:, 2] < 2.0), '#f0dcb0')])
    for z in (1.1, 1.9, 2.6): d.add('#5a4038', [-1.3, -1.3, z - .15], [1.3, 1.3, z + .15], lambda q, z=z: np.maximum(np.hypot(q[..., 0], q[..., 1]) - 1.10, np.abs(q[..., 2] - z) - .045), .06)
    for x in (-.7, .7):
        for y in (-.7, .7): d.limb('#5a4038', (x * 1.1, y * 1.1, 0), (x, y, 1.05), .10, .10, .045)
    return d
def ship():
    """His ship: a fat little freighter with two pods, nose up the canyon."""
    d = one('ship'); t = lambda p: [(np.abs(p[:, 0]) < .22, '#e0672c'), (np.abs((p[:, 1] * 1.1) % 1 - .5) > .47, '#8c8478')]
    d.add('#e8dcc4', [-1.5, -2.6, .3], [1.5, 2.9, 2.4], lambda q: melt(ball(q, [0, -.2, 1.25], [1.05, 2.2, .82]), ball(q, [0, 1.6, 1.05], [.62, 1.1, .50]), .3), .075, False, t); d.add('#58c8d8', [-.7, .5, 1.3], [.7, 1.9, 2.3], lambda q: ball(q, [0, 1.05, 1.62], [.48, .62, .42]), .05); d.ball('#e8fcff', (-.18, 1.05, 1.96), (.12, .22, .08), .03, True)
    for k in (-1, 1):
        d.add('#1f8f8c', [min(k * .7, k * 2.4), -1.7, .9], [max(k * .7, k * 2.4), .9, 1.5], lambda q, k=k: box(q, V([k * 1.4, -.5, 1.15]), V([.7, .62 , .08]), .05), .06); d.limb('#c98a4a', (k * 2.05, -1.2, 1.15), (k * 2.05, .4, 1.15), .40, .34, .06); d.limb('#5a4038', (k * 2.05, -1.55, 1.15), (k * 2.05, -1.35, 1.15), .36, .40, .055); d.limb('#58f0e0', (k * 2.05, -1.66, 1.15), (k * 2.05, -1.60, 1.15), .30, .30, .05, True)
        d.limb('#5c6478', (k * .8, .6, .6), (k * 1.05, .8, .06), .08, .08, .045); d.ball('#5c6478', (k * 1.05, .8, .05), (.22, .26, .08), .045)
    d.limb('#5c6478', (0, -1.7, .6), (0, -1.8, .06), .08, .08, .045); d.ball('#5c6478', (0, -1.8, .05), (.22, .26, .08), .045); d.add('#e0672c', [-.12, -2.6, 1.4], [.12, -1.0, 3.0], lambda q: np.maximum(np.abs(q[..., 0]) - .05, np.maximum(np.abs(q[..., 1] + 1.75) + .5 * (q[..., 2] - 1.6) - .65, q[..., 2] - 2.7)), .045); return d
ALL = dict(rock1=lambda: rock('rock1', 3, 1.25, 2.6), rock2=lambda: rock('rock2', 8, 1.35, 3.3), rock3=lambda: rock('rock3', 12, 1.15, 2.0), stone=lambda: rock('stone', 5, .34, .38), crate=crate, barrel=barrel, sacks=sacks, cactus=cactus, lamp=lamp, skull=skull, fire=fire, med=med, core=core, pump=pump, house=house, tank=tank, ship=ship)
if __name__ == '__main__':
    for n in sys.argv[1:]: ALL[n]().save(OUT + n + '.glb', reach=(.08, .22, .5))
