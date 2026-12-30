extends TestKit
## The lab without a screen: every move can be tried, foes change, time stands still and goes by single steps, a dial reaches the next blow, saving works.


func run() -> void:
	var lab: CmbLab = (load("res://kit/combo/lab.tscn") as PackedScene).instantiate()
	root.add_child(lab)
	await frames(6)
	var blows := {}
	for id: String in lab.list.moves:
		lab.panel.pick(id)
		lab.s.hero.attacked.connect(func(n: String) -> void: blows[n] = true)
		var i := 0
		while i < 160 and not blows.has(id):
			i += 1
			await frames(1)
	var never := lab.list.moves.keys().filter(func(id: String) -> bool: return not blows.has(id))
	check(never.is_empty(), "every move is played by its row, never came: %s" % [never])
	for foe in CmbLab.FOES:
		lab.foe_kind = foe
		lab.build()
		await frames(10)
		check(CmbFoe.all.size() == (6 if foe == "crowd" else 1), "foe: %s" % foe)
	lab.foe_kind = "dummy"
	await _time(lab)
	await _dials(lab)
	await _spin(lab)
	await _film(lab)
	lab.queue_free()
	await frames(2)
	check(not CmbHero.easy and ActStep.running(), "and leaves nothing behind")


func _time(lab: CmbLab) -> void:
	lab.panel.pick("ferry")
	for i in 200:
		await frames(1)
		if lab.s.hero.st == "attack" and lab.s.hero.attack.name == "ferry" and ActStep.left() > 5:
			break
	lab.hold.every = 0
	await frames(2)
	var was := [lab.s.hero.t, ActStep.left(), lab.hold.steps]
	await frames(40)
	check([lab.s.hero.t, ActStep.left(), lab.hold.steps] == was, "STOP holds everything, the freeze of the hit too: %s" % [was])
	lab.hold.once(2)
	await frames(6)
	check(lab.hold.steps == was[2] + 2 and ActStep.left() == was[1] - 2, "ONE STEP twice: two steps")
	lab.hold.every = 4
	var from := lab.hold.steps
	await frames(40)
	near(lab.hold.steps - from, 10, 1, "a quarter of the speed")
	lab.hold.every = 1
	await frames(30)
	check(lab.last_blow().move == "ferry" and lab.last_blow().active == 4, "the bar knows the blow: %s" % [lab.last_blow()])


func _dials(lab: CmbLab) -> void:
	lab.list = lab.list.copy()
	lab.build()
	lab.changed("reed_1", "damage", 33.0)
	var foe := CmbFoe.all[0]
	lab.hands.press([[ActInput.ATTACK, 2], [0, 20]])
	await frames(24)
	check(int(foe.data.hp) - foe.hp == 33, "a dial turned, and the next blow has it")
	lab.changed("timing", "pause", 20.0)
	check(lab.s.hero.list.time("pause") == 20.0, "timing, too")
	lab.changed("reed_1", "go_on", 60.0)
	check("reed_1: go_on" in lab.said, "a number that can't be is said at once: %s" % lab.said)
	lab.changed("reed_1", "go_on", 8.0)
	lab.list.path = "res://kit/combo/data/hero.json"
	var file := lab.save()
	check(file == "user://hero.json" and CmbList.open(file).moves.reed_1.damage == 33, "saved beside, never over the list of the kit")
	DirAccess.remove_absolute(file)


## The spin is a move of the lab like the others: played against marked foes, with dials of its own.
func _spin(lab: CmbLab) -> void:
	lab.panel.pick("spin")
	var most := 0
	for i in 60:
		await frames(1)
		most = maxi(most, lab.s.hero.spin.bursts)
	check(lab.s.hero.st == "spin" and most > 3, "the spin is played, with marks to burst: %d" % most)
	lab.changed("spin", "drains", 200.0)
	await frames(30)
	check(lab.s.hero.st != "spin", "a dial of the spin counts at once: the meter is empty sooner")
	lab.changed("timing", "row_waits", 40.0)
	lab.changed("timing", "apart", 0.5)
	check(lab.s.hero.feel.chain_wait == 40 and lab.s.hero.feel.apart == 120, "and so do the two numbers that the feel keeps itself")


## Without a screen there is no picture: the film gives up and says so.
func _film(lab: CmbLab) -> void:
	lab.move = "reed_1"
	lab.hold.every = 2
	lab.film()
	for i in 1200:
		await frames(1)
		if not lab._filming:
			break
	check(not lab._filming and lab.hold.every == 2 and "no picture" in lab.said, "a film without a screen ends, too: %s" % lab.said)
