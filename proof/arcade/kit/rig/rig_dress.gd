class_name RigDress
extends RefCounted
## Clothes that lie on the body or hang from it: lapels, belts, coat tails, scarf, capelet, armour plates.

const B := preload("res://kit/rig/rig_bones.gd")
const COAT_TOP: float = 1.045        ## reference height of the upper edge of a coat, under the belt

var s: RigSkin
var look: Dictionary
var m: RigMesh
var k: float


static func build(skin: RigSkin) -> void:
	var d := RigDress.new()
	d.s = skin
	d.look = skin.look
	d.m = skin.mesh
	d.k = skin.bones.size
	for part: Array in [["front", d._front], ["belt", d._belt], ["scarf", d._scarf], ["cape", d._cape], ["plates", d._plates], ["breast", d._breast], ["caps", d._caps], ["coat", d._coat]]:
		var from: int = d.m.index.size()
		(part[1] as Callable).call()
		d.m.mark(part[0], from)
	for c: RigTails.Chain in RigTails.plan(skin.look, skin.bones):
		if c.name.begins_with("belt"):
			d._ribbon(c, 0.021, d.s.col("belt_color"))
		elif c.name.begins_with("scarf"):
			d._ribbon(c, 0.048, d.s.col("scarf_color"))
		elif c.name == "hair":
			d._hair(c)


## Open front with a collar band, crossed front, or straps.
func _front() -> void:
	var trim: Color = s.col("top_trim", s.col("top_color").darkened(0.25))
	var loose: float = float(look.get("loose", 0.0)) + 0.010
	var vee: float = look.get("vee", 0.0)
	var top: String = look.get("top", "shirt")
	if vee > 0.0:
		var waist: float = float(look.get("waist_y", 1.02)) + 0.015
		for side: float in [-1.0, 1.0]:
			var pts: Array = [[PI / 2.0 - side * 3.22, 1.475], [PI / 2.0 - side * 2.07, 1.468], [PI / 2.0 - side * 1.32, 1.452]]
			var low: float = 1.44 - vee
			for i in 7:
				var y: float = lerpf(1.42, low, i / 6.0)
				pts.append([PI / 2.0 - side * (s.vee_angle(y) + 0.02), y])
			if low > waist + 0.03:
				pts.append([PI / 2.0 + side * 0.10, lerpf(low, waist, 0.5)])
				pts.append([PI / 2.0 + side * 0.22, waist])
			s.band(pts, 0.019 * float(look.get("collar", 1.0)), 0.0055, trim, loose + (0.003 if side > 0.0 else 0.0))
	elif top == "shirt" or top == "hoodie":
		var pts: Array = []
		for i in 17:
			pts.append([TAU * i / 16.0, float(look.get("neckline", 1.45)) - 0.014 * sin(TAU * i / 16.0) + 0.002])
		s.band(pts, 0.012 if top == "shirt" else 0.030, 0.007 if top == "shirt" else 0.012, trim, float(look.get("loose", 0.0)) + 0.004)
	if top == "tank":                                         # straps over the shoulders
		var high: float = float(look.get("neckline", 1.40)) - 0.012
		for side: float in [-1.0, 1.0]:
			s.band([[PI / 2.0 - side * 0.62, high], [PI / 2.0 - side * 0.66, 1.415], [PI / 2.0 - side * 1.05, 1.450], [PI / 2.0 - side * 1.9, 1.455], [PI / 2.0 - side * 2.45, 1.42], [PI / 2.0 - side * 2.55, high]], 0.021, 0.004, s.col("top_color"), 0.004)
	if top == "hoodie":                                       # the hood lies on the back, a pocket and two cords in front
		m.ball(s.on_torso(-PI / 2.0, 1.415, 0.020), Vector3(0.105, 0.062, 0.052) * k, s.col("top_color").darkened(0.08), B.CHEST, 12, 7, 0.0, Basis(Vector3.RIGHT, -0.35))
		for side: float in [-1.0, 1.0]:
			s.band([[PI / 2.0 - side * 0.32, 1.43], [PI / 2.0 - side * 0.30, 1.38], [PI / 2.0 - side * 0.30, 1.32]], 0.0045, 0.0045, Color(0.92, 0.90, 0.85), loose + 0.004)
		s.band([[PI / 2.0 - 0.55, 1.13], [PI / 2.0, 1.13], [PI / 2.0 + 0.55, 1.13]], 0.045, 0.010, s.col("top_color").darkened(0.12), loose)
	if look.has("sash"):                                      # one strap across the chest
		s.band([[-0.45, 1.36], [0.35, 1.42], [0.95, 1.36], [1.45, 1.26], [2.1, 1.15], [2.8, 1.07]], 0.022, 0.006, look["sash"], loose)
		s.band([[-0.45, 1.36], [-1.1, 1.32], [-1.7, 1.22], [-2.3, 1.13], [-3.3, 1.07]], 0.022, 0.006, look["sash"], loose)


