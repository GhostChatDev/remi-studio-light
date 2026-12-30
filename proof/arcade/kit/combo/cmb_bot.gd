class_name CmbBot
extends RefCounted
## A player made of rules: it looks at the fight and presses the buttons a person has. For the check, for tests and for films.
##   scene.play("mixed", 5)          scene: a CmbScene; or CmbBot.new(scene, "mash", 5).bits() for each step
## Ways to play: "mash" (one button, straight at them), "spin" (sparks and spin, nothing else), "blade" (rows, launchers, air rows, roll, no companion),
## "mixed" (all of it), "still" (does nothing). `care` 0 to 1: how many of the blows it sees coming it rolls away from.

const WAYS: Array[String] = ["still", "mash", "spin", "blade", "mixed"]
const A: int = ActInput.ATTACK
## Rows on the ground that "blade" and "mixed" play in turn: the way and the pause of each press.
const ROWS: Array = [
	["", "", "up"], ["", "", "", ""], ["", "", "wait", ""], ["", "", "forward", ""], ["", "", "down", "", "up"], ["up"]]
const AIR: Array = [["", "", "", "", ""], ["", "", "wait", ""], ["", "up", "", "", ""], ["", "", "down"]]

var s: CmbScene
var way: String = "mixed"
var care: float = 0.7
var dice := RandomNumberGenerator.new()
var _press: int = 0                    # steps the button is still down
var _now: int = 0                      # what is pressed
var _wait: int = 0
var _row: Array = []
var _i: int = 0
var _was_air: bool = false
var _dodged: Dictionary = {}
var _held_spin: bool = false
var _step: int = 0


func _init(of: CmbScene, how: String = "mixed", of_seed: int = 3) -> void:
	s = of
	way = how
	dice.seed = of_seed


func bits() -> int:
	_step += 1
	var h := s.hero
	if way == "still" or h.st == "dead":
		return 0
	var foe := _goal()
	if foe == null:
		return 0
	if way == "mash":
		return _to(foe, 0.75) | (A if _step % 6 < 2 and _far(foe) < 1.4 else 0)
	var out := 0
	if way in ["blade", "mixed"]:
		out = _dodge()
		if out != 0:
			return out
	if way in ["spin", "mixed"]:
		out |= _magic()
		if _held_spin:
			return out | (_side(foe) if _far(foe) > 0.6 else 0)
		if way == "spin":
			return out | _dance(foe)
	return out | _blade(foe)


func _side(foe: CmbFoe) -> int:
	return ActInput.RIGHT if foe.position.x > s.hero.position.x else ActInput.LEFT


func _far(foe: CmbFoe) -> float:
	return absf(foe.position.x - s.hero.position.x) / s.tall


func _to(foe: CmbFoe, near: float) -> int:
	return _side(foe) if _far(foe) > near else 0


## The nearest one that can be struck.
func _goal() -> CmbFoe:
	var best: CmbFoe = null
	var least := INF
	for f in CmbFoe.all:
		if f.st in ["dead", "down", "rise"] or f.hurt.safe > 20 and f.st == "fly":
			continue
		var far := absf(f.position.x - s.hero.position.x) + absf(f.position.y - s.hero.position.y) * 0.7
		if far < least:
			least = far
			best = f
	return best


## Rolls through the one who is about to strike and near enough.
func _dodge() -> int:
	var h := s.hero
	if not h.on_floor or h.st == "roll":
		return 0
	for f in CmbFoe.all:
		if f.st != "warn" or absf(f.position.x - h.position.x) > 1.5 * s.tall or int(f.pattern.warn) - f.t > 5 or _dodged.get(f.get_instance_id(), -99) > _step - 40:
			continue
		_dodged[f.get_instance_id()] = _step
		if dice.randf() < care:
			return ActInput.DASH | _side(f)
	return 0


## Sparks all the time; the spin when enough marks are near.
func _magic() -> int:
	var h := s.hero
	var spin := h.spin
	if h.st == "spin":
		_held_spin = spin.meter > 1.0 and (spin.t < 45 or not spin.marked(h).is_empty() or way == "spin")
		return (ActInput.SPECIAL if _held_spin else 0) | (ActInput.SHOOT if _step % 20 < 2 and way == "mixed" else 0)
	var marks := 0
	for f in spin.marked(h):
		marks += f.marks.size()
	_held_spin = spin.ready() and h.st in ["stand", "air", "attack"] and (marks >= 5 and spin.meter > 60.0 if way == "mixed" else spin.meter >= 95.0)
	return (ActInput.SPECIAL if _held_spin else 0) | (ActInput.SHOOT if _step % 20 < 2 else 0)


## Keeps away while the meter fills.
func _dance(foe: CmbFoe) -> int:
	if s.hero.spin.ready() and s.hero.spin.meter > 80.0:
		return _to(foe, 0.5)
	if _far(foe) < 1.8:
		var away := ActInput.LEFT if _side(foe) == ActInput.RIGHT else ActInput.RIGHT
		return away if not s.hero.wall_near(-1 if away == ActInput.LEFT else 1, 40) else _side(foe) | ActInput.DASH
	return 0


func _blade(foe: CmbFoe) -> int:
	var h := s.hero
	if _press > 0:
		_press -= 1
		return _now
	var air := not h.on_floor
	if air != _was_air or _i >= _row.size() and h.st != "attack":
		_was_air = air
		_row = (AIR if air else ROWS)[dice.randi() % (AIR if air else ROWS).size()]
		_i = 0
	if h.st == "attack" and h.attack.name == "rise" and h.connected:
		return ActInput.JUMP
	if h.st == "attack" and not h.attack.allows("next", h.t + 1, h.connected):
		return 0
	if air and h.st == "air" and h.vel.y < -6.0:
		return ActInput.JUMP                       # up to it first
	var high := (h.position.y - foe.position.y) / s.tall
	if _far(foe) > 1.15 or absf(high) > 1.0:
		var up := h.on_floor and high > 0.8 and _far(foe) < 1.3 and _step % 30 < 14
		return (_side(foe) if _far(foe) > 0.5 else 0) | (ActInput.JUMP if up else 0)
	if _i >= _row.size():
		return 0
	if h.st in ["stand", "air"] and h.facing != (1 if _side(foe) == ActInput.RIGHT else -1):
		return _side(foe)
	var word: String = _row[_i]
	if word == "wait" and _wait < int(s.list.time("pause")) + 3:
		_wait += 1
		return 0
	_wait = 0
	_i += 1
	_press = 1
	_now = A | (ActInput.UP if word == "up" else ActInput.DOWN if word == "down" else _side(foe) if word == "forward" else 0)
	return _now


