class_name RigHead
extends RefCounted
## Head of a look: skull and face from one shaped net, eyes, brows, ears, hair, beard, mask or hat.
## Heights here are metres above the chin of the reference head (crown 0.238), angles as in RigSkin (90 degrees = front).

## height, half width, front, back
const SKULL: Array = [
	[-0.004, 0.020, 0.074, 0.000], [0.004, 0.036, 0.086, 0.020], [0.016, 0.048, 0.089, 0.038], [0.030, 0.056, 0.089, 0.056], [0.046, 0.061, 0.089, 0.070],
	[0.062, 0.066, 0.090, 0.080], [0.085, 0.071, 0.090, 0.090], [0.110, 0.0745, 0.089, 0.098], [0.135, 0.0765, 0.092, 0.103], [0.160, 0.0775, 0.090, 0.104],
	[0.185, 0.074, 0.080, 0.098], [0.207, 0.063, 0.064, 0.083], [0.224, 0.044, 0.043, 0.058], [0.234, 0.022, 0.021, 0.028], [0.238, 0.004, 0.004, 0.005],
]
const ROWS: Array = [-0.004, 0.003, 0.012, 0.020, 0.028, 0.035, 0.041, 0.047, 0.053, 0.060, 0.067, 0.073, 0.080, 0.088, 0.096, 0.104, 0.112, 0.120, 0.128, 0.137, 0.148, 0.162, 0.180, 0.198, 0.214, 0.226, 0.234, 0.238]
const EYE_X: float = 0.0315
const EYE_Y: float = 0.110

var s: RigSkin
var k: float
var at: Vector3
var look: Dictionary
var turns := PackedFloat32Array()


static func build(skin: RigSkin) -> void:
	var h := RigHead.new()
	h.s = skin
	h.look = skin.look
	h.k = skin.bones.size * float(skin.look.get("head", 1.0))
	h.at = skin.bones.rest[RigBones.HEAD] + Vector3(0, -0.004, -0.012) * h.k
	h._angles()
	var mask: String = h.look.get("mask", "")
	h._skull(mask)
	if mask == "":
		h._eyes()
	if mask != "full" and mask != "machine":
		h._ears()
	h._hair()
	h._beard()
	h._cover(mask)


## 34 directions, close together in the face.
func _angles() -> void:
	for i in 34:
		var x: float = float(i) / 34.0
		turns.append(PI / 2.0 + TAU * (x - 0.5) + 0.62 * sin(TAU * (x - 0.5)) * -1.0)


func _bump(x: float, x0: float, wx: float, y: float, y0: float, wy: float) -> float:
	return exp(-pow((x - x0) / wx, 2.0) - pow((y - y0) / wy, 2.0))


## The mouth: flat across its width, thin at the corners.
func _wide(x: float, y: float, y0: float, high: float) -> float:
	var half: float = 0.0235 * float(look.get("mouth", 1.0))
	var end: float = clampf(1.0 - pow(x / half, 4.0), 0.0, 1.0)
	return end * exp(-pow((y - y0) / (high * (0.55 + 0.45 * end)), 2.0))


## A place on the head: angle, height above the chin, metres above the skin.
func on_head(a: float, y: float, off: float = 0.0, face: bool = true) -> Vector3:
	var i: int = 0
	while i < SKULL.size() - 2 and y > SKULL[i + 1][0]:
		i += 1
	var t: float = clampf((y - SKULL[i][0]) / (SKULL[i + 1][0] - SKULL[i][0]), 0.0, 1.0)
	var jaw: float = 1.0 + (float(look.get("jaw", 1.0)) - 1.0) * (1.0 - smoothstep(0.03, 0.11, y))
	var w: float = lerpf(SKULL[i][1], SKULL[i + 1][1], t) * jaw
	var f: float = lerpf(SKULL[i][2], SKULL[i + 1][2], t)
	var b: float = lerpf(SKULL[i][3], SKULL[i + 1][3], t)
	var c: float = cos(a)
	var n: float = sin(a)
	var p := Vector3(c * (w + off), y, -n * ((f if n > 0.0 else b) + off))
	if face and n > 0.0:
		p += _face(p.x, y)
	return at + p * k


