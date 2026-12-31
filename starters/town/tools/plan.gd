extends RefCounted
## Throws the dice for one town: hills, water, streets, houses, trees. The same settings and the same number give the same town. It is only a plan:
## judge() says how good it is, and tools/place.gd sends somebody through before anybody sees it.

const SIZES: Array[Vector2i] = [Vector2i(24, 20), Vector2i(31, 25), Vector2i(40, 31)]
const HOUSES: Array[int] = [6, 10, 16]
const LETTERS: Array[int] = [3, 4, 6]
const MOST_LETTERS: int = 8                # more names do not fit on the picture beside the thumb ring
const KNOTS: Array[int] = [3, 5, 9]                   # places the streets have to reach
const PEOPLE: Array[String] = ["Ada", "Bruno", "Cleo", "Dov", "Edda", "Finn", "Greta", "Hugo", "Ines", "Jory", "Kaja", "Lorenz", "Mina", "Nils", "Olga", "Pavel", "Runa", "Sven", "Tilda", "Udo"]
const ROOFS: Array[String] = ["red", "blue", "green", "yellow", "brown"]
const FIRST: Array[String] = ["Moss", "Hollow", "Bell", "Amber", "Otter", "Thistle", "Willow", "Lark", "Fern", "Copper"]
const LAST: Array[String] = ["ford", "stead", "gate", "wick", "haven", "bridge", "field", "rest"]
const N: Vector2i = Vector2i(0, -1)
const STAIR: Dictionary = {Vector2i(0, -1): "^", Vector2i(0, 1): "v", Vector2i(-1, 0): "<", Vector2i(1, 0): ">"}

var w: Dictionary
var rnd := RandomNumberGenerator.new()
var size: Vector2i
var land: Array[PackedStringArray] = []
var floor_: Array[PackedStringArray] = []
var things: Array[PackedStringArray] = []
var houses: Array[Dictionary] = []
var kept: Dictionary = {}                              # squares that no street may take
var square := Rect2i()
var mark := Vector2i(-1, -1)


## A town, or {} when these dice give none.
func make(wish: Dictionary, dice: int) -> Dictionary:
	w = wish
	rnd.seed = hash([wish.wish, dice])
	size = SIZES[w.size]
	_land()
	if not _places() or not _streets() or not _homes():
		return {}
	_dress()
	var rows := func(of: Array[PackedStringArray]) -> Array: return of.map(func(r: PackedStringArray) -> String: return "".join(r))
	return {"name": _of(FIRST) + _of(LAST), "wish": w.wish, "dice": dice, "sky": w.sky, "season": w.season, "mark": w.mark if w.mark != "" else ["tower", "mill", "oak"][rnd.randi() % 3],
		"land": rows.call(land), "floor": rows.call(floor_), "things": rows.call(things), "houses": houses}


func _of(list: Array[String]) -> String:
	return list[rnd.randi() % list.size()]


func _at(of: Array[PackedStringArray], p: Vector2i) -> String:
	return of[p.y][p.x] if p.x >= 0 and p.y >= 0 and p.x < size.x and p.y < size.y else "~"


func _put(of: Array[PackedStringArray], p: Vector2i, s: String) -> void:
	of[p.y][p.x] = s


