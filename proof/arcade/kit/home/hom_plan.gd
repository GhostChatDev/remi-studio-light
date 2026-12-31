class_name HomPlan
extends RefCounted
## A floor plan as signs. Lines with a word first are settings, the others are the house seen from above; one sign is `cell` metres.
##   # wall   D door   W window   space floor        b bed (two beside each other)   t table   s shelf   f fire   l lamp
##   name Cottage     cell 1.0     high 2.7     thick 0.2     roof gable | flat | none     wall #f4e6cc     tiles #c8503c
## Walls stand on the middle of their signs. problems() says in plain words what is wrong; nobody has to read this file.

const WALLS: String = "#DW"
const THINGS: String = "btsfl"
const DOOR_LEAST: float = 0.9            # metres; a hero with a sword gets through
const ROOFS: Array[String] = ["gable", "flat", "none"]
const FOUR: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

var name: String = "House"
var cell: float = 1.0
var high: float = 2.7
var thick: float = 0.2
var roof: String = "gable"
var wall: Color = Color("#f4e6cc")
var tiles: Color = Color("#c8503c")
var rows: PackedStringArray = []
var size: Vector2i                       # signs
var told: Array[String] = []             # lines that were not understood
var _room: Dictionary = {}               # square between four signs -> number of its room; 0 is outside


static func read(text: String) -> HomPlan:
	var out := HomPlan.new()
	for line in text.replace("\r", "").replace("\t", "    ").split("\n"):
		var word := line.get_slice(" ", 0)
		if out.rows.is_empty() and word in ["name", "cell", "high", "thick", "roof", "wall", "tiles"]:
			out._set_word(word, line.substr(word.length()).strip_edges())
		elif line.strip_edges() != "" or not out.rows.is_empty():
			for i in line.length():
				if not line[i] in WALLS + THINGS + " .":
					out.told.append("line \"%s\": the sign %s means nothing here" % [line.strip_edges(), line[i]])
			out.rows.append(line.replace(".", " "))
	while not out.rows.is_empty() and out.rows[-1].strip_edges() == "":
		out.rows.remove_at(out.rows.size() - 1)
	for r in out.rows:
		out.size.x = maxi(out.size.x, r.length())
	out.size.y = out.rows.size()
	for i in out.rows.size():
		out.rows[i] = out.rows[i].rpad(out.size.x)
	out._rooms()
	return out


func _set_word(word: String, value: String) -> void:
	match word:
		"name": name = value
		"roof":
			if value in ROOFS:
				roof = value
			else:
				told.append("roof %s: there is %s" % [value, ", ".join(ROOFS)])
		"wall", "tiles":
			if Color.html_is_valid(value):
				set(word, Color.html(value))
			else:
				told.append("%s %s: a colour looks like #c8503c" % [word, value])
		_:
			var allowed: Array = {"cell": [0.25, 4.0], "high": [2.0, 12.0], "thick": [0.05, 1.0]}[word]
			if value.is_valid_float() and value.to_float() >= allowed[0] and value.to_float() <= allowed[1]:
				set(word, value.to_float())
			else:
				told.append("%s %s: a number of metres, %s to %s" % [word, value, allowed[0], allowed[1]])


func text() -> String:
	return "name %s\ncell %s\nhigh %s\nroof %s\nwall #%s\ntiles #%s\n%s\n" % [name, cell, high, roof, wall.to_html(false), tiles.to_html(false), "\n".join(Array(rows).map(func(r: String) -> String: return r.strip_edges(false, true)))]


func at(p: Vector2i) -> String:
	return rows[p.y][p.x] if p.x >= 0 and p.y >= 0 and p.x < size.x and p.y < size.y else " "


func is_wall(p: Vector2i) -> bool:
	return WALLS.contains(at(p))


## The way a door or window goes along: x or z; ZERO when it stands in a corner or alone.
func along(p: Vector2i) -> Vector2i:
	var x := is_wall(p + Vector2i(1, 0)) and is_wall(p - Vector2i(1, 0))
	var z := is_wall(p + Vector2i(0, 1)) and is_wall(p - Vector2i(0, 1))
	return Vector2i(1, 0) if x and not z else Vector2i(0, 1) if z and not x else Vector2i.ZERO


## Where a sign stands, in metres from the middle of the house.
func spot(p: Vector2) -> Vector3:
	return Vector3((p.x - (size.x - 1) * 0.5) * cell, 0.0, (p.y - (size.y - 1) * 0.5) * cell)


## The walls as straight pieces: {"from", "to" (in signs, along `way`), "line", "way", "kind"}. A corner belongs to both.
func pieces() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for way: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
		var side := Vector2i(way.y, way.x)
		for line in size.y if way.x == 1 else size.x:
			var run: Array[String] = []
			var long := size.x if way.x == 1 else size.y
			for i in long + 1:
				var p := way * i + side * line
				var s := at(p) if i < long else " "
				if WALLS.contains(s) and not (s != "#" and along(p) == side):
					run.append(s)
					continue
				if run.size() > 1:
					_pieces_of(run, i - run.size(), line, way, out)
				run = []
	return out


