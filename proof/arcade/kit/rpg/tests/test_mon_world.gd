extends TestKit
## Maps, stories, teams and saves of the monster RPG kit, on small examples.

const Small := preload("res://kit/rpg/tests/mon_small.gd")
const LEGEND: Dictionary = {".": {}, "#": {"solid": true}, "v": {"ledge": "down"}, "g": {"grass": true}, "D": {}}
const FILE: String = "user://test_mon_save.json"

var book: MonData


func run() -> void:
	book = Small.book()
	_maps()
	_story()
	_team()
	_save()


func _maps() -> void:
	var m := MonMap.new("a", {"rows": ["######", "#..g.#", "#vvv##", "#....#", "###D##"],
		"warps": [{"at": [3, 4], "to": "b", "go": [1, 1]}], "wild": {"list": [["cub", 2, 4, 3], ["bud", 5, 5, 1]]}}, LEGEND)
	check(m.step(Vector2i(1, 1), "down") == {"to": Vector2i(1, 3), "hop": true}, "a ledge is hopped from above")
	check(m.step(Vector2i(1, 3), "up").is_empty() and m.step(Vector2i(1, 1), "left").is_empty(), "never from below, never through a wall")
	var top := m.flood(Vector2i(1, 1))
	check(top.has(Vector2i(3, 4)) and not m.flood(Vector2i(1, 3)).has(Vector2i(1, 1)), "flood fill knows one-way ledges")
	check(m.path(Vector2i(1, 1), Vector2i(3, 4)).size() == 4, "the shortest way to the door is 4 steps")
	check(m.path(Vector2i(1, 3), Vector2i(1, 1)).is_empty(), "no way back up")
	check(m.sees(Vector2i(1, 1), "right", 3, Vector2i(4, 1)) and not m.sees(Vector2i(1, 1), "right", 2, Vector2i(4, 1)), "sight has a reach")
	check(not m.sees(Vector2i(4, 3), "up", 5, Vector2i(4, 1)), "a wall blocks the look")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var cubs := 0
	for i in 2000:
		var w := m.wild(rng)
		cubs += 1 if w.kind == "cub" and w.level >= 2 and w.level <= 4 else 0
	near(cubs / 2000.0, 0.75, 0.04, "wild creatures come as often as the list says")
	var b := MonMap.new("b", {"rows": ["####", "#..#", "#D.#"], "warps": [{"at": [1, 2], "to": "a", "go": [3, 3]}]}, LEGEND)
	check(MonMap.problems({"a": m, "b": b}).is_empty(), "a door with a way back is fine")
	b.d.warps[0].go = [1, 1]
	check(MonMap.problems({"a": m, "b": b}).size() == 2, "a door without a way back is found from both sides")


func _story() -> void:
	var flags := {}
	var scripts := {
		"main": [["say", "hello"], ["choose", ["yes", "no"], [[["set", "friend"], ["say", "nice"]], [["say", "pity"]]]],
			["if", "friend", [["give", "tea", 2], ["call", "sub"]], [["end"]]], ["say", "bye"]],
		"sub": [["battle", "bob", [["say", "won"]], [["say", "lost"], ["end"]]]]}
	var known := {"text": {"hello": 1, "yes": 1, "no": 1, "nice": 1, "pity": 1, "bye": 1, "won": 1, "lost": 1}, "item": book.items,
		"trainer": {"bob": 1}, "creature": book.creatures}
	check(MonStory.problems(scripts, known).is_empty(), "the example has no problems %s" % [MonStory.problems(scripts, known)])
	for road: Array in [[0, 0, ["hello", "nice", "won", "bye"]], [0, 1, ["hello", "nice", "lost"]], [1, 0, ["hello", "pity"]]]:
		flags.clear()
		var story := MonStory.new(scripts, flags)
		story.start("main")
		var said: Array = []
		while true:
			var todo := story.next()
			if todo.is_empty():
				break
			match todo.do:
				"say":
					said.append(todo.args[0])
				"choose":
					story.answer(road[0])
				"battle":
					story.answer(road[1])
		check(said == road[2], "answers %d and %d give %s" % [road[0], road[1], said])
	scripts.main.append(["dance"])
	scripts.main.append(["say", "nobody_wrote_this"])
	scripts.main.append(["give", "gold", 1])
	scripts.main.append(["call", "nowhere"])
	scripts.main.append(["choose", ["yes"], [[], []]])
	check(MonStory.problems(scripts, known).size() == 5, "five mistakes are found %s" % [MonStory.problems(scripts, known)])


func _team() -> void:
	var team := MonTeam.new(book)
	for i in 8:
		team.add(MonBeast.make(book, "cub", 5))
	check(team.party.size() == 6 and team.box.size() == 2 and team.owned.has("cub"), "six in the party, the rest in storage")
	check(not team.take(0) and team.store(5) and team.take(0), "storage swaps when there is room")
	for i in 5:
		team.party[i + 1].hp = 0
	check(not team.store(0), "the last one standing stays")
	team.money = 250
	check(team.buy("tea", 2) and not team.buy("tea") and team.money == 50, "a shop takes money and refuses debts")
	check(team.sell("tea") and team.money == 100 and team.count("tea") == 1, "selling gives half")
	var again := MonTeam.from_dict(book, JSON.parse_string(JSON.stringify(team.to_dict())))
	check(JSON.stringify(again.to_dict()) == JSON.stringify(team.to_dict()), "a team survives JSON")


func _save() -> void:
	MonSave.remove(FILE)
	check(MonSave.read(FILE).is_empty(), "no file, no game")
	check(MonSave.write(FILE, {"n": 1, "who": "Zoë"}) and MonSave.write(FILE, {"n": 2, "who": "Zoë"}), "two saves are written")
	var got := MonSave.read(FILE)
	check(got.from == "file" and int(got.state.n) == 2 and got.state.who == "Zoë", "the newest one is read")
	var text := FileAccess.get_file_as_string(FILE)
	for damage: String in [text.replace("\"check\":", "\"check\":1"), text.left(text.length() / 2), "", "[1,2]", "{\"version\":1}"]:
		var file := FileAccess.open(FILE, FileAccess.WRITE)
		file.store_string(damage)
		file.close()
		got = MonSave.read(FILE)
		check(got.get("from", "") == "second" and int(got.state.n) == 1, "a damaged file (%d letters) falls back to the second copy" % damage.length())
	MonSave.write(FILE, {"n": 4})
	check(int(MonSave.read_one(MonSave.second(FILE)).n) == 1, "a damaged file never replaces the good second copy")
	MonSave.remove(FILE)
	check(MonSave.read(FILE).is_empty(), "removing takes both")
