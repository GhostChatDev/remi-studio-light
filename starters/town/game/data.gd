class_name GameData
extends RefCounted
## Every number and word of this game. Change, save, press play. What each does to the feel: GUIDE.md. The town itself: game/town.json.

## Metres, seconds. jump: how high; rise: seconds to the top; fall: so much faster down; fast: so much quicker while the run button is held.
static var HERO: Dictionary = {
	"hp": 1, "speed": 4.6, "fast": 1.55, "quick": 34.0, "stop": 40.0, "turn": 14.0,
	"jump": 1.35, "rise": 0.34, "fall": 1.5, "cut": 0.5, "coyote": 0.10, "buffer": 0.13, "near": 1.9}      # near: metres to the one he talks to
## The day is as long as the test walker needs for all letters, times this. easy (switched on the title): the night waits.
static var DAY: float = 2.6
static var STARS: Array[float] = [0.5, 0.75]     # three stars before this part of the day is gone, two before that one

const TILE: float = GameTown.T
static var PLACE: String = "res://game/town.json"
## true: gray boxes without trees, faces and colours, to try a place before it is dressed. What one bumps into is the same.
static var GRAY: bool = false
## true: brush strokes over the finished picture, 3D only, the words stay sharp (strokes.gdshader). It costs a phone more.
static var STROKES: bool = false

const COLOURS: Dictionary = {
	"earth": Color("#a9825c"), "stone": Color("#9aa0ab"), "foam": Color("#d8f4ff"), "low": Color("#e8f4e4"), "wood": Color("#8a5a3a"), "timber": Color("#5b3a2c"),
	"coin": Color("#ffc83c"), "light": Color("#ffe27a"), "ink": Color("#26162c"), "paper": Color("#fff8ea"), "hurt": Color("#e8524a"), "gray": Color("#b9bdc6"), "letter": Color("#fff4d6")}
const SNOW: Color = Color("#f6faff")
const SNOW_SHADE: Color = Color("#8fa6d6")      # snow in the shade is blue
const SEASONS: Dictionary = {      # grass, leaf (dark and light), way, plaster of the houses, snow on the roofs
	"spring": {"grass": Color("#86c765"), "leaf": Color("#4d9a49"), "leaf_2": Color("#86c44e"), "way": Color("#d9c39a"), "wall": Color("#f4e6cc"), "white": 0.0},
	"autumn": {"grass": Color("#b7b356"), "leaf": Color("#cc6a2c"), "leaf_2": Color("#eaa53c"), "way": Color("#cfae83"), "wall": Color("#f0dcc0"), "white": 0.0},
	"snow": {"grass": Color("#eef4fb"), "leaf": Color("#3f7a63"), "leaf_2": Color("#e6f0f8"), "way": Color("#c3c9d8"), "wall": Color("#e9dccb"), "white": 1.0},
	"sand": {"grass": Color("#e6c98a"), "leaf": Color("#6f9a4a"), "leaf_2": Color("#a0bf5c"), "way": Color("#c99f6c"), "wall": Color("#f6e3bd"), "white": 0.0}}
const ROOFS: Dictionary = {"red": Color("#c8503c"), "blue": Color("#4a78b8"), "green": Color("#4f9070"), "yellow": Color("#e0a83c"), "brown": Color("#8d5a44")}
## The time of day. down, round: degrees of the sun; lamps: how bright lanterns and windows shine.
const SKIES: Dictionary = {
	"day": {"down": -50.0, "round": -40.0, "sun": Color("#fff4e0"), "top": Color("#7fc0e2"), "low": Color("#c4e2ee"), "water": Color("#3f9fd0"), "lamps": 0.0},
	"evening": {"down": -24.0, "round": -58.0, "sun": Color("#ffbe8a"), "top": Color("#6f6fb4"), "low": Color("#ffc890"), "water": Color("#5a78b4"), "lamps": 0.8},
	"night": {"down": -42.0, "round": 35.0, "sun": Color("#7f93d8"), "top": Color("#141c44"), "low": Color("#39508c"), "water": Color("#22396c"), "lamps": 1.5}}

static var BODY: String = "res://art/hero.glb"
## Other colours for parts of the hero, and of the people of the town: they are the two bodies of art/ in other clothes.
static var PAINT: Dictionary = {"coat": Color("#3b62a8"), "trim": Color("#ffc83c"), "scarf": Color("#fff4d6")}
const FOLK: Array[Dictionary] = [
	{"body": "foe", "coat": Color("#7a4a34"), "hair": Color("#e6dccb"), "shirt": Color("#d8c39c"), "plate": Color("#7a4a34")}, {"body": "hero", "coat": Color("#a8465a"), "hair": Color("#3a2a33"), "scarf": Color("#f0d8a8")},
	{"body": "foe", "coat": Color("#4c7a58"), "hair": Color("#a8512e"), "shirt": Color("#f0e6d0"), "plate": Color("#4c7a58")}, {"body": "hero", "coat": Color("#d8a03c"), "hair": Color("#7a4a2c"), "scarf": Color("#b8503c")},
	{"body": "hero", "coat": Color("#6a5a98"), "hair": Color("#d8d4e0"), "scarf": Color("#90b8c8")}, {"body": "foe", "coat": Color("#50607a"), "hair": Color("#2a2430"), "shirt": Color("#c8d0d8"), "plate": Color("#50607a")}]

## from .. to: metres in which the distance fades into the sky
const HAZE: Array[float] = [30.0, 105.0]
## far: metres from him; high: degrees from above; wide: how much one sees; turn: degrees a second with the right stick or Q and E; ahead: metres it looks where he runs
const CAMERA: Dictionary = {"far": 13.5, "high": 27.0, "wide": 45.0, "turn": 110.0, "soft": 6.0, "ahead": 1.4, "mouse": 0.18}

const WORDS: Dictionary = {
	"begin": "Press jump", "keys": "Walk  WASD or arrows     Run  C     Jump  Space     Talk  X     Look  Q  E", "begin_touch": "Tap to play",
	"won": "All letters are home", "lost": "The lamps are out", "again": "Jump: once more", "again_touch": "Tap: once more", "back": "Back to the post", "talk": "X", "talk_touch": "TALK",
	"start": "%d letters today. Ask people for the way!", "wrong": "%s: No letter for me? Another day, then."}
const THANKS: Array[String] = ["%s: From my sister! Thank you!", "%s: I waited all week for this.", "%s: You run faster than the wind!", "%s: Oh! He is coming home!", "%s: Here, a coin for the way."]
const THUMBS: Array[Array] = [["A", "JUMP"], ["X", "TALK"], ["B", "RUN"]]
const MUSIC: String = "town"              # a song of kit/sound/songs; "" for none
