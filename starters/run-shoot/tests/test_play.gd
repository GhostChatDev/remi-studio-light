extends TestKit
## A bot plays the roof with the buttons of a player, from the title to the light, past the big one. And one who only stands there loses, but not at
## once. Red after a change of the roof, the foes or the jump: the way can not be finished any more, or it has become too hard or too easy. Put the
## marks (the digits in GameData.ROOM) where a player would run. The line "the bot:" says where it stood.

var game: GameMain
var bot: ShootBot


func run() -> void:
	GameMain.settings_file = "user://test_play.cfg"
	DirAccess.remove_absolute(GameMain.settings_file)
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(30)
	var room := game.room as GameRoof
	check(game.mode == GameMain.Mode.TITLE and room.hero.position == room.map.spawn("P"), "the title waits, the hero behind it too")
	await tap("act_jump")
	room = game.room
	check(game.mode == GameMain.Mode.PLAY and room.hero.on_floor and (room.hero as GameGunner).did.is_empty(), "jump starts the game, and only that")

	SndBox.forget_counts()
	bot = ShootBot.new(room)
	room.hero.control = bot.think
	var most := 0
	for i in 60 * 120:
		await physics_frame
		most = maxi(most, ActShots.current.list.size())
		if game.mode != GameMain.Mode.PLAY:
			break
	var hero := game.room.hero
	print("the bot: %.1f s, health %d of %d, was at %s on the way to %s, did %s, at most %d shots in the air" % [bot.steps / 60.0, hero.hp, hero.feel.max_hp, hero.position, bot.marks[bot.at], bot.seen.keys(), most])
	check(hero.hp > 0, "the bot lives (if not: the foes are too strong for a plain player. A longer warn, less damage, or more max_hp for the hero)")
	check(game.mode == GameMain.Mode.WON and bot.steps > 60 * 10, "it reaches the light within two minutes, and not at once")
	check(room.burns(), "the big one lies there, if there is one")
	check(room.foes_left() < room.foes.size() or room.foes.is_empty(), "kettles fell on the way")
	check(most < ActShots.current.cap and ActShots.current.refused < 40, "never too many shots in the air: %d of %d" % [most, ActShots.current.cap])
	for what in GameData.WAY_NEEDS:
		check(bot.seen.has(what), "the way needs '%s' (if it no longer shall: take that out of WAY_NEEDS in game/data.gd)" % what)
	for sound: String in ["step", "jump", "land", "gun", "gun_big", "hiss", "hit", "die", "level_up"]:
		check(SndBox.count(sound) > 0, "heard: %s" % sound)
	await _stands()
	await frames(40)
	await tap("act_jump")
	check(game.mode == GameMain.Mode.PLAY and game.room.hero.position.distance_to(game.room.map.spawn("P")) < 4.0 and game.room.foes_left() == game.room.foes.size(), "jump starts it again from the beginning")
	DirAccess.remove_absolute(GameMain.settings_file)


## Whoever does nothing at all loses, but has time to look around first. Only where a kettle sees him from the start.
func _stands() -> void:
	await frames(40)
	await tap("act_jump")
	var hero := game.room.hero
	hero.control = func() -> int: return 0
	if game.room.foes.filter(func(f: ActFoe) -> bool: return absf(f.position.x - hero.position.x) < f.data.sight * 0.9 and absf(f.position.y - hero.position.y) < f.data.sight_y).is_empty():
		print("NOT CHECKED: who only stands there loses: nobody sees him at the beginning of this roof")
		hero.take({"damage": 999, "dir": 1})
		return
	var stood := 0
	var full := hero.hp
	var whole := 0                                     # steps until the first hit
	for i in 60 * 60:
		await physics_frame
		stood += 1
		whole += int(hero.hp == full)
		if game.mode != GameMain.Mode.PLAY:
			break
	check(game.mode == GameMain.Mode.LOST and stood > 60 * 10, "who only stands there loses, but not within ten seconds: %.1f s" % (stood / 60.0))
	check(whole > GameKitchen.CALM, "and nobody touches him before he has looked around: %.1f s" % (whole / 60.0))
