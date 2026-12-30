class_name RigThrow
extends RefCounted
## Where two bodies are while one throws the other. The rules only say "held, 40 of 70 steps"; this makes a lift and a slam or a swing of it.
## Everything is seen from the thrower: he stands at 0, looks to -Z, and the other one lies at the end `far` metres before him,
## before him as he looks at the end (a swing may end the other way round).

## z, y of the other body, its clip and the place in it, at parts of the time until the floor
const LIFT: Array = [
	[0.0, -0.62, 0.0, "hit_mid", 0.10], [0.20, -0.52, 0.05, "hit_mid", 0.40], [0.36, -0.42, 0.62, "launched", 0.45], [0.52, 0.10, 1.36, "launched", 1.0],
	[0.67, 0.16, 1.34, "launched", 1.0], [1.0, -0.90, 0.0, "knockdown", 0.28]]
const SWING: Array = [
	[0.0, -0.62, 0.0, "hit_mid", 0.10], [0.24, -0.70, 0.10, "launched", 0.30], [0.45, -1.28, 0.34, "launched", 0.95], [0.80, -1.36, 0.42, "launched", 1.0],
	[1.0, -0.90, 0.0, "knockdown", 0.28]]


## `t` 0..1 of the hold, `floor_at` the part of it when the body hits the floor, `turns` half turns of the thrower (odd ones end behind him).
## Returns {"turn" of both, radians, "z", "y", "clip", "phase", "t" of the other one, "own": clip of the thrower, "own_t"}
static func at(t: float, floor_at: float, turns: int, lift: bool) -> Dictionary:
	var u: float = clampf(t / maxf(floor_at, 0.01), 0.0, 1.0)
	var keys: Array = LIFT if lift else SWING
	var i: int = 0
	while i < keys.size() - 2 and u > keys[i + 1][0]:
		i += 1
	var a: Array = keys[i]
	var b: Array = keys[i + 1]
	var k: float = (u - a[0]) / (b[0] - a[0])
	var ease_k: float = k * k * (3.0 - 2.0 * k) if i < keys.size() - 2 else k * k       # the way down only gets faster
	var out := {"z": lerpf(a[1], b[1], ease_k), "y": lerpf(a[2], b[2], ease_k), "phase": "stun", "own": "hold_lift" if lift else "hold_swing", "own_t": u}
	var same: bool = a[3] == b[3]
	out["clip"] = a[3] if same or k < 0.5 else b[3]
	out["t"] = lerpf(a[4], b[4], ease_k) if same else (a[4] if k < 0.5 else lerpf(b[4] * 0.5, b[4], k * 2.0 - 1.0))
	var from: float = 0.50 if lift else 0.30
	var w: float = clampf((u - from) / (0.92 - from), 0.0, 1.0)
	out["turn"] = PI * turns * w * w * (3.0 - 2.0 * w)
	if t > floor_at:                                   # it bounces once and lies
		out["t"] = lerpf(0.28, 1.0, (t - floor_at) / (1.0 - floor_at))
	return out
