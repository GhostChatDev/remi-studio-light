class_name MonData
extends RefCounted
## The book of rules for a creature RPG: types, moves, items, songs and creatures, read from JSON.
## It holds ids and numbers only; names and lines of text live in a language file of the game.
## problems() tells in plain words what is wrong with the data, so a mistake never hides.

const STATS: Array[String] = ["hp", "force", "guard", "voice", "calm", "speed"]
const STATUS: Array[String] = ["burn", "chill", "sleep", "thorn"]
const KINDS: Array[String] = ["body", "voice", "state"]
const ITEM_KINDS: Array[String] = ["heal", "cure", "revive", "breath", "reed", "veil"]
const MAX_LEVEL: int = 100
const MAX_MOVES: int = 4
const FLAIL: String = "flail"   # the move that is left when all others are out of breath
const EVEN: int = 4             # chart numbers are quarters: 4 is "times one"

var types: Dictionary = {}       # id -> {"strong": [ids it hits twice as hard]}
var moves: Dictionary = {}
var items: Dictionary = {}
var creatures: Dictionary = {}
var songs: Dictionary = {}       # song id -> the mood it fits
var broken: Array[String] = []   # files that could not be read


## Every file is one JSON object; the keys "types", "moves", "items", "songs", "creatures" are joined.
static func from_files(paths: Array[String]) -> MonData:
	var all := {}
	var bad: Array[String] = []
	for path in paths:
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
			bad.append("%s: not a JSON object (line %d: %s)" % [path, json.get_error_line(), json.get_error_message()])
			continue
		all.merge(json.data)
	var data := from_dict(all)
	data.broken = bad
	return data


static func from_dict(d: Dictionary) -> MonData:
	var data := MonData.new()
	data.types = d.get("types", {})
	data.moves = d.get("moves", {})
	data.items = d.get("items", {})
	data.songs = d.get("songs", {})
	data.creatures = d.get("creatures", {})
	return data


## How hard a type hits another one: 8 double, 4 even, 2 half. What I beat hits me back at half.
func chart(attack: String, against: String) -> int:
	if against in types[attack].strong:
		return 8
	if attack in types[against].strong:
		return 2
	return EVEN


## The same against one or two types together, in quarters: 1, 2, 4, 8 or 16.
func effect(attack: String, against: Array) -> int:
	var quarters := EVEN
	for t: String in against:
		quarters = quarters * chart(attack, t) / EVEN
	return quarters


## Cubic curve: level 10 needs 1000 points, level 20 needs 8000.
static func exp_for(level: int) -> int:
	return level * level * level


## Moves a creature of this kind knows when it is met at a level: the last four it learned.
func moves_at(kind: String, level: int) -> Array[String]:
	var out: Array[String] = []
	for row: Array in creatures[kind].learn:
		if int(row[0]) <= level and not row[1] in out:
			out.append(row[1])
	return out.slice(maxi(0, out.size() - MAX_MOVES))


## All forms of one family, first form first.
func line_of(kind: String) -> Array[String]:
	var first := kind
	var again := true
	while again:
		again = false
		for other: String in creatures:
			if creatures[other].get("evolve", {}).get("to", "") == first:
				first = other
				again = true
				break
	var out: Array[String] = [first]
	while creatures[out[-1]].has("evolve") and out.size() < creatures.size():
		out.append(creatures[out[-1]].evolve.to)
	return out


func problems() -> Array[String]:
	var out: Array[String] = broken.duplicate()
	for t: String in types:
		for other: String in types[t].get("strong", []):
			if not types.has(other):
				out.append("type %s is strong against unknown type %s" % [t, other])
			elif t in types[other].get("strong", []):
				out.append("types %s and %s are both strong against each other" % [t, other])
	if not moves.has(FLAIL):
		out.append("the move '%s' is missing; a creature without breath needs it" % FLAIL)
	for id: String in moves:
		_check_move(id, moves[id], out)
	for id: String in items:
		if not items[id].get("kind", "") in ITEM_KINDS:
			out.append("item %s has an unknown kind" % id)
		if int(items[id].get("price", 0)) < 1:
			out.append("item %s has no price" % id)
	for id: String in creatures:
		_check_creature(id, creatures[id], out)
	return out


func _check_move(id: String, m: Dictionary, out: Array[String]) -> void:
	if not types.has(m.get("type", "")) and id != FLAIL:
		out.append("move %s has an unknown type" % id)
	if not m.get("kind", "") in KINDS:
		out.append("move %s has an unknown kind" % id)
	if (m.get("kind", "") == "state") != (int(m.get("power", 0)) == 0):
		out.append("move %s: only state moves have power 0" % id)
	if m.get("kind", "") == "state" and m.get("fx", []).is_empty():
		out.append("move %s does nothing" % id)
	if int(m.get("hit", 100)) < 1 or int(m.get("hit", 100)) > 100:
		out.append("move %s: hit must be 1 to 100" % id)
	if int(m.get("breath", 0)) < 1:
		out.append("move %s has no breath" % id)
	for fx: Dictionary in m.get("fx", []):
		if fx.has("status") and not fx.status in STATUS:
			out.append("move %s gives an unknown status" % id)
		if fx.has("stage") and not fx.stage in STATS.slice(1):
			out.append("move %s changes an unknown stat" % id)
		if not (fx.has("status") or fx.has("stage") or fx.has("drain") or fx.has("recoil") \
				or fx.has("mend") or fx.has("sharp") or fx.has("flinch")):
			out.append("move %s has an effect nobody knows" % id)


func _check_creature(id: String, c: Dictionary, out: Array[String]) -> void:
	if c.get("types", []).is_empty() or c.types.size() > 2:
		out.append("creature %s needs one or two types" % id)
	for t: String in c.get("types", []):
		if not types.has(t):
			out.append("creature %s has an unknown type %s" % [id, t])
	if c.get("base", []).size() != STATS.size():
		out.append("creature %s needs %d base values" % [id, STATS.size()])
	for v: float in c.get("base", []):
		if v < 1 or v > 200:
			out.append("creature %s has a base value outside 1 to 200" % id)
	if int(c.get("rate", 0)) < 1 or int(c.get("rate", 0)) > 255:
		out.append("creature %s: rate must be 1 to 255" % id)
	if int(c.get("exp", 0)) < 1:
		out.append("creature %s gives no experience" % id)
	var last := 0
	var starts := false
	for row: Array in c.get("learn", []):
		if not moves.has(row[1]):
			out.append("creature %s learns unknown move %s" % [id, row[1]])
		elif int(row[0]) == 1 and int(moves[row[1]].get("power", 0)) > 0:
			starts = true
		if int(row[0]) < last:
			out.append("creature %s: moves are not in order of level" % id)
		last = int(row[0])
	if not starts:
		out.append("creature %s has no hitting move at level 1" % id)
	if c.has("evolve"):
		if not creatures.has(c.evolve.get("to", "")) or c.evolve.to == id:
			out.append("creature %s changes into nothing known" % id)
		if int(c.evolve.get("level", 0)) < 2 or int(c.evolve.get("level", 0)) > MAX_LEVEL:
			out.append("creature %s changes at a wrong level" % id)
