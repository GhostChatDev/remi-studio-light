class_name ShfFit
extends RefCounted
## Gives the moves of ShfMoves to any body with human bones: a Skeleton3D from a .glb of your own, whatever its bones are called and wherever it looks.
##   var fit := ShfFit.new(skeleton)                      finds the bones by their names (Godot's own names, the usual ones of modelling programs, .L/_l/Left)
##   if fit.missing.is_empty():                           else say them: ShfFit.new(skeleton, {"upperarm.l": "my_left_arm"})
##       player.add_animation_library("shf", fit.library(player.get_node(player.root_node), ["Idle", "Running_A"]))
##       player.play("shf/Running_A", 0.15)
## Every bone turns as the animator turned it, measured from a body with its arms held out, and the feet are put where his stood, so they do not slide.
## Plainly: bones that no word fits stay at rest (fingers, twist bones, tails); a body that is no standing human (four legs, very short arms) looks wrong;
## moves in which both hands hold one thing are only right on a body whose arms are about as long as its trunk.

## Bone of the moves -> words that its name may have. The first bone that fits is taken, parents before children.
const WORDS: Dictionary = {
	"hips": ["hips", "pelvis", "hip"], "spine": ["spine", "spine1", "spine01", "abdomen", "torso"], "chest": ["upperchest", "chest", "spine2", "spine02", "spine03", "spine3", "ribs"], "head": ["head"],
	"upperarm": ["upperarm", "uparm", "uarm", "arm", "shoulder"], "lowerarm": ["lowerarm", "forearm", "farm", "elbow"], "hand": ["hand", "wrist"],
	"upperleg": ["upperleg", "thigh", "upleg", "leg"], "lowerleg": ["lowerleg", "shin", "calf", "knee", "leg"], "foot": ["foot", "ankle"], "toes": ["toes", "toebase", "toe", "ball"],
}
const NEEDED: Array[String] = ["hips", "chest", "head", "upperarm.l", "upperarm.r", "lowerarm.l", "lowerarm.r", "hand.l", "hand.r", "upperleg.l", "upperleg.r", "lowerleg.l", "lowerleg.r", "foot.l", "foot.r"]
const NEXT: Dictionary = {"upperarm": "lowerarm", "lowerarm": "hand", "upperleg": "lowerleg", "lowerleg": "foot"}      # a limb points there
const KEYS_A_SECOND: float = 30.0

var skeleton: Skeleton3D
var bones: Dictionary = {}           ## bone of the moves -> index here
var missing: Array[String] = []      ## without these it can not be done

var _role: Dictionary = {}           # index here -> bone of the moves
var _rest: Array[Transform3D] = []   # of this skeleton, from its own middle
var _ready: Dictionary = {}          # index -> how it is turned when the body stands like the rig of the moves at rest
var _to: Basis                       # from the space of the moves into the space of this skeleton
var _size: float = 1.0               # legs of this body against those of the moves
var _own: Dictionary[String, Transform3D] = {}      # rest of the rig of the moves


func _init(a_skeleton: Skeleton3D, by_hand: Dictionary = {}) -> void:
	skeleton = a_skeleton
	for i in skeleton.get_bone_count():
		_rest.append(skeleton.get_bone_global_rest(i))
	for bone: String in ShfMoves.bones():
		var up := ShfMoves.parent_of(bone)
		_own[bone] = _own[up] * ShfMoves.rest_of(bone) if up != "" else ShfMoves.rest_of(bone)
	for bone: String in WORDS:
		for side: String in ([".l", ".r"] if _own.has(bone + ".l") else [""]):
			var i := skeleton.find_bone(by_hand[bone + side]) if by_hand.has(bone + side) else _search(bone, side)
			if i >= 0:
				bones[bone + side] = i
				_role[i] = bone + side
	for bone in NEEDED:
		if not bones.has(bone):
			missing.append(bone)
	if missing.is_empty():
		_measure()


## Names are compared without case, signs, "mixamorig" and the like; the side is taken off first.
func _search(bone: String, side: String) -> int:
	for word: String in WORDS[bone]:
		for i in skeleton.get_bone_count():
			if not _role.has(i) and _plain(skeleton.get_bone_name(i)) == [word, side]:
				return i
	return -1


