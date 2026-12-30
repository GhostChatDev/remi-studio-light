class_name TalPurse
extends RefCounted
## Counts the numbers of an adventure through, area by area: experience, levels, money, materials. Averages, no luck.
##   var purse := TalPurse.new(book, TalReach.new(book))         purse.rows       print("\n".join(purse.told()))      a table for people
##   purse.problems()        money that runs dry, levels that come too late, materials one has to hunt for ever
## So it counts: every foe of an area `rounds` times (world.json), all chests, all jobs that end there; a loaf for every FOES_A_MEAL foes;
## then she makes every pattern and buys the best gear that is new there. What is left of the materials is sold.

const FOES_A_MEAL: float = 8.0
const DRY: float = 0.6                   # less than this part of what one wants to buy is too little
const RICH: float = 4.0                  # so many times more than one can spend: money means nothing
const HUNT: float = 4.0                  # times the usual rounds for one material

var book: TalBook
var reach: TalReach
var rows: Array[Dictionary] = []


func _init(of: TalBook, paper: TalReach) -> void:
	book = of
	reach = paper
	var purse := {"coins": float(book.book.start.coins), "xp": 0.0, "level": 1, "have": {}, "wants": {}}
	for area: String in book.areas_in_order():
		_area(area, purse)


func _area(area: String, purse: Dictionary) -> void:
	var row := {"area": area, "foes": 0.0, "xp": 0.0, "found": 0.0, "wants": 0.0, "food": 0.0, "level_from": purse.level, "before": purse.coins, "hunts": []}
	var beaten := _foes(area, row, purse)
	_chests(area, row, purse)
	_quests(area, row, purse)
	_wishes(area, row, purse, beaten)
	row.food = _food() * row.foes / FOES_A_MEAL
	row.sold = _sell(purse)
	purse.coins += row.found + row.sold
	row.left = purse.coins - row.food - row.wants
	row.enough = (purse.coins - row.food) / row.wants if row.wants > 0.0 else 1.0
	purse.coins = maxf(row.left, 0.0)
	_grow(purse, row.xp)
	row.level = purse.level
	rows.append(row)


## foe -> how many of them are beaten here.
func _foes(area: String, row: Dictionary, purse: Dictionary) -> Dictionary:
	var out := {}
	for id: String in book.rooms_of(area):
		for g: Dictionary in book.rooms[id].foes.values():
			for foe: String in g.who:
				out[foe] = out.get(foe, 0.0) + (1.0 if g.once else book.areas[area].rounds)
	for foe: String in out:
		var f: Dictionary = book.foes.get(foe, {})
		if f.is_empty():
			continue
		row.foes += out[foe]
		row.xp += out[foe] * f.xp
		row.found += out[foe] * (f.coins[0] + f.coins[1]) * 0.5
		for d: Dictionary in f.drops:
			purse.have[d.item] = purse.have.get(d.item, 0.0) + out[foe] * d.n / TalLoot.usual_wait(d)
	return out


func _chests(area: String, row: Dictionary, purse: Dictionary) -> void:
	for id: String in book.rooms_of(area):
		for c: Dictionary in book.rooms[id].chests.values():
			row.found += c.coins
			for item: String in c.items:
				purse.have[item] = purse.have.get(item, 0.0) + c.items[item]
		for f: Dictionary in book.rooms[id].finds.values():
			row.found += f.coins
			if f.item != "":
				purse.have[f.item] = purse.have.get(f.item, 0.0) + f.n


## A job ends in the farthest area that one of its steps needs.
func _quests(area: String, row: Dictionary, purse: Dictionary) -> void:
	for id: String in book.quests:
		if area_of_quest(id) != area or not reach.done.has(id):
			continue
		var gives: Dictionary = book.quests[id].gives
		row.xp += gives.xp
		row.found += gives.coins
		for item: String in gives.items:
			purse.have[item] = purse.have.get(item, 0.0) + gives.items[item]
		for s: Dictionary in book.quests[id].steps:
			for a: Dictionary in s.aims:
				if a.do == "bring":
					purse.have[str(a.what)] = maxf(purse.have.get(str(a.what), 0.0) - a.n, 0.0)
		for order: String in _orders(id):
			if order.begins_with("coins "):
				row.found += int(order.get_slice(" ", 1))
			elif order.begins_with("xp "):
				row.xp += int(order.get_slice(" ", 1))


