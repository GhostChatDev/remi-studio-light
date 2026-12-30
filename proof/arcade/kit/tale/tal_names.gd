class_name TalNames
extends RefCounted
## Looks whether every name in the data exists: items, foes, rooms, people, talks, letters of a map, and every word in the language file.
##   TalNames.problems(book) -> what is wrong          TalNames.hints(book) -> what is worth a look           all in plain sentences with the place

const WORDS_OF: Dictionary = {"items": "item", "people": "person", "foes": "foe", "quests": "quest", "rooms": "room", "areas": "area", "shops": "shop"}


static func problems(book: TalBook) -> Array[String]:
	var out: Array[String] = []
	var all := {"book": book.book, "items": {"slots": book.slots, "items": book.items, "patterns": book.patterns}, "people": {"people": book.people}, "quests": {"quests": book.quests},
		"foes": {"foes": book.foes}, "shops": {"shops": book.shops}, "levels": book.levels, "world": {"areas": book.areas, "rooms": book.rooms}, "remarks": {"remarks": book.remarks}}
	for file: String in all:
		_row(all[file], file, file + ".json", book, out)
	out.append_array(book.talks.problems(book))
	for id: String in book.quests:
		_quest(id, book, out)
	for id: String in book.rooms:
		_room(id, book, out)
	_fields(book, out)
	_people(book, out)
	_crowded(book, out)
	_circles(book, out)
	_words(book, out)
	return out


## Goes through a row by the table TalForm and looks up every name in it.
static func _row(row: Dictionary, part: String, at: String, book: TalBook, out: Array[String]) -> void:
	for word: String in row:
		if not TalForm.PARTS[part].has(word):
			continue
		var kind: String = TalForm.PARTS[part][word][0]
		var head := kind.get_slice(" ", 0)
		var rest := kind.substr(head.length() + 1)
		var here := "%s, %s" % [at, word]
		match head:
			"row": _row(row[word], rest, here, book, out)
			"rows":
				for i in row[word].size():
					_row(row[word][i], rest, "%s %d" % [here, i + 1], book, out)
			"table":
				for id: String in row[word]:
					_row(row[word][id], rest, "%s \"%s\"" % [at, id], book, out)
			"list", "count":
				if rest != "text" and rest != "letter":
					for name_: String in row[word]:
						_name(rest, name_, here, book, out)
			"ask":
				for p in TalAsk.problems(row[word], book):
					out.append("%s: %s" % [here, p])
			"does":
				for order: String in row[word]:
					for p in TalDo.problems(order, book):
						out.append("%s: %s" % [here, p])
			"whole", "number", "text", "yes", "colour", "any", "pair", "letter": pass
			_:
				if row[word] != "":
					_name(head, row[word], here, book, out)


static func _name(kind: String, name_: String, at: String, book: TalBook, out: Array[String]) -> void:
	var no := book.unknown(kind, name_)
	if no != "":
		out.append("%s: %s" % [at, no])


static func _quest(id: String, book: TalBook, out: Array[String]) -> void:
	var q: Dictionary = book.quests[id]
	if q.steps.is_empty():
		out.append("quest %s: it has no steps, so it is done as soon as it begins" % id)
	for i in q.steps.size():
		var here := "quest %s, step %d" % [id, i + 1]
		if q.steps[i].aims.is_empty():
			out.append("%s: it has no aims, so nobody sees it" % here)
		for a: Dictionary in q.steps[i].aims:
			_name(TalForm.AIMS.get(a.do, "item"), str(a.what), "%s, %s" % [here, a.do], book, out)
			if a.do == "bring" and a.to == "":
				out.append("%s: bring needs \"to\", the person who gets it" % here)
			if a.do in ["reach", "clear"] and a.n != 1:
				out.append("%s: %s has no number, leave out \"n\"" % [here, a.do])
	if q.surprise.after > q.steps.size():
		out.append("quest %s: its surprise comes after step %d, but there are only %d" % [id, q.surprise.after, q.steps.size()])


# --- rooms and letters -----------------------------------------------------------------------------------------------------------------------------

static func letters(room: Dictionary) -> Dictionary:
	var out := {}
	for line: String in room.map:
		for c in line:
			if not ActMap.SIGNS.has(c):
				out[c] = out.get(c, 0) + 1
	return out


static func _room(id: String, book: TalBook, out: Array[String]) -> void:
	var r: Dictionary = book.rooms[id]
	var at := "room %s" % id
	if r.area == "":
		out.append("%s: it needs an \"area\"" % at)
	if r.size[0] < 1 or r.size[1] < 1:
		out.append("%s: its size on the map is at least [1, 1]" % at)
	var used := {}
	for part: String in ["doors", "chests", "finds", "foes"]:
		for letter: String in r[part]:
			_letter(id, letter, part, used, book, out)
	for letter: String in r.stones:
		_letter(id, letter, "stones", used, book, out)
	for letter: String in r.doors:
		var d: Dictionary = r.doors[letter]
		if d.to == "":
			out.append("%s, door %s: it leads nowhere, \"to\" is missing" % [at, letter])
		elif book.rooms.has(d.to) and not has_letter(book.rooms[d.to], d.letter if d.letter != "" else "P"):
			out.append("%s, door %s: it leads to the letter \"%s\" of %s, but that is not on its map" % [at, letter, d.letter, d.to])
	for letter: String in r.foes:
		if r.foes[letter].who.is_empty():
			out.append("%s, foes %s: nobody is in it, \"who\" is empty" % [at, letter])
	if not r.map.is_empty():
		for p in ActMap.problems(r.map):
			if not "start P" in p:
				out.append("%s, map: %s" % [at, p])


