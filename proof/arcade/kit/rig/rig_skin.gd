class_name RigSkin
extends RefCounted
## Makes the body of a look: torso, arms, hands, legs, feet and the clothes on them. The head is made by RigHead, loose cloth by RigDress.
## Tables are in metres of the reference body; bones and look scale them.

const B := preload("res://kit/rig/rig_bones.gd")
const SIDES: int = 28
const TUCK: float = 0.030            ## metres the ribs of a shirt draw in under a cape
## Torso from the crotch to the skull: height, half width, front, back
const TORSO: Array = [
	[0.845, 0.060, 0.050, 0.060], [0.865, 0.118, 0.080, 0.100], [0.90, 0.158, 0.098, 0.128], [0.94, 0.168, 0.102, 0.134],
	[0.98, 0.163, 0.101, 0.122], [1.02, 0.151, 0.098, 0.103], [1.06, 0.141, 0.096, 0.092], [1.10, 0.138, 0.097, 0.090],
	[1.15, 0.144, 0.102, 0.096], [1.20, 0.154, 0.110, 0.106], [1.25, 0.165, 0.121, 0.116], [1.30, 0.174, 0.130, 0.124],
	[1.35, 0.178, 0.125, 0.127], [1.39, 0.180, 0.108, 0.122], [1.42, 0.172, 0.088, 0.106], [1.445, 0.142, 0.070, 0.088],
	[1.465, 0.098, 0.060, 0.074], [1.49, 0.061, 0.055, 0.061], [1.53, 0.057, 0.056, 0.058], [1.575, 0.055, 0.056, 0.057], [1.605, 0.046, 0.040, 0.050],
]
## Arm from inside the shoulder to the wrist: way, half width (in the plane of the arms), front, back
const ARM: Array = [
	[-0.075, 0.026, 0.036, 0.040], [-0.050, 0.041, 0.052, 0.054], [-0.020, 0.054, 0.063, 0.063], [0.015, 0.061, 0.066, 0.065], [0.050, 0.061, 0.062, 0.061],
	[0.090, 0.055, 0.056, 0.058], [0.130, 0.049, 0.056, 0.056], [0.175, 0.047, 0.055, 0.053], [0.215, 0.044, 0.048, 0.047], [0.250, 0.041, 0.042, 0.043],
	[0.272, 0.041, 0.041, 0.044], [0.292, 0.042, 0.042, 0.044], [0.315, 0.045, 0.044, 0.043], [0.345, 0.049, 0.046, 0.044], [0.385, 0.047, 0.043, 0.042],
	[0.435, 0.040, 0.036, 0.036], [0.490, 0.032, 0.030, 0.030], [0.525, 0.027, 0.030, 0.030], [0.550, 0.025, 0.031, 0.031],
]
## Leg from inside the hip to the ankle
const LEG: Array = [
	[-0.060, 0.050, 0.055, 0.060], [-0.030, 0.074, 0.078, 0.088], [0.010, 0.087, 0.092, 0.104], [0.060, 0.091, 0.097, 0.104], [0.120, 0.089, 0.096, 0.095],
	[0.190, 0.082, 0.089, 0.083], [0.260, 0.073, 0.079, 0.072], [0.330, 0.064, 0.069, 0.062], [0.385, 0.058, 0.062, 0.056], [0.412, 0.056, 0.062, 0.053],
	[0.435, 0.056, 0.061, 0.053], [0.460, 0.055, 0.056, 0.055], [0.500, 0.054, 0.049, 0.064], [0.550, 0.056, 0.047, 0.074], [0.610, 0.053, 0.044, 0.070],
	[0.680, 0.043, 0.039, 0.053], [0.750, 0.035, 0.035, 0.039], [0.810, 0.034, 0.036, 0.036], [0.845, 0.036, 0.039, 0.040],
]
const SHOE: Array = [
	[0.074, 0.020, 0.050], [0.062, 0.035, 0.072], [0.035, 0.041, 0.100], [0.000, 0.042, 0.118], [-0.030, 0.043, 0.106], [-0.070, 0.046, 0.083],
	[-0.105, 0.051, 0.068], [-0.130, 0.052, 0.061], [-0.160, 0.048, 0.054], [-0.185, 0.038, 0.046], [-0.206, 0.020, 0.034],
]

