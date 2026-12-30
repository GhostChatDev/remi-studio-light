extends RefCounted
## THE PLACE behind the roof: a town at night in the rain. Made to be changed: colours, moon, houses, chimneys.
## See it moving (a screen; on Linux without one: xvfb-run -a in front). x and y: the corner of the picture in the room, 306 is the lowest:
##   godot --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 -s kit/stage/tools/film.gd -- place=res://game/place.gd out=shots/place x=0:900 y=306 steps=90 every=30
## Bake it for the game, a second, then import. Again after a change here, of PICTURE or of ROOM in data.gd:
##   godot --headless -s kit/stage/tools/stage.gd -- place=res://game/place.gd out=res://art/place
##   godot --headless --import
## Strokes are px as seen from the lowest roof at its left end: x to the right, y 0 is that roof, what stands on it has a y below 0. A tone is a step of a
## ramp, 0 is the darkest. All words: kit/stage/stg_bake.gd, stg_strokes.gd, stg_hang.gd, stg_light.gd.

const RAMPS: Dictionary = {
	"air": ["#070a1a", "#0e1530", "#17244a", "#233a66", "#335580", "#4d789b", "#76a0b4", "#a4c6cc", "#d2e6e0", "#f4fcf4"],      # nearly everything, the roofs too: change this first
	"sun": ["#26305e", "#4a5c94", "#8094c4", "#b4c8e4", "#dcecf8", "#ffffff"],                                                    # the moon
	"cloth": ["#3a1a30", "#7a3040", "#d06a3c", "#ffb454", "#fff0b0"]}                                                             # windows, where somebody is awake
const TILE: int = GameData.TILE
const GROUND: int = 2 * TILE                 # so much of the picture lies under the feet

static var room := Vector2i(GameData.ROOM[0].length(), GameData.ROOM.size()) * TILE
static var floor_y: int = room.y - GameData.PICTURE.y          # y of the corner of the picture when the camera stands lowest


static func place() -> Dictionary:
	return {
		"size": [room.x, room.y], "picture": [GameData.PICTURE.x, GameData.PICTURE.y], "ramps": RAMPS,
		# Where the moon stands (pivot x; pivot y + long), how far its light goes, its shafts: [degrees from straight down, half width].
		"light": {"pivot": [352, floor_y * 0.12 + GameData.PICTURE.y - 1808], "long": 1600.0, "turn": 2.0, "depth": 0.02, "rings": [40, 92, 180, 320], "cell": [2, 2],
			"rays": [[-34, 6], [-12, 4], [16, 7]], "ray": [50, 300]},
		# From far to near. depth: 0 stands still, 1 goes with the hero.
		"layers": [
			_round("sky", 0.03, 700, _sky(), {"low": -1}),
			{"name": "moon", "depth": 0.02, "light": [-24, -24, 48, 48], "strokes": [{"ball": [0, 0, 20], "tone": "sun 3"}, {"ball": [0, 0, 18], "tone": "sun 4"}, {"ball": [-2, -2, 13], "tone": "sun 5"},
				{"ball": [6, 5, 4], "tone": "sun 4"}, {"ball": [-7, 7, 3], "tone": "sun 4"}]},
			_round("town", 0.14, 720, _town(), {"top": 5}),
			_round("roofs", 0.34, 900, _roofs(), {"top": 6}),
			_round("near", 0.62, 1200, _near(), {"top": 6, "takes": ["glow"]}),
			{"name": "things", "depth": 1.0, "top": 7, "hang": _things()},
			{"name": "motes", "dust": 24, "to": room.y - GROUND},
			{"name": "heroes", "actors": true},
			{"name": "wet", "water": [room.y - GROUND, 14], "squeeze": 2.6, "glitter": "sun"},
			_round("rail", 1.35, 1300, _rail(), {"takes": []})]}


## A layer that goes round: what hangs over its end comes in again at its beginning. A drift that nobody sees keeps it going round.
static func _round(name: String, depth: float, wide: int, strokes: Array, more: Dictionary = {}) -> Dictionary:
	return {"name": name, "depth": depth, "wide": wide, "drift": 0.00001,
		"strokes": [{"do": strokes, "at": [-wide, roundi(floor_y * depth) + GameData.PICTURE.y - GROUND], "times": 3, "by": [wide, 0]}]}.merged(more)


