extends TestKit
## tools/studio.gd, the one command, on a tiny made-up studio in a temporary folder: what it copies, what it refuses, what it calls red.

const KIT_JSON: String = '{"version": "%s", "godot": "4.7", "needs": %s, "says": "made up", "slow": ["test_hours"], "long": ["test_last"]}'
const GOOD: String = "extends SceneTree\n\n\nfunc _initialize() -> void:\n\tprint(\"PASS: \", Low.new().n)\n\tprint(\"RESULT: PASS (1 checks)\")\n\tquit(0)\n"
const BAD: String = "extends Node\n\nvar x: int = \"no number\"\n"

var box: DirAccess                       # goes away with everything in it
var base: String
var said: String = ""                    # what the last command printed


func run() -> void:
	box = DirAccess.create_temp("studio_test")
	base = box.get_current_dir()
	_small_studio()
	check(studio(["list"]) == 0 and "mini" in said and "one line about it" in said, "list names the kinds and says one line about each")
	check(studio([]) == 2 and "new" in said, "without a word it shows how to use it")

	_make()
	_refuse()
	_notes()
	_check()
	_few_files()
	_locked_box()
	_runner()


func _make() -> void:
	check(studio(["new", "mini", "../g ame", "Moss & Iron's"]) == 0 and "can be played, after" in said, "new makes a game and says when it can be played")
	check("ok    import" in said and "ok    read all code" in said, "that is true: it is imported and its code was read")
	check(not "test_mini" in said and "-- check" in said and "minute" in said, "it does not hold anybody up with the tests: it names the command for them and how long they take")
	check(own(["check"]) == 0 and "CHECK: PASS" in said and "test_mini" in said, "and the tests of the new game pass")
	check(FileAccess.file_exists(game("kit/top/top.gd")) and FileAccess.file_exists(game("kit/low/low.gd")), "a kit brings the kit it needs")
	check(not FileAccess.file_exists(game("kit/alone/alone.gd")), "a kit nobody needs stays away")
	check(FileAccess.file_exists(game(".gitignore")) and not FileAccess.file_exists(game("starter.json")), "hidden files come too, the starter's own note does not")
	check(FileAccess.file_exists(game("tools/studio.gd")), "the game has its own copy of the command")
	check(FileAccess.file_exists(game("tools/godot/cli.mjs")) and FileAccess.file_exists(game("tools/godot/editor-link/link.gd")) and FileAccess.file_exists(game("tools/godot/.gdignore")), "and of the Godot tools, closed for Godot itself")
	check(not DirAccess.dir_exists_absolute(game("tools/godot/tests")), "but not their tests")
	check(FileAccess.file_exists(game("tools/pictures/hero.py")) and FileAccess.file_exists(game("tools/pictures/.gdignore")), "and of the picture tools, so a drawing becomes a hero without the studio")
	check(not DirAccess.dir_exists_absolute(game("tools/pictures/tests")) and not DirAccess.dir_exists_absolute(game("tools/pictures/__pycache__")), "without their tests and what Python leaves behind")
	check(FileAccess.file_exists(game(".mcp.json")) and FileAccess.file_exists(game(".codex/config.toml")), "with the settings by which an AI app finds them")
	var project := ConfigFile.new()
	check(project.load(game("project.godot")) == OK and project.get_value("application", "config/name") == "Moss & Iron's", "the name arrives whole")
	var agents := FileAccess.get_file_as_string(game("AGENTS.md"))
	check(agents.begins_with("# Moss & Iron's") and "../studio" in agents and not "{{" in agents, "every blank of the text is filled in, the way to the studio too")
	var facts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(game("studio.json")))
	check(facts.kind == "mini" and facts.kits.keys() == ["low", "top"] and facts.kits.low.version == "2.1.0" and str(facts.kits.low.sha256).length() == 64, "studio.json knows the kind, the kits, their versions and hashes")


