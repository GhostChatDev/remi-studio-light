extends TestKit
## What an author may do wrong: each slip is told in a sentence that names the place, and the adventure can be opened all the same.


func run() -> void:
	var clean := TalCheck.run(TalSmall.book())
	check(clean.problems.is_empty(), "the small adventure is right %s" % [clean.problems])
	_forms()
	_names()
	_reach()
	_talks()
	_purse()
	_pull()
	var preview := "\n".join(TalCheck.talk(TalSmall.book(), "miller_first"))
	check("Miller (worried): Rats in the flour." in preview and "> [has flour 2] Here is flour." in preview and "    Miller (sad): Pity." in preview, "a talk as text")
	check("can be finished" in "\n".join(TalCheck.quest(TalSmall.book(), "rats")), "a quest as text")
	check(TalAsk.WORDS.has("quest") and TalForm.FILES.keys().all(func(f: String) -> bool: return TalForm.PARTS.has(f)), "the table has every file")


## One change, and words that have to be in what is told.
func told(what: String, change: Dictionary, words: Array) -> void:
	var book := TalSmall.book(change)
	var all := "\n".join(TalCheck.run(book).problems)
	var missing := words.filter(func(w: String) -> bool: return not w in all)
	check(missing.is_empty(), "%s: %s" % [what, all.replace("\n", " / ").left(230) if missing.is_empty() else "NOT TOLD %s in: %s" % [missing, all]])
	var g := TalGame.new(book)
	root.add_child(g)
	g.begin()
	for person: String in book.people:
		var t := g.talk_to(person)
		if t != null:
			t.skip()
	g.quests.log()
	g.quests.markers()
	g.free()


func _forms() -> void:
	told("a comma is missing", {"items.json": "{\"items\": {\n\"bun\": {}\n\"pie\": {}}}"}, ["items.json, line 3", "comma"])
	told("a file that is missing words", TalSmall.with("items.json", ["items", "bun", "prise"], 4), ["\"bun\": nobody knows the word \"prise\"", "mean \"price\""])
	told("a text for a number", TalSmall.with("items.json", ["items", "bun", "price"], "dear"), ["price: a whole number is needed"])
	told("a kind nobody knows", TalSmall.with("items.json", ["items", "bun", "kind"], "foood"), ["\"foood\" is none of", "mean \"food\""])
	told("a list that is no list", TalSmall.with("quests.json", ["quests", "rats", "steps"], 5), ["steps: a list"])
	told("a row that is a number", TalSmall.with("foes.json", ["foes", "rat"], 5), ["here should stand"])


func _names() -> void:
	told("a room that is not there", TalSmall.with("world.json", ["rooms", "mill", "doors", "D", "to"], "yart"), ["there is no room \"yart\"", "mean \"yard\""])
	told("a letter that is not on the map", TalSmall.with("people.json", ["people", "miller", "places"], [{"room": "mill", "letter": "Q"}]), ["person miller", "\"Q\" is not on the map of mill"])
	told("one letter for two", TalSmall.with("world.json", ["rooms", "mill", "stones"], ["D"]), ["the letter \"D\" is used by doors and by stones"])
	told("two rooms in one place", TalSmall.with("world.json", ["rooms", "yard", "at"], [1, 0]), ["lies over"])
	told("a person without lines", TalSmall.with("people.json", ["people", "guard", "talks"], []), ["person guard: has no lines"])
	told("a person who is silent sometimes", TalSmall.with("people.json", ["people", "guard", "talks"], [{"when": "time night", "talk": "guard_day"}]), ["person guard: the last line"])
	told("a word that is missing", TalSmall.with("words.json", ["item", "helm"], null), ["words.json: \"item.helm\" is missing"])
	told("a condition nobody knows", TalSmall.with("world.json", ["rooms", "yard", "doors", "W", "needs"], "nows swim"), ["nobody knows the condition \"nows\"", "mean \"knows\""])
	told("or", TalSmall.with("world.json", ["rooms", "yard", "doors", "W", "needs"], "knows swim or has key"), ["\"or\" can't be used"])
	told("a step too far", TalSmall.with("people.json", ["people", "miller", "talks"], [{"when": "quest rats at 7", "talk": "miller_day"}, {"talk": "miller_day"}]), ["has only 2 steps"])


