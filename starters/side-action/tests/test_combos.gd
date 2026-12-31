extends TestKit
## Light and heavy: every row of game/combos.gd can be done with real button presses on a real foe, ends in its own blow and calls its name.
## The guard: a tap in time throws a blow back, held it stops three and then breaks, and who only taps and taps has less of a moment.

var game: GameMain
var hero: GameHero
var foe: GameFoe


func run() -> void:
	GameCast.alone = true
	TestYard.enter()
	GameMain.settings_file = "user://combos.cfg"
	var names := {}
	for row: String in GameCombos.ROWS:
		if GameCombos.ROWS[row].has("name"):
			names[GameCombos.ROWS[row].name] = row
	check(names.size() == 10, "ten rows, each with a name of its own (%d)" % names.size())
	var weapon := GameData.WEAPON
	GameData.WEAPON = "saber"                              # three cuts are three with a sword: other weapons have two or six (test_base.gd plays the row of his own)
	for row: String in names.values():
		await _row(row)
	for id: String in ["hammer", "twins"]:                 # heavy is the same whatever he holds
		GameData.WEAPON = id
		await _row("LHH")
		await _row("LLH")
	GameData.WEAPON = weapon
	await _guard()


func _begin() -> void:
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(20)
	game.start()
	hero = game.room.hero
	foe = preload("foes.gd").at_least(game.room, 1)[0]
	foe.data = foe.data.merged({"hp": 900, "sight": -1}, true)
	foe.hp = 900
	hero.place(hero.position + Vector2(40, 0))
	foe.place(hero.position + Vector2(52, 0))
	hero.facing = 1


func _end() -> void:
	game.queue_free()
	await frames(2)


## Taps the next button of the row again and again until the row has gone on, as a player does who feels the hit.
func _row(row: String) -> void:
	await _begin()
	var done: Array[String] = []
	var blows: Array[String] = []
	hero.combo_done.connect(func(_name: String, which: String) -> void: done.append(which))
	hero.attacked.connect(func(what: String) -> void: blows.append(what))
	var n := [0, 0]
	hero.control = func() -> int:
		n[0] += 1
		if hero.row == row.left(n[1] + 1) and hero.st == "attack" and n[1] < row.length():
			n[1] += 1
		if n[0] < 6 or n[1] >= row.length() or n[0] % 4 > 1:
			return 0
		return ActInput.ATTACK if row[n[1]] == "L" else ActInput.SHOOT
	for i in 190:
		await physics_frame
		foe.position.x = hero.position.x + 52.0 if foe.on_floor else foe.position.x      # it stands where a good fighter keeps it
	var last: String = GameCombos.ROWS[row].get("blow", "")
	check(row in done and (last == "" or blows.back() == last), "%s with the %s: %s (%s)" % [row, GameData.WEAPON, GameCombos.ROWS[row].name, ", ".join(blows)])
	check(done.count(row) == 1 and foe.hp < 900, "%s is called out once, and hurt it by %d" % [row, 900 - foe.hp])
	check(hero.st == "stand", "%s: then he stands (%s)" % [row, hero.st])
	await _end()


func _blow() -> Dictionary:
	return {"damage": 2, "dir": -1, "from": foe}


func _guard() -> void:
	await _begin()
	var press := [0]
	hero.control = func() -> int: return press[0]
	var health := hero.hp
	await steps(20)
	press[0] = ActInput.SPECIAL                             # in time
	await steps(4)
	var turned := [0]
	hero.parried.connect(func(_from: Node) -> void: turned[0] += 1)
	check(hero.st == "parry" and hero.take(_blow()) == "parry" and turned[0] == 1, "tapped in time: thrown back")
	check(foe.st == "dizzy" and hero.edge > 0 and hero.hp == health and hero.guard == GameCombos.GUARD.holds, "the foe reels (%s), his next blow is golden, and it cost nothing" % foe.st)
	press[0] = 0
	await steps(90)
	press[0] = ActInput.SPECIAL                             # held
	await steps(40)
	check(hero.st == "parry", "held, the guard stays up (%s)" % hero.st)
	var before := hero.guard
	hero.take(_blow())
	check(turned[0] == 1 and hero.guard == before - 1 and hero.hp == health and hero.st == "parry", "held, it stops a blow and costs a hold (%d of %d)" % [hero.guard, before])
	await steps(6)
	hero.facing = -1
	hero.hurt.safe = 0
	check(hero.take(_blow()) == "hit", "from behind the guard does not help")
	press[0] = 0
	await steps(200)
	check(hero.guard == GameCombos.GUARD.holds, "after a while all holds are back (%d)" % hero.guard)
	hero.facing = 1
	press[0] = ActInput.SPECIAL
	await steps(40)
	health = hero.hp
	for i in GameCombos.GUARD.holds:
		hero.take(_blow())
	check(hero.st == "hurt" and hero.hp == health, "after %d it breaks: he stands open, but that cost no health (%s)" % [GameCombos.GUARD.holds, hero.st])
	press[0] = 0
	await steps(200)
	for i in 2:                                             # tapped twice in a row
		press[0] = ActInput.SPECIAL
		await steps(2)
		press[0] = 0
		await steps(20 if i == 0 else 6)
	check(hero.st == "parry" and hero.take(_blow()) == "hit", "who only taps and taps has less of a moment (%s)" % hero.st)
	await _end()


func steps(n: int) -> void:
	for i in n:
		await physics_frame