func _refuse() -> void:
	check(studio(["new", "mini", "../g ame", "Again"]) == 1 and "not empty" in said, "a folder with something in it is refused")
	check(not "Again" in FileAccess.get_file_as_string(game("project.godot")), "and nothing in it is touched")
	check(studio(["new", "nothing", "../other", "X"]) == 1 and "mini" in said and not DirAccess.dir_exists_absolute(base.path_join("other")), "an unknown kind is refused, the known ones are named")
	check(studio(["new", "mini"]) == 2, "new without a folder shows how to use it")
	check(studio(["new", "mini", "../other", "X", "kits=alone,nobody"]) == 1 and "'nobody'" in said and "alone" in said and not DirAccess.dir_exists_absolute(base.path_join("other")), "a kit that is not there is refused, before anything is made, and the others are named")
	check(studio(["new", "mini", "../other", "X", "Y"]) == 2 and studio(["new", "kits=alone", "mini"]) == 2, "a word too many, or no folder, shows how to use it")
	_fresh()


## The folder for its notes: without one it can not see what is red, so it has to say no.
func _notes() -> void:
	var tool: GDScript = load(real_root().path_join("tools/studio.gd"))
	check(str(OS.get_process_id()) in (tool._temp() as DirAccess).get_current_dir().get_file(), "two studios that start in the same moment write their notes into two folders")
	var good := read("studio/tools/studio.gd")
	put("studio/tools/studio.gd", good.replace("create_temp(\"studio-", "create_temp(\"no/"))
	check(studio(["new", "mini", "../other", "X"]) == 1 and "REFUSED" in said and OS.get_temp_dir() in said and not DirAccess.dir_exists_absolute(base.path_join("other")),
		"without a folder for them nothing is made, and it says which place is full or closed")
	put("studio/tools/studio.gd", good)


## A repository as GitHub makes it: README, licence and .gitignore are the person's own and stay.
func _fresh() -> void:
	put("fresh/.git/HEAD", "ref: refs/heads/main\n")
	put("fresh/README.md", "# Mine\n")
	put("fresh/LICENSE", "all mine\n")
	put("fresh/.gitignore", "*.blend1\r\n.godot/")
	put("full/README.md", "# Mine\n")
	put("full/notes.txt", "more\n")
	put("folder/LICENSE/old.txt", "a folder with that name\n")
	check(studio(["new", "mini", "../full"]) == 1 and "notes.txt" in said and studio(["new", "mini", "../folder"]) == 1, "a file more than README, licence and .gitignore is refused and named")
	check(studio(["new", "mini", "../fresh", "kits=alone"]) == 0, "a new repository counts as empty, and a game without a name gets the one of its folder")
	check('config/name="Fresh"' in read("fresh/project.godot"), "that name is Fresh")
	check(FileAccess.file_exists(base.path_join("fresh/kit/alone/alone.gd")) and FileAccess.file_exists(base.path_join("fresh/kit/top/top.gd")), "kits= brings more kits than the kind has by itself")
	check(read("fresh/README.md") == "# Mine\n" and read("fresh/LICENSE") == "all mine\n", "the person's README and licence stay, also when the start has a README")
	check(read("fresh/.gitignore") == "*.blend1\n.godot/\nbuild/*\n", "the lines of both .gitignore are joined, none twice")
	check(read("g ame/README.md") == "# Moss & Iron's\n", "in an empty folder the README of the start is taken")


