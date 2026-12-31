class_name GameActor
extends CharacterBody3D
## What hero and foe share: a model with moves, a direction it looks to, health, a blow that reaches a part of a circle.

var hp: int = 1
var model: Node3D
var moves: AnimationPlayer
var look: Vector3 = Vector3.RIGHT        # where he looks; the models look along +X
var now: String = ""
var _white: float = 0.0


func wear(path: String, wide: float = 0.34, high: float = 1.6, paint: Dictionary = {}) -> void:
	model = GameGuest.fit((load(path) as PackedScene).instantiate(), high)
	add_child(model)
	GameToon.dress(model, true, paint)
	moves = model.find_children("*", "AnimationPlayer", true, false)[0]
	for clip: String in ["idle", "run", "fall", "crouch"]:
		if moves.has_animation(clip):
			moves.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = wide
	capsule.height = high
	shape.shape = capsule
	shape.position.y = high * 0.5
	add_child(shape)


## Shows a move. blend: seconds from what was shown before; a blow snaps, walking flows. again: from its beginning, also when it runs already.
func show_move(clip: String, blend: float = 0.10, fast: float = 1.0, again: bool = false) -> void:
	if not moves.has_animation(clip):
		return
	if now != clip or again:
		if again:
			moves.stop(true)
		moves.play(clip, blend)
		now = clip
	moves.speed_scale = fast


func long(clip: String) -> float:
	return moves.get_animation(clip).length if moves.has_animation(clip) else 0.4


func turn_to(way: Vector3, delta: float, quick: float) -> void:
	way.y = 0.0
	if way.length() > 0.05:
		look = look.rotated(Vector3.UP, look.signed_angle_to(way, Vector3.UP) * clampf(quick * delta, 0.0, 1.0)).normalized() if look.dot(way.normalized()) > -0.98 else way.normalized()
	model.rotation.y = atan2(-look.z, look.x)


## Is somebody at `at` inside of a blow that goes so far and so wide before him?
func reaches(at: Vector3, far: float, wide: float) -> bool:
	var way := at - global_position
	if absf(way.y) > 1.6:
		return false
	way.y = 0.0
	return way.length() < 0.7 or way.length() < far and rad_to_deg(look.angle_to(way.normalized())) < wide * 0.5


func flash(delta: float) -> void:
	_white = maxf(_white - delta, 0.0)
	model.scale = Vector3.ONE * (1.0 + 0.10 * sin(_white * 30.0) * _white * 4.0)