static func _sky() -> Array:
	var out: Array = [{"rect": [0, -1200, 700, 1500], "tone": 2}, {"rect": [0, -92, 700, 300], "tone": 3}]
	for c: Array in [[60, -196, 90, 7, 3], [240, -170, 120, 8, 3], [430, -206, 100, 7, 3], [590, -164, 100, 8, 3], [140, -130, 110, 6, 3], [360, -118, 130, 6, 3], [600, -110, 90, 5, 3], [330, -186, 60, 4, 3]]:      # x, y, half as wide, half as high, tone
		out.append({"shape": [[c[0] - c[2], c[1]], [c[0] - c[2] * 0.4, c[1] - c[3]], [c[0], c[1] - c[3] * 0.4], [c[0] + c[2] * 0.4, c[1] - c[3]], [c[0] + c[2], c[1]], [c[0] + c[2] * 0.2, c[1] + c[3] * 0.6]], "soft": true, "tone": c[4]})
	return out


## The far town: gables one beside the other, a tower with a clock, few windows with light.
static func _town() -> Array:
	var out: Array = []
	for i in 12:
		var x := i * 60 + i * 7 % 3 * 6
		var high := 40 + i * 5 % 4 * 14
		out.append({"shape": [[x, 200], [x, -high], [x + 24, -high - 22], [x + 48, -high], [x + 48, 200]], "tone": 3})
		out.append({"rect": [x + 34, -high - 26, 6, 18], "tone": 3})
	out.append_array([{"rect": [306, -132, 26, 200], "tone": 3}, {"shape": [[302, -130], [319, -164], [336, -130]], "tone": 3}, {"ball": [319, -112, 7], "tone": "cloth 3"}, {"line": [[319, -112], [319, -117]], "wide": [0.6, 0.6], "tones": [1]}])
	for i in 9:
		out.append({"rect": [i * 83 % 700 + 12, -34 - i * 31 % 40, 3, 5], "tone": "cloth %d" % (2 + i % 2)})
	out.append({"rect": [0, -16, 720, 300], "tone": 2})
	return out


static func _house(x: int, wide: int, high: int, wall: int, roof: int) -> Array:
	return [
		{"rect": [x, -high, wide, 400], "tone": wall},
		{"shape": [[x - 7, -high], [x + 14, -high - 34], [x + wide - 14, -high - 34], [x + wide + 7, -high]], "tone": roof},
		{"joints": [x - 6, -high - 33, wide + 12, 32], "brick": [9, 6], "on": [roof], "tone": roof - 1, "seed": x},
		{"rect": [x + 13, -high - 35, wide - 26, 2], "tone": [roof + 2, roof + 1]}, {"rect": [x - 7, -high - 1, wide + 14, 2], "tone": roof - 1}]


static func _chimney(x: int, y: int, wide: int, high: int, tone: int) -> Array:
	return [{"rect": [x, y - high, wide, high + 6], "tone": tone}, {"rect": [x, y - high, 2, high + 4], "tone": [tone + 1, tone]}, {"rect": [x + wide - 2, y - high, 2, high + 4], "tone": [tone, tone + 1]},
		{"joints": [x, y - high, wide, high], "brick": [6, 4], "on": [tone], "tone": tone - 1, "seed": x}, {"rect": [x - 2, y - high - 3, wide + 4, 4], "tone": tone + 1}]


static func _window(x: int, y: int, lit: bool) -> Array:
	return [{"rect": [x - 2, y - 2, 14, 20], "tone": 1}, {"rect": [x, y, 10, 16], "tone": "cloth 3" if lit else 2}, {"rect": [x + 4, y, 2, 16], "tone": 1}, {"rect": [x, y + 7, 10, 2], "tone": 1}] + ([{"rect": [x, y, 10, 3], "tone": "cloth 2"}] if lit else [])


