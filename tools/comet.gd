extends RefCounted
## A hero of Comet Kit (its make_hero with "for": "2d", github.com/GhostChatDev/Comet-Kit) becomes a hero of a side-action game:
##   godot --headless -s tools/studio.gd -- hero knight comet=../knight-hero.json [weapon] [first]
## A Comet sheet has a few moves in rows (idle walk run jump strike dash hurt win), a game of ours asks for 56. So every clip is told here with what there is:
## CLIPS says from which move and which part of it, LACKS what stands in when even that is not there. idle, walk and strike are enough.
## All his pictures share one small set of colours; a dot takes the colour that covers most of its spot, and the line round him is the dark of what it runs along.
## Out come art/<name>.png and .json for SprSheet, with the places of hand, blade and feet measured in each picture. He keeps the weapon he was drawn with.

const HIGH: int = 80                     # px of the game, from sole to crown: as tall as our own heroes
const COLOURS: Dictionary = {1: 16, 2: 24}      # colours of the whole sheet, for a grain of 1 and 2: one set for all pictures, or they flicker
const LINE: float = 0.30                 # the thin line round him is the colour it runs along, so dark
const WIDE: int = 4096
const LACKS: Dictionary = {"walk": "idle", "run": "walk", "jump": "walk", "dash": "run", "hurt": "idle", "win": "idle"}
## Clip -> phase -> pictures. A word is a move and its part, 0 to 1 (backwards when the first is larger). Of the strike there are three parts by themselves:
## wind (until the arm is back), cut (from the contact on), rest. Behind it: turn=degrees (or turn=from:to), low=how much he crouches, flip (each second picture looks back), back (all of them).
const DOWN: Dictionary = {"startup": "wind 0-1", "active": "cut 0-1", "recovery": "rest 0-1"}
const UP: Dictionary = {"startup": "cut 1-1 back", "active": "cut 1-0 turn=-6:-34", "recovery": "wind 0.5-0 turn=-14:0"}      # he twists away, the blade behind him, and swings round and up
const THRUST: Dictionary = {"startup": "dash 0.1-0.34", "active": "dash 0.42-0.7", "recovery": "dash 0.8-1"}
const HEAVY: Dictionary = {"startup": "wind 0-1 turn=0:-14", "active": "cut 0-1 turn=14:10", "recovery": "rest 0-1 turn=8:0"}
const ROUND: Dictionary = {"startup": "wind 0-1", "active": "cut 0-1 flip", "recovery": "rest 0-1"}
const LOW: Dictionary = {"startup": "wind 0-1 low=0.8", "active": "cut 0-1 low=0.72 flip", "recovery": "rest 0-1 low=0.85"}
const CLIPS: Dictionary = {
	"idle": {"loop": "idle 0-1"}, "run": {"loop": "run 0-1"}, "start": {"active": "run 0-0.3 turn=4"}, "skid": {"active": "run 0.5-0.5 turn=-12"},
	"turn": {"active": "idle 0-0.2"}, "turned": {"active": "idle 0-0.4"}, "sheathed": {"loop": "idle 0-1"},
	"jump": {"active": "jump 0.4-0.6"}, "apex": {"active": "jump 0.6-0.72"}, "fall": {"loop": "jump 0.72-0.8"}, "wall_slide": {"loop": "jump 0.72-0.8 turn=-8"},
	"land": {"recovery": "jump 0.86-1"}, "land_hard": {"recovery": "jump 0.2-0.05 low=0.82"}, "crouch": {"loop": "idle 0-1 low=0.76"},
	"dash": {"active": "dash 0.42-0.75"}, "dash_end": {"recovery": "dash 0.82-1"}, "slip_past": {"active": "dash 0.5-0.75"},
	"duck_under": {"active": "dash 0.4-0.7 low=0.72"}, "lean_back": {"active": "hurt 0.12-0.4"},
	"hold_guard": {"loop": "dash 0.18-0.25"}, "held_blow": {"stun": "dash 0.18-0.25 turn=-7:0"}, "turn_away": {"active": "dash 0.1-0.25", "recovery": "dash 0.25-0"},
	"hurt": {"stun": "hurt 0.12-1"}, "ko": {"stun": "hurt 0.12-0.5 turn=0:-40"}, "flung_down": {"stun": "hurt 0.12-0.5 fall"},
	"lift_light": {"active": "win 0.1-0.4"}, "in_light": {"loop": "win 0.6-1"}, "sword_down": {"startup": "wind 0-1", "active": "cut 0-0.2 turn=38", "recovery": "rest 0-1"},
	"sword_1": DOWN, "sword_2": UP, "sword_3": HEAVY, "sword_final": HEAVY, "sword_up": UP, "sword_air": DOWN, "sword_air_2": UP, "sword_air_3": HEAVY,
	"flick_1": DOWN, "flick_2": UP, "mow": LOW, "draw_cut": DOWN, "hook_in": UP, "elbow": DOWN, "palm": THRUST, "stab": THRUST, "stab_far": THRUST, "run_through": THRUST,
	"shove": THRUST, "back_kick": THRUST, "flying_kick": THRUST, "rising_knee": UP, "high_kick": UP, "axe_kick": HEAVY, "ground_fist": HEAVY, "hip_throw": ROUND, "leg_sweep": LOW, "wheel_kick": ROUND}
