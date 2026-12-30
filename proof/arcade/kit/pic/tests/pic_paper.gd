class_name PicPaper
extends RefCounted
## A small picture pack made by code, for tests and for a first look when there is no picture yet: Sorrel, who keeps a tide gate with an oar
## of copper and glass. Painted in soft tones, about 580 px high.
##   var folder := PicPaper.make("user://paper/sorrel")                          a whole pack
##   PicPaper.make("user://paper/bare", {"without": ["scarf", "hair", "eye"]})   "change": {"version": 2} goes into pack.json, "bones" and
##   "wide" change her build: {"bones": {"thigh": 10.0}, "wide": 1.5}; "line": 0.8 draws her with a dark line so broad, in units;
##   "hammer": true gives her a big one in place of the oar, "shoe": 1.7 makes her feet longer; "add": {"cape": {"over": "trunk"}} gives her
##   a red cloth of that name, with these words in pack.json; "white": true gives her white beside the eye, which pack.json then does not name

const U: float = 8.0                   # px for a unit; she is 72 units tall
const LAMP: Vector3 = Vector3(-0.45, -0.75, 0.5)
const BONES: Dictionary = {"thigh": 18.0, "shin": 17.0, "upper": 11.0, "lower": 9.5, "trunk": 18.0, "ankle": 3.4, "hand": 3.4, "reach": 47.0}
const RAMPS: Dictionary = {
	"coat": ["#0d1f2e", "#134552", "#1f7a78", "#4fb39a", "#b8e8c0"],
	"cream": ["#5a4358", "#9a7f7c", "#d6bd9c", "#f5e6c3", "#fffbea"],
	"cloth": ["#2c1f33", "#5a3b41", "#96694b", "#c99a5c", "#ecd090"],
	"boot": ["#120d1c", "#2a2032", "#4a3442", "#7b5752", "#b98d6c"],
	"copper": ["#3b1420", "#7d3324", "#c5652f", "#f0a552", "#ffe6a6"],
	"skin": ["#46202c", "#8a4b41", "#c98462", "#efb88b", "#ffe2bd"],
	"hair": ["#160f24", "#2b2145", "#4a3a70", "#7d68a0", "#c0abd0"],
	"glass": ["#1a3b5c", "#2f7d9c", "#7fd0d2", "#d0fbec", "#ffffff"],
	"eye": ["#190f1e", "#190f1e", "#190f1e", "#190f1e", "#190f1e"]}


const CLOTH: Dictionary = {"on": "cloth", "hangs": "trunk", "at": [0, 0], "from": [0, 0], "to": [0, 14],
	"parts": [["copper", 2.4, 0.0, [[-3, -1.5], [3, -1.5], [3.4, 6], [2.2, 14], [-1.6, 14], [-3.4, 6]]]]}