## The ground rises away from us, so that what is behind is seen over what is before it.
func _land() -> void:
	for z in size.y:
		var dots := ".".repeat(size.x).split("")
		land.append(dots.duplicate())
		floor_.append(dots.duplicate())
		things.append(dots.duplicate())
	var waves := FastNoiseLite.new()
	waves.seed = rnd.randi()
	waves.frequency = 0.07
	var steps: int = w.steps
	var top := rnd.randf_range(0.2, 0.8) * size.x        # where the hill comes nearest to us
	var slope := rnd.randf_range(0.0, 0.45)
	var first := size.y * (0.34 if steps < 3 else 0.55)
	for x in size.x:
		for z in size.y:
			var high := 1
			for i in range(1, steps):
				var from := first * (1.0 - (i - 1.0) / maxf(steps - 1.0, 1.0)) - slope * absf(x - top) + roundf(waves.get_noise_2d(x * 1.0, i * 40.0) * 5.0)
				high += int(z < from)
			_put(land, Vector2i(x, z), str(high))
	var wet := func(p: Vector2i) -> void: _put(land, p, "~")
	if w.sea != "":
		var side: int = [1, 2, 3, 2][rnd.randi() % 4]    # east, south, west: never behind the town
		for x in size.x:
			for z in size.y:
				for s: Array in [[0, z], [1, size.x - 1 - x], [2, size.y - 1 - z], [3, x]]:
					var deep: float = (3.0 if w.sea == "round" else 5.0) + waves.get_noise_2d(x * 1.6 + s[0] * 90, z * 1.6) * 4.0
					if (w.sea == "round" or s[0] == side) and s[1] < maxf(deep, 1.0):
						wet.call(Vector2i(x, z))
	if w.river:
		var down := rnd.randf() < 0.5 or steps > 2
		var at := (size.x if down else size.y) * rnd.randf_range(0.36, 0.64) + (0.0 if down else 2.0)
		for i in size.y if down else size.x:
			var c := roundi(at + waves.get_noise_2d(i * 0.7, 700.0) * 6.0)
			for k in 2:
				var p := Vector2i(c + k, i) if down else Vector2i(i, c + k)
				if Rect2i(Vector2i.ZERO, size).has_point(p):
					wet.call(p)
	if w.pond:
		var c := Vector2(size) * Vector2(rnd.randf_range(0.25, 0.75), rnd.randf_range(0.6, 0.8))
		for x in size.x:
			for z in size.y:
				if ((Vector2(x, z) - c) / Vector2(3.4, 2.3)).length() + waves.get_noise_2d(x * 3.0, z * 3.0) * 0.5 < 1.0:
					wet.call(Vector2i(x, z))


## Is all of it dry, equally high and still free?
func _even(r: Rect2i) -> bool:
	if not Rect2i(Vector2i.ONE, size - Vector2i(2, 2)).encloses(r):
		return false
	var h := _at(land, r.position)
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var p := Vector2i(x, z)
			if _at(land, p) != h or not h.is_valid_int() or kept.has(p) or _at(floor_, p) != "." or _at(things, p) != ".":
				return false
	return true


## First the two places everybody remembers: the square, and what one sees from it.
func _places() -> bool:
	var broad := Vector2i(6, 5) if w.market else Vector2i(5, 4)
	var best := INF
	var aim := Vector2(size) * Vector2(rnd.randf_range(0.35, 0.65), 0.66)
	for x in size.x:
		for z in size.y:
			var r := Rect2i(Vector2i(x, z), broad)
			if _even(r) and Vector2(r.get_center()).distance_to(aim) < best:
				best = Vector2(r.get_center()).distance_to(aim)
				square = r
	if best == INF:
		return false
	for x in range(square.position.x, square.end.x):
		for z in range(square.position.y, square.end.y):
			_put(floor_, Vector2i(x, z), "#")
	best = -INF
	for x in size.x:
		for z in size.y:
			var r := Rect2i(Vector2i(x, z), Vector2i(4, 4))        # the mark is 2 x 2 in the middle of it
			if _even(r):
				var good := _at(land, Vector2i(x, z)).to_int() * 6.0 - absf(x + 2 - square.get_center().x) * 0.4 + rnd.randf() * 3.0 - (20.0 if z + 4 > square.position.y else 0.0) - z * 0.15
				if good > best:
					best = good
					mark = Vector2i(x + 1, z + 1)
	if mark.x < 0:
		return false
	_put(things, mark, "M")
	for x in 2:
		for z in 2:
			kept[mark + Vector2i(x, z)] = true
	return true