static func has_letter(room: Dictionary, letter: String) -> bool:
	return room.map.is_empty() or letters(room).has(letter)


static func _letter(room: String, letter: String, part: String, used: Dictionary, book: TalBook, out: Array[String]) -> void:
	var r: Dictionary = book.rooms[room]
	if ActMap.SIGNS.has(letter) or letter.length() != 1:
		out.append("room %s, %s: \"%s\" can't be a place, take one letter or digit (but not v)" % [room, part, letter])
	elif not has_letter(r, letter):
		out.append("room %s, %s: the letter \"%s\" is not on its map" % [room, part, letter])
	elif not r.map.is_empty() and letters(r)[letter] > 1:
		out.append("room %s, %s: the letter \"%s\" stands %d times on its map, only the first one counts" % [room, part, letter, letters(r)[letter]])
	if used.has(letter):
		out.append("room %s: the letter \"%s\" is used by %s and by %s" % [room, letter, used[letter], part])
	used[letter] = part


## Two rooms on the same field of the map.
static func _fields(book: TalBook, out: Array[String]) -> void:
	var taken := {}
	for id: String in book.rooms:
		var r: Dictionary = book.rooms[id]
		for x in r.size[0]:
			for y in r.size[1]:
				var f := Vector2i(r.at[0] + x, r.at[1] + y)
				if taken.has(f):
					out.append("room %s: on the map it lies over %s, at field %d, %d" % [id, taken[f], f.x, f.y])
					return
				taken[f] = id


static func _people(book: TalBook, out: Array[String]) -> void:
	for id: String in book.people:
		var p: Dictionary = book.people[id]
		if id in [book.book.hero, book.book.companion]:
			continue
		if p.talks.is_empty():
			out.append("person %s: has no lines, \"talks\" is empty" % id)
		elif p.talks[-1].when != "" or p.talks[-1].once:
			out.append("person %s: the last line under \"talks\" needs neither \"when\" nor \"once\", or there are times when nobody answers" % id)
		for part: String in ["talks", "places"]:
			_hidden(id, part, p[part], out)
		if p.places.is_empty():
			out.append("person %s: is nowhere, \"places\" is empty" % id)
		for place: Dictionary in p.places:
			if book.rooms.has(place.room) and not has_letter(book.rooms[place.room], place.letter):
				out.append("person %s: the letter \"%s\" is not on the map of %s" % [id, place.letter, place.room])
			for thing: String in ["doors", "chests", "finds", "stones"]:
				if book.rooms.has(place.room) and place.letter in book.rooms[place.room][thing]:
					out.append("person %s: at \"%s\" in %s stands one of the %s, only one of the two can be used" % [id, place.letter, place.room, thing])
	for id: String in book.shops:
		if book.shops[id].sells.is_empty() and book.shops[id].pays <= 0.0:
			out.append("shop %s: it neither sells nor buys" % id)
		if book.shops[id].pays > 1.0 or book.shops[id].fills > 0 and book.shops[id].asks < book.shops[id].pays:
			out.append("shop %s: pays more for a thing than it asks for it, so one could buy and sell for ever" % id)


## Only the first line that fits counts: below one without "when" nothing is ever reached.
static func _hidden(id: String, part: String, rows: Array, out: Array[String]) -> void:
	for i in rows.size() - 1:
		if rows[i].when == "" and not rows[i].get("once", false):
			out.append("person %s: line %d under \"%s\" is never reached, for line %d has no \"when\". Put that one last" % [id, i + 2, part, i + 1])
			return


## Two people at one letter at the same time: only one of them would be seen. Looked at for each time of day; other conditions may be true or not.
static func _crowded(book: TalBook, out: Array[String]) -> void:
	var told := {}
	for time: String in TalForm.TIMES:
		var at := {}
		for id: String in book.people:
			var spot := _stands(book.people[id].places, time)
			if spot != "" and at.has(spot) and not told.has(spot):
				told[spot] = true
				out.append("%s and %s both stand at \"%s\" in %s (%s), only one of them would be seen" % [at[spot], id, spot.get_slice(" ", 1), spot.get_slice(" ", 0), time])
			at[spot] = id


