class_name WldGround
extends ActMap
## The solid ground of a painted place: a line of points with slopes, gaps, steps and ledges, for the bodies of kit action.
## It is an ActMap without tiles, so CmbScene.make(world, ground) and everything else that asks a map can take it. Whole px, no engine physics.
##   ground.top(x)              y of the ground at x, or NOTHING over a gap
##   ground.stands(x, from_y)   the first floor under a height, ledges too
##   ground.wears(x)            "grass", "path", "wood", "stone" ...
## How a slope works: a body keeps its box; what carries it is the ground under its middle, and near a corner the corner itself, a little rounded.

signal struck(r: Rect2i)          # a blow goes through here

const NOTHING: int = 1 << 20
const LEAN: float = 0.8              # px up for one px aside: steeper than this is a wall
const LOWER: int = 24                # px a box may dip into a slope before it counts as a wall
const HOLD: int = 22                 # px a body is drawn down onto a falling slope before it counts as in the air
const STEP: int = 4                  # px between two samples

var level: WldLevel
var line: PackedInt32Array = []      # y of the ground for each px of x
var boards: Array = []               # what one can jump up through: [{"from", "to", "line": PackedInt32Array, "wears"}]
var pieces: Array = []               # the smoothed lines, for the picture: [{"points", "wears"}]
var _carry: Dictionary = {}          # half width -> PackedInt32Array: what carries a box of that width with its middle at x


static func of(level_: WldLevel) -> WldGround:
	var g := WldGround.new()
	g.level = level_
	g.tile = 64
	g.cols = ceili(level_.wide / 64.0)
	g.rows = ceili(level_.deep / 64.0)
	g.line.resize(level_.wide + 1)
	g.line.fill(NOTHING)
	for one: Dictionary in level_.grounds:
		g._piece(soft(one.points, one.wears))
	for one: Dictionary in level_.ledges:
		g._board([Vector2(one.from, one.y), Vector2(one.to, one.get("y2", one.y))], one.wears)
	for name_: String in level_.spots:
		g.spawns[name_] = []
		for at: Array in level_.spots[name_]:
			g.spawns[name_].append(Vector2(at[0], g.stands(at[0], -NOTHING) if at[1] == INF else at[1]))
	return g


## The corners of a line made round, except where it is a wall. -> {"points", "wears"}
static func soft(points: PackedVector2Array, wears_: Array) -> Dictionary:
	var out := PackedVector2Array([points[0]])
	var worn := [wears_[0]]
	for i in range(1, points.size() - 1):
		var a := points[i - 1]
		var p := points[i]
		var b := points[i + 1]
		var steep := is_wall(a, p) or is_wall(p, b)
		var r := minf(130.0, minf(p.distance_to(a), p.distance_to(b)) * 0.45)
		if steep or r < 8.0:
			out.append(p)
			worn.append(wears_[i])
			continue
		var from := p + (a - p).normalized() * r
		var to := p + (b - p).normalized() * r
		for k in 9:
			var t := k / 8.0
			out.append(from.lerp(p, t).lerp(p.lerp(to, t), t))
			worn.append(wears_[i - 1] if k < 4 else wears_[i])
	out.append(points[-1])
	worn.append(wears_[-1])
	return {"points": out, "wears": worn}


## So steep that one runs against it and stands on its upper corner.
static func is_wall(a: Vector2, b: Vector2) -> bool:
	return absf(b.y - a.y) > absf(b.x - a.x) * LEAN


## A wall that is painted as one, with a face and an upper corner. One that leans more is painted like a slope, although nobody can climb it.
static func sheer(a: Vector2, b: Vector2) -> bool:
	return is_wall(a, b) and absf(b.y - a.y) > absf(b.x - a.x) * 2.5


func _piece(p: Dictionary) -> void:
	p["wide"] = level.wide
	pieces.append(p)
	var i := 0
	while i < p.points.size() - 1:
		var wood: bool = p.wears[i] == "wood"
		var j := i
		while j < p.points.size() - 1 and (p.wears[j] == "wood") == wood:
			j += 1
		if wood:
			_board(Array(p.points.slice(i, j + 1)), "wood")
		else:
			for k in range(i, j):
				_put(line, 0, p.points[k], p.points[k + 1])
		i = j


