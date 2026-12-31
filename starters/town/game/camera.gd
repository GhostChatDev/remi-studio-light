class_name GameCamera
extends Camera3D
## Over the town like over a model of it: always the same height, a little ahead of him. The right stick, Q and E or the mouse turn it.
## What stands between him and the camera gets a hole (house.gd); the camera itself never jumps.

static var yaw: float = 0.0

var high: float = GameData.CAMERA.high
var _at: Vector3 = Vector3.INF
var _open: float = 0.0


func _ready() -> void:
	yaw = 0.0
	far = 160.0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or event is InputEventScreenDrag:
		yaw -= deg_to_rad(event.relative.x * GameData.CAMERA.mouse)
		high = clampf(high + event.relative.y * GameData.CAMERA.mouse, 24.0, 70.0)


func _physics_process(delta: float) -> void:
	var c := GameData.CAMERA
	var hero := GameMain.hero
	if hero == null or not hero.is_inside_tree():
		return
	var view := get_viewport().get_visible_rect().size
	fov = c.wide * (1.0 if view.x >= view.y else 1.45)          # an upright phone sees as much to the sides
	var turn := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	turn = (turn if absf(turn) > 0.2 else 0.0) + float(Input.is_physical_key_pressed(KEY_E)) - float(Input.is_physical_key_pressed(KEY_Q))
	yaw -= deg_to_rad(turn * c.turn * delta)
	var goal: Vector3 = hero.global_position + Vector3(0, 1.1, 0) + Vector3(hero.velocity.x, 0, hero.velocity.z).limit_length(1.0) * c.ahead
	_at = goal if _at == Vector3.INF else _at.lerp(goal, minf(c.soft * delta, 1.0))
	global_position = _at + Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, deg_to_rad(-high)) * Vector3(0, 0, c.far)
	look_at(_at)
	_open = move_toward(_open, 1.9 if hidden() else 0.0, delta * 9.0)
	GameHouse.look_through(hero.global_position + Vector3(0, 0.9, 0), _open)


## Does a house or a tower stand before him?
func hidden() -> bool:
	var hero := GameMain.hero
	var ray := PhysicsRayQueryParameters3D.create(hero.global_position + Vector3(0, 1.0, 0), global_position)
	ray.exclude = [hero.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return not hit.is_empty() and (hit.collider is GameHouse or hit.collider is GameStuff or hit.collider.get_parent() is HomHouse and hit.collider.get_parent().top.visible)
