class_name FightBench
extends TestKit
## Helpers for the tests of the fighting rules: set up a round without waiting, press things, measure.

const S := FightBody.State


## A fight that has already begun, without a clock, the two `apart` mm from each other.
func bout(kind: String, a: String, b: String, apart: int = 900, rng_seed: int = 1) -> FightSim:
	var rules := FightRules.of_kind(kind)
	rules.intro_steps = 0
	rules.round_steps = 0
	var sim := FightSim.new(rules, FightData.load_id(a), FightData.load_id(b), rng_seed)
	apart_by(sim, apart)
	return sim


func apart_by(sim: FightSim, apart: int, middle: int = 0) -> void:
	@warning_ignore("integer_division")
	sim.fighters[0].x = middle - apart / 2
	sim.fighters[1].x = sim.fighters[0].x + apart
	sim.step(0, 0)


## Bits of the screen for a number-pad direction and buttons of this fighter.
func bits(sim: FightSim, who: int, dir: int, buttons: int = 0) -> int:
	return FightInput.bits_for(dir, buttons, sim.flip == who)


## Fighter 0 does this for so many steps, the other holds `other_dir`.
func hold(sim: FightSim, dir: int, buttons: int, steps: int, other_dir: int = 5) -> void:
	for i in steps:
		sim.step(bits(sim, 0, dir, buttons), bits(sim, 1, other_dir))


## Presses the command of a move as a person would.
func do_move(sim: FightSim, m: FightMove, other_dir: int = 5) -> void:
	for part: Array in m.presses():
		hold(sim, part[0], part[1], part[2], other_dir)


func has_event(sim: FightSim, id: String) -> bool:
	return sim.events.any(func(e: Dictionary) -> bool: return e.id == id)


## Steps on until this event comes; the number of steps, or -1 after `limit`.
func until(sim: FightSim, id: String, limit: int = 200, dir: int = 5, other_dir: int = 5) -> int:
	for i in limit:
		sim.step(bits(sim, 0, dir), bits(sim, 1, other_dir))
		if has_event(sim, id):
			return i + 1
	return -1
