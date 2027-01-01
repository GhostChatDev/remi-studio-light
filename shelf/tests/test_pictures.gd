extends TestKit
## Every number of every shader is seen in the picture, and what shall move moves. A second program draws (needs xvfb-run) and counts what changed: see parts/pictures.gd.

const SEEN: float = 0.002            # share of the picture that must change
const TWICE: Dictionary = {"blur": 0.08, "shockwave": 0.2}      # the second moves whole pixels, so a small picture is a little rougher


func run() -> void:
	_complete()
	var found: Array = []
	if OS.execute("sh", ["-c", "command -v xvfb-run"], found) != 0:
		print("NOT CHECKED: no xvfb-run here, so no shader was looked at")
		check(OS.get_environment("GITHUB_ACTIONS") == "", "the build machine must have xvfb-run, or nobody looks at the shaders")
		return
	var temp := DirAccess.create_temp("shelf_pictures")
	var file := temp.get_current_dir().path_join("pictures.json")
	var out: Array = []
	OS.execute("xvfb-run", ["-a", OS.get_executable_path(), "--path", ProjectSettings.globalize_path("res://"), "--rendering-driver", "opengl3", "--audio-driver", "Dummy", "--resolution", "64x64", "--fixed-fps", "60",
		"-s", "tests/parts/pictures.gd", "--", file], out, true)
	var said: Variant = JSON.parse_string(FileAccess.get_file_as_string(file)) if FileAccess.file_exists(file) else null
	check(said is Dictionary and not "ERROR" in out[0], "the pictures are made without an error")
	if not said is Dictionary or "ERROR" in out[0]:
		print((out[0] as String).right(2000))
	if said is Dictionary:
		for item: String in Knobs.ALL:
			_seen(item, said[item])
		for item: String in said.twice:
			check(said.twice[item] < TWICE[item], "%s looks the same in a picture twice as large (%.2f of its effect apart)" % [item, said.twice[item]])
		check(said.torn < 0.012, "a shockwave does not tear what stands in it into colours (%.3f of the picture)" % said.torn)
		var turns: float = said.hem.reduce(func(sum: float, n: float) -> float: return sum + n)
		check(turns <= 14.0, "the free edge of the flag is a clean hem: in six moments it turns back %s times" % [said.hem])


## No shader and none of its numbers is left out.
func _complete() -> void:
	var wrong: Array[String] = []
	for item: Dictionary in ShfTables.read()["items"]:
		if item.kind != "shader":
			continue
		var shader: Shader = load(ShfTables.ITEMS + "%s/%s.gdshader" % [item.name, item.name])
		for one: Dictionary in shader.get_shader_uniform_list():
			if not (Knobs.ALL.get(item.name, {}) as Dictionary).has(one.name) and not one.name in ["screen_texture", "depth_texture"]:
				wrong.append("%s: %s" % [item.name, one.name])
	check(wrong.is_empty(), "every number of every shader is tried%s" % ("" if wrong.is_empty() else ", but not " + ", ".join(wrong)))


func _seen(item: String, said: Dictionary) -> void:
	var dead: Array[String] = []
	for number: String in said:
		if number == "nothing" or (number == "time" and item in Knobs.STILL):
			continue
		if said[number][0] < SEEN or (number in Knobs.OUTLINE.get(item, []) and said[number][1] < SEEN):
			dead.append("%s (%.4f, outline %.4f)" % [number, said[number][0], said[number][1]])
	check(said.nothing[0] == 0.0, "%s: with the clock stopped two pictures are the same" % item)
	check(dead.is_empty(), "%s: all %d numbers are seen%s" % [item, said.size() - 3, "" if dead.is_empty() else ", but these do nothing: " + ", ".join(dead)])