static func _plain(name: String) -> Array:
	var side := ""
	var text := name.get_slice(":", name.get_slice_count(":") - 1).to_snake_case()
	var parts := Array(text.replace(".", "_").replace("-", "_").replace(" ", "_").split("_", false))
	for word: String in ["mixamorig", "def", "bip", "01"]:
		if parts.size() > 1 and parts[0] == word:
			parts.pop_front()
	for word: String in ["left", "l", "right", "r"]:
		if word in parts and side == "":
			parts.erase(word)
			side = "." + word[0]
	return ["".join(parts), side]


func _measure() -> void:
	var left := (_rest[bones["upperarm.l"]].origin - _rest[bones["upperarm.r"]].origin).normalized()
	var up := (_rest[bones.head].origin - _rest[bones.hips].origin).normalized()
	up = (up - left * up.dot(left)).normalized()
	_to = Basis(left, up, left.cross(up))
	_size = absf(up.dot(_rest[bones["upperleg.l"]].origin - _sole())) / _own["upperleg.l"].origin.y
	for i: int in _role:
		var part: String = _role[i].get_slice(".", 0)
		var turn := _rest[i].basis.orthonormalized()
		if part == "hand":                             # goes with its forearm
			turn = _lift(_role[i].replace("hand", "lowerarm")) * turn
		elif NEXT.has(part):
			turn = _lift(_role[i]) * turn
		_ready[i] = turn


func _sole() -> Vector3:
	var up := _to.y
	var out := _rest[bones["foot.l"]].origin
	if bones.has("toes.l") and up.dot(_rest[bones["toes.l"]].origin - out) < 0.0:
		out += up * up.dot(_rest[bones["toes.l"]].origin - out)
	return out - up * 0.026 * _rest[bones.hips].origin.distance_to(_rest[bones["foot.l"]].origin) / 0.52


## The turn that lays a limb of this body the way it lies on the rig of the moves at rest: arms straight out, legs down.
func _lift(bone: String) -> Basis:
	var next := bone.replace(bone.get_slice(".", 0), NEXT[bone.get_slice(".", 0)])
	var here := (_rest[bones[next]].origin - _rest[bones[bone]].origin).normalized()
	var there := (_to * (_own["wrist" + next.right(2) if next.begins_with("hand") else next].origin - _own[bone].origin)).normalized()
	return Basis(Quaternion(here, there))


## The moves as an AnimationLibrary for an AnimationPlayer whose root is `root`. About 5 ms for each second of motion: while loading.
func library(root: Node, moves: Array) -> AnimationLibrary:
	var out := AnimationLibrary.new()
	var path := str(root.get_path_to(skeleton))
	for move: String in moves:
		var from := ShfMoves.LIBRARY.get_animation(move)
		var to := Animation.new()
		to.length = from.length
		to.loop_mode = from.loop_mode
		var tracks: Dictionary = {}
		for i: int in _role:
			tracks[i] = to.add_track(Animation.TYPE_ROTATION_3D)
			to.track_set_path(tracks[i], "%s:%s" % [path, skeleton.get_bone_name(i)])
		var place := to.add_track(Animation.TYPE_POSITION_3D)
		to.track_set_path(place, "%s:%s" % [path, skeleton.get_bone_name(bones.hips)])
		var n := maxi(ceili(from.length * KEYS_A_SECOND), 1)
		for k in n + 1:
			var at := from.length * k / n
			var pose := solve(ShfMoves.pose(move, at))
			for i: int in _role:
				to.rotation_track_insert_key(tracks[i], at, pose[i].basis.get_rotation_quaternion())
			to.position_track_insert_key(place, at, pose[bones.hips].origin)
		out.add_animation(move, to)
	return out


