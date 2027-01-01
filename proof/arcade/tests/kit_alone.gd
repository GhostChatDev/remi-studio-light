class_name KitAlone
extends TestKit
## Takes a kit out of the arcade as a new game would: only its folder and what kit.json says it needs, in an empty project.
## There it must import, load every script and pass its own tests. What kit.json calls "slow" runs only in the arcade.

const BAD: Array[String] = ["SCRIPT ERROR", "Parse Error", "\nERROR", "\nFAIL:"]
const ENGINE: String = "The caller thread can't call the function `propagate_notification()`"
const EMPTY: String = "config_version=5\n\n[application]\n\nconfig/name=\"kit alone\"\nconfig/features=PackedStringArray(\"4.7\", \"GL Compatibility\")\n\n[rendering]\n\nrenderer/rendering_method=\"gl_compatibility\"\ntextures/canvas_textures/default_texture_filter=0\n"
const LOAD_ALL: String = """extends SceneTree
func _init() -> void:
	var n := 0
	for path in walk("res://kit"):
		var s: Variant = load(path)
		if s is GDScript and s.can_instantiate():
			n += 1
		else:
			printerr("SCRIPT ERROR: cannot use ", path)
	print("LOADED ", n)
	quit()
func walk(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		out.append_array(walk(dir + "/" + d))
	return out
"""

var place: String


static func kits() -> Array[String]:
	var out: Array[String] = []
	out.assign(DirAccess.get_directories_at("res://kit"))
	return out


static func about(kit: String) -> Dictionary:
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://kit/%s/kit.json" % kit)) if FileAccess.file_exists("res://kit/%s/kit.json" % kit) else null
	return j if j is Dictionary else {}


## The kit and all it needs, and what these need.
static func with_needs(kit: String) -> Array[String]:
	var out: Array[String] = [kit]
	var i := 0
	while i < out.size():
		for n: String in about(out[i]).get("needs", []):
			if not n in out:
				out.append(n)
		i += 1
	return out


func one(kit: String) -> void:
	var j := about(kit)
	check(j.has_all(["version", "godot", "needs", "says"]), "%s: kit.json has version, godot, needs and says" % kit)
	_names(kit, j)
	place = ProjectSettings.globalize_path("user://kit_alone/" + kit)
	_clear(place)
	for k in with_needs(kit):
		_copy(ProjectSettings.globalize_path("res://kit/" + k), place + "/kit/" + k)
	_write(place + "/project.godot", EMPTY)
	_write(place + "/load_all.gd", LOAD_ALL)
	var start := Time.get_ticks_msec()
	var first := _godot(["--import"])
	if ENGINE in first:                    # Godot's own threads got in each other's way: a file is missing after it. A second import has to be clean
		print("NOTE: %s: the engine stumbled over its threads, imported once more" % kit)
		first = _godot(["--import"])
	check(_clean(first), "%s: imports in an empty project with %s" % [kit, with_needs(kit)])
	var loaded := _godot(["-s", "load_all.gd"])
	var scripts := _files(place + "/kit", ".gd").size()
	check(_clean(loaded) and "LOADED %d\n" % scripts in loaded, "%s: every one of %d scripts loads" % [kit, scripts])
	var bad: Array[String] = []
	var run_ := 0
	for path in _files(place + "/kit/" + kit, ".gd"):
		var file := path.get_file().get_basename()
		if not file.begins_with("test_") or file == "test_kit" or file in j.get("slow", []):
			continue
		run_ += 1
		var said := _godot(["--fixed-fps", "60", "-s", path.trim_prefix(place + "/")])
		if not _clean(said) or not "\nRESULT: PASS" in said:
			bad.append(file)
			print(said.right(1500))
	check(bad.is_empty(), "%s: its %d fast tests pass there %s (%.0f s)" % [kit, run_, bad, (Time.get_ticks_msec() - start) / 1000.0])
	if j.has("slow"):
		print("NOT CHECKED alone, %s: %s" % [kit, ", ".join(j.slow)])
	_clear(place)


## A kit knows no game, no front page; and what it says it needs it uses.
func _names(kit: String, j: Dictionary) -> void:
	var text := ""
	var wrong: Array[String] = []
	for path in _files(ProjectSettings.globalize_path("res://kit/" + kit), ""):
		if path.get_extension() in ["gd", "gdshader", "tscn", "tres", "json"]:
			var s := FileAccess.get_file_as_string(path)
			text += s
			for word: String in ["games/", "front/", "Launcher"]:
				if word in s:
					wrong.append("%s names %s" % [path.get_file(), word])
	check(wrong.is_empty(), "%s: names no game and no front page %s" % [kit, wrong])
	for n: String in j.get("needs", []):
		var uses := "res://kit/%s/" % n in text or ProjectSettings.get_global_class_list().any(func(c: Dictionary) -> bool:
			return (c.path as String).begins_with("res://kit/%s/" % n) and RegEx.create_from_string("\\b%s\\b" % c["class"]).search(text) != null)
		check(uses, "%s: needs %s and uses it" % [kit, n])
	for file: String in j.get("slow", []):
		check(FileAccess.file_exists("res://kit/%s/tests/%s.gd" % [kit, file]), "%s: the slow test %s is there" % [kit, file])


func _godot(more: Array) -> String:
	var said := []
	var arguments: PackedStringArray = ["--headless", "--path", place]
	arguments.append_array(PackedStringArray(more))
	OS.execute(OS.get_executable_path(), arguments, said, true)
	return "\n" + "".join(said)


## No word of an error, whatever the exit code says.
func _clean(said: String) -> bool:
	for word in BAD:
		if word in said:
			print(said.substr(maxi(said.find(word) - 200, 0), 1200))
			return false
	return true


func _files(dir: String, ending: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(ending):
			out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_files(dir + "/" + d, ending))
	return out


func _copy(from: String, to: String) -> void:
	DirAccess.make_dir_recursive_absolute(to)
	for f in DirAccess.get_files_at(from):
		DirAccess.copy_absolute(from + "/" + f, to + "/" + f)
	for d in DirAccess.get_directories_at(from):
		_copy(from + "/" + d, to + "/" + d)


func _write(path: String, text: String) -> void:
	FileAccess.open(path, FileAccess.WRITE).store_string(text)


func _clear(dir: String) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	d.include_hidden = true
	for f in d.get_files():
		d.remove(f)
	for sub in d.get_directories():
		_clear(dir + "/" + sub)
	DirAccess.remove_absolute(dir)
