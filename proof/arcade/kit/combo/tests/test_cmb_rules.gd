extends CmbBench
## The rows: one button, other endings by a way or a pause, holding instead of mashing, launcher and up behind it, the roll, the buffer.


func run() -> void:
	_the_list()
	await _rows()
	await _pause()
	await _hold()
	await _launcher()
	await _roll()
	await _buffer()
	await _turns_by_itself()
	await _sizes()
	await _over_the_floor()
	_tipping()
	s.clear()


func _the_list() -> void:
	var list := CmbList.open()
	check(list.problems().is_empty(), "the list of the kit has no problems %s" % [list.problems()])
	check(list.feel().problems().is_empty(), "and neither has the feel that is made of it %s" % [list.feel().problems()])
	check(list.next("ground", "hit, hit", "", false).move == "reed_3" and list.next("ground", "hit, hit", "", true).move == "wheel", "a pause brings another blow")
	check(list.next("ground", "hit, hit", "up", false) == {"path": "up hit", "move": "rise"}, "up works at any time and begins a new row")
	check(list.next("ground", "hit, hit, hit, hit", "", false).is_empty(), "after the last blow nothing follows")
	var bad := list.copy()
	bad.moves.erase("wheel")
	bad.moves.pole.go_on = 99
	bad.moves["lost"] = bad.moves.reed_1.duplicate()
	bad.moves.reed_2.weight = "big"
	bad.data.ground["hit, down hit, hit"] = "reed_1"
	bad.data.ground["hit, left hit"] = "reed_1"
	var told := "\n".join(bad.problems())
	for word: String in ["no move \"wheel\"", "pole: go_on is step 99", "lost: nobody can reach", "weight \"big\"", "no line \"hit, down hit\"", "nobody can press \"left hit\""]:
		check(word in told, "it says: %s" % word)
	check(CmbList.open("res://no.json").problems().size() == 1, "a file that is not there is one plain sentence")


func _rows() -> void:
	await yard()
	var foe := s.foe("dummy", at(0.8), {"patience": 999})
	await go([[A, 2], [0, 9], [A, 2], [0, 9], [A, 2], [0, 12], [A, 2], [0, 60]])
	check(blows == ["reed_1", "reed_2", "reed_3", "ferry"], "one button, four blows: %s" % [blows])
	check(int(foe.data.hp) - foe.hp == 44, "8 + 8 + 10 + 18 damage: %d" % (int(foe.data.hp) - foe.hp))
	for end: Array in [[UP | A, "rise"], [DOWN | A, "undertow"], [R | A, "pole"]]:
		await yard()
		s.foe("dummy", at(0.8))
		await go([[A, 2], [0, 9], [A, 2], [0, 9], [end[0], 2], [0, 40]])
		check(blows == ["reed_1", "reed_2", end[1]], "hit, hit and a way: %s" % [blows])
	await go([[0, 60], [A, 2], [0, 4]])
	check(blows[-1] == "reed_1", "after a rest a new row begins")


func _pause() -> void:
	await yard()
	s.foe("dummy", at(0.8))
	var lights := [0]
	s.hero.glint.connect(func() -> void: lights[0] += 1)
	await go([[A, 2], [0, 9], [A, 2]])
	await go([[0, 5]])
	await tap_when_open(A, int(s.list.time("pause")) + 4)
	check(blows == ["reed_1", "reed_2", "wheel"], "a short pause brings the round cut: %s" % [blows])
	check(lights[0] == 1, "and a light has told the moment")
	await yard()
	s.foe("dummy", at(0.8))
	await go([[A, 2], [0, 9], [A, 2], [0, 5]])
	await tap_when_open(A, int(s.list.time("pause")) + 40)
	check(blows == ["reed_1", "reed_2", "reed_1"], "too long a pause begins again: %s" % [blows])


func _hold() -> void:
	CmbHero.easy = true
	await yard()
	s.foe("dummy", at(0.8), {"patience": 999})
	await go([[A, 75], [0, 40]])
	check(blows.slice(0, 4) == ["reed_1", "reed_2", "reed_3", "ferry"], "who holds the button gets the whole row: %s" % [blows])
	CmbHero.easy = false
	await yard()
	await go([[A, 70]])
	check(blows == ["reed_1"], "without the setting holding is one press: %s" % [blows])


func _launcher() -> void:
	await yard()
	var foe := s.foe("dummy", at(0.7))
	var floor_y := foe.position.y
	var top := [0.0, 0.0]
	each = func() -> void:
		top[0] = maxf(top[0], floor_y - foe.position.y)
		top[1] = maxf(top[1], floor_y - s.hero.position.y)
	await go([[UP | A, 2], [0, 90]])
	near(top[0] / s.tall, 1.5, 0.04, "the launcher throws it 1.5 body heights high")
	check(top[1] == 0.0, "without the jump button she stays below")
	await yard()
	s.foe("dummy", at(0.7))
	each = func() -> void: top[1] = maxf(top[1], floor_y - s.hero.position.y)
	await go([[UP | A, 2], [0, 6], [J, 24]])
	check(s.hero.st == "air" and top[1] / s.tall > 1.0, "with it she goes up behind: %.2f body heights" % (top[1] / s.tall))
	each = Callable()


