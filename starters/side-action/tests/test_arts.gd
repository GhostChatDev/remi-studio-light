extends TestKit
## The arts of game/arts.gd with real button presses: the balance of a foe and the end of whoever stands open, under a blow and back from it, throw, shove,
## a fist to the ground, the drawn cut and the wheel in the air.

const A = preload("res://kit/action/act_input.gd")
var game: GameMain
var hero: GameHero
var foe: GameFoe
var began: Array[String] = []


func run() -> void:
	GameCast.alone = true
	TestYard.enter()
	GameMain.settings_file = "user://arts.cfg"
	var painted: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/hero.json")).clips
	var clips := GameArts.BLOWS.map(func(b: Dictionary) -> String: return b.clip) + ["duck_under", "lean_back", "sheathed"]
	check(clips.all(func(c: String) -> bool: return painted.has(c)), "all of them are painted (%s are not)" % [clips.filter(func(c: String) -> bool: return not painted.has(c))])
	await _balance()
	for under: bool in [true, false]:
		await _weave(under)
	await _hands()
	await _drawn()
	await _wheel()


func _begin(away: float = 52.0) -> void:
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(20)
	game.start()
	hero = game.room.hero
	for f: GameFoe in preload("foes.gd").at_least(game.room, 1).slice(1):
		f.queue_free()
	foe = game.room.foes[0]
	game.room.foes.assign([foe])
	foe.data = foe.data.merged({"hp": 900, "sight": -1}, true)
	foe.hp = 900
	hero.place(flat(hero.position, int(away) + 60))
	await frames(70)                                        # a castle first turns to the room in which he stands now
	hero.facing = 1
	foe.place(hero.position + Vector2(away, 0))
	foe.facing = -1
	hero.attacked.connect(func(what: String) -> void: began.append(what))
	began.clear()
	await frames(3)


func _end() -> void:
	game.queue_free()
	await frames(2)


func _press(keys: Array, steps: int) -> void:
	var n := [0]
	hero.control = func() -> int:
		n[0] += 1
		var all := 0
		for k: Array in keys:
			if n[0] >= k[0] and n[0] < k[1]:
				all |= k[2]
		return all
	await frames(steps)


func _hit(dir: int = -1) -> Dictionary:
	return {"name": "blow", "damage": 2, "dir": dir, "knock": 3.0, "from": foe, "weight": 2, "kind": "strike"}


func _balance() -> void:
	await _begin()
	var full: int = GameArts.BALANCE.full
	await _press([[2, 4, A.ATTACK]], 14)
	var light := full - foe.balance
	check(light > 0 and light < 10, "a light cut costs it a little balance (%d)" % light)
	foe.lose_balance(20)
	var low := foe.balance
	await frames(GameArts.BALANCE.calm + 30)
	check(foe.balance > low, "left alone it finds it again (%d, then %d)" % [low, foe.balance])
	foe.balance = full
	var times := 0
	while foe.open_left == 0 and times < 6:                      # thrown back again and again
		times += 1
		hero.go("parry")
		hero.held = 0
		hero.take(_hit())
		await frames(2)
	check(times == 3, "three blows thrown back, and it stands open (%d)" % times)
	check(foe.st == "dizzy" and foe.open_left > 60, "for more than a second (%s, %d)" % [foe.st, foe.open_left])
	hero.go("stand")
	hero.edge = 0
	began.clear()
	var before := foe.hp
	await _press([[4, 7, A.ATTACK]], 40)
	check(began == ["run_through"], "X beside it is the last word (%s)" % [began])
	check(before - foe.hp >= 26, "and it is a great one (%d)" % (before - foe.hp))
	check(foe.open_left == 0 or foe.st != "dizzy", "after it it is open no more")
	await _end()
	await _begin(300.0)
	foe.lose_balance(full)
	check(foe.open_left > 0, "all at once opens it too")
	await _press([[4, 7, A.ATTACK]], 20)
	check(not began.has("run_through"), "from far away nobody ends it (%s)" % [began])
	await frames(GameArts.BALANCE.open + 20)
	check(foe.open_left == 0 and foe.balance == full, "and in the end it has come to itself (%d, %d)" % [foe.open_left, foe.balance])
	await _end()


