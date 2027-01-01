extends TestKit
## ShfCarry needs the kit `rig`, which is not in this folder: a small game with both is made, and tests/parts/carry_part.gd runs there.

const KITS: String = "../proof/arcade/kit"


func run() -> void:
	var here := ProjectSettings.globalize_path("res://").trim_suffix("/")
	var temp := DirAccess.create_temp("shelf_carry")
	var game := temp.get_current_dir()
	for kit: String in ["rig", "test"]:
		_copy(here.path_join(KITS).simplify_path().path_join(kit), game.path_join("kit").path_join(kit))
	_copy(here.path_join("art/shelf/moves"), game.path_join("art/shelf/moves"))
	DirAccess.copy_absolute(here.path_join("tests/parts/carry_part.gd"), game.path_join("part.gd"))
	var file := FileAccess.open(game.path_join("project.godot"), FileAccess.WRITE)
	file.store_string("config_version=5\n[application]\nconfig/name=\"Carry\"\n")
	file.close()
	var out: Array = []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "--import"], out, true)
	check(not "SCRIPT ERROR" in out[0], "the kit rig and the moves can be read together")
	out.clear()
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", game, "--fixed-fps", "60", "-s", "part.gd"], out, true)
	for line: String in (out[0] as String).split("\n"):
		if line.begins_with("PASS:") or line.begins_with("FAIL:") or "ERROR" in line:
			check(line.begins_with("PASS:"), line.trim_prefix("PASS: "))
	check(code == 0 and "RESULT: PASS" in out[0], "the whole part ran")


func _copy(from: String, to: String) -> void:
	DirAccess.make_dir_recursive_absolute(to)
	for file in DirAccess.get_files_at(from):
		DirAccess.copy_absolute(from.path_join(file), to.path_join(file))
	for folder in DirAccess.get_directories_at(from):
		_copy(from.path_join(folder), to.path_join(folder))
