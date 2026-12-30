extends TestKit
## The scenes before and after the boss: each comes by itself, the hero stands meanwhile, and the fight and the end wait for it.

var game: GameMain


func run() -> void:
	GameMain.settings_file = "user://test_story.cfg"
	GameStory.on = true
	GameStory.heard.clear()
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(10)
	game.start()
	var room: Node = game.room
	var hero := game.room.hero
	var boss: GameBoss = room.boss
	hero.position.x = boss.position.x - 150.0
	await frames(10)
	check(room.talking() and boss.st == "sleep", "walking up to it, it speaks first")
	check(int(hero.control.call()) == 0, "the hero stands meanwhile")
	await _read(room)
	check(not room.talking() and boss.st != "sleep", "after the talk it plays")

	boss.hp = 1
	boss.open = 60
	boss.take({"damage": 999, "weight": 3, "dir": 1})
	check(boss.st == "dead", "it falls")
	await frames(40)
	check(room.talking() and game.mode == GameMain.Mode.PLAY, "it has the last word, and the game is not over yet")
	await _read(room)
	await frames(90)
	check(game.mode == GameMain.Mode.WON, "then it is won")

	game.start()
	game.room.hero.position.x = game.room.boss.position.x - 150.0
	await frames(10)
	check(not game.room.talking() and game.room.boss.st != "sleep", "the second time it plays at once")


## Presses on until nobody talks.
func _read(room: Node) -> void:
	for i in 40:
		if not room.talking():
			return
		await tap("act_jump")
		await frames(6)