## On the game made above. Each check starts the editor for the import, about 5 s, so one look answers several questions.
func _check() -> void:
	put("g ame/kit/low/low.gd", "class_name Low\nextends RefCounted\r\n\nvar n: int = 7\n")
	put("g ame/addons/other/bad.gd", BAD)
	put("g ame/addons/other/test_scene.gd", GOOD.replace("PASS", "FAIL"))
	DirAccess.remove_absolute(game(".godot/global_script_class_cache.cfg"))
	check(own(["check"]) == 0 and "CHECK: PASS" in said and "test_mini" in said, "check works inside the game, without the studio; other line ends are no change of a kit")
	var facts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(game("studio.json")))
	check(load(real_root().path_join("tools/studio.gd")).long_first(["a/test_a.gd", "a/test_last.gd", "b/test_b.gd"], facts.get("long", [])) == ["a/test_last.gd", "a/test_a.gd", "b/test_b.gd"], "a test that a kit calls long begins first, so nobody waits for it at the end")
	check(not "nothing new" in said, "a copy without its class list is imported, whatever the last import noted")
	check("never imported here" in said, "in a fresh copy it says that errors before the first import don't count")
	check(not "addons/" in said, "code of others in addons/ is not judged and its test_*.gd are not run")
	check("not run" in said and "test_hours" in said and "test_days" in said, "tests that the kit or the starter calls slow are left out, and it says so")
	check(own(["check", "test_mini"]) == 0 and "import: nothing new" in said, "no file is new and no class: the import, some seconds each time, is not done again")

	put("g ame/tests/test_blind.gd", GOOD.replace("Low.new().n", "7)\n\tprint(\"NOT CHECKED: no screen here, so nothing was drawn\""))
	check(own(["check", "test_blind", "test_mini"]) == 0 and "test_blind.gd (1 checks)\n      NOT CHECKED: no screen here" in said and "CHECK: PASS (2 tests, 1 of them could not check all, " in said, "what a test could not check here is told, and it is no fault")
	DirAccess.remove_absolute(game("tests/test_blind.gd"))

	put("g ame/tests/test_dies.gd", "extends SceneTree\n\n\nfunc _initialize() -> void:\n\t_die.call_deferred()\n\n\nfunc _die() -> void:\n\tvar id := WorkerThreadPool.add_group_task(func(_i: int) -> void: OS.crash(\"on purpose\"), 1)\n\tWorkerThreadPool.wait_for_group_task_completion(id)\n\tquit()\n")
	check(own(["check", "test_dies"]) == 1 and "handle_crash: Program crashed" in said and "(res://tests/test_dies.gd:" in said, "a test whose engine dies says so, and in which line of the game it was")
	DirAccess.remove_absolute(game("tests/test_dies.gd"))

	put("g ame/kit/low/low.gd", "class_name Low\nextends RefCounted\n\nvar n: int = 8\n")
	put("g ame/tests/test_quiet.gd", "extends SceneTree\n\n\nfunc _initialize() -> void:\n\tprint(\"PASS: x\")\n\tvar no: Variant = null\n\t_later.call_deferred()\n\tno.fall()\n\n\nfunc _later() -> void:\n\tprint(\"RESULT: PASS (1 checks)\")\n\tquit(0)\n")
	put("g ame/tests/test_mute.gd", "extends SceneTree\n\n\nfunc _initialize() -> void:\n\tquit(0)\n")
	check(own(["check", "test_quiet", "test_mute", "test_hours"]) == 1 and "CHECK: FAIL, 4 red" in said, "red: the exit code is 1")
	check(not "nothing new" in said, "new files are imported")
	check("RED   kit/low/tests/test_hours.gd" in said and not "not run" in said, "a slow test runs when it is named")
	check("RED   tests/test_quiet.gd" in said and "SCRIPT ERROR" in said, "an error in a script is red, even when the test says PASS and leaves with 0")
	check("RED   tests/test_mute.gd" in said, "a test that says nothing is red")
	check("RED   kit/low" in said and not "kit/top" in said, "a changed kit is red and named")
	check(not "test_mini" in said, "with words only the tests with one of them in their path run")

	put("g ame/unused.gd", "extends Node\n\nvar x: int = \"no number\"\n")
	put("g ame/torn.png", "no picture")
	check(studio(["check", "../g ame"]) == 1 and "unused.gd" in said, "from the studio: a script that nobody runs, but that can not be read, is red")
	check("RED   import" in said and "torn.png" in said, "a picture that can not be imported is red and named")
	DirAccess.remove_absolute(game("torn.png"))
	put("g ame/unused.gd", "class_name Newcomer\nextends Node\n")
	put("g ame/kit/low/low.gd", "class_name Low\nextends RefCounted\n\nvar n: int = 7\n")
	put("g ame/tests/test_mini.gd", GOOD.replace("Low.new().n", "Newcomer.new().name"))
	var data := OS.get_environment("XDG_DATA_HOME")
	OS.set_environment("XDG_DATA_HOME", base.path_join("no/../data"))      # on Linux: the editor can not make a folder for a panel of its own there
	check(own(["check", "test_mini"]) == 0 and not "nothing new" in said, "a script of before that is a class now is found by that name")
	check(OS.get_name() != "Linux" or ("not counted" in said and "ok    import" in said), "what the editor says of its own panels is no fault of the game")
	if data != "":
		OS.set_environment("XDG_DATA_HOME", data)
	else:
		OS.unset_environment("XDG_DATA_HOME")

	put("g ame/game/addons/unused.gd", BAD)
	check(studio(["check", "../g ame"]) == 1 and "game/addons/unused.gd" in said and not "other/bad.gd" in said, "from the studio: a script of our own that nobody runs, but that can not be read, is red, beside an add-on too")


