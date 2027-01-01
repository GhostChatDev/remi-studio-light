extends RefCounted
## The shelf of checked outside art and add-ons (shelf/shelf.json), for tools/studio.gd:
##   godot --headless -s tools/studio.gd -- shelf [words]                lists the items with all these words in name, kind or text; one name shows how to use it
##   godot --headless -s tools/studio.gd -- add <item> [game folder]     copies an item and what it needs into art/shelf/ of the game, with its licence and its credit line
##                                                                       an add-on goes into addons/ and gets its lines in project.godot (tools/addon.gd);
##                                                                       one that is "fetched" comes over the net first and must be the very same that was tried (tools/fetch.gd)
## The licences ask for one thing: that their text goes out with the game. `add` writes all of them into THIRD-PARTY.txt and sees that every export takes it along.
## Both also work inside a game made by the studio.

## A body in a 2D game: a whole script. %s is its file and its name.
const PIXELS: Array[String] = [
	"extends SceneTree",
	"func _initialize() -> void: _bake.call_deferred()",
	"func _bake() -> void:",
	"	var body := ShfBody.make(load(\"res://art/shelf/%s\"))                  # then hold() and shape() as above",
	"	var clips := {\"Idle\": {\"loop\": 6}, \"Running_A\": {\"loop\": 8}, \"1H_Melee_Attack_Chop\": {\"startup\": 3, \"active\": 1, \"recovery\": 3}}",
	"	SprBake.save(await SprBake.sheet(self, body, body.snap, {\"height_px\": 40, \"body_m\": 2.2, \"clips\": clips}), \"res://art/%s\")",
	"	quit()",
]

const NOTICES: String = "THIRD-PARTY.txt"
const HEAD: String = "This game holds work of others. Here is who made what, each with the whole text of its licence.\nThis file must go out with the game: see include_filter in export_presets.cfg.\n"

var studio: String


func run(a_studio: String, words: Array, here: String) -> int:
	studio = a_studio
	if words[0] == "shelf":
		return _list(words.slice(1))
	if words.size() == 2:
		return _add(words[1], here)
	if words.size() == 3:
		return _add(words[1], (words[2] if (words[2] as String).is_absolute_path() else here.path_join(words[2])).simplify_path())
	return _no("say what to add: add <item> [game folder]. `shelf` lists the items")


func _items() -> Array:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(studio.path_join("shelf/shelf.json")))
	return data["items"] if data is Dictionary else []


func _find(name: String) -> Dictionary:
	for item: Dictionary in _items():
		if (item.name as String).to_lower() == name.to_lower():
			return item
	return {}


func _list(words: Array) -> int:
	if words.size() == 1 and not _find(words[0]).is_empty():
		_show(_find(words[0]))
		return 0
	var found := _items().filter(func(item: Dictionary) -> bool:
		var text := " ".join([item.name, item.kind, item.says, item.when]).to_lower()
		return words.all(func(word: String) -> bool: return word.to_lower() in text))
	if found.is_empty():
		return _no("nothing on the shelf has the words: %s. `shelf` alone lists everything" % " ".join(words))
	for item: Dictionary in found:
		print("%-18s %-8s %8s  %s" % [item.name, item.kind, "%d kB" % item.size_kb if item.has("size_kb") else "", item.says])
	print("\nshelf <name> shows how to use one, add <name> [game folder] puts it into a game")
	return 0


