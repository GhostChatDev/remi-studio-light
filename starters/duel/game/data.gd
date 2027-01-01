class_name GameData
extends RefCounted
## Every number, colour, word and the room itself. Change it here, run `check`, play.
## Lengths in px of the picture, times in steps (60 a second), speeds in px a step. The hero is 72 px tall, a tile of the room 24.

## How much of the world one sees. The window (project.godot) is a whole multiple of it. ROOM must be at least as large.
const PICTURE: Vector2i = Vector2i(256, 144)        # so near that both fill half its height; after a change bake the place again: the first lines of place.gd
const UPRIGHT: int = 256                             # px of its width on a phone held upright: all of it, or one of the two is out of sight

## Of the words and the goal. Those of the hero, the foe and the place stand in hero_body.gd, foe_body.gd and place.gd.
const COLOURS: Dictionary = {
	"light": Color("#ffe2a0"), "goal": Color("#ffd15c"), "line": Color("#10142a"), "ink": Color("#f4f0e0"), "soft": Color("#8fb4bc"), "health": Color("#ff6a4d"),
}

## The hero: all numbers of this preset (kit/action/act_feel.gd shows them), and here those that you want different. Every name of ActFeel may stand here.
## chain: X, X, X. air_chain: the same in the air. specials: "up" (up + X), "crouch" (down + X), "dash" (X in a dash), "air_up", "air_down".
const PRESET: String = "pixel480"
const HERO: Dictionary = {
	"max_hp": 12,
	"run_speed": 5.75, "run_steps": 5, "stop_steps": 4,
	"jump_height": 138.0, "rise_steps": 20, "fall_ratio": 1.5, "apex_part": 0.5, "jump_cut": 0.35,
	"dash_speed": 10.0, "dash_steps": 18, "air_dash_steps": 14, "dash_rest": 4,
	"chain": ["cut_1", "cut_2", "cut_3"], "air_chain": ["air_1", "air_2", "air_3"],
	"specials": {"up": "lift", "air_down": "drop", "crouch": "final", "air_up": "final"},
}

## Blows of your own, or one of the preset written anew. The preset has cut_1 cut_2 cut_3 lift air_1 air_2 air_3 drop final: copy a line of it.
## clip: its picture (kit/draw/drw_moves.gd, or own_moves in hero_body.gd). startup: winds up, active: hits, recovery: open. box: from the feet, facing right.
## weight: "light", "mid", "heavy" or "finisher": how long the world stops, shake, sparks and sound all follow from it. cancel: from which step on what may start.
const MOVES: Array[Dictionary] = [
	{"name": "final", "clip": "sword_final", "startup": 12, "active": 6, "recovery": 28, "box": Rect2i(-40, -120, 180, 156), "weight": "finisher", "damage": 12, "knock": 9.0, "launch": 11.0,
		"freeze": 12, "shake": 0.24, "still": true, "cancel_hit": {"dash": 24, "jump": 24}},
]

## What he holds: a name in game/arms.json. How it fights: game/armory.gd.
static var WEAPON: String = "saber"
static var INK: Array = []                           # five colours, dark to light, for what is orange on it; none: as it is drawn

## What the last moment pays (hero.gd): for so many steps after a blow turned away or dashed through, his next blow does so many times the damage.
const EDGE: Dictionary = {"steps": 50, "damage": 2.0, "knock": 5.0, "launch": 7.0, "light": ["5a2a10", "c8761c", "ffc23c", "fff0b0", "ffffff"]}      # light: of the blade in that blow

## The light that a blade, a hit and a dash leave: FxStyle (kit/feel/fx_style.gd). Five colours each, dark to light. signature: the blow that gets everything.
const FEEL: Dictionary = {
	"blade": ["1d2a5e", "3f6fb8", "86c4ec", "dcf6ff", "ffffff"], "ghost": ["4f86b8", "3a5f8c", "2f4a72"], "signature": ["finish"],
	"debris": {"wood": ["3a2414", "7c5a2a", "caa04a", "f0d890"]}, "amount": {"debris": 0.4},      # straw of his hat
}

## The foe: any number of ActFoe.REST and KINDS (kit/action/act_foe.gd). material: what it sounds and breaks like. warn: steps between the sign and the blow.
const FOE: Dictionary = {
	"kind": "walker", "size": Vector2i(34, 72), "hp": 18, "damage": 2, "touch": false, "speed": 1.5, "sight": 104, "rest": 50, "juggle": 12, "bounce": 0.5, "material": "wood",
	"pattern": {"type": "strike", "warn": 28, "active": 6, "lunge": 4.0, "recover": 34, "box": Rect2i(0, -56, 72, 56)},
}

## One sign is one tile. # wall, - platform to jump through, ^ spikes, P hero, f foe, G goal, a..e, h places of HINTS, l lamp, w cloth, hanging from the wall above,
## o coin (game/coins.gd). 1 2 3 ...: the way the test bot walks (two tiles away from an edge it falls over). More signs: kit/action/act_map.gd.
## The pictures of the place, baked from place.gd.
const PLACE: String = "res://art/place"
const TILE: int = 24
const ROOM: Array[String] = [
	"########################",
	"#......................#",
	"#......................#",
	"#......................#",
	"#......................#",
	"#......................#",
	"#.....P................#",
	"########################",
	"########################",
]
const WAY_NEEDS: Array[String] = ["attack", "block", "repel", "finish"]      # what the bot has to do in his duels (words of GameFigure): the test looks

## Buttons shown as pictures over the hero's head. until: what he then does (a word of GameFigure, a move of GameBout, "repel" or "finish"), after which the picture is
## gone. when: only in that moment: "blow" one comes, "red" one that no guard stops, "finish" the other one staggers. wait: steps, so that whoever finds it
## himself never sees it. "away": from the rival.
const HINTS: Dictionary = {
	"a": {"press": ["act_special"], "until": "repel", "when": "blow"}, "b": {"press": ["away"], "until": "sway", "when": "red"}, "c": {"press": ["act_attack"], "until": "finish", "when": "finish"},
	"d": {"press": ["act_attack"], "until": "cut", "wait": 30}, "e": {"press": ["act_dash"], "until": "heavy", "wait": 90}, "f": {"press": ["act_shoot"], "until": "throw", "wait": 200},
}

## The words on the title and at the end. keys: which button does what, in small letters below the name; "" for none.
## _touch: the same for whoever plays with thumbs.
const WORDS: Dictionary = {
	"begin": "PRESS JUMP  (Z, SPACE OR A)", "keys": "X CUT   C GREAT CUT   F GUARD   V THROW",
	"won": "YOU WIN", "lost": "YOU LOSE", "draw": "DRAW", "again": "JUMP: AGAIN",
	"begin_touch": "TAP TO PLAY", "keys_touch": "", "again_touch": "TAP: AGAIN",
}

## The buttons on a phone, each one of a controller with the word that stands on it (kit/touch/tch_layout.gd): the way to walk and pause come by themselves.
const THUMBS: Array[Array] = [["X", "CUT"], ["B", "GREAT"], ["Y", "THROW"], ["LB", "GUARD"]]

const THINGS: Array = []                             # drawings that stand in the room: game/thing.gd
const MUSIC: String = "res://game/tune.res"          # made from game/tune.txt, see there. "" for none


static func room() -> GameRoom:
	return GameRing.new()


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
