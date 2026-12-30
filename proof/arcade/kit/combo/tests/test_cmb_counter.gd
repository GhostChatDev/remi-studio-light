extends CmbBench
## The counter: each foe that is hit counts, two seconds between, gifts at 25, 50 and 100, lost when she is hit, and style for not always the same.


func run() -> void:
	await _counts()
	await _gifts()
	await _lost()
	await _style()
	await _once()
	s.clear()


func _counts() -> void:
	await yard()
	s.foe("dummy", at(0.7))
	s.foe("dummy", at(0.8))
	await go([[A, 2], [0, 20]])
	check(s.counter.count == 2, "one blow, two foes: 2")
	await go([[0, 90]])
	check(s.counter.count == 2, "1.8 s later it still stands")
	var ended := [0]
	s.counter.ended.connect(func(count: int, _xp: int, by_hurt: bool) -> void: ended[0] = -count if by_hurt else count)
	await go([[0, 30]])
	check(s.counter.count == 0 and ended[0] == 2, "after 2.0 s it is over")


func _gifts() -> void:
	await yard()
	var foe := s.foe("dummy", at(1.0), {"health": 99999, "patience": 9999})
	var got: Array[String] = []
	s.counter.reached.connect(func(r: Dictionary) -> void: got.append("%s %d" % [r.id, int(r.at)]))
	s.hero.hp = 50
	s.hero.spin.meter = 10.0
	for i in 100:
		foe.take((s.hero.feel.attacks.reed_1 as CmbAttack).hit(s.hero, 1))
		foe.st = "move"
		if i % 5 == 4:
			await go([[0, 1]])
	check(got == ["ripple 25", "wave 50", "flood 100"], "gifts at 25, 50 and 100: %s" % [got])
	near(s.counter.bonus, 0.5, 0.001, "the last one is half as much again")
	check(s.hero.hp == 50 + roundi(s.hero.feel.max_hp * 0.05), "and heals five of a hundred: %d" % s.hero.hp)
	check(s.hero.spin.meter > 30.0, "and fills the meter")


func _lost() -> void:
	await yard()
	s.foe("dummy", at(0.8))
	await go([[A, 2], [0, 10]])
	var by := [false]
	s.counter.ended.connect(func(_c: int, _x: int, by_hurt: bool) -> void: by[0] = by_hurt)
	s.hero.take({"damage": 5, "dir": -1, "kind": "blow", "weight": 2, "knock": 0.0, "from": null})
	check(s.counter.count == 0 and by[0], "she is hit: the counter is gone, and it says why")


func _style() -> void:
	var got: Array[float] = []
	for moves: Array in [["reed_1"], ["reed_1", "reed_2", "pole", "rise", "wing_1", "bell", "wheel", "ferry"]]:
		await yard()
		var foe := s.foe("dummy", at(1.0), {"health": 99999, "patience": 9999})
		for i in 24:
			s.hero.attacked.emit(moves[i % moves.size()])
			foe.take((s.hero.feel.attacks[moves[i % moves.size()]] as CmbAttack).hit(s.hero, 1))
			await go([[0, 6]])
		got.append(s.counter.style)
	check(got[1] > got[0] * 2.0, "eight different moves have more style than one: %.0f against %.0f" % [got[1], got[0]])


## Beaten, and then it falls out of the world: it counts once.
func _once() -> void:
	await yard()
	var foe := s.foe("dummy", at(0.8), {"health": 5, "xp": 10})
	await go([[A, 2], [0, 8]])
	foe.place(Vector2(foe.position.x, ActWorld.bottom() + 900))
	await go([[0, 200]])
	check(s.counter.count == 0 and s.counter.xp == 10, "XP for one foe once: %d" % s.counter.xp)