func _roll() -> void:
	await yard()
	var from := s.hero.position.x
	await go([[R | ROLL, 2], [0, 1]])
	check(s.hero.st == "roll", "she rolls")
	await go([[0, 3]])
	var hit := {"damage": 5, "dir": -1, "kind": "blow", "weight": 2, "knock": 0.0, "from": null}
	check(s.hero.take(hit) == "miss" and s.hero.hp == s.hero.feel.max_hp, "through a blow")
	await go([[0, 30]])
	near((s.hero.position.x - from) / s.tall, 1.6, 0.12, "1.6 body heights far")
	await go([[A, 2], [0, 5], [ROLL, 2], [0, 14]])
	check(s.hero.st == "roll", "and out of a blow that met nobody")
	await go([[0, 40]])
	check(s.hero.take(hit) == "hit", "standing she is hit")


func _buffer() -> void:
	await yard()
	s.foe("dummy", at(0.8))
	await go([[A, 1], [0, 1], [A, 1], [0, 40]])
	check(blows == ["reed_1", "reed_2"], "a press right after the first is kept: %s" % [blows])
	await yard()
	var edge := ActSolid.make(Rect2i(int(at(0).x) - 100, int(at(0).y) - 300, 200, 300))
	s.world.add_child(edge)
	s.hero.place(Vector2(at(0).x, at(0).y - 300))
	await go([[R, 6]])
	while s.hero.on_floor:
		await go([[R, 1]])
	await go([[R, 4], [R | J, 3]])
	check(s.hero.vel.y < 0.0 and s.hero.air_jumps == s.hero.feel.air_jumps, "a jump 4 steps after the edge is still the first jump")
	edge.free()


func _turns_by_itself() -> void:
	await yard()
	var foe := s.foe("dummy", at(-0.8))
	await go([[A, 2], [0, 20]])
	check(foe.hp < int(foe.data.hp) and s.hero.facing == -1, "nobody before her, one close behind: she turns to it")


## The same list for a small hero: the same fight, in body heights.
func _sizes() -> void:
	var far: Array[float] = []
	for tall: float in [240.0, 72.0]:
		await yard({"tall": tall})
		var foe := s.foe("dummy", at(0.8))
		var from := foe.position.x
		await go([[A, 2], [0, 9], [A, 2], [0, 9], [A, 2], [0, 12], [A, 2], [0, 90]])
		far.append((foe.position.x - from) / tall)
		check(blows.size() == 4 and int(foe.data.hp) - foe.hp == 44, "%d px tall: four blows, 44 damage" % tall)
	near(far[0], far[1], 0.2, "and it flies as far, in body heights")


## Gray Kesra never draws her blade through the ground, whatever her blow.
func _over_the_floor() -> void:
	for id: String in ["reed_1", "rise", "undertow", "reed_3", "pole", "wheel"]:
		await yard()
		var row: Dictionary = s.list.rows().filter(func(r: Dictionary) -> bool: return r.move == id)[0]
		var lowest := [-INF]
		each = func() -> void:
			if s.hero.on_floor:
				lowest[0] = maxf(lowest[0], CmbDoll.points(s.hero).tip.y - s.hero.drawn_at().y)
		var press := {"up": UP, "down": DOWN, "forward": R}
		for word: String in row.path.split(", "):
			if word.begins_with("wait"):
				await go([[0, int(s.list.time("pause")) + 3]])
			await tap_when_open(A | press.get(word.get_slice(" ", 0), 0))
		await go([[0, 50]])
		check(lowest[0] <= 1.0, "%s: the blade stays above the ground (%.0f px)" % [id, lowest[0]])


## A body that tips over stays on the ground: neither feet nor head sink in while it turns.
func _tipping() -> void:
	var worst := 0.0
	for degrees in range(-180, 181, 15):
		var m := CmbDoll.tipped(deg_to_rad(degrees), 200.0, true)
		for corner: Vector2 in [Vector2(-16, 0), Vector2(16, 0), Vector2(-16, -200), Vector2(16, -200)]:
			worst = maxf(worst, (m * corner).y)
	check(worst < 6.0, "a body of 200 px that tips over sinks in by %.0f px at most" % worst)
	near((CmbDoll.tipped(PI * 0.5, 200.0, true) * Vector2(0, -100)).y, -16.0, 2.0, "and lies on the ground at last")
