class_name TalSlots
extends RefCounted
## Saved games: three slots, each with a second copy; a damaged file is noticed, old ones are brought up to date.
##   tale.slots.use(1); tale.slots.save()                 the stones save by themselves into the slot that is used
##   tale.slots.load(1) -> ""  or why not                 tale.slots.look(1) -> {"is": "empty" | "good" | "second" | "broken", "level", "room", "steps", ...}
## "second": the file was damaged, the one before it is read. "broken": both are; it is never written over without asking.
## Names that were changed in the data: book.json, version and moved. A word of `now` that an old file lacks gets its usual value.

const COUNT: int = 3

var folder: String = "user://"          # tests give their own
var slot: int = 1
var told: Array[String] = []            # what had to be mended while loading
var _g: TalGame


func _init(tale: TalGame) -> void:
	_g = tale


func path(n: int) -> String:
	return "%s%s_%d.save" % [folder, _g.book.book.name, n]


func use(n: int) -> void:
	slot = clampi(n, 1, COUNT)


## quiet: a word only if it failed.
func save(n: int = slot, quiet: bool = false) -> bool:
	var ok := MonSave.write(path(n), {"format": TalGame.FORMAT, "version": _g.book.book.version, "now": _g.put_away(), "level": _g.now.level, "room": _g.now.room, "steps": _g.now.steps, "found": _g.map.percent()})
	if not ok or not quiet:
		_g.told.emit("saved" if ok else "not_saved", {"n": n})
	return ok


func look(n: int) -> Dictionary:
	var any := FileAccess.file_exists(path(n)) or FileAccess.file_exists(MonSave.second(path(n)))
	if not any:
		return {"is": "empty"}
	var got := MonSave.read(path(n))
	if got.is_empty() or not got.state.get("now") is Dictionary:
		return {"is": "broken"}
	return {"is": "good" if got.from == "file" else "second", "level": int(got.state.level), "room": str(got.state.room), "steps": int(got.state.steps), "found": int(got.state.get("found", 0)), "newer": int(got.state.get("version", 1)) > _g.book.book.version}


## "" when it is loaded, else a name of the language file: save.empty, save.broken, save.newer.
func load(n: int = slot) -> String:
	var is_ := look(n)
	if is_.is in ["empty", "broken"]:
		return "save." + is_.is
	if is_.newer:
		return "save.newer"
	var state: Dictionary = TalReader.whole(MonSave.read(path(n)).state)
	told.clear()
	var now: Dictionary = state.now
	if int(state.version) < _g.book.book.version:
		_move(now, int(state.version))
	_sweep(now)
	slot = n
	_g.take_in(now)
	return ""


func remove(n: int) -> void:
	MonSave.remove(path(n))


# --- older games -----------------------------------------------------------------------------------------------------------------------------------

## Gives things their new names, version by version.
func _move(now: Dictionary, from: int) -> void:
	for v in range(from + 1, _g.book.book.version + 1):
		var names: Dictionary = _g.book.book.moved.get(str(v), {})
		for kind: String in names:
			for old: String in names[kind]:
				_rename(now, kind, old, names[kind][old])
				told.append("%s %s is %s now" % [kind, old, names[kind][old]])


const WHERE: Dictionary = {"item": ["bag", "wears", "made", "found", "stock", "fills"], "quest": ["quests"], "flag": ["flags"], "skill": ["skills"], "pattern": ["patterns"],
	"room": ["room", "seen", "cleared", "opened", "unlocked", "stones"], "letter": ["opened", "unlocked", "stones"], "talk": ["heard", "remarks", "waits"], "foe": ["beaten"], "shop": ["stock", "stock_day", "fills"]}


func _rename(now: Dictionary, kind: String, old: String, new_: String) -> void:
	for part: String in WHERE.get(kind, []):
		now[part] = _renamed(now.get(part), kind, old, new_)


## The same with the other name, in names of dictionaries, in lists and in "room.letter".
func _renamed(v: Variant, kind: String, old: String, new_: String) -> Variant:
	if v is String:
		return new_ if v == old else new_ + (v as String).substr(old.length()) if kind == "room" and (v as String).begins_with(old + ".") else v
	if v is Array:
		return v.map(func(x: Variant) -> Variant: return _renamed(x, kind, old, new_))
	if v is Dictionary:
		var out := {}
		for k: String in v:
			var name_: String = _renamed(k, kind, old, new_)
			var is_: Variant = _renamed(v[k], kind, old, new_)
			out[name_] = out[name_] + is_ if out.get(name_) is int and is_ is int else is_
		return out
	return v


## Things the data does not know any more are left out, so nothing of an old game can break the new one.
func _sweep(now: Dictionary) -> void:
	for part: Array in [["bag", "item"], ["quests", "quest"], ["patterns", "pattern"], ["seen", "room"], ["stock", "shop"]]:
		var v: Variant = now.get(part[0], {})
		for name_: String in (v.keys() if v is Dictionary else v.duplicate()):
			if not name_ in _g.book.names(part[1]):
				v.erase(name_)
				told.append("%s \"%s\" is not in this game any more, it was left out" % [part[1], name_])
	for slot_: String in now.get("wears", {}).keys():
		if not _g.book.items.has(now.wears[slot_]) or not slot_ in _g.book.slots:
			now.wears.erase(slot_)
	for id: String in now.get("quests", {}):
		var steps: Array = _g.book.quests[id].steps
		var s: Dictionary = now.quests[id]
		if not s.done and s.at < steps.size():
			s.n.resize(steps[s.at].aims.size())
			s.n = s.n.map(func(x: Variant) -> int: return x if x is int else 0)
		elif not s.done:
			s.at = maxi(steps.size() - 1, 0)
			s.n = _g.quests._zeros(id, s.at)
	now.waits = now.get("waits", []).filter(func(w: Array) -> bool: return w[0] == "talk" and _g.book.talks.talks.has(w[1]))
	for id: String in now.get("seen", {}):               # a room that is smaller now has fewer fields
		var size: Array = _g.book.rooms[id].size
		now.seen[id] = now.seen[id].filter(func(field: int) -> bool: return field < size[0] * size[1])
	if not _g.book.rooms.has(now.get("room", "")):
		now.room = _g.book.book.start.room
		now.letter = _g.book.book.start.letter
