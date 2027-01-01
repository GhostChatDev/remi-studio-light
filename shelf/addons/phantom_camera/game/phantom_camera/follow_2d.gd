extends Node2D
## The start for a camera in 2D with Phantom Camera: it follows softly, looks ahead and never shows what is outside the room. Yours now: change it.
##   var eye = load("res://game/phantom_camera/follow_2d.gd").new(); add_child(eye); eye.start(hero, Rect2i(0, 0, 1600, 720))
## Pixel games seen from the side: keep ActCamera of the kit `action`. Never beside 3D phantom cameras in one running scene.

var camera := Camera2D.new()                          # the one real camera of the game
var follow := PhantomCamera2D.new()
var still := PhantomCamera2D.new()


func start(hero: Node2D, room: Rect2i) -> void:
	camera.position = hero.global_position             # both, else it flies in from 0, 0
	follow.position = hero.global_position
	camera.add_child(PhantomCameraHost.new())
	add_child(camera)
	follow.follow_mode = PhantomCamera2D.FollowMode.SIMPLE      # first the mode, then the target: the other way round it is ignored in silence
	follow.follow_target = hero
	follow.follow_damping = true
	follow.lookahead = true                            # half a second of the hero's speed ...
	follow.lookahead_max = true                        # ... but never more than 200 px/s of it
	follow.limit_left = room.position.x                # a room smaller than the picture is shown off its middle
	follow.limit_top = room.position.y
	follow.limit_right = room.end.x
	follow.limit_bottom = room.end.y
	follow.priority = 10
	add_child(follow)
	add_child(still)


## Shows a place (a door that opens) and comes back when `on` is false: the highest priority wins, the picture blends over in a second.
func show_place(at: Vector2, on: bool) -> void:
	still.position = at
	if still.priority != (20 if on else 0):            # the same number again is a warning each time
		still.priority = 20 if on else 0
