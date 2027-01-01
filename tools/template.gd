extends SceneTree
## Makes the ready start game that people copy with one tap ("Use this template" on GitHub), one repository for each kind:
##   godot --headless -s tools/template.gd -- side-action ../side-action-game "My Game"            makes it, with all its tests
##   godot --headless -s tools/template.gd -- side-action ../side-action-game "My Game" rules      only the tests with this word: a quick look, not for people
## It is what `tools/studio.gd -- new` makes, with the kits that starter.json names under "template", a README for people (starters/TEMPLATE.md) and
## the commit of the studio it came from (studio.json, "studio"). It knows no way to this studio: who copies it does not have one.
## Nothing is pushed. After a change of a start: make it again in a new folder, put the files into a clone of the template, one normal pull request.
## Exit code: 0 good, 1 something is red or refused, 2 the command was not understood.

const BESIDE: String = "../studio"         # where a person may put a copy of the studio, if they have one
const NAME: String = "**The name first:** `project.godot`, `bundle_identifier` in `export_presets.cfg`, `README.md`, here.\n\n"
const TEXT: Array[String] = ["gd", "md", "json", "txt", "cfg", "godot", "gdshader", "tscn", "mjs", "py", "toml", "sh", "import", "tres"]

var home: String = ProjectSettings.globalize_path((get_script() as Script).resource_path).get_base_dir().get_base_dir()


func _initialize() -> void:
	var words := Array(OS.get_cmdline_user_args())
	if words.size() < 3:
		print("<kind> <new folder> \"Game name\" [words of tests]\nfor example:  godot --headless -s tools/template.gd -- side-action ../side-action-game \"My Game\"")
		quit(2)
		return
	var began := Time.get_ticks_msec()
	var folder: String = (words[1] if (words[1] as String).is_absolute_path() else DirAccess.open(".").get_current_dir().path_join(words[1])).simplify_path()
	var good := _make(words[0], folder, words[2], words.slice(3))
	if good:
		var sizes := _files(folder).map(func(file: String) -> int: return FileAccess.get_file_as_bytes(folder.path_join(file)).size())
		print("\nTEMPLATE: PASS, %s: %d files, %.1f MB, %.0f s%s. Nothing was pushed" % [folder, sizes.size(), sizes.reduce(func(a: int, b: int) -> int: return a + b, 0) / 1e6, (Time.get_ticks_msec() - began) / 1000.0, "" if words.size() == 3 else ". Only a quick look: for people make it with all tests"])
	else:
		print("\nTEMPLATE: FAIL. Do not give this folder to anybody")
	quit(int(not good))


func _make(kind: String, folder: String, title: String, tests: Array) -> bool:
	var about := home.path_join("starters/%s/starter.json" % kind)
	var starts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(about)) if FileAccess.file_exists(about) else {}      # studio.gd refuses a wrong kind
	if not _run("tools/studio.gd", home, ["new", kind, folder, title, "kits=" + ",".join(starts.get("template", []))]):
		return false
	var commit := _commit()
	var facts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("studio.json")))
	facts["studio"] = commit
	_store(folder.path_join("studio.json"), JSON.stringify(facts, "\t") + "\n")
	var page := FileAccess.get_file_as_string(home.path_join("starters/TEMPLATE.md"))
	for blank: Array in [["title", title], ["says", starts.get("says", "")], ["godot", facts.godot], ["commit", commit]]:
		page = page.replace("{{%s}}" % blank[0], blank[1])
	_store(folder.path_join("README.md"), page)
	var agents := FileAccess.get_file_as_string(folder.path_join("AGENTS.md"))
	var way := RegEx.create_from_string("(?i)(in the studio, )`[^`]+`")
	agents = agents.replace("## First: ", NAME + "## First: ")
	_store(folder.path_join("AGENTS.md"), way.sub(agents, "$1`%s`, if you have it, else the first lines of each kit file" % BESIDE))
	var good := _run("tools/studio.gd", folder, ["check"] + tests)
	_remove(folder.path_join(".godot"))              # Godot makes it again; who copies the repository does not get it
	var ways := _files(folder).filter(func(file: String) -> bool: return file.get_extension() in TEXT and home in FileAccess.get_file_as_string(folder.path_join(file)))
	if not ways.is_empty():
		print("RED   these files know where the studio lies on this machine: %s" % ", ".join(ways))
	return good and ways.is_empty()


## One command of the studio; its lines are shown. True when it said all is good.
func _run(script: String, folder: String, words: Array) -> bool:
	var said: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", folder, "-s", script, "--"] + words, said, true)
	print(said[0])
	return code == 0


## The commit of this studio. A copy made as one file has it written in copy-of.txt; git there, if any, knows only the copy.
func _commit() -> String:
	var note := RegEx.create_from_string("(?m)^commit: ([0-9a-f]{40})$").search(FileAccess.get_file_as_string(home.path_join("design/source/copy-of.txt")))
	if note != null:
		return note.get_string(1)
	var said: Array = []
	if OS.execute("git", ["-C", home, "rev-parse", "HEAD"], said) != 0:
		return "unknown"
	var open: Array = []
	OS.execute("git", ["-C", home, "status", "--porcelain", "--", "starters", "tools", "proof/arcade/kit"], open)
	return said[0].strip_edges() + ("" if open[0].strip_edges() == "" else " and changes that were not saved")


func _files(folder: String, below: String = "") -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(folder.path_join(below))
	dir.include_hidden = true
	for file in dir.get_files():
		out.append(below.path_join(file))
	for sub in dir.get_directories():
		if sub != ".git":
			out.append_array(_files(folder, below.path_join(sub)))
	return out


func _remove(folder: String) -> void:
	var dir := DirAccess.open(folder)
	if dir == null:
		return
	dir.include_hidden = true
	for file in dir.get_files():
		dir.remove(file)
	for sub in dir.get_directories():
		_remove(folder.path_join(sub))
	DirAccess.remove_absolute(folder)


func _store(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