const FALL: Array[float] = [-15.0, -45.0, -80.0, -90.0, -90.0]

var told: Array[String] = []
var _grain: int = 2                      # dots of the picture in one px: 2 when he was drawn tall enough
var _tall: float = 160.0                 # dots from sole to crown
var _moves: Dictionary = {}              # move -> [Image], cut to size, all on the same feet
var _feet: Vector2                       # in such a picture
var _body: Vector2i                      # its size
var _crown: float = 0.0                  # dots from his feet to the top of his hat, as he stands
var _dashes: bool = true                 # false: something stands in for his dash
var _blade: float = 0.0                  # dots from his hand to the tip, measured where he reaches farthest


## Reads the sheet at `from` and writes art/<name>.png and .json into the game. "" or what is wrong, in one sentence.
func bring(folder: String, name: String, from: String) -> String:
	var wrong := _read(from)
	if wrong != "":
		return wrong
	_strike()
	var like: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("art/hero.json")))      # how long our clips are
	var out := {"begins": true, "height_px": roundi(_tall / _grain), "grain": _grain, "steps": like.steps, "strides": {}, "times": {}, "clips": {}, "points": {}, "ways": {}}
	var made: Array[Dictionary] = []                # each picture once: {image, feet, points}
	var known := {}
	for clip: String in like.clips:
		var phases: Dictionary = CLIPS.get(clip, {})
		if phases == THRUST and not _dashes:
			phases = DOWN                                  # who only walks forward strikes nobody
		for list: String in ["clips", "times", "points"]:
			out[list][clip] = {}
		for phase: String in like.clips[clip]:
			var says: String = phases.get(phase, "idle 0-1")
			if not phases.has(phase):
				told.append("%s is not known here: he stands" % clip)
			var frames := _pictures(says, int(like.steps.get(clip, {}).get(phase, 12)))
			var rows: Array = []
			var marks: Array = []
			var when: Array = []
			for i in frames.size():
				var key := str(frames[i])
				if not known.has(key):
					known[key] = made.size()
					made.append(_make(frames[i]))
				rows.append(known[key])
				marks.append(made[known[key]].points)
				when.append(snappedf(float(i) / frames.size(), 0.0001))
			out.clips[clip][phase] = rows
			out.points[clip][phase] = marks
			out.times[clip][phase] = when
		if like.ways.has(clip):
			out.ways[clip] = _way(out, clip)
	out.strides["run"] = _stride(out)
	var spots := _pack(made, folder.path_join("art/%s.png" % name))
	if spots.is_empty():
		return "art/%s.png can not be written" % name
	for clip: String in out.clips:
		for phase: String in out.clips[clip]:
			out.clips[clip][phase] = out.clips[clip][phase].map(func(i: int) -> Array: return spots[i])
	var file := FileAccess.open(folder.path_join("art/%s.json" % name), FileAccess.WRITE)
	if file == null:
		return "art/%s.json can not be written" % name
	file.store_string(JSON.stringify(out) + "\n")
	return ""


