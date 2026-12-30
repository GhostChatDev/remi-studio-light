@warning_ignore_start("integer_division")
class_name FightAct
extends RefCounted
## What a fighter does in one step from its own buttons: walk, step, jump, start and link moves, fall, get up.
## Only functions; all state lives in FightSim and FightBody.

const S := FightBody.State
const K := FightMove.Kind
const JOIN_STEPS: int = 2      # two buttons this close together count as one press
const LATE_CHANGE: int = 3     # a move this young may still turn into a two-button move or a special
const RISE_STEPS: int = 8
const FULL_CROUCH: int = 8     # crouched this long, the next attack on the way up is a rising one


## Takes the buttons of this step into the history and the buffer.
static func read(sim: FightSim, b: FightBody, bits: int) -> void:
	if sim.phase_id != FightSim.FIGHT:
		bits = 0
	var dir: int = FightInput.direction(bits, sim.flip == b.who)
	var turned: bool = dir != b.dir
	if turned:
		b.dir = dir
		b.head = (b.head + 1) & 15
		b.runs[b.head] = sim.step_no * 16 + dir
	var pressed: int = bits & ~b.held & FightInput.BUTTONS
	b.held = bits
	if pressed == 0 and not (turned and sim.step_no - b.last_step <= LATE_CHANGE):
		return
	var motion: int = FightInput.motions(b.runs, b.head, sim.step_no)
	if pressed != 0:
		if sim.step_no - b.last_step <= JOIN_STEPS:
			pressed |= b.last_btn
		b.buf_btn = pressed
		b.buf_dir = dir
		b.buf_motion = motion
		b.buf_age = sim.rules.buffer + 1
		b.last_btn = pressed
		b.last_step = sim.step_no
		if b.state == S.HELD:
			b.grab |= pressed
	elif b.buf_btn != 0:
		b.buf_motion |= motion
	if b.state == S.ATTACK and b.t <= LATE_CHANGE and b.contact == 0 and b.y == 0:
		var now: FightMove = b.data.moves[b.move_id]
		var better: int = find(b, FightMove.From.STAND | FightMove.From.CROUCH, b.last_btn, dir, motion, sim)
		if better >= 0 and b.data.moves[better].score > now.score and now.kind <= K.COMMAND and (pressed != 0 or b.data.moves[better].motion != 0):
			start(sim, b, better, false)
			b.t = 0


static func act(sim: FightSim, b: FightBody, o: FightBody) -> void:
	b.t += 1
	if b.glow > 0 and sim.phase_id == FightSim.FIGHT:
		b.glow -= 1
		if b.glow == 0:
			b.marks = 0
			sim.say_at("glow_end", b)
	elif b.marks > 0 and (b.state != S.ATTACK or b.contact != 0 or b.data.moves[b.move_id].kind != K.SNUFF):
		b.marks = 0   # put out: the marks live only as long as the stroke that spends them
	match b.state:
		S.ATTACK:
			_attack(sim, b, o)
		S.HIT, S.BLOCK, S.TECH:
			if b.state == S.BLOCK:
				b.low = 1 if b.dir <= 3 else 0
			if b.t > b.dur:
				choose(sim, b, o)
			else:
				_slide(b)
		S.LAUNCHED:
			_fall(sim, b)
		S.SPLAT:
			b.y = maxi(0, b.y - 12)
			if b.t > b.dur:
				b.state = S.LAUNCHED
				b.locked = 1
		S.CRUMPLE:
			if b.t > b.dur:
				_lie(sim, b)
		S.DOWN:
			_down(sim, b)
		S.GETUP:
			if b.t > b.dur:
				choose(sim, b, o)
		S.ROLL:
			_go_toward(b, b.dir_x, b.dir_z, 45 if b.t <= 18 else 0)
			if b.t > b.dur:
				choose(sim, b, o)
		S.HOLD:
			FightHit.hold(sim, b, o)
		S.HELD:
			pass
		S.PREJUMP:
			if b.t > b.dur:
				_take_off(sim, b)
		S.AIR:
			if _press(sim, b, FightMove.From.AIR):
				b.state = S.ATTACK
			_fly(sim, b, sim.rules.land_steps)
		S.LAND:
			if b.t > b.dur:
				choose(sim, b, o)
		S.DASH, S.BACKDASH, S.SIDE, S.SIDEWALK:
			_step_around(sim, b, o)
		_:
			choose(sim, b, o)
	if b.buf_age > 0:
		b.buf_age -= 1
		if b.buf_age == 0:
			b.buf_btn = 0


