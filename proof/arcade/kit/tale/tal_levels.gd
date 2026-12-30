class_name TalLevels
extends RefCounted
## Levels, points and what they are worth in a fight. All of it is data: levels.json.
##   tale.levels.add(40)                 tale.levels.spend("attack")                tale.levels.numbers() -> {"health": 120, "attack": 12, ...}
##   tale.levels.fight() -> {"health", "damage", "less", "sparks"}     health: most health; damage and sparks: times the usual; less: so much less from each blow
##   TalLevels.arm(list.data, tale.fight())                 writes them into a combo list (kit combo) that is read afresh;  hurt(9, less) for a foe's blow

var _g: TalGame


func _init(tale: TalGame) -> void:
	_g = tale


## Experience from this level to the next, in steps of five.
static func needs(levels: Dictionary, level: int) -> int:
	return maxi(roundi(levels.first * pow(levels.grows, level - 1) / 5.0) * 5, 5)


func to_next() -> int:
	return needs(_g.book.levels, _g.now.level)


func at_the_top() -> bool:
	return _g.now.level >= _g.book.levels.most


func add(xp: int) -> void:
	if xp <= 0 or at_the_top():
		return
	_g.now.xp += xp
	_g.told.emit("xp", {"n": xp})
	while not at_the_top() and _g.now.xp >= to_next():
		_g.now.xp -= to_next()
		_g.now.level += 1
		_g.now.free += _g.book.levels.points
		_g.now.health = _g.most_health()
		_g.healed.emit(_g.now.health)
		_g.told.emit("level", {"n": _g.now.level})
	if at_the_top():
		_g.now.xp = 0
	_g.changed.emit()


func spend(stat: String) -> bool:
	if _g.now.free <= 0 or not stat in TalForm.STATS:
		return false
	_g.now.free -= 1
	_g.now.points[stat] = _g.now.points.get(stat, 0) + 1
	if stat == "health":
		_g.heal(_g.book.levels.stats.health.point)
	_g.changed.emit()
	return true


## Start, points and gear together.
func numbers() -> Dictionary:
	var out := {}
	for stat in TalForm.STATS:
		var s: Dictionary = _g.book.levels.stats[stat]
		out[stat] = s.start + s.point * _g.now.points.get(stat, 0)
		for item: String in _g.now.wears.values():
			out[stat] += _g.book.items.get(item, {}).get(stat, 0)
	out.health = maxi(out.health, 1)
	return out


func fight() -> Dictionary:
	var n := numbers()
	return {"health": n.health, "damage": maxf(n.attack, 1.0) / 10.0, "less": maxi(n.defence, 0), "sparks": maxf(n.companion, 1.0) / 10.0}


## What is left of a blow. A third always gets through, and never nothing.
static func hurt(damage: int, less: int) -> int:
	return damage if damage <= 0 else maxi(damage - less, maxi(ceili(damage / 3.0), 1))


## The numbers in a combo list of plain words: {"moves": {id: {"damage"}}, "sparks": {"kinds": {id: {"damage", "burst"}}}}. Give it a fresh copy each time.
static func arm(list: Dictionary, fight_: Dictionary) -> void:
	for id: String in list.get("moves", {}):
		_times(list.moves[id], ["damage"], fight_.damage)
	for part: Dictionary in [list.get("quake", {}), list.get("bowl", {}), list.get("spin", {}), list.get("spin", {}).get("end", {})]:
		_times(part, ["damage", "wall_damage"], fight_.damage)
	for id: String in list.get("sparks", {}).get("kinds", {}):
		_times(list.sparks.kinds[id], ["damage", "burst"], fight_.sparks)


static func _times(d: Dictionary, words: Array, by: float) -> void:
	for w: String in words:
		if d.get(w) is float or d.get(w) is int:
			d[w] = roundi(d[w] * by) if d[w] > 0 else d[w]