## proof/run-tests.sh on a made-up proof folder: the same rule for add-ons.
## A Mac gives a program 256 open files. Whoever keeps two for each test that is over can start no more after a while; that once ended in "CHECK: PASS" for tests
## that never ran. Here with far fewer files, so that a handful of tests is enough: all of them run, and one that fails at the very end is seen.
func _few_files() -> void:
	if OS.get_name() == "Windows":
		print("NOT CHECKED: few open files, Windows has no such limit")
		return
	DirAccess.remove_absolute(game("game/addons/unused.gd"))      # that was broken on purpose, see _check()
	for i in 24:
		put("g ame/tests/test_many_%02d.gd" % i, GOOD)
	var limit := func(files: int, words: String) -> int:
		var out: Array = []
		var code := OS.execute("sh", ["-c", "ulimit -n %d; exec '%s' --headless --path '%s' -s tools/studio.gd -- check %s" % [files, OS.get_executable_path(), base.path_join("g ame"), words]], out, true)
		said = out[0]
		return code
	var fine: int = limit.call(48, "many")
	check(fine == 0 and "CHECK: PASS (24 tests" in said and said.count("ok    tests/test_many") == 24, "with 48 open files all 24 tests run: %d" % said.count("ok    tests/test_many"))
	put("g ame/tests/test_many_99.gd", GOOD.replace("PASS", "FAIL"))
	check(limit.call(48, "many") != 0 and "test_many_99" in said and "CHECK: FAIL" in said, "and the last one, which fails, is not lost")
	for file in DirAccess.get_files_at(game("tests")):
		if file.begins_with("test_many"):
			DirAccess.remove_absolute(game("tests").path_join(file))


## In the locked box of Ghost Code (GHOST_BOX=1) Godot on a Mac complains that it may not read the certificates of the system. That line alone is left out there, and only there.
func _locked_box() -> void:
	put("g ame/tests/test_box.gd", GOOD.replace("\tprint(\"PASS: ", "\tprinterr(\"ERROR: Condition is true. at: get_system_ca_certificates (platform/macos/os_macos.mm:1)\")\n\tprint(\"PASS: "))
	check(own(["check", "test_box"]) != 0 and "get_system_ca_certificates" in said, "outside the box this line is red")
	OS.set_environment("GHOST_BOX", "1")
	check(own(["check", "test_box"]) == 0, "in the box it is not")
	put("g ame/tests/test_box.gd", FileAccess.get_file_as_string(game("tests/test_box.gd")).replace("\tprint(\"PASS: ", "\tprinterr(\"ERROR: something else\")\n\tprint(\"PASS: "))
	check(own(["check", "test_box"]) != 0 and "something else" in said, "and any other line stays red in the box too")
	OS.unset_environment("GHOST_BOX")
	DirAccess.remove_absolute(game("tests/test_box.gd"))


