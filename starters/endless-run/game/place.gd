extends RefCounted
## THE PLACE behind the way: a wood with a low sun that never ends. Every layer is painted once, `wide` px of it, and goes round for ever.
## Bake it for the game, a second, then import. Again after a change here, of PICTURE or of HIGH in data.gd:
##   godot --headless -s kit/stage/tools/stage.gd -- place=res://game/place.gd out=res://art/place
##   godot --headless --import
## Strokes are px: y 0 is the ground, what stands on it has a y below 0. A tone is a step of a ramp, 0 is the darkest. All words: kit/stage/stg_bake.gd.

const RAMPS: Dictionary = {
	"air": ["#0e0b1c", "#181a30", "#1d303e", "#295047", "#43704b", "#6f9450", "#a9b65a", "#dcd077", "#f7e9a8", "#fffbe2"],      # nearly everything, the ground too: change this first
	"sun": ["#3a1226", "#7a2230", "#c0432e", "#ef7d36", "#ffc463", "#fff1ba"],                                                    # the light itself, crates and planks
	"cloth": ["#241634", "#45264c", "#6e3c5e", "#9c5c6c", "#c98a80"]}
const GROUND: int = 2 * GameData.TILE        # so much of the picture lies under the feet

static var room := Vector2i(4 * GameData.PICTURE.x, GameRoad.HIGH * GameData.TILE)
static var floor_y: int = room.y - GameData.PICTURE.y          # y of the corner of the picture when the camera stands lowest
static var top: int = GROUND - GameData.PICTURE.y              # y of the upper edge of the picture then


static func place() -> Dictionary:
	return {
		"size": [room.x, room.y], "picture": [GameData.PICTURE.x, GameData.PICTURE.y], "ramps": RAMPS,
		"light": {"pivot": [GameData.PICTURE.x * 0.68, floor_y * 0.12 + GameData.PICTURE.y - 1750], "long": 1600.0, "turn": 5.0, "depth": 0.0, "rings": [40, 110, 210, 340],
			"rays": [[-64, 5], [-44, 6], [-14, 4], [14, 6], [38, 4], [60, 6]], "ray": [40, 420]},
		"layers": [
			_round("sky", 0.05, 900, [{"rect": [0, -1400, 900, 1800], "tone": 5}, {"rect": [0, -150, 900, 550], "tone": 6}] + _clouds(), {"takes": ["glow"], "low": 0, "top": 8}),
			{"name": "sun", "depth": 0.0, "light": [-34, -34, 68, 68], "strokes": [{"ball": [0, 0, 32], "tone": "sun 4"}, {"ball": [0, 0, 27], "tone": "sun 5"}]},
			_round("far", 0.25, 900, _crowns() + _trunks(9, 100, 6, [4, 4, 5], [4, 5], 5, -22), {"takes": ["ray"]}),
			_round("middle", 0.5, 1050, _trunks(6, 175, 12, [4, 3, 3, 2, 3], [2, 3, 3, 4], 9, -10) + [{"rect": [0, -10, 1050, 400], "tone": 3}], {"takes": ["ray"]}),
			_round("near", 0.8, 1500, _near(), {"takes": ["glow"], "top": 5, "low": 0}),
			{"name": "motes", "dust": 160, "to": room.y - GROUND},
			{"name": "heroes", "actors": true},
			_round("leaves", 1.4, 1400, _front(), {"takes": []})]}


## A layer that goes round: what hangs over its end comes in again at its beginning. A drift that nobody sees keeps it going round.
static func _round(name: String, depth: float, wide: int, strokes: Array, more: Dictionary) -> Dictionary:
	return {"name": name, "depth": depth, "wide": wide, "drift": 0.00001,
		"strokes": [{"do": strokes, "at": [-wide, roundi(floor_y * depth) + GameData.PICTURE.y - GROUND], "times": 3, "by": [wide, 0]}]}.merged(more)


static func _clouds() -> Array:
	return [[90, -210, 80, 6], [330, -246, 120, 5], [470, -176, 100, 6], [700, -222, 90, 6], [820, -160, 70, 4]].map(func(c: Array) -> Dictionary:      # x, y, half as wide, half as high
		return {"shape": [[c[0] - c[2], c[1]], [c[0] - c[2] * 0.3, c[1] - c[3]], [c[0] + c[2] * 0.4, c[1] - c[3] * 0.6], [c[0] + c[2], c[1]], [c[0] + c[2] * 0.2, c[1] + c[3] * 0.5]], "soft": true, "tone": 7 if c[1] > -200 else 6})


