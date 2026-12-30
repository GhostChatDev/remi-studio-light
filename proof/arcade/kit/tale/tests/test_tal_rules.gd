extends TestKit
## The rules without a screen: talk, quests, bag, gear, food, levels, drops, shop, crafting, map, doors, time, the lock.

var g: TalGame
var told: Array = []


func fresh(change: Dictionary = {}) -> void:
	if g != null:
		g.free()
	g = TalGame.new(TalSmall.book(change))
	root.add_child(g)
	told.clear()
	g.told.connect(func(what: String, how: Dictionary) -> void: told.append([what, how]))
	g.begin()


func heard(what: String) -> int:
	return told.filter(func(t: Array) -> bool: return t[0] == what).size()


func run() -> void:
	fresh()
	check(g.book.told.is_empty(), "the small adventure has no slip %s" % [g.book.told])
	_talk()
	_quest()
	_bag()
	_levels()
	_loot()
	_shop()
	_craft()
	_map()
	_time()
	_lock()
	_arm()
	g.free()


func _talk() -> void:
	check(g.people.sign("miller") == "job" and g.people.here("mill") == {"M": "miller"}, "the miller stands there and has a job to give")
	var t := g.talk_to("miller")
	var first := t.next()
	check(first.who == "miller" and first.mood == "worried" and first.say == "Rats in the flour.", "the first line: who, mood, words")
	check(t.next().choose.size() == 2, "an answer whose condition is false is not offered")
	check(t.next().choose.size() == 2, "asking again does not go on: an answer is needed")
	t.answer(1)
	check(t.next().say == "Pity.", "the second answer has its own line")
	check(t.next().say == "Mind the step.", "and after it the talk goes on below the answers")
	check(t.next().is_empty() and t.over and g.now.heard.has("miller_first"), "over, and remembered")
	g.bag.add("flour", 2)
	t = g.talk_to("miller")
	check(t.skip().choose.size() == 3, "skip runs to the choice; with flour there are three answers")
	t.answer(1)
	t.skip()
	check(g.bag.count("flour") == 0 and g.now.coins == 17, "orders: flour gone, coins paid")
	check(g.said.any(func(l: Dictionary) -> bool: return l.has("chosen")), "the log has what was answered")


func _quest() -> void:
	fresh()
	var asked: Array = []
	g.asks.connect(func(what: String, id: String) -> void: asked.append([what, id]))
	var t := g.talk_to("miller")
	t.skip()
	t.answer(0)
	t.skip()
	check(g.quests.is_in("rats", "on") and g.quests.is_in("rats", "at 1") and heard("quest_new") == 1, "the answer led to another talk, and that began the quest")
	check(not g.quests.start("rats"), "nobody begins it twice")
	check(g.quests.markers()[0].room == "yard", "the map marks where the rats are")
	g.beat("rat")
	check(g.quests.log()[0].aims[0].n == 1 and not g.quests.is_in("rats", "at 2"), "one of two")
	g.beat("rat")
	check(g.quests.is_in("rats", "at 2") and asked == [["talk", "gift"]], "two: the next step, and the surprise")
	g.now.bag.erase("flour")
	g.talk_to("miller")
	check(g.quests.is_in("rats", "on"), "with empty hands nothing is handed over")
	g.bag.add("flour", 1)
	check(g.people.sign("miller") == "done", "with flour in the bag there is a sign over the miller")
	var coins: int = g.now.coins
	g.talk_to("miller")
	check(g.quests.is_in("rats", "done") and g.bag.count("flour") == 0 and g.now.coins == coins + 20 and "helm" in g.now.patterns and "swim" in g.now.skills, "done: flour taken, coins, pattern and skill given")
	check(g.talk_to("miller").next().say == "Quiet nights.", "if, else if, else: the first that is true")
	fresh({"quests.json": {"quests": {"a": {"steps": [{"aims": [{"do": "reach", "what": "mill"}, {"do": "find", "what": "bun"}]}], "then": "b"}, "b": {"steps": [{"aims": [{"do": "clear", "what": "yard"}]}, {"aims": [{"do": "talk", "what": "guard"}]}]}}}})
	g.quests.start("a")
	check(g.quests.is_in("a", "done") and g.quests.is_in("b", "at 1"), "what happened already counts, and the next quest follows by itself")
	g.clear_room("yard")
	g.talk_to("guard")
	check(g.quests.is_in("b", "done"), "clear and talk")