func _board(points: Array, wears_: String) -> void:
	var from := int(points[0].x)
	var own := PackedInt32Array()
	own.resize(int(points[-1].x) - from + 1)
	own.fill(NOTHING)
	for k in points.size() - 1:
		_put(own, from, points[k], points[k + 1])
	boards.append({"from": from, "to": int(points[-1].x), "line": own, "wears": wears_, "points": PackedVector2Array(points)})


static func _put(into: PackedInt32Array, from: int, a: Vector2, b: Vector2) -> void:
	for x in range(maxi(int(a.x) - from, 0), mini(int(b.x) - from, into.size() - 1) + 1):
		var y := a.y if b.x - a.x < 1.0 else lerpf(a.y, b.y, clampf((x + from - a.x) / (b.x - a.x), 0.0, 1.0))
		into[x] = mini(into[x], roundi(y))


func _ready() -> void:
	_build_bodies()


# --- what one can ask ---------------------------------------------------------------------------------------------------------------------

func area() -> Rect2i:
	return Rect2i(0, -level.high, level.wide, level.deep + level.high)


func top(x: float) -> int:
	return line[clampi(roundi(x), 0, line.size() - 1)]


## The first floor at x that lies at from_y or under it.
func stands(x: float, from_y: float) -> int:
	var best := top(x) if top(x) >= from_y else NOTHING
	for b: Dictionary in boards:
		if x >= b.from and x <= b.to and b.line[roundi(x) - b.from] >= from_y:
			best = mini(best, b.line[roundi(x) - b.from])
	return best


## The way itself at x: the ground, a deck that is part of it, or open water. Ledges and roofs are not in it.
func way(x: float) -> int:
	var best := top(x)
	for i in boards.size() - level.ledges.size():
		var b: Dictionary = boards[i]
		if x >= b.from and x <= b.to:
			best = mini(best, b.line[roundi(x) - b.from])
	return mini(best, int(water(x)))


## How steep the ground is there: px down for one px to the right.
func slope(x: float) -> float:
	var a := top(x - 16)
	var b := top(x + 16)
	return 0.0 if a == NOTHING or b == NOTHING or absi(b - a) > 32 else (b - a) / 32.0


func wears(x: float, y: float = NAN) -> String:
	if not is_nan(y):
		for b: Dictionary in boards:
			if x >= b.from and x <= b.to and absf(b.line[roundi(x) - b.from] - y) < 20.0:
				return b.wears
	for p: Dictionary in pieces:
		if x < p.points[0].x or x > p.points[-1].x:
			continue
		for i in p.points.size() - 1:
			if x <= p.points[i + 1].x:
				return p.wears[i]
	return "air"


## The water over a place: y of its surface, or NOTHING.
func water(x: float) -> float:
	for w: Dictionary in level.waters:
		if x >= w.from and x <= w.to:
			return w.y
	return NOTHING


func spawn(letter: String, n: int = 0) -> Vector2:
	var all: Array = spawns.get(letter, [])
	if n < all.size():
		return all[n]
	return Vector2(300, stands(300, -NOTHING)) if letter == "P" else Vector2.ZERO


# --- what the bodies ask ------------------------------------------------------------------------------------------------------------------

func kind(_x: int, _y: int) -> int:
	return AIR


## What carries a box so wide, with its middle at x: the highest ground under it, where a corner that lies aside counts as lower.
func _carries(half: int, x: int) -> int:
	if not _carry.has(half):
		_carry[half] = _reckon(half)
	return _carry[half][clampi(x, 0, line.size() - 1)]


