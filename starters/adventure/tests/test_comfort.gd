extends TestKit
## Easy mode and the colours for the colour-blind: switched on the title, kept, and they do what they say.

var game: GameMain


func run() -> void:
	GameMain.comfort_file = "user://test_comfort.cfg"
	DirAccess.remove_absolute(GameMain.comfort_file)
	GameMain.sharper_file = "user://test_sharper.cfg"
	DirAccess.remove_absolute(GameMain.sharper_file)
	game = load("res://game/main.tscn").instantiate()
	game.no_stop = true
	root.add_child(game)
	await frames(30)
	check(not GameComfort.easy and not game.comfort.visible, "a new player has the game as it was made")
	await tap("act_down")
	await tap("act_up")
	check(game.mode == "title" and GameComfort.easy and game.comfort.visible, "down and up on the title switch them on, and the game does not start")
	var kept := ConfigFile.new()
	check(kept.load(GameMain.comfort_file) == OK and kept.get_value("comfort", "colours") == 1, "kept for the next time")
	check(not GameMain.sharper(), "FSR 2.2 is off for a new player")
	await tap("act_left")
	var picked := ConfigFile.new()
	check(game.mode == "title" and GameMain.sharper() == GameMain.on_a_pc(), "on a PC, left on the title switches it on")
	if GameMain.on_a_pc():
		picked.load(GameMain.sharper_file)
		check(picked.get_value("rendering", "renderer/rendering_method") == "forward_plus" and picked.get_value("rendering", "scaling_3d/mode") == 2, "with what the next start needs")
	GameMain.set_sharper(false)
	check(not GameMain.sharper(), "off takes it away again")
	check(ProjectSettings.get_setting("application/config/project_settings_override") == "user://sharper.cfg", "the game reads that file at its start")
	game.start()
	await frames(10)
	var hero := GameMain.hero
	var before := hero.hp
	hero.hurt(2, hero.global_position + Vector3(1, 0, 0), 0.0)
	check(before - hero.hp == 1, "a blow of 2 takes 1 (%d)" % (before - hero.hp))
	game.set_comfort(false, 0)
	check(not GameComfort.easy and not game.comfort.visible, "and off again")
	DirAccess.remove_absolute(GameMain.comfort_file)
