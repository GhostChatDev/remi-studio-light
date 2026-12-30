class_name TalSmall
extends RefCounted
## A whole adventure in a few lines, for the tests: two rooms, a miller, a guard, one foe, one quest, one pattern, one shop.
##   TalSmall.book()                                      without a fault
##   TalSmall.book({"quests.json": {"quests": {...}}})     files that are other; a text is written as it stands

static var AT: String = "user://tal_small_%d" % OS.get_process_id()      # one for each run: tests side by side would overwrite it
const TALKS: String = """
== miller_first
miller worried: Rats in the flour.
> I will help. -> miller_yes
> [has flour 2] Here is flour.
	* take flour 2
	* coins 7
> No.
	miller sad: Pity.
miller: Mind the step.
== miller_yes
* start rats
miller glad: Good!
== miller_day
if quest rats done
	miller glad: Quiet nights.
else if quest rats on
	miller: The rats?
else
	miller: Flour, flour.
== guard_day
guard: Nobody passes.
* craft guard
* shop mill
== gift
bee surprised: Look!
* give key
"""


static func files() -> Dictionary:
	return {
		"book.json": {"name": "small", "companion": "bee", "hero": "hero", "skills": ["swim"], "start": {"room": "mill", "coins": 10, "items": {"bun": 1}}},
		"items.json": {"slots": ["hat"], "items": {"bun": {"kind": "food", "heals": 20, "price": 4}, "pie": {"kind": "food", "heals": 60, "price": 9}, "flour": {"kind": "material", "price": 10}, "key": {"kind": "key"},
			"cap": {"kind": "gear", "slot": "hat", "defence": 1, "price": 10}, "helm": {"kind": "gear", "slot": "hat", "defence": 3, "attack": -1, "price": 20}}, "patterns": {"helm": {"makes": "helm", "of": {"flour": 2}, "coins": 5, "at": "guard"}}},
		"people.json": {"people": {"hero": {}, "bee": {}, "miller": {"places": [{"room": "mill", "letter": "M"}], "talks": [{"when": "quest rats new", "talk": "miller_first"}, {"talk": "miller_day"}]},
			"guard": {"places": [{"when": "time night", "room": "mill", "letter": "G"}, {"room": "yard", "letter": "G"}], "talks": [{"talk": "guard_day"}]}}},
		"quests.json": {"quests": {"rats": {"giver": "miller", "steps": [{"aims": [{"do": "hunt", "what": "rat", "n": 2}]}, {"aims": [{"do": "bring", "what": "flour", "n": 1, "to": "miller"}]}],
			"surprise": {"after": 1, "talk": "gift"}, "gives": {"xp": 30, "coins": 20, "patterns": ["helm"], "skills": ["swim"]}}}},
		"foes.json": {"foes": {"rat": {"xp": 10, "coins": [1, 3], "drops": [{"item": "flour", "chance": 0.25}]}}},
		"shops.json": {"shops": {"mill": {"keeper": "guard", "sells": {"bun": 2, "cap": 1}, "pays": 0.5}}},
		"levels.json": {"first": 40, "grows": 1.5, "most": 5},
		"world.json": {"areas": {"farm": {"order": 1, "level": 1}}, "rooms": {
			"mill": {"area": "farm", "at": [0, 0], "size": [2, 1], "map": ["#..........#", "#P.M.G.C.D.#", "############"], "doors": {"D": {"to": "yard", "letter": "D"}}, "chests": {"C": {"coins": 5, "key": "key", "lock": 1, "secret": true}}},
			"yard": {"area": "farm", "at": [2, 0], "size": [2, 1], "map": ["#..........#", "#D.G.R.S.W.#", "############"], "stones": ["S"], "doors": {"D": {"to": "mill", "letter": "D"}, "W": {"to": "mill", "letter": "P", "needs": "knows swim"}}, "foes": {"R": {"who": ["rat", "rat"]}}}}},
		"remarks.json": {"remarks": [{"talk": "gift", "room": "yard"}]},
		"words.json": {"title": "Small", "item": {"bun": "Bun", "pie": "Pie", "flour": "Flour", "key": "Key", "cap": "Cap", "helm": "Helm"}, "person": {"hero": "Hero", "bee": "Bee", "miller": "Miller", "guard": "Guard"},
			"quest": {"rats": "Rats", "rats.1": "Beat two", "rats.2": "Bring flour", "rats.done": "Done"}, "foe.rat": "rats", "shop.mill": "Mill", "area.farm": "Farm", "room": {"mill": "Mill", "yard": "Yard"}, "slot.hat": "Hat", "skill.swim": "Swim"},
		"talks.txt": TALKS}


static func write(change: Dictionary = {}) -> void:
	DirAccess.make_dir_recursive_absolute(AT)
	var all := files().merged(change, true)
	for file: String in all:
		var text: String = all[file] if all[file] is String else JSON.stringify(all[file], "\t")
		FileAccess.open(AT.path_join(file), FileAccess.WRITE).store_string(text)


static func book(change: Dictionary = {}) -> TalBook:
	write(change)
	return TalBook.open(AT)


## The usual file with one value other: with("items.json", ["items", "bun", "price"], "dear")
static func with(file: String, way: Array, value: Variant) -> Dictionary:
	var all: Dictionary = files()[file]
	var d: Variant = all
	for i in way.size() - 1:
		d = d[way[i]]
	if value == null:
		d.erase(way[-1])
	else:
		d[way[-1]] = value
	return {file: all}