## name -> {"on", "from", "to", "parts": [[ramp, round, lift, outline], ...]} in units; a limb hangs down from its joint.
static func pieces(b: Dictionary, w: float) -> Dictionary:
	var th: float = b.thigh
	var sh: float = b.shin
	var up: float = b.upper
	var lo: float = b.lower
	var tr: float = b.trunk
	return {
		"head": {"on": "head", "from": [0, 0], "eye": [4.2, -6.2], "parts": [
			["skin", 2.2, -0.12, [[-2.0, -5], [2.6, -5], [2.2, 1.0], [0.6, 2.4], [-1.8, 1.6]]],
			["skin", 4.0, 0.05, [[-3, -12], [3.6, -12.4], [5.6, -9], [5.9, -6.8], [7.3, -5.0], [6.1, -4.2], [6.0, -2.6], [4.4, -0.9], [1.0, -1.6], [-2.6, -4]]],
			["eye", 1.0, 0.0, [[3.5, -7.3], [4.7, -7.4], [4.8, -5.2], [3.8, -5.0]]],
			["hair", 1.0, 0.0, [[2.8, -8.7], [5.2, -8.9], [5.2, -8.1], [3.0, -7.9]]],
			["hair", 4.6, 0.05, [[6.6, -9.2], [4.8, -8.9], [3.2, -10.2], [1.6, -7.6], [0.9, -4.0], [-1.2, -2.0], [-4.2, -2.2], [-6.2, -5.4], [-6.6, -10.0], [-4.0, -14.0], [0.6, -15.4], [5.0, -13.6]]],
			["copper", 1.2, 0.1, [[-1.4, -6.4], [0.2, -6.2], [0.0, -4.0], [-1.4, -4.2]]]]},
		"trunk": {"on": "trunk", "from": [0, 0], "to": [0.6, -tr], "parts": [
			["coat", 5.0, 0.0, _wide([[-5.4, -tr * 0.93], [-2.0, -tr * 1.03], [3.0, -tr * 1.02], [6.2, -tr * 0.78], [6.4, -tr * 0.55], [4.6, -tr * 0.25], [5.4, 0], [6.6, 6.8], [1.0, 8.2], [-6.0, 6.4], [-4.8, 0], [-4.2, -tr * 0.3], [-5.6, -tr * 0.62]], w)],
			["cream", 2.6, 0.0, _wide([[1.6, -tr * 1.02], [4.0, -tr * 0.98], [6.0, -tr * 0.7], [4.4, -tr * 0.28], [3.2, -tr * 0.3], [4.0, -tr * 0.66]], w)],
			["copper", 1.8, 0.0, _wide([[-4.6, -3.2], [5.0, -3.6], [5.4, -0.8], [-4.8, -0.4]], w)],
			["cream", 2.4, 0.1, _wide([[-4.2, -tr * 1.0], [-1.0, -tr * 1.16], [3.0, -tr * 1.14], [4.8, -tr * 0.94], [1.0, -tr * 0.85], [-3.6, -tr * 0.85]], w)]]},
		"upper": {"on": "upper", "from": [0, 0], "to": [0, up], "parts": [
			["coat", 3.0, 0.0, _wide(_limb(up, 3.5, 2.7), w)], ["copper", 2.8, 0.05, _wide([[-3.9, -1.4], [-1.6, -3.7], [1.8, -3.7], [4.0, -1.2], [3.7, 2.6], [0, 4.0], [-3.7, 2.6]], w)]]},
		"lower": {"on": "lower", "from": [0, 0], "to": [0, lo], "parts": [
			["coat", 2.6, 0.0, _wide(_limb(lo * 0.7, 2.75, 2.5), w)], ["boot", 2.2, 0.1, _wide(_part_of(lo, 0.38, 1.06, 2.9, 2.1), w)]]},
		"hand": {"on": "hand", "from": [0, 0], "to": [0, b.hand], "parts": [["skin", 2.0, 0.05, [[-1.8, -1.2], [1.8, -1.2], [2.3, 1.4], [2.1, 4.4], [0.6, 5.6], [-1.5, 5.0], [-2.1, 1.6]]], ["skin", 1.0, -0.15, [[1.2, 1.0], [2.8, 2.0], [2.7, 4.0], [1.6, 3.6]]]]},
		"hand_f": {"on": "hand", "from": [0, 0], "to": [0, b.hand], "parts": [["skin", 1.6, 0.05, [[-1.6, -1.2], [1.6, -1.2], [2.2, 1.6], [2.0, 5.0], [1.0, 7.4], [-0.6, 7.2], [-1.8, 4.6], [-1.9, 1.6]]], ["skin", 0.8, -0.1, [[1.4, 1.0], [3.0, 2.6], [2.8, 4.6], [1.8, 3.6]]]]},
		"thigh": {"on": "thigh", "from": [0, 0], "to": [0, th], "parts": [["cloth", 4.0, 0.0, _wide(_limb(th, 4.7, 3.3), w)]]},
		"shin": {"on": "shin", "from": [0, 0], "to": [0, sh], "parts": [
			["cloth", 3.0, 0.0, _wide(_limb(sh * 0.6, 3.3, 3.2), w)], ["boot", 3.0, 0.05, _wide(_part_of(sh, 0.24, 1.1, 3.9, 2.6), w)], ["copper", 1.4, 0.1, _wide(_part_of(sh, 0.20, 0.32, 4.1, 4.0), w)]]},
		"foot": {"on": "foot", "from": [0, 0], "parts": [["boot", 2.4, 0.05, [[-2.7, -2.4], [2.4, -2.4], [4.4, -0.4], [7.6, 0.9], [8.6, 2.4], [8.4, b.ankle], [-3.2, b.ankle], [-3.4, 0.6]]], ["cloth", 0.8, -0.1, [[-3.3, b.ankle - 0.9], [8.5, b.ankle - 0.9], [8.4, b.ankle], [-3.2, b.ankle]]]]},
		"weapon": {"on": "weapon", "from": [0, 0], "to": [b.reach, 0], "parts": [
			["boot", 1.1, 0.15, [[-9, -1.0], [18, -1.0], [18, 1.0], [-9, 1.0]]], ["copper", 1.8, 0.0, [[-12, 0], [-10.4, -1.9], [-8.6, 0], [-10.4, 1.9]]],
			["copper", 2.4, 0.0, [[15, -1.4], [21, -3.8], [34, -5.0], [44, -3.6], [b.reach, 0], [44, 3.0], [34, 3.4], [21, 2.4], [15, 1.4]]],
			["glass", 2.0, 0.1, [[20, -1.4], [33, -3.0], [42, -2.1], [44.4, 0], [42, 1.4], [33, 1.6], [20, 0.8]]]]},
		"scarf": {"on": "cloth", "hangs": "trunk", "at": [-3.4, -tr * 0.96], "from": [0, 0], "to": [30, 0], "parts": [["cream", 2.4, 0.0, [[-2, -2.0], [8, -2.7], [18, -3.4], [29, -3.8], [31.5, -1.6], [29.6, 0.4], [31.5, 2.6], [28, 3.4], [18, 2.8], [8, 2.2], [-2, 2.0]]], ["copper", 1.0, 0.1, [[24.6, -3.6], [26.4, -3.7], [26.2, 3.2], [24.4, 3.1]]]]},
		"hair": {"on": "cloth", "hangs": "head", "at": [-5.2, -9.0], "from": [0, 0], "to": [17, 0], "parts": [["hair", 2.6, 0.05, [[-2, -2.4], [3, -3.2], [9, -3.4], [14, -2.0], [18, 0.8], [13, 1.8], [8, 2.8], [3, 2.9], [-2, 2.2]]], ["copper", 1.2, 0.1, [[0.4, -3.2], [2.4, -3.5], [2.4, 3.3], [0.4, 3.1]]]]},
	}


