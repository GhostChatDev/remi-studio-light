extends TestKit
## The test player gets the core and comes home, by the rules alone and then in the real picture. Who runs in with an empty head loses.

const TRIES: int = 6


func run() -> void:
	var won := {}
	var good_seed := 0
	for level: String in GameBot.LEVELS:
		won[level] = 0
		for seed_ in range(1, TRIES + 1):
			var r := GameRules.new(seed_)
			var bot := GameBot.new(level, seed_)
			while r.over == "" and r.time < 200.0:
				bot.play(r)
				r.step()
			won[level] += int(r.over == "won")
			good_seed = seed_ if level == "good" and r.over == "won" and good_seed == 0 else good_seed
	print("the bot: of %d games they win: %s" % [TRIES, won])
	check(won.good >= 1 and won.usual >= 1, "a careful and a usual player can win")
	check(won.weak < TRIES, "a weak one does not always win")
	var runs := GameRules.new(1)
	while runs.over == "" and runs.time < 60.0:
		var ids := runs.grid.get_id_path(Vector2i(runs.at.floor()), Vector2i(runs.CORE.floor()), true)
		runs.way = (Vector2(ids[1]) + Vector2(0.5, 0.5) - runs.at).normalized() if ids.size() > 1 else Vector2.ZERO
		runs.step()
	check(runs.raised, "who runs straight to the core is seen")
	var game: GameMain = load("res://game/main.tscn").instantiate()
	game.no_stop = true
	root.add_child(game)
	await frames(20)
	check(game.mode == "title" and game.r.time == 0.0, "the title waits")
	game.bot = GameBot.new("good", good_seed)
	game.start(good_seed)
	var n := 0
	while n < 60 * 200 and game.r.over == "":
		await physics_frame
		n += 1
	check(game.r.over == "won", "in the picture too: home with the core after %.0f s" % game.r.time)
	await frames(80)
	game.bot = null
	check(game.over_for > 70, "the stars are shown")
	var tap_ := InputEventScreenTouch.new()
	tap_.position = Vector2(400, 200)
	tap_.pressed = true
	game._input(tap_)
	check(game.mode == "play" and game.r.over == "" and game.r.time < 0.1, "a tap begins again")
	game._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await frames(5)
	var stood := game.r.time
	await frames(20)
	check(game.mode == "pause" and game.r.time == stood, "Back on a phone is a pause, and it stands still")
	game._input(tap_)
	check(game.mode == "play", "a tap goes on")
	await _thumbs(game)
	game.queue_free()


## Two thumbs: the left one walks, the right one aims, and fires only when it is pulled far.
func _thumbs(game: GameMain) -> void:
	game.r.foes.clear()
	var from := game.r.at
	_touch(game, 0, Vector2(120, 400), true)
	_drag(game, 0, Vector2(120, 350))
	_touch(game, 1, Vector2(700, 400), true)
	_drag(game, 1, Vector2(725, 400))
	await frames(30)
	check(game.r.at.y < from.y - 0.5, "the left thumb walks up (%.2f m)" % (from.y - game.r.at.y))
	check(game.r.aim.dot(Vector2.RIGHT) > 0.95 and game.r.shots == GameData.HERO.shots, "the right thumb aims, and near its place it does not shoot")
	_drag(game, 1, Vector2(748, 400))
	await frames(10)
	check(game.r.shots < GameData.HERO.shots, "pulled far it shoots")
	_touch(game, 0, Vector2(120, 350), false)
	_touch(game, 1, Vector2(748, 400), false)
	await frames(3)
	check(game.r.way == Vector2.ZERO and not game.r.fire, "both thumbs away: he stands and does not shoot")


func _touch(game: GameMain, finger: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = finger
	e.position = at
	e.pressed = down
	game._input(e)


func _drag(game: GameMain, finger: int, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = finger
	e.position = at
	game._input(e)