func _weave(under: bool) -> void:
	await _begin()
	var word := "under it" if under else "back from it"
	var way: int = A.DOWN if under else A.UP
	await _press([[2, 40, A.SPECIAL], [26, 29, way]], 27)
	for i in 6:
		if hero.st != "weave":
			await frames(1)
	check(hero.st == "weave" and hero.low == under, "%s: guard held and a way (%s)" % [word, hero.st])
	var hp := hero.hp
	var was := foe.balance
	check(hero.take(_hit()) == "miss" and hero.hp == hp, "%s: the blow goes past him" % word)
	check(was - foe.balance == int(GameArts.BALANCE.slipped), "%s: and costs the foe its balance (%d)" % [word, was - foe.balance])
	check(hero.edge > 0, "%s: his next one is golden" % word)
	for i in 4:                                             # the blow is still there in the next steps
		await frames(1)
		hero.take(_hit())
	check(was - foe.balance == int(GameArts.BALANCE.slipped), "%s: one blow costs it once (%d)" % [word, was - foe.balance])
	hero.control = func() -> int: return 0
	await frames(3)
	while hero.st == "weave" and hero.t < GameArts.WEAVE.safe:
		await frames(1)
	if hero.st == "weave":
		hero.hurt.safe = 0
		check(hero.take(_hit()) == "hit", "%s: but not for ever" % word)
	await frames(60)
	check(hero.st == "stand", "%s: then he stands (%s)" % [word, hero.st])
	await _end()


func _hands() -> void:
	await _begin()
	await _press([[2, 32, A.SPECIAL], [28, 31, A.ATTACK]], 70)
	check(began.has("hip_throw"), "guard held and X beside it is a throw (%s)" % [began])
	check(foe.hp < 900 and foe.position.x < hero.position.x, "over him, to his other side (%d px)" % (foe.position.x - hero.position.x))
	await _end()
	await _begin()
	var from := foe.position.x
	await _press([[2, 32, A.SPECIAL], [28, 31, A.SHOOT]], 70)
	check(began.has("shove") and foe.position.x > from + 60, "with V a shove, far (%s, %d px)" % [began, foe.position.x - from])
	await _end()
	await _begin(200.0)
	await _press([[2, 32, A.SPECIAL], [28, 31, A.ATTACK]], 50)
	check(not began.has("hip_throw"), "nobody there: no throw (%s)" % [began])
	await _end()
	await _begin()
	foe.go("down")
	foe.hurt.safe = 600
	var hp := foe.hp
	await _press([[2, 5, A.SHOOT]], 24)
	check(began == ["ground_fist"] and foe.hp < hp, "V over a foe that lies there is a fist to the ground (%s, %d)" % [began, hp - foe.hp])
	await _end()


func _drawn() -> void:
	var cost: Array[int] = []
	for long: int in [44, 90]:
		await _begin(110.0)
		await _press([[2, long, A.ATTACK]], long + 50)
		check(began.back() == "draw_cut", "X held for %d steps and let go is the drawn cut (%s)" % [long, began])
		cost.append(900 - foe.hp)
		check(hero.st == "stand", "then he stands (%s)" % hero.st)
		await _end()
	check(cost[1] > cost[0], "longer is harder (%d, %d)" % cost)
	await _begin()
	await _press([[2, 5, A.ATTACK], [14, 17, A.ATTACK]], 60)
	check(not began.has("draw_cut"), "two taps are two cuts (%s)" % [began])
	await _end()
	await _begin(300.0)
	await _press([[2, 60, A.ATTACK], [50, 53, A.DASH]], 64)
	check(not began.has("draw_cut"), "a dash leaves it (%s)" % [began])
	await _end()


func _wheel() -> void:
	await _begin()
	await _press([[2, 10, A.JUMP], [8, 11, A.SHOOT], [34, 37, A.SHOOT]], 80)
	check(began.count("wheel_kick") == 1, "V in the air is the wheel, once in a jump (%s)" % [began])
	check(foe.hp < 900, "and it hits (%d)" % (900 - foe.hp))
	check(hero.st == "stand", "then he stands (%s)" % hero.st)
	await _end()


## A place with free, even ground from 80 px behind it to `far` px before it, so that these tests fit any room.
static func flat(near: Vector2, far: int) -> Vector2:
	var tile := GameData.TILE
	for i in 400:
		for side: int in ([1, -1] if i > 0 else [1]):
			for down in range(-6, 7):
				var at := Vector2(near.x + side * i * tile * 0.5, near.y + down * tile)
				if range(-80, far + 1, 12).all(func(x: int) -> bool: return ActWorld.solid(Rect2i(int(at.x) + x, int(at.y) + 1, 4, 4)) and not ActWorld.solid(Rect2i(int(at.x) + x, int(at.y) - 120, 4, 119)) and not ActWorld.spikes(Rect2i(int(at.x) + x, int(at.y) - 60, 4, 59))):
					return at
	return near
