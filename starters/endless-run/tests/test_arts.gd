extends TestKit
## The two arts of a run, with real buttons: X held and let go is the drawn cut, and he does not stop for it; V in the air is a kick all round.

var game: GameMain
var hero: GameHero
var began: Array[String] = []


func run() -> void:
	GameMain.settings_file = "user://arts.cfg"
	await _begin()
	var from := hero.position.x
	await _press([[2, 34, ActInput.ATTACK]], 70)
	check(began.has("draw_cut"), "X held and let go is the drawn cut (%s)" % [began])
	check(hero.position.x - from > GameTrack.pace(0) * 50.0, "and he runs on all the while (%d px)" % (hero.position.x - from))
	await _end()
	await _begin()
	await _press([[2, 5, ActInput.ATTACK]], 40)
	check(began == ["cut_1"], "a tap is a cut, as before (%s)" % [began])
	await _end()
	await _begin()
	await _press([[2, 34, ActInput.ATTACK], [28, 34, ActInput.JUMP]], 40)
	check(not hero.on_floor and not began.has("draw_cut"), "a jump leaves it at once (%s)" % [began])
	await _end()
	await _begin()
	await _press([[2, 12, ActInput.JUMP], [14, 17, ActInput.SHOOT], [28, 31, ActInput.SHOOT]], 60)
	check(began.count("wheel_kick") == 1, "V in the air is the kick, once in a jump (%s)" % [began])
	await _end()
	await _begin()
	await _press([[2, 5, ActInput.SHOOT]], 30)
	check(began.is_empty(), "V on the ground is nothing (%s)" % [began])
	await _end()
	await _begin()
	var foe := GameFoe.make_at(hero.position + Vector2(270, 0))
	game.room.add_child(foe)
	foe.data = foe.data.merged({"hp": 500, "sight": -1, "speed": 0.0}, true)
	foe.hp = 500
	await _press([[2, 34, ActInput.ATTACK]], 60)
	check(foe.hp < 500, "the drawn cut goes through who stands in the way (%d)" % (500 - foe.hp))
	await _end()


func _begin() -> void:
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(20)
	game.start()
	hero = game.room.hero
	hero.attacked.connect(func(what: String) -> void: began.append(what))
	await frames(6)
	began.clear()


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
