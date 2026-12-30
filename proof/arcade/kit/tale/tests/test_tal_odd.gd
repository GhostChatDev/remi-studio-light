extends TestKit
## Things nobody planned: names that do not exist, empty files, a talk without an end, Escape in the middle, a surprise that waits while the game is saved.

const PLACE: String = "user://tal_odd_"

var g: TalGame
var s: TalScreens


func fresh(change: Dictionary = {}) -> void:
	if s != null:
		s.free()
		s = null
	if g != null:
		g.free()
	g = TalGame.new(TalSmall.book(change))
	g.slots.folder = PLACE
	root.add_child(g)
	g.begin()


func with_screens(change: Dictionary = {}) -> void:
	fresh(change)
	s = TalScreens.make(g)
	root.add_child(s)
	await frames(3)


func tap_(action: String) -> void:
	Input.action_press(action)
	await frames(2)
	Input.action_release(action)
	await frames(3)


## What the check tells about such a change.
func wrong(change: Dictionary) -> String:
	return "\n".join(TalCheck.run(TalSmall.book(change)).problems)


func run() -> void:
	_days()
	_circle()
	_told()
	_kind()
	await _hud()
	await _escape()
	await _waits()
	await _anew()
	await _slips()
	fresh()
	g.free()
	for n in [1, 2, 3]:
		MonSave.remove(PLACE + "small_%d.save" % n)


# --- rules -----------------------------------------------------------------------------------------------------------------------------------------

func _days() -> void:
	var f := TalSmall.files()
	f["world.json"].rooms.mill.finds = {"P": {"item": "flour", "again": true}}
	fresh({"world.json": f["world.json"]})
	g.open("mill.P")
	check(g.open("mill.P").is_empty() and g.bag.count("flour") == 1, "what grows again is there once a day")
	g.now.day += 1
	check(g.map.is_there("mill.P") and not g.open("mill.P").is_empty() and g.bag.count("flour") == 2, "and on the next day it can be taken again")
	for one: Array in [[1, "morning", 2], [23, "night", 2], [20, "evening", 2], [2, "evening", 2], [8, "evening", 1]]:
		g.now.day = 1
		g.now.clock = int(one[0]) * 60
		g.rest(one[1])
		check(g.now.day == one[2], "from %d o'clock until %s: day %d" % [one[0], one[1], g.now.day])


## A talk that leads to itself, without an answer in between, must not hold the player or the game for ever.
func _circle() -> void:
	fresh({"talks.txt": TalSmall.TALKS + "\n== loop\nmiller: Round.\n-> loop\n"})
	print("two warnings about a circle are expected")
	var t := TalTalk.new(g, "loop")
	var n := 0
	while not t.next().is_empty() and n < 100:
		n += 1
	check(t.over and n < 20, "it ends after %d lines" % n)
	t = TalTalk.new(g, "loop")
	if n < 100:                                      # else this would never come back
		t.skip()
	check(t.over, "skip comes back from it")
	check("line 29: \"loop\" goes round in a circle" in wrong({"talks.txt": TalSmall.TALKS + "\n== loop\nmiller: Round.\n-> loop\n"}), "the check tells it with its line")
	check(not TalTalk._is_id("Hm...?") and not TalTalk._is_id("Well...no") and not TalTalk._is_id("No.") and TalTalk._is_id("miller_first.1"), "\"Hm...?\" are words, no name of the language file")


# --- the check -------------------------------------------------------------------------------------------------------------------------------------

