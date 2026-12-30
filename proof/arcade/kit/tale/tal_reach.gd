class_name TalReach
extends RefCounted
## Plays an adventure through on paper: which rooms, things, talks and quests can be reached at all. What stays out of reach is told with the reason.
##   var reach := TalReach.new(book); print("\n".join(reach.problems()))          reach.items, .rooms, .done ...
## It is kind: everything that could happen does happen, "not ..." always holds, a day goes by. So what it calls wrong is wrong for sure;
## whether a jump is too high, or a player shuts herself out by a choice, it can't see. A bot that plays the game can.

var book: TalBook
var rooms: Dictionary = {}               # everything that can be reached: name -> true
var foes: Dictionary = {}
var talks: Dictionary = {}
var flags: Dictionary = {}
var skills: Dictionary = {}
var patterns: Dictionary = {}
var opened: Dictionary = {}              # chests, things, doors with a lock
var shops: Dictionary = {}
var makers: Dictionary = {}              # who opens the crafting; "" = anybody
var made: Dictionary = {}
var started: Dictionary = {}
var at: Dictionary = {}                  # quest -> steps that can be done
var done: Dictionary = {}
var items: Dictionary = {}               # item -> {source: how many}; ENDLESS for what comes again and again
var _groups: Dictionary = {}             # "room.letter.foe" -> [foe, how many], so that two groups are added up
var _again: bool = false                 # the talk that is read now can be heard as often as one likes

const ENDLESS: int = 1000000


func _init(of: TalBook) -> void:
	book = of
	var s: Dictionary = book.book.start
	rooms[s.room] = true
	for item: String in s.items:
		_gain(item, "the beginning", s.items[item])
	for item: String in s.wears:
		_gain(item, "the beginning", 1)
	_order(s.does, "the beginning")
	var before := -1
	while _size() != before:
		before = _size()
		_round()


func _size() -> int:
	var n := 0
	for d: Dictionary in [rooms, _groups, talks, flags, skills, patterns, opened, shops, makers, made, started, done] + items.values():
		n += d.size()
	return n + at.values().reduce(func(a: int, b: int) -> int: return a + b, 0)


func _round() -> void:
	for id: String in rooms.keys():
		if book.rooms.has(id):
			_in_room(id)
	foes.clear()
	for group: Array in _groups.values():
		foes[group[0]] = mini(foes.get(group[0], 0) + group[1], ENDLESS)
	for id: String in book.people:
		if person_there(id):
			for l: Dictionary in book.people[id].talks:
				_again = l.when == "" and not l.once
				if can(l.when):
					_talk(l.talk)
				if _again:                           # what stands below it is never said
					break
			_again = false
	for r: Dictionary in book.remarks:
		if can(r.when) and (r.room == "" or rooms.has(r.room)):
			_talk(r.talk)
	for id: String in shops:
		if book.shops.has(id):
			for item: String in book.shops[id].sells:
				_gain(item, "shop " + id, ENDLESS)
	for id: String in patterns:
		if can_make(id):
			made[book.patterns[id].makes] = true
			_gain(book.patterns[id].makes, "pattern " + id, ENDLESS)
	for id: String in started.keys():
		if book.quests.has(id):
			_quest(id)


func _gain(item: String, from: String, n: int) -> void:
	if not items.has(item):
		items[item] = {}
	items[item][from] = maxi(items[item].get(from, 0), n)


## How many of a thing there can be at most.
func amount(item: String) -> int:
	return mini(items.get(item, {}).values().reduce(func(a: int, b: int) -> int: return a + b, 0), ENDLESS)


