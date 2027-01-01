extends TestKit
## A phone held upright: words and buttons are larger, and turned back all is as before.


func run() -> void:
	root.size = Vector2i(390, 844)
	var game: Node = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(5)
	check(is_equal_approx(root.get_visible_rect().size.x, 540.0), "upright 540 units are the width, not 960: %s" % root.get_visible_rect().size)
	root.size = Vector2i(844, 390)
	await frames(5)
	check(is_equal_approx(root.get_visible_rect().size.y, 540.0), "the phone is turned: 540 are the height again: %s" % root.get_visible_rect().size)
	game.queue_free()
	await frames(3)
