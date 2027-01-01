extends RefCounted
## Puts an add-on of the shelf (kinds "addon" and "fetched") into a game, for tools/shelf.gd: its folder, its lines in project.godot, a start file of ours and a test of both.
## In shelf/addons/<item>/ everything lies as it does in a game: addons/ holds the code of others, game/ and tests/ hold ours. SHA256SUMS stays on the shelf.

const PLUGINS: Array[String] = ["editor_plugins", "enabled"]        # section and key of the list of plugins that are switched on

var from: String                         # shelf/addons/<item>
var game: String
var item: Dictionary
var told: Array[String] = []             # what was done, line by line


func _init(a_from: String, a_game: String, an_item: Dictionary) -> void:
	from = a_from
	game = a_game
	item = an_item


## Why it can not go into this game, or nothing. Asked before anything is touched.
func why_not() -> String:
	for folder in DirAccess.get_directories_at(from.path_join("addons")):          # some bring two or three
		if DirAccess.dir_exists_absolute(game.path_join("addons").path_join(folder)):
			return "%s is there already: addons/%s. To get it fresh, delete that folder first" % [item.name, folder]
	var text := FileAccess.get_file_as_string(game.path_join("project.godot"))
	for one: String in item.project.get("autoload", {}):
		if not value(text, "autoload", one) in ["", written(item.project.autoload[one])]:
			return "the add-on needs the autoload name %s, and project.godot has another one: %s" % [one, value(text, "autoload", one)]
	var taken := classes(game)
	for one: String in classes(from.path_join("addons")):
		if taken.has(one):
			return "your class %s in %s has the name of a class of this add-on. Rename yours first" % [one, taken[one]]
	return ""


func put() -> void:
	var tests := FileAccess.file_exists(game.path_join("kit/test/test_kit.gd"))
	told.append("new    addons/%s (%d files, code of others: never change it)" % [item.folder, item.count])
	for file in files(from):
		var to := game.path_join(file)
		if not "/" in file or (file.begins_with("tests/") and not tests):
			continue
		if FileAccess.file_exists(to):
			told.append("kept   %s as it was in the game" % file)
			continue
		DirAccess.make_dir_recursive_absolute(to.get_base_dir())
		DirAccess.copy_absolute(from.path_join(file), to)
		if not file.begins_with("addons/") and not file.get_extension() in ["uid", "import"]:
			told.append("new    " + file)
	if not tests:
		told.append("NOTE   this game has no kit/test, so the test of the add-on did not come along")
	_project()
	_compiled()
	var studio := game.path_join("tools/studio.gd")
	if FileAccess.file_exists(studio) and not '"addons/"' in FileAccess.get_file_as_string(studio):
		told.append("NOTE   tools/studio.gd of this game is older and would judge the code in addons/. Copy the one of the studio over it")


## A compiled add-on that Godot only finds during its import can end that import with a crash (LimboAI, Godot 4.7.2). In this list it is known before.
func _compiled() -> void:
	var ours := files(from).filter(func(file: String) -> bool: return file.get_extension() == "gdextension")
	if ours.is_empty():
		return
	var path := game.path_join(".godot/extension_list.cfg")
	var list := FileAccess.get_file_as_string(path).split("\n", false) if FileAccess.file_exists(path) else PackedStringArray()
	for file: String in ours:
		if not "res://" + file in list:
			list.append("res://" + file)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	FileAccess.open(path, FileAccess.WRITE).store_string("\n".join(list) + "\n")


## The lines of the add-on in project.godot. What stands there keeps its place; a key that is there already keeps its value.
func _project() -> void:
	var path := game.path_join("project.godot")
	var before := FileAccess.get_file_as_string(path)
	var text := before.replace("\r\n", "\n")
	for section: String in item.project:
		for key: String in item.project[section]:
			var wish := written(item.project[section][key])
			var has := value(text, section, key)
			if has == "":
				text = with_line(text, section, key, wish)
				told.append("wrote  project.godot [%s] %s=%s" % [section, key, wish])
			elif has != wish:
				told.append("kept   project.godot [%s] %s=%s (the add-on would like %s)" % [section, key, has, wish])
	if item.plugin_on:
		var list: Variant = str_to_var(value(text, PLUGINS[0], PLUGINS[1]))
		var on: PackedStringArray = list if list is PackedStringArray else PackedStringArray()
		if not item.plugin in on:
			on.append(item.plugin)
			text = with_line(text, PLUGINS[0], PLUGINS[1], var_to_str(on))
			told.append("wrote  project.godot [editor_plugins] enabled: %s, it must be on" % item.plugin)
	if "\r\n" in before:
		text = text.replace("\n", "\r\n")
	if text != before:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(text)


## A value of shelf.json as Godot writes it. JSON has no whole numbers, project.godot has.
static func written(wish: Variant) -> String:
	return var_to_str(int(wish)) if wish is float and wish == roundf(wish) else var_to_str(wish)


## What stands behind key= in this section, or nothing.
static func value(text: String, section: String, key: String) -> String:
	var lines := text.replace("\r\n", "\n").split("\n")
	var at := _line(lines, section, key)
	return lines[at].trim_prefix(key + "=") if at >= 0 else ""


## The text with this one line put in or changed. A new line stands at the end of its section, a new section at the end of the file.
static func with_line(text: String, section: String, key: String, wish: String) -> String:
	var lines := text.split("\n")
	var at := _line(lines, section, key)
	if at >= 0:
		lines[at] = "%s=%s" % [key, wish]
		return "\n".join(lines)
	var head := lines.find("[%s]" % section)
	if head < 0:
		return text.strip_edges(false, true) + "\n\n[%s]\n\n%s=%s\n" % [section, key, wish]
	var last := head
	for i in range(head + 1, lines.size()):
		if _is_head(lines[i]):
			break
		if lines[i].strip_edges() != "" and not lines[i].begins_with(";"):
			last = i
	lines.insert(last + 1, "%s=%s" % [key, wish])
	if last == head:
		lines.insert(last + 1, "")
	return "\n".join(lines)


static func _line(lines: PackedStringArray, section: String, key: String) -> int:
	var head := lines.find("[%s]" % section)
	for i in range(head + 1, lines.size() if head >= 0 else 0):
		if _is_head(lines[i]):
			return -1
		if lines[i].begins_with(key + "="):
			return i
	return -1


static func _is_head(line: String) -> bool:
	return RegEx.create_from_string("^\\[[\\w./ -]+\\]\\s*$").search(line) != null


## Every class_name below a folder and the file it stands in; of a game only its own, not those of its other add-ons.
static func classes(folder: String) -> Dictionary:
	var out := {}
	var search := RegEx.create_from_string("(?m)^(?:@.*[ \\t])?class_name[ \\t]+(\\w+)")
	for file in files(folder):
		if file.get_extension() == "gd" and not file.begins_with("addons/"):
			for found in search.search_all(FileAccess.get_file_as_string(folder.path_join(file))):
				out[found.get_string(1)] = file
	return out


## Every file below a folder, sorted, as paths from there.
static func files(folder: String, below: String = "") -> Array[String]:
	var out: Array[String] = []
	for file in DirAccess.get_files_at(folder.path_join(below)):
		out.append(below.path_join(file))
	for sub in DirAccess.get_directories_at(folder.path_join(below)):
		out.append_array(files(folder, below.path_join(sub)))
	out.sort()
	return out
