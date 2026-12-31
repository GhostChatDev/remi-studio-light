class_name GameData
extends RefCounted
## Every number, word and place of this game. Change, save, press play. What each does to the feel: GUIDE.md.

## Metres, seconds. jump: how high; rise: seconds to the top; fall: so much faster down; coyote, buffer: how late and how early a jump still counts.
static var HERO: Dictionary = {
	"hp": 6, "speed": 5.4, "quick": 42.0, "stop": 55.0, "turn": 14.0,
	"jump": 1.75, "rise": 0.36, "fall": 1.55, "cut": 0.45, "coyote": 0.10, "buffer": 0.13,
	"dash": 11.0, "dash_time": 0.26, "dash_rest": 0.35, "safe": 0.8,        # safe: seconds after a blow in which nothing hurts
}
## X, X, X. clip: his move; hit: from .. to of it (0..1) the blade cuts; far, wide: metres and degrees before him; push: how far they fly; next: from here on the next blow may begin.
const BLOWS: Array[Dictionary] = [
	{"clip": "sword_1", "hit": [0.25, 0.6], "far": 2.3, "wide": 130.0, "damage": 1, "push": 3.0, "step": 3.0, "next": 0.62, "stop": 0.05},
	{"clip": "sword_2", "hit": [0.25, 0.6], "far": 2.3, "wide": 150.0, "damage": 1, "push": 3.0, "step": 3.0, "next": 0.62, "stop": 0.05},
	{"clip": "sword_3", "hit": [0.35, 0.7], "far": 2.6, "wide": 170.0, "damage": 2, "push": 8.0, "step": 5.0, "next": 0.95, "stop": 0.10},
]
static var FOE: Dictionary = {"hp": 4, "speed": 2.6, "sees": 9.0, "near": 2.0, "warn": 0.62, "far": 2.5, "wide": 90.0, "damage": 1, "rest": 1.1, "push": 6.0, "stun": 0.35}

const TILE: float = 2.0
const STEP: float = 1.0
## Three lands. land: seen from above, one sign is a square of TILE metres; 0..9: ground so many steps of STEP high, ~ water. One row lies one square nearer to us than the row before.
## things: what stands on it, the same squares. P hero, f foe, G the light he wants, o coin, T tree, H house, B barrel (breaks), C chest (opens), L lantern, . nothing. 1 2 3 ...: the way the test player walks.
const ISLES: Dictionary = {
	"isles": {"says": "two islands and a jump between them",
		"land": [
			"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
			"~~~3333322~~~~~~~~~44444~~~~~~",
			"~~33333222111~~~~~~44444~~~~~~",
			"~33333222111111~~~~34444~~~~~~",
			"~11111111111111~~~~33333~~~~~~",
			"~11111111111111~~1~22333~~~~~~",
			"~11111111111111111~2222222~~~~",
			"~11111111111111111~11112222~~~",
			"~11111111111111~~1~11111222~~~",
			"~~111111111111~~~~~11111111~~~",
			"~~~1111111111~~~~~~~111111~~~~",
			"~~~~~1111~~~~~~~~~~~~~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
		],
		"things": [
			"..............................",
			"...o.C.T............T..T......",
			"...o...T..............G.......",
			"..T..........T.......7........",
			".......B......................",
			"..H.......f........6..o.......",
			".......P.L..1...2.....L.......",
			"................o..3.....o....",
			".......o..B........o...f.5....",
			"...T.....o..T......T.4........",
			"....T....o............T.......",
			"..............................",
			"..............................",
		]},
	"tower": {"says": "round and up, to the top",
		"land": [
			"~~~~~~~~~~~~~~~~~~",
			"~~~~444555~~~~~~~~",
			"~~444445556666~~~~",
			"~~33~~~~~~666~~~~~",
			"~~33~~88~~~77~~~~~",
			"~~22~~88~~~77~~~~~",
			"~~22~~~88887~~~~~~",
			"~~211~~~~~~~~~~~~~",
			"~~1111111111~~~~~~",
			"~~~1111111111~~~~~",
			"~~~~11111111~~~~~~",
			"~~~~~~~~~~~~~~~~~~",
		],
		"things": [
			"..................",
			".....T..o.........",
			"....4...5f.6......",
			"..................",
			"..3....G....o.....",
			"..o........7......",
			"..2....9o8........",
			"..................",
			"...1..T..B........",
			".....P..f..L......",
			"......o..o........",
			"..................",
		]},
	"village": {"says": "houses, coins and hammers",
		"land": [
			"~~~~~~~~~~~~~~~~~~~~~~~~",
			"~~~~~2222222~~~~~~~~~~~~",
			"~~~22222233332222~~~~~~~",
			"~~1111122333332221111~~~",
			"~111111112222221111111~~",
			"~111111111111111111111~~",
			"~1111111111111111~~111~~",
			"~111111111111111~~~~111~",
			"~1111111111111111~~1111~",
			"~~11111111111111111111~~",
			"~~~111111111111111111~~~",
			"~~~~~~1111111111111~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~~~",
		],
		"things": [
			"........................",
			"......T..o..............",
			"...T.....G..T...o.......",
			".........5..............",
			"..H....T.4...T..H...T...",
			"..........o.............",
			"....o..L.3..L..f...o....",
			".....................T..",
			"..H..f...2...B.....C....",
			"......o......o..........",
			"....T..P.1.......H......",
			".......o...o............",
			"........................",
		]},
}
## The one that is played.
static var ISLE: String = "isles"
static var LAND: Array = ISLES[ISLE].land
static var THINGS: Array = ISLES[ISLE].things
const THING: Dictionary = {        # sign -> [model, width of what one bumps into (0: walks through), height, turned by]
	"T": ["tree", 0.5, 3.0, 0.0], "H": ["old_house", 3.0, 4.0, 0.0], "B": ["barrel", 0.8, 0.9, 0.0], "C": ["chest", 0.9, 0.8, 0.0], "L": ["lantern", 0.3, 1.8, 0.0]}

