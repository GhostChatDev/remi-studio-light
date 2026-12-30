class_name PntBeast
extends RefCounted
## How the figures move that are no people: the moth, the nibbler, the husk that flies. Every bone gets a turn of its own out of what the actor does,
## and springs give it weight: what it does comes late and swings after.
##   var b := PntBeast.new(figure, solve);  b.step(state, how, true)        PntSkin does it

const STROKE: float = 0.38                 # part of a wing beat that goes down
const GROUND: float = 0.30                 # part of a hop it is on the ground
const SNAP: float = 0.6                    # part of the time in which its bite hits, after which the mouth is shut
const SHY: int = 44                        # steps it shrinks from what it saw
const KNOWS: Array[String] = ["idle", "walk_f", "walk", "hit_mid", "hurt", "launched", "knockdown", "ko", "dizzy", "land", "jump", "talk"]

var fig: PntFigure
var solve: PntSolve
var face: String = "calm"
var life: int = 0
var weary: float = 0.0                     # 1: its last stand
var _shy: int = 0
var middle: Vector3                        # it turns over round this place
var _facing: float = 1.0
var _yaw: float = 50.0
var _k: Dictionary = {}                    # name -> [value, speed]: springs


func _init(of: PntFigure, s: PntSolve) -> void:
	fig = of
	solve = s
	middle = Vector3(0, float(of.marks.get("middle", 0.5)), 0)
	life = hash(of.folder) % 97


## A friend fell beside it.
func startle() -> void:
	_shy = SHY


func knows(clip: String) -> bool:
	return clip in KNOWS


## A value that runs after its goal with some swing. stiff 0 to 1, keep 0 to 1.
func _to(name: String, goal: float, stiff: float, keep: float, running: bool) -> float:
	if not _k.has(name):
		_k[name] = [goal, 0.0]
	var v: Array = _k[name]
	if running:
		v[1] = (float(v[1]) + (goal - float(v[0])) * stiff) * keep
		v[0] = float(v[0]) + float(v[1])
	return v[0]


## body: turn and place of the first bone; turns: bone -> its own turn, relative to its parent.
func _set_all(body: Basis, at: Vector3, turns: Dictionary, sizes: Dictionary = {}) -> void:
	for i in fig.names.size():
		var n := fig.names[i]
		var p := fig.parent[i]
		var own: Basis = turns.get(n, Basis.IDENTITY)
		if p < 0:
			solve.turn[i] = body * own
			solve.spot[i] = at + body * (fig.at[i] - middle)
			solve.size[i] = sizes.get(n, 1.0)
		else:
			solve.turn[i] = solve.turn[p] * own
			solve.spot[i] = solve.spot[p] + solve.turn[p] * ((fig.at[i] - fig.at[p]) * solve.size[p])
			solve.size[i] = float(sizes.get(n, 1.0)) * solve.size[p]


## It was hit: way -1 back, 1 ahead; up 0 to 1. The springs do the rest.
func kick(way: float, up: float, weight: int) -> void:
	var k: float = PntTake.HARD[clampi(weight, 0, 4)]
	for s: Array in [["squash", -0.20 * k * (1.0 - up * 1.8)], ["tip", 34.0 * k * way], ["yaw", 22.0 * k * way], ["ahead", 0.10 * k * way], ["fold", 0.5 * k]]:
		if _k.has(s[0]):
			_k[s[0]][0] = float(_k[s[0]][0]) + float(s[1]) * 0.6
			_k[s[0]][1] = float(_k[s[0]][1]) + float(s[1]) * 0.25


static func rx(deg: float) -> Basis:       # nods ahead
	return Basis(Vector3.RIGHT, deg_to_rad(deg))


static func ry(deg: float) -> Basis:       # turns to its left
	return Basis(Vector3.UP, deg_to_rad(deg))


static func rz(deg: float) -> Basis:       # its left side goes up
	return Basis(Vector3.BACK, deg_to_rad(deg))


func step(state: Dictionary, how: Dictionary, running: bool) -> void:
	if running:
		life += 1
		_shy = maxi(_shy - 1, 0)
	var facing: float = how.facing
	if facing != _facing:                       # it truly turns round, over its front
		_facing = facing
		if _k.has("yaw"):
			_k.yaw[0] = 180.0 - float(_k.yaw[0])
			_k.yaw[1] = -float(_k.yaw[1])
	match fig.kind:
		"moth": _moth(state, running)
		"nibbler": _nibbler(state, how, running)
		_: _flitter(state, how, running)


# --- the companion -------------------------------------------------------------------------------------------------------------------