## The fighter may choose: attack first, then movement. Whatever combo ran against it is over.
static func choose(sim: FightSim, b: FightBody, o: FightBody) -> void:
	if b.taken > 0:
		sim.say("combo", o.who, b.x, 1700, b.z, 1, {"hits": b.taken, "damage": b.taken_damage})
		b.taken = 0
		b.taken_damage = 0
		o.combo = 0
		o.combo_damage = 0
	b.juggle = 0
	b.extender = 0
	b.bounce = 0
	b.locked = 0
	b.low = 0
	b.y = 0
	if b.state > S.RUN:
		b.state = S.STAND
		b.t = 0
	b.move_id = -1
	face(sim, b)
	if not _press(sim, b, _stance(sim, b)):
		_walk(sim, b)


static func _stance(sim: FightSim, b: FightBody) -> int:
	if b.state == S.CROUCH:
		if b.dir <= 3:
			return FightMove.From.CROUCH
		if sim.rules.depth and b.t >= FULL_CROUCH:
			return FightMove.From.RISE | FightMove.From.STAND
	elif b.state == S.RISE:
		return FightMove.From.RISE | FightMove.From.STAND
	elif b.state == S.RUN:
		return FightMove.From.RUN | FightMove.From.STAND
	return FightMove.From.STAND


## The best move for a press, or -1. With `cancelling` only what that move may be cancelled into.
static func find(b: FightBody, stance: int, buttons: int, dir: int, motion: int, sim: FightSim, cancelling: FightMove = null) -> int:
	for m in b.data.order:
		if m.from & stance == 0:
			continue
		if (m.buttons & buttons) != m.buttons or not FightData.fits(dir, m.dir) or (m.motion != 0 and m.motion & motion == 0):
			var short_cut: bool = buttons & FightInput.AUX1 and (m.kind == FightMove.Kind.LANTERN or m.kind == FightMove.Kind.SNUFF) or buttons & FightInput.AUX2 and m.kind == FightMove.Kind.SUPER
			if not short_cut:
				continue
		if m.meter_cost > b.meter:
			continue
		if m.kind == FightMove.Kind.LANTERN and b.glow_used != 0 or m.kind == FightMove.Kind.SNUFF and b.glow == 0:
			continue
		if m.shot_speed > 0 and sim.shots.any(func(shot: FightShot) -> bool: return shot.who == b.who):
			continue
		if cancelling != null and not (cancelling.cancel_kinds >> m.kind) & 1 and not cancelling.cancel_ids.has(m.index):
			continue
		return m.index
	return -1


## Starts the move that waits in the buffer, if this stance has one.
static func _press(sim: FightSim, b: FightBody, stance: int) -> bool:
	if b.buf_btn == 0 or b.hp <= 0:
		return false
	var found: int = find(b, stance, b.buf_btn, b.buf_dir, b.buf_motion, sim)
	if found < 0 and stance == FightMove.From.CROUCH:
		found = find(b, FightMove.From.STAND, b.buf_btn, b.buf_dir, b.buf_motion, sim)
	if found < 0:
		return false
	start(sim, b, found, stance != FightMove.From.AIR)
	return true


static func start(sim: FightSim, b: FightBody, move_id: int, turn: bool) -> void:
	var m: FightMove = b.data.moves[move_id]
	if turn:
		face(sim, b)
	b.state = S.ATTACK
	b.move_id = move_id
	b.t = 1
	b.contact = 0
	b.queued = -1
	b.armor_left = m.armor_hits
	b.buf_btn = 0
	b.buf_age = 0
	b.meter -= m.meter_cost
	if m.kind == K.SUPER:
		sim.flash = 36
		sim.say("super", b.who, b.x, 1400, b.z, 4, {"move": m.id})
	elif m.kind == K.LANTERN:
		b.glow_used = 1
		b.marks = 0
	elif m.kind == K.SNUFF:
		b.glow = 0
		sim.say_at("glow_end", b)
	_move_along(b, m)


