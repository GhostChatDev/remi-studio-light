extends TestKit
## Numbers that stand in more than one place are the same in all of them: in the kits and in the handbook.


func run() -> void:
	_freeze()
	SndLayers._get_me()._rng.seed = 40
	await _blows()


static func chapter(file: String) -> String:
	return FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../../" + file).simplify_path())


## The numbers of a row of a table in a chapter, by the first words of the row.
static func row(text: String, starts: String) -> Array[int]:
	var out: Array[int] = []
	for line in text.split("\n"):
		if line.begins_with("| " + starts):
			for cell in line.split("|").slice(2):
				if cell.strip_edges().is_valid_int():
					out.append(int(cell))
	return out


## One freeze table: ActWeight. The fighting kit must not need the action kit, so it has its copy of the duel row.
func _freeze() -> void:
	check(Array(FightRules.arena_3d().pause_steps) == ActWeight.DUEL, "the duel row is the hit pause of the fighting kit: %s" % [ActWeight.DUEL])
	var text := chapter("36-2D-ACTION-KIT.md")
	for name_: String in ["Crowds", "Duels", "Shots"]:
		var code: Array[int] = {"Crowds": ActWeight.CROWD, "Duels": ActWeight.DUEL, "Shots": ActWeight.SHOT}[name_]
		check(row(text, name_) == code.slice(1), "chapter 36 says the same for %s: %s" % [name_.to_lower(), row(text, name_)])
	check("36 §3" in chapter("04-FEEL-AND-MOTION.md"), "chapter 04 points to the table")


## How strong the four blows are: chapter 40 says what tools/hear.gd measures, or whoever tunes a sound by it goes wrong.
func _blows() -> void:
	var text := chapter("40-BAKED-SPRITES-AND-RETRO-SOUND.md")
	for weight: int in [1, 2, 3, 4]:
		var said := PackedFloat64Array()
		for line in text.split("\n"):
			if line.begins_with("| %d " % weight):
				said = PackedFloat64Array(Array(line.split("|").slice(2, 5)).map(func(c: String) -> float: return float(c)))
		var f := {"loud": 0.0, "low": 0.0, "length": 0.0}
		for i in 6:
			SndLayers.play("hit", {"weight": weight})
			var one := SndEar.facts(SndEar.mix(SndLayers.history[-1]))
			for key: String in f:
				f[key] += one[key] / 6.0
			await frames(100)
		check(said.size() == 3 and absf(f.loud - said[0]) < 0.03 and absf(f.low - said[1]) < 0.05 and absf(f.length / 1000.0 / said[2] - 1.0) < 0.15,
			"chapter 40, blow %d: %s; measured %.2f, %.2f, %.2f s" % [weight, said, f.loud, f.low, f.length / 1000.0])
