extends TestKit
## What somebody has who loads the studio down as one file: a copy without the pictures and tunes that .gitattributes leaves out. The first game that
## he makes from it, and the first check of it, have to be green.

const TOOL: Array[String] = ["--headless", "-s", "tools/studio.gd", "--"]


func run() -> void:
	var home := ProjectSettings.globalize_path("res://").path_join("../..").simplify_path()
	var desk := OS.get_cache_dir().path_join("studio-copy-%d" % OS.get_process_id())
	var copy := desk.path_join("studio")
	DirAccess.make_dir_recursive_absolute(copy)
	var words := []
	if OS.execute("git", ["-C", home, "rev-parse", "--verify", "HEAD"], words, true) != 0:
		print("NOT CHECKED: this is no git clone of the studio, so there is nothing to make a copy of")
		check(FileAccess.file_exists(home.path_join("tools/studio.gd")), "the studio is here")
		return
	var file := desk.path_join("copy.tar")
	check(OS.execute("git", ["-C", home, "archive", "--worktree-attributes", "-o", file, "HEAD"], words, true) == 0 and OS.execute("tar", ["-xf", file, "-C", copy], words, true) == 0, "git makes a copy")
	check(not FileAccess.file_exists(copy.path_join("proof/arcade/kit/sound/songs/menu.wav")), "it is one that lacks what a command makes anew")
	var game := desk.path_join("game")
	_studio(copy, ["new", "side-action", game, "Copy"])
	check(FileAccess.file_exists(game.path_join("studio.json")), "a game is made from it")
	var said := _studio(game, ["check"])
	var end := said.filter(func(l: String) -> bool: return l.begins_with("CHECK: "))
	check(end.size() == 1 and end[0].begins_with("CHECK: PASS"), "its first check is green: %s" % [end])
	for line in said.filter(func(l: String) -> bool: return l.strip_edges().begins_with("RED") or l.begins_with("FAIL")).slice(0, 12):
		print("       " + line)
	_clear(desk)


## Only what this test made itself, under a name with its own number.
func _clear(folder: String) -> void:
	for f in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(f))
	var dir := DirAccess.open(folder)
	dir.include_hidden = true
	for f in dir.get_files():
		dir.remove(f)
	for d in dir.get_directories():
		_clear(folder.path_join(d))
	DirAccess.remove_absolute(folder)


func _studio(at: String, words: Array) -> Array:
	var out := []
	OS.execute(OS.get_executable_path(), (["--path", at] as Array) + TOOL + words, out, true)
	return Array("\n".join(out).split("\n"))
