@warning_ignore_start("integer_division")
class_name FightHit
extends RefCounted
## What happens when two fighters touch: hits, guards, counters, armour, juggles, throws, shots.

const S := FightBody.State
const K := FightMove.Kind
const L := FightMove.Level
const E := FightMove.Effect
enum Touch { NONE, HIT, BLOCK, ARMOR, THROW }


## Looks at both attacks first and only then lets them do their work, so nobody has an advantage from being first.
static func meet(sim: FightSim, a: FightBody, b: FightBody) -> void:
	var by_a: Touch = _touch(sim, a, b)
	var by_b: Touch = _touch(sim, b, a)
	if by_a == Touch.NONE and by_b == Touch.NONE:          # nearly always: nothing below would change anything
		return
	if by_a == Touch.THROW and by_b == Touch.THROW:
		_break_throw(sim, a, b)
		return
	if by_a == Touch.THROW and by_b != Touch.NONE:
		by_a = Touch.NONE
	if by_b == Touch.THROW and by_a != Touch.NONE:
		by_b = Touch.NONE
	var early_a: bool = _early(a)
	var early_b: bool = _early(b)
	var before := _before(sim)
	_mark(sim, a, b, by_a)
	_mark(sim, b, a, by_b)
	var move_a: FightMove = a.move()
	var move_b: FightMove = b.move()
	for pair: Array in [[a, by_a], [b, by_b]]:
		if pair[1] != Touch.NONE and pair[1] != Touch.THROW:
			pair[0].contact_t = pair[0].t
			pair[0].contact = 1 if pair[1] == Touch.HIT else (2 if pair[1] == Touch.BLOCK else 3)
	if by_a != Touch.NONE:
		_apply(sim, a, b, move_a, by_a, early_b, false, before)
	if by_b != Touch.NONE:
		_apply(sim, b, a, move_b, by_b, early_a, false, before)


## Marks of both, then health of both, before any hit of this step: a trade must not depend on who is worked out first.
static func _before(sim: FightSim) -> PackedInt32Array:
	var a: FightBody = sim.fighters[0]
	var b: FightBody = sim.fighters[1]
	return [a.marks, b.marks, a.hp, b.hp]


## A touch with the lantern burning leaves a mark, guarded or not. Marks are set for both sides before a hit wipes any off.
static func _mark(sim: FightSim, a: FightBody, d: FightBody, touch: Touch) -> void:
	if (touch == Touch.HIT or touch == Touch.BLOCK) and a.glow > 0 and a.marks < sim.rules.marks_max:
		a.marks += 1
		sim.say("mark", a.who, d.x, d.y + 1000, d.z, a.marks)


## Before the end of its active steps: being hit now is a counter hit.
static func _early(b: FightBody) -> bool:
	if b.state != S.ATTACK:
		return false
	var m: FightMove = b.data.moves[b.move_id]
	return b.t < m.startup + m.active


static func _touch(sim: FightSim, a: FightBody, d: FightBody) -> Touch:
	if a.state != S.ATTACK:
		return Touch.NONE
	var m: FightMove = a.data.moves[a.move_id]
	if a.t < m.startup or a.t >= m.startup + m.active or a.contact != 0 or m.shot_speed > 0 or a.pause > 0:
		return Touch.NONE
	var dx: int = d.x - a.x
	var dz: int = d.z - a.z
	var ahead: int = (dx * a.face_x + dz * a.face_z) / 1000
	var aside: int = absi(dx * a.face_z - dz * a.face_x) / 1000
	var body: int = sim.rules.hurt_radius
	var touch: Touch = Touch.NONE
	if ahead - body <= m.far and ahead + body >= m.near and aside <= m.wide + body and a.y + m.low_y <= d.hurt_high() and a.y + m.high_y >= d.hurt_low():
		touch = answer(sim, d, m)
	if touch == Touch.NONE and a.t == m.startup:
		sim.say("whiff", a.who, a.x + a.face_x * m.far / 1000, a.y + (m.low_y + m.high_y) / 2, a.z + a.face_z * m.far / 1000, m.weight)
	return touch