func _belt() -> void:
	if not look.has("belt_color"):
		return
	var high: float = look.get("belt_high", 0.021)
	var color: Color = look["belt_color"]
	var coat: bool = look.get("coat", 0.0) > 0.0
	var y: float = float(look.get("waist_y", 1.02)) + 0.012
	if coat:                                                  # it covers the upper edge of the coat
		y = maxf(y, COAT_TOP + 0.004 - high)
	var body: float = float(look.get("loose", 0.0)) + 0.005
	var off: float = body + (0.014 if coat else 0.001)
	var low: float = off + (0.014 if coat else 0.002)         # the coat already opens under the belt
	_hull([[y - high, 0.0, color.darkened(0.5)], [y - high, low + 0.006, color], [y - high * 0.75, low + 0.010, color], [y, (low + off) / 2.0 + 0.011, color], [y + high * 0.75, off + 0.010, color], [y + high, off + 0.005, color], [y + high + 0.005, body - 0.003, color.darkened(0.3)]], 2.25, 0.0)
	var p: Vector3 = s.on_torso(PI / 2.0, y, off + 0.009)
	if look.get("belt_ends", 0.0) > 0.0:
		m.ball(p, Vector3(0.030, 0.021, 0.020) * k, (look["belt_color"] as Color).lightened(0.05), B.HIPS, 8, 5)
	elif look.has("buckle"):
		m.box(p, Vector3(0.036, high / k * 1.15 * k, 0.010) * Vector3(k, 1, k), look["buckle"], B.HIPS)


## A flat band of cloth along a chain.
func _ribbon(c: RigTails.Chain, half: float, color: Color) -> void:
	var rings: Array[RigMesh.Ring] = []
	var n: int = c.points.size() - 1
	for i in n * 3 + 1:
		var x: float = i / 3.0
		var j: int = mini(int(x), n - 1)
		var r: RigMesh.Ring = RigMesh.ring(c.points[j].lerp(c.points[j + 1], x - j), half * k * (0.75 + 0.25 * x), 0.005 * k, 0.005 * k, color, 4.0)
		var way: Vector3 = (c.points[j + 1] - c.points[j]).normalized()
		r.side = Vector3.RIGHT
		r.front = way.cross(Vector3.RIGHT)
		var b: int = c.first + j
		var f: float = x - j
		if f < 0.5 and j > 0:
			r.bones = PackedInt32Array([b - 1, b, 0, 0])
			r.weights = PackedFloat32Array([0.5 - f, 0.5 + f, 0, 0])
		elif f > 0.5 and j < n - 1:
			r.bones = PackedInt32Array([b, b + 1, 0, 0])
			r.weights = PackedFloat32Array([1.5 - f, f - 0.5, 0, 0])
		else:
			r.bones = PackedInt32Array([b, 0, 0, 0])
		rings.append(r)
	m.tube(rings, 6, true, true)


func _hair(c: RigTails.Chain) -> void:
	var color: Color = s.col("hair_color")
	var braid: bool = look.get("hair", "") == "braid"
	var fat: float = look.get("hair_fat", 1.0)
	var rings: Array[RigMesh.Ring] = []
	var n: int = c.points.size() - 1
	var total: int = 16
	for i in total + 1:
		var x: float = float(i) / total * n
		var j: int = mini(int(x), n - 1)
		var share: float = float(i) / total
		var w: float = (0.012 + 0.030 * sin(PI * pow(share, 0.6)) * (1.0 - share * 0.4)) * fat
		if braid:
			w = (0.026 - 0.010 * share) * (1.0 + 0.24 * (1.0 if i % 2 == 0 else -1.0)) * fat
		if i == total:
			w = 0.004
		var r: RigMesh.Ring = RigMesh.ring(c.points[j].lerp(c.points[j + 1], x - j), w * k, w * k * 0.8, w * k * 0.8, color.lightened(0.05 * (i % 2)))
		r.front = Vector3.RIGHT.cross((c.points[1] - c.points[0]).normalized())
		var f: float = x - j
		if j < n - 1:
			r.bones = PackedInt32Array([c.first + j, c.first + j + 1, 0, 0])
			var t: float = smoothstep(0.4, 1.0, f) * 0.6
			r.weights = PackedFloat32Array([1.0 - t, t, 0, 0])
		else:
			r.bones = PackedInt32Array([c.first + j, 0, 0, 0])
		rings.append(r)
	m.tube(rings, 8, true, true)