func _read(from: String) -> String:
	var about: Variant = JSON.parse_string(FileAccess.get_file_as_string(from)) if FileAccess.file_exists(from) else null
	if not about is Dictionary or not about.has_all(["rows", "cell", "pivot"]):
		return "%s is no sheet of Comet Kit: give the .json that lies beside its picture (make_hero with \"for\": \"2d\")" % from.get_file()
	var damaged := _damage(about)
	if damaged != "":
		return "%s is damaged: %s" % [from.get_file(), damaged]
	var sheet := Image.load_from_file(from.get_basename() + ".png") if FileAccess.file_exists(from.get_basename() + ".png") else null
	if sheet == null or sheet.is_empty():
		return "%s.png is not beside it" % from.get_file().get_basename()
	sheet.convert(Image.FORMAT_RGBA8)
	var cell := Vector2i(int(about.cell[0]), int(about.cell[1]))
	var pivot := Vector2(about.pivot[0], about.pivot[1])
	for row: Dictionary in about.rows:
		var view: Variant = row.get("view")
		if view != null and not String(view).to_lower() in ["right", "side", "e", "east", "side_right"]:
			continue
		var clip: String = {"attack": "strike", "stand": "idle", "cheer": "win"}.get(row.clip, row.clip)
		_moves[clip] = []
		for i in int(row.frames):
			var box := Rect2i(Vector2i(i * cell.x, int(row.y)), cell)
			if not Rect2i(Vector2i.ZERO, sheet.get_size()).encloses(box):
				return "row %s goes past the edge of the picture" % clip
			_moves[clip].append(sheet.get_region(box))
	for must: String in ["idle", "strike"]:
		if not _moves.has(must) or _moves[must].is_empty():
			return "this sheet has no %s seen from the side. It has: %s" % [must, ", ".join(_moves.keys())]
	if _moves.strike.size() < 3:
		return "his strike has only %d picture%s. It needs three or more: back, hit, return" % [_moves.strike.size(), "" if _moves.strike.size() == 1 else "s"]
	# how tall is he? From the feet to the crown, near his middle, so that a raised blade does not count
	var first: Image = _moves.idle[0]
	var crown := pivot.y
	for y in int(pivot.y):
		var row_px := 0
		for x in range(int(pivot.x - cell.x * 0.08), int(pivot.x + cell.x * 0.08)):
			row_px += int(first.get_pixel(x, y).a > 0.5)
		if row_px > cell.x * 0.05:
			crown = y
			break
	var tall := pivot.y - crown
	if tall < 12:
		return "I can not see him: his first picture is empty over the feet"
	_grain = 2 if tall > HIGH * 1.75 else 1
	var k: float = HIGH * _grain / tall
	if k > 1.0:                                              # larger only in whole steps, or some dots are broader than others
		k = maxf(roundf(k), 1.0)
	elif k > 0.9:
		k = 1.0                                              # nearly right: every dot stays as it was painted
	_tall = tall * k
	if _grain == 1:
		told.append("he is %d px tall. \"height\": %d gives him twice as many dots" % [int(tall), HIGH * 2])
	_body = Vector2i(Vector2(cell) * k)
	_feet = pivot * k
	for clip: String in _moves:
		for im: Image in _moves[clip]:
			if absf(k - 1.0) > 0.01:
				_moves[clip][_moves[clip].find(im)] = _smaller(im) if k < 1.0 else _larger(im)
	_few()
	for clip: String in _moves:
		_moves[clip] = _moves[clip].map(_no_lonely)
	_dashes = _moves.has("dash")
	var stands: Image = _moves.idle[0]
	for y in range(int(_feet.y), -1, -1):
		for x in range(int(_feet.x - _tall * 0.12), int(_feet.x + _tall * 0.12)):
			if stands.get_pixel(x, y).a > 0.5:
				_crown = _feet.y - y
	var lacks := LACKS.keys().filter(func(m: String) -> bool: return not _moves.has(m))
	if not lacks.is_empty():
		told.append("he has no %s: others stand in" % ", ".join(lacks))
	for move: String in LACKS:                             # in this order, so that one can stand in for the next
		if not _moves.has(move):
			_moves[move] = _moves[LACKS[move]]
	return ""


