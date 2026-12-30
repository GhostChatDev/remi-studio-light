extends CmbBench
## In the air: each throw less high, always an end, the hanging has a limit, the slam shakes the ground, a wall gives it back, a thrown one knocks over others.


func run() -> void:
	await _less_each_time()
	await _always_ends()
	await _stall()
	await _hammer()
	await _dive()
	await _wall()
	await _bowls()
	await _patience()
	await _armour()
	s.clear()


## The same blow again and again at the top: the throws get smaller, and after nine it can't be reached.
func _less_each_time() -> void:
	await yard()
	var foe := s.foe("dummy", at(1.0))
	s.hero.place(at(-8.0))
	var blow := s.hero.feel.attacks.wing_1 as CmbAttack
	var highs: Array[float] = []
	foe.take((s.hero.feel.attacks.rise as CmbAttack).hit(null, 1))
	await go([[0, 16]])
	for i in 12:
		if foe.hurt.safe > 0:
			break
		var from := foe.position.y
		foe.take(blow.hit(null, 1))
		var top := from
		for k in 60:
			await go([[0, 1]])
			top = minf(top, foe.position.y)
			if foe.vel.y >= 0.0:
				break
		highs.append((from - top) / s.tall)
	check(range(1, highs.size()).all(func(i: int) -> bool: return highs[i] < highs[i - 1]), "each throw is smaller: %s" % [highs.map(func(h: float) -> String: return "%.2f" % h)])
	near(highs[0], 0.4 * 0.92, 0.03, "the first blow in the air throws it 0.4 body heights, less 8 percent")
	check(highs.size() == 8 and foe.hurt.safe > 0, "the launcher and 8 more, then it falls and nobody reaches it (%d)" % highs.size())
	await go([[0, 200]])
	check(foe.st == "move" and foe.aired == 0.0 and foe.hurt.safe == 0, "it stands up and is as before")


## A player who never stops: as many ways to go on as there are, no row goes over ten blows in the air.
func _always_ends() -> void:
	for way: int in [0, UP, DOWN]:
		await yard()
		var foe := s.foe("dummy", at(0.7), {"patience": 9999})
		var most := [0.0, 0]
		foe.struck.connect(func(f: CmbFoe, _h: Dictionary, _g: bool) -> void:
			most[1] = most[1] + 1 if f.st == "fly" else 0
			most[0] = maxf(most[0], most[1]))
		await go([[UP | A, 2], [0, 6], [J, 14]])
		for i in 90:
			await go([[A | way | (J if i % 9 == 8 else 0), 2], [0, 3]])
		check(most[0] >= (1 if way == DOWN else 4) and most[0] <= 10, "way %d: at most %d blows on one that flies" % [way, most[0]])
	var list := CmbList.open()
	await yard({"list": list})
	var free := s.foe("dummy", at(0.7), {"juggle": 9999, "patience": 9999})
	var n := [0]
	free.struck.connect(func(f: CmbFoe, _h: Dictionary, _g: bool) -> void: n[0] = n[0] + 1 if f.st == "fly" else 0)
	free.take((s.hero.feel.attacks.rise as CmbAttack).hit(s.hero, 1))
	for i in 30:
		free.take((s.hero.feel.attacks.wing_1 as CmbAttack).hit(s.hero, 1))
		await go([[0, 6]])
	check(n[0] >= 25, "without the limit it would go on (%d): so it is the limit that ends it" % n[0])


func _stall() -> void:
	await yard()
	var foe := s.foe("dummy", at(0.7))
	await go([[UP | A, 2], [0, 6], [J, 20]])
	var steps := [0, 0]
	each = func() -> void: steps[int(not s.hero.on_floor)] += 1
	var low := s.hero.position.y
	for i in 4:
		await tap_when_open(A)
	check(blows.slice(1) == ["wing_1", "wing_2", "wing_1", "wing_3"], "four blows in the air: %s" % [blows])
	check(steps[1] >= 36 and steps[1] <= 90 and s.hero.position.y < low + 0.4 * s.tall, "she hangs there meanwhile: %d steps, %.2f body heights lower" % [steps[1], (s.hero.position.y - low) / s.tall])
	check(foe.st == "fly", "and so does the foe")
	for i in 60:
		await tap_when_open(A)
	each = Callable()
	# A foe that never falls away, hit for ever: she comes down all the same.
	await yard()
	s.hero.place(at(0.0) - Vector2(0, 1.6 * s.tall))
	s.hero.on_floor = false
	s.hero.go("air")
	var held := s.foe("dummy", at(0.8) - Vector2(0, 1.5 * s.tall), {"juggle": 9999, "flies": true})
	var up := 0
	for i in 600:
		held.place(Vector2(s.hero.position.x + 0.8 * s.tall * s.hero.facing, s.hero.position.y))
		await go([[A if i % 4 < 2 else 0, 1]])
		up = up + 1 if ActStep.running() else up
		if s.hero.on_floor:
			break
	check(s.hero.on_floor and s.hero.floated <= 120 and up < 220, "never longer than 2.0 s in one jump: hung %d steps, in the air %d" % [s.hero.floated, up])


