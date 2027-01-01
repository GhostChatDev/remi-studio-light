extends TestKit
## tools/fetch.gd without the net: what is fetched is kept only when it is the very same that was looked at.

var fetch: GDScript = load(ProjectSettings.globalize_path("res://").path_join("../tools/fetch.gd").simplify_path())
var temp: DirAccess = DirAccess.create_temp("shelf_fetch")
var box: String = temp.get_current_dir()


func run() -> void:
	_store("src/Lamp-1/addons/lamp/lamp.gd", "extends Node\n")
	_store("src/Lamp-1/addons/lamp/.hidden", "dot\n")
	_store("src/Lamp-1/addons/lamp/tests/t.gd", "extends Node\n")
	_store("src/Lamp-1/LICENSE", "MIT License\n")
	_store("src/Lamp-1/huge.txt", "not wanted\n")
	check(OS.execute("tar", ["-czf", box + "/lamp.tgz", "-C", box + "/src", "Lamp-1"]) == 0, "an archive as GitHub makes them")
	var zip := ZIPPacker.new()
	zip.open(box + "/lamp.zip")
	for file: String in ["addons/lamp/lamp.gd", "addons/lamp/.hidden", "addons/lamp/tests/t.gd", "LICENSE", "../out.txt"]:
		zip.start_file(file)
		zip.write_file(FileAccess.get_file_as_bytes(box + "/src/Lamp-1/" + file) if not file.begins_with("..") else "bad".to_utf8_buffer())
		zip.close_file()
	zip.close()
	_store("right/addons/lamp/lamp.gd", "extends Node\n")
	_store("right/addons/lamp/.hidden", "dot\n")
	_store("right/addons/lamp/LICENSE", "MIT License\n")
	var sum: String = fetch.sum(box + "/right")
	var item := {"name": "lamp", "url": "file://" + box + "/lamp.tgz", "sum": sum, "take": [["addons/lamp", "addons/lamp"], ["LICENSE", "addons/lamp/LICENSE"]], "drop": ["addons/lamp/tests"]}
	var one: RefCounted = fetch.new(item, box + "/cache")
	check(one.get_it() and one.why == "" and fetch.files(one.folder) == ["addons/lamp/.hidden", "addons/lamp/LICENSE", "addons/lamp/lamp.gd"], "it comes, with its licence, without what is not wanted")
	DirAccess.rename_absolute(box + "/lamp.tgz", box + "/away.tgz")
	check(fetch.new(item, box + "/cache").get_it(), "a second time it needs no net")
	_store("cache/%s/addons/lamp/lamp.gd" % one.folder.get_file(), "extends Node2D\n")
	one = fetch.new(item, box + "/cache")
	check(not one.get_it() and "download failed" in one.why, "a changed one in the cache does not count: " + one.why.left(40))
	DirAccess.rename_absolute(box + "/away.tgz", box + "/lamp.tgz")
	check(one.get_it() and FileAccess.get_file_as_string(one.folder + "/addons/lamp/lamp.gd") == "extends Node\n", "and is fetched anew")
	item.url = "file://" + box + "/lamp.zip"
	check(fetch.new(item, box + "/zip").get_it() and not FileAccess.file_exists(box.get_base_dir() + "/out.txt"), "a zip too, and nothing gets out of its folder")
	var other: Dictionary = item.merged({"sum": "0".repeat(64)}, true)
	one = fetch.new(other, box + "/bad")
	check(not one.get_it() and "not the files" in one.why and not DirAccess.dir_exists_absolute(one.folder), "other files than those that were looked at are not kept")
	one = fetch.new(item.merged({"take": [["addons/none", "addons/none"]], "sum": "1".repeat(64)}, true), box + "/none")
	check(not one.get_it() and "addons/none is not in" in one.why, "a folder that is gone is said")

	_mends(item)


## What we change in an add-on: only words that stand there just once, written down beside the licence, and all of it in the sum.
func _mends(item: Dictionary) -> void:
	var mended: Dictionary = item.merged({"name": "lamp2", "folder": "lamp", "mend": [["addons/lamp/lamp.gd", "extends Node\n", "extends Node2D\n"], ["addons/lamp/fonts/OFL.txt", "", "the font licence\n"]], "sum": "2".repeat(64)}, true)
	var one: RefCounted = fetch.new(mended, box + "/mend")
	check(not one.get_it() and "not the files" in one.why, "a mended one needs its own sum")
	mended.sum = one.why.get_slice("their sum is ", 1).left(64)
	one = fetch.new(mended, box + "/mend")
	check(one.get_it() and FileAccess.get_file_as_string(one.folder + "/addons/lamp/lamp.gd") == "extends Node2D\n", "our change is in it")
	check(FileAccess.get_file_as_string(one.folder + "/addons/lamp/fonts/OFL.txt") == "the font licence\n", "a text that the maker forgot is laid beside")
	var said := FileAccess.get_file_as_string(one.folder + "/addons/lamp/CHANGED.md")
	check("lamp.gd" in said and "extends Node2D" in said and "OFL.txt" in said and item.url in said, "and both are written down")
	for wrong: Array in [["addons/lamp/lamp.gd", "extends Button", "x"], ["addons/lamp/lamp.gd", "e", "x"], ["addons/lamp/lamp.gd", "", "x"]]:
		one = fetch.new(mended.merged({"mend": [wrong]}, true), box + "/wrong")
		check(not one.get_it() and "not as it was looked at" in one.why, "words that are not there just once are not changed: '%s'" % wrong[1])
	_store("keep/me.txt", "mine\n")
	for more: Dictionary in [{"drop": ["../../keep"]}, {"mend": [["../../keep/me.txt", "mine", "x"]]}, {"take": [["LICENSE", "../../../keep/me.txt"]]}, {"name": "../../keep"}, {"drop": [box + "/keep"]}]:
		one = fetch.new(item.merged(more, true), box + "/out")
		check(not one.get_it() and "not inside" in one.why, "nothing outside is touched: %s" % more.keys()[0])
	check(FileAccess.get_file_as_string(box + "/keep/me.txt") == "mine\n", "what lies beside is still there")


func _store(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(box.path_join(path).get_base_dir())
	var file := FileAccess.open(box.path_join(path), FileAccess.WRITE)
	file.store_string(text)
