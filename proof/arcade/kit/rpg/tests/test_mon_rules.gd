extends TestKit
## The rules of the monster RPG kit on known numbers: chart, stats, damage, order, status, items, levels, songs.

const Small := preload("res://kit/rpg/tests/mon_small.gd")

var book: MonData


func beast(kind: String, level: int, moves: Array = []) -> MonBeast:
	var b := MonBeast.make(book, kind, level)
	if not moves.is_empty():
		b.moves.clear()
		for m: String in moves:
			b.learn(m, b.moves.size())
	return b


func one(b: MonBeast) -> Array[MonBeast]:
	return [b]


func ids(log: Array[Dictionary]) -> Array:
	return log.map(func(e: Dictionary) -> String: return e.id)


func run() -> void:
	book = Small.book()
	check(book.problems().is_empty(), "the small book has no problems %s" % [book.problems()])
	_problems()
	_numbers()
	_order()
	_status()
	_items_and_levels()
	_switching()
	_catching()
	_same_seed()
	_soothe()


func _problems() -> void:
	var bad := Small.BOOK.duplicate(true)
	bad.creatures.cub.learn[0][1] = "nothing"
	bad.creatures.bud.base[2] = 900
	bad.types.wet.strong = ["hot", "green"]
	bad.moves.bump.hit = 0
	bad.items.tea.erase("price")
	bad.creatures.eel["evolve"] = {"to": "whale", "level": 5}
	var found := "\n".join(MonData.from_dict(bad).problems())
	for word: String in ["cub learns unknown move", "bud has a base value", "both strong", "hit must be", "tea has no price", "eel changes into nothing"]:
		check(found.contains(word), "problems() finds: %s" % word)


func _numbers() -> void:
	check(book.chart("hot", "green") == 8 and book.chart("green", "hot") == 2 and book.chart("hot", "hot") == 4, "chart: double, half, even")
	check(book.effect("hot", ["green", "green"]) == 16 and book.effect("hot", ["green", "wet"]) == 4, "two types multiply")
	check(MonBeast.stat_value(true, 50, 8, 50) == 114 and MonBeast.stat_value(false, 50, 8, 50) == 59, "stats at level 50: 114 health, 59 force")
	# (2*50/5+2)=22 * 60 * 100 / 100 / 50 = 26, + 2 = 28
	check(MonBattle.damage(50, 60, 100, 100, false, 4, false, 100) == 28, "plain damage is 28")
	check(MonBattle.damage(50, 60, 100, 100, true, 4, false, 100) == 42, "same type x 1.5 is 42")
	check(MonBattle.damage(50, 60, 100, 100, true, 8, false, 100) == 84, "same type and double is 84")
	check(MonBattle.damage(50, 60, 100, 100, false, 2, false, 85) == 11, "half with the lowest roll is 11")
	check(MonBattle.damage(50, 60, 100, 100, false, 4, true, 100) == 42, "a critical hit x 1.5 is 42")
	check(MonBattle.damage(1, 1, 1, 200, false, 1, false, 85) == 1, "damage is never below 1")
	check(MonBattle.staged(100, 1) == 150 and MonBattle.staged(100, -2) == 50 and MonBattle.staged(100, 6) == 400, "stages 3/2, 2/4, 8/2")
	check(MonData.exp_for(10) == 1000 and MonData.exp_for(20) == 8000, "cubic experience")
	check(MonBattle.points_for(beast("bear", 7), false) == 140 and MonBattle.points_for(beast("bear", 7), true) == 210, "points 140 wild, 210 owned")
	var rolls := {}
	for s in 400:
		var fight := MonBattle.new(one(beast("cub", 50, ["bump"])), one(beast("eel", 50, ["bump"])), s)
		for e in fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0}):
			if e.id == "damage" and e.who == 1 and not e.crit:
				rolls[e.from - e.hp] = true
	var low := MonBattle.damage(50, 40, 59, 59, false, 8, false, 85)
	var high := MonBattle.damage(50, 40, 59, 59, false, 8, false, 100)
	check(rolls.keys().min() == low and rolls.keys().max() == high, "rolls go from %d to %d" % [low, high])


