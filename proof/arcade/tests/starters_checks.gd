extends TestKit
## One starter of the studio: one command makes a whole game of it in a temporary folder, its own tests play that game, and it is ready to be exported.
## Each starter has a file of its own that names it (test_starters_<kind>.gd), and so a time slot of its own: together they take more than one slot.
## test_starters.gd says when a starter has none.

## What people ask for first, in the lines that say so: [file, what stands there, what comes instead]. The tests of a new game must stay green with all of it.
const WISHES: Dictionary = {
	"side-action": [
		["game/data.gd", '"chain": ["cut_1", "cut_2", "cut_3"]', '"chain": ["cut_1", "cut_2", "stab", "cut_3"]'],
		["game/data.gd", '	{"name": "final",', '	{"name": "stab", "clip": "sword_1", "startup": 6, "active": 4, "recovery": 14, "box": Rect2i(0, -80, 104, 80), "weight": "mid", "damage": 3, "stun": 26, "lunge": 2.4, "cancel_hit": {"next": 12}},\n	{"name": "final",'],
		["game/data.gd", '"jump_height": 138.0', '"jump_height": 160.0'],
		["game/data.gd", '"size": Vector2i(34, 72), "hp": 18', '"size": Vector2i(44, 74), "hp": 44'],
		["game/data.gd", 'PICTURE: Vector2i = Vector2i(480, 270)', 'PICTURE: Vector2i = Vector2i(640, 360)'],
	],
	"endless-run": [
		["game/data.gd", '"chain": ["cut_1", "cut_2", "cut_3"]', '"chain": ["cut_1", "cut_3"]'],
		["game/data.gd", '"jump_height": 138.0', '"jump_height": 160.0'],
		["game/data.gd", '"run_speed": 5.75', '"run_speed": 6.5'],
		["game/road.gd", '"foes": 1.0, "boxes": 1.0', '"foes": 2.0, "boxes": 0.0'],
		["game/data.gd", 'PICTURE: Vector2i = Vector2i(640, 360)', 'PICTURE: Vector2i = Vector2i(720, 405)'],
	],
	"run-shoot": [
		["game/data.gd", '"every": 7, "max": 5, "damage": 2', '"every": 9, "max": 4, "damage": 3'],
		["game/data.gd", '"run_speed": 5.75', '"run_speed": 6.25'],
		["game/data.gd", '"jump_height": 138.0', '"jump_height": 150.0'],
		["game/kitchen.gd", '"count": 3, "spread": 56.0', '"count": 2, "spread": 40.0'],
		["game/kitchen.gd", '"hp": 16.0', '"hp": 14.0'],
	],
	"castle": [
		["game/data.gd", '"jump_height": 138.0', '"jump_height": 160.0'],
		["game/data.gd", '"air_jump_height": 110.0', '"air_jump_height": 96.0'],
		["game/data.gd", '"size": Vector2i(34, 72), "hp": 18', '"size": Vector2i(44, 70), "hp": 30'],
		["game/data.gd", '"chain": ["cut_1", "cut_2", "cut_3"]', '"chain": ["cut_1", "cut_3"]'],
		["game/halls.gd", '"speed": 5.4, "steps": 44', '"speed": 6.4, "steps": 38'],
	],
	"adventure": [
		["game/data.gd", '"speed": 5.4', '"speed": 6.4'],
		["game/data.gd", '"jump": 1.75', '"jump": 2.1'],
		["game/data.gd", '"hp": 4, "speed": 2.6', '"hp": 6, "speed": 3.0'],
		["game/data.gd", '"far": 8.2, "high": 27.0', '"far": 10.0, "high": 40.0'],
	],
	"town": [
		["game/data.gd", '"speed": 4.6', '"speed": 5.4'],
		["game/data.gd", '"jump": 1.35', '"jump": 1.8'],
		["game/data.gd", '"far": 13.5, "high": 27.0', '"far": 16.0, "high": 45.0'],
		["game/data.gd", 'DAY: float = 2.6', 'DAY: float = 3.4'],
	],
	"sneak-shoot": [
		["game/data.gd", '"hp": 100.0, "speed": 4.0', '"hp": 120.0, "speed": 4.6'],
		["game/data.gd", '"shots": 6, "reload": 1.2', '"shots": 8, "reload": 1.0'],
		["game/data.gd", '"skink": {"hp": 75.0', '"skink": {"hp": 90.0'],
		["game/data.gd", '"high": 16.6, "back": 10.4', '"high": 20.0, "back": 12.0'],
	],
	"jazz": [
		["game/data.gd", '"jump_height": 138.0', '"jump_height": 160.0'],
		["game/data.gd", '"run_speed": 5.75', '"run_speed": 6.25'],
		["game/data.gd", 'PICTURE: Vector2i = Vector2i(480, 270)', 'PICTURE: Vector2i = Vector2i(640, 360)'],
		["game/boss.gd", 'const OPEN: float = 3.0', 'const OPEN: float = 2.5'],
		["game/boss.gd", 'const HP: int = 240', 'const HP: int = 280'],
	],
	"blank": [
		["game/data.gd", 'SIZE := Vector2i(12, 7)', 'SIZE := Vector2i(10, 8)'],
		["game/data.gd", 'LIGHTS: int = 5', 'LIGHTS: int = 7'],
		["game/data.gd", 'STONES: int = 9', 'STONES: int = 14'],
		["game/data.gd", 'STEPS: int = 60', 'STEPS: int = 80'],
	],
	"platform": [
		["game/data.gd", '"run_speed": 2.4', '"run_speed": 3.0'],
		["game/data.gd", '"jump_height": 62.0', '"jump_height": 70.0'],
		["game/data.gd", '"#.P...^..###...D.G.#"', '"#.P..^^..###...D.G.#"'],
		["game/data.gd", '"size": Vector2i(14, 30)', '"size": Vector2i(16, 34)'],
	],
	"duel": [
		["game/bout.gd", 'const RIVAL: int = 2', 'const RIVAL: int = 3'],
		["game/bout.gd", '"rounds_to_win": 2', '"rounds_to_win": 1'],
		["game/bout.gd", '"walk_f": 38', '"walk_f": 44'],
		["game/bout.gd", '"round_steps": 60 * 60', '"round_steps": 60 * 45'],
	],
}


