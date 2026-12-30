class_name GameRules
extends RefCounted
## The game without a picture: 60 steps a second, metres, x to the right and y toward the camera. The view reads it and `told`; it changes nothing here.
## The ranger walks, sneaks, aims, shoots, throws flash flasks. The outlaws see in a cone, hear in a ring, look for him, call each other, shoot from their place.

const STEP: float = 1.0 / 60.0
const HERO := GameData.HERO
const KINDS := GameData.KINDS
const NOTICE := GameData.NOTICE
const SNEAKS := GameData.SNEAKS
const SEARCH := GameData.SEARCH
const LOSES := GameData.LOSES
const CALLS := GameData.CALLS
const AT_ONCE := GameData.AT_ONCE
const BLAST := GameData.BLAST
const SURPRISE := GameData.SURPRISE
const PAR := GameData.PAR
const MAP := GameData.MAP
const START := GameData.START
const HOME := GameData.HOME
const CORE := GameData.CORE
const MEDS := GameData.MEDS
const CREW := GameData.CREW
const LATE := GameData.LATE

var dice := RandomNumberGenerator.new()
var time := 0.0
var at := START
var way := Vector2.ZERO                  # asked: at most 1 long
var aim := Vector2(0, -1)                # where he points
var fire := false
var sneak := false
var hp: float = HERO.hp
var shots: int = HERO.shots
var flasks: int = HERO.flasks
var reload := 0.0
var safe := 0.0
var core := false
var over := ""
var raised := false                      # somebody was sure of him before the core was taken
var went := Vector2.ZERO                 # how fast he really goes
var foes: Array[Dictionary] = []
var bolts: Array[Dictionary] = []        # at, way, left, mine, hurts, low
var flying: Array[Dictionary] = []       # flask: from, to, u
var barrels: Array[Vector2i] = []
var meds: Array = MEDS.duplicate()
var told: Array[Dictionary] = []         # what happened in this step, for picture and sound: {"what", "at", ...}
var grid := AStarGrid2D.new()
var _rest := 0.0
var _loud := 0.0


func _init(seed_ := 1) -> void:
	dice.seed = seed_
	grid.region = Rect2i(0, 0, MAP[0].length(), MAP.size())
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for y in MAP.size():
		for x in MAP[y].length():
			if MAP[y][x] != ".":
				grid.set_point_solid(Vector2i(x, y))
			if MAP[y][x] == "B":
				barrels.append(Vector2i(x, y))
	for c: Array in CREW:
		_foe(c[0], c[1][0], c[1])


func _foe(kind: String, where: Vector2, round_: Array) -> Dictionary:
	var f := {"kind": kind, "at": where, "face": (round_[1] - round_[0]).normalized() if round_.size() > 1 else Vector2(0, 1), "hp": KINDS[kind].hp, "mind": "calm", "sure": 0.0, "round": round_, "leg": 1 % round_.size(), "wait": 0.0, "goal": where, "path": [], "think": 0.0, "lost": 0.0,
		"act": "", "t": 0.0, "left": 0, "rest": 0.5, "stun": 0.0, "went": Vector2.ZERO, "sees": false, "id": foes.size() + dice.randi() % 1000 * 100, "side": 1.0 if dice.randf() < 0.5 else -1.0}
	foes.append(f)
	return f


# --- the ground

