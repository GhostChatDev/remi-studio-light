class_name RigBody3
extends Node3D
## One person: a skeleton, one skinned mesh and motion by clip name.
##   var b := RigBody3.build(RigLooks.ALL["ren_hale"]); add_child(b)
##   b.pose("jab_l", "startup", 0.5)      once per step of 1/60 s; blends by itself when the clip changes
## Feet at y 0, faces -Z, metres.

const BLEND_STEPS: int = 4          ## between clips that are close to each other
const BLEND_HIT: int = 3            ## into a "stun" clip: a hit must snap
const BLEND_HIT_MOST: int = 5       ## and never slower than this, unless the body has to turn over
const BLEND_MOST: int = 14          ## from lying to standing and the like
const SHADER: Shader = preload("res://kit/rig/rig_body.gdshader")

var look: Dictionary
var bones: RigBones
var skeleton: Skeleton3D
var skin: MeshInstance3D
var material: ShaderMaterial
## true = the other stance: right side forward
var mirrored: bool = false
var clip: String = ""
var phase: String = ""
var at: float = 0.0
## The own way of standing and moving of one person: func(clip, phase, t, pose: PackedVector3Array), changes the pose a clip asks for.
var style: Callable

var _pose: RigPose
var _next := PackedVector3Array()    ## what the clip asks for
var _shown := PackedVector3Array()   ## what was shown last
var _gap := PackedVector3Array()     ## shown minus asked, at the start of a blend
var _blend: int = 0
var _blend_all: int = 0
var _was_mirrored: bool = false
var _tails: Array[RigTails.Chain] = []
var _prop: Node3D
var _prop_tip := Vector3.ZERO
var _hand_goal: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _hand_pull: float = 0.0          ## 0 = hands as the clip has them, 1 = at the goals
static var _meshes: Dictionary[int, ArrayMesh] = {}


static func build(a_look: Dictionary) -> RigBody3:
	var b := RigBody3.new()
	b.look = a_look
	b.bones = RigBones.make(a_look)
	b._pose = RigPose.new(b.bones)
	for a: PackedVector3Array in [b._next, b._shown, b._gap]:
		a.resize(RigPose.COUNT)
	b._next.resize(RigPose.COUNT)
	b._shown.resize(RigPose.COUNT)
	b._gap.resize(RigPose.COUNT)
	b._tails = RigTails.plan(a_look, b.bones)
	b._make_skeleton()
	var key: int = hash(a_look)
	if not _meshes.has(key):
		_meshes[key] = RigSkin.build(a_look, b.bones).commit()
	b.skin = MeshInstance3D.new()
	b.skin.mesh = _meshes[key]
	b.material = ShaderMaterial.new()
	b.material.shader = SHADER
	b.material.set_shader_parameter("shine", float(a_look.get("shine", 0.0)))
	b.skin.material_override = b.material
	b.skeleton.add_child(b.skin)
	b.skin.skin = b.skeleton.create_skin_from_rest_transforms()
	b.skin.skeleton = NodePath("..")
	b.skin.custom_aabb = AABB(Vector3(-1.6, -0.4, -1.6), Vector3(3.2, 3.0, 3.2))
	b.snap("guard_idle", "loop", 0.0)
	return b


func _make_skeleton() -> void:
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton"
	add_child(skeleton)
	for i in RigBones.COUNT:
		_bone(RigBones.NAMES[i], RigBones.PARENTS[i], bones.offset[i])
	for c: RigTails.Chain in _tails:
		for i in c.points.size() - 1:
			_bone("%s_%d" % [c.name, i], c.parent if i == 0 else c.first + i - 1, c.points[i] - (bones.rest[c.parent] if i == 0 else c.points[i - 1]))


func _bone(id: String, parent: int, offset: Vector3) -> void:
	var i: int = skeleton.add_bone(id)
	skeleton.set_bone_parent(i, parent)
	skeleton.set_bone_rest(i, Transform3D(Basis.IDENTITY, offset))
	skeleton.set_bone_pose_position(i, offset)


