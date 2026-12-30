class_name FightHabit
extends RefCounted
## What a computer fighter remembers of the other one's last attacks, so that nobody wins by doing one thing again and again.
## It is fed only with what the slow eyes have seen.

const KEEP: int = 8              # attacks it remembers
const YOUNG: int = 3             # a move this young may still turn into another one

var count: int = 0               # attacks seen so far; a new number is a new attack
var ways: Array[PackedInt32Array] = []   # the last attacks, oldest first; each with the string that followed

var _busy: bool = false
var _move: int = -1
var _t: int = 0


func clear() -> void:
	ways.clear()
	_busy = false


## One more look at the other fighter.
func look(data: FightData, attacks: bool, move_id: int, t: int) -> void:
	if attacks and (not _busy or move_id != _move or t < _t):
		if _busy and _t <= YOUNG and move_id != _move:
			ways[-1][-1] = move_id
		elif data.moves[move_id].from == 0 and not ways.is_empty():
			ways[-1].append(move_id)
		else:
			count += 1
			ways.append(PackedInt32Array([move_id]))
			if ways.size() > KEEP:
				ways.pop_front()
	_busy = attacks
	_move = move_id
	_t = t


## The attack that began at least `need` of the last `of`, with the longest string it remembers from it; empty for no habit.
func expected(need: int, of: int) -> PackedInt32Array:
	var recent := ways.slice(maxi(0, ways.size() - of))
	for i in range(recent.size() - 1, -1, -1):
		var same: int = 0
		for way in recent:
			same += 1 if way[0] == recent[i][0] else 0
		if same >= need:
			var longest: PackedInt32Array = []
			for way in ways:
				if way[0] == recent[i][0] and way.size() >= longest.size():
					longest = way
			return longest
	return []
