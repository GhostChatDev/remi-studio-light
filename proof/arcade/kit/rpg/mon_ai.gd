class_name MonAi
extends RefCounted
## Chooses for a side. Level 0 picks any move, level 1 the hardest hit, level 2 also thinks about who
## strikes first, what the foe can do back, status, boosts and changing the creature.
## It draws from the generator of the battle, so a battle with the same seed stays the same.

const RANDOM: int = 0
const DIRECT: int = 1
const CLEVER: int = 2


static func choose(battle: MonBattle, who: int, level: int) -> Dictionary:
	var slots: Array[int] = []
	var me := battle.sides[who].beast()
	for i in me.moves.size():
		if me.moves[i].breath > 0:
			slots.append(i)
	if slots.is_empty():
		return {"do": "move", "slot": 0}
	if level <= RANDOM:
		return {"do": "move", "slot": slots[battle.rng.randi_range(0, slots.size() - 1)]}
	var best := slots[0]
	var top := -1.0
	for i in slots:
		var worth := _direct(battle, who, me.moves[i].id) if level == DIRECT else _clever(battle, who, me.moves[i].id)
		worth += battle.rng.randf() * (12.0 if level == DIRECT else 3.0)
		if worth > top:
			top = worth
			best = i
	if level >= CLEVER:
		var to := _better_place(battle, who, top)
		if to >= 0:
			return {"do": "switch", "to": to}
	return {"do": "move", "slot": best}


## Who comes next after a fall: level 0 the next in line, the others whoever hits the foe best and takes least.
static func next_one(battle: MonBattle, who: int, level: int) -> int:
	var best := -1
	var top := -INF
	for i in battle.sides[who].party.size():
		if not battle.can_choose(who, {"do": "switch", "to": i}):
			continue
		if level <= RANDOM:
			return i
		var worth := match_up(battle, who, battle.sides[who].party[i])
		if worth > top:
			top = worth
			best = i
	return best


## Percent of the foe's health that a move takes on average.
static func _direct(battle: MonBattle, who: int, move: String) -> float:
	var foe := battle.sides[1 - who].beast()
	var hit := int(battle.data.moves[move].get("hit", 100)) / 100.0
	return minf(battle.expected(who, move), foe.hp) * hit * 100.0 / foe.max_hp()


static func _best_hit(battle: MonBattle, who: int) -> int:
	var most := 0
	for m in battle.sides[who].beast().moves:
		most = maxi(most, battle.expected(who, m.id))
	return most


static func _clever(battle: MonBattle, who: int, move: String) -> float:
	var m: Dictionary = battle.data.moves[move]
	var me := battle.sides[who].beast()
	var foe := battle.sides[1 - who].beast()
	var worth := _direct(battle, who, move)
	var danger := _best_hit(battle, 1 - who)
	var first := battle.stat(who, "speed") > battle.stat(1 - who, "speed") or int(m.get("first", 0)) > 0
	if int(m.power) > 0 and battle.expected(who, move, 85) >= foe.hp:
		worth += 60.0 if first else 30.0
		if danger >= me.hp and int(m.get("first", 0)) > 0:
			worth += 40.0
	var turns_left := float(me.hp) / maxf(danger, 1.0)
	for fx: Dictionary in m.get("fx", []):
		worth += _fx_worth(battle, who, fx, turns_left, me, foe) * int(fx.get("chance", 100)) / 100.0 \
			* int(m.get("hit", 100)) / 100.0
	return worth


static func _fx_worth(battle: MonBattle, who: int, fx: Dictionary, turns_left: float, me: MonBeast, foe: MonBeast) -> float:
	if fx.has("status"):
		var safe := foe.types().any(func(t: String) -> bool: return fx.status in battle.data.types[t].get("never", []))
		if foe.status != "" or safe or foe.hp * 3 < foe.max_hp():
			return 0.0
		return {"sleep": 55.0, "thorn": 38.0, "burn": 22.0, "chill": 30.0}[fx.status] * clampf(turns_left - 1.0, 0.0, 2.0) / 2.0
	if fx.has("stage"):
		var mine: bool = fx.get("to", "foe") == "me"
		var now: int = battle.sides[who if mine else 1 - who].stages[fx.stage]
		if turns_left < 2.2 or absi(now) >= 2 or foe.hp * 2 < foe.max_hp():
			return 0.0
		var good := mine == (int(fx.by) > 0)
		return (13.0 if good else -4.0) * absi(int(fx.by))
	if fx.has("mend"):
		var missing := 100.0 - me.hp * 100.0 / me.max_hp()
		return minf(missing, float(fx.mend)) * (1.0 if turns_left > 1.0 and turns_left < 3.0 else 0.4)
	if fx.has("drain"):
		return minf(100.0 - me.hp * 100.0 / me.max_hp(), 12.0)
	if fx.has("recoil"):
		return -6.0
	return 2.0


## How good a creature of the bench would stand: chart of its moves against the foe minus the foe's against it.
static func match_up(battle: MonBattle, who: int, b: MonBeast) -> float:
	var foe := battle.sides[1 - who].beast()
	var out := 1.0
	for m in b.moves:
		var move: Dictionary = battle.data.moves[m.id]
		if int(move.power) > 0:
			out = maxf(out, battle.data.effect(move.type, foe.types()) * int(move.power) / 60.0)
	var back := 1.0
	for m in foe.moves:
		var move: Dictionary = battle.data.moves[m.id]
		if int(move.power) > 0:
			back = maxf(back, battle.data.effect(move.type, b.types()) * int(move.power) / 60.0)
	return out - back + 2.0 * b.hp / b.max_hp()


static func _better_place(battle: MonBattle, who: int, best_move: float) -> int:
	var me := battle.sides[who].beast()
	var danger := _best_hit(battle, 1 - who)
	if best_move > 22.0 or danger * 100 < me.max_hp() * 45 or me.hp * 3 < me.max_hp():
		return -1
	var to := next_one(battle, who, CLEVER)
	if to < 0 or match_up(battle, who, battle.sides[who].party[to]) < match_up(battle, who, me) + 7.0:
		return -1
	return to
