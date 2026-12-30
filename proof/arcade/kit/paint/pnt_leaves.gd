class_name PntLeaves
extends Node2D
## What a painted figure goes to when it is over: leaves and flakes of ash that come loose from the feet up, turn, and go with the wind.
## PntSkin puts it into the room of the figure; a game needs only  skin.gone(). It goes by itself.

const MANY: int = 54                       # leaves and flakes of one figure
const LIFE: int = 58                       # steps one of them is seen
const COLOURS: Array[Color] = [Color("#c9772e"), Color("#9c4a2a"), Color("#d9a441"), Color("#6f6a68"), Color("#4a4548")]

var tall: float = 240.0
var calm: bool = false                     # half as many
var _all: Array[Dictionary] = []           # {at, vel, turn, spin, born, wide, colour}
var _t: int = -1


## chance: a seed, so that it falls the same way again.
func begin(how_tall: float, over_steps: int, chance: int = 5) -> void:
	tall = how_tall
	_t = 0
	_all.clear()
	var r := RandomNumberGenerator.new()
	r.seed = chance
	for i in (MANY / 2 if calm else MANY):
		var up := r.randf()
		_all.append({
			"at": Vector2(r.randf_range(-0.17, 0.17), -up), "vel": Vector2(r.randf_range(-0.002, 0.002), r.randf_range(-0.006, -0.001)),
			"turn": r.randf_range(0.0, TAU), "spin": r.randf_range(-0.16, 0.16), "born": int((0.10 + 0.75 * up) * over_steps + r.randf_range(-4.0, 4.0)),
			"wide": r.randf_range(0.012, 0.030), "colour": COLOURS[r.randi() % COLOURS.size()]})
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if not ActStep.running():
		return
	step(PntSkin.wind)
	if _t > LIFE and seen() == 0:
		queue_free()


## One step of time. wind: body heights a step and step.
func step(wind: Vector2) -> void:
	if _t < 0:
		return
	_t += 1
	for one in _all:
		var age: int = _t - int(one.born)
		if age < 0 or age > LIFE:
			continue
		one.vel = (one.vel as Vector2) * 0.97 + wind * 0.8 + Vector2(cos(one.turn) * 0.0004, 0.00016)
		one.at += one.vel
		one.turn += one.spin
	queue_redraw()


## How many are in the air now.
func seen() -> int:
	return _all.reduce(func(n: int, one: Dictionary) -> int: return n + int(_t >= int(one.born) and _t - int(one.born) <= LIFE), 0) if _t >= 0 else 0


func _draw() -> void:
	for one in _all:
		var age: int = _t - int(one.born)
		if _t < 0 or age < 0 or age > LIFE:
			continue
		var wide: float = one.wide * tall * minf(age / 5.0, 1.0) * (1.0 - pow(float(age) / LIFE, 3.0))
		var flat: float = 0.18 + 0.32 * absf(sin(one.turn * 0.7 + float(one.spin) * 9.0))       # it turns over in the air
		var d := Vector2.from_angle(one.turn) * wide
		var o := d.orthogonal() * flat
		var at: Vector2 = one.at * tall
		if wide > 0.6:
			draw_primitive(PackedVector2Array([at - d, at + o - d * 0.1, at + d * 1.2, at - o - d * 0.1]), PackedColorArray([one.colour, (one.colour as Color).lightened(0.18), one.colour, (one.colour as Color).darkened(0.25)]), PackedVector2Array())
