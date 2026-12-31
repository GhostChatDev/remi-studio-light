extends TestKit
## A bot plays the room with the buttons of a player, from the title to the goal. Red after a change of the room or of the jump: the way can not be
## finished any more. Put the marks (the digits in GameData.ROOM) where a player would run, or make the way easier. The line "the bot:" says where it stood.

var game: GameMain
var bot: GameBot


func run() -> void:
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(30)
	check(game.mode == GameMain.Mode.TITLE and game.room.hero.position == game.room.map.spawn("P"), "the title waits, the hero behind it too")
	await tap("act_jump")
	check(game.mode == GameMain.Mode.PLAY and game.room.hero.on_floor, "jump starts the game, and only that")
	await frames(120)
	check(game.mode == GameMain.Mode.PLAY and not game.room.reached(), "standing still wins nothing")

	SndBox.forget_counts()
	bot = GameBot.new(game.room)
	game.room.hero.control = bot.think
	for i in 60 * 60:
		await physics_frame
		if game.mode != GameMain.Mode.PLAY:
			break
	print("the bot: %.1f s, health %d of %d, was at %s on the way to %s, did %s" % [bot.steps / 60.0, game.room.hero.hp, game.room.hero.feel.max_hp, game.room.hero.position, bot.marks[bot.at], bot.seen.keys()])
	check(game.room.hero.hp > 0, "the bot lives (if not: the foes are too strong for a plain player. A longer warn, less damage, or more max_hp for the hero)")
	check(game.mode == GameMain.Mode.WON and bot.steps > 60 * 5, "it reaches the goal within a minute, and not at once")
	check(game.room.foes_left() < game.room.foes.size(), "a foe fell on the way")
	for what in GameData.WAY_NEEDS:
		check(bot.seen.has(what), "the way needs '%s' (if it no longer shall: take that out of WAY_NEEDS in game/data.gd)" % what)
	for sound: String in ["step", "jump", "land", "dash", "swing", "hit", "die", "level_up"]:
		if sound == "dash" and not "dash" in GameData.WAY_NEEDS:
			continue                                 # a way that needs no dash: nobody has to hear one
		check(SndBox.count(sound) > 0, "heard: %s" % sound)

	await frames(30)
	await tap("act_jump")
	check(game.mode == GameMain.Mode.PLAY and game.room.hero.position.distance_to(game.room.map.spawn("P")) < 4.0 and game.room.foes_left() == game.room.foes.size(), "jump starts it again from the beginning")