## Brow, eye holes, nose, cheeks, lips, chin: metres to add, by the place on the front.
func _face(x: float, y: float) -> Vector3:
	var ax: float = absf(x)
	var nose: float = look.get("nose", 1.0)
	var brow: float = look.get("brow", 1.0)
	var out: float = 0.0
	var bridge: float = smoothstep(0.058, 0.070, y) * (1.0 - smoothstep(0.070, 0.128, y))
	out += exp(-pow(ax / (0.0085 + 0.004 * (1.0 - smoothstep(0.066, 0.085, y))), 2.0)) * 0.027 * bridge * nose
	out += _bump(ax, 0.011, 0.007, y, 0.069, 0.008) * 0.009 * nose                 # wings of the nose
	out -= _bump(ax, 0.031, 0.017, y, 0.110, 0.012) * 0.0115                       # eye holes
	out += _bump(ax, 0.030, 0.026, y, 0.129, 0.009) * 0.0070 * brow                # brow
	out += _bump(ax, 0.048, 0.016, y, 0.088, 0.014) * 0.0050                       # cheek bones
	out -= _bump(ax, 0.045, 0.014, y, 0.055, 0.016) * 0.0035 * float(look.get("gaunt", 1.0))
	out += _wide(ax, y, 0.0485, 0.0050) * 0.0042                        # upper lip
	out += _wide(ax, y, 0.0375, 0.0055) * 0.0040                        # lower lip
	out -= _wide(ax, y, 0.0432, 0.0026) * 0.0030                        # mouth line
	out -= _bump(ax, 0.0, 0.020, y, 0.026, 0.005) * 0.0030
	out += _bump(ax, 0.0, 0.018, y, 0.010, 0.010) * 0.0075 * float(look.get("chin", 1.0))
	return Vector3(0, 0, -out)


func _skull(mask: String) -> void:
	var skin: Color = s.col("skin")
	var lips: Color = s.col("lips", skin.darkened(0.18).lerp(Color(0.62, 0.25, 0.22), 0.35))
	var stubble: float = look.get("stubble", 0.0)
	var hair: Color = s.col("hair_color", Color(0.1, 0.08, 0.07))
	var v: RigMesh = s.mesh
	var first: int = v.verts.size()
	var from: int = v.index.size()
	var b := PackedInt32Array([RigBones.HEAD, 0, 0, 0])
	var w := PackedFloat32Array([1, 0, 0, 0])
	for y: float in ROWS:
		for a: float in turns:
			var p: Vector3 = on_head(a, y, 0.0, mask == "")
			var x: float = absf(cos(a)) * 0.075
			var c: Color = skin
			var shade: float = 1.0
			if sin(a) > 0.2:
				var lip: float = maxf(_wide(x, y, 0.0480, 0.0038), _wide(x, y, 0.0380, 0.0042))
				c = c.lerp(lips, clampf(lip * 1.2, 0.0, 1.0))
				c = c.lerp(skin.darkened(0.45), _wide(x, y, 0.0432, 0.0022) * 0.9)
				c = c.lerp(skin.darkened(0.30), _bump(x, 0.031, 0.017, y, 0.113, 0.011) * 0.75)
				c = c.lerp(Color(0.80, 0.36, 0.28), _bump(x, 0.045, 0.018, y, 0.080, 0.018) * 0.16)
				c = c.lerp(skin.darkened(0.35), _bump(x, 0.0, 0.016, y, 0.063, 0.004) * 0.6)
				if look.get("age", 0.0) > 0.0:
					c = c.lerp(skin.darkened(0.35), (_bump(x, 0.030, 0.006, y, 0.060, 0.014) + _bump(x, 0.02, 0.03, y, 0.150, 0.004)) * float(look["age"]))
			if stubble > 0.0:
				c = c.lerp(hair, stubble * (1.0 - smoothstep(0.045, 0.075, y)) * 0.6)
			if y < 0.0:
				shade = 0.75
			v.vertex(p, c, b, w, 0.0, shade)
	var n: int = turns.size()
	for r in ROWS.size() - 1:
		for i in n:
			var a0: int = first + r * n + i
			var a1: int = first + r * n + (i + 1) % n
			v.tri(a0, a0 + n, a1)
			v.tri(a1, a0 + n, a1 + n)
	# under the chin back to the neck
	var c0: int = v.vertex(at + Vector3(0, 0.004, -0.02) * k, skin.darkened(0.1), b, w, 0.0, 0.6)
	for i in n:
		v.tri(first + i, first + (i + 1) % n, c0)
	v.mark("skull", from)


