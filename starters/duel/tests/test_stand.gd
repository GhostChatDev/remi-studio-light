extends TestKit
## Whoever only stands there loses, and jump starts the duel again. On its own, beside test_play.gd: together with its long duels they need more steps than one
## test may take.

const LEVEL: int = 2                    # of the rival here: as in test_play.gd

var game: GameMain


func run() -> void:
	GameMain.settings_file = "user://test_stand.cfg"
	DirAccess.remove_absolute(GameMain.settings_file)
	GameRing.level = mini(GameBout.RIVAL, LEVEL)          # before main: the title already holds the room of the first duel
	GameRing.number = 1
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(30)
	var stood := await _duel(func(_r: GameRing) -> Callable: return func() -> int: return 0)
	check(game.mode == GameMain.Mode.LOST and stood.sim.step_no > 60 * 10, "who only stands there loses, but not within ten seconds: %.1f s" % (stood.sim.step_no / 60.0))
	GameRing.number = 0
	GameRing.level = 0
	await frames(40)
	await tap("act_jump")
	check(game.mode == GameMain.Mode.PLAY and (game.room as GameRing).sim.step_no < 60, "jump starts it again from the beginning")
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
