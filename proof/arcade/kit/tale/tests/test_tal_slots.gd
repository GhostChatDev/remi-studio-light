extends TestKit
## Saved games: the same state comes back, a damaged file is noticed, old games are brought up to date.

const PLACE: String = "user://tal_slots/"


func run() -> void:
	DirAccess.make_dir_recursive_absolute(PLACE)
	var g := _game({})
	for n in [1, 2, 3]:
		g.slots.remove(n)
	check(g.slots.look(2).is == "empty" and g.slots.load(2) == "save.empty", "an empty slot is empty")
	g.quests.start("rats")
	g.beat("rat")
	g.bag.add("cap")
	g.bag.wear("cap")
	g.enter("yard", "D")
	g.now.clock = 1000
	g.levels.add(50)
	g.slots.use(2)
	check(g.slots.save(), "saved")
	var before := JSON.stringify(g.now)
	var next: Array = [g.luck(), g.luck()]
	g.bag.add("bun", 5)
	g.now.level = 4
	check(g.slots.load(2) == "" and JSON.stringify(g.now) == before, "loaded: the very same state")
	check(next == [g.luck(), g.luck()], "luck goes on where it was")
	check(g.slots.look(2) == {"is": "good", "level": 2, "room": "yard", "steps": g.now.steps, "found": g.map.percent(), "newer": false}, "what the title shows of a slot")
	_damaged(g)
	g.free()
	_older()


func _game(change: Dictionary) -> TalGame:
	var g := TalGame.new(TalSmall.book(change))
	g.slots.folder = PLACE
	root.add_child(g)
	g.begin()
	return g


func _spoil(path: String) -> void:
	var text := FileAccess.get_file_as_string(path)
	var at := text.find("\"body\"") + 60
	FileAccess.open(path, FileAccess.WRITE).store_string(text.left(at) + ("A" if text[at] != "A" else "B") + text.substr(at + 1))


func _damaged(g: TalGame) -> void:
	g.now.coins = 77
	g.slots.save(2)
	_spoil(g.slots.path(2))
	check(g.slots.look(2).is == "second" and g.slots.load(2) == "" and g.now.coins != 77, "a damaged file is noticed, the save before it is read")
	_spoil(MonSave.second(g.slots.path(2)))
	check(g.slots.look(2).is == "broken" and g.slots.load(2) == "save.broken", "both damaged: told, nothing is loaded")
	check(FileAccess.file_exists(g.slots.path(2)), "and the file is left as it is")
	g.slots.remove(2)


## The author gave other names to things after people had saved.
func _older() -> void:
	var g := _game({})
	g.bag.add("cap")
	g.bag.wear("cap")
	g.bag.add("flour", 3)
	g.quests.start("rats")
	g.enter("yard", "D")
	g.now.stones = ["yard.S"]
	g.now.bag["gone_thing"] = 2
	g.slots.save(3)
	g.free()
	var all := TalSmall.files()
	all["book.json"].version = 2
	all["book.json"].moved = {"2": {"item": {"cap": "hood"}, "quest": {"rats": "mice"}, "room": {"yard": "court"}}}
	var text := JSON.stringify(all)
	for pair: Array in [["\"cap\"", "\"hood\""], ["\"rats\"", "\"mice\""], ["\"yard\"", "\"court\""]]:
		text = text.replace(pair[0], pair[1])
	var later: Dictionary = JSON.parse_string(text)
	later["book.json"].moved = all["book.json"].moved
	g = _game(later)
	check(g.slots.load(3) == "", "a game of version 1 is read by version 2")
	check(g.bag.worn("hat") == "hood" and g.quests.is_in("mice", "on") and g.now.room == "court" and g.now.stones == ["court.S"] and g.bag.count("flour") == 3, "things have their new names")
	check(not g.now.bag.has("gone_thing") and "gone_thing" in "\n".join(g.slots.told), "what is not in the game any more is left out, and told")
	g.slots.save(3)
	g.free()
	g = _game({})
	check(g.slots.load(3) == "save.newer", "an older game does not read a newer one")
	g.slots.remove(3)
	g.free()
