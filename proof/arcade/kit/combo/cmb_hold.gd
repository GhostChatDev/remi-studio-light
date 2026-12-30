class_name CmbHold
extends Node
## Slow motion and single steps for a lab: it holds a world for whole steps, and nothing in the rules knows.
##   var hold := CmbHold.new(); hold.world = view.world; add_child(hold); hold.every = 4         only every 4th step runs; 0: stands still
##   hold.once()                                                                                  one step, then it stands again

signal ran                             # a step has begun to run

var world: Node = null
var every: int = 1
var steps: int = 0                     # that ran
var _t: int = 0
var _once: int = 0


func _init() -> void:
	process_physics_priority = -1000
	process_mode = Node.PROCESS_MODE_ALWAYS


func once(many: int = 1) -> void:
	_once += many


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(world):
		return
	_t += 1
	var runs := every > 0 and _t % every == 0
	if not runs and _once > 0:
		_once -= 1
		runs = true
	world.process_mode = Node.PROCESS_MODE_INHERIT if runs else Node.PROCESS_MODE_DISABLED
	if runs:
		steps += 1
		ran.emit()
	else:                              # the freeze of a hit counts steps of the engine: it waits, too
		ActStep._from += int(ActStep._from >= 0)
		ActStep._until += int(ActStep._until >= 0)
		ActStep._slow_from += int(ActStep._slow_from >= 0)
