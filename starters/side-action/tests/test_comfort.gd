extends TestKit
## Easy mode and the colours for the colour-blind: both stand in the menu, are kept, and do what they say.

var game: GameMain


func run() -> void:
	GameCast.alone = true
	GameMain.settings_file = "user://test_comfort.cfg"
	DirAccess.remove_absolute(GameMain.settings_file)
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(10)
	check("EASY" in game.menu and "COLOURS" in game.menu, "both stand in the menu")
	check(not GameComfort.easy and not game.comfort.visible, "a new player has the game as it was made")

	game.settings["EASY"] = 1
	game.settings["COLOURS"] = 1
	game._apply()
	check(GameComfort.easy and game.comfort.visible, "switched on")
	var taken := 0
	for i in 6:
		taken += GameComfort.soft(1)
	check(taken == 3 and GameComfort.soft(4) == 2, "half the harm, also of single points")
	game.start()
	await frames(5)
	var hero := game.room.hero
	var before := hero.hp
	if hero.take({"damage": 4, "dir": 1}) == "hit":      # in a duel the ring says what hurts: there the other one is weaker instead
		check(before - hero.hp == 2, "a blow of 4 takes 2 (%d)" % (before - hero.hp))
	for row in game.menu.size():
		check(game.menu_word(row) != "", "row %d of the menu has words" % row)
	game.settings["EASY"] = 0
	game.settings["COLOURS"] = 0
	game._apply()
	check(not GameComfort.easy and not game.comfort.visible, "and off again")
	DirAccess.remove_absolute(GameMain.settings_file)
