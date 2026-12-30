class_name GamePerson
extends Node3D
## One body from clay pieces. The legs go where he walks, the rest looks where he aims. Every bend is worked out here, 60 steps a second.
const WALKS := {"ranger": [2.15, 38.0], "skink": [2.0, 36.0], "nipper": [1.5, 48.0], "boiler": [1.6, 22.0]}      # metres in two steps, degrees a leg swings
const BIG := 1.14                        # a little bigger than the rules have them, so that one reads them on a phone
var kind := ""
var part: Dictionary = {}
var home: Dictionary = {}
var mats: Array[ShaderMaterial] = []
var legs := 0.0                          # where the legs point
var gone := 0.0                          # way walked
var low := 0.0                           # 0 stands, 1 sneaks
var kick := 0.0                          # the shot throws the arm back
var white := 0.0
var pop := 0.0
var lean := Vector2.ZERO                 # a hit bends him
var blow := 0.0                          # 1 at the moment of a strike
var ready_ := 0.0                        # he shows that an attack comes
var fall := -1.0
var fall_way := Vector2.ZERO
var t := 0.0


static func make(who: String, shader: Shader) -> GamePerson:
	var p := GamePerson.new()
	p.kind = who
	var body: Node3D = (load("res://art/%s.glb" % who) as PackedScene).instantiate()
	p.add_child(body)
	var m := ShaderMaterial.new()
	m.shader = shader
	p.mats.append(m)
	for c: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		c.material_override = m
		p.part[str(c.name)] = c
		p.home[str(c.name)] = c.position
	p.t = randf() * 9.0
	return p


func show_(at: Vector2, face: Vector2, went: Vector2, sneaks: bool, dizzy: bool) -> void:
	t += 1.0 / 60.0
	if fall >= 0.0:
		_falls()
		return
	position = Vector3(at.x, 0, at.y)
	var speed := went.length()
	gone += speed / 60.0
	var look := atan2(-face.x, -face.y)
	var walk := atan2(-went.x, -went.y) if speed > 0.2 else look
	var back := absf(angle_difference(look, walk)) > 1.75
	if back:
		walk += PI
	legs = lerp_angle(legs, clampf(angle_difference(look, walk), -1.1, 1.1) if speed > 0.2 else 0.0, 0.25)
	rotation.y = lerp_angle(rotation.y, look, 0.55)
	low = move_toward(low, 1.0 if sneaks else 0.0, 0.12)
	kick *= 0.80
	white = maxf(white - 0.25, 0.0)
	pop *= 0.82
	blow = maxf(blow - 0.09, 0.0)
	lean *= 0.86
	var w: Array = WALKS[kind]
	var u: float = gone / w[0] * TAU * (-1.0 if back else 1.0)
	var go := clampf(speed / 2.2, 0.0, 1.0)
	var swing: float = deg_to_rad(w[1]) * go * (0.7 if sneaks else 1.0)
	var breath := sin(t * 2.4) * 0.012
	var bob := absf(cos(u)) * 0.075 * go * (1.6 if kind == "nipper" else 1.0)
	var down := -0.20 * low
	for k: float in [-1.0, 1.0]:
		var leg: Node3D = part["leg_l" if k < 0 else "leg_r"]
		var s := sin(u) * k
		leg.position = home["leg_l" if k < 0 else "leg_r"] + Vector3(0, down * 0.75 + maxf(cos(u) * k, 0.0) * 0.10 * go, 0)
		leg.basis = Basis(Vector3.UP, legs) * Basis(Vector3.RIGHT, s * swing + low * (0.35 * k)) * Basis.from_scale(Vector3(1, 1.0 - 0.28 * low, 1))
	var tilt := Basis(Vector3.UP, sin(u) * -0.10 * go) * Basis(Vector3.RIGHT, -0.10 * go - 0.30 * low + lean.y + ready_ * 0.16) * Basis(Vector3.FORWARD, lean.x + sin(u) * 0.05 * go)
	if dizzy:
		tilt = Basis(Vector3.UP, sin(t * 5.0) * 0.35) * Basis(Vector3.FORWARD, sin(t * 3.7) * 0.18) * tilt
	var hip: Vector3 = home.hips + Vector3(0, down + bob, 0)
	part.hips.transform = Transform3D(Basis(Vector3.UP, legs * 0.5), hip)
	for n: String in ["chest", "head", "arm_l", "arm_r"]:
		var node: Node3D = part[n]
		var b := tilt
		var rel: Vector3 = home[n] - home.hips
		if n == "head":
			b = Basis(Vector3.RIGHT, 0.16 * low + 0.05 * go - lean.y * 0.6) * tilt
			rel.y += breath
		elif n.begins_with("arm"):
			var k := -1.0 if n == "arm_l" else 1.0
			if kind == "nipper":
				b = tilt * Basis(Vector3.RIGHT, sin(u) * k * 0.4 * go + (ready_ * 1.3 - blow * 1.7))
			elif n == "arm_r":
				b = tilt * Basis(Vector3.RIGHT, kick * 0.55 - ready_ * 0.12 - blow * 1.0)
				rel.z += kick * 0.10
			else:
				b = tilt * Basis(Vector3.RIGHT, sin(u) * 0.12 * go)
		else:
			rel.y += breath * 0.5
		node.transform = Transform3D(b, hip + tilt * rel)
	scale = Vector3(1.0 + pop * 0.20, 1.0 - pop * 0.18, 1.0 + pop * 0.20) * BIG
	mats[0].set_shader_parameter("flash", white * 0.7)


func die(way: Vector2) -> void:
	fall = 0.0
	fall_way = way
	white = 1.0


## Thrown back over his heels, one bounce, lies, sinks into the sand.
func _falls() -> void:
	fall += 1.0 / 60.0
	white = maxf(white - 0.12, 0.0)
	mats[0].set_shader_parameter("flash", white * 0.7)
	var u := minf(fall / 0.42, 1.0)
	var over := 1.0 - (1.0 - u) * (1.0 - u)
	var bounce := maxf(sin(clampf((fall - 0.42) / 0.22, 0.0, 1.0) * PI), 0.0) * 0.12
	var push := fall_way * (0.045 if fall < 0.45 else 0.0) * (1.0 - u * 0.6)
	position += Vector3(push.x, 0, push.y)
	var axis := Vector3(fall_way.y, 0, -fall_way.x).normalized()
	if axis.length() < 0.5:
		axis = Vector3.RIGHT
	var turn := Basis(axis, over * 1.50)
	if fall < 0.02:
		_yaw = rotation.y
	basis = turn * Basis(Vector3.UP, _yaw) * Basis.from_scale(Vector3.ONE * BIG)
	position.y = sin(u * PI) * 0.35 + bounce + 0.16 * over - maxf(fall - 2.2, 0.0) * 0.5
	if kind != "boiler":
		part.head.basis = Basis(Vector3.RIGHT, -0.4 * over)
	part.arm_l.basis = Basis(Vector3.FORWARD, 0.9 * over)
	part.arm_r.basis = Basis(Vector3.FORWARD, -0.9 * over)
	part.leg_l.basis = Basis(Vector3.RIGHT, 0.5 * over)
	part.leg_r.basis = Basis(Vector3.RIGHT, 0.15 * over)


var _yaw := 0.0