## The same folder, but one for each test: they run side by side, and one would read what another is just writing.
static func home(folder: String) -> String:
	var who := Engine.get_main_loop().get_script() as Script
	return folder.replace("user://paper/", "user://paper/%s/" % (who.resource_path.get_file().get_basename() if who != null else "all"))


## Paints the pack into a folder, or leaves the one that is there. `how`: see the top.
static func make(folder_: String, how: Dictionary = {}) -> String:
	var folder := home(folder_)
	DirAccess.make_dir_recursive_absolute(folder)
	var b := BONES.merged(how.get("bones", {}), true)
	var all := pieces(b, how.get("wide", 1.0))
	if how.get("hammer", false):
		all.weapon.parts = [["boot", 1.2, 0.15, [[-9, -1.2], [32, -1.2], [32, 1.2], [-9, 1.2]]], ["copper", 3.0, 0.0, [[31, -11], [47, -11], [47, 11], [31, 11]]]]
	if "eye" in how.get("without", []):
		all.head.erase("eye")
		all.head.parts = all.head.parts.filter(func(part: Array) -> bool: return part[0] != "eye")
	if how.get("white", false):
		all.head.erase("eye")
		all.head.parts.insert(3, ["cream", 0.4, 0.9, [[2.2, -7.2], [3.6, -7.4], [3.8, -5.2], [2.4, -5.2]]])
	for id: String in how.get("add", {}):
		all[id] = CLOTH.merged(how.add[id], true)
	for part: Array in all.foot.parts:
		part[3] = part[3].map(func(p: Array) -> Array: return [p[0] * (how.get("shoe", 1.0) if p[0] > 0 else 1.0), p[1]])
	var names: Array = all.keys().filter(func(n: String) -> bool: return not n in how.get("without", []))
	var json := {"kind": "studio picture pack", "version": 1, "name": folder.get_file(), "source": "pieces", "faces": "right", "pieces": {}, "colours": [], "problems": []}
	json.height = (b.thigh + b.shin + b.ankle + b.trunk + 15.4) * U
	json.bones = {"trunk": b.trunk * U, "neck": [0.6 * U, -b.trunk * U], "shoulder_n": [-1.2 * U, -b.trunk * U * 0.85], "shoulder_f": [2.8 * U, -b.trunk * U * 0.86], "hip_n": [-1.2 * U, 0], "hip_f": [1.8 * U, -0.4 * U]}
	for id: String in ["thigh", "shin", "upper", "lower", "ankle", "reach"]:
		json.bones[id] = b[id] * U
	var pictures: Array[Image] = []
	pictures.resize(names.size())
	var corners := PackedVector2Array()
	corners.resize(names.size())
	var work := func(i: int) -> void:
		var made := _paint(all[names[i]].parts, how.get("line", 0.0))
		pictures[i] = made[0]
		corners[i] = made[1]
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(work, names.size(), -1, true))
	for i in names.size():
		var p: Dictionary = all[names[i]]
		pictures[i].save_png(folder.path_join(names[i] + ".png"))
		var one := {"file": names[i] + ".png", "on": p.on, "size": [pictures[i].get_width(), pictures[i].get_height()]}
		for id: String in ["from", "to", "eye"]:
			if p.has(id):
				one[id] = [p[id][0] * U - corners[i].x, p[id][1] * U - corners[i].y]
		if p.has("over"):
			one.over = p.over
		if p.has("hangs"):
			one.hangs = p.hangs
			one.at = [p.at[0] * U, p.at[1] * U]
		json.pieces[names[i]] = one
	json.merge(how.get("change", {}), true)
	FileAccess.open(folder.path_join("pack.json"), FileAccess.WRITE).store_string(JSON.stringify(json, "\t", false))
	return folder


