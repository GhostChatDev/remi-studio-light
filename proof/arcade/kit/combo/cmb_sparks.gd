class_name CmbSparks
extends Node2D
## The sparks of the companion, all in one node: they fly, seek a little, stick to a foe as marks, or whirl in the storm of the spin.
##   var sparks := CmbSparks.new(); world.add_child(sparks); sparks.learn(hero.list)
##   sparks.throw("ember", from, 1)                      hits take little and never stop the world; five marks at most on one foe
## Kinds are data ("sparks" in the list of the hero): damage, speed, burst, and if you like jumps, grows, burst_far. A new kind is a new line.

signal stuck(foe: CmbFoe, kind: String, marks: int)
signal burst(foe: CmbFoe, kind: String, damage: int)

const CAP: int = 40
const HEARS: float = 4.5               # body heights in which a spark finds a foe
const OUT: int = 26                    # steps a spark of the storm flies on when the spin is over

static var current: CmbSparks = null

var kinds: Dictionary = {}
var numbers: Dictionary = {}
var spin: Dictionary = {}
var tall: float = 240.0
var list: Array[Dictionary] = []       # {kind, at, v, age, lives, storm, turn, far, jumps, done}
var pops: Array[Dictionary] = []       # {at, left, far, colour}: only for the picture
var thrown: int = 0
var _storm_clock: int = 0


func _init() -> void:
	z_index = 22
	process_physics_priority = 4       # after the hero, before the foes


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null


func learn(from: CmbList, height: float = 240.0) -> void:
	numbers = from.data.sparks
	kinds = numbers.kinds
	spin = from.data.spin
	tall = height


## One spark. While she spins it becomes several, and they whirl.
func throw(kind: String, from: Vector2, dir: int, storm: bool = false) -> void:
	var n := int(spin.storm) if storm else 1
	var k: Dictionary = kinds[kind]
	thrown += 1
	for i in n:
		if list.size() >= CAP or storm and storm_size() >= int(spin.storm_most):
			return
		var s := {"kind": kind, "at": from, "v": Vector2(dir * float(k.speed) * tall / 60.0, 0.0), "age": 0, "lives": int(k.lives), "storm": storm, "turn": TAU * i / n + list.size() * 0.7, "far": 0.4, "jumps": int(k.get("jumps", 0)), "done": {}, "was": from}
		if not storm:
			var goal := _nearest(from, dir, s.done)
			if goal != null:
				s.v = from.direction_to(goal.middle()) * s.v.length()
		list.append(s)


## So many whirl round her now.
func storm_size() -> int:
	return list.filter(func(s: Dictionary) -> bool: return s.storm).size()


## The nearest foe on that side (0: on both) that a spark may still go to.
func _nearest(from: Vector2, dir: int, done: Dictionary, far: float = HEARS) -> CmbFoe:
	var best: CmbFoe = null
	var least := far * tall
	for f in CmbFoe.all:
		var way := f.middle() - from
		if f.st == "dead" or done.has(f.get_instance_id()) or (dir != 0 and way.x * dir < 0.0) or way.length() >= least:
			continue
		least = way.length()
		best = f
	return best


func _physics_process(_delta: float) -> void:
	if ActStep.running():
		_storm_clock += 1
		var hero := ActWorld.hero as CmbHero
		var spins := hero != null and hero.st == "spin"
		for s in list:
			s.age += 1
			s.was = s.at
			if s.storm:
				_whirl(s, hero, spins)
			else:
				if spins and s.at.distance_to(hero.middle()) < float(spin.pulls_from) * tall:
					s.storm = true                 # blown into it
					s.turn = (s.at - hero.middle()).angle()
				_fly(s)
		list = list.filter(func(s: Dictionary) -> bool: return s.age < s.lives)
		for p in pops:
			p.left -= 1
		pops = pops.filter(func(p: Dictionary) -> bool: return p.left > 0)
	queue_redraw()


func _fly(s: Dictionary) -> void:
	var k: Dictionary = kinds[s.kind]
	var goal := _nearest(s.at, 0, s.done)
	if goal != null and s.v.dot(goal.middle() - s.at) > 0.0:
		s.v = s.v.lerp(s.at.direction_to(goal.middle()) * s.v.length(), float(k.seeks) + s.age * 0.004).limit_length(s.v.length())
	s.at += s.v
	if ActWorld.solid(Rect2i(Vector2i(s.at), Vector2i.ONE)):
		s.age = s.lives
		return
	for f in _hit(s, int(k.damage)):
		_stick(f, s.kind)
		var on := _nearest(s.at, 0, s.done, k.get("jumps_far", 2.0)) if s.jumps > 0 else null
		if on == null:
			s.age = s.lives
			return
		s.jumps -= 1
		s.age = 0
		s.v = s.at.direction_to(on.middle()) * s.v.length()


## Round and round her, wider and wider. When the spin is over they fly out.
func _whirl(s: Dictionary, hero: CmbHero, spins: bool) -> void:
	if not spins:
		if s.v != Vector2.ZERO and s.age < s.lives - OUT:
			s.v = Vector2.from_angle(s.turn) * tall * 0.09
			s.age = s.lives - OUT
		s.at += s.v
		s.v *= 0.93
		if ActWorld.solid(Rect2i(Vector2i(s.at), Vector2i.ONE)):
			s.age = s.lives
			return
	else:
		s.age = mini(s.age, s.lives - OUT - 2)
		s.turn += 0.21 - 0.03 * float(s.far)
		s.far = move_toward(s.far, float(spin.storm_far), 0.03)
		s.at = hero.middle() + Vector2(cos(s.turn), sin(s.turn) * 0.25) * s.far * tall
	for f in CmbFoe.all:
		if f.st != "dead" and _storm_clock - int(f.get_meta("storm", -99)) >= int(spin.storm_every) and f.box().grow(int(tall * 0.05)).has_point(Vector2i(s.at)):
			var one := {}
			for other in CmbFoe.all:
				if other != f:
					one[other.hurt.get_instance_id()] = true
			f.set_meta("storm", _storm_clock)
			if not ActBox.strike(ActBox.HERO, Rect2i(Vector2i(s.at) - Vector2i.ONE * 14, Vector2i.ONE * 28), _touch(int(spin.storm_damage), "storm"), one).is_empty():
				_stick(f, s.kind)


