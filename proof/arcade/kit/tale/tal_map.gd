class_name TalMap
extends RefCounted
## The map that opens as one walks: rooms on fields, doors that ask for something, stones to travel from, how much was found.
##   tale.map.walk(0.4)                         she stands at 40 % of the room's width: the field there opens
##   tale.map.door("street", "G") -> {"to": "reeds", "letter": "A"} or {"no": "knows glide"}       going through opens it for good
##   tale.map.touch_stone("S")                  a stone is woken; tale.map.travel("reeds.S")          tale.map.percent("marsh") -> 0 to 100

var _g: TalGame


func _init(tale: TalGame) -> void:
	_g = tale


func see(room: String) -> void:
	if not _g.now.seen.has(room):
		_g.now.seen[room] = []
		_g.told.emit("room", {"id": room, "what": _g.book.t("room." + room)})


## part: where she stands, 0 left to 1 right; high: 0 top to 1 bottom.
func walk(part: float, high: float = 0.99) -> void:
	var r: Dictionary = _g.book.rooms.get(_g.now.room, {})
	if r.is_empty():
		return
	var x := clampi(floori(part * r.size[0]), 0, r.size[0] - 1)
	var y := clampi(floori(high * r.size[1]), 0, r.size[1] - 1)
	var field: int = y * r.size[0] + x
	var fields: Array = _g.now.seen.get_or_add(_g.now.room, [])
	if not field in fields:
		fields.append(field)
		fields.sort()
		_g.changed.emit()


# --- doors -----------------------------------------------------------------------------------------------------------------------------------------

func door(room: String, letter: String) -> Dictionary:
	var id := "%s.%s" % [room, letter]
	var d: Dictionary = _g.book.rooms[room].doors[letter]
	if not id in _g.now.unlocked:
		if not TalAsk.yes(d.needs, _g):
			return {"no": d.needs}
		if d.takes != "" and not _g.bag.take(d.takes):
			return {"no": "has " + d.takes}
		if d.needs != "" or d.takes != "" or d.secret:
			unlock(id)
			if d.secret:
				_g.told.emit("secret", {"id": id})
	return {"to": d.to, "letter": d.letter}


func unlock(id: String) -> void:
	if not id in _g.now.unlocked:
		_g.now.unlocked.append(id)


func is_shut(room: String, letter: String) -> bool:
	var d: Dictionary = _g.book.rooms[room].doors[letter]
	return not "%s.%s" % [room, letter] in _g.now.unlocked and (not TalAsk.yes(d.needs, _g) or d.takes != "" and _g.bag.count(d.takes) == 0)


## Is a thing or a chest there now?
func is_there(id: String) -> bool:
	var s := TalBook.spot(id)
	var r: Dictionary = _g.book.rooms[s.room]
	var c: Dictionary = r.chests.get(s.letter, r.finds.get(s.letter, {}))
	return not c.is_empty() and TalAsk.yes(c.when, _g) and not is_empty(id)


## Taken already; what grows again is only empty for that day.
func is_empty(id: String) -> bool:
	var s := TalBook.spot(id)
	var again: bool = _g.book.rooms[s.room].finds.get(s.letter, {}).get("again", false)
	return _g.now.opened.has(id) and not (again and _g.now.opened[id] != _g.now.day)


# --- stones ----------------------------------------------------------------------------------------------------------------------------------------

## She rests at a stone: it is healed and saved, and the stone can be travelled to from now on.
func touch_stone(letter: String) -> void:
	var id := "%s.%s" % [_g.now.room, letter]
	if not id in _g.now.stones:
		_g.now.stones.append(id)
		_g.told.emit("stone", {"what": _g.book.t("room." + _g.now.room)})
	_g.now.letter = letter
	_g.heal(999999)
	_g.slots.save()


func travel(id: String) -> bool:
	if not id in _g.now.stones:
		return false
	_g.ask_for("go", "%s %s" % [TalBook.spot(id).room, TalBook.spot(id).letter])
	return true


# --- how much was found ----------------------------------------------------------------------------------------------------------------------------

## Fields walked, chests and things found, secret doors, foes that never come back. "" is the whole world.
func percent(area: String = "") -> int:
	var all := 0
	var found := 0
	for id: String in _g.book.rooms:
		var r: Dictionary = _g.book.rooms[id]
		if area != "" and r.area != area:
			continue
		all += r.size[0] * r.size[1]
		found += (_g.now.seen.get(id, []) as Array).size()
		for letter: String in r.chests.keys() + r.finds.keys():
			if not r.finds.get(letter, {}).get("again", false):
				all += 1
				found += int(_g.now.opened.has("%s.%s" % [id, letter]))
		for letter: String in r.doors:
			if r.doors[letter].secret:
				all += 1
				found += int("%s.%s" % [id, letter] in _g.now.unlocked)
	return 0 if all == 0 else floori(100.0 * found / all)


## [found, all] of the secrets.
func secrets(area: String = "") -> Array[int]:
	var out: Array[int] = [0, 0]
	for id: String in _g.book.rooms:
		var r: Dictionary = _g.book.rooms[id]
		if area != "" and r.area != area:
			continue
		for part: String in ["chests", "finds", "doors"]:
			for letter: String in r[part]:
				if r[part][letter].secret:
					out[1] += 1
					var key := "%s.%s" % [id, letter]
					out[0] += int(_g.now.opened.has(key) or key in _g.now.unlocked)
	return out


## Where an aim of a quest can be done, as far as she has seen the world: [{"room", "letter"}]
func places_of(aim: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var what := str(aim.what)
	match aim.do:
		"talk", "bring":
			var who: String = what if aim.do == "talk" else aim.to
			if aim.do == "bring" and _g.bag.count(what) < aim.n:
				return _sources(what)
			var at := _g.people.where(who)
			if not at.is_empty():
				out.append(at)
		"reach", "clear":
			out.append({"room": what, "letter": ""})
		"hunt":
			for id: String in _g.book.rooms:
				for letter: String in _g.book.rooms[id].foes:
					if what in _g.book.rooms[id].foes[letter].who:
						out.append({"room": id, "letter": letter})
		"find":
			return _sources(what)
		"craft":
			for p: Dictionary in _g.book.patterns.values():
				if p.makes == what and p.at != "" and not _g.people.where(p.at).is_empty():
					out.append(_g.people.where(p.at))
	return out


## Rooms where a thing lies, or a foe that drops it walks. Chests are not told: they want to be found.
func _sources(item: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: String in _g.book.rooms:
		var r: Dictionary = _g.book.rooms[id]
		for letter: String in r.finds:
			if r.finds[letter].item == item and not r.finds[letter].secret and is_there("%s.%s" % [id, letter]):
				out.append({"room": id, "letter": letter})
		for letter: String in r.foes:
			if (r.foes[letter].who as Array).any(func(f: String) -> bool: return _g.book.foes.get(f, {"drops": []}).drops.any(func(d: Dictionary) -> bool: return d.item == item)):
				out.append({"room": id, "letter": letter})
	return out
