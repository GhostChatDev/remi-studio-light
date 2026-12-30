extends FightBench
## Nobody of the arena is hopeless or unbeatable: equal computers play every pair from both places.

const LEVEL: int = 4
const EACH: int = 10          # matches of every pair
const LEAST: int = 35         # percent of all matches of one character
const MOST: int = 65


func run() -> void:
	var ids := FightData.ids("arena_3d")
	var points: Dictionary = {}
	var pairs: Array[String] = []
	var steps: int = 0
	var rounds: int = 0
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			var won: int = 0          # two points for a win, one for a draw
			for n in EACH:
				var turned: bool = n % 2 == 1
				var sim := FightSim.new(FightRules.arena_3d(), FightData.load_id(ids[j if turned else i]), FightData.load_id(ids[i if turned else j]), n * 31 + i * 7 + j)
				var a := FightCpu.new(LEVEL, n * 11 + 3)
				var b := FightCpu.new(LEVEL, n * 17 + 8)
				while sim.phase != "over":
					sim.step(a.think(sim, 0), b.think(sim, 1))
				steps += sim.step_no
				rounds += sim.round
				won += 1 if sim.winner < 0 else (2 if (sim.winner == 1) == turned else 0)
			points[ids[i]] = points.get(ids[i], 0) + won
			points[ids[j]] = points.get(ids[j], 0) + EACH * 2 - won
			pairs.append("%s %d%% %s" % [ids[i], won * 50 / EACH, ids[j]])
	print("  ", ", ".join(pairs))
	for id: String in points:
		var share: int = points[id] * 50 / (EACH * (ids.size() - 1))
		check(share >= LEAST and share <= MOST, "%s wins %d%% of %d matches" % [id, share, EACH * (ids.size() - 1)])
	check(steps / rounds > 60 * 12 and steps / rounds < 60 * 55, "a round lasts %d seconds" % (steps / rounds / 60))
