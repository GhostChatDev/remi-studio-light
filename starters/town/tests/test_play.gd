extends TestKit
## The test walker brings all letters on foot, in gray boxes and dressed; who only stands there sees the lamps go out; who walks into the water is taken out.

var game: GameMain


func run() -> void:
	GameMain.comfort_file = "user://test_play_comfort.cfg"
	DirAccess.remove_absolute(GameMain.comfort_file)
	var times: Array[float] = []
	for gray: bool in [true, false]:
		GameData.GRAY = gray
		times.append(await _walks("gray" if gray else "dressed"))
	check(absf(times[0] - times[1]) < times[0] * 0.05, "dressed it is the same town: %.1f and %.1f s" % times)
	near(game.place.data.tour, times[1], times[1] * 0.2, "game/town.json knows how long the way is (tour)")
	GameMain.hero.control = Callable()
	await frames(40)
	game.start()
	GameMain.hero.control = func() -> Dictionary: return {"way": Vector2.ZERO, "jump": false, "talk": false, "run": false}
	check(game.mode == "play" and game.left.size() == game.place.letters().size(), "once more, with all letters")
	game.clock = game.day - 1.0
	await frames(50)
	check(game.mode == "play", "the last second counts")
	await frames(30)
	check(game.mode == "lost", "who only stands there sees the lamps go out")
	game.queue_free()


func _walks(how: String) -> float:
	if game != null:
		game.queue_free()
		await frames(3)
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(40)
	check(game.mode == "title" and not GameMain.playing and GameMain.hero.is_on_floor(), "%s: the title waits, he stands behind it" % how)
	game.start()
	var bot: RefCounted = load("res://tests/bot.gd").new(game)
	GameMain.hero.control = bot.think
	var n := 0
	while n < 60 * 240 and game.mode == "play" and bot.stuck == "":
		await physics_frame
		n += 1
	print("the walker, %s: %.1f s of a day of %.1f s, %d letters left, %d %% of the way behind a house, %d stars, %s" % [how, n / 60.0, game.day, game.left.size(), bot.hidden * 1000.0 / maxi(n, 1), game.stars(), bot.stuck])
	check(game.mode == "won", "%s: it brings every letter and comes back to the post, only walking %s" % [how, bot.stuck])
	check(not GameMain.hero.did.has("jump") and not GameMain.hero.did.has("wet"), "%s: without a jump, with dry feet" % how)
	return n / 60.0