func _show(item: Dictionary) -> void:
	print("%s (%s)\n  %s\n  For: %s\n  Licence: %s, https://github.com/%s at %s" % [item.name, item.kind, item.says, item.when, item.licence, item.from, item.get("tag", item.commit)])
	if item.kind == "listed":
		print("  Commit: %s\n  It is not carried here. %s" % [item.commit, item.note])
		return
	if item.kind == "fetched":
		print("  Not carried here: `add` fetches %d kB and keeps it only when it is the very same that we tried in Godot 4.7.2\n  In a web game: %s\n  Credit: %s\n  Lives in: res://addons/%s" % [item.size_kb, "yes" if item.web else "no", "; ".join(item.credit.map(func(line: Array) -> String: return line[0])), item.folder])
		if item.plugin != "":
			print("  In the Godot editor: %s, Project Settings, Plugins" % ("switched on" if item.plugin_on else "off, switch it on in"))
		for trap: String in item.mind:
			print("  Mind: " + trap)
		print("  Use:\n    " + "\n    ".join(item.use))
		return
	if item.kind == "addon":
		print("  Not for: %s\n  Beside our kits: %s\n  See it: %s\n  Credit: %s\n  Lives in: res://addons/%s (%d files, %d kB)" % [item.not, item.ours, studio.path_join("shelf").path_join(item.look), "; ".join(item.credit.map(func(line: Array) -> String: return line[0])), item.folder, item.count, item.size_kb])
		if not item.plugin_on and item.plugin != "":
			print("  Only for a person who works in the Godot editor, off: Project Settings, Plugins, %s" % item.plugin)
		for trap: String in item.mind:
			print("  Mind: " + trap)
		print("  Use:\n    " + "\n    ".join(item.use))
		return
	print("  See it: %s\n  Credit: %s\n  Files: %s (%d kB)%s\n  Use:" % [studio.path_join("shelf").path_join(item.look), item.credit, ", ".join(item.files), item.size_kb, "" if item.needs.is_empty() else ". Comes with: " + ", ".join(item.needs)])
	for line: String in item.use:
		print("    " + line)
	if item.kind == "body":
		print("  Mind: in 3D nothing is seen without a Camera3D and a light in the scene")
		print("  In a 2D game: bake it to pixels once. Copy %s to kit/sprite, save these lines as tools/bake_%s.gd, and run it on a machine with a screen\n  (Linux without one: xvfb-run -a in front): godot --rendering-driver opengl3 --audio-driver Dummy -s tools/bake_%s.gd" % [studio.path_join("proof/arcade/kit/sprite"), item.name, item.name])
		print("    " + "\n    ".join(PIXELS) % ["%s/%s" % [item.name, item.files.filter(func(file: String) -> bool: return file.ends_with(".glb"))[0]], item.name])
		print("  Then import and play it: SprSheet.open(\"res://art/%s\").show_on(sprite, \"Running_A\", \"loop\", t)      t runs from 0 to 1, a Sprite2D stands at the feet" % item.name)


func _add(name: String, game: String) -> int:
	var item := _find(name)
	if item.is_empty():
		return _no("there is no '%s' on the shelf.%s `shelf` lists everything" % [name, _near(name)])
	if item.kind == "listed":
		return _no("%s is only named here, not carried: https://github.com/%s, %s. %s" % [item.name, item.from, item.tag, item.note])
	if not FileAccess.file_exists(game.path_join("project.godot")):
		return _no("%s is no Godot project. Say which game: add %s ../my-game" % [game, item.name])
	if item.kind in ["addon", "fetched"]:
		return _add_addon(item, game)
	if DirAccess.dir_exists_absolute(game.path_join("art/shelf").path_join(item.name)):
		return _no("%s is there already: art/shelf/%s. To get it fresh, delete that folder first" % [item.name, item.name])
	var open: Array = [item.name]
	var came: Array[String] = []
	while not open.is_empty():
		var one := _find(open.pop_front())
		var to := game.path_join("art/shelf").path_join(one.name)
		if DirAccess.dir_exists_absolute(to):
			continue
		_copy(studio.path_join("shelf/art/shelf").path_join(one.name), to)
		_credit(game, one.from, one.credit, "art/shelf/%s/LICENSE.txt" % one.name)
		came.append(one.name)
		open.append_array(one.needs)
	print("added %s in %s/art/shelf, thanks written into CREDITS.md, licences into %s" % [" and ".join(came), game, NOTICES])
	return _import(game, item)


func _add_addon(item: Dictionary, game: String) -> int:
	if ([item.name, item.folder] + item.get("take", []).map(func(pair: Array) -> String: return pair[1])).any(func(way: String) -> bool: return ".." in way):
		return _no("%s would lay files where they are not inside the addons of a game" % item.name)
	var from := studio.path_join("shelf/addons").path_join(item.name)
	if item.kind == "fetched":
		var fetch: RefCounted = load(studio.path_join("tools/fetch.gd")).new(item)
		if DirAccess.dir_exists_absolute(game.path_join("addons").path_join(item.folder)):
			return _no("%s is there already: addons/%s. To get it fresh, delete that folder first" % [item.name, item.folder])
		if not fetch.get_it():
			return _no(fetch.why)
		from = fetch.folder
	var addon: RefCounted = load(studio.path_join("tools/addon.gd")).new(from, game, item)
	if addon.why_not() != "":
		return _no(addon.why_not())
	addon.put()
	for line: String in addon.told:
		print(line)
	for line: Array in item.credit:                    # [thanks, the file of the licence]
		_credit(game, item.from, line[0], ("addons/%s/%s" % [item.folder, line[1]]).simplify_path())
	if item.kind == "fetched" and not item.web and 'platform="Web"' in _text(game.path_join("export_presets.cfg")):
		print("NOTE   this game has an export for the browser, and %s is not for that: see Mind" % item.name)
	print("added %s in %s/addons/%s, thanks written into CREDITS.md, licences into %s" % [item.name, game, item.folder, NOTICES])
	return _import(game, item)


