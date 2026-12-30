class_name CmbHands
extends RefCounted
## Presses a row of a combo list like a thumb: each press as soon as the blow lets it in. For the check, the lab and the films.
##   var hands := CmbHands.new(scene.hero); hero.control = hands.bits; hands.press(CmbHands.row(list, "ground", "hit, hit, up hit"))
##   hands.press([[ActInput.ATTACK, 2], [0, OPEN], [ActInput.UP | ActInput.ATTACK, 2]])        [buttons, steps]; OPEN: until the next blow may come

const OPEN: int = -1
const WAYS: Dictionary = {"": 0, "up": ActInput.UP, "down": ActInput.DOWN, "forward": ActInput.RIGHT}

var hero: CmbHero
var extra: int = 0                     # held all the time, too
var _todo: Array = []
var _t: int = 0


func _init(of: CmbHero = null) -> void:
	hero = of


func press(todo: Array) -> void:
	_todo = todo.duplicate()
	_t = 0


func busy() -> bool:
	return not _todo.is_empty()


## Call it once for each step (as hero.control).
func bits() -> int:
	while not _todo.is_empty():
		var now: Array = _todo[0]
		if _t < now[1] or now[1] == OPEN and not _opened():
			_t += 1
			return now[0] | extra
		_todo.pop_front()
		_t = 0
	return extra


func _opened() -> bool:
	return hero.st == "attack" and hero.attack.allows("next", hero.t + 1, hero.connected) or hero.st in ["stand", "air"] and _t > 3


## The presses of a row, with a jump first when it is one of the air.
static func row(list: CmbList, book: String, path: String) -> Array:
	var out: Array = [[ActInput.JUMP, 16]] if book == "air" else []
	var first := true
	for word: String in path.split(", "):
		if not first:
			out.append([0, OPEN])
		first = false
		if word.begins_with("wait"):
			out.append([0, int(list.time("pause")) + 3])
		var way := word.trim_prefix("wait ").trim_suffix("hit").strip_edges()
		out.append([ActInput.ATTACK | int(WAYS.get(way, 0)), 2])
	return out
