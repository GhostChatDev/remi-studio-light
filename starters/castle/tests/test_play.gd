extends TestKit
## A bot plays the castle with the buttons of a player, from the title to the light, and finds both skills on its way. Red after a change of the castle, the
## foes or the jump: the way can not be finished any more, or it has become too hard. Put the marks (1 to 9, A to F in GameData.ROOM) where a player
## would run, or make the way easier. The line "the bot:" says where it stood.

var game: GameMain
var bot: CastleBot


func run() -> void:
	GameMain.settings_file = "user://test_play.cfg"
	DirAccess.remove_absolute(GameMain.settings_file)
	GameCastle.again = {}
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(30)
	check(game.mode == GameMain.Mode.TITLE and game.room.hero.position.distance_to(game.room.map.spawn("P")) <= GameData.TILE, "the title waits, the hero behind it too")
	await tap("act_jump")
	check(game.mode == GameMain.Mode.PLAY and game.room.hero.on_floor, "jump starts the game, and only that")
	await frames(120)
	check(game.mode == GameMain.Mode.PLAY and not game.room.reached(), "standing still wins nothing")

	SndBox.forget_counts()
	var room := game.room as GameCastle
	bot = CastleBot.new(room)
	var hurt := {}                          # by whom, and where -> how often
	room.hero.was_hurt.connect(func(_n: int) -> void:
		var by := "spikes"
		if not room.map.spikes(Rect2i(room.hero.box()).grow(4)):
			var near: Array = room.foes.filter(func(f: Variant) -> bool: return is_instance_valid(f))
			near.sort_custom(func(a: GameFoe, b: GameFoe) -> bool: return a.position.distance_to(room.hero.position) < b.position.distance_to(room.hero.position))
			by = "somebody" if near.is_empty() else "the one that flies" if near[0].flies() else "a walker"
		var what := "%s at sign %d, row %d" % [by, int(room.hero.position.x) / GameData.TILE, int(room.hero.position.y - 1) / GameData.TILE]
		hurt[what] = hurt.get(what, 0) + 1)
	room.hero.control = bot.think
	for i in 60 * 180:
		await physics_frame
		if game.mode != GameMain.Mode.PLAY:
			break
	var hero := room.hero as GameClimber
	print("the bot: %.1f s, health %d of %d, was at %s on the way to %s, did %s, found %s, saw %d of %d rooms, hurt by %s" % [bot.steps / 60.0, hero.hp, hero.feel.max_hp, hero.position, bot.marks[bot.at], bot.seen.keys(), hero.skills, room.seen.size(), room.camera.rooms.size(), hurt if not hurt.is_empty() else "nobody"])
	check(hero.hp > 0, "the bot lives. Hurt by %s (too often by foes: a longer warn, less damage, or more max_hp for the hero. By spikes: more room before and behind them)" % (hurt if not hurt.is_empty() else "nobody"))
	check(game.mode == GameMain.Mode.WON and bot.steps > 60 * 10, "it reaches the light within three minutes, and not at once")
	check(room.foes_left() < room.foes.size() or room.foes.is_empty(), "a foe fell on the way")
	check(room.lies.is_empty(), "it found every skill that lies there")
	for what in GameData.WAY_NEEDS:
		check(bot.seen.has(what), "the way needs '%s' (if it no longer shall: take that out of WAY_NEEDS in game/data.gd)" % what)
	for sound: String in ["step", "jump", "land", "swing", "hit", "die", "level_up"]:
		check(SndBox.count(sound) > 0, "heard: %s" % sound)

	await frames(30)
	await tap("act_jump")
	hero = game.room.hero
	check(game.mode == GameMain.Mode.PLAY and hero.position.distance_to(game.room.map.spawn("P")) <= GameData.TILE and hero.skills.is_empty() and game.room.foes_left() == game.room.foes.size(), "after the light jump begins it all again: without skills, all foes there")