func _eyes() -> void:
	var size: float = look.get("eyes", 1.0)
	var hair: Color = s.col("brow_color", s.col("hair_color", Color(0.1, 0.08, 0.07)))
	var b := PackedInt32Array([RigBones.HEAD, 0, 0, 0])
	var w := PackedFloat32Array([1, 0, 0, 0])
	for side: float in [-1.0, 1.0]:
		var a: float = acos(side * EYE_X / 0.0745)
		var p: Vector3 = on_head(a, EYE_Y, -0.0075)
		var turn := Basis(Vector3.UP, -side * 0.22)
		s.mesh.ball(p, Vector3(0.0150, 0.0078 * size, 0.0100) * k, Color(0.93, 0.92, 0.89), RigBones.HEAD, 10, 6, 0.10, turn)
		s.mesh.ball(p + turn * Vector3(-side * 0.0012, 0.0002, -0.0062) * k, Vector3(0.0066, 0.0070 * minf(size, 1.15), 0.0050) * k, s.col("eye_color", Color(0.20, 0.13, 0.08)), RigBones.HEAD, 8, 4, 0.10, turn)
		s.mesh.ball(p + turn * Vector3(-side * 0.0012, 0.0002, -0.0088) * k, Vector3(0.0032, 0.0034, 0.0032) * k, Color(0.02, 0.02, 0.03), RigBones.HEAD, 6, 3, 0.0, turn)
		# upper lid with lashes, then the brow
		var tilt: float = look.get("brow_tilt", 0.12)
		var lash: float = look.get("lash", 1.0)
		_strip(p + turn * Vector3(0, 0.0074 * size, -0.0060) * k, turn, side, 0.0165, 0.0021 * lash, 0.0050, -0.10, hair.darkened(0.4), b, w)
		_strip(on_head(a, EYE_Y + 0.0185, 0.0015), turn, side, 0.0195, 0.0036 * float(look.get("brow", 1.0)), 0.0030, tilt, hair, b, w)


## A small bent bar over an eye.
func _strip(p: Vector3, turn: Basis, side: float, half: float, high: float, deep: float, tilt: float, color: Color, b: PackedInt32Array, w: PackedFloat32Array) -> void:
	var rings: Array[RigMesh.Ring] = []
	for n in 5:
		var x: float = lerpf(-1.0, 1.0, n / 4.0)              # -1 = next to the nose
		var y: float = x * half * tilt * 2.0 - x * x * 0.0030
		var g: float = 1.0 - 0.55 * absf(x) if x < 0.0 else 1.0 - 0.75 * x
		var r: RigMesh.Ring = RigMesh.ring(p + turn * Vector3(side * x * half, y, x * x * 0.0035) * k, high * g * k, deep * k, deep * k, color)
		r.side = turn * Vector3.UP
		r.front = turn * Vector3.FORWARD
		r.bones = b
		r.weights = w
		rings.append(r)
	s.mesh.tube(rings, 6, true, true)