var look: Dictionary
var bones: RigBones
var mesh := RigMesh.new()
var bulk: float
var limb: float


static func build(a_look: Dictionary, a_bones: RigBones) -> RigMesh:
	var s := RigSkin.new()
	s.look = a_look
	s.bones = a_bones
	s.bulk = a_look.get("bulk", 1.0)
	s.limb = a_look.get("limb", s.bulk)
	s._torso()
	s.mesh.mark("torso", 0)
	for side: float in [-1.0, 1.0]:
		var from: int = s.mesh.index.size()
		s._arm(side)
		s.mesh.mark("arm", from)
		s._hand(side)
		from = s.mesh.index.size()
		s._leg(side)
		s.mesh.mark("leg", from)
		s._foot(side)
	RigHead.build(s)
	RigDress.build(s)
	return s.mesh


func col(key: String, or_else: Color = Color(0.5, 0.5, 0.5)) -> Color:
	return look.get(key, or_else)


## Height on the reference body -> height on this body.
func up(y: float) -> float:
	return bones.hip_y * y / B.HIP_Y if y < B.HIP_Y else bones.hip_y + (y - B.HIP_Y) * bones.torso


## Half width, front and back of the torso at a reference height, with the build of this look and `loose` metres of cloth.
func girth(y: float, loose: float = 0.0) -> Vector3:
	var i: int = 0
	while i < TORSO.size() - 2 and y > TORSO[i + 1][0]:
		i += 1
	var k: float = clampf((y - TORSO[i][0]) / (TORSO[i + 1][0] - TORSO[i][0]), 0.0, 1.0)
	var g := Vector3(lerpf(TORSO[i][1], TORSO[i + 1][1], k), lerpf(TORSO[i][2], TORSO[i + 1][2], k), lerpf(TORSO[i][3], TORSO[i + 1][3], k))
	var chest: float = smoothstep(1.08, 1.30, y) * (1.0 - smoothstep(1.43, 1.50, y))
	var waist: float = exp(-pow((y - 1.08) / 0.07, 2.0))
	var pelvis: float = 1.0 - smoothstep(0.95, 1.05, y)
	var neck: float = smoothstep(1.43, 1.48, y)
	var belly: float = look.get("belly", 0.0)
	g.x *= 1.0 + chest * ((float(look.get("shoulders", 1.0)) - 1.0) * 0.8 + (bulk - 1.0) * 0.35) + waist * (float(look.get("waist", 1.0)) - 1.0) \
		+ pelvis * (float(look.get("hips", 1.0)) - 1.0) + neck * (float(look.get("neck_wide", 1.0)) - 1.0)
	var deep: float = 1.0 + chest * (bulk - 1.0) * 0.7 + waist * (float(look.get("waist", 1.0)) - 1.0) * 0.6 + neck * (float(look.get("neck_wide", 1.0)) - 1.0)
	g.y *= deep
	g.z *= deep
	var round_belly: float = exp(-pow((y - 1.07) / 0.115, 2.0))
	g += Vector3(0.055, 0.115, 0.03) * belly * round_belly
	return (g + Vector3.ONE * loose) * bones.size


