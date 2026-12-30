class_name PntFrogBlow
extends RefCounted
## The strokes of Remi as one line of drawn poses in time, and the chain in which his body throws the pencil: feet first, then hips, chest, arms, and last the shaft.
## Step 0 is the contact. A pose stands at its step for the arms; for the rest of him it stands there so many steps earlier as LEADS says.

const LEADS: Dictionary = {"feet": 2.4, "hips": 2.0, "chest": 1.2, "arms": 0.4, "head": 1.0, "shaft": 0.0}
## stroke -> [[pose, step], ...] after the pose he comes from.
const STROKES: Dictionary = {
	"reed_1": [["reed_1.wind", -4.2], ["reed_1.over", -2.1], ["reed_1.hit", 0.0], ["reed_1.past", 2.4], ["reed_1.end", 6.5]],
	"reed_2": [["reed_2.wind", -4.8], ["reed_2.up", -2.2], ["reed_2.hit", 0.0], ["reed_2.past", 2.0], ["reed_2.over", 4.0], ["reed_2.end", 7.5]],
	"reed_3": [["reed_3.wind", -3.2], ["reed_3.hit", 0.0], ["reed_3.past", 2.0], ["reed_3.end", 6.5]],
	"ferry": [["ferry.wind", -9.5], ["ferry.mid", -5.0], ["ferry.over", -2.0], ["ferry.hit", 0.0], ["ferry.end", 3.0], ["ferry.bounce", 8.0], ["ferry.down", 13.0], ["ferry.end", 16.0]],
	"cross": [["cross.wind", -4.2], ["cross.over", -2.0], ["cross.hit", 0.0], ["cross.low", 2.2], ["cross.draw", 4.8], ["cross.up", 6.0], ["cross.hit2", 7.0], ["cross.past", 8.6], ["cross.over2", 10.6], ["cross.end", 16.1]],
	"rise": [["rise.wind", -4.8], ["rise.up", -2.2], ["rise.hit", 0.0], ["rise.past", 2.4], ["rise.over", 8.0]],
	"undertow": [["undertow.wind", -3.6], ["undertow.far", -1.4], ["undertow.hit", 0.8], ["undertow.end", 4.0]],
	"wing_1": [["wing_1.wind", -2.0], ["wing_1.hit", 0.5], ["wing_1.past", 2.8], ["wing_1.end", 6.5]],
	"wing_2": [["wing_2.wind", -2.0], ["wing_2.hit", 0.9], ["wing_2.past", 2.6], ["wing_2.over", 5.0]],
	"wing_3": [["wing_3.wind", -2.8], ["wing_3.over", -0.8], ["wing_3.hit", 0.6]],
}
## Where the shaft points at which step: ahead, up, towards us. It goes round him from one to the next, so no two of them are further apart than an arm can turn it.
const SHAFT: Dictionary = {
	"reed_1": [[-4.4, Vector3(-0.62, 0.77, -0.16)], [-3.1, Vector3(-0.24, 0.97, 0.05)], [-1.6, Vector3(0.52, 0.85, 0.06)], [0.0, Vector3(0.98, -0.07, 0.12)], [1.3, Vector3(0.94, -0.18, -0.28)], [2.7, Vector3(0.86, -0.24, -0.45)], [4.2, Vector3(0.88, -0.27, -0.40)], [6.5, Vector3(0.96, -0.27, -0.06)]],
	"reed_2": [[-4.6, Vector3(0.88, -0.22, -0.42)], [-3.2, Vector3(0.82, -0.32, -0.47)], [-2.0, Vector3(0.84, -0.36, -0.40)], [-1.0, Vector3(0.94, -0.18, -0.26)], [0.0, Vector3(0.98, 0.18, 0.0)], [1.3, Vector3(0.7, 0.71, 0.06)], [2.7, Vector3(0.08, 0.99, 0.08)], [4.4, Vector3(-0.40, 0.91, 0.02)], [7.5, Vector3(-0.62, 0.78, -0.12)]],
	"reed_3": [[-4.8, Vector3(-0.66, 0.75, 0.05)], [-3.2, Vector3(-0.98, 0.14, 0.14)], [0.0, Vector3(-0.99, 0.07, 0.1)], [6.5, Vector3(-0.98, 0.14, 0.1)]],
	"ferry": [[-10.5, Vector3(-0.97, -0.20, 0.12)], [-8.0, Vector3(-0.90, -0.42, 0.12)], [-5.3, Vector3(-0.94, -0.30, 0.16)], [-4.1, Vector3(-0.96, 0.18, 0.10)], [-3.0, Vector3(-0.60, 0.79, 0.0)], [-1.5, Vector3(0.45, 0.89, 0.0)], [0.0, Vector3(0.97, -0.24, 0.07)], [3.0, Vector3(0.99, -0.14, 0.06)], [8.0, Vector3(0.93, 0.36, 0.06)], [13.0, Vector3(0.99, -0.14, 0.06)], [16.0, Vector3(0.99, -0.14, 0.06)]],
	"cross": [[-4.4, Vector3(-0.45, 0.88, -0.10)], [-3.1, Vector3(-0.05, 0.99, 0.05)], [-1.8, Vector3(0.50, 0.86, 0.06)], [-0.9, Vector3(0.88, 0.47, 0.08)], [0.0, Vector3(0.98, -0.07, 0.10)], [1.3, Vector3(0.93, -0.32, 0.0)], [3.0, Vector3(0.93, -0.34, -0.10)], [5.0, Vector3(0.94, -0.33, -0.05)], [6.0, Vector3(0.99, -0.08, 0.02)], [7.0, Vector3(0.95, 0.30, 0.05)], [8.6, Vector3(0.74, 0.67, 0.06)], [10.4, Vector3(0.22, 0.97, 0.06)], [13.0, Vector3(-0.25, 0.96, 0.05)], [16.1, Vector3(-0.62, 0.78, -0.12)]],
	"rise": [[-7.0, Vector3(-0.97, 0.10, 0.20)], [-5.7, Vector3(-0.86, -0.38, 0.34)], [-4.4, Vector3(-0.30, -0.42, 0.86)], [-3.2, Vector3(0.52, -0.42, 0.74)], [-2.0, Vector3(0.90, -0.36, 0.25)], [-1.0, Vector3(0.98, -0.16, 0.05)], [0.0, Vector3(0.96, 0.27, 0.0)], [1.3, Vector3(0.68, 0.73, 0.04)], [2.8, Vector3(0.28, 0.96, 0.05)], [8.0, Vector3(0.22, 0.97, 0.05)]],
	"undertow": [[-4.6, Vector3(-0.93, 0.25, 0.10)], [-3.6, Vector3(-0.96, -0.22, 0.16)], [-2.6, Vector3(-0.90, -0.27, 0.34)], [-1.6, Vector3(-0.36, -0.30, 0.88)], [-0.9, Vector3(0.36, -0.30, 0.88)], [0.0, Vector3(0.95, -0.28, 0.12)], [1.8, Vector3(0.96, -0.28, 0.06)], [6.0, Vector3(0.96, -0.24, 0.02)]],
	"wing_1": [[-2.0, Vector3(-0.24, 0.97, 0.05)], [-0.9, Vector3(0.52, 0.85, 0.06)], [0.5, Vector3(0.98, -0.07, 0.12)], [1.8, Vector3(0.94, -0.20, -0.28)], [3.0, Vector3(0.86, -0.28, -0.43)], [4.4, Vector3(0.90, -0.28, -0.35)], [6.5, Vector3(0.96, -0.27, -0.06)]],
	"wing_2": [[-1.8, Vector3(0.82, -0.40, -0.42)], [-0.8, Vector3(0.82, -0.46, -0.35)], [0.1, Vector3(0.94, -0.16, -0.28)], [0.9, Vector3(0.98, 0.18, 0.0)], [2.2, Vector3(0.7, 0.71, 0.06)], [3.6, Vector3(0.08, 0.99, 0.08)], [5.2, Vector3(-0.40, 0.91, 0.02)], [7.5, Vector3(-0.62, 0.78, -0.12)]],
	"wing_3": [[-3.4, Vector3(-0.9, -0.42, 0.12)], [-2.2, Vector3(-0.98, 0.06, 0.05)], [-1.2, Vector3(-0.4, 0.92, 0.0)], [-0.3, Vector3(0.55, 0.83, 0.0)], [0.6, Vector3(0.97, -0.24, 0.07)], [4.0, Vector3(0.95, -0.3, 0.07)]],
}
const HASTE: float = 48.0                  # degrees a step
const HOME: Dictionary = {"reed_1": 8.0, "reed_2": 7.5, "reed_3": 7.0, "ferry": 16.5, "cross": 16.1, "rise": 7.0, "undertow": 7.0, "wing_1": 6.5, "wing_2": 6.0, "wing_3": 4.0}          # the step at which he takes it back onto his shoulder, if no other stroke follows
const STRIKES: Dictionary = {"reed_1": 4.0, "reed_2": 2.6, "reed_3": 3.0, "ferry": 4.5, "cross": 2.2, "rise": 3.0, "undertow": 3.4, "wing_1": 2.6, "wing_2": 1.4, "wing_3": 2.6}        # steps before the contact in which its line is drawn
const DRAWN: Dictionary = {"reed_1": 0.4, "reed_2": 3.4, "reed_3": 2.0, "ferry": 2.0, "cross": 1.2, "rise": 2.8, "undertow": 2.2, "wing_1": 0.8, "wing_2": 3.4, "wing_3": 2.0}          # and after it
const GUSTS: Dictionary = {"ferry": Vector3(-0.012, 0.0045, -0.002)}          # he comes down so fast that his scarf stays behind him: PntFrogSolve.gust
const SECOND: Vector3 = Vector3(5.0, 7.0, 9.4)      # the second stroke of "cross": its line begins, it hits, its line ends
const ERASER: Array[String] = ["reed_3"]   # here the other end of the pencil strikes