## The same one at a time: each number alone, and the bot still wins. Red here means that the bot, not the game, can not live with a small change.
const ALONE: Dictionary = {
	"duel": [["game/bout.gd", '"id": "hero", "name": "Hero", "hp": 1000', '"id": "hero", "name": "Hero", "hp": 860'], ["game/bout.gd", '"id": "rival", "name": "Rival", "hp": 1000', '"id": "rival", "name": "Rival", "hp": 1200'], ["game/bout.gd", '"walk_f": 33', '"walk_f": 40']],
	"castle": [["game/data.gd", '"jump_height": 138.0', '"jump_height": 128.0'], ["game/data.gd", '"run_speed": 5.75', '"run_speed": 6.0'], ["game/data.gd", '"hp": 18', '"hp": 24'], ["game/halls.gd", '"foes": 1.0', '"foes": 1.25']],
}


const YARD: float = 1.02                   # seconds of tests/yardstick.gd on a usual machine
const FIGHT_COST: float = 195.0            # of a step of a duel, see fight_cost.gd: it is 155, and one and a half times that has to be red

var starter: String = ""                   # the folder in starters/


func run() -> void:
	var kind := starter
	var home := ProjectSettings.globalize_path("res://").path_join("../..").simplify_path()
	var box := DirAccess.create_temp("starters_test")
	var game := box.get_current_dir().path_join(kind)
	var busy := _crowd()
	var yard := _yard()
	var before := _work()
	var from := Time.get_ticks_msec()
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", home, "-s", "tools/studio.gd", "--", "new", kind, game, "Moss Lantern"], out, true)
	var made := (Time.get_ticks_msec() - from) / 1000.0
	check(code == 0 and "can be played" in out[0], "%s: one command, ready to be played after %.0f s%s" % [kind, made, "" if code == 0 else "\n" + out[0]])
	out.clear()
	code = OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "-s", "tools/studio.gd", "--", "check"], out, true)
	var seconds := (Time.get_ticks_msec() - from) / 1000.0
	if code != 0:
		print(out[0])
		_says_what_is_red(out[0])
	check(code == 0 and "CHECK: PASS" in out[0], "%s: everything green after %.0f s" % [kind, seconds])
	var share := _share(before, _work())
	yard = minf(yard, _yard())             # the better one: a hiccup only makes it longer
	var most := 60.0 * yard / YARD         # seconds that a minute of a usual machine takes on this one, now
	print("MEASURED: %s: %.0f s of at most %.0f. A fixed piece of work took %.2f s here, %.2f on a usual machine" % [kind, seconds * (share if share > 0.0 else 1.0), most, yard, YARD])
	if share > 0.0:
		check(seconds * share < most and made * share < most * 25.0 / 60.0, "%s: both in less than a minute on a machine of its own: %.0f s (here %.0f s, made in %.0f, with %.0f %% of the work ours)" % [kind, seconds * share, seconds, made, share * 100.0])
	elif busy <= 1.0 or seconds < most:
		check(seconds < most and made < most * 25.0 / 60.0, "%s: both in less than a minute (made in %.0f s, checked in %.0f s)" % [kind, made, seconds - made])
	else:
		print("NOT CHECKED: %s in less than a minute. It took %.0f s, but %.1f programs were waiting for each core before it began" % [kind, seconds, busy])
	check("ok    tests/test_play.gd" in out[0] and "ok    tests/test_rules.gd" in out[0], "%s: a bot played it to the goal, its rules hold" % kind)
	for file: String in ["project.godot", "AGENTS.md", "CLAUDE.md", ".gitignore", "studio.json", "export_presets.cfg", "tools/film.gd", "tools/godot/server.mjs", "tools/godot/cli.mjs", "tools/godot/.gdignore", "tools/pictures/hero.py", "tools/apps/games.mjs", "tools/apps/games/sign.mjs", "tools/apps/games/test-key.pem", "tools/apps/.gdignore", "tools/pictures/.gdignore", ".mcp.json", ".cursor/mcp.json", ".codex/config.toml", "game/data.gd"] + (["game/rules.gd", "game/main.gd"] if kind == "blank" else ["game/room.gd", "tests/bot.gd"] if kind == "platform" else ["art/hero.glb", "art/foe.glb", "game/toon.gd"] if kind == "adventure" else ["art/hero.glb", "game/toon.gd", "game/house.gd", "game/town.json", "tools/plan.gd"] if kind == "town" else ["art/ranger.glb", "art/skink.glb", "game/rules.gd", "tools/sculpt/people.py", "art/OFL.txt"] if kind == "sneak-shoot" else ["game/hero_body.gd", "game/foe_body.gd", "game/place.gd", "art/hero.png", "art/foe.json", "art/place.json"]):
		check(FileAccess.file_exists(game.path_join(file)), "%s: %s" % [kind, file])
	check(FileAccess.get_file_as_string(game.path_join("AGENTS.md")).length() <= 3000, "%s: AGENTS.md has at most 3,000 characters" % kind)
	check("node tools/godot/cli.mjs" in FileAccess.get_file_as_string(game.path_join("AGENTS.md")), "%s: AGENTS.md says how to reach the Godot tools" % kind)
	_own_hero(kind, game)
	_settings(kind, game)
	_packed(kind, game)
	_clocks(kind, game)
	var number := RegEx.create_from_string("\\b(480|270)\\b")
	for folder: String in ["game", "tools"]:
		for file in DirAccess.get_files_at(game.path_join(folder)):
			check(file == "data.gd" or number.search(FileAccess.get_file_as_string(game.path_join(folder).path_join(file))) == null, "%s: %s/%s asks how large the picture is, instead of knowing it" % [kind, folder, file])
	if kind == "duel":
		_fight_cost(game)
	_alone(kind, game)
	_wishes(kind, game)