func _orders(quest: String) -> Array:
	var q: Dictionary = book.quests[quest]
	var out: Array = q.gives.does + q.surprise.does
	for s: Dictionary in q.steps:
		out += s.does
	return out


func area_of_quest(id: String) -> String:
	var last := ""
	for s: Dictionary in book.quests[id].steps:
		for a: Dictionary in s.aims:
			for area: String in _areas_of_aim(a):
				if last == "" or book.areas[area].order > book.areas[last].order:
					last = area
	return last if last != "" else (book.areas_in_order()[0] if not book.areas.is_empty() else "")


## The first area in which it can be done.
func _areas_of_aim(a: Dictionary) -> Array:
	for area in book.areas_in_order():
		for id: String in book.rooms_of(area):
			var r: Dictionary = book.rooms[id]
			var here := false
			match a.do:
				"reach", "clear": here = str(a.what) == id
				"hunt": here = r.foes.values().any(func(g: Dictionary) -> bool: return str(a.what) in g.who)
				"talk": here = book.people.get(str(a.what), {"places": []}).places.any(func(p: Dictionary) -> bool: return p.room == id)
				"find", "bring", "craft": here = _is_from(str(a.what), r)
			if here:
				return [area]
	return []


func _is_from(item: String, r: Dictionary) -> bool:
	return r.finds.values().any(func(f: Dictionary) -> bool: return f.item == item) or r.chests.values().any(func(c: Dictionary) -> bool: return c.items.has(item)) \
			or r.foes.values().any(func(g: Dictionary) -> bool: return g.who.any(func(foe: String) -> bool: return book.foes.get(foe, {"drops": []}).drops.any(func(d: Dictionary) -> bool: return d.item == item))) \
			or book.patterns.values().any(func(p: Dictionary) -> bool: return p.makes == item and p.of.keys().any(func(i: String) -> bool: return i != item and _is_from(i, r)))


## What she makes and buys here: patterns whose last material comes from this area, gear of the shops whose keepers live here.
func _wishes(area: String, row: Dictionary, purse: Dictionary, beaten: Dictionary) -> void:
	for id: String in book.patterns:
		var p: Dictionary = book.patterns[id]
		if purse.wants.has(id) or not reach.patterns.has(id) or not _all_here(p, area):
			continue
		purse.wants[id] = true
		row.wants += p.coins
		for item: String in p.of:
			var lacks: float = p.of[item] - purse.have.get(item, 0.0)
			purse.have[item] = maxf(-lacks, 0.0)
			if lacks > 0.01:
				_hunt(item, lacks, id, beaten, area, row)
	var best := {}
	for id: String in book.shops:
		if not reach.shops.has(id) or not _lives_in(book.shops[id].keeper, area):
			continue
		for item: String in book.shops[id].sells:
			var it: Dictionary = book.items.get(item, {})
			if it.get("kind", "") == "gear" and it.price > best.get(it.slot, 0):
				best[it.slot] = it.price
	for slot: String in best:
		row.wants += best[slot]


func _all_here(p: Dictionary, area: String) -> bool:
	var so_far := book.areas_in_order()
	so_far = so_far.slice(0, so_far.find(area) + 1)
	return p.of.keys().all(func(item: String) -> bool:
		return reach.items.get(item, {}).keys().any(func(from: String) -> bool: return from.begins_with("shop")) or so_far.any(func(a: String) -> bool: return book.rooms_of(a).any(func(r: String) -> bool: return _is_from(item, book.rooms[r]))))


