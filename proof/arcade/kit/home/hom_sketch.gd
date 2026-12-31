class_name HomSketch
extends RefCounted
## Reads a small picture of a floor plan, drawn by hand or with a program, and writes it as the signs of HomPlan, so that a person can mend what it saw wrong.
##   dark lines walls     red or orange doors     blue or thin double lines windows     a gap of a door's width in a wall is a door too
## Lines may wobble and lean a little; each wall is put on one line of a grid of CELL metres. The picture knows no metres: say how wide the house is.

const CELL: float = 0.5
const MOST: int = 640                    # px; larger pictures are made smaller first
const DARK: float = 0.72                 # of the light of the paper round it
const THICK: float = 0.55                # metres; what is thicker than this is no line
const LEAST: float = 0.75                # metres; shorter lines are letters, arrows, dirt
const GAP: Vector2 = Vector2(0.65, 1.8)  # metres; so wide a gap is a door
const THIN: float = 0.45                 # of a wall; what is thinner is a door that stands open or a line with numbers, two of them side by side a window

var told: Array[String] = []             # what it guessed
var _wide: int
var _high: int
var _marks: PackedByteArray              # 0 paper, 1 wall, 2 door, 3 window


## The signs, "" when there is no house in the picture (told says why).
func read(picture: Image, metres: float) -> String:
	var img: Image = picture.duplicate()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var small := minf(1.0, float(MOST) / maxi(img.get_width(), img.get_height()))
	if small < 1.0:
		img.resize(maxi(int(img.get_width() * small), 1), maxi(int(img.get_height() * small), 1), Image.INTERPOLATE_LANCZOS)
	elif maxi(img.get_width(), img.get_height()) < MOST / 3:         # a picture of a few pixels: each of them a square
		var k := MOST / maxi(img.get_width(), img.get_height())
		img.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
	_wide = img.get_width()
	_high = img.get_height()
	_find(img)
	var box := _house()
	if box.size.x < 20 or box.size.y < 20:
		told.append("I see no walls. Dark lines on light paper, please, and the whole house in the picture")
		return ""
	var line := _line_width(box)
	var step := (box.size.x - line) / (metres / CELL)
	var from := Vector2(box.position) + Vector2.ONE * line * 0.5
	var n := Vector2i(roundi((box.size.x - line) / step) + 1, roundi((box.size.y - line) / step) + 1)
	var grid: Array[PackedStringArray] = []
	for z in n.y:
		grid.append(" ".repeat(n.x).split(""))
	for flat: bool in [true, false]:
		_lines(flat, from, step, n, grid, line)
	var is_wall := func(x: int, z: int) -> bool: return x >= 0 and z >= 0 and x < n.x and z < n.y and grid[z][x] != " "
	var open: Array[Vector2i] = []
	for z in n.y:
		for x in n.x:
			if is_wall.call(x, z):
				continue
			var ends := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)].map(func(d: Vector2i) -> bool: return is_wall.call(x + d.x, z + d.y) and is_wall.call(x + d.x * 2, z + d.y * 2))
			# a round corner, or a wall that ends a hand's breadth before the next one: both were meant to touch
			if ends[0] and ends[1] or ends[1] and ends[2] or ends[2] and ends[3] or ends[3] and ends[0] or is_wall.call(x - 1, z) and is_wall.call(x + 1, z) or is_wall.call(x, z - 1) and is_wall.call(x, z + 1):
				open.append(Vector2i(x, z))
	for p in open:
		grid[p.y][p.x] = "#"
	return "cell %s\n%s\n" % [CELL, "\n".join(grid.map(func(r: PackedStringArray) -> String: return "".join(r).strip_edges(false, true)))]


## Paper is what is light where it lies: a shadow over the photograph does not count as a line.
func _find(img: Image) -> void:
	const BLOCK: int = 40
	var bytes := img.get_data()
	var light := PackedFloat32Array()
	light.resize(_wide * _high)
	for i in _wide * _high:
		light[i] = (bytes[i * 4] * 0.3 + bytes[i * 4 + 1] * 0.59 + bytes[i * 4 + 2] * 0.11) / 255.0 if bytes[i * 4 + 3] > 40 else 1.0
	var across := ceili(float(_wide) / BLOCK)
	var paper := PackedFloat32Array()
	for bz in ceili(float(_high) / BLOCK):
		for bx in across:
			var some := PackedFloat32Array()
			for z in range(bz * BLOCK, mini((bz + 1) * BLOCK, _high), 3):
				for x in range(bx * BLOCK, mini((bx + 1) * BLOCK, _wide), 3):
					some.append(light[z * _wide + x])
			some.sort()
			paper.append(maxf(some[int(some.size() * 0.85)], 0.25))
	_marks = PackedByteArray()
	_marks.resize(_wide * _high)
	for z in _high:
		for x in _wide:
			var i := z * _wide + x
			if bytes[i * 4 + 3] <= 40:
				continue
			var c := Color8(bytes[i * 4], bytes[i * 4 + 1], bytes[i * 4 + 2])
			if c.s > 0.28 and c.v > 0.3:
				_marks[i] = 3 if c.h > 0.48 and c.h < 0.75 else 2 if c.h < 0.12 or c.h > 0.9 else 0
			elif light[i] < paper[(z / BLOCK) * across + x / BLOCK] * DARK:
				_marks[i] = 1


