extends TestKit
## The command: `shelf` finds, `add` puts an item into a real new game, once, with licence and thanks, and the check of that game stays green.

var studio: String = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
var said: String = ""


func run() -> void:
	_finds()
	var temp := DirAccess.create_temp("shelf_add")
	var game := temp.get_current_dir().path_join("game")
	check(_studio(["new", "side-action", game, "Shelf Try"]) == 0, "a new game stands and is green")
	var agents := FileAccess.get_file_as_string(game.path_join("AGENTS.md"))
	check("tools/studio.gd -- shelf" in agents and "-- add" in agents and "Never change `addons/`" in agents, "the AGENTS.md of a new game tells of the shelf, and to leave addons/ alone")
	_adds(game)
	check(_run(game, ["check"]) == 0 and "CHECK: PASS" in said, "and its check is still green: %s" % "\n".join(Array(said.strip_edges().split("\n")).filter(func(l: String) -> bool: return l.begins_with("RED") or "FAIL" in l or "ERROR" in l or l.begins_with("CHECK:"))))
	if "RED  " in said:
		print(said)
	_pixels(game)                                        # after the check: the kit it copies brings nine tests of its own
	_lost(temp.get_current_dir().path_join("lost"))


func _finds() -> void:
	check(_studio(["shelf"]) == 0 and "knight" in said and "dungeon" in said, "`shelf` lists what there is")
	check(_studio(["shelf", "stairs", "torches"]) == 0 and "dungeon" in said and not "rogue" in said, "words narrow it")
	check(_studio(["shelf", "knight"]) == 0 and "ShfBody.make" in said and "Credit:" in said and "shelf/demo/own.png" in said, "one name shows how to use it, and a picture")
	check("Camera3D" in said and "a light" in said and "SprBake" in said and "kit/sprite" in said, "a body says what 3D needs, and the way into a 2D game")
	check(_studio(["shelf", "xylophone"]) == 1 and "REFUSED" in said, "nothing found is said")


func _adds(game: String) -> void:
	check(_studio(["add", "knigth", game]) == 1 and "Did you mean knight?" in said, "a slip of the finger is answered with the near name")
	check(_studio(["add", "knight", game.get_base_dir()]) == 1 and "is no Godot project" in said, "only into a game")
	check(_run(game, ["add", "skeleton_minion"]) == 0, "`add` inside the game finds the studio by its AGENTS.md")
	check(_studio(["add", "knight", game]) == 0 and not "RED  " in said and "ShfBody.make" in said, "and from the studio with the folder; both say how to go on")
	for file: String in ["knight/Knight.glb", "knight/LICENSE.txt", "knight/Knight.glb.import", "moves/moves.res", "moves/shf_body.gd", "skeleton_minion/LICENSE.txt"]:
		check(FileAccess.file_exists(game.path_join("art/shelf").path_join(file)), "there is art/shelf/" + file)
	var thanks := FileAccess.get_file_as_string(game.path_join("CREDITS.md"))
	check(thanks.count("Moves by Kay Lousberg") == 1 and thanks.count("Knight by") == 1 and thanks.begins_with("# Credits"), "CREDITS.md thanks each maker once")
	check(_studio(["add", "blur", game]) == 0 and _studio(["add", "shockwave", game]) == 0, "two shaders of one maker")
	thanks = FileAccess.get_file_as_string(game.path_join("CREDITS.md"))
	var notices := FileAccess.get_file_as_string(game.path_join("THIRD-PARTY.txt"))
	check(notices.count("Copyright (c) 2020-present GDQuest\n") == 1 and notices.count("Shader \"") == 2 and "Moves by Kay Lousberg" in notices and notices.count("Creation date: 13/03/2023") == 1, "THIRD-PARTY.txt names both and holds each licence once, whole")
	check(_studio(["add", "knight", game]) == 1 and "is there already" in said, "twice is refused")
	check(FileAccess.get_file_as_string(game.path_join("CREDITS.md")) == thanks and FileAccess.get_file_as_string(game.path_join("THIRD-PARTY.txt")) == notices, "and changes nothing")
	var file := FileAccess.open(game.path_join("try.gd"), FileAccess.WRITE)
	file.store_string("extends SceneTree\nfunc _initialize() -> void:\n\tvar b := ShfBody.make(load(\"res://art/shelf/knight/Knight.glb\"))\n\tprint(\"%d things, %s\" % [b.things().size(), b.move])\n\tb.free()\n\tquit()\n")
	file.close()
	var out: Array = []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "-s", "try.gd"], out, true)
	check("7 things, Idle" in out[0] and not "ERROR" in out[0], "the game can use it: %s" % (out[0] as String).right(60).strip_edges())
	DirAccess.remove_absolute(game.path_join("try.gd"))


