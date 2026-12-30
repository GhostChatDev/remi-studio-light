class_name MonBeast
extends RefCounted
## One creature that belongs to somebody: its kind, level, health, four moves and status.
## What only lasts for one battle (stat stages) is kept by MonBattle, not here.

var data: MonData
var kind: String = ""
var level: int = 1
var points: int = 0                 # experience, all of it since level 1
var gifts: Array[int] = [0, 0, 0, 0, 0, 0]   # what it was born with, 0 to 15 per stat
var stats: Array[int] = []          # same order as MonData.STATS
var hp: int = 1
var status: String = ""
var nap: int = 0                    # turns of sleep left
var moves: Array[Dictionary] = []   # {"id": String, "breath": int}


## A new creature at a level. With a generator the gifts are rolled, without one they are all 8.
static func make(book: MonData, of_kind: String, at_level: int, rng: RandomNumberGenerator = null) -> MonBeast:
	var b := MonBeast.new()
	b.data = book
	b.kind = of_kind
	b.level = clampi(at_level, 1, MonData.MAX_LEVEL)
	b.points = MonData.exp_for(b.level)
	for i in b.gifts.size():
		b.gifts[i] = 8 if rng == null else rng.randi_range(0, 15)
	for id in book.moves_at(of_kind, b.level):
		b.moves.append({"id": id, "breath": int(book.moves[id].breath)})
	b._count()
	b.hp = b.max_hp()
	return b


## Health: (2 x base + gift) x level / 100 + level + 10. The others: the same + 5 at the end.
static func stat_value(is_hp: bool, base: int, gift: int, at_level: int) -> int:
	var v := (2 * base + gift) * at_level / 100
	return v + at_level + 10 if is_hp else v + 5


func _count() -> void:
	stats.clear()
	for i in MonData.STATS.size():
		stats.append(stat_value(i == 0, int(info().base[i]), gifts[i], level))


func info() -> Dictionary:
	return data.creatures[kind]


func types() -> Array:
	return info().types


func max_hp() -> int:
	return stats[0]


func alive() -> bool:
	return hp > 0


func knows(move: String) -> bool:
	return moves.any(func(m: Dictionary) -> bool: return m.id == move)


func heal_all() -> void:
	hp = max_hp()
	status = ""
	nap = 0
	for m in moves:
		m.breath = int(data.moves[m.id].breath)


## Adds experience. Every level gives {"id": "level", "level": n, "gain": [6 numbers]}, then for each new move
## {"id": "learned", "move": m} or, when four are known already, {"id": "learn_full", "move": m} for the player to decide.
func gain(amount: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	points = mini(points + maxi(amount, 0), MonData.exp_for(MonData.MAX_LEVEL))
	while level < MonData.MAX_LEVEL and points >= MonData.exp_for(level + 1):
		var before := stats.duplicate()
		level += 1
		_count()
		if hp > 0:
			hp += stats[0] - before[0]
		var grown: Array[int] = []
		for i in stats.size():
			grown.append(stats[i] - before[i])
		out.append({"id": "level", "level": level, "gain": grown})
		out.append_array(_learn_at(level))
	return out


func _learn_at(at_level: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Array in info().learn:
		if int(row[0]) == at_level and at_level > 1 and not knows(row[1]):
			if moves.size() < MonData.MAX_MOVES:
				learn(row[1], moves.size())
				out.append({"id": "learned", "move": row[1]})
			else:
				out.append({"id": "learn_full", "move": row[1]})
	return out


## Puts a move in a place 0 to 3; the old one there is forgotten.
func learn(move: String, slot: int) -> void:
	var entry := {"id": move, "breath": int(data.moves[move].breath)}
	if slot >= moves.size():
		moves.append(entry)
	else:
		moves[slot] = entry


## The next form if it is ready for it, else "".
func ready_for() -> String:
	var e: Dictionary = info().get("evolve", {})
	return e.to if not e.is_empty() and level >= int(e.level) else ""


## Changes into the next form: health keeps its share, and moves the new form learns at this level are offered.
func evolve() -> Array[Dictionary]:
	var next := ready_for()
	if next == "":
		return []
	var lost := max_hp() - hp
	kind = next
	_count()
	if hp > 0:
		hp = maxi(1, max_hp() - lost)
	return _learn_at(level)


## Uses an item outside or inside a battle. Returns false, and changes nothing, when it would do nothing.
func use(item: String) -> bool:
	var it: Dictionary = data.items[item]
	match it.kind:
		"heal":
			if hp <= 0 or hp >= max_hp():
				return false
			hp = mini(max_hp(), hp + int(it.amount))
		"cure":
			if hp <= 0 or status == "":
				return false
			status = ""
			nap = 0
		"revive":
			if hp > 0:
				return false
			hp = maxi(1, max_hp() * int(it.amount) / 100)
			status = ""
			nap = 0
		"breath":
			var used := false
			for m in moves:
				var most := int(data.moves[m.id].breath)
				used = used or m.breath < most
				m.breath = mini(most, m.breath + int(it.amount))
			return used
		_:
			return false
	return true


func to_dict() -> Dictionary:
	return {"kind": kind, "points": points, "level": level, "gifts": gifts.duplicate(), "hp": hp, "status": status,
		"nap": nap, "moves": moves.map(func(m: Dictionary) -> Array: return [m.id, m.breath])}


## Null when the dictionary does not describe a creature of this book.
static func from_dict(book: MonData, d: Dictionary) -> MonBeast:
	if not book.creatures.has(d.get("kind", "")) or d.get("gifts", []).size() != 6 or d.get("moves", []).is_empty():
		return null
	var b := MonBeast.new()
	b.data = book
	b.kind = d.kind
	b.level = clampi(int(d.get("level", 1)), 1, MonData.MAX_LEVEL)
	b.points = maxi(int(d.get("points", 0)), MonData.exp_for(b.level))
	for i in 6:
		b.gifts[i] = clampi(int(d.gifts[i]), 0, 15)
	for m: Array in d.moves.slice(0, MonData.MAX_MOVES):
		if not book.moves.has(m[0]):
			return null
		b.moves.append({"id": m[0], "breath": clampi(int(m[1]), 0, int(book.moves[m[0]].breath))})
	b._count()
	b.hp = clampi(int(d.get("hp", 0)), 0, b.max_hp())
	b.status = d.get("status", "") if d.get("status", "") in MonData.STATUS else ""
	b.nap = int(d.get("nap", 0)) if b.status == "sleep" else 0
	return b
