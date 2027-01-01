extends TestKit
## The ready start game that people copy on GitHub (tools/template.gd): whole, green, and without a word of the machine it was made on.

const FILES: Array[String] = ["project.godot", "studio.json", "AGENTS.md", "README.md", ".gitignore", ".mcp.json", "game/data.gd", "game/tune.res", "art/hero.png", "art/hero.png.import", "game/data.gd.uid", "tools/studio.gd", "tools/godot/cli.mjs", "tools/pictures/hero.py", "kit/pic/kit.json"]


func run() -> void:
	var studio := ProjectSettings.globalize_path("res://").path_join("../..").simplify_path()
	var box := DirAccess.create_temp("template_test")
	for kind in DirAccess.get_directories_at(studio.path_join("starters")):
		if JSON.parse_string(FileAccess.get_file_as_string(studio.path_join("starters/%s/starter.json" % kind))).get("template") == null:
			continue
		var game := box.get_current_dir().path_join(kind)
		var said: Array = []
		var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", studio, "-s", "tools/template.gd", "--", kind, game, "Moss Lantern", "tests/test_rules", "tests/test_play", "test_pic_pack"], said, true)
		check(code == 0 and "TEMPLATE: PASS" in said[0] and "CHECK: PASS (3 tests" in said[0], "%s: made, and its tests are green%s" % [kind, "" if code == 0 else "\n" + said[0]])
		for file in FILES:
			check(FileAccess.file_exists(game.path_join(file)), "%s: %s" % [kind, file])
		check(not DirAccess.dir_exists_absolute(game.path_join(".godot")), "%s: without what Godot makes again" % kind)
		var facts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(game.path_join("studio.json")))
		check(RegEx.create_from_string("^[0-9a-f]{40}").search(facts.studio) != null and facts.kits.has("pic"), "%s: studio.json names the commit of the studio and the kit for a drawn hero" % kind)
		var out: Array = []
		OS.execute("grep", ["-rIl", studio, game], out)
		check(out[0] == "", "%s: no file knows the way to the studio %s" % [kind, out[0]])
		var agents := FileAccess.get_file_as_string(game.path_join("AGENTS.md"))
		check("The name first" in agents and "`../studio`, if you have it" in agents and agents.length() <= 3000 and not "{{" in agents, "%s: AGENTS.md says what to do without a studio, in %d characters" % [kind, agents.length()])
		var page := FileAccess.get_file_as_string(game.path_join("README.md"))
		check(page.begins_with("# Moss Lantern") and "Use this template" in page and facts.studio in page and not "{{" in page, "%s: README.md is for people" % kind)
	var bad: Array = []
	var wrong := OS.execute(OS.get_executable_path(), ["--headless", "--path", studio, "-s", "tools/template.gd", "--", "nothing", box.get_current_dir().path_join("x"), "X"], bad, true)
	check(wrong == 1 and "there is no kind 'nothing'" in bad[0] and "TEMPLATE: FAIL" in bad[0], "a kind that is not there is refused")
