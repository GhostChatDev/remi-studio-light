extends SceneTree
## A fixed piece of work, for starters_checks.gd: starting Godot and what the tests of a game do most, calls, arrays, dictionaries and small numbers.
## It must stay as it is: change it and YARD in starters_checks.gd has to be measured anew.

const ROUNDS: int = 1200000


func _init() -> void:
	var body := {"x": 0, "t": 0, "state": 1}
	var seen: Array[int] = [0, 0, 0, 0]
	for i in ROUNDS:
		body.x = _step(body.x, i)
		body.t += 1
		seen[i & 3] += body.x & 7
		if i % 100 == 0:
			body = body.duplicate()
	print("YARD %d" % (seen[0] + seen[1] + seen[2] + seen[3]))
	quit()


func _step(x: int, i: int) -> int:
	var v := Vector2(x, i).normalized()
	return absi(int(v.x * 1000.0) + (i % 17) * 3 - x / 2) % 4096