## How a fighter who stands in the way of a move takes it.
static func answer(sim: FightSim, d: FightBody, m: FightMove) -> Touch:
	if d.hp <= 0 or d.state >= S.GETUP or d.locked > 0:
		return Touch.NONE
	if m.level == L.THROW:
		if d.y > 0 or d.state >= S.HIT or d.state == S.CROUCH or d.state == S.PREJUMP or d.state == S.BACKDASH and not sim.rules.depth and d.t <= 6:
			return Touch.NONE
		if d.state == S.ATTACK and (d.move().safe_to >= d.t and d.move().safe_from <= d.t or d.hurt_high() - d.y <= 1050):
			return Touch.NONE
		return Touch.THROW
	if d.state == S.DOWN:
		return Touch.HIT if m.hits_down and d.juggle < 100 else Touch.NONE
	if d.state == S.ATTACK:
		var own: FightMove = d.data.moves[d.move_id]
		if d.t >= own.safe_from and d.t <= own.safe_to:
			return Touch.NONE
		if d.armor_left > 0 and d.t >= own.armor_from and d.t <= own.armor_to and m.level != L.LOW and m.kind != K.SUPER:
			return Touch.ARMOR
		return Touch.HIT
	return Touch.BLOCK if guards(sim, d, m) else Touch.HIT


## Does the stick of this fighter guard against this move right now?
static func guards(sim: FightSim, d: FightBody, m: FightMove) -> bool:
	match d.state:
		S.STAND, S.WALK_B, S.CROUCH, S.RISE, S.BLOCK:
			pass
		_:
			return false
	var r: FightRules = sim.rules
	var across: int = (d.dir - 1) % 3   # 0 away, 1 none, 2 toward
	if across == 2 or across == 1 and not r.neutral_guard:
		return false
	if d.dir <= 3:
		return m.level != L.OVERHEAD if r.crouch_blocks_mid else m.level == L.LOW or m.level == L.HIGH
	return m.level != L.LOW


static func _apply(sim: FightSim, a: FightBody, d: FightBody, m: FightMove, touch: Touch, early: bool, from_shot: bool, before: PackedInt32Array) -> void:
	if touch == Touch.THROW:
		_grab(sim, a, d, m)
		return
	var r: FightRules = sim.rules
	var heavy: int = m.weight
	var stop: int = r.pause_steps[heavy]
	d.pause = maxi(d.pause, stop)
	if not from_shot:
		a.pause = maxi(a.pause, stop)
	var lit: bool = a.glow > 0 or m.kind == K.SNUFF
	if touch != Touch.ARMOR:
		a.meter = mini(r.meter_max, a.meter + (m.meter_gain if touch == Touch.HIT else m.meter_gain / 2))
		d.meter = mini(r.meter_max, d.meter + m.meter_gain / 3)
	var spot_x: int = d.x - a.face_x * r.hurt_radius / 1000
	var spot_z: int = d.z - a.face_z * r.hurt_radius / 1000
	var spot_y: int = d.y + 350
	if not from_shot and d.state != S.DOWN:
		spot_y = (maxi(a.y + m.low_y, d.hurt_low()) + mini(a.y + m.high_y, d.hurt_high())) / 2
	if not from_shot or not d.in_air():
		d.dir_x = a.face_x
		d.dir_z = a.face_z
		if from_shot:
			d.dir_x = 1000 if d.x > a.x else -1000
	if touch == Touch.BLOCK:
		_guarded(sim, a, d, m, r.glow_chip if lit else (r.chip_special if m.kind == K.SPECIAL or m.kind == K.SUPER else 0))
		sim.say("block", a.who, spot_x, spot_y, spot_z, heavy, {"move": m.id})
		return
	var damage: int = m.damage
	if m.kind == K.SNUFF:
		damage += m.damage * before[a.who] / 2
	damage = damage * r.scale[mini(d.taken, r.scale.size() - 1)] / 100
	if early:
		damage = damage * r.counter_damage / 100
	if before[2 + a.who] * 100 <= a.data.hp * r.low_health:
		damage = damage * r.low_health_damage / 100
	damage = maxi(1, damage)
	if touch == Touch.ARMOR:
		d.hp -= damage
		if d.hp > 0:
			d.armor_left -= 1
			sim.say("armor", d.who, spot_x, spot_y, spot_z, heavy, {"damage": damage, "move": m.id})
			return
	else:
		d.hp -= damage
	d.hp = maxi(0, d.hp)
	var late: bool = d.state == S.ATTACK and not early
	d.taken += 1
	d.taken_damage += damage
	a.combo = d.taken
	a.combo_damage = d.taken_damage
	d.marks = maxi(0, d.marks - 1)
	d.hit_level = 0 if m.level == L.HIGH or m.level == L.OVERHEAD else (2 if m.level == L.LOW else 1)
	sim.say("counter" if early else "hit", a.who, spot_x, spot_y, spot_z, heavy, {"move": m.id, "damage": damage, "combo": d.taken, "punish": late})
	_suffer(sim, a, d, m, early, before[a.who])