func _bag() -> void:
	fresh()
	g.bag.add("cap")
	g.bag.add("helm")
	check(g.bag.wear("cap") and g.bag.worn("hat") == "cap" and g.bag.count("cap") == 0, "the cap is worn and out of the bag")
	var c := g.bag.compare("helm")
	check(c == [{"stat": "attack", "from": 10, "to": 9, "way": -1}, {"stat": "defence", "from": 1, "to": 3, "way": 1}], "the comparison: attack worse, defence better, with numbers")
	g.bag.wear("helm")
	check(g.bag.count("cap") == 1 and g.levels.numbers().defence == 3, "the other goes on, the first back into the bag")
	check(not g.bag.wear("bun") and not g.bag.take("bun", 5) and g.bag.count("bun") == 1, "bread is no hat, and nobody takes five of one")
	g.bag.add("pie", 1)
	g.now.health = 85
	check(g.bag.best_food() == "bun", "15 missing: the bun is enough, the pie is kept")
	g.now.health = 30
	check(g.bag.best_food() == "pie" and g.bag.eat("pie") == 60 and g.now.health == 90, "70 missing: the pie; it heals 60")
	g.now.health = 100
	check(g.bag.best_food() == "" and g.bag.eat("bun") == 0 and g.bag.count("bun") == 1, "nobody who is well wastes a bun")


func _levels() -> void:
	fresh()
	check(TalLevels.needs(g.book.levels, 1) == 40 and TalLevels.needs(g.book.levels, 2) == 60, "40 to level 2, 60 to level 3")
	g.now.health = 50
	g.levels.add(45)
	check(g.now.level == 2 and g.now.xp == 5 and g.now.free == 1 and g.now.health == 100, "level 2, five over, one point, healed")
	check(g.levels.spend("health") and g.most_health() == 110 and not g.levels.spend("attack"), "one point is spent once")
	g.levels.add(100000)
	check(g.now.level == 5 and g.now.xp == 0, "the last level is the last")


func _loot() -> void:
	fresh()
	var longest := 0
	var gap := 0
	var got := 0
	for i in 400:
		gap += 1
		if TalLoot.roll(g.book.foes.rat, "rat", g).items.has("flour"):
			got += 1
			longest = maxi(longest, gap)
			gap = 0
	check(longest <= 8 and got > 400 * 0.2 and got < 400 * 0.36, "a chance of 25 %%: %d of 400, never more than %d without" % [got, longest])
	near(TalLoot.usual_wait(g.book.foes.rat.drops[0]), 400.0 / got, 0.6, "the usual wait of the paper is that of the dice")


func _shop() -> void:
	fresh()
	check(g.trade.buy("mill", "cap") == "" and g.now.coins == 0 and g.bag.count("cap") == 1, "bought for ten")
	check(g.trade.buy("mill", "cap") == "no.stock" and g.trade.buy("mill", "bun") == "no.coins", "none left; no coins left")
	g.bag.add("flour", 2)
	check(g.trade.sell("mill", "flour") == "" and g.now.coins == 5 and g.trade.stock("mill").flour == 3 and heard("shop_new") == 1, "the first flour ever sold here: from now on the shop keeps three")
	check(g.trade.price("mill", "flour") == 20, "for twice the price")
	g.trade.stock("mill").flour = 0
	g.now.day += 1
	check(g.trade.stock("mill").flour == 3 and g.trade.stock("mill").cap == 1, "on the next day the shelf is full again")
	g.bag.add("key")
	check(g.trade.sell("mill", "key") == "no.want", "keys are not sold")