## Shows a clip at a place t (0..1) of a phase ("loop", "startup", "active", "recovery", "stun"). Call it once per step.
## A move runs on without blending from startup to active, so the limb is fully out on the first active step.
func pose(a_clip: String, a_phase: String, t: float) -> void:
	RigClips.sample(a_clip, a_phase, t, _next)
	if style.is_valid():
		style.call(a_clip, a_phase, t, _next)
	if mirrored:
		RigPose.mirror(_next)
	if a_clip != clip or mirrored != _was_mirrored or _goes_back(a_phase, t):
		_start_blend(RigClips.kind(a_clip) == "stun")
	_remember(a_clip, a_phase, t)
	if _blend < _blend_all:
		_blend += 1
		var x: float = float(_blend) / _blend_all
		var k: float = (1.0 - x) * (1.0 - x) if _blend_all <= BLEND_HIT_MOST else 1.0 - x * x * (3.0 - 2.0 * x)
		for i in RigPose.COUNT:
			_shown[i] = _next[i] + _gap[i] * k
	else:
		for i in RigPose.COUNT:
			_shown[i] = _next[i]
	_apply()


## The same at once, without blending: for the start of a round or a camera cut.
func snap(a_clip: String, a_phase: String, t: float) -> void:
	RigClips.sample(a_clip, a_phase, t, _next)
	if style.is_valid():
		style.call(a_clip, a_phase, t, _next)
	if mirrored:
		RigPose.mirror(_next)
	_remember(a_clip, a_phase, t)
	_blend = 0
	_blend_all = 0
	for i in RigPose.COUNT:
		_shown[i] = _next[i]
	_pose.solve(_shown)
	var world: Transform3D = _world()
	for c: RigTails.Chain in _tails:
		RigTails.rest(c, _pose, world)
	_apply()


func _remember(a_clip: String, a_phase: String, t: float) -> void:
	clip = a_clip
	phase = a_phase
	at = t
	_was_mirrored = mirrored


## Where SprBake takes its pictures of a clip.
func key_places(a_clip: String, a_phase: String, n: int) -> PackedFloat32Array:
	return RigPlaces.of(a_clip, a_phase, n)


## A move that starts again, or a hit after a hit.
func _goes_back(a_phase: String, t: float) -> bool:
	if a_phase == "loop":
		return false
	if a_phase == phase:
		return t < at - 0.001
	return RigClips.PHASES.find(a_phase) < RigClips.PHASES.find(phase)


func _start_blend(hit: bool) -> void:
	var far: float = 0.0
	var turned: float = 0.0
	for i in RigPose.COUNT:
		var d: Vector3 = _shown[i] - _next[i]
		match i:
			RigPose.R, RigPose.S, RigPose.C, RigPose.H, RigPose.LR, RigPose.RR, RigPose.LT, RigPose.RT:
				d -= (d / 360.0).round() * 360.0
				if i <= RigPose.C:
					turned += d.length()
			RigPose.P, RigPose.LF, RigPose.RF, RigPose.LH, RigPose.RH:
				far = maxf(far, d.length() / 0.10)
		_gap[i] = d
	far = maxf(far, turned / 10.0) * (0.6 if hit else 1.0)
	_blend = 0
	_blend_all = clampi(int(ceil(far)), BLEND_HIT if hit else BLEND_STEPS, BLEND_HIT_MOST if hit and _gap[RigPose.R].length() < 75.0 else BLEND_MOST)


func _world() -> Transform3D:
	return global_transform if is_inside_tree() else transform


## Puts both hands to places in the world, on top of any clip: carrying, a wheel, a rail. Set it before pose(), each step;
## amount 0 lets go. Arms do not grow: what is too far away is only pointed at.
func hands(left: Vector3, right: Vector3, amount: float) -> void:
	_hand_goal = [left, right]
	_hand_pull = clampf(amount, 0.0, 1.0)


