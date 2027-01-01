extends TestKit
## A room from words (tools/level.gd, `studio.gd -- level`): made in a new side-action game by its own copy of the studio, then walked by the test player.
## What is refused changes nothing. Takes longer than one time slot would allow a whole starter, so it makes only one game.


func run() -> void:
	var home := ProjectSettings.globalize_path("res://").path_join("../..").simplify_path()
	var box := DirAccess.create_temp("level_test")
	var game := box.get_current_dir().path_join("game")
	var out: Array = []
	check(OS.execute(OS.get_executable_path(), ["--headless", "--path", home, "-s", "tools/studio.gd", "--", "new", "side-action", game, "Words"], out, true) == 0, "a new game")
	var data := game.path_join("game/data.gd")
	var before := FileAccess.get_file_as_string(data)

	for wrong: Array in [["lava"], ["flat", "flat", "flat", "flat", "flat", "flat", "flat", "flat", "flat", "flat", "flat", "foe"]]:
		out.clear()
		var code := _level(game, wrong, out)
		check(code != 0 and "REFUSED" in out[0] and FileAccess.get_file_as_string(data) == before, "%s is refused, and nothing changes" % [wrong[0]])

	out.clear()
	var code := _level(game, ["flat", "foe", "gap", "up", "foes", "down", "spikes"], out)
	if code != 0:
		print(out[0])
	check(code == 0 and "the test player gets through" in out[0], "a room from seven words, and the test player gets through")
	var made: GDScript = load(home.path_join("tools/level.gd"))
	var plain: Array = made.plan(PackedStringArray(["flat"])).room
	var stepped: Array = made.plan(PackedStringArray(["up"])).room
	var floors := func(room: Array, row: int) -> int: return room[row].count("#")
	check(floors.call(stepped, made.GROUND - 1) > floors.call(plain, made.GROUND - 1), "up is a step up")
	check(FileAccess.get_file_as_string(data) != before and "const ROOM: Array[String] = [" in FileAccess.get_file_as_string(data), "the drawing stands in game/data.gd")


func _level(game: String, words: Array, out: Array) -> int:
	return OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "-s", "tools/studio.gd", "--", "level"] + words, out, true)