func _craft() -> void:
	fresh()
	g.bag.add("flour", 1)
	check(g.trade.make("helm") == "no.pattern", "without the pattern nobody knows how")
	g.learn_pattern("helm")
	check(g.trade.missing("helm") == {"flour": 1} and g.trade.make("helm") == "no.material", "one flour is missing")
	g.bag.add("flour", 1)
	check(g.trade.make("helm") == "" and g.bag.count("helm") == 1 and g.bag.count("flour") == 0 and g.now.coins == 5 and g.now.made.helm == 1, "made; the materials and the coins are gone")
	check(g.trade.patterns("guard") == ["helm"] and g.trade.patterns("miller").is_empty(), "only the guard can make it")


func _map() -> void:
	fresh()
	check(g.map.percent() == 0, "nothing walked yet")
	g.map.walk(0.1)
	g.map.walk(0.9)
	check(g.now.seen.mill == [0, 1] and g.map.percent() == 40, "two of four fields and no chest: %d %%" % g.map.percent())
	check(g.map.door("mill", "D").to == "yard" and g.map.door("yard", "W") == {"no": "knows swim"} and g.map.is_shut("yard", "W"), "one door is open, the other wants that she swims")
	g.learn("swim")
	check(g.map.door("yard", "W").to == "mill" and "yard.W" in g.now.unlocked, "now it opens, for good")
	check(g.open("mill.C").is_empty() and not g.now.opened.has("mill.C"), "a chest without its key stays shut")
	g.bag.add("key")
	var coins: int = g.now.coins
	check(g.open("mill.C").coins == 5 and g.now.coins == coins + 5 and g.bag.count("key") == 0 and g.map.secrets() == [1, 1] and heard("secret") == 1, "with the key: coins, and a secret is found")
	check(g.open("mill.C").is_empty() and not g.map.is_there("mill.C"), "once")
	g.enter("yard", "D")
	g.slots.folder = TalSmall.AT + "/"
	g.map.touch_stone("S")
	check(g.now.stones == ["yard.S"] and g.slots.look(1).is == "good", "a stone wakes and saves")
	var went: Array = []
	g.asks.connect(func(what: String, id: String) -> void: went.append([what, id]))
	check(g.map.travel("yard.S") and not g.map.travel("mill.X") and went == [["go", "yard S"]], "travel only to stones that woke")


func _time() -> void:
	fresh()
	check(g.time() == "morning" and g.people.where("guard").room == "yard", "in the morning the guard is in the yard")
	g.now.clock = 21 * 60
	check(g.time() == "night" and g.people.where("guard").room == "mill" and g.people.here("mill").size() == 2, "at night at the mill")
	g.rest()
	check(g.time() == "morning" and g.now.day == 2, "rest: morning, the next day")
	g.now.clock = TalGame.DAY - 1
	g._minute()
	check(g.now.clock == 0 and g.time() == "night" and g.now.day == 2, "midnight is still night")


func _lock() -> void:
	for calm: bool in [false, true]:
		var lock := TalLock.new(3, 5, calm)
		var presses := 0
		for i in 60 * 60:
			lock.step()
			if lock.is_over():
				presses += 1
				if lock.press() == "open":
					break
		check(lock.is_open() and presses == 3 and lock.misses == 0, "three pins, three good presses (calm: %s)" % calm)
	var bad := TalLock.new(2, 5)
	var tries := 0
	while not bad.is_open() and tries < 200:
		tries += 1
		for i in 37:
			bad.step()
		bad.press()
	check(bad.is_open(), "who presses blindly opens it in the end: %d presses" % tries)


func _arm() -> void:
	fresh()
	g.now.points = {"attack": 5, "defence": 4, "companion": 10}
	var f := g.fight()
	var list := {"moves": {"a": {"damage": 8}}, "sparks": {"kinds": {"e": {"damage": 4, "burst": 6}}}, "spin": {"damage": 2, "end": {"damage": 8}}}
	TalLevels.arm(list, f)
	check(list.moves.a.damage == 12 and list.sparks.kinds.e.burst == 12 and list.spin.end.damage == 12, "attack 15 is half as much again, companion 20 is double")
	check(TalLevels.hurt(9, f.less) == 5 and TalLevels.hurt(9, 50) == 3 and TalLevels.hurt(1, 50) == 1 and TalLevels.hurt(0, 5) == 0, "defence takes off its number, a third always gets through")