## "room letter" where one is for sure at that time, or "" when it depends on something else.
static func _stands(places: Array, time: String) -> String:
	for p: Dictionary in places:
		var asks := TalAsk.parts(p.when)
		if asks.any(func(a: Dictionary) -> bool: return a.word == "time" and (a.args == [time]) == a.not):
			continue
		return "%s %s" % [p.room, p.letter] if p.room != "" and asks.all(func(a: Dictionary) -> bool: return a.word == "time") else ""
	return ""


## A talk that leads back to itself with no answer on the way never ends. And a remark can't wait for an answer.
static func _circles(book: TalBook, out: Array[String]) -> void:
	for id: String in book.talks.talks:
		var seen := [id]
		var to := _leads(book, id)
		while to != "" and not to in seen:
			seen.append(to)
			to = _leads(book, to)
		if to == id:
			out.append("%s, line %d: \"%s\" goes round in a circle and never ends, for there is no answer on the way (%s)" % [book.talks.file, book.talks.at[id], id, " -> ".join(seen + [id])])
	for r: Dictionary in book.remarks:
		TalScript.each(book.talks.talks.get(r.talk, []), func(l: Dictionary) -> void:
			if l.k == "choose":
				out.append("remarks.json: the talk \"%s\" has answers (line %d), but nobody can answer a remark while she walks" % [r.talk, l.n]))


## The talk that always comes after this one, or "".
static func _leads(book: TalBook, id: String) -> String:
	for l: Dictionary in book.talks.talks.get(id, []):
		if l.k in ["go", "choose"]:
			return l.to if l.k == "go" else ""
	return ""


# --- words -----------------------------------------------------------------------------------------------------------------------------------------

## Every word that a player may see, by the rule of names.
static func words_needed(book: TalBook) -> Array[String]:
	var out: Array[String] = ["title"]
	for part: String in WORDS_OF:
		for id: String in book.get(part):
			out.append("%s.%s" % [WORDS_OF[part], id])
	for id: String in book.quests:
		for i in book.quests[id].steps.size():
			out.append("quest.%s.%d" % [id, i + 1])
		out.append("quest.%s.done" % id)
	for s: String in book.slots:
		out.append("slot." + s)
	for s: String in book.book.skills:
		out.append("skill." + s)
	for id: String in book.talks.talks:
		TalScript.each(book.talks.talks[id], func(l: Dictionary) -> void:
			if l.k in ["say", "answer"] and TalTalk._is_id(l.text):
				out.append(l.text))
	return out


static func _words(book: TalBook, out: Array[String]) -> void:
	var file := book.words.file.get_file()
	for id in words_needed(book):
		if not book.words.has(id):
			out.append("%s: \"%s\" is missing" % [file, id])


## An order below an answer, but without its tab: then it is done whatever she says.
static func _beside(book: TalBook, lines: Array, out: Array[String]) -> void:
	for i in lines.size():
		var l: Dictionary = lines[i]
		if l.k == "choose" and i + 1 < lines.size() and lines[i + 1].k == "do" and l.of[-1].lines.is_empty():
			out.append("%s, line %d: \"* %s\" is done whatever she answers. If it belongs to the answer above, it needs one tab more in front" % [book.talks.file, lines[i + 1].n, lines[i + 1].order])
		if l.k == "if":
			_beside(book, l.lines, out)
			_beside(book, l.other, out)
		elif l.k == "choose":
			for a: Dictionary in l.of:
				_beside(book, a.lines, out)


static func hints(book: TalBook) -> Array[String]:
	var out: Array[String] = []
	var plain := [0, 0]
	for id: String in book.talks.talks:
		TalScript.each(book.talks.talks[id], func(l: Dictionary) -> void:
			if l.k in ["say", "answer"] and not TalTalk._is_id(l.text):
				plain[0] += 1
				plain[1] = l.n if plain[1] == 0 else plain[1])
		_beside(book, book.talks.talks[id], out)
	if plain[0] > 0:
		out.append("%d lines in talks.txt have their words in them (the first is line %d). That works; pull=1 moves them into %s, so the game can be translated" % [plain[0], plain[1], book.words.file.get_file()])
	var needed := {}
	for id in words_needed(book):
		needed[id] = true
	for id: String in book.words.all:
		var kind := id.get_slice(".", 0)
		if kind in WORDS_OF.values() and not needed.has(id) and not id.ends_with(".says"):
			out.append("%s: \"%s\" belongs to nothing any more" % [book.words.file.get_file(), id])
	for id: String in book.items:
		var it: Dictionary = book.items[id]
		if it.kind == "gear" and TalForm.STATS.all(func(s: String) -> bool: return it[s] == 0):
			out.append("item %s: gear without a number does nothing" % id)
		if it.kind == "gear" and it.slot == "":
			out.append("item %s: gear needs a \"slot\"" % id)
		if it.kind == "food" and it.heals <= 0:
			out.append("item %s: food that heals nothing" % id)
	for id: String in book.quests:
		if book.quests[id].surprise.talk == "" and book.quests[id].surprise.does.is_empty():
			out.append("quest %s: no surprise yet. One small thing nobody expects makes a job worth remembering" % id)
	return out
