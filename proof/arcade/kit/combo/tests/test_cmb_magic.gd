extends CmbBench
## The companion, her sparks, the spin: marks up to five, the pull from 2.5 body heights, a burst for each mark, the meter, and never the best answer alone.


func run() -> void:
	await _sticks()
	await _kinds()
	await _pull()
	await _bursts()
	await _meter()
	await _storm()
	await _follows()
	await _says()
	s.clear()


func _sticks() -> void:
	await yard()
	var foe := s.foe("dummy", at(3.0), {"health": 9999})
	var before := foe.hp
	await go([[S, 1], [0, 70]])
	check(foe.marks.size() == 1 and before - foe.hp == 4, "a spark flies to the foe, hurts for 4 and stays as a mark (%d marks, %d damage)" % [foe.marks.size(), before - foe.hp])
	await go([[S, 300]])
	check(foe.marks.size() == 5, "held, she throws on; five marks are the most: %d" % foe.marks.size())
	check(foe.st != "stun" and foe.on_floor, "sparks do not stop a foe: they are no blade")
	await go([[0, 310]])
	check(foe.marks.is_empty(), "after 5 s a mark is out")
	await go([[S, 60]])
	near(float(s.sparks.thrown), 1 + 15 + 3, 1.0, "three a second")


func _kinds() -> void:
	await yard()
	await go([[ActInput.AIM, 2], [0, 2]])
	check(s.hero.spark_kind == "skip", "the next kind of spark: %s" % s.hero.spark_kind)
	for i in 3:
		s.foe("dummy", at(2.0 + i * 1.0))
	await go([[S, 1], [0, 160]])
	var marked := CmbFoe.all.filter(func(f: CmbFoe) -> bool: return not f.marks.is_empty()).size()
	check(marked >= 2, "a skip spark jumps on to the next one: %d marked" % marked)
	await yard()
	await go([[ActInput.AIM, 2], [0, 2], [ActInput.AIM, 2], [0, 2]])
	check(s.hero.spark_kind == "seed", "and the third")
	var foe := s.foe("dummy", at(2.0), {"health": 9999})
	await go([[S, 1], [0, 60]])
	var young: float = s.sparks.burst_of(foe.marks[0]) if not foe.marks.is_empty() else 0.0
	await go([[0, 150]])
	check(not foe.marks.is_empty() and s.sparks.burst_of(foe.marks[0]) > young, "a seed grows: the later the burst, the harder")
	foe.marks.clear()
	for i in 5:
		foe.mark("seed" if i == 0 else "ember", 9999, 5)
	foe.marks[0].age = 240
	s.sparks._stick(foe, "ember")
	foe.mark("glitter", 60, 5)
	check(foe.marks.size() == 5 and foe.marks.any(func(m: Dictionary) -> bool: return m.kind == "seed"), "a full foe loses its weakest mark to a new spark, not the grown seed")


func _pull() -> void:
	await yard()
	var near_one := s.foe("dummy", at(2.4))
	var bare := s.foe("dummy", at(-2.0))
	var far_one := s.foe("dummy", at(3.2))
	near_one.mark("ember", 9999, 5)
	far_one.mark("ember", 9999, 5)
	var from := [near_one.position.x, bare.position.x, far_one.position.x]
	await go([[SPIN, 24]])
	near((from[0] - near_one.position.x) / s.tall, 3.5 * 23 / 60.0, 0.25, "the marked one is drawn 3.5 body heights a second")
	check(bare.position.x == from[1], "one without a mark stays where it is")
	check(far_one.position.x == from[2], "and so does one more than 2.5 body heights away")


func _bursts() -> void:
	await yard()
	var foe := s.foe("dummy", at(0.6), {"health": 9999, "patience": 999})
	for i in 5:
		foe.mark("ember", 9999, 5)
	var n := [0]
	s.sparks.burst.connect(func(_f: CmbFoe, _k: String, damage: int) -> void: n[0] += damage)
	await go([[SPIN, 60]])
	check(foe.marks.is_empty() and n[0] == 30, "five marks burst for 6 each: %d" % n[0])
	var by_spin: int = 9999 - foe.hp - n[0]
	check(by_spin >= 16 and by_spin <= 24, "and the spin itself does 2 ten times a second: %d in one second" % by_spin)
	await go([[SPIN, 20], [0, 4]])
	check(foe.st == "fly" and absf(foe.vel.x) > 0.0, "let go, a last gust throws it out")


func _meter() -> void:
	await yard()
	var steps := 0
	bits = SPIN
	for i in 400:
		await go([[SPIN, 1]])
		steps += int(s.hero.st == "spin")
		if steps > 10 and s.hero.st != "spin":
			break
	near(steps / 60.0, 2.5, 0.1, "a full meter spins 2.5 s")
	await go([[SPIN, 20]])
	check(s.hero.st != "spin", "an empty one does not begin again at once")
	await go([[0, 100]])
	check(s.hero.spin.ready(), "after 1.5 s it is enough for a short one")
	await go([[SPIN, 20]])
	check(s.hero.st == "spin", "and she spins")
	s.hero.take({"damage": 5, "dir": -1, "kind": "blow", "weight": 2, "knock": 0.0, "from": null})
	check(s.hero.st == "hurt" and s.hero.hp < s.hero.feel.max_hp, "a blow ends the spin: it is no shield")


func _storm() -> void:
	await yard()
	var foe := s.foe("dummy", at(1.6), {"health": 9999, "patience": 999})
	await go([[SPIN | S, 90]])
	check(s.sparks.storm_size() > 4, "sparks into the spin make a storm: %d fly round" % s.sparks.storm_size())
	check(foe.hp < 9999, "that reaches farther than the blade")
	await go([[0, 200]])
	check(s.sparks.storm_size() == 0, "and is over with the spin")


func _follows() -> void:
	await yard()
	var most := [0.0]
	each = func() -> void: most[0] = maxf(most[0], s.mote.position.distance_to(s.hero.position) / s.tall)
	await go([[R, 60], [J | R, 20], [0, 60]])
	check(most[0] < 2.6, "Mote stays near, at most %.2f body heights" % most[0])
	check(s.mote.position.x < s.hero.position.x and s.mote.position.y < s.hero.position.y - s.tall * 0.8, "and comes to rest above the shoulder that she does not look over")


func _says() -> void:
	await yard()
	var told: Array[String] = []
	s.mote.said.connect(func(id: String, _how: Dictionary) -> void: told.append(id))
	var foe := s.foe("dummy", at(2.0), {"health": 9999})
	await go([[S, 200]])
	check(told.count("five") == 1, "she says once that a foe is full of marks: %s" % [told])
	s.hero.hp = 20
	await go([[0, 30]])
	check(told.count("low") == 1, "and that the hero is hurt badly")
	foe.queue_free()
	s.mote.quiet = ["full"]
	s.hero.spin.meter = 90.0
	await go([[0, 60]])
	check(not "full" in told, "a game can hush her")
