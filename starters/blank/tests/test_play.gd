extends TestKit
## The whole game with the hands of a player: start, keys, a tap, the end, once more.


func run() -> void:
	var main: GameMain = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await frames(2)
	check(not main.playing, "it begins with its title")
	await _tap("act")
	check(main.playing, "Enter starts it")
	var was := main.game.hero
	main.game.stones.clear()
	await _tap("right")
	check(main.game.hero == was + Vector2i.RIGHT, "one press is one step")
	Input.action_press("right")
	await frames(40)
	Input.action_release("right")
	check(main.game.hero.x > was.x + 3, "a held key goes on")
	var at := main.game.hero
	Input.action_press("up")
	Input.action_press("left")
	await frames(4)
	Input.action_release("up")
	Input.action_release("left")
	await frames(2)
	check((main.game.hero - at).length_squared() == 1, "two keys at once are still one step: %s" % (main.game.hero - at))
	var goal := Vector2i(1, 1)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = main.corner() + (Vector2(goal) + Vector2(0.5, 0.5)) * main.cell_px()
	main._unhandled_input(press)
	await frames(200)
	check(main.game.hero == goal, "a tap sends him there: %s" % main.game.hero)
	main.game.lights = [goal + Vector2i.RIGHT]
	await _tap("right")
	check(main.game.won() and not main.playing, "the last light ends it")
	await _tap("act")
	check(main.playing and not main.game.over(), "and it can be played again")
	main.queue_free()


func _tap(action: String) -> void:
	Input.action_press(action)
	await frames(2)
	Input.action_release(action)
	await frames(2)
