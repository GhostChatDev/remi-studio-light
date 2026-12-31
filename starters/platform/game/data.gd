class_name GameData
extends RefCounted
## Every number, word and room of the game. Change here first. Lengths in px (a tile is TILE), speeds in px a step (60 steps are a second).

const NAME: String = "{{name}}"
const HINT: String = "Pull the lever, find the way out"
const START: String = "Jump to begin"
const WON: String = "You are out!"

const TILE: int = 24
const THUMBS: Array[Array] = [["A", "JUMP"]]      # a dash needs one too: ["B", "DASH"]
const BACK_STEPS: int = 24                 # from a fall to the next try

## Every name of ActFeel (kit/action/act_feel.gd) can stand here.
const HERO: Dictionary = {
	"size": Vector2i(14, 30),
	"run_speed": 2.4,
	"jump_height": 62.0,
	"corner": 4,                           # px he slips round an edge above his head; the rest of these fit his size, too
	"fall_max": 7.5,
	"wall_slide": 1.6,
	"wall_reach": 4,
	"kick_height": 52.0,
	"kick_speed": 3.2,
	"dash_speed": 4.6,
	"hurt_knock": Vector2(2.0, 2.8),
	"off": ["dash", "air_dash", "wall", "air_jump", "ledge", "ladder", "parry", "gun", "crouch"],      # a move he shall have: take its name out
	"chain": [], "air_chain": [], "specials": {},
}

## A room is a picture of text, 20 signs wide and 11 high.   # wall   - one-way floor   ^ spikes   = moving floor
## P he begins   G the way out   L lever (he touches it)   D door, open after the lever   o a light, for those who want all
const ROOMS: Array[Array] = [
	[
		"####################",
		"#..................#",
		"#..................#",
		"#..................#",
		"#...........o......#",
		"#.......o..........#",
		"#..........---.....#",
		"#..................#",
		"#......##.....#....#",
		"#.P....##.....#..G.#",
		"####################",
	], [
		"####################",
		"#..................#",
		"#..................#",
		"#..................#",
		"#.........o........#",
		"#..................#",
		"#.....o............#",
		"#............###...#",
		"#..........#####...#",
		"#.P...^^...#####^.G#",
		"####################",
	], [
		"####################",
		"#..............#...#",
		"#..............#...#",
		"#..............#...#",
		"#..............#...#",
		"#.....o....o...#...#",
		"#..............#...#",
		"#.........L....D...#",
		"#........###...D...#",
		"#.P...^..###...D.G.#",
		"####################",
	],
]

const SKY := Color("1b2a41")
const SKY_LOW := Color("3b5b74")
const HILL := Color("24384f")
const WALL := Color("324a5f")
const TOP := Color("7fb08a")
const SPIKE := Color("d7e3ea")
const LIGHT := Color("ffd977")
const DOOR := Color("c98a4b")
const HERO_SKIN := Color("8fd06b")
const HERO_COAT := Color("d9573f")
const TEXT := Color("f3efe2")
