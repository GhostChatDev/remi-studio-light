class_name GameCamera
extends Camera3D
## Behind the hero, a little above. The right stick, Q and E or the mouse turn it; while he runs it comes round by itself. A wall never stands between them.

static var yaw: float = 0.0
static var _shake: float = 0.0

var high: float = GameData.CAMERA.high
var _at: Vector3 = Vector3.INF


static func shake(how: float) -> void:
	_shake = maxf(_shake, how)


func _ready() -> void:
	fov = GameData.CAMERA.wide
	yaw = 0.0
	far = 260.0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or event is InputEventScreenDrag:
		yaw -= deg_to_rad(event.relative.x * GameData.CAMERA.mouse)
		high = clampf(high + event.relative.y * GameData.CAMERA.mouse, 8.0, 65.0)


func _physics_process(delta: float) -> void:
	var c := GameData.CAMERA
	var hero := GameMain.hero
	if hero == null:
		return
	var view := get_viewport().get_visible_rect().size
	fov = c.wide * (0.62 if GameMain.showing() else 1.0 if view.x >= view.y else 1.35)      # an upright phone sees more to the sides
	var turn := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	turn = (turn if absf(turn) > 0.2 else 0.0) + float(Input.is_physical_key_pressed(KEY_E)) - float(Input.is_physical_key_pressed(KEY_Q))
	yaw -= deg_to_rad(turn * c.turn * delta)
	var fast := Vector2(hero.velocity.x, hero.velocity.z)
	if turn == 0.0 and fast.length() > 2.0:                 # only for the part that he runs sideways
		var side := Vector3(fast.x, 0, fast.y).normalized().dot(Basis(Vector3.UP, yaw).x)
		yaw -= side * c.behind * delta
	var show := GameMain.showing()
	var goal := hero.global_position + Vector3(0, 0.86 if show else 1.15, 0)
	if _at == Vector3.INF or show:
		_at = goal
	_at = Vector3(lerpf(_at.x, goal.x, minf(c.soft * delta, 1.0)), lerpf(_at.y, goal.y, minf(c.soft * 0.6 * delta, 1.0)), lerpf(_at.z, goal.z, minf(c.soft * delta, 1.0)))
	var back := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, deg_to_rad(-9.0 if show else -high)) * Vector3(0, 0, c.near if show else c.far)
	var ray := PhysicsRayQueryParameters3D.create(_at, _at + back)
	ray.exclude = [hero.get_rid()]
	ray.collision_mask = 1
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty() and not hit.collider is GameActor:
		back = back.normalized() * maxf((hit.position - _at).length() - 0.3, 2.0)
	_shake = move_toward(_shake, 0.0, delta * 0.6)
	var t := Time.get_ticks_msec() * 0.001
	global_position = _at + back + Vector3(sin(t * 71.0), cos(t * 83.0), 0) * _shake
	look_at(_at)
