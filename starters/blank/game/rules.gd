class_name GameRules
extends RefCounted
## The game itself, without a picture: the board, who may go where, when it is won or lost. Tests play it thousands of times.
##   var game := GameRules.new(7)            the same number gives the same board
##   game.step(Vector2i.RIGHT)               true: he went there

signal gathered(cell: Vector2i)

const TRIES: int = 400                 # throws of the dice for a board; if they are not enough, SIZE is too small for LIGHTS and STONES: test_rules says so

var hero: Vector2i
var lights: Array[Vector2i] = []
var stones: Array[Vector2i] = []
var steps_left: int = GameData.STEPS
var _dice := RandomNumberGenerator.new()


func _init(number: int) -> void:
	_dice.seed = number
	hero = Vector2i(0, GameData.SIZE.y / 2)
	for i in TRIES:
		if lights.size() < GameData.LIGHTS:
			_put(lights)
	for i in TRIES:
		if stones.size() == GameData.STONES:
			break
		_put(stones)
		if lights.any(func(l: Vector2i) -> bool: return way_to(l).is_empty()):
			stones.pop_back()                              # never a light that nobody can reach


func _put(list: Array[Vector2i]) -> void:
	var cell := Vector2i(_dice.randi_range(1, GameData.SIZE.x - 1), _dice.randi_range(0, GameData.SIZE.y - 1))
	if cell != hero and not cell in lights and not cell in stones:
		list.append(cell)


func open_to(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, GameData.SIZE).has_point(cell) and not cell in stones


func won() -> bool:
	return lights.is_empty()


func over() -> bool:
	return won() or steps_left == 0


func step(way: Vector2i) -> bool:
	if over() or way.length_squared() != 1 or not open_to(hero + way):
		return false
	hero += way
	steps_left -= 1
	if hero in lights:
		lights.erase(hero)
		gathered.emit(hero)
	return true


## The cells from the hero to `goal`, the shortest way, without his own. Empty: there is none.
func way_to(goal: Vector2i) -> Array[Vector2i]:
	var from := {hero: hero}
	var open: Array[Vector2i] = [hero]
	while not open.is_empty():
		var at: Vector2i = open.pop_front()
		if at == goal:
			var way: Array[Vector2i] = []
			while at != hero:
				way.push_front(at)
				at = from[at]
			return way
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
			if open_to(at + d) and not from.has(at + d):
				from[at + d] = at
				open.append(at + d)
	return []
