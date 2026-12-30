class_name FightOneTrick
extends RefCounted
## A player who knows only one thing: he walks in and does the same move, or the same string, again and again.
## The tests use him to see whether the computer fighter notices.

var data: FightData
var first: FightMove
var kind: String
var text: String

var _rest: Array[PackedInt32Array] = []   # the string that belongs to it: direction, buttons
var _plan: Array = []


## `path`: the move, and for a string its follow-ups.
func _init(who: FightData, path: Array) -> void:
	data = who
	kind = who.kind
	first = who.get_move(path[0])
	text = "%s %s" % [who.id, "+".join(path)]
	var at: FightMove = first
	for i in range(1, path.size()):
		for way in at.next:
			if who.moves[way[2]].id == path[i]:
				_rest.append(PackedInt32Array([way[1], way[0]]))
		at = who.get_move(path[i])


## Every single move of a character that can be repeated from the floor or from a jump, and every string to its end.
static func all(who: FightData) -> Array[Array]:
	var out: Array[Array] = []
	for m in who.moves:
		if m.buttons == 0 or m.meter_cost > 0 or m.kind == FightMove.Kind.LANTERN or m.kind == FightMove.Kind.SNUFF:
			continue
		if m.from & (FightMove.From.STAND | FightMove.From.CROUCH | FightMove.From.AIR):
			_ends(who, m, [m.id], out)
	return out


static func _ends(who: FightData, m: FightMove, path: Array, out: Array[Array]) -> void:
	out.append(path)
	for way in m.next:
		if way[6] == 0 and path.size() < 4:
			_ends(who, who.moves[way[2]], path + [who.moves[way[2]].id], out)


func press(sim: FightSim, who: int) -> int:
	if _plan.is_empty():
		if first.from == FightMove.From.AIR:
			if sim.gap > 1500:
				_plan = [[6, 0, 4]]
			else:
				_plan = [[9, 0, 8], [5, 0, 8 if kind == "arena_3d" else 14], [5, first.buttons, 2], [5, 0, 14]]
		elif sim.gap > first.reach(sim.rules.hurt_radius) - 60:
			_plan = [[6, 0, 4]]
		else:
			_plan = first.presses()
			for more in _rest:
				_plan.append([5, 0, 7])
				_plan.append([more[0], more[1], 2])
			_plan.append([5 if kind == "arena_3d" else 4, 0, 3])
	var now: Array = _plan[0]
	now[2] -= 1
	if now[2] <= 0:
		_plan.pop_front()
	return FightInput.bits_for(now[0], now[1], sim.flip == who)