func _reach() -> void:
	told("a quest nobody begins", {"talks.txt": TalSmall.TALKS.replace("* start rats", "miller: Yes.")}, ["quest rats can't be finished: nothing begins it"])
	told("a foe that is nowhere", TalSmall.with("world.json", ["rooms", "yard", "foes"], {}), ["quest rats can't be finished: step 1: rat is in no room"])
	told("a material nobody drops", TalSmall.with("foes.json", ["foes", "rat", "drops"], []), ["step 2: no foe drops flour", "pattern helm can't be made"])
	told("a door whose skill nobody teaches", TalSmall.with("quests.json", ["quests", "rats", "gives", "skills"], []), ["room yard, door W can never open: nobody ever teaches \"swim\""])
	told("a chest without a key", {"talks.txt": TalSmall.TALKS.replace("* give key", "* coins 1")}, ["chest C can never be opened: no foe drops key"])
	told("one key for two", TalSmall.with("world.json", ["rooms", "mill", "doors", "D", "takes"], "key"), ["door D can never open"])
	told("a pattern nobody finds", TalSmall.with("quests.json", ["quests", "rats", "gives", "patterns"], []), ["pattern helm can't be made: its pattern \"helm\" is nowhere"])
	told("a room without a way", TalSmall.with("world.json", ["rooms", "mill", "doors"], {}), ["room yard: nobody can get there"])
	var change := TalSmall.with("quests.json", ["quests", "rats", "needs"], "pattern helm")
	told("a quest that waits for its own reward", change, ["quest rats can't be finished"])
	var twice := TalSmall.files()
	twice["world.json"].rooms.yard.chests = {"R": {"coins": 1, "key": "key"}}
	twice["world.json"].rooms.yard.foes = {"G": {"who": ["rat"]}}
	told("two chests, one key", {"world.json": twice["world.json"]}, ["item key: 2 are used up", "only 1"])


func _talks() -> void:
	var cases := {
		"miller: Before all.\n== a\nguard: Hm.": ["line 1: before the first talk"],
		"== a b\nguard: Hm.": ["line 1: == needs a name of one word"],
		"== a\nguard hapy: Hm.": ["line 2: nobody knows the mood \"hapy\""],
		"== a\ngard: Hm.": ["line 2: there is no person \"gard\"", "mean \"guard\""],
		"== a\nguard: Hm.\n\t\tguard: Too far.": ["line 3: stands too far to the right"],
		"== a\n> Yes. -> nowhere": ["line 2: there is no talk \"nowhere\""],
		"== a\n> [has bun Yes.": ["line 2: the condition of this answer is not closed"],
		"== a\nelse\n\tguard: Hm.": ["line 2: \"else\" without an \"if\""],
		"== a\nif has bun\nguard: Hm.": ["line 2: below \"if\""],
		"== a\n* giv bun": ["line 2: nobody knows the order \"giv\"", "mean \"give\""],
		"== a\n* give bun many": ["line 2: \"give bun many\": \"many\" should be a whole number"],
		"== a\nHm.": ["line 2: nobody understands \"Hm.\""],
		"== a\nguard:": ["line 2: guard says nothing"],
		"== a\n== b\nguard: Hm.\n== b\nguard: Hm.": ["line 1: the talk \"a\" has no lines", "line 4: the talk \"b\" is already there, in line 2"],
	}
	for text: String in cases:
		told("talk", {"talks.txt": text}, cases[text])
	var s := TalScript.read("== a\nguard: One. # a note\n    guard: # two\n# three\n== c\n> A #1 rope\n    guard: Four spaces are a tab.")
	check(s.talks.a[0].text == "One." and s.talks.c[0].of[0].text == "A" and s.talks.c[0].of[0].lines.size() == 1, "notes are left out, four spaces are a tab")
	var book := TalSmall.book({"talks.txt": "== a\n-> b\n== b\n-> a"})
	var g := TalGame.new(book)
	root.add_child(g)
	g.begin()
	print("one warning about a circle is expected")
	check(TalTalk.new(g, "a").next().is_empty(), "a talk that goes round in a circle ends")
	g.free()


func _purse() -> void:
	told("everything is too dear", TalSmall.with("items.json", ["items", "cap", "price"], 900), ["money in farm runs dry"])
	told("levels that never come", TalSmall.with("world.json", ["areas", "farm", "level"], 9), ["levels in farm come too late"])
	told("one in a thousand", TalSmall.with("foes.json", ["foes", "rat", "drops"], [{"item": "flour", "chance": 0.001}]), ["pattern helm: for the flour she has to walk through farm"])


func _pull() -> void:
	TalSmall.write()
	var n := TalCheck.pull(TalSmall.AT)
	var book := TalBook.open(TalSmall.AT)
	check(n == 12 and TalCheck.run(book).problems.is_empty(), "%d lines moved into the language file, and nothing is wrong" % n)
	check(book.t("miller_first.1") == "Rats in the flour." and book.talks.talks.miller_first[1].of[0].text == "miller_first.2", "the talk holds the name, the file the words")
	check("# \"Rats in the flour.\"" in FileAccess.get_file_as_string(TalSmall.AT + "/talks.txt") and TalCheck.pull(TalSmall.AT) == 0, "with the words as a note; a second time there is nothing to do")
	var lines := FileAccess.get_file_as_string(TalSmall.AT + "/words.json").replace("Rats in the flour.", "Mice in the flour.")
	FileAccess.open(TalSmall.AT + "/words.json", FileAccess.WRITE).store_string(lines)
	TalCheck.pull(TalSmall.AT)
	check("# \"Mice in the flour.\"" in FileAccess.get_file_as_string(TalSmall.AT + "/talks.txt"), "and the notes follow the words")