## Extra shape of the chest and back, metres outwards.
func form(a: float, y: float) -> float:
	var front: float = sin(a)
	var x: float = cos(a)
	var out: float = 0.0
	var bust: float = look.get("bust", 0.0)
	if front > 0.0:
		var pec: float = exp(-pow((absf(x) - 0.52) / 0.30, 2.0) - pow((y - 1.315) / 0.042, 2.0))
		out += pec * (0.012 * bulk * (1.0 - bust) + 0.050 * bust)
		out -= exp(-pow(x / 0.10, 2.0) - pow((y - 1.31) / 0.06, 2.0)) * (0.006 + 0.012 * bust)
		out += exp(-pow((y - 1.40) / 0.012, 2.0) - pow((absf(x) - 0.45) / 0.3, 2.0)) * 0.005
	else:
		out += exp(-pow((absf(x) - 0.55) / 0.25, 2.0) - pow((y - 1.33) / 0.06, 2.0)) * 0.010 * bulk
		out -= exp(-pow(x / 0.12, 2.0)) * 0.008 * smoothstep(1.0, 1.1, y) * (1.0 - smoothstep(1.38, 1.45, y))
		out += exp(-pow((absf(x) - 0.45) / 0.3, 2.0) - pow((y - 0.93) / 0.05, 2.0)) * 0.016
	return out * bones.size


## A place on the skin or cloth of the torso: angle (0 = right side, 90 degrees = front) and reference height.
func on_torso(a: float, y: float, loose: float = 0.0) -> Vector3:
	var g: Vector3 = girth(y, loose)
	var o: float = form(a, y)
	var c: float = cos(a)
	var n: float = sin(a)
	var box: float = _corner(y)
	var k: float = pow(pow(absf(c), box) + pow(absf(n), box), -1.0 / box)
	return Vector3(c * (g.x * k + o), up(y), lean(y) - n * ((g.y if n > 0.0 else g.z) * k + o))


## How square the torso is at a height (see RigMesh.Ring.box).
static func _corner(y: float) -> float:
	return 2.25 if y > 0.88 and y < 1.42 else 2.0


func lean(y: float) -> float:
	return (0.012 * smoothstep(1.15, 1.45, y) + 0.010 * (1.0 - smoothstep(0.90, 1.02, y)) - 0.010 * smoothstep(1.50, 1.575, y)) * bones.size


## Bone weights of a place on the torso.
func torso_weights(p: Vector3) -> Array:
	var y: float = p.y / bones.hip_y * B.HIP_Y if p.y < bones.hip_y else B.HIP_Y + (p.y - bones.hip_y) / bones.torso
	var w: Array = RigMesh.along(y, [B.HIPS, B.SPINE, B.CHEST, B.NECK, B.HEAD], [1.05, 1.20, 1.465, 1.565], [0.055, 0.065, 0.028, 0.02])
	var x: float = absf(p.x) / bones.size
	var left: bool = p.x < 0.0
	if y > 1.22 and y < 1.47:
		var k: float = smoothstep(0.07, 0.175 * float(look.get("shoulders", 1.0)), x) * smoothstep(1.22, 1.36, y)
		if k > 0.01:
			var arm: float = k * 0.22
			var clav: float = k * 0.50
			return [PackedInt32Array([w[0][0], w[0][1], B.CLAV_L if left else B.CLAV_R, B.UARM_L if left else B.UARM_R]),
				PackedFloat32Array([w[1][0] * (1.0 - arm - clav), w[1][1] * (1.0 - arm - clav), clav, arm])]
	elif y < 0.98:
		# cloth stretches with the thigh, the hip plate of a machine does not
		var k: float = (1.0 - smoothstep(0.86, 0.98, y)) * smoothstep(0.0, 0.07, x) * (0.0 if look.get("machine", false) else 0.62)
		return [PackedInt32Array([B.HIPS, B.THIGH_L if left else B.THIGH_R, 0, 0]), PackedFloat32Array([1.0 - k, k, 0, 0])]
	return w


## Half the open angle of a jacket at a height: the lapels lie on this line.
func vee_angle(y: float) -> float:
	return asin(clampf((y - 1.44 + float(look.get("vee", 0.0))) * 2.1, 0.0, 0.7))


