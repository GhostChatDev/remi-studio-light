extends TestKit
## The test player reaches the light with the buttons of a player, and who only stands there loses.

var game: GameMain


func run() -> void:
	for isle: String in GameData.ISLES:
		GameData.ISLE = isle
		GameData.LAND = GameData.ISLES[isle].land
		GameData.THINGS = GameData.ISLES[isle].things
		if game != null:
			game.queue_free()
			await frames(3)
		await _wins(isle)
	var hero := GameMain.hero
	hero.control = Callable()
	await frames(40)
	game.start()
	GameMain.hero.control = func() -> Dictionary: return {"way": Vector2.ZERO, "jump": false, "cut": false, "dash": false}
	check(game.mode == "play" and GameMain.hero.hp == GameData.HERO.hp, "once more from the beginning")
	var n := 0
	while n < 60 * 40 and game.mode == "play":
		await physics_frame
		n += 1
	check(game.mode == "lost" and n > 60 * 4, "who only stands there loses, but not at once (%.1f s)" % (n / 60.0))
	game.queue_free()


func _wins(isle: String) -> void:
	game = load("res://game/main.tscn").instantiate()
	game.no_stop = true
	root.add_child(game)
	await frames(40)
	check(game.mode == "title" and not GameMain.playing, "%s: the title waits" % isle)
	check(GameMain.hero.is_on_floor(), "%s: the hero stands behind it" % isle)
	game.start()
	var bot: RefCounted = load("res://tests/bot.gd").new(game)
	GameMain.hero.control = bot.think
	var n := 0
	while n < 60 * 90 and game.mode == "play":
		await physics_frame
		n += 1
	var hero := GameMain.hero
	print("the bot: %s: %.1f s, %d hearts, %d coins, at %s, did %s" % [isle, n / 60.0, hero.hp, hero.coins, hero.position.round(), hero.did])
	check(game.mode == "won", "%s: it reaches the light in less than a minute and a half" % isle)
	check(hero.did.has("jump") and hero.did.has("cut_1"), "%s: it had to jump and to fight" % isle)
