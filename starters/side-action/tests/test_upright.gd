extends TestKit
## A phone held upright: the picture is as large as it can be, stands above the thumbs, and no word is cut.

const NAMES: Array[String] = ["Nara", "The Lantern Keeper of Nara", "Night of a Thousand Small Paper Lanterns"]


func run() -> void:
	GameMain.settings_file = "user://test_upright.cfg"
	TchPad.fingers = true
	root.size = Vector2i(390, 844)
	var game: GameMain = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await frames(5)
	var wide := mini(GameData.UPRIGHT, GameData.PICTURE.x)
	check(game.view.size == Vector2i(wide, GameData.PICTURE.y), "upright one sees UPRIGHT of the width: %s" % game.view.size)
	for name_ in NAMES:
		var two := GameHud._in_two(name_)
		check(" ".join(two) == name_ and Array(two).all(func(t: String) -> bool: return ActText.width(t) <= wide - 20.0), "the title fits, no word lost: %s" % [two])
	game.start()
	await frames(20)
	var room := game.room
	check(room.camera.view().has_point(Vector2i(room.hero.middle())), "the hero is in the picture")
	if room.place != null:
		check(room.place.view.position == room.camera.corner, "the place behind stands where the camera is: %s, %s" % [room.place.view.position, room.camera.corner])
	var y := game.hud.tells_y("X".repeat(20), wide)
	check(y > 20.0 or wide > 360, "long words of the room go below the health")
	var ends := game.view._picture.position.y + game.view._picture.size.y
	var pad := TchPad._one
	check(pad.spots.buttons.all(func(b: Dictionary) -> bool: return b.name == "START" or b.at.y - b.r > ends) and pad.spots.pad.at.y - pad.spots.pad.r > ends, "no thumb lies over the picture")
	game._hold()
	await frames(3)
	check(Rect2(Vector2.ZERO, game.view.size).encloses(game.hud.menu_box()), "the menu fits: %s" % game.hud.menu_box())
	game._go_on()
	root.size = Vector2i(844, 390)
	await frames(3)
	check(game.view.size == GameData.PICTURE and room.camera.view().size == GameData.PICTURE, "the phone is turned: all of the picture")
	if room.place != null:
		check(room.place.view.position == room.camera.corner, "and the place goes with it")
	game.queue_free()
	await frames(3)
	TchPad.fingers = false
