class_name MonPaint
extends RefCounted
## Makes pixel art of a creature from a short list of shapes: every shape is shaded like a round body lit from the
## top left, gets a dark line where it lies over another one, and the whole figure gets an outline.
## One picture has at most 16 colours: 0 clear, 1 outline, 2 white, 3 accent, then three ramps of four shades.
## The figure looks to the left. The view from behind is made from the same list: mirrored, order turned round, no face.
##
## recipe: {"ramps": [colour, colour, colour], "accent": colour, "parts": [...]}      a part is a list:
##   ["go", dx, dy]                          how far the next shapes move in the second picture of the idle loop
##   ["ball", ramp, x, y, rx, ry, turn, {}]  ["tube", ramp, [x, y, r, x, y, r, ...], {}]   ["poly", ramp, [x, y, ...], {}]
##   "+ball" ...  painted only on the shape before it; "*ball" ... the same but only seen from the front
##   ["eye", x, y, style]  ["px", x, y, [rows]]   small patterns, only seen from the front (k outline, w white, a accent, 0-9A-B shades)
## last {}: "fluff": [count, depth] wavy edge, "dim": n darker, "flat": shade 0..3, "rings": width of rings, "behind": only from behind

const LIGHT := Vector3(-0.52, -0.66, 0.54)
const STEPS: Array[float] = [-0.02, 0.42, 0.84]     # light needed for shade 1, 2 and 3
const EYES: Dictionary = {
	"round": ["kkk", "kwk", "kak", "kkk"],
	"big": [".kkk.", "kkwwk", "kkwak", "kkaak", ".kkk."],
	"sly": ["kkkk.", ".wkak", "..kk."],
	"calm": ["k...k", ".kkk."],
	"glow": [".aa.", "awwa", "awwa", ".aa."],
	"stern": ["kk...", "wkkk.", "wkak.", ".kk.."]}


## front or back, frame 0 or 1, bigger than drawn with zoom (needed for the view from behind).
static func creature(recipe: Dictionary, size: int, from_behind: bool = false, frame: int = 0, zoom: float = 1.0) -> Image:
	return colour(indexes(recipe, size, from_behind, frame, zoom), size, palette(recipe))


static func palette(recipe: Dictionary) -> PackedColorArray:
	var out := PackedColorArray([Color(0, 0, 0, 0), Color("#1d1630"), Color("#fbf8ee"), Color(recipe.accent)])
	for c: String in recipe.ramps:
		out.append_array(ramp(Color(c)))
	return out


## Four shades: shadows go to violet and get stronger, lights go to warm yellow.
static func ramp(mid: Color) -> PackedColorArray:
	return PackedColorArray([
		mid.lerp(Color("#2a1a4a"), 0.62), mid.lerp(Color("#4a2a68"), 0.30), mid, mid.lerp(Color("#fff6d0"), 0.48)])


static func colour(cells: PackedByteArray, size: int, colours: PackedColorArray) -> Image:
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	for i in cells.size():
		if cells[i] > 0:
			img.set_pixel(i % size, i / size, colours[cells[i]])
	return img


## The picture as colour numbers, row by row.
static func indexes(recipe: Dictionary, size: int, from_behind: bool, frame: int, zoom: float) -> PackedByteArray:
	var units: Array = []       # [[shape, its marks...], ...], each with its movement
	var go := Vector2.ZERO
	for part: Array in recipe.parts:
		var word: String = part[0]
		if word == "go":
			go = Vector2(part[1], part[2])
		elif word[0] in "+*" or word in ["eye", "px"]:
			units[-1].append([part, go])
		else:
			units.append([[part, go]])
	if from_behind:
		units.reverse()
	var cells := PackedByteArray()
	cells.resize(size * size)
	for unit: Array in units:
		var mask := {}
		for pair: Array in unit:
			var part: Array = pair[0]
			var front_only: bool = part[0][0] == "*" or part[0] in ["eye", "px"]
			var options: Dictionary = part[-1] if part[-1] is Dictionary else {}
			if (front_only and from_behind) or (options.has("behind") and not from_behind):
				continue
			var at := Transform2D(0.0, Vector2(zoom, zoom), 0.0, Vector2.ZERO)
			if from_behind:
				at = Transform2D(Vector2(-zoom, 0), Vector2(0, zoom), Vector2(size * 0.5 + 32.0 * zoom, 64.0 - 60.0 * zoom + 6.0 * zoom))
			at = at.translated_local(pair[1] * frame)
			match part[0]:
				"eye":
					_stamp(cells, size, at * Vector2(part[1], part[2]), EYES[part[3]])
				"px":
					_stamp(cells, size, at * Vector2(part[1], part[2]), part[3])
				_:
					_shape(cells, size, part, options, at, zoom, mask)
	_outline(cells, size)
	return cells