## What in the numbers of a sheet cannot be, "" when all is well: a broken file is told here and not in the middle of the work.
func _damage(about: Dictionary) -> String:
	var number := func(n: Variant) -> bool: return (n is float or n is int) and is_finite(n)
	for pair: String in ["cell", "pivot"]:
		if not about[pair] is Array or about[pair].size() != 2 or not about[pair].all(number):
			return "%s has to be two numbers" % pair
	var cell := Vector2(about.cell[0], about.cell[1])
	if cell.x < 16 or cell.y < 16 or cell.x > 4096 or cell.y > 4096:
		return "a picture of %d x %d px" % [cell.x, cell.y]
	if about.pivot[0] < cell.x * 0.1 or about.pivot[0] > cell.x * 0.9 or about.pivot[1] < 1 or about.pivot[1] > cell.y:
		return "his feet (pivot) are not in his picture"
	if not about.rows is Array:
		return "rows has to be a list"
	for row: Variant in about.rows:
		if not row is Dictionary or not row.get("clip") is String or not number.call(row.get("frames")) or not number.call(row.get("y")) or row.frames < 1 or row.y < 0:
			return "a row without clip, frames or y"
	return ""


## Cuts the strike into wind, cut and rest: the contact is where he suddenly reaches far ahead, he is wound up
## where he looks least as he stands: the other hand may well reach ahead meanwhile.
func _strike() -> void:
	var all: Array = _moves.strike
	var ahead: Array = all.map(func(im: Image) -> int: return im.get_used_rect().end.x)
	var most: int = ahead.max()
	var contact := 1
	while contact < all.size() - 1 and ahead[contact] < most - _body.y * 0.06:
		contact += 1
	var last := contact
	while last < all.size() - 1 and ahead[last + 1] >= most - _body.y * 0.06:
		last += 1
	var back := maxi(contact - 1, 0)
	var least := -1
	for i in contact:
		var other := _unlike(all[i], _moves.idle[0])
		if other > least:
			least = other
			back = i
	_moves.wind = all.slice(0 if back < 1 else 1, back + 1)
	_moves.cut = all.slice(contact, last + 1)
	_moves.rest = [_moves.cut[-1]] + all.slice(mini(last + 1, all.size() - 1)) + [_moves.idle[0], _moves.idle[mini(1, _moves.idle.size() - 1)]]      # and he stands again
	var p: Dictionary = _find(_moves.cut[0], (_moves.cut[0] as Image).get_used_rect(), _feet, 1.0)
	_blade = Vector2(p.tip[0] - p.hand[0], p.tip[1] - p.hand[1]).length() * _grain


## In how many of the looked-at points one picture has something and the other has nothing.
func _unlike(a: Image, b: Image) -> int:
	var n := 0
	for y in range(0, mini(a.get_height(), b.get_height()), 3):
		for x in range(0, mini(a.get_width(), b.get_width()), 3):
			n += int((a.get_pixel(x, y).a > 0.5) != (b.get_pixel(x, y).a > 0.5))
	return n


