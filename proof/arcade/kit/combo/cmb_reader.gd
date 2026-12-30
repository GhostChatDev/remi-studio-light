class_name CmbReader
extends RefCounted
## Reads the files of a fight, so that a slip of the pen never stops a game: what can't be used is told in a plain sentence, and the usual number takes its place.
##   var told := CmbReader.mend_list(data, usual)          data can be played afterwards; told: Array[String] of what was wrong
##   var foes := CmbReader.foes("res://game/foes.json")    {"kinds": {name: numbers}, "told": [...]}
## What a file may say stands in CmbWords. A word that is left out has its usual number and is no fault.

const TOP: Array[String] = ["format", "say", "title", "base", "foes", "words", "ground", "air", "moves", "timing", "quake", "bowl", "sparks", "spin", "counter"]
const NEEDED: Array[String] = ["clip", "weight", "damage", "startup", "active", "recovery", "reach", "high"]
const DUMMY: Dictionary = {"health": 999999, "damage": 0, "speed": 0.0, "keeps": 0.0, "strikes_from": 0.0, "rest": 99999, "patience": 16, "colour": "#b9a27a", "stands": true}
const BASES: Array[String] = ["painted", "pixel480", "blade", "gunner", "hunter", "runner"]


## {"data": Dictionary, "broken": String}: broken says why the file can't be read, with the line.
static func file(path: String) -> Dictionary:
	var json := JSON.new()
	if not FileAccess.file_exists(path):
		return {"data": {}, "broken": "there is no file %s" % path}
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return {"data": {}, "broken": "%s, line %d: %s (often a comma or a quote is missing there or just above)" % [path, json.get_error_line() + 1, json.get_error_message()]}
	if not json.data is Dictionary:
		return {"data": {}, "broken": "%s is no list of words" % path}
	return {"data": json.data, "broken": ""}


# --- the combo list --------------------------------------------------------------------------------------------------------------------------------

## `usual`: a list that is whole, for the parts that this one leaves out. Empty: the numbers of CmbWords.
static func mend_list(d: Dictionary, usual: Dictionary = {}) -> Array[String]:
	var told: Array[String] = []
	for word: String in d:
		if not word in TOP:
			told.append(_unknown("the list", word, _keys(TOP)))
	if d.has("base") and not d.base in BASES:
		told.append("base: \"%s\" is none of %s" % [d.base, ", ".join(BASES)])
		d.erase("base")
	for book: String in ["ground", "air"]:
		d[book] = _lines(d.get(book, {}), book, told)
	_moves(d, told)
	for word: String in ["timing", "quake", "bowl"]:
		d[word] = part(d.get(word, {}), CmbWords.parts()[word], word, told, usual.get(word, {}))
	_sparks(d, usual.get("sparks", {}), told)
	d.spin = part(d.get("spin", {}), CmbWords.SPIN, "spin", told, usual.get("spin", {}))
	d.spin.end = part(d.spin.end, CmbWords.END, "spin, end", told, usual.get("spin", {}).get("end", {}))
	_counter(d, usual.get("counter", {}), told)
	return told


static func _lines(from: Variant, book: String, told: Array[String]) -> Dictionary:
	var lines := _words(from, book, told)
	for row: String in lines.keys():
		if not lines[row] is String:
			told.append("%s, \"%s\": after the colon stands the name of a move, in quotes" % [book, row])
			lines.erase(row)
	return lines


static func _moves(d: Dictionary, told: Array[String]) -> void:
	d.moves = _words(d.get("moves", {}), "moves", told)
	if d.moves.is_empty():
		told.append("moves: there is no move in this list")
	for id: String in d.moves:
		var had: Dictionary = d.moves[id] if d.moves[id] is Dictionary else {}
		for word in NEEDED:
			if not had.has(word):
				told.append("%s: it needs \"%s\", %s" % [id, word, CmbWords.MOVES[word][3]])
		d.moves[id] = part(d.moves[id], CmbWords.MOVES, id, told)


static func _sparks(d: Dictionary, usual: Dictionary, told: Array[String]) -> void:
	d.sparks = part(d.get("sparks", {}), CmbWords.SPARKS, "sparks", told, usual if not usual.is_empty() else {"kinds": {"ember": {}}})
	if d.sparks.kinds.is_empty():
		told.append("sparks, kinds: there is no kind of spark in this list")
		d.sparks.kinds = {"ember": {}}
	for kind: String in d.sparks.kinds:
		d.sparks.kinds[kind] = part(d.sparks.kinds[kind], CmbWords.KIND, "spark " + kind, told)


static func _counter(d: Dictionary, usual: Dictionary, told: Array[String]) -> void:
	d.counter = part(d.get("counter", {}), CmbWords.COUNTER, "counter", told, usual)
	var rewards: Array = []
	for r: Variant in d.counter.rewards:
		if r is Dictionary and r.has("at"):
			rewards.append(part(r, CmbWords.REWARD, "counter, reward at %s" % r.at, told))
		else:
			told.append("counter: a reward needs \"at\", the number of hits")
	d.counter.rewards = rewards
	if not _numbers(d.counter.ranks):
		told.append("counter: ranks needs numbers in [ ], small ones first")
		d.counter.ranks = [0.0]


# --- foes ------------------------------------------------------------------------------------------------------------------------------------------

