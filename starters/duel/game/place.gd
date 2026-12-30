extends RefCounted
## THE PLACE behind the walls: a wooden bridge over a lake at night, a gate with two lamps, and a moon that is much too large. Made to be changed: colours, light, what stands and hangs there.
## See it moving (a screen; on Linux without one: xvfb-run -a in front). x and y: the corner of the picture in the room, 36 is where the camera stands:
##   godot --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 -s kit/stage/tools/film.gd -- place=res://game/place.gd out=shots/place x=60:200 y=36 steps=90 every=30
## Bake it for the game, a second, then import. Again after a change here, of PICTURE or of ROOM in data.gd:
##   godot --headless -s kit/stage/tools/stage.gd -- place=res://game/place.gd out=res://art/place
##   godot --headless --import
## Strokes are px as seen from the ground floor at its left end: x to the right, y 0 is the ground, what stands on it has a y below 0. A tone is a step of a
## ramp, 0 is the darkest. All words: kit/stage/stg_bake.gd, stg_strokes.gd, stg_hang.gd, stg_light.gd. Another place, a wood: kit/stage/places/wood.gd.

const RAMPS: Dictionary = {
	"air": ["#090c1e", "#111a34", "#1a2b4c", "#254163", "#355a78", "#4c788c", "#6d98a0", "#9abab4", "#cbdcc8", "#f4f4dc"],      # nearly everything, the bridge too: change this first
	"sun": ["#8a6a6a", "#c89c78", "#eccf94", "#faebbc", "#fffae0"],                                                             # the light itself
	"cloth": ["#3c1420", "#7c2c2c", "#c85c38", "#f8a850", "#ffe8a8"]}                                                             # paper lamps, and the paint of the gate
const TILE: int = GameData.TILE
const GROUND: int = 2 * TILE                 # so much of the picture lies under the feet
const LAMPS: Array[int] = [-62, 62]          # px from the middle of the gate; they hang on its lower beam and swing when somebody is hit hard

static var room := Vector2i(GameData.ROOM[0].length(), GameData.ROOM.size()) * TILE
static var floor_y: int = room.y - GameData.PICTURE.y          # y of the corner of the picture when the camera stands lowest


static func place() -> Dictionary:
	return {
		"size": [room.x, room.y], "picture": [GameData.PICTURE.x, GameData.PICTURE.y], "ramps": RAMPS,
		# Where the moon stands (pivot x; pivot y + long), how far its light goes, its shafts: [degrees from straight down, half width].
		"light": {"pivot": [GameData.PICTURE.x * 0.5, floor_y * 0.12 + GameData.PICTURE.y - 1790], "long": 1672.0, "turn": 2.0, "depth": 0.06, "rings": [58, 96, 150, 240], "cell": [4, 2],
			"rays": [[-30, 6], [-8, 5], [18, 7]], "ray": [66, 260]},
		# From far to near. depth: 0 stands still, 1 goes with the two.
		"layers": [
			_layer("sky", 0.03, _sky(), {"low": -1}),
			{"name": "moon", "depth": 0.06, "light": [-46, -46, 92, 92], "strokes": [{"ball": [0, 0, 42], "tone": "sun 2"}, {"ball": [0, 0, 40], "tone": "sun 3"}, {"ball": [-3, -3, 34], "tone": "sun 4"},
				{"ball": [14, 10, 8, 6], "tone": "sun 3"}, {"ball": [-16, 14, 5, 4], "tone": "sun 3"}, {"ball": [6, -18, 4, 3], "tone": "sun 3"}]},
			_layer("hills", 0.16, _hills()),
			_layer("shore", 0.42, _shore()),
			_layer("gate", 1.0, _gate(), {"top": 6, "takes": ["glow"]}),
			{"name": "things", "depth": 1.0, "top": 7, "hang": _things()},
			{"name": "motes", "dust": 26, "to": room.y - GROUND},
			{"name": "heroes", "actors": true},
			{"name": "wet", "water": [room.y - GROUND, 10], "squeeze": 3.0},
			_layer("reeds", 1.35, [{"do": [{"grass": [0, 46, 50], "n": 34, "tall": [8, 30], "tones": [0, 1], "seed": 3}, {"grass": [150, 176, 50], "n": 18, "tall": [6, 20], "tones": [0, 1], "seed": 9}], "at": [30, 0], "times": room.x / 260 + 2, "by": [260, 0]}], {"takes": []}),
		]}


## Puts strokes where they are seen from the ground, however deep the layer lies.
static func _layer(name: String, depth: float, strokes: Array, more: Dictionary = {}) -> Dictionary:
	return {"name": name, "depth": depth, "strokes": [{"do": strokes, "at": [0, roundi(floor_y * depth) + GameData.PICTURE.y - GROUND]}]}.merged(more)


static func _sky() -> Array:
	var out: Array = [{"rect": [0, -900, room.x, 1200], "tone": 2}, {"rect": [0, -108, room.x, 300], "tone": 3}, {"rect": [0, -66, room.x, 300], "tone": 4}]
	for c: Array in [[40, -112, 64, 4], [250, -104, 74, 4], [150, -84, 90, 3], [20, -62, 60, 3], [310, -70, 60, 3], [190, -124, 50, 3], [420, -100, 70, 4]]:      # x, y, half as wide, half as high
		out.append({"shape": [[c[0] - c[2], c[1]], [c[0] - c[2] * 0.3, c[1] - c[3]], [c[0] + c[2] * 0.4, c[1] - c[3] * 0.5], [c[0] + c[2], c[1]], [c[0] + c[2] * 0.2, c[1] + c[3] * 0.6]], "soft": true, "tone": 5})
	for i in 22:                               # stars
		out.append({"rect": [i * 97 % 520, -128 + i * 53 % 62, 1, 1], "tone": 7 if i % 3 else 8})
	return out


