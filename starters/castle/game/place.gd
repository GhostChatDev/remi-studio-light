extends RefCounted
## THE PLACE behind the walls: halls with tall windows on two floors, and the moon behind them. Made to be changed: colours, light, what stands and hangs there.
## See it moving (a screen; on Linux without one: xvfb-run -a in front). x and y: the corner of the picture in the room, 306 is the ground floor:
##   godot --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 -s kit/stage/tools/film.gd -- place=res://game/place.gd out=shots/place x=0:900 y=306 steps=90 every=30
## Bake it for the game, a second, then import. Again after a change here, of PICTURE or of ROOM in data.gd:
##   godot --headless -s kit/stage/tools/stage.gd -- place=res://game/place.gd out=res://art/place
##   godot --headless --import
## Strokes are px as seen from the ground floor at its left end: x to the right, y 0 is the ground, what stands on it has a y below 0. A tone is a step of a
## ramp, 0 is the darkest. All words: kit/stage/stg_bake.gd, stg_strokes.gd, stg_hang.gd, stg_light.gd. Another place, a wood: kit/stage/places/wood.gd.

const RAMPS: Dictionary = {
	"air": ["#0c0a1e", "#17142f", "#241f47", "#352f62", "#4a4580", "#66639c", "#8a8cba", "#b4bcd8", "#dbe4ee", "#fbfaf0"],      # nearly everything, the walls of the castle too: change this first
	"sun": ["#3a3a6a", "#5a5a8a", "#8a92bc", "#c0cce0", "#e6eef4", "#fffbe8"],                                                        # the moon
	"cloth": ["#2c0c24", "#5a1834", "#942c40", "#c85a4c", "#f0a070"]}                                                             # what hangs: far from the colours of hero and foe
const TILE: int = GameData.TILE
const GROUND: int = 2 * TILE                 # so much of the picture lies under the feet

static var room := Vector2i(GameData.ROOM[0].length(), GameData.ROOM.size()) * TILE
static var floor_y: int = room.y - GameData.PICTURE.y          # y of the corner of the picture when the camera stands lowest


static func place() -> Dictionary:
	return {
		"size": [room.x, room.y], "picture": [GameData.PICTURE.x, GameData.PICTURE.y], "ramps": RAMPS,
		# Where the moon stands (pivot x; pivot y + long), how far its light goes, its shafts: [degrees from straight down, half width].
		"light": {"pivot": [GameData.PICTURE.x * 0.7, floor_y * 0.1 + GameData.PICTURE.y - 1800], "long": 1600.0, "turn": 3.0, "depth": 0.1, "rings": [44, 92, 170, 300], "cell": [8, 4],
			"rays": [[-58, 5], [-40, 7], [-20, 5], [6, 6], [34, 5]], "ray": [50, 420]},
		# From far to near. depth: 0 stands still, 1 goes with the hero.
		"layers": [
			_layer("sky", 0.06, _sky(), {"low": -1}),
			{"name": "moon", "depth": 0.1, "light": [-24, -24, 48, 48], "strokes": [{"ball": [0, 0, 20], "tone": "sun 3"}, {"ball": [0, 0, 18], "tone": "sun 4"}, {"ball": [-3, -3, 14], "tone": "sun 5"}, {"ball": [6, 5, 3], "tone": "sun 3"}, {"ball": [-6, 6, 2], "tone": "sun 3"}]},
			_layer("town", 0.2, _town()),
			_layer("hall", 0.5, _hall()),
			{"name": "things", "depth": 1.0, "top": 6, "hang": _things()},
			{"name": "motes", "dust": 80, "to": room.y - GROUND},
			{"name": "heroes", "actors": true},
			{"name": "wet", "water": [room.y - GROUND, 10], "squeeze": 3.0},
		]}


## Puts strokes where they are seen from the ground floor, however deep the layer lies.
static func _layer(name: String, depth: float, strokes: Array, more: Dictionary = {}) -> Dictionary:
	return {"name": name, "depth": depth, "strokes": [{"do": strokes, "at": [0, roundi(floor_y * depth) + GameData.PICTURE.y - GROUND]}]}.merged(more)