const COLOURS: Dictionary = {
	"grass": Color("#86c765"), "earth": Color("#b58a5e"), "stone": Color("#8f98a8"), "foam": Color("#d8f4ff"), "low": Color("#e8f4e4"),
	"coin": Color("#ffc83c"), "light": Color("#ffe27a"), "ink": Color("#26162c"), "paper": Color("#fff8ea"), "hurt": Color("#e8524a")}
## The time of day. down, round: degrees of the sun; lamps: how bright the lanterns shine on what is near them.
const SKIES: Dictionary = {
	"day": {"down": -50.0, "round": -40.0, "sun": Color("#fff4e0"), "top": Color("#7fc0e2"), "low": Color("#e8f4e4"), "water": Color("#3f9fd0"), "lamps": 0.0},
	"evening": {"down": -20.0, "round": -62.0, "sun": Color("#ffbe8a"), "top": Color("#6f6fb4"), "low": Color("#ffc890"), "water": Color("#5a78b4"), "lamps": 0.8},
	"night": {"down": -42.0, "round": 35.0, "sun": Color("#7f93d8"), "top": Color("#141c44"), "low": Color("#39508c"), "water": Color("#22396c"), "lamps": 1.5}}
static var SKY: String = "day"
## true: shafts of light, a sea that mirrors, haze and a soft distance (air.gd). It costs a phone more.
static var AIR: bool = false
## true: brush strokes over the finished picture, 3D only, the words stay sharp (strokes.gdshader). It costs a phone more.
static var STROKES: bool = false
## Who the hero is: a body made by tools/pictures/people.py of the studio. PAINT: other colours for parts of him: {"hair": Color("#4c7ad0"), "coat": ...}
static var BODY: String = "res://art/hero.glb"
static var PAINT: Dictionary = {}
## far: metres behind him; high: degrees from above; wide: how much one sees; turn: degrees a second with the right stick or Q and E; behind: how fast it comes behind him by itself (0: never); near: metres when he is only looked at
const CAMERA: Dictionary = {"far": 8.2, "high": 27.0, "wide": 48.0, "turn": 130.0, "behind": 0.55, "soft": 7.0, "near": 4.6, "mouse": 0.18}

const WORDS: Dictionary = {
	"begin": "Press jump", "keys": "Move  WASD or arrows     Jump  Space     Cut  X     Dash  C     Look  Q  E", "begin_touch": "Tap to play",
	"won": "The light is yours", "lost": "Down", "again": "Jump: once more", "again_touch": "Tap: once more"}
const THUMBS: Array[Array] = [["A", "JUMP"], ["X", "CUT"], ["B", "DASH"]]
const MUSIC: String = "town"              # a song of kit/sound/songs; "" for none
