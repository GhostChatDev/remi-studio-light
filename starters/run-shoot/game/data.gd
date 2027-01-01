class_name GameData
extends RefCounted
## Every number, colour, word and the roof itself. Change it here, run `check`, play.
## Lengths in px of the picture, times in steps (60 a second), speeds in px a step. The hero is 72 px tall, a tile of the room 24.

## How much of the world one sees. The window (project.godot) is a whole multiple of it. ROOM must be at least as large.
const PICTURE: Vector2i = Vector2i(480, 270)        # after a change bake the place again: the first lines of place.gd
const UPRIGHT: int = 320                             # px of its width on a phone held upright

## Of the words and the goal. Those of the hero, the foe and the place stand in hero_body.gd, foe_body.gd and place.gd.
const COLOURS: Dictionary = {
	"light": Color("#ffe2a0"), "goal": Color("#ffd15c"), "line": Color("#10142a"), "ink": Color("#f4f0e0"), "soft": Color("#8fb4bc"), "health": Color("#ff6a4d"),
}

## The hero: all numbers of this preset (kit/action/act_feel.gd shows them), and here those that you want different. Every name of ActFeel may stand here.
## gun: what he shoots. speed px a step, every: steps between two shots, max: of his in the air at once, damage, size px. charge: so long he holds the
## button for the big one, charged: what is different then. More words: kit/action/act_shots.gd. What it does to himself: GUN in kitchen.gd.
## chain: his blade, for whoever comes too near.
const PRESET: String = "pixel480"
const HERO: Dictionary = {
	"max_hp": 12,
	"run_speed": 5.75, "run_steps": 5, "stop_steps": 4,
	"jump_height": 138.0, "rise_steps": 20, "fall_ratio": 1.5, "apex_part": 0.5, "jump_cut": 0.35,
	"dash_speed": 10.0, "dash_steps": 18, "air_dash_steps": 14, "dash_rest": 4,
	"chain": ["cut_1", "cut_2", "cut_3"], "air_chain": ["air_1", "air_2", "air_3"], "specials": {}, "eight_ways": true, "parry": 10, "parry_recovery": 9,
	"gun": {"speed": 13.0, "every": 7, "max": 5, "damage": 2, "size": 8, "weight": "light", "knock": 1.2, "stun": 10, "clip": "shot",
		"charge": 34, "charged": {"speed": 12.0, "damage": 9, "size": 26, "weight": "heavy", "pierce": true, "knock": 5.0, "launch": 5.0, "stun": 30, "clip": "big"}},
}

## Blows of your own, or one of the preset written anew (cut_1 cut_2 cut_3 lift air_1 air_2 air_3 drop final): copy a line of it.
const MOVES: Array[Dictionary] = []

## Of the arts (arts.gd) those for which he needs no button of the gun: guard held and down or up is past a blow or a shot, guard held and X beside somebody a throw,
## and X beside whoever stands open the end.
const ARTS: Array[String] = ["weave", "hands", "end"]

## What he holds: a name in game/arms.json. How it fights: game/armory.gd.
static var WEAPON: String = "saber"
static var INK: Array = []                           # five colours, dark to light, for what is orange on it; none: as it is drawn

## What the last moment pays (hero.gd): for so many steps after a blow turned away or dashed through, his next blow does so many times the damage.
const EDGE: Dictionary = {"steps": 50, "damage": 2.0, "knock": 5.0, "launch": 7.0, "light": ["5a2a10", "c8761c", "ffc23c", "fff0b0", "ffffff"]}      # light: of the blade in that blow

## The light that his shots, a hit and a dash leave: FxStyle (kit/feel/fx_style.gd). Five colours each, dark to light. signature: the blow that gets everything.
const FEEL: Dictionary = {
	"blade": ["1d2a5e", "3f6fb8", "86c4ec", "dcf6ff", "ffffff"], "ghost": ["4f86b8", "3a5f8c", "2f4a72"], "signature": [],
}