## Far crowns, one behind the other: the glow of the sun ends behind them and not in the open sky.
static func _crowns() -> Array:
	var out: Array = []
	for i in 30:
		out.append({"ball": [i * 30 + i * i * 7 % 13, -84 + i * 5 % 4 * 6, 24 + i * 3 % 4 * 4, 24], "tone": 5})
	for i in 30:
		out.append({"ball": [i * 30 + 9 + i * i * 5 % 11, -54 + i * 3 % 5 * 4, 22 + i * 7 % 4 * 3, 20], "tone": 4})
	out.append({"rect": [0, -54, 900, 400], "tone": 4})
	return out


## A row of trunks with crowns; `tones` from the left, crowns in `leaves`.
static func _trunks(n: int, by: int, wide: float, tones: Array, leaves: Array, seed_: int, ground: int) -> Array:
	var out: Array = []
	for i in n:
		var x: float = i * by + (i * 37 + seed_ * 11) % (by / 2)
		var w := wide * (0.7 + 0.2 * ((i * 5 + seed_) % 4))
		var lean := float((i * 7 + seed_) % 5 - 2) * wide * 0.5
		out.append({"line": [[x + lean * 0.5, top + 96], [x + w * 3.0, top + 56], [x + w * 6.0, top + 30]], "wide": [w * 0.4, w * 0.25, 0.6], "tones": [tones[0], tones[1]]})
		out.append({"line": [[x + lean, top - 160], [x + lean * 0.4, top + 110], [x, ground - 14], [x - w * 0.4, ground + 4]], "wide": [w * 0.55, w * 0.7, w, w * 1.7], "tones": tones})
	for i in n:
		var x: float = i * by + (i * 37 + seed_ * 11) % (by / 2)
		for up: int in 3:                                      # high enough for the highest jump
			out.append({"leaves": [x + wide * 2.0, top + 4 - up * 44, by * 0.62, 30 + wide], "n": 60, "size": [wide * 0.7 + 2, wide + 5], "thin": 0.5 if up == 0 else 0.9, "tones": leaves, "seed": seed_ + i + up * 40})
	out.append({"grass": [0, by * n, ground + 1], "n": by * n / 5, "tall": [3, 5 + wide], "tones": [tones[0], tones[1]], "seed": seed_})
	return out


## Two old trunks with bark go by close behind him, bushes at their feet, and a roof of leaves.
static func _near() -> Array:
	var out: Array = []
	for t: Array in [[330, 28, -8], [1050, 34, 14]]:
		var x: float = t[0]
		var w: float = t[1]
		out.append_array([
			{"line": [[x + t[2] * 0.6, top + 120], [x + w * 1.8, top + 62], [x + w * 4.0, top + 24]], "wide": [w * 0.34, w * 0.22, 2.0], "tones": [3, 2, 1]}, {"line": [[x + t[2] * 0.6, top + 90], [x - w * 1.8, top + 44], [x - w * 3.4, top + 18]], "wide": [w * 0.3, w * 0.2, 2.0], "tones": [1, 2, 3]},
			{"line": [[x + t[2], top - 160], [x + t[2] * 0.6, top + 100], [x, -60], [x - 4, 40]], "wide": [w * 0.62, w * 0.58, w * 0.72, w * 1.3], "tones": [2, 1, 2, 3, 2, 1, 2, 4, 3, 5]},
			{"leaves": [x + w * 2.4, -4, 46, 16], "n": 60, "size": [4, 8], "thin": 0.7, "tones": [1, 2, 2, 3], "seed": int(x)}, {"leaves": [x - w * 2.2, -2, 34, 12], "n": 40, "size": [4, 7], "thin": 0.7, "tones": [1, 2, 3], "seed": int(x) + 1}])
	for i in 19:
		for up: int in 3:
			out.append({"leaves": [i * 80 + 10, top - 2 + i % 3 * 3 - up * 40, 58, 22 + i * 5 % 13], "n": 70, "size": [5, 9], "thin": 0.5 if up == 0 else 0.9, "tones": [1, 1, 2, 3, "sun 1"] if i % 4 == 1 else [1, 1, 2, 3], "seed": 40 + i + up * 60})
	return out


static func _front() -> Array:
	return [{"leaves": [210, 56, 130, 14], "n": 70, "size": [7, 13], "tones": [0, 0, 0, 1], "seed": 21, "lean": 30}, {"leaves": [1050, 58, 160, 14], "n": 80, "size": [7, 13], "tones": [0, 0, 0, 1], "seed": 22, "lean": 30},
		{"leaves": [620, top - 10, 150, 14], "n": 60, "size": [7, 13], "tones": [0, 0, 1], "seed": 24}]
