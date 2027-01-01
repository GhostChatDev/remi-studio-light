# 49. Hands that turn into ice, water, fire, earth, wind or light

A hero whose forearm and hand become a matter, a blade of it that grows out of the fist, and the matter that shatters on the foe. Kit `matter`, tool `element_hands '{"element":"ice"}'` (also `all`, `list`). Section 1 is enough to use it.

![Ice, water, fire, earth, wind, light: the hand by day, by night, as a black shape; then it cracks and breaks on somebody](design/arcade/element-hands.webp)

## 1. Use it

The tool puts the kit and a scene to play into the game and prints the lines that fit your hero. They are these:

```gdscript
hand = MtrHand.wear(self, "ice")      # in _init() or _ready() of the hero
hand.turns(1.0)                       # the matter creeps up, the blade grows; 0.0: back to skin
hand.breaks_on(foe)                   # in the step in which the blow lands
hand.becomes("fire")                  # another matter, at any time
```

| Your hero | What he needs |
|---|---|
| painted figure (kit paint) | nothing more. Blows for a weapon in both hands swing the arm behind him: the tool gives him three for a hand alone (`demo/blows.txt`, as `poses.txt` of the figure) |
| baked sheet (side-action, castle, duel) | nothing more. Hide his own weapon (`arm.drawn = true`), and let the light of the blow end at `hand.tip()` |
| any other sprite or cut-out | `{"points": where, "tall": 220.0}`: a function that gives elbow, wrist and fist in px of that sprite, for the picture that is seen now. Nicer with `mask`, the same sheet white where the arm is: `tools/bake.gd` of the kit makes both of a painted figure |
| no picture of an arm | the same and `"draws": true`: the arm is painted too |

More words for `wear()`:

| Word | Does |
|---|---|
| `"stays": 50` | a fist that becomes a blade only in a blow, and so many steps after it. `hand.blade = 0.0` and `1.0` do the same by hand |
| `"breaks": 3` | it breaks by itself on whoever is hit by a blow of this weight or more |
| `"with": func(move): ...` | which blows are struck with this hand; a kick is not |
| `"floor": 0.0` | y of the ground for a sprite of your own: the blade gets shorter and never goes into it. Figures and sheets know it themselves |
| `"long": 0.5`, `"thick"` | body heights of the blade; half the breadth of the arm |

`stays` and `breaks` listen to the signal `moved` that every hero of kit action has (36 §9).

**In a fight**
- **Hit stop:** `breaks_on` stops the world for 12 steps, but not for a hero with `moved`: his own blow does that. `{"stop": 0}` or a number says otherwise.
- **Stars:** the white star and ring of kit feel cover the ice just while it cracks. `"amount": {"star": 0.35}` in the style, and no burst of your own in that blow. Give the light of the blade (`FEEL.blade`) the colour of the matter.
- **A foe in the air:** pieces fall to the ground the hero stands on. `{"floor": y}` says another one.
- **Harm:** the kit takes no health, so you change nothing unless you want to. `MtrRules.harm(plain, others)` is twice a plain blow; of `others`, what else doubles it, only the largest counts. Keep all six alike.
- **Night:** `hand.lit(colour)` for sprites; figures tell it themselves. Fire and light keep their own.

## 2. What makes it strong

1. **The arm IS the matter.** No glove over it, no glow round a normal hand: skin and sleeve turn, from the finger tips to the elbow, in 18 steps, with an uneven border. Only a wide open sleeve stays cloth, and the arm comes out of it.
2. **The blade starts at the wrist** and is one straight piece with the forearm, 0.50 body heights long. Hard matter never bends; the point of water, fire and wind lags a little, but not in the hit.
3. **Six matters, not six colours:** each has its own outline, inside, and way to move and fall.
4. **Never across the face**, behind the body when the arm is there, a lump that closes the fist when it points at us.
5. **The matter shatters on the foe**, ice into shards, each in its own way: it runs over him in 3 steps, cracks while the world stands still, then all lets go at once, fast at first, slow soon. 54 steps later nothing is left. For all six alike.