static func _stamp(cells: PackedByteArray, size: int, at: Vector2, rows: Array) -> void:
	for y in rows.size():
		for x in rows[y].length():
			var letter: String = rows[y][x]
			var p := Vector2i(at.round()) + Vector2i(x, y)
			if letter != "." and p.x >= 0 and p.y >= 0 and p.x < size and p.y < size:
				var n := {"k": 1, "w": 2, "a": 3}.get(letter, 0) as int
				cells[p.y * size + p.x] = n if n > 0 else 4 + letter.hex_to_int()


## mask: pixels of the unit's first shape. Marks stay inside it.
static func _shape(cells: PackedByteArray, size: int, part: Array, options: Dictionary, at: Transform2D, zoom: float, mask: Dictionary) -> void:
	var word: String = part[0].trim_prefix("+").trim_prefix("*")
	var is_mark: bool = word != part[0]
	var base := 4 + int(part[1]) * 4
	var lights := {}
	match word:
		"ball":
			_ball(lights, size, part, options, at, zoom)
		"tube":
			_tube(lights, size, part[2], options, at, zoom)
		"poly":
			_poly(lights, size, part[2], at)
	if is_mark:
		for i: int in lights:
			if mask.has(i) and cells[i] > 3:
				cells[i] = base + _shade(lights[i], options)
		return
	# a soft shadow one pixel to the lower right on what lies below
	for i: int in lights:
		var below := i + size + 1
		if below < cells.size() and i % size < size - 1 and not lights.has(below) and cells[below] > 3 and (cells[below] - 4) % 4 > 0:
			cells[below] -= 1
	for i: int in lights:
		var shade := _shade(lights[i], options)
		var x := i % size
		var edge := (x > 0 and not lights.has(i - 1) and cells[i - 1] > 3) or (x < size - 1 and not lights.has(i + 1) and cells[i + 1] > 3) \
			or (not lights.has(i - size) and i >= size and cells[i - size] > 3) or (not lights.has(i + size) and i + size < cells.size() and cells[i + size] > 3)
		lights[i] = base + (maxi(0, shade - 2) if edge else shade)
	for i: int in lights:
		cells[i] = lights[i]
		mask[i] = true


static func _shade(light: float, options: Dictionary) -> int:
	if options.has("flat"):
		return int(options.flat)
	var n := 0
	for s in STEPS:
		n += 1 if light >= s else 0
	return maxi(0, n - int(options.get("dim", 0)))


static func _box(size: int, middle: Vector2, reach: Vector2) -> Rect2i:
	var from := Vector2i((middle - reach).floor()).clampi(0, size)
	var to := Vector2i((middle + reach).ceil() + Vector2.ONE).clampi(0, size)
	return Rect2i(from, to - from)