func _runner() -> void:
	if OS.execute("bash", ["--version"]) != 0:
		print("NOT CHECKED: proof/run-tests.sh, there is no bash here")
		return
	put("sh/proof/run-tests.sh", FileAccess.get_file_as_string(real_root().path_join("proof/run-tests.sh")))
	put("sh/proof/one/project.godot", "config_version=5\n")
	put("sh/proof/one/tests/test_mini.gd", GOOD.replace("Low.new().n", "7"))
	put("sh/proof/one/addons/other/test_scene.gd", GOOD.replace("PASS", "FAIL"))
	put("sh/shelf/addons/other/tests/test_example.gd", GOOD.replace("PASS", "FAIL"))
	check(_bash() == 0 and "ALL PASS: 1 test files" in said, "run-tests.sh leaves out the test_*.gd in addons/")
	put("sh/proof/one/game/addons/test_own.gd", GOOD.replace("PASS", "FAIL"))
	check(_bash() != 0 and "FAIL ./one/game/addons/test_own.gd" in said, "and still finds our own that fail")


func _bash() -> int:
	var out: Array = []
	var code := OS.execute("bash", [base.path_join("sh/proof/run-tests.sh")], out, true)
	said = out[0]
	return code


func _small_studio() -> void:
	put("studio/tools/studio.gd", FileAccess.get_file_as_string(real_root().path_join("tools/studio.gd")))
	put("studio/tools/godot/.gdignore", "")
	put("studio/tools/godot/cli.mjs", "// the tools\n")
	put("studio/tools/godot/editor-link/link.gd", "extends Nobody\nthis is no code; a check of the game must not even look at it\n")
	put("studio/tools/godot/tests/cli.test.mjs", "// their tests\n")
	put("studio/tools/pictures/.gdignore", "")
	put("studio/tools/pictures/hero.py", "# the picture tool\n")
	put("studio/tools/pictures/tests/test_hero.py", "# its tests\n")
	put("studio/tools/pictures/__pycache__/hero.pyc", "x")
	put("studio/.mcp.json", "{}\n")
	put("studio/.codex/config.toml", "\n")
	put("studio/starters/mini/starter.json", '{"says": "one line about it", "kits": ["top"], "slow": ["test_days"]}')
	put("studio/starters/mini/project.godot", "config_version=5\n\n[application]\n\nconfig/name=\"{{name}}\"\n")
	put("studio/starters/mini/.gitignore", ".godot/\nbuild/*\n")
	put("studio/starters/mini/README.md", "# {{title}}\n")
	put("studio/starters/mini/AGENTS.md", "# {{title}}\n{{studio}}\n")
	put("studio/starters/mini/tests/test_mini.gd", GOOD)
	put("studio/starters/mini/tests/test_days.gd", GOOD.replace("PASS", "FAIL"))
	put("studio/proof/arcade/kit/low/tests/test_hours.gd", GOOD.replace("PASS", "FAIL"))
	put("studio/proof/arcade/kit/top/kit.json", KIT_JSON % ["1.0.0", '["low"]'])
	put("studio/proof/arcade/kit/top/top.gd", "class_name Top\nextends Low\n")
	put("studio/proof/arcade/kit/low/kit.json", KIT_JSON % ["2.1.0", "[]"])
	put("studio/proof/arcade/kit/low/low.gd", "class_name Low\nextends RefCounted\n\nvar n: int = 7\n")
	put("studio/proof/arcade/kit/alone/alone.gd", "class_name Alone\nextends RefCounted\n")


func read(path: String) -> String:
	return FileAccess.get_file_as_string(base.path_join(path))


func put(path: String, text: String) -> void:
	var full := base.path_join(path)
	DirAccess.make_dir_recursive_absolute(full.get_base_dir())
	var f := FileAccess.open(full, FileAccess.WRITE)
	f.store_string(text)


func game(path: String) -> String:
	return base.path_join("g ame").path_join(path)


static func real_root() -> String:
	return ProjectSettings.globalize_path("res://").path_join("../..").simplify_path()


func studio(words: Array) -> int:
	return _command(base.path_join("studio"), words)


## The command as someone types it in the folder of the game.
func own(words: Array) -> int:
	return _command(base.path_join("g ame"), words)


func _command(folder: String, words: Array) -> int:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", folder, "-s", "tools/studio.gd", "--"] + words, out, true)
	said = out[0]
	return code
