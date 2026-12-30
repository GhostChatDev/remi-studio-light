class_name CmbList
extends RefCounted
## The combo list of a hero: a file of plain words and numbers (data/hero.json), read here and made fit for a hero of any height.
##   var list := CmbList.open("res://game/hero.json"); print(list.problems())        empty: nothing is wrong
##   hero.takes(list)                                                                see CmbHero; feel(240.0) is the same as an ActFeel
##   list.moves.rise.lifts = 1.8; list.save("res://game/hero.json")                  what the lab does with its dials
## Lengths are body heights, speeds body heights a second, times steps. `next()` says which move follows a press. All words: CmbWords.
## A list with faults can be played all the same (CmbReader puts usual numbers in their place); problems() tells them.

const DEFAULT: String = "res://kit/combo/data/hero.json"
const WAYS: Array[String] = ["", "up", "down", "forward"]

var data: Dictionary = {}
var path: String = ""
var moves: Dictionary = {}
var broken: String = ""                # why the file could not be read; the list of the kit stands in for it
var told: Array[String] = []           # what CmbReader had to mend


static func open(file: String = DEFAULT) -> CmbList:
	var list := CmbList.new()
	list.path = file
	var got := CmbReader.file(file)
	list.broken = got.broken
	list.take_in(got.data if got.broken == "" else CmbReader.file(DEFAULT).data)
	return list


## A list from words that are there already. What a list leaves out comes from the list of the kit: timing, sparks, spin, counter.
func take_in(from: Dictionary) -> void:
	data = from
	var usual := {}
	if path != DEFAULT:
		usual = CmbReader.file(DEFAULT).data
		CmbReader.mend_list(usual)
	told = CmbReader.mend_list(data, usual)
	moves = data.moves


## The file of the foes she meets: "foes" in the list, a full name or one beside it; else those of the kit.
func foes_file() -> String:
	var name_: String = str(data.get("foes", ""))
	if name_ == "":
		return CmbFoe.KINDS_FILE
	return name_ if "://" in name_ else path.get_base_dir().path_join(name_)


func copy() -> CmbList:
	var other := CmbList.new()
	other.path = path
	other.take_in(data.duplicate(true))
	return other


func save(file: String) -> bool:
	var out := FileAccess.open(file, FileAccess.WRITE)
	if out == null:
		return false
	out.store_string(JSON.stringify(data, "\t", false) + "\n")
	return true


func time(word: String) -> float:
	return float(data.timing.get(word, 0.0))


## The row that a press makes: {"path": "hit, hit, up hit", "move": "rise"}, or empty when nothing follows. `late`: after a pause.
func next(book: String, row: String, way: String, late: bool) -> Dictionary:
	var lines: Dictionary = data.get(book, {})
	var before := row + ", " if row != "" else ""
	var word := (way + " hit") if way != "" else "hit"
	var tries: Array[String] = []
	if late:
		tries.append_array([before + "wait " + word, before + "wait hit"])
	tries.append(before + word)
	if way != "":
		tries.append(word)
	tries.append(before + "hit")
	for line in tries:
		if moves.has(lines.get(line, "")):
			return {"path": line, "move": lines[line]}
	return {}


## Would a pause now bring something else?
func waits(book: String, row: String) -> bool:
	return row != "" and (data.get(book, {}) as Dictionary).has(row + ", wait hit")


## The hero of numbers that fights by this list, so many px tall.
func feel(tall: float = 240.0) -> ActFeel:
	var f := ActFeel.preset(data.get("base", "painted"))
	if not is_equal_approx(f.size.y, tall):
		f = f.scaled(tall / f.size.y)
	f.title = data.get("title", path.get_file().get_basename())
	f.attacks = {}
	for id: String in moves:
		f.attacks[id] = CmbAttack.build(id, moves[id], tall)
	f.chain.assign(_row("ground"))
	f.air_chain.assign(_row("air"))
	f.specials = {}
	for pair: Array in [["ground", "up", "up"], ["ground", "down", "crouch"], ["air", "up", "air_up"], ["air", "down", "air_down"]]:
		var move: String = data[pair[0]].get(pair[1] + " hit", "")
		if moves.has(move):
			f.specials[pair[2]] = move
	tune(f, tall)
	f.table["spin"] = ["jump", "dash"]
	return f