static func _wide(outline: Array, w: float) -> Array:
	return outline.map(func(p: Array) -> Array: return [p[0] * w, p[1]])


static func _limb(long: float, a: float, b: float) -> Array:
	return [[-a * 0.6, -a * 0.75], [a * 0.6, -a * 0.75], [a, 0], [a * 1.02, long * 0.35], [b, long], [b * 0.6, long + b * 0.75], [-b * 0.6, long + b * 0.75], [-b, long], [-a * 0.95, long * 0.4], [-a, 0]]


static func _part_of(long: float, from: float, to: float, a: float, b: float) -> Array:
	return [[-a, long * from], [a, long * from], [b, long * to], [-b, long * to]]


## [picture cut to 2 px round it, the corner of it in px of the piece].
static func _paint(parts: Array, ink: float = 0.0) -> Array:
	var outlines: Array[PackedVector2Array] = []
	var box := Rect2()
	for part: Array in parts:
		var line := PackedVector2Array()
		for p: Array in part[3]:
			line.append(Vector2(p[0], p[1]) * U)
		if line.size() > 5:
			line.append(line[0])
			line = DrwInk.spline(line, 3)
			line.remove_at(line.size() - 1)
		for p in line:
			box = Rect2(p, Vector2.ZERO) if not box.has_area() and outlines.is_empty() and p == line[0] else box.expand(p)
		outlines.append(line)
	var corner := box.position.floor() - Vector2(3, 3)
	var image := Image.create_empty(int(box.size.x) + 8, int(box.size.y) + 8, false, Image.FORMAT_RGBA8)
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 0.05
	for i in parts.size():
		var ramp: Array = RAMPS[parts[i][0]].map(func(c: String) -> Color: return Color(c))
		_fill(image, outlines[i], corner, ramp, parts[i][1] * U, parts[i][2], noise, ink * U if parts[i][1] >= 1.0 else 0.0)
	image.fix_alpha_edges()
	return [image, corner]


static func _fill(image: Image, line: PackedVector2Array, corner: Vector2, ramp: Array, round_: float, lift: float, noise: FastNoiseLite, ink: float) -> void:
	var lamp := LAMP.normalized()
	var box := Rect2(line[0], Vector2.ZERO)
	for p in line:
		box = box.expand(p)
	for y in range(int(box.position.y - corner.y) - 1, int(box.end.y - corner.y) + 2):
		for x in range(int(box.position.x - corner.x) - 1, int(box.end.x - corner.x) + 2):
			var p := Vector2(x, y) + corner + Vector2(0.5, 0.5)
			var near := INF
			var to := Vector2.ZERO
			for i in line.size():
				var q := Geometry2D.get_closest_point_to_segment(p, line[i - 1], line[i])
				if q.distance_squared_to(p) < near:
					near = q.distance_squared_to(p)
					to = q - p
			var inside := Geometry2D.is_point_in_polygon(p, line)
			var deep := sqrt(near) * (1.0 if inside else -1.0)
			var cover := clampf(deep + 0.5, 0.0, 1.0)
			if cover <= 0.0:
				continue
			var slope := clampf(1.0 - deep / round_, 0.0, 1.0)
			var n := to.normalized() * slope * slope * (1.0 if inside else -1.0)
			var lit := Vector3(n.x, n.y, sqrt(maxf(1.0 - n.length_squared(), 0.0))).dot(lamp)
			var tone := clampf(0.42 + lit * 0.40 + lift + noise.get_noise_2d(p.x, p.y * 0.35) * 0.10, 0.0, 0.999) * (ramp.size() - 1)
			var k := int(tone)
			var colour: Color = ramp[k].lerp(ramp[k + 1], smoothstep(0.25, 0.75, tone - k))
			if deep < ink:
				colour = Color("#160d20")
			var there := image.get_pixel(x, y)
			colour = colour if there.a == 0.0 else there.lerp(colour, cover)
			colour.a = maxf(cover, there.a)
			image.set_pixel(x, y, colour)