## Coat tails: a sheet around the back and the sides, open in front, hung on four chains.
func _coat() -> void:
	var chains: Array[RigTails.Chain] = []
	for c: RigTails.Chain in RigTails.plan(look, s.bones):
		if c.name.begins_with("coat"):
			chains.append(c)
	if chains.is_empty():
		return
	var color: Color = s.col("coat_color", s.col("top_color"))
	var angles: Array[float] = [-2.05, -0.55, 0.55, 2.05]
	var wide: float = look.get("coat_wide", 2.75)
	var cols: int = 21
	var rows: int = 9
	var first: int = m.verts.size()
	var long: float = float(look["coat"]) * s.bones.leg
	var top: float = COAT_TOP
	var knot: float = s.bones.hip_y + 0.03 * k                # where the chains start
	var loose: float = float(look.get("loose", 0.0)) + 0.014
	# the widest place of hips and thighs: from there down the cloth only falls
	var leg: Vector3 = s.leg_ring(0.03, 0.022)
	var seat := Vector3(s.bones.rest[B.THIGH_R].x + leg.x, leg.y, leg.z)
	var reach := PackedFloat32Array()
	reach.resize(cols)
	for r in rows:
		var t: float = float(r) / (rows - 1)
		var y: float = lerpf(s.up(top), knot - long, t * t * 0.55 + t * 0.45)
		var e: float = smoothstep(0.0, 1.0, (s.up(top) - y) / (0.10 * k))
		for c in cols:
			var a: float = lerpf(-wide, wide, float(c) / (cols - 1))
			var body: Vector3 = s.on_torso(a - PI / 2.0, clampf(top - (s.up(top) - y) / k, 0.90, top), loose)
			var hips := Vector2(sin(a) * seat.x, cos(a) * (seat.z if cos(a) > 0.0 else seat.y)).length()
			var far: float = maxf(maxf(Vector2(body.x, body.z).length(), hips * e), reach[c])
			reach[c] = far
			far = (far + (0.11 if cos(a) > 0.0 else 0.05) * k * t) * (1.0 + 0.045 * t * sin(a * 6.0))
			var flat: Vector3 = Vector3(body.x, 0, body.z).normalized() * far
			var p := Vector3(flat.x, y, flat.z)
			var q: int = 0
			while q < 2 and a > angles[q + 1]:
				q += 1
			var across: float = smoothstep(angles[q], angles[q + 1], a)
			var down: float = maxf(0.0, (knot - y) / long)
			var trunk: Array = s.torso_weights(Vector3(0, maxf(p.y, s.up(0.98)), 0))   # the upper edge bends with the belt
			var b: PackedInt32Array = trunk[0]
			var w: PackedFloat32Array = trunk[1]
			if down > 0.0:
				var end: float = smoothstep(0.35, 0.65, down)
				b = PackedInt32Array([chains[q].first, chains[q + 1].first, chains[q].first + 1, chains[q + 1].first + 1])
				w = PackedFloat32Array([(1.0 - across) * (1.0 - end), across * (1.0 - end), (1.0 - across) * end, across * end])
			var edge: bool = r == rows - 1 or c == 0 or c == cols - 1
			m.vertex(p, s.col("coat_trim", color.darkened(0.2)) if edge else color, b, w, 0.0, 1.0 - 0.18 * absf(sin(a * 3.0)) * t, Vector2(a, t))
	for r in rows - 1:
		for c in cols - 1:
			var a0: int = first + r * cols + c
			m.tri(a0, a0 + 1, a0 + cols)
			m.tri(a0 + 1, a0 + cols + 1, a0 + cols)


