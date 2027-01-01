extends Node3D
## The start for a camera in 3D with Phantom Camera. Yours now: change it.
##   var eye = load("res://game/phantom_camera/follow_3d.gd").new(); add_child(eye); eye.start(hero)
## `follow` looks at the hero from behind and above, `behind` hangs on an arm at his back that walls make shorter: call turn() and it takes over.
## The camera with the highest priority wins, and the picture blends over to it in tween_resource.duration seconds.

var camera := Camera3D.new()                          # the one real camera of the game; the others only say where it goes
var follow := PhantomCamera3D.new()
var behind := PhantomCamera3D.new()


func start(hero: Node3D, from: Vector3 = Vector3(0, 4, 7), walls: int = 1) -> void:
	camera.position = hero.global_position + from      # both, else it flies in from 0, 0, 0
	follow.position = hero.global_position + from
	camera.add_child(PhantomCameraHost.new())
	add_child(camera)
	follow.follow_mode = PhantomCamera3D.FollowMode.SIMPLE      # first the mode, then the target: the other way round it is ignored in silence
	follow.follow_target = hero
	follow.follow_offset = from
	follow.follow_damping = true
	follow.follow_damping_value = Vector3(0.2, 0.2, 0.2)        # seconds it lags behind
	follow.look_at_mode = PhantomCamera3D.LookAtMode.SIMPLE
	follow.look_at_target = hero
	follow.priority = 10
	follow.tween_on_load = false
	behind.follow_mode = PhantomCamera3D.FollowMode.THIRD_PERSON
	behind.follow_target = hero
	behind.spring_length = 6.0                         # metres of the arm
	behind.collision_mask = walls                      # physics layers that stop it; the hero must not be on them
	behind.tween_resource.duration = 0.5
	add_child(follow)
	add_child(behind)


## Third person: degrees down and round, from the mouse or the right stick.
func turn(down: float, round_: float) -> void:
	if behind.priority != 20:                          # the same number again is a warning each time
		behind.priority = 20
	behind.set_third_person_rotation_degrees(Vector3(-down, round_, 0))


func back() -> void:
	if behind.priority != 0:
		behind.priority = 0
