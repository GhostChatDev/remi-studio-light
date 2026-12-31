extends TestKit
## Every blade of game/arms.json: it has a picture for each direction, its row of blows plays to the end and hits, and the bot wins the game with it.

const STEPS: int = 60 * 60

var game: GameMain


func run() -> void:
	GameCast.alone = true
	TestYard.enter()
	GameMain.settings_file = "user://armory.cfg"
	var first := GameData.WEAPON
	var book := GameArm.book()
	for id: String in book.arms:
		var arm: Dictionary = book.arms[id]
		check(arm.at.size() == int(book.ways) and arm.reach > 15.0 and arm.pace > 20, "%s: a picture for each of %d directions" % [id, book.ways])
	for id: String in GameArmory.STYLES:
		check(book.arms.has(id), "%s has a style, and it is drawn" % id)
		GameData.WEAPON = id
		await _new()
		await _row(id)
		await _new()
		await _wins(id)
	GameData.WEAPON = first
	game.queue_free()


func _new() -> void:
	if game != null:
		game.queue_free()
		await frames(2)
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(20)
	game.start()


## X, X, X on somebody who stands there and takes it.
func _row(id: String) -> void:
	var hero := game.room.hero
	var foe: GameFoe = preload("foes.gd").at_least(game.room, 1)[0]
	foe.data = foe.data.merged({"hp": 500, "sight": -1, "weight": 0.3}, true)
	foe.hp = 500
	foe.place(hero.position + Vector2(70, 0))
	hero.facing = 1
	var began: Array[String] = []
	var hits: Array[String] = []
	hero.attacked.connect(func(what: String) -> void: began.append(what))
	hero.connected_hit.connect(func(what: String, _r: String) -> void: hits.append(what))
	var n := [0]
	hero.control = func() -> int:
		n[0] += 1
		return ActInput.ATTACK if n[0] % 6 < 2 else 0
	for i in 240:
		await physics_frame
		if began.size() > hero.feel.chain.size():
			break
	var row: Array[String] = began.slice(0, hero.feel.chain.size())
	check(row == hero.feel.chain and hits.size() >= mini(row.size(), 2), "%s: its row is %s, %d of them hit" % [id, ", ".join(row), hits.size()])


func _wins(id: String) -> void:
	var bot: RefCounted = load("res://tests/bot.gd").new(game.room)
	game.room.hero.control = bot.think
	var n := 0
	while n < STEPS and game.mode == GameMain.Mode.PLAY:
		await physics_frame
		n += 1
	check(game.mode == GameMain.Mode.WON, "%s: the bot wins with it, after %.1f s, with %d of %d half hearts" % [id, n / 60.0, game.room.hero.hp, game.room.hero.feel.max_hp])
	game.room.hero.control = func() -> int: return 0