static func face(sim: FightSim, b: FightBody) -> void:
	if sim.gap == 0:
		return
	var sign: int = 1 if b.who == 0 else -1
	if sim.rules.depth:
		b.face_x = sim.rel_x * sign * 1000 / sim.gap
		b.face_z = sim.rel_z * sign * 1000 / sim.gap
	elif sim.rel_x != 0:
		b.face_x = 1000 if sim.rel_x * sign > 0 else -1000


static func _attack(sim: FightSim, b: FightBody, o: FightBody) -> void:
	var m: FightMove = b.data.moves[b.move_id]
	if m.from == FightMove.From.AIR:
		_fly(sim, b, sim.rules.land_steps + 2)
		return
	if b.t > m.total:
		var crouched: bool = m.low_body
		choose(sim, b, o)
		if crouched and b.state == S.STAND:
			b.state = S.CROUCH if b.dir <= 3 else S.STAND
		return
	if _link(sim, b, m):
		return
	if sim.rules.depth and b.t < m.startup and (m.track_left > 0 or m.track_right > 0):
		_track(sim, b, m)
	_move_along(b, m)
	if b.t == m.startup:
		if m.shot_speed > 0:
			_send(sim, b, m)
		if m.kind == K.LANTERN:
			b.glow = sim.rules.glow_steps
			sim.say("glow", b.who, b.x, 1200, b.z, 3)


## Strings and cancels.
static func _link(sim: FightSim, b: FightBody, m: FightMove) -> bool:
	if b.buf_btn != 0:
		for way in m.next:
			if (b.buf_btn & way[0]) == way[0] and b.t >= way[3] and b.t <= way[4] and FightData.fits(b.buf_dir, way[1]) and (way[6] == 0 or b.contact == 1):
				b.queued = way[2]
				b.buf_btn = 0
				b.last_step = -100
				break
	if b.queued >= 0:
		for way in m.next:
			if way[2] == b.queued and b.t >= way[5]:
				start(sim, b, b.queued, false)
				return true
		return false
	if b.buf_btn == 0 or b.contact == 0 or b.contact == 3 or b.t > b.contact_t + sim.rules.cancel_steps:
		return false
	if m.cancel_kinds == 0 and m.cancel_ids.is_empty():
		return false
	var found: int = find(b, FightMove.From.STAND | FightMove.From.CROUCH, b.buf_btn, b.buf_dir, b.buf_motion, sim, m)
	if found < 0:
		return false
	start(sim, b, found, true)
	return true


## Turns after someone who steps aside, as fast as this move can on that side.
static func _track(sim: FightSim, b: FightBody, m: FightMove) -> void:
	if sim.gap == 0:
		return
	var sign: int = 1 if b.who == 0 else -1
	var side: int = (b.face_x * sim.rel_z - b.face_z * sim.rel_x) * sign / sim.gap   # 1/1000 of the distance; minus is left
	var rate: int = m.track_right if side > 0 else m.track_left
	if absi(side) <= rate:
		if sim.rel_x * sign * b.face_x + sim.rel_z * sign * b.face_z > 0 and rate > 0:
			face(sim, b)
		return
	rate = rate if side > 0 else -rate
	var nx: int = b.face_x * 1000 - b.face_z * rate
	var nz: int = b.face_z * 1000 + b.face_x * rate
	var long: int = FightMath.length(nx, nz)
	b.face_x = nx * 1000 / long
	b.face_z = nz * 1000 / long


static func _move_along(b: FightBody, m: FightMove) -> void:
	for i in range(0, m.go.size(), 3):
		if b.t >= m.go[i] and b.t <= m.go[i + 1]:
			_go_toward(b, b.face_x, b.face_z, m.go[i + 2])
	if m.rise_to >= 0:
		b.y = 0
		if b.t > m.rise_from and b.t < m.rise_to:
			var long: int = m.rise_to - m.rise_from
			var at: int = b.t - m.rise_from
			b.y = 4 * m.rise_height * at * (long - at) / (long * long)


static func _send(sim: FightSim, b: FightBody, m: FightMove) -> void:
	var shot := FightShot.new()
	shot.who = b.who
	shot.move_id = m.index
	shot.speed = m.shot_speed if b.face_x > 0 else -m.shot_speed
	shot.x = b.x + b.face_x * m.near / 1000
	shot.y = m.shot_y
	shot.z = b.z
	shot.life = m.shot_life
	sim.shots.append(shot)
	sim.say("shot", b.who, shot.x, shot.y, shot.z, m.weight)