## A scarf wound around the neck.
func _scarf() -> void:
	if look.get("scarf", 0.0) <= 0.0:
		return
	var c: Color = s.col("scarf_color")
	for i in 2:
		var rings: Array[RigMesh.Ring] = []
		for r: Array in [[-0.026, 0.066], [-0.018, 0.092], [0.006, 0.100], [0.024, 0.088], [0.030, 0.064]]:
			var wide: float = r[1] * (1.12 if i == 0 else 1.0) * float(look.get("neck_wide", 1.0))
			rings.append(RigMesh.ring(Vector3(0, s.up(1.455 + 0.040 * i) + r[0] * k, 0.004 * k), wide * k, wide * k * 1.02, wide * k, c.darkened(0.08 * i)))
			rings[-1].bones = PackedInt32Array([B.CHEST, B.NECK, 0, 0])
			rings[-1].weights = PackedFloat32Array([0.7 - 0.4 * i, 0.3 + 0.4 * i, 0, 0])
			rings[-1].side = Basis(Vector3.BACK, 0.10 - 0.2 * i) * Vector3.RIGHT
		m.tube(rings, 16, false, false)


## A short cape: down the chest and the back, and over both shoulders along the arms, which it follows.
func _cape() -> void:
	var long: float = look.get("cape", 0.0)
	if long <= 0.0:
		return
	var color: Color = s.col("cape_color")
	var trim: Color = s.col("cape_trim", color.darkened(0.35))
	const ROWS: int = 11
	const COLS: int = 40
	var off: float = float(look.get("loose", 0.0)) + 0.020
	var first: int = m.verts.size()
	for r in ROWS:
		var t: float = r / (ROWS - 2.0)                       # the last row turns the hem inwards
		for c in COLS:
			var a: float = TAU * c / COLS
			var over: float = pow(absf(cos(a)), 1.5)          # 1 = over the arm, 0 = middle of chest and back
			var side: float = 1.0 if cos(a) > 0.0 else -1.0
			var inside: float = off - (0.014 if r == ROWS - 1 else 0.0)
			var u: float = minf(t, 1.0)
			# straight down the body
			var fall: Vector3 = s.on_torso(a, lerpf(1.485, 1.465 - long, u), inside + 0.012 * u)
			# along the arm: around its axis from the front over the top to the back
			var arm: int = B.UARM_R if side > 0.0 else B.UARM_L
			var d: Vector3 = B.arm_dir(side)
			var way: float = lerpf(-0.11, 0.19, u)
			var g: Vector3 = s.arm_ring(maxf(way, -0.02), float(look.get("sleeve_loose", 0.0)) * 0.5 + inside + 0.008)
			var turn: float = clampf(sin(a) * 1.9, -1.0, 1.0) * 1.75
			var top_way := Vector3(absf(d.y) * side, absf(d.x), 0)
			var arm_p: Vector3 = s.bones.rest[arm] + d * way * s.bones.arm + top_way * cos(turn) * g.x + Vector3(0, 0, -sin(turn) * (g.y if turn > 0.0 else g.z))
			var neck: Vector3 = s.on_torso(a, 1.485, inside)
			var p: Vector3 = fall.lerp(neck.lerp(arm_p, smoothstep(0.0, 0.30, u)), smoothstep(0.30, 0.75, over))
			var body: Array = s.torso_weights(p)
			var along: Array = RigMesh.along(way, [arm - 1, arm], [-0.005], [0.055])
			m.vertex(p, trim if r >= ROWS - 3 else color, _mix(body, along, smoothstep(0.30, 0.75, over) * smoothstep(0.0, 0.10, u)), _mixed, 0.0, 0.4 if r == ROWS - 1 else 1.0 - 0.12 * absf(sin(a * 7.0)) * u, Vector2(a, t))
	for r in ROWS - 1:
		for c in COLS:
			var a0: int = first + r * COLS + c
			var a1: int = first + r * COLS + (c + 1) % COLS
			m.tri(a0, a1, a0 + COLS)
			m.tri(a1, a1 + COLS, a0 + COLS)


var _mixed := PackedFloat32Array()    ## weights of the last _mix


## Two sets of bone weights in one: the four strongest of both, together 1.
func _mix(a: Array, b: Array, t: float) -> PackedInt32Array:
	var sum: Dictionary[int, float] = {}
	for part: Array in [[a, 1.0 - t], [b, t]]:
		for i in 4:
			var w: float = part[0][1][i] * part[1]
			if w > 0.0:
				sum[part[0][0][i]] = sum.get(part[0][0][i], 0.0) + w
	var ids: Array = sum.keys()
	ids.sort_custom(func(x: int, y: int) -> bool: return sum[x] > sum[y])
	var bones := PackedInt32Array([0, 0, 0, 0])
	_mixed = PackedFloat32Array([0, 0, 0, 0])
	var all: float = 0.0
	for i in mini(4, ids.size()):
		all += sum[ids[i]]
	for i in mini(4, ids.size()):
		bones[i] = ids[i]
		_mixed[i] = sum[ids[i]] / all
	return bones


