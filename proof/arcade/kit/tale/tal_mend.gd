class_name TalMend
extends RefCounted
## Takes names that are nowhere out of the data, so that a slip never stops a game: a pattern of an unknown thing, a door to nowhere, a shop without a keeper.
##   TalMend.run(book)          TalBook.open does it, after TalNames has told every one of them in a sentence (book.wrong_names)

const NOWHERE: Array[String] = ["#.........................#", "#....P....................#", "###########################"]


static func run(b: TalBook) -> void:
	_only(b.patterns, func(p: Dictionary) -> bool: return b.items.has(p.makes) and p.of.keys().all(_known(b.items)))
	for q: Dictionary in b.quests.values():
		_blank(q, "giver", b.people)
		_blank(q, "then", b.quests)
		_only(q.gives.items, _any, b.items)
		q.gives.patterns = q.gives.patterns.filter(_known(b.patterns))
	for s: Dictionary in b.shops.values():
		_blank(s, "keeper", b.people)
		_only(s.sells, _any, b.items)
	if b.rooms.is_empty():
		b.rooms["nowhere"] = TalForm.usual("room")
		b.rooms.nowhere.map = NOWHERE.duplicate()
	for r: Dictionary in b.rooms.values():
		_room(r, b)
	if not b.rooms.has(b.book.start.room):
		b.book.start.room = b.rooms.keys()[0]
		b.book.start.letter = "P"


static func _room(r: Dictionary, b: TalBook) -> void:
	if not b.areas.has(r.area):
		b.areas[r.area] = TalForm.usual("area")
	r.size = r.size.map(func(n: int) -> int: return maxi(n, 1))
	_only(r.doors, func(d: Dictionary) -> bool: return b.rooms.has(d.to))
	for c: Dictionary in r.chests.values():
		_only(c.items, _any, b.items)
	for f: Dictionary in r.finds.values():
		_blank(f, "item", b.items)
	for g: Dictionary in r.foes.values():
		g.who = g.who.filter(_known(b.foes))
	_only(r.foes, func(g: Dictionary) -> bool: return not g.who.is_empty())


static func _known(names: Dictionary) -> Callable:
	return func(id: String) -> bool: return names.has(id)


static func _any(_row: Variant) -> bool:
	return true


static func _blank(row: Dictionary, word: String, names: Dictionary) -> void:
	if not names.has(row[word]):
		row[word] = ""


## Leaves out what does not fit, and names that `names` does not know.
static func _only(table: Dictionary, fits: Callable, names: Dictionary = table) -> void:
	for id: Variant in table.keys():
		if not names.has(id) or not fits.call(table[id]):
			table.erase(id)