func _reckon(half: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	out.resize(line.size())
	var last := line.size() - 1
	var aside: Array[int] = [0]
	for d in range(STEP, half, STEP):
		aside.append(d)
		aside.append(-d)
	aside.append(half - 1)
	aside.append(1 - half)
	var coarse := PackedInt32Array()
	coarse.resize(last / STEP + 2)
	for i in coarse.size():
		var best := NOTHING
		for d in aside:
			var x := i * STEP + d
			if x >= 0 and x <= last and line[x] < NOTHING:
				best = mini(best, line[x] + int(absi(d) * LEAN))
		coarse[i] = best
	for x in out.size():                                   # between two samples: straight, unless one of them hangs over nothing
		var a := coarse[x / STEP]
		var b := coarse[x / STEP + 1]
		out[x] = maxi(a, b) if absi(a - b) > STEP * 2 else a + (b - a) * (x % STEP) / STEP
		if line[x] < NOTHING and absi(out[x] - line[x]) <= 2:
			out[x] = line[x]
	return out


static func _half(wide_: int) -> int:
	return maxi(ceili(wide_ / 8.0) * 4, 4)


func solid(r: Rect2i) -> bool:
	if r.position.x < 0 or r.end.x > level.wide:                  # both ends of a place are walls, unless there are more maps to walk to
		if ActWorld.maps.size() <= 1:
			return true
	if r.size.x <= 6:
		# a tall thin box is somebody who looks for a wall at his side: ground that he can walk up is none
		return line[clampi(r.position.x + r.size.x / 2, 0, line.size() - 1)] < r.end.y - (r.size.y / 5 if r.size.y >= 16 else 0)
	var x := r.position.x + r.size.x / 2
	var y := _carries(_half(r.size.x), x)
	if r.size.y > 1:
		var last := line.size() - 1                               # the samples of _carries() may miss the last px of a fast one: both corners are asked too
		var corner := mini(line[clampi(r.position.x, 0, last)], line[clampi(r.end.x - 1, 0, last)])
		return mini(y, corner + int(r.size.x * 0.5 * LEAN)) < r.end.y - LOWER
	for b: Dictionary in boards:                                  # a deck that begins here lies higher: one_way() has it
		if x >= b.from and x <= b.to and b.line[x - b.from] < y and absi(b.line[x - b.from] - r.position.y) <= HOLD:
			return false
	return _under(r, y, false)


func one_way(y: int, x0: int, x1: int) -> bool:
	for b: Dictionary in boards:
		if x1 <= b.from or x0 > b.to:
			continue
		var own: int = b.line[clampi((x0 + x1) / 2 - b.from, 0, b.line.size() - 1)]
		if absi(own - y) <= HOLD and _under(Rect2i(x0, y, x1 - x0, 1), own, true):
			return true
	return false


## A body asks whether there is a floor at its feet. On a slope it is set onto it in the same moment: it goes up and down with the ground.
func _under(r: Rect2i, y: int, board: bool) -> bool:
	if y == r.position.y:
		_tell(r, y, board)
		return true
	var way := y - r.position.y
	if way > HOLD or way < -(HOLD if board else 1 << 12):
		return false
	for a in ActWorld.actors:
		if int(a.position.y) == r.position.y and a.size.x == r.size.x and int(a.position.x) - a.size.x / 2 == r.position.x:
			if way > 0 and not a.on_floor or way < 0 and board and (a.vel.y < 0.0 or a.drop > 0):
				return false
			a.position.y = y
			a.stands_on = _word(wears(a.position.x, y))
			return true
	return way < 0 and not board


func _tell(r: Rect2i, y: int, _board_: bool) -> void:
	for a in ActWorld.actors:
		if int(a.position.y) == y and int(a.position.x) - a.size.x / 2 == r.position.x:
			a.stands_on = _word(wears(a.position.x, y))
			return


## The words of ActBody.moved: stone, wood, earth, grass, wet ...
static func _word(what: String) -> String:
	return {"path": "earth", "wood": "wood", "unseen": "wood", "stone": "stone"}.get(what, "grass")


func touches(_r: Rect2i, _wanted: int) -> bool:
	return false


func first(_r: Rect2i, _wanted: int) -> Vector2i:
	return Vector2i(-1, -1)


func spikes(_r: Rect2i) -> bool:
	return false


func strike(r: Rect2i, _damage: int) -> int:
	struck.emit(r)
	return 0


## The same line for bodies of the engine: loose things, rays.
func _build_bodies() -> void:
	for b in _bodies:
		b.queue_free()
	_bodies.clear()
	if not is_inside_tree():
		return
	for way in 2:
		var body := StaticBody2D.new()
		body.collision_layer = LAYER_WORLD
		body.collision_mask = 0
		for one: Dictionary in (pieces if way == 0 else boards):
			for i in one.points.size() - 1:
				if way == 0 and one.wears[i] == "wood":
					continue
				var c := CollisionShape2D.new()
				var s := SegmentShape2D.new()
				s.a = one.points[i]
				s.b = one.points[i + 1]
				c.shape = s
				c.one_way_collision = way == 1
				body.add_child(c)
		add_child(body)
		_bodies.append(body)


func _draw_chunk(_canvas: Node2D, _i: int) -> void:
	pass