static func _roofs() -> Array:
	var out: Array = []
	for h: Array in [[20, 130, 40], [170, 110, 68], [300, 150, 30], [470, 120, 58], [610, 130, 36], [760, 120, 62]]:
		out.append_array(_chimney(h[0] + h[1] - 40, -h[2] - 30, 12, 24, 4) + _chimney(h[0] + 24, -h[2] - 30, 9, 15, 4))
		out.append_array(_house(h[0], h[1], h[2], 3, 4))
		for i in 3:
			out.append_array(_window(h[0] + 16 + i * 34, -h[2] + 12, (h[0] / 10 + i) % 4 == 0))
	return out


## Close behind him: a water tank on legs, pipes with collars, big chimneys, a line for washing that somebody forgot.
static func _near() -> Array:
	var out: Array = _house(40, 230, 6, 2, 3) + _house(420, 260, 22, 2, 3) + _house(840, 260, 10, 2, 3)
	out.append_array(_chimney(92, -36, 26, 66, 3) + _chimney(560, -52, 30, 58, 3) + _chimney(604, -52, 22, 40, 3) + _chimney(1010, -40, 28, 74, 3))
	for x: int in [310, 356]:                             # the tank
		out.append({"line": [[x, 60], [x, -58]], "wide": [2, 2], "tones": [2, 4, 2]})
	out.append_array([{"line": [[310, -8], [356, -50]], "wide": [1, 1], "tones": [3]}, {"line": [[356, -8], [310, -50]], "wide": [1, 1], "tones": [3]}, {"rect": [300, -62, 66, 5], "tone": 4},
		{"rect": [304, -112, 58, 50], "tone": 3}, {"rect": [304, -112, 5, 50], "tone": [5, 3]}, {"rect": [357, -112, 5, 50], "tone": [3, 5]}, {"rect": [304, -100, 58, 2], "tone": 4}, {"rect": [304, -78, 58, 2], "tone": 4},
		{"shape": [[298, -111], [333, -134], [368, -111]], "tone": 4}, {"line": [[298, -112], [333, -134], [368, -112]], "wide": [1, 1, 1], "tones": [6]}])
	for y: int in [-30, -20]:                               # pipes along the roofs
		out.append({"line": [[660, y], [860, y]], "wide": [4, 4], "tones": [5, 4, 3, 2]})
		for x in range(680, 860, 44):
			out.append({"rect": [x, y - 6, 6, 12], "tone": 4})
	out.append_array([{"line": [[770, -20], [770, -96], [790, -110], [840, -110]], "wide": [4, 4, 4, 4], "tones": [2, 4, 5, 3]}, {"rect": [764, -60, 12, 6], "tone": 5}])
	out.append_array([{"line": [[134, -92], [200, -78], [310, -98]], "wide": [0.7, 0.7, 0.7], "tones": [4]}])
	for w: Array in [[170, 26], [204, 20], [232, 30]]:
		out.append({"shape": [[w[0], -83], [w[0] + 20, -82], [w[0] + 18, -82 + w[1]], [w[0] + 9, -84 + w[1]], [w[0] + 1, -80 + w[1]]], "tone": 4})
	return out


## Before everything: a railing now and then, black.
static func _rail() -> Array:
	var out: Array = []
	for from: int in [180, 820]:
		for i in 9:
			out.append({"line": [[from + i * 22, 90], [from + i * 22, 30]], "wide": [1.5, 1.5], "tones": [0]})
		out.append({"line": [[from - 8, 30], [from + 190, 30]], "wide": [2.5, 2.5], "tones": [0, 1]})
		out.append({"line": [[from - 8, 44], [from + 190, 44]], "wide": [1.2, 1.2], "tones": [0]})
	return out


## Under every l of ROOM a lamp. It swings when somebody lands or shoots near it.
static func _things() -> Array:
	var out: Array = []
	var map := ActMap.make(GameData.ROOM, TILE)
	for at: Vector2 in map.spawns.get("l", []):
		var plank := map.kind(int(at.x) / TILE, int(at.y) / TILE - 2) == ActMap.ONE_WAY or map.kind(int(at.x) / TILE, int(at.y) / TILE - 1) == ActMap.ONE_WAY
		out.append({"at": [at.x, at.y - TILE + (4 if plank else 0)], "kind": "lamp", "long": 40})
	map.free()
	return out