## "dash 0.4-0.7 low=0.7" -> [[move, picture, turned by, low, flipped], ...], at most as many as the phase has steps.
func _pictures(says: String, steps: int) -> Array:
	var words := says.split(" ")
	var all: Array = _moves[words[0]]
	var a := words[1].get_slice("-", 0).to_float()
	var b := words[1].get_slice("-", 1).to_float()
	var first := roundi(a * (all.size() - 1))
	var last := roundi(b * (all.size() - 1))
	var list := range(first, last + (1 if last >= first else -1), 1 if last >= first else -1)
	var turn := Vector2.ZERO
	var low := 1.0
	for word in words.slice(2):
		var value := word.get_slice("=", 1)
		if word.begins_with("turn="):
			turn = Vector2(value.get_slice(":", 0).to_float(), value.get_slice(":", value.count(":")).to_float())
		elif word.begins_with("low="):
			low = value.to_float()
	if words[0] == "idle" and list.size() == all.size() and list.size() > 1 and all[0].get_data() == all[-1].get_data():
		list.pop_back()                                    # the first once more, for a round
	if "fall" in words:
		return range(FALL.size()).map(func(i: int) -> Array: return [words[0], list[mini(i, list.size() - 1)], FALL[i], 1.0, false] if i < 2 else ["idle", 0, FALL[i], 1.0, false])
	if "flip" in words and list.size() < 3:
		list = [list[0], list[0], list[-1]]
	while list.size() > steps:
		list.remove_at(list.size() / 2)
	var out: Array = []
	for i in list.size():
		out.append([words[0], list[i], lerpf(turn.x, turn.y, float(i) / maxi(list.size() - 1, 1)), low, "back" in words or "flip" in words and i % 2 == 1])
	return out


## Paints one picture: turned, lower, on the ground, with the dark line; and finds hand, blade, head and feet in it.
func _make(want: Array) -> Dictionary:
	var from: Image = _moves[want[0]][want[1]]
	var room := _body.y / 2
	var im := Image.create(_body.x + room * 2, _body.y + room * 2, false, Image.FORMAT_RGBA8)
	var feet := _feet + Vector2(room, room)
	var turn := deg_to_rad(float(want[2]))
	var used := from.get_used_rect()
	if turn == 0.0 and want[3] == 1.0 and not want[4]:
		im.blit_rect(from, Rect2i(Vector2i.ZERO, _body), Vector2i(room, room))
	else:
		var tall := _tall
		var hip := Vector2(0, -tall * 0.3)
		var bends := absf(turn) < 0.75                    # he leans from the hips and his feet stay; only who falls turns as a whole
		for y in im.get_height():
			for x in im.get_width():
				var at := Vector2(x + 0.5, y + 0.5) - feet
				if want[4]:
					at.x = -at.x
				at.y /= want[3]
				at = (at - hip).rotated(-turn * (smoothstep(0.10, 0.36, -at.y / tall) if bends else 1.0)) + hip + _feet
				if used.has_point(Vector2i(at)):
					im.set_pixel(x, y, from.get_pixelv(Vector2i(at)))
	var box := im.get_used_rect()
	if want[0] in ["jump", "hurt", "wind", "cut", "rest", "dash", "win"] or turn != 0.0:      # our game lifts and throws him itself: here he always stands on his feet
		feet.y = box.end.y
	var points := _find(im, box, feet, float(want[3]))
	var cut := im.get_region(box.grow(1))
	_line(cut)
	return {"image": cut, "feet": feet - Vector2(box.position) + Vector2.ONE, "points": points}


## Whole steps: a dot becomes a square of dots.
func _larger(im: Image) -> Image:
	var out := im.duplicate() as Image
	out.resize(_body.x, _body.y, Image.INTERPOLATE_NEAREST)
	return out