## The log of a run shows only its lines that begin with FAIL: what is red in the new game stands there again, so that the reason is seen.
func _says_what_is_red(said: String) -> void:
	var red := false
	var told := 0
	for line in said.split("\n"):
		red = line.begins_with("RED") or red and line.begins_with("       ")
		if red and told < 24:
			print("FAIL: %s:   %s" % [starter, line.strip_edges()])
			told += 1


## A drawing becomes a hero in the game alone, with no studio beside it.
func _own_hero(kind: String, game: String) -> void:
	var out: Array = []
	if OS.execute("python3", ["-c", "import PIL, numpy"], out, true) != 0:
		print("NOT CHECKED: %s: the picture tool in the game, there is no python3 with Pillow and numpy here" % kind)
		return
	out.clear()
	# The path stands in the words: Godot sends them through a shell of its own first, which would read a $1 as its own.
	var code := OS.execute("sh", ["-c", "cd '%s' && python3 tools/pictures/hero.py order --who 'a small beekeeper in yellow wax armour' --out art/hero" % game], out, true)
	check(code == 0 and "=== PICTURE 1" in out[0] and "next: " in out[0] and FileAccess.file_exists(game.path_join("art/hero/raw/order.json")), "%s: hero.py order answers inside the game%s" % [kind, "" if code == 0 else "\n" + out[0]])
	OS.execute("rm", ["-r", game.path_join("art/hero")])


## Programs that want a core, for each core there is, or 0 where Godot can not ask (Windows, macOS). Above 1 the clock tells about them, not about us.
func _crowd() -> float:
	var load_ := FileAccess.open("/proc/loadavg", FileAccess.READ)
	return load_.get_line().to_float() / OS.get_processor_count() if load_ != null else 0.0