func _told() -> void:
	var line := {"when": "quest rats new", "talk": "miller_first"}
	check("person miller: line 2 under \"talks\" is never reached" in wrong(TalSmall.with("people.json", ["people", "miller", "talks"], [{"talk": "miller_day"}, line, {"talk": "miller_day"}])), "a line without \"when\" hides all below it")
	check("quest rats can't be finished: nothing begins it" in wrong(TalSmall.with("people.json", ["people", "miller", "talks"], [{"talk": "miller_day"}, line, {"talk": "miller_day"}])), "and the quest in it never begins")
	check("person guard: line 2 under \"places\" is never reached" in wrong(TalSmall.with("people.json", ["people", "guard", "places"], [{"room": "yard", "letter": "G"}, {"when": "time night", "room": "mill", "letter": "G"}])), "the same for places")
	check("guard and miller both stand at \"M\" in mill" in wrong(TalSmall.with("people.json", ["people", "guard", "places"], [{"when": "time night", "room": "mill", "letter": "M"}, {"room": "yard", "letter": "G"}])), "two people at one letter at night")
	check(wrong(TalSmall.with("people.json", ["people", "miller", "places"], [{"when": "time night", "room": "yard", "letter": "G"}, {"room": "mill", "letter": "M"}])) == "", "at different times that is no fault")
	check("person miller: at \"C\" in mill stands one of the chests" in wrong(TalSmall.with("people.json", ["people", "miller", "places"], [{"room": "mill", "letter": "C"}])), "a person on a chest")
	check("shop mill: pays more" in wrong(TalSmall.with("shops.json", ["shops", "mill", "pays"], 1.5)), "a shop that pays more than it takes")
	check("the talk \"gift\" has answers" in wrong({"talks.txt": TalSmall.TALKS.replace("bee surprised: Look!", "bee: Look!\n> Yes.\n> No.")}), "a remark can't have answers")


	var slip := TalCheck.run(TalSmall.book({"talks.txt": TalSmall.TALKS + "\n== tilda\nbee: Yes or no?\n> Yes.\n* give bun\n> No.\n"}))
	check("\"* give bun\" is done whatever she answers" in "\n".join(slip.hints), "an order that lost its tab")


## What the check calls wrong has to be wrong.
func _kind() -> void:
	var f := TalSmall.files()
	f["world.json"].rooms.yard.foes = {"R": {"who": ["rat"], "once": true}, "G": {"who": ["rat"], "once": true}}
	f["people.json"].people.guard.places = [{"room": "mill", "letter": "G"}]
	check(not "only 1 rat" in wrong({"world.json": f["world.json"], "people.json": f["people.json"]}), "two groups of one rat are two rats")
	f = TalSmall.files()
	f["quests.json"].quests.rats.steps[1].aims[0].n = 5
	f["foes.json"].foes.rat.drops = []
	f["talks.txt"] = TalSmall.TALKS.replace("* shop mill", "* give flour\n* shop mill")
	check(wrong({"quests.json": f["quests.json"], "foes.json": f["foes.json"], "talks.txt": f["talks.txt"]}) == "", "the guard gives one flour each time he is asked, so five can be had")


# --- on the screen ---------------------------------------------------------------------------------------------------------------------------------

## The numbers at the edge follow at once whatever changes them.
func _hud() -> void:
	await with_screens()
	await frames(3)
	for one: Array in [["health", func() -> void: g.now.health = 40], ["coins", func() -> void: g.bag.pay_in(9)], ["a job", func() -> void: g.quests.start("rats")], ["a foe", func() -> void: g.beat("rat")],
			["food", func() -> void: g.bag.add("pie")], ["a level", func() -> void: g.levels.add(50)], ["shows", func() -> void: s.hud.shows = {"job": false}]]:
		one[1].call()
		await frames(2)
		check(s.hud._seen == s.hud._all(), "the edge of the picture knows of %s" % one[0])


## Escape in a talk runs on like skip: what the talk gives is never lost.
func _escape() -> void:
	await with_screens()
	s.talk(TalTalk.new(g, "gift"))
	await frames(4)
	await tap_("act_pause")
	check(not s.is_open() and g.bag.count("key") == 1 and g.now.heard.has("gift"), "Escape in a talk: the key is given all the same")
	s.talk(g.talk_to("miller"))
	await frames(4)
	await tap_("act_pause")
	await tap_("act_pause")
	check(s.is_open() and s.top is TalTalkBox and (s.top as TalTalkBox).choices.size() == 2, "at a choice it waits for the answer")
	s.top.yes()
	await frames(3)
	await tap_("act_pause")
	check(not s.is_open() and g.quests.is_in("rats", "on"), "then to the end")


## The surprise of a job comes after the fight. Whoever saves and leaves before it comes, finds it waiting in the saved game.
func _waits() -> void:
	await with_screens()
	var fights := [true]
	s.fighting = func() -> bool: return fights[0]
	g.quests.start("rats")
	g.beat("rat")
	g.beat("rat")
	await frames(10)
	check(not s.is_open() and g.now.waits == [["talk", "gift"]], "it waits for the end of the fight")
	g.slots.save(1)
	g.now = TalGame.empty()
	s.open("title")
	await frames(3)
	fights[0] = false
	s.start("load", 1)
	await frames(60)
	check(s.is_open() and s.top is TalTalkBox and (s.top as TalTalkBox).talk.id == "gift", "loaded: there it is")
	s.top.more()
	await frames(3)
	check(g.bag.count("key") == 1 and g.now.waits.is_empty(), "once")