## The kettle: any number of ActFoe.REST and KINDS (kit/action/act_foe.gd). material: what it sounds and breaks like. spit: `shots` sparks in a flat
## line, `high` px over the ground, one after the other, `every` so many steps: one jumps over them or ducks under them. damage: half hearts. warn: steps between the sign and the first.
const FOE: Dictionary = {
	"kind": "shooter", "size": Vector2i(36, 72), "hp": 8, "damage": 1, "touch": false, "speed": 0.0, "sight": 400, "sight_y": 60, "rest": 64, "juggle": 8, "bounce": 0.4, "material": "metal", "colour": Color("#e88a4c"),
	"pattern": {"type": "spit", "clip": "projectile", "warn": 34, "shots": 3, "every": 13, "active": 26, "recover": 26, "high": 75, "shot": {"speed": 4.4, "size": 12, "clip": "spit"}},
}

## One sign is one tile. # roof, - platform to jump through, ^ spikes, P hero, f kettle, y the one that flies, r the stove that charges, B the big one, G goal,
## a..d places of HINTS, l lamp, hanging from the platform above, o coin (game/coins.gd). No roof in the lowest line: a gap. More signs: kit/action/act_map.gd.
## 1 2 3 ...: the way the test bot walks. The pictures of the place, baked from place.gd.
const PLACE: String = "res://art/place"
const TILE: int = 24
const ROOM: Array[String] = [
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#...........................ooo....y..............................................y....................................#",
	"#......................................................................................................................#",
	"#............................................oo.....oooo...............................................................#",
	"#......................oo...........................----...............oo..............................................#",
	"#..............................b..........2..........l.................................................................#",
	"#.........................##################....................f.............................##.......................#",
	"#...P....a...c...f..1.....##################.............f...3.###..4...........d.........r.5.##..6...........B.....G..#",
	"######################....##################....######################....##############################################",
	"######################....##################....######################....##############################################",
]
const WAY_NEEDS: Array[String] = ["shoot", "shoot_up", "air"]

## Buttons shown as pictures over the hero's head while he is near that letter in ROOM. until: what he then does (a state, a clip, a blow, or one of
## shoot, shoot_up, big), after which the picture is gone. wait: steps, so that whoever finds it himself never sees it.
const HINTS: Dictionary = {
	"a": {"press": ["act_attack"], "until": "shoot"}, "c": {"press": ["act_down"], "until": "crouch", "wait": 20},
	"b": {"press": ["act_up", "act_attack"], "until": "shoot_up"}, "d": {"press": ["act_jump"], "until": "jump", "wait": 40},
}

## The words on the title and at the end. keys: which button does what, in small letters below the name; "" for none.
## _touch: the same for whoever plays with thumbs.
const WORDS: Dictionary = {
	"begin": "PRESS JUMP  (Z, SPACE OR A)", "keys": "X SHOOT, HOLD IT FOR A BIG ONE     ARROWS AIM     C DASH     F GUARD, WITH DOWN OR UP: PAST A SHOT",
	"won": "ALL IS QUIET", "lost": "DOWN", "again": "JUMP: AGAIN",
	"begin_touch": "TAP TO PLAY", "keys_touch": "HOLD SHOOT FOR A BIG ONE", "again_touch": "TAP: AGAIN",
}

## The buttons on a phone, each one of a controller with the word that stands on it (kit/touch/tch_layout.gd): the way to walk and pause come by themselves.
const THUMBS: Array[Array] = [["A", "JUMP"], ["X", "SHOOT"], ["B", "DASH"], ["LB", "GUARD"]]

const THINGS: Array = []                             # drawings that stand in the room: game/thing.gd
const MUSIC: String = "res://game/tune.res"          # made from game/tune.txt, see there. "" for none


static func room() -> GameRoom:
	return GameRoof.new()


static func feel() -> ActFeel:
	var f := ActFeel.preset(PRESET)
	f.add(MOVES)
	for key: String in HERO:
		if not key in f:
			push_error("GameData.HERO: ActFeel knows no '%s'" % key)
		elif HERO[key] is Array:
			f.get(key).assign(HERO[key])
		else:
			f.set(key, HERO[key])
	return f