const CRASHES: Array[String] = ["ferry"]   # and here its point comes down onto the floor: PntFrogSolve.strikes

static var _of: PackedInt32Array = []      # which part of him each number of a pose belongs to
const PARTS: Array[String] = ["feet", "hips", "chest", "arms", "head", "shaft"]


static func has(name: String) -> bool:
	return STROKES.has(name)


static func _parts() -> void:
	_of.resize(PntPose.size)
	_of.fill(3)
	for word: String in PntPose.WORDS:
		var part := 3
		if word in ["foot_r", "foot_l", "open"]: part = 0
		elif word in ["hips", "yaw", "lean", "bow", "side"]: part = 1
		elif word in ["twist", "bend", "crunch", "tip"]: part = 2
		elif word in ["look", "nod", "tilt"]: part = 4
		elif word in ["aim", "deep", "flat", "long", "press"]: part = 5
		for i in int(PntPose.WORDS[word][0]):
			_of[int(PntPose.at[word]) + i] = part


## Which of PARTS a number of a pose belongs to.
static func part_of(i: int) -> int:
	if _of.is_empty():
		_parts()
	return _of[i]


## His pose at a step of the stroke. from: the pose he comes out of, at the step -startup, and way: where the pencil pointed then.
static func pose(moves: PntMoves, name: String, step: float, from: PackedFloat32Array, startup: float, way: Vector3) -> PackedFloat32Array:
	if _of.is_empty():
		_parts()
	var when: Array[float] = [-startup]
	var what: Array[PackedFloat32Array] = [from]
	for one: Array in STROKES[name]:
		var p := moves.get_pose(one[0])
		for i: int in [PntPose.YAW, PntPose.LOOK]:
			p[i] += roundf((what[-1][i] - p[i]) / 360.0) * 360.0
		when.append(maxf(one[1], when[-1] + 0.6))
		what.append(p)
	var n := when.size()
	var out := PackedFloat32Array()
	out.resize(PntPose.size)
	for part in PARTS.size():
		var lead: float = LEADS[PARTS[part]]
		var t := PackedFloat32Array([when[0]])
		for k in range(1, n):
			t.append(maxf(when[k] - lead, t[k - 1] + 0.5))
		var i := 0
		while i < n - 2 and step >= t[i + 1]:
			i += 1
		var long := t[i + 1] - t[i]
		var u := clampf((step - t[i]) / long, 0.0, 1.0)
		var u2 := u * u
		var u3 := u2 * u
		for k in PntPose.size:
			if _of[k] != part:
				continue
			var a := what[i][k]
			var b := what[i + 1][k]
			var ma := _steep(what, t, i, k) * long
			var mb := _steep(what, t, i + 1, k) * long
			out[k] = a * (2.0 * u3 - 3.0 * u2 + 1.0) + ma * (u3 - 2.0 * u2 + u) + b * (3.0 * u2 - 2.0 * u3) + mb * (u3 - u2)
	var a := PntPose.aim_of(shaft(name, step, startup, way))
	out[PntPose.AIM] = a.x
	out[PntPose.DEEP] = a.y
	out[PntPose.PRESS] = 0.0
	return out