static func _ball(lights: Dictionary, size: int, part: Array, options: Dictionary, at: Transform2D, zoom: float) -> void:
	var c := at * Vector2(part[2], part[3])
	var r := Vector2(part[4], part[5]) * zoom
	var turn := deg_to_rad(part[6] if part.size() > 6 and not part[6] is Dictionary else 0.0) * (-1.0 if at.x.x < 0 else 1.0)
	var fluff: Array = options.get("fluff", [0, 0.0])
	var most := maxf(r.x, r.y) * (1.0 + float(fluff[1]))
	var box := _box(size, c, Vector2(most, most))
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			var q := (Vector2(x + 0.5, y + 0.5) - c).rotated(-turn) / r
			var far := q.length()
			var rim := 1.0
			if fluff[0] > 0:
				rim += float(fluff[1]) * (absf(sin(q.angle() * float(fluff[0]) * 0.5)) * 2.0 - 1.0)
			if far > rim:
				continue
			q /= rim
			var n := Vector2(q.x, q.y).rotated(turn)
			var light := Vector3(n.x, n.y, sqrt(maxf(0.0, 1.0 - n.length_squared()))).dot(LIGHT)
			if fluff[0] > 0 and far > 0.35:   # tufts
				light += 0.22 * sin(q.angle() * float(fluff[0]) + far * 9.0)
			lights[y * size + x] = light


static func _tube(lights: Dictionary, size: int, p: Array, options: Dictionary, at: Transform2D, zoom: float) -> void:
	var walked := 0.0
	for k in range(0, p.size() - 3, 3):
		var a := at * Vector2(p[k], p[k + 1])
		var b := at * Vector2(p[k + 3], p[k + 4])
		var ra := float(p[k + 2]) * zoom
		var rb := float(p[k + 5]) * zoom
		var most := maxf(ra, rb)
		var box := _box(size, (a + b) * 0.5, ((a - b) * 0.5).abs() + Vector2(most, most))
		for y in range(box.position.y, box.end.y):
			for x in range(box.position.x, box.end.x):
				var q := Vector2(x + 0.5, y + 0.5)
				var t := clampf((q - a).dot(b - a) / maxf((b - a).length_squared(), 0.001), 0.0, 1.0)
				var off := q - a.lerp(b, t)
				var r := lerpf(ra, rb, t)
				if off.length() > r:
					continue
				var n := off / maxf(r, 0.01)
				var light := Vector3(n.x, n.y, sqrt(maxf(0.0, 1.0 - n.length_squared()))).dot(LIGHT)
				if options.has("rings") and fposmod(walked + t * (b - a).length(), float(options.rings) * zoom * 2.0) > float(options.rings) * zoom:
					light -= 0.45
				var i := y * size + x
				lights[i] = maxf(light, lights.get(i, -9.0)) if not options.has("rings") else light
		walked += (b - a).length()


static func _poly(lights: Dictionary, size: int, flat: Array, at: Transform2D) -> void:
	var points := PackedVector2Array()
	var low := Vector2(INF, INF)
	var high := -low
	for k in range(0, flat.size(), 2):
		points.append(at * Vector2(flat[k], flat[k + 1]))
		low = low.min(points[-1])
		high = high.max(points[-1])
	var middle := (low + high) * 0.5
	var half := ((high - low) * 0.5).max(Vector2.ONE)
	var box := _box(size, middle, half)
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			var q := Vector2(x + 0.5, y + 0.5)
			if Geometry2D.is_point_in_polygon(q, points):
				var n := (q - middle) / half
				lights[y * size + x] = 0.42 + n.dot(Vector2(LIGHT.x, LIGHT.y)) * 0.75


## Outline outside the figure: dark, but where the light falls it takes the darkest shade of what it surrounds.
static func _outline(cells: PackedByteArray, size: int) -> void:
	var old := cells.duplicate()
	for i in old.size():
		if old[i] != 0:
			continue
		var x := i % size
		var lit := 0
		var touched := false
		for step: Array in [[1, x < size - 1], [size, i + size < old.size()], [-1, x > 0], [-size, i >= size]]:
			if step[1] and old[i + step[0]] > 0:
				var n := old[i + step[0]]
				touched = true
				if step[0] > 0 and n > 3 and (n - 4) % 4 >= 2:
					lit = n - (n - 4) % 4
				elif step[0] < 0:
					lit = -99
		if touched:
			cells[i] = lit if lit > 0 else 1
