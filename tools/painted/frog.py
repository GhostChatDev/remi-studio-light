#!/usr/bin/env python3
"""A painted hero from nothing but numbers: a frog with a red scarf and a wooden sword. Needs numpy and Pillow.
    python3 tools/painted/frog.py out/frog.glb        and beside it frog.png, his skin unfolded; the word bare behind it: without the sword
Round shapes (shapes.py), skin painted flat with the face on it (brush.py), bones that place the foot first and let the scarf swing (bones.py), one file (glb.py). Copy this file for another hero."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import Body
from brush import Skin
import bones, glb
if any(word.startswith('-') for word in sys.argv[1:]):
    sys.exit(__doc__)
BARE = 'bare' in sys.argv                                    # without the sword: for games where nobody fights

GREEN, CREAM, RED, BLUE, BROWN, STEEL, GOLD, INK = (112, 168, 74), (240, 224, 168), (214, 58, 44), (72, 122, 182), (104, 66, 44), (206, 214, 220), (232, 182, 66), (40, 28, 40)
L = 1                                                        # his left is +x
JOINTS = [('root', None, (0, 0, 0)), ('hips', 'root', (0, .52, 0)), ('chest', 'hips', (0, .72, 0)), ('head', 'chest', (0, .96, .02)),
          ('tail1', 'chest', (.05, .95, -.21)), ('tail2', 'tail1', (.065, .90, -.35)), ('tail3', 'tail2', (.08, .85, -.49)), ('tail4', 'tail3', (.09, .80, -.63))]
TAIL, SCARF = (.10, .76, -.77), ['tail1', 'tail2', 'tail3', 'tail4']
for s, x in (('l', 1), ('r', -1)):
    JOINTS += [('arm_' + s, 'chest', (x * .25, .86, 0)), ('fore_' + s, 'arm_' + s, (x * .42, .72, .02)), ('hand_' + s, 'fore_' + s, (x * .55, .57, .06)),
               ('leg_' + s, 'hips', (x * .15, .46, 0)), ('shin_' + s, 'leg_' + s, (x * .19, .26, .05)), ('foot_' + s, 'shin_' + s, (x * .19, .08, 0))]


def build():
    b = Body(JOINTS)
    b.tube('belly', [(0, .36, 0), (0, .42, .01), (0, .62, .03), (0, .80, .01), (0, .98, 0), (0, 1.02, 0)], [.02, .22, .30, .27, .17, .02], [('hips', 0, .5), ('chest', .5, 1)], (0, 0, .5, .3), 28, 18)
    b.ball('head', (0, 1.16, .03), (.40, .29, .34), 'head', (0, .3, .62, .36), 36, 24)
    for s, x, u in (('l', 1, .62), ('r', -1, .81)):
        b.ball('eye_' + s, (x * .20, 1.40, .10), (.135, .135, .125), 'head', (u, .3, .19, .18), 22, 14)
        c = 0 if x > 0 else .25
        b.tube('arm_' + s, [(x * .20, .88, 0), (x * .26, .86, 0), (x * .42, .72, .02), (x * .54, .58, .05), (x * .56, .55, .06)], [.02, .095, .075, .065, .02], [('arm_' + s, 0, .5), ('fore_' + s, .5, 1)], (.5 + c, 0, .12, .3), 16, 14)
        b.ball('hand_' + s, (x * .56, .55, .07), (.085, .08, .095), 'hand_' + s, (.62 + c, 0, .13, .12), 14, 10)
        b.tube('leg_' + s, [(x * .13, .52, 0), (x * .15, .46, 0), (x * .19, .27, .04), (x * .19, .10, 0), (x * .19, .07, 0)], [.03, .15, .11, .08, .03], [('leg_' + s, 0, .5), ('shin_' + s, .5, 1)], (0 + c, .66, .25, .17), 18, 14)
        b.ball('foot_' + s, (x * .20, .065, .09), (.12, .068, .21), 'foot_' + s, (0 + c, .83, .25, .17), 20, 10)
    b.tube('scarf', [(-.23, .93, -.04), (-.22, .92, .12), (0, .87, .27), (.22, .92, .12), (.23, .93, -.06), (0, .96, -.21), (-.23, .93, -.04)], [.082, .086, .10, .086, .082, .08, .082], [('chest', 0, 1)], (.5, .66, .5, .10), 14, 26, open_=True)
    b.tube('tail', [b.at[n] for n in SCARF] + [TAIL], [.05, .075, .10, .13, .11], [(n, i / 4, i / 4 + .25) for i, n in enumerate(SCARF)], (.5, .76, .25, .12), 14, 20, flat=.34)
    r = (-.56, .55, .08)                                     # the sword stands up out of his right fist
    if BARE:
        return b
    b.tube('grip', [(r[0], r[1] - .14, r[2]), (r[0], r[1] + .12, r[2])], [.028, .028], [('hand_r', 0, 1)], (.75, .76, .1, .12), 10, 4, open_=True)
    b.tube('guard', [(r[0] - .13, r[1] + .13, r[2]), (r[0] - .1, r[1] + .13, r[2]), (r[0] + .1, r[1] + .13, r[2]), (r[0] + .13, r[1] + .13, r[2])], [.01, .035, .035, .01], [('hand_r', 0, 1)], (.85, .76, .15, .06), 10, 8)
    b.tube('blade', [(r[0], r[1] + .12, r[2]), (r[0], r[1] + .16, r[2]), (r[0], r[1] + .62, r[2]), (r[0], r[1] + .82, r[2]), (r[0], r[1] + .90, r[2])], [.03, .058, .062, .05, .005], [('hand_r', 0, 1)], (.5, .88, .5, .12), 12, 12, flat=.35)
    return b


def painted(b, to):
    s = Skin(); c = b.cells
    s.lay(c['belly'], BLUE, strokes=620, dark=.30)                 # a blue tunic with a light hem
    s.line(c['belly'], [(0, .70), (.5, .72), (1, .70)], CREAM, 9); s.line(c['belly'], [(0, .40), (.5, .47), (1, .40)], BROWN, 26); s.shade(c['belly'], .5, .92, .5, .16, (34, 40, 90), .35)
    s.spot(c['belly'], .5, .435, .035, .05, GOLD); s.spot(c['belly'], .5, .435, .02, .028, BROWN)
    s.lay(c['head'], GREEN, strokes=1100, long=.10, dark=.30); s.patch(c['head'], CREAM, .5, .93, .27, .33)
    for u, v, r in ((.12, .3, .05), (.2, .22, .035), (.86, .28, .05), (.95, .4, .035), (.02, .45, .045), (.5, .12, .04)): s.shade(c['head'], u, v, r, r * 1.3, (66, 116, 60), .75)      # his spots
    s.shade(c['head'], .5, .98, .6, .14, (92, 84, 110), .35)
    # the face is on the skin: whoever opens the file sees it, with no help from the game
    s.shade(c['head'], .355, .60, .055, .07, (236, 118, 92), .72); s.shade(c['head'], .645, .60, .055, .07, (236, 118, 92), .72)
    s.line(c['head'], [(.32, .53), (.40, .665), (.60, .665), (.68, .53)], (70, 30, 36), 7)
    for u in (.475, .525): s.spot(c['head'], u, .455, .006, .012, (58, 84, 48))
    for side, u in (('l', .5), ('r', .5)):
        e = c['eye_' + side]; s.lay(e, GREEN, strokes=160); s.spot(e, u, .52, .215, .30, INK); s.spot(e, u, .53, .195, .27, (250, 246, 232)); s.shade(e, u, .33, .19, .10, (160, 168, 190), .6)
        look = -.035 if side == 'l' else .035
        s.spot(e, u + look, .545, .115, .185, (150, 84, 30)); s.spot(e, u + look, .575, .09, .13, (232, 160, 52)); s.spot(e, u + look, .545, .062, .125, INK); s.spot(e, u + look + .045, .47, .030, .045, (255, 255, 255)); s.spot(e, u + look - .04, .63, .014, .02, (255, 236, 200))
        s.lay(c['arm_' + side], CREAM, (214, 178, 122), strokes=220, lean=.3); s.lay(c['hand_' + side], BROWN, strokes=90); s.shade(c['arm_' + side], .5, .05, .6, .1, (150, 110, 90), .5)
        s.lay(c['leg_' + side], GREEN, strokes=220); s.shade(c['leg_' + side], .5, .08, .6, .16, (44, 70, 60), .6); s.lay(c['foot_' + side], BROWN, strokes=160); s.shade(c['foot_' + side], .5, .3, .25, .2, (170, 118, 78), .6)
    s.lay(c['scarf'], RED, strokes=300, lean=.5); s.lay(c['tail'], RED, strokes=160); BARE or (s.lay(c['grip'], BROWN, strokes=40), s.lay(c['guard'], GOLD, strokes=60))
    BARE or s.lay(c['blade'], STEEL, (150, 168, 190), strokes=160, lean=.1)
    s.save(to)


# Moves: degrees of each joint at t 0..1 (x turns forward and back), and where each foot stands. Knees and scarf are worked out by bones.py.
S = lambda t, k=1, off=0: math.sin(2 * math.pi * (t * k + off))
ease = lambda a, b, t: (lambda u: u * u * (3 - 2 * u))(max(0, min(1, (t - a) / (b - a))))
def rest(**more): return {'arm_l': (0, 0, -22), 'arm_r': (0, 0, 22), 'fore_r': (-52, 0, 0), 'fore_l': (-22, 0, 0), 'hand_r': (24, 0, 0), 'hips+': (0, -.015, 0), 'toe_l': (0, 0, 0), 'toe_r': (0, 0, 0), **more}
def idle(t): return rest(**{'hips+': (0, -.022 + .008 * S(t), 0), 'chest': (1.5 * S(t, 1, .1), 0, 0), 'head': (-2 * S(t, 1, .05), 3 * S(t, 1, .3), 0), 'arm_l': (0, 0, -22 + 2 * S(t)), 'arm_r': (0, 0, 22 - 2 * S(t))})
def stride(t, half, down, lift):
    """One foot: on the ground it goes back evenly, as the ground does, and its heel comes up at the end; then it swings ahead."""
    t %= 1
    if t < down: u = t / down; return (half - 2 * half * u, 0, 38 * ease(.55, 1, u))
    u = (t - down) / (1 - down); return (-half + 2 * half * ease(0, 1, u), lift * math.sin(math.pi * u), 38 * (1 - ease(0, .45, u)) + 30 * math.sin(math.pi * u) - 14 * ease(.5, .85, u) * (1 - ease(.9, 1, u)))
def step(t, half, down, lift, lean, arms, bob):
    c = S(t, 1, .25); p = rest(**{'hips+': (0, -.05 - half * half * .55 - bob * math.cos(4 * math.pi * (t - down / 2)), .01), 'hips': (lean * .4, -40 * half * c, 0), 'chest': (lean * .6, 70 * half * c, 0), 'head': (-lean * .8, -30 * half * c, 0)})
    p['toe_l'], p['toe_r'] = stride(t, half, down, lift), stride(t + .5, half, down, lift)
    p['arm_l'] = (arms * c, 0, -20); p['arm_r'] = (-arms * .5 * c, 0, 20); p['fore_l'] = (-46, 0, 0); return p
def strike(t):                                               # back over the shoulder, waits, comes down in two pictures, holds, returns
    back, cut, home = ease(0, .32, t), ease(.42, .54, t), ease(.72, 1, t); k = 1 - home; a = back * (1 - cut); c = cut * k
    p = rest(); lerp = lambda q, w1, w2: tuple(q[i] + w1[i] * a + w2[i] * c for i in range(3))
    p['arm_r'] = lerp((0, 0, 22), (-140, 0, 14), (-62, 24, 0)); p['fore_r'] = lerp((-52, 0, 0), (-20, 0, 0), (38, 0, 0)); p['hand_r'] = lerp((24, 0, 0), (120, 0, 0), (104, 0, 0))
    p['arm_l'] = lerp((0, 0, -22), (-40, 0, 0), (46, 0, -12)); p['chest'] = lerp((0, 0, 0), (-10, -26, 0), (20, 34, 0)); p['hips'] = lerp((0, 0, 0), (-4, -14, 0), (10, 16, 0)); p['head'] = lerp((0, 0, 0), (6, 28, 0), (-22, -38, 0))
    p['hips+'] = (0, -.015 - .03 * a - .075 * c, -.05 * a + .11 * c)
    p['toe_l'] = (.25 * c, .05 * math.sin(math.pi * cut) + .04 * math.sin(math.pi * home), 0); p['toe_r'] = (0, 0, 34 * c); return p      # the left foot steps, the ball of the right one never leaves its place
def jump(t):
    low, up, down = ease(0, .2, t) * (1 - ease(.2, .32, t)), ease(.22, .45, t) * (1 - ease(.62, .9, t)), ease(.8, .9, t) * (1 - ease(.9, 1, t)); q = low + down
    p = rest(**{'hips+': (0, -.015 + .26 * up - .11 * q, 0), 'chest': (14 * q - 6 * up, 0, 0), 'head': (-8 * up, 0, 0), 'toe_l': (.10 * up, .36 * up, 10 * up), 'toe_r': (-.06 * up, .30 * up, 34 * up)})
    p['arm_l'] = (-60 * up, 0, -22 - 40 * up); p['arm_r'] = (-30 * up, 0, 22 + 30 * up); return p
def dash(t):
    k = ease(0, .25, t) * (1 - ease(.8, 1, t)); p = rest(); p.update({'hips+': (0, -.015 - .12 * k, .04 * k), 'hips': (22 * k, 0, 0), 'chest': (18 * k, 0, 0), 'head': (-34 * k, 0, 0), 'toe_l': (.26 * k, 0, 0), 'toe_r': (-.24 * k, 0, 48 * k), 'arm_r': (-64 * k, 0, 22), 'fore_r': (-52 + 46 * k, 0, 0), 'hand_r': (24 + 56 * k, 0, 0), 'arm_l': (60 * k, 0, -30)}); return p
def hurt(t):
    k = ease(0, .12, t) * (1 - ease(.5, 1, t)); p = rest(); p.update({'hips': (-14 * k, 0, 0), 'chest': (-20 * k, 14 * k, 0), 'head': (-16 * k, -10 * k, 8 * k), 'hips+': (0, -.015 - .05 * k, -.09 * k), 'arm_l': (-50 * k, 0, -22 - 40 * k), 'arm_r': (-20 * k, 0, 22 + 40 * k), 'toe_l': (0, 0, -14 * k), 'toe_r': (-.20 * k, .06 * k * (1 - k), 0)}); return p
def win(t):
    k = ease(0, .3, t); p = rest(); p.update({'arm_r': (-168 * k, 0, 22 - 6 * k), 'fore_r': (-52 + 46 * k, 0, 0), 'hand_r': (24 - 20 * k, 0, 0), 'head': (-8 * k, 0, 0), 'chest': (-6 * k, 0, 0), 'hips+': (0, -.015 - .05 * k * abs(S(t, 1.5)), 0), 'arm_l': (0, 0, -22 - 30 * k), 'fore_l': (-90 * k, 0, 0)}); return p


# seconds, poses, does it go round, wind on the scarf
MOVES = {'idle': (2.0, idle, True, 0), 'walk': (.8, lambda t: step(t, .17, .58, .06, 5, 34, .012), True, -7), 'run': (.5, lambda t: step(t, .27, .36, .24, 20, 56, .035), True, -26), 'strike': (.6, strike, False, 0),
         'jump': (.7, jump, False, 0), 'dash': (.5, dash, False, -26), 'hurt': (.5, hurt, False, 0), 'win': (1.2, win, False, 0)}
def moves(b): return {n: (long, bones.bake(b, long, pose, loop, (0, 0, wind), [(SCARF, TAIL, [((0, .72, 0), .31), ((0, 1.22, .05), .44)])])) for n, (long, pose, loop, wind) in MOVES.items()}


if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else 'frog.glb'; os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True); b = build(); skin = out[:-4] + '.png'; painted(b, skin); glb.save(out, b, skin, moves(b))
    print('%s: %d corners, %d triangles, %d bones, %d moves, %.0f KB' % (out, b.count, len(b.f), len(b.names), len(MOVES), os.path.getsize(out) / 1024))
