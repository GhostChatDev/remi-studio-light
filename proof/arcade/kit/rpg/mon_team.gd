class_name MonTeam
extends RefCounted
## What a player owns: a party of up to six, storage for the rest, a bag, money and the creature book.

const PARTY_MAX: int = 6
const BOX_MAX: int = 120
const STACK_MAX: int = 99
const MONEY_MAX: int = 999999

var data: MonData
var party: Array[MonBeast] = []
var box: Array[MonBeast] = []
var bag: Dictionary = {}      # item -> how many
var money: int = 0
var seen: Dictionary = {}
var owned: Dictionary = {}


func _init(book: MonData) -> void:
	data = book


## Returns "party", "box" or "" when there is no room at all.
func add(b: MonBeast) -> String:
	if party.size() >= PARTY_MAX and box.size() >= BOX_MAX:
		return ""
	seen[b.kind] = true
	owned[b.kind] = true
	if party.size() < PARTY_MAX:
		party.append(b)
		return "party"
	box.append(b)
	return "box"


## Party to storage. The last one that can stand stays.
func store(place: int) -> bool:
	if party.size() < 2 or box.size() >= BOX_MAX or place < 0 or place >= party.size():
		return false
	if not party.any(func(b: MonBeast) -> bool: return b.alive() and b != party[place]):
		return false
	box.append(party.pop_at(place))
	box[-1].heal_all()
	return true


func take(place: int) -> bool:
	if party.size() >= PARTY_MAX or place < 0 or place >= box.size():
		return false
	party.append(box.pop_at(place))
	return true


func swap(a: int, b: int) -> void:
	var keep := party[a]
	party[a] = party[b]
	party[b] = keep


func able() -> bool:
	return party.any(func(b: MonBeast) -> bool: return b.alive())


func heal_all() -> void:
	for b in party:
		b.heal_all()


func count(item: String) -> int:
	return int(bag.get(item, 0))


func give(item: String, n: int) -> void:
	bag[item] = clampi(count(item) + n, 0, STACK_MAX)
	if bag[item] == 0:
		bag.erase(item)


func buy(item: String, n: int = 1) -> bool:
	var cost := int(data.items[item].price) * n
	if money < cost or count(item) + n > STACK_MAX:
		return false
	money -= cost
	give(item, n)
	return true


## Shops give half the price back.
func sell(item: String) -> bool:
	if count(item) < 1:
		return false
	give(item, -1)
	earn(int(data.items[item].price) / 2)
	return true


func earn(n: int) -> void:
	money = clampi(money + n, 0, MONEY_MAX)


func to_dict() -> Dictionary:
	var pack := func(b: MonBeast) -> Dictionary: return b.to_dict()
	return {"party": party.map(pack), "box": box.map(pack), "bag": bag.duplicate(), "money": money,
		"seen": seen.keys(), "owned": owned.keys()}


## Null when no usable party is left in the dictionary.
static func from_dict(book: MonData, d: Dictionary) -> MonTeam:
	var team := MonTeam.new(book)
	for part: Array in [[d.get("party", []), team.party, PARTY_MAX], [d.get("box", []), team.box, BOX_MAX]]:
		for one: Dictionary in part[0]:
			var b := MonBeast.from_dict(book, one)
			if b != null and part[1].size() < part[2]:
				part[1].append(b)
	if team.party.is_empty() and not d.get("party", []).is_empty():
		return null
	for item: String in d.get("bag", {}):
		if book.items.has(item):
			team.give(item, int(d.bag[item]))
	team.earn(int(d.get("money", 0)))
	for kind: String in d.get("seen", []):
		team.seen[kind] = true
	for kind: String in d.get("owned", []):
		team.owned[kind] = true
	return team
