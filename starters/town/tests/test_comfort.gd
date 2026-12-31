extends TestKit
## Easy mode and the colours for the colour-blind: switched on the title, kept, and they do what they say.

var game: GameMain


func run() -> void:
	GameMain.comfort_file = "user://test_comfort.cfg"
	DirAccess.remove_absolute(GameMain.comfort_file)
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(30)
	check(not GameComfort.easy and not game.comfort.visible, "a new player has the game as it was made")
	await tap("act_down")
	await tap("act_up")
	check(game.mode == "title" and GameComfort.easy and game.comfort.visible, "down and up on the title switch them on, and the game does not start")
	var kept := ConfigFile.new()
	check(kept.load(GameMain.comfort_file) == OK and kept.get_value("comfort", "colours") == 1 and kept.get_value("comfort", "easy"), "kept for the next time")
	game.set_comfort(false, 0)
	check(not GameComfort.easy and not game.comfort.visible, "and off again")
	DirAccess.remove_absolute(GameMain.comfort_file)
	game.queue_free()