func _hammer() -> void:
	await yard()
	s.hero.place(at(0.0) - Vector2(0, 1.5 * s.tall))
	s.hero.go("air")
	var foe := s.foe("dummy", at(0.7) - Vector2(0, 1.4 * s.tall))
	var other := s.foe("dummy", at(1.3))
	foe.take((s.hero.feel.attacks.wing_1 as CmbAttack).hit(null, 1))
	var hard := [0.0]
	foe.slammed.connect(func(_f: CmbFoe, h: float) -> void: hard[0] = h)
	foe.take((s.hero.feel.attacks.anchor as CmbAttack).hit(s.hero, 1))
	await go([[0, 14]])
	check(hard[0] > 14.0, "the end in the air hammers it down: %.0f body heights a second" % hard[0])
	check(other.hp < int(other.data.hp) and other.st == "fly", "and the ground throws up who stands beside it")
	check(foe.st == "fly" and foe.vel.y != 0.0, "it springs off the floor once")
	await go([[0, 36]])
	check(foe.st in ["down", "rise"], "then it lies")


func _dive() -> void:
	await yard()
	var foe := s.foe("dummy", at(0.9))
	await go([[J, 18], [DOWN | A, 2], [0, 30]])
	check(blows == ["stone"] and s.hero.on_floor, "down in the air: the dive")
	check(foe.hp < int(foe.data.hp), "the small quake reaches one who stands 0.9 body heights away")
	check(CmbQuake.last.at.distance_to(s.hero.position) < 10.0, "it is where she landed")


func _wall() -> void:
	await yard({}, 30)
	var wall_x := (s.map.cols - 1) * s.map.tile
	s.hero.place(Vector2(wall_x - 2.2 * s.tall, at(0).y))
	var foe := s.foe("dummy", Vector2(wall_x - 1.4 * s.tall, at(0).y))
	var told: Array[String] = []
	foe.moved.connect(func(what: String, _how: Dictionary) -> void: told.append(what))
	foe.take((s.hero.feel.attacks.ferry as CmbAttack).hit(s.hero, 1))
	var before := foe.hp
	for i in 40:
		await go([[0, 1]])
		if foe._walls > 0:
			break
	check(foe._walls == 1 and foe.vel.x < 0.0 and foe.vel.y < 0.0 and "bounce" in told, "the wall gives it back")
	check(foe.hp == before - 6, "and hurts it")
	await go([[0, 4]])
	check(foe.hurt.safe == 0, "it can be hit again on its way back")


func _bowls() -> void:
	await yard()
	var foe := s.foe("dummy", at(0.8))
	var second := s.foe("dummy", at(1.8))
	var third := s.foe("dummy", at(2.4))
	foe.take((s.hero.feel.attacks.ferry as CmbAttack).hit(s.hero, 1))
	await go([[0, 30]])
	check(second.hp < int(second.data.hp) and third.hp < int(third.data.hp), "who is thrown knocks over those behind it")
	check(foe.hp == int(foe.data.hp) - 18, "and nobody is hit by himself")
	await yard()
	foe = s.foe("dummy", at(0.8))
	second = s.foe("dummy", at(1.6))
	foe.take((s.hero.feel.attacks.rise as CmbAttack).hit(s.hero, 1))
	await go([[0, 60]])
	check(second.hp == int(second.data.hp), "a launcher knocks nobody over")


## On the ground no row holds it for ever.
func _patience() -> void:
	await yard()
	var foe := s.foe("dummy", at(0.8), {"patience": 10})
	var free := [0]
	foe.pushed_free.connect(func(_f: CmbFoe) -> void: free[0] += 1)
	var blow := s.hero.feel.attacks.reed_1 as CmbAttack
	for i in 10:
		foe.take(blow.hit(s.hero, 1))
		await go([[0, 9]])
	check(free[0] == 1 and foe.st == "free" and foe.hurt.safe > 0, "after ten blows on the ground it pushes itself free")


func _armour() -> void:
	await yard()
	var foe := s.foe("plated", at(0.8), {"stands": true, "rest": 9999})
	var broke := [0]
	foe.guard_broke.connect(func(_f: CmbFoe) -> void: broke[0] += 1)
	var up := s.hero.feel.attacks.rise as CmbAttack
	check(foe.take(up.hit(s.hero, 1)) == "block" and foe.on_floor and foe.st != "fly", "a guard can't be launched")
	for i in 5:
		check(broke[0] == 0, "blow %d: it still holds" % (i + 1))
		foe.take((s.hero.feel.attacks.reed_1 as CmbAttack).hit(s.hero, 1))
	check(broke[0] == 1 and foe.st == "dizzy", "the sixth blow breaks it, and it stands open")
	foe.take(up.hit(s.hero, 1))
	check(foe.st == "fly", "now it can be thrown up")
	await yard()
	foe = s.foe("plated", at(0.8), {"stands": true})
	foe.take((s.hero.feel.attacks.bell as CmbAttack).hit(s.hero, 1))
	near(foe.plates, 3.0, 0.01, "the bell counts three times")
