class_name NetBench
extends TestKit
## Helpers for the tests of online play: two ends in one program, random hands, one simple play loop.

const STEP_MS: float = 1000.0 / 60.0


## Someone who hits the buttons without sense, but often in ways that make moves.
static func mash(rng: RandomNumberGenerator, last: int) -> int:
	if rng.randi() % 100 < 70:
		return last
	var stick: int = [0, 1, 2, 4, 8, 4, 8, 6, 10][rng.randi() % 9]
	return stick | ([16, 32, 64, 128, 48, 80, 96, 160, 256, 512][rng.randi() % 10] if rng.randi() % 3 == 0 else 0)


static func fight(kind: String, rng_seed: int = 1) -> FightSim:
	var ids := FightData.ids(kind)
	return FightSim.new(FightRules.of_kind(kind), FightData.load_id(ids[0]), FightData.load_id(ids[1]), rng_seed)


static func ends(kind: String, lines: Array[NetLoop], delay: int = 2, back: int = 8) -> Array[NetRollback]:
	return [NetRollback.new(fight(kind), lines[0], 0, delay, back), NetRollback.new(fight(kind), lines[1], 1, delay, back)]


## The same buttons without any line: what both ends must come to.
static func alone(kind: String, a: PackedInt32Array, b: PackedInt32Array, steps: int) -> FightSim:
	var sim := fight(kind)
	for i in steps:
		sim.step(a[i], b[i])
	return sim


## Both ends tick with random hands until both have `steps` final steps. `late` ticks pass before end 1 starts,
## and its clock leaves out one tick in every `slow` (0 = both clocks go alike). Returns the ticks it took.
static func run_ends(nets: Array[NetRollback], steps: int, rng_seed: int, late: int = 0, slow: int = 0) -> int:
	var hands: Array[RandomNumberGenerator] = [RandomNumberGenerator.new(), RandomNumberGenerator.new()]
	hands[0].seed = rng_seed
	hands[1].seed = rng_seed + 1000
	var last: PackedInt32Array = [0, 0]
	for t in steps * 4 + 1000:
		(nets[0].line as NetLoop).wire.tick(STEP_MS)
		for i in 2:
			if i == 1 and (t < late or slow > 0 and t % slow == 0):
				continue
			last[i] = mash(hands[i], last[i])
			nets[i].tick(last[i])
		if nets[0].sure >= steps and nets[1].sure >= steps:
			return t
		if nets[0].state != NetRollback.State.PLAY or nets[1].state != NetRollback.State.PLAY:
			return t
	return -1