func _in_room(id: String) -> void:
	var r: Dictionary = book.rooms[id]
	for letter: String in r.doors:
		var d: Dictionary = r.doors[letter]
		if can_pass(id, letter):
			rooms[d.to] = true
			opened["%s.%s" % [id, letter]] = true
	for letter: String in r.foes:
		if can(r.foes[letter].when):
			for foe: String in r.foes[letter].who:
				_groups["%s.%s.%s" % [id, letter, foe]] = [foe, r.foes[letter].who.count(foe) if r.foes[letter].once else ENDLESS]
				for d: Dictionary in book.foes.get(foe, {"drops": []}).drops:
					if d.chance > 0.0 or d.sure_after > 0:
						_gain(d.item, "foe " + foe, ENDLESS)
	for letter: String in r.chests:
		var c: Dictionary = r.chests[letter]
		if can(c.when) and (c.key == "" or amount(c.key) > 0):
			var from := "chest %s.%s" % [id, letter]
			for item: String in c.items:
				_gain(item, from, c.items[item])
			for p: String in c.patterns:
				patterns[p] = true
			_open(id, letter, c)
	for letter: String in r.finds:
		var f: Dictionary = r.finds[letter]
		if can(f.when):
			if f.item != "":
				_gain(f.item, "%s.%s" % [id, letter], ENDLESS if f.again else f.n)
			_open(id, letter, f)


func _open(room: String, letter: String, c: Dictionary) -> void:
	opened["%s.%s" % [room, letter]] = true
	_order(c.does, "%s.%s" % [room, letter])


func can_pass(room: String, letter: String) -> bool:
	var d: Dictionary = book.rooms[room].doors[letter]
	return opened.has("%s.%s" % [room, letter]) or can(d.needs) and (d.takes == "" or amount(d.takes) > 0)


func person_there(id: String) -> bool:
	for p: Dictionary in book.people.get(id, {"places": []}).places:
		if rooms.has(p.room) and can(p.when):
			return true
		if p.when == "":                             # what stands below it never counts
			return false
	return false


func can_make(id: String) -> bool:
	var p: Dictionary = book.patterns.get(id, {})
	return not p.is_empty() and (makers.has("") and p.at == "" or makers.has(p.at) or p.at == "" and not makers.is_empty()) and p.of.keys().all(func(i: String) -> bool: return amount(i) >= p.of[i])


# --- talks and orders ------------------------------------------------------------------------------------------------------------------------------

func _talk(id: String) -> void:
	if book.talks.talks.has(id):
		talks[id] = true
		_lines(book.talks.talks[id], id, {id: true})


func _lines(lines: Array, from: String, seen: Dictionary) -> void:
	for l: Dictionary in lines:
		match l.k:
			"do": _order([l.order], "talk %s, line %d" % [from, l.n])
			"if":
				if can(l.ask):
					_lines(l.lines, from, seen)
				_lines(l.other, from, seen)
			"choose":
				for a: Dictionary in l.of:
					if can(a.ask):
						_lines(a.lines, from, seen)
			"go":
				if not seen.has(l.to) and book.talks.talks.has(l.to):
					seen[l.to] = true
					talks[l.to] = true
					_lines(book.talks.talks[l.to], l.to, seen)


func _order(orders: Array, from: String) -> void:
	for order: String in orders:
		var w := TalDo.words_of(order)
		if w.size() < 2:
			if order.strip_edges() == "craft":
				makers[""] = true
			continue
		match w[0]:
			"start": started[w[1]] = true
			"give": _gain(w[1], from, ENDLESS if _again else int(w[2]) if w.size() > 2 else 1)
			"set": flags[w[1]] = true
			"learn": skills[w[1]] = true
			"pattern": patterns[w[1]] = true
			"open": opened[w[1]] = true
			"shop": shops[w[1]] = true
			"craft": makers[w[1]] = true
			"go": rooms[w[1]] = true
			"talk":
				if not talks.has(w[1]):
					_talk(w[1])


# --- conditions and quests -------------------------------------------------------------------------------------------------------------------------

func can(ask: String) -> bool:
	return TalAsk.parts(ask).all(func(p: Dictionary) -> bool: return p.not or why_not(p) == "")