## Where the shaft points at a step.
static func shaft(name: String, step: float, startup: float, way: Vector3) -> Vector3:
	var rows: Array = [[-startup, way]]
	for one: Array in SHAFT[name]:
		if one[0] > -startup + 0.4:
			rows.append(one)
	# he may come from anywhere: a place that he can't reach in time he leaves out, as long as the next one is easier
	while rows.size() > 3 and rows[2][0] < 0.5 and _haste(rows[0], rows[1]) > maxf(HASTE, _haste(rows[0], rows[2])):
		rows.remove_at(1)
	return PntFrogRun.line(rows, step, false).normalized()


static func _haste(a: Array, b: Array) -> float:
	return rad_to_deg((a[1] as Vector3).angle_to(b[1])) / (float(b[0]) - float(a[0]))


## The pose he shows at a step: its face is his.
static func shows(name: String, step: float) -> String:
	var out: String = STROKES[name][0][0]
	for i in range(1, (STROKES[name] as Array).size()):
		if step >= lerpf(STROKES[name][i - 1][1], STROKES[name][i][1], 0.6):
			out = STROKES[name][i][0]
	return out


## How quickly a number changes at a drawn pose: nothing where it turns back, so it never goes past what was drawn.
static func _steep(what: Array[PackedFloat32Array], t: PackedFloat32Array, i: int, k: int) -> float:
	if i == 0 or i == what.size() - 1:
		return 0.0
	var a := (what[i][k] - what[i - 1][k]) / (t[i] - t[i - 1])
	var b := (what[i + 1][k] - what[i][k]) / (t[i + 1] - t[i])
	if a * b <= 0.0:
		return 0.0
	return 2.0 * a * b / (a + b)
