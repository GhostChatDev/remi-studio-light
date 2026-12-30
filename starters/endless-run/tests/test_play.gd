extends TestKit
## A bot plays from the title on with the buttons of a player: over a minute on one way, half a minute on three others. Red after a change of the pieces
## or of the jump: the way can not be run any more. Which piece it is says test_rules.gd.

var game: GameMain
var bot: RunBot


func run() -> void:
	GameMain.settings_file = "user://test_play.cfg"
	_clean()
	var far: Array[int] = []
	for number in [1, 2, 3, 4]:
		GameRun.number = number
		game = load("res://game/main.tscn").instantiate()
		root.add_child(game)
		await frames(20)
		if number == 1:
			check(game.mode == GameMain.Mode.TITLE and game.room.hero.position.distance_to(game.room.map.spawn("P")) < 4.0, "the title waits, the hero behind it too")
		SndBox.forget_counts()
		await tap("act_jump")
		if number == 1:
			check(game.mode == GameMain.Mode.PLAY and game.room.hero.on_floor, "jump starts the game, and only that")
		bot = RunBot.new(game.room)
		game.room.hero.control = bot.think
		for i in 60 * (75 if number == 1 else 30):
			await physics_frame
			if game.mode != GameMain.Mode.PLAY:
				break
		far.append(game.room.far)
		print("way %d: %s, hp %d, %d coins, pace %.1f" % [number, game.room.tells(), game.room.hero.hp, game.room.coins.has(), (game.room.hero as GameRunner).pace()])
		if number == 1:
			_long_way()
			await _again()
		game.free()
		await frames(2)
	var slow: float = GameTrack.pace(0) * 60.0 / GameData.TILE            # metres a second at the beginning
	check(far[0] > slow * 60.0, "the bot runs on from one part of the way into the next, more than a minute: %s m" % [far])
	check(far.min() > slow * 24.0, "every way can be run: %s m" % [far])
	_clean()


func _clean() -> void:
	GameRun.best = -1
	GameRun.knows = {}
	for file: String in [GameMain.settings_file, GameRun._file()]:
		DirAccess.remove_absolute(file)


## After a long run: heard what belongs to it, coins in his pocket, and nothing of the way behind him is left to be counted, drawn or thought of.
func _long_way() -> void:
	var room := game.room as GameRun
	var many := GameRoad.MANY
	check(room.coins.has() >= 20 * minf(many.coins, 1.0) * (1.0 if many.coins >= 1.0 else 0.5), "there are coins on the way: %d" % room.coins.has())
	var heard: Array[String] = ["step", "jump", "land", "select"]
	if many.coins >= 0.5:                  # where there are hardly any, a run may come by none
		heard.append("coin")
	if many.foes >= 0.5:
		heard.append_array(["hit", "die"])
	if maxf(many.foes, many.boxes) >= 0.5:
		heard.append("swing")
	for sound in heard:
		check(SndBox.count(sound) > 0, "heard: %s" % sound)
	check(room.parts.size() <= 3 and room.foes.size() < 24 and room.coins.lie.size() < 200, "what is far behind him is gone: %d parts, %d foes, %d coins" % [room.parts.size(), room.foes.size(), room.coins.lie.size()])
	check(room.get_child_count() < 90, "and nothing else piles up: %d nodes" % room.get_child_count())


## Lost, one press, and he runs again from the beginning.
func _again() -> void:
	game.room.hero.take({"damage": 999, "dir": -1})
	await frames(40)
	check(game.mode == GameMain.Mode.LOST, "without a heart the run is over")
	await tap("act_jump")
	await frames(2)
	check(game.mode == GameMain.Mode.PLAY and game.room.far == 0 and game.room.hero.hp == game.room.hero.feel.max_hp, "one press, and he runs again")
