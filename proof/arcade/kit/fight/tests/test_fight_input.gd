extends TestKit
## Motions drawn as people draw them: too long, with extra directions, with the button a little late. And whole-number helpers.


func run() -> void:
	_directions()
	_reads("236", [[2, 3], [3, 2], [6, 1]], "a clean quarter circle")
	_reads("236", [[1, 9], [2, 4], [3, 4], [6, 4]], "a slow one out of a guard")
	_reads("236", [[2, 3], [3, 2], [6, 2], [5, 4]], "button four steps after letting go")
	_reads("236", [[2, 2], [5, 1], [2, 2], [3, 2], [6, 1]], "a stutter at the start")
	_reads("236", [[2, 3], [3, 3], [9, 1]], "overshot to up-forward")
	_misses("236", [[2, 3], [3, 20], [6, 1]], "far too slow")
	_misses("236", [[2, 3], [6, 2]], "a direction left out")
	_misses("236", [[2, 3], [3, 2], [6, 2], [5, 9]], "button nine steps late")
	_misses("236", [[2, 3], [3, 2], [6, 2], [4, 1]], "already pulled back")
	_reads("214", [[2, 3], [1, 2], [4, 1]], "quarter circle back")
	_reads("623", [[6, 3], [2, 2], [3, 1]], "a clean dragon")
	_reads("623", [[6, 3], [5, 1], [2, 2], [3, 1]], "with a gap in it")
	_reads("623", [[6, 3], [3, 2], [2, 2], [3, 3]], "rolled over the corner")
	_misses("623", [[6, 10], [2, 2], [3, 2], [6, 2]], "walking, then a quarter circle, is no dragon")
	_reads("236", [[6, 10], [2, 2], [3, 2], [6, 2]], "but it is a quarter circle")
	_reads("41236", [[4, 4], [1, 2], [2, 2], [3, 2], [6, 1]], "half circle")
	_reads("41236", [[4, 4], [1, 2], [2, 3], [6, 1]], "half circle without the last corner")
	_reads("63214", [[6, 4], [3, 2], [2, 2], [1, 2], [4, 1]], "half circle back")
	_misses("63214", [[2, 2], [1, 2], [4, 1]], "a quarter is no half")
	_reads("236236", [[2, 3], [3, 2], [6, 3], [2, 3], [3, 2], [6, 1]], "two quarter circles")
	_reads("236236", [[2, 3], [3, 4], [2, 3], [3, 2], [6, 1]], "two quarter circles, the first cut short")
	_misses("236236", [[2, 3], [3, 2], [6, 1]], "one is not two")
	_reads("[4]6", [[4, 45], [6, 1]], "charge back, forward")
	_reads("[4]6", [[1, 20], [4, 25], [5, 2], [6, 2]], "charge kept through down-back and a gap")
	_misses("[4]6", [[4, 30], [6, 1]], "charge too short")
	_misses("[4]6", [[4, 45], [5, 14], [6, 1]], "charge lost by waiting")
	_reads("[2]8", [[1, 45], [8, 1]], "charge down, up")
	_reads("66", [[6, 3], [5, 3], [6, 1]], "double tap")
	_misses("66", [[6, 30], [5, 3], [6, 1]], "walking and stepping again is no double tap")
	_misses("66", [[6, 3], [2, 3], [6, 1]], "a crouch in between")
	check(FightInput.parse("236+LP+RP") == {"motion": 1, "dir": 5, "buttons": 48} and FightInput.parse("6+XX").is_empty(), "commands are read, nonsense is refused")
	var roots: bool = true
	for n: int in [0, 1, 2, 3, 4, 8, 9, 15, 16, 999999, 1000000, 81000000, 80999999]:
		var r := FightMath.root(n)
		roots = roots and r * r <= n and (r + 1) * (r + 1) > n
	check(roots, "whole-number square roots are exact")


func _directions() -> void:
	var same: bool = true
	for dir in range(1, 10):
		for right: bool in [true, false]:
			same = same and FightInput.direction(FightInput.bits_for(dir, FightInput.LP, right), right) == dir
	check(same, "directions go to bits and back on both sides")
	check(FightInput.direction(FightInput.LEFT | FightInput.RIGHT | FightInput.UP, true) == 8, "left and right together are nothing")


func _found(name: String, drawn: Array) -> bool:
	var runs: PackedInt64Array = []
	runs.resize(FightInput.RUNS)
	runs.fill(5)
	var head: int = 0
	var now: int = 100
	for part: Array in drawn:
		head = (head + 1) & 15
		runs[head] = now * 16 + int(part[0])
		now += int(part[1])
	return FightInput.motions(runs, head, now - 1) & int(FightInput.MOTIONS[name]) != 0


func _reads(name: String, drawn: Array, what: String) -> void:
	check(_found(name, drawn), "%s: %s" % [name, what])


func _misses(name: String, drawn: Array, what: String) -> void:
	check(not _found(name, drawn), "not %s: %s" % [name, what])
