class_name GameHero
extends GameActor
## The one who brings the letters: walks where the stick points as the camera sees it, runs, jumps, talks to the nearest. Every number: GameData.HERO.

signal talked(to: GameFolk)

var coins: int = 0
var state: String = "free"               # free, won
var control: Callable = Callable()       # a test plays with it: func() -> {"way": Vector2, "jump": bool, "talk": bool, "run": bool}; the way as the stick, up is away from the camera
var did: Dictionary = {}                 # what he has done, for tests
var _t: float = 0.0
var _ground: float = 0.0                 # seconds since he stood
var _jump: float = 9.0                   # seconds since jump was pressed
var _rising: bool = false
var _step: float = 0.0
var _stood: Vector3
var _before: Dictionary = {}


func _ready() -> void:
	model = GameFolk.body(GameData.BODY.get_file().get_basename(), GameData.PAINT)
	add_child(model)
	moves = model.find_children("*", "AnimationPlayer", true, false)[0]
	for clip: String in ["idle", "run", "fall"]:
		moves.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_bag()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.6
	shape.shape = capsule
	shape.position.y = 0.8
	add_child(shape)
	floor_snap_length = 0.35                 # down the stairs he walks and does not hop
	_stood = position


## A bag for the letters, at his side.
func _bag() -> void:
	var all := model.find_children("*", "Skeleton3D", true, false)
	var bones: Skeleton3D = all[0] if not all.is_empty() else null
	var hang: Node3D = Node3D.new()
	if bones != null:
		hang = BoneAttachment3D.new()
		bones.add_child(hang)
		for i in bones.get_bone_count():
			if bones.get_bone_name(i).to_lower() in ["hips", "pelvis", "root_hips", "hip"]:
				hang.bone_idx = i
	else:                                                      # a body of pieces without bones (Comet Kit): it hangs on the whole of him
		model.add_child(hang)
	var rest := bones.get_bone_global_rest(maxi(hang.bone_idx, 0)).affine_inverse() if bones != null and hang.bone_idx >= 0 else Transform3D.IDENTITY
	for part: Array in [[Vector3(0.30, 0.25, 0.13), Vector3(-0.03, 0.86, 0.25), Color("#9a6238")], [Vector3(0.32, 0.12, 0.15), Vector3(-0.03, 0.95, 0.25), Color("#b87a48")], [Vector3(0.07, 0.07, 0.16), Vector3(-0.03, 0.89, 0.255), GameData.COLOURS.coin]]:
		var one := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = part[0]
		one.mesh = box
		one.material_override = GameToon.of(part[2])
		one.transform = rest * bones.global_transform.affine_inverse() * model.global_transform * Transform3D(Basis.IDENTITY, part[1]) if bones != null and bones.is_inside_tree() else Transform3D(Basis.IDENTITY, part[1])
		hang.add_child(one)


func buttons() -> Dictionary:
	if control.is_valid():
		return control.call()
	return {"way": Input.get_vector("act_left", "act_right", "act_up", "act_down"), "jump": Input.is_action_pressed("act_jump"), "talk": Input.is_action_pressed("act_attack"), "run": Input.is_action_pressed("act_dash")}


func _physics_process(delta: float) -> void:
	var h := GameData.HERO
	var b := buttons() if state == "free" and GameMain.playing else {"way": Vector2.ZERO, "jump": false, "talk": false, "run": false}
	var pressed := func(what: String) -> bool: return b[what] and not _before.get(what, true)
	_t += delta
	_jump = 0.0 if pressed.call("jump") else _jump + delta
	if pressed.call("talk"):
		var to := near()
		if to != null:
			did["talk"] = did.get("talk", 0) + 1
			look = ((to.global_position - global_position) * Vector3(1, 0, 1)).normalized()
			talked.emit(to)
	_before = b.duplicate()
	var stick: Vector2 = b.way
	var way := Basis(Vector3.UP, GameCamera.yaw) * Vector3(stick.x, 0, stick.y)
	_ground = 0.0 if is_on_floor() else _ground + delta
	var behind := position - look * 0.5                         # not the very edge: a step before it
	if is_on_floor() and (get_parent() as GameLand).place.clear(GameTown.square(behind)):
		_stood = behind
	var pull: float = 2.0 * h.jump / (h.rise * h.rise)
	velocity.y -= pull * (h.fall if velocity.y < 0.0 else 1.0) * delta
	if _rising and not b.jump and velocity.y > 0.0:
		velocity.y *= h.cut
		_rising = false
	var goal: Vector3 = way.limit_length(1.0) * h.speed * (h.fast if b.run else 1.0)
	var flat := Vector3(velocity.x, 0, velocity.z).move_toward(goal, (h.quick if goal.length() > 0.1 else h.stop) * (1.0 if is_on_floor() else 0.5) * delta)
	velocity.x = flat.x
	velocity.z = flat.z
	turn_to(way, delta, h.turn)
	if _jump < h.buffer and _ground < h.coyote:
		velocity.y = 2.0 * h.jump / h.rise
		_jump = 9.0
		_ground = 9.0
		_rising = true
		did["jump"] = did.get("jump", 0) + 1
		SndLayers.play("jump", {"ground": "grass"}, global_position)
		show_move("jump", 0.04, 1.0, true)
	var stood := is_on_floor()
	var fell := velocity.y
	move_and_slide()
	if state == "free":
		_shown(flat.length(), delta, is_on_floor() and not stood and fell < -4.0)
	if position.y < GameLand.WET - 0.5:                         # into the water: he stands again where he stood
		SndBox.play("block", global_position)
		GameBits.burst(self, global_position + Vector3(0, 0.6, 0), GameData.COLOURS.foam, 16, 5.0)
		did["wet"] = did.get("wet", 0) + 1
		position = _stood + Vector3(0, 0.3, 0)
		velocity = Vector3.ZERO


func _shown(fast: float, delta: float, landed: bool) -> void:
	if landed:
		SndLayers.play("land", {"weight": 1, "ground": "grass"}, global_position)
		GameBits.burst(self, global_position, GameData.COLOURS.low, 5, 1.6, 0.06)
	if not is_on_floor():
		show_move("jump" if velocity.y > 0.0 else "fall", 0.1)
	elif fast > 0.6:
		show_move("run", 0.12, clampf(fast / 5.4, 0.55, 1.35))
		_step += fast * delta
		if _step > 1.35:
			_step = 0.0
			SndLayers.play("step", {"weight": 1, "ground": "stone"}, global_position)
	else:
		show_move("idle", 0.16)


## Whom he would talk to now.
func near() -> GameFolk:
	var best: GameFolk = null
	for f: GameFolk in get_tree().get_nodes_in_group("folk"):
		var d := f.global_position.distance_to(global_position)
		if d < GameData.HERO.near and (best == null or d < best.global_position.distance_to(global_position)):
			best = f
	return best