func _streets() -> bool:
	var middle := square.get_center()
	if not _street(middle, mark + Vector2i(rnd.randi() % 2, 2), true):
		return false
	var knots: Array[Vector2i] = []
	for turn in 300:
		var p := Vector2i(rnd.randi_range(2, size.x - 3), rnd.randi_range(3, size.y - 3))
		if _even(Rect2i(p, Vector2i.ONE)) and Vector2(p).distance_to(middle) > 6.0 and knots.all(func(q: Vector2i) -> bool: return Vector2(p).distance_to(q) > 6.5):
			if _street(p, middle, true):
				knots.append(p)
		if knots.size() >= KNOTS[w.size]:
			break
	if knots.size() < KNOTS[w.size] - 1:
		return false
	knots.append(mark + Vector2i(0, 2))
	for i in knots.size():                                     # and round again: a second way between two that are near each other
		var others := knots.filter(func(q: Vector2i) -> bool: return q != knots[i])
		others.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Vector2(a).distance_to(knots[i]) < Vector2(b).distance_to(knots[i]))
		if i < 2 + w.size:
			_street(knots[i], others[0], false)
	return true


## The cheapest way from a to b over this ground becomes a street, with stairs where it climbs and bridges where it is wet. share: it likes streets that are there.
func _street(a: Vector2i, b: Vector2i, share: bool) -> bool:
	var cost := {}                                             # [square, the way it was entered] -> cost
	var from := {}
	var open: Array[Array] = [[]]                              # one list for each cost, from cheap to dear
	open[0].append([a, Vector2i.ZERO])
	cost[[a, Vector2i.ZERO]] = 0
	var now := 0
	var end: Array = []
	while now < open.size() and end.is_empty():
		var i := 0
		while i < open[now].size():
			var here: Array = open[now][i]
			i += 1
			if cost[here] != now:
				continue
			if here[0] == b and _at(land, b).is_valid_int():
				end = here
				break
			for d: Vector2i in STAIR:
				var price := _price(here[0], here[1], d, share)
				var next := [here[0] + d, d]
				if price > 0 and now + price < cost.get(next, 999999):
					cost[next] = now + price
					from[next] = here
					while open.size() <= now + price:
						open.append([])
					open[now + price].append(next)
		now += 1
	if end.is_empty():
		return false
	while from.has(end):
		var was: Array = from[end]
		_lay(was[0], end[0], end[1])
		end = was
	return true


func _high(p: Vector2i) -> int:
	return _at(land, p).to_int() if _at(land, p).is_valid_int() else -1


## What a step costs in tenths, 0 when it can not be made. A stair is never entered from its side, and a bridge goes straight on.
func _price(t: Vector2i, was: Vector2i, d: Vector2i, share: bool) -> int:
	var n := t + d
	if not Rect2i(Vector2i.ONE, size - Vector2i(2, 2)).has_point(n) or kept.has(n) or d == -was:
		return 0
	var here := _at(land, t)
	var there := _at(land, n)
	var before := t - was
	var out := 10 + (0 if was == d or was == Vector2i.ZERO else 5 if w.crooked < 1.0 else 1)
	if _at(floor_, n) != ".":
		out -= 6 if share else 0
	elif _at(floor_, n + Vector2i(d.y, d.x)) == ":" or _at(floor_, n - Vector2i(d.y, d.x)) == ":":
		out += 8                                               # not a second street right beside the first
	out += int(w.crooked * float(hash(n) % 7))
	if STAIR.values().has(here) or here == "=" or here == "~":
		if d != was:
			return 0
	elif was != Vector2i.ZERO and _high(before) > _high(t) and d != was:      # he just came down: this will be stairs
		return 0
	if there == "~":
		if here != "~" and here != "=" and not here.is_valid_int():
			return 0
		var wide := 1
		while _at(land, n + d * wide) == "~" and wide < 6:
			wide += 1
		return out + 25 if wide < 5 and _at(land, n + d * wide).is_valid_int() and _high(n + d * wide) == _shore(t, d) else 0
	if there == "=" or STAIR.values().has(there):
		var fits: bool = there == STAIR[d] or there == STAIR[-d] or there == "=" and (_at(land, n + d) == "=" or _at(land, n - d) == "=")
		return out if fits and (here == there or _at(floor_, t) != ".") else 0      # only as the street there goes already
	if not here.is_valid_int():
		return out                                             # off the bridge or the stairs
	var climb := _high(n) - _high(t)
	if absi(climb) > 1:
		return 0
	if climb == 1 and (was != d or _high(before) != _high(t) or _at(floor_, t) != "."):
		return 0
	if climb == -1 and (_at(floor_, n) != "." or _high(n + d) != _high(n) or kept.has(n + d)):
		return 0
	return out + (14 if climb != 0 else 0)