## The lines that are shown for 2D, as they stand there: they make a sheet of pixels in this game.
func _pixels(game: String) -> void:
	_studio(["shelf", "knight"])
	var lines := said.get_slice("tools/bake_knight.gd\n", 1).get_slice("\n  Then import", 0)
	if OS.execute("sh", ["-c", "command -v xvfb-run"]) != 0:
		print("NOT CHECKED: no xvfb-run here, so the knight was not baked")
		check(OS.get_environment("GITHUB_ACTIONS") == "", "the build machine must have xvfb-run")
		return
	_folder(studio.path_join("proof/arcade/kit/sprite"), game.path_join("kit/sprite"))
	var file := FileAccess.open(game.path_join("tools/bake_knight.gd"), FileAccess.WRITE)
	file.store_string(lines.replace("\n    ", "\n").strip_edges() + "\n")
	file.close()
	var out: Array = []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "--import"], out, true)
	OS.execute("xvfb-run", ["-a", OS.get_executable_path(), "--path", game, "--rendering-driver", "opengl3", "--audio-driver", "Dummy", "-s", "tools/bake_knight.gd"], out, true)
	var sheet := Image.load_from_file(game.path_join("art/knight.png")) if FileAccess.file_exists(game.path_join("art/knight.png")) else null
	var clips: Variant = JSON.parse_string(FileAccess.get_file_as_string(game.path_join("art/knight.json")))
	check(sheet != null and clips is Dictionary and clips.clips.Running_A.loop.size() == 8, "a knight in pixels: a sheet with 8 pictures of his run")
	if sheet == null:
		print("\n".join(out).right(2000))
		return
	var box: Array = clips.clips.Idle.loop[0]
	var one := sheet.get_region(Rect2i(box[0], box[1], box[2], box[3])).get_used_rect()
	check(one.size.y >= 36 and one.size.y <= 50, "he is about 40 px high (%d)" % one.size.y)


func _folder(from: String, to: String) -> void:
	DirAccess.make_dir_recursive_absolute(to)
	for file in DirAccess.get_files_at(from):
		DirAccess.copy_absolute(from.path_join(file), to.path_join(file))
	for sub in DirAccess.get_directories_at(from):
		_folder(from.path_join(sub), to.path_join(sub))


## A game whose studio is gone says so.
func _lost(folder: String) -> void:
	DirAccess.make_dir_recursive_absolute(folder.path_join("tools"))
	DirAccess.copy_absolute(studio.path_join("tools/studio.gd"), folder.path_join("tools/studio.gd"))
	var file := FileAccess.open(folder.path_join("project.godot"), FileAccess.WRITE)
	file.store_string("config_version=5\n")
	file.close()
	check(_run(folder, ["shelf"]) == 1 and "STUDIO=" in said, "a game that can't find the studio says how to name it")
	OS.set_environment("STUDIO", studio)
	check(_run(folder, ["shelf"]) == 0 and "knight" in said, "and finds it then")
	OS.unset_environment("STUDIO")


func _studio(words: Array) -> int:
	return _run(studio, words)


func _run(folder: String, words: Array) -> int:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", folder, "-s", "tools/studio.gd", "--"] + words, out, true)
	said = out[0]
	return code