static func _go_toward(b: FightBody, dx: int, dz: int, speed: int) -> void:
	b.x += dx * speed / 1000
	b.z += dz * speed / 1000


static func _slide(b: FightBody) -> void:
	if b.push_left > 0:
		var part: int = (b.push_left + 5) / 6
		_go_toward(b, b.dir_x, b.dir_z, part)
		b.push_left -= part


static func _enter(b: FightBody, state: int, dur: int = 0) -> void:
	if b.state != state:
		b.state = state
		b.t = 0
	b.dur = dur


## Movement from the stick when nothing else happens.
static func _walk(sim: FightSim, b: FightBody) -> void:
	var r: FightRules = sim.rules
	var fresh: bool = b.runs[b.head] >> 4 == sim.step_no
	if sim.step_no - (b.runs[b.head] >> 4) <= r.buffer and (b.dir == 6 or b.dir == 4):   # a double tap may come early too
		var tap: int = FightInput.double_tap(b.runs, b.head, sim.step_no)
		if tap != 0:
			_enter(b, S.DASH if tap == FightInput.M_66 else S.BACKDASH, r.dash_steps if tap == FightInput.M_66 else r.backdash_steps)
			return
	if r.depth and fresh and b.dir < 7:
		var before: int = b.runs[(b.head + 15) & 15] & 15
		if FightInput.run_length(b.runs, b.head, sim.step_no, 1) <= r.tap_steps:
			if before >= 7:
				_side(sim, b, -1)
				return
			if before == 2 and b.dir == 5:
				_side(sim, b, 1)
				return
	if b.dir >= 7:
		if not r.depth or _up_for(sim, b) > r.tap_steps:
			_enter(b, S.PREJUMP, r.prejump_steps)
			return
		_enter(b, S.STAND)
	elif b.dir <= 3:
		_enter(b, S.CROUCH)
	elif r.depth and (b.state == S.CROUCH and b.t >= FULL_CROUCH or b.state == S.RISE and b.t < RISE_STEPS):
		_enter(b, S.RISE)
	elif b.dir == 6:
		if b.state != S.RUN:
			_enter(b, S.WALK_F)
		_go_toward(b, b.face_x, b.face_z, b.data.run if b.state == S.RUN else b.data.walk_f)
	elif b.dir == 4:
		_enter(b, S.WALK_B)
		_go_toward(b, b.face_x, b.face_z, -b.data.walk_b)
	else:
		_enter(b, S.STAND)


## Steps the stick has pointed up, in any of the three up directions.
static func _up_for(sim: FightSim, b: FightBody) -> int:
	var since: int = sim.step_no
	for i in FightInput.RUNS:
		var run: int = b.runs[(b.head - i) & 15]
		if run & 15 < 7:
			break
		since = run >> 4
	return sim.step_no - since


static func _side(sim: FightSim, b: FightBody, way: int) -> void:
	b.state = S.SIDE
	b.t = 0
	b.dur = sim.rules.side_steps
	b.side_dir = way
	sim.say_at("step", b)


static func _step_around(sim: FightSim, b: FightBody, o: FightBody) -> void:
	var r: FightRules = sim.rules
	match b.state:
		S.DASH:
			if b.t > b.dur:
				if r.depth and b.dir == 6:
					b.state = S.RUN
				choose(sim, b, o)
				return
			if b.t >= (3 if r.depth else 7) and _press(sim, b, FightMove.From.STAND):
				return
			if r.depth and b.t >= 8 and (b.dir == 4 or b.dir <= 3):
				choose(sim, b, o)
				return
			_go_toward(b, b.face_x, b.face_z, b.data.dash if b.t <= b.dur * 2 / 3 else b.data.dash / 3)
		S.BACKDASH:
			if b.t > b.dur or r.depth and b.t >= 11 and b.dir <= 3:
				choose(sim, b, o)
				return
			_go_toward(b, b.face_x, b.face_z, -b.data.backdash if b.t <= b.dur / 2 else 0)
		S.SIDE:
			face(sim, b)
			if b.t > b.dur or b.t >= r.side_guard_from and (b.dir == 4 or b.dir <= 2):
				choose(sim, b, o)
				return
			if b.t >= r.side_attack_from and _press(sim, b, FightMove.From.SIDE | FightMove.From.STAND):
				return
			if b.t >= 4 and (b.dir == 8 and b.side_dir < 0 or b.dir == 2 and b.side_dir > 0):
				b.state = S.SIDEWALK
				b.t = 0
			if b.t <= r.side_moving:
				_go_toward(b, -sim.right_z * b.side_dir, sim.right_x * b.side_dir, r.side_speed)
		S.SIDEWALK:
			face(sim, b)
			if b.dir != (8 if b.side_dir < 0 else 2):
				choose(sim, b, o)
				return
			if not _press(sim, b, FightMove.From.SIDE | FightMove.From.STAND):
				_go_toward(b, -sim.right_z * b.side_dir, sim.right_x * b.side_dir, r.walk_side_speed)