func _moth(state: Dictionary, running: bool) -> void:
	var v: Vector2 = state.get("vel", Vector2.ZERO) if state.get("vel") != null else Vector2.ZERO
	var fast := clampf(v.length() / 7.0, 0.0, 1.0)
	var glad := float(state.get("flash_soft", 0)) / 10.0
	var beat := life * lerpf(0.42, 0.72, maxf(fast, glad))
	var up := 26.0 + 46.0 * sin(beat)            # upper wings lead, the lower ones follow
	var late := 12.0 + 38.0 * sin(beat - 0.9)
	var bend := 24.0 * cos(beat)
	var yaw := _to("yaw", 46.0, 0.10, 0.72, running)
	var tip := _to("tip", clampf(v.x * _facing * 3.4, -26.0, 34.0), 0.10, 0.75, running)
	var lamp := _to("lamp", -tip * 0.9 + 7.0 * sin(life * 0.07), 0.05, 0.90, running)
	var look := _to("look", 9.0 * sin(life * 0.023) + 6.0 * sin(life * 0.051), 0.06, 0.8, running)
	var bob := 0.035 * sin(beat - 1.2)
	var body := Basis(Vector3.BACK, deg_to_rad(-tip)) * PntSolve.heading(yaw)
	var turns := {"head": rx(6.0 + 5.0 * sin(life * 0.031)) * ry(-look) * rz(look * 0.5), "lamp": rx(lamp),
		"feeler_l": rx(-8.0 - tip * 0.5 + 6.0 * sin(life * 0.09)) * rz(-4.0 + 5.0 * sin(life * 0.063)), "feeler_r": rx(-8.0 - tip * 0.5 + 6.0 * sin(life * 0.09 + 0.8)) * rz(4.0 - 5.0 * sin(life * 0.063 + 0.5))}
	for s: Array in [["l", 1.0], ["r", -1.0]]:
		turns["wing_" + s[0]] = rz(up * s[1]) * ry(-14.0 * s[1] * cos(beat)) * rx(-16.0)
		turns["wing_%s_tip" % s[0]] = rz(-bend * s[1])
		turns["low_" + s[0]] = rz(late * s[1]) * ry(16.0 * s[1])
		turns["low_%s_tip" % s[0]] = rz(-bend * 0.7 * s[1])
	_set_all(body, middle + Vector3(0, bob, 0), turns, {"lamp": 1.0 + 0.16 * glad})


# --- the nibbler -----------------------------------------------------------------------------------------------------------------------

