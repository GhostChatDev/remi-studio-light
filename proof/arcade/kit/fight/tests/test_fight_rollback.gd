extends FightBench
## The same buttons always give the same fight, and a fight can be put back to any earlier step and played again.

const SEEDS: int = 12
const STEPS: int = 3600
const MIRRORS: int = 40


func run() -> void:
	_saves_everything()
	for kind: String in ["arena_3d", "classic_2d"]:
		_same_twice(kind)
		_go_back(kind)
		_mirror(kind)
	_speed()


## A new variable that is not in the list would break online play in silence.
func _saves_everything() -> void:
	var sim := bout("arena_3d", "tove", "idris")
	var names: Array[String] = []
	for p: Dictionary in sim.fighters[0].get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not p.name in ["who", "data", "runs", "looks_right", "cheers"]:
			names.append(p.name)
	check(names.size() == FightBody.SAVED.size() and names.all(func(n: String) -> bool: return FightBody.SAVED.has(n)), "all %d variables of a fighter are saved" % names.size())
	var clean := sim.save()
	var missed: Array[String] = []
	for who: int in 2:
		for field in FightBody.SAVED:
			var old: int = sim.fighters[who].get(field)
			sim.fighters[who].set(field, old + 3)
			var changed := sim.save()
			var copy := bout("arena_3d", "tove", "idris")
			copy.load_state(changed)
			if changed == clean or copy.fighters[who].get(field) != old + 3 or copy.save() != changed:
				missed.append(field)
			sim.fighters[who].set(field, old)
	check(missed.is_empty(), "each of them comes back from its own place %s" % str(missed))
	var known: Array[String] = ["rules", "fighters", "shots", "events", "gap", "rel_x", "rel_z", "phase", "wins", "step_no", "phase_id", "phase_t", "round", "timer", "winner",
		"round_winner", "flash", "rng", "right_x", "right_z", "flip"]
	var strange: Array[String] = []
	for p: Dictionary in sim.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not known.has(p.name):
			strange.append(p.name)
	check(strange.is_empty(), "the fight has no variable that saving does not know %s" % str(strange))


## Someone who hits the buttons without sense, but often in ways that make moves.
func _mash(rng: RandomNumberGenerator, last: int) -> int:
	if rng.randi() % 100 < 55:
		return last
	var stick: int = [0, 1, 2, 4, 8, 4, 8, 6, 10][rng.randi() % 9]
	return stick | ([16, 32, 64, 128, 48, 80, 96, 160, 256, 512][rng.randi() % 10] if rng.randi() % 3 == 0 else 0)


func _pair(kind: String, rng_seed: int) -> FightSim:
	var ids := FightData.ids(kind)
	return FightSim.new(FightRules.of_kind(kind), FightData.load_id(ids[rng_seed % 2]), FightData.load_id(ids[(rng_seed >> 1) & 1]), rng_seed)


func _script(rng_seed: int, steps: int) -> PackedInt32Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var out: PackedInt32Array = []
	var a: int = 0
	var b: int = 0
	for i in steps:
		a = _mash(rng, a)
		b = _mash(rng, b)
		out.append(a)
		out.append(b)
	return out


func _same_twice(kind: String) -> void:
	var same: bool = true
	var different: Dictionary = {}
	var ids: Dictionary = {}
	for rng_seed in SEEDS:
		var buttons := _script(rng_seed, STEPS)
		var one := _pair(kind, rng_seed)
		var two := _pair(kind, rng_seed)
		for i in STEPS:
			one.step(buttons[i * 2], buttons[i * 2 + 1])
			two.step(buttons[i * 2], buttons[i * 2 + 1])
			for e: Dictionary in one.events:
				ids[e.id] = true
			if i % 200 == 199 and one.checksum() != two.checksum():
				same = false
		different[one.checksum()] = true
	check(same and different.size() == SEEDS, "%s: %d fights of %d steps come out the same twice, and each seed its own way" % [kind, SEEDS, STEPS])
	var wanted: Array = ["hit", "block", "counter", "throw", "whiff", "land", "launch", "ko", "round", "combo", "glow", "mark", "super"]
	wanted.append("wall" if kind == "arena_3d" else "shot")
	check(wanted.all(func(id: String) -> bool: return ids.has(id)), "%s: they were real fights: %s" % [kind, ", ".join(ids.keys())])