func _torso() -> void:
	var top: String = look.get("top", "shirt")
	var skin: Color = col("skin")
	var cloth: Color = col("top_color")
	var pants: Color = col("legs_color")
	var loose: float = look.get("loose", 0.0) if top != "none" else 0.0
	var waist: float = look.get("waist_y", 1.02)          # where trousers end and the top begins
	var hem: float = look.get("hem", waist)               # a short top leaves the belly free above the waist
	var neckline: float = look.get("neckline", 1.45)
	var vee: float = look.get("vee", 0.0)                 # depth of an open front, metres
	var rows: Array = TORSO.duplicate()
	# sharp borders: the same height twice with two colours
	var cuts: Array[float] = [waist]
	if top != "none":
		cuts.append(neckline)
		if hem > waist + 0.01:
			cuts.append(hem)
	var rings: Array[RigMesh.Ring] = []
	var heights: Array[float] = []
	var ys: Array[float] = []
	for r: Array in rows:
		var free: bool = true
		for c: float in cuts:
			free = free and absf(r[0] - c) > 0.012
		if free:
			ys.append(r[0])
	ys.append_array(cuts)
	ys.sort()
	for y: float in ys:
		var twice: bool = y in cuts
		for part: int in (2 if twice else 1):
			var mid: float = y + (0.001 if part == 1 else -0.001) if twice else y
			var c: Color = pants
			var l: float = 0.006
			if mid > waist:
				c = skin
				l = 0.0
				if top != "none" and mid > hem and mid < neckline:
					c = cloth
					l = loose + 0.004
			var g: Vector3 = girth(y, l)
			var ring: RigMesh.Ring = RigMesh.ring(Vector3(0, up(y), lean(y)), g.x, g.y, g.z, c, _corner(y))
			rings.append(ring)
			heights.append(y)
	var cape: float = look.get("cape", 0.0)
	var push := func(a: float, n: int, _p: Vector3) -> float:
		# a shirt under a cape draws in, most at the ribs, so that a raised arm does not pull the cape through it
		var under: float = smoothstep(1.465 - cape - 0.03, 1.465 - cape + 0.06, heights[n]) * (1.0 - smoothstep(1.42, 1.465, heights[n])) if cape > 0.0 else 0.0
		return form(a, heights[n]) - under * (0.010 + TUCK * pow(cos(a), 2.0)) * bones.size
	var paint := func(a: float, n: int, p: Vector3, c: Color) -> Color:
		var y: float = heights[n]
		if c == cloth and top != "none":
			if vee > 0.0 and y > 1.44 - vee and absf(a - PI / 2.0) < vee_angle(y):
				return skin
		return c
	mesh.tube(rings, SIDES, true, false, push, paint, func(p: Vector3, _r: RigMesh.Ring) -> Array: return torso_weights(p))


## A flat band over the torso through [angle, reference height] points: collar, strap, lapel. Every point of its width lies on the body.
func band(corners: Array, half: float, thick: float, color: Color, loose: float = 0.0, fine: int = 3) -> void:
	const ACROSS: Array[Vector2] = [Vector2(-1.0, -0.4), Vector2(-0.92, 0.8), Vector2(-0.45, 1.0), Vector2(0.0, 1.0), Vector2(0.45, 1.0), Vector2(0.92, 0.8), Vector2(1.0, -0.4)]   ## place in the width, share of the thickness
	var points: Array[Vector2] = []
	for i in corners.size() - 1:
		for n in fine:
			points.append(Vector2(corners[i][0], corners[i][1]).lerp(Vector2(corners[i + 1][0], corners[i + 1][1]), float(n) / fine))
	points.append(Vector2(corners[-1][0], corners[-1][1]))
	var first: int = mesh.verts.size()
	var row: int = ACROSS.size()
	for i in points.size():
		var q: Vector2 = points[i]
		# metres on the body for one step of angle and of height, here
		var scale := Vector2((on_torso(q.x + 0.02, q.y) - on_torso(q.x - 0.02, q.y)).length() / 0.04, (on_torso(q.x, q.y + 0.004) - on_torso(q.x, q.y - 0.004)).length() / 0.008)
		var way: Vector2 = ((points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]) * scale).normalized()
		var wide: Vector2 = Vector2(-way.y, way.x) * half * bones.size / scale
		for x: Vector2 in ACROSS:
			var at: Vector2 = q + wide * x.x
			var end: bool = i == 0 or i == points.size() - 1
			var p: Vector3 = on_torso(at.x, at.y, loose + thick * (minf(x.y, 0.2) if end else x.y))
			var w: Array = torso_weights(p)
			mesh.vertex(p, color, w[0], w[1], 0.0, 0.7 if x.y < 0.0 else 1.0, Vector2(x.x, float(i)))
	for i in points.size() - 1:
		for n in row - 1:
			var a0: int = first + i * row + n
			mesh.tri(a0, a0 + 1, a0 + row)
			mesh.tri(a0 + 1, a0 + row + 1, a0 + row)


