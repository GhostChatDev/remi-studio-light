extends TestKit
## `add` with every add-on of the shelf, all into one real new game: project.godot gets its lines and loses none, adding twice changes nothing,
## each licence is named, the check of the game stays green, and the lines of code that the shelf shows run in it.

const PROJECT: String = "config_version=5\n\n; ours\n[autoload]\n\nMine=\"*res://mine.gd\"\n; about the window\n\n[display]\n\nwindow/size/viewport_width=640\n[editor_plugins]\n\nenabled=PackedStringArray(\"res://addons/mine/plugin.cfg\")\n"

var studio: String = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
var addon: GDScript = load(ProjectSettings.globalize_path("res://").path_join("../tools/addon.gd").simplify_path())
var items: Array = ShfTables.read()["items"].filter(func(item: Dictionary) -> bool: return item.kind == "addon")
var temp: DirAccess = DirAccess.create_temp("shelf_addon")
var game: String = temp.get_current_dir().path_join("game")
var said: String = ""
var shelf: GDScript = load(ProjectSettings.globalize_path("res://").path_join("../tools/shelf.gd").simplify_path())


func run() -> void:
	_lines()
	_filters()
	_small()
	check(_studio(["new", "side-action", game, "Addon Try"]) == 0, "a new game stands and is green")
	for item: Dictionary in items:
		_add(item)
	var thanks := _read("CREDITS.md")
	check(items.all(func(item: Dictionary) -> bool: return item.credit.all(func(line: Array) -> bool: return thanks.count(line[0]) == 1)), "CREDITS.md names every maker and licence once")
	var before := _all()
	for item: Dictionary in items:
		check(_studio(["add", item.name, game]) == 1 and "REFUSED" in said and "is there already" in said, "%s twice is refused" % item.name)
	check(_all() == before, "and changes no file of the game")
	_uses()
	check(_studio(["check", game, "test_play", "test_rules"] + items.map(func(item: Dictionary) -> String: return "test_" + item.name)) == 0 and "CHECK: PASS" in said, "the check of the game is green with all %d" % items.size())
	for item: Dictionary in items:
		check("ok    tests/test_%s.gd" % item.name in said, "test_%s.gd ran in it" % item.name)
	if "RED  " in said:
		print(said)
	check(_all() == before, "neither the check nor the game wrote anything into the project")
	_shipped()


## project.godot as text.
func _lines() -> void:
	var text: String = addon.with_line(PROJECT, "autoload", "New", "\"*res://new.gd\"")
	check(text == PROJECT.replace("Mine=\"*res://mine.gd\"\n", "Mine=\"*res://mine.gd\"\nNew=\"*res://new.gd\"\n"), "a new line stands at the end of its section, before the remark of the next one")
	text = addon.with_line(PROJECT, "phantom", "a/b", "0")
	check(text == PROJECT + "\n[phantom]\n\na/b=0\n", "a new section stands at the end")
	check(addon.value(PROJECT, "display", "Mine") == "" and addon.value(PROJECT, "autoload", "Mine") == "\"*res://mine.gd\"", "a key counts only in its section")
	check([addon.written(0.0), addon.written(0.5), addon.written(false), addon.written("*res://a")] == ["0", "0.5", "false", "\"*res://a\""], "values are written as Godot writes them")


## export_presets.cfg as text: the licences go out with every export.
func _filters() -> void:
	var presets := "[preset.0]\n\nname=\"Web\"\ninclude_filter=\"*.json, *.txt\"\nexclude_filter=\"*.md\"\n\n[preset.1]\n\nname=\"Phone\"\ninclude_filter=\"\"\nexclude_filter=\"tests/*,*.txt\"\n\n[preset.2]\n\nname=\"Linux\"\ninclude_filter=\"*.json\"\n"
	check(shelf.with_notices(presets) == presets.replace("include_filter=\"\"", "include_filter=\"THIRD-PARTY.txt\"").replace("include_filter=\"*.json\"", "include_filter=\"*.json,THIRD-PARTY.txt\""), "a preset that would leave THIRD-PARTY.txt at home takes it along, the others stay")
	check(shelf.with_notices(presets.replace("\n", "\r\n")) == shelf.with_notices(presets).replace("\n", "\r\n"), "line ends stay as they were")
	check(shelf.without_notices(presets) == ["Phone"], "a preset that throws it out again is named")


## The game as it goes to its players: the full text of every licence is in the package.
func _shipped() -> void:
	var pack := temp.get_current_dir().path_join("game.pck")
	var out: Array = []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "--export-pack", "Web", pack], out, true)
	check(FileAccess.file_exists(pack) and ProjectSettings.load_resource_pack(pack, false), "the game can be exported")
	var text := FileAccess.get_file_as_string("res://THIRD-PARTY.txt") if FileAccess.file_exists("res://THIRD-PARTY.txt") else ""
	for item: Dictionary in items:
		for line: Array in item.credit:
			var licence := _read("addons/%s/%s" % [item.folder, line[1]]).strip_edges()
			check(licence.length() > 1000 and text.count(licence) == 1 and line[0] in text, "%s: %s and its whole licence are in the package, once" % [item.name, line[0].get_slice(",", 0)])


