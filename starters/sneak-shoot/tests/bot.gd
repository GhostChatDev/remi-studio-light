class_name GameBot
extends RefCounted
## Plays with the same sticks as a person. eyes: seconds until he answers, shake: degrees he aims wrong, sneaks: how carefully he goes.
const LEVELS := {"weak": {"eyes": 0.55, "shake": 11.0, "sneaks": false, "hides": false, "flask": false}, "usual": {"eyes": 0.32, "shake": 5.0, "sneaks": false, "hides": true, "flask": true}, "good": {"eyes": 0.22, "shake": 2.0, "sneaks": true, "hides": true, "flask": true}}
var l: Dictionary
var dice := RandomNumberGenerator.new()
var path: Array = []
var think := 0.0
var seen := 0.0
var off := 0.0
var side := 1.0


func _init(level: String, seed_ := 1) -> void:
	l = LEVELS[level]
	dice.seed = seed_


func play(r: GameRules) -> void:
	think -= r.STEP
	var foe: Dictionary = {}
	var least := 10.5
	for f in r.foes:
		var d: float = f.at.distance_to(r.at)
		if d < least and r.line(r.at, f.at).free and (f.mind == "sure" or d < (8.0 if not l.sneaks else 8.0)):
			least = d
			foe = f
	r.fire = false
	r.sneak = false
	if foe.is_empty():
		seen = 0.0
		if r.shots < 4:
			r.load_()
		var goal := r.CORE if not r.core else r.HOME
		if r.hp < 60.0 and not r.meds.is_empty():
			for m: Vector2 in r.meds:
				if m.distance_to(r.at) < 12.0:
					goal = m
		_go(r, goal)
		if l.sneaks:
			for f in r.foes:
				if f.mind != "sure" and f.at.distance_to(r.at) < 11.0:
					r.sneak = true
		if r.way != Vector2.ZERO:
			r.aim = r.way
		return
	seen += r.STEP
	if think <= 0.0:
		think = 0.35
		off = deg_to_rad(dice.randf_range(-l.shake, l.shake))
		if dice.randf() < 0.3:
			side = -side
	var to: Vector2 = foe.at - r.at
	if seen > l.eyes:
		var lead: Vector2 = foe.went * least / r.HERO.shot
		r.aim = (to + lead).normalized().rotated(off)
		if foe.mind != "sure" and l.sneaks and foe.sure < 0.40:        # quietly to his back
			r.sneak = true
			_go(r, foe.at - foe.face * 0.8)
			r.fire = least < 1.45
			return
		r.fire = true
		if l.flask and r.flying.is_empty() and r.flasks > 0 and foe.stun <= 0.0 and foe.mind == "sure":
			var near := r.foes.filter(func(f: Dictionary) -> bool: return f.at.distance_to(foe.at) < 2.6 and f.mind == "sure").size()
			if (near >= 2 or foe.kind == "boiler") and least < 7.5:
				r.throw_(foe.at)
	r.way = to.normalized().orthogonal() * side * 0.9
	if least < 3.5:
		r.way = -to.normalized() + to.normalized().orthogonal() * side * 0.5
	if l.hides and r.reload > 0.0:
		r.way = -to.normalized() * 0.8 + to.normalized().orthogonal() * side * 0.6
	if r.push_out(r.at + r.way * 0.5, 0.35).distance_to(r.at) < 0.3:
		side = -side


func _go(r: GameRules, goal: Vector2) -> void:
	var ids := r.grid.get_id_path(Vector2i(r.at.floor()), Vector2i(goal.floor()), true)
	if ids.size() < 2:
		r.way = (goal - r.at).limit_length(1.0)
		return
	r.way = (Vector2(ids[1]) + Vector2(0.5, 0.5) - r.at).normalized()