func _shore(t: Vector2i, d: Vector2i) -> int:
	while _at(land, t) in ["~", "="]:
		t -= d
	return _high(t)


func _lay(t: Vector2i, n: Vector2i, d: Vector2i) -> void:
	for p: Vector2i in [t, n]:
		if _at(floor_, p) == ".":
			_put(floor_, p, ":")
	if _at(land, n) == "~":
		_put(land, n, "=")
	elif _high(t) > 0 and _high(n) == _high(t) + 1:
		_put(land, t, STAIR[d])
	elif _high(n) > 0 and _high(t) == _high(n) + 1:
		_put(land, n, STAIR[-d])


## Houses stand along the streets with the door to them, where they hide as little of a street as they can.
func _homes() -> bool:
	var spots: Array[Array] = []
	for x in size.x:
		for z in size.y:
			var p := Vector2i(x, z)
			if _at(floor_, p) == "." or not _at(land, p).is_valid_int():
				continue
			for face: String in ["s", "s", "e", "w"]:
				var wide := rnd.randi_range(2, 3) if face == "s" else 2
				var deep := 2 if face == "s" else rnd.randi_range(2, 3)
				var h := {"w": wide, "d": deep, "face": face, "x": 0, "z": 0}
				var off := p - GameTown.door(h)
				h.x = off.x
				h.z = off.y
				var hides := 0
				for k in range(1, 5):
					for i in wide:
						hides += int(_at(floor_, Vector2i(off.x + i, off.y - k)) != ".")
				spots.append([rnd.randf() * 5.0 + hides * 1.4 + (0.0 if face == "s" else 1.5) + Vector2(p).distance_to(square.get_center()) * 0.12, h])
	spots.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var most: int = maxi(w.houses, 2) if w.houses > 0 else HOUSES[w.size]      # the post, and at least one door for a letter
	var doors := {}
	for s: Array in spots:
		var h: Dictionary = s[1]
		var r := Rect2i(h.x, h.z, h.w, h.d)
		var door := GameTown.door(h)
		if houses.size() >= most:
			break
		if not _even(r) or _at(land, r.position) != _at(land, door) or doors.keys().any(func(q: Vector2i) -> bool: return absi(q.x - door.x) + absi(q.y - door.y) < 3):
			continue
		doors[door] = true
		houses.append(h)
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				kept[Vector2i(x, z)] = true
	if houses.size() < mini(most, 4):
		return false
	var middle := square.get_center()                         # the post is the one nearest to the square; the letters go to those far from it and from each other
	houses.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(GameTown.door(a)).distance_to(middle) < Vector2(GameTown.door(b)).distance_to(middle))
	var names := PEOPLE.duplicate()
	for i in houses.size():
		var h := houses[i]
		h.who = names.pop_at(rnd.randi() % names.size()) if not names.is_empty() else "Somebody"
		h.roof = ROOFS[(i + rnd.randi() % 2) % ROOFS.size()]
		h.high = 2 if rnd.randf() < 0.35 else 1
	houses[0].erase("letter")
	var goal: Array[Vector2i] = [GameTown.door(houses[0])]
	for i in mini(mini(w.letters, MOST_LETTERS) if w.letters > 0 else LETTERS[w.size], houses.size() - 1):
		var best: Dictionary = {}
		var far := -1.0
		for h in houses.slice(1):
			var near: float = goal.map(func(q: Vector2i) -> float: return Vector2(q).distance_to(GameTown.door(h))).min()
			if not h.has("letter") and h.who != "Somebody" and near > far:
				far = near
				best = h
		best.letter = true
		goal.append(GameTown.door(best))
	return true