static func _guarded(sim: FightSim, a: FightBody, d: FightBody, m: FightMove, chip: int) -> void:
	if chip > 0:
		d.hp = maxi(1, d.hp - maxi(1, m.damage * chip / 100))   # nobody falls from a guarded hit
	d.state = S.BLOCK
	d.t = 0
	d.dur = m.blockstun
	d.low = 1 if d.dir <= 3 else 0
	d.push_left = m.push_block
	if a.y > 0:
		d.dur = maxi(d.dur, 14)


## What the hit does to the body: stun, launch, juggle, bounce, wall, floor.
static func _suffer(sim: FightSim, a: FightBody, d: FightBody, m: FightMove, early: bool, marks: int) -> void:
	var r: FightRules = sim.rules
	var effect: E = m.effect
	var lift: int = m.vy
	if early and m.counter_effect != E.NONE:
		effect = m.counter_effect
		lift = m.counter_vy
	if m.kind == K.SNUFF:
		effect = [E.NONE, E.NONE, E.SPLAT, E.LAUNCH][mini(marks, 3)]
		a.marks = 0
	var was: int = d.state
	d.move_id = -1
	d.contact = 0
	d.contact_t = 0
	d.push_left = 0
	d.queued = -1
	if d.taken >= r.combo_cap or d.hp <= 0:
		_throw_off(d, 72, 30)
		d.locked = 1
		return
	if was == S.DOWN:
		d.t = 0
		d.juggle += 100   # once per time on the floor
		return
	if d.in_air() or was == S.SPLAT or was == S.CRUMPLE:
		var fresh: bool = was != S.LAUNCHED and was != S.SPLAT and was != S.CRUMPLE
		d.juggle += m.points
		if d.juggle > r.juggle_limit or fresh and effect == E.NONE and not r.depth:
			_throw_off(d, 60, m.shove)
			d.locked = 1
			return
		if was == S.SPLAT:
			d.juggle += 1
			d.t = maxi(0, r.splat_steps - 34 + d.juggle * 2)
			return
		_throw_off(d, m.pop - maxi(0, d.y - 300) / r.juggle_fade, m.shove)
		if effect == E.LAUNCH and fresh:
			d.vy = lift
			sim.say("launch", a.who, d.x, d.y, d.z, m.weight)
		elif effect == E.SPLAT:
			d.air_v = maxi(m.shove, 70)
			d.vy = 50
		elif effect == E.BOUND and d.extender == 0:
			d.extender = 1
			d.bounce = 1
			d.vy = -70
		elif effect == E.KNOCKDOWN and not r.depth:
			d.locked = 1
		return
	match effect:
		E.NONE:
			d.state = S.HIT
			d.t = 0
			d.dur = maxi(4, m.hitstun + (r.counter_stun if early else 0) - maxi(0, d.taken - r.stun_decay_after))
			d.push_left = m.push
			d.low = 1 if was == S.CROUCH and not r.depth else 0
			if a.y > 0:
				d.dur = maxi(d.dur, 16)
		E.LAUNCH:
			_throw_off(d, lift, 9)
			sim.say("launch", a.who, d.x, d.y, d.z, m.weight)
		E.KNOCKDOWN:
			_throw_off(d, 62, 24)
			d.locked = 1
		E.CRUMPLE:
			d.state = S.CRUMPLE
			d.t = 0
			d.dur = r.crumple_steps
		E.SPLAT:
			_throw_off(d, 62, 90)
		E.BOUND:
			_throw_off(d, 40, 12)
			d.locked = 1


