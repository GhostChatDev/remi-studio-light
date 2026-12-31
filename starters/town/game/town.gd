class_name GameTown
extends RefCounted
## One town: rows of signs seen from above, and its houses. It draws nothing: it knows how high each square is and from which one can walk to which.
## The town that is played lies in game/town.json; tools/place.gd makes one from a sentence, and every sign may be changed by hand.
##   land    0..9 ground so many steps high, ~ water, ^ v < > stairs that go up that way (^ away from us), = a bridge
##   floor   . grass, : a way, # the square
##   things  T tree, L lantern, B barrel, b bench, W well, S stall, g a bed of vegetables, M the landmark (its north-west square of 2 x 2), N somebody who knows the way, o coin, Y a boat (on the water)
##   houses  x, z its north-west square, w and d how many squares wide and deep, face (s e w) where its door is, who lives there, plan a file of kit/home for one that is walked into

const T: float = 2.0                     # metres, a square
const STEP: float = 1.0                  # metres, a step of the land
const DEEP: int = -99
const UP: Dictionary = {"^": Vector2i(0, -1), "v": Vector2i(0, 1), "<": Vector2i(-1, 0), ">": Vector2i(1, 0)}
const FACE: Dictionary = {"s": Vector2i(0, 1), "e": Vector2i(1, 0), "w": Vector2i(-1, 0)}
const SOLID: String = "TLBbWSMNg"         # nobody walks through these squares
const FOUR: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

var data: Dictionary = {}
var land: Array = []
var floor_: Array = []
var things: Array = []
var houses: Array = []
var size: Vector2i
var _level: Dictionary = {}              # square -> height in steps; of stairs the lower end
var _axis: Dictionary = {}               # square of a bridge -> the way over it
var _full: Dictionary = {}               # squares somebody or something stands on
var _ways := AStar2D.new()


func _init(from: Dictionary) -> void:
	data = from
	land = from.land
	floor_ = from.floor
	things = from.things
	houses = from.get("houses", [])
	size = Vector2i((land[0] as String).length(), land.size())
	for z in size.y:
		for x in size.x:
			_measure(Vector2i(x, z))
			if SOLID.contains(things[z][x]):
				_full[Vector2i(x, z)] = true
				if things[z][x] == "M":
					for p: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
						_full[Vector2i(x, z) + p] = true
	for h: Dictionary in houses:
		for p in squares(h):
			_full[p] = true
	for p: Vector2i in _level:
		if not _full.has(p) and _level[p] != DEEP:
			_ways.add_point(_id(p), Vector2(p), 1.0 if floor_[p.y][p.x] != "." else 1.7)
	for p: Vector2i in _level:
		for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			if walks(p, p + d):
				_ways.connect_points(_id(p), _id(p + d))


static func read(path: String) -> GameTown:
	return GameTown.new(JSON.parse_string(FileAccess.get_file_as_string(path)))


func sign_at(p: Vector2i) -> String:
	return land[p.y][p.x] if p.x >= 0 and p.y >= 0 and p.x < size.x and p.y < size.y else "~"


func _measure(p: Vector2i) -> void:
	var s := sign_at(p)
	_level[p] = DEEP
	if s.is_valid_int():
		_level[p] = s.to_int()
	elif UP.has(s):
		var low := p - (UP[s] as Vector2i)              # more stairs may follow each other: down to the ground they begin on
		var down := 0
		while sign_at(low) == s:
			low -= UP[s] as Vector2i
			down += 1
		_level[p] = (sign_at(low).to_int() if sign_at(low).is_valid_int() else _deck(low)[0]) + down
	elif s == "=":
		var deck := _deck(p)
		_level[p] = deck[0]
		_axis[p] = deck[1]