## Armour. Plates over a limb are shells around it that turn with the same bones, so the limb cannot come out of them.
func _plates() -> void:
	var c: Color = s.col("plate_color", Color(0.6, 0.62, 0.65))
	var dark: Color = s.col("plate_trim", c.darkened(0.45))
	var machine: bool = look.get("machine", false)
	for side: float in [-1.0, 1.0]:
		if look.has("knee_pads"):
			_knee(side, look["knee_pads"])
		if machine:
			_shell(false, side, 0.085, 0.330, 0.012, 0.022, c, dark, 0.012)
			_shell(false, side, 0.500, 0.765, 0.020, 0.030, c, dark, 0.020)
			_knee(side, dark)
			_shell(true, side, 0.335, 0.515, 0.010, 0.024, c, dark, 0.004)


## Shoulder caps, 1.0 = usual size: half balls that sit on the upper arm.
func _caps() -> void:
	if not look.has("pads"):
		return
	var c: Color = s.col("plate_color", Color(0.6, 0.62, 0.65))
	var b: RigBones = s.bones
	for side: float in [-1.0, 1.0]:
		var a: int = B.UARM_L if side < 0.0 else B.UARM_R
		var big: float = look["pads"]
		m.ball(b.rest[a] + Vector3(side * 0.018, 0.012, 0) * k * big, Vector3(0.090, 0.070, 0.094) * k * big, c, a, 14, 9, 0.0, Basis(Vector3.BACK, -side * 0.55))
		m.ball(b.rest[a] + Vector3(side * 0.030, -0.002, 0) * k * big, Vector3(0.090, 0.030, 0.098) * k * big, s.col("plate_trim", c.darkened(0.45)), a, 14, 7, 0.0, Basis(Vector3.BACK, -side * 0.62))


## A closed shell around one piece of an arm or leg between two places where only one bone moves it. `ridge` = an edge down the front.
func _shell(arm: bool, side: float, from: float, to: float, off_a: float, off_b: float, color: Color, trim: Color, ridge: float) -> void:
	var bone: int = (B.UARM_L if side < 0.0 else B.UARM_R) if arm else (B.THIGH_L if side < 0.0 else B.THIGH_R)
	var at: Vector3 = s.bones.rest[bone]
	var d: Vector3 = B.arm_dir(side) if arm else Vector3.DOWN
	var scale: float = s.bones.arm if arm else s.bones.leg
	if from > (B.UPPER_ARM if arm else B.THIGH):
		bone += 1
	var rings: Array[RigMesh.Ring] = []
	# [way, share of the offset, colour]: in, out over a rolled edge, along, and in again
	var lip: float = 0.022 / (to - from)
	for x: Array in [[0.0, 0.1, steel_of(color)], [0.0, 0.9, trim], [lip * 0.5, 1.2, trim], [lip, 1.15, trim], [lip, 0.9, color], [0.30, 1.05, color], [0.62, 1.1, color], [1.0 - lip, 1.0, color], [1.0 - lip, 1.25, trim], [1.0 - lip * 0.4, 1.3, trim], [1.0, 1.0, trim], [1.0, 0.1, steel_of(color)]]:
		var way: float = lerpf(from, to, x[0])
		var off: float = lerpf(off_a, off_b, x[0]) * x[1]
		var g: Vector3 = s.arm_ring(way, off) if arm else s.leg_ring(way, off)
		var r: RigMesh.Ring = RigMesh.ring(at + d * way * scale, g.x, g.y, g.z, x[2], 2.6)
		r.side = d.cross(Vector3.FORWARD).normalized() if arm else Vector3.RIGHT
		r.front = Vector3.FORWARD
		r.bones = PackedInt32Array([bone, 0, 0, 0])
		rings.append(r)
	var push := func(a: float, n: int, _p: Vector3) -> float:
		return ridge * k * pow(maxf(sin(a), 0.0), 6.0) * (0.0 if n == 0 or n == 11 else 1.0)
	m.tube(rings, 16, false, false, push)


static func steel_of(c: Color) -> Color:
	return c.darkened(0.7)