func _ears() -> void:
	for side: float in [-1.0, 1.0]:
		var p: Vector3 = on_head(0.0 if side > 0.0 else PI, 0.096, 0.004) + Vector3(0, 0, 0.012) * k
		s.mesh.ball(p, Vector3(0.0075, 0.029, 0.016) * k, s.col("skin").darkened(0.06), RigBones.HEAD, 7, 5, 0.0, Basis(Vector3.UP, side * 0.45) * Basis(Vector3.RIGHT, -0.18))


## A cap over the skull, from a hair line (angle -> height) to the crown.
func cap(line: Callable, off: float, color: Color, top_off: float = -1.0, rows: int = 7) -> void:
	var v: RigMesh = s.mesh
	var b := PackedInt32Array([RigBones.HEAD, 0, 0, 0])
	var w := PackedFloat32Array([1, 0, 0, 0])
	var from: int = v.index.size()
	var first: int = v.verts.size()
	var n: int = 24
	for r in rows + 1:
		for i in n:
			var a: float = TAU * i / n
			var low: float = line.call(a)
			var t: float = maxf(0.0, float(r - 1) / (rows - 1))
			var y: float = lerpf(low, 0.2375, sin(t * PI / 2.0))
			var o: float = -0.004 if r == 0 else lerpf(off, top_off if top_off >= 0.0 else off, t)
			var p: Vector3 = on_head(a, y, o, false) + Vector3(0, o * smoothstep(0.19, 0.235, y), 0) * k
			v.vertex(p, color.darkened(0.10 if (i % 2 == 0) else 0.0), b, w, 0.0, 0.55 if r <= 1 else 1.0)
	for r in rows:
		for i in n:
			var a0: int = first + r * n + i
			var a1: int = first + r * n + (i + 1) % n
			v.tri(a0, a0 + n, a1)
			v.tri(a1, a0 + n, a1 + n)
	var crown: int = v.vertex(at + Vector3(0, 0.238 + (top_off if top_off >= 0.0 else off), 0) * k, color, b, w)
	for i in n:
		v.tri(first + rows * n + i, crown, first + rows * n + (i + 1) % n)
	v.mark("hair", from)


static func hairline(a: float, front: float, side: float, back: float) -> float:
	var n: float = sin(a)
	if n > 0.0:
		return lerpf(side, front, smoothstep(0.25, 0.75, n))
	return lerpf(side, back, smoothstep(0.0, 0.6, -n))


func tuft(a: float, y: float, dir: Vector3, long: float, wide: float, color: Color, sag: float = 0.0, flat: float = 0.55) -> void:
	s.mesh.lock(on_head(a, y, -0.004, false), dir, long * k, wide * k, color, PackedInt32Array([RigBones.HEAD, 0, 0, 0]), PackedFloat32Array([1, 0, 0, 0]), sag, flat)


