class_name FightData
extends RefCounted
## One character: stats and moves, read from JSON in kit/fight/data/ (or any dictionary of the same form).
##   var tove := FightData.load_id("tove");  assert(tove.problems().is_empty())

const FOLDER: String = "res://kit/fight/data/"

var id: String = ""
var name: String = ""
var style: String = ""
var line: String = ""            # one sentence for the choice screen
var kind: String = "arena_3d"
var hp: int = 180
var walk_f: int = 22             # speeds in mm per step
var walk_b: int = 18
var run: int = 60
var dash: int = 62
var backdash: int = 72
var jump_f: int = 40
var jump_b: int = 34
var moves: Array[FightMove] = []
var combos: Array = []           # {"start": [ids], "then": [ids]}: what the computer player does after such a hit
var raw: Dictionary = {}

var _place: Dictionary = {}      # id -> place in moves
var order: Array[FightMove] = []    # moves with a command, the most exact first


static func load_id(which: String) -> FightData:
	return from_dict(JSON.parse_string(FileAccess.get_file_as_string(FOLDER + which + ".json")))


## Ids of the characters that ship with the kit, for one kind of rules.
static func ids(for_kind: String) -> Array[String]:
	if for_kind == "arena_3d":
		return ["tove", "idris", "nima", "orso"]
	return ["suna", "bram"]


static func from_dict(d: Dictionary) -> FightData:
	var c := FightData.new()
	c.raw = d
	for key: String in ["id", "name", "style", "line", "kind"]:
		c.set(key, String(d.get(key, c.get(key))))
	for key: String in ["hp", "walk_f", "walk_b", "run", "dash", "backdash", "jump_f", "jump_b"]:
		c.set(key, int(d.get(key, c.get(key))))
	c.combos = d.get("combos", [])
	var pauses: PackedInt32Array = FightRules.of_kind(c.kind).pause_steps
	var source: Dictionary = d.get("moves", {})
	for move_id: String in source:
		var m := FightMove.read(move_id, source[move_id], pauses)
		m.index = c.moves.size()
		c._place[move_id] = m.index
		c.moves.append(m)
		if m.buttons != 0 and m.from != 0:
			c.order.append(m)
	for m in c.moves:
		c._link(m, source[m.id])
	c.order.sort_custom(func(p: FightMove, q: FightMove) -> bool:
		var by: int = p.score + (0 if p.from & FightMove.From.STAND else 5)
		var bq: int = q.score + (0 if q.from & FightMove.From.STAND else 5)
		return by > bq if by != bq else p.index < q.index)
	return c


func _link(m: FightMove, d: Dictionary) -> void:
	for word: String in d.get("cancel", []):
		if FightMove.KINDS.has(word):
			m.cancel_kinds |= 1 << FightMove.KINDS.find(word)
		elif _place.has(word):
			m.cancel_ids.append(_place[word])
	for way: Dictionary in d.get("next", []):
		var press: Dictionary = FightInput.parse(way.get("cmd", ""))
		if press.is_empty() or not _place.has(way.get("to", "")):
			continue
		var at: int = int(way.get("at", m.startup + m.active + 2))
		var window := FightMove.pair(way.get("window"), 1, at + 6)
		m.next.append(PackedInt32Array([press.buttons, press.dir, _place[way.to], window[0], window[1], at, 1 if way.get("on", "") == "hit" else 0]))


func place(move_id: String) -> int:
	return _place.get(move_id, -1)


func get_move(move_id: String) -> FightMove:
	return moves[_place[move_id]] if _place.has(move_id) else null


## Does a stick direction satisfy the direction a command asks for? 1, 3, 7 and 9 want to be met exactly.
static func fits(dir: int, want: int) -> bool:
	match want:
		5: return true
		2: return dir <= 3
		8: return dir >= 7
		6: return dir % 3 == 0
		4: return dir % 3 == 1
	return dir == want


## What is wrong with this character, in plain words. Empty when all is well.
func problems() -> Array[String]:
	return FightCheck.problems(self)


## The frame data as rows for a move list or the practice mode.
func table() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for m in moves:
		rows.append({"id": m.id, "name": m.name, "cmd": m.cmd, "level": FightMove.LEVELS[m.level], "startup": m.startup, "active": m.active, "recovery": m.recovery,
			"damage": m.damage, "hit": m.adv_hit if m.keeps_standing() else 0, "block": m.adv_block, "on_hit": FightMove.EFFECTS[m.effect]})
	return rows