func _nibbler(state: Dictionary, how: Dictionary, running: bool) -> void:
	var c: String = state.clip
	var t: float = state.t
	var phase: String = state.phase
	face = "calm"
	var yaw := 46.0
	var tip := 0.0                                # falls ahead
	var high := 0.0
	var ahead := 0.0
	var jaw := 3.0 + 3.0 * sin(life * 0.05)
	var squash := 1.0 + 0.022 * sin(life * 0.075)
	var legs := 0.0                               # 1: drawn up, -1: stretched
	var arms := 6.0 * sin(life * 0.06)
	var turn := 0.0
	var stiff := 0.24
	match c:
		"walk_f", "walk":                          # it hops along
			var u := fposmod(t * 2.0, 1.0)              # one hop: squeezed on the ground, a long drop going up, round at the top, long again coming down
			if u < GROUND:
				var g := u / GROUND
				squash = 1.0 - 0.27 * sin(PI * g)
				tip = lerpf(10.0, -14.0, g)
				legs = 0.8 * sin(PI * g)
				jaw = 4.0
			else:
				var a := (u - GROUND) / (1.0 - GROUND)
				high = 0.19 * sin(PI * a)
				squash = 1.0 + 0.24 * absf(cos(PI * a))
				tip = lerpf(-20.0, 24.0, a)
				legs = lerpf(-1.0, 0.3, sin(PI * a)) if a < 0.5 else lerpf(-0.8, 0.3, sin(PI * a))
				jaw = 8.0 + 26.0 * sin(PI * a)            # the mouth flaps after it
				arms = 40.0 * cos(PI * a)
			stiff = 0.5
		"hit_mid", "hurt", "block_high":
			tip = -30.0 * (1.0 - t * 0.7)
			jaw = 34.0 * (1.0 - t)
			ahead = -0.06
			squash = 0.88 + 0.12 * t
			stiff = 0.6
		"launched", "jump":
			tip = -26.0
			turn = -life * 13.0 if c == "launched" else 0.0
			legs = -0.8
			jaw = 26.0
			arms = -70.0
		"knockdown", "land":
			tip = -86.0 if c == "knockdown" else -86.0 * (1.0 - t)
			high = -0.14 if c == "knockdown" else -0.14 * (1.0 - t)
			legs = 0.8
			jaw = 18.0
		"ko":
			tip = -95.0 * smoothstep(0.0, 0.4, t)
			high = -0.14 * smoothstep(0.0, 0.4, t)
			jaw = 30.0
			legs = 0.4 - 0.9 * absf(sin(life * 0.5)) * (1.0 - t)
		"dizzy":
			tip = 8.0 * sin(life * 0.08)
			yaw += 24.0 * sin(life * 0.05)
			jaw = 20.0 + 5.0 * sin(life * 0.1)
			squash = 0.94
		"idle", "talk": pass
		_:
			match phase:
				"startup":                              # the warning: it sinks back, the mouth opens as far as it goes
					var k := smoothstep(0.0, 0.45, t)
					var go := smoothstep(0.86, 1.0, t)
					tip = -34.0 * k + 28.0 * go
					ahead = -0.12 * k + 0.20 * go
					squash = 1.0 - 0.32 * k * (1.0 - go)
					jaw = 62.0 * k + 3.0 * sin(life * 1.7) * k
					legs = 0.6 * k
					arms = -80.0 * k
					stiff = 0.35
				"active":                                # it is one snapping mouth
					tip = -8.0 if t < SNAP else 18.0
					ahead = 0.30
					high = 0.12 * sin(PI * minf(t * 1.2, 1.0))
					squash = 1.34 if t < SNAP else 0.92
					jaw = 66.0 if t < SNAP else -2.0
					if running and _k.has("jaw"):         # wide open until it has what it wanted, then shut from one step to the next
						_k.jaw = [jaw, 0.0]
					if running and _k.has("squash") and t < SNAP:
						_k.squash[0] = lerpf(_k.squash[0], squash, 0.6)
					legs = -1.0
					arms = 60.0
					stiff = 0.75
				_:
					var k := 1.0 - smoothstep(0.4, 1.0, t)
					tip = 14.0 * k
					ahead = 0.12 * k
					squash = 0.93 + 0.07 * t
					jaw = 6.0 + 8.0 * absf(sin(life * 0.35)) * k      # it chews on nothing
	if _shy > 0 and c in ["idle", "walk", "walk_f"]:
		squash *= 0.78
		tip -= 16.0
		yaw += 30.0
		jaw = 2.0
	if weary > 0.0 and c in ["idle", "walk", "walk_f"]:
		squash *= 1.0 - weary * (0.10 - 0.06 * sin(life * 0.16))
		jaw += weary * (14.0 + 8.0 * sin(life * 0.16))
	yaw = _to("yaw", yaw, 0.12, 0.70, running)
	tip = _to("tip", tip, stiff, 0.62, running)
	jaw = _to("jaw", jaw, maxf(stiff, 0.30), 0.60, running)
	squash = _to("squash", squash, 0.30 if not c.begins_with("walk") else 0.62, 0.66 if not c.begins_with("walk") else 0.45, running)
	legs = _to("legs", legs, 0.35, 0.6, running)
	arms = _to("arms", arms, 0.2, 0.75, running)
	ahead = _to("ahead", ahead, stiff, 0.6, running)
	if c != "walk_f" and c != "walk":
		high = _to("high", high, 0.4, 0.55, running)
	var tall := squash
	var wide := 1.0 / sqrt(maxf(squash, 0.4))
	var body := Basis(Vector3.BACK, deg_to_rad(-tip - turn)) * PntSolve.heading(yaw)
	body = body * Basis.from_scale(Vector3(wide, tall, wide))
	var turns := {"jaw": rx(maxf(jaw, -0.5)), "arm_l": rx(-arms) * rz(8), "arm_r": rx(-arms) * rz(-8)}
	var at := middle + Vector3(ahead, high + (tall - 1.0) * 0.34, 0)
	_set_all(body, at, turns)
	# its legs stand on the floor while it leans and breathes over them
	for s: Array in [["l", 1.0], ["r", -1.0]]:
		var th: int = fig.id["thigh_" + s[0]]
		var sh: int = fig.id["shin_" + s[0]]
		var ft: int = fig.id["foot_" + s[0]]
		var hip := solve.spot[th]
		var heading := PntSolve.heading(yaw)
		var stands := turn == 0.0 and absf(tip) < 60.0 and c not in ["launched", "knockdown", "ko"]
		var rest := fig.at[ft]
		var goal := heading * Vector3(rest.x, 0, rest.z) + Vector3(0, rest.y + high * (0.9 if legs < 0.0 else 1.0), 0)
		if stands and phase == "active":
			goal.x += ahead * 0.9 - (0.10 if s[1] < 0 else 0.0)
		if not stands:
			goal = hip + body.orthonormalized() * Vector3(s[1] * 0.06, -0.20 + 0.10 * legs, 0.12 + 0.05 * sin(life * 0.4 + s[1]))
		var a := fig.at[th].distance_to(fig.at[sh])
		var b := fig.at[sh].distance_to(rest)
		var pole := (heading if stands else body.orthonormalized()) * Vector3(s[1] * 0.7, 0.4, 1.0)
		var got := PntSolve._two(hip, goal, a, b, pole)
		var bend: Vector3 = (fig.at[sh] - fig.at[th]).normalized() - (rest - fig.at[sh]).normalized()
		solve.turn[th] = PntSolve._frame(got[0] - hip, got[2]) * PntSolve._frame(fig.at[sh] - fig.at[th], bend).inverse()
		solve.spot[sh] = got[0]
		solve.turn[sh] = PntSolve._frame(got[1] - got[0], got[2]) * PntSolve._frame(rest - fig.at[sh], bend).inverse()
		solve.spot[ft] = got[1]
		solve.turn[ft] = heading * rx(35.0 * clampf(high * 6.0, 0.0, 1.0)) if stands else body.orthonormalized() * rx(40.0)