## Smaller without mixing: each dot takes the colour that covers most of its spot. What stands out from its surroundings counts three times, or eyes are lost.
func _smaller(im: Image) -> Image:
	var out := Image.create(_body.x, _body.y, false, Image.FORMAT_RGBA8)
	var step := Vector2(im.get_size()) / Vector2(_body)
	var used := im.get_used_rect()
	for y in range(int(used.position.y / step.y), mini(ceili(used.end.y / step.y), _body.y)):
		for x in range(int(used.position.x / step.x), mini(ceili(used.end.x / step.x), _body.x)):
			var from := Vector2i(Vector2(x, y) * step)
			var to := Vector2i((Vector2(x + 1, y + 1) * step).ceil()).min(im.get_size())
			var votes := {}
			for v in range(from.y, to.y):
				for u in range(from.x, to.x):
					var c := im.get_pixel(u, v)
					c = Color(c, 1.0) if c.a > 0.5 else Color(0, 0, 0, 0)
					var share := (minf(u + 1, (x + 1) * step.x) - maxf(u, x * step.x)) * (minf(v + 1, (y + 1) * step.y) - maxf(v, y * step.y))
					var left := im.get_pixel(maxi(u - 2, 0), v)
					var stands_out := c.a > 0.5 and left.a > 0.5 and absf(c.get_luminance() - left.get_luminance()) > 0.45
					votes[c] = votes.get(c, 0.0) + share * (3.0 if stands_out else 1.0)
			var best := Color(0, 0, 0, 0)
			for c: Color in votes:
				if votes[c] > votes.get(best, 0.0):
					best = c
			out.set_pixel(x, y, best)
	return out


## One small set of colours for all pictures of him. They are chosen as an eye sees them (OKLab): the first is what he has most of, each next one the colour that
## is far from all chosen and not rare, so that a red scarf gets its red though it is small; then each settles in the middle of those that belong to it.
func _few() -> void:
	var count := {}
	for clip: String in _moves:
		for im: Image in _moves[clip]:
			var data := im.get_data()
			for i in range(0, data.size(), 4):
				if data[i + 3] > 127:
					var c := Vector3i(data[i], data[i + 1], data[i + 2])
					count[c] = count.get(c, 0) + 1
	var pots := {}                                           # nearly the same colours together: [sum of all, dots, the one he has most of]
	for c: Vector3i in count:
		var key := c / 10
		var pot: Array = pots.get_or_add(key, [Vector3.ZERO, 0.0, c])
		pot[0] += _seen(c) * count[c]
		pot[1] += count[c]
		if count[c] > count[pot[2]]:
			pot[2] = c
	var all: Array = pots.values().map(func(p: Array) -> Array: return [p[0] / p[1], p[1], p[2]])
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	var chosen: Array[Vector3] = [all[0][0]]
	while chosen.size() < mini(COLOURS[_grain], all.size()):
		var best := 0
		var most := -1.0
		for i in all.size():
			var far := INF
			for c in chosen:
				far = minf(far, all[i][0].distance_to(c))
			var good: float = far * pow(all[i][1], 0.32)
			if good > most:
				most = good
				best = i
		chosen.append(all[best][0])
	for turn in 8:
		var sums: Array = chosen.map(func(_c: Vector3) -> Array: return [Vector3.ZERO, 0.0])
		for one: Array in all:
			var k := _closest(chosen, one[0])
			sums[k][0] += one[0] * one[1]
			sums[k][1] += one[1]
		for k in chosen.size():
			if sums[k][1] > 0.0:
				chosen[k] = sums[k][0] / sums[k][1]
	var paints: Array[Vector3i] = []                         # a colour that he really has, never a mixed one
	for c in chosen:
		var best: Array = all[0]
		for one: Array in all:
			if one[0].distance_to(c) < best[0].distance_to(c):
				best = one
		paints.append(best[2])
	var to := {}
	for c: Vector3i in count:
		to[c] = paints[_closest(chosen, _seen(c))]
	for clip: String in _moves:
		for n in _moves[clip].size():
			var data: PackedByteArray = _moves[clip][n].get_data()
			for i in range(0, data.size(), 4):
				if data[i + 3] <= 127:
					data[i + 3] = 0
					continue
				var c: Vector3i = to[Vector3i(data[i], data[i + 1], data[i + 2])]
				data[i] = c.x
				data[i + 1] = c.y
				data[i + 2] = c.z
				data[i + 3] = 255
			_moves[clip][n] = Image.create_from_data(_moves[clip][n].get_width(), _moves[clip][n].get_height(), false, Image.FORMAT_RGBA8, data)


