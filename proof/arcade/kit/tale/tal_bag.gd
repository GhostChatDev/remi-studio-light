class_name TalBag
extends RefCounted
## What she carries: things, money, and gear in slots with numbers.
##   tale.bag.add("scale", 2)      tale.bag.count("scale")      tale.bag.wear("reed_coat")      tale.bag.eat("bread")
##   tale.bag.compare("reed_coat") -> [{"stat": "defence", "from": 1, "to": 4, "way": 1}]        for the arrows: 1 better, -1 worse, 0 the same

var _g: TalGame


func _init(tale: TalGame) -> void:
	_g = tale


func count(item: String) -> int:
	return _g.now.bag.get(item, 0)


func add(item: String, n: int = 1, quiet: bool = false) -> void:
	if not _g.book.items.has(item) or n <= 0:
		push_warning("TalBag: there is no item \"%s\"" % item)
		return
	_g.now.bag[item] = count(item) + n
	_g.now.found[item] = _g.now.found.get(item, 0) + n
	if not "item." + item in _g.now.fresh:
		_g.now.fresh.append("item." + item)
	if not quiet:
		_g.told.emit("item", {"id": item, "what": _g.book.t("item." + item), "n": n})
	_g.quests.look()


## Out of the bag; false and nothing happens when there are not so many. Worn gear stays on: it is not in the bag.
func take(item: String, n: int = 1) -> bool:
	if count(item) < n:
		return false
	_g.now.bag[item] -= n
	if _g.now.bag[item] == 0:
		_g.now.bag.erase(item)
	_g.changed.emit()
	return true


func pay_in(n: int) -> void:
	if n == 0:
		return
	_g.now.coins = maxi(_g.now.coins + n, 0)
	_g.told.emit("coins", {"n": n})
	_g.changed.emit()


## Everything in the bag, in the order of items.json. kind "": all.
func list(kind: String = "") -> Array:
	return _g.book.items.keys().filter(func(id: String) -> bool: return count(id) > 0 and (kind == "" or _g.book.items[id].kind == kind))


# --- gear ------------------------------------------------------------------------------------------------------------------------------------------

func worn(slot: String) -> String:
	return _g.now.wears.get(slot, "")


## Puts it on; what was worn there goes back into the bag.
func wear(item: String) -> bool:
	var it: Dictionary = _g.book.items.get(item, {})
	if it.get("kind", "") != "gear" or not it.slot in _g.book.slots or not take(item):
		return false
	take_off(it.slot)
	_g.now.wears[it.slot] = item
	_after_change()
	return true


func take_off(slot: String) -> void:
	var old := worn(slot)
	if old != "":
		_g.now.wears.erase(slot)
		_g.now.bag[old] = count(old) + 1
		_after_change()


func _after_change() -> void:
	_g.now.health = mini(_g.now.health, _g.most_health())
	_g.changed.emit()


## What putting it on would change, against what is worn now.
func compare(item: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var it: Dictionary = _g.book.items[item]
	if it.kind != "gear":
		return out
	var old: Dictionary = _g.book.items.get(worn(it.slot), {})
	var numbers := _g.levels.numbers()
	for stat in TalForm.STATS:
		var by: int = it[stat] - old.get(stat, 0)
		if by != 0 or it[stat] != 0:
			out.append({"stat": stat, "from": numbers[stat], "to": numbers[stat] + by, "way": signi(by)})
	return out


# --- food ------------------------------------------------------------------------------------------------------------------------------------------

func eat(item: String) -> int:
	var it: Dictionary = _g.book.items.get(item, {})
	var gives: int = mini(it.get("heals", 0), _g.most_health() - _g.now.health)
	if it.get("kind", "") != "food" or gives <= 0 or not take(item):
		return 0
	_g.heal(gives)
	_g.told.emit("eat", {"id": item, "what": _g.book.t("item." + item), "n": gives})
	return gives


## For the quick button: the smallest food that makes her whole, else the largest there is. "" when nothing helps.
func best_food() -> String:
	var missing: int = _g.most_health() - _g.now.health
	var best := ""
	if missing <= 0:
		return ""
	for id: String in list("food"):
		var gives: int = _g.book.items[id].heals
		var had: int = _g.book.items[best].heals if best != "" else 0
		if best == "" or had < missing and gives > had or had >= missing and gives >= missing and gives < had:
			best = id
	return best
