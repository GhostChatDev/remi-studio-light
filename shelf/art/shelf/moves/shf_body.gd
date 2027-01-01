class_name ShfBody
extends Node3D
## A body from the shelf that plays the moves of ShfMoves. Feet at 0, looks along -Z like every body of the studio, 2.2 m high with its big head.
##   var b := ShfBody.make(load("res://art/shelf/knight/Knight.glb")); add_child(b)
##   b.hold(["1H_Sword", "Round_Shield"])          of what it carries only this is seen; b.things() has the names
##   b.play("1H_Melee_Attack_Chop")                goes on by itself, 60 steps a second; `struck` comes with the contact, `done` at the end
## Or the rules lead and the picture follows, the same three calls as RigBody3 (so SprBake can make pixel sprites of it too):
##   b.pose("1H_Melee_Attack_Chop", "startup", 0.5)     once per step: startup and active and recovery are as long as YOUR attack says

signal struck(joint: String)         ## joint(joint) says where, in the picture of this very step
signal done(move: String)

const BLEND: int = 7                 ## steps from one move to another
const GRIPS: Dictionary = {          ## how the maker of the bodies lays them into the hand
	"shield": Transform3D(Basis.IDENTITY, Vector3(0, 0.017, 0.156)),
	"crossbow": Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)), Vector3(-0.105, -0.01, 0)),
	"spellbook": Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)), Vector3(0, 0.145, 0)),
}

var skeleton: Skeleton3D
var move: String = ""
var at: float = 0.0                  ## seconds in the move
var speed: float = 1.0
## true: goes on by itself. pose() and snap() turn it off; so can a game that freezes hits and calls step() itself.
var auto: bool = true
## Own proportions, 1 = as it came: head (size), hands (size), arms, legs, torso (length), wide (shoulders). Set it with shape().
var build: Dictionary = {}

var _bones: Dictionary = {}          # bone -> index in the skeleton
var _slots: Dictionary = {}          # "l", "r" -> what holds things there
var _now: Dictionary = {}
var _from: Dictionary = {}
var _left: int = 0                   # steps of the blend still to go
var _all: int = 1
var _phase: String = ""
var _t: float = 0.0
var _worn: Array[Material] = []      # materials of its own: they must outlive the meshes, or Godot without a screen prints an error


## `scene`: a .glb of the shelf, or any scene with a Skeleton3D whose bones have the names of the rig.
static func make(scene: PackedScene) -> ShfBody:
	var b := ShfBody.new()
	var inside: Node3D = scene.instantiate()
	inside.rotation.y += PI
	b.add_child(inside)
	b.skeleton = inside.find_children("*", "Skeleton3D", true, false)[0]
	for bone: String in ShfMoves.bones():
		b._bones[bone] = b.skeleton.find_bone(bone)
	for side: String in ["l", "r"]:
		for hook: BoneAttachment3D in b.skeleton.find_children("*", "BoneAttachment3D", true, false):
			if hook.bone_name == "handslot." + side:
				b._slots[side] = hook
		if not b._slots.has(side):
			b._slots[side] = BoneAttachment3D.new()
			b.skeleton.add_child(b._slots[side])
			b._slots[side].bone_name = "handslot." + side
	b.hold([])
	b.snap("Idle", "loop", 0.0)
	b.auto = true
	return b


## What the hands can show.
func things() -> Array[String]:
	var out: Array[String] = []
	for side: String in _slots:
		for thing: Node in _slots[side].get_children():
			out.append(str(thing.name))
	return out


## Shows these things and hides every other one: a body comes with all its weapons in the hands at once.
func hold(names: Array) -> void:
	for name: Variant in names:
		if not str(name) in things():
			push_error("this body has no '%s'. It has: %s" % [name, ", ".join(things())])
	for side: String in _slots:
		for thing: Node3D in _slots[side].get_children():
			thing.visible = str(thing.name) in names


## Puts a thing of your own (a .glb of `weapons`, or any other) into a hand, "l" or "r". Its grip is at 0, 0, 0 and its blade runs along +Y;
## shields, crossbows and books are known by their file names. Change what comes back if yours lies wrong.
func give(scene: PackedScene, hand: String = "r") -> Node3D:
	var thing: Node3D = scene.instantiate()
	var file := scene.resource_path.get_file().to_lower()
	thing.rotation.y = PI if hand == "r" else 0.0
	for word: String in GRIPS:
		if word in file:
			thing.transform = GRIPS[word]
	_slots[hand].add_child(thing)
	return thing


