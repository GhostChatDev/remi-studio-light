extends SceneTree
## What one step of a duel costs, in turns of a fixed piece of work done in the same process at the same moment: the same number on a fast and on a slow machine.
## Run inside a new duel by starters_checks.gd: two minds of the third level fight, always the same rounds. The best of some turns counts: others only make it slower.

const STEPS: int = 1500
const TURNS: int = 12
const WORK: int = 40000


func _init() -> void:
	var bout: GDScript = load("res://game/bout.gd")
	var mind: GDScript = load("res://game/mind.gd")
	var best := [INF, INF]
	for turn in TURNS:
		var sim: Object = bout.sim(7, 3)
		var minds: Array = [mind.new(3, 11), mind.new(3, 12)]
		var from := Time.get_ticks_usec()
		for i in STEPS:
			sim.step(minds[0].think(sim, 0), minds[1].think(sim, 1))
		best[0] = minf(best[0], (Time.get_ticks_usec() - from) / float(STEPS))
		from = Time.get_ticks_usec()
		var x := 0
		for i in WORK:
			x = _turn(x, i)
		best[1] = minf(best[1], (Time.get_ticks_usec() - from) / float(WORK))
	print("COST %.1f  a step takes %.1f us, a turn of the fixed work %.3f" % [best[0] / best[1], best[0], best[1]])
	quit()


func _turn(x: int, i: int) -> int:
	var v := Vector2(x, i).normalized()
	return absi(int(v.x * 1000.0) + (i % 17) * 3 - x / 2) % 4096