func what(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[0].length():
		return "#"
	var s := MAP[c.y][c.x]
	return "." if s == "B" and not c in barrels else s


func high(c: Vector2i) -> bool:
	return what(c) in ["#", "H", "T", "P", "S"]


func low(c: Vector2i) -> bool:
	return what(c) in ["o", "s", "B"]


## Walks a line in small steps. ends: the first cell that stops it. over_low: low things do not count.
func line(a: Vector2, b: Vector2, over_low := true) -> Dictionary:
	var far := a.distance_to(b)
	var n := ceili(far / 0.12)
	for i in range(1, n + 1):
		var p := a.lerp(b, float(i) / n)
		var c := Vector2i(p.floor())
		if high(c) or (not over_low and low(c)):
			return {"free": false, "at": p, "cell": c}
	return {"free": true, "at": b, "cell": Vector2i(b.floor())}


## Does something low lie between them, near the one who hides?
func behind(who: Vector2, eye: Vector2) -> bool:
	var to := (eye - who).normalized()
	for d: float in [0.45, 0.75, 1.05]:
		if low(Vector2i((who + to * d).floor())):
			return true
	return false


func push_out(p: Vector2, wide: float) -> Vector2:
	var c := Vector2i(p.floor())
	for x in range(c.x - 1, c.x + 2):
		for y in range(c.y - 1, c.y + 2):
			if what(Vector2i(x, y)) != ".":
				var near := p.clamp(Vector2(x, y), Vector2(x + 1, y + 1))
				var d := p - near
				if d.length() < wide:
					p = near + (d.normalized() if d.length() > 0.001 else (p - Vector2(x + 0.5, y + 0.5)).normalized()) * wide
	return p


func tell(what_: String, where: Vector2, more := {}) -> void:
	more.what = what_
	more.at = where
	told.append(more)


# --- one step

func step() -> void:
	told.clear()
	if over != "":
		return
	time += STEP
	_hero()
	for f in foes:
		_mind(f)
	_bolts()
	_flasks()
	foes = foes.filter(func(f: Dictionary) -> bool: return f.hp > 0.0)
	if hp <= 0.0:
		over = "lost"
		tell("down", at)


func _hero() -> void:
	safe = maxf(safe - STEP, 0.0)
	_rest -= STEP
	var speed: float = HERO.sneak if sneak else HERO.speed
	var was := at
	at = push_out(at + way.limit_length(1.0) * speed * STEP, HERO.wide)
	went = (at - was) / STEP
	if reload > 0.0:
		reload -= STEP
		if reload <= 0.0:
			shots = HERO.shots
			tell("loaded", at)
	elif shots <= 0:
		load_()
	_loud -= STEP
	if went.length() > 3.0 and not sneak and _loud <= 0.0:
		_loud = 0.32
		noise(at, HERO.hears_run)
		tell("step", at)
	if fire and _rest <= 0.0:
		var victim := _unaware()
		if not victim.is_empty():
			_rest = 0.5
			victim.hp -= 100.0
			_hurt(victim, 100.0, victim.at - at, true)
			tell("strike", victim.at)
		elif reload <= 0.0 and shots > 0:
			_rest = HERO.every
			shots -= 1
			var spread: float = HERO.spread_run if went.length() > 2.5 else HERO.spread
			var dir := aim.rotated(deg_to_rad(dice.randf_range(-spread, spread)))
			bolts.append({"at": at + dir * 0.75, "way": dir * HERO.shot, "left": HERO.far, "mine": true, "hurts": HERO.hurts, "from": at, "ducked": sneak})
			tell("shot", at + dir * 0.9, {"way": dir})
			noise(at, HERO.hears_shot)
	for m: Vector2 in meds:
		if m.distance_to(at) < 0.9 and hp < HERO.hp:
			hp = minf(hp + HERO.bread, HERO.hp)
			meds.erase(m)
			tell("med", m)
			break
	if not core and at.distance_to(CORE) < 1.1:
		core = true
		tell("core", CORE)
		for l: Array in LATE:
			var f := _foe(l[0], l[1], [l[1]])
			_sure(f, false)
		for f in foes:
			_look_at(f, at)
	if core and at.distance_to(HOME) < 1.3:
		over = "won"
		tell("won", at)


func load_() -> void:
	if reload <= 0.0 and shots < HERO.shots:
		reload = HERO.reload
		tell("reload", at)


## Somebody right before him who knows nothing: then the trigger is a silent blow.
func _unaware() -> Dictionary:
	for f in foes:
		if f.mind != "sure" and f.at.distance_to(at) < HERO.strike + KINDS[f.kind].wide and aim.dot((f.at - at).normalized()) > 0.5 and line(at, f.at).free:
			return f
	return {}


func throw_(to: Vector2) -> void:
	if flasks <= 0 or over != "":
		return
	flasks -= 1
	flying.append({"from": at, "to": at + (to - at).limit_length(HERO.throw), "u": 0.0})
	tell("throw", at)


func stars() -> Array:
	return [over == "won", over == "won" and not raised, over == "won" and time <= PAR]


# --- noise, sight, minds

func noise(where: Vector2, far: float) -> void:
	for f in foes:
		if f.mind != "sure" and f.stun <= 0.0 and f.at.distance_to(where) < far:
			_look_at(f, where)
	tell("noise", where, {"far": far})


func _look_at(f: Dictionary, where: Vector2) -> void:
	if f.mind == "sure":
		return
	if f.mind == "calm":
		tell("huh", f.at, {"foe": f})
	f.mind = "looks"
	f.goal = where
	f.wait = 0.45                           # he turns his head first
	f.lost = 0.0
	f.path = []


func _sure(f: Dictionary, calls := true) -> void:
	if f.mind == "sure":
		return
	f.mind = "sure"
	f.sure = 1.0
	f.lost = 0.0
	f.goal = at
	f.rest = maxf(f.rest, 0.35)
	if not core:
		raised = true
	tell("sure", f.at, {"foe": f})
	if calls:
		for g in foes:
			if g.at.distance_to(f.at) < CALLS and g.stun <= 0.0:
				_look_at(g, at)


func can_see(f: Dictionary) -> bool:
	var k: Dictionary = KINDS[f.kind]
	var to: Vector2 = at - f.at
	var far := to.length()
	if far > k.sees * (1.25 if f.mind == "sure" else 1.0) or f.stun > 0.0:
		return false
	if far > 1.0 and absf(rad_to_deg(f.face.angle_to(to))) > k.cone / 2.0 * (1.6 if f.mind == "sure" else 1.0):
		return false
	if not line(f.at, at).free:
		return false
	return not (sneak and behind(at, f.at) and far > 1.3)


func _mind(f: Dictionary) -> void:
	var k: Dictionary = KINDS[f.kind]
	f.went = Vector2.ZERO
	f.rest -= STEP
	if f.stun > 0.0:
		f.stun -= STEP
		f.act = ""
		if f.stun <= 0.0 and f.mind != "sure":
			_look_at(f, f.at + f.face * 2.0)
		return
	f.sees = can_see(f)
	if f.sees and f.mind != "sure":
		var far: float = clampf(f.at.distance_to(at) / k.sees, 0.0, 1.0)
		f.sure += STEP / lerpf(NOTICE[0], NOTICE[1], far) * (SNEAKS if sneak else 1.0) * (1.5 if f.mind == "looks" else 1.0)
		if f.sure > 0.45 and f.mind == "calm":
			_look_at(f, at)
		if f.sure >= 1.0:
			_sure(f)
	elif f.mind != "sure":
		f.sure = maxf(f.sure - STEP * 0.35, 0.0)
	match f.mind:
		"calm":
			_round(f, k)
		"looks":
			if f.wait > 0.0:
				f.wait -= STEP
				_turn(f, f.goal - f.at, 5.0)
			elif f.at.distance_to(f.goal) > 1.0 and f.lost < 9.0:
				f.lost += STEP
				if not _walk(f, f.goal, k.walk * 1.35):
					f.lost = 9.0
			else:
				f.lost = maxf(f.lost, 9.0) + STEP
				_turn(f, f.face.rotated(sin(time * 1.9 + f.id) * 0.8), 2.2)
				if f.lost > 9.0 + SEARCH:
					f.mind = "calm"
					f.sure = 0.0
					f.path = []
					tell("calm", f.at, {"foe": f})
		"sure":
			_fight(f, k)


func _round(f: Dictionary, k: Dictionary) -> void:
	if f.wait > 0.0:
		f.wait -= STEP
		_turn(f, Vector2.from_angle(sin(time * 0.55 + f.id) * 1.5 + PI / 2.0), 1.3)
		return
	if f.round.size() == 1 and f.at.distance_to(f.round[0]) < 0.4:
		f.wait = 3.0
		return
	if f.at.distance_to(f.round[f.leg]) < 0.4:
		f.leg = (f.leg + 1) % f.round.size()
		f.wait = 1.6
		return
	_walk(f, f.round[f.leg], k.walk)


func _fight(f: Dictionary, k: Dictionary) -> void:
	var to: Vector2 = at - f.at
	var far := to.length()
	if f.sees:
		f.lost = 0.0
		f.goal = at
	else:
		f.lost += STEP
		if f.lost > LOSES and f.act == "":
			f.mind = "calm"
			_look_at(f, f.goal)
			f.sure = 0.5
			return
	if f.act == "wind":
		f.t -= STEP
		_turn(f, to, 2.6 if f.kind != "boiler" else 1.2)
		if f.t <= 0.0:
			if k.many == 0:                                              # a blow with the sticks
				if f.at.distance_to(at) < k.near + 0.55:
					_hit_hero(k.hurts, f.at)
				tell("shock", f.at + f.face * 0.8)
				f.act = ""
				f.rest = k.rest
			else:
				f.act = "shoots"
				f.left = k.many
				f.t = 0.0
		return
	if f.act == "shoots":
		f.t -= STEP
		while f.t <= 0.0 and f.left > 0:
			f.left -= 1
			f.t += k.gap
			var dir: Vector2 = f.face.rotated(deg_to_rad(dice.randf_range(-k.spread, k.spread)))
			bolts.append({"at": f.at + dir * (k.wide + 0.4), "way": dir * k.shot * dice.randf_range(0.92, 1.08), "left": 12.0, "mine": false, "hurts": k.hurts, "from": f.at, "ducked": false})
			if k.gap > 0.0 or f.left == 0:
				tell("foe_shot", f.at + f.face * (k.wide + 0.5), {"way": f.face, "big": f.kind == "boiler"})
		if f.left <= 0:
			f.act = ""
			f.rest = k.rest * dice.randf_range(0.8, 1.3)
		return
	var busy := foes.filter(func(g: Dictionary) -> bool: return g.act != "").size()
	if f.sees and far < k.near + (0.0 if k.many == 0 else 1.5) and f.rest <= 0.0 and busy < AT_ONCE:
		f.act = "wind"
		f.t = k.wind
		tell("wind", f.at, {"foe": f})
	elif not f.sees or far > k.near * 0.85:
		if not _walk(f, f.goal, k.run):
			_turn(f, to, 5.0)
	else:                                                              # near enough: he steps to the side while he waits
		var side: Vector2 = to.normalized().orthogonal() * f.side
		var next := push_out(f.at + side * k.walk * STEP * (0.0 if k.many == 0 else 1.0), k.wide)
		if next.distance_to(f.at) < k.walk * STEP * 0.5:
			f.side = -f.side
		f.went = (next - f.at) / STEP
		f.at = next
		_turn(f, to, 5.0)


func _turn(f: Dictionary, to: Vector2, speed: float) -> void:
	if to.length() > 0.01:
		f.face = Vector2.from_angle(rotate_toward(f.face.angle(), to.angle(), speed * STEP))


func _walk(f: Dictionary, goal: Vector2, speed: float) -> bool:
	f.think -= STEP
	if f.path.is_empty() or f.think <= 0.0:
		f.think = 0.4
		var a := Vector2i(f.at.floor())
		var b := Vector2i(goal.floor())
		if grid.is_point_solid(b):
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				if grid.is_in_boundsv(b + d) and not grid.is_point_solid(b + d):
					b += d
					break
		f.path = Array(grid.get_id_path(a, b)).map(func(c: Vector2i) -> Vector2: return Vector2(c) + Vector2(0.5, 0.5))
		if f.path.size() > 0:
			f.path.pop_front()
			f.path.append(goal if not grid.is_point_solid(Vector2i(goal.floor())) else Vector2(b) + Vector2(0.5, 0.5))
		if f.path.is_empty():
			return false
	while f.path.size() > 1 and f.at.distance_to(f.path[0]) < 0.35:
		f.path.pop_front()
	var to: Vector2 = f.path[0] - f.at
	if to.length() < 0.12:
		return false
	var next: Vector2 = f.at + to.normalized() * minf(speed * STEP, to.length())
	for g in foes:
		if g != f and g.at.distance_to(next) < KINDS[g.kind].wide + KINDS[f.kind].wide:
			next += (next - g.at).normalized() * 0.03
	next = push_out(next, KINDS[f.kind].wide * 0.9)
	f.went = (next - f.at) / STEP
	f.at = next
	_turn(f, to, 7.0)
	return true


# --- what flies

func _bolts() -> void:
	for b in bolts:
		for half in 2:
			if b.left <= 0.0:
				break
			b.at += b.way * STEP * 0.5
			b.left -= b.way.length() * STEP * 0.5
			var c := Vector2i(b.at.floor())
			if high(c):
				b.left = 0.0
				tell("wall", b.at, {"way": b.way})
				break
			if what(c) == "B" and b.at.distance_to(b.from) > 1.4:
				b.left = 0.0
				blow(c)
				break
			# a low thing stops a shot, but not for one who leans over it: right before the muzzle it does not count, except when he sneaks
			if low(c) and (b.at.distance_to(b.from) > 1.9 and b.left > 0.0 or b.ducked):
				if not _over(b, c):
					b.left = 0.0
					tell("wall", b.at, {"way": b.way})
					break
			if b.mine:
				for f in foes:
					if f.hp > 0.0 and b.at.distance_to(f.at) < KINDS[f.kind].wide + 0.12:
						b.left = 0.0
						var knew: bool = f.mind == "sure"
						f.hp -= b.hurts * (1.0 if knew else SURPRISE)
						_hurt(f, b.hurts, b.way, false)
						break
			elif b.at.distance_to(at) < HERO.wide + 0.08:
				if not (sneak and behind(at, b.from)):
					b.left = 0.0
					_hit_hero(b.hurts, b.from)
	bolts = bolts.filter(func(b: Dictionary) -> bool: return b.left > 0.0)


## Shots fly over low things as long as nobody ducks behind them: they hit who stands there.
func _over(b: Dictionary, c: Vector2i) -> bool:
	if b.mine:
		return not b.ducked
	return not (sneak and at.distance_to(Vector2(c) + Vector2(0.5, 0.5)) < 1.6)


func _hit_hero(much: float, from: Vector2) -> void:
	if safe > 0.0 or over != "":
		return
	hp -= much
	safe = HERO.safe
	tell("hurt", at, {"from": from})


func _hurt(f: Dictionary, much: float, dir: Vector2, silent: bool) -> void:
	tell("hit", f.at, {"way": dir.normalized(), "foe": f, "much": much})
	if f.kind != "boiler":
		f.at = push_out(f.at + dir.normalized() * 0.10, KINDS[f.kind].wide * 0.9)
	if f.hp <= 0.0:
		tell("dead", f.at, {"foe": f, "way": dir.normalized()})
	else:
		_sure(f, not silent)


func _flasks() -> void:
	for t in flying:
		t.u += STEP / 0.55
		if t.u >= 1.0:
			tell("flash", t.to)
			for f in foes:
				if f.at.distance_to(t.to) < HERO.bright and line(t.to, f.at).free:
					f.stun = HERO.stun * (0.6 if f.kind == "boiler" else 1.0)
					f.act = ""
	flying = flying.filter(func(t: Dictionary) -> bool: return t.u < 1.0)


func blow(c: Vector2i) -> void:
	if not c in barrels:
		return
	barrels.erase(c)
	grid.set_point_solid(c, false)
	var mid := Vector2(c) + Vector2(0.5, 0.5)
	tell("boom", mid)
	noise(mid, 14.0)
	for f in foes:
		var d: float = f.at.distance_to(mid)
		if d < BLAST.wide and f.hp > 0.0:
			f.hp -= BLAST.hurts * (1.0 - 0.4 * d / BLAST.wide)
			_hurt(f, BLAST.hurts, f.at - mid, false)
	if at.distance_to(mid) < BLAST.wide:
		_hit_hero(BLAST.hero, mid)
	for b: Vector2i in barrels.duplicate():
		if (Vector2(b) + Vector2(0.5, 0.5)).distance_to(mid) < BLAST.wide:
			blow(b)
