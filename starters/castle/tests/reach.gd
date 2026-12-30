class_name CastleReach
extends RefCounted
## Where can he get to with these skills? The jumps are not guessed: the real hero of the game jumps once in an empty world, every step is written down, and
## the search flies these curves through the walls of ROOM. So after a change of the jump or of the castle the answer is new by itself.
##   var reach := CastleReach.new(room.map)
##   reach.from(reach.cell_of("P"), ["j"]).has(reach.cell_of("k"))
## A place is a cell in which his feet stand, or a piece of a ladder. A weak wall (%) counts as open and as ground, for he can break it when he likes. Foes are
## left out: they fight, they block nothing. Moving platforms (=) it does not know.

const STEPS: int = 130
## What the hands do -> which skills it needs (words of ActFeel.off; those that no letter gives he has from the beginning), from which step to which the stick is held, and in which steps the buttons go down (each jump is held).
const MOVES: Dictionary = {
	"jump": [[], 0, 999, [0], -1], "jump_late": [[], 14, 999, [0], -1], "jump_short": [[], 0, 16, [0], -1], "jump_dash": [["dash", "air_dash"], 0, 999, [0], 19], "dash_jump": [["dash"], 0, 999, [6], 0], "fall": [[], 0, 999, [], -1], "fall_dash": [["dash", "air_dash"], 0, 999, [], 5],
	"twice": [["air_jump"], 0, 999, [0, 21], -1], "twice_late": [["air_jump"], 20, 999, [0, 21], -1], "twice_short": [["air_jump"], 0, 16, [0, 21], -1], "twice_dash": [["air_jump", "dash", "air_dash"], 0, 999, [0, 21], 42],
}

var map: ActMap
var arcs: Dictionary = {}              # move/side -> PackedVector2Array, where he is after each step
var ways: Dictionary = {}              # cell -> [[cell, letters of the skills it needs], ...]
var _walls: Dictionary = {}            # cells that the body touches -> is a wall among them? Asked in every step of every curve
var _breaks: bool = false              # has he a blow that breaks weak walls?
var _wide: int
var _high: int


func _init(of: ActMap) -> void:
	map = of
	_breaks = GameData.feel().attacks.values().any(func(a: ActAttack) -> bool: return a.breaks)
	_learn()
	var open: Array[Vector2i] = []
	for y in range(1, map.rows):
		for x in map.cols:
			if stands(Vector2i(x, y)) or (map.kind(x, y) == ActMap.LADDER and not _in_wall(_beside(Vector2i(x, y)))):
				open.append(Vector2i(x, y))
	for cell in open:
		ways[cell] = []
	for cell in open:
		_leave(cell)


func _learn() -> void:
	var maps := ActWorld.maps
	var solids := ActWorld.solids
	ActWorld.maps = []
	ActWorld.solids = []
	for move: String in MOVES.keys() + ["kick", "off"]:
		for side: int in [-1, 0, 1]:
			var hero := GameClimber.new()
			for letter: String in GameHalls.SKILLS:
				hero.learn(letter)
			_wide = hero.size.x
			_high = hero.size.y
			hero.place(Vector2.ZERO)
			hero.on_floor = not move in ["fall", "fall_dash", "kick", "off"]
			hero.st = "stand" if hero.on_floor else "air"
			if not hero.on_floor:
				hero.coyote = 0
				hero.vel.x = side * hero.feel.run_speed
			if move == "off":                      # from a ladder: half a jump
				hero.jump(hero.feel.jump_height * 0.5, "floor")
				hero.vel.x = side * hero.feel.run_speed
			if move == "kick":
				hero.jump(hero.feel.kick_height, "wall")
				hero.vel.x = side * hero.feel.kick_speed
			var held := [0]
			hero.control = func() -> int: return held[0]
			var arc := PackedVector2Array([Vector2.ZERO])
			for step in STEPS:
				held[0] = _hands(MOVES.get(move, [[], 0, 999, [], -1]), side, step) | (ActInput.JUMP if move in ["kick", "off"] else 0)
				for b: int in hero.buf:
					hero.buf[b] = maxi(hero.buf[b] - 1, 0)
				hero._listen()
				hero._step()
				arc.append(hero.position)
				if step == 0 and MOVES.has(move) and hero.on_floor:      # nothing carries him in the empty world: only a dash runs on
					hero.on_floor = MOVES[move][4] == 0
			arcs["%s/%d" % [move, side]] = arc
			hero.free()
	ActWorld.maps = maps
	ActWorld.solids = solids