## `miss` is how far the fists were off the goals after the first try.
func _with_hands(miss: Array[Vector3]) -> PackedVector3Array:
	var ch: PackedVector3Array = _shown.duplicate()
	var home: Transform3D = _world().affine_inverse()
	var chest: Basis = _pose.turn[RigBones.CHEST].transposed()
	for side: int in 2:
		var way: float = -1.0 if side == 0 else 1.0
		var wrist: Vector3 = home * _hand_goal[side]
		wrist -= (wrist - _pose.joint("shoulder_l" if side == 0 else "shoulder_r")).normalized() * 0.07 * bones.hand + miss[side]
		var own: Vector3 = chest * (wrist - _pose.place[RigBones.CHEST]) - Vector3(way * RigBones.SHOULDER_X * bones.wide, 0, 0) - bones.shoulder_line()
		ch[RigPose.LH + side * 3] = ch[RigPose.LH + side * 3].lerp(own / bones.arm, _hand_pull)
		ch[RigPose.LE + side * 3] = ch[RigPose.LE + side * 3].lerp(Vector3(way * 0.8, -1.0, 0.3), _hand_pull)
		ch[RigPose.LR + side * 3] = ch[RigPose.LR + side * 3].lerp(Vector3.ZERO, _hand_pull)
	ch[RigPose.G] = ch[RigPose.G].lerp(Vector3(0.9, 0.9, 0), _hand_pull)
	return ch


func _apply() -> void:
	_pose.solve(_shown)
	if _hand_pull > 0.0:
		_pose.solve(_with_hands([Vector3.ZERO, Vector3.ZERO]))
		var home: Transform3D = _world().affine_inverse()
		_pose.solve(_with_hands([_pose.joint("hand_l") - home * _hand_goal[0], _pose.joint("hand_r") - home * _hand_goal[1]]))
	skeleton.set_bone_pose_position(0, _pose.hips_at)
	var turns: Array[Quaternion] = _pose.local
	for i in RigBones.COUNT:
		skeleton.set_bone_pose_rotation(i, turns[i])
	if not _tails.is_empty():
		var world: Transform3D = _world()
		for c: RigTails.Chain in _tails:
			RigTails.step(c, _pose, world, skeleton)


## World place of "hand_l", "hand_r", "foot_l", "foot_r", "head", "chest", "hips", also "elbow_l", "knee_r", "shoulder_l" and "tip" (end of the held thing).
func joint(id: String) -> Vector3:
	if id == "tip":
		if _prop == null:
			id = "hand_r"
		else:
			return _world() * (_pose.place[RigBones.HAND_R] + _pose.turn[RigBones.HAND_R] * _prop_tip)
	return _world() * _pose.joint(id)


## The solved pose, to ask for angles or bones.
func solved() -> RigPose:
	return _pose


## A flash over the whole body, 0..1.
func flash(amount: float, color: Color = Color.WHITE) -> void:
	material.set_shader_parameter("flash", amount)
	material.set_shader_parameter("flash_color", color)


## Puts "sword", "blaster" or "" (nothing) into the right hand. The left hand if the body is mirrored is not served.
func hold(kind: String, color: Color = Color(0.85, 0.90, 0.98)) -> void:
	if _prop != null:
		_prop.queue_free()
		_prop = null
	if kind == "":
		return
	var made: RigProp = RigProp.make(kind, color, bones.hand)
	_take(made, made.tip)


## Puts a game's own thing into the right hand like a sword: its -Z runs out of the fist on the thumb side. `tip` is its far end, for joint("tip") and trails.
func hold_own(thing: Node3D, tip: Vector3) -> void:
	hold("")
	thing.transform = RigProp.grip("sword", bones.hand) * thing.transform
	_take(thing, tip)


func _take(thing: Node3D, tip: Vector3) -> void:
	var hook := BoneAttachment3D.new()
	skeleton.add_child(hook)
	hook.bone_idx = RigBones.HAND_R
	hook.add_child(thing)
	_prop = hook
	_prop_tip = thing.transform * tip