## Starts a move; a loop that runs already just goes on.
func play(a_move: String, blend: int = BLEND, a_speed: float = 1.0) -> void:
	auto = true
	speed = a_speed
	if a_move == move and _phase == "" and ShfMoves.loops(a_move):
		return
	_start(a_move, blend)
	at = 0.0
	_phase = ""
	_show()


## One step of 1/60 s. What it tells is told when the pose of this step is on the body.
func step() -> void:
	var before := at
	var now := move
	var long := ShfMoves.steps(move) / ShfMoves.STEPS
	at += speed / ShfMoves.STEPS
	var hits := ShfMoves.blows(move).filter(func(blow: Dictionary) -> bool: return before < blow.hit / ShfMoves.STEPS and at >= blow.hit / ShfMoves.STEPS)
	var ends := at >= long and before < long and not ShfMoves.loops(move)
	if at >= long:
		at = fmod(at, long) if ShfMoves.loops(move) else long
	_show()
	for blow: Dictionary in hits:
		struck.emit(blow.joint)
	if ends and move == now and at == long:            # nobody who heard the blow began another move
		done.emit(move)


## A place t (0..1) in a phase: "loop" for what goes round, "startup", "active" (t 0 is the contact) and "recovery" for a blow. Once per step.
func pose(a_move: String, phase: String, t: float) -> void:
	auto = false
	var back := phase != "loop" and (t < _t - 0.001 if phase == _phase else ShfMoves.PHASES.find(phase) < ShfMoves.PHASES.find(_phase))
	if a_move != move or back:
		_start(a_move, BLEND)
	_phase = phase
	_t = t
	at = ShfMoves.moment(a_move, phase, t)
	_show()


## The same at once, without blending.
func snap(a_move: String, phase: String, t: float) -> void:
	_start(a_move, 0)
	_phase = ""
	pose(a_move, phase, t)


func _start(a_move: String, blend: int) -> void:
	if not ShfMoves.has(a_move):
		push_error("there is no move '%s'. ShfMoves.names(\"Attack\") lists those with that word" % a_move)
		a_move = "Idle"
	move = a_move
	_from = _now.duplicate()
	_all = maxi(blend, 1)
	_left = blend if not _from.is_empty() else 0


func _physics_process(_delta: float) -> void:
	if auto and move != "":
		step()


func _show() -> void:
	var k := 0.0
	if _left > 0:
		var x := 1.0 - float(_left) / _all
		k = 1.0 - x * x * (3.0 - 2.0 * x)
		_left -= 1
	for bone: String in _bones:
		var own := ShfMoves.local(move, bone, at)
		_now[bone] = own.interpolate_with(_from[bone], k) if k > 0.0 else own
	var shown := _now if build.is_empty() else _built()
	for bone: String in _bones:
		if _bones[bone] >= 0:
			skeleton.set_bone_pose(_bones[bone], shown[bone])
	skeleton.force_update_all_bone_transforms()


## Own proportions: shape({"head": 0.75, "legs": 1.5, "arms": 1.2}). The moves stay right, the feet stay on the floor.
func shape(numbers: Dictionary) -> void:
	build = numbers
	_show()


func _built() -> Dictionary:
	var out := _now.duplicate()
	var legs: float = build.get("legs", 1.0)
	for bone: String in out:
		var own: Transform3D = out[bone]
		match bone.get_slice(".", 0):
			"lowerleg", "foot": own.origin *= legs
			"spine", "chest": own.origin *= float(build.get("torso", 1.0))
			"lowerarm", "wrist": own.origin *= float(build.get("arms", 1.0))
			"upperarm": own.origin *= Vector3(build.get("wide", 1.0), 1.0, 1.0)
			"hand": own.basis = own.basis.scaled_local(Vector3.ONE * float(build.get("hands", 1.0)))
			"handslot": own.basis = own.basis.scaled_local(Vector3.ONE / float(build.get("hands", 1.0)))
			"head": own.basis = own.basis.scaled_local(Vector3.ONE * float(build.get("head", 1.0)))
		out[bone] = own
	out.hips.origin *= Vector3(legs, 1.0, legs)
	out.hips.origin.y += _lowest(_now) - _lowest(out)          # the lower leg stays as far from the floor as the animator had it
	return out