## The numbers of all rows that the feel keeps itself; again after one of them was changed.
func tune(f: ActFeel, tall: float) -> void:
	f.chain_wait = int(time("row_waits"))
	f.apart = roundi(time("apart") * tall)


## The moves of hit, hit, hit ... in their order.
func _row(book: String) -> Array[String]:
	var out: Array[String] = []
	var row := "hit"
	while moves.has(data[book].get(row, "")):
		out.append(data[book][row])
		row += ", hit"
	return out


## Every row that is written down: [{"book", "path", "move"}], short ones first.
func rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for book: String in ["ground", "air"]:
		for line: String in data[book]:
			out.append({"book": book, "path": line, "move": data[book][line]})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return [a.book != "ground", a.path.count(","), a.path] < [b.book != "ground", b.path.count(","), b.path])
	return out


## Can this row be pressed at all? Its beginning must be there too, and that blow must let the next one in before the row is forgotten.
func why_not(book: String, row: String) -> String:
	var lines: Dictionary = data[book]
	var at := row.rfind(", ")
	if at < 0:
		return "" if row != "wait hit" else "nothing stands before the pause"
	var before := row.left(at)
	if not lines.has(before):
		return "there is no line \"%s\" that leads to it" % before
	var up := why_not(book, before)
	if up != "":
		return up
	var m: Dictionary = moves.get(lines[before], {})
	var rest := int(m.get("startup", 0)) + int(m.get("active", 0)) + int(m.get("recovery", 0)) - int(m.get("go_on", 0))
	if row.substr(at + 2).begins_with("wait") and rest + time("row_waits") <= time("pause"):
		return "the row is forgotten before the pause is over (row_waits, pause)"
	return ""


## What is wrong, in plain words.
func problems() -> Array[String]:
	if broken != "":
		return [broken]
	var out := told.duplicate()
	for id: String in moves:
		out.append_array(_problems_of(id, moves[id]))
	for r in rows():
		var words: PackedStringArray = r.path.split(", ")
		for word in words:
			if not word in ["hit", "up hit", "down hit", "forward hit", "wait hit", "wait up hit", "wait down hit", "wait forward hit"]:
				out.append("%s, \"%s\": nobody can press \"%s\"" % [r.book, r.path, word])
		if not moves.has(r.move):
			out.append("%s, \"%s\": there is no move \"%s\"" % [r.book, r.path, r.move])
		elif why_not(r.book, r.path) != "":
			out.append("%s, \"%s\": %s" % [r.book, r.path, why_not(r.book, r.path)])
	for id in nobody_reaches():
		out.append("%s: nobody can reach this move, no line of ground or air leads to it" % id)
	out.append_array(CmbFoe.told(foes_file()))
	return out


func nobody_reaches() -> Array[String]:
	var reached := {}
	for r in rows():
		if why_not(r.book, r.path) == "":
			reached[r.move] = true
	var out: Array[String] = []
	for id: String in moves:
		if not reached.has(id):
			out.append(id)
	return out


func _problems_of(id: String, m: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not m.weight in ActWeight.NAMES or m.weight == "":
		out.append("%s: the weight \"%s\" is none of light, mid, heavy, finisher" % [id, m.weight])
	var long := int(m.startup) + int(m.active) + int(m.recovery)
	if m.startup < 1 or m.active < 1:
		out.append("%s: it needs at least 1 step of startup and of active" % id)
	if int(m.get("hits", 1)) > int(m.active):
		out.append("%s: %d hits in %d active steps, there is room for one hit a step" % [id, m.hits, m.active])
	for word: String in ["go_on", "go_on_miss", "jump", "roll"]:
		if m.has(word) and int(m[word]) >= long:
			out.append("%s: %s is step %d, but the move is over after %d" % [id, word, m[word], long])
		elif m.has(word) and int(m[word]) < int(m.startup):
			out.append("%s: %s is step %d, before it has hit at all (startup %d)" % [id, word, m[word], m.startup])
	if m.has("follow") and not m.has("jump"):
		out.append("%s: follow needs a step for jump" % id)
	return out