## Two rows of mountains, the lake before them with the path of the moon on it.
static func _hills() -> Array:
	var out: Array = [
		{"shape": [[-10, 60], [-10, -44], [34, -70], [64, -52], [96, -84], [140, -46], [186, -40], [226, -60], [262, -92], [300, -58], [340, -72], [400, -40], [460, -66], [460, 60]], "tone": 4},
		{"shape": [[96, -84], [88, -70], [98, -66], [104, -72], [112, -70]], "tone": 6}, {"shape": [[262, -92], [252, -78], [264, -72], [271, -78], [282, -76]], "tone": 6},      # snow
		{"shape": [[-10, 60], [-10, -26], [50, -40], [110, -26], [170, -30], [240, -44], [310, -26], [380, -36], [460, -24], [460, 60]], "soft": true, "tone": 3},
		{"rect": [0, -20, room.x, 120], "tone": 4}, {"rect": [0, -20, room.x, 1], "tone": 6}]
	for i in 26:                               # the light on the water
		out.append({"rect": [162 + (i * 37 % 41 - 20) * (6 + i) / 16, -18 + i / 2 * 2, 8 + i * 13 % 15, 1], "tone": "sun %d" % (1 + i % 3)})
	return out


## The near shore: pines at both sides, so that the middle stays open and light.
static func _shore() -> Array:
	var out: Array = []
	for one: Array in [[4, 62], [26, 84], [50, 58], [72, 40], [300, 44], [324, 66], [350, 90], [376, 60], [402, 76]]:      # x, how high
		var x: int = one[0]
		var high: int = one[1]
		out.append({"rect": [x - 1, -high * 0.3, 3, high * 0.3 + 40], "tone": 1})
		for k in 4:
			var y := -high * (0.16 + k * 0.2)
			var half := high * (0.26 - k * 0.055)
			out.append({"shape": [[x - half, y], [x, y - high * 0.30], [x + half, y], [x + half * 0.4, y - 2], [x, y + 1], [x - half * 0.4, y - 2]], "tone": [1, 2] if k < 3 else 2})
	out.append_array([{"shape": [[-10, 80], [-10, -12], [60, -16], [110, -6], [150, 2], [280, 2], [310, -8], [380, -16], [460, -12], [460, 80]], "soft": true, "tone": 2},
		{"grass": [0, 110, -10], "n": 40, "tall": [2, 7], "tones": [2, 3], "seed": 4}, {"grass": [300, 440, -10], "n": 40, "tall": [2, 7], "tones": [2, 3], "seed": 6}])
	return out


## The gate of the bridge in the middle, a railing to both sides, and the planks they stand on.
static func _gate() -> Array:
	var x := room.x / 2
	var out: Array = []
	for i in room.x / 48 + 1:                  # the railing
		out.append({"rect": [i * 48 - 2, -26, 4, 28], "tone": [2, 3]})
		out.append({"rect": [i * 48 - 3, -28, 6, 3], "tone": [3, 4]})
	out.append_array([{"rect": [0, -22, room.x, 3], "tone": [2, 3]}, {"rect": [0, -22, room.x, 1], "tone": 5}, {"rect": [0, -11, room.x, 2], "tone": 2}])
	for side: int in [-1, 1]:                  # two posts that lean a little to each other
		out.append({"shape": [[x + side * 92 - 5, 2], [x + side * 86 - 4, -104], [x + side * 86 + 4, -104], [x + side * 92 + 5, 2]], "tone": "cloth 1"})
		out.append({"line": [[x + side * 92 + 3, 0], [x + side * 86 + 2, -102]], "wide": [0.6, 0.6], "tones": ["cloth 2"]})
		out.append({"rect": [x + side * 92 - 8, -8, 16, 10], "tone": [2, 3]})
	out.append_array([
		{"rect": [x - 98, -88, 196, 6], "tone": "cloth 1"}, {"rect": [x - 98, -88, 196, 1], "tone": "cloth 2"},
		{"shape": [[x - 118, -112], [x - 60, -107], [x + 60, -107], [x + 118, -112], [x + 114, -102], [x + 60, -99], [x - 60, -99], [x - 114, -102]], "tone": 1},
		{"shape": [[x - 118, -112], [x - 60, -107], [x + 60, -107], [x + 118, -112], [x + 117, -110], [x + 60, -105], [x - 60, -105], [x - 117, -110]], "tone": 4},
		{"rect": [x - 8, -99, 16, 11], "tone": "cloth 1"}, {"rect": [x - 6, -98, 12, 9], "tone": "cloth 3"},
		{"rect": [0, 0, room.x, 200], "tone": 1}, {"rect": [0, 0, room.x, 2], "tone": [4, 5]}])
	return out


static func _things() -> Array:
	return LAMPS.map(func(x: int) -> Dictionary: return {"kind": "lamp", "at": [room.x / 2 + x, room.y - GROUND - 82], "long": 14, "wide": [0], "end": [
		[[[-5, 0], [5, 0], [7, 4], [7, 10], [5, 14], [-5, 14], [-7, 10], [-7, 4]], "cloth 3"], [[[-3, 3], [3, 3], [4, 7], [3, 11], [-3, 11], [-4, 7]], "cloth 4"], [[[-4, -2], [4, -2], [4, 0], [-4, 0]], "cloth 1"], [[[-4, 14], [4, 14], [4, 16], [-4, 16]], "cloth 1"]]})