static func _take_off(sim: FightSim, b: FightBody) -> void:
	face(sim, b)
	b.state = S.AIR
	b.t = 0
	# still held: the whole jump; let go before leaving the floor: a hop
	b.vy = sim.rules.jump_vy if b.dir >= 7 else sim.rules.hop_vy
	b.dir_x = b.face_x
	b.dir_z = b.face_z
	var across: int = 0
	for i in 4:   # the direction may have been let go during the crouch before the jump
		var run: int = b.runs[(b.head - i) & 15]
		if run & 15 >= 7:
			across = (run & 15) - 8
			break
	b.air_v = b.data.jump_f if across > 0 else (-b.data.jump_b if across < 0 else 0)


static func _fly(sim: FightSim, b: FightBody, land_steps: int) -> void:
	b.y += b.vy
	b.vy -= sim.rules.gravity
	_go_toward(b, b.dir_x, b.dir_z, b.air_v)
	if b.y <= 0 and b.vy < 0:
		b.y = 0
		b.state = S.LAND
		b.move_id = -1
		b.t = 0
		b.dur = land_steps
		sim.say_at("land", b)


## A body that was hit off its feet.
static func _fall(sim: FightSim, b: FightBody) -> void:
	b.y += b.vy
	b.vy -= sim.rules.juggle_gravity + b.taken / sim.rules.juggle_grow
	_go_toward(b, b.dir_x, b.dir_z, b.air_v)
	if b.y > 0 or b.vy >= 0:
		return
	if b.bounce > 0 and b.hp > 0:
		b.y = 0
		b.bounce = 0
		b.vy = sim.rules.bounce_vy
		b.air_v = b.air_v / 2
		sim.say_at("bound", b, 3)
		return
	_lie(sim, b)
	if b.hp > 0 and sim.step_no - b.last_step <= 10 and sim.phase_id == FightSim.FIGHT:
		b.state = S.GETUP
		b.dur = sim.rules.quick_steps
		sim.say_at("quick", b)


static func _lie(sim: FightSim, b: FightBody) -> void:
	b.dur = FightBody.SETTLE if b.state == S.LAUNCHED else 0   # who sank down lies already
	b.state = S.DOWN
	b.t = 0
	b.y = 0
	b.vy = 0
	b.air_v = 0
	b.locked = 0
	sim.say_at("land", b, 2)


## On the floor: stay, stand up, roll to a side, roll back, or kick on the way up.
static func _down(sim: FightSim, b: FightBody) -> void:
	var r: FightRules = sim.rules
	if b.hp <= 0 or b.t < r.down_min:
		return
	if r.depth:
		if _press(sim, b, FightMove.From.DOWN):
			return
		var side: int = -1 if b.dir >= 7 else (1 if b.dir <= 3 else 0)
		if side != 0 or b.dir == 4:
			face(sim, b)
			b.dir_x = -sim.right_z * side if side != 0 else -b.face_x
			b.dir_z = sim.right_x * side if side != 0 else -b.face_z
			b.state = S.ROLL
			b.t = 0
			b.dur = r.roll_steps
			return
	if b.t >= r.down_max or b.dir == 6 or b.buf_btn != 0 or not r.depth and b.dir >= 7:
		b.state = S.GETUP
		b.t = 0
		b.dur = r.getup_steps
