class_name MonMap
extends RefCounted
## One map made of lines of text: what is solid, where grass grows, which way a ledge drops, doors and people.
## The legend says what a letter means: {"T": {"solid": true}, "\"": {"grass": true}, "v": {"ledge": "down"}}.

const DIRS: Dictionary = {"down": Vector2i.DOWN, "up": Vector2i.UP, "left": Vector2i.LEFT, "right": Vector2i.RIGHT}
const LETTERS: Dictionary = {"d": "down", "u": "up", "l": "left", "r": "right"}

var id: String = ""
var rows: Array = []
var legend: Dictionary = {}
var d: Dictionary = {}          # everything else the map file says
var size := Vector2i.ZERO


func _init(map_id: String, from: Dictionary, letters: Dictionary) -> void:
	id = map_id
	d = from
	rows = from.rows
	legend = letters
	size = Vector2i(rows[0].length(), rows.size())


func inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < size.x and p.y < size.y


func letter(p: Vector2i) -> String:
	return rows[p.y][p.x] if inside(p) else " "


func what(p: Vector2i) -> Dictionary:
	return legend.get(letter(p), {"solid": true})


func solid(p: Vector2i) -> bool:
	return what(p).get("solid", false)


## Where a step ends: {"to": place, "hop": bool}; hop is a ledge jumped from above, two places far. {} when it is blocked.
func step(from: Vector2i, dir: String) -> Dictionary:
	var to: Vector2i = from + DIRS[dir]
	if not inside(to) or solid(to):
		return {}
	var drop: String = what(to).get("ledge", "")
	if drop == "":
		return {"to": to, "hop": false}
	var over: Vector2i = to + DIRS[dir]
	if drop != dir or not inside(over) or solid(over) or what(over).has("ledge"):
		return {}
	return {"to": over, "hop": true}


func warp_at(p: Vector2i) -> Dictionary:
	for w: Dictionary in d.get("warps", []):
		if place(w.at) == p:
			return w
	return {}


static func place(a: Array) -> Vector2i:
	return Vector2i(int(a[0]), int(a[1]))


## All places that can be reached on foot, as {place: steps}. blocked: places nobody can enter, like people.
func flood(from: Vector2i, blocked: Dictionary = {}) -> Dictionary:
	var out := {from: 0}
	var todo: Array[Vector2i] = [from]
	var n := 0
	while n < todo.size():
		var p := todo[n]
		n += 1
		if p != from and not warp_at(p).is_empty():
			continue   # a door takes you away
		for dir: String in DIRS:
			var s := step(p, dir)
			if not s.is_empty() and not out.has(s.to) and not blocked.has(s.to):
				out[s.to] = out[p] + 1
				todo.append(s.to)
	return out


## The shortest way as a list of directions, [] when there is none (or when you are there).
func path(from: Vector2i, to: Vector2i, blocked: Dictionary = {}) -> Array[String]:
	var came := {from: ["", from]}
	var todo: Array[Vector2i] = [from]
	var n := 0
	while n < todo.size() and not came.has(to):
		var p := todo[n]
		n += 1
		if p != from and not warp_at(p).is_empty():
			continue
		for dir: String in DIRS:
			var s := step(p, dir)
			if not s.is_empty() and not came.has(s.to) and not blocked.has(s.to):
				came[s.to] = [dir, p]
				todo.append(s.to)
	var out: Array[String] = []
	var at := to
	while came.has(to) and at != from:
		out.push_front(came[at][0])
		at = came[at][1]
	return out


## Does somebody at a place, looking one way, see the target? Solid things block the look.
func sees(from: Vector2i, dir: String, reach: int, target: Vector2i) -> bool:
	var p := from
	for i in reach:
		p += DIRS[dir]
		if p == target:
			return true
		if not inside(p) or solid(p):
			return false
	return false


## One of the wild creatures here: {"kind", "level"}; {} when nothing lives here.
func wild(rng: RandomNumberGenerator) -> Dictionary:
	var list: Array = d.get("wild", {}).get("list", [])
	var all := 0
	for row: Array in list:
		all += int(row[3])
	if all == 0:
		return {}
	var n := rng.randi_range(1, all)
	for row: Array in list:
		n -= int(row[3])
		if n <= 0:
			return {"kind": row[0], "level": rng.randi_range(int(row[1]), int(row[2]))}
	return {}


## Mistakes in a set of maps: uneven rows, unknown letters, doors into walls, doors without a way back.
static func problems(maps: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for id: String in maps:
		var m: MonMap = maps[id]
		for y in m.rows.size():
			if m.rows[y].length() != m.size.x:
				out.append("%s row %d is %d long, not %d" % [id, y, m.rows[y].length(), m.size.x])
			for x in m.rows[y].length():
				if not m.legend.has(m.rows[y][x]):
					out.append("%s: unknown letter '%s' at %d,%d" % [id, m.rows[y][x], x, y])
		for w: Dictionary in m.d.get("warps", []):
			var from := place(w.at)
			var to := place(w.go)
			if not m.inside(from) or m.solid(from):
				out.append("%s: the door at %s is inside a wall" % [id, from])
			if not maps.has(w.to):
				out.append("%s: the door at %s leads to unknown map %s" % [id, from, w.to])
				continue
			var there: MonMap = maps[w.to]
			if not there.inside(to) or there.solid(to) or not there.warp_at(to).is_empty():
				out.append("%s: the door at %s leads into a wall or a door at %s %s" % [id, from, w.to, to])
			var back: bool = there.d.get("warps", []).any(func(b: Dictionary) -> bool:
				return b.to == id and (place(b.at) - to).length_squared() <= 2 and (place(b.go) - from).length_squared() <= 2)
			if not back:
				out.append("%s: no way back from %s to the door at %s" % [id, w.to, from])
	return out