## The box round all that is large; letters and dirt are small.
func _house() -> Rect2i:
	var seen := PackedByteArray()
	seen.resize(_wide * _high)
	var out := Rect2i()
	for start in _wide * _high:
		if _marks[start] == 0 or seen[start] == 1:
			continue
		var low := Vector2i(_wide, _high)
		var top := Vector2i.ZERO
		var open: PackedInt32Array = [start]
		seen[start] = 1
		var k := 0
		while k < open.size():
			var x := open[k] % _wide
			var z := open[k] / _wide
			k += 1
			low = Vector2i(mini(low.x, x), mini(low.y, z))
			top = Vector2i(maxi(top.x, x), maxi(top.y, z))
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1)]:
				var q := (z + d.y) * _wide + x + d.x
				if x + d.x >= 0 and x + d.x < _wide and z + d.y >= 0 and z + d.y < _high and _marks[q] > 0 and seen[q] == 0:
					seen[q] = 1
					open.append(q)
		if maxi(top.x - low.x, top.y - low.y) > maxi(_wide, _high) / 9:
			var r := Rect2i(low, top - low + Vector2i.ONE)
			out = r if out.size == Vector2i.ZERO else out.merge(r)
		else:
			for i in open:
				_marks[i] = 0
	return out


func _line_width(box: Rect2i) -> float:
	var all := PackedInt32Array()
	for z in range(box.position.y, box.end.y, 4):
		var run := 0
		for x in range(box.position.x, box.end.x + 1):
			if x < box.end.x and _marks[z * _wide + x] > 0:
				run += 1
			elif run > 0:
				all.append(run)
				run = 0
	all.sort()
	return all[all.size() / 2] if not all.is_empty() else 1.0


## The lines that cross one column (or row) of px: [[middle, kind, a], ...]. Two thin ones side by side are a window, a thin one alone is a door that stands open or a measure.
func _crossing(flat: bool, a: int, step: float, line: float) -> Array[Array]:
	var out: Array[Array] = []
	var thin: Array[float] = []
	var across := _high if flat else _wide
	var run := 0
	var kinds: Array[int] = [0, 0, 0, 0]
	for b in across + 1:
		var m := 0 if b >= across else _marks[b * _wide + a if flat else a * _wide + b]
		if m > 0:
			run += 1
			kinds[m] += 1
			continue
		if run > 0 and run < maxf(THICK / CELL * step, line * 1.6):
			if line >= 5.0 and run < line * THIN:
				thin.append(b - run * 0.5)
			else:
				out.append([b - run * 0.5, 2 if kinds[2] > run / 2 else 3 if kinds[3] > run / 2 else 1, a])
		if run > 0:
			run = 0
			kinds = [0, 0, 0, 0]
	var k := 0
	while k < thin.size() - 1:
		var last := k
		while last < thin.size() - 1 and thin[last + 1] - thin[last] < line * 1.5:
			last += 1
		if last > k:
			out.append([(thin[k] + thin[last]) * 0.5, 3, a])
		k = last + 1
	return out