| | Outline | Inside | Falls | Breaks |
|---|---|---|---|---|
| Ice | long hewn crystal, short ones beside it | flat faces, cloudy, white edges | flakes sway and sink | prisms side by side, never a star; they snap, turn over, lie down |
| Water | smooth, swollen; two bows leave it and come back | dark rim, clear middle, bubbles | drops | a skin bulges; a leaning crown, heavy drops, wet spots |
| Fire | torn tongues that lick back | pale heart, soft bands to dark red | embers rise | a black crust, fire in every crack; pieces burn away |
| Earth | broad, blunt, in ledges | hewn faces, grain, moss above | crumbs drop fast | clods, slow and low |
| Wind | strands round nothing: one sees through; curls | hairs of a dry brush | leaves | torn arcs draw in, a whirl lets go |
| Light | slim, quite straight; rays beside it, apart | white, deep gold at its edge, no dark line | motes hang and go out | a pane; slivers fly straight and get thin |

All numbers have a name and a unit: `mtr_rules.gd` (one for all), `mtr_matter.gd` (`FEEL`, one row each).

## 3. Another ice, or a seventh matter

```
element_hands '{"element":"ice","tones":["#1b2a4a","#4a63a8","#9db4e8","#dfe8ff","#ffffff"],"seed":12}'
element_hands '{"element":"lava","like":"fire","tones":["#2a0a08","#a81c10","#ff5a1e","#ffb04a","#fff0c0"]}'
```
The sheets go to `art/matter` of the game and win over those of the kit. An outline of its own needs painters: a Python file with `blade`, `skin`, `grown` ... as in `tools/pictures/mtr_ice.py`, given to `mtr_make.py` with `--brush`. `"feel"` in its json changes single numbers.

## 4. Pixel heroes

Hero and hand in ONE small picture that is blown up as a whole (`ActPixelView`), and `"grid": 1`: hard px, few tones. A baked sheet has that by itself. The large sheets of the kit are fine for it. Smaller ones save memory: `python3 tools/pictures/mtr_make.py ice --size 128 --out <game>/art/matter`, run in the studio.

## 5. Check it with your eyes

- `element_hands '{"element":"all"}'`: one row each. Cover the left half: is it known by its breaking alone?
- Play it: `godot game/element_hands.tscn` (1 to 6, space, N night, C less motion).
- Every step as a picture: `godot --fixed-fps 60 kit/matter/demo/show.tscn -- matter=fire film=<folder> from=60 to=110 zoom=2`. More words: `night=1`, `calm=1`, `black=1` (only outlines), `size=844,390`.
- Film your own hero too: in which step of a blow is the blade not seen? Does it leave the wrist?

## 6. What goes wrong

| One sees | Because | Do |
|---|---|---|
| no blade in the blow itself | the arm goes behind the body | blows that keep the near arm in front: a thrust, a cut from below, a chop |
| a white star and no ice | the star of the hit covers it | section 1, Stars |
| ice like a flat star | crystals round one point | side by side on one line, all look the way of the blow |
| light like a paper fan | rays from the fist, edge to edge | one slim lance, the rays apart from it and nearly parallel |
| slivers that stand in the ground like thorns | they stop as they fell | what is long lies down in a few steps; light never flies into the ground |
| the blade floats | it follows the hand of the step before | read the points after the hero moved, in the same step |
| the open end of a wide sleeve turns too, as loose scraps | it hangs on the same bone as the arm | leave out what stands off more than twice the breadth of the arm |
| an arm as pale as paper by day | the light of its roundness comes on top of pale paint | paint the arm darker than the blade |

## Not proven

Not measured on a phone. No sounds come with it. Only upright foes of a person's size were looked at.
