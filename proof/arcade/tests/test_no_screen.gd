extends TestKit
## Where no picture can be drawn (Ghost Code's machine: CI=1, no xvfb-run) a sound game is green and says what was NOT CHECKED. Only our own
## build machine must have a screen: GitHub sets GITHUB_ACTIONS there by itself.

const LOOKS: String = "kit/look/tests/test_look_play.gd"
const ASKS: String = "command -v xvfb-run"
const STRICT: String = "OS.get_environment(\"GITHUB_ACTIONS\")"


func run() -> void:
	var root := ProjectSettings.globalize_path("res://").path_join("../..").simplify_path()
	var loose: Array[String] = []
	var loud: Array[String] = []
	var asked := 0
	for file in _scripts(root):
		var text := FileAccess.get_file_as_string(file)
		if file.get_file() == "test_no_screen.gd":
			continue
		if "get_environment(\"CI\")" in text:
			loud.append(file.trim_prefix(root + "/"))
		if ASKS in text and "/tests/" in file:
			asked += 1
			if not (STRICT in text and "NOT CHECKED" in text):
				loose.append(file.trim_prefix(root + "/"))
	check(loud.is_empty(), "nobody asks for the word CI: other machines than ours set it too %s" % [loud])
	# 7 here: one more test that needs a screen belongs to an example game, and those stay in the full studio
	check(asked >= 7 and loose.is_empty(), "each of the %d tests that need a screen says NOT CHECKED without one and is red on our build machine %s" % [asked, loose])

	if OS.get_name() != "Linux":
		print("NOT CHECKED: a machine without a screen, only Linux has one")
		return
	var bin := DirAccess.create_temp("no_screen")
	OS.execute("ln", ["-s", "/bin/sh", bin.get_current_dir().path_join("sh")])      # the only program that can be found there
	var said := _on(bin.get_current_dir(), ["CI=1"])
	check(said[0] == 0 and "NOT CHECKED" in said[1] and "RESULT: PASS" in said[1], "CI=1 and no screen: green, with the words NOT CHECKED")
	said = _on(bin.get_current_dir(), ["CI=1", "GITHUB_ACTIONS=true"])
	check(said[0] != 0 and "FAIL: the build machine must have xvfb-run" in said[1], "on our build machine the same is red")


## [exit code, what it printed] of one test that needs a screen, with only the programs of `path`.
func _on(path: String, words: Array) -> Array:
	var said: Array = []
	var code := OS.execute("env", ["-u", "GITHUB_ACTIONS", "PATH=" + path] + words + [OS.get_executable_path(), "--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", LOOKS], said, true)
	return [code, said[0]]


func _scripts(folder: String) -> Array[String]:
	var out: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() == "gd":
			out.append(folder.path_join(file))
	for sub in DirAccess.get_directories_at(folder):
		if not sub in ["addons", "node_modules"] and not sub.begins_with("."):
			out.append_array(_scripts(folder.path_join(sub)))
	return out