## "" or why this part of a condition never holds.
func why_not(p: Dictionary) -> String:
	var a: String = p.args[0] if not p.args.is_empty() else ""
	var n := maxi(int(p.args[1]) if p.args.size() > 1 else 1, 1)
	var ok := true
	match p.word:
		"quest":
			match p.args[1] if p.args.size() > 1 else "":
				"on": ok = started.has(a)
				"done": ok = done.has(a)
				"at": ok = started.has(a) and at.get(a, 0) >= int(p.args[2] if p.args.size() > 2 else "1") - 1
		"has": return why_no_item(a, n)
		"wears": return why_no_item(a, 1)
		"level": ok = int(a) <= book.levels.most
		"knows": ok = skills.has(a)
		"pattern": ok = patterns.has(a)
		"heard": ok = talks.has(a)
		"seen": ok = rooms.has(a)
		"open": ok = opened.has(a)
		"beaten": ok = foes.get(a, 0) >= n
		"cleared": ok = why_not_clear(a) == ""
		"made": ok = made.has(a)
		"flag": ok = flags.has(a)
	if ok:
		return ""
	return WHY[p.word] % a if WHY.has(p.word) else "\"%s %s\" never comes true" % [p.word, " ".join(p.args)]


const WHY: Dictionary = {"knows": "nobody ever teaches \"%s\" (order: learn)", "pattern": "the pattern \"%s\" is nowhere to be found", "heard": "the talk \"%s\" is never heard", "seen": "the room \"%s\" can't be reached",
	"open": "\"%s\" can never be opened", "flag": "nothing ever sets \"%s\" (order: set)", "made": "\"%s\" can never be made", "beaten": "there are not so many \"%s\"", "level": "there is no level %s"}


func why_no_item(item: String, n: int) -> String:
	var all := amount(item)
	if all >= n:
		return ""
	return "no foe drops %s, no shop sells it, and it lies nowhere one can get to" % item if all == 0 else "%d %s are needed, but there are only %d in the whole game (%s)" % [n, item, all, ", ".join(items[item].keys())]


func why_not_clear(room: String) -> String:
	if not rooms.has(room):
		return "the room \"%s\" can't be reached" % room
	return "" if book.rooms[room].foes.values().any(func(f: Dictionary) -> bool: return can(f.when)) else "there are no foes in \"%s\"" % room


## "" or why this aim can never be done.
func why_no_aim(a: Dictionary) -> String:
	var what := str(a.what)
	match a.do:
		"hunt": return "" if foes.get(what, 0) >= a.n else "%s is in no room one can get to" % what if not foes.has(what) else "there are only %d %s in the whole game" % [foes[what], what]
		"find": return why_no_item(what, a.n)
		"bring": return why_no_item(what, a.n) if why_no_item(what, a.n) != "" else _why_nobody(a.to)
		"talk": return _why_nobody(what)
		"reach": return "" if rooms.has(what) else "the room \"%s\" can't be reached" % what
		"clear": return why_not_clear(what)
		"craft": return _why_not_made(what, a.n)
	return ""


func _why_nobody(person: String) -> String:
	return "" if person_there(person) else "%s is never anywhere one can get to" % person


func _why_not_made(item: String, _n: int) -> String:
	if made.has(item):
		return ""
	for id: String in book.patterns:
		if book.patterns[id].makes == item:
			return "%s can't be made: %s" % [item, _why_no_pattern(id)]
	return "there is no pattern that makes %s" % item


func _why_no_pattern(id: String) -> String:
	var p: Dictionary = book.patterns[id]
	if not patterns.has(id):
		return "its pattern \"%s\" is nowhere to be found (chest, quest or the order pattern)" % id
	for item: String in p.of:
		if why_no_item(item, p.of[item]) != "":
			return why_no_item(item, p.of[item])
	return "nobody opens the crafting for it%s (order: craft %s)" % [" at " + p.at if p.at != "" else "", p.at]


func _quest(id: String) -> void:
	var q: Dictionary = book.quests[id]
	if not can(q.needs) and not at.has(id):
		return
	var step: int = at.get(id, 0)
	while step < q.steps.size() and q.steps[step].aims.all(func(a: Dictionary) -> bool: return why_no_aim(a) == ""):
		_order(q.steps[step].does, "quest " + id)
		step += 1
		if q.surprise.after == step:
			_order(q.surprise.does, "quest " + id)
			if q.surprise.talk != "":
				_talk(q.surprise.talk)
		at[id] = step
	if step >= q.steps.size() and not done.has(id):
		done[id] = true
		for item: String in q.gives.items:
			_gain(item, "quest " + id, q.gives.items[item])
		for p: String in q.gives.patterns:
			patterns[p] = true
		for s: String in q.gives.skills:
			skills[s] = true
		_order(q.gives.does, "quest " + id)
		if q.then != "":
			started[q.then] = true