## Height of the lowest joint of the two legs.
static func _lowest(pose_now: Dictionary) -> float:
	var low := INF
	for side: String in [".l", ".r"]:
		var here: Transform3D = pose_now.root * pose_now.hips
		for part: String in ["upperleg", "lowerleg", "foot", "toes"]:
			here = here * (pose_now[part + side] as Transform3D)
			low = minf(low, here.origin.y)
	return low


## World place (in the tree) of "hand_l", "hand_r", "foot_l", "foot_r", "head", "chest", "hips" or any bone of the rig, and of "tip_l", "tip_r" (also "tip"),
## the end of what that hand shows. Every name that `struck` sends is one of these.
func joint(id: String) -> Vector3:
	var side := "l" if id.ends_with("_l") else "r"
	var tip := id in ["tip", "tip_l", "tip_r"]
	var bone := "handslot." + side if tip or id.begins_with("hand_") else "toes." + side if id.begins_with("foot_") else id
	if not _bones.has(bone):
		push_error("a body has no joint '%s'. It has: hand_l, hand_r, foot_l, foot_r, tip_l, tip_r, %s" % [id, ", ".join(_bones.keys())])
		bone = "hips"
	var here := skeleton.get_bone_global_pose(_bones[bone])
	var place := here.origin
	if tip:
		for thing: Node3D in _slots[side].get_children():
			if thing.visible:
				place = here * Vector3(0, _top(thing, Transform3D()), 0)
	return (skeleton.global_transform if is_inside_tree() else _to_root(skeleton)) * place


static func _top(node: Node3D, above: Transform3D) -> float:
	var here := above * node.transform
	var top := (here * (node as MeshInstance3D).get_aabb()).end.y if node is MeshInstance3D else 0.0
	for child in node.get_children():
		if child is Node3D:
			top = maxf(top, _top(child, here))
	return top


func _to_root(node: Node3D) -> Transform3D:
	var out := node.transform
	while node.get_parent() != self:
		node = node.get_parent()
		out = node.transform * out
	return transform * out


## Every surface of the body and of what it holds, to give it another picture, another colour or an outline.
func dress(change: Callable) -> void:
	for skin: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		for i in skin.mesh.get_surface_count():
			var own := skin.get_surface_override_material(i)
			if own == null:
				own = skin.mesh.surface_get_material(i).duplicate()
				_worn.append(own)
				skin.set_surface_override_material(i, own)
			change.call(own, str(skin.name))


## Another palette picture: copy the .png beside the .glb, change its colours, and hand it over.
func paint(picture: Texture2D) -> void:
	dress(func(own: Material, _part: String) -> void:
		if own is BaseMaterial3D and own.albedo_texture != null:
			own.albedo_texture = picture)


## The palette picture of a body in other colours. It has 8 x 4 fields, each from light to dark; `colors` says which get a new colour, light and dark stay:
##   knight.paint(ShfBody.recolored(load(".../knight_texture.png"), {Vector2i(3, 0): Color("2b2b38"), Vector2i(0, 1): Color("e0a020")}))
## Knight: 3,0 plate; 7,0 rims; 0,1 cloak and cloth; 6,0 and 5,1 leather; 3,1 weapons; 7,1 dark joints; 2,1 inlay; 0,0 skin; 1,0 hair.
## Rogue: 1,1 cloak; 0,1 shirt; 5,2 gloves; 3,2 trousers; 5,0, 6,0 and 7,1 leather; 3,0 buckles; 3,1 and 2,1 weapons; 0,0 skin; 1,0 hair.
## Skeletons: 1,1 bone; 2,2 cloak and 3,0 plate of the warrior; 5,0 cloak of the minion; 6,0 and 7,0 leather; 7,3 eyes.
static func recolored(picture: Texture2D, colors: Dictionary) -> ImageTexture:
	var image := picture.get_image()
	if image.is_compressed():
		image.decompress()
	image.resize(256, 128, Image.INTERPOLATE_NEAREST)
	for field: Vector2i in colors:
		var box := Rect2i(field * 32, Vector2i(32, 32))
		var middle := maxf(image.get_pixelv(box.position + Vector2i(12, 16)).get_luminance(), 0.05)
		for y in range(box.position.y, box.end.y):
			for x in range(box.position.x, box.end.x):
				var light := image.get_pixel(x, y).get_luminance() / middle
				var own: Color = colors[field]
				image.set_pixel(x, y, own.darkened(1.0 - light) if light < 1.0 else own.lightened(minf((light - 1.0) * 0.5, 0.6)))
	return ImageTexture.create_from_image(image)