## A pad on the front of the knee, bent like the leg under it.
func _knee(side: float, color: Color) -> void:
	const ROWS: int = 7
	const COLS: int = 9
	var t: int = B.THIGH_L if side < 0.0 else B.THIGH_R
	var first: int = m.verts.size()
	for r in ROWS:
		var y: float = lerpf(-1.0, 1.0, r / (ROWS - 1.0))
		var way: float = 0.430 + 0.072 * y
		var w: Array = RigMesh.along(way, [B.HIPS, t, t + 1, t + 2], [0.0, B.THIGH, 0.84], [0.06, 0.055, 0.02])
		for c in COLS:
			var x: float = lerpf(-1.0, 1.0, c / (COLS - 1.0))
			var a: float = PI / 2.0 + x * 1.25 * sqrt(1.0 - 0.45 * y * y)
			var edge: float = maxf(absf(x), absf(y))
			var high: float = lerpf(0.022, 0.013, pow(edge, 3.0))
			var g: Vector3 = s.leg_ring(way, s.leg_cloth(way) + (high if edge < 0.99 else 0.003))
			m.vertex(s.bones.rest[t] + Vector3(cos(a) * g.x, -way * s.bones.leg, -sin(a) * (g.y if sin(a) > 0.0 else g.z)), color if edge < 0.8 else color.darkened(0.25), w[0], w[1])
	for r in ROWS - 1:
		for c in COLS - 1:
			var a0: int = first + r * COLS + c
			m.tri(a0, a0 + COLS, a0 + 1)
			m.tri(a0 + 1, a0 + COLS, a0 + COLS + 1)


## Chest, belly and hip plates of a machine, a small pack on the back and a light on the breast.
func _breast() -> void:
	if not look.get("machine", false):
		return
	var c: Color = s.col("plate_color", Color(0.6, 0.62, 0.65))
	var dark: Color = s.col("plate_trim", c.darkened(0.45))
	var steel: Color = c.darkened(0.55)
	var glow: Color = s.col("glow", Color(0.3, 0.9, 1.0))
	_hull([[1.205, 0.004, steel], [1.205, 0.018, dark], [1.222, 0.026, dark], [1.222, 0.022, c], [1.25, 0.027, c], [1.30, 0.033, c], [1.35, 0.034, c], [1.39, 0.028, c], [1.425, 0.020, c], [1.425, 0.024, dark], [1.44, 0.020, dark], [1.44, 0.002, steel]], 3.0, 0.030)
	for i in 3:                                               # ribs of the belly
		_hull([[1.055 + 0.046 * i, 0.002, steel], [1.060 + 0.046 * i, 0.014, steel.lightened(0.12)], [1.082 + 0.046 * i, 0.014, steel.lightened(0.12)], [1.088 + 0.046 * i, 0.002, steel]], 2.4, 0.004)
	_hull([[0.900, 0.002, steel], [0.900, 0.018, dark], [0.916, 0.024, dark], [0.916, 0.020, c], [0.965, 0.024, c], [1.020, 0.018, c], [1.020, 0.024, dark], [1.036, 0.022, dark], [1.036, 0.002, steel]], 2.8, 0.018)
	m.box(s.on_torso(PI / 2.0, 1.325, 0.062), Vector3(0.024, 0.024, 0.010) * k, glow, B.CHEST, Basis(Vector3.BACK, PI / 4.0), 0.8, 1.0)
	var back: Vector3 = s.on_torso(-PI / 2.0, 1.325, 0.050)
	m.box(back, Vector3(0.080 * s.bones.wide, 0.075 * k, 0.034 * k), steel, B.CHEST, Basis(Vector3.UP, PI), 1.25)
	for side: float in [-1.0, 1.0]:
		m.ball(back + Vector3(side * 0.052, 0.0, 0.034) * k, Vector3(0.026, 0.055, 0.020) * k, dark, B.CHEST, 10, 6)


## A ring of plate around the trunk through [reference height, metres off the body, colour] rows; `ridge` = an edge down the front.
func _hull(rows: Array, box: float, ridge: float) -> void:
	var rings: Array[RigMesh.Ring] = []
	for r: Array in rows:
		var g: Vector3 = s.girth(r[0], r[1])
		rings.append(RigMesh.ring(Vector3(0, s.up(r[0]), s.lean(r[0])), g.x, g.y, g.z, r[2], box))
	var push := func(a: float, n: int, _p: Vector3) -> float:
		return s.form(a, rows[n][0]) + (ridge * k * pow(maxf(sin(a), 0.0), 8.0) if rows[n][1] > 0.005 else 0.0)
	m.tube(rings, 28, false, false, push, Callable(), func(p: Vector3, _r: RigMesh.Ring) -> Array: return s.torso_weights(p))