## Godot reads the new files once; then the lines that show how to go on.
func _import(game: String, item: Dictionary) -> int:
	_ship(game)
	var out: Array = []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "--import"], out, true)
	var bad := RegEx.create_from_string("(?m)^.*(SCRIPT ERROR|SHADER ERROR|Parse Error|^ERROR).*(\\n +at: .*)?").search_all(out[0])
	var late := RegEx.create_from_string("resources still in use at exit|were leaked at exit")      # what an editor part forgets when Godot closes harms no game
	bad = bad.filter(func(line: RegExMatch) -> bool: return late.search(line.get_string()) == null)
	for line: RegExMatch in bad.slice(0, 8):
		print("RED   " + line.get_string())
	var web := studio.path_join("tools/web/web.gd")                               # the small web engine of a 2D game has no 3D in it
	if FileAccess.file_exists(web) and not load(web).new().faults(game).is_empty():
		load(web).new().run(studio, game, ["web", "small"])
	_show(item)
	return mini(bad.size(), 1)


## One line for the maker, once, in CREDITS.md for people, and the whole licence, once, in THIRD-PARTY.txt for every copy of the game.
func _credit(game: String, from: String, credit: String, licence: String) -> void:
	_notice(game.path_join(NOTICES), "==== %s. https://github.com/%s\n" % [credit, from], FileAccess.get_file_as_string(game.path_join(licence)).replace("\r\n", "\n").strip_edges())
	var path := game.path_join("CREDITS.md")
	var text := FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else "# Credits\n\n"
	if credit in text:
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text.trim_suffix("\n") + "\n- %s. From https://github.com/%s, licence in %s\n" % [credit, from, licence])


## Work under a licence that is there already gets its line above that text.
func _notice(path: String, line: String, licence: String) -> void:
	var text := FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else HEAD
	if line in text:
		return
	var at := text.find("\n" + licence + "\n")
	text = text.insert(at, line) if at >= 0 else text + "\n\n%s\n%s\n" % [line, licence]
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)


## Every export takes the licences along.
func _ship(game: String) -> void:
	var path := game.path_join("export_presets.cfg")
	if not FileAccess.file_exists(path):
		print("NOTE   this game has no export preset yet. When you make one: %s must be in its include filter, the licences ask for it" % NOTICES)
		return
	var before := FileAccess.get_file_as_string(path)
	var text := with_notices(before)
	if text != before:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(text)
		print("wrote  export_presets.cfg include_filter: %s, the licences ask for it" % NOTICES)
	for preset in without_notices(text):
		print("NOTE   the export \"%s\" leaves %s out (exclude_filter), but the licences ask that it goes along. Mend that filter" % [preset, NOTICES])


## export_presets.cfg in which each preset includes THIRD-PARTY.txt.
static func with_notices(presets: String) -> String:
	var lines := presets.split("\n")
	for i in lines.size():
		if lines[i].begins_with("include_filter=") and not _takes(lines[i]):
			var has := lines[i].get_slice("\"", 1)
			lines[i] = lines[i].replace("\"%s\"" % has, "\"%s\"" % (NOTICES if has.strip_edges() == "" else has + "," + NOTICES))
	return "\n".join(lines)


## The names of the presets whose exclude_filter throws it out again.
static func without_notices(presets: String) -> Array[String]:
	var out: Array[String] = []
	var name := ""
	for line in presets.split("\n"):
		if line.begins_with("name="):
			name = line.get_slice("\"", 1)
		elif line.begins_with("exclude_filter=") and _takes(line):
			out.append(name)
	return out


static func _takes(line: String) -> bool:
	return Array(line.get_slice("\"", 1).split(",")).any(func(one: String) -> bool: return NOTICES.matchn(one.strip_edges()) or ("res://" + NOTICES).matchn(one.strip_edges()))


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""


func _copy(from: String, to: String) -> void:
	DirAccess.make_dir_recursive_absolute(to)
	for file in DirAccess.get_files_at(from):
		DirAccess.copy_absolute(from.path_join(file), to.path_join(file))


## Names that look like the word, else items that speak of it.
func _near(name: String) -> String:
	var alike := _items().filter(func(item: Dictionary) -> bool: return name.to_lower() in " ".join([item.name, item.says]).to_lower() or (item.name as String).similarity(name.to_lower()) > 0.45)
	alike.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a.name as String).similarity(name) > (b.name as String).similarity(name))
	return " Did you mean %s?" % ", ".join(alike.slice(0, 3).map(func(item: Dictionary) -> String: return item.name)) if not alike.is_empty() else ""


func _no(why: String) -> int:
	print("REFUSED: " + why)
	return 1