## What all cores have worked so far, and what of it was done by programs that this one has started and that are over, in ticks. Empty where Godot can not ask.
func _work() -> PackedFloat64Array:
	var all := FileAccess.open("/proc/stat", FileAccess.READ)
	var own := FileAccess.open("/proc/self/stat", FileAccess.READ)
	if all == null or own == null:
		return []
	var cpu := all.get_line().split(" ", false)            # cpu user nice system idle iowait irq softirq steal
	var mine := own.get_line().get_slice(") ", 1).split(" ", false)      # behind the name: state is 0, utime 11, stime 12, those of the children 13 and 14
	return [cpu[1].to_float() + cpu[2].to_float() + cpu[3].to_float() + cpu[6].to_float() + cpu[7].to_float(), mine[13].to_float() + mine[14].to_float()]


## The whole minute says little about the rules of a duel, most of it goes elsewhere. So a step of it is measured by itself, against fixed work beside it.
func _fight_cost(game: String) -> void:
	var out: Array = []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "-s", ProjectSettings.globalize_path("res://tests/fight_cost.gd")], out)
	var said: String = out[0].get_slice("COST ", 1).get_slice("\n", 0) if "COST " in out[0] else ""
	print("MEASURED: duel: a step costs %s; at most %.0f" % [said, FIGHT_COST])
	check(said.to_float() > 0.0 and said.to_float() < FIGHT_COST, "duel: a step of the fight costs no more than %.0f turns of fixed work: %s" % [FIGHT_COST, said.get_slice(" ", 0)])


## How long a fixed piece of work takes now, done on every core at once like the tests: some machines are half as fast as others, and code is not slower there.
func _yard() -> float:
	var from := Time.get_ticks_usec()
	var before := _work()
	var all: Array[int] = []
	for i in OS.get_processor_count():
		all.append(OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "tests/yardstick.gd"]))
	while all.any(func(id: int) -> bool: return OS.is_process_running(id)):
		OS.delay_msec(5)
	var share := _share(before, _work())      # others had the rest of the machine
	return (Time.get_ticks_usec() - from) / 1000000.0 * (share if share > 0.0 else 1.0)


## Ours of all the work since then, 0 to 1: other tests run beside this one, and a clock on the wall tells about them too. 0: nobody knows.
func _share(from: PackedFloat64Array, to: PackedFloat64Array) -> float:
	return clampf((to[1] - from[1]) / maxf(to[0] - from[0], 1.0), 0.0, 1.0) if from.size() == 2 and to.size() == 2 else 0.0


## The first thing a new game does is run the tests of its kits, beside each other, on a machine that has other work: a limit in parts of a ms must
## know how slow the machine is at that moment, or right code is red.
func _clocks(kind: String, game: String) -> void:
	var loose: Array[String] = []
	for kit in DirAccess.get_directories_at(game.path_join("kit")):
		var tests := DirAccess.open(game.path_join("kit/%s/tests" % kit))
		for file in tests.get_files() if tests != null else PackedStringArray():
			var text := FileAccess.get_file_as_string(tests.get_current_dir().path_join(file))
			if file.get_extension() == "gd" and "get_ticks_usec" in text and not "slower()" in text:
				loose.append(file)
	check(loose.is_empty(), "%s: every test of a kit that counts microseconds asks TestKit.slower() %s" % [kind, loose])


func _settings(kind: String, game: String) -> void:
	var project := ConfigFile.new()
	project.load(game.path_join("project.godot"))
	check(project.get_value("application", "config/name") == "Moss Lantern", "%s: the game has its name" % kind)
	check(project.get_value("rendering", "renderer/rendering_method") == "gl_compatibility" and project.get_value("physics", "common/physics_ticks_per_second") == 60, "%s: Compatibility, 60 steps a second" % kind)
	var presets := ConfigFile.new()
	check(presets.load(game.path_join("export_presets.cfg")) == OK, "%s: export presets" % kind)
	var names: Array = []
	for part in presets.get_sections():
		if presets.has_section_key(part, "platform"):
			names.append(presets.get_value(part, "name"))
			var inside: String = presets.get_value(part, "include_filter")
			var outside: String = presets.get_value(part, "exclude_filter")
			check("*.json" in inside and "*.txt" in inside and "tests/*" in outside and "tools/*" in outside and ".mcp.json,opencode.json" in outside, "%s: %s takes data files along and leaves tests, tools and the settings of AI apps at home" % [kind, names[-1]])
	check(names == ["Web", "Windows", "macOS", "Linux", "Android", "iOS"], "%s: web, Windows, macOS, Linux, Android, iOS" % kind)
	var web: String = presets.get_value("preset.0.options", "custom_template/release")
	check(web.begins_with("res://tools/web/web_") and FileAccess.file_exists(game.path_join(web.trim_prefix("res://"))), "%s: a web page needs no download, its template lies in the game" % kind)
	check(presets.get_value("preset.2.options", "application/bundle_identifier") == "com.example.mosslantern", "%s: a bundle name of its own" % kind)
	check(presets.get_value("preset.4.options", "package/unique_name") == "com.example.mosslantern" and presets.get_value("preset.5.options", "application/bundle_identifier") == "com.example.mosslantern", "%s: the same name on Android and iPhone" % kind)
	check(project.get_value("display", "window/handheld/orientation") == DisplayServer.SCREEN_SENSOR_LANDSCAPE and project.get_value("application", "config/quit_on_go_back") == false, "%s: a phone turns it sideways, and Back does not end it" % kind)


