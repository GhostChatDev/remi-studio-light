class_name FightCpuBench
extends FightBench
## What the tests of the computer fighter share: whole matches, level against level, and the proof that it has a slow eye.

const PAIRS: int = 12
const NEIGHBOURS: int = 8
const TRIES: int = 100


func judge(kind: String) -> void:
	_eyes_are_slow(kind)
	var weak: Dictionary = _matches(kind, 3, 1, PAIRS)
	check(weak.wins >= PAIRS - 2, "%s: level 3 beats level 1 in %d of %d matches" % [kind, weak.wins, PAIRS])
	var strong: Dictionary = _matches(kind, 5, 3, PAIRS)
	check(strong.wins >= PAIRS - 2, "%s: level 5 beats level 3 in %d of %d matches" % [kind, strong.wins, PAIRS])
	var sum: int = 0
	for level: int in [2, 3, 4, 5]:
		sum += _matches(kind, level, level - 1, NEIGHBOURS).wins
	check(sum * 100 >= NEIGHBOURS * 4 * 62, "%s: one level more wins %d of %d matches" % [kind, sum, NEIGHBOURS * 4])
	check(weak.ended and strong.ended, "%s: every match comes to an end" % kind)
	check(strong.combos > weak.combos and strong.combos >= PAIRS, "%s: combos of two hits and more: %d when 5 meets 3, %d when 3 meets 1" % [kind, strong.combos, weak.combos])
	check(strong.odd == 0 and weak.odd == 0, "%s: it never presses left with right or up with down, and nothing outside the round" % kind)
	var all: int = 0
	for id in FightData.ids(kind):
		all += FightData.load_id(id).moves.size()
	check(strong.used.size() * 100 >= all * 85, "%s: %d of %d moves are used in these matches" % [kind, strong.used.size(), all])
	_the_same_again(kind)


## `better` of the two levels plays from both places, with all pairs of characters.
func _matches(kind: String, better: int, other: int, count: int) -> Dictionary:
	var ids := FightData.ids(kind)
	var out: Dictionary = {"wins": 0, "ended": true, "combos": 0, "odd": 0, "used": {}}
	for i in count:
		var side: int = i & 1
		var sim := FightSim.new(FightRules.of_kind(kind), FightData.load_id(ids[(i >> 1) % ids.size()]), FightData.load_id(ids[((i >> 1) + 1 + i / 8) % ids.size()]), i)
		var cpu: Array[FightCpu] = [FightCpu.new(better if side == 0 else other, i * 7 + 1), FightCpu.new(better if side == 1 else other, i * 13 + 5)]
		while sim.phase != "over" and sim.step_no < 60 * 60 * 9:
			var rest: bool = sim.phase != "fight"
			var a: int = cpu[0].think(sim, 0)
			var b: int = cpu[1].think(sim, 1)
			for bits_now: int in [a, b]:
				if bits_now & 12 == 12 or bits_now & 3 == 3 or rest and bits_now != 0:
					out.odd += 1
			sim.step(a, b)
			for e in sim.events:
				if e.id == "combo" and e.hits > 1:
					out.combos += 1
			for f in sim.fighters:
				if f.state == S.ATTACK and f.t == 1:
					out.used[f.data.id + f.move_name()] = true
		out.ended = out.ended and sim.phase == "over"
		out.wins += 1 if sim.winner == side else 0
	return out


## Two fights are the same until the other fighter does something new in one of them. The computer must go on alike in both
## for as long as its eyes need, and must do something else after that.
func _eyes_are_slow(kind: String) -> void:
	for level: int in [1, 3, 5]:
		var soonest: int = 999
		var noticed: int = 0
		for i in TRIES:
			var sims: Array[FightSim] = []
			var cpus: Array[FightCpu] = []
			for n in 2:
				var ids := FightData.ids(kind)
				sims.append(bout(kind, ids[i % ids.size()], ids[(i + 1) % ids.size()], 1000 + i * 8))
				cpus.append(FightCpu.new(level, i + 1))
				for j in 20 + i:
					sims[n].step(0, cpus[n].think(sims[n], 1))
			for j in 90:
				var own: FightBody = sims[0].fighters[1]
				var its: FightBody = sims[1].fighters[1]
				if own.state != its.state or own.contact != its.contact or own.pause != its.pause:
					break   # it was hit, or its own hit landed: that it feels at once
				var one: int = cpus[0].think(sims[0], 1)
				var two: int = cpus[1].think(sims[1], 1)
				if one != two:
					soonest = mini(soonest, j)
					noticed += 1
					break
				sims[0].step(0, one)
				sims[1].step(bits(sims[1], 0, 6 if j > 40 else 5, FightInput.RK if j < 2 or j == 30 else 0), two)
		check(soonest > FightCpu.REACTION[level] and noticed >= 10, "%s: level %d answers something new after %d steps at the soonest (its eyes need %d), %d times in %d" % [kind, level, soonest, FightCpu.REACTION[level], noticed, TRIES])


func _the_same_again(kind: String) -> void:
	var sums: Array[int] = []
	for n in 2:
		var ids := FightData.ids(kind)
		var sim := FightSim.new(FightRules.of_kind(kind), FightData.load_id(ids[0]), FightData.load_id(ids[1]), 4)
		var a := FightCpu.new(4, 9)
		var b := FightCpu.new(3, 10)
		for i in 2500:
			sim.step(a.think(sim, 0), b.think(sim, 1))
		sums.append(sim.checksum())
	check(sums[0] == sums[1], "%s: the same seeds give the same match" % kind)