# --- the husk ---------------------------------------------------------------------------------------------------------------------------

func _flitter(state: Dictionary, how: Dictionary, running: bool) -> void:
	var c: String = state.clip
	var t: float = state.t
	var phase: String = state.phase
	var tip := 6.0 + 4.0 * sin(life * 0.04)
	var beat := life * 0.24
	var fold := 0.0                               # 1: wings drawn in
	var beak := 6.0 + 5.0 * sin(life * 0.06)
	var turn := 0.0
	var yaw := 40.0
	var stiff := 0.2
	match c:
		"walk_f", "walk":
			tip = 18.0
			beat = life * 0.30
		"hit_mid", "hurt":
			tip = -32.0 * (1.0 - t)
			fold = 0.7
			beak = 30.0
			stiff = 0.6
		"launched":
			turn = -life * 16.0
			fold = 0.55
			beak = 26.0
		"knockdown", "ko", "land":
			tip = -20.0
			fold = 0.85
			beak = 22.0
		"dizzy":
			tip = 12.0 * sin(life * 0.09)
			yaw += 40.0 * sin(life * 0.06)
			beat = life * 0.16
		"idle", "talk": pass
		_:
			match phase:
				"startup":                              # the warning: it stands up in the air, wings wide open, the light inside is bare
					var k := smoothstep(0.0, 0.4, t)
					tip = 6.0 - 52.0 * k + 60.0 * smoothstep(0.88, 1.0, t)
					beat = PI * 0.5 + 0.5 * sin(life * 0.9) * k
					beak = 40.0 * k
					stiff = 0.3
				"active":
					tip = 34.0 - 40.0 * t
					fold = 0.8 * (1.0 - t)
					beak = 34.0 * (1.0 - t)
					stiff = 0.45
				_:
					tip = 6.0
					beat = life * 0.36
	yaw = _to("yaw", yaw, 0.12, 0.7, running)
	tip = _to("tip", tip, stiff, 0.62, running)
	beak = _to("beak", beak, 0.3, 0.6, running)
	fold = _to("fold", fold, 0.3, 0.55, running)
	if _shy > 0 and c in ["idle", "walk", "walk_f"]:
		beat = life * 0.52
		tip -= 24.0
	# a true stroke: down quickly with the wing wide open, up slowly with the tips hanging behind; its body rises on the way down
	var u := fposmod(beat / TAU, 1.0)
	var down := u < STROKE
	var k := u / STROKE if down else (u - STROKE) / (1.0 - STROKE)
	k = k * k * (3.0 - 2.0 * k)
	var angle := lerpf(66.0, -40.0, k) if down else lerpf(-40.0, 66.0, k)
	var hang := (-14.0 * sin(PI * k) if down else 62.0 * sin(PI * minf(k * 1.15, 1.0)))
	if phase == "startup" and not c in ["idle", "walk", "walk_f", "hit_mid", "hurt", "dizzy", "launched"]:
		angle = 60.0 + 5.0 * sin(life * 0.9)         # wide open, and it trembles
		hang = -12.0
	var up := lerpf(angle, -30.0, fold)
	var bend := lerpf(_to("hang", hang, 0.45, 0.6, running), -50.0, fold)
	var lifts := 0.075 * (sin(PI * k) if down else -0.55 * sin(PI * k))
	var body := Basis(Vector3.BACK, deg_to_rad(-tip - turn)) * PntSolve.heading(yaw)
	var turns := {"beak": rx(beak)}
	for s: Array in [["l", 1.0], ["r", -1.0]]:
		turns["wing_" + s[0]] = rz(up * s[1]) * ry(lerpf(12.0 if down else -16.0, 55.0, fold) * s[1]) * rx(_to("feather", -34.0 if down else 4.0, 0.3, 0.6, running))
		turns["wing_%s_tip" % s[0]] = rz(-bend * s[1])
	var low := 0.40 if c in ["knockdown", "ko", "land"] else 0.0
	_set_all(body, middle + Vector3(0, _to("lift", lifts, 0.35, 0.6, running) - _to("low", low, 0.2, 0.6, running), 0), turns)
