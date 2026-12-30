extends TestKit
## Guard and the arts of the gunner, with real buttons: past a shot, a throw for whoever comes too near, and the end of whoever stands open. The gun stays a gun.

var game: GameMain
var hero: GameGunner
var foe: GameFoe
var began: Array[String] = []


func run() -> void:
	GameMain.settings_file = "user://arts.cfg"
	for under: bool in [true, false]:
		await _begin(300.0)
		await _press([[2, 40, ActInput.SPECIAL], [26, 29, ActInput.DOWN if under else ActInput.UP]], 27)
		for i in 6:
			if hero.st != "weave":
				await frames(1)
		check(hero.st == "weave" and hero.low == under, "guard held and %s is a way past it (%s)" % ["down" if under else "up", hero.st])
		var hp := hero.hp
		check(hero.take({"name": "shot", "damage": 2, "dir": -1, "kind": "shot", "from": foe, "weight": 1}) == "miss" and hero.hp == hp, "a shot goes past him")
		await frames(50)
		check(hero.st == "stand", "then he stands (%s)" % hero.st)
		await _end()
	await _begin(52.0)
	await _press([[2, 32, ActInput.SPECIAL], [28, 31, ActInput.ATTACK]], 70)
	check(began.has("hip_throw") and foe.hp < 500, "guard held and X beside somebody is a throw (%s, %d)" % [began, 500 - foe.hp])
	await _end()
	await _begin(52.0)
	foe.lose_balance(GameArts.BALANCE.full)
	check(foe.open_left > 0, "somebody without balance stands open")
	await _press([[4, 7, ActInput.ATTACK]], 50)
	check(began.has("run_through") and 500 - foe.hp >= 26, "X beside him is the last word (%s, %d)" % [began, 500 - foe.hp])
	await _end()
	await _begin(300.0)
	await _press([[2, 5, ActInput.ATTACK]], 20)
	check(began.is_empty() and hero.did.get("shoot", 0) > 0, "and from far away X is the gun (%s, %s)" % [began, hero.did])
	await _press([[2, 50, ActInput.ATTACK]], 70)
	check(began.is_empty() and hero.did.get("big", 0) > 0, "held it is the big shot, no drawn cut (%s, %s)" % [began, hero.did])
	await _end()


func _begin(away: float) -> void:
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(20)
	game.start()
	hero = game.room.hero
	for f: Node in game.room.foes:
		f.queue_free()
	game.room.foes.clear()
	foe = GameFoe.make_at(hero.position + Vector2(away, 0))
	game.room.add_child(foe)
	foe.data = foe.data.merged({"hp": 500, "sight": -1, "weight": 1.0}, true)
	foe.hp = 500
	hero.facing = 1
	hero.attacked.connect(func(what: String) -> void: began.append(what))
	began.clear()
	await frames(4)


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
