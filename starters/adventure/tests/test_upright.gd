extends TestKit
## A phone held upright: no word is cut, and one sees as much to the sides.


func run() -> void:
	root.size = Vector2i(844, 390)
	var game: GameMain = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(5)
	var eye := game.get_viewport().get_camera_3d()
	var across := eye.fov
	root.size = Vector2i(390, 844)
	await frames(5)
	check(eye.fov > across, "upright the camera sees more: %.0f instead of %.0f degrees" % [eye.fov, across])
	var view := game.hud.size
	var k := maxf(minf(view.y / 720.0, view.x / 640.0), 0.6)
	var font := ThemeDB.fallback_font
	for text: String in ["The Lantern Keeper of Nara", "A", GameData.WORDS.keys, GameData.WORDS.begin, GameData.WORDS.again_touch]:
		var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, GameMain.letters(text, 76 * k, view.x * 0.94)).x
		check(wide <= view.x * 0.95, "it fits: %s" % text)
	check(GameMain.letters("A", 40.0, 500.0) == 40, "what fits keeps its size")
	root.size = Vector2i(844, 390)
	await frames(5)
	check(is_equal_approx(eye.fov, across), "the phone is turned: as before")
	game.queue_free()
	await frames(3)