func _dress() -> void:
	var put := func(p: Vector2i, s: String) -> bool:
		if not _even(Rect2i(p, Vector2i.ONE)):
			return false
		_put(things, p, s)
		return true
	var c := square.get_center()
	_put(things, c, "W")
	var doors := houses.map(func(h: Dictionary) -> Vector2i: return GameTown.door(h))
	if w.market:                                               # stalls in the corners of the square, never before a door
		for p: Vector2i in [square.position, square.position + Vector2i(square.size.x - 1, 0), square.position + Vector2i(0, square.size.y - 1)]:
			if not doors.has(p):
				_put(things, p, "S")
	var ways: Array[Vector2i] = []
	for x in size.x:
		for z in size.y:
			if _at(floor_, Vector2i(x, z)) != ".":
				ways.append(Vector2i(x, z))
	var last: Array[Vector2i] = []
	for p in ways:                                             # a lantern every few steps, a bench or a barrel now and then, somebody who knows the way
		var side := p + ([Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)][rnd.randi() % 3] as Vector2i)
		if last.all(func(q: Vector2i) -> bool: return Vector2(q).distance_to(p) > 5.0) and put.call(side, "L"):
			last.append(p)
	for i in houses.size():
		put.call(doors[i] + Vector2i(1 if i % 2 else -1, 0), "BbB"[i % 3])
		var r := Rect2i(houses[i].x, houses[i].z, houses[i].w, houses[i].d)
		for p: Vector2i in [Vector2i(r.end.x, r.end.y - 1), Vector2i(r.position.x - 1, r.end.y - 1), Vector2i(r.end.x, r.position.y), Vector2i(r.position.x - 1, r.position.y)]:
			if i % 3 != 1 and put.call(p, "g"):                # a garden at two houses of three
				break
	for k in 2 + w.size:
		for turn in 30:
			var p := ways[rnd.randi() % ways.size()]
			if put.call(p + Vector2i(1, 0), "N"):
				break
	for x in size.x:                                           # trees: more of them where nobody goes, none where they would stand before a street
		for z in size.y:
			var p := Vector2i(x, z)
			var rim := mini(mini(x, size.x - 1 - x), mini(z, size.y - 1 - z)) < 2
			var hides := range(1, 4).any(func(k: int) -> bool: return _at(floor_, p + N * k) != ".")
			if rnd.randf() < (0.0 if hides else 0.11) * w.trees * (2.2 if rim else 1.0) and not doors.has(p):
				put.call(p, "T")
	if w.sea != "":                                            # boats, two squares from the shore
		var boats := 0
		for turn in 200:
			var p := Vector2i(rnd.randi_range(1, size.x - 2), rnd.randi_range(1, size.y - 2))
			if boats < 3 + w.size and _at(land, p) == "~" and _at(land, p + Vector2i(1, 0)) == "~" and _at(land, p - Vector2i(1, 0)) == "~" and [N * 2, N * 3, Vector2i(2, 0), Vector2i(-2, 0)].any(func(d: Vector2i) -> bool: return _at(land, p + d).is_valid_int()):
				_put(things, p, "Y")
				boats += 1
	var coins := 0
	for turn in 400:                                           # coins lie off the streets, so that looking round is worth it
		var p := Vector2i(rnd.randi_range(1, size.x - 2), rnd.randi_range(1, size.y - 2))
		if coins < 8 + 4 * w.size and _at(land, p).is_valid_int() and Vector2(p).distance_to(c) > 4.0 and put.call(p, "o"):
			coins += 1


