extends TestKit
## The add-on Phantom Camera with our two start files. Everything is asked from the engine's own Camera2D and Camera3D, in any size of picture.
## First 2D, then 3D, never both at once: that is the one thing the add-on can not do.

var ear := Ear.new()


func run() -> void:
	OS.add_logger(ear)
	await _flat()
	await _deep()
	OS.remove_logger(ear)
	check(ear.heard.is_empty(), "turn(), back() and show_place() may be called in every step, nothing complains%s" % ("" if ear.heard.is_empty() else ": %d times %s" % [ear.heard.size(), ear.heard[0]]))


func _flat() -> void:
	var view := root.get_visible_rect().size
	var room := Rect2i(Vector2i.ZERO, Vector2i(view * Vector2(3, 2)))
	var world := Node2D.new()
	root.add_child(world)
	var hero := Node2D.new()
	hero.position = Vector2(room.size) / 2.0
	world.add_child(hero)
	var eye: Node2D = load("res://game/phantom_camera/follow_2d.gd").new()
	world.add_child(eye)
	eye.start(hero, room)
	await frames(2)
	near(_middle().distance_to(hero.position), 0.0, 1.0, "2D: from the first steps on it stands on the hero (px)")
	var outside := 0
	var jump := 0.0
	var last := _middle()
	for i in 90:
		hero.position.x += 4.0
		await _step()
		jump = maxf(jump, _middle().distance_to(last))
		last = _middle()
		outside += int(not Rect2(room).grow(1.0).encloses(Rect2(_middle() - view / 2.0, view)))
	check(_middle().x > hero.position.x + 10.0 and jump < 14.0, "2D: it looks ahead (%.0f px) and never jumps (%.1f px a step at most)" % [_middle().x - hero.position.x, jump])
	hero.position = Vector2(5, 5)
	for i in 240:
		await _step()
	check(outside == 0 and _middle().distance_to(view / 2.0) < 1.0, "2D: it ends where the room ends: %s" % _middle())
	var place := Vector2(room.size) - view / 2.0 - Vector2(10, 10)
	var from := _middle()
	eye.show_place(place, true)
	await frames(30)
	var way := _middle().distance_to(from) / place.distance_to(from)
	check(way > 0.1 and way < 0.9, "2D: half a second later it is on the way to the place (%.2f)" % way)
	await frames(60)
	near(_middle().distance_to(place), 0.0, 1.0, "2D: it shows the place (px)")
	for i in 90:
		eye.show_place(place, false)
		await frames(1)
	near(_middle().distance_to(from), 0.0, 1.0, "2D: and comes back (px)")
	world.queue_free()
	await frames(3)


func _deep() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var hero := Node3D.new()
	hero.position = Vector3(30, 1, 5)
	world.add_child(hero)
	var eye: Node3D = load("res://game/phantom_camera/follow_3d.gd").new()
	world.add_child(eye)
	eye.start(hero, Vector3(0, 4, 7), 2)
	await frames(30)
	near(eye.camera.global_position.distance_to(hero.position + Vector3(0, 4, 7)), 0.0, 0.05, "3D: behind and above the hero (m)")
	var worst := 0.0
	for i in 90:
		hero.position.x += 5.0 / 60.0
		await _step()
		worst = maxf(worst, _off(eye.camera, hero))
	check(worst < 0.03, "3D: he stays in the middle of the picture while he runs (%.3f of its height)" % worst)
	near(hero.position.x - eye.camera.global_position.x, 5.0 * 0.2, 0.2, "3D: it lags speed times damping (m)")
	await frames(60)
	for i in 60:
		eye.turn(15.0, 90.0)                             # as from a stick
		await frames(1)
	near(eye.camera.global_position.distance_to(hero.position), 6.0, 0.1, "3D: third person, at the end of its arm (m)")
	var wall := StaticBody3D.new()
	wall.collision_layer = 2
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(1, 20, 20)
	wall.add_child(shape)
	wall.position = hero.position + Vector3(3.5, 0, 0)
	world.add_child(wall)
	await frames(15)
	check(eye.camera.global_position.distance_to(hero.position) < 4.0, "3D: a wall behind the hero makes the arm shorter (%.1f m)" % eye.camera.global_position.distance_to(hero.position))
	for i in 90:
		eye.back()
		await frames(1)
	near(_off(eye.camera, hero), 0.0, 0.02, "3D: back at the first camera, the hero in the middle")
	world.queue_free()
	await frames(3)


func _step() -> void:
	await physics_frame
	await process_frame


func _middle() -> Vector2:
	return root.get_camera_2d().get_screen_center_position()


## How far from the middle of the picture a thing is seen, as a part of its height; 9 when it is behind the camera.
func _off(camera: Camera3D, what: Node3D) -> float:
	var size := root.get_visible_rect().size
	return 9.0 if camera.is_position_behind(what.position) else camera.unproject_position(what.position).distance_to(size / 2.0) / size.y


## Hears the warnings of the add-on.
class Ear extends Logger:
	var heard: Array[String] = []

	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String, _editor: bool, _type: int, _traces: Array[ScriptBacktrace]) -> void:
		heard.append(rationale if rationale != "" else code)