func _hair() -> void:
	var c: Color = s.col("hair_color", Color(0.1, 0.08, 0.07))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(look.get("name", "x"))
	match look.get("hair", "short"):
		"short":
			cap(func(a: float) -> float: return hairline(a, 0.178, 0.125, 0.040), 0.009, c, 0.014)
			for i in 9:
				var a: float = PI / 2.0 + lerpf(-0.95, 0.95, i / 8.0)
				tuft(a, 0.182, Vector3(cos(a) * 0.5 + 0.35, 0.75, -0.6), 0.050 + rng.randf() * 0.014, 0.015, c.lightened(0.06 * rng.randf()), 0.9)
		"spiky":
			cap(func(a: float) -> float: return hairline(a, 0.172, 0.115, 0.030), 0.010, c, 0.018)
			for ring_i in 4:
				var y: float = [0.150, 0.180, 0.205, 0.228][ring_i]
				var count: int = [11, 10, 8, 4][ring_i]
				for i in count:
					var a: float = TAU * (i + 0.5 * (ring_i % 2)) / count
					if ring_i == 0 and sin(a) > 0.35:
						continue
					var d := Vector3(cos(a), 0.55 + ring_i * 0.35, -sin(a) + 0.45)
					tuft(a, y, d, 0.075 + 0.035 * rng.randf(), 0.022, c.lightened(0.10 * rng.randf()), 0.25)
		"tail", "braid":
			cap(func(a: float) -> float: return hairline(a, 0.180, 0.128, 0.050), 0.007, c, 0.010)
			for side: float in [-1.0, 1.0]:
				tuft(PI / 2.0 - side * 0.85, 0.180, Vector3(side * 0.30, -1.0, -0.10), 0.120, 0.012, c, 0.3)
			s.mesh.ball(at + Vector3(0, 0.195, 0.090) * k, Vector3(0.024, 0.024, 0.020) * k, s.col("hair_tie", Color(0.7, 0.2, 0.2)), RigBones.HEAD, 8, 5)
		"topknot":
			cap(func(a: float) -> float: return hairline(a, 0.200, 0.135, 0.045), 0.006, c, 0.008)
			s.mesh.ball(at + Vector3(0, 0.262, 0.018) * k, Vector3(0.028, 0.026, 0.030) * k, c, RigBones.HEAD, 9, 6)
			s.mesh.ball(at + Vector3(0, 0.243, 0.016) * k, Vector3(0.020, 0.010, 0.020) * k, s.col("hair_tie", Color(0.5, 0.1, 0.1)), RigBones.HEAD, 8, 4)
		"crest":
			for i in 8:
				var x: float = i / 7.0
				var a: float = PI / 2.0 if x < 0.5 else -PI / 2.0
				var y: float = [0.185, 0.208, 0.226, 0.236, 0.232, 0.210, 0.175, 0.130][i]
				tuft(a, y, Vector3(0, 1.0 - 0.5 * x, -0.55 + 1.5 * x), 0.105 - 0.03 * x, 0.030, c.lightened(0.05 * (i % 2)), 0.1, 0.45)
			cap(func(a: float) -> float: return hairline(a, 0.185, 0.150, 0.060), 0.006, s.col("skin").lerp(c, 0.45), 0.006)
		"bob":
			cap(func(a: float) -> float: return hairline(a, 0.168, 0.110, 0.030), 0.014, c, 0.016)
			for i in 15:
				var a: float = lerpf(-0.42, PI + 0.42, i / 14.0) + PI
				tuft(a, 0.125, Vector3(cos(a) * 0.45, -1.0, -sin(a) * 0.35), 0.140, 0.027, c.lightened(0.06 * (i % 2)), 0.2, 0.5)
			for i in 6:
				var a: float = PI / 2.0 + lerpf(-0.75, 0.75, i / 5.0)
				tuft(a, 0.185, Vector3(cos(a) * 1.1, -0.55, -0.55), 0.062, 0.017, c.lightened(0.05 * (i % 2)), 1.3, 0.4)
		"swept":
			cap(func(a: float) -> float: return hairline(a, 0.184, 0.120, 0.035), 0.010, c, 0.016)
			for i in 9:
				var a: float = PI / 2.0 + lerpf(-1.0, 1.0, i / 8.0)
				tuft(a, 0.188, Vector3(cos(a) * 0.6, 0.95, 0.75), 0.120, 0.022, c.lightened(0.07 * rng.randf()), 1.1, 0.5)
			for i in 7:
				var a: float = -PI / 2.0 + lerpf(-1.1, 1.1, i / 6.0)
				tuft(a, 0.110, Vector3(cos(a) * 0.5, -0.9, 0.55), 0.100, 0.024, c.lightened(0.07 * rng.randf()), 0.2, 0.5)