func _limb_ring(table: Array, s: float, fat: float, loose: float) -> Vector3:
	var i: int = 0
	while i < table.size() - 2 and s > table[i + 1][0]:
		i += 1
	var k: float = clampf((s - table[i][0]) / (table[i + 1][0] - table[i][0]), 0.0, 1.0)
	return (Vector3(lerpf(table[i][1], table[i + 1][1], k), lerpf(table[i][2], table[i + 1][2], k), lerpf(table[i][3], table[i + 1][3], k)) * fat + Vector3.ONE * loose) * bones.size


## A tube along a limb between two ways, in one colour; `loose` may grow from the first to the last ring.
func sleeve(table: Array, from: Vector3, dir: Vector3, chain: Array, joints: Array, soft: Array, scale: float, a: float, b: float, fat: float, loose_a: float, loose_b: float, color: Color, sides: int = 14, cuff: float = 0.0, folds: float = 0.0) -> void:
	var ways: Array[float] = [a]
	for r: Array in table:
		if r[0] > a + 0.008 and r[0] < b - 0.008:
			ways.append(r[0])
	ways.append(b)
	var side: Vector3 = Vector3.RIGHT if absf(dir.x) < 0.1 else dir.cross(Vector3.FORWARD).normalized()
	var rings: Array[RigMesh.Ring] = []
	var add := func(s: float, extra: float, shade: float) -> void:
		var k: float = (s - a) / (b - a)
		var g: Vector3 = _limb_ring(table, s, fat, lerpf(loose_a, loose_b, k * k) + extra)
		var r: RigMesh.Ring = RigMesh.ring(from + dir * s * scale, g.x, g.y, g.z, color)
		r.side = side
		r.front = Vector3.FORWARD
		r.shade = shade
		var w: Array = RigMesh.along(s, chain, joints, soft)
		r.bones = w[0]
		r.weights = w[1]
		rings.append(r)
	for n in ways.size():
		add.call(ways[n], folds * (0.5 if n % 2 == 0 else -0.5) * smoothstep(0.1, 0.4, float(n) / ways.size()), 1.0)
	if cuff > 0.0:                                     # a rolled edge, then back inside: cloth with thickness
		add.call(b, cuff, 1.0)
		add.call(b + 0.012, cuff, 0.8)
	if cuff > 0.0 or loose_b > 0.004:
		add.call(b + 0.012 if cuff > 0.0 else b, -maxf(loose_b, 0.004), 0.35)
	mesh.tube(rings, sides, false, false)


func arm_ring(way: float, off: float) -> Vector3:
	return _limb_ring(ARM, way, limb, off)


func leg_ring(way: float, off: float) -> Vector3:
	return _limb_ring(LEG, way, _leg_fat(), off)


func _leg_fat() -> float:
	return 1.0 + (limb - 1.0) * 0.75


## How far trousers or a boot stand off the leg at a place, metres.
func leg_cloth(way: float) -> float:
	var end: float = look.get("trouser", 0.80)
	var out: float = 0.0
	if way < end + 0.012:
		out = lerpf(0.006, float(look.get("trouser_loose", 0.012)), pow(clampf((way + 0.06) / (end + 0.06), 0.0, 1.0), 2.0))
	if way > 0.833 - float(look.get("boot", 0.0)) and look.has("boot"):
		out = maxf(out, float(look.get("boot_loose", 0.012)) + 0.005)
	return out


