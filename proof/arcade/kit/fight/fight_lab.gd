@warning_ignore_start("integer_division")
class_name FightLab
extends RefCounted
## A tireless training partner that looks for combos: it tries every move after every hit and keeps the best ways.
## Used by the tests to prove that no combo is endless or too strong, and to find the combos in the data files.
##   FightLab.new(FightData.load_id("tove"), FightData.load_id("idris")).search({"width": 12})

const S := FightBody.State
const DASHES: Array[int] = [0, 4, 9]   # steps of a dash before the next move; 0 is none
const DEEPEST: int = 24                # moves in a row; the rules must stop a combo long before

var sim: FightSim
var tried: int = 0

var _me: FightBody
var _they: FightBody


func _init(a: FightData, b: FightData) -> void:
	var rules := FightRules.of_kind(a.kind)
	rules.intro_steps = 0
	rules.round_steps = 0
	sim = FightSim.new(rules, a, b, 1)
	_me = sim.fighters[0]
	_they = sim.fighters[1]
	_they.hp = 1000000   # the combo must end by the rules, not because someone falls


## Options: width (ways kept for each length), wall (start with the back of the other one near the wall), counter (the first hit is a counter hit),
## meter (start with a full one), by ("damage" or "hits"), starts (ids; empty = every move).
## Gives {"path", "hits", "damage", "steps", "all"}: the best one, and in "all" the best for each starting move.
func search(options: Dictionary = {}) -> Dictionary:
	var width: int = options.get("width", 10)
	var by: String = options.get("by", "damage")
	var starts: Array = options.get("starts", [])
	_me.meter = sim.rules.meter_max if options.get("meter", false) else 0
	var gap: int = sim.rules.push_radius * 2 + 60
	_they.x = sim.rules.half_x - 700 if options.get("wall", false) else 0
	_me.x = _they.x - gap
	sim.step(0, 0)
	var clean := sim.save()
	var best: Dictionary = {"path": [], "hits": 0, "damage": 0, "steps": 0, "all": {}}
	var ways: Array[Dictionary] = []
	for m in _me.data.moves:
		if m.buttons == 0 or not m.from & (FightMove.From.STAND | FightMove.From.CROUCH) or not starts.is_empty() and not starts.has(m.id) or m.meter_cost > _me.meter:
			continue
		sim.load_state(clean)
		if m.kind == FightMove.Kind.SNUFF:
			continue
		if options.get("counter", false):
			_they.state = S.ATTACK
			_they.move_id = _slowest(_they.data)
			_they.t = 1
		FightAct.start(sim, _me, m.index, true)
		sim.flash = 0
		if _run(0):
			ways.append(_way([m.id], 0))
	for depth in DEEPEST:
		for way in ways:
			if way[by] > best[by]:
				for key: String in ["path", "hits", "damage", "steps"]:
					best[key] = way[key]
			var first: String = way.path[0]
			if not best.all.has(first) or best.all[first].damage < way.damage:
				best.all[first] = {"path": way.path, "hits": way.hits, "damage": way.damage, "steps": way.steps}
		var more: Array[Dictionary] = []
		for way in ways:
			_follow(way, more)
		if more.is_empty():
			break
		# a way with more hits is worth following even when another did more damage so far
		var worth: int = 1000 if by == "hits" else _me.data.hp / 30
		more.sort_custom(func(p: Dictionary, q: Dictionary) -> bool:
			var vp: int = p.damage + p.hits * worth
			var vq: int = q.damage + q.hits * worth
			return vp > vq if vp != vq else p.steps < q.steps)
		ways = _different(more, width, by)
	return best


## Plays one way by hand, moves and "dash", each as early as it can go. {"hits", "damage", "whole": every move of it hit}
func play(path: Array, options: Dictionary = {}) -> Dictionary:
	_they.x = sim.rules.half_x - 700 if options.get("wall", false) else 0
	_me.x = _they.x - sim.rules.push_radius * 2 - 60
	_me.meter = sim.rules.meter_max if options.get("meter", false) else 0
	sim.step(0, 0)
	var dash: bool = false
	var landed: int = 0
	var damage: int = 0
	for i in path.size():
		if path[i] == "dash":
			dash = true
			continue
		var to: int = _me.data.place(path[i])
		if i == 0:
			if options.get("counter", false):
				_they.state = S.ATTACK
				_they.move_id = _slowest(_they.data)
				_they.t = 1
		elif not _ready_for(to, dash):
			break
		FightAct.start(sim, _me, to, true)
		sim.flash = 0
		var going: bool = _run(landed)
		if _they.taken <= landed:
			break
		landed = _they.taken
		damage = _they.taken_damage
		dash = false
		if not going and i < path.size() - 1:
			break
	return {"hits": landed, "damage": damage, "whole": landed == path.size() - path.count("dash")}