## What a player gets, with the link to the editor switched on as a person may have it: the game, and nothing of the workshop.
func _packed(kind: String, game: String) -> void:
	var project := FileAccess.open(game.path_join("project.godot"), FileAccess.READ_WRITE)
	project.seek_end()
	project.store_string("\n[editor_plugins]\n\nenabled=PackedStringArray(\"res://tools/godot/editor-link/plugin.cfg\")\n")
	project.close()
	var pack := game.path_join("build/all.zip")
	DirAccess.make_dir_recursive_absolute(pack.get_base_dir())
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "--export-pack", "Linux", pack], out, true)
	var zip := ZIPReader.new()
	check(code == 0 and zip.open(pack) == OK and not "ERROR" in out[0], "%s: it can be packed" % kind)
	var files := Array(zip.get_files())
	check("project.binary" in files and files.any(func(f: String) -> bool: return f.begins_with("game/")), "%s: the game is in the pack" % kind)
	var strange := files.filter(func(f: String) -> bool: return f.begins_with("tools/") or f.begins_with("tests/") or f.get_extension() in ["mjs", "toml", "md"] or f.get_file() in [".mcp.json", "mcp.json", "opencode.json", "settings.json"])
	check(strange.is_empty(), "%s: no tools, no tests and no settings of an AI app are in it %s" % [kind, strange])


func _put(file: String, text: String) -> void:
	var to := FileAccess.open(file, FileAccess.WRITE)
	to.store_string(text)
	to.close()                             # or whoever reads it next gets half of it


func _alone(kind: String, game: String) -> void:
	for wish: Array in ALONE.get(kind, []):
		var file := game.path_join(wish[0])
		var text := FileAccess.get_file_as_string(file)
		check(text.count(wish[1]) == 1, "%s: '%s' stands once in %s" % [kind, wish[1], wish[0]])
		_put(file, text.replace(wish[1], wish[2]))
		var out: Array = []
		var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "--fixed-fps", "60", "-s", "tests/test_play.gd"], out, true)
		check(code == 0 and "RESULT: PASS" in out[0], "%s: the bot wins with %s alone%s" % [kind, wish[2], "" if code == 0 else "\n" + "\n".join(Array((out[0] as String).split("\n")).filter(func(l: String) -> bool: return l.begins_with("FAIL") or l.begins_with("the bot")))])
		_put(file, text)


func _wishes(kind: String, game: String) -> void:
	for wish: Array in WISHES.get(kind, []):
		var text := FileAccess.get_file_as_string(game.path_join(wish[0]))
		check(text.count(wish[1]) == 1, "%s: '%s' stands once in %s" % [kind, wish[1], wish[0]])
		var file := FileAccess.open(game.path_join(wish[0]), FileAccess.WRITE)
		file.store_string(text.replace(wish[1], wish[2]))
		file.close()
	var out: Array = []
	if FileAccess.file_exists(game.path_join("game/place.gd")):          # as its first lines say
		for job: Array in [["-s", "kit/stage/tools/stage.gd", "--", "place=res://game/place.gd", "out=res://art/place"], ["--import"]]:
			check(OS.execute(OS.get_executable_path(), ["--headless", "--path", game] + job, out, true) == 0, "%s: the place is baked again" % kind)
		out.clear()
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "-s", "tools/studio.gd", "--", "check", "test_rules", "test_play"], out, true)
	if code != 0:
		print(out[0])
	check(code == 0 and "CHECK: PASS" in out[0], "%s: still green with what people change first (WISHES above)" % kind)
