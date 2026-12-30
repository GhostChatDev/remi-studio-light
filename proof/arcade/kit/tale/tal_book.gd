class_name TalBook
extends RefCounted
## All data of an adventure, read from one folder. It never changes while one plays; what happened so far is kept in TalGame.
##   var book := TalBook.open("res://game/data")             book.items, .people, .quests, .foes, .shops, .levels, .world, .talks, .words
##   print(book.told + book.wrong_names)                      slips of the pen and wrong names, in plain sentences; the adventure runs all the same
##   print(book.t("item.bread"))                              a word of the language file, words.json
## Files: book.json, items.json, people.json, quests.json, foes.json, shops.json, levels.json, world.json, remarks.json, words.json, talks.txt.
## Every word in them: TalForm. Names of things need no line of their own, they are called by rule: item.bread, item.bread.says, person.dorrit, quest.nets ...

var folder: String = ""
var told: Array[String] = []
var wrong_names: Array[String] = []      # names that are nowhere, as TalNames found them before TalMend took them out
var book: Dictionary
var slots: Array
var items: Dictionary
var patterns: Dictionary
var people: Dictionary
var quests: Dictionary
var foes: Dictionary
var shops: Dictionary
var levels: Dictionary
var areas: Dictionary
var rooms: Dictionary
var remarks: Array
var talks: TalScript
var words: TalWords


static func open(at: String) -> TalBook:
	var b := TalBook.new()
	b.folder = at
	var all := {}
	for part: String in TalForm.FILES:
		all[part] = TalReader.file(at.path_join(part + ".json"), part, b.told, part in ["world", "book"])
	b._take(all)
	b.talks = TalScript.open(at.path_join("talks.txt"))
	b.words = TalWords.open(at, b.book.language, b.told)
	b.told.append_array(b.talks.told)
	b.wrong_names = TalNames.problems(b)
	TalMend.run(b)
	return b


func _take(all: Dictionary) -> void:
	book = all.book
	slots = all.items.slots
	items = all.items.items
	patterns = all.items.patterns
	people = all.people.people
	quests = all.quests.quests
	foes = all.foes.foes
	shops = all.shops.shops
	levels = all.levels
	areas = all.world.areas
	rooms = all.world.rooms
	remarks = all.remarks.remarks


func t(id: String, how: Dictionary = {}) -> String:
	return words.t(id, how)


## The names there are of a kind.
func names(kind: String) -> Array:
	match kind:
		"item": return items.keys()
		"foe": return foes.keys()
		"room": return rooms.keys()
		"person": return people.keys()
		"quest": return quests.keys()
		"talk": return talks.talks.keys()
		"skill": return book.skills
		"area": return areas.keys()
		"slot": return slots
		"pattern": return patterns.keys()
		"shop": return shops.keys()
		"time": return TalForm.TIMES
		"chest": return _places(["chests", "finds"])
		"door": return _places(["doors"])
	return []


## "reeds.C" for each letter of such a list, in all rooms.
func _places(parts: Array) -> Array:
	var out := []
	for id: String in rooms:
		for part: String in parts:
			for letter: String in rooms[id][part]:
				out.append("%s.%s" % [id, letter])
	return out


## "" if there is such a name, else a sentence.
func unknown(kind: String, name_: String) -> String:
	var all := names(kind)
	return "" if name_ in all else "there is no %s \"%s\".%s" % [kind, name_, TalForm.mean(name_, all)]


## "reeds.C" -> {"room": "reeds", "letter": "C"}
static func spot(id: String) -> Dictionary:
	return {"room": id.get_slice(".", 0), "letter": id.get_slice(".", 1)}


## The rooms of an area, in their order.
func rooms_of(area: String) -> Array:
	return rooms.keys().filter(func(id: String) -> bool: return rooms[id].area == area)


## The areas in the order in which one comes there.
func areas_in_order() -> Array:
	var out := areas.keys()
	out.sort_custom(func(a: String, b: String) -> bool: return [areas[a].order, a] < [areas[b].order, b])
	return out


func kind_of(item: String) -> String:
	return items[item].kind if items.has(item) else ""
