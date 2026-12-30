class_name FightChoice
extends RefCounted
## Which move fits this moment, read out of the data of a character. Only functions; used by the computer fighter.

const K := FightMove.Kind
const L := FightMove.Level


## A move that beats someone in the air: unhittable or tall.
static func riser(sim: FightSim, me: FightBody) -> FightMove:
	var best: FightMove = null
	for m in me.data.moves:
		if m.buttons != 0 and m.from & FightMove.From.STAND and m.high_y >= 1650 and m.meter_cost == 0 and loaded(sim, me, m) and m.level != L.HIGH:
			if best == null or m.startup < best.startup:
				best = m
	return best


## A move that has to be charged is ready only when the stick has been held long enough. Every other move always is.
static func loaded(sim: FightSim, me: FightBody, m: FightMove) -> bool:
	if m.motion & 192 == 0:
		return true
	var run: int = me.runs[me.head]
	return sim.step_no - (run >> 4) >= FightInput.CHARGE_STEPS and (run & 15 <= 3 if m.motion == 128 else run % 16 % 3 == 1)


## Is there a combo in the data that begins with this move and costs nothing?
static func opens(me: FightBody, m: FightMove) -> bool:
	return me.data.combos.any(func(combo: Dictionary) -> bool: return not combo.has("cost") and combo.start.has(m.id))


## The hardest answer that is fast enough and reaches. In a guard the way of the stick to a move is made while waiting (`ready`), else it costs time.
static func punish(sim: FightSim, me: FightBody, steps: int, gap: int, ready: bool = true, most_travel: int = 9999, foe_low: bool = false) -> FightMove:
	var best: FightMove = null
	var worth: int = 0
	var stance: int = FightMove.From.STAND | FightMove.From.CROUCH
	if sim.rules.depth and (me.state == FightBody.State.CROUCH and me.t > FightAct.FULL_CROUCH or me.state == FightBody.State.RISE):
		stance |= FightMove.From.RISE
	elif me.state == FightBody.State.SIDE or me.state == FightBody.State.SIDEWALK:
		stance |= FightMove.From.SIDE
	for m in me.data.moves:
		if m.buttons == 0 or not m.from & stance or m.startup > steps or m.level == L.THROW or m.meter_cost > me.meter or not loaded(sim, me, m):
			continue
		if m.kind == K.SNUFF or m.kind == K.LANTERN or m.reach(sim.rules.hurt_radius) < gap + 60 or m.shot_speed > 0 or foe_low and m.level == L.HIGH:
			continue
		if m.travel() > most_travel or not ready and m.startup + way_in(m) > steps:
			continue
		var value: int = m.damage * (3 if m.launches() else 2)
		if value > worth and (stance <= 3 or m.dir <= 3 or FightAct.find(me, stance & ~FightMove.From.CROUCH, m.buttons, m.dir, m.motion, sim) == m.index):
			worth = value
			best = m
	return best


## A move that nothing can hit until it hits itself: the way out from under quick blows without a gap.
static func reversal(sim: FightSim, me: FightBody, gap: int) -> FightMove:
	var best: FightMove = null
	for m in me.data.moves:
		if m.buttons != 0 and m.from & FightMove.From.STAND and m.safe_from <= 1 and m.safe_to >= m.startup and m.meter_cost <= me.meter and m.reach(sim.rules.hurt_radius) >= gap + 60 and loaded(sim, me, m):
			if best == null or m.damage > best.damage:
				best = m
	return best


## A move to lay in the way of someone who walks in to do `habit` from its full range: [move, steps to wait], or empty.
## `free`: steps until the other one can walk.
static func meet(sim: FightSim, me: FightBody, habit: FightMove, gap: int, free: int, walk: int) -> Array:
	var radius: int = sim.rules.hurt_radius
	var best: Array = []
	var worth: int = 0
	for m in me.data.moves:
		if m.buttons == 0 or not m.from & 3 or m.level == L.THROW or m.motion != 0 or m.meter_cost > 0 or m.kind == K.SNUFF or m.kind == K.LANTERN or m.level == L.HIGH and habit.low_body:
			continue
		var there: int = free + maxi(0, gap - m.reach(radius) + 60) / walk + 1
		if m.reach(radius) < habit.reach(radius) - 40 or there < m.startup or there > free + maxi(0, gap - habit.reach(radius)) / walk + habit.startup - 3:
			continue
		if m.damage > worth:
			worth = m.damage
			best = [m, there - m.startup]
	return best


## Steps the stick needs before the button of this move can be pressed.
static func way_in(m: FightMove) -> int:
	if m.motion & 192:
		return 0   # only used when it is charged
	var steps: int = 0
	var presses: Array = m.presses()
	for i in presses.size() - 1:
		steps += presses[i][2]
	return steps


## Picks a move for this distance out of the data. Low levels take anything, high levels weigh risk and reward.
static func attack(sim: FightSim, me: FightBody, gap: int, foe_low: bool, smart: bool, dice: Callable) -> FightMove:
	var pick: FightMove = null
	var sum: int = 0
	for m in me.data.moves:
		if m.buttons == 0 or not m.from & (FightMove.From.STAND | FightMove.From.CROUCH) or m.meter_cost > me.meter or m.shot_speed > 0 and gap < 1500:
			continue
		if m.kind == K.LANTERN and me.glow_used != 0 or m.kind == K.SNUFF and me.glow == 0 or m.motion & 192 != 0 and me.dir > 3:
			continue
		var weight: int = 10
		if m.kind == K.SNUFF:
			weight = 60 if me.marks >= 2 else 0
		elif m.kind == K.LANTERN:
			weight = 25
		if smart:
			var reach: int = m.reach(sim.rules.hurt_radius)
			if reach < gap + 40 or m.startup > 24:
				continue
			weight += clampi(m.adv_block + 8, -8, 10) * 2
			if m.level == L.LOW and not foe_low:
				weight += 14
			if m.level == L.THROW:
				weight += 12
			if m.level == L.HIGH and foe_low:
				weight = 1
			if me.data.kind == "classic_2d" and opens(me, m):
				weight += 25
			if m.safe_to > 0 or m.adv_block < -14:
				weight = 2
			if m.kind == K.SUPER:
				weight = 3
		if m.kind != K.SNUFF or weight > 0:
			weight = maxi(weight + m.want, 0)
		sum += weight
		if weight > 0 and dice.call(sum) < weight:
			pick = m
	return pick