func arm_part(side: float, a: float, b: float, loose_a: float, loose_b: float, color: Color, cuff: float = 0.0, folds: float = 0.0) -> void:
	var c: int = B.CLAV_L if side < 0.0 else B.CLAV_R
	sleeve(ARM, bones.rest[c + 1], B.arm_dir(side), [c, c + 1, c + 2, c + 3], [-0.005, B.UPPER_ARM, 0.545], [0.055, 0.045, 0.02], bones.arm, a, b, limb, loose_a, loose_b, color, 14, cuff, folds)


func leg_part(side: float, a: float, b: float, loose_a: float, loose_b: float, color: Color, cuff: float = 0.0, folds: float = 0.0) -> void:
	var t: int = B.THIGH_L if side < 0.0 else B.THIGH_R
	sleeve(LEG, bones.rest[t], Vector3.DOWN, [B.HIPS, t, t + 1, t + 2], [0.0, B.THIGH, 0.84], [0.06, 0.055, 0.02], bones.leg, a, b, _leg_fat(), loose_a, loose_b, color, 16, cuff, folds)


func _arm(side: float) -> void:
	var skin: Color = col("skin")
	var end: float = look.get("sleeve", 0.0)             # where the sleeve ends, metres from the shoulder; 0 = none
	var loose: float = look.get("sleeve_loose", 0.012)
	if end > 0.0:
		arm_part(side, -0.075, end, 0.008, loose, col("sleeve_color", col("top_color")), look.get("cuff", 0.006), look.get("folds", 0.004))
	if end < 0.53:
		arm_part(side, -0.075 if end <= 0.0 else end - 0.05, 0.540, 0.0, 0.0, skin)
	var wrap: Array = look.get("wrap", [])                # [from, to, colour, thickness]
	if not wrap.is_empty():
		arm_part(side, wrap[0], wrap[1], wrap[3], wrap[3], wrap[2], 0.0, 0.004)


func _leg(side: float) -> void:
	var end: float = look.get("trouser", 0.80)
	var loose: float = look.get("trouser_loose", 0.012)
	leg_part(side, -0.06, end, 0.006, loose, col("legs_color"), look.get("trouser_cuff", 0.0), look.get("trouser_folds", 0.003))
	if end < 0.80:
		leg_part(side, end - 0.05, 0.85, 0.0, 0.0, col("skin"))
	var boot: float = look.get("boot", 0.0)               # height of the boot shaft above the ankle, metres
	if boot > 0.0:
		leg_part(side, 0.845 - boot, 0.85, look.get("boot_loose", 0.012), 0.008, col("shoe_color"), 0.0)
		leg_part(side, 0.845 - boot - 0.012, 0.845 - boot + 0.022, float(look.get("boot_loose", 0.012)) + 0.005, float(look.get("boot_loose", 0.012)) + 0.005, col("shoe_trim", col("shoe_color").lightened(0.15)), 0.0)


func _foot(side: float) -> void:
	var f: int = B.FOOT_L if side < 0.0 else B.FOOT_R
	var at: Vector3 = bones.rest[f]
	var k: float = bones.foot
	var bare: bool = look.get("shoes", "shoe") == "bare"
	var color: Color = col("skin") if bare else col("shoe_color")
	var big: float = look.get("shoe_big", 1.0) * (0.93 if bare else 1.0)
	var uppers: Array[RigMesh.Ring] = []
	var soles: Array[RigMesh.Ring] = []
	for r: Array in SHOE:
		var h: float = r[2] * k * (big if r[2] < 0.1 else 1.0)
		var place := Vector3(at.x, h * 0.42, at.z + r[0] * k * big)
		var u: RigMesh.Ring = RigMesh.ring(place, r[1] * k * big, h * 0.58, h * 0.42, color, 2.5)
		var s: RigMesh.Ring = RigMesh.ring(Vector3(place.x, 0.011 * k, at.z + r[0] * 1.03 * k * big), (r[1] + 0.004) * k * big, 0.013 * k, 0.011 * k, col("sole_color", Color(0.12, 0.11, 0.11)), 4.0)
		for ring: RigMesh.Ring in [u, s]:
			ring.front = Vector3.UP
			var toe: float = smoothstep(-0.105, -0.145, r[0] * big)
			ring.bones = PackedInt32Array([f, f + 1, 0, 0])
			ring.weights = PackedFloat32Array([1.0 - toe, toe, 0, 0])
		uppers.append(u)
		soles.append(s)
	mesh.tube(uppers, 12, true, true)
	if bare:
		for i in 5:                                         # toes
			var x: float = side * (-0.030 + 0.0155 * i)
			mesh.ball(Vector3(at.x + x * k, 0.012 * k, at.z - (0.186 - absf(i - 0.5) * 0.009) * k), Vector3(0.010 if i > 0 else 0.013, 0.011, 0.022) * k, color, f + 1, 6, 4)
	else:
		mesh.tube(soles, 12, true, true)