func _hands(how: Array, side: int, step: int) -> int:
	var out := 0
	if step >= how[1] and step < how[2]:
		out = ActInput.RIGHT if side > 0 else ActInput.LEFT if side < 0 else 0
	for i in how[3].size():
		var end: int = how[3][i + 1] - 1 if i + 1 < how[3].size() else 999
		if step >= how[3][i] and step < end:
			out |= ActInput.JUMP
	return out | (ActInput.DASH if step == how[4] else 0)


## The letters that give these skills.
static func letters(skills: Array) -> String:
	return "".join(GameHalls.SKILLS.keys().filter(func(l: String) -> bool: return GameHalls.SKILLS[l].skill in skills))


func cell_of(letter: String, n: int = 0) -> Vector2i:
	var at: Vector2 = map.spawns[letter][n]
	var cell := Vector2i(int(at.x) / map.tile, int(at.y) / map.tile - 1)
	while cell.y < map.rows and not ways.has(cell):
		cell.y += 1
	return cell


func _hard(x: int, y: int) -> bool:
	return map.kind(x, y) == ActMap.SOLID or (map.kind(x, y) == ActMap.WEAK and not _breaks)


## What holds his feet: also the top of a ladder.
func _ground(x: int, y: int) -> bool:
	return map.kind(x, y) in [ActMap.SOLID, ActMap.ONE_WAY, ActMap.WEAK] or (map.kind(x, y) == ActMap.LADDER and map.kind(x, y - 1) != ActMap.LADDER)


func _in_wall(at: Vector2) -> bool:
	var t := float(map.tile)
	var cells := Vector4i(floori((at.x - _wide / 2) / t), floori((at.y - _high) / t), floori((at.x + _wide / 2 - 1) / t), floori((at.y - 1) / t))
	if not _walls.has(cells):
		_walls[cells] = range(cells.y, cells.w + 1).any(func(y: int) -> bool: return range(cells.x, cells.z + 1).any(func(x: int) -> bool: return _hard(x, y)))
	return _walls[cells]


func _middle(cell: Vector2i) -> Vector2:
	return Vector2((cell.x + 0.5) * map.tile, (cell.y + 1) * map.tile)


## Between two walls he stands a little to the side: his body is wider than a cell.
func stands(cell: Vector2i) -> bool:
	if not _ground(cell.x, cell.y + 1) or not map.kind(cell.x, cell.y) in ([ActMap.AIR, ActMap.WEAK] if _breaks else [ActMap.AIR]):
		return false
	return not _in_wall(_beside(cell))


func _beside(cell: Vector2i) -> Vector2:
	var at := _middle(cell)
	for off: int in [0, 4, -4]:
		if not _in_wall(at + Vector2(off, 0)):
			return at + Vector2(off, 0)
	return at


func _leave(cell: Vector2i) -> void:
	for down: int in [-1, 1]:                  # along a ladder, off its top and onto it
		var next := cell + Vector2i(0, down)
		if ways.has(next) and ActMap.LADDER in [map.kind(cell.x, cell.y), map.kind(next.x, next.y)]:
			_way(cell, next, letters(["ladder"]))
	if map.kind(cell.x, cell.y) == ActMap.LADDER:
		for side: int in [-1, 0, 1]:
			for move: String in ["fall", "off"]:
				_fly(cell, _beside(cell), "%s/%d" % [move, side], letters(["ladder"]))
		return
	for side: int in [-1, 1]:
		if ways.has(cell + Vector2i(side, 0)):
			_way(cell, cell + Vector2i(side, 0), "")
	if map.kind(cell.x, cell.y + 1) in ([ActMap.ONE_WAY, ActMap.WEAK] if _breaks else [ActMap.ONE_WAY]):
		_fly(cell, _beside(cell) + Vector2(0, 1), "fall/0", "")
	for move: String in MOVES:
		for side: int in [-1, 0, 1]:
			if side == 0 and not move in ["jump", "twice"]:
				continue
			if move.begins_with("fall"):
				var over := _middle(cell) + Vector2(side * (map.tile + _wide / 2 - 11), 0)      # past the edge
				if not _in_wall(over) and not _hard(cell.x + side, cell.y + 1):
					_fly(cell, over, "%s/%d" % [move, side], letters(MOVES[move][0]))
				continue
			_fly(cell, _beside(cell), "%s/%d" % [move, side], letters(MOVES[move][0]))


