extends CmbBench
## Files with slips of the pen: each is told in a plain sentence, and the fight goes on with usual numbers. No slip may end in a script error.
## Also: own foes beside an own list, and that the files explain every word.

const FILE: String = "user://cmb_slip.json"
const FOES: String = "user://cmb_foes.json"

## what is spoiled -> a part of the sentence that must come
var slips: Dictionary = {
	"there is no move in this list": func(d: Dictionary) -> void: d.clear(),
	"ground: here stand words": func(d: Dictionary) -> void: d.ground = "hit",
	"name of a move, in quotes": func(d: Dictionary) -> void: d.ground.hit = 5,
	"timing: here stand words": func(d: Dictionary) -> void: d.timing = 5,
	"no kind of spark": func(d: Dictionary) -> void: d.sparks = {"kinds": {}},
	"spark ash: its colour": func(d: Dictionary) -> void: d.sparks = {"kinds": {"ash": {"colour": "gray-ish"}}},
	"spin, end: damage needs a number": func(d: Dictionary) -> void: d.spin = {"end": {"damage": "much"}},
	"spin: every is 0": func(d: Dictionary) -> void: d.spin.every = 0,
	"burst_every is 0": func(d: Dictionary) -> void: d.spin.burst_every = 0,
	"mean \"pulls_from\"": func(d: Dictionary) -> void: d.spin.pulls_form = 9,
	"reed_1: it needs \"reach\"": func(d: Dictionary) -> void: d.moves.reed_1.erase("reach"),
	"reed_1: reach needs two numbers": func(d: Dictionary) -> void: d.moves.reed_1.reach = 1.3,
	"reed_1: damage needs a number": func(d: Dictionary) -> void: d.moves.reed_1.damage = "eight",
	"reed_1: here stand words": func(d: Dictionary) -> void: d.moves.reed_1 = "a cut",
	"reed_1: active is 0": func(d: Dictionary) -> void: d.moves.reed_1.active = 0,
	"room for one hit a step": func(d: Dictionary) -> void: d.moves.reed_1.hits = 9,
	"weight \"big\"": func(d: Dictionary) -> void: d.moves.reed_1.weight = "big",
	"base: \"knight\"": func(d: Dictionary) -> void: d.base = "knight",
	"a reward needs \"at\"": func(d: Dictionary) -> void: d.counter.rewards = [{"id": "x"}],
	"ranks needs numbers": func(d: Dictionary) -> void: d.counter.ranks = ["good"],
	"there is no foe in": func(d: Dictionary) -> void: d.foes = FOES,
}


func run() -> void:
	for sentence: String in slips:
		await _slip(sentence, slips[sentence])
	await _broken()
	await _own_foes()
	_foe_slips()
	_few_words()
	_explained()
	s.clear()
	for file in [FILE, FOES]:
		DirAccess.remove_absolute(file)


func _write(file: String, d: Variant) -> void:
	var out := FileAccess.open(file, FileAccess.WRITE)
	out.store_string(d if d is String else JSON.stringify(d))
	out.close()
	CmbFoe._files.erase(file)


func _kit() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(CmbList.DEFAULT))


## Plays with it, every button once: blows, a launcher, sparks, the spin with marks, the roll.
func _play() -> void:
	var foe := s.foe("dummy", at(0.7))
	foe.mark(s.hero.spark_kind, 999, 5)
	await go([[A, 2], [0, 14], [A, 2], [0, 20], [UP | A, 2], [0, 10], [J, 12], [A, 2], [0, 40], [S, 30], [ActInput.AIM, 2], [SPIN, 50], [0, 10], [ROLL | R, 3], [0, 30]])


func _slip(sentence: String, spoil: Callable) -> void:
	var d := _kit()
	spoil.call(d)
	_write(FOES, {"kinds": {}})
	_write(FILE, d)
	var list := CmbList.open(FILE)
	check(list.problems().any(func(p: String) -> bool: return sentence in p), "it is told: %s   %s" % [sentence, "" if list.problems().is_empty() else list.problems()[0]])
	await yard({"list": list})
	await _play()
	check(s.hero.steps > 100 and (blows.size() > 0 or list.moves.is_empty()), "and one can play on: %s" % [blows])


func _broken() -> void:
	_write(FILE, "{\n\"moves\": {\n\"cut\": 5,,\n}")
	var list := CmbList.open(FILE)
	check(list.problems().size() == 1 and "line 3" in list.problems()[0], "a comma too many is told with its line: %s" % [list.problems()])
	await yard({"list": list})
	await _play()
	check(blows.size() > 3, "and the list of the kit stands in for it")


## A list names its own foes; a wave, the lab and the check take them from there.
func _own_foes() -> void:
	_write(FOES, {"kinds": {"heron": {"health": 33, "juggle": 4}}})
	_write(FILE, _kit().merged({"foes": FOES.get_file()}, true))
	var list := CmbList.open(FILE)
	check(list.foes_file() == FOES and list.problems().is_empty(), "foes beside the list: %s %s" % [list.foes_file(), list.problems()])
	await yard({"list": list})
	var came := s.crowd.call_wave(["heron", "grund"], s.world, s.tall, [at(-3.0), at(3.0)])
	check(came[0].hp == 33 and came[0].data.juggle == 4 and came[0].size.y == roundi(0.86 * s.tall), "a wave of own foes; what they leave out is as in the grunt of the kit")
	check(came.size() == 2 and came[1].kind_name == "heron", "a name that nobody knows becomes the first kind")
	await go([[0, 60]])
	check(s.foe("dummy", at(1.0)).data.brain == "stand", "and there is always a dummy")
	check((await CmbCheck.longest_juggle(self, list, "heron", 2)).blows <= 5, "the check plays with their numbers")


func _foe_slips() -> void:
	_write(FOES, {"kinds": {"heron": {"heath": 3, "tall": "big", "attack": {"type": "peck", "warn": 5, "box": [1, 2]}}, "stone": 7}})
	var told := "\n".join(CmbFoe.told(FOES))
	for word: String in ["mean \"health\"", "tall needs a number", "type 'peck'", "15 is the least", "box needs four numbers", "stone: here stand words"]:
		check(word in told, "foes: %s" % word)
	var foe := CmbFoe.called("stone", 240.0, {}, FOES)
	check(foe.hp == 80, "and all of them can be used")
	foe.free()
	var wrong: Array[String] = []
	check(CmbReader.over({"health": 9, "speed": "slow", "hat": 1}, "wave 1", wrong) == {"health": 9} and wrong.size() == 2, "other numbers for one wave are read the same way: %s" % [wrong])


## The least that is a list: a row of one blow. All else is usual.
func _few_words() -> void:
	_write(FILE, {"ground": {"hit": "cut"}, "moves": {"cut": {"clip": "sword_1", "weight": "mid", "damage": 5, "startup": 4, "active": 3, "recovery": 8, "reach": [0, 1.2], "high": [0, 1]}}, "timing": {"pause": 20}})
	var list := CmbList.open(FILE)
	check(list.problems().is_empty() and list.time("pause") == 20.0 and list.time("float") == 15.0 and list.data.sparks.kinds.size() == 3, "ten words are a list, the rest comes from the kit: %s" % [list.problems()])


func _explained() -> void:
	for file: String in [CmbList.DEFAULT, CmbFoe.KINDS_FILE]:
		var says: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file)).get("words", {})
		var real := CmbWords.meanings(CmbWords.parts() if file == CmbList.DEFAULT else CmbWords.foe_parts())
		check(JSON.stringify(says, "", true) == JSON.stringify(real, "", true), "%s explains each of its words, as CmbWords does" % file.get_file())
