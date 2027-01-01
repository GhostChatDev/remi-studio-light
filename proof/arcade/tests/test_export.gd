extends TestKit
## The playable builds: every file the games read is let into the pack, tests and tools stay out, and nothing left in needs what is left out.

const CODE: Array[String] = ["gd", "tscn", "gdshader", "gdshaderinc"]
const OWN: Array[String] = ["res"]        # Godot's own files: with export_filter "all_resources" they go in by themselves
const BESIDE: Array[String] = ["uid", "import", "gdignore", "gitignore", "godot", "cfg", "md"]     # not read by a game

var presets: Array[Dictionary] = []


func run() -> void:
	var file := ConfigFile.new()
	check(file.load("res://export_presets.cfg") == OK, "the export presets can be read")
	for part in file.get_sections():
		if file.has_section_key(part, "platform"):
			presets.append({"name": file.get_value(part, "name"), "in": _list(file.get_value(part, "include_filter")), "out": _list(file.get_value(part, "exclude_filter")), "all": file.get_value(part, "export_filter"), "options": part + ".options"})
	check(presets.map(func(p: Dictionary) -> String: return p.name) == ["Web", "Windows", "macOS", "Linux"], "web, windows, macos and linux")
	check(file.get_value(presets[0].options, "variant/thread_support") == false, "the web build needs no threads, so any simple host will do")
	var text := FileAccess.get_file_as_string("res://export_presets.cfg").to_lower()
	check(not RegEx.create_from_string("(password|passphrase|api_key|identity)=\"[^\"]+\"").search(text), "no secret in the presets")

	var all := _files("res://")
	for p in presets:
		_look(p, all)


func _look(p: Dictionary, all: Array[String]) -> void:
	var missing: Array[String] = []
	var kept: Array[String] = []
	var left_out: Array[String] = []
	for path in all:
		if _fits(path, p.out):
			left_out.append(path)
			continue
		kept.append(path)
		var kind := path.get_extension()
		if kind in OWN and p.all == "all_resources":
			continue
		if not kind in CODE and not kind in BESIDE and not FileAccess.file_exists(path + ".import") and not _fits(path, p.in):
			missing.append(path)
	check(missing.is_empty(), "%s: every data file is in the pack %s" % [p.name, missing.slice(0, 5)])
	check(kept.size() > 300 and not kept.any(func(f: String) -> bool: return "/tests/" in f or "/tools/" in f or "/shots/" in f), "%s: tests, tools and pictures of the games stay out" % p.name)

	var names: Array[String] = []            # classes that will not be there
	var named := RegEx.create_from_string("(?m)^class_name (\\w+)")
	for path in left_out:
		if path.ends_with(".gd"):
			var m := named.search(FileAccess.get_file_as_string(path))
			if m != null:
				names.append(m.get_string(1))
	var gone := RegEx.create_from_string("\\b(%s)\\b" % "|".join(names)) if not names.is_empty() else null
	var pointer := RegEx.create_from_string("\"(res://[\\w/.-]+\\.\\w+)\"")
	var wrong: Array[String] = []
	for path in kept:
		if not path.get_extension() in CODE:
			continue
		var lines := FileAccess.get_file_as_string(path).split("\n")
		for line in lines:
			if line.strip_edges().begins_with("#"):
				continue
			for m in pointer.search_all(line):
				if not FileAccess.file_exists(m.get_string(1)) or not m.get_string(1) in kept:
					wrong.append("%s reads %s" % [path, m.get_string(1)])
			if gone != null and gone.search(line.get_slice("##", 0)) != null and not "\"" in line:
				wrong.append("%s: %s" % [path, line.strip_edges()])
	check(wrong.is_empty(), "%s: nothing in the pack needs something outside it %s" % [p.name, wrong.slice(0, 5)])


func _list(words: String) -> Array:
	return Array(words.split(",", false)).map(func(w: String) -> String: return w.strip_edges())


## As the exporter compares: with res:// and without.
func _fits(path: String, filters: Array) -> bool:
	return filters.any(func(f: String) -> bool: return path.matchn(f) or path.trim_prefix("res://").matchn(f))


func _files(folder: String) -> Array[String]:
	var out: Array[String] = []
	if FileAccess.file_exists(folder.path_join(".gdignore")) and folder != "res://":
		return out
	for f in DirAccess.get_files_at(folder):
		out.append(folder.path_join(f))
	for d in DirAccess.get_directories_at(folder):
		if not d.begins_with("."):
			out.append_array(_files(folder.path_join(d)))
	return out