## Follows the lines that go one way. In each column of the grid it notes where lines are, joins what goes on in the next, and puts a whole line on one row.
func _lines(flat: bool, from: Vector2, step: float, n: Vector2i, grid: Array[PackedStringArray], line: float) -> void:
	var long := n.x if flat else n.y
	var a0 := from.x if flat else from.y
	var b0 := from.y if flat else from.x
	var chains: Array[Dictionary] = []                     # {first, last: squares; at, sum: where it lies; kinds: px along it -> what is there}
	var stubs: Array[Array] = []                           # [square, middle, kinds]: a line that only just reaches into a square
	for i in long:
		var found: Array[Array] = []                       # [middle, kind, px along the line]
		var low := maxi(int(a0 + (i - 0.5) * step), 0)
		var top := mini(int(a0 + (i + 0.5) * step) - 1, (_wide if flat else _high) - 1)
		for a in range(low, top + 1):
			found.append_array(_crossing(flat, a, step, line))
		found.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
		var k := 0
		while k < found.size():
			var group: Array[Array] = [found[k]]
			k += 1
			while k < found.size() and found[k][0] - group[-1][0] < step * 0.35:
				group.append(found[k])
				k += 1
			var kinds := {}
			for g in group:
				kinds[g[2]] = g[1]
			var middle: float = group[group.size() / 2][0]
			if kinds.size() < (top - low + 1) * 0.42:
				stubs.append([i, middle, kinds])
				continue
			var on := chains.filter(func(c: Dictionary) -> bool: return c.last == i - 1 and absf(c.at - middle) < step * 0.5)
			if on.is_empty():
				chains.append({"first": i, "last": i, "at": middle, "sum": middle, "kinds": kinds})
			else:
				on[0].last = i
				on[0].at = middle
				on[0].sum += middle
				on[0].kinds.merge(kinds)
	for c in chains:
		c.at = c.sum / (c.last - c.first + 1)
		for stub in stubs:
			if absf(stub[1] - c.at) < step * 0.5 and (stub[0] == c.first - 1 or stub[0] == c.last + 1):
				c.kinds.merge(stub[2])
		c.from = c.kinds.keys().min()
		c.to = c.kinds.keys().max() + 1
	var lines := {}                                        # row -> the walls on it
	for c in chains:
		if (c.to - c.from) / step * CELL >= LEAST:
			var row := clampi(roundi((c.at - b0) / step), 0, (n.y if flat else n.x) - 1)
			lines[row] = lines.get(row, []) + [c]
	for row: int in lines:
		for c: Dictionary in lines[row]:
			for i in range(c.first, c.last + 1):
				_put(grid, flat, i, row, "#")
			for kind: int in [2, 3]:
				var open := -1
				for a in range(c.from, c.to + 1):
					var many := 0                          # soft edges flicker: the most of a few px count
					for near in range(a - 4, a + 5):
						many += int(c.kinds.get(near, 0) == kind)
					var here := kind if many > 4 and a < c.to else 0
					if here == kind and open < 0:
						open = a
					elif here != kind and open >= 0:
						if (a - open) / step * CELL > 0.4:
							_opening((open - a0) / step, (a - a0) / step, " #DW"[kind], flat, row, long, grid)
						open = -1
		var ends: Array = lines[row]
		ends.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.first < y.first)
		for k in ends.size() - 1:
			_gap((ends[k].to - a0) / step, (ends[k + 1].from - a0) / step, line / step, flat, row, long, grid)
		if not flat:                                       # and from the end of a wall to the one that crosses it
			for c: Dictionary in [ends[0], ends[-1]]:
				if c == ends[0] and _crossed(grid, row, 0):
					_gap(0.0, (c.from - a0) / step, line / step, flat, row, long, grid)
				if c == ends[-1] and _crossed(grid, row, long - 1):
					_gap(long - 1.0, (c.to - a0) / step, line / step, flat, row, long, grid)


static func _crossed(grid: Array[PackedStringArray], x: int, z: int) -> bool:
	return grid[z][x] != " " and x > 0 and x < grid[z].size() - 1


## Between a and b (in squares) there is no line: is it as wide as a door?
func _gap(a: float, b: float, line: float, flat: bool, row: int, long: int, grid: Array[PackedStringArray]) -> void:
	var wide := (absf(b - a) - (line * 0.5 if a == roundf(a) else 0.0)) * CELL
	if wide < GAP.x or wide > GAP.y:
		return
	told.append("a gap of %.1f m in a wall: I take it for a door" % wide)
	_opening(a, b, "D", flat, row, long, grid)


## A door or a window from a to b (in squares): as many signs as it is wide, a door at least two.
static func _opening(a: float, b: float, s: String, flat: bool, row: int, long: int, grid: Array[PackedStringArray]) -> void:
	var many := maxi(roundi(absf(b - a)), 2 if s == "D" else 1)
	var first := roundi((a + b) * 0.5 - (many - 1) * 0.5)
	for i in many:
		if first + i > 0 and first + i < long - 1:
			_put(grid, flat, first + i, row, s)


static func _put(grid: Array[PackedStringArray], flat: bool, i: int, row: int, s: String) -> void:
	var x := i if flat else row
	var z := row if flat else i
	if grid[z][x] == " " or s != "#" and grid[z][x] == "#":
		grid[z][x] = s