static func foes(path: String) -> Dictionary:
	var got := file(path)
	var told: Array[String] = []
	if got.broken != "":
		told.append(got.broken)
	var kinds := _words(got.data.get("kinds", {}), "kinds", told)
	if kinds.is_empty() and got.broken == "":
		told.append("kinds: there is no foe in %s" % path)
	if kinds.is_empty():
		kinds["grunt"] = {}
	kinds["dummy"] = got.data.get("dummy", DUMMY.duplicate(true))
	for name: String in kinds:
		kinds[name] = foe(kinds[name], name, told)
	return {"kinds": kinds, "told": told}


static func foe(from: Variant, name: String, told: Array[String]) -> Dictionary:
	var k := part(from, CmbWords.FOE, name, told)
	k.attack = part(k.attack, CmbWords.ATTACK, name + ", attack", told)
	for wrong in ActPattern.problems(k.attack):
		told.append("%s, attack: %s" % [name, wrong])
	if not k.attack.type in ActPattern.TYPES and not ActPattern.extra.has(k.attack.type):
		k.attack.type = "strike"
	for word: String in ["speed", "size"]:
		var n: Variant = k.attack.get("shot", {}).get(word, 1.0)
		if not (n is float or n is int):
			told.append("%s, shot: %s needs a number, without quotes" % [name, word])
			k.attack.shot.erase(word)
	return k


## Only some words of a foe, for one wave: what is wrong is left out.
static func over(from: Variant, whose: String, told: Array[String]) -> Dictionary:
	var out := {}
	var given := _words(from, whose, told)
	for word: String in given:
		if CmbWords.FOE.has(word):
			var kept: Variant = _value(given[word], CmbWords.FOE[word], whose, word, told)
			if kept != null:
				out[word] = kept
		else:
			told.append(_unknown(whose, word, CmbWords.FOE))
	if out.has("attack"):
		out.attack = part(out.attack, CmbWords.ATTACK, whose + ", attack", told)
	return out


# --- one part --------------------------------------------------------------------------------------------------------------------------------------

## The words of one part by their table: wrong ones are told and get what is usual, those left out get it silently.
static func part(from: Variant, table: Dictionary, whose: String, told: Array[String], usual: Dictionary = {}) -> Dictionary:
	var out := _words(from, whose, told)
	for word: String in out.keys():
		if not table.has(word):
			told.append(_unknown(whose, word, table))
			continue
		var kept: Variant = _value(out[word], table[word], whose, word, told)
		if kept == null:
			out.erase(word)
		else:
			out[word] = kept
	for word: String in table:
		if not out.has(word) and (usual.has(word) or table[word][0] != null):
			var plain: Variant = usual.get(word, table[word][0])
			out[word] = plain.duplicate(true) if plain is Dictionary or plain is Array else plain
	return out


## The value as it can be used, or null: it was wrong.
static func _value(v: Variant, row: Array, whose: String, word: String, told: Array[String]) -> Variant:
	var like: Variant = row[0] if row[0] != null else row[1]
	if like is int or like is float:
		return _number(v, row, whose, word, told)
	if like is Array:
		var many: int = {"box": 4, "reach": 2, "high": 2}.get(word, 0)
		if not v is Array or many > 0 and (v.size() != many or not _numbers(v) or v[0] >= v[many / 2] or v[many / 2 - 1] >= v[many - 1]):
			told.append("%s: %s needs %s" % [whose, word, {2: "two numbers, the smaller one first", 4: "four numbers in [ ]: from, low, to, high"}.get(many, "a list in [ ]")])
			return null
		return v
	if typeof(v) != typeof(like):
		told.append("%s: %s needs %s" % [whose, word, "words in { }" if like is Dictionary else "true or false" if like is bool else "a text in quotes"])
		return null
	return _text(v, whose, word, told) if v is String else v


static func _number(v: Variant, row: Array, whose: String, word: String, told: Array[String]) -> Variant:
	if not (v is float or v is int):
		told.append("%s: %s needs a number, without quotes" % [whose, word])
		return null
	if v < row[1]:
		told.append("%s: %s is %s, the least is %s" % [whose, word, str(v), str(row[1])])
		return row[1]
	if CmbWords.whole(row) and not is_equal_approx(v, roundf(v)):
		told.append("%s: %s is %s, only whole numbers count there" % [whose, word, str(v)])
		return roundi(v)
	return v


static func _text(v: String, whose: String, word: String, told: Array[String]) -> Variant:
	if word == "colour" and not Color.html_is_valid(v):
		told.append("%s: its colour \"%s\" is no colour like #ffc452" % [whose, v])
		return null
	if word == "weight" and (v == "" or not v in ActWeight.NAMES):
		told.append("%s: the weight \"%s\" is none of light, mid, heavy, finisher" % [whose, v])
		return null
	return v


static func _numbers(v: Variant) -> bool:
	return v is Array and (v as Array).all(func(n: Variant) -> bool: return n is float or n is int)


static func _words(from: Variant, whose: String, told: Array[String]) -> Dictionary:
	if from is Dictionary:
		return from
	told.append("%s: here stand words in { }" % whose)
	return {}


static func _keys(of: Array[String]) -> Dictionary:
	var out := {}
	for word in of:
		out[word] = true
	return out


static func _unknown(whose: String, word: String, table: Dictionary) -> String:
	var near := CmbWords.like(word, table)
	return "%s: nobody knows the word \"%s\"%s" % [whose, word, ", do you mean \"%s\"?" % near if near != "" else ""]
