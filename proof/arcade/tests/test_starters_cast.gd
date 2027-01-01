extends TestKit
## `studio.gd -- foe` and `-- hero` (tools/cast.gd) in a new side-action game: both are added, painted on the same feet in listed colours and played by the
## game's own tests/test_cast.gd; a wrong kind, a wrong weapon and a name that is taken are refused and change nothing.

var game: String


func run() -> void:
	var home := ProjectSettings.globalize_path("res://").path_join("../..").simplify_path()
	var box := DirAccess.create_temp("cast_test")
	game = box.get_current_dir().path_join("game")
	var made := _godot(home, ["-s", "tools/studio.gd", "--", "new", "side-action", game, "Cast"])
	check(made.code == 0, "a new side-action game is made %s" % ("" if made.code == 0 else made.says))
	for words: Array in [["foe", "bat", "flyer"], ["foe", "lobber", "shooter"], ["hero", "nia", "spear"]]:
		var added := _godot(game, ["-s", "tools/studio.gd", "--"] + words)
		check(added.code == 0 and "ADDED" in added.says, "%s %s is added %s" % [words[0], words[1], "" if added.code == 0 else added.says])
	var list := FileAccess.get_file_as_string(game.path_join("game/cast.json"))
	for words: Array in [["foe", "imp", "wizard"], ["hero", "bo", "banjo"], ["foe", "bat"], ["hero", "foe"]]:
		var no := _godot(game, ["-s", "tools/studio.gd", "--"] + words)
		check(no.code != 0 and not "ADDED" in no.says, "%s is refused" % " ".join(words))
	check(FileAccess.get_file_as_string(game.path_join("game/cast.json")) == list, "what was refused changed nothing")
	var tried := _godot(game, ["--fixed-fps", "60", "-s", "tests/test_cast.gd"])
	check(tried.code == 0 and "RESULT: PASS" in tried.says and not "SCRIPT ERROR" in tried.says, "the game's tests/test_cast.gd plays with all of them\n%s" % tried.says.right(1500))


func _godot(folder: String, words: Array) -> Dictionary:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", folder] + words, out, true)
	return {"code": code, "says": "".join(out)}
