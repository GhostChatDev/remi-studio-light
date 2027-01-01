extends RefCounted
## Fetches an add-on that the shelf does not carry itself (kind "fetched" in shelf/shelf.json), for tools/shelf.gd: `add <name>` as with every other one.
## The studio stays small, the add-on is still always the very same: its files must have the sum that stands in shelf.json, or nothing of them is kept.
## What came once lies in the machine's cache (remi-tools/addons), laid out as in shelf/addons/<item>/, and is looked at again before each use.

var item: Dictionary
var folder: String                       # addons/<folder> and all of it lie in here afterwards
var why: String = ""                     # why it did not work


func _init(an_item: Dictionary, cache: String = "") -> void:
	item = an_item
	folder = (cache if cache != "" else OS.get_cache_dir().path_join("remi-tools/addons")).path_join("%s-%s" % [item.name, (item.sum as String).left(12)])


## True when the whole and right add-on lies in `folder`.
func get_it() -> bool:
	for way: String in [item.name] + item.take.map(func(pair: Array) -> String: return pair[1]) + item.drop + item.get("mend", []).map(func(change: Array) -> String: return change[0]):
		if ".." in way or way.is_absolute_path():
			return _no("%s is not inside the add-on" % way)
	if sum(folder) == item.sum:
		return true
	var work := DirAccess.create_temp("remi_addon")
	if work == null:
		return _no("no folder for the work could be made")
	var box := work.get_current_dir()
	var archive := box.path_join("archive")
	print("fetching %s from %s" % [item.name, item.url])
	var out: Array = []
	if OS.execute("curl", ["-fsSL", "--retry", "3", "--max-time", "600", "-o", archive, item.url], out, true) != 0:
		return _no("the download failed: %s" % str(out[0]).strip_edges())
	if not _open(archive, box.path_join("all")):
		return _no("the archive could not be opened")
	var made := box.path_join("item")
	for pair: Array in item.take:
		if not _take(box.path_join("all").path_join(pair[0]), made.path_join(pair[1])):
			return _no("%s is not in the archive" % pair[0])
	for one: String in item.drop:
		_remove(made.path_join(one))
	for change: Array in item.get("mend", []):
		if not _mend(made, change):
			return _no("%s is not as it was looked at, so it was not mended" % change[0])
	if sum(made) != item.sum:
		return _no("these are not the files that were looked at (their sum is %s). Nothing was kept; tell us if it stays so" % sum(made))
	_remove(folder)
	_take(made, folder)
	return sum(folder) == item.sum or _no("it could not be kept in %s" % folder)


## One sum for all files below a folder: their paths and what is in them.
static func sum(below: String) -> String:
	var lines: PackedStringArray = []
	for file in files(below):
		lines.append("%s  %s" % [FileAccess.get_sha256(below.path_join(file)), file])
	return "\n".join(lines).sha256_text() if not lines.is_empty() else ""


static func files(below: String, way: String = "") -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(below.path_join(way))
	if dir == null:
		return out
	dir.include_hidden = true
	for file in dir.get_files():
		out.append(way.path_join(file))
	for one in dir.get_directories():
		if not dir.is_link(one):
			out.append_array(files(below, way.path_join(one)))
	out.sort()
	return out


## .zip by Godot itself, .tar.gz by the system's tar. The one folder that GitHub puts around everything falls away.
func _open(archive: String, to: String) -> bool:
	DirAccess.make_dir_recursive_absolute(to)
	if FileAccess.open(archive, FileAccess.READ).get_buffer(2).get_string_from_ascii() == "PK":
		var zip := ZIPReader.new()
		if zip.open(archive) != OK:
			return false
		for name in zip.get_files():
			var path := to.path_join(name).simplify_path()
			if name.ends_with("/") or not path.begins_with(to + "/"):
				continue
			DirAccess.make_dir_recursive_absolute(path.get_base_dir())
			var file := FileAccess.open(path, FileAccess.WRITE)
			if file == null:
				return false
			file.store_buffer(zip.read_file(name))
		return true
	return OS.execute("tar", ["-xzf", archive, "-C", to, "--strip-components=1"]) == 0


func _take(from: String, to: String) -> bool:
	if FileAccess.file_exists(from):
		DirAccess.make_dir_recursive_absolute(to.get_base_dir())
		return DirAccess.copy_absolute(from, to) == OK
	var all := files(from)
	for file in all:
		DirAccess.make_dir_recursive_absolute(to.path_join(file).get_base_dir())
		if DirAccess.copy_absolute(from.path_join(file), to.path_join(file)) != OK:
			return false
	return not all.is_empty()


## One change of ours: [file, the words there, ours]. The words must stand there just once; with "" for them the file is a new one.
## The licences allow it and ask that it is said, so it is written down in CHANGED.md beside the licence.
func _mend(made: String, change: Array) -> bool:
	var path := made.path_join(change[0])
	var text := FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	if text.count(change[1]) != 1 if change[1] != "" else text != "":
		return false
	_write(path, text.replace(change[1], change[2]) if change[1] != "" else change[2])
	var home: String = "addons/%s/" % item.folder
	var list := made.path_join(home + "CHANGED.md")
	var said := FileAccess.get_file_as_string(list) if FileAccess.file_exists(list) else "# Changed by us\n\nThis came from %s. These are our changes, everything else is as it came or was left out:\n\n" % item.url
	_write(list, said + ("- `%s`: `%s` instead of `%s`\n" % [change[0], change[2], change[1]] if change[1] != "" else "- `%s` is new, its text comes from the same maker\n" % change[0]))
	return true


static func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	FileAccess.open(path, FileAccess.WRITE).store_string(text)


static func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	if not DirAccess.dir_exists_absolute(path):
		return
	for file in files(path):
		DirAccess.remove_absolute(path.path_join(file))
	_empty(path)


static func _empty(path: String) -> void:
	for one in DirAccess.get_directories_at(path):
		_empty(path.path_join(one))
	DirAccess.remove_absolute(path)


func _no(text: String) -> bool:
	why = text
	return false
