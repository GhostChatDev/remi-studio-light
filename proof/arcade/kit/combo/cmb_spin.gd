class_name CmbSpin
extends RefCounted
## The spin of a hero: held, it costs a meter, draws marked foes near and bursts their marks, and blows the sparks into a storm.
##   hero.spin.meter, hero.spin.ready()          CmbHero owns it and calls step() while its state is "spin"
## Numbers: "spin" in the list of the hero. It is a finisher: alone it is weaker than her blade, with marks it is stronger (the check compares).

signal began
signal over(steps: int, bursts: int)

const NEAR: float = 0.6                # body heights beside her where the first one is held
const ROW: float = 0.2                 # and each further one behind it: a bunch, but every one can be seen

var numbers: Dictionary = {}
var meter: float = 100.0
var t: int = 0
var bursts: int = 0
var _done: Dictionary = {}


func learn(list: CmbList) -> void:
	numbers = list.data.spin
	meter = numbers.meter


func ready() -> bool:
	return meter >= float(numbers.needs)


func fill(by: float) -> void:
	meter = minf(meter + by, float(numbers.meter))


func rest() -> void:
	fill(float(numbers.refills) / 60.0)


func begin() -> void:
	t = 0
	bursts = 0
	began.emit()


## One step. False: the meter is empty.
func step(hero: CmbHero) -> bool:
	t += 1
	meter = maxf(meter - float(numbers.drains) / 60.0, 0.0)
	var turns := t - int(numbers.get("windup", 0))      # steps since it hits
	if turns <= 0:
		return meter > 0.0
	var h := float(hero.feel.size.y)
	if turns % int(numbers.every) == 1:
		_done = {}
	ActBox.strike(ActBox.HERO, _round(hero, float(numbers.far) * h), _tick(hero, h), _done)
	var beside := {-1.0: 0, 1.0: 0}    # so many are already on that side
	for f in marked(hero):
		var side := -1.0 if f.position.x < hero.position.x else 1.0
		f.drawn_in(hero.position + Vector2(side * (NEAR + ROW * beside[side]) * h, 0), float(numbers.pulls) * h / 60.0)
		beside[side] += 1
		if turns % int(numbers.burst_every) == absi(f.get_index()) % int(numbers.burst_every) and (f.position.distance_to(hero.position) < float(numbers.bursts_near) * h or turns > 24):
			bursts += 1
			CmbSparks.current.pop(f)
	if ActShots.current != null:
		ActShots.current.cut(ActBox.HERO, _round(hero, float(numbers.far) * h))
	return meter > 0.0


## Marked foes that the spin reaches now.
func marked(hero: CmbHero) -> Array[CmbFoe]:
	if CmbSparks.current == null:
		return []
	var found := CmbFoe.all.filter(func(f: CmbFoe) -> bool:
		return f.st != "dead" and not f.marks.is_empty() and f.middle().distance_to(hero.middle()) <= float(numbers.pulls_from) * hero.feel.size.y)
	found.sort_custom(func(a: CmbFoe, b: CmbFoe) -> bool: return absf(a.position.x - hero.position.x) < absf(b.position.x - hero.position.x))
	return found


func _round(hero: CmbHero, far: float) -> Rect2i:
	return Rect2i(int(hero.position.x - far), int(hero.position.y - hero.feel.size.y * 1.15), int(far * 2.0), int(hero.feel.size.y * 1.25))


func _tick(hero: CmbHero, h: float) -> Dictionary:
	return {"name": "spin", "damage": int(numbers.damage), "weight": ActWeight.LIGHT, "freeze": 0, "stun": int(numbers.stun), "knock": 0.0, "pop": h * 0.05, "cost": 0.25, "quiet": true, "from": hero, "dir": hero.facing, "kind": "blow"}


## Let go: a last gust throws everybody out who is still near. Only after a real spin.
func end(hero: CmbHero, by_hurt: bool) -> void:
	var last: Dictionary = numbers.end
	if t >= int(last.after) and not by_hurt:
		var h := float(hero.feel.size.y)
		var done := {}
		for side: int in [-1, 1]:
			var r := _round(hero, float(numbers.far) * h * 1.1)
			r = Rect2i(r.position.x if side < 0 else int(hero.position.x), r.position.y, r.size.x / 2, r.size.y)
			var w := ActWeight.of(last.weight)
			ActBox.strike(ActBox.HERO, r, {"name": "gust", "damage": int(last.damage), "weight": w, "freeze": 5, "stun": int(last.stun), "knock": float(last.knock) * h / 60.0 * side, "lifts": float(last.lifts) * h,
				"pop": float(last.lifts) * h * 0.6, "cost": 1.0, "bowls": true, "from": hero, "dir": side, "kind": "blow"}, done)
	over.emit(t, bursts)