func _hand(side: float) -> void:
	var h: int = B.HAND_L if side < 0.0 else B.HAND_R
	var k: float = bones.hand * float(look.get("fist", 1.08))
	var d: Vector3 = B.arm_dir(side)
	var palm: Vector3 = Vector3(-side * cos(deg_to_rad(B.ARM_REST_DEG)), -sin(deg_to_rad(B.ARM_REST_DEG)), 0)
	var thumb_way := Vector3.FORWARD
	var at: Vector3 = bones.rest[h]
	var skin: Color = col("skin")
	var glove: Color = col("glove_color", skin)
	var fingers: Color = col("finger_color", glove)
	var fat: float = look.get("glove_fat", 1.0)
	var rings: Array[RigMesh.Ring] = []
	for r: Array in [[-0.012, 0.031, 0.024], [0.008, 0.032, 0.021], [0.030, 0.040, 0.021], [0.055, 0.044, 0.020], [0.080, 0.043, 0.017], [0.096, 0.038, 0.011]]:
		var ring: RigMesh.Ring = RigMesh.ring(at + d * r[0] * k, r[1] * k * fat, r[2] * k * fat, r[2] * k * fat, glove, 2.8)
		ring.side = thumb_way
		ring.front = palm
		ring.bones = PackedInt32Array([h, 0, 0, 0])
		rings.append(ring)
	mesh.tube(rings, 10, true, true)
	var f: Vector3 = bones.rest[h + 1]
	for i in 4:
		var off: float = (0.0315 - 0.0208 * i) * k
		var long: float = [0.078, 0.086, 0.081, 0.066][i] * k
		var fr: Array[RigMesh.Ring] = []
		for r: Array in [[-0.10, 0.0112], [0.22, 0.0115], [0.46, 0.0108], [0.56, 0.0108], [0.80, 0.0098], [1.0, 0.0055]]:
			var ring: RigMesh.Ring = RigMesh.ring(f + thumb_way * off + d * long * r[0], r[1] * k * fat, r[1] * k * fat, r[1] * k * fat, fingers, 2.4)
			ring.side = thumb_way
			ring.front = palm
			var t: float = smoothstep(0.40, 0.60, r[0])
			ring.bones = PackedInt32Array([h + 1, h + 2, 0, 0])
			ring.weights = PackedFloat32Array([1.0 - t, t, 0, 0])
			fr.append(ring)
		mesh.tube(fr, 6, false, true)
	var td: Vector3 = (d * 0.80 + thumb_way * 0.55 + palm * 0.12).normalized()
	var tr: Array[RigMesh.Ring] = []
	for r: Array in [[-0.018, 0.014], [0.008, 0.0155], [0.032, 0.0125], [0.052, 0.0118], [0.066, 0.006]]:
		var ring: RigMesh.Ring = RigMesh.ring(bones.rest[h + 3] + td * r[0] * k, r[1] * k * fat, r[1] * k * fat, r[1] * k * fat, fingers, 2.2)
		ring.side = td.cross(palm).normalized()
		ring.front = palm
		ring.bones = PackedInt32Array([h + 3, 0, 0, 0])
		tr.append(ring)
	mesh.tube(tr, 6, true, true)
