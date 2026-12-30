class_name MonSave
extends RefCounted
## Writes a whole game (one dictionary) to a file with a check number, and keeps the one before as a second copy.
## A damaged file is noticed and the second copy is used instead.

const VERSION: int = 1


static func write(path: String, state: Dictionary) -> bool:
	if not read_one(path).is_empty():
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(second(path)))
	var body := JSON.stringify(state)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"version": VERSION, "check": check_number(body), "body": Marshalls.utf8_to_base64(body)}))   # plain letters only, so a damaged byte cannot break the reader
	file.close()
	return not read_one(path).is_empty()


## {"state": Dictionary, "from": "file" | "second"}, or {} when there is nothing good to load.
static func read(path: String) -> Dictionary:
	var state := read_one(path)
	if not state.is_empty():
		return {"state": state, "from": "file"}
	state = read_one(second(path))
	return {} if state.is_empty() else {"state": state, "from": "second"}


static func read_one(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var outer := JSON.new()   # an own reader: broken text is expected here and is no engine error
	if outer.parse(FileAccess.get_file_as_bytes(path).get_string_from_ascii()) != OK or not outer.data is Dictionary:
		return {}
	var d: Dictionary = outer.data
	if int(d.get("version", 0)) != VERSION or not d.get("body") is String \
			or not d.get("check") is float:
		return {}
	var body := Marshalls.base64_to_utf8(d.body)
	if int(d.check) != check_number(body):
		return {}
	var inner := JSON.new()
	return inner.data if inner.parse(body) == OK and inner.data is Dictionary else {}


static func second(path: String) -> String:
	return path + ".second"


## FNV-1a, 32 bits: one changed letter gives another number.
static func check_number(text: String) -> int:
	var h := 2166136261
	for byte in text.to_utf8_buffer():
		h = ((h ^ byte) * 16777619) & 0xffffffff
	return h


static func remove(path: String) -> void:
	for p: String in [path, second(path)]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