## One pose for this body: index -> transform against the parent bone.
func solve(pose: Dictionary) -> Dictionary:
	var all: Array[Transform3D] = []
	var out: Dictionary = {}
	var legs: Dictionary = {}
	for i in _rest.size():
		var up := skeleton.get_bone_parent(i)
		var above := all[up] if up >= 0 else Transform3D()
		var here := above * skeleton.get_bone_rest(i)
		if _role.has(i):
			var bone: String = _role[i]
			here.basis = _turned(pose, bone) * (_ready[i] as Basis) * Basis.from_scale(_rest[i].basis.get_scale())
			if bone == "hips":
				here.origin = _hips(pose, here.basis)
			elif bone.begins_with("upperleg"):
				legs[bone.right(2)] = _leg(pose, bone.right(2), here.origin)
			if legs.has(bone.right(2)) and bone.get_slice(".", 0) in ["upperleg", "lowerleg"]:
				here.basis = legs[bone.right(2)][0 if bone.begins_with("upper") else 1] * Basis.from_scale(_rest[i].basis.get_scale())
		all.append(here)
		out[i] = above.affine_inverse() * here
	return out


## How the animator turned a bone against its rest, in the space of this skeleton.
func _turned(pose: Dictionary, bone: String) -> Basis:
	bone = bone.replace("hand.", "handslot.")            # what it holds counts
	return _to * (pose[bone].basis as Basis).orthonormalized() * (_own[bone].basis as Basis).orthonormalized().transposed() * _to.transposed()


## The hips are as high as the legs of this body allow: the middle of the two hip joints goes where that of the moves is, times the size.
func _hips(pose: Dictionary, turn: Basis) -> Vector3:
	var middle: Vector3 = (pose["upperleg.l"].origin + pose["upperleg.r"].origin) * 0.5
	var at_rest := (_rest[bones["upperleg.l"]].origin + _rest[bones["upperleg.r"]].origin) * 0.5
	var offset := _rest[bones.hips].basis.inverse() * (at_rest - _rest[bones.hips].origin)
	return _floor() + _to * middle * _size - turn * offset


func _floor() -> Vector3:
	var middle := (_rest[bones["upperleg.l"]].origin + _rest[bones["upperleg.r"]].origin) * 0.5
	return middle - _to.y * _size * _own["upperleg.l"].origin.y


## Thigh and shin so that the ankle comes to where the animator had it, the knee to the same side: two turns.
func _leg(pose: Dictionary, side: String, from: Vector3) -> Array[Basis]:
	var thigh: int = bones["upperleg" + side]
	var shin: int = bones["lowerleg" + side]
	var foot: int = bones["foot" + side]
	var upper := _rest[thigh].origin.distance_to(_rest[shin].origin)
	var lower := _rest[shin].origin.distance_to(_rest[foot].origin)
	# A planted foot stays where it is while the hips turn over it: the narrower stance is taken from the heading of the foot.
	var turn := _to.transposed() * _turned(pose, "foot" + side) * _to
	var heading := Basis(Vector3.UP, atan2(-turn.x.z, turn.x.x))
	var rest_foot := _to.transposed() * (_rest[foot].origin - _floor())
	var goal: Vector3 = _floor() + _to * (pose["foot" + side].origin * _size + heading * (rest_foot - _own["foot" + side].origin * _size))
	var way := goal - from
	var long := clampf(way.length(), absf(upper - lower) + 0.01, (upper + lower) * 0.998)
	var dir := way.normalized()
	var knee: Vector3 = _to * (pose["lowerleg" + side].origin - pose["upperleg" + side].origin)
	var out := (knee - dir * knee.dot(dir)).normalized()
	var c := clampf((upper * upper + long * long - lower * lower) / (2.0 * upper * long), -1.0, 1.0)
	var a := dir * c + out * sqrt(1.0 - c * c)
	var b := (dir * long - a * upper).normalized()
	var axis := dir.cross(out)
	var turns: Array[Basis] = []
	for one: Array in [[thigh, shin, a], [shin, foot, b]]:
		var rest_way := (_rest[one[1]].origin - _rest[one[0]].origin).normalized()
		var rest_axis := _to * Vector3(-1, 0, 0)
		rest_axis = (rest_axis - rest_way * rest_axis.dot(rest_way)).normalized()
		turns.append(Basis(one[2], axis, one[2].cross(axis)) * Basis(rest_way, rest_axis, rest_way.cross(rest_axis)).transposed() * _rest[one[0]].basis.orthonormalized())
	return turns