## A made-up add-on and a made-up game: what is refused, what is kept.
func _small() -> void:
	var box := temp.get_current_dir()
	_store(box + "/item/addons/Other/other.gd", "@tool\nclass_name Guard\nextends Node\n")
	_store(box + "/item/game/other/start.gd", "extends Node\n")
	_store(box + "/item/tests/test_other.gd", "extends TestKit\n")
	_store(box + "/item/SHA256SUMS", "# not for a game\n")
	_store(box + "/small/project.godot", PROJECT.replace("\n", "\r\n"))
	_store(box + "/small/thief/guard.gd", "@icon(\"res://a.svg\") class_name Guard\nextends Node\n")
	_store(box + "/small/game/other/start.gd", "# changed by the game\n")
	var item := {"name": "other", "folder": "Other", "count": 1, "plugin": "res://addons/Other/plugin.cfg", "plugin_on": true, "project": {"autoload": {"Mine": "*res://addons/Other/other.gd"}, "display": {"window/size/viewport_width": 320.0}, "other": {"quiet": true}}}
	var one: RefCounted = addon.new(box + "/item", box + "/small", item)
	check("autoload name Mine" in one.why_not(), "an autoload name that is taken is said before anything is copied")
	item.project.autoload = {"Other": "*res://addons/Other/other.gd"}
	check("your class Guard in thief/guard.gd" in one.why_not(), "a class of the game with the same name too")
	DirAccess.remove_absolute(box + "/small/thief/guard.gd")
	check(one.why_not() == "", "else it may come")
	one.put()
	var text := FileAccess.get_file_as_string(box + "/small/project.godot")
	check(text.count("\r\n") == text.count("\n") and "Mine=\"*res://mine.gd\"\r\nOther=\"*res://addons/Other/other.gd\"\r\n" in text, "its lines are added, line ends stay as they were")
	check("enabled=PackedStringArray(\"res://addons/mine/plugin.cfg\", \"res://addons/Other/plugin.cfg\")" in text, "one list of plugins, ours first")
	check("viewport_width=640" in text and not "320" in text and "kept   project.godot [display]" in "\n".join(one.told), "a value of the game wins, and that is said")
	check(FileAccess.get_file_as_string(box + "/small/game/other/start.gd").begins_with("# changed") and not FileAccess.file_exists(box + "/small/SHA256SUMS"), "a file of the game is never written over")
	check(not FileAccess.file_exists(box + "/small/tests/test_other.gd") and "no kit/test" in "\n".join(one.told), "without the test kit the test stays away, and that is said")


func _add(item: Dictionary) -> void:
	var before := _read("project.godot")
	check(_studio(["add", item.name, game]) == 0 and not "RED  " in said and not "ERROR: " in said, "%s: added and read without an error" % item.name)
	if "RED  " in said or "ERROR: " in said:
		print(said)
	check(said.strip_edges().ends_with((item.use[-1] as String).strip_edges()), "%s: its last words are how to use it" % item.name)
	check("See it: %s" % studio.path_join("shelf").path_join(item.look) in said, "%s: it names a picture" % item.name)
	check(item.mind.all(func(trap: String) -> bool: return trap in said) and FileAccess.file_exists(game.path_join("addons/%s/%s" % [item.folder, item.credit[0][1]])), "%s: it names the traps and brings its licence" % item.name)
	var after := _read("project.godot").split("\n")
	var at := 0
	for line in before.split("\n"):
		at = after.find(line, at) + 1 if at >= 0 and not line.begins_with("enabled=") else at
		if at == 0:
			break
	check(at > 0, "%s: every line of project.godot is still there, in the same order" % item.name)
	var text := _read("project.godot")
	for section: String in item.project:
		for key: String in item.project[section]:
			check(text.count("\n%s=%s\n" % [key, addon.written(item.project[section][key])]) == 1 and ("[%s] %s" % [section, key]) in said, "%s: %s stands there once, and it says so" % [item.name, key])
	check((item.plugin in text) == item.plugin_on, "%s: its editor part is %s" % [item.name, "on, it must be" if item.plugin_on else "off"])


## The lines under "use", each as the script of a node in the running game, one after the other.
func _uses() -> void:
	var names := items.map(func(item: Dictionary) -> String: return item.name)
	for item: Dictionary in items:
		_store(game + "/try_%s.gd" % item.name, "\n".join(item.use) + "\n")
	_store(game + "/try.gd", "extends Node\nfunc _ready() -> void:\n\tfor item: String in %s:\n\t\tvar one: Node = load(\"res://try_%%s.gd\" %% item).new()\n\t\tadd_child(one)\n\t\tfor i in 20: await get_tree().physics_frame\n\t\tone.queue_free()\n\t\tawait get_tree().process_frame\n\t\tprint(\"USED \", item)\n\tget_tree().quit()\n" % JSON.stringify(names))
	_store(game + "/try.tscn", "[gd_scene format=3]\n[ext_resource type=\"Script\" path=\"res://try.gd\" id=\"1\"]\n[node name=\"Try\" type=\"Node\"]\nscript = ExtResource(\"1\")\n")
	var out: Array = []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "--quit-after", "2000", "res://try.tscn"], out, true)
	check(names.all(func(one: String) -> bool: return "USED " + one in out[0]) and not "ERROR" in out[0], "the lines of code that the shelf shows run in the game")
	if "ERROR" in out[0]:
		print(out[0])
	for file in DirAccess.get_files_at(game):
		if file.begins_with("try"):
			DirAccess.remove_absolute(game.path_join(file))


## Names and contents of all files but what Godot keeps for itself.
func _all() -> Dictionary:
	var out := {}
	for file: String in addon.files(game):
		if file.get_extension() != "uid":
			out[file] = FileAccess.get_md5(game.path_join(file))
	return out


func _read(file: String) -> String:
	return FileAccess.get_file_as_string(game.path_join(file))


func _store(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)


func _studio(words: Array) -> int:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", studio, "-s", "tools/studio.gd", "--"] + words, out, true)
	said = out[0]
	return code