static func _pieces_of(run: Array[String], first: int, line: int, way: Vector2i, out: Array[Dictionary]) -> void:
	for k in run.size():
		var a := first + k - (0.5 if k > 0 else 0.0)
		var b := first + k + (0.5 if k < run.size() - 1 else 0.0)
		if k > 0 and run[k] == run[k - 1]:
			out[-1].to = b
		else:
			out.append({"from": a, "to": b, "line": line, "way": way, "kind": run[k]})


## Floods the squares between the signs: first from outside, then room by room.
func _rooms() -> void:
	_room = {}
	var number := 0
	for z in range(-1, size.y):
		for x in range(-1, size.x):
			if _room.has(Vector2i(x, z)):
				continue
			var open: Array[Vector2i] = [Vector2i(x, z)]
			_room[open[0]] = number
			while not open.is_empty():
				var p: Vector2i = open.pop_back()
				for d in FOUR:
					var q := p + d
					if q.x >= -1 and q.y >= -1 and q.x < size.x and q.y < size.y and not _room.has(q) and not _shut(p, d):
						_room[q] = number
						open.append(q)
			number += 1


## Stands a wall, a door or a window between this square and the next one that way?
func _shut(p: Vector2i, d: Vector2i) -> bool:
	var a := p + Vector2i(1 if d.x > 0 else 0, 1 if d.y > 0 else 0)
	return is_wall(a) and is_wall(a + Vector2i(absi(d.y), absi(d.x)))


## Number of the room at a place in signs; 0 outside.
func room(p: Vector2) -> int:
	return _room.get(Vector2i(floori(p.x), floori(p.y)), 0)


func rooms() -> int:
	return (_room.values().max() if not _room.is_empty() else 0)


func inside() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for p: Vector2i in _room:
		if _room[p] > 0:
			out.append(p)
	return out


## Which rooms a door joins, [a, b]; [] when it stands wrong.
func joins(p: Vector2i) -> Array[int]:
	var way := along(p)
	if way == Vector2i.ZERO:
		return []
	var side := Vector2(way.y, way.x) * 0.5
	return [room(Vector2(p) - side), room(Vector2(p) + side)]


## Rooms one gets to from outside through the doors.
func open_rooms() -> Dictionary:
	var seen := {0: true}
	var more := true
	while more:
		more = false
		for p in doors():
			var pair := joins(p)
			if pair.size() == 2 and seen.has(pair[0]) != seen.has(pair[1]):
				seen[pair[0]] = true
				seen[pair[1]] = true
				more = true
	return seen


func doors() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for z in size.y:
		for x in size.x:
			if rows[z][x] == "D":
				out.append(Vector2i(x, z))
	return out


## What keeps this from being a house, in plain sentences.
func problems() -> Array[String]:
	var out := told.duplicate()
	if rooms() == 0:
		out.append("there is no closed room: the walls have a gap%s" % _gap())
		return out
	for z in size.y:
		for x in size.x:
			var p := Vector2i(x, z)
			if at(p) in "DW" and along(p) == Vector2i.ZERO:
				out.append("the %s in line %d, sign %d stands in a corner or alone: a wall must go on at both sides" % ["door" if at(p) == "D" else "window", z + 1, x + 1])
	var seen := open_rooms()
	for n in range(1, rooms() + 1):
		if not seen.has(n):
			var where: Vector2i = _room.find_key(n)
			out.append("nobody gets into the room at line %d, sign %d: it has no door" % [where.y + 2, where.x + 2])
	for piece in pieces():
		if piece.kind == "D" and (piece.to - piece.from) * cell < DOOR_LEAST:
			out.append("a door is only %.1f m wide, %.1f is the least: write DD or a larger cell" % [(piece.to - piece.from) * cell, DOOR_LEAST])
			break
	return out


## The first end of a wall that leads nowhere.
func _gap() -> String:
	for z in size.y:
		for x in size.x:
			var p := Vector2i(x, z)
			if is_wall(p) and FOUR.filter(func(d: Vector2i) -> bool: return is_wall(p + d)).size() == 1:
				return ", perhaps at line %d, sign %d" % [z + 1, x + 1]
	return ""


## The roof as rectangles of squares, [x, z, wide, deep]: the largest first; a wing reaches into it, so that the two roofs meet.
func wings() -> Array[Rect2i]:
	var all := {}
	for p in inside():
		all[p] = true
	var left := all.duplicate()
	var out: Array[Rect2i] = []
	while not left.is_empty() and out.size() < 12:
		var best := Rect2i()
		var worth := -1.0
		for p: Vector2i in all:
			var deep := size.y
			var x := p.x
			var news := 0
			while all.has(Vector2i(x, p.y)):
				var z := p.y
				while z < p.y + deep and all.has(Vector2i(x, z)):
					z += 1
				deep = z - p.y
				news = 0
				for q: Vector2i in left:
					news += int(q.x >= p.x and q.x <= x and q.y >= p.y and q.y < p.y + deep)
				var good := news * 100.0 + (x - p.x + 1) * deep
				if news > 0 and good > worth:
					worth = good
					best = Rect2i(p, Vector2i(x - p.x + 1, deep))
				x += 1
		out.append(best)
		for q: Vector2i in left.keys():
			if best.has_point(q):
				left.erase(q)
	return out
