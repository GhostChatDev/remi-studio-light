extends TestKit
## A bot wins the duel with the buttons of a player, from the title to the last blow. Red after a change of the numbers:
## the rival has become too strong for a plain player (RIVAL, his moves in PEOPLE), or too weak. The line "the bot:" says how it went.

const LEVEL: int = 2                    # of the rival here, if yours is better: a plain player can not beat 3, 4 and 5 again and again
const DUELS: int = 5                   # duels of the bot; it has to win more than half of them, as a player who has understood the buttons does

var game: GameMain
var bot: DuelBot


func run() -> void:
	GameMain.settings_file = "user://test_play.cfg"
	DirAccess.remove_absolute(GameMain.settings_file)
	GameRing.level = mini(GameBout.RIVAL, LEVEL)          # before main: the title already holds the room of the first duel
	GameRing.number = 1
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(30)
	check(game.mode == GameMain.Mode.TITLE and (game.room as GameRing).sim.step_no == 0, "the title waits, and both wait with it")
	SndBox.forget_counts()
	var won := 0
	var seen: Dictionary = {}
	for n in DUELS:
		GameRing.number = n + 1
		var ring := await _duel(func(r: GameRing) -> Callable:
			bot = DuelBot.new(r, n + 1)
			return bot.think)
		won += int(game.mode == GameMain.Mode.WON)
		seen.merge(ring.learned)
		print("the bot: duel %d %s, %d to %d, %.0f s, %s" % [n + 1, "won" if game.mode == GameMain.Mode.WON else "lost", ring.sim.wins[0], ring.sim.wins[1], ring.sim.step_no / 60.0, ring.counted])
		check(game.mode in [GameMain.Mode.WON, GameMain.Mode.LOST] and ring.sim.step_no > 60 * 7 * ring.sim.rules.rounds_to_win, "duel %d has an end, and not at once" % (n + 1))
		if won * 2 > DUELS:                       # decided: the rest could not change it
			break
	check(won * 2 > DUELS, "it wins %d of %d (too few: the rival is too strong for a plain player)" % [won, DUELS])
	for what in GameData.WAY_NEEDS:
		check(seen.has(what), "a duel needs '%s' (if it no longer shall: take that out of WAY_NEEDS in game/data.gd)" % what)
	for sound: String in ["step", "swing", "hit", "hurt", "die"]:
		check(SndBox.count(sound) > 0, "heard: %s" % sound)
	GameRing.level = 0
	DirAccess.remove_absolute(GameMain.settings_file)


func _duel(who: Callable) -> GameRing:
	await frames(40)
	await tap("act_jump")
	var ring := game.room as GameRing
	ring.hero.control = who.call(ring)
	for i in 60 * 240:
		await physics_frame
		if game.mode != GameMain.Mode.PLAY:
			break
	return ring