## Waits until the move that just hit lets this one follow: as a string, as a cancel, or after its end (and a dash).
func _ready_for(to: int, dash: bool) -> bool:
	var m: FightMove = _me.move()
	if m != null and not dash:
		for link in m.next:
			if link[2] == to:
				return _wait(func() -> bool: return _me.t >= link[5])
		if m.cancel_ids.has(to) or (m.cancel_kinds >> _me.data.moves[to].kind) & 1:
			return _wait(func() -> bool: return _me.t > _me.contact_t)
	if not _wait(func() -> bool: return _me.is_free()):
		return false
	if dash:
		_me.state = S.DASH
		_me.t = 0
		_me.dur = sim.rules.dash_steps
		for i in DASHES[1] + (0 if sim.rules.depth else 4):
			sim.step(0, 0)
	return true


func _way(path: Array, steps: int) -> Dictionary:
	return {"state": sim.save(), "path": path, "hits": _they.taken, "damage": _they.taken_damage, "steps": steps}


## Steps on until the hits go up (true) or the combo is over (false).
func _run(hits: int) -> bool:
	tried += 1
	for i in 90:
		if _me.is_free() and i > 0 or _me.state == S.LAND:
			return false
		sim.step(0, FightInput.bits_for(6 if hits == 0 else 4, 0, sim.flip == 1))   # walks into the first one, then tries to guard
		if _they.taken > hits:
			return _they.locked == 0 and _they.state != S.DOWN and _they.state != S.HELD
		if _they.taken < hits:
			return false
	return false


## Every next move from this way: links and cancels of the move that just hit, and all others as soon as the attacker is free.
func _follow(way: Dictionary, more: Array[Dictionary]) -> void:
	sim.load_state(way.state)
	var m: FightMove = _me.move()
	if m != null:
		for link in m.next:
			sim.load_state(way.state)
			if _wait(func() -> bool: return _me.t >= link[5]):
				_try(way, more, link[2], "")
		for n in _me.data.moves:
			if m.cancel_ids.has(n.index) or (m.cancel_kinds >> n.kind) & 1 and n.from & FightMove.From.STAND:
				sim.load_state(way.state)
				if _me.contact == 1 and n.meter_cost <= _me.meter and _wait(func() -> bool: return _me.t > _me.contact_t):
					_try(way, more, n.index, "")
	sim.load_state(way.state)
	if not _wait(func() -> bool: return _me.is_free()):
		return
	var ready := sim.save()
	for dash in DASHES:
		sim.load_state(ready)
		if dash > 0:
			_me.state = S.DASH
			_me.t = 0
			_me.dur = sim.rules.dash_steps
			for i in dash + (0 if sim.rules.depth else 4):
				sim.step(0, 0)
			if _they.taken < way.hits:
				continue
		var begun := sim.save()
		for n in _me.data.moves:
			if n.buttons != 0 and n.from & (FightMove.From.STAND | FightMove.From.CROUCH) and n.meter_cost <= _me.meter and n.kind != FightMove.Kind.SNUFF and n.kind != FightMove.Kind.LANTERN:
				if dash > 0 and n.dir == 6:
					continue   # forward again right after a dash is read as another double tap
				sim.load_state(begun)
				_try(way, more, n.index, "dash" if dash > 0 else "")


func _wait(ready: Callable) -> bool:
	var hits: int = _they.taken
	for i in 90:
		if ready.call():
			return true
		sim.step(0, 0)
		if _they.taken < hits:
			return false
	return false


func _try(way: Dictionary, more: Array[Dictionary], move_id: int, before: String) -> void:
	var from: int = sim.step_no
	FightAct.start(sim, _me, move_id, true)
	sim.flash = 0
	if _run(way.hits) or _they.taken > way.hits:
		var path: Array = way.path.duplicate()
		if before != "":
			path.append(before)
		path.append(_me.data.moves[move_id].id)
		more.append(_way(path, way.steps + sim.step_no - from + 1))


## The best few, but not all with the same last move, so the search does not get stuck in one idea.
func _different(sorted: Array[Dictionary], width: int, by: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var last: Dictionary = {}
	for way in sorted:
		var key: String = way.path[0] + way.path[-1] if by == "hits" else way.path[-1]
		if last.get(key, 0) < 2:
			last[key] = last.get(key, 0) + 1
			out.append(way)
			if out.size() >= width:
				break
	return out


func _slowest(c: FightData) -> int:
	var slow: int = 0
	for m in c.moves:
		if m.startup > c.moves[slow].startup and m.armor_hits == 0 and m.duck_to < 0 and m.hop_to < 0 and not m.low_body:
			slow = m.index
	return slow