func _order() -> void:
	var slow := beast("bud", 10, ["bump"])
	var fast := beast("eel", 10, ["bump"])
	var fight := MonBattle.new(one(slow), one(fast), 3)
	check(fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})[0].who == 1, "the faster one strikes first")
	slow.learn("quick", 0)
	check(fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})[0].who == 0, "a quick move beats speed")
	var firsts := [0, 0]
	for s in 400:
		var even := MonBattle.new(one(beast("cub", 10)), one(beast("cub", 10)), s)
		firsts[even.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})[0].who] += 1
	check(absi(firsts[0] - 200) < 45, "even speed is a coin: %s of 400" % [firsts])


func _status() -> void:
	var fight := MonBattle.new(one(beast("cub", 20, ["scorch", "bump"])), one(beast("bud", 20, ["bump"])), 5)
	var plain := fight.expected(1, "bump")
	var log := fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})
	var foe := fight.sides[1].beast()
	check(foe.status == "burn" and "ache" in ids(log) and foe.max_hp() - foe.hp == maxi(1, foe.max_hp() / 16), "burn takes a sixteenth each turn")
	check(fight.expected(1, "bump") == maxi(1, plain * 3 / 4), "burn weakens body moves")
	check(not fight.give_status(1, "sleep"), "one status at a time")
	check(not fight.give_status(0, "burn"), "a hot creature never burns")
	fight = MonBattle.new(one(beast("bud", 20, ["prick"])), one(beast("cub", 20, ["bump"])), 5)
	fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})
	foe = fight.sides[1].beast()
	check(foe.max_hp() - foe.hp == foe.max_hp() / 8, "thorns take an eighth")
	var speed := fight.stat(0, "speed")
	fight.give_status(0, "chill")
	check(fight.stat(0, "speed") == speed / 2, "chill halves speed")
	var stuck := 0
	var naps := {}
	for s in 600:
		var cold := MonBattle.new(one(beast("cub", 20, ["bump"])), one(beast("cub", 20, ["brace"])), s)
		cold.give_status(0, "chill")
		stuck += ids(cold.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})).count("stuck")
		var nap := MonBattle.new(one(beast("cub", 20, ["bump"])), one(beast("cub", 20, ["brace"])), s)
		nap.give_status(0, "sleep")
		var lost := 0
		while "asleep" in ids(nap.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})):
			lost += 1
		naps[lost] = naps.get(lost, 0) + 1
	near(stuck / 600.0, 0.25, 0.05, "chill stops a quarter of the moves")
	check(naps.keys().min() == 1 and naps.keys().max() == 3, "sleep costs 1 to 3 turns %s" % [naps])
	fight = MonBattle.new(one(beast("cub", 20, ["brace"])), one(beast("bud", 20, ["brace"])), 5)
	var before := fight.expected(1, "bump")
	fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})
	check(fight.sides[0].stages.guard == 2 and fight.expected(1, "bump") < before, "a stage up lowers the damage")
	_critical()


## A critical hit looks past what would weaken it (own attack lowered, foe's guard raised) but keeps what helps it.
func _critical() -> void:
	for row: Array in [["bump", "force", "guard"], ["flare", "voice", "calm"]]:
		var fight := MonBattle.new(one(beast("cub", 30)), one(beast("cub", 30)), 5)
		var mine: Dictionary = fight.sides[0].stages
		var yours: Dictionary = fight.sides[1].stages
		var move: String = row[0]
		var plain := fight.expected(0, move, 100)
		var crit := fight.expected(0, move, 100, true)
		mine[row[1]] = -3
		check(fight.expected(0, move, 100) < plain and fight.expected(0, move, 100, true) == crit, "%s: a critical hit ignores lowered %s" % [move, row[1]])
		mine[row[1]] = 0
		yours[row[2]] = 3
		check(fight.expected(0, move, 100) < plain and fight.expected(0, move, 100, true) == crit, "%s: a critical hit ignores raised %s" % [move, row[2]])
		yours[row[2]] = -2
		check(fight.expected(0, move, 100, true) > crit, "%s: a critical hit keeps lowered %s of the foe" % [move, row[2]])
		yours[row[2]] = 0
		mine[row[1]] = 2
		check(fight.expected(0, move, 100, true) > crit, "%s: a critical hit keeps raised %s" % [move, row[1]])


