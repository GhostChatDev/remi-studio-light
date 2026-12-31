class_name WalkBot
extends RefCounted
## Goes to the lever first, then to the way out, and jumps when a wall, a hole or spikes come. No help from outside: it presses what a player presses.

const LOOKS: Array[int] = [30, 10, 20, 45, 60]      # px ahead at which it jumps; after a fall it tries the next one

var room: GameRoom
var _held: int = 0


func think() -> int:
	var hero := room.hero
	var map := room.map
	var goal := map.spawn("L") if map.spawns.has("L") and not room.pulled else map.spawn("G")
	var way := int(signf(goal.x - hero.position.x)) if absf(goal.x - hero.position.x) > 6.0 else 0
	var bits := ActInput.RIGHT if way > 0 else (ActInput.LEFT if way < 0 else 0)
	var feet := Vector2i(hero.position)
	var look := LOOKS[room.falls % LOOKS.size()]
	var ahead := Rect2i(feet.x + (4 if way > 0 else -4 - look), feet.y - 26, look, 24)
	var ground := Rect2i(feet.x + (6 if way > 0 else -6 - 8), feet.y + 2, 8, GameData.TILE * 3)
	var danger := map.solid(ahead) or map.touches(ahead, ActMap.SPIKES) or not map.solid(ground)
	if hero.on_floor and _held <= 0 and danger:
		_held = 26
	elif hero.on_floor and _held < 22:
		_held = 0
	_held -= 1
	return bits | (ActInput.JUMP if _held > 0 else 0)
