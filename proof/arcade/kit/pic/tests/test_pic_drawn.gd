extends TestKit
## Looks at what is really drawn on a screen, in a second program (needs xvfb-run): the live hero is the same as the baked one, in all his
## colours, in steps with one and with both hands on the weapon; the rim light is on the side it comes from, also when he looks left.


func run() -> void:
	var found: Array = []
	if OS.execute("sh", ["-c", "command -v xvfb-run"], found) != 0:
		print("NOT CHECKED: no xvfb-run here, so nothing was drawn")
		check(OS.get_environment("GITHUB_ACTIONS") == "", "the build machine must have xvfb-run, or nobody looks at the pictures")
		return
	var folder := ProjectSettings.globalize_path(PicPaper.make("user://paper/drawn"))
	var said: Array = []
	OS.execute("xvfb-run", ["-a", OS.get_executable_path(), "--rendering-driver", "opengl3", "--audio-driver", "Dummy", "--resolution", "64x64", "--fixed-fps", "60",
		"--path", ProjectSettings.globalize_path("res://"), "-s", "res://kit/pic/tests/pic_shots.gd", "--", folder], said, true)
	check(not "SCRIPT ERROR" in said[0], "he is drawn without an error %s" % (said[0] as String).get_slice("SCRIPT ERROR", 1).left(200 * int("SCRIPT ERROR" in said[0])))
	var fists := 0
	var shots := 0
	for line: String in (said[0] as String).split("\n"):
		if not line.begins_with("SHOT "):
			continue
		var s: Dictionary = JSON.parse_string(line.trim_prefix("SHOT "))
		shots += 1
		fists += int(s.fist)
		check(s.same > 0.96 and s.off < 0.05, "%s: live and baked are the same hero: %.3f of his px, colours %.3f off" % [s.what, s.same, s.off])
		check(s.colours > 60, "%s: painted, not one flat colour: %d colours" % [s.what, s.colours])
		check(s.right > 500 and s.left < s.right * 0.15, "%s: a rim from the right is on his right: %d px, and %d on his left" % [s.what, s.right, s.left])
	check(shots == 6 and fists >= 2, "%d pictures, %d with both hands on the weapon" % [shots, fists])