func _go_back(kind: String) -> void:
	var good: int = 0
	var tried: int = 0
	for rng_seed in range(100, 100 + SEEDS):
		var buttons := _script(rng_seed, STEPS)
		var sim := _pair(kind, rng_seed)
		var rng := RandomNumberGenerator.new()
		rng.seed = rng_seed
		var kept: PackedInt64Array = []
		var kept_at: int = -1
		var sums: PackedInt64Array = []
		var i: int = 0
		while i < STEPS:
			sim.step(buttons[i * 2], buttons[i * 2 + 1])
			if i == sums.size():
				sums.append(sim.checksum())
			elif sums[i] != sim.checksum():
				break
			i += 1
			if kept_at < 0 and rng.randi() % 60 == 0:
				kept = sim.save()
				kept_at = i
			elif kept_at >= 0 and i - kept_at >= 8 + rng.randi() % 40:
				sim.load_state(kept)
				i = kept_at
				kept_at = -2   # play the same piece again, then keep a new one
				tried += 1
			elif kept_at == -2 and i == sums.size():
				kept_at = -1
		good += 1 if i == STEPS else 0
	check(good == SEEDS and tried > SEEDS * 20, "%s: %d times back to an earlier step, %d of %d fights the same to the last number" % [kind, tried, good, SEEDS])


## Nobody is better off for being fighter 0: with places and buttons swapped the fight is its own mirror picture.
func _mirror(kind: String) -> void:
	var good: int = 0
	for rng_seed in MIRRORS:
		var ids := FightData.ids(kind)
		var one := FightSim.new(FightRules.of_kind(kind), FightData.load_id(ids[0]), FightData.load_id(ids[1]), 1)
		var two := FightSim.new(FightRules.of_kind(kind), FightData.load_id(ids[1]), FightData.load_id(ids[0]), 1)
		for f in one.fighters + two.fighters:
			for m in f.data.moves:
				m.track_right = m.track_left   # a mirror also swaps left and right, so make them alike
		var buttons := _script(rng_seed + 50, 1500)
		var same: bool = true
		for i in 1500:
			one.step(buttons[i * 2], buttons[i * 2 + 1])
			two.step(_swap(buttons[i * 2 + 1]), _swap(buttons[i * 2]))
			same = same and one.fighters[0].hp == two.fighters[1].hp and one.fighters[1].hp == two.fighters[0].hp and one.fighters[0].state == two.fighters[1].state and one.fighters[0].x == -two.fighters[1].x and one.fighters[1].z == two.fighters[0].z and one.fighters[0].marks == two.fighters[1].marks
		good += 1 if same else 0
	check(good == MIRRORS, "%s: %d of %d fights are the same with the two places swapped" % [kind, good, MIRRORS])


func _swap(bits_in: int) -> int:
	return bits_in & ~12 | ((bits_in & 4) << 1) | ((bits_in & 8) >> 1)


func _speed() -> void:
	for kind: String in ["arena_3d", "classic_2d"]:
		var buttons := _script(7, 6000)
		var sim := _pair(kind, 1)
		var began := Time.get_ticks_usec()
		for i in 6000:
			sim.step(buttons[i * 2], buttons[i * 2 + 1])
		var steps := 6000 * 1000000 / (Time.get_ticks_usec() - began)
		began = Time.get_ticks_usec()
		for i in 2000:
			sim.load_state(sim.save())
		var saves := 2000 * 1000000 / (Time.get_ticks_usec() - began)
		print("SPEED: %s %d steps a second, %d saves with loads a second" % [kind, steps, saves])
		check(steps * slower() > 60 * 8 * 4, "%s: %d steps a second, four times what going back 8 steps each step needs" % [kind, steps])