## A new game knows nothing of the one before.
func _anew() -> void:
	await with_screens()
	s.fighting = func() -> bool: return true
	g.ask_for("talk", "gift")
	s.toasts.say("Old words")
	s.open("title")
	await frames(2)
	s.fighting = Callable()
	s.start("new", 1)
	await frames(60)
	check(not s.is_open() and s.toasts.list.is_empty(), "nothing that waited, and no old words")


## A wrong name in every place: it is told, and the whole adventure can be walked through all the same.
func _slips() -> void:
	for one: Array in [["no rooms", {"world.json": "{}"}, "there is no room \"mill\""], ["no book", {"book.json": "{}"}, ""], ["no people", {"people.json": "{}"}, "there is no person"], ["no items", {"items.json": "{}"}, "there is no item"],
			["no talks", {"talks.txt": ""}, "there is no talk"], ["no levels", {"levels.json": "{}"}, ""], ["no words", {"words.json": "{}"}, "is missing"], ["no shops", {"shops.json": "{}"}, "there is no shop"],
			["jobs without steps, aims, names", {"quests.json": {"quests": {"a": {}, "b": {"steps": [{}]}, "c": {"steps": [{"aims": [{}]}]}, "d": {"steps": [{"aims": [{"do": "hunt", "what": 7, "n": -1}]}]}}}}, "it has no steps"],
			["an area", TalSmall.with("world.json", ["rooms", "mill", "area"], "farmm"), "there is no area \"farmm\""],
			["what a pattern makes", TalSmall.with("items.json", ["patterns", "helm", "makes"], "helmm"), "there is no item \"helmm\""],
			["what a pattern needs", TalSmall.with("items.json", ["patterns", "helm", "of"], {"flouur": 1}), "there is no item \"flouur\""],
			["who gives a job", TalSmall.with("quests.json", ["quests", "rats", "giver"], "millerr"), "there is no person \"millerr\""],
			["who keeps a shop", TalSmall.with("shops.json", ["shops", "mill", "keeper"], "gu"), "there is no person \"gu\""],
			["where a door leads", TalSmall.with("world.json", ["rooms", "mill", "doors", "D", "to"], "yart"), "there is no room \"yart\""],
			["the first room", TalSmall.with("book.json", ["start", "room"], "mil"), "there is no room \"mil\""],
			["the companion", TalSmall.with("book.json", ["companion"], "beee"), "there is no person \"beee\""],
			["a foe", TalSmall.with("world.json", ["rooms", "yard", "foes", "R", "who"], ["ratt"]), "there is no foe \"ratt\""],
			["what lies there", TalSmall.with("world.json", ["rooms", "mill", "finds"], {"P": {"item": "bunn"}}), "there is no item \"bunn\""],
			["a slot", TalSmall.with("items.json", ["items", "helm", "slot"], "hatt"), "there is no slot \"hatt\""]]:
		await with_screens(one[1])
		var all := "\n".join(TalCheck.run(g.book).problems)
		await _walk()
		check(one[2] == "" and all != null or one[2] in all, "%s: told, and it can be played" % one[0])


## Every screen, every thing in the first room.
func _walk() -> void:
	s.start("new", 1)
	for q: String in g.book.quests:
		g.quests.start(q)
	g.learn_pattern("helm")
	if g.book.items.has("helm"):
		g.bag.add("helm")
		g.bag.add("flour", 5)
	for w: String in ["title", "bag", "jobs", "map", "level", "settings", "shop", "craft", "log"]:
		s.open(w, {"shop": "mill", "craft": "guard"}.get(w, ""))
		await frames(3)
	s.close()
	var map := TalRoom.map_of(g, 16)
	root.add_child(map)
	var r := TalRoom.make(g, s, map, 60.0)
	r.hero = func() -> Vector2: return map.spawn("P")
	root.add_child(r)
	await frames(4)
	for t: TalThing in r.things.duplicate():
		if is_instance_valid(t):
			r.words_for(t)
			r.use(t)
			await frames(3)
		for i in 8:
			if s.is_open():
				s.top.yes()
				await frames(2)
		for i in 4:
			s.close()
	r.free()
	map.free()