func _lives_in(person: String, area: String) -> bool:
	return book.people.get(person, {"places": []}).places.any(func(p: Dictionary) -> bool: return book.rooms.get(p.room, {"area": ""}).area == area)


## The usual rounds do not bring enough: how many more foes must she beat?
func _hunt(item: String, lacks: float, pattern: String, beaten: Dictionary, area: String, row: Dictionary) -> void:
	var each := 0.0                      # of this material in one round through the area
	for foe: String in beaten:
		for d: Dictionary in book.foes.get(foe, {"drops": []}).drops:
			if d.item == item:
				each += beaten[foe] / book.areas[area].rounds * d.n / TalLoot.usual_wait(d)
	if each > 0.0:
		row.hunts.append({"item": item, "pattern": pattern, "rounds": lacks / each})


func _food() -> float:
	var least := 0.0
	for id: String in book.items:
		if book.items[id].kind == "food" and book.items[id].price > 0 and (least == 0.0 or book.items[id].price < least):
			least = book.items[id].price
	return least


## What no pattern that is still to come needs is sold for the usual part.
func _sell(purse: Dictionary) -> float:
	var out := 0.0
	var pays := 0.0
	for id: String in book.shops:
		if reach.shops.has(id):
			pays = maxf(pays, book.shops[id].pays)
	for item: String in purse.have.keys():
		if book.kind_of(item) != "material":
			continue
		var kept := 0
		for id: String in book.patterns:
			if not purse.wants.has(id):
				kept += book.patterns[id].of.get(item, 0)
		var n: float = maxf(purse.have[item] - kept, 0.0)
		out += n * floorf(book.items[item].price * pays)
		purse.have[item] -= n
	return out


func _grow(purse: Dictionary, xp: float) -> void:
	purse.xp += xp
	while purse.level < book.levels.most and purse.xp >= TalLevels.needs(book.levels, purse.level):
		purse.xp -= TalLevels.needs(book.levels, purse.level)
		purse.level += 1


# --- told ------------------------------------------------------------------------------------------------------------------------------------------

func told() -> Array[String]:
	var out: Array[String] = ["  %-16s %6s %6s %9s %8s %7s %7s %7s %7s %7s" % ["area", "foes", "xp", "level", "before", "found", "sold", "food", "wants", "left"]]
	for r in rows:
		out.append("  %-16s %6d %6d %9s %8d %7d %7d %7d %7d %7d" % [r.area, r.foes, r.xp, "%d to %d" % [r.level_from, r.level], r.before, r.found, r.sold, r.food, r.wants, r.left])
	return out


func problems() -> Array[String]:
	var out: Array[String] = []
	for r in rows:
		if r.wants > 0.0 and r.enough < DRY:
			out.append("money in %s runs dry: she can pay %d of the %d coins for what is new there. More coins from foes or jobs, or lower prices" % [r.area, maxf(r.enough, 0.0) * r.wants, r.wants])
		if r.level < book.areas[r.area].level - 1:
			out.append("levels in %s come too late: level %d at its end, planned is %d. More xp there, or a lower \"first\" or \"grows\" in levels.json" % [r.area, r.level, book.areas[r.area].level])
		for h: Dictionary in r.hunts:
			if h.rounds > HUNT:
				out.append("pattern %s: for the %s she has to walk through %s %d more times. Raise its chance" % [h.pattern, h.item, r.area, ceili(h.rounds)])
	return out


func hints() -> Array[String]:
	var out: Array[String] = []
	for r in rows:
		if r.level > book.areas[r.area].level + 1:
			out.append("levels in %s come fast: level %d at its end, planned is %d" % [r.area, r.level, book.areas[r.area].level])
		if r.wants > 0.0 and r.enough > RICH:
			out.append("in %s she has %.1f times the money she can spend" % [r.area, r.enough])
		for h: Dictionary in r.hunts:
			if h.rounds > 1.0 and h.rounds <= HUNT:
				out.append("pattern %s: for the %s she walks through %s about %.1f more times" % [h.pattern, h.item, r.area, h.rounds])
	return out
