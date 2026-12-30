class_name MonStory
extends RefCounted
## Runs event scripts that are data: a script is a list of lines, a line is a list with a word first.
## Lines this class does itself:
##   ["if", flag, [lines], [else lines]]   ["set", flag]   ["clear", flag]   ["call", script id]   ["end"]
## Lines the game does; next() hands them over one at a time as {"do": word, "args": [...]}:
##   ["say", text id]                      ["choose", [text ids], [[lines], ...]]     then answer(number)
##   ["battle", trainer id, [won], [lost]] then answer(0 won, 1 lost)
##   ["give", item, n] ["money", n] ["beast", kind, level] ["heal"] ["shop", [items]] ["storage"]
##   ["warp", map, x, y, face] ["move", person, "uuldr"] ["face", person, "up"] ["show", person] ["hide", person]
##   ["picture", creature or ""] ["sound", id] ["wait", steps] ["credits"]
##   ["soothe", trainer id, [won], [lost]] a battle that only songs can end

const OWN: Array[String] = ["if", "set", "clear", "call", "end"]
const GAME: Dictionary = {"say": 1, "choose": 2, "battle": 3, "soothe": 3, "give": 2, "money": 1, "beast": 2, "heal": 0, "shop": 1,
	"storage": 0, "picture": 1, "warp": 4, "move": 2, "face": 2, "show": 1, "hide": 1, "sound": 1, "wait": 1, "credits": 0}
const MAX_DEPTH: int = 32

var scripts: Dictionary = {}
var flags: Dictionary = {}
var _stack: Array = []            # [[lines, index], ...]
var _branches: Array = []         # waits for answer()


func _init(all_scripts: Dictionary, shared_flags: Dictionary) -> void:
	scripts = all_scripts
	flags = shared_flags


func start(id: String) -> void:
	_stack = [[scripts[id], 0]]
	_branches = []


func running() -> bool:
	return not _stack.is_empty()


## The next thing the game has to do, or {} when the script is over.
func next() -> Dictionary:
	while running():
		var top: Array = _stack[-1]
		if top[1] >= top[0].size():
			_stack.pop_back()
			continue
		var line: Array = top[0][top[1]]
		top[1] += 1
		match line[0]:
			"if":
				_enter(line[2] if flags.get(line[1], false) else (line[3] if line.size() > 3 else []))
			"set":
				flags[line[1]] = true
			"clear":
				flags.erase(line[1])
			"call":
				_enter(scripts[line[1]])
			"end":
				_stack.clear()
			_:
				if line[0] == "choose":
					_branches = line[2]
				elif line[0] in ["battle", "soothe"]:
					_branches = [line[2], line[3]]
				return {"do": line[0], "args": line.slice(1)}
	return {}


## The word of the line right after the last one, "" at the end of its list. So a game can show words and answers together.
func peek() -> String:
	return _stack[-1][0][_stack[-1][1]][0] if running() and _stack[-1][1] < _stack[-1][0].size() else ""


## Tells how a "choose" or a battle went; the matching lines run next.
func answer(n: int) -> void:
	if n >= 0 and n < _branches.size():
		_enter(_branches[n])
	_branches = []


func _enter(lines: Array) -> void:
	if not lines.is_empty() and _stack.size() < MAX_DEPTH:
		_stack.append([lines, 0])


## Every mistake in all scripts, in plain words. known: {"text", "item", "creature", "trainer", "map", "person": {id: anything}}
static func problems(all: Dictionary, known: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for id: String in all:
		_check(all, all[id], id, known, out)
	return out


static func _check(all: Dictionary, lines: Array, at: String, known: Dictionary, out: Array[String]) -> void:
	for n in lines.size():
		var line: Array = lines[n]
		var here := "%s line %d (%s)" % [at, n + 1, line[0]]
		if not line[0] in OWN and not GAME.has(line[0]):
			out.append(here + ": unknown word")
			continue
		if GAME.has(line[0]) and line.size() - 1 < GAME[line[0]]:
			out.append(here + ": too short")
			continue
		var needs: Array = []
		match line[0]:
			"if":
				for part: Array in line.slice(2):
					_check(all, part, here, known, out)
			"call":
				if not all.has(line[1]):
					out.append(here + ": unknown script " + line[1])
			"say":
				needs = [["text", line[1]]]
			"choose":
				for t: String in line[1]:
					needs.append(["text", t])
				if line[1].size() != line[2].size():
					out.append(here + ": as many answers as branches, please")
				for part: Array in line[2]:
					_check(all, part, here, known, out)
			"battle", "soothe":
				needs = [["trainer", line[1]]]
				for part: Array in line.slice(2):
					_check(all, part, here, known, out)
			"give":
				needs = [["item", line[1]]]
			"beast":
				needs = [["creature", line[1]]]
			"shop":
				for item: String in line[1]:
					needs.append(["item", item])
			"warp":
				needs = [["map", line[1]]]
			"move", "face", "show", "hide":
				needs = [["person", line[1]]]
		for need: Array in needs:
			if known.has(need[0]) and not known[need[0]].has(need[1]):
				out.append("%s: unknown %s %s" % [here, need[0], need[1]])