# --- what is wrong ---------------------------------------------------------------------------------------------------------------------------------

func problems() -> Array[String]:
	var out: Array[String] = []
	for id: String in book.quests:
		var no := why_no_quest(id)
		if no != "":
			out.append("quest %s can't be finished: %s" % [id, no])
	for id: String in book.patterns:
		if not can_make(id) or not patterns.has(id):
			out.append("pattern %s can't be made: %s" % [id, _why_no_pattern(id)])
	for id: String in book.rooms:
		for letter: String in book.rooms[id].doors:
			if rooms.has(id) and not can_pass(id, letter):
				out.append("room %s, door %s can never open: %s" % [id, letter, _why_shut(book.rooms[id].doors[letter])])
		if not rooms.has(id):
			out.append("room %s: nobody can get there" % id)
		for letter: String in book.rooms[id].chests:
			if rooms.has(id) and not opened.has("%s.%s" % [id, letter]):
				var c: Dictionary = book.rooms[id].chests[letter]
				out.append("room %s, chest %s can never be opened: %s" % [id, letter, why_ask(c.when) if not can(c.when) else why_no_item(c.key, 1)])
	for id: String in book.people:
		if not person_there(id) and not book.people[id].places.is_empty():
			out.append("person %s: %s" % [id, _why_nobody(id)])
	_used_up(out)
	return out


func why_no_quest(id: String) -> String:
	if done.has(id):
		return ""
	var q: Dictionary = book.quests[id]
	if not started.has(id):
		return "nothing begins it (order: start %s, or \"then\" of another quest)" % id
	if not can(q.needs) and not at.has(id):
		return why_ask(q.needs)
	var step: int = at.get(id, 0)
	for a: Dictionary in q.steps[step].aims:
		if why_no_aim(a) != "":
			return "step %d: %s" % [step + 1, why_no_aim(a)]
	return "step %d" % (step + 1)


func why_ask(ask: String) -> String:
	for p: Dictionary in TalAsk.parts(ask):
		if not p.not and why_not(p) != "":
			return why_not(p)
	return ""


func _why_shut(d: Dictionary) -> String:
	return why_ask(d.needs) if not can(d.needs) else why_no_item(d.takes, 1)


## Things that are given away more often than they exist: a key for two doors.
func _used_up(out: Array[String]) -> void:
	var uses := {}
	var note := func(item: String, n: int, where: String) -> void:
		if item != "":
			uses.get_or_add(item, []).append([n, where])
	for id: String in book.rooms:
		for letter: String in book.rooms[id].doors:
			note.call(book.rooms[id].doors[letter].takes, 1, "door %s.%s" % [id, letter])
		for letter: String in book.rooms[id].chests:
			note.call(book.rooms[id].chests[letter].key, 1, "chest %s.%s" % [id, letter])
	for id: String in book.quests:
		for s: Dictionary in book.quests[id].steps:
			for a: Dictionary in s.aims:
				if a.do == "bring":
					note.call(str(a.what), a.n, "quest " + id)
	for item: String in uses:
		var n: int = uses[item].reduce(func(sum: int, u: Array) -> int: return sum + u[0], 0)
		if n > amount(item) and uses[item].size() > 1:
			out.append("item %s: %d are used up (%s), but there are only %d" % [item, n, ", ".join(uses[item].map(func(u: Array) -> String: return u[1])), amount(item)])


## Talks nobody ever hears.
func hints() -> Array[String]:
	var out: Array[String] = []
	for id: String in book.talks.talks:
		if not talks.has(id):
			out.append("talks.txt, line %d: nobody ever hears \"%s\"" % [book.talks.at[id], id])
	return out