## How good a plan is: numbers from 0 to 1 and what they mean, "all" together, "why" nobody may play it ("" when one may).
static func judge(place: GameTown, high: float, far: float, wide: float) -> Dictionary:
	var out := {"why": "", "all": 0.0, "steps": 0}
	var from := place.start()
	var seen := place.reach(from)
	for h: Dictionary in place.houses:
		if not seen.has(GameTown.door(h)):
			out.why = "nobody gets to the door of %s" % h.who
			return out
	var front := from
	for z in place.size.y:
		for x in place.size.x:
			var p := Vector2i(x, z)
			if place.things[z][x] == "M":
				front = p + Vector2i(0, 2)
			elif place.things[z][x] == "o" and not seen.has(p):
				place.things[z] = (place.things[z] as String).substr(0, x) + "." + (place.things[z] as String).substr(x + 1)      # a coin that nobody gets is none
	if not seen.has(front):
		out.why = "nobody gets to the landmark"
		return out
	var tour: Array[Vector2i] = []
	var here := from
	var open := place.letters().map(func(h: Dictionary) -> Vector2i: return GameTown.door(h))
	while not open.is_empty():
		open.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return place.path(here, a).size() < place.path(here, b).size())
		tour.append_array(place.path(here, open[0]))
		here = open.pop_front()
	tour.append_array(place.path(here, from))
	var once := {}
	var shown := 0
	var towers := 0
	var back := Vector3(0, sin(deg_to_rad(high)), cos(deg_to_rad(high))) * far
	var foot := place.spot(front - Vector2i(0, 1))
	var heights := {}
	for p in tour:
		once[p] = true
		heights[place.sign_at(p)] = true
		shown += int(place.sees(place.spot(p) + Vector3(0, 1.0, 0), place.spot(p) + Vector3(0, 1.0, 0) + back))
		towers += int(_in_picture(place, place.spot(p) + Vector3(0, 1.0, 0) + back, foot, high, wide))
	out.steps = tour.size()
	out["new ways"] = snappedf(minf(float(once.size()) / tour.size() * 1.4, 1.0), 0.01)
	out["in the picture"] = snappedf(float(shown) / tour.size(), 0.01)
	out["landmark seen"] = snappedf(float(towers) / tour.size(), 0.01)
	out["ups, downs, bridges"] = snappedf(minf(heights.size() / 5.0, 1.0), 0.01)
	var worst: float = minf(out["in the picture"], out["new ways"])
	out.all = snappedf(out["new ways"] * 0.25 + out["in the picture"] * 0.35 + minf(out["landmark seen"] * 2.0, 1.0) * 0.2 + out["ups, downs, bridges"] * 0.2 - maxf(0.6 - worst, 0.0) * 0.5, 0.01)
	return out


## Is a part of the landmark on the screen (as the camera looks when nobody turned it), with nothing before it?
static func _in_picture(place: GameTown, eye: Vector3, foot: Vector3, high: float, wide: float) -> bool:
	for y: float in [2.5, 4.5, 6.5]:
		var way := foot + Vector3(0, y, 1.7) - eye
		var up := rad_to_deg(atan2(way.y, -way.z)) + high
		if way.z < -3.0 and absf(up) < wide * 0.5 and absf(rad_to_deg(atan2(way.x, -way.z))) < wide * 0.8 and place.sees(eye, eye + way):
			return true
	return false


## 0 the same streets, 1 none in common.
static func apart(a: Dictionary, b: Dictionary) -> float:
	var both := 0
	var any := 0
	for z in a.floor.size():
		for x in (a.floor[z] as String).length():
			var one: bool = a.floor[z][x] != "."
			var two: bool = b.floor[z][x] != "."
			both += int(one and two)
			any += int(one or two)
	return 1.0 - float(both) / maxf(any, 1.0)
