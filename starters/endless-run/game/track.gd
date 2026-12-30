class_name GameTrack
extends RefCounted
## Glues the pieces of GameData into a way that has no end, by a die with a number: the same number is the same way.

const THINGS: Dictionary = {"foes": "f", "boxes": "%", "spikes": "^"}      # the names in GameRoad.MANY and their signs; a hole is a gap in the lowest row
const SCHOOL: int = 4                  # so many pieces come first in every run
const START: int = 14                  # tiles of plain ground before them

var long: int = 0                      # tiles so far
var many: Dictionary = GameRoad.MANY
var _dice := RandomNumberGenerator.new()
var _done: int = 0                     # pieces so far
var _last: int = -1


func _init(number: int) -> void:
	_dice.seed = number


## How fast he runs after so many metres, px a step.
static func pace(metres: int) -> float:
	return GameData.HERO.run_speed * minf(GameRoad.RUN.from + GameRoad.RUN.more * (maxi(metres, 0) / int(GameRoad.RUN.every)), GameRoad.RUN.most)


## Steps of one whole jump, by the numbers of GameData.HERO. At a pace p it carries him so many times p px.
static func jump_steps() -> int:
	var f := GameData.feel()
	var up := -f.speed_for(f.jump_height)
	var high := 0.0
	var steps := 0
	while high <= 0.0 and steps < 600:
		up = minf(up + f.gravity() * (f.fall_ratio if up >= 0.0 else f.apex_part if absf(up) <= f.gravity() * ActFeel.APEX else 1.0), f.fall_max)
		high += up
		steps += 1
	return steps


## The next part of the way, about GameRoad.LONG tiles.
func next() -> Array[String]:
	var rows: Array[String] = []
	rows.assign(whole(["#".repeat(START if _done == 0 else 1)]))
	if _done == 0:
		rows[-3] = "....P" + ".".repeat(START - 5)
	var air := jump_steps()
	while rows[0].length() < GameRoad.LONG:
		var at := long + rows[0].length()
		var rest := ceili(pace(at) * GameRoad.RUN.rest / GameData.TILE)      # the faster he is, the longer the ground between two pieces
		_glue(rows, whole([_lay_coins(rest), "#".repeat(rest)]))
		_glue(rows, narrow(whole(GameRoad.PIECES[_pick(at / GameRoad.HARDER)].rows), maxi(int(air * pace(at) / GameData.TILE * 0.7), 2)))
	if many.coins <= 0.0:
		for y in rows.size():
			rows[y] = rows[y].replace("o", ".")
	long += rows[0].length()
	return rows


func _glue(rows: Array[String], more: Array) -> void:
	for y in GameRoad.HIGH:
		rows[y] += more[y]


## Who wants more coins finds them on the plain ground too.
func _lay_coins(rest: int) -> String:
	var n := clampi(roundi((many.coins - 1.0) * rest), 0, rest)
	return "o".repeat(n) + ".".repeat(rest - n)


## Which piece comes next.
func _pick(level: int) -> int:
	var easy := _last >= SCHOOL and int(GameRoad.PIECES[_last].level) > 0
	var shares: Array[float] = []
	var sum := 0.0
	for i in GameRoad.PIECES.size():
		var share := share_of(i) if i != _last and int(GameRoad.PIECES[i].level) <= (0 if easy else level) else 0.0
		if _done < SCHOOL:
			share = share if i == _done else 0.0
		shares.append(share)
		sum += share
	_done += 1
	var at := _dice.randf() * sum
	_last = 0                              # the arc of coins: there is always one that nobody can fall over
	for i in shares.size():
		at -= shares[i]
		if at < 0.0 and shares[i] > 0.0:
			_last = i
			break
	return _last


## How often this piece comes, by `many`: a piece with foes and a hole asks both.
func share_of(i: int) -> float:
	var rows: Array = GameRoad.PIECES[i].rows
	var share := 1.0
	var plain := true
	for thing: String in THINGS:
		if THINGS[thing] in "".join(rows):
			share *= many[thing]
			plain = false
	if "." in rows[-1]:
		share *= many.holes
		plain = false
	return maxf(many.coins, 0.2) if plain else share


## A piece as high as the way: air above it, and its lowest row twice if it is only drawn once.
static func whole(rows: Array) -> Array:
	var out := rows.duplicate()
	if out.size() < 2 or out[-1] != out[-2]:
		out.append(out[-1])
	while out.size() < GameRoad.HIGH:
		out.push_front(".".repeat(out[0].length()))
	return out


## No hole is wider than `most`, so whoever makes him slow or his jump low has a way that can be run. Under planks a hole stays: there one runs above it.
static func narrow(rows: Array, most: int) -> Array:
	var out := rows.duplicate()
	var x := 0
	while x < out[-1].length():
		var to := x
		while to < out[-1].length() and out[-1][to] != "#":
			to += 1
		if to - x > most and not range(x, to).any(func(i: int) -> bool: return rows.any(func(r: String) -> bool: return r[i] == "-")):
			for y: int in [-2, -1]:
				var more := to - x - most
				out[y] = out[y].left(x) + "#".repeat(more / 2) + ".".repeat(most) + "#".repeat(more - more / 2) + out[y].substr(to)
		x = to + 1
	return out


## What is wrong with the pieces, in plain words. Whether he can run through them is found by running: tests/test_rules.gd.
static func problems() -> Array[String]:
	var out: Array[String] = []
	for i in GameRoad.PIECES.size():
		var rows := whole(GameRoad.PIECES[i].rows)
		if rows.size() != GameRoad.HIGH or rows.any(func(r: String) -> bool: return r.length() != rows[0].length()):
			out.append("piece %d is not whole" % i)
		elif rows[-2][0] + rows[-2][-1] + rows[-1][0] + rows[-1][-1] != "####":
			out.append("piece %d does not begin and end on the ground" % i)
	for thing: String in GameRoad.MANY:
		if not thing in THINGS and not thing in ["holes", "coins"]:
			out.append("MANY: nobody knows '%s'" % thing)
	return out