func _way(from_: Vector2i, to: Vector2i, need: String) -> void:
	if from_ != to and not ways[from_].any(func(w: Array) -> bool: return w[0] == to and Array(w[1].split("")).all(func(l: String) -> bool: return l == "" or l in need)):
		ways[from_].append([to, need])


## Along one curve until he stands. At a wall he can hold on, if he has learned it: then he climbs it, and may kick away at any height.
func _fly(cell: Vector2i, start: Vector2, name_: String, need: String, climbs: bool = true) -> void:
	var arc: PackedVector2Array = arcs[name_]
	var at := start
	var side := int(name_.get_slice("/", 1))
	var i := 1
	var held := {}
	while i < 400:
		var go := arc[i] - arc[i - 1] if i < arc.size() else arc[-1] - arc[-2]
		i += 1
		if go.x != 0.0:
			if not _in_wall(at + Vector2(go.x, 0)):
				at.x += go.x
			elif climbs and not held.has(int(at.y) / map.tile):
				held[int(at.y) / map.tile] = true
				_climb(cell, at, signi(roundi(signf(go.x))), need + letters(["wall"]))
		var on := Vector2i(floori(at.x / map.tile), floori((at.y - 1) / map.tile))
		if map.kind(on.x, on.y) == ActMap.LADDER and ways.has(on):
			_way(cell, on, need + letters(["ladder"]))      # he may hold on to it
		if go.y < 0.0:
			if _in_wall(at + Vector2(0, go.y)):
				name_ = "fall/%d" % side                 # the head: down again
				arc = arcs[name_]
				i = 1
				continue
			at.y += go.y
		elif go.y > 0.0:
			var line := ceilf(at.y / map.tile) * map.tile
			if at.y + go.y >= line:
				var feet := int(line) / map.tile
				for x in range(floori((at.x - _wide / 2) / map.tile), floori((at.x + _wide / 2 - 1) / map.tile) + 1):
					if _ground(x, feet):
						var here := floori(at.x / map.tile)
						for near: int in [here, x]:
							if ways.has(Vector2i(near, feet - 1)):
								_way(cell, Vector2i(near, feet - 1), need)
								break
						if not _breaks or map.kind(x, feet) != ActMap.WEAK:      # a weak floor holds him, and lets him through once it is broken
							return
			at.y += go.y
		if at.y > map.rows * map.tile or (map.kind(int(at.x) / map.tile, int(at.y - 3) / map.tile) == ActMap.SPIKES and fposmod(at.y, map.tile) > map.tile * 0.5):
			return


func _climb(cell: Vector2i, at: Vector2, side: int, need: String) -> void:
	var x := floori((at.x + side * (_wide / 2 + 4)) / map.tile)
	while not _in_wall(at - Vector2(0, map.tile)):
		at.y -= map.tile
		var rows := range(floori((at.y - _high) / map.tile), floori((at.y - 1) / map.tile) + 1)
		if not rows.any(func(y: int) -> bool: return _hard(x, y)):
			for y: int in [rows[-1], rows[-1] + 1]:
				if ways.has(Vector2i(x, y)):
					_way(cell, Vector2i(x, y), need)
			return
		_fly(cell, at, "kick/%d" % -side, need, false)


## Every cell he can get to from here with the skills of these letters.
func from(start: Vector2i, skills: Array) -> Dictionary:
	var out := {start: true}
	var open: Array[Vector2i] = [start]
	while not open.is_empty():
		for way: Array in ways.get(open.pop_back(), []):
			if not out.has(way[0]) and Array(way[1].split("")).all(func(l: String) -> bool: return l == "" or l in skills):
				out[way[0]] = true
				open.append(way[0])
	return out


## Every cell from which he gets to this one.
func toward(goal: Vector2i, skills: Array) -> Dictionary:
	var back := {}
	for cell: Vector2i in ways:
		for way: Array in ways[cell]:
			if Array(way[1].split("")).all(func(l: String) -> bool: return l == "" or l in skills):
				back.get_or_add(way[0], []).append(cell)
	var out := {goal: true}
	var open: Array[Vector2i] = [goal]
	while not open.is_empty():
		for cell: Vector2i in back.get(open.pop_back(), []):
			if not out.has(cell):
				out[cell] = true
				open.append(cell)
	return out
