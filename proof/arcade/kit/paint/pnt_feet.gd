class_name PntFeet
extends RefCounted
## Feet that stand stay where they are in the world, also when a blow carries the body ahead. When the pose wants a foot far enough away, it takes a real
## little step there. For everything but walking and running: those roll exactly with the ground already, only the first push out of the stand is held here.

const NEAR: float = 0.075                  # body heights: so far from where the pose wants it a foot may stay
const STEPS: int = 5                       # steps of time one little step takes
const HIGH: float = 0.045                  # body heights a foot lifts for it

const PUSH: float = -0.30                  # body heights: so far behind him the foot he starts from lets go
const SWING: int = 9                       # steps the other foot is in the air for it

var _push: int = -1                        # the foot he pushes off with, -1 none
var _since: int = 0
var _way: PackedFloat32Array = []          # how that foot was when it let go
var _at: Array[Vector2] = [Vector2.INF, Vector2.INF]        # where each stands: x of the world, z towards us
var _from: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _t: Array[int] = [0, 0]                # 0 it stands, else steps left


## p: the pose, changed here. feet: where he stands, in body heights of the world.
func hold(p: PackedFloat32Array, feet: Vector2, facing: float, stands: bool, running: bool) -> void:
	_push = -1
	for k in 2:
		var i: int = PntPose.FOOT_R if k == 0 else PntPose.FOOT_L
		var want := Vector2(feet.x + p[i] * facing, p[i + 2])
		if not stands or p[i + 1] > 0.03 and _t[k] == 0:
			_at[k] = want
			_t[k] = 0
			continue
		if _at[k] == Vector2.INF or absf(_at[k].x - want.x) > 1.0:
			_at[k] = want
		if _t[k] == 0 and running and _at[k].distance_to(want) > NEAR and (_t[1 - k] <= 1 or _at[k].distance_to(want) > 0.20):
			_from[k] = _at[k]
			_t[k] = STEPS
		if _t[k] > 0:
			if running:
				_t[k] -= 1
			var u := 1.0 - float(_t[k]) / STEPS
			_at[k] = _from[k].lerp(want, u * u * (3.0 - 2.0 * u))
			p[i + 1] = maxf(p[i + 1], HIGH * sin(PI * u))
			p[i + 3] += 22.0 * sin(PI * u)
		p[i] = (_at[k].x - feet.x) * facing
		p[i + 2] = _at[k].y


## He starts to walk or run: the foot further back stays on its place, its heel comes up, and then it lets go; the other one swings ahead at once.
func start(p: PackedFloat32Array, feet: Vector2, facing: float, running: bool) -> void:
	if _push == -2 or _at[0] == Vector2.INF or _at[1] == Vector2.INF:
		return
	if _push == -1:
		if maxf(absf(_at[0].x - feet.x), absf(_at[1].x - feet.x)) > 0.6:        # he comes from somewhere else: nothing to hold
			_push = -2
			return
		_push = 0 if (_at[0].x - _at[1].x) * facing < 0.0 else 1
		_since = 0
		_way = []
	if running:
		_since += 1
	var i: int = PntPose.FOOT_R if _push == 0 else PntPose.FOOT_L
	var other: int = PntPose.FOOT_L if _push == 0 else PntPose.FOOT_R
	if _since < SWING:
		p[other + 1] = maxf(p[other + 1], 1.6 * HIGH * sin(PI * _since / SWING))
	if _way.is_empty():
		var x := (_at[_push].x - feet.x) * facing
		p[i] = x
		p[i + 1] = 0.0
		p[i + 2] = lerpf(_at[_push].y, p[i + 2], minf(_since / 10.0, 1.0))
		p[i + 3] = 46.0 * smoothstep(-0.02, PUSH, x)
		if x < PUSH or _since > 24 or x > 0.35:
			_way = p.slice(i, i + 4)
			_since = SWING
		return
	var u := clampf((_since - SWING) / 7.0, 0.0, 1.0)
	var k := u * u * (3.0 - 2.0 * u)
	for n in 4:
		p[i + n] = lerpf(_way[n], p[i + n], k)
	p[i + 1] = maxf(p[i + 1], 1.6 * HIGH * sin(PI * u))
	if u >= 1.0:
		_push = -2