func _hit(s: Dictionary, damage: int) -> Array[CmbFoe]:
	var size := int(tall * 0.09)
	var out: Array[CmbFoe] = []
	var way := Rect2(s.was, Vector2.ZERO).expand(s.at).grow(size * 0.5)
	var done := {}
	for f in CmbFoe.all:
		if s.done.has(f.get_instance_id()):
			done[f.hurt.get_instance_id()] = true
	for r in ActBox.strike(ActBox.HERO, Rect2i(way), _touch(damage, s.kind).merged({"dir": 1 if s.v.x >= 0.0 else -1}, true), done):
		var foe := (r.box as ActBox).body as CmbFoe
		if foe != null and out.is_empty():
			s.done[foe.get_instance_id()] = true
			out.append(foe)
	return out


## What touches without a blow: no freeze, no stagger, a quarter of a hit in a juggle.
func _touch(damage: int, id: String) -> Dictionary:
	return {"name": id, "damage": damage, "weight": ActWeight.LIGHT, "cost": 0.25, "pop": tall * 0.04, "stun": 8, "knock": 0.0, "soft": true, "quiet": true, "from": ActWorld.hero, "dir": 1, "kind": "shot"}


func _stick(f: CmbFoe, kind: String) -> void:
	if f.st == "dead":
		return
	f.mark(kind, int(numbers.marks_last), int(numbers.most_marks))
	stuck.emit(f, kind, f.marks.size())


## What a mark is worth now: a kind that grows is worth more the longer it stuck.
func burst_of(m: Dictionary) -> int:
	var k: Dictionary = kinds[m.kind]
	return roundi(float(k.burst) * (1.0 + float(k.get("grows", 0.0)) * minf(float(m.age) / float(k.get("grows_in", 240)), 1.0)))


## Pops the oldest mark of a foe. One with burst_far reaches others too.
func pop(f: CmbFoe) -> void:
	if f.marks.is_empty() or f.st == "dead":
		return
	var m: Dictionary = f.marks.pop_front()
	var k: Dictionary = kinds[m.kind]
	var damage := burst_of(m)
	var far: float = float(k.get("burst_far", 0.0)) * tall
	var at := f.middle()
	var r := Rect2i(at - Vector2.ONE * maxf(far, 4.0), Vector2.ONE * maxf(far, 4.0) * 2.0)
	var hit := {"name": "burst", "damage": damage, "weight": ActWeight.LIGHT, "stun": 16, "pop": tall * 0.16, "cost": 0.5, "knock": 0.0, "quiet": true, "from": ActWorld.hero, "dir": 1, "kind": "blow", "cracks": 0.5}
	var done := {}
	if far <= 0.0:
		for other in CmbFoe.all:
			if other != f:
				done[other.hurt.get_instance_id()] = true
	ActBox.strike(ActBox.HERO, r, hit, done)
	pops.append({"at": at, "left": 14, "far": maxf(far, tall * 0.34), "colour": Color(k.colour)})
	ActJuice.shake(0.08)
	ActJuice.number(at - Vector2(0, f.size.y * 0.6), str(damage), Color(k.colour).lightened(0.3))
	burst.emit(f, m.kind, damage)


func _draw() -> void:
	for s in list:
		_glow(s.at, tall * (0.045 if s.storm else 0.06), Color(kinds[s.kind].colour), s.at - s.was)
	for f in CmbFoe.all:
		for i in f.marks.size():
			var m: Dictionary = f.marks[i]
			var k: Dictionary = kinds[m.kind]
			var a := TAU * i / 5.0 + f.steps * 0.03
			var big := 1.0 + float(k.get("grows", 0.0)) * 0.35 * minf(float(m.age) / float(k.get("grows_in", 240)), 1.0)
			var fading := 1.0 if m.left > 60 or m.left / 6 % 2 == 0 else 0.4
			_glow(f.drawn_at() - Vector2(0, f.size.y * 0.52) + Vector2(cos(a) * f.size.x * 0.42, sin(a) * f.size.y * 0.3), tall * 0.036 * big, Color(Color(k.colour), fading), Vector2.ZERO)
	for p in pops:
		var t: float = 1.0 - p.left / 14.0
		draw_arc(p.at, p.far * (0.35 + 0.65 * sqrt(t)), 0.0, TAU, 28, Color(p.colour, 0.9 * (1.0 - t)), tall * 0.05 * (1.0 - t) + 1.0, true)
		for i in 6:
			var way := Vector2.from_angle(TAU * i / 6.0 + p.far)
			draw_line(p.at + way * p.far * (0.3 + 0.6 * t), p.at + way * p.far * (0.5 + 0.7 * t), Color(p.colour, 1.0 - t).lightened(0.4), tall * 0.016)


func _glow(at: Vector2, r: float, colour: Color, tail: Vector2) -> void:
	if tail != Vector2.ZERO:
		var side := tail.orthogonal().normalized() * r * 0.7
		draw_colored_polygon([at + side, at - side, at - tail * 2.6], Color(colour, 0.35))
	draw_circle(at, r * 1.9, Color(colour, 0.22))
	draw_circle(at, r, colour)
	draw_circle(at, r * 0.5, Color(1, 1, 1, colour.a))
