extends CmbBench
## The check says the truth: the numbers of each move are measured, and lists that are broken on purpose are found out.


func run() -> void:
	await _measures()
	_loops()
	_loose()
	await _empty_blow()
	await _command()


func _measures() -> void:
	var list := CmbList.open()
	var got := await CmbCheck.run(self, list)
	check(got.problems.is_empty(), "nothing is wrong with the list of the kit: %s" % [got.problems])
	check(got.hints.is_empty(), "every blow of a row holds the foe until the next: %s" % [got.hints])
	var by := {}
	for m: Dictionary in got.moves:
		by[m.id] = m
	check(by.size() == list.moves.size(), "all %d moves are measured" % by.size())
	for id: String in by:
		check(by[id].contact > 0 and by[id].dealt >= int(list.moves[id].damage), "%s meets the dummy, in step %d" % [id, by[id].contact])
	near(by.rise.launch, 1.5, 0.04, "rise throws up 1.5 body heights")
	check(by.reed_1.contact == 5, "reed_1 hits in step 5")
	near(by.reed_1.per_second, 60.0, 0.1, "8 damage every 8 steps")
	check(got.juggle.blows >= 8 and got.juggle.blows <= 10, "the longest juggle is 8 to 10 blows: %d in %.1f s" % [got.juggle.blows, got.juggle.steps / 60.0])
	var words := "\n".join(CmbCheck.told(got))
	check("rise" in words and "Nothing is wrong" in words, "and it tells it in words")


func _loops() -> void:
	var list := CmbList.open()
	var foe := {"patience": 16, "juggle": 9}
	check(CmbCheck.endless(list, foe).is_empty(), "with patience and a juggle limit nothing goes on for ever")
	check(CmbCheck.endless(list, {"patience": 0, "juggle": 9}).is_empty(), "on the ground not even without patience: each row has an end that lets go")
	check("in the air" in str(CmbCheck.endless(list, {"patience": 16, "juggle": 0})), "without a limit the air does")
	list.data.ground = {"hit": "reed_1", "hit, hit": "reed_2"}
	check("patience" in str(CmbCheck.endless(list, {"patience": 0, "juggle": 9})), "a row of two quick blows does: %s" % [CmbCheck.endless(list, {"patience": 0, "juggle": 9})])
	list.moves.reed_1.cost = 0
	list.moves.reed_2.cost = 0
	list.moves.reed_2.stun = 10
	check(CmbCheck.endless(list, foe).is_empty(), "blows that cost nothing, but the foe gets away in between: fine")
	list.moves.reed_2.stun = 60
	var told := CmbCheck.endless(list, foe)
	check(told.size() == 1 and "reed_1 > reed_2" in told[0] and "cost" in told[0], "and when it does not: %s" % [told])


func _loose() -> void:
	var list := CmbList.open()
	list.moves.reed_1.stun = 5
	check("reed_1, then reed_2" in str(CmbCheck.loose(list)), "a blow that lets the foe go is named")


func _empty_blow() -> void:
	var list := CmbList.open()
	list.moves.reed_1.reach = [0.0, 0.05]
	list.moves.pole.clip = "my_pole"
	var got := await CmbCheck.run(self, list)
	check("reed_1: it meets nobody" in str(got.problems), "a blow that is too short for anybody is wrong: %s" % [got.problems])
	check("no picture \"my_pole\"" in "\n".join(got.hints), "a clip that the gray people do not have is a hint")


func _command() -> void:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--fixed-fps", "60", "--path", ProjectSettings.globalize_path("res://"), "-s", "kit/combo/tools/check.gd", "--", "list=res://no.json"], out)
	check(code == 1 and "WRONG: there is no file res://no.json" in out[0], "the command says what is wrong and ends with 1")
	await frames(1)