func _items_and_levels() -> void:
	var b := beast("cub", 5)
	b.hp = 5
	b.status = "burn"
	check(b.use("tea") and b.hp == mini(25, b.max_hp()), "tea heals 20")
	check(b.use("drop") and b.status == "" and not b.use("drop"), "a drop cures, once")
	b.hp = 0
	check(not b.use("tea") and b.use("bell") and b.hp == b.max_hp() / 2, "tea does not wake the fallen, a bell does")
	b.moves[0].breath = 0
	check(b.use("mint") and b.moves[0].breath == 10 and not beast("cub", 5).use("mint"), "mint gives breath back")
	b = beast("cub", 5)
	var told := b.gain(MonData.exp_for(8) - MonData.exp_for(5))
	check(b.level == 8 and ids(told).count("level") == 3, "three levels at once")
	check(ids(told) == ["level", "learned", "level", "learned", "level", "learn_full"], "levels 6, 7, 8: two moves fit, the fifth asks: %s" % [ids(told)])
	b.learn("sip", 1)
	check(b.moves.size() == 4 and b.knows("sip") and not b.knows("flare"), "the new move takes the place of an old one")
	check(b.ready_for() == "", "not ready to change at 8")
	b.gain(MonData.exp_for(10) - MonData.exp_for(8))
	b.hp -= 3
	check(b.ready_for() == "bear" and ids(b.evolve()) == ["learn_full"], "at 10 it changes and the new form offers a move")
	check(b.kind == "bear" and b.hp == b.max_hp() - 3 and b.info().base[0] == 70, "the change keeps the wounds and raises the stats")
	var back := MonBeast.from_dict(book, JSON.parse_string(JSON.stringify(b.to_dict())))
	check(back.to_dict() == b.to_dict() and back.stats == b.stats, "a creature survives JSON")
	check(MonBeast.from_dict(book, {"kind": "ghost"}) == null, "an unknown creature is refused")
	var tired := beast("cub", 10, ["bump"])
	tired.moves[0].breath = 0
	var fight := MonBattle.new(one(tired), one(beast("bud", 10)), 1)
	var log := fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})
	check(log.any(func(e: Dictionary) -> bool: return e.id == "move" and e.move == "flail") and "recoil" in ids(log), "without breath it flails and hurts itself")


func _switching() -> void:
	var party: Array[MonBeast] = [beast("cub", 5), beast("eel", 5)]
	party[0].hp = 1
	var fight := MonBattle.new(party, one(beast("bud", 30, ["bump"])), 9)
	var log := fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})
	check("fall" in ids(log) and fight.needs_new(0) and not fight.needs_new(1), "after a fall the side needs a new one")
	check(fight.turn({"do": "run"}, {"do": "run"}).is_empty(), "no turn before that")
	check(ids(fight.replace(0, 1)) == ["send"] and fight.phase == MonBattle.Phase.CHOOSE, "the next one comes and the battle goes on")
	log = fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})
	while fight.phase == MonBattle.Phase.CHOOSE:
		log = fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})
	check(fight.winner == 1 and log[-1].id == "end", "nobody left: the other side wins")
	party = [beast("cub", 9), beast("eel", 9), beast("bud", 9)]
	fight = MonBattle.new(party, one(beast("bud", 5)), 9)
	fight.turn({"do": "switch", "to": 1}, {"do": "move", "slot": 0})
	check(fight.sides[0].active == 1, "a switch goes first")
	fight.sides[1].beast().hp = 1
	var was := party[2].points
	log = fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})
	check(ids(log).count("points") == 2 and party[2].points == was, "those who met the fallen one share the points, the bench gets none")
	fight = MonBattle.new([beast("cub", 9), beast("eel", 9)] as Array[MonBeast], one(beast("bud", 5)), 9)
	fight.bench_percent = 50
	fight.sides[1].beast().hp = 1
	log = fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0}).filter(func(e: Dictionary) -> bool: return e.id == "points")
	check(log.size() == 2 and log[1].amount == log[0].amount / 2, "a game can let the bench learn half")
	for percent: int in [100, 250]:
		fight = MonBattle.new(one(beast("cub", 9)), one(beast("bud", 5)), 9)
		fight.learn_percent = percent
		fight.sides[1].beast().hp = 1
		var fallen := fight.sides[1].beast()
		log = fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0}).filter(func(e: Dictionary) -> bool: return e.id == "points")
		check(log.size() == 1 and log[0].amount == MonBattle.points_for(fallen, true) * percent / 100, "a game can teach at %d percent" % percent)