static func _sky() -> Array:
	var clouds: Array = [[70, -150, 80, 5], [260, -196, 110, 4], [340, -104, 90, 5], [470, -168, 80, 5], [150, -60, 90, 3]].map(func(c: Array) -> Dictionary:      # x, y, half as wide, half as high
		return {"shape": [[c[0] - c[2], c[1]], [c[0] - c[2] * 0.3, c[1] - c[3]], [c[0] + c[2] * 0.4, c[1] - c[3] * 0.6], [c[0] + c[2], c[1]], [c[0] + c[2] * 0.2, c[1] + c[3] * 0.5]], "soft": true, "tone": 5})
	return [
		{"rect": [0, -1200, room.x, 1400], "tone": 3}, {"rect": [0, -150, room.x, 400], "tone": 4}, {"rect": [0, -56, room.x, 300], "tone": 5},
		{"do": clouds, "at": [0, 0], "times": room.x / 500 + 1, "by": [500, 0]}]


## Roofs far below, and the other towers of the castle.
static func _town() -> Array:
	return [{"do": [
		{"rect": [96, -210, 34, 400], "tone": [3, 4]}, {"shape": [[90, -210], [113, -262], [136, -210]], "tone": 3}, {"rect": [109, -190, 6, 14], "tone": 7},
		{"rect": [300, -150, 24, 320], "tone": [3, 4]}, {"shape": [[295, -150], [312, -190], [329, -150]], "tone": 3}, {"rect": [308, -134, 5, 10], "tone": 7},
		{"shape": [[-10, 200], [-10, -44], [60, -64], [150, -48], [240, -70], [330, -46], [430, -62], [510, -44], [510, 200]], "soft": true, "tone": 3}],
		"at": [0, 0], "times": room.x / 500 + 1, "by": [500, 0]}]


## The back wall of the halls: a row of tall windows on each floor. A tone of two numbers: lit from the left, lit from the right.
static func _hall() -> Array:
	var window := func(top: int, sill: int) -> Array: return [
		{"arch": [56, 25, top, sill], "ribs": [[0, 2, [2, 4]], [2, 6, 3], [6, 8, 1]], "sharp": 1.2, "hole": true},
		{"rect": [55, top - 26, 2, sill - top + 26], "tone": 1}, {"rect": [31, top + 14, 50, 2], "tone": 1}, {"rect": [27, sill, 58, 4], "tone": [3, 4]}, {"rect": [27, sill, 58, 1], "tone": 5}]
	return [
		{"rect": [0, -640, room.x, 900], "tone": 2},
		{"joints": [0, -640, room.x, 660], "brick": [26, 13], "on": [2], "tone": 1, "seed": 5},
		{"mould": [room.x / 2, -146, room.x / 2], "rows": [[2, 0, 5], [4, 0, 3], [2, 0, 1]]},
		{"do": window.call(-88, -24) + window.call(-256, -186), "at": [0, 0], "times": room.x / 112 + 1, "by": [112, 0]},
		{"do": [{"rect": [-7, -640, 14, 660], "tone": [2, 3]}, {"rect": [-7, -640, 2, 660], "tone": 4}, {"rect": [-10, -152, 20, 5], "tone": [3, 4]}, {"rect": [-10, -10, 20, 14], "tone": [3, 4]}, {"rect": [-10, -10, 20, 1], "tone": 5}], "at": [0, 0], "times": room.x / 112 + 1, "by": [112, 0]},
		{"rect": [0, 0, room.x, 220], "tone": 1}, {"rect": [0, 0, room.x, 1], "tone": 3}]


## Under every l of ROOM a lamp, under every w a cloth. They swing when somebody lands or strikes near them.
static func _things() -> Array:
	var out: Array = []
	var map := ActMap.make(GameData.ROOM, TILE)
	for letter: String in ["l", "w"]:
		for at: Vector2 in map.spawns.get(letter, []):
			var plank := map.kind(int(at.x) / TILE, int(at.y) / TILE - 2) == ActMap.ONE_WAY
			out.append({"at": [at.x, at.y - TILE * (2 if plank else 1) + (4 if plank else 0)]}.merged({"kind": "lamp", "long": 62} if letter == "l"
				else {"kind": "cloth", "long": 84, "tones": ["cloth 2", "cloth 1", "cloth 3", "cloth 2", "cloth 1", "cloth 3", "cloth 2"]}))
	map.free()
	return out