static func _throw_off(d: FightBody, up: int, along: int) -> void:
	d.state = S.LAUNCHED
	d.t = 0
	d.vy = up
	d.air_v = along
	d.bounce = 0


static func _grab(sim: FightSim, a: FightBody, d: FightBody, m: FightMove) -> void:
	a.state = S.HOLD
	a.t = 0
	a.dur = m.hold_steps
	a.contact = 1
	d.state = S.HELD
	d.t = 0
	d.dur = m.hold_steps
	d.move_id = -1
	d.grab = 0
	d.y = 0
	sim.say("throw", a.who, d.x, 1200, d.z, 2, {"move": m.id, "window": m.break_window})


static func _break_throw(sim: FightSim, a: FightBody, d: FightBody) -> void:
	for pair: Array in [[a, d], [d, a]]:
		var me: FightBody = pair[0]
		var they: FightBody = pair[1]
		me.state = S.TECH
		me.t = 0
		me.dur = sim.rules.tech_steps
		me.move_id = -1
		me.push_left = 420
		me.dir_x = -me.face_x if me == a else they.face_x
		me.dir_z = -me.face_z if me == a else they.face_z
	sim.say("tech", d.who, (a.x + d.x) / 2, 1200, (a.z + d.z) / 2, 2)


## One step of a throw that has caught: the window to break it, the damage, the end.
static func hold(sim: FightSim, a: FightBody, d: FightBody) -> void:
	var m: FightMove = a.data.moves[a.move_id]
	if a.t <= m.break_window and d.grab != 0 and (d.grab & m.break_buttons) == m.break_buttons and (d.grab & ~m.break_buttons) == 0:
		_break_throw(sim, a, d)
		return
	var apart: int = 620
	if a.t == a.dur - 18 and sim.phase_id == FightSim.FIGHT:   # once the round is decided a throw still ends, but no longer hurts
		var damage: int = maxi(1, m.damage * (sim.rules.low_health_damage if a.hp * 100 <= a.data.hp * sim.rules.low_health else 100) / 100)
		d.hp = maxi(0, d.hp - damage)
		d.taken = 1
		d.taken_damage = damage
		a.combo = 1
		a.combo_damage = damage
		a.meter = mini(sim.rules.meter_max, a.meter + m.meter_gain)
		sim.say("hit", a.who, d.x, 700, d.z, 3, {"move": m.id, "damage": damage, "combo": 1, "punish": false})
	elif a.t >= a.dur:
		if m.swap:
			a.face_x = -a.face_x
			a.face_z = -a.face_z
		apart = 900
		d.state = S.DOWN
		d.dur = 0
		d.t = 0
		d.juggle = 100
		a.state = S.STAND
		a.t = 0
		a.move_id = -1
		sim.say_at("land", d, 3)
	d.x = a.x + a.face_x * apart / 1000
	d.z = a.z + a.face_z * apart / 1000


static func fly_shots(sim: FightSim) -> void:
	var left: Array[FightShot] = []
	for shot in sim.shots:
		shot.x += shot.speed
		shot.life -= 1
		if shot.life > 0 and absi(shot.x) <= sim.rules.half_x + 400:
			left.append(shot)
	if left.size() == 2 and left[0].who != left[1].who and absi(left[0].x - left[1].x) < 380 and absi(left[0].y - left[1].y) < 500:
		sim.say("clash", 0, (left[0].x + left[1].x) / 2, left[0].y, 0, 2)
		left.clear()
	sim.shots = left.duplicate()
	var before := _before(sim)
	var landed: Array[Array] = []
	for shot in left:
		var a: FightBody = sim.fighters[shot.who]
		var d: FightBody = sim.fighters[1 - shot.who]
		var m: FightMove = a.data.moves[shot.move_id]
		if absi(d.x - shot.x) > sim.rules.hurt_radius + m.shot_size or shot.y + m.shot_size < d.hurt_low() or shot.y - m.shot_size > d.hurt_high():
			continue
		var touch: Touch = answer(sim, d, m)
		if touch == Touch.NONE:
			continue
		sim.shots.erase(shot)
		_mark(sim, a, d, touch)
		landed.append([a, d, m, touch, _early(d)])
	for one in landed:
		_apply(sim, one[0], one[1], one[2], one[3], one[4], true, before)