func _catching() -> void:
	var b := beast("cub", 10)
	var full := MonBattle.catch_permille(b, 100, true)
	b.hp = 1
	var low := MonBattle.catch_permille(b, 100, true)
	check(low > full * 2 and MonBattle.catch_permille(b, 100, false) < low / 2, "low health and the right song help: %d, %d" % [full, low])
	b.status = "sleep"
	check(MonBattle.catch_permille(b, 100, false) > MonBattle.catch_permille(beast("bear", 10), 150, true), "sleep and an easy kind help")
	for fits: bool in [true, false]:
		var got := 0
		var odds := 0
		for s in 3000:
			var w := beast("cub", 10, ["bump"])
			w.hp = w.max_hp() / 2
			var fight := MonBattle.new(one(beast("eel", 10)), one(w), s, true)
			fight.mood = "restless"
			odds = MonBattle.catch_permille(w, 100, fits)
			fight.turn({"do": "sing", "reed": "reed", "song": "slow" if fits else "low"}, {"do": "move", "slot": 0})
			got += 1 if fight.caught == w else 0
		near(got / 3000.0, odds / 1000.0, 0.03, "3000 songs, fitting %s" % fits)
	var owned := MonBattle.new(one(beast("cub", 9)), one(beast("cub", 9)), 1, false)
	check(not owned.can_choose(0, {"do": "sing", "reed": "reed", "song": "slow"}) and not owned.can_choose(0, {"do": "run"}), "no songs for creatures of others, no running from people")
	var wild := MonBattle.new(one(beast("eel", 9)), one(beast("bud", 9)), 1, true)
	check(wild.turn({"do": "run"}, {"do": "move", "slot": 0})[-1].id == "end" and wild.winner == 2, "a faster creature always gets away")
	for row: Array in [["eel", "bud"], ["cub", "cub"], ["bud", "eel"]]:
		var away := 0
		var odds := 0
		for s in 600:
			var chase := MonBattle.new(one(beast(row[0], 9, ["bump"])), one(beast(row[1], 9, ["bump"])), s, true)
			odds = mini(100, chase.stat(0, "speed") * 100 / chase.stat(1, "speed"))
			away += 1 if ids(chase.turn({"do": "run"}, {"do": "move", "slot": 0})).has("run") else 0
		if row[0] == "bud":
			check(odds < 100, "the slow one is slow: %d" % odds)
			near(away / 600.0, odds / 100.0, 0.06, "a slower creature gets away by its share of the speed")
		else:
			check(away == 600, "%s from %s: away 600 times of 600 (%d)" % [row[0], row[1], away])


func _same_seed() -> void:
	var logs: Array[String] = []
	for s: int in [11, 11, 12]:
		var all: Array = []
		var a: Array[MonBeast] = [beast("cub", 12), beast("eel", 12)]
		var b: Array[MonBeast] = [beast("bud", 12), beast("bear", 12)]
		var fight := MonBattle.new(a, b, s)
		for t in 60:
			for who in 2:
				if fight.needs_new(who):
					all.append(fight.replace(who, MonAi.next_one(fight, who, 2)))
			all.append(fight.turn(MonAi.choose(fight, 0, 1), MonAi.choose(fight, 1, 2)))
		logs.append(JSON.stringify(all))
		check(fight.phase == MonBattle.Phase.OVER, "battle with seed %d ends in %d turns" % [s, fight.turns])
	check(logs[0] == logs[1] and logs[0] != logs[2], "the same seed gives the same battle, another one does not")


func _soothe() -> void:
	var fight := MonBattle.new(one(beast("bear", 60, ["brace"])), one(beast("bud", 5, ["bump"])), 4, true)
	fight.soothe = true
	fight.sides[0].beast().learn("bump", 0)
	fight.turn({"do": "move", "slot": 0}, {"do": "move", "slot": 0})
	check(fight.sides[1].beast().hp == 1 and fight.phase == MonBattle.Phase.CHOOSE, "a soothe battle cannot be won by force")
	var fit := {}
	for song: String in book.songs:
		fit[book.songs[song]] = song
	fight.turn({"do": "sing", "song": fit[fight.mood]}, {"do": "move", "slot": 0})
	check(fight.trust == 1, "a fitting song builds trust")
	var wrong: String = book.songs.keys().filter(func(s: String) -> bool: return book.songs[s] != fight.mood)[0]
	fight.turn({"do": "sing", "song": wrong}, {"do": "move", "slot": 0})
	check(fight.trust == 0, "a wrong one loses it")
	for i in 4:
		fight.turn({"do": "sing", "song": fit[fight.mood]}, {"do": "move", "slot": 0})
	check(fight.winner == 0 and fight.phase == MonBattle.Phase.OVER, "four fitting songs calm it")