func _beard() -> void:
	var c: Color = s.col("beard_color", s.col("hair_color", Color(0.1, 0.08, 0.07)))
	var long: float = look.get("beard", 0.0)
	if long <= 0.0:
		return
	for i in 11:                                            # jaw line from ear to ear
		var x: float = lerpf(-1.0, 1.0, i / 10.0)
		var a: float = PI / 2.0 + x * 1.35
		var mid: float = 1.0 - absf(x)
		tuft(a, 0.024 + 0.055 * x * x, Vector3(cos(a) * 0.35, -1.0, -sin(a) * 0.38 - 0.1), 0.045 + long * mid * mid, 0.020 + 0.006 * mid, c.lightened(0.05 * (i % 2)), 0.1, 0.6)
	for side: float in [-1.0, 1.0]:                         # moustache
		tuft(PI / 2.0 - side * 0.05, 0.058, Vector3(side, -0.35, -0.28), 0.052, 0.0095, c, 0.9, 0.8)


func _cover(mask: String) -> void:
	var c: Color = s.col("mask_color", Color(0.85, 0.82, 0.75))
	var t: Color = s.col("mask_trim", Color(0.7, 0.15, 0.12))
	var glow: Color = s.col("glow", Color(1.0, 0.75, 0.3))
	var m: RigMesh = s.mesh
	match mask:
		"full":                                               # a carved face with a beak-like ridge and two horns
			cap(func(a: float) -> float: return 0.0 if sin(a) > 0.0 else 0.03, 0.013, c.darkened(0.55), 0.013, 9)
			var rings: Array[RigMesh.Ring] = []
			for r: Array in [[-0.030, 0.012, 0.030], [-0.010, 0.040, 0.052], [0.030, 0.064, 0.062], [0.080, 0.078, 0.062], [0.120, 0.082, 0.060], [0.165, 0.078, 0.052], [0.200, 0.050, 0.034]]:
				rings.append(RigMesh.ring(at + Vector3(0, r[0], -0.048) * k, r[1] * k, r[2] * k, 0.03 * k, c, 2.6))
				rings[-1].bones = PackedInt32Array([RigBones.HEAD, 0, 0, 0])
			var ridge := func(a: float, _n: int, _p: Vector3) -> float: return 0.020 * k * exp(-pow((a - PI / 2.0) / 0.16, 2.0))
			m.tube(rings, 20, true, true, ridge)
			for side: float in [-1.0, 1.0]:
				m.box(at + Vector3(side * 0.034, 0.108, -0.105) * k, Vector3(0.022, 0.0075, 0.012) * k, Color(0.03, 0.02, 0.03), RigBones.HEAD, Basis(Vector3.UP, -side * 0.42) * Basis(Vector3.BACK, side * 0.38))
				m.box(at + Vector3(side * 0.035, 0.107, -0.1125) * k, Vector3(0.013, 0.0028, 0.008) * k, glow, RigBones.HEAD, Basis(Vector3.UP, -side * 0.42) * Basis(Vector3.BACK, side * 0.38), 1.0, 1.0)
				m.box(at + Vector3(side * 0.046, 0.050, -0.098) * k, Vector3(0.005, 0.034, 0.008) * k, t, RigBones.HEAD, Basis(Vector3.UP, -side * 0.6) * Basis(Vector3.BACK, side * 0.35))
				m.lock(at + Vector3(side * 0.052, 0.185, -0.045) * k, Vector3(side * 0.9, 0.75, -0.15), 0.21 * k, 0.026 * k, t, PackedInt32Array([RigBones.HEAD, 0, 0, 0]), PackedFloat32Array([1, 0, 0, 0]), -1.1, 0.9, 6, 7)
		"machine":                                            # a helmet with a light band
			var rings: Array[RigMesh.Ring] = []
			for r: Array in [[-0.035, 0.050, 0.070, 0.050], [-0.005, 0.072, 0.098, 0.070], [0.060, 0.084, 0.104, 0.095], [0.130, 0.090, 0.104, 0.110], [0.190, 0.084, 0.086, 0.104], [0.235, 0.056, 0.050, 0.070], [0.250, 0.030, 0.026, 0.036]]:
				rings.append(RigMesh.ring(at + Vector3(0, r[0], 0) * k, r[1] * k, r[2] * k, r[3] * k, c, 3.2))
				rings[-1].bones = PackedInt32Array([RigBones.HEAD, 0, 0, 0])
			m.tube(rings, 20, true, true)
			m.box(at + Vector3(0, 0.112, -0.092) * k, Vector3(0.066, 0.017, 0.020) * k, Color(0.03, 0.04, 0.05), RigBones.HEAD)
			m.box(at + Vector3(0, 0.112, -0.104) * k, Vector3(0.052, 0.0055, 0.011) * k, glow, RigBones.HEAD, Basis.IDENTITY, 1.0, 1.0)
			m.box(at + Vector3(0, 0.030, -0.090) * k, Vector3(0.030, 0.022, 0.022) * k, t, RigBones.HEAD)
			for side: float in [-1.0, 1.0]:
				m.box(at + Vector3(side * 0.095, 0.105, 0.005) * k, Vector3(0.014, 0.036, 0.036) * k, t, RigBones.HEAD)
				m.box(at + Vector3(side * 0.104, 0.205, 0.030) * k, Vector3(0.005, 0.085, 0.012) * k, c.darkened(0.3), RigBones.HEAD, Basis(Vector3.RIGHT, 0.35))
		"half":                                               # cloth over nose and mouth
			var rings: Array[RigMesh.Ring] = []
			for y: float in [-0.012, 0.004, 0.025, 0.050, 0.068, 0.082]:
				var g: Vector3 = on_head(0.0, y, 0.006, false) - at
				rings.append(RigMesh.ring(at + Vector3(0, y, 0) * k, g.x + 0.002, (0.103 + 0.012 * smoothstep(0.02, 0.07, y)) * k, (0.06 + maxf(y, 0.0) * 0.55) * k, c, 2.0))
				rings[-1].bones = PackedInt32Array([RigBones.HEAD, 0, 0, 0])
			m.tube(rings, 20, true, false)
			_eyes()
	match look.get("hat", ""):
		"wide":
			var straw: Color = s.col("hat_color", Color(0.72, 0.58, 0.32))
			var rings: Array[RigMesh.Ring] = []
			for r: Array in [[0.150, 0.075], [0.166, 0.235], [0.170, 0.300], [0.180, 0.300], [0.205, 0.200], [0.248, 0.100], [0.285, 0.040], [0.297, 0.004]]:
				rings.append(RigMesh.ring(at + Vector3(0, r[0], 0.008) * k, r[1] * k, r[1] * k, r[1] * k, straw.darkened(0.35 if r[0] < 0.168 else 0.0)))
				rings[-1].shade = 0.5 if r[0] < 0.168 else 1.0
				rings[-1].bones = PackedInt32Array([RigBones.HEAD, 0, 0, 0])
				rings[-1].side = Basis(Vector3.RIGHT, 0.10) * Vector3.RIGHT
				rings[-1].front = Basis(Vector3.RIGHT, -0.10) * Vector3.FORWARD
			m.tube(rings, 26, false, false)
		"band":                                               # a cloth around the brow
			var pts: Array[RigMesh.Ring] = []
			for y: float in [0.146, 0.150, 0.172, 0.176]:
				var g: Vector3 = on_head(0.0, y, 0.018 if y > 0.147 and y < 0.175 else 0.002, false) - at
				var fr: Vector3 = at - on_head(PI / 2.0, y, 0.018 if y > 0.147 and y < 0.175 else 0.002, false)
				var ba: Vector3 = on_head(-PI / 2.0, y, 0.020 if y > 0.147 and y < 0.175 else 0.002, false) - at
				pts.append(RigMesh.ring(at + Vector3(0, y, 0) * k, g.x, fr.z, ba.z, t))
				pts[-1].bones = PackedInt32Array([RigBones.HEAD, 0, 0, 0])
			m.tube(pts, 22, false, false)
