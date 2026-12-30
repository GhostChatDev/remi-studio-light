class_name CmbCrowd
extends Node
## Who of a crowd may strike now. Two at a time (three when it shall be hard), never two in the same moment; the others circle, make room, change sides.
##   var crowd := CmbCrowd.new(); world.add_child(crowd); crowd.turns = 2                every CmbFoe in the world is of the crowd by itself
##   crowd.call_wave(["grunt", "grunt", "plated"], world, 240.0, [left_place, right_place])      crowd.beaten.connect(...)
## Chance comes from a seeded generator: the same seed and the same buttons give the same fight.

signal took_turn(foe: CmbFoe)
signal beaten                          # the last one of a wave is down

const GAP: int = 24                    # steps between two who begin
const TURN_MOST: int = 260             # steps; who has not struck by then gives it back
const APART: float = 0.42              # body heights two of them keep
const SEES_TO_SLOTS: int = 20          # steps between two looks at who stands where
const SWAPS: int = 150                 # steps at least between two who change sides

static var current: CmbCrowd = null

var turns: int = 2
var foes: String = CmbFoe.KINDS_FILE   # the file of the kinds
var gap: int = GAP
var stop: bool = false                 # nobody strikes: talk, a lab
var dice := RandomNumberGenerator.new()
var _clock: int = 0
var _last: int = -1000
var _swapped: int = 0
var _first: Array[CmbFoe] = []         # pushed themselves free and want to answer
var _fighting: bool = false


func _init(of_seed: int = 7) -> void:
	dice.seed = of_seed
	process_physics_priority = -5      # before hero and foes


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null


## Puts foes into a world, one after the other at these places (feet).
func call_wave(names: Array, world: Node, hero_tall: float, places: Array, over: Dictionary = {}) -> Array[CmbFoe]:
	var out: Array[CmbFoe] = []
	for i in names.size():
		var foe := CmbFoe.called(names[i], hero_tall, over, foes)
		world.add_child(foe)
		var at: Vector2 = places[i % places.size()]
		var row := i / places.size()
		var inward := -signf(at.x - (ActWorld.hero.position.x if ActWorld.hero != null else 0.0))
		foe.place(_free_place(foe, at + Vector2(-inward * row * hero_tall * 0.55, -hero_tall * float(foe.data.over)), inward * hero_tall * 0.25))
		foe.go("move")                             # it comes by itself, also from outside the picture
		foe.rest_left = 30 + dice.randi_range(0, 40)
		out.append(foe)
	_fighting = not out.is_empty()
	return out


## Not in a wall: so far inward until it fits.
func _free_place(foe: CmbFoe, at: Vector2, inward: float) -> Vector2:
	for i in 60:
		if not ActWorld.solid(Rect2i(int(at.x) - foe.size.x / 2, int(at.y) - foe.size.y, foe.size.x, foe.size.y - 1)):
			break
		at.x += inward
	return at


func alive() -> Array[CmbFoe]:
	return CmbFoe.all.filter(func(f: CmbFoe) -> bool: return f.st != "dead" and not f.is_queued_for_deletion())


## The next free turn is for this one.
func ask_first(foe: CmbFoe) -> void:
	if not foe in _first:
		_first.append(foe)


func _physics_process(_delta: float) -> void:
	if not ActStep.running():
		return
	_clock += 1
	var foes := alive()
	if foes.is_empty():
		if _fighting:
			_fighting = false
			beaten.emit()
		return
	_take_back(foes)
	_give(foes)
	if _clock % SEES_TO_SLOTS == 0:
		_places(foes)


func _take_back(foes: Array[CmbFoe]) -> void:
	for f in foes:
		if f.turn and (f.st in ["stun", "fly", "down", "rise", "dizzy", "free"] or (f.st == "move" and f.rest_left > 0) or f.turn_t > TURN_MOST or stop):
			f.turn = false
			f.waited = 0


func _give(foes: Array[CmbFoe]) -> void:
	if stop or ActWorld.hero == null or ActWorld.hero.get("st") == "dead":
		return
	var busy := foes.filter(func(f: CmbFoe) -> bool: return f.turn).size()
	if busy >= turns or _clock - _last < gap:
		return
	_first = _first.filter(func(f: Variant) -> bool: return is_instance_valid(f) and f.st != "dead")
	var best: CmbFoe = null
	var most := -INF
	for f in foes:
		if f.turn or f.st != "move" or f.rest_left > 0 or not f.on_picture():
			continue
		var far := absf(f.position.x - ActWorld.hero.position.x) / f.hero_px
		var wants := f.waited / 60.0 - far + (100.0 if f in _first else 0.0) + dice.randf() * 0.5
		if wants > most:
			most = wants
			best = f
	if best == null:
		return
	best.turn = true
	best.turn_t = 0
	_first.erase(best)
	_last = _clock
	took_turn.emit(best)


## Those who wait stand one behind the other on each side; if one side is full and the other empty, one goes over.
func _places(foes: Array[CmbFoe]) -> void:
	var hero := ActWorld.hero
	if hero == null:
		return
	var sides: Array = [[], []]
	for f in foes:
		(sides[int(f.position.x > hero.position.x)] as Array).append(f)
	for side: Array in sides:
		side.sort_custom(func(a: CmbFoe, b: CmbFoe) -> bool: return absf(a.position.x - hero.position.x) < absf(b.position.x - hero.position.x))
		for i in side.size():
			side[i].slot = maxf(float(side[i].data.keeps), 1.35 + 0.5 * i)
	var fuller: Array = sides[0] if sides[0].size() > sides[1].size() else sides[1]
	var fewer: Array = sides[1] if fuller == sides[0] else sides[0]
	if fuller.size() >= fewer.size() + 2 and _clock - _swapped > SWAPS and hero.on_floor:
		for f: CmbFoe in fuller:
			if not f.turn and f.hop_over():
				_swapped = _clock
				return


## px a step that this one goes aside because another stands where it stands.
func room_for(foe: CmbFoe) -> float:
	var out := 0.0
	var least := foe.bodies(APART)
	for f in CmbFoe.all:
		if f == foe or f.st in ["dead", "fly"] or f.flies() or absf(f.position.y - foe.position.y) > foe.size.y * 0.5:
			continue
		var way := foe.position.x - f.position.x
		if absf(way) < least:
			var side := signf(way) if way != 0.0 else (1.0 if foe.get_index() > f.get_index() else -1.0)
			out += side * (1.0 - absf(way) / least) * float(foe.data.speed) * 0.8
	return out
