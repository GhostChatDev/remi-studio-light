extends CmbBench
## A crowd: turns for the attack, slots, both sides, and that the same buttons with the same seed give the same fight to the last step.


func run() -> void:
	await _turns()
	await _places()
	await _patient()
	await _again()
	s.clear()


func _wave(names: Array) -> void:
	var x := s.hero.position.x
	s.crowd.call_wave(names, s.world, s.tall, [Vector2(x - 3.0 * s.tall, at(0).y), Vector2(x + 3.0 * s.tall, at(0).y)])


func _turns() -> void:
	for turns: int in [1, 2, 3]:
		await yard()
		s.hero.god = true
		s.crowd.turns = turns
		_wave(["grunt", "grunt", "grunt", "grunt", "grunt", "grunt", "grunt", "grunt"])
		var most := [0, 0]
		var struck := {}
		each = func() -> void:
			var now := CmbFoe.all.filter(func(f: CmbFoe) -> bool: return f.st in ["warn", "attack"])
			most[0] = maxi(most[0], now.size())
			for f: CmbFoe in now:
				struck[f.get_instance_id()] = true
		await go([[0, 900]])
		check(most[0] == turns, "with %d turns at most %d strike at once" % [turns, most[0]])
		if turns > 1:
			check(struck.size() == 8, "and in 15 s everybody had a turn: %d of 8" % struck.size())
	each = Callable()


func _places() -> void:
	await yard()
	s.hero.god = true
	s.crowd.turns = 0
	_wave(["grunt", "grunt", "grunt", "grunt", "grunt", "grunt", "grunt", "grunt"])
	await go([[0, 420]])
	var left := CmbFoe.all.filter(func(f: CmbFoe) -> bool: return f.position.x < s.hero.position.x).size()
	check(left >= 3 and left <= 5, "they stand on both sides: %d left of her" % left)
	var xs: Array = CmbFoe.all.map(func(f: CmbFoe) -> float: return f.position.x)
	xs.sort()
	var close := 0
	for i in range(1, xs.size()):
		close += int(xs[i] - xs[i - 1] < 0.22 * s.tall)
	check(close <= 2, "not all in one heap: %d pairs nearer than a fifth of a body" % close)
	check(xs.all(func(x: float) -> bool: return absf(x - s.hero.position.x) > 0.8 * s.tall), "and leave her room while nobody strikes")


## They are no posts: hit, they flinch, fly, lie and get up, and those who are not hit strike.
func _patient() -> void:
	await yard()
	_wave(["grunt", "grunt", "grunt", "grunt", "grunt", "grunt"])
	for f in CmbFoe.all:
		f.hp = 400
	s.play("mash")
	s.hero.god = true
	var seen := {}
	each = func() -> void:
		for f in CmbFoe.all:
			seen[f.st] = true
	await go([[0, 900]])
	each = Callable()
	check(["stun", "fly", "down", "rise", "warn", "attack"].all(func(w: String) -> bool: return seen.has(w)), "they flinch, fly, lie, get up and strike: %s" % [seen.keys()])


func _again() -> void:
	var runs: Array[String] = []
	for i in 2:
		await yard({"seed": 11})
		_wave(["grunt", "plated", "slinger", "grunt", "flitter"])
		s.play("mixed", 5)
		var told := ""
		for k in 60:
			await go([[0, 10]])
			told += "%s %d %d|" % [s.hero.position, s.hero.hp, s.counter.count]
			for f in CmbFoe.all:
				told += "%s %d %s;" % [f.position, f.hp, f.st]
		runs.append(told)
	check(runs[0] == runs[1], "the same buttons and the same seed: the same fight, step by step")
	check(runs[0].length() > 3000, "and it was a fight")
