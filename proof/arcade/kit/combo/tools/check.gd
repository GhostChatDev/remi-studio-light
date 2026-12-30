extends SceneTree
## What is this combo list worth? Prints a table in plain words. Exit code 1 when something is wrong.
##   godot --headless --fixed-fps 60 -s kit/combo/tools/check.gd                                   the list of the kit
##   godot --headless --fixed-fps 60 -s kit/combo/tools/check.gd -- list=res://game/hero.json foe=plated
##   godot --headless --fixed-fps 60 -s kit/combo/tools/check.gd -- bots=1                          and bots fight: mash, spin, blade, everything (10 s)
##   godot --headless --fixed-fps 60 -s kit/combo/tools/check.gd -- words=1                         what every word of the two files means


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var words := {}
	for word in OS.get_cmdline_user_args():
		words[word.get_slice("=", 0)] = word.substr(word.find("=") + 1)
	if words.has("words"):
		_words()
		return quit(0)
	var foe: String = words.get("foe", "grunt")
	var list := CmbList.open(words.get("list", CmbList.DEFAULT))
	var foes := CmbFoe.kinds(list.foes_file())
	if not foes.has(foe):
		print("There is no foe \"%s\", only %s." % [foe, ", ".join(foes.keys())])
		return quit(1)
	var got := await CmbCheck.run(self, list, foe)
	print("\nCOMBO LIST ", list.path)
	print("\n".join(CmbCheck.told(got)))
	var wrong: int = got.problems.size()
	if words.has("bots") and wrong == 0:
		var bots := await CmbStyles.compare(self, list)
		print("\nWAYS TO FIGHT, the same three waves, best first")
		print("\n".join(CmbStyles.told(bots)))
		for p in CmbStyles.problems(bots):
			print("WRONG: ", p)
			wrong += 1
	quit(1 if wrong > 0 else 0)


func _words() -> void:
	var all := CmbWords.parts().merged(CmbWords.foe_parts())
	for part: String in all:
		print("\n", part.to_upper())
		for word: String in all[part]:
			var row: Array = all[part][word]
			var usual := "" if row[0] == null or str(row[0]) in ["", "{  }", "[]"] else "   (usual: %s)" % str(row[0])
			print("  %-14s %s%s" % [word, row[3], usual])