static func _seen(c: Vector3i) -> Vector3:
	var o := Color8(c.x, c.y, c.z).srgb_to_linear()
	var l := pow(0.4122 * o.r + 0.5363 * o.g + 0.0515 * o.b, 1.0 / 3.0)
	var m := pow(0.2119 * o.r + 0.6807 * o.g + 0.1074 * o.b, 1.0 / 3.0)
	var s := pow(0.0883 * o.r + 0.2817 * o.g + 0.6300 * o.b, 1.0 / 3.0)
	return Vector3(0.2105 * l + 0.7936 * m - 0.0041 * s, (1.9780 * l - 2.4286 * m + 0.4506 * s) * 1.4, (0.0259 * l + 0.7828 * m - 0.8087 * s) * 1.4)


static func _closest(all: Array[Vector3], to: Vector3) -> int:
	var best := 0
	for i in all.size():
		if all[i].distance_squared_to(to) < all[best].distance_squared_to(to):
			best = i
	return best


## A dot whose colour none of its eight neighbours has takes the colour that most of them have; an eye is two dots or more.
static func _no_lonely(im: Image) -> Image:
	var out := im.duplicate() as Image
	var used := im.get_used_rect()
	for y in range(maxi(used.position.y, 1), mini(used.end.y, im.get_height() - 1)):
		for x in range(maxi(used.position.x, 1), mini(used.end.x, im.get_width() - 1)):
			var own := im.get_pixel(x, y)
			var near := {}
			for v in range(-1, 2):
				for u in range(-1, 2):
					if u != 0 or v != 0:
						var c := im.get_pixel(x + u, y + v)
						near[c] = near.get(c, 0) + 1
			if not near.has(own):
				var best: Color = near.keys()[0]
				for c: Color in near:
					if near[c] > near[best]:
						best = c
				out.set_pixel(x, y, best)
	return out


## The colour in the dark that a dot of the line gets from its neighbour.
static func _dark(c: Color) -> Color:
	return Color.from_hsv(c.h, minf(c.s * 1.15 + 0.08, 1.0), c.v * LINE)


static func _line(im: Image) -> void:
	var was := im.duplicate() as Image
	var w := im.get_width()
	var h := im.get_height()
	for y in h:
		for x in w:
			if was.get_pixel(x, y).a > 0.5:
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if x + d.x >= 0 and x + d.x < w and y + d.y >= 0 and y + d.y < h and was.get_pixel(x + d.x, y + d.y).a > 0.5:
					im.set_pixel(x, y, _dark(was.get_pixel(x + d.x, y + d.y)))
					break


