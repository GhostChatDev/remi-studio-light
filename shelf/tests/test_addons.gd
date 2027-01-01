extends TestKit
## The add-ons on the shelf are what they say: byte for byte the code of their makers but for the lines that are written down, with their licences,
## without what we may not carry, and hidden from this project, so that nothing is imported twice.

const FIELDS: Array[String] = ["name", "says", "when", "not", "ours", "look", "licence", "credit", "from", "tag", "commit", "folder", "project", "plugin", "plugin_on", "added", "changed", "mind", "use", "count", "size_kb"]
const MAY_BE_EMPTY: Array[String] = ["project", "added", "changed"]
const MOST_KB: int = 1500


func run() -> void:
	var items: Array = ShfTables.read()["items"].filter(func(item: Dictionary) -> bool: return item.kind == "addon")
	var names := items.map(func(item: Dictionary) -> String: return item.name)
	names.sort()
	check(names == Array(DirAccess.get_directories_at(ShfTables.ADDONS)), "every folder has its entry, every entry its folder")
	check(FileAccess.file_exists(ShfTables.ADDONS + ".gdignore") and not "res://addons/" in FileAccess.get_file_as_string("res://.godot/global_script_class_cache.cfg"), "this project does not import them: none of their classes is known here")
	check("* -text" in FileAccess.get_file_as_string(ShfTables.ADDONS + ".gitattributes"), "git leaves their line ends alone")
	for item: Dictionary in items:
		var wrong: Array[String] = []
		for field in FIELDS:
			if not item.has(field) or (str(item[field]) in ["", "[]", "{}"] and not field in MAY_BE_EMPTY):
				wrong.append("no " + field)
		if wrong.is_empty():
			wrong = _whole(item) + _original(item) + _ours(item)
		check(wrong.is_empty(), "%s: %d files at %s%s" % [item.name, item.get("count", 0), str(item.get("commit", "")).left(8), "" if wrong.is_empty() else ": " + ", ".join(wrong)])


func _whole(item: Dictionary) -> Array[String]:
	var wrong: Array[String] = []
	var home: String = ShfTables.ADDONS + item.name + "/"
	var words: Array[String] = ["Permission is hereby granted, free of charge", "SIL OPEN FONT LICENSE Version 1.1"]      # the first is the MIT licence of the code, the second that of its fonts
	for i in item.credit.size():
		if not words[i] in FileAccess.get_file_as_string(home + "addons/%s/%s" % [item.folder, item.credit[i][1]]):
			wrong.append("%s does not hold the licence" % item.credit[i][1])
	if not item.licence.begins_with("MIT") or ("OFL-1.1" in item.licence) != (item.credit.size() == 2) or (item.credit.size() == 1 and ShfTables.addon_files(item).any(func(file: String) -> bool: return file.get_extension() in ["ttf", "otf", "woff2"])):
		wrong.append("a licence is not named")
	if DirAccess.get_directories_at(home + "addons") != PackedStringArray([item.folder]):
		wrong.append("addons/ must hold %s alone" % item.folder)
	if int(item.count) != ShfTables.addon_files(item).size() or int(item.size_kb) != ShfTables.addon_weight(item) or item.size_kb > MOST_KB:
		wrong.append("count or size_kb is old (godot --headless --path shelf -s tools/tables.gd) or it is too heavy")
	if RegEx.create_from_string("^[0-9a-f]{40}$").search(item.commit) == null or not "%s at %s" % [item.from, item.commit] in FileAccess.get_file_as_string(home + "SHA256SUMS"):
		wrong.append("the checksums are not from this commit")
	if not FileAccess.file_exists("res://" + item.look) or not '"%s"' % item.name in FileAccess.get_file_as_string("res://tools/addon_photo.gd"):
		wrong.append("%s does not show it" % item.look)
	if not FileAccess.file_exists(home + (item.plugin as String).trim_prefix("res://")):
		wrong.append("no plugin.cfg at " + item.plugin)
	for file in ShfTables.addon_files(item):
		if file.get_extension() in ["cs", "dll", "so", "dylib", "exe", "zip"]:
			wrong.append(file + " may not come along")
		if file.get_extension() == "svg" and RegEx.create_from_string("(?i)font ?awesome|commercial").search(FileAccess.get_file_as_string(home + file)) != null:
			wrong.append(file + " is under a paid licence")
	return wrong


## SHA256SUMS was made from the clone; here every file is compared with it. A file we changed must be the original again when our words are taken back.
func _original(item: Dictionary) -> Array[String]:
	var wrong: Array[String] = []
	var home: String = ShfTables.ADDONS + item.name + "/"
	var sums := {}
	for line in FileAccess.get_file_as_string(home + "SHA256SUMS").split("\n", false):
		if not line.begins_with("#"):
			sums[line.substr(66)] = line.left(64)
	var changes := {}
	for change: Dictionary in item.changed:
		changes[change.file] = change
	for file in ShfTables.addon_files(item):
		if file in item.added:
			continue
		if not sums.has(file):
			wrong.append(file + " is not from its maker")
			continue
		var bytes := FileAccess.get_file_as_bytes(home + file)
		if changes.has(file):
			var lines := bytes.get_string_from_utf8().split("\n")
			if lines[changes[file].line - 1].strip_edges() != changes[file].ours:
				wrong.append("%s line %d is not as written down" % [file, changes[file].line])
			lines[changes[file].line - 1] = lines[changes[file].line - 1].replace(changes[file].ours, changes[file].theirs)
			bytes = "\n".join(lines).to_utf8_buffer()
		if _sha(bytes) != sums[file]:
			wrong.append(file + " was changed")
		sums.erase(file)
	for file: String in sums:
		wrong.append(file + " is missing")
	return wrong


static func _sha(bytes: PackedByteArray) -> String:
	var sum := HashingContext.new()
	sum.start(HashingContext.HASH_SHA256)
	sum.update(bytes)
	return sum.finish().hex_encode()


## Beside it: a start file, a test, and lines that name only what comes along.
func _ours(item: Dictionary) -> Array[String]:
	var wrong: Array[String] = []
	var home: String = ShfTables.ADDONS + item.name + "/"
	if not FileAccess.file_exists(home + "tests/test_%s.gd" % item.name):
		wrong.append("no tests/test_%s.gd" % item.name)
	if DirAccess.get_files_at(home + "game/" + item.name).is_empty():
		wrong.append("no start file in game/" + item.name)
	for file in ShfTables.below(ShfTables.ADDONS + item.name):
		if file.get_extension() == "gd" and not file.begins_with("addons/") and "\nclass_name" in "\n" + FileAccess.get_file_as_string(home + file):
			wrong.append(file + " takes a class name of the game")
	var text := JSON.stringify([item.use, item.project])
	for found in RegEx.create_from_string("res://((?:addons|game|tests)/%s[\\w./]*)" % ["(?:%s|%s)/" % [item.folder, item.name]]).search_all(text):
		if not FileAccess.file_exists(home + found.get_string(1)):
			wrong.append("names %s, which is not here" % found.get_string(1))
	return wrong
