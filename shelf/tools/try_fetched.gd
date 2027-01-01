extends SceneTree
## Puts the add-ons that are fetched (kind "fetched") into a small new game, each into its own, by the same command that everybody uses, and runs the lines
## that the shelf shows for them. It needs the net, so it is no test of every day: run it after a change of an entry, of tools/fetch.gd or of Godot.
##   godot --headless --path shelf -s tools/try_fetched.gd                 all of them, some minutes
##   godot --headless --path shelf -s tools/try_fetched.gd -- yati gloot   only these

const PARTS: String = "res://tests/parts/levels/"                    # levels written by hand, for the add-ons that read such files
const KNOWN: Array[String] = ["Can't send message. No active debugger", "Capture not registered", "resources still in use at exit", "ObjectDB instances"]     # named in "mind", harmless
const RED: String = "(?m)^.*(SCRIPT ERROR|SHADER ERROR|Parse Error|^ERROR|handle_crash).*(\\n +at: .*)?"

var studio: String = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
var game: String


func _initialize() -> void:
	var words := OS.get_cmdline_user_args()
	var bad: Array[String] = []
	for item: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://shelf.json"))["items"]:
		if item.kind == "fetched" and (words.is_empty() or item.name in words) and not _try(item):
			bad.append(item.name)
	print("RESULT: %s" % ("PASS" if bad.is_empty() else "FAIL " + ", ".join(bad)))
	quit(int(not bad.is_empty()))


func _try(item: Dictionary) -> bool:
	var temp := DirAccess.create_temp("shelf_try")
	game = temp.get_current_dir()
	_store("project.godot", "config_version=5\n\n[application]\n\nconfig/name=\"Try\"\n\n[rendering]\n\nrenderer/rendering_method=\"gl_compatibility\"\n")
	_store("main.tscn", "[gd_scene format=3]\n\n[node name=\"Main\" type=\"Node\"]\n")
	for file in DirAccess.get_files_at(PARTS):
		DirAccess.copy_absolute(PARTS + file, game.path_join(file))
	print("\n== %s" % item.name)
	var good := _run("add", ["--path", studio, "-s", "tools/studio.gd", "--", "add", item.name, game])
	good = _run("import", ["--path", game, "--import"]) and good
	var tests: bool = (item.use[0] as String).ends_with("Test") or (item.use[0] as String).ends_with("TestSuite")
	_store("test/test_try.gd" if tests else "try.gd", "\n".join(item.use) + "\n")
	if tests:
		var line: String = (item.use[-1] as String).get_slice("godot --headless ", 1).replace("--path .", "--path " + game)
		good = _run("import", ["--path", game, "--import"]) and good
		return _run("use", Array(line.split(" "))) and good
	_store("try.tscn", "[gd_scene format=3]\n\n[ext_resource type=\"Script\" path=\"res://try.gd\" id=\"1\"]\n\n[node name=\"Try\" type=\"%s\"]\nscript = ExtResource(\"1\")\n" % (item.use[0] as String).trim_prefix("extends "))
	good = _run("use", ["--path", game, "--quit-after", "400", "res://try.tscn"]) and good
	return _run("editor", ["--path", game, "--editor", "--quit-after", "60"]) and good


func _run(what: String, args: Array) -> bool:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless"] + args, out, true)
	var bad := RegEx.create_from_string(RED).search_all(out[0]).map(func(m: RegExMatch) -> String: return m.get_string()).filter(func(line: String) -> bool: return not KNOWN.any(func(known: String) -> bool: return known in line))
	var good := bad.is_empty() and code == 0
	print("%s %s%s" % ["ok   " if good else "RED  ", what, "" if code == 0 else ", exit code %d" % code])
	for line: String in bad:
		print("      " + line)
	if what == "use":
		print("      " + (out[0] as String).strip_edges().get_slice("https://godotengine.org", 1).strip_edges().right(600).replace("\n", "\n      "))
	return good


func _store(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(game.path_join(path).get_base_dir())
	FileAccess.open(game.path_join(path), FileAccess.WRITE).store_string(text)