## The tip is what lies farthest from his chest and is neither head nor foot; the hand is where the thing that ends there grows as broad as an arm.
func _find(im: Image, box: Rect2i, feet: Vector2, low_: float) -> Dictionary:
	var tall := _tall * low_
	var chest := feet + Vector2(0, -tall * 0.48)
	var tip := chest
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			if im.get_pixel(x, y).a < 0.5:
				continue
			var at := Vector2(x, y)
			if at.distance_squared_to(chest) > tip.distance_squared_to(chest) and feet.y - y > tall * (0.10 if absf(x - feet.x) < tall * 0.34 else 0.02) and not (absf(x - feet.x) < tall * 0.2 and feet.y - y > tall * 0.6 and feet.y - y < maxf(tall, _crown * low_) * 1.06):
				tip = at
	var way := (chest - tip).normalized()
	var sum := Vector2.ZERO
	for y in range(maxi(int(tip.y - tall * 0.16), box.position.y), mini(int(tip.y + tall * 0.16), box.end.y)):
		for x in range(maxi(int(tip.x - tall * 0.16), box.position.x), mini(int(tip.x + tall * 0.16), box.end.x)):
			if im.get_pixel(x, y).a > 0.5:
				sum += (Vector2(x, y) - tip)
	if sum.length() > 1.0:
		way = sum.normalized()
	var hand := tip
	var far := 0.0
	while far < tall * 0.62:
		far += 1.0
		var at := tip + way * far
		var broad := 0
		for side: float in [-1.0, 1.0]:
			for k in range(1, int(tall * 0.2)):
				var p := Vector2i(at + way.orthogonal() * side * k)
				if not box.has_point(p) or im.get_pixelv(p).a < 0.5:
					break
				broad += 1
		hand = at
		if far > tall * 0.08 and broad > tall * 0.11:
			break
	if tip.distance_to(chest) < tall * 0.45:               # nothing in his hand to be seen
		tip = chest + Vector2(tall * 0.12, 0)
		hand = tip
	elif _blade > 0.0:
		hand = tip + way * _blade
	var low := [box.end.x, box.position.x]
	for y in range(maxi(box.position.y, int(feet.y - tall * 0.07)), box.end.y):
		for x in range(box.position.x, box.end.x):
			if im.get_pixel(x, y).a > 0.5:
				low = [mini(low[0], x), maxi(low[1], x)]
	var px := func(p: Vector2) -> Array: return [snappedf((p.x - feet.x) / _grain, 0.1), snappedf(minf(p.y - feet.y, -1.0) / _grain, 0.1)]
	var foot := tall * 0.08
	return {"tip": px.call(tip), "hand": px.call(hand), "base": px.call(hand.lerp(tip, 0.12)), "hand_l": px.call(chest.lerp(hand, 0.6)),
		"head": px.call(Vector2(feet.x, feet.y - tall * 0.82)), "neck": px.call(Vector2(feet.x, feet.y - tall * 0.66)), "hip": px.call(Vector2(feet.x, feet.y - tall * 0.34)),
		"foot_r": px.call(Vector2(minf(low[0] + foot, feet.x), feet.y - 4)), "foot_l": px.call(Vector2(maxf(low[1] - foot, feet.x), feet.y - 4))}


## Where the blade is from the wind-up (-1) over the contact (0) to the end of the blow (1): the light of the blade follows it.
static func _way(out: Dictionary, clip: String) -> Array:
	var all: Array = []
	for phase: Array in [["startup", -1.0], ["active", 0.0]]:
		var marks: Array = out.points[clip].get(phase[0], [])
		for i in marks.size():
			all.append([snappedf(phase[1] + float(i) / marks.size(), 0.001)] + marks[i].tip + marks[i].hand)
	if not all.is_empty():
		all.append([1.0] + (all[-1] as Array).slice(1))
	return all


## px he gets on in one round of the run: two steps, each as long as his feet stand apart.
static func _stride(out: Dictionary) -> float:
	var most := 0.0
	for p: Dictionary in out.points.run.loop:
		most = maxf(most, p.foot_l[0] - p.foot_r[0])
	return clampf(most * 4.0, HIGH * 1.1, HIGH * 1.7)


## All pictures on one sheet, high ones first. [x, y, w, h, feet x, feet y] of each.
static func _pack(made: Array[Dictionary], to: String) -> Array:
	var order := range(made.size())
	order.sort_custom(func(a: int, b: int) -> bool: return made[a].image.get_height() > made[b].image.get_height())
	var spots: Array = []
	spots.resize(made.size())
	var at := Vector2i.ZERO
	var row := 0
	for i: int in order:
		var size: Vector2i = made[i].image.get_size()
		if at.x + size.x + 1 > WIDE:
			at = Vector2i(0, at.y + row + 1)
			row = 0
		spots[i] = [at.x, at.y, size.x, size.y, roundi(made[i].feet.x), roundi(made[i].feet.y)]
		at.x += size.x + 1
		row = maxi(row, size.y)
	var out := Image.create(WIDE, at.y + row, false, Image.FORMAT_RGBA8)
	for i in made.size():
		out.blit_rect(made[i].image, Rect2i(Vector2i.ZERO, made[i].image.get_size()), Vector2i(spots[i][0], spots[i][1]))
	return spots if out.save_png(to) == OK else []
