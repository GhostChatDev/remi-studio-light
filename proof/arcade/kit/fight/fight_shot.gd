class_name FightShot
extends RefCounted
## A thing thrown through the air that hits on its own: the shots of a 2D fighter.

const NUMBERS: int = 7

var who: int = 0        # who sent it
var move_id: int = 0    # its damage and stun come from this move
var x: int = 0
var y: int = 0          # middle of the shot, mm
var z: int = 0
var speed: int = 0      # mm per step along the line, minus is left
var life: int = 0       # steps left


func save_into(out: PackedInt64Array) -> void:
	out.append_array([who, move_id, x, y, z, speed, life])


static func read(s: PackedInt64Array, at: int) -> FightShot:
	var shot := FightShot.new()
	shot.who = s[at]
	shot.move_id = s[at + 1]
	shot.x = s[at + 2]
	shot.y = s[at + 3]
	shot.z = s[at + 4]
	shot.speed = s[at + 5]
	shot.life = s[at + 6]
	return shot