## [height, the way over it] of a bridge: the ground at both of its ends, which are as high as each other.
func _deck(p: Vector2i) -> Array:
	for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
		var ends: Array[int] = []
		for way: Vector2i in [d, -d]:
			var q := p
			while sign_at(q) == "=":
				q += way
			if sign_at(q).is_valid_int():
				ends.append(sign_at(q).to_int())
			elif UP.has(sign_at(q)) and UP[sign_at(q)] == way:      # stairs that begin where the bridge ends
				ends.append(-1)
		if ends.size() == 2 and (ends[0] == ends[1] or -1 in ends) and ends.max() >= 0:
			return [ends.max(), d]
	return [DEEP, Vector2i.ZERO]


## In steps; DEEP is water.
func level(p: Vector2i) -> int:
	return _level.get(p, DEEP)


## How high a square is where it meets the next one that way, or DEEP where nobody gets over: water, the side of stairs, the rail of a bridge.
func edge(p: Vector2i, way: Vector2i) -> int:
	var s := sign_at(p)
	if UP.has(s):
		return level(p) + 1 if UP[s] == way else level(p) if UP[s] == -way else DEEP
	if s == "=" and _axis[p] != way and _axis[p] != -way:
		return DEEP
	return level(p)


func clear(p: Vector2i) -> bool:
	return level(p) != DEEP and not _full.has(p)


func walks(a: Vector2i, b: Vector2i) -> bool:
	return clear(a) and clear(b) and edge(a, b - a) != DEEP and edge(a, b - a) == edge(b, a - b)


func squares(h: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for z in int(h.d):
		for x in int(h.w):
			out.append(Vector2i(int(h.x) + x, int(h.z) + z))
	return out


## The square before the door.
static func door(h: Dictionary) -> Vector2i:
	var at := Vector2i(int(h.x), int(h.z))
	match h.face:
		"e": return at + Vector2i(int(h.w), int(h.d) / 2)
		"w": return at + Vector2i(-1, int(h.d) / 2)
	return at + Vector2i(int(h.w) / 2, int(h.d))


## The way on foot, square by square; empty when there is none.
func path(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if _ways.has_point(_id(a)) and _ways.has_point(_id(b)):
		for p in _ways.get_point_path(_id(a), _id(b)):
			out.append(Vector2i(p))
	return out


## All squares one gets to from there.
func reach(from: Vector2i) -> Dictionary:
	var seen := {from: true}
	var open: Array[Vector2i] = [from]
	while not open.is_empty():
		var p: Vector2i = open.pop_back()
		for q in _ways.get_point_connections(_id(p)) if _ways.has_point(_id(p)) else PackedInt64Array():
			var n := Vector2i(int(q) % 1000, int(q) / 1000)
			if not seen.has(n):
				seen[n] = true
				open.append(n)
	return seen


static func _id(p: Vector2i) -> int:
	return p.y * 1000 + p.x


## The middle of a square, on the ground.
func spot(p: Vector2i) -> Vector3:
	return Vector3((p.x + 0.5) * T, 0.0 if level(p) == DEEP else (level(p) + (0.5 if UP.has(sign_at(p)) else 0.0)) * STEP, (p.y + 0.5) * T)


static func square(at: Vector3) -> Vector2i:
	return Vector2i(floori(at.x / T), floori(at.z / T))


func start() -> Vector2i:
	return door(post())


func post() -> Dictionary:
	return houses[0]


## The houses with a letter to bring.
func letters() -> Array:
	return houses.filter(func(h: Dictionary) -> bool: return h.get("letter", false))


static func tall(h: Dictionary) -> float:
	return 2.7 * h.get("high", 1) + minf(h.w, h.d) * T * 0.42


## Is the sight free from a to b? The land, houses and trees count.
func sees(a: Vector3, b: Vector3) -> bool:
	var far := a.distance_to(b)
	var t := 0.8
	while t < far - 0.8:
		var p := a.lerp(b, t / far)
		var q := square(p)
		var top := float(level(q)) * STEP
		if _full.has(q):
			if not things[q.y][q.x] in ".oLBbNg":
				top += 2.6
			for h: Dictionary in houses:
				if Rect2i(h.x, h.z, h.w, h.d).has_point(q):
					top += tall(h) * 0.85
		if p.y < top - 0.05:
			return false
		t += 0.5
	return true
